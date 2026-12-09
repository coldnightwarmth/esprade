//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------



function mode_top_menu()
{
// モーション関連の初期化
  local _motionRsc = Resource();
  local _motionPath = conv_path("motion/title_opening.psb");
  _motionRsc.load(_motionPath);
  while (_motionRsc.loading) wait(0);

//メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
  local _layerBase = ScaledLayer(util_get_menu_layerFolder());
  _layerBase.registerMotionResource(::g_common_ui_rsc);
  _layerBase.registerMotionResource(_motionRsc.find(_motionPath));
  _layerBase.priority = 0;
  _layerBase.smoothing = true;

  local menu = ModeTopMenu(_layerBase);
  return menu.exec( true );
}


class ModeTopMenuBase {
  m_layerBase = null;
  m_motion_menu = null;

  m_loop_result = null;
  m_loop_exit = null;

  m_x = null;
  m_y = null;
  m_count = null;

  c_move_anime_frame = 10;
  c_move_wait_count = 5;

  constructor(_layerBase) {
    //メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = _layerBase;

    m_x = 0;
    m_y = 0;
    m_count = 0;
  }

  function _make_motion( _chara) {
    m_motion_menu = Motion(m_layerBase);
    m_motion_menu.chara = _chara;
    m_motion_menu.motion = "stand";
    m_motion_menu.visible = true;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion_menu.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }
  }


  function exec(_back_disable = false) {
    m_loop_result = 0;
    m_loop_exit = false;

    m_motion_menu.setVariable("frame_position_x",c_cursor[m_y][m_x][0]);
    m_motion_menu.setVariable("frame_position_y",c_cursor[m_y][m_x][1]);
    m_motion_menu.setVariable("frame_size"      ,c_cursor[m_y][m_x][2]);

    while (m_loop_exit == false) {
      ::util_update_button_motion( m_motion_menu );

      wait();
      if (m_count > 0) m_count--;

      if (m_count == 0 && ::g_input.keyPressed(KEY.UP)) {
        if (_chk_ud() && m_y > 0) {
          m_y--;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_x == 1 && m_y == 2) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.DOWN)) {
        if (_chk_ud() && m_y < c_height - 1) {
          m_y++;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_x == 1 && m_y == 2) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.LEFT)) {
        if (_chk_lr() && m_x > 0) {
          m_x--;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_x == 1 && m_y == 2) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.RIGHT)) {
        if (_chk_lr() && m_x < 1) {
          m_x++;
          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
          if (m_x == 1 && m_y == 2) ::g_emu_task.getStandaloneControl().playVoiceScene_titleCall();  // ボイス
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        m_motion_menu.visible = false;
        ::g_menu_sound.on_decide();
        local _ret = this[c_cursor[m_y][m_x][3]]();
        m_motion_menu.visible = true;
      } else if (_back_disable == false && ::g_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();
        m_loop_result = 0;
        m_loop_exit = true;
      }
    }

    return m_loop_result;
  }

  function _cursor_anime() {
    m_motion_menu.animateVariable("frame_position_x",c_cursor[m_y][m_x][0],c_move_anime_frame);
    m_motion_menu.animateVariable("frame_position_y",c_cursor[m_y][m_x][1],c_move_anime_frame);
    m_motion_menu.animateVariable("frame_size"      ,c_cursor[m_y][m_x][2],c_move_anime_frame);
    m_count = c_move_wait_count;
  }
}


class ModeTopMenu extends ModeTopMenuBase {
  c_width = 2;
  c_height = 2;
  c_cursor = [
    [[  0,  0,1.0,"_exec_AC"     ],[473,  0,1.0,"_exec_PSY"   ]],
    [[  0,422,0.0,"_exec_Gallery"],[473,422,0.0,"_exec_Manual"]],
  ];

  constructor(_layerBase) {
    ModeTopMenuBase.constructor(_layerBase);

    _make_motion( "top_menu_first" );
  }

  function _chk_ud() {
    return true;
  }
  function _chk_lr() {
    return true;
  }

  function _exec_AC() {
    local _ac = ModeTopMenuAC(m_layerBase);
    local _ret = _ac.exec();
    if (_ret) {
      m_loop_result = _ret;
      m_loop_exit = true;
    }
  }

  function _exec_PSY() {
    local _psy = ModeTopMenuPSY(m_layerBase);
    local _ret = _psy.exec();
    if (_ret) {
      m_loop_result = _ret;
      m_loop_exit = true;
    }
  }

  function _exec_Gallery() {
    ::util_load_script( conv_path(SCRIPT_MODE_VISUAL_GALLERY_PATH) );
    mode_visual_gallery();
  }

  function _exec_Manual() {
    printf("Manual\n");
    ::util_load_script( conv_path("script/title_mode_manual.nut") );
    mode_manual();
  }
}


