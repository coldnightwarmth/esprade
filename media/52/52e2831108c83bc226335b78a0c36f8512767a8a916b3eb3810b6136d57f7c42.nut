// 
// ゲームコンテンツ
// 

// backup.nutから独立

// リリース時キャッシュするリソース
s_rsc_game_content <- ResourceCache();

// -----------------------------------------------------------------------

s_systemprof_newest <- null;

function apply_newest_system_prof(psbObject)
{
  s_systemprof_newest = psbObject;
}

// -----------------------------------------------------------------------

s_root_systemprof <- null;
s_package_title_prof <- null; 
s_current_title_prof <- null; 
s_current_title_dev_id <- null;

// systemprofを取得する
function get_system_prof()
{
  if (s_systemprof_newest)
    return s_systemprof_newest.root;

  return s_root_systemprof;
}

function _get_system_prof_dev_id()
{
  local ret = null;

  local prof = s_root_systemprof;
  if ( ("root" in prof) && ("dev_id" in prof["root"]) ) 
    ret = prof["root"]["dev_id"].tointeger();

  return ret;
}

function _get_system_prof_region()
{
  local ret = null;

  local prof = s_root_systemprof;
  if ( ("root" in prof) && ("region" in prof["root"]) ) 
    ret = prof["root"]["region"];

  return ret;
}

// dev_nameやdev_idからsystem_prof中のtitle_list定義を取得する
function get_title_item(dev_name_or_id)
{
  local ret = null;
  local prof = get_system_prof();
  local title_list = null;
  if ( ("root" in prof) && ("title_list" in prof["root"]) ) {
    title_list = prof["root"]["title_list"];
  }

  local b_name = null;
  if ( typeof(dev_name_or_id) == "string" ) 
    b_name = true;
  else if ( typeof(dev_name_or_id) == "integer" ) 
    b_name = false;

  if (b_name == null)
    return ret;

  if (b_name) {
    foreach (title in title_list) {
      if (title.dev_name == dev_name_or_id) {
        ret = title;
        break;
      }
    }
  }
  else {
    foreach (title in title_list) {
      if (title.dev_id.tointeger() == dev_name_or_id) {
        ret = title;
        break;
      }
    }
  }
  
  return ret;
}

// dev_nameやdev_idからmenuのbgmを取得する
function get_title_menu_bgm(dev_name_or_id)
{
  local menu_bgm = null;

  local title_item = get_title_item(dev_name_or_id);
  if (title_item != null) {
    if ("menu_bgm" in title_item) {
      menu_bgm = title_item["menu_bgm"];
    }
  }
  return menu_bgm;
}

// dev_nameやdev_idからpackage_paramを取得する
function get_title_package_param(dev_name_or_id)
{
  local ret = null;
  local title_item = get_title_item(dev_name_or_id);
  if (title_item) {
    local spec = System.getSpec();
    if (spec in title_item) {
      ret = title_item[spec];
    }
  }
  return ret;
}

// dev_nameからdev_idを取得する
function get_title_dev_id(dev_name)
{
  local ret = null;
  local title_item = get_title_item(dev_name);
  if (title_item) {
    ret = title_item.dev_id.tointeger();
  }

  if ( ::isDebugBuild() && ret == null ) {
    printf("\n\nError! dev_name '%s' is not found in system prof!\n", dev_name);
    fatal_error;
  }
  
  return ret;
}

// dev_idからdev_nameを取得する
function get_title_dev_name(dev_id)
{
  local ret = null;
  local title_item = get_title_item(dev_id);
  if (title_item) {
    ret = title_item.dev_name;
  }
  return ret;
}

// -----------------------------------------------------------------------

// 起動しているpackageのdev_idを取得する
function get_package_dev_id()
{
  local dev_id = 0;

  local spec = System.getSpec();

  if (spec == "ps3" || spec == "ps4" || spec == "psp") {
    // (PS3/PSPの場合は起動時引数でDevIDが指定されてる場合のみ。ほぼdebug用)
    dev_id = GameContent.getPackageDevID();
  }

  if (dev_id == 0) {
    dev_id = _get_system_prof_dev_id();
    GameContent.setVirtualDevID(dev_id); // GameContentへフィードバック
  }

  return dev_id;
}

// -----------------------------------------------------------------------
// package_region : packageのリリース地域を識別するための情報

s_packageRegionTags <- {};

function _init_package_region(_game_content_config)
{
  local table = _game_content_config["package_region"]["default"];
  local spec = System.getSpec();
  if ( spec in _game_content_config["package_region"] ) {
    table = _game_content_config["package_region"][spec];
  }
  foreach (key, val in table) {
    s_packageRegionTags[key] <- val;
  }
}

function _del_package_region()
{
  s_packageRegionTags = {};
}

// --

s_package_region <- null;   // packageのpathから導き出されたregion

