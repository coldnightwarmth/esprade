//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_challenge_menu()
{
  local menu = ModeChallengeMenu();
  return menu.exec();
}

// --

class ModeChallengeMenu {
  m_repeat_setter = null;
  m_control = null;
  m_layerBase        = null;
  m_motion_menu      = null;
  m_motion_difficult = null;
  m_motion_garra = null;

  m_loop_result = null;
  m_loop_exit = null;

  m_x = null;
  m_y = null;


  m_fighter = null;
  m_side = null;
  m_route = null;

  m_played = null;

  m_difficulty = null;
  m_trainingType = null;

  c_move_anime_frame = 10;
  c_move_wait_count = 5;
  m_count = null;

  c_count_digit_num = 3;

  c_rate_digit_num = 5;
  c_road_digit_num = 3;

  c_height = 8;
  c_width_table  = [3,2,5,5,5,5,6,3];
  c_cursor_table = [0,1,2,3,4,5,6,7];

  c_garra_phase_max = 5;
  c_garra_phase_all = 14;

  c_table_challenge = [
  [
    [ 0, 1, 2, 3,35],
    [ 4, 5, 6, 7,36],
    [12,13,14,15,38],
    [20,21,22,23,40],
    [24,25,26,27,28,29],
    [30,41,42]
  ],[
    [ 0, 1, 2, 3,35],
    [ 8, 9,10,11,37],
    [16,17,18,19,39],
    [20,21,22,23,40],
    [24,25,26,27,28,29],
    [30,41,43]
  ] ];

  c_table_cursor = [
    [[  0,  0,0],[114,  0,0],[228,  0,0],[342,  0,0],[512,  0,1]],
    [[  0,116,0],[114,116,0],[228,116,0],[342,116,0],[512,116,1]],
    [[  0,234,0],[114,234,0],[228,234,0],[342,234,0],[512,234,1]],
    [[  0,350,0],[114,350,0],[228,350,0],[342,350,0],[512,350,1]],
    [[  0,468,0],[114,468,0],[228,468,0],[342,468,0],[456,468,0],[570,468,0]],
    [[ 56,564,1],[284,564,1],[512,564,1]]
  ];

  c_table_icon = [
    [ ["stage1area1", 0,0,[ 0, 0, 4, 4, 8, 8]],["stage1midboss", 1,1,[1,1,5,5, 9, 9]],
      ["stage1area2", 2,2,[ 2, 2, 6, 6,10,10]],["stage1boss"   , 3,3,[3,3,7,7,11,11]],["stage1all",101,0,[ 1, 1, 2, 2, 3, 3]]],

    [ ["stage2area1", 4,0,[ 4, 8, 8, 0, 0, 4]],["stage2midboss", 5,1,[ 5, 9, 9, 1, 1, 5]],
      ["stage2area2", 6,2,[ 6,10,10, 2, 2, 6]],["stage2boss"   , 7,3,[ 7,11,11, 3, 3, 7]],["stage2all",102,0,[ 5, 6,6,4,4,5]]],

    [ ["stage3area1", 8,0,[ 8, 4, 0, 8, 4, 0]],["stage3midboss", 9,1,[ 9, 5, 1, 9, 5, 1]],
      ["stage3area2",10,2,[10, 6, 2,10, 6, 2]],["stage3boss"   ,11,3,[11, 7, 3,11, 7, 3]],["stage3all",103,0,[9,8,7,9,8,7]]],

    [ ["stage4area1",12,0,[12,12,12,12,12,12]],["stage4midboss",13,1,[13,13,13,13,13,13]],
      ["stage4area2",14,2,[14,14,14,14,14,14]],["stage4boss"   ,15,3,[15,15,15,15,15,15]],["stage4all",104,0,[10,10,10,10,10,10]]],

    [ ["stage5aarea1",16,0,[16,16,16,16,16,16]],["stage5aarea2"  ,17,2,[17,17,17,17,17,17]],
      ["stage5aarea3",18,4,[18,18,18,18,18,18]],["stage5amidboss",19,1,[19,19,19,19,19,19]],
      ["stage5barea1",20,5,[20,20,20,20,20,20]],["stage5bboss"   ,21,3,[21,21,21,21,21,21]]],

    [   ["garra",106,0,[12,12,12,12,12,12]], ["stage5all" ,105,0,[11,11,11,11,11,11]],["allstage",100,0,[0,0,0,0,0,0]] ]
  ];

