//

class RankingManager extends RankingManagerBase {
  m_reconnect = false;
  m_update_tick = null;
  m_update_start_idx = 0;
  m_update_record_idx = 0;
  m_replay_tick = null;
  m_replay_start_idx = 0;
  m_replay_record_idx = 0;
  m_record_result = null;

  // 5分間に30回まで。
  update_tick = 5 * 60;
  update_limit = 30;
  // 1分間に10回まで。
  replay_tick = 1 * 60;
  replay_limit = 10;
};

s_ranking_manager <- null;

function RankingManager::createInstance()
{
  if (null == s_ranking_manager) {
    s_ranking_manager = RankingManager();
  }
  return s_ranking_manager;
}

function RankingManager::constructor()
{
  RankingManagerBase.constructor();
  m_leaderboard = null;

  m_reconnect = false;
  m_update_tick = [];
  m_update_start_idx = 0;
  m_update_record_idx = 0;
  m_replay_tick = [];
  m_replay_start_idx = 0;
  m_replay_record_idx = 0;
			
  for ( local i = 0 ; i < update_limit ; i++ ) {
    m_update_tick.append(null);
  }
  for ( local i = 0 ; i < replay_limit ; i++ ) {
    m_replay_tick.append(null);
  }
}

// 初期化
// @return RankingManagerInitResult
function RankingManager::initialize()
{
  m_leaderboard = this._get_leaderboard();
  if ( null != m_leaderboard ) {
    return RankingManagerBase.initialize();
  }
  else {
    return RankingManagerInitResult.NOT_SIGN_IN;
  }
}

// 終了
// @return なし
function RankingManager::exit(_force_exit = false)
{
  if (_force_exit) {
    RankingManagerBase.exit(); // 接続を最小限にするためNXでは通常skip
  }
  else if ( this.isInitialized() ) {
    print("\n\tRankingManager::exit RANKING終了はNXでは不要なログインを避けるためログインしたまま\n\n");
  }
}

// ランキングを使える状態にあるかチェック
function RankingManager::checkNetworkInitialized()
{
  return null == m_leaderboard ? RankingManagerInitResult.NOT_SIGN_IN : RankingManagerInitResult.SUCCESS;
}

// 添付データをダウンロード可能か
// @return bool
function RankingManager::isPermittedDownloadAttachmentData(_entryInfo = null)
{
  if ( ::g_CommonSession && ::g_CommonSession.checkLogin() ) {
    return false;
  }
  else {
    return true;
  }
}

// アップロード可能か
// @return bool
function RankingManager::isPermittedUpload()
{
  return true; // XXX 常に可能
}

// ダウンロード可能か
// @return bool
function RankingManager::isPermittedDownload()
{
  return true; // XXX 常に可能
}

// リーダーボードプレイヤー区分のメニュー項目で「自分」を使うか
// @return bool
function RankingManager::isUsePlayerFilterMineItem()
{
  return false;
}

// override
// スコアを取得
// @return integer: 0:成功したがエントリーがなかった それ以外:失敗、エラーコード
//         array:   成功、RankingEntry配列
function RankingManager::readEntry(_boardId, _playerFilter, _startNo, _num)
{
  if ( this._chkReadRankingRestriction() == false) {
    ::motion_dialog_normal(DIALOG_NORMAL_INFO_RANKING_ACCESS_TIMES_OVER);
    return -1;
  }
  else {
    local result = RankingManagerBase.readEntry(_boardId, _playerFilter, _startNo, _num);
    this._result_check(result);
    if ( (typeof result) == "integer" && (result == 0x80670005) ) { // not found
      return 0; // エントリーがなかった
    }
    return result;
  }
}

// override
// スコアの添付データを取得
// @return integer: 0:成功 それ以外:失敗、エラーコード
function RankingManager::readAttachmentData(_boardId, _entryInfo, _get_struct)
{
  if ( this._chkReadReplayRestriction() == false) {
    ::motion_dialog_normal(DIALOG_NORMAL_INFO_RANKING_ACCESS_TIMES_OVER);
    return -1;
  }
  else {
    local result = RankingManagerBase.readAttachmentData(_boardId, _entryInfo, _get_struct);
    this._result_check(result);
    return result;
  }
}

