// class定義をnamespace的に使う
// (関数削除を簡単にするため)

// ----

class BootInit {
  m_systemdata_init_result = null;
};

// bypassチェック
function BootInit::check_bypass(can_menu_bypass, can_boot_attr=true)
{
  return ::check_bypass(can_menu_bypass, can_boot_attr);
}

// ロゴ表示に必要な最低限のシステム初期化関数
function BootInit::init_system_1st()
{
  printf("-------- init_system_1st() : start\n");

  if (::isShowDebugResourceMeter()) 
    System.setResourceMeter(true);

  ::util_load_script( [
                       "system/script/utils.nut",           // ユーティリティ関数を定義
                       "system/script/init_specdepend.nut", // プラットフォーム依存の初期化関数を定義
                       "system/script/game_content.nut",    // ゲームコンテンツ関連、以降conv_path使用可能
                       "system/script/wipe.nut"             // 画面フェード、NowLoadingを定義・生成
                       ] );


  ::create_layer_folders();
  ::init_game_content();

  system(conv_path("script/title_const.nut"));  // タイトル個別定義スクリプトをロード

  ::init_wipe_and_nowloading();

  ::g_inputHub = InputHubDM();
  ::g_inputHub.buttonBehavior = true;  // 決定ボタン自動入れ替え：ON
  ::g_inputHub.setDirectionMerge(DirectionMergeFlag.ALL); // 方向入力マージ：ON
  ::g_input = ::g_inputHub.totalInput(); // Hub内の全てのInputをいっぺんに扱う、特殊なInput
  ::g_inputHub2P = InputHubDM();
  ::g_inputHub2P.buttonBehavior = true;  // 決定ボタン自動入れ替え：ON
  ::g_inputHub2P.setDirectionMerge(DirectionMergeFlag.ALL); // 方向入力マージ：ON
//むだ  ::g_inputHub2P.set2PBind(); // 2Pへのバインド

  ::g_controller_1p = 0;  // 1Pのデフォはコントローラ１

  printf("-------- init_system_1st() : done\n");
}

// 分断化を避けるため先に最小限ロードするもの
function BootInit::init_system_preload()
{
  printf("-------- init_system_preload() : start\n");

  ::util_load_script( [
                       conv_path("system/script/medal_system.nut"),    // 実績管理を定義、インストール
                       conv_path("system/script/preload.nut"),         // 常駐リソースのload
                       conv_path("system/script/menu_sound.nut"),      // メニュー用サウンドを定義
//                       conv_path("system/script/menu_guide.nut")       // メニュー操作ガイドを定義
                       ] );

  ::init_medal_system();
  ::preload();
  ::init_menu_sound();

  printf("-------- init_system_preload() : done\n");
}

// systemデータの初期化
function BootInit::init_system_create_systemdata()
{
  printf("-------- init_system_create_systemdata() : start\n");

  local files = [ 
                 conv_path("system/script/emulator_sram.nut"), // エミュレータ関連systemデータ
                 conv_path("system/script/emulator_attr.nut"), // エミュレータ関連systemデータ
                 conv_path("system/script/backup.nut"),
                 conv_path("system/script/backup_specdepend.nut"),

                 conv_path("system/script/systemdata.nut"),
                 conv_path("system/script/systemdata_saveload.nut"),
                 conv_path("system/script/systemdata_setting_pad.nut"),
                 conv_path("system/script/systemdata_setting_etc.nut"),
                 conv_path("system/script/systemdata_setting_screen.nut"),
                 conv_path("system/script/systemdata_setting_sound.nut"),
                 conv_path("system/script/systemdata_setting_savedata.nut"),
                 conv_path("system/script/systemdata_setting_network.nut"),
                 conv_path("system/script/systemdata_setting_game.nut"),
                 conv_path("system/script/systemdata_setting_gadget.nut"),
                 conv_path("system/script/systemdata_setting_system_setting.nut"),
                 conv_path("system/script/systemdata_setting_game_setting.nut"),
                 conv_path("system/script/systemdata_backup_flags.nut"),
                 conv_path("system/script/systemdata_window_info.nut"),
                 conv_path("system/script/systemdata_work_medal.nut"),
                 conv_path("system/script/systemdata_work_history.nut"),
                 conv_path("system/script/systemdata_work_ranking.nut"),
                 conv_path("system/script/systemdata_sram_data.nut"),

                 conv_path("system/script/motion_dialog.nut")
                  ];
  if ( ::get_config_use_purchase_record() ) {
    files.append(conv_path("system/script/systemdata_purchase_record.nut"));
  }
  files.append(conv_path("system/script/menu_setting_subitem.nut"));
  ::util_load_script(files);

/*
  // メニュー操作ガイドManagerを生成（グローバル）
  ::g_menu_guide_manager = MenuGuideManager();
  ::g_menu_guide_manager.init();
*/

  // backup関連セットアップ
  if ( SystemEtc.isSupportBackup() ) {
    setup_backup_control();
    if (! ::isDebugBuild()) 
      setup_backup_control = null;
  }

//セッティングゲームに関するパラメータ初期化
  ::system_data_setting_game_init();


  // システムデータ管理を生成（グローバル）
  ::g_systemdata = SystemData();
  ::g_systemdata.init(); // システムデータ初期化

  ::load_ui_common_motion();

  // リプレイロード済みフラグ
  ::g_replay_loaded = false;

  printf("-------- init_system_create_systemdata() : done\n");
}

