//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_osarai_pause_menu()
{
  if (::g_emu_task.getStandaloneControl().m_osarai_start) {//おさらい開始
    ::util_load_script( conv_path("script/title_mode_osarai_menu.nut") );
    local _ret = mode_osarai_menu();// 1 start 2 別モードへ 3 coldリセット

    return { game_exit = 0, cold_reset = (_ret == MENU_RESULT.NEED_RESET) ? true : false};
  } else {
    local _menu = null;
    if (::g_emu_task.getStandaloneControl().m_osarai_success) //おさらい成功
      _menu = ModeOsaraiClearMenu(::g_CommonSession);
    else if (::g_emu_task.getStandaloneControl().m_challenge_failure) //失敗
      _menu = ModeOsaraiFailMenu();
    else
      _menu = ModeOsaraiPauseMenu(::g_CommonSession);
    return _menu.exec();
  }
}

// --

class ModeOsaraiPauseMenu extends MenuSettingBase {
  m_cold_reset = null;
  m_osarai_success = null; //おさらい成功

  constructor(_session) {
    MenuSettingBase.constructor(_session, null, false);

    m_cold_reset = false;
    m_osarai_success = ::g_emu_task.getStandaloneControl().m_osarai_success; //おさらい成功
  }

  function init() {
    m_itemKey = ::getItemKey("mode_osarai_pause_menu");

    this.init_param(m_itemKey, "config/title_mode_osarai_pause_menu.psb");

//メニューモーションの準備
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);
    m_menu_frame.m_motion.setVariable("back_to_menu",1);
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("mode_osarai_pause_menu", m_itemKey);

    // ゲーム終了かを返す
    m_loop_result = { game_exit = 0, cold_reset = m_cold_reset };
  }

  function is_mainloop_canceled(_input) {
    if (m_osarai_success) return false;

//Bかタッチパッドでクローズします
    if ( _input.keyPressed(KEY.B) || _input.keyPressed(KEY.SELECT) ||
      (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.L3) || ::g_input.keyPressed(KEY.R3))) ) return true;
    return false;
  }

  function _exec_Resume() { // EXIT
    if (m_osarai_success) return;

    m_loop_exit = true;
  }

  function _exec_Restart() {
// 同じおさらい開始
    local _num = ::g_emu_task.getStandaloneControl().getNowOsaraiNumber();
    ::g_emu_task.getStandaloneControl().loadStateOsarai(_num);
    ::g_emu_task.getStandaloneControl().setupOsarai1flow();
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

    m_loop_exit = true;
  }

  function _exec_Setting() {
    this.close();
    m_menu_frame.m_motion.visible = false;

    ::util_load_script( conv_path(SCRIPT_PAUSE_OPTION_PATH) );
    local _result = ::pause_option(null, false, false, ::g_emu_task.getStandaloneControl());

//コントローラ割り付けによる、ポーズメニュークローズ用INPUTの再設定
//    func_controler_assign(m_input_back);//ひとまず

    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
      if ( ::is_savedata_capture() ) { // 上位階層で既にキャプチャされていて設定変更があった場合、セーブデータicon用 emu画面キャプチャし直し
        ::release_savedata_capture();
        ::create_savedata_capture();
      }
    }

    if ( typeof _result == "string" && _result == "reset" ) {
print("\npause_option result = ");print(_result);print("\n\n");
    } else if (_result) {
print("\npause_option result = ");print(_result);print("\n\n");
    }

    m_menu_frame.m_motion.visible = true;
    this.open();
  }

  function _exec_OsaraiSelect() {
    this.close(); // 閉じる
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;
    ::util_load_script( conv_path("script/title_mode_osarai_menu.nut") );
    if (m_child_result = mode_osarai_menu()) {
      if (m_child_result == MENU_RESULT.NEED_RESET) m_cold_reset = true;
      m_loop_exit = true;
    } else
      this.open();
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    local _loop_exit = false;
    local _cold_reset = false;

    if ( _input.keyPressed(KEY.START)) {
      ::g_menu_sound.on_decide();

      ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
      local _ret = mode_direct_menu(false);

      if (_ret > 0) {
        _loop_exit = true;
        ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;
      }
      if (1 <= _ret && _ret <= 6) _cold_reset = true;
    }

    m_cold_reset = _cold_reset;
    return m_loop_exit = _loop_exit;
  }
};



