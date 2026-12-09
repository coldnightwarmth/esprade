
// ACチャレンジ
//  ・フロー制御（開始～クリア）
//  ・おまかせボタン
//  ・ACチャレンジ成績情報の読み書き（HISTORY SCORE） ※画面表示とおまかせ用
//  ・デバッグメニューの「細かい場面セレクト」  ※ACチャレンジは、この機能をベースにしている。デバッグ用として残す


// ※開発用 ステートセーブ作成処理 は title_standalone_challenge_save.nut に移動しました


const SDSM_OFF = 0;
const SDSM_STAGE_TOP = 1;
const SDSM_MID_BOSS = 2;
const SDSM_LAST_HALF = 3;
const SDSM_BOSS = 4;

const SDSRM_REPEAT = 1;
const SDSRM_OMAKASE = 2;

const SDS_DIFFICULTY_01 = 0;
const SDS_DIFFICULTY_02 = 1;
const SDS_DIFFICULTY_03 = 2;
const SDS_DIFFICULTY_04 = 3;
const SDS_DIFFICULTY_05 = 4;
const SDS_DIFFICULTY_06 = 5;
const SDS_DIFFICULTY_07 = 6;
const SDS_DIFFICULTY_08 = 7;
const SDS_DIFFICULTY_09 = 8;
const SDS_DIFFICULTY_10 = 9;




// 新ACチャレンジ ========================================================

  // フロー開始
  function TitleStandAloneControl::startAcChallengeFlowByMenu(_idx,_fighter = 0,_difficulty = SDS_DIFFICULTY_10,_trainingType = 0, _side = 0, _route = 0) {
    printf("start : ac challenge\n");
    // トロフィー
    trophy_TrophyUnlock("MEDAL_START_AC_CHALLENGE");

    // 開始時刻 [補足] 一連のプレイの開始時刻。なのでおまかせボタン実装後もこのままでよい。
    //m_acChallengeStartByMenuTimeInt = Time.now().tolocal().tointeger();

    // style等
    // [補足] 直前のloadでstyleが0になっているのでここでstyle設定しなおす
    // TODO 一段落したらリファクタリングする。おさらい参考のこと
    setupAcChallengeFlow();

    // 場面idx
    //    [補足] できるだけ場面という言葉を使う。ステージやsceneだと1面～5面と区別できない。また、detailやbranchとも違う。なぜなら「1面通し」などもあるので。
    m_acChallengeIdx = _idx;
    m_acChallengeFighterType = _fighter; // 0-2
    m_acChallengeSide = _side;
    m_acChallengeRoute = _route;

    m_acChallengeDifficulty = _difficulty;
//難易度によるエミュ側ROM切り替えは必要ない

    // クリア判定用 目標の生成
    m_sdss2_acChallengeStartToEnd = calcSdss2ByAcChallengeIdx(m_acChallengeIdx);

//スコアのクリア
    startFlowClearScoreRam();

    // emu側のエリアクリア判定用
    g_emu_task.setRamValue(32, EXRAM_AC_CHALLENGE_IDX, m_acChallengeIdx);



    // [目的] ダイナミックトレーニング中にメニューで選び直した場合
    endDynamicTraining();

    // [目的] ACチャレンジ開始5秒以内に、ダイナミックトレーニング開始したら、開始0秒時点のstateでダイナミックトレーニングを開始する
    initRewindSaveData();

    // [目的] プレイ開始回数など ※クリアグレード「played」など用
    saveAcChallengeRecordAtStart(m_acChallengeIdx, m_acChallengeFighterType, m_acChallengeDifficulty);

    // ログ 開発用
//    devPrintfRecordAtStartAcChallengeFlowByMenu(_idx, m_acChallengeFighterType);


    m_dynamicTrainingUseCount = 0;
    m_acChallengeBombUseCount = 0;
    m_acChallengeOsaraiMissCount = 0;
    m_acChallengeOsaraiRemainNumber = calcAcChallengeOsaraiRemainNumber(_idx);
    m_acChallengeMaxReachPercent = 0;
    m_acChallengeJigokuRateDiff = 0;//JIGOKURATE増減
    m_acChallengeRetryCount = 0;  // [補足] m_acChallengeOsaraiRemainNumber とは増減のタイミングが違います。というのは、こちらは最後の1回の被弾（ゲームオーバー）時に増やさないためです。
    m_dynamicTrainingSuccessCount = 0;

    // 応急。ACチャレンジ中のダイナミックトレーニング開始時に落ちないよう。今後どうするかは m_osarai_slot でgrep参照のこと
    m_osarai_slot = 0;
    // スパルタ
    m_acChallengeTrainingType = _trainingType;
    if (!_trainingType) {
      m_dynamicTrainingQualify = 1; // ノーマルトレーニング 
      g_emu_task.setRamValue(32, EXRAM_TRAINING_MODE, TRAINING_MODE_NORMAL);
    } else {
      m_dynamicTrainingQualify = 3; // スパルタトレーニング
      g_emu_task.setRamValue(32, EXRAM_TRAINING_MODE, TRAINING_MODE_SPARTA);

// 見た目で、バリアが撃てないことをわかるよう、ゲージを減らす
//回復モードに入ってしまわないように
//      g_emu_task.setRamValue(16, 0x102750, 0);
//      g_emu_task.setRamValue(16, 0x1027A0, 0);
    }
//トレーニングノルマによって、ボムクリアが行われているので、即座にEXRAMアップデートを行います
//TODO    updateExramFromSquirrel();

    m_rewind_slot = 0;
    m_rewind_slot_first = 0;
    m_rewind_slot_count = 0;

//startAcChallengeFlowByMenuに移動、一つ一つのチャレンジ開始で必ず呼ばれる想定
    m_challenge_success = false;
    m_challenge_failure = false;
    m_dynamicTraining1ClearCount = 0;
  }


//スコアのクリア
  function TitleStandAloneControl::startFlowClearScoreRam() {
//本体のスコア
    g_emu_task.setRamValue(32, 0x1022E4, 0);
    g_emu_task.setRamValue(32, 0x1022E8, 0);
    {
      local _i;
      for (_i = 0; _i < 0x20; _i += 0x08) {
        g_emu_task.setRamValue(16, 0x1022F0 + 0x00 + _i + 0x02, 0); // 1pスコア   スプライトのインスタンス（tagsco）
//        g_emu_task.setRamValue(16, 0x1022F0 + 0x20 + _i + 0x02, 0); // ハイスコア スプライトのインスタンス（tagsco + 0x20）
        g_emu_task.setRamValue(16, 0x1022F0 + 0x40 + _i + 0x02, 0); // 2pスコア   スプライトのインスタンス（tagsco + 0x40）
      }
    }

//各EXRAM
    g_emu_task.setRamValue(32, EXRAM_SCORE_FOR_RANKING, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_1P, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_2P, 0);

    g_emu_task.setRamValue(32, EXRAM_YEN_GET_COUNT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_YEN_GET_COUNT_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_DEFEAT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_DEFEAT_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_ITEM_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_ITEM_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_HIT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_SCORE_DETAIL_HIT_ALL, 0);

// ガジェット x16破壊数
    g_emu_task.setRamValue(32, EXRAM_DESTROY_COUNT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_DESTROY_COUNT_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_X16_DESTROY_COUNT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_X16_DESTROY_COUNT_ALL, 0);

// ガジェット 平均倍率 敵破壊
    g_emu_task.setRamValue(32, EXRAM_RATE_SUM_DEFEAT_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_RATE_SUM_DEFEAT_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_AVERAGE_RATE_PER_DESTROY_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_AVERAGE_RATE_PER_DESTROY_ALL, 0);

// ガジェット アイテム平均倍率
    g_emu_task.setRamValue(32, EXRAM_RATE_SUM_ITEM_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_RATE_SUM_ITEM_ALL, 0);
    g_emu_task.setRamValue(32, EXRAM_AVERAGE_RATE_PER_ITEM_STAGE, 0);
    g_emu_task.setRamValue(32, EXRAM_AVERAGE_RATE_PER_ITEM_ALL, 0);


    // コメントアウトします。保存前に消すようにしたので解決した見込みです。実際にはコミットまで間があるので、しばらくは消えないものが出たりしますがそのうち消えます
//    //円アイテムのクリア ※いろりの部屋スコアミッション3などは、一瞬表示されてしまうようですので、保存前に消すなど検討中です。また、保存前に消すようにした場合は、ここの円アイテムクリアはコメントアウト予定です
//    {
//      local _it, _im;
//      for (_it = 0; _it < 60 + 15; _it++) {
//        for (_im = 0; _im < 0x20; _im++) {
//          g_emu_task.setRamValue(8, 0x10B95C + _it * 0x20 + _im, 0);
//        }
//      }
//    }
//    //ショットのクリア ※いろりの部屋スコアミッション3などは、一瞬表示されてしまうようですので、保存前に消すなど検討中です。また、保存前に消すようにした場合は、ここのショットクリアはコメントアウト予定です
//    {
//      local _it, _im;
//      for (_it = 0; _it < 25 + 15; _it++) {
//        for (_im = 0; _im < 0x30; _im++) {
//          g_emu_task.setRamValue(8, 0x1027AA + _it * 0x30 + _im, 0);
//          g_emu_task.setRamValue(8, 0x102F2A + _it * 0x30 + _im, 0);
//        }
//      }
//    }

// IZUNA開幕青弾を、2種類の攻撃のランダムにする バグ#328
/*
      // 自機を無理やり1フレランダムで動かす → 廃止。ぴくっと自機が動くのが違和感
      g_emu_task.setRamValue(32, EXRAM_ACC_MISSION_FORCE_INPUT, 1 + (rand() % (8+1)));  // レバー8方向とニュートラル、の9パターンの乱数
*/
    // 乱数カウンタrndcntを強制更新 ※全ACチャレンジに影響
    g_emu_task.setRamValue(32, EXRAM_ACC_MISSION_FORCE_RANDOM, 0x100 + (rand() % 256));  // 上位bitは乱数使用フラグ。ひとまずbit8を立てておく。参照側は32bit全体が非0であればフラグとみなしている
  }

//ダイナミックトレーニングで呼ばれている、無敵のため？
  function TitleStandAloneControl::setupAcChallengeFlow() {
    // [注意] ダイナミックトレーニング（ACチャレンジ内）と共用
    // style
    //          [補足] loadStateOsarai()後に必須。attributeがロードステートで上書きされるので。
    ::g_emu_task.setAttribute("x-style", STYLE_1_AC_CHALLENGE);
    // 無敵
    doInvincibleForTraining();
  }
  function TitleStandAloneControl::calcInvincibleTimeAddr() {
    local _base = (!getPlaySideForRanking()) ? 0x102748 : 0x102798; // [補足] PLAYER1 = 0 という定数はemu側にのみ存在する。ここだけマジックナンバー注意。
    return _base;
  }
  function TitleStandAloneControl::getInvincibleTime() {
    return g_emu_task.getRamValue(8, calcInvincibleTimeAddr());
  }
  function TitleStandAloneControl::setInvincibleTime(_target) {
    g_emu_task.setRamValue(8, calcInvincibleTimeAddr(), _target);
  }
  function TitleStandAloneControl::doInvincibleForTraining() {
    local _target = 60;
    if (getInvincibleTime() >= _target) return;  // 無敵時間を今より短くしない
// 無敵
    setInvincibleTime(_target);  // 無敵 [目的] 敵弾があっても即死させない。使いやすくする
  }



