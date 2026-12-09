// 
// バックアップ
// 

// buckup.nutからStatedataのセーブ/ロード部分を独立

// -----------------------------------------------------------------------
// BackupStatedata クラス
// 
// -----------------------------------------------------------------------

class BackupStatedata {
  backup_control = null;
  seg_type = null;
  error_msg = null;

  // compare_emu()の実行結果
  last_compare_emu_differ = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_backup_control = null, _error_msg = true) {
/////    seg_type = BackupSegmentTypes.EMU_STATE;
    seg_type = BackupSegmentTypes.EMU_STATE_PACK;

    error_msg = _error_msg;

    backup_control = _backup_control;
    if (! backup_control) 
      backup_control = get_backup_control(seg_type);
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
  function _set_segment_detail(segment, _struct) {
    local savedata_str = backup_control.get_savedata_string();
    if ( "statedata_detail" in savedata_str ) {
      local base_str = backup_control.get_join_message_title("statedata_detail");

//      local add_form = backup_control.get_join_message_title("statedata_detail_additional_form");
//      local add_str = format(add_form, ::get_game_regionString( ::get_last_init_emulator_region() ));

//      segment.detail = base_str + add_str;

//詳細は「プレイ中にセーブした中断データです」という説明
//printf("%s\n\n",base_str);

      segment.detail = base_str;
    }
  }

  // ----------------------------------
  // struct内のheaderを設定する
  // ----------------------------------
  function set_header(struct_statedata) {
    struct_statedata.root._00_header._00_version      = backup_control.get_backup_struct_version(seg_type);
    struct_statedata.root._00_header._01_data_version = ::g_emu_task.getEmuVersion();

    struct_statedata.root._01_added_value._00_title_id = _get_titleId();
    struct_statedata.root._01_added_value._06_region   = get_last_init_emulator_region();

//printf("set_header struct_statedata.root._01_added_value._06_region %s\n",struct_statedata.root._01_added_value._06_region);

    local tick = SystemEtc.getNetworkTick();
    if (System.getSpec() == "nx") tick = SystemEtc.getCurrentTick();

    struct_statedata.root._01_added_value._01_tick_HI = tick.HI;
    struct_statedata.root._01_added_value._02_tick_LW = tick.LW;

    printf("state set_header : " + SystemEtc.getStringLocalTime(tick.HI, tick.LW) + "\n");

    local flag = 0;
    flag = flag | (get_last_requestEmulateOriginalBug() ? 0x0001 : 0);

    struct_statedata.root._01_added_value._07_bitflag = flag;

//info_move

    local _ctrl = ::g_emu_task.getStandaloneControl();
    if (_ctrl) {
      local _info = _ctrl.make_cur_info();
      struct_statedata.root._01_added_value._20_clock = _info.clock;
      struct_statedata.root._01_added_value._30_round = _info.round;
      struct_statedata.root._01_added_value._40_type  = _info.type;
      struct_statedata.root._01_added_value._50_score = _info.score;
    } else {
      struct_statedata.root._01_added_value._20_clock = 0;
      struct_statedata.root._01_added_value._30_round = 0;
      struct_statedata.root._01_added_value._40_type  = 0;
      struct_statedata.root._01_added_value._50_score = 0;
    }
  }

  function get_state_data_info(_gamemode,_id) {
    local _info = {};

    local _seg_type = ::get_state_segment(_gamemode);
//    local segment = backup_control.get_backup_segment(_seg_type);
    local struct_statedata = backup_control.get_backup_struct(_seg_type);
    local _data = struct_statedata.root["_00_data"][_id].root;
    _info["clock"] <- _data._01_added_value._20_clock;
    _info["round"] <- _data._01_added_value._30_round;
    _info["type"]  <- _data._01_added_value._40_type;
    _info["score"] <- _data._01_added_value._50_score;

    local _title_prof = ::get_current_title_prof();
    if ("use_state_clock_tick_hi_low" in _title_prof && _title_prof.use_state_clock_tick_hi_low) {
      _info["clock_str"] <- SystemEtc.getStringLocalTime(_data._01_added_value._01_tick_HI, _data._01_added_value._02_tick_LW);
    }

    return _info;
  }

  function get_state_data_game_setting(_gamemode,_id,_index) {
    local _seg_type = ::get_state_segment(_gamemode);
    local struct_statedata = backup_control.get_backup_struct(_seg_type);
    local _data = struct_statedata.root["_00_data"][_id].root;
    return _data._01_setting_game._00_settings[_index];
  }

  // ----------------------------------
  // struct内のheaderチェックを行う
  // ----------------------------------
  function check_header(struct_statedata, _is_not_user_save_data = false) {
// printf("header.version      : %08x\n", struct_statedata.root._00_header._00_version);
// printf("header.data_version : %08x\n", struct_statedata.root._00_header._01_data_version);
// printf("header.data_size    : %d\n",   struct_statedata.root._00_header._02_data_size);
// printf("added_value.region : %s\n",  struct_statedata.root._01_added_value._06_region);
// printf("added_value.title_id : %s\n", struct_statedata.root._01_added_value._00_title_id);

    // 構造体バージョン
    local struct_version = backup_control.get_backup_struct_version(seg_type);
    if (struct_statedata.root._00_header._00_version != struct_version) {
      printf("invalid version ...(%s != %s)\n", struct_statedata.root._00_header._00_version, struct_version);

/*
      if (struct_statedata.root._00_header._00_version > struct_version)
        _error_dialog("NoticeMsg__SAVEDATA_VERSION_TO_UPPER");
      else 
        _error_dialog("NoticeMsg__SAVEDATA_VERSION_DIFFER_OR_BROKEN");
*/

      return false;
    }


    if (!::util_is_ketsui())//ケツイ
    // StateDataバージョン。(EmuVersion)
    if (struct_statedata.root._00_header._01_data_version != ::g_emu_task.getEmuVersion()) {
      printf("invalid data_version ...\n", struct_statedata.root._00_header._01_data_version, ::g_emu_task.getEmuVersion());
//      _error_dialog("NoticeMsg__SAVEDATA_VERSION_DIFFER_OR_BROKEN");

      return false;
    }


    // ゲームリージョン (emu_region)
    if (! is_entity_game_region(struct_statedata.root._01_added_value._06_region)) {
      printf("not entity_game_region ...\n");
//      _error_dialog("NoticeMsg__SAVEDATA_INVALID_GAME_REGION");

      return false;
    }

    return true;
  }

  // ----------------------------------
  // emu_taskからStateDataを取り出す
  // ----------------------------------
  function from_emu(struct_statedata)
  {
    local ret = false;

printf("from_emu\n");
//wait(0);

//まとめてセーブされるため、やるなら個別にクリアか
/////    struct_statedata.clear();

    // structにstateデータをcapture
/////    ret = ::g_emu_task.CaptureStateDataStruct(struct_statedata);
    ret = ::g_emu_task.CaptureStateDataStructValue(struct_statedata.root);

printf("::g_emu_task.CaptureStateDataStructValue\n");
//wait(0);

    if (ret)  {
      this.set_statedata_struct(struct_statedata);

printf("this.set_statedata_struct\n");
//wait(0);

    }
    else {
      printf("CaptureStateDataStruct() failed ...\n");
    }

    return ret;
  }

  // statedataの構造体に情報をセットする
  function set_statedata_struct(struct_statedata) {
    this.set_header(struct_statedata); // struct内のheaderを設定する
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_current_to(struct_statedata.root._01_setting_game);
    get_medal_system_1game_work_to(struct_statedata.root._04_medalsystem_1gamework); // 実績管理情報をsave用structにコピー
  }

  // ----------------------------------
  // emu_taskにStateDataを反映する
  // ----------------------------------
  function to_emu(struct_statedata, bToSystemdata = false, bAutoSaveSystemdata = false, use_systemdata_regionTag = false) {
    local ret = false; 

    do {
      local region = this._to_emu_get_regionTag(struct_statedata, use_systemdata_regionTag);
      if (null == region) 
        break; // (実際に再初期化が必要だった場合はエラー)

      if (bToSystemdata) { // systemdataにも反映
        ::g_systemdata.set_data_setting_etc__game_regionTag( region ); // ゲームバージョンをsystemdataに反映
    
        local flag = struct_statedata.root._01_added_value._07_bitflag & 0x0001;
        ::g_systemdata.set_data_setting_etc__org_bug_emulate( (flag ? 1 : 0) );
        hookEmulateOriginalBug();  // Original Bug Emulate フック登録 解除
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).update_system(); // システムに反映
      }

      if ( ! this._to_emu_body(struct_statedata, bToSystemdata) )
        break; // emu反映に失敗したら取り止め

      this._to_emu_attr(struct_statedata); // ロードしたstructからゲーム設定をemuに反映
    
      if (bToSystemdata) { // systemdataにも反映
        set_medal_system_1game_work_from(struct_statedata.root._04_medalsystem_1gamework); // 実績管理情報をシステムに反映
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_current_from(struct_statedata.root._01_setting_game); // ゲーム設定をシステムに反映
        ::g_systemdata.set_data_setting_savedata__emu_buram( ::g_emu_task.getSram() );   // SRAM:ON/OFFをsystemdataに反映
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SAVEDATA).update_system(); // システムに反映
        ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).capture_to_current(::g_emu_task); // emuからSRAMをsystemdataに反映
      }

      set_emulator_arrange_sound();   // アレンジサウンド登録
      reset_emulator_after();         // reset_emulator()の後処理
      ret = true;                     // ロード成功

      // systemdataのAutoSave発動？
      if (bToSystemdata) { // systemdataにも反映
        if (bAutoSaveSystemdata)
          ::g_systemdata.RequestAutosave(SystemDataOpeBitFlag.TITLE); // AUTOセーブ要求
        ::g_systemdata.TryAutosave();                                 // AUTOセーブを試みる
      }

    } while (0);
  
    return ret;
  }

  // ロード後に切り換えるゲームバージョンを取得
  function _to_emu_get_regionTag(struct_statedata, use_systemdata_regionTag) {
    local region = struct_statedata.root._01_added_value._06_region;

printf("_to_emu_get_regionTag region %s\n",region);

    if (use_systemdata_regionTag) {
      region = ::g_systemdata.get_data_setting_etc__game_regionTag(); // systemdataのゲームバージョンを使用
      printf("use systemdata regionTag %s.\n", region);
    }
    local last_init_region = get_last_init_emulator_region();

    // 有無を言わさず再初期化を試みる
    local bu_prio = ::g_wipe.getPriority();
    ::g_wipe.setPriority(PRIORITY_NOWLOADING_LAYER-1); // wipeのプライオリティをnowloadingより下げる
    request_re_init_emulator( region ); // emulator 再初期化 リクエスト
    local res = re_init_emulator();     // emulator 再初期化
    ::g_wipe.setPriority(bu_prio);                     // wipeのプライオリティを元に戻す
    if (!res) {
      // (ホントに再初期化が必要だった場合はエラー)
      if (region != last_init_region) {
        printf("re_init_emulator() failed ...\n");
        region = null;
      }
    }
    return region;
  }

  // ロードしたstructをemuに反映
  function _to_emu_body(struct_statedata, toSystemData) {
    local no_update_sram = this._is_no_update_sram();
    if ( ::util_is_sram_support() && no_update_sram ) {
      if ( ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).is_exist_current_data() ) {
        ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).update_system_current(::g_emu_task); // no_update_sramの場合、現在のsystemdataのSRAMをemuに転送
      }
      else {
        printf("This title is no_update_sram, but SystemData sram is not initialized, so use statedata SRAM...\n");
        no_update_sram = false; // no_update_sramだが現在のsystemdataのSRAMが未初期化だった場合、state内のSRAMを反映させる通常動作に戻す
        if (toSystemData) {
          ::g_systemdata.RequestAutosave(SystemDataOpeBitFlag.TITLE); // state内からSystemDataに反映する新しいSRAMを、AUTOセーブ要求
        }
      }
    }

    // ロードしたstructからstateデータをemuに反映
