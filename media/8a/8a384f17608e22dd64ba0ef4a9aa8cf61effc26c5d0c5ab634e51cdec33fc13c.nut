//----------------------------------------------------------------------
// M2ガジェット ～ Achievement表示
//----------------------------------------------------------------------

class GadgetAchievement extends TitleGadget {
  m_parent   = null;
  m_layer    = null;
  m_emu_task = null;
  m_stg_num   = null;
  m_stg_old   = null;

  m_motion_result = null;
  m_motion_archive = null;
//  m_motion_clear_level = null;

  c_line_num = 4;
  c_archive_num = 5;
  c_line_num_challenge = 5;

  m_style = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
    m_layer    = _layer;
    m_emu_task = _emu_task;
    m_stg_old = 0;
    m_stg_num = 0;

    m_motion_result = [];
    m_motion_archive = [];
//    m_motion_clear_level = [];
  }

  function init(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.isAcChallengeStyle()) _gadget.motion.setVariable("ac_challenge",1);

    _gadget.motion.progress(1);

    m_motion_result = [];
    m_motion_archive = [];
//    m_motion_clear_level = [];

    for (local i=0;i < c_line_num_challenge;i++) {
//ノーマルとチャレンジ共用
      m_motion_result.append(_gadget.motion.getLayerMotion(format("result_line%1d",1 + i)));
//      m_motion_clear_level.append(_gadget.motion.getLayerMotion(format("clear_level_line%1d",1 + i)));
    }
    for (local i=0;i < c_line_num;i++) {
      local _array = [];
      for (local j=0;j < c_archive_num;j++) {
        _array.append(_gadget.motion.getLayerMotion(format("archive_line%1d-%1d",1 + i,1 + j)));
      }
      m_motion_archive.append(_array);
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();
    if (_control.isPlaying() == false) {// || _control.getSceneDetail() == SCENEDETAIL_PLAYER_SELECT) {
      _reset_motion();
      m_stg_old = -1;
      m_stg_num = 0;
      return;
    }

    if (_control.isAcChallengeStyle()) {
      _gadget.motion.setVariable("gadget_type",1);

      if ( m_style != 1) init(_gadget);
      m_style = 1;

      _exec_acchallenge(_gadget);
    } else if (_control.isOsaraiStyle()) {
      _gadget.motion.setVariable("gadget_type",2);
      m_style = 2;

//      _exec_osarai(_gadget);
    } else if (_control.isRoomMissionStyle()) {
      _gadget.motion.setVariable("gadget_type",3);
      m_style = 3;
    } else {
      _gadget.motion.setVariable("gadget_type",0);

      if ( m_style != 0) init(_gadget);
      m_style = 0;

      _exec_normal(_gadget);
    }
  }
  function _exec_common(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();
    local _stage_set = _control.getAreaFromSceneDetail() / 4;//一周分だけのステージセット

//ゲームオーバーとネームエントリーはそれ以前の表示を維持します
    local _detail = _control.getSceneDetail();
    if (_detail == SCENEDETAIL_GAME_OVER || _detail == SCENEDETAIL_NAME_ENTRY) {
      _stage_set = m_stg_num / 4;
    }

    local _stage_n = _control.getStage_n();
    _gadget.motion.setVariable("stage_set", _stage_n + ((_control.getPlusMode() == true && _stage_n == 5) ? 2 : 1));
    _gadget.motion.setVariable("stage_subtitle", _control.getAreaSetForGadget());

    _gadget.motion.setVariable("player_type", _control.getFighterTypeForRanking());

    m_stg_num = _stage_set * 4;
    if (m_stg_num != m_stg_old) {
      m_stg_old = m_stg_num;
    }

    return _stage_set;
  }

  function _exec_normal(_gadget) {
    local _stage_set = _exec_common(_gadget);
    local _control = ::g_emu_task.getStandaloneControl();
    local _gamemode = _control.getGameMode();
    local _type = _control.getFighterTypeForRanking();

    for (local i=0;i < c_line_num;i++) {
      local _grade = _control.getItemDropResultForGadget((_stage_set == 11) ? i + 4 : i)
      local _mot = m_motion_result[i];
      if(_mot) {
        _mot.setVariable("trophy_result", _grade);
//縦画面用
        _mot.setVariable("trophy_archive", _grade);
      }

      local _area = _stage_set * 4 + i;
      for (local j=0;j < c_archive_num;j++) {
        local _item = _control.battleHistory_readDroppedItem(_gamemode,_type, _area,j);
        local _mot = m_motion_archive[i][j];
        if(_mot) _mot.setVariable("trophy_archive", _item);
      }
    }
  }

//チャレンジに1-3面の区別はないが、ノーマルとの互換性のため、3面分のデータを加えてあります
  c_table_challenge = [
[
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],
//dummy
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],


//dummy
      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],

      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],
      [AC_CHALLENGE_08_RC_STAGE2_TOP,AC_CHALLENGE_09_RC_STAGE2_MIDBOSS,AC_CHALLENGE_10_RC_STAGE2_LASTHALF,
       AC_CHALLENGE_11_RC_STAGE2_BOSS,AC_CHALLENGE_37_RC_STAGE2_OVERALL],