/*
  ある程度クリアの仕組みを実装してから、 checkAcChallengeClear() の中身をごっそり更新します
*/

  // クリア判定
  // ACチャレンジ開始時と、 sceneDetail または branch が変化するごとに呼ばれる
  function TitleStandAloneControl::checkAcChallengeClear() {
    if (!isAcChallengeStyle()) return;

//TODO
/*
    if (g_emu_task.getRamValue(32, EXRAM_MISS_COUNT_FOR_RANKING)) {
      // 被弾している場合、クリアなしとする [補足] このEXRAMはリワインドされるためリセットされる。リワインド後にクリア可能となる
      winPrintf("ACチャレンジ 被弾したのでクリアなし\n");
      return;
    }
*/

//トレーニングが次にクリアで続行状態以外(ノルマとクリア回数の差が1より大きい)はクリアできなくします
    if ((m_isPlayingDynamicTraining && (m_dynamicTrainingQualify - m_dynamicTraining1ClearCount > 1))) return;


// コメントアウトします。emu側で判定するようにしたためです。
//    // 一つ前の場面
//    local _stagePrev = createSceneIdValueSub(g_emu_task.getRamValue(32, EXRAM_PREV_SCENE_DETAIL));
//
//    local _detailModePrev = createSceneDetailModeValueSub(g_emu_task.getRamValue(32, EXRAM_PREV_SCENE_DETAIL)); // [注意] EXRAM_PREV_SCENE_DETAIL を使う場合は福井に連絡ください。
//    // ログ
////    winPrintf("%d %d %d\n", _stagePrev, _detailModePrev);
//
//    // 目標場面
//    // [補足] 周回数は比較しない。仕様で、周回数はまたがないので、比較不要。シンプル実装。
//    local _stageEnd       = m_sdss2_acChallengeStartToEnd[1][SDSS_1_STAGE];
//    local _detailModeEnd  = m_sdss2_acChallengeStartToEnd[1][SDSS_2_DETAIL];
//
////printf("%d %d   %d %d\n", _stagePrev, _detailModePrev,_stageEnd,_detailModeEnd);
//
//    if (    (_stagePrev       == _stageEnd)
//        &&  (_detailModePrev  == _detailModeEnd)
//    ) {
//      // 1つ前の場面が、クリア対象場面な場合
//      // [注意] このifは、ACチャレンジ開始後と、「1面全体」などの場合、それぞれ必須。[注意] ACチャレンジ開始直後にもここまで到達する。なぜならステートがsceneDetail変化イベントfire中なので。
//      // [注意] stage比較は、ACチャレンジ最後の3つ（1面～5面通し）に必須。これがないと1面クリアでACチャレンジクリアになってしまう。
//      procAcChallengeClear();
//    } else {
//      winPrintf("ACチャレンジ まだクリア対象場面のクリアではありません stagePrev[%d]end[%d] detailPrev[%d]end[%d]\n", _stagePrev, _stageEnd, _detailModePrev, _detailModeEnd);
//    }
    // ここまで到達したら
    // 無条件でクリア
    procAcChallengeClear();


  }

  // クリア
  function TitleStandAloneControl::procAcChallengeClear() {
    winPrintf("ACチャレンジ クリア対象となる場面をクリアしました\n");
    printf("clear : ac challenge\n");

    // 成績セーブ
    saveAcChallengeRecordAtClear(m_acChallengeIdx, m_acChallengeFighterType);

    // 新規ジングル演奏 ACチャレ
    // ACチャレンジ クリア
    ::g_menu_sound.on_se("se_esprade_ac_challenge_clear");


    // ダイナミックトレーニング中なら終了
    if (m_isPlayingDynamicTraining) endDynamicTraining();

//チャレンジポーズメニュー要求
    m_title_need_pause = true;
    m_challenge_success = true;
  }


// 同じ面
  function TitleStandAloneControl::startAcChallengeRepeat() {
    loadStateAcChallenge(m_acChallengeIdx, m_acChallengeFighterType,m_acChallengeSide);
    startAcChallengeFlowByMenu(m_acChallengeIdx,m_acChallengeFighterType,m_acChallengeDifficulty,
                               m_acChallengeTrainingType,m_acChallengeSide,m_acChallengeRoute);
  }
