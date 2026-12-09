/*
  いろりの部屋
    SE  ※追加で溝口さんに作成いただいたもの
*/

/*
  テスト
     以下のように書けばよい
       title_standalone_mission_table.nut 50
         function TitleStandAloneControl::getMissionSupportType(_missionId) {
          //test ボイス サポート選択画面になるたびにSE再生
          ::g_menu_sound._play_se("se_esprade_ac_challenge_ready1",null);
*/

function TitleStandAloneControl::playSeRoomChange() {
  switch (rand() % 2) {
  case 0: ::g_menu_sound._play_se("se_esprade_room_change1",null); break;  // 新規ジングル演奏 いろりの部屋
  case 1: ::g_menu_sound._play_se("se_esprade_room_change2",null); break;
  }
}

function TitleStandAloneControl::playSeMissionClear() {
/*
mission内容によって分ける可能性あり
ひとまずランダム
*/
  switch (rand() % 2) {
  case 0: ::g_menu_sound.on_se("se_esprade_room_area_clear1"); break;  // 新規ジングル演奏 いろりの部屋
  case 1: ::g_menu_sound.on_se("se_esprade_room_area_clear2"); break;
  }
}

function TitleStandAloneControl::playSeFukubikiStart(_isRare) {
  if (_isRare) {
    ::g_menu_sound._play_se("se_esprade_room_gacha_start2",null);
  } else {
    ::g_menu_sound._play_se("se_esprade_room_gacha_start1",null);  // 新規ジングル演奏 いろりの部屋
  }
}

function TitleStandAloneControl::playSeFukubikiGet(_isRare) {
  if (_isRare) {
    ::g_menu_sound._play_se("se_esprade_room_gacha_get2",null); 
  } else {
    ::g_menu_sound._play_se("se_esprade_room_gacha_get1",null);   // 新規ジングル演奏 いろりの部屋
  }
}

function TitleStandAloneControl::playSeFurnitureSet() {
  switch (rand() % 3) {
  case 0: ::g_menu_sound._play_se("se_esprade_room_kagu_set1",null); break;  // 新規ジングル演奏 いろりの部屋
  case 1: ::g_menu_sound._play_se("se_esprade_room_kagu_set2",null); break;
  case 2: ::g_menu_sound._play_se("se_esprade_room_kagu_set3",null); break;
  }
}

function TitleStandAloneControl::playSeFurnitureDelete() {
  ::g_menu_sound._play_se("se_esprade_room_kagu_out",null);
}

function TitleStandAloneControl::playSeDressUp() {
  ::g_menu_sound._play_se("se_esprade_room_osyare",null);  // 新規ジングル演奏 いろりの部屋
}

function TitleStandAloneControl::playSePetExpUp() {
/*
課題
  pet_moguとタイミングが被っている
対策案
  ペットレベルアップ用のSEにする
  課題
    ペットレベルアップの検知が必要です
    案
      TODO  検知を実装します
      ペット経験値アップ処理ループにて、
      ループ1回ごとにペットレベルを監視、
      前回と違うペットレベルになったらジングル
      
      場所
        title_mode_room_sub.nut 863
          function _ticket_use(_grade) {
    課題
      ペットレベルアップ用は、gacha_get2ジングルの派手なもののほうがよいのでは？
        また、やったー、よろしくな、などのボイスもあってよいのでは？
      対策
        様子見
    課題
      ペットレベルアップはスキップができるので、
      スキップした場合もジングルが鳴るようチェックが必要
      対策案
        そうする。非スキップ時にレベルアップを鳴らしたフラグ、を用意し、
        ループ終了後にそのフラグが下がって、かつループ前とレベルが違ってたら、鳴らす
*/
  ::g_menu_sound._play_se("se_esprade_room_pet_exp_up",null);  // 新規ジングル演奏 いろりの部屋
}

function TitleStandAloneControl::playSePetMogu() {
  switch (rand() % 3) {
  case 0: ::g_menu_sound._play_se("se_esprade_room_pet_mogu1",null); break;  // 新規ジングル演奏 いろりの部屋
  case 1: ::g_menu_sound._play_se("se_esprade_room_pet_mogu2",null); break;
  case 2: ::g_menu_sound._play_se("se_esprade_room_pet_mogu3",null); break;
  }
}
