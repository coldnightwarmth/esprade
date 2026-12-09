//----------------------------------------------------------------------
// ダイアログ
//----------------------------------------------------------------------


const DIALOG_MESSAGE_2P_NO_RANKING = 0;
const DIALOG_MESSAGE_ONTINUE_NO_RANKING = 1;
const DIALOG_MESSAGE_PAUSE_MENU_RESET = 2;
const DIALOG_MESSAGE_PAUSE_MENU_QUICK_SAVE = 3;
const DIALOG_MESSAGE_PAUSE_MENU_QUICK_LOAD = 4;
const DIALOG_MESSAGE_SETTING_RESET = 5;
const DIALOG_MESSAGE_SETTING_CONTROLLER = 6;
const DIALOG_MESSAGE_BGM_RESET = 7;

const DIALOG_NORMAL_REPLAY_FULL = 8;
const DIALOG_NORMAL_REPLAY_NOTSAVE = 9;
const DIALOG_NORMAL_REPLAY_DELETE = 10;
const DIALOG_NORMAL_REPLAY_OVERWRITE = 11;
const DIALOG_NORMAL_REPLAY_END = 12;
const DIALOG_NORMAL_REPLAY_THEATER = 13;
const DIALOG_NORMAL_REPLAY_RANKING = 14;

const DIALOG_NORMAL_SETTING_RESET = 15;

//XONEのタイトルに戻る用、予約しておきます
const DIALOG_NORMAL_RETURN_TO_TITLE = 16;

//const MOTION_DIALOG_BUTTON_STATE = 5;
//const MOTION_DIALOG_STAY_PUSH_TIME = 90;
const MOTION_DIALOG_BUTTON_STATE = 4;
const MOTION_DIALOG_STAY_PUSH_TIME = 60;


//結果を表示するダイアログ

const DIALOG_NORMAL_INFO_ALL_REPLAY_CANNOT_LOCK = 0;
//const DIALOG_NORMAL_INFO_ALL_REPLAY_CANNOT_LOCK = 1;
const DIALOG_NORMAL_INFO_REPLAY_LOCK_OVERWRITE = 2;
//const DIALOG_NORMAL_INFO_REPLAY_LOCK_OVERWRITE = 3;
const DIALOG_NORMAL_INFO_REPLAY_LOCK_DELETE = 4;
//const DIALOG_NORMAL_INFO_REPLAY_LOCK_DELETE = 5;
const DIALOG_NORMAL_INFO_SIGNOUT = 6;
const DIALOG_NORMAL_INFO_SYSTEM_SAVEDATA_BROKEN = 7;
const DIALOG_NORMAL_INFO_STATE_SAVEDATA_BROKEN = 8;
const DIALOG_NORMAL_INFO_REPLAY_SAVEDATA_BROKEN = 9;

const DIALOG_NORMAL_INFO_NETWORK_ERROR = 12;

const DIALOG_NORMAL_INFO_2PPLAY_START = 13;
//const DIALOG_NORMAL_INFO_2PPLAY_START = 14;
const DIALOG_NORMAL_INFO_CONTINUE = 15;
//const DIALOG_NORMAL_INFO_CONTINUE = 16;
const DIALOG_NORMAL_INFO_2PONLY_START = 17;
//const DIALOG_NORMAL_INFO_2PONLY_START = 18;

const DIALOG_NORMAL_INFO_CREDIT_03 = 20;
const DIALOG_NORMAL_INFO_CREDIT_04 = 21;
const DIALOG_NORMAL_INFO_CREDIT_05 = 22;
const DIALOG_NORMAL_INFO_CREDIT_06 = 23;
const DIALOG_NORMAL_INFO_CREDIT_07 = 24;
const DIALOG_NORMAL_INFO_CREDIT_08 = 25;
const DIALOG_NORMAL_INFO_CREDIT_09 = 26;
const DIALOG_NORMAL_INFO_CREDIT_99 = 27;

const DIALOG_NORMAL_INFO_REPLAY_FULL = 28;
const DIALOG_NORMAL_INFO_REPLAY_ALL_LOCKED = 29;
const DIALOG_NORMAL_INFO_STATE_VERSION_DIFFERENT = 30;
const DIALOG_NORMAL_INFO_CONTROLLER_ASIGN = 31;
const DIALOG_NORMAL_INFO_CONTROLLER_RESET = 32;

const DIALOG_NORMAL_INFO_CONTROLLER_NOT_ASIGN = 33;

