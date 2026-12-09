//----------------------------------------------------------------------
// ガジェット設定
//----------------------------------------------------------------------

//const GADGET_PRESET_NUM = 4;

function setting_gadget(_parent,_info_frame = null, _from_pause_menu = false)
{
  local menu = SettingGadget(_parent,::g_CommonSession, _info_frame, _from_pause_menu);
  return menu.exec();
}

// --
s_setting_gadget_index_old <- -1;
s_setting_gadget_scr <- 0;

//項目の数
s_gadget_item_num <- 12;

TATE_GADGET_NUM <- 4;

c_motion_show_item_num <- 10;//表示されている項目の数

class SettingGadget extends MenuSettingBase {
  m_from_pause_menu = null;
  m_cursor_move_count = null;
  m_preset_old = null;
  m_gadget_id_list = null;
  m_parent = null;
  m_param_gadget = null;

  m_preset_num = null;
  m_preset_use = null;
  m_preset_convert = null;
  m_preset_sankaku = null;

  m_gadget_id_list_array = null;
  m_gadget_name_space = null;

//ガジェットの状態
  m_gadget_logo_disp = null;
  m_gadget_demo_disp = null;

  constructor(_parent,_session, _info_frame = null, _from_pause_menu = false) {
    MenuSettingBase.constructor(_session, _info_frame, _from_pause_menu);

    m_parent = _parent.weakref();
  }

  function init() {
//ガジェットの状態を記録して、ムービーは非表示にします（タイトルロゴなどはbuildGadgetまかせ）
    if (::g_title_gadget) {
      m_gadget_logo_disp = ::g_title_gadget.m_logo_disp;
      m_gadget_demo_disp = ::g_title_gadget.m_demo_disp;
      ::g_title_gadget.movieGadgetOnOff(false);
    }

    m_itemKey = ::getItemKey("setting_gadget"); //utils.nut 名称からキーを検索、カーソル位置の記憶っぽい
    local _offset = ::getItemKey("setting_gadget_offset");

//ガジェットのコンフィグからセッティング用パラメータを取得します
    if (::g_title_gadget.m_config && "setting_param" in ::g_title_gadget.m_config)
      m_param_gadget = ::g_title_gadget.m_config.setting_param;

    //title_gadget.jsonに記述、なかったらガレッガの12のまま
    if (m_param_gadget && "setting_gadget_item_num" in m_param_gadget)
      s_gadget_item_num = m_param_gadget.setting_gadget_item_num;

    local _tate_gadget_num = s_gadget_item_num;
    if (m_param_gadget && "setting_gadget_item_num_tate" in m_param_gadget)
      _tate_gadget_num = m_param_gadget.setting_gadget_item_num_tate;

    if (m_param_gadget && "preset_num" in m_param_gadget) m_preset_num = m_param_gadget.preset_num;
    if (m_param_gadget && "preset_use" in m_param_gadget) m_preset_use = m_param_gadget.preset_use;
    if (m_param_gadget && "preset_convert" in m_param_gadget) m_preset_convert = m_param_gadget.preset_convert;
    if (m_param_gadget && "preset_sankaku" in m_param_gadget) m_preset_sankaku = m_param_gadget.preset_sankaku;

//title_gadget.jsonに記述されていればそれを使う
    if (m_param_gadget && "setting_gadget_id_list_array" in m_param_gadget)
        m_gadget_id_list_array = m_param_gadget.setting_gadget_id_list_array;

    //title_gadget.jsonに記述、なかったら初期の18
    if (m_param_gadget && "setting_gadget_item_space" in m_param_gadget)
      m_gadget_name_space = m_param_gadget.setting_gadget_item_space;
    else
      m_gadget_name_space = 18;


    local _rotate = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
    if (_rotate == RotateMode.ROT_L || _rotate == RotateMode.ROT_R) {
//縦画面のカーソル位置、スクロール補正
      for(local i=_tate_gadget_num;i<s_gadget_item_num;i++) {
        if (m_itemKey == format("GadgetDetails%02d",i)) m_itemKey = "GadgetTrigger";
      }
      _offset = 0;
    }

    m_menu_frame.m_cursor_offset = (_offset == null) ? 0 : _offset;  //スクロール位置の記憶

    this.init_param(m_itemKey, CONFIG_TITLE_SETTING_GADGET_PATH);

    //title_gadget.jsonに記述
    if (m_param_gadget && "setting_preset_subitem_form" in m_param_gadget) {
      local _rotate = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_rot_mode();
      local _v = 0;
      if (_rotate == 1 || _rotate == 2) _v = 1;
      m_param["GadgetPreset"].subitem.form[0] = m_param_gadget.setting_preset_subitem_form[_v][0];
      m_param["GadgetPreset"].subitem.form[1] = m_param_gadget.setting_preset_subitem_form[_v][1];
    } else {
      m_param["GadgetPreset"].subitem.form[0] = 0;
      m_param["GadgetPreset"].subitem.form[1] = 0;
    }

//title_gadgetに定義されていたらそれを使う
    if (m_gadget_id_list_array) {
      local _preset = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset();
       m_gadget_id_list = m_gadget_id_list_array[_preset];
    }

    this._init_index_from_systemdata();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut
    m_menu_frame.set_cursor_move_cb(setting_gadget_cursor_move_cb);

    s_setting_gadget_index_old = -1;
    m_cursor_move_count = 0;
  }

