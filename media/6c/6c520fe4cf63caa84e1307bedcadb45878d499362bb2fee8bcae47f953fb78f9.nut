//----------------------------------------------------------------------
// いろりの部屋
//----------------------------------------------------------------------


enum ROOM_TOP_MENU {
  SORTIE = 0,
  FURNITURE = 1,
  ACCESSORY = 2,
  PET = 3,
  LOOTBOX = 4,
  ETC = 5,
  NUM = 6,
};

enum ROOM_TAB {
  FRAME = 0,
  WALL = 1,
  WALL_FRONT = 2,
  WALL_SIDE = 3,
  FLOOR = 4,
  FLOOR_TYPE = 5,
  FURNITURE = 6,
  CEILLING = 7,
  NUM = 8,
};

enum ACC_TAB {
  GLASS = 0,
  HAT = 1,
  BREAST = 2,
  ARM = 3,
  FOOT = 4,
  NUM = 5,
};

enum MAKEOVER_MODE {
  EXIT = 0,
  SET = 1,
  MOVE = 2,
  EMOTE_MOVE = 3,
};

enum DIALOG {
  CHARA_RELEASE = 0,
  GOTO_NEW_ROOM = 1,
  PET_SET = 2,
  FIRST_MOVIE = 3,
  YES = 1,
  NO = 0,
};


function mode_room( _mission_after = false)
{
  local _emu_pause = ::g_emu_task.pause;
  ::g_emu_task.pause = true;
  local _emu_visible = ::g_emu_task.visible;
  ::g_emu_task.visible = false;

  ::g_menu_sound.setup_bgm("bgm_esprade_room");
  while (!::g_menu_sound.is_bgm_setuped()) wait(0);
  ::g_menu_sound.play_bgm();
  ::g_emu_task.getStandaloneControl().playVoiceScene_roomChangeAfter();  // ボイス

  local menu = ModeRoom(_mission_after);
  menu.init();
  local _ret = menu.exec();

//出撃ではセーブしない
  if (_ret != MENU_RESULT.START) {
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_HISTORY);
    if (::g_systemdata.IsRequestedAutosave()) ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
  }

  ::g_menu_sound.stop_bgm_all();

  ::g_emu_task.visible = _emu_visible;
  ::g_emu_task.pause = _emu_pause;

  return _ret;
}

// --
class ModeRoom {
  m_control = null;

  m_loop_result = null;
  m_loop_exit = null;


  m_layer_bg = null;
  m_layer_emote = null;

  m_layer_fg = null;
  m_layer_emote2 = null;

  m_layer_ranking_bg = null;
  m_layer_ranking_fg = null;

  m_inputHub = null;
  m_input = null;
  m_repeat_setter = null;

  m_config = null;

  m_motion = null;
  m_motion_fg = null;
  m_motion_view_mode = null;

  m_id_table = null;

  m_emote_pose = null;
  m_cursor_x = null;
  m_cursor_y = null;
  m_viewercount = null;

  m_emoteObject = null;

  m_emote_x = null;
  m_emote_y = null;
  m_emote_x_diff = null;

  c_emote_pose_num = 6;

  m_emote = null;

  m_emote_up = null;

  m_data = null;
  m_data_set = null;
  c_m_data_emote = 99;

//家具のサイズデータ
  c_size = [[1,1],
    [2,1],[1,1],[2,1],[2,1],     [2,1],[2,1],[1,1],[1,1],    [1,1],[1,1],[1,1],[1,1],    [1,1],[1,1],[3,2],[1,1],
    [1,1],[1,1],[2,1],[1,1],    [1,1],[1,1],[1,1],[1,1],    [1,1],[1,1],[2,1],[1,1],    [2,1],[1,1],[2,1],[2,1],
    [1,1],[1,1],[1,1],[3,1],   [2,1],[1,1],[1,1],[1,1],    [2,1],[2,1],[2,1],[2,1],    [1,1],[1,1],[1,1],[1,1],
//48
[2,1],[2,1],[2,1],[1,1],[1,1],[1,1],[4,1],[2,1],[1,1],[1,1],[3,2],[1,1], [1,1],[1,1],[3,2],[1,1],

[2,1],[1,1],[1,1],[2,1],
[1,1],[1,1],
//70
[2,2],
//71

[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],
[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],
[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],
[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],
[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],[1,1],
  ];

  m_hat = 0;
  c_hat_num = 14;

  c_acc_num = 9;
  c_acc_variable_new = ["acc_glasses","acc_hat","acc_breast", "acc_armr","acc_leg" ,
                        "acc_ear","acc_head","acc_hatsp","acc_waist"];

  m_menu_cursor = null;

  m_chara_select_num = null;
  m_motion_chara_select = null;
  m_cursor_chara_select = null;
  m_first_chara_select = null;

  m_motion_make_over = null;
  m_motion_make_over_fg = null;
  m_make_over_tab = null;
  m_make_over_cursor_x = null;
  m_make_over_cursor_y = null;
  c_make_over_icon_width = 4;
  c_make_over_icon_height = 5;
  m_make_over_scroll = null;

  m_room = null;

//各要素の種類、空白を含むものは+1されています
  c_make_over_icon_num = [HS_ROOM_ITEM_NUM_1,HS_ROOM_ITEM_NUM_2  ,HS_ROOM_ITEM_NUM_3+1,HS_ROOM_ITEM_NUM_4+1,
                          HS_ROOM_ITEM_NUM_5,HS_ROOM_ITEM_NUM_6+1,HS_ROOM_ITEM_NUM_7  ,HS_ROOM_ITEM_NUM_8+1];
  c_table_exist_clear  = [0,0,1,1,0,1, 0,1];

  c_make_over_scroll_max = [0,0,0,0,0,0,13,0];
//48 / 4 - 5 = 7 // 70 / 4 - 5 = 13

  m_motion_mission = null;
  m_cursor_mission_cat = null;
  c_mission_category = HS_ROOM_MISSION_CAT_NUM;
  m_cursor_mission = null;
  c_mission_cursor_anime_frame = 10;

  m_mission_scroll = null;
  m_cursor_support = null;
  c_cursor_support_max = 3;
  c_mission_cursor_support_anime_frame = 10;

  c_mission_scroll_max = [0,18,0,0,0];
  c_mission_offset = [ROOM_MISSION_NOVICE_01,ROOM_MISSION_STORY_01,ROOM_MISSION_SCORE_01,ROOM_MISSION_ARRANGE_01,ROOM_MISSION_CHALLENGE_01];  // STORYの次はSCOREとなります。また、TECHは廃止しました（CHALLENGEに吸収されました）
//  c_mission_num = [10,28,5,8,4];
  c_mission_height = 10;


  c_furniture_pet_kind = [0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,3,2,1, 4,4,0,0,0, 0,0,0,0,0,
    0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0];

  m_mission_after = null;

  constructor(_mission_after)
  {
    m_mission_after = _mission_after;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    // レイヤを作成
    m_layer_bg = ScaledLayer(util_get_menu_layerFolder());
    m_layer_bg.smoothing = true; // レイヤスムージング
    m_layer_bg.visible = true;
    m_layer_bg.priority = -10;

    // レイヤを作成
    m_layer_emote = ScaledLayer(util_get_menu_layerFolder());
    m_layer_emote.smoothing = true; // レイヤスムージング
//レイヤーでスケーリングしても変わらない
    m_layer_emote.visible = true;
    m_layer_emote.priority = -9;

    // レイヤを作成
    m_layer_fg = ScaledLayer(util_get_menu_layerFolder());
    m_layer_fg.smoothing = true; // レイヤスムージング
    m_layer_fg.visible = true;
    m_layer_fg.priority = -8;

    // レイヤを作成
    m_layer_emote2 = ScaledLayer(util_get_menu_layerFolder());
    m_layer_emote2.smoothing = true; // レイヤスムージング
//レイヤーでスケーリングしても変わらない
    m_layer_emote2.visible = true;
    m_layer_emote2.priority = -7;


    // レイヤを作成
    m_layer_ranking_bg = ScaledLayer(util_get_menu_layerFolder());
    m_layer_ranking_bg.smoothing = true; // レイヤスムージング
    m_layer_ranking_bg.visible = true;
    m_layer_ranking_bg.priority = -5;

    // レイヤを作成
    m_layer_ranking_fg = ScaledLayer(util_get_menu_layerFolder());
    m_layer_ranking_fg.smoothing = true; // レイヤスムージング
    m_layer_ranking_fg.visible = true;
    m_layer_ranking_fg.priority = -3;

    m_inputHub = InputHubDM();
    m_inputHub.buttonBehavior = true;  // 決定ボタン自動入れ替え：ON
    m_inputHub.setDirectionMerge(DirectionMergeFlag.ALL); // 方向入力マージ：ON
    m_input = m_inputHub.totalInput(); // Hub内の全てのInputをいっぺんに扱う、特殊なInput
    m_repeat_setter = m_input.createKeyRepeatSetter( KEY.DIRECTION, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);

    m_id_table = [];

    m_emote_pose = 0;
    m_cursor_x = 0;
    m_cursor_y = 0;
    m_viewercount = 0;

    m_emote_x = 4;
    m_emote_y = 2;
    m_emote_x_diff = 0;

    if (m_control.roomGuiGetAliceOpened() >= 8) {
      m_chara_select_num = 4;
    } else {
      m_chara_select_num = 3;
    }

    if (m_control.roomGuiGetChara() == 0) {
      m_cursor_chara_select = 2;//初期いろり
      m_first_chara_select = true;

//初期家具
      m_control.roomGuiSetItemLevel( HS_ROOM_ITEM_LEVEL_1, 1);
      m_control.roomGuiSetItemLevel( HS_ROOM_ITEM_LEVEL_2, 1);
      m_control.roomGuiSetItemLevel( HS_ROOM_ITEM_LEVEL_5, 1);

//初期ペット
      m_control.roomGuiIncPetPossession( ROOM_PET.DOG, 0);
      m_control.roomGuiIncPetPossession( ROOM_PET.CAT, 0);
      m_control.roomGuiIncPetPossession( ROOM_PET.BIRD, 0);
      m_control.roomGuiIncPetPossession( ROOM_PET.HAM, 0);

      for (local _chara = 0;_chara < ESPRADE_CHARA_NUM;_chara++) {
        m_control.roomGuiSetCharaPetType(_chara, ROOM_PET.DOG , 1);//初期ペットのセット
        m_control.roomGuiSetCharaPetType(_chara, ROOM_PET.CAT , 1);//初期ペットのセット
        m_control.roomGuiSetCharaPetType(_chara, ROOM_PET.BIRD, 1);//初期ペットのセット
        m_control.roomGuiSetCharaPetType(_chara, ROOM_PET.HAM , 1);//初期ペットのセット
      }
    } else {
      m_cursor_chara_select = m_control.roomGuiGetChara() - 1;
      m_first_chara_select = false;
    }

    local _emote_coord = m_control.roomGuiGetEmote( m_cursor_chara_select);
    m_emote_x = _emote_coord.x;
    m_emote_y = _emote_coord.y;
    m_emote_x_diff = 0;

    m_room = {};
    m_room["frame"] <- 0;
    m_room["room_wall_type"] <- 0;
    m_room["room_wall_front"] <- 0;
    m_room["room_wall_front_type"] <- 0;
    m_room["room_wall_side"] <- 0;
    m_room["floor"] <- 0;
    m_room["floor_type"] <- 0;
    m_room["ceilling_parts"] <- 0;

    m_cursor_mission_cat = ::getItemKey("mode_room_menu_mission_cat",0);
    m_cursor_mission = ::getItemKey("mode_room_menu_mission_cursor",0);
    m_mission_scroll = [0,0,0,0,0];

    m_mission_scroll[0] = ::getItemKey("mode_room_menu_mission_scroll_0",0);
    m_mission_scroll[1] = ::getItemKey("mode_room_menu_mission_scroll_1",0);
    m_mission_scroll[2] = ::getItemKey("mode_room_menu_mission_scroll_2",0);
    m_mission_scroll[3] = ::getItemKey("mode_room_menu_mission_scroll_3",0);
    m_mission_scroll[4] = ::getItemKey("mode_room_menu_mission_scroll_4",0);

    m_cursor_support = ::getItemKey("mode_room_menu_mission_support",0);
  }

