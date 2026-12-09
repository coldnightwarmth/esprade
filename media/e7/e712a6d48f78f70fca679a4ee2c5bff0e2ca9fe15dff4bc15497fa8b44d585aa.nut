//----------------------------------------------------------------------
// リプレイビュワー
//----------------------------------------------------------------------

s_rep_filter_listno  <- null;   // 選択した番号
s_rep_filter_target  <- null;   // ターゲット（my / download）
s_rep_filter_mode    <- null;   // モード（arcade ～ custom）
s_rep_filter_fighter <- null;   // 自機
s_rep_filter_type    <- null;   // タイプ（ロックとかトロフィーとか）
s_rep_filter_sort    <- null;   // ソート

// ----


class ReplayViewer extends ReplayViewerBase {

  m_input         = null;
  m_repeat_setter = null;

  m_title_ctrl = null;

  m_emu_task   = null;

  m_mot_bg     = null;
  m_mot_replay = null;
  m_mot_filter = null;

  m_tab_befor  = null;
  m_tab_select = null;

  m_replay_list   = null;
  m_replay_all    = null
  m_replay_page   = null;
  m_replay_chg    = null;
  m_replay_start  = null;
  m_replay_cnt    = null;
  m_replay_slot   = null;
  m_replay_lock   = null;
  m_replay_filter = null;

  m_lock_org = null;

  m_cursor_filter = null;
  m_cursor_list   = null;
  m_cursor_num    = null;
  m_cursor_max    = null;
  m_cursor_pos    = null;
  m_cursor_trg    = null;

  m_delete_time = null;

  m_indicator_name = null;

  m_is_filter  = null;
  m_ret_replay = null;

  m_auto_select_save = null;

//_mode: 0 = 再生 , 1 = ReplayViwerTypes.SAVE_MINE , 2 = ReplayViwerTypes.SAVE_DOWNLOAD
  function constructor(_mode) {
    printf("ReplayViewer : constructor.\n");

    m_emu_task = ::g_emu_task;
    m_viewer_mode = _mode;
    m_replay_array = [];
    m_update_segment = [];

    local _struct = null;
    local _seg_tbl = ::get_replay_segment();
    foreach (i, _id in _seg_tbl) {
      _struct = get_backup_struct(_id)["root"];
      local _array = _struct["_00_replay_data"];
      foreach (j, _record in _array) {
        if (!i || (i && j)) m_replay_array.append(_record);
      }
      m_update_segment.append(false);
    }

    m_replay_filter = { tab  = REPLAY_FILTER_TAB_MINE, 
                        game = REPLAY_FILTER_GAME_ALL, 
                        ship = REPLAY_FILTER_SHIP_ALL, 
                        type = REPLAY_FILTER_TYPE_ALL, 
                        sort = REPLAY_SORT_SCORE };

    m_input = ::g_input;
    m_repeat_setter = m_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

    m_auto_save = false;
    if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE || m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
      if (::g_systemdata.get_data_setting_system_setting__replay_auto_save()) m_auto_save = true;
    }

