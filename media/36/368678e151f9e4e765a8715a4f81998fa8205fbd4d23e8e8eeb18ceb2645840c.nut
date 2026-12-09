//----------------------------------------------------------------------
// M2ガジェット ～ エンディング（スタッフクレジット）
//----------------------------------------------------------------------

const FADE_WAIT = 30;   // モーションエディターで調べたフレーム数

class GadgetEnding extends TitleGadget {
  m_parent     = null;
  m_layer      = null;
  m_emu_task   = null;
  m_mot_ending = null;
  m_name_anime = null;
  m_disp_mode  = null;
  m_fade_mode  = null;
  m_fade_wait  = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   //親子で相互参照するとデストラクトされなくなるので、弱参照にします
    m_layer    = _layer.weakref();
    m_emu_task = _emu_task.weakref();
  }

  function init(_gadget) {
    m_mot_ending = [];
    m_name_anime = null;
    m_disp_mode  = 1;     // デフォルトはドットバイドット
    m_fade_mode  = -1;    // 初回再生させるために-1を入れておく
    m_fade_wait  = 0;

    foreach (i, data in m_parent.m_gadget_data) {
      if (m_parent.is_attr(data.attr, "ENDING") == true) {
//弱参照にします
        m_mot_ending.append((data.motion).weakref());
        m_name_anime = data.anime;
      }
    }

    foreach (i, motion in m_mot_ending) {
      motion.visible = false;
    }
    gadgetOnOff(false);
  }

  function exec(_gadget, _f = false) {
    if (m_fade_wait > 0) {
      m_fade_wait--;
      if (m_fade_wait <= 0) {
        if (m_fade_mode == 1) gadgetOnOff(false);
      }
    }
//リプレイ再生でエラーらしい、ひとまずnullチェック
    if (m_layer != null && m_layer.visible == true) {
      if (m_parent.is_vertical_gadget() == true) {
        if (m_parent.m_ending_disp == true) {
          m_parent.m_title_ctrl.set_gadget_mode_demo();
          m_parent.m_title_ctrl.updateSceneGadget();
        }
        _gadgetOff();
      }
    }
  }

  function gadgetOnOff(_f) {
    if (m_parent.is_vertical_gadget() == true) return;
    if (m_mot_ending != null && m_mot_ending.len() > 0 && _f != m_parent.m_ending_disp) {
      if (_f == true) {
        m_parent.allSetOpacity(0);  // オープニングを出す場合は他のガジェットは消す
        _gadgetOn();
      } else {
        _gadgetOff();
      }
    }
  }

  function gadgetPause(_f = true) {
    if (m_parent.is_vertical_gadget() == true) return;
    foreach (i, motion in m_mot_ending) {
      motion.pause(_f);
    }
  }

  function gadgetSetFade(_f) {
    if (m_parent.is_vertical_gadget() == true) return;
    if (m_fade_mode == _f) return;
    if (m_mot_ending.len() > 0) {
      foreach (i, motion in m_mot_ending) {
        motion.stop();
        motion.progress(1);
        motion.play(m_name_anime, 1);
        motion.setVariable("display_method", _f);
      }
      m_fade_mode = _f;
      m_fade_wait = FADE_WAIT;
    }
  }

  function _gadgetOn() {
    foreach (motion in m_mot_ending) {
      motion.pause(false);
      motion.progress(1);
      motion.visible = true;
      motion.opacity = 255;
      if (m_name_anime != null) motion.play(m_name_anime, 1);
      motion.setVariable("display_method", 0);
    }
    if (m_layer) m_layer.visible = true;
    m_parent.m_ending_disp = true;

    if (null != ::g_menu_bg) ::g_menu_bg.setVisible(false);
  }

  function _gadgetOff() {
    foreach (motion in m_mot_ending) {
      motion.visible = false;
      motion.opacity = 0;
      if (m_name_anime != null) motion.play(m_name_anime, 1);
      motion.setVariable("display_method", 1);
      motion.progress(1);
      motion.pause(true);
    }
    if (m_layer) m_layer.visible = false;
    m_parent.m_ending_disp = false;

    if (null != ::g_menu_bg) ::g_menu_bg.setVisible(true);
  }
}


//キャラセレガジェット
class GadgetCharaSel extends TitleGadget {
  m_parent   = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
  }

  function init(_gadget) {
  }

  function exec(_gadget, _f = false) {
    local _title_control = ::g_emu_task.getStandaloneControl();

    if (m_parent.is_vertical_gadget() == true || _title_control.isNormalStyle() == false) return;
    local _select = false;
    if (_title_control.isNormalStyle() && _title_control.getSceneDetail() == SCENEDETAIL_PLAYER_SELECT)_select = true;
//    if (::g_emu_task.replayMode == "play") _select = false;
    if (_select == false) return;

    _gadget.motion.setVariable("chasel_flow", 1);

//1P2Pの表示 たぶん1PONLY時 EXRAM_EXP_2P_TYPE は -1 
    local _motion = _gadget.motion.getLayerMotion("1p_pic");
    if (_motion) _motion.setVariable("chasel_cha",1 + ::g_emu_task.getRamValue(32, EXRAM_EXP_1P_TYPE));
    _motion = _gadget.motion.getLayerMotion("2p_pic");
    if (_motion) _motion.setVariable("chasel_cha",1 + ::g_emu_task.getRamValue(32, EXRAM_EXP_2P_TYPE));
  }
}

