//----------------------------------------------------------------------
// ノーマルモード（standaloneでplay）
//----------------------------------------------------------------------

function play_standalone(_play_replay = false, _replay_mode = BackupGameMode.NORMAL, _disable_sns = false)
{
  if ( !::session_isInSessionWaitingGame(::g_CommonSession) ) { // セッション待ちゲー時でない
    ::set_medal_system_gamemode("GAMEMODE_LOCAL");
  }
  local game_exit = 0;

  ::g_emu_task.pause = true;
  ::g_emu_task.visible = false;
  ::g_replay_back_menu = REPLAY_BACK_NONE;

//ゲーム中メニューSEをポーズにしないようにします
//  ::g_menu_sound.pause(true);

  if ( !::_play_standalone_is_medal_system_check_stop(_play_replay, _replay_mode, ::g_CommonSession) ) 
    ::resume_medal_system_check();

/// XXX isshiki UGCエラーダイアログ表示テスト
//  ::ugc_error_dialog();

  do {
    game_exit = ::_play_standalone_main(_play_replay, _replay_mode, _disable_sns);
  } while (!game_exit);

  if ( !::_play_standalone_is_medal_system_check_stop(_play_replay, _replay_mode, ::g_CommonSession) ) 
    ::suspend_medal_system_check();

  ::g_menu_sound.pause(false);

  return game_exit; // ゲーム終了かを返す
}

// ----

function _play_standalone_main(_play_replay, _replay_mode, _disable_sns) 
{
  ::_play_standalone_set_medal_system_prohibit_give(_play_replay);

  local game_exit = ::play_standalone_start_emulator();
  if (game_exit) {
    return game_exit;
  }

  if ( !_play_replay ) {
    ::g_systemdata.update_system_all();
  }

  ::util_load_script( conv_path("system/script/play_standalone_sub.nut") ); // play_standalone / pause_main のサブ処理
  ::util_load_script( conv_path(SCRIPT_PAUSE_MAIN_PATH) );

  local title_control = _play_standalone_create_title_control(::g_emu_task, _play_replay);
  local title_gadget = _play_standalone_create_title_gadget(::g_emu_task);
  g_title_gadget = title_gadget;

  local paused_start = false;
  if ( !_play_replay && !::session_isInSessionWaitingGame(::g_CommonSession) ) 
    paused_start = ::play_standalone_load_check_when_start(title_control); // NormalMode開始時のstatedataチェック&ロード

  try_reset_emulator();

  ::g_emu_task.pause   = false;
  ::g_emu_task.visible = true;

  setItemKey("pause_main", "Resume"); //開始前にメニューカーソル位置を初期化

  game_exit = ::_play_standalone_gameloop(_play_replay, _replay_mode, paused_start, title_control, title_gadget);

  _play_standalone_delete_title_control(::g_emu_task, _play_replay, title_control);
  _play_standalone_delete_title_gadget(::g_emu_task, title_gadget);

  ::g_emu_task.pause   = true;
  ::g_emu_task.visible = false;

  _play_standalone_end_emulator(); // エミュレータ終了

  if (game_exit) // ゲーム終了でない時はバージョン切替なので、systemdataに取得しない
    ::g_systemdata.capture_system_all(); // システム状態をsystemdataに取得

  request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

  g_title_gadget = null;

  return game_exit;
}

function _play_standalone_is_medal_system_check_stop(_play_replay, _replay_mode, _session) 
{
  // ノーマルモード以外のリプレイやセッション待ちゲーでは実績チェック処理そのものを実行しない
  return ( (_play_replay && BackupGameMode.NORMAL != _replay_mode) || ::session_isInSessionWaitingGame(_session) );
}

function _play_standalone_set_medal_system_prohibit_give(_play_replay) 
{
  // リプレイ再生/体験版/待ちゲーでは実績は開かない
  local prohibit = _play_replay || ::util_is_trial_version() || ::session_isInSessionWaitingGame(::g_CommonSession);
  ::set_medal_system_prohibit_give( prohibit );
}

function _play_standalone_gameloop_isplaying_func(_title_control,player_input,_restart_count,_restart_dialog , _play_replay)
{
  for (local _player = 0;_player < 2;_player++)
    _restart_dialog[_player].update_nx_button(_player);

  if (!_title_control.isPlaying()) {
    for (local _player = 0;_player < 2;_player++)
      _restart_dialog[_player].set_button(0);
    return;
  }

  for (local _player = 0;_player < 2;_player++) {
    if (player_input[_player] && player_input[_player].keyPressed(::util_get_pad_key_for_rapid(_player))) {
      ::util_update_rapid_speed(_player);
      ::util_system_set_rapid_speed(_player);
    }
  }

//pause_mainのリスタートと条件を合わせます
  if (_play_standalone_is_disable_save(_play_replay, _title_control)) {
    for (local _player = 0;_player < 2;_player++)
      _restart_dialog[_player].set_button(0);
    return;
  }

  for (local _player = 0;_player < 2;_player++) {
    local _restart_key = ::util_get_pad_key_for_restart(_player);
    if (player_input[_player] && player_input[_player].key(_restart_key)) {
      _restart_count[_player]++;

//ボタンによるリスタートの判定
      if (_restart_count[_player] == 1) {
        local _key = player_input[_player] ? player_input[_player].key(_restart_key) : 0;
//printf("restart button on %d %x\n",_key,_key);
        _restart_dialog[_player].set_button(_key);
      } else if (_restart_count[_player] < RESTART_BUTTON_PRESS_FRAME + 1) {
      } else if (_restart_count[_player] == RESTART_BUTTON_PRESS_FRAME + 1) {
        local _do_restart_custom_function = false;
        local _title_prof = ::get_current_title_prof();
        if ("use_restart_custom_function" in _title_prof && _title_prof.use_restart_custom_function) {
          _do_restart_custom_function = restart_custom_function();
        }
        if (!_do_restart_custom_function) {
          local _restart_point = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).get_quick_restart();
          if (_restart_point < 0 || 1 < _restart_point) _restart_point = 0;
          util_restart_game(_restart_point);
        }
      } else {
        _restart_dialog[_player].set_button(0);
      }
    } else {
      if (_restart_count[_player] > 0) {
        _restart_count[_player] = 0;
//printf("restart button off\n");
        _restart_dialog[_player].set_button(0);
      }
    }
  }
}

