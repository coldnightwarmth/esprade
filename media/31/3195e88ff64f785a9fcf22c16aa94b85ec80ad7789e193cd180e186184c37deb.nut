
// ----

enum PlayReplayInfoLocation {
  UPPER, 
  LOWER,
  HIDE,

  NUM
};

enum PlayReplayPadLocation { // menu.inc中の定義と合わせる
  UPPER, 
  LOWER,
  UPPER_4_3, 
  LOWER_4_3,
  HIDE,

  NUM
};

enum PlayReplayTimeMotion {
  CURRENT,
  TOTAL,

  NUM
};

enum PlayReplayMotionParam {
  HIDE,
  SHOW,
};

// ----

class PlayReplay {
  m_input              = ::g_input;

  m_replay_mode        = 0;
  m_replay_disp        = true;
  m_init_flg           = false;

  m_valid_input_mask   = null;

  m_volume_bgm        = null;
  m_volume_se         = null;

  m_replay_fast_max    = 0;
  m_replay_slow_max    = 5;

  // 停止画面をなくす為のTRC対策アニメーショ表示用
  m_dialog           = null;
  m_iconcnt          = null;
  m_iconpos_x        = null;
  m_iconpos_y        = null;

  m_repeat_setter    = null;
  m_screen_saver     = null;

  m_is_set_anchor    = false;
  m_is_recording     = false;
  m_config            = null;
  m_enable_movie_upload = false;
  m_enable_image_upload = false;
  m_pausing             = false;

  constructor(_disable_sns = false)  {
    m_valid_input_mask  = (KEY.DIRECTION | KEY.A | KEY.B | KEY.X | KEY.Y | KEY.L | KEY.R | KEY.L2 | KEY.R2);
    m_pausing           = false;
    m_replay_fast_max   = 8 - 1;

    this._init_icon();  // iconの初期化

    m_repeat_setter = null;
    m_is_set_anchor = false;
    m_is_recording = false;
    m_config = ::util_load_config(conv_path("config/replay_play.psb"));

    m_volume_bgm = ::g_emu_task.getAttribute("s-bgm_vol");
    m_volume_se  = ::g_emu_task.getAttribute("s-se_vol");
  }

  // iconの初期化
  function _init_icon() {
    m_dialog = NoticeDialog();
    m_dialog.init();
    m_dialog.layer.visible = true;

    local bounds = SystemEtc.getSafeScreenBounds();
    local invert = 1.0 / m_dialog.layer.getFitScale();
    foreach (key, val in bounds) {
      bounds[key] *= invert;
    }
    m_iconpos_x        = -(bounds.width /2)+48;
    m_iconpos_y        =  (bounds.height/2)-48;

    m_iconcnt = 10 * 60;
  }

  //------------------------------------------------------------------------
  // 初期化済みか
  //------------------------------------------------------------------------
  function is_initialized() {
    return m_init_flg;
  }

