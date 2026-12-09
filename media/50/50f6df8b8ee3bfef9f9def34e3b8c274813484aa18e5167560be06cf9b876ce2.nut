//----------------------------------------------------------------------
// ガジェット設定
//----------------------------------------------------------------------

function setting_screen_motion(_parent,_info_frame = null)
{
  local menu = SettingScreenMotion(_parent,::g_CommonSession, _info_frame);
  return menu.exec();
}

// --

const SETTING_SCREEN_PRESET_CUSTOM = 0;
const INDEX_WALLPAPER = 7;

class SettingScreenMotion extends MenuSettingBase {
  m_from_pause_menu = null;
  m_cursor_move_count = null;
  m_old_rotate = null;
  m_old_preset = null;
  m_parent = null;
  g_use_motion = true;
  m_param_gadget = null;

  constructor(_parent,_session, _info_frame = null) {
    MenuSettingBase.constructor(_session, _info_frame, false);

    m_parent = _parent.weakref();
  }

  function update_subitem_format_size()
  {
    local bounds = SystemEtc.getSafeScreenBounds();

//エミュから取得したサイズ、回転済み
    local _width_for_manual  = s_emu_screen_w;
    local _height_for_manual = s_emu_screen_h;

    local scale_x = (bounds.width  * 100 / _width_for_manual ).tointeger();
    local scale_y = (bounds.height * 100 / _height_for_manual).tointeger();

    {
      local list = [];
      local itemKey = "SizeX";
      local form = m_param[itemKey].subitem.form;
      list.append(form[0]);
      list.append(scale_x);
      list.append(get_item_string(form[2]));
// 差し替え
      m_param[itemKey].subitem.form = list;

//範囲設定だけにしておきます
    }
    {
      local list = [];
      local itemKey = "SizeY";
      local form = m_param[itemKey].subitem.form;
      list.append(form[0]);
      list.append(scale_y);
      list.append(get_item_string(form[2]));
// 差し替え
      m_param[itemKey].subitem.form = list;
    }
  }

//画面回転が起こった時にマニュアルのサイズをデフォルトに戻します
  function _rotate_update_subitem() {
    m_param["SizeX"].subitem.index = ::setting_screen_get_default_size_x_manual();
    m_param["SizeY"].subitem.index = ::setting_screen_get_default_size_y_manual();

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x(::setting_screen_get_default_size_x_manual());
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y(::setting_screen_get_default_size_y_manual());
  }

  function init() {
    m_itemKey = ::getItemKey("setting_screen_motion","Preset"); //utils.nut 名称からキーを検索、カーソル位置の記憶っぽい
//setting_screenにはあらかじめAutoSizeがセットされていた？

    this.init_param(m_itemKey, CONFIG_SETTING_SCREEN_PATH);

//タイトルプロフに壁紙使用を記述するようにしました
    local title_prof = ::get_current_title_prof();
    if ("title_wallpaper" in title_prof) m_param.layout.append("WallpaperONOFF");

//従来型壁紙の使用
    if ("use_wallpaper" in title_prof) {
      m_param.layout.append("Wallpaper");
// 壁紙のsubitem初期化
      ::setting_screen_generate_subitem_format__wallpaper(::g_systemdata, m_param);

      if ("use_wallpaper_motion_var" in title_prof) {
        m_param["Wallpaper"].motion_var = title_prof.use_wallpaper_motion_var;
      }
    }

    this._init_param();
    this._init_index_from_systemdata();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut

//ガジェットのコンフィグからセッティング用パラメータを取得します
    if (::g_title_gadget && ::g_title_gadget.m_config && "setting_param" in ::g_title_gadget.m_config)
      m_param_gadget = ::g_title_gadget.m_config.setting_param;

    m_cursor_move_count = 0;

//従来型壁紙の使用
    if ("use_wallpaper" in title_prof) m_menu_frame.m_motion.setVariable("disp_wallpaper",1);

//回転が使えるか
    if ("use_setting_screen_rotate_custom_function" in title_prof && title_prof.use_setting_screen_rotate_custom_function) {
      if (setting_screen_rotate_custom_function() == false) {
        m_param["RotateMode"].state <- MenuItemStatus.DISABLE;
        m_param["Preset"].subitem.form = ["CUSTOM","0","1","2"];
      }
    }
  }

  function mainloop_begin() {
    this.open();

    this._set_systemdata();
    _init_by_preset();

//サブアイテムのパラメータ更新
    update_subitem_format_size();

    this.on_move_cursor();
  }
  
