//----------------------------------------------------------------------
// ランキングアタックモード（rankingattackでplay）
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_play_rankingattack_motion <- ResourceCache();
s_rsc_play_rankingattack_menu_motion <- ResourceCache();
s_rsc_play_rankingattack_menu_motion_sub <- ResourceCache();

//----------------------------------------------------------------------
// 外部関数

// ランキングアタックモード実行
function mode_rankingattack(rankingattack_kind)
{
  local result;
  {
    local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
    result = ::play_rankingattack(rankingattack_kind);
  }
  ::g_systemdata.CheckValueChangeAutosave(); // SystemDataに変化があればオートセーブ発動(BACKUP_FLAGSが変化の可能性あり)
  ::g_systemdata.TryAutosave(); // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）
  return result;
}

function play_rankingattack(rankingattack_kind, play_replay = false, replay_data = null, from_leaderboard = false, disable_sns = false)
{
  ::set_medal_system_gamemode("GAMEMODE_TRIAL");
  local play = PlayRankingAttack();
  local result;
  {
    local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", play_replay ? "PLAYMODE_REPLAY" : "PLAYMODE_TRIAL_MODE");
    result = play.exec(rankingattack_kind, play_replay, replay_data, from_leaderboard, disable_sns);
  }
  return result;
}

// ----

// セーブデータの情報からアタック種別を取得
function get_rankingattack_kind_from_savedata(_save_submode)
{
  local kind_index     = ::_save_submode_to_kind_index(_save_submode);
  local kind_sub_index = ::_save_submode_to_mode_sub_index(_save_submode);
  return ::get_rankingattack_kind_from_index(kind_index, kind_sub_index);
}

// セーブデータの情報からアタック種別表示用テキストを取得
function get_rankingattack_kind_text_from_savedata(_save_submode)
{
  local rankingattack_kind = ::get_rankingattack_kind_from_savedata(_save_submode);
  if (typeof rankingattack_kind == "table") {
    rankingattack_kind = rankingattack_kind["kind"];
  }
  local title_rankingattack_config = ::_get_rankingattack_config();
  return ::get_item_string( title_rankingattack_config.kind[ rankingattack_kind ].text );
}

// 月間ランキングを使用しないか
function is_rankingattack_omit_time_filter_monthly(_rankingattack_kind)
{
  return ::has_rankingattack_kind_overall_sub(_rankingattack_kind);
}

function _get_rankingattack_kind_overall_sub_kind(_rankingattack_kind)
{
  local kind = ::get_rankingattack_kind_kind(_rankingattack_kind);
  local rankingattack_kind = ::get_rankingattack_kind(kind, LEADERBOARD_KIND_OVERALL); // サブ種別の総合ランキングから取得
  return rankingattack_kind;
}

// サブ種別があるか
function has_rankingattack_kind_sub(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table") 
    return ::_has_rankingattack_kind_sub(_rankingattack_kind["kind"]);
  else
    return ::_has_rankingattack_kind_sub(_rankingattack_kind);
}

// 総合のサブ種別があるか
function has_rankingattack_kind_overall_sub(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table") 
    return ::_has_rankingattack_kind_overall_sub(_rankingattack_kind["kind"]);
  else
    return ::_has_rankingattack_kind_overall_sub(_rankingattack_kind);
}

// アタック種別を取得
function get_rankingattack_kind(_kind, _kind_sub)
{
  if ( ::has_rankingattack_kind_sub(_kind) ) {
    local result = {};
    result["kind"]     <- _kind;
    result["kind_sub"] <- _kind_sub;
    return result;
  }
  else 
    return _kind;
}

// indexからアタック種別を取得
function get_rankingattack_kind_from_index(_kind_index, _kind_sub_index)
{
  local title_rankingattack_config = ::_get_rankingattack_config();
  local kind     = null;
  local kind_sub = null;
  foreach (key,value in title_rankingattack_config.kind) {
    if ( key == title_rankingattack_config.layout[_kind_index] ){
      kind = key;
      break;
    }
  }

  if ( ::_has_rankingattack_kind_sub(kind) ) {
    local kind_root_config = title_rankingattack_config.kind[kind];
    foreach (key,value in kind_root_config.kind) {
      if ( key == kind_root_config.layout[_kind_sub_index] ) {
        kind_sub = key;
        break;
      }
    }
  }

  return ::get_rankingattack_kind(kind, kind_sub);
}

// アタック種別を取得
function get_rankingattack_kind_kind(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table")
    return _rankingattack_kind["kind"];
  else
    return _rankingattack_kind;
}

// アタック種別を取得
function get_rankingattack_kind_kind_sub(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table")
    return _rankingattack_kind["kind_sub"];
  else
    return null;
}

// アタック種別からindexを取得
function get_rankingattack_kind_index(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table"){
    return ::_get_rankingattack_kind_index(_rankingattack_kind["kind"]);
  }
  else
    return ::_get_rankingattack_kind_index(_rankingattack_kind);
}

// アタック種別からsubのindexを取得
function get_rankingattack_kind_index_sub(_rankingattack_kind)
{
  if (typeof _rankingattack_kind == "table"){
    return ::_get_rankingattack_kind_index_sub(_rankingattack_kind["kind"], _rankingattack_kind["kind_sub"]);
  }
  else
    return ::_get_rankingattack_kind_index_sub(_rankingattack_kind, 0);
}

// アタック種別と時間種別からランキングボードのIDを取得
function get_rankingattack_board_ranking_id(_rankingattack_kind, _time_filter)
{
  local kind_config = ::_get_rankingattack_kind_config(_rankingattack_kind);
  local ranking_board_info = kind_config.ranking_board_info[ _time_filter ];
  if (typeof ranking_board_info == "table" && "id" in ranking_board_info)
    return ranking_board_info[ "id" ];
  else
    return ranking_board_info;
}

// アタック種別とsubのindexからリーダーボード表示用テキストを取得
function get_rankingattack_sub_kind_text(_rankingattack_kind, _kind_sub_index)
{
  if ( !::has_rankingattack_kind_overall_sub(_rankingattack_kind) )
    return "";

  local kind       = ::get_rankingattack_kind_kind(_rankingattack_kind);
  local kind_index = ::get_rankingattack_kind_index(kind);
  local rankingattack_kind_view    = ::get_rankingattack_kind_from_index(kind_index, _kind_sub_index);
  local rankingattack_kind_overall = ::_get_rankingattack_kind_overall_sub_kind(_rankingattack_kind);

  local kind_config = ::_get_rankingattack_kind_config(rankingattack_kind_overall);
  local name_list = kind_config["name_list"];
  local kind_sub = ::get_rankingattack_kind_kind_sub(rankingattack_kind_view);
  if ( kind_sub in name_list )
    return ::get_item_string( name_list[kind_sub] );
  else {
    printf("not found kind_sub '%s' in name_list[]!\n", kind_sub);
    return "";
  }
}

// ----

// ランキングアタックでプレイするモードをメニュー選択
function rankingattack_menu_select_kind()
{
  local title_rankingattack_config = copy_PSBValue( ::_get_rankingattack_config() ); // 変更するのでコピーを使う
  if ( !title_rankingattack_config ) {
    printf("no config\n\n");
    return null;
  }
  
  local cancel_flag = false;
  local result = null;
  do {
    cancel_flag = false;
    result = ::_rankingattack_menu_select_kind(title_rankingattack_config, s_rsc_play_rankingattack_menu_motion, "RankingAttackSelectMenu");
    if ( result != null && title_rankingattack_config.kind[result] && ::has_rankingattack_kind_sub(result) ) {
      // サブ種別あり
      local config_sub = title_rankingattack_config.kind[result];
      ::remove_layout(config_sub, LEADERBOARD_KIND_OVERALL); // 総合ランクの種別があれば削除
      local kind       = result;
      local kind_sub   = ::_rankingattack_menu_select_kind(config_sub, s_rsc_play_rankingattack_menu_motion_sub, "RankingAttackSelectMenuSub");
      if (null == kind_sub) {
        result = null;
        cancel_flag = true;
      }
      else {
        result = ::get_rankingattack_kind(kind, kind_sub);
      }
    }
  } while (cancel_flag);

  return result;
}

// ----

class PlayRankingAttack {
  m_session            = null;
  m_ranking_manager    = null;
  m_rankingattack_kind = null;
  m_play_replay        = false;
  m_replay_data        = null;
  m_config             = null;
  m_from_leaderboard   = false;
  m_enable_pause       = false;
  m_disable_sns        = false;
  m_original_motion    = true;
  m_motion_path        = null;

  m_title_rankingattack_config = null;
  m_kind_root_config           = null;
  m_hiscore                    = null;
  m_hiscore_overall            = null;
  m_is_permitted_upload        = null;
  m_frames                     = null;
  m_state_check                = null;
  m_pause_dialog               = null;
  m_with_replay_intro    = false;
  m_replay_intro_is_busy = false;

  m_is_restart           = false;

  m_pause_mute_counter   = 0;

  m_time_filter_array    = null;