  function _check_preset() {
    local _preset = m_param["GadgetPreset"].subitem.index;

//各アイテムの有効化
    if (m_param_gadget && "setting_gadget_item_enable" in m_param_gadget) {
      local _item_enable = m_param_gadget.setting_gadget_item_enable[_preset];
      for(local i=0;i<s_gadget_item_num;i++)
        m_param[format("GadgetDetails%02d",i)].state <- (_item_enable[i] ? MenuItemStatus.ENABLE : MenuItemStatus.DISABLE);
    } else {
//便宜上全部ENABLE
      for(local i=0;i<s_gadget_item_num;i++) m_param[format("GadgetDetails%02d",i)].state <- MenuItemStatus.ENABLE;
    }


//title_gadgetに定義されていたらそれを使う
    if (m_gadget_id_list_array) {
      local _preset = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset();
       m_gadget_id_list = m_gadget_id_list_array[_preset];
    }


//プリセット変更がおきると、システムデータからセッティング反映させる
    if (m_param_gadget && "item_renew_at_change_preset" in m_param_gadget && m_param_gadget.item_renew_at_change_preset) {
      this._init_index_from_systemdata();
    }

    m_menu_frame._init_param(m_param);

    for(local i=0;i<s_gadget_item_num;i++)
      m_menu_frame.reinit(format("GadgetDetails%02d",i));//openしないと使えない

//更新して再表示
    m_menu_frame.reset();
    m_menu_frame.open();
  }

  function _is_show_detail(_index) {
    local _preset = m_param["GadgetPreset"].subitem.index;

//各アイテムの有効状況でそのまま返します
    if (m_param_gadget && "setting_gadget_item_enable" in m_param_gadget) {
      local _item_enable = m_param_gadget.setting_gadget_item_enable[_preset];
      return _item_enable[_index] ? true : false;
    }
//便宜上全部true
    return true;
  }

  function mainloop_begin() {
    this.open();

    on_move_cursor();

//プリセットによって正しく変更
    this._check_preset();

    this._set_systemdata();
  }
  
  function mainloop_end() {
    this.close();

    ::g_title_gadget.flushGadgetOff();

// 設定変更によるセーブフラグ
    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_GADGET);

