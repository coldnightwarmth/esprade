//----------------------------------------------------------------------
// おさらいメニュー
//----------------------------------------------------------------------


function mode_osarai_menu()
{
  local menu = ModeOsaraiMenu();
  return menu.exec();
}

// --



class ModeOsaraiMenu {
  m_repeat_setter = null;
  m_layerBase = null;
  m_layerOverrap = null;
  m_motion = null;

  m_title_control = null;

  m_loop_result = null;
  m_loop_exit = null;

  c_width = 5;
  c_height = 5;

  c_cursor_x_diff = 190;
  c_cursor_y_diff = 148;

  c_move_anime_frame = 8;
  c_move_wait_count = 3;
  m_count = null;

  m_motion_kizuna = null;
  c_digit_num = 9;
  c_score_digit_num = 9;
  c_get_point_digit_num = 6;

  constructor() {
//参照が残らないように弱参照にします
    m_title_control = ::g_emu_task.getStandaloneControl().weakref();

    // モーションの前提となる、絆表示番号の生成
    m_title_control.osaraiGuiCreateKizunaDispNum();

    // モーション関連の初期化
    local _motionRsc = Resource();
    local _motionPath = conv_path("motion/title_ui_direct_esp_ac.psb");
    _motionRsc.load(_motionPath);
    while (_motionRsc.loading) wait(0);

    //メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = ScaledLayer(util_get_menu_layerFolder());
    m_layerBase.registerMotionResource(::g_common_ui_rsc);
    m_layerBase.registerMotionResource(_motionRsc.find(_motionPath));
    m_layerBase.priority = 0;
    m_layerBase.smoothing = true;

    m_layerOverrap = ScaledLayer(util_get_menu_layerFolder());
    m_layerOverrap.registerMotionResource(::g_common_ui_rsc);
    m_layerOverrap.registerMotionResource(_motionRsc.find(_motionPath));
    m_layerOverrap.priority = 1;
    m_layerOverrap.smoothing = true;

    m_motion = Motion(m_layerBase);
    m_motion.chara = "kizuna_menu";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.progress(1);
    m_motion.setVariable("popup_disable",1);
//    m_motion.setVariable("kizuna_unlock",m_title_control.osaraiGuiGetCharUnlockStatus());

    local _point = m_title_control.osaraiGuiGetKizunaPoint();

//絆ポイントの表示、ひとまずメニュー開始時だけ
    m_motion_kizuna = [];
    for (local i = 0; i < c_digit_num;i++) {
      m_motion_kizuna.append(m_motion.getLayerMotion(format("kizuna_point_%1d",i)));
    }
    local _array = ::g_emu_task.splitNumArrayColor2(_point, c_digit_num);
    for (local i=0;i < c_digit_num;i++) {
      local _mot = m_motion_kizuna[i];
      if(_mot) {
        _mot.setVariable("hako_num"     , _array[i] == 10 ? 0 : _array[i] );
        _mot.setVariable("hakonum_color", _array[i] == 10 ? 5 : 4);
      }
    }

//各カケラの情報表示
    for (local _i=0;_i<c_height;_i++) {
      for (local _j=0;_j<c_width;_j++) {
        local _motion = m_motion.getLayerMotion(format("kizuna_button_%1d-%1d",1 + _i,1 + _j));
        if (_motion) {
          local _stateNum = m_title_control.m_osaraiTimestampAndStateNum[_i * c_width + _j][1];
          if (m_title_control.hs_isExistOsarai(_stateNum)) {
// 絆表示番号
            local _dispNum = m_title_control.osaraiGuiGetKizunaDispNum(_stateNum) + 1;
            local _motion_0 = _motion.getLayerMotion("kakera_no0");
            local _motion_1 = _motion.getLayerMotion("kakera_no1");
            if (_motion_0) {
              _motion_0.setVariable("score_color",4);
              _motion_0.setVariable("score_num",(_dispNum ) % 10);
            }
            if (_motion_1) {
              _motion_1.setVariable("score_color",4);
              _motion_1.setVariable("score_num",(_dispNum / 10) % 10);
            }

// エリア番号（仮称）
            _motion.setVariable("kizuna_area",m_title_control.osaraiGuiGetAreaAreaNo(_stateNum));
            _motion.setVariable("stage_no",m_title_control.osaraiGuiGetAreaStageNo(_stateNum));

// 自機タイプ & カラー4色ずつ
            _motion.setVariable("player_type",m_title_control.osaraiGuiGetFighterTypeAndColor(_stateNum));

// PLAY SIDE
            _motion.setVariable("play_side",m_title_control.osaraiGuiGetPlaySide(_stateNum) + 1);

// クリアグレード
            _motion.setVariable("trophy_result",m_title_control.osaraiGuiGetClearGrade(_stateNum));
          } else {
            local _motion_0 = _motion.getLayerMotion("kakera_no0");
            local _motion_1 = _motion.getLayerMotion("kakera_no1");
            if (_motion_0) {
              _motion_0.setVariable("score_color",4);
              _motion_0.setVariable("score_num", 10);
            }
            if (_motion_1) {
              _motion_1.setVariable("score_color",4);
              _motion_1.setVariable("score_num", 10);
            }

            _motion.setVariable("kizuna_area",0);
            _motion.setVariable("stage_no",0);
            _motion.setVariable("player_type",8);
            _motion.setVariable("play_side",0);
            _motion.setVariable("play_grade",0);
          }
        }
      }
    }

    m_repeat_setter = ::g_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN | KEY.LEFT | KEY.RIGHT), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function exec() {
    ::g_title_wipe.close();

    m_loop_result = 0;
    m_loop_exit = false;
    local _count = 0;
    local _x = 0;
    local _y = 0;
    m_count = 0;

    m_motion.setVariable("cursor_pos_x",_x * c_cursor_x_diff);
    m_motion.setVariable("cursor_pos_y",_y * c_cursor_y_diff);

    while (m_loop_exit == false) {
      ::util_update_button_motion( m_motion , 2);
      wait();
      if (m_count > 0) m_count--;

//背景だけ表示機能はなし
      m_motion.setVariable("button_disable", 0 );

      if (m_count == 0 && ::g_input.keyPressed(KEY.UP)) {
        _count = 0;
        if (_y > 0) {
          _y--;
          _cursor_anime(_x,_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.DOWN)) {
        _count = 0;
        if (_y < c_height - 1) {
          _y++;
          _cursor_anime(_x,_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.LEFT)) {
        _count = 0;
        if (_x > 0) {
          _x--;
          _cursor_anime(_x,_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.RIGHT)) {
        _count = 0;
        if (_x < c_width - 1) {
          _x++;
          _cursor_anime(_x,_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        if (onDECIDE(m_title_control.m_osaraiTimestampAndStateNum[_y * c_width + _x][1])) {
          ::g_emu_task.getStandaloneControl().m_osarai_omakase = false; //おさらいを選択して開始
          ::g_menu_sound.on_decide();
        }
        _count = 0;
      } else if (::g_input.keyPressed(KEY.X)) {
        if (m_title_control.hs_countOsarai() > 0) {
          ::g_menu_sound.on_decide();
          if (onDECIDE(m_title_control.osaraiGuiGetOmakaseArea()))
            ::g_emu_task.getStandaloneControl().m_osarai_omakase = true; //おさらいをおまかせで開始
        }
        _count = 0;
      } else if (::g_input.keyPressed(KEY.Y)) {
        if (System.getSpec() != "win") {
          ::g_menu_sound.on_decide();
          if (ranking_is_network_ok_with_sign_in()) {
            local _ranking = KizunaRankingViewer(m_layerBase,m_layerOverrap);
            _ranking.exec();
          } else {
            local _net = null;
            if (System.getSpec() == "nx")
              _net = ::g_CommonSession.net;
            else
              _net = NetworkModule(null);

        // サインアウトしている場合
            if (System.getSpec() == "ps4" && !_net.isSignedinUser()) {
              printf(">>>>>> Signed out.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_SIGNOUT);
            } else if (!_net.isConnected()) {
        // ネットワークステータスがエラーの場合
              printf(">>>>>> Network error.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            } else if (::g_network_status == NETWORK_STATUS_NONE) {
        // ネットワークステータスがなしの場合（念のためネットワークエラー扱い）
              printf(">>>>>> Status none.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            } else {
        //他のエラー
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            }
          }
        }
        _count = 0;
      } else if (::g_input.keyPressed(KEY.START)) {
        ::g_menu_sound.on_decide();
        ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
        local _ret = mode_direct_menu();
        if (_ret > 0) {
          m_loop_result = (1 <= _ret && _ret <= 6) ? MENU_RESULT.NEED_RESET : MENU_RESULT.EXIT;//ひとまず通常スタイルは全部リセット
          ::g_emu_task.getStandaloneControl().m_osarai_start = false; //おさらい開始時フラグをリセットしておきます
//返り値をセットして、メニューを終了します
          m_loop_exit = true;
        }
      }

      _count++;
      if (_count == 60*3) {
        m_motion.setVariable("popup_disable", 0 );
        _update_popup(_y * c_width + _x);
      } else if (_count < 60*3) {
        m_motion.setVariable("popup_disable",1);
      }
    }
    return m_loop_result;
  }

  function _cursor_anime(_x,_y) {
    m_count = c_move_wait_count;
    m_motion.animateVariable("cursor_pos_x",_x * c_cursor_x_diff,c_move_anime_frame);
    m_motion.animateVariable("cursor_pos_y",_y * c_cursor_y_diff,c_move_anime_frame);
  }

  function onDECIDE(_value) {
    printf(("■ title_mode_osarai_menu.nut DECIDE ■\n"));
    if (_value > OSARAI_HEAD_NUM-1) _value = OSARAI_HEAD_NUM-1;

    local _control = ::g_emu_task.getStandaloneControl();

//指定おさらいが存在するか？将来的には存在しないおさらいを選択すること自体できないはずだがfail safeにもなる
    if (_control.hs_isExistOsarai(_value)) {
//おさらいのプレイサイドにコントローラが割り当てられていない時は警告ダイアログを表示します
      local _play_side = _control.osaraiGuiGetPlaySide(_value);
      if (_play_side < 0 || _play_side > 1) _play_side = 0;
      local _not_assign = false;
      if (System.getSpec() == "nx") {
        local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
        local _value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_play_side();
        if (_value > 1) _value = 0;
        if (_play_side == _value) {
          if (!(::g_inputHub.inputAt(9).isConnected())) {
            local _input = ::g_inputHub.inputAt(paramLists_IDs[_play_side] + 1);//1Pバインドされたインプトハブ
            if (!(_input.isConnected())) _not_assign = true;
          }
        } else {
          local _input = ::g_inputHub.inputAt(paramLists_IDs[_play_side] + 1);//2Pバインドされたインプトハブ
          if (!(_input.isConnected())) _not_assign = true;
        }
      } else {
        local _data = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
        if(_data[_play_side] == -1) _not_assign = true;
      }
      if (_not_assign) ::motion_dialog_normal(DIALOG_NORMAL_INFO_CONTROLLER_NOT_ASIGN);

//おさらい開始処理、すでに行われているはずだが、念のため
      _control.StartUpToOsaraiStyle();

//返り値をセットして、メニューを終了します
      m_loop_result = 1;
      m_loop_exit = true;

//おさらいフロー開始します、ロードはこの中で行われる
      _control.startOsaraiFlowByMenu(_value);

      return true;
    }
    return false;
  }

  function _func_grade(_motion,_point) {
    local _array = ::g_emu_task.splitNumArrayColor2(_point, c_get_point_digit_num);
    for(local i=0;i<c_get_point_digit_num;i++) {
      local _mot = _motion.getLayerMotion(format("detail_kizuna_point_%1d",i));
      if (_mot) {
        _mot.setVariable("hako_num"     , _array[i] == 10 ? 0 : _array[i]);
        _mot.setVariable("hakonum_color", _array[i] == 10 ? 5 : 4);
      }
    }
  }

  function _func_clock(_mot,_clock) {
    local time = Time.at(_clock);
    local _motion = _mot.getLayerMotion("date_min_0");
    if (_motion) _motion.setVariable("num",time.min % 10);
    _motion = _mot.getLayerMotion("date_min_1");
    if (_motion) _motion.setVariable("num",time.min / 10);
    _motion = _mot.getLayerMotion("date_hour_0");
    if (_motion) _motion.setVariable("num",time.hour % 10);
    _motion = _mot.getLayerMotion("date_hour_1");
    if (_motion) _motion.setVariable("num",time.hour / 10);

    _motion = _mot.getLayerMotion("date_year_3");
    if (_motion) _motion.setVariable("num",(time.year / 1000) % 10);
    _motion = _mot.getLayerMotion("date_year_2");
    if (_motion) _motion.setVariable("num",(time.year / 100)  % 10);
    _motion = _mot.getLayerMotion("date_year_1");
    if (_motion) _motion.setVariable("num",(time.year / 10)   % 10);
    _motion = _mot.getLayerMotion("date_year_0");
    if (_motion) _motion.setVariable("num",time.year % 10);

    _motion = _mot.getLayerMotion("date_month_1");
    if (_motion) _motion.setVariable("num",time.mon / 10);
    _motion = _mot.getLayerMotion("date_month_0");
    if (_motion) _motion.setVariable("num",time.mon % 10);

    _motion = _mot.getLayerMotion("date_day_1");
    if (_motion) _motion.setVariable("num",time.mday / 10);
    _motion = _mot.getLayerMotion("date_day_0");
    if (_motion) _motion.setVariable("num",time.mday % 10);
  }


  function _update_popup(_index) {
    local _control = ::g_emu_task.getStandaloneControl();
    local _value = m_title_control.m_osaraiTimestampAndStateNum[_index][1]

    if (_control.hs_isExistOsarai(_value)) {
      m_motion.setVariable("detail_nodata",0);

      local _motion = m_motion.getLayerMotion("popup");
      if (_motion) {
        _motion.setVariable("kizuna_area",_control.osaraiGuiGetAreaAreaNo(_value));
        _motion.setVariable("stage_no",_control.osaraiGuiGetAreaStageNo(_value));

        local _grade = _control.osaraiGuiGetClearGrade(_value);
        _motion.setVariable("play_grade",_grade);
        if (_grade == 3) {
          _motion.setVariable("award_disp",2);
        } else if (_grade == 2) {
          _motion.setVariable("award_disp",1);
// 手ほどき金
          local _gold = _control.osaraiGuiGetProcureKizunaPointGold(_value, _grade);
          local _mot = _motion.getLayerMotion("kizuna_point_gold");
          if (_mot) _func_grade(_mot,_gold);
        } else {
          _motion.setVariable("award_disp",0);
// 手ほどき金
          local _gold = _control.osaraiGuiGetProcureKizunaPointGold(_value, _grade);
          local _mot = _motion.getLayerMotion("kizuna_point_gold");
          if (_mot) _func_grade(_mot,_gold);
// 手ほどき銀
          local _silver = _control.osaraiGuiGetProcureKizunaPointSilver(_value, _grade);
          _mot = _motion.getLayerMotion("kizuna_point_silver");
          if (_mot) _func_grade(_mot,_silver);
        }

        local _score = _control.osaraiGuiGetScore(_value);
        local _array = ::g_emu_task.splitNumArrayColor2(_score, c_score_digit_num);
        for(local i=0;i<c_score_digit_num;i++) {
          local _mot = _motion.getLayerMotion(format("score_num_%1d",i));
          if (_mot) _mot.setVariable("num",_array[i]);
        }

// 残機
        _motion.setVariable("detail_ship_count",_control.osaraiGuiGetStock(_value));
        _motion.setVariable("player_type",_control.osaraiGuiGetFighterTypeAndColor(_value));
        _motion.setVariable("play_side",_control.osaraiGuiGetPlaySide(_value) + 1);
// 残ボム
        _motion.setVariable("detail_bomb_count",_control.osaraiGuiGetBomb(_value));
// 日時（ミスの瞬間）
        local _clock = _control.osaraiGuiGetMissTimeStamp(_value);
        _func_clock(_motion,_clock);

        local _mot = _motion.getLayerMotion("kakera_no0");
        if (_mot) {
          _mot.setVariable("score_num",(_index + 1)        % 10);
          _mot.setVariable("score_color",4);
        }
        _mot = _motion.getLayerMotion("kakera_no1");
        if (_mot) {
          _mot.setVariable("score_num",((_index + 1) / 10) % 10);
          _mot.setVariable("score_color",4);
        }
      }
    } else {
      m_motion.setVariable("detail_nodata",1);
    }

    m_motion.setVariable("popup_pos",(_index / c_width <= 2) ? 0 : 1);
  }
};


