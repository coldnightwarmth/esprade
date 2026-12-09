//----------------------------------------------------------------------
// スタッフクレジット
//----------------------------------------------------------------------

function mode_staff()
{
  local input = ::g_input;

  local smoothing = true;

  local staff = StaffMotion(smoothing, input, ::g_CommonSession);
  staff.init();
  staff.open();
  local result = staff.mainloop();
  staff.close();

  return result;
}

// --

class StaffMotion {
  m_layer     = null;
  m_view      = null;
  m_smoothing = null;
  m_input     = null;
  m_session   = null;

  m_param      = null;
  m_anime_icon = null;

  m_scroll_up_key   = null;
  m_scroll_down_key = null;
  m_skip      = false;
  m_game_exit = false;
  m_guide_layer = null;
  m_guide_handle = null;
  m_guide_x = null;
  m_guide_y = null;

  m_layer_black     = null;
  m_motion_black = null;

  static anime_toggle_key = (KEY.A);
  static anime_cancel_key = (KEY.B);
  static anime_skip_key   = (KEY.A|KEY.B);

  // コンストラクタ
  constructor(_smoothing, _input, _session) {
    m_smoothing = _smoothing;
    m_input     = _input;
    m_session   = _session;
  }

  // 初期化
  function init() {
    local dev_id = ::get_package_dev_id();
    local path = conv_path("config/mode_staff.psb", dev_id);
    m_param = ::util_load_config(path);

    // レイヤを作成
    m_layer = ScaledLayer();
    m_layer.smoothing = m_smoothing; // レイヤスムージング

    if ( "text" in m_param ) {
      m_view = StaffConsoleView(m_layer, m_param);

    {
//printf("\nmotion black\n\n");
    // レイヤを作成
    m_layer_black = ScaledLayer();
    m_layer_black.smoothing = m_smoothing; // レイヤスムージング
//      m_layer_black.setAngleDeg(90);
//      m_layer_black.setZoom(0.95);

      local staff_black_motion_path = conv_path( "motion/title_staffcredit_v.psb");
      local rsc = Resource();
      rsc.load(staff_black_motion_path);
      while (rsc.loading) wait(0);
      m_layer_black.registerMotionResource(rsc.find(staff_black_motion_path)); // レイヤにモーションリソースを登録

      m_motion_black = Motion(m_layer_black);
      m_motion_black.setVisible(true);
//      m_motion_black.setRotate(90);
//      m_motion_black.setCoord(90,200);
      m_motion_black.setChara( "garegga_credit" );
      m_motion_black.play( "stand", 0 );

      m_motion_black.setVariable("rotate",1);

    }

    }
    else if ( "motion" in m_param ) {
      m_view = StaffMotionView(m_layer, m_param);  // モーションを生成




      // アニメーションiconの有無を判定
      if (   ("manual_scroll_icon" in m_param) 
             && ("chara" in m_param["manual_scroll_icon"]) 
             && (typeof(m_param["manual_scroll_icon"]["chara"]) == "string") 
             && (m_param["manual_scroll_icon"]["chara"].len() > 0) 
             ) {
        // モーションを生成
        m_anime_icon = Motion(m_layer);
        m_anime_icon.visible = false;
        m_anime_icon.chara = m_param["manual_scroll_icon"]["chara"];
        m_anime_icon.play( m_param["manual_scroll_icon"]["play"], 0 );
      }
    }

    // 手動スクロール入力
    if (m_param["manual_scroll_input"]["invert"]) {
      // テキストエディタ等とは逆入力
      m_scroll_up_key   = KEY.DOWN;
      m_scroll_down_key = KEY.UP;
    }
    else {
      // テキストエディタ等と同じ
      m_scroll_up_key   = KEY.UP;
      m_scroll_down_key = KEY.DOWN;
    }

  }

  // 開く
  function open() {
    // イン
    m_view.top = m_param["init_pos"];

    if (m_param["fade_in"] > 0) 
      m_view.opacity = 0;

    m_view.visible = true;
    wait(0);

//title_profにBGM記述するようにしました
    local title_prof = get_current_title_prof();
    if ("mode_staff_bgm" in  title_prof) {
      ::g_menu_sound.setup_bgm(title_prof.mode_staff_bgm);
      if (!::g_menu_sound.is_bgm_setuped()) wait(0);
      ::g_menu_sound.play_bgm();
    }

    m_skip = false;
    m_game_exit = false;

    this._init_guide();

    // フェードイン
    if (m_param["fade_in"] > 0) {
      local timer = m_param["fade_in"];
      m_view.animateOpacity(255, timer, 0);
      wait(0);
      while (--timer && m_skip == false) {
        if ( this._check_input_and_session(anime_skip_key) ) 
          m_skip = true;
        wait(0);
      }
    }
  }