// 次の面
  function TitleStandAloneControl::startAcChallengeNext() {
// 次の面 アンロックインデックスを利用
    m_acChallengeIdx = calcNextUnlockIdx(m_acChallengeIdx)

    loadStateAcChallenge(m_acChallengeIdx, m_acChallengeFighterType,m_acChallengeSide);
    startAcChallengeFlowByMenu(m_acChallengeIdx,m_acChallengeFighterType,m_acChallengeDifficulty,
                               m_acChallengeTrainingType,m_acChallengeSide,m_acChallengeRoute);
  }

  // ミスの瞬間
  //  （非ダイナミックトレーニング時）
  function TitleStandAloneControl::onJustMissAtAcChallenge() {
    if (m_acChallengeOsaraiRemainNumber <= 0) return;//m_acChallengeOsaraiRemainNumberがデクリメントされる前

    m_rewind_dialog = DialogACChallengeRewind();
    m_rewind_dialog.init(0);
  }

  function TitleStandAloneControl::onJustMissAtDynamicTrainingInAcChallenge() {
    if (m_acChallengeOsaraiRemainNumber <= 0) return;//m_acChallengeOsaraiRemainNumberがデクリメントされる前

    m_rewind_dialog = DialogACChallengeRewind();
    m_rewind_dialog.init(2);
  }

  // ミス
  //  （非ダイナミックトレーニング時）
  function TitleStandAloneControl::onMissAtAcChallenge() {
    winPrintf("■onMissAtAcChallenge ACチャレンジ No.%d ミス\n", m_acChallengeIdx);
    updateAcChallengeMaxReachPercentAtMiss();
    if (checkAcChallengeOsaraiGameOver()) return;

    // ダイアログ [MISS]
    // コメントアウト。今は文字不明なダイアログが2連続で表示されて混乱するので。
    //dispDialogOsarai(DialogTestRingIn);

//ダイナミックトレーニング開始用ステートのコピー
    local _num = calcMissRewindStateNum();
printf("protoRewind copy[%d -> %d] : ", _num, AC_CHALLENGE_TRAINING_SLOT);
    if ( BinaryUtil.Struct2Struct( g_state_struct_rewind[AC_CHALLENGE_TRAINING_SLOT], g_state_struct_rewind[_num]) ) {
//printf("copy OK\n\n");
    } else {
printf("copy fail\n\n");
    }

    // ダイナミックトレーニング開始
    m_rewind_slot_first = m_rewind_slot;
    startDynamicTraining();
  }

  // ダイナミックトレーニング開始
  // [注意] ACチャレンジのフローの内部で、入れ子になってダイナミックトレーニングのフローを開始
  function TitleStandAloneControl::startDynamicTraining() {
    m_isPlayingDynamicTraining = true;  // [補足] falseになるのはクリアか敗北時
    // フロー開始
    m_dynamicTraining1ClearCount = 0;

    // リトライした回数
    m_acChallengeRetryCount++;

//rewind 固定で5秒前へ、ただし開始直後は開始地点へ
    ACChallengeRewind();

    // ロードステート おさらいロードステートと共通処理
    loadProtoRewindOrOsaraiByMemory(AC_CHALLENGE_TRAINING_SLOT);
    setupDynamicTraining1flow();
    m_dynamicTrainingUseCount++;
  }
  // トレーニング1回のフロー開始
  function TitleStandAloneControl::setupDynamicTraining1flow() {
//    winPrintf("setupDynamicTraining1flow() [%d]", m_slotForDynamicTraining)
    printf("start : dynamic training 1\n");
    setupAcChallengeFlow();
    // 規定時間
    setDynamicTrainingRemainTime();
  }
  // ミス（ダイナミックトレーニング中）
  function TitleStandAloneControl::onMissAtDynamicTrainingInAcChallenge() {
    winPrintf("onMissAtDynamicTrainingInAcChallenge\n");
    if (checkAcChallengeOsaraiGameOver()) return;

    // リトライした回数
    m_acChallengeRetryCount++;

//rewind
    ACChallengeRewind(m_rewind_slot_first);
    m_rewind_slot_first = m_rewind_slot;

    // おさらいセーブした場所からプレイ
    loadProtoRewindOrOsaraiByMemory(AC_CHALLENGE_TRAINING_SLOT);
    setupDynamicTraining1flow();
  }
  // ゲームオーバー 敗北 失敗
  function TitleStandAloneControl::checkAcChallengeOsaraiGameOver() {
    if (m_acChallengeOsaraiRemainNumber < 0) {
      winPrintf("■ACチャレンジ絆育成 GAME OVER■\n");

      // 成績更新
      switch (getStyle()) {
      case STYLE_1_AC_CHALLENGE:
        // ACチャレンジ チョーシメーター減少 [補足] 呼び出した先でACチャレンジのみ処理するようにしてます
        decreaseAcChallengeConditionMeterAtAcChallengeOsaraiGameOver();
        // ACチャレンジ オマカセ更新
        updateAcChallengeOmakaseArea(m_acChallengeFighterType);
        // ACチャレンジ オススメ更新
        updateAcChallengeRecommendedLevel(m_acChallengeIdx, m_acChallengeFighterType, m_acChallengeBombUseCount, m_acChallengeRetryCount);
        break;
      case STYLE_2_OSARAI:
        // おさらい オマカセ更新
        updateOsaraiOmakaseArea();
        break;
      }

      // リトライ回数使い切りダイアログのほうを表示します。ダイアログ内容は「セレクト画面に戻る」の一択。
      m_title_need_pause = true;
      m_challenge_failure = true;

// 新規ジングル演奏 ACチャレ
      // 失敗
      ::g_menu_sound.on_se("se_esprade_ac_challenge_gameover");

      return true;
    }
    return false;
  }
  // トレーニング成功check
  // プレイ中、毎フレーム呼ばれます
  function TitleStandAloneControl::checkDynamicTrainingSuccess() {
    if (!isAcChallengeStyle()) return;
    if (!m_isPlayingDynamicTraining) return;

    // 開発用 追々、ガジェットか画面内表示
    if (!(m_dynamicTrainingRemainTime % 60)) {
      winPrintf("あと[%d]秒耐えろ\n", m_dynamicTrainingRemainTime / 60);
      if (m_dynamicTrainingQualify > 1) {
        winPrintf("それをあと[%d]回成功せよ\n", m_dynamicTrainingQualify - m_dynamicTraining1ClearCount);
      }
    }

    m_dynamicTrainingRemainTime--;
    if (m_dynamicTrainingRemainTime <= 0) {
      // 規定時間を生き抜いた場合
      setDynamicTrainingRemainTimeZero();
      // ダイナミックトレーニング成功
      procDynamicTrainingSuccess();
    }
  }


  // トレーニング成功
  function TitleStandAloneControl::procDynamicTrainingSuccess() {
    m_dynamicTrainingSuccessCount++;
    if (m_dynamicTrainingQualify == 1) {
      // 1回モードの場合
      procDynamicTrainingClear();
    } else {
      // 3回モードの場合
      m_dynamicTraining1ClearCount++;
      if (m_dynamicTraining1ClearCount >= m_dynamicTrainingQualify) {
        procDynamicTrainingClear();

        m_dynamicTraining1ClearCount = 0;
      } else {
        printf("success : dynamic training [%d]/[%d]回目\n", m_dynamicTraining1ClearCount, m_dynamicTrainingQualify);

        // 新規ジングル演奏 ACチャレ
        // 補習SUCCESS
        ::g_menu_sound.on_se("se_esprade_ac_challenge_training_success1");

//ダイアログの作成
        m_rewind_dialog = DialogACChallengeRewind();
        m_rewind_dialog.init(1);//fadeなしなので1
//rewind
        ACChallengeRewind(m_rewind_slot_first);
        m_rewind_slot_first = m_rewind_slot;

        // 再度トレーニング
        loadProtoRewindOrOsaraiByMemory(AC_CHALLENGE_TRAINING_SLOT);
        setupDynamicTraining1flow();
      }
    }
  }
  // トレーニングクリア
  function TitleStandAloneControl::procDynamicTrainingClear() {
    printf("clear : dynamic training\n");

    // 新規ジングル演奏 ACチャレ
    // 補習3回クリア
    ::g_menu_sound.on_se("se_esprade_ac_challenge_training_success2");

    endDynamicTraining();
    // そのままACチャレンジを継続する
  }
  // トレーニングの後始末 [目的] そのままACチャレンジを継続できる状態にする
  function TitleStandAloneControl::endDynamicTraining() {
    setDynamicTrainingRemainTimeZero();
    m_isPlayingDynamicTraining = false;
  }


  // subroutines

  // rewind用state領域を、今のstateでfillする。つまりゲーム開始直後すぐrewindしても、ここに戻れるようにする。
  function TitleStandAloneControl::initRewindSaveData() {
    local _i;
    for (_i = 0; _i < PROTO_REWIND_SLOT_NUM; _i++) {
      saveProtoRewindOrOsaraiByMemory(_i);
    }
  }

  function TitleStandAloneControl::setDynamicTrainingRemainTime() {
    // 規定時間 10秒
    m_dynamicTrainingRemainTime = 60 * 10;
  }
  function TitleStandAloneControl::setDynamicTrainingRemainTimeZero() {
    m_dynamicTrainingRemainTime = 0;
  }

  // ダイナミックトレーニングか
  function TitleStandAloneControl::isDynamicTrainingModeOn() {
    // TODO menuでON/OFFできるようにする。attribute予定。
    return true;
  }

  // ロードステート
  function TitleStandAloneControl::loadStateAcChallenge(_value, _fighterType, _side = 0) {
    local _isPaused = ::g_emu_task.pause; // 呼び出し元でpauseされていなかった場合のみ、pause設定と解除を行う
    if (!_isPaused) ::g_emu_task.pause = true;
    ::g_emu_task.visible = false;

    local _list = [
    [
//0-27
      "1_04_0","1_05_0","1_06_0","1_07_0",
  "1_10_0","1_11_0","1_12_0","1_13_0",
      "2_16_0","2_17_0","2_18_0","2_19_0",

      "1_16_0","1_17_0","1_18_0","1_19_0",
        "2_10_0","2_11_0","2_12_0","2_13_0",

  "1_21_0","1_22_0","1_23_0","1_24_0",
      "1_26_0","1_27_0","1_28_0","1_29_0",  "1_30_0","1_31_0","1_32_0","1_32_1","1_32_2","1_32_3","1_32_4",

 // 面通し
      "1_04_0","1_10_0","2_16_0","1_16_0","2_10_0","1_21_0","1_26_0",
 // 1面～5面通し
      "1_04_0", "2_04_0",
//ガラ通し
      "1_32_0"
    ],
    [
//0-27
      "1_10_0","1_11_0","1_12_0","1_13_0",

      "1_16_0","1_17_0","1_18_0","1_19_0",
      "2_04_0","2_05_0","2_06_0","2_07_0",

      "1_04_0","1_05_0","1_06_0","1_07_0",
      "2_16_0","2_17_0","2_18_0","2_19_0",

      "1_21_0","1_22_0","1_23_0","1_24_0",
      "1_26_0","1_27_0","1_28_0","1_29_0",  "1_30_0","1_31_0","1_32_0","1_32_1","1_32_2","1_32_3","1_32_4",

 // 面通し
      "1_10_0","1_16_0","2_04_0","1_04_0","2_16_0","1_21_0","1_26_0",
 // 1面～5面通し
      "1_10_0", "2_10_0",
//ガラ通し
      "1_32_0"
    ],
    [
//0-27
      "1_16_0","1_17_0","1_18_0","1_19_0",

      "1_04_0","1_05_0","1_06_0","1_07_0",
      "2_10_0","2_11_0","2_12_0","2_13_0",

      "1_10_0","1_11_0","1_12_0","1_13_0",
      "2_04_0","2_05_0","2_06_0","2_07_0",

      "1_21_0","1_22_0","1_23_0","1_24_0",
      "1_26_0","1_27_0","1_28_0","1_29_0",  "1_30_0","1_31_0","1_32_0","1_32_1","1_32_2","1_32_3","1_32_4",

 // 面通し
      "1_16_0","1_04_0","2_10_0","1_10_0","2_04_0","1_21_0","1_26_0",
 // 1面～5面通し
      "1_16_0", "2_16_0",
//ガラ通し
      "1_32_0"
    ]
    ];
    local _v = _value;
    if (_v > _list[0].len() - 1) _v = 0;

    local _playSide = _side;
    setup_emulator_statedata_rawimage( format("state/sds0_%1d_%1d_%s.bin", _playSide, _fighterType, _list[_fighterType][_v]) ); // fromat は createSceneDetailStateFileName() を参照ください


//各セッティング内容をアーケードのデフォルトへ
    local path = conv_path( CONFIG_TITLE_SETTING_GAME_PATH );
    local m_param = ::util_load_config(path).param;

//BGMはアーケード固定になります
local layout = ["GameMode","bgmMode",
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
			"EndingSkip",	// OTHER SETTING エンディングのスキップ設定
			"SelectTime",	// OTHER SETTING プレイヤーセレクト時の制限時間
			"SystemVoice"	// OTHER SETTING Ψセット システムボイス設定
];
    foreach (id in layout) {
      local item = m_param[ id ];
      if ("attrName" in item) {
        local name = item["attrName"];
        local index_default = item.subitem.index;
        ::g_emu_task.setAttribute(name , index_default);
      }
    }

    ::g_emu_task.setAttribute("x-overdrive" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("OverDrive"));

//追加で設定されるセッティング
    ::g_emu_task.setAttribute("x-bossfrmchg", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("BossFormChg"));
    ::g_emu_task.setAttribute("x-plcllsn"   , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("DispPlayerCollision"));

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


  function TitleStandAloneControl::isAcChallengeStyle() {
    local _style = getStyle();
    if (_style == STYLE_1_AC_CHALLENGE) return true;
    return false;
  }

  // クリア判定用
  // 場面指定構造体 sdss2 生成
  function TitleStandAloneControl::calcSdss2ByAcChallengeIdx(_idx) {
    // 決められた_idxから、ACチャレンジstart場面とend場面を決定する
    local r = calcSdss2BySdssStart;
    local s = calcSdss2ByIdxStartEnd;

    local _fighter = m_acChallengeFighterType;
    if (_fighter > 2) _fighter = 0;

    switch (_idx) {


    case  0 : return r(0, 0 + _fighter, 1, 0); break;
    case  1 : return r(0, 0 + _fighter, 2, 0); break;
    case  2 : return r(0, 0 + _fighter, 3, 0); break;
    case  3 : return r(0, 0 + _fighter, 4, 0); break;

//2b
    case  4 : return r(0, (1 + _fighter) % 3, 1, 0); break;
    case  5 : return r(0, (1 + _fighter) % 3, 2, 0); break;
    case  6 : return r(0, (1 + _fighter) % 3, 3, 0); break;
    case  7 : return r(0, (1 + _fighter) % 3, 4, 0); break;

//2c
    case  8 : return r(0, (2 + _fighter) % 3, 1, 0); break;
    case  9 : return r(0, (2 + _fighter) % 3, 2, 0); break;
    case 10 : return r(0, (2 + _fighter) % 3, 3, 0); break;
    case 11 : return r(0, (2 + _fighter) % 3, 4, 0); break;

    case 12: return r(0, (2 + _fighter) % 3, 1, 0); break;
    case 13: return r(0, (2 + _fighter) % 3, 2, 0); break;
    case 14: return r(0, (2 + _fighter) % 3, 3, 0); break;
    case 15: return r(0, (2 + _fighter) % 3, 4, 0); break;
//3c
    case 16 : return r(0, (1 + _fighter) % 3, 1, 0); break;
    case 17 : return r(0, (1 + _fighter) % 3, 2, 0); break;
    case 18 : return r(0, (1 + _fighter) % 3, 3, 0); break;
    case 19 : return r(0, (1 + _fighter) % 3, 4, 0); break;

    case 20: return r(0, 3, 1, 0); break;
    case 21: return r(0, 3, 2, 0); break;
    case 22: return r(0, 3, 3, 0); break;
    case 23: return r(0, 3, 4, 0); break;

    case 24: return r(0, 4, 1, 0); break;
    case 25: return r(0, 4, 1, 1); break;
    case 26: return r(0, 4, 1, 2); break;
    case 27: return r(0, 4, 2, 0); break;
    case 28: return r(0, 4, 3, 0); break;
    case 29: return r(0, 4, 4, 0); break;

    case 30: return r(0, 4, 4, 1); break;
    case 31: return r(0, 4, 4, 2); break;
    case 32: return r(0, 4, 4, 3); break;
    case 33: return r(0, 4, 4, 4); break;
    case 34: return r(0, 4, 4, 5); break;


    case 35: return s( 0, 3); break;
    case 36: return s( 4, 7); break;
    case 37: return s( 8,11); break;
    case 38: return s(12,15); break;
    case 39: return s(16,19); break;
    case 40: return s(20,23); break;
    case 41: return s(24,34); break;

    case 42: return s(0, 34); break;
    case 43: return s(0, 34); break;

    default:
      winPrintf("index範囲外[%d]\n", _idx);
      return null;
    }
  }
  // 上記のサブ関数
  function TitleStandAloneControl::calcSdss2BySdssStart(_roun2, _stage, _detailMode, _branch) {
    local _sdss = array(SDSS_NUM, 0);
    _sdss[SDSS_0_ROUND]       = _roun2;
    _sdss[SDSS_1_STAGE]       = _stage;
    _sdss[SDSS_2_DETAIL]      = _detailMode;
    _sdss[SDSS_3_BRANCH]      = _branch;
    local _start  = clone _sdss;
    local _end    = clone _sdss;
    return [_start, _end];
  }
  function TitleStandAloneControl::calcSdssByIdx(_idx) {
    // 呼び出し元と呼び出し先に注意。無限再帰にならないようにすること。
    if (_idx >= 35) {
      winPrintf("calcSdssByIdx() ERROR");
      return [[0,0,0,0], [0,0,0,0]];
    }
    local _sdss2  = calcSdss2ByAcChallengeIdx(_idx);
    return _sdss2[0];
  }
  function TitleStandAloneControl::calcSdss2ByIdxStartEnd(_acChallengeIdxStart, _acChallengeIdxEnd) {
    local _start  = calcSdssByIdx(_acChallengeIdxStart);
    local _end    = calcSdssByIdx(_acChallengeIdxEnd);
    return [_start, _end];
  }

  function TitleStandAloneControl::createSceneDetailModeValueSub(_detail) {
    // [補足] 逆変換は作らない予定。テスト工数が大きいので。もし作る場合、別途sceneIdが必要。switchが複雑でバグリスクがやや大きい。
    switch (_detail) {
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE4A_TRIP:
    case SCENEDETAIL_STAGE5A1_TRIP:
    case SCENEDETAIL_STAGE5A2_TRIP:
    case SCENEDETAIL_STAGE5A3_TRIP:
      return SDSM_STAGE_TOP;
      break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE4B_MID_BOSS:
    case SCENEDETAIL_STAGE5B_MID_BOSS:
      return SDSM_MID_BOSS;
      break;
    case SCENEDETAIL_STAGE_A_C_TRIP:
    case SCENEDETAIL_STAGE_B_C_TRIP:
    case SCENEDETAIL_STAGE_C_C_TRIP:
    case SCENEDETAIL_STAGE4C_TRIP:
    case SCENEDETAIL_STAGE5C_TRIP:
      return SDSM_LAST_HALF;
      break;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_C_BOSS:

    case SCENEDETAIL_STAGE4BOSS:

    case SCENEDETAIL_STAGE5D_MID_BOSS:
    case SCENEDETAIL_STAGE5BOSS:
    case SCENEDETAIL_STAGE5SECRET_BOSS:
      return SDSM_BOSS;
      break;
    default:
      return SDSM_OFF; // ACチャレンジのクリアチェック処理で STAGE_TOP 開始直後に到達する想定
      break;
    }
  }
  function TitleStandAloneControl::createSceneDetailModeValue() {
    return createSceneDetailModeValueSub(getSceneDetail());
  }


  // クイックセーブ & ガジェット用
  // ステージ番号
  function TitleStandAloneControl::createSceneIdValueSub(_detail) {
    switch (_detail) {
    case SCENEDETAIL_WARNING:            return 0; break;
    case SCENEDETAIL_DEMO:               return 0; break;
    case SCENEDETAIL_PLAYER_SELECT:      return 0; break;
    case SCENEDETAIL_STAGE_A_START:      return 0; break;
    case SCENEDETAIL_STAGE_A_A_TRIP:     return 0; break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS: return 0; break;
    case SCENEDETAIL_STAGE_A_C_TRIP:     return 0; break;
    case SCENEDETAIL_STAGE_A_BOSS:       return 0; break;
    case SCENEDETAIL_STAGE_A_CLEAR:      return 0; break;

    case SCENEDETAIL_STAGE_B_START:      return 1; break;
    case SCENEDETAIL_STAGE_B_A_TRIP:     return 1; break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS: return 1; break;
    case SCENEDETAIL_STAGE_B_C_TRIP:     return 1; break;
    case SCENEDETAIL_STAGE_B_BOSS:       return 1; break;
    case SCENEDETAIL_STAGE_B_CLEAR:      return 1; break;

    case SCENEDETAIL_STAGE_C_START:      return 2; break;
    case SCENEDETAIL_STAGE_C_A_TRIP:     return 2; break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS: return 2; break;
    case SCENEDETAIL_STAGE_C_C_TRIP:     return 2; break;
    case SCENEDETAIL_STAGE_C_BOSS:       return 2; break;
    case SCENEDETAIL_STAGE_C_CLEAR:      return 2; break;

    case SCENEDETAIL_STAGE4A_TRIP:       return 3; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:   return 3; break;
    case SCENEDETAIL_STAGE4C_TRIP:       return 3; break;
    case SCENEDETAIL_STAGE4BOSS:         return 3; break;
    case SCENEDETAIL_STAGE4CLEAR:        return 3; break;
    case SCENEDETAIL_STAGE5A1_TRIP:      return 4; break;
    case SCENEDETAIL_STAGE5A2_TRIP:      return 4; break;
    case SCENEDETAIL_STAGE5A3_TRIP:      return 4; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:   return 4; break;
    case SCENEDETAIL_STAGE5C_TRIP:       return 4; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:   return 4; break;
    case SCENEDETAIL_STAGE5BOSS:         return 4; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:  return 4; break;
    case SCENEDETAIL_ENDING:             return 5; break;
    case SCENEDETAIL_GAME_OVER:          return 5; break;
    case SCENEDETAIL_NAME_ENTRY:         return 5; break;
    default:                             return 0; break;
    }
    return 0;
  }



  // 成績セーブ
  //  開始時
  function TitleStandAloneControl::saveAcChallengeRecordAtStart(_idx, _fighterType, _difficulty) {
    // 内部
    //  プレイ開始回数
    hs_increaseAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_PLAY_COUNT);
    //  選択難度 選んだ難度を保存
    hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_DIFFICULTY, _difficulty);
  }
  //  クリア時
  function TitleStandAloneControl::saveAcChallengeRecordAtClear(_idx, _fighterType) {
    winPrintf("■saveAcChallengeRecordAtClear■\n");
    // 内部
    //  クリア回数
    hs_increaseAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT);

    // 初期値
    if (hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT) <= 1) {
      // 初回の場合
      hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_BOMB_COUNT , AC_CHALLENGE_R_MIN_BOMB_RETRY_INIT);
      hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_RETRY_COUNT, AC_CHALLENGE_R_MIN_BOMB_RETRY_INIT);
      hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL, -1);
    }

    //クリアグレード(TOP用) は保存なし。表示専用項目、導出項目、なので。

    //MAX完全クリアレベル
    winPrintf("m_acChallengeRetryCount[%d]\n", m_acChallengeRetryCount);
    winPrintf("m_acChallengeBombUseCount[%d]\n", m_acChallengeBombUseCount);
    winPrintf("m_acChallengeDifficulty[%d]\n", m_acChallengeDifficulty);
    local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL);
    winPrintf("_old[%d]\n", _old);
    if ((!m_acChallengeRetryCount) && (!m_acChallengeBombUseCount)) {
      if (m_acChallengeDifficulty > _old) {
        hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL, m_acChallengeDifficulty);
        winPrintf("AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL 更新されました[%d]\n", m_acChallengeDifficulty);
      }
    }

    //最小使用ボム数
    if (m_dynamicTrainingQualify == 1) {
      if (m_acChallengeDifficulty == SDS_DIFFICULTY_10) {
        local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_BOMB_COUNT);
        if (m_acChallengeBombUseCount < _old) {
          hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_BOMB_COUNT, m_acChallengeBombUseCount);
          winPrintf("AC_CHALLENGE_R_MIN_BOMB_COUNT 更新されました[%d]\n", m_acChallengeBombUseCount);
        }
      }
    }
    //最小リトライ回数
    if (m_dynamicTrainingQualify == 3) {
      if (m_acChallengeDifficulty == SDS_DIFFICULTY_10) {
        local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_RETRY_COUNT);
        if (m_acChallengeRetryCount < _old) {
          hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MIN_RETRY_COUNT, m_acChallengeRetryCount);
          winPrintf("AC_CHALLENGE_R_MIN_RETRY_COUNT 更新されました[%d]\n", m_acChallengeRetryCount);
        }
      }
    }

    //クリアグレード「金」回数
    //クリアグレード「銀」回数
    //クリアグレード「銅」回数
    local _newGrade = calcAcChallengeClearGrade();
    switch (_newGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      hs_increaseAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_GOLD_COUNT);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      hs_increaseAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_SILVER_COUNT);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      hs_increaseAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_BRONZE_COUNT);
      break;
    }

    //オススメレベル
    updateAcChallengeRecommendedLevel(_idx, _fighterType, m_acChallengeBombUseCount, m_acChallengeRetryCount);

    //チョーシメーター（仮称）