// 
function get_package_regionTag(forced = false)
{
  if (s_package_region == null || forced ) {
    local region = null;

/*
    local spec = System.getSpec();

    // (PSPの場合は起動時引数でTitleIDが指定されてる場合のみ。ほぼdebug用)
    // (PS3はpackage起動 or PARAM.SFO起動 or 起動時引数でTitleID指定時)
    if (spec == "ps3" || spec == "psp") {
      local packageTitleID = GameContent.getPackageTitleID();
      if ( packageTitleID && packageTitleID.len() == (4+5) ) {
        local keyTitleID = "title_id";
        if (spec == "psp") 
          keyTitleID = "psp_title_id";
				
        local param = get_title_package_param( get_package_dev_id() );
        if (param != null) {
          foreach (key, item in param) {
            if ((typeof item) == "table") {
              if (keyTitleID in item) {
                if (item[keyTitleID] == packageTitleID) {
                  region = key;
                  break;
                }
              }
            }
          }
        }
      }
    }
    else {
      region = _get_console_regionTag(); // 全地域パッケージでリージョンが本体依存
    }

//パッケージのリージョンを使用する
*/

    if (region == null) {
      region = _get_system_prof_region();
      if (region == null) 
        region = PACKAGE_REGION_JAPAN; // 特定できなければ日本を初期値
    }

    s_package_region = region;
  }

  return s_package_region;
}

//PS4はJAPAN固定だった
function _get_console_regionTag()
{
  local region;
  switch ( System.getConsoleRegion() ) {
  case SystemConsoleRegion.JAPAN:
    region = PACKAGE_REGION_JAPAN;
    break;

  case SystemConsoleRegion.EUROPE:
    region = PACKAGE_REGION_EUROPE;
    break;

  case SystemConsoleRegion.ASIA:
    region = PACKAGE_REGION_ASIA;
    break;

  case SystemConsoleRegion.USA:
  default:
    region = PACKAGE_REGION_USA;
    break;
  }
  return region;
}

function get_package_regionID(forced = false)
{
  local regionTag = get_package_regionTag(forced);
  
  return s_packageRegionTags[regionTag];
}

// (debug用)
function debug_set_package_region(region_id)
{
  if (region_id >= s_packageRegionTags.len()) 
    region_id = 0;

  foreach (key, val in s_packageRegionTags) {
    if (val == region_id) {
      s_package_region = key;
      local game_content_config = ::_get_game_content_config();
      ::_init_package_default_language(game_content_config); // リージョンを変えるとデフォルト言語が変わる可能性があるため再設定
      printf("debug_set_package_region: %s\n", s_package_region);
      break;
    }
  }
}

// (内部関数)
// regionTag/Idがregion_tableに含まれてるか？
function _check_region(id_or_tag, table)
{
  local ret = false;

  if (id_or_tag == null)
    return ret;

  if ( typeof(id_or_tag) == "string" ) {
    if ( id_or_tag in table ) 
      ret = true;
  }
  else {
    local region_id = id_or_tag.tointeger();
    foreach (key, val in table) {
      if (val == region_id) {
        ret = true;
        break;
      }
    }
  }

  return ret;
}

// (内部関数)
// regionID <-> regionTag 相互変換
function _crossconv_region(id_or_tag, table)
{
  local ret = null;

  if (id_or_tag == null)
    return ret;

  if ( typeof(id_or_tag) == "string" ) {
    // tag -> id
    ret = 0;
    //		if (table.rawin(id_or_tag)) 
    if (id_or_tag in table) 
      ret = table[id_or_tag];
  }
  else {
    // id -> tag
    local region_id = id_or_tag.tointeger();
    ret = PACKAGE_REGION_JAPAN;	// XXX
    foreach (key, val in table) {
      if (val == region_id) {
        ret = key;
        break;
      }
    }
  }

  return ret;
}

// (package_region版)
// regionID <-> regionTag 相互変換
function crossconv_package_region(id_or_tag)
{
  return _crossconv_region(id_or_tag, s_packageRegionTags);
}

// package_regionTagテーブルを返す
function get_package_regionTag_table()
{
  // s_packageRegionTagsのコピーを作る
  local dst = {};
  foreach (key, val in s_packageRegionTags) {
    dst[ key ] <- val;
  }
  return dst;
}

// -----------------------------------------------------------------------

s_SampleTitleIdForm <- null;

// 初期化
function _init_package_sample_titleID(_game_content_config)
{
  local spec = System.getSpec();

  if (spec == "ps3" || spec == "psp") {
    s_SampleTitleIdForm = [];
    local list = _game_content_config["package_sample_titleID"][spec];
    foreach (val in list) {
      s_SampleTitleIdForm.append(val);
    }
  }
}

function _del_package_sample_titleID()
{
  s_SampleTitleIdForm = null;
}

// XXX : get_package_titleID()でも品番が取得できないとき用
// （大体の原因はsystem_prof(package_prf)に該当情報がまだ無いケース）
function get_package_sample_titleID(regionTag)
{
  local titleID = null;

  local spec = System.getSpec();

  if (spec == "ps3" || spec == "psp") {
    local form = s_SampleTitleIdForm[ s_packageRegionTags[regionTag] ];
    titleID = format(form, get_package_dev_id());
  }

  return titleID;
}

function get_package_titleID()
{
  local titleID = null;

  // (PSPの場合は起動時引数でTitleIDが指定されてる場合のみ。ほぼdebug用)
  // (PS3はpackage起動 or PARAM.SFO起動 or 起動時引数でTitleID指定時)
  local spec = System.getSpec();
  if (spec == "ps3" || spec == "psp") {
    local packageTitleID = GameContent.getPackageTitleID();
    if ( packageTitleID && packageTitleID.len() == (4+5) ) {
      titleID = packageTitleID;
    }
  }

  if (titleID == null) {
    local keyTitleID = "title_id";
    local regionTag = get_package_regionTag();
    local param = get_title_package_param( get_package_dev_id() );
    if (param != null) {
      foreach (key, item in param) {
        if (key == regionTag) {
          titleID = item[keyTitleID];
          break;
        }
      }
    }
    else {
      // XXX : 仮の品番
      titleID = get_package_sample_titleID(regionTag);
    }
		
    if (titleID != null) {
      GameContent.setVirtualTitleID(titleID);  // GameContentへフィードバック
    }
  }

  return titleID;
}

