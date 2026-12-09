// ACチャレンジ
//  GUI表示項目のgetter

// 仕様書URL
//  https://docs.google.com/spreadsheets/d/1srVPruBTZTAqNff_FJmD5FKtcOflvPYonOaBMslvc6o/edit#gid=1655601795

//====================
// ACチャレンジTOP画面

// クリアグレード
function TitleStandAloneControl::challengeGuiGetClearGrade(_challengeSelectNum, _fighterType) {
  //  入力
  //    _challengeSelectNum チャレンジセレクト番号 0～84
  //    _fighterType        自機タイプ 0～1 ※0:TYPE-A, 1:TYPE-B
  //  出力
  //    なし / played / 銅 / 銀 / 金
  if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_PLAY_COUNT)) {
    // 未プレイの場合
    return AC_CHALLENGE_CLEAR_GRADE_NO;
  } else {
    local _gold   = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_GOLD_COUNT);
    local _silver = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_SILVER_COUNT);
    local _bronze = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_BRONZE_COUNT);
    if (_gold)    return AC_CHALLENGE_CLEAR_GRADE_GOLD;
    if (_silver)  return AC_CHALLENGE_CLEAR_GRADE_SILVER;
    if (_bronze)  return AC_CHALLENGE_CLEAR_GRADE_BRONZE;
                  return AC_CHALLENGE_CLEAR_GRADE_PLAYED;
  }
}
// MAX完全クリアレベル
function TitleStandAloneControl::challengeGuiGetMaxPerfectClearLevel(_challengeSelectNum, _fighterType) {
  //  出力
  //    なし / レベル1～レベル10 ※なしは「-1」
  if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_PLAY_COUNT)) {
    // 未プレイの場合、「なし」
    return -1;
  } else if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT)) {
    // 未クリアの場合、「なし」
    return -1;
  } else {
    local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL);
    return _v;
  }
}
// エリア アンロック状態
function TitleStandAloneControl::challengeGuiGetIsUnlocked(_challengeSelectNum, _fighterType) {
  //  出力
  //    0:ロック 1:アンロック
  return 1;
//全部アンロック
}
// オマカセエリア（ACチャレンジ）
function TitleStandAloneControl::challengeGuiGetOmakaseArea(_fighterType) {
  if (_fighterType < 0) _fighterType = 0;
  if (_fighterType > ESPRADE_CHARA_NUM - 1) _fighterType = ESPRADE_CHARA_NUM - 1;

  return hs_readEtc(HS_ETC_4_OMAKASE_IDX_TABLE + _fighterType);
}
// オマカセレベル
function TitleStandAloneControl::challengeGuiGetOmakaseLevel(_challengeSelectNum, _fighterType) {
  //  出力
  //    SDS_DIFFICULTY_01 ～ SDS_DIFFICULTY_10 つまり 0～9
  // 取り急ぎ、オススメレベルとしておきます
  return challengeGuiGetRecommendedLevel(_challengeSelectNum, _fighterType);
}



//===========================
// ACチャレンジDifficulty画面

