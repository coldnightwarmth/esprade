//----------------------------------------------------------------------
// タイトル固有のタイトル画面
//----------------------------------------------------------------------

//初回起動時
g_title_boot_first <- true;


function title_mode_title()
{
  local menu = TitleModeTitle();
  menu.init();
  return menu.exec();
}

class TitleModeTitle {
  m_layer = null;
  m_motion = null;

  constructor()
  {
  }

  function init()
  {
    // 必要なリソースをロード
    local _motion_path = conv_path("motion/title_opening.psb");
    local _motion_path_bg = conv_path("motion/title_op_bg00.psb");
    local _motion_path_c = conv_path("motion/title_ui_common.psb");
    local rsc = Resource();
    rsc.load(_motion_path,_motion_path_bg,_motion_path_c);
    while (rsc.loading) wait(0);

//回転しないBG用のレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layer = ScaledLayer(util_get_menu_bg_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = false;

    m_layer.registerMotionResource(rsc.find(_motion_path));  // レイヤにモーションリソースを登録
    m_layer.registerMotionResource(rsc.find(_motion_path_bg));  // レイヤにモーションリソースを登録
    m_layer.registerMotionResource(rsc.find(_motion_path_c));  // レイヤにモーションリソースを登録

    // モーションを作成
    m_motion = Motion(m_layer);
    m_motion.visible = true;
    m_motion.chara = "title_screen";
    m_motion.play("stand", 0);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    local layer_scale = "getFitScale" in m_layer ? m_layer.getFitScale() : 1.0;
    m_layer.setZoom(layer_scale);
  }

  function exec()
  {
//    _play_movie();

//自動起動は即終了
    if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_ranking_auto() == 1) return 0;


    { // OP BGM ※スタッフクレジットと共通のBGMとなります
      ::g_menu_sound.setup_bgm("bgm_esprade_staffcredit");
      while (!::g_menu_sound.is_bgm_setuped()) wait(0);
      ::g_menu_sound.play_bgm();
    }

    m_layer.visible = true;

    local _count = 0;
    local _exit = false;
    while(!_exit) {
      ::util_update_button_motion( m_motion );

      if (::g_input.keyPressed(KEY.A) || ::g_input.keyPressed(KEY.START)) {
        ::g_menu_sound.on_decide();
        _exit = true;
/*
      } else if (++_count >= 30*60) {
         _count = 0;
        _play_movie();
        m_motion.play("stand", 1);
*/
      }
      wait(0);
    }

    ::g_menu_sound.stop_bgm_all();	// OP BGM stop

    return 0;
  }


  function _play_movie()
  {
    if (System.getSpec() == "win") return;

    m_motion.visible = false;

//ムービー再生
    if (!::g_movie_player) ::g_movie_player = Movie();

    local MOVIE_WIDTH = 1280;
    local MOVIE_HEIGHT = 720;

        // ムービーが画面に内接するようにスケール調整
    local bounds = System.getScreenBounds();
    local scale = min(bounds.width / MOVIE_WIDTH, bounds.height / MOVIE_HEIGHT);
    ::g_movie_player.setZoom(scale);
    ::g_movie_player.setOffset(MOVIE_WIDTH / 2, MOVIE_HEIGHT / 2);
    ::g_movie_player.setCenter(MOVIE_WIDTH / 2, MOVIE_HEIGHT / 2);
    ::g_movie_player.smoothing = true;
    ::g_movie_player.visible = true;

//ムービー側でラウドネス調整されたため、ボリュームは100%
    ::g_movie_player.volume = 1.0;

        // ムービー再生開始
    ::g_movie_player.play(conv_path("movie/title_opening.mp4"));

    while (::g_movie_player.getPlaying()) {
      if (::g_input.keyPressed(KEY.A)) break;
      if (::g_input.keyPressed(KEY.B)) break;
      if (::g_input.keyPressed(KEY.X)) break;
      if (::g_input.keyPressed(KEY.Y)) break;
      if (::g_input.keyPressed(KEY.START)) break;
      wait();
    }
    ::g_movie_player.stop();
    ::g_movie_player = null;

    m_motion.visible = true;
  }

};

