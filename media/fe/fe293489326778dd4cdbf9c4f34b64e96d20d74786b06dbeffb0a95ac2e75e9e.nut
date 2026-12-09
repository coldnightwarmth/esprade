
//====================
// いろりの部屋


const IRORI_ROOM_PET_GRADE_MAX = 999;
const IRORI_ROOM_ACC_LEVEL_MAX = 999;

const IRORI_ROOM_MISSION_SKILL_MAX = 99;

function _range_correct( _value, _min, _max) {
  local _v = _value;
  if (_v < _min) _v = _min;
  if (_v > _max) _v = _max;
  return _v;
}


// キャラ
function TitleStandAloneControl::roomGuiGetChara() {
  local _v = hs_readRoom(HS_ROOM_CHARA);
  if (_v < 0 || _v > ESPRADE_CHARA_NUM) _v = 0;
  return _v;
}
function TitleStandAloneControl::roomGuiSetChara(_v) {
  if (_v < 0 || _v > ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_CHARA, _v);
}


// キャラEXP
function TitleStandAloneControl::roomGuiGetCharaEXP(_chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_EXP + _chara);
}
function TitleStandAloneControl::roomGuiSetCharaEXP(_chara,_v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_EXP + _chara, _v);
}
function TitleStandAloneControl::roomGuiGetCharaRank(_chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 1;
  local _v = hs_readRoom(HS_ROOM_EXP + _chara);

  return getRoomCharaExp2Level(_v);
}
//次のレベルへ必要な経験値
function TitleStandAloneControl::roomGuiGetCharaEXPNext(_chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  local _v = hs_readRoom(HS_ROOM_EXP + _chara);

  local _level = getRoomCharaExp2Level(_v);
  if (_level >= CHARA_LEVEL_MAX) return 0;
  return  getRoomCharaNextExpFromLevel(_level) - _v;
}
function TitleStandAloneControl::roomGuiGetCharaRankGauge(_chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0.0;
  local _v = hs_readRoom(HS_ROOM_EXP + _chara);

  local _level = getRoomCharaExp2Level(_v);
  if (_level >= CHARA_LEVEL_MAX) return 1.0;

  local _next = getRoomCharaNextExpFromLevel(_level);
  local _prev = 0;
  if (_level > 1) _prev = getRoomCharaNextExpFromLevel(_level - 1);

  return ((_next - _prev) - roomGuiGetCharaEXPNext(_chara)).tofloat() / (_next - _prev).tofloat();
}



// チケット
function TitleStandAloneControl::roomGuiGetGachaTicket() {
  local _v = hs_readRoom(HS_ROOM_GACHA_TICKET);
  if (_v < 0) _v = 0;
  if (_v > 99999) _v = 99999;
  return _v;
}
function TitleStandAloneControl::roomGuiSetGachaTicket(_v) {
  if (_v < 0) _v = 0;
  if (_v > 99999) _v = 99999;
  hs_writeRoom(HS_ROOM_GACHA_TICKET, _v);
}

function TitleStandAloneControl::roomGuiGetFeedTicket(_grade) {
  local _v = hs_readRoom(HS_ROOM_FEED_GOLD + _grade);
  if (_v < 0) _v = 0;
  if (_v > 9999) _v = 9999;
  return _v;
}
function TitleStandAloneControl::roomGuiSetFeedTicket(_grade , _v) {
  if (_v < 0) _v = 0;
  if (_v > 9999) _v = 9999;
  hs_writeRoom(HS_ROOM_FEED_GOLD + _grade, _v);
}

function TitleStandAloneControl::roomGuiGetJudgeMoney() {
  local _v = hs_readRoom(HS_ROOM_JUDGE_MONEY);
  if (_v < 0) _v = 0;
  if (_v > 999999999) _v = 999999999;
  return _v;
}
function TitleStandAloneControl::roomGuiSetJudgeMoney(_v) {
  if (_v < 0) _v = 0;
  if (_v > 999999999) _v = 999999999;
  hs_writeRoom(HS_ROOM_JUDGE_MONEY, _v);
}

