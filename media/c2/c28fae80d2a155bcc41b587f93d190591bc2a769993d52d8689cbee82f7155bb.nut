//----------------------------------------------------------------------
// モードメニュー（コントローラ セッティング）
//----------------------------------------------------------------------

enum ActionId {
  ACTION_STAND,
  ACTION_ACTIVE,
  ACTION_SELECTED,
  ACTION_SELECTED_ACTIVE,
};
enum ActionIdFlag {
  ACTIVE   = 0x01, // ボタン割当済
  SELECTED = 0x02, // フォーカス中
};

enum SubItemId {
  PLAYER,
  BUTTON_CIRCLE,
  BUTTON_CROSS,
  BUTTON_TRIANGLE,
  BUTTON_SQUARE,
  BUTTON_R1,
  BUTTON_R2,
  BUTTON_R3,
  BUTTON_L1,
  BUTTON_L2,
  BUTTON_L3,
  RESET,
  EXIT,

  NUM,
};

// ----

// リリース時キャッシュするリソース
s_rsc_setting_pad_motion <- ResourceCache();

//--

function mode_setting_pad_for_pause_menu( _session, _title_standalone_control, _player_no, _play_replay )
{
  local fix_player = false;
  local use_single_input_for_fix_player = false;
  local hide_all_player = false;
  if ( _title_standalone_control && !_play_replay && !SystemEtc.isExistPrimaryController() ) {
    fix_player = true;
    if ( !_title_standalone_control.sys_is_player_assigned(_player_no) )
      _player_no = null;
    else 
      use_single_input_for_fix_player = true; // プライマリコントローラなしの環境で割り当てがある場合は、割り当てコントローラのみで操作
  }
  else if ( _session.isInNetworkGame() ) {
    fix_player = true;
    _player_no = 0; // XXX 通信プレイ中は常に1Pのキーコンフィグを参照する // _session.get_playside( _session.get_own_playerID() ) - 1;
    hide_all_player = true;
  }
  return ::mode_setting_pad(null, _player_no, fix_player, use_single_input_for_fix_player, hide_all_player );
}

function mode_setting_pad(_config_basename, _player_no = null, _fix_player = false, _use_single_input_for_fix = false, _hide_all_player = false)
{
  local menu = MenuModeSettingPad();
  menu.init(_config_basename, _player_no, _fix_player, _hide_all_player);
  local game_exit = menu.mainloop(_player_no, _fix_player, _use_single_input_for_fix);

  return game_exit;
}

// ----

function mode_setting_pad_get_config(_config_basename = null)
{
  if (null == _config_basename) {
    local config = get_menu_motion_config();
    _config_basename = ("setting_pad_config" in config) ? config.setting_pad_config : "mode_setting_pad_default";
  }

  local config_path = conv_path( "config/" + _config_basename + ".psb" );
  return ::util_load_config(config_path);
}

function mode_setting_pad_create_paramLists_btn() 
{
  local paramLists_btn = [];
  for (local player_no = 0; player_no < EmuTaskConst.PLAYER_NUM_MAX; player_no++) {
    local button_array = [];
    for (local platform_button_no = 0; platform_button_no < PlatFormButtonId.NUM; platform_button_no++) {
      local emu_button_array = [];
      for (local emu_button_no = 0; emu_button_no < EMU_BUTTON_NUM_MAX; emu_button_no++) {
        emu_button_array.append(0);
      }
      button_array.append(emu_button_array);
    }
    paramLists_btn.append( button_array );
  }
  return paramLists_btn;
}

function mode_setting_pad_platform_button_no_to_key_mask(_platform_button_no)
{
  local key_mask = 0;
  switch (_platform_button_no) {
  case PlatFormButtonId.BUTTON_CIRCLE:    key_mask = KEY.A;        break;
  case PlatFormButtonId.BUTTON_CROSS:     key_mask = KEY.B;        break;
  case PlatFormButtonId.BUTTON_TRIANGLE:  key_mask = KEY.X;        break;
  case PlatFormButtonId.BUTTON_SQUARE:    key_mask = KEY.Y;        break;
  case PlatFormButtonId.BUTTON_R1:        key_mask = KEY.R;        break;
  case PlatFormButtonId.BUTTON_R2:        key_mask = KEY.R2;       break;
  case PlatFormButtonId.BUTTON_R3:        key_mask = KEY.R3;       break;
  case PlatFormButtonId.BUTTON_L1:        key_mask = KEY.L;        break;
  case PlatFormButtonId.BUTTON_L2:        key_mask = KEY.L2;       break;
  case PlatFormButtonId.BUTTON_L3:        key_mask = KEY.L3;       break;
  }
  return key_mask;
}

