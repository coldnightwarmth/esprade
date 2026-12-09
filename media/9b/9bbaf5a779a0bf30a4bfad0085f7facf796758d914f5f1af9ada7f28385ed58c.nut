//----------------------------------------------------------------------
// ユーティリティ関数定義
//----------------------------------------------------------------------

//----------------------------------------------------------------------
// メッセージarrayの文字列結合
// ・メッセージarray内の要素が1以上の数値（integer）の場合は
// 　iconコードindexとみなす。
// ・メッセージarray内の要素が0の数値（integer）の場合は
// 　code_0_stringとみなす。
// ・決定ボタンに相当するiconコードのswap機能付き
//----------------------------------------------------------------------
function join_message_array(msg_array, icon_code_array, code_0_string=null)
{
  local bCircleButtonIsDecide = SystemEtc.IsCircleButtonAssignedDecide();
  local bFontIcon = false;
  if (icon_code_array && icon_code_array[0] == FONT_ICON_CODE_0_TAG)
    bFontIcon = true;

  local join_str = "";

  foreach (val in msg_array) {
    local str;
    if ( (typeof val) == "integer" ) {
      if (icon_code_array && val > 0 && val < icon_code_array.len()) {
        if (bFontIcon && false == bCircleButtonIsDecide) {
          switch (val) {
          case FontIconCodeIDs.CIRCLE:	// circle_button icon
            val = FontIconCodeIDs.CROSS;
            break;
          case FontIconCodeIDs.CROSS:	// cross_button icon
            val = FontIconCodeIDs.CIRCLE;
            break;
          case FontIconCodeIDs.CIRCLE__T:	// circle_button icon
            val = FontIconCodeIDs.CROSS__T;
            break;
          case FontIconCodeIDs.CROSS__T:	// cross_button icon
            val = FontIconCodeIDs.CIRCLE__T;
            break;
          }
        }
        str = join_str + icon_code_array[val];
      }
      else if (val == 0 && code_0_string && code_0_string.len()) {
        str = join_str + code_0_string;
      }
      else {
        if (bFontIcon) 
          str = join_str;
        else 
          str = join_str + val.tostring();
      }
    }
    else {
      str = join_str + val;
    }
    join_str = str;
  }

  return join_str;
}

// ----

s_default_language_tag <- LANGUAGE_TAG_ENGLISH;

function set_item_string_default_language(_langTag)
{
  s_default_language_tag = _langTag;
  printf("set_item_string_default_language: %s\n", _langTag);
}

function get_item_string_default_language()
{
  return s_default_language_tag;
}

//----------------------------------------------------------------------
// 表示言語
//----------------------------------------------------------------------
s_debug_language_tag <- null;

function sys_get_language_tag()
{
  if ( System.getDebugBuild() && (null != s_debug_language_tag) ) {
    return s_debug_language_tag;
  }
  local langTag = ::SystemEtc.getLanguageTag();
  if ( langTag == LANGUAGE_TAG_ENGLISH && s_default_language_tag == LANGUAGE_TAG_ENGLISH_UK ) {
    langTag = LANGUAGE_TAG_ENGLISH_UK; // 言語が英語かつパッケージのデフォルト言語がイギリス英語の場合は、イギリス英語を使う
  }
  return langTag;
}

function debug_sys_set_language_tag(_tag)
{
  s_debug_language_tag = _tag;
}

//----------------------------------------------------------------------
// 文字列の格納方法を判別して、中の文字列を返す
// 		・テーブルの場合は多言語対応もしくはpackageRegion対応と見なす
// 		・配列の場合は文字列結合を行う
// 注：配列（文字列結合）内のテーブル（多言語対応）には未対応
//----------------------------------------------------------------------
function get_item_string(item, icon_code_array=null, code_0_string=null)
{
  if ((typeof item) == "string") {
/*
//未使用なアイテムテキストの変換を使わないようにしました
    if ( regexp("MenuItemText__.*").match(item) ) {
      local table = ::_get_item_string_menu_item_text(item);
      return table ? ::get_item_string(table, icon_code_array, code_0_string) : item;
    }
    else if ( regexp("MenuInfoMsg__.*").match(item) ) {
      local table = ::_get_item_string_menu_info_msg(item);
      return table ? ::get_item_string(table, icon_code_array, code_0_string) : item;
    }
    else if ( regexp("NoticeMsg__.*").match(item) ) {
      local table = ::_get_item_string_notice_text(item);
      return table ? ::get_item_string(table, icon_code_array, code_0_string) : item;
    }
    else
*/
      return item;
  }
  else if ((typeof item) == "table") {
    item = copy_PSBValue( item ); // XXX psbやstructの対応
    local bLang = (s_default_language_tag in item);
    if (bLang) {
      local languageTag = ::sys_get_language_tag();
      local str = (languageTag in item) ? item[ languageTag ] : item[ s_default_language_tag ];
      return ::get_item_string(str, icon_code_array, code_0_string);
    }
    else {
      local regionTag = ::get_package_regionTag();
//パッケージリージョンを正しくとれるようにしました
      local str = (regionTag in item) ? item[ regionTag ] : item[ PACKAGE_REGION_USA ];
      return ::get_item_string(str, icon_code_array, code_0_string);
    }
  }
  else if ((typeof item) == "array") {
    local str = join_message_array(item, icon_code_array, code_0_string);
    return ::get_item_string(str, icon_code_array, code_0_string);
  }
  else if (item) {
    local str = item.tostring();
    return ::get_item_string(str, icon_code_array, code_0_string);
  }
  else
    return "";
}

function _get_item_string_menu_info_msg(_item)
{
  local menu_info_path = ::get_config_menu_info_path()
  return ::get_item_string_base(_item, menu_info_path, "message");
}

function _get_item_string_menu_item_text(_item)
{
  local menu_item_path = ::get_config_menu_item_path()
  return ::get_item_string_base(_item, menu_item_path, "item");
}

function _get_item_string_notice_text(_item)
{
  local notice_path = ::get_config_notice_path()
  return ::get_item_string_base(_item, notice_path, "notice");
}

function get_item_string_base(_item, _base_path, _menu_string_key)
{
  local str = null;
  local replace_path           = conv_path(CONFIG_MENU_STR_REPLACE_PATH);
  local pack_menu_string_path  = conv_path(CONFIG_TITLE_MENU_STRING_PATH, ::get_package_dev_id());
  local title_menu_string_path = conv_path(CONFIG_TITLE_MENU_STRING_PATH);
  local rsc = Resource();
  rsc.load(_base_path, replace_path, pack_menu_string_path, title_menu_string_path);
  while (rsc.loading)
    wait(0);

  local value = rsc.find(replace_path).root[_menu_string_key];
  if ( _item in value )
    _item = value[_item];

  local value_title = rsc.find(title_menu_string_path).root;
  local value_pack  = rsc.find(pack_menu_string_path).root;
  local value       = rsc.find(_base_path).root.message;
  if ( (_menu_string_key in value_title) && ( _item in value_title[_menu_string_key]) ) {
    str = copy_PSBValue( value_title[_menu_string_key][ _item ] );
  }
  else if ( (_menu_string_key in value_pack) && (_item in value_pack[_menu_string_key]) ) {
    str = copy_PSBValue( value_pack[_menu_string_key][ _item ] );
  }
  else if ( _item in value ) {
    str = copy_PSBValue( value[ _item ] );
  }
  else {
    str = "!" + _item; // キーが存在しなかった時の表示用
  }

  return str;
}

//----------------------------------------------------------------------
// 文字列中の日付指定記号を実際の日付けの数字に置き換え
function util_replace_time_string(_string, _date_info_table)
{
  local replace_table = [
                         { exp = "$yyyy", key = "year",   format = "%04d" },
                         { exp = "$mm",   key = "month",  format = "%02d" },
                         { exp = "$dd",   key = "day",    format = "%02d" },
                         { exp = "$HH",   key = "hour",   format = "%02d" },
                         { exp = "$MM",   key = "minute", format = "%02d" },
                         ];
  for (local no = 0; no < replace_table.len(); no++) {
    local index = null;
    local exp = replace_table[no]["exp"];
    while ( (index  = _string.find(exp)) != null ) {
      local before  = _string.slice(0, index);
      local after   = _string.slice(index + exp.len());
      local replace = format(replace_table[no]["format"], _date_info_table[replace_table[no]["key"]]);
      _string = before + replace  + after;
    }
  }
  return _string;
}

