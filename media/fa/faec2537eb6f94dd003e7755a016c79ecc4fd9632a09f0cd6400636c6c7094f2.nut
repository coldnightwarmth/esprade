//----------------------------------------------------------------------
// メニューアイテム説明フレーム
//----------------------------------------------------------------------

const MENU_INFO_DEFAULT_FONT_H = 32;
const MENU_INFO_DEFAULT_ICON_H = 48;
const MENU_INFO_DEFAULT_LINES  = 3;

class MenuInfoFrame {
  m_rsc         = null;
  m_layer       = null;
  m_frame       = null;
  m_console     = null;

  m_icon_code    = null;
  m_guide_handle = null;

  m_draw_msgKey      = null;
  m_draw_guideKey    = null;
  m_draw_guideKeyNow = null;
  m_draw_step        = null;

  m_console_w             = null;
  m_console_h             = null;
  m_console_offset_x      = null;
  m_console_offset_y      = null;
  m_console_space_y       = null;
  m_console_prohibition_w = null;
  m_frame_w = null;
  m_frame_h = null;
  m_frame_x = null;
  m_frame_y = null;
  m_guide_offset_y = null;

  static m_margin_x       = 32;

  m_multi_font_path        = null;
  m_icon_code_path         = null;
  m_menu_info_path         = null;
  m_lines = 3;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor() 
  {
    m_draw_msgKey      = null;
    m_draw_guideKey    = null;
    m_draw_guideKeyNow = null;
    m_draw_step        = 0;

    m_console_prohibition_w = 0;

    m_multi_font_path        = conv_path(MENU_MULTI_FONT_PATH);
    m_icon_code_path         = conv_path(CONFIG_FONT_ICON_CODE_PATH);
    m_menu_info_path         = ::get_config_menu_info_path();
  }

