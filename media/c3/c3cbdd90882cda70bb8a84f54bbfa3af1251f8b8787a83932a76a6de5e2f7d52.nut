//----------------------------------------------------------------------
// ガジェット設定
//----------------------------------------------------------------------

function setting_system_setting(_info_frame = null, _from_pause_menu = false)
{
  local menu = SettingSystemSetting(::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// --

class SettingSystemSetting extends MenuSettingBase {
  m_cursor_move_count = null;

  constructor(_session, _info_frame = null, _from_pause_menu = false) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_system_setting"); //utils.nut 名称からキーを検索、カーソル位置の記憶っぽい

    this.init_param(m_itemKey, CONFIG_TITLE_SETTING_SYSTEM_SETTING_PATH);
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.m_cursor_offset = 1;
    this._init_index_from_systemdata();
    m_cursor_move_count = 0;
  }

  function mainloop_begin() {
    this.open();

    on_move_cursor();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("setting_system_setting", m_itemKey);

// 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SYSTEM_SETTING);
  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {

    default: // 設定項目
      m_menu_frame.backup();
      this._set_systemdata();
      break;
    }
    return true;
  }
  
  function _init_index_from_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        local value = -1;
        switch ( itemKey ) {
        case "OverDrive":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(itemKey);
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "RankingAuto":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_ranking_auto();
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "ReplayAuto":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_replay_auto();
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "PlaySide":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_play_side();
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        }
        if (0 <= value) {
          local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no+1));
          if (_motion) {
            _motion.setVariable("setting",m_param[itemKey].motion_offset + value);
            local itemnum = m_param[itemKey].subitem.form.len();
            _motion.setVariable("sankaku",(value == 0) ? 1 : ((value == itemnum-1) ? 3 : 2) );
          }

          _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_font",no+1));
          if (_motion) {
            if ("motion_koumoku" in m_param[itemKey]) 
              _motion.setVariable("koumoku",m_param[itemKey].motion_koumoku);
          }
        }
      }
    }
  }

  function _set_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        local value = m_menu_frame.get_current_subitem_value(itemKey);
        switch ( itemKey ) {
        case "OverDrive":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey, value );
          break;
        case "RankingAuto":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).set_ranking_auto( value );
          break;
        case "ReplayAuto":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).set_replay_auto( value );
          break;
        case "PlaySide":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).set_play_side( value );
          break;
        }

        local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no+1));
        if (_motion) {
          _motion.setVariable("setting",m_param[itemKey].motion_offset + value);
          local itemnum = m_param[itemKey].subitem.form.len();
          _motion.setVariable("sankaku",(value == 0) ? 1 : ((value == itemnum-1) ? 3 : 2) );
        }

        _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_font",no+1));
        if (_motion) {
          if ("motion_koumoku" in m_param[itemKey]) 
            _motion.setVariable("koumoku",m_param[itemKey].motion_koumoku);
        }
      }
    }
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    if (m_cursor_move_count++ >= FRAME_SETTING_INFORMATION_APPEAR) {
      m_menu_frame.m_motion.setVariable("option_text_window",5);
      m_menu_frame.m_motion.setVariable("text_window_pos",3);
    }
    return false;
  }
  function on_move_cursor() {
//説明欄の変数値定義をコンフィグファイルから読んでセットするようにしました
    local itemKey = get_layout_value(m_param,m_menu_frame.index);
    if ("option_text" in m_param[itemKey]) {
      m_menu_frame.m_motion.setVariable("option_text",m_param[itemKey].option_text);
    } else {
      m_menu_frame.m_motion.setVariable("option_text",0);
    }
    m_menu_frame.m_motion.setVariable("option_text_window",0);
    m_menu_frame.m_motion.setVariable("text_window_pos",0);
    m_cursor_move_count = 0;
  }
};