//----------------------------------------------------------------------
// ファイルパスからファイル名、パス、拡張子に分解して返す。
// 戻り値 : テーブル {
// 				path : path部分  (無ければ""、有れば終端に'/'を含む)
// 				name : name部分  (無ければ""、拡張子は最後のだけ取り除かれる)
// 				ext  : 拡張子部分(無ければ""、有れば先頭に'.'を含む)
// 			};
//----------------------------------------------------------------------
function fileparse(pathname)
{
  local ret = { path="", name="", ext="" };

  local last_at = function (str, sub) {
    local ret = null;
    local i = 0;
    do {
      i = str.find(sub, i);
      if (i != null) {
        i += sub.len();
        ret = i;
      }
    } while (i != null);
    return ret;
  }

  if (typeof(pathname) == "string") {
    local c0 = last_at(pathname, "/");
    local c1 = last_at(pathname, ".");

    if (c0 != null) 
      ret.path = pathname.slice(0, c0);
    else 
      c0 = 0;

    if (c1 != null) 
      ret.ext  = pathname.slice(--c1);
    else 
      c1 = pathname.len();

    ret.name = pathname.slice(c0, c1);
  }

  return ret;
}

//----------------------------------------------------------------------
// ScreenBoundsからV周波数を決定する
//----------------------------------------------------------------------
s_bInitFV <- false;
s_fFV <- null;

function init_frequency_V()
{
  local rect = System.getScreenBounds();
  local spec = System.getSpec();
  switch (spec) {
  case "psp":
    s_fFV = (60.0 * 1000.0) / 1001.0;
    break;

  case "ps3":
    if (rect.height == 576) 	// 720x576
      {
        //			s_fFV = 50.0;
        s_fFV = (60.0 * 1000.0) / 1001.0;
      }
    else
      {
        s_fFV = (60.0 * 1000.0) / 1001.0;
      }
    break;

  default:
    s_fFV = (60.0 * 1000.0) / 1001.0;
    break;
  }
	
  s_bInitFV = true;
}

function get_frequency_V()
{
  if (!s_bInitFV) 
    init_frequency_V();

  return s_fFV;
}

//----------------------------------------------------------------------
// ScreenBoundsからlayerの倍率を決定する
// （将来的には廃止）
//----------------------------------------------------------------------

function set_layer_scale(_layer)
{
  local rect = System.getScreenBounds();
  local scale = rect.height / SCREEN_YSIZE;

  _layer.setZoom(scale);
  if (1.0 != scale) {
    _layer.smoothing = true;
  }

  return scale; // 呼び元での再計算＆設定用に倍率値を返す
}

// ----

s_session_dialog_layerFolder <- null;
s_backup_control_layerFolder <- null;
s_menu_normal_layerFolder <- null;
s_game_screen_layerFolder <- null;
s_menu_bg_layerFolder <- null;

//NX用、バーチャルスクリーン
s_ScreenBG <- null;
s_ScreenBGProjection <- null;

function util_create_virtual_screen()
{
// 表示関連の取得＆初期化
  local bounds = System.getScreenBounds();
  local _screenW = bounds.width;
  local _screenH = bounds.height;
  if (s_ScreenBG && s_ScreenBG.getBounds().width != _screenW ) {
    s_ScreenBGProjection = null;
    s_ScreenBG = null;
  }

  if (s_ScreenBG == null) {
  // 新規スクリーンを作成
    s_ScreenBG = Screen(_screenW, _screenH);
//バーチャルスクリーンを黒で埋める、gDisplayのクリアカラーはOMIT
//    s_ScreenBG.setBackgroundColor(0,0,0,255);
//黒つぶしになるため、最奥でしか使えない
    s_ScreenBG.setBackgroundColor(0,0,0,0);

    s_ScreenBGProjection = ScreenProjection(s_ScreenBG);
    s_ScreenBGProjection.visible = true;
//    s_ScreenBGProjection.setPriority(PRIORITY_LAYER_FOLDER_WALLPAPER);
    s_ScreenBGProjection.setPriority(-10);
//ノーマル＝０だとメニューより上
    s_ScreenBGProjection.setCenter(s_ScreenBGProjection.width / 2, s_ScreenBGProjection.height / 2);
    s_ScreenBGProjection.setOffset(s_ScreenBGProjection.width / 2, s_ScreenBGProjection.height / 2);
  }
}

function util_create_layerFolders(_display = null)
{
  s_session_dialog_layerFolder = ScaledLayerFolder(_display, PRIORITY_LAYER_FOLDER_MENU_NOTIFY);//まわる
  s_backup_control_layerFolder = ScaledLayerFolder(_display, PRIORITY_LAYER_FOLDER_MENU_BACKUP);//まわらない
  s_menu_normal_layerFolder    = ScaledLayerFolder(_display);//まわる
  s_game_screen_layerFolder    = ScaledLayerFolder(_display, PRIORITY_LAYER_FOLDER_GAME_SCREEN);
  s_menu_bg_layerFolder        = ScaledLayerFolder(_display, PRIORITY_LAYER_FOLDER_WALLPAPER);//まわらない

  if (System.getSpec() == "nx") util_create_virtual_screen();
}

function util_get_session_dialog_layerFolder()
{
  return s_session_dialog_layerFolder;
}

function util_get_backup_control_layerFolder()
{
  return s_backup_control_layerFolder;
}

function util_get_menu_layerFolder()
{
  return s_menu_normal_layerFolder;
}

function util_get_game_screen_layerFolder()
{
  return s_game_screen_layerFolder;
}

function util_get_menu_bg_layerFolder()
{
  return s_menu_bg_layerFolder;
}

class ScaledLayerFolder extends LayerFolder {

  rotate_mode = null;

  constructor(_owner = null, _priority = null) {
    ::LayerFolder.constructor(_owner);

    rotate_mode = RotateMode.NONE;
    ::LayerFolder.setAngleDeg( _calc_deg(rotate_mode) );
    ::LayerFolder.setPriority( _priority != null ? _priority : PRIORITY_LAYER_FOLDER_MENU_NORMAL );
  }

  function _calc_deg(_mode) {
    local deg = 0;
    switch (_mode) {
    case RotateMode.NONE:    deg =   0; break;
    case RotateMode.ROT_L:   deg = -90; break;
    case RotateMode.ROT_R:   deg =  90; break;
    case RotateMode.ROT_180: deg = 180; break;
    }
    return deg;
  }
  function _calc_scale(_mode) {
//ローテーションに関係なくします
    return 1.0;
/*
    local scale = 0.7;// XXX
    switch (_mode) {
    case RotateMode.NONE:    scale = 1.0; break;
    case RotateMode.ROT_L:                break;
    case RotateMode.ROT_R:                break;
    case RotateMode.ROT_180: scale = 1.0; break;
    }
    return scale;
*/
  }


  function set_rotate_mode(_mode) {
    if (rotate_mode == _mode) {
      return;
    }
    rotate_mode = _mode;

    local deg   = _calc_deg(_mode);
    local scale = _calc_scale(_mode);
    
    ::LayerFolder.setAngleDeg( deg );
    ::LayerFolder.setZoom( scale );
  }

};

class ScaledLayer extends LayerFit {

  constructor(owner = null) {
    ::LayerFit.constructor( owner ? owner : ::util_get_menu_layerFolder() );

    ::LayerFit.setFitHeight( SCREEN_YSIZE );
  }

  function registerMotionResource(_motion_psb, _purge_psb = null) {
    if ( null != _purge_psb && "ps3" == System.getSpec() )
      _motion_psb.preparePurge();

    local resourceId = ::Layer.registerMotionResource(_motion_psb);

    if ( null != _purge_psb && "ps3" == System.getSpec() )
      _motion_psb.purgeStreamEntity();

    return resourceId;
  }

  function clip_coord_by_safe_area(_coord_x, _coord_y, _check_bounds) {
    local safe_bounds = SystemEtc.getSafeScreenBounds();
    local scale = this.getFitScale();
    {
      // XXX （将来的には廃止）D5スケールでの座標に変換
      safe_bounds.left   /= scale;
      safe_bounds.right  /= scale;
      safe_bounds.top    /= scale;
      safe_bounds.bottom /= scale;
    }

    if (_coord_x + _check_bounds.left < safe_bounds.left)
      _coord_x = safe_bounds.left - _check_bounds.left;
    if (_coord_x + _check_bounds.right > safe_bounds.right)
      _coord_x = safe_bounds.right - _check_bounds.right;

    if (_coord_y + _check_bounds.top < safe_bounds.top)
      _coord_y = safe_bounds.top - _check_bounds.top;
    if (_coord_y + _check_bounds.bottom > safe_bounds.bottom) {
      _coord_y = safe_bounds.bottom - _check_bounds.bottom;
    }

    return {x = _coord_x, y = _coord_y};
  }

};