  //------------------------------------------------------------------------
  // 初期化
  //------------------------------------------------------------------------
  function init(disp_pos = PlayReplayInfoLocation.UPPER) {
    local path_list = [];
    local controller_motion_path = conv_path("system/motion/replay_play.psb");
    path_list.append(controller_motion_path);

    m_screen_saver = EnableScreenSaverRegion(false);

//オートリピートを十字キーだけにします
    m_repeat_setter = m_input.createKeyRepeatSetter(KEY.DIRECTION , FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

    ::g_emu_task.capturePlayReplayAnchor(); // 録画開始位置を先頭に初期化しておく

    m_init_flg = true;
  }

  //------------------------------------------------------------------------
  // 外部でリプレイ再生をリセットしたら呼んでもらう処理
  //------------------------------------------------------------------------
  function reseted_play_replay() {
    printf("PlayReplay:: reseted play replay\n");
    m_replay_mode = PlayReplayMode.PAUSE;
  }

  // guideKeyを決定する
  function _decide_guideKey() {
    local guideKey = null;

    // MEMO : 
    // 【重要】基本的にモード発行1フレ後にモード完了する
    // 
    // 再生が継続されるモード(モードも継続する)
    //     ・PLAY
    //     ・SLOW
    //     ・FAST_FORWARD
    // モード完了後にPLAYモードに移行するモード
    //     ×RESET 
    // モード完了後にPAUSEモードに移行するモード
    //     ・FRAMESTEP
    //     ×JUMP_FORWARD (ただし空回し中はJUMP_FORWARDを継続する)
    //     ×REWIND 
    // 
    // × : PSP未対応

    switch ( ::g_emu_task.getPlayReplayMode() ) {
    case PlayReplayMode.PAUSE:
    case PlayReplayMode.FRAMESTEP:
    case PlayReplayMode.JUMP_FORWARD:
    case PlayReplayMode.REWIND:
      guideKey = "GuideBody__REPLAY_PLAY_PAUSE";
      break;

    default:
      guideKey = "GuideBody__REPLAY_PLAY_PLAY";
    }

    return guideKey;
  }

  // 
  function _sound_onoff(vol_bgm, vol_se, _f = true) {
    ::g_emu_task.setAttribute("s-bgm_vol", vol_bgm);
    ::g_emu_task.setAttribute("s-se_vol" , vol_se);
    if(_f) ::g_emu_task.setPauseSoundOnly(!vol_bgm ? true : false);
  }

  // リプレイ再生キー制御
  function _control() {
// システム要求によるポーズ
    if (SystemEtc.IsNeedPausing() && ::g_emu_task.getPlayReplayMode() != PlayReplayMode.PAUSE) {
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.PAUSE);
      _sound_onoff(0, 0);
      SystemEtc.setEnableScreenSaver(true);
      return true;
    }

    // 有効なキーが何も押されていない
    if (!m_input.keyPressed(m_valid_input_mask)) 
      return false;

    if (m_input.keyPressed(KEY.A)) {
      // ポーズ/ポーズ解除
      switch (::g_emu_task.getPlayReplayMode()) {
      case PlayReplayMode.PAUSE:
        //ポーズ中に押したら通常再生に
        ::g_emu_task.setPlayReplayMode(PlayReplayMode.PLAY);
        _sound_onoff(m_volume_bgm, m_volume_se);
        ::g_emu_task.setPlayReplayFastForwardSpeed(0);
        ::g_emu_task.setPlayReplaySlowExp(0);
        ::g_emu_task.setPlayReplayFastForwardSpeed(0);
        ::g_emu_task.setPlayReplaySlowExp(0);
        SystemEtc.setEnableScreenSaver(false);
        break;

      default:
        //それ以外のときはポーズ
        ::g_emu_task.setPlayReplayMode(PlayReplayMode.PAUSE);
//        ::g_emu_task.setPlayReplayFastForwardSpeed(0);
//        ::g_emu_task.setPlayReplaySlowExp(0);
        _sound_onoff(0, 0);
        SystemEtc.setEnableScreenSaver(true);
        break;
      }
    }
    else if (m_input.keyPressed(KEY.B)) {
      // 終了、リプレイメニュー表示
    }
    else  if (m_input.keyPressed(KEY.RIGHT)) {
      this._control_forward();
    }
    else  if (m_input.keyPressed(KEY.LEFT)) {
      this._control_backward();
    }
    else  if (m_input.keyPressed(KEY.R) || m_input.keyPressed(KEY.R2)) {
      // 前方ジャンプ
      _sound_onoff(0, 0);
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.JUMP_FORWARD);
      if ( ::g_emu_task.getPlayReplayMode() == PlayReplayMode.JUMP_FORWARD) {
      }
    }
    else if (m_input.keyPressed(KEY.L) || m_input.keyPressed(KEY.L2)) {
      // 巻き戻す(後方ジャンプ)
      _sound_onoff(0, 0);
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.REWIND);
      if ( ::g_emu_task.getPlayReplayMode() == PlayReplayMode.REWIND) {
      }
    }

    return true;
  }

  function _control_forward() {
    switch( ::g_emu_task.getPlayReplayMode() ) {
    case PlayReplayMode.PAUSE:
      // ポーズ中は１フレームだけ進む
      _sound_onoff(0, 0);
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.FRAMESTEP);
      ::g_emu_task.pause = true;
      wait(0);
      ::g_emu_task.pause = false;
      break;

    case PlayReplayMode.FAST_FORWARD:
      // 早送り中なら更に加速
      {
        local spd = ::g_emu_task.getPlayReplayFastForwardSpeed();
        spd += 2;
        if ( spd <= m_replay_fast_max ) {
          ::g_emu_task.setPlayReplayFastForwardSpeed(spd);
        }
      }
      break;

    case PlayReplayMode.SLOW:
      // スロー再生中ならWait指数減少
      {
        local slow = ::g_emu_task.getPlayReplaySlowExp();
        slow -= 2;
        if ( slow >= 0 ) {
          ::g_emu_task.setPlayReplaySlowExp(slow);
          if ( slow == 0 ) {
            //通常再生に戻す
            ::g_emu_task.setPlayReplayMode(PlayReplayMode.PLAY);
            ::g_emu_task.setPlayReplayFastForwardSpeed(0);
            ::g_emu_task.setPlayReplaySlowExp(0);
            _sound_onoff(m_volume_bgm, m_volume_se);
          }
        }
      }
      break;

    default:
      // 早送りに変更
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.FAST_FORWARD);
      ::g_emu_task.setPlayReplayFastForwardSpeed(2);
      break;
    }
  }

  function _control_backward() {
    switch( ::g_emu_task.getPlayReplayMode() ) {
    case PlayReplayMode.PAUSE:
      // ポーズ中は無反応
      break;

    case PlayReplayMode.FAST_FORWARD:
      // 早送り中なら減速
      {
        local spd = ::g_emu_task.getPlayReplayFastForwardSpeed();
        spd -= 2;
        if ( spd >= 0 ) {
          ::g_emu_task.setPlayReplayFastForwardSpeed(spd);
          if ( spd == 0 ) {
            //通常再生に戻す
            ::g_emu_task.setPlayReplayMode(PlayReplayMode.PLAY);
            ::g_emu_task.setPlayReplayFastForwardSpeed(0);
            ::g_emu_task.setPlayReplaySlowExp(0);
            _sound_onoff(m_volume_bgm, m_volume_se);
          }
        }
      }
      break;

    case PlayReplayMode.SLOW:
      // スロー再生中ならWait指数増加
      {
        local slow = ::g_emu_task.getPlayReplaySlowExp();
        slow += 2;
        if ( slow <= m_replay_slow_max ) {
          ::g_emu_task.setPlayReplaySlowExp(slow);
        }
      }
      break;

    default:
      // スロー再生に変更
      ::g_emu_task.setPlayReplayMode(PlayReplayMode.SLOW);
      _sound_onoff(0, 0, false);
      ::g_emu_task.setPlayReplaySlowExp(2);
      break;
    }
  }

  // 再生ステータスの表示設定
  function _set_status_motion() {
    m_replay_mode = ::g_emu_task.getPlayReplayMode();
  }

  function _update_control() {
    local change = false;

    // リプレイ再生キー制御
    if ( this._control() ) {
      if ( m_iconcnt == 0 ) {
        m_dialog._close_icon_motion();
        m_iconcnt = 10 * 60;
      }

      change = true;
    }
    else if ( !m_replay_disp ) {
      if ( PlayReplayMode.PAUSE == ::g_emu_task.getPlayReplayMode() )  {
        if ( m_iconcnt ) {
          if ( --m_iconcnt == 0 ) {
            m_dialog._open_icon_motion();
            m_dialog.icon_motion.setCoord(m_iconpos_x, m_iconpos_y);
          }
        }
      }
    }
    return change;
  }

  //------------------------------------------------------------------------
  // 表示更新
  //------------------------------------------------------------------------
  function update(_disable_control = false, _no_update_guide = false) {
    if ( (::g_emu_task.replayMode == "play") 
         && (::g_emu_task.getPlayReplayMode() != PlayReplayMode.JUMP_FORWARD)
         && (::g_emu_task.getPlayReplayMode() != PlayReplayMode.RESET)
         ) {
      local change = false;

      if ( !_disable_control && this._update_control() )
        change = true;

      // 再生モードが変わった
      if ( m_replay_mode != ::g_emu_task.getPlayReplayMode() ) {
        // 操作ガイドの内容変更が必要かが判ればよい
        change = true;
      }

      if ( change == true ) {
        this._set_status_motion(); // m_replay_mode はここで更新
        this.pause_set( PlayReplayMode.PAUSE == m_replay_mode ); // PAUSEした場合はリプレイコントロールアニメーションも停止
      }
    }
  }

  //------------------------------------------------------------------------
  // 再生終了
  //------------------------------------------------------------------------
  function end_play() {
    this.update(false, true); // JumpForward対策

    ::g_emu_task.setPlayReplayMode(PlayReplayMode.PAUSE);
    this._set_status_motion();
    SystemEtc.setEnableScreenSaver(true);
  }

  //------------------------------------------------------------------------
  // 表示状態制御
  //------------------------------------------------------------------------
  function disp_set(disp = null) {
    if ( disp == null ) {
      disp = m_replay_disp;  // 前回の状態で再設定する
    }

    if ( disp ) {
      // 表示
      m_replay_disp = true;
    }
  }

  //------------------------------------------------------------------------
  // アニメーション制御
  //------------------------------------------------------------------------
  function pause_set(_pause) {
    m_pausing = _pause;
  }

  //------------------------------------------------------------------------
  // 閉じる
  //------------------------------------------------------------------------
  function close() {
    if ( !m_init_flg )
      return;

    m_repeat_setter   = null;
    m_screen_saver    = null;

    m_dialog          = null;

    m_init_flg        = false;
  }


  //------------------------------------------------------------------------
  function is_enable_image_capture_and_upload() {
    return m_enable_image_upload;
  }

  function is_enable_movie_record_and_upload() {
    return m_enable_movie_upload;
  }

  // 録画開始位置にアンカーを打つ
  function set_anchor_movie() {
    local set_anchor = true;
    if (m_is_set_anchor) {
      set_anchor = this._show_confirm_dialog("NoticeMsg__REPLAY_MOVIE_SET_ANCHOR_CONFIRM");
    }
    if (set_anchor) {
      m_is_set_anchor = true;
      ::g_emu_task.capturePlayReplayAnchor();

      local anchor_ratio = ::g_emu_task.playReplayAnchorFrame / ::g_emu_task.playReplayTotalFrame.tofloat();
      this._set_menu_set_variable( "start_marker::param_marker_percent", 100 * anchor_ratio );

      this._show_dialog("NoticeMsg__REPLAY_MOVIE_SET_ANCHOR");
    }
    return set_anchor;
  }

  // 録画 & アップロード処理(PS3専用)
  function record_and_upload_movie() {
    this._set_menu_set_variable( "end_marker_param", PlayReplayMotionParam.SHOW );
    this._set_menu_set_variable( "end_marker::param_marker_percent", 100 * ::g_emu_task.getReplayFrameElapsedRatio() );

    if ( this._show_confirm_dialog("NoticeMsg__REPLAY_MOVIE_START_RECORD_AND_UPLOAD_CONFIRM") ) {

      this._show_dialog("NoticeMsg__REPLAY_MOVIE_START_RECORD");

      ::g_emu_task.setPlayReplayMode(PlayReplayMode.PAUSE);

      local frame_current = ::g_emu_task.playReplayCurrentFrame;
      local frame_anchor  = ::g_emu_task.playReplayAnchorFrame;
      local frame_start   = frame_anchor;
      local frame_end     = frame_current;
      if ( frame_anchor < frame_current ) {
        ::g_emu_task.applyPlayReplayAnchor();
      }
      else {
        frame_start = frame_current;
        frame_end   = frame_anchor;
      }
      this._set_menu_set_variable( "param_cover_bar_percent", 100 * frame_start/::g_emu_task.playReplayTotalFrame.tofloat() );
      this.update(true);

      local last_pause = ::g_emu_task.pause;
      ::g_emu_task.pause = false;
      m_is_recording = true;
      local path = ::video_record_movie(m_input, ::g_emu_task, this, frame_start, frame_end);
      m_is_recording = false;
      if ( null != path ) {
        local result = ::select_dialog("Preview", m_config["param_confirm_preview"], true, true );
        local loop_end = false;
        while (!loop_end) {
          switch (result) {
          case "Upload":
            if ( !::g_CommonSession.checkLogin() ) {
//              ::result_dialog("NoticeMsg__REPLAY_NETWORK_NOT_SIGN_IN");
            }
            else {
              ::video_upload_movie(path);
            }
            loop_end = true;
            break;

          case "Preview":
//            ::result_dialog("NoticeMsg__REPLAY_MOVIE_PREVIEW_CONFIRM");
            local wipe = WipeFrame();
            wipe.init();
            wipe.setPriority(PRIORITY_EMULATOR_LAYER+1);
            wipe.open(false, FRAME_DIALOG_ZOOM, WIPE_OPACITY_MOVIE_PREVIEW);
            ::video_preview_movie(m_input, path);
            wipe.close(false, FRAME_DIALOG_ZOOM, 0);
            result = ::select_dialog("Upload", m_config["param_confirm_upload"], true, true );
            break;

          default:
            loop_end = true;
//            ::result_dialog("NoticeMsg__REPLAY_MOVIE_UPLOAD_CANCELED");
            break;
          }
        }
      }
      ::g_emu_task.pause = last_pause;
      this._set_menu_set_variable( "param_cover_bar_percent", 0 );
      this._set_menu_set_variable( "param_rec_bar_percent",   0 );
    }

    this._set_menu_set_variable( "end_marker_param", PlayReplayMotionParam.HIDE );
  }

  // 画像キャプチャ & アップロード処理(360専用)
  function capture_and_upload_image() {
    if ( this._show_confirm_dialog("NoticeMsg__REPLAY_IMAGE_CAPTURE_AND_UPLOAD_CONFIRM") ) {
      local last_pause = ::g_emu_task.pause;
      ::g_emu_task.pause = true;

      if ( !::g_CommonSession.checkLogin() ) {
//        ::result_dialog("NoticeMsg__REPLAY_NETWORK_NOT_SIGN_IN");
      }
      else {
        local bounds = System.getScreenBounds();
        local capture = Capture(util_get_menu_layerFolder(), bounds.width, bounds.height);
        capture.setOffset(bounds.width / 2, bounds.height / 2);
        capture.priority = ::g_emu_task.priority + 1;
        capture.visible = true;
        wait(0);
        capture.visible = false;
        local info = {capture = capture};
        if ( !::g_CommonSession.net.startSocialImagePost(info) ) {
//          ::result_dialog("NoticeMsg__REPLAY_IMAGE_UPLOAD_START_FAILED");
        }
        else {
          local result = null;
          do {
            result = ::g_CommonSession.net.checkSocialImagePost();
            wait(0);
          } while (result == null);
          local msg;
          switch (result) {
          case 0:  msg = "NoticeMsg__REPLAY_IMAGE_UPLOAD_COMPLETED"; break;
          case 1:  msg = "NoticeMsg__REPLAY_IMAGE_UPLOAD_CANCELED";  break;
          default: msg = "NoticeMsg__REPLAY_IMAGE_UPLOAD_FAILED";    break;
          }
//          ::result_dialog( msg );
        }
      }
      ::g_emu_task.pause = last_pause;
    }
  }

  function _set_menu_set_variable(_name, _value) {
  }
  
  function _show_dialog(_key) {
    local last_pause = ::g_emu_task.pause;
    local last_pausing = m_pausing;
    ::g_emu_task.pause = true;
    this.pause_set(true);

//    ::result_dialog(_key);

    this.pause_set(last_pausing);
    ::g_emu_task.pause = last_pause;
  }

  function _show_confirm_dialog(_key) {
    local last_pause = ::g_emu_task.pause;
    local last_pausing = m_pausing;
    ::g_emu_task.pause = true;
    this.pause_set(true);

//    local result = ::confirm_dialog(_key);
    local result = true;

    this.pause_set(last_pausing);
    ::g_emu_task.pause = last_pause;
    return result;
  }

};
