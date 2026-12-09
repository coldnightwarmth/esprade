//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_room_test()
{
  local menu = ModeRoomTest();
  return menu.exec();
}

// --

class ModeRoomTest extends MenuSettingBase {
  constructor() {
    MenuSettingBase.constructor( null, null, false);
  }

  function init() {
    this.init_param(m_itemKey, "config/title_mode_room_test.psb");
/*
//前回設定値をセットするようにしました
    setting_subitem_set_value(m_param["ModeSelect"]["subitem"], ::getItemKey("mode_stage_select_m"));
    setting_subitem_set_value(m_param["CharaSelect"]["subitem"], ::getItemKey("mode_stage_select_c"));
    setting_subitem_set_value(m_param["StageSelect"]["subitem"], ::getItemKey("mode_stage_select"));
*/
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
/*
    setItemKey("mode_stage_select_m", m_menu_frame.get_current_subitem_value("ModeSelect"));
    setItemKey("mode_stage_select_c", m_menu_frame.get_current_subitem_value("CharaSelect"));
    setItemKey("mode_stage_select", m_menu_frame.get_current_subitem_value("StageSelect"));
*/
  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {
    default: // 設定項目
      if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
        onDECIDE();
      }
      break;
    }
    return true;
  }

  function onDECIDE() {

    local _value = m_menu_frame.get_current_subitem_value(m_itemKey) + 1;

    switch (m_itemKey) {
    case "Furniture":
      _value += 0;
      break;
    case "Frame":
      _value += 100;
      break;
    case "Floor":
      _value += 200;
      break;
    case "Wall":
      _value += 300;
      break;
    case "WallFront":
      _value += 400;
      break;
    case "WallSide":
      _value += 500;
      break;
    case "Celling":
      _value += 600;
      break;

    }

    m_loop_result = _value;
  }

};
