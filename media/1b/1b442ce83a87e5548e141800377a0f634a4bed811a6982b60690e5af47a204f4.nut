//----------------------------------------------------------------------
// pause（メイン）
//----------------------------------------------------------------------

const PAUSE_MENU_MODE_SELECT_MENU_PUSH_STATE = 4;
const PAUSE_MENU_MODE_SELECT_MENU_PUSH_TIME = 60;

g_pause_menu <- null;

function pause_main(_session, _play_replay = false, _replay_mode = BackupGameMode.NORMAL, _disable_state_save = false, _title_control = null, _title_gadget = null, _pause_pad_id = null)
{
  g_pause_menu = MenuPauseMain(_session, _play_replay, _replay_mode, _disable_state_save, _title_control, _title_gadget);
  return g_pause_menu.exec();
}

// --

class MenuPauseMain extends MenuSettingBase {

  m_play_replay        = null;
  m_replay_mode        = null;
  m_disable_state_save = null;
  m_title_control      = null;
  m_title_gadget       = null;
  m_cold_reset         = null;

  m_state_save_no      = 0;
  m_state_load_no      = 0;
  m_restart_point      = 0;

  m_gadget_mode        = null;

  m_use_motion_menu = true;

  m_game_mode = 0;
  m_bgm_set = 0;
  m_motion_information = null;
  m_input_back = [];

  constructor(_session, _play_replay = false, _replay_mode = BackupGameMode.NORMAL, _disable_state_save = false, _title_control = null, _title_gadget = null) {
    MenuSettingBase.constructor(_session, null, true);

    m_play_replay        = _play_replay;
    m_replay_mode        = _replay_mode;
    m_disable_state_save = _disable_state_save;
    m_title_control      = _title_control;
    m_title_gadget       = _title_gadget;
    m_cold_reset         = false;

    m_input_back = [null,null];
  }

