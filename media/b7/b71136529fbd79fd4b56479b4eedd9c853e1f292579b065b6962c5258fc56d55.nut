//ガジェット各種

//汎用関数

// 0埋めしない
function gadget_motion_num_set_hide(_motion , _var , _num , _digit , _var_color = "" , _color = 0)
{
  local _numbers = null;
  _numbers = ::g_emu_task.splitNumArrayHide(_num, _digit);
  if (!_numbers) return;

  for (local i=0;i<_digit;i++) {
    if (_motion[i]) {
      if (_color != 0) _motion[i].setVariable(_var_color , _color);
      _motion[i].setVariable(_var , _numbers[i] == 11 ? ( i == 0 ? 0 : 10 ) : _numbers[i]);
    }
  }
}

// 0埋めして一桁まで灰色
function gadget_motion_num_set_color2(_motion , _var  , _num , _digit , _var_color , _color = 0)
{
  local _numbers = null;
  _numbers = ::g_emu_task.splitNumArrayColor2(_num, _digit);
  if (!_numbers) return;

  for (local i=0;i<_digit;i++) {
    if (_motion[i]) {
      _motion[i].setVariable(_var_color , _numbers[i] == 10 ? 5 : _color);
      _motion[i].setVariable(_var       , _numbers[i] == 10 ? 0 : _numbers[i]);
    }
  }
}
//固定少数点用
function gadget_motion_num_set_color3(_motion , _var  , _num , _digit , _var_color , _color = 0)
{
  local _numbers = null;
  _numbers = ::g_emu_task.splitNumArrayColor2(_num, _digit);
  if (!_numbers) return;

  for (local i=0;i<_digit;i++) {
    if (_motion[i]) {
      _motion[i].setVariable(_var_color , _numbers[i] == 10 ? (i <= 1 ? _color : 5) : _color);
      _motion[i].setVariable(_var       , _numbers[i] == 10 ? 0 : _numbers[i]);
    }
  }
}

// 0埋めして３桁、ただし1000以上は4桁
function gadget_motion_num_set_color4(_motion , _var  , _num , _digit , _var_color , _color = 0)
{
  local _numbers = null;
  _numbers = ::g_emu_task.splitNumArrayColor2(_num, _digit);
  if (!_numbers) return;

  for (local i=0;i<_digit;i++) {
    if (_motion[i]) {
      _motion[i].setVariable(_var_color , _numbers[i] == 10 ? 5 : _color);
      _motion[i].setVariable(_var       , (i == _digit - 1) ? _numbers[i] : _numbers[i] == 10 ? 0 : _numbers[i]);
    }
  }
}

function gadget_adjust_range( _num , _min , _max )
{
  local _ret = _num;
  if (_ret < _min) _ret = _min;
  if (_ret > _max) _ret = _max;
  return _ret;
}


//----------------------------------------------------------------------
// M2ガジェット ～ スコア表示
//----------------------------------------------------------------------

class GadgetScore extends TitleGadget {
  m_score_type = null;

  m_mot_score_s = null;
  m_mot_score_d = null;
  m_mot_score_i = null;
  m_mot_score_h = null;
  c_digit_num   = 9;

  m_mot_ave_d = null;
  m_mot_ave_i = null;
  c_digit_num_ave = 3;

  m_mot_retry   = null;
  c_retry_digit_num   = 2;

  function constructor(_parent, _layer, _emu_task) {
    m_score_type = -1;
  }

