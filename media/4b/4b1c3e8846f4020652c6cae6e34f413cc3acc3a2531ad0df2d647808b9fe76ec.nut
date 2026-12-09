//----------------------------------------------------------------------
// モードメニュー（メイン）
//----------------------------------------------------------------------

function mode_main(_menu_motion = null)
{
  if ( ::g_wipe.getOpacity() != 0 ) 
    ::g_wipe.setDefault();

  local result;
  if ( ::is_package_use_main_menu() ) {
    local menu = MenuModeMain(_menu_motion);
    {
      local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_MAIN_MENU");
      result = menu.exec();
    }
  }
  else {
    ::util_load_script( conv_path(SCRIPT_MODE_NORMAL_PATH) );
    result = ::mode_normal(_menu_motion);
  }

  return result;
}

function mode_main_change_title_by_dev_id(_dev_id)
{
  local title_list = ::get_package_title_dev_name_list();
  for (local index = 0; index < title_list.len(); index++) {
    local title_dev_id = ::get_title_dev_id( title_list[index] );
    if (title_dev_id == _dev_id) {
      ::mode_main_change_title(index);
    }
  }
}

function mode_main_change_title(_in_pack_index)
{
  local title_list = ::get_package_title_dev_name_list();
  local dev_id     = ::get_title_dev_id( title_list[_in_pack_index] );

  ::g_menu_sound.stop_bgm(FRAME_BGM_MAIN_FADE_OUT);

  ::g_systemdata.change_title(dev_id);

  ::reinit_common_session();
  ::init_title_session();

  ::request_re_init_emulator();
  ::set_medal_system_emulator(); // 実績管理にエミュレータを通知

  ::_mode_main_set_presence_game_title(dev_id);

  ::g_menu_sound.stop_bgm();
  ::g_systemdata.update_system_all(); // 現在の設定をシステムに反映(ボリューム設定の関係で、BGMを止めてから反映)

  ::g_menu_sound.setup_main_bgm();
  while (!::g_menu_sound.is_bgm_setuped())
    wait(0);

  ::g_menu_sound.lock_bgm(false);

  ::g_menu_bg.change(true, true);
}

function mode_main_set_presence_game_title(_player_index)
{
  local dev_id = ::get_current_title_dev_id();
  ::_mode_main_set_presence_game_title(dev_id, _player_index);
}

function _mode_main_set_presence_game_title(_dev_id, _player_index = null)
{
  local in_pack_index = ::get_title_in_pack_index(_dev_id);
  local presence_id = "GAME_TITLE_" + (in_pack_index + 1).tostring();
  ::set_medal_system_context(presence_id, "CONTEXT_TYPE_GAMETITLE", _player_index);
  printf("set game title %s (player=%s)\n", presence_id, _player_index);
}

// ----

class MenuModeMain extends MenuModeBase {

  m_title_no      = 0;
  m_title_list    = null;

  static FRAME_ZOOM = 20;
  static ACCEL_ZOOM = -2;
  static VALUE_ZOOM_MOTION_SELECTING     = 1.0;
  static VALUE_ZOOM_MOTION_SELECTED      = 0.65;
  static VALUE_OFFSET_X_MOTION_SELECTING = 0.0; // 1.0で画面半分
  static VALUE_OFFSET_X_MOTION_SELECTED  = 0.4; // 1.0で画面半分

  function init() {
    m_itemKey = ::getItemKey("mode_main"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, CONFIG_MODE_MAIN_PATH);

    this._check_bypass(); // 被招待処理には中でネットワークモード起動

    if ( ::is_package_containing_multi_title() ) {
      // 最後にプレイしたタイトルに切替
      local last_dev_id = ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_last_dev_id();
      local current_dev_id = ::get_current_title_dev_id();
      if ( last_dev_id != current_dev_id && null != ::get_title_in_pack_index(last_dev_id) ) { 
        this._change_title( ::get_title_in_pack_index(last_dev_id) );
      }
      else {
        ::_mode_main_set_presence_game_title( current_dev_id );
      }
      this._check_change_to_stereo_3d();
    }
    m_title_list = ::get_package_title_dev_name_list();
    local title_num = m_title_list.len();
    m_title_no = (::get_current_title_in_pack_index() - 1 + title_num) % title_num;
  }

