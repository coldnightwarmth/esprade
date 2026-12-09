//----------------------------------------------------------------------
// 初期化スクリプト
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// メインルーチン
//----------------------------------------------------------------------
// スクリプト開始
print("スクリプティング開始\n");

// XXX デバグ用
::notifyAllExceptions(1)

//----------------------------------------------------------------------

// グローバル変数
g_bootup_flag <- null;
g_systemdata <- null;
g_inputHub <- null;
g_input <- null;
g_inputHub2P <- null;
g_controller_1p <- null;
g_CommonSession <- null;
g_TitleSession <- null;
g_NetworkIsEnable <- null;
g_Availability <- null;
g_AccountId_H <- null;
g_AccountId_L <- null;
g_emu_task <- null;
g_menu_sound <- null;
g_menu_guide_manager <- null;
g_menu_bg <- null;
g_menu_nowloading <- null;
g_menu_savedata_create <- null;
g_wipe <- null;
g_common_ui_rsc <- null;
g_replay_control <- null;
g_replay_loaded <- null;
g_replay_play <- null;
g_replay_is_start <- null;
g_replay_num <- null;
g_replay_gmode <- null;
g_replay_back_state <- null;
g_replay_back_menu <- null;
g_replay_end_bypass <- null;
g_replay_download <- null;
g_replay_backver <- null;
g_ranking_manager <- null;
g_ranking_ctrl <- null;
g_network_status <- null;
g_movie_player <- null;
g_title_gadget <- null;
g_mode_gadget <- null;
g_state_struct_restart <- [null,null];
g_state_struct_restart_captured <- [null,null];
g_state_struct_restart_loaded <- null;
g_state_struct_sound_gallery <- null;
g_rsc_cache_common <- null;
g_wallpaper <- null;
g_state_quick_loaded <- null;
g_current_overdrive <- null;
g_emuver_name <- null;
g_emuver_change <- null;
g_state_struct_rewind <- null;
g_ketsui_test_force_rewind <- null;
g_ketsui_test_dynamic_training <- null;
g_ketsui_test_osarai <- null;
g_ketsui_test_ac_challenge <- null;

const BGM_SWEEP_OK = 1;

//----------------------------------------------------------------------

//----------------------------------------------------------------------
// System.getDebugBuild()の代替関数
// debugビルドでもmaster動作を確認したい場合に、戻り値をfalseにすると良い。
//----------------------------------------------------------------------
function isDebugBuild()
{
// return false; // デバッグ版時強制master動作
//  return System.getDebugBuild();
  
  return true;
}

// 製品版(MASTERバージョン)フラグ
s_is_master_build <- null;

//デバッグビルドでも無理やりマスター動作できる
//s_is_master_build <- true;

function isMasterBuild()
{
  if (s_is_master_build == null) {
    local spec = System.getSpec();
    if (spec != "win") {
      s_is_master_build = SystemEtc.getMasterBuild();
    } else {
      s_is_master_build = !::isDebugBuild() && !::is_package_not_master_version_at_release_build();
    }
  }
  return s_is_master_build;
}

function isShowDebugResourceMeter()
{
  local isShow = ::isDebugBuild();
// isShow = true; // デバッグ版時強制表示
  
  if ( !System.getDebugBuild() )
    isShow = false; // リリース版では必ず非表示

  isShow = false; // ブートメニューで表示制御できるようにしてみました
 
  return isShow;
} 

//----------------------------------------------------------------------
// ロードしたscriptをキャッシュするためのラッパー
s_loaded_script <- {};

function util_load_script(_path, _force_cache = false) 
{
  local cache_enable = !::isDebugBuild() || _force_cache;

  if ( typeof _path == "array" ) {
    ::_util_load_script_array(_path, cache_enable) ;
  }
  else {
    local exec_load = true;
    if ( cache_enable ) {
      if (_path in s_loaded_script) {
        // すでに一回ロードしていればもうしない
        exec_load = false;
      }
      else {
        s_loaded_script[_path] <- true; // キャッシュする
      }
    }

    if (exec_load) {
      system(_path);
    }
  }
}

function _util_load_script_array(_path, _cache_enable)
{
  local rsc = Resource();
  rsc.loadBinary(_path);
  while (rsc.loading) {
    wait(0);
  }
  for (local no = 0; no < _path.len(); no++) {
    local path = _path[no];
    local exec_load = true;
    if ( _cache_enable ) {
      if ( path in s_loaded_script ) {
        // すでに一回ロードしていればもうしない
        exec_load = false;
      }
      else {
        s_loaded_script[path] <- true; // キャッシュする
      }
    }

    if (exec_load) {
      rsc.exec(path);
    }
  }
}

