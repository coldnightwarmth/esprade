
// いろりの部屋
//  ミッション
//   各種テーブル
// ※軸は内部ID(missionId) ※画面上の番号とは別

/*
テスト方法メモ
  ミッションIDを変更してテストする場合
    以下を書けばよい。コミットはしないこと
      title_mode_room.nut 511
        (既存コード)local _value = _ret["mission"];
        (既存コード)local _support = _ret["support"];
          _value = ROOM_MISSION_ARRANGE_01; // 追加
*/

// function TitleStandAloneControl::getMissionTable(_missionId) {
//    ↑ title_standalone_mission_tabl2.nut に自動生成するようにしました

// 表示用 カテゴリ ※見た目のみに影響
function TitleStandAloneControl::getMissionCategory(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[0];
}
// 表示用 番号 ※見た目のみに影響
function TitleStandAloneControl::getMissionDispNum(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[1];
}
// 勝利条件
function TitleStandAloneControl::getMissionWinCondition(_missionId) {
  local _a = getMissionTable(_missionId);
  switch (getNowMissionFighter()) {
  case FIGHTER_TYPE_YUUSUKE:  return _a[2]; break;
  case FIGHTER_TYPE_JB:       return _a[3]; break;
  case FIGHTER_TYPE_IRORI:    return _a[4]; break;
  case FIGHTER_TYPE_ALICE:    return _a[5]; break;
  default:                    return _a[2]; break;
  }
}
// 敗北条件
function TitleStandAloneControl::getMissionLoseCondition(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[6];
}
// サポートタイプ
function TitleStandAloneControl::getMissionSupportType(_missionId) {
  local _a = getMissionTable(_missionId);

  local _spt = _a[7]

  // ボイス どSプレイ
  // コメントアウトします。ここでは「GUIで NOT_C を選んだか」は検知できないので。
//  playVoiceScene_titleCall_doesu(_spt);

  return _spt;
}
// 勝利スクロール値
function TitleStandAloneControl::getMissionScroll(_missionId) {
  local _a = getMissionTable(_missionId);
  switch (getNowMissionFighter()) {
  case FIGHTER_TYPE_YUUSUKE:  return _a[8]; break;
  case FIGHTER_TYPE_JB:       return _a[9]; break;
  case FIGHTER_TYPE_IRORI:    return _a[10]; break;
  case FIGHTER_TYPE_ALICE:    return _a[11]; break;
  default:                    return _a[8]; break;
  }
}
// 報酬加算値
function TitleStandAloneControl::getMissionRewardAdd(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[12];
}
// ボツ 報酬ノーミス乗算値パーセント
function TitleStandAloneControl::getMissionRewardNomissPercent(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[13];
}
// 報酬サポート乗算値パーセント
function TitleStandAloneControl::getMissionRewardSupportPercent(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[14];
}
// 紐付くACチャレンジIDX
function TitleStandAloneControl::getMissionAcChallengeIdx(_missionId) {
  local _a = getMissionTable(_missionId);
  return _a[15];
}
// ステートファイル名 base
function TitleStandAloneControl::getMissionStateBaseFileName(_missionId) {
  local _a = getMissionTable(_missionId);
  // 更新漏れ防止のため関数に切り出して見やすくしておく
  switch (getNowMissionFighter()) {
  case FIGHTER_TYPE_YUUSUKE:  return _a[16]; break;
  case FIGHTER_TYPE_JB:       return _a[17]; break;
  case FIGHTER_TYPE_IRORI:    return _a[18]; break;
  case FIGHTER_TYPE_ALICE:    return _a[19]; break;
  default:                    return _a[16]; break;
  }
}
// ステートファイル名
function TitleStandAloneControl::getMissionStateFileName(_missionId) {
  local _filename = format(getMissionStateBaseFileName(_missionId), getNowMissionFighter());
  winPrintf("getMissionStateFileName() : missonId[%d] filename[%s]\n", _missionId, _filename);
  return _filename;
}