  c_table_stage = [
    [[0,1,2,3,4],[0,2,1,3,4]],
    [[1,2,0,3,4],[1,0,2,3,4]],
    [[2,0,1,3,4],[2,1,0,3,4]]
  ];

  c_table_scene_no = [
    [ 0, 4, 8],[ 1, 5, 9],[ 2, 6,10],[ 3, 7,11],
    [ 4, 8, 0],[ 5, 9, 1],[ 6,10, 2],[ 7,11, 3],
    [ 8, 0, 4],[ 9, 1, 5],[10, 2, 6],[11, 3, 7],
    [ 8, 0, 4],[ 9, 1, 5],[10, 2, 6],[11, 3, 7],
    [ 4, 8, 0],[ 5, 9, 1],[ 6,10, 2],[ 7,11, 3],
    [12,12,12],[13,13,13],[14,14,14],[15,15,15],
    [16,16,16],[17,17,17],[18,18,18],[19,19,19],[20,20,20],[21,21,21],
    [22,22,22],[22,22,22],[22,22,22],[22,22,22],[22,22,22],
    [23,24,25],[24,25,23],[25,23,24],[25,23,24],[24,25,23],
    [26,26,26],[27,27,27],[28,28,28],[28,28,28]
  ];

  c_table_stage_no = [0,1,2,3, 4,5,6,7, 4,5,6,7, 8,9,10,11, 8,9,10,11, 12,13,14,15, 16,17,18,19,20,21,
    22,22,22,22,22, 23,24,24,25,25, 26,27,28,28];

