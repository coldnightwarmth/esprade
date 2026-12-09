// インタフェースはspec間共通

enum RankingManagerInitResult {
  SUCCESS,
  NOT_SIGN_IN,
  PARENTAL_CHECK_FAILED,
};

class RankingManagerBase {
  m_leaderboard = null;
  m_total_num   = null;
  m_config      = null;

  // ランキングを使える状態にあるかチェック、必要であればサインイン後初期化
  // @return RankingManagerInitResult
  function checkNetworkInitialized();

  // 添付データをダウンロード可能か
  // @return bool
  function isPermittedDownloadAttachmentData(_entryInfo = null);

  // アップロード可能か
  // @return bool
  function isPermittedUpload();

  // ダウンロード可能か
  // @return bool
  function isPermittedDownload();

  // リーダーボードプレイヤー区分のメニュー項目で「自分」を使うか
  // @return bool
  function isUsePlayerFilterMineItem();
};

// --

class RankingEntry {
  m_board_id        = null;
  m_ranking_no      = null;
  m_player_name     = null;
  m_account_id_h    = null;
  m_account_id_l    = null;
  m_score           = null;
  m_record_date     = null;
  m_is_mine         = null;
  m_has_attachment  = null;
  m_attachment_data = null;
  m_entry_index     = null;
  m_columns         = null;

  constructor() {
    m_board_id        = "";
    m_ranking_no      = 0;
    m_player_name     = "";
    m_account_id_h    = 0;
    m_account_id_l    = 0;
    m_score           = 0;
    m_record_date     = "";
    m_is_mine         = false;
    m_has_attachment  = false;
    m_attachment_data = null;
    m_entry_index     = null;
    m_columns         = {};
  }
};

// ----
// ----
// ----

function RankingEntry::set_from_result(_result)
{
  m_board_id       = _result.boardId;
  m_ranking_no     = _result.serialRank;
  m_player_name    = _result.onlineId;
  m_score          = _result.scoreValue;
  m_record_date    = _result.recordDate;
  m_is_mine        = _result.isMine;
  m_has_attachment = _result.hasGameData;
  m_entry_index    = _result.entryIndex;
  m_columns        = {};
  if ("columns" in _result) {
    m_columns = _result.columns;
  }

//魔法しかアカウントIDからオンラインID変換に対応していないため、旧タイトルはアカウントID=0としておきます
  m_account_id_h = 0;
  m_account_id_l = 0;
  if (System.getSpec() == "ps4") {
    if ("accountIdH" in _result) m_account_id_h = _result.accountIdH;
    if ("accountIdL" in _result) m_account_id_l = _result.accountIdL;
  }

  return _result.totalRecordNum;
}

function RankingEntry::set_from_entry(_entry)
{
  m_board_id       = _entry.m_board_id;
  m_ranking_no     = _entry.m_ranking_no;
  m_player_name    = _entry.m_player_name;
  m_score          = _entry.m_score;
  m_record_date    = _entry.m_record_date;
  m_is_mine        = _entry.m_is_mine;
  m_has_attachment = _entry.m_has_attachment;
  m_entry_index    = _entry.m_entry_index;
  m_columns        = _entry.m_columns;

  m_account_id_h = 0;
  m_account_id_l = 0;
  if (System.getSpec() == "ps4") {
    m_account_id_h = _entry.m_account_id_h;
    m_account_id_l = _entry.m_account_id_l;
  }
}

// ----

function RankingManagerBase::constructor()
{
  m_leaderboard = Leaderboard();
  m_total_num = [];
}

// 初期化
// @return RankingManagerInitResult
function RankingManagerBase::initialize()
{
  if ( m_leaderboard.getInitialized() )
    return RankingManagerInitResult.SUCCESS;
  
  local result = false;
  local title_prof = ::get_current_title_prof();
  if ( "rankingattack" in title_prof && m_leaderboard.isAvailable() ) {

    m_config = ::util_load_psb_get_by_instance( conv_path(CONFIG_TITLE_LEADERBOARDS_PATH) );
    result = m_leaderboard.init( m_config );
    if (result) {
      print("\n\tRANKING開始\n\n");
    }
    printf("RankingManagerBase::init result=%s\n", result);
  }
  else {
    printf("Ranking Attack is not supported! (current config=%s leaderboard support=%s\n", "rankingattack" in title_prof ? title_prof["rankingattack"] : null, m_leaderboard.isAvailable());
  }

  return result ? RankingManagerInitResult.SUCCESS : RankingManagerInitResult.NOT_SIGN_IN;
}