function exec_mode_normal()
{
  local _title_prof = ::get_current_title_prof();
  if ("use_title_mode_title" in _title_prof && _title_prof.use_title_mode_title) {
    ::util_load_script( conv_path("script/title_mode_title.nut") ); // 各タイトルのタイトル
    ::title_mode_title();
  }

  if ("use_wallpaper" in _title_prof && _title_prof.use_wallpaper) {
    ::g_menu_bg.open(true);
  }

  ::util_load_script( conv_path("system/script/mode_normal.nut") ); // 各タイトルを起動
  local result = ::mode_normal(null);

  if ("use_wallpaper" in _title_prof && _title_prof.use_wallpaper) {
    ::g_menu_bg.close();
    ::g_menu_bg.pre_release();
  }

}

//起動時間を加算していくスレッド、別の場所へ行く予定
g_boot_time_thread <- null;

//----------------------------------------------------------------------
//メイン処理
//----------------------------------------------------------------------
{
/// XXX isshiki なんでもマルチスレッド化します
//モーションマルチスレッド対応、個別に制御するようにします

//NXひとまず、マルチスレッドを使わない方向で
//  if (System.getSpec() == "nx")
    if ("setDefaultMultiThread" in Motion && Motion.setDefaultMultiThread) Motion.setDefaultMultiThread(false);
//ガジェット内のモーションだけマルチスレッド化

//起動時は2Vだが、エミュの立ち上げ完了時に1Vになる
/////  System.setDrawLatency( SystemDrawLatency.MODE_2V );
  System.setDrawLatency( SystemDrawLatency.MODE_1V );
  ::g_bootup_flag = true; 	                        // 起動直後フラグの初期化（Rootでのみ行う）
  ::util_load_script( [
                       "system/script/const.nut",   // 定数を定義
                       "system/script/init_sub.nut" // 初期化処理
                       ] );

  ::init_sub();

  if (System.getSpec() == "nx") {
    local title_prof = ::get_current_title_prof();
    if ("nx_ranking_enable" in title_prof && title_prof.nx_ranking_enable)
      g_NetworkIsEnable = true;
    else
      g_NetworkIsEnable = false;
  } else {
    g_NetworkIsEnable = true;
  }

//起動時間を加算していくスレッド、9999時間までの拡張に対応しました
  local title_prof = ::get_current_title_prof();
  if ( "use_history_time_ex" in title_prof && title_prof.use_history_time_ex ) {
    g_boot_time_thread = ::fork( _thread_func_boot_time_ex );
  } else {
    g_boot_time_thread = ::fork( _thread_func_boot_time );
  }


  if (isMasterBuild() || ! ::isDebugBuild()) {
//    ::boot_menu(); // メニュー起動
//直接ノーマルモードの起動、この前にオープニングガジェットを表示するのか
    ::exec_mode_normal();
  }
  else {
// デバッグテストメニュー起動
    system(conv_path("system/script/_debug.nut"));            // デバッグメニューを起動
    system(conv_path("system/script/_bootup_test_menu.nut")); // 起動時テストメニューを起動
  }
}


//----------------------------------------------------------------------
//終了処理
//----------------------------------------------------------------------
g_ketsui_test_force_rewind = null;
g_ketsui_test_dynamic_training = null;
g_ketsui_test_osarai = null;
g_ketsui_test_ac_challenge = null;
g_state_struct_rewind = null;
g_emuver_name = null;
g_emuver_change = null;
g_current_overdrive = null;
g_state_quick_loaded = null;
g_wallpaper = null;
g_rsc_cache_common = null;
g_state_struct_sound_gallery = null;
g_state_struct_restart_loaded = null;
g_state_struct_restart_captured = [null,null];
g_state_struct_restart = [null,null];
g_mode_gadget = null;
g_title_gadget = null;
g_movie_player = null;
g_network_status = null;
g_ranking_ctrl = null;
g_ranking_manager = null;
g_replay_backver = null;
g_replay_download = null;
g_replay_end_bypass = null;
g_replay_back_menu = null;
g_replay_back_state = null;
g_replay_gmode = null;
g_replay_num = null;
g_replay_is_start = null;
g_replay_play = null;
g_replay_loaded = null;
g_common_ui_rsc = null;
g_replay_control = null;
g_wipe = null;
g_menu_savedata_create = null;
g_menu_nowloading = null;
g_menu_bg = null;
g_menu_guide_manager = null;
g_menu_sound = null;
g_emu_task = null;
g_AccountId_L = null;
g_AccountId_H = null;
g_Availability = null;
g_NetworkIsEnable = null;
g_TitleSession = null;
g_CommonSession = null;
g_controller_1p = null;
g_inputHub2P = null;
g_input = null;
g_inputHub = null;
g_systemdata = null;
g_bootup_flag = null;

//----------------------------------------------------------------------
