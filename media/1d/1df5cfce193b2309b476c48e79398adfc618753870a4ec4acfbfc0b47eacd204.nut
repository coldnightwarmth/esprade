//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------

const SETTING_GAME_ITEMKEY_GAME_VERSION = "GameRegion";

function setting_game(_info_frame, _from_pause_menu = false)
{
  local menu = SettingGame(::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// --
s_setting_game_index_old <- -1;
s_setting_game_scr <- 0;

//表示されているメニュー項目の最大値(MODEとSYSTEMとOTHERを加えて)
s_setting_game_menu_show_num <- MODE_DETAIL_DISP_ROW_COUNT + 3;

class SettingGame extends MenuSettingBase {
  m_from_pause_menu = null;
  m_param_org = null;
  m_regionTag_org = null;
  m_cursor_move_count = null;

  constructor(_session, _info_frame = null, _from_pause_menu = false) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);
  }

  function init() {
    m_itemKey = ::getItemKey("setting_game");

    this.init_param(m_itemKey, CONFIG_TITLE_SETTING_GAME_MENU_PATH);
    m_param_org = copy_PSBValue(m_param);
    m_regionTag_org = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_game_regionTag();

    this._init_param();
    this._init_index_from_systemdata();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.set_cursor_move_cb(setting_game_cursor_move_cb);
    m_menu_frame.m_cursor_offset = 1;

//項目の数にするのは正しい様子、モーションの問題か
//    m_menu_frame.m_motion.setVariable("koumoku_kazu",system_data_setting_game_setting_num());
//項目が少ないときはスクロールバーを出さないように、コールバックで設定するようにしました

//定義には存在するが、設定できない項目の無効化
    _param_hidden_disable();

    s_setting_game_index_old = -1;
    s_setting_game_scr = 0;
    m_cursor_move_count = 0;
  }

  function _param_hidden_disable() {
    foreach (itemkey in m_param["layout"]) {
      if (itemkey != null && itemkey != "ModeSelect" && itemkey != "GameMode" && itemkey != "SystemSetting" && itemkey != "GameSetting" && !is_update_item(itemkey))
        m_param[itemkey].state <- MenuItemStatus.DISABLE;
    }
  }

  function mainloop_begin() {
    this.open();

    _motion_GameMode();
    this._set_systemdata();
    _init_by_game_mode();

//説明文のために呼び出します
    on_move_cursor();
  }
  
  function mainloop_end() {
    local affect_change = false;
    local exec_reset = false;
    if (
//::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).is_change() || 
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).is_change() ) {
      affect_change = true;
////ひとまずリセットしない      のを解除
      exec_reset = true;
//      if ( exec_reset && m_from_pause_menu && !confirm_dialog("NoticeMsg__GAME_RESET_BECAUSE_OF_SETTING_CHANGE") ) {
      if ( exec_reset && m_from_pause_menu && !::motion_dialog_confirm(DIALOG_MESSAGE_SETTING_RESET) ) {

//        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_game_regionTag( m_regionTag_org );
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).rollback();
        affect_change = false;
      }
    }
    if (affect_change) {
//ゲームモードカスタムの場合、ゲーム内のセッティング変更を記録しておきます
      if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode") == GameMode.CUSTOM) {
        local _change = false;
        for (local i=0;i<system_data_setting_game_setting_num();i++) {
          local _v = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(m_param["layout"][i+3]);
          local _old_data = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_custom_setting(i);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_setting(i, _v );
          if (_old_data != _v) _change = true;
        }
//ゲーム内のセッティングに変更があった場合、ベースセッティングをNOCHANGEにします
        if (_change) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_base_setting(0);
      }

      // 設定変更を完了する