  function init() {
    ::g_emu_task.updateEmuScreen(); // XXX これが有効なタイトルがスクリーン設定で1フレーム進んでしまうのを予め進めることで回避(ただしリプレイ一時停止中ポーズから開くと1進んでしまう)

    wait();//セレクトでそのままクローズしてしまう対策

    if ( ::g_replay_control ) {
      ::g_replay_control.pause_set(true);
    }

    if (!::g_replay_end_bypass) {
      m_itemKey = ::getItemKey("pause_main", "Resume");           // 開始itemKey（もしくはindex値)
    } else {
      // リプレイからのメニューバイパス
      if (::g_replay_back_menu == REPLAY_BACK_REPLAYMENU)
        m_itemKey = ::getItemKey("pause_main", "Materials");      // 開始itemKey（もしくはindex値)
      else
      if (::g_replay_back_menu == REPLAY_BACK_RANKINGMENU)
        m_itemKey = ::getItemKey("pause_main", "RankingViewer");  // 開始itemKey（もしくはindex値)
      else
        m_itemKey = ::getItemKey("pause_main", "Resume");         // 開始itemKey（もしくはindex値)
    }

    local _config_file = "config/pause_main.psb"
//タイトル固有のポーズメニュー用コンフィグを使うか
    local _title_prof = ::get_current_title_prof();
    if ( "use_title_pause_main_config" in _title_prof && _title_prof.use_title_pause_main_config) {
      _config_file = conv_path("config/title_pause_main.psb");
    }
    this.init_param(m_itemKey, _config_file);
    this._init_menu(); // layout変更
    init_reset_emulator_count(); // emulatorリセットカウント初期化

    if ( !m_play_replay ) {
      ::g_systemdata.capture_system_all(); // システム状態をsystemdataに取得
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.set_cursor_move_cb(set_cursor_slot_data);

    m_motion_information = Motion(m_menu_frame.layer);
    m_motion_information.visible = true;
    m_motion_information.chara = "text_pause";
    m_motion_information.play("state", 0);
    m_motion_information.setVariable("pause_text_window", 3);
    m_motion_information.setCoord(0,400);
    m_motion_information.priority = 350;

    if (::g_replay_end_bypass) {
      m_bypass_menu_frame = true;
    } else {
      ::g_replay_play = false;
      // ポーズに入る前のガジェットモードを保存
      if (m_title_control) {
        ::g_mode_gadget = m_title_control.get_gadget_mode();
      }
    }

    // ステートセーブ禁止期間か
    if ( m_disable_state_save )
      m_menu_frame.m_motion.setVariable("restart_gray out",1);
    else
      m_menu_frame.m_motion.setVariable("restart_gray out",0);

//コントローラ割り付けによる、ポーズメニュークローズ用INPUTの再設定
    func_controler_assign(m_input_back);

    if (m_title_gadget) {
      m_title_gadget.pauseGadget();
    }
  }

  function _init_mode() {
//ゲームセッティングからゲームモード、BGMを取得してパラメータセット
    local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
    if (0 <= sub_index) {
      setting_subitem_set_value(m_param["GameMode"]["subitem"], sub_index);

      m_game_mode = sub_index;
    }
    sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("bgmMode");
    if (0 <= sub_index) {
      setting_subitem_set_value(m_param["bgmMode"]["subitem"], sub_index);

      m_bgm_set = sub_index;
    }
  }

  function _init_menu() {
    _init_mode()

//クイックセーブロード、最後にセーブした位置にします
//stateadd ３０のあまりにしておきます
    local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_last_file_id_state();
    if (0 <= sub_index) {
       if (sub_index / STATE_SEGMENT_SIZE == m_game_mode) {
         setting_subitem_set_value(m_param["StateSave"]["subitem"], sub_index % STATE_SEGMENT_SIZE);
         setting_subitem_set_value(m_param["StateLoad"]["subitem"], sub_index % STATE_SEGMENT_SIZE);
       } else {
         setting_subitem_set_value(m_param["StateSave"]["subitem"], 0);
         setting_subitem_set_value(m_param["StateLoad"]["subitem"], 0);
       }
    }

    m_param["StateSave"].state <- MenuItemStatus.ENABLE;
    m_param["StateLoad"].state <- MenuItemStatus.ENABLE;

    // ステートセーブ禁止期間か
    if ( m_disable_state_save ) {
      m_param["StateSave"].state <- MenuItemStatus.GRAYOUT;

//リスタートもプレイ中だけにします
      m_param["RestartGame"].state <- MenuItemStatus.GRAYOUT;
    }

    this._change_layout_return_to();
  }


  function _change_layout_return_to() {
    if ( !::is_package_use_main_menu() ) {
      ::remove_layout(m_param, "ReturnTo_MainMenu");
    }
    else if ( m_play_replay ) {
      m_param["Resume"]["text"] = "MenuItemText__PAUSE_COMMON_RETURN_TO_REPLAY_PLAY"; // 「ゲームに戻る」テキストを「リプレイに戻る」に置き換え
      ::change_layout(m_param, "ResetGame", "ResetPlayReplay");
      if ( SystemEtc.hasReplayChildMenu() )
        ::change_layout(m_param, "ReturnTo_MainMenu", "ReturnTo_ReplayMenu");
      else {
        ::change_layout(m_param, "ReturnTo_MainMenu", "QuitReplay");
      }
    }
    else {
      ::remove_layout(m_param, "PlayReplay_Another");

      if (System.getSpec() != "nx")
      switch (m_session.GetMode()) {
      case SessionOperateTypes.CUSTOM_SEARCH:
        ::change_layout(m_param, "ReturnTo_MainMenu", "ReturnTo_CustomSearch");
        break;

      case SessionOperateTypes.CREATE_SESSION:
      case SessionOperateTypes.WAIT_IV_RESULT:
        ::change_layout(m_param, "ReturnTo_MainMenu", "ReturnTo_CreateMatch");
        break;

      default:
        // ::change_layout(m_param, "ReturnTo_MainMenu", "ReturnTo_MainMenu");
        break;
      }
    }
  }

  function _motion_restart() {
    local _value = m_menu_frame.get_current_subitem_value("RestartGame");
    m_restart_point = _value;
    local _motion = m_menu_frame.m_motion.getLayerMotion("restart_setting");
    if (_motion) {
//ステートロードされている場合、リスタートポイントがロード地点になる
      if (g_state_quick_loaded) {
        _motion.setVariable("restart_set", 2 + m_param["RestartGame"].motion_offset);
        _motion.setVariable("sankaku", 0 );
      } else {
        if (g_state_struct_restart_captured[0] == false) {
          _motion.setVariable("restart_set", 1 + m_param["RestartGame"].motion_offset);
          _motion.setVariable("sankaku", 0 );
        } else {
          _motion.setVariable("restart_set",_value + m_param["RestartGame"].motion_offset);
          _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value == 1) ? 3 : 2) );
        }
      }
    }
  }
  function _motion_statesave() {
    local _value = m_menu_frame.get_current_subitem_value("StateSave");
    local _motion = m_menu_frame.m_motion.getLayerMotion("quick_save_setting");
    if (_motion) {
      local _motion_num = _motion.getLayerMotion("num_0x");
      if (_motion_num) _motion_num.setVariable("num",(_value+1) % 10);
      _motion_num = _motion.getLayerMotion("num_x0");
      if (_motion_num) _motion_num.setVariable("num",((_value+1)/10) % 10);
      _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value == STATE_SEGMENT_SIZE - 1) ? 3 : 2) );
    }
    m_state_save_no = _value;

    // ステートセーブ禁止期間か
    if ( m_disable_state_save )
      m_menu_frame.m_motion.setVariable("qs_gray_out ",30);
    else
      m_menu_frame.m_motion.setVariable("qs_gray_out ",0);
  }
  function _motion_stateload() {
    local _value = m_menu_frame.get_current_subitem_value("StateLoad");
    local _motion = m_menu_frame.m_motion.getLayerMotion("quick_load_setting");
    if (_motion) {
      local _motion_num = _motion.getLayerMotion("num_0x");
      if (_motion_num) _motion_num.setVariable("num",(_value+1) % 10);
      _motion_num = _motion.getLayerMotion("num_x0");
      if (_motion_num) _motion_num.setVariable("num",((_value+1)/10) % 10);
      _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value == STATE_SEGMENT_SIZE - 1) ? 3 : 2) );
    }
    m_state_load_no = _value;
  }
  function _motion_bgmMode(sankaku = false) {
//セーブデータではなく、ローカルにあるbgm_setを使います
    local _value = m_bgm_set;

    local _title_prof = ::get_current_title_prof();
    if ( "pause_menu_bgm_set_variable_list" in _title_prof) {
      _value = _title_prof.pause_menu_bgm_set_variable_list[m_game_mode];
    }

//BGMのモーション並びを定義できるようにしました
    if ( "pause_menu_bgm_set_variable_list_bgmset" in _title_prof) {
      _value = _title_prof.pause_menu_bgm_set_variable_list_bgmset[m_bgm_set];
    }

    m_menu_frame.m_motion.setVariable("bgm_set",_value);

    local _motion = m_menu_frame.m_motion.getLayerMotion("bgm_set");
    if (_motion) {
      if (sankaku) {
        if (BGM_SWEEP_OK)
          _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value == 3) ? 3 : 2) );
        else
          _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value == 2) ? 3 : 2) );
      } else {
        _motion.setVariable("sankaku", 0 );
      }
    }
  }
  function _motion_GameMode(sankaku = false) {
//セーブデータではなく、ローカルにあるgame_modeを使います
    local _value_table = [1,2,0,3 ,4];//追加ゲームモードに対応、従来タイトルに問題はありません
    local _value = _value_table[m_game_mode];

    local _title_prof = ::get_current_title_prof();
    if ( "pause_menu_game_mode_variable_list" in _title_prof) {
      _value = _title_prof.pause_menu_game_mode_variable_list[m_game_mode];
    }

    m_menu_frame.m_motion.setVariable("game_mode",_value);

    local _motion = m_menu_frame.m_motion.getLayerMotion("game_mode");
    if (sankaku) {
      if (_motion) _motion.setVariable("sankaku",( _value == 0) ? 1 : ( (_value < FixedRankMode.ENUM_MAX_NUM - 1) ? 2 : 3) );
    } else {
      if (_motion) _motion.setVariable("sankaku", 0 );
    }
  }

  function mainloop_begin() {
    local _open = ::g_replay_end_bypass ? false : true;
//専用の関数を使ってオープン制御します
    local _title_prof = ::get_current_title_prof();
    if ( "use_pause_menu_open_custom_function" in _title_prof && _title_prof.use_pause_menu_open_custom_function &&
      pause_menu_open_custom_function()) {
      _open = false;
    }
    this.open(false, _open);

    _motion_bgmMode();
    _motion_GameMode();

    _motion_restart();
    _motion_statesave();
    _motion_stateload();

//カーソル位置位置がクイックセーブロードだったら、情報表示を更新しておきます
    if (m_itemKey == "StateSave") this.set_state_info(m_state_save_no);
    if (m_itemKey == "StateLoad") this.set_state_info(m_state_load_no);

    this.on_move_cursor();

if (!isMasterBuild() && ::System.getSpec() == "win") {//開発中用、WIN版でマスターではない場合、ポーズメニューオープン時セーブ
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_HISTORY);
    if (::g_systemdata.IsRequestedAutosave()) {
//ポーズメニュー中はエミュポーズ済み
      ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }
}