function TitleStandAloneControl::roomGuiGetNextTicketMoney() {
  local _v = hs_readRoom(HS_ROOM_NEXT_TICKET_MONEY);
//初期値0は100とする
  if (_v < 100) _v = 100;
  if (_v > 1000000000) _v = 1000000000;
  return _v;
}
function TitleStandAloneControl::roomGuiSetNextTicketMoney(_v) {
  if (_v < 100) _v = 100;
  if (_v > 1000000000) _v = 1000000000;
  hs_writeRoom(HS_ROOM_NEXT_TICKET_MONEY, _v);
}

function TitleStandAloneControl::roomGuiGetAliceOpened() {
  local _v = hs_readRoom(HS_ROOM_ALICE_OPENED);
  if (_v < 0) _v = 0;
  if (_v > 15) _v = 15;
  return _v;
}
function TitleStandAloneControl::roomGuiSetAliceOpened(_v) {
  if (_v < 0) _v = 0;
  if (_v > 15) _v = 15;
  hs_writeRoom(HS_ROOM_ALICE_OPENED, _v);
}
function TitleStandAloneControl::roomGuiGetCharaOpened(_chara) {
  local _v = hs_readRoom(HS_ROOM_ALICE_OPENED);
  if (_v == 8) _v = 15;//過去のデータとの互換性
  switch (_chara) {
  case 0:
    return (_v & 1) ? true : false;
    break;
  case 1:
    return (_v & 2) ? true : false;
    break;
  case 2:
    return (_v & 4) ? true : false;
    break;
  case 3:
    return (_v & 8) ? true : false;
    break;
  }
  return false;
}
function TitleStandAloneControl::roomGuiSetCharaOpened(_chara) {
  local _v = hs_readRoom(HS_ROOM_ALICE_OPENED);
  switch (_chara) {
  case 0:
    hs_writeRoom(HS_ROOM_ALICE_OPENED, _v | 1);
    break;
  case 1:
    hs_writeRoom(HS_ROOM_ALICE_OPENED, _v | 2);
    break;
  case 2:
    hs_writeRoom(HS_ROOM_ALICE_OPENED, _v | 4);
    break;
  case 3:
    hs_writeRoom(HS_ROOM_ALICE_OPENED, _v | 8);
    break;
  }
}
function TitleStandAloneControl::roomGuiGetCharaOpenedNum() {
  local _v = hs_readRoom(HS_ROOM_ALICE_OPENED);
  if (_v == 8) _v = 15;//過去のデータとの互換性

  local _count = 0;
  for (local i=0;i<4;i++) {
    if (_v & (1 << i)) _count++;
  }
  return _count;
}


//キャラ別PET
function TitleStandAloneControl::roomGuiGetCharaPetEXP(_chara, _pet) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_EXP_1 + _p);
//  return _range_correct( _v, 0, PET_EXP_MAX);
  return _v;
}
function TitleStandAloneControl::roomGuiSetCharaPetEXP(_chara, _pet, _value) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
//  local _v = _range_correct( _value, 0, PET_EXP_MAX);
  local _v = _value;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_EXP_1 + _p, _v);
}


function TitleStandAloneControl::roomGuiGetCharaPetLevel(_chara, _pet) {
  local _v = roomGuiGetCharaPetEXP(_chara, _pet);

  return getRoomPetExp2Level(_v);
}
function TitleStandAloneControl::roomGuiGetCharaPetEXPNext(_chara, _pet) {
  local _v = roomGuiGetCharaPetEXP(_chara, _pet);

  local _level = getRoomPetExp2Level(_v);
  if (_level >= PET_LEVEL_MAX) return 0;
  return  getRoomPetNextExpFromLevel(_level) - _v;
}
function TitleStandAloneControl::roomGuiGetCharaPetGuage(_chara, _pet) {
  local _v = roomGuiGetCharaPetEXP(_chara, _pet);

  local _level = getRoomPetExp2Level(_v);
  if (_level >= PET_LEVEL_MAX) return 1.0;

  local _next = getRoomPetNextExpFromLevel(_level);
  local _prev = 0;
  if (_level > 1) _prev = getRoomPetNextExpFromLevel(_level - 1);

  return ((_next - _prev) - roomGuiGetCharaPetEXPNext(_chara, _pet)).tofloat() / (_next - _prev).tofloat();
}