  static TIME_FILTER_ARRAY_DEFAULT = [
                                LEADERBOARD_TIME_FILTER_ALL,
                                LEADERBOARD_TIME_FILTER_MONTHLY,
                                LEADERBOARD_TIME_FILTER_WEEKLY
                                ];
  static TIME_FILTER_ARRAY_OMIT_MONTHLY = [ // 月間なし
                                LEADERBOARD_TIME_FILTER_ALL,
                                LEADERBOARD_TIME_FILTER_WEEKLY
                                ];
  static RESTART_SHORTCUT_KEY         = KEY.SELECT | KEY.START;
  static TIMEOUT_FRAME_UPLOAD_SUCCESS = 60*3;
  static WAIT_FRAME_UPLOAD_DIALOG     = 60*1;
  static WAIT_FRAME_MUTE_RESUME       = 6;
};

function PlayRankingAttack::_load_resource()
{
  m_config = ::util_load_config( conv_path("system/config/play_rankingattack.psb") );
  if ( "motion_basename" in m_config["param_system"] ) {
    m_motion_path = conv_path( get_motion_path_by_environment( m_config["param_system"]["motion_basename"] ) );
    s_rsc_play_rankingattack_motion.init(m_motion_path);
  }
  else {
    m_original_motion = false;
  }
  system( conv_path(m_title_rankingattack_config.script) );  // 個別スクリプトをロード、タイトルが切り替わっても同じクラスなので毎回ロード
}

function PlayRankingAttack::_get_kind()
{
  return ::get_rankingattack_kind_kind(m_rankingattack_kind);
}

function PlayRankingAttack::exec(_rankingattack_kind, _play_replay, _replay_data, _from_leaderboard, _disable_sns)
{
  m_rankingattack_kind = _rankingattack_kind;
  m_play_replay        = _play_replay;
  m_replay_data        = _replay_data;
  m_from_leaderboard   = _from_leaderboard;
  m_disable_sns        = _disable_sns;
  m_time_filter_array  = ::is_rankingattack_omit_time_filter_monthly(m_rankingattack_kind) ? TIME_FILTER_ARRAY_OMIT_MONTHLY : TIME_FILTER_ARRAY_DEFAULT;

  if ( !m_play_replay ) 
    ::is_backup_free_space_ok([BackupSegmentTypes.EMU_REPLAY1]); // specによってはセーブに必要な容量があるかチェックして警告

  // Ranking Attack用の個別スクリプトをロード
  m_title_rankingattack_config = ::_get_rankingattack_config();
  if (!m_title_rankingattack_config)
    return false;

  m_kind_root_config = m_title_rankingattack_config.kind[ this._get_kind() ];
  m_enable_pause = "enable_pause" in m_kind_root_config ? m_kind_root_config["enable_pause"] : false;

  ::g_menu_sound.pause(true);

  this._load_resource();

  m_session = ::g_CommonSession;
  m_ranking_manager = RankingManager();
  m_ranking_manager.initialize();
  if (!_play_replay)
    ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode( LastPlayMode.RANKING_ATTACK ); // 「最後に遊んだゲームモード」として設定
  local game_exit = false;
  if ( !this._init_hiscore() ) { // ハイスコアの取得に失敗したらプレイ不可能(エントリー無しも成功になる)
    ::result_dialog( "NoticeMsg__RANKING_DOWNLOAD_FAILURE" );
  }
  else {
    game_exit = this._mainloop();  // メインループ
    ::reset_emulator();
  }

  ::g_menu_sound.pause(false);

  ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

  m_ranking_manager.exit();

  // ゲーム終了かを返す
  return game_exit;
}

function PlayRankingAttack::_mainloop()
{
  local game_exit = false;
  local last_visble = ::g_emu_task.visible;
  local hiscore = m_play_replay ? null : m_hiscore[LEADERBOARD_TIME_FILTER_ALL];

  this._init_frames(hiscore);

  do {
    reset_emulator();
    m_pause_dialog = null;

    // Ranking Attack用のステートデータチェックインスタンスを生成
    this._clear_emu_task_status(::g_emu_task);
    if ( null == this._init_state() ) {
      game_exit = true;
      break;
    }

    this._before_start_game();

    local result = this._gameloop();
    game_exit = result.game_exit;
    m_state_check.exit_status(::g_emu_task, ::g_systemdata);
    this._clear_emu_task_status(::g_emu_task);

    if (m_pause_dialog) {
      m_pause_dialog.close();
      m_pause_dialog = null;
    }

    if ( !game_exit && result.attack_finished )
      game_exit = this._game_result(result);  // トライアル終了、結果処理

  } while ( !game_exit );

  this._del_frames();

  // エミュレータ終了
  ::g_emu_task.pause = true;
  ::g_emu_task.visible = last_visble;
  this._control_emulator_volume();

  return game_exit;
}

function PlayRankingAttack::_init_frames(_hiscore)
{
  m_frames = [];
  if ( !("disable_score_frame" in m_config && m_config["disable_score_frame"]) ) {
    local frame = RankingAttackScoreFrame( this._get_kind(), _hiscore, m_play_replay );
    frame.set_coord(SCREEN_XSIZE/2, SCREEN_YSIZE/2); // XXX とりあえずセーフエリア右下一杯
    m_frames.append(frame);
  }
  if ( "use_game_info_frame" in m_kind_root_config && m_kind_root_config["use_game_info_frame"] ) {
    local frame = RankingAttackGameInfoFrame();
    frame.set_coord(SCREEN_XSIZE/2, SCREEN_YSIZE/2*2/3); // XXX
    m_frames.append(frame);
  }
  if ( !m_play_replay && "show_limit_time" in m_kind_root_config && m_kind_root_config["show_limit_time"] ) {
    local frame_frame = RankingAttackLimitTimeFrame(m_kind_root_config, ::g_emu_task);
    frame_frame.set_coord(0, -SCREEN_YSIZE/2); // XXX
    m_frames.append(frame_frame);
  }
}

function PlayRankingAttack::_del_frames()
{
  this._close_frames()
  m_frames = null;
}

function PlayRankingAttack::_open_frames()
{
  for (local no = 0; no < m_frames.len(); no++) {
    m_frames[no].open(false);
  }
}

function PlayRankingAttack::_close_frames()
{
  for (local no = 0; no < m_frames.len(); no++) {
    m_frames[no].close(false);
  }
}

function PlayRankingAttack::_update_frames(_force)
{
  for (local no = 0; no < m_frames.len(); no++) {
    m_frames[no].update(m_state_check, _force);
  }
}

function PlayRankingAttack::_clear_emu_task_status(_emu_task)
{
  _emu_task.setSystemKeyInit();
  for (local no = 0; no < ::util_get_player_input_num(); no++) {
    _emu_task.setEmuKeyFilter(no, 0);
  }
}

function PlayRankingAttack::_game_result(_result)
{
  local game_exit = false;

  ::g_emu_task.pause = true; // エミュを停止
  ::g_menu_sound.pause(false);
  this._control_emulator_volume();

  if ( !m_play_replay && this._is_retry(_result.time_over) ) {
    // 再挑戦、エミュ再開
    ::g_menu_sound.pause(true);
    ::g_emu_task.pause = false;
    m_state_check = null;
  }
  else {
    game_exit = true;
  }
  return game_exit;
}

function PlayRankingAttack::_init_hiscore()
{
  local success = true;
  if (!m_play_replay) {
    m_hiscore = {};
    m_hiscore_overall = {};
    foreach (val in m_time_filter_array) {
      m_hiscore[val]         <- null;
      m_hiscore_overall[val] <- null;
    }
    m_is_permitted_upload = m_ranking_manager.isPermittedUpload(); // トライアル中にサインアウトした場合に備えて、保存しておく
    if ( m_is_permitted_upload ) {
      if ( ::mode_ranking_is_enable_access_ranking() ) {
        local boardTable = [];
        local rankingattack_kind_overall = null;
        foreach (val in m_time_filter_array) {
          boardTable.append( ::get_rankingattack_board_ranking_id( m_rankingattack_kind, val).tostring() );
          if ( ::has_rankingattack_kind_overall_sub(m_rankingattack_kind) ) { // 総合のサブ種別があれば、サブ種別総合ランキングからも取得する
            rankingattack_kind_overall = ::_get_rankingattack_kind_overall_sub_kind(m_rankingattack_kind);
            boardTable.append( ::get_rankingattack_board_ranking_id( rankingattack_kind_overall, val).tostring() );
          }
        }
        ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
        local entry_info = m_ranking_manager.readEntry( boardTable, LEADERBOARD_PLAYER_FILTER_MINE, 1, 1 );
        ::g_menu_nowloading.close();
        local boardNo = 0;
        local entryIndex = 0;
        if ( m_ranking_manager.isSucceeded(entry_info) ) {
          foreach (val in m_time_filter_array) {
            local entry = entry_info[boardNo++];
            if ( typeof entry == "array" && 0 < entry.len() )
              m_hiscore[val] = entry[entryIndex].m_score;
            printf("hiscore        [%-7s]=%s\n", val, m_hiscore[val]);
            if ( ::has_rankingattack_kind_overall_sub(m_rankingattack_kind) ) {
              local entry = entry_info[boardNo++];
              if ( typeof entry == "array" && 0 < entry.len() )
                m_hiscore_overall[val] = entry[entryIndex].m_score;
              printf("hiscore_overall[%-7s]=%s\n", val, m_hiscore_overall[val]);
            }
          }
        }
        else {
          success = false;
        }
      }
    }
    else {
      result_dialog( "NoticeMsg__RANKING_LEADER_BOARD_UPLOAD_RESTRICTED" );
    }
  }
  return success;
}