//専用の関数を使ってオープン制御します
    local _title_prof = ::get_current_title_prof();
    if ( "use_pause_menu_open_custom_function" in _title_prof && _title_prof.use_pause_menu_open_custom_function &&
      pause_menu_open_custom_function()) {
      this.close();
    }
  }

  function on_move_cursor() {
    m_motion_information.setVariable("pause_text",m_menu_frame.index + 1);
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("pause_main", m_itemKey);

/// XXX isshiki
    // ポーズメニューから戻った時のガジェットを制御
    if (!::g_replay_is_start) {
      if (m_title_control && ::g_mode_gadget) {
        m_title_control.set_gadget_mode(::g_mode_gadget);
        printf("gadget mode : ");

        if ("m_gadget_select" in m_title_control && m_title_control.is_gadget_select()) { printf("select."); m_title_control.m_gadget_select = true; }

        if (m_title_control.is_gadget_play() && "m_gadget_play" in m_title_control) { printf("play."); m_title_control.m_gadget_play = true; }
        if (m_title_control.is_gadget_logo() && "m_gadget_logo" in m_title_control) { printf("logo."); m_title_control.m_gadget_logo = true; }
        if (m_title_control.is_gadget_demo() && "m_gadget_demo" in m_title_control) { printf("demo."); m_title_control.m_gadget_demo = true; }
        if (::g_replay_play) {
          // ムービー系は一度でリプレイを再生したら別のガジェットに変更
          if (m_title_control.is_gadget_opening() && "m_gadget_opening" in m_title_control) { printf("opening."); m_title_control.set_gadget_mode_demo(); m_title_control.m_gadget_demo = true; }
          if (m_title_control.is_gadget_ending()  && "m_gadget_ending"  in m_title_control) { printf("ending.");  m_title_control.set_gadget_mode_play(); m_title_control.m_gadget_play = true; }
        }
        printf("\n");
        ::g_mode_gadget = null;
      }
      ::g_replay_play = false;

      // 魔法用処理
      if (::util_is_mahodss() == true) {
        if (m_title_control.isBootable() == true) {
          m_title_control.set_gadget_mode_none();
        }
      }
    }

    if (m_title_gadget) {
      m_title_gadget.pauseGadget(false);
    }

    if ( m_child_result ) {
      ::g_emu_task.visible = false;
      ::g_emu_task.opacity = 255; // 値設定の方がアニメよりも優先される
      // （game_exitの場合は、戻り先で最終的にemulatorリセットされるハズ）
    }
    else {
      try_reset_emulator("hot_reset"); // emulatorリセット要求があればreset_emulator()を実行する
    }
    if ( ::g_replay_control )
      ::g_replay_control.pause_set(false);

    // ゲーム終了かを返す
    m_loop_result = { game_exit = m_child_result, cold_reset = m_cold_reset };
  }

  function is_mainloop_canceled(_input) {
//割り付けられていないコントローラーでは、Bかタッチパッドでクローズします
    local canceled = _input.keyPressed(KEY.B) || _input.keyPressed(KEY.SELECT) ||
      (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.L3) || ::g_input.keyPressed(KEY.R3)));
    local canceled_1 = m_input_back[0] ? m_input_back[0].keyPressed( ::util_get_pad_key_for_menu(0) ) : false;
    local canceled_2 = m_input_back[1] ? m_input_back[1].keyPressed( ::util_get_pad_key_for_menu(1) ) : false;
//2Pは2Pのコントローラーセッティングでポーズメニュー解除します
    if ( canceled || canceled_1 || canceled_2) return true;
    return false;
  }