//設置ペット種類 0は未設置
function TitleStandAloneControl::roomGuiGetCharaPetType(_chara, _pet) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_TYPE_1 + _p);
  return _range_correct( _v, 0, 6);
}
function TitleStandAloneControl::roomGuiSetCharaPetType(_chara, _pet, _value) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = _range_correct( _value, 0, 6);
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_TYPE_1 + _p, _v);
}
//設置ペット位置 0は未設置
function TitleStandAloneControl::roomGuiGetCharaPetPos(_chara, _pet) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_1 + _p);
  return _range_correct( _v, 0, 35);
}
function TitleStandAloneControl::roomGuiSetCharaPetPos(_chara, _pet, _value) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = _range_correct( _value, 0, 35);
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _c * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_PET_1 + _p, _v);
}




//ペット開放状況
function TitleStandAloneControl::roomGuiGetPetPossession(_kind, _pet) {
  local _k = _range_correct( _kind, 0, HS_ROOM_PET_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = hs_readRoom(HS_ROOM_PET_GRADE_OFFSET + HS_ROOM_PET_TYPE_NUM * _k + _p);
  return _range_correct( _v, 0, IRORI_ROOM_PET_GRADE_MAX);
}
function TitleStandAloneControl::roomGuiSetPetPossession(_kind, _pet, _value) {
  local _k = _range_correct( _kind, 0, HS_ROOM_PET_NUM - 1);
  local _p = _range_correct( _pet, 0, HS_ROOM_PET_TYPE_NUM - 1);
  local _v = _range_correct( _value, 0, IRORI_ROOM_PET_GRADE_MAX);
  hs_writeRoom(HS_ROOM_PET_GRADE_OFFSET + HS_ROOM_PET_TYPE_NUM * _k + _p, _v);
}
function TitleStandAloneControl::roomGuiIncPetPossession(_kind, _pet) {
  local _v = roomGuiGetPetPossession(_kind, _pet);
  if (_v < IRORI_ROOM_PET_GRADE_MAX) roomGuiSetPetPossession(_kind, _pet, _v + 1);
}


//アクセサリー開放状況
function TitleStandAloneControl::roomGuiGetAccPossession(_chara, _part, _type) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _part, 0, HS_ROOM_ACC_PART_NUM - 1);
  local _t = _range_correct( _type, 0, HS_ROOM_ACC_TYPE_NUM - 1);
  local _v = hs_readRoom(HS_ROOM_ACC_LEVEL_OFFSET + ESPRADE_CHARA_NUM * HS_ROOM_ACC_PART_NUM * _t + HS_ROOM_ACC_PART_NUM * _c + _p);
  return _range_correct( _v, 0, IRORI_ROOM_ACC_LEVEL_MAX);
}
function TitleStandAloneControl::roomGuiSetAccPossession(_chara, _part, _type, _value) {
  local _c = _range_correct( _chara, 0, ESPRADE_CHARA_NUM - 1);
  local _p = _range_correct( _part, 0, HS_ROOM_ACC_PART_NUM - 1);
  local _t = _range_correct( _type, 0, HS_ROOM_ACC_TYPE_NUM - 1);
  local _v = _range_correct( _value, 0, IRORI_ROOM_ACC_LEVEL_MAX);
  hs_writeRoom(HS_ROOM_ACC_LEVEL_OFFSET + ESPRADE_CHARA_NUM * HS_ROOM_ACC_PART_NUM * _t + HS_ROOM_ACC_PART_NUM * _c + _p, _v);
}
function TitleStandAloneControl::roomGuiIncAccPossession(_chara, _part, _type) {
  local _v = roomGuiGetAccPossession(_chara, _part, _type);
  if (_v < IRORI_ROOM_ACC_LEVEL_MAX) roomGuiSetAccPossession(_chara, _part, _type, _v + 1);
}


