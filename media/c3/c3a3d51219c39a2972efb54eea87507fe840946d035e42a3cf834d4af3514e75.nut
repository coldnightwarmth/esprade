//----------------------------------------------------------------------
// ランキングビュワー
//----------------------------------------------------------------------

// ----

class RankingViewerBase {

  m_itemKey         = null;
  m_menu_level      = null;
  m_menu_back       = null;
  m_emu_task        = null;
  m_motionRsc       = null;
  m_motionPath      = null;
  m_fontPath        = null;
  m_layerFolder     = null;
  m_layerBase       = null;
  m_layerOverrap    = null;
  m_title_ctrl      = null;
  m_mode_ranking    = null;

  function init() {};

  function exit() {};

  function poll() {};

  function sys_initialize() {
    local title_prof = ::get_current_title_prof();

    m_itemKey = 0;
    m_menu_level = 0;
    m_menu_back = -1;

    // モーション関連の初期化
    m_motionRsc = Resource();
    m_fontPath = conv_path(MENU_MULTI_FONT_PATH);
    if ("ui_ranking_font" in title_prof) {
      m_fontPath = conv_path(title_prof["ui_ranking_font"]);
    }
    if ("ui_ranking_motion" in title_prof) {
      m_motionPath = conv_path(title_prof["ui_ranking_motion"]);
      m_motionRsc.load(m_motionPath, m_fontPath);
      while (m_motionRsc.loading)
        wait(0);
    }

    m_layerBase = ScaledLayer(util_get_menu_layerFolder());

    m_layerBase.registerMotionResource(::g_common_ui_rsc);
    if (m_motionPath) m_layerBase.registerMotionResource(m_motionRsc.find(m_motionPath));
  	m_layerBase.priority = -1;
    m_layerBase.smoothing = false;

    m_layerOverrap = ScaledLayer(util_get_menu_layerFolder());

    m_layerOverrap.registerMotionResource(::g_common_ui_rsc);
    if (m_motionPath) m_layerOverrap.registerMotionResource(m_motionRsc.find(m_motionPath));
  	m_layerOverrap.priority = 0;
    m_layerOverrap.smoothing = false;

    this.init();

    return true;
  }