  function init() {
    local _motion_path = conv_path("motion/title_irori_room.psb");
    local _motion_path2 = conv_path("motion/title_irori_room_parts.psb");
    local _motion_path21 = conv_path("motion/title_irori_room_pet.psb");
    local _motion_path3 = conv_path("motion/title_ui_direct_esp_ac.psb");
    local _motion_path4 = conv_path("motion/title_irori_room_mission.psb");

  // 必要なリソースをロード
/*
    local _emote_filename = array(4);
    _emote_filename[0] = conv_path("motion/title_room_emote_yusuke.psb");
    _emote_filename[1] = conv_path("motion/title_room_emote_jb.psb");
    _emote_filename[2] = conv_path("motion/title_room_emote_irori.psb");
    _emote_filename[3] = conv_path("motion/title_room_emote_alice.psb");
    s_rsc_cache_title_motion.init([ _motion_path, _motion_path2, _motion_path21,_motion_path3, _motion_path4,
        _emote_filename[0], _emote_filename[1], _emote_filename[2], _emote_filename[3]]);
*/
    local _emote_filename = array(8);
    _emote_filename[4] = conv_path("motion/title_room_emote_yusuke.psb");
    _emote_filename[5] = conv_path("motion/title_room_emote_jb.psb");
    _emote_filename[6] = conv_path("motion/title_room_emote_irori.psb");
    _emote_filename[7] = conv_path("motion/title_room_emote_alice.psb");
    _emote_filename[0] = conv_path("motion/title_room_emote_yusuke_015.psb");
    _emote_filename[1] = conv_path("motion/title_room_emote_jb_015.psb");
    _emote_filename[2] = conv_path("motion/title_room_emote_irori_015.psb");
    _emote_filename[3] = conv_path("motion/title_room_emote_alice_015.psb");
    s_rsc_cache_title_motion.init([ _motion_path, _motion_path2, _motion_path21,_motion_path3, _motion_path4,
        _emote_filename[0], _emote_filename[1], _emote_filename[2], _emote_filename[3],
        _emote_filename[4], _emote_filename[5], _emote_filename[6], _emote_filename[7]
]);

    m_layer_bg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer_bg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path2) ); // レイヤにモーションリソースを登録
    m_layer_bg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path21) ); // レイヤにモーションリソースを登録
    m_layer_bg.registerMotionResource(::g_common_ui_rsc);

    m_layer_fg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path) ); // レイヤにモーションリソースを登録
    m_layer_fg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path2) ); // レイヤにモーションリソースを登録
    m_layer_fg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path21) ); // レイヤにモーションリソースを登録
    m_layer_fg.registerMotionResource(::g_common_ui_rsc);
    m_layer_fg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path4) ); // レイヤにモーションリソースを登録

    m_layer_ranking_bg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path3) ); // レイヤにモーションリソースを登録
    m_layer_ranking_bg.registerMotionResource(::g_common_ui_rsc);

    m_layer_ranking_fg.registerMotionResource( s_rsc_cache_title_motion.get(_motion_path3) ); // レイヤにモーションリソースを登録
    m_layer_ranking_fg.registerMotionResource(::g_common_ui_rsc);

    // モーションを作成
    m_motion = Motion(m_layer_bg);
    m_motion.chara = "irori_top_menu";
    m_motion.play("stand", 0);
    m_motion.visible = true;
//    m_motion.setVariable("button_caption", 2);
    m_motion.setVariable("button_caption", 1);

    m_emote_pose = 0;
    m_cursor_x = 0;
    m_cursor_y = 0;

    m_menu_cursor = 0;
    m_motion.setVariable("irori_top_cursor", m_menu_cursor);

//    m_emoteObject = array(4);
//    for (local i=0;i<4;i++) {
    m_emoteObject = array(8);
    for (local i=0;i<8;i++) {
  // E-moteオブジェクト参照
      m_emoteObject[i] = s_rsc_cache_title_motion.get(_emote_filename[i]);
    }

  // レイヤにモーションリソースを登録
    m_layer_emote.registerMotionResource(m_emoteObject[m_cursor_chara_select]);

    m_layer_emote2.registerMotionResource(m_emoteObject[m_cursor_chara_select + 4]);


  // E-moteプレイヤ作成
    m_emote = Emote(m_layer_emote, m_emoteObject[m_cursor_chara_select]);
    m_emote.meshDivisionRatio = 1;
//変えてもジャギに関しては、きれいになっている気がしない
//    m_emote.setScale(0.15);
    m_emote.setScale(1.0);

    m_emote.visible = false;


    local _table_timeline = ["初期化","平常","左向き会話","笑い","sample_全自動_test","sample_全自動_test2"];
    m_emote.playTimeline(_table_timeline[5]);

    // モーションを作成
    m_motion_fg = Motion(m_layer_fg);
    m_motion_fg.chara = "room_common";
    m_motion_fg.play("stand", 0);
    m_motion_fg.visible = true;

    // モーションを作成
    m_motion_make_over = Motion(m_layer_bg);
    m_motion_make_over.chara = "irori_makeover";
    m_motion_make_over.play("stand", 0);
    m_motion_make_over.setVariable("left_menu_anime",1);
    m_motion_make_over.visible = false;
    m_motion_make_over.setVariable("button_caption", 5);


    m_motion_make_over_fg = Motion(m_layer_fg);
    m_motion_make_over_fg.chara = "room_common";
    m_motion_make_over_fg.play("stand", 0);
    m_motion_make_over_fg.visible = false;


    // モーションを作成
    m_motion_mission = Motion(m_layer_fg);
    m_motion_mission.chara = "mission";
    m_motion_mission.play("stand", 0);
    m_motion_mission.visible = false;

    m_make_over_tab = 0;

    m_make_over_cursor_x = 0;
    m_make_over_cursor_y = 0;
    m_make_over_scroll = [0,0,0,0,0,0,0,0];

    // モーションを作成
    m_motion_chara_select = Motion(m_layer_fg);
    m_motion_chara_select.chara = "irori_chara_select";
    m_motion_chara_select.play("stand", 0);
    m_motion_chara_select.visible = false;

    m_motion.progress(1);
    m_motion_fg.progress(1);
    m_motion_make_over.progress(1);
    m_motion_make_over_fg.progress(1);
    m_motion_chara_select.progress(1);
    m_motion_mission.progress(1);

    _load_room();

    _draw_room();
    _draw_emote();
    _draw_furniture();
//初回に見えないように
    if (m_first_chara_select == false) m_emote.visible = true;

    m_motion.setVariable("player_type", m_cursor_chara_select);
    m_motion_mission.setVariable("player_type", m_cursor_chara_select);
    m_motion_make_over.setVariable("player_type", m_cursor_chara_select);
    m_motion_make_over_fg.setVariable("player_type", m_cursor_chara_select);

    _draw_room_info();
    _draw_ticket();
    _draw_pet();

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_fg.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_make_over.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_make_over_fg.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_chara_select.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
        m_motion_mission.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function system_wait() {
    ::util_update_button_motion( m_motion );
    ::util_update_button_motion( m_motion_fg );
    ::util_update_button_motion( m_motion_make_over );
    ::util_update_button_motion( m_motion_make_over_fg );
    ::util_update_button_motion( m_motion_chara_select );
    ::util_update_button_motion( m_motion_mission );
    wait();
  }