//未使用？
  function _exec_LeaderBoard() {
    this.close();

    local isChecking = ::is_running_medal_system_check();
    if (isChecking) {
      ::suspend_medal_system_check();
    }
            
    ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
    local prohibit_download = true; // ローカルモードのリプレイ記録が消えてしまうのでリプレイダウンロード不可
    m_child_result = ::mode_ranking_show_leaderboard_standalone(null, prohibit_download);
    if ( SessionWaitCheckResult.SIGNOUT_NETWORK == m_child_result ) {
      m_child_result = 0; // ネット切断でランキングを抜けた場合はポーズメニューは終了しない
    }

    if (isChecking) {
      ::resume_medal_system_check();
    }

    if (m_child_result) {
      m_loop_exit = true;
    }

    this.open();
  }

  function _exec_Achievements() {
    ::show_medal_system_profile();
  }

  function _check_autosave() {
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }
  }


  function _exec_Setting() {
    this.close();
    m_menu_frame.m_motion.visible = false;

    if (!isMasterBuild() && ::g_input.key(KEY.L) ) {
    // ゲームセッティング 開始
      ::util_load_script( conv_path(SCRIPT_SETTING_GAME_DEBUG_PATH) );
      m_child_result = setting_game_debug(null,true);
      this.open();
      return;
    }

    ::util_load_script( conv_path(SCRIPT_PAUSE_OPTION_PATH) );
    m_child_result = ::pause_option(m_session, m_play_replay, true, m_title_control);

//コントローラ割り付けによる、ポーズメニュークローズ用INPUTの再設定
    func_controler_assign(m_input_back);

//ゲームセッティングからゲームモード、BGMを取得してパラメータセット
    this._init_mode();

    _motion_bgmMode();
    _motion_GameMode();

//ポーズ後コントローラセッティングの反映
    if ( m_title_gadget ) m_title_gadget.after_setting_controller();

    this._check_autosave();
    if ( typeof m_child_result == "string" && m_child_result == "reset" ) {
      // ゲーム設定に変更があったので、リセットする
      m_cold_reset = true;
      m_loop_exit = true;
      m_child_result = 0;

      ::set_wallpaper();
    }
    else if (m_child_result) {
      m_loop_exit = true;
    }
    else {
      m_menu_frame.m_motion.visible = true;
      this.open();
    }
  }

  function set_state_info(_index)
  {
    if (System.getSpec() == "ps4" && ::util_is_ketsui()) {
      if (!( "checkDlcEntitlementKey" in SystemEtc && SystemEtc.checkDlcEntitlementKey("KETSUI_PS4_DLC2") ) ) {
//BGMチェック
        local backupStatedata = BackupStatedata(::g_backup_control);
        if (backupStatedata) {
          if (backupStatedata.get_state_data_game_setting(m_game_mode,_index,1) == 4) {
            m_menu_frame.m_motion.setVariable("slot_data_state",1);
            return;
          }
        }
      }
    }

//情報の取得
    local _info = ::get_state_data_info(m_game_mode,_index);

//データなしはNO DATAと表示します
    if (_info.clock == 0 && _info.round == 0 && _info.type == 0 && _info.score == 0) {
      m_menu_frame.m_motion.setVariable("slot_data_state",1);
      return;
    }
    m_menu_frame.m_motion.setVariable("slot_data_state",0);

    local _title_prof = ::get_current_title_prof();
    if ("use_state_clock_tick_hi_low" in _title_prof && _title_prof.use_state_clock_tick_hi_low) {
      local _ye = _info.clock_str.slice(0, 4);
      local _mo = _info.clock_str.slice(5, 7);
      local _da = _info.clock_str.slice(8, 10);
      local _hr = _info.clock_str.slice(11, 13);
      local _mn = _info.clock_str.slice(14, 16);
      local _num_name = [ "xxx0", "xx0x", "x0xx", "0xxx",
        "xxxxxxx0", "xxxxxx0x", "xxxxx0xx", "xxxx0xxx",
        "xxx0xxxx", "xx0xxxxx", "x0xxxxxx", "0xxxxxxx",
      ];
      local _set_mot = [];
      foreach (_n in _num_name) _set_mot.append(m_menu_frame.m_motion.getLayerMotion(_n));

      _set_mot[ 0].setVariable("num", (_mn.tointeger() /    1) % 10);
      _set_mot[ 1].setVariable("num", (_mn.tointeger() /   10) % 10);
      _set_mot[ 2].setVariable("num", (_hr.tointeger() /    1) % 10);
      _set_mot[ 3].setVariable("num", (_hr.tointeger() /   10) % 10);
      _set_mot[ 4].setVariable("num", (_da.tointeger() /    1) % 10);
      _set_mot[ 5].setVariable("num", (_da.tointeger() /   10) % 10);
      _set_mot[ 6].setVariable("num", (_mo.tointeger() /    1) % 10);
      _set_mot[ 7].setVariable("num", (_mo.tointeger() /   10) % 10);
      _set_mot[ 8].setVariable("num", (_ye.tointeger() /    1) % 10);
      _set_mot[ 9].setVariable("num", (_ye.tointeger() /   10) % 10);
      _set_mot[10].setVariable("num", (_ye.tointeger() /  100) % 10);
      _set_mot[11].setVariable("num", (_ye.tointeger() / 1000) % 10);
    } else {
      local time = Time.at(_info.clock);

      local _motion = m_menu_frame.m_motion.getLayerMotion("xxx0");
      if (_motion) _motion.setVariable("num",time.min % 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("xx0x");
      if (_motion) _motion.setVariable("num",time.min / 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("x0xx");
      if (_motion) _motion.setVariable("num",time.hour % 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("0xxx");
      if (_motion) _motion.setVariable("num",time.hour / 10);

      _motion = m_menu_frame.m_motion.getLayerMotion("0xxxxxxx");
      if (_motion) _motion.setVariable("num",(time.year / 1000) % 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("x0xxxxxx");
      if (_motion) _motion.setVariable("num",(time.year / 100)  % 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("xx0xxxxx");
      if (_motion) _motion.setVariable("num",(time.year / 10)   % 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("xxx0xxxx");
      if (_motion) _motion.setVariable("num",time.year % 10);

      _motion = m_menu_frame.m_motion.getLayerMotion("xxxx0xxx");
      if (_motion) _motion.setVariable("num",time.mon / 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("xxxxx0xx");
      if (_motion) _motion.setVariable("num",time.mon % 10);

      _motion = m_menu_frame.m_motion.getLayerMotion("xxxxxx0x");
      if (_motion) _motion.setVariable("num",time.mday / 10);
      _motion = m_menu_frame.m_motion.getLayerMotion("xxxxxxx0");
      if (_motion) _motion.setVariable("num",time.mday % 10);
    }

    if ("pause_menu_stage_variable" in _title_prof && _title_prof.pause_menu_stage_variable) {
      m_menu_frame.m_motion.setVariable(_title_prof.pause_menu_stage_variable,_info.round);
    } else {
      local _motion = m_menu_frame.m_motion.getLayerMotion("stage_num");
      if (_motion) _motion.setVariable("num",(_info.round) % 10);
    }

//自機表示
    m_menu_frame.m_motion.setVariable("player_type",(_info.type) % 8);

    local _value = _info.score;
    local _keta_hide = true;
    local _motion_keta = null;
    local _layer_name = [
      "0xxxxxxxxx","x0xxxxxxxx","xx0xxxxxxx","xxx0xxxxxx","xxxx0xxxxx",
      "xxxxx0xxxx","xxxxxx0xxx","xxxxxxx0xx","xxxxxxxx0x","xxxxxxxxx0",
    ];
    local _v = [0,0,0,0,0, 0,0,0,0,0];
    local _keta = _layer_name.len();

    for(local i=0;i<_keta;i++) {
      _v[_keta-1-i] = _value % 10;
      _value /= 10;
    }
    for(local i=0;i<_layer_name.len();i++) {
      _motion_keta = m_menu_frame.m_motion.getLayerMotion(_layer_name[i]);
      if (i == _keta-1 || _keta_hide && _v[i] > 0) _keta_hide = false;
      _motion_keta.setVariable("num",_keta_hide ? 100 : _v[i]);
    }

  }

  function is_exist_state_info(_index)
  {
    if (System.getSpec() == "ps4" && ::util_is_ketsui()) {
      if (!( "checkDlcEntitlementKey" in SystemEtc && SystemEtc.checkDlcEntitlementKey("KETSUI_PS4_DLC2") ) ) {
//BGMチェック
        local backupStatedata = BackupStatedata(::g_backup_control);
        if (backupStatedata) {
          if (backupStatedata.get_state_data_game_setting(m_game_mode,_index,1) == 4) return false;
        }
      }
    }

//情報の取得
    local _info = ::get_state_data_info(m_game_mode,_index);

    if (_info.clock == 0 && _info.round == 0 && _info.type == 0 && _info.score == 0) return false;
    return true;
  }

  function _exec_StateSave() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
//ステートイメージセーブ
      if (!isMasterBuild() && ::g_input.key(KEY.L) ) {
        local _path = format("test%02d.bin",m_state_save_no);
printf("\ng_emu_task.host_save_statedata_rawimage\n");
        g_emu_task.host_save_statedata_rawimage(_path);
printf("\n\n");
        return;
      }

      if ( !::motion_dialog_confirm(DIALOG_MESSAGE_PAUSE_MENU_QUICK_SAVE) ) return;
      local res = 1;
//stateadd
      res = ::save_state_data(m_state_save_no,m_game_mode);//モード毎に３０づつ
      if (res) {

      if (System.getSpec() == "nx")
        m_child_result = 0;
      else
        m_child_result = m_session.wait_check();

//情報の更新
        this.set_state_info(m_state_save_no);
      } else {
//現状セーブ失敗がない？
      }
    } else {
      _motion_statesave();
      this.set_state_info(m_state_save_no);
    }
  }

  function _exec_StateLoad() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
//ステートイメージロード
      if (!isMasterBuild() && ::g_input.key(KEY.L) ) {
        local _path = format("test%02d.bin",m_state_load_no);
printf("\ng_emu_task.host_load_statedata_rawimage\n");
        g_emu_task.host_load_statedata_rawimage(_path);
printf("\n\n");
        return;
      }

//stateadd is_exist_state_infoないでモードごとチェックします
      if (!is_exist_state_info(m_state_load_no)) {
//printf("not_exist\n\n");
        return;
      }
      if ( !::motion_dialog_confirm(DIALOG_MESSAGE_PAUSE_MENU_QUICK_LOAD) ) return;
      // バトルヒストリー
      ::g_emu_task.getStandaloneControl().flushExramBattleHistoryWithNowScore();  // ステートロード時にそれまでのbattleHistoryとscoreをflushする
//ゲームモード毎のステートロード処理
      local res = ::load_state_data(m_state_load_no,m_game_mode);
      if (res) {
        local _title_prof = ::get_current_title_prof();
        if ("use_m2pcm" in _title_prof && _title_prof.use_m2pcm) {
          while ( !::g_emu_task.initializedPCM ) wait(0); // PCM初期化が終わってないうちにロードすると、BGMが鳴らない可能性がある
        }

        if (null != m_title_control) {
          m_title_control.sys_initialize(m_play_replay, ::g_emu_task, ::g_systemdata, true);
        }

        if (null != m_title_gadget) {
//不要な処理だった？ロードでガジェットが消えることはなくなった
//          m_title_gadget.sys_initialize(g_emu_task, ::g_systemdata);
//オープニングなど消えている状態からだとONOFFが必要そう
          m_title_gadget.onoffGadget();
          m_title_gadget.onoffRankLine();
          m_title_gadget.corpLogoGadgetOnOff(false);
          m_title_gadget.playDemoGadgetOnOff(false);
        }

      if (System.getSpec() == "nx")
        m_child_result = 0;
      else
        m_child_result = m_session.wait_check();

        if ( ::g_replay_control ) {
          ::g_replay_control.close();
        }
        m_disable_state_save = false; // ロードできたなら、必ずセーブできる場所でもある
        this._init_menu(); // layout変更

        g_state_quick_loaded = true;//ランキング登録不可のフラグセットします
        g_state_struct_restart_loaded = true;//リスタート用のステートキャプチャをしないためにフラグセットします

//クイックロードを行ったら、そこをリスタートポイントにします
        local title_prof = ::get_current_title_prof();
        if ( "quick_restart_state_no_compress" in title_prof && title_prof.quick_restart_state_no_compress) {
          ::g_emu_task.CaptureStateDataStructNoCompress(g_state_struct_restart[Restart.BEFORE_SELECT]);
          ::g_emu_task.CaptureStateDataStructNoCompress(g_state_struct_restart[Restart.AFTER_SELECT]);
        } else {
          ::g_emu_task.CaptureStateDataStruct(g_state_struct_restart[Restart.BEFORE_SELECT]);
          ::g_emu_task.CaptureStateDataStruct(g_state_struct_restart[Restart.AFTER_SELECT]);
        }
        g_state_struct_restart_captured[Restart.BEFORE_SELECT] = true;
        g_state_struct_restart_captured[Restart.AFTER_SELECT] = true;

        if (::g_title_gadget) ::g_title_gadget.reset_movie(); // ムービー再生中かもしれないので止める

        if ( "use_quick_load_custom_function" in title_prof && title_prof.use_quick_load_custom_function) {
          quick_load_custom_function();
        }

//ロードしたらメニューを閉じる
        m_loop_exit = true;
      } else {
/*
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_STATE_SAVEDATA_BROKEN);
//パッキングしたらここで作り直して上書きセーブしてしまう

//情報の再構築
        _motion_stateload();
        this.set_state_info(m_state_load_no);
*/
      }
    } else {
      _motion_stateload();
//set_state_infoないでモード種別確認する
      this.set_state_info(m_state_load_no);
    }
  }

  function _exec_ResetGame() {
    this._reset_game();
  }

  // リスタート(PAUSE MENU契機) [注意] ショートカットボタン契機の処理はplay_standalone.nutの_play_standalone_gameloop_isplaying_func()。両方共通の仕様変更がある場合は両方なおすこと
  function _exec_RestartGame() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {

//リスタートしたらメニューを閉じる
      if (util_restart_game(m_restart_point)) m_loop_exit = true;
    } else {
      _motion_restart();
    }
  }

  function _reset_game() {
    if ( m_play_replay ) {
      // リプレイ再生 リセット
//      if ( ::confirm_dialog("NoticeMsg__PLAY_REPLAY_RESET") ) {
      if ( ::motion_dialog_confirm(DIALOG_MESSAGE_PAUSE_MENU_RESET) ) {//リプレイ再生中はポーズメニューが開かない？
        ::reset_play_replay();
        if (::g_title_gadget) ::g_title_gadget.reset_movie();
        m_loop_exit = true;
      }
    }
    else {
      // 通常のゲームリセット
//      if ( ::confirm_dialog("NoticeMsg__GAME_RESET") ) {
      if ( ::motion_dialog_confirm(DIALOG_MESSAGE_PAUSE_MENU_RESET) ) {
        ::g_emu_task.getStandaloneControl().flushExramBattleHistoryWithNowScore();  // バトルヒストリー [補足] RESET時にそこまでのbattleHistoryとscoreをflushする
        local current_replay_mode = ::g_emu_task.replayMode;
        if (::g_title_gadget) ::g_title_gadget.reset_movie();
        m_loop_exit = true;
        ::reset_emulator("hot_reset");
        if (null != m_title_control) {
          m_title_control.sys_reset(m_play_replay, ::g_emu_task, ::g_systemdata);
        }
        if (null != m_title_gadget) {
          m_title_gadget.sys_reset(::g_emu_task);
        }
      }

      if (System.getSpec() == "nx")
        m_child_result = 0;
      else
      m_child_result = m_session.wait_check();
    }
  }

  function _exec_ResetPlayReplay() {
    this._reset_game();
  }

  function _exec_SetMovieAnchor() {
    if ( ::g_replay_control ) {
      if ( ::g_replay_control.set_anchor_movie() ) {
        m_loop_exit = true;
      }
    }
  }

  function _exec_UploadMovie() {
    if ( ::g_replay_control ) {
      this.close();

      ::g_replay_control.record_and_upload_movie();

      this.open();
    }
  }

  function _exec_UploadImage() {
    if ( ::g_replay_control ) {
      this.close();

      ::g_replay_control.capture_and_upload_image();

      this.open();
    }
  }

  function _exec_QuitReplay() {
    this._return_to();
  }

  function _exec_ReturnTo_MainMenu() {
    this._return_to();
  }      

  function _exec_ReturnTo_CustomSearch() {
    this._return_to();
  }

  function _exec_ReturnTo_CreateMatch() {
    this._return_to();
  }

  function _exec_ReturnTo_ReplayMenu() {
    this._return_to();
  }

  function _return_to() {
    // ゲーム終了確認
    local nosey = 0 != ::g_systemdata.get_data_setting_etc__nosey_normal_mode();
    m_child_result = ::confirm_terminate__play_standalone(m_session, m_play_replay, true, m_disable_state_save, nosey);
  }

  function _exec_PlayReplay_Another() {
    local res = ::load_replay_data(true);
    if (res) {
      m_child_result = GAME_EXIT_RESULT_REPLAY_NEXT; // XXX
    }
  }

  function _exec_Resume() { // EXIT
    m_loop_exit = true;
  }

  function _exec_ModeSelect() {
    wait(0);

    local menu = PauseMenuModeSelectMenu();
    if (menu.exec() == "reset") {
            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
            this._check_autosave();//要求に対して、実際のセーブ

            local current_replay_mode = ::g_emu_task.replayMode;

            m_cold_reset = true;
            m_child_result = 0;
            m_loop_exit = true;
            ::reset_emulator("hot_reset");
            if (null != m_title_control) m_title_control.sys_reset(m_play_replay, ::g_emu_task, ::g_systemdata);
            if (null != m_title_gadget) m_title_gadget.sys_reset(::g_emu_task);

      ::set_wallpaper();
    }
  }

//ケツイ専用のダイレクトメニュー
  function _exec_DirectMode() {
    ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
    local _ret = mode_direct_menu(false);
    m_loop_exit = (_ret > 0) ? true : false;
    m_cold_reset = (1 <= _ret && _ret <= 6) ? true : false;

    if (m_cold_reset) {
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
      this._check_autosave();//要求に対して、実際のセーブ

      m_child_result = 0;
      ::reset_emulator("hot_reset");

      if (null != m_title_control) m_title_control.sys_reset(m_play_replay, ::g_emu_task, ::g_systemdata);
      if (null != m_title_gadget) m_title_gadget.sys_reset(::g_emu_task);
    }
  }

  function _exec_bgmMode() {
    local _exit = false;
    local _bgm_set_bak = m_bgm_set;

//左右カーソルを表示します
    _motion_bgmMode(true);
//    printf("game_mode = %d\n",m_bgm_set);

//このモードに入った時の入力を消すために1フレ待ちます
   wait(0);

    while (!_exit) {
      if (::g_input.keyPressed(KEY.LEFT) && m_bgm_set > 0) {
        m_bgm_set--;
        ::g_menu_sound.on_move_cursor();
        _motion_bgmMode(true);
      } else if (::g_input.keyPressed(KEY.RIGHT) && m_bgm_set < ((BGM_SWEEP_OK) ? 4 : 3) - 1) {
        m_bgm_set++;
        ::g_menu_sound.on_move_cursor();
        _motion_bgmMode(true);
      } else if (::g_input.keyPressed(KEY.B)) {
        _exit = true;
        m_bgm_set = _bgm_set_bak;
        _motion_bgmMode(false);

        ::g_menu_sound.on_ng();
      } else if (::g_input.keyPressed(KEY.A)) {
        _exit = true;
        ::g_menu_sound.on_decide();
        if ( m_bgm_set != _bgm_set_bak ) {
          _motion_bgmMode(false);

// 変更されている場合、リセットするか確認をします
          if ( ::confirm_dialog("NoticeMsg__GAME_RESET") ) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "bgmMode", m_bgm_set );
//モード別のBGMを記録します
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( m_game_mode ,m_bgm_set );

            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
            this._check_autosave();//要求に対して、実際のセーブ

            local current_replay_mode = ::g_emu_task.replayMode;

            m_cold_reset = true;
            m_child_result = 0;
            m_loop_exit = true;
            ::reset_emulator("hot_reset");
            if (null != m_title_control) m_title_control.sys_reset(m_play_replay, ::g_emu_task, ::g_systemdata);
            if (null != m_title_gadget) m_title_gadget.sys_reset(::g_emu_task);
          } else {
//変更をキャンセルします
            m_bgm_set = _bgm_set_bak;
            _motion_bgmMode(false);
            ::g_menu_sound.on_ng();
          }

        }
      }
      wait(0);
    }
//左右カーソルは消します
    _motion_bgmMode(false);
  }

  function _exec_GameMode() {
    local _exit = false;
    local _game_mode_bak = m_game_mode;
    local _bgm_set_bak = m_bgm_set;

//左右カーソルを表示します
    _motion_GameMode(true);
//    printf("game_mode = %d\n",m_game_mode);

//このモードに入った時の入力を消すために1フレ待ちます
   wait(0);

    while (!_exit) {
      if (::g_input.keyPressed(KEY.LEFT) && m_game_mode > 0) {
        m_game_mode--;
        ::g_menu_sound.on_move_cursor();
        _motion_GameMode(true);

        m_bgm_set = get_preset_bgm_set(m_game_mode);
        _motion_bgmMode(false);
      } else if (::g_input.keyPressed(KEY.RIGHT) && m_game_mode < FixedRankMode.ENUM_MAX_NUM - 1) {
        m_game_mode++;
        ::g_menu_sound.on_move_cursor();
        _motion_GameMode(true);

        m_bgm_set = get_preset_bgm_set(m_game_mode);
        _motion_bgmMode(false);
      } else if (::g_input.keyPressed(KEY.B)) {
        _exit = true;
        m_game_mode = _game_mode_bak;
        _motion_GameMode(false);

        m_bgm_set = _bgm_set_bak;
        _motion_bgmMode(false);

        ::g_menu_sound.on_ng();
      } else if (::g_input.keyPressed(KEY.A)) {
        _exit = true;
        ::g_menu_sound.on_decide();
        if ( m_game_mode != _game_mode_bak ) {
          _motion_GameMode(false);

// 変更されている場合、リセットするか確認をします
          if ( ::confirm_dialog("NoticeMsg__GAME_RESET") ) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", m_game_mode );
            pause_main_gamemode_set_preset(m_game_mode);//bgmはここで設定される

            _motion_bgmMode();

            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
            this._check_autosave();//要求に対して、実際のセーブ

            local current_replay_mode = ::g_emu_task.replayMode;

            m_cold_reset = true;
            m_child_result = 0;
            m_loop_exit = true;
            ::reset_emulator("hot_reset");
            if (null != m_title_control) m_title_control.sys_reset(m_play_replay, ::g_emu_task, ::g_systemdata);
            if (null != m_title_gadget) m_title_gadget.sys_reset(::g_emu_task);
          } else {
//変更をキャンセルします
            m_game_mode = _game_mode_bak;
            _motion_GameMode(false);

            m_bgm_set = _bgm_set_bak;
            _motion_bgmMode(false);

            ::g_menu_sound.on_ng();
          }

        }
      }
      wait(0);
    }
