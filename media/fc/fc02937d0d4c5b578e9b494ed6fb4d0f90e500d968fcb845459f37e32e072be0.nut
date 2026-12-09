function mode_help_and_options(_menu_motion)
{
  local menu = MenuModeHelpAndOptions(_menu_motion);
  return menu.exec();
}

// ----

class MenuModeHelpAndOptions extends MenuModeBase {

  function init() {
    m_itemKey = ::getItemKey("mode_help_and_options"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "config/mode_help_and_options.psb");
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
 
    // (リクエスト出すだけならタダ。)
    // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
    request_re_init_emulator();

    this.close();
    ::setItemKey("mode_help_and_options", m_itemKey);
  }

  function _exec_HowToPlay() {
    ::g_menu_bg.close(true);
    this.close(true);

    ::util_load_script( conv_path(SCRIPT_SOFTWARE_MANUAL_PATH) );
    m_child_result = ::mode_manual();

    ::g_menu_bg.open(true);
    this.open(true);
  }

  function _exec_Controller() {
    local player_no = ::util_get_start_player_no(KEY.A);

    this.close(); // 閉じる

    // コントローラ設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_CONTROLLER_PATH) );
    m_child_result = ::mode_setting_pad(null, player_no);

    this.open();
  }

  function _exec_Setting_Game() {
    this.close(); // 閉じる

    // ゲーム設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_GAME_PATH) );
    m_child_result = ::setting_game(null);

    this.open();
  }

  function _exec_Setting_Screen() {
    this.close(true); // 閉じる

    ::g_emu_task.create_emusubst(); // スクリーン設定用の代用emu画面を生成

    // スクリーン設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_PATH) );
    m_child_result = ::setting_screen(null);

    ::g_emu_task.delete_emusubst(); // スクリーン設定用の代用emu画面を解放

    this.open(true);
  }

  function _exec_Setting_Others() {
    this.close(); // 閉じる

    // その他設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_OTHERS_PATH) );
    m_child_result = ::setting_others(null);

    this.open();
  }

  function _exec_Settings() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_MODE_OPTION_PATH) );
    m_child_result = ::mode_option(m_menu_motion);

    this.open();
  }

  function _exec_SoundPlayer() {
    this.close(true);

    ::util_load_script( conv_path("system/script/play_soundmode.nut") );
    m_child_result = ::play_soundmode();

    this.open(true);
  }

  function _exec_StaffCredit() {
    ::g_menu_bg.close(true);
    this.close(true);

    ::util_load_script( conv_path(SCRIPT_MODE_STAFF_PATH) );
    m_child_result = ::mode_staff();

    ::g_menu_bg.open(true);
    this.open(true);
  }

};

