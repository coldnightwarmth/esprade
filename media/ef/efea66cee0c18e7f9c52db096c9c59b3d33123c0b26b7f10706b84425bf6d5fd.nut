//----------------------------------------------------------------------
// オープニング
//----------------------------------------------------------------------

// （コールバックを受けるためのMotion派生クラス）
class CallbackMotion extends Motion
{
  names = null;

  constructor(layer) {
    ::Motion.constructor(layer);
  }

  function onFindMotion(params) {
    if (names && params.motion in names) {
      if (names[ params.motion ] == false)
        params.motion = params.motion + "_none";
      //			print(format("onFindMotion() motion_name : %s\n", params.motion));
    }
		
    return params;
  }
};

// ----

class OpeningMotion
{
  rsc       = null;
  layer     = null;
  motion    = null;
  smoothing = null;
  input     = null;

  config = null;
  total_names = null;

  indicator = null;
  forcedAllTitle = null;

  static anime_skip_key = (KEY.A | KEY.B | KEY.START);
  static anime_fadeframe = 20;

  static debug_speed_dev = [1,0,2,4,8,16,32,64,128];
  static bDebug = true;	// デバッグ機能

  multi_font_path     = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor( _input, _smoothing = true, _forcedAllTitle = false)  {
    input              = _input;
    if ( bDebug && ::isDebugBuild() ) {
      smoothing      = _smoothing;
      forcedAllTitle = _forcedAllTitle;
    }
    else {
      smoothing      = true;
      forcedAllTitle = false;
    }

    ::g_menu_sound.setup_bgm( "bgm_logo" );
  }

  //------------------------------
  // （デバッグ用）
  //------------------------------
  function _debug_init() {
    if ( bDebug && ::isDebugBuild() ) {
      local debug_x = - SCREEN_XSIZE / 2;
      local debug_y = - SCREEN_YSIZE / 2;
      local debug_color = 0xff0000ff;
      indicator = Indicator(layer, rsc.find(multi_font_path));
      indicator.setCoord( debug_x, debug_y );
      indicator.visible = true;
      indicator.fontColor = debug_color;
    }
  }

  function _debug_end() {
    if ( bDebug && ::isDebugBuild() ) {
      indicator.visible = false;
      indicator = null;
    }
  }