//      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);
      if ( exec_reset ) {
        request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
        m_loop_result = "reset"; // XXX
      }

    }

    this.close();
    setItemKey("setting_game", m_itemKey);
  }


  function _motion_GameMode() {
    local _value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
    m_menu_frame.m_motion.setVariable("game_mode_preset",_value);
  }

  function _my_exec_ModeSelect() {
    wait(0);

    local menu = PauseMenuModeSelectMenu(1);//１：text_modoru「GAMESETTINGにもどる」
    if (menu.exec() == "reset") {
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい

      ::set_wallpaper();

      m_child_result = 0;
      m_loop_result = "reset";
      m_loop_exit = true;
    }
  }


  function mainloop_exec_custom() {
    switch (m_itemKey) {
    case "SystemSetting":
//printf("\nSystemSetting\n\n");
      this.close();
      ::util_load_script( conv_path(SCRIPT_SETTING_SYSTEM_SETTING_PATH) );
      m_child_result = ::setting_system_setting();
      this.open();
      break;
    case "GameSetting":
//printf("\nGameSetting\n\n");
      this.close();
      ::util_load_script( conv_path(SCRIPT_SETTING_GAME_SETTING_PATH) );
      m_child_result = ::setting_game_setting();
      this.open();
      break;

    case "ModeSelect":
      _my_exec_ModeSelect();
      break;
/*
    case "GameMode":
      m_menu_frame.backup();
      _init_by_game_mode();

      _param_hidden_enable();//全項目有効化

      local _value = m_menu_frame.get_current_subitem_value("GameMode");
      this._set_preset(_value);

      _param_hidden_disable();

//セーブデータへゲームモードを記録します
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", _value );
      break;
*/
    default: // 設定項目
      m_menu_frame.backup();

      this._set_systemdata();


//カスタムの内容を全部記録しておく必要あり
//カスタムにおける、元のセッティング
/*
      local _gamemode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
      if (_gamemode < 3)
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_base_setting(_gamemode);
*/

/*
//カスタムの時しか変更できない
      setting_subitem_set_value(m_param["GameMode"]["subitem"], 3);
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", 3 );


      m_menu_frame.reset();

      _motion_GameMode();
*/

//    _motion_update();

      break;
    }
    return true;
  }

  // MODE DETAIL項目追加時はここも更新すること
  function is_update_item(itemkey) {
    switch(itemkey) {
    case "ModeSelect":
    case "SystemSetting":
    case "GameSetting":
      return false;
    }
    return true;
  }

//ゲームモードごとの項目調整、初期時しか呼ばれなくなった
  function _init_by_game_mode() {
    local value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );

    if (value != GameMode.CUSTOM) {
      foreach (itemkey in m_param["layout"]) {
        if (itemkey != null && is_update_item(itemkey))
          m_param[itemkey].state <- MenuItemStatus.GRAYOUT;
      }
      m_menu_frame._init_param(m_param);
      foreach (itemkey in m_param["layout"]) {
        if (itemkey != null && is_update_item(itemkey))
          m_menu_frame.reinit(itemkey);
      }
//項目半透明
      m_menu_frame.m_motion.setVariable("detail_gray_out",1);
    } else {
      foreach (itemkey in m_param["layout"]) {
        if (itemkey != null && is_update_item(itemkey))
          m_param[itemkey].state <- MenuItemStatus.ENABLE;
      }
      m_menu_frame._init_param(m_param);
      foreach (itemkey in m_param["layout"]) {
        if (itemkey != null && is_update_item(itemkey))
          m_menu_frame.reinit(itemkey);
      }
//項目半透明解除
      m_menu_frame.m_motion.setVariable("detail_gray_out",0);
    }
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

        case "SystemSetting":
        case "GameSetting":
          break;
        case "InitPlayer":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(itemKey);
          if (0 <= sub_index) {
//デバッグメニューで無敵にセットされているときは補正します
            if (util_is_garegga() && 5 < sub_index) sub_index = 5;

            setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          }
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
        case "ModeSelect":
        case "SystemSetting":
        case "GameSetting":

          break;
        case "GameMode":
//GameModeもsetting_gameに記録します
          local value = m_menu_frame.get_current_subitem_value(itemKey);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey, value );

          m_menu_frame.m_motion.setVariable("game_mode_preset",value);

          break;
        default:
          if (is_update_item(itemKey)) {//必要な項目だけ更新します（セーブデータに見えない部分の上書きがなされていた）
            local value = m_menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( itemKey, value );
//printf("%s %d %d\n",itemKey,no,value);

            local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no-2));
            if (_motion) {
              if ("motion_var" in m_param[itemKey]) 
                _motion.setVariable("setting",m_param[itemKey]["motion_var"][value]);
              else
                _motion.setVariable("setting",m_param[itemKey].motion_offset + value);

              local itemnum = m_param[itemKey].subitem.form.len();
//			printf("%s itemnum = %d\n",itemKey,itemnum);
              _motion.setVariable("sankaku",(value == 0) ? 1 : ((value == itemnum-1) ? 3 : 2) );
            }

            _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_font",no-2));
            if (_motion) {
              if ("motion_koumoku" in m_param[itemKey]) 
                _motion.setVariable("koumoku",m_param[itemKey].motion_koumoku);
            }
          }
          break;
        }
      }
    }
  }


  function _motion_update() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case "SystemSetting":
        case "GameSetting":
          break;
        case "GameMode":
