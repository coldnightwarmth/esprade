//----------------------------------------------------------------------
// ランキングビュワー
//----------------------------------------------------------------------

// フィルタ記憶情報（主にバイパス用）
s_rank_filter_tab    <- null;   // タブ（all / local）
s_rank_filter_mode   <- null;   // モード（arcade～customTA）
s_rank_filter_ship   <- null;   // 自機
s_rank_filter_listno <- null;   // 選択した番号

// リプレイダウンロード時の保存用
s_replay_mode  <- null;
s_replay_score <- null;
s_replay_char  <- null;
s_replay_stage <- null;
s_replay_extra <- null;
s_replay_date  <- null;
s_replay_psnid <- null;

c_test_access_once_per_view <- true;

const RANKING_GET_NX_MAX = 100;

// ----

class RankingViewer extends RankingViewerBase {

  m_input         = null;
  m_repeat_setter = null;

  m_mot_bg      = null;
  m_mot_ranking = null;

  m_tab_befor  = null;
  m_tab_select = null;
  m_tab_local  = null;

  m_entry_list  = null;
  m_entry_all   = null;
  m_entry_page  = null;
  m_entry_chg   = null;
  m_entry_max   = null;
  m_entry_start = null;
  m_entry_cnt   = null;

  m_cursor_top = null;
  m_cursor_num = null;
  m_cursor_max = null;
  m_cursor_pos = null;
  m_cursor_trg = null;

  m_cursor_offset = null;

  m_sec_cursor_pos = null;
  m_sec_cursor_trg = null;

  m_indicator_name = null;

  m_download_entry = null;

  m_skip_time_l = null;
  m_skip_time_r = null;

  m_window_filter   = null;
  m_window_modesel  = null;
  m_window_shipsel  = null;
  m_window_personal = null;

  m_is_first = null;

  m_ret_replay = null;

  m_filter_mode  = null;
  m_filter_ship  = null;
  m_filter_id = [
    LEADERBOARD_PLAYER_FILTER_ALL,
    LEADERBOARD_PLAYER_FILTER_FRIEND,
    LEADERBOARD_PLAYER_FILTER_MINE,   // ローカル/ALL
    LEADERBOARD_PLAYER_FILTER_MINE,   // ローカル/STAGE
    LEADERBOARD_PLAYER_FILTER_MINE,   // ローカル/SECTION
  ];

  m_section_bank  = null;
  m_section_max   = null;
  m_section_total  = null;

  m_localranking_save = null;
  m_delete_time = null;

  function constructor(_emu_task) {
    printf("RankingViewer : constructor.\n");

    m_emu_task = _emu_task;
    m_title_ctrl = _emu_task.getStandaloneControl();

    m_input = ::g_input;
    m_repeat_setter = m_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
  }

  function init() {
    m_tab_local = RANKING_TAB_LOCALL;


//NXはランキング登録同様にネット接続状態で判定する、ローカルランキングを見るだけならNET接続ダイアログが出ない
    if ((System.getSpec() == "ps4" && ranking_is_network_ok_with_sign_in()) ||
        (System.getSpec() == "nx" && SystemEtc.isConnectedNetworkEx()) ) {

      m_tab_select = RANKING_TAB_NET;
      m_tab_befor  = m_tab_local;

      local _title_prof = ::get_current_title_prof();
      if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {

//g_network_status のために、checkNetwork
        if (::g_network_status != NETWORK_STATUS_SIGNIN) {
          ::checkNetwork(m_title_ctrl, m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[RANKING_MODE_CUSTOM], LEADERBOARD_PLAYER_FILTER_ALL, false);
        }
      }
    } else {
      m_tab_select = m_tab_local;
      m_tab_befor  = RANKING_TAB_NET;
    }

//レイヤーのスムージング追加
    m_layerBase.smoothing = true;
    m_layerOverrap.smoothing = true;

    m_mot_bg = Motion(m_layerBase);
    m_mot_bg.chara = "bg";
    m_mot_bg.motion = "stand";
    m_mot_bg.visible = true;
    m_mot_bg.progress(0);

    m_mot_ranking = array(RANKING_TAB_MAX, null);

    m_mot_ranking[RANKING_TAB_NET] = Motion(m_layerBase);
    m_mot_ranking[RANKING_TAB_NET].chara = "ranking";
    m_mot_ranking[RANKING_TAB_NET].motion = "stand";
    m_mot_ranking[RANKING_TAB_NET].visible = true;
    m_mot_ranking[RANKING_TAB_NET].progress(0);

    m_mot_ranking[RANKING_TAB_LOCALL] = Motion(m_layerBase);
    m_mot_ranking[RANKING_TAB_LOCALL].chara = "ranking_local";
    m_mot_ranking[RANKING_TAB_LOCALL].motion = "stand";
    m_mot_ranking[RANKING_TAB_LOCALL].visible = false;
    m_mot_ranking[RANKING_TAB_LOCALL].progress(0);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_mot_ranking[RANKING_TAB_NET].setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_mot_ranking[RANKING_TAB_LOCALL].setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }

    m_mot_ranking[RANKING_TAB_NET].setVariable("no_record", 1);
    m_mot_ranking[RANKING_TAB_LOCALL].setVariable("no_record", 1);

    m_menu_level   = RANKING_LEVEL_FILTER;
    m_mode_ranking = RANKING_MODE_ARCADE;

    m_filter_ship  = RANKING_SHIP_ALL;
    m_filter_mode  = m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[m_mode_ranking];

    m_entry_start = 1;
    m_entry_cnt = RANKING_LIST_MAX;
    m_cursor_top = 2;
    m_cursor_num = m_cursor_top;

    m_cursor_offset = 0;


    m_cursor_max = 1;

//表示カーソルポジション
    m_cursor_pos = 2.0;
//カーソル移動先
    m_cursor_trg = 2.0;

    m_sec_cursor_pos = array(2, 0.0);
    m_sec_cursor_trg = array(2, 0.0);
    m_indicator_name = array(RANKING_LIST_MAX, null);
    m_download_entry = null;
    m_is_first = true;
    m_ret_replay = false;
    m_entry_chg = 0;
    m_skip_time_l = 0;
    m_skip_time_r = 0;
    m_section_bank = 3;
    m_section_max = 0;
    m_section_total = 0;

    m_localranking_save = false;
    m_delete_time = 0;

    m_title_ctrl.m_ranking_replay = true;

    // バイパスならページ、カーソル関係を設定しなおし
    if (::g_replay_end_bypass) {
      m_menu_level   = RANKING_LEVEL_LIST;
      m_menu_back    = RANKING_LEVEL_FILTER;
      m_tab_select   = s_rank_filter_tab;
      m_tab_befor    = s_rank_filter_tab == m_tab_local ? RANKING_TAB_NET : m_tab_local;
      m_mode_ranking = s_rank_filter_mode;
      m_filter_ship  = s_rank_filter_ship;
      m_filter_mode  = m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[m_mode_ranking];
    }

    initBoard();
    selectTab();

    // バイパスならここでページ構成
    if (::g_replay_end_bypass) {
      initRanking(m_title_ctrl, false, m_filter_mode, LEADERBOARD_PLAYER_FILTER_ALL);
      m_entry_start = 1;
      m_entry_cnt = RANKING_LIST_MAX;
      changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
      m_cursor_num = s_rank_filter_listno;
      m_cursor_trg = m_cursor_num.tofloat();
    }