    ::setItemKey("setting_gadget_offset",m_menu_frame.m_cursor_offset); //スクロール位置の記憶
    ::setItemKey("setting_gadget", m_itemKey);

//ガジェットの状態復元
    if (::g_title_gadget) {
      if (m_gadget_logo_disp || m_gadget_demo_disp) {
        ::g_title_gadget.allOffGadget();
        ::g_title_gadget.allSetOpacity(0);
        if (m_gadget_logo_disp) ::g_title_gadget.corpLogoGadgetOnOff();
        else                    ::g_title_gadget.corpLogoGadgetOnOff(false);
        if (m_gadget_demo_disp) ::g_title_gadget.playDemoGadgetOnOff();
        else                    ::g_title_gadget.playDemoGadgetOnOff(false);
      } else {
//ムービー再生中はガジェット非表示にします
        if (::g_movie_player) {
          ::g_title_gadget.allOffGadget();
          ::g_title_gadget.allSetOpacity(0);
        } else {
          ::g_title_gadget.allOnGadget();
          ::g_title_gadget.allSetOpacity(255);
//セッティングガジェットの内容を再現させるようにしました
          ::g_title_gadget.onoffGadget();
        }

        ::g_title_gadget.corpLogoGadgetOnOff(false);
        ::g_title_gadget.playDemoGadgetOnOff(false);
      }
      ::g_title_gadget.movieGadgetOnOff(true);
    }

  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {
    case "GadgetPreset":
      m_menu_frame.backup();

//プリセットの隙間対応
      local _preset_new = m_param["GadgetPreset"]["subitem"].index;
      local _move = _preset_new - m_preset_old;
      if (_move != 0) {
        while (m_preset_use[_preset_new] == false) {
          _preset_new += _move;
        }
        m_param["GadgetPreset"]["subitem"].index = _preset_new;
      }

      m_preset_old = m_param["GadgetPreset"]["subitem"].index;

      on_move_cursor();
//プリセットによって正しく変更
      this._check_preset();

      this._set_systemdata();
      break;

    default: // 設定項目
      m_menu_frame.backup();

      on_move_cursor();//set_systemdataが内部で呼び出されている

      break;
    }
    return true;
  }

  // --

  function _init_param() {
  }
  
  function _init_index_from_systemdata() {
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        switch ( itemKey ) {
        case "GadgetTrigger":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_trigger();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
          break;
        case "GadgetPreset":
          local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_preset();
          if (0 <= sub_index) setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);

          m_preset_old = sub_index;

          break;
        default:
          if (null != itemKey) {

            local _detail_index = 0;
            if (m_gadget_id_list == null) {
              _detail_index = 2+m_param[itemKey].text.tointeger();
            } else {
              _detail_index = m_gadget_id_list[m_param[itemKey].text.tointeger()];
            }
            local sub_index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).get_detail(_detail_index);

            if (0 <= sub_index) {
              setting_subitem_set_value(m_param[itemKey]["subitem"], sub_index);
            }
          }
          break;
        }
      }
    }
  }

  function _set_systemdata() {
    local _title_prof = ::get_current_title_prof();
    local layout = get_layout(m_param);
    for (local no = 0; no < layout.len(); no++) {
      local itemKey = get_layout_value(m_param, no);
      if (null != itemKey) {
        local _value = m_menu_frame.get_current_subitem_value(itemKey);
        switch ( itemKey ) {
        case "GadgetTrigger":
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_trigger( _value );

          if (!("gadget_setting_update" in _title_prof && _title_prof.gadget_setting_update))
            ::g_title_gadget.onoffGadget();

          local _motion = m_menu_frame.m_motion.getLayerMotion("gadget_trigger_state");
          if (_motion) {
            _motion.setVariable("setting",m_param[itemKey].motion_offset + _value);
            _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == 1) ? 3 : 2 ));
          }
          break;
        case "GadgetPreset":
//buildGadgetの後initして問題なくした
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_preset( _value );
          if (!("gadget_setting_update" in _title_prof && _title_prof.gadget_setting_update))
            ::g_title_gadget.buildGadget(_value);

          local _motion = m_menu_frame.m_motion.getLayerMotion("gadget_preset_state");
          if (_motion) {
            _motion.setVariable("setting", m_param[itemKey].motion_offset + m_preset_convert[_value]);
            _motion.setVariable("sankaku", m_preset_sankaku[_value]);
          }
          break;
        default:
          local _index = m_param[itemKey].text.tointeger();

          if (_index == null || _index < 0 || s_gadget_item_num <= _index) _index = 0;

          if (m_gadget_id_list == null) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_detail( 2+_index, _value );
          } else {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).set_detail( m_gadget_id_list[_index], _value );
          }

          if (!("gadget_setting_update" in _title_prof && _title_prof.gadget_setting_update))
            ::g_title_gadget.onoffGadget();

          local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_state",no-2 + m_menu_frame.m_cursor_offset));
          if (_motion) {
            if (this._is_show_detail(_index)) {
              _motion.setVariable("setting",m_param[itemKey].motion_offset + _value);
              _motion.setVariable("sankaku", (_value == 0) ? 1 : ((_value == 1) ? 3 : 2 ));
            } else {
              _motion.setVariable("setting",0);
              _motion.setVariable("sankaku",0);
            }
          }
          break;
        }
      }
    }

    if ("gadget_setting_update" in _title_prof && _title_prof.gadget_setting_update)
      ::g_title_gadget.updateSettingGadget();
  }


  function _item_init() {
    local item_var = [];
    local item_w   = [];
    local item_h   = [];

    for(local i=0;i < s_gadget_item_num;i++) {
      item_var.append(1);
      item_w.append(1);
      item_h.append(1);
    }

//title_gadget.jsonに記述されていればそれを使う
    local _preset = m_param["GadgetPreset"].subitem.index;
    if (m_param_gadget && "setting_gadget_item_name" in m_param_gadget) item_var = m_param_gadget.setting_gadget_item_name[_preset];
    if (m_param_gadget && "setting_gadget_item_size_w" in m_param_gadget) item_w = m_param_gadget.setting_gadget_item_size_w[_preset];
    if (m_param_gadget && "setting_gadget_item_size_h" in m_param_gadget) item_h = m_param_gadget.setting_gadget_item_size_h[_preset];

    for(local i=0;i<c_motion_show_item_num;i++) {
      local _motion_name = m_menu_frame.m_motion.getLayerMotion(format("set%02d_name",i+1));
      local _motion = m_menu_frame.m_motion.getLayerMotion(format("set%02d_size",i+1));

      if (this._is_show_detail(i - m_menu_frame.m_cursor_offset)) {
        if (_motion_name) _motion_name.setVariable("gadget_name",item_var[i - m_menu_frame.m_cursor_offset]);
        if (_motion) {
          _motion.setVariable("gadget_size",1);
          local _motion_num = _motion.getLayerMotion("0xx");
          if (_motion_num) _motion_num.setVariable("num",item_w[i - m_menu_frame.m_cursor_offset]);
          _motion_num = _motion.getLayerMotion("xx0");
          if (_motion_num) _motion_num.setVariable("num",item_h[i - m_menu_frame.m_cursor_offset]);
        }
      } else {
        if (_motion_name) _motion_name.setVariable("gadget_name",m_gadget_name_space);//空白
        if (_motion) {
          _motion.setVariable("gadget_size",0);
        }
      }
    }
  }

