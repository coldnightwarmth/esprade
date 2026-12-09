//----------------------------------------------------------------------
// motion型メニュー
//----------------------------------------------------------------------

// （コールバックを受けるためのMotion派生クラス）
class CallbackMenuMotion extends Motion {
  m_names = null;
  
  constructor(layer) {
    ::Motion.constructor(layer);
    m_names = {};
  }

  function onFindMotion(params) {
    if (params.chara in m_names) {
      local func = m_names[ params.chara ];
      if (func) {
        func(params);
      }
    }
    return params;
  }

  function set_callback_chara(_chara, _func) {
    if (_chara in m_names) 
      m_names[_chara] = _func;
    else 
      m_names[_chara] <- _func;
  }

};

//------------------------------
// MenuMotion
//------------------------------

const MOTION_CHARA_BG          = "bg";
const MOTION_LABEL_BG          = "stand";

class MenuMotion extends MenuFrameBase {

  m_menu_motion   = null;
  m_motion_rsc    = null;
  m_bg_path       = null;
  m_bg_motion     = null;
  m_bg_rsc        = null;
  m_console_rsc   = null;
  m_common_config = null;
  m_info_frame    = null;
  m_new_index     = 0;
  m_no_use_info   = false;
  m_cache_console = null;
  m_hide_body     = false;

  m_secret_key_table = [
                        KEY.L,
                        KEY.R
                        ];

  constructor( _layerFolder = null, _input = null ) {
    ::MenuFrameBase.constructor(_layerFolder, _input);

    m_info_frame = MenuInfoFrame();
    m_no_use_info = false;
  }

  //------------------------------
  // 強制モーション作り直しか
  //------------------------------
  function is_need_force_rebuild() {
    for (local no = 0; no < m_secret_key_table.len(); no++) {
      if ( input.key( m_secret_key_table[no] ) ) {
        return true;  // 隠し操作を行った場合
      }
    }

    if ("motion_basename_bg" in m_common_config)
      return (m_bg_path != get_motion_path_by_environment(m_common_config.motion_basename_bg)); // 前回隠しで切り替えた場合は通常に戻す
    else
      return false;
  }

  function set_common_config(_config) {
    m_common_config = _config;
  }
  
  function set_input(_input) {
    input = _input;
  }
  
  //------------------------------
  // 初期化
  //------------------------------
  function init(_index_or_key, _param) {
    param  = _param;
    layout = get_layout(param);

    this.change_param();

    this._init_index(_index_or_key);
    this._init_cache_console();

    this.init_view();

    this._init_item_state();

    // 説明フレーム初期化
    if ( "info_frame" in m_common_config )
      this._init_custon_info_frame();
    else
      m_info_frame.init();
  }

  // BG初期化
  function _init_bg() {
    m_bg_path = get_motion_path_by_environment(m_common_config.motion_basename_bg);
    if ( "motion_basename_bg_secret" in m_common_config ) {
      local secret_table = m_common_config[ "motion_basename_bg_secret" ];
      for (local no = 0; no < secret_table.len() && no < m_secret_key_table.len(); no++) {
        if ( input.key( m_secret_key_table[no] ) ) {
          m_bg_path = get_motion_path_by_environment(secret_table[no]);
          break;
        }
      }
    }

    local motion_path = conv_path( "system/" + m_bg_path ); // bgxxはtitleリソース設定されているので、明示的にsystemを指定
    m_bg_rsc = Resource();
    m_bg_rsc.load(motion_path);
    while (m_bg_rsc.loading)
      wait(0);

    // モーションを作成
    layer.registerMotionResource(m_bg_rsc.find(motion_path), "purge"); // レイヤにモーションリソースを登録
    m_bg_motion = Motion(layer);
    m_bg_motion.visible = true;
    m_bg_motion.chara = MOTION_CHARA_BG;
    m_bg_motion.play(MOTION_LABEL_BG, 0);
  }

  // itemstate変更（内部関数）
  function _update_itemstate(_index, itemstate, _visible = true) {
    if (itemStateList) {
      // onFindMotion()の機能的に、open後の任意タイミングでの変更は
      // 期待した動作をしない。open時にしか設定できないものとしておく。
      itemStateList[_index] = itemstate;
    }
  }

  function _init_item_state() {
    // アイテムステータス
    itemStateList = null;
    itemStateList = [];
    for (local i = 0; i < param.layout.len(); i++) {
      local item = _get_item(i);

      // itemstate初期化（初期値が与えられていたらそちらを採用）
      local itemstate = MenuItemStatus.ENABLE;
      if (item) {
        if ("state" in item) 
          itemstate = item.state;
      }
      else {
        itemstate = MenuItemStatus.DISABLE;
      }
      itemStateList.append(itemstate);

      this._update_itemstate(i, itemStateList[i]);
    }
  }