// ----

// リリース時キャッシュするリソース用
class ResourceCache {
  m_rsc = null;
  m_path = null;

  constructor() {
    m_rsc = null;
    m_path = [];
  }
  
  function init(_path) {
    local path;
    if ( "array" == typeof(_path) ) {
      path = _path;
    }
    else {
      path = [];
      path.append(_path);
    }

    local no; 
    for (no = 0; no < path.len() && no < m_path.len(); no++) {
      if (path[no] != m_path[no])
        break;
    }
    if (no != path.len()) {
      m_path = path;
      if (null == m_rsc)
        m_rsc = Resource();
      else
        m_rsc.unload();

      m_rsc.load(m_path);
      while (m_rsc.loading)
        wait(0);
    }
  } 

  function get(_path) {
    return m_rsc.find(_path);
  }

};

// ----

// 指定サイズ以上になったら幅を縮小して指定幅に収まるように表示するインジケータ
class IndicatorFitMaxWidth extends Indicator {
  
  m_max_width = null;
  m_text = "";

  constructor(_layer, _font, _max_width = 0) {
    m_max_width = _max_width;
    ::Indicator.constructor(_layer, _font);
  }

  function print(_text) {
    m_text = _text;
    ::Indicator.print(m_text);
    if (m_max_width != 0 && m_max_width < this.width) {
      local old_scale = ::Indicator.getFontScaleX();
      ::Indicator.setFontScaleX( old_scale * m_max_width / this.width );
      ::Indicator.print(m_text);
    }
  }

  function setFontScaleX(_scaleX) {
    ::Indicator.setFontScaleX( _scaleX );
    this.print( m_text );
  }

};

// ----

class PauseMenuControlRegion {
  
/////  m_latency_region = null;
  m_screen_saver = null;
  
  constructor() {
/////    m_latency_region = DrawLatencyInPlayerControlRegion(DrawLatencyInPlayerControlRegion.NOT_PLAYER_CONTROL);
    m_screen_saver   = EnableScreenSaverRegion(true);
  }

};

// ----

class DrawLatencyInPlayerControlRegion extends Object {

  m_last = null;
  static NOT_PLAYER_CONTROL = true;

  constructor(_not_player_control = false) {
    ::Object.constructor();

    m_last = System.getDrawLatency();
    local disable_1v = ::util_is_disable_1v();
    local latency = (_not_player_control || disable_1v) ? SystemDrawLatency.MODE_2V : SystemDrawLatency.MODE_1V;
    if ( ::util_is_use_3dmode() ) {
      latency = SystemDrawLatency.MODE_2V; // XXX 現状360で60でまわらないので
    }
    System.setDrawLatency( latency );
    printf("\n\nSet to Latency %s->%s\n\n", m_last, latency);
  }

  function destructor() {
    System.setDrawLatency( m_last );
    printf("\n\nReturn to Latency %s\n\n", m_last);
  }

};

// ----

class EnableScreenSaverRegion extends Object {

  m_last = null;

  constructor(_enable) {
    ::Object.constructor();

    m_last = SystemEtc.getEnableScreenSaver();
    SystemEtc.setEnableScreenSaver( _enable );
  }

  function destructor() {
    SystemEtc.setEnableScreenSaver(m_last);
  }

};

//----------------------------------------------------------------------
// PSBValueの完全なコピーを生成する
//----------------------------------------------------------------------
function _recursive_copy_PSBValue(dst, srcValue)
{
  switch (typeof srcValue) {
  case "null":
  case "integer":
  case "float":
  case "bool":
    dst = srcValue;
  break;

  case "string":
    dst = srcValue.slice(0);
    break;

  case "array":
    dst = [];
    foreach (val in srcValue) {
      dst.append( _recursive_copy_PSBValue(null, val) );
    }
    break;

  case "table":
    dst = {};
    foreach (key, val in srcValue) {
      dst[ key ] <- _recursive_copy_PSBValue(null, val);
    }
    break;
  }
	
  return dst;
}

function copy_PSBValue(srcValue)
{
  local copied_table = _recursive_copy_PSBValue(null, srcValue);
  return copied_table;
}

//----------------------------------------------------------------------
// テーブルから同一構造のStructへ各フィールド値を代入する
//----------------------------------------------------------------------
function setField_Table2Struct(_dstStruct, _srcTable)
{
  _recursive_setField_Table2Struct(_dstStruct.root, _srcTable)
}

function _recursive_setField_Table2Struct(_dst, _src)
{
  switch (typeof _src) {
  case "array":
    // Structの配列は全要素同一型
    switch (typeof _src[ 0 ]) {
    case "array":
    case "table":
      local src_len = _src.len();
      local dst_len = _dst.len();
      for (local index = 0; index < src_len && index < dst_len; index++) {
        _recursive_setField_Table2Struct(_dst[ index ], _src[ index ]);
      }
      break;

    default:
      local src_len = _src.len();
      local dst_len = _dst.len();
      for (local index = 0; index < src_len && index < dst_len; index++) {
        _dst[ index ] = _src[ index ];
      }
      break;
    }
    break;

  case "table":
    foreach (key, val in _src) {
      switch (typeof val) {
      case "array":
      case "table":
        _recursive_setField_Table2Struct(_dst[ key ], val);
        break;

      default:
        _dst[ key ] = val;
        break;
      }
    }
    break;

  default:
    printf("\n\t_recursive_setField_Table2Struct: Illegal struct src=%s typeof src=%s dst=%s\n\n", _src, typeof _src, _dst);
    break;
  }
	
  return _dst;
}

//----------------------------------------------------------------------
// Structから同一構造を持つTableを生成する
//----------------------------------------------------------------------
function copy_Struct2Table(_srcStruct)
{
  local srcValue = _srcStruct.getRoot();
  return _recursive_copy_Struct2Table(srcValue)
}

function _recursive_copy_Struct2Table(_src)
{
  local dst = null;
  switch (typeof _src) {
  case "array":
    // Structの配列は全要素同一型
    dst = [];
    switch (typeof _src[ 0 ]) {
    case "array":
    case "object":
      local src_len = _src.len();
      for (local index = 0; index < src_len; index++) {
        dst.append( _recursive_copy_Struct2Table(_src[ index ]) );
      }
      break;

    default:
      local src_len = _src.len();
      for (local index = 0; index < src_len; index++) {
        dst.append( _src[ index ] );
      }
      break;
    }
    break;

  case "object":
    dst = {};
    foreach (key, val in _src) {
      switch (typeof val) {
      case "array":
      case "object":
        dst[ key ] <- _recursive_copy_Struct2Table(val);
        break;

      default:
        dst[ key ] <- val;
        break;
      }
    }
    break;

  default:
    printf("\n\t_recursive_copy_Struct2Table: Illegal struct src=%s typeof src=%s dst=%s\n\n", _src, typeof _src, dst);
    break;
  }
	
  return dst;
}

//----------------------------------------------------------------------
// _targetテーブルに_srcをテーブルを上書きマージする
//----------------------------------------------------------------------
function merge_tables(_src, _target)
{
  // printf("merge_tables: src=%s typeof src=%s _target=%s typeof _target=%s\n", _src, typeof _src, _target, typeof _target);
  switch (typeof _src) {
  case "array":
    if ( (null == _target) || (typeof _target != "array") ) 
      _target = [];
    local src_len = _src.len();
    for (local index = 0; index < src_len; index++) {
      switch (typeof _src[ 0 ]) {
      case "array":
      case "table":
        if (_target.len() > index)
          _target[index] = merge_tables(_src[ index ], _target[index]);
        else
          _target.append( merge_tables(_src[ index ], null) );
      break;

      default:
        // printf("\tmerge_tables: index=%10d val=%s\n", index, _src[index]);
        if (_target.len() > index)
          _target[index] = _src[index];
        else
          _target.append( _src[ index ] );
        break;
      }
    }
    break;

  case "table":
    if ( (null == _target) || (typeof _target != "table") ) 
      _target = {};
    foreach (key, val in _src) {
      switch (typeof val) {
      case "array":
      case "table":
        if (key in _target) 
          _target[ key ] = merge_tables(val, _target[ key ]);
        else
          _target[ key ] <- merge_tables(val, null)
        break;

      default:
        // printf("\tmerge_tables: key=%-20s val=%-20s\n", key, val);
        if (key in _target) 
          _target[ key ] = val;
        else
          _target[ key ] <- val;
        break;
      }
    }
    break;

  default:
    printf("\n\tmerge_tables: Illegal struct src=%s typeof src=%s _target=%s\n\n", _src, typeof _src, _target);
    break;
  }
	
  return _target;
}

