
// trophy_* : TitleStandAloneControl が所有する機能
// class TitleStandAloneControl のメンバ関数
// title_standalone.nut の末尾でロードされます

// [補足] 関数名先頭に trophy_ をつけています。 後続タイトルに移植するとき楽なので。 また、 title_standalone.nut から呼び出す際に、 トロフィー用の機能であることを明確にするため。仕様変更時の影響調査をしやすくするため。
// [補足] 今村さんと相談し、この構成にしました。安全性のため。また、位置づけをわかりやすくするためです。
//        ※フィーバロンのように「TitleStandAloneControlの派生クラス」にすると、位置づけがわかりづらく、複数インスタンスを持つことによるリスクがあるので。

//トロフィー解除関数
  // MedalWrapper側で同じトロフィーを指定されてもアプリ起動中は1回しか解除しないので安心
  function TitleStandAloneControl::trophy_TrophyUnlock(medal_id) {
    if (::System.getSpec() == "ps4") {//PS4でだけトロフィーアンロックします
      s_medal_system.Give(medal_id);
//リプレイにトロフィーアイコンつけるのは費用対効果がいまいちなのでオミットの方向
    }
  }

//トロフィー取得可能な状態か
  function TitleStandAloneControl::trophy_isEnable() {
    if (!isPlaying()) return false;                               // DEMO中
    if (g_emu_task.replayMode == "play") return false;            // リプレイ再生中
    if (isAcChallengeStyle()) return false;                       // ACチャレンジ中
    if (isOsaraiStyle()) return false;                            // おさらい中
    if (isRoomMissionStyle()) return false;                              // いろりの部屋ミッション中
    return true;
  }
  function TitleStandAloneControl::trophy_isEnabl2() {
    // ACチャレンジとおさらいといろりの部屋ミッション専用。実際はフローの仕様上、DEMOやリプレイ再生中には呼ばれないが、万一のため。
    if (!isPlaying()) return false;                               // DEMO中
    if (g_emu_task.replayMode == "play") return false;            // リプレイ再生中
    if (!(isAcChallengeStyle() || isOsaraiStyle() || isRoomMissionStyle())) return false; // ACチャレンジでもおさらいでもいろりの部屋ミッションでもない
    return true;
  }

// トロフィー
  function TitleStandAloneControl::trophy_checkTrophyAtPoll() {
    if (isRoomMissionStyle()) { // Redmine #33 対応
      // いろりの部屋
      if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_BOSS_ALICE_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
        winPrintf("\n■トロフィー獲得:ボスアリスマスター撃破（いろりの部屋専用）■\n");
        trophy_TrophyUnlock("MEDAL_DEFEAT_BOSS_ALICE");
        g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_BOSS_ALICE_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
      }
      return;
    }

    if (!trophy_isEnable()) return; // バグ「アケチャレなどでアケ系トロフィーがとれる」を修正（svnログからの予想としては、ケツイの修正の横展開漏れ）

    //winPrintf("."); // 死活監視

    // プレイ中全般
    if (!g_emu_task.getRamValue(32, EXRAM_IS_PLAYING) || g_emu_task.replayMode == "play") return;

    // 撃破
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_SATORU_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:Aボス 近江覚 撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_SATORU");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_SATORU_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_IZUNA_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:Bボス IZUNA 撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_IZUNA");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_IZUNA_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_HELICOPTER_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:Cボス ペラボーイ 撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_HELICOPTER");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_HELICOPTER_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_AKEBONO_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:4中ボス撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_AKEBONO");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_AKEBONO_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_PLEIADES_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:4ボス撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_PLEIADES");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_PLEIADES_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_MENTOR_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:五行覚師撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_MENTOR");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_MENTOR_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_ARES_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:アレス撃破■\n");
      trophy_TrophyUnlock("MEDAL_DEFEAT_ARES");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_ARES_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    // ボスアリス撃破は、いろりの部屋オンリーのトロフィー
