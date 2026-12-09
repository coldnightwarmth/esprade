//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_challenge_pause_menu()
{
  if (::g_emu_task.getStandaloneControl().m_challenge_start) {//チャレンジ開始
//コントローラ割り付けのバックアップ
    ::g_emu_task.getStandaloneControl().m_controller_ids_backup = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();

    ::util_load_script( conv_path("script/title_mode_challenge_menu.nut") );
    local _ret = mode_challenge_menu();// 1 start 2 別モードへ 3 coldリセット

    return { game_exit = 0, cold_reset = (_ret == MENU_RESULT.NEED_RESET) ? true : false};
  } else {
    local menu = null;
    if (::g_emu_task.getStandaloneControl().m_challenge_success) //チャレンジ成功
      menu = ModeChallengeClearMenu(::g_CommonSession);
    else if (::g_emu_task.getStandaloneControl().m_challenge_failure) //チャレンジ失敗
      menu = ModeChallengeFailMenu();
    else
      menu = ModeChallengePauseMenu(::g_CommonSession);
    return menu.exec();
  }
}

// --

class ModeChallengePauseMenu extends MenuSettingBase {
  m_cold_reset = null;

  constructor(_session) {
    MenuSettingBase.constructor(_session, null, false);

    m_cold_reset = false;
  }

  function init() {
    m_itemKey = ::getItemKey("mode_challenge_pause_menu");

    this.init_param(m_itemKey, "config/title_mode_challenge_pause_menu.psb");

//メニューモーションの準備
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);
    m_menu_frame.m_motion.setVariable("back_to_menu",0);
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("mode_challenge_pause_menu", m_itemKey);

    // ゲーム終了かを返す
    m_loop_result = { game_exit = 0, cold_reset = m_cold_reset };
  }

  function is_mainloop_canceled(_input) {
//Bかタッチパッドでクローズします
    if ( _input.keyPressed(KEY.B) || _input.keyPressed(KEY.SELECT) ||
      (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.L3) || ::g_input.keyPressed(KEY.R3))) ) return true;
    return false;
  }

  function _exec_Resume() { // EXIT
    m_loop_exit = true;
  }

  function _exec_Restart() {
// 同じ面開始
    ::g_emu_task.getStandaloneControl().startAcChallengeRepeat();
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

  function _exec_ChallengeSelect() {
    this.close(); // 閉じる
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;
    ::util_load_script( conv_path("script/title_mode_challenge_menu.nut") );
    if (m_child_result = mode_challenge_menu()) {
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
//コントローラ割り付けを元に戻します
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(::g_emu_task.getStandaloneControl().m_controller_ids_backup);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();  // IDのみ元に戻す

        _loop_exit = true;
        ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;
      }
      if (1 <= _ret && _ret <= 6) _cold_reset = true;
    }

    m_cold_reset = _cold_reset;
    return m_loop_exit = _loop_exit;
  }
};



//チャレンジクリアメニュー
class ModeChallengeClearMenu extends MenuSettingBase {
  m_cold_reset = null;

  c_rate_digit_num = 5;

  constructor(_session) {
    MenuSettingBase.constructor(_session, null, false);
    m_cold_reset = false;
  }

