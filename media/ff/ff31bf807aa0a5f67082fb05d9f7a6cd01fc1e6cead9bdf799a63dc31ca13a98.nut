/*
  いろりの部屋
    ボイス

  使用方法
    タイトルコール    ※ トップメニューとダイレクトメニューで、カーソル移動時、カーソルがいろりの部屋にあたっているとき
        実装済  playVoiceScene_titleCall();
    タイトルコールどS ※ 仮 サポート選択で、カーソル移動時、カーソルがC封印にあたっているとき
        実装済  playVoiceScene_titleCall_doesu
    部屋変更後        ※ いろりの部屋開始でBGM再生開始時 & 部屋変更時
        実装済  playVoiceScene_roomChangeAfter
    ミッション出撃    ※ ミッション選択画面で決定ボタン押下後（ただしサポート選択画面でキャンセルした場合以外）
        実装済  playVoiceScene_sortie
    ミッション勝利    ※ 勝利ダイアログ表示時
        実装済  playVoiceScene_missionWin
    ESP者ランクアップ ※ 報酬ダイアログで、ESP者ランクアップ表示時
        playVoiceScene_esperRankUp();
    ミッション敗北
        実装済  playVoiceScene_missionLose
    ふくびき ペット排出
    と
    ふくびき 10連一覧表示、1連一覧表示
        実装済  playVoiceScene_fukubikiListGet
    おしゃれ装備後
        実装済  playVoiceScene_dressUp
    家具配置後
        実装済  playVoiceScene_furniture
    家具配置エラー時
        実装済  playVoiceScene_furnitureError
    ペット食事中
        実装済  playVoiceScene_petMeal();

  保持する変数、ストレージにも保持
    m_voiceSceneCallCount 配列 ボイス(scene)呼び出し回数   全キャラ共用  配列要素数はvoiceSceneId最大数ぶん
    m_voiceScenePlayCount 配列 ボイス(scene)再生回数       〃

  仕様補足
    ストレージにも保持する理由
      蓄積要素。次の日のプレイでボイスに変化を出す
*/


// 配列初期化
// ストレージ読み書きが実装されるまでのつなぎ
function TitleStandAloneControl::adjust_m_voiceSceneCallCount(_voiceSceneId) {
  if (m_voiceSceneCallCount == null) {
    m_voiceSceneCallCount = array(VOICE_SCENE_ARRAY_SIZE, 0);
    m_voiceScenePlayCount = array(VOICE_SCENE_ARRAY_SIZE, 0);
  }
}


/*
  テスト
     以下のように書けばよい
       title_standalone_mission_table.nut 50
         function TitleStandAloneControl::getMissionSupportType(_missionId) {
          //test ボイス サポート選択画面になるたびにボイス再生
          playVoiceScene_titleCall();
*/


//================
// ボイス再生
// 内容は引数から算出

// ふくびき
function TitleStandAloneControl::playVoiceScene_fukubikiListGet(_isKaburi, _isNoPet, _petType, _is10ren) {
  if (_isKaburi) {
    if (_is10ren) playVoiceScene(VOICE_SCENE_FUKUBIKI_KABURI);
    // 1連なら被りボイスはしゃべらない
    return;
  }
  if (_isNoPet) {
    if (_is10ren) playVoiceScene(VOICE_SCENE_FUKUBIKI_NO_PET);
    // 1連ならnoPetボイスはしゃべらない
  } else {
    playVoiceScene_fukubikiPet1(_petType);        // ネコなど個別
  }
  return;
}
function TitleStandAloneControl::playVoiceScene_fukubikiGet(_isNoPet) {
  if (_isNoPet) {
    playVoiceScene(VOICE_SCENE_FUKUBIKI_GET);
  } else {
    playVoiceScene_fukubikiPet2();
  }
  return;
}
function TitleStandAloneControl::playVoiceScene_fukubikiPet1(_petType) {
  switch (_petType) {
  case ROOM_PET.DOG:  playVoiceScene(VOICE_SCENE_PET_GET_DOG);      break;
  case ROOM_PET.CAT:  playVoiceScene(VOICE_SCENE_PET_GET_CAT);      break;
  case ROOM_PET.BIRD: playVoiceScene(VOICE_SCENE_PET_GET_BIRD);     break;
  case ROOM_PET.HAM:  playVoiceScene(VOICE_SCENE_PET_GET_HAMSTER);  break;
  }
}
function TitleStandAloneControl::playVoiceScene_fukubikiPet2() {
  playVoiceScene(VOICE_SCENE_PET_GET2);
}

