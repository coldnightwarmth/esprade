//----------------------------------------------------------------------
// ダイレクトメニュー予定地
//----------------------------------------------------------------------

function mode_direct_menu(_back_disable = false)
{
  local menu = ModeDirectMenu(_back_disable);
  return menu.exec();
}

// --

class ModeDirectMenu {
  m_layerBase = null;
  m_motion_menu = null;
  m_motion_bgm = null;
  m_motion_custom = null;

  m_BaseSetting = null;
  m_BaseSetting_backup = null;

  m_loop_result = null;
  m_loop_exit = null;

  m_back_disable = null;

  m_control = null;

  m_x = null;
  m_y = null;
  m_count = null;

  c_width = 2;
  c_height = 5;
  c_cursor_width = [2,2,2,1,1];
  c_cursor = [
    [[  0,  0,0.0,1],[311,  0,0.0,1]],
    [[  0, 99,0.0,0],[311, 99,0.0,1]],
    [[  0,198,0.0,0],[311,198,0.0,2]],

    [[155,311,1.0,0],[311,310,0.0,0]],
    [[154,413,2.0,0],[311,413,0.0,0]],
  ];
  c_exec_func = [
    ["_exec_GameMode"   ,"_exec_GameMode"   ],
    ["_exec_ACChallenge","_exec_GameMode"   ],
    ["_exec_Osarai"     ,"_exec_GameMode"   ],
    ["_exec_Room"       ,"_exec_StageSelect"],
    ["_exec_Manual"     ,"_exec_StageSelect"]//マニュアル予定地
  ];
  c_gamemode = [
    [0,2],
    [4,1],
    [4,3],
    [4,4],
    [4,4],
  ];

  c_move_anime_frame = 10;
  c_move_wait_count = 5;
  c_base_setting = 4;
  c_bgm_num = 3;
  c_gamemode_custom = 3;
  c_gamemode_num = 4;

  c_ret_stage_select = 99;

  m_base_setting_list = [];
  m_base_setting_num = 0;

//BGMの一時保存
  m_bgm_mode = null;

