//----------------------------------------------------------------------
// モードメニュー（タイトル画面）
//----------------------------------------------------------------------

function mode_title(_menu_motion = null)
{
  ::set_medal_system_presence("PRESENCE_DEFAULT");

  local menu = MenuModeTitleScreen(_menu_motion);
  return menu.exec();
}

// ----

s_cache_menu_motion <- null;

function _mode_title_cache_menu_motion()
{
  // XXX モデルメニューのロードが遅いのでここでキャッシュ
  s_cache_menu_motion = ::create_menu_motion();
  s_cache_menu_motion.init(0, ::util_load_config( conv_path(CONFIG_MODE_MAIN_PATH) ).param);
}

// ----

class MenuModeTitleScreen {
  
  m_layer = null;
  m_config = null;
  m_rsc   = null;
  m_motion = null;
  m_menu_motion = null;
  m_cache_thread = null;
  m_bgm_thread = null;

  constructor(_menu_motion) {
    m_menu_motion = _menu_motion;
  }

  function exec() {
    local game_exit = false;
    if ( this.init() ) {
      game_exit = this.mainloop();
    }
    this._check_cache_menu_motion(); // XXX デバッグ版のみここに来る、ロードが終わっていなければ待つ
    return game_exit;
  }

  function init() {
    m_layer = ScaledLayer();
    local config_path = ::conv_checked_path( "config/mode_title.psb", ::get_package_dev_id() );
    if ( config_path ) {
      m_config = ::util_load_config(config_path);
      local motion_basename = ::get_item_string( m_config["motion_basename"] )
        local motion_path = conv_path( "motion/" + motion_basename + ".psb", ::get_package_dev_id() );
      m_rsc = Resource();
      m_rsc.load(motion_path);
      while (m_rsc.loading)
        wait(0);

      m_layer.registerMotionResource( m_rsc.find(motion_path) );
      m_motion = Motion(m_layer);
      m_motion.chara = m_config["motion_chara"];

      m_cache_thread = ::fork( ::_mode_title_cache_menu_motion );
    }

    return true;
  }

  function mainloop() {
    // local debugFrame = DebugVersionFrame(m_layer); // XXX デバッグ用バージョン表示

    this._open();

    local input = ::g_input;
    local game_exit = false;
    local loop_exit = false;
    local counter = 0;
    local timeout = (m_config && "timeout_frame" in m_config) ? m_config["timeout_frame"] : 0;
    while (!loop_exit) {
      local idle = false;
      if ( ::g_CommonSession.isInvited() ) {
        ::g_CommonSession.clearAcceptInvite();
        this._decide(false);
        this._exec_main( null );
      }
      else if ( ::g_CommonSession.isDenyInvited() ) {
        ::g_CommonSession.cancelAcceptInvited();
        ::result_dialog( "NoticeMsg__LETS_BUY", null, 0, false );
      }
      else if ( input.keyPressed(KEY.START) ) {
        local start_pad_id = ::util_get_start_pad_id(KEY.START);
        this._decide(true);
        this._exec_main(start_pad_id);
      }
      else if ( ::isDebugBuild() && input.keyPressed(KEY.B) ) {
        game_exit = true;
        break;
      }
      else {
        idle = true;
        if (timeout > 0 && ++counter >= timeout) {
          ::g_wipe.setColorWeight(MOTION_COLOR_WEIGHT_BLACK);
          ::g_wipe.open(true);
          break;
        }
      }

      if ( !idle || input.key(KEY.ALL) ) 
        counter = 0;

      wait(0);
    }

    this._close();

    return game_exit;
  }

  function _open() {
    ::g_menu_sound.setup_bgm( "bgm_title" );
    m_bgm_thread = ::fork( _bgm_start_thread.bindenv(this) );

    if (m_motion) {
      m_motion.motion = m_config["motion_label"]["stand"];
      m_motion.visible = true;
    }
    m_layer.visible = true;

    if ( ::g_wipe.getOpacity() != 0 ) 
      ::g_wipe.close(false);

    ::g_menu_bg.visible(false);
  }

  function _decide(_with_sound) {
    if (_with_sound)
      ::g_menu_sound.on_decide();

    if (m_motion) {
      m_motion.motion = m_config["motion_label"]["decide"];
    }
  }