//dummy
      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],

      [AC_CHALLENGE_16_RC_STAGE3_TOP,AC_CHALLENGE_17_RC_STAGE3_MIDBOSS,AC_CHALLENGE_18_RC_STAGE3_LASTHALF,
       AC_CHALLENGE_19_RC_STAGE3_BOSS,AC_CHALLENGE_39_RC_STAGE3_OVERALL],
      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],


      [AC_CHALLENGE_20_R1_STAGE4_TOP,AC_CHALLENGE_21_R1_STAGE4_MIDBOSS,AC_CHALLENGE_22_R1_STAGE4_LASTHALF,
       AC_CHALLENGE_23_R1_STAGE4_BOSS,AC_CHALLENGE_40_STAGE4_OVERALL],

      [AC_CHALLENGE_24_R1_STAGE5_TOP_1,AC_CHALLENGE_25_R1_STAGE5_TOP_2,AC_CHALLENGE_26_R1_STAGE5_TOP_3,
       AC_CHALLENGE_27_R1_STAGE5_MIDBOSS, AC_CHALLENGE_28_R1_STAGE5_LASTHALF],

      [AC_CHALLENGE_29_R1_STAGE5_BOSS,AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1,-1,-1, AC_CHALLENGE_41_STAGE5_OVERALL]
] , [
//dummy
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],

      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],
//dummy
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],


      [AC_CHALLENGE_08_RC_STAGE2_TOP,AC_CHALLENGE_09_RC_STAGE2_MIDBOSS,AC_CHALLENGE_10_RC_STAGE2_LASTHALF,
       AC_CHALLENGE_11_RC_STAGE2_BOSS,AC_CHALLENGE_37_RC_STAGE2_OVERALL],

      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],
      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],


      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],
      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],

      [AC_CHALLENGE_16_RC_STAGE3_TOP,AC_CHALLENGE_17_RC_STAGE3_MIDBOSS,AC_CHALLENGE_18_RC_STAGE3_LASTHALF,
       AC_CHALLENGE_19_RC_STAGE3_BOSS,AC_CHALLENGE_39_RC_STAGE3_OVERALL],


      [AC_CHALLENGE_20_R1_STAGE4_TOP,AC_CHALLENGE_21_R1_STAGE4_MIDBOSS,AC_CHALLENGE_22_R1_STAGE4_LASTHALF,
       AC_CHALLENGE_23_R1_STAGE4_BOSS,AC_CHALLENGE_40_STAGE4_OVERALL],

      [AC_CHALLENGE_24_R1_STAGE5_TOP_1,AC_CHALLENGE_25_R1_STAGE5_TOP_2,AC_CHALLENGE_26_R1_STAGE5_TOP_3,
       AC_CHALLENGE_27_R1_STAGE5_MIDBOSS, AC_CHALLENGE_28_R1_STAGE5_LASTHALF],

      [AC_CHALLENGE_29_R1_STAGE5_BOSS,AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1,-1,-1, AC_CHALLENGE_41_STAGE5_OVERALL]
] , [
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],
      [AC_CHALLENGE_00_STAGE1_TOP,AC_CHALLENGE_01_STAGE1_MIDBOSS,AC_CHALLENGE_02_STAGE1_LASTHALF,
       AC_CHALLENGE_03_STAGE1_BOSS,AC_CHALLENGE_35_STAGE1_OVERALL],


      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],

      [AC_CHALLENGE_08_RC_STAGE2_TOP,AC_CHALLENGE_09_RC_STAGE2_MIDBOSS,AC_CHALLENGE_10_RC_STAGE2_LASTHALF,
       AC_CHALLENGE_11_RC_STAGE2_BOSS,AC_CHALLENGE_37_RC_STAGE2_OVERALL],

      [AC_CHALLENGE_04_RB_STAGE2_TOP,AC_CHALLENGE_05_RB_STAGE2_MIDBOSS,AC_CHALLENGE_06_RB_STAGE2_LASTHALF,
       AC_CHALLENGE_07_RB_STAGE2_BOSS,AC_CHALLENGE_36_RB_STAGE2_OVERALL],


      [AC_CHALLENGE_16_RC_STAGE3_TOP,AC_CHALLENGE_17_RC_STAGE3_MIDBOSS,AC_CHALLENGE_18_RC_STAGE3_LASTHALF,
       AC_CHALLENGE_19_RC_STAGE3_BOSS,AC_CHALLENGE_39_RC_STAGE3_OVERALL],

      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],
      [AC_CHALLENGE_12_RB_STAGE3_TOP,AC_CHALLENGE_13_RB_STAGE3_MIDBOSS,AC_CHALLENGE_14_RB_STAGE3_LASTHALF,
       AC_CHALLENGE_15_RB_STAGE3_BOSS,AC_CHALLENGE_38_RB_STAGE3_OVERALL],


      [AC_CHALLENGE_20_R1_STAGE4_TOP,AC_CHALLENGE_21_R1_STAGE4_MIDBOSS,AC_CHALLENGE_22_R1_STAGE4_LASTHALF,
       AC_CHALLENGE_23_R1_STAGE4_BOSS,AC_CHALLENGE_40_STAGE4_OVERALL],

      [AC_CHALLENGE_24_R1_STAGE5_TOP_1,AC_CHALLENGE_25_R1_STAGE5_TOP_2,AC_CHALLENGE_26_R1_STAGE5_TOP_3,
       AC_CHALLENGE_27_R1_STAGE5_MIDBOSS, AC_CHALLENGE_28_R1_STAGE5_LASTHALF],

      [AC_CHALLENGE_29_R1_STAGE5_BOSS,AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1,-1,-1, AC_CHALLENGE_41_STAGE5_OVERALL]
]
  ];


  function _exec_acchallenge(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _stage_set = _exec_common(_gadget);

    local _gamemode = _control.getGameMode();
    local _type = _control.getFighterTypeForRanking();

//縦横切り替えで破壊されるらしい
//たんに_exec_commonないの変数セットでレイヤー構造が変化している可能性
    m_motion_result = [];
    for (local i=0;i < c_line_num_challenge;i++) {
      m_motion_result.append(_gadget.motion.getLayerMotion(format("result_line%1d",1 + i)));
    }

    for (local i=0;i < c_line_num_challenge;i++) {
      local _index = c_table_challenge[_type][_stage_set][i];

      local _grade = 0;
      local _level = 0;
      if (_index != -1) {
        _grade = _control.challengeGuiGetClearGrade(_index,_type);
        if (_grade == AC_CHALLENGE_CLEAR_GRADE_PLAYED) _grade = AC_CHALLENGE_CLEAR_GRADE_NO;
        _level = _control.challengeGuiGetMaxPerfectClearLevel(_index,_type) + 1;
        if (_grade == AC_CHALLENGE_CLEAR_GRADE_NO) _level = 0;
      }

      local _mot = m_motion_result[i];
      if (_mot) _mot.setVariable("trophy_result", _grade);
//      _mot = m_motion_clear_level[i];
//      if (_mot) _mot.setVariable("act_clear_lv", _level);
    }
  }

