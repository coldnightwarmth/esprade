//----------------------------------------------------------------------
// メニューFrameクラスのbaseクラス
// （というよりヘルパークラス？）
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_pause_main_motion <- ResourceCache();

class MenuFrameBase
{
  rsc = null;
  layer = null;
  layer_scale = null;
  //	inputHub = null;
  input = null;
  param = null;
  layout = null;

  itemStateList = null;

  index = null;	// インスタンス生成元も参照

  m_repeat_setter = null;

  m_cursor_offset = 0;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor( _layerFolder = null, _input = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );

    input = _input ? _input : ::g_input;

    m_repeat_setter = null;
  }

  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (layer) return;

    // レイヤを作成
    layer = ScaledLayer(_menu_layerFolder);
    layer_scale = "getFitScale" in layer ? layer.getFitScale() : 1.0;
    layer.smoothing = true; // レイヤスムージング
    layer.visible = false;
  }

  //------------------------------
  // 
  //------------------------------
  function _init_index(_index)
  {
    switch (typeof _index) {
    case "string":
      // itemKey扱い
      index = ::get_layout_index(param, _index);	// layoutがまだ設定されてない可能性があるので
      if (index == null) 
        index = 0;
      break;

    case "null":
      break;

    default:
      index = _index.tonumber();
      local layout = get_layout(param);
      for (local no = 0; no < layout.len(); no++) {
        if (null != layout[index]) {
          break;
        }
        index = (index + 1) % layout.len();
      }
      break;
    }
  }

  //------------------------------
  // 
  //------------------------------
  function _get_itemKey(_index)
  {
		return layout[ _index ];
  }

  function _get_layout_index(_itemKey)
  {
    local ret = null;

    //local layout = get_layout(param);
    foreach (i, val in layout) 
      {
        if (val == _itemKey) 
          {
            ret = i;
            break;
          }
      }
		
    return ret;
  }

  function _get_item(_index)
  {
    if ( null == _index ) {
      return null;
    }

    local ret = null;
    local itemKey = layout[ _index ];

    if (itemKey in param) 
      ret = param[ itemKey ];

    return ret;
  }

  //------------------------------
  // 
  //------------------------------
  function get_current_item()
  {
    return _get_item(index);
  }

  //------------------------------
  // 
  //------------------------------
  function get_current_itemKey()
  {
    return (null != index) ? layout[ index ] : null;
  }

  //------------------------------
  // 
  //------------------------------
  function _is_item_not_disable(_index)
  {
    return (null != _index) && (MenuItemStatus.DISABLE != itemStateList[_index]);
  }

  //------------------------------
  // 
  //------------------------------
  function _is_item_enable(_index)
  {
    return (null != _index) && (MenuItemStatus.ENABLE == itemStateList[_index]);
  }

  //------------------------------
  // 
  //------------------------------
  function _push_key_repeat(_key_mask)
  {
    if (m_repeat_setter) m_repeat_setter = null;
    if (input) {
      m_repeat_setter = input.createKeyRepeatSetter(_key_mask, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
    }
  }

  function _pop_key_repeat()
  {
    m_repeat_setter = null;
  }


  //------------------------------
  // itemstate変更
  //------------------------------
  function _update_itemstate(_index, itemstate, _visible=true)
  {
    // 派生クラスで実装してね
  }

  function update_itemstate(_index_or_key, itemstate, _visible=true)
  {
    local _index = null;
    switch (typeof _index_or_key)
      {
      case "string":
        // itemKey扱い
			_index = _get_layout_index(_index_or_key);
        //			if (_index == null) 
        //				_index = 0;
        break;
      default:
        _index = _index_or_key.tonumber();
        break;
      }

    if (_index != null) {
      local itemKey = layout[_index]; 
      if ("state" in param[itemKey])
        param[itemKey]["state"] = itemstate;
      else
        param[itemKey]["state"] <- itemstate;

      _update_itemstate(_index, itemstate, _visible);
    }
  }

  function set_visible(_visible) {
    if (layer) {
      layer.visible = _visible;
    }
  }

};

//----------------------------------------------------------------------
// 
//----------------------------------------------------------------------

class DlgMenuFrameBase extends MenuFrameBase
{
  frame = null;

  indicator_cap = null;
  caption_h_base = null;
  captionKey = null;
  icon_code_cap = null;

  cursorLeft = null;
  cursorRight = null;
  cursor_w = null;

  coord = null;

  screen_offset_y = null;
  frame_margin_x = null;
  space_y = null;

  moveInterval = null;

  frame_w = null;
  frame_h = null;
  frame_x = null;
  frame_y = null;

  icon_code = null;

  multi_font_path    = null;
  icon_code_path     = null;

  m_motion_menu = false;
  m_motion = null;
  m_motion_cursor_variable = null;

  m_cursor_move_cb = null;


  m_index_max = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor( _layerFolder = null ) {
    ::MenuFrameBase.constructor( _layerFolder );

    // 必要なリソースをロード
    multi_font_path    = conv_path(MENU_MULTI_FONT_PATH);
    icon_code_path     = conv_path(CONFIG_FONT_ICON_CODE_PATH);
    rsc = Resource();
    rsc.load(
             multi_font_path, 
             icon_code_path
             );
    while (rsc.loading)
      wait(0);

    ::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録

    icon_code = rsc.find(icon_code_path).root.icon_code;

    captionKey = "caption";		// default

    // カーソルのサイズ(w)
    cursor_w = 64 + 12;
    // 各表示位置の画面中央からのオフセット(y)
    screen_offset_y = - 150 / 2;
    // フレーム内の余白(x)
    frame_margin_x = 48;
    // 行間ドット
    space_y = 10;

    coord = Coord();
  }
  
  function set_motion_menu(motion_path,_chara,_play)
  {
    s_rsc_pause_main_motion.init(motion_path);
    layer.registerMotionResource( s_rsc_pause_main_motion.get(motion_path) ); // レイヤにモーションリソースを登録
    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    // モーションを作成
    m_motion = Motion(layer);
    m_motion.visible = true;
    m_motion.chara = _chara;
    m_motion.play(_play, 0);
    m_motion.setPriority(100);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    m_motion.progress(1);//モーションレイヤーの取得に必要
    
    m_motion_menu = true;
  }

  function set_motion_menu_motion(_motion,_cursor_variable)
  {
    m_motion = _motion;
    m_motion_menu = true;

    m_motion_cursor_variable = _cursor_variable;
  }

  //------------------------------
  // layer.setOffset()のラッパー
  //------------------------------
  function set_layer_offset(_x, _y)
  {
    layer.setOffset(_x, _y);
  }

  //------------------------------
  // _update_coord()用のscreen_boundsの取得
  //------------------------------
  function _get_screen_bounds_4_update_coord() 
  {
    local _bounds = SystemEtc.getSafeScreenBounds();

    local invert = "getFitScale" in layer ? 1.0 / layer.getFitScale() : 1.0;
    foreach (key, val in _bounds) 
      _bounds[key] *= invert;

    return _bounds;
  }

  //------------------------------
  // 表示座標の更新
  //------------------------------
  function _update_coord() 
  {
    if (frame) 
      {
        // 補正
        local screen_bounds = _get_screen_bounds_4_update_coord();
        local frame_rect = get_frame_rect();

        if (frame_rect.getLeft()   < screen_bounds.left) 
          coord.x -= (frame_rect.getLeft()   - screen_bounds.left);

        if (frame_rect.getRight()  > screen_bounds.right) 
          coord.x -= (frame_rect.getRight()  - screen_bounds.right);

        if (frame_rect.getTop()    < screen_bounds.top) 
          coord.y -= (frame_rect.getTop()    - screen_bounds.top);

        if (frame_rect.getBottom() > screen_bounds.bottom) 
          coord.y -= (frame_rect.getBottom() - screen_bounds.bottom);

      }

    if (!m_motion_menu && layer) 
      {
			set_layer_offset(-coord.x, -coord.y);
      }
  }

  //------------------------------
  // 表示座標の設定
  //------------------------------
  function set_coord(_x, _y)
  {
    coord.x = _x;
    coord.y = _y;
    _update_coord();
  }