  function _add_index(_adding) {
    if (0 != _adding) {
      local skip_adding = (_adding >= 0) ? 1 : -1;
      m_new_index += _adding;
      for (;;) {
        if (m_new_index < 0) {
          m_new_index += layout.len();
        }
        else if (m_new_index > layout.len() - 1) {
          m_new_index -= layout.len();
        }
        // （disableなアイテムはスキップしたい）
        local itemstate = itemStateList[m_new_index];
        if (MenuItemStatus.DISABLE != itemstate) {
          break;
        }
        m_new_index += skip_adding;
      }
    }
  }

  function _force_set_index(_index) {
    m_new_index = _index;
  }

  function _open_info_frame() {
    if (!m_no_use_info) {
      m_info_frame.open();
      m_info_frame.set_param(param, _get_itemKey(index));
    }
  }

  function _close_info_frame() {
    if (!m_no_use_info) {
      m_info_frame.close();
    }
  }

  // よく使うフォントをキャッシュしておくためのダミーのコンソールを作成して保持しておく
  function _init_cache_console() {
    m_console_rsc = Resource();
    m_console_rsc.load(conv_path(MENU_MULTI_FONT_PATH));
    while (m_console_rsc.loading)
      wait(0);

    m_cache_console = [];
    m_cache_console.append( Console(layer, m_console_rsc.find(conv_path(MENU_MULTI_FONT_PATH)), 32, 32) );
  }

  // モーションを初期化
  function init_view() {
    if (m_motion_rsc == null) {
      if ("motion_basename_bg" in m_common_config) {
        this._init_bg();
      }
      ::register_multi_motion_to_layer(layer, m_common_config, "motion_basename", null, "purge");
    }

    if (m_menu_motion == null) {
      m_menu_motion = CallbackMenuMotion(layer);
      m_menu_motion.visible = true;
      m_menu_motion.chara = param.motion_chara;	// メニューのmotionキャラ名

      this._adjust_geometry();

      // アイテムステータス
      itemStateList = [];
      for (local i=0; i<layout.len(); i++) {
        local item = this._get_item(i);

        // itemstate初期化（初期値が与えられていたらそちらを採用）
        local itemstate = MenuItemStatus.ENABLE;
        if ( item && ("state" in item) ) 
          itemstate = item.state;
        itemStateList.append(itemstate);

        this._update_itemstate(i, itemStateList[i]);
      }
    }
    else {
      if (m_menu_motion)
        m_menu_motion.stealthChara = param.motion_chara;	// メニューのmotionキャラ名
    }
  }

  //------------------------------
  // 同じ状態で再初期化
  //------------------------------
  function reinit(_index = null) {
    if (null != _index) {
      index = _index;
    }
    this.init(index, param);
  }

  function _init_custon_info_frame() {
    local x = SCREEN_XSIZE/2 * m_common_config.info_frame.center_x;
    local y = SCREEN_YSIZE/2 * m_common_config.info_frame.center_y;
    local w = SCREEN_XSIZE/2 * m_common_config.info_frame.console_w;
    local geom = null;
    if ("adjust_geometry" in m_common_config) {
      geom = m_common_config["adjust_geometry"];
    }
    else if ("adjust_geometry_sd4_3" in m_common_config && is_screen_mode_sd4_3()) {
      geom = m_common_config["adjust_geometry_sd4_3"];
    }    

    if (geom) {
      if ("info_frame" in geom) {
        x += SCREEN_XSIZE/2 * geom.info_frame.offset_x;
        y += SCREEN_YSIZE/2 * geom.info_frame.offset_y;
      }
    }    
    m_info_frame.init(x.tointeger(), y.tointeger(), w.tointeger(), m_common_config.info_frame.lines);
  }

  function _adjust_geometry() {
    local geom = null;
    if ("adjust_geometry" in m_common_config) {
      geom = m_common_config["adjust_geometry"];
    }
    else if ("adjust_geometry_sd4_3" in m_common_config && is_screen_mode_sd4_3()) {
      geom = m_common_config["adjust_geometry_sd4_3"];
    }
    
    if (geom) {
      if ("scale" in geom) {
        local sx = geom.scale.x;
        local sy = geom.scale.y;
        if (m_menu_motion)
          m_menu_motion.setZoom(sx, sy);
        if (m_bg_motion)
          m_bg_motion.setZoom(sx, sy);
      }
      if ("center" in geom) {
        local x = SCREEN_XSIZE/2 * geom.center.x;
        local y = SCREEN_YSIZE/2 * geom.center.y;
        if (m_menu_motion)
          m_menu_motion.setCoord(x, y);
        if (m_bg_motion)
          m_bg_motion.setCoord(x, y);
      }
    }
  }

