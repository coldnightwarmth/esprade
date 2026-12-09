//----------------------------------------------------------------------
// M2ガジェット ～ ステージマップ表示
//----------------------------------------------------------------------

class GadgetStageMap extends TitleGadget {
  c_digit_num_life = 6;
  c_digit_num_time = 3;
  m_mot_now = null;
  m_mot_max = null;
  m_mot_time = null;

  m_scene = null;
  m_boss_info_disp_type = null;

  c_digit_num_boss_time = 6;

  c_digit_num_score = 8;
  c_digit_num_score_all = 9;
  c_digit_num_rate = 3;
  m_mot_score_s  = null;
  m_mot_score_d  = null;
  m_mot_score_i  = null;
  m_mot_score_h  = null;
  m_mot_rate_s  = null;
  m_mot_rate_d  = null;
  m_mot_rate_i  = null;

  m_mot_score_a  = null;
  c_digit_num_frame = 2;
  m_mot_frame  = null;
  c_digit_num_heart = 2;
  m_mot_heart  = null;
  c_digit_num_yen = 4;
  m_mot_yen  = null;
  c_digit_num_energy = 3;
  m_mot_energy  = null;

  m_mot_base = null;
  c_digit_base = 3;
  m_mot_rank = null;
  c_digit_rank = 3;
  c_rank_max = 100.0;

  m_clock_motion = null;