//クリア前の値を取得
    local _old_rate = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CONDITION_METER);
    local _maxGrade = challengeGuiGetClearGrade(_idx, _fighterType);
    local _isWin = calcConditionMeterIsWin(_maxGrade, _newGrade); // チョーシメーター用の 勝利 / 敗北 判定
    local _new_rate = calcConditionMeter(_idx, _fighterType, _old_rate, _maxGrade, _newGrade, _isWin);
    hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CONDITION_METER, _new_rate);

//クリア前からの増減、この変数が有効なのはクリア時だけ
    m_acChallengeJigokuRateDiff = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CONDITION_METER) - _old_rate;

    // エリア内到達率（仮称）
    switch (calcAcChallengeClearGrade()) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金 : 100%到達
      hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_REACH_PERCENT, 100);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀 : oldよりも到達率が高ければ更新
      local _now = m_acChallengeMaxReachPercent;
      local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_REACH_PERCENT);
      if (_now > _old) hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_MAX_REACH_PERCENT, _now);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      break;
    }

//ハイスコア更新
    local _score = ::g_emu_task.getRamValue(32, EXRAM_SCORE_FOR_RANKING);
    if (m_acChallengeRetryCount == 0) {
      if (m_acChallengeTrainingType) {
        local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE_SPARTA);
        if (_score > _old) hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE_SPARTA, _score);
      }
      local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE);
      if (_score > _old) hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE, _score);
    }
    local _old = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE_RETRY);
    if (_score > _old) hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_HISCORE_RETRY, _score);


    // オマカセエリア（ACチャレンジ） 算出
    // [補足] ほかの情報が一通り更新されてから、それを元に、「次のオマカセエリア」を算出します
    updateAcChallengeOmakaseArea(_fighterType);

    // バトルヒストリー ACチャレンジがんばりPoint
    local _addPoint = 0;
    switch (_newGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:   _addPoint += 33; break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER: _addPoint += 22; break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE: _addPoint += 11; break;
    }
    if (m_dynamicTrainingQualify == 1) {
      _addPoint += m_dynamicTrainingSuccessCount *  1;
    } else {
      _addPoint += m_dynamicTrainingSuccessCount * 11;
    }

  }
  function TitleStandAloneControl::calcAcChallengeClearGrade() {
    // グレード
    if (m_acChallengeRetryCount == 0) {
      return AC_CHALLENGE_CLEAR_GRADE_GOLD;
    }
    if (m_acChallengeRetryCount == 1) {
      return AC_CHALLENGE_CLEAR_GRADE_SILVER;
    }
    return AC_CHALLENGE_CLEAR_GRADE_BRONZE;
  }
  // ログ 開発用
  // ACチャレンジの1エリア開始時に、エリア成績をログに出す
  // セーブ/ロードのテスト用
  function TitleStandAloneControl::devPrintfRecordAtStartAcChallengeFlowByMenu(_idx, _fighterType) {
    // 内部値
    winPrintf("(内部値)プレイ回数[%d]\n", hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_PLAY_COUNT));
    winPrintf("(内部値)クリア回数(ボムありアシストあり)[%d]\n", hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CLEAR_COUNT));
    winPrintf("(内部値)選択難度[%d]\n", hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_DIFFICULTY));
    winPrintf("(内部値)オマカセエリア[%d]\n", challengeGuiGetOmakaseArea(_fighterType));
    winPrintf("(内部値)オマカセレベル[%d]\n", challengeGuiGetOmakaseLevel(_idx, _fighterType));
    // GUI表示項目
    winPrintf("クリアグレード[%d]\n", challengeGuiGetClearGrade(_idx, _fighterType));
    winPrintf("MAX完全クリアレベル[%d]\n", challengeGuiGetMaxPerfectClearLevel(_idx, _fighterType));
    winPrintf("エリア アンロック状態[%d]\n", challengeGuiGetIsUnlocked(_idx, _fighterType));
    winPrintf("最小使用ボム数[%d]\n", challengeGuiGetMinUseBomb(_idx, _fighterType));
    winPrintf("最小リトライ回数[%d]\n", challengeGuiGetMinRetryCount(_idx, _fighterType));
    winPrintf("クリアグレード「金」回数[%d]\n", challengeGuiGetGoldCount(_idx, _fighterType));
    winPrintf("クリアグレード「銀」回数[%d]\n", challengeGuiGetSilverCount(_idx, _fighterType));
    winPrintf("クリアグレード「銅」回数[%d]\n", challengeGuiGetBronzeCount(_idx, _fighterType));
    winPrintf("オススメレベル[%d]\n", challengeGuiGetRecommendedLevel(_idx, _fighterType));
    winPrintf("チョーシメーター（仮称）[%d]\n", challengeGuiGetConditionMeter(_idx, _fighterType));
    winPrintf("エリア内到達率（仮称）[%d]\n", challengeGuiGetMaxReachPercent(_idx, _fighterType));
  }
  // ACチャレンジエリア内到達率 クラス変数へ保持
  function TitleStandAloneControl::updateAcChallengeMaxReachPercentAtMiss() {
    // [前提] 被弾回数++、ここ、の順番で呼ばれること
    if (m_acChallengeOsaraiMissCount != 1) return;
    if (m_acChallengeBombUseCount) return;  // [イメージ] 1ボム以上時に、初回ミスっても、それは無視する
    // 以降、初回被弾時（かつボムなし）の場合
    m_acChallengeMaxReachPercent = calcAcChallengeMaxReachPercent();
    // [補足] ここではクラス変数への保持のみとしておく。 acChallengeRecord への保存タイミングを一元化しておくため。
  }
  function TitleStandAloneControl::updateAcChallengeMaxReachPercentAtBomb() {
    // [前提] ボム数++、ここ、の順番で呼ばれること
    if (m_acChallengeBombUseCount != 1) return;
    if (m_acChallengeOsaraiMissCount) return; // [イメージ] 1ミス以上時に、初回ボムっても、それは無視する
    // 以降、初回ボム時（かつミスなし）の場合
    m_acChallengeMaxReachPercent = calcAcChallengeMaxReachPercent();
  }
  // 次のエリア
  function TitleStandAloneControl::calcNextUnlockIdx(_idx) {

    switch (_idx) {
    case 0:            return _idx + 1;                                break;
    case 1:            return _idx + 1;                                break;
    case 2:            return _idx + 1;                                break;
    case 3:            return 35;       break;
    // [補足] 以降、並びが +1 でないものは1行あけています
    case 35:           return 4 + m_acChallengeRoute * 4;         break;

    case  4:           return _idx + 1;                                break;
    case  5:           return _idx + 1;                                break;
    case  6:           return _idx + 1;                                break;
    case  7:           return 36;       break;
    case 36:           return 12;         break;

    case  8:           return _idx + 1;                                break;
    case  9:           return _idx + 1;                                break;
    case 10:           return _idx + 1;                                break;
    case 11:           return 37;       break;
    case 37:           return 16;         break;

    case 12:           return _idx + 1;                                break;
    case 13:           return _idx + 1;                                break;
    case 14:           return _idx + 1;                                break;
    case 15:           return 38;       break;
    case 38:           return 20;         break;

    case 16:           return _idx + 1;                                break;
    case 17:           return _idx + 1;                                break;
    case 18:           return _idx + 1;                                break;
    case 19:           return 39;       break;
    case 39:           return 20;         break;

    case 20:           return _idx + 1;                                break;
    case 21:           return _idx + 1;                                break;
    case 22:           return _idx + 1;                                break;
    case 23:           return 40;       break;
    case 40:           return 24;         break;

    case 24:           return _idx + 1;                                break;
    case 25:           return _idx + 1;                                break;
    case 26:           return _idx + 1;                                break;
    case 27:           return _idx + 1;                                break;
    case 28:           return _idx + 1;                                break;
    case 29:           return _idx + 1;                                break;

    case 30:           return _idx + 1;                                break;
    case 31:           return _idx + 1;                                break;
    case 32:           return _idx + 1;                                break;
    case 33:           return _idx + 1;                                break;
    case 34:           return 44;       break;
//ガラ通し
    case 44:           return 41;       break;

    case 41:           return 42;         break;

    case 42:           return 43;         break;
    case 43:           return 0;         break;

  // [注意] アンロック以外で使わないこと。先頭にループしているが、特に意味はない。
//NEXT AREAで使用、先頭に戻って問題ない

    default:                                              return 0;         break;  // dummy
    }
  }
  // オマカセエリア（ACチャレンジ） 更新
  function TitleStandAloneControl::updateAcChallengeOmakaseArea(_fighterType) {
    if (_fighterType < 0) _fighterType = 0;
    if (_fighterType > ESPRADE_CHARA_NUM - 1) _fighterType = ESPRADE_CHARA_NUM - 1;

    hs_writeEtc(HS_ETC_4_OMAKASE_IDX_TABLE + _fighterType, calcAcChallengeOmakaseArea(_fighterType));
  }
  // オマカセエリア（ACチャレンジ） 算出
  function TitleStandAloneControl::calcAcChallengeOmakaseArea(_fighterType) {
    // 取り急ぎ、クリアした次のエリア
    return findNextClearedArea(_fighterType);



    // エリアリスト作成
    local _areaNumIdx = AC_CHALLENGE_R_SIZE;
    local _areaRecords = [];
    local _v, _rec;
    for (_v = 0; _v < AC_CHALLENGE_R_NUM; _v++) {
      if (challengeGuiGetIsUnlocked(_v, _fighterType)) {
        // アンロックされている場合
        _rec = hs_readAcChallengeRecord(_v, _fighterType);
        _rec.append(_v);  // エリア番号付与。AC_CHALLENGE_R を拡張し、末尾つまり +AC_CHALLENGE_R_SIZE をエリア番号とする
        _areaRecords.append(_rec);
      }
    }
    // ↑[補足] ゼロ件チェック省略。最初のエリアが必ずアンロックされているため。

    // ソート
    _areaRecords.sort(sortAcChallengeOmakaseArea);

    // ログ ソート結果
    winPrintf("■■■オマカセエリア算出 ソート結果■\n");
    local _v;
    for (_v = 0; _v < _areaRecords.len(); _v++) {
      winPrintf("%d ", _areaRecords[_v][_areaNumIdx]);
    }
    winPrintf("■\n");

    // ソートして先頭に来るエリアレコードの、エリア番号を返却
    return _areaRecords[0][_areaNumIdx];
  }
  // ソート
  function TitleStandAloneControl::sortAcChallengeOmakaseArea(_a, _b) {
    // [注意] getterだと-1や99999でも、配列は0だったりするものは、それも認識しておくこと。[例] AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL
    // 第1ソート条件 : プレイ回数 昇順
    local _i = AC_CHALLENGE_R_PLAY_COUNT;
         if (_a[_i] < _b[_i]) { return -1; }
    else if (_a[_i] > _b[_i]) { return  1; }
    else {
        // 第2ソート条件 : MAX完全クリアレベル 昇順
        local _i = AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL;  // 一度もクリアしていないエリアは、レベル1クリアと同等とする
             if (_a[_i] < _b[_i]) { return -1; }
        else if (_a[_i] > _b[_i]) { return  1; }
        else {
            // 第3ソート条件 : エリア番号 昇順
            local _i = AC_CHALLENGE_R_SIZE; // _areaNumIdx の意味
                 if (_a[_i] < _b[_i]) { return -1; }
            else if (_a[_i] > _b[_i]) { return  1; }
            else {
              return 0;
            }
        }
    }
  }
  // 開発用 次の「アンロック済みエリア」取得。単純に番号が次なだけ。つまりアンロック順番とは違う。
  function TitleStandAloneControl::findNextUnlockedArea(_challengeSelectNum, _fighterType) {
    local _v;
    for (_v = _challengeSelectNum + 1; _v < AC_CHALLENGE_R_NUM; _v++) {
      if (challengeGuiGetIsUnlocked(_v, _fighterType)) {
        // アンロックされている場合 
        return _v;
      }
    }
    return 0;
  }

