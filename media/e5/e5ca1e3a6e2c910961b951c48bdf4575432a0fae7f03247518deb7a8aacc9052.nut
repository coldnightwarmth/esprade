//----------------------------------------------------------------------
// M2ガジェット ～ 壁紙表示
//----------------------------------------------------------------------

class GadgetWallpaper extends TitleGadget {
  m_parent   = null;
  m_layer    = null;
  m_emu_task = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
    m_layer    = _layer;
    m_emu_task = _emu_task;
  }

  function init(_gadget) {
    if (m_parent.m_preset == GADGET_PRESET_05) {
      m_parent.m_gadget_data[1].motion.setVariable("wp_change", 0);
      m_parent.m_gadget_data[2].motion.setVariable("wp_change", 1);
    }
    if (m_parent.m_preset == GADGET_PRESET_06) {
      m_parent.m_gadget_data[1].motion.setVariable("wp_change", 4);
      m_parent.m_gadget_data[2].motion.setVariable("wp_change", 5);
    }
    if (m_parent.m_preset == GADGET_PRESET_07) {
      m_parent.m_gadget_data[1].motion.setVariable("wp_change", 2);
      m_parent.m_gadget_data[2].motion.setVariable("wp_change", 3);
    }
  }

  function exec(_gadget, _f = false) {
  }
}