  //------------------------------
  // パラメータ設定（内部関数）
  //------------------------------
  function _init_parameter(center_x, center_y, console_w, line, icon_h, font_h)
  {
    m_guide_offset_y   = iabs(icon_h - font_h) / 2;
    m_console_space_y  = 5;
    m_console_w        = console_w;
    m_console_h        = line * (font_h + m_console_space_y) + (max(icon_h, font_h) - m_guide_offset_y)
    m_console_offset_x = center_x;
    m_console_offset_y = center_y;
    m_frame_w = m_console_w + m_margin_x * 2;
    m_frame_h = m_console_h;
    m_frame_x = - m_frame_w / 2 + m_console_offset_x;
    m_frame_y = - m_frame_h / 2 + m_console_offset_y;
    m_console_prohibition_w = CONSOLE_PROHIBITION_WIDTH; // コンソールの横幅を禁則分だけ右に延長
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init(center_x  = 0, 
                center_y  = ((SCREEN_YSIZE*0.85 - MENU_INFO_DEFAULT_FONT_H*MENU_INFO_DEFAULT_LINES - MENU_INFO_DEFAULT_ICON_H)/2).tointeger(), 
                console_w = (SCREEN_XSIZE*3/4*0.85).tointeger(), 
                line      = MENU_INFO_DEFAULT_LINES, 
                icon_h    = MENU_INFO_DEFAULT_ICON_H, 
                font_h    = MENU_INFO_DEFAULT_FONT_H) 
  {
    // リソースロード
    m_rsc = Resource();
    m_rsc.load(m_multi_font_path
               , m_icon_code_path
               , m_menu_info_path
               , conv_path(CONFIG_TITLE_MENU_STRING_PATH) // タイトル系はタイトル切替でパス名が変わるため毎回conv_path
               );
    while (m_rsc.loading)
      wait(0);

    m_icon_code = m_rsc.find(m_icon_code_path).root.icon_code;

    m_draw_guideKey    = null;
    m_draw_guideKeyNow = null;
    m_draw_step        = 0;

    // パラメータ設定
    this._init_parameter(center_x, center_y, console_w, line, icon_h, font_h)
  }

  //------------------------------
  // 説明フレームを開く
  //------------------------------
  function open(_is_wait = true) 
  {
    // レイヤ作成
    m_layer = ScaledLayer();
    m_layer.priority  = PRIORITY_NOTIFY_LAYER; // プライオリティを極小にして絶対手前に表示されるようにする。
    m_layer.smoothing = true;
    ::register_dialog_motion_to_layer(m_layer); // レイヤに標準ダイアログモーションリソースを登録

    // コンソールを作成
    m_console = Console(m_layer, m_rsc.find(m_multi_font_path), m_console_w + m_console_prohibition_w, m_console_h);
    m_console.fontSpeed        = 0;
    m_console.scrollSpeed      = 3;
    m_console.spaceY           = m_console_space_y;
    m_console.recognizeTag     = true; // タグ解釈：あり
    m_console.prohibitionWidth = m_console_prohibition_w; // 禁則の表示に使う幅(ドット数)
    m_console.setCoord(m_console_offset_x - (m_console.width - m_console_prohibition_w) / 2,
                       m_console_offset_y - m_console.height / 2 );

    // ダイアログ枠を作成。
    m_frame = DialogFrame(m_layer, "dialog4", "stand", m_frame_x, m_frame_y, m_frame_w, m_frame_h, 192);
    m_frame.setAnimateFrame(FRAME_MENU_INFO_ZOOM);
    m_frame.setEnableAnimateSkip(true);
    m_frame.open(_is_wait);  // ダイアログ枠 表示開始。
  }

  //------------------------------
  // 説明メッセージを表示する
  // @param msgKey "menu_info.json"で定義されたメッセージ文字列のkey
  //               (packageRegion対応テーブル可)
  //               もしくはメッセージ文字列を直接
  //------------------------------
  function set(msgKey, guideKey = null, is_wait = true) 
  {
    if (!m_frame)  {
      this.open(is_wait);
    }
    else {
      m_frame.open_immediate();
    }

    if (typeof(msgKey) == "table") {
      msgKey = get_item_string(msgKey);
    }

    m_draw_msgKey   = msgKey;
    m_draw_guideKey = guideKey;

    m_console.visible = false;  // コンソール非表示
    m_draw_step = 1;
  }

  //------------------------------
  // 説明メッセージを表示する
  // （paramテーブル版）
  //------------------------------
  function set_param(param, key) 
  {
    if (key in param) {
      local msgKey   = null;
      local guideKey = null;
            
      if ("msgKey" in param[key]) 
        msgKey   = param[key].msgKey;
            
      if ("guideKey" in param[key]) {
        guideKey = param[key].guideKey;
        if ( ("state" in param[key]) && (param[key]["state"] == MenuItemStatus.GRAYOUT) ) {
          guideKey = "GuideBody__MENU_GENERAL_GRAYOUT"; // 操作不能な場合はガイドをそれ専用のものに差し替え
        }
      }
            
      this.set(msgKey, guideKey);
    }
  }

  //------------------------------
  // コンソールに文字列を表示する（内部用）
  //------------------------------
  function _print_console()
  {
    if (!m_draw_msgKey || (typeof m_draw_msgKey) != "string") 
      return;

    local msg_str = get_item_string(m_draw_msgKey, m_icon_code);

    m_console.makeEmpty();  // 文字列を空に。print()は文字列を追加する
    m_console.print( msg_str );
    m_console.visible = true;
  }

  //------------------------------
  // 操作ガイドを生成＆表示する（内部用）
  //------------------------------
  function _create_guide()
  {
    if ( m_draw_guideKey != m_draw_guideKeyNow ) {
      m_draw_guideKeyNow = m_draw_guideKey;
      m_guide_handle = ::g_menu_guide_manager.push_create(
                                                          m_layer, 
                                                          m_draw_guideKey, 
                                                          m_console.right - m_console_prohibition_w, 
                                                          m_console.bottom + m_guide_offset_y, 
                                                          false 
                                                          );
      }
  }

  //------------------------------
  // 操作ガイドを削除する（内部用）
  //------------------------------
  function _delete_guide()
  {
    if (m_guide_handle) {
      ::g_menu_guide_manager.pop_delete(m_guide_handle);
      m_guide_handle = null;
      m_draw_guideKeyNow = null;
    }
  }

  //------------------------------
  // 表示
  //------------------------------
  function draw()
  {
    if (!m_frame || m_frame.getAnimating()) {
      return;
    }

    switch ( m_draw_step ) {
    case 0:
      break;

    case 1:
      m_console.visible = false; // コンソール非表示
      m_console.clear();
      this._print_console(); // コンソールに文字列を表示する
      this._create_guide();  // 操作ガイド 生成表示
      m_draw_step = 2;
      break;
    }
  }

  //------------------------------
  // 説明メッセージをクリアする
  //------------------------------
  function clear() 
  {
    // コンソール非表示
    m_console.visible = false;
    m_console.clear();

    // 操作ガイド 削除
    this._delete_guide();
  }

  //------------------------------
  // ダイアログを閉じる
  //------------------------------
  function close(_is_wait = true) 
  {
    if (!m_frame)
      return;

    // コンソール非表示
    if (m_console) {
      m_console.visible = false;
      m_console.clear();
      m_console = null;
    }

    this._delete_guide();

    m_draw_step = 0;

    if (m_frame) 
      m_frame.close(_is_wait); // （モーションが破棄される）
    if (_is_wait) {
      m_frame = null;
      m_layer = null;
    }
  }

  //------------------------------
  // ダイアログのRectを返す
  //------------------------------
  function get_frame_rect()
  {
    local frame_rect = Rect();
    frame_rect.setWidth(m_frame_w + DIALOG_EDGE_SIZE * 2);
    frame_rect.setHeight(m_frame_h + DIALOG_EDGE_SIZE * 2);
    frame_rect.setCoord(
                        (m_frame_x - DIALOG_EDGE_SIZE),//+ coord.x, 
                        (m_frame_y - DIALOG_EDGE_SIZE) //+ coord.y
                        );

    return frame_rect;
  }

  //------------------------------
  // 表示行数を設定する（PSP）
  //------------------------------
  function set_lines(num) 
  {
    m_lines = num;
  }

  //------------------------------
  // 現在のguideKeyを返す
  //------------------------------
  function get_guideKey()
  {
    return m_draw_guideKey;
  }

  function set_visible(_visible) {
    if (m_layer) {
      m_layer.visible = _visible;
    }
  }

};

// ----
// 時間で自動消滅制御処理
class MenuAutoVanishControl {
  static m_frame_disp_alive = 3*60;
  static m_frame_fadeout    = 60;
  static m_frame_fadein     = 30;

