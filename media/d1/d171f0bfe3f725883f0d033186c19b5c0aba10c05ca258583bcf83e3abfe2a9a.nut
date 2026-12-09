/*
  各種チューニング

  関連googleスプレッドシート
    https://docs.google.com/spreadsheets/d/1pKLRQOVartYSYQrITixEyXChtB07hj1Gw5okqeRm2Z8/edit?usp=sharing

  関連ソース
    title_standalone_mission_table.nut
      報酬 チャレンジミッション専用
        getMissionChallengeMissionRewardAdd
      難度 スピードアレンジ
        getMissionSupportBulletSpeed
      ペット能力 Lv1の値、Lv16の値
        getMissionSupportPowerLevel01to16
      ペット能力 カーブ
        getMissionSupportPower
      報酬 乗算値
        _CalcMissionGainPercentSupport
  関連ファイル
    Excel EXRAM_memoryMap.xlsx
      チケット単価
        FUKUBIKI_UNIT_PRICE
      ミッション報酬金額
        シート
          MISSION
        列
          報酬加算値
          報酬サポート乗算値パーセント

  調査中
    ESPER-RANK上昇
    ガチャ ペット排出率
    ガチャ エサチケ排出率
    ほか

  デバッグメニューで大きくアップするもの
    ミッション報酬金額


  トピック
    1面中ボスの撃破報酬10000をやめるか
      結論
        やめる
        テスト時にうっかり10000とかあるので
      やめるタイミング
        デバッグメニューで報酬アップを実装してから
*/

/*
部屋解放条件
  仕様
    全キャラの合計JUDGE MONEYが、
    規定金額以上になったとき、
    開放します
*/
function TitleStandAloneControl::calcCharaRelease(m_control) {
  local _chara_release = false;

  local _table = [3000,6000,10000];

  local _opened_num = m_control.roomGuiGetCharaOpenedNum()
  local _money = m_control.roomGuiGetJudgeMoney();
  if (1 <= _opened_num && _opened_num <= 3 && _money >= _table[_opened_num - 1])
    _chara_release = true;

  return _chara_release;
}


/*
開発用
  ミッション報酬金額アップ
  用途
    ふくびき券ゲット、ESPER-RANKアップ、をしやすくします
    副次的に
      ふくびき回数upのため
        家具、アクセサリー、ペット、ペットエサ、の入手をしやすくします
    副次的に
      ペットエサupのため、
        ペットレベルupをしやすくします
*/
function TitleStandAloneControl::getDevRewardAdd() {
  local _option = ::g_emu_task.getAttribute("x-roomjitan");

  // 本番
  if (!_option) return 0;

  // デバッグモード
  local _add = 1000000;
//  winPrintf("開発用 報酬アップ+[%d]円\n", _add);
  return _add;
}

/*
アクセサリ
  キャラごと
    カテゴリごと
      種類数
        テーブル
*/
function TitleStandAloneControl::getRoomCharaAccessaryNum(_chara, _category) {
  local c_icon_num = [ [5,7,9,2,4], [3,6,7,2,4], [4,18,5,1,3], [6,12,4,2,6] ];

  return c_icon_num[_chara][_category];
}



