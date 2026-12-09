//----------------------------------------------------------------------
// システムスクリーン設定
//----------------------------------------------------------------------
const SIZE_BASE             = 100.0;
const SIZE_BASED_MANUAL_MAX = 200.0;  // マニュアルの倍率は、正数倍で画面内に収まる最大のサイズx2を上限とする

//const EMU_WIDTH_FOR_MANUAL  = 320;    // マニュアルの最大倍率計算に使うエミュ画面横幅、扱うタイトル中最大値とすべき
//const EMU_HEIGHT_FOR_MANUAL = 240;    // マニュアルの最大倍率計算に使うエミュ画面縦幅、扱うタイトル中最大値とすべき


const EMU_WIDTH_FOR_MANUAL  = 240;    // マニュアルの最大倍率計算に使うエミュ画面横幅、扱うタイトル中最大値とすべき
//なんのためにこういう変更になっていたかわからないが、600％に抑えられていたため元に戻します
//setting_screen_get_default_size_x_manualのためにやっていたらしい
/////const EMU_WIDTH_FOR_MANUAL  = 640;    // マニュアルの最大倍率計算に使うエミュ画面横幅、扱うタイトル中最大値とすべき

const EMU_HEIGHT_FOR_MANUAL = 320;    // マニュアルの最大倍率計算に使うエミュ画面縦幅、扱うタイトル中最大値とすべき
//エミュ起動後はこの値を使わずにエミュから取得して使っているらしい

const SAFE_AREA_RATE        =   0.85;

enum SizeAutoIndex { // setting_screen.json["AutoSize"]["subitem"]["form"]のvalueと合わせる
  ORIGINAL,
  NORMAL,
  FINE,
 FIT,
  FULL,
 DOTBYDOT,
 MANUAL,
};

enum AspectIndex {
  AUTO,
  ASPECT_4_3,
  ASPECT_16_9,
  ASPECT_16_10,
};

s_emu_screen_w    <- null;
s_emu_screen_h    <- null;
s_emu_rot_z_type  <- null;
s_emu_par         <- null;
s_emu_par_dynamic <- null;

//----------------------------------------------------------------------

function update_emu_screen_info(_emu_task)
{
  if (_emu_task) {
    s_emu_screen_w    = _emu_task.getWidth().tointeger();
    s_emu_screen_h    = _emu_task.getHeight().tointeger();
    s_emu_rot_z_type  = _emu_task.getRotZBaseType();
    s_emu_par         = _emu_task.getPixelAspectRatio();
    s_emu_par_dynamic = _emu_task.isPixelAspectRatioDynamic();
    if ( _is_screen_xy_swaped(_emu_task) ) {
      local tmp = s_emu_screen_w;
      s_emu_screen_w = s_emu_screen_h;
      s_emu_screen_h = tmp;
      s_emu_par      = 1.0/s_emu_par;
    }
  }
  else {
    if (::util_is_ketsui()) {//ケツイ専用
      s_emu_screen_w    = 224;
      s_emu_screen_h    = 448;
      s_emu_par         = 1.5;
    } else {
      s_emu_screen_w    = EMU_WIDTH_FOR_MANUAL;
      s_emu_screen_h    = EMU_HEIGHT_FOR_MANUAL;
      s_emu_par         = 1.0;
    }
    s_emu_rot_z_type  = M2EpiRotZType.NONE;
    s_emu_par_dynamic = false;
  }
  // printf("\n\ts_emu_screen : (%s,%s) par=(%s)\n\n", s_emu_screen_w, s_emu_screen_h, s_emu_par);
}

function _is_screen_xy_swaped(_emu_task)
{
  return ( abs(_emu_task.getRotZdegree()) == 90 );
}

// scanlineエフェクトをONにしても良いか？
function _is_permit_scanline(_emu_task, _size_x, _size_y)
{
  local ret = true;

  if ( _is_screen_xy_swaped(_emu_task) ) {
    // 拡大率(横)が2倍より小さければscanlineエフェクトをOFFにする
    if (abs(_size_x) < 200) {
      ret = false;
    }
  }
  else {
    // 拡大率(縦)が2倍より小さければscanlineエフェクトをOFFにする
    if (abs(_size_y) < 2*SIZE_BASE) {
      ret = false;
    }

    // インタレース出力、かつ、scanlineエフェクトで隠れないラインが
    // 2dotを下回るとき、画面がチラついてしまう。
    // これを回避するため、上記条件ではscanlineエフェクトをOFFにする。
    if (System.getInterlace()) {
      if (abs(_size_y) < 3*SIZE_BASE) {
        ret = false;
      }
    }
    // ハードウェアスケーラが入っていれば綺麗に表示されないのでOFF
    if (System.getUseHardwareScaler()) {
      ret = false;
    }

  }
  return ret;
}

