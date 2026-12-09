
function setting_others(_info_frame, _from_pause_menu = null)
{
  local menu = MenuSettingOthers(::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// ----

class MenuSettingOthers extends MenuSettingBase {

  function init() {
    m_itemKey = ::getItemKey("setting_others"); // 開始itemKey（もしくはindex値)
    this.init_param(m_itemKey, "config/setting_others.psb");
    this._init_menu();
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    // 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SAVEDATA);
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SOUND);
    request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

    this.close();
    ::setItemKey("setting_others", m_itemKey);
  }

  function _exec_NoseyNormalMode() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__nosey_normal_mode( m_menu_frame.get_current_subitem_index() );
  } 

  function _exec_MenuBypass() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__menu_bypass( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_OriginalBug() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_etc__org_bug_emulate( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_AutoSave() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__autosave( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_SystemdataSave() {
    ::g_systemdata.save_systemdata(false, m_from_pause_menu);
  }

  function _exec_SystemdataLoad() {
    // 手動ロード
    local res = ::g_systemdata.load_systemdata(false, m_from_pause_menu);
    if (res)  {
      // この設定メニューの表示内容も更新しないとね
      this._init_menu();
      m_menu_frame.reset();
    }
  }

  function _exec_RecordReplay() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__record_replay( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_SramClear() {
    if ( confirm_dialog("NoticeMsg__CONFIRM_CLEAR_SRAM") ) {
      ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).reset_with_emu(::g_emu_task);
      request_reset_emulator();
      result_dialog("NoticeMsg__RESULT_CLEAR_SRAM");
      ::g_systemdata.RequestAutosave(SystemDataOpeBitFlag.TITLE); // AUTOセーブ要求
    }
  }

  function _exec_MasterVolume() {
    m_menu_frame.backup();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_volume_master( m_menu_frame.get_current_subitem_index() );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).update_system();	// 反映
  }
  function _exec_Channel() {
    m_menu_frame.backup();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_channel( m_menu_frame.get_current_subitem_index() );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).update_system();	// 反映
  }

  function _exec_ResetSettings() {
    if ( confirm_dialog("NoticeMsg__SETTINGS_RESET") ) {              // 設定リセット
      local tmp = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_game_regionTag();
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).reset();
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_game_regionTag(tmp); // これだけは変更しない
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SAVEDATA).reset();
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).reset(true);	// 反映
      this._init_menu();
      m_menu_frame.reset();

      result_dialog("NoticeMsg__RES_SETTINGS_RESET");
    }
  }

  // --

  function _init_menu() {
    this._init_menu_etc();
    this._init_menu_saveload();
    this._init_menu_sound();
  }

  function _init_menu_etc() {
    // OriginalBug対応？
    if ( !getOriginalBugMode() ) {
      // 無効(非表示＆選択不可＆操作不可)
      m_param["OriginalBug"].state <- MenuItemStatus.DISABLE;
    }

    if ( ::util_is_exist_title_screen() ) {
      m_param["MenuBypass"].state <- MenuItemStatus.DISABLE;
    }
    m_param["MenuBypass"     ].subitem.index = ::g_systemdata.get_data_setting_etc__menu_bypass();
    m_param["OriginalBug"    ].subitem.index = ::g_systemdata.get_data_setting_etc__org_bug_emulate();
    m_param["NoseyNormalMode"].subitem.index = ::g_systemdata.get_data_setting_etc__nosey_normal_mode();
  }

  function _init_menu_saveload() {
    if ( ::get_backup_is_disabled() ) {
      m_param["SystemdataSave"  ].state <- MenuItemStatus.GRAYOUT;
      m_param["SystemdataLoad"  ].state <- MenuItemStatus.GRAYOUT;
      m_param["RecordReplay"    ].state <- MenuItemStatus.GRAYOUT;
      m_param["AutoSave"        ].state <- MenuItemStatus.GRAYOUT;

      m_param["NoseyNormalMode" ].state <- MenuItemStatus.GRAYOUT;
      m_param["ResetSettings"   ].state <- MenuItemStatus.GRAYOUT;
    }
    else if ( m_from_pause_menu ) {
      // ポーズメニュー時は選択できないようにする

      // 待ちゲー時
	  if (session_isWaiting()) {
        m_param["SystemdataSave"].state <- MenuItemStatus.GRAYOUT;
      }

      m_param["SystemdataLoad"].state <- MenuItemStatus.GRAYOUT;
      m_param["SramClear"     ].state <- MenuItemStatus.GRAYOUT;

      if (! ::g_emu_task.sramHotswap) 
        m_param["MemoryCard"].state <- MenuItemStatus.GRAYOUT;

      m_param["RecordReplay"    ].state <- MenuItemStatus.GRAYOUT;
      m_param["ResetSettings"   ].state <- MenuItemStatus.GRAYOUT;
    }

    if (::g_emu_task.replayMode == "play") {
      // リプレイ再生中は選択できないようにする
      m_param["MemoryCard"].state <- MenuItemStatus.GRAYOUT;
    }

    if ( !::util_is_sram_support() ) {
      // そもそもemuがSRAMをサポートしてない
      m_param["MemoryCard"].state <- MenuItemStatus.DISABLE;
    }
    if ( m_from_pause_menu || (!::isDebugBuild() && !::util_is_use_sram_clear()) ) {
      ::change_layout(m_param, "SramClear", null);
    }

    m_param["AutoSave"        ].subitem.index = ::g_systemdata.get_data_setting_savedata__autosave();
    m_param["MemoryCard"      ].subitem.index = ::g_systemdata.get_data_setting_savedata__emu_buram();
    m_param["RecordReplay"    ].subitem.index = ::g_systemdata.get_data_setting_savedata__record_replay();
  }

  function _init_menu_sound() {
    m_param["MasterVolume"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_volume_master();
    m_param["Channel"     ].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_channel();
  }

};