//GameModeもsetting_gameに記録します
//          local value = m_menu_frame.get_current_subitem_value(itemKey);
//          m_menu_frame.m_motion.setVariable("game_mode_preset",value);

          _motion_GameMode();

          break;
        default:
          if (is_update_item(itemKey)) {//必要な項目だけ更新します
            local value = m_menu_frame.get_current_subitem_value(itemKey);
//printf("%s %d %d\n",itemKey,no,value);

            local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no-2));
            if (_motion) {
              if ("motion_var" in m_param[itemKey]) 
                _motion.setVariable("setting",m_param[itemKey]["motion_var"][value]);
              else
                _motion.setVariable("setting",m_param[itemKey].motion_offset + value);
            }
          }
          break;
        }
      }
    }
  }

  function _set_preset(_v) {
    ::pause_main_gamemode_set_preset(_v);

    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (is_update_item(itemKey)) {//見えるものだけが対象とする
        local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(itemKey);
        if (0 <= sub_index) {
          setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
        }
      }
    }

    m_menu_frame.reset();//もとにもどる？
    _motion_update();
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    if (m_cursor_move_count++ >= FRAME_SETTING_INFORMATION_APPEAR) {
      if ( m_menu_frame.index >= 3) {
        m_menu_frame.m_motion.setVariable("option_text_window",5);
        if (m_menu_frame.index - s_setting_game_scr < 3+5) {
          m_menu_frame.m_motion.setVariable("text_window_pos",3);
        } else {
          m_menu_frame.m_motion.setVariable("text_window_pos",6);
        }
      } else {
//GAMEMODEを使わない対応
        local _title_prof = ::get_current_title_prof();
        if (!("setting_game_mode_notuse" in _title_prof && _title_prof.setting_game_mode_notuse && m_menu_frame.index == 0)) {
          m_menu_frame.m_motion.setVariable("option_text_window",700);
          m_menu_frame.m_motion.setVariable("text_window_pos",1);
        }
      }
    }

    return false;
  }
  function on_move_cursor() {
    if ( m_menu_frame.index < 3) {
      m_menu_frame.m_motion.setVariable("option_text",700);
//ひとまずテキストだけ設定、3秒後にウインドー表示されます
      m_menu_frame.m_motion.setVariable("option_text_window",0);
      m_menu_frame.m_motion.setVariable("text_window_pos",0);
      m_menu_frame.m_motion.setVariable("guide_state",1);
    } else {
//説明欄の変数値定義をコンフィグファイルから読んでセットするようにしました
      local itemKey = get_layout_value(m_param,m_menu_frame.index);
      if ("option_text" in m_param[itemKey]) {
        m_menu_frame.m_motion.setVariable("option_text",m_param[itemKey].option_text);
      } else {
        m_menu_frame.m_motion.setVariable("option_text",0);
      }

//ひとまずテキストだけ設定、3秒後にウインドー表示されます
      m_menu_frame.m_motion.setVariable("option_text_window",0);
      m_menu_frame.m_motion.setVariable("text_window_pos",0);
      m_menu_frame.m_motion.setVariable("guide_state",0);
    }

    m_cursor_move_count = 0;
  }


  function is_mainloop_L_canceled(_input) {
    if (_input.keyPressed(KEY.L)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.L3)) return true;
    return false;
  }
  function is_mainloop_R_canceled(_input) {
    if (_input.keyPressed(KEY.R)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.R3)) return true;
    return false;
  }
};

const _SET_GAME_SCROLL_BAR_RATE = 4.5;//4;//5;
const _MODE_DETAIL_KOUMOKU_SCL_OFFSET = 10;//モーション中スクロール変数のオフセット