// 指定したemu_keyのアサインが含まれているプラットフォームのボタンを調べる
function mode_setting_pad_get_platform_key_mask_include_emu_key(_player_no, _emu_key)
{
  local key_mask = 0;
  local paramLists_btn     = mode_setting_pad_create_paramLists_btn();
  local setting_pad_config = mode_setting_pad_get_config();

  local emu_key_index = 0;
  for (local emu_button_no = 0; emu_button_no < EMU_BUTTON_NUM_MAX; emu_button_no++) {
    if (_emu_key == setting_pad_config.emukey_subitemList_btn[emu_button_no]) {
      emu_key_index = emu_button_no;
      break;
    }
  }
  
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key(paramLists_btn, setting_pad_config.emukey_subitemList_btn);
  for (local platform_button_no = 0; platform_button_no < PlatFormButtonId.NUM; platform_button_no++) {
    if ( 0 != paramLists_btn[_player_no][platform_button_no][emu_key_index] ) {
      key_mask = key_mask | mode_setting_pad_platform_button_no_to_key_mask(platform_button_no);
    }
  }

  return key_mask;
}

// ----

class MenuModeSettingPad { 
  m_paramLists_trg = null;
  m_paramLists_IDs = null;
  m_paramLists_rpd = null;
  m_paramLists_btn = null;
  m_msgId          = null;
  m_guideId        = null;
  m_iconId         = null;

  m_title_prof = null;
  m_config = null;
  m_rsc = null;
  m_layer = null;
  m_motion = null;
  m_info_frame = null;
  m_icon_code = null;

  m_subitem_trg            = null;
  m_subitem_btn            = null;
  m_combotextIndicatorList = null;
  m_rapidIndicatorList     = null
  m_rapid_speed_menu       = null;
  m_rapid_enable           = true;

  static m_rapidFontColor = [ 0x808080ff, 0xffffffff ]; // 0:rapid_off 1:rapid_on
  static m_rapid_speed_menu_caption = "MenuItemText__OPTIONS_CONTROLLER_RAPID_SPEED_CAPTION";


  function init(_config_basename, _player_no, _fix_player, _hide_all_player) {
    this._init_work();
    this._init_frame_info();
    this._init_resource(_config_basename);
    this._init_view(_player_no, _fix_player, _hide_all_player);
  }

  function _init_work() {
    m_paramLists_trg = [];
    m_paramLists_IDs = [];
    m_paramLists_rpd = [];
    m_paramLists_btn = mode_setting_pad_create_paramLists_btn();

    for (local player_no = 0; player_no < EmuTaskConst.PLAYER_NUM_MAX; player_no++) {
      local rapid_array = [];
      for (local platform_button_no = 0; platform_button_no < PlatFormButtonId.NUM; platform_button_no++) {
        rapid_array.append(0);
      }
      m_paramLists_trg.append( player_no == 0 ? 1 : 0);
      m_paramLists_IDs.append( player_no );
      m_paramLists_rpd.append( rapid_array );
    }
  }

  function _init_frame_info() {
    m_iconId = [
                FontIconCodeIDs.CIRCLE,
                FontIconCodeIDs.CROSS,
                FontIconCodeIDs.TRIANGLE,
                FontIconCodeIDs.SQUARE,
                FontIconCodeIDs.R1,
                FontIconCodeIDs.R2,
                FontIconCodeIDs.R3,
                FontIconCodeIDs.L1,
                FontIconCodeIDs.L2,
                FontIconCodeIDs.L3,
                ];

    m_msgId          = [];
    m_guideId        = [];
    for (local index = 0; index < SubItemId.NUM; index++) {
      switch (index) {
      case SubItemId.PLAYER:
        m_msgId.append( "MenuInfoMsg__CHANGE_TARGET_SET" );
        m_guideId.append( SystemEtc.isEnableChangeControllerId() ? "GuideBody__MENU_SETTING_3" : "GuideBody__MENU_SETTING_1" );
        break;

      case SubItemId.RESET:
        m_msgId.append( "MenuInfoMsg__RESET_SETTING" );
        m_guideId.append( "GuideBody__MENU_SETTING_0" );
        break;

      case SubItemId.EXIT:
        m_msgId.append( "MenuInfoMsg__EXIT__GOTO_OPTION_MENU" );
        m_guideId.append( "GuideBody__MENU_SETTING_0" );
        break;

      default:
        m_msgId.append( "MenuInfoMsg__BUTTON_SET");
        m_guideId.append( "GuideBody__MENU_SETTING_2" );
        break;
      }
    }
  }

  function _init_resource(_config_basename) {
    m_config     = mode_setting_pad_get_config(_config_basename);
    m_title_prof = get_current_title_prof();

    // 必要なリソースをロード
    local multi_font_path  = conv_path(MENU_MULTI_FONT_PATH);
    local icon_code_path   = conv_path(CONFIG_FONT_ICON_CODE_PATH);
    m_rsc = Resource();
    m_rsc.load(multi_font_path,
               icon_code_path
               );
    while (m_rsc.loading)
      wait(0);

    // レイヤを作成
    m_layer = ScaledLayer();
    m_layer.smoothing = true; // レイヤスムージング
    local motion_path = conv_path( get_motion_path_by_environment( m_config.motion_basename ) );
    s_rsc_setting_pad_motion.init(motion_path);
    m_layer.registerMotionResource( s_rsc_setting_pad_motion.get(motion_path) ); // レイヤにモーションリソースを登録

    // モーションを作成
    m_motion = Motion(m_layer);
    m_motion.visible = false;
    m_motion.chara = m_config.motion_chara;	// メニューのmotionキャラ名
    m_motion.play(m_config.motion_label, 0);
    wait(0);

    // 説明フレームを生成
    m_info_frame = MenuInfoFrame();
    m_info_frame.init();

    m_icon_code = m_rsc.find(icon_code_path).root.icon_code;  // ボタンFontコードテーブル
  }