// -----------------------------------------------------------------------

function get_package_parental_level()
{
  local level = -1;

  local spec = System.getSpec();

  // (PSPの場合は起動時引数でParentalLevelが指定されてる場合のみ。ほぼdebug用)
  // (PS3はpackage起動 or PARAM.SFO起動 or 起動時引数でParentalLevel指定時)
  if (spec == "ps3" || spec == "psp") {
    level = GameContent.getPackageParentalLevel();
  }

  if (level < 0) {
    local keyParental = "parental_level";
		
    local regionTag = get_package_regionTag();
    local param = get_title_package_param( get_package_dev_id() );
    if (param != null) {
      foreach (key, item in param) {
        if (key == regionTag) {
          level = item[keyParental].tointeger();
          break;
        }
      }
      // GameContentへフィードバック
      GameContent.setVirtualParentalLevel(level);
    }
  }

  return level;
}

// アプリParentalLevelと比較して年齢制限を満たしているかを返す
// level : ユーザParentalLevel (1~11)
// 		0を指定すると本体設定から取得する
function check_package_parental_level(level = 0)
{
  local ret = false;

  local app_level = get_package_parental_level();
  if (app_level < 0) 
    app_level = 0;	// 未審査タイトル扱い

  // (本体設定Levelを使用する)
  if (level <= 0) 
    level = SystemEtc.getParentalLevel();
  if (level < 0) // 無いと思うけど
    level = 0;

  if ( (level == 0) 			// 年齢制限：切
      || (app_level <= level) 	// 年齢制限クリア
      ) {
    // 未審査タイトル
    if (app_level == 0) {
      // レベル0(未審査)の起動制限 問題なし？
      if ( !SystemEtc.IsRestrictParentalLevel0() ) {
        ret = true;
      }
      else {
        // 問題あっても「起動するな」じゃなくて「暗証番号の入力が必要」なだけなので
        ret = true;
      }
    }
    else {
      ret = true;
    }
  }

  return ret;
}

// セーブデータのアイコンにキャプチャ画像を使って問題ないパッケージか(主にPS3用)
function is_package_parental_allow_capture_icon()
{
  local threshold_level = 10; // XXX 適当、とりあえず

  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("parental_level_prohibit_capture_icon" in prof["root"]) ) {
    threshold_level = prof["root"]["parental_level_prohibit_capture_icon"]; // system_profに定義があれば、その値を閾値に
  }

  return ( get_package_parental_level() < threshold_level );
}

// リプレイ録画＆アップ対応パッケージか(主にPS3用)
function is_package_support_record_and_upload_movie()
{
  local is_support = true;

  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("support_record_and_upload_movie" in prof["root"]) ) {
    is_support = prof["root"]["support_record_and_upload_movie"]; // system_profに定義があれば、その値
  }

  if ( ::isDebugBuild() )
    is_support = true;

  return is_support;
}

// リプレイ撮影＆アップ対応パッケージか(主に360用)
function is_package_support_capture_and_upload_image()
{
  local is_support = true;

  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("support_capture_and_upload_image" in prof["root"]) ) {
    is_support = prof["root"]["support_capture_and_upload_image"]; // system_profに定義があれば、その値
  }

  if ( ::isDebugBuild() )
    is_support = true;

  return is_support;
}

// 実行環境によってはガイドパーツの配置を入れ替えるパッケージか
function is_package_exchange_guide_parts_layout()
{
  local is_exchange = true;

  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("exchange_guide_parts_layout" in prof["root"]) ) {
    is_exchange = prof["root"]["exchange_guide_parts_layout"]; // system_profに定義があれば、その値
  }

  return is_exchange;
}

// セーフエリア厳守のパッケージか
function is_package_safe_screen_bounds_must()
{
  local must_be = null;

  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("safe_screen_bounds_must" in prof["root"]) ) {
    local value = prof["root"]["safe_screen_bounds_must"];
    if (typeof value == "table") {
      local spec = System.getSpec();
      if (spec in value)
        must_be = value[spec]; // system_profに定義があれば、その値
    }
    else 
      must_be = value; // system_profに定義があれば、その値
  }

  return must_be
}

// 3D立体視タイトルを含むパッケージか
function is_package_use_3dmode_title()
{
  local is_3d = false;
  local dev_name_list = ::get_package_title_dev_name_list();
  for (local no = 0; no < dev_name_list.len(); no++) {
    local dev_id = ::get_title_dev_id(dev_name_list[no]);
    local title_prof = ::_get_title_prof(dev_id);
    if ( ::util_is_use_3dmode(title_prof) ) {
      is_3d = true;
      break;
    }
  }
  return is_3d;
}

// 複数タイトルまとめパックのパッケージか
function is_package_containing_multi_title()
{
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  return ( null != title_item && (PACKAGE_ITEMKEY_PACKED_LIST in title_item) );
}

// 共通セーブデータを使用するパッケージか
function is_package_use_common_save_data()
{
  local disable = ::is_package_containing_multi_title(); // 複数タイトルまとめパックは常に共通セーブデータを使用しない
  local prof = ::get_system_prof();
  if ( ("root" in prof) && ("disable_common_save_data" in prof["root"]) ) {
    disable = prof["root"]["disable_common_save_data"]; // system_profに定義があれば、その値
  }

  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( title_item != null && ("disable_common_save_data" in title_item) ) {
    disable = title_item["disable_common_save_data"]; // titleに定義があれば、その値
  }

  return !disable;
}

