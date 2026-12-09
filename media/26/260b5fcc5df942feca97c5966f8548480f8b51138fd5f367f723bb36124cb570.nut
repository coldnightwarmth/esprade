
// いろりの部屋ミッション
//  ・フロー制御（開始～クリア）

const DIFFICULTY_NORMAL = 1;
const DIFFICULTY_SUPER_EASY = 4;

// ミッション ========================================================

//おさらい開始前の準備
  function TitleStandAloneControl::StartUpToRoomStyle() {
//縦画面から横画面への変更
    if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode() != RotateMode.NONE) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_rot_mode(RotateMode.NONE);
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_preset_no(0);
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(); // 反映
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x(::setting_screen_get_default_size_x_manual());
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y(::setting_screen_get_default_size_y_manual());
//理由はまったくわからないが、二回必要
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(); // 反映
//横ガジェットへ変更します
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_preset( 0 );
      if (::g_title_gadget) {
        ::g_title_gadget.buildGadget(0);
        ::g_title_gadget.onoffGadget();
      }
    }

    local _gamemode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
    if (GameMode.PREMIUM != _gamemode) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.PREMIUM );
      pause_main_gamemode_set_preset(GameMode.PREMIUM);//bgmはここで設定される
//セッティングのエミュ反映
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).update_system();
//リセットでROM切り替え
      ::reset_emulator(null);
    }
//ガジェットの再表示
    if (null != g_title_gadget) {
      local _value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset();
      ::g_title_gadget.buildGadget(_value,true);
      ::g_title_gadget.onoffGadget();
    }

// リプレイ記録停止
    if (::g_emu_task.replayMode == "record") ::stop_replay();
    ::g_emu_task.getStandaloneControl().m_is_ranking_regist = false;
    g_state_quick_loaded = true;//ランキング登録不可のフラグセットします
  }


// フロー開始 _idx (1-100) _fighter (0-3) _support(0-4)
  function TitleStandAloneControl::startRoomMissionFlowByMenu( _idx, _fighter, _support) {
    printf("start : mission\n");
    // トロフィー
    trophy_TrophyUnlock("MEDAL_IRORI_ROOM_START");

    local _pl = _fighter;
    if (_pl >= 4) _pl = 0;

    //ミッションidx
    m_RoomMissionIdx = _idx;
    m_RoomMissionFighterType = _pl; // 0-3
    m_RoomMissionSupport = _support;


//難易度の設定、リセットしてROMを書き換えます
    updateAttributesAtStartRoomMissionBeforeReset();
    ::reset_emulator("hot_reset");

//ステートロード、生読み込みなのでアトリビュートはありません
    loadStateRoomMission(m_RoomMissionIdx);

//loadStateRoomMission でオートバリアのアトリビュートがOFFになったのをONにしなおします
    updateAttributesAtStartRoomMission();

    // style等
    // [補足] 直前のloadでstyleが0になっているのでここでstyle設定しなおす
    // TODO 一段落したらリファクタリングする。おさらい参考のこと
    setupRoomMissionFlow();

//スコアのクリア
    startFlowClearScoreRam();

//EXRAMにミッション情報の書き込み
    setupMissionExram();

//出撃回数＋１ リスタートでも増やします
    roomGuiIncreaseMissionPlayed( m_RoomMissionIdx, m_RoomMissionFighterType);

    // トロフィー
    if (roomGuiGetAllMissionPlayed()) trophy_TrophyUnlock("MEDAL_IRORI_ROOM_ALL_AREA");

    m_room_success = false;
    m_room_failure = false;
  }