function PlayRankingAttack::_before_start_game()
{
  this._open_frames();
  this._update_frames( true );

  // ステート反映＆描画のためにエミュ動作
  ::g_emu_task.pause   = false;
  ::g_emu_task.visible = true;

  if (!m_with_replay_intro)
    this._start_replay(); // イントロなしならリプレイ記録/再生開始

  if (!m_play_replay) {
    ::g_emu_task.nullInput = true;
    ::g_emu_task.pause = true;
    ::g_menu_sound.pause(false);

    // ゲーム開始待ち
    this._wait_start();

    // エミュ再開
    ::g_menu_sound.pause(true);
    ::g_emu_task.pause = false;
    ::g_emu_task.nullInput = false;
  }
}

function PlayRankingAttack::_gameloop()
{
  local game_exit       = false;
  local attack_finished = false;
  local started_game    = false;
  local time_over       = false;
  local last_nullInput = ::g_emu_task.nullInput;
  local input   = ::g_input;
  local latencyRegion = DrawLatencyInPlayerControlRegion(m_play_replay);

  if (m_with_replay_intro) {
    // イントロリプレイつきのアタックの場合
    ::start_replay_play( true );   // イントロリプレイ再生開始
    m_replay_intro_is_busy = true; // イントロリプレイ再生が終わるまで本来のリプレイ録画や再生は開始しない
  }
  else {
    m_replay_intro_is_busy = false;
    started_game = true;
  }

  do {
    if (game_exit = m_session.wait_check())
      break; // gameloop終了
    if ( (game_exit = this._check_menu_action(input, m_session)) || m_is_restart )
      break; // gameloop終了

    if (!started_game)
      started_game = this._is_finished_intro_replay(); // イントロリプレイ付き
    if (started_game) { // イントロリプレイ再生が終了してからステートチェックを始める
      if (::g_emu_task.getStateCheckResult() && !m_play_replay) {
        attack_finished = true;
      }
      else if ( ::is_replay_complete(::g_emu_task) )  {
        if (!m_play_replay) {
          // 時間切れ失敗
          attack_finished = true;
          time_over       = true;
          break; // gameloop終了
        }
        else {
          if ( (game_exit = this._open_replay_end_dialog()) || m_is_restart ) // リプレイ再生完了ダイアログ処理
            break; // gameloop終了
        }
      }
    }
    
    if ( ::g_replay_control )
      ::g_replay_control.update();

    wait(0);

    this._update_frames( m_state_check.is_force_update() );

  } while (attack_finished == false);

  ::g_emu_task.nullInput = last_nullInput;
  ::g_emu_task.setStateCheckControl(null);

  if ( ::g_replay_control ) {
    ::g_replay_control.close();
	::g_replay_control = null;
  }

  return {game_exit = game_exit, attack_finished = attack_finished, time_over = time_over};
}

function PlayRankingAttack::_is_finished_intro_replay()
{
  local started = false;
  if (!replay_intro_is_busy) {
    // 通常ゲーム開始
    this._start_replay(); // XXX ステート圧縮による処理落ちに注意
    started = true;
  }
  else if (::g_emu_task.replayComplete) { // イントロリプレイ再生が終了したか
    if (m_play_replay) {
      BinaryUtil.Struct2Struct(get_backup_struct(BackupSegmentTypes.EMU_REPLAY1), m_replay_data); // リプレイ再生時は、通常ゲームリプレイ再生に差し替え
    }
    replay_intro_is_busy = false;
  }
  return started;
}

function PlayRankingAttack::_start_replay()
{
  ::g_emu_task.setStateCheckControl(m_state_check); // 記録開始前にセットする
  if (m_play_replay) {
    ::start_replay_play( true ); // リプレイ再生 開始
    ::g_replay_control = PlayReplay(m_disable_sns);
    ::g_replay_control.init(0);
  }
  else {
    m_state_check.get_trial_work_from_system(::g_emu_task, ::g_systemdata); // トライアル専用保存情報があればemuに書き戻す
    local limit_minutes = ::_get_rankingattack_limit_minutes(m_kind_root_config);
    ::start_replay_record( limit_minutes, true ); // リプレイ記録 開始
  }
}

function PlayRankingAttack::_check_menu_action(_input, _session)
{
  local game_exit = false;

  // リプレイ再生モード(JUMP_FORWARD空回し)対策
  if ( m_play_replay ) {
    while (::g_emu_task.getPlayReplayMode() == PlayReplayMode.JUMP_FORWARD) {
      if ( ::g_replay_control )
        ::g_replay_control.update();

      wait(0);
    }
    if ( (game_exit = _session.wait_check()) )
      return game_exit;

    if ( _input.keyPressed(KEY.B) && (game_exit = this._check_menu_action_is_replay_exit(_session)) ) {
      return game_exit;
    }
  }

  m_is_restart = false;
  if (!m_play_replay && _input.isComboKeyPressed(RESTART_SHORTCUT_KEY)) { // リスタートショートカット
    m_is_restart = true;
    return game_exit;
  }

  if ( ::isDebugBuild() && (game_exit = this._check_menu_action_for_debug(_input, _session)) )
    return game_exit;
  
  local force_open_pause_dialog = false;
  if ( !m_play_replay && _session.wait_check() ) {
    force_open_pause_dialog = true; // サインアウト検出時はポーズ確認ダイアログ自動表示
  }
  game_exit = this._check_menu_action_pause(_input, _session, force_open_pause_dialog);

  return game_exit;
}

function PlayRankingAttack::_check_menu_action_is_replay_exit(_session)
{
  ::g_emu_task.pause = true;
  ::g_menu_sound.pause(false);
  ::g_menu_sound.on_enter(); // SE再生

  ::util_load_script( conv_path("system/script/pause_rankingattack.nut") );
  local game_exit = ( false != ::pause_rankingattack( _session, m_play_replay, m_rankingattack_kind, m_from_leaderboard, m_enable_pause, true ) );

  ::g_menu_sound.pause(true);
  if (!game_exit)
    ::g_emu_task.pause = false;

  if ( ::g_replay_control )
    ::g_replay_control.disp_set();

  return game_exit;
}

function PlayRankingAttack::_check_menu_action_pause(_input, _session, _force_open_pause_dialog)
{
  local game_exit = false;

  if (null == m_pause_dialog) {
    if (_input.keyPressed(::util_get_pad_key_for_menu()) || SystemEtc.IsNeedPausing() || _force_open_pause_dialog) {
      if (m_play_replay || m_enable_pause) {
        game_exit = this._open_pause_menu(_session); // pauseメニューを開く
        if (::g_replay_control)
          ::g_replay_control.disp_set();             // 表示状態だった場合だけ、インフォメーションフレームを再表示させる
      }
      else {
        this._control_emulator_volume(true);
        ::g_emu_task.nullInput = true;
        ::g_menu_sound.pause(false);
        m_pause_dialog = ::select_dialog_create("No", m_config["param_confirm_open_pause_menu"]);
        m_pause_dialog.open();
      }
    }
  }
  else {
    this._control_emulator_volume(true);
    local result = ::select_dialog_poll(m_pause_dialog, _input, "No", true, KEY.B | ::util_get_pad_key_for_menu());
    if (result.exit) {
      m_pause_dialog.close();
      m_pause_dialog = null;
      ::g_menu_sound.pause(true);
      if ( "Yes" == result.itemKey ) {
        game_exit = this._open_pause_menu(_session, true); // pauseメニューを開く
        ::g_emu_task.nullInput = false;
      }
      else {
        ::g_emu_task.nullInput = false;
        this._control_emulator_volume(); // 音を消していた場合に強制復帰

        // 押されているボタンがゲームに反映されないようにする
        for ( local i = 0 ; i < g_inputHub.getInputNum() ; i++ )
          ::g_emu_task.setSystemKeyFilter( i, g_inputHub.inputAt(i).key(KEY.BUTTON) );
      }
    }
  }

  return game_exit;
}

function PlayRankingAttack::_check_menu_action_for_debug(_input, _session)
{
  local game_exit = false;

  // ステートデータ調整用に、L2 + SELECT で通常のポーズメニューを開く
  if ( ::isDebugBuild() ) {
    if (_input.keyPressed(KEY.SELECT) && _input.key(KEY.L2)) {  
      ::g_emu_task.pause = true;
      ::g_menu_sound.pause(false);

      system(conv_path("system/script/play_standalone_sub.nut")); // play_standalone / pause_main のサブ処理
      ::util_load_script(conv_path(SCRIPT_PAUSE_MAIN_PATH));
      local pause_result = pause_main( _session, m_play_replay );
      game_exit = pause_result.game_exit;

      ::g_menu_sound.pause(true);
      ::g_emu_task.pause = false;
    }
  }

  return game_exit;
}

