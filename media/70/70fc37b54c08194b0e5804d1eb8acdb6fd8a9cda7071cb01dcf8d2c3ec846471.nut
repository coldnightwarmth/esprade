//----------------------------------------------------------------------
// コントローラー設定
//----------------------------------------------------------------------
const s_no_thread = 0

enum SubItemId {
  BUTTON_CIRCLE,
  BUTTON_CROSS,
  BUTTON_TRIANGLE,
  BUTTON_SQUARE,
  BUTTON_R1,
  BUTTON_R2,
  BUTTON_L1,
  BUTTON_L2,
  BUTTON_R3,
  BUTTON_L3,
  BUTTON_OPTION,

  NUM,
};
enum CONST {
  BUTTON_NUM = 10,
  BUTTON_NUM_NX = 8,
  RAPID_KIND = 7,
};


s_setting_controller_thread_running <- false;
s_setting_controller_thread_running2 <- false;
s_setting_controller_thread_running3 <- false;

s_setting_controller_thread_stop <- [false, false, false];
s_ret <- [0,0,0];

s_setting_controller_motion <- null;
s_assign_controller_motion <- null;

s_assign_controller_exec <- null;

s_title_control <- null;

s_setting_controller_exit_dialog <- null;

function setting_controller(_title_control = null)
{
  local _setting_controller_main = SettingControllerMain();
  _setting_controller_main.init(_title_control);
  return _setting_controller_main.exec();
}

class SettingControllerMain {
  layer = null

  constructor() {};

  function init(_title_control) {
    s_title_control = _title_control;

// レイヤを作成
    layer = ScaledLayer(util_get_menu_layerFolder());
    layer.smoothing = true; // レイヤスムージング
    layer.visible = true;

    s_rsc_pause_main_motion.init(conv_path("motion/title_ui_option.psb"));
    layer.registerMotionResource( s_rsc_pause_main_motion.get(conv_path("motion/title_ui_option.psb")) ); // レイヤにモーションリソースを登録
    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    // モーションを作成
    s_setting_controller_motion = Motion(layer);
    s_setting_controller_motion.visible = true;
    s_setting_controller_motion.chara = "controller";
    s_setting_controller_motion.play("stand", 0);
    s_setting_controller_motion.setPriority(200);
    s_setting_controller_motion.progress(1);//モーションレイヤーの取得に必要
    s_setting_controller_motion.setVariable("guide_state", 1);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        s_setting_controller_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    s_assign_controller_motion = Motion(layer);
    s_assign_controller_motion.visible = false;
    s_assign_controller_motion.chara = "controller_assign";
    s_assign_controller_motion.play("stand", 0);
    s_assign_controller_motion.setPriority(201);
    s_assign_controller_motion.progress(1);//モーションレイヤーの取得に必要

    s_setting_controller_exit_dialog = false;
  }
  function exec() {
    local s_setting_controller_thread = null;
    local s_setting_controller_thread2 = null;
    local s_setting_controller_thread3 = null;

    s_setting_controller_thread_stop[0] = false;
    s_setting_controller_thread_stop[1] = false;
    s_setting_controller_thread_stop[2] = false;

    s_setting_controller_thread_running = true;
    s_setting_controller_thread = fork(setting_controller_func1.bindenv(this));
    s_setting_controller_thread_running2 = true;
    s_setting_controller_thread2 = fork(setting_controller_func2.bindenv(this));
    s_setting_controller_thread_running3 = true;
    s_setting_controller_thread3 = fork(assign_controller_func.bindenv(this));

    while (s_setting_controller_thread_running && s_setting_controller_thread_running2) {
//NX、コントローラサポートアプレットを呼び出し
      if (System.getSpec() == "nx" && ::g_input.keyPressed(KEY.X)) {
        SystemEtc.controllerSupportApplet(0,2);
      }
      wait();
    }

    if (s_setting_controller_thread_running) {
      s_setting_controller_thread_stop[0] = true;
      while (s_setting_controller_thread_running) wait();
    }
    if (s_setting_controller_thread_running2) {
      s_setting_controller_thread_stop[1] = true;
      while (s_setting_controller_thread_running2) wait();
    }
    if (s_setting_controller_thread_running3) {
      s_setting_controller_thread_stop[2] = true;
      while (s_setting_controller_thread_running3) wait();
    }

    s_setting_controller_thread = null;
    s_setting_controller_thread2 = null;
    s_setting_controller_thread3 = null;
    s_setting_controller_motion = null;
    s_assign_controller_motion = null;

// 設定変更を完了する
/*
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_PAD);
*/
    local value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD);
    local res = value.is_change();
    if (res) ::g_systemdata.RequestAutosave(res); // AUTOセーブ要求


//セーブはセッティングを抜けるときにまとめて行う    ::g_systemdata.TryAutosave(); // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system();

    if (s_ret[0]) return s_ret[0];
    if (s_ret[1]) return s_ret[1];
    if (s_ret[2]) return s_ret[2];

    return s_ret[0];
  }

  function setting_controller_func1()
  {
    local menu = SettingController(0,s_setting_controller_motion);
    s_ret[0] = menu.exec();
    s_setting_controller_thread_running = false;
  }
  function setting_controller_func2()
  {
    local menu = SettingController(1,s_setting_controller_motion);
    s_ret[1] = menu.exec();
    s_setting_controller_thread_running2 = false;
  }
  function assign_controller_func()
  {
    local menu = AssignController(s_assign_controller_motion);
    s_ret[2] = menu.exec();
    s_setting_controller_thread_running3 = false;
  }
}