// ドットバイドットで最適な倍率を計算する
function _get_screen_times_original(_screenWidth, _screenHeight)
{
  local ret_times = {};
  local times_y = 0;
  for (local times = 0; (_screenWidth >= s_emu_screen_w*times) && (_screenHeight >= s_emu_screen_h*times); times++) {
    times_y = times;
  }

  // 本来のPARに一番近い整数倍の組を探す
  local ratio = 0.0;
  local times_x = times_y;
  local dir = (s_emu_par > 1.0) ? 1 : -1;
  for (local times = times_x; (_screenWidth >= s_emu_screen_w*times) && (times >= 1) ; times += dir) {
    local par_tmp   = times/times_y.tofloat();
    local ratio_tmp = par_tmp / s_emu_par;
    ratio_tmp = (ratio_tmp < 1.0) ? 1 / ratio_tmp : ratio_tmp;
    if (ratio == 0.0 || ratio_tmp < ratio) {
      ratio = ratio_tmp;
      times_x = times;
    }
  }

  ret_times.x <- times_x;
  ret_times.y <- times_y;

  return ret_times;
}

// 縦横どちらかだけ整数倍の最適な倍率を計算する
function _get_screen_times_only_one(_systemdata, _screenWidth, _screenHeight, _dispPar)
{
  local ret_zoom = {};
  local ret_times = 0;
  local is_y_times = true; // 元ゲームが縦画面か横画面に関係なく標準ではエミュ画面縦方向を正数倍に

  if (::util_is_ketsui()) {
    is_y_times = false;//ケツイ専用
//print("_screenWidth = ");print(_screenWidth);print(" _screenHeight = ");print(_screenHeight);
//print(" _dispPar = ");print(_dispPar);print("\n\n");
    if (_screenWidth > 3700 && _screenHeight > 1960 && _dispPar > 1.4) _screenHeight = 1960;
  } else {
    if (::util_is_screen_fine_reverse())
      is_y_times = !is_y_times;
    if ( RotateMode.NONE != _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode() )
      is_y_times = !is_y_times;
  }

  if (is_y_times) {
    // Y方向整数倍
    for (local times = 0; (_screenWidth*1.02 >= s_emu_screen_w*times*_dispPar) && (_screenHeight >= s_emu_screen_h*times); times++) { // XXX 横2%程度のはみ出しを許容
      ret_times = times;
    }
    ret_zoom.x <- _halfup_float2integer(SIZE_BASE*ret_times*_dispPar); 
    ret_zoom.y <- SIZE_BASE*ret_times;
  }
  else {
    // X方向整数倍
    for (local times = 0; (_screenWidth >= s_emu_screen_w*times) && (_screenHeight*1.02 >= s_emu_screen_h*times/_dispPar); times++) { // XXX 縦2%程度のはみ出しを許容
      ret_times = times;
    }
    ret_zoom.x <- SIZE_BASE*ret_times;
    ret_zoom.y <- _halfup_float2integer(SIZE_BASE*ret_times/_dispPar);
  }

  return ret_zoom;
}

function set_screen_parameter_auto_size(_emu_task, _systemdata, param)
{
  ::update_emu_screen_info(_emu_task);
  local value_autosize = ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] );
  ::_setting_screen_set_parameter_auto_size(_systemdata, param, value_autosize);
}