// ネットワーク関連の初期化
function BootInit::init_network()
{
  ::util_load_script( [ 
                       conv_path("system/script/session_base.nut"),
                       conv_path("system/script/session_common.nut"),
                       conv_path("system/script/session_specdepend.nut"),
                       conv_path("system/script/session_rule.nut"),
                       conv_path("system/script/ranking_manager.nut"),
                       conv_path("system/script/ranking_manager_specdepend.nut")
                       conv_path("system/script/ranking_ctrl.nut"),
                       conv_path(SCRIPT_VIEW_RANKING_PATH),
                        ] );

  if (System.getSpec() == "nx") {
    local title_prof = ::get_current_title_prof();
    if (!("nx_ranking_enable" in title_prof && title_prof.nx_ranking_enable)) return;
  }

  // 共通なセッション関連
  ::init_title_session();  // タイトル依存なセッション関連 生成（グローバル）（本来はタイトルが決定してから生成）
  ::init_common_session(); // 共通なセッション関連 生成（グローバル）
}

// systemデータのオートロードに必要な最低限のシステム初期化スクリプトのロード
function BootInit::init_system_prepare_for_autoload()
{
  printf("-------- init_system_prepare_for_autoload() : start\n");

  ::util_load_script( [ 
                       conv_path("system/script/emulator.nut"),             // エミュレータ本体
                       conv_path("system/script/menu_frame_base.nut"),      // メニューFrameのbaseクラスを定義
                       conv_path("system/script/dialog.nut"),               // ダイアログ枠クラスを定義
                       conv_path("system/script/notice_dialog.nut"),        // 通知ダイアログを定義
                       conv_path("system/script/autosave_wait_dialog.nut"), // autosave用ダイアログを定義
                       conv_path("system/script/motion_process.nut"),       // motionシーケンス処理クラスを定義
                       conv_path("system/script/menu_bg.nut"),              // メニュー壁紙を定義
                       conv_path("system/script/popup_dialog.nut"),         // popupダイアログを定義
                       conv_path("system/script/backup_statedata.nut"),     // backup statedata ui
                       conv_path("system/script/backup_replaydata.nut")     // backup replaydata ui
                       conv_path("system/script/wallpaper.nut"),            // 壁紙を定義
                        ] );

  ::_load_menu_script();

  printf("-------- init_system_prepare_for_autoload() : done\n");
}

function _load_menu_script()
{
  ::util_load_script( [ 
                       conv_path("system/script/menu_frame_base.nut"),      // メニューFrameのbaseクラスを定義
                       conv_path("system/script/menu_info.nut"),            // メニューアイテム説明フレームを定義
                       conv_path("system/script/menu_motion.nut"),          // メニューモーションを定義
                       conv_path("system/script/menu_motion_text.nut"), 
                       conv_path("system/script/mode_base.nut"),            // MenuMotionを使った選択画面のベースクラス
                       conv_path("system/script/itemindicator.nut"),        // アイテムインジケータークラスを定義
                       conv_path("system/script/menu_setting_subitem.nut"),
                       conv_path("system/script/menu_setting.nut"),         // 設定メニューフレームを定義
                       conv_path("system/script/menu_subitem_window.nut"),  // subitem_windowフレームを定義
                       conv_path("system/script/menu_select_list.nut"),     // 選択リストメニューフレームを定義
                       conv_path("system/script/menu_title_ticker.nut"), 
                       conv_path("system/script/setting_base.nut"),         // 設定メニューのベースクラス
                       conv_path(SCRIPT_PAUSE_MAIN_PATH),                   // pauseメニュー
                       conv_path(SCRIPT_VIEW_REPLAY_PATH),                  // リプレイビュワー
                        ] );

  ::init_cursor_itemKey_default();
}