  function _init_view(_player_no, _fix_player, _hide_all_player) {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key(m_paramLists_btn, m_config.emukey_subitemList_btn); // paramList_btnの初期化（現在の設定をSystemDataから取得）
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_index(m_paramLists_rpd); // paramList_rpdの初期化（現在の設定をSystemDataから取得）
    m_paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs(); // paramList_IDsの初期化（現在の設定をSystemDataから取得）

    this._init_view_subitem(_hide_all_player);
    this._init_view_buttons();

    // 連射速度プルダウンメニューの生成
    ::util_load_script( conv_path("system/script/setting_pad_rapid.nut") );
    local rapidList = [];
    local rapid_speed_valList = m_title_prof.controller.rapid_speed_list; // 連射速度値リスト
    foreach (val in rapid_speed_valList) {
      rapidList.append(val.tostring() + get_item_string("MenuItemText__OPTIONS_CONTROLLER_RAPID_SPEED_UNIT"));
    }
    m_rapid_speed_menu = MenuSettingPadRapid();
    m_rapid_speed_menu.init(0, m_icon_code[m_iconId[0]], get_item_string(m_rapid_speed_menu_caption), rapidList, 0);

    if ( null == _player_no )
      _player_no = 0;
    m_subitem_trg.init( (_player_no+1) % m_subitem_trg.get_subitem_num() );	// 1P/2P

    this._update_subitem_trg( -1, true );

    if (_fix_player) 
      m_config.layername_itemList[SubItemId.PLAYER] = null;
  }

  function _init_view_subitem(_hide_all_player) {
    local playerNum = ::util_get_player_real_num();
    
    if (_hide_all_player) {
      local setter = m_motion.getLayerSetter("player");
      if (setter)
        setter.visible = false;
    }

    // サブアイテムの表示許可

    foreach (i, name in m_config.layername_subitemList_trg) {
      if (name.len()) {
        m_motion.getLayerSetter(name).visible = false;
        if (!_hide_all_player && i < playerNum) {
          m_motion.getLayerSetter(name).visible = true;
        }
      }
    }


    // Player サブアイテムの生成／初期化
    m_subitem_trg = SubItem(m_config.emukey_subitemList_btn,
                            m_title_prof.controller.use_emu_key, 
                            m_motion, 
                            m_config.layername_subitemList_trg, 
                            playerNum, 
                            m_config.motion_label_for_btn, 
                            m_paramLists_trg, 
                            null, 
                            null, 
                            true);
    m_subitem_trg.init(-1);

  }

  function _init_view_buttons() {
    m_rapid_enable = m_config.layername_subitemList_btn[ this._rapid_subitem_btn_index() ].len() > 0;

    // buttons
    m_subitem_btn = [];
    m_combotextIndicatorList = [];
    m_rapidIndicatorList = [];

    local combotextList       = "key_combo_text" in m_title_prof.controller ? m_title_prof.controller["key_combo_text"] : null;
    local rapid_speed_valList = m_title_prof.controller.rapid_speed_list; // 連射速度値リスト
    foreach (i, name in m_config.layername_itemList_btn) {
      if (name.len() == 0) {
        m_combotextIndicatorList.append(null);
        m_rapidIndicatorList.append(null);
        m_subitem_btn.append(null);
      }
      else {
        local multi_font_path  = conv_path(MENU_MULTI_FONT_PATH);
        local pos_y = m_motion.getLayerGetter(name).top - 16;

        // ボタン組み合わせ名称 インジケーター
        m_combotextIndicatorList.append( Indicator(m_layer, m_rsc.find(multi_font_path)) ); // 作成
        m_combotextIndicatorList[i].setCoord( m_config.offset_x_action_label, pos_y );      // 表示位置

        // 連射速度 インジケーター
        m_rapidIndicatorList.append( Indicator(m_layer, m_rsc.find(multi_font_path)) );     // 作成
        m_rapidIndicatorList[i].setCoord(m_config.offset_x_rapid_label, pos_y);             // 表示位置

        // サブアイテムの生成／初期化
        local motion_subitem = null;
        motion_subitem = m_motion.getLayerGetter(name).motion;
        m_subitem_btn.append( SubItem(m_config.emukey_subitemList_btn,
                                      m_title_prof.controller.use_emu_key,
                                      motion_subitem, 
                                      m_config.layername_subitemList_btn, 
                                      m_config.layername_subitemList_btn.len(), 
                                      m_config.motion_label_for_btn, 
                                      m_paramLists_btn[m_subitem_trg.get_current_index()][i], 
                                      combotextList, 
                                      m_combotextIndicatorList[i], 
                                      false) );
        m_subitem_btn[i].init(-1);
      }
    }
  }  

  function _rapid_subitem_btn_index() {
    return m_config.layername_subitemList_btn.len() - 1; // XXX 一番最後が連射設定
  }
  
  function _update_subitem_trg(adding_sub, silent) {
    m_subitem_trg.move_cursor(adding_sub, silent);
    m_subitem_trg.decide();
    this._update_subitem_param();
  }

