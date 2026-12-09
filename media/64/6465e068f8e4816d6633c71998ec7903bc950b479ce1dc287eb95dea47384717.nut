//----------------------------------------------------------------------
// ビジュアルギャラリー
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_mode_manual_motion <- ResourceCache();

function mode_manual()
{
  local menu = ModeManual();
  menu.init();
  return menu.exec();
}

//const MANUAL_NUM = 16;//マニュアル枚数
const MANUAL_NUM = 21;//マニュアル枚数


const SCALE_DEFAULT = -80.0;


// --
class ModeManual {
  rsc = null;
  layer = null;
  m_input = null;
//  m_config = null;

//  m_motion = null;
  m_motion_view_mode = null;

  m_motion_visual_id = null;

//TIPS用操作表示モーション
//  m_motion_tips_control = null;

  m_x = 0.0;
  m_y = 0.0;
  m_scale = SCALE_DEFAULT;
  m_move = 1;

  m_scr = null;

  m_visual_num = null;
//  m_tips_num = 37;
  m_tips_num = 0;

  constructor( _layerFolder = null, _input = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );
    m_input = _input ? _input : ::g_input;

    m_visual_num = MANUAL_NUM;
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
    layer.priority = PRIORITY_WIPE_LAYER + 1;
    layer.visible = true;
  }