function _play_standalone_gameloop(_play_replay, _replay_mode, _paused_start, _title_control, _title_gadget)
{
  local input       = ::g_input;
  local player_input = [null , null];
//コントローラ配置による更新はfunc_controler_assignで行われる

  local _restart_count = [ 0 , 0 ];
  local _restart_dialog = [null,null];

  local session     = ::g_CommonSession;
  local game_exit   = 0;
  local debug_value = _play_standalone_get_debug_value();
  local latencyRegion = DrawLatencyInPlayerControlRegion(_play_replay);

  local _replay_od = null;  // リプレイ前のoverdrive値の保存先
  local _replay_current_overdrive = null;// リプレイ前のg_current_overdrive保存

  local _reset_cnt = 0;     // サービス（コイン）ボタン長押し電プチ対応（雨月用）

  local network_replay_control = null;

//コントローラ配置による更新
  func_controler_assign(player_input);

  if ( _play_replay && _replay_mode == BackupGameMode.NETWORK ) {
    network_replay_control = NetworkReplayControlBase(session);
    ::g_emu_task.setStateCheckControl(network_replay_control);
  }

  local _title_prof = ::get_current_title_prof();
  if (!("network_disable" in _title_prof && _title_prof.network_disable)) {
    if (!("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking)) {
      checkNetworkFirst(_title_control);

//サインインチェックを先に行って再登録処理を呼びます、NX問題なし
      if (ranking_is_network_ok_with_sign_in()) tryRegistRanking(_title_control);
    }
  }

  for (local i=0;i<Restart.NUM;i++)
    _restart_dialog[i] = DialogRestart();

//タイトル固有のメインループ開始時呼び出し関数
  if ( "use_title_gameloop_first_script" in _title_prof && _title_prof.use_title_gameloop_first_script) {
    _title_control.title_gameloop_first_script()
  }

  while ( !game_exit ) {
    local disable_state_save = ::_play_standalone_is_disable_save(_play_replay, _title_control);
//リプレイ終了のチェック
    if (!::g_replay_end_bypass && _play_standalone_check_replay_status(session, _title_control, _play_replay, _replay_mode, disable_state_save)) {
      _play_replay = _play_standalone_clean_replay_status(_title_control, _title_gadget, _play_replay, _replay_od, _replay_current_overdrive);
    }

    if ( _title_control && _title_control.sys_is_trial_version_finished() ) {
      local letsbuy_result = _title_control.sys_show_letsbuy_dialog(::g_systemdata);
      if ( letsbuy_result.purchased )
        _title_control.sys_clear_trial_version(::g_emu_task, ::g_systemdata); // 購入したので通常プレイ継続
      if ( game_exit = letsbuy_result.game_exit ) // 体験版プレイ終了、ダイアログ表示
        break; // モード終了
    }

    if ( _play_replay ) {
      ::_play_standalone_check_jump_forward_loop(session); // リプレイ再生モード(JUMP_FORWARD空回し)対策
      if (System.getSpec() != "nx")
      if ( (game_exit = session.wait_check()) )
        break;
    } else {//リプレイではなく普通にプレイしているときだけの処理
      _play_standalone_gameloop_isplaying_func(_title_control,player_input,_restart_count,_restart_dialog , _play_replay);
    }

    local _title_need_pause = false;
    if ( "use_title_pause_menu_script" in _title_prof && _title_prof.use_title_pause_menu_script) {
      if (_title_control.is_need_pause()) {//タイトル固有のポーズ要求、アクセスはここだけ
        _title_control.reset_need_pause();
        _title_need_pause = true;
      }
    }
    // pauseキー入力検出 pauseした方がよい状況かも検出
    if (!_play_replay && //リプレイが再生終了したがリプレイ状態のままの場合に、ポーズメニューを開くことがないようにします
        ::is_pause_possible() &&
        (_paused_start || ::g_replay_end_bypass ||
          _title_need_pause || //タイトル固有のポーズ要求
//コントローラ割り付けがなくなっている場合に備えて、全体インプットによるメニューボタン
          ::g_input.keyPressed(KEY.SELECT) ||
          (System.getSpec() == "nx" && (::g_input.keyPressed(KEY.L3) || ::g_input.keyPressed(KEY.R3))) ||
         ( player_input[0] && player_input[0].keyPressed(::util_get_pad_key_for_menu(0))) || 
         ( player_input[1] && player_input[1].keyPressed(::util_get_pad_key_for_menu(1))) || 
         SystemEtc.IsNeedPausing() || //PS4 HOME MENUなど
         _play_standalone_is_need_pausing(_play_replay, _title_control))//XBOX用？
       ) {

//クイックリスタートの表示OFF
      for (local i=0;i<Restart.NUM;i++) {
        _restart_dialog[i].set_button(0);
        _restart_count[i] = 0;
      }

      {
        local _record_replay_back_state = true;
        if ( "use_title_pause_menu_script" in _title_prof && _title_prof.use_title_pause_menu_script) {
          if (_title_control.is_need_pause_menu_script()) //おさらい、ACチャレンジ中はリプレイ用復帰ステート保存を行わない
            _record_replay_back_state = false;
        }
        if (_record_replay_back_state) {
          local backupStatedata = BackupStatedata(null, false); // エラー表示なし
          backupStatedata.from_emu(::g_replay_back_state);
          backupStatedata.set_statedata_struct(::g_replay_back_state);
        }
      }

      ::g_replay_is_start = false;
      if (::g_replay_end_bypass) ::g_emu_task.pause = false;
      _paused_start = false;
      if (_title_gadget) {
        if ("exec_controller_info" in _title_gadget) _title_gadget.exec_controller_info(null);
        if ("gadgetPause" in _title_gadget) _title_gadget.gadgetPause();
        _title_gadget.onoffRankLine(false);
        _title_gadget.moviePause(true);
      }
      local pause_pad_id = ::util_get_start_pad_id( ::util_get_pad_key_for_menu() );
      local pause_result = ::_play_pause(session, _play_replay, _replay_mode, _title_control, _title_gadget, pause_pad_id);

      func_controler_assign(player_input);

      game_exit = pause_result.game_exit;
      if ( (game_exit && game_exit != GAME_EXIT_RESULT_REPLAY_NEXT) || pause_result.cold_reset )
        break; // モード終了

      // リプレイ再生
      if (::g_replay_is_start) {
        if ("use_m2pcm" in _title_prof && _title_prof.use_m2pcm)
          while (!::g_emu_task.initializedPCM) wait(0); // PCM初期化が終わってないうちにロードすると、BGMが鳴らない可能性がある

        local _struct_data = get_backup_struct(BackupSegmentTypes.EMU_REPLAY1)["root"];
        local _struct_array = _struct_data["_00_replay_data"];
        local _struct = _struct_array[BACKUP_REPLAY_TEMP];
        printf("\t>>> ======= replay start =======\n");
        ::g_replay_is_start = false;
        ::g_replay_gmode = _struct._01_added_value._10_submode;
//再生開始時のOD状態を保存
        _replay_current_overdrive = ::g_current_overdrive;
        _replay_od = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("OverDrive");//これは設定値であって現在値ではない
        ::g_emu_task.setAttribute("x-overdrive", 0);
        _play_replay = true;
        game_exit = null;
        if (null != _title_control) {
          _title_control.sys_initialize(_play_replay, ::g_emu_task, ::g_systemdata, true);
        }
        if (null != _title_gadget) {
          _title_gadget.sys_initialize(::g_emu_task, ::g_systemdata);
        }
        ::g_state_struct_restart_loaded = true;
        ::_play_standalone_start_replay(_play_replay, false);
        ::g_menu_sound.pause(true);
        ::g_emu_task.pause = false;
        ::g_emu_task.visible = true;
        ::g_emu_task.opacity = 255;
        if (::g_movie_player) ::g_movie_player.visible = false;
        if (null != _title_gadget) _title_gadget.onoffGadget();
      } else {
        if (_title_gadget) {
          _title_gadget.moviePause(false);
          if ("gadgetPause" in _title_gadget) _title_gadget.gadgetPause(false);
        }
      }
      if ( ::g_replay_control && ::g_replay_control.is_initialized() == false )
        ::g_replay_control = null;
      if ( _title_control )
        _title_control.sys_clear_need_pausing(::g_systemdata);
      if (_title_gadget) 
        _title_gadget.onoffRankLine(true);
    }

    if (_play_replay) {//リプレイ再生中
      if (::g_replay_control)
        ::g_replay_control.update();
      if (input.keyPressed(KEY.B)) {
        if(!::g_replay_end_bypass && ::_play_standalone_is_replay_exit(session)) {//リプレイ終了ダイアログ
          _play_replay = _play_standalone_clean_replay_status(_title_control, _title_gadget, _play_replay, _replay_od,_replay_current_overdrive);
          continue;
        } else {
          ::g_emu_task.pause = false;
        }
      }
    }

    if ( _title_control )
      _title_control.sys_mainloop(_play_replay, ::g_emu_task, ::g_systemdata); // タイトルごとに毎フレーム実行する処理(ステートとして残らないことに注意)

    if ( _title_gadget )
      _title_gadget.sys_mainloop(::g_emu_task, ::g_systemdata); // タイトルごとに毎フレーム実行する処理

    if (!::isMasterBuild && ::isDebugBuild() ) {
      ::_play_standalone_gameloop_debug(debug_value, ::g_emu_task, input);
    }

    if ( !::isMasterBuild() ) {
      ::_play_standalone_gameloop_nomaster(::g_systemdata, ::g_emu_task, input);
    }

    wait(0);
  }

  if (_title_gadget) _title_gadget.reset_movie();

  ::stop_replay();

  if ( network_replay_control ) {
    network_replay_control.exit_status(::g_emu_task, ::g_systemdata);
    ::g_emu_task.setStateCheckControl(null);
  }

  return game_exit;
}

function _play_standalone_is_need_pausing(_play_replay, _title_control)
{
  if (!_play_replay && _title_control)
    return _title_control.sys_is_need_pausing(::g_systemdata);
  else
    return false;
}

function _play_standalone_get_debug_value()
{
  local debug_value = null;
  if ( ::isDebugBuild() ) {
    local title_prof = ::get_current_title_prof();
    if ( ("command_list" in title_prof) 
         && ("datafile" in title_prof.command_list) 
         && title_prof.command_list.datafile.len() != 0
         ) {
      debug_value = DebugCommandValue();
    }
  }
  return debug_value;
}

s_step_exec <- false;

function _play_standalone_gameloop_debug(_debug_value, _emu_task, _input)
{
  if (_debug_value)
    _debug_value.update_status();

  if (_input.keyPressed(KEY.L3)) {
    if ( _input.key(KEY.L2) ) {
      ::create_savedata_capture();
      ::host_save_screenshot( ::get_savedata_capture() );
      ::release_savedata_capture();
    }
    else {
      s_step_exec = !s_step_exec;
      _emu_task.pause = s_step_exec;
    }
  }
  if (s_step_exec) {
    _emu_task.pause = true;
    if (_input.keyPressed(KEY.R3)) {
      _emu_task.pause = false;
    }
  }
}

s_nomaster_last_right_stick_x <- 0;

function _play_standalone_gameloop_nomaster(_systemdata, _emu_task, _input)
{
  if ( _input.key(KEY.L2) ) {
    local max_speed = 6-1;
    local value_low  = 0.5;
    local value_high = 0.5;
    local speed = _emu_task.getRunSpeed();
    local dspeed = 0;
    local right_stick_x = _input.getRightAnalogStickX();
    if (_input.keyPressed(KEY.R3)) {
      dspeed = 0 - speed;
    }
    else if ( s_nomaster_last_right_stick_x < value_low && value_high < right_stick_x && speed < max_speed ) {
      dspeed = 1;
    }
    else if ( -value_low < s_nomaster_last_right_stick_x && right_stick_x < -value_high && -max_speed < speed ) {
      dspeed = -1;
    }
    if ( 0 != dspeed ) {
      local se_value = dspeed > 0 ? SE_ID_TABLE.VALUE_INC : SE_ID_TABLE.VALUE_DEC;
      speed += dspeed;
      _emu_task.setRunSpeed(speed);
      ::g_menu_sound.on_se(speed == 0 ? SE_ID_TABLE.ENTER : se_value);
      printf("set run speed: %s\n", speed);
    }
    s_nomaster_last_right_stick_x = right_stick_x;
  }
}

function play_standalone_start_emulator()
{
  local game_exit = 0;

  if ( re_init_emulator() )  // 必要ならemulatorを再初期化
    request_reset_emulator();

  // エミュレータ作動
  if (!::g_emu_task.initialized) {
    ::g_menu_nowloading.setCoord(0,0);
    ::g_menu_nowloading.open(NowLoadingTypes.NOW_LOADING, null);
    while (!::g_emu_task.initialized) {
      game_exit = session.wait_check();
      if (game_exit) 
        break;

      wait(0);
    }
    ::g_menu_nowloading.close();
  }
  return game_exit;
}

function _play_standalone_end_emulator()
{
  reset_emulator();
}

function _play_standalone_start_replay(_play_replay, _disable_sns)
{
  // リプレイ処理開始
  if (_play_replay) {
    start_replay_play(); // リプレイ再生 開始
    ::util_load_script(conv_path(SCRIPT_PLAY_REPLAY_PATH)); // リプレイ再生定義
    ::g_replay_control = PlayReplay( _disable_sns );
    ::g_replay_control.init(0);
  }

  print(format("current replayMode : [%s]\n", ::g_emu_task.replayMode));
}

function _play_standalone_check_replay_status(_session, _title_control, _play_replay, _replay_mode, _disable_state_save)
{
  local _game_exit = false;
  if (::is_replay_complete(::g_emu_task)) {   // リプレイ再生時で再生が完了した？ / リプレイ記録がMAXまでいった？
    if (::g_emu_task.replayMode == "play") {
      ::g_emu_task.pause = true;
      ::g_menu_sound.pause(false);
      ::stop_replay();
      _game_exit = true;
    }
    else if (::g_emu_task.replayMode == "record" && !::get_backup_is_disabled() && !::util_is_trial_version()) {
      ::g_emu_task.pause = true;
      ::g_menu_sound.pause(false);

      ::_play_standalone_save_recorded_replay(_session, _play_replay);

      ::g_menu_sound.pause(true);
      ::g_emu_task.pause = false;
    }
  }
  return _game_exit;
}

function _play_standalone_clean_replay_status(_title_control, _title_gadget, _play_replay, _od, _current_overdrive)
{
  if (::g_replay_control) {
    ::g_replay_control.close();
    ::g_replay_control = null;
  }

  local backupStatedata = BackupStatedata(null, false); // エラー表示なし

  // リプレイのバージョンを戻す
  if (::g_emuver_change) {
    if (::g_movie_player) ::g_title_gadget.reset_movie();
    ::g_emu_task.releaseMachine();
    ::g_emu_task.loadCoreModuleNum(::g_replay_backver);
    ::g_emu_task.loadEmuModuleNum(::g_replay_backver);
    ::g_emu_task.createMachine();
    ::reset_emulator(null);
    ::g_emu_task.setEmuPcmInfo();
    ::g_emuver_change = false;
  }

  local _title_prof = ::get_current_title_prof();
  if ("replay_view_do_reset" in _title_prof && _title_prof.replay_view_do_reset) {
//ROM変更を戻すためにアトリビュート設定してリセットします
    backupStatedata._to_emu_attr(::g_replay_back_state);
    ::reset_emulator(null);
  }

  backupStatedata.to_emu(::g_replay_back_state, false, false, true);

//もとの状態にしたがってオーバードライブセットします
//  if (g_current_overdrive)//リプレイ終了時、リセットがかかってemulator_overdrive_off()が呼ばれていたため、常にfalse
  if (_current_overdrive)//リプレイ開始時に記録したg_current_overdriveを使うようにします
    emulator_overdrive_setting_set();
  else
    emulator_overdrive_off();
//  ::g_emu_task.setAttribute("x-overdrive", _od);

  ::g_replay_gmode = null;
  if (null != _title_control) {
    _title_control.sys_initialize(_play_replay, ::g_emu_task, ::g_systemdata, true);
  }
  if (null != _title_gadget) {
    _title_gadget.sys_initialize(::g_emu_task, ::g_systemdata);
    _title_gadget.onoffGadget();
  }
  if (::g_movie_player) {
    ::g_movie_player.visible = true;
    if (_title_gadget) _title_gadget.moviePause(false);
  }
  ::stop_replay();
  ::g_replay_end_bypass = true;
  ::g_state_struct_restart_loaded = true;

  ::g_emu_task.setAttribute("s-bgm_vol", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM"));
  ::g_emu_task.setAttribute("s-se_vol" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE"));

  ::g_emu_task.setAttribute("s-sound_eq5", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("EQ_0"));
  ::g_emu_task.setAttribute("s-sound_eq4", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("EQ_1"));
  ::g_emu_task.setAttribute("s-sound_eq3", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("EQ_2"));
  ::g_emu_task.setAttribute("s-sound_eq2", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("EQ_3"));
  ::g_emu_task.setAttribute("s-sound_eq1", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("EQ_4"));

  ::g_emu_task.setPlayReplayFastForwardSpeed(0);
  ::g_emu_task.setPlayReplaySlowExp(0);

  return false;
}

function _play_standalone_save_recorded_replay(_session, _play_replay)
{
  // [呼ばれるタイミング] プレイ記録中に、プレイ時間が規定値オーバーした場合
  local game_exit = 0;
  local saved = false;
  ::create_savedata_capture();  // セーブデータicon用 emu画面キャプチャ
  while (!game_exit && !saved && !_session.wait_check()) {
    // ダイアログ
//    ::motion_dialog_confirm(DIALOG_NORMAL_REPLAY_FULL);
//ダイアログの内容が新しく作られていたらしい
    ::motion_dialog_normal(DIALOG_NORMAL_INFO_REPLAY_FULL);

    // リプレイセーブ
    ::g_emu_task.getStandaloneControl().setupReplayScoreEtc();
    local _regist_ranking = false;  // [補足] ガレッガは決め打ち。120分オーバーするプレイはランキング登録対象外
    ::g_emu_task.getStandaloneControl().writeReplayData(_regist_ranking);

    // 記録時のリプレイ停止、以前はwriteReplayDataでやっていた
    if (::g_emu_task.replayMode == "record") ::stop_replay();

    saved = true;
    //if (::confirm_dialog("NoticeMsg__REPLAY_SAVERECORD_END_NORMAL_MODE"))  {
/*
      local res = save_replay_data();
      if (res) {
        saved = true;
        // リプレイ保存完了ダイアログ処理
        while (::save_replay_complete_dialog()) {
          game_exit = ::confirm_terminate__play_standalone(_session, _play_replay); // ゲーム終了確認
          if (game_exit) 
            break;
        }
        break;
      }
      else {
        // セーブ失敗したらもう一度セーブするか確認
      }
*/
    //}
    //else
    //  break; // セーブしない
  }
  ::release_savedata_capture(); // セーブデータicon用 emu画面キャプチャ破棄

  if (saved == false) {
    // リプレイ記録終了ダイアログ処理
    while (::record_replay_complete_dialog()) {
      game_exit = ::confirm_terminate__play_standalone(_session, _play_replay);  // ゲーム終了確認
      if (game_exit) 
        break;
    }
  }
  return game_exit;
}

function _play_standalone_create_title_control(_emu_task, _play_replay)
{
  local title_control = null;
  local title_prof    = ::get_current_title_prof();
  if ("standalone_script" in title_prof) {
    system( conv_path(title_prof["standalone_script"]) ); // 個別スクリプトをロード、タイトルが切り替わっても同じクラスなので毎回ロード
    title_control = TitleStandAloneControl();
    title_control.sys_initialize( _play_replay, _emu_task, ::g_systemdata );
    _emu_task.setStandaloneControl(title_control);
  }

  return title_control;
}

function _play_standalone_create_title_gadget(_emu_task)
{
  local title_gadget = null;
  local title_prof   = ::get_current_title_prof();
  if ("gadget_script" in title_prof) {
    system( conv_path(title_prof["gadget_script"]) ); // 個別スクリプトをロード、タイトルが切り替わっても同じクラスなので毎回ロード
    title_gadget = TitleGadget();
    title_gadget.sys_initialize( _emu_task, ::g_systemdata );
    _emu_task.setStandaloneGadget(title_gadget);
  }

  return title_gadget;
}

function _play_standalone_delete_title_control(_emu_task, _play_replay, _title_control)
{
  if (_title_control) {
    _emu_task.setStandaloneControl(null);
    _title_control.sys_finalize(_play_replay, _emu_task, ::g_systemdata);
  }
}

function _play_standalone_delete_title_gadget(_emu_task, _title_gadget)
{
  if (_title_gadget) {
    _emu_task.setStandaloneGadget(null);
    _title_gadget.sys_finalize(_emu_task);
  }
}

function _play_standalone_check_jump_forward_loop(_session)
{
  while (::g_emu_task.getPlayReplayMode() == PlayReplayMode.JUMP_FORWARD) {
    if ( ::g_replay_control )
      ::g_replay_control.update();
    wait(0);
  }
}

function _play_standalone_is_replay_exit(_session)
{
  ::g_emu_task.pause = true;
  ::g_menu_sound.pause(false);
  ::g_menu_sound.on_enter(); // SE再生

  local game_exit = ::confirm_terminate__play_standalone(_session, true);

  ::g_menu_sound.pause(true);

  if ( ::g_replay_control )
    ::g_replay_control.disp_set();

  return game_exit;
}

// --

class PlayStandaloneTrialVersionControl extends MenuFrameBase {
  
  m_frame_count    = null;
  m_script_control = false;
  m_disable_start  = false;
  m_rsc       = null;
  m_indicator = null;
  m_frame     = null;

  static FRAME_COUNTDOWN = 60*10;
  static OPACITY = 64;
  static POS_X = -64/2;
  static POS_Y = -SCREEN_YSIZE*0.85/2;

  constructor() {
    ::MenuFrameBase.constructor();

    m_frame_count    = null;
    m_script_control = false;
    m_disable_start  = false;

    local title_prof = ::get_current_title_prof();
    if ( TITLE_ITEMKEY_ON_TRIAL_VERSION in title_prof ) {
      if ( "frame_time_limit" in title_prof[TITLE_ITEMKEY_ON_TRIAL_VERSION] ) {
        m_frame_count = title_prof[TITLE_ITEMKEY_ON_TRIAL_VERSION]["frame_time_limit"];
        printf("trial version: frame count = %s\n", m_frame_count);
        m_rsc = Resource();
        local font_path = conv_path(MENU_TRIAL_FONT_PATH);
        m_rsc.load(font_path);
        while (m_rsc.loading)
          wait(0);

        m_indicator = Indicator( layer, m_rsc.find(font_path) );
        m_indicator.setCoord(POS_X, POS_Y);
        m_indicator.print( "0" );
        ::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録
        m_frame = DialogFrame(layer, "dialog", "stand", m_indicator.left, m_indicator.top, m_indicator.width, m_indicator.height, OPACITY);
      }
      if ( "script_control" in title_prof[TITLE_ITEMKEY_ON_TRIAL_VERSION] ) {
        m_script_control = title_prof[TITLE_ITEMKEY_ON_TRIAL_VERSION]["script_control"];
        printf("trial version: checked by script = %s\n", m_script_control);
      }
    }
    else {
      m_disable_start = true;
    }
  }

  function check_finish(_title_control) {
    local finish = false;
    if ( null != m_frame_count ) {
      if ( this._check_timer() )
        finish = true;
    }
    if ( m_script_control ) {
      if ( _title_control.is_finished_on_trial_version(::g_emu_task) ) 
        finish = true;
    }
    if ( m_disable_start ) {
      if ( ::g_input.keyPressed(KEY.ALL & (~::util_get_pad_key_for_menu())) ) {
        finish = true;
      }
    }
    return finish;
  }
  
  function show_letsbuy_dialog(_systemdata) {
    ::g_emu_task.pause = true;
    local game_exit = false;
    local purchased = false;
    local guideKey = m_disable_start ? "GuideBody__LETS_BUY_WITH_BACK_TO_MENU_AND_GAME" : "GuideBody__LETS_BUY_WITH_QUIT_AND_BACK_TO_MENU";
    local paramLists_IDs = _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
    local result = ::letsbuy_dialog("NoticeMsg__LETS_BUY_2", guideKey, true);
    _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(paramLists_IDs);
    _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).complete_only_IDs(true);
    if ( LetsBuyDialogResult.PURCHASED == result ) {
      ::_play_standalone_set_medal_system_prohibit_give(false); // 以降は実績が開くように
      purchased = true;
      ::g_emu_task.pause = false;
    }
    else if ( LetsBuyDialogResult.DECIDE == result ) {
      if ( m_disable_start )
        game_exit = true;
      else {
        SystemEtc.ExitGame();
      }
    }
    else if ( LetsBuyDialogResult.CANCEL == result ) {
      if ( m_disable_start ) {
        ::g_emu_task.pause = false;
      }
      else {
        game_exit = true;
      }
    }
    for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
      ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
    }

    return { game_exit = game_exit, purchased = purchased };
  }

  function _check_timer() {
    local finish = false;
    if ( m_frame_count <= FRAME_COUNTDOWN ) {
      if (m_frame_count == FRAME_COUNTDOWN ) {
        m_frame.open(false);
      }

      layer.visible = true;
      m_indicator.visible = true;
      m_indicator.print( format("%d", m_frame_count/60) );
    }

    if ( m_frame_count-- < 0 ) {
      finish = true;
    }
    return finish;
  }

  function is_disable_start() {
    return m_disable_start;
  }

};

// --

class PlayStandaloneDebugCounter extends MenuFrameBase {

  m_indicator = null;
  m_frame = null;

  static OPACITY = 64;
  static POS_X = -SCREEN_XSIZE*0.85/2;
  static POS_Y =  SCREEN_YSIZE*0.85/2;

  constructor() {
    ::MenuFrameBase.constructor();

    local rsc = Resource();
    local font_path = conv_path(MENU_MULTI_FONT_PATH);
    rsc.load(font_path);
    while (rsc.loading)
      wait(0);
    
    m_indicator = Indicator( layer, rsc.find(font_path) );
//    m_indicator.visible = true;
    m_indicator.visible = false;
    m_indicator.print( "000000000" );
    m_indicator.setRight(POS_X);
    m_indicator.setTop(POS_Y);
    ::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録
    m_frame = DialogFrame(layer, "dialog2", "stand", m_indicator.left, m_indicator.top, m_indicator.width, m_indicator.height, OPACITY);
  }

  function poll(_emu_task) {
    if ( _emu_task.getEnableLogging() ) {
      local dropped = System.getUsedFrame() > System.getInterval() ? '*' : ' ';
      m_indicator.print(format("%c%08d", dropped, System.getTotalGameLoopCount()));
      m_indicator.setRight(POS_X);
      layer.visible = true;
    }
    else {
      layer.visible = false;
    }
  }

};

// --

class DebugCommandValue {
  debug_indicator = null;
  state_check_char = null;
  layer = null;
  rsc = null;

  constructor() {
    // 必要なリソースをロード
    local multi_font_path    = conv_path(MENU_MULTI_FONT_PATH);
    local state_check_path   = conv_path(CONFIG_STATE_CHECK_PATH);
    rsc = Resource();
    rsc.load(multi_font_path, 
             state_check_path);
    while (rsc.loading)
      wait(0);

    layer = ScaledLayer();
    layer.smoothing = true; // レイヤスムージング
	
    debug_indicator = Indicator(layer, rsc.find(multi_font_path));
	
    debug_indicator.visible		= true;
    debug_indicator.left		= - 1920 / 2;
    debug_indicator.top			= - 1080 / 2;
    debug_indicator.fontColor	= 0xffffffff;

    state_check_char = rsc.find(state_check_path).root.root.player_chara;
  }

  function update_status() {
    getStateCharId(state_check_char, 0, debug_indicator);
  }
};

// ----

function _play_pause(_session, _play_replay, _replay_mode, _title_control, _title_gadget, _pause_pad_id)
{
  local result = { game_exit = 0, cold_reset = false };
  local disable_state_save = _play_standalone_is_disable_save(_play_replay, _title_control);

  if ( _title_control ) {
    if ( !_play_replay ) {
      _title_control.sys_force_close_player_auto_assign(); // 乱入促進表示を強制的に閇じる
    }
    _title_control.pause_menu_before_start(::g_emu_task, ::g_systemdata, ::g_inputHub, _pause_pad_id);
  }

  // pauseメニューを開く
  local last_emu_task_pause = ::g_emu_task.pause;
  local last_sound_pause = ::g_menu_sound.is_pause();

//ポーズ中エミュタスクのマルチスレッドを停止します
  ::g_emu_task.multiThread = false;

  ::g_emu_task.pause = true;
  ::g_menu_sound.pause(false);

  local title_prof = ::get_current_title_prof();
  if ( "use_title_pause_menu_script" in title_prof && title_prof.use_title_pause_menu_script) {
    if (_title_control.is_need_pause_menu_script()) {
      result = _title_control.pause_menu_script(_pause_pad_id);
    } else {
      ::g_menu_sound.on_matching_ok(); // SE再生 openへ変更
      ::util_load_script(conv_path(SCRIPT_PAUSE_MAIN_PATH));
      result = pause_main( _session, _play_replay, _replay_mode, disable_state_save, _title_control, _title_gadget, _pause_pad_id );
    }
  } else
  if ( ! ::isDebugBuild() ) {
    ::g_menu_sound.on_matching_ok(); // SE再生 openへ変更
    ::util_load_script(conv_path(SCRIPT_PAUSE_MAIN_PATH));
    result = pause_main( _session, _play_replay, _replay_mode, disable_state_save, _title_control, _title_gadget, _pause_pad_id );
  }
  else {
    if (!isMasterBuild() && ::g_input.key(KEY.L) ) {
      system(conv_path("system/script/_test_pause_par.nut"));
      result.game_exit = pause_par( _session );
    }
    else if (!isMasterBuild() && ::g_input.key(KEY.R) ) {
      system(conv_path("system/script/_test_pause_dump.nut"));
      result.game_exit = pause_dump( _session );
    }
    else {
      ::g_menu_sound.on_matching_ok(); // SE再生 openへ変更
      ::util_load_script(conv_path(SCRIPT_PAUSE_MAIN_PATH), true);
      result = pause_main( _session, _play_replay, _replay_mode, disable_state_save, _title_control, _title_gadget, _pause_pad_id );
    }
  }

  // ポーズ解除時押されているボタンがゲームに反映されないようにする
  if (_title_control) {
    _title_control.pause_menu_key_mask(::g_emu_task, ::g_systemdata, ::g_inputHub);
  }

  if ( ::g_replay_control ) {
    // 表示状態だった場合だけ、インフォメーションフレームを再表示させる
    ::g_replay_control.disp_set();
  }


//コールドリセットではなくゲームプレイ中でゲーム終了（リプレイ再生開始）ではないときREADY表示
  if (!result.cold_reset && !result.game_exit) {
    if (_title_control.isPlaying()) {
// ガジェットモーションのポーズ
      if (g_title_gadget) g_title_gadget.pauseGadget(true);

      if ( "use_title_pause_menu_after_script" in title_prof && title_prof.use_title_pause_menu_after_script &&
           _title_control.is_need_pause_menu_after_script()) {
        _title_control.pause_menu_after_script();
      } else {
        local pause_ready = DialogPauseReady();
        pause_ready.init();
        pause_ready.exec();
        pause_ready = null;
      }

// ガジェットモーションのポーズ
      if (g_title_gadget) g_title_gadget.pauseGadget(false);
    }
  }

  if ( result.game_exit != GAME_EXIT_RESULT_REPLAY_NEXT ) {
    ::g_menu_sound.pause( last_sound_pause );
    ::g_emu_task.pause =  last_emu_task_pause;

//ポーズ後エミュタスクのマルチスレッドを再開します
    ::g_emu_task.multiThread = true;
  }

  return result;
}

function _play_standalone_is_disable_save(_play_replay, _title_control)
{
  local disable_state_save = _title_control && _title_control.is_prohibit_state_save(_play_replay, ::g_emu_task); 
  return disable_state_save;
}

// ----

class StandAlonePushStartFrame extends DlgMenuFrameBase {
  static BG_OPACITY         = 192;
  static MAX_OPACITY        = 255;
  static FRAME_WAIT_ANIME   = 60;
  static FRAME_DECIDE_SHOW  = 12;
  static FRAME_DECIDE_HIDE  =  3;
  static FRAME_KEEP         = 60*8;
  static DECIDE_TIMES       =  3;
  static DECIDE_TIMES       =  3;

  m_rsc        = null;
  m_indicator  = null;
  m_icon_code  = null;
  m_state      = null;
  m_count      = null;
  m_keep_count = null;
  m_times      = null;
  m_text       = null;

  function init() {
    local font_path      = conv_path(MENU_MULTI_FONT_PATH);
    local icon_code_path = conv_path(CONFIG_FONT_ICON_CODE_PATH);
    m_rsc = Resource();
    m_rsc.load(font_path, icon_code_path);
    while (m_rsc.loading)
      wait(0);
    m_indicator = Indicator(layer, m_rsc.find(font_path));
    m_indicator.setFontScale(1.5);
    m_icon_code = m_rsc.find(icon_code_path).root.icon_code;
    m_keep_count = 0;

//    this._print_wait_text();//press to joinの非表示
    this._update_frame();

    layer.visible = false;
  }

  function open() {
    if ( layer.visible || m_text == "" )
      return;

    this._open( null );
  }

  function _open( _id ) {
    layer.visible = true;

//    frame = DialogFrame(layer, "dialog", "stand", frame_x, frame_y, frame_w, frame_h, BG_OPACITY);
    if ( null == _id ) {
//      this._print_wait_text();//press to joinの非表示
    } else
      this._print_decide_text(_id);
//    this._update_frame();
//    this._update_coord();
//    frame.open();
    
//    m_indicator.visible = true;
    m_indicator.visible = false;

    m_state = 0;
    m_count = FRAME_WAIT_ANIME;
    m_indicator.stopAnime();
    m_indicator.opacity = MAX_OPACITY;
  }

  function close() {
    if (!layer.visible)
      return;

    m_indicator.visible = false;

    if (frame) {
      frame.close(); 
      frame = null;
    }

    layer.visible = false;
  }

  function keep_alive() {
    m_keep_count = 0;
  }

  function decide(_id) {
    this._open( _id );

    m_state = 0;
    m_count = FRAME_DECIDE_SHOW;
    m_times = DECIDE_TIMES;
  }

  function set_coord(_x, _y) {
    ::DlgMenuFrameBase.set_coord(_x, _y);
    m_indicator.setCoord(frame_x, frame_y);
  }

  function poll() {
    if (m_keep_count >= FRAME_KEEP) {
      this.close()
      return;
    }
//    this.open()
    m_keep_count++;

    switch (m_state) {
    case 0:
      if (m_count-- <= 0)
        m_state++;
      break;

    case 1:
      m_indicator.animateOpacity(0, FRAME_WAIT_ANIME, 0);
      m_state++;
      break;

    case 2:
      if (!m_indicator.animating) {
        m_indicator.animateOpacity(MAX_OPACITY, FRAME_WAIT_ANIME, 0);
        m_state++;
      }
      break;

    case 3:
      if (!m_indicator.animating) {
        m_state = 0;
        m_count = FRAME_WAIT_ANIME;
      }
      break;
    }
  }

  function poll_playing() {
    switch (m_state) {
    case 0:
      if (m_count-- <= 0) {
        m_indicator.visible = false;
        m_count = FRAME_DECIDE_HIDE;
        m_state++;
      }
      break;

    case 1:
      if (m_count-- <= 0) {
//        m_indicator.visible = true;
        if (m_times-- <= 0) {
          this.close();
          m_state++;
        }
        else {
          m_count = FRAME_DECIDE_SHOW;
          m_state--;
        }
      }
      break;

    case 2:
      break;
    }
  }

  function _update_frame() {
    // 現在の文字幅で表示座標を右下端とした位置にあわせる
    {
      frame_w = m_indicator.getWidth();
      frame_h = m_indicator.getHeight();
      frame_x = -frame_w;
      frame_y = -frame_h;

      m_indicator.setCoord(frame_x, frame_y);

      // 下地のウインドウ幅も変更する
      if ( frame )
        frame.setSize(frame_x, frame_y, frame_w, frame_h, false, 0);
    }
  }

/*
  function _print_wait_text() {
    m_text = ::get_item_string("MenuItemText__LOCAL_MODE_PUSH_START_TO_JOIN", m_icon_code);
    m_indicator.print( m_text );
  }
*/

  function _print_decide_text(_id) {
    local print_pad_id = _id + 1;
//    local key = "MenuItemText__LOCAL_MODE_DECIDE_JOIN_ID_" + print_pad_id.tostring();
    local key = "MenuItemText__LOCAL_MODE_DECIDE_JOIN_ID"
    m_text = format( ::get_item_string(key, m_icon_code), print_pad_id);
    m_indicator.print( m_text );
  }

};

// ----

class TitleStandAloneControlBase {

  m_player_auto_assign = null;
  m_push_start_frame = null;
  m_last_connected = null;
  m_empty_pad_ids = null;
  m_trial_version_control = null;

  m_replay_enable = true;
//  m_replay_enable = false;
  m_ranking_mode = null;
  m_ranking_replay = null;
  m_replay_no = null;

  m_primary_player_no = 0; // XXX 現状、プライマリユーザは1P固定

  static PAD_ID_NO_ASSIGN = -1;

  // -- override用

  // ノーマルモードメインループ前に実行される処理
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param EmuAttr        _emu_attr    ゲーム設定情報
  // 返り値なし
  function init(_play_replay, _emu_task, _emu_attr) {};

  // ノーマルモードメインループ後に実行される処理
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function exit(_play_replay, _emu_task) {};

  // タイトルごとに毎フレーム実行する処理(ステートとして残らないことに注意)
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param SystemData     _systemdata  システムデータ
  // 返り値なし
  function poll(_play_replay, _emu_task, _systemdata) {};

  // ステートセーブ禁止タイミングか
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値 bool 禁止か
  function is_prohibit_state_save(_play_replay, _emu_task) { 
    return false;
  }

  // ノーマルモードリセット発行時に実行される処理
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function on_reset(_play_replay, _emu_task) {};

  // 解像度が変更された時に実行される処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function on_resolution_change(_emu_task) {};

  // ポーズ開始時キーマスク処理準備用
  // @param EmuTaskWrapper _emu_task   エミュレータ
  // @param SystemData     _systemdata システムデータ
  // @param InputHub       _inputHub   InputHub
  // @param integer        _pad_id     ポーズを掛けたpad_id
  // 返り値なし
  function pause_menu_before_start(_emu_task, _system_data, _inputHub, _pad_id) {};

  // リーダーボードに登録する追加情報の設定
  // @param _kind       ランキング種別
  // @param _score      変換するスコア
  // @param _sub_index  サブランキング種別
  // @param _columns    追加する情報
  // 返り値なし
  function append_leaderboard_extended_columns(_kind, _score, _sub_index, _columns) {};

  // ポーズ解除時キーマスク処理
  // @param EmuTaskWrapper _emu_task   エミュレータ
  // @param SystemData     _systemdata システムデータ
  // @param InputHub       _inputHub   InputHub
  // 返り値なし
  function pause_menu_key_mask(_emu_task, _system_data, _inputHub) {
    // 押されているボタンがゲームに反映されないようにする
    for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
      _emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
    }
  }

  // ロードしたステートを適用直前にcallbackで呼ばれる処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function before_apply_state(_emu_task) {};

  // ロードしたステートを適用直後にcallbackで呼ばれる処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function after_apply_state(_emu_task) {};

  function is1PlayerPlay() {};

  // 指定したプレイヤーがゲームプレイ中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param integer        _player_no   エミュ中でのプレイヤー番号
  // 返り値 bool           プレイ中か
  function is_player_active(_emu_task, _player_no) {
    return true;
  }

  // 指定したプレイヤーがゲーム参加可能な状態か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param integer        _player_no   エミュ中でのプレイヤー番号
  // 返り値 bool
  function is_player_startable(_emu_task, _player_no) { 
    return true;
  }

  // 指定したプレイヤーの乱入促進表示座標を取得
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param integer        _player_no   エミュ中でのプレイヤー番号
  // 返り値 table                       座標{ x, y }
  function get_push_start_frame_coord(_emu_task, _player_no) { 
    local coords = [ // XXX とりあえずセーフエリア一杯
                    { x = -SCREEN_XSIZE/2, y = -SCREEN_YSIZE/2},
                    { x =  SCREEN_XSIZE/2, y = -SCREEN_YSIZE/2},
                    { x = -SCREEN_XSIZE/2, y =  SCREEN_YSIZE/2},
                    { x =  SCREEN_XSIZE/2, y =  SCREEN_YSIZE/2},
                    { x =  0,              y =  SCREEN_YSIZE/2},
                    ];
    return coords[ _player_no ];
  }

  // 体験版終了条件が成立したか
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値 bool 終了
  function is_finished_on_trial_version(_emu_task) { 
    return false;
  }

  // 現在のガジェットモードを取得
  // 返り値 int ガジェットモード
  function set_gadget_mode(_mode) {}
  function get_gadget_mode()      { return 0; }
  function is_gadget_play()       { return false; }
  function is_gadget_logo()       { return false; }
  function is_gadget_demo()       { return false; }
  function is_gadget_opening()    { return false; }
  function is_gadget_ending()     { return false; }

  // --

  function sys_initialize(_play_replay, _emu_task, _systemdata, _no_init_player_assign = false) {
    this._clear_emu_task_status(_emu_task);
    local emu_attr = EmuAttr();
    emu_attr.capture_from_emu(_emu_task);
    this.init(_play_replay, _emu_task, emu_attr);

    //アナログをデジタルに割り当てる
    g_emu_task.SetTransferAnalogToDigital(1);

    m_trial_version_control = ::util_is_trial_version() ? PlayStandaloneTrialVersionControl() : null;

    if ( !_play_replay && !_no_init_player_assign ) {
      this._init_player_auto_assign(_emu_task, _systemdata);
    }
    m_last_connected = null;
  }

  function sys_finalize(_play_replay, _emu_task, _systemdata, _no_clear_player_assign = false) {
    if ( !_play_replay && !_no_clear_player_assign ) {
      this._exit_player_auto_assign(_emu_task, _systemdata);
    }
    this.exit(_play_replay, _emu_task);
    this._clear_emu_task_status(_emu_task);
  }

  function sys_mainloop(_play_replay, _emu_task, _systemdata) {
    if (!_emu_task.pause) this.poll(_play_replay, _emu_task, _systemdata);
  }

  function sys_reset(_play_replay, _emu_task, _systemdata) {
    if (!_play_replay) {
//リセット時割り当ての初期化を行わず、そのままエミュへ設定する
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();
    }

    this._clear_emu_task_status(_emu_task);
    this.on_reset(_play_replay, _emu_task);

    for (local i=0;i<Restart.NUM;i++)
      g_state_struct_restart_captured[i] = false;
  }

  function sys_is_need_pausing(_systemdata) {
    return this._is_need_pausing(_systemdata);
  }

  function sys_clear_need_pausing(_systemdata) {
    return this._clear_need_pausing(_systemdata);
  }

  function sys_is_player_assigned(_player_no) {
    return (typeof _player_no == "integer") && m_player_auto_assign && (_player_no < m_player_auto_assign.len()) && (m_player_auto_assign[_player_no] != null);
  }

  // 乱入促進表示を強制的に閇じる
  function sys_force_close_player_auto_assign() {
    for (local no = 0; no < m_player_auto_assign.len(); no++) {
      if ( null != m_push_start_frame[no] ) {
        m_push_start_frame[no].close();
      }
    }
  }

  // 指定したプレイヤーの指定emukeyのいずれかが押されたかを判定する
  function sys_is_on_emu_key(_player_no, _emu_key, _emu_task) {
    if ( m_player_auto_assign && (null != m_player_auto_assign[_player_no]) ) {
      local current_on = _emu_task.getEmuKeyCurrentOn(_player_no);
      if ( _emu_key & current_on ) {
        return true;
      }
    }
    return false;
  }
  
  function sys_is_trial_version_finished() {
    if (m_trial_version_control) {
      return m_trial_version_control.check_finish(this);
    }
    else
      return false;
  }
  
  function sys_show_letsbuy_dialog(_systemdata) {
    local last_pause = ::g_menu_sound.is_pause();
    ::g_menu_sound.pause(false);
    local result = m_trial_version_control.show_letsbuy_dialog(_systemdata);
    ::g_menu_sound.pause(last_pause);
    return result;
  }

  function sys_clear_trial_version(_emu_task, _systemdata) {
    m_trial_version_control = null;
    this.sys_finalize(false, _emu_task, _systemdata, true);
    this.sys_initialize(false, _emu_task, _systemdata, true);
  }

  // 以下2P以降乱入処理
  function _init_player_auto_assign(_emu_task, _systemdata) {
    m_player_auto_assign = [];
    m_push_start_frame   = [];
    m_empty_pad_ids      = [];
    for (local pad_id = 0; pad_id < ::g_inputHub.inputNum; pad_id++) {
      m_empty_pad_ids.append(pad_id);
    }

//初期化処理の封印、変数の初期化だけしておきます
    for (local no = 0; no < ::util_get_player_input_num(); no++) {
      m_player_auto_assign.append( null );
      m_push_start_frame.append( null );
    }

//リセット時割り当ての初期化を行わず、そのままエミュへ設定する
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();
  }

  function _exit_player_auto_assign(_emu_task, _systemdata) {
    local paramLists_IDs = _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
    for (local player_no = 0; player_no < m_push_start_frame.len(); player_no++) {
      m_push_start_frame[player_no] = null;
      if ( !SystemEtc.isEnableChangeControllerId() && (player_no != m_primary_player_no) ) {
        // ID完全自動割当時は、プライマリプレイヤー以外はデフォルト状態へ
        local pad_id = paramLists_IDs[player_no];
        ::set_medal_system_presence("PRESENCE_DEFAULT", pad_id);
      }
    }
  }

  function _release_no_primary_player(_paramLists_IDs, _player_no, _no_append = false) {
    local last_pad_id = _paramLists_IDs[_player_no];
    if ( PAD_ID_NO_ASSIGN != last_pad_id ) {
      ::set_medal_system_presence("PRESENCE_DEFAULT", last_pad_id);
      if (!_no_append) 
        m_empty_pad_ids.append(last_pad_id);
      // for (local index = 0; index < m_empty_pad_ids.len(); index++) printf("empty_pad_id[%s] = %s\n", index, m_empty_pad_ids[index]);
    }
    _paramLists_IDs[_player_no] = PAD_ID_NO_ASSIGN;
  }

  function _check_player_auto_assign(_emu_task, _systemdata) {
    local ret = false;
    local num = m_empty_pad_ids.len();
    for (local index = 0; index < num; index++) {
      local pad_id = m_empty_pad_ids[index];
      local keys = ::g_inputHub.inputAt(pad_id).keyPressed(KEY.ALL);
      if ( 0 != keys ) {
        if (keys & KEY.START) {
          this._set_player_auto_assign(_emu_task, _systemdata, pad_id);
          ret = true;
        }
        else {
          for (local no = 0; no < m_push_start_frame.len(); no++) {
            local frame = m_push_start_frame[no];
            if (frame) 
              frame.keep_alive();
          }
        }
        break;
      }
    }
    this._update_player_auto_assign(_emu_task, _systemdata);
    return ret;
  }

  function _set_player_auto_assign(_emu_task, _systemdata, _start_pad_id) {
    local paramLists_IDs = _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
    for (local no = 0; no < m_player_auto_assign.len(); no++) {
      if ( null == m_player_auto_assign[no] && this._is_player_can_assign(_emu_task, no) ) {
        local old_id = paramLists_IDs[no];
        m_player_auto_assign[no] = _start_pad_id;
        paramLists_IDs[no]       = _start_pad_id;
        ::util_set_pad_id_with_check_same(paramLists_IDs, no, old_id);
        this._remove_empty_pad_id( _start_pad_id );
        printf("id[player_no=%s] = start_pad_id:%s\n", no, _start_pad_id);
        // for (local index = 0; index < m_empty_pad_ids.len(); index++) printf("empty_pad_id[%s] = %s\n", index, m_empty_pad_ids[index]);
        // for (local index = 0; index < m_push_start_frame.len(); index++) printf("push_start_frame[%s] = %s\n", index, m_push_start_frame[index]);
        _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(paramLists_IDs);
        _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).complete_only_IDs(true);
        _emu_task.setSystemKeyFilterCurrentOn(no, 0xffffffff);
 
 //ガレッガの2P有効化したらここでエラー、とりあえずコメントアウト
 /////       ::mode_main_set_presence_game_title(_start_pad_id);
 
        ::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE", _start_pad_id);
        ::set_medal_system_context("PLAYMODE_LOCAL_MODE", "CONTEXT_TYPE_PLAYMODE", _start_pad_id);
/// XXX isshiki 未使用なので削除
/*
        m_push_start_frame[no].decide( _start_pad_id );
*/
        break;
      }
    }
  }

  function _update_player_auto_assign(_emu_task, _systemdata) {
    for (local no = 0; no < m_player_auto_assign.len(); no++) {
      if (no == m_primary_player_no)
        continue; // プライマリプレイヤーは外れない

      if ( null != m_player_auto_assign[no] ) {
        if ( !this._is_player_can_assign(_emu_task, no) ) {
          // 参加可能な状態でなくプレイも終了すれば、割当を解除
          printf("startable = %s active = %s, pad_id[player_no=%s] is released.\n",  this.is_player_startable(_emu_task, no), this.is_player_active(_emu_task, no), no);
          m_player_auto_assign[no] = null;
          if ( !SystemEtc.isEnableChangeControllerId() ) {
            local paramLists_IDs = _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
            this._release_no_primary_player(paramLists_IDs, no); // ID完全自動割当時は割当なしへ
            _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(paramLists_IDs);
            _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).complete_only_IDs(true);
          }
        }
/// XXX isshiki 未使用なので削除
/*
        else {
          m_push_start_frame[no].poll_playing();
        }
*/
      }
/// XXX isshiki 未使用なので削除
/*
      else { // 未割当て状態
        if ( this._is_player_can_assign(_emu_task, no) )
          m_push_start_frame[no].poll();
        else
          m_push_start_frame[no].close();
      }
*/
    }
  }

  function _is_player_can_assign(_emu_task, no) {
    // 割り当てが可能か
    return ( this.is_player_startable(_emu_task, no) || this.is_player_active(_emu_task, no) );  // ロードした場合も考慮して、プレイ中かも見る
  }

  function _is_need_pausing(_systemdata) {
    local connected = ::g_inputHub.connected;
    if (connected != m_last_connected) {
      m_last_connected = connected;
      local playerNum = ::util_get_player_real_num();
      local paramLists_IDs = _systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
      for (local no = 0; no < playerNum; no++) {
        local id = paramLists_IDs[no];
        if ( null != m_player_auto_assign[no] && (id >= 0) && (0 == (connected & (1 << id)) ) ) {
          return true;
        }
      }
    }
    return false;
  }

  function _remove_empty_pad_id( _remove_id ) {
    for (local index = 0; index < m_empty_pad_ids.len(); index++) {
      if ( _remove_id == m_empty_pad_ids[index] ) {
        m_empty_pad_ids.remove(index);
        break;
      }
    }
  }

  function _clear_need_pausing(_systemdata) {
    local connected = ::g_inputHub.connected;
    m_last_connected = connected;
  }

  function _clear_emu_task_status(_emu_task) {
    _emu_task.setSystemKeyInit();
    for (local no = 0; no < ::util_get_player_input_num(); no++) {
      _emu_task.setEmuKeyFilter(no, 0);
    }
  }