// メインメニューを使用するパッケージか
function is_package_use_main_menu()
{
  local disable = false;
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( title_item != null && ("disable_main_menu" in title_item) ) {
    disable = title_item["disable_main_menu"]; // titleに定義があれば、その値
  }
  return !disable;
}

// リリースビルドでもマスター動作をしないパッケージか
function is_package_not_master_version_at_release_build()
{
  local not_master = false;
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( title_item != null && ("not_master_version_at_release_build" in title_item) ) {
    not_master = title_item["not_master_version_at_release_build"]; // titleに定義があれば、その値
  }
  return not_master;
}

// パッケージのプレイリストのFileIdを取得する
function get_package_sound_play_list_file_id()
{
  local fileId = 0;
  local dev_id = ::get_package_dev_id();
  local title_item = ::get_title_item(dev_id);
  if ( title_item != null && ("sound_play_list_file_id" in title_item) ) {
    fileId = title_item["sound_play_list_file_id"];
  }
  return fileId;
}

// パッケージに含まれるタイトルのリストを取得
function get_package_title_dev_name_list()
{
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( null != title_item && (PACKAGE_ITEMKEY_PACKED_LIST in title_item) ) {
    return copy_PSBValue(title_item[PACKAGE_ITEMKEY_PACKED_LIST]);
  }
  else {
    local result = [];
    result.append(title_item.dev_name);
    return result;
  }
}

// パッケージに含まれるタイトルの個数を取得
function get_package_containing_title_num()
{
  return get_package_title_dev_name_list().len();
}

// パッケージに含まれるタイトルのdev_idを取得
function get_package_containing_title_dev_id(_inpack_index)
{
  local list = ::get_package_title_dev_name_list();
  local dev_name = list[_inpack_index];
  return ::get_title_dev_id(dev_name);
}

// このパッケージのマニュアル表示に使用する言語を取得する
function get_manual_language_tag()
{
  local manual_language = LANGUAGE_TAG_JAPANESE;
  local languageTag     = ::sys_get_language_tag();

  if ( SystemEtc.isManualRegionWorldCommon() ) {
    // 全世界共通マニュアル
    switch (languageTag) {
    case LANGUAGE_TAG_JAPANESE:
    case LANGUAGE_TAG_ENGLISH:
    case LANGUAGE_TAG_FRENCH:
    case LANGUAGE_TAG_ITALIAN:
    case LANGUAGE_TAG_GERMAN:
    case LANGUAGE_TAG_SPANISH:
      manual_language = languageTag;
      break;

    default:
      manual_language = LANGUAGE_TAG_ENGLISH;
      break;
    }
  }
  else {
    // 仕向け地で別マニュアル
    local package_region = ::get_package_regionTag();
    switch (package_region) {
    case PACKAGE_REGION_JAPAN:
      manual_language = LANGUAGE_TAG_JAPANESE;
      break;

    case PACKAGE_REGION_USA:
    case PACKAGE_REGION_EUROPE:
    case PACKAGE_REGION_ASIA:
    default:
      switch (languageTag) {
      case LANGUAGE_TAG_ENGLISH:
      case LANGUAGE_TAG_FRENCH:
      case LANGUAGE_TAG_ITALIAN:
      case LANGUAGE_TAG_GERMAN:
      case LANGUAGE_TAG_SPANISH:
        manual_language = languageTag;
        break;

      default:
        manual_language = LANGUAGE_TAG_ENGLISH;
        break;
      }
      break;
    }
  }
  
  return manual_language;
}

// -----------------------------------------------------------------------

s_conv_path_config <- null;
s_conv_path_result_dev_id <- null;

// 初期化
function _init_conv_path(_game_content_config)
{
  s_conv_path_config = copy_PSBValue(_game_content_config["conv_path"]);
}

function _del_conv_path()
{
  s_conv_path_result_dev_id = null;
  s_conv_path_config = null;
}

function get_conv_path_result_dev_id()
{
  return s_conv_path_result_dev_id;
}

function _check_include_in_list(str, titleOnlyList)
{
  local ret = false;
  foreach (i, val in titleOnlyList) {
    if (str.find(val) == 0) {
      ret = true;
      break;
    }
  }
  return ret;
}
		
// path名をtitle/systemのどちらから読むかにあわせて拡張する
function conv_path(short_path, dev_id = 0)
{
  if ("" == short_path)
    return "";

  local path = short_path;

  if (dev_id <= 0)
    dev_id = ::get_current_title_dev_id();

  local system_path = "system/";
  local fmt = "titleDirFormat" in s_conv_path_config ? s_conv_path_config["titleDirFormat"] : "%03d/";
  local title_path = format(fmt, dev_id);
  local n;

  if ( ::_check_include_in_list(path, s_conv_path_config["forceAbsolutePath"]) ) {
    // 既にrootからの指定がされている
    s_conv_path_result_dev_id = 0;
  }
  else if ( path.find(title_path) == 0 ) {
    // 既に指定dev_idのdir指定されている
    s_conv_path_result_dev_id = dev_id;
  }
  else if ( (n = path.slice(0, path.find("/")).tonumber()) != 0 ) {
    // 既にtitleのdir指定されている
    s_conv_path_result_dev_id = n;
  }
  else {
    local parse = fileparse(short_path);
    local bTitleFile = false; // title優先
		
    if ( parse.name.find("title_") == 0 ) 
      bTitleFile = true;
    else if ( ::_check_include_in_list(parse.path, s_conv_path_config["titleOnlyDir"]) ) 
      bTitleFile = true;
    else if ( ::_check_include_in_list(short_path, s_conv_path_config["titleOnlyFile"]) ) 
      bTitleFile = true;
		
    if (bTitleFile) {
      path = title_path + short_path;
      s_conv_path_result_dev_id = dev_id;
    }
    else {
      path = system_path + short_path;
      s_conv_path_result_dev_id = 0;
    }
  }

  return path;
}

