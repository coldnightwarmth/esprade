//----------------------------------------------------------------------
// タイトル個別定義
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_title_gadget_motion <- ResourceCache();

// セーブデータ構造体のフォーマットバージョン
enum BackupStructVersion {
  // system
  SYSTEM_DATA           = 0x00010015,
  SYSTEM_ARCHIVE        = 0x00010000,
  SOUND_PLAY_LIST       = 0x00010000,

  // title
  TITLE_DATA            = 0x00010015,
  TITLE_SOUND_PLAY_LIST = 0x00010000,
  EMU_STATE             = 0x00010020,
  EMU_REPLAY            = 0x00010019,
  EMU_STATE_PACK        = 0x00010020,
};

// ランキング種別
const LEADERBOARD_TYPE_FILTER_ALL   = "all";
const LEADERBOARD_TYPE_FILTER_SHIP1 = "ship1";	// YUSUKE
const LEADERBOARD_TYPE_FILTER_SHIP2 = "ship2";	// JB
const LEADERBOARD_TYPE_FILTER_SHIP3 = "ship3";	// IRORI
const LEADERBOARD_TYPE_FILTER_SHIP4 = "ship4";	// ALICE

const LEADERBOARD_MODE_ARCADE  = "scoreattack_arcade";
const LEADERBOARD_MODE_SEASY   = "scoreattack_seasy";
const LEADERBOARD_MODE_PREMIUM = "scoreattack_premium";
const LEADERBOARD_MODE_CUSTOM  = "scoreattack_custom";

const LEADERBOARD_ENUM_ARCADE  = 0;
const LEADERBOARD_ENUM_SEASY   = 1;
const LEADERBOARD_ENUM_PREMIUM = 2;
const LEADERBOARD_ENUM_CUSTOM  = 3;




const RANKING_TAB_NET    = 0;
const RANKING_TAB_FRIEND = 1;
const RANKING_TAB_LOCALL = 2;
const RANKING_TAB_MAX    = 3;

const RANKING_LEVEL_FILTER = 0;
const RANKING_LEVEL_LIST   = 2;
const RANKING_LEVEL_DETAIL = 4;

const RANKING_LIST_MAX = 10;

const RANKING_MODE_ARCADE  = 0;
const RANKING_MODE_SEASY   = 1;
const RANKING_MODE_PREMIUM = 2;
const RANKING_MODE_CUSTOM  = 3;
const RANKING_MODE_EVENT  = 4;//モード追加

const RANKING_MODE_ARCADE_2  = 5;
const RANKING_MODE_ARCADE_SP  = 6;


const RANKING_MODE_NONE    = 30;

const RANKING_FILTER_ARCADE  = 0;
const RANKING_FILTER_SEASY   = 1;
const RANKING_FILTER_PREMIUM = 2;
const RANKING_FILTER_CUSTOM  = 3;
const RANKING_FILTER_EVENT  = 4;//モード追加

const RANKING_FILTER_ARCADE_2  = 5;
const RANKING_FILTER_ARCADE_SP  = 6;


const RANKING_STAGE_NONE = 30;

const RANKING_NUM_GRAY = 10;
const RANKING_NUM_NONE = 11;

const RANKING_PAGE_L2R2 = 0;
const RANKING_PAGE_R2   = 1;
const RANKING_PAGE_L2   = 2;
const RANKING_PAGE_NONE = 3;

const RANKING_PAGE_UP   = 0x01;
const RANKING_PAGE_DOWN = 0x02;

const RANKING_SHIP_ALL  = 0;
const RANKING_SHIP_GAIN = 1;
const RANKING_SHIP_CHIT = 2;
const RANKING_SHIP_MIYA = 3;
const RANKING_SHIP_BORN = 4;
const RANKING_SHIP_NONE = 5;
const RANKING_SHIP_MAX  = 5;//現状大丈夫


const RANKING_STAGE_ALL = 0;

const RANKING_CURSOR_MAX = 11;

const RANKING_FILTER_NONE   = 0;
const RANKING_FILTER_TARGET = 1;
const RANKING_FILTER_MODE   = 2;
const RANKING_FILTER_SHIP   = 3;
const RANKING_FILTER_MAX    = 4;

const RANKING_FILTER_START_TAB   = 1;

const RANKING_FILTER_START_MODE  = 20;
const RANKING_FILTER_START_SHIP  = 40;
const RANKING_FILTER_START_STAGE = 60;
const RANKING_FILTER_START_SCORE = 80;

const RANKING_FILTER_MAX_TAB     = 2;

const RANKING_FILTER_MAX_MODE    = 23;
const RANKING_FILTER_MAX_SHIP    = 43;
const RANKING_FILTER_MAX_STAGE   = 66;
const RANKING_FILTER_MAX_SCORE   = 82;

const RANKING_DELETE_MAX_TIME    = 60;



// リプレイ関連
const REPLAY_FILTER_GAME_ALL     = 0;
const REPLAY_FILTER_GAME_ARCADE  = 1;
const REPLAY_FILTER_GAME_SEASY   = 2;
const REPLAY_FILTER_GAME_PREMIUM = 3;
const REPLAY_FILTER_GAME_CUSTOM  = 4;

const REPLAY_FILTER_SHIP_ALL     = 0;
const REPLAY_FILTER_SHIP_YUSUKE  = 1;
const REPLAY_FILTER_SHIP_JB      = 2;
const REPLAY_FILTER_SHIP_IRORI   = 3;
const REPLAY_FILTER_SHIP_ALICE   = 4;

const REPLAY_FILTER_TYPE_LOCK    = 0;
const REPLAY_FILTER_TYPE_UNLOCK  = 1;
const REPLAY_FILTER_TYPE_ALL     = 2;
//現状のモーション とおもわせてモーションが変化していたらしい モーションは＋２


const REPLAY_FILTER_START_TAB  = 1;
const REPLAY_FILTER_START_GAME = 20;
const REPLAY_FILTER_START_SHIP = 40;
const REPLAY_FILTER_START_TYPE = 62;
const REPLAY_FILTER_START_SORT = 80;

const REPLAY_FILTER_MAX_TAB  = 2;
const REPLAY_FILTER_MAX_GAME = 24;
const REPLAY_FILTER_MAX_SHIP = 44;
const REPLAY_FILTER_MAX_TYPE = 64;
const REPLAY_FILTER_MAX_SORT = 81;


enum REPLAY_FILTER {
 TAB  = 1,
 GAME = 2,
 SHIP = 3,
 TYPE = 4,
 SORT = 5,
};