//部屋の情報を選択キャラでロードします
  function _load_room() {
    local _emote_coord = m_control.roomGuiGetEmote( m_cursor_chara_select);
    m_emote_x = _emote_coord.x;
    m_emote_y = _emote_coord.y;
    m_emote_x_diff = 0;

    _draw_emote();

    m_room["frame"] = m_control.roomGuiGetFrame( m_cursor_chara_select);
    m_room["room_wall_type"] = m_control.roomGuiGetWall( m_cursor_chara_select);
    m_room["room_wall_front"] = m_control.roomGuiGetWallFront( m_cursor_chara_select);
    m_room["room_wall_front_type"] = m_control.roomGuiGetWallFrontType( m_cursor_chara_select);
    m_room["room_wall_side"] = m_control.roomGuiGetWallSide( m_cursor_chara_select);
    m_room["floor"] = m_control.roomGuiGetFloor( m_cursor_chara_select);
    m_room["floor_type"] = m_control.roomGuiGetFloorType( m_cursor_chara_select);
    m_room["ceilling_parts"] = m_control.roomGuiGetCeilling( m_cursor_chara_select);

    _load_furniture();

//エモートの家具存在情報セット_load_furnitureで初期化された後に行う
    m_data_set[m_emote_x][m_emote_y] = c_m_data_emote;
  }
  function _save_room() {
    m_control.roomGuiSetFrame( m_cursor_chara_select, m_room["frame"]);
    m_control.roomGuiSetWall( m_cursor_chara_select, m_room["room_wall_type"]);
    m_control.roomGuiSetWallFront( m_cursor_chara_select, m_room["room_wall_front"]);
    m_control.roomGuiSetWallFrontType( m_cursor_chara_select, m_room["room_wall_front_type"]);
    m_control.roomGuiSetWallSide( m_cursor_chara_select, m_room["room_wall_side"]);
    m_control.roomGuiSetFloor( m_cursor_chara_select, m_room["floor"]);
    m_control.roomGuiSetFloorType( m_cursor_chara_select, m_room["floor_type"]);
    m_control.roomGuiSetCeilling( m_cursor_chara_select, m_room["ceilling_parts"]);
  }

  function _draw_room() {
    m_motion.setVariable("room_frame", m_room["frame"] + 1);
    m_motion.setVariable("room_wall_type" , m_room["room_wall_type"] + 1);
    m_motion.setVariable("room_wall_front" , m_room["room_wall_front"]);
    m_motion.setVariable("wall_front_type" , m_room["room_wall_front_type"]);
    m_motion.setVariable("room_wall_side" , m_room["room_wall_side"]);
    m_motion.setVariable("room_floor", m_room["floor"] + 1);
    m_motion.setVariable("room_floor_type", m_room["floor_type"]);
    m_motion.setVariable("ceilling_parts", m_room["ceilling_parts"]);

    m_motion_fg.setVariable("room_frame", m_room["frame"] + 1);
    m_motion_fg.setVariable("ceilling_parts", m_room["ceilling_parts"]);

    m_motion_make_over.setVariable("room_frame", m_room["frame"] + 1);
    m_motion_make_over.setVariable("room_wall_front" , m_room["room_wall_front"]);
    m_motion_make_over.setVariable("wall_front_type" , m_room["room_wall_front_type"]);
    m_motion_make_over.setVariable("room_wall_side" , m_room["room_wall_side"]);
    m_motion_make_over.setVariable("room_wall_type" , m_room["room_wall_type"] + 1);
    m_motion_make_over.setVariable("room_floor", m_room["floor"] + 1);
    m_motion_make_over.setVariable("room_floor_type", m_room["floor_type"]);
    m_motion_make_over.setVariable("ceilling_parts", m_room["ceilling_parts"]);

    m_motion_make_over_fg.setVariable("room_frame", m_room["frame"] + 1);
    m_motion_make_over_fg.setVariable("ceilling_parts", m_room["ceilling_parts"]);
  }

  function _draw_emote( _offset_x = 0) {
    local _table_y = [-50,0,0,0];
    m_emote.setCoord( _offset_x + m_emote_x_diff + m_emote_x * 138 * ( 0.9 + m_emote_y * 0.025) - 440, m_emote_y * 65 - 250 + 70 + _table_y[m_cursor_chara_select]);

    _update_emote();
  }
  function _update_emote() {
    for (local i = 0;i < c_acc_num;i++) {
      m_emote.setVariable(c_acc_variable_new[i], m_control.roomGuiGetAccessory(m_cursor_chara_select, i ) );

      if (m_emote_up)
        m_emote_up.setVariable(c_acc_variable_new[i], m_control.roomGuiGetAccessory(m_cursor_chara_select, i ) );

    }
  }

  function exec() {
    ::g_title_wipe.close();

//初回は開放にしません
    if (m_first_chara_select) {
      local _menu = RoomDialogMenu( this, DIALOG.FIRST_MOVIE);
      local _ret = _menu.exec();
      if (_ret == DIALOG.YES) irori_room_func_play_movie();
    }

    local _chara_release = false;
//初回は開放にしません
    if (m_first_chara_select == false) _chara_release = m_control.calcCharaRelease(m_control);

    if (_chara_release) {
      local _menu = RoomDialogMenu( this, DIALOG.CHARA_RELEASE);
      _menu.exec();
    }

//初回実行時のルーム選択
    if ((m_first_chara_select || _chara_release)) {
      local _menu = RoomCharaReleaseMenu( m_layer_fg, this, _chara_release);
      _menu.exec();

      if (m_control.roomGuiGetAliceOpened() >= 8) m_chara_select_num = 4;

      m_motion.setVariable("player_type", m_cursor_chara_select);
      m_motion_mission.setVariable("player_type", m_cursor_chara_select);
      m_motion_make_over.setVariable("player_type", m_cursor_chara_select);

      _load_room();
      _draw_room();
      _draw_emote();
      _draw_furniture();
      _draw_room_info();
      _draw_pet();

      _rebuild_emote();

      if (m_mission_after) m_mission_after = false;
    } else {
      m_emote.visible = true;
    }

    m_loop_result = 0;
    m_loop_exit = false;

//出撃から帰ってきたとき
    if (m_mission_after) _exec_sortie();

    while (m_loop_exit == false) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();  // SE再生
        switch (m_menu_cursor) {
        case ROOM_TOP_MENU.SORTIE:
          _exec_sortie();
          break;
        case ROOM_TOP_MENU.FURNITURE:
          _exec_make_over();
          break;
        case ROOM_TOP_MENU.ACCESSORY:
          _exec_accessory();
          break;
        case ROOM_TOP_MENU.PET:
          _exec_pet();
          break;
        case ROOM_TOP_MENU.LOOTBOX:
          _exec_gacha_test();
          break;
        case ROOM_TOP_MENU.ETC:
          _exec_etc();
          break;
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_menu_cursor > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_menu_cursor -= 1;
          m_motion.animateVariable("irori_top_cursor", m_menu_cursor,10);

          system_wait();
          system_wait();
          system_wait();
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_menu_cursor < ROOM_TOP_MENU.NUM - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_menu_cursor += 1;
          m_motion.animateVariable("irori_top_cursor", m_menu_cursor,10);

          system_wait();
          system_wait();
          system_wait();
        }
      } else if (::g_input.keyPressed(KEY.START)) {
        ::g_menu_sound.on_decide();
        ::util_load_script( conv_path("script/title_mode_direct_menu.nut") );
        local _ret = mode_direct_menu();
        if (_ret > 0) {
          m_loop_result = (1 <= _ret && _ret <= 6) ? MENU_RESULT.NEED_RESET : MENU_RESULT.EXIT;//ひとまず通常スタイルは全部リセット
          m_control.m_room_start = false; //開始時フラグをリセットしておきます
//返り値をセットして、メニューを終了します
          m_loop_exit = true;

//コントローラ割り付けを元に戻します
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(::g_emu_task.getStandaloneControl().m_controller_ids_backup);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();  // IDのみ元に戻す
        }
      }

      system_wait();
    }


    ::setItemKey("mode_room_menu_mission_cat", m_cursor_mission_cat);
    ::setItemKey("mode_room_menu_mission_cursor",m_cursor_mission);

    ::setItemKey("mode_room_menu_mission_scroll_0",m_mission_scroll[0]);
    ::setItemKey("mode_room_menu_mission_scroll_1",m_mission_scroll[1]);
    ::setItemKey("mode_room_menu_mission_scroll_2",m_mission_scroll[2]);
    ::setItemKey("mode_room_menu_mission_scroll_3",m_mission_scroll[3]);
    ::setItemKey("mode_room_menu_mission_scroll_4",m_mission_scroll[4]);

    ::setItemKey("mode_room_menu_mission_support",m_cursor_support);


    return m_loop_result;
  }

//仮の出撃 経験値、ガチャチケット、ジャッジマネーを増やすだけ
  function _exec_sortie() {
    local _chara = m_cursor_chara_select;

//ミッション出撃メニュー
    local _ret = _exec_mission_select();
    if (_ret == null) return;

    local _value = _ret["mission"];
    local _support = _ret["support"];

    if (_value > ROOM_MISSION_CHALLENGE_10) _value = 1;

//チャレンジ開始時おさらいと共通の初期化処理、すでに行われているはずだが、念のため
    m_control.StartUpToRoomStyle();
    m_control.startRoomMissionFlowByMenu(_value, _chara, _support);

    m_control.m_room_start = false; //開始時
//返り値をセットして、メニューを終了します
    m_loop_result = MENU_RESULT.START;
    m_loop_exit = true;
// フロー開始します

//押されているボタンをエミュに反映させないようにします
    for ( local player_no = 0 ; player_no < ::util_get_player_input_num() ; player_no++ ) {
      ::g_emu_task.setSystemKeyFilterCurrentOn( player_no, KEY.BUTTON );
    }

    local data = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_current_data();
    foreach (i, ID in data["_01_IDs"]) {
      if (i == 0) data["_01_IDs"][i] = 0;
        else          data["_01_IDs"][i] = -1;
    }
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system_only_IDs();  // IDのみ元に戻す
  }

  function _draw_room_info() {
    _draw_room_info_sub(m_motion);
    _draw_room_info_sub(m_motion_chara_select);
    _draw_room_info_sub(m_motion_mission);
  }
  function _draw_room_info_sub( _motion ) {
    local _chara = m_cursor_chara_select;

    local _rank = m_control.roomGuiGetCharaRank(_chara);

    if (_rank == CHARA_LEVEL_MAX) {
        _motion.setVariable("chara_rank_max", 1);
    } else {
      local _motion_rank = [];
      for (local i=0;i<2;i++) {
        _motion_rank.append(_motion.getLayerMotion(format("chara_rank_%1d",i)));
      }
      if (_motion_rank[0]) _motion_rank[0].setVariable("score_num",_rank % 10);
      if (_motion_rank[1]) _motion_rank[1].setVariable("score_num",(_rank / 10) % 10);
    }
    _motion.setVariable("jewel_level", m_control.roomGuiGetMissionClearRank(_chara));

    local _motion_array = [];
    for (local i=0;i<7;i++) {
      _motion_array.append(_motion.getLayerMotion(format("next_rank_money_%1d",i)));
    }
    gadget_motion_num_set_color2(_motion_array,"gsp_num",m_control.roomGuiGetCharaEXPNext(_chara),7,"gsp_color",0);

    _motion.setVariable("rank_gauge",m_control.roomGuiGetCharaRankGauge(_chara));
  }

  function _draw_ticket() {
    _draw_ticket_sub( m_motion );
    _draw_ticket_sub( m_motion_chara_select );
    _draw_ticket_sub( m_motion_mission );
  }
  function _draw_ticket_sub( _motion ) {
    local _motion_array = [];
    for (local i=0;i<5;i++) _motion_array.append(_motion.getLayerMotion(format("gacha_ticket_%1d",i)));
    gadget_motion_num_set_color2(_motion_array,"gsp_num",m_control.roomGuiGetGachaTicket(),5,"gsp_color",0);

    local _table_layer = ["ticket_gold","ticket_silver","ticket_bronze"];
    for (local j=0;j<3;j++) {
      local _mot = _motion.getLayerMotion(_table_layer[j]);
      if (_mot) {
        _motion_array = [];
        for (local i=0;i<4;i++) _motion_array.append(_mot.getLayerMotion(format("ticket_count_%1d",i)));
        gadget_motion_num_set_color2(_motion_array,"score_num",m_control.roomGuiGetFeedTicket(j),4,"score_color",0);
      }
    }

    _motion_array = [];
    for (local i=0;i<9;i++) _motion_array.append(_motion.getLayerMotion(format("judge_money_%1d", (i % 8 == 0) ? 8-i : i)));
    gadget_motion_num_set_color2(_motion_array,"gsp_num",m_control.roomGuiGetJudgeMoney(),9,"gsp_color",0);
  }

  function _draw_pet() {
    _draw_pet_sub( m_motion );
    _draw_pet_sub( m_motion_chara_select );
    _draw_pet_sub( m_motion_mission );
  }
  function _draw_pet_sub(_motion) {
    local _motion_array = null;
    local _table_layer = ["dog_status","cat_status","bird_status","ham_status"];
    for (local j = 0;j < HS_ROOM_PET_NUM;j++) {
      local _mot = _motion.getLayerMotion(_table_layer[j]);
      if (_mot) {
        local _level = m_control.roomGuiGetCharaPetLevel(m_cursor_chara_select,j);
        if (_level == PET_LEVEL_MAX) {
          _mot.setVariable("pet_level_max",1);
        } else {
          _mot.setVariable("pet_level_max",0);
          _motion_array = [];
          for (local i=0;i<2;i++) _motion_array.append(_mot.getLayerMotion(format("pet_level_%1d",i)));
          gadget_motion_num_set_color2(_motion_array,"score_num",_level,2,"score_color",0);
        }

        _motion_array = [];
        for (local i=0;i<5;i++) _motion_array.append(_mot.getLayerMotion(format("pet_next_exp_%1d",i)));
        gadget_motion_num_set_color2(_motion_array,"score_num",m_control.roomGuiGetCharaPetEXPNext(m_cursor_chara_select, j),5,"score_color",0);

        _mot.setVariable("pet_exp_gauge",m_control.roomGuiGetCharaPetGuage(m_cursor_chara_select, j));
      }
    }

//ペット種類のセット
    _motion.setVariable("top_status_pet_dog" , m_control.roomGuiGetCharaPetType(m_cursor_chara_select, ROOM_PET.DOG));
    _motion.setVariable("top_status_pet_cat" , m_control.roomGuiGetCharaPetType(m_cursor_chara_select, ROOM_PET.CAT));
    _motion.setVariable("top_status_pet_bird", m_control.roomGuiGetCharaPetType(m_cursor_chara_select, ROOM_PET.BIRD));
    _motion.setVariable("top_status_pet_ham" , m_control.roomGuiGetCharaPetType(m_cursor_chara_select, ROOM_PET.HAM));
  }