// 主にサウンドプレイヤー用
// （どこにも存在しない場合はnullを返す）
// 場合によってはfullpathに変換される
function conv_checked_path(short_path, dev_id = 0, bDeleteExtM = false)
{
  local path = conv_path(short_path, dev_id);
  local checked_path = path;

  // 実行ファイルならば存在チェックは行わない
  // （実行ファイルはローカルにのみ存在する）
  local parse = fileparse(path);
  if (parse.ext == ".sprx" || parse.ext == ".self") 
    return checked_path;

  local dir = GameContent.getExistFileDir(path);
  if (dir == null)  {
    checked_path = null;
    printf("conv_checked_path(): not found '%s'\n", path);
  }
  else {
    checked_path = dir + path;
    printf("conv_checked_path(): dir          = \"%s\"\n", dir);
    printf("conv_checked_path(): checked_path = \"%s\"\n", checked_path);
  }

  // ".m"を排除する
  if (checked_path != null && bDeleteExtM) {
    local parse = fileparse(checked_path);
    if (parse.ext == ".m")
      checked_path = parse.path + parse.name;
    // printf("checked_path : \"%s\"\n", checked_path);
  }

  return checked_path;
}

// -----------------------------------------------------------------------

// 動作タイトルのdev_idを設定する
function set_current_title_dev_id(_dev_id)
{
  _del_game_content_config();

  s_current_title_dev_id = _dev_id;

  _init_game_content_config();
}

// 現在動作中タイトルのdev_idを取得する
function get_current_title_dev_id()
{
  if (0 < s_current_title_dev_id) 
    return s_current_title_dev_id;
  else
    return ::get_package_dev_id();
}

// パッケージの初期起動に設定されているdev_idを取得する
function get_package_boot_title_dev_id()
{
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( null != title_item && (PACKAGE_ITEMKEY_PACKED_LIST in title_item) ) {
    local dev_name_boot = title_item[PACKAGE_ITEMKEY_PACKED_LIST][0]; // 複数本パックは1本目タイトルが初期値
    if ( "dev_name_boot" in title_item ) {
      for (local no = 0; no < title_item[PACKAGE_ITEMKEY_PACKED_LIST].len(); no++) {
        if ( title_item["dev_name_boot"] == title_item[PACKAGE_ITEMKEY_PACKED_LIST][no] ) {
          dev_name_boot = title_item[PACKAGE_ITEMKEY_PACKED_LIST][no];
        }
      }
    }

    dev_id = ::get_title_dev_id( dev_name_boot );
  }
  return dev_id
}

// パッケージのタイトルの設定情報を取得する
function get_package_title_prof()
{
  if (null == s_package_title_prof) {
    local dev_id = ::get_package_dev_id();
    s_package_title_prof = _get_title_prof(dev_id);
  }

  return s_package_title_prof;
}

// 現在動作中タイトルの設定情報を取得する
function get_current_title_prof()
{
  if (null == s_current_title_prof) {
    s_current_title_prof = _get_title_prof();
  }

  return s_current_title_prof;
}

function _get_title_prof(_dev_id = 0)
{
  local title_prof_path      = conv_path(CONFIG_TITLE_PROFILE_PATH,      _dev_id);
  local title_prof_spec_path = conv_path(CONFIG_TITLE_PROFILE_SPEC_PATH, _dev_id);
  local title_prof      = ::util_load_config( title_prof_path ).root;
  local title_prof_spec = ::util_load_config( title_prof_spec_path ).root;
  title_prof = ::merge_tables( title_prof_spec, title_prof );

  return title_prof;
}

// 現在動作中タイトルのパック中でのインデックスを取得する
function get_current_title_in_pack_index()
{
  local index = 0;
  local inpack_index = ::get_title_in_pack_index( ::get_current_title_dev_id() );
  if (inpack_index != null)
    index = inpack_index;

  return index;
}

// 指定タイトルのパック中でのインデックスを取得する
function get_title_in_pack_index(_dev_id)
{
  local dev_name = get_title_dev_name(_dev_id);
  local dev_name_list = get_package_title_dev_name_list();
  local index = null;
  for (local no = 0; no < dev_name_list.len(); no++) {
    if (dev_name_list[no] == dev_name) {
      index = no;
      break;
    }
  }
  return index;
}

// 空き容量を調べ、足りなければダイアログを出してゲーム進行を停止
function check_free_disk_space(_size)
{
  local freeSizeKB = GameContent.checkFreeSpace();
  local sizeKB     = (_size + (1024-1))/1024;
  if (sizeKB > freeSizeKB) {
    GameContent.showNoSpaceErrorDialog(sizeKB - freeSizeKB, true);
    while (1) 
      wait(0);
  }
}

// -----------------------------------------------------------------------
// -----------------------------------------------------------------------
// game_region    : ゲームタイトル(emuROM)のバージョン種類を識別するための情報