//左右カーソルは消します
    _motion_GameMode(false);
  }

  function _exec_RankingViewer() {
    local _title_prof = ::get_current_title_prof();
    if ("network_disable" in _title_prof && _title_prof.network_disable) return;

    // ※ 閲覧処理はPS4は無条件、NXではランキング使用可能ならば
    local spec = System.getSpec();
    if (spec == "ps4" || (spec == "nx" && "nx_ranking_enable" in _title_prof && _title_prof.nx_ranking_enable )) {
      this.close();
      if (!mode_rankingviewer(::g_emu_task)) {
        this.open();
      } else {
        m_loop_exit = true;   // リプレイ再生の場合に抜ける
      }
    }
  }

  function _exec_Materials() {
    this.close();
    // メニューモーション（資料室）
    ::util_load_script( conv_path(SCRIPT_PAUSE_MATERIALS_PATH) );
    if (!pause_materials()) {
      this.open();
    } else {
      if (::g_replay_is_start) {
        // リプレイ再生の場合
        m_child_result = GAME_EXIT_RESULT_REPLAY_NEXT;
      }
      m_loop_exit = true;
    }
  }

  function _exec_PlayReplay_TEST() {
    this.close();
    // メニューモーション（リプレイ）
    ::util_load_script( conv_path(SCRIPT_MODE_REPLAY_PATH) );
    m_child_result = mode_replay(null);

    this.open();
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    local _title_prof = ::get_current_title_prof();
    if ( "use_pause_menu_custom_function" in _title_prof && _title_prof.use_pause_menu_custom_function) {
      local _ret = pause_menu_custom_function(_input);
      m_cold_reset = _ret.cold_reset;
      return m_loop_exit = _ret.loop_exit;
    }
    return false;
  }
};

