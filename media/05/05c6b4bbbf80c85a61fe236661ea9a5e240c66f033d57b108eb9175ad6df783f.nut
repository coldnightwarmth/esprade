//----------------------------------------------------------------------
// M2ガジェット
//----------------------------------------------------------------------

const GADGET_UPDATE_KIND = 3;

class TitleGadget extends TitleGadgetBase {
  m_panel_init = null;
  m_mot_flush     = null;//ガジェット選択時のフラッシュモーション
  m_replay_pause  = null;

//  m_instance_dropitem   = null;
//  m_instance_dropitem_v = null;

  m_instance_ending     = null;
  m_motionOpEdPath = null;

  m_logo_disp     = null;
  m_demo_disp     = null;
  m_mot_demo         = null;

  m_ending_disp = null;

  function constructor() {
    printf("TitleGadget : constructor.\n");

    m_gadget_instance = [];
    system(conv_path("script/title_gadget_score.nut"));
    system(conv_path("script/title_gadget_stage_map.nut"));
    system(conv_path("script/title_gadget_replay_info.nut"));
    system(conv_path("script/title_gadget_achievement.nut"));
    system(conv_path("script/title_gadget_demo.nut"));
    system(conv_path("script/title_gadget_ending.nut"));

  }

  // エミュレータブート時に呼ばれる処理
  // @param EmuTaskWrapper _emu_task エミュレータ
  // 返り値なし
  function init(_emu_task, _preset) {
//NX画面切り替えで再作成されているらしい
    printf("TitleGadget : init.\n");
    m_emu_task = _emu_task;
//参照が残らないように弱参照にします
    m_title_ctrl = m_emu_task.getStandaloneControl().weakref();

    if (m_gadget_instance.len() == 0) {
      add_gadget_instance(null, "game");   // SCREEN
      // ガジェットインスタンス
      add_gadget_instance( GadgetScore(this, m_layer, m_emu_task)            , "score_counter");
      add_gadget_instance( GadgetPlayerInfo(this, m_layer, m_emu_task)       , "player_info");
      add_gadget_instance( GadgetShotpowerRate(this, m_layer, m_emu_task)    , "shotpower_rate");
      add_gadget_instance( GadgetPowerYen(this, m_layer, m_emu_task)         , "power_yen");
      add_gadget_instance( GadgetRankInfo(this, m_layer, m_emu_task)         , "rank_info");
      add_gadget_instance( GadgetEnemyInfo(this, m_layer, m_emu_task)        , "enemy_info");
      add_gadget_instance( GadgetX16Counter(this, m_layer, m_emu_task)       , "x16counter");
      add_gadget_instance( GadgetYenGetCount(this, m_layer, m_emu_task)      , "yen_get_count");
      add_gadget_instance( GadgetItemCounter(this, m_layer, m_emu_task)      , "item_counter");

//      m_instance_dropitem = add_gadget_instance( GadgetAchievement(this, m_layer, m_emu_task), "battle_achievement");
      add_gadget_instance( GadgetAchievement(this, m_layer, m_emu_task), "battle_achievement");

      add_gadget_instance( GadgetBulletCounter(this, m_layer, m_emu_task)    , "bullet_counter");
      add_gadget_instance( GadgetDamageEffect(this, m_layer, m_emu_task)     , "damage_effect");
      add_gadget_instance( GadgetStageMap(this, m_layer, m_emu_task)        , "stage_map");
      add_gadget_instance( GadgetMusicInfo(this, m_layer, m_emu_task)        , "music");
      add_gadget_instance( GadgetScoreSmall(this, m_layer, m_emu_task)       , "score_counter_small");
      add_gadget_instance( GadgetShotpowerRate(this, m_layer, m_emu_task)    , "shotpower_rate_small");

//      m_instance_dropitem_v = add_gadget_instance( GadgetAchievement(this, m_layer, m_emu_task), "battle_achievement_small");
      add_gadget_instance( GadgetAchievement(this, m_layer, m_emu_task), "battle_achievement_small");

      add_gadget_instance( GadgetReplayInfoLeft(this, m_layer, m_emu_task)   , "replay_controll_left");
      add_gadget_instance( GadgetReplayInfoRight(this, m_layer, m_emu_task)  , "replay_controll_right");

      add_gadget_instance(GadgetDemo(this, m_layer_demo, m_emu_task),      "demoinst");
      m_instance_ending = add_gadget_instance(GadgetEnding(this, m_layer_ending, m_emu_task),   "ending");
      add_gadget_instance(GadgetCharaSel(this, m_layer, m_emu_task),      "chara_sel");
    }

    // モーション関連の初期化
    m_motionOpEdPath = [];
    if (m_instance_ending != null) {
       m_motionOpEdPath.append(conv_path("motion/title_staffcredit.psb"));
       ::s_rsc_title_gadget_motion.init(m_motionOpEdPath);
    }


//リプレイ開始時、正しくbuildGadgetできるように
    m_preset = -1;

    buildGadget(_preset, false);
  };

