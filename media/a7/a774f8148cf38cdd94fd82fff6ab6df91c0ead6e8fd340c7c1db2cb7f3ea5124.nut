
class TitleStandAloneControl extends TitleStandAloneControlBase {

  // XXX isshiki リプレイ（およびランキング）関係
  m_replay_mode      = null;
  m_replay_score     = null;
  m_replay_char      = null;
  m_replay_stage     = null;
  m_replay_bit       = null;
  m_replay_extra     = null;
  m_replay_date      = null;
  m_replay_psnid     = null;
  m_replay_stgscr    = null;
  m_replay_account_h = null;
  m_replay_account_l = null;

  m_is_ranking_regist = null;

  // ガジェット表示フラグ系
  m_gadget_mode    = null;
  m_gadget_none    = null;
  m_gadget_select  = null;
  m_gadget_play    = null;
  m_gadget_logo    = null;
  m_gadget_demo    = null;
  m_gadget_opening = null;
  m_gadget_opening_title = null;
  m_gadget_ending  = null;

//まだ全部対応していない


// バトルヒストリー ==========
  m_frame_for_playtime = null;

  m_unlockCreditControlType = 0;    // ダイアログ制御用。ダイアログを遅延表示する用？ガレッガからそのまま持ってきた。遅延させない場合は、変数使わず直接ダイアログ表示したほうが、変数が減ってシンプルになりそう
  m_unlockCreditControlCredit = 0;  // 上に同じ

  m_unlock_alice = 0;//アリス解禁されたとき1になる
// 以上、バトルヒストリー ====


  m_controller_ids_backup = [0,0,0,0,0,0,0,0];

  m_rewind_dialog = null;//リワンド中表示されるダイアログ

  m_challenge_start = null; //チャレンジ開始時
  m_challenge_success = null; //チャレンジ成功
  m_challenge_failure = null;
  m_challenge_omakase = null; //チャレンジをおまかせで開始

  m_rewind_slot = null;
  m_rewind_slot_first = null;
  m_rewind_slot_count = null;

//おさらいデータ保存スロット
  m_osarai_slot = null;
  m_osarai_start = null; //おさらい開始時
  m_osarai_success = null; //おさらい成功
  m_osarai_omakase = null; //おさらいをおまかせで開始

  m_save_osarai_state_data = null;
  m_scene_change = null;

  m_room_start = null;   //room開始時
  m_room_success = null; //room成功
  m_room_failure = null;

  m_title_need_pause = null;
  m_title_boot = null;

//ランキングの機体別フィルタ、ここにないと取得できない
  static TYPE_FILTER_ARRAY_DEFAULT = [
                                        LEADERBOARD_TYPE_FILTER_ALL,
                                        LEADERBOARD_TYPE_FILTER_SHIP1,	//
                                        LEADERBOARD_TYPE_FILTER_SHIP2,	//
                                        LEADERBOARD_TYPE_FILTER_SHIP3,	//
                                        LEADERBOARD_TYPE_FILTER_SHIP4,	//
                                      ];

  static TYPE_MODE_ARRAY_DEFAULT = [
                                        LEADERBOARD_MODE_ARCADE   // "scoreattack_arcade"
                                        LEADERBOARD_MODE_SEASY    // "scoreattack_seasy"
                                        LEADERBOARD_MODE_PREMIUM  // "scoreattack_premium"
                                        LEADERBOARD_MODE_CUSTOM   // "scoreattack_custom"
                                      ];



// おさらい保存用 ================
  m_osaraiHeadBuf = []; // TODO 値を入れるタイミングや初期化値を検討する。初期化通らなくて落ちるなど防止。
// 以上、おさらい保存用 ==========


// おさらい用 ================
  // ※絆育成モード
  // おさらい [前提] ステートロード系はすべて禁止。リスタート禁止、ステートロード禁止、リワインド禁止、PAUSE MENUからリプレイ等禁止。
  m_osaraiRemainTime = 0;
  m_osaraiDispNum = [0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0];
  m_osaraiTimestampAndStateNum = [[0,0],[0,0],[0,0],[0,0],[0,0], [0,0],[0,0],[0,0],[0,0],[0,0], [0,0],[0,0],[0,0],[0,0],[0,0], [0,0],[0,0],[0,0],[0,0],[0,0], [0,0],[0,0],[0,0],[0,0],[0,0],];
  m_osaraiBombUseCount = 0;

  m_osarai_last_kizuna_point_add = 0;

  m_protoOsaraiNumber = 0;             // [廃止予定] プレイ対象おさらい番号 ※ダイナミックトレーニングでも参照しているかも TODO できるだけダイナミックトレーニングと切り離す
  m_isOsaraiPlaying = false;      // [廃止予定] おさらい再生中か ※ダイナミックトレーニング中もtrue

  // 即おさらいプレイ用 ※ゲームオーバー後自動おさらいプレイ対応は省略予定（オミットの方向なので）
  m_osaraiPlayList = [];
  m_osaraiPlayListIdx = 0;

  m_osaraiRetryUseCount = 0;

  m_osarai_kakera_new_num = 0;
  m_osarai_kakera_played_num = 0;
// 以上、おさらい用 ==========

// ACチャレンジ用 ================
  // [前提] [禁止事項] リスタート禁止、クイックロード禁止、PAUSE MENUからリプレイ等禁止。 [理由] メンバ変数の整合性がとれなくなりバグる。
  // ACチャレンジ & sceneDetailSelect用ステートセーブ用
  m_812472_16 = 0;
  m_81A63E_32 = 0;
  m_811512_16 = 0;
  m_811510_16 = 0;
  m_pushDevSceneDetailSelectSaveMode = 0;

  // ACチャレンジ用
  m_acChallengeIdx = 0;         // 選んだ場面。1面通しプレイなども含む。おまかせ機能で自動設定されることもある。
  m_sdss2_acChallengeStartToEnd = [[0,0,0,0], [0,0,0,0]]; // 開始場面と終了場面。m_acChallengeIdx を元に決まる。
  m_acChallengeFighterType = 0;
  m_acChallengeDifficulty = 0;
  m_acChallengeTrainingType = 0;
  m_acChallengeSide = 0;
  m_acChallengeOsaraiRemainNumber = 0;  // 残り挑戦可能回数。プレイごとにリセット。おさらいにも使う
  m_acChallengeOsaraiMissCount = 0;     // ACチャレンジエリア内到達率用
  m_acChallengeMaxReachPercent = 0;     // ACチャレンジエリア内到達率用
  m_acChallengeRoute = 0;


  // ダイナミックトレーニング（ACチャレンジ内）用
  m_isPlayingDynamicTraining = false;
  m_dynamicTrainingRemainTime = 0;
  m_dynamicTrainingQualify = 3; // 規定クリア回数
  m_dynamicTraining1ClearCount = 0; // 3回セット用、何回クリアしたか
  m_dynamicTrainingUseCount = 0;  // ダイナミックトレーニングを使った回数(プレイごとにリセット)
  m_acChallengeRetryCount = 0;  // ダイナミックトレーニングを使った回数 + ダイナミックトレーニング中に被弾してリトライした回数 (プレイごとにリセット)
  m_dynamicTrainingSuccessCount = 0; // 補習成功回数(プレイごとにリセット)

  // プロトACチャレンジのロードステート後に消えてしまうもの、の保存用
  m_sceneDetailSelectRepeatMode = false;
  m_roundSelectMode = 0;
  m_stageSelectMode = 0;
  m_sceneDetailSelectMode = 0;
  m_scnDtlBranchSelectMode = 0;

  // プロトACチャレンジおまかせ用
  m_osusumeLastAdd = 0;           // おまかせ場面決定用
  m_acChallengeBombUseCount = 0;  // おまかせ場面決定用

  m_acChallengeJigokuRateDiff = 0;//JIGOKURATE増減

// 以上、ACチャレンジ用 ==========


// 20190728 fukui==========
  m_dev_AcChallengeStateSave_EXRAM_DEV_EVENT_STATUS = 0;
  m_dev_AcChallengeStateSave_EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE = 0;

  m_voiceSceneCallCount = null; // ボイス(scene)呼び出し回数
  m_voiceScenePlayCount = null; // ボイス(scene)再生回数

  m_voice2019systemVoicetype = 0;

  m_roomBarrier = null;
// 以上、20190728 fukui ==========



// いろりの部屋ミッション用
  m_RoomMissionIdx = 0;         // 選んだミッション
  m_RoomMissionFighterType = 0;
  m_RoomMissionSupport = 0;     // サポートタイプ
// 以上、いろりの部屋ミッション用



  m_stage_score_disp_status = 0;


  function constructor() {
    printf("TitleStandAloneControl : constructor.\n");

    m_frame_for_playtime = 0;

    m_osarai_start = false; //おさらい開始
    m_osarai_success = false; //おさらい成功
    m_osarai_omakase = false; //おさらいをおまかせで開始


    m_title_need_pause = false;
    m_title_boot = false;

//初回起動時
    if (g_title_boot_first == true) {
      if (! ::is_cabinet_play()) {//雨月は即起動
        if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_ranking_auto() == 0) {
          m_title_need_pause = true;
          m_title_boot = true;
        }
      }

      g_title_boot_first = false;
    }

  }

  // エミュレータブート時に呼ばれる処理
  // @param EmuTaskWrapper _emu_task エミュレータ
  // @param int            _param    起動パラメータ（プレイ種別？）
  // 返り値なし
  function init(_play_replay, _emu_task, _emu_attr) {
    printf("TitleStandAloneControl : init.\n");
    init_m_frame();
  }

  // エミュレータ終了時に呼ばれる処理
  // @param EmuTaskWrapper _emu_task エミュレータ
  // 返り値なし
  function exit(_play_replay, _emu_task) {
    printf("TitleStandAloneControl : exit.\n");
  }

  // ノーマルモードリセット発行時に実行される処理
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値なし
  function on_reset(_play_replay, _emu_task) {
    printf("TitleStandAloneControl : on_reset.\n");
    init_m_frame();
  }

  function isNormalStyle() {
    local _style = getStyle();
    if (_style == STYLE_0_NORMAL) return true;
    return false;
  }


//タイトル固有のメインループ開始時呼び出し関数
  function title_gameloop_first_script() {
//ダイレクトメニューから呼ばれるとき作られたワイプを閉じます、他では影響なし
    if (::g_title_wipe.getOpen()) {
      local _tmp_pause = ::g_emu_task.pause;
      if (!_tmp_pause) ::g_emu_task.pause = true;
      ::g_title_wipe.close();
      if (!_tmp_pause) ::g_emu_task.pause = false;
    }
  }

  // ポーズ時にタイトル専用スクリプトを呼び出すか
  // 返り値 bool 呼び出すか
  function is_need_pause_menu_script() {
    return (this.getStyle() == STYLE_1_AC_CHALLENGE || this.getStyle() == STYLE_2_OSARAI || this.getStyle() == STYLE_3_ROOM) ? true : false;
  }
  // ポーズ時タイトル専用スクリプト
  // @param int           _pause_pad_id
  // 返り値 pause_main同等
  function pause_menu_script(_pause_pad_id) {
    local _ret = null;
    switch(this.getStyle()) {
    case STYLE_1_AC_CHALLENGE:
      ::util_load_script( conv_path("script/title_mode_challenge_pause_menu.nut") );
      _ret = mode_challenge_pause_menu();
      break;
    case STYLE_2_OSARAI:
      ::util_load_script( conv_path("script/title_mode_osarai_pause_menu.nut") );
      _ret = mode_osarai_pause_menu();
      break;
    case STYLE_3_ROOM:
      ::util_load_script( conv_path("script/title_mode_room_pause_menu.nut") );
      _ret = mode_room_pause_menu();
      break;
    }
    return _ret;
  }

  // ポーズ解除時にタイトル専用スクリプトを呼び出すか
  function is_need_pause_menu_after_script() {
    if (this.getStyle() == STYLE_1_AC_CHALLENGE || this.getStyle() == STYLE_2_OSARAI || this.getStyle() == STYLE_3_ROOM) {
      if (m_rewind_slot_count == 0) return true;
    }
    return false;
  }
  // ポーズ解除時タイトル専用スクリプト
  function pause_menu_after_script() {
    ::g_emu_task.pause = true;
    local _ready = null;

    switch(this.getStyle()) {
    case STYLE_1_AC_CHALLENGE:
      _ready = DialogACChallengeStart();
      break;
    case STYLE_2_OSARAI:
      _ready = DialogOsaraiStart();
      break;
    case STYLE_3_ROOM:
//TODO
//      _ready = DialogRoomStart();
      break;
    }

    if (_ready) {
      _ready.init();
      _ready.exec();
      _ready = null;
    }
    ::g_emu_task.pause = false;
  }

//ポーズ要求、トップメニューのために使う
  function is_need_pause() {
    if (m_title_need_pause) return true;
    return false;
  }
  function reset_need_pause() {
    m_title_need_pause = false;
  }

  // ステートセーブ禁止タイミングか
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // 返り値 bool 禁止か
  function is_prohibit_state_save(_play_replay, _emu_task) {
//プレイ中かチェック
    if (!(this.isPlaying())) return true;

    local _scene_detail = this.getSceneDetail();
//printf("_scene_detail = %d\n",_scene_detail);
//機体選択後のリスタートポイント前チェックをシーンディテイルで行うようにしました
//エンディング、ゲームオーバーなどもセーブ禁止にしました
    switch (_scene_detail) {
    case SCENEDETAIL_WARNING :
    case SCENEDETAIL_DEMO :
    case SCENEDETAIL_PLAYER_SELECT :
    case SCENEDETAIL_STAGE_A_START :
    case SCENEDETAIL_STAGE_B_START :
    case SCENEDETAIL_STAGE_C_START :
    case SCENEDETAIL_ENDING :
    case SCENEDETAIL_GAME_OVER :
    case SCENEDETAIL_NAME_ENTRY :
      return true;
    default:
      break;
    }

    return false;
  }

  // タイトルごとに毎フレーム実行する処理(ステートとして残らないことに注意)
  // @param bool           _play_replay リプレイ再生中か
  // @param EmuTaskWrapper _emu_task    エミュレータ
  // @param SystemData     _systemdata  システムデータ
  // 返り値なし
  function poll(_play_replay, _emu_task, _systemdata) {
    checkStatus();
    dispDebugInfo();
  }

  function flushExramBattleHistoryWithNowScore() {
  }

//ステートセーブに使われる情報作成
  function make_cur_info()
  {
    local time = Time.now().tolocal();
//        printf("time = %d %d:%d\n",time.tointeger() ,time.hour,time.min);
    local _info = {};
    _info["clock"] <- time.tointeger();

//ステージ、5面後半は区別されている
    _info["round"] <- getQuickLoadStageNum();

//機体タイプとスコア
    local _type = getFighterTypeForRanking();
    local _score = getScoreForRanking();
    _info["type"] <- _type;
    _info["score"] <- _score;
    return _info;
  }




  function init_m_frame() {
    m_frame_for_playtime = 0;

    m_oldSceneDetail = 0;




    // プロトおさらい & プロトダイナミックトレーニング（ACチャレンジ内）
    m_isOsaraiPlaying = false;      // ダイナミックトレーニングと「おさらい（絆のかけら）」両方の意味 TODO あとでリファクタ
    m_dynamicTrainingUseCount = 0;  // [補足] 起動直後、キャラセレを経由せず、ACチャレンジを開始した場合用

    // プロトACチャレンジ
    m_sceneDetailSelectRepeatMode = false;  // [補足] リピート後にリセットした場合用
    m_roundSelectMode = 0;
    m_stageSelectMode = 0;
    m_sceneDetailSelectMode = 0;
    m_scnDtlBranchSelectMode = 0;

    // プロトACチャレンジおまかせ
    m_acChallengeDifficulty = 0;
    m_acChallengeTrainingType = 0;
    m_acChallengeBombUseCount = 0;

    m_acChallengeJigokuRateDiff = 0;//JIGOKURATE増減



    // おさらい保存 本番
    m_osaraiHeadBuf = createInitOsaraiHeadBuf();
    // おさらい本番
    m_osaraiRemainTime = 0;
    // ACチャレンジ本番
    m_isPlayingDynamicTraining = false;
    m_dynamicTrainingRemainTime = 0;
  }



// 各種検知 ================
  m_oldSceneDetail = 0;
// 以上、各種検知 ==========



// ガジェット ================
  m_old_bgm = null; // [更新&参照タイミング] checkStatus() でのみ [補足] 例外的にBGM NUMBER変化だけはsquirrel層に変数を持たせてもクイックロードの悪影響がないので
  m_old_bgmTitlePcmJson = null;
// 以上、ガジェット ==========



// 開発用 ================
  m_autoSaveStateNumber = 0;
// 以上、各種検知 ==========




// ==============
// アクセサ
  function isPlaying() {
    return g_emu_task.getRamValue(32, EXRAM_IS_PLAYING);
  }

  function getGameMode() {
    // squirrelから参照時は、EXRAMかどうか気にせずにすむよう、
    // この関数でwrapする
    // [補足] replay中もちゃんとreplay側のgameModeを取得するようにすること(ガレッガで、replayでない側のgameModeを取得するバグがあったので)
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:
      // EXRAM設定が行えない、emu起動直後の場合
      // [補足] replayでは登場しないので、replay考慮不要
      return ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "GameMode" );
      break;
    }
    return g_emu_task.getRamValue(32, EXRAM_GAME_MODE);
  }