// デバッグ
function TitleStandAloneControl::dispDebugInfoDetail_mission() {
////ひとまずreturnします。テスト時に困るほど重たいことがあるので
//return;
  local _missionId = g_emu_task.getRamValue(32, EXRAM_MISSION_ID);

//  // test
//  _missionId = ROOM_MISSION_NOVICE_01;

  if (!_missionId) return;
  winPrintf("EXRAM_MISSION_ID %d\n", _missionId);
  winPrintf("getMissionCategory [%d]\n", getMissionCategory(_missionId));
  winPrintf("getMissionDispNum [%d]\n", getMissionDispNum(_missionId));
  winPrintf("getMissionWinCondition [%d]\n", getMissionWinCondition(_missionId));
  winPrintf("getMissionLoseCondition [%d]\n", getMissionLoseCondition(_missionId));
  winPrintf("getMissionSupportType [%d]\n", getMissionSupportType(_missionId));
  winPrintf("getMissionScroll [%d]\n", getMissionScroll(_missionId));
  winPrintf("getMissionRewardAdd [%d]\n", getMissionRewardAdd(_missionId));
  winPrintf("getMissionRewardNomissPercent [%d]\n", getMissionRewardNomissPercent(_missionId));
  winPrintf("getMissionRewardSupportPercent [%d]\n", getMissionRewardSupportPercent(_missionId));
  winPrintf("getMissionAcChallengeIdx [%d]\n", getMissionAcChallengeIdx(_missionId));
  winPrintf("getMissionStateFileName [%s]\n", getMissionStateFileName(_missionId));

  if (g_emu_task.getRamValue(32, EXRAM_MISSION_WIN_EVENT_STATUS) != EXRAM_EVENT_STATUS_OFF) {
    winPrintf("◆WIN ! y[%d]◆\n", getScrollY());
    // 本来の検知処理でも参照するので、
      // OFF以外、にする
      // ここでは更新しない
  }
  if (g_emu_task.getRamValue(32, EXRAM_MISSION_LOSE_EVENT_STATUS) != EXRAM_EVENT_STATUS_OFF) {
    winPrintf("◆LOSE...◆\n");
    // 本来の検知処理でも参照するので、
      // OFF以外、にする
      // ここでは更新しない
  }
}

// EXRAM mission用
function TitleStandAloneControl::setupMissionExram() {
// emu側のエリアクリア判定用
  g_emu_task.setRamValue(32, EXRAM_MISSION_ID, m_RoomMissionIdx);

  local _spt = getMissionSupportType(m_RoomMissionIdx);
  if (_spt == SPT_SELECT) {
    // メニューで選んだ値（easy, pet, none, c_not）
    _spt = m_RoomMissionSupport;
  }
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_TYPE, _spt);

  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_A_SHOT_PERCENT, getMissionSupportPower(ROOM_PET_SUPPORT_A) );
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_B_SHOT_PERCENT, getMissionSupportPower(ROOM_PET_SUPPORT_B) );
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_C_SHOT_PERCENT, getMissionSupportPower(ROOM_PET_SUPPORT_C_P) );
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_C_SHOT_RECOVER_TIME,  getMissionSupportPower(ROOM_PET_SUPPORT_C_RT) );
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_C_SHOT_RECOVER_SPEED, getMissionSupportPower(ROOM_PET_SUPPORT_C_RS) );
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_COLLISION_PERCENT, getMissionSupportPower(ROOM_PET_SUPPORT_COL) );

//クリア変動による速度
  g_emu_task.setRamValue(32, EXRAM_MISSION_SUPPORT_BULLET_SPEED_ADD, getMissionSupportBulletSpeed(m_RoomMissionIdx));