  // エミュレータ終了時に呼ばれる処理
  // @param EmuTaskWrapper _emu_task エミュレータ
  // 返り値なし
  function exit(_emu_task) {
    printf("TitleGadget : exit.\n");
  }


//縦画面ガジェットの位置計算
  function _calc_coord(_x,_y) {
    if (m_rotate_mode == RotateMode.ROT_R)
      return 14 * ( _x) + ( _y);
    else
      return 14 * (8 - _x) + (13 - _y);
  }

  // モーションをレイヤに登録
  function _registMotion(_layer) {
    if (m_title_prof && "gadget_motion_cache" in m_title_prof && m_title_prof.gadget_motion_cache) {
      if (typeof m_motionPath == "array") {
        foreach (path in m_motionPath) {
          _layer.registerMotionResource(::util_load_psb_get_by_instance(path));
        }
      } else {
        _layer.registerMotionResource(::util_load_psb_get_by_instance(m_motionPath));
      }
    } else {
      if (typeof m_motionPath == "array") {
        foreach (path in m_motionPath) {
          _layer.registerMotionResource(m_motionRsc.find(path));
        }
      } else {
        _layer.registerMotionResource(m_motionRsc.find(m_motionPath));
      }
    }
  }

  // ガジェットを生成する
  // @param _preset ガジェットのプリセット番号
  // 返り値なし
  function buildGadget(_preset, _f = true) {
    if ( m_preset == _preset
      && m_rotate_mode == ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode()
      && m_size_auto == ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_auto() ) {
      updateSettingGadget();
      return;
    }
    m_preset = _preset;

//printf("buildGadget %d\n\n",_preset);

//ガジェットエンディングのモーションに対する参照
    if (m_instance_ending) m_instance_ending.m_mot_ending = [];
//weakref でどうか ここで参照をきらないといけないらしい というか両方必要

    // 各ガジェットの参照を切ります
    if (m_gadget_data != null ) foreach (_data in m_gadget_instance) _data.gadget = null;
    m_gadget_data = [];

    m_logo_disp = false;
    m_demo_disp = false;
    m_mot_demo = [];//デモ系モーションのリスト、フィーバロンより移植

    m_panel_init = false;
    m_frame = 0;
    m_rotate_mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
    printf(">>>>>>> gadget rotate mode %d, %d\n", m_preset, m_rotate_mode);
    m_size_auto = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_auto();


    _registMotion(m_layer);
    _registMotion(m_layer_demo);

    m_layer.smoothing = false;
    m_layer_demo.smoothing = false;
    m_layer_ending.smoothing = false;

//エンディング中に縦に切り替えられたら
    if (m_ending_disp == true) {
      if (is_vertical_gadget() == true)
        m_layer_ending.visible = false;
      else
        m_layer_ending.visible = true;
    } else {
      m_layer_ending.visible = false;
    }

//NX 画面切り替えでDEMOガジェットがでてしまっていた
    playDemoGadgetOnOff(false);
//リセットなどには影響ないっぽい

    // 追加ガジェットモーションをレイヤに登録
    for (local i = 0; i < m_motionOpEdPath.len(); i++) {
      local _motion_file = ::s_rsc_title_gadget_motion.get(m_motionOpEdPath[i]);
      if (_motion_file != null) {
        m_layer_ending.registerMotionResource(_motion_file);
      }
    }


    // ガジェット選択時の枠フラッシュモーション
    m_mot_flush = null;
    m_mot_flush = Motion(m_layer);
    m_mot_flush.setZoom(m_scaleW, m_scaleH);
    m_mot_flush.chara   = "gadget_highlight";
    m_mot_flush.motion  = "stand";
    m_mot_flush.visible = false;
    m_mot_flush.opacity = 255;

    if (m_preset == GADGET_PRESET_01) {
      add_parts(m_emu_task, GADGET_PANEL_SCREEN, 14*0+ 4);  // ※ゲーム画面。必ず最初に登録する。一つしか存在しない。
      // ガジェットパーツ
      add_parts(m_emu_task,  1, 14*0+ 0);
      add_parts(m_emu_task,  2, 14*2+ 0,0);
      add_parts(m_emu_task,  3, 14*2+ 2,0);
      add_parts(m_emu_task,  4, 14*4+ 0,0);
      add_parts(m_emu_task,  5, 14*5+ 0,0);
      add_parts(m_emu_task,  6, 14*5+ 2,1);
      add_parts(m_emu_task,  7, 14*5+ 3,1);
      add_parts(m_emu_task,  8, 14*6+ 0,1);
      add_parts(m_emu_task,  9, 14*6+ 2,1);
      add_parts(m_emu_task, 10, 14*7+ 2,1);//yen_get_count
      add_parts(m_emu_task, 11, 14*0+ 10,2);
      add_parts(m_emu_task, 12, 14*7+ 10);
//replay
      add_parts(m_emu_task, 13, 14*6+ 0);
      add_parts(m_emu_task, 14, 14*7+ 0);
//demo
      add_parts(m_emu_task, 15        , 14*1+ 0, -1, m_layer_demo);
      add_parts(m_emu_task, 16        , 14*1+10, -1, m_layer_demo);
//ending
      add_parts(m_emu_task, 17            , 14*0+ 0, -1, m_layer_ending);
//chara_sel
      add_parts(m_emu_task, 18            , 14*0+ 0, -1);

      m_mot_demo.append(m_gadget_data[15].motion);
      m_mot_demo.append(m_gadget_data[16].motion);
    } else if (m_preset == GADGET_PRESET_08) {
      add_parts(m_emu_task, GADGET_PANEL_SCREEN, 14*0+ 4);  // ※ゲーム画面。必ず最初に登録する。一つしか存在しない。

      add_parts(m_emu_task,  1, _calc_coord(1,13));
      add_parts(m_emu_task,  2, _calc_coord(5,13));

      add_parts(m_emu_task,  3, _calc_coord(1,0));
      add_parts(m_emu_task,  4, _calc_coord(3,0));
      add_parts(m_emu_task,  5, _calc_coord(5,0));
      add_parts(m_emu_task,  6, _calc_coord(7,0));
      add_parts(m_emu_task,  7, _calc_coord(8,0));

      add_parts(m_emu_task,  8, _calc_coord(1,0));
      add_parts(m_emu_task,  9, _calc_coord(3,0));
    }

    // 各ガジェットの初期化
    foreach (i, _data in m_gadget_instance) {
      for (local j = 0; j  < m_gadget_data.len(); j++) {
        local _gadget = m_gadget_data[j];
        if (_data.name == _gadget.name) {
          m_gadget_instance[i].gadget = _gadget;
          local _instance = m_gadget_instance[i].instance;
          if (_instance) _instance.init(m_gadget_instance[i].gadget);
          break;
        }
      }
    }

    if (_f) {
      m_frame = 3;
      init_panel_pre(m_emu_task);
      init_panel(m_emu_task);
      execGadget(true);
    }
  }