const REPLAY_RECORD_ARCADE    = 0;
const REPLAY_RECORD_SEASY     = 1;
const REPLAY_RECORD_FEVER     = 2;
const REPLAY_RECORD_CUSTOM    = 3;
const REPLAY_RECORD_ARCADE_TA = 4;
const REPLAY_RECORD_SEASY_TA  = 5;
const REPLAY_RECORD_FEVER_TA  = 6;
const REPLAY_RECORD_CUSTOM_TA = 7;

const REPLAY_DELETE_MIN_TIME = 10;
const REPLAY_DELETE_MAX_TIME = 60;

const REPLAY_LOCK_EXISTS_REPLAY = 1;  // 1<<0 : 対象リプレイが存在するか
const REPLAY_LOCK_IS_CHANGED_LOCK = 2; // 1<<1 : 対象リプレイを更新したか

const REPLAY_STAGE_1_TRIP = 0;
const REPLAY_STAGE_2_TRIP = 1;
const REPLAY_STAGE_3_TRIP = 2;
const REPLAY_STAGE_4_TRIP = 3;
const REPLAY_STAGE_5_TRIP = 4;
const REPLAY_STAGE_ENDING = 10;
const REPLAY_STAGE_1_BOSS = 12;
const REPLAY_STAGE_2_BOSS = 13;
const REPLAY_STAGE_3_BOSS = 14;
const REPLAY_STAGE_4_BOSS = 15;
const REPLAY_STAGE_5_BOSS = 16;
const REPLAY_STAGE_5_LAST = 17;
const REPLAY_STAGE_5_TRUE = 18;
const REPLAY_STAGE_NONE   = 30;

const ESPRADE_CHARA_NUM = 4;

// ローカルランキング関連
enum LOCALRANK {
  ENTRY_MAX   = 10,
  CHARA_MAX   = 4,
  MODE_OFFSET = 40,
};


const SCRIPT_TITLE_MODE_ROOM_PATH  = "script/title_mode_room.nut";
const SCRIPT_TITLE_MODE_ROOM_SUB_PATH  = "script/title_mode_room_sub.nut";

enum MENU_RESULT {
  NONE = 0,
  START = 1,
  EXIT = 2,
  NEED_RESET = 3,
};


// ガジェット各パネルのID
// ※ "title_gadget.json" の param.layout リストの順番に合わせること
//
const GADGET_PANEL_SCREEN                    = 0;   // "screen",
const GADGET_PANEL_PRE01_SCORE_COUNTER_SMALL = 1;   // "score_counter_small",


const GADGET_PANEL_PRE01_REPLAY_INFO         = 13;  // "replay_info",

const GADGET_PANEL_PRE01_MEMCHECK            = 18;  // "memcheck",
const GADGET_PANEL_PRE01_DENO_INST_L         = 19;  // "wallpaper",
const GADGET_PANEL_PRE01_DENO_INST_R         = 20;  // "wallpaper",
const GADGET_PANEL_PRE01_DENO_LOGO_L         = 21;  // "demogadget_l",
const GADGET_PANEL_PRE01_DENO_LOGO_R         = 22;  // "demogadget_r",

const GADGET_PANEL_PRE02_SCORE_COUNTER_SMALL = 2;   // "score_counter_small",
const GADGET_PANEL_PRE02_REMAIN              = 3;   // "remain",
const GADGET_PANEL_PRE02_SP_WEAPONS          = 4;   // "sp_weapons",
const GADGET_PANEL_PRE02_MUSIC               = 5;  // "music",
const GADGET_PANEL_PRE02_NEXT_ITEM           = 6;   // "next_item",
const GADGET_PANEL_PRE02_RAPID_COUNT         = 7;   // "rapid_count",
const GADGET_PANEL_PRE02_WALLPAPER_L         = 8;   // "wallpaper",
const GADGET_PANEL_PRE02_WALLPAPER_R         = 9;   // "wallpaper",

const GADGET_PANEL_PRE03_SCORE_COUNTER_SMALL = 2;   // "score_counter_small",
const GADGET_PANEL_PRE03_REMAIN              = 3;   // "remain",
const GADGET_PANEL_PRE03_SP_WEAPONS          = 4;   // "sp_weapons",
const GADGET_PANEL_PRE03_MUSIC               = 5;  // "music",
const GADGET_PANEL_PRE03_NEXT_ITEM           = 6;   // "next_item",
const GADGET_PANEL_PRE03_RAPID_COUNT         = 7;   // "rapid_count",
const GADGET_PANEL_PRE03_WALLPAPER_L         = 8;   // "wallpaper",
const GADGET_PANEL_PRE03_WALLPAPER_R         = 9;   // "wallpaper",

const GADGET_PANEL_PRE04_SCORE_COUNTER_SMALL = 2;   // "score_counter_small",
const GADGET_PANEL_PRE04_REMAIN              = 3;   // "remain",
const GADGET_PANEL_PRE04_SP_WEAPONS          = 4;   // "sp_weapons",
const GADGET_PANEL_PRE04_MUSIC               = 5;  // "music",
const GADGET_PANEL_PRE04_NEXT_ITEM           = 6;   // "next_item",
const GADGET_PANEL_PRE04_RAPID_COUNT         = 7;   // "rapid_count",
const GADGET_PANEL_PRE04_WALLPAPER_L         = 8;   // "wallpaper",
const GADGET_PANEL_PRE04_WALLPAPER_R         = 9;   // "wallpaper",

const GADGET_PANEL_PRE05_WALLPAPER_L         = 2;   // "wallpaper",
const GADGET_PANEL_PRE05_WALLPAPER_R         = 3;   // "wallpaper",
const GADGET_PANEL_PRE05_MEMCHECK            = 4;   // "memcheck",
const GADGET_PANEL_PRE05_DENO_INST_L         = 5;   // "wallpaper",
const GADGET_PANEL_PRE05_DENO_INST_R         = 6;   // "wallpaper",
const GADGET_PANEL_PRE05_DENO_LOGO_L         = 7;   // "demogadget_l",
const GADGET_PANEL_PRE05_DENO_LOGO_R         = 8;   // "demogadget_r",

const GADGET_PANEL_PRE06_WALLPAPER_L         = 2;   // "wallpaper",
const GADGET_PANEL_PRE06_WALLPAPER_R         = 3;   // "wallpaper",
const GADGET_PANEL_PRE06_MEMCHECK            = 4;   // "memcheck",
const GADGET_PANEL_PRE06_DENO_INST_L         = 5;   // "wallpaper",
const GADGET_PANEL_PRE06_DENO_INST_R         = 6;   // "wallpaper",
const GADGET_PANEL_PRE06_DENO_LOGO_L         = 7;   // "demogadget_l",
const GADGET_PANEL_PRE06_DENO_LOGO_R         = 8;   // "demogadget_r",