/////    local res = ::g_emu_task.ApplyStateDataStruct(struct_statedata, no_update_sram);
    local res = ::g_emu_task.ApplyStateDataStructValue(struct_statedata.root, no_update_sram);
    if (!res) {
      printf("ApplyStateDataStruct() failed ...\n");
    }
    return res;
  }

  // ロードしたstructからゲーム設定をemuに反映
  function _to_emu_attr(struct_statedata) {
    local attr = EmuAttr();
    attr.set_from_struct(struct_statedata.root._01_setting_game);
    attr.apply_to_emu(::g_emu_task);
  }

  // ----------------------------------
  // emu_taskの現在とStateDataを比較する
  // ----------------------------------
  function compare_emu(struct_statedata) {
    local ret = true;

    local path = conv_path("system/config/backup_statedata_confirm.psb");
    local rsc = Resource();
    rsc.load( path );
    while (rsc.loading)
      wait(0);

    // 定義jsonのparamから、書き換え可能なコピーを生成する
    local param = copy_PSBValue(rsc.find(path).root.param);

    local differ = 0;
    differ = differ | this._compare_emu_sram(struct_statedata, param);
    differ = differ | this._compare_emu_sram_onoff(struct_statedata, param);
    differ = differ | this._compare_emu_game_region(struct_statedata, param);
    differ = differ | this._compare_emu_original_bug(struct_statedata, param);
    differ = differ | this._compare_emu_game_settings(struct_statedata, param);

/*
//違いがあっても構わずリセットします
    if ( differ ) {
      ret = false;

      ::util_load_script( conv_path("system/script/backup_statedata_confirm.nut") );
      local overlapObj = BackupStatedataConfirmOverlap(param);
      if (confirm_dialog_overlap(overlapObj, "NoticeMsg__CONFIRM_APPLY_SETTING__BY_STATEDATA")) {
        ret = true;
      }
      overlapObj = null;
    }
*/

    last_compare_emu_differ = differ; // differを保存

    return ret;
  }

  function _compare_emu_game_settings(_struct_statedata, _param) {
    // ゲーム設定
    local differ = 0;
    if ( ::util_is_use_gamesettings() ) {
      local subitem = _param["GameSettings"].subitem;
      local emu_attr_loaded = EmuAttr();
      emu_attr_loaded.set_from_struct(_struct_statedata.root._01_setting_game);
      if ( ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).is_change_current(emu_attr_loaded) ) {
        differ = differ | 1;
      }
      subitem.index_0 = (0 != differ) ? 0 : 1;
      subitem.index_1 = 1;
    }
    else {
      ::change_layout(_param, "GameSettings", null);
    }
    return differ;
  }

  function _compare_emu_sram(_struct_statedata, _param) {
    // SRAMイメージ
    local differ = 0;
    if ( ::util_is_sram_support() && !this._is_no_update_sram() ) {
      ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).capture_to_current(::g_emu_task); // emuからsystemdataのSRAMに反映
      if ( this._is_no_check_sram() ) {
        // ステートロード時のシステム状態変更チェックでSRAMの変更を考慮しない
        ::change_layout(_param, "MemoryCardImage", null);
      }
      else {
        ::g_emu_task.AnalyzeStateDataStruct( _struct_statedata ); // statedata内のSRAMをemu_taskのSramEntriesに登録
        local comp = ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).is_equal_current_and_emu_task(::g_emu_task); // emu_taskのSramEntriesとemu_sramを比較
        if (! comp) {
          differ = differ | 1;
        }
        local subitem = _param["MemoryCardImage"].subitem;
        subitem.index_0 = (0 != differ) ? 0 : 1;
        subitem.index_1 = 1;
      }
    }
    else {
      ::change_layout(_param, "MemoryCardImage", null);
    }
    return differ;
  }

  function _compare_emu_sram_onoff(_struct_statedata, _param) {
    // SRAM:ON/OFF
    local differ = 0;
    if ( ::util_is_sram_support() && ::g_emu_task.sramHotswap ) {
      local subitem = _param["MemoryCard"].subitem;

      subitem.index_0 = ::g_systemdata.get_data_setting_savedata__emu_buram();
      subitem.index_1 = _struct_statedata.root._01_added_value._05_sram_flag ? 1 : 0;

      if (subitem.index_0 != subitem.index_1) {
        differ = differ | 1;
      }
    }
    else {
      ::change_layout(_param, "MemoryCard", null);
    }
    return differ;
  }
  
  function _compare_emu_game_region(_struct_statedata, _param) {
    // gameRegion
    local differ = 0;
    local subitem = _param["GameRegion"].subitem;
    // form作成
    add_subitem_format__game_regionTag( subitem );
    foreach (i, val in subitem.regionTags) {
      if (val == ::g_systemdata.get_data_setting_etc__game_regionTag()) {
        subitem.index_0 = i;
      }
      if (val == _struct_statedata.root._01_added_value._06_region) {
        subitem.index_1 = i;
      }
    }

    if (subitem.index_0 != subitem.index_1) {
      differ = differ | 1;
    }
    return differ;
  }

  function _compare_emu_original_bug(_struct_statedata, _param) {
    // Original Bug Emulate
    local differ = 0;
    if ( getOriginalBugMode() ) {
      local subitem = _param["OriginalBug"].subitem;

      subitem.index_0 = ::g_systemdata.get_data_setting_etc__org_bug_emulate();
      subitem.index_1 = (_struct_statedata.root._01_added_value._07_bitflag & 0x0001) ? 1 : 0;

      if (subitem.index_0 != subitem.index_1) {
        differ = differ | 1;
      }
    }
    else {
      ::change_layout(_param, "OriginalBug", null);
    }
    return differ;
  }

  // ----------------------------------
  // セーブ（ステートデータ用）
  // ----------------------------------
  function save_state_data(_auto_access_file_id = null, is_empty = true , _id = 0) {
    local ret = false;
    local is_auto = (null != _auto_access_file_id);

    if ( !::g_emu_task || !backup_control || !backup_control.is_init() ) 
      return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

//printf("start save_state_data(file_id=%s) \n", _auto_access_file_id);

    if ( !is_auto ) {
      ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);
    }

    seg_type = ::get_state_segment(_id);

    // title文字列をスリかえる
    backup_control.swap_backup_title(seg_type);

    local segment = backup_control.get_backup_segment(seg_type);
    local struct_statedata = backup_control.get_backup_struct(seg_type);

    is_empty = this.set_state_data_from_emu(false,_auto_access_file_id);
    segment.fileId = _id;

    if (! is_empty) {
      do {
//新規モーションダイアログへの置き換え
        local dialog = MotionDialogInfo();
        if (::util_is_ketsui() && _id == 5 || ::util_is_esprade() && _id == 4)//ケツイ専用のセーブダイアログ
          dialog.init(DIALOG_INFO_KETSUI_STATEDATA_SAVE,DIALOG_INFO_CAUTION_YES);
        else
          dialog.init(DIALOG_INFO_STATEDATA_SAVE,DIALOG_INFO_CAUTION_YES);
        dialog.direct_open();

        segment[is_auto ? "autosave" : "listsave"]();
        while (segment.running) wait(0);

        dialog.close();
        dialog = null;

        if (segment.success) {
          ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_file_id_state( _auto_access_file_id + _id*STATE_SEGMENT_SIZE ); // 最後にセーブした位置を記録
          ret = true;
          break;
        }

        if (segment.nospace) {
          // 容量不足時
          if ( "datasize" in segment ) {
            segment.datasize();
            while (segment.running)
              wait(0);
          }

          // デリート（確認ダイアログあり）
//          if (!backup_control.delete_because_of_nospace(seg_type, false, false)) 
//            break;
//ここで容量不足はまずありませんが、セーブできるまでループさせます
        }
        else if (segment.broken) {
          // 破壊データ検出時のデリート（確認ダイアログあり）
          if (!backup_control.delete_because_of_broken(seg_type, false, false)) 
            break;
        }
        else 
          break;

      } while(1);
    }

