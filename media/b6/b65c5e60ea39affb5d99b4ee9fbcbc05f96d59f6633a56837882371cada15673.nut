function mode_game_play(_menu_motion)
{
  local menu = MenuModeGamePlay(_menu_motion);
  return menu.exec();
}

// ----

class MenuModeGamePlay extends MenuModeBase {

  function init() {
    m_itemKey = ::getItemKey("mode_game_play"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "system/config/mode_game_play.psb");
  }

  function change_layout() {
    for (local no = 0; no < m_param.layout.len(); no++) {
      local itemKey = m_param.layout[no];
      switch (itemKey) {
      case "ScoreAttack": 
        if ( ::util_is_trial_version() ) {
          local title_prof = ::get_current_title_prof();
          if ( !(TITLE_ITEMKEY_ON_TRIAL_VERSION in title_prof && title_prof[TITLE_ITEMKEY_ON_TRIAL_VERSION]["playable"]) ) {
            m_param[itemKey].state <- MenuItemStatus.GRAYOUT;
            m_param[itemKey][MENU_ITEMKEY_DISABLE_ON_TRIAL_VERSION] <- true;
          }
          m_param[itemKey]["msgKey"] = "MenuInfoMsg__TRIAL_OTAMESHI";
        }
        break;
      }
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("mode_game_play", m_itemKey);
  }

  function _exec_NormalMode() {
    ::util_set_auto_pad_id(KEY.A);

    this.close(true);

    // ノーマルモード開始
    ::util_load_script( conv_path(SCRIPT_MODE_NORMAL_PATH) );
    m_child_result = ::mode_normal(null);

    this.open(true);
  }

  function _exec_ScoreAttack() {
    ::util_set_auto_pad_id(KEY.A);

    ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
    if ( ::mode_ranking_is_network_ok_with_sign_in() ) { // サインインしているかチェックして、していない場合はサインインを試みる
      // サインイン成功
      this.close(true);

      local last_mode  = m_session.get_game_mode();
      m_session.set_game_mode(SessionGameMode.RANKING);
      ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) );
      local rankingattack_kind = ::rankingattack_menu_select_kind();
      if ( rankingattack_kind ) {
        m_child_result = ::mode_rankingattack(rankingattack_kind);
      }
      m_session.set_game_mode(last_mode);

      this.open(true);
    }
  }

};