  function refreshGadget() {
    m_rotate_mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
    m_size_auto = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_auto();

    foreach (_i , _gadget in m_gadget_data) {
      mov_parts(_i, _gadget.pos);
    }
  }

  // 指定ガジェットパーツを移動
  function mov_parts(_n, _pos, _frame = 0, _max = 0) {
    local _gadget = m_gadget_data[_n];
    if (_gadget) {
      local _cell = get_pos(_pos, _gadget.w, _gadget.h);
      if (_frame) {
        local _x, _y, _rate;
        _x = _gadget.motion.getLeft();
        _y = _gadget.motion.getTop();
        _rate = _max.tofloat() / 3.5;
        _x += (_cell.px - _x) / _rate;
        _y += (_cell.py - _y) / _rate;
        _gadget.motion.setCoord(_x, _y);
      } else {
        //printf("gadget move pos check (%3d) %d, %d - %d, %d\n", _pos, _pos % GADGET_PANEL_WIDTH, _pos / GADGET_PANEL_WIDTH, _gadget.w, _gadget.h);
        _gadget.motion.setCoord(_cell.px, _cell.py);
        _gadget.pos = _pos;
        _gadget.x = _cell.px;
        _gadget.y = _cell.py;
      }
    }
  }


  function updateSettingGadget() {
    playDemoGadgetOnOff(false);

//エンディングガジェット消去
    endingGadgetOnOff(false);

    onoffGadget(true);
  }