//ステートセーブに使われる情報作成、title_standaloneで実装
  function make_cur_info()
  {
    local _info = {};
    _info["clock"] <- 0;
    _info["round"] <- 0;
    _info["type"] <- 0;
    _info["score"] <- 0;
    return _info;
  }

//ゲーム開始時に呼び出す関数
  function on_game_start_flag_clear() {
//リプレイ再生時、リスタート用ステートクリアされないようにします
    if (g_emu_task.replayMode == "play" ) return;

//ゲーム開始時に各種ロード系フラグのクリア
    g_state_struct_restart_loaded = false;
    g_state_quick_loaded = false;

    for (local i=0;i<Restart.NUM;i++)
      g_state_struct_restart_captured[i] = false;
  }

//リスタート用ステートセーブ
  function on_game_start_restart_save(_point) {
    local title_prof = ::get_current_title_prof();
    if (_point == Restart.BEFORE_SELECT) {
// リプレイ再生中はセーブしない
      if (g_emu_task.replayMode != "play" && g_state_struct_restart_loaded == false) {
        if ( "quick_restart_state_no_compress" in title_prof && title_prof.quick_restart_state_no_compress)
          ::g_emu_task.CaptureStateDataStructNoCompress(g_state_struct_restart[Restart.BEFORE_SELECT]);
        else
          ::g_emu_task.CaptureStateDataStruct(g_state_struct_restart[Restart.BEFORE_SELECT]);
        g_state_struct_restart_captured[Restart.BEFORE_SELECT] = true;
      }
    } else if (_point == Restart.AFTER_SELECT) {
//リスタート用ステートセーブ
      if (g_emu_task.replayMode != "play") {// リプレイ再生中はセーブしない
        if ( "quick_restart_state_no_compress" in title_prof && title_prof.quick_restart_state_no_compress)
          ::g_emu_task.CaptureStateDataStructNoCompress(g_state_struct_restart[Restart.AFTER_SELECT]);
        else
          ::g_emu_task.CaptureStateDataStruct(g_state_struct_restart[Restart.AFTER_SELECT]);
        g_state_struct_restart_captured[Restart.AFTER_SELECT] = true;
      }
    }
  }