  function _update_subitem_param() {
    foreach (i, subitem in m_subitem_btn) {
      if (subitem) {
        subitem.set_paramList( m_paramLists_btn[m_subitem_trg.get_current_index()][i] );
        subitem.init(-1);
        this._update_subitem_rapid_indicator(i);
      }
    }
  }

  function _update_subitem_rapid_indicator(_no) {
    local rapid_speed_valList = m_title_prof.controller.rapid_speed_list; // 連射速度値リスト
    // 連射速度 インジケーター 文字色
    m_rapidIndicatorList[_no].fontColor = m_rapidFontColor[0];
    if (m_paramLists_btn[m_subitem_trg.get_current_index()][_no][this._rapid_subitem_btn_index()])  {
      m_rapidIndicatorList[_no].fontColor = m_rapidFontColor[1];
    }

    // 連射速度 インジケーター 文字列
    m_rapidIndicatorList[_no].print(rapid_speed_valList[ m_paramLists_rpd[m_subitem_trg.get_current_index()][_no] ].tostring() );
  }


  // メニュー開く
  function _open(_input) {
    // メニュー: イン
    m_motion.opacity = 0;
    m_motion.visible = true;
    m_motion.animateOpacity(255, FRAME_SETTING_PAD_FADE, 0);

    m_info_frame.open(false); // 説明フレーム 開く
    while (m_motion.animating) {
      wait(0);
      if ( _input.keyPressed(KEY.ALL) ) {
        m_motion.stopAnime();
        m_motion.setOpacity(255);
        break;
      }
    }

    // 連射速度 インジケーター表示
    foreach (i, indicator in m_rapidIndicatorList) {
      if (m_rapid_enable && indicator) {
        indicator.visible = true;
      }
    }

    // ボタン組み合わせ名称 インジケーター表示
    foreach (i, indicator in m_combotextIndicatorList) {
      if (indicator) {
        indicator.visible = true;
      }
    }
  }

  function close(_input) {
    // ボタン組み合わせ名称 インジケーター非表示
    foreach (i, indicator in m_combotextIndicatorList) {
      if (indicator) {
        indicator.visible = false;
      }
    }

    // 連射速度 インジケーター非表示
    foreach (i, indicator in m_rapidIndicatorList) {
      if (indicator) {
        indicator.visible = false;
      }
    }

    // メニュー: アウト
    m_motion.animateOpacity(0, FRAME_SETTING_PAD_FADE, 0);
    m_info_frame.close(false); // 説明フレーム 閉じる
    while (m_motion.animating) {
      wait(0);
      if ( _input.keyPressed(KEY.ALL) ) {
        break;
      }
    }

    m_motion.visible = false;

  }

  function _check_move(input, _index, _cant_move) {
    local newIndex = _index;
    local decide = false;
    local cancel_abort = false;
    local adding = 0;
    local adding_sub = 0;

    if (input.keyPressed(KEY.B))
      cancel_abort = true;
    else if (input.keyPressed(KEY.A))
      decide = true;
    else if (!_cant_move) {
      if (input.keyPressed(KEY.LEFT))
        adding_sub = -1;
      else if (input.keyPressed(KEY.RIGHT))
        adding_sub = 1;
      else if (input.keyPressed(KEY.UP))
        adding = -1;
      else if (input.keyPressed(KEY.DOWN))
        adding = 1;
    }

    if (0 != adding) {
      newIndex += adding;
      newIndex = this._check_item_index(newIndex, adding);
    }
    return {decide = decide, cancel_abort = cancel_abort, adding_sub = adding_sub, newIndex = newIndex};
  }

  function _check_item_index(_index, _adding) {
    for (;;) {
      if (_index < 0) {
        _index = m_config.layername_itemList.len() - 1;
      }
      else if (_index > m_config.layername_itemList.len() - 1) {
        _index = 0;
      }
      // （disableなアイテムはスキップしたい）
      if (null != m_config.layername_itemList[_index]) {
        break;
      }
      _index += _adding ? _adding : 1;
    }
    return _index;
  }

  function _move_item_old(index) {
    // 旧選択アイテム
    local last_subitem_btn_index = 0;
    if (m_config.layername_itemList[index] && m_config.layername_itemList[index].len() > 0) {
      local motion_label = m_config.motion_label_for_btn[ActionId.ACTION_STAND];
      local layer_name   = m_config.layername_itemList[index];
      m_motion.getLayerGetter(layer_name).motion.play(motion_label, MOTION.STEALTH);
    }

    switch (index) {
    case SubItemId.PLAYER:
      m_subitem_trg.init(-1);
      break;

    case SubItemId.RESET:
    case SubItemId.EXIT:
      break;

    default:
      local subitem = m_subitem_btn[index-1];
      this._update_subitem_emu_pad_button_view(subitem, false);
      last_subitem_btn_index = subitem.get_current_index();
      subitem.init(-1);
      break;
    }
    return last_subitem_btn_index;
  }