function mode_setting_pad_get_config(_config_basename = null)
{
  if (null == _config_basename) {
    _config_basename = "mode_setting_pad_default";
  }

  local config_path = conv_path( "config/" + _config_basename + ".psb" );
  return ::util_load_config(config_path);
}

function mode_setting_pad_create_paramLists_btn() 
{
  local paramLists_btn = [];
  for (local player_no = 0; player_no < EmuTaskConst.PLAYER_NUM_MAX; player_no++) {
    local button_array = [];
    for (local platform_button_no = 0; platform_button_no < PlatFormButtonId.NUM; platform_button_no++) {
      local emu_button_array = [];
      for (local emu_button_no = 0; emu_button_no < EMU_BUTTON_NUM_MAX; emu_button_no++) {
        emu_button_array.append(0);
      }
      button_array.append(emu_button_array);
    }
    paramLists_btn.append( button_array );
  }
  return paramLists_btn;
}


class SettingController extends MenuSettingBase {
  m_cursor_move_count = null;

  m_paramLists_trg = null;
  m_paramLists_IDs = null;
  m_paramLists_rpd = null;
  m_paramLists_btn = null;

  m_title_prof = null;
  m_config = null;
  m_input = null;

  m_key_define = [1,2,4, 0x400, 0x200,0x4000,0x10000,0x20000,7,0];
  m_data = null;//スクワルのメンバ変数、あらかじめあると共有化される
  m_data_asign  = [0,1,2,3, 4,5,7,8,6,9, 10];
  m_data_asign2 = [0,1,2,3, 4,5,8,6,7,9, 10];

  m_data_rapid = null;
  m_data_rapid_speed = null;
  m_data_rapid_speed_const  = [0,10,10,12,15, 20,30];
  m_data_rapid_speed_const2 = [0, 1,10,12,15, 20,30];
  m_data_motion = null;

  m_player = null;

  m_motion = null;

  m_data_backup1 = null;
  m_data_rapid_speed_backup1 = null;
  m_data_backup2 = null;
  m_data_rapid_speed_backup2 = null;

  m_rapid_enable_num = null;

//タイトル個別の定義
  m_title_param = null;

//nx対応でボタンの数を変更できるようにします
  m_button_num = null;
  m_nx_button_osusowake = null;

  m_param_id = null;

  constructor(_player,_motion) {
    MenuSettingBase.constructor(::g_CommonSession, null);
    m_player = _player;
    m_motion = _motion;

    m_data             = [0,0,0,0, 0,0,0,0,0,0, 0];
    m_data_rapid       = [0,0,0,0, 0,0,0,0,0,0, 0];
    m_data_rapid_speed = [0,0,0,0, 0,0,0,0,0,0, 0];
    m_data_motion      = [0,0,0,0, 0,0,0,0,0,0, 0];

    m_data_backup1 =             [0,0,0,0,0, 0,0,0,0,0, 0];
    m_data_rapid_speed_backup1 = [0,0,0,0,0, 0,0,0,0,0, 0];
    m_data_backup2 =             [0,0,0,0,0, 0,0,0,0,0, 0];
    m_data_rapid_speed_backup2 = [0,0,0,0,0, 0,0,0,0,0, 0];

//連射設定できるボタン定義の数（まだ数だけで定義します）
    m_rapid_enable_num = 3;

    if (System.getSpec() == "nx")
      m_button_num = CONST.BUTTON_NUM_NX;
    else
      m_button_num = CONST.BUTTON_NUM;
    m_nx_button_osusowake = false;

    if (System.getSpec() == "nx")
      m_param_id = ["Acircle","Bcross","Xtriangle","Ysquare","R1","R2","L1","L2"];
    else
      m_param_id = ["Acircle","Bcross","Xtriangle","Ysquare","R1","R2","L1","L2","R3","L3"];

    controler_assign_update();
  }

  function controler_assign_update() {
    local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();

//printf("controler_assign_update m_player %d : %d %d\n\n",m_player,paramLists_IDs[0],paramLists_IDs[1]);

//NX、バインドを使わないようにしたらinputAtできるようになった
    if (System.getSpec() == "nx") {
      if (paramLists_IDs[m_player] >= 0) {
//デバッグパッド抜きで、本来のコントローラだけ
        if (m_player == 0) {
          local _input = g_inputHub.inputAt(9);
          if (_input.isConnected()) {
            m_menu_frame.input = _input;
            m_input = _input;
          } else {
            m_menu_frame.input = g_inputHub.inputAt(paramLists_IDs[m_player] + 1);//2Pバインドされたインプトハブ
            m_input = g_inputHub.inputAt(paramLists_IDs[m_player] + 1);
          }
        } else {
          m_menu_frame.input = g_inputHub.inputAt(paramLists_IDs[m_player] + 1);//2Pバインドされたインプトハブ
          m_input = g_inputHub.inputAt(paramLists_IDs[m_player] + 1);
        }
      } else {
        m_menu_frame.input = null;
        m_input = null;
      }
    } else {
      if (paramLists_IDs[m_player] >= 0) {
        m_menu_frame.input = g_inputHub.inputAt(paramLists_IDs[m_player]);//2Pバインドされたインプトハブ
        m_input = g_inputHub.inputAt(paramLists_IDs[m_player]);
      } else {
        m_menu_frame.input = null;
        m_input = null;
      }
    }

  }

