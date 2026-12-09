


// おさらい
//  ・フロー制御（開始～クリア）
//  ・プレイリスト作成（おまかせボタン）
//  ・おさらい付帯情報の読み書き（HISTORY SCORE） ※フロー制御とプレイリスト作成用

// 目次
//    新おさらい ========================================================
//    HISTORY SCORE 読み書き（の、おさらい専用のもの） ===============
//    ACチャレンジ中のダイナミックトレーニングと共用 ========================================================
//    プロトおさらい専用（といいつつダイナミックトレーニング共用もある） ========================================================

const OSARAI_SCENE_1_3 = 36;

// 新おさらい ========================================================

//おさらい開始前の準備
  function TitleStandAloneControl::StartUpToOsaraiStyle() {
    local _gamemode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
    if (GameMode.ARCADE != _gamemode) {
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).set_index( "GameMode", GameMode.ARCADE );
      pause_main_gamemode_set_preset(GameMode.ARCADE);//bgmはここで設定される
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

  // フロー開始
  function TitleStandAloneControl::startOsaraiFlowByMenu(_idx) {
    printf("start : osarai\n");

    // プレイリスト作成
    createOsaraiPlayListFor1osarai(_idx); // 1つのおさらい

    m_osaraiPlayListIdx = 0;
    m_osaraiBombUseCount = 0;
    m_acChallengeOsaraiRemainNumber = 20; // おさらいはどれも10秒なのでリトライ20回固定にします

    // おさらいロードをメニューではなくフローで行うようにします
    local _num = getNowOsaraiNumber();  // ステート番号（表示番号とは別）

//おさらいステートのロード
    local _ret = loadStateOsarai(_num);

    // おさらいフロー内、1つのおさらいフロー開始（開始～ミス～クリア）
    if (_ret) {
      setupOsarai1flow();
      m_osarai_start = false; //おさらい開始したため、falseにします

//やり直し回数のリセット
      m_osaraiRetryUseCount = 0;

      m_rewind_slot = 0;
      m_rewind_slot_first = 0;
      m_rewind_slot_count = 0;
//      m_rewind_slot_count = AC_CHALLENGE_REWIND_INTERVAL - 1;

      m_challenge_failure = false;

      // トロフィー
      trophy_checkTrophyAtOsaraiPlayStart(); // [注意] ステートロードのあとにしないとDEMOチェックではじかれる [補足] ダイナミックトレーニング開始時は、このトロフィーは獲得しない

      // [目的] 絆育成開始回数など
      saveOsaraiBattleHistoryAtStart(_num);

      // おさらいプロトで使っていたもの [目的] 移行の参考に、コメントで残しておきます
      //::g_emu_task.setAttribute("x-rewind", PROTO_REWIND_MODE_OSARAI_PLAY);                 // TODO 今後、x-style による制御を全て実装したら、削除します
      //::g_emu_task.setRamValue(32, EXRAM_PROTO_REWIND_MODE, PROTO_REWIND_MODE_OSARAI_PLAY); // TODO 今後、x-style による制御を全て実装したら、削除します
      //m_isOsaraiPlaying = true;                                                             // TODO 今後、x-style による制御を全て実装したら、削除します
    }
//初回フロー開始時だけはロード失敗時なにもせず、戻ります

    // ログ 開発用
////    devPrintfRecordAtStartOsarai(_num);
  }

  // フロー開始
  //    おさらいフロー内、1つのおさらいフロー開始（開始～ミス～クリア）
  function TitleStandAloneControl::setupOsarai1flow() {
    // style
    //          [補足] loadStateOsarai()後に必須。attributeがロードステートで上書きされるので。
    ::g_emu_task.setAttribute("x-style", STYLE_2_OSARAI);

    // 制限時間
    setOsaraiRemainTime();

    // 無敵
    doInvincibleForTraining();
//    g_emu_task.setRamValue(8, 0x80FEDC, 60);  // 無敵 [目的] 敵弾があっても即死させない。使いやすくする

    m_osarai_success = false;
  }

  // ミスの瞬間
  //  （非ダイナミックトレーニング時）
  function TitleStandAloneControl::onJustMissAtOsarai() {
    if (m_acChallengeOsaraiRemainNumber <= 0) return;//m_acChallengeOsaraiRemainNumberがデクリメントされる前

    m_rewind_dialog = DialogOsaraiRewind();
    m_rewind_dialog.init(0);
  }

  // ミス
  function TitleStandAloneControl::onMissAtOsarai() {
    winPrintf("■onMissAtOsarai おさらい No.%d ミス\n", getNowOsaraiNumber() + 1);
    if (checkAcChallengeOsaraiGameOver()) return;

//やり直し回数
    m_osaraiRetryUseCount++;

    // ダイアログ [MISS]
    // コメントアウト。今は文字不明なダイアログが2連続で表示されて混乱するので。
    //dispDialogOsarai(DialogTestRingIn);

//リワインド、固定で最初へ
    ACChallengeRewind(0,true);
    m_rewind_slot = 0;
    m_rewind_slot_first = 0;
    m_rewind_slot_count = AC_CHALLENGE_REWIND_INTERVAL - 1;

    // 同じおさらい開始
    local _idx = getNowOsaraiNumber();
    loadStateOsarai(_idx);  // [補足] エラーハンドリングしない。プロトメニューと違い、存在しないおさらいはありえないので。
    setupOsarai1flow();

    DoRewindAfter();
  }

  // 成功チェック
  // プレイ中、毎フレーム呼ばれます
  // [注意] ダイナミックトレーニング時は別途チェックとします。osaraiの文言をできるだけダイナミックトレーニングから外して、わかりやすくします。
  function TitleStandAloneControl::checkOsaraiSuccess() {
    if (!isOsaraiStyle()) return;

    m_osaraiRemainTime--;
    if (m_osaraiRemainTime <= 0) {
      // 規定時間を生き抜いた場合
      m_osaraiRemainTime = 0;
      // おさらい成功
      procOsaraiSuccess();
    }
  }

  // 成功
  function TitleStandAloneControl::procOsaraiSuccess() {
    winPrintf("■おさらい No.%d 成功\n", getNowOsaraiNumber());

    // 新規ジングル演奏 ACおさらい
    // おさらいクリア ※ACチャレクリアと共有
    ::g_menu_sound.on_se("se_esprade_ac_challenge_clear");

    // ダイアログ [SUCCESS]
//    dispDialogOsarai(DialogTestRingIn);

    // 成績セーブ
    saveOsaraiHeadAtClear(getNowOsaraiNumber());

    // トロフィー
    this.trophy_checkTrophyAtOsaraiClear();

    // プレイリスト
    m_osaraiPlayListIdx++;
    if (m_osaraiPlayList.len() >= 2) {
      // TODO おまかせボタンと接続した場合は、↑この条件ではなく、「おまかせボタンからの起動」を条件にすること
      // おまかせボタン
      if (m_osaraiPlayListIdx >= m_osaraiPlayList.len()) {  // [イメージ] idx:1, len():1 ならALLクリア
        // ALLクリア
        // [仕様] 絆のかけら選択画面に戻る
        // [仮実装] 同じおさらいプレイリストを引き続き遊ぶ
        m_osaraiPlayListIdx = 0;

//おさらいポーズメニュー要求
        m_title_need_pause = true;
        m_osarai_success = true;
        return;
      } else {
//成功ダイアログ（まだ仮のまま）
        dispDialogOsarai(DialogTestRingIn);
      }
    } else {
      // 1つのみのおさらい
      // クリア
      // [仕様] ダイアログを出す
      // [仮実装] 同じおさらいを遊ぶ
      m_osaraiPlayListIdx = 0;

//おさらいポーズメニュー要求
      m_title_need_pause = true;
      m_osarai_success = true;
      return;
    }

    // おさらい開始
    local _num = getNowOsaraiNumber();
    loadStateOsarai(_num);
    setupOsarai1flow();

//やり直し回数のリセット
    m_osaraiRetryUseCount = 0;
  }


  // subroutines

  // ログ 開発用
  function TitleStandAloneControl::devPrintfRecordAtStartOsarai(_stateNum) {
    winPrintf("絆ポイント累計[%d]\n", osaraiGuiGetKizunaPoint());
////    winPrintf("キャラアンロック状態[%d]\n", osaraiGuiGetCharUnlockStatus());
    winPrintf("絆表示番号[%d]\n", osaraiGuiGetKizunaDispNum(_stateNum));
    winPrintf("エリア番号（仮称）[%d]\n", osaraiGuiGetAreaNum(_stateNum));
    winPrintf("自機タイプ & カラー4色ずつ[%d]\n", osaraiGuiGetFighterTypeAndColor(_stateNum));
    winPrintf("PLAY SIDE[%d]\n", osaraiGuiGetPlaySide(_stateNum));
    winPrintf("クリアグレード[%d]\n", osaraiGuiGetClearGrade(_stateNum));
    winPrintf("スコア[%d]\n", osaraiGuiGetScore(_stateNum));
    winPrintf("残機[%d]\n", osaraiGuiGetStock(_stateNum));
    winPrintf("残ボム[%d]\n", osaraiGuiGetBomb(_stateNum));
    winPrintf("日時（ミスの瞬間）[%d]\n", osaraiGuiGetMissTimeStamp(_stateNum));
    winPrintf("手ほどきA もらえる絆ポイントA[%d]\n", osaraiGuiGetProcureKizunaPointA(_stateNum, osaraiGuiGetClearGrade(_stateNum)));
    winPrintf("手ほどきB もらえる絆ポイントB[%d]\n", osaraiGuiGetProcureKizunaPointB(_stateNum, osaraiGuiGetClearGrade(_stateNum)));
    // ログ 絆ランキング登録用データの取得のテスト
    devPrintfBattleHistory();
  }
  function TitleStandAloneControl::devPrintfBattleHistory() {
    // BATTLE HISTORY を参照する、絆ランキング登録用関数 テスト
    winPrintf("アケモード到達地点[%d]\n", osaraiRankingRegisterGetReachedScene());
    winPrintf("絆育成開始回数[%d]\n", osaraiRankingRegisterGetKizunaStartCount());
    winPrintf("絆のかけら獲得回数[%d]\n", osaraiRankingRegisterGetKizunaPieceCount());
    winPrintf("アケモードボス撃破数累計[%d]\n", osaraiRankingRegisterGetBossDefeatCount());
    winPrintf("国情報[%d]\n", osaraiRankingRegisterGetCountry());
    winPrintf("絆ポイント累計[%d]\n", osaraiRankingRegisterGetKizunaPoint());
  }

  // プレイリスト作成
  // おさらい1回選択用
  //    選んだステージ1つのみのリストを作成する
  function TitleStandAloneControl::createOsaraiPlayListFor1osarai(_idx) {
    m_osaraiPlayList = [_idx];
  }
  function TitleStandAloneControl::createOsaraiPlayListForMulOsarai() {
    hs_createOsaraiPlayList();
  }

  // 制限時間
  function TitleStandAloneControl::setOsaraiRemainTime() {
    //    10秒
    //    [イメージ] 「5秒生き残ったあと、さらに5秒生き抜く」（クボタさんのテスト結果より）
    m_osaraiRemainTime = 60 * 10;
  }

  // ロードステート
  // [補足] ダイナミックトレーニングでも使う//使わないようになりました
  function TitleStandAloneControl::loadStateOsarai(_value) {
//おさらい用セーブとしてステートIDOSARAI_STATEPACK=5を使用、セッティング変化によるセーブを行いません
    local res = ::load_state_data(_value,OSARAI_STATEPACK,false);
    if (!res) {
//ステートセーブだけ消された場合、おさらいロードできない状況があります、データの整合性をとる必要あり
      printf("[ERROR] at loadStateOsarai _value:[%d]", _value);
    }

//セッティングサウンド内容の反映
    ::g_emu_task.setAttribute("s-bgm_vol", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM"));
    ::g_emu_task.setAttribute("s-se_vol" , ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE"));
    ::g_emu_task.setAttribute("s-sound_eq5", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_0());
    ::g_emu_task.setAttribute("s-sound_eq4", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_1());
    ::g_emu_task.setAttribute("s-sound_eq3", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_2());
    ::g_emu_task.setAttribute("s-sound_eq2", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_3());
    ::g_emu_task.setAttribute("s-sound_eq1", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_eq_4());

    // 開発用
    hs_dumpOsarai1HeadList();
    return res;
  }

  // おさらい番号
  function TitleStandAloneControl::getNowOsaraiNumber() {
    // [目的] m_protoOsaraiNumber を使わず、変数構成をシンプルにする
    // [前提] おまかせボタンなし時は、リストは1件である
    return m_osaraiPlayList[m_osaraiPlayListIdx];
  }

  function TitleStandAloneControl::getStyle() {
    // TODO replay時の考慮をする。異styleのreplayを再生する場合があるか -> なさそう
    //local _style = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "Style" );  // こっちだと0
    local _style = ::g_emu_task.getAttribute("x-style");
    // ログ
    //winPrintf("■getStyle()[%d]■\n", _style);
    return _style;
  }
  function TitleStandAloneControl::isOsaraiStyle() {
    local _style = getStyle();
    if (_style == STYLE_2_OSARAI) return true;
    return false;
  }



  // おさらいセーブ
  // 「絆のかけら取得（準備）」
  //  ・ステートを残します  ※ストレージに書き込まれるのは、このあと、プレイ終了時に「おさらいバックアップ」のタイミング
  //  ・本番用です
  //  [タイミング] ミス時
  function TitleStandAloneControl::saveAndLoadOsaraiAtMissEtc() {
    if (getPlay1p2pType() == PLAY_1P_2P_TYPE_LOCAL_COOP) return;  // 二人同時はおさらいセーブしません

    local _num = calcProtoAutoRewindOrOsaraiLoadNum();

    if (m_osarai_slot == null) m_osarai_slot = 0; // fail safe おさらい記録がアーケードのリプレイ記録あり時に限定された

printf("protoRewind copy[%d -> %d] : ", _num, PROTO_REWIND_SLOT_NUM + m_osarai_slot);
    if ( m_osarai_slot < OSARAI_HEAD_NUM) {//実際に使うおさらいの数でチェック
      if ( BinaryUtil.Struct2Struct( g_state_struct_rewind[PROTO_REWIND_SLOT_NUM + m_osarai_slot], g_state_struct_rewind[_num]) ) {
printf("copy OK\n\n");
winPrintf("■おさらいをメモリにセーブしました m_osarai_slot[%d]■\n\n", m_osarai_slot);
        writeOsaraiHeadToBuf(m_osarai_slot);  // 付帯情報をbufへ書き込み
        m_osarai_slot++;
      } else {
printf("copy fail\n\n");
      }
    }

    return;
  }



  // おさらいバックアップ
  // 「絆のかけら取得」
  //  おさらい用に残されたステートをバックアップにセーブします
  //    ※残されたステートを1つずつ、ロードしてストレージに書き込みます
  //  [タイミング] プレイ終了時
  function TitleStandAloneControl::SaveOsaraiSaveData() {
    local _isPaused = ::g_emu_task.pause; // 呼び出し元でpauseされていなかった場合のみ、pause設定と解除を行う
    if (!_isPaused) ::g_emu_task.pause = true;

    ::g_emu_task.visible = false;

    saveProtoRewindOrOsaraiByMemory(0);
    for (local _i = 0;_i < m_osarai_slot;_i++) {
      loadProtoRewindOrOsaraiByMemory(PROTO_REWIND_SLOT_NUM + _i);
      local _statePackSlot = calcOsaraiSaveStatePackSlot();


//さきにバックアップステートデータに付帯情報追加
      hs_saveOsaraiHeadFromBuf(_i, _statePackSlot); // 付帯情報をHISTORY SCOREへ保存 [注意] この時点ではまだHISTORY SCOREはストレージに保存されていない
      ::save_state_data(_statePackSlot, OSARAI_STATEPACK);//おさらい用セーブは5
//トレーニングはメモリーにコピーして使用するようになりました      m_slotForDynamicTraining = _statePackSlot;    // [前提] ACチャレンジ中の被弾時のおさらいセーブは、m_osarai_slot は 1 つまり1つだけ保存。即時、バックアップにセーブ。
    }

    // バトルヒストリー
    battleHistory_add(HISTORY.TOTAL_MEMORY, m_osarai_slot);


    // オマカセエリア（絆育成）更新 [目的] 獲得直後のおさらいをオマカセで遊べるようにするため
    updateOsaraiOmakaseArea();

    m_osarai_slot = 0;
    loadProtoRewindOrOsaraiByMemory(0);

    ::g_emu_task.visible = true;

    winPrintf("■おさらいをストレージにセーブしました■\n\n");  
    // TODO history scoreストレージ保存も明示的に行うようにする予定。でないとsave_state_data()と同期が取れない。同期が取れないとアプリ再起動後バグる
    //winPrintf("■おさらい付帯情報をストレージにセーブしました■\n\n");  

    if (!_isPaused) ::g_emu_task.pause = false;
  }

  // おさらい付帯情報
  // [用途] 保存時の空きエリア管理、選択画面で表示、プレイリスト作成
  // 付帯情報の初期化
  function TitleStandAloneControl::createInitOsaraiHeadBuf() {
    local _head = array(OSARAI_HEAD_SIZE, 0);
    m_osaraiHeadBuf = array(OSARAI_HEAD_NUM, _head);
    return m_osaraiHeadBuf;
  }
  // 付帯情報の生成
  // [補足] 被弾直後に呼ばれる
  function TitleStandAloneControl::createOsaraiHead() {
    winPrintf("■■createOsaraiHead()■■\n");
    local _saveTimestampTime = Time.now().tolocal();
    local _saveTimestampInt  = _saveTimestampTime.tointeger();  // 型指定ミス防止のため（Squirrelは型検査ないので）
      // ↑32bit intで保存すると2038年問題があるので注意。2038年より前や 64bit intならOK
    winPrintf("_saveTimestamp[%d][%02d:%02d]\n", _saveTimestampInt, _saveTimestampTime.hour, _saveTimestampTime.min);

    local _playStartTimestampInt = readPlayStartTimeFromExram();
    //if (isAcChallengeStyle()) _playStartTimestampInt = m_acChallengeStartByMenuTimeInt; // [目的] ACチャレンジはEXRAMのプレイ開始時刻は使えないので。なぜならそれは「開発時にACチャレンジ用のステート記録した時刻」なので。

    // おさらいheader
    local _head = array(OSARAI_HEAD_SIZE, 0);
    _head[OSARAI_HEAD_0_IS_USED]            = 1;  // [注意] boolでなくintにする。シリアライズ上は型は保存されず、saveしてloadされるとboolも0になるので。そしてboolに数値演算するとSquirrelは落ちるので。(旧isClear、現clearCountで根の深いバグの温床になった)
    _head[OSARAI_HEAD_1_SAVE]               = _saveTimestampInt;
    _head[OSARAI_HEAD_3_START]              = _playStartTimestampInt;

    _head[OSARAI_HEAD_6_AREA]               = getMotionNumFromSceneDetail();

    _head[OSARAI_HEAD_7_FIGHTER_AND_COLOR]  = getFighterTypeForRanking();
    _head[OSARAI_HEAD_8_PLAY_SIDE]          = getPlaySideForRanking();
    _head[OSARAI_HEAD_A_STOCK]              = getGadgetPlayerLifeForRanking();
    _head[OSARAI_HEAD_B_BOMB]               = getGadgetPlayerBarrierForRanking();
    _head[OSARAI_HEAD_C_SCORE]              = getScoreForRanking();
    winPrintf("おさらいheader[%d, %d, %d, %d]\n", _head[OSARAI_HEAD_0_IS_USED], _head[OSARAI_HEAD_1_SAVE], _head[OSARAI_HEAD_2_CLEAR_COUNT], _head[OSARAI_HEAD_3_START]);
    return _head;
  }

  function TitleStandAloneControl::getMotionNumFromSceneDetail() {
// 到達場面 ランキング登録用 モーション変数値を返す関数
    local _stage = getStage_n();//1,2,3面区別用
    local _scene = 0;
//キャラとルートから、ランキングに表示するモーション変数値に変換して渡します
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:
    case SCENEDETAIL_DEMO:
    case SCENEDETAIL_PLAYER_SELECT:
      break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
      _scene = _stage * 12 + 1;
      break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
      _scene = _stage * 12 + 2;
      break;
    case SCENEDETAIL_STAGE_A_C_TRIP:
      _scene = _stage * 12 + 3;
      break;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      _scene = _stage * 12 + 4;
      break;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
      _scene = _stage * 12 + 5;
      break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
      _scene = _stage * 12 + 6;
      break;
    case SCENEDETAIL_STAGE_B_C_TRIP:
      _scene = _stage * 12 + 7;
      break;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      _scene = _stage * 12 + 8;
      break;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
      _scene = _stage * 12 + 9;
      break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
      _scene = _stage * 12 + 10;
      break;
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      _scene = _stage * 12 + 11
      break;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      _scene = _stage * 12 + 12;
      break;
    case SCENEDETAIL_STAGE4A_TRIP:      _scene = 37;      break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:              _scene = 38; break;
    case SCENEDETAIL_STAGE4C_TRIP:                  _scene = 39; break;
    case SCENEDETAIL_STAGE4BOSS:                    _scene = 40; break;
    case SCENEDETAIL_STAGE4CLEAR:                   _scene = 40; break;
    case SCENEDETAIL_STAGE5A1_TRIP:                  _scene = 41; break;
    case SCENEDETAIL_STAGE5A2_TRIP:                  _scene = 42; break;
    case SCENEDETAIL_STAGE5A3_TRIP:                  _scene = 43; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:              _scene = 44; break;
    case SCENEDETAIL_STAGE5C_TRIP:                  _scene = 45; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:              _scene = 46; break;
    case SCENEDETAIL_STAGE5BOSS:                    _scene = 47; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:             _scene = 47; break;
    case SCENEDETAIL_ENDING:
    case SCENEDETAIL_GAME_OVER:
    case SCENEDETAIL_NAME_ENTRY:
      break;
    }

    return _scene;
  }

  function TitleStandAloneControl::getMotionAreaNoFromArea(_area) {
    if (_area == 0) return 0;

    local _ret = 0;
    if (_area <= OSARAI_SCENE_1_3) {
      _ret = ((_area - 1) % 12) + 1;
    } else {
      _ret = (_area - 1) - OSARAI_SCENE_1_3 + 13;

/*
      if (_ret == 18) _ret = 19;
      else if (_ret == 19) _ret = 20;
      else if (_ret == 20) _ret = 17;
*/
    }
    return _ret;
  }

  function TitleStandAloneControl::getMotionStageNoFromArea(_area) {
    if (_area == 0) return 0;

    local _ret = 0;
    if (_area <= OSARAI_SCENE_1_3) {
      _ret = ((_area - 1) / 12) * 4 + ((_area - 1) % 4) + 1;
    } else {
      _ret = ((_area - 1) - OSARAI_SCENE_1_3) + 13;
    }
    return _ret;
  }


  // 付帯情報をバッファへ
  function TitleStandAloneControl::writeOsaraiHeadToBuf(_slot) {
    local _head = createOsaraiHead();
    m_osaraiHeadBuf[_slot] = _head;
  }
  // 付帯情報をhistory scoreへ
  function TitleStandAloneControl::hs_saveOsaraiHeadFromBuf(_src, _dest) {
    local _head = m_osaraiHeadBuf[_src];  // srcは、プレイごとに、0,1,2...
    hs_writeOsarai1Head(_dest, _head);    // destは、0～29のうち、空きか古いもの
  }

  // おさらい付帯情報用
  // プレイ開始時刻
  function TitleStandAloneControl::writePlayStartTimeToExram() {
    // [呼び出しタイミング]
    //    isPlaying開始時 [補足] この1フレ後にリスタート用ステートセーブがされる。なのでリスタートしてもOK。
    //    ACチャレンジ開始時
    //    [補足] 即おさらいプレイ開始時は呼び出し不要。使わないので。
    // [内容] 現在時刻をEXRAMに保存する [補足] Squirrel上の時刻。ほかのEXRAMと違い、emu内の完結値ではなく、Squirrelからデータが入る。特殊。注意。
    // [目的] ステートロードをまたいでもOKなようEXRAMに格納する
    local _time = Time.now().tolocal();
    local _timeInt = _time.tointeger();
    winPrintf("■writePlayStartTimeToExram()[%d][%02d:%02d]\n■", _timeInt, _time.hour, _time.min);
    g_emu_task.setRamValue(32, EXRAM_PLAY_START_TIME, _timeInt);
  }
  function TitleStandAloneControl::readPlayStartTimeFromExram() {
//    local _timeInt = g_emu_task.getRamValue(32, EXRAM_PLAY_START_TIME);
    local _timeInt = 1;
    if (!_timeInt) {
      winPrintf("■\n■ERROR EXRAMにプレイ開始時刻が記録されていません\n■\n■\n"); // 発生しない想定
    }
    return _timeInt;
  }

  function TitleStandAloneControl::calcOsaraiSaveStatePackSlot() {
    // 空き場所を探して決定
    local _slot = hs_calcEmptyOsaraiAreaNumber()
    //winPrintf("空きslot[%d]\n", _slot);
    return _slot;
  }

  // 成績セーブ
  //  開始時
  function TitleStandAloneControl::saveOsaraiBattleHistoryAtStart(_num) {
    // 絆のかけら付帯情報
    // プレイ回数
    hs_increaseOsaraiHead(_num, OSARAI_HEAD_5_PLAY_COUNT)

//おさらい状況のアップデート
    osaraiGuiUpdateKakeraNewPlayedNum();
  }
  //  クリア時
  function TitleStandAloneControl::saveOsaraiHeadAtClear(_stateNum) {
    // クリア直前グレード取得
    local _nowGrade = osaraiGuiGetClearGrade(_stateNum);
    // クリア回数を加算
    hs_increaseOsaraiHead(_stateNum, OSARAI_HEAD_2_CLEAR_COUNT);
    // ノーボムクリア回数を加算
    if (!m_osaraiBombUseCount) {
      hs_increaseOsaraiHead(_stateNum, OSARAI_HEAD_4_NO_BOMB_CLEAR_COUNT);
    }
    // クリアでもらえるグレード取得
    local _newGrade = osaraiGuiGetClearGrade(_stateNum);
    // オマカセエリア（絆育成）更新
    updateOsaraiOmakaseArea();


    // 絆ポイントを加算
    local _add = 0;
    if (_newGrade == ITEM_DROP_RANK_GOLD)    _add = osaraiGuiGetProcureKizunaPointGold(_stateNum, _nowGrade);
    if (_newGrade == ITEM_DROP_RANK_SILVER)  _add = osaraiGuiGetProcureKizunaPointSilver(_stateNum, _nowGrade);
    // ログ
    winPrintf("saveOsaraiHeadAtClear grade[%d]->[%d] 絆ポイント[%d]増加\n", _nowGrade, _newGrade, _add);
    {
      local _kizunaPoint = osaraiGuiGetKizunaPoint();
      _kizunaPoint += _add;
      hs_writeEtc(HS_ETC_1_KIZUNA_POINT, _kizunaPoint);
    }
    m_osarai_last_kizuna_point_add = _add;
  }
  // オマカセエリア（絆育成） 更新
  function TitleStandAloneControl::updateOsaraiOmakaseArea() {
    //  [補足] ほかの情報が一通り更新されてから、それを元に、「次のオマカセエリア」を算出します
    //  [注意] 絆のカケラ獲得処理 SaveOsaraiSaveData() からも呼ばれます
    hs_writeEtc(HS_ETC_3_OSARAI_OMAKASE_IDX, calcOsaraiOmakaseArea());
  }
  // オマカセエリア（絆育成） 算出
  function TitleStandAloneControl::calcOsaraiOmakaseArea() {
    // おさらいheadリスト作成
    local _stateNumIdx = OSARAI_HEAD_SIZE;
    local _stateHeads = [];
    local _v, _rec;
    for (_v = 0; _v < OSARAI_HEAD_NUM; _v++) {
      _rec = hs_readOsarai1Head(_v);
      if (_rec[OSARAI_HEAD_0_IS_USED]) {
        // 存在する場合
        _rec.append(_v);                          // ステート番号付与。OSARAI_HEAD のarray を拡張し、+OSARAI_HEAD_SIZE をステート番号とする
        _rec.append(osaraiGuiGetClearGrade(_v));  // クリアグレード付与。+OSARAI_HEAD_SIZE+1 をクリアグレードとする
        _stateHeads.append(_rec);
      }
    }

    // 0件の場合、ダミー値を返却 [補足] 初回プレイでノーミス表裏2周クリアのとき発生
    if (!_stateHeads.len()) {
      winPrintf("■■■絆のカケラが0件です■■■\n");
      return 0;
    }

    // ソート
    _stateHeads.sort(sortOsaraiOmakaseArea);

    // ログ ソート結果
    winPrintf("■■■オマカセエリア（絆育成）算出 ソート結果■\n");
    local _v;
    for (_v = 0; _v < _stateHeads.len(); _v++) {
      winPrintf("%d ", _stateHeads[_v][_stateNumIdx]);
    }
    winPrintf("■\n");

    // ソートして先頭に来るエリアレコードの、エリア番号を返却
    // [前提] 0件以上存在すること
    return _stateHeads[0][_stateNumIdx];
  }
  // ソート
  function TitleStandAloneControl::sortOsaraiOmakaseArea(_a, _b) {
    // 第1ソート条件 : プレイ回数 昇順
    local _i = OSARAI_HEAD_5_PLAY_COUNT;
         if (_a[_i] < _b[_i]) { return -1; }
    else if (_a[_i] > _b[_i]) { return  1; }
    else {
        // 第2ソート条件 : クリアグレード 昇順
        local _i = OSARAI_HEAD_SIZE + 1;  // クリアグレードの意味
             if (_a[_i] < _b[_i]) { return -1; }
        else if (_a[_i] > _b[_i]) { return  1; }
        else {
            // 第3ソート条件 : カケラ取得timestamp 降順
            local _i = OSARAI_HEAD_1_SAVE;
                 if (_a[_i] < _b[_i]) { return  1; }  // 降順
            else if (_a[_i] > _b[_i]) { return -1; }
            else {
              return 0;
            }
        }
    }
  }



// 以上、新おさらい ========================================================





// HISTORY SCORE 読み書き（の、おさらい専用のもの） ===============

  // 上位層から呼ばれる、historyScore読み書き
//ステートセーブデータにおさらい領域（4BYTE*64）を確保して読み書きするようにしました
  function TitleStandAloneControl::hs_readOsarai1Head(_num) {
//printf("hs_readOsarai1Head _num = %d ",_num);
    local _seg_type = ::get_state_segment(OSARAI_STATEPACK);
    local _struct_statedata = ::get_backup_control().get_backup_struct(_seg_type);
    local _data = _struct_statedata.root["_00_data"][_num].root._10_osarai_data;

    local _head = array(OSARAI_HEAD_SIZE, 0);
    for (local _i = 0; _i < OSARAI_HEAD_SIZE; _i++) {
      _head[_i] = _data[_i];
//printf("%d ",_head[_i]);
    }
//printf("\n\n");
    return _head;

/*
    local _i, _idx;
    local _head = array(OSARAI_HEAD_SIZE, 0);
    //winPrintf("hs_readOsarai1Head() _num[%d] : ", _num);
    for (_i = 0; _i < OSARAI_HEAD_SIZE; _i++) {
      _idx = _num * OSARAI_HEAD_SIZE + _i;
      _head[_i] = readHistoryScore(HISTORY_SCORE_OFFSET_OSARAI_HEAD, _idx);
      //winPrintf("%d ", _head[_i]);
    }
    //winPrintf("\n");
    return _head;
*/
  }
  function TitleStandAloneControl::hs_writeOsarai1Head(_num, _head) {
//printf("hs_writeOsarai1Head _num = %d ",_num);
    local _seg_type = ::get_state_segment(OSARAI_STATEPACK);
    local _struct_statedata = ::get_backup_control().get_backup_struct(_seg_type);
    local _data = _struct_statedata.root["_00_data"][_num].root._10_osarai_data;
    for (local _i = 0; _i < OSARAI_HEAD_SIZE; _i++) {
      _data[_i] = _head[_i];
//printf("%d ",_head[_i]);
    }
//printf("\n\n");

/*
    local _i, _idx;
    for (_i = 0; _i < OSARAI_HEAD_SIZE; _i++) {
      //winPrintf("%d ", _head[_i]);
      _idx = _num * OSARAI_HEAD_SIZE + _i;
      writeHistoryScore(HISTORY_SCORE_OFFSET_OSARAI_HEAD, _idx, _head[_i]);
    }
    //winPrintf("\n");
*/
  }
  // 1項目だけ読み書き
  //    ※メンテしやすくするため、あくまでも「一時的に_headを取得し、その中の1項目のみ読み書き」としておく
  function TitleStandAloneControl::hs_readOsarai1HeadParam(_num, _idx) {
    local _head = hs_readOsarai1Head(_num);
    return _head[_idx]
  }
  // 一覧表示
  function TitleStandAloneControl::hs_dumpOsarai1HeadList() {
    local _head, _num, _isUsed;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      _isUsed = _head[OSARAI_HEAD_0_IS_USED];
      if (_isUsed) {
        winPrintf(" %03d:[%d %d %d %d]\n", _num, _head[0], _head[1], _head[2], _head[3]);
      }
    }
  }
  // 空きエリア算出
  //  最初に見つけた空きエリアを返却する。なので初回起動時の返り値は0。
  function TitleStandAloneControl::hs_calcEmptyOsaraiAreaNumber() {
    local _head, _num, _isUsed;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      _isUsed = _head[OSARAI_HEAD_0_IS_USED];
      if (!_isUsed) {
        //winPrintf("hs_calcEmptyOsaraiAreaNumber() 関数内_num[%d]\n", _num);
        return _num;
      }
    }
    // 全て埋まっていた場合、保存日付が最古のエリアを返却する
    return hs_calcOldestSaveOsarai();
  }
  // 「保存日付」が最古のもののエリア番号を取得する
  //    [補足] テスト済み。100個以上セーブでテストした。
  function TitleStandAloneControl::hs_calcOldestSaveOsarai() {
    local _head, _num;
    local _min = 2147483648 - 1;  // 2^31 - 1 : 2038年
    local _oldestAreaNum = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (_head[OSARAI_HEAD_1_SAVE] < _min) {
        _min = _head[OSARAI_HEAD_1_SAVE];
        _oldestAreaNum = _num;
      }
    }
    return _oldestAreaNum;
  }
  // 「保存日付」が最新のもののエリア番号を取得する
  //    つまり「最後に保存したおさらい」の番号を得る
  function TitleStandAloneControl::hs_calcNewestSaveOsarai() {
    local _head, _num;
    local _max = 0;
    local _newestAreaNum = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (_head[OSARAI_HEAD_1_SAVE] > _max) {
        _max = _head[OSARAI_HEAD_1_SAVE];
        _newestAreaNum = _num;
      }
    }
    return _newestAreaNum;
  }
  // 更新
  function TitleStandAloneControl::hs_updateOsaraiHead(_num, _idx, _value) {
    local _head = hs_readOsarai1Head(_num);
    _head[_idx] = _value;
    hs_writeOsarai1Head(_num, _head);
  }
  // 加算
  function TitleStandAloneControl::hs_increaseOsaraiHead(_num, _idx) {
    local _head = hs_readOsarai1Head(_num);
    //winPrintf("hs_increaseOsaraiHead()  _num[%d]_idx[%d]\n", _num, _idx);
    //winPrintf("_head[_idx] [%d] typeof[%s]\n", _head[_idx], typeof(_head[_idx]));
    _head[_idx]++;
    hs_writeOsarai1Head(_num, _head);
  }
  // 1つ以上「未クリアおさらい」が存在するか
  function TitleStandAloneControl::hs_existsOsaraiNotCleared() {
    local _head, _num;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (    _head[OSARAI_HEAD_0_IS_USED]
          &&  !(_head[OSARAI_HEAD_2_CLEAR_COUNT])
      ) {
        return true;
      }
    }
    return false;
  }
  // クリア済おさらいの数を得る
  function TitleStandAloneControl::hs_countClearedOsarai() {
    local _head, _num;
    local _count = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (    _head[OSARAI_HEAD_0_IS_USED]
          &&  _head[OSARAI_HEAD_2_CLEAR_COUNT]
      ) {
        _count++;
      }
    }
    return _count;
  }
  // 未クリアおさらいのうち最新の「プレイ開始日付」を取得する
  function TitleStandAloneControl::hs_calcNewestStartOsarai() {
    local _head, _num;
    local _max = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (    _head[OSARAI_HEAD_0_IS_USED]
          &&  !(_head[OSARAI_HEAD_2_CLEAR_COUNT])
          &&  (_head[OSARAI_HEAD_3_START] > _max)
      ) {
        _max = _head[OSARAI_HEAD_3_START];
      }
    }
    return _max;
  }
  // クリア回数最小のおさらいの「プレイ開始日付」を取得する
  function TitleStandAloneControl::hs_calcMinimumClearedOsarai() {
    local _head, _num;
    local _min = 2147483648 - 1;  // 2^31 - 1 : 2038年
    local _start = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if (    _head[OSARAI_HEAD_0_IS_USED]
          &&  (_head[OSARAI_HEAD_2_CLEAR_COUNT] < _min)
      ) {
        _min    = _head[OSARAI_HEAD_2_CLEAR_COUNT];
        _start  = _head[OSARAI_HEAD_3_START];
      }
    }
    // [補足] _startが0な場合は、おさらい0件。この処理の前後で対処する想定
    return _start;
  }
  // プレイリスト作成
  function TitleStandAloneControl::hs_createOsaraiPlayList() {
    local _list = [];
    local _count = 0; // リスト行数
    local _start; // プレイ開始日付

    if (!hs_existsOsaraiNotCleared()) {
      // 未プレイが1件以上存在しない場合
      _start = hs_calcMinimumClearedOsarai(); // 最小クリア回数のもの
    } else {
      _start = hs_calcNewestStartOsarai();    // 未クリアのうち直近のもの
    }

    //winPrintf("おさらいプレイリスト: ");
    local _head, _num, _isUsed;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      //winPrintf("おさらいnum[%d]:used[%d]\n", _num, _head[OSARAI_HEAD_0_IS_USED]);
      if (!_head[OSARAI_HEAD_0_IS_USED]) continue;
      // プレイ開始日付の同じものを対象にする
      if (_head[OSARAI_HEAD_3_START] != _start) {
        //winPrintf("(2回め以降 時刻相違 %d: %d %d)", _num, _head[OSARAI_HEAD_3_START], _start);
        continue;
      }
      // リスト追加
      _list.append(_num);
      //winPrintf("%d ", _num);
      _count++;
    }
    //winPrintf("\n");

    if (!_count) {
      // 0件の場合
      // 到達しない想定。おさらい選択画面で、0件の場合、おさらい開始できないようにする予定
      printf("[ERROR] at hs_createOsaraiPlayList()\n");
      _list = [0];
    }

    m_osaraiPlayList = _list;
  }

  // 指定インデックスのおさらいが存在するか？
  function TitleStandAloneControl::hs_isExistOsarai(_idx) {
    local _head = hs_readOsarai1Head(_idx);
    if (_head[OSARAI_HEAD_0_IS_USED]) return true;

    return false;
  }

  // 指定インデックスから次のおさらいインデックス
  function TitleStandAloneControl::hs_getOsaraiNext(_idx) {
    local _head, _num;
    for (_num = 1; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head((_idx + _num) % OSARAI_HEAD_NUM);
      if (_head[OSARAI_HEAD_0_IS_USED]) return (_idx + _num) % OSARAI_HEAD_NUM;
    }

    // 0件の場合、引数をそのまま返す
    return _idx;
  }

  // おさらいの数を得る
  function TitleStandAloneControl::hs_countOsarai() {
    local _head, _num;
    local _count = 0;
    for (_num = 0; _num < OSARAI_HEAD_NUM; _num++) {
      _head = hs_readOsarai1Head(_num);
      if ( _head[OSARAI_HEAD_0_IS_USED] ) _count++;
    }
    return _count;
  }