s_gameRegionID_threshold <- null;
s_gameRegion_version     <- null;
s_gameRegionTags         <- null;
s_gameRegionStrings      <- null;
s_gameRegionDLCs         <- null;
s_gameRegion_num         <- null;

function _init_game_region(_game_content_config)
{
  s_gameRegion_version     = _game_content_config["game_region"]["version"];
  s_gameRegionID_threshold = _game_content_config["game_region"]["id_threshold"];
  s_gameRegionTags         = {};
  s_gameRegionStrings      = {};
  s_gameRegionDLCs         = {};
  s_gameRegion_num         = 0;

  local table      = _game_content_config["game_region"]["table"];
  local title_prof = get_current_title_prof();
  if ("game_versions" in title_prof) {
    table = title_prof["game_versions"];
  }

  foreach (key, val in table) {
    s_gameRegionTags[key]    <- (val[0] + (val[1] * s_gameRegionID_threshold));
    s_gameRegionDLCs[key]    <- val[1];
    s_gameRegionStrings[key] <- val[2];
    s_gameRegion_num++;
    printf("key=%s tag=%s dlc=%s str=%s\n", key, s_gameRegionTags[key], s_gameRegionDLCs[key], s_gameRegionStrings[key]);
  }
}

function _del_game_region()
{
  s_gameRegion_version     = null;
  s_gameRegionID_threshold = null;
  s_gameRegionTags         = null;
  s_gameRegionStrings      = null;
  s_gameRegionDLCs         = null;
  s_gameRegion_num         = null;
}

// --

s_entity_gameRegionTags <- null;

// (DLCチェックを行うため、全てのゲームコンテンツ初期化が終わってから呼ぶこと)
function _init_entity_game_region()
{
  local spec = System.getSpec();
  s_entity_gameRegionTags = {};
  if (spec == "ps3" || spec == "psp") {
    // XXX : まだDLCチェック処理が未実装なので、DLCではないgame_regionのみentity扱いとする。
    local entities = null;

    // package定義のentity情報を取得
    local param = get_title_package_param( ::get_current_title_dev_id() );
    if (param != null)  {
      if ("game_region" in param) {
        entities = param["game_region"]["entity"];
      }
    }
    foreach (key, val in s_gameRegionTags) {
      if (s_gameRegionDLCs[key] > 0) {
          // DLCチェック
      }
      else {
        // package定義のentity情報がない場合は、
        // しょうがないので無条件でentity扱いとする
        local b = true;
        if (entities)  {
          b = false;
          foreach (entity in entities) {
            if (entity == key) {
              b = true;
              break;
            }
          }
        }
        if (b) {
          s_entity_gameRegionTags[key] <- val;
          printf("s_entity_gameRegionTags[%s]=%s\n", key, s_entity_gameRegionTags[key]);
        }
      }
    }
  }
  else {
    // 無条件ですべてentity扱い
    foreach (key, val in s_gameRegionTags) {
      s_entity_gameRegionTags[key] <- val;
      printf("s_entity_gameRegionTags[%s]=%s\n", key, s_entity_gameRegionTags[key]);
    }
  }
}

function _del_entity_game_region()
{
  s_entity_gameRegionTags = null;
}

// --

// (game_region版)
// regionID <-> regionTag 相互変換
function crossconv_game_region(id_or_tag)
{
  return _crossconv_region(id_or_tag, s_gameRegionTags);
}

// game_regionTagテーブルを返す
function get_game_regionTag_table()
{
  // s_gameRegionTagsのコピーを作る
  local dst = {};
  foreach (key, val in s_gameRegionTags) {
    dst[ key ] <- val;
  }
  return dst;
}

// entity_game_regionTagテーブルを返す
function get_entity_game_regionTag_table()
{
  // s_entity_gameRegionTagsのコピーを作る
  local dst = {};
  foreach (key, val in s_entity_gameRegionTags) {
    dst[ key ] <- val;
  }
  return dst;
}

// 指定したidまたはtagはentity_game_regionか？
function is_entity_game_region(id_or_tag)
{
  return _check_region(id_or_tag, s_entity_gameRegionTags);
}

// (メニューsubitemにform配列とそれに対応する変換配列２種類を追加する用)
function add_subitem_format__game_regionTag(subitem_param, entity = true)
{
  local gameRegionTags = s_entity_gameRegionTags;
  if (entity == false) 
    gameRegionTags = s_gameRegionTags;

  if ("form" in subitem_param) 
    subitem_param["form"] = null;
  if ("regionIds" in subitem_param) 
    subitem_param["regionIds"] = null;
  if ("regionTags" in subitem_param) 
    subitem_param["regionTags"] = null;

  subitem_param["form"      ] <- [];
  subitem_param["regionIds" ] <- [];
  subitem_param["regionTags"] <- [];

  local title_prof = get_current_title_prof();
  local dstIndexList = subitem_param["regionIds"];
  if ( "game_versions_layout" in title_prof ) {
    local packageRegionTag = get_package_regionTag();
    foreach (val in title_prof["game_versions_layout"][packageRegionTag]) {
      local only_show_at_debug = false;
      local version_name       = val;
      if (typeof val == "table") {
        only_show_at_debug = val["only_show_at_debug"];
        version_name       = val["name"];
      }
      if ( (version_name in gameRegionTags) && (!only_show_at_debug || ::isDebugBuild()) ) {
        dstIndexList.append( gameRegionTags[version_name] );
      }
    }
  }
  else {
    foreach (key, val in gameRegionTags) {
      dstIndexList.append( val );
    }
    // sort
    dstIndexList.sort(
                      function (a, b) {
                        if (a > b) return 1;
                        else if (a < b) return -1;
                        return 0;
                      }
                      );
  }

  local dstTagList = subitem_param["regionTags"];
  local dstStringList = subitem_param["form"];
  foreach (id in dstIndexList) {
    local key = _crossconv_region(id, s_gameRegionTags);
    dstTagList.append( key );
    dstStringList.append( s_gameRegionStrings[key] );
  }
}