//ランキング用機体情報作成、title_standaloneで実装
  function getShipTypeForRanking() {
    return 1;
  }

//リプレイデータ用情報セット、title_standaloneで実装
  function setupReplayScoreEtc() {
    printf("warning setupReplayScoreEtc not implement\n");
  }
};

// ----

// 初回起動時のネットワークチェック
// 返り値なし
function checkNetworkFirst(_title_control) {
  ::g_network_status = NETWORK_STATUS_NONE;
  local _network_ok = false;
  if (System.getSpec() == "ps4") _network_ok = true;
  if (System.getSpec() == "nx") {
    local _title_prof = ::get_current_title_prof();
    if ("nx_ranking_enable" in _title_prof && _title_prof.nx_ranking_enable) {
      _network_ok = true;
    }
  }
  if (_network_ok) {
    ::g_emu_task.pause = true;
    if (ranking_is_network_ok_with_sign_in()) {
      ::g_network_status = NETWORK_STATUS_SIGNIN;
      if (::g_ranking_manager && ::g_ranking_ctrl && _title_control) {
        local _kind = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
        if (::util_is_feveron()) {
          // フィーバロンのモードは特殊なので例外扱い
          _kind = _kind * 2;
        }
        initRanking(_title_control, true, _title_control.TYPE_MODE_ARRAY_DEFAULT[_kind], LEADERBOARD_PLAYER_FILTER_MINE, true);
      }
    } else {
      local _net = null;
      if (System.getSpec() == "ps4") _net = NetworkModule(null);
      if (System.getSpec() == "nx")  _net = ::g_CommonSession.net;

      if (System.getSpec() == "ps4")
      if (!_net.isSignedinUser()) {
        // サインアウトしている場合
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_SIGNOUT);
        ::g_network_status = NETWORK_STATUS_SIGNOUT;
        wait(0);
      }
      if (!_net.isConnected()) {
        // それ以外はネットワークエラーとして扱う
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
        ::g_network_status = NETWORK_STATUS_NETERR;
        wait(0);
      }
    }
    ::g_emu_task.pause = false;
  }
}