const DIALOG_NORMAL_INFO_OSARAI_SAVEDATA_BROKEN = 34;
const DIALOG_NORMAL_INFO_RANKING_ACCESS_TIMES_OVER = 35;


const DIALOG_NORMAL_INFO_ALICE_UNLOCKED = 37;

const DIALOG_NORMAL_INFO_NUM = 38;

//dialog_big
const DIALOG_BIG_SUPER_EASY = 0;
const DIALOG_BIG_FEVER = 1;
const DIALOG_BIG_NUM = 2;


MOTION_DIALOG_NORMAL_INFO_LAYOUT <- [
1,1, 1,0,1,0, 1, 1,1,1,
0,0, 1

//チェックボックス必要
0,0,0,0,0,0,

// 空白
0,

//クレジット増加
1,1,1,1,1,1,1,1,

// リプレイ関係
1,1,

// ステートバージョン違い
1,

// コントローラアサインエラー
1,1

//ケツイ、おさらい、コントローラ未アサイン
1,

1,1,//おさらいセーブデータ、NXネットワークオーバータイム

//今後増えた場合の保険DIALOG_NORMAL_INFO_NUMで閉じられているっぽい
1,1,1,1,1,1,1,1
];

const DIALOG_INFO_SAVEDATA_CREATING = 0;
const DIALOG_INFO_SAVEDATA_SAVE = 1;
const DIALOG_INFO_REPLAYDATA_SAVE = 2;
const DIALOG_INFO_LEADERBOARD_DOWNLOAD_FAILURE = 3;
const DIALOG_INFO_LEADERBOARD_UPLOAD = 4;
const DIALOG_INFO_LEADERBOARD_REPLAYDATA_UPLOAD = 5;
const DIALOG_INFO_LEADERBOARD_UPLOAD_FAILURE = 6;
const DIALOG_INFO_LEADERBOARD_REPLAYDATA_DOWNLOAD = 7;

const DIALOG_INFO_CREDIT_ADDED_3 = 8;
const DIALOG_INFO_CREDIT_ADDED_4 = 9;
const DIALOG_INFO_CREDIT_ADDED_5 = 10;
const DIALOG_INFO_CREDIT_ADDED_6 = 11;
const DIALOG_INFO_CREDIT_ADDED_7 = 12;
const DIALOG_INFO_CREDIT_ADDED_8 = 13;
const DIALOG_INFO_CREDIT_ADDED_9 = 14;
const DIALOG_INFO_CREDIT_ADDED_INFINITY = 15;

const DIALOG_INFO_DETAILS_NOT_EXIST = 16;
const DIALOG_INFO_REPLAYDATA_DELETE = 17;
const DIALOG_INFO_STATEDATA_SAVE = 18;
const DIALOG_INFO_REPLAYDATA_LOAD = 19;
const DIALOG_INFO_LOCALRANKING_DEL = 20;

const DIALOG_INFO_KETSUI_STATEDATA_SAVE = 21;

const DIALOG_INFO_CAUTION_YES = 0;
const DIALOG_INFO_CAUTION_NO = 1;



// リリース時キャッシュするリソース
s_rsc_motion_dialog <- ResourceCache();

class MotionDialogBase
{
  m_layer = null;
  m_motion = null;
  m_input = null;

  constructor( _layerFolder = null,_input = null) 
  {
    // レイヤを作成
//    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );
    _create_layer( _layerFolder ? _layerFolder : util_get_session_dialog_layerFolder() );

    m_input = _input ? _input : ::g_input;
  }
  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (m_layer) return;
    // レイヤを作成
    m_layer = ScaledLayer(_menu_layerFolder);
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;
// プライオリティを極小にして絶対手前に表示されるようにする。
    m_layer.priority = PRIORITY_NOTIFY_DIALOG_LAYER;
  }

  function init() 
  {
    local _motion_path = conv_path("motion/title_ui_dialog.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録
  }

  function system_wait()
  {
    if (m_motion) ::util_update_button_motion(m_motion);
    wait();
  }
};


function motion_dialog_confirm(_message_no) 
{
  local _dialog = MotionDialogConfirm();
  _dialog.init(_message_no);
  local _ret = _dialog.exec();

// 押されているボタンがゲームに反映されないようにする
  if (::g_emu_task) for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
    ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
  }

  return _ret;
}

class MotionDialogConfirm extends MotionDialogBase
{
  m_staypush = null;
  m_se_play = null;