  function mainloop_end() {
    this.close();

  // 設定変更によるセーブフラグ
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SCREEN);
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WINDOW_INFO);
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GADGET);

    setItemKey("setting_screen_motion", m_itemKey);
  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {
    case "Preset":
      m_menu_frame.backup();
      this._set_systemdata();
      break;
    case "SizeXY":
      if (m_param["SizeXY"].subitem.decide_btn && m_ret_menu_frame == MenuFramePollResult.DECIDE
        && m_menu_frame.get_current_subitem_value("AutoSize") == SizeAutoIndex.MANUAL)
      {
        m_menu_frame.backup();

//ガジェットの消去
        local _gadget_bak = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_trigger();
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_trigger( 0 );
        if (::g_title_gadget) ::g_title_gadget.onoffGadget();

        m_parent.m_motion.visible = false;

        local window_param = _setting_screen_get_window_param(::util_load_config(conv_path(CONFIG_SETTING_SCREEN_PATH)), "SizeXY");
        local subitemWindow = SettingScreenSubitemWindowFrame_motion();
        subitemWindow.init(window_param, m_param);

        m_menu_frame.close();

        subitemWindow.exec(subitemWindow, "SizeXY");

//ガジェットの戻し
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_trigger( _gadget_bak );
        if (::g_title_gadget) ::g_title_gadget.onoffGadget();

        m_parent.m_motion.visible = true;

//スキャンライン設定できるかをメニューに反映
        m_menu_frame.reset();
        m_menu_frame.open();

        this._set_systemdata();
      } else {
      }
      break;

    case "AutoSize":
    case "SizeXY":
    case "Smoothing":
    case "Scanline":
      change_gadget_trigger_off();

    default: // 設定項目
      m_menu_frame.backup();

      setting_subitem_set_value(m_param["Preset"]["subitem"], SETTING_SCREEN_PRESET_CUSTOM);
      m_old_preset = SETTING_SCREEN_PRESET_CUSTOM;
      m_menu_frame._init_param(m_param);
      m_menu_frame.reset();

      this._set_systemdata();
      break;
    }
    return true;
  }

  function is_update_item(itemkey) {
    switch(itemkey) {
    case "RotateMode":
    case "AutoSize":
    case "SizeXY":
    case "Smoothing":
    case "Scanline":
    case "Wallpaper":
    case "WallpaperONOFF":

      return true;;
    }
    return false;
  }

  function _init_by_preset() {
    local value = m_menu_frame.get_current_subitem_value("Preset");
    if (1 <= value && value <= 6) {
      this._set_preset(value-1);
    }
    m_menu_frame._init_param(m_param);
    m_menu_frame.reset();
  }

  function _init_param() {
  }
  
  function _init_index_from_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case "RotateMode":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);

          m_old_rotate = sub_index;

          break;
        case "Preset":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_preset_no();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);

          m_old_preset = sub_index;

          break;
        case "AutoSize":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_auto();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        case "SizeXY":
          break;
        case "Smoothing":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_smoothing();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        case "Scanline":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_scanline();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        case "Wallpaper":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        case "WallpaperONOFF":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper_disable();
          if (0 <= sub_index && sub_index <= 1) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        }
      }
    }
  }


  function _motion_SizeXY() {
    if (g_use_motion) {
      local index = m_param["SizeX"].subitem.index;
      local _motion = null;
      for(local i=0;i<4;i++) {
        _motion = m_menu_frame.m_motion.getLayerMotion(format("set02_state_1_%1d",i));
        if (_motion) _motion.setVariable("num",index % 10);
        index /= 10;
      }

      index = m_param["SizeY"].subitem.index;
      for(local i=0;i<4;i++) {
        _motion = m_menu_frame.m_motion.getLayerMotion(format("set02_state_2_%1d",i));
        if (_motion) _motion.setVariable("num",index % 10);
        index /= 10;
      }
    }
  }


  function _set_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case "RotateMode":
 {

            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_rot_mode(_value);
            _set_screen_parameter(m_param, false);

if (g_use_motion) {
            local _motion = m_menu_frame.m_motion.getLayerMotion("angle_select_state");
            if (_motion) {
              _motion.setVariable("setting",m_param[itemKey]["motion_var"][_value]);
              _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
            }
}

            if (m_old_rotate != _value) {
              if (m_old_rotate == 0 && (_value == 1 || _value == 2)) {//横から縦へ
                _rotate_update_subitem();

//title_gadget.jsonに記述された、縦ガジェットへ変更します
                if (m_param_gadget && "change_gadget_rotate_right_angle" in m_param_gadget)
                  change_gadget(m_param_gadget.change_gadget_rotate_right_angle);
              } else if (_value == 0) {//縦から横へ
                _rotate_update_subitem();

//title_gadget.jsonに記述された、横ガジェットへ変更します
                if (m_param_gadget && "change_gadget_rotate_none" in m_param_gadget)
                  change_gadget(m_param_gadget.change_gadget_rotate_none);
              } else {//1から２、２から１ならここ
//縦画面の向きが変わった場合、ロゴガジェットは表示したままなのでbuildGadget
if (::g_title_gadget)                ::g_title_gadget.buildGadget(::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset());

                change_gadget_trigger_off();
              }
              m_old_rotate = _value;
            }
          }
          break;
        case "Preset":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_preset_no(_value);

            local _motion = m_menu_frame.m_motion.getLayerMotion("sinmle_preset_state");
            if (_motion) {
              _motion.setVariable("setting",m_param[itemKey]["motion_var"][_value]);
              _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
            }

