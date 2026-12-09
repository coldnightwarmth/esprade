//----------------------------------------------------------------------
// モードメニュー（REPLAY）
//----------------------------------------------------------------------

function mode_replay(_menu_motion)
{
  local menu = MenuModeReplay(_menu_motion);
  return menu.exec();
}

// --

class MenuModeReplay extends MenuModeBase {

  function init() {
    m_itemKey = ::getItemKey("mode_replay"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "config/mode_replay.psb");
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("mode_replay", m_itemKey);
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

  function _exec_Replaydata_Delete() {
    m_child_result = ::delete_replay_data();
  }

};
