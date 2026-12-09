//----------------------------------------------------------------------
// モードメニュー（MISC）
//----------------------------------------------------------------------

function mode_misc(_menu_motion)
{
  local menu = MenuModeMisc(_menu_motion);
  return menu.exec();
}

// --

class MenuModeMisc extends MenuModeBase {

  function init() {
    m_itemKey = ::getItemKey("mode_misc"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "config/mode_misc.psb");
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("mode_misc", m_itemKey);
  }

  function _exec_Manual() {
    this.close(true);

    // メニュー（マニュアル）開始
    ::util_load_script( conv_path(SCRIPT_SOFTWARE_MANUAL_PATH) );
    m_child_result = mode_manual();

    this.open(true);
  }

  function _exec_CommandList() {
    this.close();

    ::util_load_script( conv_path("system/script/mode_command.nut") );
    m_child_result = mode_command(false);

    this.open();
  }

  function _exec_SoundPlayer() {
    this.close(true);

    ::util_load_script( conv_path("system/script/play_soundmode.nut") );
    m_child_result = play_soundmode();

    this.open(true);
  }

  function _exec_StaffCredit() {
    ::g_menu_bg.close(true);
    this.close(true);

    // メニュー（STAFF CREDIT）開始
    ::util_load_script( conv_path("system/script/mode_staff.nut") );
    m_child_result = mode_staff();

    ::g_menu_bg.open(true);
    this.open(true);
  }

  function change_layout() {
    // コマンドリストあり？
    local title_prof = ::get_current_title_prof();
    if (("command_list" in title_prof) 
        && ("datafile" in title_prof["command_list"]) 
        && title_prof["command_list"]["datafile"].len() != 0
        ) {
      // コマンドリストあり
    }
    else {
      // grayout
      m_param["CommandList"].state <- MenuItemStatus.GRAYOUT;
    }
  }

};