  function sys_mainloop() {
    local ret = false;

    while (true) {
      ret = this.poll();
      wait(0);
      if (m_menu_level < 0)
        break;
    }
    this.exit();

//ランキングからぬけたとき

//ランキング開始時のみInitの場合ここではinitしない
    local _title_prof = ::get_current_title_prof();
    if (!("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) &&
        !ret && m_title_ctrl) {
      // ランキング状態を元に戻す
      initRanking(m_title_ctrl, false, m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode")]);
    }

    return ret; // リプレイ再生で抜ける場合は true を返す
  }

}


// ----
//
// ビュワースクリプトロード
//
function load_rankingviewer_script() {
  local title_prof = ::get_current_title_prof();
  if (("rankingattack" in title_prof) &&
      ("ui_ranking_script" in title_prof)) {
    ::util_load_script(conv_path(title_prof["ui_ranking_script"]));
  }
}

// ----
//
// ランキングビュワー
//
function mode_rankingviewer(_emu_task) {
  local ret = false;

  local _viewer = RankingViewer(_emu_task);
  if (_viewer) {
    _viewer.sys_initialize();
    ret = _viewer.sys_mainloop();
  }

  ::g_replay_end_bypass = false;

  return ret;
}


// ----
//
// ランキングの再登録
//
function try_register_ranking(_title_control) {
  if (!_title_control) return;
  if (!::g_NetworkIsEnable) return;

  local _list = [];
  local _max = getLocalRankOffset() * (GameMode.CUSTOM + 1); // ローカルランキングはCUSTOMまで

  // フィーバロンではモード数が違う
  if (::util_is_feveron()) {
    _max = getLocalRankOffset() * 8; // ローカルランキングはCUSTOM_TIMEATTACKまで
  }

  if (::util_is_ketsui()) {
//ノーマル以外のスタイルでは再登録を行いません
    local _style = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("Style");
    if (_style != 0) {
//      local _mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
//      printf("_style = %d _mode = %d\n\n",_style,_mode);
      return;
    }
    _max = getLocalRankOffset() * (GameMode.ETC + 1 + 2); // ローカルランキング最大7
//妙に怪しいコード
  }
  if (::util_is_esprade()) {
//ノーマル以外のスタイルでは再登録を行いません
    local _style = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("Style");
    if (_style != 0) return;
  }

  for (local _n = 0; _n < _max; _n++) {
    local _ext = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_extra(_n);
    if (_ext & REPLAY_FLAG_NOREGIST)
      _list.append(_n);
  }
  printf("try_register_ranking : not regist length %d\n", _list.len());

  if (_list.len() > 0) {
    local _dialog = MotionDialogInfo();
    _dialog.init(DIALOG_INFO_LEADERBOARD_UPLOAD, DIALOG_INFO_CAUTION_YES);
    _dialog.direct_open();
    wait(30); // エラーのためにちょっと見せる

//NXにUGC制限はない
  if (System.getSpec() == "ps4") {
    if (::ugc_error_dialog()) {
      _dialog.close();
      _dialog = null;

//サインインしていてUGC制限がかかっている場合
      local _net = NetworkModule(null);
      if (ranking_is_network_ok_with_sign_in() && _net.getUgcRestricted()) {
        foreach (_n in _list) {
// 未登録フラグを落として再設定
          local _ext = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_extra(_n);
          _ext = _ext & (~REPLAY_FLAG_NOREGIST);
          ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).set_extra(_n, _ext);
        }
// データが変わったのでセーブ
        ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_RANKING);
        if (::g_systemdata.IsRequestedAutosave()) {
          ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
        }
      }

      return;
    }
  } else {//not PS4 現状 NX UGC制限がない環境はオンライン状態チェックだけでいい
    if (!(ranking_is_network_ok_with_sign_in())) {
      ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
      ::g_network_status = NETWORK_STATUS_NETERR;
      wait(0);
      return;
    }
  }

    local _title_prof = ::get_current_title_prof();

//ランキング開始時のみInit
    if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {
//g_network_status のために、checkNetwork
      if (::g_network_status != NETWORK_STATUS_SIGNIN) {
        ::checkNetwork(m_title_ctrl, m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[RANKING_MODE_CUSTOM], LEADERBOARD_PLAYER_FILTER_ALL, false);
      }
    }

    if (::g_network_status != NETWORK_STATUS_SIGNIN) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
      return;
    }