// ペット家具配置時、ペット決定
function TitleStandAloneControl::playVoiceScene_petFurniturePetDecide() {
  if (rand() % 2) {
    playVoiceScene(VOICE_SCENE_DRESS_UP);
  } else {
    playVoiceScene(VOICE_SCENE_PET_GET2);
  }
}

// 勝利
function TitleStandAloneControl::playVoiceScene_missionWin(_getJudgeMoney) {
  if (_getJudgeMoney < 10) {
    playVoiceScene(VOICE_SCENE_MISSION_SMALL_INCOME);
  } else {
    playVoiceScene(VOICE_SCENE_MISSION_WIN);
  }
}
/*
  ↑
課題  これだと、いまいちな場合がありそう
      easy連続だとボイスが鳴りやすいとか
  対策
    ひとまずこれで様子見
  現状
    チャレンジ即自爆で鳴る。ほかは10以上ゲットできるので鳴らない。
*/

//================
// ボイス再生
// 内容はテーブルに任せる

// タイトルコール
function TitleStandAloneControl::playVoiceScene_titleCall() {
  playVoiceScene(VOICE_SCENE_TITLE_CALL);
}
// タイトルコールどS
function TitleStandAloneControl::playVoiceScene_titleCall_doesu(_spt) {
  if (_spt == SPT_C_NOT) {
    playVoiceScene(VOICE_SCENE_TITLE_CALL_DOESU);
  }
}
// 部屋変更後
function TitleStandAloneControl::playVoiceScene_roomChangeAfter() {
  playVoiceScene(VOICE_SCENE_ROOM_CHANGE);

  // 開発用
  // 現在のキャラのストーリーミッションを全アンロック
  // メインメニューで部屋開始時、部屋選択画面で部屋変更時、どちらもアンロックするため、ここにコードを書くとします

  //マスタービルドでは開発用コードを実行しません
  if (!isMasterBuild() && ::g_emu_task.getAttribute("x-roomjitan") == DEV_ROOM_JITAN_ALL_MISSION_UNLOCK) {
    for (local _i = 0; _i < 100; _i++) {
      roomGuiIncreaseMissionClear(_i, roomGuiGetChara() - 1);
    }
  }
}
// ESP者ランクアップ
function TitleStandAloneControl::playVoiceScene_esperRankUp() {
  playVoiceScene(VOICE_SCENE_MISSION_ESPER_RANK_UP);
}
/*
  ↑ 課題
      もしwinと同じタイミングだと、同一人物が2ボイスを同時にしゃべってしまう
      対策
        待ち。ランクアップ画面表示の方法がわかるまで待ち
*/
// ミッション敗北
function TitleStandAloneControl::playVoiceScene_missionLose() {
  playVoiceScene(VOICE_SCENE_MISSION_LOSE);
}
// 出撃
function TitleStandAloneControl::playVoiceScene_sortie() {
  playVoiceScene(VOICE_SCENE_MISSION_SORTIE);
}
// おしゃれ装備後
function TitleStandAloneControl::playVoiceScene_dressUp() {
  playVoiceScene(VOICE_SCENE_DRESS_UP);
}
// 家具配置後
function TitleStandAloneControl::playVoiceScene_furniture() {
  playVoiceScene(VOICE_SCENE_FURNITURE);
}
// 家具配置エラー
function TitleStandAloneControl::playVoiceScene_furnitureError() {
  playVoiceScene(VOICE_SCENE_FURNITURE_ERROR);
}
// ペット食事中
function TitleStandAloneControl::playVoiceScene_petMeal() {
  playVoiceScene(VOICE_SCENE_PET_MEAL);
}