// game_region文字列(表示用)を返す
function get_game_regionString(id_or_tag)
{
  local ret = "";

  if (id_or_tag == null) return ret;

  if ( typeof(id_or_tag) == "string" ) {
    if (id_or_tag in s_gameRegionStrings) 
      ret = s_gameRegionStrings[id_or_tag];
  }
  else {
    local region_id = id_or_tag.tointeger();
    foreach (key, val in s_gameRegionTags) {
      if (region_id == val) {
        if (key in s_gameRegionStrings) {
          ret = s_gameRegionStrings[key];
          break;
        }
      }
    }
  }

  return get_item_string( ret );
}

// (systemdataの[GAME REGION]設定の初期値として使用)
function get_default_game_regionTag()
{
  local gameRegion = null;
  local spec = System.getSpec();
  local packageRegionTag = get_package_regionTag();

  if (spec == "ps3" || spec == "psp") {
    local param = get_title_package_param( ::get_current_title_dev_id() );
    if (param != null) {
      if ("game_region" in param) {
        if (packageRegionTag in param["game_region"]["default"]) {
          gameRegion = param["game_region"]["default"][packageRegionTag];
        }
      }
    }
  }

  local title_prof = get_current_title_prof();
  if ("game_versions_default" in title_prof) {
    // パッケージのリージョン毎のゲームリージョンが初期値が定義されていれば、それを使用
    if (packageRegionTag in title_prof["game_versions_default"]) {
      gameRegion = title_prof["game_versions_default"][packageRegionTag];
    }
  }

  if (gameRegion == null) {
    // ゲームリージョンが定義されていない場合は、パッケージのリージョンからデフォルトを決定
    switch (packageRegionTag) {
    case PACKAGE_REGION_JAPAN:
      gameRegion = GAME_REGION_JAPAN;
      break;

    case PACKAGE_REGION_USA:
    case PACKAGE_REGION_ASIA:
      gameRegion = GAME_REGION_USA;
      break;
    
    case PACKAGE_REGION_EUROPE:
      gameRegion = GAME_REGION_USA; // ヨーロッパもPALが綺麗に出ないのでデフォルトはUSA
      break;
    }
    if ( !(gameRegion in s_gameRegionTags) ) {
      // パッケージのリージョンから決めたデフォルトが存在しなければ、いちばんTagが小さいものを使用
      gameRegion = get_first_game_regionTag();
    }
  }

  return gameRegion;
}

// 一番先頭の(いちばんTagが小さい)ゲームリージョンを取得
function get_first_game_regionTag()
{
  local gameRegion = null;
  local val_min = 0x7ffffff;
  foreach (key, val in s_gameRegionTags) {
    if (val < val_min) {
      gameRegion = key;
      val_min    = val;
    }
  }
  return gameRegion;
}

// (systemdataの[GAME REGION]設定の初期値として使用)
function get_default_game_regionID()
{
  local regionTag = get_default_game_regionTag();

  return s_gameRegionTags[regionTag];
}

function get_game_region_num() {
  return s_gameRegion_num;
}

// game_regionTagを基本game_regionに変換する
// 戻り値は引数と同じの形式となる(id->id, tag->tag)
function conv_basic_game_region(id_or_tag)
{
  local ret = null;

  if (id_or_tag == null)
    return ret;

  if ( typeof(id_or_tag) == "string" ) {
    if (id_or_tag in s_gameRegionTags) 
      ret = _crossconv_region( s_gameRegionTags[id_or_tag] % s_gameRegionID_threshold, s_gameRegionTags );
  }
  else {
    local region_id = id_or_tag.tointeger();
    foreach (key, val in s_gameRegionTags) {
      if (region_id == val) {
        ret = val % s_gameRegionID_threshold;
        break;
      }
    }
  }

  return ret;
}

// game_region定義のバージョン
function get_game_region_version()
{
  return s_gameRegion_version;
}

// --

// 購入履歴機能を使用するかを取得する
function get_config_use_purchase_record()
{
  local game_content_config = ::_get_game_content_config();
  local use_purchase_record = ( "use_purchase_record" in game_content_config) ? game_content_config["use_purchase_record"] : true;
  return use_purchase_record;
}

// 汎用ダイアログで使うメッセージ定義ファイルを取得する
function get_config_notice_path()
{
  local game_content_config = ::_get_game_content_config();
  local path = ( "notice_filename" in game_content_config) ? ::get_item_string(game_content_config["notice_filename"]) : CONFIG_NOTICE_PATH;
  return ::conv_path(path);
}

// ガイドで使うメッセージ定義ファイルを取得する
function get_config_menu_info_path()
{
  local game_content_config = ::_get_game_content_config();
  local path = ( "menu_info_filename" in game_content_config) ? ::get_item_string(game_content_config["menu_info_filename"]) : CONFIG_MENU_INFO_PATH;
  return ::conv_path(path);
}