// 以上、HISTORY SCORE 読み書き（の、おさらい専用のもの） ===============



// 以降、プロトおさらい（旧おさらい）
// 追々、新おさらいに移行してゆきます


// ACチャレンジ中のダイナミックトレーニングと共用 ========================================================

  // おさらい利用可能か
  function TitleStandAloneControl::isEnableOsaraiByPlatform() {
    if (::is_cabinet_play()) return false;
    return true;
  }

  // おさらい利用可能か
  // 1箇所でのみ呼ばれています
  function TitleStandAloneControl::isEnableOsaraiSaveByGameFlow() {

/*
//TODO
    // 開発用 バグ発見用
    if (!readPlayStartTimeFromExram()) {
      winPrintf("■\n■おさらいセーブしません。プレイ開始時間がEXRAMに記録されていませんでした。\n■\n■\n");
      return false;
    }
*/

    // ACチャレンジ・絆育成中は、おさらい保存しない
    if (isOsaraiStyle()) return false;
    if (isAcChallengeStyle()) return false;
    if (isRoomMissionStyle()) return;//ゲームモードではじかれるが念のため

    switch (getGameMode()) {
    case GAME_MODE_0_ARCADE:
      // BattleHistory記録できない場合は、おさらい保存しない
      //  [例] クイックロード後、リプレイ再生中、クイックロードでリプレイ記録が途切れた後、コンティニュー後
      if (!battleHistory_isRecordableBattleHistory()) return false;
      // 記録できるなら、おさらい保存する
      return true;
      break;
    // アケ以外のゲームモードではおさらい保存しない
    case GAME_MODE_1_SUPER_EASY:
    case GAME_MODE_2_PREMIUM:
    case GAME_MODE_3_CUSTOM:
    default:
      return false;
      break;
    }
  }

  // プロトおさらいセーブ
  // 「絆のかけら（仮称）取得」
  // ・Windows版用として作ったものです
  // ・saveOsaraiData() 内にて付帯情報を保存しています
  //    TODO saveOsaraiData() 内の付帯情報保存処理を、関数化して切り出して、saveAndLoadOsaraiAtMissEtc() 側にも入れる
  function TitleStandAloneControl::saveAndLoadProtoOsaraiAtMissEtc() {
    local _isPaused = ::g_emu_task.pause; // 呼び出し元でpauseされていなかった場合のみ、pause設定と解除を行う
    if (!_isPaused) ::g_emu_task.pause = true;
    ::g_emu_task.visible = false;

    // 現在状況をセーブして
    saveProtoOsaraiTmpByFile();
    // リワインド用をロードして
    loadProtoAutoRewindData();
    // それを、おさらいデータとしてセーブして
    saveOsaraiData();
    // 現在状況をロードする
    loadProtoOsaraiTmpByFile();

    ::g_emu_task.visible = true;
    if (!_isPaused) ::g_emu_task.pause = false;
  }

