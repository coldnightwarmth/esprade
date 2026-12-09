//----------------------------------------------------------------------
// ロゴ表示シーケンス
//----------------------------------------------------------------------

function mode_logo( key_list, thread_func=null )
{
  local res_threadObj = null;
  local input = ::g_input;
  local smoothing = true;

  // 必要なリソースをロード
  local path = conv_path(CONFIG_TITLE_LOGO_PATH, ::get_package_dev_id());
  local rsc = Resource();
  rsc.load( path );
  while (rsc.loading) {
    wait(0);
  }
  local param = copy_PSBValue( rsc.find( path ).root );

  // この段階でlist上のmotionデータを全て読み込んでおく
  local rsc_array = [];
  foreach (key in key_list) {
    if ( key in param ) {
      rsc_array.append( conv_path( param[key]["motion"]["path"], ::get_package_dev_id() ) );
    }
  }
  if ( rsc_array.len() == 0 ) {
    return null; // 定義ファイル中に定義がなければすぐに終了
  }

  local rsc_motion = Resource();
  rsc_motion.load( rsc_array );
  rsc_array = null;
  while (rsc_motion.loading)
    wait(0);

  //	::g_menu_bg.visible(false);

  // 起動時初期化スレッドを起動するか？
  if (thread_func != null) {
    res_threadObj = fork( thread_func );
  }

  local pause_nowloading = false;
  // NowLoadingを非表示に
  if (g_menu_nowloading.is_open()) {
    pause_nowloading = true;
    // NowLoading表示 終了
    g_menu_nowloading.close();
  }

  // BG準備
  local bg_color_old = 0;	// 0x00RRGGBB
  local bg_color_weight = (0x000000 << 8) | MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA;

  ::g_wipe.setPriority( PRIORITY_BOOTLOGO_LAYER - 1 );


  // リストのロゴを順次表示していく

  foreach (i, key in key_list) {
    // 生成
    local logo = LogoMotion(input, smoothing);
    logo.init( param[key] );

    local bg_color = param[key]["bg_color"];
    if (bg_color_old != bg_color) 
      bg_color_old = bg_color;
    bg_color_weight = (bg_color << 8) | MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA;

    logo.open( bg_color_weight );   // 開く

    if (i+1 < key_list.len()) 
      bg_color = param[key_list[i+1]]["bg_color"];
    else 
      bg_color = 0;
    bg_color_weight = (bg_color << 8) | MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA;

    logo.close( bg_color_weight );  // 閉じる
    logo = null;                    // 削除

    wait(0);
  }

  ::g_wipe.close(false, 0, 0);
  //次に使う時のために設定を元に戻しておく
  ::g_wipe.setDefault();

  //	::g_menu_bg.visible(true);

  // 非表示にしてたNowLoadingを復元する
  if (pause_nowloading) {
    // NowLoading表示 開始
    g_menu_nowloading.setCoord(0,0);
    g_menu_nowloading.open(0, null);
  }

  // 終了かを返す
  //	return mode_exit;

  return res_threadObj;
}


function _mode_logo_warning( list )
{
  // レーティングロゴ  packageRegionに依存する
  switch ( get_package_regionTag() ) {
  case PACKAGE_REGION_USA:
    if ( SystemEtc.isShowEsrbLogo() ) {
      list.append( "ESRB" );
    }
    break;
  }

  // 3D警告ロゴ、NOCOPより先に表示する場合
  if ( ::is_package_use_3dmode_title() && SystemEtc.isShowWarning3DLogoBeforeNoCopy() )
    list.append( "WARNING_3D" );

  // WARNINGロゴ  packageRegionに依存する
  switch ( get_package_regionTag() ) {
  case PACKAGE_REGION_JAPAN:
    list.append( "WARNING_COPY" );
    break;
  }

  // 3D警告ロゴ
  if ( ::is_package_use_3dmode_title() && !SystemEtc.isShowWarning3DLogoBeforeNoCopy() )
    list.append( "WARNING_3D" );

  return list;
}

function _mode_logo_company( list )
{
  // 会社ロゴ
  list.append( "PUBLISHER" ); // PUBLISHERロゴ
  list.append( "M2" );        // M2ロゴ

  return list;
}

// ロゴ表示 (1段目)
function mode_logo_1st( thread_func=null )
{
  local res_threadObj = null;

  local list = [];
  list = _mode_logo_warning( list );   // WARNINGロゴ

  // 表示するロゴがあれば
  if (list.len()) 
    res_threadObj = mode_logo( list, thread_func ); // ロゴ表示 開始

  return res_threadObj;
}

// ロゴ表示 (2段目)
function mode_logo_2nd( thread_func=null )
{
  local res_threadObj = null;

  local list = [];
  list = _mode_logo_company( list );  // 会社ロゴ

  // 表示するロゴがあれば
  if (list.len()) 
    res_threadObj = mode_logo( list, thread_func ); // ロゴ表示 開始

  return res_threadObj;
}

// ロゴ表示 (全部入り)
function mode_logo_all( thread_func=null )
{
  local res_threadObj = null;

  printf("\tmode_logo_all : start\n\n");

  local list = [];
  list = _mode_logo_warning( list );  // WARNINGロゴ
  list = _mode_logo_company( list );  // 会社ロゴ

  // 表示するロゴがあれば
  if (list.len()) 
    res_threadObj = mode_logo( list, thread_func ); // ロゴ表示 開始

  printf("\tmode_logo_all end. res_threadObj=%s\n\n", res_threadObj);

  return res_threadObj;
}

// ゴミ掃除
function sweep_mode_logo()
{
  delete LogoMotion;
  delete mode_logo;

  delete mode_logo_1st;
  delete mode_logo_2nd;
  delete mode_logo_all;
}