/*
ESPER-RANK
  ESP者ランク

キャラのレベル
  初期は
    レベル 1 EXP 0
    最大レベル99  想定キャラのレベル
  EXPテーブルを用意して値を返すことになるかと思います
*/
/*
今の経験値で、
  レベルがいくつかを得ます
*/
function TitleStandAloneControl::getRoomCharaExp2Level(_exp) {
  local _table = getRoomCharaNextExpFromLevelTable();
  // レベルカンスト
  local _counterStopExp = _table[99];
  if (_exp >= _counterStopExp) return 99;
  // テーブルをサーチ
  for (local _level = 1; _level < 99; _level++) {
    local _nextExp = _table[_level];
    if (_nextExp > _exp) {
//      winPrintf("hit! Lv.%02d next[%d] ex[%d]\n", _level, _nextExp, _exp);
      return _level;
    }
//    winPrintf(".");
  }
  winPrintf("\n getRoomCharaExp2Level() no hit\n");
  return 1; // 未到達の想定。カンストでアンロックされすぎよりは、ロック済みのほうを優先
/*
テストパターン & 内部ロジック
  exp        lv
      0       1  -> table[1]は4000、table未満なので、そこで打ち切ってlv1
   3999       1  -> table[1]は4000、table未満なので、そこで打ち切ってlv1
   4000       2  -> table[1]は4000、table[2]は10000、table未満なので、そこで打ち切ってlv2
   9999       2  -> table[1]は4000、table[2]は10000、table未満なので、そこで打ち切ってlv2
  10000       3  -> table[1]は4000、table[2]は10000、table[3]は17000、table未満なので、そこで打ち切ってlv3
  カンスト-1 98  -> table[98]未満なので、そこで打ち切って98
  カンスト   99  -> loop前にカンストチェックしてlv99
*/
}
/*
次のレベルに上がる経験値を得ます

  経験値テーブルを用意して return _table[_level] ぐらいシンプルがよさそう
*/
function TitleStandAloneControl::getRoomCharaNextExpFromLevel(_level) {
  if (_level <  0) _level =  0;
  if (_level > 99) _level = 99;
  local _table = getRoomCharaNextExpFromLevelTable();
  return _table[_level];
}
function TitleStandAloneControl::getRoomCharaNextExpFromLevelTable() {
  local _table = [0,1000,5000,10000,16000,24000,33000,43000,56000,72000,90000,113000,139000,171000,210000,256000,312000,367000,423000,478000,534000,589000,644000,700000,755000,811000,866000,922000,977000,1033000,1088000,1144000,1199000,1255000,1310000,1366000,1421000,1476000,1532000,1587000,1643000,1698000,1754000,1809000,1865000,1920000,1976000,2031000,2087000,2142000,2198000,2253000,2308000,2364000,2419000,2475000,2530000,2586000,2641000,2697000,2752000,2808000,2863000,2919000,2974000,3029000,3085000,3140000,3196000,3251000,3307000,3362000,3418000,3473000,3529000,3584000,3640000,3695000,3751000,3806000,3861000,3917000,3972000,4028000,4083000,4139000,4194000,4250000,4305000,4361000,4416000,4472000,4527000,4583000,4638000,4693000,4749000,4804000,4860000,4860000];
    // ↑ https://docs.google.com/spreadsheets/d/1pKLRQOVartYSYQrITixEyXChtB07hj1Gw5okqeRm2Z8/edit?usp=sharing
  return _table;
}


/*
  ペットのレベル
*/
/*
今の経験値で、
  レベルがいくつかを得ます
 
  getRoomPetNextExpFromLevelを使うか、共通のテーブル参照で計算
*/
function TitleStandAloneControl::getRoomPetExp2Level(_exp) {
  // ひとまずESPER-RANKと同じ計算にします
  return getRoomCharaExp2Level(_exp);
}
/*
次のレベルに上がる経験値を得ます

  経験値テーブルを用意して return _table[_level] ぐらいシンプルがよさそう
*/
function TitleStandAloneControl::getRoomPetNextExpFromLevel(_level) {
  // ひとまずESPER-RANKと同じ計算にします
  return getRoomCharaNextExpFromLevel(_level);
}

//ペットの餌によるEXP上昇量 _grade 金０銀１銅２
function TitleStandAloneControl::getRoomPetGainExp(_grade) {
  local _table = [10000,1000,100];
  return rand() % 100 + _table[_grade];
}


/*
ふくびき券で得られるアイテムテーブル
*/
enum FUKUBIKI_ITEM {
  FRAME = 0,      // 家具類
  WALL = 1,
  WALL_FRONT = 2,
  WALL_SIDE = 3,
  FLOOR = 4,
  FLOOR_TYPE = 5,
  FURNITURE = 6,
  CEILLING = 7,
  FEED = 8,       // エサチケ
  PET = 9,        // SSR ペット
  ACC = 10,       // おしゃれアクセサリ
};