function _setting_screen_set_parameter_auto_size(_systemdata, param, value_autosize)
{
  local bounds = null;

  if (System.getSpec() == "ps4") 
    bounds = SystemEtc.getSafeScreenBounds();
  else
    bounds = System.getScreenBounds();

  local screenWidth  = bounds.right  - bounds.left;
  local screenHeight = bounds.bottom - bounds.top;
  local dispAspect   = _get_disp_aspect_ratio(param["AspectRatio"].subitem.index, screenWidth, screenHeight);
  local dispPar      = s_emu_par * dispAspect;

  switch ( value_autosize ) {
///*
  case SizeAutoIndex.ORIGINAL:
    param["SizeX"].subitem.index = SIZE_BASE.tointeger();
    param["SizeY"].subitem.index = SIZE_BASE.tointeger();
    break;

  case SizeAutoIndex.NORMAL:
    screenWidth  *= SAFE_AREA_RATE;
    screenHeight *= SAFE_AREA_RATE;
    // fall through
//*/
  case SizeAutoIndex.FIT:
//ここがFITの計算でいいらしい
/*
    param["SizeX"].subitem.index = _halfup_float2integer(SIZE_BASE*screenWidth/s_emu_screen_w.tofloat());
    param["SizeY"].subitem.index = _halfup_float2integer(param["SizeX"].subitem.index/dispPar);
    if (param["SizeY"].subitem.index*s_emu_screen_h > SIZE_BASE*screenHeight) {
      param["SizeY"].subitem.index = _halfup_float2integer(SIZE_BASE*screenHeight/s_emu_screen_h.tofloat());
      param["SizeX"].subitem.index = _halfup_float2integer(param["SizeY"].subitem.index*dispPar); 
    }
*/
//四捨五入ではなく、切り捨てにします
    param["SizeX"].subitem.index = (SIZE_BASE*screenWidth/s_emu_screen_w.tofloat()).tointeger();
    param["SizeY"].subitem.index = (param["SizeX"].subitem.index/dispPar).tointeger();
    if (param["SizeY"].subitem.index*s_emu_screen_h > SIZE_BASE*screenHeight) {
      param["SizeY"].subitem.index = (SIZE_BASE*screenHeight/s_emu_screen_h.tofloat()).tointeger();
      param["SizeX"].subitem.index = (param["SizeY"].subitem.index*dispPar).tointeger(); 
    }
    break;
  case SizeAutoIndex.FULL:
    param["SizeX"].subitem.index = _halfup_float2integer(SIZE_BASE*screenWidth/s_emu_screen_w.tofloat() );
    param["SizeY"].subitem.index = _halfup_float2integer(SIZE_BASE*screenHeight/s_emu_screen_h.tofloat());
    break;
  case SizeAutoIndex.DOTBYDOT:
    if (::util_is_ketsui()) {//ケツイ専用
      local zoom = _get_screen_times_only_one(_systemdata, screenWidth, screenHeight, dispPar);
      param["SizeX"].subitem.index = zoom.x;
      param["SizeY"].subitem.index = zoom.y;
    } else {
      local times = _get_screen_times_original(screenWidth, screenHeight);
      param["SizeX"].subitem.index = times.x*SIZE_BASE;
      param["SizeY"].subitem.index = times.y*SIZE_BASE;
    }
    break;
  case SizeAutoIndex.FINE:
    local zoom = _get_screen_times_only_one(_systemdata, screenWidth, screenHeight, dispPar);
    param["SizeX"].subitem.index = zoom.x;
    param["SizeY"].subitem.index = zoom.y;
    break;
  case SizeAutoIndex.MANUAL:
    break;
  }
}

// 画面設定をエミュレータに設定する
function set2emu_screen_parameter(_systemdata, _emu_task)
{
  if (null == _emu_task || null == _systemdata)
    return;

  local setting_screen = _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN);
  local mode_3d = setting_screen.get_3d_mode() ;
  ::util_set_system_3d_mode(mode_3d);
  _emu_task.set3DMode( mode_3d );
  _emu_task.set_emu_DbD_mode( (setting_screen.get_size_auto() == SizeAutoIndex.DOTBYDOT) );

  local size_x, size_y;
  if (setting_screen.get_size_auto() == SizeAutoIndex.MANUAL) {
    size_x = setting_screen.get_manual_size_x();
    size_y = setting_screen.get_manual_size_y();
  }
  else {
    size_x = setting_screen.get_size_x();
    size_y = setting_screen.get_size_y();
  }

  if ( _is_screen_xy_swaped(_emu_task) ) {
    _emu_task.scaleY = size_x / SIZE_BASE;
    _emu_task.scaleX = size_y / SIZE_BASE;
  }
  else {
    _emu_task.scaleX = size_x / SIZE_BASE;
    _emu_task.scaleY = size_y / SIZE_BASE;
  }

  _emu_task.posX = setting_screen.get_pos_x();
  _emu_task.posY = setting_screen.get_pos_y();

  _emu_task.scanline  = ( _is_permit_scanline( _emu_task, size_x, size_y ) ) ? (setting_screen.get_scanline() != 0) : false;