    local _mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
    local _uploaded = true;
    foreach (_n in _list) {
      printf(">>> unregisterd score %d : %d\n", _n, ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_score(_n));
      _title_control.m_replay_score   = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_score(_n);
      _title_control.m_replay_char    = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_chara(_n);
      _title_control.m_replay_stage   = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_stage(_n);
      _title_control.m_replay_extra   = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_extra(_n);
      _title_control.m_replay_date    = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_date(_n);
      if ("m_replay_soldier" in _title_control) _title_control.m_replay_soldier = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_soldier(_n);
      if ("m_replay_bit" in _title_control) _title_control.m_replay_bit = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_bit(_n);

      if (::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_replay(_n) >= 0) {
        // 現状はリプレイが存在しなければ登録しない
        local _replay       = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_replay(_n);
        local _replay_idx   = _replay % REPLAY_SEGMENT_SIZE;   // バンク内のインデックスに変換
        local _seg_num      = getReplaySegmentId(_replay);
        local _seg_type     = ::get_replay_segment(_seg_num);
        local _struct       = null;
        local _struct_array = null;
        local _struct_src   = null;
        local _struct_dst   = null;
        _struct       = get_backup_struct(_seg_type)["root"];
        _struct_array = _struct["_00_replay_data"];
        _struct_src   = _struct_array[_replay_idx];
        if (_replay > 0 &&
            _struct_src._00_header._00_version &&
            _struct_src._01_added_value._11_score   == _title_control.m_replay_score &&
            _struct_src._01_added_value._12_char_id == _title_control.m_replay_char &&
            _struct_src._01_added_value._15_date    == ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_date(_n).tostring()) {
          _struct       = get_backup_struct(BackupSegmentTypes.EMU_REPLAY1)["root"];
          _struct_array = _struct["_00_replay_data"];
          _struct_dst   = _struct_array[BACKUP_REPLAY_TEMP];
          BinaryUtil.CopyStructValue(_struct_dst, _struct_src);
          printf("copy replay struct <%d / %d> <%d / %d>\n", _struct_src._01_added_value._11_score, _struct_src._01_added_value._12_char_id, _struct_dst._01_added_value._11_score, _struct_dst._01_added_value._12_char_id);
          local _ship = getShipType(_title_control);
          local _rmode = getRankBoardId(_n);

//ランキングで初めてINITする場合強制INIT
          if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {
//引数の意味が逆、//falseで強制初期化
            initRanking(_title_control, false, _title_control.TYPE_MODE_ARRAY_DEFAULT[_rmode]);
          } else {
            if (_mode != _rmode || ::util_is_ketsui()) {//ケツイは強制的にinitRnking
              initRanking(_title_control, true, _title_control.TYPE_MODE_ARRAY_DEFAULT[_rmode]);
              _mode = _rmode;
            }
          }
          _uploaded = g_ranking_ctrl.registRankingAttackHighscore(_title_control.m_replay_score, _ship, false);
        } else {
          printf(">>>>>>> not registerd (info : not replay data)\n"); 
        }
      } else {
        // リプレイがなかったのでアップロードしない代わりに更新したとして扱う
        _uploaded = true;
      }
      if (_uploaded) {
        // 未登録フラグを落として再設定
        local _ext = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_extra(_n);
        _ext = _ext & (~REPLAY_FLAG_NOREGIST);
        ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).set_extra(_n, _ext);
      } else {
        break;
      }
    }
    _dialog.close();
    _dialog = null;

    // アップロードできなかったときは何らかのエラー
    if (!_uploaded) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
    }

    // データが変わったのでセーブ
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_RANKING);
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
    }

//戻さないようにする必要は特にない
    // 今と違うモードのランキングを登録したら元に戻す
    if (_mode != ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode")) {
      initRanking(_title_control, true, _title_control.TYPE_MODE_ARRAY_DEFAULT[::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode")]);
    }
  }
}

// ランキングボードIDを取得
function getRankBoardId(_n) {
  local _rmode = _n / getLocalRankOffset();

  // フィーバロンは変換が必要
  if (::util_is_feveron()) {
    local _mode_conv = [ 0, 2, 4, 6, 1, 3, 5, 7 ];
    _rmode = _mode_conv[_rmode];  //
  }

  return _rmode;
}

// 各ゲームごとの自機タイプ（番号）を取得 (1から始まる)
function getShipType(_title_control) {
  local _ship = 0;

  // ガレッガ
  if (::util_is_garegga()) {
    _ship = ((_title_control.m_replay_char >> 4) & 0x07) + 1;
  } else

  // フィーバロン
  if (::util_is_feveron()) {
    _ship = (((_title_control.m_replay_char >> 8) & 0x07) % 4) + 1;
  } else

  // 魔法
  if (::util_is_mahodss()) {
    local _id = -1;
    if (_title_control.m_replay_char < 4) {
      _id = _title_control.m_replay_char;
    } else {
      // キャラ番号が4以上の場合はDualモードなので変換する必要がある
      local _list = [
        [ 30,  4,  5,  6, ],
        [  7, 30,  8,  9, ],
        [ 10, 11, 30, 12, ],
        [ 13, 14, 15, 30, ],
      ];
      foreach (i, team in _list) {
        foreach (member in team) {
          if (_title_control.m_replay_char == member) {
            _id = i;
            break;
          }
        }
        if (_id >= 0) break;
      }
    }
    _ship = _id + 1;
  } else {
    _ship = _title_control.getShipTypeForRankingRegist();
  }

  return _ship
}

