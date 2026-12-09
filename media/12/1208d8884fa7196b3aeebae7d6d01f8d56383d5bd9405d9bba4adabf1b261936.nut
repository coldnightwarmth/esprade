
// battleHistory_* : TitleStandAloneControl が所有する機能
// class TitleStandAloneControl のメンバ関数
// title_standalone.nut の末尾でロードされます

// [補足] 関数名先頭に battleHistory_ をつけています。 後続タイトルに移植するとき楽なので。 また、 title_standalone.nut から呼び出す際に、 バトルヒストリー用の機能であることを明確にするため。仕様変更時の影響調査をしやすくするため。
// [補足] 今村さんと相談し、この構成にしました。安全性のため。また、位置づけをわかりやすくするためです。
//        ※フィーバロンのように「TitleStandAloneControlの派生クラス」にすると、位置づけがわかりづらく、複数インスタンスを持つことによるリスクがあるので。

//EXRAM関係各関数、使用しないということでひとまず空にします
  function TitleStandAloneControl::flushExramBattleHistory() {  }
  function TitleStandAloneControl::flushExramBattleHistoryWithNowScore() {  }
  function TitleStandAloneControl::battleHistory_flushExramBattleHistory() {  }
  function TitleStandAloneControl::battleHistory_flushExramBattleHistoryWithNowScore() {  }
  function TitleStandAloneControl::battleHistory_clearExramBattleHistory() {  }

  function TitleStandAloneControl::battleHistory_isRecordableBattleHistory() {
    if (!isNormalStyle()) return false;

//二人同時プレイ開始でもコンティニュープレイ済み扱いとなります
    if  (isContinuePlayed()) return false;

    // リプレイ記録じゃない場合は登録しない
    if (::g_emu_task.replayMode != "record") return false;

    // QUICK LOADした場合は登録しない
    if (::g_state_quick_loaded) return false;

    // プレイ中全般
    if (!g_emu_task.getRamValue(32, EXRAM_IS_PLAYING) || g_emu_task.replayMode == "play") return false;

    return true;
  }

  function TitleStandAloneControl::battleHistory_updateReachedScene() {
    if (!isNormalStyle()) return false;

//二人同時プレイ開始でもコンティニュープレイ済み扱いとなります
    if  (isContinuePlayed()) return false;

    // QUICK LOADした場合は登録しない
    if (::g_state_quick_loaded) return false;

    // ACワンコイン到達場面
    if (getGameMode() != GAME_MODE_0_ARCADE) return;

    local _scene = getReachedSceneMotionForHistory();
    local _old = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.REACHED_SCENE_A);
    if (_scene > _old) ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).set_data(HISTORY.REACHED_SCENE_A, _scene);
    printf(("current _scene[%d] battleHistory[%d]\n"), _scene, ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.REACHED_SCENE_A));
  }


//ヒストリー、プレイ中ポーリング
  function TitleStandAloneControl::battleHistory_checkAtPoll() {
    if (!battleHistory_isRecordableBattleHistory()) return;

    // 撃破
    if (g_emu_task.getRamValue(32, EXRAM_BATTLE_HISTORY_BOSS_DEFEAT_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      local _mode = getGameMode();
      if (getSceneDetail() == SCENEDETAIL_STAGE5SECRET_BOSS) {
        _mode--;

        local _alice = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_S);
        _alice += ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_P);
        _alice += ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_C);
        if (_alice == 0) m_unlock_alice = 1;
      }
      local _history_boss = HISTORY.BOSS_DEFEAT_1AM_A + getBossSceneForHistory() * 4 + _mode;
      ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).add_data(_history_boss, 1);

//ヒストリー、アーケードクリア回数
    if (getGameMode() == GAME_MODE_0_ARCADE && _history_boss == HISTORY.BOSS_DEFEAT_LB_A)
      battleHistory_arcadeClearCountUp();