// ネットワークチェック ranking_ctrl.nut getRankingAttackHighscoreから呼ばれる
// 返り値なし
function checkNetwork(_title_control, _kind, _filter, _pause = true) {
  local _f = true;

  if( ::g_network_status != NETWORK_STATUS_SIGNIN) {
    _f = false;  // 強制的に初期化
  }

  ::g_network_status = NETWORK_STATUS_NONE;

  if (System.getSpec() == "ps4" || System.getSpec() == "nx") {
    if (_pause) ::g_emu_task.pause = true;
    if (ranking_is_network_ok_with_sign_in()) {
      ::g_network_status = NETWORK_STATUS_SIGNIN;
      if (::g_ranking_manager && ::g_ranking_ctrl && _title_control) {
        initRanking(_title_control, _f, _kind, _filter, true);
      }
    } else {
      local _net = null;
      if (System.getSpec() == "ps4") _net = NetworkModule(null);
      if (System.getSpec() == "nx")  _net = ::g_CommonSession.net;

      if (!_net.isConnected()) {
        // それ以外はネットワークエラーとして扱う
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
        ::g_network_status = NETWORK_STATUS_NETERR;
        wait(0);
      }
    }
    if (_pause) ::g_emu_task.pause = false;
  }
}

// ランキングの初期化
// @param int  _title_control TitleStandAloneControlのインスタンス
// @param bool _f             強制初期化
// @param int  _kind          ランキング種別
// @param int  _filter        ランキングフィルタ
// @param int  _skip          サインインチェックをスキップ
// 返り値なし
function initRanking(_title_control, _f, _kind, _filter = LEADERBOARD_PLAYER_FILTER_MINE, _skip = false) {
  local _ret = true;
  if (_skip || ranking_is_network_ok_with_sign_in()) {
    if (!_f || (_title_control && _kind != _title_control.m_ranking_mode)) {
      ::g_ranking_ctrl.initRankingAttackHighscore(_title_control.TYPE_FILTER_ARRAY_DEFAULT, _kind, _filter);
      if (_f) _title_control.m_ranking_mode = _kind;
    }
  } else {
    _ret = false;
  }

  return _ret;
}