  //------------------------------
  // caption変更
  //------------------------------
  function update_caption(_captionKey, _param = null, _icon_code_cap = null)
  {
    if (!_param) 
      _param = param;

    if(_captionKey in _param) 
      {
        //			print(format("change captionKey : %s\n", _captionKey));
        captionKey = _captionKey;
        icon_code_cap = _icon_code_cap;
      }

    if (indicator_cap) 
      {
        local str = "";
        // 文字列表示
        if (captionKey) 
          {
            str = get_item_string(_param[captionKey], icon_code_cap, null);
          }
        indicator_cap.print(str);

        if (frame_w < indicator_cap.width)
          frame_w = indicator_cap.width;

        // 見出しの表示位置を決定
        indicator_cap.setCoord(
                               - indicator_cap.width / 2, 
                               - indicator_cap.height + caption_h_base
                               );
      }
  }

  //------------------------------
  // 
  //------------------------------
  function _create_cursor(_layer=null)
  {
    if (_layer == null) 
      _layer = layer;
    if (!m_motion_menu) {
      cursorLeft = Motion(_layer, MOTION.FORE);
      cursorLeft.chara = "cursol";
      cursorLeft.motion = "stand";
      cursorRight = Motion(_layer, MOTION.FORE);
      cursorRight.chara = "cursol";
      cursorRight.motion = "stand";
      cursorRight.flipX = true;
    }

    moveInterval = 0;
  }

  function set_cursor_move_cb(_cb) {
    m_cursor_move_cb = _cb;
  }

  function _set_coord_cursor(_indicator, _correct_left = 0, _correct_right = 0)
  {
    if (m_motion_menu) {
      if (m_cursor_move_cb) m_cursor_move_cb(this);

      if (m_motion_cursor_variable != null) {
        local _index = index;
        if (m_index_max != null && _index > m_index_max) _index = m_index_max;
        m_motion.setVariable(m_motion_cursor_variable, m_cursor_offset + _index);
      } else {
        m_motion.setVariable("cursor_position", m_cursor_offset + index);
        m_motion.setVariable("cursor", m_cursor_offset + index);
      }

    } else {
      cursorLeft.setCoord(
                        _indicator.getLeft() + _correct_left - cursor_w/2, 
                        _indicator.getTop() + _indicator.getHeight()/2
                        );
      cursorRight.setCoord(
                         _indicator.getRight() + _correct_right + cursor_w/2, 
                         _indicator.getTop() + _indicator.getHeight()/2
                         );
    }
  }

  function _poll_cursor()
  {
    moveInterval ++;
  }

  function _animate_coord_cursor(_indicator, _correct_left = 0, _correct_right = 0)
  {
    local frameCount = 10;
    if (moveInterval < frameCount) 
      {
        frameCount = 0;
      }
    moveInterval = 0;

    if (m_motion_menu) {
//offsetに対する変更をできるよう、先にコールバックを呼び出します
      if (m_cursor_move_cb) m_cursor_move_cb(this);

      if (m_motion_cursor_variable != null) {
//printf("m_motion_cursor_variable %s\n",m_motion_cursor_variable);

        local _index = index;
        if (m_index_max != null && _index > m_index_max) _index = m_index_max;
        if (m_motion_cursor_variable == "cursor1")
          m_motion.animateVariable("cursor1", m_cursor_offset + _index,frameCount,-2);
        if (m_motion_cursor_variable == "cursor2")
          m_motion.animateVariable("cursor2", m_cursor_offset + _index,frameCount,-2);

      } else {
//printf("m_motion_cursor_variable null\n");

        m_motion.animateVariable("cursor_position", m_cursor_offset + index,frameCount,-2);
        m_motion.animateVariable("cursor", m_cursor_offset + index,frameCount,-2);
      }
    } else {
      cursorLeft.animateCoord(
                            _indicator.getLeft() + _correct_left - cursor_w/2, 
                            _indicator.getTop() + _indicator.getHeight()/2
                            frameCount, -2
                            );
      cursorRight.animateCoord(
                             _indicator.getRight() + _correct_right + cursor_w/2, 
                             _indicator.getTop() + _indicator.getHeight()/2
                             frameCount, -2
                             );
    }
  }

  function _visible_cursor(_b)
  {
    if (!m_motion_menu) {
      cursorLeft.visible = _b;
      cursorRight.visible = _b;
    }
  }

  function _set_cursor_animation_speed(_speed)
  {
    if (!m_motion_menu) {
      cursorLeft.setSpeed(_speed);
      cursorRight.setSpeed(_speed);
    }
  }

  //------------------------------
  // 
  //------------------------------
  function _get_item_text(_index)
  {
    local ret = "";//null;
		
    local item = _get_item(_index);
    if (item)// && ("text" in item)) 
      {
        ret = get_item_string(item.text, icon_code, null);
      }
		
    return ret;
  }

  function _get_subitem_param(_index)
  {
    local ret = null;
		
    local item = _get_item(_index);
    if (item && ("subitem" in item)) 
      {
        ret = item.subitem;
      }
		
    return ret;
  }

  function _get_subitem_index(_index)
  {
    local ret = null;
		
    local subitem = _get_subitem_param(_index);
    if (subitem)// && ("index" in subitem)) 
      {
        ret = subitem.index;
      }
		
    return ret;
  }

  //------------------------------
  // 
  //------------------------------
  function get_current_subitem_param()
  {
    return _get_subitem_param(index);
  }

  //------------------------------
  // 
  //------------------------------
  function get_current_subitem_index()
  {
    return _get_subitem_index(index);
  }

  //------------------------------
  // 
  //------------------------------
  function get_subitem_index(_itemKey)
  {
    local ret = null;
		
    if (_itemKey in param) 
      {
        local item = param[_itemKey];
        if (item && ("subitem" in item)) 
          {
            ret = item.subitem.index;
          }
      }
		
    return ret;
  }

  //------------------------------
  // ダイアログのRectを返す
  //------------------------------
  function get_frame_rect()
  {
    local frame_rect = Rect();
    frame_rect.setWidth(frame_w + DIALOG_EDGE_SIZE * 2);
    frame_rect.setHeight(frame_h + DIALOG_EDGE_SIZE * 2);
    frame_rect.setCoord(
                        (frame_x - DIALOG_EDGE_SIZE) + coord.x, 
                        (frame_y - DIALOG_EDGE_SIZE) + coord.y
                        );

    return frame_rect;
  }

};


//----------------------------------------------------------------------
// 2D座標クラス
//----------------------------------------------------------------------

class Coord
{
  x = null;
  y = null;

  constructor()
  {
    x = 0;
    y = 0;
  }

  // （ただのプレースホルダなんで直接値をイジれ）

};

//----------------------------------------------------------------------
// Rectクラス
//----------------------------------------------------------------------

class Rect
{

  // 内部用
  w_width  = null;
  w_height = null;
  w_left   = null;
  w_right  = null;
  w_top    = null;
  w_bottom = null;

  constructor()
  {
    w_width  = 0;
    w_height = 0;
    w_left   = 0;
    w_right  = 0;
    w_top    = 0;
    w_bottom = 0;
  }

  function setCoord(_x, _y)
  {
    setLeft(_x);
    setTop(_y);
  }

  function setLeft(_x)
  {
    w_left = _x;
		
    w_right = w_left + w_width;
  }
  function setRight(_x)
  {
    w_right = _x;
		
    w_left = w_right - w_width;
  }
  function setTop(_y)
  {
    w_top = _y;
		
    w_bottom = w_top + w_height;
  }
  function setBottom(_y)
  {
    w_bottom = _y;
		
    w_top = w_bottom - w_height;
  }
  function setWidth(_w)
  {
    w_width = _w;
		
    w_right = w_left + w_width;
  }
  function setHeight(_h)
  {
    w_height = _h;
		
    w_bottom = w_top + w_height;
  }

  function getLeft()
  {
    return w_left;
  }
  function getRight()
  {
    return w_right;
  }
  function getTop()
  {
    return w_top;
  }
  function getBottom()
  {
    return w_bottom;
  }
  function getWidth()
  {
    return w_width;
  }
  function getHeight()
  {
    return w_height;
  }

};

//----------------------------------------------------------------------
// jpeg表示用クラス
//----------------------------------------------------------------------

class JpegImageTex {