//プラスモードかどうか
  function getPlusMode() {
    return (::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "Alice" )) ? true : false;
  }

  function getBgmMode() {
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:
      // EXRAM設定が行えない、emu起動直後の場合
      // [補足] replayでは登場しないので、replay考慮不要
      local _bgm_mode_table = [1,0,2];
      local _bgm_mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index( "bgmMode" );
      return _bgm_mode_table[_bgm_mode]
      break;
    }
    return g_emu_task.getRamValue(32, EXRAM_BGM_MODE);
  }


  function getPlay1p2pType() {
    //[用途]
    // ガジェットの切り替え用
    //[仕様]
    //  値
    //    PLAY_1P_2P_TYPE_1P_ONLY    ※タイトル画面から1pスタートした場合
    //    PLAY_1P_2P_TYPE_2P_ONLY    ※タイトル画面から2pスタートした場合
    //    PLAY_1P_2P_TYPE_LOCAL_COOP ※二人同時プレイか乱入した場合。なお1pか2p片方が全滅してもこの値のままとする仕様
    //  [ゲームオーバー後] 直前の値を維持します。次に変化するのは、タイトル画面からゲームスタートするか、DEMO二人同時プレイしたときです。
    return g_emu_task.getRamValue(32, EXRAM_PLAY_1P_2P_TYPE);
  }

  function getPlaySideForRanking() {
    //  [ゲームオーバー後] 直前の値を維持します。次に変化するのは、タイトル画面からゲームスタートするか、DEMO二人同時プレイしたときです。
    return g_emu_task.getRamValue(32, EXRAM_PLAY_SIDE_FOR_RANKING);
  }

  function getFighterTypeForRanking() {
    //[用途]
    // 機体 ランキング登録用 & クイックセーブ用
    //[仕様]
    //  値
    //    FIGHTER_TYPE_YUUSUKE
    //    FIGHTER_TYPE_JB
    //    FIGHTER_TYPE_IRORI
    //    FIGHTER_TYPE_ALICE
    //    FIGHTER_TYPE_UNKNOWN
    //  ・1pオンリープレイなら1p側
    //  ・2pオンリープレイなら2p側
    //  ・二人同時プレイなら1p側（先に1pが全滅していても）
    //  ・ゲームオーバー後は、ゲームオーバー直前の値をとり続ける（ランキング登録がゲームオーバー後に行われる場合にも動作するよう）
    return g_emu_task.getRamValue(32, EXRAM_FIGHTER_TYPE_FOR_RANKING);
  }

  function getFighterTypeAndRouteForRanking() {
    //[用途]
    // 機体 ランキング登録用
    //[仕様]
    //  値  0 , 1 , 2 , 3 ,4 ,5 ,6 ,     7 , 11 , 15 , 19 , 23
    //    FIGHTER_TYPE_YUUSUKE (ROUTE_B)     //    FIGHTER_TYPE_JB  ROUTE_B  //    FIGHTER_TYPE_IRORI ROUTE_B   //    FIGHTER_TYPE_ALICE
    //    FIGHTER_TYPE_YUUSUKE (ROUTE_C)     //    FIGHTER_TYPE_JB  ROUTE_C  //    FIGHTER_TYPE_IRORI ROUTE_C  
    local _route = g_emu_task.getRamValue(32, EXRAM_ROUTE) == ROUTE_C ? 1 : 0;
    return _route * ESPRADE_CHARA_NUM + g_emu_task.getRamValue(32, EXRAM_FIGHTER_TYPE_FOR_RANKING);
  }
  function getFighterTypeFromRanking(_src) {
    return _src % ESPRADE_CHARA_NUM;
  }
  function getRouteFromRanking(_src) {
    return _src / ESPRADE_CHARA_NUM;
  }

  function isContinuePlayed() {
    // 二人同時プレイ開始でもコンティニュープレイ済み扱いとなります
    // （もしコンティニューカウントが必要な場合は、福井に言ってください）
    return g_emu_task.getRamValue(32, EXRAM_EXP_CONTINUE);
  }


  function getRound() {
//TODO
    return 0;
    // 周回数 未使用となる
  }

  function getScoreForRanking() {
    // スコア ランキング登録用
    return g_emu_task.getRamValue(32, EXRAM_SCORE_FOR_RANKING);
  }

  function getReachedSceneForRanking() {
//そのままシーンIDを返す関数
    return g_emu_task.getRamValue(32, EXRAM_REACHED_SCENE_FOR_RANKING);
  }

  function getReachedSceneMotionForRanking() {
// 到達場面 ランキング登録用 モーション変数値を返す関数
    local _stage = getStage_n();//1,2,3面区別用

//キャラとルートから、ランキングに表示するモーション変数値に変換して渡します
    local _reached = g_emu_task.getRamValue(32, EXRAM_REACHED_SCENE_FOR_RANKING);
    switch (_reached) {//ゲームオーバー時にもステージを取得できるようにREACHEDを使います
    case SCENEDETAIL_WARNING:                       return  0; break;
    case SCENEDETAIL_DEMO:                          return  0; break;
    case SCENEDETAIL_PLAYER_SELECT:                 return  0; break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return _stage * 2;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return _stage * 2 + 1;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return _stage * 2 + 6;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return _stage * 2 + 7;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return _stage * 2 + 12;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return _stage * 2 + 13;
    case SCENEDETAIL_STAGE4A_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:              return 18; break;
    case SCENEDETAIL_STAGE4C_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4BOSS:                    return 19; break;
    case SCENEDETAIL_STAGE4CLEAR:                   return 19; break;
    case SCENEDETAIL_STAGE5A1_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A2_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A3_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:              return 21; break;
    case SCENEDETAIL_STAGE5C_TRIP:                  return 22; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:              return 23; break;
    case SCENEDETAIL_STAGE5BOSS:                    return 23; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:             return 24; break;
    case SCENEDETAIL_ENDING:
      return getPlusMode() ? 26 : 25; 
      break;
    case SCENEDETAIL_GAME_OVER:                     return  0; break;
    case SCENEDETAIL_NAME_ENTRY:                    return  0; break;
    }

    return 0;
  }

  function getReachedSceneMotionForHistory() {
// 到達場面 ヒストリー用 モーション変数値を返す関数
    local _stage = getStage_n();//1,2,3面区別用

//キャラとルートから、ランキングに表示するモーション変数値に変換して渡します
    local _reached = g_emu_task.getRamValue(32, EXRAM_REACHED_SCENE_FOR_RANKING);
    switch (_reached) {//ゲームオーバー時にもステージを取得できるようにREACHEDを使います
    case SCENEDETAIL_WARNING:                       return  0; break;
    case SCENEDETAIL_DEMO:                          return  0; break;
    case SCENEDETAIL_PLAYER_SELECT:                 return  0; break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
      return _stage * 4 + 1;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
      return _stage * 4 + 2;
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return _stage * 4 + 3;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return _stage * 4 + 4;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
      return _stage * 4 + 1;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
      return _stage * 4 + 2;
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return _stage * 4 + 3;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return _stage * 4 + 4;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
      return _stage * 4 + 1;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
      return _stage * 4 + 2;
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return _stage * 4 + 3;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return _stage * 4 + 4;
    case SCENEDETAIL_STAGE4A_TRIP:                  return 13; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:              return 14; break;
    case SCENEDETAIL_STAGE4C_TRIP:                  return 15; break;
    case SCENEDETAIL_STAGE4BOSS:                    return 16; break;
    case SCENEDETAIL_STAGE4CLEAR:                   return 16; break;
    case SCENEDETAIL_STAGE5A1_TRIP:                 return 17; break;
    case SCENEDETAIL_STAGE5A2_TRIP:                 return 18; break;
    case SCENEDETAIL_STAGE5A3_TRIP:                 return 19; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:              return 20; break;
    case SCENEDETAIL_STAGE5C_TRIP:                  return 21; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:              return 22; break;
    case SCENEDETAIL_STAGE5BOSS:                    return 23; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:             return 23; break;
    case SCENEDETAIL_ENDING:                        return 24; break;//TODO ALL ALICEMASTER
    case SCENEDETAIL_GAME_OVER:                     return  0; break;
    case SCENEDETAIL_NAME_ENTRY:                    return  0; break;
    }

    return 0;
  }


  function getBossSceneForHistory() {
    local _stage = getStage_n();//1,2,3面区別用
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:                       return  0; break;
    case SCENEDETAIL_DEMO:                          return  0; break;
    case SCENEDETAIL_PLAYER_SELECT:                 return  0; break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return _stage * 6;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return _stage * 6 + 1;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return _stage * 6 + 2;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return _stage * 6 + 3;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return _stage * 6 + 4;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return _stage * 6 + 5;
    case SCENEDETAIL_STAGE4A_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:              return 18; break;
    case SCENEDETAIL_STAGE4C_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4BOSS:                    return 19; break;
    case SCENEDETAIL_STAGE4CLEAR:                   return 19; break;
    case SCENEDETAIL_STAGE5A1_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A2_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A3_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:              return 20; break;
    case SCENEDETAIL_STAGE5C_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:              return 21; break;
    case SCENEDETAIL_STAGE5BOSS:                    return 22; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:             return 23; break;
    case SCENEDETAIL_ENDING:                        return  0; break;//TODO ALL ALICEMASTER
    case SCENEDETAIL_GAME_OVER:                     return  0; break;
    case SCENEDETAIL_NAME_ENTRY:                    return  0; break;
    }

    return 0;
  }

  function getSceneBossId() {
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:
    case SCENEDETAIL_DEMO:
    case SCENEDETAIL_PLAYER_SELECT:
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
      return 0;break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
      return 1;break;
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return 0;break;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return 2;break;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
      return 0;break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
      return 3;break;
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return 0;break;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return 4;break;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
      return 0;break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
      return 5;break;
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return 0;break;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return 6;break;
    case SCENEDETAIL_STAGE4A_TRIP:
      return 0; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:
      return 7; break;
    case SCENEDETAIL_STAGE4C_TRIP:
      return 0; break;
    case SCENEDETAIL_STAGE4BOSS:
    case SCENEDETAIL_STAGE4CLEAR:
      return 8; break;
    case SCENEDETAIL_STAGE5A1_TRIP:
    case SCENEDETAIL_STAGE5A2_TRIP:
    case SCENEDETAIL_STAGE5A3_TRIP:
      return 0; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:
      return 9; break;
    case SCENEDETAIL_STAGE5C_TRIP:
      return 0; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:
      return 10; break;
    case SCENEDETAIL_STAGE5BOSS:
      return 11; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:
      return 12; break;
    case SCENEDETAIL_ENDING:
    case SCENEDETAIL_GAME_OVER:
    case SCENEDETAIL_NAME_ENTRY:
      return 0; break;
    }

    return  0;
  }

  function getGadgetStageMapSceneMotionId() {
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:
    case SCENEDETAIL_DEMO:
    case SCENEDETAIL_PLAYER_SELECT:
      return 0;break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
      return 1;break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
      return 2;break;
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return 3;break;
    case SCENEDETAIL_STAGE_A_BOSS:
      return 4;break;
    case SCENEDETAIL_STAGE_A_CLEAR:
      return 23; break;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
      return 5;break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
      return 6;break;
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return 7;break;
    case SCENEDETAIL_STAGE_B_BOSS:
      return 8;break;
    case SCENEDETAIL_STAGE_B_CLEAR:
      return 23; break;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
      return 9;break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
      return 10;break;
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return 11;break;
    case SCENEDETAIL_STAGE_C_BOSS:
      return 12;break;
    case SCENEDETAIL_STAGE_C_CLEAR:
      return 23; break;
    case SCENEDETAIL_STAGE4A_TRIP:
      return 13; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:
      return 14; break;
    case SCENEDETAIL_STAGE4C_TRIP:
      return 15; break;
    case SCENEDETAIL_STAGE4BOSS:
      return 16; break;
    case SCENEDETAIL_STAGE4CLEAR:
      return 23; break;
    case SCENEDETAIL_STAGE5A1_TRIP:
    case SCENEDETAIL_STAGE5A2_TRIP:
    case SCENEDETAIL_STAGE5A3_TRIP:
      return 17; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:
      return 18; break;
    case SCENEDETAIL_STAGE5C_TRIP:
      return 19; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:
      return 20; break;
    case SCENEDETAIL_STAGE5BOSS:
      return 21; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:
      return 22; break;
    case SCENEDETAIL_ENDING:
      return 24; break;
    case SCENEDETAIL_GAME_OVER:
    case SCENEDETAIL_NAME_ENTRY:
      return 0; break;
    }

    return  0;
  }



  // ドロップアイテム & ガジェット用
  function getAreaSetForGadget() {
    local _detail = getSceneDetail();
    switch (_detail) {
    case SCENEDETAIL_WARNING:            return 0; break;
    case SCENEDETAIL_DEMO:               return 0; break;
    case SCENEDETAIL_PLAYER_SELECT:      return 0; break;

    case SCENEDETAIL_STAGE_A_START:      return 1; break;
    case SCENEDETAIL_STAGE_A_A_TRIP:     return 1; break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS: return 1; break;
    case SCENEDETAIL_STAGE_A_C_TRIP:     return 1; break;
    case SCENEDETAIL_STAGE_A_BOSS:       return 1; break;
    case SCENEDETAIL_STAGE_A_CLEAR:      return 1; break;

    case SCENEDETAIL_STAGE_B_START:      return 2; break;
    case SCENEDETAIL_STAGE_B_A_TRIP:     return 2; break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS: return 2; break;
    case SCENEDETAIL_STAGE_B_C_TRIP:     return 2; break;
    case SCENEDETAIL_STAGE_B_BOSS:       return 2; break;
    case SCENEDETAIL_STAGE_B_CLEAR:      return 2; break;

    case SCENEDETAIL_STAGE_C_START:      return 3; break;
    case SCENEDETAIL_STAGE_C_A_TRIP:     return 3; break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS: return 3; break;
    case SCENEDETAIL_STAGE_C_C_TRIP:     return 3; break;
    case SCENEDETAIL_STAGE_C_BOSS:       return 3; break;
    case SCENEDETAIL_STAGE_C_CLEAR:      return 3; break;

    case SCENEDETAIL_STAGE4A_TRIP:       return 4; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:   return 4; break;
    case SCENEDETAIL_STAGE4C_TRIP:       return 4; break;
    case SCENEDETAIL_STAGE4BOSS:         return 4; break;
    case SCENEDETAIL_STAGE4CLEAR:        return 4; break;

    case SCENEDETAIL_STAGE5A1_TRIP:      return 5; break;
    case SCENEDETAIL_STAGE5A2_TRIP:      return 5; break;
    case SCENEDETAIL_STAGE5A3_TRIP:      return 5; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:   return 5; break;

    case SCENEDETAIL_STAGE5C_TRIP:       return 5; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:   return 5; break;
    case SCENEDETAIL_STAGE5BOSS:         return 5; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:  return 5; break;

    case SCENEDETAIL_ENDING:             return 5; break;
    case SCENEDETAIL_GAME_OVER:          return 0; break;
    case SCENEDETAIL_NAME_ENTRY:         return 0; break;
    default:                             return 0; break;
    }
    return 0;
  }

  // ステージ番号と道中AB中ボスボスの区別
  function getAreaFromSceneDetail() {
    local _detail = getSceneDetail();
    return calcAreaFromSceneDetail( _detail );
  }
  // ドロップアイテム & ガジェット バトルアチーブメント用
  // ステージ番号と道中中ボスボスの区別（5面は多い）、すべてまとめた一つの値
  // ひとまず仮の値を入れておきます、未テストです
  function calcAreaFromSceneDetail( _detail ) {
    local _stage_n = getStage_n();

    switch (_detail) {
    case SCENEDETAIL_WARNING:            return 0; break;
    case SCENEDETAIL_DEMO:               return 0; break;
    case SCENEDETAIL_PLAYER_SELECT:      return 0; break;

    case SCENEDETAIL_STAGE_A_START:      return _stage_n * 12 + 0; break;
    case SCENEDETAIL_STAGE_A_A_TRIP:     return _stage_n * 12 + 0; break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS: return _stage_n * 12 + 1; break;
    case SCENEDETAIL_STAGE_A_C_TRIP:     return _stage_n * 12 + 2; break;
    case SCENEDETAIL_STAGE_A_BOSS:       return _stage_n * 12 + 3; break;
    case SCENEDETAIL_STAGE_A_CLEAR:      return _stage_n * 12 + 3; break;

    case SCENEDETAIL_STAGE_B_START:      return _stage_n * 12 + 4; break;
    case SCENEDETAIL_STAGE_B_A_TRIP:     return _stage_n * 12 + 4; break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS: return _stage_n * 12 + 5; break;
    case SCENEDETAIL_STAGE_B_C_TRIP:     return _stage_n * 12 + 6; break;
    case SCENEDETAIL_STAGE_B_BOSS:       return _stage_n * 12 + 7; break;
    case SCENEDETAIL_STAGE_B_CLEAR:      return _stage_n * 12 + 7; break;

    case SCENEDETAIL_STAGE_C_START:      return _stage_n * 12 + 8; break;
    case SCENEDETAIL_STAGE_C_A_TRIP:     return _stage_n * 12 + 8; break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS: return _stage_n * 12 + 9; break;
    case SCENEDETAIL_STAGE_C_C_TRIP:     return _stage_n * 12 + 10; break;
    case SCENEDETAIL_STAGE_C_BOSS:       return _stage_n * 12 + 11; break;
    case SCENEDETAIL_STAGE_C_CLEAR:      return _stage_n * 12 + 11; break;

    case SCENEDETAIL_STAGE4A_TRIP:       return 24 + 12; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:   return 24 + 13; break;
    case SCENEDETAIL_STAGE4C_TRIP:       return 24 + 14; break;
    case SCENEDETAIL_STAGE4BOSS:         return 24 + 15; break;
    case SCENEDETAIL_STAGE4CLEAR:        return 24 + 15; break;

    case SCENEDETAIL_STAGE5A1_TRIP:      return 24 + 16; break;
    case SCENEDETAIL_STAGE5A2_TRIP:      return 24 + 17; break;
    case SCENEDETAIL_STAGE5A3_TRIP:      return 24 + 18; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:   return 24 + 19; break;

    case SCENEDETAIL_STAGE5C_TRIP:       return 24 + 20; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:   return 24 + 21; break;
    case SCENEDETAIL_STAGE5BOSS:         return 24 + 22; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:  return 24 + 23; break;

    case SCENEDETAIL_ENDING:             return 0; break;
    case SCENEDETAIL_GAME_OVER:          return 0; break;
    case SCENEDETAIL_NAME_ENTRY:         return 0; break;
    default:                             return 0; break;
    }
    return 0;
  }



  function getSceneDetail() {
    //  落ち着くまでは、
    //    必ずswitch文でのみ使ってください。
    //    この値を使って四則演算や大小比較をしないでください。バグって、見つけづらいバグの温床になります。落ち着くまでは、項目を増減したり、定数の並びや値を頻繁に変更したりする予定なので。
    //  道中かどうかなどを知りたい場合、getIsTripSceneDetail() などを使ってください。なければ福井に連絡してください。作ります。
    return g_emu_task.getRamValue(32, EXRAM_SCENE_DETAIL);
  }

  function getBgmNum() {
    // [戻り値] getBgmText() を参照ください
    //          基板起動直後は 0xFF (曲なし、を意味します)
    //          [注意] 0x00 は鳳凰高校ステージ曲です
    return g_emu_task.getRamValue(32, EXRAM_BGM_NUM);
  }
  function getBgmTitlePcmJsonNum() {
    // [戻り値] title_pcm.json を参照ください
    //          基板起動直後は 0xFF (曲なし、を意味します)
    //          [注意] 0x00 は無音。古いステートだと0x00になります
    // [運用] ガジェットに使われることを想定しています
    //        bgmModeArcade
    //          ボスアリス(2048～) ならそれを表示。それ以外は getBgmNum()のまま
    //        bgmModeStereo
    //          getBgmTitlePcmJsonNum() を表示
    //        bgmModeSweep
    //          getBgmTitlePcmJsonNum() を表示
    //        いずれの場合も、
    //          getBgmTitlePcmJsonNum()を元に、motion用の変数の生成が必要となります
    //          ボスアリスだけ2048～な点ご注意ください。switch～caseを想定しています
    return g_emu_task.getRamValue(32, EXRAM_BGM_TITLE_PCM_JSON_NUM);
  }