const GADGET_PANEL_PRE07_WALLPAPER_L         = 2;   // "wallpaper",
const GADGET_PANEL_PRE07_WALLPAPER_R         = 3;   // "wallpaper",
const GADGET_PANEL_PRE07_MEMCHECK            = 4;   // "memcheck",
const GADGET_PANEL_PRE07_DENO_INST_L         = 5;   // "wallpaper",
const GADGET_PANEL_PRE07_DENO_INST_R         = 6;   // "wallpaper",
const GADGET_PANEL_PRE07_DENO_LOGO_L         = 7;   // "demogadget_l",
const GADGET_PANEL_PRE07_DENO_LOGO_R         = 8;   // "demogadget_r",


const GADGET_PANEL_PRE08_SCORE_COUNTER_SMALL = 1;   // "score_counter_small",
const GADGET_PANEL_PRE08_BOSS_HP             = 2;   // "boss_timer",

const GADGET_PANEL_PRE08_REPLAY_INFO         = 3;  // "replay_info",

/*
const GADGET_PANEL_PRE08_REPLAY_INPUT        = 4;//8 -4;   // "replay_input",
const GADGET_PANEL_PRE08_REPLAY_CTRL_A       = 5;//9 -4;   // "replay_ctrl_a",
const GADGET_PANEL_PRE08_REPLAY_CTRL_B       = 6;//10 -4;  // "replay_ctrl_b",
const GADGET_PANEL_PRE08_DENO_LOGO_L         = 7;//11 -4;  // "demogadget_l",
const GADGET_PANEL_PRE08_DENO_LOGO_R         = 8;//12 -4;  // "demogadget_r",
*/

const GADGET_PANEL_PRE09_NEXT_ITEM           = 2;   // "next_item",
const GADGET_PANEL_PRE09_BOSS_TIMER          = 3;   // "boss_timer",
const GADGET_PANEL_PRE09_BOSS_HP             = 4;   // "boss_hp",
const GADGET_PANEL_PRE09_RAPID_COUNT         = 5;   // "rapid_count",
const GADGET_PANEL_PRE09_SCORE_COUNTER       = 6;   // "score_counter",
const GADGET_PANEL_PRE09_REPLAY_INFO         = 7;   // "replay_info",
const GADGET_PANEL_PRE09_REPLAY_INPUT        = 8;   // "replay_input",
const GADGET_PANEL_PRE09_REPLAY_CTRL_A       = 9;   // "replay_ctrl_a",
const GADGET_PANEL_PRE09_REPLAY_CTRL_B       = 10;  // "replay_ctrl_b",
const GADGET_PANEL_PRE09_DENO_LOGO_L         = 11;  // "demogadget_l",
const GADGET_PANEL_PRE09_DENO_LOGO_R         = 12;  // "demogadget_r",


const GADGET_PANEL_PRE10_NEXT_ITEM           = 2;   // "next_item",
const GADGET_PANEL_PRE10_BOSS_TIMER          = 3;   // "boss_timer",
const GADGET_PANEL_PRE10_BOSS_HP             = 4;   // "boss_hp",
const GADGET_PANEL_PRE10_FORMATION_INFO      = 5;   // "formation_small",
const GADGET_PANEL_PRE10_SCORE_COUNTER       = 6;   // "score_counter",
const GADGET_PANEL_PRE10_RANK_SMALL          = 7;   // "remain",
const GADGET_PANEL_PRE10_RAPID_COUNT         = 8;   // "rapid_count",

const GADGET_PANEL_PRE10_REPLAY_INFO         = 9;   // "replay_info",
const GADGET_PANEL_PRE10_REPLAY_INPUT        = 10;   // "replay_input",
const GADGET_PANEL_PRE10_REPLAY_CTRL_A       = 11;   // "replay_ctrl_a",
const GADGET_PANEL_PRE10_REPLAY_CTRL_B       = 12;  // "replay_ctrl_b",
const GADGET_PANEL_PRE10_DENO_LOGO_L         = 13;  // "demogadget_l",
const GADGET_PANEL_PRE10_DENO_LOGO_R         = 14;  // "demogadget_r",


const GADGET_PANEL_PRE11_NEXT_ITEM           = 2;   // "next_item",
const GADGET_PANEL_PRE11_BOSS_TIMER          = 3;   // "boss_timer",
const GADGET_PANEL_PRE11_BOSS_HP             = 4;   // "boss_hp",
const GADGET_PANEL_PRE11_RANK_SMALL          = 5;   // "remain",
const GADGET_PANEL_PRE11_SCORE_COUNTER       = 6;   // "score_counter",
const GADGET_PANEL_PRE11_RAPID_COUNT         = 7;   // "rapid_count",
const GADGET_PANEL_PRE11_REMAIN              = 8;   // "remain",

const GADGET_PANEL_PRE11_REPLAY_INFO         = 9;   // "replay_info",
const GADGET_PANEL_PRE11_REPLAY_INPUT        = 10;   // "replay_input",
const GADGET_PANEL_PRE11_REPLAY_CTRL_A       = 11;   // "replay_ctrl_a",
const GADGET_PANEL_PRE11_REPLAY_CTRL_B       = 12;  // "replay_ctrl_b",
const GADGET_PANEL_PRE11_DENO_LOGO_L         = 13;  // "demogadget_l",
const GADGET_PANEL_PRE11_DENO_LOGO_R         = 14;  // "demogadget_r",

const GADGET_MODE_NONE    = 0;
const GADGET_MODE_PLAY    = 1;
const GADGET_MODE_LOGO    = 2;
const GADGET_MODE_DEMO    = 3;
const GADGET_MODE_OPENING = 4;
const GADGET_MODE_ENDING  = 5;
const GADGET_MODE_SELECT  = 6;

//const GADGET_UPDATE_FRAME = 9;          // ガジェット更新の周期単位

const GADGET_MY_SHIP_NOT_PICKED = 32;   // 自機未選択状態のモーション変数値

const GADGET_GRAPH_MAX = 60;            // ランクグラフの折れ線分割数（ランク履歴数）
const GADGET_RANK_FLASH_MAX = 1.0;      // ランク警告灯の最大値
const GADGET_STAGE_MAX = 7;             // 最大ステージ数

const GADGET_PAD_NONE      = 0;
const GADGET_PAD_SHOT      = 1;
const GADGET_PAD_WEAPON    = 2;
const GADGET_PAD_FORMATION = 3;
const GADGET_PAD_START     = 4;
const GADGET_PAD_COIN      = 5;
const GADGET_PAD_PAUSE     = 6;
const GADGET_PAD_RESTART   = 7;
const GADGET_PAD_RAPID     = 8;
const GADGET_PAD_RAPCHG    = 9;
const GADGET_PAD_ABC       = 10;

