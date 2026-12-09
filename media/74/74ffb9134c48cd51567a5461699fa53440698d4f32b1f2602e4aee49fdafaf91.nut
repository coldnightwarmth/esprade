class MenuTitleTicker extends MenuFrameBase {
  static BG_OPACITY   = 192;
  static DEFAULT_Y    = -SCREEN_YSIZE/2*3/4;
  static DEFAULT_VX   = 1;
  static NUM_INDICATOR = 2;

  m_session        = null;
  m_indicators     = null;
  m_icon_code      = null;
  m_font_path      = null;
  m_motion_path    = null;
  m_icon_code_path = null;
  m_frame   = null;
  m_frame_x = null;
  m_frame_y = null;
  m_frame_w = null;
  m_frame_h = null;
  m_thread  = null;
  m_thread_terminate = null;
  m_recv_texts = null;
  m_vx = null;

  constructor( _session, _layerFolder = null, _font_path = null, _icon_code_path = null, _motion_path = null, _text_key_offline = null ) {
    ::MenuFrameBase.constructor( _layerFolder );
    
    m_session = _session;

    local font_path      = conv_path(_font_path      ? _font_path      : MENU_MULTI_FONT_PATH);
    local icon_code_path = conv_path(_icon_code_path ? _icon_code_path : CONFIG_FONT_ICON_CODE_PATH);
    local motion_path    = _motion_path ? conv_path(_motion_path)      : null;
    local lists = [font_path, icon_code_path];
    if ( motion_path ) {
      lists.append(motion_path);
    }
    local rsc = Resource();
    rsc.load(lists);
    while (rsc.loading) {
      wait(0);
    }

    if (motion_path) {
      layer.registerMotionResource(rsc.find(motion_path));
    }
    else {
      ::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録
    }
    m_icon_code = rsc.find(icon_code_path).root.icon_code;
    local text_offline = _text_key_offline ? ::get_item_string(_text_key_offline, m_icon_code) : "Offline.";
    m_indicators = [];
    for (local no = 0; no < NUM_INDICATOR; no++) {
      local indicator = Indicator(layer, rsc.find(font_path));
      indicator.print( text_offline );
      m_indicators.append(indicator);
    }
    m_vx = DEFAULT_VX;

    this.set_size(SCREEN_XSIZE, m_indicators[0].height);
    this.set_coord(0, DEFAULT_Y);

    layer.visible = false;
  }

  function open(is_wait=true, _bg_opacity=null, _motion_chara="dialog", _motion_label="stand");
  function close(is_wait=true);
  function set_coord(_x, _y);
  function set_size(_w, _h);
  function set_vx(_vx);

};

// --

function MenuTitleTicker::open(is_wait=true, _bg_opacity=null, _motion_chara="dialog", _motion_label="stand")
{
  if (layer.visible)
    return;

  layer.visible = true;

  m_frame = DialogFrame(layer, _motion_chara, _motion_label, m_frame_x, m_frame_y, m_frame_w, m_frame_h, _bg_opacity ? _bg_opacity : BG_OPACITY);
  this.set_size(m_frame_w, m_frame_h);
  m_frame.open(is_wait);

  m_thread_terminate = false;
  m_thread = ::fork( this._thread_func.bindenv(this) );
}

function MenuTitleTicker::close(is_wait=true) 
{
  if (!layer.visible)
    return;

  m_thread_terminate = true;
  while ( m_thread.status != THREADSTATUS.NONE )
    wait(0);
  m_thread = null;

  if (m_frame) {
    m_frame.close(is_wait); 
    m_frame = null;
  }

  layer.visible = false;
}

function MenuTitleTicker::set_coord(_x, _y)
{
  layer.setOffset(-_x, -_y);
}

function MenuTitleTicker::set_size(_w, _h)
{
  m_frame_w = _w;
  m_frame_h = _h;
  m_frame_x = -m_frame_w/2;
  m_frame_y = -m_frame_h/2;
  for (local no = 0; no < m_indicators.len(); no++) {
    m_indicators[no].setCoord(m_frame_x, m_frame_y);
  }
  if ( m_frame )
    m_frame.setSize(m_frame_x, m_frame_y, m_frame_w, m_frame_h, false, 0);
}

function MenuTitleTicker::set_vx(_vx)
{
  m_vx = _vx;
}

// --

function MenuTitleTicker::_thread_func()
{
  local index = 0;
  local indicator_no = 0;
  do {
    if ( null == m_recv_texts) {
      m_recv_texts = this._recv_storage();
    }

    local indicator = m_indicators[indicator_no];
    if (typeof m_recv_texts == "array") {
      indicator.print( ::get_item_string(m_recv_texts[index], m_icon_code) );
      index = (index + 1) % m_recv_texts.len();
    }
    else if (typeof m_recv_texts == "string") {
      indicator.print( ::get_item_string(m_recv_texts, m_icon_code) );
    }
    indicator.visible = true;
    local length = m_frame_w + indicator.getWidth();
    local frameNum = length/m_vx;
    indicator.setCoord(m_frame_x + m_frame_w, m_frame_y);
    indicator.animateCoord(m_frame_x - indicator.getWidth(), m_frame_y, frameNum, 0);  
    while (!m_thread_terminate) {
      local right_for_next = m_frame_x + m_frame_w/2; // 右端が真ん中まできたら、次を動かしはじめる
      if (indicator.right <= right_for_next) {
        indicator_no = (indicator_no + 1) % NUM_INDICATOR;
        break;
      }        
      for (local no = 0; no < NUM_INDICATOR; no++) {
        if (!m_indicators[no].animating) {
          m_indicators[no].visible = false;
        }
      }
      wait(0);
    }

  } while (!m_thread_terminate);

}

function MenuTitleTicker::_recv_storage()
{
  local ret_texts = null;
  printf("recvStorage Start\n");
  local result = m_session.recvTitleStorage();
  if ( typeof result == "instance") {
    printf("recvStorage Succeeded, result=%s\n", result);
    local result_table = ::copy_PSBValue( result.root );
    if ( "text" in result_table ) {
      ret_texts = ::copy_PSBValue( result_table["text"] );
      printf("recvStorage texts=%s(%s)\n", ret_texts, typeof ret_texts);
    }
  }
  else  {
    printf("recvStorage failed, restul=%s\n", result);
  }
  return ret_texts;
}