//ステートセーブに使う、リアルな面数
        //  エスプレイドは getSceneId のかわりに
        //  getQuickLoadStageNum() を使うようにします。（影響部分は置換済みです）
          // [理由] 安全のためです。
          // ・この名前からはABC面を連想しますが、
          //    ABC面は sceneDetail を使って区別するものなので、getSceneId() は不要になります。
          // ・この名前で中身が getStage_n() だと、使い方を間違えてバグのリスクが高いです。
          // ・また、getStage_n() は、「ABC面が123面のどれかを区別するときだけ」に使うので、やはりgetSceneId() は不要になります。
          // ※以下は仕様検討中です。クボタさんと相談して決めます
              // クイックロード時に表示する内容
                // 案 「鳳凰高校」            → ステージ123どれかわからないがよいか
                // 案 「ステージ3」           → 高校かモールか公園かわからないがよいか
                // 案 「鳳凰高校 ステージ3」  → 場所をとるがよいか
                // → 無難なのは、「鳳凰高校」です。sceneDetailでだけ区別できるのが安全です。
  function getQuickLoadStageNum() {
// 到達場面 ランキング登録用 モーション変数値を返す関数
    local _stage = getStage_n();//1,2,3面区別用

//キャラとルートから、ポーズメニューに表示するモーション変数値に変換して渡します
    switch (getSceneDetail()) {
    case SCENEDETAIL_WARNING:                       return  0; break;
    case SCENEDETAIL_DEMO:                          return  0; break;
    case SCENEDETAIL_PLAYER_SELECT:                 return  0; break;
    case SCENEDETAIL_STAGE_A_START:
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_A_C_TRIP:
      return _stage * 2;
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_A_CLEAR:
      return _stage * 2 + 1;
    case SCENEDETAIL_STAGE_B_START:
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_C_TRIP:
      return _stage * 2 + 6;
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_B_CLEAR:
      return _stage * 2 + 7;
    case SCENEDETAIL_STAGE_C_START:
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_C_TRIP:              
      return _stage * 2 + 12;
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE_C_CLEAR:
      return _stage * 2 + 13;
    case SCENEDETAIL_STAGE4A_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS:              return 18; break;
    case SCENEDETAIL_STAGE4C_TRIP:                  return 18; break;
    case SCENEDETAIL_STAGE4BOSS:                    return 19; break;
    case SCENEDETAIL_STAGE4CLEAR:                   return 19; break;
    case SCENEDETAIL_STAGE5A1_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A2_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5A3_TRIP:                  return 20; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS:              return 21; break;
    case SCENEDETAIL_STAGE5C_TRIP:                  return 22; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS:              return 22; break;//ないのでInsideYasya
    case SCENEDETAIL_STAGE5BOSS:                    return 23; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS:             return 24; break;
    case SCENEDETAIL_ENDING:                        return 25; break;
    case SCENEDETAIL_GAME_OVER:                     return  0; break;
    case SCENEDETAIL_NAME_ENTRY:                    return  0; break;
    }

    return 0;
  }
  // TODO grepして全て削除する。2周目がないので。
  function getRound() {
return 0;
  }
  // TODO grepして全て削除する。2周目がないので。
  function getRoundType() {
return 0;
  }


  function getStageAbcdef() {
    // 用途
    //  ガジェットENEMY INFOの夜叉おじさん
    // 戻り値
    //  STAGE_A ※高校
    //  STAGE_B ※モール
    //  STAGE_C ※公園
    //  STAGE_D ※地下鉄
    //  STAGE_E ※夜叉総本部
    //  STAGE_F ※アリスクローン
    // [注意] 原作のstage_abcよりも更新が遅れ、sceneDetailと同じタイミングでの更新となります（ガジェットに使うため）
    //          万一Squirrel側で原作のstage_abcそのものを使う場合は福井に連絡ください、用意します
    return g_emu_task.getRamValue(32, EXRAM_GADGET_STAGE_ABCDEF);
  }


  // [補足] まずアクセサを（return trueなどでよいので）用意して、それから中身を実装します。
  //        「アクセサ使わず、直接RAM/EXRAMを参照」は、危険なので、できるだけ、やらない方向で。仕様変更時にバグるし、「それがこわいから仕様変更できない」と開発効率が落ちるので。


  // コンティニュー回数
  function getContinueCount() {
    // [補足] 二人同時プレイ開始でもコンティニュー1回増えます
    //    という仕様ですが20181017時点では、未テスト。あとでテストします
    return g_emu_task.getRamValue(32, EXRAM_CONTINUE_COUNT);
  }

  // ランク パーセント単位
  function getGadgetRankPercent() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RANK_PERCENT);
  }
  function getGadgetBaseRankPercent() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BASE_RANK_PERCENT);
  }
  // 開発用 内部値
  function getRankRaw() {
    return g_emu_task.getRamValue(16, 0x102556);
  }
  function get3338_102556() {
    return g_emu_task.getRamValue(32, EXRAM_3338_102556_W);
  }

  // Bボタン決定ルート、Cボタン決定ルート
  function getRoute() {
    // 戻り値
    //  ROUTE_UNDECIDED
    //  ROUTE_B
    //  ROUTE_C
    return g_emu_task.getRamValue(32, EXRAM_ROUTE);
  }
  // 決定ボタンそのもの
  function getDecideButton() {
    // 戻り値
    //  DECIDE_BUTTON_UNDECIDED
    //  DECIDE_BUTTON_A
    //  DECIDE_BUTTON_B
    //  DECIDE_BUTTON_C
    //  DECIDE_BUTTON_TIME_OUT
    return g_emu_task.getRamValue(32, EXRAM_DECIDE_BUTTON);
  }
  // スクロール位置 マップガジェット用
  function getScrollY() {
    // スクロール位置Y 縦 >real_l.w(0010257C)
    // [補足] あとでemu内で変換してEXRAMにする可能性があるので、必ずScrollY()を使うようにしてください。ここ以外で0x10257Cを直接参照しないでください
    return g_emu_task.getRamValue(16, 0x10257C); 
  }

  function getGadgetRouteType() {
    // 戻り値
    //  ROUTE_TYPE_UNKNOWN  ※キャラ決定前
    //  ROUTE_TYPE_ABC
    //  ROUTE_TYPE_ACB
    //  ROUTE_TYPE_BCA
    //  ROUTE_TYPE_BAC
    //  ROUTE_TYPE_CAB
    //  ROUTE_TYPE_CBA
    // 用途
    //  ガジェット「ルート表示」に使ってください。
    //    ガジェット内容
    //        ステージ1～ステージ5がまとめて表示され、
    //        ステージ1～3がステージABCどの順番かを表示
    //  ※自機アリスは上記6ルートのどれかになります(ランダム)。
    //    カスタムで祐介J-Bいろりも、上記6ルートをセレクトできます。
    //    ※いずれも未実装かも
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ROUTE_TYPE); 
  }




//DEMO、ゲームオーバーなどで変わるか？
    // → 変わらない仕様です。変わった場合バグですので福井に連絡ください
  function getStage_n() {
    // 用途
    //  近江覚など、STAGE_N_1 ～ STAGE_N_3 で挙動の変わるものを区別する用
    // 戻り値
    //  STAGE_N_1   ※高校 or モール or 公園
    //  STAGE_N_2   ※高校 or モール or 公園
    //  STAGE_N_3   ※高校 or モール or 公園
    //  STAGE_N_4   ※地下鉄
    //  STAGE_N_5_1 ※夜叉総本部
    //  STAGE_N_5_2 ※アリスクローン
    // [注意] 原作のstage_nよりも更新が遅れ、sceneDetailと同じタイミングでの更新となります（ガジェットに使うため）
    //          万一Squirrel側で原作のstage_nそのものを使う場合は福井に連絡ください、用意します
    return g_emu_task.getRamValue(32, EXRAM_GADGET_STAGE_N);
  }

  // ガジェット 残ライフ（残機）
  function getGadgetPlayerLifeForRanking() {
    // 戻り値
    //  3   ゲーム開始時（DIP工場出荷状態）
    return g_emu_task.getRamValue(32, EXRAM_GADGET_PLAYER_LIFE);
  }
  function getGadgetPlayerLifeFrameForRanking() {
    // 残ライフの枠
    return g_emu_task.getRamValue(32, EXRAM_GADGET_PLAYER_LIFE_FRAME);
  }
  // ガジェット 残バリア
  function getGadgetPlayerBarrierForRanking() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_PLAYER_BARRIER);
  }
  // ガジェット パワーアップ状態
  function getGadgetPlayerPowerAForRanking() {
    // 戻り値
    //  0 ※初期パワー状態
    //  1
    //  2
    //  3
    //  4 ※マックスパワー状態
    // ※ミスで下がる
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_UP_A);
  }
  function getGadgetPlayerPowerBForRanking() {
    // ※ミスで下がらない
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_UP_B);
  }

  // ガジェット パワーショット発射数
  function getGadgetPowerShotActiveNum() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_SHOT_ACTIVE_NUM);
  }
  // ガジェット パワーショット残弾
  function getGadgetPowerShotRemainNum() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_SHOT_REMAIN_NUM);
  }
  // ガジェット パワーショット最大数
  function getGadgetPowerShotMaxNum() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_SHOT_MAX_NUM);
  }
  // ガジェット 取得パワーチップ数
  function getGadgetPowerChipA() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_CHIP_A);
  }
  function getGadgetPowerChipB() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_POWER_CHIP_B);
  }
  // ガジェット 円カウンター
  function getGadgetYenCounter() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_YEN_COUNTER);
  }
  // ガジェット 円MAX
  function getGadgetYenMax() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_YEN_MAX);
  }
  // ガジェット バリアアイテム出現タイマー
  function getGadgetBarrierItemTimer() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_ITEM_TIMER);
  }
  // ガジェット バリアアイテム出現モード
  function getGadgetBarrierItemMode() {
    // 戻り値
    //  ITEM_MODE_NORMAL
    //  ITEM_MODE_YEN_CHAIN
    //  ITEM_MODE_BARRIER_RECOVER
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ITEM_MODE);
  }
  // ガジェット バリアアイテム出現モード 「RECOVER終わったあと一定時間以内」かどうか
  function getGadgetBarrierRecoverAfter() {
    // 戻り値
    //  0       no
    //  1～600  yes
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_RECOVER_AFTER);
  }

  // 円アイテム
  function getItemDispNumberYen() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_YEN);
  }
  // Pアイテム
  function getItemDispNumberPower() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_P);
  }
  // MAXアイテム
  function getItemDispNumberMaxPower() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_MAXP);
  }
  // バリア回復アイテム
  function getItemDispNumberBarrier() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_GUARDUP);
  }
  // LIFE UPアイテム
  function getItemDispNumberLifeUp() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_1UP);
  }

  // 没・ガジェット ALL COUNTER : アイテム + 100点・1000点表示
  function getGadgetItemDispNumberAll() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_ALL);
  }
  // ガジェット ITEMS COUNTER : 円アイテム + Pアイテム + MAXアイテム + バリア回復アイテム + LIFE UPアイテム
  function getGadgetItemDispNumberItems() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_ITEMS);
  }
  // ガジェット OTHER       : 100点・1000点表示
  function getGadgetItemDispNumberOther() {
    return g_emu_task.getRamValue(32, EXRAM_GETITEMDISPNUMBER_NUMBER_OTHER);
  }

  // 16倍 猶予時間 ※パワーショット15発目を当てた瞬間から、合計が14発になる瞬間まで、非0
  function getGraceTimeX16time() {
    return g_emu_task.getRamValue(32, EXRAM_GETGRACETIMEX16_GRACETIME);
  }
  function getGraceTimeX16enemyNumber() {
    // [用途] 現状ガジェットで表示予定なし。2体同時に当てているかどうか等がわかる
    return g_emu_task.getRamValue(32, EXRAM_GETGRACETIMEX16_NUMBER);
  }

  function get1pMissCountForMedal() {
    // トロフィー用
    // コンティニューでも値を維持する（0リセットされない）
    return g_emu_task.getRamValue(32, EXRAM_1P_MISS_COUNT);
  }
  function get2pMissCountForMedal() {
    return g_emu_task.getRamValue(32, EXRAM_2P_MISS_COUNT);
  }

  function getGadgetBarrierCharge() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_CHARGE);
  }
  function getGadgetBarrierEnergyFromBullet() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_ENERGYFROMBULLET);
  }
  function getGadgetBarrierStoreTime() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_STORETIME);
  }
  function getGadgetBarrierBulletBreak_number() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_BULLETBREAK_NUMBER);
  }
  function getGadgetBarrierRecover() {
    // E回復量%用
    // [戻り値] 0～4000～5000等
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BARRIER_RECOVER);
  }

  function getGadgetBossLife() {
    // ガジェットではこの値そのままを使う仕様、でお願いします
    //  ボス形態変化中やボス爆発開始時、0になることがあります
    // おかしな値が出て困る場合は、福井に連絡ください、お願いします。
    //    もし連絡なしでsquirrel側でなおすと、emu側バグが隠蔽され、最終的にいけてない仕様のままリリースなリスクがあるので（魔法大作戦で発生）
    // [戻り値]
    //  0             撃破  ※存在してない可能性もあるかも
    //  1～53万など   生存
    //  100万以上     無敵状態  ※形態変化中など
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_LIFE);
  }
  function getGadgetBossMaxLife() {
    // ガジェットではこの値そのままを使う仕様、でお願いします
    // おかしな値が出て困る場合は、福井に連絡ください、お願いします。
    //    もし連絡なしでsquirrel側でなおすと、emu側バグが隠蔽され、最終的にいけてない仕様のままリリースなリスクがあるので（魔法大作戦で発生）
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_MAX_LIFE);
  }
  function getGadgetBossOrMidBossForm() {
    // ボス形態変化
    // 戻り値
    //  BOSS_OR_MID_BOSS_FORM_1ST
    //  BOSS_OR_MID_BOSS_FORM_2ND
    //  BOSS_OR_MID_BOSS_FORM_3RD
    //  BOSS_OR_MID_BOSS_FORM_4TH
    //  BOSS_OR_MID_BOSS_FORM_5TH
    return g_emu_task.getRamValue(32, EXRAM_BOSS_OR_MID_BOSS_FORM);
  }

  function getBossTimerRaw() {
    // 開発用
    return g_emu_task.getRamValue(32, EXRAM_BOSS_TIMER_RAW);
  }
  function getBossTimer() {
    return g_emu_task.getRamValue(32, EXRAM_BOSS_TIMER);
  }
  function getBossTimerMax() {
    local _max = g_emu_task.getRamValue(32, EXRAM_BOSS_TIMER_MAX);
//ひとまず、10以下だった場合1800にしておきます
    if (_max <= 10) _max = 1800;
    return _max;
  }
  function isBossDefeated() {
    return false;
  }
  function isBossEscaping() {
    return false;
  }


  function getGadgetRateCounter() {
    // 倍率カウンター
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER);
  }
  function getGadgetRate() {
    // 倍率
    // 戻り値
    //  0や不定 非プレイ時（タイトル画面等）
    //  1～16   プレイ中
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RATE);
  }
  function getGadgetRateCounterUpEventStatus() {
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_EVENT_STATUS);
  }
  function getGadgetRateCounterUpType() {
    // 倍率カウンターup種別
    // 戻り値
    //  RATE_COUNTER_UP_TYPE_A_SET
    //  RATE_COUNTER_UP_TYPE_B_CONTINUE
    //  RATE_COUNTER_UP_TYPE_C_YEN_BOSS
    //  RATE_COUNTER_UP_TYPE_D_YEN
    //  RATE_COUNTER_UP_TYPE_E_BARRIER
    //  RATE_COUNTER_UP_TYPE_F_BULLET
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_TYPE);
  }
  function getGadgetRateCounterUpValue() {
    // 倍率カウンターup数値
    return g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_VALUE);
  }
  function getGadgetAllClearBonus() {
    // オールクリアボーナス
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ALL_CLEAR_BONUS);
  }

  function getGadgetBulletCounter() {
    // 敵弾数
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BULLET_COUNTER);
  }

  function getEnemyDamageSum() {
    // ガジェット 敵に与えたダメージ
    // [戻り値]
    //    通常は 0～750 くらい。複数パーツ攻撃時やバリア時は1000オーバーありうる。
    //  495    195+300  ※祐介
    //  750    375+375  ※J-B　ワイド密着
    //  670    370+300  ※いろり　ワイド密着
    return g_emu_task.getRamValue(32, EXRAM_ENEMY_DAMAGE_SUM);
  }
  function getEnemyDamageSumMax() {
    local _damage = g_emu_task.getRamValue(32, EXRAM_ENEMY_DAMAGE_SUM_MAX);
    if (_damage) return _damage;
    return 1; // 0除算対策
  }

  function getGadgetLastDestroySoten() {
    // ガジェット 直近の破壊素点
    return g_emu_task.getRamValue(32, EXRAM_LAST_DESTROY_SOTEN);
  }
  function getGadgetLastDestroyRate() {
    // ガジェット 直近の破壊倍率
    return g_emu_task.getRamValue(32, EXRAM_LAST_DESTROY_RATE);
  }
  function getGadgetX16DestroyCountStage() {
    // ガジェット 倍率x16破壊数
    return g_emu_task.getRamValue(32, EXRAM_X16_DESTROY_COUNT_STAGE);
  }
  function getGadgetX16DestroyCountAll() {
    // ガジェット 倍率x16破壊数
    return g_emu_task.getRamValue(32, EXRAM_X16_DESTROY_COUNT_ALL);
  }
  function getGadgetX16yenGetCountStage() {
    // ガジェット 「x16で出した円アイテム」を取得した数
    return g_emu_task.getRamValue(32, EXRAM_X16_YEN_GET_COUNT_STAGE);
  }
  function getGadgetX16yenGetCountAll() {
    // ガジェット 「x16で出した円アイテム」を取得した数
    return g_emu_task.getRamValue(32, EXRAM_X16_YEN_GET_COUNT_ALL);
  }
  function getGadgetYenGetCountStage() {
    // ガジェット 「円アイテム」を取得した数
    return g_emu_task.getRamValue(32, EXRAM_YEN_GET_COUNT_STAGE);
  }
  function getGadgetYenGetCountAll() {
    // ガジェット 「円アイテム」を取得した数
    return g_emu_task.getRamValue(32, EXRAM_YEN_GET_COUNT_ALL);
  }

  function getGadgetScoreDetailDefeatStage() {
    // ガジェット スコア詳細 敵破壊点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_DEFEAT_STAGE);
  }
  function getGadgetScoreDetailDefeatAll() {
    // ガジェット スコア詳細 敵破壊点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_DEFEAT_ALL);
  }
  function getGadgetScoreDetailItemStage() {
    // ガジェット スコア詳細 アイテム点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_ITEM_STAGE);
  }
  function getGadgetScoreDetailItemAll() {
    // ガジェット スコア詳細 アイテム点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_ITEM_ALL);
  }
  function getGadgetScoreDetailHitStage() {
    // ガジェット スコア詳細 撃ち込み点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_HIT_STAGE);
  }
  function getGadgetScoreDetailHitAll() {
    // ガジェット スコア詳細 撃ち込み点合計
    return g_emu_task.getRamValue(32, EXRAM_SCORE_DETAIL_HIT_ALL);
  }

  function getGadgetAverageRatePerDestroyStage() {
    // ガジェット 平均倍率 敵撃破 （倍率の和 / 撃破数） ※10倍固定小数点
    return g_emu_task.getRamValue(32, EXRAM_AVERAGE_RATE_PER_DESTROY_STAGE);
  }
  function getGadgetAverageRatePerDestroyAll() {
    // ガジェット 平均倍率 敵撃破 （倍率の和 / 撃破数） ※10倍固定小数点
    return g_emu_task.getRamValue(32, EXRAM_AVERAGE_RATE_PER_DESTROY_ALL);
  }
  function getGadgetAverageRatePerItemStage() {
    // ガジェット 平均倍率 円アイテム （倍率の和 / 円アイテム数） ※10倍固定小数点
    return g_emu_task.getRamValue(32, EXRAM_AVERAGE_RATE_PER_ITEM_STAGE);
  }
  function getGadgetAverageRatePerItemAll() {
    // ガジェット 平均倍率 円アイテム （倍率の和 / 円アイテム数） ※10倍固定小数点
    return g_emu_task.getRamValue(32, EXRAM_AVERAGE_RATE_PER_ITEM_ALL);
  }
  function getGadgetAverageRateTotalStage() {
    // ガジェット 平均倍率 撃破と円アイテム ※10倍固定小数点
    return (getGadgetAverageRatePerDestroyStage() + getGadgetAverageRatePerItemStage()) / 2;
  }
  function getGadgetAverageRateTotalAll() {
    // ガジェット 平均倍率 撃破と円アイテム ※10倍固定小数点
    return (getGadgetAverageRatePerDestroyAll() + getGadgetAverageRatePerItemAll()) / 2;
  }


  // ガジェット EnemyInfo用
  function getGadgetEnemyInfoX16chance() {
    // chance_ramp用
    // [戻り値] 0消灯、1点滅
    if (getGraceTimeX16time()) return 1;
    return 0;
  }
  function getGadgetEnemyInfoDefeated() {
    // enemy_down用
    // [戻り値] 0非表示、1点滅
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_DEFEAT);
  }
  function getGadgetEnemyInfoLife() {
    // enemy_hp_gauge用 HP現在値
    // [戻り値]
    //    ※SINT32
    //    0           :   撃破された状態
    //    1～53万など :   生存している状態
    //    0x7FFFFFFF  :   無敵状態          ※「無敵」表示をする
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_LIFE);
  }
  function getGadgetEnemyInfoMaxLife() {
    // enemy_hp_gauge用 HP最大値
    // [戻り値] 0～53万など
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_MAX_LIFE);
  }
  function getGadgetEnemyInfoNumber() {
    // enemy_no用
    // [戻り値] 0非表示、1～400表示
    local _n = g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_ID);
    local _d = getSceneDetail();
    local _abcdef = getStageAbcdef();
    switch (_n) {
    case 0x98:
      switch (_d) {
      case SCENEDETAIL_STAGE5D_MID_BOSS:  _n = 0xc0; break;  // アレスの場面でアレスに自機弾を当てた場合、モーション用にenemy_noを変更します
      case SCENEDETAIL_STAGE5SECRET_BOSS: _n = 0xce; break;  // ボスアリスマスターの場面でボスアリスマスターに自機弾を当てた場合、モーション用にenemy_noを変更します
      }
      break;
    case 0x90:	// >$90: スーツ男
      switch (_abcdef) {
      case STAGE_A: _n = 0xca; break;	// 夜叉おじさん（青）    A面
      case STAGE_B: _n = 0xcb; break;	// 夜叉おじさん（ピンク）B面
      case STAGE_D: _n = 0xcc; break;	// 夜叉おじさん（茶）    4面
      case STAGE_E: _n = 0xcd; break;	// 夜叉おじさん（黒）    5面
      }
      break;
    }
    return _n;
  }
  function getGadgetEnemyInfoPowerShotCount() {
    // パワーショット ヒット数
    // shot_hit_gauge用
    // [戻り値] 0～15
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_B_SHOT_COUNT);
  }
  //
  // score_num用は、getGraceTimeX16time() をご利用ください
  //
  function getGadgetEnemyInfoMainShotHit() {
    // shot_hit用
    // [戻り値] 0消灯、1点滅
    return g_emu_task.getRamValue(32, EXRAM_GADGET_ENEMY_A_SHOT_HIT);
  }
  function getGadgetEnemyInfoLifeGaugeCount() {
    // hp_sub_gauge用
    // [戻り値] 0～4
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_LIFE_GAUGE_COUNT);
  }
  // 以上、ガジェット EnemyInfo用



  // ガジェット BossInfo用
  function getGadgetBossInfoFormChange1() {
    // boss_form_change_1用 ※MIYABI等が該当
    // [戻り値] 0～99999    ※bossMaxHpとの割り算用
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_CHANGE_1);
  }
  function getGadgetBossInfoFormChange2() {
    // boss_form_change_2用 ※第3形態用（プレアデスと五行覚師が該当）
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_CHANGE_2);
  }
  function getGadgetBossForm1() {
    // boss_form_1_disp用
    // [戻り値] TRUE / FALSE
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_1_DISP);
  }
  function getGadgetBossForm2() {
    // boss_form_2_disp用
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_2_DISP);
  }

  // boss_hp_gauge用（横画面BOSS INFO用）は、 getGadgetBossLife() と getGadgetBossMaxLife() をご利用ください

  function getGadgetBossFormLife() {
    // 未使用の予定
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_LIFE);
  }
  function getGadgetBossFormMaxLife() {
    // 未使用の予定
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_FORM_MAX_LIFE);
  }
  function getGadgetBossInfoDispType() {
    // boss_info_disp_type用
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_INFO_DISP_TYPE);
  }
  function getGadgetBossTimeUnlimited() {
    // time_unlimited用
    return g_emu_task.getRamValue(32, EXRAM_GADGET_BOSS_TIME_UNLIMITED);
  }
  // 以上、ガジェット BossInfo用


  // ガジェット stage_score用
  function getGadgetStageScoreDispStatus() {
    // [戻り値]
    //  STAGE_SCORE_DISP_STATUS_NONE
    //  STAGE_SCORE_DISP_STATUS_STAGE_CLEAR
    //  STAGE_SCORE_DISP_STATUS_ALL_CLEAR
    return g_emu_task.getRamValue(32, EXRAM_GADGET_STAGE_SCORE_DISP_STATUS);
  }
  function getGadgetStageScore() {
    // ステージごとのスコア
    return getGadgetScoreDetailDefeatStage() + getGadgetScoreDetailItemStage() + getGadgetScoreDetailHitStage();
  }


  // ガジェット 時計
  function getGadgetClock() {
    // [戻り値]
    //  ステージ開始からのフレーム数
    return g_emu_task.getRamValue(32, EXRAM_GADGET_CLOCK);
  }



