// インタフェースはspec間共通

class RankingCtrl {

  m_ranking_manager     = null;
  m_play_replay         = null;
  m_type_filter_array   = null;
  m_is_permitted_upload = null;
  m_rankingattack_kind  = null;
  m_hiscore             = null;
  m_hiscore_overall     = null;

  function constructor(_manager) {
    printf("RankingCtrl : constructor.\n");

    m_ranking_manager = _manager;
  }

  function exit() {
    printf("RankingCtrl : exit.\n");
  }

  // ランキング用ハイスコア初期化
  //
  function initRankingAttackHighscore(_filter_array, _attack_kind, _player_filter = LEADERBOARD_PLAYER_FILTER_MINE) {
    local success = true;
    local spec = System.getSpec();

    if (!m_ranking_manager) return success;

    {
      printf(">>>>>>> init highscore : %s\n", _attack_kind);
      m_play_replay = false;
      m_type_filter_array = _filter_array;
      m_rankingattack_kind = _attack_kind;
    }

    // ※ 現状登録処理はPS4とNX
    if (spec == "ps4" || spec == "nx") {
      if (!m_play_replay) {
        m_hiscore = {};
        m_hiscore_overall = {};
        foreach (val in m_type_filter_array) {
          m_hiscore[val]         <- null;
          m_hiscore_overall[val] <- null;
        }
        if (false) {  // 不要とする
          m_is_permitted_upload = m_ranking_manager.isPermittedUpload();  // トライアル中にサインアウトした場合に備えて、保存しておく
          if (m_is_permitted_upload) {
            if (mode_ranking_is_enable_access_ranking()) {
              local boardTable = [];
              local rankingattack_kind_overall = null;
              foreach (val in m_type_filter_array) {
                boardTable.append(get_rankingattack_board_ranking_id(m_rankingattack_kind, val).tostring());
                if (has_rankingattack_kind_overall_sub(m_rankingattack_kind)) {
                  // 総合のサブ種別があれば、サブ種別総合ランキングからも取得する
                  rankingattack_kind_overall = _get_rankingattack_kind_overall_sub_kind(m_rankingattack_kind);
                  boardTable.append(get_rankingattack_board_ranking_id(rankingattack_kind_overall, val).tostring());
                }
              }
              ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
              local entry_info = m_ranking_manager.readEntry(boardTable, _player_filter, 1, 1);
              ::g_menu_nowloading.close();
              local boardNo = 0;
              local entryIndex = 0;
              if (m_ranking_manager.isSucceeded(entry_info)) {
                foreach (val in m_type_filter_array) {
                  local entry = entry_info[boardNo++];
                  if (typeof entry == "array" && 0 < entry.len())
                    m_hiscore[val] = entry[entryIndex].m_score;
                  printf("hiscore        [%-7s]=%s\n", val, m_hiscore[val]);
                  if (has_rankingattack_kind_overall_sub(m_rankingattack_kind)) {
                    local entry = entry_info[boardNo++];
                    if (typeof entry == "array" && 0 < entry.len())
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
        }
      }
    }

    return success;
  }

  // ランキング用ハイスコア登録
  //
  function registRankingAttackHighscore(_score, _filter_id, _attr = true) {
    local uploaded = true;
    local spec = System.getSpec();

    if (!m_ranking_manager) return uploaded;

    // ※ 現状登録処理はPS4とNX
    if (spec == "ps4" || spec == "nx") {
      local result = _is_updated_hiscore(m_hiscore, _score, _filter_id);
      local _title_control = ::g_emu_task.getStandaloneControl();
      local _mode     = 0;
      local _score    = 0;
      local _char_id  = 0;
      local _stage    = 0;
      local _extra    = 0;
      local _date     = "";
      local _psnid    = "";
      local _add_data = [];

      _mode    = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
      _score   = _title_control.m_replay_score;
      _char_id = _title_control.m_replay_char;
      _stage   = _title_control.m_replay_stage;
      _extra   = _title_control.m_replay_extra;
      _date    = _title_control.m_replay_date;
      _psnid   = _title_control.m_replay_psnid;

      if (::isUseAccountID() == true) {
        _add_data.append(_title_control.m_replay_account_h);
        _add_data.append(_title_control.m_replay_account_l);
      }

      if (_attr) {
        ::set_replay_data_header(BackupGameMode.NORMAL, null, _mode, _score, _char_id, _stage, _extra, _date, _psnid, true, _add_data);
      }

      if (result.updated || result.first_success) {
        do {
          local signining = (RankingManagerInitResult.SUCCESS == m_ranking_manager.checkNetworkInitialized());
          if (signining && _upload_score_and_replay(_title_control, _score, _filter_id)) {
            break;
          }
          else {
            uploaded = false;
            break;
          }
        } while (1);
      }
    }

    return uploaded;
  }

  // ランキング一覧取得
  //
  function getRankingAttackHighscore(_title_control, _start = 1, _cnt = 10, _kind = null, _filter_id = LEADERBOARD_PLAYER_FILTER_ALL) {
    local boardTable = [];

    if (!_kind) _kind = m_rankingattack_kind;

    if (::g_network_status != NETWORK_STATUS_SIGNIN) {
      ::checkNetwork(_title_control, _kind, _filter_id, false);
      if (::g_network_status != NETWORK_STATUS_SIGNIN) {
        return null;
      }
    }

    foreach (val in m_type_filter_array) {
      boardTable.append(get_rankingattack_board_ranking_id(_kind, val).tostring());
    }

    ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
    local entry_info = m_ranking_manager.readEntry(boardTable, _filter_id, _start, _cnt);
    ::g_menu_nowloading.close();
    if (m_ranking_manager.isSucceeded(entry_info))
      return entry_info;

    return null;
  }

  // 指定したボードのランキング一覧取得
  //
  function getRankingAttackHighscoreBoard(_title_control, _start = 1, _cnt = 10, _kind = null, _filter_id = LEADERBOARD_PLAYER_FILTER_ALL, _board_id = 0) {
    local boardTable = [];

    if (!_kind) _kind = m_rankingattack_kind;

    foreach (val in m_type_filter_array) {
      local _id = get_rankingattack_board_ranking_id(_kind, val);
      if (_board_id == _id) {
        boardTable.append(_id.tostring());
      }
    }

    ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
    local entry_info = m_ranking_manager.readEntry(boardTable, _filter_id, _start, _cnt);
    ::g_menu_nowloading.close();
    if (m_ranking_manager.isSucceeded(entry_info)) {
      printf("\t>>> m_ranking_manager.isSucceeded\n");
      return entry_info;
    }

    return null;
  }

  // ランキング用デバッグ関連
  //
  function debugRankingGetList() {
    return;

    local boardTable = [];

    foreach (val in m_type_filter_array)
      boardTable.append(get_rankingattack_board_ranking_id(m_rankingattack_kind, val).tostring());

    ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
//    local entry_info = m_ranking_manager.readEntry(boardTable, LEADERBOARD_PLAYER_FILTER_ALL, 1, 10);  // とりあえず最初から10件分
    local entry_info = m_ranking_manager.readEntry(boardTable, LEADERBOARD_PLAYER_FILTER_MINE, 1, 10);  // とりあえず最初から10件分
    ::g_menu_nowloading.close();
    if (m_ranking_manager.isSucceeded(entry_info)) {
      foreach (_no, _entry in entry_info) {
        if (typeof _entry == "array" && 0 < _entry.len()) {
          foreach (_e in _entry) {
            printf("ranking(%2d) %8d : %s\n", _no, _e.m_score, _e.m_player_name);
          }
        }
      }
    }
  }

  // ランキング添付データ取得
  function download_replay_get_data(_ranking_id, _entry_info) {
    local _result = null;

    // ダウンロード用の構造体を生成
    local _replay_path = conv_path(STRUCT_REPLAY_PATH);
    local _rsc = Resource();
    _rsc.load(_replay_path);
    while (_rsc.loading)
      wait(0);

    local _dialog = AutosaveWaitDialog("NoticeMsg__RANKING_LEADER_BOARD_DOWNLOADING_REPLAY");
    _dialog.Start(true);
    local _struct_src = Struct(_rsc.find(_replay_path));
    _struct_src.clear();
    local _read_result = m_ranking_manager.readAttachmentData(_ranking_id, _entry_info, _struct_src);
    _dialog.WaitEnd();
    _dialog = null;

    if (_read_result) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
    } else {
      _result = _struct_src;

//XXX isshiki 内容表示テスト
//      foreach (_n, _data in _struct_src.root._01_setting_game._00_settings) {
//        printf("src attr %02d: %d\n", _n, _data);
//      }
//      local _data = _result.root;
//      printf(">>>>>>> download replay data %d: %d / %d /", _data._00_header._00_version, _data._01_added_value._11_score, _data._01_added_value._12_char_id);
//      printf(" %02x:%02x:%02x:%02x\n", _data._50_data[0] & 0xFF, _data._50_data[1] & 0xFF, _data._50_data[2] & 0xFF, _data._50_data[3] & 0xFF);
    }

    return _result;
  }

  // トライアル中のランキング機能を使用可能か
  function mode_ranking_is_enable_access_ranking() {
    return !::util_is_trial_version();
  }

  // アタック種別と時間種別からランキングボードのIDを取得
  function get_rankingattack_board_ranking_id(_rankingattack_kind, _type_filter) {
    local kind_config = _get_rankingattack_kind_config(_rankingattack_kind);
    local ranking_board_info = kind_config.ranking_board_info[_type_filter];
    if (typeof ranking_board_info == "table" && "id" in ranking_board_info)
      return ranking_board_info[ "id" ];
    else
      return ranking_board_info;
  }

  function _get_rankingattack_kind_config(_rankingattack_kind) {
    local title_rankingattack_config = _get_rankingattack_config();
    if (typeof _rankingattack_kind == "table") {
      local kind     = _rankingattack_kind["kind"];
      local kind_sub = _rankingattack_kind["kind_sub"];
      return title_rankingattack_config.kind[kind].kind[kind_sub];
    }
    else
      return title_rankingattack_config.kind[_rankingattack_kind];
  }

  function _get_rankingattack_config() {
    local title_prof = ::get_current_title_prof();
    if ("rankingattack" in title_prof) {
      return title_prof[ "rankingattack" ];
    }
    else {
      return null;
    }
  }

  // 総合のサブ種別があるか
  function has_rankingattack_kind_overall_sub(_rankingattack_kind) {
    if (typeof _rankingattack_kind == "table") 
      return _has_rankingattack_kind_overall_sub(_rankingattack_kind["kind"]);
    else
      return _has_rankingattack_kind_overall_sub(_rankingattack_kind);
  }

  function _has_rankingattack_kind_overall_sub(_kind) {
    if (_has_rankingattack_kind_sub(_kind)) {
      local title_rankingattack_config = _get_rankingattack_config();
      foreach (key,val in title_rankingattack_config.kind[_kind]["layout"]) {
        if (val == LEADERBOARD_KIND_OVERALL) {
          return true;
        }
      }
    }
    return false;
  }

  function _has_rankingattack_kind_sub(_kind) {
    local title_rankingattack_config = _get_rankingattack_config();
    return ((_kind in title_rankingattack_config.kind) && ("layout" in title_rankingattack_config.kind[_kind]));
  }

  function _get_rankingattack_kind_overall_sub_kind(_rankingattack_kind) {
    local kind = get_rankingattack_kind_kind(_rankingattack_kind);
    local rankingattack_kind = get_rankingattack_kind(kind, LEADERBOARD_KIND_OVERALL); // サブ種別の総合ランキングから取得
    return rankingattack_kind;
  }

  // アタック種別を取得
  function get_rankingattack_kind(_kind, _kind_sub) {
    if (has_rankingattack_kind_sub(_kind)) {
      local result = {};
      result["kind"]     <- _kind;
      result["kind_sub"] <- _kind_sub;
      return result;
    }
    else 
      return _kind;
  }

  // アタック種別を取得
  function get_rankingattack_kind_kind(_rankingattack_kind) {
    if (typeof _rankingattack_kind == "table")
      return _rankingattack_kind["kind"];
    else
      return _rankingattack_kind;
  }

  // サブ種別があるか
  function has_rankingattack_kind_sub(_rankingattack_kind) {
    if (typeof _rankingattack_kind == "table") 
      return _has_rankingattack_kind_sub(_rankingattack_kind["kind"]);
    else
      return _has_rankingattack_kind_sub(_rankingattack_kind);
  }

  function _is_updated_hiscore(_hiscore_table, _score, _type_id) {
    local updated       = false;
    local first_success = false;

    for (local no = 0; no < m_type_filter_array.len(); no++) {
      if (no == 0 || no == _type_id) {
        local type_filter = m_type_filter_array[no];
        local result = _is_updated_hiscore_one(_hiscore_table, _score, type_filter);
        if ( result.first_success ) {
          printf("first:   filter=%-10s score=%s hiscore=%s\n", type_filter, _score, _hiscore_table[type_filter]);
          first_success = true;
        }
        else if ( result.updated ) {
          printf("updated: filter=%-10s score=%s hiscore=%s\n", type_filter, _score, _hiscore_table[type_filter]);
          updated = true;
          break;
        }
      }
    }

    return { updated = updated, first_success = first_success };
  }

  function _is_updated_hiscore_one(_hiscore_table, _score, _type_filter) {
    local updated       = false;
    local first_success = false;
    local hiscore       = _hiscore_table[_type_filter];
    if ( hiscore == null ) {
      first_success = true;
    }
    else if (_score > hiscore) {
      updated = true;
    }
    return { updated = updated, first_success = first_success };
  }

  function _upload_score_and_replay(_title_control, _score, _type_id) {
    local boardIdArray = [];
    local kind_sub_index = null;
    _append_upload_board_array(m_rankingattack_kind, m_hiscore, _score, _type_id, boardIdArray);
    if (has_rankingattack_kind_overall_sub(m_rankingattack_kind)) {
      // 総合のサブ種別があれば、サブ種別総合ランキングへのエントリーも追加を試みる
      local rankingattack_kind = _get_rankingattack_kind_overall_sub_kind(m_rankingattack_kind);
      _append_upload_board_array(rankingattack_kind, m_hiscore_overall, _score, _type_id, boardIdArray);
      kind_sub_index = get_rankingattack_kind_index_sub(m_rankingattack_kind);
    }

    // アップロード用の構造体を生成
    local _replay_path = conv_path(STRUCT_REPLAY_PATH);
    local _rsc = Resource();
    _rsc.load(_replay_path);
    while (_rsc.loading)
      wait(0);
    local _struct_dst = Struct(_rsc.find(_replay_path));
    _struct_dst.clear();

    // オリジナルのリプレイを取得
    local _struct = ::get_backup_struct(BackupSegmentTypes.EMU_REPLAY1)["root"];
    local _struct_array = _struct["_00_replay_data"];
    local _struct_src = _struct_array[BACKUP_REPLAY_TEMP];

    // 
    BinaryUtil.CopyStructValue(_struct_dst.root, _struct_src);

    local entry = RankingEntry();
    entry.m_score           = _score;
    entry.m_attachment_data = _struct_dst;

    if (kind_sub_index != null) {
      entry.m_columns[ LEADERBOARD_COLUMN_ID_SUB_KIND ] <- kind_sub_index;
    }
    if (_title_control)
      _title_control.append_leaderboard_extended_columns(m_rankingattack_kind, _score, kind_sub_index, entry.m_columns);

    local result = m_ranking_manager.recordEntry(boardIdArray, entry, _type_id);
    return m_ranking_manager.isSucceeded(result);
  }

  function _append_upload_board_array(_rankingattack_kind, _hiscore_table, _score, _type_id, _boardIdArray) {
    for (local no = 0; no < m_type_filter_array.len(); no++) {
      if (no == 0 || no == _type_id) {
        local type_filter = m_type_filter_array[no];
        local result = _is_updated_hiscore_one(_hiscore_table, _score, type_filter);
        if (result.updated || result.first_success) {
          local ranking_id = get_rankingattack_board_ranking_id(_rankingattack_kind, type_filter);
          _boardIdArray.append(ranking_id.tostring());
        }
      }
    }
  }

  function _confirm_retry_upload() {
    local resKey = ::select_dialog("Yes", m_config["param_confirm_retry_record_score"], "Yes", true, false);
    return resKey == "Yes";
  }

}