    moveCursor();
  }

  function exit() {
//セーブは削除と同時に行うようにしました

    m_repeat_setter = null;
  }

  function poll() {
    ::util_update_button_motion( m_mot_ranking[RANKING_TAB_NET] );
    ::util_update_button_motion( m_mot_ranking[RANKING_TAB_LOCALL] );

    local _key = false;

    switch (m_menu_level) {
      case RANKING_LEVEL_FILTER:
        if (pollSelectFilter()) return;
        break;
      case RANKING_LEVEL_LIST:
        m_cursor_max = m_entry_max + 1; // +1 はヘッダー分
        pollSelectTab();
        _key = pollCorrect(true);
        break;
      case RANKING_LEVEL_DETAIL:
        if (pollDetail()) return;
        break;
      default:
        break;
    }

    moveCursor(_key, 3.5);
    pollCancel();

    return m_ret_replay;
  }

  function pollCorrect(_key) {
    if (m_input.keyPressed(KEY.A)) {
//NX 11以上でもダウンロードできる
      if (m_cursor_num > 1 && (System.getSpec() == "nx" || m_cursor_num <= RANKING_CURSOR_MAX)) {
        if (m_tab_select == RANKING_TAB_NET) {  // ネットランキングか？

          local _net_ok = true;
//NX ネット非接続状態になっていたら、ダウンロードそのものを行いません
          if (System.getSpec() == "nx") {
            if ( SystemEtc.isConnectedNetwork() == false ) {
              ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
              wait(0);
              _net_ok = false;

//フィルターまで戻ります
              m_menu_level =  RANKING_LEVEL_FILTER;
              m_menu_back = -1;
              m_is_first = true;
            }
          }

//          if (!::ugc_error_dialog()) {
          if (_net_ok && ::g_ranking_manager && ::g_ranking_ctrl && !::ugc_error_dialog()) {

            local _e = null;
            if (c_test_access_once_per_view)//単一ボード取得
              _e = m_entry_list[0];
            else
              _e = m_entry_list[m_filter_ship];

            if (_e[m_cursor_num - m_cursor_top].m_has_attachment) {
              ::g_menu_sound.on_decide();
              local _entry = getEntrySelect(m_cursor_num - m_cursor_top);
              if (_entry && _entry.len() > 0) {
                local _replay = ::g_ranking_ctrl.download_replay_get_data(m_filter_mode, _entry[0][0]);
                if (_replay) {
                  ::g_replay_end_bypass = false;  // バイパス経由してしまう可能性があるのでここでクリア
                  ::g_replay_download = _replay.root;
                  // 情報をリプレイ用に保存
                  s_replay_mode  = m_title_ctrl.m_replay_mode;
                  s_replay_score = m_title_ctrl.m_replay_score;
                  s_replay_char  = m_title_ctrl.m_replay_char;
                  s_replay_stage = m_title_ctrl.m_replay_stage;
                  s_replay_extra = m_title_ctrl.m_replay_extra;
                  s_replay_date  = m_title_ctrl.m_replay_date;
                  s_replay_psnid = m_title_ctrl.m_replay_psnid;
                  m_title_ctrl.m_replay_mode  = m_mode_ranking;
                  m_title_ctrl.m_replay_score = ::g_replay_download._01_added_value._11_score;
                  m_title_ctrl.m_replay_char  = ::g_replay_download._01_added_value._12_char_id;
                  m_title_ctrl.m_replay_stage = ::g_replay_download._01_added_value._13_stage;
                  m_title_ctrl.m_replay_extra = ::g_replay_download._01_added_value._14_extra | REPLAY_FLAG_DOWN;
                  m_title_ctrl.m_replay_date  = ::g_replay_download._01_added_value._15_date;
                  m_title_ctrl.m_replay_psnid = _entry[0][0].m_player_name;
                  // SIE AccountID は PS4のみ
                  if (System.getSpec() == "ps4") {
                    if ("_18_account_h" in ::g_replay_download._01_added_value) {
                      m_title_ctrl.m_replay_account_h = ::g_replay_download._01_added_value._18_account_h;
                    }
                    if ("_19_account_l" in ::g_replay_download._01_added_value) {
                      m_title_ctrl.m_replay_account_l = ::g_replay_download._01_added_value._19_account_l;
                    }
                  }
                  mode_replayviewer(ReplayViwerTypes.SAVE_DOWNLOAD);
                  m_title_ctrl.m_replay_mode  = s_replay_mode;
                  m_title_ctrl.m_replay_score = s_replay_score;
                  m_title_ctrl.m_replay_char  = s_replay_char;
                  m_title_ctrl.m_replay_stage = s_replay_stage;
                  m_title_ctrl.m_replay_extra = s_replay_extra;
                  m_title_ctrl.m_replay_date  = s_replay_date;
                  m_title_ctrl.m_replay_psnid = s_replay_psnid;
                  ::g_replay_download = null;
                } else {
                  ::g_menu_sound.on_ng();
                }
              } else {
                ::g_menu_sound.on_ng();
              }

//NXは再取得しません（changeRanking に スクロールリセットが入っている）
if (System.getSpec() != "nx") {
              local _cur = m_cursor_num;
//ランキングボード種別（m_filter_mode）を正確にセットして取得します
              changeRanking(false, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
              if (m_tab_select == RANKING_TAB_NET) {
                m_cursor_num = _cur;
              } else {
                m_cursor_num = m_cursor_top;
              }
              m_cursor_pos = 0.0;
              m_cursor_trg = m_cursor_num.tofloat();
              moveCursor();
}
            } else {
              ::g_menu_sound.on_ng();
            }
          }
        }
      } else {
        ::g_menu_sound.on_ng();
      }
    }

    if (m_tab_select == RANKING_TAB_NET) {
      if (m_input.keyPressed(KEY.X)) {
        ::g_menu_sound.on_decide();


          local _net_ok = true;
//NX ネット非接続状態になっていたら、ダウンロードそのものを行いません
          if (System.getSpec() == "nx") {
            if ( SystemEtc.isConnectedNetwork() == false ) {
              ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
              wait(0);
              _net_ok = false;

//フィルターまで戻ります
              m_menu_level =  RANKING_LEVEL_FILTER;
              m_menu_back = -1;
              m_is_first = true;
            }
          }

if (_net_ok) {
        local _ret = getEntryMine();
        local _entry = null;
        if (_ret && _ret.len() > 0 && _ret[0]) {
          _entry = _ret[0][0]
          printf(">>>>>>> my ranking data\n");
          local _rank = _entry.m_ranking_no - 1;

if (System.getSpec() == "nx") {
//１０００位以上はchangeRankingだとまずい
          if (_rank >= 1000) _rank = 0;

          m_entry_page = (_rank / 100) * 10 + 1;
          m_entry_start = (_rank / 100) * 100 + 1;
} else {
          m_entry_page = (_rank / 10) + 1;
          m_entry_start = (_rank / 10) * 10 + 1;
}
          m_entry_cnt = RANKING_LIST_MAX;
//NX は changeRanking内で100にされている

          printf("ranking no %d(%d) / %d / %d / %d\n", _rank, _entry.m_ranking_no, m_entry_start, m_entry_cnt, m_entry_page);
/*
if (System.getSpec() == "nx" && _rank >= 1000) {
          changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[2], m_filter_ship);
} else {
*/
          changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
/*
}
*/

if (System.getSpec() == "nx") {
/*
  if (_rank >= 1000) {
          m_cursor_num = m_cursor_top;
          m_cursor_offset = 0;
          m_cursor_trg = (m_cursor_num - m_cursor_offset).tofloat();

          m_entry_page = 1;
  } else {
*/
          m_cursor_num = (_rank % 100) + m_cursor_top;
          m_cursor_trg = (m_cursor_num - m_cursor_offset).tofloat();
          if (m_cursor_num - m_cursor_top > 9) m_cursor_offset = (m_cursor_num - m_cursor_top) - 9;
/*
  }
*/
//printf("m_cursor_num = %d m_cursor_offset = %d\n\n",m_cursor_num,m_cursor_offset);

          setRankingPage(m_filter_ship);
          moveCursor();
} else {
          m_cursor_num = (_rank % 10) + m_cursor_top;
          m_cursor_trg = m_cursor_num.tofloat();
          moveCursor();
}
        } else {
//自分が未登録、TOPへ、たぶん
          if (ranking_is_network_ok_with_sign_in()) {
//checkNetworkFirstを行わなくなったため、ランキングが必要になる場面では必ず行う
            local _title_prof = ::get_current_title_prof();
            if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {
//g_network_status のために、checkNetwork
              if (::g_network_status != NETWORK_STATUS_SIGNIN) {
                ::checkNetwork(m_title_ctrl, m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[RANKING_MODE_CUSTOM], LEADERBOARD_PLAYER_FILTER_ALL, false);
              }
            }

            printf(">>>>>>> my ranking data not found.\n");
            local _cur = m_cursor_num;
//ランキングボード種別（m_filter_mode）を正確にセットして取得します
            changeRanking(false, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
            if (m_tab_select == RANKING_TAB_NET) {
              m_cursor_num = _cur;
            } else {
              m_cursor_num = m_cursor_top;
            }
            m_cursor_pos = 0.0;
            m_cursor_trg = m_cursor_num.tofloat();
            moveCursor();
          } else {
            m_menu_level = RANKING_LEVEL_LIST;
            m_menu_back = RANKING_LEVEL_FILTER;
            ::g_menu_sound.on_ng();
          }
        }

}//nx net check

      }
    }

    if (m_tab_select == RANKING_TAB_LOCALL) {
      // delete ranking record
      local _del = false;
      local _mot = m_mot_ranking[m_tab_select].getLayerMotion("icon_01");
      local _entry = m_entry_list[m_filter_ship];
      if (m_input.key(KEY.X) && _entry.len() > 0) {
//KEY_Xを押してる間カーソル移動できなくします
        _key = false;
        if (!m_delete_time) {
          ::g_menu_sound.on_long_press();
          if (_mot) _mot.setVariable("state", 4);
        }
        local _entry = m_entry_list[m_filter_ship];
        local _num = m_cursor_num - m_cursor_top;
        if (_entry.len() > _num) {
          m_delete_time++;
          if (m_delete_time > RANKING_DELETE_MAX_TIME) {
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
        if (m_input.keyPressed(KEY.X)) ::g_menu_sound.on_ng();
      }
      if (_del) {
        local _entry = m_entry_list[m_filter_ship];
        local _num = m_cursor_num - m_cursor_top;
        if (::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).delete_record(_entry[_num].m_columns["0"].tointeger(), _entry[_num].m_score, _entry[_num].m_record_date)) {
          //::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).dump_ranking(0, (4 * 10 * 4));
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
          ::g_menu_sound.on_decide();

//オートセーブの実施タイミングを変更しました
          ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_RANKING);
          if (::g_systemdata.IsRequestedAutosave()) {
            ::g_systemdata.TryAutosave(false,false,true);   // AUTOセーブ ローカルランキング削除true
          }
          m_delete_time = 0;
          m_localranking_save = true;
          changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
        }
      }
    }

    if (m_input.keyPressed(KEY.Y)) {
      local _net_ok = true;
      if (m_tab_select == RANKING_TAB_NET) {
//NX ネット非接続状態になっていたら、詳細への移動は行わず、フィルターまで戻ります
          if (System.getSpec() == "nx") {
            if ( SystemEtc.isConnectedNetwork() == false ) {
              ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
              wait(0);
              _net_ok = false;

//フィルターまで戻ります
              m_menu_level =  RANKING_LEVEL_FILTER;
              m_menu_back = -1;
              m_is_first = true;
            }
          }
      }

//NX 11以上でも表示できるようにすべて表示します
      if (_net_ok && (m_cursor_num > 1 && (System.getSpec() == "nx" || m_cursor_num <= RANKING_CURSOR_MAX))) {
        ::g_menu_sound.on_decide();
        m_menu_back = RANKING_LEVEL_LIST;
        m_menu_level = RANKING_LEVEL_DETAIL;
        _key = false;
      }
    }

//何をやっているのか全く分からない、ガイドの表示？
    if (m_cursor_num > 1 && m_cursor_num <= RANKING_CURSOR_MAX) {
      if (m_tab_select == RANKING_TAB_NET) {
        local _entry = null;
        if (c_test_access_once_per_view)
          _entry = m_entry_list[0];
        else
          _entry = m_entry_list[m_filter_ship];

        local _cur = m_cursor_num;
        if (_entry && _entry.len() > (_cur - m_cursor_top)) {
          if (_entry[_cur - m_cursor_top].m_has_attachment) {
            m_mot_ranking[RANKING_TAB_NET].setVariable("guide_state", 0);
          } else {
            m_mot_ranking[RANKING_TAB_NET].setVariable("guide_state", 2);
          }
        }
      } else
      if (m_tab_select == RANKING_TAB_LOCALL) {
        m_mot_ranking[RANKING_TAB_LOCALL].setVariable("guide_state", 0);
      }
    }

    return _key;
  }

  function pollCancel() {
    if (m_input.keyPressed(KEY.B)) {
      ::g_menu_sound.on_back();
      m_menu_level = m_menu_back;
      if (m_menu_level == RANKING_LEVEL_LIST) m_menu_back = RANKING_LEVEL_FILTER;
    }
  }

  function pollSelectTab() {
//NXはLRによるタブ変更をなくします
    if (System.getSpec() == "nx") return;

//KEY_Xが押されている間はタブ変更できなくします
    if (m_input.key(KEY.X)) return;

    if (m_input.keyPressed(KEY.L) || m_input.keyPressed(KEY.R)) {
      if (m_tab_select == RANKING_TAB_NET) {
        ::g_menu_sound.on_move_tab();
        m_tab_select = m_tab_local;
      } else 
      if (m_tab_select == m_tab_local) {
        if (ranking_is_network_ok_with_sign_in()) {
//checkNetworkFirstを行わなくなったため、ランキングが必要になる場面では必ず行う
          local _title_prof = ::get_current_title_prof();
          if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {
//g_network_status のために、checkNetwork
            if (::g_network_status != NETWORK_STATUS_SIGNIN) {
              ::checkNetwork(m_title_ctrl, m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[RANKING_MODE_CUSTOM], LEADERBOARD_PLAYER_FILTER_ALL, false);
            }
          }

          ::g_menu_sound.on_move_tab();
          m_tab_select = RANKING_TAB_NET;
        }
      }
    }

    if (m_tab_select != m_tab_befor) {
      m_entry_page = 1;
      m_entry_start = 1;
      m_entry_cnt = 10;
      changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
      wait();
    }
  }

  function pollSelectFilter() {
    local ret = false;

    if (!m_window_filter) {
      local _sel_tab = m_tab_select;
      if (_sel_tab >= RANKING_TAB_LOCALL) _sel_tab = 1;
      m_window_filter = RankingFilter(_sel_tab, m_mode_ranking, m_filter_ship, m_layerOverrap);
      m_menu_back = -1;
      return true;
    }
    local _bak_tab = s_rank_filter_tab;
    m_window_filter.poll();
    if (m_window_filter.is_exit()) {
      if (!m_window_filter.is_cancel()) {
        local _mode = m_window_filter.getMode();

//m_is_first 初回のフィルター選択
//他のチェックで同じ場合、ネットアクセスをしていないらしい キャッシュ的動作
//        if (m_is_first || _bak_tab != s_rank_filter_tab || s_rank_filter_tab != RANKING_TAB_NET || m_mode_ranking != _mode || m_filter_ship != s_rank_filter_ship) {
//つまり、いらない
        {
          m_is_first     = false;
          m_tab_befor    = m_tab_select;
          m_tab_select   = s_rank_filter_tab == RANKING_TAB_NET ? RANKING_TAB_NET : m_tab_local;
          m_mode_ranking = _mode;

          printf("ranking info %d, %d, %d, %d, %d\n", s_rank_filter_ship, s_rank_filter_tab, m_tab_local, m_tab_select, m_tab_befor);

          m_filter_mode  = m_title_ctrl.TYPE_MODE_ARRAY_DEFAULT[m_mode_ranking];
          m_filter_ship  = s_rank_filter_ship;
          m_cursor_num   = s_rank_filter_listno + 1;
          m_cursor_max   = s_rank_filter_listno;
          m_cursor_pos   = s_rank_filter_listno.tofloat();
          m_cursor_trg   = m_cursor_pos;

//オンライン選択時だけinitRnking
          if (m_tab_select == RANKING_TAB_NET) {
            local _title_prof = ::get_current_title_prof();
            if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {

//再登録処理を呼びます、サインインチェックはこの中
//NXはこのなかでcheckNetwork
              try_register_ranking(m_title_ctrl);
            }

            if (!initRanking(m_title_ctrl, false, m_filter_mode, LEADERBOARD_PLAYER_FILTER_ALL)) {
              m_tab_select = m_tab_local;
            }
          }

          m_entry_page = 1;
          m_entry_start = 1;
          m_entry_cnt = RANKING_LIST_MAX;
          changeRanking(true, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
          ret = true;
        }
        m_menu_level   = RANKING_LEVEL_LIST;
        m_menu_back   = RANKING_LEVEL_FILTER;
      }
      m_window_filter.exit();
      m_window_filter = null;
    }

    return ret;
  }

//詳細のポーリング
  function pollDetail() {
    local ret = false;

    if (!m_window_personal) {
      local _entry = null;

      local _rank = (m_cursor_num - m_cursor_top) + ((m_entry_page - 1) * 10);
      if (m_tab_select == RANKING_TAB_NET) {
//詳細画面作成、m_cursor_numはNXでもスクロールぶん加算されている
        local _data = getEntrySelect(m_cursor_num - m_cursor_top);
        if (_data && _data.len() > 0) {
          m_download_entry = _data[0][0];
        } else {
          m_menu_level = RANKING_LEVEL_LIST;
          m_menu_back = RANKING_LEVEL_FILTER;
          ::g_menu_sound.on_ng();
          return;
        }
      } else {
        local _data = m_entry_list[m_filter_ship];
        local _num = m_cursor_num;
        local _top = m_cursor_top;
        local _len = _data.len();
        m_download_entry = _data[m_cursor_num - m_cursor_top];
      }
      m_window_personal = RankingPersonalData(m_download_entry, _rank, m_mode_ranking, m_tab_select, m_layerOverrap, m_motionRsc.find(m_fontPath));
      return true;
    }
    m_window_personal.poll();
    if (m_window_personal.is_exit()) {
      local _down = m_window_personal.is_download();
      local _is_error = m_window_personal.is_error();

      m_window_personal.exit();
      m_window_personal = null;

      if (System.getSpec() == "nx" && _is_error) {
//いっそm_menu_level = -1にすれば抜けれる
        m_menu_level =  RANKING_LEVEL_FILTER;
        m_menu_back = -1;
//フィルターに戻って最初にしてみる
        m_is_first = true;

        return true;
      }

      if (_down) {
        local _replay = ::g_ranking_ctrl.download_replay_get_data(m_filter_mode, m_download_entry);
        if (_replay) {
          ::g_replay_download = _replay.root;
          // 情報をリプレイ用に保存
          s_replay_mode  = m_title_ctrl.m_replay_mode;
          s_replay_score = m_title_ctrl.m_replay_score;
          s_replay_char  = m_title_ctrl.m_replay_char;
          s_replay_stage = m_title_ctrl.m_replay_stage;
          s_replay_extra = m_title_ctrl.m_replay_extra;
          s_replay_date  = m_title_ctrl.m_replay_date;
          s_replay_psnid = m_title_ctrl.m_replay_psnid;
          m_title_ctrl.m_replay_mode  = m_mode_ranking;
          m_title_ctrl.m_replay_score = ::g_replay_download._01_added_value._11_score;
          m_title_ctrl.m_replay_char  = ::g_replay_download._01_added_value._12_char_id;
          m_title_ctrl.m_replay_stage = ::g_replay_download._01_added_value._13_stage;
          m_title_ctrl.m_replay_extra = ::g_replay_download._01_added_value._14_extra | REPLAY_FLAG_DOWN;
          m_title_ctrl.m_replay_date  = ::g_replay_download._01_added_value._15_date;
          m_title_ctrl.m_replay_psnid = m_download_entry.m_player_name;

          // SIE AccountID は PS4のみ
          if (System.getSpec() == "ps4") {
            if ("_18_account_h" in ::g_replay_download._01_added_value) {
              m_title_ctrl.m_replay_account_h = ::g_replay_download._01_added_value._18_account_h;
            }
            if ("_19_account_l" in ::g_replay_download._01_added_value) {
              m_title_ctrl.m_replay_account_l = ::g_replay_download._01_added_value._19_account_l;
            }
          }

          mode_replayviewer(ReplayViwerTypes.SAVE_DOWNLOAD);
          m_title_ctrl.m_replay_mode  = s_replay_mode;
          m_title_ctrl.m_replay_score = s_replay_score;
          m_title_ctrl.m_replay_char  = s_replay_char;
          m_title_ctrl.m_replay_stage = s_replay_stage;
          m_title_ctrl.m_replay_extra = s_replay_extra;
          m_title_ctrl.m_replay_date  = s_replay_date;
          m_title_ctrl.m_replay_psnid = s_replay_psnid;
          ::g_replay_download = null;
        }
      }
      m_menu_level = RANKING_LEVEL_LIST;
      m_menu_back = RANKING_LEVEL_FILTER;

if (System.getSpec() != "nx") {
      local _cur = m_cursor_num;
//ランキングボード種別（m_filter_mode）を正確にセットして取得します

      changeRanking(false, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);

      if (false) {
        if (m_tab_select == RANKING_TAB_NET) {
          m_cursor_num = _cur;
        } else {
          m_cursor_num = m_cursor_top;
        }
      } else {
        m_cursor_num = _cur;
      }

      m_cursor_pos = 0.0;
      m_cursor_trg = m_cursor_num.tofloat();
      moveCursor();
}

      ret = true;
    }

    return ret;
  }

  function getRanking(_start, _cnt, _filter_mode, _filter_id, _filter_ship) {
    while (true) {
      if (m_tab_select == RANKING_TAB_NET) {

//NX
        if (::g_ranking_manager && ::g_ranking_ctrl) {
          if (c_test_access_once_per_view)//単一ボード取得
            m_entry_list = getEntryList(::g_ranking_ctrl.getRankingAttackHighscoreBoard     (m_title_ctrl, _start, _cnt, _filter_mode, _filter_id, (m_mode_ranking * 10 + m_filter_ship)));
          else
            m_entry_list = getEntryList(::g_ranking_ctrl.getRankingAttackHighscore(m_title_ctrl, _start, _cnt, _filter_mode, _filter_id));

          m_entry_max = getEntryMax();
        } else {
          m_entry_list = null;
        }
      } else 
      if (m_tab_select == RANKING_TAB_LOCALL) {
        m_entry_list = getEntryList(null);
        m_entry_max = m_entry_list[_filter_ship].len();
        m_entry_max = m_entry_max > RANKING_LIST_MAX ? RANKING_LIST_MAX : m_entry_max;
      }
      if (!m_entry_list) {
        // ALLランキングでエントリリストが取れなかった場合、
        // ネットが切断されている可能性があるので、ローカルランキングに移行。
        // エントリ取得の開始位置も１に再設定
        if (m_tab_select == RANKING_TAB_NET) {
          m_tab_befor = m_tab_select;
          m_tab_select = m_tab_local;
          m_entry_start = 1;
          continue;
        }
      }
      break;
    }

    if (c_test_access_once_per_view) {//単一ボード取得
      if (m_tab_select == RANKING_TAB_NET) {
        m_entry_all = ::g_ranking_manager.getTotalEntryNum();

//NX 最大1000までしか取得できない
        if (System.getSpec() == "nx" && m_entry_all > 1000) m_entry_all = 1000;
      }
    } else {
      if (m_tab_select == RANKING_TAB_NET) m_entry_all = ::g_ranking_manager.getTotalEntryNum(_filter_ship);
    }

    if (m_tab_select == RANKING_TAB_LOCALL) m_entry_all = LOCALRANK.ENTRY_MAX; // ローカルは固定

    if (false) {
      foreach (_no, _entry in m_entry_list) {
        if (typeof _entry == "array" && 0 < _entry.len()) {
          //printf("ranking(%2d/%4d) %8d : %s\n", _no, m_entry_max, _entry[0].m_score, _entry[0].m_player_name);
          foreach (_e in _entry) {
            printf("ranking(%2d/%4d/%03x) %8d : %s (%s)(%d)\n", _no, m_entry_max, _e.m_columns["0"].tointeger(), _e.m_score, _e.m_player_name, _e.m_record_date, _e.m_has_attachment);
          }
        }
      }
    }
    //printf("\t>>> total ranking [%s] : %d\n", _filter_id, ::g_ranking_manager.getTotalEntryNum(null));

    return true;
  }

  function local_ranking_sort_func(_a, _b) {
    if (_a.score > _b.score)
      return -1;
    else if (_a.score < _b.score)
      return 1;
    else
      return 0;
  }

  function moveCursor(_key = false, _frame = 1.0) {
    local _mov = false;

    if (_key) {
      local _oldcur = m_cursor_num;
      local _chg = false;
      local _list_max = m_cursor_max;
      if (m_entry_max >= 1) {
        if (m_input.keyPressed(KEY.UP)) {
          m_cursor_num--;
          if (m_cursor_num < m_cursor_top) {
            m_cursor_num = m_cursor_top;
          } else {
            if (System.getSpec() == "nx") {
//printf("m_cursor_num = %d\n",m_cursor_num)
              if (m_cursor_num - m_cursor_top < m_cursor_offset) {
                m_cursor_offset--;
                setRankingPage(m_filter_ship);
              }
            }
          }

        }
        if (m_input.keyPressed(KEY.DOWN)) {
          m_cursor_num++;
          if (m_cursor_num > _list_max) {
            m_cursor_num = _list_max;
          } else {
            if (System.getSpec() == "nx") {
//printf("m_cursor_num = %d\n",m_cursor_num)
              if (m_cursor_num - m_cursor_top > m_cursor_offset + 9) {
                m_cursor_offset++;
                setRankingPage(m_filter_ship);
              }
            }
          }

        }
        if (_oldcur != m_cursor_num) {
          _mov = true; ::g_menu_sound.on_move_cursor();
        }
      }

      if (System.getSpec() == "nx") {
        m_cursor_trg = (m_cursor_num - m_cursor_offset).tofloat();
      } else {
        m_cursor_trg = m_cursor_num.tofloat();
      }

      if (m_tab_select == RANKING_TAB_NET) {
        local _skip_l = 0;
        local _skip_r = 0;
        local _mot = m_mot_ranking[m_tab_select].getLayerMotion("l2r2_button");
        local _mot_l = null;
        local _mot_r = null;

//NXは長押し表示用モーション取得をしません
        if (System.getSpec() == "nx") {
          local _f_up = false;
          local _f_down = false;
          if (m_cursor_offset > 0) _f_up = true;

          local _cur_record = m_entry_all - ((m_entry_page - 1) / 10) * 100;
//かならず100までスクロールしていたのをやめました
          if (_cur_record > 100) _cur_record = 100;

          if (m_cursor_offset < _cur_record - 10) _f_down = true;

          if (_f_up) {
            if (_f_down) {
              m_mot_ranking[m_tab_select].setVariable("up_down_display",1);
            } else {
              m_mot_ranking[m_tab_select].setVariable("up_down_display",2);
            }
          } else {
            if (_f_down) {
              m_mot_ranking[m_tab_select].setVariable("up_down_display",0);
            } else {
              m_mot_ranking[m_tab_select].setVariable("up_down_display",3);
            }
          }

        } else {
          if (_mot) {
            _mot_l = _mot.getLayerMotion("l2_prev");
            _mot_r = _mot.getLayerMotion("r2_next10");
          }
        }

        if ((m_entry_chg & RANKING_PAGE_UP)) {
//NXはキー変更
if (System.getSpec() == "nx") {
          if (m_input.keyPressed(KEY.L) || m_input.keyPressed(KEY.L3)) {
            _skip_l = RANKING_GET_NX_MAX;
            m_cursor_num = m_cursor_top;
            m_cursor_offset = 0;
          }
} else {
          if (m_input.key(KEY.L2)) {
            if (!m_skip_time_l) {
              ::g_menu_sound.on_long_press();
              if (_mot_l) _mot_l.setVariable("state", 3);
            }
            m_skip_time_l++;
            if (m_skip_time_l > 30) {
              _skip_l = 100;
              if ((m_entry_start - _skip_l) < 1) {
                _skip_l = m_entry_start / 10 * 10;
              }
            }
          } else {
            if (_mot_l) _mot_l.setVariable("state", 2);
            if (m_skip_time_l) {
              ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
              _skip_l = 10;
            }
          }
}
          if (_skip_l) {
            ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
            ::g_menu_sound.on_decide();
            if (_mot_l) _mot_l.setVariable("state", 2);
            m_skip_time_l = 0;
            m_entry_start -= _skip_l;
            m_entry_page -= _skip_l / 10;
            printf(">>>>>>> ranking skip up %d, %d / %d(%d)\n", m_entry_start, _skip_l, m_entry_all, m_entry_page);
            _chg = true;
          }
        }

        if ((m_entry_chg & RANKING_PAGE_DOWN)) {
//NXはキー変更
if (System.getSpec() == "nx") {
          if (m_entry_page < 91 && (m_input.keyPressed(KEY.R) || m_input.keyPressed(KEY.R3))) {
            _skip_r = RANKING_GET_NX_MAX;
            m_cursor_num = m_cursor_top;
            m_cursor_offset = 0;
          }
} else {
          if (m_input.key(KEY.R2)) {
            if (!m_skip_time_r) {
              ::g_menu_sound.on_long_press();
              if (_mot_r) _mot_r.setVariable("state", 3);
            }
            m_skip_time_r++;
            if (m_skip_time_r > 30) {
              _skip_r = 100;
              if ((m_entry_start + _skip_r) >= m_entry_all) {
                if (m_entry_all % 10) {
                  _skip_r = ((m_entry_all / 10) * 10) - m_entry_start + 1;
                } else {
                  _skip_r = (((m_entry_all - m_entry_start) / 10) * 10);
                }
              }
            }
          } else {
            if (_mot_r) _mot_r.setVariable("state", 2);
            if (m_skip_time_r) {
              ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
              _skip_r = 10;
            }
          }
}
          if (_skip_r) {
            ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
            ::g_menu_sound.on_decide();
            if (_mot_r) _mot_r.setVariable("state", 2);
            m_skip_time_r = 0;
            m_entry_start += _skip_r;
            m_entry_page += _skip_r / 10;
            printf(">>>>>>> ranking skip down %d, %d / %d(%d)\n", m_entry_start, _skip_r, m_entry_all, m_entry_page);
            _chg = true;
          }
        }
      } else {
          m_skip_time_r = 0;
      }

      if (_chg) {
//ランキングボード種別（m_filter_mode）を正確にセットして取得します
        changeRanking(false, m_entry_start, m_entry_cnt, m_filter_mode, m_filter_id[m_tab_select], m_filter_ship);
        while(true) {
          if (!m_input.key(KEY.R2)) break;;
          wait(0);
        }
      }
    }

    m_cursor_pos += (m_cursor_trg - m_cursor_pos) / _frame;

    if (m_mot_ranking[m_tab_select]) {
      // カーソル位置設定
      if (m_tab_select == RANKING_TAB_NET || m_tab_select == RANKING_TAB_LOCALL) {
        m_mot_ranking[m_tab_select].setVariable("cursor", m_cursor_pos);
      }
    }
  }

  function getEntryList(_entry) {
    local _entry_list = null; 
    local _mode_conv = [
      RANKING_FILTER_ARCADE  , // = 0;
      RANKING_FILTER_SEASY   , // = 1;
      RANKING_FILTER_PREMIUM , // = 2;
      RANKING_FILTER_CUSTOM  , // = 3;
    ];

//リプレイとは関係なく、ローカル側のキャラIDへ合わせるため-1するだけのリスト
    local _ship_conv = [
      0,0,1,2,3
    ];

    printf("[[[[[[[ getEntryList() : mode = %d -> %d / ship = %d -> %d ]]]]]]]\n", m_mode_ranking, _mode_conv[m_mode_ranking], m_filter_ship, _ship_conv[m_filter_ship]);

    // ローカル/オールランキング
    if (m_tab_select == RANKING_TAB_LOCALL) {
      local _info = [];
      local _idx = null;
      local _max = null;

      for (local _f = RANKING_SHIP_ALL; _f < RANKING_SHIP_MAX; _f++) {
        local _list = [];
        local _record = [];
        if (_f == m_filter_ship) {  // 該当フィルタのみリスト生成
          if (m_filter_ship == RANKING_SHIP_ALL) {
            _idx = (_mode_conv[m_mode_ranking] * LOCALRANK.MODE_OFFSET);
            _max = _idx + LOCALRANK.MODE_OFFSET;
          } else {
            _idx = (_mode_conv[m_mode_ranking] * LOCALRANK.MODE_OFFSET) + (_ship_conv[m_filter_ship] * LOCALRANK.ENTRY_MAX);
            _max = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_rankmax(_idx) + _idx;
            printf(">>>>>>> local ranking index %d / %d\n", m_filter_ship, _idx);
          }
          for (local _n = _idx; _n < _max; _n++) {
            if (::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_score(_n) > 0) {
              local _data = RankingLocalData();
              _data.rank  = _n;
              _data.score = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_score(_n);
              _data.date  = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_date(_n).tostring();
              _data.entry = _n;
              _data.col0  = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_chara(_n);
              _data.col1  = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_stage(_n);
              _data.col3  = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_bit(_n);
              printf(">>>>>>> local stage ranking %3d: %8d %2d %03x %04d %s\n", _data.rank + 1, _data.score, _data.col1, _data.col0, _data.col3, _data.date); 
              local _replay        = ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).get_replay(_n);
              local _replay_idx    = _replay % REPLAY_SEGMENT_SIZE;   // バンク内のインデックスに変換
              local _seg_num       = (_replay - 1) / REPLAY_SEGMENT_SIZE;
              local _seg_type      = ::get_replay_segment(_seg_num);
              local _replay_struct = get_backup_struct(_seg_type)["root"];
              local _replay_array  = _replay_struct["_00_replay_data"];
              if (_replay > 0 &&
                  _replay_array[_replay_idx]._00_header._00_version &&
                  _replay_array[_replay_idx]._01_added_value._11_score   == _data.score &&
                  _replay_array[_replay_idx]._01_added_value._12_char_id == _data.col0.tointeger() &&
                  _replay_array[_replay_idx]._01_added_value._15_date    == _data.date) {
                _data.replay = _replay;
              } else {
                _data.replay = 0;
              }
              _record.append(_data);
            }
          }
          if (_record.len()) {
            _record.sort(local_ranking_sort_func);
            for (local _n = 0; _n < _record.len(); _n++) {
              local _r = RankingEntry();
              _r.m_board_id     = "";
              _r.m_ranking_no   = _record[_n].rank;
              _r.m_player_name  = "";
              _r.m_score        = _record[_n].score;
              _r.m_record_date  = _record[_n].date;
              _r.m_is_mine      = true;
              _r.m_entry_index  = _record[_n].rank;
              _r.m_columns["0"] <- _record[_n].col0;
              _r.m_columns["1"] <- _record[_n].col1;
              _r.m_columns["2"] <- _record[_n].col2;
              _r.m_columns["3"] <- _record[_n].col3;
              _r.m_has_attachment = _record[_n].replay;
              _list.append(_r);
            }
          }
        }
        _info.append(_list);
      }
      _entry_list = _info;
    }
    // ネットランキング
    else {
      if (false) {
        //printf("entry len %d\n", _entry[m_filter_ship].len());
        local _net = NetworkModule(null);
        if (_net.initializeIDMapper() >= 0) {
          foreach (n, data in _entry[m_filter_ship]) {
            printf(">>>>>>> account id %02d : %08x%08x\n", n, data.m_account_id_h, data.m_account_id_l);
            _net.getAccountIdToOnlineId(data.m_account_id_h, data.m_account_id_l);
          }
          _net.finalizeIDMapper();
        }
      }
      _entry_list = _entry;
    }

    return _entry_list;
  }

  function getEntrySelect(_num) {
    local _list = null;
    if (c_test_access_once_per_view)//単一ボード取得
      _list = m_entry_list[0][_num];
    else
      _list = m_entry_list[m_filter_ship][_num];

    local _rank = _list.m_ranking_no;
    return getEntryList(::g_ranking_ctrl.getRankingAttackHighscoreBoard(m_title_ctrl, _rank, 1, m_filter_mode, m_filter_id[m_tab_select], (m_mode_ranking * 10 + m_filter_ship)));
//NX ネットワークチェックが再度必要？

  }

  function getEntrySectionSelect(_bank, _num) {
    if (_bank < 0 || _num < 0) return null;
    local _list = m_entry_list[_bank][_num];
    return _list;
  }

  function getEntryMine() {
    return getEntryList(::g_ranking_ctrl.getRankingAttackHighscoreBoard(m_title_ctrl, -1, -1, m_filter_mode, LEADERBOARD_PLAYER_FILTER_MINE, (m_mode_ranking * 10 + m_filter_ship)));
  }

  function getEntryMax() {
    if (m_entry_list == null) return 0;

    if (c_test_access_once_per_view) {//単一ボード取得
//fail safe
      if (typeof m_entry_list != "array") {
        return 0;
      }
      if (m_entry_list.len() == 0) {
        return 0;
      }
      if (typeof m_entry_list[0] != "array") return 0;
    } else {
      if (m_entry_list.len() <= m_filter_ship) return 0;
      if (typeof m_entry_list[m_filter_ship] != "array") return 0;
    }

    local max = 0;

    if (m_tab_select == RANKING_TAB_LOCALL) {
      max = m_entry_list[0].len();
    } else {
      if (c_test_access_once_per_view)
        max = m_entry_list[0].len();
      else
        max = m_entry_list[m_filter_ship].len();
    }

    return max;
  }

  function setRankingPage(_filter_ship) {
//ローカルは従来型
    local _entry = null;
    if (c_test_access_once_per_view) {
      if (m_tab_select == RANKING_TAB_LOCALL) {
        _entry = m_entry_list[_filter_ship];
      } else {
        _entry = m_entry_list[0];
      }
    } else {
      _entry = m_entry_list[_filter_ship];
    }

    local _title_ctrl = ::g_emu_task.getStandaloneControl();


if (System.getSpec() == "nx" && m_tab_select == RANKING_TAB_NET) {
    local _draw_num = m_entry_max < 10 ? m_entry_max : 10;
    local _pos = m_cursor_offset;
    for (local ii = 0; ii < _draw_num; ii++) {
      local i = _pos + ii;

      local _ship = RANKING_SHIP_NONE;
      local _stg  = RANKING_STAGE_NONE;
      local _bit  = 0;

        if ("group0" in _entry[i].m_columns) _ship = _title_ctrl.getFighterTypeFromRanking(_entry[i].m_columns["group0"].tointeger());
        if ("group1" in _entry[i].m_columns) _stg  = _entry[i].m_columns["group1"].tointeger();
      printf(">>>>>>> score result %2d : %8d %03x %2d %04d\n", i + 1, _entry[i].m_score, _ship, _stg, _bit);
      setRankData(m_tab_select, ii + 1, _entry[i].m_player_name, _entry[i].m_score, -1, _ship, _stg, _bit, _entry[i].m_record_date, _entry[i].m_has_attachment);
    }
} else {
    for (local i = 0; i < m_entry_max; i++) {
      local _ship = RANKING_SHIP_NONE;
      local _stg  = RANKING_STAGE_NONE;
      local _bit  = 0;

      if (System.getSpec() == "nx" && m_tab_select == RANKING_TAB_NET) {
        if ("group0" in _entry[i].m_columns) _ship = _title_ctrl.getFighterTypeFromRanking(_entry[i].m_columns["group0"].tointeger());
        if ("group1" in _entry[i].m_columns) _stg  = _entry[i].m_columns["group1"].tointeger();
      } else {
//ルート込みのシップIDから変換
        if ("0" in _entry[i].m_columns) _ship = _title_ctrl.getFighterTypeFromRanking(_entry[i].m_columns["0"].tointeger());
        if ("1" in _entry[i].m_columns) _stg  = _entry[i].m_columns["1"].tointeger();
        if ("3" in _entry[i].m_columns) _bit  = _entry[i].m_columns["3"].tointeger();
      }
      printf(">>>>>>> score result %2d : %8d %03x %2d %04d\n", i + 1, _entry[i].m_score, _ship, _stg, _bit);
      setRankData(m_tab_select, i + 1, _entry[i].m_player_name, _entry[i].m_score, -1, _ship, _stg, _bit, _entry[i].m_record_date, _entry[i].m_has_attachment);
    }
}
    setPageKeyInfo(true);
  }

  function changeRanking(_tab, _start, _cnt, _filter_mode, _filter_id, _filter_ship) {
//スクロールの初期化
    m_cursor_offset = 0;

    for (local i = 1; i <= RANKING_LIST_MAX; i++) {
      setRankData(m_tab_befor, i, null, -1, null, RANKING_SHIP_NONE, RANKING_STAGE_NONE, 0, "");
      setRankData(m_tab_select, i, null, -1, null, RANKING_SHIP_NONE, RANKING_STAGE_NONE, 0, "");
    }

    setPageKeyInfo();
    selectTab(true);

    if (System.getSpec() == "nx" && m_tab_select == RANKING_TAB_NET)
      getRanking(_start, RANKING_GET_NX_MAX, _filter_mode , _filter_id, _filter_ship);
    else
      getRanking(_start, _cnt, _filter_mode , _filter_id, _filter_ship);

    setRankingPage(_filter_ship);

    if (m_entry_max >= 1) {
      m_cursor_num = m_cursor_top;  // ページ内ランキングの一番上へ
    } else {
      m_cursor_num = 0;  // ページ内ランキングの一番上へ
    }

    m_cursor_pos = 0.0;
    m_cursor_trg = m_cursor_num.tofloat();
    moveCursor();

    return true;
  }

  function initBoard() {
    local _mot;

    initTab();

    _mot = m_mot_ranking[m_tab_select].getLayerMotion("mode_ranking");
    _mot.setVariable("mode_ranking", RANKING_MODE_NONE);
    _mot = m_mot_ranking[m_tab_befor].getLayerMotion("mode_ranking");
    _mot.setVariable("mode_ranking", RANKING_MODE_NONE);

    _mot = m_mot_ranking[m_tab_select].getLayerMotion("battelship_filter");
    _mot.setVariable("battle_ship_filter", RANKING_SHIP_NONE);
    _mot = m_mot_ranking[m_tab_befor].getLayerMotion("battelship_filter");
    _mot.setVariable("battle_ship_filter", RANKING_SHIP_NONE);

    if (System.getSpec() != "nx")
    if (m_tab_select == RANKING_TAB_NET) {
      _mot = m_mot_ranking[m_tab_select].getLayerMotion("l2r2_button");
      _mot.setVariable("l2r2_button", RANKING_PAGE_NONE);
    }

    for (local i = 1; i <= RANKING_LIST_MAX; i++) {
      setRankData(m_tab_select, i, null, -1, null, RANKING_SHIP_NONE, RANKING_STAGE_NONE, 0, "");
      setRankData(m_tab_befor, i, null, -1, null, RANKING_SHIP_NONE, RANKING_STAGE_NONE, 0, "");
    }

    local bounds = System.getScreenBounds();
    local _scr_w = bounds.width;
    local _scr_h = bounds.height;
    _scr_w = _scr_w.tofloat() / SCREEN_XSIZE;
    _scr_h = _scr_h.tofloat() / SCREEN_YSIZE;

    for (local i = 0; i < m_indicator_name.len(); i++) {
      _mot = m_mot_ranking[RANKING_TAB_NET].getLayerMotion(format("set%02d_state", i + 1));
      local _l = _mot.getLayerGetter("name_area");
      local x = _l.left - ((_l.shape.right - _l.shape.left) / 2) + (8 * _scr_w);
      local y = _l.top - ((_l.shape.bottom - _l.shape.top) / 2) + (4 * _scr_h);
      m_indicator_name[i] = IndicatorFitMaxWidth(m_layerBase, m_motionRsc.find(m_fontPath), 240);
      m_indicator_name[i].setCoord(x, y);
      m_indicator_name[i].visible = true;
    }

    m_entry_page = 1;
    m_entry_all = 0;
  }

  function initTab() {
    local _mot;
    local _name = [
      "all_ranking",
      "friend_ranking",
      "local_ranking",
    ];

    foreach (_n in _name) {
      _mot = m_mot_bg.getLayerMotion(_n);
      _mot.setVariable("select", 1);
    }
  }

  function selectTab(_sel = false) {
    local _mot, _out, _in;
    local _name = [
      "all_ranking",
      "friend_ranking",
      "local_ranking",
      "local_ranking",
      "local_ranking",
    ];
    local _ranking_mode_conv = [
      RANKING_FILTER_ARCADE,
      RANKING_FILTER_PREMIUM,
      RANKING_FILTER_SEASY,
      RANKING_FILTER_CUSTOM,
    ];

    if (_sel) {
      _out = 3;
      _in = 2;
    } else {
      _out = 1;
      _in = 0;
    }

    _mot = m_mot_bg.getLayerMotion(_name[m_tab_befor]);
    _mot.setVariable("select", _out);
    _mot = m_mot_bg.getLayerMotion(_name[m_tab_select]);
    _mot.setVariable("select", _in);

    m_mot_ranking[m_tab_befor].visible = false;
    m_mot_ranking[m_tab_select].visible = true;

    m_tab_befor = m_tab_select;

    _mot = m_mot_ranking[m_tab_select].getLayerMotion("mode_ranking");
    _mot.setVariable("mode_ranking", _ranking_mode_conv[m_mode_ranking]);

    _mot = m_mot_ranking[m_tab_select].getLayerMotion("battelship_filter");
    _mot.setVariable("battle_ship_filter", m_filter_ship);
  }

  function setPageKeyInfo(_f = false) {
    if (m_tab_select == m_tab_local) return;

    m_entry_chg = 0;
    if (_f == true) {
      if (m_entry_page > 1) m_entry_chg = m_entry_chg | RANKING_PAGE_UP;

//ここはnetだけ NXは100単位でチェック
      if (System.getSpec() == "nx") {
        if (m_entry_all > (((m_entry_page - 1) / 10 + 1) * RANKING_GET_NX_MAX)) m_entry_chg = m_entry_chg | RANKING_PAGE_DOWN;
      } else {
        if (m_entry_all > (m_entry_page * RANKING_LIST_MAX)) m_entry_chg = m_entry_chg | RANKING_PAGE_DOWN;
      }
    }

    if (System.getSpec() == "nx") {
      m_mot_ranking[m_tab_select].setVariable("button_l_disable",(m_entry_chg & RANKING_PAGE_UP  ) ? 0 : 1 );
      m_mot_ranking[m_tab_select].setVariable("button_r_disable",(m_entry_chg & RANKING_PAGE_DOWN) ? 0 : 1 );
    } else {
      local _mot = m_mot_ranking[m_tab_select].getLayerMotion("l2r2_button");
      local _key_info = [
        RANKING_PAGE_NONE,
        RANKING_PAGE_L2,
        RANKING_PAGE_R2,
        RANKING_PAGE_L2R2,
      ];
      _mot.setVariable("l2r2_button", _key_info[m_entry_chg]);
    }
  }

  function setRankData(_tab, _num, _name, _score, _section, _ship, _stage, _bit, _date, _replay = 0) {
    local _set_mot = m_mot_ranking[_tab].getLayerMotion(format("set%02d_state", _num));

    if (_set_mot == null) return;

    if (_score >= 0) {
      _set_mot.setVariable("no_record", 0);

      if (System.getSpec() == "nx" && _tab == RANKING_TAB_NET)
        setRankNum(_tab, _num + m_entry_start - 1 + m_cursor_offset, _set_mot);
      else
        setRankNum(_tab, _num + m_entry_start - 1, _set_mot);

      setRankScore(_score, _set_mot);
      if (_tab == RANKING_TAB_NET) {
        setRankName(_num, _name, _set_mot);

        setRankShip(_tab, _ship, null, _set_mot);
      }
      _set_mot.setVariable("font_color", 0);
      _set_mot.setVariable("stage", _stage);
      if (_tab == RANKING_TAB_LOCALL) {
        setRankShip(_tab, _ship, null, _set_mot);
        setRankDate(_date, _set_mot);
      }
      setRankReplay(_replay, _set_mot);
    } else {
      setRankNum(_tab, -1, _set_mot);
      setRankScore(-1, _set_mot);
      _set_mot.setVariable("stage", REPLAY_STAGE_NONE);
      _set_mot.setVariable("no_record", 1);
      if (_tab == RANKING_TAB_NET) setRankName(_num, "", _set_mot);
      if (_tab == RANKING_TAB_LOCALL) {
        setRankShip(_tab, _ship, null, _set_mot);
        setRankDate(_date, _set_mot);
      }
      if (_tab == RANKING_TAB_LOCALL) {
        setRankShip(_tab, null, null, _set_mot);
      }
      setRankReplay(0, _set_mot);
    }
  }

  function setRankNum(_tab, _num, _mot) {
    local _num_name_all = [
      "rank_xxx0",
      "rank_xx0x",
      "rank_x0xx",
      "rank_0xxx",
      "rank_x0xxxx",
      "rank_0xxxxx",
    ];
    local _num_name_local = [
      "rank_xxx0",
      "rank_xx0x",
      "rank_x0xx",
      "rank_0xxx",
    ];

    if (_tab == RANKING_TAB_NET) setNumberMot(_num, _num_name_all, _mot);
    if (_tab == RANKING_TAB_LOCALL) setNumberMot(_num, _num_name_local, _mot);
  }

  function setRankScore(_num, _mot) {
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

    setNumberMot(_num, _num_name, _mot);
  }

  function setRankSectionScore(_num, _mot, _sec) {
    local _name = [
      "score_s%d_xxxxxxxxx0",
      "score_s%d_xxxxxxxx0x",
      "score_s%d_xxxxxxx0xx",
      "score_s%d_xxxxxx0xxx",
      "score_s%d_xxxxx0xxxx",
      "score_s%d_xxxx0xxxxx",
      "score_s%d_xxx0xxxxxx",
      "score_s%d_xx0xxxxxxx",
      "score_s%d_x0xxxxxxxx",
      "score_s%d_0xxxxxxxxx",
    ];
    local _num_name = [];

    foreach (_n in _name) {
      _num_name.append(format(_n, _sec + 1));
    }

    setNumberMot(_num, _num_name, _mot);
  }

  function setRankBit(_num, _mot) {
    local _num_name = [
      "bit_num_0x",
      "bit_num_x0",
    ];

    setNumberMot(_num, _num_name, _mot);
  }

  function setRankShip(_tab, _ship_id, _sec, _mot) {
    local _ship = _ship_id;
    local _pic = _ship;
    _mot.setVariable("ship_pic", _pic);
  }

  function setRankName(_num, _name, _mot) {
    if (m_indicator_name[_num - 1]) {
//幅が調整されているかもしれないので、いったんクリアします
      m_indicator_name[_num - 1].print("");
      m_indicator_name[_num - 1].setFontScaleX(1.0);

//NXはフォントに未登録の文字を「┼」（四角の中に？で作られた外字）へ変換して表示
      if (System.getSpec() == "nx")
        m_indicator_name[_num - 1].print(SystemEtc.correctID( m_motionRsc.find(m_fontPath), _name, "|¦", "┼"));
      else
        m_indicator_name[_num - 1].print(_name);
    }
  }

  function setRankDate(_date, _mot) {
    local lang = ::sys_get_language_tag();
    local _num_name = [
      "date_xxxx_xx_xx_xx_x0",
      "date_xxxx_xx_xx_xx_0x",
      "date_xxxx_xx_xx_x0_xx",
      "date_xxxx_xx_xx_0x_xx",
      "date_xxxx_xx_x0_xx_xx",
      "date_xxxx_xx_0x_xx_xx",
      "date_xxxx_x0_xx_xx_xx",
      "date_xxxx_0x_xx_xx_xx",
      "date_xxx0_xx_xx_xx_xx",
      "date_xx0x_xx_xx_xx_xx",
      "date_x0xx_xx_xx_xx_xx",
      "date_0xxx_xx_xx_xx_xx",
    ];
    local _set_mot = [];

    foreach (_n in _num_name) {
      _set_mot.append(_mot.getLayerMotion(_n));
    }

    if (_date == "") {
      _set_mot[ 0].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 1].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 2].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 3].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 4].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 5].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 6].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 7].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 8].setVariable("num", RANKING_NUM_NONE);
      _set_mot[ 9].setVariable("num", RANKING_NUM_NONE);
      _set_mot[10].setVariable("num", RANKING_NUM_NONE);
      _set_mot[11].setVariable("num", RANKING_NUM_NONE);
      _mot.setVariable("state", 1);
      return;
    }

    _mot.setVariable("state", 0);

    local _ye = _date.slice(0, 4);
    local _mo = _date.slice(5, 7);
    local _da = _date.slice(8, 10);
    local _hr = _date.slice(11, 13);
    local _mn = _date.slice(14, 16);

        _set_mot[ 0].setVariable("num", (_mn.tointeger() /    1) % 10);
        _set_mot[ 1].setVariable("num", (_mn.tointeger() /   10) % 10);
        _set_mot[ 2].setVariable("num", (_hr.tointeger() /    1) % 10);
        _set_mot[ 3].setVariable("num", (_hr.tointeger() /   10) % 10);
        _set_mot[ 4].setVariable("num", (_da.tointeger() /    1) % 10);
        _set_mot[ 5].setVariable("num", (_da.tointeger() /   10) % 10);
        _set_mot[ 6].setVariable("num", (_mo.tointeger() /    1) % 10);
        _set_mot[ 7].setVariable("num", (_mo.tointeger() /   10) % 10);
        _set_mot[ 8].setVariable("num", (_ye.tointeger() /    1) % 10);
        _set_mot[ 9].setVariable("num", (_ye.tointeger() /   10) % 10);
        _set_mot[10].setVariable("num", (_ye.tointeger() /  100) % 10);
        _set_mot[11].setVariable("num", (_ye.tointeger() / 1000) % 10);
  }

  function setRankReplay(_replay, _mot) {
    _mot.setVariable("replay_icon", _replay);
  }

  function setNumberMot(_num, _name, _mot) {
    local _num_mot;

    foreach (i , _n in _name) {
      _num_mot = _mot.getLayerMotion(_n);
      if (_num_mot) {
        if (_num >= 0) {
          if (_num > 0) {
            _num_mot.setVariable("num", _num % 10);
          } else {
            if (i == 0) 
              _num_mot.setVariable("num", 0);
            else
              _num_mot.setVariable("num", RANKING_NUM_GRAY);
          }
          _num /= 10;
        } else {
          _num_mot.setVariable("num", RANKING_NUM_NONE);
        }
      }
    }
  }

};