  m_tex = null;
  m_filename = null;
  m_layer_folder = null;
  m_layer = null;
  m_motion_layer = null;
  m_thread = null;
  m_thread_finish = null;
  m_initialized = false;
  m_requested = false;
  m_visible = false;
  m_priority = 0;
  m_scale_x = 1.0;
  m_scale_y = 1.0;
  m_offset_x = 0.0;
  m_offset_y = 0.0;
  m_fit_size_x = null;
  m_fit_size_y = null;
  m_fit_scale = 1.0;
  m_memory_size = null;

  function init(_filename, _layer_folder) {
    m_filename = _filename;
    m_layer_folder = _layer_folder;
    m_layer = null;
    m_initialized = false;
  }

  function exit() {
    m_thread_finish = true;
    m_thread = null;
    m_layer = null;
    m_tex = null;
  }

  function setLoadingMotion(_layer) {
    m_motion_layer = _layer;
  }

  function startLoad() {
    m_thread_finish = false;
    m_thread = ::fork( this._thread_func.bindenv(this) );
  }

  function isStarted() {
    return m_thread_finish != null;
  }

  function isInitialized() {
    return m_initialized;
  }
  
  function request() {
    m_requested = true;

    if ( !this.isInitialized() ) {
      this._init_loading_motion();
    }
  }

  function cancel_request() {
    m_requested = false;
    this._del_loading_motion();
  }

  function isRequested() {
    return m_requested;
  }

  function release() {
    m_thread_finish = true;
    while ( m_thread && m_thread.status != THREADSTATUS.NONE ) {
      wait(0);
    }
    m_thread = null;
    m_initialized = false;
    m_thread_finish = null;
    m_tex = null;
    m_memory_size = null;
    this._del_loading_motion();
  }

  function setVisible(_visible) {
    m_visible = _visible;
    if (m_tex) {
      m_tex.visible = _visible;
    }
    if (m_layer) {
      m_layer.setVisible( _visible ); 
    }
  }

  function getVisible() {
    return m_visible;
  }

  function setPriority(_priority) {
    m_priority = _priority;
    if (m_tex) {
      m_tex.priority = _priority;
    }
    if (m_layer) {
      m_layer.priority = _priority;
    }
  }

  function setOffset(_x, _y) {
    if (_x != null) {
      m_offset_x = _x;
    }
    if (_y != null) {
      m_offset_y = _y;
    }
    if (m_tex) {
      m_tex.setOffset(m_offset_x + m_tex.width/2, m_offset_y + m_tex.height/2);
    }
    if (m_layer) {
      m_layer.setOffset(m_offset_x, m_offset_y);
    }
  }

  function getOffsetX() {
    if (m_tex) {
      return m_tex.getOffsetX() - m_tex.width/2;
    }
    else if (m_layer) {
      return m_layer.getOffsetX();
    }
    else {
      return m_offset_x;
    }
  }

  function getOffsetY() {
    if (m_tex) {
      return m_tex.getOffsetY() - m_tex.height/2;
    }
    else if (m_layer) {
      return m_layer.getOffsetY();
    }
    else {
      return m_offset_y;
    }
  }

  function getScaleX() {
    if (m_tex) {
      return m_tex.getScaleX()/m_fit_scale;
    }
    else if (m_layer) {
      return m_layer.getScaleX()/m_fit_scale;
    }
    else {
      return m_scale_x;
    }
  }

  function getScaleY() {
    if (m_tex) {
      return m_tex.getScaleY()/m_fit_scale;
    }
    else if (m_layer) {
      return m_layer.getScaleY()/m_fit_scale;
    }
    else {
      return m_scale_y;
    }
  }

  function setScale(_scale_x, _scale_y) {
    if (_scale_x != null) {
      m_scale_x = _scale_x;
    }
    if (_scale_y != null) {
      m_scale_y = _scale_y;
    }
    if (m_tex) {
      m_tex.setScale(m_scale_x*m_fit_scale, m_scale_y*m_fit_scale);
    }
    if (m_layer) {
      m_layer.setZoom(m_scale_x*m_fit_scale, m_scale_y*m_fit_scale);
    }
  }

  function setZoom(_zoom) {
    this.setScale(_zoom, _zoom);
  }

  function setOpacity(_opacity) {
    if (m_tex) {
      m_tex.setOpacity(_opacity);
    }
  }

  function setColor(_r, _b, _g) {
    if (m_tex) {
      m_tex.setColor(_r, _b, _g);
    }
  }

  function animateOffset(_x, _y, _frames, _accel) {
    if (_x != null) {
      m_offset_x = _x;
    }
    if (_y != null) {
      m_offset_y = _y;
    }
    if (m_tex) {
      m_tex.animateOffset(m_offset_x + m_tex.width/2, m_offset_y + m_tex.height/2, _frames, _accel);
    }
    if (m_layer) {
      m_layer.animateOffset(m_offset_x, m_offset_y, _frames, _accel);
    }
  }

  function animateScale(_scale_x, _scale_y, _frames, _accel) {
    if (_scale_x != null) {
      m_scale_x = _scale_x;
    }
    if (_scale_y != null) {
      m_scale_y = _scale_y;
    }
    if (m_tex) {
      m_tex.animateScale(m_scale_x*m_fit_scale, m_scale_y*m_fit_scale, _frames, _accel);
    }
    if (m_layer) {
      m_layer.animateScale(m_scale_x*m_fit_scale, m_scale_y*m_fit_scale, _frames, _accel);
    }
  }

  function animateZoom(_zoom, _frames, _accel) {
    this.animateScale(_zoom, _zoom, _frames, _accel);
  }

  function animateOpacity(_opacity, _frame, _accel) {
    if (m_tex) {
      m_tex.animateOpacity(_opacity, _frame, _accel);
    }
  }

  function animateColor(_r, _b, _g, _frame, _accel) {
    if (m_tex) {
      m_tex.animateColor(_r, _b, _g, _frame, _accel);
    }
  }

  function getAnimating() {
    if (m_tex) {
      return m_tex.animating;
    }
    else if (m_layer) {
      return m_layer.animating;
    }
    else { 
      return false;
    }
  }

  function stopAnime() {
    if (m_tex) {
      m_tex.stopAnime();
    }
    if (m_layer) {
      m_layer.stopAnime();
    }
  }

  function getWidth() {
    if (m_tex) {
      return m_tex.getWidth();
    }
    else {
      return 0;
    }
  }

  function getHeight() {
    if (m_tex) {
      return m_tex.getHeight();
    }
    else {
      return 0;
    }
  }

  function getViewWidth() {
    if (m_tex) {
      return m_tex.getWidth() * m_fit_scale;
    }
    else {
      return 0;
    }
  }

  function getViewHeight() {
    if (m_tex) {
      return m_tex.getHeight() * m_fit_scale;
    }
    else {
      return 0;
    }
  }
  
  function setAutoFitSizeX(_size_x) {
    m_fit_size_x = _size_x;
  }

  function setAutoFitSizeY(_size_y) {
    m_fit_size_y = _size_y;
  }

  function getMemorySize() {
    return m_memory_size;
  }

  function _init_loading_motion() {
    m_layer = LayerProxy( m_layer_folder, m_motion_layer );
    this.setOffset(m_offset_x, m_offset_y);
    this.setScale(m_scale_x, m_scale_y);
  }

  function _del_loading_motion() {
    m_layer = null;
  }

  function _thread_func() {
    local rsc = Resource();
    rsc.loadBinary(m_filename);
    while (rsc.loading) {
      wait(0);
    }
    if (!m_thread_finish) {
      local jpeg = rsc.find(m_filename);
      if (jpeg) {
        local decoder = JpegDecoder(jpeg);
        while (decoder.running) {
          wait(0);
        }
        local isGrayscale = Jpeg.isGrayscale(jpeg);
        local image = decoder.result;
        local mipCount = 3;
        m_tex = RawTex( m_layer_folder, image.width, image.height, { specFlag = false, mipCount = mipCount, colorMode = isGrayscale ? "8" : "8888" } );
        m_tex.setCenter(m_tex.width/2, m_tex.height/2);
        m_tex.smoothing = true;
        this._check_auto_fit_zoom(image.width, image.height);
        m_memory_size = this._get_memory_size(image.width, image.height, isGrayscale ? 1 : 4, mipCount);
        this.setOffset(m_offset_x, m_offset_y);
        this.setScale(m_scale_x, m_scale_y);
        this.setVisible(m_visible);
        this.setPriority(m_priority);

        if (!m_thread_finish) {
          m_tex.restoreBackground(image);
          while (m_tex.running) {
            wait(0);
          }
        }
        m_initialized = true;
      }
      else {
        printf("Can't open file '%s'!\n", m_filename);
      }
      this._del_loading_motion();
    }
  }