  m_layer = null;
  m_guide_handle = null;
  m_frame = null;
  m_alive_timer = 0;
  m_disp_bottom = 0;

  constructor(_layer, _guide, _frame, _bottom) {
    m_layer        = _layer;
    m_guide_handle = _guide;
    m_frame        = _frame;
    m_alive_timer  = 0;
    m_disp_bottom  = _bottom;
  }

  function keep_alive() {
    m_alive_timer = 0;
  }

  // thread関数 このthreadは寝ないで処理し続ける
  function thread_func()
  {
    local term_opa = true;
    local bHide = false;
    local opacity = 255;
    local delta_opa = 0;
    local coord = Coord();
    local delta_coord = Coord();

    m_alive_timer = 0;
    while (1) {
      // 監視
      if (!bHide) {
        if (term_opa)  {
          m_alive_timer ++;
          if (m_alive_timer >= m_frame_disp_alive)  {
            delta_opa = (0.0 - 255.0) / m_frame_fadeout;
            delta_coord.y = (m_disp_bottom - 0.0) / m_frame_fadeout;
            term_opa = false;
          }
        }
        else {
          if (m_alive_timer == 0) {
            delta_opa = (255.0 - 0.0) / m_frame_fadein;
            delta_coord.y = (0.0 - m_disp_bottom) / m_frame_fadein;
          }
        }
      }
      else {
        if (m_alive_timer == 0) {
          delta_opa = (255.0 - 0.0) / m_frame_fadein;
          delta_coord.y = (0.0 - m_disp_bottom) / m_frame_fadein;
          term_opa = false;
        }
      }
            
      // 制御
      if ((term_opa == false))  {
        // opacity
        local opa = opacity + delta_opa;
        if (opa <= 0.0) {
          opa =   0.0;
          delta_opa = 0;
        }
        if (opa >= 255.0) {
          opa = 255.0;
          delta_opa = 0;
        }
        opacity = opa.tointeger();
        if (m_guide_handle) {
          ::g_menu_guide_manager.setOpacity(m_guide_handle, opacity);
        }
        if (m_frame) {
          m_frame.setSubOpacity(opacity);
        }
                
        // coord
        local coord_y = coord.y + delta_coord.y;
        if (coord_y >= m_disp_bottom) {
          coord_y = m_disp_bottom;
          delta_coord.y = 0;
        }
        if (coord_y <= 0.0) {
          coord_y = 0.0;
          delta_coord.y = 0;
        }
        coord.y = coord_y;
        if (m_layer) {
          m_layer.setOffset(-coord.x, -coord.y);
        }
                
        if (opa <=   0.0 && coord_y >= m_disp_bottom) {
          bHide = true;
          term_opa = true;
        }
        if (opa <= 255.0 && coord_y <= 0.0) {
          bHide = false;
          term_opa = true;
        }
      }
      wait(0);
    }
  }

};

// ----
// 時間で自動消滅する説明フレーム
class MenuInfoFrameAutoVanish extends MenuInfoFrame {
  m_thread = null;
  m_disp_alive     = null;
  m_vanish_control = null;