function _setting_game_cursor_move_cb_set_scrollbar(_menu_frame)
{
  if (system_data_setting_game_setting_num() > MODE_DETAIL_DISP_ROW_COUNT) {
//全体のスクロール
    _menu_frame.m_motion.setVariable("koumoku_scl",_MODE_DETAIL_KOUMOKU_SCL_OFFSET + s_setting_game_scr);

//スクロールバーの項目数セット
    _menu_frame.m_motion.setVariable("koumoku_kazu",_MODE_DETAIL_KOUMOKU_SCL_OFFSET
       + (system_data_setting_game_setting_num() - MODE_DETAIL_DISP_ROW_COUNT) * _SET_GAME_SCROLL_BAR_RATE);

//スクロールバーの位置セット
    local _motion = _menu_frame.m_motion.getLayerMotion("scroll_bar");
    if (_motion) {
      _motion.setVariable("koumoku_scl",_MODE_DETAIL_KOUMOKU_SCL_OFFSET + s_setting_game_scr * _SET_GAME_SCROLL_BAR_RATE);
    }
  }
}

function setting_game_cursor_move_cb(_menu_frame)
{
// [補足] index つまり _menu_frame.indexは、0～で、カーソルが示す編集対象項目のindexである
// [補足] m_scr と s_setting_game_scr は、MODE DETAIL内のスクロール位置で、0ならスクロール先頭である
//printf("index %d ",_menu_frame.index);
//  if (s_setting_game_index_old != -1) {
  if (s_setting_game_index_old != -1 && system_data_setting_game_setting_num() > MODE_DETAIL_DISP_ROW_COUNT) {
    if ( _menu_frame.index < 3) {
      s_setting_game_scr = 0;
      _menu_frame.m_cursor_offset = 1;
      //printf(" [a : 一番上付近。中身最下段からループして一番上へ戻った直後も含む] m_scr %d\n",s_setting_game_scr);
      _setting_game_cursor_move_cb_set_scrollbar(_menu_frame);
    } else if ( _menu_frame.index == system_data_setting_game_setting_num() + 2 && s_setting_game_index_old == 0) {
      s_setting_game_scr = system_data_setting_game_setting_num() - MODE_DETAIL_DISP_ROW_COUNT;
      _menu_frame.m_cursor_offset = -s_setting_game_scr + 1;
      //printf(" [b : 一番上からループして中身最下段へ到達した直後] m_scr %d\n",s_setting_game_scr);
      _setting_game_cursor_move_cb_set_scrollbar(_menu_frame);
    } else if (s_setting_game_index_old < _menu_frame.index) {
      if (_menu_frame.index - s_setting_game_scr == MODE_DETAIL_DISP_ROW_COUNT + 3) {
        s_setting_game_scr = _menu_frame.index - (MODE_DETAIL_DISP_ROW_COUNT + 2);
        _menu_frame.m_cursor_offset = -s_setting_game_scr + 1;
        //printf(" [c : 見た目最下段でさらに下にスクロール] m_scr %d\n",s_setting_game_scr);
        _setting_game_cursor_move_cb_set_scrollbar(_menu_frame);
      }
    } else if (s_setting_game_index_old > _menu_frame.index) {
      if (_menu_frame.index - s_setting_game_scr == 2) {
        s_setting_game_scr = _menu_frame.index - 3;
        _menu_frame.m_cursor_offset = -s_setting_game_scr + 1;
        //printf(" [d : 見た目最上段でさらに上にスクロール] m_scr %d\n",s_setting_game_scr);
        _setting_game_cursor_move_cb_set_scrollbar(_menu_frame);
      }
    }
  } else {
//最初、またはセッティング数が表示項目数より少ないとき
    if (s_setting_game_menu_show_num <= _menu_frame.index) {
      s_setting_game_scr = _menu_frame.index - (s_setting_game_menu_show_num - 1);
    } else {
      s_setting_game_scr = 0;
    }
    _menu_frame.m_cursor_offset = -s_setting_game_scr + 1;
    _setting_game_cursor_move_cb_set_scrollbar(_menu_frame);
  }

  s_setting_game_index_old = _menu_frame.index;
}