/*
  function load_tips(_i) {
    local _file_table = [1,1,1,1,1,1, 2,2,2,2,2,2, 3,3,3,3,3,3, 4,4,4,4,4,4,4, 5,5,5,5,5,5, 6,6,6,6,6,6];
    local _motion_path_visual = conv_path(format("motion/title_tips%02d.psb",_file_table[_i]));
    s_rsc_mode_manual_motion.init(_motion_path_visual);
    m_motion_visual_id = layer.registerMotionResource( s_rsc_mode_manual_motion.get(_motion_path_visual) ); // レイヤにモーションリソースを登録

    m_motion_view_mode = Motion(layer);
    m_motion_view_mode.visible = false;

    m_motion_view_mode.chara = format("tips%02d",_i + 1);
    m_motion_view_mode.play("stand", 0);

    m_motion_view_mode.setPriority(300);
    m_motion_view_mode.progress(1);//モーションレイヤーの取得に必要

    m_motion_tips_control = Motion(layer);
    m_motion_tips_control.visible = true;
    m_motion_tips_control.chara = "view_mode_hidden";
    m_motion_tips_control.play("stand", 0);
    m_motion_tips_control.setPriority(300);
    m_motion_tips_control.setVariable("control_type",1);
  }
*/

  function load_visual(_i)
  {
    if (m_motion_visual_id) {
      m_motion_view_mode = null;
      layer.unregisterMotionResource( m_motion_visual_id ); // レイヤからモーションリソース解放
    }

//    m_motion_tips_control = null;

/*
    if (_i > m_visual_num) {
      load_tips(_i - m_visual_num - 1);
      return;
    }
*/

    local _motion_path_visual = conv_path(format("motion/title_ui_manual_page_%02d.psb",_i));

    s_rsc_mode_manual_motion.init(_motion_path_visual);
    m_motion_visual_id = layer.registerMotionResource( s_rsc_mode_manual_motion.get(_motion_path_visual) ); // レイヤにモーションリソースを登録

    m_motion_view_mode = Motion(layer);
    m_motion_view_mode.visible = false;
    m_motion_view_mode.chara = "ViewerMode";
    m_motion_view_mode.play("stand", 0);
    m_motion_view_mode.setVariable("visual_pos_lr",m_x);
    m_motion_view_mode.setVariable("visual_pos_ud",m_y);
    m_motion_view_mode.setVariable("visual_size",m_scale);
    m_motion_view_mode.setPriority(300);
    m_motion_view_mode.progress(1);//モーションレイヤーの取得に必要

    m_motion_view_mode.setVariable("setting",m_scr+1);
    m_motion_view_mode.setVariable("sankaku", (m_scr == 0) ? 1 : ((m_scr == m_visual_num - 1) ? 3 : 2 ));

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion_view_mode.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }
  }

  function init()
  {
/*
    local _config_path = conv_path(CONFIG_MODE_VISUAL_GALLERY_PATH);
    // 必要なリソースをロード
    rsc = Resource();
    rsc.load(_config_path);
    while (rsc.loading) wait(0);
    m_config = copy_PSBValue( rsc.find(_config_path).root );
*/

    local _motion_path = conv_path("motion/title_ui_game_manual.psb");
    s_rsc_mode_manual_motion.init(_motion_path);
    layer.registerMotionResource( s_rsc_mode_manual_motion.get(_motion_path) ); // レイヤにモーションリソースを登録

    _motion_path = conv_path("motion/title_ui_game_manual_button.psb");
    s_rsc_mode_manual_motion.init(_motion_path);
    layer.registerMotionResource( s_rsc_mode_manual_motion.get(_motion_path) ); // レイヤにモーションリソースを登録

    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    m_x = 0.0;
    m_y = 0.0;
    m_scale = SCALE_DEFAULT;
    m_move = 10;

    m_scr = 0;
    load_visual(m_scr+1);
  }

  function exec()
  {
//    ::g_wipe.open(true, 1, 255, 2.0);

    viewer_mode();

//    ::g_wipe.close(true, 1);

    return 0;
  }

  function viewer_mode()
  {
    local _exit = false;
    m_motion_view_mode.visible = true;

    m_motion_view_mode.setVariable("visual_pos_lr",m_x);
    m_motion_view_mode.setVariable("visual_pos_ud",m_y);
    m_motion_view_mode.setVariable("visual_size",m_scale);

    m_motion_view_mode.setVariable("setting",m_scr+1);

    local _first = true;

    while(!_exit) {
      if (_first == true) {
        _first = false;
        _exit = _exec_window_hide();
        if (_exit) break;
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
        break;
      }

      if (m_scr < m_visual_num) {
        if (m_input.keyPressed(KEY.Y)) {
          ::g_menu_sound.on_decide();
          _exit = _exec_window_hide();
          if (_exit) break;
        } else if (m_input.key(KEY.R) ||
            (System.getSpec() == "nx" && m_input.key(KEY.R3)) ) {
          if (m_scale > -1000) {
            m_scale -= 20.0;
            m_motion_view_mode.setVariable("visual_size",m_scale);
          }
        } else if (m_input.key(KEY.L) ||
            (System.getSpec() == "nx" && m_input.key(KEY.L3)) ) {
          if (m_scale < 1000) {
            m_scale += 20.0;
            m_motion_view_mode.setVariable("visual_size",m_scale);
          }
        } else if (m_input.keyPressed(KEY.X)) {
          ::g_menu_sound.on_decide();

          m_x = 0.0;
          m_motion_view_mode.setVariable("visual_pos_lr",m_x);
          m_y = 0.0;
          m_motion_view_mode.setVariable("visual_pos_ud",m_y);
          m_scale = SCALE_DEFAULT;
          m_motion_view_mode.setVariable("visual_size",m_scale);
        }
      }

      if (m_input.key(KEY.A) && m_scr < m_visual_num) {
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
          }
        }
        if (m_input.keyPressed(KEY.RIGHT)) {
          if (m_scr < m_visual_num + m_tips_num - 1) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_scr += 1;
            load_visual(m_scr+1);
            m_motion_view_mode.visible = true;
          }
        }
      }

      ::util_update_button_motion( m_motion_view_mode );
      wait(0);
    }

    m_motion_view_mode.visible = false;
  }

  function _exec_window_hide() {
    m_motion_view_mode.setVariable("window_hidden",1);
    local _hide_exit = false;
    local _exit = false;

    wait();
        while(!_hide_exit) {
          if (m_input.keyPressed(KEY.B)) {
            ::g_menu_sound.on_back();  // SE再生
            _hide_exit = true;
            _exit = true;
          } else if (m_input.keyPressed(KEY.Y)) {
            if (m_scr < m_visual_num) {
              ::g_menu_sound.on_decide();
              _hide_exit = true;
            }
          } else if (m_input.keyPressed(KEY.LEFT)) {
            if (m_scr > 0) {
              ::g_menu_sound.on_move_cursor();// SE再生
              m_scr -= 1;
              load_visual(m_scr+1);
              m_motion_view_mode.setVariable("window_hidden",1);
              m_motion_view_mode.visible = true;
            }
          } else if (m_input.keyPressed(KEY.RIGHT)) {
            if (m_scr < m_visual_num + m_tips_num - 1) {
              ::g_menu_sound.on_move_cursor();// SE再生
              m_scr += 1;
              load_visual(m_scr+1);
              m_motion_view_mode.setVariable("window_hidden",1);
              m_motion_view_mode.visible = true;
            }
          }

          ::util_update_button_motion( m_motion_view_mode );
          wait();
        }
        m_motion_view_mode.setVariable("window_hidden",0);

    return _exit;
  }
};

