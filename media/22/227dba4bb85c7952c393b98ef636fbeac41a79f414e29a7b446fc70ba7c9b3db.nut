function mode_option(_menu_motion)
{
  local menu = MenuModeOption(_menu_motion);
  return menu.exec();
}

// ----

class MenuModeOption extends MenuModeBase {

  function init() {
    m_itemKey = ::getItemKey("mode_option"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "system/config/mode_option.psb");
  }

  function change_layout() {
    if ( ! util_is_use_gamesettings() ) { 
      ::remove_layout(m_param, "Setting_GameSettings");
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    local res = ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
 
    // (リクエスト出すだけならタダ。)
    // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
    request_re_init_emulator();

    this.close();
    ::setItemKey("mode_option", m_itemKey);
  }

  function _exec_Setting_Controller() {
    local player_no = ::util_get_start_player_no(KEY.A);

    this.close(); // 閉じる

    // コントローラ設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_CONTROLLER_PATH) );
    local config_basename = null;
    if ("setting_pad_config" in m_menu_motion.m_common_config) {
      config_basename = m_menu_motion.m_common_config["setting_pad_config"];
    }
    m_child_result = mode_setting_pad(config_basename, player_no);

    this.open();
  }

  function _exec_Setting_Screen() {
    this.close(true); // 閉じる

    ::g_emu_task.create_emusubst(); // スクリーン設定用の代用emu画面を生成

    // スクリーン設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_PATH) );
    m_child_result = setting_screen(null);

    ::g_emu_task.delete_emusubst(); // スクリーン設定用の代用emu画面を解放

    this.open(true);
  }

  function _exec_Setting_Sound() {
    this.close(); // 閉じる

    // サウンド設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SOUND_PATH) );
    m_child_result = setting_sound(null);

    this.open();
  }

  function _exec_Setting_Savedata() {
    this.close(); // 閉じる

    // セーブデータ設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SAVEDATA_PATH) );
    m_child_result = setting_savedata(null);

    this.open();
  }

  function _exec_Setting_Etc() {
    this.close(); // 閉じる

    // その他設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_ETC_PATH) );
    m_child_result = setting_etc(null);

    this.open();
  }

  function _exec_Setting_GameSettings() {
    this.close(); // 閉じる

    // ゲーム設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_GAME_PATH) );
    m_child_result = setting_game(null);

    this.open();
  }

  function _exec_RestAllSettings() {
    if (confirm_dialog("NoticeMsg__SETTINGS_RESET_ALL")) {
      // 設定リセット(ALL) （反映）
      ::g_systemdata.reset_data_all(true);

      // 設定変更を完了する
      ::g_systemdata.CheckValueChangeAutosave();

      result_dialog("NoticeMsg__RES_SETTINGS_RESET_ALL");
    }
  }

};

