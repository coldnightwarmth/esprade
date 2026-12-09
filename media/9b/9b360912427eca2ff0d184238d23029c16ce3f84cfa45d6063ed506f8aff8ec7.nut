//----------------------------------------------------------------------
// モードメニュー（ネットワーク）
//----------------------------------------------------------------------

function mode_network(_menu_motion = null, _parent_menu = null)
{
  local session = ::g_CommonSession;
  local last_fatal = session.get_signout_is_fatal();
  local last_mode  = session.get_game_mode();
  session.set_game_mode(SessionGameMode.MULTIPLAY);
  session.set_signout_is_fatal(true);

  local menu = MenuModeNetwork(_menu_motion, null, _parent_menu);
  local result = menu.exec();

  session.set_signout_is_fatal(last_fatal);
  session.set_game_mode(last_mode);

  return result;
}

class MenuModeNetwork extends MenuModeBase {
  function init() {
    ::g_menu_sound.lock_bgm(false); // （bypassで飛んできた可能性があるので）メニューBGM 再生開始
    if ( ::g_systemdata.get_data_setting_savedata__record_replay() )
      ::is_backup_free_space_ok([BackupSegmentTypes.EMU_REPLAY1]); // specによってはセーブに必要な容量があるかチェックして警告

    if ( m_session.isInvited() ) {
      // 招待された場合は、マルチタイトルではセッションに入るまでゲームタイトルがわからないので、セッションに入った後でリッチプレゼンス本文を更新する
    }
    else {
      ::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
    }
    ::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");
    ::set_medal_system_gamemode("GAMEMODE_NETWORK");

    m_itemKey = ::getItemKey("mode_network"); // 開始itemKey（もしくはindex値)

//    this.init_param(m_itemKey, "system/config/mode_network.psb");
    this.init_param(m_itemKey, "config/title_network.psb");

    ::util_load_script( conv_path("system/script/session_ui_member.nut") );
    ::util_load_script( conv_path("system/script/mode_network_sub.nut") ); // mode_network のサブ処理
    this._check_bypass();
  }

  function change_layout() {
    if( "QuickMatchPlay" in m_param )
      m_param["QuickMatchPlay"].types  <- NetworkModeMenuTypes.QUICK_MATCH;
    if( "CoopMatchPlay" in m_param )
      m_param["CoopMatchPlay"].types   <- NetworkModeMenuTypes.COOP_MATCH;
    if( "PlayerMatchPlay" in m_param )
      m_param["PlayerMatchPlay"].types <- NetworkModeMenuTypes.PLAYER_MATCH;
    m_param["CustomSearch"].types      <- NetworkModeMenuTypes.CUSTOM_SEARCH;
    m_param["CreateMatch"].types       <- NetworkModeMenuTypes.CREATE_SESSION;
    m_param["InviteCheck"].types       <- NetworkModeMenuTypes.INVITE_MATCH;
  }

  function _check_bypass() {
    if ( m_session.isInvited() ) {
      // 招待(された)セッションプレイ 開始
      ::session_recv_invite(m_session, NetworkModeMenuTypes.INVITE_MATCH);
      ::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
      ::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");
      ::set_medal_system_gamemode("GAMEMODE_NETWORK");

      if (m_parent) {
        m_parent.change_title_view_after_invited(::get_current_title_in_pack_index());
      }
    }

    // bypass処理
    if (::g_bootup_flag) {
      // (元々はindexを想定した作りになってるので、itemKeyをindex化する)
      local w_itemKey = m_itemKey;
      if (typeof(w_itemKey) != "integer") {
        w_itemKey = get_layout_index(m_param, w_itemKey);
        if (w_itemKey == null) 
          w_itemKey = 0;
      }
      // boot_check時の属性によるbypass処理
      m_itemKey = this._bypass_boot_attribute(m_session, w_itemKey, m_param);
      if (typeof(m_itemKey) == "integer") {
        // menu_bypass処理
        m_itemKey = this._bypass_last_play_mode(m_itemKey, m_param);
        if (typeof(m_itemKey) == "integer") 
          m_itemKey = get_layout_value(m_param, m_itemKey);
      }
	  ::g_bootup_flag = false;
    }
  }