const GADGET_PAD_1P = 0;
const GADGET_PAD_2P = 1;
const GADGET_PAD_3P = 2;
const GADGET_PAD_4P = 3;

const GADGET_PAD_BUTTON_CIRCLE   = 0;
const GADGET_PAD_BUTTON_CROSS    = 1;
const GADGET_PAD_BUTTON_TRIANGLE = 2;
const GADGET_PAD_BUTTON_SQUARE   = 3;
const GADGET_PAD_BUTTON_R1       = 4;
const GADGET_PAD_BUTTON_R2       = 5;
const GADGET_PAD_BUTTON_R3       = 6;
const GADGET_PAD_BUTTON_L1       = 7;
const GADGET_PAD_BUTTON_L2       = 8;
const GADGET_PAD_BUTTON_L3       = 9;
const GADGET_PAD_BUTTON_SELECT   = 10;
const GADGET_PAD_BUTTON_START    = 11;
const GADGET_PAD_BUTTON_MAX      = 12;

const GADGET_RANKLINE_COLOR = 0xffff0080; // YELLOW
const GADGET_RANKLINE_NONE  = 0x00000000;

const CREDIT_STATUS_UNLIMITED = 8; // [イメージ] HISTORY.CREDIT=0,1,2,3, 4,5,6,7, 8 : クレ制限2,3,4,5, 6,7,8,9, 無制限

const MODE_DETAIL_DISP_ROW_COUNT = 10;  // MODE DETAIL 見た目の表示行数。motionに依存する

const ESPRADE_VSYNC_HZ = 57.4424;

const OSARAI_STATEPACK = 4;//おさらいの記録に使われるステートID

//ACチャレンジ、トレーニングに使うスロット
const AC_CHALLENGE_TRAINING_SLOT = 35;

//ACチャレンジ、リワインドに使うスロットオフセット
const AC_CHALLENGE_REWIND_SLOT_OFFSET = 36;
const AC_CHALLENGE_REWIND_SLOT_NUM = 600;

const AC_CHALLENGE_REWIND_INTERVAL = 10;
const AC_CHALLENGE_REWIND_SLOT_NUM_USE = 69;//トレーニング終了ぎりぎりでミスした場合11秒必要、少し予備（３）を加えます

//HISTORY SCOREの領域を利用、最大4096
  // ↓ACチャレンジ成績。AC Challenge Records。
const AC_CHALLENGE_R_SIZE = 16; // リザーブ込
const AC_CHALLENGE_R_NUM = 45;  // acChallengeRecIdx と1:1対応。ACチャレンジ画面で選べる場面と1:1対応。注意としては「1面通し」などがある
const AC_CHALLENGE_R_FT = 3;  // FighterType が３つあることを明示する用。祐介 / JB / いろり
  //    ACチャレンジTOP画面用
const AC_CHALLENGE_R_MAX_PERFECT_CLEAR_LEVEL =  0; // MAX完全クリアレベル
  //    ACチャレンジDifficulty画面用
const AC_CHALLENGE_R_MIN_BOMB_COUNT     =  1; // (実装済)最小使用ボム数
const AC_CHALLENGE_R_MIN_RETRY_COUNT    =  2; // (実装済)最小リトライ数
const AC_CHALLENGE_R_GOLD_COUNT         =  3; // (実装済)クリアグレード「金」回数
const AC_CHALLENGE_R_SILVER_COUNT       =  4; // (実装済)クリアグレード「銀」回数
const AC_CHALLENGE_R_BRONZE_COUNT       =  5; // (実装済)クリアグレード「銅」回数
const AC_CHALLENGE_R_OSUSUME_DIFFICULTY =  6; // (実装済)オススメレベル : ACチャレンジ、場面ごと、おすすめ難度。初期値0、更新タイミングはクリア時
const AC_CHALLENGE_R_CONDITION_METER    =  7; //  (実装中)チョーシメーター（仮称）
const AC_CHALLENGE_R_IS_UNLOCKED        =  8; // (実装済)(TOP用) 0がロック
const AC_CHALLENGE_R_PLAY_COUNT         =  9; // (実装済)(TOP用) プレイ回数。開始時に+1。なので開始して中断は+1
const AC_CHALLENGE_R_DIFFICULTY         = 10; //無意味、9（難易度10）で固定されている   (実装済)(おまかせ用) 選択難度。最後にプレイした難度。おすすめと独立。更新タイミングはプレイ開始時
const AC_CHALLENGE_R_CLEAR_COUNT        = 11; // (実装済)(おまかせ用) クリア回数。ミスありボムあり補習あり可。LEVEL1～9可
const AC_CHALLENGE_R_HISCORE_RETRY      = 12; // (実装済) 未使用だったここに記録、クリア時スコアの最大(リトライあり時はこちらだけ更新)
const AC_CHALLENGE_R_MAX_REACH_PERCENT  = 13; // (実装済)エリア内到達率。単位はパーセント
const AC_CHALLENGE_R_HISCORE            = 14; // (実装済)クリア時スコアの最大
const AC_CHALLENGE_R_HISCORE_SPARTA     = 15; // (実装済)クリア時スコアの最大(スパルタトレーニングでリトライなし)

  //    クリアグレード（ACチャレンジ専用）  ※モーション変数値に一致
const AC_CHALLENGE_CLEAR_GRADE_PLAYED = 4;
const AC_CHALLENGE_CLEAR_GRADE_BRONZE = 1;
const AC_CHALLENGE_CLEAR_GRADE_SILVER = 2;
const AC_CHALLENGE_CLEAR_GRADE_GOLD   = 3;
const AC_CHALLENGE_CLEAR_GRADE_NO     = 0;

const AC_CHALLENGE_R_MIN_BOMB_RETRY_INIT     =  99999; // 最小使用ボム数 最小リトライ数の初クリア時にセットされる初期値

const AC_CHALLENGE_CONDITION_METER_POINT_GOLD   = 40000; // JIGOKUレート　金色となるポイント
const AC_CHALLENGE_CONDITION_METER_POINT_SILVER = 20000; // JIGOKUレート　銀色となるポイント



  // ↓各種