  function _debug_poll() {
    if ( bDebug && ::isDebugBuild() ) {
      local speed = 0.0;
      // -1: neutral,  0～7: Right～RightTop (時計回り)
      local stick = input.getStick();
      stick += 1;
      local dev = debug_speed_dev[stick];
      if (dev) speed = 1.0 / dev;
      if (dev == 1) 
        indicator.print("");
      else 
        indicator.print(format("speed : %.06f(1/%d)", speed, dev));
      motion.speed = speed;
    }
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init() {
    // 必要なリソースをロード
	local dev_id = ::get_package_dev_id();
    multi_font_path           = conv_path(MENU_MULTI_FONT_PATH, dev_id);
    local opening_motion_path = conv_path(MENU_OPENING_MOTION_PATH, dev_id);
    local opening_config_path = conv_checked_path(CONFIG_TITLE_OPENING_PATH, dev_id);
    if ( null == opening_config_path ) {
      return false;
    }

    rsc = Resource();
    rsc.load(multi_font_path,
             opening_motion_path,
             opening_config_path);
    while (rsc.loading)
      wait(0);

    layer = ScaledLayer();       // レイヤを作成
    layer.smoothing = smoothing; // レイヤスムージング
    layer.registerMotionResource(rsc.find(opening_motion_path));  // レイヤにモーションリソースを登録

    this._debug_init();  // デバッグ用

    config = copy_PSBValue( rsc.find(opening_config_path).root.root );

    total_names = {};	// openingに含まれるタイトル
    foreach (title in config.title_list)  {
      local dev_id = get_title_dev_id( title.dev_name );
			
      local flag = false;
      if (forcedAllTitle) 
        flag = true;
      else if ( util_is_exist_title_screen() ) // タイトル画面ありでは、まだセーブデータをロードしていないため
        flag = true;
      else  if (dev_id != null && ::g_systemdata.get_data_purchase_record( dev_id ) ) {
        flag = true;
      }
      if (dev_id != null)  {
        local name = title.chara_name;
        total_names[ name ] <- flag;
      }
    }

    motion = CallbackMotion(layer);  // モーションを生成
    motion.visible = false;
    motion.names = total_names;      // 差し替え情報をCallbackMotionに設定

    if ( "variable_name_region" in config ) {
      local region_value = (get_item_string(config["variable_value_region"])).tointeger();
      motion.setVariable( config["variable_name_region"], region_value );
      printf("variable_name_region=%s\n", region_value);
    }
    if ( "variable_name_set" in config ) {
      local title_prof = get_current_title_prof();
      if ( title_prof.title.dev_name in config["variable_value_set"] ) {
        local set_value = config["variable_value_set"][title_prof.title.dev_name];
        motion.setVariable( config["variable_name_set"], set_value );
        printf("variable_name_set=%s\n", set_value);
      }
    }
    foreach (key, val in total_names)  {
      motion.setVariable(key, val ? 1 : 0); // シルエットかキャラか
    }
		
    return true;
  }

  //------------------------------
  // 開く
  //------------------------------
  function open() {
    // BGM SETUP待ち
    while ( !::g_menu_sound.is_bgm_setuped() ) {
      printf("wait bgm_is_setuped...\n");
      wait(0);
    }

    // イン
    motion.chara = config.chara_name;	// motionキャラ名
    motion.play(get_item_string(config.motion_name), 0);
    motion.visible = true;

    // BGM 再生
    ::g_menu_sound.play_bgm();
    ::g_menu_sound.set_bgm_volume(BGM_LOGO_VOLUME);
  }

  // 再生
  function mainloop() {
    while (motion.playing) {
      this._debug_poll(); // デバッグ用

      if ( input.keyPressed(anime_skip_key) || ::session_wait_check() ) 
        break;

      wait(0);
    }
  }

  //------------------------------
  // 閉じる
  //------------------------------
  function close() {
    if ( motion.playing ) {
      ::g_menu_sound.stop_bgm( anime_fadeframe ); // BGM 停止

      // アウト
      if ( this._out_is_whiteout() ) {
        ::g_wipe.setColorWeight(MOTION_COLOR_WEIGHT_WHITE);
        ::g_wipe.open(true, anime_fadeframe);
      }
      else {
        motion.animateOpacity(0, anime_fadeframe, 0);
        while (motion.animating)
          wait(0);
      }
    }
    else {
      if ( this._out_is_whiteout() ) {
        ::g_wipe.setColorWeight(MOTION_COLOR_WEIGHT_WHITE);
        ::g_wipe.open(true, anime_fadeframe);
      }
    }
    motion.visible = false;
    motion.stop();

    this._debug_end();  // デバッグ用

    // モーション削除
    motion = null;
    // レイヤー削除
    layer = null;

    rsc.unload();
    rsc = null;
  }

  function _out_is_whiteout() {
    return ("screen_out_type" in config) && (config["screen_out_type"] == "whiteout");
  }

};

// ----

function mode_opening()
{
  local input = ::g_input;
  local smoothing = true;
  local all_title = false;

  ::g_menu_bg.visible(false);
  // 生成
  local opening = OpeningMotion(input, smoothing, all_title);
  if ( opening.init() ) {
    opening.open(); // 開く
    opening.mainloop();
    opening.close(); // 閉じる
  }
  ::g_menu_bg.visible(true);
}

// 実行
mode_opening();

// メモリから消去
mode_opening = null;
delete OpeningMotion;
delete CallbackMotion;