//オマカセ用
  function TitleStandAloneControl::findNextClearedArea(_fighterType) {
    local _v;
    for (_v = AC_CHALLENGE_00_STAGE1_TOP; _v < AC_CHALLENGE_R_NUM; _v++) {
      if (challengeGuiGetClearGrade(_v, _fighterType) != AC_CHALLENGE_CLEAR_GRADE_GOLD) {
        // 金クリアしていない場合 
        return _v;
      }
    }
    return 0;
  }

  // オススメレベル更新
  function TitleStandAloneControl::updateAcChallengeRecommendedLevel(_idx, _fighterType, m_acChallengeBombUseCount, m_acChallengeRetryCount) {
    hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_OSUSUME_DIFFICULTY,
      calcOsusumeDifficulty(_idx, _fighterType, m_acChallengeBombUseCount, m_acChallengeRetryCount));
  }
  // オススメレベル算出
  // クリア後のタイミングで、クリア時の情報を元に算出する
  function TitleStandAloneControl::calcOsusumeDifficulty(_challengeSelectNum, _fighterType, _bomb, _retry) {
    local _now = challengeGuiGetRecommendedLevel(_challengeSelectNum, _fighterType);
    winPrintf("オススメレベル算出 _challengeSelectNum[%d] _fighterType[%d] _bomb[%d] _retry[%d] _now[%d] m_acChallengeDifficulty[%d]\n", _challengeSelectNum, _fighterType, _bomb, _retry, _now, m_acChallengeDifficulty);
    if ((!_bomb) && (!_retry)) {
      // 完全クリアの場合
      // [イメージ] 今の選択難度がLEVEL9で完全クリア、今のオススメレベルがLEVEL1 → オススメ基準を LEVEL9 に引き上げる
      if (m_acChallengeDifficulty > _now) _now = m_acChallengeDifficulty;
      // レベル増加
      _now++;
      if (_now > SDS_DIFFICULTY_10) return SDS_DIFFICULTY_10; // 上限キャップ
      return _now;
    } else {
      // 上記以外の場合、レベル減少 ※アシストクリア。つまりボムクリア、リトライクリア
      _now--;
      if (_now < SDS_DIFFICULTY_01) return SDS_DIFFICULTY_01; // 下限キャップ
      return _now;
    }
  }

  // チョーシメーター算出
  // クリア後のタイミングで、クリア時の情報を元に算出する

  // クリア時の勝敗判定
  function TitleStandAloneControl::calcConditionMeterIsWin(_maxGrade, _newGrade) {
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      if (_newGrade == AC_CHALLENGE_CLEAR_GRADE_GOLD) return true;
      return false;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      if (_newGrade == AC_CHALLENGE_CLEAR_GRADE_SILVER) return true;
      return false;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      return true;
      break;
    }
  }
  // 1:減らすタイプ
  function TitleStandAloneControl::calcConditionMeter1Decrement(_old_rate, _maxGrade) {
    // 敗北による減少のうち、3回グレード獲得後、の、重み付け減少、を算出
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金
      if (_old_rate > 80000) return _old_rate - 4000;   // 勝率80% 1000up * 4回, 4000down * 1回 で維持
      if (_old_rate > 75000) return _old_rate - 2000;   // 勝率66% 1000up * 2回, 2000down * 1回 で維持
      if (_old_rate > 70000) return _old_rate - 1000;   // 勝率50% 1000up, 1000down * 1回 で維持
      if (_old_rate > 65000) return _old_rate -  500;   // 勝率33% 1000up,  500down * 2回 で維持
      if (_old_rate > 60000) return _old_rate -  333;   // 勝率25% 1000up,  333down * 3回 で維持
      if (_old_rate > 55000) return _old_rate -  250;   // 勝率20% 1000up,  250down * 4回 で維持
      if (_old_rate > 50000) return _old_rate -  100;   // 勝率10% 1000up,  100down * 9回 で維持。それ以上で上へ。5勝刻み。
      return _old_rate - 1;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀
      if (_old_rate > 36000) return _old_rate - 400;
      if (_old_rate > 35000) return _old_rate - 200;
      if (_old_rate > 33000) return _old_rate - 100;
      if (_old_rate > 34000) return _old_rate -  50;
      if (_old_rate > 32000) return _old_rate -  33;
      if (_old_rate > 31000) return _old_rate -  25;
      if (_old_rate > 30000) return _old_rate -  10;
      return _old_rate - 1;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      // 銅
      if (_old_rate > 16000) return _old_rate - 400;
      if (_old_rate > 15000) return _old_rate - 200;
      if (_old_rate > 14000) return _old_rate - 100;
      if (_old_rate > 13000) return _old_rate -  50;
      if (_old_rate > 12000) return _old_rate -  33;
      if (_old_rate > 11000) return _old_rate -  25;
      if (_old_rate > 10000) return _old_rate -  10;
      return _old_rate - 1;
      break;
    }
  }
  // 1:減らすタイプ
  function TitleStandAloneControl::calcConditionMeter1Sub(_old_rate, _maxGrade, _isWin) {
    // 増減結果を算出
    // [補足] 上限下限キャップは後続処理で実施する
    // maxグレードごとに処理
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金
      if (_old_rate <= 50000 - 5000) {
        if (_isWin) return _old_rate + 5000;
        return _old_rate - 1;
      }
      if (_isWin) return _old_rate + 1000;  // ここは銀の10倍
      return calcConditionMeter1Decrement(_old_rate, _maxGrade);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀
      if (_old_rate <= 30000 - 5000) {
        if (_isWin) return _old_rate + 5000;
        return _old_rate - 1;
      }
      if (_isWin) return _old_rate + 100;
      return calcConditionMeter1Decrement(_old_rate, _maxGrade);
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      // 銅
      if (_old_rate <= 10000 - 5000) {
        if (_isWin) return _old_rate + 5000;
        return _old_rate - 1;
      }
      if (_isWin) return _old_rate + 100;
      return calcConditionMeter1Decrement(_old_rate, _maxGrade);
      break;
    }
  }
  // 2:減らさないタイプ
  function TitleStandAloneControl::calcConditionMeter2WinPoint(_old_rate, _maxGrade) {
    // 勝利ポイントを算出
    // 増加結果を算出
    // 現グレードと、増加前の値、から算出
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
      // 銅
      if (_old_rate < 10000) return 3334;
      return 500;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀
      if (_old_rate < 30000) return 5000;
      return 500;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金
      if (_old_rate < 50000) return 5000;
      return 1000;
      break;
    default:
      return 0;
      break;
    }
  }
  // 2:減らさないタイプ
  function TitleStandAloneControl::calcConditionMeter2Sub(_old_rate, _maxGrade, _isWin, _trainingSuccessCount, _retryCount, _bombUseCount) {
    // 増加結果を算出

    // パラメータ算出
    local _winBase = calcConditionMeter2WinPoint(_old_rate, _maxGrade);
    local _winPer20 = _winBase / 20;

    local _winPoint = 0;
    if (_isWin) _winPoint = _winBase;
    local _trainingPoint = _trainingSuccessCount * _winPer20;
    local _perfectClearPoint = 0;
    if ((!_retryCount) && (!_bombUseCount)) _perfectClearPoint = _winPer20;

    // 加算
    local _new_rate = _old_rate + _winPoint + _trainingPoint + _perfectClearPoint;

    // グレードごと、メモリアル値に到達時に切り捨てる [補足] グレードごとにしないと、初回プレイ金get時に銅の処理が発生してバグる
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
      // 銅
      if (_new_rate > 10000 && _old_rate < 10000) _new_rate = 10000;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀
      if (                     _old_rate < 20000) _new_rate = 20000;  // [イメージ] 1999.9から500.0獲得時、2000.0で一度キャップ [目的] メモリアル銀の1回目を2000.0固定、3回目を3000.0固定とし、プレイヤーにわかりやすくする
      if (_new_rate > 30000 && _old_rate < 30000) _new_rate = 30000;  // [イメージ] 2999.9から500.0獲得時、3000.0で一度キャップ
      break;
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金
      if (                     _old_rate < 40000) _new_rate = 40000;
      if (_new_rate > 50000 && _old_rate < 50000) _new_rate = 50000;
      break;
    }

    return _new_rate;
  }
  function TitleStandAloneControl::calcConditionMeterCap(_new_rate, _maxGrade) {
    // 上限下限キャップ
    // maxグレードごと
    switch (_maxGrade) {
    case AC_CHALLENGE_CLEAR_GRADE_GOLD:
      // 金
      if (_new_rate < 40000) return 40000;
      if (_new_rate > 99999) return 99999;
      return _new_rate;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_SILVER:
      // 銀
      if (_new_rate < 20000) return 20000;
      if (_new_rate > 39999) return 39999;
      return _new_rate;
      break;
    case AC_CHALLENGE_CLEAR_GRADE_BRONZE:
    default:
      // 銅
      if (_new_rate <     0) return     0;
      if (_new_rate > 19999) return 19999;
      return _new_rate;
      break;
    }
  }
  function TitleStandAloneControl::calcConditionMeter(_challengeSelectNum, _fighterType, _old_rate, _maxGrade, _newGrade, _isWin) {
    // チョーシメーター算出
    //   仕様20180714 1:減らすタイプ
//    local _new_rate = calcConditionMeter1Sub(_old_rate, _maxGrade, _isWin);
    //   仕様20180715 2:減らさないタイプ
    local _new_rate = calcConditionMeter2Sub(_old_rate, _maxGrade, _isWin, m_dynamicTrainingSuccessCount, m_acChallengeRetryCount, m_acChallengeBombUseCount);
    // 上限下限キャップ
     _new_rate = calcConditionMeterCap(_new_rate, _maxGrade);
    return _new_rate;
  }
  function TitleStandAloneControl::decreaseAcChallengeConditionMeterAtAcChallengeOsaraiGameOver() {
    // 敗北時専用 ゲームオーバー時
    if (getStyle() != STYLE_1_AC_CHALLENGE) return;

    // [方針] シンプルにする。敗北確定時に減らしておくとか、開始の瞬間に減らしておくとか、はしない。テスト工数かかるので。そこまでやるメリットが薄い。ランキング対象外なので。
    local _idx = m_acChallengeIdx;
    local _fighterType = m_acChallengeFighterType;

    local _old_rate = hs_readAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CONDITION_METER);
    local _maxGrade = challengeGuiGetClearGrade(_idx, _fighterType);
    local _isWin = false;
    local _new_rate = calcConditionMeter(_idx, _fighterType, _old_rate, _maxGrade, 0, _isWin);
    hs_writeAcChallengeRecordParam(_idx, _fighterType, AC_CHALLENGE_R_CONDITION_METER, _new_rate);
  }

  // リトライremain回数 算出
  function TitleStandAloneControl::calcAcChallengeOsaraiRemainNumber(_idx) {
    if (_idx < 35) return 20;
    if (_idx < 42) return 20 * 2;
    if (_idx < 44) return 20 * 4;
    return 20;
  }
  // 到達率
  function calcAcChallengeMaxReachPercent() {
return 100;
//TODO

    // エリア内percent取得
    local _percent1area = g_emu_task.getRamValue(32, EXRAM_AC_CHALLENGE_MAX_REACH_PERCENT);
    // 通しかどうかでpercent加工
    switch (m_acChallengeIdx) {
    case AC_CHALLENGE_67_R1_STAGE1_OVERALL:
    case AC_CHALLENGE_68_R1_STAGE2_OVERALL:
    case AC_CHALLENGE_69_R1_STAGE3_OVERALL:
    case AC_CHALLENGE_70_R1_STAGE4_OVERALL:
    case AC_CHALLENGE_71_R1_STAGE5_OVERALL:
      // 通し 1ステージ内
      return calc1StagePercent(_percent1area);
      break;
    case AC_CHALLENGE_43_RB_STAGE1_5_OVERALL:
    case AC_CHALLENGE_43_RC_STAGE1_5_OVERALL:
      // 通し 1面～5面すべて
      {
        // [イメージ] 0～100% -> 0～20%
        local _percent1stage = calc1StagePercent(_percent1area);
        // [イメージ] 5面 80% + 0～20%
        return calcAllStagePercentBase() + (_percent1stage / 5);
      }
      break;
    default:
      return _percent1area;
      break;
    }
  }
  function calc1StagePercent(_percentArea) {
    // [イメージ] 0～100% -> 0～25% や、75～100%
    local _sceneId = getSceneId();  // getSceneId()を使う。ミス時か被弾時なので。
    // _div決定
    local _div = 1;
    if (_sceneId == SCENE_STAGE5) {
      switch (getRoundAndRoundType()) {
      case 0: _div = 6; break;  // 1周目   branch
      case 1: _div = 6; break;  // 表2周目 branch
      case 2: _div = 7; break;  // 裏2周目 branch + doom
      }
    } else {
      _div = 4;
    }
    // 算出
    // detail分類ごと
    switch (createSceneDetailModeValueSub(getSceneDetail())) {
    case SDSM_STAGE_TOP:      return                       _percentArea / _div ;   break;  // [イメージ] 0～100% -> 0～25%
    case SDSM_MID_BOSS:       return ((100 / _div) * 1) + (_percentArea / _div);   break;
    case SDSM_LAST_HALF:
      if (_sceneId == SCENE_STAGE5) {
        switch (getScnDtlBranch()) {
        case SCNDTL_BRANCH_1: return ((100 / _div) * 2) + (_percentArea / _div); break;
        case SCNDTL_BRANCH_2: return ((100 / _div) * 3) + (_percentArea / _div); break;
        case SCNDTL_BRANCH_3: return ((100 / _div) * 4) + (_percentArea / _div); break;
        }
      } else {
                              return ((100 / _div) * 2) + (_percentArea / _div);
      }
                                                                                  break;
    case SDSM_BOSS:
      if (_sceneId == SCENE_STAGE5) {
                              return ((100 / _div) * 5) + (_percentArea / _div); // branch [補足] _divによって、100/6*5 か、100/7*5 かが変わる
      } else {
                              return ((100 / _div) * 3) + (_percentArea / _div);
      }
                                                                                  break;
    case SDSM_DOOM:           return ((100 / _div) * 6) + (_percentArea / _div);  break;  // 裏2周目5面のみ到達
    default:
                              return 0;                                           break;  // 未到達
    }
  }
  function calcAllStagePercentBase() {
    switch (getSceneId()) { // getSceneId()を使う。シンプルに。ミス時か被弾時なので。
    case SCENE_STAGE1:  return  0;  break;
    case SCENE_STAGE2:  return 20;  break;
    case SCENE_STAGE3:  return 40;  break;
    case SCENE_STAGE4:  return 60;  break;
    case SCENE_STAGE5:  return 80;  break;
    default:            return  0;  break;  //未到達
    }
  }