//スキャンライン濃度
  if (_emu_task.scanline) _emu_task.scanlineOpacity = (setting_screen.get_scanline()).tofloat() / 4;

    // 特別試遊台の場合のDIP設定
  if (is_cabinet_play()) {
/// XXX isshiki 下のコードはWin版のみ有効
/*
    if (!::g_input.key(KEY.DIP5)) {
      printf(">>>>>>> attr : scan line off\n");
      _emu_task.scanlineOpacity = 0;
    }
*/
  }

  _emu_task.smoothing = (setting_screen.get_smoothing() != 0);

  _set2emu_screen_parameter_rotate(_systemdata, _emu_task);
  _set2emu_screen_parameter_3d_parameter(_systemdata, _emu_task, mode_3d);
}

function _set2emu_screen_parameter_rotate(_systemdata, _emu_task)
{
  local rotate_mode = _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
  local rot_z_deg = 0;
  switch (s_emu_rot_z_type) {
  case M2EpiRotZType.R270:
    switch (rotate_mode) {
    case RotateMode.NONE:  rot_z_deg = 90;  break;
    case RotateMode.ROT_L: rot_z_deg = 0;   break;
    case RotateMode.ROT_R: rot_z_deg = 180; break;
    }
    break;

  case M2EpiRotZType.R90:
    switch (rotate_mode) {
    case RotateMode.NONE:  rot_z_deg = -90; break;
    case RotateMode.ROT_L: rot_z_deg = 180; break;
    case RotateMode.ROT_R: rot_z_deg = 0;   break;
    }
    break;

  case M2EpiRotZType.NONE:
    switch (rotate_mode) {
    case RotateMode.NONE:  rot_z_deg = 0;   break;
    case RotateMode.ROT_L: rot_z_deg = -90; break;
    case RotateMode.ROT_R: rot_z_deg = 90;  break;
    }
    break;

  case M2EpiRotZType.R180:
    switch (rotate_mode) {
    case RotateMode.NONE:  rot_z_deg = 180; break;
    case RotateMode.ROT_L: rot_z_deg = 90;  break;
    case RotateMode.ROT_R: rot_z_deg = -90; break;
    }
    break;
  }

  _emu_task.rotZdegree = rot_z_deg;
}

function _set2emu_screen_parameter_3d_parameter(_systemdata, _emu_task, _mode_3d)
{
  local depth  = 0;
  local offset = 0;
  local inch = System.getStereo3DDisplaySize();
  local ratio = 8;
  local bounds = System.getScreenBounds();
  local screenWidth  = bounds.right  - bounds.left;

  if (_mode_3d != M2Epi3DMode.NONE) {
    depth  = _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_depth();
    offset = _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_offset();
  }
  //  _emu_task.setStereoDisplay( depth, offset * 4);        //offset は 奥：0 標準：4 手前：8とする

  //エミュ画面のサイズが決まってからの立体視設定
  //実際に表示されているエミュ画面のサイズを考慮して立体視の深度を決める
  local scr_ratio = _emu_task.scaleX*s_emu_screen_w/screenWidth;        //画面に占めるエミュ画面の割合
  inch = inch * scr_ratio;
  if(inch < 0){
    ratio = 8;
  }else{
    local minsize = 24;            //24inch～を対象とする
    local maxsize = 200;
    //    local limitsize = 350;
    local limitsize = 469;
    if(inch >= limitsize){
      ratio = 0.0;            //469inch以上で視差を0にする(1ドットが3.25cm以上？)
    }else{
      if(inch < minsize){
        inch = minsize;
      }else if(inch > maxsize){
        inch = maxsize;
      }
      ratio = (8*minsize/inch)+0.5;
    }
  }
  //print(format("+++++ MONITOR SIZE : %d  screen:%d , %f*%f  (%f%%) emu_scr inch %f\n", System.getStereo3DDisplaySize(),screenWidth,s_emu_screen_w.tofloat(),_emu_task.scaleX,_emu_task.scaleX*s_emu_screen_w/screenWidth *100.0,inch));
  local new_depth = depth * ratio / 8;
  if((depth > 0)&&(new_depth < 1)&&(ratio > 0.0))    new_depth = 1;
  _emu_task.setStereoDisplay(new_depth , offset * 4);        //offset は 奥：0 標準：4 手前：8とする
  _emu_task.updateEmuScreen();
}