  function _check_auto_fit_zoom(_width, _height) {
    if ( m_fit_size_x && _width > 0 ) {
      m_fit_scale = m_fit_size_x / _width.tofloat();
    }
    if ( m_fit_size_y && _height > 0 ) {
      m_fit_scale = m_fit_size_y / _height.tofloat();
    }
  }

  function _get_align_size(_value, _align = 64) {
    return (_value + _align - 1) / _align * _align;
  }

  function _get_sqr_size(_value) {
    local size = 0;
    for (local no = 0; no < 16; no++) {
      if ( _value <= (1 << no) ) {
        size = (1 << no);
        break;
      }
    }
    return size;
  }

  function _get_memory_size(_width, _height, _bytesPerPixel, _mipCount) {
    // XXX 現状CAFEの仕様、通常はアラインサイズ、mip用はべき乗サイズで計算
    local size = this._get_align_size(_width) * this._get_align_size(_height) * _bytesPerPixel;
    local mipTexNum = _mipCount - 1;
    for (local no = 0 ; no < mipTexNum; no++) {
      _width  /= 2;
      _height /= 2;
      size += this._get_sqr_size(_width) * this._get_sqr_size(_height) * _bytesPerPixel;
    }

    return size;
  }

};

class ImageListFolder {
  
  m_images = null;

  function init(_images, _layer_folder) {
    local num = _images.len();
    m_images = [];
    for (local no = 0; no < num; no++) {
      local image = JpegImageTex();
      image.init(_images[no], _layer_folder);
      m_images.append(image);
    }
  }

  function exit() {
    for (local no = 0; no < m_images.len(); no++) {
      m_images[no].exit();
    }
    m_images = null;
  }

  function isInitialized() {
    return m_images != null;
  }

  function imageAt(_no) {
    if ( m_images && _no < m_images.len() ) {
      return m_images[_no];
    }
    else {
      return null;
    }
  }

  function imageNum() {
    if (m_images) {
      return m_images.len();
    }
    else {
      return 0;
    }
  }

};

class ImageListMemoryManager {

  m_total_memory = 0;
  m_current_memory = 0;
  m_image_folders = null;
  m_images_for_load = null;
  m_images_loaded = null;

  constructor(_total_memory, _image_folders) {
    m_total_memory = _total_memory;
    m_current_memory = 0;
    m_image_folders = _image_folders;
    m_images_for_load = [];
    m_images_loaded = [];
    local folder_num = m_image_folders.len();
    for (local folder_no = 0; folder_no < folder_num; folder_no++) {
      local folder = m_image_folders[folder_no];
      local imageNum = folder.imageNum();
      for (local no = 0; no < imageNum; no++) {
        m_images_for_load.append(folder.imageAt(no));
      }
    }
  }

  function poll() {
    local num = m_images_for_load.len();
    if ( num > 0 ) {
      local index = 0;
      local image = m_images_for_load[index];
      if (!image.isStarted()) {
        image.startLoad();
      }
      else if (image.isInitialized()) {
        if (image.isRequested()) {
          m_images_loaded.append(image); // 表示リクエストがあったものは、優先度を上げるため一番最後に持ってくる
        }
        else {
          m_images_loaded.insert(0, image); // 初期化時に登録されたものは最低優先度で追加
        }
        m_current_memory += image.getMemorySize();
        m_images_for_load.remove(index);
        this._check_memory_overflow();
      }
    }
  }

  function clear_request_load() {
    local num = m_images_for_load.len();
    if ( 0 < num ) {
      local index = 0;
      local image_top = m_images_for_load[index];
      for (local no = 0; no < num; no++) {
        local image = m_images_for_load[no];
        if (!image.isStarted()) {
          image.cancel_request();
        }
      }
      m_images_for_load.clear();
      if (image_top.isStarted()) {
        m_images_for_load.append(image_top); // すでに開始しているものがあれば、それだけ残しておく
      }
    }
  }

  function request_load(_folder_no, _index) {
    local num = m_images_for_load.len();
    local image = m_image_folders[_folder_no].imageAt(_index);
    image.request();
    if ( !image.isInitialized() ) {
      local in_list = false;
      for (local no = 0; no < num; no++) {
        if (m_images_for_load[no] == image) {
          if (no > 1) {
            // 読み込み予約リスト2番目以降にあった場合、現在ロード中の次に持ってくる
            m_images_for_load.remove(no);
            m_images_for_load.insert(1, image);
          }
          in_list = true;
          break;
        }
      }
      if (!in_list) {
        // 読み込み予約リスト中になかったので予約追加
        if ( m_images_for_load.len() > 0 ) {
          m_images_for_load.insert(1, image); // 現在ロード中の次に持ってくる
        }
        else {
          m_images_for_load.append(image);
        }
      }
    }
    else {
      local num = m_images_loaded.len();
      for (local no = 0; no < num; no++) {
        if (m_images_loaded[no] == image) {
          // 読み込み済みリスト中にあった場合、優先度を上げるため一番最後に持ってくる
          m_images_loaded.remove(no);
          m_images_loaded.append(image);
        }
      }
    }
  }

  function _check_memory_overflow() {
    for (local no = 0; no < m_images_loaded.len() && m_total_memory < m_current_memory; no++) {
      local index = 0;
      local image = m_images_loaded[index];
      m_current_memory -= image.getMemorySize();
      image.release();
      m_images_loaded.remove(index);
    }
  }

};

//----------------------------------------------------------------------
// タッチ操作管理用クラス
//----------------------------------------------------------------------

enum MenuTouchParamButton {
  STAND,
  PUSH,
};

enum MenuTouchCheckerControlType {
  TOUCHPAD,
  POINTER_V,
  POINTER_H,
};

s_menu_touch_disable_counter <- 0;

class MenuTouchChecker {

  m_touch_pos_x         = null;
  m_touch_pos_y         = null;
  m_last_touch_pos_x    = null;
  m_last_touch_pos_y    = null;
  m_touched_pos_x       = null;
  m_touched_pos_y       = null;
  m_touched_count       = null;
  m_last_touched_pos_x  = null;
  m_last_touched_pos_y  = null;
  m_last_touched_count  = null;
  m_after_touch_max_dx  = null;
  m_after_touch_max_dy  = null;
  m_last_swipe_dx       = 0;
  m_last_swipe_dy       = 0;
  m_pointer_start_x     = 0;
  m_pointer_start_y     = 0;
  m_pointer_drag_func   = null;
  m_screen_size_x       = null;
  m_screen_size_y       = null;
  m_variable_button     = "push";
  m_variable_point      = "point";
  m_value_stand         = MenuTouchParamButton.STAND;
  m_value_push          = MenuTouchParamButton.PUSH;
  m_value_point_none    = 0;
  m_value_point_pointed = 1.0;
  m_result      = null;
  m_input       = null;
  m_drag_func   = null;
  m_pushing     = null;
  m_touched_button     = null;
  m_touched_drag_func  = null;
  m_touched_table_info = null;
  m_shape        = null;
  m_shape_slider = null;  // BTS298-1 
  m_touch_count     = 0;
  m_last_touch_count = 0;
  m_disable_exec_se = null;
  m_control_type    = null;
  m_force_set_touched = false;
  m_rumble_busy_counter = 0;

  m_frame_release_max = 30;
  m_frame_doubled_min =  3;
  m_frame_doubled_max = 60;
  m_dd_same_point     = 0.05*0.05;
  m_dd_same_point_drg = 0.08*0.08;
  m_dd_same_point_dbl = 0.15*0.15;
  m_dd_swipe_enough   = 0.03*0.03;
  m_frame_swipe_after_drag = 10;  // このフレーム以上ドラッグした後はスワイプ感度を鈍くする
  m_rate_swipe_after_drag  = 15.0; // ↑のスワイプ感度を鈍くする度合い