// 以上、新ACチャレンジ ========================================================









// HISTORY SCORE 読み書き（の、ACチャレンジ専用のもの） ===============

  // 上位層から呼ばれる、historyScore読み書き

  // read
  function TitleStandAloneControl::hs_readAcChallengeRecord(_num, _fighterType) {
    // 当該場面の成績を取得する
    //winPrintf("hs_readAcChallengeRecord()\n");
    local _rIdx = hs_calcAcChallengeRecordIdx(_num, _fighterType);
    local _record = array(AC_CHALLENGE_R_SIZE, 0);
    local _i;
    for (_i = 0; _i < AC_CHALLENGE_R_SIZE; _i++) {
      _record[_i] = readHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _i);
    }
    //hs_dumpAcChallenge1Record(_record);
    return _record;
  }
  function TitleStandAloneControl::hs_calcAcChallengeRecordIdx(_num, _fighterType) {
    local _rIdx;
    _rIdx =   _fighterType * AC_CHALLENGE_R_NUM * AC_CHALLENGE_R_SIZE;  // [イメージ] 0 or 85*16
    _rIdx +=  _num * AC_CHALLENGE_R_SIZE; // [イメージ] +0,16,...,84*16
    return _rIdx;
  }
  function TitleStandAloneControl::hs_readAcChallengeRecordParam(_num, _fighterType, _idx) {
    local _rIdx = hs_calcAcChallengeRecordIdx(_num, _fighterType);
    local _param = readHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _idx);
    return _param;
  }
  // write
  function TitleStandAloneControl::hs_writeAcChallengeRecord(_num, _fighterType, _record) {
    winPrintf("hs_writeAcChallengeRecord()\n");
    local _rIdx = hs_calcAcChallengeRecordIdx(_num, _fighterType);
    local _i;
    for (_i = 0; _i < AC_CHALLENGE_R_SIZE; _i++) {
      winPrintf("%d ", _record[_i]);
      writeHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _i, _record[_i]);
    }
    winPrintf("\n");
  }
  function TitleStandAloneControl::hs_writeAcChallengeRecordParam(_num, _fighterType, _idx, _param) {
    local _rIdx = hs_calcAcChallengeRecordIdx(_num, _fighterType);
    writeHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _idx, _param);
  }
  // 加算
  function TitleStandAloneControl::hs_increaseAcChallengeRecordParam(_num, _fighterType, _idx) {
    local _rIdx = hs_calcAcChallengeRecordIdx(_num, _fighterType);
    local _param = readHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _idx);
    _param++;
    writeHistoryScore(HISTORY_SCORE_OFFSET_AC_CHALLENGE_R, _rIdx + _idx, _param);
  }
  // 以上が最下層のアクセサ。1レコード用と、1レコード内の1項目用とを、用途に応じて使い分けること

  // 全てプレイしたか
  function TitleStandAloneControl::hs_isAllPlayedAcChallenge() {
    local _i, _record, _fighterType;
    for (_fighterType = 0; _fighterType < AC_CHALLENGE_R_FT; _fighterType++) {
      for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
        _record = hs_readAcChallengeRecord(_i, _fighterType);
        if (!_record[AC_CHALLENGE_R_PLAY_COUNT]) return false;
      }
    }
    return true;
  }
  // ACチャレンジ アンロック率
  function TitleStandAloneControl::hs_calcAcChallengeUnlockPercent(_fighterType) {
    local _i, _record;
    local _cnt = 0;
    for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
      _record = hs_readAcChallengeRecord(_i, _fighterType);
      if (_record[AC_CHALLENGE_R_IS_UNLOCKED]) _cnt++;
    }
    local _percent = _cnt * 100 / AC_CHALLENGE_R_NUM;
    winPrintf("ACチャレンジ アンロック率 type[%d] [%d]%%\n", _fighterType, _percent);
    return _percent;
  }
  function TitleStandAloneControl::hs_calcOmakaseIdxByMinPlay(_fighterType) {
    // プレイ回数が最小の番号を得る
    local _i, _record, _playCount, _minPlayCount;
    local _minNum = 0;
    // 最小プレイ回数の初期値設定。先頭レコードから得る
    {
      _record = hs_readAcChallengeRecord(0, _fighterType);
      _minPlayCount = _record[AC_CHALLENGE_R_PLAY_COUNT];
    }
    // 最小プレイ回数をサーチ
    for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
      _record = hs_readAcChallengeRecord(_i, _fighterType);
      _playCount = _record[AC_CHALLENGE_R_PLAY_COUNT];
      if (_playCount < _minPlayCount) {
        _minPlayCount = _playCount;
        _minNum = _i;
        //winPrintf("■_minNum[%d]\n", _minNum);
      }
    }
    return _minNum;
  }
  function TitleStandAloneControl::hs_devAcChallengeAllLevelAc() {
    // 開発用 全場面の おすすめレベル を 9(AC) にする
    local _i, _record, _fighterType;
    for (_fighterType = 0; _fighterType < AC_CHALLENGE_R_FT; _fighterType++) {
      for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
        _record = hs_readAcChallengeRecord(_i, _fighterType);
        _record[AC_CHALLENGE_R_OSUSUME_DIFFICULTY] = 9;
        hs_writeAcChallengeRecord(_i, _fighterType, _record);
      }
    }
  }
  function TitleStandAloneControl::hs_dumpAcChallenge1Record(_record) {
    // 開発用 1件表示
    local _i;
    for (_i = 0; _i < AC_CHALLENGE_R_SIZE; _i++) {
      winPrintf("%d ", _record[_i]);
    }
    winPrintf("\n");
  }
  function TitleStandAloneControl::hs_dumpAcChallengeRecordList() {
    // 開発用 リスト表示
    local _i, _record;
    for (_fighterType = 0; _fighterType < AC_CHALLENGE_R_FT; _fighterType++) {
      winPrintf("_fighterType[%d]:", _fighterType);
      for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
        _record = hs_readAcChallengeRecord(_i, _fighterType);
        winPrintf("%02d:", _i);
        hs_dumpAcChallenge1Record(_record);
      }
    }
  }
  function TitleStandAloneControl::hs_dumpAcChallenge1RecordList(_col) {
    // 開発用 1カラム表示 ※全レコードの全機体タイプについて
    local _i, _record, _fighterType;
    for (_fighterType = 0; _fighterType < AC_CHALLENGE_R_FT; _fighterType++) {
      winPrintf("_fighterType[%d]:", _fighterType);
      for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
        _record = hs_readAcChallengeRecord(_i, _fighterType);
        winPrintf("%02d:%d\n", _i, _record[_col]);
      }
    }
  }