//----------------------------------------------------------------------
// リプレイ再生 リセット
//----------------------------------------------------------------------
function reset_play_replay(_is_rankingattack = false)
{
  // リプレイ再生 リセット
  ::g_emu_task.setPlayReplayMode(PlayReplayMode.RESET);

  // PlayReplayMode.RESETが未サポート？
  if ( ::g_emu_task.getPlayReplayMode() != PlayReplayMode.RESET) {
    // リプレイ再生 開始
    ::start_replay_play( _is_rankingattack );
  }
  else {
    // PlayReplayMode.RESETがサポートされてるなら、あとは勝手に
    // リセット後にPlayReplayMode.PLAY_REPLAY_PLAYへ移行する
  }

  if ( ::g_replay_control ) {
    ::g_replay_control.reseted_play_replay();
  }

  local state_check = ::g_emu_task.getStateCheckControl();
  if ( null != state_check ) {
    state_check.init_status(::g_emu_task, ::g_systemdata);
  }
}

//----------------------------------------------------------------------
// リプレイ再生が終わったか
//----------------------------------------------------------------------
function is_replay_complete(_emu_task)
{
  return _emu_task.replayComplete && (
                                      (_emu_task.replayMode == "record") ||
//                                      (_emu_task.replayMode == "play" && (_emu_task.getPlayReplayMode() != PlayReplayMode.PAUSE))
                                      (_emu_task.replayMode == "play")
                                      );
}

//----------------------------------------------------------------------
// 名前で設定、検索を行うキーリスト
//	動的な変数として使える
//----------------------------------------------------------------------
listItemKey <- null;
listItemKeyMode <- true;

class listItemKeyData
{
	name = null;
	key  = null;
	init = null;

	constructor(_name, _item)
	{
		name = _name;
		key  = _item;
		init = _item;
	}
};

//記録、検索の有無を設定
function modetItemKey(_mode)
{
	listItemKeyMode = _mode
}

//名称をつけてキーを設定
function setItemKey(name, itemKey)
{
	if( listItemKeyMode == false )
	{
		return false;
	}

	if( listItemKey == null )
	{
		listItemKey = [];
	}
	else
	{
		//登録内に見つかったらキーを変更
		foreach(item in listItemKey)
		{
			if( item.name == name )
			{
				item.key = itemKey;
				return true;
			}
		}
	}

	listItemKey.append
	(
		listItemKeyData
		(
			name,
			itemKey
		)
	);

	return false;
}

//名称からキーを検索
//（みつからない場合は、初期値を設定して返す）
function getItemKey(name, initKey=0)
{
	if( listItemKeyMode == false )
	{
		return initKey;
	}

	if( listItemKey == null )
	{
		listItemKey = [];
	}
	else
	{
		//登録量が多くなった場合の検索速度が心配。（毎サイクル呼ぶような処理には適していない）
		foreach(item in listItemKey)
		{
			if( item.name == name )
			{

				return item.key;
			}
		}
	}

	listItemKey.append
	(
		listItemKeyData
		(
			name,
			initKey
		)
	);

	return initKey;
}

//登録されているキーを削除する
//	何か削除できたらtrueを返す
function delItemKey(name=null, itemKey=null)
{
	if( listItemKey == null )
	{
		return false;
	}

	//名称で検索して削除
	if( name )
	{
		foreach(item in listItemKey)
		{
			if( item.name == name )
			{
				listItemKey.remove(item);
				return true;
			}
		}
	}
	//キーで検索して見つかったもの全てを削除
	else
	if( itemKey )
	{
		local result = false;
		foreach(item in listItemKey)
		{
			if( item.key == itemKey )
			{
				result = true;
				listItemKey.remove(item);
			}
		}

		return result;
	}
	//全削除
	else
	{
		listItemKey = null;

		return true;
	}

	return false;
}

//初期値に戻す(initKey設定時は初期値を変えて設定)
function initItemKey(name, initKey=null )
{
	if( listItemKey == null )
	{
		return false;
	}

	{
		foreach(item in listItemKey)
		{
			if( item.name == name )
			{
				//再設定
				if( initKey )
				{
					item.init = initKey;
				}

				item.key = item.init

				return true;
			}
		}
	}

	return false;
}

//全てのキーを初期値に戻す
function initallItemKey()
{
	if( listItemKey == null )
	{
		return false;
	}

	{
		foreach(item in listItemKey)
		{
			item.key = item.init
			printf( ">%s	%s\n", item.name, item.key );
		}
	}

	return true;
}

//----------------------------------------------------------------------
// １６進数の文字列を数値に変換
//----------------------------------------------------------------------
function hexstr_tointeger(str)
{
	local num = 0;				// 結果
	local mul = 1;				// 桁ごとの基本値

	//最後の文字から順番に変換
	for( local i = (str.len() - 1) ; i >= 0 ; i-- )
	{
		local tgt = str[i];

		switch( tgt )
		{
		case '0':
		case '1':
		case '2':
		case '3':
		case '4':
		case '5':
		case '6':
		case '7':
		case '8':
		case '9':
			num += (tgt - '0'     ) * mul;
		break;
		case 'a':
		case 'b':
		case 'c':
		case 'd':
		case 'e':
		case 'f':
			num += (tgt - 'a' + 10) * mul;
		break;
		case 'A':
		case 'B':
		case 'C':
		case 'D':
		case 'E':
		case 'F':
			num += (tgt - 'A' + 10) * mul;
		break;
		//対象外の文字は無視する
		default:
			continue;
		break;
		}

		//桁上がり
		mul *= 16;
	}

	return num;
}


//----------------------------------------------------------------------
// 文字列中の半角スペースを全角スペースに変換
//----------------------------------------------------------------------
function string_half_space_to_wide_space(_str)
{
  local ret_str = "";
  for (local no = 0; no < _str.len(); no++) {
    local letter = _str.slice(no, no+1);
    ret_str += (" " == letter) ? "　" : letter;
  }

  return ret_str;
}

//----------------------------------------------------------------------
// SD4:3解像度モードか
//----------------------------------------------------------------------
function is_screen_mode_sd4_3()
{
  return is_screen_mode_sd() && !is_screen_mode_wide();
}

//----------------------------------------------------------------------
// SD解像度モードか
//----------------------------------------------------------------------
function is_screen_mode_sd()
{
  return System.getScreenBounds().height <= 576.0;
}

//----------------------------------------------------------------------
// WIDE解像度か
//----------------------------------------------------------------------
function is_screen_mode_wide()
{
  return System.getScreenBounds().height / System.getScreenBounds().width <= 0.7;
} 

function get_scale_value_to_fit_wide()
{
  local width = SCREEN_YSIZE * System.getScreenBounds().width / System.getScreenBounds().height;
  return width / SCREEN_XSIZE;
}


// 外部参照で複数に分かれている可能性のあるモーションファイルを登録する
function register_multi_motion_to_layer(_layer, _config, _key, _default_path = null, _purge = null, _ignore_language = false)
{
  local key_base = _key + "_base";
  local paths = ::get_multi_motion_paths(_config, _key, _default_path, _ignore_language);
  local rsc = Resource();
  rsc.load(paths);
  while (rsc.loading) {
    wait(0);
  }
  for (local no = 0; no < paths.len(); no++) {
    _layer.registerMotionResource( rsc.find(paths[no], _purge) );
  }
}

// 外部参照で複数に分かれている可能性のあるモーションファイルのファイルリストを取得する
function get_multi_motion_paths(_config, _key, _default_path = null, _ignore_language = false)
{
  local key_base = _key + "_base";
  local motion_base_path = key_base in _config ? ::conv_path( ::get_motion_path_by_environment(_config[key_base]) ) : null;
  local motion_lang_path = _key     in _config ? ::conv_path( ::get_motion_path_by_environment( _config[_key]   ) ) : null;
  local lists = [];
  if (motion_base_path) {
    lists.append(motion_base_path);
  }
  if (motion_lang_path) {
    lists.append(motion_lang_path);
  }
  else if (_default_path) {
    lists.append(_default_path);
  }
  
  return lists;
}