// 敗北条件
  if (getMissionLoseCondition(m_RoomMissionIdx) == MLC_ELAPSED_10SEC_OR_MISS)
    ::g_emu_task.setRamValue(32, EXRAM_MISSION_TIME_UP_MAIN_LOOP_COUNT, ::g_emu_task.getRamValue(32,EXRAM_MAIN_LOOP_COUNT_FROM_BOOT) + (60*10));
  if (getMissionLoseCondition(m_RoomMissionIdx) == MLC_ELAPSED_25SEC_OR_MISS)
    ::g_emu_task.setRamValue(32, EXRAM_MISSION_TIME_UP_MAIN_LOOP_COUNT, ::g_emu_task.getRamValue(32,EXRAM_MAIN_LOOP_COUNT_FROM_BOOT) + (60*25));

//取得円アイテムのクリア
    g_emu_task.setRamValue(32, EXRAM_YEN_GET_COUNT_STAGE,0);
    g_emu_task.setRamValue(32, EXRAM_YEN_GET_COUNT_ALL,0);

//ボスアリス
    g_emu_task.setRamValue(32, EXRAM_BOSS_ALICE_IS_FIRST_END_FOR_ROOM,0);

//自機アリス開放
    g_emu_task.setRamValue(32, EXRAM_ALICEP_IS_UNLOCKED, 1);

//アレスでバリアで楽に稼げすぎ問題の対策 バリア持ち越し ストーリーミッションのみ fighterとsptごとの16組み合わせについて保存と復帰 バグ304
    {
      local _s = getMissionSupportType(m_RoomMissionIdx);
      if (_s == SPT_SELECT) {
        _s = m_RoomMissionSupport;  // メニューで選んだ値（easy, pet, none, c_not）
        local _b = readRoomBarrier(getNowMissionFighter(), _s);
        g_emu_task.setRamValue(16, 0x102750, _b);
      } else if (_s == SPT_ARRANGE_SPEED) {
        g_emu_task.setRamValue(16, 0x102750, 4000 * 25 / 100);  // スピードアレンジ バリア25%。100%は簡単すぎた（検証結果参照）。
      }
    }

// IZUNA開幕青弾を、2種類の攻撃のランダムにする バグ#328
/*
      // 自機を無理やり1フレランダムで動かす → 廃止。ぴくっと自機が動くのが違和感
      g_emu_task.setRamValue(32, EXRAM_ACC_MISSION_FORCE_INPUT, 1 + (rand() % (8+1)));  // レバー8方向とニュートラル、の9パターンの乱数
*/
    // 乱数カウンタrndcntを強制更新 ※全ミッションに影響
    g_emu_task.setRamValue(32, EXRAM_ACC_MISSION_FORCE_RANDOM, 0x100 + (rand() % 256));  // 上位bitは乱数使用フラグ。ひとまずbit8を立てておく。参照側は32bit全体が非0であればフラグとみなしている
}

//バリア保存 ミッションクリア時
function TitleStandAloneControl::updateRoomBarrier() {
  local _fighter = getNowMissionFighter();
  local _spt = getMissionSupportType(m_RoomMissionIdx);
  local _b = g_emu_task.getRamValue(16, 0x102750);
  if (_spt == SPT_SELECT) {
    _spt = m_RoomMissionSupport;  // メニューで選んだ値（easy, pet, none, c_not）
    writeRoomBarrier(_fighter, _spt, _b);  
  }
}
//バリア復帰用
function TitleStandAloneControl::readRoomBarrier(_fighter, _spt) {
  if (m_roomBarrier == null) {
    // 初期化
    m_roomBarrier = array(4 * 4, 4000);  // 4キャラ、4サポート ※SPT_SELECTのミッションのみ対象
  }
  local _idx = (_fighter * 4 + _spt) % 16;
  local _b = m_roomBarrier[_idx];
  winPrintf("r m_roomBarrier %d %d : %d\n", _fighter, _spt, _b);
  return _b;
}
//バリア保存用
function TitleStandAloneControl::writeRoomBarrier(_fighter, _spt, _b) {
  if (m_roomBarrier == null) {
    // 初期化
    m_roomBarrier = array(4 * 4, 4000);  // 4キャラ、4サポート ※SPT_SELECTのミッションのみ対象
  }
  local _idx = (_fighter * 4 + _spt) % 16;
  m_roomBarrier[_idx] = _b;
  winPrintf("w m_roomBarrier %d %d : %d\n", _fighter, _spt, _b);
}


