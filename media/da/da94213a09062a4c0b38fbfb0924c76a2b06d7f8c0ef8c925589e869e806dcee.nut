class SystemDataWindowInfo extends SystemDataValue {

  // window情報 bitフラグ定義
  static WindowInfoBitFlag = {
    COORD_IS_DIRTY = (1 << 0),
  };

  static COORD_FUNC_TABLE = {
    ["AutoSize"   ] = "size_auto",
    ["SizeXY"     ] = "size_xy",
    ["PosXY"      ] = "pos_xy",
    ["AspectRatio"] = "ratio",
    ["Scanline"   ] = "scanline",
    ["Smoothing"  ] = "smoothing",
    ["Wallpaper"  ] = "wallpaper",
    ["3DMode"     ] = "3d_mode",
    ["3DDepth"    ] = "3d_depth",
    ["3DOffset"   ] = "3d_offset"
  };

};


// データ 初期化 （window情報）
function SystemDataWindowInfo::init(param = null)
{
  local data = this.get_current_data();

  // subitem_window (size_auto)
  data._00_size_auto._02_bit_flag = 0;	// value

  // subitem_window (size_xy)
  data._01_size_xy._02_bit_flag = 0;	// value

  // subitem_window (pos_xy)
  data._03_pos_xy._02_bit_flag = 0;	// value

  // subitem_window (ratio)
  data._05_ratio._02_bit_flag = 0;	// value

  // subitem_window (scanline)
  data._06_scanline._02_bit_flag = 0;	// value

  // subitem_window (smoothing)
  data._07_smoothing._02_bit_flag = 0;	// value

  // subitem_window (wallpaper)
  data._08_wallpaper._02_bit_flag = 0;	// value

  // subitem_window (3d)
  data._3d_mode._02_bit_flag = 0;
  data._3d_depth._02_bit_flag = 0;
  data._3d_offset._02_bit_flag = 0;
}

// データ 補正 （window情報）
function SystemDataWindowInfo::correct_struct_value(_struct_value) 
{
  // いまんとこ表示座標のみdirty_bitで管理していて、
  // 表示座標自体は該当windowが表示される際に補正されるので
  // ここでは補正処理は行わない。
}

// データ コピー （window情報）
function SystemDataWindowInfo::copy_struct_value(data_dst, data_src, filter)
{
  // subitem_window (size_auto)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._00_size_auto._00_x = data_src._00_size_auto._00_x;
    data_dst._00_size_auto._01_y = data_src._00_size_auto._01_y;
    data_dst._00_size_auto._02_bit_flag = data_src._00_size_auto._02_bit_flag;
  }

  // subitem_window (size_xy)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._01_size_xy._00_x = data_src._01_size_xy._00_x;
    data_dst._01_size_xy._01_y = data_src._01_size_xy._01_y;
    data_dst._01_size_xy._02_bit_flag = data_src._01_size_xy._02_bit_flag;
  }

  // subitem_window (pos_xy)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._03_pos_xy._00_x = data_src._03_pos_xy._00_x;
    data_dst._03_pos_xy._01_y = data_src._03_pos_xy._01_y;
    data_dst._03_pos_xy._02_bit_flag = data_src._03_pos_xy._02_bit_flag;
  }

  // subitem_window (ratio)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._05_ratio._00_x = data_src._05_ratio._00_x;
    data_dst._05_ratio._01_y = data_src._05_ratio._01_y;
    data_dst._05_ratio._02_bit_flag = data_src._05_ratio._02_bit_flag;
  }

  // subitem_window (scanline)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._06_scanline._00_x = data_src._06_scanline._00_x;
    data_dst._06_scanline._01_y = data_src._06_scanline._01_y;
    data_dst._06_scanline._02_bit_flag = data_src._06_scanline._02_bit_flag;
  }

  // subitem_window (smoothing)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._07_smoothing._00_x = data_src._07_smoothing._00_x;
    data_dst._07_smoothing._01_y = data_src._07_smoothing._01_y;
    data_dst._07_smoothing._02_bit_flag = data_src._07_smoothing._02_bit_flag;
  }

  // subitem_window (wallpaper)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._08_wallpaper._00_x = data_src._08_wallpaper._00_x;
    data_dst._08_wallpaper._01_y = data_src._08_wallpaper._01_y;
    data_dst._08_wallpaper._02_bit_flag = data_src._08_wallpaper._02_bit_flag;
  }

  // subitem_window (3d)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._3d_mode._00_x = data_src._3d_mode._00_x;
    data_dst._3d_mode._01_y = data_src._3d_mode._01_y;
    data_dst._3d_mode._02_bit_flag = data_src._3d_mode._02_bit_flag;
    data_dst._3d_depth._00_x = data_src._3d_depth._00_x;
    data_dst._3d_depth._01_y = data_src._3d_depth._01_y;
    data_dst._3d_depth._02_bit_flag = data_src._3d_depth._02_bit_flag;
    data_dst._3d_offset._00_x = data_src._3d_offset._00_x;
    data_dst._3d_offset._01_y = data_src._3d_offset._01_y;
    data_dst._3d_offset._02_bit_flag = data_src._3d_offset._02_bit_flag;
  }
}