class RankingFilter {
  m_input           = null;
  m_repeat_setter   = null;
  m_layer           = null;
  m_mot_filter      = null;
  m_is_exec         = null;
  m_is_cancel       = null;
  m_cursor_num      = null;
  m_cursor_max      = null;
  m_cursor_pos      = null;
  m_cursor_trg      = null;
  m_cursor_filter   = null;
  m_ranking_filter  = null;

  m_ranking_mode_conv = [
    RANKING_MODE_ARCADE,
    RANKING_MODE_PREMIUM,
    RANKING_MODE_SEASY,
    RANKING_MODE_CUSTOM,
  ];

  function constructor(_tab, _mode, _ship, _layer) {
    printf("RankingFilter : constructor.\n");

    m_input = ::g_input;
    m_repeat_setter = m_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

    m_layer = _layer;
    m_is_exec = true;
    m_is_cancel = false;

    m_mot_filter = Motion(_layer);
    m_mot_filter.chara   = "ranking_filter";
    m_mot_filter.motion  = "stand";
    m_mot_filter.visible = true;
    m_mot_filter.progress(0);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_mot_filter.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    // 引数のモードからカーソル番号に変換
    foreach (_i, _m in m_ranking_mode_conv) {
      if (_m == _mode) {
        _mode = _i;
        break;
      }
    }

    m_cursor_filter  = RANKING_FILTER_TARGET;
    m_ranking_filter = { tab   = RANKING_TAB_NET, 
                         mode  = RANKING_MODE_ARCADE, 
                         ship  = RANKING_SHIP_ALL };
    m_ranking_filter.tab   = _tab;
    m_ranking_filter.mode  = _mode;
    m_ranking_filter.ship  = _ship;
    setFilterMenu(true);

    m_cursor_num = RANKING_FILTER_TARGET;
    m_cursor_max = RANKING_FILTER_SHIP;
    m_cursor_pos = 0.0;
    m_cursor_trg = m_cursor_num.tofloat();
    moveCursor();
  }