/*/////
    // structのメモリ解放
    if (backup_control.can_purge_struct) 
      struct_statedata.purge();
*/

    backup_control.reset_segment_icon(seg_type); // captureの参照外し

    // title文字列を元に戻す
    backup_control.swap_backup_title(seg_type, true);

    if ( !is_auto ) {
      ::g_wipe.close(false, 0, 0x0000);
    }

    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }

  // エミュからステートデータ構造体に値を設定する
//////  function set_state_data_from_emu(_is_empty = true) {
  function set_state_data_from_emu(_is_empty = false, _auto_access_file_id = 0) {
    local segment = backup_control.get_backup_segment(seg_type);
    local struct_statedata = backup_control.get_backup_struct(seg_type);

/////    backup_control.set_segment_info_emu_state(segment);
    backup_control.set_segment_info_emu_state_pack(segment);
    this._set_segment_detail(segment, struct_statedata); // 詳細を追加する
    backup_control.set_segment_icon(seg_type);

    // struct内容が空な場合
/////    if (_is_empty)  
{
      // emu_taskからStateDataをstructへ取り出す
/////      _is_empty = (! this.from_emu(struct_statedata));
      _is_empty = (! this.from_emu(struct_statedata.root["_00_data"][_auto_access_file_id]));
    }
    return _is_empty;
  }

  // ----------------------------------
  // ロード（ステートデータ用）
  // ----------------------------------
  function load_state_data(_auto_access_file_id = 0, _no_affect_to_emu = false , _id = 0 , _system_save = true) {
    local ret = false;

    if ( !::g_emu_task || !backup_control || !backup_control.is_init() ) return ret;

    seg_type = ::get_state_segment(_id);
    local struct_statedata  = backup_control.get_backup_struct(seg_type);
    if ( this.check_header(struct_statedata.root["_00_data"][_auto_access_file_id]) ) { // struct内のheaderチェックを行う
      if ( _no_affect_to_emu ||  (
        this.compare_emu(struct_statedata.root["_00_data"][_auto_access_file_id]) &&
        this.to_emu(struct_statedata.root["_00_data"][_auto_access_file_id], _system_save, last_compare_emu_differ) ) // emu_taskにStateDataを反映する
      ) {
        ret = true;
      }
    }

    return ret;
  }

  // ----------------------------------
  // 既存チェック（ステートデータ用）
  // ----------------------------------
  function check_exist_state_data() {
    local ret = false;

    /// XXX isshiki とりあえず戻す
    return ret;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    printf("start check_exist_state_data() \n");

    local segment = backup_control.get_backup_segment(seg_type);
    if ( !backup_control.is_storage_check_ok(segment, true, false) )
      return ret;

    // FileId/recordFileIdを退避
    local is_recordFileId = segment.recordFileId;
    local fileId = segment.fileId;
    // fileIdを汚させない(Utilityにsegment.fileIdを書き換えさせない)
    segment.recordFileId = false;

    segment.existentcheck();
    while (segment.running) 
      wait(0);

    if (segment.broken) 
      ::result_dialog("NoticeMsg__CONFIRM_BROKEN_SAVE_DATA_ON_LOCAL_MODE_START");
    else if (segment.success) {
      printf("segment.existentcheck() ... success!\n");
      ret = true;
    }

    // fileId/recordFileIdを復元
    segment.recordFileId = is_recordFileId;
    segment.fileId = fileId;

    return ret;
  }

  // ----------------------------------
  // デリート（ステートデータ用）
  // ----------------------------------
  function delete_state_data(_auto_access_file_id = null) {
    local ret = false;
    local is_auto = (null != _auto_access_file_id);

    if ( !::g_emu_task || !backup_control || !backup_control.is_init() ) 
      return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

    printf("start delete_state_data(file_id=%s) \n", _auto_access_file_id);

    if ( !is_auto ) {
      ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);
    }

    local segment = backup_control.get_backup_segment(seg_type);
    if (is_auto) {
      segment.fileId = _auto_access_file_id;
    }

    segment[is_auto ? "autodelete" : "listdelete"]();
    while (segment.running) 
      wait(0);

    if (segment.success) 
      ret = true;

    if ( !is_auto ) {
      ::g_wipe.close(false, 0, 0x0000);
    }

    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }

  // ----------------------------------
  // 
  // ----------------------------------
  function get_struct() {
    if (!backup_control || !backup_control.is_init()) 
      return;

    return backup_control.get_backup_struct(seg_type);
  }

  // ----------------------------------
  // 
  // ----------------------------------
  function purge_struct() {
    if (!backup_control || !backup_control.is_init()) 
      return;

    local struct_statedata  = backup_control.get_backup_struct(seg_type);

    // structのメモリ解放
    if (backup_control.can_purge_struct) 
      struct_statedata.purge();
  }

  function _is_no_update_sram() {
    return ::util_is_no_update_sram_when_state_load();
  }

  function _is_no_check_sram() {
    return ::util_is_no_check_sram_when_state_load();
  }


  // ----------------------------------
  // 初期化時オートロード（ステートデータ用）
  // ----------------------------------
  function init_autoload(_id) {
    local ret = false;
    local is_auto = true;

    if ( !backup_control.is_init() ) return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

    seg_type = ::get_state_segment(_id);

    local segment = backup_control.get_backup_segment(seg_type);
    local struct_statedata  = backup_control.get_backup_struct(seg_type);

//    segment.fileId = 0;
    segment.fileId = _id;


    segment["autoload"]();
    while (segment.running) wait(0);

    if (segment.success) {
//version check
      local _version_check = true;
      for (local i = 0;i < STATE_SEGMENT_SIZE;i++) {
        if (struct_statedata.root["_00_data"][i].root._00_header._00_version != 0) {//データが存在するものについてはバージョンチェックする
          if ( !(this.check_header(struct_statedata.root["_00_data"][i])) ) { // struct内のheaderチェックを行う
            _version_check = false;
          }
        }
      }
//すべて問題なければtrueを返す
      if (_version_check) {
        ret = true;
      } else {
//セーブデータ作成中だと見えないので表示しない
        if (!(::g_menu_savedata_create.is_open()))
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_STATE_VERSION_DIFFERENT);

        struct_statedata.clear();
        ret = "need_save";
      }
    } else {
//      printf("segment.listload() failed ...\n");

      if (segment.broken) {
//ロード時の破損ダイアログ
        if (::util_is_esprade() && _id == 4)//エスプ専用のセーブダイアログ
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_OSARAI_SAVEDATA_BROKEN);
        else
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_STATE_SAVEDATA_BROKEN);
      }
