class SystemDataSettingScreen extends SystemDataValue {
  m_prohibit_update = false;
};

// データ 初期化 （スクリーン設定）
function SystemDataSettingScreen::init(param = null)
{
  local data = this.get_current_data();

  ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_PATH) );

  // 画面サイズ
  data._00_size_auto = 
//3;
5;//dot by dot
//6;
//::setting_screen_get_default_size_auto(m_parent.ss_param); // index

//  data._01_size_x = 200;	// %
//  data._02_size_y = 200;	// %

  data._01_size_x = 100;	// %
  data._02_size_y = 100;	// %
  // MANUAL時 画面サイズ
  data._09_manual_size_x = ::setting_screen_get_default_size_x_manual(); // %
  data._10_manual_size_y = ::setting_screen_get_default_size_y_manual(); // %
  
  // 画面位置
  data._03_pos_x = 0;	// 中央
  data._04_pos_y = 0;	// 中央

  // アスペクト比
  data._05_ratio = 0;	// index

  // Z回転
  data._05_rot_mode = setting_screen_default_rot_mode();

  // 擬似スキャンライン
  data._06_scanline = 0;	// OFF

  // フィルター(smoothing)
  data._07_smoothing = ForcedBool(false);	// OFF

  // 壁紙
  data._08_wallpaper = 0;	// index
  // 隠し壁紙オープン
  data._11_wallpaper_secret_opened = ForcedBool(false);	// OFF

  // 3D
  data._3d_mode   = ::setting_screen_get_default_3d_mode();
  data._3d_depth  = ::setting_screen_get_default_3d_depth();
  data._3d_offset = ::setting_screen_get_default_3d_offset();
  // 隠し3Dモードオープン
  // data._3d_secret_opened = ForcedBool(false);	// OFF
  data._3d_secret_opened = ForcedBool(true);	// ON

  data._50_preset_no = 1;//よこくっきり

  // 壁紙
  data._60_scroll_wallpaper_disable = 0;	// index

  // 補正
  this.correct_struct_value(data);
}