//バトルアチーブメントの現在ステージログ
  function getItemDropResultForGadget(_i) {
    local _index = _i;
    if (_index >= 8) return 0;
    local _table = [
      EXRAM_GADGET_ITEM_DROP_RESULT1,
      EXRAM_GADGET_ITEM_DROP_RESULT2,
      EXRAM_GADGET_ITEM_DROP_RESULT3,
      EXRAM_GADGET_ITEM_DROP_RESULT4,
      EXRAM_GADGET_ITEM_DROP_RESULT5,
      EXRAM_GADGET_ITEM_DROP_RESULT6,
      EXRAM_GADGET_ITEM_DROP_RESULT7,
      EXRAM_GADGET_ITEM_DROP_RESULT8,
    ];

    return g_emu_task.getRamValue(32, _table[_index]);
  }


  function getTrainingCountForGadget() {
    return m_dynamicTrainingUseCount;
  }
  function getAcChallengeRetryCountForGadget() {
    return m_acChallengeRetryCount;
  }
  function getOsaraiRetryCountForGadget() {
    return m_osaraiRetryUseCount;
  }

// 以上、アクセサ
// ==============





// ===============
// 場面ごとの処理 
  function checkStatus() {
// 全ての場面 --------

    if (isPlaying()) {
      // プレイ中（「DEMOとタイトル画面」以外）の場合
      if (g_emu_task.replayMode == "play") {
        // リプレイ再生中
        if (::System.getSpec() == "nx") {
          if (getSceneDetail() == SCENEDETAIL_NAME_ENTRY)
            ::g_emu_task.visible = false;
          else
            ::g_emu_task.visible = true;
        } 

      } else {
        // リプレイ再生以外の場合

        // バトルヒストリー プレイ時間 m_frame_for_playtime はプレイ開始END次第で1秒以下の誤差があるがまあ良いだろう
        if ((m_frame_for_playtime++ % 60) == 0) {  // 1秒ごと [前提] 当処理は必ず毎フレ呼ばれること。その前提が崩れると、この処理では時間が増えない(ことがある)バグになってしまう
          ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).increase_play_time();
        }

        // トロフィー
        // [補足] 位置づけをわかりやすくするため、「プレイ中、かつリプレイ再生以外」で呼びます
        trophy_checkTrophyAtPoll();

//ヒストリー
        battleHistory_checkAtPoll();

        if (!g_emu_task.getRamValue(32, EXRAM_IS_AC_CHALLENGE_OR_OSARAI_MISS)) {
          // おさらい クリア判定
          checkOsaraiSuccess();           // 本番版

          // ダイナミックトレーニング クリア判定
          checkDynamicTrainingSuccess();
        }

//リワインド用ステートセーブ、STYLEがACチャレンジの場合だけ実行されます
        this.SaveStateForRewind();
      }
    } else {
      // DEMOとタイトル画面（機体セレクト画面の前）の場合

      // クレジット制限
      battleHistory_writeExramCreditControlMax(); // [補足] リプレイ再生時は、リプレイ記録時のクレジット制限を再現すること。そのため、リプレイ再生時はこれを呼ばない
    }

    local _bgm = getBgmNum();
    if (_bgm != m_old_bgm) {
      // BGM変化時
      m_old_bgm = _bgm;
      dispDebugBgmTitle();
    }
    local _bgmTitlePcmJson = getBgmTitlePcmJsonNum();
    if (_bgmTitlePcmJson != m_old_bgmTitlePcmJson) {
      // BGM変化時
      m_old_bgmTitlePcmJson = _bgmTitlePcmJson;
      dispDebugBgmTitle();
    }
// 以上、全ての場面で行う処理 --------



    m_scene_change = false;
// SceneDetail変化時 --------
    if (getSceneDetail() != m_oldSceneDetail) {
      local _sceneDetail = getSceneDetail();
      winPrintf("SceneDetail変化(Squirrel監視)[%s]\n", getSceneDetailText(_sceneDetail));

//エンディングガジェットへの更新は個別に行う
      if (_sceneDetail == SCENEDETAIL_ENDING) 
        m_stage_score_disp_status = STAGE_SCORE_DISP_STATUS_NONE;
      else
        this.gadgetUpdate(_sceneDetail);

      m_oldSceneDetail = _sceneDetail;

      m_scene_change = true;
    }