//ダイナミックトレーニングで呼ばれている、無敵のため？
  function TitleStandAloneControl::setupRoomMissionFlow() {
    // [注意] ダイナミックトレーニング（ACチャレンジ内）と共用
    // style
    //          [補足] loadStateOsarai()後に必須。attributeがロードステートで上書きされるので。
    ::g_emu_task.setAttribute("x-style", STYLE_3_ROOM);
    // 無敵
    doInvincibleForTraining();
  }




  // クリア判定
  // ACチャレンジ開始時と、 sceneDetail または branch が変化するごとに呼ばれる
  function TitleStandAloneControl::checkRoomMissionClear() {
    if (!isRoomMissionStyle()) return;

printf("clear : room mission\n");

    // 成績セーブ
//    saveRoomMissionRecordAtClear(m_acChallengeIdx, m_acChallengeFighterType);

    playSeMissionClear(); // 新規ジングル演奏 いろりの部屋 ※grep用に、←のキーワードで統一します

//チャレンジポーズメニュー要求
    m_title_need_pause = true;
    m_room_success = true;
  }
  function TitleStandAloneControl::checkRoomMissionFail() {
    if (!isRoomMissionStyle()) return;

    m_title_need_pause = true;
    m_room_failure = true;

    playVoiceScene_missionLose(); // ボイス
  }

//クリア時の報酬取得
  function TitleStandAloneControl::FuncRoomMissionClear() {
//成功回数＋１
    roomGuiIncreaseMissionClear( m_RoomMissionIdx, m_RoomMissionFighterType);
    roomGuiIncreaseMissionSkill( m_RoomMissionIdx, m_RoomMissionFighterType);

//攻略成績
    if (getMissionSupportType(m_RoomMissionIdx) == SPT_SELECT)
      roomGuiSetMissionStarSupport( m_RoomMissionIdx, m_RoomMissionFighterType, m_RoomMissionSupport);
    else
      roomGuiSetMissionStarSupport( m_RoomMissionIdx, m_RoomMissionFighterType, 4);

    local _chara = getNowMissionFighter();
    local _v = roomGuiGetCharaEXP(_chara);

    local _gain = getMissionGainMoneyClear( m_RoomMissionIdx, m_RoomMissionSupport);

    playVoiceScene_missionWin(_gain) // ボイス

    roomGuiSetCharaEXP(_chara,(_v + _gain > 9999999) ? 9999999 : _v + _gain);

    roomGuiSetJudgeMoney(roomGuiGetJudgeMoney() + _gain);

    local _add_ticket = getMissionGainTicket();
//JUDGE_MONEY追加によってチケット数決定
    roomGuiSetGachaTicket(this.roomGuiGetGachaTicket() + _add_ticket);

    return _add_ticket;
  }
//失敗時
  function TitleStandAloneControl::FuncRoomMissionFail() {
//失敗回数
    roomGuiIncreaseMissionFail( m_RoomMissionIdx, m_RoomMissionFighterType);
    roomGuiDecreaseMissionSkill( m_RoomMissionIdx, m_RoomMissionFighterType);
  }

  function TitleStandAloneControl::getNowMissionNumber() {
    return m_RoomMissionIdx;
  }
  function TitleStandAloneControl::setNowMissionFighter(_fighter) {
    m_RoomMissionFighterType = _fighter;
  }
  function TitleStandAloneControl::getNowMissionFighter() {
    return m_RoomMissionFighterType;
  }
  function TitleStandAloneControl::getNowMissionSupport() {
    return m_RoomMissionSupport;
  }

//同じミッションの繰り返し
  function TitleStandAloneControl::startRoomMissionRepeat() {
    local _num = ::g_emu_task.getStandaloneControl().getNowMissionNumber();
    local _fighter = ::g_emu_task.getStandaloneControl().getNowMissionFighter();
    local _support = ::g_emu_task.getStandaloneControl().getNowMissionSupport();

    ::g_emu_task.getStandaloneControl().startRoomMissionFlowByMenu( _num, _fighter, _support);
  }