//スクリーンサンプルの表示
            local _table = [0,4,5,6,1,2,3];
            m_menu_frame.m_motion.setVariable("screen_sample",_table[_value % 7]);
            if (m_old_preset != _value) {
//printf(" preset m_old_preset = %d _value = %d\n",m_old_preset,_value);

              local _table_rotate = [0,1,1,1,2,2,2];//0変化なし、1横、2縦
              if (_table_rotate[_value] == 2 && m_old_rotate == 0) {
//ガジェットを縦用ガジェットに切り替えます
                _init_by_preset();

//サブアイテムのパラメータ更新
//                update_subitem_format_size();

//title_gadget.jsonに記述された、縦ガジェットへ変更します
                if (m_param_gadget && "change_gadget_rotate_right_angle" in m_param_gadget)
                  change_gadget(m_param_gadget.change_gadget_rotate_right_angle);
              } else if (_table_rotate[_value] == 1 && m_old_rotate > 0) {
//ガジェットを横用ガジェットに切り替えます
                _init_by_preset();

//サブアイテムのパラメータ更新
//                update_subitem_format_size();

//title_gadget.jsonに記述された、横ガジェットへ変更します
                if (m_param_gadget && "change_gadget_rotate_none" in m_param_gadget)
                  change_gadget(m_param_gadget.change_gadget_rotate_none);
              } else {
                _init_by_preset();
                change_gadget_trigger_off();
              }

              m_old_preset = _value;
            }
          }
          break;
        case "AutoSize":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_auto( _value );

            _set_screen_parameter(m_param, true);//sizeXYのsubitemのため、先にパラメータの更新をしておかないといけないっぽい
            _set_subitem_index__size_xy(m_param);
            _motion_SizeXY();

if (g_use_motion) {
            local index = m_menu_frame.get_base_subitem_index(itemKey);
            if (index >= 7) index = 0;
            local _motion = m_menu_frame.m_motion.getLayerMotion("set01_state");
            if (_motion) {
              _motion.setVariable("setting",m_param[itemKey]["motion_var"][index]);
              _motion.setVariable("sankaku", (_value == 3) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
            }
}

//画面サイズタイプによってガジェットを動かします
            local _title_prof = ::get_current_title_prof();
            if (::g_title_gadget && "gadget_auto_move" in _title_prof && _title_prof.gadget_auto_move)
              ::g_title_gadget.refreshGadget();
          }
          break;
        case "SizeXY":
          _motion_SizeXY();
          break;
        case "Smoothing":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_smoothing(_value);
            _set_screen_parameter(m_param, false);

if (g_use_motion) {
            local _motion = m_menu_frame.m_motion.getLayerMotion("set03_state");
            if (_motion) {
              _motion.setVariable("setting",m_param[itemKey].motion_offset + _value);
              _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
            }
}
          }
          break;

        case "Scanline":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_scanline(_value);
            _set_screen_parameter(m_param, false);

