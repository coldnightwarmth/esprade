//----------------------------------------------------------------------
// pasue（ランキングアタック）
//----------------------------------------------------------------------

function pause_rankingattack(_session, _play_replay, _init_kind, _from_leaderboard, _enable_resume, _only_confirm_exit = false)
{
  local menu = MenuPauseRankingAttack(_session, _play_replay, _init_kind, _from_leaderboard, _enable_resume);
  if (_only_confirm_exit)
    return menu.exec_only_confirm_return();
  else
    return menu.exec();
}

// ----

class MenuPauseRankingAttack extends MenuSettingBase {

  m_play_replay      = null;
  m_init_kind        = null;
  m_from_leaderboard = null;
  m_enable_resume    = null;
  m_control          = null;
  m_return_itemKey   = null;

  constructor(_session, _play_replay, _init_kind, _from_leaderboard, _enable_resume) {
    MenuSettingBase.constructor(_session, null, true);

    m_play_replay      = _play_replay;
    m_init_kind        = _init_kind;
    m_from_leaderboard = _from_leaderboard;
    m_enable_resume    = _enable_resume;
    m_loop_exit        = false; // exec_only_confirm_return用
    m_control          = PauseMenuControlRegion();
  }

  function init() {
    ::g_emu_task.updateEmuScreen(); // XXX これが有効なタイトルがスクリーン設定で1フレーム進んでしまうのを予め進めることで回避(ただしリプレイ一時停止中ポーズから開くと1進んでしまう)
    if ( ::g_replay_control )
      ::g_replay_control.pause_set(true);

    m_itemKey = ::getItemKey("pause_rankingattack"); // 開始itemKey（もしくはindex値)
    this.init_param(m_itemKey, "config/pause_rankingattack.psb");
    this._init_menu();
    init_reset_emulator_count();  // emulatorリセットカウント初期化
  }