//家具の表示
  function _draw_furniture() {
//家具の変化時によばれるのでペット表示も行う
    _draw_pet();

    local _table = ["petf_disp_dog","petf_disp_cat","petf_disp_bird","petf_disp_ham"];
    local _pet_pos = array(4);
    local _pet_type = array(4);
    for (local i=0;i<4;i++) {
      m_motion.setVariable(_table[i], 0);
      m_motion_fg.setVariable(_table[i], 0);
      m_motion_make_over.setVariable(_table[i], 0);
      m_motion_make_over_fg.setVariable(_table[i], 0);

      _pet_pos[i] = m_control.roomGuiGetCharaPetPos(m_cursor_chara_select, i);
      _pet_type[i] = m_control.roomGuiGetCharaPetType(m_cursor_chara_select, i);
    }

    for(local y = 0;y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT;y++) {
      for(local x = 0;x < HS_ROOM_LAYOUT_FURNITURE_WIDTH;x++) {
        local _motion = m_motion.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));
        local _motion_fg = m_motion_fg.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));

//ペット家具かどうか、ペットの種類
        local _pet_kind = c_furniture_pet_kind[m_data[x][y]] - 1;

        if (y <= m_emote_y) {
          if (_motion) {//ペット位置で存在チェック
            if (_pet_kind >= 0) if (_pet_pos[_pet_kind] == y * 7 + x + 1) _motion.setVariable(_table[_pet_kind], _pet_type[_pet_kind]);
            _motion.setVariable("room_furniture", m_data[x][y]);
          }
          if (_motion_fg) _motion_fg.setVariable("room_furniture", 0);
        } else {
          if (_motion) _motion.setVariable("room_furniture", 0);
          if (_motion_fg) {
            if (_pet_kind >= 0) if (_pet_pos[_pet_kind] == y * 7 + x + 1) _motion_fg.setVariable(_table[_pet_kind], _pet_type[_pet_kind]);
            _motion_fg.setVariable("room_furniture", m_data[x][y]);
          }
        }

//家具配置でもプライオリティ
        local _motion_over = m_motion_make_over.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));
        local _motion_over_fg = m_motion_make_over_fg.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));

        if (y <= m_emote_y) {
          if (_motion_over) {
            if (_pet_kind >= 0) {
              if (_pet_pos[_pet_kind] == y * 7 + x + 1) _motion_over.setVariable(_table[_pet_kind], _pet_type[_pet_kind]);
            }
            _motion_over.setVariable("room_furniture", m_data[x][y]);
          }
          if (_motion_over_fg) _motion_over_fg.setVariable("room_furniture", 0);
        } else {
          if (_motion_over) _motion_over.setVariable("room_furniture", 0);
          if (_motion_over_fg) {
            if (_pet_kind >= 0) if (_pet_pos[_pet_kind] == y * 7 + x + 1) _motion_over_fg.setVariable(_table[_pet_kind], _pet_type[_pet_kind]);
            _motion_over_fg.setVariable("room_furniture", m_data[x][y]);
          }
        }

      }
    }
  }
//家具配置移動時のカーソル（家具そのものに矢印付き表示）
  function _draw_cursor_furniture(_v) {
//普通に描画して
    _draw_furniture();

//家具配置の一番優先
//カーソルのクリア
    m_motion_make_over.setVariable("furniture_cursor_disp", 0);
    m_motion_make_over_fg.setVariable("furniture_cursor_disp", 0);
    local y = m_cursor_y;
    local x = m_cursor_x;

    local _motion_over = null;
    if (y <= m_emote_y) {
      _motion_over = m_motion_make_over.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));
    } else {
      _motion_over = m_motion_make_over_fg.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));
    }

    if (_motion_over) {
      _motion_over.setVariable("room_furniture", _v);
      _motion_over.setVariable("furniture_cursor_disp", 1);

//ひとまず、移動中ペット消去
      local _table = ["petf_disp_dog","petf_disp_cat","petf_disp_bird","petf_disp_ham"];
      for (local i=0;i<4;i++) _motion_over.setVariable(_table[i], 0);
    }
  }

//家具配置チェック
  function _check_set_furniture( _cx ,_cy,_v) {
    local _ok = true;
    for (local _x = 0; _x < c_size[_v][0];_x++) {
      for (local _y = 0; _y < c_size[_v][1];_y++) {
        if (_cx + _x >= HS_ROOM_LAYOUT_FURNITURE_WIDTH ||
            _cy + _y >= HS_ROOM_LAYOUT_FURNITURE_HEIGHT ||
          m_data_set[_cx + _x][_cy + _y] > 0) _ok = false;
      }
    }
    return _ok;
  }
  function _clear_set_furniture( _cx ,_cy,_v) {
    for (local _x = 0; _x < c_size[_v][0];_x++) {
      for (local _y = 0; _y < c_size[_v][1];_y++) {
        if (_cx + _x < HS_ROOM_LAYOUT_FURNITURE_WIDTH &&
            _cy + _y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT)
          m_data_set[_cx + _x][_cy + _y] = 0;
      }
    }
  }
  function _set_set_furniture( _cx, _cy, _v) {
    for (local _x = 0; _x < c_size[_v][0];_x++) {
      for (local _y = 0; _y < c_size[_v][1];_y++) {
        if (_cx + _x < HS_ROOM_LAYOUT_FURNITURE_WIDTH &&
            _cy + _y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT)
          m_data_set[_cx + _x][_cy + _y] = _v;
      }
    }
  }

//家具 配置状況タイル表示、カーソルも
  function _draw_furniture_aki( _v) {

//最優先プライオリティ
    for(local y = 0;y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT;y++) {
      for(local x = 0;x < HS_ROOM_LAYOUT_FURNITURE_WIDTH;x++) {
        local _motion = m_motion_make_over_fg.getLayerMotion(format("x%02d_y%02d_aki",x + 1,y + 1));
        if (_motion) {
          if (m_cursor_x == x && m_cursor_y == y) {
            _motion.setVariable("room_tile_color", 3);//青
          } else if (m_data_set[x][y]) {
            _motion.setVariable("room_tile_color", 1);//赤
          } else if (m_cursor_x <= x && x <= m_cursor_x + c_size[_v][0] - 1 &&
                     m_cursor_y <= y && y <= m_cursor_y + c_size[_v][1] - 1) {
            _motion.setVariable("room_tile_color", 2);//黄
          } else {
            _motion.setVariable("room_tile_color", 4);//緑
          }
        }
      }
    }
  }
  function _clear_furniture_aki() {
    m_motion_make_over_fg.setVariable("room_tile_color", 0);
  }

//家具配置カーソル
  function _draw_furniture_cursor() {
    m_motion_make_over_fg.setVariable("room_tile_color", 0);
    for(local y = 0;y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT;y++) {
      for(local x = 0;x < HS_ROOM_LAYOUT_FURNITURE_WIDTH;x++) {
        local _motion = m_motion_make_over_fg.getLayerMotion(format("x%02d_y%02d_aki",x + 1,y + 1));
        if (_motion) {
          if (m_make_over_cursor_x - c_make_over_icon_width == x && m_make_over_cursor_y == y) {
            _motion.setVariable("room_tile_color", 3);
          }
        }
      }
    }
  }


//家具配置操作 _value = 0 から家具ID
  function _exec_room_furniture_set(_value, _pet_move) {
    local _v = _value + 1;

//カーソル位置の補正
    if (m_cursor_x > HS_ROOM_LAYOUT_FURNITURE_WIDTH  - 1 - (c_size[_v][0] - 1))
        m_cursor_x = HS_ROOM_LAYOUT_FURNITURE_WIDTH  - 1 - (c_size[_v][0] - 1);
    if (m_cursor_y > HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1 - (c_size[_v][1] - 1))
        m_cursor_y = HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1 - (c_size[_v][1] - 1);

    m_motion_make_over.setVariable("button_caption", 3);

//カーソル表示
    _draw_furniture_aki(_v);
    _draw_cursor_furniture(_v);

    system_wait();

    local _ret = false;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
//置けるかチェック
        if (_check_set_furniture( m_cursor_x ,m_cursor_y,_v)) {
//上書きのための設置状況クリア          _clear_set_furniture( m_cursor_x ,m_cursor_y,m_data[m_cursor_x][m_cursor_y]);
          m_data[m_cursor_x][m_cursor_y] = _v;
          _set_set_furniture( m_cursor_x ,m_cursor_y,_v);
          m_control.roomGuiSetFurniture( m_cursor_chara_select, m_cursor_x ,m_cursor_y,_v);

//ペット付きの家具を移動する場合
          if (_pet_move)
            m_control.roomGuiSetCharaPetPos(m_cursor_chara_select,_pet_move - 1, m_cursor_y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + m_cursor_x + 1);

          _exit = true;
          if (_v) { // 家具のときだけボイスを鳴らします
            m_control.playVoiceScene_furniture();  // ボイス
            m_control.playSeFurnitureSet(); // 新規ジングル演奏 いろりの部屋
          } // 人（祐介J-Bいろりアリス）のときはボイスを鳴らしません。決定SEが自動で鳴ります

//トロフィー
          ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_MAKEOVER");
        } else {
          if (_v) {
            m_control.playVoiceScene_furnitureError();  // ボイス
          } else {
            ::g_menu_sound.on_ng(); // 無音にはしない
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
        _ret = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_x > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x -= 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_x + c_size[_v][0] - 1 < HS_ROOM_LAYOUT_FURNITURE_WIDTH - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x += 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_y > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y -= 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_y + c_size[_v][1] - 1 < HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y += 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);
        }
      }

      system_wait();
    }

    _clear_furniture_aki();

    m_motion_make_over.setVariable("furniture_cursor_disp", 0);
    m_motion_make_over_fg.setVariable("furniture_cursor_disp", 0);
    _draw_furniture();

    m_motion_make_over.setVariable("button_caption", (_is_cursor_room()) ? 5 : 2);

    return _ret;
  }