  constructor()
  {
    ::MotionDialogBase.constructor();
  }

  function init(_message_no) 
  {
    ::MotionDialogBase.init();

    m_motion = Motion(m_layer);
    m_motion.visible = true;
    m_motion.chara = "dialog_nomal";
    m_motion.play("stand", 0);
    m_motion.setVariable("dialog_text",_message_no);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }
    m_motion.progress(1);//モーションレイヤーの取得に必要

    if (2 <= _message_no && _message_no <= 5 || _message_no == 7 || _message_no == 10 || _message_no == 11)
      m_staypush = true;
    else
      m_staypush = false;

    m_se_play = true;

    if (_message_no == 6) m_se_play = false;
  }

  function exec() 
  {
    system_wait();//いきなり決定しないため

    local _ret = false;
    while(1) {
      if (m_input.keyPressed(KEY.A)) {
        if (!m_staypush) {
// SE再生
          if (m_se_play) ::g_menu_sound.on_decide();
          _ret = true;
          break;
        }

// SE再生
        ::g_menu_sound.on_long_press();

        m_motion.setVariable("state",MOTION_DIALOG_BUTTON_STATE);
        local _count = 0;
        while (_count++ < MOTION_DIALOG_STAY_PUSH_TIME && ::g_input.key(KEY.A)) system_wait();
        if (_count >= MOTION_DIALOG_STAY_PUSH_TIME) {

//音を止めます
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
// SE再生
          ::g_menu_sound.on_decide();
          _ret = true;
          break;
        } else {
          m_motion.setVariable("state",0);
//音を止めます
          ::g_menu_sound._stop_se(SE_ID_TABLE.LONG_PRESS);
        }
      } else if (m_input.keyPressed(KEY.B)) {
// SE再生
        ::g_menu_sound.on_back();
        system_wait();
        _ret = false;
        break;
      }
// 1フレーム休む
      system_wait();
    }
    return _ret;
  }
}


function motion_dialog_normal(_message_no,_layout = null,_title_control = null) 
{
  local _dialog = MotionDialogNormal();
  _dialog.init(_message_no,_layout);
  local _ret = _dialog.exec();

// 押されているボタンがゲームに反映されないようにする
  if (::g_emu_task) for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
    ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
  }

  return _ret;
}

function motion_dialog_big(_message_no,_mahou = null)
{
  local _dialog = MotionDialogNormal();
  _dialog.init(_message_no,0,true,_mahou);
  return _dialog.exec();
}

class MotionDialogNormal extends MotionDialogBase
{
  m_no = null;
  m_layout = null;

  m_mahou = null;

  constructor()
  {
    ::MotionDialogBase.constructor();
  }

  function init(_message_no,_layout,_big = false,_mahou = null)
  {
    m_no = _message_no;
    if (m_no < 0 || DIALOG_NORMAL_INFO_NUM <= m_no) m_no = 0;

    ::MotionDialogBase.init();

    m_motion = Motion(m_layer);
    m_motion.visible = true;
    if (_big) {
      m_motion.chara = "dialog_big";

      m_mahou = _mahou;
      if (m_mahou == true && m_no == DIALOG_BIG_SUPER_EASY) m_motion.setVariable("yajirushi",3);
    } else {
      m_motion.chara = "dialog_nomal_info";
    }

    m_motion.play("state", 0);
    m_motion.setVariable("dialog_text",m_no);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    if (DIALOG_NORMAL_INFO_SYSTEM_SAVEDATA_BROKEN == m_no ||
        DIALOG_NORMAL_INFO_STATE_SAVEDATA_BROKEN == m_no ||
        DIALOG_NORMAL_INFO_OSARAI_SAVEDATA_BROKEN == m_no ||
        DIALOG_NORMAL_INFO_REPLAY_SAVEDATA_BROKEN == m_no)
// プライオリティを極小にして絶対手前に表示されるようにする。
      m_layer.priority = PRIORITY_WIPE_LAYER + 1;

    if (_layout == null)
      m_layout = MOTION_DIALOG_NORMAL_INFO_LAYOUT[m_no];
    else
      m_layout = _layout;
    m_motion.setVariable("layout",m_layout);

//printf("MotionDialogNormal init layout = %d\n",m_layout);
  }