//おさらいクリアメニュー
class ModeOsaraiClearMenu extends MenuSettingBase {
  m_cold_reset = null;

  c_point_digit_num = 9;
  c_add_digit_num = 6;

  constructor(_session) {
    MenuSettingBase.constructor(_session, null, false);
    m_cold_reset = false;
  }

  function init() {
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

//リワードアイコンをくっきりさせるために、スムージングOFF
    m_menu_frame.layer.smoothing = false;

    m_itemKey = ::getItemKey("mode_osarai_clear_menu");
    this.init_param(m_itemKey, "config/title_mode_osarai_clear_menu.psb");

//メニューモーションの準備
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);
  }

  function _ranking_upload() {
    if (System.getSpec() != "ps4" && System.getSpec() != "nx") return;

//ネット非接続状態なら登録しない
    if (System.getSpec() == "ps4") {
      local _net = NetworkModule(null);
      if (!_net.isConnected()) return ;
    } else if (System.getSpec() == "nx") {
      if ( SystemEtc.isConnectedNetworkEx() == false ) return;
    }

    if (ranking_is_network_ok_with_sign_in()) {
//ランキング登録
      ::g_emu_task.getStandaloneControl().OsaraiKizunaPointRegistRanking();
    } else {
      local _net = null;
      if (System.getSpec() == "nx")
        _net = ::g_CommonSession.net;
      else
        _net = NetworkModule(null);
      // サインアウトしている場合
      if (System.getSpec() == "ps4" && !_net.isSignedinUser()) {
        printf(">>>>>> Signed out.\n");
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_SIGNOUT);
      } else if (!_net.isConnected()) {
      // ネットワークステータスがエラーの場合
        printf(">>>>>> Network error.\n");
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
      } else if (::g_network_status == NETWORK_STATUS_NONE) {
      // ネットワークステータスがなしの場合（念のためネットワークエラー扱い）
        printf(">>>>>> Status none.\n");
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
      } else {
      //他のエラー
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
      }
    }
  }

  function mainloop_begin() {
    this.open();

    local _control = ::g_emu_task.getStandaloneControl();
    local _stateNum = _control.getNowOsaraiNumber()
// 自機タイプ & カラー4色ずつ
    m_menu_frame.m_motion.setVariable("player_type",_control.osaraiGuiGetFighterTypeAndColor(_stateNum));
    local _grade = _control.osaraiGuiGetClearGrade(_stateNum);
    m_menu_frame.m_motion.setVariable("play_grade",_grade);
    m_menu_frame.m_motion.setVariable("next_text",_control.m_osarai_omakase ? 1 : 0);

    if (_control.m_osarai_last_kizuna_point_add > 0) {
      _update_layer();

      _ranking_upload();

      _update_layer();

      ::util_update_button_motion( m_menu_frame.m_motion );
      wait(3);

      local msgKey = "NoticeMsg__AUTO_SAVING_SYTEMDATA";
      local backup_control = get_backup_control( BackupSegmentTypes.TITLE_DATA );
      local _autosave_dialog = backup_control.is_autosave_dialog_put_by_system() ? null : AutosaveWaitDialog(msgKey);
      if (_autosave_dialog) _autosave_dialog.Start(true);

      local _ret = ::g_systemdata.save_systemdata(true, false, SystemDataOpeBitFlag.BOTH); // systemdata autoセーブ

// autosave_waitダイアログclose
      if (_autosave_dialog) _autosave_dialog.WaitEnd();
      _autosave_dialog = null;

      _update_layer();

      ::util_update_button_motion( m_menu_frame.m_motion );
      wait(3);

      local backupStatedata = BackupStatedata(::g_backup_control);
      if (backupStatedata) {
        local _ret = true;
//        local _create_list = [5];
        local _create_list = [OSARAI_STATEPACK];
        local _load_ret = backupStatedata.init_autosave(_create_list,true);//true 絆専用のダイアログ表示
        if (_load_ret == false) _ret = false;
      }
    } else {
//モーションのレイヤー構築待ち
      ::util_update_button_motion( m_menu_frame.m_motion );
      wait(14);
    }

    _update_layer();
  }

  function _update_layer() {
    local _control = ::g_emu_task.getStandaloneControl();

    local _bomb = _control.m_osaraiBombUseCount;
    local _motion = m_menu_frame.m_motion.getLayerMotion("kizuna_detail_line1_0");
    if (_motion) _motion.setVariable("detail_num",_bomb % 10);
    _motion = m_menu_frame.m_motion.getLayerMotion("kizuna_detail_line1_1");
    if (_motion) _motion.setVariable("detail_num",(_bomb / 10) % 10 == 0 ? 10 : (_bomb / 10) % 10);

    local _retry = _control.getOsaraiRetryCountForGadget();
    _motion = m_menu_frame.m_motion.getLayerMotion("kizuna_detail_line2_0");
    if (_motion) _motion.setVariable("detail_num",_retry % 10);
    _motion = m_menu_frame.m_motion.getLayerMotion("kizuna_detail_line2_1");
    if (_motion) _motion.setVariable("detail_num",(_retry / 10) % 10 == 0 ? 10 : (_retry / 10) % 10);


    local _array = ::g_emu_task.splitNumArrayColor2(_control.m_osarai_last_kizuna_point_add, c_add_digit_num);
    for (local i=0;i < c_add_digit_num;i++) {
      local _mot = m_menu_frame.m_motion.getLayerMotion(format("kizuna_detail_line3_%1d",i));
      if(_mot) _mot.setVariable("detail_num",_array[i]);
    }

    _array = ::g_emu_task.splitNumArrayColor2(_control.osaraiGuiGetKizunaPoint(), c_point_digit_num);
    for (local i=0;i < c_point_digit_num;i++) {
      local _mot = m_menu_frame.m_motion.getLayerMotion(format("kizuna_point_%1d",i));
      if(_mot) _mot.setVariable("detail_num",_array[i]);
    }
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("mode_osarai_clear_menu", m_itemKey);

    // ゲーム終了かを返す
    m_loop_result = { game_exit = 0, cold_reset = m_cold_reset };
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );
    return false;
  }

  function is_mainloop_canceled(_input) {
    return false;
  }

  function _exec_Next() {
    local _control = ::g_emu_task.getStandaloneControl();
// 次のおさらい開始
    local _num = 0;
    if (_control.m_osarai_omakase) {
      _num = _control.osaraiGuiGetOmakaseArea();
    } else {
      _num = _control.hs_getOsaraiNext(_control.getNowOsaraiNumber());
    }

    ::g_emu_task.getStandaloneControl().loadStateOsarai(_num);
    ::g_emu_task.getStandaloneControl().startOsaraiFlowByMenu(_num);

    m_loop_exit = true;
  }
  function _exec_Repeat() {
// 同じおさらい開始
    local _num = ::g_emu_task.getStandaloneControl().getNowOsaraiNumber();
    ::g_emu_task.getStandaloneControl().loadStateOsarai(_num);
    ::g_emu_task.getStandaloneControl().startOsaraiFlowByMenu(_num);

    m_loop_exit = true;
  }
  function _exec_OsaraiSelect() {
    this.close(); // 閉じる
    ::util_load_script( conv_path("script/title_mode_osarai_menu.nut") );
    if (m_child_result = mode_osarai_menu()) {
      if (m_child_result == MENU_RESULT.NEED_RESET) m_cold_reset = true;
      m_loop_exit = true;
    } else
      this.open();
  }
};