  function _move_item_new(index, last_subitem_btn_index, _stealth) {
    // 新
    if (m_config.layername_itemList[index]) {
      if (m_config.layername_itemList[index].len()) {
        local motion_label = m_config.motion_label_for_btn[ActionId.ACTION_ACTIVE];
        local layer_name   = m_config.layername_itemList[index];
        m_motion.getLayerGetter(layer_name).motion.play(motion_label, MOTION.STEALTH);// | MOTION.JOIN);
      }
      if (!_stealth) {
        m_info_frame.set(m_msgId[index], m_guideId[index]);  // 説明メッセージ更新
      }
    }

    switch (index) {
    case SubItemId.PLAYER:
      m_subitem_trg.init(m_subitem_trg.get_current_index());
      break;

    case SubItemId.RESET:
    case SubItemId.EXIT:
      break;

    default:
      local button_subitem = m_subitem_btn[index-1];
      button_subitem.init( last_subitem_btn_index );
      this._update_subitem_emu_pad_button_view(button_subitem, true);
      break;
    }
  }

  function _move_item(_from, _to, _stealth = false) {
    local last_subitem_btn_index = this._move_item_old(_from);
    _to = this._check_item_index(_to, _to - _from);
    this._move_item_new(_to, last_subitem_btn_index, _stealth);
    return _to;
  }

  function _move_subitem(_index, _adding_sub) {
    switch (_index) {
    case SubItemId.PLAYER:
      this._update_subitem_trg(_adding_sub, false);
      break;

    case SubItemId.RESET:
    case SubItemId.EXIT:
      break;

    default:
      local subitem = m_subitem_btn[_index-1];
      this. _update_subitem_emu_pad_button_view(subitem, false);
      subitem.move_cursor(_adding_sub);
      this. _update_subitem_emu_pad_button_view(subitem, true);
      break;
    }
  }

  function _update_subitem_emu_pad_button_view(_subitem, _is_new) {
    if ( "layername_subitemList_emulator_pad_btn" in m_config ) {
      local layer_name = m_config.layername_subitemList_emulator_pad_btn[_subitem.get_current_index()];
      if (layer_name.len() > 0) {
        local active_label = _subitem.get_subitem_motion_label();
        local stand_label  = _subitem.get_subitem_motion_label_stand();
        m_motion.getLayerGetter(layer_name).motion.play(_is_new ? active_label : stand_label, MOTION.STEALTH) ;
      }
    }
  }

  function _decide_item_reset() {
    ::g_menu_sound.on_enter(); // SE再生

    local strPlaySide = format("%d", m_subitem_trg.get_current_index()+1);
    if (confirm_dialog("NoticeMsg__SETTINGS_CONTROLLER_RESET", strPlaySide)) {
      // 設定のリセット
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).reset(false, m_subitem_trg.get_current_index());

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key(m_paramLists_btn, m_config.emukey_subitemList_btn); // paramList_btnの初期化
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_index(m_paramLists_rpd); // paramList_rpdの初期化
      m_paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs(); // paramList_IDsの初期化（現在の設定をSystemDataから取得）

      this._update_subitem_param();
      result_dialog("NoticeMsg__RES_SETTINGS_CONTROLLER_RESET", strPlaySide);
    }