  c_clock_table_day = [
 [4,4,5,5,5,5,5],
 [4,4,5,5,5,5,5],[4,4,4,5,5,5,5], [4,5,5,5,5,5,5],[4,5,5,5,5,5,5], [4,4,4,5,5,5,5],[4,4,5,5,5,5,5] ];
  c_clock_table = [
[8 * 60 +  0, 18 * 60 +  5, 12 * 60 + 40, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],

[11 * 60 + 50, 18 * 60 +  5, 12 * 60 + 40, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
[11 * 60 +  0, 13 * 60 + 10, 18 * 60 +  5, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
[18 * 60 +  5,  8 * 60 + 40, 11 * 60 + 30, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
[18 * 60 +  5, 11 * 60 +  0, 13 * 60 + 20, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
[ 8 * 60 + 40, 11 * 60 + 50, 18 * 60 +  5, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
[12 * 60 + 20, 18 * 60 +  5, 11 * 60 + 30, 14 * 60 + 10, 16 * 60, 16 * 60, 16 * 60 ],
    ];

  m_init_boss_need = null;
  m_init_boss_ok = null;

  function constructor(_parent, _layer, _emu_task) {
  }

  function init(_gadget) {
    m_scene = 0;
//画面回転によるbuildGadget時正しくクリアできる
    m_boss_info_disp_type = 0;

    m_mot_base = [];
    for (local i=0;i<c_digit_base;i++)
      m_mot_base.append(_gadget.motion.getLayerMotion(format("base_rank_num_%1d",i)));
    m_mot_rank = [];
    for (local i=0;i<c_digit_rank;i++)
      m_mot_rank.append(_gadget.motion.getLayerMotion(format("rank_num_%1d",i)));

    init_clock(_gadget);

    m_init_boss_need = false;
    m_init_boss_ok = false;
  }

  function init_clock(_gadget) {
    local _layer_name = ["esp_time_min_*0","esp_time_min_0*","esp_time_hour_*0","esp_time_hour_0*","esp_time_day"];
    m_clock_motion = [];
    for(local i=0;i<5;i++)
      m_clock_motion.append(_gadget.motion.getLayerMotion(_layer_name[i]));
  }

  function init_boss(_gadget) {
//printf("  stage_map init_boss\n");

//必要 だが、initを1フレーム後にして不要となった
//    _gadget.motion.progress(1);

    m_mot_now = [];
    m_mot_max = [];
    for (local _i = 0; _i < c_digit_num_life; _i++) {
      m_mot_now.append(_gadget.motion.getLayerMotion(format("boss_hp_now_%1d",_i)));
      m_mot_max.append(_gadget.motion.getLayerMotion(format("boss_hp_max_%1d",_i)));
    }

    local _table = ["time_msec_0","time_msec_1","time_sec_0","time_sec_1","time_min_0","time_min_1"];
    m_mot_time = [];
    for (local _i = 0; _i < c_digit_num_boss_time; _i++)
      m_mot_time.append(_gadget.motion.getLayerMotion(_table[_i]));
  }

  function init_clear(_gadget, _scene) {
    m_mot_score_s  = [];
    m_mot_score_d  = [];
    m_mot_score_i  = [];
    m_mot_score_h  = [];
    m_mot_rate_s  = [];
    m_mot_rate_d  = [];
    m_mot_rate_i  = [];

    local _motion = null;
    if (_scene == 24) {
      _motion = _gadget.motion.getLayerMotion("all_stage_clear");
    } else {
      _motion = _gadget.motion.getLayerMotion("stage_clear");
    }
    if (!_motion) return;

    local _motion_s = _motion.getLayerMotion("stage_total_score");
    local _motion_d = _motion.getLayerMotion("stage_defeat_score");
    local _motion_i = _motion.getLayerMotion("stage_yen_score");
    local _motion_h = _motion.getLayerMotion("stage_hit_score");
    for (local _i = 0; _i < c_digit_num_score; _i++) {
      if (_motion_s) m_mot_score_s.append(_motion_s.getLayerMotion(format("score_num%1d",_i)));
      if (_motion_d) m_mot_score_d.append(_motion_d.getLayerMotion(format("score_num%1d",_i)));
      if (_motion_i) m_mot_score_i.append(_motion_i.getLayerMotion(format("score_num%1d",_i)));
      if (_motion_h) m_mot_score_h.append(_motion_h.getLayerMotion(format("score_num%1d",_i)));
    }

    _motion_s = _motion.getLayerMotion("total_avg_rate");
    _motion_d = _motion.getLayerMotion("stage_defeat_avg_rate");
    _motion_i = _motion.getLayerMotion("stage_avg_rate");
    for (local _i = 0; _i < c_digit_num_rate; _i++) {
      if (_motion_s) m_mot_rate_s.append(_motion_s.getLayerMotion(format("avg_rate_%1d",_i)));
      if (_motion_d) m_mot_rate_d.append(_motion_d.getLayerMotion(format("avg_rate_%1d",_i)));
      if (_motion_i) m_mot_rate_i.append(_motion_i.getLayerMotion(format("avg_rate_%1d",_i)));
    }
  }

  function init_all_clear(_gadget) {
    m_mot_score_a  = [];
    local _motion = _gadget.motion.getLayerMotion("all_clear_bonus");
    if (_motion) {
      local _motion_a = _gadget.motion.getLayerMotion("all_clear_bonus");
      for (local _i = 0; _i < c_digit_num_score_all; _i++) {
        if (_motion_a) m_mot_score_a.append(_motion_a.getLayerMotion(format("score_num%1d",_i)));
      }
    }
    m_mot_frame  = [];
    for (local _i = 0; _i < c_digit_num_frame; _i++) {
      m_mot_frame.append(_gadget.motion.getLayerMotion(format("frame_num_%1d",_i)));
    }
    m_mot_heart  = [];
    for (local _i = 0; _i < c_digit_num_heart; _i++) {
      m_mot_heart.append(_gadget.motion.getLayerMotion(format("heart_num_%1d",_i)));
    }
    m_mot_yen  = [];
    for (local _i = 0; _i < c_digit_num_yen; _i++) {
      m_mot_yen.append(_gadget.motion.getLayerMotion(format("yen_num_%1d",_i)));
    }
    m_mot_energy  = [];
    for (local _i = 0; _i < c_digit_num_energy; _i++) {
      m_mot_energy.append(_gadget.motion.getLayerMotion(format("energy_num_%1d",_i)));
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.isPlaying() == false) {
      return;
    }

    local _scene  = _control.getSceneDetail();
    if (_control.isPlaying() == true && (_scene == SCENEDETAIL_GAME_OVER || _scene == SCENEDETAIL_NAME_ENTRY)) {
//ゲームオーバーとネームエントリーでは更新しません（ロードで直接来ることはない想定）
      return;
    }

    _scene = _control.getGadgetStageMapSceneMotionId();
//オールクリアによるシーンの強制変更
    if ( ( (_control.getPlusMode() == false && _scene == 21) || (_control.getPlusMode() == false && _scene == 22)) &&
      _control.getGadgetStageScoreDispStatus() == STAGE_SCORE_DISP_STATUS_ALL_CLEAR ) {
//モーションシーンを変更
      _scene = 24;
    }

    if (m_scene != _scene) {
//printf("_scene = %d\n",_scene);
      _gadget.motion.setVariable("scene_motion", _scene);

      m_init_boss_need = false;
      m_init_boss_ok = false;
      m_boss_info_disp_type = -1;
    }

    _gadget.motion.setVariable("stage_number", _control.getStage_n() + 1);

    _exec_route(_gadget.motion);
    _exec_rank(_gadget.motion)

    if (_scene == 23) {
      _gadget.motion.setVariable("stage_clear_illust", 1 + _control.getStage_n());

      init_clear(_gadget, _scene);
      printStageClear(_gadget, _control);
    } else if (_scene == 24) {
      init_clear(_gadget, _scene);
      printStageClear(_gadget, _control);
      init_all_clear(_gadget);
      printAllClear(_gadget, _control);
    } else {
      local _stage_part = ((_scene + 3) % 4 > 1) ? 1 : 0;
      if (_scene == 21 || _scene == 22) _stage_part = 1;

      _gadget.motion.setVariable("stage_part", _stage_part);
      local _stage_subtitle = (_scene + 3) / 4;
      _gadget.motion.setVariable("stage_subtitle", _stage_subtitle);

      if (_control.getSceneBossId() == 0) {
        printStageTrip(_gadget,_control,_scene);
        m_boss_info_disp_type = 0;
      } else {
//ボス戦のシーン
        local _boss_info_disp_type = _control.getGadgetBossInfoDispType();
        _gadget.motion.setVariable("boss_info_disp_type", _boss_info_disp_type);

        if (m_init_boss_need == true) {
          init_boss(_gadget);
          m_init_boss_ok = true;
        }

        m_init_boss_need = false;

        if ((m_boss_info_disp_type != 1) && _boss_info_disp_type == 1) {
          m_init_boss_need = true;
          m_init_boss_ok = false;
        }

        m_boss_info_disp_type = _boss_info_disp_type;
        _gadget.motion.setVariable("waku_pos", 0.0);
        _gadget.motion.setVariable("waku_size", 0.0);

        if (_boss_info_disp_type == 1 && m_init_boss_ok == true)
          esprade_gadget_exec_boss( _gadget, m_mot_now, m_mot_max, m_mot_time);
      }

      _exec_death_point(_gadget.motion,_scene,_control.getSceneBossId());

      _exec_clock(_gadget.motion)
    }

    m_scene = _scene;
  }

  function _get_scroll_pos(_scene,_scroll) {
    local _scroll_table = [
//A
      [ -25 , 218 , 0.14 , 0.04 , 1.0 ],
      [ 193 , 492 , 0.12 , 0.09 , 1.0 ], 
//B
      [ -45 , 234 , 0.13 , 0.03 , 1.0 ],
      [ 195 , 450 , 0.13 , 0.04 , 1.0 ],
//C
      [ -28 , 309 , 0.11 , 0.05 , 0.95],
      [ 298 , 469 , 0.21 , 0.13 , 1.0 ],
//4
//      [ 220 , 333 , 0.06 , 0.06 , 1.0 ],//サイズ適当
      [ 40 , 333+37 , 0.06 , 0.06 , 1.0 ],//サイズ適当

      [ 450 , 900 , 0.06 , 0.01 , 0.99],//サイズ適当
//5
      [ -30 , 471 , 0.05 , 0.05 , 1.0 ],
      [ -27 , 372 , 0.09 , 0.01 , 1.0 ]
    ];

    local _index = _scene / 2;
    if (_index > 9) _index = 9;
    local _stage_scroll = _scroll - _scroll_table[_index][0];
    if (_stage_scroll < 0) _stage_scroll = 0;

    local _stage_scroll_size = _scroll_table[_index][1] - _scroll_table[_index][0];
    local _waku_pos = _stage_scroll.tofloat() / _stage_scroll_size.tofloat();
    if (_waku_pos < _scroll_table[_index][3]) _waku_pos = _scroll_table[_index][3];
    if (_waku_pos > _scroll_table[_index][4]) _waku_pos = _scroll_table[_index][4];

    local _data = {};
    _data["pos_y"] <- _waku_pos;
    _data["size_y"] <- _scroll_table[_index][2];
    return _data;
  }

  function printStageTrip(_gadget,_control,_scene) {
    local _scroll = _control.getScrollY();
    local _data = _get_scroll_pos(_scene,_scroll);

    _gadget.motion.setVariable("waku_pos" , _data["pos_y"] );
    _gadget.motion.setVariable("waku_size", _data["size_y"]);
  }

  function printStageClear(_gadget, _control) {
    local _score  = _control.getGadgetStageScore();
    local _defeat = _control.getGadgetScoreDetailDefeatStage();
    local  _item   = _control.getGadgetScoreDetailItemStage();
    local  _hit    = _control.getGadgetScoreDetailHitStage();
    local  _rate_s  = _control.getGadgetAverageRateTotalStage();
    local  _rate_d  = _control.getGadgetAverageRatePerDestroyStage();
    local  _rate_i  = _control.getGadgetAverageRatePerItemStage();
//::g_emu_task.getStandaloneControl().winPrintf("printStageClear %d %d %d %d %d %d\n", _score, _defeat, _item, _hit, _rate_s, _rate_d, _rate_i);

    if (m_mot_score_s.len()) gadget_motion_num_set_color2( m_mot_score_s, "score_num", _score , c_digit_num_score, "score_color", 0);
    if (m_mot_score_d.len()) gadget_motion_num_set_color2( m_mot_score_d, "score_num", _defeat, c_digit_num_score, "score_color", 0);
    if (m_mot_score_i.len()) gadget_motion_num_set_color2( m_mot_score_i, "score_num", _item  , c_digit_num_score, "score_color", 0);
    if (m_mot_score_h.len()) gadget_motion_num_set_color2( m_mot_score_h, "score_num", _hit   , c_digit_num_score, "score_color", 0);
    if (m_mot_rate_s.len())  gadget_motion_num_set_color3( m_mot_rate_s , "gsp_num"  , _rate_s, c_digit_num_rate , "gsp_color"  , 0);
    if (m_mot_rate_d.len())  gadget_motion_num_set_color3( m_mot_rate_d , "gsp_num"  , _rate_d, c_digit_num_rate , "gsp_color"  , 0);
    if (m_mot_rate_i.len())  gadget_motion_num_set_color3( m_mot_rate_i , "gsp_num"  , _rate_i, c_digit_num_rate , "gsp_color"  , 0);
  }

  function printAllClear(_gadget, _control) {
    local _score  = _control.getGadgetAllClearBonus();
    local _frame = _control.getGadgetPlayerLifeFrameForRanking();
    local _heart = _control.getGadgetPlayerLifeForRanking();
    local _yen = _control.getGadgetYenCounter();
    local _energy = _control.getGadgetPlayerBarrierForRanking() * 100 / 4000;
//現在値と一致している
//printf("_energy = %d %d\n",_control.getGadgetPlayerBarrierForRanking(),_energy);

    if (m_mot_score_a.len()) gadget_motion_num_set_color2( m_mot_score_a, "score_num", _score , c_digit_num_score_all , "score_color", 0);
    if (m_mot_frame.len())   gadget_motion_num_set_color2( m_mot_frame  , "gsp_num"  , _frame , c_digit_num_frame , "gsp_color"  , 0);
    if (m_mot_heart.len())   gadget_motion_num_set_color2( m_mot_heart  , "gsp_num"  , _heart , c_digit_num_heart , "gsp_color"  , 0);
    if (m_mot_yen.len())     gadget_motion_num_set_color4( m_mot_yen    , "gsp_num"  , _yen   , c_digit_num_yen   , "gsp_color"  , 0);
    if (m_mot_energy.len())  gadget_motion_num_set_color2( m_mot_energy , "gsp_num"  , _energy, c_digit_num_energy, "gsp_color"  , 0);
  }

  function _exec_death_point(_motion,_scene,_boss)
  {
    local _control = ::g_emu_task.getStandaloneControl();
    if (_boss == 0) {
      for(local i=0;i<3;i++) {
        local _miss = _control.hs_readMapMiss(_scene, i);

        if (_miss[1] == 0) {
          _motion.setVariable(format("player_miss_pos_%1d",i+1)       , 0);
          _motion.setVariable(format("player_miss_pos_disp_%1d",i+1)  , 0);
        } else {
          local _data = _get_scroll_pos( _scene, _miss[1]);
          local _waku_pos      = _data["pos_y"];
          local _waku_size     = _data["size_y"];

          _motion.setVariable(format("player_miss_pos_%1d",i+1),_waku_pos);
          _motion.setVariable(format("player_miss_pos_disp_%1d",i+1), _waku_size != 0.0 ? 1 : 0);
        }
      }
    } else {
      for(local i=0;i<3;i++) {
        _motion.setVariable(format("player_miss_pos_disp_%1d",i+1)  , 0);
        _motion.setVariable(format("player_miss_pos_disp_v_%1d",i+1), 0);
      }
    }
  }

  function _exec_route(_motion)
  {
    local _control = ::g_emu_task.getStandaloneControl();

    local _stage = _control.getStage_n();
    if (_stage > 6) _stage = 6;
    _motion.setVariable("now_stage", _stage * 10);

    local _route = _control.getGadgetRouteType();
    if (_route < 0 || 6 < _route) _route = 0;
    if (_route > 0) _route--;
    _motion.setVariable("map_gadget_route", _route);
  }

  function getSceneWeather(_scene) {
    switch (_scene) {
    case SCENEDETAIL_WARNING:
    case SCENEDETAIL_DEMO:
    case SCENEDETAIL_PLAYER_SELECT:
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_A_C_TRIP:
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return 0;break;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_C_TRIP:
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return 1;break;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_C_TRIP:              
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return 0;break;
    case SCENEDETAIL_STAGE4A_TRIP:
      return 0; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:
    case SCENEDETAIL_STAGE4C_TRIP:
    case SCENEDETAIL_STAGE4BOSS:
    case SCENEDETAIL_STAGE4CLEAR:
      return 2; break;
    case SCENEDETAIL_STAGE5A1_TRIP:
    case SCENEDETAIL_STAGE5A2_TRIP:
    case SCENEDETAIL_STAGE5A3_TRIP:
    case SCENEDETAIL_STAGE5B_MID_BOSS:
    case SCENEDETAIL_STAGE5C_TRIP:
      return 2; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:
    case SCENEDETAIL_STAGE5BOSS:
    case SCENEDETAIL_STAGE5SECRET_BOSS:
    case SCENEDETAIL_ENDING:
      return 3; break;
    case SCENEDETAIL_GAME_OVER:
    case SCENEDETAIL_NAME_ENTRY:
      return -1; break;//変化しない
    }
    return  0;
  }


  function _exec_clock(_motion)
  {
    local _control = ::g_emu_task.getStandaloneControl();
    local _weather = getSceneWeather(_control.getSceneDetail());
    if (_weather != -1) _motion.setVariable("weather", _weather);

    local _clock_frame = _control.getGadgetClock();
    local _clock = _clock_frame / 234;

    local _route = _control.getGadgetRouteType();
    local _stage = _control.getStage_n();
    if (_stage > 6) _stage = 6;

    _clock += c_clock_table[_route][_stage];
    local _min = _clock % 60;
    local _hour = _clock / 60;
    if (m_clock_motion[0]) m_clock_motion[0].setVariable("esp_time_num",_min % 10);
    if (m_clock_motion[1]) m_clock_motion[1].setVariable("esp_time_num",(_min / 10) % 10);
    if (m_clock_motion[2]) m_clock_motion[2].setVariable("esp_time_num",_hour % 10);
    if (m_clock_motion[3]) m_clock_motion[3].setVariable("esp_time_num",(_hour / 10) % 10);
    if (m_clock_motion[4]) m_clock_motion[4].setVariable("esp_time_num",c_clock_table_day[_route][_stage]);
  }


  function _exec_rank(_motion)
  {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.get1pMissCountForMedal() + _control.get2pMissCountForMedal() == 0)
      _motion.setVariable("no_miss_ramp", 1);
    else
      _motion.setVariable("no_miss_ramp", 0);

// ランク パーセント単位
    local _base = _control.getGadgetBaseRankPercent();
    local _rank = _control.getGadgetRankPercent();

    gadget_motion_num_set_color2( m_mot_base, "gsp_num", _base, c_digit_base, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_rank, "gsp_num", _rank, c_digit_rank, "gsp_color", 0);
  }
}