  function init(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();
//    local _game_mode = _control.getGameMode();

    if (_control.isNormalStyle() || _control.isRoomMissionStyle())
      m_score_type = 0;
    else
      m_score_type = 1;

//リトライ表示あり : 1
    _gadget.motion.setVariable("score_type", m_score_type);
    _gadget.motion.progress(1);

    m_mot_score_s = [];
    m_mot_score_d = [];
    m_mot_score_i = [];
    m_mot_score_h = [];
    local _motion_s = _gadget.motion.getLayerMotion("score_num");
    local _motion_d = _gadget.motion.getLayerMotion("defeat_score");
    local _motion_i = _gadget.motion.getLayerMotion("yen_score");
    local _motion_h = _gadget.motion.getLayerMotion("hit_score");
    for (local _i = 0; _i < c_digit_num; _i++) {
      m_mot_score_s.append(_motion_s.getLayerMotion(format("score_num%1d",_i)));
      m_mot_score_d.append(_motion_d.getLayerMotion(format("score_num%1d",_i)));
      m_mot_score_i.append(_motion_i.getLayerMotion(format("score_num%1d",_i)));
      m_mot_score_h.append(_motion_h.getLayerMotion(format("score_num%1d",_i)));
    }

    m_mot_ave_d = [];
    m_mot_ave_i = [];
    _motion_s = _gadget.motion.getLayerMotion("defeat_avg_rate");
    _motion_i = _gadget.motion.getLayerMotion("yen_avg_rate");
    for (local _i = 0; _i < c_digit_num_ave; _i++) {
      m_mot_ave_d.append(_motion_s.getLayerMotion(format("avg_rate_%1d",_i)));
      m_mot_ave_i.append(_motion_i.getLayerMotion(format("avg_rate_%1d",_i)));
    }

    m_mot_retry = [];
    for (local i = 0; i < c_retry_digit_num;i++) {
      m_mot_retry.append(_gadget.motion.getLayerMotion(format("retry_%1d",1 - i)));
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.isNormalStyle() || _control.isRoomMissionStyle()) {
      if (m_score_type == 1) init(_gadget);
    } else {
      if (m_score_type == 0) init(_gadget);
    }

    if (_control.isNormalStyle()) {
      local _game_mode = _control.getGameMode();
      local _mode = [ 0, 2, 1, 3 ];
      _gadget.motion.setVariable("gamemode", _mode[_game_mode]);
    } else if (_control.isAcChallengeStyle()) {
      _gadget.motion.setVariable("gamemode",4);
    } else if (_control.isOsaraiStyle()) {
      _gadget.motion.setVariable("gamemode",6);
    } else if (_control.isRoomMissionStyle()) {
      _gadget.motion.setVariable("gamemode",5);
    }

    local _score = 0;
    local _defeat = 0;
    local _item = 0;
    local _hit = 0;
    local _ave_d = 0;
    local _ave_i = 0;
    if (_control.isPlaying()) {
      _score  = _control.getScoreForRanking();
      _defeat = _control.getGadgetScoreDetailDefeatAll();
      _item   = _control.getGadgetScoreDetailItemAll();
      _hit    = _control.getGadgetScoreDetailHitAll();
      _ave_d  = _control.getGadgetAverageRatePerDestroyAll();
      _ave_i  = _control.getGadgetAverageRatePerItemAll();
    }
    gadget_motion_num_set_color2( m_mot_score_s, "score_num", _score , c_digit_num, "score_color", 0);
    gadget_motion_num_set_color2( m_mot_score_d, "score_num", _defeat, c_digit_num, "score_color", 0);
    gadget_motion_num_set_color2( m_mot_score_i, "score_num", _item  , c_digit_num, "score_color", 0);
    gadget_motion_num_set_color2( m_mot_score_h, "score_num", _hit   , c_digit_num, "score_color", 0);
    gadget_motion_num_set_color3( m_mot_ave_d, "gsp_num", _ave_d, c_digit_num_ave, "gsp_color", 0);
    gadget_motion_num_set_color3( m_mot_ave_i, "gsp_num", _ave_i, c_digit_num_ave, "gsp_color", 0);

//リトライ表示
    if (_control.isAcChallengeStyle() || _control.isOsaraiStyle()) {
      local _retry = _control.m_acChallengeOsaraiRemainNumber;
      gadget_motion_num_set_color2( m_mot_retry, "score_num", _retry, c_retry_digit_num, "score_color", 0)
    }
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ スコア表示 縦
//----------------------------------------------------------------------

class GadgetScoreSmall extends TitleGadget {
  m_score_type = null;

  m_mot_score_s = null;
  c_digit_num   = 9;

  m_mot_retry   = null;
  c_retry_digit_num   = 2;

  function constructor(_parent, _layer, _emu_task) {
    m_score_type = -1;
  }

  function init(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.isNormalStyle() || _control.isRoomMissionStyle())
      m_score_type = 0;
    else
      m_score_type = 1;

//リトライ表示あり : 1
    _gadget.motion.setVariable("score_type", m_score_type);
    _gadget.motion.progress(1);

    m_mot_score_s = [];
    for (local _i = 0; _i < c_digit_num; _i++) {
      m_mot_score_s.append(_gadget.motion.getLayerMotion(format("score_num%1d",_i)));
    }

    m_mot_retry = [];
    for (local i = 0; i < c_retry_digit_num;i++) {
      m_mot_retry.append(_gadget.motion.getLayerMotion(format("retry_%1d",1 - i)));
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.isNormalStyle() || _control.isRoomMissionStyle()) {
      if (m_score_type == 1) init(_gadget);
    } else {
      if (m_score_type == 0) init(_gadget);
    }

    if (_control.isNormalStyle()) {
      local _game_mode = _control.getGameMode();
      local _mode = [ 0, 2, 1, 3 ];
      _gadget.motion.setVariable("gamemode", _mode[_game_mode]);
    } else if (_control.isAcChallengeStyle()) {
      _gadget.motion.setVariable("gamemode",4);
    } else if (_control.isOsaraiStyle()) {
      _gadget.motion.setVariable("gamemode",6);
    } else if (_control.isRoomMissionStyle()) {
      _gadget.motion.setVariable("gamemode",5);
    }

    local _score = 0;
    if (_control.isPlaying()) _score = _control.getScoreForRanking();
    gadget_motion_num_set_color2( m_mot_score_s, "score_num", _score, c_digit_num, "score_color", 0)

//リトライ表示
    if (_control.isAcChallengeStyle() || _control.isOsaraiStyle()) {
      local _retry = _control.m_acChallengeOsaraiRemainNumber;
      gadget_motion_num_set_color2( m_mot_retry, "score_num", _retry, c_retry_digit_num, "score_color", 0)
    }
  }
}


//----------------------------------------------------------------------
// M2ガジェット ～ プレイヤーインフォ表示
//----------------------------------------------------------------------

class GadgetPlayerInfo extends TitleGadget {
  m_mot_life = null;
  m_mot_barrier = null;
  m_mot_barrier_charge = null;
  m_mot_barrier_power = null;