//エモート配置操作
  function _exec_room_emote_move() {
    local _v = 0;

    m_motion_make_over.setVariable("button_caption", 3);

    m_cursor_x = m_emote_x;
    m_cursor_y = m_emote_y;

    local _backup_x = m_emote_x;
    local _backup_y = m_emote_y;

//カーソル表示
    _draw_furniture_aki(_v);
    _draw_cursor_furniture(_v);

    system_wait();

    local _ret = false;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
//置けるかチェック
        if (_check_set_furniture( m_cursor_x ,m_cursor_y,_v)) {
          ::g_menu_sound.on_decide();  // SE再生

//エモート移動
          m_data_set[_backup_x][_backup_y] = 0;
          m_data_set[m_cursor_x][m_cursor_y] = c_m_data_emote;
          m_emote_x = m_cursor_x;
          m_emote_y = m_cursor_y;
          m_control.roomGuiSetEmote( m_cursor_chara_select, m_emote_x, m_emote_y);
          _draw_emote();
          _draw_furniture();

          m_make_over_cursor_x = m_cursor_x + c_make_over_icon_width;
          m_make_over_cursor_y = m_cursor_y;

          _exit = true;
          if (_v) {
            m_control.playVoiceScene_furniture();  // ボイス
            m_control.playSeFurnitureSet(); // 新規ジングル演奏 いろりの部屋
          }
        } else {
          if (_v) {
            m_control.playVoiceScene_furnitureError();  // ボイス
          } else {
            ::g_menu_sound.on_ng(); // 無音にはしない
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生

        m_emote_x = _backup_x;
        m_emote_y = _backup_y;
        _draw_emote();

        _exit = true;
        _ret = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_x > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x -= 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);

          m_emote_x--;
          _draw_emote();
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_x + c_size[_v][0] - 1 < HS_ROOM_LAYOUT_FURNITURE_WIDTH - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x += 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);

          m_emote_x++;
          _draw_emote();
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_y > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y -= 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);

          m_emote_y--;
          _draw_emote();
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_y + c_size[_v][1] - 1 < HS_ROOM_LAYOUT_FURNITURE_HEIGHT - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y += 1;
          _draw_furniture_aki(_v);
          _draw_cursor_furniture(_v);

          m_emote_y++;
          _draw_emote();
        }
      }

      system_wait();
    }

    _clear_furniture_aki();

    m_motion_make_over.setVariable("furniture_cursor_disp", 0);
    m_motion_make_over_fg.setVariable("furniture_cursor_disp", 0);
    _draw_furniture();

    m_motion_make_over.setVariable("button_caption", (_is_cursor_room()) ? 5 : 2);

    return _ret;
  }



  function _emote_up(_accessary,_emote_y_bak) {
    if (_accessary != 0) {
      local _acc = _accessary - 1;
      local _table = [[0.9,0,0],[1.0,0,100],[0.8,0,-100],[0.5,0,-500],[0.8,0,0],[0.9,0,100],[0.8,-100,-600]];
/*
      m_emote.setScale(_table[_acc][0]);
      m_emote.setCoord( _table[_acc][1], _table[_acc][2]);

      m_emote_y = 4;
      _draw_furniture();
*/

     if (m_emote_up) m_emote_up = null;
    m_layer_emote2 = null;

    // レイヤを作成
    m_layer_emote2 = ScaledLayer(util_get_menu_layerFolder());
    m_layer_emote2.smoothing = true; // レイヤスムージング
//レイヤーでスケーリングしても変わらない
    m_layer_emote2.visible = true;
    m_layer_emote2.priority = -7;

  // レイヤにモーションリソースを登録
    m_layer_emote2.registerMotionResource(m_emoteObject[m_cursor_chara_select + 4]);

  // E-moteプレイヤ作成
      m_emote_up = Emote(m_layer_emote2, m_emoteObject[m_cursor_chara_select + 4]);
      m_emote_up.meshDivisionRatio = 1;
//変えてもジャギに関しては、きれいになっている気がしない
      m_emote_up.visible = true;

      local _table_timeline = ["初期化","平常","左向き会話","笑い","sample_全自動_test","sample_全自動_test2"];
      m_emote.playTimeline(_table_timeline[5]);

      m_emote_up.setScale(_table[_acc][0]);
      m_emote_up.setCoord( _table[_acc][1], _table[_acc][2]);

      _update_emote();

    } else {
      if (m_emote_up) m_emote_up = null;

//      m_emote_y = _emote_y_bak;
//      m_emote.setScale(0.15);
    m_emote.setScale(1.0);
      _draw_emote();
      _draw_furniture();
    }
  }

  function _exec_accessory() {
    m_layer_fg.visible = false;
//emote非表示
    m_emote.visible = false;

//右にうごかしていたが、非表示になって必要ない
//    _draw_emote(330);

    local _acc = RoomAccessary( m_layer_bg, this);
    _acc.exec();

    m_emote.visible = true;
    _draw_emote();
    m_layer_fg.visible = true;


//ペットのパーティクルのために強制再生
//なぜかペット増殖するので再表示
    m_motion_fg.play("stand",MOTION.FORCE);
    m_motion_fg.progress(1);
    _draw_room();
    _draw_furniture();

  }

  function _exec_pet() {
    m_layer_fg.visible = false;
    m_emote.visible = false;
    local _pet = RoomPetMenu( m_layer_bg, this);
    _pet.exec();
    m_emote.visible = true;
    m_layer_fg.visible = true;
  }

  function _exec_gacha_test() {
    m_emote.pause(true);

    local _fukubiki = RoomFukubikiMenu( m_layer_fg, this);
    _fukubiki.exec();

    m_emote.pause(false);
  }

  function _exec_etc() {
    m_motion.setVariable("top_left_button_anime", 2);
    local _other = RoomOtherMenu( m_layer_bg, this);
    _other.exec();
    m_motion.setVariable("top_left_button_anime", 0);
  }


  function _exec_chara_select_move() {
    ::g_menu_sound.on_move_cursor();// SE再生
    m_motion.setVariable("player_type", m_cursor_chara_select);
    m_motion_mission.setVariable("player_type", m_cursor_chara_select);
    m_motion_make_over.setVariable("player_type", m_cursor_chara_select);
    m_motion_chara_select.animateVariable("irori_chara_cursor",m_cursor_chara_select,10);

    _load_room();
    _draw_room();
    _draw_emote();
    _draw_furniture();
    _draw_room_info();
    _draw_pet();
  }

  function _rebuild_emote() {
    m_emote = null;
    m_layer_emote = null;

    // レイヤを作成
    m_layer_emote = ScaledLayer(util_get_menu_layerFolder());
    m_layer_emote.smoothing = true; // レイヤスムージング
//レイヤーでスケーリングしても変わらない
    m_layer_emote.visible = true;
    m_layer_emote.priority = -9;

  // レイヤにモーションリソースを登録
    m_layer_emote.registerMotionResource(m_emoteObject[m_cursor_chara_select]);

  // E-moteプレイヤ作成
    m_emote = Emote(m_layer_emote, m_emoteObject[m_cursor_chara_select]);
    m_emote.meshDivisionRatio = 1;
//変えてもジャギに関しては、きれいになっている気がしない
//    m_emote.setScale(0.15);
    m_emote.setScale(1.0);
    m_emote.visible = true;

    local _table_timeline = ["初期化","平常","左向き会話","笑い","sample_全自動_test","sample_全自動_test2"];
    m_emote.playTimeline(_table_timeline[5]);

    _draw_emote();
  }

  function _exec_chara_select( _cancel_enable = true) {
    m_motion_chara_select.visible = true;
    m_motion_chara_select.setVariable("irori_chara_cursor",m_cursor_chara_select);
    m_motion_chara_select.setVariable("alice_secret",m_chara_select_num == 4 ? 1 : 0);
    m_motion_chara_select.setVariable("button_caption", _cancel_enable ? 2 : 1);

    m_motion_chara_select.progress(1);

    local _table = ["chara_yusuke","chara_jb","chara_irori","chara_alice"];
    local _opend = array(m_chara_select_num);
    for (local i=0;i<m_chara_select_num;i++) {
      _opend[i] = m_control.roomGuiGetCharaOpened(i);
      local _motion = m_motion_chara_select.getLayerMotion(_table[i]);
      if (_motion) _motion.setVariable("chara_locked",_opend[i] ? 1 : 0);
    }

    system_wait();

    local _ret = false;
    local _chara_bak = m_cursor_chara_select;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A) && _opend[m_cursor_chara_select] == true) {
        ::g_menu_sound.on_decide();  // SE再生
        _exit = true;
        _ret = true;
        m_control.roomGuiSetChara(m_cursor_chara_select + 1);

        ::g_emu_task.getStandaloneControl().playVoiceScene_roomChangeAfter();  // ボイス
        ::g_emu_task.getStandaloneControl().playSeRoomChange(); // 新規ジングル演奏 いろりの部屋

        if (m_control.roomGuiGetAliceOpened() == 0) m_control.roomGuiSetAliceOpened(1);

        _rebuild_emote();
      }
      if ( _cancel_enable && m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
//キャンセル時、元に戻します
        m_cursor_chara_select = _chara_bak;
        _exec_chara_select_move();
      }

      if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_chara_select > 0) {
          m_cursor_chara_select -= 1;
          _exec_chara_select_move();
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_chara_select < m_chara_select_num - 1) {
          m_cursor_chara_select += 1;
          _exec_chara_select_move();
        }
      }

      system_wait();
    }

    m_motion_chara_select.visible = false;
    return _ret;
  }


  function _load_furniture() {
    m_data = [[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]];
    m_data_set = [[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0],[0,0,0,0,0]];

    for(local _y = 0;_y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT;_y++) {
      for(local _x = 0;_x < HS_ROOM_LAYOUT_FURNITURE_WIDTH;_x++) {
        local _v = m_control.roomGuiGetFurniture( m_cursor_chara_select, _x, _y);
        if (_v > 0 && _v <= c_make_over_icon_num[ROOM_TAB.FURNITURE]) {
          m_data[_x][_y] = _v;
          _set_set_furniture( _x , _y, _v);
        }
      }
    }
  }


  function _set_make_over_cursor() {
    if (m_make_over_cursor_x < c_make_over_icon_width) {
      m_motion_make_over.setVariable("icon_pos_x", m_make_over_cursor_x);
      m_motion_make_over.setVariable("icon_pos_y", m_make_over_cursor_y);
      m_motion_make_over.setVariable("icon_cursor_disable", 0);

      _clear_furniture_aki();

      local _index = (m_make_over_scroll[m_make_over_tab] + m_make_over_cursor_y) * c_make_over_icon_width + m_make_over_cursor_x;
      local _grade = m_control.roomGuiGetItemLevel(_calc_item_num( m_make_over_tab, _index - c_table_exist_clear[m_make_over_tab]));

      if (_grade == 0) {
        m_motion_make_over.setVariable("grade_visible", 0);
      } else {
        m_motion_make_over.setVariable("grade_visible", 1);

        local _motion = m_motion_make_over.getLayerMotion("left_menu_grade_num_0");
        if (_motion) _motion.setVariable("grade_num", _grade % 10);
        _motion = m_motion_make_over.getLayerMotion("left_menu_grade_num_1");
        if (_motion) _motion.setVariable("grade_num", _grade > 9 ? (_grade / 10) % 10 : 10);
        _motion = m_motion_make_over.getLayerMotion("left_menu_grade_num_2");
        if (_motion) _motion.setVariable("grade_num", _grade > 99 ? (_grade / 100) % 10 : 10);
      }

      local _motion = m_motion_make_over.getLayerMotion("itemname");
      if (_motion) {
        local _table_name = ["frame","wall_type","wall_front","wall_side","floor","floor_type","furniture","ceilling"];
        if (_grade == 0) {
          _motion.setVariable(format("icon_%s",_table_name[m_make_over_tab]), 0);
        } else {
          _motion.setVariable(format("icon_%s",_table_name[m_make_over_tab]), (c_table_exist_clear[m_make_over_tab] ? 0 : 1) + _index);
        }
      }
    } else {
      m_motion_make_over.setVariable("icon_cursor_disable", 1);

//家具配置カーソル
      _draw_furniture_cursor();
    }
  }

//家具の削除
  function _erase_furniture( _x, _y) {
    if (m_data[_x][_y] == 0) return;

    local _pet = 0;
// ペット設置済みの家具、外す処理
    for (local i=0;i<4;i++) {
      if (m_control.roomGuiGetCharaPetPos(m_cursor_chara_select, i) == _y * 7 + _x + 1) {
//ペット種類、お気に入りは右下に表示されている通りはずしてもなくなるわけではない
//なので、タイプは変えない        m_control.roomGuiSetCharaPetType(m_cursor_chara_select, i, 0);
        m_control.roomGuiSetCharaPetPos(m_cursor_chara_select, i, 0);

//ペットの種類＋1を返す
        _pet = 1 + i;
      }
    }

    _clear_set_furniture( _x , _y, m_data[_x][_y]);
    m_data[_x][_y] = 0;

    m_control.roomGuiSetFurniture( m_cursor_chara_select, _x , _y, 0);
    _draw_furniture();

    return _pet;
  }

  function _is_cursor_item() {
    return (m_make_over_cursor_x < c_make_over_icon_width) ? true : false;
  }
  function _is_cursor_room() {
    return (m_make_over_cursor_x < c_make_over_icon_width) ? false : true;
  }