function PlayRankingAttack::_control_emulator_volume(_pausing = false)
{
  local volume = 1.0;
  if ( _pausing ) {
    if ( SystemEtc.IsNeedPausing() ) {
      volume = 0.0; // プラットフォーム側のシステムメニューが開いていれば音を消す
      m_pause_mute_counter = WAIT_FRAME_MUTE_RESUME;
    }
    else if (m_pause_mute_counter > 0) {
      volume = 0.0; // XXX 復帰直後は不安定なのでしばらく無音時間を設ける
      m_pause_mute_counter--;
    }
  }

  ::g_menu_sound.set_raw_volume(volume);
}

function PlayRankingAttack::_open_pause_menu(_session, _skip_open_se = false)
{
  local game_exit = false;
  ::g_emu_task.pause = true;
  ::g_menu_sound.pause(false);
  if ( !_skip_open_se )
    ::g_menu_sound.on_enter(); // SE再生
  this._close_frames();

  ::util_load_script( conv_path("system/script/pause_rankingattack.nut") );
  local result = pause_rankingattack( _session, m_play_replay, m_rankingattack_kind, m_from_leaderboard, m_enable_pause );
  // 押されているボタンがゲームに反映されないようにする
  for ( local i = 0 ; i < g_inputHub.getInputNum() ; i++ )
    ::g_emu_task.setSystemKeyFilter( i, g_inputHub.inputAt(i).key(KEY.BUTTON) );

  if (typeof result == "string" && result == GAME_EXIT_RESULT_PLAY_RESTART) {
    m_is_restart = true;  
    if (::g_replay_control) {
      ::g_replay_control.close();
      ::g_replay_control = null;
    }
  }
  else {
    game_exit = result;
  }

  if (!game_exit) {
    this._open_frames();
  }

  if ( game_exit != GAME_EXIT_RESULT_REPLAY_NEXT ) {
    ::g_menu_sound.pause(true);
    if (!game_exit && !m_is_restart) {
      ::g_emu_task.pause = false;
    }
  }

  return game_exit;
}

function PlayRankingAttack::_open_replay_end_dialog()
{
  if ( ::g_replay_control )
    ::g_replay_control.end_play(); // JumpForward対策

  ::g_emu_task.pause = true;
  ::g_menu_sound.pause(false);

  // 定義jsonのparamから、書き換え可能なコピーを生成する
  local param = copy_PSBValue(m_config.param_confirm_replay_play_complete);
  if (m_from_leaderboard) {
    ::change_layout(param, "ReturnToMenu", "ReturnToLeaderboards");
    ::remove_layout(param, "PlayReplay_Another");
  }
  if ( !SystemEtc.hasReplayChildMenu() )
    param["ReturnToMenu"]["noticeKey"] = param["ReturnToMenu"]["noticeKey_NoReplayChildMenu"]; // リプレイ子階層がない場合は「メインメニューに戻る」

  local game_exit = false;
  local loop_exit = false;
  local itemKey   = getItemKey("rankingattack_play_replay_complete_dialog");
  local resKey    = itemKey;

  do {
    resKey = select_dialog(resKey, param, "ReturnToMenu", true, false);
    if ( ::g_CommonSession.wait_check() )
      resKey = null;
      
    switch (resKey) {
    case "ReturnToReplay":
      ::g_menu_sound.pause(true);
      ::g_emu_task.pause = false;
      loop_exit = true;
      break;

    case "OnceAgain":
      ::reset_play_replay(true);  // リプレイ再生 リセット
      ::g_menu_sound.pause(true);
      ::g_emu_task.pause = false;
      loop_exit = true;
      break;

    case "PlayReplay_Another":
      local res = ::load_replay_data(true);
      if (res) {
        game_exit = GAME_EXIT_RESULT_REPLAY_NEXT; // XXX
        loop_exit = true;
      }
      break;

    case "ReturnToMenu":
    case "ReturnToLeaderboards":
    default:
      game_exit = true;
      loop_exit = true;
      break;
    }
  } while (!loop_exit);

  if ( resKey != null ) 
    itemKey = resKey;

  setItemKey("rankingattack_play_replay_complete_dialog",itemKey);

  return game_exit;
}

function PlayRankingAttack::_init_state()
{
  // ステートを読むためにエミュを一時停止
  ::g_emu_task.pause   = true;
  ::g_menu_sound.pause(false);
  wait(0);

  // ステート読み込み
  m_with_replay_intro = false;
  local config = ::_get_rankingattack_kind_config(m_rankingattack_kind);
  if ("state_with_replay" in config) {
    setup_emulator_replaydata( config[ "state_with_replay" ] ); // イントロリプレイつきのステートがあれば優先して読込
    m_with_replay_intro = true;
  }
  else if ("state" in config) {
    if (!m_play_replay) {
      // ゲームリージョンに合わせたステートの設定があれば読み分けを行う
      local regionTag  = ::g_systemdata.get_data_setting_etc__game_regionTag();
      printf("========%s\n", regionTag);
      if( regionTag in config[ "state" ] ) {
        setup_emulator_statedata( config[ "state" ][ regionTag ] );
      } else {
        local use_systemdata_regionTag = ("state_use_systemdata_game_version" in config) && (config["state_use_systemdata_game_version"] == true);
        setup_emulator_statedata( config[ "state" ], use_systemdata_regionTag );
      }
    }
  }
  else {
    if (typeof m_rankingattack_kind == "table") {
      printf("kind:");
      foreach (key,val in m_rankingattack_kind) {
        printf("(%s)=%s ", key, val);
      }
      printf(": not found state in config %s\n", config);
    }
    else
      printf("kind=%s: not found state in config %s\n", m_rankingattack_kind, config);
    return null;
  }

  // ステート読み込み時にエミュレータの初期化が行われるため
  // StateCheckControle.init_statusで書き換えられるワークの反映は１サイクル遅れることに注意
  // (描画用の書き換えなどが反映されない場合がある)
  m_state_check = StateCheckControle( this._get_kind() );
  if (m_state_check) {
    m_state_check.init_status(::g_emu_task, ::g_systemdata);
  }
  else {
    return null;
  }

  return true;
}

// --------

class RankingAttackWaitMenu extends MenuFrameBase {
  m_motion = null;
  m_start_wait = 0;
  m_start_key = 0;
  m_enable_restart = false;
  m_is_restart = false;

  function init(_motion_resource, _motion_label, _start_wait = 0, _start_key = null) {
    layer.registerMotionResource( _motion_resource ); // レイヤにモーションリソースを登録
    m_motion = Motion(layer);
    m_motion.chara   = "menu";
    m_motion.motion  = _motion_label;
    m_enable_restart = false;
    m_start_wait     = _start_wait;
    m_start_key      = _start_key == null ? KEY.BUTTON : _start_key;
  }

  function _open() {
    layer.visible = true;
    m_motion.visible = true;
  }

  function _close() {
    m_motion.visible = false;
    layer.visible = false;
  }

  function set_enable_restart(_enable) {
    m_enable_restart = _enable;
  }

  function is_restart() {
    return m_is_restart;
  }

  function mainloop() {
    local restart_key = 0;
    if (m_enable_restart) {
      restart_key = PlayRankingAttack.RESTART_SHORTCUT_KEY;
    }
    this._open();

    for (local no = 0; no < m_start_wait; no++)
      wait(0);

    local session = ::g_CommonSession;
    do {
      if ( 0 != restart_key && input.isComboKeyPressed(restart_key) ) {
        m_is_restart = true;
        break;
      }

      if ( input.keyPressed(m_start_key & ~restart_key ) || session.wait_check() ) 
        break;

      wait(0);
    } while (1);

    this._close();
  }
};

class RankingAttackConfirmMenu extends MenuFrameBase {
  m_motion_label_base = null;
  m_yes               = false;
  m_motion            = null;

  function init(_motion_resource, _motion_label, _yes = true) {
    layer.registerMotionResource( _motion_resource ); // レイヤにモーションリソースを登録
    m_motion_label_base = _motion_label;
    m_yes = _yes;
    m_motion = Motion(layer);
    m_motion.chara   = "menu";
    m_motion.motion  = this._get_motion_label_in();
  }

  function _get_motion_label_in() {
    return m_motion_label_base + "_in";
  }

  function _get_motion_label() {
    return m_motion_label_base + (m_yes ? "_yes" : "_no");
  }

  function _open() {
    layer.visible    = true;
    m_motion.visible = true;
  }

  function _close() {
    m_motion.visible = false;
    layer.visible    = false;
  }

  function mainloop() {
    this._open();

    while (m_motion.playing)
      wait(0);
    m_motion.play( this._get_motion_label(), MOTION.JOIN );

    local session = ::g_CommonSession;
    do {
      local last_stat = m_yes;
      if ( input.keyPressed(KEY.A) || session.wait_check() )
        break;

      else if (input.keyPressed(KEY.LEFT)) 
        m_yes = true;
      else if (input.keyPressed(KEY.RIGHT)) 
        m_yes = false;

      if (m_yes != last_stat) {
        m_motion.play( this._get_motion_label(), MOTION.JOIN );
        ::g_menu_sound.on_move_cursor();
      }

      wait(0);
    } while (1);

    this._close();
    return m_yes;
  }
};