  // 初期化 override
  function init(_disp_alive, center_x, center_y, console_w, line, icon_h, font_h)
  {
    ::MenuInfoFrame.init(center_x, center_y, console_w, line, icon_h, font_h);
    m_disp_alive  = _disp_alive;
  }

  // ダイアログを開く override
  function open(_is_wait = true)
  {
    if (m_frame)
      return;
        
    ::MenuInfoFrame.open(_is_wait);
    this._create_thread();
  }

  // ダイアログを閉じる override
  function close(_is_wait = true)
  {
    if (!m_frame)
      return;
        
    this._release_thread();
    ::MenuInfoFrame.close(_is_wait);
  }

  // ----

  // keep_alive
  function keep_alive()
  {
    if (m_thread) {
      m_vanish_control.keep_alive();
    }
  }

  function is_vanished()
  {
    if (!m_frame)
      return true;

    return m_frame.getSubOpacity() == 0;
  }

  // thread生成
  function _create_thread()
  {
    if (m_disp_alive) {
      // thread起動
      local bottom = SCREEN_YSIZE/2 - this.get_frame_rect().getTop().tofloat();
      m_vanish_control = MenuAutoVanishControl(m_layer, m_guide_handle, m_frame, bottom);
      m_thread = ::fork( m_vanish_control.thread_func.bindenv(m_vanish_control) );
    }
  }

  // thread解放（明示的に呼んでください）
  function _release_thread()
  {
    if (m_thread) {
      m_thread.exit();
      m_thread = null;
      m_vanish_control = null;
    }
  }

  //------------------------------
  // 操作ガイドを生成＆表示する（内部用）
  // override
  //------------------------------
  function _create_guide()
  {
    local _draw_guideKey    = m_draw_guideKey;
    local _draw_guideKeyNow = m_draw_guideKeyNow;

    // 継承元を呼ぶ
    ::MenuInfoFrame._create_guide();

    // 操作ガイド切替え発生時に、frameの大きさ(縦)を追従させる
    if ( _draw_guideKey != _draw_guideKeyNow ) {
      local h = ::g_menu_guide_manager.getHeight(m_guide_handle);
      // (console系は計算基準なんで変更しちゃダメよ)
      m_frame_h = h - m_guide_offset_y;
      m_frame_y = m_console.bottom - m_frame_h;
      m_frame.setSize(m_frame_x, m_frame_y, m_frame_w, m_frame_h, false);
    }
  }

}

// ----
// 操作ガイドのみのフレーム
class MenuGuideFrame extends MenuInfoFrameAutoVanish {
  function init(_disp_alive = false) {
    local icon_h = MENU_INFO_DEFAULT_ICON_H;
    local font_h = MENU_INFO_DEFAULT_FONT_H;
    local lines  = 0;
    local width  = SCREEN_XSIZE*0.7; // XXX
    local cx     = 0;
    local cy     = (SCREEN_YSIZE*0.85).tointeger()/2 - (icon_h/2); // XXX
    ::MenuInfoFrameAutoVanish.init(_disp_alive, cx, cy, width, lines, icon_h, font_h);
  }
};