//printf("EXRAM_BATTLE_HISTORY_BOSS_DEFEAT_EVENT_STATUS %d\n\n",_history_boss);

      g_emu_task.setRamValue(32, EXRAM_BATTLE_HISTORY_BOSS_DEFEAT_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
  }

// アーケードノーミスクリア各エリア
  function TitleStandAloneControl::battleHistory_arcadeClearArea(_area) {
    if (!battleHistory_isRecordableBattleHistory()) return;

    if (getGameMode() != GAME_MODE_0_ARCADE) return;

    ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).add_data(HISTORY.NOMISS_1A_1 + _area, 1);
  }

// アーケードオールクリア、ミス数別
  function TitleStandAloneControl::battleHistory_arcadeClearCountUp() {
    if (!battleHistory_isRecordableBattleHistory()) return;

    if (getGameMode() != GAME_MODE_0_ARCADE) return;

    local _miss_count = 0;
    switch (getPlay1p2pType()) {
    case PLAY_1P_2P_TYPE_1P_ONLY:
      _miss_count = get1pMissCountForMedal();
      break;
    case PLAY_1P_2P_TYPE_2P_ONLY:
      _miss_count = get2pMissCountForMedal();
      break;
    case PLAY_1P_2P_TYPE_LOCAL_COOP:
      return;
      break;
    }
    if (_miss_count < 0 || _miss_count > 4) _miss_count = 4;

    ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).add_data(HISTORY.ARCADE_CLEAR_MISS_0 + _miss_count, 1);
  }


// クレジット制限
// [補足] データとしてbattleHistoryを使っているので、title_standalone.nutよりは、当nutのほうが、置き場所としては妥当
  function TitleStandAloneControl::battleHistory_writeExramCreditControlMax() {
    local _credit = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.CREDIT);
    g_emu_task.setRamValue(32, EXRAM_CREDIT_CONTROL_MAX, _credit);
      // ↑ガレッガと違って32bitなので注意

    local _alice = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_S);
    _alice += ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_P);
    _alice += ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.BOSS_DEFEAT_SB_C);
    g_emu_task.setRamValue(32, EXRAM_ALICEP_IS_UNLOCKED, _alice ? 1 : 0);
  }
  function TitleStandAloneControl::battleHistory_getIsCreditUnlimited(_credit) {
    if (_credit >= CREDIT_STATUS_UNLIMITED) return true;
    return false;
  }
  function TitleStandAloneControl::battleHistory_unlockCreditControlHistory() {
    if (g_emu_task.getRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE)) return;  // ACチャレステートを保存するモードの場合、ダイアログを出さない
    local _credit = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(HISTORY.CREDIT);
    // [イメージ] HISTORY.CREDIT=0,1,2,3, 4,5,6,7, 8 : クレ制限2,3,4,5, 6,7,8,9, 無制限
    if (battleHistory_getIsCreditUnlimited(_credit)) {
      // もう無制限の場合、何もしない
    } else {
      // まだ無制限でない場合
      // クレジット制限を1つアンロック
      _credit++;
      // 表示
      if (!battleHistory_getIsCreditUnlimited(_credit)) {
        // 増えた結果、まだ無制限でない場合
        printf("投入できるクレジットが増えました。[%d]クレジットまで投入できます(%d)。\n", _credit + 2, DIALOG_NORMAL_INFO_CREDIT_03 + _credit - 1);
        m_unlockCreditControlType = 1;
        m_unlockCreditControlCredit = _credit;
      } else {
        // 増えた結果、無制限になった場合
        printf("投入できるクレジットが無制限になりました。\nFREE PLAYが選択できるようになりました。(%d)\n", DIALOG_NORMAL_INFO_CREDIT_99);
        m_unlockCreditControlType = 2;
      }
    }
    ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).set_data(HISTORY.CREDIT, _credit);
  }
  function TitleStandAloneControl::battleHistory_writeExramCreditControlNow() {
    // [補足] 更新タイミングは、「プレイ終了後」である。「プレイ終了後」のクレジット数が、「今投入済みのクレジット数」である。このタイミングで更新しないと、プレイ時に余分に入れたクレジットが、次のプレイで余分に使えてしまい、クレジット制限がゆるくなってしまう
    local _creditNow = g_emu_task.getRamValue(16, 0x101226);  // エスプレイドのクレジットのアドレス
    winPrintf("_creditNow[%d]\n", _creditNow);
    g_emu_task.setRamValue(32, EXRAM_CREDIT_CONTROL_NOW, _creditNow);
      // ↑ガレッガと違って32bitなので注意
  }
  function TitleStandAloneControl::battleHistory_showDialogCreditControl() {
      // クレジット増加ダイアログ
      if (m_unlockCreditControlType == 1) {
        ::g_emu_task.pause = true;
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_CREDIT_03 + m_unlockCreditControlCredit - 1);
        ::g_emu_task.pause = false;
        m_unlockCreditControlType = 0;
      } else if (m_unlockCreditControlType == 2) {
        ::g_emu_task.pause = true;
        ::motion_dialog_normal(DIALOG_NORMAL_INFO_CREDIT_99);
        ::g_emu_task.pause = false;
        m_unlockCreditControlType = 0;
      }

    if (m_unlock_alice == 1) {
      ::g_emu_task.pause = true;
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_ALICE_UNLOCKED);
      ::g_emu_task.pause = false;
      m_unlock_alice = 0;
    }

  }