  static DD_SWIPE_MIN              = 0.001;
  static RAD_SWIPE_ENOUGH          = 3.141592/2; // 直前移動差分とFRAME_SWIPE_MIN分の移動差分のそれぞれ方向違いをどの程度許容するか
  static FRAME_POINT_RUMBLE        = 3;
  static FRAME_POINT_RUMBLE_MARGIN = 8; 
  static FRAME_SWIPE_MIN           = 3;
  static FRAME_POINTER_DISABLE     = 60*3;
  static FRAME_POINTER_RESUME      = 1;
  static NUM_LAST_TOUCH_POS        = 4; // FRAME_SWIPE_MINより大きい必要あり

  constructor(_disable_exec_se = false, _screen_size_x = null, _screen_size_y = null, _input = null) {
    m_disable_exec_se = _disable_exec_se;
    m_screen_size_x = _screen_size_x != null ? _screen_size_x : SCREEN_XSIZE;
    m_screen_size_y = _screen_size_y != null ? _screen_size_y : SCREEN_YSIZE;
    m_control_type = MenuTouchCheckerControlType.TOUCHPAD;
    m_input = _input;
    m_last_touch_pos_x = [];
    m_last_touch_pos_y = [];
    for (local no = 0; no < NUM_LAST_TOUCH_POS; no++) {
      m_last_touch_pos_x.append(0);
      m_last_touch_pos_y.append(0);
    }
  }
    
  function check(_layer, _motion, _input, _table, _decide_func = null, _touch_func = null, _drag_func = null, _disable_init_button_state = false) {
    m_result = null;
    m_input  = _input;
    if ( this._is_control_type_pointer(_input) && _input.key(KEY.DIRECTION) ) {
      m_drag_func = null;
      s_menu_touch_disable_counter = FRAME_POINTER_DISABLE;
    }
    if ( m_drag_func ) {
      this._exec_dragging(_input);
    }
    else if ( (s_menu_touch_disable_counter <= FRAME_POINTER_RESUME) && (_input.key(KEY.TOUCH) || _input.keyReleased(KEY.TOUCH)) ) {
      if ( _input.key(KEY.TOUCH) ) {
        this._exec_touching(_motion, _input, _table, _drag_func);
      }
      else if ( _input.keyReleased(KEY.TOUCH) ) {
        this._exec_released();
      }

      if ( this._check_drag_start(_motion, _input) ) {
        // ドラッグ開始したらボタン判定はしない
      }
      else if ( (null != m_touch_pos_x) && (null != m_touch_pos_y) ) {
        this._check_hit(_motion, _input, _table, _decide_func, _touch_func, _disable_init_button_state);
      }
    }
    else {
      if ( !_disable_init_button_state ) {
        for (local no = 0; no < _table.len(); no++) {
          this._set_button_motion_variable( _motion, _table[no]["button_name"], m_variable_button, m_value_stand,      _table[no] );
          this._set_button_motion_variable( _motion, _table[no]["button_name"], m_variable_point,  m_value_point_none, _table[no] );
        }
      }
      m_pushing = null;
    }

    if ( 0 < m_rumble_busy_counter ) {
      m_rumble_busy_counter--;
    }
    if ( 0 < s_menu_touch_disable_counter ) {
      s_menu_touch_disable_counter--;
    }

    return m_result;
  }

  function _exec_touching(_root_motion, _input, _table, _drag_func) {
    m_touch_pos_x = _input.getTouchPosX();
    m_touch_pos_y = _input.getTouchPosY();
    local dx = 0;
    local dy = 0;
    if ( _input.keyPressed(KEY.TOUCH) || this._is_control_type_pointer(_input) || m_force_set_touched ) {
      m_force_set_touched = false;
      m_last_touched_pos_x = m_touched_pos_x;
      m_last_touched_pos_y = m_touched_pos_y;
      m_last_touched_count = m_touched_count;
      m_touched_pos_x      = m_touch_pos_x;
      m_touched_pos_y      = m_touch_pos_y;
      m_touched_count      = System.getTotalGameLoopCount();
      m_after_touch_max_dx = 0;
      m_after_touch_max_dy = 0;
      if ( _input.keyPressed(KEY.TOUCH) || !this._is_control_type_pointer(_input) || s_menu_touch_disable_counter == FRAME_POINTER_RESUME ) {
        m_result = TOUCH_CHECKER_RESULT_TOUCHED;
        m_touched_button = null;
        m_touched_drag_func = null;
      }
      m_touch_count = 0;
    }
    else if (_drag_func) {
      dx = (m_touch_pos_x != null && m_touched_pos_x != null) ? m_touch_pos_x - m_touched_pos_x : 0;
      dy = (m_touch_pos_y != null && m_touched_pos_y != null) ? m_touch_pos_y - m_touched_pos_y : 0;
      _drag_func( dx*m_screen_size_x/2, dy*m_screen_size_y/2 );
      m_result = TOUCH_CHECKER_RESULT_DRAGGING;
    }
    else {
      m_result = TOUCH_CHECKER_RESULT_TOUCHING;
    }

    local adx = abs(dx);
    local ady = abs(dy);
    if ( m_after_touch_max_dx == null || adx > m_after_touch_max_dx ) {
      m_after_touch_max_dx = adx;
    }  
    if ( m_after_touch_max_dy == null || ady > m_after_touch_max_dy ) {
      m_after_touch_max_dy = ady;
    }  
    m_last_touch_pos_x[m_touch_count % NUM_LAST_TOUCH_POS] = m_touch_pos_x;
    m_last_touch_pos_y[m_touch_count % NUM_LAST_TOUCH_POS] = m_touch_pos_y;
    m_touch_count++;
  }

  function _exec_released() {
    if (m_touch_count > 0) {
      local index_last  = (m_touch_count-1-1              +NUM_LAST_TOUCH_POS)%NUM_LAST_TOUCH_POS;
      local index_swipe = (m_touch_count-1-FRAME_SWIPE_MIN+NUM_LAST_TOUCH_POS)%NUM_LAST_TOUCH_POS;
      local dx   = m_touch_pos_x - m_last_touch_pos_x[index_last];
      local dy   = m_touch_pos_y - m_last_touch_pos_y[index_last];
      local dd   = dx*dx + dy*dy;
      local at   = atan2(dy, dx);
      local dx_s = m_touch_pos_x - m_last_touch_pos_x[index_swipe];
      local dy_s = m_touch_pos_y - m_last_touch_pos_y[index_swipe];
      local dd_s = dx_s*dx_s + dy_s*dy_s;
      local at_s = atan2(dy_s, dx_s);
      local ok_rate = (m_frame_swipe_after_drag <= m_touch_count) ? m_rate_swipe_after_drag : 1.0;
      if ( (FRAME_SWIPE_MIN <= m_touch_count) && (m_dd_swipe_enough*ok_rate <= dd) && (m_dd_swipe_enough*ok_rate*FRAME_SWIPE_MIN*FRAME_SWIPE_MIN <= dd_s) && (abs(at - at_s) < RAD_SWIPE_ENOUGH) ) {
        m_result = TOUCH_CHECKER_RESULT_SWIPED;
        m_touched_pos_x = null;
        m_touched_pos_y = null;
        m_last_swipe_dx = dx_s;
        m_last_swipe_dy = dy_s;
      }
      else {
        local dx_l = (m_touched_pos_x != null && m_last_touched_pos_x != null) ? m_touched_pos_x - m_last_touched_pos_x : null;
        local dy_l = (m_touched_pos_y != null && m_last_touched_pos_y != null) ? m_touched_pos_y - m_last_touched_pos_y : null;
        local dc   = m_last_touched_count != null ? System.getTotalGameLoopCount() - m_last_touched_count : 0;
        if ( dx_l != null && dy_l != null && (dx_l*dx_l + dy_l*dy_l < m_dd_same_point_dbl) && ( m_frame_doubled_min <= dc ) && ( dc <= m_frame_doubled_max ) ) {
          m_result = TOUCH_CHECKER_RESULT_DOUBLED;
          m_touched_pos_x = null;
          m_touched_pos_y = null;
        }
        else {
          m_result = TOUCH_CHECKER_RESULT_RELEASED;
        }
      }
      // printf("count=%s d(%5.3f,%5.3f:%5.3f) d_s(%5.3f,%5.3f:%5.3f) result=%s\n", m_touch_count, dx, dy, dd, dx_s, dy_s, dd_s, m_result);
      m_touched_button = null;
      m_last_touch_count = m_touch_count;
      m_touch_count = 0;
    }
  }

