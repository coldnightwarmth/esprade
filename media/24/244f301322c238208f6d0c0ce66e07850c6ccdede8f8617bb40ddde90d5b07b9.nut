//----------------------------------------------------------------------
// MenuMotionを使った選択画面のベースクラス

class MenuModeBase {

  m_param              = null;
  m_itemKey            = null;
  m_menu_motion        = null;
  m_menu_motion_own    = null;
  m_session            = null;
  m_child_result       = null;
  m_loop_result        = null;
  m_loop_exit          = null;
  m_input              = null;
  m_parent             = null;

  function constructor(_parent_menu_motion = null, _input = null, _parent = null) {
    m_itemKey         = null;
    m_session         = ::g_CommonSession;
    m_menu_motion     = _parent_menu_motion ? _parent_menu_motion.weakref() : null;
    m_menu_motion_own = null;
    m_input           = _input ? _input : ::g_input;
    m_parent          = _parent ? _parent.weakref() : null;
  }

  function exec() {
    this.init();
    return this.mainloop();
  }

  function init() {}

  function init_param(_itemKey, _config_path, _param_key = "param") {
    local path = conv_path(_config_path);
    m_param = ::util_load_config(path)[_param_key];
    m_itemKey = _itemKey;
  }

  function change_layout() {}

  function _is_skip_open() {
    return  ( this.is_loop_result_end(m_child_result) || this.is_loop_result_end(m_loop_result) );
  }

  function open(_in = false) {
    this._update_disable_on_trial_version();

    m_loop_result = m_session.wait_check();
    if ( this._is_skip_open() ) 
      return; // XXX 子供のメニューの終了コードで自分も終わる場合や開く時に既に終了すべき状態の場合は開かない
    
    if ( _in && m_menu_motion && m_menu_motion.is_need_force_rebuild() ) {
      if ( null != m_menu_motion_own ) {
        // 強制モーション作り直し
        m_menu_motion     = null;
        m_menu_motion_own = null;
      }
      else 
        printf("warning: m_menu_motion_own(%s) is must be not null for rebuild!\n", m_menu_motion_own);
    }
   
    if ( null == m_menu_motion ) {
      if ( null == m_menu_motion_own )
        m_menu_motion_own = ::create_menu_motion();
      m_menu_motion = m_menu_motion_own;
    }
    m_menu_motion.set_input(m_input);
    m_menu_motion.init(m_itemKey, m_param);
    this.init_menu_motion(m_menu_motion);
    if (_in)
      m_menu_motion.screen_in();

    m_menu_motion.open();
    this.change_menu_motion(m_menu_motion);
  }

  function close(_out = false) {
    if (m_menu_motion) {
      m_menu_motion.close();
      if (_out) {
        m_menu_motion.screen_out();
      }
    }
  }

  function init_menu_motion(_menu_motion) {}

  function change_menu_motion(_menu_motion) {}

  function is_enable_cancel() { return true; }

  function is_loop_result_end(_loop_result) {
    local is_end = 
      (SessionWaitCheckResult.LOGOUT_RESET        == _loop_result) ||
      (SessionWaitCheckResult.ACCEPT_INVITE_RESET == _loop_result);
    return is_end;
  }

  function mainloop() {
    this.mainloop_begin();

    m_loop_exit   = false;
    if ( !this._is_skip_open() ) {
      m_itemKey = m_menu_motion.get_current_itemKey();
      while (!m_loop_exit && !this.is_loop_result_end(m_loop_result)) {
        m_loop_result = m_session.wait_check();
        if ( this.is_loop_result_end(m_loop_result) )
          break;

        local poll_result = null;
        if ( this.is_enable_cancel() && this.is_mainloop_canceled(m_input) ) {
          m_menu_motion.play_se_cancel();
          m_loop_exit = true; // 終了
        }
        else if ( poll_result = m_menu_motion.poll() ) {
          // なんか変化あり
          if ( MenuFramePollResult.DECIDE == poll_result ) {
            m_itemKey = m_menu_motion.get_current_itemKey();
            switch (m_itemKey) {
            case null:
              break;

            case SETTING_ITEMKEY_EXIT:
              m_loop_exit = true;
              break;

            default:
              if ( ! this.check_disable(m_itemKey) ) {
                m_child_result = null;
                this[ "_exec_" + m_itemKey ]();
                m_loop_result = m_child_result;
              }
              break;
            }
          }
          else {
            m_itemKey = m_menu_motion.get_current_itemKey(); // メニューアイテム変更
          }
        }
        else {
          m_loop_exit = this.mainloop_action(m_input);
        }
        rand();
        wait(0); // 1フレーム休む
      }
    }

    this.mainloop_end();
    m_menu_motion = null;

    return m_loop_result;
  }

  function mainloop_begin() {}
  function mainloop_action(_input) { return false; }
  function mainloop_end() {}
  function is_mainloop_canceled(_input) {
    return _input.keyPressed(KEY.B);
  }

  function check_disable(_itemKey) {
    if ( ::is_disable_on_trial_version(m_param, _itemKey) ) {
      local notice_key = "NoticeMsg__LETS_BUY";
      if ( MENU_ITEMKEY_TEXT_LETS_BUY in m_param[_itemKey] )
        notice_key = m_param[_itemKey][MENU_ITEMKEY_TEXT_LETS_BUY];
      if ( LetsBuyDialogResult.PURCHASED == letsbuy_dialog(notice_key) ) {
        this.close();
        this.open();
      }
      return util_is_trial_version() || this._check_grayout(_itemKey);
    }
    else if ( this._check_grayout(_itemKey) ){
      return true;
    }
    else {
      return false;
    }
  }

  function _update_disable_on_trial_version() {
    for (local no = 0; no < m_param.layout.len(); no++) {
      local itemKey = m_param.layout[no];
      if (null != itemKey
          && itemKey in m_param) {
        if ( ::is_disable_on_trial_version(m_param, itemKey) )
          m_param[itemKey].state <- MenuItemStatus.GRAYOUT;
        else {
          m_param[itemKey].state <- MenuItemStatus.ENABLE;
        }
      }
    }
    this.change_layout();
    this._check_current_enable();
  }

  function _check_current_enable() {
    if ( m_menu_motion ) {
      local itemKey = m_itemKey;

      if ( null == ::get_layout_index(m_param, itemKey) )  {
        itemKey = 0; // 項目がなくなった場合、一番上の項目に移動
        m_menu_motion.reinit(itemKey);
        m_itemKey = m_menu_motion.get_current_itemKey();
      }
    }
  }

  function _check_grayout(_itemKey) {
    return ( ("state" in m_param[_itemKey]) && (m_param[_itemKey].state == MenuItemStatus.GRAYOUT ) );
  }

};

//----------------------------------------------------------------------
// メニューカーソル位置用ワークの確保と初期値設定
//----------------------------------------------------------------------
function init_cursor_itemKey_default()
{
  local menu_cursor_path = conv_path(CONFIG_MENU_CURSOR_PATH);
  // リソースロード
  local rsc = Resource();
  rsc.load(menu_cursor_path);
  while (rsc.loading)
	wait(0);

  local config = rsc.find(menu_cursor_path).root;

  foreach (item in config) {
    local key;

    //共通
    if ( "all" in item ) {
      key = item.all;
    }
    //ターゲット限定
    else if ( System.getSpec() in item ) {
      key = item[System.getSpec()];
    }
    //ターゲットに沿った設定がない
    else {
      continue;
    }

    //	printf( ">%s	%s\n", key[0], key[1] );

    setItemKey( key[0], key[1]);
  }
}