// ----

function setting_screen_init_subitem(param)
{
  ::_setting_screen_init_subitem_auto_size(param);
  ::setting_screen_generate_subitem_format__size_xy(param, true);
  ::setting_screen_generate_subitem_format__size_xy(param, false);
  ::setting_screen_generate_subitem_format__pos_xy(param, true);
  ::setting_screen_generate_subitem_format__pos_xy(param, false);
}

function _setting_screen_init_subitem_auto_size(param)
{
  local form = param["AutoSize"].subitem.form;
  for (local no = 0; no < form.len(); no++) {
    local form_item = form[no];
    switch (form_item["value"]) {
///*
    case SizeAutoIndex.NORMAL:
      if ( !SystemEtc.isSafeScreenBoundsMust() ) {
        // ノーマルはセーフエリア必須でなければ消す
        if ( !("enable" in form_item) )
          form_item["enable"] <- false;
        form_item["enable"] = false;
      }
      break;

    case SizeAutoIndex.FINE:
      if ( !SystemEtc.isSafeScreenBoundsMust() ) {
        // セーフエリア必須でなければファインの名称を標準に
        form_item["string"] = "MenuItemText__OPTIONS_SCREEN_MODE_NORMAL";
      }
      break;
//*/
    case SizeAutoIndex.MANUAL:
      // マニュアルは必ず存在
      break;

    default:
      // それ以外は、初期化時は変更しない
      break;
    }
  }
}

function setting_screen_generate_subitem_format__wallpaper(_systemdata, param)
{
  // [ "NONE", "TYPE1", "TYPE2", "TYPE3", "TYPE4", .... ]
  local list = [];

  local secret_opened = _systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper_secret_opened(); 
  local num           = _systemdata.get_wallpaper_num(secret_opened);
  local form        = param["Wallpaper"].subitem.form;
  local form_format = param["Wallpaper"].subitem.form_format;

  local template_format = get_item_string(form_format) + "%d";
  local keta = 0;
  for (local n = num; n != 0; (n /= 10), keta++);
  if (keta > 1) 
    template_format = format("%s%%0%d", get_item_string(form_format), keta);

  for (local i=0; i<num; i++) {
    local str = "";
    if (i == 0) 
      str = format("%s", get_item_string(form[0]));
    else 
      str = format(template_format, i);

    list.append(str);
  }

  // 差し替え
  param["Wallpaper"].subitem.form = list;
}

function setting_screen_generate_subitem_format__pos_xy(param, is_x)
{
  // [ -64, 64, "" ],
  local list = [];

  // とりあえず中心がScreenBounds内に収まるようにしとく
  // （暫定）

  local itemKey = "PosX";
  if (!is_x) 
    itemKey = "PosY";

  local form = param[itemKey].subitem.form;

  local bounds = System.getScreenBounds();
  if (is_x) {
    list.append(bounds.left.tointeger());
    list.append(bounds.right.tointeger());
  }
  else {
    list.append(bounds.top.tointeger());
    list.append(bounds.bottom.tointeger());
  }
  list.append(get_item_string(form[2]));

  // 差し替え
  param[itemKey].subitem.form = list;

  //print(format("\"%s\" form ... [ %d, %d, \"%s\" ]\n", itemKey, list[0], list[1], list[2]));
}