  function _check_change_to_stereo_3d() {
    local title_bit_flag = ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_title_bit_flag();
    if ( ::util_is_use_3dmode() 
         && !(title_bit_flag & SystemDataTitleBitFlag.NOTIFY_STEREO_3D)
         && System.getStereo3DAvailable() ) {
      // 3D対応タイトル確認ダイアログ
      local is_3d_on = ::confirm_dialog("NoticeMsg__CONFIRM_CHANGE_3D_DISPLAY_MODE");
      title_bit_flag = title_bit_flag | SystemDataTitleBitFlag.NOTIFY_STEREO_3D;
      ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_title_bit_flag(title_bit_flag);
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_default(is_3d_on) ;
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(true);
      ::g_systemdata.TryAutosave(true);
    }
    if ("set_stereo3d_param" in m_menu_motion)
      m_menu_motion.set_stereo3d_param(::g_systemdata);
  }

  function _check_bypass() {
    // 被招待処理
    if ( ::g_CommonSession.isInvited() ) {
      ::g_CommonSession.clearAcceptInvite();
      m_itemKey = "NetworkMode";

      ::util_load_script( conv_path(SCRIPT_MODE_NETWORK_PATH) );
      ::mode_network(m_menu_motion, this);
    }

    // bypass処理
    if (::g_bootup_flag) {
      // (元々はindexを想定した作りになってるので、itemKeyをindex化する)
      local w_itemKey = m_itemKey;
      if (typeof(w_itemKey) != "integer") {
        w_itemKey = get_layout_index(m_param, w_itemKey);
        if (w_itemKey == null) {
          local layout = get_layout(m_param);
          for (local no = 0; no < layout.len(); no++) {
            if (layout[no] != null) {
              w_itemKey = no;
              break;
            }
          }
        }
      }
      // boot_check時の属性によるbypass処理
      m_itemKey = this._bypass_boot_attribute(w_itemKey, m_param); // XXX 中で各モード実行
      if (typeof(m_itemKey) == "integer") {
        // menu_bypass処理
        m_itemKey = this._bypass_last_play_mode(m_itemKey, m_param); // XXX 中で各モード実行
        if (typeof(m_itemKey) == "integer") 
          m_itemKey = get_layout_value(m_param, m_itemKey);
      }
      ::g_bootup_flag = false;
    }
  }

  function change_layout() {
    for (local no = 0; no < m_param.layout.len(); no++) {
      local itemKey = m_param.layout[no];
      if (null != itemKey
          && itemKey in m_param) {

        if (m_param[itemKey].guideKey == "GuideBody__MENU_GENERAL_1"
            &&  ::is_package_containing_multi_title() ) {
          m_param[itemKey].guideKey = "GuideBody__MENU_MAIN_WITH_CHANGE_TITLE";
        }
      }
      switch (itemKey) {
      case "NetworkMode": 
        if ( ! ::util_is_use_multiplay() ) {
          m_param.layout[no] = null;
        }
        break;

      case "RankingMode": 
        if ( ::util_is_trial_version() ) {
          m_param[itemKey]["msgKey"] = "MenuInfoMsg__TRIAL_OTAMESHI";
        }
        break;

      case "BuyFullGame": 
        if ( (! ::isDebugBuild()) && (! ::util_is_trial_version()) ) {
          m_param.layout[no] = null;
        }
        break;

      case "ChangeTitle": 
        if ( ! ::is_package_containing_multi_title() ) {
          m_param.layout[no] = null;
        }
        break;

      case "Replay": 
      case "Replaydata_Start": 
        if (::get_backup_is_disabled())
          m_param[itemKey].state <- MenuItemStatus.GRAYOUT;
        break;

      case "LeaderBoard":
      case "Achievements":
        if (!::g_CommonSession.isLogining())
          m_param[itemKey].state <- MenuItemStatus.GRAYOUT;
        break;
      }
    }
  }