// メニュー項目で使うメッセージ定義ファイルを取得する
function get_config_menu_item_path()
{
  local game_content_config = ::_get_game_content_config();
  local path = ( "menu_item_filename" in game_content_config) ? ::get_item_string(game_content_config["menu_item_filename"]) : CONFIG_MENU_ITEM_PATH;
  return ::conv_path(path);
}

// 汎用ダイアログで使うモーションファイルを取得する
function get_dialog_motion_paths()
{
  local game_content_config = ::_get_game_content_config();
  local default_path = ::conv_path(MENU_DIALOG_MOTION_PATH);
  return ::get_multi_motion_paths(game_content_config, "dialog_motion_basename", default_path);
}

// 汎用ダイアログで使うモーションファイルを指定したレイヤーに登録する
function register_dialog_motion_to_layer(_layer)
{
  local game_content_config = ::_get_game_content_config();
  local default_path = ::conv_path(MENU_DIALOG_MOTION_PATH);
  ::register_multi_motion_to_layer(_layer, game_content_config, "dialog_motion_basename", default_path);
}

function _init_package_default_language(_game_content_config)
{
  if ( "package_default_language" in _game_content_config ) {
    local tag = ::get_item_string( _game_content_config["package_default_language"] );
    ::set_item_string_default_language(tag);
  }
  else {
    ::set_item_string_default_language(LANGUAGE_TAG_ENGLISH);
  }
}

// タイトル固有定義ファイルのキャッシュロード
s_rsc_title <- null;

function _cache_title_resource()
{
  if (null == s_rsc_title) {
    local path_list = [];
    local dev_name_list = ::get_package_title_dev_name_list();
    for (local no = 0; no < dev_name_list.len(); no++) {
      local dev_id = ::get_title_dev_id(dev_name_list[no]);
      path_list.append( conv_path(CONFIG_TITLE_SESSION_PATH,      dev_id) );
      path_list.append( conv_path(CONFIG_TITLE_MENU_STRING_PATH,  dev_id) );
      path_list.append( conv_path(CONFIG_TITLE_PROFILE_PATH,      dev_id) );
      path_list.append( conv_path(CONFIG_TITLE_PROFILE_SPEC_PATH, dev_id) );
    }                                      
    if (::is_package_containing_multi_title()) {
      path_list.append( conv_path(CONFIG_TITLE_MENU_STRING_PATH,  ::get_package_dev_id()) );
      path_list.append( conv_path(CONFIG_TITLE_PROFILE_PATH,      ::get_package_dev_id()) );
      path_list.append( conv_path(CONFIG_TITLE_PROFILE_SPEC_PATH, ::get_package_dev_id()) );
    }
    s_rsc_title = ResourceCache();
    s_rsc_title.init(path_list);
  }
}

function _set_current_title_config()
{
  local dev_id = ::get_package_dev_id();
  local title_item = get_title_item(dev_id);
  if ( title_item != null && ("disable_screen_capture" in title_item) ) {
    local disable_screen_capture = false;
    disable_screen_capture = title_item["disable_screen_capture"]; // titleに定義があれば、その値
    SystemEtc.setEnableScreenCapture( !disable_screen_capture );
  }
}

// -----------------------------------------------------------------------
// -----------------------------------------------------------------------
// 処理に必要な定義を初期化

function _init_game_content_config()
{
  local game_content_config = ::_get_game_content_config();
  ::_init_conv_path(game_content_config);
  ::_cache_title_resource();
  ::_init_package_region(game_content_config);
  ::_init_game_region(game_content_config);
  ::_init_package_sample_titleID(game_content_config);
  ::_init_package_default_language(game_content_config);

  // GameContentManagerへのフィードバックが必要かもしれないので
  ::get_package_regionTag();      // (GameContentManagerにフィードバックしないけど、このタイミングで一度呼び出しておく)
  ::get_package_parental_level();
  ::get_package_dev_id();
  ::get_package_titleID();        // (正常なTitleIDをフィードバックできない可能性があるので、一番最後に)

  ::_init_entity_game_region();   // (DLCチェックを行うため、全てのゲームコンテンツ初期化が終わってから呼ぶこと)

  ::_set_current_title_config();
}

function _get_game_content_config()
{
  local path_game_content = CONFIG_GAME_CONTENT_PATH;  // _init_conv_path前なのでconv_path()使用不可
  return s_rsc_game_content.get( path_game_content )["root"];
}

function _del_game_content_config()
{
  ::_del_entity_game_region();

  ::_del_package_sample_titleID();
  ::_del_game_region();
  ::_del_package_region();
  ::_del_conv_path();

  s_current_title_prof = null;
}

function init_game_content()
{
  SystemEtc.updateTrialVersionStatus(); // 購入済み確認

  local path_system_prof  = CONFIG_SYSTEM_PROFILE_PATH; // conv_path()の基礎情報なのでconv_path()使用不可
  local path_game_content = CONFIG_GAME_CONTENT_PATH;   // _init_conv_path前なのでconv_path()使用不可
  s_rsc_game_content.init( [path_system_prof, path_game_content] );
  s_root_systemprof = s_rsc_game_content.get( path_system_prof ).root;

  s_conv_path_result_dev_id = 0;

  s_current_title_dev_id = ::get_package_boot_title_dev_id();

  ::_init_game_content_config();
}

function del_game_content()
{
  ::_del_game_content_config();

  s_package_region = null;
  s_root_systemprof = null;
}