  // 設定情報に基づいてガジェットをOnOffする
  // @param なし
  // 返り値なし
  function onoffGadget(_setting_gadget = false) {
//機体セレクトガジェット制御の実行順序に依存性がある（opacityを上書きされてしまう）
    local _select = false;
    if (m_title_ctrl.isNormalStyle() && m_title_ctrl.getSceneDetail() == SCENEDETAIL_PLAYER_SELECT) _select = true;
//    if (g_emu_task.replayMode == "play") _select = false;
    if (_setting_gadget) _select = false;

    local ret = true;

    // セッティングによる、ガジェット表示のONOFF
    if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_trigger()) {
      allOnGadget();
    } else {
      allOffGadget();
      ret = false;
    }

    if (_select == false) ::g_title_gadget.onoffShipSelectGadget(false);

    if (m_gadget_data == null) return ret;

    if (m_layer.visible) {
      for (local i = 0; i  < m_gadget_data.len(); i++) {
        local gadget = m_gadget_data[i];
        if (gadget == null) continue;
        if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_detail(gadget.id)) {
          gadget.motion.setOpacity(255);

          if (is_attr(gadget.attr, "LOGO") || is_attr(gadget.attr, "DEMO") || is_attr(gadget.attr, "ENDING")) continue;
          if (is_attr(gadget.attr, "SELECT_ON")) continue;

          if (::g_emu_task.replayMode == "play") {
            if (is_attr(gadget.attr, "REPLAY_OFF")) gadget.motion.setOpacity(0);
            if (is_attr(gadget.attr, "REPLAY_ON"))  gadget.motion.setOpacity(255);
            if (this.is_vertical_gadget()) {
              if (is_attr(gadget.attr, "REPLAY_V_OFF")) gadget.motion.setOpacity(0);
            }
          } else {
            if (is_attr(gadget.attr, "REPLAY_OFF")) gadget.motion.setOpacity(255);
            if (is_attr(gadget.attr, "REPLAY_ON"))  gadget.motion.setOpacity(0);
            if (this.is_vertical_gadget()) {
              if (is_attr(gadget.attr, "REPLAY_V_OFF")) gadget.motion.setOpacity(255);
            }
          }
        } else {
          gadget.motion.setOpacity(0);
        }
      }
    }

    if (_select == true ) ::g_title_gadget.onoffShipSelectGadget(true);

    return ret;
  }

  function allOnGadget() {
    if (m_gadget_data == null) return;

    for (local i = 0; i  < m_gadget_data.len(); i++) {
      local gadget = m_gadget_data[i];
      if (gadget == null) continue;
      if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_detail(gadget.id)) {
        if (is_attr(gadget.attr, "LOGO") || is_attr(gadget.attr, "DEMO") || is_attr(gadget.attr, "ENDING")) continue;
        if (::g_emu_task.replayMode == "play" && is_attr(gadget.attr, "REPLAY_ON")) gadget.motion.pause(false);
        gadget.motion.pause(false);
      }
    }
    m_layer.visible = true;
  }

  function allOffGadget() {
   if (m_gadget_data == null) return;

    for (local i = 0; i  < m_gadget_data.len(); i++) {
      local gadget = m_gadget_data[i];
      if (gadget == null) continue;
      if (is_attr(gadget.attr, "LOGO") || is_attr(gadget.attr, "DEMO") || is_attr(gadget.attr, "ENDING")) continue;
      gadget.motion.pause(true);
    }
    m_layer.visible = false;
  }

  function allSetOpacity(_opa) {
    if (m_gadget_data == null) return;

    for (local i = 0; i  < m_gadget_data.len(); i++) {
      local gadget = m_gadget_data[i];
      if (gadget == null) continue;
      if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_detail(gadget.id)) {
        local f = false;
        local _opa_neg = _opa ? 255 - _opa : _opa;

        if (::g_emu_task.replayMode == "play") {
          if (is_attr(gadget.attr, "REPLAY_OFF")) { f = true; gadget.motion.opacity = _opa_neg; }
          if (is_attr(gadget.attr, "REPLAY_ON"))  { f = true; gadget.motion.opacity = _opa; }
          if (this.is_vertical_gadget()) {
            if (is_attr(gadget.attr, "REPLAY_V_OFF")) { f = true; gadget.motion.opacity = _opa_neg; }
          }
        } else {
          if (is_attr(gadget.attr, "REPLAY_OFF")) { f = true; gadget.motion.opacity = _opa; }
          if (is_attr(gadget.attr, "REPLAY_ON"))  { f = true; gadget.motion.opacity = _opa_neg; }
          if (this.is_vertical_gadget()) {
            if (is_attr(gadget.attr, "REPLAY_V_OFF")) { f = true; gadget.motion.opacity = _opa; }
          }
        }

        if (f) continue;
        gadget.motion.opacity = _opa;
      }
    }
    local _f = _opa == 0 ? false : true;
    m_layer.visible = _f;
  }


  function onoffShipSelectGadget(_f = true) {
//縦画面では、ガジェット自体が存在しない想定
    if (is_vertical_gadget() == true) return;
    if (m_layer.visible) {
      foreach (i, gadget in m_gadget_data) {
        if (gadget == null) continue;
        local motion = gadget.motion;
        if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_detail(gadget.id)) {
          if (is_attr(gadget.attr, "SELECT_ON")) {
            if (_f == true) {
              motion.pause(false);
              motion.progress(1);
              motion.opacity = 255;
              motion.visible = true;
            } else {
              motion.opacity = 0;
              motion.visible = false;
              motion.progress(1);
              motion.pause(true);
            }
//            if (m_instance_itemlist != null) m_instance_itemlist.setExec(_f);
          } else
//          if (is_attr(gadget.attr, "SELECT_OFF")) 
{
            if (_f == true) {
              motion.opacity = 0;
              motion.visible = false;
              motion.progress(1);
              motion.pause(true);
            } else {
              motion.pause(false);
              motion.progress(1);
              motion.opacity = 255;
              motion.visible = true;
            }
          }
        }
      }
    }
  }


  function updateControllerInfo(_gadget, _f = false) {
    exec_controller_info(_gadget, true);
  }

  function exec_controller_info(_gadget, _f = false) {
  }

  // 指定されたガジェットを光らせる
  function flushGadget(_n) {
    _n = _n + 1;
    if (m_gadget_data.len() <= _n) return;

    local _gadget = m_gadget_data[_n];
    local _item = get_item(_gadget.id);
    local _sel = 0;
    local _size = [
                     256 / 128, 128 / 128,
                     512 / 128, 128 / 128,
                     512 / 128, 256 / 128,
                     512 / 128, 384 / 128,
                     512 / 128, 512 / 128,
                     512 / 128, 768 / 128,
                    1024 / 128, 128 / 128,
                     512 / 128, 896 / 128,
                     256 / 128, 256 / 128,
                     128 / 128, 128 / 128,
                  ];

    for (local i = 0; i < _size.len(); i = i + 2) {
      if (_size[i + 0] == _item.w && _size[i + 1] == _item.h) {
        _sel = i / 2;
        break;
      }
    }

    m_mot_flush.visible = true;
    if (m_rotate_mode == RotateMode.ROT_L) {
      m_mot_flush.setAngleDeg(-90);
    } else
    if (m_rotate_mode == RotateMode.ROT_R) {
      m_mot_flush.setAngleDeg(90);
    } else {
      m_mot_flush.setAngleDeg(0);
    }
    m_mot_flush.setCoord(_gadget.x, _gadget.y);
    m_mot_flush.setVariable("gadgetsel_waku", _sel);
    m_mot_flush.setVariable("wakuanim", 1);
  }

  function flushGadgetOff() {
    m_mot_flush.visible = false;
  }

  function corpIsLogoGadget() {
    return false;
  }

  function corpLogoGadgetOnOff(_f = true) {
  }

  function playDemoGadgetOnOff(_f = true) {
printf("playDemoGadgetOnOff\n\n");
    if (m_preset == GADGET_PRESET_01) {
      foreach (_mot in m_mot_demo) {
        _mot.visible = _f;
        _mot.opacity = _f ? 255 : 0;
        _mot.pause(false);
      }
    }
    m_layer_demo.visible = _f;
    m_demo_disp = _f;
  }

  function endingGadgetOnOff(_f = true) {
    if (m_instance_ending != null) m_instance_ending.gadgetOnOff(_f);
  }

  function endingGadgetPause(_f = true) {
    if (m_instance_ending != null) m_instance_ending.gadgetPause(_f);
  }

  function endingGadgetSetFade(_f = 0) {
    if (m_instance_ending != null) m_instance_ending.gadgetSetFade(_f);
  }

  // リセット発行時に実行される処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function on_reset(_emu_task) {
    printf("TitleGadget : on_reset.\n");
    m_frame = 0;