    m_title_ctrl = m_emu_task.getStandaloneControl();
  }

  function init() {
//レイヤーのスムージング追加
    m_layerBase.smoothing = true;
    m_layerOverrap.smoothing = true;

    m_mot_bg = Motion(m_layerBase);
    m_mot_bg.chara = "bg";
    m_mot_bg.motion = "stand";
    m_mot_bg.visible = true;
    m_mot_bg.progress(0);

    m_mot_replay = array(REPLAY_TAB_MAX, null);

    m_mot_replay[REPLAY_TAB_MINE] = Motion(m_layerBase);
    m_mot_replay[REPLAY_TAB_MINE].chara = (m_viewer_mode == ReplayViwerTypes.VIEWER) ? "replay" : "replay_save";
    m_mot_replay[REPLAY_TAB_MINE].motion = "stand";
    m_mot_replay[REPLAY_TAB_MINE].visible = true;
    m_mot_replay[REPLAY_TAB_MINE].progress(0);

    m_mot_replay[REPLAY_TAB_DOWN] = Motion(m_layerBase);
    m_mot_replay[REPLAY_TAB_DOWN].chara = (m_viewer_mode == ReplayViwerTypes.VIEWER) ? "replay" : "replay_save";
    m_mot_replay[REPLAY_TAB_DOWN].motion = "stand";
    m_mot_replay[REPLAY_TAB_DOWN].visible = false;
    m_mot_replay[REPLAY_TAB_DOWN].progress(0);

    m_mot_filter = Motion(m_layerOverrap);
    m_mot_filter.chara = "mode_select";
    m_mot_filter.motion = "stand";
    m_mot_filter.visible = false;
    m_mot_filter.progress(0);


//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_mot_filter.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_mot_replay[REPLAY_TAB_MINE].setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_mot_replay[REPLAY_TAB_DOWN].setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }


    if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE || m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
      m_menu_level = REPLAY_LEVEL_LIST;
    } else {
      m_title_ctrl.m_ranking_replay = false;
      m_title_ctrl.m_replay_no = -1;
      if (!::g_replay_end_bypass) {
        m_menu_level = REPLAY_LEVEL_FILTER;
      } else {
        m_menu_level = REPLAY_LEVEL_LIST;
        m_menu_back  = REPLAY_LEVEL_FILTER;
        m_replay_filter.tab  = s_rep_filter_target;
        m_replay_filter.game = s_rep_filter_mode;
        m_replay_filter.ship = s_rep_filter_fighter;
        m_replay_filter.type = s_rep_filter_type;
        m_replay_filter.sort = s_rep_filter_sort;
      }
    }

    m_tab_befor = REPLAY_TAB_MINE;
    m_tab_select = REPLAY_TAB_MINE;

    m_replay_start = 1;
    m_replay_cnt = REPLAY_LIST_MAX;
    m_replay_all = 0;
    m_replay_slot = 0;
    m_replay_lock = 0;
    m_lock_org = [];

    m_cursor_filter = REPLAY_FILTER.TAB;
    m_cursor_list = 1;
    m_replay_page = 1;
    m_cursor_num = m_cursor_list;
    m_cursor_pos = 0.0;
    m_cursor_trg = 1.0;

    m_delete_time = 0;

    m_indicator_name = array(REPLAY_LIST_MAX, null);

    m_is_filter = false;
    m_is_change = false;

    m_ret_replay = false;

    // バイパスならページ、カーソル関係を設定しなおし
    if (::g_replay_end_bypass) {
      m_replay_start = ((s_rep_filter_listno / 10) * 10) + 1;
      m_cursor_list = (s_rep_filter_listno % 10) + 1;
      m_replay_page = (s_rep_filter_listno / 10) + 1;
      m_cursor_num = m_cursor_list;
      m_cursor_trg = m_cursor_num.tofloat();
    }

    initBoard();
    selectTab();

    m_auto_select_save = false;

  if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE || m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
      m_auto_select_save = true;
      m_replay_list = getReplayList(m_replay_array, m_replay_filter);
      setReplayPage(m_replay_start, m_replay_cnt, m_replay_array, m_replay_list);
      setPageKeyInfo(true);
      m_menu_back = -1;
    }

    if (m_auto_save) {
      m_auto_select_save = false;
      m_mot_bg.visible = false;
      m_mot_replay[REPLAY_TAB_MINE].visible = false;
      m_mot_replay[REPLAY_TAB_DOWN].visible = false;
      m_menu_back = -1;
    }

    // バイパスならここでページ構成
    if (::g_replay_end_bypass) {
      m_replay_list = getReplayList(m_replay_array, m_replay_filter);
      m_tab_select = m_replay_filter.tab;
      changeReplay(true, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
    }

    moveCursor();
  }

  function exit() {
    m_repeat_setter = null;
  }

  function poll() {
    local _key = false;

    ::util_update_button_motion( m_mot_bg );
    ::util_update_button_motion( m_mot_replay[REPLAY_TAB_MINE] );
    ::util_update_button_motion( m_mot_replay[REPLAY_TAB_DOWN] );
    ::util_update_button_motion( m_mot_filter );

    if (!m_auto_save) {
      switch (m_menu_level) {
        case REPLAY_LEVEL_FILTER:
          if (!m_is_filter) initFilterMenu();
          pollSelectFilter();
          _key = pollCorrectFilter(true);
          break;
        case REPLAY_LEVEL_LIST:
          pollSelectTab();
          _key = pollCorrectList(true);
          break;
        default:
          break;
      }
      moveCursor(_key, 3.5);
      pollCancel();
    } else {
      pollAutoSave();
    }

    if (m_menu_level < 0) {
      if (lockIsChangeReplay(m_replay_array)) m_is_change = true;
      if (!m_auto_select_save && m_is_change) {
if (::is_cabinet_play()) {
        foreach (_n, _f in m_update_segment) {
          if (_f) {
            ::save_replay_data(true, _n);
          }
        }
} else {
        local _dialog = MotionDialogInfo();
        _dialog.init(DIALOG_INFO_REPLAYDATA_SAVE, DIALOG_INFO_CAUTION_YES);
        _dialog.direct_open();

        foreach (_n, _f in m_update_segment) {
          if (_f) {
            ::save_replay_data(true, _n);
          }
        }

        _dialog.close();
        _dialog = null;
}
      } else {
        if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE || m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
          if (!::motion_dialog_confirm(DIALOG_NORMAL_REPLAY_NOTSAVE)) {
            m_menu_back = -1;
            m_menu_level = REPLAY_LEVEL_LIST;
          }
        }
      }
    }

    return m_ret_replay;
  }

  function pollCorrectFilter(_key) {
    if (m_input.keyPressed(KEY.A)) {
      if (m_replay_filter.tab == 1) {
//NXはUGCチェックを行いません
        if (System.getSpec() != "nx" && ::ugc_error_dialog())
          return _key;
      }
      ::g_menu_sound.on_decide();
      m_mot_filter.visible = false;
      m_is_filter = false;
      m_menu_back = REPLAY_LEVEL_FILTER;
      m_menu_level = REPLAY_LEVEL_LIST;
      m_cursor_list = 1;
      m_replay_start = 1;
      m_replay_page = 1;
      m_replay_list = getReplayList(m_replay_array, m_replay_filter);
      m_tab_select = m_replay_filter.tab;
      changeReplay(true, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
      moveCursor();
    }

    return _key;
  }

  function pollSelectFilter() {
    local MOVE_NONE = 0, MOVE_LEFT = 1, MOVE_RIGHT = 2;
    local _range = [
      { min = -1, max = -1 },
      { min = REPLAY_FILTER_START_TAB, max = REPLAY_FILTER_MAX_TAB },
      { min = REPLAY_FILTER_START_GAME, max = REPLAY_FILTER_MAX_GAME },
      { min = REPLAY_FILTER_START_SHIP, max = REPLAY_FILTER_MAX_SHIP },
      { min = REPLAY_FILTER_START_TYPE, max = REPLAY_FILTER_MAX_TYPE },
      { min = REPLAY_FILTER_START_SORT, max = REPLAY_FILTER_MAX_SORT },
    ];
    local _move = [
      0,
      -1,
      1,
    ];
    local _cur, _min, _max, _lr, _mov;

    _min = _range[m_cursor_filter].min;
    _max = _range[m_cursor_filter].max;
    _mov = 0;

//機体フィルター、ゲームモードアーケードではアリスにいけない
    if (m_cursor_filter == REPLAY_FILTER.SHIP && m_replay_filter.game == REPLAY_FILTER_GAME_ARCADE) _max--;

    _lr = MOVE_NONE;
    if (m_input.keyPressed(KEY.LEFT))  _lr = MOVE_LEFT;
    if (m_input.keyPressed(KEY.RIGHT)) _lr = MOVE_RIGHT;

    switch(m_cursor_filter) {
      case REPLAY_FILTER.TAB:
        _cur = m_replay_filter.tab;
        _mov = _move[_lr];
        m_replay_filter.tab += _mov;
        if ((_min + m_replay_filter.tab) < _min) { m_replay_filter.tab = _cur; _mov = 0; }
        if ((_min + m_replay_filter.tab) > _max) { m_replay_filter.tab = _cur; _mov = 0; }
        break;
      case REPLAY_FILTER.GAME:
        _cur = m_replay_filter.game;
        _mov = _move[_lr];
        m_replay_filter.game += _mov;
        if ((_min + m_replay_filter.game) < _min) { m_replay_filter.game = _cur; _mov = 0; }
        if ((_min + m_replay_filter.game) > _max) { m_replay_filter.game = _cur; _mov = 0; }

//ゲームモードアーケードへ変わるとアリスはいろりへ
        if (m_replay_filter.game == REPLAY_FILTER_GAME_ARCADE && _lr != MOVE_NONE &&
          m_replay_filter.ship == REPLAY_FILTER_SHIP_ALICE) {
          m_replay_filter.ship = REPLAY_FILTER_SHIP_IRORI;
        }
        break;
      case REPLAY_FILTER.SHIP:
        _cur = m_replay_filter.ship;
        _mov = _move[_lr];
        m_replay_filter.ship += _mov;
        if ((_min + m_replay_filter.ship) < _min) { m_replay_filter.ship = _cur; _mov = 0; }
        if ((_min + m_replay_filter.ship) > _max) { m_replay_filter.ship = _cur; _mov = 0; }
        break;
      case REPLAY_FILTER.TYPE:
        _cur = m_replay_filter.type;
        _mov = _move[_lr];
        m_replay_filter.type += _mov;
        if ((_min + (m_replay_filter.type)) < _min) { m_replay_filter.type = _cur; _mov = 0; }
        if ((_min + (m_replay_filter.type)) > _max) { m_replay_filter.type = _cur; _mov = 0; }
        break;
      case REPLAY_FILTER.SORT:
        _cur = m_replay_filter.sort;
        _mov = _move[_lr];
        m_replay_filter.sort += _mov;
        if ((_min + m_replay_filter.sort) < _min) { m_replay_filter.sort = _cur; _mov = 0; }
        if ((_min + m_replay_filter.sort) > _max) { m_replay_filter.sort = _cur; _mov = 0; }
        break;
      default:
        break;
    }

    // メニューバイパス用に保存
    s_rep_filter_target  = m_replay_filter.tab;
    s_rep_filter_mode    = m_replay_filter.game;
    s_rep_filter_fighter = m_replay_filter.ship;
    s_rep_filter_type    = m_replay_filter.type;
    s_rep_filter_sort    = m_replay_filter.sort;

    if (_mov) {
      if (_mov > 0) ::g_menu_sound.on_value_inc();
      else 
      if (_mov < 0) ::g_menu_sound.on_value_dec();
    }

    setFilterMenu();
  }

  function pollSelectTab() {
//KEY_Xが押されている間はタブ変更できなくします
    if (m_input.key(KEY.X)) return;

    local _filter = REPLAY_FILTER_TAB_MINE;


    if (System.getSpec() != "nx" && m_viewer_mode == ReplayViwerTypes.VIEWER) {
      if (::g_input.keyPressed(KEY.L) || ::g_input.keyPressed(KEY.R)) {
        if (m_tab_select == REPLAY_TAB_MINE) {
          if (!::ugc_error_dialog()) {
            _filter = REPLAY_FILTER_TAB_DOWN;
            m_tab_select = REPLAY_TAB_DOWN;
          }
        } else 
        if (m_tab_select == REPLAY_TAB_DOWN) {
          _filter = REPLAY_FILTER_TAB_MINE;
          m_tab_select = REPLAY_TAB_MINE;
        }
      }
      if (m_tab_select != m_tab_befor) {
        ::g_menu_sound.on_move_tab();
        m_replay_filter.tab = _filter;
//メニューバイパス用に保存
        s_rep_filter_target = m_replay_filter.tab;
        m_cursor_list = 1;
        m_replay_page = 1;
        m_replay_start = 1;
        m_replay_cnt = REPLAY_LIST_MAX;
        m_replay_list = getReplayList(m_replay_array, m_replay_filter);
        changeReplay(true, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
      }
    }
  }

  function pollCorrectList(_key) {
    local _num = ((m_replay_page - 1) * 10) + m_cursor_list - 1;

    if (m_replay_list.len() > _num) {
      // select replay
      if (m_input.keyPressed(KEY.A)) {
        if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
          local _n = m_replay_list[_num].num;
          if (load_replaydata(m_title_ctrl, _n)) {
            s_rep_filter_listno = _num;
            ::g_replay_back_menu = REPLAY_BACK_REPLAYMENU;
            ::g_menu_sound.on_decide();
          } else {
            ::g_menu_sound.on_ng();
          }
        } else {
          local _n = m_replay_list[_num].num;
          if (save_replaydata(m_title_ctrl, _n)) {
            m_auto_select_save = false;
            ::g_menu_sound.on_decide();
          } else {
            ::g_menu_sound.on_back();
          }
        }
      }

      // delete replay
      local _del = false;
      local _mot = m_mot_replay[m_tab_select].getLayerMotion("icon_04");
      if (m_input.key(KEY.X)) {
//KEY_Xを押してる間カーソル移動できなくします
        _key = false;

        if (!m_delete_time) {
          ::g_menu_sound.on_long_press();
          if (_mot) _mot.setVariable("state", 4);
        }
        if (m_replay_list.len() > _num) {
          m_delete_time++;
          if (m_delete_time > REPLAY_DELETE_MAX_TIME) {
            if (_mot) _mot.setVariable("state", 2);
            m_delete_time = 0;
            _del = true;
          }
        } else {
          if (m_delete_time) {
            if (_mot) _mot.setVariable("state", 2);
            m_delete_time = 0;
            ::g_menu_sound.on_ng();
          }
        }
      } else {
        if (_mot) _mot.setVariable("state", 2);
        if (m_delete_time) {
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
          m_delete_time = 0;
        }
      }
      if (_del) {
        local _n = m_replay_list[_num].num;
        if (delete_replaydata(_n)) {
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
          ::g_menu_sound.on_decide();
          local _dialog = MotionDialogInfo();
          _dialog.init(DIALOG_INFO_REPLAYDATA_DELETE, 0);
          _dialog.direct_open();
          wait(90);
          while (true) {
            if (!m_input.key(KEY.X))
              break;
            wait(0);
          }
          _dialog.close();
          _dialog = null;
          changeReplay(false, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
          m_delete_time = 0;
        }
      }

      // lock replay
      if (m_input.keyPressed(KEY.Y)) {
        local _n = m_replay_list[_num].num;
        local _lockResults = lockReplay(_n);
        if (_lockResults & REPLAY_LOCK_EXISTS_REPLAY) {
          // 対象リプレイあり
          if (_lockResults & REPLAY_LOCK_IS_CHANGED_LOCK) {
            // 対象リプレイのロック状態を変更した
            ::g_menu_sound.on_decide();
            changeReplay(false, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
          }
        } else {
          // 対象リプレイなし
          ::g_menu_sound.on_ng();
        }
      }
    } else {
      if (m_input.keyPressed(KEY.A | KEY.X | KEY.Y))
        ::g_menu_sound.on_ng();
    }

    return _key;
  }

  function pollCancel() {
    if (m_input.keyPressed(KEY.B)) {
      ::g_menu_sound.on_back();
      m_menu_level = m_menu_back;
      moveCursor();
      if (m_menu_level == REPLAY_LEVEL_FILTER) m_menu_back = -1;
    }
  }

  function pollAutoSave() {
    local _save = false;
    local _n = 0;

    if (getReplaySlot(m_replay_array) < REPLAY_RECORD_MAX) {
      for(_n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
        local _seg_num  = (_n - 1) / REPLAY_SEGMENT_SIZE;
        local _seg_type = ::get_replay_segment(_seg_num);
        local _struct = get_backup_struct(_seg_type)["root"];
        local _struct_array = _struct["_00_replay_data"];
        local _src = _struct_array[getReplayRecordId(_n)];
        if (!_src._00_header._00_version) {
          _save = true;
          break;
        }
      }
    }

    if (_save) {
      save_replaydata(m_title_ctrl, _n);
    } else {
      // 空きがなかった場合は、ロックされていない＆一番低いスコアのリプレイを上書き
      _n = getReplayAndLowScore();
      if (_n > 0) {
        save_replaydata(m_title_ctrl, _n);
        m_menu_level = -1;
      }
      else {
        /// XXX 以前のバージョンの処理
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_REPLAY_ALL_LOCKED);
        m_mot_bg.visible = true;
        m_mot_replay[REPLAY_TAB_MINE].visible = true;
        m_mot_replay[REPLAY_TAB_DOWN].visible = false;
        m_auto_select_save = true;
        m_auto_save = false;
      }
    }
  }

  function moveCursor(_key = false, _frame = 1.0) {
    if (m_menu_level == REPLAY_LEVEL_FILTER) {
      m_cursor_max = REPLAY_FILTER_MAX;
      m_cursor_num = m_cursor_filter;
    } else {
      m_cursor_max = REPLAY_LIST_MAX;
      m_cursor_num = m_cursor_list;
    }

    if (_key) {
      local _oldcur = m_cursor_num;
      if (m_input.keyPressed(KEY.UP)) {
        m_cursor_num--;
        if (m_cursor_num < 1) m_cursor_num = 1;
      }
      if (m_input.keyPressed(KEY.DOWN)) {
        m_cursor_num++;
        if (m_cursor_num > m_cursor_max) m_cursor_num = m_cursor_max;
      }
      if (_oldcur != m_cursor_num) ::g_menu_sound.on_move_cursor();

      if (m_menu_level != REPLAY_LEVEL_FILTER) {
        local _chg = false;
        local _key_page_up = KEY.L2;
        local _key_page_down = KEY.R2
        if (System.getSpec() == "nx") {
          _key_page_up = KEY.L;
          _key_page_down = KEY.R
        }
        if ((m_replay_chg & REPLAY_PAGE_UP) && (m_input.keyPressed(_key_page_up) ||
                   (System.getSpec() == "nx" && m_input.keyPressed(KEY.L3)) ) ) {
          m_replay_start -= 10;
          m_replay_page--;
          _chg = true;
        } else if ((m_replay_chg & REPLAY_PAGE_DOWN) && (m_input.keyPressed(_key_page_down) ||
                            (System.getSpec() == "nx" && m_input.keyPressed(KEY.R3)) ) ) {
          m_replay_start += 10;
          m_replay_page++;
          _chg = true;
        }
        if (_chg) {
          ::g_menu_sound.on_decide();
          changeReplay(true, m_tab_select, m_replay_start, m_replay_cnt, m_replay_array, m_replay_filter);
        }
      }

    }
    m_cursor_trg = m_cursor_num.tofloat();
    m_cursor_pos += (m_cursor_trg - m_cursor_pos) / _frame;

    if (m_menu_level == REPLAY_LEVEL_FILTER) {
      m_cursor_filter = m_cursor_num;
      m_mot_filter.setVariable("cursor", m_cursor_pos);
    } else {
      m_cursor_list = m_cursor_num;
      m_mot_replay[m_tab_select].setVariable("cursor", m_cursor_pos);
    }
  }

  function lockReplay(_num) {
    local _seg_num  = (_num - 1) / REPLAY_SEGMENT_SIZE;
    local _seg_type = ::get_replay_segment(_seg_num);
    local _struct_data = get_backup_struct(_seg_type)["root"];
    local _struct_array = _struct_data["_00_replay_data"];
    local _struct = _struct_array[getReplayRecordId(_num)];
    local _ret = 0;

    if (!_struct._00_header._00_version) return _ret; // [補足] ifのネストを減らして見通しよくするためここでreturn

    _ret = _ret | REPLAY_LOCK_EXISTS_REPLAY;

    if (!(_struct._01_added_value._14_extra & REPLAY_FLAG_LOCK)) {
      // ロックされていない場合
//      local maxLockNum = REPLAY_SEGMENT_SIZE * BackupSegmentNum.EMU_REPLAY - 1;
      local maxLockNum = REPLAY_RECORD_MAX - 1;
      //printf(("■maxLockNum[%d]\n"), maxLockNum);
      if (m_replay_lock >= maxLockNum) {
        // ロック最大数以上でロックしようとした場合、ロックしない
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_ALL_REPLAY_CANNOT_LOCK);
        return _ret;
      } else {
        // 上記以外の場合、ロックする
        _struct._01_added_value._14_extra = _struct._01_added_value._14_extra | REPLAY_FLAG_LOCK;
        _ret = _ret | REPLAY_LOCK_IS_CHANGED_LOCK;
        return _ret;
      }
    } else {
      // ロックされていた場合、ロック解除する
      _struct._01_added_value._14_extra = _struct._01_added_value._14_extra & ~REPLAY_FLAG_LOCK;
      _ret = _ret | REPLAY_LOCK_IS_CHANGED_LOCK;
      return _ret;
    }
  }

  function lockIsChangeReplay(_array) {
    local ret = false;

    for(local _n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
      local _replay = _array[_n];
      local _seg = (_n - 1) / REPLAY_SEGMENT_SIZE;
      if (_replay)
        if (_replay._00_header._00_version) {
          local _lock = (_replay._01_added_value._14_extra & REPLAY_FLAG_LOCK) ? true : false;
          if (m_lock_org[_n - 1] != _lock) {
            m_update_segment[_seg] = true;
            ret = true;
          }
        }
    }

    return ret;
  }

  function local_replay_date_sort_func(_a, _b) {
    if (_a.date > _b.date)
      return -1;
    else if (_a.date < _b.date)
      return 1;
    else
      return 0;
  }

  function local_replay_score_sort_func(_a, _b) {
    if (_a.score > _b.score)
      return -1;
    else if (_a.score < _b.score)
      return 1;
    else
      return 0;
  }

  function getReplayList(_array, _filter) {
    local _replay_list = []; 
    
    foreach(_n, _replay in _array) {
      local _replay = _array[_n];
      local _add = true;

      if (_n == 0) continue;  // 0はテンポラリなので登録しない
      if (_replay) {
        if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
          if (_replay._00_header._00_version) {
            if (_filter.tab == REPLAY_FILTER_TAB_MINE) {
              if ((_replay._01_added_value._14_extra & REPLAY_FLAG_DOWN)) _add = false;
            } else 
            if (_filter.tab == REPLAY_FILTER_TAB_DOWN) {
              if (!(_replay._01_added_value._14_extra & REPLAY_FLAG_DOWN)) _add = false;
            }
            if (_filter.ship != REPLAY_FILTER_SHIP_ALL) {
              local _ship = m_title_ctrl.getFighterTypeFromRanking(_replay._01_added_value._12_char_id) + 1;
              if (_filter.ship != _ship) {
                _add = false;
              }
            }
            if (_filter.game != REPLAY_FILTER_GAME_ALL) {
              if ((_filter.game - 1) != _replay._01_added_value._10_submode) {
                _add = false;
              }
            }
            if (_filter.type != REPLAY_FILTER_TYPE_ALL) {
              if (_filter.type == REPLAY_FILTER_TYPE_LOCK) {
                if (!(_replay._01_added_value._14_extra & REPLAY_FLAG_LOCK)) {
                  _add = false;
                }
              }
              if (_filter.type == REPLAY_FILTER_TYPE_UNLOCK) {
                if ((_replay._01_added_value._14_extra & REPLAY_FLAG_LOCK)) {
                  _add = false;
                }
              }
            }
            if (_add) _replay_list.append({ num = _n, score = _replay._01_added_value._11_score, date = _replay._01_added_value._15_date});
          }
        } else 
        if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE || m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
          // 保存系は全部
          _replay_list.append({ num = _n, score = 0, date = "1990/01/01 00:00"});
        }
      }
    }

    if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
      if (_replay_list.len() > 0) {
        if (_filter.sort == REPLAY_SORT_DATE) {
          _replay_list.sort(local_replay_date_sort_func);
        } else 
        if (_filter.sort == REPLAY_SORT_SCORE) {
          _replay_list.sort(local_replay_score_sort_func);
        }
      }
    }

    if (m_viewer_mode == ReplayViwerTypes.VIEWER)
      m_replay_all = _replay_list.len();
    else
      m_replay_all = REPLAY_RECORD_MAX;

    return _replay_list;
  }

  function setReplayPage(_start, _cnt, _array, _list) {
    local _max = _list.len();
    local _net = null;
    local accountID = false;

    if (System.getSpec() == "ps4" && m_tab_select == REPLAY_TAB_DOWN) {
      ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
      _net = NetworkModule(null);
      if (_net != null && _net.initializeIDMapper() >= 0) accountID = true;
    }

    for(local _n = _start; _n < (_start + _cnt); _n++) {
      if (_max <= (_n - 1)) break;
      local _replay = _array[_list[_n  - 1].num];
      if (_replay) {
        if (_replay._00_header._00_version) {
          if (false && ::isDebugBuild()) {
            local _backup = BackupReplaydata(::g_backup_control);
            printf("======= list %03d =======\n", _n);
            _backup.check_header(_replay);
          }
      	  local _mode = _replay._01_added_value._10_submode;
      	  local _score = _replay._01_added_value._11_score;
      	  local _char_id = m_title_ctrl.getFighterTypeFromRanking(_replay._01_added_value._12_char_id);
      	  local _stage = _replay._01_added_value._13_stage;
      	  local _extra = _replay._01_added_value._14_extra;
      	  local _date = _replay._01_added_value._15_date;
      	  local _psnid = _replay._01_added_value._16_psnid;

          // AccountID -> OnlineID
          if (System.getSpec() == "ps4" && "_19_account_l" in _replay._01_added_value) {
            printf("account id : 0x%08x%08x\n", _replay._01_added_value._18_account_h, _replay._01_added_value._19_account_l);
            if (_replay._01_added_value._19_account_l != 0) {
              if (accountID == true) {
                while (true) {
                  local _online = _net.getAccountIdToOnlineId(_replay._01_added_value._18_account_h, _replay._01_added_value._19_account_l);
                  if ((typeof _online) != "string") {
                    wait();
                    continue;
                  }
                  if (_online.len() > 0) {
                    _psnid = _online;
                  }
                  break;
                }
              }
            }
          }

          setReplayData(m_tab_select, (_n - _start) + 1, _score, _char_id, _stage, _extra, _mode, _date, _psnid);
        } else {
          setReplayData(m_tab_select, (_n - _start) + 1, -1, 0, 0, 0, 0, null, null);
        }
      }
    }

    if (System.getSpec() == "ps4" && _net != null && accountID == true) {
      _net.finalizeIDMapper();
      ::g_menu_nowloading.close();
    }

    setPageKeyInfo(true);
  }

  function getReplaySlot(_array) {
    local ret = 0;

    for(local _n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
      local _replay = _array[_n];
      if (_replay)
        if (_replay._00_header._00_version) ret++;
    }

    return ret;
  }

  function getReplayLock(_array) {
    local ret = 0;

    for(local _n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
      local _replay = _array[_n];
      if (_replay)
        if ((_replay._01_added_value._14_extra & REPLAY_FLAG_LOCK)) ret++;
    }

    return ret;
  }

  function local_low_score_sort_func(_a, _b) {
    if (_a.score < _b.score)
      return -1;
    else if (_a.score > _b.score)
      return 1;
    else
      return 0;
  }

  function getReplayAndLowScore() {
    local _n;
    local _list = [];

    // 登録できるリプレイのリストを作成
    for(_n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
      local _seg_num  = (_n - 1) / REPLAY_SEGMENT_SIZE;
      local _seg_type = ::get_replay_segment(_seg_num);
      local _struct = get_backup_struct(_seg_type)["root"];
      local _struct_array = _struct["_00_replay_data"];
      local _src = _struct_array[getReplayRecordId(_n)];
      if (_src._00_header._00_version) {
        if ((_src._01_added_value._14_extra & REPLAY_FLAG_LOCK)) continue;
        _list.append({ num = _n, score = _src._01_added_value._11_score });
      }
    }
    // リストがあればスコア昇順ソートして、0番の番号を取得
    if (_list.len() > 0) {
      _list.sort(local_low_score_sort_func);
      _n = _list[0].num;
      printf(">>>>>>>> overwrite replay num %d\n", _n);
    } else {
      // なければ保存できないのでエラーを返す
      // （本来全LOCKできない仕様のためここには来ない）
      _n = -1;
    }

    return _n;
  }

  function changeReplay(_cur, _tab, _start, _cnt, _replay_array, _filter) {
    for (local i = 1; i <= REPLAY_LIST_MAX; i++) {
      setReplayData(m_tab_befor, i, -1, 0, 0, 0, 0, null, null);
      setReplayData(m_tab_select, i, -1, 0, 0, 0, 0, null, null);
    }

    if (_cur) {
      m_cursor_num = 1;
      m_cursor_pos = 0.0;
      m_cursor_trg = m_cursor_num.tofloat();
      moveCursor();
    }

    setPageKeyInfo();
    selectTab(true);
    m_replay_list = getReplayList(_replay_array, _filter);
    m_replay_slot = getReplaySlot(_replay_array);
    m_replay_lock = getReplayLock(_replay_array);
    setInfoHeader(_tab, m_replay_slot, m_replay_lock, m_replay_filter);
    setReplayPage(_start, _cnt, _replay_array, m_replay_list);
  }

  function initBoard() {
    local _mot;

    initTab();

    for(local _n = 1; _n <= REPLAY_RECORD_MAX; _n++) {
      local _replay = m_replay_array[_n];
      if (_replay)
        if ((_replay._01_added_value._14_extra & REPLAY_FLAG_LOCK)) m_lock_org.append(true);
        else m_lock_org.append(false);
    }

    local bounds = System.getScreenBounds();
    local _scr_w = bounds.width;
    local _scr_h = bounds.height;
    _scr_w = _scr_w.tofloat() / SCREEN_XSIZE;
    _scr_h = _scr_h.tofloat() / SCREEN_YSIZE;

    for (local i = 0; i < m_indicator_name.len(); i++) {
      m_mot_replay[m_tab_select].setVariable(format("aki_%02d", i + 1), 2);
      m_mot_replay[m_tab_select].progress(0);
      _mot = m_mot_replay[m_tab_select].getLayerMotion(format("set%02d_state_data", i + 1));
      local _l = _mot.getLayerGetter("name_area");
      local x = _l.left - ((_l.shape.right - _l.shape.left) / 2) - (8 * _scr_w);
      local y = _l.top - ((_l.shape.bottom - _l.shape.top) / 2) + (6 * _scr_h);
      m_indicator_name[i] = IndicatorFitMaxWidth(m_layerBase, m_motionRsc.find(m_fontPath), 275);
      m_indicator_name[i].setCoord(x, y);
      m_indicator_name[i].visible = false;
      m_mot_replay[m_tab_select].setVariable(format("aki_%02d", i + 1), 0);
    }

    m_replay_slot = getReplaySlot(m_replay_array);
    m_replay_lock = getReplayLock(m_replay_array);

    setInfoHeader(m_tab_select, m_replay_slot, m_replay_lock, m_replay_filter);
  }

  function initTab() {
    local _mot;
    local _name = [
      "my_replay",
      "download_replay",
    ];

    foreach (_n in _name) {
      _mot = m_mot_bg.getLayerMotion(_n);
      _mot.setVariable("select", 1);
    }

    for(local _n = 1; _n <= REPLAY_LIST_MAX; _n++) {
      setReplayData(m_tab_select, _n, -1, 0, 0, 0, 0, null, null);
    }
  }

  function selectTab(_sel = false) {
    local _mot, _out, _in;
    local _name = [
      "my_replay",
      "download_replay",
    ];
 
    if (_sel) {
      _out = 3;
      _in = 2;
    } else {
      _out = 1;
      _in = 0;
    }

    if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
      _mot = m_mot_bg.getLayerMotion(_name[m_tab_befor]);
      _mot.setVariable("select", _out);
      _mot = m_mot_bg.getLayerMotion(_name[m_tab_select]);
      _mot.setVariable("select", _in);
      m_mot_replay[m_tab_befor].visible = false;
      m_mot_replay[m_tab_select].visible = true;
    } else
    if (m_viewer_mode == ReplayViwerTypes.SAVE_MINE) {
      m_mot_bg.setVariable("replay_save", 1);
    } else
    if (m_viewer_mode == ReplayViwerTypes.SAVE_DOWNLOAD) {
      m_mot_bg.setVariable("replay_save", 2);
    }

    m_tab_befor = m_tab_select;
  }

  function initFilterMenu() {
    m_mot_filter.visible = true;
    m_is_filter = true;

    setFilterMenu();
  }

  function setFilterMenu() {
    local _mot;

    _mot = m_mot_filter.getLayerMotion("set01_state");
    setFilterColumn(_mot, REPLAY_FILTER_START_TAB + m_replay_filter.tab, REPLAY_FILTER_START_TAB, REPLAY_FILTER_MAX_TAB);
    _mot = m_mot_filter.getLayerMotion("set02_state");
    setFilterColumn(_mot, REPLAY_FILTER_START_GAME + m_replay_filter.game, REPLAY_FILTER_START_GAME, REPLAY_FILTER_MAX_GAME);
    _mot = m_mot_filter.getLayerMotion("set03_state");
    setFilterColumn(_mot, REPLAY_FILTER_START_SHIP + m_replay_filter.ship, REPLAY_FILTER_START_SHIP, 
                          REPLAY_FILTER_MAX_SHIP - ( m_replay_filter.game == REPLAY_FILTER_GAME_ARCADE ? 1 : 0));
    _mot = m_mot_filter.getLayerMotion("set04_state");
    setFilterColumn(_mot, REPLAY_FILTER_START_TYPE + m_replay_filter.type, REPLAY_FILTER_START_TYPE, REPLAY_FILTER_MAX_TYPE);
    _mot = m_mot_filter.getLayerMotion("set05_state");
    setFilterColumn(_mot, REPLAY_FILTER_START_SORT + m_replay_filter.sort, REPLAY_FILTER_START_SORT, REPLAY_FILTER_MAX_SORT);
  }

  function setInfoHeader(_tab, _slot, _lock, _filter) {
    local _touroku_num_name = [
      "touroku_xx0",
      "touroku_x0x",
      "touroku_0xx",
    ];
    local _lock_num_name = [
      "rokc_xx0",
      "rock_x0x",
      "rock_0xx",
    ];
    local _aki_num_name = [
      "aki_xx0",
      "aki_x0x",
      "aki_0xx",
    ];
    local _gmode = [
      0, 1, 3, 2, 4,
    ];
    local _mot;

    _mot = m_mot_replay[_tab].getLayerMotion("replay_slot");
    // 登録済みスロット
    setNumberMot(_slot, _touroku_num_name, _mot);
    // ロック中スロット
    setNumberMot(_lock, _lock_num_name, _mot);
    // 空きスロット
    setNumberMot(REPLAY_RECORD_MAX - _slot, _aki_num_name, _mot);

//ソートタイプの表示、レイヤーが別になっていた
    _mot = m_mot_replay[_tab].getLayerMotion("sort_type");
    if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
      if (_mot) _mot.setVariable("sort_type", _filter.sort);
    } else {
      if (_mot) _mot.setVariable("sort_type", REPLAY_SORT_NONE);
    }
 
    if (m_viewer_mode == ReplayViwerTypes.VIEWER) {
      // ゲームモード
      _mot = m_mot_replay[_tab].getLayerMotion("mode_replay");
      _mot.setVariable("mode_replay", _gmode[_filter.game]);
      // 自機
      _mot = m_mot_replay[_tab].getLayerMotion("fighter");
      _mot.setVariable("fighter_filter", _filter.ship);
      // フィルタータイプ
      _mot = m_mot_replay[_tab].getLayerMotion("replay_type");
      _mot.setVariable("replay_type_filter", _filter.type + 2);//未使用のトロフィーフレンドぶん＋２
    }
 }

  function setPageKeyInfo(_f = false) {
    local _mot = m_mot_replay[m_tab_select].getLayerMotion("l2r2_button");
    local _key_info = [
      REPLAY_PAGE_NONE,
      REPLAY_PAGE_L2,
      REPLAY_PAGE_R2,
      REPLAY_PAGE_L2R2,
    ];

    m_replay_chg = 0;
    if (_f == true) {
      if (m_replay_page > 1) m_replay_chg = m_replay_chg | REPLAY_PAGE_UP;
      if (m_replay_all > (m_replay_page * REPLAY_LIST_MAX)) m_replay_chg = m_replay_chg | REPLAY_PAGE_DOWN;
    }

    if (_mot) _mot.setVariable("l2r2_button", _key_info[m_replay_chg]);
  }

  function setReplayData(_tab, _num, _score, _char_id, _stage, _extra, _mode, _date, _psnid) {
    local _set_mot;

    if (_score < 0) {
      m_mot_replay[_tab].setVariable(format("aki_%02d", _num), 0);
      if (m_indicator_name[_num - 1]) m_indicator_name[_num - 1].visible = false;
      return;
    }

    printf(">>>>>>> replay data %2d, %10d, %02d : %02d, %x, %d, %s, %s\n", _num, _score, _char_id, _stage, _extra, _mode, _date, _psnid)

//sort ダウンロードリプレイのスコアとID切り替えらしい
    if (_tab == REPLAY_TAB_MINE) {
      m_mot_replay[_tab].setVariable("sort", 0);
      m_indicator_name[_num - 1].visible = false;
    } else {
      m_mot_replay[_tab].setVariable("sort", 1);
      m_indicator_name[_num - 1].visible = true;
    }

    m_mot_replay[_tab].setVariable(format("aki_%02d", _num), 2);
    m_mot_replay[_tab].progress(0);
    _set_mot = m_mot_replay[_tab].getLayerMotion(format("set%02d_state_data", _num));

//クリア？ TODO
//    if (_stage != 14) {
      _set_mot.setVariable("font_color", 0);
//    } else {
//      _set_mot.setVariable("font_color", 1);
//    }

    setScore(_score, _set_mot);
    setName(_num, _psnid);
    setStage(_stage, _set_mot);
    setChara(_char_id, _set_mot);
    setIcon(_extra, _mode, _set_mot);
    setDate(_date, _set_mot);
  }

  function setScore(_score, _mot) {
    local _num_name = [
      "score_xxxxxxxxx0",
      "score_xxxxxxxx0x",
      "score_xxxxxxx0xx",
      "score_xxxxxx0xxx",
      "score_xxxxx0xxxx",
      "score_xxxx0xxxxx",
      "score_xxx0xxxxxx",
      "score_xx0xxxxxxx",
      "score_x0xxxxxxxx",
      "score_0xxxxxxxxx",
    ];

    setNumberMot(_score, _num_name, _mot);
  }

  function setName(_num, _name) {
    if (m_indicator_name[_num - 1]) {
//幅が調整されているかもしれないので、いったんクリアします
      m_indicator_name[_num - 1].print("");
      m_indicator_name[_num - 1].setFontScaleX(1.0);
      m_indicator_name[_num - 1].print(_name);
    }
  }

  function setStage(_stage, _mot) {
    local _st = _stage;
    if (_st >= 24) _st--;
    _mot.setVariable("stage", _st);
  }

  function setChara(_char_id, _mot) {
    local _chr_mot;
    local _char = 0;

    _char = _char_id;
    _chr_mot = _mot.getLayerMotion("fighter");
    _chr_mot.setVariable("replay_fighter", _char);
  }

  function setIcon(_extra, _mode, _mot) {
    // ロック
    _mot.setVariable("icon_0xx", 0);
    if ((_extra & REPLAY_FLAG_LOCK)) _mot.setVariable("icon_0xx", 1);

    _mot.setVariable("icon_x0x", 0);
    if ((_extra & REPLAY_FLAG_TROPHY)) _mot.setVariable("icon_x0x", 1);

    local _gmode = [
      REPLAY_FILTER_GAME_ARCADE,
      REPLAY_FILTER_GAME_SEASY,
      REPLAY_FILTER_GAME_PREMIUM,
      REPLAY_FILTER_GAME_CUSTOM,
    ];

    _mot.setVariable("icon_xx0", _gmode[_mode]);
  }

  function setDate(_date, _mot) {
    if (_date.len() < 16)
      _date = "1900/01/01 00:00";

    local _num_min = [
      "date_xxxx_xx_xx_xx_x0",
      "date_xxxx_xx_xx_xx_0x",
    ];
    local _num_hour = [
      "date_xxxx_xx_xx_x0_xx",
      "date_xxxx_xx_xx_0x_xx",
    ];
    local _num_day = [
      "date_xxxx_xx_x0_xx_xx",
      "date_xxxx_xx_0x_xx_xx",
    ];
    local _num_month = [
      "date_xxxx_x0_xx_xx_xx",
      "date_xxxx_0x_xx_xx_xx",
    ];
    local _num_year = [
      "date_xxx0_xx_xx_xx_xx",
      "date_xx0x_xx_xx_xx_xx",
      "date_x0xx_xx_xx_xx_xx",
      "date_0xxx_xx_xx_xx_xx",
    ];
    local _ye = _date.slice( 0,  4);
    local _mo = _date.slice( 5,  7);
    local _da = _date.slice( 8, 10);
    local _hr = _date.slice(11, 13);
    local _mn = _date.slice(14, 16);

    setNumberMot(_mn.tointeger(), _num_min,   _mot, true);
    setNumberMot(_hr.tointeger(), _num_hour,  _mot, true);
    setNumberMot(_da.tointeger(), _num_day,   _mot, true);
    setNumberMot(_mo.tointeger(), _num_month, _mot, true);
    setNumberMot(_ye.tointeger(), _num_year,  _mot, true);
  }

  function setNumberMot(_num, _name, _mot, _f = false) {
    local _num_mot;

    foreach (i, _n in _name) {
      _num_mot = _mot.getLayerMotion(_n);
      if (_num >= 0) {
        if (_f || i == 0 || _num > 0)
          _num_mot.setVariable("num", _num % 10);
        else
          _num_mot.setVariable("num", REPLAY_NUM_GRAY);
        _num /= 10;
      } else {
        _num_mot.setVariable("num", REPLAY_NUM_NONE);
      }
    }
  }

  function setFilterColumn(_mot, _num, _start, _max) {
    _mot.setVariable("setting", _num);

    if (_start != _max) {
      if (_num == _start)
        _mot.setVariable("sankaku", 1);
      else if (_num == _max)
        _mot.setVariable("sankaku", 3);
      else
        _mot.setVariable("sankaku", 2);
    } else {
      _mot.setVariable("sankaku", 0);
    }
  }

};