// 未登録スコアの再登録を試みる
// 返り値なし
function tryRegistRanking(_title_control) {
    ::g_emu_task.pause = true;
    try_register_ranking(_title_control);
    ::g_emu_task.pause = false;
}

/// XXX isshiki
// サインインしているかどうか？
// @param _only_leaderboard リーダーボードかどうか
// 返り値なし
function ranking_is_network_ok_with_sign_in(_only_leaderboard = false) {
  // PS4とNXのみ対応
  if (System.getSpec() != "ps4" && System.getSpec() != "nx") return false;

  if ( System.getSpec() == "nx") {
    local succeeded = true;
    local result = RankingManagerInitResult.SUCCESS;

//常時すべきか
    if (::g_ranking_manager) {
//g_ranking_managerがすでにある場合、ネットワークチェック
      if ( SystemEtc.isConnectedNetwork() == false ) {
    // リーダーボードを作ったまま切断されていた
        ::g_ranking_manager = null;
        ::g_ranking_ctrl = null;
      }
    }

    if (!::g_ranking_manager) {
      ::g_ranking_manager = RankingManager();
      if (::g_ranking_manager) {
        result = ::g_ranking_manager.initialize();
      } else {
        succeeded = false;
      }
    }
    if (result == RankingManagerInitResult.NOT_SIGN_IN) {
      ::g_ranking_manager = null;
      ::g_ranking_ctrl = null;
      succeeded = false;
    }
    if (::g_ranking_manager && !::g_ranking_ctrl) {
      ::g_ranking_ctrl = RankingCtrl(::g_ranking_manager);
      if (!::g_ranking_ctrl) {
        ::g_ranking_manager = null;
        succeeded = false;
      }
    }
    local result = -1;
    if (::g_ranking_manager) result = ::g_ranking_manager.checkNetworkInitialized();
    switch (result) {
    case RankingManagerInitResult.SUCCESS:
      break;

    case RankingManagerInitResult.NOT_SIGN_IN:
    case RankingManagerInitResult.PARENTAL_CHECK_FAILED:
    default:
      succeeded = false;
      break;
    }

    return succeeded;
  }

  if (!::g_NetworkIsEnable) return false;

/// XXX isshiki
//printCallStack();

  local succeeded = true;

  if (::util_is_trial_version() && !_only_leaderboard)
    return succeeded; // お試し版のトライアルではサインインは試みない

    local _net = null;
    if (System.getSpec() == "ps4") _net = NetworkModule(null);
    if (System.getSpec() == "nx")  _net = ::g_CommonSession.net;

  if (_net) {
  	local ContentRestriction = {
  		defaultAgeRestriction = 0,  // デフォルト年齢制限(歳) 0:全年齢対象
  		ageRestriction = [          // (SceNpAgeRestriction)
  			{ // 日本
  				countryCode = "jp",     // 国・地域コード(ISO 3166-1 : 2byte)
  				age         = 0,        // 年齢制限(歳) 0:全年齢対象
  			},
  		],
  	};

    local title_prof = ::get_current_title_prof();
    if ( "use_title_region_script" in title_prof && title_prof.use_title_region_script) {
      ::util_load_script( conv_path(SCRIPT_TITLE_REGION_PATH) ); // リージョン個別処理
//リージョン個別のContentRestrictionを設定します
      _net.setContentRestriction(::GetContentRestrictionRegion());
    } else {
      _net.setContentRestriction(ContentRestriction);
    }
//setContentRestrictionのときにupdateInfoされている

//    local _result = 0;  // XXX isshiki 古い返り値
    local _wait = 5 * 60;
    local _dialog = false;
    if (_net.startCheckAvailability() > 0) {
      while (true) {
        if (_wait == 0) {
          ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
          _dialog = true;
        } else {
          _wait--;
        }
        local _ret = _net.waitCheckAvailability();
        if (!_ret) {
//          _result = _net.getResult(); // XXX isshiki 古い返り値
          break;
        } else
        if (_ret < 0) {
          if (_dialog) ::g_menu_nowloading.close();
          _dialog = false;
          succeeded = false;
//          _result = _net.getResult(); // XXX isshiki 古い返り値
          break;
        }
        wait(0);
      }
      if (_dialog) ::g_menu_nowloading.close();
    } else {
      succeeded = false;
    }

    // ネットワーク利用可能状況の設定
    if (succeeded == true) {
      if (System.getSpec() == "ps4") {
        // 以下はPS4のみ
        // 現在のプライマリユーザーのアカウントIDを保持
        ::g_AccountId_H <- _net.getAccountId(true);
        ::g_AccountId_L <- _net.getAccountId(false);
        ::g_Availability = NETWORK_AVAILABILITY_OK;
        for (local i = 0; i < 4/*SCE_USER_SERVICE_MAX_LOGIN_USERS*/; i++) {
          local stat = NETWORK_AVAILABILITY_OK;
          local ret = _net.getResult(i);
          if (ret < 0) {
            stat = NETWORK_AVAILABILITY_ERROR;
            if (ret == 0x8055000B/*SCE_NP_ERROR_AGE_RESTRICTION*/) stat = NETWORK_AVAILABILITY_RESTRICTION;
            if (ret == 0x80550006/*SCE_NP_ERROR_SIGNED_OUT     */) stat = NETWORK_AVAILABILITY_SIGNOUT;
          }
          if (::g_Availability < stat) ::g_Availability = stat;
        }
      } else {
        ::g_Availability = NETWORK_AVAILABILITY_OK;   // PS4以外は無条件でネットワーク利用可能としておく
      }
      printf(">>>>>>> ranking_is_network_ok_with_sign_in\n");
      printf("          Account ID 0x%08x%08x\n", ::g_AccountId_H, ::g_AccountId_L);
      printf("        Availability %d\n", ::g_Availability);
    } else {
      succeeded = false;
    }
  }

  printf(">>>>>>> connected network %s / %s / %s / %s\n", _net.isConnected(), _net.isSignedinUser(), _net.getUgcRestricted(), _net.getRestricted());

  if (!_net.isConnected() || !_net.isSignedinUser() || _net.getRestricted()) {
    succeeded = false;
  }

  local result = RankingManagerInitResult.SUCCESS;
  if (!::g_ranking_manager) {
    ::g_ranking_manager = RankingManager();
    if (::g_ranking_manager) {
      result = ::g_ranking_manager.initialize();
    } else {
      succeeded = false;
    }
  }
  if (result == RankingManagerInitResult.NOT_SIGN_IN) {
    ::g_ranking_manager = null;
    ::g_ranking_ctrl = null;
    succeeded = false;
  }

  if (::g_ranking_manager && !::g_ranking_ctrl) {
    ::g_ranking_ctrl = RankingCtrl(::g_ranking_manager);
    if (!::g_ranking_ctrl) {
      ::g_ranking_manager = null;
      succeeded = false;
    }
  }

  if ( 1
       // && !::isDebugBuild() // コメントを外すとデバッグビルド時サインインを試みない
       ) {
    local result = -1;
    if (::g_ranking_manager) result = ::g_ranking_manager.checkNetworkInitialized();
    switch (result) {
    case RankingManagerInitResult.SUCCESS:
      break;

    case RankingManagerInitResult.NOT_SIGN_IN:
    case RankingManagerInitResult.PARENTAL_CHECK_FAILED:
    default:
      succeeded = false;
      break;
    }
  }

  return succeeded;
}

