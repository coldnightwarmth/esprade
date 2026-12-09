//----------------------------------------------------------------------
// セーブデータ設定
//----------------------------------------------------------------------

function setting_savedata(info_frame, b_pause_menu=false)
{
  local menu = SettingSavedata(::g_CommonSession, info_frame, b_pause_menu);
  return menu.exec();
}

// --

class SettingSavedata extends MenuSettingBase {

  constructor(_session, _info_frame, _from_pause_menu) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_savedata");

    this.init_param(m_itemKey, "config/setting_savedata.psb");
    this._init_menu();
  }

  function _init_menu() {
    this._generate_subitem_format__replay_record_time(); // form差し替え
    this._init_subitem_index(); // subitem初期値
    this._change_layout();
  }

  function _generate_subitem_format__replay_record_time() {
    // ["NO RECORD", "30 min.", "60 min.", "90 min.", "120 min."],
    local list = [];
 
    local title_prof = ::get_current_title_prof();
    local config = title_prof.replay;
    local valList = config.replay_record_time_list;

    local form = m_param["ReplayRecordTime"].subitem.form;

    foreach (i, val in valList) {
      local str = "";
      if (0 == i && 0 == val) 
        str = format("%s", get_item_string(form[0]));
      else 
        str = format("%d%s", val, get_item_string(form[1]));
  
      list.append(str);
    }

    // 差し替え
    m_param["ReplayRecordTime"].subitem.form = list;
  }

  function _update_itemstate__replay_record_time(init=false) {
    if (!::isDebugBuild()) return;
    if (m_from_pause_menu) return;

    local state = MenuItemStatus.ENABLE;
    if (m_param["RecordReplay"].subitem.index == 0) {
      state = MenuItemStatus.GRAYOUT;
    }

    local visible = true;
    if (init) 
      visible = false;

    m_menu_frame.update_itemstate("ReplayRecordTime", state, visible);
  }

  function _init_subitem_index() {
    m_param["AutoSave"        ].subitem.index = ::g_systemdata.get_data_setting_savedata__autosave();
    m_param["MemoryCard"      ].subitem.index = ::g_systemdata.get_data_setting_savedata__emu_buram();
    m_param["ReplayRecordTime"].subitem.index = ::g_systemdata.get_data_setting_savedata__replay_record_time_index();
    m_param["RecordReplay"    ].subitem.index = ::g_systemdata.get_data_setting_savedata__record_replay();
  }

  function _change_layout() {
    if ( !::isDebugBuild() && !::util_is_use_sram_clear() ) {
      ::change_layout(param, "SramClear", null);
    }
    if ( m_from_pause_menu ) {
      // ポーズメニュー時は選択できないようにする

      // 待ちゲー時
      if ( ::session_isWaiting() ) {
        m_param["SystemdataSave"].state <- MenuItemStatus.GRAYOUT;
      }

      m_param["SystemdataLoad"].state <- MenuItemStatus.GRAYOUT;
      m_param["SramClear"].state <- MenuItemStatus.GRAYOUT;

      if (! ::g_emu_task.sramHotswap) {
        m_param["MemoryCard"].state <- MenuItemStatus.GRAYOUT;
      }

//      m_param["RecordReplay"].state <- MenuItemStatus.GRAYOUT;
      m_param["ReplayRecordTime"].state <- MenuItemStatus.GRAYOUT;
      m_param["ResetSettings"].state <- MenuItemStatus.GRAYOUT;
    }

    if (::g_emu_task.replayMode == "play") {
      // リプレイ再生中は選択できないようにする
      m_param["MemoryCard"].state <- MenuItemStatus.GRAYOUT;
    }

    if ( !::util_is_sram_support() ) {
      // そもそもemuがSRAMをサポートしてない
      m_param["MemoryCard"].state <- MenuItemStatus.DISABLE;
    }

    if ( !::isDebugBuild() ) {
      // デバッグ用途に降格(製品版では使用不可)
      m_param["ReplayRecordTime"].state <- MenuItemStatus.DISABLE;
    }
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();

    // 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SAVEDATA);
    ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

    setItemKey("setting_savedata", m_itemKey);
  }

  function _exec_AutoSave() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__autosave( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_MemoryCard() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__emu_buram( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_RecordReplay() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__record_replay( m_menu_frame.get_current_subitem_index() );
    this._update_itemstate__replay_record_time();
  }
 
  function _exec_ReplayRecordTime() {
    m_menu_frame.backup();
    ::g_systemdata.set_data_setting_savedata__replay_record_time_index( m_menu_frame.get_current_subitem_index() );
  }

  function _exec_SystemdataSave() {
    // 手動セーブ
    ::g_systemdata.save_systemdata(false, m_from_pause_menu);
  }
 
  function _exec_SystemdataLoad() {
    // 手動ロード
    local res = ::g_systemdata.load_systemdata(false, m_from_pause_menu);
    if (res) {
      // この設定メニューの表示内容も更新しないとね
      this._init_subitem_index();
      m_menu_frame.reset();
    }
  }

  function _exec_SramClear() {
    if ( ::confirm_dialog("NoticeMsg__CONFIRM_CLEAR_SRAM") ) {
      ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).reset_with_emu(::g_emu_task);
      ::request_reset_emulator();
      ::result_dialog("NoticeMsg__RESULT_CLEAR_SRAM");
      ::g_systemdata.RequestAutosave(SystemDataOpeBitFlag.TITLE); // AUTOセーブ要求
    }
    m_child_result = m_session.wait_check();
  }

  function _exec_ResetSettings() {
    if ( ::confirm_dialog("NoticeMsg__SETTINGS_RESET") ) {
      // 設定リセット
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SAVEDATA).reset();
      this._init_subitem_index();
      this._update_itemstate__replay_record_time();
      m_menu_frame.reset();

      ::result_dialog("NoticeMsg__RES_SETTINGS_RESET");
    }
    m_child_result = m_session.wait_check();
  }


  function _exec_Exit() {
    m_loop_exit = true;
  }

};