// ----

class LogoMotion {
  rsc       = null;
  layer     = null;
  motion    = null;
  smoothing = null;
  input     = null;

  indicator = null;

  entry_param  = null;
  motion_param = null;
  m_fade_skipped = null;

  static anime_skip_key = (KEY.A | KEY.B | KEY.START);
  static bDebug = true;	// デバッグ機能

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor( _input, _smoothing = true) {
    input     = _input;
    smoothing = true;
    if (bDebug && ::isDebugBuild()) {
      smoothing      = _smoothing;
    }
    m_fade_skipped = false;

    _debug_init();
  }

  //------------------------------
  // （デバッグ用）
  //------------------------------
  function _debug_init() {
    if (bDebug && ::isDebugBuild()) {
    }
  }

  function _debug_end() {
    if (bDebug && ::isDebugBuild()) {
    }
  }

  function _debug_poll() {
    if (bDebug && ::isDebugBuild()) {
    }

    return( false );
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init( _entry_param ) {
    entry_param = _entry_param;
    motion_param = entry_param["motion"];

    local path = conv_path( motion_param["path"], ::get_package_dev_id() );

    // 必要なリソースをロード
    rsc = Resource();
    rsc.load( path );
    while (rsc.loading)
      wait(0);

    // レイヤを作成
    if ( ::is_screen_mode_sd4_3() && "sd_no_scaling" in entry_param && entry_param["sd_no_scaling"]) { // SDキャラ表示時レイヤーのスケーリングをしない
      layer = Layer();
      layer.smoothing = false;
    }
    else {
      layer = ScaledLayer();
      layer.smoothing = smoothing; // レイヤスムージング
    }
    layer.priority = PRIORITY_BOOTLOGO_LAYER;         // プライオリティ
    layer.registerMotionResource( rsc.find( path ) ); // レイヤにモーションリソースを登録

    // モーションを生成
    motion = Motion(layer);
    motion.visible = false;
  }

  //------------------------------
  // 開く
  //------------------------------
  function open( bg_color_weight ) {
    local chara = motion_param["chara"];
    if ( !::is_screen_mode_wide() && ("chara_sd" in motion_param) )  
      chara = motion_param["chara_sd"];

    // イン
    motion.chara = chara;	// motionキャラ名
    motion.visible = true;
    local motion_label_table = get_item_string( motion_param["play"] );
    local motion_label       = get_item_string(motion_label_table);
    motion.play(motion_label, 0);

    // bg_color用にwipeを使う
    // (呼び元でwipeのlayer.priorityは下げてある)
    if (::g_wipe.getColorWeight() != bg_color_weight) {
      ::g_wipe.setColorWeight(bg_color_weight);	// rgba
    }

    local fadein_frame = entry_param["fade_in"];
    if (fadein_frame > 0) {
      motion.opacity = 0;
      motion.animateOpacity(255, fadein_frame, 0);
      ::g_wipe.open(false, fadein_frame, 255);
    }

    local can_skip           = ("can_skip"           in entry_param) ? entry_param["can_skip"]           : false;
    local can_skip_only_fade = ("can_skip_only_fade" in entry_param) ? entry_param["can_skip_only_fade"] : false;
    local key_wait = entry_param["key_wait"];

    while ( motion.animating && !m_fade_skipped ) {
      if ( input.keyPressed(anime_skip_key) ) {
        if (can_skip || can_skip_only_fade) {
          m_fade_skipped = true;
          motion.stopAnime();
        }
      }
      wait(0);
    }
    motion.opacity = 255;
    ::g_wipe.open(false, 0, 255);

    local timer             = entry_param["disp_time"];
    local timer_skip_enable = timer;
    if ( "disp_must_time" in entry_param && !SystemEtc.isAllowIgnoreLogoDispMustTime() )
      timer_skip_enable -= entry_param["disp_must_time"];

    //タイマー以上のアニメーションがある場合も考慮
    while ( motion.playing || (--timer > 0) || key_wait ) {
      this._debug_poll(); // デバッグ用

      if ( input.keyPressed(anime_skip_key) ) {
        if (can_skip_only_fade) 
          m_fade_skipped = true;
        if ( (can_skip && timer <= timer_skip_enable) || key_wait ) 
          break;
      }
      wait(0);
    }
  }

  //------------------------------
  // 閉じる
  //------------------------------
  function close( bg_color_weight ) {
    local can_skip           = ("can_skip"           in entry_param) ? entry_param["can_skip"]           : false;
    local can_skip_only_fade = ("can_skip_only_fade" in entry_param) ? entry_param["can_skip_only_fade"] : false;
    local fadeout_frame      = entry_param["fade_out"];

    if (m_fade_skipped) {
      fadeout_frame = 0;
    }

    if (::g_wipe.getColorWeight() != bg_color_weight) {
      ::g_wipe.close(false, fadeout_frame, 0);
    }
    if (fadeout_frame > 0) {
      motion.animateOpacity(0, fadeout_frame, 0);
    }

    while ( motion.animating && !m_fade_skipped) {
      if ( input.keyPressed(anime_skip_key) ) {
        if (can_skip || can_skip_only_fade) {
          m_fade_skipped = true;
          motion.stopAnime();
        }
      }
      wait(0);
    }

    ::g_wipe.close(false, 0, 0);
    ::g_wipe.setColorWeight(bg_color_weight);

    motion.visible = false;

    motion = null;   // モーション削除
    layer = null;    // レイヤー削除
  }

  function test() {
    printf("::MenuLogo.test() : called\n");
  }

};