// 以上、クレジット制限


// アクセサ
//EXRAM関係各関数、使用しないということでひとまず空にします
  function TitleStandAloneControl::battleHistory_increaseExramBattleHistory(_index) {  }
  function TitleStandAloneControl::battleHistory_readExramBattleHistory(_index) {  }
  function TitleStandAloneControl::battleHistory_writeExramBattleHistory(_index, _value) {  }

  // 直接 [用途] ACチャレンジと絆育成用。EXRAMはステートロードで消されてしまうし、ゲーム終了のフローが違っておりflush処理がないので。
  // [補足] シンボル名に battleHistory を含めることでgrepしやすくしておく
  function TitleStandAloneControl::battleHistory_add(_index, _value) {
    // ログ [用途] motion実装前 & motion用Squirrel実装前 のテスト用
    winPrintf("■バトルヒストリー _index[%d] 加算_value[%d]\n", _index, _value);
//    local _before = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(_index);
    ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).add_data(_index, _value);
//    local _after = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data(_index);
//    winPrintf("■バトルヒストリー _index[%d] before[%d] after[%d]\n", _index, _before, _after);
  }
  function TitleStandAloneControl::battleHistory_set(_index, _value) {
    winPrintf("■バトルヒストリー _index[%d] 更新_value[%d]\n", _index, _value);
    ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).set_data(_index, _value);
  }