  function init() {
    m_itemKey = ::getItemKey(format("setting_controller%1d",m_player));

    this.init_param(m_itemKey, CONFIG_SETTING_CONTROLLER_PATH);
    this._init_menu();

//タイトル個別の定義読み込み
    m_title_param = ::util_load_config(::conv_path(CONFIG_TITLE_SETTING_CONTROLLER_PATH));

    if ("rapid_enable_num" in m_title_param) m_rapid_enable_num = m_title_param["rapid_enable_num"];

    m_menu_frame.set_motion_menu_motion(m_motion,format("cursor%1d",m_player+1));//menu_frame_base.nut
    m_menu_frame.m_motion_cursor_variable = format("cursor%1d",m_player+1);

    m_cursor_move_count = 0;
  }

  function _init_index_from_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {

        case "Preset":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_preset(m_player);
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;

        default:
          if (null != itemKey && no >= 2) {
//printf("no = %d m_data %x ",no-2,m_data[m_data_asign[no-2]]);
            
            local sub_index = 0;

            foreach(i , _v in  m_key_define) {
//printf("[%d = %x]",i,_v);
              if (i<3) {
                if ((m_data[m_data_asign[no-2]] & 0xfff) == _v) { 
                  sub_index = i;
                  break;
                }
              } else {
                if (m_data[m_data_asign[no-2]] == _v) { 
                  sub_index = i;
                  break;
                }
              }
//              if (m_data[no-2] == _v) sub_index = i;
            }

//printf(" sub_index = %d\n",sub_index);

            if (0 <= sub_index) {
              setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
            }
          }
          break;
        }
      }
    }
  }


  function _init_menu() {
//キーコンフィグ設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key_unit(m_player,m_data);
//連射速度設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_unit(m_player,m_data_rapid_speed);

//キーコンフィグ設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key_unit(0,m_data_backup1);
//連射速度設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_unit(0,m_data_rapid_speed_backup1);
//キーコンフィグ設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key_unit(1,m_data_backup2);
//連射速度設定のセーブデータから読み込み
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_rapid_speed_unit(1,m_data_rapid_speed_backup2);



    foreach (i , v in m_data_rapid_speed) {
//printf("%02d=%08x %02d :",i,m_data[i],v);
      if (m_data[i] & 0x8000) {
        if (m_data[i] & 0x40000) {
          m_data_rapid[m_data_asign2[i]] = 1;
        } else {
//printf("%d %d\n",i,v);
          foreach (j , vv in m_data_rapid_speed_const2) {
            if ( v == vv ) {
              m_data_rapid[m_data_asign2[i]] = j;
//printf("v %d vv %d j %d\n",v,vv,j);
            }
          }
        }
      } else {
        m_data_rapid[m_data_asign2[i]] = 0;
      }
    }
//printf("\n");

    this._init_index_from_systemdata();
  }

  function mainloop_begin() {
    this.open();

    local _value = m_menu_frame.get_current_subitem_value("Preset");
    this._init_by_preset(_value);

    _set_systemdata();

//起動時のアップデート
    if (System.getSpec() == "nx") _nx_update_joycon();

    on_move_cursor();
  }
  
  function mainloop_end() {
    this.close();

//MYSET連射がガジェット表示とずれてしまう問題の修正
    ::util_system_set_rapid_speed(m_player);

    setItemKey(format("setting_controller%1d",m_player), m_itemKey);
  }

  function _get_button_no(_itemKey) {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (_itemKey == itemKey && no >= 2 && no < 2 + CONST.BUTTON_NUM) {
        return no-2;
      }
    }
    return null;
  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {
    case "Preset":
      m_menu_frame.backup();

      local _value = m_menu_frame.get_current_subitem_value("Preset");

      local _motion = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_preset_2p" : "controller_preset_1p");
      if (_motion) {
        _motion.setVariable("setting",m_param["Preset"].motion_offset + _value);

        local itemnum = m_param[m_itemKey].subitem.form.len();
        _motion.setVariable("sankaku",(_value == 0) ? 1 : ((_value == itemnum-1) ? 3 : 2) );
      }
      this._init_by_preset(_value);

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_preset(m_player,_value);

      m_menu_frame._init_param(m_param);
      m_menu_frame.reset();
      on_move_cursor();

      break;
    default: // 設定項目
      m_menu_frame.backup();

      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_preset(m_player,3);
      setting_subitem_set_value(m_param["Preset"]["subitem"], 3);
      _motion_preset(m_player,3);

      m_menu_frame._init_param(m_param);
      m_menu_frame.reset();

      local _button_no = _get_button_no(m_itemKey);
      local _index = m_menu_frame.get_current_subitem_value(m_itemKey);

      if (m_ret_menu_frame == MenuFramePollResult.DECIDE_SQUARE) {
        if (_button_no != null && _index < m_rapid_enable_num) {//保険だが連射設定可能項目数
          m_data_rapid[_button_no] = (m_data_rapid[_button_no] + 1) % CONST.RAPID_KIND;

//title_profに連射MYSET仕様を記述
          local _title_prof = get_current_title_prof();
          if (!("controller" in _title_prof && "rapid_myset_enable" in _title_prof.controller && _title_prof.controller.rapid_myset_enable)) {
            if (m_data_rapid[_button_no] == 1) m_data_rapid[_button_no] = 2;
          }

          m_data_rapid_speed[m_data_asign[_button_no]] = m_data_rapid_speed_const[m_data_rapid[_button_no]];
        }
      } else {
        if (_button_no != null && _index >= m_rapid_enable_num) {//連射設定可能項目数をtitle_setting_controller.jsonに記述するようにしました
          m_data_rapid[_button_no] = 0;
          m_data_rapid_speed[m_data_asign[_button_no]] = 0;
        }

//title_profにRAPIDとABCを使うかを記述します、使わない場合スキップします
        local _title_prof = get_current_title_prof();
        if (!("controller" in _title_prof && "setting_rapid_abc_enable" in _title_prof.controller && _title_prof.controller.setting_rapid_abc_enable)) {
          if (_button_no != null) {
            if (_index == 7) {
              _index = 9;

              local subitem = m_menu_frame.get_subitem_work(m_itemKey);
              subitem.index = _index;
            } else if (_index == 8) {
              _index = 6;

              local subitem = m_menu_frame.get_subitem_work(m_itemKey);
              subitem.index = _index;
            }
          }
        }
      }

      m_data_motion[_button_no] = _index;
      _motion_button(m_itemKey);//□の有効化はここで行われる

//セーブデータへキーコンフィグと連射速度設定
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_emu_key_unit(m_player,m_data);
      ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_unit(m_player,m_data_rapid_speed);

      break;
    }
    return true;
  }

  function _motion_preset(_player , _value) {
    local _motion = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_preset_2p" : "controller_preset_1p");
    if (_motion) {
      _motion.setVariable("setting",m_param["Preset"].motion_offset + _value);
      local itemnum = m_param["Preset"].subitem.form.len();
      _motion.setVariable("sankaku",(_value == 0) ? 1 : ((_value == itemnum-1) ? 3 : 2) );
    }
  }

  function _motion_button(_itemKey) {
    local _button_no = _get_button_no(m_itemKey);
    if (_button_no == null) return;

    local _value = m_menu_frame.get_current_subitem_value(_itemKey);
    local _subitem = m_menu_frame.get_subitem_work(_itemKey);

    if (_value < m_rapid_enable_num) {//SHOT WEAPON OPTIONだけ連射設定ができる、ものから数を定義できるようにしました
       _subitem.decide_button_square = true;
    } else {
       _subitem.decide_button_square = false;
    }

    m_data[m_data_asign[_button_no]] = m_key_define[_value];
    if (m_key_define[_value] < 8) {
      if (m_data_rapid[_button_no] == 1) {
        m_data[m_data_asign[_button_no]] = m_key_define[_value] + 0x48000;
      } else if (m_data_rapid[_button_no] >= 2) {
        m_data[m_data_asign[_button_no]] = m_key_define[_value] + 0x8000;
      }
    }

    local _motion_pl = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_2p" : "controller_1p");
    if (_motion_pl) {
      local _motion = _motion_pl.getLayerMotion(format("set%02d_state",_button_no + 1));
      if (_motion) {
        _motion.setVariable("setting",m_param[_itemKey].motion_offset + _value);
        local itemnum = 10;
        _motion.setVariable("sankaku",(_value == 0) ? 1 : ((_value == itemnum-1) ? 3 : 2) );
      }

      _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",_button_no+1));
      if (_motion) {
        local _v = m_data_rapid[_button_no];
        if (_v == 1) {
          _v = 6;
        } else if (_v > 1) {
          _v--;
        }
        _motion.setVariable("controller_rapid",_v);
      }
    }
  }

  function _set_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        local value = m_menu_frame.get_current_subitem_value(itemKey);
        switch ( itemKey ) {
        case "Preset":
          _motion_preset(m_player,value);
          break;
        default:
          if (no >= 2 && no < 2 + CONST.BUTTON_NUM) {

            local _button_no = no-2;
            local _subitem = m_menu_frame.get_subitem_work(itemKey);

            if (value < m_rapid_enable_num) {//SHOT WEAPON OPTIONだけ連射設定ができる、ものから数を定義できるようにしました
              _subitem.decide_button_square = true;
            } else {
              _subitem.decide_button_square = false;
            }

            m_data[m_data_asign[_button_no]] = m_key_define[value];
            if (m_key_define[value] < 8) {
              if (m_data_rapid[_button_no] == 1) {
                m_data[m_data_asign[_button_no]] = m_key_define[value] + 0x48000;
              } else if (m_data_rapid[_button_no] >= 2) {
                m_data[m_data_asign[_button_no]] = m_key_define[value] + 0x8000;
              }
            }

            local _motion_pl = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_2p" : "controller_1p");
            if (_motion_pl) {
              local _motion = _motion_pl.getLayerMotion(format("set%02d_state",no-1));
              if (_motion) {
                _motion.setVariable("setting",m_param[itemKey].motion_offset + value);
                local itemnum = 10;
                _motion.setVariable("sankaku",(value == 0) ? 1 : ((value == itemnum-1) ? 3 : 2) );
              }

              _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",no-1));
              if (_motion) {
                local _v = m_data_rapid[_button_no];
                if (_v == 1) { _v = 6; } else if (_v > 1) { _v--; }
                _motion.setVariable("controller_rapid",_v);
              }
            }
          }
          break;
        }
      }
    }
  }