//各ゲームモードごとのBGM取得、カスタムにも記録されているので取得します
function get_preset_bgm_set(_v) {
  local _title_prof = ::get_current_title_prof();
  if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
    if (_v < 0 || FixedRankMode.ENUM_MAX_NUM + 2 <= _v) return;
  } else {
    if (_v < 0 || 3 < _v) return null;
  }

  return ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_bgm_set_mode( _v );
}

//セッティングのレイアウトから取得されるカスタム項目用配列変数
PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE <- [];

//カスタムはプリセット内容のセットはしません
function pause_main_gamemode_set_preset(_v) {
  local _title_prof = ::get_current_title_prof();
  if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
    if (_v < 0 || FixedRankMode.ENUM_MAX_NUM + 2 <= _v || FixedRankMode.ENUM_MAX_NUM == _v) return;
  } else {
    if (_v < 0 || FixedRankMode.ENUM_MAX_NUM <= _v) return;
  }

//ゲームモードごとに記録されたBGMのセット
  local _bgm_set = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_bgm_set_mode( _v );
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "bgmMode", _bgm_set );
//カスタムでは後で上書きされている>カスタムは別のセットを使うようになりました

  _base_set_preset(_v);
}

function _base_set_preset(_v) {
  local _param = ::util_load_config(::conv_path(CONFIG_TITLE_SETTING_GAME_MENU_PATH))["param"];
  foreach (id in _param.layout) {
    if (id != null && "default_setting" in _param[id]) {
      local _setting = _param[id].default_setting;
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( id, _setting[_v] );
    }
  }
}