  function _init_menu() {
    if (m_play_replay) {
      ::change_layout(m_param, "Reset", "ResetPlayReplay");
      ::change_layout(m_param, "Resume", "ResumeOnReplay");
      if (m_from_leaderboard) {
        m_return_itemKey = "ReturnTo_Leaderboards";
        ::change_layout(m_param, "ReturnTo_MainMenu", m_return_itemKey);
      }
      else {
        m_return_itemKey = SystemEtc.hasReplayChildMenu() ? "ReturnTo_ReplayMenu" : "ReturnTo_MainMenuOnReplay";
        ::change_layout(m_param, "ReturnTo_MainMenu", m_return_itemKey);
        if ( ::g_replay_control && ::g_replay_control.is_enable_movie_record_and_upload() ) {
          local index = ::get_layout_index(m_param, "Ranking") + 1;
          ::insert_layout(m_param, "UploadMovie",    index);
          ::insert_layout(m_param, "SetMovieAnchor", index);
        }
        if ( ::g_replay_control && ::g_replay_control.is_enable_image_capture_and_upload() ) {
          local index = ::get_layout_index(m_param, m_return_itemKey);
          ::insert_layout(m_param, "UploadImage",    index);
        }
      }
      ::change_guide_key(m_param, "GuideBody__SELECT_DECIDE", "GuideBody__MENU_PAUSE_0"); // リプレイ中は閉じられるのでガイドを置き換え
    }
    else {
      if (m_enable_resume) {
        ::change_guide_key(m_param, "GuideBody__SELECT_DECIDE", "GuideBody__MENU_PAUSE_0");
      }
      else {
        ::remove_layout(m_param, "Resume");
      }
    }

    if ( !m_play_replay || m_from_leaderboard )
      ::remove_layout(m_param, "PlayReplay_Another");

    if ( !m_session.isLogining() ) {
      m_param["Ranking"     ].state <- MenuItemStatus.GRAYOUT;
      m_param["Achievements"].state <- MenuItemStatus.GRAYOUT;
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("pause_rankingattack", m_itemKey);

    if (m_child_result) {
      ::g_emu_task.visible = false;
      ::g_emu_task.opacity = 255;	// 値設定の方がアニメよりも優先される
      // （game_exitの場合は、戻り先で最終的にemulatorリセットされるハズ）
    }
    else {
      // emulatorリセット要求があればreset_emulator()を実行する
      try_reset_emulator();
    }
    if ( ::g_replay_control )
      ::g_replay_control.pause_set(false);
  }

  function is_mainloop_canceled(_input) {
    if (m_play_replay || m_enable_resume)
      return _input.keyPressed(KEY.B | ::util_get_pad_key_for_menu() );
    else
      return false;
  }

  function _exec_Setting() {
    this.close();

    // メニュー（オプション）開始
    ::util_load_script( conv_path(SCRIPT_PAUSE_OPTION_PATH) );
    m_child_result = pause_option(m_session, m_play_replay, false);

    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）

    this.open();
  }

  function _exec_HelpAndOptions() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_PAUSE_HELPANDOPTIONS_PATH) );
    m_child_result = pause_help_and_options(m_session, m_play_replay);

    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
    this.open();
  }

  function _exec_Achievements() {
    show_medal_system_profile();
  }

  function _exec_Manual() {
    if ( ::g_replay_control ) {
      ::g_replay_control.disp_set(false);
    }

    ::g_emu_task.animateOpacity(0, FRAME_EMU_TASK_FADE);
    ::g_menu_bg.close(true);
    this.close();

    // メニュー（マニュアル）開始
    ::util_load_script( conv_path(SCRIPT_SOFTWARE_MANUAL_PATH) );
    m_child_result = mode_manual();

    ::g_emu_task.animateOpacity(255, FRAME_EMU_TASK_FADE);
    ::g_menu_bg.open(true);
    this.open();

    if ( ::g_replay_control ) {
      ::g_replay_control.disp_set(true);
    }
  }

  function _exec_Ranking() {
    this.close();
    
    ::util_load_script( conv_path(SCRIPT_MODE_LEADERBOARD_PATH) );
    local prohibit_download = m_play_replay || m_enable_resume; // リプレイ再生中は再帰になるのでリプレイダウンロード不可 
    m_child_result = ::mode_leaderboard(null, m_init_kind, true, prohibit_download);
    if ( SessionWaitCheckResult.SIGNOUT_NETWORK == m_child_result )
      m_child_result = 0; // ネット切断でランキングを抜けた場合はポーズメニューは終了しない

    this.open();
  }

  function _exec_Reset() {
    local exec_reset = true;
    if ( m_enable_resume && ("param_confirm_restart" in m_param) ) {
      exec_reset = ( "Yes" == ::select_dialog("No", m_param["param_confirm_restart"]) );
    }
    if ( exec_reset ) {
      m_child_result = GAME_EXIT_RESULT_PLAY_RESTART; // XXX
      m_loop_exit    = true;
    }
  }
 
  function _exec_ResetPlayReplay() {
    // リプレイ再生 リセット
    if (confirm_dialog("NoticeMsg__PLAY_REPLAY_RESET")) {
      ::reset_play_replay(true);
      m_loop_exit = true;
    }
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

  function _exec_PlayReplay_Another() {
    local res = ::load_replay_data(true);
    if (res) {
      m_child_result = GAME_EXIT_RESULT_REPLAY_NEXT; // XXX
      m_loop_exit    = true;
    }
  }
 
  function _exec_ReturnTo_MainMenu() {
    this._func_return();
  }
  function _exec_ReturnTo_MainMenuOnReplay() {
    this._func_return();
  }
  function _exec_ReturnTo_Leaderboards() {
    this._func_return();
  }
  function _exec_ReturnTo_ReplayMenu() {
    this._func_return();
  }
  
  function _func_return() {
    local exec_return = false;
    if ( !m_play_replay && m_enable_resume && ("param_confirm_exit_game" in m_param) ) {
      exec_return = ( "Yes" == ::select_dialog("No", m_param["param_confirm_exit_game"]) );
    }
    else {
      exec_return = ::confirm_dialog( m_param[m_itemKey]["confirmMsg"] );
    }

    if ( exec_return ) {
      reset_emulator();
      m_child_result = true; // XXX
      m_loop_exit = true;
    }
  }

  function _exec_Resume() {
    m_loop_exit = true;
  }
  function _exec_ResumeOnReplay() {
    m_loop_exit = true;
  }

  function exec_only_confirm_return() {
    this.init();
    m_itemKey = m_return_itemKey;
    this._func_return();
    return m_loop_exit;
  }

};