//毎フレーム実行される
  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    if (_input.key(KEY.L2) || _input.key(KEY.R2)) {
      m_menu_frame.m_motion.visible = false;
      m_parent.m_motion.visible = false;
      while (_input.key(KEY.L2) || _input.key(KEY.R2)) wait(0);
      m_menu_frame.m_motion.visible = true;
      m_parent.m_motion.visible = true;
    }

    if (m_cursor_move_count++ >= FRAME_SETTING_INFORMATION_APPEAR) {
      if ( m_menu_frame.index >= 3) {
        m_menu_frame.m_motion.setVariable("option_text_window",5);
        if (m_menu_frame.index - s_setting_gadget_scr < 2+5) {
          m_menu_frame.m_motion.setVariable("text_window_pos",3);
        } else {
          m_menu_frame.m_motion.setVariable("text_window_pos",6);
        }
      }
    }

    return false;
  }

  function on_move_cursor() {
    m_cursor_move_count = 0;
    m_menu_frame.m_motion.setVariable("option_text_window",0);
    m_menu_frame.m_motion.setVariable("text_window_pos",0);

    _item_init();
    this._set_systemdata();

    if ( m_menu_frame.index == 1) {
      m_menu_frame.m_motion.setVariable("option_text",100);

      ::g_title_gadget.flushGadgetOff();
    } else if ( m_menu_frame.index == 2) {
      m_menu_frame.m_motion.setVariable("option_text",101);

      ::g_title_gadget.flushGadgetOff();
    } else {
      local _info_table = [];
      local _gadget_no = m_menu_frame.index - 3;
      local _preset = m_param["GadgetPreset"].subitem.index;
      local _gadget_id_list = [];//flushのずれ対応

      for(local i=0;i < s_gadget_item_num;i++) {
        _info_table.append(0);
        _gadget_id_list.append(i);
      }

//title_gadget.jsonに記述されていればそれを使う
      if (m_param_gadget && "setting_gadget_item_option_text" in m_param_gadget)
        _info_table = m_param_gadget.setting_gadget_item_option_text[_preset];

      m_menu_frame.m_motion.setVariable("option_text",_info_table[_gadget_no]);

//title_gadget.jsonに記述されていればそれを使う
      if (m_param_gadget && "setting_gadget_item_gadget_id_list_flush" in m_param_gadget)
        _gadget_id_list = m_param_gadget.setting_gadget_item_gadget_id_list_flush[_preset];

      ::g_title_gadget.flushGadget(_gadget_id_list[_gadget_no]);
    }
  }

  function is_mainloop_L_canceled(_input) {
    if (_input.keyPressed(KEY.L)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.L3)) return true;
    return false;
  }
  function is_mainloop_R_canceled(_input) {
    if (_input.keyPressed(KEY.R)) return true;
    if (System.getSpec() == "nx" && _input.keyPressed(KEY.R3)) return true;
    return false;
  }
};