//    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_DEFEAT_BOSS_ALICE_DEFEAT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
//      winPrintf("\n■トロフィー獲得:ボスアリスマスター撃破■\n");
//      trophy_TrophyUnlock("MEDAL_DEFEAT_BOSS_ALICE");
//      g_emu_task.setRamValue(32, EXRAM_MEDAL_DEFEAT_BOSS_ALICE_DEFEAT_STATUS, EXRAM_EVENT_STATUS_DONE);
//    }

    // エンディング
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_ENDING_SCREEN_SHOT_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      trophy_checkTrophyAtEnding();
      g_emu_task.setRamValue(32, EXRAM_MEDAL_ENDING_SCREEN_SHOT_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

    // プレイ中 各種
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_EXTEND_SCORE_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:スコアエクステンド■\n");
      trophy_TrophyUnlock("MEDAL_EXTEND_SCORE");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_EXTEND_SCORE_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_LIFE_UP_SUCCESS_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:LIFE UPアイテムget■\n");
      trophy_TrophyUnlock("MEDAL_LIFE_UP_SUCCESS");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_LIFE_UP_SUCCESS_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_LIFE_UP_FAILED_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:LIFE UP失敗■\n");
      trophy_TrophyUnlock("MEDAL_LIFE_UP_FAILED");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_LIFE_UP_FAILED_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_2P_BARRIER_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:2p側で倍率カウンター1以上のときバリアを敵に当てた■\n");
      trophy_TrophyUnlock("MEDAL_2P_BARRIER");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_2P_BARRIER_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_RATE_COUNTER_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:倍率カウンター表示■\n");
      trophy_TrophyUnlock("MEDAL_RATE_COUNTER");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_RATE_COUNTER_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_BARRIER_ITEM_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:バリアアイテムget■\n");
      trophy_TrophyUnlock("MEDAL_BARRIER_ITEM");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_BARRIER_ITEM_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_BARRIER_MAX_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:バリア発動してMAXまでB長押し■\n");
      trophy_TrophyUnlock("MEDAL_BARRIER_MAX");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_BARRIER_MAX_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_BARRIER_ABSORB_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:バリアで敵弾を大量に吸収■\n");
      trophy_TrophyUnlock("MEDAL_BARRIER_ABSORB");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_BARRIER_ABSORB_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_16TIMES_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:16倍開始■\n");
      trophy_TrophyUnlock("MEDAL_16TIMES");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_16TIMES_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_NICE_BARRIER_FAILED_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:ナイスバリア失敗■\n");
      trophy_TrophyUnlock("MEDAL_NICE_BARRIER_FAILED");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_NICE_BARRIER_FAILED_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_YEN_75_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:円アイテム75個同時表示■\n");
      trophy_TrophyUnlock("MEDAL_YEN_75");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_YEN_75_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_MENTOR_SERIOUS_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:五行覚師の自爆直前の発狂■\n");
      trophy_TrophyUnlock("MEDAL_MENTOR_SERIOUS");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_MENTOR_SERIOUS_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_HERICOPTER_ALL_PARTS_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:ペラボーイ全パーツ破壊■\n");
      trophy_TrophyUnlock("MEDAL_HERICOPTER_ALL_PARTS");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_HERICOPTER_ALL_PARTS_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_IZUNA_ALL_PARTS_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:IZUNA全パーツ破壊■\n");
      trophy_TrophyUnlock("MEDAL_IZUNA_ALL_PARTS");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_IZUNA_ALL_PARTS_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_RUSH_16TIMES_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:16倍を長時間維持■\n");
      trophy_TrophyUnlock("MEDAL_RUSH_16TIMES");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_RUSH_16TIMES_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MEDAL_CAR_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("\n■トロフィー獲得:2面か3面のIZUNAの左の自動車にショットを当てる■\n");
      trophy_TrophyUnlock("MEDAL_CAR");
      g_emu_task.setRamValue(32, EXRAM_MEDAL_CAR_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

  } // 以上、プレイ中全般

  function TitleStandAloneControl::trophy_checkTrophyAtStage1Start() {
    // ステージ1開始時
    if (!g_emu_task.getRamValue(32, EXRAM_IS_PLAYING) || g_emu_task.replayMode == "play") return;
    if (!trophy_isEnable()) return; // バグ「アケチャレなどでアケ系トロフィーがとれる」を修正

    winPrintf("trophy_checkTrophyAtStage1Start()\n");

    switch (getGameMode()) {
    case GAME_MODE_0_ARCADE:
      winPrintf("\n■トロフィー獲得:ARCADEモードで1面開始■\n");
      trophy_TrophyUnlock("MEDAL_START_ARCADE");
      break;
    case GAME_MODE_1_SUPER_EASY:
      winPrintf("\n■トロフィー獲得:SUPER EASYモードで1面開始■\n");
      trophy_TrophyUnlock("MEDAL_START_SUPER_EASY");
      break;
    case GAME_MODE_2_PREMIUM:
      winPrintf("\n■トロフィー獲得:PREMIUMモードで1面開始■\n");
      trophy_TrophyUnlock("MEDAL_START_ARCADE_PLUS");
      break;
    case GAME_MODE_3_CUSTOM:
      winPrintf("\n■トロフィー獲得:CUSTOMモードで1面開始■\n");
      trophy_TrophyUnlock("MEDAL_START_CUSTOM");
      break;
    }
  } // 以上、ステージ1開始時

  function TitleStandAloneControl::trophy_checkTrophyAtEnding() {
    // エンディング時
    if (!g_emu_task.getRamValue(32, EXRAM_IS_PLAYING) || g_emu_task.replayMode == "play") return;
    if (!trophy_isEnable()) return; // バグ「アケチャレなどでアケ系トロフィーがとれる」を修正

    winPrintf("trophy_checkTrophyAtEnding()\n");

    switch (getGameMode()) {
    case GAME_MODE_0_ARCADE:
      winPrintf("\n■トロフィー獲得:ARCADEクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_ARCADE");
      break;
    case GAME_MODE_2_PREMIUM:
      winPrintf("\n■トロフィー獲得:PREMIUMクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_ARCADE_PLUS");
      break;
    case GAME_MODE_1_SUPER_EASY:
      winPrintf("\n■トロフィー獲得:SUPER EASYクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_SUPER_EASY");

      switch (getPlay1p2pType()) {
      case PLAY_1P_2P_TYPE_1P_ONLY:
//実装された関数に変更しておきます
        if (!get1pMissCountForMedal()) {
          winPrintf("\n■トロフィー獲得:SUPER EASYをノーミスクリア 1p■\n");
          trophy_TrophyUnlock("MEDAL_GRADUATE");
        }
        break;
      case PLAY_1P_2P_TYPE_2P_ONLY:
//実装された関数に変更しておきます
        if (!get2pMissCountForMedal()) {
          winPrintf("\n■トロフィー獲得:SUPER EASYをノーミスクリア 2p■\n");
          trophy_TrophyUnlock("MEDAL_GRADUATE");
        }
        break;
      case PLAY_1P_2P_TYPE_LOCAL_COOP:
        // トロフィー獲得なし
        break;
      }
      break;
    case GAME_MODE_3_CUSTOM:
      // なし。未到達。
      break;
    }

    switch (g_emu_task.getRamValue(32, EXRAM_ENDING_TYPE)) {
    case ENDING_TYPE_YUUSUKE:
      winPrintf("\n■トロフィー獲得:相模祐介でクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_BY_YUUSUKE");
      break;
    case ENDING_TYPE_JB:
      winPrintf("\n■トロフィー獲得:J-B 5thでクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_BY_JB");
      break;
    case ENDING_TYPE_IRORI_NORMAL:
      winPrintf("\n■トロフィー獲得:美作いろりでクリア（女性に助けられるend）■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_BY_IRORI");
      break;
    case ENDING_TYPE_IRORI_SECRET:
      winPrintf("\n■トロフィー獲得:美作いろりでクリア（スルーされるend）■\n");
      trophy_TrophyUnlock("MEDAL_ENDING_THROUGH");
      break;
    case ENDING_TYPE_ALICE:
      winPrintf("\n■トロフィー獲得:アリスマスターでクリア■\n");
      trophy_TrophyUnlock("MEDAL_CLEAR_BY_ALICE");
      break;
    case ENDING_TYPE_COOP:
      winPrintf("\n■トロフィー獲得:二人同時プレイでクリア■\n");
      trophy_TrophyUnlock("MEDAL_ENDING_COOP");
      break;
    }
  } // 以上、エンディング開始時

  // おさらい
  function TitleStandAloneControl::trophy_checkTrophyAtOsaraiPlayStart() {
    if (!trophy_isEnabl2()) return; // 2を使うので注意
    winPrintf("\n■トロフィー獲得:絆地獄モード（仮称）開始（おさらい）■\n");
    trophy_TrophyUnlock("MEDAL_ESPER_RAISE_START");
  }
  function TitleStandAloneControl::trophy_checkTrophyAtOsaraiClear() {
    if (!trophy_isEnabl2()) return; // 2を使うので注意
    if (hs_countClearedOsarai() >= 10) {
      winPrintf("\n■トロフィー獲得:おさらい10個以上クリア■\n");
      trophy_TrophyUnlock("MEDAL_ESPER_RAISE_MASTER");
    }
/*
    if (osaraiGuiGetKizunaPoint() >= KIZUNA_POINT_UNLOCK_4_FULL) {
      winPrintf("\n■トロフィー獲得:絆ポイント%d以上■\n", KIZUNA_POINT_UNLOCK_4_FULL);
      trophy_TrophyUnlock("MEDAL_OSARAI_FULL_UNLOCK");
    }
*/
  }