  function exec() 
  {
    local _ret = 0;
    system_wait();
    while(1) {
      if (m_input.keyPressed(KEY.A)) {
// SE再生
        ::g_menu_sound.on_decide();
        break;
      }

      if (m_layout == 0) {
        if (m_input.keyPressed(KEY.Y)) {
// SE再生
          ::g_menu_sound.on_decide();
          _ret = (1-_ret);
          m_motion.setVariable("checkbox",_ret);
        }
      }

      if (m_mahou) {
        if (m_input.keyPressed(KEY.RIGHT)) {
          if (m_no == 1 || m_no == 2) {
            m_no++;
            m_motion.setVariable("dialog_text",m_no);
            m_motion.setVariable("yajirushi",m_no - 1);
          }
        } else if (m_input.keyPressed(KEY.LEFT)) {
          if (m_no == 2 || m_no == 3) {
            m_no--;
            m_motion.setVariable("dialog_text",m_no);
            m_motion.setVariable("yajirushi",m_no - 1);
          }
        }
      }

// 1フレーム休む
      system_wait();
    }
    return _ret;
  }
}


function motion_dialog_info(_message_no) 
{
  local _dialog = MotionDialogInfo();
  _dialog.init(_message_no,(_message_no <= 2) ? 0 : 1 );
}

class MotionDialogInfo extends MotionDialogBase
{
  constructor()
  {
    ::MotionDialogBase.constructor();
  }

  function init(_message_no,_keikoku) 
  {
    ::MotionDialogBase.init();

    m_motion = Motion(m_layer);
    m_motion.visible = true;
    m_motion.chara = "dialog_info";
    m_motion.play("state", 0);
    m_motion.setVariable("dialog_text",_message_no);
    m_motion.setVariable("keikoku",_keikoku);
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }
  }

  function direct_open() {
    m_motion.setVariable("state",1);
  }

  function open() {
    m_motion.setVariable("state",0);
    while (m_motion.animating) system_wait();
  }

  function close() {
    m_motion.setVariable("state",2);
    while (m_motion.animating) system_wait();
  }
}


// --
class DialogRestart {
  m_layer = null;
  m_motion = null;

  constructor( _layerFolder = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );
    init();
  }
  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (m_layer) return;
    // レイヤを作成
    m_layer = ScaledLayer(_menu_layerFolder);
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;
  }

  function init()
  {
    local _motion_path = conv_path("motion/ui_restart.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録
//    m_layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    m_motion = Motion(m_layer);
    m_motion.chara = "qr_button";
    m_motion.play("qr_button_01", 0);
    m_motion.setVariable("state",0);
    m_motion.setPriority(2000);
    m_motion.visible = false;
  }

  function set_button(_b)
  {
    if (_b == 0) {
//printf("restart set_button off\n");
      m_motion.chara = "qr_button";
      m_motion.play("qr_button_01", 0);
      m_motion.setVariable("state",0);
      m_motion.visible = false;
      return;
    }

    local _table = [KEY.A , KEY.B  , KEY.X  , KEY.Y , KEY.R, KEY.R2, KEY.L , KEY.L2 , KEY.R3 , KEY.L3 ];
    local _v = null;
    foreach(_i , _a in _table) {
      if (_b == _a) _v = _i+1;
    }
    if (_v) {
//printf("restart set_button on\n");
      m_motion.chara = "qr_button";
      m_motion.play(format("qr_button_%02d",_v), 0);
      m_motion.setVariable("state",2);
      m_motion.visible = true;
    }
  }

  function update_nx_button(_player) {
    if (System.getSpec() != "nx") return;
    if (m_motion) m_motion.setVariable("controller_type", ::util_nx_get_button_osusowake(_player) ? 1 : 0);
  }
};

// --
class DialogPauseReady {
  m_layer = null;
  m_motion = null;

  constructor( _layerFolder = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );
    init();
  }
  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (m_layer) return;
    // レイヤを作成
    m_layer = ScaledLayer(_menu_layerFolder);
    m_layer.smoothing = true; // レイヤスムージング
    m_layer.visible = true;
  }

  function init()
  {
    local _motion_path = conv_path("motion/pause_ready.psb");
    s_rsc_motion_dialog.init(_motion_path);
    m_layer.registerMotionResource( s_rsc_motion_dialog.get(_motion_path) ); // レイヤにモーションリソースを登録

    m_motion = Motion(m_layer);
    m_motion.chara = "pause_ready";
    m_motion.play("stand", 0);
    m_motion.visible = false;
  }

  function exec()
  {
    m_motion.chara = "pause_ready";
    m_motion.play("stand", 0);
    m_motion.visible = true;

    wait(90);

    m_motion.visible = false;
  }
};