//プリセット設定のセット、連射はすべてOFF
  function _set_preset_data_set(_preset)
  {
    local _motion_pl = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_2p" : "controller_1p");

    if (_motion_pl) {
//ボタン数をNXとそれ以外で使い分け
      for (local no = 0;no < m_button_num ;no++) {
        local value = m_data_motion[no];
        local _motion = _motion_pl.getLayerMotion(format("set%02d_state",no+1));
        if (_motion) {
          _motion.setVariable("setting",45 + value);

          local itemnum = 10;
          _motion.setVariable("sankaku",(value == 0) ? 1 : ((value == itemnum-1) ? 3 : 2) );
        }

//連射設定ボタンの制御
        local layout = get_layout(m_param);
        local _itemKey = layout[no + 2];
        local _subitem = m_menu_frame.get_subitem_work(_itemKey);
        if (value < m_rapid_enable_num) {//SHOT WEAPON OPTIONだけ連射設定ができる、ものから数を定義できるようにしました
          _subitem.decide_button_square = true;
        } else {
          _subitem.decide_button_square = false;
        }

        _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",no+1));

//title_profに連射MYSET仕様を記述
        local _title_prof = get_current_title_prof();
        if ("controller" in _title_prof && "rapid_myset_enable" in _title_prof.controller && _title_prof.controller.rapid_myset_enable
//コントローラのXY入れ替えで連射設定がされるボタンを入れ替えます
             && (( SystemEtc.IsXYButtonSwap() && no == SubItemId.BUTTON_TRIANGLE) || 
                 (!SystemEtc.IsXYButtonSwap() && no == SubItemId.BUTTON_SQUARE))
             && (_preset == 1 || _preset == 2)) {
          m_data[m_data_asign[no]] = m_key_define[m_data_motion[no]] + 0x48000;
          if (_motion) _motion.setVariable("controller_rapid",6);
          m_data_rapid[no] = 1;
          m_data_rapid_speed[m_data_asign[no]] = 10;
        } else if ("controller" in _title_prof && "rapid_shot_enable" in _title_prof.controller && _title_prof.controller.rapid_shot_enable
//コントローラのXY入れ替えで連射設定がされるボタンを入れ替えます
             && (( SystemEtc.IsXYButtonSwap() && no == SubItemId.BUTTON_TRIANGLE) || 
                 (!SystemEtc.IsXYButtonSwap() && no == SubItemId.BUTTON_SQUARE)) ) {
          m_data[m_data_asign[no]] = m_key_define[m_data_motion[no]] + 0x8000;
          if (_motion) _motion.setVariable("controller_rapid",3);
          m_data_rapid[no] = 4;
          m_data_rapid_speed[m_data_asign[no]] = 15;
        } else {
          m_data[m_data_asign[no]] = m_key_define[m_data_motion[no]];
          if (_motion) _motion.setVariable("controller_rapid",0);
          m_data_rapid[no] = 0;
          m_data_rapid_speed[m_data_asign[no]] = 0;
        }
      }
    }

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_emu_key_unit(m_player,m_data);
//連射速度設定
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_unit(m_player,m_data_rapid_speed);
  }


  function is_update_item(itemkey) {
    switch(itemkey) {
    case "Acircle":
    case "Bcross":
    case "Xtriangle":
    case "Ysquare":
    case "R1":
    case "R2":
    case "L1":
    case "L2":
    case "R3":
    case "L3":
    case "OPTION":

      return true;;
    }
    return false;
  }

  function _init_by_preset(_value) {
    if (0 <= _value && _value <= 2) {
      this._set_preset(_value);

//m_data_motionからm_dataへ情報セット
      _set_preset_data_set(_value);

      m_menu_frame._init_param(m_param);
    } else {
      m_menu_frame._init_param(m_param);
    }
  }

  function _set_preset(_value)
  {
    if (_value < 0 || m_title_param["preset_num"] <= _value) return;

    foreach (_i , _id in m_param_id) {
//title_setting_controller.jsonに定義を記述します
//配列そのままだと参照を作られるので、値を個別代入するようにします
      m_data_motion[_i] = m_title_param["preset"][_value][_i];
      setting_subitem_set_value(m_param[_id]["subitem"]  , m_data_motion[_i]);
    }
  }

  function _nx_update_joycon() {
    if (System.getSpec() == "nx") {
      local _joycon_type = ::util_nx_get_assignment(m_player);

//接続コントローラ表示
      local _motion_joycon = m_menu_frame.m_motion.getLayerMotion(format("joycon_%1dp",m_player + 1))
      if (_motion_joycon) _motion_joycon.setVariable("joycon_type", _joycon_type);

//１P 2Pモーションには両方入っている、レイヤー取得が必要
      local _motion = m_menu_frame.m_motion.getLayerMotion(format("controller_%1dp",m_player + 1))

      local _osusowake = ::util_nx_get_button_osusowake(m_player);
      if (_motion) _motion.setVariable("controller_type",_osusowake ? 1 : 0);

      if (m_nx_button_osusowake != _osusowake) {
        m_nx_button_osusowake = _osusowake;
        if (_osusowake) {
          m_param_id = ["Acircle","Bcross","Xtriangle","Ysquare"];
          m_param.R1.state = 1;
          m_param.L1.state = 1;
          m_param.R2.state = 1;
          m_param.L2.state = 1;
          m_menu_frame.m_index_max = 5;

          if (m_itemKey == "R1") m_itemKey = "Acircle";
          if (m_itemKey == "L1") m_itemKey = "Acircle";
          if (m_itemKey == "R2") m_itemKey = "Acircle";
          if (m_itemKey == "L2") m_itemKey = "Acircle";

          m_button_num = CONST.BUTTON_NUM_NX - 4;

          m_param["Preset"].subitem.form[1].enable = false;

          local _motion_pl = m_menu_frame.m_motion.getLayerMotion(m_player ? "controller_2p" : "controller_1p");
          local _motion = _motion_pl.getLayerMotion(format("set%02d_state",5));
          if (_motion) {
            _motion.setVariable("setting", 50);
            _motion.setVariable("sankaku", 0);
          }
          _motion = _motion_pl.getLayerMotion(format("set%02d_state",7));
          if (_motion) {
            _motion.setVariable("setting", 50);
            _motion.setVariable("sankaku", 0);
          }
          _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",5));
          if (_motion) _motion.setVariable("controller_rapid", 0);
          _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",6));
          if (_motion) _motion.setVariable("controller_rapid", 0);
          _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",7));
          if (_motion) _motion.setVariable("controller_rapid", 0);
          _motion = _motion_pl.getLayerMotion(format("controller_rapid_%02d",8));
          if (_motion) _motion.setVariable("controller_rapid", 0);
//２Pだけレイヤー名が間違っていると思われるが、全部クリアしておく
        } else {
          m_param_id = ["Acircle","Bcross","Xtriangle","Ysquare","R1","R2","L1","L2"];
          m_param.R1.state = 0;
          m_param.L1.state = 0;
          m_param.R2.state = 0;
          m_param.L2.state = 0;
          m_menu_frame.m_index_max = 9;

          m_button_num = CONST.BUTTON_NUM_NX;

          m_param["Preset"].subitem.form[1].enable = true;

          _set_systemdata();
        }

        m_menu_frame._init_param(m_param);
        m_menu_frame._init_index(m_itemKey);
        m_menu_frame._set_coord_cursor(m_menu_frame.indicatorList[m_menu_frame.index], 0, 0);

        m_menu_frame.reinit("R1");//openしないと使えない
        m_menu_frame.reinit("L1");//openしないと使えない

        m_menu_frame.reinit("R2");//openしないと使えない
        m_menu_frame.reinit("L2");//openしないと使えない
//更新して再表示
        m_menu_frame.reset();
      }

      controler_assign_update();

//ガイド部分だけ
      local _motion_guide = m_menu_frame.m_motion.getLayerMotion("icon_01");
      if (_motion_guide) ::util_update_button_motion(_motion_guide);
      _motion_guide = m_menu_frame.m_motion.getLayerMotion("icon_02");
      if (_motion_guide) ::util_update_button_motion(_motion_guide);
      _motion_guide = m_menu_frame.m_motion.getLayerMotion("icon_03");
      if (_motion_guide) ::util_update_button_motion(_motion_guide);
    }// NX
  }

  function mainloop_action(_input) {
    if (System.getSpec() == "nx") _nx_update_joycon();

//NXはアサイン画面をだしません
    if (System.getSpec() != "nx") {
      if (!s_assign_controller_exec && ::g_input.keyPressed(KEY.X)) {
        local _open = true;
        local _title_prof = get_current_title_prof();
        if ( "use_setting_controller_open_assign_custom_function" in _title_prof && _title_prof.use_setting_controller_open_assign_custom_function )
          _open = setting_controller_open_assign_custom_function();

//ダイアログを開いているときはコントローラアサインを開かないようにします
        if (_open && s_setting_controller_exit_dialog == false) s_assign_controller_exec = true;
      }
    }

    local assign_controller_do = false;
    while(s_assign_controller_exec) {
      assign_controller_do = true;

      m_menu_frame._pop_key_repeat();

      wait();
    }
//コントローラ割り付けを行ったら、INPUTの再設定をします
    if (assign_controller_do) {
      controler_assign_update();
    // キーリピート 設定
      m_menu_frame._push_key_repeat(KEY.LEFT | KEY.RIGHT | KEY.UP | KEY.DOWN);
    }

    if (s_setting_controller_thread_stop[m_player]) return true;
    else return false;
  }

  function is_mainloop_canceled(_input) {
//1P側だけでチェックします
    if (m_player) return false;

    if (g_input.keyPressed(KEY.B)) {
      return assign_check();
    }
    return false;
  }

  function is_mainloop_L_canceled(_input) {
//1P側だけでチェックします
    if (m_player) return false;
    if (_input.keyPressed(KEY.L)) return assign_check();
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.L3)) return assign_check();
    return false;
  }
  function is_mainloop_R_canceled(_input) {
//1P側だけでチェックします
    if (m_player) return false;
    if (_input.keyPressed(KEY.R)) return assign_check();
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.R3)) return assign_check();
    return false;
  }

  function assign_check() {
      local _ret = true;
      for(local _player = 0;_player < 2;_player++) {
        local _data = [0,0,0,0, 0,0,0,0,0,0, 0];
        local _data_rapid = false;
//キーコンフィグ設定のセーブデータから読み込み
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key_unit(_player,_data);

        local _check = [false, false, false, false, false];

        local _title_prof = get_current_title_prof();
        if ("controller" in _title_prof && "rapid_myset_enable" in _title_prof.controller && _title_prof.controller.rapid_myset_enable) {
          foreach (v in _data) {
//printf("%x\n",v);
            if (v & 0x8000 && v & 0x40000) _data_rapid = true;
          }
//連射MYSETがなければチェックOK
          if (!_data_rapid) _check[4] = true;
        } else {
          _check[4] = true;
        }

        foreach(_d in _data) {
          if ((_d & 0xff) == 1) _check[0] = true;
          if ((_d & 0xff) == 2) _check[1] = true;

          if ("controller" in _title_prof && "need_c_button" in _title_prof.controller && _title_prof.controller.need_c_button) {
            if ((_d & 0xff) == 4) _check[2] = true;
          } else {
            _check[2] = true;
          }

          if (_d == 0x200) _check[3] = true;
          if (_d == 0x20000) _check[4] = true;
        }

        foreach( _i , _c in _check) {
          if (_c == false) {
//printf("check fail not exit %d\n\n",_i);
            _ret = false;
          }
        }
//        printf("check ok exit\n\n");
      }
      
      if (_ret) {
        return true;
      } else {
        local _ret = false;
        s_setting_controller_exit_dialog = true;
        if (::motion_dialog_confirm(DIALOG_MESSAGE_SETTING_CONTROLLER) ) {
//元に戻します
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_emu_key_unit(0,m_data_backup1);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_unit(0,m_data_rapid_speed_backup1);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_emu_key_unit(1,m_data_backup2);
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_rapid_speed_unit(1,m_data_rapid_speed_backup2);
          _ret = true;
        }
        s_setting_controller_exit_dialog = false;
        return _ret;
      }
  }
};