  function init() {
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

//リワードアイコンをくっきりさせるために、スムージングOFF
    m_menu_frame.layer.smoothing = false;

    m_itemKey = ::getItemKey("mode_challenge_clear_menu");
    this.init_param(m_itemKey, "config/title_mode_challenge_clear_menu.psb");

//メニューモーションの準備
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);
  }

  function mainloop_begin() {
    this.open();

    local _title_control = ::g_emu_task.getStandaloneControl();

    m_menu_frame.m_motion.setVariable("play_grade",_title_control.calcAcChallengeClearGrade());
    m_menu_frame.m_motion.setVariable("player_type",_title_control.m_acChallengeFighterType);
    m_menu_frame.m_motion.setVariable("next_text",_title_control.m_challenge_omakase ? 1 : 0);

    local msgKey = "NoticeMsg__AUTO_SAVING_SYTEMDATA";
    local backup_control = get_backup_control( BackupSegmentTypes.TITLE_DATA );
    local _autosave_dialog = backup_control.is_autosave_dialog_put_by_system() ? null : AutosaveWaitDialog(msgKey);
    if (_autosave_dialog) _autosave_dialog.Start(true);

    local _ret = ::g_systemdata.save_systemdata(true, false, SystemDataOpeBitFlag.BOTH); // systemdata autoセーブ

     // autosave_waitダイアログclose
    if (_autosave_dialog) _autosave_dialog.WaitEnd();
    _autosave_dialog = null;

//モーションのレイヤー構築待ち
//    wait(14);

    local _bomb = _title_control.m_acChallengeBombUseCount;
    if (_bomb > 99) _bomb = 99;
    local _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line1_0");
    if (_motion) _motion.setVariable("detail_num",_bomb % 10);
    _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line1_1");
    if (_motion) _motion.setVariable("detail_num",(_bomb / 10) % 10 == 0 ? 10 : (_bomb / 10) % 10);

    local _retry = _title_control.getAcChallengeRetryCountForGadget();
    if (_retry > 99) _retry = 99;
    _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line2_0");
    if (_motion) _motion.setVariable("detail_num",_retry % 10);
    _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line2_1");
    if (_motion) _motion.setVariable("detail_num",(_retry / 10) % 10 == 0 ? 10 : (_retry / 10) % 10);

    local _training = _title_control.getTrainingCountForGadget();
    if (_training > 99) _training = 99;
    _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line3_0");
    if (_motion) _motion.setVariable("detail_num",_training % 10);
    _motion = m_menu_frame.m_motion.getLayerMotion("ac_detail_line3_1");
    if (_motion) _motion.setVariable("detail_num",(_training / 10) % 10 == 0 ? 10 : (_training / 10) % 10);

//  JIGOKUレート
    local _rate = _title_control.challengeGuiGetConditionMeter(_title_control.m_acChallengeIdx, _title_control.m_acChallengeFighterType);
    local _rate_color = 0;
    if (_rate >= AC_CHALLENGE_CONDITION_METER_POINT_GOLD) _rate_color = 2;
      else if (_rate >= AC_CHALLENGE_CONDITION_METER_POINT_SILVER) _rate_color = 1; 

    m_menu_frame.m_motion.setVariable("jigoku_num_color",_rate_color);

    local _array = ::g_emu_task.splitNumArrayColor2(_rate, c_rate_digit_num);
    for (local i=0;i < c_rate_digit_num;i++) {
      local _layer = (i == 0) ? "jigoku_small_num" : format("jigoku_num_%1d",i - 1);
      local _motion = m_menu_frame.m_motion.getLayerMotion(_layer);
      if (_motion) _motion.setVariable("jigoku_num",(i == 1 && _array[i] == 10) ? 0 : _array[i]);
    }

    local _diff = _title_control.challengeGuiGetConditionMeterDiff();
    local _diff_color = 0;
    if (_diff < 0) _diff_color = 1; 
    else if (_diff == 0) _diff_color = 2; 
    m_menu_frame.m_motion.setVariable("jigoku_small_num_color",_diff_color);

    _array = ::g_emu_task.splitNumArrayColor2(_diff, c_rate_digit_num);
    for (local i=0;i < c_rate_digit_num;i++) {
      local _layer = (i == 0) ? "jigoku_num_small_num" : format("jigoku_num_small_%1d",i - 1);

      local _motion = m_menu_frame.m_motion.getLayerMotion(_layer);
      if (_motion) _motion.setVariable("jigoku_num_small",(i == 1 && _array[i] == 10) ? 0 : _array[i]);
    }
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("mode_challenge_clear_menu", m_itemKey);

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
    if (_control.m_challenge_omakase) {
// オマカセエリア（ACチャレンジ）
      local _value = _control.challengeGuiGetOmakaseArea(_control.m_acChallengeFighterType);
// オマカセレベル
      _control.loadStateAcChallenge(_value, _control.m_acChallengeFighterType,_control.m_acChallengeSide);
      _control.startAcChallengeFlowByMenu(_value,_control.m_acChallengeFighterType,SDS_DIFFICULTY_10,_control.m_acChallengeTrainingType,_control.m_acChallengeSide,_control.m_acChallengeRoute);
    } else {
// 次の面開始
      ::g_emu_task.getStandaloneControl().startAcChallengeNext();
    }

    m_loop_exit = true;
  }
  function _exec_Repeat() {
// 同じ面開始
    ::g_emu_task.getStandaloneControl().startAcChallengeRepeat();

    m_loop_exit = true;
  }
  function _exec_ChallengeSelect() {
    this.close(); // 閉じる
    ::util_load_script( conv_path("script/title_mode_challenge_menu.nut") );
    if (m_child_result = mode_challenge_menu()) {
      if (m_child_result == MENU_RESULT.NEED_RESET) m_cold_reset = true;

      m_loop_exit = true;
    } else
      this.open();
  }
};