  constructor(_back_disable) {
    m_back_disable = _back_disable;

    if (!isMasterBuild()) c_cursor_width = [2,2,2,1,2];

//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    // モーション関連の初期化
    local _motionRsc = Resource();
    local _motionPath = conv_path("motion/title_ui_direct_esp_ac.psb");
    local _motionPath2 = conv_path("motion/title_pause_menu.psb");
    _motionRsc.load(_motionPath,_motionPath2);
    while (_motionRsc.loading) wait(0);

    //メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = ScaledLayer(util_get_menu_layerFolder());
    m_layerBase.registerMotionResource(::g_common_ui_rsc);
    m_layerBase.registerMotionResource(_motionRsc.find(_motionPath));
    m_layerBase.registerMotionResource(_motionRsc.find(_motionPath2));
    m_layerBase.priority = 0;
    m_layerBase.smoothing = true;

    m_motion_menu = Motion(m_layerBase);
    m_motion_menu.chara = "direct_menu";
    m_motion_menu.motion = "stand";
    m_motion_menu.visible = true;
    m_motion_menu.setVariable("button_pattern",m_back_disable ? 1 : 4);

    m_motion_bgm = Motion(m_layerBase);
    m_motion_bgm.chara = "bgmset_setting";
    m_motion_bgm.motion = "stand";
    m_motion_bgm.visible = false;

    m_motion_custom = Motion(m_layerBase);
    m_motion_custom.chara = "custom_basesetting";
    m_motion_custom.motion = "stand";
    m_motion_custom.visible = false;

    local _title_prof = ::get_current_title_prof();
//BGMの数設定
    if ("bgmmode_num" in _title_prof) {
      c_bgm_num = _title_prof.bgmmode_num;
    }

    if ("custom_base_setting_list" in _title_prof) {
      m_base_setting_list = _title_prof.custom_base_setting_list;
      m_base_setting_num = m_base_setting_list.len();
      c_base_setting = m_base_setting_num + 1;
    }
    m_BaseSetting = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_custom_base_setting();
    m_BaseSetting_backup = m_BaseSetting;

    m_x = 0;
    m_y = 0;
    m_count = 0;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion_menu.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_bgm.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_custom.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function exec() {
    m_loop_result = 0;
    m_loop_exit = false;

    m_motion_menu.setVariable("cursor_pos_x",c_cursor[m_y][m_x][0]);
    m_motion_menu.setVariable("cursor_pos_y",c_cursor[m_y][m_x][1]);
    m_motion_menu.setVariable("frame_size"  ,c_cursor[m_y][m_x][2]);

    m_bgm_mode = [0,0,0,0];
    for(local i = 0;i < c_gamemode_num;i++) {
      m_bgm_mode[i] = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_bgm_set_mode( i );
    }

    _update_menu();

    while (m_loop_exit == false) {
      ::util_update_button_motion( m_motion_menu );

      wait();
      if (m_count > 0) m_count--;

      if (m_count == 0 && ::g_input.keyPressed(KEY.UP)) {
        if (m_y > 0) {
          m_y--;
          if (m_x > c_cursor_width[m_y] - 1) m_x = c_cursor_width[m_y] - 1
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_y == 3) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.DOWN)) {
        if (m_y < c_height - 1) {
          m_y++;
          if (m_x > c_cursor_width[m_y] - 1) m_x = c_cursor_width[m_y] - 1
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_y == 3) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.LEFT)) {
        if (m_x > 0) {
          m_x--;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_y == 3) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.RIGHT)) {
        if (m_x < c_cursor_width[m_y] - 1) {
          m_x++;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_y == 3) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        this[c_exec_func[m_y][m_x]]();
      } else if (::g_input.keyPressed(KEY.Y)) {
        local _gamemode = c_gamemode[m_y][m_x];
        if (_gamemode == c_gamemode_custom) {
          ::g_menu_sound.on_decide();
          _exec_customset(_gamemode);
        } else if (_gamemode < c_gamemode_num) {
          ::g_menu_sound.on_decide();
          _exec_bgmset(_gamemode);
        }
      } else if (m_back_disable == false && ::g_input.keyPressed(KEY.B)) {
        m_loop_result = 0;
        m_loop_exit = true;
        ::g_menu_sound.on_back();
      }
    }

    if ( m_loop_result != 0 && m_loop_result != c_ret_stage_select) {
      for(local i = 0;i < c_gamemode_num;i++) {
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( i , m_bgm_mode[i]);
      }
    }

    return m_loop_result;
  }

  function _cursor_anime() {
    m_motion_menu.setVariable("button_pattern",c_cursor[m_y][m_x][3] + (m_back_disable ? 0 : 3));

    m_motion_menu.animateVariable("cursor_pos_x",c_cursor[m_y][m_x][0],c_move_anime_frame);
    m_motion_menu.animateVariable("cursor_pos_y",c_cursor[m_y][m_x][1],c_move_anime_frame);
    m_motion_menu.animateVariable("frame_size"  ,c_cursor[m_y][m_x][2],c_move_anime_frame);
    m_count = c_move_wait_count;
  }

  function _update_menu() {
    local _mode_layer_name = ["mode_ac","mode_se","mode_ar","mode_cu"];
    for(local i=0;i<c_gamemode_num;i++) {
      local _motion_layer = m_motion_menu.getLayerMotion(_mode_layer_name[i]);
      if (_motion_layer) {
//モード別のBGM
        local _bgmMode = m_bgm_mode[i];
        local _table = [1,0,2];
        _motion_layer.setVariable("bgm_set",_table[_bgmMode]);
      }
    }
  }

  function _update_bgm_motion(_motion,_bgmMode) {
    _motion.setVariable("bgm_set_panel",_bgmMode);
    _motion.setVariable("bgm_set_sankaku_l",_bgmMode == 0 ? 1 : 2);
    _motion.setVariable("bgm_set_sankaku_r",_bgmMode == (c_bgm_num - 1) ? 3 : 2);
  }

  function _exec_bgmset(_gamemode) {
    local _bgmMode = m_bgm_mode[_gamemode];
    _update_bgm_motion(m_motion_bgm,_bgmMode);
    m_motion_bgm.visible = true;

    local _loop_exit = false;
    while (_loop_exit == false) {
      wait();

      if (::g_input.keyPressed(KEY.LEFT)) {
        if (_bgmMode > 0) {
          _bgmMode--;
          _update_bgm_motion(m_motion_bgm,_bgmMode);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (::g_input.keyPressed(KEY.RIGHT)) {
        if (_bgmMode < c_bgm_num - 1) {
          _bgmMode++;
          _update_bgm_motion(m_motion_bgm,_bgmMode);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        m_bgm_mode[_gamemode] = _bgmMode;
        _update_menu();
        _loop_exit = true;
        ::g_menu_sound.on_decide();
      } else if (::g_input.keyPressed(KEY.B)) {
        _loop_exit = true;
        ::g_menu_sound.on_back();
      }
    }

    m_motion_bgm.visible = false;
  }


  function _update_base_setting_motion(_motion,_base_setting) {
    _motion.setVariable("base_setting_panel",_base_setting);
    _motion.setVariable("base_setting_sankaku_l",_base_setting == 0 ? 1 : 2);
    _motion.setVariable("base_setting_sankaku_r",_base_setting == (c_base_setting - 1) ? 3 : 2);
  }
  function _custom_cursor_anime(_y) {
    m_motion_custom.animateVariable("cursor_position",2.0 + _y,c_move_anime_frame);
    m_count = c_move_wait_count;
  }
  function _exec_customset(_gamemode) {
    local _bgmMode = m_bgm_mode[_gamemode]
    _update_bgm_motion(m_motion_custom,_bgmMode);
    m_motion_custom.visible = true;

    _update_base_setting_motion(m_motion_custom,m_BaseSetting);

    m_motion_custom.setVariable("cursor_position"  ,2.0);
    local _y = 0;


    local _loop_exit = false;
    while (_loop_exit == false) {
      wait();
      if (m_count > 0) m_count--;

      if (m_count == 0 &&  ::g_input.keyPressed(KEY.UP)) {
        if (_y > 0) {
          _y--;
          _custom_cursor_anime(_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 &&  ::g_input.keyPressed(KEY.DOWN)) {
        if (_y < 1) {
          _y++;
          _custom_cursor_anime(_y);
          ::g_menu_sound.on_move_cursor();
        }
      } else if (::g_input.keyPressed(KEY.LEFT)) {
        if (_y == 0) {
          if (m_BaseSetting > 0) {
            m_BaseSetting--;
            _update_base_setting_motion(m_motion_custom,m_BaseSetting);
            ::g_menu_sound.on_move_cursor();
          }
        } else {
          if (_bgmMode > 0) {
            _bgmMode--;
            _update_bgm_motion(m_motion_custom,_bgmMode);
            ::g_menu_sound.on_move_cursor();
          }
        }
      } else if (::g_input.keyPressed(KEY.RIGHT)) {
        if (_y == 0) {
          if (m_BaseSetting < c_base_setting - 1) {
            m_BaseSetting++;
            _update_base_setting_motion(m_motion_custom,m_BaseSetting);
            ::g_menu_sound.on_move_cursor();
          }
        } else {
          if (_bgmMode < c_bgm_num - 1) {
            _bgmMode++;
            _update_bgm_motion(m_motion_custom,_bgmMode);
            ::g_menu_sound.on_move_cursor();
          }
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        m_bgm_mode[_gamemode] = _bgmMode;
        _update_menu();
        _loop_exit = true;
        ::g_menu_sound.on_decide();
      } else if (::g_input.keyPressed(KEY.B)) {
        _loop_exit = true;
        ::g_menu_sound.on_back();
      }
    }

    m_motion_custom.visible = false;
  }



  function _decide(_GameMode) {

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", _GameMode );
      pause_main_gamemode_set_preset(_GameMode);//bgmはここで設定されているので、次に上書き

      ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
      ::g_menu_sound.on_decide();


      if (_GameMode == GameMode.CUSTOM) {
//カスタムのセッティング記憶用インデックステーブルの再作成
        local _param = ::util_load_config(::conv_path(CONFIG_TITLE_SETTING_GAME_MENU_PATH))["param"];
        local PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE = [];
        foreach (id in _param.layout)
          if (id != null && "default_setting" in _param[id]) PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE.append(id);

        if (m_BaseSetting == 0) {
          for (local i=0;i<system_data_setting_game_setting_num();i++) {
            local _v = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_custom_setting(i);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index(PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE[i],_v);
          }
        } else {
//printf("m_BaseSetting %d : m_base_setting_num %d :m_base_setting_list[m_BaseSetting-1] %d\n",
//m_BaseSetting,m_base_setting_num,m_base_setting_list[m_BaseSetting-1]);

//カスタムでベースセッティングが各モードのときはプリセット設定して、ベースモードを記録します
          if (m_base_setting_num > 0 && m_BaseSetting > 0 && m_BaseSetting <= m_base_setting_num) {
            local _base_setting = m_base_setting_list[m_BaseSetting-1];
            custom_base_set_preset(_base_setting);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_base_setting(m_BaseSetting);
          }

          for (local i=0;i<system_data_setting_game_setting_num();i++) {
            local _v = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index(PAUSE_MAIN_SETTEING_GAME_INDEX_TABLE[i]);
//            printf("%d ",_v);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_custom_setting(i, _v );
          }
//          printf("\n");
        }
      }

//モード別のBGMに切り替えます
      local _bgmMode = m_bgm_mode[_GameMode]
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "bgmMode", _bgmMode );

/*
// モード変更によるダイアログ処理
      if (m_mode_change_dialog) {
        if (_GameMode == GameMode.SUPER_EASY) {
          if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_gamemode_supereasy() == 0) {
            local _ret = motion_dialog_big(DIALOG_BIG_SUPER_EASY,false);
            if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_gamemode_supereasy(1);
            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
            ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
          }
        } else if (_GameMode == GameMode.PREMIUM) {
          if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_gamemode_fever() == 0) {
            local _ret = motion_dialog_big(DIALOG_BIG_FEVER,false);
            if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_gamemode_fever(1);
            ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
            ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
          }
        }
      }
*/


  }

  function _reset_to_style_normal() {
    ::g_emu_task.setAttribute("x-style", STYLE_0_NORMAL);//ノーマルモードへ戻します

//モードごとBGMの記録
    for(local i = 0;i < c_gamemode_num;i++) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( i , m_bgm_mode[i]);
    }
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SCREEN);//セーブ要求をつくるだけっぽい
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GADGET);//セーブ要求をつくるだけっぽい
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SOUND);//セーブ要求をつくるだけっぽい
    this._check_autosave();//要求に対して、実際のセーブ

    m_loop_exit = true;

//セッティングのエミュ反映
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).update_system();
//リセット処理
    ::reset_emulator("hot_reset");
    if (null != m_control) m_control.sys_reset(false//リプレイ再生中ではない
, ::g_emu_task, ::g_systemdata);
    if (null != ::g_title_gadget) ::g_title_gadget.sys_reset(::g_emu_task);
    ::set_wallpaper();
  }

  function _is_GameMode(_game_mode) {
    local _current_mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
    return (_current_mode == _game_mode) ? true : false;
  }


  function _exec_GameMode() {
    local _gamemode = 0;
    if (m_x == 1) _gamemode = (m_y == 0) ? 2 : (m_y * 2 - 1);

    local _cancel = false;
    if (m_back_disable == false && m_control.isNormalStyle() && _is_GameMode(_gamemode)) {
//モード別のBGMが一致しているか
      local _bgmMode = m_bgm_mode[_gamemode];
      local _bgm = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "bgmMode" );
      if (_bgmMode == _bgm && (_gamemode != GameMode.CUSTOM || m_BaseSetting == m_BaseSetting_backup)) _cancel = true;
    }

    if (_cancel) {
      m_loop_result = 0;
      m_loop_exit = true;
    } else {
      _decide(_gamemode);
      m_loop_result = 1 + _gamemode;
      _reset_to_style_normal();

      ::g_title_wipe.open();
    }
  }

  function _check_autosave() {
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
      if ( ::is_savedata_capture() ) { // 上位階層で既にキャプチャされていて設定変更があった場合、セーブデータicon用 emu画面キャプチャし直し
        ::release_savedata_capture();
        ::create_savedata_capture();
      }
    }
  }

  function _exec_ModeSelect() {
    local menu = PauseMenuModeSelectMenu();
    local _menu_ret = menu.exec();

    if (m_control.getStyle() != STYLE_0_NORMAL || _menu_ret == "reset") {
      m_loop_result = 6;
      _reset_to_style_normal();
    }
  }

  function _exec_ACChallenge() {
    if (m_back_disable == false && m_control.isAcChallengeStyle()) {
      ::g_menu_sound.on_back();
      m_loop_result = 0;
      m_loop_exit = true;
    } else {
      ::g_menu_sound.on_decide();

      m_control.StartUpToOsaraiStyle();
      m_control.setupAcChallengeFlow();

      m_loop_result = 7;
      m_loop_exit = true;
      ::reset_emulator("hot_reset");//リセットをかけるとプレイ中ではなくなるため、READY表示がでない

//ポーズメニュー要求され、自動的にosarai_menuが立ち上がる
      m_control.m_title_need_pause = true;
      m_control.m_challenge_start = true; //チャレンジ開始

      ::g_title_wipe.open();
    }
  }
  function _exec_Osarai() {
    if (m_back_disable == false && m_control.isOsaraiStyle()) {
      ::g_menu_sound.on_back();
      m_loop_result = 0;
      m_loop_exit = true;
    } else {
      ::g_menu_sound.on_decide();

      m_control.StartUpToOsaraiStyle();
      m_control.setupOsarai1flow();

      m_loop_result = 8;
      m_loop_exit = true;
      ::reset_emulator("hot_reset");//リセットをかけるとプレイ中ではなくなるため、READY表示がでない

//おさらいポーズメニュー要求され、自動的にosarai_menuが立ち上がる
      m_control.m_title_need_pause = true;
      m_control.m_osarai_start = true; //おさらい開始

      ::g_title_wipe.open();
    }
  }

  function _exec_Room() {
    if (m_back_disable == false && m_control.isRoomMissionStyle()) {
      ::g_menu_sound.on_back();
      m_loop_result = 0;
      m_loop_exit = true;
    } else {
      m_control.StartUpToRoomStyle();
      m_control.setupRoomMissionFlow();

      m_loop_result = 9;
      m_loop_exit = true;

      ::reset_emulator("hot_reset");//リセットをかけるとプレイ中ではなくなるため、READY表示がでない

//ポーズメニュー要求され、自動的にosarai_menuが立ち上がる
      m_control.m_title_need_pause = true;
      m_control.m_room_start = true; //部屋開始

      ::g_title_wipe.open();
    }
  }


  function _exec_Manual() {
    printf("Manual\n");
    ::util_load_script( conv_path("script/title_mode_manual.nut") );
    mode_manual();
  }

  function _exec_StageSelect() {
    ::util_load_script( conv_path("script/title_mode_stage_select.nut") );
    if (mode_stage_select()) {
      m_loop_exit = true;
      m_loop_result = c_ret_stage_select;
    }
  }
};
