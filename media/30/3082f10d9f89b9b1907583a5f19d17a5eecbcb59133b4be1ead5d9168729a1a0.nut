// インジケータを使ったテキスト型メニュー

class MenuMotionText extends MenuMotion {
  
  m_items  = null;
  m_rsc    = null;
  m_cursor = null;
  m_game_select = null;
  m_force_show_game_select = false;
  m_font_path = null;

  static MENU_X          = -SCREEN_XSIZE/2*0.175;
  static MENU_TOP_Y      = -SCREEN_YSIZE/2*0.8;
  static MENU_W          = SCREEN_XSIZE/2*3/4*0.9;
  static MENU_ITEM_H     = 64;
  static CHILD_MOTION_DX = 32;

  static FRAME_CURSOR_MOVE = 10;
  static CURSOR_W          = -16;

  static GAME_SELECT_X = SCREEN_XSIZE/2*3/4*0.9;
  static GAME_SELECT_Y = SCREEN_YSIZE/2/3;

  function init_view() {
    m_font_path              = conv_path(MENU_MULTI48_FONT_PATH); // XXX
    local select_motion_path = this._get_game_select_motion_path();
    if (null == m_rsc) {
      local path_list = [m_font_path];
      if ( null != select_motion_path )
        path_list.append(select_motion_path);
      m_rsc = Resource();
      m_rsc.load(path_list);
      while (m_rsc.loading)
        wait(0);

      ::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録
      this._create_cursor();
      if ( null != select_motion_path ) {
        layer.registerMotionResource(m_rsc.find(select_motion_path));
        this._create_game_select();
      }
    }

    m_items = [];
    local index = 0;
    for (local no = 0; no < param.layout.len(); no++) {
      local itemKey = param.layout[no];
      local item = null;
      if (null != itemKey) {
        item = MenuMotionTextItem(layer, m_rsc.find(m_font_path));
        item.set_max_width(MENU_W);
        item.set_text( get_item_string( param[ itemKey ].text ) );
        item.right = MENU_X;
        item.top   = MENU_TOP_Y + MENU_ITEM_H*index;
        if ( "child_config" in param[ itemKey ] ) {
          item.set_child(layer, item.right + CHILD_MOTION_DX, item.top + item.height/2 );
        }
        item.set_param( param[ itemKey ] );
        item.set_focus(false);
        index++;
      }
      m_items.append(item);
    }
  }

  function move_check() {
    local adding = 0;
    if (input.keyPressed(KEY.UP))
      adding = -1;
    else if (input.keyPressed(KEY.DOWN))
      adding =  1;

    this._add_index(adding);

    return adding;
  }

  function screen_in() {
    layer.visible = true;
  }

  function screen_out() {
    itemStateList = null;
    layer.visible = false;
  }

  function open() {
    if ( layer.visible == false ) {
      this.screen_in();
    }
    this._push_key_repeat( KEY.DIRECTION ); // キーリピート 設定
    this._open_info_frame();
    if ( "game_select" in param && param["game_select"] && ::is_package_containing_multi_title() )
      this._set_game_select_visible(true);

    if ( !this.is_hide_body() ) {
      this._set_cursor_visible(true);
      for (local no = 0; no < m_items.len(); no++) {
        if ( null != m_items[no] ) {
          m_items[no].set_visible(true);
          if (index == no) {
            m_items[no].set_focus(true);
            this._animate_cursor_coord(m_items[no], 0);
          }
          else {
            m_items[no].set_focus(false);
          }
        }
      }
    }
  }

  function close() {
    for (local no = 0; no < m_items.len(); no++) {
      if (null != m_items[no]) {
        m_items[no].set_visible(false);
        m_items[no].set_focus(false);
      }
    }
    if (!m_force_show_game_select)
      this._set_game_select_visible(false);
    this._set_cursor_visible(false);
    this._close_info_frame();
    this._pop_key_repeat(); // キーリピート 解除
  }

  function change_index(_beforeIndex, _nextIndex, _adding) {
    m_items[_beforeIndex].set_focus(false);
    m_items[_nextIndex].set_focus(true);
    this._animate_cursor_coord(m_items[_nextIndex], FRAME_CURSOR_MOVE);
  }

  function change_title(_title_no, _adding) {
    this._animate_game_select(_title_no, _adding);
  }