  m_count = null;

  function constructor(_parent, _layer, _emu_task) {  }
  function init(_gadget) {
    m_mot_life = [];
    m_mot_life.append(_gadget.motion.getLayerMotion("life_num_0"));
    m_mot_life.append(_gadget.motion.getLayerMotion("life_num_1"));
    m_mot_barrier = [];
    m_mot_barrier.append(_gadget.motion.getLayerMotion("barrier_num_0"));
    m_mot_barrier.append(_gadget.motion.getLayerMotion("barrier_num_1"));
    m_mot_barrier.append(_gadget.motion.getLayerMotion("barrier_num_2"));

    m_count = 0;
  }

  function _mot_barrier_power_init(_gadget) {
    _gadget.motion.progress(1);

    m_mot_barrier_power = [];
    m_mot_barrier_power.append(_gadget.motion.getLayerMotion("barrier_power_num_0"));
    m_mot_barrier_power.append(_gadget.motion.getLayerMotion("barrier_power_num_1"));
  }

  function _mot_barrier_charge_init(_gadget) {
    _gadget.motion.progress(1);

    m_mot_barrier_charge = [];
    m_mot_barrier_charge.append(_gadget.motion.getLayerMotion("get_energy_num_0"));
    m_mot_barrier_charge.append(_gadget.motion.getLayerMotion("get_energy_num_1"));
    m_mot_barrier_charge.append(_gadget.motion.getLayerMotion("get_energy_num_2"));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _life = _control.getGadgetPlayerLifeForRanking();
    local _barrier = _control.getGadgetPlayerBarrierForRanking();
//printf("_barrier = %d\n",_barrier); // 最大4000

    _gadget.motion.setVariable("player_type"  , _control.getFighterTypeForRanking());
    _gadget.motion.setVariable("player_side"  , _control.getPlaySideForRanking());
    _gadget.motion.setVariable("barrier_gauge", _barrier.tofloat() / 4000);

    gadget_motion_num_set_color2(m_mot_life,"gsp_num",_life,2,"gsp_color",0);

    exec_barrier(_gadget);

    _barrier = (0 < _barrier && _barrier < 40) ? 1 : _barrier / 40;
    if (_barrier > 100) _barrier = 100;
    if (_barrier < 0) _barrier = 0;
    gadget_motion_num_set_hide(m_mot_barrier , "score_num" , _barrier , 3);
  }