// override
// recordScoreの結果をみてrecordScoreDataを発行するのではなく、直接どちらかを発行
function RankingManager::_recordEntryBody(_boardIdArray, _entryInfo, _entryId)
{
  m_record_result = [];
  local result = 0;
  for (local no = 0; no < _boardIdArray.len(); no++) {
    // 制限はしないが、カウントはしておく
    this._chkReadRankingRestriction();
    this._chkReadReplayRestriction();
    
    local boardId = _boardIdArray[no];
    if ( this._is_uploadable_board(boardId) ) {
      result = this._recordScoreData(boardId, _entryInfo);
    }
    else {
      result = this._recordScore(boardId, _entryInfo);
    }
    this._result_check(result);
    m_record_result.append(result);
    // if ( !this.isSucceeded(result) ) 
    //   break;
    if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() ) {
      // _result_checkで失敗して m_leaderboard == nullとなった時には次のループの_recordScoreDataでスクリプトエラーになるので、すぐ失敗で抜ける
      printf("nx: RankingManager::_recordEntryBody() board[%s]=%s fatal error! result=0x%08x\n", no, boardId, result );
      return -1;
    }
  }
  return result;
}

// override
// 上記関数群の返り値(エラーコード)から成功判定する関数
function RankingManager::isSucceeded(_result)
{
  if ( typeof _result == "integer" && _result == -2 ) { // XXX 処理は成功したが記録更新していなかった場合、成功扱いに変更
    return true;
  }
  else {
    return RankingManagerBase.isSucceeded(_result);
  }
}

// override
// 直前の登録がスコア更新したか
function RankingManager::isLastRecordScoreUpdated()
{
  if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() || null == m_record_result ) {
    return false; 
  }

  local updated = false;
  for (local no = 0; no < m_record_result.len(); no++) {
    if ( RankingManagerBase.isSucceeded(m_record_result[no]) ) {
      // 一つでも正常登録できれば更新扱い
      updated = true;
      break;
    }
  }
  return updated;
}

function RankingManager::_is_uploadable_board(_boardId)
{
  local uploadable = false;
  local board_table = m_config["root"]["board_table"];
  local table_num = board_table.len();
  for (local no = 0; no < table_num; no++) {
    if ( _boardId == board_table[no]["name"] ) {
      uploadable = 0 < board_table[no]["uploadable"];
      break;
    }
  }
  return uploadable;
}

// ----

function RankingManager::_get_leaderboard(retry_message = null)
{
  if ( m_leaderboard == null ) {
    suspend();
  }
  else if ( SystemEtc.isConnectedNetwork() == false ) {
    // リーダーボードを作ったまま切断されていた
    m_leaderboard = null;
  }

  if ( m_leaderboard == null ) {
    if ( m_reconnect ) {
      // ランキングサーバーとの接続が切れました。
//      ::result_dialog("NoticeMsg__RANKING_ACCESS_DEAD_NX");
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);

      // ランキングサーバーに接続しますか？
      if (confirm_dialog("NoticeMsg__YESNO_RANKING_ACCESS_NX") == false ) {
        return m_leaderboard;
      }
    }
    
    // leaderboadの初期化.
    m_leaderboard = Leaderboard();
    local result = false;
    while ( result == false ) {
      result = RankingManagerBase.initialize() == RankingManagerInitResult.SUCCESS;
      if( result == false ) {
        if( retry_message ) {
          if (confirm_dialog(retry_message) == false ) {
            break;
          }
        }
        else {
          break;
        }
      }
    }

    if ( result == false ) {
      m_leaderboard = null;
    }
    else {
      m_reconnect = true;
    }
  }
  
  return m_leaderboard;
}

//----------------------------------------------------------------------

