//----------------------------------------------------------------------
// ビジュアルギャラリー
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_mode_visual_gallery_motion <- ResourceCache();

function mode_visual_gallery()
{
  local menu = VisualGallery();
  menu.init();
  return menu.exec();
}

const VISUAL_NUM = 7;//デフォルトとしてセットされている、title_prof記述すること
const SCALE_DEFAULT = -80.0;


// --
class VisualGallery {
  rsc = null;
  layer = null;
  m_input = null;
  m_config = null;

  m_motion = null;
  m_motion_bg = null;
  m_motion_view_mode = null;
  m_motion_visual = null;

//リソースのID
  m_motion_visual_id = null;

  m_x = 0.0;
  m_y = 0.0;
  m_scale = SCALE_DEFAULT;
  m_move = 1;

  m_scr = null;

  m_visual_num = null;

  m_motion_divide = null;

  constructor( _layerFolder = null, _input = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );
    m_input = _input ? _input : ::g_input;

    m_visual_num = VISUAL_NUM;
    local title_prof = get_current_title_prof();
    if ("visual_gallery_visual_num" in  title_prof) {
      m_visual_num = title_prof.visual_gallery_visual_num;
    }

    m_motion_divide = false;
    if ("visual_gallery_motion_devide" in  title_prof) {
      m_motion_divide = true;
    }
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



