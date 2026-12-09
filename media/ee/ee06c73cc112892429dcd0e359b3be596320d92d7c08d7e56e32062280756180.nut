//----------------------------------------------------------------------
// MATCH PLAY 実行
//----------------------------------------------------------------------

function play_match(_session, _mode, _emu_task)
{
  ::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
  ::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");

  local play = PlayMatch(_session, _mode, _emu_task);
  return play.mainloop();
}

// --

class PlayMatch {

  m_session     = null;
  m_mode        = null;
  m_emu_task    = null;

  constructor(_session, _mode, _emu_task) {
    m_session = _session;
    m_mode = _mode;
    m_emu_task = _emu_task;
  }

  function _init_emu() {
    local game_exit = false;
    // エミュレータ作動
    if ( !m_emu_task.initialized ) {
      ::g_menu_nowloading.setCoord(0,0);
      ::g_menu_nowloading.open(NowLoadingTypes.NOW_LOADING, null);
      while ( !m_emu_task.initialized ) {
        game_exit = m_session.wait_check();
        if (game_exit)
          break;

        wait(0);
      }
      ::g_menu_nowloading.close();
    }

    if (game_exit)
      return game_exit;

    // サウンドプレイヤー対策
    ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
    ::re_init_emulator();         // 必要ならemulatorを再初期化

    game_exit = m_session.wait_check(); // XXX
    if (game_exit)
      return game_exit;

    m_emu_task.pause = true;

    return game_exit;
  }

  function _exit_emu() {
    m_emu_task.animateOpacity(0, FRAME_EMU_TASK_FADE);
    while ( m_emu_task.getAnimating() ) 
      wait(0);

    m_emu_task.visible = false;
    m_emu_task.opacity = 255; // 値設定の方がアニメよりも優先される

    ::reset_emulator();

    ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
  }

  function _rule_exchange() {
    local game_exit = false;

    ::prepare_session_rule(); // ルール表示系のスクリプトを再読み込み (デバッグ用)

    /*
    // あいさつ機構 開始
    if ( !m_session.start_greeting() ) {
    game_exit = m_session.wait_check();
    if (game_exit) {
    // 失敗したら終了
    m_session.sweep_rule(); // ルールの後始末(あいさつ機構の終了も中でやるよ)
    return game_exit;
    }
    }
    */

    // ルールやり取り
    if ( m_session.start_rule() ) {
      m_session.open_rule_info_dialog();    // 決定済みルール情報 open
      m_session.start_rule_communication(); // 実際の通信処理開始
      while (1) {
        game_exit = m_session.wait_check(true);
        if (game_exit) 
          break;
        if ( m_session.is_rule_termination() ) 
          break;

        wait(0);
      }
    }

    // (決定済みルール情報を先に閉じるために非表示チェック)
    game_exit = m_session.wait_check(true);
    if (game_exit) {
      // 決定済みルール情報 close
      m_session.close_rule_info_dialog();
      m_session.wait_check(); // 表示ありチェック
      // ルールの後始末
      m_session.sweep_rule();
      return game_exit;
    }

    m_session.done_rule();

    // 決定済みルール情報 close
    // (表示期間の最低保証 あり)
    m_session.close_rule_info_dialog(true);

    game_exit = m_session.wait_check();
    if (game_exit) {
      // ルールの後始末
      m_session.sweep_rule();
      return game_exit;
    }
    return game_exit;
  }

  function _save_replay(bReplayRecord, bReplayRecordCompleted) {
    // リプレイセーブ確認
    local last_fatal = m_session.get_signout_is_fatal();
    m_session.set_signout_is_fatal(false);

    if ( bReplayRecord
         && m_emu_task.replayMode == "record"
         && !::get_backup_is_disabled()
         && !m_session.reset_check() ) {
      if (bReplayRecordCompleted == false) {
        // セーブデータicon用 emu画面キャプチャ
        create_savedata_capture();
      }

      local save_end = false;
      while ( !save_end && !m_session.reset_check() ) {
        if ( ::confirm_dialog("NoticeMsg__REPLAY_SAVE_NETWORK_MODE") )   {
          save_end = ::save_replay_data();
        }
        else {
          save_end = true;
        }
      }

      release_savedata_capture();
    }

    m_session.set_signout_is_fatal(last_fatal);
  }