//
//  コントローラアサイン
//
class AssignController {
  static ASSIGN_1P   = 0;
  static ASSIGN_2P   = 1;
  static ASSIGN_WAIT = 15;

  static PAD_ID_NO_ASSIGN = -1;

  m_motion = null;
  m_input = null;
  m_inputHub = null;
  m_is_exec = null;
  m_assign = [];
  m_assign_move = [];
  m_assign_trg = [];
  m_assign_wait = [];
  m_mot_controller = [];
  m_controller_connect = [];

  constructor(_motion) {
    s_assign_controller_exec = false;
    m_motion = _motion;
    m_input = ::g_input;
    m_inputHub = ::g_inputHub;
    m_is_exec = false;
    m_assign.append(-1);  // 1P
    m_assign.append(-1);  // 2P
    for (local i = 0; i < ::util_get_player_input_num(); i++) {
      m_mot_controller.append(s_assign_controller_motion.getLayerMotion(format("controller_%d", i + 1)));
      m_controller_connect.append(false);
      m_assign_move.append(0.0);
      m_assign_trg.append(0.0);
      m_assign_wait.append(0);
    }
  }

  function open() {
    if (System.getSpec() == "nx") {
      m_assign[ASSIGN_1P] = 0;  // 1P
      m_assign[ASSIGN_2P] = 1;  // 2P
    } else {
      m_assign[ASSIGN_1P] = -1;  // 1P
      m_assign[ASSIGN_2P] = -1;  // 2P
    }

    for (local i = 0; i < ::util_get_player_input_num(); i++) {
      m_controller_connect[i] = false;
      m_assign_move[i] = 0.0;
      m_assign_trg[i] = 0.0;
      m_assign_wait[i] = 0;
      m_mot_controller[i].setVariable("controller1_move", m_assign_move[i]);
    }
    s_assign_controller_motion.setVariable("com_player_1p", 0.0);
    s_assign_controller_motion.setVariable("com_player_2p", 0.0);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        s_assign_controller_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    s_assign_controller_motion.visible = true;
    m_is_exec = true;
    ::g_menu_sound.on_enter(); // SE再生
  }