  function load_visual(_i)
  {

    if (m_motion_visual_id) {
      m_motion_view_mode = null;
      m_motion_visual = null;

      if (m_motion_divide) {
        foreach(_id in m_motion_visual_id)
          layer.unregisterMotionResource( _id ); // レイヤからモーションリソース解放
      } else {
        layer.unregisterMotionResource( m_motion_visual_id ); // レイヤからモーションリソース解放
      }
    }

    if (m_motion_divide) {
      m_motion_visual_id = [];

      local _motion_path_visual = conv_path(format("motion/title_ui_materials_visual_%02d.psb",_i));
      s_rsc_mode_visual_gallery_motion.init(_motion_path_visual);
      m_motion_visual_id.append(layer.registerMotionResource( s_rsc_mode_visual_gallery_motion.get(_motion_path_visual) ) ); // レイヤにモーションリソースを登録

      for(local j=0;j<4;j++) {
        local _index = _i;
//エスプ専用
        if ((_i == 5 && j != 1) || (_i == 7 && j != 0)) _index--;
        _motion_path_visual = conv_path(format("motion/title_ui_materials_visual_%02d-%1d.psb",_index,j+1));
        s_rsc_mode_visual_gallery_motion.init(_motion_path_visual);
        m_motion_visual_id.append(layer.registerMotionResource( s_rsc_mode_visual_gallery_motion.get(_motion_path_visual) ) ); // レイヤにモーションリソースを登録
      }
    } else {
      local _motion_path_visual = conv_path(format("motion/title_ui_materials_visual_%02d.psb",_i));
      s_rsc_mode_visual_gallery_motion.init(_motion_path_visual);
      m_motion_visual_id = layer.registerMotionResource( s_rsc_mode_visual_gallery_motion.get(_motion_path_visual) ); // レイヤにモーションリソースを登録
    }

    // モーションを作成
    m_motion_visual = Motion(layer);
    m_motion_visual.visible = true;
    m_motion_visual.chara = "visual_01";
    m_motion_visual.play("stand", 0);
    m_motion_visual.setZoom(0.35,0.35);
    if (System.getSpec() == "nx")
      m_motion_visual.setPriority(0);
    else
      m_motion_visual.setPriority(200);

    m_motion_view_mode = Motion(layer);
    m_motion_view_mode.visible = false;
    m_motion_view_mode.chara = m_config.motion_view_mode_chara;
    m_motion_view_mode.play(m_config.motion_view_mode_play, 0);
    m_motion_view_mode.setVariable("visual_pos_lr",m_x);
    m_motion_view_mode.setVariable("visual_pos_ud",m_y);
    m_motion_view_mode.setVariable("visual_size",m_scale);
    if (System.getSpec() == "nx")
      m_motion_view_mode.setPriority(0);
    else
      m_motion_view_mode.setPriority(300);

    m_motion_view_mode.progress(1);//モーションレイヤーの取得に必要

    m_motion_view_mode.setVariable("setting",m_scr+1);
    m_motion_view_mode.setVariable("sankaku", (m_scr == 0) ? 1 : ((m_scr == m_visual_num - 1) ? 3 : 2 ));

//ナンバーの表示
    index_set_variable(m_motion_view_mode);

    m_motion.setVariable("setting",m_scr+1);
    m_motion.setVariable("sankaku", (m_scr == 0) ? 1 : ((m_scr == m_visual_num - 1) ? 3 : 2 ));

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_view_mode.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }

//ナンバーの表示
    index_set_variable(m_motion);
  }

  function index_set_variable(_motion_v) {
    local _motion = _motion_v.getLayerMotion("num_xx_x0");
    if (_motion) {
      _motion.setVariable("num", m_visual_num % 10);
    }
    _motion = _motion_v.getLayerMotion("num_xx_0x");
    if (_motion) {
      _motion.setVariable("num", (m_visual_num / 10) % 10);
    }
    _motion = _motion_v.getLayerMotion("num_x0_xx");
    if (_motion) {
      _motion.setVariable("num", (m_scr+1) % 10 );
    }
    _motion = _motion_v.getLayerMotion("num_0x_xx");
    if (_motion) {
      _motion.setVariable("num", ((m_scr+1) / 10) % 10 );
    }
  }

  function init()
  {
    local _config_path = conv_path(CONFIG_MODE_VISUAL_GALLERY_PATH);
    // 必要なリソースをロード
    rsc = Resource();
    rsc.load(_config_path);
    while (rsc.loading) wait(0);
    m_config = copy_PSBValue( rsc.find(_config_path).root );

    local _motion_path = conv_path(m_config.motion_path);
    s_rsc_mode_visual_gallery_motion.init(_motion_path);
    layer.registerMotionResource( s_rsc_mode_visual_gallery_motion.get(_motion_path) ); // レイヤにモーションリソースを登録
    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    m_x = 0.0;
    m_y = 0.0;
    m_scale = SCALE_DEFAULT;
    m_move = 10;

    // モーションを作成
    m_motion_bg = Motion(layer);
    m_motion_bg.visible = true;
    m_motion_bg.chara = m_config.motion_bg_chara;
    m_motion_bg.play(m_config.motion_bg_play, 0);
    if (System.getSpec() == "nx")
      m_motion_bg.setPriority(0);
    else
      m_motion_bg.setPriority(10);

    m_motion = Motion(layer);
    m_motion.visible = true;
    m_motion.chara = m_config.motion_chara;
    m_motion.play(m_config.motion_play, 0);
    if (System.getSpec() == "nx")
      m_motion.setPriority(0);
    else
      m_motion.setPriority(210);
    m_motion.progress(1);//モーションレイヤーの取得に必要

//m_motion_view_mode_hiddenはなくしてm_motion_view_modeの変数制御だけにしました

    m_scr = 0;
    m_motion.setVariable("setting",m_scr+1);
    load_visual(m_scr+1);
  }

  function exec()
  {
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();
        viewer_mode();
      }
      if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      }

      if (m_input.keyPressed(KEY.LEFT)) {
        if (m_scr > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生

          m_scr -= 1;
          load_visual(m_scr+1);
        }
      }
      if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_scr < m_visual_num - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生

          m_scr += 1;
          load_visual(m_scr+1);
        }
      }

      system_wait();
    }

    return 0;
  }

  function viewer_mode()
  {
    local _exit = false;
    m_motion.visible = false;
    m_motion_visual.visible = false;
    m_motion_view_mode.visible = true;

    m_motion_view_mode.setVariable("visual_pos_lr",m_x);
    m_motion_view_mode.setVariable("visual_pos_ud",m_y);
    m_motion_view_mode.setVariable("visual_size",m_scale);

    m_motion_view_mode.setVariable("setting",m_scr+1);

    while(!_exit) {
      if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      }

      if (m_input.key(KEY.A)) {
        if (m_input.key(KEY.UP)) {
          if (m_y > -1000) {
            m_y -= m_move;
            m_motion_view_mode.setVariable("visual_pos_ud",m_y);
          }
        } else if (m_input.key(KEY.DOWN)) {
          if (m_y < 1000) {
            m_y += m_move;
            m_motion_view_mode.setVariable("visual_pos_ud",m_y);
          }
        } else if (m_input.key(KEY.LEFT)) {
          if (m_x > -1000) {
            m_x -= m_move;
            m_motion_view_mode.setVariable("visual_pos_lr",m_x);
          }
        } else if (m_input.key(KEY.RIGHT)) {
          if (m_x < 1000) {
            m_x += m_move;
            m_motion_view_mode.setVariable("visual_pos_lr",m_x);
          }
        }
      } else {
        if (m_input.keyPressed(KEY.LEFT)) {
          if (m_scr > 0) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_scr -= 1;
            load_visual(m_scr+1);
            m_motion_view_mode.visible = true;
            m_motion_visual.visible = false;
          }
        }
        if (m_input.keyPressed(KEY.RIGHT)) {
          if (m_scr < m_visual_num - 1) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_scr += 1;
            load_visual(m_scr+1);
            m_motion_view_mode.visible = true;
            m_motion_visual.visible = false;
          }
        }
      }

      if (m_input.key(KEY.R) || (System.getSpec() == "nx" && m_input.key(KEY.R3)) ) {
        if (m_scale > -1000) {
          m_scale -= 20.0;
          m_motion_view_mode.setVariable("visual_size",m_scale);
        }
      }
      if (m_input.key(KEY.L) || (System.getSpec() == "nx" && m_input.key(KEY.L3)) ) {
        if (m_scale < 1000) {
          m_scale += 20.0;
          m_motion_view_mode.setVariable("visual_size",m_scale);
        }
      }

      if (m_input.keyPressed(KEY.Y)) {
        m_motion_view_mode.setVariable("window_hidden",1);
        local _hide_exit = false;

        ::g_menu_sound.on_decide();

        system_wait();
        while(!_hide_exit) {
          if (m_input.keyPressed(KEY.B)) {
            ::g_menu_sound.on_back();  // SE再生
            _hide_exit = true;
            _exit = true;
          } else if (m_input.keyPressed(KEY.Y)) {
            ::g_menu_sound.on_decide();
            _hide_exit = true;
          }

          system_wait();
        }
        m_motion_view_mode.setVariable("window_hidden",0);
      }

      if (m_input.keyPressed(KEY.X)) {
        ::g_menu_sound.on_decide();

        m_x = 0.0;
        m_motion_view_mode.setVariable("visual_pos_lr",m_x);
        m_y = 0.0;
        m_motion_view_mode.setVariable("visual_pos_ud",m_y);
        m_scale = SCALE_DEFAULT;
        m_motion_view_mode.setVariable("visual_size",m_scale);
      }

      system_wait();
    }

    m_motion.visible = true;
    m_motion_visual.visible = true;
    m_motion_view_mode.visible = false;
  }

  function system_wait() {
    ::util_update_button_motion( m_motion );
    ::util_update_button_motion( m_motion_view_mode );
    wait();
  }
};