// 以上、ACチャレンジ中のダイナミックトレーニングと共用 ========================================================




// プロトおさらい専用（といいつつダイナミックトレーニング共用もある） ========================================================

  // -- ↓ここから、上位層からイベントをトリガーとして呼ばれるもの。機種と設定で分岐するもの。
  //    「呼ばれた際に非おさらいモードなら処理しない」もの

  // 初期化
  // isPlaying開始時に呼ばれます
  // [注意] 設定に関わらず有効。おさらい保存のため。
  function TitleStandAloneControl::initOsaraiSave() {
    if (!isEnableOsaraiByPlatform()) return false;
    m_isOsaraiPlaying = false;
    writePlayStartTimeToExram();

//おさらいデータ保存スロットのクリア
// TODO 0～29をプロト同様に算出します、プレイをまたぎます、おさらい付帯情報を元にします（プロトから移植予定）
//  最終的には、 history score を元に、アクセサで取得する方式になる想定でいます
    m_osarai_slot = 0;
  }

  // 初期化
  // 1面開始時に呼ばれます、リスタート対策
  function TitleStandAloneControl::initOsaraiSlot() {
    if (!isEnableOsaraiByPlatform()) return;

//おさらいデータ保存スロットのクリア
    m_osarai_slot = 0;
  }

  // おさらいプレイ開始
  // WARNING時と、ゲームオーバー時と、ミス時(自動その場おさらい時)、に呼ばれます
  function TitleStandAloneControl::startOsaraiPlay() {
    if (!isOsaraiSaveOrPlayMode()) return;
    m_isOsaraiPlaying = true;
    initProtoOsaraiNumber();
    startProtoOsarai1osarai();
  }
  // おさらいプレイ残り時間表示
  // 定期イベントで呼ばれます
  function TitleStandAloneControl::dispOsaraiRemainTime() {
    if (!isOsaraiSaveOrPlayMode()) return;
    if (!m_isOsaraiPlaying) return;
    winPrintf("おさらい No.%d (%d回目) あと %d秒 生き抜け！(それをあと%d回 成功せよ)\n", m_protoOsaraiNumber + 1, m_dynamicTraining1ClearCount + 1, m_osaraiRemainTime / 60, calcOsaraiTargetCount() - m_dynamicTraining1ClearCount);
  }
  function TitleStandAloneControl::calcOsaraiTargetCount() {
    switch (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE)) {
    case PROTO_REWIND_MODE_OSARAI_PLAY:
      return PROTO_OSARAI_PLAY_TARGET_COUNT;
    default:
      return PROTO_OSARAI_SONOBA_TARGET_COUNT;
    }
  }
  // おさらい成功チェック
  // プレイ中、毎フレーム呼ばれます
  function TitleStandAloneControl::checkProtoOsaraiSuccess() {
    // ログ
    //winPrintf("■■[%d] [%d] [%d]■■\n", isOsaraiSaveOrPlayMode(), m_isOsaraiPlaying, m_osaraiRemainTime);

    if (!isOsaraiSaveOrPlayMode()) return;
    if (!m_isOsaraiPlaying) return;
    m_osaraiRemainTime--;
    if (m_osaraiRemainTime <= 0) {
      // 規定時間を生き抜いた場合
      m_osaraiRemainTime = 0;
      // おさらい成功
      procProtoOsaraiSuccess();
    }
  }
  // 機種と設定が、簡易自動おさらいモードか、おさらいプレイモードか
  function TitleStandAloneControl::isOsaraiSaveOrPlayMode() {
    if (!isEnableOsaraiByPlatform()) return false;
    if (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE) == PROTO_REWIND_MODE_OSARAI) return true;
      // ↑ 簡易自動おさらい。保存とプレイ両方
    if (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE) == PROTO_REWIND_MODE_OSARAI_PLAY) return true;
      // ↑ おさらいプレイ。プレイのみ
    if (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE) == PROTO_REWIND_MODE_OSARAI_SONOBA) return true;
      // ↑ 自動その場おさらい。保存とプレイ両方
    return false;
  }

  // -- ここまで、上位層からイベントをトリガーとして呼ばれるもの。機種と設定で分岐するもの。


  // ステートセーブ
  // おさらいデータをsaveし、カウントを進めます
  function TitleStandAloneControl::saveOsaraiData() {
    // 保存エリアの決定
    local _num = hs_calcEmptyOsaraiAreaNumber();
    // ステートセーブ
    saveProtoOsaraiByFile(_num);
    // おさらいheader作成、保存
    local _head = createOsaraiHead();
    hs_writeOsarai1Head(_num, _head);
    winPrintf("■おさらい No.%d 保存しました\n", _num + 1);
  }



  // ステートロード
  // おさらいデータをloadし、目標時間をリセットします
  // numberは「プレイ対象number」
  function TitleStandAloneControl::loadOsaraiData() {
    loadProtoOsaraiByFile(m_protoOsaraiNumber);
    // 規定時間
    setOsaraiRemainTime();
    // ダイアログ
    winPrintf("■おさらい No.%d スタート\n", m_protoOsaraiNumber + 1);
    dispDialogOsarai(DialogPauseReady);
  }
  function TitleStandAloneControl::dispDialogOsarai(_fnc) {
    // READYダイアログ
    local _isPaused = ::g_emu_task.pause; // 呼び出し元でpauseされていなかった場合のみ、pause設定と解除を行う
    if (!_isPaused) ::g_emu_task.pause = true;
    ::g_emu_task.visible = false;

    ::g_emu_task.pause = true;
    local _ready = _fnc();
    _ready.init();
    _ready.exec();
    _ready = null;

    ::g_emu_task.visible = true;
    if (!_isPaused) ::g_emu_task.pause = false;
  }

  // おさらいフロー
  // ダイナミックトレーニングモード時の、プレイ開始時の初期化
  // isPlaying開始時に呼ばれる
  function TitleStandAloneControl::initDynamicTraining() {
    // [補足] プレイ終了後にRESETせず再プレイした場合用
    // [補足] 今後、ダイナミックトレーニングはACチャレンジ専用にする可能性があるので、不要になるかも
    m_dynamicTrainingUseCount = 0;
    m_acChallengeBombUseCount = 0;
  }
  // おさらい1つ開始
  function TitleStandAloneControl::startProtoOsarai1osarai() {
    m_dynamicTraining1ClearCount = 0;
    loadOsaraiData();
  }
  // おさらい1つ成功（規定時間生き抜いた）
  function TitleStandAloneControl::procProtoOsaraiSuccess() {
    winPrintf("■おさらい No.%d 成功 %d回目\n", m_protoOsaraiNumber + 1, m_dynamicTraining1ClearCount + 1);
    // ダイアログ [SUCCESS]
    dispDialogOsarai(DialogTestRingIn);

    m_dynamicTraining1ClearCount++;
    if (m_dynamicTraining1ClearCount < calcOsaraiTargetCount()) {
      // 規定回数未満、生き抜いた場合
      // 再おさらい
      loadOsaraiData();
      return;
    }
    // 以降、規定回数生き抜いた場合
    procProtoOsaraiClear();
  }
  // おさらい1つクリア（規定回数生き抜いた）
  function TitleStandAloneControl::procProtoOsaraiClear() {
    winPrintf("■おさらい No.%d クリア\n", m_protoOsaraiNumber + 1);
    // ダイアログ [CLEAR]
    // コメントアウト。今は文字不明なダイアログが3つ出てしまって混乱するので。
    //dispDialogOsarai(DialogTestRingIn);

    // クリア回数を加算
    hs_increaseOsaraiHead(m_protoOsaraiNumber, OSARAI_HEAD_2_CLEAR_COUNT);
    // トロフィー
    this.trophy_checkTrophyAtOsaraiClear();

    // 次のおさらい or ALLクリア
    switch (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE)) {
    case PROTO_REWIND_MODE_OSARAI_SONOBA: // ダイナミックトレーニング
      // ALLクリア
      procProtoOsaraiAllClear();
      break;
    default:
      m_osaraiPlayListIdx++;
      if (m_osaraiPlayListIdx >= m_osaraiPlayList.len()) {  // [イメージ] idx:1, len():1 ならALLクリア
        // ALLクリア
        m_osaraiPlayListIdx = 0;
        procProtoOsaraiAllClear();
      } else {
        // 次のおさらい開始
        m_protoOsaraiNumber = getOsaraiNumberFromOsaraiPlayList(m_osaraiPlayListIdx);
        startProtoOsarai1osarai();
      }
      break;
    }
  }
  function TitleStandAloneControl::getOsaraiNumberFromOsaraiPlayList(_idx) {
    // アクセサ
    // [目的] 0件検知をここに集約する

    if (!m_osaraiPlayList.len()) {
      // おさらい0件の場合
      winPrintf("■おさらいプレイリストが0件です。おさらいを保存するときは、CONTROLLER SETTINGSでボタン設定をさわるなどして明示的にセーブしてください、でないと、おさらいhead(付帯情報)がHISTORYに記録されず、おさらい0件のままです■");
      winPrintf("■ERROR : おさらいプレイリストが0件なので次の行でSquirrelが落ちます。0件のときは、おさらいプレイ（絆地獄モード）以外のモードをプレイしてください。製品版ではGUIで先に判定するので、ここには到達しません。詳しくはソースをみてください。■");
      // [補足] 製品版では、ここに到達しない。絆のかけら選択画面の初期処理で、「おさらい0件なのでアケ・スーパーイージー・アレンジモードをプレイしてね」を表示して、
      //        SUPER MODE画面（仮称）に戻るので。
      // [補足] フローが破綻した状態なので、
      //        ここは落とすしかない。
      //        なぜなら、もしここで0を返却しても、存在しないおさらいを指定した状態であり、異常動作をするだけだし、emuをリセットしても同じ状態の繰り返しなので。なおすには、デバッグ起動画面まで戻ってやりなおす。
    }

    return m_osaraiPlayList[_idx];
  }
  function TitleStandAloneControl::initProtoOsaraiNumber() {
    switch (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE)) {
    case PROTO_REWIND_MODE_OSARAI_SONOBA:
      // ダイナミックトレーニングの場合
      // 最後に保存したおさらいをプレイ開始
      m_protoOsaraiNumber = hs_calcNewestSaveOsarai();
      break;
    default:
      // リスト先頭からプレイ開始
      m_osaraiPlayListIdx = 0;
      m_protoOsaraiNumber = getOsaraiNumberFromOsaraiPlayList(m_osaraiPlayListIdx);
      break;
    }
  }
  function TitleStandAloneControl::procProtoOsaraiAllClear() {
    // おさらいALLクリア
    winPrintf("■おさらい ALLクリア\n");
    switch (g_emu_task.getRamValue(32, EXRAM_PROTO_REWIND_MODE)) {
    case PROTO_REWIND_MODE_OSARAI:
    case PROTO_REWIND_MODE_OSARAI_PLAY:
      // ダイアログ [ALL CLEAR]
      // コメントアウト。今は文字不明なダイアログが3つ出てしまって混乱するので。
      //dispDialogOsarai(DialogTestRingIn);

      // 仮仕様
      //    初期値に戻して、永遠におさらい
      //    TODO ALLクリア時の仕様を決める
      initProtoOsaraiNumber();
      startProtoOsarai1osarai();
      break;
    case PROTO_REWIND_MODE_OSARAI_SONOBA:
      // おさらい終了し、ゲーム本編に戻り、続行
      m_isOsaraiPlaying = false;
      // ACチャレンジ + 場面リピート + その場おさらいで、おさらい中からおさらいクリアになったら、場面クリアとみなす
      checkSceneDetailSelectRepeat();
      break;
    }
  }