  function setFilterMenu(_chg, _st_chg = false, _sc_chg = false) {
    local _mot;

    _mot = m_mot_filter.getLayerMotion("set01_state");
    setFilterColumn(_mot, RANKING_FILTER_START_TAB   + m_ranking_filter.tab,   RANKING_FILTER_START_TAB,   RANKING_FILTER_MAX_TAB);
    _mot = m_mot_filter.getLayerMotion("set02_state");
    setFilterColumn(_mot, RANKING_FILTER_START_MODE  + m_ranking_filter.mode,  RANKING_FILTER_START_MODE,  RANKING_FILTER_MAX_MODE);
    _mot = m_mot_filter.getLayerMotion("set03_state");

//ランキング検索フィルターの拡張、 alice_opened
    setFilterColumn(_mot, RANKING_FILTER_START_SHIP  + m_ranking_filter.ship,  RANKING_FILTER_START_SHIP,  RANKING_FILTER_MAX_SHIP + (m_ranking_filter.mode == RANKING_FILTER_ARCADE ? 0 : 1) );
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

  function exit() {
    m_repeat_setter = null;
    m_mot_filter = null;
  }

  function poll() {

    ::util_update_button_motion( m_mot_filter );


    if (m_is_exec) {
      filter();
      if (m_input.keyPressed(KEY.A)) {
        settingFilter();
        m_is_exec = false;
        m_is_cancel = false;
      }
      if (m_input.keyPressed(KEY.B)) {
        m_is_exec = false;
        m_is_cancel = true;
      }
      moveCursor(true, 3.5);
    }
  }

  function filter() {
    local MOVE_NONE = 0, MOVE_LEFT = 1, MOVE_RIGHT = 2;
    local _range = [
      { min = -1, max = -1 },
      { min = RANKING_FILTER_START_TAB,   max = RANKING_FILTER_MAX_TAB },
      { min = RANKING_FILTER_START_MODE,  max = RANKING_FILTER_MAX_MODE },
//ランキング検索フィルターの拡張、 alice_opened
      { min = RANKING_FILTER_START_SHIP,  max = RANKING_FILTER_MAX_SHIP + (m_ranking_filter.mode == RANKING_FILTER_ARCADE ? 0 : 1)},
    ];
    local _move = [
      0,
      -1,
      1,
    ];
    local _move_2 = [
      0,
      -2,
      2,
    ];
    local _cur, _min, _max, _lr, _mov, _chg, _st, _sc;

    _min = _range[m_cursor_filter].min;
    _max = _range[m_cursor_filter].max;
    _mov = 0;
    _chg = false;
    _st  = false;
    _sc  = false;

    _lr = MOVE_NONE;
    if (m_input.keyPressed(KEY.LEFT))  _lr = MOVE_LEFT;
    if (m_input.keyPressed(KEY.RIGHT)) _lr = MOVE_RIGHT;

    switch(m_cursor_filter) {
      case RANKING_FILTER_TARGET:
        _cur = m_ranking_filter.tab;
        _mov = _move[_lr];
        m_ranking_filter.tab += _mov;
        if ((_min + m_ranking_filter.tab) < _min) { m_ranking_filter.tab = _cur; _mov = 0; }
        if ((_min + m_ranking_filter.tab) > _max) { m_ranking_filter.tab = _cur; _mov = 0; }
        _chg = _mov ? true : false; 
        break;
      case RANKING_FILTER_MODE:
        _cur = m_ranking_filter.mode;
        _mov = _move[_lr];
        m_ranking_filter.mode += _mov;
        if ((_min + m_ranking_filter.mode) < _min) {
          m_ranking_filter.mode = _cur; _mov = 0; 
        } else {
//alice_open
          if (m_ranking_filter.mode == RANKING_FILTER_ARCADE && m_ranking_filter.ship == 4) m_ranking_filter.ship = 3;
        }

        if ((_min + m_ranking_filter.mode) > _max) { m_ranking_filter.mode = _cur; _mov = 0; }
        _chg = _mov ? true : false; 
        break;
      case RANKING_FILTER_SHIP:
        _cur = m_ranking_filter.ship;
        _mov = _move[_lr];
        m_ranking_filter.ship += _mov;
        if ((_min + m_ranking_filter.ship) < _min) { m_ranking_filter.ship = _cur; _mov = 0; }
        if ((_min + m_ranking_filter.ship) > _max) { m_ranking_filter.ship = _cur; _mov = 0; }
        break;
      default:
        break;
    }

    if (_mov) {
      if (_mov > 0) ::g_menu_sound.on_value_inc();
      else 
      if (_mov < 0) ::g_menu_sound.on_value_dec();
    }

    setFilterMenu(_chg, _st, _sc);
  }

  function settingFilter() {
    s_rank_filter_tab    = m_ranking_filter.tab;
    s_rank_filter_mode   = m_ranking_mode_conv[m_ranking_filter.mode];
    s_rank_filter_ship   = m_ranking_filter.ship;
    s_rank_filter_listno = 1;
  }

  function is_exit() {
    return (m_is_exec == false);
  }

  function is_cancel() {
    return (m_is_cancel == true);
  }

  function moveCursor(_key = false, _frame = 1.0) {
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
      m_cursor_trg = m_cursor_num.tofloat();
    }
    m_cursor_pos += (m_cursor_trg - m_cursor_pos) / _frame;
    m_cursor_filter = m_cursor_num;
    m_mot_filter.setVariable("cursor", m_cursor_pos);
  }

