//----------------------------------------------------------------------
// play_standalone / pause_main のサブ処理
// 
// ・リプレイ再生/記録のダイアログ処理
// ・ゲーム終了のダイアログ処理
//----------------------------------------------------------------------

const CONFIG_PLAY_STANDALONE_SUB_PATH = "system/config/play_standalone_sub.psb";

// リプレイ再生完了ダイアログ処理
function play_replay_complete_dialog(_disable_state_save, _replay_mode)
{
  local game_exit = false;

  local param = ::util_load_config( conv_path( CONFIG_PLAY_STANDALONE_SUB_PATH ) ).param_confirm_replay_play_complete;

  if ( _disable_state_save || (_replay_mode != BackupGameMode.NORMAL) ) {
    param["StateSave"].state <- MenuItemStatus.GRAYOUT;
  }

  if ( !SystemEtc.hasReplayChildMenu() )
    param["ReturnToMenu"]["noticeKey"] = param["ReturnToMenu"]["noticeKey_NoReplayChildMenu"]; // リプレイ子階層がない場合は「メインメニューに戻る」

  local loop_exit = false;
  local itemKey = getItemKey("play_replay_complete_dialog");
  local resKey = itemKey;

  do {
    resKey = select_dialog(resKey, param, "ReturnToMenu", true, false);
    if ( ::g_CommonSession.wait_check() )
      resKey = null;

    printf("resKey = %s\n", resKey);
    switch (resKey) {
    case "ReturnToReplay":
      loop_exit = true;
      break;
  
    case "OnceAgain":
      reset_play_replay();        // リプレイ再生 リセット
      loop_exit = true;
      break;

    case "StateSave":
      create_savedata_capture();  // セーブデータicon用 emu画面キャプチャ
      save_state_data();
      release_savedata_capture(); // セーブデータicon用 emu画面キャプチャ
      // (stateセーブが完了してもループを抜けない)
      break;

    case "PlayReplay_Another":
      local res = ::load_replay_data(true);
      if (res) {
        game_exit = GAME_EXIT_RESULT_REPLAY_NEXT; // XXX
        loop_exit = true;
      }
      break;

    case "ReturnToMenu":
    default:
      game_exit = true;
      loop_exit = true;
      break;
    }
  } while (!loop_exit);

  if ( resKey != null ) 
    itemKey = resKey;
  setItemKey("play_replay_complete_dialog", itemKey);

  return game_exit;
}


// リプレイ記録終了ダイアログ処理
function record_replay_complete_dialog()
{
  local game_exit = false;

  local param = ::util_load_config( conv_path( CONFIG_PLAY_STANDALONE_SUB_PATH ) ).param_confirm_replay_record_complete;
  local loop_exit = false;
  local itemKey = getItemKey("record_replay_complete_dialog");
  local resKey = itemKey;

  do {
    resKey = select_dialog(resKey, param, null, true, false);
    if ( ::g_CommonSession.wait_check() )
      resKey = null;

    switch (resKey) {
    case "ContinueGame":
      // この地点からリプレイ録画を開始する
      if (::g_emu_task.replayMode == "record") {
        start_replay_record();
      }
      loop_exit = true;
      break;

    case "TerminateGame":
    default:
      game_exit = true;
      loop_exit = true;
      break;
    }
  } while (!loop_exit);

  if ( resKey != null )
    itemKey = resKey;
  setItemKey("record_replay_complete_dialog", itemKey);

  return game_exit;
}


// リプレイ保存完了ダイアログ処理
function save_replay_complete_dialog()
{
  local game_exit = false;

  local param = ::util_load_config( conv_path( CONFIG_PLAY_STANDALONE_SUB_PATH ) ).param_confirm_replay_save_complete;

  local loop_exit = false;
  local itemKey = getItemKey("save_replay_complete_dialog");
  local resKey = itemKey;

  do {
    resKey = select_dialog(resKey, param, null, true, false);
    if ( ::g_CommonSession.wait_check() )
      resKey = null;

    switch (resKey) {
    case "ContinueGame":
      // この地点からリプレイ録画を開始する
      if (::g_emu_task.replayMode == "record") {
        start_replay_record();
      }
      loop_exit = true;
      break;

    case "TerminateGame":
    default:
      game_exit = true;
      loop_exit = true;
      break;
    }
  } while (!loop_exit);

  if ( resKey != null ) 
    itemKey = resKey;
  setItemKey("save_replay_complete_dialog", itemKey);

  return game_exit;
}


// ゲーム終了確認 (お節介モード)
// お節介モードは基本的にNormalModeのpaueメニュー[Return To Main Menu]からしか
// 呼ばれないハズ
function _confirm_terminate__nosey(_b_pause_menu, _disable_state_save)
{
  local game_exit = false;

  local param = ::util_load_config( conv_path( CONFIG_PLAY_STANDALONE_SUB_PATH ) ).param_confirm_game_exit_nosey;

  if (::g_emu_task.replayMode != "record") {
    param["ReplaySave"].state <- MenuItemStatus.GRAYOUT;
  }
  if (_disable_state_save) {
    param["StateSave"].state <- MenuItemStatus.GRAYOUT;
  }

  // セーブデータicon用 emu画面キャプチャ
  if (! _b_pause_menu) 
    create_savedata_capture();

  local loop_exit = false;
  local itemKey = getItemKey("_confirm_terminate__nosey");
  local resKey = itemKey;

  do {
    local res;
    resKey = select_dialog(resKey, param, "No", true, true);
    if ( ::g_CommonSession.wait_check() )
      resKey = "Yes";

    switch (resKey) {
    case "Yes":
      game_exit = true;
      loop_exit = true;
      break;

    case "No":
      loop_exit = true;
      break;

    case "StateSave":
      res = save_state_data();
      if (res) {
        game_exit = true;
        loop_exit = true;
      }
      break;

    case "ReplaySave":
      res = save_replay_data();
      if (res) {
        game_exit = true;
        loop_exit = true;
      }
      break;

    default:
      // おそらくキャンセル
      loop_exit = true;
      break;
    }
  } while (!loop_exit);

  // セーブデータicon用 emu画面キャプチャ
  if (! _b_pause_menu) 
    release_savedata_capture();

  if ( resKey != null ) 
    itemKey = resKey;
  setItemKey("_confirm_terminate__nosey", itemKey);

  return game_exit;
}