//ミッションの設定難易度がEASYかどうか？
function TitleStandAloneControl::isSuperEasyRoomMission() {
  local _support_type = getMissionSupportType(m_RoomMissionIdx);
  if (_support_type == SPT_EASY
      || (_support_type == SPT_SELECT && m_RoomMissionSupport == SPT_EASY)
      || _support_type == SPT_B_AUTO_EASY
      || _support_type == SPT_AB_NOT_EASY
      || _support_type == SPT_AB_FULL_AUTO_EASY)
    return true;
  else
    return false;
}

// リセット前に難易度アトリビュートをセットします
function TitleStandAloneControl::updateAttributesAtStartRoomMissionBeforeReset() {
  local _support_type = getMissionSupportType(m_RoomMissionIdx);
  if (isSuperEasyRoomMission()) {
    ::g_emu_task.setAttribute("x-difficulty", DIFFICULTY_SUPER_EASY);
  } else {
    ::g_emu_task.setAttribute("x-difficulty", DIFFICULTY_NORMAL);
  }
}

// アトリビュートをセットします
// サポートに応じてオートバリアなどのアトリビュートを切り替えます
function TitleStandAloneControl::updateAttributesAtStartRoomMission() {
  local _support_type = getMissionSupportType(m_RoomMissionIdx);
  if (isSuperEasyRoomMission()) {
      // ..\config\title_setting_game_item.inc 46
      // SUPEREASY準拠
    ::g_emu_task.setAttribute("x-difficulty", DIFFICULTY_SUPER_EASY);
    ::g_emu_task.setAttribute("x-extend", 2);
    ::g_emu_task.setAttribute("x-autobarrier", 1);
    // collisionは設定しません。emu側でペットを元に設定します
    ::g_emu_task.setAttribute("x-yenmax", 1);
    if (_support_type == SPT_AB_NOT_EASY) {
      // チュートリアル C最大タメ バリア発動は手動Cでのみ許可する
      ::g_emu_task.setAttribute("x-autobarrier", 0);
    }
  } else if ( _support_type == SPT_PET
              || (_support_type == SPT_SELECT && m_RoomMissionSupport == SPT_PET)
              || _support_type == SPT_ARRANGE_POWER // アレンジは爽快感優先
              || _support_type == SPT_ARRANGE_SPEED // アレンジは爽快感優先
              || _support_type == SPT_X16_PET
  ) {
      // ..\config\title_setting_game_item.inc 46
      // ARCADE準拠 + オートバリアのみON
    ::g_emu_task.setAttribute("x-difficulty", DIFFICULTY_NORMAL);
    ::g_emu_task.setAttribute("x-extend", 0);
    ::g_emu_task.setAttribute("x-autobarrier", 1);
    // collisionは設定しません。emu側でペットを元に設定します
    ::g_emu_task.setAttribute("x-yenmax", 0);
  } else {
      // ..\config\title_setting_game_item.inc 46
      // ARCADE準拠
    ::g_emu_task.setAttribute("x-difficulty", DIFFICULTY_NORMAL);
    ::g_emu_task.setAttribute("x-extend", 0);
    ::g_emu_task.setAttribute("x-autobarrier", 0);
    // collisionは設定しません。emu側でペットを元に設定します
    ::g_emu_task.setAttribute("x-yenmax", 0);
  }
}