    return session_wait_check();
  }

  function _decide_item_button_rapid_off2on(_index) {
    local game_exit = false;
    // 説明メッセージ更新
    m_info_frame.set("MenuInfoMsg__RAPID_SPEED", "GuideBody__MENU_SETTING_0");
    m_info_frame.draw();

    // 連射速度プルダウンメニュー
    m_rapid_speed_menu.update_caption( m_icon_code[m_iconId[_index-1]], get_item_string(m_rapid_speed_menu_caption) );
    m_rapid_speed_menu.index =  m_paramLists_rpd[m_subitem_trg.get_current_index()][_index-1];
    m_rapid_speed_menu.open();
    game_exit = m_rapid_speed_menu.poll_wait();
					
    printf("canceled = %s\n", m_rapid_speed_menu.m_canceled );
    if ( !m_rapid_speed_menu.m_canceled ) {
      this._decide_item_button_default(_index);
      if ( m_paramLists_rpd[m_subitem_trg.get_current_index()][_index-1] != m_rapid_speed_menu.index )  {
        // 結果取得＆保存
        m_paramLists_rpd[m_subitem_trg.get_current_index()][_index-1] = m_rapid_speed_menu.index;
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_index(m_paramLists_rpd);
      }
    }
    m_rapid_speed_menu.close();

    m_info_frame.set(m_msgId[_index], m_guideId[_index]);  // 説明メッセージ更新

    return game_exit;
  }

  function _decide_item_button_default(_index) {
    m_subitem_btn[_index-1].decide();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_emu_key(m_paramLists_btn);
  }

  function _decide_item_button(_index) {
    ::g_menu_sound.on_enter(); // SE再生

    local game_exit = false;
    if ( (m_subitem_btn[_index-1].get_current_index() == this._rapid_subitem_btn_index()) 
        && (0 == m_paramLists_btn[m_subitem_trg.get_current_index()][_index-1][this._rapid_subitem_btn_index()]) 
        ) {
      // rapid OFF->ON 時
      game_exit = this._decide_item_button_rapid_off2on(_index);
    }
    else {
      this._decide_item_button_default(_index);
    }
    this._update_subitem_rapid_indicator(_index-1);

    return game_exit;
  }

  function _decide_item(_index, _input) {
    local loop_exit = false;
    local game_exit = false;
    switch (_index) {
    case SubItemId.PLAYER:
      break;

    case SubItemId.RESET:
      game_exit = this._decide_item_reset();
      break;

    case SubItemId.EXIT:
      ::g_menu_sound.on_enter(); // SE再生
      loop_exit = true;
      break;

    default:
      local button_subitem = m_subitem_btn[_index-1];
      game_exit = this._decide_item_button(_index);
      this. _update_subitem_emu_pad_button_view(button_subitem, true);
      break;
    }
    return {loop_exit = loop_exit, game_exit = game_exit};
  }

  function _show_bind_empty_dialog(_input, _msg, _btnstr) {
    local btnstr_index = _msg.find(_btnstr);
    local string_array = [];
    if (btnstr_index) {
      string_array.append( _msg.slice(0, btnstr_index) );
      string_array.append( _btnstr );
      string_array.append( _msg.slice(btnstr_index + _btnstr.len()) );
    }

    local dialog = IndicatorArrayDialog();
    dialog.open();
    dialog.print(string_array);
    while (1) {
      if (::g_CommonSession && session_wait_check(true))
        break;
      else if (_input.keyPressed(KEY.A))
        break;
      wait(0);
    }
    dialog.close();
  }

  function _put_bind_empty_dialog(_input, _player_id, _key_type) {
    local dialog       = NoticeDialog();
    local basestr      = dialog.ConvNoticeMsg("NoticeMsg__CONTROLLER_SETTING__NOT_SET", m_icon_code);
    local playerformat = dialog.ConvNoticeMsg("NoticeMsg__CONTROLLER_SETTING__PLAYER",  m_icon_code);
    local playerstr    = format(playerformat, _player_id + 1);
    local keystr       = m_config.noticemsg_subitemList_btn[_key_type];
    local btnstr       = null;
    local btnstr_sym   = null;
    if (typeof(keystr) == "table") {
      if ("format" in keystr) {
        local format_string = dialog.ConvNoticeMsg(keystr["format"], m_icon_code);
        btnstr_sym = dialog.ConvNoticeMsg(keystr["arg"], m_icon_code);
        btnstr = format(format_string, btnstr_sym);
      }
      else if ("basestr" in keystr) {
        basestr = dialog.ConvNoticeMsg(keystr["basestr"], m_icon_code);
        btnstr  = dialog.ConvNoticeMsg(keystr["buttonstr"], m_icon_code);
      }
    }
    else {
      btnstr = dialog.ConvNoticeMsg(keystr, m_icon_code);
    }
    local dialog_str   = null;
    switch (sys_get_language_tag()) {
    case LANGUAGE_TAG_FRENCH:
    case LANGUAGE_TAG_ITALIAN:
    case LANGUAGE_TAG_SPANISH:
      // ボタンとプレイヤーの順番が逆の言語
      dialog_str = format(basestr, btnstr, playerstr);
      break;

    default:
      dialog_str = format(basestr, playerstr, btnstr);
      break;
    }
    if (btnstr_sym)
      this._show_bind_empty_dialog(_input, dialog_str, btnstr_sym); // 高さ複数種のindicator配列を使った特殊表示
    else
      result_dialog_msg(dialog_str, 0, true); 

    return session_wait_check();  // ダイアログ表示中にセッション待ち応答があったら強制終了
  }

  function _check_bind_empty_one_emukey(_player_id, _emukeyindex, _emukeyname) {
    local chk = false;
    // プラットフォームのボタン設定状況を調べる
    foreach (platform_btn_index, name in m_config.layername_itemList_btn) {
      if ( ( !name ) || ( name == "" ) )
        continue;

      // 対象となるusekeyが設定されているか調べるためのビットデータを作る
      local bitkey = 0;
      foreach ( l, emukeyname in m_config.layername_subitemList_btn ) {
        if ( ( !emukeyname )
             || ( emukeyname == "" )
             || ( l == _rapid_subitem_btn_index() )
             ) 
          continue;

        if ( m_paramLists_btn[_player_id][platform_btn_index][l] ) {
          bitkey += (1 << l);
        }
      }
      printf("player %d EmuKeyName=%s[0x%04x] : 0x%04x %s\n", _player_id, _emukeyname, 1 << _emukeyindex, bitkey, name);

      // 対象のキーが含まれている
      if ( bitkey & (1 << _emukeyindex) ) {
        chk = true;

        // 他のemukeyと組み合わせられていれば適応外
        foreach ( l, emukeyname in m_config.layername_subitemList_btn ) {
          if ( l == _emukeyindex ) 
            continue;

          if ( ( !emukeyname )
               || ( emukeyname == "" )
               || ( l == _rapid_subitem_btn_index() )
               ) 
            continue;

          if ( bitkey & (1<<l) ) {
            chk = false;
            break;
          }
        }
      }
      if ( chk == true ) 
        break;
    }

    return chk;
  }

  // 設定を終えるタイミングで必要なキーが全て割り当てられているかをチェックする
  function _check_bind_empty(_input) {
    local loop_exit = true;
    local game_exit = false;
    local playerNum = ::util_get_player_input_num();
	local usekey = m_title_prof.controller.use_emu_key;
    if ( "must_emu_key" in m_title_prof.controller ) {
      usekey = m_title_prof.controller.must_emu_key; // 割当必須なキーが別に定義されていればそちらを使う
    }
    printf("usekey=0x%04x\n", usekey);

    for ( local pl_id = 0 ; pl_id < playerNum ; pl_id++ ) {
      // 全 emukey
      foreach ( j, emukeyname in m_config.layername_subitemList_btn ) {
        local emukey = m_config.emukey_subitemList_btn[j];
        if ( !(usekey & emukey) ) 
          continue; // 使用ボタン情報に設定されているボタンではない

        if ( ( !emukeyname )
             || ( emukeyname == "" )
             || ( j == _rapid_subitem_btn_index() )
             )
          continue;

        if ( !this._check_bind_empty_one_emukey(pl_id, j, emukeyname) ) {
          // どこにも設定されていなかったのでダイアログを表示
          loop_exit = false;
          game_exit = this._put_bind_empty_dialog(_input, pl_id, j);
          if (game_exit)
            break;
        }
      }
      if (game_exit) 
        break;
    }

    return {loop_exit = loop_exit, game_exit = game_exit};
  }

  // メインループ
  function mainloop(_player_no, _fix_player, _use_single_input_for_fix) {
    local index         = getItemKey("mode_setting_pad", 0);
    local input         = null;
    local repeat_setter = null;
    local show_only     = false;
    if (_fix_player && (null != _player_no) ) {
      if (_use_single_input_for_fix) {
        input = ::g_inputHub.inputAt( m_paramLists_IDs[_player_no] );
      }
      else {
        input = ::g_input;
      }
    }
    else {
      input = ::g_input;
      if (_fix_player) {
        show_only = true;
        index = SubItemId.EXIT;
        m_guideId[index] = "GuideBody__DECIDE_BACK";
      }
    }
    repeat_setter = input.createKeyRepeatSetter(KEY.DIRECTION, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);   // ↑↓キーリピート 設定

    index = this._move_item(0, index, true); // 初期位置変更が見えないよう開く前に移動
    this._open(input);
    index = this._move_item(index, index);   // info_frame更新

    local game_exit = false;
    local loop_exit = false;
    while (!loop_exit && !game_exit) {
      game_exit = session_wait_check();
      if (game_exit) 
        break;

      // キー入力に合わせてインデックス更新
      local move_result = this._check_move(input, index, show_only);
      local newIndex    = move_result.newIndex;

      // 更新があったらモーションを切り替える
      if (index != newIndex) {
        ::g_menu_sound.on_move_cursor();   // SE再生
        index = this._move_item(index, newIndex);
      }

      if (0 != move_result.adding_sub) 
        this._move_subitem(index, move_result.adding_sub);  // 左右が入った（サブアイテム）

      // 決定ボタンが押された
      if (move_result && move_result.decide) {
        local result = this._decide_item(index, input);
        loop_exit = result.loop_exit;
        game_exit = result.game_exit;
      }

      // キャンセルボタンが押された
      if (move_result.cancel_abort) {
        ::g_menu_sound.on_back(); // SE再生
        loop_exit = true;
      }

      if ( loop_exit == true ) {
        local result = this._check_bind_empty(input);
        loop_exit = result.loop_exit;
        game_exit = result.game_exit;
      }



      if (input.keyPressed(KEY.L)) {
        loop_exit = true;
        game_exit = 1;
      }
      if (input.keyPressed(KEY.R)) {
        loop_exit = true;
        game_exit = 2;
      }


      m_info_frame.draw();
      wait(0); // 1フレーム休む
    }

    if (game_exit) {
      // 強制終了する時は変更を巻き戻す
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).rollback();
    }

    if (loop_exit) {
      // 設定変更を完了する
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_PAD);
    }

    setItemKey("mode_setting_pad", index);

    repeat_setter = null; // ↑↓キーリピート 解除

    this.close(input);

    return game_exit;  // 終了かを返す
  }
  
};

