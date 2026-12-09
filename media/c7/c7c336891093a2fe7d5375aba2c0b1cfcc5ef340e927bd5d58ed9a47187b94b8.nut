//----------------------------------------------------------------------
// pasueメニュー(オプション)
//----------------------------------------------------------------------

function pause_option(session, play_replay, is_normal_mode, title_control = null)
{
  local menu = MenuPauseOption(session, play_replay, is_normal_mode, title_control);
  return menu.exec();
}

// リリース時キャッシュするリソース
s_rsc_option_motion <- ResourceCache();

class MenuPauseOption {
  m_play_replay    = null;
  m_is_normal_mode = null;
  m_title_control  = null;

  layer = null;
  layer_scale = null;
  input = null;

  m_param              = null;
  m_itemKey            = null;
  m_session            = null;
  m_child_result       = null;
  m_loop_result        = null;
  m_loop_exit          = null;

  m_motion          = null;

  m_nx_motion_update = null;

  m_tab = 0;
  m_tab_itemKey = ["Setting_GameSettings","Setting_Controller","Setting_Screen","Setting_Gadget","Setting_Sound"];
  m_tab_motion_layer = ["game_setting","controller","screen","gadget","sound"];

  c_tab_num = 5;

  constructor(_session, _play_replay = false, _is_normal_mode = false, _title_control = null) {
    m_play_replay    = _play_replay;
    m_is_normal_mode = _is_normal_mode;
    m_title_control  = _title_control;

    // レイヤを作成
    _create_layer( util_get_menu_layerFolder() );
    input = ::g_input;

//セッティング無効判定
    if ( !::util_is_use_gamesettings() || m_play_replay || !m_is_normal_mode ) {
      m_tab = 1;
    }

    m_itemKey = m_tab_itemKey[m_tab];
  }

  function exec() {
    this.init();
    local _ret = this.mainloop();

//    ここで、キャンセル時のセーブ確認をするか

    return _ret;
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
    layer.visible = true;
  }
  function set_motion_menu(motion_path,_chara,_play)
  {
    s_rsc_option_motion.init(motion_path);
    layer.registerMotionResource( s_rsc_option_motion.get(motion_path) ); // レイヤにモーションリソースを登録
    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    // モーションを作成
    m_motion = Motion(layer);
    m_motion.visible = true;
    m_motion.chara = _chara;
    m_motion.play(_play, 0);
    m_motion.setPriority(100);
    m_motion.progress(1);//モーションレイヤーの取得に必要
  }

  function init() {
    m_param = ::util_load_config(::conv_path("config/pause_option.psb"))["param"];

    set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);

    update_tab();
  }

  function _exec_Setting_GameSettings() {
    m_motion.setVariable("bg_dark",1);

    // ゲームセッティング 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_GAME_PATH) );
    m_child_result = setting_game(null,true);
  }

  function _exec_Setting_Controller() {
    m_motion.setVariable("bg_dark",1);

    local player_no = ::util_get_start_player_no(KEY.A);
    // コントローラ設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_CONROLLER_SHOT_PATH) );
    m_child_result = ::setting_controller(m_title_control);
  }
  
  function _exec_Setting_Screen() {
    m_motion.setVariable("bg_dark",0);

    // スクリーン設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_MOTION_PATH) );
  // スクリーン設定メニュー用 補助スクリプト
    ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_SUB_PATH) );

    m_child_result = ::setting_screen_motion(this);
  }

  function _exec_Setting_Gadget() {
    m_motion.setVariable("bg_dark",0);

    // ガジェット設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_GADGET_PATH) );
    m_child_result = ::setting_gadget(this);
  }

  function _exec_Setting_Sound() {
    m_motion.setVariable("bg_dark",1);

    // サウンド設定 開始
    ::util_load_script( conv_path(SCRIPT_SETTING_SOUND_PATH) );
    m_child_result = ::setting_sound(null,m_is_normal_mode);
  }

  function _nx_motion_update() {
    while (m_nx_motion_update) {
      ::util_update_button_motion(m_motion);
      wait();
    }
  }

  function mainloop() {
    m_nx_motion_update = true;
    local _motion_thread = fork( _nx_motion_update.bindenv(this) );

    m_loop_exit   = false;
    m_loop_result = 0;

    while (!m_loop_exit) {
      m_child_result = 0;
      this[ "_exec_" + m_itemKey ]();
//print("\n m_tab_itemKey[m_tab] ");print(m_child_result);print("\n");

      if (m_child_result == OptionResult.TAB_L) {
        update_tab(-1);
      } else if (m_child_result == OptionResult.TAB_R) {
        update_tab(1);
      } else if (m_child_result == OptionResult.EXIT) {
        m_loop_exit = true;
        m_loop_result = 0;
      } else {
        m_loop_exit = true;
        m_loop_result = m_child_result;
      }

      wait(0); // 1フレーム休む
    }

    ::setItemKey("pause_option", m_itemKey);

    m_nx_motion_update = false;
    wait(0); // 1フレーム休む
    _motion_thread = null;

    return m_loop_result;
  }

  function update_tab(_move = 0) {
    if (_move != 0) {
      if (_move < 0) _move = -1;
      if (_move > 0) _move = 1;

      m_tab = (m_tab+c_tab_num + _move) % c_tab_num;
//セッティング無効、ガジェット無効判定
      if ((m_tab == 0 && ( !::util_is_use_gamesettings() || m_play_replay || !m_is_normal_mode )) ||
          (m_tab == 3 && !util_get_gadget_use()) )
        m_tab = (m_tab+c_tab_num + _move) % c_tab_num;

      m_itemKey = m_tab_itemKey[m_tab];
    }

    foreach (i,val in m_tab_motion_layer) {
      local _motion = m_motion.getLayerMotion(val);
      if (_motion) {
        _motion.setVariable("select", (i == m_tab) ? 0 : 1);
      }
    }
  }
};

