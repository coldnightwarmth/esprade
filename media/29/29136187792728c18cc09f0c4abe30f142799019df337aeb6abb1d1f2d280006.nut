//----------------------------------------------------------------------
// M2ガジェット ～ デモ中インストカード表示
//----------------------------------------------------------------------

class GadgetDemo extends TitleGadget {
  m_parent   = null;
//  m_mot_demo = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
  }

  function init(_gadget) {
//m_mot_demo がリークというか、縦に切り替えても存在（縦画面にインストガジェットがないためinitが呼ばれない）

    local m_mot_demo = [];

    foreach (i, data in m_parent.m_gadget_data) {
      if (m_parent.is_attr(data.attr, "DEMO")) m_mot_demo.append(data.motion);
    }

    foreach (i, motion in m_mot_demo) {
      motion.setVariable("wp_change", i % 2);//左右のインスト
      motion.visible = false;
    }
  }

  function exec(_gadget, _f = false) {
  }
}