  function _check_drag_start(_root_motion, _input) {
    local start = false;
    if ( null != m_touched_button && _input.key(KEY.TOUCH) ) {
      local dx = (m_touch_pos_x != null && m_touched_pos_x != null) ? m_touch_pos_x - m_touched_pos_x : 0;
      local dy = (m_touch_pos_y != null && m_touched_pos_y != null) ? m_touch_pos_y - m_touched_pos_y : 0;
      if ( m_touched_drag_func != null && this._exec_hit_is_drag_start(_input, dx, dy) ) {
        m_drag_func = m_touched_drag_func;
        start = true;
        this._set_button_motion_variable( _root_motion, m_touched_button, m_variable_button, m_value_stand, m_touched_table_info );
        m_pushing = m_touched_button;
        m_result = TOUCH_CHECKER_RESULT_DRAGGING;
      }
    }
    return start;
  }

  function _check_hit(_motion, _input, _table, _decide_func, _touch_func, _disable_init_button_state) {
    local contained = false;
    for (local no = 0; no < _table.len(); no++) {
      local button_name   = _table[no]["button_name"];
      local motion_layer  = _motion.getLayerGetter(button_name);
      local button_motion = _motion;
      m_shape = null;
      m_shape_slider = null; // BTS298-1 

      if ( motion_layer && motion_layer.getType() == MOTION.LAYER_TYPE_MOTION ) {
        local hit_layer = ("shape_name" in _table[no]) ? _motion.getLayerGetter(_table[no]["shape_name"]) : motion_layer.motion.getLayerGetter("Hit");
        if ( hit_layer != null && hit_layer.visible ) { // XXX タイムラインで空白時は不定値になるので、visibleで除外
          m_shape = hit_layer.getShape();
          if ( "shape_name_slider" in _table[no] ) {
            local hit_slider_layer = motion_layer.motion.getLayerGetter(_table[no]["shape_name_slider"]); // BTS298-1 Hitレイヤだとずれるため正確な大きさのHitSliderレイヤを用意 _slider_goto_page()で使用 
            if(hit_slider_layer){
              m_shape_slider = hit_slider_layer.getShape();
            }
          }
        }
        button_motion = motion_layer.motion;
        local x = m_touch_pos_x*m_screen_size_x/2;
        local y = m_touch_pos_y*m_screen_size_y/2;
        if ( !contained && m_shape && m_shape.contains(x, y) ) {
          contained = true;
          if ( this._exec_hit(_motion, _input, _table, _decide_func, _touch_func, no, button_name) ) {
            for (no++; no < _table.len(); no++) {
              this._set_button_motion_variable( _motion, _table[no]["button_name"], m_variable_button, m_value_stand,      _table[no] );
              this._set_button_motion_variable( _motion, _table[no]["button_name"], m_variable_point,  m_value_point_none, _table[no] );
            }
            break;
          }
        }
        else if ( !_disable_init_button_state) {
          this._set_button_motion_variable( _motion, button_name, m_variable_button, m_value_stand,      _table[no] );
          this._set_button_motion_variable( _motion, button_name, m_variable_point,  m_value_point_none, _table[no] );
        }
      }
    }
    if (!contained) {
      m_pushing = null;
    }
  }

  function _exec_hit(_root_motion, _input, _table, _decide_func, _touch_func, _no, _button_name) {
    if ( "no_exec_hit" in _table[_no] && _table[_no]["no_exec_hit"] ) {
      return false;
    }

    local exec = false;
    local drag_func = "drag_func" in _table[_no] ? _table[_no]["drag_func"] : null;
    if ( this._exec_hit_is_button_focused(_button_name) ) {
      this._exec_hit_set_button_motion( _root_motion, _button_name, _table[_no], _input );
      this._play_se_hit(_table[_no]);
      m_touched_button = _button_name;
      m_touched_drag_func = drag_func;
      m_touched_table_info = _table[_no];
      m_pushing = _button_name;
      if (_touch_func) {
        _touch_func( this.get_touched_pos_x(), this.get_touched_pos_y(), _button_name, m_shape );
      }
    }
    this._exec_hit_check_pointer_drag(_input, drag_func);

    if ( m_pushing == _button_name ) {
      local auto_repeat = "auto_repeat" in _table[_no] ? _table[_no]["auto_repeat"] : null;
      local auto_released = false;
      if ( auto_repeat ) {
        local first = auto_repeat["first"];
        if ( (m_touch_count >= first) && (0 == (m_touch_count - first) % auto_repeat["next"]) ) {
          m_result = TOUCH_CHECKER_RESULT_RELEASED;
          auto_released = true;
        }
      }
      if ( this._exec_hit_is_decided(_input, drag_func) ) {
        m_result = null;
        if ( (_decide_func == null) || _decide_func(_button_name) ) {
          local exec_func = "exec_func" in _table[_no] ? _table[_no]["exec_func"] : null;
          if (exec_func) {
            exec_func();
          }
          if (!auto_released) {
            this._set_button_motion_variable( _root_motion, _button_name, m_variable_button, m_value_stand,      _table[_no] );
            this._set_button_motion_variable( _root_motion, _button_name, m_variable_point,  m_value_point_none, _table[_no] );
          }
          if ( !m_disable_exec_se ) {
            this._play_se_exec(_table[_no]);
          }
          m_result  = _button_name;
          if (!auto_released) {
            m_pushing = null;
          }
          exec = true;
        }
      }
    }
    else {
      m_pushing = null; // 間をおかず最初にタッチしたのとは違うボタンに移動していた場合は無効
    }
    return exec;
  }

