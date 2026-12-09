//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_room_pause_menu()
{
  if (::g_emu_task.getStandaloneControl().m_room_start) {//チャレンジ開始
//コントローラ割り付けのバックアップ
    ::g_emu_task.getStandaloneControl().m_controller_ids_backup = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();

    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_PATH) );
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_SUB_PATH) );
    local _ret = mode_room();// 1 start 2 別モードへ 3 coldリセット

    return { game_exit = 0, cold_reset = (_ret == MENU_RESULT.NEED_RESET) ? true : false};
  } else {
    local menu = null;
    if (::g_emu_task.getStandaloneControl().m_room_success) //チャレンジ成功
      menu = ModeRoomClearMenu();
    else if (::g_emu_task.getStandaloneControl().m_room_failure) //チャレンジ失敗
      menu = ModeRoomFailMenu();
    else
      menu = ModeRoomPauseMenu(::g_CommonSession);
    return menu.exec();
  }
}

// --

class ModeRoomPauseMenu extends MenuSettingBase {
  m_cold_reset = null;

  constructor(_session) {
    MenuSettingBase.constructor(_session, null, false);

    m_cold_reset = false;
  }

  function init() {
    m_itemKey = ::getItemKey("mode_room_pause_menu");

    this.init_param(m_itemKey, "config/title_mode_room_pause_menu.psb");

//メニューモーションの準備
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);
    m_menu_frame.m_motion.setVariable("back_to_menu",2);//ルームメニューへ
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("mode_room_pause_menu", m_itemKey);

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
    ::g_emu_task.getStandaloneControl().startRoomMissionRepeat();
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

  function _exec_RoomMenu() {
    this.close(); // 閉じる
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_PATH) );
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_SUB_PATH) );
    if (m_child_result = mode_room(true)) {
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




class ModeRoomClearMenu {
  m_layer = null;
  m_motion = null;

  c_yen_digit_num = 4;
  c_ticket_digit_num = 2;

  constructor()
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;

    local _motion_path = conv_path("motion/title_irori_room.psb");
    local _motion_path2 = conv_path("motion/title_irori_room_mission.psb");
    s_rsc_motion_dialog.init([_motion_path, _motion_path2]);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path2) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource(::g_common_ui_rsc);

    m_motion = Motion(m_layer);
    m_motion.chara = "mission_cleared_dialog";
    m_motion.play("stand", 0);
    m_motion.visible = false;


//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function exec() {
    local _title_control = ::g_emu_task.getStandaloneControl();

    local _chara = _title_control.getNowMissionFighter();
    local _old_rank = _title_control.roomGuiGetCharaRank(_chara);
    local _old_juel_rank = _title_control.roomGuiGetMissionClearRank(_chara);
    local _ticket = _title_control.FuncRoomMissionClear();//クリアによるデータ更新

    if (System.getSpec() != "win") {
      _ranking_upload();

      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_HISTORY);
      if (::g_systemdata.IsRequestedAutosave()) ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }

    m_motion.visible = true;

    wait();

    m_motion.setVariable("player_type", _title_control.getNowMissionFighter());

    local _star = _title_control.roomGuiGetMissionStarData( _title_control.getNowMissionNumber(), _title_control.getNowMissionFighter());
    m_motion.setVariable("mission_star_type", _star.type);
    m_motion.setVariable("mission_star_big", _star.big);
    m_motion.setVariable("mission_star_small", _star.small);

    _title_control.updateRoomBarrier();

//  円
    local _yen = _title_control.getMissionGainMoneyClear( _title_control.getNowMissionNumber(), _title_control.getNowMissionSupport());
    if (_yen > 9999) _yen = 9999;//デバッグ用1万円ゲット用
    local _array = ::g_emu_task.splitNumArrayColor2(_yen, c_yen_digit_num);
    local _table = ["reward_num_xxx0","reward_num_xx0x","reward_num_x0xx","reward_num_0xxx"];
    for (local i=0;i < c_yen_digit_num;i++) {
      local _motion = m_motion.getLayerMotion(_table[i]);
      if (_motion) _motion.setVariable("gsp_num",(i == 0 && _array[i] == 10) ? 0 : _array[i]);
    }

