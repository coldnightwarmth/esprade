//----------------------------------------------------------------------
// サウンド設定
//----------------------------------------------------------------------

const EQ_NUM = 5;

function setting_sound(info_frame = null, _is_normal_mode = true)
{
  local menu = SettingSound(::g_CommonSession, info_frame, _is_normal_mode);
  return menu.exec();
}

// --

class SettingSound extends MenuSettingBase {
  m_bgmset_old = null;
  m_EQ_PRESET_CUSTOM = null;
  m_is_normal_mode = null;

  constructor(_session, _info_frame, _is_normal_mode = true) {
    MenuSettingBase.constructor(_session, _info_frame);

    m_EQ_PRESET_CUSTOM = util_get_kind_of_eq_preset();
    m_is_normal_mode = _is_normal_mode;
  }

  function init() {
//BGMSETを使わない対応
    local _title_prof = ::get_current_title_prof();
    if ("setting_sound_bgmmode_notuse" in _title_prof && _title_prof.setting_sound_bgmmode_notuse) {
      m_itemKey = ::getItemKey("setting_sound","Preset");
    } else {
      m_itemKey = ::getItemKey("setting_sound");
    }
    this.init_param(m_itemKey, "config/setting_sound.psb");

    if ("setting_sound_bgmmode_notuse" in _title_prof && _title_prof.setting_sound_bgmmode_notuse) {
      m_param.layout[0] = null;
    }


//arrangeがロンチに間に合わないので使いません
    if ("bgmmode_arrange_notuse" in _title_prof && _title_prof.bgmmode_arrange_notuse) {
      m_param["BGMSet"].subitem.form[0] = 1;
    }

//BGMの数設定
    if ("bgmmode_num" in _title_prof) {
      local _bgm_max = _title_prof.bgmmode_num - 1;
      if (0 <= _bgm_max) m_param["BGMSet"].subitem.form[1] = _bgm_max;
    }

    this._init_menu();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut

    m_menu_frame.m_cursor_offset = 1;
  }

  function _init_menu() {
    this._init_subitem_index();
  }