//カーソル位置に家具があるか？あった場合家具IDを返す
  function _chk_m_data(_x,_y) {
    if (m_data[_x][_y] > 0) return m_data[_x][_y];

//家具の存在情報から左上を導く
    if (m_data_set[_x][_y] > 0 && m_data_set[_x][_y] < c_m_data_emote) {
      local _v = m_data_set[_x][_y];
      local _dx = 0;
      local _dy = 0;
//家具の大きさ範囲内をサーチ
      for (local _xi = 0; _xi < c_size[_v][0];_xi++) {
        for (local _yi = 0; _yi < c_size[_v][1];_yi++) {
          if (_x - _xi >= 0 && _y - _yi >= 0 && m_data[_x - _xi][_y - _yi] == _v) {
            _dx = _xi;
            _dy = _yi;
          }
        }
      }

//カーソル位置を左上へ補正
      m_make_over_cursor_x -= _dx;
      m_make_over_cursor_y -= _dy;

      return m_data_set[_x][_y];
    }

    return 0;
  }

//アイテムの選択、右に動かせば移動と削除
  function _exec_make_over_item() {
    local _ret = {};
    _ret["type"] <- m_make_over_tab;
    _ret["value"] <- 0;
    _ret["mode"] <- MAKEOVER_MODE.EXIT;

    _set_make_over_cursor();

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        if (_is_cursor_item()) {//選択アイコン側
          _ret["value"] = (m_make_over_scroll[m_make_over_tab] + m_make_over_cursor_y) * c_make_over_icon_width + m_make_over_cursor_x;
          _ret["mode"] = MAKEOVER_MODE.SET;
          _exit = true;
        } else {
//エモートの移動へ
          if (m_data_set[m_make_over_cursor_x - c_make_over_icon_width][m_make_over_cursor_y] == c_m_data_emote) {
            ::g_menu_sound.on_decide();  // SE再生

//0-34の決定カーソル位置を返します 無意味
            _ret["value"] = m_make_over_cursor_y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + m_make_over_cursor_x - c_make_over_icon_width;
            _ret["mode"] = MAKEOVER_MODE.EMOTE_MOVE;
            _exit = true;
          } else
//          if (m_data[m_make_over_cursor_x - c_make_over_icon_width][m_make_over_cursor_y] > 0) {
          if (_chk_m_data(m_make_over_cursor_x - c_make_over_icon_width,m_make_over_cursor_y) > 0) {
            ::g_menu_sound.on_decide();  // SE再生

//0-34の決定カーソル位置を返します
            _ret["value"] = m_make_over_cursor_y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + m_make_over_cursor_x - c_make_over_icon_width;
            _ret["mode"] = MAKEOVER_MODE.MOVE;
            _exit = true;
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
/*
      } else if (m_input.keyPressed(KEY.START)) {
//とりあえずのエモート移動
        if (_is_cursor_room()) {
          ::g_menu_sound.on_decide();  // SE再生

          m_emote_x = m_make_over_cursor_x - c_make_over_icon_width;
          m_emote_y = m_make_over_cursor_y;

          m_control.roomGuiSetEmote( m_cursor_chara_select, m_emote_x, m_emote_y);

          _draw_emote();
          _draw_furniture();
        }
*/
      } else if (m_input.keyPressed(KEY.X)) {
//家具の削除
//        if (_is_cursor_room() && m_data[m_make_over_cursor_x - c_make_over_icon_width][m_make_over_cursor_y] > 0) {

        local _backup_x = m_make_over_cursor_x;
        local _backup_y = m_make_over_cursor_y;

        if (_is_cursor_room() && _chk_m_data(m_make_over_cursor_x - c_make_over_icon_width,m_make_over_cursor_y) > 0) {
          ::g_menu_sound.on_decide();  // SE再生
          _erase_furniture( m_make_over_cursor_x - c_make_over_icon_width, m_make_over_cursor_y);

          m_make_over_cursor_x = _backup_x;
          m_make_over_cursor_y = _backup_y;

          m_control.playVoiceScene_furniture();  // ボイス  [注意] ここは _v ない
          m_control.playSeFurnitureDelete(); // 新規ジングル演奏 いろりの部屋
        }
      } else if (m_input.keyPressed(KEY.Y)) {
        if (_is_cursor_room()) {
          local _x = m_make_over_cursor_x - c_make_over_icon_width;
          local _y = m_make_over_cursor_y;

          local _pet_kind = c_furniture_pet_kind[m_data[_x][_y]];
          if (_pet_kind == 0 && _x > 0) {//猫とハムだけは一つ左も調査
            _x--;
            _pet_kind = c_furniture_pet_kind[m_data[_x][_y]];
            if (_pet_kind == 1 || _pet_kind == 3) _pet_kind = 0;
          }
          if (_pet_kind > 0) {
            _pet_kind--;
            local _pet_select = RoomPetSelectMenu(m_layer_fg,this, _pet_kind);
            local _ret = _pet_select.exec();

//TODO ペット設置済みの家具を移動するときに、外す処理が必要
            if (_ret) {//ペット外すをなくしました
              m_control.roomGuiSetCharaPetType(m_cursor_chara_select, _pet_kind, _ret);
              m_control.roomGuiSetCharaPetPos(m_cursor_chara_select, _pet_kind, _y * 7 + _x + 1);
              _draw_furniture();

              local _pet_set = 0;
              for (local i=0;i<4;i++) if (m_control.roomGuiGetCharaPetPos(m_cursor_chara_select, i)) _pet_set++;
              if (_pet_set == 4) ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_PET_MASTER");
            }
          }
        }
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_make_over_cursor_x > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_make_over_cursor_x -= 1;
          _set_make_over_cursor();

          m_motion_make_over.setVariable("button_caption", (_is_cursor_room()) ? 5 : 2);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_make_over_cursor_x < c_make_over_icon_width - 1 + HS_ROOM_LAYOUT_FURNITURE_WIDTH) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_make_over_cursor_x += 1;
          _set_make_over_cursor();

          m_motion_make_over.setVariable("button_caption", (_is_cursor_room()) ? 5 : 2);
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_make_over_cursor_y > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_make_over_cursor_y -= 1;
          _set_make_over_cursor();
        } else if (_is_cursor_item() && m_make_over_cursor_y == 0) {
          if (m_make_over_scroll[m_make_over_tab] > 0) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_make_over_scroll[m_make_over_tab]--;
            _draw_make_over_tab_icon();
            _set_make_over_cursor();
          }
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_make_over_cursor_y < c_make_over_icon_height - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_make_over_cursor_y += 1;
          _set_make_over_cursor();
        } else if (_is_cursor_item() && m_make_over_cursor_y == c_make_over_icon_height - 1) {
          if (m_make_over_scroll[m_make_over_tab] < c_make_over_scroll_max[m_make_over_tab]) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_make_over_scroll[m_make_over_tab]++;
            _draw_make_over_tab_icon();
            _set_make_over_cursor();
          }
        }
      } else if (m_input.keyPressed(KEY.L) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.L3)) ) {
        ::g_menu_sound.on_move_tab();// SE再生
        m_make_over_tab = (m_make_over_tab + ROOM_TAB.NUM - 1) % ROOM_TAB.NUM;
        _ret["type"] = m_make_over_tab;
        _draw_make_over_tab_icon();
        if (_is_cursor_item()) _set_make_over_cursor();
      } else if (m_input.keyPressed(KEY.R) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.R3)) ) {
        ::g_menu_sound.on_move_tab();// SE再生
        m_make_over_tab = (m_make_over_tab + 1) % ROOM_TAB.NUM;
        _ret["type"] = m_make_over_tab;
        _draw_make_over_tab_icon();
        if (_is_cursor_item()) _set_make_over_cursor();
      }

      system_wait();
    }

    _clear_furniture_aki();

    return _ret;
  }



  function _set_room_parts(_type,_value) {
    if (_type < 0 || ROOM_TAB.NUM <= _type) return;
    if (_type == ROOM_TAB.FURNITURE) return;

    local _table = ["frame","room_wall_type","room_wall_front","room_wall_side","floor","floor_type","furniture","ceilling_parts"];

    local _set = (_value < c_make_over_icon_num[_type]) ? _value : 0;

    local _change = false;

    if (_type == ROOM_TAB.WALL_FRONT && _set != 0 && m_room[_table[_type]] == _set) {
      m_room["room_wall_front_type"] = (m_room["room_wall_front_type"] + 1) % 3;
      _change = true;
    } else {
      if (m_room[_table[_type]] != _set) {
        m_room[_table[_type]] = _set;
        _change = true;
      }
    }
    _save_room();

    return _change;
  }

  function _draw_make_over_tab_icon() {
    m_motion_make_over.setVariable("makeover_tab", m_make_over_tab);
    m_motion_make_over.progress(1);
    _draw_icon();

    local _cursor_type = 0;
    if (m_make_over_scroll[m_make_over_tab] > 0 && m_make_over_scroll[m_make_over_tab] < c_make_over_scroll_max[m_make_over_tab]) _cursor_type = 1;
    else if (m_make_over_scroll[m_make_over_tab] > 0) _cursor_type = 2
    else if (m_make_over_scroll[m_make_over_tab] < c_make_over_scroll_max[m_make_over_tab]) _cursor_type = 3
    m_motion_make_over.setVariable("makeover_cursor_type",_cursor_type);
  }

  function _draw_icon() {
    local _table_name = ["frame","wall_type","wall_front","wall_side","floor","floor_type","furniture","ceilling"];
    local _table_layer = ["frame","wall","wall_center","wall_side","floor","floor_type","furniture","ceilling"];

    for (local i = 0;i < ROOM_TAB.NUM;i++)
      _draw_icon_sub( i, _table_name[i], _table_layer[i], c_make_over_icon_num[i], c_table_exist_clear[i] ? 0 : 1);
  }
  function _draw_icon_sub( i, _tab_name, _layer, _num, _not_exist_clear) {
    m_motion_make_over.setVariable(format("icon_%s",_tab_name),0);
    for(local y = 0;y < c_make_over_icon_height;y++) {
      for(local x = 0;x < c_make_over_icon_width;x++) {
        local _index = (m_make_over_scroll[i] + y) * c_make_over_icon_width + x;
        if (_index < _num) {
          local _motion = m_motion_make_over.getLayerMotion(format("icon_%s_x%1d_y%1d",_layer,x + 1,y + 1));
          if (_motion) {
            if ( (c_table_exist_clear[i] == 1 &&
                ( _index == 0 || m_control.roomGuiGetItemLevel(_calc_item_num( i, _index - 1)) > 0) ) || 
                 (c_table_exist_clear[i] == 0 && 
                m_control.roomGuiGetItemLevel(_calc_item_num( i, _index)) > 0) ) {
              _motion.setVariable(format("icon_%s",_tab_name), _not_exist_clear + _index);
            } else {
//未開放アイテムひとまず、０
              _motion.setVariable(format("icon_%s",_tab_name), 0);
            }
          }
        }
      }
    }
  }

  function _calc_item_num(_type, _value) {
    switch (_type) {
    case 0:
      return HS_ROOM_ITEM_LEVEL_1 + _value;
    case 1:
      return HS_ROOM_ITEM_LEVEL_2 + _value;
    case 2:
      return HS_ROOM_ITEM_LEVEL_3 + _value;
    case 3:
      return HS_ROOM_ITEM_LEVEL_4 + _value;
    case 4:
      return HS_ROOM_ITEM_LEVEL_5 + _value;
    case 5:
      return HS_ROOM_ITEM_LEVEL_6 + _value;
    case 6:
      return HS_ROOM_ITEM_LEVEL_7 + _value;
    case 7:
      return HS_ROOM_ITEM_LEVEL_8 + _value;
    }
    return 0;
  }