// 家具
function TitleStandAloneControl::roomGuiGetFurniture( _chara, _x, _y) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  if (_x < 0 || HS_ROOM_LAYOUT_FURNITURE_WIDTH - 1 < _x) return 0;
  if (_y < 0 || HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1 < _y) return 0;

  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FURNITURE + _y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + _x);
}
function TitleStandAloneControl::roomGuiSetFurniture( _chara, _x, _y, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  if (_x < 0 || HS_ROOM_LAYOUT_FURNITURE_WIDTH - 1 < _x) return;
  if (_y < 0 || HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1 < _y) return;

  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FURNITURE + _y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + _x, _v);
}


function TitleStandAloneControl::roomGuiGetEmote( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;

  local _ret = {};

  local _v = hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_EMOTE );

  _ret["x"] <- _v % HS_ROOM_LAYOUT_FURNITURE_WIDTH;
  _ret["y"] <- _v / HS_ROOM_LAYOUT_FURNITURE_WIDTH;

  return _ret;
}
function TitleStandAloneControl::roomGuiSetEmote( _chara, _x, _y) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  if (_x < 0 || HS_ROOM_LAYOUT_FURNITURE_WIDTH - 1 < _x) return;
  if (_y < 0 || HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1 < _y) return;

  local _v = _y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + _x;

  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_EMOTE , _v);
}



function TitleStandAloneControl::roomGuiGetFrame( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FRAME );
}
function TitleStandAloneControl::roomGuiSetFrame( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FRAME , _v);
}

function TitleStandAloneControl::roomGuiGetWall( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL );
}
function TitleStandAloneControl::roomGuiSetWall( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL , _v);
}

function TitleStandAloneControl::roomGuiGetWallFront( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_F );
}
function TitleStandAloneControl::roomGuiSetWallFront( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_F , _v);
}

function TitleStandAloneControl::roomGuiGetWallFrontType( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_F_T );
}
function TitleStandAloneControl::roomGuiSetWallFrontType( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_F_T , _v);
}

function TitleStandAloneControl::roomGuiGetWallSide( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_S );
}
function TitleStandAloneControl::roomGuiSetWallSide( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_WALL_S , _v);
}

function TitleStandAloneControl::roomGuiGetFloor( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FLOOR );
}
function TitleStandAloneControl::roomGuiSetFloor( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FLOOR , _v);
}

function TitleStandAloneControl::roomGuiGetFloorType( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FLOOR_TYPE );
}
function TitleStandAloneControl::roomGuiSetFloorType( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_FLOOR_TYPE , _v);
}

function TitleStandAloneControl::roomGuiGetCeilling( _chara) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_CEILLING );
}
function TitleStandAloneControl::roomGuiSetCeilling( _chara, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_CEILLING , _v);
}

function TitleStandAloneControl::roomGuiGetAccessory( _chara, _part) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  if (_part < 0 || _part >= HS_ROOM_LAYOUT_ACCESSORY_MAX) return 0;
  return hs_readRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_ACCESSORY_1 + _part );
}
function TitleStandAloneControl::roomGuiSetAccessory( _chara, _part, _v) {
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  if (_part < 0 || _part >= HS_ROOM_LAYOUT_ACCESSORY_MAX) return 0;
  hs_writeRoom(HS_ROOM_LAYOUT_OFFSET + _chara * HS_ROOM_LAYOUT_SIZE + HS_ROOM_LAYOUT_ACCESSORY_1 + _part , _v);
}