  function _init_subitem_index() {
    m_param["Preset"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_preset();

    local _title_prof = ::get_current_title_prof();
    if ("setting_sound_bgmmode_notuse" in _title_prof && _title_prof.setting_sound_bgmmode_notuse) {
      local _bgm_mode = ::g_emu_task.getStandaloneControl().getBgmMode();
      local _bgm_mode_table = [1,0,2,3,4,5];
      m_param["BGMSet"].subitem.index = _bgm_mode_table[_bgm_mode];
    } else {
      m_param["BGMSet"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("bgmMode");
    }

    m_bgmset_old = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("bgmMode");

    m_param["VolumeBGM"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM");
    m_param["VolumeSE"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE");

    m_param["EQ_0"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_0();
    m_param["EQ_1"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_1();
    m_param["EQ_2"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_2();
    m_param["EQ_3"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_3();
    m_param["EQ_4"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_4();

    ::g_systemdata.complete_all();
  }

  function mainloop_begin() {
    this.open();

//BGM SE だけUI操作音なし
    if (m_menu_frame.index == 2 || m_menu_frame.index == 3) {
      ::g_menu_sound.sound_ui_pause(true);
    } else {
      ::g_menu_sound.sound_ui_pause(false);
    }

    _motion_Preset(m_param["Preset"].subitem.index);
    _motion_BGMSet(m_param["BGMSet"].subitem.index);
    _motion_VolumeBGM(m_param["VolumeBGM"].subitem.index);
    _motion_VolumeSE(m_param["VolumeSE"].subitem.index);
    _motion_EQ(0,m_param["EQ_0"].subitem.index);
    _motion_EQ(1,m_param["EQ_1"].subitem.index);
    _motion_EQ(2,m_param["EQ_2"].subitem.index);
    _motion_EQ(3,m_param["EQ_3"].subitem.index);
    _motion_EQ(4,m_param["EQ_4"].subitem.index);

    on_move_cursor();
  }
  
  function mainloop_end() {
    ::g_menu_sound.stop_bgm_all();

//BGM SE だけUI操作音なくしているのでポーズ解除します
//    ::g_menu_sound.sound_ui_pause(false);

    this.close();

if (m_is_normal_mode) {

    local affect_change = false;
    local exec_reset = false;
    if ( m_bgmset_old != ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("bgmMode") ) {
      affect_change = true;
      exec_reset = true;

      if (!::motion_dialog_confirm(DIALOG_MESSAGE_BGM_RESET) ) {
//BGMMODEだけを巻き戻し
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("bgmMode",m_bgmset_old);

//モード毎のBGMSETも巻き戻します
        local _gamemode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
        if (_gamemode < GameMode.ARCADE || GameMode.CUSTOM < _gamemode) _gamemode = GameMode.CUSTOM;
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( _gamemode ,m_bgmset_old );

        ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);
        ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SOUND);
//強制セーブされていたっぽい
//        ::g_systemdata.RequestAutosave(0);
        affect_change = false;
      }
    } else {
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SOUND);
    }
    if (affect_change) {
      // 設定変更を完了する
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GAME);
      ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SOUND);
      if ( exec_reset ) {
        request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）
        m_loop_result = "reset"; // XXX
      }
    }

} else {
    local value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME);
    local res = value.is_change();
    if (res) ::g_systemdata.RequestAutosave(res); // AUTOセーブ要求
}

    ::g_emu_task.setAttribute("s-bgm_vol", m_param["VolumeBGM"].subitem.index);
    ::g_emu_task.setAttribute("s-se_vol" , m_param["VolumeSE"].subitem.index);

//高音から並んでる
    ::g_emu_task.setAttribute("s-sound_eq5", m_param["EQ_0"].subitem.index );
    ::g_emu_task.setAttribute("s-sound_eq4", m_param["EQ_1"].subitem.index );
    ::g_emu_task.setAttribute("s-sound_eq3", m_param["EQ_2"].subitem.index );
    ::g_emu_task.setAttribute("s-sound_eq2", m_param["EQ_3"].subitem.index );
    ::g_emu_task.setAttribute("s-sound_eq1", m_param["EQ_4"].subitem.index );

    setItemKey("setting_sound", m_itemKey);
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    return false;
  }

  function _exec_Preset() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index()
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_preset( index );
    _motion_Preset(index);

    this._init_by_preset(index);
  }
  function _motion_Preset(_value) {
    local _motion = m_menu_frame.m_motion.getLayerMotion("sound_preset_state");
    if (_motion) {
      _motion.setVariable("setting",m_param["Preset"]["motion_var"][_value]);
      _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == m_EQ_PRESET_CUSTOM) ? 3 : 2 ));
    }
  }

  function _test_playBGM() {
    local title_prof = get_current_title_prof();
    if ("setting_sound_play_bgm" in  title_prof) {
      ::g_menu_sound.setup_bgm(title_prof.setting_sound_play_bgm);
      if (!::g_menu_sound.is_bgm_setuped()) wait(0);

      ::g_menu_sound.play_bgm();

      _test_playBGM_setVol();
    }
  }
  function _test_playBGM_setVol() {
    local _vol = m_param["VolumeBGM"].subitem.index;
//printf("_vol = %d\n",_vol);
    local _dB  = (log10( (_vol ? _vol.tofloat() : 0.01) / 100.0) * 20.0 );

    local _DBvolume = _dB.tostring() + "DB";
//printf("_DBvolume = %s\n",_DBvolume);
    ::g_menu_sound.set_bgm_volume(_DBvolume);
  }

  function _test_playSE() {
    local title_prof = get_current_title_prof();
    if ("setting_sound_play_se" in  title_prof) {
      ::g_menu_sound.setup_bgm(title_prof.setting_sound_play_se);
      if (!::g_menu_sound.is_bgm_setuped()) wait(0);
      ::g_menu_sound.play_bgm();
      _test_playSE_setVol();
    }
  }

  function _test_playSE_setVol() {
    local _vol = m_param["VolumeSE"].subitem.index;
//printf("_vol = %d\n",_vol);

    local _dB  = (log10( (_vol ? _vol.tofloat() : 0.01) / 100.0) * 20.0 );

    local _DBvolume = _dB.tostring() + "DB";
//printf("_DBvolume = %s\n",_DBvolume);
    ::g_menu_sound.set_bgm_volume(_DBvolume);
  }


  function _exec_BGMSet() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index()

    local _gamemode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
    if (_gamemode < GameMode.ARCADE || GameMode.CUSTOM < _gamemode) _gamemode = GameMode.CUSTOM;
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_bgm_set_mode( _gamemode ,index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("bgmMode", index );

    _motion_BGMSet(index);
  }
  function _motion_BGMSet(index) {
    m_menu_frame.m_motion.setVariable("game_mode_preset",index);

    local _motion = m_menu_frame.m_motion.getLayerMotion("bgm_set_state");

    local _index_min = m_param["BGMSet"].subitem.form[0];
    local _index_max = m_param["BGMSet"].subitem.form[1];

//BGMSETを使わない対応
    local _title_prof = ::get_current_title_prof();
    if ("setting_sound_bgmmode_notuse" in _title_prof && _title_prof.setting_sound_bgmmode_notuse) {
      if (_motion) _motion.setVariable("sankaku", 0);
    } else {
      if (_motion) _motion.setVariable("sankaku", (index == _index_min) ? 1 : ((index == _index_max) ? 3 : 2 ));
    }
  }

  function _exec_VolumeBGM() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_volume_bgm( index );

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("VolumeBGM", index );

    _motion_VolumeBGM(index);

    _test_playBGM_setVol();
  }
  function _motion_VolumeBGM(index) {
    local _motion = m_menu_frame.m_motion.getLayerMotion("set01_state");
    _motion_setNUM(_motion,index,0);

    local _motion_def = m_menu_frame.m_motion.getLayerMotion("bgm_default_vol");
    if (_motion_def) {
      if (index == 70) {
        _motion_def.setVariable("default_vol",1);
      } else {
        _motion_def.setVariable("default_vol",0);
      }
    }
  }

  function _exec_VolumeSE() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_volume_se( index );

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("VolumeSE", index );

    _motion_VolumeSE(index);

    _test_playSE();
  }
  function _motion_VolumeSE(index) {
    local _motion = m_menu_frame.m_motion.getLayerMotion("set03_state");
    _motion_setNUM(_motion,index,0);//最低は0に戻りました

    local _motion_def = m_menu_frame.m_motion.getLayerMotion("se_default_vol");
    if (_motion_def) {
      if (index == 70) {
        _motion_def.setVariable("default_vol",1);
      } else {
        _motion_def.setVariable("default_vol",0);
      }
    }
  }

  function _motion_setNUM(_motion,_v,_min) {
    _motion.setVariable("setting",1);
    if (_motion) {
      local _value = _v;
      local _motion_xx0 = _motion.getLayerMotion("xx0");
      _motion_xx0.setVariable("num",_value % 10);
      _value /= 10;
      local _motion_x0x = _motion.getLayerMotion("x0x");
      _motion_x0x.setVariable("num",_value % 10);
      _value /= 10;
      local _motion_0xx = _motion.getLayerMotion("0xx");
      _motion_0xx.setVariable("num",_value % 10);

      _motion.setVariable("sankaku", (_v == _min) ? 1 : ((_v == 100) ? 3 : 2 ));
    }
  }

  function _motion_EQ(eq,index) {
    local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",eq+5));
    _motion.setVariable("state",index - 12);
  }

  function _set_preset_custom() {
    setting_subitem_set_value(m_param["Preset"]["subitem"], m_EQ_PRESET_CUSTOM);

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_preset( m_EQ_PRESET_CUSTOM );
    _motion_Preset(m_EQ_PRESET_CUSTOM);

//変更のメニューへの適用
    m_menu_frame._init_param(m_param);
    m_menu_frame.reset();
  }

  function _exec_EQ_0() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_0( index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("EQ_0", index );
    _motion_EQ(0,index);
    _set_preset_custom();
  }
  function _exec_EQ_1() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_1( index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("EQ_1", index );
    _motion_EQ(1,index);
    _set_preset_custom();
  }
  function _exec_EQ_2() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_2( index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("EQ_2", index );
    _motion_EQ(2,index);
    _set_preset_custom();
  }
  function _exec_EQ_3() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_3( index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("EQ_3", index );
    _motion_EQ(3,index);
    _set_preset_custom();
  }
  function _exec_EQ_4() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index(); 
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_4( index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index("EQ_4", index );
    _motion_EQ(4,index);
    _set_preset_custom();
  }


  function is_update_item(itemkey) {
    switch(itemkey) {
    case "EQ_0":
    case "EQ_1":
    case "EQ_2":
    case "EQ_3":
    case "EQ_4":
      return true;;
    }
    return false;
  }

  function _init_by_preset(_value) {
    this._set_preset(_value);

    m_menu_frame._init_param(m_param);
    m_menu_frame.reset();
  }

  function _set_preset(_value)
  {
    local _preset_data = [];
    if (_value < 0 || util_get_kind_of_eq_preset() <= _value) {
      for (local i = 0;i < EQ_NUM;i++) {
        _preset_data.append(0);
      }
    } else {
//プリセット内容はtitle_prof.jsonに記述
      _preset_data = util_get_eq_preset(_value);
    }

    for (local i = 0;i < EQ_NUM;i++) {
      local eq_id = format("EQ_%1d",i);
      setting_subitem_set_value(m_param[eq_id]["subitem"], 12 + _preset_data[i]);

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index(eq_id, m_param[eq_id].subitem.index );

      _motion_EQ(i,m_param[eq_id].subitem.index);
    }

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_0( m_param["EQ_0"].subitem.index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_1( m_param["EQ_1"].subitem.index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_2( m_param["EQ_2"].subitem.index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_3( m_param["EQ_3"].subitem.index );
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).set_eq_4( m_param["EQ_4"].subitem.index );
  }

  function on_move_cursor() {
    ::g_menu_sound.stop_bgm_all();

//BGM SE だけUI操作音なし
    if (m_menu_frame.index == 2 || m_menu_frame.index == 3) {
      ::g_menu_sound.sound_ui_pause(true);
    } else {
      ::g_menu_sound.sound_ui_pause(false);
    }

    if (m_menu_frame.index == 2) {
//printf("\n_test_playBGM\n\n");
      _test_playBGM();
    } else if (m_menu_frame.index == 3) {
//printf("\n_test_playSE\n\n");
      _test_playSE();
    }
  }

  function is_mainloop_canceled(_input) {
    local _press_check = _input.keyPressed(KEY.B);
//BGM SE だけUI操作音なくしているのでポーズ解除します
    if (_press_check) ::g_menu_sound.sound_ui_pause(false);
    return _press_check;
  }

  function is_mainloop_L_canceled(_input) {
    local _press_check = false;
    if (_input.keyPressed(KEY.L)) _press_check = true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.L3)) _press_check = true;
//BGM SE だけUI操作音なくしているのでポーズ解除します
    if (_press_check) ::g_menu_sound.sound_ui_pause(false);
    return _press_check;
  }
  function is_mainloop_R_canceled(_input) {
    local _press_check = false;
    if (_input.keyPressed(KEY.R)) _press_check = true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.R3)) _press_check = true;
//BGM SE だけUI操作音なくしているのでポーズ解除します
    if (_press_check) ::g_menu_sound.sound_ui_pause(false);
    return _press_check;
  }
};
