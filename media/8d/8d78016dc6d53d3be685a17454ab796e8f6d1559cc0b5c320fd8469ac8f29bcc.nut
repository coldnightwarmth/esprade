
const SECRET_OPEN_FRAME = 300; // 右入れっぱなしで隠し要素を開くためのフレーム数
const ARROW_MARGIN_X    = 30;

enum SettingSubitemAnchor {
  LEFT   = -1,
  CENTER =  0,
  RIGHT  =  1,
};

class ArrowIndicator extends Indicator {
  typeLeft = null;

  constructor(_parentFrame, _subitem, _typeLeft) {
    ::Indicator.constructor(_parentFrame.layer, _parentFrame.rsc.find(_parentFrame.multi_font_path));

    typeLeft = _typeLeft;

    this.update_print();

    visible = false;
  }

  function update_print() {
    if (typeLeft) {
      this.print(FONT_ASCII_BACK);
    }
    else {
      this.print(FONT_ASCII_FORWARD);
    }
  }

  function update(_subitem) {
    if (typeLeft) {
      right = _subitem.left_fix - ARROW_MARGIN_X;
    }
    else {
      left = _subitem.right_fix + ARROW_MARGIN_X;
    }
    top = _subitem.top;
  }

};

// ----

class SettingSubItemBase extends IndicatorFitMaxWidth {
  item_param = null;
  arrowList = null;

  x_anchor = null;
  x_fix = null;
  left_fix = null;
  right_fix = null;
  max_w = null;
  m_arrow_width = null;

  index = null;
  index_width = null;

  move_locked = null;
  decide_button = null;
  decide_button_square = null;

  color = null;

  constructor(_parentFrame, _item_param, _max_width = 0) {
    arrowList = [];
    arrowList.append(ArrowIndicator(_parentFrame, this, true));  // <<
    arrowList.append(ArrowIndicator(_parentFrame, this, false)); // >>

    local font_path = _parentFrame.multi_font_path;
    if ("m_font_path" in _parentFrame)
      font_path = _parentFrame.m_font_path;
    m_arrow_width = (ARROW_MARGIN_X + arrowList[0].width)*2;
    local width = _max_width > m_arrow_width ? _max_width - m_arrow_width : 0;
    ::IndicatorFitMaxWidth.constructor( _parentFrame.layer, _parentFrame.rsc.find(font_path), width );

    visible = false;

    item_param = _item_param;
    index = _item_param.subitem.index;
    index_width = 1;

    if (!("move_lock" in _item_param.subitem)) {
      _item_param.subitem["move_lock"] <- false;
    }
    move_locked = _item_param.subitem.move_lock;

    if (!("decide_btn" in _item_param.subitem)) {
      _item_param.subitem["decide_btn"] <- false;
    }
    decide_button = _item_param.subitem.decide_btn;

    if (!("decide_btn_square" in _item_param.subitem)) {
      _item_param.subitem["decide_btn_square"] <- false;
    }
    decide_button_square = _item_param.subitem.decide_btn_square;
  }

  function init(_parentFrame, _x_fix, _top, _x_anchor = SettingSubitemAnchor.RIGHT) {
    this._init_max_w(_parentFrame);

    this.update_anchor(_x_fix, _top, _x_anchor);
  }

  function _init_max_w(_parentFrame) {
    max_w = 0;
		
    // 必要なら派生クラスでoverrideしてね
  }

  function _update_print(_index, _parentFrame) {
    print(_index.tostring());
  }

  function update(_parentFrame) {
    if (arrowList)  {
      arrowList[0].visible = false;
      arrowList[1].visible = false;
      if (visible && !move_locked) {
        if (index > this.index_min()) 
          arrowList[0].visible = true;
        if (index < this.index_max()) 
          arrowList[1].visible = true;
      }
    }

    if (color != null) {
      local text_color = color;
      if ("text_color" in item_param.subitem) {
        text_color = item_param.subitem["text_color"][index];
      }
      setFontColor(text_color);
      if (arrowList) {
        arrowList[0].setFontColor(color);
        arrowList[0].update_print();
        arrowList[1].setFontColor(color);
        arrowList[1].update_print();
      }
    }

    this._update_print(index, _parentFrame);

    if (x_anchor == SettingSubitemAnchor.LEFT) {
      left = left_fix;
    }
    else if (x_anchor == SettingSubitemAnchor.RIGHT) {
      right = right_fix;
    }
    else if (x_anchor == SettingSubitemAnchor.CENTER) {
      left  = - width / 2 + x_fix;
    }
  }

