// --
// 設定メニューのベースクラス

class MenuSettingBase {

  m_param              = null;
  m_itemKey            = null;
  m_session            = null;
  m_from_pause_menu    = null;
  m_menu_frame         = null;
//  m_info_frame         = null;
  m_child_result       = null;
  m_loop_result        = null;
  m_loop_exit          = null;

  m_ret_menu_frame     = null;

  m_bypass_menu_frame  = null;


  constructor(_session, _info_frame = null, _from_pause_menu = false) {
    m_itemKey = null;
    m_session = _session;
    m_from_pause_menu = _from_pause_menu;
    m_menu_frame = SettingMenuFrame();

/*
    if (_info_frame) {
      m_info_frame = _info_frame;
    }
    else {
      m_info_frame = MenuInfoFrame();
      m_info_frame.init();
    }
*/
  }

  function exec() {
    this.init();
    return this.mainloop();
  }

  function init() {}
    
  function init_param(_itemKey, _config_path, _param_key = "param") {
    m_bypass_menu_frame = false;
    m_itemKey = _itemKey;
    local path = ::conv_path(_config_path);
    m_param = ::util_load_config(path)[_param_key];
  }

  function open(_is_all = false, _is_open = true) {
    if ( _is_all ) {
      ::g_emu_task.animateOpacity(255, FRAME_EMU_TASK_FADE);
      ::g_menu_bg.open(true);
    }

    if ( this.is_loop_result_end(m_child_result) )// || this.is_loop_result_end(m_session.wait_check() ) )
      return; // XXX 子供のメニューの終了コードで自分も終わる場合は説明フレームやメニュー本体は開かない

    m_menu_frame.init(m_itemKey, m_param);
    if (_is_open) m_menu_frame.open();
  }

  function close(_is_all = false) {
    if ( _is_all ) {
      ::g_emu_task.animateOpacity(0, FRAME_EMU_TASK_FADE);
      ::g_menu_bg.close(true);
    }
    m_menu_frame.close();

  }

  function is_loop_result_end(_loop_result) {
    return _loop_result;
  }

  function mainloop() {
    this.mainloop_begin();

    // ムービーの再生直後に呼ばれたら止まらないことがあるためここで強制ポーズ
    if (::g_movie_player) {
      ::g_movie_player.pause();
    }

    m_itemKey     = m_menu_frame.get_current_itemKey();
    m_loop_exit   = false;
    m_loop_result = 0;

    while (!m_loop_exit && !this.is_loop_result_end(m_loop_result)) {
      local input = ::g_input;

/*
//キャンセル動作の優先度変更
      if ( this.is_mainloop_canceled(input) ) {
        ::g_menu_sound.on_back();  // SE再生
        m_loop_exit = true; // 終了
      } else 
*/
      if ( this.is_mainloop_L_canceled(input) ) {
        ::g_menu_sound.on_move_tab();
        m_loop_result = OptionResult.TAB_L;//"reset";
        m_loop_exit = true; // 終了
      } else if ( this.is_mainloop_R_canceled(input) ) {
        ::g_menu_sound.on_move_tab();
        m_loop_result = OptionResult.TAB_R;//"reset";
        m_loop_exit = true; // 終了
      } else if (m_bypass_menu_frame || (m_ret_menu_frame = m_menu_frame.poll())) {
        // なんか変化あり（またはバイパス）
        m_bypass_menu_frame = false;
        if (m_itemKey == m_menu_frame.get_current_itemKey()) {
          switch (m_itemKey) {
          case SETTING_ITEMKEY_EXIT:
            m_loop_exit = true;
            break;

          default:
            if ( ! this._check_disable_on_trial_version(m_itemKey) ) {
              if ( !this.mainloop_exec_custom() ) {
                m_child_result = 0;
                this[ "_exec_" + m_itemKey ]();
                m_loop_result = m_child_result;
              }
            }
            break;
          }
        }
        else {
          m_itemKey = m_menu_frame.get_current_itemKey(); // メニューアイテム変更
          this.on_move_cursor();
        }
      }
//キャンセルの優先度を最低にします
      else if ( this.is_mainloop_canceled(input) ) {
        ::g_menu_sound.on_back();  // SE再生
        m_loop_exit = true; // 終了
      }

      else {
        m_loop_exit = this.mainloop_action(input);
      }
      wait(0); // 1フレーム休む
    }

    this.mainloop_end();
    m_menu_frame = null;

    return m_loop_result;
  }

  function mainloop_begin() {}
  function mainloop_action(_input) { return false; }
  function mainloop_end() {}
  function mainloop_exec_custom() { return false; }

  function on_move_cursor() {
  }

  function is_mainloop_canceled(_input) {
    return _input.keyPressed(KEY.B);
  }

  function is_mainloop_L_canceled(_input) {
    return false;
  }
  function is_mainloop_R_canceled(_input) {
    return false;
  }

  function _check_disable_on_trial_version(_itemKey) {
    if ( ::is_disable_on_trial_version(m_param, _itemKey) ) {
      letsbuy_dialog("NoticeMsg__LETS_BUY");
      return util_is_trial_version();
    }
    else {
      return false;
    }
  }

};