//ふくびき なにをゲットしたか抽選、実際の引いたもの追加するのはメニュー側（引いたものがモーション反映される）
function TitleStandAloneControl::roomGetFukubikiData(_chara, m_parent) {
  local _data = {type = 0,item = 0,pet_kind = 0,chara = 0,part = 0};

//確率設定 googleスプレッドシートで指定 https://docs.google.com/spreadsheets/d/1pKLRQOVartYSYQrITixEyXChtB07hj1Gw5okqeRm2Z8/edit#gid=1821120043
// ここから貼り付ける
local _v = rand() % 172;
if (_v >= 162) { _data = getFukubikiFRAME(_data, _chara); }
else if (_v >= 152) { _data = getFukubikiWALL(_data, _chara); }
else if (_v >= 142) { _data = getFukubikiWALL_FRONT(_data, _chara); }
else if (_v >= 132) { _data = getFukubikiWALL_SIDE(_data, _chara); }
else if (_v >= 122) { _data = getFukubikiFLOOR(_data, _chara); }
else if (_v >= 112) { _data = getFukubikiFLOOR_TYPE(_data, _chara); }
else if (_v >= 72) { _data = getFukubikiFURNITURE(_data, _chara); }
//
else if (_v >= 62) { _data = getFukubikiCEILLING(_data, _chara); }
else if (_v >= 35) { _data = getFukubikiFEED_BRONZE(_data, _chara); }
else if (_v >= 26) { _data = getFukubikiFEED_SILVER(_data, _chara); }
else if (_v >= 23) { _data = getFukubikiFEED_GOLD(_data, _chara); }
else if (_v >= 20) { _data = getFukubikiPET(_data, _chara); }
else if (_v >= 0) { _data = getFukubikiACC(_data, _chara); }
//
// ここまで貼り付ける

// ペット家具5つは、持っていなければ確定でゲット [目的] ペットがいるのに部屋に配置できないのはプレイヤーのストレスが大きいので
  if (_data.type == FUKUBIKI_ITEM.FURNITURE) {
    for (local _item = 27; _item < 27 + 5; _item++) { // 27とか5とかは決め打ち。c_furniture_pet_kind 参照のこと。この5個でテスト済み。
      if (!isInFukubikiPetFurniture_byRoomGuiGetItemLevel(_item, m_parent)) {
        // 持っていない場合
        _data.item = _item;
        break;
      }
    }
  }

  if (!isMasterBuild() && ::g_emu_task.getAttribute("x-roomjitan") == DEV_ROOM_JITAN_FUKUBIKI_FURNITURE) {
//家具のみ排出 デバッグ用に追加
    _data = getFukubikiFURNITURE(_data, _chara);
  }
  if (!isMasterBuild() && ::g_emu_task.getAttribute("x-roomjitan") == DEV_ROOM_JITAN_FUKUBIKI_PET) {
//ペットのみ排出 デバッグ用に追加
    _data = getFukubikiPET(_data, _chara);
  }

/*
  if (!isMasterBuild() && ::g_emu_task.getAttribute("x-roomjitan")) {
//ペットチケット デバッグ用に追加
    local _grade = rand() % 3;
    roomGuiSetFeedTicket(_grade , roomGuiGetFeedTicket(_grade) + 1);
  }
*/

  return _data;
}
function TitleStandAloneControl::getFukubikiFurnitureItemNum(_type) {
  // title_const.nutで家具の数定義
  local c_furiture_item_num  = [HS_ROOM_ITEM_NUM_1,HS_ROOM_ITEM_NUM_2  ,HS_ROOM_ITEM_NUM_3  ,HS_ROOM_ITEM_NUM_4,
                                HS_ROOM_ITEM_NUM_5,HS_ROOM_ITEM_NUM_6  ,HS_ROOM_ITEM_NUM_7  ,HS_ROOM_ITEM_NUM_8];
  return c_furiture_item_num[_type];
}
function TitleStandAloneControl::getFukubikiFRAME(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.FRAME;
  // FUKUBIKI_ITEM.FRAME のなかでの排出率は一律同じ
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiWALL(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.WALL;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiWALL_FRONT(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.WALL_FRONT;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiWALL_SIDE(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.WALL_SIDE;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiFLOOR(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.FLOOR;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiFLOOR_TYPE(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.FLOOR_TYPE;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiFURNITURE(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.FURNITURE;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiCEILLING(_data, _chara) {
  _data.type = FUKUBIKI_ITEM.CEILLING;
  _data.item = rand() % getFukubikiFurnitureItemNum(_data.type);
  return _data;
}
function TitleStandAloneControl::getFukubikiFEED_BRONZE(_data, _chara) {
  local _grade = 2; // >_grade 金０銀１銅２
  _data.type = FUKUBIKI_ITEM.FEED;
  _data.item = _grade;
  return _data;
}
function TitleStandAloneControl::getFukubikiFEED_SILVER(_data, _chara) {
  local _grade = 1;
  _data.type = FUKUBIKI_ITEM.FEED;
  _data.item = _grade;
  return _data;
}
function TitleStandAloneControl::getFukubikiFEED_GOLD(_data, _chara) {
  local _grade = 0;
  _data.type = FUKUBIKI_ITEM.FEED;
  _data.item = _grade;
  return _data;
}
function TitleStandAloneControl::getFukubikiPET(_data, _chara) {
  local _kind = rand() % 4; // イヌネコトリハム
  local _pet = rand() % ((_kind == ROOM_PET.CAT) ? 6 : 5);  // ネコは種類が多いらしい？

  _data.type = FUKUBIKI_ITEM.PET;
  _data.pet_kind = _kind;
  _data.item = _pet;
  return _data;
}
function TitleStandAloneControl::getFukubikiACC(_data, _chara) {
//仮で現在のキャラだけ
  local _part = rand() % 5;
  local _type = rand() % getRoomCharaAccessaryNum(_chara, _part);

  _data.type = FUKUBIKI_ITEM.ACC;
  _data.chara = _chara;
  _data.part = _part;
  _data.item = _type;
  return _data;
}


// その家具を持っているか
function TitleStandAloneControl::isInFukubikiPetFurniture_byRoomGuiGetItemLevel(_furnitureItemId, m_parent) {
  local _item = m_parent._calc_item_num(FUKUBIKI_ITEM.FURNITURE, _furnitureItemId);
  local _level = roomGuiGetItemLevel(_item);
//  winPrintf("isInFukubikiPetFurniture_byRoomGuiGetItemLevel [%d]\n", _level);
  if (_level) return true;
  return false;
}


// ESP者ランクアップ時に、アイテムをゲット
function TitleStandAloneControl::roomEsperRankupBonusItem() {
  // エサチケ
  // ゴールド1枚もらえる！
  {
    local _grade = 0; // // >_grade 金０銀１銅２
    local _num = 1; // もらえるチケ枚数
    // [ゴールドの理由] 派手なほうがランクアップの豪華賞品感が出るので
    roomGuiSetFeedTicket(_grade , roomGuiGetFeedTicket(_grade) + _num);
  }
  // ふくびき券
  // 10連ふくびき券もらえる！
  {
    local _num = 10; // もらえるチケ枚数
    roomGuiSetGachaTicket(roomGuiGetGachaTicket() + _num);
  }
}


//ミッションのカテゴリー別、実際に使われている数 _category == 5 は全数取得
function TitleStandAloneControl::getRoomMissionNum(_category) {
  local c_mission_num = [10,28,5,8,4];

  if (_category >= HS_ROOM_MISSION_CAT_NUM) {
    local _total = 0;
    for (local i=0;i<HS_ROOM_MISSION_CAT_NUM;i++) _total += c_mission_num[i];
    return _total;
  }

  return c_mission_num[_category];
}