  function _bypass_boot_attribute(_index, param) {
    m_itemKey = _index;

    if (!::g_bootup_flag) 
      return m_itemKey;

    if (SystemEtc.isSupportInvite()) {
      if (GameContent.IsBootAttribute( BootAttribute.INVITE_MESSAGE )) {
        m_itemKey = "NetworkMode";

        print(format("+++++ bypass last play mode : %s\n", m_itemKey));
        // メニューモーション（ネットワークモード）
        ::util_load_script( conv_path(SCRIPT_MODE_NETWORK_PATH) );
        mode_network(m_menu_motion, this);
      }
      else if (GameContent.IsBootAttribute( BootAttribute.GAME_PURCHASED )) {
        m_itemKey = "PlayOtherGames";
        ::g_bootup_flag = false;

        print(format("+++++ bypass last play mode : %s\n", m_itemKey));
        // リスト選択（PLAY OTHER GAMES）
        system(conv_path("system/script/select_other_games.nut"));
        select_other_games(null);
      }
      else if (GameContent.IsBootAttribute( BootAttribute.STORE_BROWSER )) {
        m_itemKey = "PsnStore";
        ::g_bootup_flag = false;
      }
    }

    return m_itemKey;
  }

  function _bypass_last_play_mode(_index, param) {
    m_itemKey = _index;

    if (!::g_bootup_flag) 
      return m_itemKey;

    if (!::g_systemdata.get_data_setting_etc__menu_bypass()) 
      return m_itemKey;

    switch (::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_last_play_mode()) {
    case LastPlayMode.NORMAL_MODE:
      m_itemKey = "NormalMode";

      print(format("+++++ bypass last play mode : %s\n", m_itemKey));
      m_child_result = this._play_normal_mode(); // ノーマルモード開始
      break;

    case LastPlayMode.QUICK_MATCH:
    case LastPlayMode.COOP_MATCH:
    case LastPlayMode.PLAYER_MATCH:
    case LastPlayMode.CUSTOM_SEARCH:
    case LastPlayMode.CREATE_SESSION:
      m_itemKey = "NetworkMode";

      print(format("+++++ bypass last play mode : %s\n", m_itemKey));
      m_child_result = this._play_network_mode(); // ネットワークモード開始
      break;

    case LastPlayMode.RANKING_ATTACK:
      m_itemKey = "RankingMode";
      printf("+++++ bypass last play mode : %s\n", m_itemKey);
      m_child_result = this._play_ranking_mode();
      break;
    }

    return m_itemKey;
  }

  // ----
  
  function is_enable_cancel() {
    return false;
  }

