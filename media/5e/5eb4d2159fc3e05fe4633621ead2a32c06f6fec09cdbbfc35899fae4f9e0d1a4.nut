//----------------------------------------------------------------------
// リプレイビュワー
//----------------------------------------------------------------------

// ----

const REPLAY_TAB_MINE = 0;
const REPLAY_TAB_DOWN = 1;
const REPLAY_TAB_MAX  = 2;

const REPLAY_LEVEL_FILTER = 0;
const REPLAY_LEVEL_LIST   = 1;

const REPLAY_RECORD_MAX = 100;
//const REPLAY_RECORD_MAX = 5;
const REPLAY_LIST_MAX   = 10;
const REPLAY_FILTER_MAX = 5;

const REPLAY_NUM_GRAY = 10;
const REPLAY_NUM_NONE = 11;

const REPLAY_PAGE_L2R2 = 0;
const REPLAY_PAGE_R2   = 1;
const REPLAY_PAGE_L2   = 2;
const REPLAY_PAGE_NONE = 3;

const REPLAY_PAGE_UP   = 0x01;
const REPLAY_PAGE_DOWN = 0x02;

const REPLAY_SORT_DATE  = 0;
const REPLAY_SORT_SCORE = 1;
const REPLAY_SORT_NONE  = 2;

const REPLAY_FILTER_TAB_MINE = 0;
const REPLAY_FILTER_TAB_DOWN = 1;

class ReplayViewerBase {

  m_viewer_mode    = null;
  m_replay_array   = null;
  m_update_segment = null;
  m_menu_level     = null;
  m_menu_back      = null;
  m_motionRsc      = null;
  m_motionPath     = null;
  m_fontPath       = null;
  m_layerFolder    = null;
  m_layerBase      = null;
  m_layerOverrap   = null;
  m_auto_save      = null;
  m_is_change      = null;

  function init() {};

  function exit() {};

  function poll() {};

  function sys_initialize() {
    local title_prof = ::get_current_title_prof();

    m_menu_level = 0;
    m_menu_back = -1;

    // モーション関連の初期化
    m_motionRsc = Resource();
    m_fontPath = conv_path(MENU_MULTI_FONT_PATH);
    if ("ui_ranking_font" in title_prof) {
      m_fontPath = conv_path(title_prof["ui_replay_font"]);
    }
    if ("ui_replay_motion" in title_prof) {
      m_motionPath = conv_path(title_prof["ui_replay_motion"]);
      m_motionRsc.load(m_motionPath, m_fontPath);
      while (m_motionRsc.loading)
        wait(0);
    }

    //　メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = ScaledLayer(util_get_menu_layerFolder());

    m_layerBase.registerMotionResource(::g_common_ui_rsc);
    if (m_motionPath) m_layerBase.registerMotionResource(m_motionRsc.find(m_motionPath));
  	m_layerBase.priority = -1;
    m_layerBase.smoothing = false;

    //　スケールドレイヤーにすることで、解像度対応されるはずです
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

    return ret; // リプレイ再生で抜ける場合は true を返す
  }

}


// ----
//
// ビュワースクリプトロード
//
function load_replayviewer_script() {
  local title_prof = ::get_current_title_prof();
  if ("ui_replay_script" in title_prof)
    ::util_load_script(conv_path(title_prof["ui_replay_script"]));
}

// ----
//
// リプレイビュワー
//

function mode_replayviewer(_mode) {
  local ret = false;

  local _viewer = ReplayViewer(_mode);
  if (_viewer) {
    _viewer.sys_initialize();
    ret = _viewer.sys_mainloop();
  }

  ::g_replay_end_bypass = false;

  return ret;
}