// アイテムドロップガジェット用
// [注意] 福井のほうで実装予定です
//        アクセサはケツイ専用に変更します（別件にも使いたいので）

  // 開発用 単体テスト [使い方] title_standalone.nut の battleHistory_pushItemDrop() をコメントアウトしてそのかわりに battleHistory_testPushItemDrop() を書き、道中クリアのクイックロードをする
  function battleHistory_testPushItemDrop(_type, _grade) {
    // テストコード
    // 5個用意
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_SILVER);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_GOLD);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    // 1段階進化 gsbbb -> gssbb
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    // 進化しない gssbb -> ggssb
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_GOLD);
    // 進化しない ggssb -> ggsss
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_SILVER);
    // 2段階進化 ggsss -> gggss -> ggggs -> ggggg
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    // それ以上進化しない ggggg -> ggggg
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_BRONZE);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_SILVER);
    battleHistory_pushItemDrop(_type, ITEM_DROP_RANK_GOLD);
    //テスト結果
    //道中[銅空空空空]ボス[空空空空空]
    //道中[銀銅空空空]ボス[空空空空空]
    //道中[金銀銅空空]ボス[空空空空空]
    //道中[金銀銅銅空]ボス[空空空空空]
    //道中[金銀銅銅銅]ボス[空空空空空]
    //道中[金銀銀銅銅]ボス[空空空空空]
    //道中[金金銀銀銅]ボス[空空空空空]
    //道中[金金銀銀銀]ボス[空空空空空]
    //道中[金金金銀銀]ボス[空空空空空]
    //道中[金金金金銀]ボス[空空空空空]
    //道中[金金金金金]ボス[空空空空空]
    //道中[金金金金金]ボス[空空空空空]
    //道中[金金金金金]ボス[空空空空空]
    //道中[金金金金金]ボス[空空空空空]
  }

  // アイテムドロップ メイン処理
  function TitleStandAloneControl::battleHistory_pushItemDrop(_area, _grade) {
    // [福井が担当する部分は、以下]
    //    ガジェットscript（モーション制御script）へわたすデータを用意するところまで
    //    [イメージ] 道中欄のゴールドのミヤモトのツボがドロップ、「今ドロップした欄」に表示
    //    [イメージ] ドロップしたら、HISTORYを更新
    //    [イメージ] 今の「道中アイテムリスト欄」は、ゴールドが3個、ブロンズが1個、空が1個 [補足] HISTORYの更新結果から単純に5個表示するだけ

    if (!isPlaying()) return; // DEMO中はアイテムドロップしない
    if (::g_emu_task.replayMode != "record") return;  // 本番用 リプレイ記録中のみアイテムドロップする。クイックロード後はアイテムドロップしない。リプレイ再生中はアイテムドロップしない。
    //if (::g_emu_task.replayMode == "play") return;  // 開発用 リプレイ再生中はアイテムドロップしない。クイックロード後はアイテムドロップする。

    winPrintf("■■■battleHistory_pushItemDrop■■■\n");

    // gameMode等の取得
    local _gameMode = getGameMode();
    local _fighterType = getFighterTypeForRanking();

    // アイテム追加
    //  old配列作成
    local _old = battleHistory_createOldItemList(_gameMode, _fighterType, _area);
    //  new配列作成 [イメージ] "金銀銅銅銅" + "銀" -> "金銀銀銅銅"
    local _new = battleHistory_createNewItemList(_old, _grade);
    // アイテム進化
    //  new vs old
    if (equalsArray(_new, _old) && _grade < ITEM_DROP_RANK_GOLD) {
        // 配列の比較
      // 新旧で変化ない場合 [イメージ] "金銀銅銅銅" + "銅" -> "金銀銅銅銅" [補足] _gradeがgoldの場合はそれより上がないので、そのまま
      _grade++;
      _new = battleHistory_createNewItemList(_old, _grade);
      if (equalsArray(_new, _old) && _grade < ITEM_DROP_RANK_GOLD) { 
        // 新旧で変化ない場合 [イメージ] "金銀銀銀銀" + "銀" -> "金銀銀銀銀"
        _grade++;
        _new = battleHistory_createNewItemList(_old, _grade);
        // [補足] 高速化(全部GOLDなら何もしない)は、あとで重たくなってからの考慮とする。処理のシンプルさを優先する
      }
    }

    // アイテム一覧を更新
    // _new to アイテム一覧 配列からそのままセットします
    battleHistory_writeDroppedItemArray(_gameMode, _fighterType, _area, _new);


    // TODO 「今のアイテム一覧は、これです」という情報をガジェットにわたし、ガジェット表示、という処理を書く
    // [想定] ガジェットscriptのコールバックを呼び出して、_new をわたす
    // TODO 「～がドロップしました」という情報をガジェットにわたし、ガジェット表示、という処理を書く
    // [想定] ガジェットscriptのコールバックを呼び出して、_grade をわたす [補足] [仕様] 「加工後の値」をわたす。加工前では、実際のアイテム変化と乖離して、プレイヤーがわかりづらいので。
  }

  // 比較
  function TitleStandAloneControl::equalsArray(_a, _b) {
    // [注意] intのみ動作確認しているので、ほかで使う場合はバグ考慮をすること
    if (_a.len() != _b.len()) return false;
    local _i
    for (_i = 0; _i < _a.len(); _i++) {
      if (_a[_i] != _b[_i]) return false;
    }
    return true;
  }

  // new配列作成(5要素、_oldの6要素目に_gradeを追加して、降順ソートし、末尾削除したもの)
  function TitleStandAloneControl::battleHistory_createNewItemList(_old, _grade) {
    local _new = clone _old;
    // 6要素目に追加
    _new.append(_grade);
    // 降順ソート
    _new.sort();
    _new.reverse();
    // 末尾を削除
    _new.pop();
    return _new;
  }

  // old配列作成(5要素、ソート済み)
  function TitleStandAloneControl::battleHistory_createOldItemList(_gameMode, _fighterType, _area) {
    local _i, _v;
    local _old = [];
    for (_i = 0; _i < 5; _i++) {
      _v = battleHistory_readDroppedItem(_gameMode, _fighterType, _area, _i);
      _old.append(_v);
    }
    // 降順ソート
    _old.sort();
    _old.reverse();
    return _old;
  }


  // アクセサ(droppedItem)
  // [前提] 4 * 4 * 48( * 5 2bit*5でもつ）
  // index算出 アクセサ用 gamemodeにはACチャレンジ用をあらかじめ持っています
  function TitleStandAloneControl::battleHistory_calcDroppedItemArrayIndex(_gameMode, _fighterType, _area) {
    local _i =    _gameMode    * ( HS_DROPPED_ITEM_TYPE * HS_DROPPED_ITEM_AREA )
                + _fighterType * (                        HS_DROPPED_ITEM_AREA )
                + _area;

//    winPrintf("■■■battleHistory_calcDroppedItemArrayIndex [%d][%d][%d]:[%d]■■■\n", _gameMode, _fighterType, _area, _i);
    return _i;
  }
  // setter