  //------------------------------
  // ポーリング
  //------------------------------
  function poll() {
    local changed = MenuFramePollResult.NONE;

    if ( input.keyPressed(KEY.A) ) {
      if ( this._is_item_not_disable(index) ) {
        this.play_se_decide();
        return MenuFramePollResult.DECIDE;
      }
      else {
        this.play_se_decide_disabled();
      }
    }

    m_new_index = index;
    local adding = this.move_check(); // キー入力に合わせてインデックス更新
    if (index != m_new_index) {
      // 更新があったらモーションを切り替える
      changed = MenuFramePollResult.INDEX_CHANGED;

      this.change_index(index, m_new_index, adding);
      index = m_new_index;

      this.play_se_move();
      m_info_frame.set_param(param, _get_itemKey(index));  // 説明メッセージ更新
    }

    m_info_frame.draw();

    return changed;
  }

  function set_hide_body(_hide) {
    m_hide_body = _hide;
  }
  function is_hide_body() {
    return m_hide_body;
  }

  function change_param() {}

  function get_info_frame() {
    return m_info_frame;
  }

  function set_use_info_frame(_use) {
    m_no_use_info = !_use;
  }

  function get_use_info_frame() {
    return !m_no_use_info;
  }

  function set_3d_mode( is_3d_on ) {}
  function is_enable_change_3d_mode() { return false; }

  function is_enable_looped_change_title() {
    if ( "looped_game_select" in m_common_config )
      return m_common_config["looped_game_select"];
    else
      return true;
  }

  function move_check() {} // 入力チェック
  function screen_in()  {} // 入ってくる
  function screen_out() {} // 出ていく
  function open() {}       // 開く
  function close() {}      // 閉じる
  function change_index(_beforeIndex, _nextIndex, _adding) {} // 項目変更

  function play_se_decide() {
    ::g_menu_sound.on_enter(); // SE再生
  }
  function play_se_decide_disabled() {
    ::g_menu_sound.on_ng(); // SE再生
  }
  function play_se_move() {
    ::g_menu_sound.on_move_cursor(); // SE再生
  }
  function play_se_cancel() {
    ::g_menu_sound.on_back();  // SE再生
  }

};

//----

class MenuMotionVertical extends MenuMotion {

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
    m_menu_motion = null;  // モーションを削除
    layer.visible = false;
  }

  function open() {
    if ( null == m_menu_motion ) {
      this.screen_in();
    }
    m_menu_motion.visible = true;
    m_menu_motion.play("in", MOTION.JOIN);
    while (m_menu_motion.playing) {
      wait(0);
      if (input.keyPressed(KEY.ALL))
        break;
    }

    local motion_layer_name = _get_item(index).motion_layer;
    m_menu_motion.getLayerGetter( motion_layer_name ).motion.play("on_cursol", MOTION.STEALTH);

    _push_key_repeat( KEY.DIRECTION ); // キーリピート 設定

    this._open_info_frame();
  }

  function close() {
    this._close_info_frame();

    if (!m_menu_motion)
      return;

    _pop_key_repeat(); // キーリピート 解除

    m_menu_motion.play("out", MOTION.JOIN);
    while (m_menu_motion.playing) {
      wait(0);
      if (input.keyPressed(KEY.ALL))
        break;
    }
  }

  function change_index(_beforeIndex, _nextIndex, _adding) {
    this._change_index(this._get_item(_beforeIndex).motion_layer, "stand");
    this._change_index(this._get_item(_nextIndex  ).motion_layer, "on_cursol");
  }

  function _change_index(_layer_name, _motion_label) {
    local motion_layer = m_menu_motion.getLayerGetter( _layer_name );
    if (motion_layer)
      motion_layer.motion.play(_motion_label, MOTION.STEALTH);
    else
      printf("motion_layer %s not found!\n", _layer_name );
  }

};

//----

const LAYER_NAME_CIRCLE        = "circle_panel";
const MOTION_LABEL_BODY_STAND  = "stand";

//----

class MenuMotionVerticalNew extends MenuMotion {

  static LAYER_NAME_3D = "3d_state";