// ゲーム終了確認
// (pause_mainからも呼ばれる。元々はpause_main内のReturnTo処理)
function confirm_terminate__play_standalone(_session, _play_replay, _b_pause_menu = false, _disable_state_save = false, _nosey = false)
{
  local noticeKey = "NoticeMsg__GAME_EXIT";

  if (System.getSpec() == "nx") {
    if (_play_replay) 
      noticeKey = SystemEtc.hasReplayChildMenu() ? "NoticeMsg__GAME_EXIT_PLAY_REPLAY" : "NoticeMsg__GAME_EXIT_PLAY_REPLAY_RETURN_TO_MAIN_MENU";
  } else
  switch (_session.GetMode()) {
  case SessionOperateTypes.CUSTOM_SEARCH:
    noticeKey = "NoticeMsg__GAME_EXIT_CUSTOM_SEARCH";
    break;

  case SessionOperateTypes.CREATE_SESSION:
    noticeKey = "NoticeMsg__GAME_EXIT_CREATE_SESSION";
    break;

  case SessionOperateTypes.WAIT_IV_RESULT:
    noticeKey = "NoticeMsg__GAME_EXIT_CREATE_IV_SESSION";
    break;

  default:
    if (_play_replay) 
      noticeKey = SystemEtc.hasReplayChildMenu() ? "NoticeMsg__GAME_EXIT_PLAY_REPLAY" : "NoticeMsg__GAME_EXIT_PLAY_REPLAY_RETURN_TO_MAIN_MENU";
    break;
  }

  local game_exit   = false;
  local w_game_exit = false;

  if ( _nosey && _b_pause_menu && noticeKey == "NoticeMsg__GAME_EXIT" && ! ::get_backup_is_disabled() ) {
    // お節介モード
    setItemKey("_confirm_terminate__nosey", "No"); //開始前にメニューカーソル位置を初期化
    w_game_exit = _confirm_terminate__nosey(_b_pause_menu, _disable_state_save);
    if (w_game_exit) 
      reset_emulator();
  }
  else {

    if (noticeKey == "NoticeMsg__GAME_EXIT_PLAY_REPLAY_RETURN_TO_MAIN_MENU") {

    // シンプル(従来)モード
      if (motion_dialog_confirm(DIALOG_NORMAL_REPLAY_END)) {
        w_game_exit = true;
        if ( ::session_isInSessionWaitingGame(_session) ) { // セッション待ちゲー時
          _session.cancel(); // セッション処理のキャンセル
        }
      //loop_exit = true;
        reset_emulator();
      }

    } else 
    {
    // シンプル(従来)モード
      if (confirm_dialog(noticeKey)) {
        w_game_exit = true;
        if ( ::session_isInSessionWaitingGame(_session) ) { // セッション待ちゲー時
          _session.cancel(); // セッション処理のキャンセル
        }
      //loop_exit = true;
        reset_emulator();
      }
    }
  }

  if (System.getSpec() == "nx")
    game_exit = false;
  else
    game_exit = _session.wait_check();

  if (w_game_exit) 
    game_exit = w_game_exit;

  return game_exit;
}


// 起動時ステートロード確認 (お節介モード)
function play_standalone_load_check_when_start(_title_control)
{
  local state_loaded = false;
  if ( !::get_backup_is_disabled() && ::g_systemdata.get_data_setting_etc__nosey_normal_mode()) {
    ::g_emu_task.pause = true;
    ::g_emu_task.visible = false;

    ::g_menu_nowloading.setCoord(0,0);
    ::g_menu_nowloading.open(NowLoadingTypes.NOW_LOADING, null);

    do {
      local backupStatedata = BackupStatedata(null, false);	// エラー表示なし
      if ( backupStatedata.check_exist_state_data() ) { // 既存のstatedataがあるか？
        backupStatedata.set_error_msg(true);	// エラー表示あり
        // ロードするか確認
        local yes = confirm_dialog("NoticeMsg__NOSEY_NORMAL_MODE_CONFIRME");
        if (yes) {
          // リスト選択ロード
          if (backupStatedata.load_state_data()) {
            state_loaded = true; // (statedataを読んだのでリセットは省略)
          }
          // (ロード失敗orキャンセル時は確認ダイアログに戻る)
        }
        else
          break;
      }
      else 
        break; // 既存のstatedataがなければ抜ける

    } while ( !state_loaded );

    if (!state_loaded) {
      ::request_reset_emulator(); // リセット要求
    }
    ::g_menu_nowloading.close();
  }
  return state_loaded;
}