// 以上、HISTORY SCORE 読み書き（の、ACチャレンジ専用のもの） ===============




// 以下、プロトタイプ
// 追々、新ACチャレンジに移行してゆきます
// とはいえ、デバッグメニューで選ぶのは便利なので残すかも
//    便利な理由  attributeに記録されるので、同じ場所をテストと再起動繰り返すときに、GUI触らず、楽

/*
// プロトACチャレンジ画面 =============
  function TitleStandAloneControl::updateOmakaseIdx(_new) {
    // [注意] 未使用
    // [用途] おまかせモード。どのステージを遊ぶかを自動で決定する
    {
      local _add = m_osusumeLastAdd;
      if (_add > 0 && _new < 9) {
        // レベル上昇、かつ、レベルAC未満、の場合
        // 同じ場面を、上昇したレベルでプレイ
        return;
      }
    }

    // 上記以外の場合
    // 別の場面を選ぶ
    local _idx = hs_readEtc(HS_ETC_0_OMAKASE_IDX);

//    _idx = calcOmakaseIdxByAdd1(_idx);  // 単純に次の場面
    // [仕様] GUIでTYPE-Aを選んでいるときはTYPE-Aからのみ探す。機体変更が頻繁にあると操作感覚が頻繁に変わって、上達効率が落ちるので。
    _idx = hs_calcOmakaseIdxByMinPlay(m_acChallengeFighterType);  // プレイ回数が少ない場面

    hs_writeEtc(HS_ETC_0_OMAKASE_IDX, _idx);
  }
*/

  function TitleStandAloneControl::calcOmakaseIdxByAdd1(_idx) {
    // idxを1増やす。ラップアラウンドする
    _idx++;
    if (_idx >= AC_CHALLENGE_R_NUM) _idx = 0;
    return _idx;
  }

  function TitleStandAloneControl::calcAcChallengeIdxBySdssStart(_sdssStart) {
    // [用途] デバッグメニューで指定した場面を、idxに変換する
    local _i = 0;
    local _oSe;
    for (_i = 0; _i < AC_CHALLENGE_R_NUM; _i++) {
      _oSe = calcSdss2ByAcChallengeIdx(_i);
      if (equalsArray1(_oSe[0], _sdssStart)) return _i;
    }
    return AC_CHALLENGE_66_URA2_STAGE5_DOOM_B; // hitしなかった場合。仮仕様。目立つようdoomにしておく。想定としてはデバッグメニューでの指定ミス。
  }

  function TitleStandAloneControl::equalsArray1(_a, _b) {   // 1次元配列限定。2次元以上の場合は動作保証しない
    local _i;
    //winPrintf("equalsArray1() ");
    //winPrintf("len[%d], [%d]\n", _a.len(), _b.len());
    if (_a.len() != _b.len()) return false; // サイズ違いは違うとみなす
    for (_i = 0; _i < _a.len(); _i++) {
      //winPrintf("value[%d]:[%d], [%d]\n", _i, _a[_i], _b[_i]);
      if (_a[_i] != _b[_i]) return false;
    }
    return true;
  }
// 以上、プロトACチャレンジ画面 =============



// sceneDetailセレクト（細かい場面セレクト） ========================================================

  // [補足]
  //    対象
  //        ・プロトACチャレンジ
  //        ・デバッグメニューでの細かい場面セレクト ※ACチャレンジのフローを通らない

/*
  function TitleStandAloneControl::procSceneDetailSelect() {
    // プロトACチャレンジ開始 & デバッグ用細かい場面セレクト開始

    // ステートロード前の各種設定取得
    m_sceneDetailSelectRepeatMode = g_emu_task.getRamValue(32, EXRAM_SCENE_DETAIL_SELECT_REPEAT_MODE);  // [補足] ここで取得する必要がある。これ以降EXRAMはステートロードしたものに上書きされるので。
    m_roundSelectMode = g_emu_task.getRamValue(32, EXRAM_ROUND_SELECT_MODE);
    m_stageSelectMode = g_emu_task.getRamValue(32, EXRAM_STAGE_SELECT_MODE);
    m_sceneDetailSelectMode = g_emu_task.getRamValue(32, EXRAM_SCENE_DETAIL_SELECT_MODE);
    m_scnDtlBranchSelectMode = g_emu_task.getRamValue(32, EXRAM_SCNDTL_BRANCH_SELECT_MODE);
    // ステートロード
    loadSceneDetailSelect(m_roundSelectMode, m_stageSelectMode, m_sceneDetailSelectMode, m_scnDtlBranchSelectMode);
    // トロフィー
///    if (isProtoAcChallenge()) this.trophy_checkTrophyAtAcChallengePlayStart(); // [注意] ステートロードのあとにしないとDEMOチェックではじかれる
  }
*/


  // ステートロード
  function TitleStandAloneControl::dumpSdss(_sdss) {
    winPrintf("dumpSdss()[");
    local _i;
    for (_i = 0; _i < SDSS_NUM; _i++) {
      winPrintf("%d ", _sdss[_i]);
    }
    winPrintf("]\n");
  }

/*
  // プロトACチャレンジ開始用 & 開発用細かい場面セレクト用 ステートロード
  function TitleStandAloneControl::loadSceneDetailSelect(_roun2, _stage, _detailMode, _branch) {
    if (::is_cabinet_play()) return;  // 万一のため
    // [補足] PS4ははじかない。PS4でも採用予定で、かつ、メニューのデフォルトがOFFで、イベント発生せず、ここに到達しないため。
    //        「もろもろ実装したけど、ここでPS4をはじいてたから動かなかった」の防止。

    // idx決定
    if (m_sceneDetailSelectRepeatMode == SDSRM_OMAKASE) {
      // おまかせモードの場合

//      // 前回クリア時に更新された、おまかせ場面、を選ぶ
//      m_acChallengeIdx = hs_readEtc(HS_ETC_0_OMAKASE_IDX);

      // 固定する [目的] 1中ボスROM切り替えテスト効率化
      m_acChallengeIdx = AC_CHALLENGE_45_URA2_STAGE1_MIDBOSS_B; // AC_CHALLENGE_66_URA2_STAGE5_DOOM_B AC_CHALLENGE_01_R1_STAGE1_MIDBOSS_B AC_CHALLENGE_11_R1_STAGE3_BOSS_B AC_CHALLENGE_23_OMOTE2_STAGE1_MIDBOSS_B

      // HS_ETC_0_OMAKASE_IDX更新 [補足] 今後、未使用項目になる可能性がある。今は、内容がわかりやすいよう更新しておく
      hs_writeEtc(HS_ETC_0_OMAKASE_IDX, m_acChallengeIdx);
    } else {
      // デバッグメニューで指定したステージを選択
      m_acChallengeIdx = calcAcChallengeIdxBySdssStart( [_roun2, _stage, _detailMode, _branch] );
    }
    // プロトACチャレンジ成績
    hs_increaseAcChallengeRecordParam(m_acChallengeIdx, m_acChallengeFighterType, AC_CHALLENGE_R_PLAY_COUNT);

    // ロードステート用データ生成
    // プロトACチャレンジクリア判定用 目標の生成
    //    idxを元に生成する
    m_sdss2_acChallengeStartToEnd = calcSdss2ByAcChallengeIdx(m_acChallengeIdx);
    // [説明] sdss型  : SceneDetailSelectStruct
    // [説明] sdss2型 : sdssの配列、2要素
    local _sdss     = m_sdss2_acChallengeStartToEnd[0]; // start
    local _sdssEnd  = m_sdss2_acChallengeStartToEnd[1]; // end
    // 開発用 dump
    dumpSdss(_sdss);
    dumpSdss(_sdssEnd);
    // 上書きする [目的] おまかせクリア判定で使用する
    //    [補足] この関数を呼び出す前の更新はしない。呼び出し元が複数箇所あるので。
    //    [補足] 仮仕様 クリアするたびにこの関数が呼ばれて、そのたびに上書きが行われる
    m_roundSelectMode = _sdss[SDSS_0_ROUND];  // [補足] 同一ソース上にroundが「ステージ」「周回数」の2つの意味で存在するので注意
    m_stageSelectMode = _sdss[SDSS_1_STAGE];
    m_sceneDetailSelectMode = _sdss[SDSS_2_DETAIL];
    m_scnDtlBranchSelectMode = _sdss[SDSS_3_BRANCH];

    // difficulty
    //    [補足] ステートロードに影響しない。ステートロード後のEXRAMに影響する
    if (m_sceneDetailSelectRepeatMode == SDSRM_OMAKASE) {
      // おまかせモードの場合
      local _record = hs_readAcChallengeRecord(m_acChallengeIdx, m_acChallengeFighterType);
      m_acChallengeDifficulty = _record[AC_CHALLENGE_R_OSUSUME_DIFFICULTY];
      winPrintf("■レベル %d\n", m_acChallengeDifficulty + 1);
    } else {
      m_acChallengeDifficulty = 9;  // 仮仕様 非おまかせならアケ難度に固定
        // 追々、本番仕様を実装する : 本番仕様 : 「GUIから値を引き継ぐ」。画面仕様の仮イメージは「規定ボタン押しっぱならアケ難度にする」
    }

    // 各種初期化
    if (m_sceneDetailSelectRepeatMode == SDSRM_OMAKASE) {
      // おまかせ1回ごとに、ダイナミックトレーニング回数を0回にリセットする。[目的] 1つのおまかせ場面プレイ時に何回ダイナミックトレーニングしたか、を計測し、次のおまかせ場面の選択時に利用するため。
      initDynamicTraining();
    }

    // ロードステート
    loadSceneDetailSelectByFile(m_roundSelectMode, m_stageSelectMode, m_sceneDetailSelectMode, m_scnDtlBranchSelectMode);


    // load後のEXRAM更新
    //    [目的] sceneDetailSelect用セーブファイルを作成させない
    g_emu_task.setRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE, 0);
    //    [目的] 「この元プレイで生成されたおさらい」をプレイ時に、emu側EXRAMを参照して難度調整をするため
    //    [補足] attributeには持たせられない。場面ごとに独立した値であるため。
    g_emu_task.setRamValue(32, EXRAM_SCENE_DETAIL_SELECT_DIFFICULTY, m_acChallengeDifficulty);
    //    [目的] おさらい保存用。プレイ開始時間を、現在、つまり場面セレクトした時刻、とする。（こうしないと、場面セレクトデータを自動プレイでセーブしたときの時刻、つまり開発時の時刻になってしまいNG）
    writePlayStartTimeToExram();
    //    [目的] ROM切り替え用。 プロトACチャレンジは EXRAM_SCENE_DETAIL_SELECT_DIFFICULTY を元にROM切り替えするため。
    //    [注意] 開発用デバッグメニューのsdsでは、ROM切り替えしない。[例] superEasy開発中のsdsでは、ROM切り替えしない
    //            よって条件は、「プロトACチャレンジ」or「即おさらいプレイ（絆地獄モード）」時のみ、となる
    if (isProtoAcChallenge() || g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE) == PROTO_REWIND_MODE_OSARAI_PLAY) {
      winPrintf("EXRAM_ROM_CHANGE_EVENT_STATUS イベント発生\n");
      g_emu_task.setRamValue(32, EXRAM_ROM_CHANGE_EVENT_STATUS, EXRAM_EVENT_STATUS_FIRE);
    }
    // コメントアウトします。未使用になりました。
//    // 開発用 TYPE-B切り替えイベント発生
//    g_emu_task.setRamValue(32, EXRAM_FIGHTER_TYPE_A_TO_B_EVENT_STATUS, EXRAM_EVENT_STATUS_FIRE);


    // load後のRAM更新
    doInvincibleForTraining();
//    g_emu_task.setRamValue(8,  0x80FEDC, 60);  // 無敵 [目的] 敵弾があっても即死させない。使いやすくする

    // コメントアウト。むしろ画面中央のほうが使いやすい（ラインを上げやすい）感触
//    g_emu_task.setRamValue(16, 0x80FEA4, 0x1000); // 1pY座標 [目的] スタート位置に近い位置へ。使いやすくする
//    g_emu_task.setRamValue(16, 0x80FEA6, 0x1000); // 1pX座標 [目的] スタート位置に近い位置へ。使いやすくする

    // 直後にミスしてリワインド発動するとフリーズするので、それを防止する
    initRewindSaveData();
  }
*/