//------------------------------
// データ 補正 （スクリーン設定）
//------------------------------
function SystemDataSettingScreen::correct_struct_value(_struct_value) 
{
  local data = _struct_value;
  local ss_param = copy_PSBValue(m_parent.ss_param); // XXX 補正時に書き換えないようコピーを使用

  local bounds = System.getScreenBounds();
  // 画面サイズ
  if (CheckIndex(data._00_size_auto) == false) {
    data._00_size_auto = ForcedIndex(data._00_size_auto);	// index
  }
  if (CheckIndex(data._01_size_x) == false) {
    data._01_size_x = ForcedIndex(data._01_size_x);	// 100~??(integer)
  }
  if (CheckIndex(data._02_size_y) == false) {
    data._02_size_y = ForcedIndex(data._02_size_y);	// 100~??(integer)
  }
  // MANUAL時 画面サイズ
  if (CheckIndex(data._09_manual_size_x) == false) {
    data._09_manual_size_x = ForcedIndex(data._09_manual_size_x);	// 100~??(integer)
  }
  if (CheckIndex(data._10_manual_size_y) == false) {
    data._10_manual_size_y = ForcedIndex(data._10_manual_size_y);	// 100~??(integer)
  }

  data._00_size_auto = ::setting_screen_correct_size_auto(ss_param, data._00_size_auto);
  local formSizeX = ss_param["SizeX"].subitem.form;
  local formSizeY = ss_param["SizeY"].subitem.form;
  data._01_size_x = ClipIndex(data._01_size_x, formSizeX[0], formSizeX[1]);	// 100以上
  data._02_size_y = ClipIndex(data._02_size_y, formSizeY[0], formSizeY[1]);	// 100以上
  // MANUAL時 画面サイズ
  data._09_manual_size_x = ClipIndex(data._09_manual_size_x, formSizeX[0], formSizeX[1]);	// 100以上
  data._10_manual_size_y = ClipIndex(data._10_manual_size_y, formSizeY[0], formSizeY[1]);	// 100以上

  // 画面位置
  if (CheckIndex(data._03_pos_x) == false) {
    data._03_pos_x = ForcedIndex(data._03_pos_x);	// ±??(integer)
  }
  if (CheckIndex(data._04_pos_y) == false) {
    data._04_pos_y = ForcedIndex(data._04_pos_y);	// ±??(integer)
  }
  data._03_pos_x = ClipIndex(data._03_pos_x, bounds.left.tointeger(), bounds.right.tointeger());
  data._04_pos_y = ClipIndex(data._04_pos_y, bounds.top.tointeger(), bounds.bottom.tointeger());

  // アスペクト比
  if (CheckIndex(data._05_ratio) == false) {
    data._05_ratio = ForcedIndex(data._05_ratio);	// index
  }
  data._05_ratio = ClipIndex(data._05_ratio, 0, ss_param["AspectRatio"].subitem.form.len()-1);

  // 擬似スキャンライン
  if (CheckIndex(data._06_scanline) == false) {
    data._06_scanline = ForcedIndex(data._06_scanline);
  }

  // フィルター(smoothing)
  if (CheckBool(data._07_smoothing) == false) {
    data._07_smoothing = ForcedBool(data._07_smoothing);	// bool
  }

  // 隠し壁紙オープン(壁紙の枚数に関係するので先に検証)
  if (CheckBool(data._11_wallpaper_secret_opened) == false) {
    data._11_wallpaper_secret_opened = ForcedBool(data._11_wallpaper_secret_opened);	// bool
  }
  // 壁紙
  if (CheckIndex(data._08_wallpaper) == false) {
    data._08_wallpaper = ForcedIndex(data._08_wallpaper);	// index
  }
  local num = m_parent.get_wallpaper_num(data._11_wallpaper_secret_opened);
  data._08_wallpaper = ClipIndex(data._08_wallpaper, 0, num-1);

  // 隠し3Dモードオープン
  if (CheckBool(data._3d_secret_opened) == false) {
    data._3d_secret_opened = ForcedBool(data._3d_secret_opened);	// bool
  }
  // 3D
  if (CheckIndex(data._3d_mode) == false) 
    data._3d_mode = ForcedIndex(data._3d_mode);
  if (CheckIndex(data._3d_depth) == false) 
    data._3d_depth = ForcedIndex(data._3d_depth);
  if (CheckIndex(data._3d_offset) == false) 
    data._3d_offset = ForcedIndex(data._3d_offset);

  local mode_3d = data._3d_mode;
  if ( !::util_is_use_3dmode() ) {
    // 3D未対応ゲーム
    data._3d_mode = M2Epi3DMode.NONE; // 強制ノーマル表示
  }
  else if ( !System.getStereo3DAvailable() ) { 
    // Systemの3Dが有効でない場合
    if ( ::util_is_need_system_3d(mode_3d) ) {
      data._3d_mode = M2Epi3DMode.NONE; // システムの3Dが必要なら、強制ノーマル表示
    }
  }

  // ----------------------------------------------------------------
  // "setting_screen.nut"のcalc関数を使用して正しい補正を行う
  // ----------------------------------------------------------------
  ::update_emu_screen_info(::g_emu_task);	// "setting_screen.nut"

  // オートサイズマニュアルの場合、あとからマニュアル補正を行う
  local is_current_manual = (data._00_size_auto == ::setting_screen_get_spec_size_auto_index__MANUAL(ss_param));
  this._correct_calc( !is_current_manual, data, ss_param );
  this._correct_calc(  is_current_manual, data, ss_param );


  // 画面位置
  if (CheckIndex(data._50_preset_no) == false) {
    data._50_preset_no = ForcedIndex(data._50_preset_no);	// ±??(integer)
  }


  // 壁紙
  if (CheckBool(data._60_scroll_wallpaper_disable) == false) {
    data._60_scroll_wallpaper_disable = ForcedBool(data._60_scroll_wallpaper_disable);	// bool
  }
}