// 終了
// @return なし
function RankingManagerBase::exit()
{
  if ( m_leaderboard.getInitialized() ) {
    m_leaderboard.exit();
    print("\n\tRankingManagerBase::exit RANKING終了\n\n");
  }
}

// 初期化ずみか
// @return boolean
function RankingManagerBase::isInitialized()
{
  return m_leaderboard && m_leaderboard.getInitialized();
}

// スコアを登録
// @return integer: 0:成功 それ以外:失敗、エラーコード
function RankingManagerBase::recordEntry(_boardIdArray, _entryInfo, _entryId)
{
  if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() )
    return -1;

  local result = this._recordEntryBody(_boardIdArray, _entryInfo, _entryId);
  if ( !this.isSucceeded(result) ) {
    printf("Record entry error, result=%s\n", result);
  }

  return result;
}

// スコアを取得
// @return integer: 0:成功したがエントリーがなかった それ以外:失敗、エラーコード
//         array:   成功、RankingEntry配列
function RankingManagerBase::readEntry(_boardId, _playerFilter, _startNo, _num)
{
  if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() )
    return -1;

  local result = 0;
  
  m_total_num = [];
  switch (_playerFilter) {
  case "mine":
    m_leaderboard.startReadMyRanking(_boardId);
    result = this._readEntry();
    break;

  case "friend":
    m_leaderboard.startReadFriendsRanking(_boardId);
    result = this._readEntry();
    if (typeof result == "array") {
      for (local boardNo = 0; boardNo < result.len(); boardNo++) {
        if (typeof result[boardNo] == "array") {
          result[boardNo].sort(friend_ranking_sort_func);
        }
      }
    }
    break;

  default:
    m_leaderboard.startReadRanking(_boardId, _startNo, _num);
    result = this._readEntry();
    break;
  }

  return result;
}

// スコアの添付データを取得
// @return integer: 0:成功 それ以外:失敗、エラーコード
function RankingManagerBase::readAttachmentData(_boardId, _entryInfo, _get_struct)
{
  if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() )
    return -1;

  m_leaderboard.startDownloadAttachmentData(_entryInfo.m_entry_index, _get_struct);
  local result;
  do {
    result = m_leaderboard.getDownloadResult();
    if ( null != result && (typeof result) == "integer" && result < 0)
      printf("checkGetScoreData result=0x%08x\n", result);
    wait(0);
  } while ( null == result );

  return result;
}

// プレイヤーの情報をシステム表示
// @return integer: 0:成功 それ以外:失敗、エラーコード
function RankingManagerBase::showPlayerProperty(_entryInfo)
{
  if ( RankingManagerInitResult.SUCCESS != this.checkNetworkInitialized() )
    return -1;

  local result = m_leaderboard.showPlayerProfile(_entryInfo.m_entry_index);
  if ( result ) {
    do {
      result = m_leaderboard.getShowPlayerProfileResult();

      wait(0);
    } while ( null == result);

    return result;
  }
  else 
    return 0;
}

// 上記関数群の返り値(エラーコード)から成功判定する関数
function RankingManagerBase::isSucceeded(_result)
{
  local result_type = typeof _result;
  if ( result_type == "integer" ) {
    return _result >= 0;
  }
  else if ( result_type == "bool" ) {
    return _result;
  }
  else {
    return true;
  }
}

// ランキング全体のエントリー数を取得
// @return integer: エントリー数 
function RankingManagerBase::getTotalEntryNum(_boardId = 0)
{
  return m_total_num[_boardId];
}

// ----