const HS_ETC_NUM = 16;  // リザーブ込
const HS_ETC_0_OMAKASE_IDX = 0;         // ACチャレンジ おまかせ時の場面idx TYPE-A用。初期値0。名前は追々置換するかも
const HS_ETC_1_KIZUNA_POINT = 1;        // 絆ポイント累計
const HS_ETC_2_OMAKASE_IDX_TYPE_B = 2;  // ACチャレンジ おまかせ時の場面idx TYPE-B用。初期値0。
const HS_ETC_3_OSARAI_OMAKASE_IDX = 3;  // 絆育成 おまかせ時の場面idx。初期値0。
const HS_ETC_4_OMAKASE_IDX_TABLE = 4;         // ACチャレンジ おまかせ時の場面idx 
const HS_ETC_5_OMAKASE_IDX_TABLE_2 = 5;         // ACチャレンジ おまかせ時の場面idx 
const HS_ETC_6_OMAKASE_IDX_TABLE_3 = 6;         // ACチャレンジ おまかせ時の場面idx 
const HS_ETC_7_OMAKASE_IDX_TABLE_4 = 7;         // ACチャレンジ おまかせ時の場面idx 

  // ↓ガジェットMAP用
const HS_MISS_NUM = 384;          // HS_MISS_MOTION_NUM * HS_MISS_1_MOTION_SIZE = 384
const HS_MISS_MOTION_NUM = 32;    // リザーブ込  モーション番号に紐付く かなり多め
const HS_MISS_1_MOTION_SIZE = 12; // HS_MISS_R_FIFO_NUM * HS_MISS_R_SIZE = 12
const HS_MISS_R_FIFO_NUM = 3;     // 1場面で、直近3レコードをFIFO記録 ※FIFOポインタを持たず、毎回3要素を順番に入れ替える（構造シンプルさ優先）
const HS_MISS_R_SIZE = 4;         // 1レコードの要素数
const HS_MISS_R_SCROLL_X = 0;
const HS_MISS_R_SCROLL_Y = 1;
const HS_MISS_R_PLAYER_X = 2;
const HS_MISS_R_PLAYER_Y = 3;


  // ↓ドロップアイテム用
const HS_DROPPED_ITEM_NUM = 768;  // HS_DROPPED_ITEM_MODE * HS_DROPPED_ITEM_TYPE * HS_DROPPED_ITEM_AREA
const HS_DROPPED_ITEM_MODE = 4;
const HS_DROPPED_ITEM_TYPE = 4;
const HS_DROPPED_ITEM_AREA = 48;



const ROOM_PET_SUPPORT_A    = 0; //ペットの能力 Aショット
const ROOM_PET_SUPPORT_B    = 1; //ペットの能力 Bショット
const ROOM_PET_SUPPORT_C_P  = 2; //ペットの能力 Cショット火力
const ROOM_PET_SUPPORT_C_RT = 3; //ペットの能力 Cショット回復までの時間
const ROOM_PET_SUPPORT_C_RS = 4; //ペットの能力 Cショット回復スピード
const ROOM_PET_SUPPORT_COL  = 5; //ペットの能力 当たり判定判定


const HS_ROOM_FEED_GRADE_GOLD   = 0;      // いろりの部屋 餌金
const HS_ROOM_FEED_GRADE_SILVER = 1;      // いろりの部屋 餌銀
const HS_ROOM_FEED_GRADE_BRONZE = 2;      // いろりの部屋 餌銅

const HS_ROOM_CHARA = 0;            // いろりの部屋 現在のキャラ
const HS_ROOM_EXP = 1;              // いろりの部屋 キャラ別EXP
const HS_ROOM_GACHA_TICKET = 5;     // いろりの部屋 ガチャチケット
const HS_ROOM_FEED_GOLD = 6;        // いろりの部屋 餌金
const HS_ROOM_FEED_SILVER = 7;      // いろりの部屋 餌銀
const HS_ROOM_FEED_BRONZE = 8;      // いろりの部屋 餌銅
const HS_ROOM_JUDGE_MONEY = 9;      // いろりの部屋 マネー
//キャラ別なのでLAYOUTへ //const HS_ROOM_PET_EXP = 10;         // いろりの部屋 ペット別EXP
const HS_ROOM_ALICE_OPENED = 14;    // いろりの部屋 アリス開放
const HS_ROOM_NEXT_TICKET_MONEY = 15; // いろりの部屋 次の福引取得マネー

//未使用 部屋別を使用するようになった
//const HS_ROOM_PET_KIND_DOG = 16;         // いろりの部屋 ペット種類
//const HS_ROOM_PET_KIND_CAT = 17;         // いろりの部屋 ペット種類
//const HS_ROOM_PET_KIND_BIRD = 18;        // いろりの部屋 ペット種類
//const HS_ROOM_PET_KIND_HAM = 19;         // いろりの部屋 ペット種類
//基本20 予備20

const HS_ROOM_LAYOUT_OFFSET = 40;    // いろりの部屋 配置 4人分のオフセット

const HS_ROOM_LAYOUT_EMOTE = 0;         // いろりの部屋 emote配置
const HS_ROOM_LAYOUT_FLOOR = 1;         // いろりの部屋 床配置
const HS_ROOM_LAYOUT_WALL = 2;          // いろりの部屋 壁配置
const HS_ROOM_LAYOUT_WALL_F = 3;        // いろりの部屋 壁前面配置
const HS_ROOM_LAYOUT_WALL_S = 4;        // いろりの部屋 壁側面配置
const HS_ROOM_LAYOUT_CEILLING = 5;       // いろりの部屋 つり配置
const HS_ROOM_LAYOUT_FURNITURE = 6;     // いろりの部屋 家具配置
const HS_ROOM_LAYOUT_FURNITURE_END = 40;// いろりの部屋 配置おわり

const HS_ROOM_LAYOUT_FRAME = 41;        // いろりの部屋 枠
const HS_ROOM_LAYOUT_FLOOR_TYPE = 42;   // いろりの部屋 床敷物

const HS_ROOM_LAYOUT_PET_1 = 43;// いろりの部屋 ペット位置
const HS_ROOM_LAYOUT_PET_2 = 44;// いろりの部屋 ペット位置
const HS_ROOM_LAYOUT_PET_3 = 45;// いろりの部屋 ペット位置
const HS_ROOM_LAYOUT_PET_4 = 46;// いろりの部屋 ペット位置

const HS_ROOM_LAYOUT_ACCESSORY_1 = 47;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_2 = 48;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_3 = 49;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_4 = 50;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_5 = 51;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_6 = 52;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_7 = 53;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_8 = 54;// いろりの部屋 アクセサリー
const HS_ROOM_LAYOUT_ACCESSORY_9 = 55;// いろりの部屋 アクセサリー

const HS_ROOM_LAYOUT_ACCESSORY_NUM = 9;
const HS_ROOM_LAYOUT_ACCESSORY_MAX = 9;

const HS_ROOM_LAYOUT_WALL_F_T = 56;        // いろりの部屋 壁前面配置 TYPE