  // システム画面が開いてる間はemu描画を抑制する
  function _thread_inhibite_emu_draw() {
    // クロージャ
    local _swap_inhibite = function(_inhibite, _emu_task) {
      if (_inhibite) {
        _emu_task.setEmuDraw(false); // emu描画 抑制
      }
      else {
        _emu_task.setEmuDraw(true);  // emu描画 復旧
      }
    }

    // (thread終了トリガはemuがpauseされたとき)
    while ( !m_emu_task.pause ) {
      // システム画面が開いてる間はemu描画を抑制する
      _swap_inhibite( SystemEtc.IsNeedPausing(), m_emu_task );
      m_session.wait_check(true); // セーブデータ画面表示中の相手からの終了要求に反応できるようにチェックのみしておく
      wait(0);
    }
    printf("play_match : exit thread _inhibite_emu_draw()\n");

    // 元に戻しておく
    _swap_inhibite( false, m_emu_task );

    exit(0);
  }

  function _pause_menu() {
    // pauseメニューを開く
    m_emu_task.nullSend = true;
    ::g_menu_sound.pause(false);
    ::g_menu_sound.on_enter(); // SE再生
    ::util_load_script( conv_path("system/script/pause_match.nut") );
    local game_exit = ::pause_match(m_session, m_mode);
    ::g_menu_sound.pause(true);
    wait(10); // XXX pauseメニューを閉じたキーが反映されるのを防ぐため暫く待つ
    m_emu_task.nullSend = false;

    return game_exit;
  }

  function _gameloop(_play_replay) {
    local game_exit = false;
    local timeout = false;
    local input = ::g_input;
    local bReplayRecord = _play_replay ? false : ::start_replay_record(null, true); // リプレイ記録 開始
    local bReplayRecordCompleted = false;
    local latencyRegion = DrawLatencyInPlayerControlRegion(_play_replay);
    local hndl_emu_draw    = ::fork( this._thread_inhibite_emu_draw.bindenv(this) ); // システム画面が開いてる間はemu描画を抑制する
    ::setItemKey("pause_match", "Resume"); // 開始前にメニューカーソル位置を初期化

    while (true) {
      if ( game_exit = m_session.wait_check() )
        break;
      if ( timeout = m_emu_task.isMatchPlayTimeout() )
        break;

      if ( bReplayRecordCompleted == false ) {
        // リプレイ記録がMAXまでいった？
        if (m_emu_task.replayComplete && m_emu_task.replayMode == "record") {
          // セーブデータicon用 emu画面キャプチャ
          create_savedata_capture();
          popup_dialog("NoticeMsg__REPLAY_RECORD_END_NETWORK_MODE");
          bReplayRecordCompleted = true;
        }
      }

      if ( input.keyPressed(::util_get_pad_key_for_menu()) ) { // pauseキー入力検出
        if ( this._pause_menu() )
          break;
      }

      wait(0);
    }

    if (bReplayRecord)
      ::set_replay_data_header(BackupGameMode.NETWORK);

    return { game_exit = game_exit, timeout = timeout, bReplayRecord = bReplayRecord, bReplayRecordCompleted = bReplayRecordCompleted};
  }

  function mainloop() {
    local game_exit   = false;
    local play_replay = false;

    if ( game_exit = this._init_emu() )
      return game_exit;
      
    if ( !play_replay ) {
      if ( game_exit = this._rule_exchange() ) 
        return game_exit;
    }

    m_session.prepare_game_play(); // 指定されたタイトル依存な設定値でゲームPlayするための準備を行う

    // (本来ならココで同期を取る)

    {
      local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
      // set network as input module
      m_emu_task.network   = play_replay ? null  : m_session.net;
      m_emu_task.matchPlay = play_replay ? false : true;
      m_emu_task.pause     = false;
      m_emu_task.visible   = true;
      ::g_menu_sound.pause(true);

      local result = this._gameloop(play_replay);
      game_exit = result.game_exit;

      if ( SessionWaitCheckResult.ACCEPT_INVITE_RESET == game_exit )
        m_session.waitTerminateSession(); // 招待受諾で強制終了する場合、現在のセッション相手に終了通知

      ::g_menu_sound.pause(false);
      m_emu_task.network   = null;
      m_emu_task.pause     = true;
      m_emu_task.matchPlay = false;

      if (!play_replay) {
        m_session.sweep_rule(); // ルールの後始末
        m_session.done();       // セッション終了
      }

      if (result.timeout) {
        ::result_dialog( "NoticeMsg__NET_ERR_DISCONNECT" );
      }

      this._save_replay(result.bReplayRecord, result.bReplayRecordCompleted);
      this._exit_emu();
    }

    return game_exit;
  }
};
