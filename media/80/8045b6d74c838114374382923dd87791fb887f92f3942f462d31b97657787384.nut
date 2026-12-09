//----------------------------------------------------------------------
// その他 設定
//----------------------------------------------------------------------

function setting_etc(info_frame, _from_pause_menu=null)
{
  local menu = SettingEtc(::g_CommonSession, info_frame, _from_pause_menu);
  return menu.exec();
}

// --

class SettingEtc extends MenuSettingBase {

  constructor(_session, _info_frame, _from_pause_menu) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_etc");

    this.init_param(m_itemKey, "config/setting_etc.psb");
    this._init_menu();
  }

  function _init_menu() {
    this._generate_subitem_format__game_regionTag(); // form差し替え
    if ( m_from_pause_menu ) {
      // ポーズメニュー時は選択できないようにする
      m_param["OriginalBug"  ].state <- MenuItemStatus.GRAYOUT;
      m_param["GameRegion"   ].state <- MenuItemStatus.GRAYOUT;
      m_param["ResetSettings"].state <- MenuItemStatus.GRAYOUT;

      // 待ちゲー時
      if ( ::session_isWaiting() ) {
        m_param["NoseyNormalMode"].state <- MenuItemStatus.GRAYOUT;
      }
    }

    this._init_item();
    this._init_subitem_index(); // subitem初期値設定
  }

  function _generate_subitem_format__game_regionTag() {
    ::add_subitem_format__game_regionTag(m_param["GameRegion"].subitem);
  }
  
  function _init_item() {
    // OriginalBug対応？
    if ( !::getOriginalBugMode() ) {
      // 無効(非表示＆選択不可＆操作不可)
      m_param["OriginalBug"].state <- MenuItemStatus.DISABLE;
    }

    if ( ::util_is_exist_title_screen() ) {
      m_param["MenuBypass"].state <- MenuItemStatus.DISABLE;
    }
  }

  function _init_subitem_index() {
    m_param["MenuBypass"     ].subitem.index = ::g_systemdata.get_data_setting_etc__menu_bypass();
    m_param["OriginalBug"    ].subitem.index = ::g_systemdata.get_data_setting_etc__org_bug_emulate();
    m_param["NoseyNormalMode"].subitem.index = ::g_systemdata.get_data_setting_etc__nosey_normal_mode();

    foreach (i, val in m_param["GameRegion"].subitem.regionTags) {
      if (val == ::g_systemdata.get_data_setting_etc__game_regionTag()) {
        m_param["GameRegion"].subitem.index = i;
        break;
      }
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();

    // 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
    ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

    setItemKey("setting_etc", m_itemKey);
  }

  function _exec_MenuBypass() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__menu_bypass( m_menu_frame.get_current_subitem_index() );
  }
 
  function _exec_OriginalBug() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__org_bug_emulate( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_GameRegion() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__game_regionTag( m_param["GameRegion"].subitem.regionTags[ m_menu_frame.get_current_subitem_index() ] );
  }

  function _exec_NoseyNormalMode() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__nosey_normal_mode( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_ResetSettings() {
    if ( ::confirm_dialog("NoticeMsg__SETTINGS_RESET") ) {              // 設定リセット
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).reset();
      this._init_subitem_index();
      m_menu_frame.reset();

      ::result_dialog("NoticeMsg__RES_SETTINGS_RESET");
    }
    m_child_result = m_session.wait_check();
  }

  function _exec_Exit() {
    m_loop_exit = true;
  }

};