// データ 変更チェック （window情報）
function SystemDataWindowInfo::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // subitem_window (size_auto)
  if (data_dst._00_size_auto._02_bit_flag != data_src._00_size_auto._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._00_size_auto._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._00_size_auto._00_x != data_src._00_size_auto._00_x)
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._00_size_auto._01_y != data_src._00_size_auto._01_y)
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (size_xy)
  if (data_dst._01_size_xy._02_bit_flag != data_src._01_size_xy._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._01_size_xy._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._01_size_xy._00_x != data_src._01_size_xy._00_x)
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._01_size_xy._01_y != data_src._01_size_xy._01_y)
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (pos_xy)
  if (data_dst._03_pos_xy._02_bit_flag != data_src._03_pos_xy._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._03_pos_xy._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._03_pos_xy._00_x != data_src._03_pos_xy._00_x)
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._03_pos_xy._01_y != data_src._03_pos_xy._01_y)
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (ratio)
  if (data_dst._05_ratio._02_bit_flag != data_src._05_ratio._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._05_ratio._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._05_ratio._00_x != data_src._05_ratio._00_x)
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._05_ratio._01_y != data_src._05_ratio._01_y)
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (scanline)
  if (data_dst._06_scanline._02_bit_flag != data_src._06_scanline._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._06_scanline._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._06_scanline._00_x != data_src._06_scanline._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._06_scanline._01_y != data_src._06_scanline._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (smoothing)
  if (data_dst._07_smoothing._02_bit_flag != data_src._07_smoothing._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._07_smoothing._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._07_smoothing._00_x != data_src._07_smoothing._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._07_smoothing._01_y != data_src._07_smoothing._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  // subitem_window (wallpaper)
  if (data_dst._08_wallpaper._02_bit_flag != data_src._08_wallpaper._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._08_wallpaper._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._08_wallpaper._00_x != data_src._08_wallpaper._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._08_wallpaper._01_y != data_src._08_wallpaper._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }
  
  // subitem_window (3d)
  if (data_dst._3d_mode._02_bit_flag != data_src._3d_mode._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._3d_mode._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._3d_mode._00_x != data_src._3d_mode._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._3d_mode._01_y != data_src._3d_mode._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._3d_depth._02_bit_flag != data_src._3d_depth._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._3d_depth._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._3d_depth._00_x != data_src._3d_depth._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._3d_depth._01_y != data_src._3d_depth._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._3d_offset._02_bit_flag != data_src._3d_offset._02_bit_flag) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_src._3d_offset._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    if (data_dst._3d_offset._00_x != data_src._3d_offset._00_x) 
      flag = flag | this.ope_bit_flag_common_of_both();
    if (data_dst._3d_offset._01_y != data_src._3d_offset._01_y) 
      flag = flag | this.ope_bit_flag_common_of_both();
  }

  return flag;
}

// システムに反映 （window情報）
function SystemDataWindowInfo::update_system(param = null) 
{
  // （やること無し）
}