//================
// ボイス再生
// 規定回数ごと、キャラごと
function TitleStandAloneControl::playVoiceScene(_voiceSceneId) {
  winPrintf("playVoiceScene [%d]\n", _voiceSceneId);

  // 規定回数ぶん呼び出すまで、鳴らさない
  adjust_m_voiceSceneCallCount(_voiceSceneId);
  m_voiceSceneCallCount[_voiceSceneId]++;
  if (m_voiceSceneCallCount[_voiceSceneId] < calcVoiceScenePeriod(_voiceSceneId)) return;
  m_voiceSceneCallCount[_voiceSceneId] = 0;

  // 以降、規定回数に達したので必ずボイスを鳴らします

  // id取得 ※イメージ "se_vysk_R01"
  local _fighter = roomGuiGetChara() - 1;
  if (_fighter < 0) _fighter = 2;//未決定状態はいろりにします
  local _id = calcVoiceIdByVoiceSceneAndFighter(_voiceSceneId, _fighter);

  // ボイス再生
  winPrintf("playVoiceScene [%s]\n", _id);
  ::g_menu_sound._play_se(_id, null);
}


//================
// キャラごとのボイス取得
function TitleStandAloneControl::calcVoiceIdByVoiceSceneAndFighter(_voiceSceneId, _fighter) {
//  winPrintf("calcVoiceIdByVoiceSceneAndFighter [%d][%d]\n", _voiceSceneId, _fighter);

  // ボイスが2種類以上なら、呼ばれるごとに違うボイスを鳴らす
  local _fighterVoiceNum = calcVoiceSceneFighterVoiceNum(_voiceSceneId, _fighter);
  adjust_m_voiceSceneCallCount(_voiceSceneId);
  local _ofs = m_voiceScenePlayCount[_voiceSceneId] % _fighterVoiceNum; // [イメージ] 2種類なら、0,1,2,3,... -> 0,1,0,1,...
  m_voiceScenePlayCount[_voiceSceneId]++;
//ランダムはやめておきます。検証した結果、デメリットのほうが大きいためです。狙ったボイスが回数で確定できけるほうがプレイヤーとして楽しいと感じました。シャッフルにすれば可能ですが実装時間がないのでやめます。
//  local _ofs = rand() % _fighterVoiceNum; // 上記で全ボイス網羅テストしたので、ランダムにします。[デメリット] 「すべてのボイスが最短で漏れなくきける」を失います。レアボイスが出てきます。 [意図] 飽き防止。連続で鳴らす意味のないボイスなので。

  // キャラごとの _voiceName を取得
  local _voiceName = calcVoiceSceneVoiceName(_voiceSceneId + _ofs, _fighter);
  return _voiceName;
}

//================
// テーブルから取得
function TitleStandAloneControl::calcVoiceScenePeriod(_voiceSceneId) {
  local _a = getVoiceSceneTable(_voiceSceneId);
  return _a[0];
}
function TitleStandAloneControl::calcVoiceSceneFighterVoiceNum(_voiceSceneId, _fighter) {
  local _a = getVoiceSceneTable(_voiceSceneId);
  return _a[1 + (_fighter * 2)];
}
function TitleStandAloneControl::calcVoiceSceneVoiceName(_voiceSceneId, _fighter) {
  local _a = getVoiceSceneTable(_voiceSceneId);
  return _a[2 + (_fighter * 2)];
}

/*
  仕様補足
    ボイス(scene)周期について
      各ボイス(scene)は、ランダムにせず、呼び出し回数で再生可否を決めます
      例  ESP者ランクアップ       1 毎回再生
      例  10連ガチャ全被り        3 1回目2回目は無言。3回目の呼び出しで再生しカウンタリセット。 ※ガチャコンプ時は再生なし。別途wrapして処理
*/