function get_motion_path_by_environment(_motion_path, _ignore_language = false)
{
  if (_ignore_language || (typeof _motion_path == "string")) { 
    return "motion/" + _motion_path + ".psb";
  }
  else {
    return "motion/" + ::get_item_string(_motion_path) + ".psb";
  }
}

//----------------------------------------------------------------------
// replay_structにロード済みのリプレイを再生する
//----------------------------------------------------------------------
function play_replay_on_replay_struct()
{
  local result = null;
  local replay_struct = ::get_backup_struct(BackupSegmentTypes.EMU_REPLAY1);
  local replay_mode   = replay_struct.root._01_added_value._09_mode;

  if ( ::isDebugBuild() ) {
    if ( ::g_input.key(KEY.L) ) {
      ::host_save_emulator_replaydata(true);
    }
    else if ( ::g_input.key(KEY.L2) ) {
      ::host_load_emulator_replaydata();
    }
    else if ( ::g_input.key(KEY.R) ) {
      switch (replay_mode) {
      case BackupGameMode.RANKING:
        ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) );
        ::save_replay_data();
        break;

      default:
        create_savedata_capture(); // セーブデータicon用 emu画面キャプチャ
        ::save_replay_data();
        release_savedata_capture(); // セーブデータicon用 emu画面キャプチャ解放
        break;
      }
    }
  }

  switch (replay_mode) {
  case BackupGameMode.RANKING:
    result = ::play_rankingattack_replay();
    break;

  default:
    ::util_load_script( conv_path(SCRIPT_PLAY_STANDALONE_PATH) );
    local disable_sns = replay_struct.root._01_added_value._07_bitflag & BackupReplaydataBitFlag.DISABLE_SNS;
    result = ::play_standalone(true, replay_mode, disable_sns);
    break;
  }
  return result;
}

//----------------------------------------------------------------------
// replay_structにロード済みのトライアルのリプレイを再生する
//----------------------------------------------------------------------
function play_rankingattack_replay(_from_leaderboard = false)
{
  local rsc = Resource();
  local replay_struct_path = conv_path(STRUCT_REPLAYDATA_PATH);
//リプレイセーブデータストラクトをタイトル固有で設定できるようにしました
  local _title_prof = ::get_current_title_prof();
  if ("use_title_struct_replaydata" in _title_prof && _title_prof.use_title_struct_replaydata) {
    replay_struct_path = conv_path(TITLE_STRUCT_REPLAYDATA_PATH);
  }

  rsc.load(replay_struct_path);
  while (rsc.loading)
    wait(0);

  local game_exit = false;
  local replay_struct_src = ::get_backup_struct(BackupSegmentTypes.EMU_REPLAY1);
  local replay_struct_dst = Struct( rsc.find(replay_struct_path) );
  if ( BinaryUtil.Struct2Struct(replay_struct_dst, replay_struct_src) && ::set_replay_data_to_emu(replay_struct_src) ) {
    ::util_load_script( conv_path(SCRIPT_PLAY_RANKINGATTACK_PATH) );
    ::util_load_script( conv_path(SCRIPT_PLAY_REPLAY_PATH) );
    game_exit = ::play_rankingattack(::get_rankingattack_kind_from_savedata( replay_struct_src.root._01_added_value._10_submode ),
                                     true,
                                     replay_struct_dst,
                                     _from_leaderboard,
                                     replay_struct_src.root._01_added_value._07_bitflag & BackupReplaydataBitFlag.DISABLE_SNS
                                     );
  }
  return game_exit;
}

//----------------------------------------------------------------------
// ロードしたconfigをキャッシュして取得するためのラッパー
s_loaded_config <- {};

function util_load_psb_get_by_instance(_path, _only_cache_when_release_build = false)
{
  local force_reload = _only_cache_when_release_build && ::isDebugBuild(); // 読み替えると最後の参照しか生きていないので、instanceで使う時は読み替えず常にキャッシュ
  if ( !(_path in s_loaded_config) || force_reload ) {
    s_loaded_config[_path] <- ResourceCache();
  }
  s_loaded_config[_path].init(_path);
  return s_loaded_config[_path].get(_path);
}

function util_load_config(_path)
{
  return copy_PSBValue( ::util_load_psb_get_by_instance(_path, true).root );
}

//----------------------------------------------------------------------
// 実際にゲームするプレイヤー人数
function util_get_player_real_num(_title_prof = null, _gameRegionTag = null)
{
  local title_prof = (null == _title_prof) ? ::get_current_title_prof() : _title_prof;
  local gameRegionTag = (null == _gameRegionTag) ? ::g_systemdata.get_data_setting_etc__game_regionTag() : _gameRegionTag;

  if ( "player_num" in title_prof.m2epi.version[gameRegionTag] ) {
    return title_prof.m2epi.version[gameRegionTag].player_num;
  }
  else {
    return title_prof.player_num;
  }
}

// 有効なコントローラ数(通常はプレイヤー人数に一致)
function util_get_player_input_num(_title_prof = null, _gameRegionTag = null)
{
  local title_prof = (null == _title_prof) ? ::get_current_title_prof() : _title_prof;

  if ( "player_input_num" in title_prof)
    return title_prof.player_input_num;
  else
    return ::util_get_player_real_num(title_prof, _gameRegionTag);
}

// ゲーム設定がある(主にアーケード)タイトルか
function util_is_use_gamesettings()
{
  local title_prof = ::get_current_title_prof();
  if ( "use_gamesettings" in title_prof && title_prof.use_gamesettings )
    return true;
  else 
    return false;
}

// 立体視3D表示に対応したタイトルか
function util_is_use_3dmode(_title_prof = null)
{
  local title_prof = (null == _title_prof) ? ::get_current_title_prof() : _title_prof;
  if ( "use_3dmode" in title_prof && title_prof.use_3dmode )
    return true;
  else 
    return false;
}

// ネットワークマルチプレイに対応したタイトルか
function util_is_use_multiplay()
{
  local title_prof = ::get_current_title_prof();

  if ( "use_multiplay" in title_prof && title_prof.use_multiplay )
    return true;
  else 
    return false;
}

// SRAMクリア(プレイデータリセット)に対応したタイトルか
function util_is_use_sram_clear()
{
  local title_prof = ::get_current_title_prof();

  if ( "use_sram_clear" in title_prof && title_prof.use_sram_clear )
    return true;
  else 
    return false;
}

// 1Vを許可しないタイトルか
function util_is_disable_1v()
{
  local title_prof = ::get_current_title_prof();

  if ( "disable_1v" in title_prof && title_prof.disable_1v )
    return true;
  else 
    return false;
}

// 画面モードファインの正数倍方向を逆転させるか
function util_is_screen_fine_reverse()
{
  local title_prof = ::get_current_title_prof();
  if ( "screen_fine_reverse" in title_prof && title_prof.screen_fine_reverse )
    return true;
  else 
    return false;
}

// 実績に対応したタイトルか
function util_is_medal_system_support()
{
  local title_prof = get_current_title_prof();

  if ( "medal_system_support" in title_prof && title_prof.medal_system_support )
    return true;
  else
    return false;
}

// ステートロード時にsramを反映させないタイトルか
function util_is_no_update_sram_when_state_load()
{
  local title_prof = get_current_title_prof();

  if ( "sram_noupdate_when_state_load" in title_prof.m2epi && title_prof.m2epi.sram_noupdate_when_state_load )
    return true;
  else
    return false;
}

// ステートロード時のシステム状態変更チェックでSRAMの変更を考慮しないタイトルか
function util_is_no_check_sram_when_state_load()
{
  local title_prof = get_current_title_prof();

  if ( "sram_nocheck_when_state_load" in title_prof.m2epi && title_prof.m2epi.sram_nocheck_when_state_load )
    return true;
  else
    return false;
}

// バックアップメモリが存在するか
function util_is_sram_support()
{
  local title_prof = get_current_title_prof();

  if ( "sram_support" in title_prof.m2epi && title_prof.m2epi.sram_support )
    return true;
  else
    return false;
}

// 起動時デバッグ用ログ出力ありのタイトルか
function util_is_debug_logging_at_start()
{
  local title_prof = get_current_title_prof();

  if ( "debug_logging" in title_prof.m2epi && title_prof.m2epi.debug_logging )
    return true;
  else
    return false;
}

// IDダブ割当許可タイトルか
function util_is_enable_same_pad_id_assign()
{
  local title_prof = ::get_current_title_prof();

  if ( "enable_same_id_assign" in title_prof.controller && title_prof.controller.enable_same_id_assign )
    return true;
  else
    return false;
}