function PlayRankingAttack::_wait_start()
{
  if (m_original_motion) {
    local menu = RankingAttackWaitMenu();
    local motion_label = "start";
    if ("motion_label_start" in m_kind_root_config) {
      motion_label = m_kind_root_config["motion_label_start"];
    }
    menu.init( s_rsc_play_rankingattack_motion.get( m_motion_path ), motion_label );
    menu.mainloop();
  }
  else {
    ::result_dialog("NoticeMsg__PRESS_BUTTON_TO_START");
  }

  // 押されているボタンがゲームに反映されないようにする
  for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
    ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
  }
}

function PlayRankingAttack::_is_retry(_time_over)
{
  if (_time_over) {
    // 時間切れ
    return confirm_dialog("NoticeMsg__RANKING_TIME_OVER_RETRY_CONFIRM");
  }
  else if ( m_state_check.is_succeeded() ) {
    // 成功終了
    m_state_check.set_trial_work_to_system(::g_emu_task, ::g_systemdata); // トライアル専用保存情報があればemuから取ってくる
    return this._success();
  }
  else {
    // 失敗終了
    return this._confirm_failed_retry();
  }
}

function PlayRankingAttack::_get_save_submode()
{
  local kind     = ::get_rankingattack_kind_kind(m_rankingattack_kind);
  local kind_sub = ::get_rankingattack_kind_kind_sub(m_rankingattack_kind);
  return ::_get_save_submode(kind, kind_sub);
}

function PlayRankingAttack::_success()
{
  local is_retry       = false;
  local is_uploaded    = false;
  local giveup_upload  = false;
  local score          = m_state_check.get_score();
  local title_control  = TitleLeaderboardControl();
  local dialog         = null;

  ::set_replay_data_header( BackupGameMode.RANKING, this._get_save_submode() );

  if ( m_is_permitted_upload && ::mode_ranking_is_enable_access_ranking() ) {
    local result = this._is_updated_hiscore(m_hiscore, score) ;
    if ( ::has_rankingattack_kind_overall_sub(m_rankingattack_kind) ){
      // 総合のサブ種別があれば、サブ種別総合ランキングもチェックする
      local result_overall = this._is_updated_hiscore(m_hiscore_overall, score);
      result.updated       = result.updated       || result_overall.updated; 
      result.first_success = result.first_success || result_overall.first_success;
    }
    if ( result.updated || result.first_success ) {
      if ( !this._confirm_upload_score(result.updated) ) {
        is_retry = true; // アップロード確認で拒否した場合は、リトライ扱い
      }
      else {
        is_uploaded = true;
        do {
          local signining = ( RankingManagerInitResult.SUCCESS == m_ranking_manager.checkNetworkInitialized() );
          if ( null == dialog && signining )
            dialog = create_notice_dialog("NoticeMsg__RANKING_UPLOADING");

          if ( signining && this._upload_score_and_replay(title_control, score) ) {
            break;
          }
          else {
            if (dialog) 
              dialog.close();
            dialog = null;
            if ( !this._confirm_retry_upload() ) {
              giveup_upload = true;
              break;
            }
          }
        } while (1);
      }
    }
  }

  if (dialog)
    dialog.close();
  dialog = null;

  if ( is_uploaded ) {
    if ( !giveup_upload ) {
      result_dialog( "NoticeMsg__RANKING_UPLOAD_SUCCESS", null, TIMEOUT_FRAME_UPLOAD_SUCCESS );
    }
  }
  else if ( !is_retry ) {
    if ( util_is_trial_version() ) {
      local result = letsbuy_dialog("NoticeMsg__LETS_BUY_4", "GuideBody__LETS_BUY_WITH_QUIT_AND_BACK_TO_MENU", true);
      switch (result) {
      case LetsBuyDialogResult.DECIDE:
        SystemEtc.ExitGame();
        break;
      }
      is_retry = false;
    }
    else {
      // ランキングを一つも更新しなかったので、リトライ確認
      local score_string   = title_control.get_score_string(this._get_kind(), score, 0);
      local hiscore_string = title_control.get_score_string(this._get_kind(), m_hiscore[LEADERBOARD_TIME_FILTER_ALL], 1);
      is_retry = this._confirm_noupdate(score_string, hiscore_string);
    }
  }

  if ( !is_retry && (! ::get_backup_is_disabled()) ) {
    this._confirm_save_replay();
  }

  return is_retry;
}

function PlayRankingAttack::_confirm_save_replay()
{
  local game_exit = 0;
  local saved = false;
  while ( !(game_exit = m_session.wait_check()) && !saved ) {
    if ( ::confirm_dialog("NoticeMsg__RANKING_REPLAY_SAVE_CONFIRM") ) {
      local res = ::save_replay_data();
      if (res) {
        saved = true;
      }
      else {
        // セーブ失敗したら念の為もう一度セーブするか確認
      }
    }
    else
      break; // セーブしない
  }
  return game_exit;
}

function PlayRankingAttack::_confirm_retry_upload()
{
  local resKey = ::select_dialog("Yes", m_config["param_confirm_retry_record_score"], "Yes", true, false);
  return resKey == "Yes";
  // return ::confirm_dialog("NoticeMsg__RANKING_UPLOAD_FAIL_CONFIRM" );
}

function PlayRankingAttack::_confirm_upload_score(_is_updated)
{
  if (m_original_motion) {
    local no_failure   = ("no_failure" in m_kind_root_config) ? m_kind_root_config[ "no_failure" ] : false;
    local motion_label = (_is_updated || no_failure) ? "kousin" : "seikou";
    local menu = RankingAttackWaitMenu();
    menu.init( s_rsc_play_rankingattack_motion.get( m_motion_path ), motion_label, WAIT_FRAME_UPLOAD_DIALOG);
    menu.set_enable_restart(true);
    menu.mainloop();
    local is_confirmed = !menu.is_restart();
    return is_confirmed;
  }
  else {
    return result_dialog_overlap_by_string( null, format(get_notice_string("NoticeMsg__RANKING_UPLOAD"), hiscore_string, score_string));
  }
}

function PlayRankingAttack::_confirm_noupdate(_score_string, _hiscore_string)
{
  if (m_original_motion) {
    local menu = RankingAttackConfirmMenu();
    menu.init( s_rsc_play_rankingattack_motion.get( m_motion_path ), "syuryo" );
    return menu.mainloop();
  }
  else {
    return confirm_dialog_overlap_by_string( null, format(get_notice_string("NoticeMsg__RANKING_NOUPDATE_CONFIRM"), _score_string, _hiscore_string) );
  }
}

function PlayRankingAttack::_confirm_failed_retry()
{
  if (m_original_motion) {
    local menu = RankingAttackConfirmMenu();
    menu.init( s_rsc_play_rankingattack_motion.get( m_motion_path ), "sippai" );
    return menu.mainloop();
  }
  else {
    return confirm_dialog("NoticeMsg__RANKING_RETRY_CONFIRM");
  }
}

function PlayRankingAttack::_is_updated_hiscore(_hiscore_table, _score)
{
  local updated       = false;
  local first_success = false;
  for (local no = 0; no < m_time_filter_array.len(); no++) {
    local time_filter = m_time_filter_array[no];
    local result = this._is_updated_hiscore_one(_hiscore_table, _score, time_filter);
    if ( result.first_success ) {
      printf("first:   filter=%-10s score=%s hiscore=%s\n", time_filter, _score, _hiscore_table[time_filter]);
      first_success = true;
    }
    else if ( result.updated ) {
      printf("updated: filter=%-10s score=%s hiscore=%s\n", time_filter, _score, _hiscore_table[time_filter]);
      updated = true;
      break;
    }
  }
  return { updated = updated, first_success = first_success };
}

function PlayRankingAttack::_is_updated_hiscore_one(_hiscore_table, _score, _time_filter)
{
  local updated       = false;
  local first_success = false;
  local hiscore       = _hiscore_table[_time_filter];
  if ( hiscore == null ) {
    first_success = true;
  }
  else if ( m_state_check.is_updated_hiscore(hiscore) ) {
    updated = true;
  }
  return { updated = updated, first_success = first_success };
}

function PlayRankingAttack::_upload_score_and_replay(_title_control, _score)
{
  local boardIdArray = [];
  local kind_sub_index = null;
  this._append_upload_board_array(m_rankingattack_kind, m_hiscore, _score, boardIdArray);
  if ( ::has_rankingattack_kind_overall_sub(m_rankingattack_kind) ) {
    // 総合のサブ種別があれば、サブ種別総合ランキングへのエントリーも追加を試みる
    local rankingattack_kind = ::_get_rankingattack_kind_overall_sub_kind(m_rankingattack_kind);
    this._append_upload_board_array(rankingattack_kind, m_hiscore_overall, _score, boardIdArray);
    kind_sub_index = ::get_rankingattack_kind_index_sub(m_rankingattack_kind);
  }

  local entry = RankingEntry();
  entry.m_score           = _score;
  entry.m_attachment_data = ::get_backup_struct(BackupSegmentTypes.EMU_REPLAY1);
  if ( null != kind_sub_index ) {
    entry.m_columns[ LEADERBOARD_COLUMN_ID_SUB_KIND ] <- kind_sub_index;
  }
  _title_control.append_leaderboard_extended_columns(this._get_kind(), _score, kind_sub_index, entry.m_columns);

  local result = m_ranking_manager.recordEntry(boardIdArray, entry);
  return m_ranking_manager.isSucceeded(result);
}