class ModeTopMenuAC extends ModeTopMenuBase {
  m_control = null;

  c_width = 1;
  c_height = 3;
  c_cursor = [
    [[490,  0,0.0,"_exec_Arcade"]     ,[490,  0,0.0,"_exec_Arcade"]],
    [[490,216,0.0,"_exec_ACChallenge"],[490,216,0.0,"_exec_ACChallenge"]],
    [[490,432,0.0,"_exec_Osarai"     ],[490,432,0.0,"_exec_Osarai"     ]],
  ];

  constructor(_layerBase) {
    ModeTopMenuBase.constructor(_layerBase);

//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    _make_motion( "top_menu_second_ac" );
  }

  function _chk_ud() {
    return true;
  }
  function _chk_lr() {
    return false;
  }


  function _reset_to_style_normal() {
    ::g_emu_task.setAttribute("x-style", STYLE_0_NORMAL);//ノーマルモードへ戻します

    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
      if ( ::is_savedata_capture() ) { // 上位階層で既にキャプチャされていて設定変更があった場合、セーブデータicon用 emu画面キャプチャし直し
        ::release_savedata_capture();
        ::create_savedata_capture();
      }
    }

//セッティングのエミュ反映
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).update_system();
//リセット処理
    ::reset_emulator("hot_reset");
    if (null != m_control) m_control.sys_reset(false//リプレイ再生中ではない
, ::g_emu_task, ::g_systemdata);
    if (null != ::g_title_gadget) ::g_title_gadget.sys_reset(::g_emu_task);
    ::set_wallpaper();
  }

  function _exec_Arcade() {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.ARCADE);
    pause_main_gamemode_set_preset(GameMode.ARCADE);//bgmはここで設定されているので、次に上書き
    m_loop_result = 1;
    m_loop_exit = true;

    ::g_title_wipe.open();

    _reset_to_style_normal();
  }

  function _exec_ACChallenge() {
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
  function _exec_Osarai() {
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


class ModeTopMenuPSY extends ModeTopMenuBase {
  m_control = null;

  c_width = 1;
  c_height = 4;
  c_cursor = [
    [[  0,  0,0.0,"_exec_ArcadePlus"],[  0,  0,0.0,"_exec_ArcadePlus"]],
    [[  0,161,0.0,"_exec_Supereasy"] ,[  0,161,0.0,"_exec_Supereasy"]],
    [[  0,324,0.0,"_exec_Custom"]    ,[  0,324,0.0,"_exec_Custom"   ]],
    [[  0,486,0.0,"_exec_Room"]      ,[  0,486,0.0,"_exec_Room"     ]],
  ];

  constructor(_layerBase) {
    ModeTopMenuBase.constructor(_layerBase);
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    _make_motion( "top_menu_second_psy" );
  }

  function _chk_ud() {
    return true;
  }
  function _chk_lr() {
    return false;
  }

  function _reset_to_style_normal() {
    ::g_emu_task.setAttribute("x-style", STYLE_0_NORMAL);//ノーマルモードへ戻します

    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);//セーブ要求をつくるだけっぽい
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
      if ( ::is_savedata_capture() ) { // 上位階層で既にキャプチャされていて設定変更があった場合、セーブデータicon用 emu画面キャプチャし直し
        ::release_savedata_capture();
        ::create_savedata_capture();
      }
    }

//セッティングのエミュ反映
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).update_system();
//リセット処理
    ::reset_emulator("hot_reset");
    if (null != m_control) m_control.sys_reset(false//リプレイ再生中ではない
, ::g_emu_task, ::g_systemdata);
    if (null != ::g_title_gadget) ::g_title_gadget.sys_reset(::g_emu_task);
    ::set_wallpaper();
  }

  function _exec_ArcadePlus() {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.PREMIUM);
    pause_main_gamemode_set_preset(GameMode.PREMIUM);//bgmはここで設定されているので、次に上書き
    m_loop_result = 2;
    m_loop_exit = true;

    ::g_title_wipe.open();

    _reset_to_style_normal();
  }
  function _exec_Supereasy() {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.SUPER_EASY);
    pause_main_gamemode_set_preset(GameMode.SUPER_EASY);//bgmはここで設定されているので、次に上書き
    m_loop_result = 3;
    m_loop_exit = true;

    ::g_title_wipe.open();

    _reset_to_style_normal();
  }
  function _exec_Custom() {
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.CUSTOM);
    pause_main_gamemode_set_preset(GameMode.CUSTOM);//bgmはここで設定されているので、次に上書き
    m_loop_result = 4;
    m_loop_exit = true;

    ::g_title_wipe.open();

    _reset_to_style_normal();
  }
  function _exec_Room() {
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