//配列による一斉セットだけ
  function TitleStandAloneControl::battleHistory_writeDroppedItemArray(_gameMode, _fighterType, _area, _array) {
    local _i = battleHistory_calcDroppedItemArrayIndex(_gameMode, _fighterType, _area);

    local _history = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY);

    local _value = 0;
    for (local i=0;i<5;i++) {
      _value = _value * 4 + _array[4-i];
    }

    _history.set_score_record(HISTORY_SCORE_OFFSET_DROPPED_ITEM + _i,_value);
  }

  // getter
  function TitleStandAloneControl::battleHistory_readDroppedItem(_gameMode, _fighterType, _area, _idx) {
    local _i = battleHistory_calcDroppedItemArrayIndex(_gameMode, _fighterType, _area);
    local _history = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY);
    local _v = _history.get_score_record(HISTORY_SCORE_OFFSET_DROPPED_ITEM + _i);

    if (_v < 0) _v = 0;
    for (local i=0;i<_idx;i++) _v /= 4;

    return _v % 4;
  }

  // getter
  function TitleStandAloneControl::battleHistory_readDroppedItemGradeNum(_gameMode, _fighterType, _area) {
    local _index = battleHistory_calcDroppedItemArrayIndex(_gameMode, _fighterType, _area);
    local _history = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY);
    local _v = _history.get_score_record(HISTORY_SCORE_OFFSET_DROPPED_ITEM + _index);

    local _item = [ 0, 0, 0, 0 ];
    if (_v < 0) _v = 0;
    for (local i = 0;i < 5;i++) {
      _item[_v % 4]++;
      _v /= 4;
    }
    _item[ 0] = 0;

    local _grade = 0;
    local _num = 0;
    foreach (i, n in _item) {
      if (n > 0) {
        _grade = i;
        _num = n;
      }
    }
    return { grade = _grade, num = _num };
  }

// 以上、アイテムドロップガジェット用