  function getMode() {
    return m_ranking_mode_conv[m_ranking_filter.mode];
  }
}

class RankingPersonalData {

  m_input           = null;
  m_repeat_setter   = null;
  m_entry_data      = null;
  m_layer           = null;
  m_font            = null;
  m_mode            = null;
  m_tab             = null;
  m_replay          = null;
  m_mot_personal    = null;
  m_is_exec         = null;
  m_is_download     = null;
  m_indicator_name  = null;

  m_is_error = null;


  m_ranking_mode_conv = [
    RANKING_MODE_ARCADE,
    RANKING_MODE_PREMIUM,
    RANKING_MODE_SEASY,
    RANKING_MODE_CUSTOM,
  ];

  function constructor(_entry, _rank, _mode, _tab, _layer, _font) {
    printf("RankingPersonalData : constructor.\n");

    m_input = ::g_input;
    m_repeat_setter = m_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

    m_entry_data = _entry;
    m_layer = _layer;
    m_font = _font;
    m_mode = _mode;
    m_tab = _tab;
    m_replay = _entry.m_has_attachment;
    m_is_exec = true;
    m_is_download = false;

    m_is_error = false;


    m_mot_personal = Motion(_layer);
    m_mot_personal.chara = "player_data";
    m_mot_personal.motion = "stand";
    m_mot_personal.visible = true;
    m_mot_personal.progress(0);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_mot_personal.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    local _ship_id = 0;
    local _ship    = 0;
    local _stage   = 0;
    local _country = 70;//空白、モーションに合わせること
    local _bit     = 0;

    if (System.getSpec() == "nx" && m_tab == RANKING_TAB_NET) {
      if ("group0" in _entry.m_columns) _ship_id = _entry.m_columns["group0"].tointeger();
      if ("group1" in _entry.m_columns) _stage   = _entry.m_columns["group1"].tointeger();
    } else {
      if ("0" in _entry.m_columns) _ship_id = _entry.m_columns["0"].tointeger();
      if ("1" in _entry.m_columns) _stage   = _entry.m_columns["1"].tointeger();
      if ("2" in _entry.m_columns && _tab == RANKING_TAB_NET) _country = _entry.m_columns["2"].tointeger();
      if ("3" in _entry.m_columns) _bit     = _entry.m_columns["3"].tointeger();
    }

    m_mot_personal.setVariable("font_color", 0);

    local _title_ctrl = ::g_emu_task.getStandaloneControl();
    _ship  = _title_ctrl.getFighterTypeFromRanking(_ship_id);
    printf("personal data (%03x): mode %d / ship %d / bit %d / stage %d\n", _ship_id, _mode, _ship, _bit, _stage);
    m_mot_personal.setVariable("mode_ranking", m_ranking_mode_conv[_mode]);
    m_mot_personal.setVariable("battle_ship",  _ship);
    m_mot_personal.setVariable("stage",        _stage);
    m_mot_personal.setVariable("kokki",        _country);
    if (m_tab == RANKING_TAB_NET) {
      if (!m_replay)
        m_mot_personal.setVariable("button_disp", 2);
    } else
    if (m_tab == RANKING_TAB_LOCALL) {
      m_mot_personal.setVariable("button_disp", 1);
    }
    initRankPanel(_rank);
    initDatePanel();
    initScorePanel();
    initYenPanel(_bit);
    initNamePanel();

//ルート表示
    local _route = _title_ctrl.getRouteFromRanking(_ship_id) ? 1 : 0;

    local _motion = m_mot_personal.getLayerMotion("route_1");
    if (_motion) _motion.setVariable("route_stage",  _ship % 3);
    _motion = m_mot_personal.getLayerMotion("route_2");
    if (_motion) _motion.setVariable("route_stage",  (_ship + 1 + _route) % 3);
    _motion = m_mot_personal.getLayerMotion("route_3");
    if (_motion) _motion.setVariable("route_stage",  (_ship + 2 - _route) % 3);

  }