if (g_use_motion) {
            local _motion = m_menu_frame.m_motion.getLayerMotion("set04_state");
            if (_motion) {
              _motion.setVariable("setting",m_param[itemKey]["motion_var"][_value]);
              _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
            }
}
          }
          break;

        case "Wallpaper":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper( _value );
            _set_screen_parameter(m_param, false);

            if (g_use_motion) {
              local _motion = m_menu_frame.m_motion.getLayerMotion("set05_state");
              if (_motion) {
                _motion.setVariable("setting",m_param[itemKey]["motion_var"][_value]);
                _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 3 : 2 ));
              }
            }
          }
          break;

        case "WallpaperONOFF":
          {
            local _value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper_disable( _value );
            _set_screen_parameter(m_param, false);

            if (g_use_motion) {
              local _motion = m_menu_frame.m_motion.getLayerMotion("set05_state");
              if (_motion) {
                _motion.setVariable("setting",m_param[itemKey]["motion_var"][_value]);
//valueの並びが逆
                _motion.setVariable("sankaku", (_value == 0) ? 3 : ((_value == m_param[itemKey]["subitem"].form.len()-1) ? 1 : 2 ));
              }
            }
          }
          break;

        }
      }
    }

//サブアイテムのパラメータ更新
    update_subitem_format_size();
  }

  function _set_preset(_v) {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_rot_mode((_v)/3);

    m_old_rotate = _v/3;

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_auto((_v % 3 == 0) ? 5 : 3);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_smoothing((_v % 3 == 2) ? 1 : 0);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_scanline((_v % 3 == 2) ? 2 : 0);

    _init_index_from_systemdata();

    m_menu_frame.reset();

    this._set_systemdata();
  }


  function change_gadget_tab_flush() {
    local _motion = m_parent.m_motion.getLayerMotion("gadget");
    if (_motion) {
      _motion.setVariable("select", 4);
      wait(10);
      _motion.setVariable("select", 1);
    }
  }

  function change_gadget_trigger_off() {
    if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_trigger()) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_trigger( 0 );
      if (::g_title_gadget) ::g_title_gadget.onoffGadget();
      change_gadget_tab_flush();
      return true;
    } else {
      return false;
    }
  }

  function change_gadget(_gadget) {

//かならずフラッシュを一回要求させている
    if (!change_gadget_trigger_off()) {
      change_gadget_tab_flush();
    }

//ガジェットをOFFにしてから切り替える
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_preset( _gadget );
    if (::g_title_gadget) {
      ::g_title_gadget.buildGadget(_gadget);
//OFFにする
      ::g_title_gadget.onoffGadget();
    }

  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

//L2かR2を押している間、メニューモーションの表示を消します
    if (_input.key(KEY.L2) || _input.key(KEY.R2)) {
      m_menu_frame.m_motion.visible = false;
      m_parent.m_motion.visible = false;
      while (_input.key(KEY.L2) || _input.key(KEY.R2)) wait(0);
      m_menu_frame.m_motion.visible = true;
      m_parent.m_motion.visible = true;
    }

    if (m_cursor_move_count++ >= FRAME_SETTING_INFORMATION_APPEAR) {
      m_menu_frame.m_motion.setVariable("option_text_window",5);
      if ( m_menu_frame.index == INDEX_WALLPAPER) {
        m_menu_frame.m_motion.setVariable("text_window_pos",6);
      } else {
        m_menu_frame.m_motion.setVariable("text_window_pos",3);
      }
    }

    return false;
  }

  function on_move_cursor() {
    m_cursor_move_count = 0;

    if ( m_menu_frame.index == 4) {
      m_menu_frame.m_motion.setVariable("guide_state",1);
    } else {
      m_menu_frame.m_motion.setVariable("guide_state",0);
    }

//ひとまずテキストだけ設定、3秒後にウインドー表示されます
    m_menu_frame.m_motion.setVariable("option_text",200 + m_menu_frame.index -1);
    m_menu_frame.m_motion.setVariable("option_text_window",0);
    m_menu_frame.m_motion.setVariable("text_window_pos",0);
  }


  function is_mainloop_L_canceled(_input) {
    if (_input.keyPressed(KEY.L)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.L3)) return true;
    return false;
  }
  function is_mainloop_R_canceled(_input) {
    if (_input.keyPressed(KEY.R)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.R3)) return true;
    return false;
  }
};


function _set_screen_parameter(param, updateAutoSize)
{
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(); // 反映
}

function _set_subitem_index__size_xy(param)
{
  if ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) == SizeAutoIndex.MANUAL) {
    param["SizeX"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_x();
    param["SizeY"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_y();
  }
  else {
    param["SizeX"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_x();
    param["SizeY"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_y();
  }
}

function _setting_screen_get_window_param(_config_instance, _itemKey)
{
  return copy_PSBValue( _config_instance["param_subitem_window__" + _itemKey] );
}