// NORMAL TRAINING 最小使用ボム数
function TitleStandAloneControl::challengeGuiGetMinUseBomb(_challengeSelectNum, _fighterType) {
  //  出力
  //    なし / 0～99カンスト / 初回クリアがSPARTA TRAINING時は「なし」を意味する99999
  if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_PLAY_COUNT)) {
    // 未プレイの場合、「なし」
    return 99999;
  } else if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT)) {
    // 未クリアの場合、「なし」
    return 99999;
  } else {
    local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_MIN_BOMB_COUNT);
    return _v;
  }
}
// SPARTA TRAINING 最小リトライ回数
function TitleStandAloneControl::challengeGuiGetMinRetryCount(_challengeSelectNum, _fighterType) {
  //  出力
  //    なし / 0～99カンスト / 初回クリアがNORMAL TRAINING時は「なし」を意味する99999
  if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_PLAY_COUNT)) {
    // 未プレイの場合、「なし」
    return 99999;
  } else if (!hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT)) {
    // 未クリアの場合、「なし」
    return 99999;
  } else {
    local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_MIN_RETRY_COUNT);
    return _v;
  }
}
// クリアグレード「金」回数
function TitleStandAloneControl::challengeGuiGetGoldCount(_challengeSelectNum, _fighterType) {
  //  出力
  //    0～999カンスト
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_GOLD_COUNT);
  return _v;  // TODO モーション側の値に変換
}
// クリアグレード「銀」回数
function TitleStandAloneControl::challengeGuiGetSilverCount(_challengeSelectNum, _fighterType) {
  //  出力
  //    0～999カンスト
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_SILVER_COUNT);
  return _v;  // TODO モーション側の値に変換
}
// クリアグレード「銅」回数
function TitleStandAloneControl::challengeGuiGetBronzeCount(_challengeSelectNum, _fighterType) {
  //  出力
  //    0～999カンスト
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_BRONZE_COUNT);
  return _v;  // TODO モーション側の値に変換
}
// オススメレベル
function TitleStandAloneControl::challengeGuiGetRecommendedLevel(_challengeSelectNum, _fighterType) {
  //  出力
  //    SDS_DIFFICULTY_01 ～ SDS_DIFFICULTY_10 つまり 0～9
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_OSUSUME_DIFFICULTY);
  return _v;  // TODO モーション側の値に変換
}
// チョーシメーター（仮称）
function TitleStandAloneControl::challengeGuiGetConditionMeter(_challengeSelectNum, _fighterType) {
  //  出力
  //    0 ～ 99999 ※表示上は1/10して、 0.0 ～ 9999.9
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_CONDITION_METER);
  //winPrintf("■チョーシメーター _challengeSelectNum[%d] _fighterType[%d] _v[%d]■", _challengeSelectNum, _fighterType, _v)
  return _v;  // TODO モーション側の値に変換
}
// JIGOKU　RATE増減 クリア時に表示するだけ（仮称チョーシメーター）
function TitleStandAloneControl::challengeGuiGetConditionMeterDiff() {
  return m_acChallengeJigokuRateDiff;
}
// エリア内到達率（仮称）
function TitleStandAloneControl::challengeGuiGetMaxReachPercent(_challengeSelectNum, _fighterType) {
  //  出力
  //    0 ～ 100
  local _v = hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_MAX_REACH_PERCENT);
  return _v;  // TODO モーション側の値に変換
}

// ハイスコア
function TitleStandAloneControl::challengeGuiGetHiscore(_challengeSelectNum, _fighterType) {
  return hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_HISCORE);
}
function TitleStandAloneControl::challengeGuiGetHiscoreRetry(_challengeSelectNum, _fighterType) {
  return hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_HISCORE_RETRY);
}
function TitleStandAloneControl::challengeGuiGetHiscoreSparta(_challengeSelectNum, _fighterType) {
  return hs_readAcChallengeRecordParam(_challengeSelectNum, _fighterType, AC_CHALLENGE_R_HISCORE_SPARTA);
}


/*
// 開発用 アンロック
function TitleStandAloneControl::devUnlockAllAcChallengeAreaMinus1() {
  if (::g_emu_task.getAttribute("x-devUnlock") != 1) {
//    winPrintf("■なにもしません■\n");
    return;
  }

  local _i, _fighterType;
  for (_fighterType = 0; _fighterType < AC_CHALLENGE_R_FT; _fighterType++) {
    for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
      hs_writeAcChallengeRecordParam(_i, _fighterType, AC_CHALLENGE_R_IS_UNLOCKED, 1);
      hs_writeAcChallengeRecordParam(_i, _fighterType, AC_CHALLENGE_R_PLAY_COUNT, 1);
    }
  }
  // ロック : TYPE-A 裏2周目1面～5面通し [補足] calcNextUnlockIdx() で最終エリアとして定義されているもの
  hs_writeAcChallengeRecordParam(AC_CHALLENGE_84_URA2_STAGE1_5_OVERALL, FIGHTER_TYPE_A, AC_CHALLENGE_R_IS_UNLOCKED, 0);
  // プレイ回数 0化
  hs_writeAcChallengeRecordParam(AC_CHALLENGE_81_URA2_STAGE5_OVERALL,   FIGHTER_TYPE_A, AC_CHALLENGE_R_PLAY_COUNT,  0); // どれをプレイすれば最後の1つをアンロックできるか、を伝えるため必要
  hs_writeAcChallengeRecordParam(AC_CHALLENGE_84_URA2_STAGE1_5_OVERALL, FIGHTER_TYPE_A, AC_CHALLENGE_R_PLAY_COUNT,  0);
  winPrintf("■（開発用）ACチャレンジ 全エリアをアンロックでプレイ済み、の一歩手前の状態にしました■\n");
}
*/

// 開発用 クレジット投入数 無制限
function TitleStandAloneControl::devUnlockCredit() {
  if (::g_emu_task.getAttribute("x-devUnlock") != 2) {
//    winPrintf("■devUnlockCredit : なにもしません■\n");
    return;
  }

  ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).set_data(HISTORY.CREDIT, 8)
  winPrintf("■（開発用）クレジット投入数をアンロックしました■\n");
}