  function _init_guide() {
    if ( "guide" in m_param ) {
      m_guide_layer = ScaledLayer();
      m_guide_layer.smoothing = m_smoothing;
      m_guide_x      = "pos_x"    in m_param["guide"] ? m_param["guide"]["pos_x"]    : SCREEN_XSIZE/2*0.8*3/4;
      m_guide_y      = "pos_y"    in m_param["guide"] ? m_param["guide"]["pos_y"]    : SCREEN_YSIZE/2*0.8;
      local vertical = "vertical" in m_param["guide"] ? m_param["guide"]["vertical"] : false;
      local add_y    = "add_y"    in m_param["guide"] ? m_param["guide"]["add_y"]    : 0;
      m_guide_handle = ::g_menu_guide_manager.push_create(m_guide_layer, m_param["guide"]["guideKey"], m_guide_x, m_guide_y, vertical, true, add_y);
    }
  }

  function _del_guide() {
    if (m_guide_handle) {
      ::g_menu_guide_manager.pop_delete(m_guide_handle);
      m_guide_handle = null;
    }
  }

  function _check_input_and_session(_key) {

    if (System.getSpec() == "nx")
      m_game_exit = false;
    else
      m_game_exit = m_session.wait_check();
    return m_game_exit || m_input.keyPressed(_key);
  }

  function _animate_view(_view, target) {
    local size = fabs(target - _view.top);
    local frame = size / m_param["auto_scroll_add"];
    _view.animateCoord(_view.left, target, frame, 0);
  }

  function _is_analog_down(_input) {
    local is_down = (m_scroll_down_key == KEY.DOWN && _input.getAnalogStickY() > 0)
      || (m_scroll_down_key == KEY.UP && _input.getAnalogStickY() < 0);
    return is_down;
  }

  function _is_analog_up(_input) {
    local is_up = (m_scroll_up_key == KEY.DOWN && _input.getAnalogStickY() > 0)
      || (m_scroll_up_key == KEY.UP && _input.getAnalogStickY() < 0);
    return is_up;
  }

  // 
  function mainloop() {
    // autoスクロール
    local top    = 0;
    local layer_name_bottom = "bottom_center";
    local bottom = m_view.get_scroll_bottom() - m_view.top;
    local size = abs(bottom - top);
    printf("top    : %d\n", top);
    printf("bottom : %d\n", bottom);

    if (m_skip == false) {
      this._animate_view(m_view, -bottom);
    }
    wait(0);

    local guide_vanish_control = null;
    local guide_thread = null;
    if (m_guide_handle) {
      guide_vanish_control = MenuAutoVanishControl(m_guide_layer, m_guide_handle, null, m_guide_y);
      guide_thread = ::fork( guide_vanish_control.thread_func.bindenv(guide_vanish_control) );
    }
    local free_move = 0;
    local scroll_d = m_param["manual_scroll_add"]["digital"];
    local scroll_a = m_param["manual_scroll_add"]["analog"];
    while (
           ( m_view.animating || free_move )
           && !m_skip
           ) {
      if (m_input.key(m_scroll_down_key) || this._is_analog_down(m_input) ) {
        if (guide_vanish_control)
          guide_vanish_control.keep_alive();
        if (free_move == 0) {
          free_move = 1;
          m_view.stopAnime();
          if (m_anime_icon) m_anime_icon.visible = true;
        }
        if (m_input.getAnalogStickY())
          m_view.top -= scroll_a * fabs(m_input.getAnalogStickY());
        else 
          m_view.top -= scroll_d;
        if ( m_view.top < -size ) {
          m_view.top = -size;
        }
      }
      else if ( (m_input.key(m_scroll_up_key) || this._is_analog_up(m_input) ) && ( m_view.top <= top ) ) {
        if (guide_vanish_control)
          guide_vanish_control.keep_alive();
        if (free_move == 0) {
          free_move = 1;
          m_view.stopAnime();
          if (m_anime_icon) m_anime_icon.visible = true;
        }
        if (m_input.getAnalogStickY())
          m_view.top += scroll_a * fabs(m_input.getAnalogStickY());
        else 
          m_view.top += scroll_d;
        if ( m_view.top > top ) {
          m_view.top = top;
        }
      }
      else if (m_input.keyPressed(anime_toggle_key)) {
        if (guide_vanish_control)
          guide_vanish_control.keep_alive();
        if (free_move == 0) {
          free_move = 1;
          m_view.stopAnime();
          if (m_anime_icon) m_anime_icon.visible = true;
        }
        else {
          free_move = 0;
          this._animate_view(m_view, -bottom );
        }
      } else {
        free_move = 0;
        this._animate_view(m_view, -bottom );
      }

      if (free_move) {
        m_view.top = m_view.top.tointeger(); // 停止時に見え方が汚くなるので、表示位置を整数位置に補正する
      }

      if ( this._check_input_and_session(anime_cancel_key) ) {
        ::g_menu_sound.on_back();  // SE再生
        m_skip = true;
      }

      wait(0);
    }

    if (!m_skip) {
      // 自然停止した際のpause処理
      if (m_anime_icon && m_param["manual_scroll_icon"]["on_auto_scroll_end"]) { // アニメiconをautoスクロール終了時にも表示する？
        m_anime_icon.visible = true;
      }

      local timer = m_param["auto_scroll_end_interval"];
      while (--timer) {
        if ( this._check_input_and_session(anime_skip_key) ) 
          break;

        wait(0);
      }
    }

    if (guide_thread)
      guide_thread.exit();

    return m_game_exit;
  }