//ペットの能力
function TitleStandAloneControl::getMissionSupportPower(_pet) {
  local _level;
  switch (_pet) {
  case ROOM_PET_SUPPORT_A:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_DOG) _level = 99;  // チュートリアルペット
    return getMissionSupportPowerLevel01to16(100, 200, _level);
    break;
  case ROOM_PET_SUPPORT_B:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_CAT) _level = 99;
    return getMissionSupportPowerLevel01to16(100, 200, _level); // [備忘] 祐介Bショットは威力が低めで200でも弱いが、Aと組み合わせれば強いので200で。
    break;
  case ROOM_PET_SUPPORT_C_P:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_BIRD) _level = 99;
    return getMissionSupportPowerLevel01to16(100, 200, _level);
    break;
  case ROOM_PET_SUPPORT_C_RT:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_BIRD) _level = 99;
    local _p = getMissionSupportPowerLevel01to16(30 * 60, 8 * 60, _level); // バリア後の無敵時間も含め、長め
//    winPrintf("バリア回復までのフレーム数", _p);
    return _p;
    break;
  case ROOM_PET_SUPPORT_C_RS:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_BIRD) _level = 99;
    return getMissionSupportPowerLevel01to16(  1,  16, _level);
    break;
  case ROOM_PET_SUPPORT_COL:
    _level = roomGuiGetCharaPetLevel(getNowMissionFighter(),_pet);
    if (getNowMissionNumber() == ROOM_MISSION_NOVICE_HAM)  _level = 99;
    return getMissionSupportPowerLevel01to16(100,  50, _level);
    break;
  }

  return 100;
}
function TitleStandAloneControl::getMissionSupportPowerLevel01to16(_lv01, _lv16, _level) {
/*
  ひとまずリニア
  levelは 1～
    title_standalone_room_gui.nut 181
  [イメージ] _lv01が1、_lv16が100、_levelが8 → 50弱
*/
  if (_level >= 16) _level = 16;  // 17～99は賑やかし
  _level -= 1;

  local _base = _lv16 - _lv01; // [イメージ] _lv01が1、_lv16が100 → 99
  local _div = 16 - 1;  // 0/15～15/15 の16段階
  local _r = _level * _base / _div; // [イメージ] 7 * 99 / 15 = 46.2
  _r += _lv01;  // [イメージ] 46.2 + 1 = 47.2
//  winPrintf("power [%d]\n", _r);
  return _r;
}



// スピードアレンジ
//クリア変動による速度
function TitleStandAloneControl::getMissionSupportBulletSpeed(_mission) {
/*
  現状roomGuiGetMissionSkillは(0から100)
  案  弾速 8,12,...
          参考 DIP
            NORMALの場合は、プラスマイナス０
            EASYの場合は -1
            HARDの場合は 2
            HARDESTの場合は 4
      方針
        最初「DIP ベリハ よりわずかに速い」
      メリット
        「速すぎる、遅すぎる」の防止。ちょうどよい速度が得られる。
      デメリット
        ちょうどよい速度に進むまで時間がかかる
        反論
          問題ない。
            スピードアレンジのミッション数は少ない。
            リトライしやすい。尺が短いので。
      → 基本こちらでいきます
  案  弾速 20,30,40,...
    メリット
      テストしやすい
      とにかく速いので刺激的
      すぐ高速弾を楽しみたい上級者向け
  ※弾速の内部仕様は、emu側を参照のこと
    ../../../../m2engage\modules\esprade_01000\include\esprade_arrange_speed.c.h
      検証結果もemu側を参照のこと
*/
//  return 20 + roomGuiGetMissionSkill( _mission, getNowMissionFighter()) * 10; // 弾速 20,30,40,...
  return 8 + roomGuiGetMissionSkill( _mission, getNowMissionFighter()) * 4; // 弾速 8,12,...
}