function PlayRankingAttack::_append_upload_board_array(_rankingattack_kind, _hiscore_table, _score, _boardIdArray)
{
  for (local no = 0; no < m_time_filter_array.len(); no++) {
    local time_filter = m_time_filter_array[no];
    local result = this._is_updated_hiscore_one(_hiscore_table, _score, time_filter);
    if ( result.updated || result.first_success ) {
      local ranking_id = ::get_rankingattack_board_ranking_id( _rankingattack_kind, time_filter );
      _boardIdArray.append( ranking_id.tostring() );
    }
  }
}

// ----

function _save_submode_to_kind_index(_save_submode)
{
  return (_save_submode % 256);
}

function _save_submode_to_mode_sub_index(_save_submode)
{
  return (_save_submode / 256);
}

function _get_save_submode(_kind, _kind_sub)
{
  local index     = ::_get_rankingattack_kind_index(_kind);
  local index_sub = ::_get_rankingattack_kind_index_sub(_kind, _kind_sub);

  return index + index_sub * 256;
}

function _get_rankingattack_config()
{
  local title_prof = ::get_current_title_prof();
  if ("rankingattack" in title_prof) {
    return title_prof[ "rankingattack" ];
  }
  else {
    return null;
  }
}

function _get_rankingattack_limit_minutes(_kind_root_config)
{
  return ("limit_minutes" in _kind_root_config) ? _kind_root_config[ "limit_minutes" ] : MINUTES_REPLAY_RECORD;
}

function _get_rankingattack_kind_index(_kind)
{
  local title_rankingattack_config = ::_get_rankingattack_config();
  local layout = title_rankingattack_config.layout;
  local rankingattack_kind_index = 0;
  for (local index = 0; index < layout.len(); index++) {
    if (layout[index] == _kind) {
      rankingattack_kind_index = index;
      break;
    }
  }
  return rankingattack_kind_index;
}

function _get_rankingattack_kind_index_sub(_kind, _kind_sub)
{
  local kind_sub_index = 0;
  local title_rankingattack_config = ::_get_rankingattack_config();
  if ( ::has_rankingattack_kind_sub(_kind) ) {
    local layout = title_rankingattack_config.kind[_kind]["layout"];
    for (local index = 0; index < layout.len(); index++) {
      if (layout[index] == _kind_sub) {
        kind_sub_index = index;
        break;
      }
    }
  }
  return kind_sub_index;
}

function _has_rankingattack_kind_sub(_kind)
{
  local title_rankingattack_config = ::_get_rankingattack_config();
  return ( (_kind in title_rankingattack_config.kind) && ("layout" in title_rankingattack_config.kind[_kind]) );
}

function _has_rankingattack_kind_overall_sub(_kind)
{
  if ( ::_has_rankingattack_kind_sub(_kind) ) {
    local title_rankingattack_config = ::_get_rankingattack_config();
    foreach (key,val in title_rankingattack_config.kind[_kind]["layout"]) {
      if (val == LEADERBOARD_KIND_OVERALL) {
        return true;
      }
    }
  }
  return false;
}

function _get_rankingattack_kind_config(_rankingattack_kind)
{
  local title_rankingattack_config = ::_get_rankingattack_config();
  if (typeof _rankingattack_kind == "table") {
    local kind     = _rankingattack_kind["kind"];
    local kind_sub = _rankingattack_kind["kind_sub"];
    return title_rankingattack_config.kind[ kind ].kind[ kind_sub ];
  }
  else
    return title_rankingattack_config.kind[ _rankingattack_kind ];
}

function _rankingattack_menu_select_kind_by_motion(_config, _cache_rsc, _initItemKey)
{
  local menu = RankingAttackSelectMenu();
  menu.init(_config, _cache_rsc, _initItemKey);
  local game_exit = menu.mainloop();
  if (game_exit)
    return null;
  else
    return menu.result();
}

function _rankingattack_menu_select_kind(_config, _cache_rsc, _initItemKey)
{
  local result;
  if ( "menu_motion" in _config )
    result = ::_rankingattack_menu_select_kind_by_motion(_config, _cache_rsc, _initItemKey);
  else
    result = ::_rankingattack_menu_select_kind_by_frame(_config);
  
  return result;
}

// ----

class RankingAttackSelectMenu extends MenuFrameBase {
  m_config    = null;
  m_motion    = null;
  m_kind      = null;
  m_layout    = null;
  m_index     = 0;
  m_index_num = 0;
  m_itemKey   = null;
  
  function init(_title_rankingattack_config, _cache_rsc, _itemKey) {
    m_config = _title_rankingattack_config;
    m_layout = m_config.layout;
    m_itemKey = _itemKey;
    m_index = ::getItemKey(m_itemKey);
    m_index_num = m_layout.len() + 1;
    if (m_index >= m_index_num)
      m_index = 0; // 別タイトルで範囲外の値になっていたら、初期値に戻す
  
    local motion_path = conv_path( get_motion_path_by_environment(m_config.menu_motion) );
    _cache_rsc.init(motion_path);
    layer.registerMotionResource( _cache_rsc.get(motion_path) ); // レイヤにモーションリソースを登録
    m_motion = Motion(layer);
    m_motion.chara   = "sentaku";
    m_motion.motion  = this._get_motion_label(1);
    if ( "menu_motion_language_by_variable" in m_config ) {
      local value = ::get_item_string( m_config["menu_motion_language_by_variable"]["value"] );
      m_motion.setVariable( m_config["menu_motion_language_by_variable"]["name"], value.tointeger() );
    }

    this._grayout_menu_disable_on_trial_version();
  }

  function _is_motion_same_by_direction() {
    // XXX
    local kind = m_layout[0];
    return ("motion_label" in m_config.kind[kind]);
  }

  function _get_motion_label(_adding) {
    local kind = this._is_return_item() ? "return" : m_layout[m_index];

    if (this._is_motion_same_by_direction()) {
      return m_config.kind[kind].motion_label;
    }
    else {
      if (_adding > 0)
        return m_config.kind[kind].motion_label_right;
      else
        return m_config.kind[kind].motion_label_left;
    }
  }

  function _is_return_item() {
    return m_index == m_index_num - 1; // XX
  }

  function _open() {
    layer.visible = true;
    m_motion.visible = true;
    this._push_key_repeat( KEY.DIRECTION ); // キーリピート 設定
  }

  function _close() {
    this._pop_key_repeat(); // キーリピート 解除
    m_motion.visible = false;
    layer.visible = false;
    if (!this._is_return_item()) {
      ::setItemKey(m_itemKey, m_index);
    }
  }

  function mainloop() {
    this._open();
    wait(0);

    local session = ::g_CommonSession;
    local game_exit = false;
    do {
      game_exit = session.wait_check();
      if ( game_exit )
        break;
      else if ( input.keyPressed(KEY.B) ) {
        ::g_menu_sound.on_back();
        break;
      }
      else if (input.keyPressed(KEY.A)) {
        ::util_set_auto_pad_id(KEY.A);
        if (  !this._is_return_item() && this._check_disable_on_trial_version(m_layout[m_index]) )
          continue;

        if ( !::mode_ranking_is_network_ok_with_sign_in() ) // サインインしているかチェックして、していない場合はサインインを試みる
          break; // サインインしていなければ、キャンセル扱い

        ::g_menu_sound.on_enter();
        if ( !this._is_return_item() ) {
          m_kind = m_layout[m_index];
        }
        break;
      }
      else {
        this._move_check(input);
      }

      wait(0);
    } while (1);

    this._close();
    return game_exit;
  }

  function _move_check(_input) {
    local adding = 0;
    local is_vertical = "menu_type" in m_config && ("vertical" == m_config["menu_type"]);
    if (is_vertical) {
      if (_input.keyPressed(KEY.UP))
        adding = -1;
      else if (_input.keyPressed(KEY.DOWN))
        adding = 1;
    }
    else {
      if (_input.keyPressed(KEY.LEFT))
        adding = -1;
      else if (_input.keyPressed(KEY.RIGHT))
        adding = 1;
    }

    if (adding != 0) {
      m_index += adding;
      if (m_index < 0)
        m_index = m_index_num - 1;
      else if (m_index >= m_index_num)
        m_index = 0;

      local motion_label = this._get_motion_label(adding);
      m_motion.play( motion_label, MOTION.JOIN );
      this._grayout_menu_disable_on_trial_version();
      ::g_menu_sound.on_move_cursor();
    }
  }