// 家具レベル
function TitleStandAloneControl::roomGuiGetItemLevel(_item) {
  if (_item >= HS_ROOM_ITEM_LEVEL_NUM) return 0;

  local _v = hs_readRoom(HS_ROOM_ITEM_LEVEL_OFFSET + _item);
  if (_v < 0) _v = 0;
  if (_v > 999) _v = 999;
  return _v;
}
function TitleStandAloneControl::roomGuiSetItemLevel( _item, _v) {
  if (_item >= HS_ROOM_ITEM_LEVEL_NUM) return;

  if (_v < 0) _v = 0;
  if (_v > 999) _v = 999;
  hs_writeRoom(HS_ROOM_ITEM_LEVEL_OFFSET + _item, _v);
}



// ミッション状況 _mission(1-100) _chara(0-3)

function TitleStandAloneControl::roomGuiCalcMissionOffset( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return HS_ROOM_MISSION_OFFSET;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return HS_ROOM_MISSION_OFFSET;
  return HS_ROOM_MISSION_OFFSET + _chara * HS_ROOM_MISSION_NUM * HS_ROOM_MISSION_SIZE + (_mission-1) * HS_ROOM_MISSION_SIZE;
}

//プレイ回数
function TitleStandAloneControl::roomGuiGetMissionPlayed( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_PLAYED);
}
function TitleStandAloneControl::roomGuiSetMissionPlayed( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_PLAYED, _v);
}
function TitleStandAloneControl::roomGuiIncreaseMissionPlayed( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  roomGuiSetMissionPlayed( _mission, _chara, roomGuiGetMissionPlayed(_mission, _chara) + 1);
}

function TitleStandAloneControl::roomGuiGetAllMissionPlayed() {
  local c_mission_offset = [ROOM_MISSION_NOVICE_01,ROOM_MISSION_STORY_01,ROOM_MISSION_SCORE_01,ROOM_MISSION_ARRANGE_01,ROOM_MISSION_CHALLENGE_01];  // STORYの次はSCOREとなります。また、TECHは廃止しました（CHALLENGEに吸収されました）
//  local c_mission_num = [10,28,5,8,4];

  local _count = 0;
  for (local _chara = 0 ; _chara < ESPRADE_CHARA_NUM; _chara++) {
    for(local i=0;i<HS_ROOM_MISSION_CAT_NUM;i++) {
      local _cat_num = getRoomMissionNum(i);
      for (local j=0;j<_cat_num;j++)
        if (roomGuiGetMissionPlayed( c_mission_offset[i] + j, _chara)) _count++;
    }
  }
  if (_count == getRoomMissionNum(HS_ROOM_MISSION_CAT_NUM) * ESPRADE_CHARA_NUM) return true;
  return false;
}

//キャラ別ミッションクリア率
function TitleStandAloneControl::roomGuiGetMissionClearRank(_chara) {
  local c_mission_offset = [ROOM_MISSION_NOVICE_01,ROOM_MISSION_STORY_01,ROOM_MISSION_SCORE_01,ROOM_MISSION_ARRANGE_01,ROOM_MISSION_CHALLENGE_01];  // STORYの次はSCOREとなります。また、TECHは廃止しました（CHALLENGEに吸収されました）

  local _count = 0;
  for(local i=0;i<HS_ROOM_MISSION_CAT_NUM;i++) {
    local _cat_num = getRoomMissionNum(i);
    for (local j=0;j<_cat_num;j++)
      if (roomGuiGetMissionClear( c_mission_offset[i] + j, _chara)) _count++;
  }

  local _rate = _count * 100 / getRoomMissionNum(HS_ROOM_MISSION_CAT_NUM);
//printf("_rate = %d\n",_rate);
/*
  ・なし … 0％～24.99
　・アクアマリン（アメジスト） … 25％～49.99％
　・ガーネット（ルビー） 50％～74.99％
　・ペリドット（エメラルド） … 75％～99.99％
　・ダイアモンド … 100％
*/
  if (_rate >= 100) return 10;
  if (_rate >= 75) return 7;
  if (_rate >= 50) return 4;
  if (_rate >= 25) return 1;
  return 0;
}