// --

// タイトル画面ありか
function util_is_exist_title_screen()
{
  return (
          ::is_package_containing_multi_title() // 複数タイトルまとめパックはタイトル画面あり
          || System.getSpec() == "x360"         // 360はサインインの関係で必ずタイトル画面あり
          );
}

// エミュレータの3Dモードからシステムの3Dモードを設定する
function util_set_system_3d_mode(_m2epi_3dmode) {
  switch (_m2epi_3dmode) {
  case M2Epi3DMode.FRAMEPACKING:
    System.setStereo3DMode(1);
    break;

  case M2Epi3DMode.SIDEBYSIDE:
    System.setStereo3DMode(2); // real side by side
    break;

  default:
    System.setStereo3DMode(0);
    break;
  }
}

// エミュレータの3Dモードからシステムの3Dが必要か判定
function util_is_need_system_3d(_m2epi_3dmode) {
  if (M2Epi3DMode.FRAMEPACKING == _m2epi_3dmode)
    return true;
  else 
    return false;
}

// ----

// ボタンを押したPadのidを取得する
function util_get_start_pad_id(_key)
{
  local start_pad_bits = ::g_input.padOnKeyPressed(_key, false);
  local start_player_no = 0;
  local padNum = ::g_inputHub.inputNum;  // コントローラID数
  local start_pad_id = 0;
  for (local pad_id = 0; pad_id < padNum; pad_id++) {
    if ( (1 << pad_id) & start_pad_bits ) {
      start_pad_id = pad_id;
      break;
    }
  }
  printf("key=0x%08x: start_pad_bits=0x%08x, connected=0x%08x, inputNum = %d -> start_pad_id = %d\n", _key, start_pad_bits, ::g_inputHub.connected, padNum, start_pad_id);
  return start_pad_id;
}

// ボタンを押したPadに割り当てられているプレイヤーを取得する(割り当てがなければnull)
function util_get_start_player_no(_key)
{
  local start_pad_id    = ::util_get_start_pad_id(_key);
  local paramLists_IDs  = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
  local start_player_no = null;
  for (local player_no = 0; player_no < ::util_get_player_real_num(); player_no++) {
    if (paramLists_IDs[player_no] == start_pad_id) {
      start_player_no = player_no;
      break;
    }
  }
  return start_player_no;
}

// 完全版購入
function util_buy_full_game(_pad_id)
{
  ::check_login(_pad_id);

  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);

  if ( SystemEtc.buyFullGame(_pad_id, title_item) ) {
    while (!SystemEtc.IsNeedPausing()) {
      wait(0);
    }
    while ( SystemEtc.IsNeedPausing()) {
      wait(0);
    }
  }

  SystemEtc.updateTrialVersionStatus(); // 購入済み確認

  if ( !::util_is_trial_version() ) {
    ::g_systemdata.login_game_start(_pad_id, true);
  }
}

// 体験版か
function util_is_trial_version()
{
  // XXX isshiki debugで体験版をテストするときはここをカット
  if ( ::isDebugBuild() )  
     return false; // XXX 常に完全版

  return SystemEtc.isTrialVersion();
}

// 指定したプレイヤーに割り当てられているコントローラがプライマリコントローラか
function util_is_play_at_primary_controller(_player_no)
{
  if ( SystemEtc.isExistPrimaryController() ) {
    local primaryID = SystemEtc.getPrimaryUserIndex();
    local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
    return ( primaryID == paramLists_IDs[_player_no] );
  }
  else
    return true; // プライマリコントローラの概念がないシステムでは常にプライマリと判断
}

// ボタンを押してゲームを開始したPadのidを元に、各playerにidを自動割り当てする
function util_set_auto_pad_id(_key)
{
  local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
  local start_pad_id = ::util_get_start_pad_id(_key);
  local player1_pad_id_old = paramLists_IDs[0];
  paramLists_IDs[0] = start_pad_id; // プレイヤー1に開始したpad_idを割当
  
  // プレイヤー2以降が存在すれば、1に割り当てたものと同じものがないように調整
  if ( !::util_is_enable_same_pad_id_assign() || (start_pad_id != player1_pad_id_old) ) {
    _util_set_auto_pad_id_fix_new_without_start_id(paramLists_IDs, start_pad_id, player1_pad_id_old);
  }

  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(paramLists_IDs);
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).complete_only_IDs(true);
}

// プレイヤー2以降が存在すれば、ゲームスタート用に割り当てたものと同じものがないように調整
function _util_set_auto_pad_id_fix_new_without_start_id(_paramLists_IDs, _start_pad_id, _old_pad_id)
{
//  local playerNum = ::util_get_player_input_num();
/// XXX isshiki
  local playerNum = ::util_get_player_real_num(); // ゲームの入力デバイス数ではなく、実際のプレイ人数分を確認
  for (local player_no = 1 ; player_no < playerNum; player_no++) {
    local pad_id = _paramLists_IDs[player_no];
    if (_start_pad_id == pad_id) {
      _paramLists_IDs[player_no] = _old_pad_id; 
      break;
    }
  }
}

// アクティブで余っているidを検索
function _util_found_auto_pad_id_active_empty(_paramLists_IDs, _pad_id_player, _player_no_decide)
{
  local pad_id_active_empty = -1;
  local padConnected = ::g_inputHub.connected;
  local padNum = ::g_inputHub.inputNum;  // コントローラID数
  for (local pad_id = 0; pad_id < padNum; pad_id++) {
    if ( ( (1 << pad_id) & padConnected ) ) {
      // アクティブなコントローラ
      local is_empty_id = true;
      for (local player_no_check = 0; player_no_check < _player_no_decide; player_no_check++) {
        if (pad_id == _paramLists_IDs[player_no_check]) {
          is_empty_id = false;
          break;
        }
      }
      if (is_empty_id) {
        pad_id_active_empty = pad_id;
        printf("player_no:%d found empty active id %d.\n", _player_no_decide, pad_id);
        break;
      }
    }
  }
  return pad_id_active_empty;
}

// ダブってID設定されるのを回避
function util_set_pad_id_with_check_same(_paramLists_IDs, _decide_player, _old_id)
{
  if ( ::util_is_enable_same_pad_id_assign() ) {
    // ダブ割当許可タイトル
    return false;
  }
  else {
    local playerNum = ::util_get_player_real_num(); // ゲームの入力デバイス数ではなく、実際のプレイ人数分を確認
    local decideId  = _paramLists_IDs[_decide_player];
    printf("old_id = %s decide_id=%s\n", _old_id, decideId);
    for (local player_no = 0; player_no < playerNum; player_no++) {
      if ( player_no != _decide_player && decideId == _paramLists_IDs[player_no] ) {
        _paramLists_IDs[player_no] = _old_id;
      }
    }
  }

  return true;
}

// ポーズメニュー用のキーを取得
s_pad_key_for_menu <- [KEY.SELECT,KEY.SELECT];

function util_get_pad_key_for_menu(_player = 0)
{
  return s_pad_key_for_menu[_player];
}

function util_update_pad_key_for_menu(_key)
{
//  local player_num = ::util_get_player_input_num();
/// XXX isshiki
  local player_num = ::util_get_player_real_num(); // ゲームの入力デバイス数ではなく、実際のプレイ人数分を確認
  for (local player_no = 0; player_no < player_num; player_no++) {
    if (_key[player_no] != null) {
//    printf("util_update_pad_key_for_menu 0x%08x\n", _key[_player]);
      s_pad_key_for_menu[player_no] = _key[player_no];
    }
  }
}

// リスタート用のキーを取得
s_pad_key_for_restart <- [0,0];

function util_get_pad_key_for_restart(_player = 0)
{
  return s_pad_key_for_restart[_player];
}

function util_update_pad_key_for_restart(_key)
{
//  local player_num = ::util_get_player_input_num();
/// XXX isshiki
  local player_num = ::util_get_player_real_num(); // ゲームの入力デバイス数ではなく、実際のプレイ人数分を確認
  for (local player_no = 0; player_no < player_num; player_no++) {
    if (_key[player_no] != null) {
//printf("util_update_pad_key_for_restart 0x%08x\n", _key[player_no]);
      s_pad_key_for_restart[player_no] = _key[player_no];
    }
  }
}

// 連射速度変更のキーを取得
s_pad_key_for_rapid <- [0,0];

function util_get_pad_key_for_rapid(_player = 0)
{
  return s_pad_key_for_rapid[_player];
}