  static CHARA_NAME_3D_MODE  = "circle_button_3dmode";
  static CHARA_NAME_3D_STATE = "3d_state";

  function change_param() {
    local double_action = ("double_action" in param) ? param["double_action"] : false;
    if (double_action) {
      change_guide_key(param, "GuideBody__MENU_GENERAL_1", "GuideBody__MENU_GENERAL_UDLR");
    }

    local udr_action = ("udr_action" in param) ? param["udr_action"] : false;
    if ( udr_action && ::util_is_use_3dmode() ) {
      change_guide_key(param, "GuideBody__MENU_GENERAL_0", "GuideBody__MENU_GENERAL_UDR");
    }
  }

  function move_check() {
    local adding = 0;
    local double_action = ("double_action" in param) ? param["double_action"] : false;
    if (double_action) {
      adding = this._move_check_double_action();
    }
    else {
      adding = this._move_check_normal();
    }
    this._add_index(adding);

    return adding;
  }

  function _move_check_normal() {
    local adding = 0;
    if (input.keyPressed(KEY.UP))
      adding = -1;
    else if (input.keyPressed(KEY.DOWN))
      adding =  1;

    return adding;
  }

  function _move_check_double_action() {
    local num_center = layout.len()/2;
    local adding = 0;
    if (input.keyPressed(KEY.UP)) {
      if ( (index % num_center) == 0)
        adding = num_center - 1;
      else
        adding = -1;
    }
    else if (input.keyPressed(KEY.DOWN)) {
      if ( ((index + 1) % num_center) == 0)
        adding = -(num_center - 1);
      else
        adding =  1;
    }
    else if (input.keyPressed(KEY.RIGHT)) {
      if ( (index / num_center) != 0)
        adding = -num_center;
      else
        adding =  num_center;
    }
    else if (input.keyPressed(KEY.LEFT)) {
      if ( (index / num_center) == 0)
        adding =  num_center;
      else
        adding = -num_center;
    }

    return adding;
  }

  function screen_in() {
    layer.visible  = true;
    m_menu_motion.visible = true;
    m_menu_motion.play( MOTION_LABEL_BODY_STAND, 0 );

    if ( !::util_is_use_3dmode() )
      this._hide_3d_mode_menu();
  }

  function screen_out() {
    itemStateList = null;
    m_menu_motion = null;  // モーションを削除
    layer.visible = false;
  }

  function open() {
    if ( null == m_menu_motion ) {
      this.screen_in();
    }
    local panel_chara = LAYER_NAME_CIRCLE + param.motion_chara.slice("menu".len()); // XXX "menu"以降のキャラ名がpanelのキャラと一致している必要あり
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.stealthChara = panel_chara;
    this.change_index(index, index, 0);

    if ( !::util_is_use_3dmode() )
      this._hide_3d_mode_menu();
    
    this._push_key_repeat( KEY.DIRECTION ); // キーリピート 設定
    this._open_info_frame();
  }

  function close() {
    this._close_info_frame();
    this._pop_key_repeat(); // キーリピート 解除
  }

  function change_index(_beforeIndex, _nextIndex, _adding) {
    local index_name = _get_item(_nextIndex).motion_label;
    this._change_motion(index_name);
  }

  function _change_motion(_motion_label) {
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.play( _motion_label, MOTION.STEALTH | MOTION.JOIN );
  }

  function set_3d_mode( is_3d_on ) {
    local circle_motion = m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion;
    if (circle_motion) {
      circle_motion.getLayerGetter( LAYER_NAME_3D ).motion.play( is_3d_on ? "on" : "off" , MOTION.STEALTH | MOTION.JOIN); 
    }
  }

  function is_enable_change_3d_mode() {
    return true;
  }

  function _hide_3d_mode_menu() {
    m_menu_motion.set_callback_chara(CHARA_NAME_3D_MODE,  _hide_callback);
    m_menu_motion.set_callback_chara(CHARA_NAME_3D_STATE, _hide_callback);
  }
  function _hide_callback(_params) {
    _params.motion = "hide";
  }

};

//----

class MenuMotionCircle extends MenuMotion {

  function move_check() {
    local adding = 0;
    if (input.keyPressed(KEY.RIGHT))
      adding =  1;
    else if (input.keyPressed(KEY.LEFT))
      adding = -1;

    this._add_index(adding);

    return adding;
  }

  function screen_in() {
    // メニュー: イン
    layer.visible  = true;
    m_menu_motion.visible = true;

    // アイテムの初期選択
    local index_name = _get_item(index).motion_label;
    m_menu_motion.play("in", 0);
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.stealthMotion = index_name;

    while (m_menu_motion.playing)
      wait(0);
  }

