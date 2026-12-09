//----------------------------------------------------------------------
// M2ガジェット ～ ロゴ表示
//----------------------------------------------------------------------

class GadgetCorpLogo extends TitleGadget {
  m_parent   = null;
  m_layer    = null;
  m_emu_task = null;
  m_mot_demo = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
    m_layer    = _layer;
    m_emu_task = _emu_task;
  }

  function init(_gadget) {
    m_mot_demo = [];

    foreach (i, data in m_parent.m_gadget_data) {
      if (m_parent.is_attr(data.attr, "LOGO")) m_mot_demo.append(data.motion);
    }

    foreach (i, motion in m_mot_demo) {
      motion.visible = false;
    }
  }

  function exec(_gadget, _f = false) {
  }

  function gadgetOnOff(_f) {
    if (m_mot_demo && m_mot_demo.len() > 0 && _f != m_parent.m_logo_disp) {
      if (_f) m_parent.allSetOpacity(0);  // 社名ロゴを出す場合はほかのガジェットは消す
      local _num = 5;
      local _gm = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
      local _wp_gm_table = [ 1, 2, 0, 3 ];
      foreach (i, motion in m_mot_demo) {
        motion.visible = _f;
        motion.opacity = _f ? 255 : 0;
        motion.pause(_f ? false : true);
      }
      if (!_f) _num = _wp_gm_table[_gm]; 
      ::g_wallpaper.set_mode(_num);
      m_layer.visible = _f;
      m_parent.m_logo_disp = _f;
    }
  }
}