// systemデータのオートロード
function BootInit::init_system_autoload_systemdata()
{
  printf("-------- init_system_autoload_systemdata() : start\n");

  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_prohibit_update(true); // 3D信号変化対策でオープンニングが終わるまで画面設定は反映しない

  if ( !util_is_exist_title_screen() ) { // タイトル画面がある場合は、その後でロード
    m_systemdata_init_result = ::g_systemdata.init_autoload(); // システムデータautoloadを試みる
  }

  printf("-------- init_system_autoload_systemdata() : done\n");
}

// emu初期化 (systemデータのオートロード後に行う)
function BootInit::init_system_emulator()
{
  printf("-------- init_system_emulator() : start\n");

  ::util_load_script( conv_path("system/script/mode_normal.nut") ); // 先にスクリプトを読んでおきます

  if (System.getSpec() == "nx") {
    local title_prof = ::get_current_title_prof();
    if ( "nx_ranking_enable" in title_prof && title_prof.nx_ranking_enable )
      ::load_rankingviewer_script();
  } else {
    ::load_rankingviewer_script();
  }
  ::load_replayviewer_script();

  // gameRegion設定が取得可能。ここでエミュレータを初期化
  ::init_emulator();
  while (!::g_emu_task.initialized) // 初期化待ち
    wait(0);

  if ( !::util_is_exist_title_screen() ) {
    // emu_task不在なため成功しなかったシステムデータ補正/反映を行う
    ::g_systemdata.recorrect_all(true);
  }

  if ( !::isMasterBuild() && ::util_is_debug_logging_at_start() ) {
    ::g_emu_task.setEnableLogging(true); // デバッグ用ログ出力ON
  }

  printf("-------- init_system_emulator() : done\n");
}

// 最終初期化 (systemデータのオートセーブ、共有データインストールなど)
function BootInit::init_system_last()
{
  printf("-------- init_system_last() : start\n");

  ::g_menu_savedata_create = MenuNowLoading();

  if ( !util_is_exist_title_screen() ) {
    // システムデータセーブチェック
    ::g_systemdata.init_save_check( m_systemdata_init_result );
  }

//システムデータロード直後にセッティングクリアダイアログ
  ::g_systemdata.boot_setting_reset_check();


  ::g_menu_bg = MenuBG(); // メニューBGを生成（グローバル）
  init_popup_dialog();    // popupダイアログを初期化

  ::g_wallpaper = WallPaper();
  ::set_wallpaper();

  set_medal_system_emulator(); // 実績管理にエミュレータを通知

  ::backup_init_autoload_state_data();

  local _seg_tbl = ::get_replay_segment();
  local _replay_save_request = [];
  foreach (_n, _id in _seg_tbl) {
    if (!::load_replay_data(false, _n)) {
      _replay_save_request.append(_n);
    }
  }

  // 存在してない（または壊れた）リプレイファイルを生成
  printf(">>>>>>> replay save data request len : %d\n", _replay_save_request.len());
  if (_replay_save_request.len() > 0) {
    local _dialog = MotionDialogInfo();
//    _dialog.init(DIALOG_INFO_REPLAYDATA_SAVE, 0);
    _dialog.init(2, 0);
    _dialog.direct_open();
    foreach (_id in _replay_save_request) {
      printf(">>>>>>> replay save data request que : %d\n", _id);
      ::save_replay_data(true, _id);
    }
    _dialog.close();
    _dialog = null;
  }


  if (::g_menu_savedata_create.is_open()) ::g_menu_savedata_create.close();       // make_savedata表示 終了
  ::g_menu_savedata_create = null;

  printf("-------- init_system_last() : done\n");
}

//----------------------------------------------------------------------

// ロゴ表示(全部)の方をスレッドで駆動させる
function BootInit::init_all_logo_by_thread()
{
  local threadObj = null;
  local wait_count = 0;

  this.init_system_preload();
  this.init_system_create_systemdata(); // 分断化を避けるため先に初期化
  this.init_network();

/*
  // ロゴ表示 (全部)（起動後、最速で表示するためにここで行う）
  if (! isDebugBuild()) {
    local bBypass = this.check_bypass(false);

    // bypass時はロゴを飛ばす
    if (!bBypass) {
      system(conv_path("system/script/mode_logo.nut"));
      threadObj = fork( mode_logo_all ); // ロゴ表示の方をスレッド駆動する
      printf("-------- mode_logo_all() : forked\n");
    }
  }
*/

  this.init_system_prepare_for_autoload();
  this.init_system_autoload_systemdata();

  // ロゴ表示スレッド完了待ち
  if (threadObj) {
    printf("-------- wait boot sequence thread[ mode_logo_all ] : start\n");
    printf("threadObj.status : %d\n", threadObj.status);
    while ( threadObj.status != THREADSTATUS.NONE ) {
      wait_count ++;
      wait(0);
    }
    printf("-------- wait boot sequence thread[ mode_logo_all ] : done, wait_count = %d\n", wait_count);

    threadObj = null;
    wait_count = 0;
  }

  this.init_system_emulator();
}