// 
function SystemDataSettingScreen::_correct_calc(_forced_size_auto__MANUAL, _data, _ss_param) 
{
  if (_forced_size_auto__MANUAL) {
    _ss_param["AutoSize"].subitem.index  = ::setting_screen_get_spec_size_auto_index__MANUAL(_ss_param); // "setting_screen.nut"
    _ss_param["SizeX"].subitem.index     = _data._09_manual_size_x;
    _ss_param["SizeY"].subitem.index     = _data._10_manual_size_y;
  }
  else {
    _ss_param["AutoSize"].subitem.index  = _data._00_size_auto;
    _ss_param["SizeX"].subitem.index     = _data._01_size_x;
    _ss_param["SizeY"].subitem.index     = _data._02_size_y;
  }
  _ss_param["PosX"].subitem.index      = _data._03_pos_x;
  _ss_param["PosY"].subitem.index      = _data._04_pos_y;
  _ss_param["AspectRatio"].subitem.index = _data._05_ratio;
  _ss_param["RotateMode"].subitem.index  = _data._05_rot_mode;
//  _ss_param["Scanline"].subitem.index  = Bool2Index(_data._06_scanline);
  _ss_param["Scanline"].subitem.index  = _data._06_scanline;
  _ss_param["Smoothing"].subitem.index = Bool2Index(_data._07_smoothing);

  ::set_screen_parameter_auto_size(::g_emu_task, m_parent, _ss_param);

  if (_forced_size_auto__MANUAL) {
    _data._09_manual_size_x    = _ss_param["SizeX"].subitem.index;
    _data._10_manual_size_y    = _ss_param["SizeY"].subitem.index;
  }
  else {
    _data._00_size_auto = _ss_param["AutoSize"].subitem.index;
    _data._01_size_x    = _ss_param["SizeX"].subitem.index;
    _data._02_size_y    = _ss_param["SizeY"].subitem.index;
  }
  _data._03_pos_x     = _ss_param["PosX"].subitem.index;
  _data._04_pos_y     = _ss_param["PosY"].subitem.index;
//  _data._06_scanline  = Index2Bool(_ss_param["Scanline"].subitem.index);
  _data._06_scanline  = _ss_param["Scanline"].subitem.index;
  _data._07_smoothing = Index2Bool(_ss_param["Smoothing"].subitem.index);


  _ss_param["Preset"].subitem.index     = _data._50_preset_no;
}

// データ コピー （スクリーン設定）
function SystemDataSettingScreen::copy_struct_value(data_dst, data_src, filter) 
{
  // 画面自動サイズモード
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._00_size_auto = data_src._00_size_auto;
  }

  // 画面サイズ
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._01_size_x = data_src._01_size_x;
    data_dst._02_size_y = data_src._02_size_y;
    // MANUAL時 画面サイズ
    data_dst._09_manual_size_x = data_src._09_manual_size_x;
    data_dst._10_manual_size_y = data_src._10_manual_size_y;
  }

  // 画面位置
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._03_pos_x = data_src._03_pos_x;
    data_dst._04_pos_y = data_src._04_pos_y;
  }

  // アスペクト比
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._05_ratio = data_src._05_ratio;
  }

  // Z回転
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._05_rot_mode = data_src._05_rot_mode;
  }

  // 擬似スキャンライン
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._06_scanline = data_src._06_scanline;
  }

  // フィルター(smoothing)
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._07_smoothing = data_src._07_smoothing;
  }

  // 壁紙
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._08_wallpaper = data_src._08_wallpaper;
  }
  // 隠し壁紙オープン
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._11_wallpaper_secret_opened = data_src._11_wallpaper_secret_opened;
  }

  // 3D
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._3d_mode   = data_src._3d_mode;
    data_dst._3d_depth  = data_src._3d_depth;
    data_dst._3d_offset = data_src._3d_offset;
  }
  // 隠し3Dモードオープン
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._3d_secret_opened = data_src._3d_secret_opened;
  }

  data_dst._50_preset_no = data_src._50_preset_no;

  // 壁紙
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._60_scroll_wallpaper_disable = data_src._60_scroll_wallpaper_disable;
  }
}