function util_update_pad_key_for_rapid(_key)
{
//  local player_num = ::util_get_player_input_num();
/// XXX isshiki
  local player_num = ::util_get_player_real_num(); // ゲームの入力デバイス数ではなく、実際のプレイ人数分を確認
  for (local player_no = 0; player_no < player_num; player_no++) {
    if (_key[player_no] != null) {
//    printf("util_update_pad_key_for_rapid 0x%08x\n", _key[player_no]);
      s_pad_key_for_rapid[player_no] = _key[player_no];
    }
  }
}

// 連射速度変更のキーを取得
s_rapid_speed <- [0,0];
const s_rapid_speed_list_num = 5;
function util_reset_rapid_speed()
{
  local player_num = 2;
  for (local player_no = 0; player_no < player_num; player_no++) {
    s_rapid_speed[player_no] = 0;
    util_system_set_rapid_speed(player_no);
  }
}
function util_get_rapid_speed(_player = 0)
{
  local s_rapid_speed_list = [10,12,15,20,30];

  return s_rapid_speed_list[s_rapid_speed[_player]];
}
function util_update_rapid_speed(_player = 0)
{
  s_rapid_speed[_player] = (s_rapid_speed[_player] + 1) % s_rapid_speed_list_num;
  printf("rapid speed = %d\n", util_get_rapid_speed(_player));
}

function util_system_set_rapid_speed(_player = 0)
{
  local _data = [0,0,0,0,0, 0,0,0,0,0];
  local _data_rapid_speed = [0,0,0,0,0, 0,0,0,0,0];
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key_unit(_player,_data);
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_unit(_player,_data_rapid_speed);

  for (local i=0;i<_data.len();i++) {
    if ((_data[i] & 0x8000) && (_data[i] & 0x40000 ) && _data_rapid_speed[i] > 0) _data_rapid_speed[i] = util_get_rapid_speed(_player);
  }

  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_unit(_player,_data_rapid_speed);
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system();
}

//----------------------------------------------------------------------
// 汎用param操作用ユーティリティ

function get_layout(param, layoutKey="layout")
{
  local ret = null;
	
  switch (typeof param[layoutKey]) {
  case "array":
    ret = param[layoutKey];
    break;

  case "table":
    local bLang = false;
    foreach (key, val in param[layoutKey]) {
      if (key == s_default_language_tag) {
        bLang = true;
        break;
      }
    }
    if (bLang) 
      ret = param[layoutKey][ ::sys_get_language_tag() ];
    else 
      ret = param[layoutKey][ ::get_package_regionTag() ];
    break;
  }

  return ret;
}


function get_layout_value(param, index)
{
  return ::get_layout(param)[index];
}

function get_layout_index(param, itemKey)
{
  local ret = null;
	
  local layout = ::get_layout(param);
  foreach (i, val in layout) {
    if (val == itemKey) {
      ret = i;
      break;
    }
  }
	
  return ret;
}

function change_layout(param, itemKeyOld, itemKeyNew)
{
  local layout = ::get_layout(param);
  foreach (i, val in layout) {
    if (val == itemKeyOld) {
      layout[i] = itemKeyNew;
      break;
    }
  }
}

function remove_layout(param, itemKey)
{
  local layout = ::get_layout(param);
  foreach (i, val in layout) {
    if (val == itemKey) {
      layout.remove(i);
      break;
    }
  }
}

function insert_layout(param, itemKey, index)
{
  local layout = ::get_layout(param);
  layout.insert(index, itemKey);
}

function change_guide_key(param, guideKeyOld, guideKeyNew)
{
  local layout = ::get_layout(param);
  foreach (val in layout) {
    if (val) {
      local item = param[val];
      if (item && "guideKey" in item && item["guideKey"] == guideKeyOld) {
        item["guideKey"] = guideKeyNew;
      }
    }
  }
}

function swap_layout(param, itemKey1, itemKey2)
{
  local _index1 = null;
  local _index2 = null;
  local layout = ::get_layout(param);
  foreach (i, val in layout) {
    switch (val) {
    case itemKey1:	_index1 = i;	break;
    case itemKey2:	_index2 = i;	break;
    }
  }
  if (_index1 != null && _index2 != null) {
    layout[_index1] = itemKey2;
    layout[_index2] = itemKey1;
  }
}

//------------------------------
// 
//------------------------------
function is_disable_on_trial_version(param, itemKey)
{
  if ( ::util_is_trial_version()
       && MENU_ITEMKEY_DISABLE_ON_TRIAL_VERSION in param[itemKey]
       && param[itemKey][MENU_ITEMKEY_DISABLE_ON_TRIAL_VERSION] ) {
    return true;
  }
  else {
    return false;
  }
}

//------------------------------
// リプレイ関連
//------------------------------
// セグメントIDを取得する（-1の場合はテーブル全体）
function get_replay_segment(_id = -1) {
  local _seg_tbl = [
                     BackupSegmentTypes.EMU_REPLAY1, 
                     BackupSegmentTypes.EMU_REPLAY2,
                     BackupSegmentTypes.EMU_REPLAY3,
                     BackupSegmentTypes.EMU_REPLAY4,
                     BackupSegmentTypes.EMU_REPLAY5,
                   ];

  if (_id >= 0)
    return _seg_tbl[_id];

  return _seg_tbl;
}

//------------------------------
// UI共通モーションの読み込み 
//------------------------------
function load_ui_common_motion() {
  local title_prof = ::get_current_title_prof();

  if ("ui_common_motion" in title_prof) {
    local _rsc = Resource();
    local _path = conv_path(title_prof["ui_common_motion"]);
    _rsc.load(_path);
    while (_rsc.loading)
      wait(0);
    ::g_common_ui_rsc = _rsc.find(_path);
  }
}

//------------------------------
// ユーザー作成コンテンツ制限エラーダイアログ
//------------------------------
function ugc_error_dialog() {
  local ret = false;

  local _net = null;
  if (System.getSpec() == "nx")
    _net = ::g_CommonSession.net;
  else
    _net = NetworkModule(null);

  // ネットワークエラー検出
  if (!ranking_is_network_ok_with_sign_in()) {
    if (System.getSpec() == "ps4")
    if (!_net.isSignedinUser()) {
      // サインアウトしている場合
      ::motion_dialog_normal(6/*DIALOG_NORMAL_INFO_SIGNOUT*/);          /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
      ::g_network_status = NETWORK_STATUS_SIGNOUT;
      wait(0);
      return true;
    }
    if (!_net.isConnected()) {
      ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
      ::g_network_status = NETWORK_STATUS_NETERR;
      wait(0);
      return true;
    }

//何らかのエラー
    ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
    ::g_network_status = NETWORK_STATUS_NETERR;
    wait(0);
    return true;
  }

  if (System.getSpec() == "ps4")
  // ユーザー作成コンテンツ制限の場合はダイアログ表示
  if (_net.getUgcRestricted()) {
    //printf(">>>>>>> getUgcRestricted\n");
    ::GameContent.showUgcErrorDialog();
    while (true) {
      if (!::GameContent.isUgcErrorDialog())
        break;
      wait(0);
    }
    ret = true;
  }

  return ret;
}

//------------------------------
// リプレイ保存可能か？
//------------------------------
function is_replay_saveload() {
  if (System.getSpec() == "ps4") return true;

//return true;
  if (::g_systemdata.get_data_setting_etc__game_regionTag() != "AMATSUKI")
    return true;

  return false;
}

//------------------------------
// ポーズ可能なタイトル（リージョン）か？
//------------------------------
function is_pause_possible() {
  if (System.getSpec() == "ps4") return true;

//return true;
  if (::g_systemdata.get_data_setting_etc__game_regionTag() != "AMATSUKI")
    return true;

  return false;
}

//------------------------------
// アーケード筐体稼働プレイか？
//------------------------------
function is_cabinet_play() {
  if (System.getSpec() == "ps4") return false;

//return false;
  if (::g_systemdata.get_data_setting_etc__game_regionTag() == "AMATSUKI")
    return true;

  return false;
}

//------------------------------
// タイトル依存
//------------------------------
// タイトルがフィーバロンかどうかを返す
function util_is_feveron()
{
  if (::get_package_dev_id() == 1000) return true;

  return false;
}

// タイトルがガレッガかどうかを返す
function util_is_garegga()
{
  if (::get_package_dev_id() == 2000) return true;

  return false;
}

// タイトルが魔法かどうかを返す
function util_is_mahodss()
{
  if (::get_package_dev_id() == 3000) return true;

  return false;
}