  function zoom_change_title(_frame, _accel, _offsetRateX, _offsetRateY, _scale, _selected, _title_no) {
    this._zoom_game_select(_frame, _accel, _offsetRateX, _offsetRateY, _scale);
  }

  function set_force_show_game_select(_show) {
    m_force_show_game_select = _show;
  }

  //--

  function _create_cursor() {
    m_cursor = {};
    m_cursor["left" ] <- Motion(layer);
    m_cursor["left" ].chara  = "cursol2";
    m_cursor["left" ].motion = "stand";
    m_cursor["right"] <- Motion(layer);
    m_cursor["right"].chara  = "cursol2";
    m_cursor["right"].motion = "stand";
    m_cursor["right"].flipX  = true;
  }

  function _set_cursor_visible(_visible) {
    foreach (val in m_cursor) {
      val.visible = _visible;
    }
  }

  function _animate_cursor_coord(_indicator, _frameCount) {
    m_cursor["left" ].animateCoord(_indicator.left  - CURSOR_W/2, _indicator.top + _indicator.height/2, _frameCount, -2);
    m_cursor["right"].animateCoord(_indicator.right + CURSOR_W/2, _indicator.top + _indicator.height/2, _frameCount, -2);
  }

  function _get_game_select_motion_path() {
    local path = null;
    if ("motion_game_select" in m_common_config) {
      local basename = get_item_string( m_common_config["motion_game_select"] );
      path = conv_path("motion/" + basename + ".psb", ::get_package_dev_id());
    }
    return path;
  }

  function _create_game_select() {
    m_game_select = Motion(layer);
    m_game_select.chara  = "select";
    this._animate_game_select(::get_current_title_in_pack_index(), 1);
  }

  function _set_game_select_visible(_visible) {
    if (m_game_select) {
      m_game_select.visible = _visible;
    }
  }

  function _animate_game_select(_nextTitle, _adding) {
    if (m_game_select) {
      local motion_label = format("%02d%c_on", _nextTitle, _adding > 0 ? 'R' : 'L');
      m_game_select.play( motion_label, MOTION.JOIN );
    }
  }

  function _zoom_game_select(_frame, _accel, _offsetRateX, _offsetRateY, _scale) {
    if (m_game_select) {
      m_game_select.animateCoord(_offsetRateX*SCREEN_XSIZE/2, _offsetRateY*SCREEN_YSIZE/2, _frame, _accel);
      m_game_select.animateZoom(_scale, _scale, _frame, _accel);
    }
  }

};

// --

class MenuMotionTextWithModel extends MenuMotionText {

  m_systemdata = null;
  m_model_view = null;
  m_model_list = null;
  m_title_layout = null;
  m_title_num = 0;
  m_title_radius = 30;
  m_rotate_center = null;
  m_rotate_y = 0;
  m_vignette_camera_layout = null;

  static M_PI = 3.141592;
  static FRAME_TITLE_CHANGE = 20;
  static ACCEL_TITLE_CHANGE = -2;
  static VALUE_ZOOM_SELECTING = 1.0;
  static VALUE_ZOOM_SELECTED  = 1.5;

  function init_view() {
    MenuMotionText.init_view();

    if ("title_radius" in m_common_config["model_view"]) {
      m_title_radius = m_common_config["model_view"]["title_radius"];
    }
    if (null == m_model_view) {
      m_model_view = ModelView( util_get_menu_layerFolder() );
      m_model_view.visible = false;
      m_model_view.priority = PRIORITY_EMULATOR_LAYER;
      this._init_model();
      this._init_camera();
      this._init_light();
    }
  }

  function screen_in() {
    MenuMotionText.screen_in();

    m_model_view.visible = true;
    this._set_stereo3d_param();
  }

  function screen_out() {
    m_model_view.visible = false;

    MenuMotionText.screen_out();
  }
  
  function set_stereo3d_param(_systemdata) {
    m_systemdata = _systemdata.weakref();
    this._set_stereo3d_param();
  }
  
  function _set_stereo3d_param() {
    if ( m_systemdata ) {
      local depth = m_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_depth();
      m_model_view.setCameraStereo3DDistortion( depth / 20.0 ); // XXX
      m_model_view.setCameraStereo3DScreenDist( 30.0 );
    }
  }

