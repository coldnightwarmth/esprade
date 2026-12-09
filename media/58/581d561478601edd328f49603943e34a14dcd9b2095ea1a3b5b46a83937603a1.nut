
// リリース時キャッシュするリソース
s_rsc_mode_history_motion <- ResourceCache();

function mode_history()
{
  local menu = ModeHistory();
  menu.init();
  return menu.exec();
}

class ModeHistory
{
  rsc = null;
  layer = null;
  m_input = null;
  m_config = null;

  m_motion = null;
  m_motion_bg = null;
  m_scr = null;

  m_inputHubHistory = null;

//スクロール量の初期値、title_history"scroll_max"が定義されていたらそれを使います
  SCROLL_MAX = 50.0;

//クレジット開放状況フリープレイ
  c_credit_freeplay = 8;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor( _layerFolder = null, _input = null )
  {
    // レイヤを作成
    _create_layer( _layerFolder ? _layerFolder : util_get_menu_layerFolder() );

//    m_input = _input ? _input : ::g_input;

//オートリピートがかからないように独自のインプットハブを作ります
    m_inputHubHistory = InputHubDM();
    m_inputHubHistory.buttonBehavior = true;  // 決定ボタン自動入れ替え：ON
    m_inputHubHistory.setDirectionMerge(DirectionMergeFlag.ALL); // 方向入力マージ：ON
    m_input = m_inputHubHistory.totalInput(); // Hub内の全てのInputをいっぺんに扱う、特殊なInput

//    m_repeat_setter = null;
  }

  //------------------------------
  // レイヤを作成
  //------------------------------
  function _create_layer(_menu_layerFolder=null)
  {
    if (layer) return;

    // レイヤを作成
    layer = ScaledLayer(_menu_layerFolder);
//    layer_scale = "getFitScale" in layer ? layer.getFitScale() : 1.0;
    layer.smoothing = true; // レイヤスムージング
    layer.visible = true;
  }

  function init()
  {
    local _config_path = conv_path(CONFIG_MODE_HISTORY_PATH);
    // 必要なリソースをロード
    rsc = Resource();
    rsc.load(_config_path);
    while (rsc.loading) wait(0);
    m_config = copy_PSBValue( rsc.find(_config_path).root );

    if ("scroll_max" in m_config) SCROLL_MAX = m_config.scroll_max;

    local _motion_path = conv_path(m_config.motion_path);
    s_rsc_mode_history_motion.init(_motion_path);
    layer.registerMotionResource( s_rsc_mode_history_motion.get(_motion_path) ); // レイヤにモーションリソースを登録
    layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    // モーションを作成
    m_motion_bg = Motion(layer);
    m_motion_bg.visible = true;
    m_motion_bg.chara = m_config.motion_bg_chara;
    m_motion_bg.play(m_config.motion_bg_play, 0);

    m_motion = Motion(layer);
    m_motion.visible = true;
    m_motion.chara = m_config.motion_chara;
    m_motion.play(m_config.motion_play, 0);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    m_motion.progress(1);//モーションレイヤーの取得に必要
    
    m_scr = 0.0;

    set_motion_value_all();
  }

  function set_motion_value_time()
  {
    local _motion = m_motion.getLayerMotion("battle_history_set_01");
    local _motion_set = _motion.getLayerMotion("set01_state");
    local _motion_set2 = _motion.getLayerMotion("set02_state");

    local title_prof = ::get_current_title_prof();
    if ( "use_history_time_ex" in title_prof && title_prof.use_history_time_ex ) {
      set_motion_timer_ex(_motion_set,::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_boot_time());
      set_motion_timer_ex(_motion_set2,::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_play_time());
    } else {
      set_motion_timer(_motion_set,::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_boot_time());
      set_motion_timer(_motion_set2,::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_play_time());
    }
  }