/*
const ROOM_MISSION_COUNT_NOVICE = 1;
const ROOM_MISSION_COUNT_STORY = 28;
const ROOM_MISSION_COUNT_SCORE = 1;
const ROOM_MISSION_COUNT_ARRANGE = 2;
const ROOM_MISSION_COUNT_CHALLENGE = 1;
const ROOM_MISSION_COUNT_TOTAL = 33;

//同じミッションの繰り返し
  function TitleStandAloneControl::startRoomMissionNext() {
    local _num = ::g_emu_task.getStandaloneControl().getNowMissionNumber();
    local _fighter = ::g_emu_task.getStandaloneControl().getNowMissionFighter();
    local _support = ::g_emu_task.getStandaloneControl().getNowMissionSupport();

    ::g_emu_task.getStandaloneControl().startRoomMissionFlowByMenu( _num, _fighter, _support);
  }
*/

  // ロードステート
  function TitleStandAloneControl::loadStateRoomMission(_value) {
    local _isPaused = ::g_emu_task.pause; // 呼び出し元でpauseされていなかった場合のみ、pause設定と解除を行う
    if (!_isPaused) ::g_emu_task.pause = true;
    ::g_emu_task.visible = false;

//ロードはフローの一部として組み込まれ、機体は先にセットされています
//printf("_value = %d filename = %s\n",_value,getMissionStateFileName(_value));
    setup_emulator_statedata_rawimage( "state/" + getMissionStateFileName(_value));

//各セッティング内容をアーケード+のデフォルトへ
    local path = conv_path( CONFIG_TITLE_SETTING_GAME_PATH );
    local m_param = ::util_load_config(path).param;

//BGMはアーケード固定になります
local layout = ["bgmMode",
			"DemoSound",	// DIP	※スコアタのレギュレーションに関係しないもの
			"ContinuePlay",	// DIP	※スコアタのレギュレーションに関係しないもの
			"ABFullAuto",
			"Difficulty",	// DIP	※スコアタのレギュレーションに関係するもの
			"InitPlayer",	// DIP	※スコアタのレギュレーションに関係するもの
			"ExtendPlay",	// DIP	※スコアタのレギュレーションに関係するもの

			"Collision",			// 当たり判定の縮小
			"StageSelIiz",
			"Alice",				// 新グラフィックONも含みます（テストをシンプルにするため）
			"RateCounter",

			"Voice2019",
			"SkipWarning",
			"StageABC123fix",
			"DetailAlice",

			"soundLPF",	// OTHER SETTING アーケード基板サウンド再現

			"AutoBarrier",	// MODE DETAIL オートバリア機能
			"YenMax",		// MODE DETAIL 円MAXの設定
			"RouteSelect",	// MODE DETAIL ルート選択
			"EndingSkip",	  // OTHER SETTING エンディングのスキップ設定
			"SelectTime",	  // OTHER SETTING プレイヤーセレクト時の制限時間
			"SystemVoice",	// OTHER SETTING Ψセット システムボイス設定
];
    foreach (id in layout) {
      local item = m_param[ id ];
      if ("attrName" in item) {
        local name = item["attrName"];

        local index_default = item.subitem.index;
        if ("default_setting" in item) index_default = item.default_setting[2];

        ::g_emu_task.setAttribute(name , index_default);
      }
    }

    ::g_emu_task.setAttribute("x-overdrive" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("OverDrive"));

//追加で設定されるセッティング
    ::g_emu_task.setAttribute("x-bossfrmchg", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("BossFormChg"));
    ::g_emu_task.setAttribute("x-plcllsn"   , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("DispPlayerCollision"));
    ::g_emu_task.setAttribute("x-voice2019vol",::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("Voice2019Vol"));

//セッティングサウンド内容の反映
    ::g_emu_task.setAttribute("s-bgm_vol", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM"));
    ::g_emu_task.setAttribute("s-se_vol" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE"));
    ::g_emu_task.setAttribute("s-sound_eq5", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_0());
    ::g_emu_task.setAttribute("s-sound_eq4", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_1());
    ::g_emu_task.setAttribute("s-sound_eq3", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_2());
    ::g_emu_task.setAttribute("s-sound_eq2", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_3());
    ::g_emu_task.setAttribute("s-sound_eq1", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_4());

    ::g_emu_task.visible = true;
    if (!_isPaused) ::g_emu_task.pause = false;
  }


  function TitleStandAloneControl::isRoomMissionStyle() {
    local _style = getStyle();
    if (_style == STYLE_3_ROOM) return true;
    return false;
  }