function load_replaydata(_title_ctrl, _num) {
  local _ret = true;

  local _struct       = null;
  local _struct_array = null;
  local _struct_src   = null;
  local _struct_dst   = null;

  local _seg_num  = (_num - 1) / REPLAY_SEGMENT_SIZE;
  local _seg_type = ::get_replay_segment(_seg_num);

  // リプレイを再生するには最初のセグメントの０番に入れる
  _struct       = get_backup_struct(BackupSegmentTypes.EMU_REPLAY1)["root"];
  _struct_array = _struct["_00_replay_data"];
  _struct_dst   = _struct_array[BACKUP_REPLAY_TEMP];

  // 再生するリプレイのセグメントを指定
  _struct       = get_backup_struct(_seg_type)["root"];
  _struct_array = _struct["_00_replay_data"];
  _struct_src   = _struct_array[getReplayRecordId(_num)];

  ::g_emuver_change = false;

  /// XXX isshiki バージョン比較処理（エミュバージョンを切り替える）
  local _now_replay_ver = ::g_backup_control.get_backup_struct_version(_seg_type);
  local _ply_replay_ver = _struct_src._00_header._00_version;

//未来のリプレイは再生できない
  if (_ply_replay_ver && _ply_replay_ver > _now_replay_ver) {
    return false;
  }

  if (_ply_replay_ver && _ply_replay_ver != _now_replay_ver) {
    // ここで切り替え準備
    local _num_ply = 0;
    if (::util_is_garegga()) _num_ply = _title_ctrl.getReplayVersionToEmuVersion(_ply_replay_ver, _struct_src._01_added_value._15_date);
    else                     _num_ply = _title_ctrl.getReplayVersionToEmuVersion(_ply_replay_ver);
    ::g_replay_backver = _title_ctrl.getReplayVersionToEmuVersion(_now_replay_ver);
    ::g_emu_task.releaseMachine();
    ::g_emu_task.loadCoreModuleNum(_num_ply);
    ::g_emu_task.loadEmuModuleNum(_num_ply);
    ::g_emu_task.createMachine();
    ::reset_emulator(null);
    ::g_emu_task.setEmuPcmInfo();
    ::g_emuver_change = true;
  }

  BinaryUtil.CopyStructValue(_struct_dst, _struct_src);
  ::set_replay_data_to_emu(_struct_src)

  local _title_prof = ::get_current_title_prof();
  if ("replay_view_do_reset" in _title_prof && _title_prof.replay_view_do_reset) {
//ROM変更するためにリセットします、ステートロードはもっと後で行われているらしい
//リセットで現在のセッティングやBGMMODEまでセットされていたので、エミュだけのリセットに修正します
    ::g_emu_task.reset(false);
  }

  _title_ctrl.m_replay_no = _num;
  m_ret_replay = true;
  m_menu_level = -1;
  ::g_replay_play = true;
  ::g_replay_is_start = true;

//リプレイロード時にボリューム設定します、どこがいいのかわからないのでとりあえずロードした後のここで
  ::g_emu_task.setAttribute("s-bgm_vol", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM"));
  ::g_emu_task.setAttribute("s-se_vol" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE"));
  ::g_emu_task.setAttribute("s-sound_eq5", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_0() );
  ::g_emu_task.setAttribute("s-sound_eq4", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_1() );
  ::g_emu_task.setAttribute("s-sound_eq3", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_2() );
  ::g_emu_task.setAttribute("s-sound_eq2", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_3() );
  ::g_emu_task.setAttribute("s-sound_eq1", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_4() );


  if (::util_is_ketsui()) {
    if (_struct_src._00_header._01_data_version != 0x00010000) {//モジュールは同一のままでマイナーバージョン設定
//printf("replay minor version 1\n\n");
      ::g_emu_task.setAttribute( "x-minorversion", 1 );
    } else {
//printf("replay minor version 0\n\n");
      ::g_emu_task.setAttribute( "x-minorversion", 0 );
    }
  }

  return _ret;
}

function save_replaydata(_title_ctrl, _num) {
//  local _title_prof = ::get_current_title_prof();
  local _mode = 0;
  local _ver = null;
  local _score = 0;
  local _char_id = 0;
  local _stage = 0;
  local _extra = 0;
  local _date = "";
  local _psnid = "";
  local _attr = true;
  local _add_data = [];

  _mode    = _title_ctrl.m_replay_mode;
  _score   = _title_ctrl.m_replay_score;
  _char_id = _title_ctrl.m_replay_char;
  _stage   = _title_ctrl.m_replay_stage;
  _extra   = _title_ctrl.m_replay_extra;
  _date    = _title_ctrl.m_replay_date;
  _psnid   = _title_ctrl.m_replay_psnid;
  _attr    = ::g_replay_download ? false : true;

  if (::isUseAccountID() == true) {
    _add_data.append(_title_ctrl.m_replay_account_h);
    _add_data.append(_title_ctrl.m_replay_account_l);
  }

  local _save   = true;
  local _ret    = false;
  local _backup = BackupReplaydata(::g_backup_control);

  local _struct       = null;
  local _struct_array = null;
  local _struct_src   = null;
  local _struct_dst   = null;

  local _seg_num  = (_num - 1) / REPLAY_SEGMENT_SIZE;
  local _seg_type = ::get_replay_segment(_seg_num);
  local _segment  = ::g_backup_control.get_backup_segment(_seg_type);

  if (!::g_replay_download) {
    // リプレイデータは最初のセグメントの０番に入っている
    _struct       = get_backup_struct(BackupSegmentTypes.EMU_REPLAY1)["root"];
    _struct_array = _struct["_00_replay_data"];
    _struct_src   = _struct_array[BACKUP_REPLAY_TEMP];
  } else {
    _struct_src   = ::g_replay_download;
    _ver          = _struct_src._00_header._00_version;
  }

  ::set_replay_data_header(BackupGameMode.NORMAL, _ver, _mode, _score, _char_id, _stage, _extra, _date, _psnid, _attr, _add_data);
  // デバッグログ出力
  printf(">>>>>>> save_replaydata ");
  if (null != _mode) {
    printf("%d, ", _mode);
  } else {
    // XXX windows版で_modeがnullで落ちる。原因切り分けのためと、後続処理を動かすため、取り急ぎ、落ちないようにしておきます。以降も同僚。
    printf("■■■_modeがnullです■■■, ");
  }
  if (null != _ver) {
    printf("%08x, ", _ver);
  } else {
    printf("■■■_verがnullです■■■, ");
  }
  if (null != _score) {
    printf("%08d, ", _score);
  } else {
    printf("■■■_scoreがnullです■■■, ");
  }
  if (null != _char_id) {
    printf("%02x ", _char_id);
  } else {
    printf("■■■_char_idがnullです■■■, ");
  }
  if (null != _char_id) {
    printf("%d, ", _char_id);
  } else {
    printf("■■■_char_idがnullです■■■, ");
  }
  if (null != _stage) {
    printf("%d, ", _stage);
  } else {
    printf("■■■_stageがnullです■■■, ");
  }
  if (null != _extra) {
    printf("%d, ", _extra);
  } else {
    printf("■■■_extraがnullです■■■, ");
  }
  if (null != _date) {
    printf("%s, ", _date);
  } else {
    printf("■■■_dateがnullです■■■, ");
  }
  if (null != _psnid) {
    printf("%s", _psnid);
  } else {
    printf("■■■_psnidがnullです■■■, ");
  }
  printf("\n");
//  printf(">>>>>>> save_replaydata %d, %08x, %08d, %02x, %d, %d, %s, %s\n", _mode, _ver ? _ver : 0, _score, _char_id, _stage, _extra, _date, _psnid);
  // ↑ windows版で落ちるので、落ちる原因切り分けのため、1個ずつprintf

  // 保存先セグメントの指定
  _struct       = get_backup_struct(_seg_type)["root"];
  _struct_array = _struct["_00_replay_data"];
  _struct_dst   = _struct_array[getReplayRecordId(_num)];

  _backup._set_segment_detail(_segment, _struct_src);

  if (_struct_dst._00_header._00_version) {
    _save = false;
    if ((_struct_dst._01_added_value._14_extra & REPLAY_FLAG_LOCK)) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_REPLAY_LOCK_OVERWRITE);
    } else
    if (m_auto_save) {
      _save = true;
    } else
    if (::motion_dialog_confirm(DIALOG_NORMAL_REPLAY_OVERWRITE)) {
      _save = true;
    }
  }

  if (_save) {
    BinaryUtil.CopyStructValue(_struct_dst, _struct_src);
//    foreach (_n, _data in _struct_src._01_setting_game._00_settings) {
//      printf("src attr %02d: %d\n", _n, _data);
//    }
//    foreach (_n, _data in _struct_dst._01_setting_game._00_settings) {
//      printf("dst attr %02d: %d\n", _n, _data);
//    }
    setReplayUpdateSegment(_num);
    m_ret_replay = false;
    m_menu_level = m_menu_back;
    g_replay_num = _num;
    m_is_change = true;
    _ret = true;
  }

  return _ret;
}

