//----------------------------------------------------------------------
// モードメニュー（RANKING）
//----------------------------------------------------------------------

function mode_ranking(_menu_motion)
{
  local result = 0;
  local input = ::g_input; // パッド入力

  local ranking_manager = RankingManager();
  if ( !::mode_ranking_is_network_ok_with_sign_in() ) {// サインインしているかチェックして、していない場合はサインインを試みる
     // サインインしていなければ、上階層に戻る
  }
  else {
    if ( !ranking_manager.isPermittedUpload() && !ranking_manager.isPermittedDownload() )
      ::result_dialog( "NoticeMsg__RANKING_LEADER_BOARD_RESTRICTED" );

    local menu = MenuModeRanking(_menu_motion);
    result = menu.exec();
  }
  ranking_manager.exit();
  
  return result;
}

// ----

class MenuModeRanking extends MenuModeBase {
  m_last_mode = null;
  
  function init() {
    ::g_menu_sound.lock_bgm(false); // （bypassで飛んできた可能性があるので）メニューBGM 再生開始
    m_itemKey = ::getItemKey("mode_ranking"); // 開始itemKey（もしくはindex値)

    this.init_param(m_itemKey, "config/mode_ranking.psb");
  }

  function mainloop_begin() {
    m_last_mode  = m_session.get_game_mode();
    m_session.set_game_mode(SessionGameMode.RANKING);

    this.open();
  }
  
  function mainloop_end() {
    this.close();
    ::setItemKey("mode_ranking", m_itemKey);

    m_session.set_game_mode(m_last_mode);
  }

  function is_loop_result_end(_loop_result) {
    local is_end = 
      (SessionWaitCheckResult.LOGOUT_RESET        == _loop_result) || 
      (SessionWaitCheckResult.ACCEPT_INVITE_RESET == _loop_result) || 
      (SessionWaitCheckResult.SIGNOUT_NETWORK     == _loop_result);
    return is_end;
  }

  function _exec_Score_Attack() {
    ::util_set_auto_pad_id(KEY.A);

    if ( !::mode_ranking_is_network_ok_with_sign_in() ) // サインインしているかチェックして、していない場合はサインインを試みる
      return; // サインインしていなければ、何もしない

    this.close(true);
    ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) );
    local rankingattack_kind = rankingattack_menu_select_kind();
    if ( rankingattack_kind  ) {
      m_child_result = ::mode_rankingattack(rankingattack_kind);
    }
    this.open(true);
  }

  function _exec_Leader_Board() {
    this.close();

    ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) ); // ステートチェックの基底class等が定義されているので必要
    ::util_load_script( conv_path(SCRIPT_MODE_LEADERBOARD_PATH) );
    m_child_result = mode_leaderboard(m_menu_motion);

    this.open();
  }

};

// ----

// リーダーボードを単独起動する
function mode_ranking_show_leaderboard_standalone(_menu_motion = null, _prohibit_download = false)
{
  local result = 0;
  if ( ::mode_ranking_is_network_ok_with_sign_in(true) ) { // サインインしているかチェックして、していない場合はサインインを試みる
    ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) ); // ステートチェックの基底class等が定義されているので必要
    ::util_load_script( conv_path(SCRIPT_MODE_LEADERBOARD_PATH) );
    result = ::mode_leaderboard( _menu_motion, null, false, _prohibit_download );
  }
  return result;
}

// サインインしているかチェックして、していない場合はサインインを試みる
function mode_ranking_is_network_ok_with_sign_in(_only_leaderboard = false)
{
  local succeeded = true;
  if (::util_is_trial_version() && !_only_leaderboard)
    return succeeded; // お試し版のトライアルではサインインは試みない

  local ranking_manager = RankingManager();
  ranking_manager.initialize();
  if ( 1
       // && !::isDebugBuild() // コメントを外すとデバッグビルド時サインインを試みない
       ) {
    succeeded = false;
    local result = ranking_manager.checkNetworkInitialized();
    switch (result) {
    case RankingManagerInitResult.SUCCESS:
      succeeded = true;
      break;

    case RankingManagerInitResult.PARENTAL_CHECK_FAILED:
      break;

    default:
      result_dialog( _only_leaderboard ? "NoticeMsg__LEADERBOARD_NOT_SIGN_IN" : "NoticeMsg__RANKING_NETWORK_NOT_SIGN_IN" );
      break;
    }
  }
  ranking_manager.exit();
  return succeeded;
}

// トライアル中のランキング機能を使用可能か
function mode_ranking_is_enable_access_ranking()
{
  return !::util_is_trial_version();
}

// ----

function rankingattack_apply_title_value_to_menu_param(_menu_param, _title_rankingattack_config)
{
  local config_layout = _title_rankingattack_config.layout;
  local index_insert = null;

  for (local itemNo = 0; itemNo < config_layout.len(); itemNo++) {
    local key  = format("RankingAttack_%02d", itemNo + 1);
    local kind = config_layout[itemNo];
    local item = {};
    item["kind"] <- kind;
    item["text"] <- _title_rankingattack_config.kind[kind].text;
    if ("msgKey" in _title_rankingattack_config.kind[kind])
      item["msgKey"] <- _title_rankingattack_config.kind[kind].msgKey;
    if ("guideKey" in _title_rankingattack_config.kind[kind])
      item["guideKey"] <- _title_rankingattack_config.kind[kind].guideKey;

    if ( itemNo == 0 ) {
      _menu_param[key] = item;
      index_insert = ::get_layout_index(_menu_param, key) + 1;
    }
    else {
      _menu_param[key] <- item;
      ::insert_layout(_menu_param, key, index_insert);
      index_insert++;
    }
  }

  return _menu_param;
}

function leaderboard_get_title_form_value(_config)
{
  local config_layout = _config.layout;
  local layout = [];

  for (local itemNo = 0; itemNo < config_layout.len(); itemNo++) {
    local kind = config_layout[itemNo];
    layout.append( _config.kind[kind].text );
  }

  return layout;
}