// タイトルがケツイかどうかを返す
function util_is_ketsui()
{
  if (::get_package_dev_id() == 5000) return true;

  return false;
}

// タイトルがエスプレイドかどうかを返す
function util_is_esprade()
{
  if (::get_package_dev_id() == 102) return true;

  return false;
}

//------------------------------
// ステート
//------------------------------
// セグメントIDを取得する（-1の場合はテーブル全体）
function get_state_segment(_id = -1) {
  local _seg_tbl = [
                     BackupSegmentTypes.EMU_STATE_PACK, 
                     BackupSegmentTypes.EMU_STATE_PACK2, 
                     BackupSegmentTypes.EMU_STATE_PACK3, 
                     BackupSegmentTypes.EMU_STATE_PACK4, 
                   ];

  if (::util_is_ketsui())
    _seg_tbl = [
                     BackupSegmentTypes.EMU_STATE_PACK, 
                     BackupSegmentTypes.EMU_STATE_PACK2, 
                     BackupSegmentTypes.EMU_STATE_PACK3, 
                     BackupSegmentTypes.EMU_STATE_PACK4, 
                     BackupSegmentTypes.EMU_STATE_PACK5, 
                     BackupSegmentTypes.EMU_STATE_PACK6, 
                   ];

//おさらい用ステートパックの使用
  local _title_prof = ::get_current_title_prof();
  if ("use_osarai_struct_state_pack" in _title_prof && _title_prof.use_osarai_struct_state_pack) {
    _seg_tbl = [
                     BackupSegmentTypes.EMU_STATE_PACK, 
                     BackupSegmentTypes.EMU_STATE_PACK2, 
                     BackupSegmentTypes.EMU_STATE_PACK3, 
                     BackupSegmentTypes.EMU_STATE_PACK4, 
                     BackupSegmentTypes.EMU_STATE_PACK5, 
                   ];
  }

  if (_id >= 0) return _seg_tbl[_id];
  return _seg_tbl;
}


// ガジェットを使うか？
function util_get_gadget_use()
{
  local title_prof = ::get_current_title_prof();
  if ( "gadget_script" in title_prof) {
    return true;
  }
  return false;
}

// サウンドイコライザーのプリセット数
function util_get_kind_of_eq_preset()
{
  local title_prof = ::get_current_title_prof();
  if ( "sound_eq_preset" in title_prof) {
    local sound_eq_prof = title_prof.sound_eq_preset;
    return sound_eq_prof.len();
  }
  return 0;
}
// サウンドイコライザーのプリセット
function util_get_eq_preset(_index)
{
  local title_prof = ::get_current_title_prof();
  if ( "sound_eq_preset" in title_prof) {
    local sound_eq_prof = title_prof.sound_eq_preset;
    if (_index < sound_eq_prof.len()) {
      return sound_eq_prof[_index];
    }
  }
  return [0,0,0,0,0];
}

// リスタート処理、リスタートした場合trueを返す
function util_restart_game(_restart_point)
{
  local _point = _restart_point;
  if (_point == 0 && g_state_struct_restart_captured[_point] == false) _point = 1;

  if (g_state_struct_restart[_point] && g_state_struct_restart_captured[_point]) {
    ::g_emu_task.getStandaloneControl().flushExramBattleHistoryWithNowScore();  // バトルヒストリー [補足] リスタート時にそこまでのbattleHistoryとscoreをflushする

    local title_prof = ::get_current_title_prof();
    if ( "quick_restart_state_no_compress" in title_prof && title_prof.quick_restart_state_no_compress)
      ::g_emu_task.ApplyStateDataStructNoCompress(g_state_struct_restart[_point], false);
    else
      ::g_emu_task.ApplyStateDataStruct(g_state_struct_restart[_point], false);

    util_set_sound_attr();

    ::g_state_struct_restart_loaded = true;
    ::g_emu_task.getStandaloneControl().is1PlayerPlay();  // 一人で1Pプレイ側のプレイかチェック

//クイックロード後のリスタートではリプレイ再記録はしない
    if (!g_state_quick_loaded) {
// リプレイ記録の再開始
      if (::g_emu_task.replayMode != "play") {
        if (::g_emu_task.replayMode == "record") ::stop_replay();
        ::start_replay_record();
      }
    }

    if ( "gadget_use_clear_card" in title_prof && title_prof.gadget_use_clear_card) {
// クイックリスタートのために、カード類もここで初期化
      if (::g_title_gadget && "clearCard" in ::g_title_gadget) ::g_title_gadget.clearCard();
    }

    return true;
  }
  return false;
}

function util_set_sound_attr()
{
  ::g_emu_task.setAttribute("s-bgm_vol", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM"));
  ::g_emu_task.setAttribute("s-se_vol" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE"));
//高音から並んでる
  ::g_emu_task.setAttribute("s-sound_eq5", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_0() );
  ::g_emu_task.setAttribute("s-sound_eq4", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_1() );
  ::g_emu_task.setAttribute("s-sound_eq3", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_2() );
  ::g_emu_task.setAttribute("s-sound_eq2", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_3() );
  ::g_emu_task.setAttribute("s-sound_eq1", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_4() );
}

//------------------------------
// アカウントID(PS4)を使用するか？
//------------------------------
function isUseAccountID() {
  local _title_prof = ::get_current_title_prof();

  if (System.getSpec() == "ps4" && "use_acount_id" in _title_prof) {
    return _title_prof.use_acount_id;
  }

  return false;
}

//------------------------------
// 国番号取得
//------------------------------
s_countrycode_ps4 <- [
  "jp", "ae", "ar", "at", "au", "be", "bg", "bh", "bo", "br",
  "ca", "ch", "cl", "cn", "co", "cr", "cy", "cz", "de", "dk",
  "ec", "es", "fi", "fr", "gb", "gr", "gt", "hk", "hn", "hr",
  "hu", "id", "ie", "il", "in", "is", "it", "kr", "kw", "lb",
  "lu", "mt", "mx", "my", "ni", "nl", "no", "nz", "om", "pa",
  "pe", "pl", "pt", "py", "qa", "ro", "ru", "sa", "se", "sg",
  "si", "sk", "sv", "th", "tr", "tw", "ua", "us", "uy", "za",
];

function get_countrycode() {
  local _num = 0; // デフォルトは日本
  local spec = System.getSpec();

  if (spec == "ps4") {
    local _net = NetworkModule(null);
    local _code = _net.getCountryCode();
    foreach (_i, _id in s_countrycode_ps4) {
      if (_code == _id) {
        _num = _i;
        //printf(">>>>>>> found contry code %s(%d)\n", _id, _i);
        break;
      }
    }
  }

  return _num;
}

//NX、コントローラタイプによるモーション表示変化、携帯、１P、2Pの順に接続されているもので決定
//_num = 2 にすれば １Pまでをチェック対象にできる
function util_update_button_motion( _motion , _num = 3) {
  if (System.getSpec() == "nx") {
    local _controller_type = 0;

    for (local _pad_id = 0;_pad_id < _num;_pad_id++) {
      local input = ::g_inputHub.inputAt(_pad_id == 0 ? 9 : _pad_id);
      if (input.isConnected()) {
        if ( "getAssignment" in input ) {
//assignment_t::ASSIGNMENT_DUAL = 3 // styleのほうが適切か？
          if (_pad_id > 0 && 3 != input.getAssignment()) _controller_type = 1;
        }
        break;
      }
    }

    _motion.setVariable("controller_type", _controller_type);
  }
}
function util_nx_get_button_osusowake( _index = 0 ) {
  if (System.getSpec() != "nx") return false;

  if (_index == 0) {
    local _input = g_inputHub.inputAt(9);
    if (_input.isConnected()) {
      return false;
    }
  }

  local input = ::g_inputHub.inputAt(_index + 1);
  if (input.isConnected()) {
    if ( "getAssignment" in input ) {
      if (3 != input.getAssignment()) return true;
    }
  }
  return false;
}

function util_nx_get_assignment( _index = 0 ) {
  if (System.getSpec() != "nx") return -1;

  if (_index == 0) {
    local _input = g_inputHub.inputAt(9);
    if (_input.isConnected()) {
//携帯モードは両手持ち扱い
      return 3;
    }
  }

  local input = ::g_inputHub.inputAt(_index + 1);
  if (input.isConnected()) {
    if ( "getAssignment" in input ) {
      return input.getAssignment();
    }
  }
  return -1;
}