  function exit() {
    m_repeat_setter = null;
    m_mot_personal = null;
  }

  function poll() {
    ::util_update_button_motion( m_mot_personal );

    if (m_is_exec) {
      if (m_tab == RANKING_TAB_NET) { // ダウンロードはネットランキングのみ
        if (m_replay && m_input.keyPressed(KEY.A)) {
          ::g_menu_sound.on_decide();

          local _net_ok = true;
//NX ネット非接続状態になっていたら、ダウンロードそのものを行いません
          if (System.getSpec() == "nx") {
            if ( SystemEtc.isConnectedNetwork() == false ) {
              ::motion_dialog_normal(12/*DIALOG_NORMAL_INFO_NETWORK_ERROR*/);   /// XXX isshiki 定数が使えないため直値指定（※要注意！！！）
              wait(0);
              _net_ok = false;

              m_is_download = false;
              m_is_exec = false;

              m_is_error = true;

              return;
            }
          }

//NXどこかでエラー検出ミスらしいが::g_ranking_ctrlはnullっぽい
//          if (!::ugc_error_dialog()) {
          if (_net_ok && ::g_ranking_manager && ::g_ranking_ctrl && !::ugc_error_dialog()) {
            m_is_download = true;
            m_is_exec = false;
            return;
          }
        }
        if (m_input.keyPressed(KEY.Y) && System.getSpec() == "ps4") {
          ::g_menu_sound.on_decide();
          ::g_ranking_manager.showPlayerProperty(m_entry_data);
          return;
        }
      }
      if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();
        m_is_download = false;
        m_is_exec = false;
        return;
      }
    }
  }

  function is_exit() {
    return (m_is_exec == false);
  }

  function is_download() {
    return (m_is_download == true);
  }

  function is_error() {
    return (m_is_error == true);
  }

  function initRankPanel(_rank) {
    local _num_name = [
      "rank_xxx0",
      "rank_xx0x",
      "rank_x0xx",
      "rank_0xxx",
      "rank_x0xxxx",
      "rank_0xxxxx",
    ];

    setNumberMot(_rank + 1, _num_name, m_mot_personal);

    if (_rank <= 3)
      m_mot_personal.setVariable("rank_josu", _rank);
    else
      m_mot_personal.setVariable("rank_josu", 3);
  }

  function initDatePanel() {
    local lang = ::sys_get_language_tag();
    local _date = m_entry_data.m_record_date;
    local _ye = _date.slice(0, 4);
    local _mo = _date.slice(5, 7);
    local _da = _date.slice(8, 10);
    local _hr = _date.slice(11, 13);
    local _mn = _date.slice(14, 16);

    if (System.getSpec() == "nx" && m_tab == RANKING_TAB_NET) { // ダウンロードの時刻をUTCからローカル時刻へ
      local _time = Time.mkutc(_ye.tointeger(), _mo.tointeger(), _da.tointeger(), _hr.tointeger(), _mn.tointeger(), 0);
      local _local_time = _time.tolocal();
      _ye = _local_time.year;
      _mo = _local_time.mon;
      _da = _local_time.mday;
      _hr = _local_time.hour;
      _mn = _local_time.min;
    }

    local _num_name = [
      "date_xxxx_xx_xx_xx_x0",
      "date_xxxx_xx_xx_xx_0x",
      "date_xxxx_xx_xx_x0_xx",
      "date_xxxx_xx_xx_0x_xx",
      "date_xxxx_xx_x0_xx_xx",
      "date_xxxx_xx_0x_xx_xx",
      "date_xxxx_x0_xx_xx_xx",
      "date_xxxx_0x_xx_xx_xx",
      "date_xxx0_xx_xx_xx_xx",
      "date_xx0x_xx_xx_xx_xx",
      "date_x0xx_xx_xx_xx_xx",
      "date_0xxx_xx_xx_xx_xx",
    ];
    local _mot = [];

    foreach (_n in _num_name) {
      _mot.append(m_mot_personal.getLayerMotion(_n));
    }

    // 念のためリージョン別に定義しておく
    switch(lang) {
      case LANGUAGE_TAG_JAPANESE:
        _mot[ 0].setVariable("num", (_mn.tointeger() /    1) % 10);
        _mot[ 1].setVariable("num", (_mn.tointeger() /   10) % 10);
        _mot[ 2].setVariable("num", (_hr.tointeger() /    1) % 10);
        _mot[ 3].setVariable("num", (_hr.tointeger() /   10) % 10);
        _mot[ 4].setVariable("num", (_da.tointeger() /    1) % 10);
        _mot[ 5].setVariable("num", (_da.tointeger() /   10) % 10);
        _mot[ 6].setVariable("num", (_mo.tointeger() /    1) % 10);
        _mot[ 7].setVariable("num", (_mo.tointeger() /   10) % 10);
        _mot[ 8].setVariable("num", (_ye.tointeger() /    1) % 10);
        _mot[ 9].setVariable("num", (_ye.tointeger() /   10) % 10);
        _mot[10].setVariable("num", (_ye.tointeger() /  100) % 10);
        _mot[11].setVariable("num", (_ye.tointeger() / 1000) % 10);
        break;
      case LANGUAGE_TAG_ENGLISH:
      case LANGUAGE_TAG_ENGLISH_UK:
      default:
        break;
    }
  }

  function initScorePanel() {
    local _score = m_entry_data.m_score;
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

    setNumberMot(_score, _num_name, m_mot_personal);
  }

  function initYenPanel(_bit) {
    local _num_name = [
      "lostnum_xxx0",
      "lostnum_xx0x",
      "lostnum_x0xx",
      "lostnum_0xxx",
    ];

    setNumberMotYen(_bit, _num_name, m_mot_personal);
  }

  function initNamePanel() {
    local bounds = System.getScreenBounds();
    local _scr_w = bounds.width;
    local _scr_h = bounds.height;
    _scr_w = _scr_w.tofloat() / SCREEN_XSIZE;
    _scr_h = _scr_h.tofloat() / SCREEN_YSIZE;

    local _l = m_mot_personal.getLayerGetter("name_area");
    local x = _l.left - ((_l.shape.right - _l.shape.left) / 2) + (8 * _scr_w);
    local y = _l.top - ((_l.shape.bottom - _l.shape.top) / 2) + (16 * _scr_h);

    m_indicator_name = IndicatorFitMaxWidth(m_layer, m_font, 280);
    m_indicator_name.setCoord(x, y);
    m_indicator_name.visible = true;

//NXはフォントに未登録の文字を「┼」（四角の中に？で作られた外字）へ変換して表示
    if (System.getSpec() == "nx")
      m_indicator_name.print(SystemEtc.correctID( m_font, m_entry_data.m_player_name, "|¦", "┼" ));
    else
      m_indicator_name.print(m_entry_data.m_player_name);
  }

  function setNumberMot(_num, _name, _mot) {
    local _num_mot;

    foreach (i , _n in _name) {
      _num_mot = _mot.getLayerMotion(_n);
      if (_num_mot) {
//何か意図を感じる、-1だとNONE表示か？
        if (_num >= 0) {
          if (_num > 0) {
            _num_mot.setVariable("num", _num % 10);
          } else {
            if (i == 0) 
              _num_mot.setVariable("num", 0);
            else
              _num_mot.setVariable("num", RANKING_NUM_GRAY);
          }
          _num /= 10;
        } else {
          _num_mot.setVariable("num", RANKING_NUM_NONE);
        }
      }
    }
  }

  function setNumberMotYen(_num, _name, _mot) {
    local _num_mot;

    foreach (i, _n in _name) {
      _num_mot = _mot.getLayerMotion(_n);
      if (_num_mot) {
        if (_num >= 0) {
          if (i == 0 || _num > 0)
            _num_mot.setVariable( "gsp_num", _num % 10);
          else
            _num_mot.setVariable( "gsp_num", RANKING_NUM_GRAY);
          _num /= 10;
        }
      }
    }
  }

};

class RankingLocalData {

  rank = null;
  score = null;
  date = null;
  entry = null;
  col0 = null; 
  col1 = null;
  col2 = null;
  col3 = null;
  replay = null;

  function constructor() {
    rank = 0, 
    score = 0, 
    date = "1900/01/01 00:00", 
    entry = 0, 
    col0 = "", 
    col1 = "", 
    col2 = "", 
    col3 = "", 
    replay = 0
  }

};


//
// 外部とのインターフェース
//

function getLocalEntryMax() {
  return LOCALRANK.ENTRY_MAX;
}

function getLocalRankOffset() {
  return LOCALRANK.MODE_OFFSET;
}

function getLocalRankCharaMax() {
  return LOCALRANK.CHARA_MAX;
}