  // 閉じる
  function close() {
    this._del_guide();

    if (m_param["fade_out"] > 0) {
      local timer = m_game_exit ? 1 : m_param["fade_out"];
      m_view.animateOpacity(0, timer, 0);
      if (m_anime_icon && m_anime_icon.visible) 
        m_anime_icon.animateOpacity(0, timer, 0);
      wait(0);

      while (--timer > 0)
        wait(0);
    }

    m_view.visible = false;
    if (m_anime_icon) 
      m_anime_icon.visible = false;

    m_param      = null;
    m_anime_icon = null;
    m_view       = null;
    m_layer      = null;

    ::g_menu_sound.stop_bgm_all();
  }
};

// --

class StaffMotionView extends Motion {

  m_param = null;

  constructor(_layer, _param) {
    m_param = _param;
    local dev_id = ::get_package_dev_id();
    local staff_motion_path = conv_path( ::get_motion_path_by_environment(m_param["motion"]["basename"]), dev_id );
    local rsc = Resource();
    rsc.load(staff_motion_path);
    while (rsc.loading)
      wait(0);

    _layer.registerMotionResource(rsc.find(staff_motion_path)); // レイヤにモーションリソースを登録
    ::Motion.constructor(_layer);
    ::Motion.setVisible(false);
    ::Motion.setChara( m_param["motion"]["chara"] );
    ::Motion.play( m_param["motion"]["label"], 0 );
  }

  function get_scroll_bottom() {
    local getter = ::Motion.getLayerGetter(m_param["bottom_center"]);
    if (getter) 
      return getter.top;
    else 
      return ::Motion.getTop();
  }

};

// --

class StaffConsoleView extends Console {

  m_param = null;

  constructor(_layer, _param) {
    m_param = _param;

    local dev_id = ::get_package_dev_id();
    local font_path = conv_path( "font" in m_param["text"] ? m_param["text"]["font"] : MENU_MULTI_FONT_PATH, dev_id );
    local text_path = conv_path( ::get_item_string(m_param["text"]["file"]), dev_id );
    local width     = "width" in m_param["text"] ? m_param["text"]["width"] : SCREEN_XSIZE*3/4*0.8;
    local rsc = Resource();
    rsc.load(font_path, text_path);
    while (rsc.loading)
      wait(0);

    local font  = rsc.find(font_path);
    local texts = rsc.find(text_path)["root"]["text"];
    local offset_x = -width/2;
    local space_y = ( "space_y" in m_param["text"] ) ? m_param["text"]["space_y"] : 0;
    local height = texts.len() * ( this._calc_font_h(_layer, font) + space_y);
    printf("height=%s\n", height);

    ::Console.constructor(_layer, font, width, height);

    if ( "centering" in m_param["text"] && m_param["text"]["centering"] ) {
      ::Console.setAlignment(CONSOLE.ALIGNMENT_CENTER);
    }
    ::Console.setSpaceY( space_y );
    ::Console.setRecognizeTag( true ); // タグ解釈：あり

    ::Console.setCoord(offset_x, 0);
    for (local no = 0; no < texts.len(); no++) {
      ::Console.print( texts[no] );
    } 
    ::Console.setVisible(false);
  }

  function get_scroll_bottom() {
    return ::Console.getDrawnHeight() - SCREEN_YSIZE/2;
  }

  function _calc_font_h(_layer, _font) {
    local indicator = Indicator(_layer, _font);
    return indicator.fontMaxSizeY;
  }

};