  function change_title(_title_no, _adding) {
    MenuMotionText.change_title(_title_no, _adding);

    local target = this._get_target_coord(_title_no);
    local deg_location = m_vignette_camera_layout ? m_vignette_camera_layout[_title_no]["ry"] : (360 * _title_no/m_title_num);
    m_model_view.animateCameraOffsetByFanDegY(deg_location, m_rotate_center.x, m_rotate_center.z, FRAME_TITLE_CHANGE, ACCEL_TITLE_CHANGE);
    m_model_view.animateCameraTarget( {to = target, frames = FRAME_TITLE_CHANGE, accel = ACCEL_TITLE_CHANGE} );
  }

  function _get_target_coord(_title_no) {
    local target = m_rotate_center;
    if (null != m_vignette_camera_layout) {
      if ( "target" in m_vignette_camera_layout[_title_no] )  {
        target = m_vignette_camera_layout[_title_no]["target"];
      }
      else if ( "target_offset" in m_vignette_camera_layout[_title_no] )  {
        local target_offset = m_vignette_camera_layout[_title_no]["target_offset"];
        target.x += target_offset.x;
        target.y += target_offset.y;
        target.z += target_offset.z;
      }
    }
    return target;
  }

  function zoom_change_title(_frame, _accel, _offsetRateX, _offsetRateY, _scale, _selected, _title_no) {
    MenuMotionText.zoom_change_title(_frame, _accel, _offsetRateX, _offsetRateY, _scale, _selected, _title_no);

    local model_scale = this._get_model_scale(_selected, _title_no);
    m_model_view.animateProjectionOffset(_offsetRateX, _offsetRateY, _frame, _accel);
    m_model_view.animateProjectionScale(model_scale, model_scale, _frame, _accel);
  }

  function _init_model() {
    if ("model_list" in m_common_config["model_view"]) {
      m_model_list = {};
      foreach (key, val in m_common_config["model_view"]["model_list"]) {
        local basename = get_item_string(val);
        local path = "model/" + basename + ".psb";
        m_model_list[key] <- m_model_view.loadModel( conv_path(path, ::get_package_dev_id()), true );
        while (m_model_view.loading)
          wait(0);
      }
      this._init_view_model_layout();
    }
  }

  function _init_camera() {
    if ("camera" in m_common_config["model_view"]) {
      m_rotate_center = { x = 0, y = 0, z = 0};
      local info = m_common_config["model_view"]["camera"];
      if ("position" in info) {
        m_model_view.setCameraPosition(info["position"].x, info["position"].y, info["position"].z);
      }
      if ("target" in info) {
        m_rotate_center.x = info["target"].x;
        m_rotate_center.y = info["target"].y;
        m_rotate_center.z = info["target"].z;
      }
      local last_title_no = (::get_current_title_in_pack_index() - 1 + m_title_num) % m_title_num;
      local target = this._get_target_coord(last_title_no);
      m_model_view.setCameraTarget(target.x, target.y, target.z);

      if ("fovy" in info) {
        m_model_view.setCameraFovy(info["fovy"]);
      }
    }
  }

  function _init_light() {
    if ("light" in m_common_config["model_view"]) {
      local info = m_common_config["model_view"]["light"];
      for (local no = 0; no < info.len(); no++) {
        local light_info = info[no];
        local regionTag = ::get_package_regionTag();
        if ( ("region_depend" in light_info) && (regionTag in light_info["region_depend"]) ) {
          light_info = light_info["region_depend"][regionTag];
        }
        switch (light_info["light_type"]) {
        case "Ambient":
          m_model_view.setAmbientLight(light_info);
          break;

        case "Directional":
          m_model_view.setDirectionalLight(light_info);
          break;

        case "Point":
          m_model_view.setPointLight(light_info);
          break;

        case "Spot":
          m_model_view.setSpotLight(light_info);
          break;
        }
      }
    }
  }

  function _init_view_model_layout() {
    this._init_view_model_layout_model();
    this._init_view_model_layout_vignette();
  }

  function _init_view_model_layout_model() {
    if ("title_layout" in m_common_config["model_view"]) {
      local info = m_common_config["model_view"]["title_layout"];
      m_title_layout = [];
      m_title_num = info.len();
      for (local no = 0; no < m_title_num; no++) {
        local title = info[no];
        if (typeof title == "table")
          this._append_model_layout(no, title);
        else {
          for (local model_no = 0; model_no < title.len(); model_no++) {
            this._append_model_layout(no, title[model_no]);
          }
        }
      }
    }
  }