// 以上、sceneDetailセレクト（細かい場面セレクト） ========================================================




// もろもろ ========================

  function TitleStandAloneControl::isProtoAcChallenge() {
    if (!m_sceneDetailSelectMode) return false;     // 「プロトACチャレンジ」や「開発用ステージセレクト」でない場合
    if (m_sceneDetailSelectRepeatMode) return true; // OFFの場合は、「開発用のステージセレクト」とみなす。つまりプロトACチャレンジとみなさない
    return false;
  }


  // 場面クリア判定
  // [クリア対象] プロトACチャレンジrepeat(仮仕様)、プロトACチャレンジおまかせ
  function TitleStandAloneControl::createSdssFromNowSdsValue() {
    local _sdss = array(SDSS_NUM, 0);
    _sdss[SDSS_0_ROUND] = m_roundSelectMode;
    _sdss[SDSS_1_STAGE] = m_stageSelectMode;
    _sdss[SDSS_2_DETAIL] = m_sceneDetailSelectMode;
    _sdss[SDSS_3_BRANCH] = m_scnDtlBranchSelectMode;
    return _sdss;
  }


  function TitleStandAloneControl::calcOsusumeNewDifficulty(_old) {
    return 9;

    local _add = 0;
    switch (m_dynamicTrainingUseCount) {
    case 0:   _add = 1;   break; // ノーミス [補足] 非ダイナミックトレーニングの場合の仕様は省略。今後おまかせ時はダイナミックトレーニング固定の方向なので。
    //case 1:   _add = 0;   break;  // コメントアウト [理由] 1中ボスで難度を下げられるようにするため。1中ボスは2回以上のダイナミックトレーニングができない。なぜなら尺が短すぎるので。
    default:
      winPrintf("ダイナミックトレーニングが発動したため、おすすめ難度が下がります\n");
      _add = -1;
      break;
    }
    if (m_acChallengeBombUseCount) {
      // ボムを使った場合、-1にする。（たとえノーミスでも-1とする） [目的] ボム連発して1中ボスクリア時、難度を下げるようにするため
      winPrintf("ボムを使ったため、おすすめ難度が下がります\n");
      _add = -1;
    }
    m_osusumeLastAdd = _add;  // [用途] プロトACチャレンジおまかせ場面決定に利用
    local _newDifficulty = _old + _add;
    if (_newDifficulty > 9) _newDifficulty = 9;
    if (_newDifficulty < 0) _newDifficulty = 0;
    winPrintf("■新レベル %d (old[%d]add[%d])\n", _newDifficulty + 1, _old + 1, _add);
    return _newDifficulty;
  }


  function TitleStandAloneControl::omakaseClear() {
    // おまかせモード時のクリア処理
    // プロトACチャレンジおすすめ難度を更新する

    if (m_sceneDetailSelectRepeatMode != SDSRM_OMAKASE) return;

    // record更新
    {
      // historyScoreから取得する
      local _record = hs_readAcChallengeRecord(m_acChallengeIdx, m_acChallengeFighterType);
      // プロトACチャレンジおすすめ難度算出
      _record[AC_CHALLENGE_R_OSUSUME_DIFFICULTY] = calcOsusumeNewDifficulty(_record[AC_CHALLENGE_R_OSUSUME_DIFFICULTY]);
      // historyScoreへ記録する
      hs_writeAcChallengeRecord(m_acChallengeIdx, m_acChallengeFighterType, _record);

      // コメントアウト。プレイ開始時に選ぶようにしてみる。「トロフィー：全場面をプレイした」のテストがしやすい。
      // おすすめ場面更新
      //updateOmakaseIdx(_record[AC_CHALLENGE_R_OSUSUME_DIFFICULTY]);
    }
  }

/*
  function TitleStandAloneControl::checkProtoSceneDetailSelectRepeat() {
    // クリア判定
    // [対象機能] プロトACチャレンジ  ※おさらい（絆のかけらプレイ）は対象外
    // [前提] sceneDetail または branch が変化したら呼ばれる
    if (!isPlaying()) return; // demo中
    if (!isProtoAcChallenge()) return; // プロトACチャレンジでない場合
    if (m_oldSceneDetail == SCENEDETAIL_WARNING) return;  // プロトACチャレンジ開始時の場合
    if (m_oldSceneDetail == SCENEDETAIL_DEMO) return;
    if (m_isOsaraiPlaying) return; // ダイナミックトレーニング時はクリアするまで、場面クリアとみなさない
      // TODO ↑言葉がわかりづらい。あとでリファクタする（今は関数を別nutへ切り出し中なのでやめとく）
      //    m_isOsaraiPlayingの意味は、以下両方である
      //      ・ダイナミックトレーニング中
      //      ・絆のかけらプレイ中（おさらいモード中）
      //      その理由は、上記 osarai は「ステートセーブデータを使ったフロー全般」を示すからである。
      //      対策は、 上記 osarai の名称を変更する。
      //      名称の候補は検討中。osarai 以外の文言にする予定、そうすれば、title_standalone_osarai.nut がわかりやすい。

    // 一つ前の場面
    local _detailModePrev = createSceneDetailModeValueSub(g_emu_task.getRamValue(32, EXRAM_PREV_SCENE_DETAIL)); // [注意] EXRAM_PREV_SCENE_DETAIL を使う場合は福井に連絡ください。
    local _branchPrev = g_emu_task.getRamValue(32, EXRAM_PREV_SCNDTL_BRANCH); // [注意] EXRAM_PREV_SCNDTL_BRANCH を使う場合は福井に連絡ください。

    // 目標場面
    local _detailModeEnd  = m_sdss2_acChallengeStartToEnd[1][SDSS_2_DETAIL];
    local _branchEnd      = m_sdss2_acChallengeStartToEnd[1][SDSS_3_BRANCH];

    // [注意] プロトACチャレンジ開始直後にもここまで到達する。なぜならステートがsceneDetail変化イベントfire中なので。

    //if (equalsArray1(m_sdss_old, m_sdss2_acChallengeStartToEnd[1])) {
    if ((_detailModePrev == _detailModeEnd) && (_branchPrev == _branchEnd)) {
      // 1つ前の場面が、クリア対象場面な場合
      // [注意] この分岐は「1面全体」などの場合に必要。

      winPrintf("プロトACチャレンジ クリア対象となる場面をクリアしました\n");
      // ダイアログ [AC CHALLENGE CLEAR]
      dispDialogOsarai(DialogTestRingIn);
      // おまかせ時の専用クリア処理
      omakaseClear();
      // 仮仕様
      //    おまかせ時は、次の場面に進む。
      //    そうでない場合は、場面の最初からプレイしなおし。
      //    本番仕様は、チャレンジ選択画面に戻る想定。
      loadSceneDetailSelect(m_roundSelectMode, m_stageSelectMode, m_sceneDetailSelectMode, m_scnDtlBranchSelectMode);
    } else {
      winPrintf("プロトACチャレンジ まだクリア対象場面のクリアではありません detailPrev[%d]end[%d] branchPrev[%d]end[%d]\n", _detailModePrev, _detailModeEnd, _branchPrev, _branchEnd);
    }
  }
*/
// 以上、もろもろ ==============


// プレイ中、毎フレーム呼ばれます
  function TitleStandAloneControl::SaveStateForRewind() {
//    if (isNormalStyle()) return;
    if (!(isAcChallengeStyle() || isOsaraiStyle())) return;

    if (!isEnableProtoRewindByPlatform()) return;

//開始直後かを知りたい、カウンタとしても利用する
    m_rewind_slot_count++;
    if (m_rewind_slot_count >= 30000) m_rewind_slot_count -= 6000;

    if (m_rewind_slot_count % AC_CHALLENGE_REWIND_INTERVAL) return;

    m_rewind_slot = (m_rewind_slot + 1) % (AC_CHALLENGE_REWIND_SLOT_NUM_USE);

    saveProtoRewindOrOsaraiByMemory(AC_CHALLENGE_REWIND_SLOT_OFFSET + m_rewind_slot);
  }

//ダイナミックトレーニング開始用ステートNoの計算
  function TitleStandAloneControl::calcMissRewindStateNum() {
    local _n = AC_CHALLENGE_REWIND_INTERVAL;
    local _use_slot_num = AC_CHALLENGE_REWIND_SLOT_NUM_USE;
    local _rewind_count = 300 / _n;//5秒前

    if (_rewind_count >= m_rewind_slot_count / _n) _rewind_count = m_rewind_slot_count / _n - 1 -1;

    return AC_CHALLENGE_REWIND_SLOT_OFFSET + ((m_rewind_slot + (_use_slot_num) - _rewind_count) % (_use_slot_num));
  }

  function TitleStandAloneControl::ACChallengeRewind(_to_slot = -1 , _osarai = false) {
//    if (isNormalStyle()) return;
    if (!(isAcChallengeStyle() || isOsaraiStyle())) return;
    if (!isEnableProtoRewindByPlatform()) return;

    local _n = AC_CHALLENGE_REWIND_INTERVAL;
    local _rewind_slot = m_rewind_slot;
    local _rewind_to_slot = _to_slot;
    local _use_slot_num = AC_CHALLENGE_REWIND_SLOT_NUM_USE;
/////    local _rewind_count = (300 / _n) - 1;
//    local _rewind_count = (300 / _n);

    local _rewind_count = ((300 + _n - 1) / _n);

    if (_to_slot == -1) {

//開始直後の補正
      if (m_rewind_slot_count / _n < _rewind_count) _rewind_count = (m_rewind_slot_count / _n) - 1;
    } else {
      if (_rewind_slot < _rewind_to_slot)
        _rewind_count = _rewind_slot + _use_slot_num - _rewind_to_slot ;
      else 
        _rewind_count = _rewind_slot - _rewind_to_slot ;

/////      if (_rewind_count > 1) _rewind_count--;
    }
//printf("\n_rewind_slot = %d _rewind_to_slot = %d _rewind_count = %d\n\n\n",_rewind_slot ,_rewind_to_slot, _rewind_count);

    local _up = 1;
//    if (_rewind_count > 120) {      if (_rewind_count % 2) _rewind_count--;      _up = 2;    }

    // 新規ジングル演奏 ACチャレ
    ::g_menu_sound._play_se("se_esprade_ac_challenge_rewind_start",null);
    wait();

    if (m_rewind_dialog) m_rewind_dialog.rewindStart();

    ::g_emu_task.pauseSound();
    for (local i = 0;i < _rewind_count;i += _up) {
      local _slot = (m_rewind_slot + (_use_slot_num) - i) % (_use_slot_num);
//printf("_slot = %d\n",_slot);
      loadProtoRewindOrOsaraiByMemory(AC_CHALLENGE_REWIND_SLOT_OFFSET + _slot);
//リワインド中、メータ表示を逆にしました
      if (m_rewind_dialog) m_rewind_dialog.rewindCount(100 - (i * 100 / _rewind_count));

      wait();
    }

    // 新規ジングル演奏 ACチャレ
    ::g_menu_sound._stop_se("se_esprade_ac_challenge_rewind_start");

    if (_osarai) return;

    DoRewindAfter();
  }

  function TitleStandAloneControl::DoRewindAfter() {
    // 新規ジングル演奏 ACチャレ
    playSeReady();

//ダイアログをReady表示にして終了
    ::g_emu_task.pause = true;
    for (local i = 0;i < 90;i++ ) {
//READY中、メータ表示を逆にしました
      if (m_rewind_dialog) m_rewind_dialog.rewindEnd(100 - ( (89 - i) * 100 / 89));
      wait();
    }
    if (m_rewind_dialog) m_rewind_dialog = null;
    ::g_emu_task.pause = false;

    ::g_emu_task.restartSound();
  }

  function TitleStandAloneControl::playSeReady() {
    // 新規ジングル演奏 ACチャレ
    switch (m_acChallengeFighterType) {
    case FIGHTER_TYPE_YUUSUKE: ::g_menu_sound._play_se("se_esprade_ac_challenge_ready1",null); break;
    case FIGHTER_TYPE_JB:      ::g_menu_sound._play_se("se_esprade_ac_challenge_ready2",null); break;
    case FIGHTER_TYPE_IRORI:   ::g_menu_sound._play_se("se_esprade_ac_challenge_ready3",null); break;
    }
  }