// 報酬 チャレンジミッション専用の加算値
function TitleStandAloneControl::getMissionChallengeMissionRewardAdd(_mission) {
  switch (_mission) {
  case ROOM_MISSION_CHALLENGE_02:
    local _gain = 0;
    local _base = 4000; //この金額は貼り付け https://docs.google.com/spreadsheets/d/1pKLRQOVartYSYQrITixEyXChtB07hj1Gw5okqeRm2Z8/edit#gid=585744533
    // 到達度ボーナス
    switch (getStage_n()) {
    case STAGE_N_1:   _gain =               10; break;  // 開幕自爆稼ぎ防止のため安価
    case STAGE_N_2:   _gain = _base * 10 / 100; break;  // [備忘] sceneDetailを使う場合は報酬計算が複雑。stage_nの考慮が必要。まぁ他で必須で作った場合はそれを使う
    case STAGE_N_3:   _gain = _base * 30 / 100; break;  // [備忘] このミッションはガチではないのでシンプル計算で十分
    case STAGE_N_4:   _gain = _base * 50 / 100; break;
    case STAGE_N_5_1: _gain = _base * 70 / 100; break;
    case STAGE_N_5_2: _gain = _base * 90 / 100; break;  // [基準] アリクロ開幕終了での報酬
    }
    // ALLクリアボーナス
    if (    (getSceneDetail() == SCENEDETAIL_STAGE5SECRET_BOSS)
        &&  ::g_emu_task.getRamValue(32, EXRAM_DEFEAT_BOSS_OR_MID_BOSS_AT_NOW_SCENE_DETAIL)
    ) {
      _gain = _base * 110 / 100;  // 長時間なので100%より上の報酬
    }
//    winPrintf("getMissionChallengeMissionRewardAdd [%d]\n", _gain);
    return _gain;
    break;
  case ROOM_MISSION_CHALLENGE_03:
  case ROOM_MISSION_CHALLENGE_04:
    local _yen = ::g_emu_task.getRamValue(32, EXRAM_YEN_GET_COUNT_ALL);
    local _baseRate = 4.4;  // 円アイテム1個あたりの報酬金額 貼り付け https://docs.google.com/spreadsheets/d/1pKLRQOVartYSYQrITixEyXChtB07hj1Gw5okqeRm2Z8/edit#gid=585744533

    if (_mission == ROOM_MISSION_CHALLENGE_04) _yen = _yen * 150 / 100; // 1.5倍

    if (_yen >= 5000) return (_yen.tofloat() * _baseRate * 1.6).tointeger();  // 基本より多い
    if (_yen >= 4000) return (_yen.tofloat() * _baseRate * 1.5).tointeger();
    if (_yen >= 3000) return (_yen.tofloat() * _baseRate * 1.4).tointeger();
    if (_yen >= 2000) return (_yen.tofloat() * _baseRate * 1.3).tointeger();
    if (_yen >= 1000) return (_yen.tofloat() * _baseRate * 1.2).tointeger();
    if (_yen >=  500) return (_yen.tofloat() * _baseRate * 1.1).tointeger();
                      return (_yen.tofloat() * _baseRate * 1.0).tointeger();  // ※1面ボス到達時に上級者が200個程度、120秒弱
    break;
  default:
    return 0;
    break;
  }
}



//ミッション報酬のパーセント補正
function TitleStandAloneControl::_CalcMissionGainPercentSupport(_mission, _support, _value) {
//  local _up = getMissionRewardSupportPercent(_mission) - 100;
//  if (_up < 0) _up = 0;
  local _p = getMissionRewardSupportPercent(_mission);
  local _old = _value;

  winPrintf("_CalcMissionGainPercentSupport\n2 元[%d] 乗算値[%d] サポートタイプ[%d]\n", _value, _p, _support);

/*
  イメージ
    easy 1.00倍
    pet  1.25倍
    none 1.25*1.25倍 = 1.5625倍
    cNot 1.25*1.25倍*1.25倍 = 1.953125倍  ※乗算なぶん、上のほうが大幅に稼げる
*/
  switch (_support) {
  case SPT_EASY:
    break;
  case SPT_PET:
    _value = _value * _p / 100;
    break;
  case SPT_NONE:
    _value = _value * _p / 100 * _p / 100;
    break;
  case SPT_C_NOT:
    _value = _value * _p / 100 * _p / 100 * _p / 100; // 誤差折り込み。32bit想定。ここはfloatよりこちらで。
    break;
  default:
    break;
  }

  winPrintf("_CalcMissionGainPercentSupport\n3 結果[%f]倍 [%d]円\n", _value.tofloat() / _old.tofloat(), _value);

  return _value;
}