  function change_menu_motion(_menu_motion) {
    if ( util_is_use_3dmode() ) {
      local mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode();
      local is_3d_on = false;
      if (mode != M2Epi3DMode.NONE) {
        is_3d_on = true;
        if ( mode == M2Epi3DMode.FRAMEPACKING ) {
          if ( !System.getStereo3DAvailable() ) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_default(is_3d_on);
          }
        }      
      }
      _menu_motion.set_3d_mode( is_3d_on );
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(true); // 反映
    }
  }

  function mainloop_begin() {
    ::g_menu_sound.lock_bgm(false); // （bypassでNORMAL MODEに直接飛ぶ可能性があるのでココで）メニューBGM 再生
    this.open(true);
    this.change_title_view(1);
    this.zoom_selected_title_view();

    if ( ::util_is_trial_version() ) {
      result_dialog("NoticeMsg__TITLE_WARNING_TRIAL_VERSION");
    }
  }
  
  function mainloop_end() {
    this.close(true);
    if (SessionWaitCheckResult.ACCEPT_INVITE_RESET != m_loop_result) // 被招待リセット時はすぐに戻って来るのでメニューBGMは止めない
      ::g_menu_sound.lock_bgm(true, FRAME_BGM_MAIN_FADE_OUT); // メニューBGM 停止

    ::setItemKey("mode_main", m_itemKey);
  }

  function mainloop_action(_input) {
    local use_3dmode = util_is_use_3dmode() && m_menu_motion.is_enable_change_3d_mode();
    if ( use_3dmode && _input.keyPressed(KEY.RIGHT) ) {
      this._exec_SelectMode3D();
    }
    else if ( this._is_return_to_title_screen(_input) ) {
      if ( ::confirm_dialog( "NoticeMsg__CONFIRM_RETURN_TO_TITLE" ) ) {
        return true;
      }
    }
    else {
      if ( ::is_package_containing_multi_title() && m_title_list.len() > 1 ) {
        this._check_change_title(_input);
      }
    }
    return false;
  }

  // --

  function _is_return_to_title_screen(_input) {
    return _input.keyPressed(KEY.B) && ( ::isDebugBuild() || ::util_is_exist_title_screen() );
  }

  function _check_change_title(_input) {
    if ( _input.keyPressed(KEY.L) ) {
      ::g_menu_sound.on_value_dec();
      this._exec_ChangeTitle(-1);
    }
    else if ( _input.keyPressed(KEY.R) ) {
      ::g_menu_sound.on_value_inc();
      this._exec_ChangeTitle(1);
    }
  }

  function is_enable_looped_change_title() {
    return m_menu_motion.is_enable_looped_change_title();
  }

  function change_title() {
    this._change_title( m_title_no );
    this._check_change_to_stereo_3d();
  }

  function _change_title(_title_no) {
    ::mode_main_change_title(_title_no);
  }

  function zoom_selected_title_view() {
    if ( "zoom_change_title" in m_menu_motion )
      m_menu_motion.zoom_change_title(FRAME_ZOOM, ACCEL_ZOOM, VALUE_OFFSET_X_MOTION_SELECTED, 0.0, VALUE_ZOOM_MOTION_SELECTED, true, m_title_no); 
  }

  function zoom_selecting_title_view() {
    if ( "zoom_change_title" in m_menu_motion )
      m_menu_motion.zoom_change_title(FRAME_ZOOM, ACCEL_ZOOM, VALUE_OFFSET_X_MOTION_SELECTING, 0.0, VALUE_ZOOM_MOTION_SELECTING, false, m_title_no);
  }

  function change_title_view(_adding) {
    local title_num = m_title_list.len();
    m_title_no = ( (m_title_no + _adding) + title_num ) % title_num;
    if ( "change_title" in m_menu_motion )
      m_menu_motion.change_title(m_title_no, _adding);
  }

  function change_title_view_after_invited(_in_pack_index) {
    m_title_no = _in_pack_index;
    local adding = 1;
    if ( "change_title" in m_menu_motion )
      m_menu_motion.change_title(m_title_no, adding);
    this. zoom_selected_title_view();
  }

  function _exec_NormalMode() {
    ::util_set_auto_pad_id(KEY.A);

    this.close(true);

    m_child_result = this._play_normal_mode();

    this.open(true);
  }

  function _exec_NetworkMode() {
    if (!::g_CommonSession.checkPrivilege())
      return; // マルチプレイ不可能なら戻る

    this.close();

    m_child_result = this._play_network_mode();

    this.open();
  }

  function _exec_GamePlay() {
    this.close();

    ::util_load_script( conv_path("system/script/mode_game_play.nut") );
    m_child_result = mode_game_play(m_menu_motion);
    
    this.open();
  }

  function _exec_RankingMode() {
    this.close();

    m_child_result = this._play_ranking_mode();

    this.open();
  }

  function _exec_Settings() {
    this.close();

    // メニューモーション（オプション）
    ::util_load_script( conv_path(SCRIPT_MODE_OPTION_PATH) );
    m_child_result = mode_option(m_menu_motion);

    this.open();
  }

  function _exec_Replay() {
    this.close();

    // メニューモーション（リプレイ）
    ::util_load_script( conv_path(SCRIPT_MODE_REPLAY_PATH) );
    m_child_result = mode_replay(m_menu_motion);

    this.open();
  }

  function _exec_Replaydata_Start() {
    local res = ::load_replay_data();
    if (res) {
      local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
      local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_REPLAY");
      this.close(true);
      
      do {
        m_child_result = ::play_replay_on_replay_struct();
      } while ( m_child_result == GAME_EXIT_RESULT_REPLAY_NEXT );
      
      this.open(true);
    }
    ::hookEmulateOriginalBug(); // Original Bug Emulate フック解除
  }

  function _exec_Information() {
    this.close();

    // メニューモーション（MISC）
    ::util_load_script( conv_path(SCRIPT_MODE_MISC_PATH) );
    m_child_result = mode_misc(m_menu_motion);

    this.open();
  }

  function _exec_PsnStore() {
    // PS3のみ
    if (confirm_dialog("NoticeMsg__CONFIRM_GO_TO_PLAYSTATION_STORE")) {
      // ネットワーク接続確認
      if (::checkStartNetwork(false) != 0) {
      }
      else {
        ::g_wipe.open(true, 30, 0x00ff);
						
        local res = false;
        local prof = get_system_prof();
        if (prof) {
          local store_browse_id = prof.root["store_browse_id"][get_package_regionTag()];
          printf("store_browse_id : %s\n", store_browse_id);
							
          // （暫定）
          res = GameContent.execStoreBrowseByCategoryID(store_browse_id);
        }
        // 成功したらゲーム終了要求イベントが発生しているハズ
        if (res) 
          while (1) 
            wait(0);	// 無限待ち
						
        ::g_wipe.close(true, 30, 0x0000);
      }
    }
  }

  function _exec_PlayOtherGames() {
    this.close(true);

    // リスト選択（PLAY OTHER GAMES）
    ::util_load_script( conv_path("system/script/select_other_games.nut") );
    m_child_result = select_other_games(null);

    this.open(true);
  }

  function _exec_LeaderBoard() {
    ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
    if ( !::mode_ranking_is_network_ok_with_sign_in(true) ) // サインインしているかチェックして、していない場合はサインインを試みる
      return; // サインインしていなければ戻る

    this.close();

    m_child_result = ::mode_ranking_show_leaderboard_standalone( m_menu_motion );

    this.open();
  }

  function _exec_Achievements() {
    show_medal_system_profile();
  }

  function _exec_HelpAndOptions() {
    this.close();

    ::util_load_script( conv_path("system/script/mode_help_and_options.nut") );
    m_child_result = mode_help_and_options(m_menu_motion);

    this.open();
  }

  function _exec_ChangeTitle(_pre_adding = 0) {
    m_menu_motion.set_force_show_game_select(true);
    this.close();

    m_menu_motion.set_hide_body(true);
    local mode_change_title = MenuModeChangeTitle(m_menu_motion, _pre_adding);
    mode_change_title.set_parent(this);
    m_child_result = mode_change_title.exec();
    m_menu_motion.set_hide_body(false);

    this.open();
    m_menu_motion.set_force_show_game_select(false);
  }

  function _exec_BuyFullGame() {
    local pad_id = ::util_get_start_pad_id(KEY.A);

    this.close();

    ::util_buy_full_game(pad_id);

    this.open();
  }

  function _exec_QuitGame() {
    this.close();

    if ( ::util_is_trial_version() ) {

      local result = letsbuy_dialog("NoticeMsg__LETS_BUY_2", "GuideBody__LETS_BUY_WITH_QUIT_AND_BACK_TO_MENU", true);
      switch (result) {
      case LetsBuyDialogResult.DECIDE:
        SystemEtc.ExitGame();
        break;
      }
    }
    else if ( confirm_dialog("NoticeMsg__QUIT_GAME" ) ) {
      SystemEtc.ExitGame();
    }

    this.open();
  }

  function _exec_SelectMode3D() {
    this.close();

    local mode_3d = MenuMode3D(m_menu_motion);
    m_child_result = mode_3d.mainloop();

    this.open();
  }

  function _play_normal_mode() {
    // ノーマルモード開始
    ::util_load_script( conv_path(SCRIPT_MODE_NORMAL_PATH) );
    local result = ::mode_normal(m_menu_motion);
    
    return result;
  }

  function _play_network_mode() {
    // ネットワークモード開始
    ::util_load_script( conv_path(SCRIPT_MODE_NETWORK_PATH) );
    local result = ::mode_network(m_menu_motion, this);
    
    return result;
  }

  function _play_ranking_mode() {
    ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
    local result = ::mode_ranking(m_menu_motion);

    return result;
  }

};

