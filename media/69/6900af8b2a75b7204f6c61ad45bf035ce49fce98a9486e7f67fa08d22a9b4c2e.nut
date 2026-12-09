//----------------------------------------------------------------------
// pasue（MATCH PLAY用）
//----------------------------------------------------------------------

function pause_match(session, mode)
{
  if (session == null)
    return true;

  local menu = MenuPauseMatch(session, mode);
  return menu.exec();
}

// --

class MenuPauseMatch extends MenuSettingBase {
  m_mode = null;
  m_control = null;

  constructor(_session, _mode) {
    MenuSettingBase.constructor(_session, null, true);
    m_mode = _mode;
    m_control = PauseMenuControlRegion();
  };

  function init() {
    m_itemKey = ::getItemKey("pause_match", "Resume"); // 開始itemKey（もしくはindex値)
    this.init_param(m_itemKey, "config/pause_match.psb");
    this._change_layout__return_to_(m_param, m_mode);
    this._init_subitem_index(m_param, m_session);
  }

  function _update_itemstate__VCSpeakerVolume(param, menu_frame, init=false) {
	if ( !("VCSpeakerMute" in param) )
      return;

	if (param["VCSpeakerMute"].state != MenuItemStatus.GRAYOUT) {
      local state = MenuItemStatus.ENABLE;
      if (param["VCSpeakerMute"].subitem.index != 0) {
        state = MenuItemStatus.GRAYOUT;
      }

      local visible = true;
      if (init) 
        visible = false;

      param["VCSpeakerVolume"].state <- state;
      if (menu_frame) {
        menu_frame.update_itemstate("VCSpeakerVolume", state, visible);
      }
    }
  }

  function _init_subitem_index(param, session) {
	if ( !("VCMicMute" in param) )
      return;

	param["VCMicMute"      ].subitem.index = session.get_voiceChat_MIC_Mute();
	param["VCSpeakerMute"  ].subitem.index = session.get_voiceChat_Speaker_Mute();
	param["VCSpeakerVolume"].subitem.index = session.get_voiceChat_Speaker_Volume();
	param["MemberDisplay"  ].subitem.index = session.get_memberDisplay();

	param["VCSpeakerMute"].state <- MenuItemStatus.ENABLE;
	// チャット年齢制限に引っかかる場合
	if (! session.checkNetworkAccountChatRestriction(true)) {
      param["VCMicMute"      ].state <- MenuItemStatus.GRAYOUT;
      param["VCSpeakerMute"  ].state <- MenuItemStatus.GRAYOUT;
      param["VCSpeakerVolume"].state <- MenuItemStatus.GRAYOUT;
    }
    else {
      this._update_itemstate__VCSpeakerVolume(param, null, true);
    }
  }

  function _change_layout__return_to_(param, mode) {
	switch (mode) {
    case NetworkModeMenuTypes.QUICK_MATCH:
      ::change_layout(param, "ReturnTo_MainMenu", "ReturnTo_NetworkMenu");
      break;
    case NetworkModeMenuTypes.COOP_MATCH:
    case NetworkModeMenuTypes.PLAYER_MATCH:
    case NetworkModeMenuTypes.CUSTOM_SEARCH:
      ::change_layout(param, "ReturnTo_MainMenu", "ReturnTo_CustomSearch");
      break;
    case NetworkModeMenuTypes.CREATE_SESSION:
      ::change_layout(param, "ReturnTo_MainMenu", "ReturnTo_CreateMatch");
      break;
    case NetworkModeMenuTypes.INVITE_MATCH:
      ::change_layout(param, "ReturnTo_MainMenu", "ReturnTo_NetworkMenu");
      break;
    }
  };


  function mainloop_begin() {
    this.open();
	m_session.set_memberDisplay(true); // XXX ポーズメニュー中は常に表示しておく
  }
  
  function mainloop_end() {
    local member_disp = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_member_display()
	m_session.set_memberDisplay(member_disp);
    this.close();
    ::setItemKey("pause_match", m_itemKey);

    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_NETWORK);
    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
  }

  function is_mainloop_canceled(_input) {
    return _input.keyPressed(KEY.B | ::util_get_pad_key_for_menu() );
  }

  function _exec_VCMicMute() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index();
    m_session.set_voiceChat_MIC_Mute(index);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_mic_mute(index);
  }

  function _exec_VCSpeakerMute() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index();
    m_session.set_voiceChat_Speaker_Mute(index);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_spkr_mute(index);
    this._update_itemstate__VCSpeakerVolume(m_param, m_menu_frame);
  }
  
  function _exec_VCSpeakerVolume() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index();
    m_session.set_voiceChat_Speaker_Volume(index);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_spkr_volume(index);
  }

  function _exec_MemberDisplay() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index();
    // m_session.set_memberDisplay(index); // XXX ポーズメニュー中は常に表示しておくので、反映しない
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_member_display(index);
  }

  function _exec_Setting() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_PAUSE_OPTION_PATH) );
    m_child_result = ::pause_option(m_session, false, false);

    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
    this.open();
  }

  function _exec_HelpAndOptions() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_PAUSE_HELPANDOPTIONS_PATH) );
    m_child_result = ::pause_help_and_options(m_session, false);

    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
    this.open();
  }

  function _exec_LeaderBoard() { 
    this.close();
    
    ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
    local prohibit_download = true; // ネットプレイ中はリプレイダウンロード不可
    m_child_result = ::mode_ranking_show_leaderboard_standalone(null, prohibit_download);

    this.open();
  }

  function _exec_Achievements() {
    ::show_medal_system_profile();
  } 

  function _exec_ReturnTo_MainMenu()     { this._return_to_menu(); }
  function _exec_ReturnTo_NetworkMenu()  { this._return_to_menu(); }
  function _exec_ReturnTo_CustomSearch() { this._return_to_menu(); }
  function _exec_ReturnTo_CreateMatch()  { this._return_to_menu(); }
  function _exec_Resume() {
    m_loop_exit = true;
  }

  function _return_to_menu() {
    if ( confirm_dialog("NoticeMsg__NET_SEQ_MATCH_PLAY_EXIT") ) {
      // 切断要求
      m_session.RequestLogout();

      // 相手の応答を１０秒待ち、応答がなければ強制的に切断
      // 応答があれば SessionWaitCheckResult.ERROR_LOGOUT になるのでここでは待つだけでいい
      for( local i = 0 ; i < 10 * 60 ; i++ )
      {
        wait(0);
        if (m_session.wait_check()) return;
      }
      m_loop_exit = true;
      m_loop_result = true;
      m_session.cancel(); // セッション処理のキャンセル
      ::g_emu_task.pause = true;
    }
  }

};