  function close() {
    s_assign_controller_motion.visible = false;
    m_is_exec = false;
    ::g_menu_sound.on_back();  // SE再生
  }

  function exit() {
    m_mot_controller = [];
    m_controller_connect = [];
    m_assign_move = [];
    m_assign_trg = [];
    m_assign_wait = [];
    s_assign_controller_motion.visible = false;
    s_setting_controller_thread_running3 = false;
    s_setting_controller_thread_stop[2] = false;
  }

  function exec() {
    while (true) {
      if (System.getSpec() == "xone") {
        wait_with_controller_check();
//プライマリユーザーのログイン状態で抜けるようにしました
        if ( !(::g_CommonSession.isLogining()) ) {
          s_assign_controller_exec = false;
          break;
        }
      } else {
        wait();
      }

      _chk_exec();
      if (m_is_exec) _assign();
      if (s_setting_controller_thread_stop[2]) break;
      if (s_assign_controller_exec && m_input.keyPressed(KEY.B) && _can_exit()) s_assign_controller_exec = false;
    }
    this.exit();

    return false;
  }

  function _chk_exec() {
    if (s_title_control) s_title_control._check_player_auto_assign(::g_emu_task, ::g_systemdata);
    _upd_controller();
    if (m_is_exec != s_assign_controller_exec) {
      if (!m_is_exec) this.open();
      else            this.close();
    }
  }