// ----
// ゲーム切替メニュー

class MenuModeChangeTitle extends MenuModeBase {

  m_parent = null;
  m_pre_adding = 0;
  m_old_title_no = 0;
  m_repeat_setter = null;

  constructor(_menu_motion, _pre_adding = 0) {
    MenuModeBase.constructor(_menu_motion);
    m_pre_adding = _pre_adding;
  }

  function init() {
    m_itemKey = ::getItemKey("mode_change_title"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "system/config/mode_change_title.psb");
  }

  function set_parent(_parent) {
    m_parent = _parent.weakref();
  }

  function is_loop_result_end(_loop_result) {
    if (true == _loop_result)
      return true;
    
    return ::MenuModeBase.is_loop_result_end(_loop_result);
  }

  function mainloop_begin() {
    m_parent.zoom_selecting_title_view();
    m_old_title_no = m_parent.m_title_no;
    if (m_pre_adding) {
      m_parent.change_title_view(m_pre_adding);
    }
    this.open();
    m_repeat_setter = ::g_input.createKeyRepeatSetter(KEY.DIRECTION|KEY.L|KEY.R, FRAME_KEY_REPEAT_FIRST, 20);
  }
  
  function mainloop_end() {
    m_repeat_setter = null;
    if (m_old_title_no != m_parent.m_title_no) {
      m_parent.change_title_view( m_old_title_no - m_parent.m_title_no );
    }
    m_parent.zoom_selected_title_view();
    this.close();
    ::setItemKey("mode_change_title", m_itemKey);
    m_parent = null;
  }