/*
//いらない
  // [呼び出しタイミング] title_standalone.nut から、アイテムドロップイベント発生時に呼ばれる
  function setDropItem(_area, _grade) {
    local _control = ::g_emu_task.getStandaloneControl();
//    if (_control.isOsaraiStyle()) return;

    local _mot = m_motion_result[_area % 4];
    if(_mot) {
      _mot.setVariable("trophy_result", _grade);
      _mot.setVariable("trophy_archive", _grade);
    }
  }
*/

  function _reset_motion() {
    for (local i=0;i < c_line_num;i++) {
      local _mot = m_motion_result[i];
      if(_mot) {
        _mot.setVariable("trophy_result", 0);
        _mot.setVariable("trophy_archive", 0);
      }
    }
  }

/*
  function _exec_osarai(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();
    if (!_control.isPlaying()) return;

    local _stateNum = _control.getNowOsaraiNumber();
    _gadget.motion.setVariable("kizuna_scene_no",_control.osaraiGuiGetAreaNum(_stateNum));
    _gadget.motion.setVariable("player_type",_control.osaraiGuiGetFighterTypeAndColor(_stateNum));
    _gadget.motion.setVariable("play_side",_control.osaraiGuiGetPlaySide(_stateNum));

    local _kakera_no = _control.osaraiGuiGetKizunaDispNum(_stateNum) + 1;
//printf("_kakera_no = %d\n",_kakera_no);
    local _motion = _gadget.motion.getLayerMotion("kakera_no_0");
    if (_motion) _motion.setVariable("kakera_no",_kakera_no % 10);
    _motion = _gadget.motion.getLayerMotion("kakera_no_1");
    if (_motion) _motion.setVariable("kakera_no",(_kakera_no / 10) % 10);

    local _time = _control.m_osaraiRemainTime;
    _gadget.motion.setVariable("kakera_time_graph",_time.tofloat() / 600.0);

    _gadget.motion.setVariable("digital_num_small_color",1);

    local _time_dec = (_time % 60) * 100 / 60;
    _motion = _gadget.motion.getLayerMotion("kakera_left_time_0");
    if (_motion) _motion.setVariable("digital_num",_time_dec % 10);
    _motion = _gadget.motion.getLayerMotion("kakera_left_time_1");
    if (_motion) _motion.setVariable("digital_num",(_time_dec / 10) % 10);

    local _time_sec = _time / 60;
    _motion = _gadget.motion.getLayerMotion("kakera_left_time_2");
    if (_motion) _motion.setVariable("digital_num",_time_sec % 10);
    _motion = _gadget.motion.getLayerMotion("kakera_left_time_3");
    if (_motion) _motion.setVariable("digital_num",(_time_sec / 10) % 10);
  }
*/
}