  function _close() {
    m_bgm_thread.exit();
    m_bgm_thread = null;
    ::g_menu_sound.stop_bgm( FRAME_BGM_TITLE_FADE_OUT ); // BGM 停止

    if (m_motion) {
      m_motion.visible = false;
    }
    m_layer.visible = false;

    ::g_wipe.setDefault();
  }

  function _bgm_start_thread() {
    while ( !::g_menu_sound.is_bgm_setuped() ) 
      wait(0);

    ::g_menu_sound.play_bgm();
    ::g_menu_sound.set_bgm_volume(BGM_TITLE_VOLUME);
  }

  function _autoload_systemdata(_start_pad_id) {
    ::g_systemdata.login_game_start(_start_pad_id);
  }

  function _check_cache_menu_motion() {
    if (m_cache_thread != null && m_cache_thread.status != THREADSTATUS.NONE ) {
      ::g_menu_nowloading.open(NowLoadingTypes.NOW_LOADING); // NowLoading表示 開始
      while ( m_cache_thread.status != THREADSTATUS.NONE ) 
        wait(0);
      ::g_menu_nowloading.close(); // NowLoading表示 終了
    }
    m_cache_thread = null;
  }

  function _set_primary_controller(_start_pad_id) {
    if ( SystemEtc.isExistPrimaryController() ) {
      local primary_controller = (null == _start_pad_id) ? ::g_CommonSession.get_accept_invite_user() : _start_pad_id;
      printf("set primary controller %d\n", primary_controller);
      local flag =  ~(1 << primary_controller);
      ::g_input.setExceptBitFlag(flag);
      ::g_emu_task.setTotalInputExceptBitFlag(flag);
    }
  }

  function _unset_primary_controller() {
    if ( SystemEtc.isExistPrimaryController() ) {
      printf("unset primary controller\n");
      local flag = 0;
      ::g_input.setExceptBitFlag( flag );
      ::g_emu_task.setTotalInputExceptBitFlag( flag );
    }
  }

  function _exec_main(_start_pad_id) {
    this._set_primary_controller(_start_pad_id);
    this._autoload_systemdata(_start_pad_id);

    this._close();
    ::g_menu_bg.open(true);

    this._check_cache_menu_motion();

    ::util_load_script( conv_path(SCRIPT_MODE_MAIN_PATH) );

    if ( ::isDebugBuild() )  {
      local threadObj = fork( this._exec_main_body.bindenv(this) );
      while ( threadObj.status != THREADSTATUS.NONE )
        wait(0);
    }
    else {
      this._exec_main_body();
    }

    ::g_menu_bg.close();
    this._open();

    this._unset_primary_controller();
  }

  function _exec_main_body() {
    local retry_main = false;
    do {
      local loop_result = ::mode_main(m_menu_motion ? m_menu_motoin : s_cache_menu_motion );
      ::g_systemdata.CheckValueChangeAutosave();
      ::g_systemdata.TryAutosave();
      retry_main = false;
      if ( (SessionWaitCheckResult.ACCEPT_INVITE_RESET == loop_result) && // 招待を受諾してリセット
           ( !SystemEtc.isExistPrimaryController() || ::g_CommonSession.is_accept_invite_user_same_as_primary_user() ) // primaryユーザが変わっていない
           ) {
        retry_main = true; // もう一度招待ブートシーケンスでmain起動する
      }

    } while ( retry_main );
  }

};

// -- 

class DebugVersionFrame  {

  m_rsc       = null;
  m_indicator = null;

  constructor(_layer) {
    local font_path = conv_path(MENU_MULTI_FONT_PATH);
    m_rsc = Resource();
    m_rsc.load(font_path);
    while (m_rsc.loading)
      wait(0);
    m_indicator = Indicator(_layer, m_rsc.find(font_path));
    m_indicator.visible = true;
    m_indicator.setFontColor( 0x00000ff );

    local system_prof = ::get_system_prof();
    if ( "package_build_version" in system_prof.root ) {
      m_indicator.print( system_prof.root["package_build_version"] );
    }
    m_indicator.top  = -SCREEN_YSIZE/2*0.9;
    m_indicator.left = -m_indicator.width/2;
  }

};