  function _exec_hit_is_button_focused(_button_name) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      if ( ( m_pushing == null ) || ( _button_name != m_pushing ) ) {
        m_result = TOUCH_CHECKER_RESULT_TOUCHED; // XXX ポインタの場合は強制ボタンタッチ判定に
        return true;
      }
      else {
        return false;
      }

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      return ( m_result == TOUCH_CHECKER_RESULT_TOUCHED );
    }
  }

  function _exec_hit_set_button_motion( _root_motion, _button_name, _table_info, _input ) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      this._set_button_motion_variable( _root_motion, _button_name, m_variable_button, m_value_stand,         _table_info );
      this._set_button_motion_variable( _root_motion, _button_name, m_variable_point,  m_value_point_pointed, _table_info );
      if ( 0 == m_rumble_busy_counter ) {
        local no_rumble = "no_rumble" in _table_info ? _table_info["no_rumble"] : false;
        if (!no_rumble) {
          _input.rumble(FRAME_POINT_RUMBLE);
          m_rumble_busy_counter = FRAME_POINT_RUMBLE + FRAME_POINT_RUMBLE_MARGIN;
        }
      }
      break;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      this._set_button_motion_variable( _root_motion, _button_name, m_variable_button, m_value_push, _table_info );
      break;
    }
  }

  function _exec_hit_check_pointer_drag(_input, _drag_func) {
    if ( this._is_control_type_pointer(_input) ) {
      // ポインタ操作の場合、ドラッグを開始した場所を記憶する
      local key = (m_control_type == MenuTouchCheckerControlType.POINTER_V) ? KEY.A : KEY.X;
      if ( _input.keyPressed(key) ) {
        m_pointer_start_x   = m_touch_pos_x;
        m_pointer_start_y   = m_touch_pos_y;
        m_pointer_drag_func = _drag_func;
      }
      else if ( !_input.key(key) ) {
        m_pointer_start_x   = null;
        m_pointer_start_y   = null;
        m_pointer_drag_func = null;
      }
    }
  }

  function _exec_hit_is_drag_start(_input, _dx, _dy) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      if ( m_pointer_start_x != null && m_pointer_start_y != null && m_pointer_drag_func != null ) {
        _dx = m_touch_pos_x - m_pointer_start_x;
        _dy = m_touch_pos_y - m_pointer_start_y;
        return (_dx*_dx + _dy*_dy >= m_dd_same_point_drg);
      }
      return false;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      return (_dx*_dx + _dy*_dy >= m_dd_same_point_drg);
    }
  }

  function _exec_hit_is_decided(_input, _drag_func) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      if (null == m_result) {
        m_result = TOUCH_CHECKER_RESULT_TOUCHING; // XXX ポインタの場合は強制ボタンタッチ中判定に
      }
      return this._is_pointer_decided(_input, _drag_func);

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      return (m_result == TOUCH_CHECKER_RESULT_RELEASED || m_result == TOUCH_CHECKER_RESULT_DOUBLED || m_result == TOUCH_CHECKER_RESULT_SWIPED);
    }
  }

  function _is_pointer_decided(_input, _drag_func = null) {
    local key = null;
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
      key = KEY.A;
      break;

    case MenuTouchCheckerControlType.POINTER_H:
    default:
      key = KEY.X;
      break;
    }
    return _drag_func ? _input.keyReleased(key) : _input.keyPressed(key);
  }

  function _exec_dragging_is_released(_input) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
      return _input.key(KEY.A) == 0;

    case MenuTouchCheckerControlType.POINTER_H:
      return _input.key(KEY.X) == 0;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      return _input.key(KEY.TOUCH) == 0;
    }
  }
  
  function _is_control_type_pointer(_input) {
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      return true;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      return false;
    }
  }

  function _exec_dragging(_input) {
    if ( _input.key(KEY.TOUCH) ) {
      m_touch_pos_x = _input.getTouchPosX();
      m_touch_pos_y = _input.getTouchPosY();
    }
    local dx = (m_touch_pos_x - m_touched_pos_x)*m_screen_size_x/2;
    local dy = (m_touch_pos_y - m_touched_pos_y)*m_screen_size_y/2;
    local released = this._exec_dragging_is_released(_input);
    m_drag_func( dx, dy, released, m_shape_slider ? m_shape_slider : m_shape );
    if ( released ) {
      m_drag_func = null;
      m_touched_drag_func = null;
    }
    else {
      m_result = TOUCH_CHECKER_RESULT_DRAGGING;
    }
  }

  function _play_se_hit(_table) {
    local key, default_id;
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      key        = "se_point";
      default_id = SE_ID_TABLE.POINT;
      break;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      key        = "se_touch";
      default_id = SE_ID_TABLE.TOUCH;
      break;
    }
    this._play_se(_table, key, default_id);
  }

  function _play_se_exec(_table) {
    local key, default_id;
    switch ( m_control_type ) {
    case MenuTouchCheckerControlType.POINTER_V:
    case MenuTouchCheckerControlType.POINTER_H:
      key        = "se_point_exec";
      default_id = SE_ID_TABLE.POINT_EXEC;
      break;

    case MenuTouchCheckerControlType.TOUCHPAD:
    default:
      key        = "se_touch_exec";
      default_id = SE_ID_TABLE.TOUCH_EXEC;
      break;
    }
    this._play_se(_table, key, default_id);
  }

  function _play_se(_table, _key, _default_se) {
    local se = _key in _table ? _table[_key] : null;
    switch (se) {
    case null:
      ::g_menu_sound["on_se"](_default_se); // SE再生
      break;

    case "":
      break; // 無音
             
    default:
      if ( typeof se == "table" ) {
        ::g_menu_sound["on_se"](se["id"], se["hidMask"]); // SE再生
      }
      else {
        ::g_menu_sound["on_se"](se); // SE再生
      }
      break;
    }
  }

  function _set_button_motion_variable( _motion, _button_name, _variable, _value, _table_info ) {
    local variable = _button_name + "::" + _variable;
    local motion   = _motion;
    if ( _table_info != null && "variable_button" in _table_info && _table_info["variable_button"] ) {
      variable = _button_name + "::" + _table_info["variable_button"];
    }
    if ( _table_info != null && "external_motion_layer" in _table_info &&  _table_info["external_motion_layer"] ) {
      local motion_layer = _motion.getLayerGetter(_button_name);
      if ( motion_layer && motion_layer.getType() == MOTION.LAYER_TYPE_MOTION ) {
        motion = motion_layer.motion;
        variable = _variable;
      }
    }
    local anime = _table_info != null && "anime_info" in _table_info ? _table_info["anime_info"] : null;
    if (anime) {
      if ( !(_variable in anime["state"]) )  {
        anime["state"][_variable] <- null;
      }
      if (anime["state"][_variable] != _value) {
        motion.animateVariable( variable, _value, anime["frame"], anime["acc"] );
        anime["state"][_variable] = _value
      }
    }
    else {
      motion.setVariable( variable, _value );
      if ( _table_info != null && "another_layer" in _table_info ) {
        local motion_layer = _motion.getLayerGetter(_table_info["another_layer"]);
        if ( motion_layer && motion_layer.getType() == MOTION.LAYER_TYPE_MOTION ) {
          motion_layer.motion.setVariable( variable, _value );
        }
      }
    }
  }

  // --

  function set_rate_swipe_after_drag(_rate) {
    m_rate_swipe_after_drag = _rate;
  }

  function set_force_set_touched() {
    m_force_set_touched = true;
  }

  function set_control_type(_type) {
    m_control_type = _type;
  }

  function get_control_type() {
    return m_control_type;
  }

  function is_touch_acting(_input) {
    return ( (m_result != null) && (m_pushing != null) ) || (this._is_pointer_decided(_input) && _input.key(KEY.TOUCH) && this.is_pointer_active());
  }

  function is_button_decided() {
    local decided = false;
    switch (m_result) {
    case null:
    case TOUCH_CHECKER_RESULT_TOUCHED:
    case TOUCH_CHECKER_RESULT_TOUCHING:
    case TOUCH_CHECKER_RESULT_RELEASED:
    case TOUCH_CHECKER_RESULT_DOUBLED:
    case TOUCH_CHECKER_RESULT_SWIPED:
    case TOUCH_CHECKER_RESULT_DRAGGING:
      break;

    default:
      decided = true;
      break;
    }
    return decided;
  }

  function is_dragging() {
    return m_drag_func != null;
  }

  function get_touch_pos_x() {
    return m_touch_pos_x*m_screen_size_x/2;
  }

  function get_touch_pos_y() {
    return m_touch_pos_y*m_screen_size_y/2;
  }

  function get_touched_pos_x() {
    return m_touched_pos_x*m_screen_size_x/2;
  }

  function get_touched_pos_y() {
    return m_touched_pos_y*m_screen_size_y/2;
  }

  function update_touched_pos_x() {
    m_touched_pos_x = m_touch_pos_x;
  }

  function update_touched_pos_y() {
    m_touched_pos_y = m_touch_pos_y;
  }

  function get_swipe_dx() 
  {
    return m_last_swipe_dx*m_screen_size_x/2;
  }

  function get_swipe_dy() 
  {
    return m_last_swipe_dy*m_screen_size_y/2;
  }

  function is_released_at_touched_point() {
    local dx = (m_after_touch_max_dx != null) ? m_after_touch_max_dx : 0;
    local dy = (m_after_touch_max_dy != null) ? m_after_touch_max_dy : 0;
    local dd = dx*dx + dy*dy;
    return (dd <= m_dd_same_point && m_last_touch_count <= m_frame_release_max);
  }

  function get_touched_point_result() {
    return m_touched_button;
  }

  function get_input() {
    return m_input;
  }

  function get_shape() {
    return m_shape; // 当たり判定タッチ直後に有効
  }

  function get_shape_slider() { // BTS298-1 
    return m_shape_slider;
  }

  function set_pointer_active() {
    s_menu_touch_disable_counter = 0;
  }

  function is_pointer_active() {
    return this.st_is_pointer_active();
  }

  function st_is_pointer_active() {
    return 0 == s_menu_touch_disable_counter;
  }

};

// --

class MotionShapeTracer extends UtilQueueCallback {

  m_layer = null;
  m_view = null;
  m_trace_motion = null;
  m_motion_layer_name = null;
  m_shape_layer_name = null;
  m_opacity_layer_name = null;
  m_on_set_geometry_callback = null;
  m_fit_mode = MotionShapeTracerFitMode.Y;
  m_update_geometry = false;