function RankingManager::_chkReadRankingRestriction()
{
  local tick = SystemEtc.getCurrentTick();

  while (1) {
    local start_tick = m_update_tick[m_update_start_idx % update_limit];
    if( start_tick == null ) {
      break;
    }
    
    printf("%d %d:%d %d  %d %d\n",m_update_start_idx,m_update_start_idx % update_limit,tick.HI,tick.LW, start_tick.HI,start_tick.LW);
    // 現在時間から指定時間以上の時間記録は破棄して次へ
    if
      (
       (  tick.HI > start_tick.HI                 )
       ||	( (tick.LW - start_tick.LW) >= update_tick )
       ) {
      m_update_tick[m_update_start_idx % update_limit] = null;
      m_update_start_idx++;
    }
    else {
      break;
    }
  }

  // 記録位置は常に保存位置より上
  if ( m_update_record_idx < m_update_start_idx ) {
    m_update_record_idx = m_update_start_idx;
  }

  if ( (m_update_record_idx - m_update_start_idx) < update_limit) {
    m_update_tick[m_update_record_idx % update_limit] = tick;
    printf("%s %d:%s %d:%s\n",tick.LW, m_update_start_idx,m_update_tick[m_update_start_idx % update_limit].LW, m_update_record_idx,m_update_tick[m_update_record_idx % update_limit].LW);
    m_update_record_idx++;

    return true;
  }

  printf("%s %d:%s %d:%s\n",tick.LW, m_update_start_idx,m_update_tick[m_update_start_idx % update_limit].LW, m_update_record_idx,m_update_tick[m_update_record_idx % update_limit].LW);

  return false;
}

function _chkReadReplayRestriction()
{
  local tick = SystemEtc.getCurrentTick();

  while (1) {
    local start_tick = m_replay_tick[m_replay_start_idx % replay_limit];
    if ( start_tick == null ) {
      break;
    }

    printf("%d %d:%d %d  %d %d\n",m_replay_start_idx,m_replay_start_idx % replay_limit,tick.HI,tick.LW, start_tick.HI,start_tick.LW);
    // 現在時間から指定時間以上の時間記録は破棄して次へ
    if
      (
       (  tick.HI > start_tick.HI                 )
       ||	( (tick.LW - start_tick.LW) >= replay_tick )
       ) {
      m_replay_tick[m_replay_start_idx % replay_limit] = null;
      m_replay_start_idx++;
    }
    else {
      break;
    }
  }
  
  // 記録位置は常に保存位置より上
  if ( m_replay_record_idx < m_replay_start_idx ) {
    m_replay_record_idx = m_replay_start_idx;
  }
  
  if ( (m_replay_record_idx - m_replay_start_idx) < replay_limit) {
    m_replay_tick[m_replay_record_idx % replay_limit] = tick;
    printf("%s %d:%s %d:%s\n",tick.LW, m_replay_start_idx,m_replay_tick[m_replay_start_idx % replay_limit].LW, m_replay_record_idx,m_replay_tick[m_replay_record_idx % replay_limit].LW);
    m_replay_record_idx++;

    return true;
  }

  printf("%s %d:%s %d:%s\n",tick.LW, m_replay_start_idx,m_replay_tick[m_replay_start_idx % replay_limit].LW, m_replay_record_idx,m_replay_tick[m_replay_record_idx % replay_limit].LW);

  return false;
}