//最初に中断セーブデータを作るようにしました
      ret = "need_save";
    }
    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }


  // ----------------------------------
  // 初期化時オートセーブ（ステートデータ用）
  // ----------------------------------
  function init_autosave(_list, _ketsui_kizuna = false) {
    local ret = false;
    local is_auto = true;
    if (_list == null) return ret;
    if ( !backup_control.is_init() ) return ret;

    local dialog = MotionDialogInfo();

    if (::util_is_esprade() && _list.len() == 1 && _list[0] == 4) {
      dialog.init(DIALOG_INFO_KETSUI_STATEDATA_SAVE,DIALOG_INFO_CAUTION_YES);
    } else {
      if (::util_is_ketsui() && _ketsui_kizuna)//ケツイ専用のセーブダイアログ
        dialog.init(DIALOG_INFO_KETSUI_STATEDATA_SAVE,DIALOG_INFO_CAUTION_YES);
      else
        dialog.init(DIALOG_INFO_STATEDATA_SAVE,DIALOG_INFO_CAUTION_YES);
    }
    dialog.direct_open();

    ret = true;
    foreach(_id in _list) {

//printf("state save %d\n",_id);

    // セーブ/ロード 前処理
      backup_control.pre_process();

      do {
        seg_type = ::get_state_segment(_id);
        local segment = backup_control.get_backup_segment(seg_type);
        local struct_statedata  = backup_control.get_backup_struct(seg_type);
        segment.fileId = _id;

        this._set_segment_detail(segment, struct_statedata); // 詳細を追加する

        segment["autosave"]();
        while (segment.running) wait(0);
    // セーブ/ロード 後処理
        if (!segment.success) {
          ret = false;
        } else {
          break;
        }

      } while(1)

      backup_control.post_process();
    }

    dialog.close();
    dialog = null;

    return ret;
  }
};