function RankingManagerBase::_recordEntryBody(_boardIdArray, _entryInfo, _entryId)
{
  if (System.getSpec() == "nx") {
    local result = 0;
    for (local no = 0; no < _boardIdArray.len(); no++) {
      printf(">>>>>>> _recordEntryBody : no check %d, %d, %s\n", no, _entryId, _boardIdArray[no]);
      result = this._recordScoreData(_boardIdArray[no], _entryInfo);
//-2は更新しなかったとき
      if (System.getSpec() == "nx" && result == -2) {
        printf(">>>>>>> _recordEntryBody : not updated %d\n", no);
        result = 0;
      }
      if ( !this.isSucceeded(result) ) break;
    }
    return result;
  }


  local result = this._recordScore(_boardIdArray, _entryInfo);
  foreach (_n in _boardIdArray) printf(">>>>>>> bord array id : %s\n", _n);
  if ( (typeof result == "array") ) {
    local result_score = result;
    printf("record score length : %d\n", result_score.len());
    result = 0;
    for (local no = 0; no < result_score.len(); no++) {
      printf(">>>>>>> _recordEntryBody : update check %d\n", no);
      if ( result_score[no][0]["uploadable"] ) {
        printf(">>>>>>> _recordEntryBody : no check %d, %d, %s\n", no, _entryId, _boardIdArray[no]);
        result = this._recordScoreData(_boardIdArray[no], _entryInfo);
        if ( !this.isSucceeded(result) ) break;
      }
    }
  }
  return result;
}

function friend_ranking_sort_func(_a, _b)
{
  if (_a.m_ranking_no > _b.m_ranking_no)
    return 1;
  else if (_a.m_ranking_no < _b.m_ranking_no)
    return -1;
  else
    return 0;
}

function RankingManagerBase::_recordScore(_boardIdArray, _entryInfo)
{
  local score     = _entryInfo.m_score;
  local data      = _entryInfo.m_attachment_data;
  local columns   = _entryInfo.m_columns;
  printf("recordScore entryScore=%d (%s)", score, data);
  foreach (idx, val in columns) {
    printf(" [%s]=%s", idx, val); 
  }
  printf("\n");
  m_leaderboard.startRecordRanking(_boardIdArray, score, data, columns);
  
  local result;
  do {
    result = m_leaderboard.getRecordRankingResult();
    if ( null != result ) {
      if ( (typeof result) == "integer" ) 
        printf("RecordScore result=0x%08x\n", result);
      break;
    }
    wait(0);
  } while ( null == result );

  return result;
}

function RankingManagerBase::_recordScoreData(_boardId, _entryInfo)
{
  local score = _entryInfo.m_score;
  local data  = _entryInfo.m_attachment_data;

//NXはスコア登録とリプレイアップロードを同時に行うため、付帯情報をつける
  if (System.getSpec() == "nx") {
    local columns   = _entryInfo.m_columns;
    m_leaderboard.startRecordAttachmentData(_boardId.tostring(), score, data, columns);
  } else {
    m_leaderboard.startRecordAttachmentData(_boardId.tostring(), score, data);
  }
 
  printf("recordScoreData board=%s entryScore=%d attachmentData=%s\n", _boardId, score, data);

  local result;
  do {
    result = m_leaderboard.getRecordAttachmentDataResult();
    if ( null != result && (typeof result) == "integer" ) {
      printf("RecordScoreData result=0x%08x\n", result);
      break;
    }
    wait(0);
  } while ( null == result );

  return result;
}

function RankingManagerBase::_readEntry()
{
  local result;
  do {
    result = m_leaderboard.getReadResult();
    if ( null != result && (typeof result) == "integer" ) {
      printf("checkGetRanking result=0x%08x\n", result);

//NX 登録がない場合エラーとなるので、空の配列を作って返す
      if (System.getSpec() == "nx" && result == 0x80670005) {
        result = [[]];
      }
    }

    wait(0);
  } while ( null == result );

  if ( (typeof result) != "integer" ) {
    local info = [];
    local board_num = result.len();
    for (local boardNo = 0; boardNo < board_num; boardNo++) {
      local result_entries = result[boardNo];
      local entryNum = result_entries.len();
      m_total_num.append(0);
      if ( 0 < entryNum ) {
        local list = [];
        for (local entryNo = 0; entryNo < entryNum; entryNo++) {
          if ( result_entries[entryNo] ) {
            local entry = RankingEntry();
            m_total_num[boardNo] = entry.set_from_result( result_entries[entryNo] );
            if (entry.m_ranking_no != 0) { // ランクインしていないエントリはスキップする
              list.append( entry );
            }
          }
        }
        info.append( list );
      }
      else {
        info.append( null );
      }
    }
    return info;
  }
  else {
    ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
  }

return result;
}