//----------------------------------------------------------------------
function RankingManager::_result_check(_result)
{
  if ( null == _result || (typeof _result) != "integer" ) {
    return;
  }

  switch( _result & 0xffff0000 ) {
    // RendezVous
  case 0x80030000:
    switch( _result & 0x0000ffff ) {
      // ConnectionFailure
      //    NGS との接続に失敗
    case 1:
      // NotAuthenticated
      //    NGS 認証からの認証処理が完了していない
    case 2:
      // InvalidUsername
      //    不正なユーザー名
    case 100:
      // InvalidPassword
      //    不正なパスワード
    case 101:
      // UsernameAlreadyExists
      //    同じユーザー名が登録されている
    case 102:
      // AccountDisabled
      //    アカウントが使用できない
    case 103:
      // AccountExpired
      //    アカウントの有効期限が切れている
    case 104:
      // ConcurrentLoginDenied
      //    すでに同じユーザーがログインしている。(NEXでは後でログインしたものが優先されるので発生しません)
    case 105:
      // EncryptionFailure
      //    暗号化エラー
    case 106:
      // InvalidPID
      //    不正な PrincipalID
    case 107:
      // MaxConnectionsReached
      //    NGS 側のコネクション数に達した
    case 108:
      // InvalidGID
      //    不正な GatheringID（存在しないなど）。
    case 109:
      // InvalidControlScriptID
      //    不正なスレッド ID
    case 110:
      // InvalidOperationInLiveEnvironment
      //    許可されていない関数を実行しようとした
    case 111:
      // DuplicateEntry
      //    同一のエントリを登録しようとした
    case 112:
      // ControlScriptFailure
      //    サーバーの初期化に失敗（クライアントでは発生しません）
    case 113:
      // ClassNotFound
      //    クライアントとサーバーのプロトコルが一致していない
    case 114:
      // SessionVoid
      //    ギャザリングが存在しない。
    case 115:
      // InvalidConfiguration
      //    ゲームサーバーの設定に不備がある。製品環境では発生しません。
    case 118:
      // SessionFull
      //    ギャザリングの最大人数に達している
    case 200:
      // InvalidGatheringPassword
      //    不正なギャザリングのパスワード
    case 201:
      // WithoutParticipationPeriod
      //    参加可能期間外
    case 202:
      // PersistentGatheringCreationMax
      //    永続ギャザリング登録数の上限に達した
    case 203:
      // PersistentGatheringParticipationMax
      //    永続ギャザリング参加数の上限に達した
    case 204:
      // DeniedByParticipants
      //    参加者に拒否された(ブロックリストに登録されている)
    case 205:
      // ParticipantInBlockList
      //    参加者の中に自分がブロックリストに登録したユーザーが存在する
    case 206:
      // GameServerMaintenance
      //    ゲームサーバーのメンテナンスが開始される
    case 207:
      // OperationPostpone
      //    オペレーションの実行が延期された(内部使用)
    case 208:
      // OutOfRatingRange
      // レーティングマッチの範囲外となるレーティング値が指定された
    case 209:
      break;

      // ConnectionDisconnected
      // ゲームサーバーとの接続が切れた
    case 210:
      m_leaderboard = null;
      break;

      // InvalidOperation
      //    不正な操作をしようとした
    case 211:
      // NotParticipatedGathering
      // 指定したユーザーがギャザリングに参加していない
    case 212:
      // MatchmakeSessionUserPasswordUnmatch
      // マッチメイクセッションユーザーパスワードが一致しない
    case 213:
      // MatchmakeSessionSystemPasswordUnmatch
      // マッチメイクセッションシステムパスワードが一致しない
    case 214:
      // UserIsOffline
      // 指定したユーザーがオフライン
    case 215:
      // AlreadyParticipatedGathering
      // ギャザリングにすでに参加している
    case 216:
      // PermissionDenied
      // 権限がない操作をしようとした
    case 217:
      // NotFriend
      // フレンド関係がない
    case 218:
      // SessionClosed
      // ギャザリングが締め切られている
    case 219:
      // DatabaseTemporarilyUnavailable
      // 一時的にデータベースにアクセスできない
    case 220:
      // InvalidUniqueId
      // 不正な NEX ユニーク ID
    case 221:
      // MatchmakingWithdrawn
      // マッチメイクリクエストが取り下げられた
    case 222:
      // LimitExceeded
      // 制限を超過した
    case 223:
      // AccountTemporarilyDisabled
      // 一時的にアカウントが使用できない
    case 224:
      // PartiallyServiceClosed
      // 一部サービスが終了して利用できない
    case 225:
      break;

      // ConnectionDisconnectedForConcurrentLogin
      // 同一のプリンシパル ID を持つユーザーがログインしたためゲームサーバーから切断された
    case 226:
      m_leaderboard = null;
      break;

    default:
      break;
    }
    break;
    // Ranking
  case 0x80670000:
    switch( _result & 0x0000ffff ) {
      // NotInitialized
      //    初期化されていません。
    case 1:
      // InvalidArgument
      //    引数が不正です。
    case 2:
      // RegistrationError
      //    登録処理が失敗しました。
    case 3:
      // //NotActivated
      //    アクティベートされていません。
    case 4:
      break;
	
      // NotFound
      //    データは存在しません。
    case 5:
      break;
	
      // InvalidScore
      //    スコアが不正です。
    case 6:
      // InvalidDataSize
      //    データサイズが不正です。
    case 7:
      // //AccessLimitReached
      //    アクセス制限に引っ掛かりました。
    case 8:
      // PermissionDenied
      //    アクセス権がありません。
    case 9:
      // Unknown
      //    不明なエラーです。
    case 10:
      // NotImplemented
      //    実装されていない機能を呼び出そうとしました。
    case 11:
      break;
    }
    break;
  }
}