// データ Set/Get （window情報）
function SystemDataWindowInfo::set_size_auto(coord) 
{
  local data = this.get_current_data();
  // subitem_window (size_auto)
  data._00_size_auto._00_x = coord.x.tointeger();
  data._00_size_auto._01_y = coord.y.tointeger();
  data._00_size_auto._02_bit_flag = data._00_size_auto._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_size_auto() 
{
  local data = this.get_current_data();
  // subitem_window (size_auto)
  local coord = null;
  if (data._00_size_auto._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._00_size_auto._00_x;
    coord.y = data._00_size_auto._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_size_xy(coord) 
{
  local data = this.get_current_data();
  // subitem_window (size_xy)
  data._01_size_xy._00_x = coord.x.tointeger();
  data._01_size_xy._01_y = coord.y.tointeger();
  data._01_size_xy._02_bit_flag = data._01_size_xy._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_size_xy() 
{
  local data = this.get_current_data();
  // subitem_window (size_xy)
  local coord = null;
  if (data._01_size_xy._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._01_size_xy._00_x;
    coord.y = data._01_size_xy._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_pos_xy(coord) 
{
  local data = this.get_current_data();
  // subitem_window (pos_xy)
  data._03_pos_xy._00_x = coord.x.tointeger();
  data._03_pos_xy._01_y = coord.y.tointeger();
  data._03_pos_xy._02_bit_flag = data._03_pos_xy._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_pos_xy() 
{
  local data = this.get_current_data();
  // subitem_window (pos_xy)
  local coord = null;
  if (data._03_pos_xy._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._03_pos_xy._00_x;
    coord.y = data._03_pos_xy._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_ratio(coord) 
{
  local data = this.get_current_data();
  // subitem_window (ratio)
  data._05_ratio._00_x = coord.x.tointeger();
  data._05_ratio._01_y = coord.y.tointeger();
  data._05_ratio._02_bit_flag = data._05_ratio._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_ratio() 
{
  local data = this.get_current_data();
  // subitem_window (ratio)
  local coord = null;
  if (data._05_ratio._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._05_ratio._00_x;
    coord.y = data._05_ratio._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_scanline(coord) 
{
  local data = this.get_current_data();
  // subitem_window (scanline)
  data._06_scanline._00_x = coord.x.tointeger();
  data._06_scanline._01_y = coord.y.tointeger();
  data._06_scanline._02_bit_flag = data._06_scanline._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_scanline() 
{
  local data = this.get_current_data();
  // subitem_window (scanline)
  local coord = null;
  if (data._06_scanline._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._06_scanline._00_x;
    coord.y = data._06_scanline._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_smoothing(coord) 
{
  local data = this.get_current_data();
  // subitem_window (smoothing)
  data._07_smoothing._00_x = coord.x.tointeger();
  data._07_smoothing._01_y = coord.y.tointeger();
  data._07_smoothing._02_bit_flag = data._07_smoothing._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_smoothing() 
{
  local data = this.get_current_data();
  // subitem_window (smoothing)
  local coord = null;
  if (data._07_smoothing._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._07_smoothing._00_x;
    coord.y = data._07_smoothing._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_wallpaper(coord) 
{
  local data = this.get_current_data();
  // subitem_window (wallpaper)
  data._08_wallpaper._00_x = coord.x.tointeger();
  data._08_wallpaper._01_y = coord.y.tointeger();
  data._08_wallpaper._02_bit_flag = data._08_wallpaper._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_wallpaper() 
{
  local data = this.get_current_data();
  // subitem_window (wallpaper)
  local coord = null;
  if (data._08_wallpaper._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._08_wallpaper._00_x;
    coord.y = data._08_wallpaper._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_3d_mode(coord) 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  data._3d_mode._00_x = coord.x.tointeger();
  data._3d_mode._01_y = coord.y.tointeger();
  data._3d_mode._02_bit_flag = data._3d_mode._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_3d_mode() 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  local coord = null;
  if (data._3d_mode._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._3d_mode._00_x;
    coord.y = data._3d_mode._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_3d_depth(coord) 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  data._3d_depth._00_x = coord.x.tointeger();
  data._3d_depth._01_y = coord.y.tointeger();
  data._3d_depth._02_bit_flag = data._3d_depth._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_3d_depth() 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  local coord = null;
  if (data._3d_depth._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._3d_depth._00_x;
    coord.y = data._3d_depth._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_3d_offset(coord) 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  data._3d_offset._00_x = coord.x.tointeger();
  data._3d_offset._01_y = coord.y.tointeger();
  data._3d_offset._02_bit_flag = data._3d_offset._02_bit_flag | WindowInfoBitFlag.COORD_IS_DIRTY;
}
function SystemDataWindowInfo::get_3d_offset() 
{
  local data = this.get_current_data();
  // subitem_window (3d mode)
  local coord = null;
  if (data._3d_offset._02_bit_flag & WindowInfoBitFlag.COORD_IS_DIRTY) {
    coord = Coord();
    coord.x = data._3d_offset._00_x;
    coord.y = data._3d_offset._01_y;
  }
  return coord;
}

function SystemDataWindowInfo::set_coord_by_key(_key, _coord) 
{
  if (_key in COORD_FUNC_TABLE) 
    this[ "set_" + COORD_FUNC_TABLE[_key] ](_coord);
  else {
    printf("no found key %s\n", _key);
  }
}
function SystemDataWindowInfo::get_coord_by_key(_key) 
{
  if (_key in COORD_FUNC_TABLE) 
    return this[ "get_" + COORD_FUNC_TABLE[_key] ]();
  else {
    printf("no found key %s\n", _key);
    return null;
  }
}