  function exec_barrier(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _barrier_item_mode =  _control.getGadgetBarrierItemMode();
    if (_barrier_item_mode == ITEM_MODE_BARRIER_RECOVER) {
      _gadget.motion.setVariable("barrier_power_type", 3);
      _mot_barrier_charge_init(_gadget);

      local _ba_up = (_control.getGadgetBarrierRecover()) / 40;
      if (_ba_up < 0) _ba_up = 0;
      if (_ba_up > 100) _ba_up = 100;
      gadget_motion_num_set_hide(m_mot_barrier_charge , "gsp_num" , _ba_up , 3);

      m_count = 0;
    } else {
  // ガジェット バリアアイテム出現モード 「RECOVER終わったあと一定時間以内」かどうか
      if (_control.getGadgetBarrierRecoverAfter() > 0) {
//printf("_control.getGadgetBarrierRecoverAfter() = %d\n",_control.getGadgetBarrierRecoverAfter());
        if (m_count++ == 0) {
          _gadget.motion.setVariable("barrier_power_type", 4);
          _mot_barrier_charge_init(_gadget);

          local _ba_up = (_control.getGadgetBarrierRecover()) / 40;
          if (_ba_up < 0) _ba_up = 0;
          if (_ba_up > 100) _ba_up = 100;
          gadget_motion_num_set_hide(m_mot_barrier_charge , "gsp_num" , _ba_up , 3);
        }
      } else {
        m_count = 0;

        local _barrier_charge = _control.getGadgetBarrierCharge();
//      if (_barrier_charge > 0) {
        if (_barrier_charge > 15) {
//printf("b_c %d\n",_barrier_charge);
          if (_barrier_charge >= 4096) {
            _gadget.motion.setVariable("barrier_power_type", 2);
          } else {
            _gadget.motion.setVariable("barrier_power_type", 1);

            _mot_barrier_power_init(_gadget);

            local _ba_power = _barrier_charge / 40;
            if (_ba_power < 0) _ba_power = 0;
            if (_ba_power > 99) _ba_power = 99;
            gadget_motion_num_set_hide(m_mot_barrier_power , "gsp_num" , _ba_power , 2);

          }
          _gadget.motion.setVariable("barrier_power", _barrier_charge.tofloat() / 4096.0);
        } else {
          _gadget.motion.setVariable("barrier_power_type", 0);
        }
      }
    }
  }

}


//----------------------------------------------------------------------
// M2ガジェット ～ パワーショット & レート表示
//----------------------------------------------------------------------

class GadgetShotpowerRate extends TitleGadget {
  m_mot_ps = null;
  c_digit_ps = 2;
  m_mot_timer = null;
  c_digit_timer = 4;
  c_timer_limit = 120;
  m_mot_add = null;
  c_digit_add = 3;
  m_mot_avg = null;
  c_digit_avg = 3;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_ps = [];
    for (local i=0;i<c_digit_ps;i++)
      m_mot_ps.append(_gadget.motion.getLayerMotion(format("power_shot_num_%1d",i)));
    m_mot_timer = [];
    for (local i=0;i<c_digit_timer;i++)
      m_mot_timer.append(_gadget.motion.getLayerMotion(format("timer_num_%1d",i)));
    m_mot_avg = [];
    for (local i=0;i<c_digit_avg;i++)
      m_mot_avg.append(_gadget.motion.getLayerMotion(format("avg_rate_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _remain = _control.getGadgetPowerShotRemainNum();
    _gadget.motion.setVariable( "power_shot", _remain);
    gadget_motion_num_set_hide( m_mot_ps, "gsp_num", _remain, c_digit_ps);
    _gadget.motion.setVariable( "power_shot_frame", _control.getGadgetPowerShotMaxNum());
    _gadget.motion.setVariable("pshot_rate" , _control.getGadgetRate());

    local _timer = _control.getGadgetRateCounter();
    _timer = gadget_adjust_range( _timer, 0, 9999);
    gadget_motion_num_set_hide(m_mot_timer , "gsp_num" , _timer , c_digit_timer);

//平均倍率
    gadget_motion_num_set_color3( m_mot_avg, "score_num", _control.getGadgetAverageRateTotalAll(), c_digit_avg, "score_color", 0)

//getGadgetRateCounterUpValueはしばらく持続するのでイベント検出時だけ更新
    local _add = _control.getGadgetRateCounterUpValue();

//消去を先に実行
    if (_timer == 0) _gadget.motion.setVariable("add_timer_anime", 0);

//ガジェット側でイベントの検出とクリアを行います
    if (_control.getGadgetRateCounterUpEventStatus() == EXRAM_EVENT_STATUS_FIRE) {
      g_emu_task.setRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    } else {
      _add = 0;
    }
    _add = gadget_adjust_range( _add, 0, 999);
    if (_add > 0) {
      _gadget.motion.setVariable("add_timer_anime", 0);
      _gadget.motion.progress(1);
      _gadget.motion.setVariable("add_timer_anime", 1);
      _gadget.motion.progress(1);

      m_mot_add = [];
      for (local i=0;i<c_digit_add;i++)
        m_mot_add.append(_gadget.motion.getLayerMotion(format("add_timer_num_%1d",i)));

      gadget_motion_num_set_hide( m_mot_add, "gsp_num", _add, c_digit_add);

      _gadget.motion.setVariable("add_timer_type" , _control.getGadgetRateCounterUpType());
    }

    if (_timer > c_timer_limit) {
      _timer = c_timer_limit;
      _gadget.motion.setVariable("blink_over", 1);
    } else {
      _gadget.motion.setVariable("blink_over", 0);
    }
    _gadget.motion.setVariable("timer_gauge", _timer.tofloat() / c_timer_limit);
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ パワーアップ表示
//----------------------------------------------------------------------

class GadgetPowerYen extends TitleGadget {
  m_mot_chip = null;
  c_digit_chip = 2;
  m_mot_chip_max = null;
  c_digit_chip_max = 2;

  m_mot_yen = null;
  c_digit_yen = 4;
  m_mot_yen_max = null;

//パワーアップに必要なチップ数、変化なしで15
  c_chip_max = 15;
  c_power_level_max = 4;
  m_is_level_max = null;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    _gadget.motion.setVariable("power_yen_type", 0);

//モーションの作り直しは起こるが、インスタンスは持続している
    m_is_level_max = null;
    initChip(_gadget);
  }

  function initChip(_gadget) {
    if (m_is_level_max == false) return;
    m_is_level_max = false;

    _gadget.motion.progress(1);

    m_mot_chip = [];
    for (local i=0;i<c_digit_chip;i++)
      m_mot_chip.append(_gadget.motion.getLayerMotion(format("power_collect_num_%1d",i)));
    m_mot_chip_max = [];
    for (local i=0;i<c_digit_chip_max;i++)
      m_mot_chip_max.append(_gadget.motion.getLayerMotion(format("power_max_num_%1d",i)));
  }
  function initYen(_gadget) {
    if (m_is_level_max == true) return;
    m_is_level_max = true;

    _gadget.motion.progress(1);

    m_mot_yen = [];
    for (local i=0;i<c_digit_yen;i++)
      m_mot_yen.append(_gadget.motion.getLayerMotion(format("yen_collect_num_%1d",i)));
    m_mot_yen_max = [];
    for (local i=0;i<c_digit_yen;i++)
      m_mot_yen_max.append(_gadget.motion.getLayerMotion(format("yen_max_num_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _level = _control.getGadgetPlayerPowerAForRanking();
    _gadget.motion.setVariable("power_level", _level);

    if (_level < c_power_level_max) {
      _gadget.motion.setVariable("power_yen_type", 0);
      initChip(_gadget);

  // ガジェット 取得パワーチップ数
      local _chip = _control.getGadgetPowerChipA();

      gadget_motion_num_set_color2( m_mot_chip, "gsp_num", _chip, c_digit_chip, "gsp_color", 0);
      gadget_motion_num_set_color2( m_mot_chip_max, "gsp_num", c_chip_max, c_digit_chip_max, "gsp_color", 0);
      _gadget.motion.setVariable("power_gauge", _chip.tofloat() / c_chip_max);

      _gadget.motion.setVariable("barrier_mode_flag", 0);
    } else {
      _gadget.motion.setVariable("power_yen_type", 1);
      initYen(_gadget);

// ガジェット 円カウンター
      local _yen = _control.getGadgetYenCounter();
// ガジェット 円MAX
      local _yen_max = _control.getGadgetYenMax();

      gadget_motion_num_set_color4( m_mot_yen, "gsp_num", _yen, c_digit_yen, "gsp_color", 0);
      gadget_motion_num_set_color4( m_mot_yen_max, "gsp_num", _yen_max, c_digit_yen, "gsp_color", 0);
      _gadget.motion.setVariable("yen_gauge", _yen.tofloat() / _yen_max);

      _gadget.motion.setVariable("barrier_mode_flag", (_yen == _yen_max) ? 1 : 0);
    }
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ ランク表示
//----------------------------------------------------------------------

class GadgetRankInfo extends TitleGadget {
  m_mot_base = null;
  c_digit_base = 3;
  m_mot_rank = null;
  c_digit_rank = 3;
  c_rank_max = 100.0;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_base = [];
    for (local i=0;i<c_digit_base;i++)
      m_mot_base.append(_gadget.motion.getLayerMotion(format("base_rank_num_%1d",i)));
    m_mot_rank = [];
    for (local i=0;i<c_digit_rank;i++)
      m_mot_rank.append(_gadget.motion.getLayerMotion(format("rank_num_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    if (_control.get1pMissCountForMedal() + _control.get2pMissCountForMedal() == 0)
      _gadget.motion.setVariable("no_miss_ramp", 1);
    else
      _gadget.motion.setVariable("no_miss_ramp", 0);

// ランク パーセント単位
    local _base = _control.getGadgetBaseRankPercent();
    local _rank = _control.getGadgetRankPercent();

    gadget_motion_num_set_color2( m_mot_base, "gsp_num", _base, c_digit_base, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_rank, "gsp_num", _rank, c_digit_rank, "gsp_color", 0);
    _gadget.motion.setVariable("rank_gauge", _rank.tofloat() / c_rank_max);
  }
}



const c_digit_num_life = 6;

//ステージマップでも使われるので、グローバルに関数を置く
//ボス情報表示
function esprade_gadget_exec_boss( _gadget, m_mot_now, m_mot_max, m_mot_time) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _boss = _control.getSceneBossId();
    _gadget.motion.setVariable("boss_name", _boss);
//ボスのライフゲージ枠数
    _gadget.motion.setVariable("boss_hp_sub_gauge", _control.getGadgetEnemyInfoLifeGaugeCount());

    local _now = _control.getGadgetBossLife();
    local _max = _control.getGadgetBossMaxLife();
    if (_now > 999999 || _max > 999999) {
      _gadget.motion.setVariable("enemy_hp_now_muteki", 1);
      _gadget.motion.setVariable("enemy_hp_max_muteki", 1);

//高校中ボス、無敵中のHPが取得できない
      if (_boss == 1)
        _gadget.motion.setVariable("boss_hp_gauge", (_max > 0) ? (_control.getGadgetBossInfoFormChange1()).tofloat() / _max.tofloat() : 0);
      else
        _gadget.motion.setVariable("boss_hp_gauge", 1.0);
    } else {
      _now = gadget_adjust_range( _now, 0, 999999);
      _max = gadget_adjust_range( _max, 0, 999999);

      _gadget.motion.setVariable("enemy_hp_now_muteki", 0);
      _gadget.motion.setVariable("enemy_hp_max_muteki", 0);

      gadget_motion_num_set_color2( m_mot_now, "gsp_num", _now, c_digit_num_life, "gsp_color", 0)
      gadget_motion_num_set_color2( m_mot_max, "gsp_num", _max, c_digit_num_life, "gsp_color", 0)
      _gadget.motion.setVariable("boss_hp_gauge", (_max > 0) ? _now.tofloat() / _max.tofloat() : 0);
    }

  // ガジェット BossInfo用
    if (_control.getGadgetBossForm1()) {
      _gadget.motion.setVariable("boss_form_1_disp", 1);
      local _change = _control.getGadgetBossInfoFormChange1();
      _gadget.motion.setVariable("boss_form_change_1", (_max > 0) ? _change.tofloat() / _max.tofloat() : 0.0);
    } else {
      _gadget.motion.setVariable("boss_form_1_disp", 0);
      _gadget.motion.setVariable("boss_form_change_1", 0.0);
    }

    if (_control.getGadgetBossForm2()) {
      _gadget.motion.setVariable("boss_form_2_disp", 1);
      local _change = _control.getGadgetBossInfoFormChange2();
      _gadget.motion.setVariable("boss_form_change_2", (_max > 0) ? _change.tofloat() / _max.tofloat() : 0.0);
    } else {
      _gadget.motion.setVariable("boss_form_2_disp", 0);
      _gadget.motion.setVariable("boss_form_change_2", 0.0);
    }

//時間無制限チェック
    if (_control.getGadgetBossTimeUnlimited()) {
      _gadget.motion.setVariable("time_unlimited", 1);
      _gadget.motion.setVariable("boss_timer_gauge", 1.0);
      return;
    }

    _gadget.motion.setVariable("time_unlimited", 0);

    local _frame = _control.getBossTimer();
    local _frame_max = _control.getBossTimerMax();
    if (_frame_max == 0) _frame_max = 10;
    _gadget.motion.setVariable("boss_timer_gauge", _frame.tofloat() / _frame_max.tofloat() );
    local _time = (_frame.tofloat() * 100.0 / ESPRADE_VSYNC_HZ).tointeger();
    if (m_mot_time[0]) m_mot_time[0].setVariable("digital_num", _time % 10);
    if (m_mot_time[1]) m_mot_time[1].setVariable("digital_num", (_time / 10   ) % 10);
    if (m_mot_time[2]) m_mot_time[2].setVariable("digital_num", (_time / 100  ) % 10);
    if (m_mot_time[3]) m_mot_time[3].setVariable("digital_num", (_time / 1000 ) % 6);
    if (m_mot_time[4]) m_mot_time[4].setVariable("digital_num", (_time / 6000 ) % 10);
    if (m_mot_time[5]) m_mot_time[5].setVariable("digital_num", (_time / 60000) % 6);

//    printf("_frame = %d _time = %d _frame_max =%d\n",_frame,_time,_frame_max);
}

//----------------------------------------------------------------------
// M2ガジェット ～ エネミー表示
//----------------------------------------------------------------------

class GadgetEnemyInfo extends TitleGadget {
  m_parent = null;

  c_digit_num_time = 3;
  c_digit_num_boss_time = 6;
  m_mot_now = null;
  m_mot_max = null;
  m_mot_time = null;
  m_mot_now_b = null;
  m_mot_max_b = null;
  m_mot_time_b = null;

  m_mode = null;
  m_hp_mode = null;

  function constructor(_parent, _layer, _emu_task) {
    m_parent = _parent.weakref();
  }

  function init(_gadget) {
    init_hp(_gadget);

    m_mot_time = [];
    for (local _i = 0; _i < c_digit_num_time; _i++)
      m_mot_time.append(_gadget.motion.getLayerMotion(format("chance_frame_num_%1d",_i)));

    m_mode = 0;
    m_hp_mode = 0;
  }
  function init_hp(_gadget) {
    _gadget.motion.progress(1);
    m_mot_now = [];
    m_mot_max = [];
    for (local _i = 0; _i < c_digit_num_life; _i++) {
      m_mot_now.append(_gadget.motion.getLayerMotion(format("enemy_hp_now_%1d",_i)));
      m_mot_max.append(_gadget.motion.getLayerMotion(format("enemy_hp_max_%1d",_i)));
    }
  }

  function init_boss(_gadget) {
    _gadget.motion.progress(1);
    m_mot_now_b = [];
    m_mot_max_b = [];
    for (local _i = 0; _i < c_digit_num_life; _i++) {
      m_mot_now_b.append(_gadget.motion.getLayerMotion(format("boss_hp_now_%1d",_i)));
      m_mot_max_b.append(_gadget.motion.getLayerMotion(format("boss_hp_max_%1d",_i)));
    }

    local _table = ["time_msec_0","time_msec_1","time_sec_0","time_sec_1","time_min_0","time_min_1"];
    m_mot_time_b = [];
    for (local _i = 0; _i < c_digit_num_boss_time; _i++)
      m_mot_time_b.append(_gadget.motion.getLayerMotion(_table[_i]));
  }

  function exec_enemy(_gadget) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _no = _control.getGadgetEnemyInfoNumber()

    _gadget.motion.setVariable("enemy_no", _no);
    _gadget.motion.setVariable("chance_ramp", _control.getGadgetEnemyInfoX16chance());
    _gadget.motion.setVariable("enemy_down", _control.getGadgetEnemyInfoDefeated());
    _gadget.motion.setVariable("shot_hit_gauge", _control.getGadgetEnemyInfoPowerShotCount());
    _gadget.motion.setVariable("shot_hit", _control.getGadgetEnemyInfoMainShotHit());

//ボスのライフゲージ枠数、覚のパーツと直前夜叉は0表示にします
    if (_control.getSceneBossId() != 2 || _no == 15)
      _gadget.motion.setVariable("hp_sub_gauge", _control.getGadgetEnemyInfoLifeGaugeCount());
    else
      _gadget.motion.setVariable("hp_sub_gauge", 0);

    local _now = _control.getGadgetEnemyInfoLife();
    local _max = _control.getGadgetEnemyInfoMaxLife();
    if (_now > 999999 || _max > 999999) {
      _now = 999999;
      _max = 999999;

      _gadget.motion.setVariable("enemy_hp_now_muteki", 1);
      _gadget.motion.setVariable("enemy_hp_max_muteki", 1);

      m_hp_mode = 1;

      _gadget.motion.setVariable("enemy_hp_gauge", 1.0);
    } else {
      _now = gadget_adjust_range( _now, 0, 999999);
      _max = gadget_adjust_range( _max, 0, 999999);

      _gadget.motion.setVariable("enemy_hp_now_muteki", 0);
      _gadget.motion.setVariable("enemy_hp_max_muteki", 0);

      if (m_hp_mode == 1) init_hp(_gadget);
      m_hp_mode = 0;

      gadget_motion_num_set_color2( m_mot_now, "score_num", _now, c_digit_num_life, "score_color", 0)
      gadget_motion_num_set_color2( m_mot_max, "score_num", _max, c_digit_num_life, "score_color", 0)
      _gadget.motion.setVariable("enemy_hp_gauge", (_max > 0) ? _now.tofloat() / _max.tofloat() : 0);
    }

  // 16倍 猶予時間 ※パワーショット15発目を当てた瞬間から、合計が14発になる瞬間まで、非0
    local _time = _control.getGraceTimeX16time();
    gadget_motion_num_set_color2( m_mot_time, "score_num", _time, c_digit_num_time, "score_color", 0)
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();
    local _scene  = _control.getSceneDetail();
    if (_scene == SCENEDETAIL_GAME_OVER || _scene == SCENEDETAIL_NAME_ENTRY) {
//ゲームオーバーとネームエントリーでは更新しません（ロードで直接来ることはない想定）
      return;
    }

    if (m_parent.is_vertical_gadget()) {
      if (_control.getSceneBossId() == 0) {
        if (m_mode != 0) {
          _gadget.motion.setVariable("info_display_type", 0);
          init(_gadget);
        }
        m_mode = 0;
        exec_enemy(_gadget);
      } else {
        if (m_mode != 1) {
          _gadget.motion.setVariable("info_display_type", 1);
          _gadget.motion.setVariable("boss_info_disp_type", 1);
          init_boss(_gadget);
        }
        m_mode = 1;
        esprade_gadget_exec_boss( _gadget, m_mot_now_b, m_mot_max_b, m_mot_time_b);
      }
    } else {
      exec_enemy(_gadget);
    }
  }
}



//----------------------------------------------------------------------
// M2ガジェット ～ 16倍表示
//----------------------------------------------------------------------

class GadgetX16Counter extends TitleGadget {
  m_mot_yen = null;
  m_mot_defeat = null;
  m_mot_yen_s = null;
  m_mot_defeat_s = null;
  c_digit = 4;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_yen = [];
    for (local i=0;i<c_digit;i++)
      m_mot_yen.append(_gadget.motion.getLayerMotion(format("yen16_num_%1d",i)));
    m_mot_defeat = [];
    for (local i=0;i<c_digit;i++)
      m_mot_defeat.append(_gadget.motion.getLayerMotion(format("defeat16_num_%1d",i)));

    m_mot_yen_s = [];
    for (local i=0;i<c_digit;i++)
      m_mot_yen_s.append(_gadget.motion.getLayerMotion(format("yen16_stage_num_%1d",i)));
    m_mot_defeat_s = [];
    for (local i=0;i<c_digit;i++)
      m_mot_defeat_s.append(_gadget.motion.getLayerMotion(format("defeat16_stage_num_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    _gadget.motion.setVariable("stage", _control.getStage_n() + 1);

    // ガジェット 「x16で出した円アイテム」を取得した数
    local _yen = _control.getGadgetX16yenGetCountAll();
    // ガジェット 倍率x16破壊数
    local _defeat = _control.getGadgetX16DestroyCountAll();
    // ガジェット 「x16で出した円アイテム」を取得した数
    local _yen_s = _control.getGadgetX16yenGetCountStage();
    // ガジェット 倍率x16破壊数
    local _defeat_s = _control.getGadgetX16DestroyCountStage();

    gadget_motion_num_set_color2( m_mot_yen     , "gsp_num", _yen     , c_digit, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_defeat  , "gsp_num", _defeat  , c_digit, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_yen_s   , "gsp_num", _yen_s   , c_digit, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_defeat_s, "gsp_num", _defeat_s, c_digit, "gsp_color", 0);
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ アイテム取得表示
//----------------------------------------------------------------------

class GadgetYenGetCount extends TitleGadget {
  m_mot_yen = null;
  m_mot_yen_s = null;
  c_digit = 4;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_yen = [];
    for (local i=0;i<c_digit;i++)
      m_mot_yen.append(_gadget.motion.getLayerMotion(format("yen_total_num_%1d",i)));
    m_mot_yen_s = [];
    for (local i=0;i<c_digit;i++)
      m_mot_yen_s.append(_gadget.motion.getLayerMotion(format("yen_stage_num_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    // ガジェット 「円アイテム」を取得した数
    local _yen   = _control.getGadgetYenGetCountAll();
    local _yen_s = _control.getGadgetYenGetCountStage();

    gadget_motion_num_set_color2( m_mot_yen  , "gsp_num", _yen  , c_digit, "gsp_color", 0);
    gadget_motion_num_set_color2( m_mot_yen_s, "gsp_num", _yen_s, c_digit, "gsp_color", 0);
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ アイテムカウンター表示
//----------------------------------------------------------------------

class GadgetItemCounter extends TitleGadget {
  m_mot_all = null;
  c_digit_all = 2;
  m_mot_other = null;
  c_digit_other = 2;
  c_num_max = 75.0;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_all = [];
    for (local i=0;i<c_digit_all;i++)
      m_mot_all.append(_gadget.motion.getLayerMotion(format("all_item_count_num_%1d",i)));
    m_mot_other = [];
    for (local i=0;i<c_digit_other;i++)
      m_mot_other.append(_gadget.motion.getLayerMotion(format("item100_count_num_%1d",i)));
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

  // ガジェット ITEMS COUNTER : 円アイテム + Pアイテム + MAXアイテム + バリア回復アイテム + LIFE UPアイテム
    local _items = _control.getGadgetItemDispNumberItems();
  // ガジェット OTHER       : 100点・1000点表示
    local _other = _control.getGadgetItemDispNumberOther();

    gadget_motion_num_set_color2( m_mot_all  , "score_num", _items, c_digit_all  , "score_color", 0);
    gadget_motion_num_set_color2( m_mot_other, "gsp_num"  , _other, c_digit_other, "gsp_color"  , 0);

    _gadget.motion.setVariable("all_item_graph", _items.tofloat() / c_num_max);
    _gadget.motion.setVariable("item100_graph", _other.tofloat() / c_num_max);
  }
}


//----------------------------------------------------------------------
// M2ガジェット ～ 弾数表示
//----------------------------------------------------------------------

class GadgetBulletCounter extends TitleGadget {
  m_mot_num = null;
  c_digit_num = 3;
  c_bullet_max = 240.0;

  function constructor(_parent, _layer, _emu_task) {  }
  function init(_gadget) {
    m_mot_num = [];
    for (local _i = 0; _i < c_digit_num; _i++) {
      m_mot_num.append(_gadget.motion.getLayerMotion(format("bullet_count_num_%1d",_i)));
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _bullet = _control.getGadgetBulletCounter();
    _bullet = gadget_adjust_range( _bullet, 0, 999);
    gadget_motion_num_set_color2(m_mot_num,"score_num",_bullet,c_digit_num,"score_color",0);

    _gadget.motion.setVariable("bullet_gauge", _bullet.tofloat() / c_bullet_max);
  }
}

//----------------------------------------------------------------------
// M2ガジェット ～ ダメージ表示
//----------------------------------------------------------------------

class GadgetDamageEffect extends TitleGadget {
  m_mot_num = null;
  c_digit_num = 4;

  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
    m_mot_num = [];
    for (local _i = 0; _i < c_digit_num; _i++) {
      m_mot_num.append(_gadget.motion.getLayerMotion(format("damage_num_%1d",_i)));
    }
  }

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();

    local _damage = _control.getEnemyDamageSum();
    local _damage_max = _control.getEnemyDamageSumMax();
    _damage = gadget_adjust_range( _damage, 0, 9999);
    gadget_motion_num_set_color2(m_mot_num,"score_num",_damage,c_digit_num,"score_color",0);

    _gadget.motion.setVariable("damage_gauge", _damage.tofloat() / _damage_max.tofloat());
  }
}


//----------------------------------------------------------------------
// M2ガジェット ～ 楽曲情報表示
//----------------------------------------------------------------------

class GadgetMusicInfo extends TitleGadget {
  c_bgm_num = 3;

  function constructor(_parent, _layer, _emu_task) {
  }

  function init(_gadget) {}

  function exec(_gadget, _f = false) {
    local _control = ::g_emu_task.getStandaloneControl();
    local _motion = _gadget.motion;
    local _bgm_mode = _control.getBgmMode();
    if (_bgm_mode < 0) _bgm_mode = 0;
    if (_bgm_mode > c_bgm_num - 1) _bgm_mode = c_bgm_num - 1;

    _motion.setVariable("bgm_mode", _bgm_mode);

    local _composer = 1;
    local _arranger = 0;

    local _bgm_num = 0;
    local _pcm_bgm_num = _control.getBgmTitlePcmJsonNum();
    if (_bgm_mode < 2) {
    //          ボスアリス(2048～) ならそれを表示。それ以外は getBgmNum()のまま
      if (_pcm_bgm_num >= 2048) {
        _bgm_num = 12 + _pcm_bgm_num - 2048;
        _composer = 2;
      } else {
        _bgm_num = _control.getBgmNum();
      }
    } else {
//TODO _pcm_bgm_numから変換が必要
      if (_pcm_bgm_num >= 512) {
        local _table = [15,16,17,18,19, 20,21,22,23,24, 25,26,  30,31,32,33,34,  27,28,29,   0,0,0,0,0,0    ];
        _bgm_num = _table[_pcm_bgm_num - 512];
        local _ta_ar = [5,2,4,8,9, 6,3,5,2,2, 2,3,  2,4,10,3,7,  1,1,1,   0,0,0,0,0,0    ];
        _arranger = _ta_ar[_pcm_bgm_num - 512];
        if (_ta_ar[_pcm_bgm_num - 512] == 1) _composer = 2;
      } else {
        _bgm_num = _control.getBgmNum();
        _arranger = 0;
      }
    }
//printf("_bgm_mode = %d _pcm_bgm_num = %d %X _bgm_num = %d\n",_bgm_mode,_pcm_bgm_num,_pcm_bgm_num,_bgm_num);

    _motion.setVariable("music_title", _bgm_num);
    _motion.setVariable("composer", _composer);
    _motion.setVariable("arranger", _arranger);
  }
}



