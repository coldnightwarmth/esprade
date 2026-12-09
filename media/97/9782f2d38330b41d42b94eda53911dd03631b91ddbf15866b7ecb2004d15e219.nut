//----------------------------------------------------------------------
// 壁紙
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_wallpaper_motion <- ResourceCache();


// --
class WallPaper {
  rsc = null;
  layer = null;
  m_motion = null;

  constructor( _layerFolder = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_bg_layerFolder() );

    init();
  }
  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (layer) return;

    // レイヤを作成
    layer = ScaledLayer(_menu_layerFolder);
    layer.smoothing = true; // レイヤスムージング
    layer.visible = true;
  }

  function init()
  {
//タイトルプロフに壁紙使用を記述するようにしました
    local title_prof = ::get_current_title_prof();
    if (!("title_wallpaper" in title_prof)) return;

    local _motion_path = ::conv_path(title_prof.title_wallpaper.motion_path);

/*
    // 必要なリソースをロード
    rsc = Resource();
    rsc.load(_motion_path);
    while (rsc.loading) wait(0);

    layer.registerMotionResource(rsc.find(_motion_path)); // レイヤにモーションリソースを登録
*/
//リソースキャッシュを使ってリソース登録します
    s_rsc_wallpaper_motion.init(_motion_path);
    layer.registerMotionResource( s_rsc_wallpaper_motion.get(_motion_path) ); // レイヤにモーションリソースを登録


    m_motion = Motion(layer);
    m_motion.visible = true;
    m_motion.chara = title_prof.title_wallpaper.chara;
    m_motion.play(title_prof.title_wallpaper.motion, 0);
  }

  function set_mode(_mode)
  {
//タイトルプロフに壁紙使用を記述するようにしました
    local title_prof = ::get_current_title_prof();
    if (!("title_wallpaper" in title_prof)) return;

    m_motion.setVariable(title_prof.title_wallpaper.mode_variable,_mode);
  }

  function set_disable(_v)
  {
//タイトルプロフに壁紙使用を記述するようにしました
    local title_prof = ::get_current_title_prof();
    if (!("title_wallpaper" in title_prof)) return;

    m_motion.visible = (_v ? false : true);
  }

};