// ----

// サブアイテム クラス
class SubItem {
  m_emukey_table  = null;
  m_usekey        = null;
  m_motion        = null;
  m_subitemList   = null;
  m_subitemNum    = null;
  m_paramList     = null;
  m_combotextList = null;
  m_indicator     = null;
  m_excl          = null;
  m_actionList    = null;
  m_index         = null;
	
  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_emukey_table, _usekey, _motion, _subitemList, _subitemNum, _actionList, _paramList, _combotextList, _indicator, _excl) {
    m_emukey_table  = _emukey_table;
    m_usekey        = _usekey;
    m_motion        = _motion;
    m_subitemList   = _subitemList;
    m_subitemNum    = _subitemNum;
    m_paramList     = _paramList;
    m_actionList    = _actionList;
    m_combotextList = _combotextList;
    m_indicator     = _indicator;
    m_excl          = _excl;

    m_index         = this._select_index(0);

    if (m_subitemNum > m_subitemList.len()) {
      m_subitemNum = m_subitemList.len();
    }
  }

  function _select_index(newIndex, adding = 1) {
    for (;;) {
      if (newIndex < 0) {
        newIndex = m_subitemNum - 1;
      }
      else if (newIndex > m_subitemNum - 1)  {
        newIndex = 0;
      }

      // （disableなアイテムはスキップしたい）
      if (m_subitemList[newIndex].len()) {
        break;
      }
      newIndex += adding;
    }

    return newIndex;
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init(currentId) {
    if (currentId >= 0 && currentId < m_subitemNum) 	{
      m_index = this._select_index(currentId);
    }

    // アイテムの初期選択
    foreach (i, param in m_paramList) {
      local actionId = (param != 0) ? ActionIdFlag.ACTIVE : 0;
      if (i == m_index && currentId >= 0) {
        actionId = actionId | ActionIdFlag.SELECTED;
      }
      if (m_motion && (i < m_subitemNum) && m_subitemList[i].len() ) {
        local layer_name = m_subitemList[i];
        m_motion.getLayerGetter(layer_name).motion.play(m_actionList[actionId], MOTION.STEALTH);
      }
    }

    // ボタン組み合わせ名称の更新
    this.update_key_info();
  }

  //------------------------------
  // ボタン組み合わせ名称の更新
  //------------------------------
  function update_key_info() {
    if (m_indicator && m_combotextList) {
      local mask = 0;
      foreach (i, param in m_paramList) {
        if ((m_usekey & param) && (param != 0))
          mask = mask | param;
      }
      local text = "";
      foreach (combotext in m_combotextList) {
        if (combotext.combo == mask) {
          text = get_item_string( combotext.text );
          break;
        }
      }
      // 文字列表示
      m_indicator.print(text);
    }
  }

  //------------------------------
  // 決定
  //------------------------------
  function decide() {
    local actionId;

    if (m_excl) {
      // サブアイテム間は排他
      foreach (i, param in m_paramList) {
        actionId = (param != 0) ? ActionIdFlag.ACTIVE : 0;
        if (i == m_index) {
          actionId = ActionIdFlag.SELECTED | ActionIdFlag.ACTIVE;
        }
        else {
          actionId = 0;
        }
        if ( m_motion && (i < m_subitemNum) && m_subitemList[i].len() ) {
          m_motion.getLayerGetter(m_subitemList[i]).motion.play(m_actionList[actionId], MOTION.STEALTH);// | MOTION.JOIN);
        }
        // param更新
        m_paramList[i] = (actionId & ActionIdFlag.ACTIVE) ? m_emukey_table[m_index] : 0;
      }
    }
    else {
      // サブアイテム間は独立（各サブアイテムでトグル操作）
      if (m_subitemList[m_index].len() && m_motion && (m_index < m_subitemNum)) {// 引っかからないと思うけど
        actionId = ( (m_paramList[m_index] != 0) ? ActionIdFlag.ACTIVE : 0) | ActionIdFlag.SELECTED;	// on_cursolだよね？
        actionId = actionId ^ ActionIdFlag.ACTIVE;
        m_motion.getLayerGetter(m_subitemList[m_index]).motion.play(m_actionList[actionId], MOTION.STEALTH);// | MOTION.JOIN);
      }
      // param更新
      m_paramList[m_index] = (m_paramList[m_index] != 0) ? 0 : m_emukey_table[m_index];
    }

    // ボタン組み合わせ名称の更新
    this.update_key_info();
  }

  //------------------------------
  // カーソル移動
  //------------------------------
  function move_cursor(adding, silent=false) {
    local actionId;
    local newIndex = m_index;

    // キー入力に合わせてインデックス更新
    if (0 != adding) {
      newIndex = this._select_index(newIndex + adding, adding);
    }

    // 更新があったらモーションを切り替える
    if (m_index != newIndex) {
      if (!silent) 
        ::g_menu_sound.on_move_cursor(); // SE再生
      actionId = (m_paramList[m_index] != 0) ? ActionIdFlag.ACTIVE : 0; // 旧選択アイテム
      if (m_motion) {
        m_motion.getLayerGetter(m_subitemList[m_index]).motion.play(m_actionList[actionId], MOTION.STEALTH);// | MOTION.JOIN);
      }

      m_index = newIndex;

      // 新
      actionId = ( (m_paramList[m_index] != 0) ? ActionIdFlag.ACTIVE : 0) + ActionIdFlag.SELECTED;
      if (m_motion) 
        m_motion.getLayerGetter(m_subitemList[m_index]).motion.play(m_actionList[actionId], MOTION.STEALTH);// | MOTION.JOIN);
    }
  }

  function get_current_index() {
    return m_index;
  }

  function set_current_index(_index) {
    m_index = _index;
  }

  function get_subitem_num() {
    return m_subitemNum;
  }

  function set_paramList(_paramList) {
    m_paramList = _paramList;
  }

  function get_subitem_motion_label() {
    local actionId = ( (m_paramList[m_index] != 0) ? ActionIdFlag.ACTIVE : 0) | ActionIdFlag.SELECTED; 
    return m_actionList[actionId];
  }

  function get_subitem_motion_label_stand() {
    local actionId = ActionId.ACTION_STAND;
    return m_actionList[actionId];
  }

};