  function _upd_controller() {
    local _connect = m_inputHub.getConnected();
    for (local i = 0; i < ::util_get_player_input_num(); i++) {
      local _is_connect = _connect & (1 << i) ? true : false;
      if (_is_connect != m_controller_connect[i]) {
        if (_is_connect) {
          printf(">>>>>>> connect pad %d %s\n", i, _is_connect);
          m_mot_controller[i].setVariable("controller_no", i + 1);
          m_controller_connect[i] = true;
        } else {
          printf(">>>>>>> disconnect pad %d : assign %d, %d\n", i, m_assign[ASSIGN_1P], m_assign[ASSIGN_2P]);
          m_mot_controller[i].setVariable("controller_no", 0);
          m_controller_connect[i] = false;
          if (m_assign[ASSIGN_1P] == i) m_assign[ASSIGN_1P] = -1;
          if (m_assign[ASSIGN_2P] == i) m_assign[ASSIGN_2P] = -1;
          m_assign_move[i] = 0.0;
          m_assign_trg[i] = 0.0;
          m_assign_wait[i] = 0;
        }
      }
    }
  }

  function _assign() {
    // 選択決定
    local _correct = function(_n, _side1, _side2, _pos) {
      if (m_assign[_side2] == _n) m_assign[_side2] = -1;
      if (m_assign[_side1] >= 0 && m_assign[_side1] != _n) {
        m_assign_wait[m_assign[_side1]] = ASSIGN_WAIT;
        m_assign_trg[m_assign[_side1]] = 0.0;
      }
      m_assign[_side1] = _n;
      m_assign_trg[_n] = _pos;
      m_assign_wait[_n] = ASSIGN_WAIT;
      m_mot_controller[_n].setVariable("controller_switch", 0);
      ::g_menu_sound.on_decide();
    }

    local _color_1p = 0.0, _color_2p = 0.0;

    for (local i = 0; i < ::util_get_player_input_num(); i++) {
      if (m_controller_connect[i]) {
        if (m_assign_wait[i] > 0) {
          m_assign_wait[i]--;
          if (!m_assign_wait[i]) m_assign_move[i] = m_assign_trg[i];
        } else {
          local _press = ::g_emu_task.getKeyPressed(i, KEY.LEFT|KEY.RIGHT);
          // 選択開始
          if (_press & KEY.LEFT) {
            _correct(i, ASSIGN_1P, ASSIGN_2P, -1.0);
          } else
          if (_press & KEY.RIGHT) {
            _correct(i, ASSIGN_2P, ASSIGN_1P, 1.0);
          }
        }
        m_assign_move[i] += (m_assign_trg[i] - m_assign_move[i]) / (ASSIGN_WAIT.tofloat() / 4.0);
        m_mot_controller[i].setVariable("controller1_move", m_assign_move[i]);
        if (_color_1p > m_assign_move[i]) _color_1p = m_assign_move[i];
        if (_color_2p < m_assign_move[i]) _color_2p = m_assign_move[i];
      }
    }
    s_assign_controller_motion.setVariable("com_player_1p", -_color_1p);
    s_assign_controller_motion.setVariable("com_player_2p",  _color_2p);
  }