  function update_anchor(_x_fix, _top, _x_anchor) {
    top = _top;
    x_fix = _x_fix;
    x_anchor = _x_anchor;

    if (x_anchor == SettingSubitemAnchor.LEFT) {
      left_fix  = x_fix + m_arrow_width/2;
      right_fix = left_fix + max_w;
    }
    else if (x_anchor == SettingSubitemAnchor.RIGHT) {
      right_fix = x_fix;
      left_fix  = right_fix - max_w;
    }
    else {
      left_fix  = - max_w / 2 + x_fix;
      right_fix = left_fix + max_w;
    }

    if (arrowList) {
      if (arrowList[0]) 
        arrowList[0].update(this);
      if (arrowList[1]) 
        arrowList[1].update(this);
    }
  }

  function get_total_width() {
    local L = left_fix;
    local R = right_fix;
    if (this.index_max() - this.index_min() > 0) {
      if (arrowList) {
        L = arrowList[0].left;
        R = arrowList[1].right;
      }
    }

    if (null != L && null != R)
      return (R - L);
    else
      return this.width;
  }

  function lock_move(_parentFrame,_b) {
    move_locked = _b;
    update(_parentFrame);
  }

  function is_lock_move() {
    return move_locked;
  }

  function button_decide(_parentFrame, _b) {
    decide_button = _b;
    update(_parentFrame);
  }
  function button_decide_square(_parentFrame, _b) {
    decide_button_square = _b;
    update(_parentFrame);
  }

  function is_button_decide() {
    return decide_button;
  }
  function is_button_decide_square() {
    return decide_button_square;
  }

  function move_cursor(_parentFrame, adding) {
    // キー入力に合わせてインデックス更新（ループなし）
    if ( adding != 0 ) {
      local indexOld = index;

      index += adding * index_width;
      if (index < this.index_min())
        index = this.index_min();
      else if (index > this.index_max()) 
        index = this.index_max();

      this.move_cursor_skip_disabled(adding, indexOld);

      if (indexOld != index) {
        // SE再生
        if (indexOld < index) 
          ::g_menu_sound.on_value_inc();
        else 
          ::g_menu_sound.on_value_dec();
      }
    }
    
    this.update(_parentFrame);
  }

  function move_cursor_skip_disabled(_adding, _indexOld) {
  }

  function reset(_parentFrame) {
    index = item_param.subitem.index;
    move_locked = item_param.subitem.move_lock;
    decide_button = item_param.subitem.decide_btn;
    move_cursor(_parentFrame,0);
  }

  function backup() {
    item_param.subitem.index = index;
    item_param.subitem.move_lock = move_locked;
    item_param.subitem.decide_btn = decide_button;
  }

  function open(_parentFrame, _color) {
    color = _color;
    visible = true;
    update(_parentFrame);
  }

  function close() {
    visible = false;
    if (arrowList) {
      foreach (arrow in arrowList) {
        arrow.visible = false;
      }
    }
  }

  function get_value() {
    return index; // 通常はindexに等しい
  }

};

class SettingSubItem_level extends SettingSubItemBase {
  unit_str = null;

  constructor(_parentFrame, _item_param, _max_width = 0) {
    if (_item_param.subitem.form.len() < 3) {
      print("SettingSubItem_level::constructor : not match form length\n");
    }

    unit_str = get_item_string( _item_param.subitem.form[2], _parentFrame.icon_code );

    ::SettingSubItemBase.constructor(_parentFrame, _item_param, _max_width);

    // optional (indexの増減単位)
    if ((_item_param.subitem.form.len() >= 4) 
        && (typeof(_item_param.subitem.form[3]) == "integer") 
        )
      index_width = _item_param.subitem.form[3];
  }

//levelにも追加
  function reinit(_subitem_param, _parentFrame) {
    this._init_max_w(_parentFrame);
    ::SettingSubItemBase.reset(_parentFrame);
  }

  function _init_max_w(_parentFrame) {
    ::SettingSubItemBase._init_max_w(_parentFrame);

    this._update_print( this.index_min(), _parentFrame );
    max_w = width;
    this._update_print( this.index_max(), _parentFrame );
    if (max_w < width) 
      max_w = width;
  }

  function _update_print(_index, _parentFrame) {
    print(format(unit_str, _index.tointeger()));
  }

  function index_min() {
    return item_param.subitem.form[0];
  }

  function index_max() {
    return item_param.subitem.form[1];
  }

  function get_current_sequencial_index() {
    return index - this.index_min(); 
  }

  function get_sequencial_num() {
    local num = (this.index_max() - this.index_min()) + 1; 
    if (num < 0)
      num = -num;
    return num;
  }

};

class SettingSubItem_strings extends SettingSubItemBase {

  constructor(_parentFrame, _item_param, _max_width = 0) {
    if (_item_param.subitem.form.len() == 0) {
      print("SettingSubItem_strings::constructor : not match form length\n");
    }

    ::SettingSubItemBase.constructor(_parentFrame, _item_param, _max_width);
  }