  function _grayout_menu_disable_on_trial_version() {
    for (local no = 0; no < m_config.layout.len(); no++) {
      local kind = m_config.layout[no];
      if ( ::is_disable_on_trial_version(m_config.kind, kind) ) {
        local layer_name = "gamen" + m_config.kind[kind].motion_label_left.slice(0, 2); // XXX モーションレイヤー名決め打ち
        local setter = m_motion.getLayerSetter( layer_name );
        if (setter) {
          setter.opacity = MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA/4;
        }
      }
    }
  }

  function _check_disable_on_trial_version(_kind) {
    if ( ::is_disable_on_trial_version(m_config.kind, _kind) ) {
      letsbuy_dialog("NoticeMsg__LETS_BUY_4");
      return util_is_trial_version();
    }
    else {
      return false;
    }
  }

  function result() {
    return m_kind;
  }

}

function _rankingattack_menu_select_kind_by_frame(_title_rankingattack_config)
{
  local game_exit = false;
  local rankingattack_kind = null;

  // 開始itemKey（もしくはindex値)
  local itemKey = 0;//"Setting";

  // パッド入力
  local input = ::g_input;

  // 必要なリソースをロード
  local menu_config_path = conv_path("system/config/menu_rankingattack.psb");
  local rsc = Resource();
  rsc.load(menu_config_path);
  while (rsc.loading)
    wait(0);
	
  // 定義jsonのparamから、書き換え可能なコピーを生成する
  local param = copy_PSBValue(rsc.find(menu_config_path).root.param);
  param = rankingattack_apply_title_value_to_menu_param(param, _title_rankingattack_config);

  // メニューフレームを生成
  local menu_frame = SettingMenuFrame();
  menu_frame.init(itemKey, param);
  menu_frame.open();

  itemKey = menu_frame.get_current_itemKey();

  // 説明フレームを生成
  local info_frame = MenuInfoFrame();
  info_frame.init();
  info_frame.open();
  info_frame.set_param(param, itemKey);

  local loop_exit = false;
  local session = ::g_CommonSession;
  while (!loop_exit && !game_exit) {
    game_exit = session.wait_check();
    if (game_exit)
      break;
    else if (input.keyPressed(KEY.B)) {
      // 終了
      ::g_menu_sound.on_back(); // 戻りSE再生
      loop_exit = true;
    }
    else if (menu_frame.poll()) {
      // なんか変化あり
      if (itemKey == menu_frame.get_current_itemKey()) {
        // 決定ボタンが押された
        switch (itemKey) {
        case "RankingAttack_Exit":	// EXIT
          loop_exit = true;
          break;
            
        default:
          ::util_set_auto_pad_id(KEY.A);
          rankingattack_kind = menu_frame.get_current_item().kind;
          loop_exit = true;
          break;
        }
        // ガーベージコレクタ
        collectgarbage();
        // ループを抜ける？
        if (loop_exit || game_exit) 
          break;
      } 
      else {
        itemKey = menu_frame.get_current_itemKey();   // メニューアイテム変更
        info_frame.set_param(param, itemKey);         // 説明メッセージ更新
      }
    }

    info_frame.draw();
  
    wait(0);
  }

  // 閉じる
  info_frame.close();
  menu_frame.close();

  if (game_exit)
    return null;
  else
    return rankingattack_kind;
}

// ----

//----------------------------------------------------------------------
// ランキングアタックスコア表示
//----------------------------------------------------------------------

class RankingAttackFrameBase extends DlgMenuFrameBase {
  m_indicator = null;
  m_text      = null;
  m_align_x   = null;
  m_align_y   = null;

  static BG_OPACITY = 64;
  static ALIGN_X_RIGHT   = 0;
  static ALIGN_X_CENTER  = 1;
  static ALIGN_X_LEFT    = 2;
  static ALIGN_Y_BOTTOM  = 0;
  static ALIGN_Y_CENTER  = 1;
  static ALIGN_Y_TOP     = 2;

  static FONT_TRIAL_LIMIT_TIME_ICON_0 = "♀";
  static FONT_TRIAL_LIMIT_TIME_ICON_1 = "〒";

  constructor( _layerFolder = null, _font_path = null ) {
    ::DlgMenuFrameBase.constructor( _layerFolder );

    this._update_coord();

    layer.visible = false;

    local font_path = conv_path(_font_path ? _font_path : MENU_TRIAL_FONT_PATH);
    local rsc = Resource();
    rsc.load(font_path);
    while (rsc.loading)
      wait(0);

    m_indicator = ::Indicator(layer, rsc.find(font_path));
    m_align_x   = ALIGN_X_RIGHT;
    m_align_y   = ALIGN_Y_BOTTOM;
    this._update_geometry();
  }

  function open(_is_wait = true, _motion_chara = "dialog_compact", _motion_label = "stand", _bg_opacity = null) {
    if (layer.visible)
      return false;

    layer.visible = true;

    frame = DialogFrame(layer, _motion_chara, _motion_label, frame_x, frame_y, frame_w, frame_h, _bg_opacity ? _bg_opacity : BG_OPACITY);
    this._update_coord();
    frame.open(_is_wait);

    m_indicator.visible = true;
    
    return true;
  }

  function close(_is_wait) {
    if (!layer.visible)
      return false;

    if (frame) {
      frame.close(_is_wait);
      frame = null;
    }

    layer.visible = false;

    m_indicator.visible = false;

    return true;
  }

  function set_coord(_x, _y) {
    ::DlgMenuFrameBase.set_coord(_x, _y);
    this.print( m_text, m_indicator.getFontColor() );
  }

  function print(_text, _color, _force_update = false) {
    if ( _text != m_text || _color != m_indicator.getFontColor() || _force_update) {
      m_text = _text;
      m_indicator.setFontColor(_color);
      m_indicator.print(_text);
      this._update_geometry();
    }
  }

  function update(_state_check, _force_update = false) {}

  function _update_geometry() {
    // 現在の文字幅で表示座標を右下端とした位置にあわせる
    frame_w = m_indicator.getWidth();
    frame_h = m_indicator.getHeight();
    switch (m_align_x) {
    case ALIGN_X_RIGHT:  frame_x = -frame_w;   break;
    case ALIGN_X_CENTER: frame_x = -frame_w/2; break;
    case ALIGN_X_LEFT:   frame_x = 0;          break;
      break;
    }

    switch (m_align_y) {
    case ALIGN_Y_BOTTOM: frame_y = -frame_h;   break;
    case ALIGN_Y_CENTER: frame_y = -frame_h/2; break;
    case ALIGN_Y_YOP:    frame_y = 0;          break;
    }
    m_indicator.setCoord(frame_x, frame_y);

    // 下地のウインドウ幅も変更する
    if ( frame )
      frame.setSize(frame_x, frame_y, frame_w, frame_h, false, 0);
  }

};

// --

class RankingAttackScoreFrame extends RankingAttackFrameBase {
  m_hiscore   = null;
  m_score     = 0;
  m_kind      = null;

  constructor(_kind, _hiscore, _play_replay, _layerFolder = null, _font_path = null) {
    ::RankingAttackFrameBase.constructor(_layerFolder, _font_path);

    m_kind    = _kind;
    m_hiscore = _hiscore;
    m_score   = 0;
    this._update_score(null, m_score, m_hiscore, true);
  }

  function update(_state_check, _force_update = false) {
    local score = _state_check.get_score();
    if ( (score != m_score) || _force_update ) {
      m_score = score;
      this._update_score(_state_check, m_score, m_hiscore, _force_update);
    }
  }

  function set_hiscore(_hiscore) {
    m_hiscore = _hiscore;
  }

  function _update_score(_state_check, _score, _hiscore, _force_update) {
    local state_check = _state_check;
    if (_state_check == null)
      state_check = StateCheckControle(m_kind);

    local score_string   = state_check.get_score_string(_score, 0);
    local hiscore_string = state_check.get_score_string(_hiscore, 1);
    local color = 0xffffffff;

    if (_hiscore != null) {
      if (!state_check.is_updated_hiscore(_hiscore))
        color = 0xffc0c0ff; // XXX
      this.print( format("%s/%s", score_string, hiscore_string), color, _force_update );
    }
    else {
      this.print( format("%s", score_string ), color, _force_update );
    }
  }
  
};

// --

class RankingAttackGameInfoFrame extends RankingAttackFrameBase {

  function update(_state_check, _force_update = false) {
    local text  = _state_check.get_game_info_string(); 
    local color = 0xffffffff;
    if ( typeof text == "table" ) {
      text  = text["text"];
      color = text["color"];
    }
    this.print( text, color, _force_update );
  }

};

// -- 

class RankingAttackLimitTimeFrame extends RankingAttackFrameBase {
  m_enable_open     = false;
  m_emu_task        = null;
  m_disp_always_sec = null;
  m_disp_danger_sec   = null;
  m_disp_freq_sec     = null;
  m_disp_interval_sec = null;
  m_danger_color      = null;