//ガジェットの初期状態、DEMOにしておきます
    playDemoGadgetOnOff(true);

    endingGadgetOnOff(false);

    allOffGadget();
  }

  // ロードしたステートを適用直後にcallbackで呼ばれる処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function after_apply_state(_emu_task) {
    printf("TitleGadget : after_apply_state.\n");
    m_frame = 0;
  }

  function after_setting_controller() {
    printf("TitleGadget : after_setting_controller.\n");
  }

  function execGadget(_f = false) {
    local func_id;

    // 各インスタンスを実行
    foreach (i, _data in m_gadget_instance) {
      local _gadget = _data.gadget;
      if (_gadget == null) continue;
      local _instance = _data.instance;

      if (System.getSpec() == "win") {
        if (_instance != null) _instance.exec(_gadget);
      } else {
        if (SystemEtc.isPs4NeoMode() || _f) {
          if (_instance != null) _instance.exec(_gadget);
        } else {
          if (_instance != null && (_gadget.update == -1 || (m_frame % GADGET_UPDATE_KIND) == _gadget.update )) _instance.exec(_gadget);
        }
      }
    }
  }

  // タイトルごとに毎フレーム実行する処理
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param SystemData     _systemdata  システムデータ
  // @param bool           _f           強制更新
  // 返り値なし
  function poll(_emu_task, _systemdata, _f = false) {
    if (System.getSpec() != "win") {
      local _control = ::g_emu_task.getStandaloneControl();
      if (SystemEtc.isPs4NeoMode() == false && _control.m_save_osarai_state_data == true) return;
    }

    m_frame++;

    if (m_frame == 1) { init_panel_pre(_emu_task); return }
    if (m_frame == 2) { init_panel(_emu_task); return }

    execGadget();
  }

  // ガジェットパネルを初期化の準備
  // @param EmuTaskWrapper _emu_task    エミュレータ
  function init_panel_pre(_emu_task) {
    if (!m_is_gadget) return;
  }

  // ガジェットパネルを初期化
  // @param EmuTaskWrapper _emu_task    エミュレータ
  function init_panel(_emu_task) {
    if (!m_is_gadget) return;
    if (m_panel_init) return;

    m_panel_init = true;
  }

  // ガジェットインスタンスを追加
  function add_gadget_instance(_instance, _name) {
    m_gadget_instance.append({ instance = _instance, name = _name, gadget = null });
    return _instance;
  }

  // ガジェットパーツをパネルに追加
  function add_parts(_emu_task, _id, _pos, _upd = -1, _layer = null) {
    if (!m_config) return;

    local item, name, mot, pos;

    item = get_item(_id);
    if (!item) { 
      m_is_gadget = false;
      return;
    }

    name = get_layout_name(_id);

    // レイヤーが指定されていない、デモやロゴではない場合マルチスレッド化
    if (System.getSpec() != "nx")
    if (_layer == null)
      if ("setDefaultMultiThread" in Motion && Motion.setDefaultMultiThread) Motion.setDefaultMultiThread(true);

    _layer = _layer ? _layer : m_layer;

    mot = Motion(_layer);

    // マルチスレッド対応の場合、falseに戻しておく
    if (System.getSpec() != "nx")
    if ("setDefaultMultiThread" in Motion && Motion.setDefaultMultiThread) Motion.setDefaultMultiThread(false);

    pos = get_pos(_pos, item.w, item.h);

    if (m_rotate_mode == RotateMode.ROT_L) {
      mot.setAngleDeg(-90);
    }
    if (m_rotate_mode == RotateMode.ROT_R) {
      mot.setAngleDeg(90);
    }

    local data = {
                    id     = _id,
                    name   = name,
                    pos    = _pos,
                    x      = pos.px,
                    y      = pos.py,
                    w      = item.w,
                    h      = item.h,
                    layer  = _layer,
                    motion = mot,
                    chara  = item.chara,
                    anime  = item.anime,
                    attr   = item.attr,
                    update = _upd,
                  };
    m_gadget_data.append(data);

    if (_id != GADGET_PANEL_SCREEN) {   // ※ゲーム画面以外はモーションを設定
      data.layer.smoothing = true;
//      data.layer.registerMotionResource(m_motionRsc.find(m_motionPath));
      _registMotion(data.layer);
      data.motion.setCoord(data.x, data.y);
      data.motion.setZoom(m_scaleW, m_scaleH);
      data.motion.chara   = data.chara;
      data.motion.motion  = data.anime;
      data.motion.visible = true;
      data.motion.opacity = 0;    // 一時的に透明にする
      data.motion.progress(1);
    }
  }

  // 指定ガジェットパーツをパネルから削除
  function del_parts(_n) {
    // 後ほど実装予定
  }


  //
  // ガジェット本体処理
  //

