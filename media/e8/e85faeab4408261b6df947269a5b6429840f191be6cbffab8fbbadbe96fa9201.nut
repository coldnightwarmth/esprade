// 
// バックアップ
// 

// play_soundmode.nutからplaylistのセーブ/ロード部分を独立

// -----------------------------------------------------------------------
// BackupPlaylist クラス
// 
// いまんとこautoload/autosave処理が主体
// 
// -----------------------------------------------------------------------

class BackupPlaylist {
  backup_control = null;

  seg_type = null;

  error_msg = null;

  // 
  playertask = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_playertask, _backup_control = null, _error_msg = true) {
    playertask = _playertask;

    seg_type = ::is_package_use_common_save_data() ? BackupSegmentTypes.SOUND_PLAY_LIST : BackupSegmentTypes.TITLE_SOUND_PLAY_LIST;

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
    // 
  }

  // ----------------------------------
  // struct内のheaderを設定する
  // ----------------------------------
  function set_header(_struct) {
    _struct.root._00_header._00_version = backup_control.get_backup_struct_version(seg_type);

  }

  // ----------------------------------
  // struct内のheaderチェックを行う
  // ----------------------------------
  function check_header(_struct) {

    printf("header.version      : %08x\n", _struct.root._00_header._00_version);

    // 構造体バージョン
    local struct_version = backup_control.get_backup_struct_version(seg_type);
    if (_struct.root._00_header._00_version != struct_version) {
      printf("invalid version ...\n");
    }

    return true;
  }

  // ----------------------------------
  // playertaskからデータを取り出す
  // ----------------------------------
  function from_playertask(_struct) {
    local ret = false;

    _struct.clear();

    // struct内のheaderを設定する
    set_header(_struct);

    // プレイヤタスクからデータ読み込み
    playertask.SavePlaylist(_struct);

    ret = true;

    return ret;
  }

  // ----------------------------------
  // playertaskにデータを反映
  // ----------------------------------
  function to_playertask(_struct) {
    local ret = false;

    // struct内のheaderチェックを行う
    ret = check_header(_struct);

    if (ret) {
      // プレイヤタスクに読み込み
      playertask.LoadPlaylist(_struct);
    }

    return ret;
  }

  // ----------------------------------
  // セーブ（Playlist用）
  // ----------------------------------
  function save_playlist(_auto, _autosave_dialog = null) {
    local ret = false;

    if (!::g_emu_task) return ret;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

    print("start save_playlist() \n");

    if (!_auto) 
      ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);

    // title文字列をスリかえる
    backup_control.swap_backup_title(seg_type);
		
    local segment = backup_control.get_backup_segment(seg_type);
    local struct_playlist = backup_control.get_backup_struct(seg_type);
		
    _set_segment_detail(segment, struct_playlist); // 詳細を追加する
    this.from_playertask(struct_playlist); // structを埋める

    // segmentコメントを退避する
    local comment_org = segment.comment.slice(0);	// 複製を取る

    // BackupUtilityではcommentに入るナンバリングはfileId+1で行われる。
    // 事前にナンバリングを好きなように行う。
    // (ナンバリング処理が指定されてれば)
    if (segment.comment.find( backup_control.codeList[3] )
        || segment.comment.find( backup_control.codeList[4] )
        || segment.comment.find( backup_control.codeList[5] )
		) {
      segment.comment = format(segment.comment, segment.fileId + 1);
    }

    do {
      if (!backup_control.save_single(segment, _auto))
        break;
			
      while (segment.running) 
        wait(0);
			
      if (segment.success) {
        printf("save_playlist(%s) : success !!\n", _auto.tostring());
        if ( _auto || !segment.canceled ) {
          backup_control.clear_storage_reselected(segment); // セーブしたのでストレージ選択後の上書き確認用フラグをクリアする
        }
        ret = true;
        break;
      }
			
      if (_auto) {
        // autosave_waitダイアログclose
        if (_autosave_dialog) {
          _autosave_dialog.WaitEnd();
        }
      }
			
      // 容量不足によるセーブ失敗？
      if (segment.nospace) {
        // 容量不足時のデリート（確認ダイアログあり）
        if (!backup_control.delete_because_of_nospace(seg_type, _auto)) 
          break;
      }
      else if (segment.broken) {
        // 破壊データ検出時のデリート（確認ダイアログあり）
        if (!backup_control.delete_because_of_broken(seg_type, _auto)) 
          break;
      }
      else 
        break;

    } while(1);

    // structのメモリ解放
    if (backup_control.can_purge_struct) 
      struct_playlist.purge();

    segment.comment = comment_org; // segmentコメントを元に戻す
    backup_control.swap_backup_title(seg_type, true); // title文字列を元に戻す

    if (!_auto) 
      ::g_wipe.close(false, 0, 0x0000);

    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }

  // ----------------------------------
  // ロード（playlist用）
  // ----------------------------------
  function load_playlist(_auto) {
    local ret = false;

    if (!::g_emu_task) 
      return ret;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

    print("start load_playlist() \n");

    if (!_auto) 
      ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);

    local segment = backup_control.get_backup_segment(seg_type);
    local struct_playlist  = backup_control.get_backup_struct(seg_type);

    struct_playlist.clear();

    if (backup_control.load_single(segment, _auto)) {
		
      while (segment.running) 
        wait(0);

      if (!_auto) 
        ::g_wipe.close(false, 0, 0x0000);

      if (segment.success) {
        // struct内のheaderチェックを行う
        local res = check_header(struct_playlist);
        if (res) {
          // playertaskにデータを反映
          res = this.to_playertask(struct_playlist);
          if (res)  {
            backup_control.clear_storage_reselected(segment); // ロードしたのでストレージ選択後の上書き確認用フラグをクリアする
            ret = true;
          }
        }
      }
      else {
        printf("segment.%s() failed ...\n", _auto ? "autoload" : "singleload");
        if (segment.broken) {
          ::result_dialog("NoticeMsg__CONFIRM_BROKEN_SAVE_DATA");
        }
      }

    }

    // structのメモリ解放
    if (backup_control.can_purge_struct) 
      struct_playlist.purge();

    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }

  // ----------------------------------
  // デリート（playlist用）
  // ----------------------------------
  function delete_playlist(_auto) {
    local ret = false;

    if (!::g_emu_task)
      return ret;

    if (!backup_control || !backup_control.is_init()) 
      return ret;

    // セーブ/ロード 前処理
    backup_control.pre_process();

    print("start delete_playlist() \n");

    if (!_auto) 
      ::g_wipe.open(false, FRAME_SAVELOAD_WIPE, 0x00c0);

    local segment = backup_control.get_backup_segment(seg_type);

    if (_auto) 
      segment.autodelete();	// PS3専用？
    else 
      segment.singledelete();
		
    while (segment.running) 
      wait(0);
		
    if (segment.success) 
      ret = true;

    if (!_auto) 
      ::g_wipe.close(false, 0, 0x0000);

    // セーブ/ロード 後処理
    backup_control.post_process();

    return ret;
  }

  // ----------------------------------
  // 既存チェック（playlist用）
  // ----------------------------------
  function check_exist_playlist() {
    local ret = false;

    local backup_control = get_backup_control(seg_type);
    if (!backup_control || !backup_control.is_init()) 
      return ret;

    print("start check_exist_playlist() \n");

    local segment = backup_control.get_backup_segment(seg_type);

    segment.existentcheck();
    while (segment.running) 
      wait(0);

    if (segment.success) {
      print("segment.existentcheck() ... success!\n");
      ret = true;
    }

    return ret;
  }

  // ----------------------------------
  // 
  // ----------------------------------
  function autosave_playlist() {
    local ret = false;

    local msgKey = "NoticeMsg__AUTO_SAVING_PLAYLIST";
    local errKey = [
                    "NoticeMsg__AUTO_SAVING_PLAYLIST_FAILED",
                    ];

    while (1) {
      // autosave_waitダイアログをthreadで表示
      local autosave_dialog =  backup_control.is_autosave_dialog_put_by_system() ? null : AutosaveWaitDialog(msgKey);
      if (autosave_dialog)  {
        autosave_dialog.Start(true);
      }

      local frameCount = FrameCount();

      // autoセーブ
      ret = save_playlist(true, autosave_dialog);

      // ダイアログ表示期間の最低保証
      local remainCount = AUTOSVE_WAIT_DIALOG_WARRANTY_TIME - frameCount.count;
      if (remainCount > 0) 
        wait(remainCount-1);

      // autosave_waitダイアログclose
      if (autosave_dialog) {
        autosave_dialog.WaitEnd();
      }
      autosave_dialog = null;

      if (!ret) {
        result_dialog(errKey);
      }

      break;
    }

    return ret;
  }

  // ----------------------------------
  // 
  // ----------------------------------
  function autoload_playlist() {
    local ret = false;
    while (1) {
      // autoロード
      ret = load_playlist(true);

      break;
    }

    return ret;
  }

  // ----------------------------------
  // 過去タイトルのプレイリストをロードしてみる
  // ----------------------------------
  function autoload_playlist_old_version() {
    local ret = false;
    local segment = backup_control.get_backup_segment(seg_type);
    local fileIdLast = segment.fileId;

    for (local fileId = fileIdLast-1; fileId >= 0; fileId--) {
      segment.fileId = fileId;
      ret = this.load_playlist(true);
      if (ret)
        break;
    }

    segment.fileId = fileIdLast; // fileIdを復元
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

    local struct_playlist  = backup_control.get_backup_struct(seg_type);

    // structのメモリ解放
    if (backup_control.can_purge_struct) 
      struct_playlist.purge();
  }

};