// エンディングガジェット更新、プレイ中だけステートロードで来ることもない
    if (::g_emu_task.replayMode != "play" && getSceneDetail() == SCENEDETAIL_ENDING) {
      local _status = getGadgetStageScoreDispStatus();
      if (m_stage_score_disp_status != _status) {
        if (m_stage_score_disp_status == STAGE_SCORE_DISP_STATUS_ALL_CLEAR) this.gadgetUpdate(getSceneDetail());
        m_stage_score_disp_status = _status;
      }
    }

    if (g_emu_task.getRamValue(32, EXRAM_SCENE_DETAIL_CHANGE_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      local _sceneDetail = getSceneDetail();
      winPrintf("SceneDetail変化(emuイベント)[%s]\n", getSceneDetailText(_sceneDetail));

      // [注意] ここはクイックロードをまたぐと、呼ばれません。
      //        ガジェット更新は、別の方法で実装してください。
      //        （ここで実装すると、クイックロード時にバグります。）

      g_emu_task.setRamValue(32, EXRAM_SCENE_DETAIL_CHANGE_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
// 以上、SceneDetail変化時 --------



    // 開発用 イベント検知 emu側の DEV_EVENT を検知
    if (g_emu_task.getRamValue(32, EXRAM_DEV_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      // Windows版(非AMATSUKI)のみ
      if (::System.getSpec() == "win") {
        if (! ::is_cabinet_play()) {
          onDevEvent();
        }
      }
      g_emu_task.setRamValue(32, EXRAM_DEV_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

    m_save_osarai_state_data = false;



    if (g_emu_task.getRamValue(32, EXRAM_WARNING_AFTER_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      onWarningAfter();
      g_emu_task.setRamValue(32, EXRAM_WARNING_AFTER_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }



    // ACチャレンジ エリアクリア
    if (g_emu_task.getRamValue(32, EXRAM_AC_CHALLENGE_CLEAR_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
        winPrintf("◆◆◆ ACチャレンジ エリアクリアイベントを検知しました ◆◆◆");
        checkAcChallengeClear();
        g_emu_task.setRamValue(32, EXRAM_AC_CHALLENGE_CLEAR_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }


//ACチャレンジ、おさらい用イベント処理
    if (g_emu_task.getRamValue(32, EXRAM_SAVE_PROTO_REWIND_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
//シーンの切り替わりではイベント処理を遅らせます
      if (m_scene_change != true) {
//おさらいのためにしか使われなくなったため、ノーマルスタイルかつアーケードでだけ保存するようにします
        if (::g_emu_task.replayMode != "play" && getGameMode() == GameMode.ARCADE && isNormalStyle()) saveProtoAutoRewindData();

        g_emu_task.setRamValue(32, EXRAM_SAVE_PROTO_REWIND_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
      }
    }
    if (g_emu_task.getRamValue(32, EXRAM_MISS_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      // AC 絆のかけら取得
      onMissOrAutoBomb();
      // ガジェット ミス場所記録
      onMissOnly();

      g_emu_task.setRamValue(32, EXRAM_MISS_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_MISS_AFTER_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      // 「ACチャレンジ 被弾後」 & 「絆育成 被弾後」 のフロー開始（リワインド演出開始、ほか、もろもろ）
      onMissAfter();
      g_emu_task.setRamValue(32, EXRAM_MISS_AFTER_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_BOMB_FIRE_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
//printf("EXRAM_BOMB_FIRE_EVENT_STATUS\n");

//本番のACチャレンジに昇格
      if (isAcChallengeStyle()) {
          m_acChallengeBombUseCount++;
          updateAcChallengeMaxReachPercentAtBomb();
      }
      if (isOsaraiStyle()) m_osaraiBombUseCount++;

      g_emu_task.setRamValue(32, EXRAM_BOMB_FIRE_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
//以上、ACチャレンジ、おさらい用イベント処理


// いろりの部屋ミッション エリアクリア
    if (g_emu_task.getRamValue(32, EXRAM_MISSION_WIN_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
printf("◆◆◆ 部屋ミッション クリアイベントを検知しました ◆◆◆");
      checkRoomMissionClear();
      g_emu_task.setRamValue(32, EXRAM_MISSION_WIN_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
// いろりの部屋ミッション 失敗
    if (g_emu_task.getRamValue(32, EXRAM_MISSION_LOSE_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
printf("◆◆◆ 部屋ミッション 失敗イベントを検知しました ◆◆◆");
      checkRoomMissionFail();
      g_emu_task.setRamValue(32, EXRAM_MISSION_LOSE_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
// 以上、いろりの部屋ミッション


    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_BEGIN_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ開始時 --------
      winPrintf("■isPlaying ON\n");

//ゲーム開始に伴う各種フラグクリア
      this.on_game_start_flag_clear();

      m_is_ranking_regist = true;

//セッティングにしたがってオーバードライブセットします（リプレイ再生後のオーバードライブ復帰のために必要）
      emulator_overdrive_setting_set();

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_BEGIN_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_1) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ開始の1フレ後
      winPrintf("isPlaying after 1frame\n");

      // 特に処理なし

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_1, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_2) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ開始の2フレ後
      winPrintf("isPlaying after 2frame\n");

      // 特に処理なし

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_2, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_3) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ開始の3フレ後
      winPrintf("isPlaying after 3frame\n");

      // 特に処理なし

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_3, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_25) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ開始の25フレ後
      winPrintf("isPlaying after 25frame\n");

      // リプレイ記録開始
      if (::g_emu_task.replayMode != "play") ::start_replay_record();
      this.on_game_start_restart_save(Restart.BEFORE_SELECT);

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_AFTER_STATUS_25, EXRAM_EVENT_STATUS_DONE);
    }
// 以上、プレイ開始時の処理 --------



//    if (g_emu_task.getRamValue(32, EXRAM_PLAY_2P_ONLY_BEGIN_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
//      // ↑未実装
//// 2p側onlyプレイ開始時
//      winPrintf("■2p側onlyプレイ 開始\n");
//
//      // 不要ですが、残しておきます。考慮漏れ防止のため。
//
//      g_emu_task.setRamValue(32, EXRAM_PLAY_2P_ONLY_BEGIN_STATUS, EXRAM_EVENT_STATUS_DONE);
//    }
    if (g_emu_task.getRamValue(32, EXRAM_PLAY_LOCAL_COOP_BEGIN_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// 二人同時プレイ開始時
      winPrintf("■二人同時プレイ 開始\n");

      // TODO emu側を実装します

      // 通知ダイアログ処理
      showDoublePlayCheckDialog();
      m_is_ranking_regist = false;

      g_emu_task.setRamValue(32, EXRAM_PLAY_LOCAL_COOP_BEGIN_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
    if (g_emu_task.getRamValue(32, EXRAM_IS_BEGIN_CONTINUE_PLAY_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// コンティニュープレイ開始時 --------
      printf(("■コンティニュープレイを開始しました1回目)\n"))

      // 通知ダイアログ処理
      showContinueCheckDialog();
      m_is_ranking_regist = false;

      // フラグ下げる
      g_emu_task.setRamValue(32, EXRAM_IS_BEGIN_CONTINUE_PLAY_STATUS, EXRAM_EVENT_STATUS_DONE);
    }



    if (g_emu_task.getRamValue(32, EXRAM_STAGE1_TAKE_OFF_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// ステージ1開始時
//      printf(("リスタート用ステートセーブ可\n"))

      this.on_game_start_restart_save(Restart.AFTER_SELECT);

      // トロフィー
      this.trophy_checkTrophyAtStage1Start();

//リスタートを考慮して1面開始時にリセット
      this.initOsaraiSlot();

      g_emu_task.setRamValue(32, EXRAM_STAGE1_TAKE_OFF_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

    if (g_emu_task.getRamValue(32, EXRAM_GADGET_ITEM_DROP_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// ガジェット DROPPED ITEM
      winPrintf("■ガジェット DROPPED ITEM");

      local _grade = g_emu_task.getRamValue(32, EXRAM_GADGET_ITEM_DROP_RANK);
      local _area = calcAreaFromSceneDetail( g_emu_task.getRamValue(32, EXRAM_GADGET_ITEM_DROP_DETAIL) );
//      winPrintf(" %d %d\n", _grade, _area);

// アイテム取得、ケツイ流用実装
      battleHistory_pushItemDrop(_area,_grade);
//      ::g_title_gadget.setDropItem(_area, _grade);
//いらないっぽい魔法は、ゲットの瞬間に何かをしていた名残か

      if (getGameMode() == GAME_MODE_0_ARCADE && _grade == ITEM_DROP_RANK_GOLD)
        battleHistory_arcadeClearArea(_area);

      g_emu_task.setRamValue(32, EXRAM_GADGET_ITEM_DROP_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

    if (g_emu_task.getRamValue(32, EXRAM_IS_PLAYING_END_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
// プレイ終了時 --------
      winPrintf("■isPlaying OFF\n");

      OnPlayingEnd();

      g_emu_task.setRamValue(32, EXRAM_IS_PLAYING_END_STATUS, EXRAM_EVENT_STATUS_DONE);
    }
// 以上、プレイ終了時の処理 --------

  }
// 以上、場面ごとの処理
// ====================


  function OnPlayingEnd() {
      // クレジット制限のアンロック
      if (::g_emu_task.replayMode == "record") {
      if (!is_cabinet_play())
        battleHistory_unlockCreditControlHistory();
      }

      // クレジット制御
      battleHistory_writeExramCreditControlNow();
//アーケード到達地点のヒストリー
      battleHistory_updateReachedScene();

      // ネットランキングチェック＆登録処理、リプレイの情報作成も行われている
      local _regist = checkRankingAndRegistRanking();
      // リプレイ保存
      writeReplayData();

      // ローカルランキングチェック＆登録処理 だいたいここでセーブされている
      if (!is_cabinet_play())
        writeRankingRecord(_regist);

      // 記録時のリプレイ停止
      if (::g_emu_task.replayMode == "record") ::stop_replay();

      // クレジット増加ダイアログの表示
      if (!is_cabinet_play()) {
//おさらい用に残されたステートをバックアップにセーブします
//なぜか、普通にはじめて、クイックロード後、おさらいセーブダイアログの表示だけがあったらしい（セーブはできていない）
//クイックロードチェック追加
        if (::g_emu_task.replayMode != "play" && getGameMode() == GameMode.ARCADE &&
            isNormalStyle() && g_state_quick_loaded == false) {
          SaveOsaraiSaveData();
//おさらい状況のアップデート
          osaraiGuiUpdateKakeraNewPlayedNum();
        }

        battleHistory_showDialogCreditControl();

//最後にセーブします
        ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_RANKING);
        ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_HISTORY);
        if (::g_systemdata.IsRequestedAutosave()) {
          ::g_emu_task.pause = true;
          ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
          ::g_emu_task.pause = false;
        }
      }

//ゲーム開始に伴う各種フラグクリア、ゲームオーバー後のデモ画面でもRESTARTがLOAD直後のままになるため、クリアしておきます
      this.on_game_start_flag_clear();

      // ボイス2019 システムボイスAUTO 現システムボイスが誰かを保持
      local _systemvoice = ::g_emu_task.getAttribute("x-systemvoice");
      if (!_systemvoice) {
        // AUTOの場合
        m_voice2019systemVoicetype = g_emu_task.getRamValue(32, EXRAM_VOICE2019_NEXT_SYSTEM_VOICE_TYPE);
        winPrintf("m_voice2019systemVoicetype[%d]\n", m_voice2019systemVoicetype);
      }
  }



// ガジェット ================

//シーン変化時のガジェット更新、checkStatus()からだけ呼ばれる想定
  function gadgetUpdate(_sceneDetail) {
    if (::g_title_gadget) {

//リセット後、初期ワーニングは変化検出できない（またはない）  → リセット後からワーニングが終わるまでずっと「初期ワーニングのシーンディテイル」となる仕様です。
//一瞬DEMO
//ランキングはNAME_ENTRY                                      → バグ修正しました。ランキングデモ中はデモ中のシーンディテイルのままにするよう修正しました。
//プレイデモ中でもゲーム中のシーンディテイル                  → バグ修正しました。プレイデモ中は    デモ中のシーンディテイルのままにするよう修正しました。
//タイトル画面にシーンはない                                  → 「デモ中のシーンディテイル」となる仕様です。なってない場合はバグなので福井に連絡ください


      m_gadget_play = false;
      m_gadget_select = false;
      m_gadget_ending = false;
      m_gadget_demo = false;
      m_gadget_none = false;

      if (!isPlaying()) {//シーンの切り替わりとEXRAM_IS_PLAYINGが同期していない？
        set_gadget_mode_demo();
      } else {
        if (_sceneDetail == SCENEDETAIL_WARNING || _sceneDetail == SCENEDETAIL_DEMO) {
          set_gadget_mode_demo();
        } else if (isNormalStyle() && _sceneDetail == SCENEDETAIL_ENDING && getGadgetStageScoreDispStatus() == STAGE_SCORE_DISP_STATUS_NONE) {
          if (::g_emu_task.replayMode != "play")
            set_gadget_mode_ending();
        } else if (_sceneDetail == SCENEDETAIL_PLAYER_SELECT) {
          set_gadget_mode_select();
        } else {
          if (!is_gadget_play())
            set_gadget_mode_play();
        }
      }

      updateSceneGadget();
    }
  }


  /// シーンごとのガジェット表示更新
  function updateSceneGadget() {
    if (::g_title_gadget != null) {
      if (m_gadget_play == true) {
        printf("set gadget game play.\n");

        ::g_title_gadget.playDemoGadgetOnOff(false);
        ::g_title_gadget.endingGadgetOnOff(false);

        ::g_title_gadget.allOnGadget();
        ::g_title_gadget.allSetOpacity(255);
        ::g_title_gadget.onoffGadget();
        m_gadget_play = false;
      } else
      if (m_gadget_select == true) {
        printf("set gadget select.\n");
        ::g_title_gadget.playDemoGadgetOnOff(false);
        ::g_title_gadget.endingGadgetOnOff(false);
        ::g_title_gadget.allOnGadget();
        ::g_title_gadget.allSetOpacity(255);
        ::g_title_gadget.onoffGadget();
//ガジェット表示制御はonoffGadgetに任せる
        m_gadget_select = false;
      } else
      if (m_gadget_ending == true) {
        printf("set gadget ending.\n");
        ::g_title_gadget.playDemoGadgetOnOff(false);
        ::g_title_gadget.endingGadgetOnOff(true);
        ::g_title_gadget.allOffGadget();
        m_gadget_ending = false;
      } else
      if (m_gadget_demo == true) {
        printf("set gadget demo play.\n");
        ::g_title_gadget.playDemoGadgetOnOff(true);
        ::g_title_gadget.endingGadgetOnOff(false);
        ::g_title_gadget.allOffGadget();
        m_gadget_demo = false;
      } else
      if (m_gadget_none == true) {
        printf("set gadget none.\n");
        ::g_title_gadget.playDemoGadgetOnOff(false);
        ::g_title_gadget.endingGadgetOnOff(false);
        ::g_title_gadget.allOffGadget();
        m_gadget_none = false;
      }
    }
  }

  function set_gadget_mode(_mode) {
    m_gadget_mode = _mode;
  }

  function get_gadget_mode() {
    return m_gadget_mode;
  }

  function set_gadget_mode_none() {
    set_gadget_mode(GADGET_MODE_NONE);
    m_gadget_none = true;
  }

  function set_gadget_mode_select() {
    set_gadget_mode(GADGET_MODE_SELECT);
    m_gadget_select = true;
  }

  function set_gadget_mode_play() {
    set_gadget_mode(GADGET_MODE_PLAY);
    m_gadget_play = true;
  }

  function set_gadget_mode_demo() {
    set_gadget_mode(GADGET_MODE_DEMO);
    m_gadget_demo = true;
  }

  function set_gadget_mode_logo() {
    set_gadget_mode(GADGET_MODE_LOGO);
  }

  function set_gadget_mode_opening() {
    set_gadget_mode(GADGET_MODE_OPENING);
    m_gadget_opening = true;
  }

  function set_gadget_mode_ending() {
    set_gadget_mode(GADGET_MODE_ENDING);
    m_gadget_ending = true;
  }

  function is_gadget_select() {
    return get_gadget_mode() == GADGET_MODE_SELECT;
  }

  function is_gadget_play() {
    return get_gadget_mode() == GADGET_MODE_PLAY;
  }

  function is_gadget_logo() {
    return get_gadget_mode() == GADGET_MODE_LOGO;
  }

  function is_gadget_demo() {
    return get_gadget_mode() == GADGET_MODE_DEMO;
  }

  function is_gadget_opening() {
    return get_gadget_mode() == GADGET_MODE_OPENING;
  }

  function is_gadget_ending() {
    return get_gadget_mode() == GADGET_MODE_ENDING;
  }
// 以上、ガジェット

// ============================
// ランキングチェック＆登録処理

//リプレイ用情報設定
  function setupReplayScoreEtc() {
    local _time = ::System.getLocalDateTime();
    local _mode = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode");

    m_replay_mode      = _mode;
    m_replay_score     = this.getScoreForRanking();
    m_replay_char      = this.getFighterTypeAndRouteForRanking();
    m_replay_stage     = this.getReachedSceneMotionForRanking();
    m_replay_bit       = this.getGadgetYenGetCountAll();
    m_replay_extra     = REPLAY_FLAG_NONE;
    m_replay_date      = format("%04d/%02d/%02d %02d:%02d", _time.year, _time.mon, _time.mday, _time.hour, _time.min);
    m_replay_psnid     = "this";  // 自分の場合はダミー文字列

    if (System.getSpec() == "ps4") {
// ランキングなどでSIEアカウントIDを使用します
      m_replay_account_h = ::g_AccountId_H;
      m_replay_account_l = ::g_AccountId_L;
    } else {
      m_replay_account_h = 0;
      m_replay_account_l = 0;
    }
  }


  /// XXX isshiki
  // ランキングチェック＆登録処理
  function checkRankingAndRegistRanking() {
    ::g_emu_task.pause = true;

    /// XXX isshiki ※現状は仮登録
    /// ランキング登録判定前に情報を取得しておく
    setupReplayScoreEtc();

    if (is_cabinet_play()) return true;

//winはランキング登録できたことにしておきます
    if (System.getSpec() == "win") {
      ::g_emu_task.pause = false;
      return true;
    }

    local _regist_ranking = null;
    if (checkRegistRanking()) {

      if (System.getSpec() == "ps4") {
        local _net = NetworkModule(null);
        if (!_net.isConnected()) {
//ネット非接続状態なら未登録として返す
          ::g_emu_task.pause = false;
          return false;
        }
      } else if (System.getSpec() == "nx") {
        if ( SystemEtc.isConnectedNetworkEx() == false ) {//ネット初期化こみ これで、接続状態がとれるっぽい
//ネット非接続状態なら未登録として返す
          ::g_emu_task.pause = false;
          return false;
        }
      }

//ランキング登録時にinitする
      local _title_prof = ::get_current_title_prof();
      if ("init_ranking_only_ranking" in _title_prof && _title_prof.init_ranking_only_ranking) {
// ランキング初期化
        initRanking(this, false, TYPE_MODE_ARRAY_DEFAULT[::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode")]);
      }

      local _net = null;
      if (System.getSpec() == "nx") {
        _net = ::g_CommonSession.net;
      } else {
        _net = NetworkModule(null);
      }
//NX
      if (ranking_is_network_ok_with_sign_in() && (System.getSpec() == "nx" || !_net.getUgcRestricted())) {

//ranking_is_network_ok_with_sign_in しないと::g_AccountId_? がnull m_replay_account_?が取得できない
        if (System.getSpec() == "ps4") {
          setupReplayScoreEtc();//再取得
          printf("ranking data : %8d stg:%d mode:%d ship:%03x date:%s (%08x%08x)\n", m_replay_score, m_replay_stage, m_replay_mode, m_replay_char, m_replay_date, m_replay_account_h, m_replay_account_l);
        } else {  // windows版だと落ちるので(windows版は ::g_AccountId_H, ::g_AccountId_L に整数が入らないので)
          printf("ranking data : %8d stg:%d mode:%d ship:%03x date:%s (%08x%08x)\n", m_replay_score, m_replay_stage, m_replay_mode, m_replay_char, m_replay_date, 0, 0);
        }

        if (::g_title_gadget && "exec_controller_info" in ::g_title_gadget) ::g_title_gadget.exec_controller_info(null);
        while(true) {
          local dialog = MotionDialogInfo();
          dialog.init(DIALOG_INFO_LEADERBOARD_UPLOAD, 1);
          dialog.open();
          local _ship = this.getFighterTypeForRanking() + 1;  // m_replay_char は上でチーム変換されるので再取得
          local _ret = ::g_ranking_ctrl.registRankingAttackHighscore(m_replay_score, _ship);
          dialog.close();
          dialog = null;
          if (!_ret) {
            ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            printf(">>> ranking not regist.\n");
            _regist_ranking = false;  // ランキング登録できなかった
          } else {
            _regist_ranking = true;   // ランキング登録できた
          }
          break;
        }
      } else {
        /// XXX isshiki ネットワーク関係で何らかの不具合があった場合
        printf(">>> ranking not regist.\n");
        _regist_ranking = false;
        // サインアウトしている場合
//        if (!_net.isSignedinUser()) {
        if (System.getSpec() == "ps4" && !_net.isSignedinUser()) {
          printf(">>>>>> Signed out.\n");
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_SIGNOUT);
        } else
        // ネットワークステータスがエラーの場合
        if (!_net.isConnected()) {
          printf(">>>>>> Network error.\n");
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
        } else
        // ネットワークステータスがなしの場合（念のためネットワークエラー扱い）
        if (::g_network_status == NETWORK_STATUS_NONE) {
          printf(">>>>>> Status none.\n");
          ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
        } else
        // ユーザー作成コンテンツ制限の場合
        if (System.getSpec() == "ps4" && _net.getUgcRestricted()) {//NX以外 ここにくることはない
          printf(">>>>>> UGC problem.\n");
          _regist_ranking = true; // UGCの場合はランキング登録した扱いにする
          ::GameContent.showUgcErrorDialog();
          while (true) {
            if (!::GameContent.isUgcErrorDialog())
              break;
            wait(0);
          }
        }
      }
    } else {
//コンティニューした場合ここで、登録した扱いになっている
      _regist_ranking = true;   // レジスト条件に引っかかった場合は登録した扱いにする
    }
    ::g_emu_task.pause = false;

    return _regist_ranking;
  }

  // ランキング登録可能チェック
  function checkRegistRanking() {
    local _ret = true;
    // リプレイ記録じゃない場合は登録しない
    if (::g_emu_task.replayMode != "record") _ret = false; 
    // 何らかの理由で登録できない場合
    if (!m_is_ranking_regist) _ret = false;
    return _ret;
  }

  // リプレイ保存 //引数はダミー
  function writeReplayData(_regist_ranking = null) {
    // [補足] ここに到達するパターン
    //   ・ランキング画面の後、であり、プレイ終了後と、リプレイ再生終了後
    //   ・プレイ2時間オーバーでリプレイ記録打ち切り時
    if (::g_emu_task.replayMode != "record") return;

    if (m_replay_enable) {
      ::g_replay_num = -1;
      ::g_emu_task.pause = true;
      if (::g_title_gadget) {
        if ("exec_controller_info" in ::g_title_gadget) ::g_title_gadget.exec_controller_info(null);
      }
      mode_replayviewer(ReplayViwerTypes.SAVE_MINE);
      ::g_emu_task.pause = false;
    }
  }


  /// XXX isshiki
  // ローカルランキング登録
  function writeRankingRecord(_regist_ranking) {
//ここでもう一度登録可能(コンティニューしていない、同時プレイではない)かチェック
    if (!checkRegistRanking()) return;

    //サインアウトしているとnullと計算してエラーっぽいのでチェックしておきます
    if (m_replay_mode != null && m_replay_char != null) {
      local _char = getShipType(this) - 1;
      local _idx = (m_replay_mode * LOCALRANK.MODE_OFFSET) + ((_char % 4) * LOCALRANK.ENTRY_MAX);
      if (!_regist_ranking) {
        m_replay_extra = m_replay_extra | REPLAY_FLAG_NOREGIST;
        printf("writeRankingRecord : replay_extra flag 'REPLAY_FLAG_NOREGIST' on\n");
      }
      // XXX isshiki ローカルランキングはPS4とNX限定（なぜWindowsで落ちる？）
      if (::System.getSpec() == "ps4" || ::System.getSpec() == "nx") {
        ::g_systemdata.get_value(SystemDataValueIndex.WORK_RANKING).set_record_mahodss(_idx, m_replay_score, m_replay_stage, m_replay_mode, m_replay_char, m_replay_bit, ::g_replay_num, m_replay_extra, m_replay_date, m_replay_stgscr);
      }
    }

/*
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_RANKING);
    if (::g_systemdata.IsRequestedAutosave()) {
      ::g_emu_task.pause = true;
      ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
      ::g_emu_task.pause = false;
    }
*/
  }



  static REPLAY_VERSION_ARRAY = [
                                   BackupStructVersion.EMU_REPLAY,         // ver 1.010
//                                   BackupStructVersion.EMU_REPLAY_V1000,   // ver 1.000
                                ];

  // リプレイのバージョンからエミュバージョン（の配列番号）を取得
  // @param _ver  リプレイのバージョン
  // 返り値 バージョン配列番号
  function getReplayVersionToEmuVersion(_ver, _date = null) {
    foreach (_n, _v in REPLAY_VERSION_ARRAY) {
      if (_v == _ver) {
        return _n;
      }
    }

    return 0;
  }


//XXX仮実装
  // リーダーボードに登録する追加情報の設定
  // @param _kind       ランキング種別
  // @param _score      変換するスコア
  // @param _sub_index  サブランキング種別
  // @param _columns    追加する情報
  // 返り値なし
  function append_leaderboard_extended_columns(_kind, _score, _sub_index, _columns) {
    if (::System.getSpec() == "nx") {
      _columns["group0"] <- m_replay_char;       // 自機タイプ（XXX自機ID+選択ボタン）
      _columns["group1"] <- m_replay_stage;      // 到達ステージ（ボスシーン含む）
    }

    // 普通の文字列だと0にされてしまうので数値を文字列化することでIDにする
    _columns["0"] <- m_replay_char;       // 自機タイプ（XXX自機ID+選択ボタン）
    _columns["1"] <- m_replay_stage;      // 到達ステージ（ボスシーン含む）
    _columns["2"] <- ::get_countrycode(); // 国
    _columns["3"] <- m_replay_bit;        // 破壊ビット数

    printf("ranking extended data %02x, %02d, %03d, %d\n", _columns["0"], _columns["1"], _columns["2"], _columns["3"]);
  }

//ランキング登録用、機体情報作成
  function getShipTypeForRankingRegist() {
    return getFighterTypeFromRanking(m_replay_char) + 1;
  }



// 以上、ランキングチェック＆登録処理
// ==================================












// ==================================================
// デバッグ用 Windows版で右ウィンドウに各種情報を表示

  // デバッグ用変数 PS4では読み書きしないので処理負荷影響なし
  m_dispDebugInfo_oldYoinOrBoss = 0;
  m_dispDebugInfo_oldRank = 0;
  m_dispDebugInfo_oldRan2 = 0;
  m_dispDebugInfo_oldRoute = 0;
  m_dispDebugInfo_oldX16 = 0;
  m_dispDebugInfo_oldX16enemuNumber = 0;
  m_dispDebugInfo_x16startVsyncCount = 0;
  m_dispDebugInfo_oldStage_n = 0;

  function dispDebugInfo() {
    if (::System.getSpec() == "ps4") return;

//    // TODO デバッグメニューに実装する
//    //if (!g_emu_task.getRamValue(32, EXRAM_DISP_DETAIL_DEBUG_INFO)) return;  // Windows版でガチ落ちさせたくないとき用

    // 毎フレで違いを検出して表示。細かなタイミングを把握したいもの、かつ、表示頻繁すぎないもの
    dispDebugInfoEveryFrame();

    // 詳細表示、1秒ごと
    local _vsyncCount = g_emu_task.getRamValue(32, EXRAM_VSYNC_COUNT);
    if (!(_vsyncCount % 60)) {
//    if (!(m_frame_for_playtime % 60)) { // タイトル画面でもVSYNCカウントでデバッグ表示したいため、こちらはコメントアウトしました
      dispDebugInfoDetail();
    }
  }

  function dispDebugInfoEveryFrame() {
    // 毎フレで違いを検出して表示。細かなタイミングを把握したいとき、かつ、表示頻繁すぎないもの
    local _vsyncCount = g_emu_task.getRamValue(32, EXRAM_VSYNC_COUNT);
/*
    // 処理落ち再現 余韻 or ボス
    local _yoinOrBoss = g_emu_task.getRamValue(32, EXRAM_IS_FUKA_FOR_YOIN_OR_BOSS);
    if (_yoinOrBoss != m_dispDebugInfo_oldYoinOrBoss) {
      winPrintf(("■yoinOrBoss[%d]\n"), _yoinOrBoss);
      m_dispDebugInfo_oldYoinOrBoss = _yoinOrBoss;
    }
*/

    // Bルート、Cルート
    local _route = getRoute();
    if (_route != m_dispDebugInfo_oldRoute) {
      winPrintf(("決定ボタン[%s] ルート[%s]\n"), getDecideButtonText(getDecideButton()), getRouteText(getRoute()));
      m_dispDebugInfo_oldRoute = _route;
    }
    // ステージ番号 stage_n
    local _stage_n = getStage_n();
    if (_stage_n != m_dispDebugInfo_oldStage_n) {
      winPrintf("■stage_n[%d]\n", _stage_n);
      m_dispDebugInfo_oldStage_n = _stage_n;
    }

//    // 16倍開始できる（パワーショット15発当たっている）敵の数
//    local _x16enemy = getGraceTimeX16enemyNumber();
//    if (_x16enemy != m_dispDebugInfo_oldX16enemuNumber) {
//      if (_x16enemy) {
//        winPrintf("x16 %d体\n", _x16enemy);
//        m_dispDebugInfo_oldX16enemuNumber = _x16enemy;
//      }
//    }
//    // 16倍 猶予時間 ※パワーショット15発目を当てた瞬間から、合計が14発になる瞬間まで、非0
//    // 細かいタイミングとフレーム数の確認用
//    local _x16 = getGraceTimeX16time();
//    if (_x16 != m_dispDebugInfo_oldX16) {
//      // 変化があった場合
//      if (!m_dispDebugInfo_oldX16) {
//        // 前回が0の場合
//        winPrintf("x16 開始 (残り%dフレームでパワーショットが消えます)\n", _x16);
//        m_dispDebugInfo_x16startVsyncCount = _vsyncCount;
//      } else if (!_x16) {
//        // 今回が0になった場合
//        winPrintf("x16 終了 (開始から%dフレーム後、敵かパワーショット消滅)\n", _vsyncCount - m_dispDebugInfo_x16startVsyncCount);
//      }
//      m_dispDebugInfo_oldX16 = _x16;
//    }

//    // 16倍 猶予時間 バグ調査用 1フレごとに必ず表示。重たいが確実。コミット時はコメントアウトする
//    local _x16enemy = getGraceTimeX16enemyNumber();
//    local _x16time = getGraceTimeX16time();
//    winPrintf("x16 %d体 %dフレ 時刻[%d]\n", _x16enemy, _x16time, _vsyncCount);

//    // バリア バグ調査用 1フレごとに必ず表示。重たいが確実。コミット時はコメントアウトする
//    winPrintf(("barrier now[%d]/4096(%d%%)、[%d](%d%%)を吸収でget、[%d]フレ、[%d]発吸収\n"),
//      getGadgetBarrierCharge(),
//      getGadgetBarrierCharge() * 100 / 4096,
//      getGadgetBarrierEnergyFromBullet(),
//      getGadgetBarrierEnergyFromBullet() * 100 / 4096,
//      getGadgetBarrierStoreTime(),
//      getGadgetBarrierBulletBreak_number()
//    );
//    // ↑ 吸収でgetしたバリアエネルギー、フレーム、が少なすぎるように見受けられます。
//    // ↑ ただ、詳しくみてみないとなんともいえないです。ガジェットで使わない可能性もあるので、使うまでは調査保留とします。
//    //    ※吸収した弾数はOKのようです
//    //      [ログ]
//    //        ※[操作] アリスクローン開幕で、弾を撃たれてからB長押し
//    //        >barrier now[4075]/4096(99%)、[42](1%)を吸収でget、[23]フレ、[180]発吸収
//    //          ※MAX直前
//    //        >■トロフィー獲得:バリア発動してMAXまでB長押し■
//    //        >barrier now[2752]/4096(67%)、[512](12%)を吸収でget、[23]フレ、[1303]発吸収
//    //          ※発射直前

    // ※この EXRAM_GADGET_RATE_COUNTER_UP_TYPE_F_EVENT_STATUS は開発用なので、ガジェットで使わないでください
    if (g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_TYPE_F_EVENT_STATUS) == EXRAM_EVENT_STATUS_FIRE) {
      winPrintf("■■■倍率カウンタup F 値[%d]■■■\n", g_emu_task.getRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_TYPE_F_VALUE));
      g_emu_task.setRamValue(32, EXRAM_GADGET_RATE_COUNTER_UP_TYPE_F_EVENT_STATUS, EXRAM_EVENT_STATUS_DONE);
    }

  }

  function getRouteText(_route) {
    switch (_route) {
    case ROUTE_UNDECIDED: return "ROUTE_UNDECIDED";
    case ROUTE_B:         return "ROUTE_B";
    case ROUTE_C:         return "ROUTE_C";
    }
    return "ERROR";
  }
  function getDecideButtonText(_button) {
    switch (_button) {
    case DECIDE_BUTTON_UNDECIDED: return "DECIDE_BUTTON_UNDECIDED";
    case DECIDE_BUTTON_A:         return "DECIDE_BUTTON_A";
    case DECIDE_BUTTON_B:         return "DECIDE_BUTTON_B";
    case DECIDE_BUTTON_C:         return "DECIDE_BUTTON_C";
    case DECIDE_BUTTON_TIME_OUT:  return "DECIDE_BUTTON_TIME_OUT";
    }
    return "ERROR";
  }

  function dispDebugInfoDetail() {
    // 詳細表示 [補足] 表示量を増やすと、呼ぶたびにガチ処理落ちするくらい重たい。PS4では呼ばないし、windowsでも1秒1回程度に呼ぶ回数を絞る。できるだけ表示量は少なめにコメントアウトしておく。
    // [前提] 1秒ごとに呼び出し。ただし、なんらかのイベントがあれば、都度呼び出しもできるようにしておく

    // 普段はコメントアウトしておくもの
      // [理由] クラス変数への格納を省略。大量にあるので。
      //        テスト時は表示する。それ以外はログが流れないようにするためコメントアウトする。
    // game mode / bgm mode
//    winPrintf("■game mode[%d] bgm mode[%d]\n", g_emu_task.getRamValue(32, EXRAM_GAME_MODE), g_emu_task.getRamValue(32, EXRAM_BGM_MODE));
    // アイテム数
//    if (getItemDispNumberYen()) winPrintf(("円アイテム[%d]\n"), getItemDispNumberYen());
//    if (getItemDispNumberPower()) winPrintf(("Pアイテム[%d]\n"), getItemDispNumberPower());
//    if (getItemDispNumberMaxPower()) winPrintf(("MAXアイテム[%d]\n"), getItemDispNumberMaxPower());
//    if (getItemDispNumberBarrier()) winPrintf(("バリア回復アイテム[%d]\n"), getItemDispNumberBarrier());
//    if (getItemDispNumberLifeUp()) winPrintf(("LIFE UPアイテム[%d]\n"), getItemDispNumberLifeUp());
//    winPrintf("■アイテム+100点1000点[%d]\n", getGadgetItemDispNumberAll());
//    winPrintf("■100点1000点[%d]\n",          getGadgetItemDispNumberOther());

    // ログが流れないようにするためコメントアウトします
//    // ランク パーセント
//    winPrintf(("ランクbase[%d%%] ランク[%d%%]\n"), getGadgetBaseRankPercent(), getGadgetRankPercent());
//    // ランク 開発用の内部値
//    //  ※ショッピングモールステージのボス等で毎フレに近い勢いで交互に変化します
//    local _rank = getRankRaw();
//    if (_rank != m_dispDebugInfo_oldRank) {
//      winPrintf(("■ランク[$%X(%d)]\n"), _rank, _rank);
//      m_dispDebugInfo_oldRank = _rank;
//    }
//    local _rank = get3338_102556();
//    if (_rank != m_dispDebugInfo_oldRan2) {
//      winPrintf(("3338_102556[$%X(%d)]\n"), _rank, _rank);
//      m_dispDebugInfo_oldRan2 = _rank;
//    }

    // ログが流れないようにするためコメントアウトします
//    // 1p一人か、2p一人か、二人同時か
//    winPrintf(("getPlay1p2pType[%d]\n"), getPlay1p2pType());
//    // 1p側か2p側か
//    winPrintf(("getPlaySideForRanking[%d]\n"), getPlaySideForRanking());
//    // 祐介か、J-Bか、いろりか、アリスマスターか
//    winPrintf(("getFighterTypeForRanking[%d]\n"), getFighterTypeForRanking());
//    // コンティニューしたか
//    winPrintf(("isContinuePlayed[%d]\n"), isContinuePlayed());

    // ログが流れないようにするためコメントアウトします
//    // ボスHP / 中ボスHP
//    local _raw = g_emu_task.getRamValue(32, EXRAM_BOSS_LIFE_RAW_AUTO);
//    local _percent = 0;
//    if (getGadgetBossMaxLife()) _percent = getGadgetBossLife() * 100 / getGadgetBossMaxLife();  // パーセント。0除算防止
//    winPrintf(("boss life[%d]/max[%d](%d%%) 第%d形態 raw[%d]\n"), getGadgetBossLife(), getGadgetBossMaxLife(), _percent, getGadgetBossOrMidBossForm() + 1, _raw);
//    winPrintf("boss timer[%d] raw[%d]\n", getBossTimer(), getBossTimerRaw());
//    winPrintf("boss getGadgetBossTimeUnlimited[%d]\n", getGadgetBossTimeUnlimited());

    // ログが流れないようにするためコメントアウトします
//    // 取得したパワーチップ数
//    if (getGadgetPlayerPowerAForRanking() == 4) {
//      winPrintf("取得したパワーチップ数A [%d]/nextなし(MAXパワーなので)\n", getGadgetPowerChipA());
//      winPrintf("取得したパワーチップ数B [%d]/nextなし(MAXパワーなので)\n", getGadgetPowerChipB());
//    } else {
//      winPrintf("取得したパワーチップ数A [%d]/next[%d]\n", getGadgetPowerChipA(), 15 - getGadgetPowerChipA());
//      winPrintf("取得したパワーチップ数B [%d]/next[%d]\n", getGadgetPowerChipB(), 15 - getGadgetPowerChipB());
//    }
//    // パワーショット発射数
//    winPrintf("パワーショット発射数[%d] 残[%d] max[%d]\n", getGadgetPowerShotActiveNum(), getGadgetPowerShotRemainNum(), getGadgetPowerShotMaxNum());
//    // 倍率
//    winPrintf("倍率 [%d]倍 [%d]カウンタ\n", getGadgetRate(), getGadgetRateCounter());
//    winPrintf("敵破壊 直近素点[%d] 直近倍率[%d] x16数(ステージ)[%d] x16数(プレイ全体)[%d]\n", getGadgetLastDestroySoten(), getGadgetLastDestroyRate(), getGadgetX16DestroyCountStage(), getGadgetX16DestroyCountAll());
//    winPrintf("円 x16数(ステージ)[%d] x16数(プレイ全体)[%d]\n", getGadgetX16yenGetCountStage(), getGadgetX16yenGetCountAll());
//    winPrintf("倍率カウンタup種別[%d] 値[%d]\n", getGadgetRateCounterUpType(), getGadgetRateCounterUpValue());
//    winPrintf("倍率カウンタupイベント[%d]\n", getGadgetRateCounterUpEventStatus());

    // ログが流れないようにするためコメントアウトします
//    // スクロール位置
//    winPrintf("スクロール位置 [%d(0x%X)]\n", getScrollY(), getScrollY());

    // ログが流れないようにするためコメントアウトします
//    // 残ライフ（残機）
//    winPrintf("残ライフ（残機） [%d] 枠[%d]\n", getGadgetPlayerLifeForRanking(), getGadgetPlayerLifeFrameForRanking());
//    // 残バリア
//    winPrintf("残バリア [%d]\n", getGadgetPlayerBarrierForRanking());
//    // パワーアップ状態
//    winPrintf("パワーアップ状態 A[%d]B[%d]\n", getGadgetPlayerPowerAForRanking(), getGadgetPlayerPowerBForRanking());
//    // 円カウンター
//    winPrintf("円カウンター [%d]\n", getGadgetYenCounter());
//    // 円MAXカウンター
//    winPrintf("円MAXカウンター [%d]\n", getGadgetYenMax());
//    // バリアアイテム出現タイマー
//    winPrintf("バリアアイテム出現タイマー [%d]\n", getGadgetBarrierItemTimer());
//    // バリアアイテム出現モード
//    winPrintf("バリアアイテム出現モード [%d]\n", getGadgetBarrierItemMode());
//    // オールクリアボーナス
//    winPrintf("オールクリアボーナス [%d] life[%d] 枠[%d] バリア[%d] 円[%d]\n", getGadgetAllClearBonus(), getGadgetPlayerLifeForRanking(), getGadgetPlayerLifeFrameForRanking(), getGadgetPlayerBarrierForRanking(), getGadgetYenCounter());

    // ログが流れないようにするためコメントアウトします
//    // 敵弾数
//    winPrintf("敵弾数 [%d]\n", getGadgetBulletCounter());

    // ログが流れないようにするためコメントアウトします
//    // 敵に与えたダメージ
//    winPrintf("敵に与えたダメージ [%d]\n", getEnemyDamageSum());

//    // ログが流れないようにするためコメントアウトします
//    winPrintf("getGadgetStageScoreDispStatus [%d]\n", getGadgetStageScoreDispStatus());

    // 衝突リスクを減らすため別ソースに切り出し
    dispDebugInfoDetail_mission();
  }


  // printfのwrapper
  function winPrintf(...) { // [補足] PS4版でprintfが速度ボトルネックになるので（ガレッガで発生）
    if (::System.getSpec() != "win") return;
    // 以降、非PS4のみ

    // TODO デバッグメニューに実装する
    //if (!g_emu_task.getRamValue(32, EXRAM_DISP_DETAIL_DEBUG_INFO)) return;  // Windows版でガチ落ちさせたくないとき用

    // printfの引数10個まで対応
    switch (vargc) {
    case  0: printf(("■winPrintf未対応■")); break;  // 適宜スタックトレース出力も入れるとよさそう
    case  1: printf(vargv[0]); break;
    case  2: printf(vargv[0], vargv[1]); break;
    case  3: printf(vargv[0], vargv[1], vargv[2]); break;
    case  4: printf(vargv[0], vargv[1], vargv[2], vargv[3]); break;
    case  5: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4]); break;
    case  6: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5]); break;
    case  7: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6]); break;
    case  8: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7]); break;
    case  9: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8]); break;
    case 10: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9]); break;
    case 11: printf(vargv[0], vargv[1], vargv[2], vargv[3], vargv[4], vargv[5], vargv[6], vargv[7], vargv[8], vargv[9], vargv[10]); break;
    default: printf(("■winPrintf未対応■")); break;  // 適宜スタックトレース出力も入れるとよさそう
    }
  }


  function getSceneDetailText(detail) {
    switch (detail) {
    // 以下、Excelの自動生成ソースコードです。Excelから手で貼り付けてください。更新頻度が低いので自動化は省略します。
    case SCENEDETAIL_WARNING: return "SCENEDETAIL_WARNING"; break;
    case SCENEDETAIL_DEMO: return "SCENEDETAIL_DEMO"; break;
    case SCENEDETAIL_PLAYER_SELECT: return "SCENEDETAIL_PLAYER_SELECT"; break;
    case SCENEDETAIL_STAGE_A_START: return "SCENEDETAIL_STAGE_A_START"; break;
    case SCENEDETAIL_STAGE_A_A_TRIP: return "SCENEDETAIL_STAGE_A_A_TRIP"; break;
    case SCENEDETAIL_STAGE_A_B_MID_BOSS: return "SCENEDETAIL_STAGE_A_B_MID_BOSS"; break;
    case SCENEDETAIL_STAGE_A_C_TRIP: return "SCENEDETAIL_STAGE_A_C_TRIP"; break;
    case SCENEDETAIL_STAGE_A_BOSS: return "SCENEDETAIL_STAGE_A_BOSS"; break;
    case SCENEDETAIL_STAGE_A_CLEAR: return "SCENEDETAIL_STAGE_A_CLEAR"; break;
    case SCENEDETAIL_STAGE_B_START: return "SCENEDETAIL_STAGE_B_START"; break;
    case SCENEDETAIL_STAGE_B_A_TRIP: return "SCENEDETAIL_STAGE_B_A_TRIP"; break;
    case SCENEDETAIL_STAGE_B_B_MID_BOSS: return "SCENEDETAIL_STAGE_B_B_MID_BOSS"; break;
    case SCENEDETAIL_STAGE_B_C_TRIP: return "SCENEDETAIL_STAGE_B_C_TRIP"; break;
    case SCENEDETAIL_STAGE_B_BOSS: return "SCENEDETAIL_STAGE_B_BOSS"; break;
    case SCENEDETAIL_STAGE_B_CLEAR: return "SCENEDETAIL_STAGE_B_CLEAR"; break;
    case SCENEDETAIL_STAGE_C_START: return "SCENEDETAIL_STAGE_C_START"; break;
    case SCENEDETAIL_STAGE_C_A_TRIP: return "SCENEDETAIL_STAGE_C_A_TRIP"; break;
    case SCENEDETAIL_STAGE_C_B_MID_BOSS: return "SCENEDETAIL_STAGE_C_B_MID_BOSS"; break;
    case SCENEDETAIL_STAGE_C_C_TRIP: return "SCENEDETAIL_STAGE_C_C_TRIP"; break;
    case SCENEDETAIL_STAGE_C_BOSS: return "SCENEDETAIL_STAGE_C_BOSS"; break;
    case SCENEDETAIL_STAGE_C_CLEAR: return "SCENEDETAIL_STAGE_C_CLEAR"; break;
    case SCENEDETAIL_STAGE4A_TRIP: return "SCENEDETAIL_STAGE4A_TRIP"; break;
    case SCENEDETAIL_STAGE4B_MID_BOSS: return "SCENEDETAIL_STAGE4B_MID_BOSS"; break;
    case SCENEDETAIL_STAGE4C_TRIP: return "SCENEDETAIL_STAGE4C_TRIP"; break;
    case SCENEDETAIL_STAGE4BOSS: return "SCENEDETAIL_STAGE4BOSS"; break;
    case SCENEDETAIL_STAGE4CLEAR: return "SCENEDETAIL_STAGE4CLEAR"; break;
    case SCENEDETAIL_STAGE5A1_TRIP: return "SCENEDETAIL_STAGE5A1_TRIP"; break;
    case SCENEDETAIL_STAGE5A2_TRIP: return "SCENEDETAIL_STAGE5A2_TRIP"; break;
    case SCENEDETAIL_STAGE5A3_TRIP: return "SCENEDETAIL_STAGE5A3_TRIP"; break;
    case SCENEDETAIL_STAGE5B_MID_BOSS: return "SCENEDETAIL_STAGE5B_MID_BOSS"; break;
    case SCENEDETAIL_STAGE5C_TRIP: return "SCENEDETAIL_STAGE5C_TRIP"; break;
    case SCENEDETAIL_STAGE5D_MID_BOSS: return "SCENEDETAIL_STAGE5D_MID_BOSS"; break;
    case SCENEDETAIL_STAGE5BOSS: return "SCENEDETAIL_STAGE5BOSS"; break;
    case SCENEDETAIL_STAGE5SECRET_BOSS: return "SCENEDETAIL_STAGE5SECRET_BOSS"; break;
    case SCENEDETAIL_ENDING: return "SCENEDETAIL_ENDING"; break;
    case SCENEDETAIL_GAME_OVER: return "SCENEDETAIL_GAME_OVER"; break;
    case SCENEDETAIL_NAME_ENTRY: return "SCENEDETAIL_NAME_ENTRY"; break;
    // 以上、Excelの自動生成ソースコードです。Excelから手で貼り付けてください。更新頻度が低いので自動化は省略します。
    }
    return "???";
  }

  function dispDebugBgmTitle() {
    local _bgm = getBgmNum();
    local _bgmTitlePcmJson = getBgmTitlePcmJsonNum();
    if (_bgmTitlePcmJson >= 2048) { // title_pcm.json を参照ください
      // ボスアリス
      winPrintf("■BGM ボスアリス json[%d]\n", _bgmTitlePcmJson);
    } else if (_bgmTitlePcmJson >= 256) {
      // stereo
      // sweep(ボス各種、ボスアリス各種 を含む)
      // getBgmTitlePcmJsonTxt() は割愛します。 title_pcm.json を参照ください
      winPrintf("■BGM json[%d]\n", _bgmTitlePcmJson);
    } else {
      winPrintf("■BGM [0x%02X][%s]\n", _bgm, getBgmText(_bgm));
    }
  }

  function getBgmText(bgmNum) {
    switch (bgmNum) {
    case 0x00: return "BGM STAGE_A(高校)";    break;
    case 0x01: return "BGM STAGE_B(モール)";  break;
    case 0x02: return "BGM STAGE_C(公園)";    break;
    case 0x03: return "BGM STAGE_4_1";        break;
    case 0x04: return "BGM STAGE_4_2";        break;
    case 0x05: return "BGM STAGE_5_2";        break;
    case 0x06: return "BGM STAGE_5_1";        break;
    case 0x07: return "BGM BOSS";             break;
    case 0x08: return "BGM SELECT";           break;
    case 0x09: return "BGM STAGE_CLEAR";      break;
    case 0x0A: return "BGM NAME_ENTRY";       break;
    case 0x0B: return "BGM ENDING";           break;
    case 0xFF: return "BGMなし";              break;
    default:   return "(未調査)";             break;
    }
  }


// 以上、デバッグ用 Windows版で右ウィンドウに各種情報を表示
// ========================================================




  function onWarningAfter() {
    winPrintf("onWarningAfter\n");
    // ボイス2019 システムボイスAUTO 現システムボイスが誰かを保持
    local _systemvoice = ::g_emu_task.getAttribute("x-systemvoice");
    if (!_systemvoice) {
      // AUTOの場合
      winPrintf("update EXRAM_VOICE2019_NOW_SYSTEM_VOICE_TYPE to [%d]\n", m_voice2019systemVoicetype);
      // 復帰 ※初回起動時は初期値 0
      g_emu_task.setRamValue(32, EXRAM_VOICE2019_NOW_SYSTEM_VOICE_TYPE, m_voice2019systemVoicetype);
    }
  }





// おさらい & ACチャレンジ & リワインド 共通処理 ========================================================

  // [簡易自動リワインド]
  //    [仕様]
  //      被弾やオートボムの瞬間、自動で、5秒前に巻き戻る
  //      巻き戻った直後の被弾については、プロトタイプなので仕様未決定。プロトタイピングしながら決めます
  //    [実装方式]
  //      本採用するまでは、ステートデータの持ち方はファイル。本採用が決まったら、高速化のためステートデータをメモリに持たせる改修が必要。

  // 大部分のfunctionは、おさらい(プロトタイプ)と共用している（名称に Osarai が含まれている）

  // platformごと、リワインドの可否
  function isEnableProtoRewindByPlatform() {
    if (::is_cabinet_play()) return false;  // AMATSUKIはOFF。安全装置。
    return true;
  }

  // -- ↓ここから、上位層からイベントをトリガーとして呼ばれるもの。機種と設定で分岐するもの。

  // ミスのイベントで呼ばれます
  function onMissOrAutoBomb() {
    if (::is_cabinet_play()) return;  // AMATSUKIはOFF。安全装置。

    if (isOsaraiStyle()) return;
    if (isAcChallengeStyle()) return;
    if (isRoomMissionStyle()) return;

// 通常プレイの場合（非リワインド、おさらいプレイなし）
// おさらいセーブ
    if (!isEnableOsaraiByPlatform()) return;

// おさらいセーブできないチェック [例] クイックロード後、リプレイ再生中、クイックロードでリプレイ記録が途切れた後、コンティニュー後
    if (!isEnableOsaraiSaveByGameFlow()) return;

//プロトタイプはほかでも使われているので新しい関数にします
    saveAndLoadOsaraiAtMissEtc();
  }

  // ミス後のイベントで呼ばれます
  function onMissAfter() {
    if (::is_cabinet_play()) return;  // AMATSUKIはOFF。安全装置。
    m_acChallengeOsaraiMissCount++;
    m_acChallengeOsaraiRemainNumber--;
    winPrintf("■あと[%d]回リトライできます■", m_acChallengeOsaraiRemainNumber)
    if (isOsaraiStyle()) {
      onMissAtOsarai();
      return;
    }
    if (isAcChallengeStyle()) {
      if (m_isPlayingDynamicTraining) {
        onMissAtDynamicTrainingInAcChallenge();
      } else {
        onMissAtAcChallenge();
      }
      return;
    }
  }

  // ステートセーブ
  // 定期イベントで呼ばれます
  //  [補足] タイミングと番号を指定するのはemu層
  //  [補足] 非リワインドモード（通常プレイ）でも、保存します。それをあとで、即おさらいプレイ、で利用するので。
  function saveProtoAutoRewindData() {
    // [注意] おさらいにも影響する。おさらいからも利用するので。ただし名前にosaraiは入れない。名前を入れたら、osaraiの使えないPS4でこの関数を禁止する？といった誤解が発生したので。
    if (!isEnableProtoRewindByPlatform()) return;

    local _scene_motion = getGadgetStageMapSceneMotionId();
//ステージクリア画面でもセーブするようにしました
    if (_scene_motion == 0 || _scene_motion == 24) return;
//ボス戦で撃破後
    if (_scene_motion <= 16 && _scene_motion % 4 == 0 && getGadgetBossInfoDispType() == 2) return;

    local _num = g_emu_task.getRamValue(32, EXRAM_SAVE_PROTO_REWIND_NUMBER);
    winPrintf("protoRewindSave[%d] : ", _num);

    m_save_osarai_state_data = true;

    saveProtoRewindOrOsaraiByMemory(_num);
  }

  // -- ここまで、上位層からイベントをトリガーとして呼ばれるもの。機種と設定で分岐するもの。

  // ステートロード
  function loadProtoAutoRewindData() {
    // [注意] おさらいに影響する。おさらいセーブ用のロードにも利用するので。
    // [注意] ここでPS4やAMATSUKIの判定はせず、呼び出し元が責任を持つ。ここに処理を入れるとシンプルでなく、仕様ミスの温床になる。以降の下位の関数も同様。
    // [注意] ここはダイアログは出さない。おさらいセーブ時に中間データ作成用に呼ぶことがあるので。
    local _num = calcProtoAutoRewindOrOsaraiLoadNum();
    winPrintf("protoRewindLoad[%d] : ", _num);
    loadProtoRewindOrOsaraiByMemory(_num);
  }

  function calcProtoAutoRewindOrOsaraiLoadNum() {
    local _num = g_emu_task.getRamValue(32, EXRAM_SAVE_PROTO_REWIND_NUMBER);
    _num = (_num + 1) % PROTO_REWIND_SLOT_NUM;
      // [イメージ] 0,1,2,3,4で、4保存時、0。3保存時、4。
    return _num;
  }


// 以上、おさらい & ACチャレンジ & リワインド 共通処理 ========================================================


// ステートセーブ/ロード メモリ版 リワインド&おさらい用 ========================================================
  function saveProtoRewindOrOsaraiByMemory(_num) {
   if (_num >= STATE_STRUCT_REWIND_NUM) return;
   ::g_emu_task.CaptureStateDataStructNoCompress(g_state_struct_rewind[_num]);
  }
  function loadProtoRewindOrOsaraiByMemory(_num) {
   if (_num >= STATE_STRUCT_REWIND_NUM) return;
   // [前提] g_state_struct_rewind が保存済みであること。
   ::g_emu_task.ApplyStateDataStructNoCompress(g_state_struct_rewind[_num], false);
  }
// 以上、ステートセーブ/ロード メモリ版 リワインド&おさらい用 ========================================================

// 開発用 イベント分岐 emu側の DEV_EVENT を検知して分岐
function onDevEvent() {
  switch (g_emu_task.getRamValue(32, EXRAM_DEV_EVENT_TYPE)) {
  case DEV_EVENT_TYPE_SDS_SAVE:
    winPrintf("DEV_EVENT_TYPE_SDS_SAVE\n");
    // ACチャレンジ、ミッションモード用、エリアセーブ ※sceneDetailSelect用データのセーブ用
    devSaveAtSceneDetailChange();
    break;
  case DEV_EVENT_TYPE_SDS_LOAD:
    winPrintf("DEV_EVENT_TYPE_SDS_LOAD は未実装。PAUSE MENUから開発用ステージセレクトを使ってください\n");
    break;
  }
}




// 開発用 リワインド(プロトタイプ) ========================================================
  // ステートセーブ
  function saveProtoRewind() {
    if (::System.getSpec() == "ps4") return;
    //if (g_emu_task.replayMode == "play") return;  // ステートロードやリプレイと組み合わせたときの制約があるか、試して検証し、それから仕様を決める
/*
    local _num = g_emu_task.getRamValue(32, EXRAM_SAVE_PROTO_REWIND_NUMBER);
    local _path = format("prs%02d.bin", _num);  // Proto Rewind Save
    winPrintf("protoRewindSave[%d] : ", _num);
    g_emu_task.host_save_statedata_rawimage(_path);
*/
  }
// 以上、開発用 リワインド(プロトタイプ) ==================================================






// HISTORY SCORE 読み書き ===============

  // etc.
  // [この関数にする目的] hs_readAcChallengeRecord() 等とあわせて、見やすくする
  function hs_readEtc(_idx) {
    return readHistoryScore(HISTORY_SCORE_OFFSET_ETC, _idx);
  }
  function hs_writeEtc(_idx, _value) {
    writeHistoryScore(HISTORY_SCORE_OFFSET_ETC, _idx, _value);
  }

//いろりの部屋、情報読み書き
  function hs_readRoom(_idx) {
    if (_idx >= HS_ROOM_NUM) return 0;

    return readHistoryScore(HISTORY_SCORE_OFFSET_ROOM, _idx);
  }
  function hs_writeRoom(_idx, _value) {
    if (_idx >= HS_ROOM_NUM) return;
//30ビットまでに制限します
    if (_value >= 1073741824) return;

    writeHistoryScore(HISTORY_SCORE_OFFSET_ROOM, _idx, _value);
  }


  // ガジェット map miss場所
  function hs_readMapMiss(_scene_motion, _fifoPtr) {
    local _idx = hs_calcMapMissIdx(_scene_motion, _fifoPtr);
    // 4つを配列に入れて戻す
    local _miss = array(4, 0);
    _miss[HS_MISS_R_SCROLL_X]  = readHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_SCROLL_X);
    _miss[HS_MISS_R_SCROLL_Y]  = readHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_SCROLL_Y);
    _miss[HS_MISS_R_PLAYER_X]  = readHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_PLAYER_X);
    _miss[HS_MISS_R_PLAYER_Y]  = readHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_PLAYER_Y);
    return _miss;
  }
  function hs_writeMapMiss(_scene_motion, _fifoPtr, _miss) {
    local _idx = hs_calcMapMissIdx(_scene_motion, _fifoPtr);
    // 配列で渡された4つを記録する
    writeHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_SCROLL_X, _miss[HS_MISS_R_SCROLL_X]);
    writeHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_SCROLL_Y, _miss[HS_MISS_R_SCROLL_Y]);
    writeHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_PLAYER_X, _miss[HS_MISS_R_PLAYER_X]);
    writeHistoryScore(HISTORY_SCORE_OFFSET_MISS, _idx + HS_MISS_R_PLAYER_Y, _miss[HS_MISS_R_PLAYER_Y]);
  }
  function hs_calcMapMissIdx(_scene_motion, _fifoPtr) {
    local _idx = _scene_motion * HS_MISS_R_FIFO_NUM + _fifoPtr;
      // ↑ [イメージ]
      //    scene 0 _fifoPtr 0 : 0
      //    scene 0 _fifoPtr 1 : 1
      //    scene 0 _fifoPtr 2 : 2
      //    scene 1 _fifoPtr 0 : 3
    _idx *= HS_MISS_R_SIZE;
    return _idx;
  }

  // HISTORY SCORE アクセサ
  function writeHistoryScore(_ofs, _idx, _value) {
    // historyScoreへ
    local _history = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY);
    _history.set_score_record(_ofs + _idx, _value);
  }
  function readHistoryScore(_ofs, _idx) {
    // historyScoreから
    local _history = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY);
    return _history.get_score_record(_ofs + _idx);
  }

// 以上、HISTORY SCORE 読み書き =========

/*
//よくわからないが、ポーズ解除時にすべてのボタンを押されていないようにしているのを
//しないようにして、Bボタンだけを対象としようとしていたコードだったらしい
//エスプには必要なさそう

  function pause_menu_key_mask(_emu_task, _system_data, _inputHub) {
    // 押されているボタンがゲームに反映されないようにする のをやめてみた
    local player_num = ::util_get_player_real_num();
    for (local player_no = 0; player_no < player_num; player_no++) {
      local data = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_current_data();
      local pad = data["_00_pads"][player_no];
      local _b_button = 0;
      foreach (button_no, key in pad["_00_emu_key"]) {
        if ( key & M2EpiPadFlag.BUTTON_B ) {
          local _key = 1 << button_no;
          _b_button = _b_button | _key;

//最後のボタンだけ封印されている
          _emu_task.setSystemKeyFilterCurrentOn( player_no, _key );
        }
      }
      _emu_task.setSystemKeyFilterCurrentOn( player_no, _b_button );
    }
//ボムボタンだけをフィルタすればよいか
  }
*/


// ==========
// ダイアログ

// 二人同時プレイ通知ダイアログ処理
// [補足] ガレッガからコピペしただけで一切変更してない。で動いた。systemに入れて共通化するかは今後の課題。そこは今後のタイトルで様子見。
  function showDoublePlayCheckDialog() {
    if (::g_emu_task.replayMode != "play") {
        if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_ranking_2pstart() == 0) {
          g_emu_task.pause = true;
          local _ret = motion_dialog_normal(DIALOG_NORMAL_INFO_2PPLAY_START);
          if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_ranking_2pstart(1);
          ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
          ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）

  // ポーズ解除時押されているボタンがゲームに反映されないようにする
//    this.pause_menu_key_mask(::g_emu_task, ::g_systemdata, ::g_inputHub);
//ダイアログ自身のボタン封印を使います

          g_emu_task.pause = false;
        }
    }
  }

// コンティニュー通知ダイアログ処理
// [補足] ガレッガからコピペしただけで一切変更してない。で動いた。systemに入れて共通化するかは今後の課題。そこは今後のタイトルで様子見。
  function showContinueCheckDialog() {
    if (::g_emu_task.replayMode != "play") {
        if (::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_dialog_ranking_continue() == 0) {
          g_emu_task.pause = true;
          local _ret = motion_dialog_normal(DIALOG_NORMAL_INFO_CONTINUE);
          if (_ret == 1) ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).set_dialog_ranking_continue(1);
          ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_ETC);
          ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）

  // ポーズ解除時押されているボタンがゲームに反映されないようにする
//    this.pause_menu_key_mask(::g_emu_task, ::g_systemdata, ::g_inputHub);
//ダイアログ自身のボタン封印を使います

          g_emu_task.pause = false;
        }
    }
  }

