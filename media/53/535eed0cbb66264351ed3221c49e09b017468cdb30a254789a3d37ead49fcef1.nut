//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------

const SETTING_GAME_ITEMKEY_GAME_VERSION = "GameRegion";

function setting_game_debug(_info_frame, _from_pause_menu = false)
{
  local menu = SettingGameDebug(::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// --

class SettingGameDebug extends MenuSettingBase {
  m_from_pause_menu = null;
  m_param_org = null;
  m_regionTag_org = null;
  
  constructor(_session, _info_frame = null, _from_pause_menu = false) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_game_debug");

    this.init_param(m_itemKey, CONFIG_TITLE_SETTING_GAME_DEBUG_PATH);
    m_param_org = copy_PSBValue(m_param);
    m_regionTag_org = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_game_regionTag();
    this._init_param();
    this._init_index_from_systemdata();

//    m_menu_frame.set_motion_menu(m_param["motion_path"],m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
  }

  function mainloop_begin() {
    this.open();

    this._set_systemdata();
  }
  
  function mainloop_end() {
    local affect_change = false;
    local exec_reset = false;
    if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).is_change() || 
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).is_change() ) {
      affect_change = true;
////ひとまずリセットしない      のを解除
      exec_reset = true;
      if ( exec_reset && m_from_pause_menu && !confirm_dialog("NoticeMsg__GAME_RESET_BECAUSE_OF_SETTING_CHANGE") ) {
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_game_regionTag( m_regionTag_org );
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).rollback();
        affect_change = false;
      }
    }
    if (affect_change) {
      // 設定変更を完了する
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);
      if ( exec_reset ) {
        request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
        m_loop_result = "reset"; // XXX
      }
    }

    this.close();
    setItemKey("setting_game_debug", m_itemKey);
  }


  function mainloop_exec_custom() {
    switch (m_itemKey) {
    case SETTING_ITEMKEY_TO_DEFAULT:
      if (confirm_dialog("NoticeMsg__SETTINGS_RESET")) {
        this._all_reset();

        result_dialog("NoticeMsg__RES_SETTINGS_RESET");
      }
      break;
/*
    case "SystemSetting":
printf("\nSystemSetting\n\n");
      this.close();
      ::util_load_script( conv_path(SCRIPT_SETTING_SYSTEM_SETTING_PATH) );
      m_child_result = ::setting_system_setting();
      this.open();
      break;
    case "GameSetting":
printf("\nGameSetting\n\n");
      this.close();
      ::util_load_script( conv_path(SCRIPT_SETTING_GAME_SETTING_PATH) );
      m_child_result = ::setting_game_setting();
      this.open();
      break;
*/
    default: // 設定項目
      m_menu_frame.backup();
      this._set_systemdata();
      break;
    }
    return true;
  }

  // --

  function _init_param() {
    if (SETTING_GAME_ITEMKEY_GAME_VERSION in m_param) 
      add_subitem_format__game_regionTag(m_param[SETTING_GAME_ITEMKEY_GAME_VERSION].subitem);
  }
  
  function _init_index_from_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case SETTING_ITEMKEY_PRESET_TYPE:
          setting_subitem_set_value(m_param[itemKey]["subitem"], ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_preset_type());
          break;

        case SETTING_ITEMKEY_TO_DEFAULT:
        case SETTING_ITEMKEY_EXIT:

        case "SystemSetting":
        case "GameSetting":

          break;

        case SETTING_GAME_ITEMKEY_GAME_VERSION:
          foreach (i, val in m_param[SETTING_GAME_ITEMKEY_GAME_VERSION].subitem.regionTags) {
            if ( val == ::g_systemdata.get_data_setting_etc__game_regionTag() ) {
              m_param[SETTING_GAME_ITEMKEY_GAME_VERSION].subitem.index = i;
              break;
            }
          }
          break;

        case "MasterVolume":
          m_param["MasterVolume"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_volume_master();
          break;

        default:
          if (null != itemKey) {
            local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(itemKey);
            if (0 <= sub_index) {
              setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
            }
          }
          break;
        }
      }
    }
  }

  function _set_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case SETTING_ITEMKEY_PRESET_TYPE:
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_preset_type( value );
          break;

        case SETTING_ITEMKEY_TO_DEFAULT:
        case SETTING_ITEMKEY_EXIT:

        case "SystemSetting":
        case "GameSetting":

          break;

        case SETTING_GAME_ITEMKEY_GAME_VERSION:
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_game_regionTag( m_param[SETTING_GAME_ITEMKEY_GAME_VERSION].subitem.regionTags[ value ] );
          break;

        case "GameMode":
//GameModeもsetting_gameに記録します
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey, value );

//          m_menu_frame.m_motion.setVariable("game_mode_preset",value);
          break;

        case "MasterVolume":
//        m_menu_frame.backup();
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_volume_master( value );
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).update_system();	// 反映

          break;

        default:
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey, value );

//          local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no-4));
//          if (_motion) _motion.setVariable("setting",m_param[itemKey].motion_offset + value);
          break;
        }
      }
    }
  }
   
  function _all_reset() {
    // 設定リセット
    if (SETTING_GAME_ITEMKEY_GAME_VERSION in m_param) 
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_game_regionTag( get_default_game_regionTag() );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).reset_only_current();
    this._init_index_from_systemdata();
    if ( SETTING_ITEMKEY_PRESET_TYPE in m_param ) {
      m_param[SETTING_ITEMKEY_PRESET_TYPE].subitem.index = m_param_org[SETTING_ITEMKEY_PRESET_TYPE].subitem.index; // プリセットだけは定義の初期値で上書き
    }
    m_menu_frame.reset();

    this._set_systemdata();
  }

};