// データ 変更チェック （スクリーン設定）
function SystemDataSettingScreen::is_change() 
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;
  
  // 画面サイズ
  if (data_dst._00_size_auto != data_src._00_size_auto) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  // 自動画面サイズは計算で変動するのでチェック対象に入れない

  // MANUAL時 画面サイズ
  if (data_dst._09_manual_size_x != data_src._09_manual_size_x) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._10_manual_size_y != data_src._10_manual_size_y) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // 画面位置
  if (data_dst._03_pos_x != data_src._03_pos_x) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._04_pos_y != data_src._04_pos_y)  {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  // アスペクト比
  if (data_dst._05_ratio != data_src._05_ratio) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  // Z回転
  if (data_dst._05_rot_mode != data_src._05_rot_mode) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // 擬似スキャンライン
  if (data_dst._06_scanline != data_src._06_scanline)  {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  // フィルター(smoothing)
  if (data_dst._07_smoothing != data_src._07_smoothing) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  // 壁紙
  if (data_dst._08_wallpaper != data_src._08_wallpaper) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // 隠し壁紙オープン
  if (data_dst._11_wallpaper_secret_opened != data_src._11_wallpaper_secret_opened) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // 3D
  if (data_dst._3d_mode != data_src._3d_mode) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._3d_depth != data_src._3d_depth) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._3d_offset != data_src._3d_offset) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  // 隠し3Dモードオープン
  if (data_dst._3d_secret_opened != data_src._3d_secret_opened) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }


  if (data_dst._50_preset_no != data_src._50_preset_no) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }


  // 壁紙
  if (data_dst._60_scroll_wallpaper_disable != data_src._60_scroll_wallpaper_disable) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  return flag;
}

// システムに反映 （スクリーン設定）
function SystemDataSettingScreen::update_system(bNotWallpaper = false) 
{
  if (m_prohibit_update)
    return;

  local data = this.get_current_data();
  local ss_param = m_parent.ss_param; // XXX

  // ----------------------------------------------------------------
  // "setting_screen.nut"のset関数を使用してemuへ正しい値を反映する
  // ----------------------------------------------------------------
  if (null != ::g_emu_task)  {
    // スクリーンパラメータに反映
    local is_manual_size = (data._00_size_auto == ::setting_screen_get_spec_size_auto_index__MANUAL(ss_param));
    ss_param["AutoSize"   ].subitem.index = data._00_size_auto;
    ss_param["AspectRatio"].subitem.index = data._05_ratio;
    ss_param["RotateMode" ].subitem.index = data._05_rot_mode;
    ss_param["SizeX"      ].subitem.index = is_manual_size ? data._09_manual_size_x : data._01_size_x;
    ss_param["SizeY"      ].subitem.index = is_manual_size ? data._10_manual_size_y : data._02_size_y;
    ::set_screen_parameter_auto_size(::g_emu_task, m_parent, ss_param);
    if ( ss_param["AutoSize"].subitem.index == ::setting_screen_get_spec_size_auto_index__MANUAL(ss_param) ) {
      data._09_manual_size_x = ss_param["SizeX"].subitem.index;
      data._10_manual_size_y = ss_param["SizeY"].subitem.index;
    }
    else {
      data._01_size_x = ss_param["SizeX"].subitem.index;
      data._02_size_y = ss_param["SizeY"].subitem.index;
    }

    ::set2emu_screen_parameter( m_parent, ::g_emu_task );
  }



  local _title_prof = ::get_current_title_prof();
  if ("use_wallpaper" in _title_prof && _title_prof.use_wallpaper)
  // 壁紙
  if (!bNotWallpaper) {
    ::setting_screen_generate_subitem_format__wallpaper(m_parent, ss_param);
    if (null != ::g_menu_bg) {
      ::g_menu_bg.change(true);
    }
  }


  switch(data._05_rot_mode) {
  case 1:
//    util_get_menu_bg_layerFolder().set_rotate_mode(RotateMode.ROT_L);
    util_get_menu_layerFolder().set_rotate_mode(RotateMode.ROT_L);
    util_get_session_dialog_layerFolder().set_rotate_mode(RotateMode.ROT_L);
    break;
  case 2:
//    util_get_menu_bg_layerFolder().set_rotate_mode(RotateMode.ROT_R);
    util_get_menu_layerFolder().set_rotate_mode(RotateMode.ROT_R);
    util_get_session_dialog_layerFolder().set_rotate_mode(RotateMode.ROT_R);
    break;
  case 0:
  default:
//    util_get_menu_bg_layerFolder().set_rotate_mode(RotateMode.NONE);
    util_get_menu_layerFolder().set_rotate_mode(RotateMode.NONE);
    util_get_session_dialog_layerFolder().set_rotate_mode(RotateMode.NONE);
    break;
  }


  // 壁紙の非表示
  ::g_wallpaper.set_disable(data._60_scroll_wallpaper_disable);
}