//模様替え
  function _exec_make_over() {

//ペットのパーティクルのために強制再生
    m_motion_make_over.play("stand",MOTION.FORCE);
    m_motion_make_over.progress(1);
    m_motion_make_over_fg.play("stand",MOTION.FORCE);
    m_motion_make_over_fg.progress(1);

    m_motion_make_over.setVariable("left_menu_anime",0);
    m_motion_make_over.visible = true;
    m_motion_make_over_fg.visible = true;

    _draw_make_over_tab_icon();
    _draw_furniture();

//    m_motion_make_over.setVariable("room_common_pos",0);
    m_motion_make_over.setVariable("button_caption", (_is_cursor_room()) ? 5 : 2);
    m_motion_make_over.setVariable("room_common_pos",1);
    m_motion_make_over_fg.setVariable("room_common_pos",1);

    m_emote_x_diff = 330;
    _draw_emote();
    m_motion.visible = false;
    m_motion_fg.visible = false;

    system_wait();

    local _exit = false;
    while(!_exit) {
      local _value = _exec_make_over_item();
      if (_value["mode"] == MAKEOVER_MODE.EXIT) {
        _exit = true;
      } else if (_value["mode"] == MAKEOVER_MODE.SET) {
        if (_value["type"] == ROOM_TAB.FURNITURE) {
          if (_value["value"] < c_make_over_icon_num[_value["type"]] && 
               ( (c_table_exist_clear[_value["type"]] == 1 && 
(_value["value"] == 0 || m_control.roomGuiGetItemLevel(_calc_item_num(_value["type"],_value["value"] - 1)) > 0) ) || 
                 (c_table_exist_clear[_value["type"]] == 0 && 
m_control.roomGuiGetItemLevel(_calc_item_num(_value["type"],_value["value"])) > 0) ) ) {

            ::g_menu_sound.on_decide();  // SE再生

            m_motion_make_over.setVariable("frame_size",0);
            m_motion_make_over.progress(1);
            m_motion_make_over.setVariable("frame_size",1);

//初期設置なのでペット移動はなし
            _exec_room_furniture_set(_value["value"], 0);
          }
        } else {
          if (_value["value"] < c_make_over_icon_num[_value["type"]] && 
               ( (c_table_exist_clear[_value["type"]] == 1 && 
(_value["value"] == 0 || m_control.roomGuiGetItemLevel(_calc_item_num(_value["type"],_value["value"] - 1)) > 0) ) || 
                 (c_table_exist_clear[_value["type"]] == 0 && 
m_control.roomGuiGetItemLevel(_calc_item_num(_value["type"],_value["value"])) > 0) ) ) {
            ::g_menu_sound.on_decide();  // SE再生

            local _change = _set_room_parts(_value["type"],_value["value"]);
            _draw_room();

//トロフィー
            if (_change) {
              m_motion_make_over.setVariable("frame_size",0);
              m_motion_make_over.progress(1);
              m_motion_make_over.setVariable("frame_size",1);

              ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_MAKEOVER");
            }
          }
        }
      } else if (_value["mode"] == MAKEOVER_MODE.MOVE) {
        local _x = _value["value"] % HS_ROOM_LAYOUT_FURNITURE_WIDTH;
        local _y = _value["value"] / HS_ROOM_LAYOUT_FURNITURE_WIDTH;
        local _v = m_data[_x][_y];

        m_cursor_x = _x;
        m_cursor_y = _y;
        local _pet_move = _erase_furniture( _x, _y);

//家具の移動、やることは設置
        local _ret = _exec_room_furniture_set(_v - 1, _pet_move);
        if (_ret) {//キャンセルしたとき
          m_data[_x][_y] = _v;
          _set_set_furniture( _x , _y, _v);//内部データへセット
          m_control.roomGuiSetFurniture( m_cursor_chara_select, _x , _y, _v);//セーブデータへ書き込み

//ペットを外していた場合、元の位置に戻す
          if (_pet_move) 
            m_control.roomGuiSetCharaPetPos(m_cursor_chara_select,_pet_move - 1, _y * HS_ROOM_LAYOUT_FURNITURE_WIDTH + _x + 1);

          _draw_furniture();
        } else {
          m_make_over_cursor_x = m_cursor_x + c_make_over_icon_width;
          m_make_over_cursor_y = m_cursor_y;
        }

      } else if (_value["mode"] == MAKEOVER_MODE.EMOTE_MOVE) {
printf("emote_move\n\n");

        local _ret = _exec_room_emote_move();
      }
    }

//    m_motion_make_over.setVariable("room_common_pos",1);
//    m_motion_make_over.animateVariable("room_common_pos",0,20);
    m_motion_make_over.setVariable("room_common_pos",0);
    m_motion_make_over_fg.setVariable("room_common_pos",0);

//消去モーション
    m_motion_make_over.setVariable("left_menu_anime",2);

//ペットのパーティクルのために強制再生
    m_motion.play("stand",MOTION.FORCE);
    m_motion.progress(1);
    m_motion_fg.play("stand",MOTION.FORCE);
    m_motion_fg.progress(1);

    m_motion_make_over.visible = false;
    m_motion_make_over_fg.visible = false;
    m_emote_x_diff = 0;
    _draw_emote();
    m_motion.visible = true;
    m_motion_fg.visible = true;

    _draw_room_info();
    _draw_ticket();
    _draw_pet();

    _draw_furniture();
  }



  function _update_mission_cat() {
    m_motion_mission.setVariable("mission_flow",0);

    m_motion_mission.progress(1);
    for( local i=0;i<c_mission_category;i++) {
      local _motion = m_motion_mission.getLayerMotion(format("mission_button_%02d",i+1));
      if (_motion) {
//        _motion.setVariable("mission_cat_button_state",(i < 2) ? 0 : 2 );
        _motion.setVariable("mission_cat_label",i);

        local _mission_num = m_control.getRoomMissionNum(i);
        local _rate = 0;
        for (local j=0; j<_mission_num;j++) {
          if (m_control.roomGuiGetMissionClear( c_mission_offset[i] + j, m_cursor_chara_select)) _rate += 100;
        }
        _rate /= _mission_num;
        if (_rate < 0) _rate = 0;
        if (_rate >= 100) _rate = 100;

        local _mot = _motion.getLayerMotion("kouryaku_**0");
        if (_mot) _mot.setVariable("gsp_num", _rate % 10 );
        _mot = _motion.getLayerMotion("kouryaku_*0*");
        if (_mot) _mot.setVariable("gsp_num", (_rate > 9)  ? (_rate /  10) % 10 : 10);
        _mot = _motion.getLayerMotion("kouryaku_0**");
        if (_mot) _mot.setVariable("gsp_num", (_rate > 99) ? (_rate / 100) % 10 : 10);

        _motion.setVariable("mission_cat_rate_comp", _rate == 100 ? 1 : 0);

      }
    }
  }

//出撃ミッション選択メニュー
  function _exec_mission_select() {
//ミッション情報取得のために機体を先にセット
    m_control.setNowMissionFighter(m_cursor_chara_select);
    m_motion_mission.setVariable("mission_player",m_cursor_chara_select);
    _update_mission_cat();

    m_motion_mission.setVariable("mission_cat_cursor",m_cursor_mission_cat);
    m_motion_mission.setVariable("mission_list_cursor",m_cursor_mission);

    m_motion_mission.setVariable("button_caption",2);

    m_motion_mission.visible = true;

    system_wait();

    local _ret = null;
    local _exit = false;

    if (m_mission_after) {
      m_mission_after = false;
      local _ret_mission = _exec_mission_mission(m_cursor_mission_cat);
      if (_ret_mission != null) {
        _exit = true;
        _ret = _ret_mission;
      }
    }

    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();  // SE再生
        local _ret_mission = _exec_mission_mission(m_cursor_mission_cat);
        if (_ret_mission != null) {
          _exit = true;
          _ret = _ret_mission;
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_mission_cat > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_mission_cat -= 1;
          m_motion_mission.animateVariable("mission_cat_cursor",m_cursor_mission_cat.tofloat() ,10);
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_mission_cat < c_mission_category - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_mission_cat += 1;
          m_motion_mission.animateVariable("mission_cat_cursor",m_cursor_mission_cat.tofloat() ,10);
        }
      }
      system_wait();
    }

    m_motion_mission.visible = false;
    return _ret;
  }

  function _calc_mission_motion(_mission) {
    return _mission + 1;

/*
    local _cat = m_control.getMissionCategory(_mission);
    local _index = m_control.getMissionDispNum(_mission);

    local _table_mission = [1,11,61,71,81,91];
    return _table_mission[_cat] + _index;
*/
  }
  function _update_mission_mission(_cat) {
    for (local i=0;i<c_mission_height;i++) {
      local _index = c_mission_offset[_cat] + m_mission_scroll[_cat] + i;

      local _lock = 0;
      if (_cat == ROOM_CAT_STORY && _index != 11) {
        local _clear = m_control.roomGuiGetMissionClear(_index - 1, m_cursor_chara_select);
//printf("%d clear = %d\n",i - 1,_clear);
        if (_clear == 0) _lock = 1;
      }

      local _v = m_control.roomGuiGetMissionStarData( _index, m_cursor_chara_select);
      local _motion = m_motion_mission.getLayerMotion(format("mission_%02d",i+1));
      if (_motion) {
        _motion.setVariable("mission_no", _calc_mission_motion(_index));
        _motion.setVariable("mission_star_type", _v.type);
        _motion.setVariable("mission_star_big", _v.big);
        _motion.setVariable("mission_star_small", _v.small);

        _motion.setVariable("mission_state", _lock);
      }
    }

    if (_cat == 1) {
      if (m_mission_scroll[_cat] == 0) {
        m_motion_mission.setVariable("list_cursor_type",3);
      } else if (m_mission_scroll[_cat] == c_mission_scroll_max[_cat]) {
        m_motion_mission.setVariable("list_cursor_type",2);
      } else {
        m_motion_mission.setVariable("list_cursor_type",1);
      }
    } else {
      m_motion_mission.setVariable("list_cursor_type",0);
    }
  }