  function reinit(_subitem_param, _parentFrame) {
    this._init_max_w(_parentFrame);
    ::SettingSubItemBase.reset(_parentFrame);
  }

  function _init_max_w(_parentFrame) {
    ::SettingSubItemBase._init_max_w(_parentFrame);

    for (local i = this.index_min(); i <= this.index_max(); i++) {
      this._update_print(i, _parentFrame);
      if (max_w < this.width) {
        max_w = this.width;
      }
    }
  }

  function _update_print(_index, _parentFrame) {
    local index_string = ::setting_subitem_string_get_string(item_param["subitem"], _index);
    print( get_item_string(index_string, _parentFrame.icon_code) );
  }

  function _is_disabled(_form_info) {
    return (typeof(_form_info) == "table") && ("enable" in _form_info) && (!_form_info["enable"]) ; // 無効になっているもの
  }

  function move_cursor_skip_disabled(_adding, _indexOld) {
    local index_search = index;             
    index = _indexOld;
    for (; this.index_min() <= index_search && index_search <= this.index_max(); index_search += _adding > 0 ? 1 : -1) {
      if ( ! this._is_disabled(item_param.subitem.form[index_search]) ) { // 無効になっているものを飛ばす
        index = index_search;
        break;
      }
    }
  }

  function index_min() {
    local ret = 0;
    for (local no = 0; no < item_param.subitem.form.len(); no++) {
      if ( ! this._is_disabled(item_param.subitem.form[no]) ) { // 無効になっているものを飛ばす
        ret = no;
        break;
      }
    }

    return ret;
  }

  function index_max() {
    local ret = 0;
    for (local no = item_param.subitem.form.len()-1; no >= 0; no--) {
      if ( ! this._is_disabled(item_param.subitem.form[no]) ) { // 無効になっているものを飛ばす
        ret = no;
        break;
      }
    }

    return ret;
  }

  function get_value() {
    return ::_setting_subitem_string_get_value(item_param["subitem"], index);
  }

  function get_current_sequencial_index() {
    local ret = 0;
    local index_search = index;
    for (local no = this.index_min(); no < index_search; no++) {
      if ( ! this._is_disabled(item_param.subitem.form[no]) ) { // 無効になっているものを飛ばす
        ret++;
      }
    }
    return ret;
  }

  function get_sequencial_num() {
    local ret = 0;
    for (local no = this.index_min(); no <= this.index_max(); no++) {
      if ( ! this._is_disabled(item_param.subitem.form[no]) ) { // 無効になっているものを飛ばす
        ret++;
      }
    }
    return ret;
  }

};

// ----

function setting_subitem_set_value(_subitem_param, _value)
{
  switch (_subitem_param.types) {
  case SettingSubItemTypes.STRINGS:
    ::_setting_subitem_string_set_value(_subitem_param, _value);
    break;

  default:
    _subitem_param.index = _value;
    break;
  }
}

function setting_subitem_get_value(_subitem_param, _index)
{
  local value = _index;
  switch (_subitem_param.types) {
  case SettingSubItemTypes.STRINGS:
    value = ::_setting_subitem_string_get_value(_subitem_param, _index);
    break;
  }
  return value;
}

function setting_subitem_get_value_current(_subitem_param)
{
  return ::setting_subitem_get_value(_subitem_param, _subitem_param.index);
}

function setting_subitem_get_index_from_value(_subitem_param, _value)
{
  local index = _value;
  switch (_subitem_param.types) {
  case SettingSubItemTypes.STRINGS:
    index = ::_setting_subitem_string_get_index_from_value(_subitem_param, _value);
    break;
  }
  return index;
}

function setting_subitem_string_get_string(_subitem_param, _index)
{
  local index_string = _subitem_param.form[_index];
  if (typeof index_string == "table") {
    index_string = index_string.string;
  }
  return index_string;
}

function _setting_subitem_string_set_value(_subitem_param, _value)
{
  local index = ::_setting_subitem_string_get_index_from_value(_subitem_param, _value);
  _subitem_param.index = index;
}

function _setting_subitem_string_get_value(_subitem_param, _index)
{
  local form_item = _subitem_param.form[_index];
  if (typeof form_item == "table") 
    return form_item.value;
  else 
    return _index;
}

function _setting_subitem_string_get_index_from_value(_subitem_param, _value)
{
  local index = _value;
  local form_item = _subitem_param.form[0];
  if (typeof form_item == "table") {
    for (local no = 0; no < _subitem_param.form.len(); no++) {
      if (_subitem_param.form[no].value == _value) {
        index = no;
        break;
      }
    }
  }
  return index;
}