//最終サポート選択
function TitleStandAloneControl::roomGuiGetMissionSupport( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_SUPPORT);
}
function TitleStandAloneControl::roomGuiSetMissionSupport( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_SUPPORT, _v);
}

//成功回数
function TitleStandAloneControl::roomGuiGetMissionClear( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_CLEAR);
}
function TitleStandAloneControl::roomGuiSetMissionClear( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_CLEAR, _v);
}
function TitleStandAloneControl::roomGuiIncreaseMissionClear( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  roomGuiSetMissionClear( _mission, _chara, roomGuiGetMissionClear(_mission, _chara) + 1);
}

//失敗回数
function TitleStandAloneControl::roomGuiGetMissionFail( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_FAIL);
}
function TitleStandAloneControl::roomGuiSetMissionFail( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_FAIL, _v);
}
function TitleStandAloneControl::roomGuiIncreaseMissionFail( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  roomGuiSetMissionFail( _mission, _chara, roomGuiGetMissionFail(_mission, _chara) + 1);
}

//うまさ
function TitleStandAloneControl::roomGuiGetMissionSkill( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_SKILL);
}
function TitleStandAloneControl::roomGuiSetMissionSkill( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_SKILL, _v);
}
function TitleStandAloneControl::roomGuiIncreaseMissionSkill( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  local _v = roomGuiGetMissionSkill(_mission, _chara)
  if (_v < IRORI_ROOM_MISSION_SKILL_MAX) roomGuiSetMissionSkill( _mission, _chara, _v + 1);
}
function TitleStandAloneControl::roomGuiDecreaseMissionSkill( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  local _v = roomGuiGetMissionSkill(_mission, _chara)
  if (_v > 0) roomGuiSetMissionSkill( _mission, _chara, _v - 1);
}

//攻略成績
function TitleStandAloneControl::roomGuiGetMissionStar( _mission, _chara) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return 0;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return 0;
  return hs_readRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_STAR);
}
function TitleStandAloneControl::roomGuiSetMissionStar( _mission, _chara, _v) {
  if (_mission <= 0 || _mission > HS_ROOM_MISSION_NUM) return;
  if (_chara < 0 || _chara >= ESPRADE_CHARA_NUM) return;
  hs_writeRoom(roomGuiCalcMissionOffset(_mission, _chara) + HS_ROOM_MISSION_STAR, _v);
}
function TitleStandAloneControl::roomGuiSetMissionStarSupport( _mission, _chara, _type) {
  if (_type < 0 || 4 < _type) return;
  if (_type == 4) {
    roomGuiSetMissionStar( _mission, _chara, 16);
  } else {
    local _table = [1,2,4,8];
    local _v = roomGuiGetMissionStar( _mission, _chara);
    roomGuiSetMissionStar( _mission, _chara, (_v & 15) | _table[_type]);
  }
}
function TitleStandAloneControl::roomGuiGetMissionStarData( _mission, _chara) {
  local _star = 0;
  if (!(_mission <= 0 || _mission > HS_ROOM_MISSION_NUM || _chara < 0 || _chara >= ESPRADE_CHARA_NUM))
    _star = roomGuiGetMissionStar(_mission, _chara);

//攻略成績
  local _clear = 0;
  if (_star >= 16) _clear = 5;
  else if (_star > 0) _clear = 1;
  local _type = 0;
  local _big = 0;
  local _small = 0;
  if (_clear == 5) {
    _type = 1;
    _big = 1;
  } else if (_clear == 1) {
    _type = 2;
    _small = _star;
  }
  return {type = _type,big = _big,small = _small};
}