const HS_ROOM_LAYOUT_PET_TYPE_1 = 57;// いろりの部屋 ペット種類
const HS_ROOM_LAYOUT_PET_TYPE_2 = 58;// いろりの部屋 ペット種類
const HS_ROOM_LAYOUT_PET_TYPE_3 = 59;// いろりの部屋 ペット種類
const HS_ROOM_LAYOUT_PET_TYPE_4 = 60;// いろりの部屋 ペット種類

const HS_ROOM_LAYOUT_PET_EXP_1 = 61;// いろりの部屋 ペットEXP
const HS_ROOM_LAYOUT_PET_EXP_2 = 62;// いろりの部屋 ペットEXP
const HS_ROOM_LAYOUT_PET_EXP_3 = 63;// いろりの部屋 ペットEXP
const HS_ROOM_LAYOUT_PET_EXP_4 = 64;// いろりの部屋 ペットEXP

//const HS_ROOM_LAYOUT_SIZE = 100;
const HS_ROOM_LAYOUT_SIZE = 80;

const HS_ROOM_LAYOUT_FURNITURE_WIDTH = 7;     // いろりの部屋 家具配置 幅
const HS_ROOM_LAYOUT_FURNITURE_HEIGHT = 5;    // いろりの部屋 家具配置 高さ


const CHARA_LEVEL_MAX = 99;
const PET_LEVEL_MAX = 99;

const HS_ROOM_ITEM_LEVEL_OFFSET = 360; // いろりの部屋 家具開放状況

const HS_ROOM_ITEM_LEVEL_1 = 0;   // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_2 = 30;  // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_3 = 60;  // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_4 = 90;  // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_5 = 120; // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_6 = 150; // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_7 = 180; // いろりの部屋 家具開放状況
const HS_ROOM_ITEM_LEVEL_8 = 370; // いろりの部屋 家具開放状況

//家具の数、基本の定義、title_room title_standalone_tuning などで利用される

const HS_ROOM_ITEM_NUM_1 = 3;  // 30 いろりの部屋 家具 種類 額縁
const HS_ROOM_ITEM_NUM_2 = 5;  // 30 いろりの部屋 家具 種類 壁
const HS_ROOM_ITEM_NUM_3 = 5;  // 30 いろりの部屋 家具 種類 壁奥
const HS_ROOM_ITEM_NUM_4 = 6;  // 30 いろりの部屋 家具 種類 壁横
const HS_ROOM_ITEM_NUM_5 = 5;  // 30 いろりの部屋 家具 種類 床
const HS_ROOM_ITEM_NUM_6 = 3;  // 30 いろりの部屋 家具 種類 敷物
const HS_ROOM_ITEM_NUM_7 = 71; //190 いろりの部屋 家具 種類
const HS_ROOM_ITEM_NUM_8 = 4;  // 30 いろりの部屋 家具 種類 吊

const HS_ROOM_ITEM_LEVEL_NUM = 400;

const HS_ROOM_PET_NUM = 4;//ペットの種類

const HS_ROOM_PET_GRADE_OFFSET = 760; // いろりの部屋 ペット開放状況
const HS_ROOM_PET_TYPE_NUM = 10;
const HS_ROOM_PET_LEVEL_NUM = 40;// ペット開放状況 記録数

const HS_ROOM_MISSION_OFFSET = 800; // いろりの部屋 ミッション状況

const HS_ROOM_MISSION_NUM = 100; // いろりの部屋 ミッション数
const HS_ROOM_MISSION_SIZE = 8; // いろりの部屋 ミッション状況 サイズ

const HS_ROOM_MISSION_PLAYED  = 0; // いろりの部屋 ミッション状況 出撃回数
const HS_ROOM_MISSION_SUPPORT = 1; // いろりの部屋 ミッション状況 前回選択サポート
const HS_ROOM_MISSION_CLEAR   = 2; // いろりの部屋 ミッション状況 成功回数
const HS_ROOM_MISSION_FAIL    = 3; // いろりの部屋 ミッション状況 失敗回数
const HS_ROOM_MISSION_SKILL   = 4; // いろりの部屋 ミッション状況 成功失敗によるうまさ
const HS_ROOM_MISSION_STAR    = 5; // いろりの部屋 ミッション状況 攻略成績
const HS_ROOM_MISSION_ETC_6   = 6; // いろりの部屋 ミッション状況 予備
const HS_ROOM_MISSION_ETC_7   = 7; // いろりの部屋 ミッション状況 予備

const HS_ROOM_MISSION_CAT_NUM = 5; // いろりの部屋 ミッション カテゴリー数 実際の値


const HS_ROOM_ACC_LEVEL_OFFSET = 4000; // いろりの部屋 アクセサリー開放状況
const HS_ROOM_ACC_PART_NUM = 5;  //部位
const HS_ROOM_ACC_TYPE_NUM = 40; //種類、減らせるようにする
const HS_ROOM_ACC_LEVEL_NUM = 800; //4 * 5 * 40

// 4800まで使っている
const HS_ROOM_NUM = 4800; //4096から8192へ拡張済み

enum ROOM_PET {
  DOG = 0,
  CAT = 1,
  BIRD = 2,
  HAM = 3
};

  // ↓offset。上記より算出
const HISTORY_SCORE_OFFSET_AC_CHALLENGE_R = 0;  // [補足] Squirrelは定数定義の右辺に式を書けない
const HISTORY_SCORE_OFFSET_ETC = 2160;  // AC_CHALLENGE_R_SIZE * AC_CHALLENGE_R_NUM * AC_CHALLENGE_R_FT = 16 * 45 * 3
const HISTORY_SCORE_OFFSET_MISS = 2176;  // HISTORY_SCORE_OFFSET_ETC + HS_ETC_NUM = 2160 + 16
const HISTORY_SCORE_OFFSET_DROPPED_ITEM = 2560;// HISTORY_SCORE_OFFSET_MISS + HS_MISS_NUM = 2176 + 384
const HISTORY_SCORE_OFFSET_ROOM = 3328; // HISTORY_SCORE_OFFSET_DROPPED_ITEM + HS_DROPPED_ITEM_NUM 2560 + 768
//HISTORY_SCORE_OFFSET_ROOM + HS_ROOM_NUM = 3328 + 4800 = 8128

//const HISTORY_SCORE_OFFSET_ETC = 2112;  // AC_CHALLENGE_R_SIZE * AC_CHALLENGE_R_NUM * AC_CHALLENGE_R_FT = 16 * 44 * 3
//const HISTORY_SCORE_OFFSET_MISS = 2128;  // HISTORY_SCORE_OFFSET_ETC + HS_ETC_NUM = 2112 + 16
//const HISTORY_SCORE_OFFSET_DROPPED_ITEM = 2512;// HISTORY_SCORE_OFFSET_MISS + HS_MISS_NUM = 2128 + 384
//const HISTORY_SCORE_OFFSET_ROOM = 3280; // HISTORY_SCORE_OFFSET_DROPPED_ITEM + HS_DROPPED_ITEM_NUM 2512 + 768
//HISTORY_SCORE_OFFSET_ROOM + HS_ROOM_NUM = 3280 + 4800 = 8080


