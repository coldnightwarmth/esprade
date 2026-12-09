// 
// バックアップ
// 

// buckup.nutからReplaydataのセーブ/ロード部分を独立

// -----------------------------------------------------------------------
// BackupReplaydata クラス
// 
// -----------------------------------------------------------------------

class BackupReplaydata
{
  backup_control = null;
  seg_type = null;
  error_msg = null;

  replay_save_array = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_backup_control = null, _id = 0, _error_msg = true) {
    seg_type = BackupSegmentTypes.EMU_REPLAY1;

    error_msg = _error_msg;

    backup_control = _backup_control;
    if (! backup_control) 
      backup_control = get_backup_control(seg_type);

    replay_save_array = [];
  }

  // ----------------------------------
  // エラー表示(ダイアログ)を行うかを設定する
  // (コンストラクタの引数と同内容)
  // ----------------------------------
  function set_error_msg(_error_msg) {
    error_msg = _error_msg;
  }

  // ----------------------------------
  // backup_manager_titleに設定されたtitleIdかチェックする
  // (同一titleでpackageRegion毎にtitleIdが違うケースも考慮する)
  // ----------------------------------
  function _check_titleId(titleId) {
    local ret = false;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    ret = backup_control.check_titleId(titleId);

    return ret;
  }

  // ----------------------------------
  // backup_manager_titleに設定されたtitleIdを返す
  // ----------------------------------
  function _get_titleId() {
    local ret = null;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    ret = backup_control.get_titleId();

    return ret;
  }

  // ----------------------------------
  // エラーダイアログを呼び出す
  // ----------------------------------
  function _error_dialog(noticeKey) {
    if (!error_msg) 
      return;
    if (!backup_control || !backup_control.is_init()) 
      return;

    backup_control.savedata_error(noticeKey);
  }

  // ----------------------------------
  // segment詳細を追加する
  // ----------------------------------
  function _set_segment_detail(segment, struct_replay) {
    local savedata_str = backup_control.get_savedata_string();
    if ( "replaydata_detail" in savedata_str ) {
      local base_str = backup_control.get_join_message_title("replaydata_detail");

/*
      local add_form = backup_control.get_join_message_title("replaydata_detail_additional_form");
      local sec = struct_replay._00_header._05_consumed_frame / 60;
      local add_str = "";

      switch (struct_replay._01_added_value._09_mode) {
      case BackupGameMode.RANKING:
        add_str = format(add_form, 
                         sec / 60, sec % 60, 
                         get_item_string("MenuItemText__LEADERBOARDS_MODE"),
                         get_rankingattack_kind_text_from_savedata( struct_replay._01_added_value._10_submode )
                         );
        break;

      case BackupGameMode.NETWORK:
        add_str = format(add_form, 
                         sec / 60, sec % 60, 
                         ::get_item_string("MenuItemText__MAIN_NETWORK_MODE") + " " + ::get_item_string("MenuItemText__REGION"),
                         ::get_game_regionString( struct_replay._01_added_value._06_region )
                         );
        break;

      case BackupGameMode.NORMAL:
      default:
        add_str = format(add_form, 
                         sec / 60, sec % 60, 
                         get_item_string("MenuItemText__REGION"),
                         get_game_regionString( struct_replay._01_added_value._06_region )
                         );
        break;
      }
      segment.detail = base_str + add_str;
*/
      segment.detail = base_str;
    }
  }

  // emuからゲーム設定をセーブするstructに設定
  function _from_emu_attr(struct_replay) {
    local attr = EmuAttr();
    attr.capture_from_emu(::g_emu_task);
    attr.get_to_struct(struct_replay._01_setting_game);
  }

  // ロードしたstructからゲーム設定をemuに反映
  function _to_emu_attr(struct_replay) {
    local attr = EmuAttr();
    attr.set_from_struct(struct_replay._01_setting_game);
    attr.apply_to_emu(::g_emu_task);
  }

  // ----------------------------------
  // struct内のheaderを設定する
  // ----------------------------------
  function set_header(struct_replay, _ver = null, _mode = BackupGameMode.NORMAL, _submode = 0, _score = 0, _char_id = 0, _stage = 0, _extra = 0, _date = "1900/01/01 00:00", _psnid = "", _attr = true, _add_data = []) {
    if (!_ver) {
      struct_replay._00_header._00_version = backup_control.get_backup_struct_version(seg_type);
    } else {
      struct_replay._00_header._00_version = _ver;
    }

//ケツイではダウンロードリプレイでない時だけ、エミュバージョンの設定
    if (!::util_is_ketsui() || _attr)
      struct_replay._00_header._01_data_version = ::g_emu_task.getEmuVersion();

    // （"data_size"はserializeReplay()が入れてくれる）
		
    struct_replay._01_added_value._00_title_id = _get_titleId();
    struct_replay._01_added_value._06_region = get_last_init_emulator_region();

//    local tick = SystemEtc.getCurrentTick();
    local tick = SystemEtc.getNetworkTick();
    struct_replay._01_added_value._01_tick_HI = tick.HI;
    struct_replay._01_added_value._02_tick_LW = tick.LW;

    print("replay set_header : " + SystemEtc.getStringLocalTime(tick.HI, tick.LW) + "\n");

    local flag = 0;
    flag = flag | (::get_last_requestEmulateOriginalBug() ? BackupReplaydataBitFlag.EMULATE_ORIGINAL_BUG : 0);

    struct_replay._01_added_value._07_bitflag = flag;
    struct_replay._01_added_value._09_mode    = _mode;
    struct_replay._01_added_value._10_submode = _submode;
    struct_replay._01_added_value._11_score   = _score;
    struct_replay._01_added_value._12_char_id = _char_id;
    struct_replay._01_added_value._13_stage   = _stage;
    struct_replay._01_added_value._14_extra   = _extra;
    struct_replay._01_added_value._15_date    = _date;
    struct_replay._01_added_value._16_psnid   = _psnid;

    if (::isUseAccountID() == true) {
      if (_add_data.len() >= 2) {
        if ("_18_account_h" in struct_replay._01_added_value) {
          struct_replay._01_added_value._18_account_h = _add_data[0];
        }
        if ("_19_account_l" in struct_replay._01_added_value) {
          struct_replay._01_added_value._19_account_l = _add_data[1];
        }
        //printf("download : account id : 0x%08x%08x\n", struct_replay._01_added_value._18_account_h, struct_replay._01_added_value._19_account_l);
      }
    }

    //printf("title_id : %s\n", struct_replay._01_added_value._00_title_id);
    //printf("region  : %s\n", struct_replay._01_added_value._06_region);
    //printf("set_replay_header: submode = 0x%02x\n", _submode);

    if (_attr) {
      this._from_emu_attr(struct_replay); // emuからstruct内のゲーム設定をセットする
    }

    return true;
  }

  // ----------------------------------
  // struct内のheaderチェックを行う
  // ----------------------------------
  function check_header(struct_replay, is_not_owner = false) {
    printf("header.version       : %08x\n", struct_replay._00_header._00_version);
    printf("header.data_version  : %08x\n", struct_replay._00_header._01_data_version);
    printf("header.data_size     : %d\n",   struct_replay._00_header._02_data_size);
    printf("added_value.region   : %s\n",   struct_replay._01_added_value._06_region);
    printf("added_value.title_id : %s\n",   struct_replay._01_added_value._00_title_id);
    printf("added_value.bitflag  : %s\n",   struct_replay._01_added_value._07_bitflag);
    printf("added_value.mode     : %s\n",   struct_replay._01_added_value._09_mode);
    printf("added_value.submode  : %s\n",   struct_replay._01_added_value._10_submode);
    printf("added_value.score    : %d\n",   struct_replay._01_added_value._11_score);
    printf("added_value.char_id  : %04x\n", struct_replay._01_added_value._12_char_id);
    printf("added_value.stage    : %d\n",   struct_replay._01_added_value._13_stage);
    printf("added_value.extra    : %04x\n", struct_replay._01_added_value._14_extra);
    printf("added_value.date     : %s\n",   struct_replay._01_added_value._15_date);
    printf("added_value.psnid    : %s\n",   struct_replay._01_added_value._16_psnid);

/*
// バージョン違いでも使えるため、削除等の捜査は行わない
    // 構造体バージョン
    local struct_version = backup_control.get_backup_struct_version(seg_type);
    if (struct_replay._00_header._00_version != struct_version) {
      printf("invalid version ...\n");
      if (struct_replay._00_header._00_version != struct_version)
        _error_dialog("NoticeMsg__SAVEDATA_VERSION_TO_UPPER");
      else 
        _error_dialog("NoticeMsg__SAVEDATA_VERSION_DIFFER_OR_BROKEN");

      return false;
    }

    // ReplayDataバージョン。(EmuVersion)
    if (struct_replay._00_header._01_data_version != ::g_emu_task.getEmuVersion()) {
      printf("invalid data_version ...\n");
      _error_dialog("NoticeMsg__SAVEDATA_VERSION_DIFFER_OR_BROKEN");

      return false;
    }

    // ゲームリージョン
    if (! is_entity_game_region(struct_replay._01_added_value._06_region)) {
      printf("not entity_game_region ...\n");
      _error_dialog("NoticeMsg__SAVEDATA_INVALID_GAME_REGION");

      return false;
    }
*/
    // 他人のセーブデータをロードした場合は、SNS機能利用不可フラグを立てておく
    if ( is_not_owner ) {
      struct_replay._01_added_value._07_bitflag = struct_replay._01_added_value._07_bitflag | BackupReplaydataBitFlag.DISABLE_SNS;
    }

    return true;
  }

  // ----------------------------------
  // emu_taskにReplayDataを反映する
  // ----------------------------------
  function to_emu(struct_replay) {
    local ret = false;

    do {
      local res;

      local region = struct_replay._01_added_value._06_region;
      local last_init_region = get_last_init_emulator_region();
      // 有無を言わさず再初期化を試みる
      {
        // wipeのプライオリティをnowloadingより下げる
        local bu_prio = ::g_wipe.getPriority();
        ::g_wipe.setPriority(PRIORITY_NOWLOADING_LAYER-1);

        request_re_init_emulator(region); // emulator 再初期化 リクエスト
        res = re_init_emulator();         // emulator 再初期化
        this._to_emu_attr(struct_replay); // ゲーム設定をリプレイ再生用の情報で上書き

        // wipeのプライオリティを元に戻す
        ::g_wipe.setPriority(bu_prio);

        if (!res) {
          // (ホントに再初期化が必要だった場合はエラー)
          if (region != last_init_region) {
            print("re_init_emulator() failed ...\n");
            break;
          }
        }

      }

      // Original Bug Emulate フック登録
      local flag = struct_replay._01_added_value._07_bitflag;
      hookEmulateOriginalBug( (flag & 0x0001) ? true : false );

      // （emulator_resetの兼ね合いで、再生準備とアンシリアライズは
      // 　実際のリプレイ再生開始時に行う）

      ret = true;

    } while (0);

    return ret;
  }

  // ----------------------------------
  // セーブ（リプレイデータ用）
  // ----------------------------------
  function save_replay_data(_update, _id) {
    local ret = false;

    if (!_update) {
      if ( !::g_emu_task || ::g_emu_task.replayMode != "record" ) 
        return ret;
    }
//空き容量不足時、セーブ機能を使いません
//    if ( ::get_backup_is_disabled_nospace() ) return ret;

    backup_control.pre_process(); // セーブ/ロード 前処理

    print("start save_replay_data() \n");

    // テスト
    local expectedRestSecond = ::g_emu_task.replayExpectedRestFrame / 60;
    printf("%d min, %dsec rest.\n%3.2f%% of memory elapsed.\n%3.2f%% of frame elasped.\n", 
           expectedRestSecond / 60, 
           expectedRestSecond % 60,
           ::g_emu_task.replayMemoryElapsedRatio * 100,
           ::g_emu_task.replayFrameElapsedRatio * 100
           );

    seg_type = ::get_replay_segment(_id);

    backup_control.swap_backup_title(seg_type); // title文字列をスリかえる

    local segment       = backup_control.get_backup_segment(seg_type);
    local struct_replay = backup_control.get_backup_struct(seg_type);
    backup_control.set_segment_info_emu_replay(segment);

    segment.fileId = _id.tointeger();
    this._set_segment_detail(segment, struct_replay); // 詳細を追加する

    do  {
      segment.autosave();
      while (segment.running) 
        wait(0);

      if (segment.success) {
        ret = true;
        break;
      }
				
      // 容量不足によるセーブ失敗？
      if (segment.nospace) {
        // 容量不足時
        if ( "datasize" in segment ) {
          segment.datasize();
          while (segment.running)
            wait(0);
        }

        // デリート（確認ダイアログあり）
//青いダイアログは出しません
/////        if (!backup_control.delete_because_of_nospace(seg_type, false, false)) 
//          break;
//ループさせます
      }
      else if (segment.broken) {
        // 破壊データ検出時のデリート（確認ダイアログあり）
        if (!backup_control.delete_because_of_broken(seg_type, false, false)) 
          break;
      }
      else 
        break;

    } while(1);

    backup_control.reset_segment_icon(seg_type); // captureの参照外し
    backup_control.swap_backup_title(seg_type);  // title文字列を元に戻す
    backup_control.post_process(); // セーブ/ロード 後処理

    return ret;
  }

  // ----------------------------------
  // ロード（リプレイデータ用）
  // ----------------------------------
  function load_replay_data(_safely, _id) {
    local ret = false;

    if ( !::g_emu_task || !backup_control || !backup_control.is_init() ) 
      return ret;

    backup_control.pre_process(); // セーブ/ロード 前処理

    print("start load_replay_data() \n");

    seg_type = ::get_replay_segment(_id);

    local segment       = backup_control.get_backup_segment(seg_type);
    local struct_replay = backup_control.get_backup_struct(seg_type);

    segment.fileId = _id.tointeger();

    local rsc = null;
    local replay_struct_tmp = null;
    if (_safely) {
      rsc = Resource();

      local replay_struct_path = conv_path(STRUCT_REPLAYDATA_PATH);
//リプレイセーブデータストラクトをタイトル固有で設定できるようにしました
      local _title_prof = ::get_current_title_prof();
      if ("use_title_struct_replaydata" in _title_prof && _title_prof.use_title_struct_replaydata) {
        replay_struct_path = conv_path(TITLE_STRUCT_REPLAYDATA_PATH);
      }
      rsc.load(replay_struct_path);
      while (rsc.loading)
        wait(0);
      replay_struct_tmp = Struct( rsc.find(replay_struct_path) );
      BinaryUtil.Struct2Struct(replay_struct_tmp, struct_replay);
    }

    segment.autoload();
    while (segment.running) 
      wait(0);

    if (segment.success) {
      ret = true;
    }
    else  {
      if (segment.broken) {
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_REPLAY_SAVEDATA_BROKEN);
      }
      printf(">>>>>>> append replay save data request : %d\n", _id);
    }

    if (_safely && !ret) {
      BinaryUtil.Struct2Struct(struct_replay, replay_struct_tmp);
    }

    backup_control.post_process(); // セーブ/ロード 後処理

    return ret;
  }

  // ----------------------------------
  // 既存チェック（リプレイデータ用）
  // ----------------------------------
  function check_exist_replay_data() {
    local ret = false;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    print("start check_exist_replay_data() \n");

    local segment = backup_control.get_backup_segment(seg_type);

    // FileId/recordFileIdを退避
    local is_recordFileId = segment.recordFileId;
    local fileId = segment.fileId;
    // fileIdを汚させない(Utilityにsegment.fileIdを書き換えさせない)
    segment.recordFileId = false;

    segment.existentcheck();
    while (segment.running) 
      wait(0);

    if (segment.success) {
      print("segment.existentcheck() ... success!\n");
      ret = true;
    }

    // fileId/recordFileIdを復元
    segment.recordFileId = is_recordFileId;
    segment.fileId = fileId;

    return ret;
  }

  // ----------------------------------
  // デリート（リプレイデータ用）
  // ----------------------------------
  function delete_replay_data(){
    local ret = false;

    if ( !::g_emu_task || !backup_control || !backup_control.is_init() ) 
      return ret;

    backup_control.pre_process(); // セーブ/ロード 前処理

    print("start delete_replay_data() \n");

    ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);

    local segment = backup_control.get_backup_segment(seg_type);

    segment.listdelete();
    while (segment.running) 
      wait(0);
		
    if (segment.success) 
      ret = true;

    ::g_wipe.close(false, 0, 0x0000);

    backup_control.post_process(); // セーブ/ロード 後処理

    return ret;
  }

  // ----------------------------------
  function get_struct() {
    if (!backup_control || !backup_control.is_init()) 
      return;

    return backup_control.get_backup_struct(seg_type);
  }

  // ----------------------------------
  function purge_struct() {
  }

};