function delete_replaydata(_num) {
  local _seg_num  = (_num - 1) / REPLAY_SEGMENT_SIZE;
  local _seg_type = ::get_replay_segment(_seg_num);
  local _struct = get_backup_struct(_seg_type)["root"];
  local _struct_array = _struct["_00_replay_data"];
  local _struct = _struct_array[getReplayRecordId(_num)];
  local ret = false;
  local _del = true;

  printf("delete_replaydata %d / %d / %d\n", _num, _seg_num, _seg_type.tointeger());

  if (_struct._00_header._00_version) {
    if (!(_struct._01_added_value._14_extra & REPLAY_FLAG_LOCK)) {
      if (_del) {
        setReplayUpdateSegment(_num);
        _struct.clear();
        ret = true;
      }
    } else {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_REPLAY_LOCK_DELETE);
    }
  }

  return ret;
}

function getReplaySegmentId(_num) {
  return (_num - 1) / REPLAY_SEGMENT_SIZE;
}

function setReplayUpdateSegment(_num) {
  m_update_segment[getReplaySegmentId(_num)] = true
  m_is_change = true;
}

function getReplayRecordId(_num) {
  if (_num > REPLAY_SEGMENT_SIZE) {
    if (_num % REPLAY_SEGMENT_SIZE) {
      _num = _num % REPLAY_SEGMENT_SIZE;
    } else {
      // n % REPLAY_SEGMENT_SIZE = 0 の場合はレコードの終端なので直接指定
      _num = REPLAY_SEGMENT_SIZE;
    }
  } 

  return _num;
}