///TODO round と branch は使用されない
const SDSS_0_ROUND = 0;  // ACチャレンジ場面構造体。場面ロードほか、場面の特定に使用する。なお m_acChallengeIdx とは位置づけが違う。m_acChallengeIdxは1面通しなどもありえて、m_sdss2_acChallengeStartToEndと同値である。
const SDSS_1_STAGE = 1;
const SDSS_2_DETAIL = 2;
const SDSS_3_BRANCH = 3;
const SDSS_NUM = 4;  // 個数 最大+1


// おさらいheadデータ。おさらいセーブステートに書き込まれる。絆のかけら付帯情報。 ※「絆のかけら」は、grep向けに、必ず、全ソースで同じ名称に寄せること。
const OSARAI_HEAD_SIZE = 16; // リザーブ込 ※セーブステートに書き込む方式にしたので、64まで拡張可
const OSARAI_HEAD_NUM = 25;  // [仕様] 25個 → old → [補足] 100から30に減らした。 [理由] 100では古いものへのアクセス時プレイヤーが手間なのと、実装時ストレージのセーブデータスロットの扱いで工数がかかるので。
const OSARAI_HEAD_0_IS_USED             =  0;  // bool ※古いものから上書き
const OSARAI_HEAD_1_SAVE                =  1;  // timestamp ※かけら取得timestamp
const OSARAI_HEAD_2_CLEAR_COUNT         =  2;  // 無条件クリア回数 クリアグレード用
const OSARAI_HEAD_3_START               =  3;  // (廃止の予定)timestamp ※プレイ開始timestamp
const OSARAI_HEAD_4_NO_BOMB_CLEAR_COUNT =  4;  // ノーボムクリア回数 クリアグレード用
const OSARAI_HEAD_5_PLAY_COUNT          =  5;  // プレイ開始時に増やす。途中で抜けても1がカウントされる [目的] new表示管理用
const OSARAI_HEAD_6_AREA                =  6;  // TODO テストする  エリア番号（仮称）
const OSARAI_HEAD_7_FIGHTER_AND_COLOR   =  7;  // TODO テストする  自機タイプ & カラー4色ずつ
const OSARAI_HEAD_8_PLAY_SIDE           =  8;  // TODO テストする  PLAY SIDE
const OSARAI_HEAD_9_CLEAR_GRADE         =  9;  // (廃止)クリアグレード。導出項目なので保存不要
const OSARAI_HEAD_A_STOCK               = 10;  // TODO テストする  残機
const OSARAI_HEAD_B_BOMB                = 11;  // 残ボム
const OSARAI_HEAD_C_SCORE               = 12;  // スコア





// emu層とのインターフェイス用定数（emu層のmakeでソース自動生成）
system(conv_path("script/title_emu_const.nut"));

// TODO 実装する。魔法大作戦を参照のこと
// WORK_HISTORY用
enum HISTORY {
  TOTAL_MEMORY = 0,
  BOSS_DEFEAT_1AM_A = 1,
  BOSS_DEFEAT_1AM_S = 2,
  BOSS_DEFEAT_1AM_P = 3,
  BOSS_DEFEAT_1AM_C = 4,
  BOSS_DEFEAT_1AB_A = 5,
  BOSS_DEFEAT_1AB_S = 6,
  BOSS_DEFEAT_1AB_P = 7,
  BOSS_DEFEAT_1AB_C = 8,
  BOSS_DEFEAT_1BM_A = 9,
  BOSS_DEFEAT_1BM_S = 10,
  BOSS_DEFEAT_1BM_P = 11,
  BOSS_DEFEAT_1BM_C = 12,
  BOSS_DEFEAT_1BB_A = 13,
  BOSS_DEFEAT_1BB_S = 14,
  BOSS_DEFEAT_1BB_P = 15,
  BOSS_DEFEAT_1BB_C = 16,
  BOSS_DEFEAT_1CM_A = 17,
  BOSS_DEFEAT_1CM_S = 18,
  BOSS_DEFEAT_1CM_P = 19,
  BOSS_DEFEAT_1CM_C = 20,
  BOSS_DEFEAT_1CB_A = 21,
  BOSS_DEFEAT_1CB_S = 22,
  BOSS_DEFEAT_1CB_P = 23,
  BOSS_DEFEAT_1CB_C = 24,
  BOSS_DEFEAT_2AM_A = 25,
  BOSS_DEFEAT_2AM_S = 26,
  BOSS_DEFEAT_2AM_P = 27,
  BOSS_DEFEAT_2AM_C = 28,
  BOSS_DEFEAT_2AB_A = 29,
  BOSS_DEFEAT_2AB_S = 30,
  BOSS_DEFEAT_2AB_P = 31,
  BOSS_DEFEAT_2AB_C = 32,
  BOSS_DEFEAT_2BM_A = 33,
  BOSS_DEFEAT_2BM_S = 34,
  BOSS_DEFEAT_2BM_P = 35,
  BOSS_DEFEAT_2BM_C = 36,
  BOSS_DEFEAT_2BB_A = 37,
  BOSS_DEFEAT_2BB_S = 38,
  BOSS_DEFEAT_2BB_P = 39,
  BOSS_DEFEAT_2BB_C = 40,
  BOSS_DEFEAT_2CM_A = 41,
  BOSS_DEFEAT_2CM_S = 42,
  BOSS_DEFEAT_2CM_P = 43,
  BOSS_DEFEAT_2CM_C = 44,
  BOSS_DEFEAT_2CB_A = 45,
  BOSS_DEFEAT_2CB_S = 46,
  BOSS_DEFEAT_2CB_P = 47,
  BOSS_DEFEAT_2CB_C = 48,
  BOSS_DEFEAT_3AM_A = 49,
  BOSS_DEFEAT_3AM_S = 50,
  BOSS_DEFEAT_3AM_P = 51,
  BOSS_DEFEAT_3AM_C = 52,
  BOSS_DEFEAT_3AB_A = 53,
  BOSS_DEFEAT_3AB_S = 54,
  BOSS_DEFEAT_3AB_P = 55,
  BOSS_DEFEAT_3AB_C = 56,
  BOSS_DEFEAT_3BM_A = 57,
  BOSS_DEFEAT_3BM_S = 58,
  BOSS_DEFEAT_3BM_P = 59,
  BOSS_DEFEAT_3BM_C = 60,
  BOSS_DEFEAT_3BB_A = 61,
  BOSS_DEFEAT_3BB_S = 62,
  BOSS_DEFEAT_3BB_P = 63,
  BOSS_DEFEAT_3BB_C = 64,
  BOSS_DEFEAT_3CM_A = 65,
  BOSS_DEFEAT_3CM_S = 66,
  BOSS_DEFEAT_3CM_P = 67,
  BOSS_DEFEAT_3CM_C = 68,
  BOSS_DEFEAT_3CB_A = 69,
  BOSS_DEFEAT_3CB_S = 70,
  BOSS_DEFEAT_3CB_P = 71,
  BOSS_DEFEAT_3CB_C = 72,
  BOSS_DEFEAT_4M_A = 73,
  BOSS_DEFEAT_4M_S = 74,
  BOSS_DEFEAT_4M_P = 75,
  BOSS_DEFEAT_4M_C = 76,
  BOSS_DEFEAT_4B_A = 77,
  BOSS_DEFEAT_4B_S = 78,
  BOSS_DEFEAT_4B_P = 79,
  BOSS_DEFEAT_4B_C = 80,