function custom_base_set_preset(_v) {
  _base_set_preset(_v);
}

function set_cursor_slot_data(m_menu_frame)
{
//モーションにslot_dataというレイヤーがあるときだけ表示制御をするアドホック対応
  local _motion_slot_data = m_menu_frame.m_motion.getLayerMotion("slot_data");
  if (_motion_slot_data) {
    if (m_menu_frame.index == 3) {
      _motion_slot_data.setVariable("in_out",0);
      g_pause_menu.set_state_info(g_pause_menu.m_state_save_no);
    } else if (m_menu_frame.index == 4) {
      _motion_slot_data.setVariable("in_out",0);
      g_pause_menu.set_state_info(g_pause_menu.m_state_load_no);
    } else {
      _motion_slot_data.setVariable("in_out",-1);
    }
  }
}

class PauseMenuModeSelectMenu extends MenuSettingBase {
  m_GameMode = null;
  m_GameMode_backup = null;
  m_BaseSetting = null;
  m_BaseSetting_backup = null;
  m_bgmMode = null;
  m_bgmMode_backup = null;
  m_from = null;
  m_motion_information = null;
  m_base_setting_list = null;
  m_base_setting_num = null;
  m_mode_change_dialog = null;
  m_mode_change_dialog_mahou = null;

  constructor(_from = 0) {
    MenuSettingBase.constructor(::g_CommonSession, null);

    m_GameMode = 0;
    m_GameMode_backup = 0;
    m_BaseSetting = 0;
    m_BaseSetting_backup = 0;
    m_bgmMode = 0;
    m_bgmMode_backup = 0;

    m_from = _from;

    m_base_setting_list = [];
    m_base_setting_num = 0;
    m_mode_change_dialog = false;
    m_mode_change_dialog_mahou = false;

//カスタムのセッティング記憶用インデックステーブルの再作成
    local _param = ::util_load_config(::conv_path(CONFIG_TITLE_SETTING_GAME_MENU_PATH))["param"];
    PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE = [];
    foreach (id in _param.layout) {
      if ("default_setting" in _param[id]) PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE.append(id);
    }
  }

  function init() {
    m_itemKey = ::getItemKey("PauseMenuModeSelectMenu");

//カーソルがベースセッティングでゲームモードがカスタム以外だったら、カーソル位置をゲームモードにします
    if (m_itemKey = "BaseSetting" && ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode") != GameMode.CUSTOM) m_itemKey = "GameMode";

    this.init_param(m_itemKey, "config/pause_main_mode_select.psb");

//arrangeがロンチに間に合わないので使いません
    local _title_prof = ::get_current_title_prof();
    if ("bgmmode_arrange_notuse" in _title_prof && _title_prof.bgmmode_arrange_notuse) {
      m_param["BGMSet"].subitem.form[0] = 1;
    }

    if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
      m_param["GameMode"].subitem.form = ["0","1","2","3","4"];
    }

//BGMの数設定
    if ("bgmmode_num" in _title_prof) {
      local _bgm_max = _title_prof.bgmmode_num - 1;
      if (0 <= _bgm_max) m_param["BGMSet"].subitem.form[1] = _bgm_max;
    }

    if ("custom_base_setting_list" in _title_prof) {
      m_base_setting_list = _title_prof.custom_base_setting_list;
      m_base_setting_num = m_base_setting_list.len();
      m_param["BaseSetting"].subitem.form[1] = m_base_setting_num;
    }
    if ("mode_change_dialog" in _title_prof && _title_prof.mode_change_dialog) {
      m_mode_change_dialog = true;
    }
    if ("mode_change_dialog_mahou" in _title_prof && _title_prof.mode_change_dialog_mahou) {
      m_mode_change_dialog_mahou = true;
    }

    this._init_menu();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.m_cursor_offset = 1;

    m_menu_frame.m_motion.progress(1);
    m_menu_frame.m_motion.setVariable("text_modoru",m_from);

    m_menu_frame.m_is_play_menu_sound_decide = false;

    m_motion_information = Motion(m_menu_frame.layer);
    m_motion_information.visible = true;
    m_motion_information.chara = "text_mode_setting";
    m_motion_information.play("state", 0);
    m_motion_information.setVariable("mode_setting_text_window", 4);
    m_motion_information.setCoord(0,260);
    m_motion_information.priority = 350;
  }

  function _init_menu() {
    this._init_subitem_index();
  }

  function _init_subitem_index() {
    m_GameMode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
    m_param["GameMode"].subitem.index = m_GameMode;
    m_GameMode_backup = m_GameMode;
    m_BaseSetting = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_custom_base_setting();
    m_param["BaseSetting"].subitem.index = m_BaseSetting;
    m_BaseSetting_backup = m_BaseSetting;

//セッティングゲームにだけ記録するようにしました
    m_bgmMode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("bgmMode");
    m_param["BGMSet"].subitem.index = m_bgmMode;
    m_bgmMode_backup = m_bgmMode;
  }

  function mainloop_begin() {
    this.open();

    _motion_GameMode(m_param["GameMode"].subitem.index);
//    _motion_BaseSetting(m_param["BaseSetting"].subitem.index);
    _motion_BGMSet(m_param["BGMSet"].subitem.index);

    on_move_cursor();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("PauseMenuModeSelectMenu", m_itemKey);
  }