function func_controler_assign(_input_list)
{
  local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
//printf("func_controler_assign %d %d\n",paramLists_IDs[0],paramLists_IDs[1]);
  if (paramLists_IDs[0] == -1) {
    _input_list[0] = null;
  } else {
    if (System.getSpec() == "nx")
      _input_list[0] = ::g_inputHub.inputAt(paramLists_IDs[0] + 1);
    else
      _input_list[0] = ::g_inputHub.inputAt(paramLists_IDs[0]);
  }
  if (paramLists_IDs[1] == -1) {
     _input_list[1] = null;
  } else {
    if (System.getSpec() == "nx")
      _input_list[1] = ::g_inputHub.inputAt(paramLists_IDs[1] + 1);
    else
      _input_list[1] = ::g_inputHub.inputAt(paramLists_IDs[1]);
  }
}

// ----

class GadgetCell {

  m_is_put = null;
  m_parts  = null;

  function constructor() {
    m_is_put = false;
    m_parts = -1;
  }

  function is_put() {
    return m_is_put;
  }

  function put(_parts) {
    m_is_put = true;
    m_parts = _parts;
  }

  function remove() {
    m_is_put = false;
    m_parts = -1;
  }

};

class GadgetParts {

  m_pos_id = null;
  m_type   = null;

  function constructor() {
    m_pos_id = -1;
    m_type = -1;
  }

};

class TitleGadgetBase {

  m_motionPath      = null;
  m_motionRsc       = null;
  m_motionExtPath   = null;
  m_motionExtRsc    = null;
  m_layerFolder     = null;
  m_layer           = null;
  m_layer_ext       = null;
  m_layer_logo      = null;
  m_layer_opening   = null;
  m_layer_ending    = null;
  m_layer_demo      = null;
  m_motion          = null;
  m_title_prof      = null;
  m_config          = null;
  m_gadget_cell     = null;
  m_gadget_data     = null;
  m_gadget_instance = null;
  m_gadget_edit     = null;
  m_preset          = null;
  m_is_gadget       = null;
  m_screenW         = null;
  m_screenH         = null;
  m_scaleW          = null;
  m_scaleH          = null;
  m_gadgetW         = null;
  m_gadgetH         = null;
  m_emu_task        = null;
  m_title_ctrl      = null;
  m_frame           = null;
  m_rotate_mode     = null;
  m_size_auto       = null;

  // -- override用

  // ガジェットメインループ前に実行される処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function init(_emu_task, _preset) {};

  // ガジェットメインループ後に実行される処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function exit(_emu_task) {};

  // ガジェットを生成する
  function buildGadget(_preset) {};

  // ガジェットを位置調整する
  function refreshGadget() {};

  // ガジェットパーツをパネルに追加
  function add_parts(_emu_task, _id, _pos, _upd = -1, _layer = null) {};

  // 指定位置のガジェットパーツをパネルから削除};
  function del_parts(_n) {};

  // 指定ガジェットパーツを移動
  function mov_parts(_n, _pos, _frame = 0, _max = 0) {};

  // 指定ガジェットパーツ位置を確認
  function chk_parts_pos(_n, _pos) {};

  // ガジェット配置情報を設定
  function put_cell(_n, _pos) {};

  // ガジェット配置情報を消去
  function remove_cell(_n, _pos) {};

  // ガジェットモーションのポーズ
  function pauseGadget(_f = true) {};

  // 設定情報に基づいてガジェットをOnOffする
  function onoffGadget() {};

  // すべてのガジェットをOnにする
  function allOnGadget() {};

  // すべてのガジェットをOffにする
  function allOffGadget() {};

  // すべてのガジェットの透明度を設定する
  function allSetOpacity(_opa) {};

  // 指定のガジェットの透明度を設定する
  function numSetOpacity(_n, _opa) {};

  // 指定のガジェットの透明度を設定する
  function numSetColorWeight(_n, _color) {};

  // 指定のガジェットのプライオリティを設定する
  function numSetPriority(_n, _pri) {};

  // ランクラインをOnOffする
  function onoffRankLine(_f = true) {};

  // コントローラ情報を更新する
  function updateControllerInfo(_gadget, _f = false) {};

  // コントローラ設定後に呼ばれる処理
  function after_setting_controller() {};

  // 指定されたガジェットを光らせる
  function flushGadget(_n) {};

  // 指定されたガジェットを明滅を消す
  function flushGadgetOff() {};

  // 社名ロゴが表示中か？
  function corpIsLogoGadget() { return false };

  // 社名ロゴガジェットをOnOffする
  function corpLogoGadgetOnOff(_f = true) {};

  // プレイデモガジェットをOnOffする
  function playDemoGadgetOnOff(_f = true) {};

  // オープニングガジェットをOnOffする
  function openingGadgetOnOff(_f = true) {};

  // エンディングガジェットをOnOffする
  function endingGadgetOnOff(_f = true) {};

  // リセット発行時に実行される処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function on_reset(_emu_task) {};

  // ロードしたステートを適用直後にcallbackで呼ばれる処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function after_apply_state(_emu_task) {};

  // タイトルごとに毎フレーム実行する処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param SystemData     _systemdata  システムデータ
  // @param bool           _f           強制更新
  // 返り値なし
  function poll( _emu_task, _systemdata, _f = false) {};

  // ムービー再生をリセット
  function reset_movie() {};

  // ムービーガジェットのOnOff
  function movieGadgetOnOff(_f = true) {};

  // ムービー再生のポーズ
  function moviePause(_f = true) {};

  // ムービー再生
  function exec_movie() {};

  // --

  function sys_initialize(_emu_task, _systemdata) {
    m_title_prof = ::get_current_title_prof();

    // 表示関連の取得＆初期化
    local bounds = System.getScreenBounds();
    m_screenW = bounds.width;
    m_screenH = bounds.height;
    m_scaleW = m_screenW.tofloat() / SCREEN_XSIZE;
    m_scaleH = m_screenH.tofloat() / SCREEN_YSIZE;
    //printf("\t>>> %f, %f, (%d, %d) - (%d, %d) / rot mode(%d)\n", m_scaleW, m_scaleH, m_screenW, m_screenH, SCREEN_XSIZE, SCREEN_YSIZE, m_rotate_mode);

    if (System.getSpec() != "nx" || m_config == null)
    // ガジェットプリセットのセット
    if ("gadget_config" in m_title_prof) {
      m_config = ::util_load_config(conv_path(m_title_prof["gadget_config"]));
      local _preset = _systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset();
      if (_preset < 0 || m_config.param.layout.len() <= _preset) _preset = GADGET_PRESET_01;
      m_preset = _preset;
    }

    // モーション関連の初期化
    if ("gadget_motion" in m_title_prof) {
      // 拡張ガジェットモーションがあればそれも読む
      /// XXX isshiki 一時的にWINは切っておく
      if ("gadget_ext_motion" in m_title_prof) {
        m_motionPath = [];
        m_motionPath.append(conv_path(m_title_prof["gadget_motion"]));
        local _path = m_title_prof["gadget_ext_motion"];
        if (typeof _path == "array") {
          foreach (_p in _path) {
            m_motionPath.append(conv_path(_p));
          }
        } else {
          m_motionPath.append(conv_path(_path));
        }
      } else {
        m_motionPath = conv_path(m_title_prof["gadget_motion"]);
      }
      if ("gadget_motion_cache" in m_title_prof && m_title_prof.gadget_motion_cache) {
        if (m_motionPath != null) {
          // ガジェットモーションのキャッシュ化
          if (typeof m_motionPath == "array") {
            foreach (path in m_motionPath) {
              ::util_load_psb_get_by_instance(path);
            }
          } else {
            ::util_load_psb_get_by_instance(m_motionPath);
          }
        }
      } else {
        if (m_motionRsc != null) m_motionRsc = null;
        m_motionRsc = Resource();
        if (m_motionPath != null) {
          m_motionRsc.load(m_motionPath);
          while (m_motionRsc.loading)
            wait(0);
        }
      }
    }

    if ("gadget_layer_create_once" in m_title_prof && m_title_prof.gadget_layer_create_once) {
    } else {
      m_layer_ext     = null;
      m_layer_logo    = null;
      m_layer_opening = null;
      m_layer_ending  = null;
      m_layer_demo    = null;
      m_layer = null;
      m_layerFolder   = null;
    }

    if (m_layerFolder == null) {
      if (System.getSpec() == "nx") {
/*
        ::g_menu_bg.close();
        ::g_menu_bg.pre_release();
        ::g_menu_bg = null;
*/

        util_create_virtual_screen();
        m_layerFolder =  ScaledLayerFolder(s_ScreenBG);

/*
        ::g_menu_bg = MenuBG(m_layerFolder); // メニューBGを生成（グローバル）
        ::g_menu_bg.open(true);
*/
      } else {
        m_layerFolder = LayerFolder();
        m_layerFolder.priority = -1;
      }

      m_layer = Layer(m_layerFolder);
      m_layer.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer.smoothing = false;
      m_layer_ext = Layer(m_layerFolder);
      m_layer_ext.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer_ext.smoothing = false;
      m_layer_logo = Layer(m_layerFolder);
      m_layer_logo.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer_logo.smoothing = false;
      m_layer_opening = Layer(m_layerFolder);
      m_layer_opening.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer_opening.smoothing = false;
      m_layer_ending = Layer(m_layerFolder);
      m_layer_ending.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer_ending.smoothing = false;
      m_layer_demo = Layer(m_layerFolder);
      m_layer_demo.setOffset(m_screenW / 2, m_screenH / 2);
      m_layer_demo.smoothing = false;
    }

    // ガジェットの初期化
    m_gadget_cell = [];
    for (local i = 0 ; i < GADGET_PANEL_HEIGHT; i++) {
      m_gadget_cell.append([]);
      for (local j = 0 ; j < GADGET_PANEL_WIDTH; j++) {
        m_gadget_cell[i].append(GadgetCell());
      }
    }

    m_gadget_edit = false;  // ガジェットエディットモードフラグ

    m_gadgetW = GADGET_PARTS_WIDTH.tofloat() * m_scaleW;
    m_gadgetH = GADGET_PARTS_HEIGHT.tofloat() * m_scaleH;

    m_is_gadget = true;

    this.init(_emu_task, m_preset);
  }