// 以上、ダイアログ
// ================

// ================
// ガジェット map ミス場所記録
  function onMissOnly() {
    //winPrintf("■■onMissOnly()■■\n");

    // ガジェット map ミス場所記録
    pushMapGadgetMiss();


    if (::is_cabinet_play()) return;  // AMATSUKIはOFF。安全装置。

    if (isOsaraiStyle()) {
      onJustMissAtOsarai();
      return;
    }
    if (isAcChallengeStyle()) {
      if (m_isPlayingDynamicTraining) {
        onJustMissAtDynamicTrainingInAcChallenge();
      } else {
        onJustMissAtAcChallenge();
      }
      return;
    }
  }

  function pushMapGadgetMiss() {
    if (!isPlaying()) return; // DEMO中は記録しない
    if (::g_emu_task.replayMode == "play") return;  // リプレイ再生中は記録しない。クイックロード後は記録する。

    winPrintf("■■ガジェット map ミス場所記録■■\n");

    local _scene_motion = getGadgetStageMapSceneMotionId() ;
    // _miss作成
    local _miss = array(4, 0);
    _miss[HS_MISS_R_SCROLL_X] = 0;//ひとまず0固定
    _miss[HS_MISS_R_SCROLL_Y] = getScrollY();
//    _miss[HS_MISS_R_PLAYER_X] = g_emu_task.getRamValue(32, EXRAM_GADGET_PLAYER_X); // アクセサ実装省略。もしほかの場所で使うことになったらアクセサ化します。
//    _miss[HS_MISS_R_PLAYER_Y] = g_emu_task.getRamValue(32, EXRAM_GADGET_PLAYER_Y);
    _miss[HS_MISS_R_PLAYER_X] = 0;//ひとまず0固定
    _miss[HS_MISS_R_PLAYER_Y] = 0;//ひとまず0固定

    // 直近3つの更新
    // 要素 0,1,2 : 0が新しい、2が古い FIFO
    // 要素1 to 要素2
    hs_writeMapMiss(_scene_motion, 2, hs_readMapMiss(_scene_motion, 1));
    // 要素0 to 要素1
    hs_writeMapMiss(_scene_motion, 1, hs_readMapMiss(_scene_motion, 0));
    // now to 要素0
    hs_writeMapMiss(_scene_motion, 0, _miss);
  }