  constructor() {
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    // モーション関連の初期化
    local _motionRsc = Resource();
    local _motionPath = conv_path("motion/title_ui_direct_esp_ac.psb");
    _motionRsc.load(_motionPath);
    while (_motionRsc.loading) wait(0);

    //メニューのレイヤーフォルダーから、スケールドレイヤーで作成します
    m_layerBase = ScaledLayer(util_get_menu_layerFolder());

    m_layerBase.registerMotionResource(_motionRsc.find(_motionPath));
    m_layerBase.registerMotionResource(::g_common_ui_rsc);
    m_layerBase.priority = 0;
    m_layerBase.smoothing = true;

    m_motion_menu = Motion(m_layerBase);
    m_motion_menu.chara = "ac_challenge_menu";
    m_motion_menu.motion = "stand";
    m_motion_menu.visible = true;
    m_motion_menu.progress(1);

    m_motion_difficult = Motion(m_layerBase);
    m_motion_difficult.chara = "ac_challenge_difficult";
    m_motion_difficult.motion = "stand";
    m_motion_difficult.visible = false;
    m_motion_difficult.progress(1);

    m_motion_garra = Motion(m_layerBase);
    m_motion_garra.chara = "ac_challenge_garra";
    m_motion_garra.motion = "stand";
    m_motion_garra.visible = false;
    m_motion_garra.progress(1);

    m_route = ::getItemKey("mode_challenge_menu_route",0);
    m_fighter = ::getItemKey("mode_challenge_menu_fighter",0);
    m_x = ::getItemKey("mode_challenge_menu_x",0);
    m_y = ::getItemKey("mode_challenge_menu_y",0);
    m_difficulty = SDS_DIFFICULTY_10;//難易度なし
    m_trainingType = ::getItemKey("mode_challenge_menum_trainingType",0);
    m_count = 0;

    m_side = ::getItemKey("mode_challenge_menu_side",0);

    m_played = false;

    _update_icon();
    _update_cursor();

    m_repeat_setter = ::g_input.createKeyRepeatSetter((KEY.UP | KEY.DOWN | KEY.LEFT | KEY.RIGHT), FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion_menu.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_difficult.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_garra.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function system_wait() {
    ::util_update_button_motion( m_motion_menu, 2);
    ::util_update_button_motion( m_motion_difficult, 2);
    ::util_update_button_motion( m_motion_garra, 2);
    wait();
  }

  function exec() {
//ダイレクトメニューから呼ばれるとき作られたワイプを閉じます、他では影響なし
    ::g_title_wipe.close();

    m_motion_menu.setVariable("player_playside", 1 + m_side);
    m_motion_difficult.setVariable("player_playside", 1 + m_side);
    m_motion_garra.setVariable("player_playside", 1 + m_side);

    m_loop_result = 0;
    m_loop_exit = false;
    _update_cursor();

    while (m_loop_exit == false) {
      system_wait();
      if (m_count > 0) m_count--;

      if (m_count == 0 && ::g_input.keyPressed(KEY.UP)) {
        if (m_y > 0) {
          m_y--;
          if (m_y == 0) {//機体へ
            m_x = m_fighter;
          } else if (m_y == 1) {//ルートへ
            m_x = m_route;
          } else if (m_y == 6) {//STAGE5へ
            m_x = m_x * 2;
          }
          if (m_x > c_width_table[m_y] - 1) m_x = c_width_table[m_y] - 1;

          if (m_y <= 1)//機体へ
            _update_cursor();
          else
            _cursor_anime();
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.DOWN)) {
        if (m_y < c_height - 1) {
          m_y++;
          if (m_y == 1) {//ルートへ
            m_x = m_route;
          } else if (m_y == 2) {//STAGE1へ
            m_x = m_x * 3;
          } else if (m_y == 7) {//ALLPLAYへ
            m_x = m_x / 2;
          }
          if (m_x > c_width_table[m_y] - 1) m_x = c_width_table[m_y] - 1;

          if (m_y <= 2)//STAGE1へ
            _update_cursor();
          else
            _cursor_anime();
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.LEFT)) {
        if (m_x > 0) {
          m_x--;

          if (m_y == 0) {
            m_fighter = m_x;
            _update_icon();
          } else if (m_y == 1) {//ルート
            m_route = m_x;
            _update_icon();
          }

          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.RIGHT)) {
        if (m_x < c_width_table[m_y] - 1) {
          m_x++;

          if (m_y == 0) {
            m_fighter = m_x;
            _update_icon();
          } else if (m_y == 1) {//ルート
            m_route = m_x;
            _update_icon();
          }

          _cursor_anime();
          ::g_menu_sound.on_move_cursor();
        }
      } else if (m_count == 0 && (::g_input.keyPressed(KEY.L) ||
          (System.getSpec() == "nx" && ::g_input.keyPressed(KEY.L3)) )) {
        m_fighter = (m_fighter + 2) % 3;
        _update_cursor();
        _update_icon();
        ::g_menu_sound.on_move_tab();
      } else if (m_count == 0 && (::g_input.keyPressed(KEY.R) ||
          (System.getSpec() == "nx" && ::g_input.keyPressed(KEY.R3)) )) {
        m_fighter = (m_fighter + 1) % 3;
        _update_cursor();
        _update_icon();
        ::g_menu_sound.on_move_tab();
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.L2)) {
        if (0 < m_route) {
          m_route--;
          _update_cursor();
          _update_icon();
          ::g_menu_sound.on_move_tab();
        }
      } else if (m_count == 0 && ::g_input.keyPressed(KEY.R2)) {
        if (1 > m_route) {
          m_route++;
          _update_cursor();
          _update_icon();
          ::g_menu_sound.on_move_tab();
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        if (m_y > 1) {
//機体別ではなくしました ルートを別にわけました
          local _value = c_table_challenge[m_route][m_y-2][m_x];
          ::g_menu_sound.on_decide();
          local _ret = _exec_difficulty(m_y-2,m_x,_value);
          if (_ret != -1) {
            onDECIDE(_value + _ret,m_difficulty,m_trainingType);
            ::g_emu_task.getStandaloneControl().m_challenge_omakase = false; //通常で開始
            m_played = true;
          }
        }
      } else if (::g_input.keyPressed(KEY.X)) {//おまかせ
// オマカセエリア（ACチャレンジ）
        local _value = m_control.challengeGuiGetOmakaseArea(m_fighter);
        ::g_menu_sound.on_decide();
        onDECIDE(_value,SDS_DIFFICULTY_10,m_trainingType);
        ::g_emu_task.getStandaloneControl().m_challenge_omakase = true; //おまかせで開始
      } else if (::g_input.keyPressed(KEY.Y)) {//プレイサイド
        ::g_menu_sound.on_decide();
        m_side = m_side ? 0 : 1;
        m_motion_menu.setVariable("player_playside", 1 + m_side);
        m_motion_difficult.setVariable("player_playside", 1 + m_side);
        m_motion_garra.setVariable("player_playside", 1 + m_side);
      } else if (::g_input.keyPressed(KEY.START)) {
        ::g_menu_sound.on_decide();
        ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
        local _ret = mode_direct_menu();
        if (_ret > 0) {
          m_loop_result = (1 <= _ret && _ret <= 6) ? MENU_RESULT.NEED_RESET : 2;//ひとまず通常スタイルは全部リセット
          m_control.m_challenge_start = false; //チャレンジ開始時フラグをリセットしておきます
//返り値をセットして、メニューを終了します
          m_loop_exit = true;

//コントローラ割り付けを元に戻します
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(::g_emu_task.getStandaloneControl().m_controller_ids_backup);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();  // IDのみ元に戻す
        }
      }
    }

    ::setItemKey("mode_challenge_menu_route", m_route);
    ::setItemKey("mode_challenge_menu_fighter", m_fighter);
    ::setItemKey("mode_challenge_menu_x", m_x);
    ::setItemKey("mode_challenge_menu_y", m_y);
    ::setItemKey("mode_challenge_menu_side", m_side);

    return m_loop_result;
  }


  function _update_cursor_layer() {
    local _motion_player_cursor = m_motion_menu.getLayerMotion("frame_player");
    if (_motion_player_cursor) _motion_player_cursor.visible = (m_y == 0) ? true : false;

    local _motion_route_cursor = m_motion_menu.getLayerMotion("frame_route");
    if (_motion_route_cursor) _motion_route_cursor.visible = (m_y == 1) ? true : false;

    local _motion = m_motion_menu.getLayerMotion("frame_cursor");
    if (_motion) _motion.visible = (m_y <= 1) ? false : true;

    m_motion_menu.setVariable("button_caption" ,(m_y == 0) ? 1 : ((m_y == 1) ? 2 : 0));
  }

  function _cursor_anime() {
    _update_cursor_layer();

    m_count = c_move_wait_count;
    m_motion_menu.animateVariable("ac_cursor_pos", m_y, c_move_anime_frame);

    if (m_y == 0) {
      m_motion_menu.animateVariable("ac_player",m_x,c_move_anime_frame);
    } else if (m_y == 1) {
      m_motion_menu.animateVariable("stage_route",m_x,c_move_anime_frame);
    } else {
      m_motion_menu.animateVariable("frame_size"    ,c_table_cursor[m_y-2][m_x][2],c_move_anime_frame);
      m_motion_menu.animateVariable("ac_frame_pos_x",c_table_cursor[m_y-2][m_x][0],c_move_anime_frame);
      m_motion_menu.animateVariable("ac_frame_pos_y",c_table_cursor[m_y-2][m_x][1],c_move_anime_frame);
    }
  }

  function _update_cursor() {
    _update_cursor_layer();

//アニメの停止
    m_motion_menu.stopAnime();
    m_motion_menu.setVariable("ac_cursor_pos", m_y);

    m_motion_menu.setVariable("ac_player",m_fighter);
    m_motion_menu.setVariable("stage_route",m_route);

    if (m_y <= 1) {
    } else {
      m_motion_menu.setVariable("frame_size"    ,c_table_cursor[m_y-2][m_x][2]);
      m_motion_menu.setVariable("ac_frame_pos_x",c_table_cursor[m_y-2][m_x][0]);
      m_motion_menu.setVariable("ac_frame_pos_y",c_table_cursor[m_y-2][m_x][1]);
    }
  }


  function _update_icon() {
    for (local i=0;i<c_height-2;i++) {
      for (local j=0;j<c_width_table[i+2];j++) {
        local _motion = m_motion_menu.getLayerMotion(c_table_icon[i][j][0]);
        if (_motion) _update_icon_sub(_motion, i, j);
      }
    }

    for (local i=0;i<5;i++) {
      local _motion = m_motion_menu.getLayerMotion(format("stage%1d_subtitle",i+1));
      if (_motion) _motion.setVariable("stage_subtitle",c_table_stage[m_fighter][m_route][i]);
    }
  }

  function _update_icon_sub(_motion, i, j) {
    local _ret = 0;
    if (c_table_icon[i][j][1] < 100) {
      _motion.setVariable("ac_challenge_area",c_table_icon[i][j][3][m_fighter * 2 + m_route]);
      _motion.setVariable("scene_no",c_table_icon[i][j][2]);
    } else {
      _ret = 1;
      _motion.setVariable("ac_challenge_area_long",c_table_icon[i][j][3][m_fighter * 2 + m_route]);
    }

//情報取得してクリア状況の表示
    local _grade = 3;
    if (c_table_challenge[m_route][i][j] == AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1) {
      local _gr = array(6);
      for(local _garra=0;_garra<6;_garra++) {
        _gr[_garra] = m_control.challengeGuiGetClearGrade(AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1
                         + (_garra == c_garra_phase_max ? c_garra_phase_all : _garra), m_fighter);
        if (_gr[_garra] == 4) _grade = 0;
        else if (_gr[_garra] < _grade) _grade = _gr[_garra];
      }
      if (_grade == 0 && (_gr[0] != 0 || _gr[1] != 0 || _gr[2] != 0 || _gr[3] != 0 || _gr[4] != 0 || _gr[5] != 0)) _grade = 4;
    } else {
       _grade = m_control.challengeGuiGetClearGrade(c_table_challenge[m_route][i][j],m_fighter);
    }
    _motion.setVariable("ac_grade",_grade);

//アンロック状況
    local _unlock = m_control.challengeGuiGetIsUnlocked(c_table_challenge[m_route][i][j],m_fighter);
    _motion.setVariable("lock_status",_unlock ? 0 : 1);

    return _ret;
  }


  function _update_count(_format, _value , _digit_num) {
    local _array = ::g_emu_task.splitNumArrayColor2(_value, _digit_num);
    for (local i=0;i < _digit_num;i++) {
      local _motion = m_motion_difficult.getLayerMotion(format(_format,(_digit_num == 2) ? 1 - i : i));
      if (_motion) _motion.setVariable("num",_array[i]);

      _motion = m_motion_garra.getLayerMotion(format(_format,(_digit_num == 2) ? 1 - i : i));
      if (_motion) _motion.setVariable("num",_array[i]);
    }
  }


  function _update_info(_challengeSelectNum,_fighter) {
    local _gold = m_control.challengeGuiGetGoldCount(_challengeSelectNum , _fighter);
    _update_count("gold_award_num%1d"  , _gold  , c_count_digit_num);
    local _silver = m_control.challengeGuiGetSilverCount(_challengeSelectNum , _fighter);
    _update_count("silver_award_num%1d", _silver, c_count_digit_num);
    local _bronze = m_control.challengeGuiGetBronzeCount(_challengeSelectNum , _fighter);
    _update_count("bronze_award_num%1d", _bronze, c_count_digit_num);

// 最小リトライ数
    local _retry = m_control.challengeGuiGetMinRetryCount(_challengeSelectNum , _fighter);
    if (_retry == AC_CHALLENGE_R_MIN_BOMB_RETRY_INIT) {
      local _motion = m_motion_difficult.getLayerMotion("training_count_0");
      if (_motion) _motion.setVariable("num",12);
      _motion = m_motion_difficult.getLayerMotion("training_count_1");
      if (_motion) _motion.setVariable("num",12);
      _motion = m_motion_garra.getLayerMotion("training_count_0");
      if (_motion) _motion.setVariable("num",12);
      _motion = m_motion_garra.getLayerMotion("training_count_1");
      if (_motion) _motion.setVariable("num",12);
    } else {
      if (_retry > 99) _retry = 99;
      _update_count("training_count_%1d", _retry, 2);
    }
}

//返り値として、ガラの補正
  function _exec_difficulty( i, j,_challengeSelectNum) {
    local _is_garra = false;
    if (_challengeSelectNum == AC_CHALLENGE_30_R1_STAGE5_LASTBOSS_1) {
      m_motion_garra.visible = true;
      _is_garra = true;
    } else {
      m_motion_difficult.visible = true;
    }

// ハイスコア
    printf("hiscore = %d retry_score = %d sparta_scre = %d\n",
      m_control.challengeGuiGetHiscore(_challengeSelectNum, m_fighter),
      m_control.challengeGuiGetHiscoreRetry(_challengeSelectNum, m_fighter),
      m_control.challengeGuiGetHiscoreSparta(_challengeSelectNum, m_fighter));

//アイコンの変数更新
    m_motion_difficult.setVariable("ac_scene_no",c_table_scene_no[_challengeSelectNum][m_fighter]);
    m_motion_difficult.setVariable("stage_no",c_table_stage_no[_challengeSelectNum]);
    m_motion_difficult.setVariable("player_type",m_fighter);

    m_motion_garra.setVariable("ac_scene_no",c_table_scene_no[_challengeSelectNum][m_fighter]);
    m_motion_garra.setVariable("stage_no",c_table_stage_no[_challengeSelectNum]);
    m_motion_garra.setVariable("player_type",m_fighter);

    local _loop_exit = false;
    local _ret = 0;
    local _cursor = 1;//難易度なし
    if (_is_garra) {
      _cursor = getItemKey("mode_challenge_menum_garra_cursor",0);
      _ret = getItemKey("mode_challenge_menum_garra_phase",0);

      _update_info(_challengeSelectNum + (_ret == c_garra_phase_max ? c_garra_phase_all : _ret) , m_fighter);
    } else {
      _update_info(_challengeSelectNum, m_fighter);
    }
    m_difficulty = SDS_DIFFICULTY_10;


    while (_loop_exit == false) {
      m_motion_difficult.setVariable("training_type",m_trainingType);

      m_motion_garra.setVariable("training_type",m_trainingType);
      m_motion_garra.setVariable("garra_cursor",_cursor);
      m_motion_garra.setVariable("garra_phase",_ret);

      system_wait();

      if (_is_garra && ::g_input.keyPressed(KEY.UP)) {
        _cursor = 0;
        m_motion_garra.setVariable("garra_cursor",_cursor);
      } else if (_is_garra && ::g_input.keyPressed(KEY.DOWN)) {
        _cursor = 1;
        m_motion_garra.setVariable("garra_cursor",_cursor);
      } else if (::g_input.keyPressed(KEY.LEFT)) {
        if (_cursor == 0) {
          if (_ret > 0) {
            _ret--;
            ::g_menu_sound.on_move_cursor();
            _update_info(_challengeSelectNum + (_ret == c_garra_phase_max ? c_garra_phase_all : _ret) , m_fighter);
          }
        } else {
          if (m_trainingType > 0) {
            m_trainingType = 0;
            ::g_menu_sound.on_move_cursor();
          }
        }
      } else if (::g_input.keyPressed(KEY.RIGHT)) {
        if (_cursor == 0) {
          if (_ret < c_garra_phase_max) {
            _ret++;
            ::g_menu_sound.on_move_cursor();
            _update_info(_challengeSelectNum + (_ret == c_garra_phase_max ? c_garra_phase_all : _ret) , m_fighter);
          }
        } else {
          if (m_trainingType < 1) {
            m_trainingType = 1;
            ::g_menu_sound.on_move_cursor();
          }
        }
      } else if (::g_input.keyPressed(KEY.A)) {
        _loop_exit = true;
        setItemKey("mode_challenge_menum_trainingType", m_trainingType);

        setItemKey("mode_challenge_menum_garra_cursor", _cursor);
        setItemKey("mode_challenge_menum_garra_phase", _ret);

        ::g_menu_sound.on_decide();
      } else if (::g_input.keyPressed(KEY.B)) {
        _loop_exit = true;
        _ret = -1;
        ::g_menu_sound.on_back();
      }
    }
    m_motion_difficult.visible = false;
    m_motion_garra.visible = false;

    if (_ret == c_garra_phase_max) _ret = c_garra_phase_all;

    return _ret;
  }


  function onDECIDE(_value,_difficulty = SDS_DIFFICULTY_10,_trainingType = 0) {
    if (_value > AC_CHALLENGE_R_NUM - 1) _value = AC_CHALLENGE_R_NUM - 1; // 43  通しプレイ

//チャレンジ開始時おさらいと共通の初期化処理、すでに行われているはずだが、念のため
    m_control.StartUpToOsaraiStyle();
    m_control.loadStateAcChallenge(_value, m_fighter, m_side);

//返り値をセットして、メニューを終了します
    m_loop_result = MENU_RESULT.START;
    m_loop_exit = true;
//ACチャレンジ フロー開始します
    m_control.startAcChallengeFlowByMenu(_value,m_fighter,_difficulty,_trainingType, m_side, m_route);
    m_control.m_challenge_start = false; //チャレンジ開始時

//押されているボタンをエミュに反映させないようにします
    for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
      ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
    }

//コントローラ割り付け
    local data = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_current_data();
    foreach (i, ID in data["_01_IDs"]) {
      if (i == m_side) data["_01_IDs"][i] = 0;
        else           data["_01_IDs"][i] = -1;
    }
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();  // IDのみ元に戻す
  }
};