  function set_motion_value_all()
  {
    set_motion_value_time()

    local _type_check = 1;
    if ("josu_0_use" in m_config && m_config.josu_0_use) _type_check = 0;

    foreach (_index , _d in m_config.motion_data) {
      if (_d.type >= _type_check) {
        local _motion = m_motion.getLayerMotion(_d.layer_set);
        local _motion_set = _motion.getLayerMotion(_d.layer);

        local _value = ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).get_data( _index )
        if (_d.type == 40) {
          _motion.setVariable("ac_clear_area",_value);
        } else if (_d.type == 30) {
          if (_value >= c_credit_freeplay) {
            if ("motion_credit_data" in m_config) {
              local _data = m_config.motion_credit_data;
              foreach (_v in _data) {
                _motion.setVariable(_v.variable,_v.value);
              }
            } else {
              _motion.setVariable("history_credit",1);
            }
          } else
            set_motion_value(_motion_set,0,_value+2);
        } else if (_d.type < 20) {
          set_motion_value(_motion_set,_d.type,_value);
        } else {
          set_motion_value_kitaibetu(_motion_set,_d.pos,_value);
        }
      }
    }
  }
  function set_motion_value(_motion,_josu,_value)
  {
    _motion.setVariable("josu",_josu);

    local _keta_hide = true;
    local _motion_keta = null;

    local _layer_name = [
      "num_0xxxxxxxxx","num_x0xxxxxxxx","num_xx0xxxxxxx","num_xxx0xxxxxx","num_xxxx0xxxxx",
      "num_xxxxx0xxxx","num_xxxxxx0xxx","num_xxxxxxx0xx","num_xxxxxxxx0x","num_xxxxxxxxx0",
    ];
    local _v = [0,0,0,0,0, 0,0,0,0,0];
    local _keta = _layer_name.len();

    for(local i=0;i<_keta;i++) {
      _v[_keta-1-i] = _value % 10;
      _value /= 10;
    }
    for(local i=0;i<_layer_name.len();i++) {
      _motion_keta = _motion.getLayerMotion(_layer_name[i]);
      if (i == _keta-1 || _keta_hide && _v[i] > 0) _keta_hide = false;
      if (_motion_keta) _motion_keta.setVariable("num",_keta_hide ? 11 : _v[i]);
    }
  }

  function set_motion_value_kitaibetu(_motion,_pos,_value)
  {
    local _keta_hide = true;
    local _motion_keta = null;

    local _layer_name = [
      "num_0xxx_a","num_x0xx_a","num_xx0x_a","num_xxx0_a",
      "num_0xxx_b","num_x0xx_b","num_xx0x_b","num_xxx0_b",
      "num_0xxx_c","num_x0xx_c","num_xx0x_c","num_xxx0_c",
      "num_0xxx_d","num_x0xx_d","num_xx0x_d","num_xxx0_d",
      "num_0xxx_e","num_x0xx_e","num_xx0x_e","num_xxx0_e",
    ];
    local _v = [0,0,0,0,0];
    local _keta = 4;

//引数チェック
    if (_pos < 0 || _layer_name.len() / _keta <= _pos) return;

    for(local i=0;i<_keta;i++) {
      _v[_keta-1-i] = _value % 10;
      _value /= 10;
    }
    for(local i=0;i<_keta;i++) {
      _motion_keta = _motion.getLayerMotion(_layer_name[_pos * _keta + i]);
      if (i == _keta-1 || _keta_hide && _v[i] > 0) _keta_hide = false;
      if (_motion_keta) _motion_keta.setVariable("num",_keta_hide ? 11 : _v[i]);
    }
  }

  function set_motion_timer(_motion,_value)
  {
    local _keta_hide = true;
    local _motion_keta = null;

    local _layer_name = [
      "timer_0x_xx_xx","timer_x0_xx_xx","timer_xx_0x_xx","timer_xx_x0_xx","timer_xx_xx_0x","timer_xx_xx_x0",
    ];
    local _v = [0,0,0,0,0,0];
    local _keta = _layer_name.len();

    for(local i=0;i<_keta;i++) {
//99時間まで表示できるようにします
      if (i < 4 && i % 2) {
        _v[_keta-1-i] = _value % 6;
        _value /= 6;
      } else {
        _v[_keta-1-i] = _value % 10;
        _value /= 10;
      }
    }
    for(local i=0;i<_keta;i++) {
      _motion_keta = _motion.getLayerMotion(_layer_name[i]);
//時間の10の位が常に非表示だった問題の修正
      if ((i == 0 && _v[i] > 0) || i == 1) _keta_hide = false;
      if (_motion_keta) _motion_keta.setVariable("num",_keta_hide ? 11 : _v[i]);
    }
  }
  function set_motion_timer_ex(_motion,_value)
  {
    local _keta_hide = true;
    local _motion_keta = null;

    local _layer_name = [
      "timer_0xxx_xx_xx","timer_x0xx_xx_xx","timer_0x_xx_xx","timer_x0_xx_xx","timer_xx_0x_xx","timer_xx_x0_xx","timer_xx_xx_0x","timer_xx_xx_x0",
    ];
    local _v = [0,0,0,0,0,0,0,0];
    local _keta = _layer_name.len();

    for(local i=0;i<_keta;i++) {
//99時間まで表示できるようにします
      if (i < 4 && i % 2) {
        _v[_keta-1-i] = _value % 6;
        _value /= 6;
      } else {
        _v[_keta-1-i] = _value % 10;
        _value /= 10;
      }
    }
    for(local i=0;i<_keta;i++) {
      _motion_keta = _motion.getLayerMotion(_layer_name[i]);
      if ((i < 3 && _v[i] > 0) || i == 3) _keta_hide = false;
      if (_motion_keta) _motion_keta.setVariable("num",_keta_hide ? 11 : _v[i]);
    }
  }

  function exec()
  {
    local _exit = false;
    while(!_exit) {
//Aボタンでもどるを使わないようにできるようにしました
      if (!("a_not_use" in m_config && m_config.a_not_use))
      if (m_input.keyPressed(KEY.A)) {
        _exit = true;
        ::g_menu_sound.on_decide();
      }
      if (m_input.keyPressed(KEY.B)) {
        _exit = true;
        ::g_menu_sound.on_back();  // SE再生
      }

      if (m_input.key(KEY.Y)) {
        if (m_input.key(KEY.UP)) {
          m_scr -= 1.0;
          if (m_scr < 0.0) m_scr = 0.0;
        }
        if (m_input.key(KEY.DOWN)) {
          m_scr += 1.0;
          if (m_scr > SCROLL_MAX) m_scr = SCROLL_MAX;
        }
      } else {
        if (m_input.keyPressed(KEY.UP)) {
          if (m_scr > 0.0) {
            m_scr -= 1.0;
            ::g_menu_sound.on_move_cursor();
          }
        }
        if (m_input.keyPressed(KEY.DOWN)) {
          if (m_scr < SCROLL_MAX) {
            m_scr += 1.0;
            ::g_menu_sound.on_move_cursor();
          }
        }
      }

      if (m_motion) {
        m_motion.animateVariable("scr", m_scr);
      }

      set_motion_value_time()

      ::util_update_button_motion( m_motion );
      wait(0);
    }
    return 0;
  }
}