  function _bypass_boot_attribute(session, _index, param) {
    local itemKey = _index;

    if (!::g_bootup_flag) 
      return itemKey;

    if (GameContent.IsBootAttribute( BootAttribute.INVITE_MESSAGE )) {
        itemKey = "InviteCheck";
        ::g_bootup_flag = false;

        print(format("+++++ bypass last play mode : %s\n", itemKey));
        // 招待(された)セッションプレイ 開始
        session_boot_invite(session, NetworkModeMenuTypes.INVITE_MATCH);
      }

    return itemKey;
  }

  function _bypass_last_play_mode(_index, param) {
    local itemKey = _index;

    if (!::g_bootup_flag) 
      return itemKey;

    if (!::g_systemdata.get_data_setting_etc__menu_bypass()) 
      return itemKey;

    switch ( ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_last_play_mode() ) {
    case LastPlayMode.NORMAL_MODE:
      break;
    case LastPlayMode.QUICK_MATCH:
      itemKey = "QuickMatchPlay";
      ::g_bootup_flag = false;
      break;
    case LastPlayMode.COOP_MATCH:
      itemKey = "CoopMatchPlay";
      ::g_bootup_flag = false;
      break;
    case LastPlayMode.PLAYER_MATCH:
      itemKey = "PlayerMatchPlay";
      ::g_bootup_flag = false;
      break;
    case LastPlayMode.CUSTOM_SEARCH:
      itemKey = "CustomSearch";
      ::g_bootup_flag = false;
      break;
    case LastPlayMode.CREATE_SESSION:
      itemKey = "CreateMatch";
      ::g_bootup_flag = false;
      break;
    }

    return itemKey;
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("mode_network", m_itemKey);

	this._autosave_last_play_mode(); // 「最後に遊んだゲームモード」をオートセーブする？
  }

  function is_loop_result_end(_loop_result) {
    local is_end = 
      (SessionWaitCheckResult.LOGOUT_RESET        == _loop_result) || 
      (SessionWaitCheckResult.ACCEPT_INVITE_RESET == _loop_result) || 
      (SessionWaitCheckResult.SIGNOUT_NETWORK     == _loop_result);
    return is_end;
  }

  function _autosave_last_play_mode() {
    // 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave();
    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
  }

  // --
  
  function _exec_QuickMatchPlay() {
    this.close(true);
    {
      local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_SEARCH_SESSION");
      m_child_result = ::session_quick(m_session, m_menu_motion.get_current_item().types); // マッチプレイ開始
    }
    this.open(true);
  }

  function _exec_CoopMatchPlay() {
    this._func_custom();
  }

  function _exec_PlayerMatchPlay() {
    this._func_custom();
  }

  function _exec_CustomSearch() {
    this._func_custom();
  }

  function _exec_CreateMatch() {
    this._func_custom();
  }

  function _func_custom() {
    this.close(true);
    {
      local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_NETWORK_MODE");
      // セッション設定画面 開始
      ::util_load_script( conv_path(SCRIPT_SESSION_UI_SETTING_PATH) );
      m_child_result = ::session_setting(m_session, m_menu_motion.get_current_item().types, null);
    }
    this.open(true);
  }

  function _exec_InviteCheck() {
    this.close(true);

    m_child_result = session_recv_invite(m_session, m_menu_motion.get_current_item().types); // 招待(された)セッションプレイ 開始

    this.open(true);
  }

  function _exec_XboxLiveParty() {
    if ( !m_session.net.isPartyJoining() ) {
      if ( m_session.net.showParty() ) {
        while (!SystemEtc.IsNeedPausing())
          wait(0);
        while ( SystemEtc.IsNeedPausing())
          wait(0);
      }
    }
    if ( m_session.net.isPartyJoining() ) {
      m_session.net.showCommunity();
    }
  }

  function _exec_Setting_Network() {
    this.close();

    // ネットワーク設定 開始
    ::util_load_script( conv_path("system/script/setting_network.nut") );
    m_child_result = setting_network(null);

    this.open();
  }

};