//出撃ミッション選択メニュー
  function _exec_mission_mission(_cat) {
    m_motion_mission.setVariable("mission_flow",1);
    m_motion_mission.setVariable("mission_cat_label",_cat);
    m_motion_mission.setVariable("mission_list_cursor",m_cursor_mission);

    m_motion_mission.setVariable("button_caption",2);

    m_motion_mission.progress(1);
    _update_mission_mission(_cat);

    system_wait();

    local _ret = null;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A) && (_cat <= ROOM_CAT_STORY || m_cursor_mission < m_control.getRoomMissionNum(_cat))) {
        local _mission = c_mission_offset[_cat] + m_mission_scroll[_cat] + m_cursor_mission;
        local _lock = 0;
        if (_cat == ROOM_CAT_STORY && _mission != 11) {
          local _clear = m_control.roomGuiGetMissionClear(_mission - 1, m_cursor_chara_select);
printf("%d clear = %d\n",_mission - 1,_clear);
          if (_clear == 0) _lock = 1;
        }
        if ( _lock == 0) {
          ::g_menu_sound.on_decide();  // SE再生
          local _support = _exec_mission_support(_mission);
          if (_support != null) {
            _exit = true;
            _ret = {};
            _ret["mission"] <- _mission;
            _ret["support"] <- _support;
            m_control.playVoiceScene_sortie();  // ボイス
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_mission > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_mission -= 1;
          m_motion_mission.animateVariable("mission_list_cursor", m_cursor_mission.tofloat(), c_mission_cursor_anime_frame);
        } else if ( m_cursor_mission == 0) {
          if (m_mission_scroll[_cat] > 0) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_mission_scroll[_cat]--;
            _update_mission_mission(_cat);
          }
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_mission < c_mission_height - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_mission++;
          m_motion_mission.animateVariable("mission_list_cursor", m_cursor_mission.tofloat(), c_mission_cursor_anime_frame);
        } else if (m_cursor_mission == c_mission_height - 1) {
          if (m_mission_scroll[_cat] < c_mission_scroll_max[_cat]) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_mission_scroll[_cat]++;
            _update_mission_mission(_cat);
          }
        }
      } else if (m_input.keyPressed(KEY.L) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.L3)) ) {
        if (m_mission_scroll[_cat] > 0) {
          local _move = -10;
          if (m_mission_scroll[_cat] < 10) _move = - m_mission_scroll[_cat];
          ::g_menu_sound.on_move_cursor();// SE再生
          m_mission_scroll[_cat] += _move;
          _update_mission_mission(_cat);
        }
      } else if (m_input.keyPressed(KEY.R) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.R3)) ) {
        if (m_mission_scroll[_cat] < c_mission_scroll_max[_cat]) {
          local _move = 10;
          if (m_mission_scroll[_cat] > c_mission_scroll_max[_cat] - 10) _move = c_mission_scroll_max[_cat] - m_mission_scroll[_cat];
          ::g_menu_sound.on_move_cursor();// SE再生
          m_mission_scroll[_cat] += _move;
          _update_mission_mission(_cat);
        }
      }

      system_wait();
    }

//ミッションカテゴリー表示へ
    _update_mission_cat();
    return _ret;
  }


//出撃ミッション選択メニュー
  function _exec_mission_support(_mission) {
    m_motion_mission.setVariable("mission_flow",2);
    m_motion_mission.setVariable("mission_cursor_pos",m_cursor_support);
    m_motion_mission.setVariable("mission_success",m_control.getMissionWinConditionMotionVariable(_mission));
    m_motion_mission.setVariable("mission_fail",m_control.getMissionLoseConditionMotionVariable(_mission));
    m_motion_mission.setVariable("button_caption",0);

    local _spt = m_control.getMissionSupportType(_mission);
//    m_motion_mission.setVariable("support_type",(_spt == SPT_SELECT) ? 0 : 1);

    local _table = [ 1, 2, 3 ,4,5,6,7,8,9,10,11,1,    0,0,0,0,0];
    m_motion_mission.setVariable("support_type",_table[_spt]);

    local _speed = m_control.roomGuiGetMissionSkill(_mission,m_cursor_chara_select) + 1;
    if (_spt == SPT_ARRANGE_SPEED) {
      if (_speed >= 100) {
        m_motion_mission.setVariable("spd_lv_max", 1);
      } else {
        m_motion_mission.setVariable("spd_lv_max", 0);
      }
    }

    m_motion_mission.progress(1);

//スピードアレンジのスピード表示
    if (_spt == SPT_ARRANGE_SPEED) {
      if (_speed < 100) {
        local _motion = m_motion_mission.getLayerMotion("spd_lv_num_xx0");
        if (_motion) _motion.setVariable("gsp_num",_speed % 10);
        _motion = m_motion_mission.getLayerMotion("spd_lv_num_x0x");
        if (_motion) _motion.setVariable("gsp_num",_speed < 10 ? 10 : (_speed / 10) % 10);
      }
    }

    local _motion = m_motion_mission.getLayerMotion("mission_detail_win");
    if (_motion) {
      local _var = _calc_mission_motion(_mission);
//タイトル部分
      local _mot = _motion.getLayerMotion("mission_txt_title");
      if (_mot) _mot.setVariable("mission_no", _var);

//キャラによって変わる詳細
      if (_var >= 12 && _var <= 23) {
        local _chara = (m_cursor_chara_select == 3) ? 2 : m_cursor_chara_select;
        _var = (((_var - 12) + _chara * 4) % 12) + 12;
      }
//詳細説明部分
      _mot = _motion.getLayerMotion("mission_txt_desc");
      if (_mot) _mot.setVariable("mission_no", _var);
    }


    if (_mission >= 71) {
      local _table = [
        [ 0,4,8,0,5,  0,0,0,0,0,   16,0,4,8,12,16,8,12, 0,0,  12,0,0,0,  0,0,0,0,0,0 ],
        [ 4,2,0,0,5,  0,0,0,0,0,   16,4,8,0,12,16,0,12, 0,0,  12,4,4,4,  0,0,0,0,0,0 ],
        [ 9,2,0,0,5,  0,0,0,0,0,   16,8,0,4,12,16,4,12, 0,0,  12,8,8,8,  0,0,0,0,0,0 ],
        [ 9,2,0,0,5,  0,0,0,0,0,   16,8,0,4,12,16,4,12, 0,0,  12,8,8,8,  0,0,0,0,0,0 ],
      ];
      local _table_scene_no = [
        [ 0,0,0,0,1,  0,0,0,0,0,   0,0,0,0,0,2,0,0, 0,0,  0,0,0,0, 0,0,0,0,0,0 ],
        [ 0,2,0,0,1,  0,0,0,0,0,   0,0,0,0,0,2,0,0, 0,0,  0,0,0,0, 0,0,0,0,0,0 ],
        [ 1,2,0,0,1,  0,0,0,0,0,   0,0,0,0,0,2,0,0, 0,0,  0,0,0,0, 0,0,0,0,0,0 ],
        [ 1,2,0,0,1,  0,0,0,0,0,   0,0,0,0,0,2,0,0, 0,0,  0,0,0,0, 0,0,0,0,0,0 ],
      ];

      m_motion_mission.setVariable("mission_area", _table[m_cursor_chara_select][_mission - 71]);
      m_motion_mission.setVariable("scene_no", _table_scene_no[m_cursor_chara_select][_mission - 71]);
    } else if (_mission == 38) {
      m_motion_mission.setVariable("mission_area", 23);
      m_motion_mission.setVariable("scene_no", 5);
    } else {
      local _table = [
        [ 0, 1, 2, 3,   4, 5, 6, 7,   8, 9,10,11,  8, 9,10,11,   4, 5, 6, 7,  12,13,14,15, 16,17,18,19,20, 21, 22,22,22,22,22,   0,0,0,0,0,0,0, 0,0 ,22 ],
        [ 4, 5, 6, 7,   8, 9,10,11,   0, 1, 2, 3,  0, 1, 2, 3,   8, 9,10,11,  12,13,14,15, 16,17,18,19,20, 21, 22,22,22,22,22,   0,0,0,0,0,0,0, 0,0 ,22 ],
        [ 8, 9,10,11,   0, 1, 2, 3,   4, 5, 6, 7,  4, 5, 6, 7,   0, 1, 2, 3,  12,13,14,15, 16,17,18,19,20, 21, 22,22,22,22,22,   0,0,0,0,0,0,0, 0,0 ,22 ],
        [ 8, 9,10,11,   0, 1, 2, 3,   4, 5, 6, 7,  4, 5, 6, 7,   0, 1, 2, 3,  12,13,14,15, 16,17,18,19,20, 21, 22,22,22,22,22,   0,0,0,0,0,0,0, 0,0 ,22 ],
      ];
      local _table_scene_no = [ 0,1,2,3, 0,1,2,3, 0,1,2,3, 0,1,2,3, 0,1,2,3, 0,1,2,3, 0,2,4,1,0,3, 5,5,5,5,5,  0,0,0,0,0,0,0, 0,0 ,5 ];

      m_motion_mission.setVariable("mission_area", _table[m_cursor_chara_select][m_control.getMissionAcChallengeIdx(_mission)]);
      m_motion_mission.setVariable("scene_no", _table_scene_no[m_control.getMissionAcChallengeIdx(_mission)]);
    }


///    m_motion_mission.setVariable("recommend_pos", 0-3);

//サポートボタン
    m_motion_mission.setVariable("support_btn_a", 0);
    if (_spt == SPT_EASY) {
      _motion = m_motion_mission.getLayerMotion("support_a");
      if (_motion) _motion.setVariable("support_btn_a", 1);
      _motion = m_motion_mission.getLayerMotion("support_b");
      if (_motion) _motion.setVariable("support_btn_a", 1);
    }
    if (_spt == SPT_C_NOT) {
      _motion = m_motion_mission.getLayerMotion("support_c");
      if (_motion) _motion.setVariable("support_btn_a", 2);
    }

/*
    if (_spt == SPT_SELECT) {
      m_motion_mission.setVariable("misson_ico_autobarrier", (m_cursor_support < 2) ? 1 : 0);
    } else {
      local _table = [1,1,0,0,0, 1,1,1,0, 1,0,1];
      m_motion_mission.setVariable("misson_ico_autobarrier", _table[_spt]);
    }
*/

    for (local i=0;i<4;i++) {
      local _gain = m_control.getMissionGainMoneyAdd(_mission, i);

      local _motion = m_motion_mission.getLayerMotion(format("reward_%1d",i+1));
      if (_motion) {
        local _mot = _motion.getLayerMotion("reward_num_xx0");
        if (_mot) _mot.setVariable("gsp_num", _gain % 10 );
        _mot = _motion.getLayerMotion("reward_num_x0x");
        if (_mot) _mot.setVariable("gsp_num", (_gain > 9)  ? (_gain /  10) % 10 : 10);
        _mot = _motion.getLayerMotion("reward_num_0xx");
        if (_mot) _mot.setVariable("gsp_num", (_gain > 99) ? (_gain / 100) % 10 : 10);
      }
    }

    system_wait();

    local _ret = null;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();  // SE再生
        _exit = true;

        _ret = m_cursor_support;
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生

        m_motion_mission.setVariable("button_caption",2);

        _exit = true;
      } else if (_spt == SPT_SELECT && m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_support > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_support -= 1;
          m_motion_mission.animateVariable("mission_cursor_pos",m_cursor_support,c_mission_cursor_support_anime_frame);
          m_control.playVoiceScene_titleCall_doesu(m_cursor_support); // ボイス

//          m_motion_mission.setVariable("misson_ico_autobarrier", (m_cursor_support < 2) ? 1 : 0);
        }
      } else if (_spt == SPT_SELECT && m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_support < c_cursor_support_max) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_support += 1;
          m_motion_mission.animateVariable("mission_cursor_pos",m_cursor_support,c_mission_cursor_support_anime_frame);
          m_control.playVoiceScene_titleCall_doesu(m_cursor_support); // ボイス

//          m_motion_mission.setVariable("misson_ico_autobarrier", (m_cursor_support < 2) ? 1 : 0);
        }
      }

      system_wait();
    }

    m_motion_mission.setVariable("mission_flow",1);
    return _ret;
  }
};