  function mainloop_action(_input) {
    if ( _input.keyPressed(KEY.L|KEY.LEFT) ) {
      if ( m_parent.is_enable_looped_change_title() || m_parent.m_title_no > 0 ) {
        ::g_menu_sound.on_value_dec();
        m_parent.change_title_view(-1);
      }
    }
    else if ( _input.keyPressed(KEY.R|KEY.RIGHT) ) {
      if ( m_parent.is_enable_looped_change_title() || m_parent.m_title_no < (m_parent.m_title_list.len()-1) ) {
        ::g_menu_sound.on_value_inc();
        m_parent.change_title_view(1);
      }
    }

    return false;
  }

  function _exec_Decide() {
    m_parent.zoom_selected_title_view();
    if (m_old_title_no != m_parent.m_title_no) {
      m_parent.change_title();
    }
    m_child_result = true;
    m_old_title_no = m_parent.m_title_no;
  }
      
};

// ----
// トップ用3D切替メニュー

class MenuMode3D {
  m_param      = null;
  m_menu_motion = null;
  m_info_flag  = false;

  static m_itemKey = "3DMode";
  
  function constructor(_menu_motion) {
    local path = conv_path("system/config/mode_main.psb");
    local rsc = Resource();
    rsc.load(path);
    while (rsc.loading)
      wait(0);
    m_param = copy_PSBValue(rsc.find(path).root.param_3d);

    m_menu_motion = _menu_motion;
    m_menu_motion.init(m_itemKey, m_param);
  }
  
  function _open() {
    m_info_flag = m_menu_motion.get_use_info_frame();
    m_menu_motion.set_use_info_frame(false);
    m_menu_motion.open();
  }
  function _close() {
    m_menu_motion.close();
    m_menu_motion.set_use_info_frame(m_info_flag);
  }
  
  function mainloop() {
    this._open();

    local is_3d_on = false;
    if ( System.getStereo3DAvailable() ) {
      is_3d_on = confirm_dialog("NoticeMsg__CONFIRM_CHANGE_3D_DISPLAY_MODE");
    }
    else {
      is_3d_on = confirm_dialog("NoticeMsg__CONFIRM_CHANGE_3D_MODE");
    }
	::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_default(is_3d_on) ;
    m_menu_motion.set_3d_mode( is_3d_on );

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(true); // 反映

    this._close();
  }

};