  constructor(_layer, _view, _trace_motion, _motion_layer_name, _shape_layer_name, _opacity_layer_name = null) {
    ::UtilQueueCallback.constructor("_callback_func");
    m_layer = _layer;
    m_view = _view;
    m_trace_motion = _trace_motion;
    m_motion_layer_name = _motion_layer_name;
    m_shape_layer_name = _shape_layer_name;
    m_opacity_layer_name = _opacity_layer_name;
    this.start();
  }

  function start() {
    m_update_geometry = true;
    this._set_geometry();
  }

  function stop() {
    m_update_geometry = false;
  }
  
  function set_on_set_geometry_callback( _func ) {
    m_on_set_geometry_callback = _func;
  }

  function set_fit_mode( _mode ) {
    m_fit_mode = _mode;
  }

  function set_opacity_layer_name(_opacity_layer_name) {
    m_opacity_layer_name = _opacity_layer_name;
  }

  function _callback_func() {
    if (m_update_geometry) {
      this._set_geometry();
    }
  }

  function _set_geometry() {
    local motion = m_motion_layer_name ? m_trace_motion.getLayerGetter(m_motion_layer_name).motion : m_trace_motion;
    if (motion) {
      local shape_layer = motion.getLayerGetter(m_shape_layer_name);
      if (shape_layer) {
        local shape = shape_layer.getShape();
        local width, height, sx, sy;
        width  = shape.width;
        height = shape.height;
        sx     = shape.left;
        sy     = shape.top;
        if (m_on_set_geometry_callback) {
          m_on_set_geometry_callback(width, height);
        }
        local view_width = m_view.getWidth();
        local view_height = m_view.getHeight();
        if (view_width && view_height) {
          local scale_x, scale_y, ox, oy;
          switch (m_fit_mode) {
          case MotionShapeTracerFitMode.FULL:
            scale_x = width/view_width;
            scale_y = height/view_height;
            ox = -sx;
            oy = -sy;
            break;

          case MotionShapeTracerFitMode.X:
            scale_y = height/view_height;
            scale_x = scale.y;
            ox = -(sx + (width - view_widtht*scale_x)/2);
            oy = -sy;
            break;

          case MotionShapeTracerFitMode.Y:
            scale_x = width/view_width;
            scale_y = scale_x;
            ox = -sx;
            oy = -(sy + (height - view_height*scale_y)/2);
            break;
          }
          local layer_scale = "getFitScale" in m_layer ? m_layer.getFitScale() : 1.0;
          m_view.setVisible(true);
          m_view.setScale(scale_x * layer_scale, scale_y * layer_scale);
          m_view.setOffset(ox * layer_scale, oy * layer_scale);
          if (m_opacity_layer_name) {
            local layer = motion.getLayerGetter(m_opacity_layer_name);
            if (layer) {
              m_view.setOpacity(layer.getOpacity());
            }
          }
        }
        return true;
      }
      else {
        return false;
      }
    }
    else {
      return false;
    }
  }

};

// --

class ConsoleViewForTracer extends Layer {

  m_font = null;
  m_console = null;
  m_string = null;
  m_width = null;
  m_height = null;
  m_space_x = null;
  m_space_y = null;
  m_dy = 0;
  m_parent_layer = null;

  constructor( _font_path = null, _space_x = null, _space_y = null ) {
    ::Layer.constructor( ::util_get_menu_layerFolder() );

    local font_path = _font_path != null ? _font_path : ::conv_path(MENU_MULTI_FONT_PATH);
    local rsc = Resource();
    rsc.load(font_path);
    while (rsc.loading) {
      wait(0);
    }
    m_font = rsc.find(font_path);
    m_string = "";
    m_space_x = null != _space_x ? _space_x : 0;
    m_space_y = null != _space_y ? _space_y : 0;
  }

  function setParentLayer(_layer) {
    m_parent_layer = _layer;
  }

  function setString(_string) {
    m_string = _string;
  }

  function setOffset(_x, _y) {
    local parent_layer_scale = (m_parent_layer && "getFitScale" in m_parent_layer) ? m_parent_layer.getFitScale() : 1.0;
    ::Layer.setOffset(_x, _y - m_dy*parent_layer_scale);
  }

  function getWidth() {
    return m_width;
  }

  function getHeight() {
    return m_height;
  }

  function setOpacity(_opacity) {
    m_console.setOpacity(_opacity);
  }

  function getOpacity() {
    return m_console.getOpacity();
  }

  function onSetGeometry(_width, _height) {
    if ( null == m_console ) {
      // このタイミングでshapeを元にConsoleを生成
      this._create_console(_width, _height);
    }
  }

  function _create_console(_width, _height) {
    m_width   = _width;
    m_height  = _height;
    m_console = Console( this, m_font, m_width, m_height );
    m_console.visible = true;
    m_console.setRecognizeTag(true);
    m_console.setSpace(m_space_x, m_space_y);
    m_console.setAlignment(CONSOLE.ALIGNMENT_CENTER);
    m_console.print(m_string);
    m_console.examine();
    m_dy = ( _height - m_console.getDrawnHeight() )/2; // XXX shape内にセンタリング表示するためのYオフセット
  }

};

class IndicatorViewForTracer extends Layer {

  m_font = null;
  m_indicator = null;
  m_string = null;
  m_width = 0;
  m_height = 0;
  m_space_x = null;
  m_space_y = null;
  m_scale_x = 1.0;
  m_scale_y = 1.0;
  m_dx = 0;
  m_dy = 0;
  m_parent_layer = null;

  constructor( _font_path = null, _space_x = null, _space_y = null ) {
    ::Layer.constructor( ::util_get_menu_layerFolder() );

    local font_path = _font_path != null ? _font_path : ::conv_path(MENU_MULTI_FONT_PATH);
    local rsc = Resource();
    rsc.load(font_path);
    while (rsc.loading) {
      wait(0);
    }
    m_font = rsc.find(font_path);
    m_string = "";
    m_space_x = null != _space_x ? _space_x : 0;
    m_space_y = null != _space_y ? _space_y : 0;
  }

  function setParentLayer(_layer) {
    m_parent_layer = _layer;
  }

  function setString(_string) {
    m_string = _string;
  }

  function setOffset(_x, _y) {
    local parent_layer_scale = (m_parent_layer && "getFitScale" in m_parent_layer) ? m_parent_layer.getFitScale() : 1.0;
    ::Layer.setOffset(_x - m_dx*parent_layer_scale, _y - m_dy*parent_layer_scale);
  }

  function setScale(_x, _y) {
    ::Layer.setScale(_x * m_scale_x, _y * m_scale_y);
  }

  function getWidth() {
    return m_width;
  }

  function getHeight() {
    return m_height;
  }

  function setOpacity(_opacity) {
    m_indicator.setOpacity(_opacity);
  }

  function getOpacity() {
    return m_indicator.getOpacity();
  }

  function onSetGeometry(_width, _height) {
    if ( null == m_indicator ) {
      // このタイミングでshapeを元にConsoleを生成
      this._create_indicator(_width, _height);
    }
  }

  function _create_indicator(_width, _height) {
    m_width  = _width;
    m_height = _height;
    m_indicator = Indicator( this, m_font );
    m_indicator.visible = true;
    m_indicator.setRecognizeTag(true);
    m_indicator.setAlignment(CONSOLE.ALIGNMENT_CENTER);
    m_indicator.setSpace(m_space_x, m_space_y);
    m_indicator.print(m_string);
    local indicator_w = m_indicator.getWidth();
    local indicator_h = m_indicator.getHeight();
    local scaling = false;
    if (_height < indicator_h) {
      m_scale_x = _height/indicator_h;
      m_scale_y = m_scale_x;
      scaling = true;
    }
    if (_width < indicator_w*m_scale_x) {
      m_indicator.setFontScaleX(_width/indicator_w*m_scale_x);
      scaling = true;
    }
    this.setSmoothing(scaling);
    m_indicator.print(m_string);
    m_dx = _width/2; // XXX shape内にセンタリング表示するためのXオフセット
    m_dy = ( _height - m_scale_y*indicator_h )/2; // XXX shape内にセンタリング表示するためのYオフセット
  }

};