function setting_screen_generate_subitem_format__size_xy(param, is_x)
{
  // [ 10, 500, "%" ],
  local list = [];

  local bounds = null;
  if (System.getSpec() == "ps4") 
    bounds = SystemEtc.getSafeScreenBounds();
  else
    bounds = System.getScreenBounds();

  local scale_x = (bounds.width/EMU_WIDTH_FOR_MANUAL).tointeger() * SIZE_BASED_MANUAL_MAX;
  local scale_y = (bounds.height/EMU_HEIGHT_FOR_MANUAL).tointeger() * SIZE_BASED_MANUAL_MAX;

//printf("\nsetting_screen_generate_subitem_format__size_xy scale_x = %d scale_y = %d\n\n",scale_x,scale_y);

  if (param["RotateMode"].subitem.index) {
//printf("\nsetting_screen_generate_subitem_format__size_xy rotate tate\n\n");
    local _tmp = scale_x;
    scale_x = scale_y;
    scale_y = _tmp;
  }


  local itemKey = "SizeX";
  if (!is_x) 
    itemKey = "SizeY";

  local form = param[itemKey].subitem.form;

  list.append(form[0]);
  if (is_x) {
    list.append(scale_x);
  }
  else {
    list.append(scale_y);
  }
  list.append(get_item_string(form[2]));

  // 差し替え
  param[itemKey].subitem.form = list;

  //print(format("\"%s\" form ... [ %d, %d, \"%s\" ]\n", itemKey, list[0], list[1], list[2]));
}

function setting_screen_get_default_size_x_manual()
{
  ::update_emu_screen_info(::g_emu_task);

  if (::util_is_ketsui()) {
    local bounds = null;
    if (System.getSpec() == "ps4") 
      bounds = SystemEtc.getSafeScreenBounds();
    else
      bounds = System.getScreenBounds();
    local screenWidth  = bounds.right  - bounds.left;
    local screenHeight = bounds.bottom - bounds.top;
    local dispPar      = s_emu_par;
    local zoom = _get_screen_times_only_one(null, screenWidth, screenHeight, dispPar);
    return zoom.x;
  }

  local bounds = SystemEtc.getSafeScreenBounds();
  local scale_x = ((bounds.height / s_emu_screen_h).tointeger() * (s_emu_par + 0.0001) ).tointeger() * SIZE_BASE;
/*
  local bounds = System.getScreenBounds();
//  local scale_x = (bounds.width/EMU_WIDTH_FOR_MANUAL).tointeger() * SIZE_BASE;

//デフォルトはYと同じ値にしておきます
  local scale_x = (bounds.height/EMU_HEIGHT_FOR_MANUAL).tointeger() * SIZE_BASE;
*/
  return scale_x;
}

function setting_screen_get_default_size_y_manual()
{
  ::update_emu_screen_info(::g_emu_task);

  if (::util_is_ketsui()) {
    local bounds = null;
    if (System.getSpec() == "ps4") 
      bounds = SystemEtc.getSafeScreenBounds();
    else
      bounds = System.getScreenBounds();
    local screenWidth  = bounds.right  - bounds.left;
    local screenHeight = bounds.bottom - bounds.top;
    local dispPar      = s_emu_par;
    local zoom = _get_screen_times_only_one(null, screenWidth, screenHeight, dispPar);
    return zoom.y;
  }

  local bounds = SystemEtc.getSafeScreenBounds();
  local scale_y = (bounds.height/s_emu_screen_h).tointeger() * SIZE_BASE;
/*
  local bounds = System.getScreenBounds();
  local scale_y = (bounds.height/EMU_HEIGHT_FOR_MANUAL).tointeger() * SIZE_BASE;
*/
  return scale_y;
}

function setting_screen_get_spec_size_auto_index__MANUAL(_param)
{
  return ::setting_subitem_get_index_from_value(_param["AutoSize"]["subitem"], SizeAutoIndex.MANUAL);
}

function is_enable_screen_rotate()
{
  return s_emu_rot_z_type != M2EpiRotZType.NONE;
}

function _halfup_float2integer(float_value)
{
  const add_value = 0.5;
  local int_value = 0;
  if (float_value > 0) {
    int_value = (float_value + add_value).tointeger();
  }
  else {
    int_value = (float_value - add_value).tointeger();
  }
  return int_value;
}

function _get_disp_aspect_ratio(aspectMode, screenWidth, screenHeight)
{
  local dispAspect = 1.0;

  switch (aspectMode) {
  case AspectIndex.AUTO:
    break;

  case AspectIndex.ASPECT_4_3:
    dispAspect = screenWidth/screenHeight/(4.0/3.0);
    break;

  case AspectIndex.ASPECT_16_9:
    dispAspect = screenWidth/screenHeight/(16.0/9.0);
    break;

  case AspectIndex.ASPECT_16_10:
    dispAspect = screenWidth/screenHeight/(16.0/10.0);
    break;
  }

  return dispAspect;
}