  function _can_exit() {
    if (m_assign[ASSIGN_1P] == -1 && m_assign[ASSIGN_2P] == -1) {
      ::g_menu_sound.on_ng();
      ::motion_dialog_normal(DIALOG_NORMAL_INFO_CONTROLLER_ASIGN);
      return false;
    }

    ::motion_dialog_normal(DIALOG_NORMAL_INFO_CONTROLLER_RESET);

    local paramLists_IDs = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_IDs();
    local _1p = paramLists_IDs[ASSIGN_1P];
    local _2p = paramLists_IDs[ASSIGN_2P];

    // 割り当てられてなくても問答無用で設定
    ::g_controller_1p = m_assign[ASSIGN_1P];

    // ここにコントローラ再割り当て処理が入る
    if (m_assign[ASSIGN_1P] >= 0) {
      paramLists_IDs[ASSIGN_1P] = m_assign[ASSIGN_1P];
      if (paramLists_IDs[ASSIGN_1P] == paramLists_IDs[ASSIGN_2P]) paramLists_IDs[ASSIGN_2P] = _1p;
    } else {
      paramLists_IDs[ASSIGN_1P] = PAD_ID_NO_ASSIGN;
    }
    if (m_assign[ASSIGN_2P] >= 0) {
      paramLists_IDs[ASSIGN_2P] = m_assign[ASSIGN_2P];
      if (paramLists_IDs[ASSIGN_1P] == paramLists_IDs[ASSIGN_2P]) paramLists_IDs[ASSIGN_1P] = _2p;
    } else {
      paramLists_IDs[ASSIGN_2P] = PAD_ID_NO_ASSIGN;
    }

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).set_IDs(paramLists_IDs);
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).complete_only_IDs(true);

    for (local i = 0; i < ::util_get_player_input_num(); i++) {
      printf(">>>>>>> pad %d is [%d]\n", i, paramLists_IDs[i]);
    }

    return true;
  }
};