// 以上、プロトおさらい専用（といいつつダイナミックトレーニング共用もある） ========================================================


  function TitleStandAloneControl::OsaraiKizunaPointRegistRanking() {
    // アップロード用の構造体を生成
    local _replay_path = conv_path(STRUCT_REPLAY_PATH);
    local _rsc = Resource();
    _rsc.load(_replay_path);
    while (_rsc.loading) wait(0);
    local _struct_dst = Struct(_rsc.find(_replay_path));
    _struct_dst.clear();

    local entry = RankingEntry();
    entry.m_score = osaraiGuiGetKizunaPoint();
    entry.m_attachment_data = _struct_dst;

    entry.m_columns["0"] <- osaraiRankingRegisterGetKizunaPieceCount();  // かけら取得数
    entry.m_columns["1"] <- osaraiRankingRegisterGetReachedScene();      // 到達ステージ（ボスシーン含む）
    entry.m_columns["2"] <- ::get_countrycode(); // 国
    entry.m_columns["3"] <- osaraiRankingRegisterGetBossDefeatCount();   // ボス破壊数

    if (System.getSpec() == "ps4") {
      entry.m_account_id_h = ::g_AccountId_H;
      entry.m_account_id_l = ::g_AccountId_L;
    }

    local dialog = MotionDialogInfo();
    dialog.init(DIALOG_INFO_LEADERBOARD_UPLOAD, 1);
    dialog.open();

    local boardIdArray = ["88"];
    local result = ::g_ranking_manager.recordEntry(boardIdArray, entry, 0);

    dialog.close();
    dialog = null;

    if (!::g_ranking_manager.isSucceeded(result)) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
    }
  }

//返り値：失敗時、またはボードが空の時はnull
  function TitleStandAloneControl::OsaraiKizunaPointReadRanking(_filter_id,_start = 1,_count = 10) {
    local boardTable = ["88"];

    ::g_menu_nowloading.open(NowLoadingTypes.NOW_ACCESSING);
    local entry_info = ::g_ranking_manager.readEntry(boardTable, _filter_id, _start, _count);
    ::g_menu_nowloading.close();
    if (::g_ranking_manager.isSucceeded(entry_info)) {
      printf("\t>>> ::g_ranking_manager.isSucceeded\n");

      if (entry_info && entry_info.len() > 0) {
//printf("entry_info.len() = %d\n\n",entry_info.len());
        return entry_info[0];
      }

      return null;
    }

//失敗はfalseを返す
    return false;
  }