  BOSS_DEFEAT_5M_A = 81,
  BOSS_DEFEAT_5M_S = 82,
  BOSS_DEFEAT_5M_P = 83,
  BOSS_DEFEAT_5M_C = 84,

  BOSS_DEFEAT_5B_A = 85,
  BOSS_DEFEAT_5B_S = 86,
  BOSS_DEFEAT_5B_P = 87,
  BOSS_DEFEAT_5B_C = 88,

  BOSS_DEFEAT_LB_A = 89,
  BOSS_DEFEAT_LB_S = 90,
  BOSS_DEFEAT_LB_P = 91,
  BOSS_DEFEAT_LB_C = 92,

  BOSS_DEFEAT_SB_S = 93,
  BOSS_DEFEAT_SB_P = 94,
  BOSS_DEFEAT_SB_C = 95,

  NOMISS_1A_1 = 96,
  NOMISS_1A_M = 97,
  NOMISS_1A_2 = 98,
  NOMISS_1A_B = 99,
  NOMISS_1B_1 = 100,
  NOMISS_1B_M = 101,
  NOMISS_1B_2 = 102,
  NOMISS_1B_B = 103,
  NOMISS_1C_1 = 104,
  NOMISS_1C_M = 105,
  NOMISS_1C_2 = 106,
  NOMISS_1C_B = 107,

  NOMISS_2A_1 = 108,
  NOMISS_2A_M = 109,
  NOMISS_2A_2 = 110,
  NOMISS_2A_B = 111,
  NOMISS_2B_1 = 112,
  NOMISS_2B_M = 113,
  NOMISS_2B_2 = 114,
  NOMISS_2B_B = 115,
  NOMISS_2C_1 = 116,
  NOMISS_2C_M = 117,
  NOMISS_2C_2 = 118,
  NOMISS_2C_B = 119,

  NOMISS_3A_1 = 120,
  NOMISS_3A_M = 121,
  NOMISS_3A_2 = 122,
  NOMISS_3A_B = 123,
  NOMISS_3B_1 = 124,
  NOMISS_3B_M = 125,
  NOMISS_3B_2 = 126,
  NOMISS_3B_B = 127,
  NOMISS_3C_1 = 128,
  NOMISS_3C_M = 129,
  NOMISS_3C_2 = 130,
  NOMISS_3C_B = 131,

  NOMISS_4_1 = 132,
  NOMISS_4_M = 133,
  NOMISS_4_2 = 134,
  NOMISS_4_B = 135,

  NOMISS_5_1 = 136,
  NOMISS_5_2 = 137,
  NOMISS_5_3 = 138,
  NOMISS_5_M = 139,
  NOMISS_5_4 = 140,
  NOMISS_5_B = 141,
  NOMISS_LB = 142,

  REACHED_SCENE_A = 143,

  ARCADE_CLEAR_MISS_0 = 144,
  ARCADE_CLEAR_MISS_1 = 145,
  ARCADE_CLEAR_MISS_2 = 146,
  ARCADE_CLEAR_MISS_3 = 147,
  ARCADE_CLEAR_MISS_4 = 148,

  CREDIT = 149,
};


//----------------------------------------------------------------------
// 画面フェード用
//----------------------------------------------------------------------
class TitleWipeFrame
{
  m_layer = null;
  motion = null;
  m_open = null;

// コンストラクタ
  constructor() 	{
    init();
    m_open = false;
  }

//------------------------------
// 初期化
//------------------------------
  function init() {
// 必要なリソースをロード
    local wipe_motion_path = [
      conv_path("motion/title_cutin_screen_01.psb"),
      conv_path("motion/title_cutin_screen_02.psb"),
      conv_path("motion/title_cutin_screen_03.psb"),
      conv_path("motion/title_cutin_screen_04.psb"),
      conv_path("motion/title_cutin_screen_05.psb")
      conv_path("motion/title_cutin_screen_06.psb")
    ];
    local rsc = Resource();
    rsc.load( wipe_motion_path );
    while (rsc.loading) wait(0);

// レイヤを作成
    m_layer = ScaledLayer(util_get_backup_control_layerFolder());
    local layer_scale = "getFitScale" in m_layer ? m_layer.getFitScale() : 1.0;
    m_layer.setZoom(layer_scale);
    m_layer.smoothing = true; // レイヤスムージング
    foreach(_path in wipe_motion_path) m_layer.registerMotionResource(rsc.find(_path)); // レイヤにモーションリソースを登録

    m_layer.visible = false;

// モーションを作成
    motion = Motion(m_layer);
  }

// 開く
  function open(is_wait=true, frame=30, opacity=255) 
  {
    if (!motion) return;

    local _no = (rand() % 6) + 1;
    motion.chara = format("Cutin_BG_%02d",_no);
    motion.play("stand", 0);
    motion.opacity = 0;
    motion.visible = true;

    m_layer.visible = true;
    motion.animateOpacity(opacity, frame, 0);
    while (is_wait && motion.animating) wait(0);

    m_open = true;
  }

// 閉じる
  function close(is_wait=true, frame=60, opacity=0) {
    if (!motion) return;

    if (m_open) {
      motion.animateOpacity(opacity, frame, 0);
      while (is_wait && motion.animating) wait(0);
    }
    if (is_wait) m_layer.visible = false;
    m_open = false;
  }

  function getOpen() {
    return m_open;
  }
};

// 画面フェードを生成
g_title_wipe <- TitleWipeFrame();