  function screen_out() {
    if (!m_menu_motion)
      return;

    // メニュー: アウト
    m_menu_motion.play("out", MOTION.JOIN);
    while (m_menu_motion.playing)
      wait(0);

    itemStateList = null;
    m_menu_motion = null;  // モーションを削除
    layer.visible = false;
  }

  function _create_open_motion() {
    m_menu_motion.play(MOTION_LABEL_BODY_STAND, 0); // JOIN指定すると、差替前のMotionに↓のstealthが効果を及ぼしてしまうのに注意
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.stealthMotion = _get_item(index).motion_label;
  }

  function open() {
    if ( null == m_menu_motion ) {
      this.screen_in();
    }
    layer.visible  = true;
    m_menu_motion.visible = true;

    this._create_open_motion();
    this._push_key_repeat( KEY.DIRECTION ); // キーリピート 設定
    this._open_info_frame();
  }

  function close() {
    this._close_info_frame();
    this._pop_key_repeat(); // キーリピート 解除
  }

  function change_index(_beforeIndex, _nextIndex, _adding) {
    local index_name = _get_item(_nextIndex).motion_label;
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.play( index_name, MOTION.STEALTH | MOTION.JOIN );
  }

};

// ----

class MenuMotionHorizontal extends MenuMotionCircle {
  m_overrap = false;

  function init(_key, _param) {
    ::MenuMotion.init(_key, _param);
  }

  function _create_open_motion() {
    m_menu_motion.play(MOTION_LABEL_BODY_STAND); // JOIN指定すると、差替前のMotionにstealthが効果を及ぼしてしまうのに注意
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.stealthMotion = this._get_horizontal_motion_label(index);
  }

  function move_check() {
    local adding = 0;
    if (input.keyPressed(KEY.LEFT))
      adding = -1;
    else if (input.keyPressed(KEY.RIGHT))
      adding = 1;

    this._add_index(adding);

    return adding;
  }

  function change_index(_beforeIndex, _nextIndex, _adding) {
    if ( (_beforeIndex > _nextIndex && _adding > 0) || (_beforeIndex < _nextIndex && _adding < 0) ) {
      m_overrap = !m_overrap;
    }
    local motion_label = this._get_horizontal_motion_label(_nextIndex);
    m_menu_motion.getLayerGetter( LAYER_NAME_CIRCLE ).motion.play( motion_label, MOTION.STEALTH | MOTION.JOIN );
  }

  function _get_horizontal_motion_label(_index) {
    local index_name = _get_item(_index).motion_label;
    local label_suffix = "";

    if (m_overrap) {
      label_suffix = "2";
    }
    return index_name + label_suffix;
  }
};

//----

function create_menu_motion()
{
  local config = _get_main_menu_motion_config();
  local motion = null;

  switch (config.motion_mode) {
  case "vertical":
    motion = MenuMotionVertical();
    break;

  case "vertical_new":
    motion = MenuMotionVerticalNew();
    break;

  case "text":
    motion = MenuMotionText();
    break;

  case "text_with_model":
    motion = MenuMotionTextWithModel();
    break;

  case "horizontal":
    motion = MenuMotionHorizontal();
    break;

  case "circle":
  default:
    motion = MenuMotionCircle();
    break;
  }    
  
  motion.set_common_config(config);

  return motion;
}

s_is_menu_motion_vertical <- null;

function is_menu_motion_vertical()
{
  if (null == s_is_menu_motion_vertical) {
    local is_vertical = false;
    local config = _get_main_menu_motion_config();
    switch (config.motion_mode) {
    case "vertical":
    case "vertical_new":
    case "text":
    case "text_with_model":
      is_vertical = true;
      break;
    }
    s_is_menu_motion_vertical = is_vertical;
  }

  return s_is_menu_motion_vertical;
}

function get_menu_motion_config(_dev_id = 0)
{
  local title_prof;
  if (0 != _dev_id)
    title_prof = get_package_title_prof();
  else
    title_prof = get_current_title_prof();

  local config_path = conv_path( "config/menu_motion_text.psb", _dev_id );
  if ( "menu_skin_config" in title_prof ) {
    config_path = conv_path( "config/" + title_prof.menu_skin_config + ".psb", _dev_id );
  }
  return ::util_load_config(config_path).param;
}

function _get_main_menu_motion_config()
{
  return get_menu_motion_config( ::get_package_dev_id() ); // メインメニューの定義はパッケージのタイトル情報から取得
}