  function _init_view_model_layout_vignette() {
    if ("vignette_layout" in m_common_config["model_view"]) {
      local info = m_common_config["model_view"]["vignette_layout"];
      m_title_num = info["camera_layout"].len();

      m_title_layout = [];
      this._append_model_layout(0, info["vignette"]);

      m_vignette_camera_layout = [];
      for (local no = 0; no < m_title_num; no++) {
        local title = info["camera_layout"][no];
        local camera_info = title;
        if ( ! "radius" in camera_info )
          camera_info["radius"] <- m_title_radius;
        if ( ! "ry" in camera_info ) 
          camera_info["ry"] <- no*360/m_title_num;
        m_vignette_camera_layout.append(camera_info);
      }
    }
  }

  function _get_model_scale(_selected, _title_no) {
    local model_scale = VALUE_ZOOM_SELECTING;
    if (_selected) {
      model_scale = VALUE_ZOOM_SELECTED;
      if ("vignette_layout" in m_common_config["model_view"]) {
        local title_info = m_common_config["model_view"]["vignette_layout"]["camera_layout"][_title_no];
        if ("zoom_selected" in title_info) {
          model_scale = title_info["zoom_selected"];
        }
      }
    }
    return model_scale;
  }

  function _append_model_layout(_no, _info) {
    local tx = "tx" in _info ? _info["tx"] : 0;
    local ty = "ty" in _info ? _info["ty"] : 0;
    local tz = "tz" in _info ? _info["tz"] : 0;
    local rx = "rx" in _info ? _info["rx"] : 0;
    local ry = "ry" in _info ? _info["ry"] : 0;
    local rz = "rz" in _info ? _info["rz"] : 0;
    local sx = "sx" in _info ? _info["sx"] : 1.0;
    local sy = "sy" in _info ? _info["sy"] : 1.0;
    local sz = "sz" in _info ? _info["sz"] : 1.0;
    local rad_location  = _no*2*M_PI/m_title_num;
    local dx = tx*cos(rad_location) - tz*sin(rad_location);
    local dz = tx*sin(rad_location) + tz*cos(rad_location);
    local node = m_model_view.putModel(m_model_list[_info.model], _info["name"], dx + m_title_radius*cos(rad_location), ty, dz + m_title_radius*sin(rad_location));
    m_model_view.setModelRotation(node, rx, ry - rad_location*180/M_PI, rz);
    m_model_view.setModelScale(node, sx, sy, sz);
    m_title_layout.append(node);
  }

};

//----

class MenuMotionTextItem extends Indicator {
  
  m_text = "";
  m_max_w = 0;
  m_child_items = null;
  m_rsc = null;
  m_param = null;
  m_motion = null;

  function set_param(_param) {
    m_param = _param;
  }

  function set_visible(_visible) {
    ::Indicator.setVisible(_visible);
    if (m_motion) {
      m_motion.visible = _visible;
    }
  }

  function set_focus(_focus) {
    local color;
    local is_grayout = ("state" in m_param) && (m_param["state"] == MenuItemStatus.GRAYOUT);
    if (is_grayout)
      color = _focus ? 0xa08080ff : 0x606060ff;
    else
      color = _focus ? 0xffffffff : 0xc0c0c0ff;
    this.fontColor = color;
    this.print( m_text );
    this._set_child_focus(_focus);
  }

  function set_text(_text) {
    m_text = _text;
    this.print( m_text );
    if (m_max_w != 0) {
      if (m_max_w < this.width) {
        this.fontScaleX = m_max_w/this.width;
        this.print( m_text );
      }
    }
  }
  
  function set_max_width(_max_w) {
    m_max_w = _max_w;
    this.set_text(m_text);
  }

  function set_child(_layer, _x, _y) {
    m_motion = Motion(_layer);
    m_motion.chara  = "cursol3";
    m_motion.motion = "stand";
    m_motion.setCoord(_x, _y);
  }

  function _set_child_focus(_focus) {
    if ( m_motion ) {
      m_motion.motion = _focus ? "active" : "stand";
    }
  }

};