/*
  // ゲームモード設定
  function _set_gamemode(_gadget) {
  }

  function getNowGameMode() {
    // [注意] _set_gamemode()を修正したらこちらも修正すること。または_set_gamemode()でもこれを呼ぶようリファクタリング
    if (g_replay_gmode != null) {
      // リプレイ再生時のみ設定される上記値、が設定されている場合、つまりリプレイ時
      return g_replay_gmode;
    } else {
      // 上記以外の場合、つまり非リプレイ時
      return ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");
    }
  }
*/

  //
  // 現在プレイ中か？
  function isPlaying() {
    local ret = false;  // デフォルトは非プレイ

    if (m_title_ctrl && m_title_ctrl.isPlaying()) {
      ret = true;
    }
 
    return ret;
  }  

  function request_movie(_req) {
  }

  function reset_movie() {
  }

  function movieGadgetOnOff(_f = true) {
  }

  function moviePause(_f = true) {
  }

  // ムービー再生
  function exec_movie() {
    return false;
  }

  function is_vertical_gadget() {
    if (m_preset == GADGET_PRESET_08 || m_preset == GADGET_PRESET_09 || m_preset == GADGET_PRESET_10 || m_preset == GADGET_PRESET_11) return true;
    return false;
  }

  function is_attr(_attr, _name) {
    foreach (name in _attr) {
      if (name == _name) return true;
    }

    return false;
  }

/*
  // ドロップアイテムを設定する
  function setDropItem(_area, _grade) {
    local instance = null
    if (is_vertical_gadget() == false) instance = m_instance_dropitem;
//    else                               instance = m_instance_dropitem_v;
//なぜか縦画面でもできていた
    if (instance != null) instance.setDropItem(_area, _grade);
  }
*/
};
