//----------------------------------------------------------------------
// game setting 内の game setting
//----------------------------------------------------------------------

function setting_game_setting(_info_frame = null, _from_pause_menu = false)
{
  local menu = SettingGameSetting(::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// --
s_setting_game_setting_index_old <- -1;
s_setting_game_setting_scr <- 0;
s_setting_game_setting_num <- 18;
s_setting_game_setting_menu_num <- 10;

class SettingGameSetting extends MenuSettingBase {
  m_from_pause_menu = null;
  m_cursor_move_count = null;
  m_ok_freeplay = null;
  
  constructor(_session, _info_frame = null, _from_pause_menu = false) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_game_setting"); //utils.nut 名称からキーを検索、カーソル位置の記憶っぽい

    this.init_param(m_itemKey, CONFIG_TITLE_SETTING_GAME_SETTING_PATH);

    s_setting_game_setting_num = m_param.layout.len();

//フリープレイ項目があって表示制御をする設定となっている場合、クレジット制限のチェックを行います
    if ("FreePlay" in m_param && "UseFreePlayControl" in m_param && m_param.UseFreePlayControl) {
      local _credit = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.CREDIT);
    // [イメージ] HISTORY.CREDIT=0,1,2,3, 4,5,6,7, 8 : クレ制限2,3,4,5, 6,7,8,9, 無制限
      if (_credit >= CREDIT_STATUS_UNLIMITED) {
        m_ok_freeplay = true;
      } else {
        m_param["FreePlay"].state <- MenuItemStatus.DISABLE;
        m_ok_freeplay = false;
        s_setting_game_setting_num--;
      }
    } else {
      m_ok_freeplay = true;
    }

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.set_cursor_move_cb(setting_game_setting_cursor_move_cb);
    m_menu_frame.m_cursor_offset = 1;
    this._init_index_from_systemdata();

    s_setting_game_setting_index_old = -1;
    s_setting_game_setting_scr = 0;
    m_cursor_move_count = 0;
  }

  function mainloop_begin() {
    this.open();

    on_move_cursor();
  }
  
  function mainloop_end() {
    this.close();
    setItemKey("setting_game_setting", m_itemKey);

// 設定変更を完了する
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME_SETTING);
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
        case "MahouChar":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( itemKey );
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "BulletColor":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( itemKey );
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "QuickRestart":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).get_quick_restart();
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        case "FreePlay":
          if (m_ok_freeplay) {
            value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( itemKey );
            if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          } else {
            continue;
          }
          break;
        case "Neon":
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).get_neon();
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        default:
          value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( itemKey );
          if (0 <= value) setting_subitem_set_value(m_param[itemKey]["subitem"], value);
          break;
        }
        if (0 <= value) {
          local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no+1));
          if (_motion) {
            if ("motion_var" in m_param[itemKey]) 
              _motion.setVariable("setting",m_param[itemKey]["motion_var"][value]);
            else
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
        case "MahouChar":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey,value );
          break;
        case "BulletColor":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey,value );
          break;
        case "QuickRestart":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).set_quick_restart( value );
          break;
        case "FreePlay":
          if (!m_ok_freeplay) continue;

          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey,value );
          break;
        case "Neon":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).set_neon( value );
          break;
        default:
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey,value );
          break;
        }

        local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no+1));
        if (_motion) {
          if ("motion_var" in m_param[itemKey]) 
            _motion.setVariable("setting",m_param[itemKey]["motion_var"][value]);
          else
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


const _SCROLL_BAR_RATE = 6;

function _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame)
{
  if (s_setting_game_setting_num > s_setting_game_setting_menu_num) {
//全体のスクロール
    _menu_frame.m_motion.setVariable("koumoku_scl",(s_setting_game_setting_menu_num+s_setting_game_setting_scr) );

//スクロールバーの項目数セット
    _menu_frame.m_motion.setVariable("koumoku_kazu",s_setting_game_setting_menu_num + (s_setting_game_setting_num-s_setting_game_setting_menu_num) * _SCROLL_BAR_RATE);

//スクロールバーの位置セット
    local _motion = _menu_frame.m_motion.getLayerMotion("scroll_bar");
    if (_motion) {
      _motion.setVariable("koumoku_scl",s_setting_game_setting_menu_num + s_setting_game_setting_scr * _SCROLL_BAR_RATE);
    }
  }
}

function setting_game_setting_cursor_move_cb(_menu_frame)
{
// [補足] index つまり _menu_frame.indexは、0～で、カーソルが示す編集対象項目のindexである
// [補足] m_scr と s_setting_game_scr は、MODE DETAIL内のスクロール位置で、0ならスクロール先頭である
//printf("index %d\n",_menu_frame.index);

  if (s_setting_game_setting_index_old != -1 && s_setting_game_setting_num > s_setting_game_setting_menu_num) {
    if ( _menu_frame.index == 0) {
      s_setting_game_setting_scr = 0;
      _menu_frame.m_cursor_offset = 1;
      //printf(" [a : 一番上付近。中身最下段からループして一番上へ戻った直後も含む] m_scr %d\n",s_setting_game_setting_scr);
      _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame);
    } else if ( _menu_frame.index == s_setting_game_setting_num -1 && s_setting_game_setting_index_old == 0) {
//ここにs_setting_game_setting_numのチェックをいれればいいか
      s_setting_game_setting_scr = s_setting_game_setting_num - s_setting_game_setting_menu_num;

      _menu_frame.m_cursor_offset = -s_setting_game_setting_scr + 1;
      //printf(" [b : 一番上からループして中身最下段へ到達した直後] m_scr %d\n",s_setting_game_setting_scr);
      _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame);
    } else if (s_setting_game_setting_index_old < _menu_frame.index) {
      if (_menu_frame.index - s_setting_game_setting_scr == s_setting_game_setting_menu_num) {
        s_setting_game_setting_scr = _menu_frame.index - s_setting_game_setting_menu_num + 1;
        _menu_frame.m_cursor_offset = -s_setting_game_setting_scr + 1;
        //printf(" [c : 見た目最下段でさらに下にスクロール] m_scr %d\n",s_setting_game_setting_scr);
        _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame);
      }
    } else if (s_setting_game_setting_index_old > _menu_frame.index) {
      if (_menu_frame.index - s_setting_game_setting_scr == -1) {
        s_setting_game_setting_scr = _menu_frame.index ;
        _menu_frame.m_cursor_offset = -s_setting_game_setting_scr + 1;
        //printf(" [d : 見た目最上段でさらに上にスクロール] m_scr %d\n",s_setting_game_setting_scr);
        _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame);
      }
    }
  } else {
//初回呼び出し、またはメニュー項目数が最大表示数より少ないとき
    if (s_setting_game_setting_menu_num <= _menu_frame.index) {
      s_setting_game_setting_scr = _menu_frame.index - s_setting_game_setting_menu_num + 1;
    } else {
      s_setting_game_setting_scr = 0;
    }
    _menu_frame.m_cursor_offset = -s_setting_game_setting_scr + 1;
    _setting_game_setting_cursor_move_cb_set_scrollbar(_menu_frame);
  }

  s_setting_game_setting_index_old = _menu_frame.index;
}