// ----

function boot_menu()
{
  ::_load_menu_script();

  if ( !::util_is_exist_title_screen() ) {
    ::g_menu_bg.open(true);

    ::util_load_script( conv_path(SCRIPT_MODE_MAIN_PATH) );
    if ( ::isDebugBuild() )  {
      local threadObj = fork( ::_exec_mode_main );
      while ( threadObj.status != THREADSTATUS.NONE )
        wait(0);
    }
    else {
      ::_exec_mode_main();
    }

    ::g_menu_bg.close();
	::g_menu_bg.pre_release();
  }
  else {
    while (1) {
      ::util_load_script( conv_path("system/script/mode_title.nut") );
      local game_exit = ::mode_title( null );
      if (game_exit)
        break;

      system(conv_path("system/script/mode_opening.nut")); // オープニング表示
    }
  }
}

function _exec_mode_main()
{
  local retry_main = false;
  do {
    local loop_result = ::mode_main();
    retry_main = false;
    if (SessionWaitCheckResult.ACCEPT_INVITE_RESET == loop_result) // 招待を受諾してリセット
      retry_main = true; // もう一度招待ブートシーケンスでmain起動する
  } while ( retry_main );
}

// タイトル依存なセッション関連 生成（グローバル）
function init_title_session()
{
  system( conv_path("script/title_session.nut") ); // タイトル依存なセッション関連、同じクラスなのでタイトルが切り替わっても毎回ロード

  ::g_TitleSession = TitleSession( conv_path(CONFIG_TITLE_SESSION_PATH) ); // インスタンス生成
}


//----------------------------------------------------------------------
// 
//----------------------------------------------------------------------

function init_sub() 
{
  local bootInit = BootInit();

  bootInit.init_system_1st(); // システム初期化 (1段目)

  local title_prof = ::get_current_title_prof();

  ::g_menu_nowloading.setCoord(0,0);
  ::g_menu_nowloading.open(0, null); // NowLoading表示 開始

  local _thread_tips = null;
  if ( "use_tips_thread" in title_prof && title_prof.use_tips_thread ) {
    _thread_tips = ::fork( thread_nowloading_tips );
  }

  bootInit.init_all_logo_by_thread();

  bootInit.init_system_last();

  g_rsc_cache_common = ResourceCache();

  local struct_state_path    = conv_path(STRUCT_STATEDATA_PATH);

  if ( "use_title_struct_state" in title_prof && title_prof.use_title_struct_state ) {
    struct_state_path    = conv_path(TITLE_STRUCT_STATEDATA);
  }

   // 必要なリソースをロード
  local tmp_rsc = Resource();
  tmp_rsc.load( struct_state_path );
  while (tmp_rsc.loading) wait(0);

//独自にストラクトをつくるようにします
  for (local i=0;i<Restart.NUM;i++) {
    g_state_struct_restart[i] = Struct(tmp_rsc.find(struct_state_path));
    g_state_struct_restart_captured[i] = false;
  }
  g_state_struct_restart_loaded = false;
  g_state_quick_loaded = false;

  if ( "use_rewind_struct_state" in title_prof && title_prof.use_rewind_struct_state ) {
    g_state_struct_rewind = [];
    for (local i=0;i<STATE_STRUCT_REWIND_NUM;i++) {
      g_state_struct_rewind.append(Struct(tmp_rsc.find(struct_state_path)));
    }
  }

  g_current_overdrive = false;

  g_state_struct_sound_gallery = Struct(tmp_rsc.find(struct_state_path));
  g_replay_back_state = Struct(tmp_rsc.find(struct_state_path));


  if ( "use_tips_thread" in title_prof && title_prof.use_tips_thread ) {
    g_thread_nowloading_tips_stop = true;
    wait(0);
    _thread_tips = null;
  }

  ::g_menu_nowloading.close();       // NowLoading表示 終了

  if (! isDebugBuild()) {
    local bBypass = bootInit.check_bypass(true);

    // bypass時はオープニングを飛ばす
    if (!bBypass) {
      system(conv_path("system/script/mode_opening.nut")); // オープニング表示
    }
  }

  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_prohibit_update(false);      // 画面設定許可
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(::isDebugBuild()); // 現在の画面設定をシステムに反映(オートロードで省いた画面設定を反映)

//起動時にロードされたIDを初期化
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).init_only_IDs();  // IDのみ元に戻す

//  printf("init_sub end.\n");
}