function setting_gadget_cursor_move_cb(_menu_frame)
{
  if (s_setting_gadget_index_old != -1 && s_setting_gadget_index_old != _menu_frame.index) {
    if (_menu_frame.index == s_gadget_item_num + 2) {
      s_setting_gadget_scr = s_gadget_item_num - c_motion_show_item_num;
      _menu_frame.m_cursor_offset = -s_setting_gadget_scr;
    } else if (_menu_frame.index <= 3) {
      s_setting_gadget_scr = 0;
      _menu_frame.m_cursor_offset = 0;
    } else if (_menu_frame.m_cursor_offset == -2 && _menu_frame.index == 4) {
      s_setting_gadget_scr = 1;
      _menu_frame.m_cursor_offset = -1;

    } else if (_menu_frame.m_cursor_offset == -3 && _menu_frame.index == 5) {
      s_setting_gadget_scr = 2;
      _menu_frame.m_cursor_offset = -2;
    } else if (_menu_frame.m_cursor_offset == -4 && _menu_frame.index == 6) {
      s_setting_gadget_scr = 3;
      _menu_frame.m_cursor_offset = -3;
    }
    else {
      for(local i = 0;i < 3;i++)
      if (_menu_frame.m_cursor_offset == -i && _menu_frame.index == c_motion_show_item_num + 3 + i) {
        s_setting_gadget_scr = 1+i;
        _menu_frame.m_cursor_offset = -s_setting_gadget_scr;
      }
    }

  }
  s_setting_gadget_index_old = _menu_frame.index;
}