// データ Set/Get （スクリーン設定）
function SystemDataSettingScreen::set_size_auto(size_auto) 
{
  local data = this.get_current_data();
  // 画面サイズ(auto)
  data._00_size_auto = size_auto;
}
function SystemDataSettingScreen::get_size_auto() 
{
  local data = this.get_current_data();
  // 画面サイズ(auto)
  return data._00_size_auto;
}

function SystemDataSettingScreen::set_size_x(size_x) 
{
  local data = this.get_current_data();
  // 画面サイズ(x)
  data._01_size_x = size_x;
}
function SystemDataSettingScreen::get_size_x() 
{
  local data = this.get_current_data();
  // 画面サイズ(x)
  return data._01_size_x;
}

function SystemDataSettingScreen::set_size_y(size_y) 
{
  local data = this.get_current_data();
  // 画面サイズ(y)
  data._02_size_y = size_y;
}
function SystemDataSettingScreen::get_size_y() 
{
  local data = this.get_current_data();
  // 画面サイズ(y)
  return data._02_size_y;
}

function SystemDataSettingScreen::set_manual_size_x(manual_size_x) 
{
  local data = this.get_current_data();
  // MANUAL時 画面サイズ(x)
  data._09_manual_size_x = manual_size_x;
}
function SystemDataSettingScreen::get_manual_size_x() 
{
  local data = this.get_current_data();
  // MANUAL時 画面サイズ(x)
  return data._09_manual_size_x;
}

function SystemDataSettingScreen::set_manual_size_y(manual_size_y) 
{
  local data = this.get_current_data();
  // MANUAL時 画面サイズ(y)
  data._10_manual_size_y = manual_size_y;
}
function SystemDataSettingScreen::get_manual_size_y() 
{
  local data = this.get_current_data();
  // MANUAL時 画面サイズ(y)
  return data._10_manual_size_y;
}

function SystemDataSettingScreen::set_pos_x(pos_x) 
{
  local data = this.get_current_data();
  // 画面位置(x)
  data._03_pos_x = pos_x;
}
function SystemDataSettingScreen::get_pos_x() 
{
  local data = this.get_current_data();
  // 画面位置(x)
  return data._03_pos_x;
}

function SystemDataSettingScreen::set_pos_y(pos_y) 
{
  local data = this.get_current_data();
  // 画面位置(x)
  data._04_pos_y = pos_y;
}
function SystemDataSettingScreen::get_pos_y() 
{
  local data = this.get_current_data();
  // 画面位置(x)
  return data._04_pos_y;
}

function SystemDataSettingScreen::set_ratio(ratio) 
{
  local data = this.get_current_data();
  // アスペクト比
  data._05_ratio = ratio;
}
function SystemDataSettingScreen::get_ratio() 
{
  local data = this.get_current_data();
  // アスペクト比
  return data._05_ratio;
}

function SystemDataSettingScreen::set_rot_mode(_mode) 
{
  local data = this.get_current_data();
  data._05_rot_mode = _mode;
}
function SystemDataSettingScreen::get_rot_mode() 
{
  local data = this.get_current_data();
  return data._05_rot_mode;
}