// 以上、ガジェット map ミス場所記録
// ================

}// ここまでTitleStandAloneControlte定義


// classが所有するサブ機能を、classに追加
// [注意] classのインスタンス作成前に追加が必要なので、このタイミングで実施する必要がある
system(conv_path("script/title_standalone_battle_history.nut"));
system(conv_path("script/title_standalone_trophy.nut"));
system(conv_path("script/title_standalone_challenge_save.nut"));
system(conv_path("script/title_standalone_challenge.nut"));
system(conv_path("script/title_standalone_challenge_gui.nut"));
system(conv_path("script/title_standalone_osarai.nut"));
system(conv_path("script/title_standalone_osarai_gui.nut"));

system(conv_path("script/title_standalone_room.nut"));
system(conv_path("script/title_standalone_room_gui.nut"));

system(conv_path("script/title_standalone_mission_table.nut"));
system(conv_path("script/title_standalone_mission_tabl2.nut"));
system(conv_path("script/title_standalone_voice_table.nut"));
system(conv_path("script/title_standalone_voice_tabl2.nut"));
system(conv_path("script/title_standalone_se_table.nut"));
system(conv_path("script/title_standalone_tuning.nut"));


//タイトル固有のポーズメニューオープン時呼び出し関数
function pause_menu_open_custom_function() {
  local _control = ::g_emu_task.getStandaloneControl();
  if (_control.m_title_boot == true) return true;
  return false;
}