  constructor( _kind_root_config, _emu_task, _layerFolder = null, _font_path = null ) {
    ::RankingAttackFrameBase.constructor(_layerFolder, _font_path);
    m_align_x = ALIGN_X_CENTER;
    m_align_y = ALIGN_Y_BOTTOM;
    m_enable_open = false;
    m_emu_task = _emu_task;
    local total_sec = ::_get_rankingattack_limit_minutes(_kind_root_config) * 60;
    local config = _kind_root_config["show_limit_time"];
    m_disp_always_sec   = "disp_always_sec"   in config ? config["disp_always_sec"]   : (total_sec * 0.1 ).tointeger();
    m_disp_danger_sec   = "disp_danger_sec"   in config ? config["disp_danger_sec"]   : (total_sec * 0.1 ).tointeger();
    m_disp_freq_sec     = "disp_freq_sec"     in config ? config["disp_freq_sec"]     : (total_sec * 0.1 ).tointeger();
    m_disp_interval_sec = "disp_interval_sec" in config ? config["disp_interval_sec"] : (total_sec * 0.01).tointeger();
    m_danger_color      = 0xff8080ff;
    printf("always=%s danger=%s freq=%s interval=%s\n", m_disp_always_sec, m_disp_danger_sec, m_disp_freq_sec,  m_disp_interval_sec);
  }

  function open(_is_wait = true) {
    if (!m_enable_open)
      return false;

    return ::RankingAttackFrameBase.open(_is_wait);
  }

  function update(_state_check, _force_update = false) {
    if ( m_emu_task.getReplayMode() == "record" ) {
      local total_frame = m_emu_task.getPlayReplayTotalFrame();
      local rest_frame  = total_frame - m_emu_task.getPlayReplayCurrentFrame();
      local total_sec   = ( total_frame+(60-1) )/60;
      local rest_sec    = ( rest_frame+(60-1) )/60;
      local icon        = ( (rest_frame / 30) % 2 ) ? FONT_TRIAL_LIMIT_TIME_ICON_0 : FONT_TRIAL_LIMIT_TIME_ICON_1;
      local text        = format("%s%02d:%02d", icon, rest_sec/60, rest_sec%60);
      local color = 0xffffffff;
      if ( rest_sec <= m_disp_danger_sec )
        color = m_danger_color;

      local show = false;
      if ( rest_sec == total_sec ) {
        show = false;
      }
      else if ( rest_sec <= m_disp_always_sec ) {
        show = true;
      }
      else if ( (rest_sec % m_disp_freq_sec) <= m_disp_interval_sec) {
        show = true;
      }
      
      if (show) {
        m_enable_open = true;
        this.open(false);
        this.print( text, color, _force_update );
      }
      else {
        m_enable_open = false;
        this.close(false);
      }
    }
  }

};



//----------------------------------------------------------------------
// タイトル個別ステートチェックインタフェース
// (各タイトルで継承し、空の関数を実装して使用)
//----------------------------------------------------------------------

class StateCheckControleBase {

  // 初期化
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // @return なし
  function init_status(_emu_task, _systemdata) {}

  // 終了
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // @return なし
  function exit_status(_emu_task, _systemdata) {}

  // 状態をstructに保存
  // @return なし
  function save_status(_statedata_extend_struct);

  // 状態をstructから復帰
  // @return なし
  function load_status(_statedata_extend_struct);

  // 毎フレーム呼ぶ状態チェック
  // @param EmuTaskWrapper _emu_task
  // @return bool モード終了
  function update_status(_emu_task);

  // 現在のプレイのスコアを取得
  // @return integer スコア
  function get_score();

  // 現在のプレイのスコアがハイスコア更新したかを取得
  // @param _hiscore 比較相手のハイスコア
  // @return bool 更新した
  function is_updated_hiscore(_hiscore);


  constructor(_rankingattack_kind) {
    m_rankingattack_kind = _rankingattack_kind;
    local title_rankingattack_config = ::_get_rankingattack_config();
    if ("state_check" in title_rankingattack_config) {
      // 必要なリソースをロード
      m_state_ranking_attack = ::util_load_config( conv_path( title_rankingattack_config.state_check ) ).root.ranking_attack;
    }
    else {
      m_state_ranking_attack = null;
    }

    m_title_control = TitleLeaderboardControl();
  }

  // 直前のトライアルが成功したか
  // @param なし
  // @return bool 更新した
  function is_succeeded() {
    return m_succeeded;
  }

  // 表示用スコア文字列を取得する
  // @param _score     get_score()で取得したスコア
  // @param _disp_type 表示用途
  // @return string スコア文字列
  function get_score_string(_score, _disp_type) {
    return m_title_control.get_score_string(m_rankingattack_kind, _score, _disp_type);
  }

  function is_force_update() {
    return m_force_update;
  }

  // トライアルリプレイ記録直前に実行される独自ワーク反映処理
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // 返り値なし
  function get_trial_work_from_system(_emu_task, _systemdata) {};

  // トライアル成功後に実行される独自ワーク書き戻し処理
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // 返り値なし
  function set_trial_work_to_system(_emu_task, _systemdata) {};

  // トライアルの現在状態の補助情報文字列を取得
  // @return string
  function get_game_info_string() {
    return "get_game_info_string() is ni.";
  }
  
  m_rankingattack_kind   = null;
  m_state_ranking_attack = null;
  m_title_control        = null;
  m_succeeded            = true;  // デフォルトは成功
  m_force_update         = false; // スコアの更新以外で表示を書きかえる場合
};

//----------------------------------------------------------------------
// タイトル個別リーダーボード用インタフェース
// (各タイトルで継承し、空の関数を実装して使用)
//----------------------------------------------------------------------

class LeaderboardControlBase {
  // スコア文字列を取得
  // @param string _rankingattack_kind 種別
  // @param integer _score スコア値
  // @param integer _disp_type 表示タイプ( 0:現在スコア 1:ハイスコア 2:ランキング )
  // @return string スコア文字列
  function get_score_string(_rankingattack_kind, _score, _disp_type);

  // リーダーボード登録時にタイトル固有のカラムを追加する
  // @param table [columnId] = valを追加する
  // @return なし
  function append_leaderboard_extended_columns(_rankingattack_kind, _score, _kind_sub_index, _columns) {}

  // --

  // フレーム数のスコア値をss.xxの文字列に変換
  function _score_string_frame_to_sec(_score) {
    if (_score != null) {
      local csec = _score%60 * 100/60;
      local sec  = _score/60 % 60;
      if (sec > 59) {
        csec = 99;
        sec = 59;
      }
      return format( "%d.%02d", sec, csec );
    }
    else 
      return "　0.00";
  }

  // フレーム数のスコア値をmm:ss.xxの文字列に変換
  function _score_string_frame_to_2dmin(_score) {
    if (_score != null) {
      local csec = _score%60 * 100/60;
      local sec  = _score/60 % 60;
      local min  = _score/(60*60);
      if (min > 99) {
        min = csec = 99;
        sec = 59;
      }
      local min_str;
      if( min < 10 )
      {
        min_str = format( "　%d",min );
      }
      else
      {
        min_str = format( "%d",min );
      }
      return format( "%s:%02d.%02d", min_str, sec, csec );
    }
    else 
      return "　0:00.00";
  }

  // フレーム数のスコア値をmmm:ss.xxの文字列に変換
  function _score_string_frame_to_3dmin(_score) {
    if (_score != null) {
      local csec = _score%60 * 100/60;
      local sec  = _score/60 % 60;
      local min  = _score/(60*60);
      if (min > 999) {
        min  = 999;
        sec  = 59;
        csec = 99;
      }
      local min_str;
      if( min < 10 )
      {
        min_str = format( "　　%d",min );
      }
      else
      if( min < 100 )
      {
        min_str = format( "　%d",min );
      }
      else
      {
        min_str = format( "%d",min );
      }
      return format( "%s:%02d.%02d", min_str, sec, csec );
    }
    else 
      return "　　0:00.00";
  }

  // フレーム数のスコア値をh:mm:ss.xxの文字列に変換
  function _score_string_frame_to_hour(_score) {
    if (_score != null) {
      local csec = _score%60 * 100/60;
      local sec  = _score/60 % 60;
      local min  = _score/(60*60) % 60;
      local hour = _score/(60*60*60);
      if( hour > 9) {
        hour = 9;
        min  = 59;
        sec  = 59;
        csec = 99;
      }
      return format( "%d:%02d:%02d.%02d", hour, min, sec, csec );
    }
    else 
      return "0:00:00.00";
  }

  // 数字のスコア値を３桁区切りの数字文字列に変換
  function _score_string_num_to_split_num(_score) {
    if (_score != null) {
      local split = this._score_split_char();
      local str = "";
      do {
        local sc = _score % 1000;
        _score /= 1000;
        if (_score > 0)
          str = split + format("%03d", sc) + str;
        else
          str = format("%d", sc)         + str; 
      } while (_score > 0);
      return str;
    }
    else 
      return "0";
  }

  function _score_split_char() {
    switch ( ::sys_get_language_tag() ) {
    case LANGUAGE_TAG_JAPANESE:
    case LANGUAGE_TAG_ENGLISH:
    case LANGUAGE_TAG_ENGLISH_UK:
      return ",";

    case LANGUAGE_TAG_FRENCH:
      return " ";

    default:
      return ".";
    }
  }

};