//ランキング
  function TitleStandAloneControl::roomRegistRanking() {
    // アップロード用の構造体を生成
    local _replay_path = conv_path(STRUCT_REPLAY_PATH);
    local _rsc = Resource();
    _rsc.load(_replay_path);
    while (_rsc.loading) wait(0);
    local _struct_dst = Struct(_rsc.find(_replay_path));
    _struct_dst.clear();

    local entry = RankingEntry();
    entry.m_score = roomGuiGetJudgeMoney();
    entry.m_attachment_data = _struct_dst;

    entry.m_columns["0"] <- 0;
    entry.m_columns["1"] <- 0;
    entry.m_columns["2"] <- ::get_countrycode(); // 国
    entry.m_columns["3"] <- 0;

    if (System.getSpec() == "ps4") {
      entry.m_account_id_h = ::g_AccountId_H;
      entry.m_account_id_l = ::g_AccountId_L;
    }

    local dialog = MotionDialogInfo();
    dialog.init(DIALOG_INFO_LEADERBOARD_UPLOAD, 1);
    dialog.open();

    local boardIdArray = ["99"];
    local result = ::g_ranking_manager.recordEntry(boardIdArray, entry, 0);

    dialog.close();
    dialog = null;

    if (!::g_ranking_manager.isSucceeded(result)) {
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
    }
  }

//返り値：失敗時、またはボードが空の時はnull
  function TitleStandAloneControl::roomReadRanking(_filter_id,_start = 1,_count = 10) {
    local boardTable = ["99"];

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


//勝利条件
  function TitleStandAloneControl::getMissionWinConditionMotionVariable(_mission) {
    local _spt = getMissionSupportType(_mission);
    if (_spt == SPT_ARRANGE_POWER) return 14;
    if (_spt == SPT_ARRANGE_SPEED) return 13;

    switch (getMissionWinCondition(_mission)) {
    case MWC_NEXT_AREA : return 1;
    case MWC_DEFEAT_BOSS_OR_MID_BOSS : return 11;//
    case MWC_DEFEAT_STAGE_BOSS : return 11;
    case MWC_FORM2 : return 1;//
    case MWC_FORM3 : return 1;//
    case MWC_FORM4 : return 1;//
    case MWC_FORM5 : return 1;//
    case MWC_DEFEAT_SECRET_BOSS : return 9;
    case MWC_ALL_CLEAR_OR_MISS : return 15;//
    case MWC_ALL_CLEAR : return 9;
    case MWC_SCROLL : return 1;//
    case MWC_DEFEAT_MID_BOSS_OR_SCROLL : return 1;//

    case MWC_LIFE_UP_ITEM_GET : return 12 ;//
    case MWC_X16_START : return 16;//
    case MWC_MOVIE : return 2;//
    case MWC_A_SHOT : return 3;//
    case MWC_B_SHOT : return 4;//
    case MWC_C_SHOT : return 5;//
    case MWC_C_SHOT_MAX : return 7;//
    case MWC_YEN_100GET : return 17;//
    case MWC_DEFEAT_ATOMIC5_OR_SCROLL : return 1;//
    }

    return 0;
  }

//失敗条件
  function TitleStandAloneControl::getMissionLoseConditionMotionVariable(_mission) {
    if (_mission == 72) return 12;
    if (_mission == 91) return 4;

    switch (getMissionLoseCondition(_mission)) {

    case MLC_REWIND_20 :
    case MLC_REWIND_10 :
    case MLC_REWIND_05 :
    case MLC_REWIND_04 :
    case MLC_REWIND_03 :
    case MLC_REWIND_02 :
      return 1;
    case MLC_MISS : return 2;
    case MLC_ELAPSED_10SEC_OR_MISS : return 6;

    case MLC_ELAPSED_25SEC_OR_MISS : return 11;//3か所ある
    case MLC_NONE : return 10;//
    }
    return 0;
  }