//JUDGE_MONEY追加によってチケット数決定
    local _array = ::g_emu_task.splitNumArrayColor2(_ticket, c_ticket_digit_num);
    local _table = ["reward_ticket_num_x0","reward_ticket_num_0x"];
    for (local i=0;i < c_ticket_digit_num;i++) {
      local _motion = m_motion.getLayerMotion(_table[i]);
      if (_motion) _motion.setVariable("gsp_num",(i == 0 && _array[i] == 10) ? 0 : _array[i]);
    }

    if (_title_control.getNowMissionNumber() == 38) _title_control.trophy_TrophyUnlock("MEDAL_DEFEAT_BOSS_ALICE");

    while (true) {
      if (::g_input.keyPressed(KEY.A)) break;

      ::util_update_button_motion( m_motion );
      wait();
    }

    wait();

    {
      local _motion = Motion(m_layer);
      _motion.chara = "mission_rank_dialog";
      _motion.play("stand", 0);
      _motion.visible = true;
      _motion.setVariable("player_type", _chara);
      _motion.progress(1);

      local _rank = _title_control.roomGuiGetCharaRank(_chara);
//      printf("_rank = %d\n\n",_rank);
      if (_rank == CHARA_LEVEL_MAX) {
        _motion.setVariable("chara_rank_max", 1);
      } else {
        local _mot = _motion.getLayerMotion("chara_rank_0");
        if (_mot) _mot.setVariable("score_num", _rank % 10);
        _mot = _motion.getLayerMotion("chara_rank_1");
        if (_mot) _mot.setVariable("score_num", _rank > 9 ? (_rank / 10) % 10 : 10);
      }
      _motion.setVariable("rank_gauge", _title_control.roomGuiGetCharaRankGauge(_chara));

      local _motion_array = [];
      for (local i=0;i<7;i++) _motion_array.append(_motion.getLayerMotion(format("next_rank_money_%1d",i)));
      gadget_motion_num_set_color2(_motion_array,"gsp_num",_title_control.roomGuiGetCharaEXPNext(_chara),7,"gsp_color",0);
      _motion_array = [];
      for (local i=0;i<9;i++) _motion_array.append(_motion.getLayerMotion(format("judge_money_%1d", (i % 8 == 0) ? 8-i : i)));
      gadget_motion_num_set_color2(_motion_array,"gsp_num",_title_control.roomGuiGetJudgeMoney(),9,"gsp_color",0);

      local _rank_up_voice = false;

//ジュエルランク
      local _juel_rank = _title_control.roomGuiGetMissionClearRank(_chara);
      _motion.setVariable("jewel_level", _juel_rank);
      if (_old_juel_rank < _juel_rank) {
        _motion.setVariable("jewelup", 1);
        _title_control.roomEsperRankupBonusItem();
        _rank_up_voice = true;
      }

      if (_old_rank < _rank) {
        _motion.setVariable("rankup", 1);
        _title_control.roomEsperRankupBonusItem();
        _rank_up_voice = true;
      }

      if (_rank_up_voice)
        _title_control.playVoiceScene_esperRankUp();  // ボイス


//PS4はSDK6以降、決定ボタン変更対応必須
      if (System.getSpec() == "ps4") {
        local _title_prof = ::get_current_title_prof();
        if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
          _motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        }
      }

      while (true) {
        if (::g_input.keyPressed(KEY.A)) break;
        ::util_update_button_motion( _motion );
        wait();
      }
    }

    m_motion = null;

    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_PATH) );
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_SUB_PATH) );
    local _ret = mode_room(true);// 1 start 2 別モードへ 3 coldリセット
    return { game_exit = 0, cold_reset = (_ret == 3) ? true : false};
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
      ::g_emu_task.getStandaloneControl().roomRegistRanking();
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
}

//ミッション失敗メニュー
class ModeRoomFailMenu {
  m_layer = null;
  m_motion = null;
  m_cursor = null;

  constructor()
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;

    local _motion_path = conv_path("motion/title_irori_room.psb");
    local _motion_path2 = conv_path("motion/title_irori_room_mission.psb");
    s_rsc_motion_dialog.init([_motion_path,_motion_path2]);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path2) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource(::g_common_ui_rsc);

    m_motion = Motion(m_layer);
    m_motion.chara = "mission_failed_dialog";
    m_motion.play("stand", 0);
    m_motion.visible = true;

    m_cursor = ::getItemKey("mode_room_fail_menu_cursor",0);
    m_motion.setVariable("failed_cursor_pos_y",m_cursor);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function exec() {

    local _title_control = ::g_emu_task.getStandaloneControl();
    _title_control.FuncRoomMissionFail();

    for (local i=0;i<84;i++) {
      ::util_update_button_motion( m_motion );
      wait();
    }

    local _exit = false;
    while (_exit == false) {
      if (::g_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();// SE再生
        _exit = true;
      } else if (::g_input.keyPressed(KEY.UP) && m_cursor > 0) {
        ::g_menu_sound.on_move_cursor();// SE再生
        m_cursor = 0;
        m_motion.animateVariable("failed_cursor_pos_y",m_cursor,10);
        wait(3);
      } else if (::g_input.keyPressed(KEY.DOWN) && m_cursor < 1) {
        ::g_menu_sound.on_move_cursor();// SE再生
        m_cursor = 1;
        m_motion.animateVariable("failed_cursor_pos_y",m_cursor,10);
        wait(3);
      }

      ::util_update_button_motion( m_motion );
      wait();
    }
    m_motion = null;

    setItemKey("mode_room_fail_menu_cursor", m_cursor);

    if (m_cursor == 0) {
// 同じ面開始
      ::g_emu_task.getStandaloneControl().startRoomMissionRepeat();
      return { game_exit = 0, cold_reset = false };
    }

    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_PATH) );
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ROOM_SUB_PATH) );
    local _ret = mode_room(true);// 1 start 2 別モードへ 3 coldリセット
    return { game_exit = 0, cold_reset = (_ret == MENU_RESULT.NEED_RESET) ? true : false};
  }
}