//タイトル固有のポーズメニュー常時呼び出し関数
function pause_menu_custom_function(_input) {
  local _result = { loop_exit = false, cold_reset = false };

  local _control = ::g_emu_task.getStandaloneControl();
  if (_control.m_title_boot == true) {
    ::util_load_script( conv_path("script/title_mode_top_menu.nut") );
    local _ret = mode_top_menu();

    _control.m_title_boot = false;

    if (_ret > 0) _result.loop_exit = true;
    if (1 <= _ret && _ret <= 6) _result.cold_reset = true;
  } else if (_input.keyPressed(KEY.START)) {
//スタートボタンでダイレクトメニューを開く
    ::g_menu_sound.on_decide();

    ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
    local _ret = mode_direct_menu(false);

    if (_ret > 0) _result.loop_exit = true;
    if (1 <= _ret && _ret <= 6) _result.cold_reset = true;
  }

  return _result;
}

//タイトル固有のクイックロード後呼び出し関数
function quick_load_custom_function() {
//アーケードモードだけ
  if (GameMode.ARCADE == ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("GameMode")) {
//    printf("\n■トロフィー獲得:クイックロード■\n");  // ここは winPrintf() は使えない
    ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_QUICK_LOAD");
  }
}
//タイトル固有のRESTART呼び出し関数
function restart_custom_function() {
printf("restart_custom_function\n\n");
  local _control = ::g_emu_task.getStandaloneControl();
  if (_control.isAcChallengeStyle()) {
// 同じ面開始
    ::g_emu_task.getStandaloneControl().startAcChallengeRepeat();
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

    return true;
  } else if (_control.isOsaraiStyle()) {
// 同じおさらい開始
    local _num = ::g_emu_task.getStandaloneControl().getNowOsaraiNumber();
    ::g_emu_task.getStandaloneControl().loadStateOsarai(_num);
    ::g_emu_task.getStandaloneControl().setupOsarai1flow();
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

    return true;
  } else if (_control.isRoomMissionStyle()) {
// 同じミッション開始
    ::g_emu_task.getStandaloneControl().startRoomMissionRepeat();
    ::g_emu_task.getStandaloneControl().m_rewind_dialog = null;

    return true;
  }

  return false;
}

function setting_controller_open_assign_custom_function() {
  local _control = ::g_emu_task.getStandaloneControl();
  if (_control.isNormalStyle()) {
    return true;
  }
  return false;
}

function setting_screen_rotate_custom_function() {
  local _control = ::g_emu_task.getStandaloneControl();
  if (_control.isRoomMissionStyle()) {
    return false;
  }
  return true;
}


class DialogACChallengeStart {
  m_layer = null;
  m_motion = null;

  c_table_scene_no = [
     0, 1, 2, 3,     4, 5, 6, 7,     4, 5, 6, 7,     8, 9,10,11,     8, 9,10,11,
    12,13,14,15,    16,17,18,19,20,21,    22,22,22,22,22,
    23,24,24,25,25,    26,27, 28,28,22
  ];

  constructor()
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;
  }

  function init()
  {
    local _motion_path = conv_path("motion/title_rewind_dialog.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
  }

  function exec()
  {
    m_motion = Motion(m_layer);
    m_motion.chara = "ac_challenge_start";
    m_motion.play("stand", 0);
    m_motion.visible = true;
//モーションのレイヤー構築
    m_motion.progress(1);

    local _control = ::g_emu_task.getStandaloneControl();

    m_motion.setVariable("ac_scene_no",c_table_scene_no[_control.m_acChallengeIdx]);

    local _table = [ [
      0,1,2,3, 4,5,6,7, 8,9,10,11, 8,9,10,11, 4,5,6,7,
      12,13,14,15, 16,17,18,19,20,21,  22,22,22,22,22,
      23,24,25,25,24,26,27,  28, 28,  22
    ], [
      4,5,6,7, 8,9,10,11,0,1,2,3,0,1,2,3, 8,9,10,11,
      12,13,14,15, 16,17,18,19,20,21,  22,22,22,22,22,
      24,25,23,23,25,26,27,  28, 28,  22
    ], [
      8,9,10,11, 0,1,2,3, 4,5,6,7, 4,5,6,7, 0,1,2,3,
      12,13,14,15, 16,17,18,19,20,21,  22,22,22,22,22,
      25,23,24,24,23,26,27,  28, 28,  22
    ] ];
    m_motion.setVariable("ac_challenge_area", _table[_control.m_acChallengeFighterType][_control.m_acChallengeIdx]);

//    m_motion.setVariable("level_no", _control.m_acChallengeDifficulty + 1);
    m_motion.setVariable("player_type", _control.m_acChallengeFighterType);

    local _retry_remain = _control.m_acChallengeOsaraiRemainNumber;
    local _motion = m_motion.getLayerMotion("retry_count_0");
    if (_motion) _motion.setVariable("counter_num",_retry_remain % 10)
    _motion = m_motion.getLayerMotion("retry_count_1");
    if (_motion) _motion.setVariable("counter_num",(_retry_remain / 10) % 10)

    // 新規ジングル演奏 ACチャレ
    _control.playSeReady();
    wait();

//3秒間待ってやる、といいつつ1.5秒
    for (local i = 0;i < 90;i++ ) {
//READY中、メータ表示を逆にしました
      m_motion.setVariable("start_timer", i * 2 + 1);
      wait();
    }

    m_motion.visible = false;
  }
};

class DialogOsaraiStart {
  m_layer = null;
  m_motion = null;

  c_point_digit_num = 6;

  constructor()
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;
  }

  function init()
  {
    local _motion_path = conv_path("motion/title_rewind_dialog.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
  }

  function exec()
  {
    m_motion = Motion(m_layer);
    m_motion.chara = "kizuna_start";
    m_motion.play("stand", 0);
    m_motion.visible = true;
    m_motion.progress(1);

    local _control = ::g_emu_task.getStandaloneControl();
    local _stateNum = _control.getNowOsaraiNumber()
    local _area = _control.osaraiGuiGetAreaNum(_stateNum);

// エリア番号（仮称）
    m_motion.setVariable("kizuna_area",_control.osaraiGuiGetAreaAreaNo(_stateNum));
    m_motion.setVariable("stage_no",_control.osaraiGuiGetAreaStageNo(_stateNum));

// 自機タイプ & カラー4色ずつ
    m_motion.setVariable("player_type",_control.osaraiGuiGetFighterTypeAndColor(_stateNum));

// PLAY SIDE
    m_motion.setVariable("play_side",_control.osaraiGuiGetPlaySide(_stateNum));

    local _disp_num = _control.osaraiGuiGetKizunaDispNum(_stateNum) + 1;
    local _motion = m_motion.getLayerMotion("kakera_no_0");
    if (_motion) _motion.setVariable("kakera_no",_disp_num % 10)
    _motion = m_motion.getLayerMotion("kakera_no_1");
    if (_motion) _motion.setVariable("kakera_no",(_disp_num / 10) % 10)


    local _grade = _control.osaraiGuiGetClearGrade(_stateNum);


    if (_grade == ITEM_DROP_RANK_GOLD) {
      m_motion.setVariable("award_disp",2);
    } else if (_grade == ITEM_DROP_RANK_SILVER) {
      m_motion.setVariable("award_disp",1);

      local _point_gold = _control.osaraiGuiGetProcureKizunaPointGold(_stateNum,_grade);
      _set_point("kizuna_point_gold", _point_gold);
    } else {
      m_motion.setVariable("award_disp",0);

      local _point_gold = _control.osaraiGuiGetProcureKizunaPointGold(_stateNum,_grade);
      local _point_silver = _control.osaraiGuiGetProcureKizunaPointSilver(_stateNum,_grade);
      _set_point("kizuna_point_gold", _point_gold);
      _set_point("kizuna_point_silver", _point_silver);
    }

    local _retry_remain = _control.m_acChallengeOsaraiRemainNumber;
    local _motion = m_motion.getLayerMotion("retry_count_0");
    if (_motion) _motion.setVariable("counter_num",_retry_remain % 10)
    _motion = m_motion.getLayerMotion("retry_count_1");
    if (_motion) _motion.setVariable("counter_num",(_retry_remain / 10) % 10)

    // 新規ジングル演奏 ACおさらい
    _control.playSeReady();
    wait();

//3秒間待ってやる、といいつつ1.5秒
    for (local i = 0;i < 90;i++ ) {
//READY中、メータ表示を逆にしました
      m_motion.setVariable("start_timer", i * 2 + 1);
      wait();
    }

    m_motion.visible = false;
  }

  function _set_point(_layer,_point) {
    local _motion = m_motion.getLayerMotion(_layer);
    if (_motion) {
      local _array = ::g_emu_task.splitNumArrayColor2(_point, c_point_digit_num);
      for (local i=0;i < c_point_digit_num;i++) {
        local _mot = _motion.getLayerMotion(format("kizuna_point_%1d",i));
        if(_mot) _mot.setVariable("detail_num", _array[i]);
      }
    }
  }
};

class DialogRewindBase {
  m_layer = null;
  m_motion = null;

  c_layer_retry_0 = "ac_retry_count_num0"
  c_layer_retry_1 = "ac_retry_count_num1"

  constructor() {}

  function init(_title)
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;

    local _motion_path = conv_path("motion/title_rewind_dialog.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録

    _create_motion(_title);

    local _control = ::g_emu_task.getStandaloneControl();
    local _retry_remain = _control.m_acChallengeOsaraiRemainNumber;
    if (_title != 1) _retry_remain--;

    local _motion = m_motion.getLayerMotion(c_layer_retry_0);
    if (_motion) _motion.setVariable("counter_num",_retry_remain % 10)
    _motion = m_motion.getLayerMotion(c_layer_retry_1);
    if (_motion) _motion.setVariable("counter_num",(_retry_remain / 10) % 10)

    local _clear = _control.m_dynamicTrainingQualify - _control.m_dynamicTraining1ClearCount;
    _motion = m_motion.getLayerMotion("training_count");
    if (_motion) _motion.setVariable("counter_num", _clear)

    if (_clear <= 1) m_motion.setVariable("next_playable", 1);
  }

  function rewindStart()
  {
    m_motion.setVariable("rewind_status", 1);
    m_motion.setVariable("rewind_timer", 0);
  }

  function rewindCount(_count)
  {
    m_motion.setVariable("rewind_timer", _count);
  }

  function rewindEnd(_count)
  {
    m_motion.setVariable("rewind_status", 2);
    m_motion.setVariable("rewind_timer", _count);
  }

  function _create_motion(_title) {}
};

class DialogACChallengeRewind extends DialogRewindBase {

  c_layer_retry_0 = "ac_retry_count_num0"
  c_layer_retry_1 = "ac_retry_count_num1"

  function _create_motion(_title)
  {
    m_motion = Motion(m_layer);
    m_motion.chara = "ac_rewind_dialog";
    m_motion.play(_title == 1 ? "ac_rewind_set" : "stand", 0);
//    m_motion.setVariable("rewind_status", 0);
//すぐにREWIND表示されないので、先に表示開始しておきます
    m_motion.setVariable("rewind_status", 1);
    m_motion.setVariable("rewind_timer", 0);
    m_motion.setVariable("rewind_title", _title);
    m_motion.setVariable("rewind_window", 0);
    m_motion.visible = true;
    m_motion.progress(1);
  }
}

class DialogOsaraiRewind extends DialogRewindBase {

  c_layer_retry_0 = "kizuna_retry_count_num0"
  c_layer_retry_1 = "kizuna_retry_count_num1"

  function _create_motion(_title)
  {
    m_motion = Motion(m_layer);
    m_motion.chara = "kizuna_rewind_dialog";
    m_motion.play("stand", 0);
//    m_motion.setVariable("rewind_status", 0);
//すぐにREWIND表示されないので、先に表示開始しておきます
    m_motion.setVariable("rewind_status", 1);
    m_motion.setVariable("rewind_timer", 0);
    m_motion.visible = true;
    m_motion.progress(1);

    local _control = ::g_emu_task.getStandaloneControl();
    local _stateNum = _control.getNowOsaraiNumber()
    local _area = _control.osaraiGuiGetAreaNum(_stateNum);

// エリア番号（仮称）
    m_motion.setVariable("kizuna_area",_control.osaraiGuiGetAreaAreaNo(_stateNum));
    m_motion.setVariable("stage_no",_control.osaraiGuiGetAreaStageNo(_stateNum));

// 自機タイプ & カラー4色ずつ
    m_motion.setVariable("player_type",_control.osaraiGuiGetFighterTypeAndColor(_stateNum));
// PLAY SIDE
    m_motion.setVariable("play_side",_control.osaraiGuiGetPlaySide(_stateNum));
// クリアグレード
    m_motion.setVariable("play_grade",_control.osaraiGuiGetClearGrade(_stateNum));

    local _disp_num = _control.osaraiGuiGetKizunaDispNum(_stateNum) + 1;
    local _motion = m_motion.getLayerMotion("rewind_kakera_no_0");
    if (_motion) _motion.setVariable("kakera_no",_disp_num % 10)
    _motion = m_motion.getLayerMotion("rewind_kakera_no_1");
    if (_motion) _motion.setVariable("kakera_no",(_disp_num / 10) % 10)
  }
}


class ModeFailMenuBase {
  m_layer = null;
  m_motion = null;

  c_text = 0;

  constructor()
  {
    // レイヤを作成
    m_layer = ScaledLayer(util_get_menu_layerFolder());
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;

    local _motion_path = conv_path("motion/title_rewind_dialog.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource(::g_common_ui_rsc);

    m_motion = Motion(m_layer);
    m_motion.chara = "failed_dialog";
    m_motion.play("stand", 0);
    m_motion.setVariable("menu_text", c_text);
    m_motion.visible = true;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function exec() {
    while (true) {
      if (::g_input.keyPressed(KEY.A)) break;
      wait();
    }
    m_motion = null;

    local _ret = _exec_menu();
    return { game_exit = 0, cold_reset = (_ret == 3) ? true : false};
  }

  function _exec_menu() {return 0;}
}

class ModeChallengeFailMenu extends ModeFailMenuBase {
  c_text = 1;

  function _exec_menu() {
    ::util_load_script( conv_path("script/title_mode_challenge_menu.nut") );
    return mode_challenge_menu();// 1 start 2 別モードへ 3 coldリセット
  }
}

class ModeOsaraiFailMenu extends ModeFailMenuBase {
  c_text = 0;

  function _exec_menu() {
    ::util_load_script( conv_path("script/title_mode_osarai_menu.nut") );
    return mode_osarai_menu();// 1 start 2 別モードへ 3 coldリセット
  }
}



// リリース時キャッシュするリソース
s_rsc_cache_title_motion <- ResourceCache();