  function _exec_GameMode() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
      on_decide();
    } else {
      m_menu_frame.backup();
      local index = m_menu_frame.get_current_subitem_index()
      m_GameMode = index;
      _motion_GameMode(index);

//モード別のBGMに切り替えます
      m_bgmMode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_bgm_set_mode( index );
      m_param["BGMSet"].subitem.index = m_bgmMode;

//変更したBGMSetでメニューの再構築
      m_menu_frame.reset();

      _motion_BGMSet(m_bgmMode);
    }
  }
  function _motion_GameMode(_index) {
    if (_index == GameMode.CUSTOM) {
      m_param["BaseSetting"].subitem.move_lock = false;

      m_menu_frame.m_motion.setVariable("base_enable",0);
      m_param["BaseSetting"].state <- MenuItemStatus.ENABLE;
      m_menu_frame._init_param(m_param);
      m_menu_frame.reinit("BaseSetting");//openしないと使えない
//更新して再表示
      m_menu_frame.reset();
      m_menu_frame.open();
    } else {
      m_param["BaseSetting"].subitem.move_lock = true;

      m_menu_frame.m_motion.setVariable("base_enable",1);
      m_param["BaseSetting"].state <- MenuItemStatus.DISABLE;
      m_menu_frame._init_param(m_param);
      m_menu_frame.reinit("BaseSetting");//openしないと使えない
//更新して再表示
      m_menu_frame.reset();
      m_menu_frame.open();
    }

//printf("_index = %d\n",_index);
    local _value_table = [1,2,0,3 ,4];//ケツイで追加されたゲームモード、従来タイトルに問題はありません
    local _value = _value_table[_index];

    local _title_prof = ::get_current_title_prof();
    if ( "pause_menu_setting_game_mode_variable_list" in _title_prof) {
      _value = _title_prof.pause_menu_setting_game_mode_variable_list[_index];
    }

    m_menu_frame.m_motion.setVariable("game_mode_panel",_value);
    m_menu_frame.m_motion.setVariable("game_mode_text",_value);

    local itemnum = m_param["GameMode"].subitem.form.len();
    m_menu_frame.m_motion.setVariable("game_mode_icon_l",(_index == 0) ? 1 : ((_index == itemnum-1) ? 3 : 2) );
    m_menu_frame.m_motion.setVariable("game_mode_icon_r",(_index == 0) ? 1 : ((_index == itemnum-1) ? 3 : 2) );

    m_menu_frame._init_param(m_param);
    m_menu_frame.reset();

    _motion_BaseSetting(m_param["BaseSetting"].subitem.index);
  }

  function _exec_BaseSetting() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
      on_decide();
    } else {
      m_menu_frame.backup();
      local index = m_menu_frame.get_current_subitem_index()
      m_BaseSetting = index;

      _motion_BaseSetting(index);
    }
  }
  function _motion_BaseSetting(_index) {
    if (m_GameMode == GameMode.CUSTOM) {//カスタムの時だけベースセッティングを表示します
      m_menu_frame.m_motion.setVariable("base_setting_panel",_index);
      m_menu_frame.m_motion.setVariable("base_setting_text" ,_index);

      local _index_min = m_param["BaseSetting"].subitem.form[0];
      local _index_max = m_param["BaseSetting"].subitem.form[1];
      m_menu_frame.m_motion.setVariable("base_settingi_con_l",(_index == _index_min) ? 1 : ((_index == _index_max) ? 3 : 2) );
      m_menu_frame.m_motion.setVariable("base_setting_icon_r",(_index == _index_min) ? 1 : ((_index == _index_max) ? 3 : 2) );
    } else {
      m_menu_frame.m_motion.setVariable("base_setting_panel",30);
      m_menu_frame.m_motion.setVariable("base_setting_text" ,30);

      m_menu_frame.m_motion.setVariable("base_settingi_con_l", 0 );
      m_menu_frame.m_motion.setVariable("base_setting_icon_r", 0 );
    }
  }

  function _exec_BGMSet() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
      on_decide();
    } else {
      m_menu_frame.backup();
      local index = m_menu_frame.get_current_subitem_index()
      _motion_BGMSet(index);
      m_bgmMode = index;
    }
  }
  function _motion_BGMSet(_index) {
//printf("_index = %d\n",_index);

    m_menu_frame.m_motion.setVariable("bgm_set_panel",_index);
    m_menu_frame.m_motion.setVariable("bgm_set_text",_index);

    local _index_min = m_param["BGMSet"].subitem.form[0];
    local _index_max = m_param["BGMSet"].subitem.form[1];
    m_menu_frame.m_motion.setVariable("bgm_set_con_l",(_index == _index_min) ? 1 : ((_index == _index_max) ? 3 : 2) );
    m_menu_frame.m_motion.setVariable("bgm_set_icon_r",(_index == _index_min) ? 1 : ((_index == _index_max) ? 3 : 2) );
  }

  function on_decide() {
//変化がなければ、そのまま抜ける
    if (m_GameMode == m_GameMode_backup && m_bgmMode == m_bgmMode_backup &&
      (m_GameMode != GameMode.CUSTOM || m_BaseSetting == m_BaseSetting_backup)) {
      m_loop_exit = true;

      ::g_menu_sound.on_back();  // SE再生

      return;
    }

    local _motion = m_menu_frame.m_motion.getLayerMotion("icon_01");
    if (_motion) _motion.setVariable("state",PAUSE_MENU_MODE_SELECT_MENU_PUSH_STATE);

//長押し開始SE
    ::g_menu_sound.on_long_press();

    local _count = 0;
    while (_count++ < PAUSE_MENU_MODE_SELECT_MENU_PUSH_TIME && ::g_input.key(KEY.A)) {
      wait(0);
    }

    if (_count >= PAUSE_MENU_MODE_SELECT_MENU_PUSH_TIME) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", m_GameMode );
      pause_main_gamemode_set_preset(m_GameMode);//bgmはここで設定されているので、次に上書き

      ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
      ::g_menu_sound.on_decide();

      if (m_GameMode == GameMode.CUSTOM) {
        if (m_BaseSetting == 0) {

          for (local i=0;i<system_data_setting_game_setting_num();i++) {
            local _v = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_custom_setting(i);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index(PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE[i],_v);
          }
        } else {
//printf("m_BaseSetting %d : m_base_setting_num %d :m_base_setting_list[m_BaseSetting-1] %d\n",
//m_BaseSetting,m_base_setting_num,m_base_setting_list[m_BaseSetting-1]);

//カスタムでベースセッティングが各モードのときはプリセット設定して、ベースモードを記録します
          if (m_base_setting_num > 0 && m_BaseSetting > 0 && m_BaseSetting <= m_base_setting_num) {
            local _base_setting = m_base_setting_list[m_BaseSetting-1];
            custom_base_set_preset(_base_setting);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_base_setting(m_BaseSetting);
          }

          for (local i=0;i<system_data_setting_game_setting_num();i++) {
            local _v = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE[i]);
//            printf("%d ",_v);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_setting(i, _v );
          }
//          printf("\n");
        }
      }

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "bgmMode", m_bgmMode );

//ゲームモードごとのBGMプリセット設定
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( m_GameMode ,m_bgmMode);

// モード変更によるダイアログ処理
      if (m_mode_change_dialog) {
        if (m_GameMode == GameMode.SUPER_EASY) {
          if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_gamemode_supereasy() == 0) {
            local _ret = motion_dialog_big(DIALOG_BIG_SUPER_EASY,m_mode_change_dialog_mahou);
            if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_gamemode_supereasy(1);
            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
            ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
          }
        } else if (m_GameMode == GameMode.PREMIUM) {
          if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_gamemode_fever() == 0) {
            local _ret = motion_dialog_big(DIALOG_BIG_FEVER,m_mode_change_dialog_mahou);
            if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_gamemode_fever(1);
            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
            ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
          }
        }
      }

// リセット要求をだして終了します
      m_child_result = "reset";
      m_loop_exit = true;
    } else {
      if (_motion) _motion.setVariable("state",0);
//音を止めます
      ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
    }
  }

  function _check_autosave() {
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }
  }

  function on_move_cursor() {
    m_motion_information.setVariable("mode_setting_text",m_menu_frame.index + 1);
  }
};


function set_wallpaper()
{
  local _gm = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
  local _wp_gm_table = [1,2,0,3 ,1];//ケツイで追加されたゲームモード、従来タイトルは問題ありません
  if (_gm < 0 || _gm >= _wp_gm_table.len()) _gm = 0;
  ::g_wallpaper.set_mode(_wp_gm_table[_gm]);
}

