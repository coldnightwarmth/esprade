
function pause_help_and_options(_session, _play_replay, _is_normal_mode = false, _title_control = null)
{
  local menu = MenuPauseHelpAndOptions(_session, _play_replay, _is_normal_mode, _title_control);
  return menu.exec();
}

// ----

class MenuPauseHelpAndOptions extends MenuSettingBase {

  m_play_replay = null;
  m_is_normal_mode = null;
  m_title_control = null;

  constructor(_session, _play_replay, _is_normal_mode, _title_control) {
    ::MenuSettingBase.constructor(_session, null, true);
    m_play_replay = _play_replay;
    m_is_normal_mode = _is_normal_mode;
    m_title_control = _title_control ? _title_control.weakref() : null;
  }

  function init() {
    m_itemKey = ::getItemKey("pause_help_and_options"); // 開始itemKey（もしくはindex値)
    this.init_param(m_itemKey, "config/pause_help_and_options.psb");
    this._init_menu();
  }

  function _init_menu() {
    if (m_play_replay || !m_is_normal_mode) {
      ::remove_layout(m_param, "Setting_Game");
    }
    if ( m_session.isInNetworkGame() ) {
      m_param["Controller"]["msgKey"] = "MenuInfoMsg__CONTROLLER_CHECK"; // XXX ネット対戦中は表示のみ
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("pause_help_and_options", m_itemKey);
  }

  function _exec_HowToPlay() {
    this.close(true);

    ::util_load_script( conv_path(SCRIPT_SOFTWARE_MANUAL_PATH) );
    m_child_result = mode_manual();

    this.open(true);
  }

  function _exec_Controller() {
    local player_no = ::util_get_start_player_no(KEY.A);

    this.close(); // 閉じる

    // コントローラ設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_CONTROLLER_PATH) );
    m_child_result = ::mode_setting_pad_for_pause_menu( m_session, m_title_control, player_no, m_play_replay );

    this.open();
  }

  function _exec_Setting_Game() {
    this.close(); // 閉じる

    // ゲーム設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_GAME_PATH) );
    m_child_result = setting_game(null, true);

    this.open();
  }

  function _exec_Setting_Screen() {
    this.close(); // 閉じる

    // スクリーン設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_PATH) );
    m_child_result = setting_screen(null);

    this.open();
  }

  function _exec_Setting_Others() {
    this.close(); // 閉じる

    // その他設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_OTHERS_PATH) );
    m_child_result = setting_others(null, true);

    this.open();
  }

  function _exec_Settings() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_PAUSE_OPTION_PATH) );
    m_child_result = ::pause_option(m_session, m_play_replay, m_is_normal_mode, m_title_control);

    this.open();
  }

  function _exec_StaffCredit() {
    this.close(true);

    ::util_load_script( conv_path(SCRIPT_MODE_STAFF_PATH) );
    m_child_result = mode_staff();

    this.open(true);
  }

};