  function sys_finalize(_emu_task) {
    this.exit(_emu_task);
  }

  function sys_mainloop(_emu_task, _systemdata) {
    if (!_emu_task.pause) this.poll(_emu_task, _systemdata);
/// XXX isshiki 今回は見送りなのでコメントアウト
///    if ("gadget_edit" in m_title_prof && m_title_prof["gadget_edit"]) gadget_edit_test(_emu_task);   // XXX isshiki ガジェットエディットテスト
  }

  function sys_reset(_emu_task) {
    this.on_reset(_emu_task);
  }

  // "_pos" は左上のブロックの番号。画面左上が 0 で、現状では右上が 13 、右下が 111 となる。
  // 横縦共に 2 以上のサイズのガジェットでも、表示の基準は左上のブロックを指定する（中心ではない）。
  function get_pos(_n, _w, _h) {
		local x, y;

    if (m_rotate_mode == RotateMode.ROT_L) {
      x = m_gadgetW * (_n % GADGET_PANEL_WIDTH) + (_h * m_gadgetW / 2) + (GADGET_OFFSET_X * m_scaleW);
      y = m_gadgetH * (_n / GADGET_PANEL_WIDTH) - (_w * m_gadgetH / 2) + (GADGET_OFFSET_Y * m_scaleH) + m_gadgetH;
    } else
    if (m_rotate_mode == RotateMode.ROT_R) {
      x = m_gadgetW * (_n % GADGET_PANEL_WIDTH) + (_h * m_gadgetW / 2) + (GADGET_OFFSET_X * m_scaleW);
      y = m_gadgetH * (_n / GADGET_PANEL_WIDTH) + (_w * m_gadgetH / 2) + (GADGET_OFFSET_Y * m_scaleH) - m_gadgetH;
    } else {
      x = m_gadgetW * (_n % GADGET_PANEL_WIDTH) + (_w * m_gadgetW / 2) + (GADGET_OFFSET_X * m_scaleW);
      y = m_gadgetH * (_n / GADGET_PANEL_WIDTH) + (_h * m_gadgetH / 2) + (GADGET_OFFSET_Y * m_scaleH);

//フィット時だけ位置調整
      local _title_prof = ::get_current_title_prof();
      if ("gadget_auto_move" in _title_prof && _title_prof.gadget_auto_move) {
        if (_w < 14 && m_size_auto == SizeAuto.FIT) {
          if (_n % GADGET_PANEL_WIDTH < GADGET_PANEL_WIDTH / 2)
            x -= GADGET_AUTO_MOVE_X * m_scaleW;
          else
            x += GADGET_AUTO_MOVE_X * m_scaleW;
        }
      }
    }

    return { px = x, py = y };
  }

  // ガジェット設定から該当アイテムを取得
  function get_item(_id) {
		local param, layout;

    param  = m_config.param;
    layout = param.layout[m_preset];
    local _len = layout.len();
    if (_len < _id) return null;
    if (!layout || !layout[_id]) return null;

    return param[layout[_id]];
  }

  // ガジェット設定から該当レイアウト名を取得
  function get_layout_name(_id) {
		local param, layout;

    param  = m_config.param;
    layout = param.layout[m_preset];
    local _len = layout.len();
    if (_len < _id) return null;
    if (!layout || !layout[_id]) return null;

    return layout[_id];
  }

  // 現在のセルの内容を表示（デバッグ用）
  function _debug_disp_cell() {
    if (::isDebugBuild()) {
      for (local _y = 0; _y < GADGET_PANEL_HEIGHT; _y++) {
        for (local _x = 0; _x < GADGET_PANEL_WIDTH; _x++) {
          printf("%s", m_gadget_cell[_y][_x].is_put() ? "＃" : "＿");
        }
        printf("\n");
      }
      printf("\n");
    }
  }

  m_repeat_setter = null;

  m_edit_old = null;
  m_edit_num = null;
  m_edit_chg = null;
  m_edit_sel = null;
  m_edit_mov = null;

  m_edit_frame = 0;

  m_edit_posX = null;
  m_edit_posY = null;
  m_edit_orgX = null;
  m_edit_orgY = null;
  m_edit_oldX = null;
  m_edit_oldY = null;

  m_edit_color_nonsel  = 0x20;
  m_edit_color_select  = 0xa0;
  m_edit_color_correct = 0xff;

  m_edit_weight_normal = (0x808080 << 8) | 0xFF;
  m_edit_weight_error  = (0x800000 << 8) | 0xFF;

  // XXX isshiki ガジェットエディットテスト
  function gadget_edit_test(_emu_task) {
    if (!m_gadget_edit) {
      // エディットモードに入るか？
      if (!_emu_task.pause && ::g_input.key(KEY.L3) && ::g_input.keyPressed(KEY.R3)) {
        m_repeat_setter = ::g_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN | KEY.LEFT | KEY.RIGHT), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
        m_gadget_edit = true;
        _emu_task.pause = true;
        this.allSetOpacity(m_edit_color_nonsel);
        m_edit_old = 1;
        m_edit_num = 1;
        m_edit_sel = true;
        m_edit_chg = true;
        m_edit_mov = false;
      }
    } else {
      // エディット中
      if (m_edit_sel) {
        gadget_edit_select(_emu_task);
      } else
      if (m_edit_mov) {
        gadget_edit_move(_emu_task);
      }
    }
  }

  // ガジェット選択中
  function gadget_edit_select(_emu_task) {
    local _select_gadget = function(_key, _add) {
      if (!m_edit_chg && ::g_input.keyPressed(_key)) {
        ::g_menu_sound.on_move_cursor();
        m_edit_chg = true;
        m_edit_num += _add;
      }
    }

    if (m_edit_chg) {
      this.numSetOpacity(m_edit_old, m_edit_color_nonsel);
      this.numSetOpacity(m_edit_num, m_edit_color_select);
      m_edit_chg = false;
    }

    m_edit_old = m_edit_num;
    _select_gadget(KEY.DOWN|KEY.RIGHT, 1);
    _select_gadget(KEY.UP|KEY.LEFT, -1);

    if (m_gadget_data.len() <= m_edit_num) m_edit_num = 1;
    if (m_edit_num <= 0) m_edit_num = m_gadget_data.len() - 1;

    // 移動へ
    if (::g_input.keyPressed(KEY.A)) {
      local _item = get_item(m_edit_num);
      if (_item) {
        local _gadget = m_gadget_data[m_edit_num];
        if (_gadget) {
          ::g_menu_sound.on_decide();
          this.numSetPriority(m_edit_num, 1);
          this.numSetOpacity(m_edit_num, m_edit_color_correct);
          this.remove_cell(m_edit_num, _gadget.pos);
          m_edit_sel = false;
          m_edit_mov = true;
          m_edit_orgX = _gadget.pos % GADGET_PANEL_WIDTH;
          m_edit_orgY = _gadget.pos / GADGET_PANEL_WIDTH;
          m_edit_posX = m_edit_orgX;
          m_edit_posY = m_edit_orgY;
        } else {
          ::g_menu_sound.on_ng();
        }
      }
    }

    // 削除
    if (::g_input.keyPressed(KEY.X)) {
      del_parts(m_edit_num);
    }

    // 抜ける
    if (::g_input.keyPressed(KEY.B)) {
      ::g_menu_sound.on_back();
      m_repeat_setter = null;
      m_gadget_edit = false;
      _emu_task.pause = false;
      this.allSetOpacity(255);
    }
  }

  // ガジェット移動中
  function gadget_edit_move(_emu_move) {
    local _to_select = function(_color) {
      this.numSetPriority(m_edit_num, 0);
      this.numSetOpacity(m_edit_num, _color);
      m_edit_sel = true;
      m_edit_chg = true;
      m_edit_mov = false;
    }

    local _move_gadget = function(_key, _vx, _vy) {
      if (::g_input.keyPressed(_key)) {
        local _x, _y;
        _x = m_edit_posX + _vx;
        _y = m_edit_posY + _vy;
        local _move = this.chk_parts_pos(m_edit_num, (_y * GADGET_PANEL_WIDTH) + _x);
        if (_move) {
          if (_move == 2) this.numSetColorWeight(m_edit_num, m_edit_weight_error);
          else            this.numSetColorWeight(m_edit_num, m_edit_weight_normal)
          ::g_menu_sound.on_move_cursor();
          m_edit_posX += _vx;
          m_edit_posY += _vy;
        } else {
          ::g_menu_sound.on_ng();
        }
      }
    }

    local _conv_pos = function(_x, _y) {
      return (_y * GADGET_PANEL_WIDTH) + _x;
    }

    local _mov_frame = 12;

    m_edit_oldX = m_edit_posX;
    m_edit_oldY = m_edit_posY;
    _move_gadget(KEY.UP,     0, -1);
    _move_gadget(KEY.DOWN,   0,  1);
    _move_gadget(KEY.LEFT,  -1,  0);
    _move_gadget(KEY.RIGHT,  1,  0);
    if (m_edit_posX != m_edit_oldX || m_edit_posY != m_edit_oldY) {
      m_edit_frame = _mov_frame + 1;
      this.mov_parts(m_edit_num, _conv_pos(m_edit_oldX, m_edit_oldY));
    }

    if (m_edit_frame) {
      m_edit_frame--;
      this.mov_parts(m_edit_num, _conv_pos(m_edit_posX, m_edit_posY), m_edit_frame, _mov_frame);
    }

    // 決定～選択に戻る
    if (::g_input.keyPressed(KEY.A)) {
      local _put = this.chk_parts_pos(m_edit_num, (m_edit_posY * GADGET_PANEL_WIDTH) + m_edit_posX);
      if (_put == 1) {
        ::g_menu_sound.on_decide();
        this.mov_parts(m_edit_num, _conv_pos(m_edit_posX, m_edit_posY));
        this.put_cell(m_edit_num, _conv_pos(m_edit_posX, m_edit_posY));
        if (false) this._debug_disp_cell();
        _to_select(m_edit_color_select);
      } else {
        ::g_menu_sound.on_ng();
      }
    }

    // キャンセル～選択に戻る
    if (::g_input.keyPressed(KEY.B)) {
      ::g_menu_sound.on_back();
      local _pos = _conv_pos(m_edit_orgX, m_edit_orgY);
      this.mov_parts(m_edit_num, _pos);
      this.put_cell(m_edit_num, _pos);
      this.numSetColorWeight(m_edit_num, m_edit_weight_normal);
      if (false) this._debug_disp_cell();
      _to_select(m_edit_color_select);
    }
  }

};

// -- 

class NetworkReplayControlBase {
  
  m_session = null;

  constructor(_session) {
    m_session = _session;
  } 

  // 初期化
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // @return なし
  function init_status(_emu_task, _systemdata) {
  }

  // 終了
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // @return なし
  function exit_status(_emu_task, _systemdata) {
    m_session.done();
  }

  // 状態をstructに保存
  // @return なし
  function save_status(_statedata_extend_struct) {
  }

  // 状態をstructから復帰
  // @return なし
  function load_status(_statedata_extend_struct) {
  }

  // 毎フレーム呼ぶ状態チェック
  // @param EmuTaskWrapper _emu_task
  // @return bool モード終了
  function update_status(_emu_task) {
    return m_session.poll_game_play(true);
  }
};