function SystemDataSettingScreen::set_scanline(scanline) 
{
  local data = this.get_current_data();
  // 擬似スキャンライン
//  data._06_scanline = Index2Bool(scanline);
  data._06_scanline = scanline;
}
function SystemDataSettingScreen::get_scanline() 
{
  local data = this.get_current_data();
  // 擬似スキャンライン
//  return Bool2Index(data._06_scanline);
  return data._06_scanline;
}

function SystemDataSettingScreen::set_smoothing(smoothing) 
{
  local data = this.get_current_data();
  // フィルター(smoothing)
  data._07_smoothing = Index2Bool(smoothing);
}
function SystemDataSettingScreen::get_smoothing() 
{
  local data = this.get_current_data();
  // フィルター(smoothing)
  return Bool2Index(data._07_smoothing);
}

function SystemDataSettingScreen::set_wallpaper(wallpaper) 
{
  local data = this.get_current_data();
  // 壁紙
  data._08_wallpaper = wallpaper;
}
function SystemDataSettingScreen::get_wallpaper() 
{
  local data = this.get_current_data();
  // 壁紙
  return data._08_wallpaper;
}

function SystemDataSettingScreen::set_wallpaper_secret_opened(opened) 
{
  local data = this.get_current_data();

  // 隠し壁紙オープン
  data._11_wallpaper_secret_opened = opened;
}
function SystemDataSettingScreen::get_wallpaper_secret_opened() 
{
  local data = this.get_current_data();
  // 隠し壁紙オープン
  return data._11_wallpaper_secret_opened;
}

function SystemDataSettingScreen::set_3d_mode_secret_opened(opened) 
{
  local data = this.get_current_data();

  // 隠し3DMODEオープン
  data._3d_secret_opened = opened;
}
function SystemDataSettingScreen::get_3d_mode_secret_opened() 
{
  local data = this.get_current_data();
  // 隠し3DMODEオープン
  return data._3d_secret_opened;
}

function SystemDataSettingScreen::set_3d_mode(mode) 
{
  local data = this.get_current_data();
  data._3d_mode = mode;
}
function SystemDataSettingScreen::set_3d_mode_default(_enable_3d) 
{
  local mode = M2Epi3DMode.NONE;
  if (_enable_3d) {
    mode = System.getStereo3DAvailable() ? M2Epi3DMode.FRAMEPACKING : M2Epi3DMode.REDBLUE_COLOR;
  }

  this.set_3d_mode(mode);
}
function SystemDataSettingScreen::get_3d_mode()
{
  local data = this.get_current_data();
  return data._3d_mode;
}

function SystemDataSettingScreen::set_3d_depth(depth) 
{
  local data = this.get_current_data();
  data._3d_depth = depth;
}
function SystemDataSettingScreen::get_3d_depth()
{
  local data = this.get_current_data();
  return data._3d_depth;
}

function SystemDataSettingScreen::set_3d_offset(offset) 
{
  local data = this.get_current_data();
  data._3d_offset = offset;
}
function SystemDataSettingScreen::get_3d_offset()
{
  local data = this.get_current_data();
  return data._3d_offset;
}

function SystemDataSettingScreen::set_prohibit_update(_prohibit)
{
  m_prohibit_update = _prohibit;
}

function SystemDataSettingScreen::set_preset_no(preset) 
{
  local data = this.get_current_data();
  data._50_preset_no = preset;
}
function SystemDataSettingScreen::get_preset_no() 
{
  local data = this.get_current_data();
  return data._50_preset_no;
}

function SystemDataSettingScreen::set_wallpaper_disable(wallpaper_disable) 
{
  local data = this.get_current_data();
  // 壁紙
  data._60_scroll_wallpaper_disable = wallpaper_disable;
}
function SystemDataSettingScreen::get_wallpaper_disable() 
{
  local data = this.get_current_data();
  // 壁紙
  return data._60_scroll_wallpaper_disable;
}