//ミッション成功による報酬、固定部分
function TitleStandAloneControl::getMissionGainMoneyAdd(_mission, _support) {
  local _gain = getMissionRewardAdd(_mission);
  return _CalcMissionGainPercentSupport(_mission, _support, _gain);
}

//ミッション成功による報酬、円アイテム C封印で追加ボーナス
function TitleStandAloneControl::calcYenItemPlus(_yenItem, _support) {
  if (_support != SPT_C_NOT) return 0;

  local _fighter = roomGuiGetChara() - 1;
  local _level = roomGuiGetCharaRank(_fighter);
  if (_level >= 16) _level = 16;  // 上限キャップ
  winPrintf("calcYenItemPlus level[%d]\n", _level);

  local _add = _yenItem * _level / (16/4);  // 加算 0円 ～ 円アイテムかける4倍円
  /*
    円アイテム100個獲得の場合
      レベル1      加算  25円
      レベル4      加算 100円
      レベル8      加算 200円
      レベル16～   加算 400円

    [イメージ] 5面エリア1で、C封印で円を稼ぐほうが、ペットでバリアで円を稼ぐより稼げる。要はバリア稼ぎ対策
  */

  return _add;
}

//ミッション成功による報酬、クリア時計算、円ゲット数込み
// JUDGEマネー
function TitleStandAloneControl::getMissionGainMoneyClear(_mission, _support) {
  // ベース金額
  local _base = getMissionRewardAdd(_mission);
  // 獲得円アイテム
  local _yenItem = ::g_emu_task.getRamValue(32, EXRAM_YEN_GET_COUNT_ALL);
  // 獲得円アイテム 追加分
  local _yenItemPlus = calcYenItemPlus(_yenItem, _support);
  // 報酬 チャレンジミッション専用の加算値
  local _chal = getMissionChallengeMissionRewardAdd(_mission);
  // 開発用
  local _dev = 0;
//マスタービルドでは開発用コードを実行しません
  if (!isMasterBuild()) _dev = getDevRewardAdd();

  // 合計報酬
  local _gain = 0;
  _gain += _base;
  _gain += _yenItem;
  _gain += _yenItemPlus;
  _gain += _chal;
  _gain += _dev;
  winPrintf("getMissionGainMoneyClear\n1 base[%d] yenItem[%d]+[%d] チャレ[%d] 開発用[%d] 合計[%d]\n", _base, _yenItem, _yenItemPlus, _chal, _dev, _gain);

  _gain = _CalcMissionGainPercentSupport(_mission, _support, _gain);

  winPrintf("getMissionGainMoneyClear\n4 乗算後[%d]\n", _gain);

  return _gain;
}


//ミッション成功による報酬、クリア時計算、円ゲット数込み
// ふくびき券枚数
function TitleStandAloneControl::getMissionGainTicket() {
  local _count = 0;
  local _next = roomGuiGetNextTicketMoney();
  if (roomGuiGetJudgeMoney() >= _next) {
    _count = (roomGuiGetJudgeMoney() - _next) / FUKUBIKI_UNIT_PRICE + 1;
    roomGuiSetNextTicketMoney(_next + _count * FUKUBIKI_UNIT_PRICE);
  }

  return _count;
}
