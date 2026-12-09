//----------------------------------------------------------------------
// いろりの部屋 サブ
//----------------------------------------------------------------------

class RoomAccessary {
  m_layer = null;
  m_motion = null;

  m_control = null;

  m_parent = null;
  m_input = null;

  m_tab = null;
  m_cursor_x = null;
  m_cursor_y = null;
  c_icon_width = 4;
  c_icon_height = 5;

  c_chara_name = [ "yusuke", "jb", "irori", "alice"];
  c_table_name  = ["glasses","head","breast","arm","leg"];


  constructor( _layer, _parent) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;

    m_motion = Motion(m_layer);
    m_motion.chara = "irori_acc";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.setVariable("button_caption", 2);
    m_motion.setVariable("player_type", m_parent.m_cursor_chara_select);

//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    m_tab = 0;
    m_cursor_x = 0;
    m_cursor_y = 0;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function system_wait() {
    ::util_update_button_motion( m_motion );
    wait();
  }

  function _func_yusuke_hat(_chara, _index) {
    if (_index == 0) {
      m_control.roomGuiSetAccessory( _chara, 1, 0);
      m_control.roomGuiSetAccessory( _chara, 6, 0);
      m_control.roomGuiSetAccessory( _chara, 7, 0);
    } else if (_index <= 2) {
       m_control.roomGuiSetAccessory( _chara, 1, 0);
       m_control.roomGuiSetAccessory( _chara, 6, _index);
       m_control.roomGuiSetAccessory( _chara, 7, 0);
    } else if (_index <= 6) {
       m_control.roomGuiSetAccessory( _chara, 1, _index - 2);
       m_control.roomGuiSetAccessory( _chara, 6, 0);
       m_control.roomGuiSetAccessory( _chara, 7, 0);
    } else if (_index <= 7) {
       m_control.roomGuiSetAccessory( _chara, 1, 0);
       m_control.roomGuiSetAccessory( _chara, 6, 0);
       m_control.roomGuiSetAccessory( _chara, 7, _index - 6);
    }
  }
  function _func_yusuke_hat_get(_chara) {
    local _index = m_control.roomGuiGetAccessory( _chara, 1);
    if (_index) return _index + 2;
    _index = m_control.roomGuiGetAccessory( _chara, 7);
    if (_index) return _index + 6;
    _index = m_control.roomGuiGetAccessory( _chara, 6);
    return _index;
  }

  function _func_jb_leg(_chara, _index) {
    if (_index == 0) {
      m_control.roomGuiSetAccessory( _chara, 4, 0);
      m_control.roomGuiSetAccessory( _chara, 8, 0);
    } else if (_index <= 2) {
       m_control.roomGuiSetAccessory( _chara, 4, _index);
       m_control.roomGuiSetAccessory( _chara, 8, 0);
    } else if (_index <= 4) {
       m_control.roomGuiSetAccessory( _chara, 4, 0);
       m_control.roomGuiSetAccessory( _chara, 8, _index - 2);
    }
  }
  function _func_jb_leg_get(_chara) {
    local _index = m_control.roomGuiGetAccessory( _chara, 8);
    if (_index) return _index + 2;
    _index = m_control.roomGuiGetAccessory( _chara, 4);
    return _index;
  }

  function _func_irori_hat(_chara, _index) {
    if (_index == 0) {
      m_control.roomGuiSetAccessory( _chara, 1, 0);
      m_control.roomGuiSetAccessory( _chara, 6, 0);
    } else if (_index <= 13) {
       m_control.roomGuiSetAccessory( _chara, 1, _index);
       m_control.roomGuiSetAccessory( _chara, 6, 0);
    } else if (_index <= 18) {
       m_control.roomGuiSetAccessory( _chara, 1, 0);
       m_control.roomGuiSetAccessory( _chara, 6, _index - 13);
    }
  }
  function _func_irori_hat_get(_chara) {
    local _index = m_control.roomGuiGetAccessory( _chara, 6);
    if (_index) return _index + 13;
    _index = m_control.roomGuiGetAccessory( _chara, 1);
    return _index;
  }

  function _func_alice_hat(_chara, _index) {
    if (_index == 0) {
      m_control.roomGuiSetAccessory( _chara, 1, 0);
      m_control.roomGuiSetAccessory( _chara, 6, 0);
    } else if (_index <= 10) {
       m_control.roomGuiSetAccessory( _chara, 1, _index);
       m_control.roomGuiSetAccessory( _chara, 6, 0);
    } else if (_index <= 12) {
       m_control.roomGuiSetAccessory( _chara, 1, 0);
       m_control.roomGuiSetAccessory( _chara, 6, _index - 10);
    }
  }
  function _func_alice_hat_get(_chara) {
    local _index = m_control.roomGuiGetAccessory( _chara, 6);
    if (_index) return _index + 10;
    _index = m_control.roomGuiGetAccessory( _chara, 1);
    return _index;
  }

  function _func_get_accessory(_chara,_tab) {
    if (_tab == ACC_TAB.HAT && _chara == 0) {
      return _func_yusuke_hat_get(_chara);
    } else if (_tab == ACC_TAB.FOOT && _chara == 1) {
      return _func_jb_leg_get(_chara);
    } else if (_tab == ACC_TAB.HAT && _chara == 2) {
      return _func_irori_hat_get(_chara);
    } else if (_tab == ACC_TAB.HAT && _chara == 3) {
      return _func_alice_hat_get(_chara);
    } else {
      return m_control.roomGuiGetAccessory( _chara, _tab);
    }
  }

  function _func_set_accessory(_chara,_tab,_index) {
    if (_tab == ACC_TAB.GLASS && _chara != 0) {
      m_control.roomGuiSetAccessory( _chara, _tab, _index);
      m_control.roomGuiSetAccessory( _chara, 5, _index);
    } else if (_tab == ACC_TAB.HAT && _chara == 0) {
      _func_yusuke_hat(_chara, _index);
    } else if (_tab == ACC_TAB.FOOT && _chara == 1) {
      _func_jb_leg(_chara, _index);
    } else if (_tab == ACC_TAB.HAT && _chara == 2) {
      _func_irori_hat(_chara, _index);
    } else if (_tab == ACC_TAB.HAT && _chara == 3) {
      _func_alice_hat(_chara, _index);
    } else {
      m_control.roomGuiSetAccessory( _chara, _tab, _index);
    }
  }

  function exec() {
    m_motion.setVariable("room_common_pos",1);

    local _emote_y_bak = m_parent.m_emote_y;
    local _table = [1,2,3,7,4];
    m_parent._emote_up(_table[m_tab],0);

    _draw_tab_icon();
    _draw_room();
    _set_cursor();

    system_wait();

    local _chara = m_parent.m_cursor_chara_select;

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        local _index = m_cursor_y * c_icon_width + m_cursor_x;
//0 は外す

        if (_index < m_control.getRoomCharaAccessaryNum(_chara, m_tab) + 1 &&
          (_index == 0 || m_control.roomGuiGetAccPossession( _chara, m_tab, _index - 1))) {
          if (_func_get_accessory( _chara, m_tab) != _index) {
            m_motion.setVariable("acc_icon_cursor", 1);
            ::g_menu_sound.on_decide();  // SE再生

            _func_set_accessory( _chara, m_tab, _index)

            m_parent._update_emote();

            m_control.playVoiceScene_dressUp(); // ボイス
            m_control.playSeDressUp();  // 新規ジングル演奏 いろりの部屋

            if (_index != 0) ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_DRESS_UP");
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_x > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x -= 1;
          _set_cursor();
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_x < c_icon_width - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_x += 1;
          _set_cursor();
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_y > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y -= 1;
          _set_cursor();
/*
        } else if (_is_cursor_item() && m_cursor_y == 0) {
          if (m_scroll[m_tab] > 0) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_scroll[m_tab]--;
            _draw_tab_icon();
            _set_cursor();
          }
*/
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_y < c_icon_height - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y += 1;
          _set_cursor();
/*
        } else if (_is_cursor_item() && m_cursor_y == c_icon_height - 1) {
          if (m_scroll[m_tab] < c_scroll_max[m_tab]) {
            ::g_menu_sound.on_move_cursor();// SE再生
            m_scroll[m_tab]++;
            _draw_tab_icon();
            _set_cursor();
          }
*/
        }
      } else if (m_input.keyPressed(KEY.L) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.L3)) ) {
        ::g_menu_sound.on_move_tab();// SE再生
        m_tab = (m_tab + ACC_TAB.NUM - 1) % ACC_TAB.NUM;
        _draw_tab_icon();
        _set_cursor();
        m_parent._emote_up(_table[m_tab],0);
      } else if (m_input.keyPressed(KEY.R) ||
          (System.getSpec() == "nx" && m_input.keyPressed(KEY.R3)) ) {
        ::g_menu_sound.on_move_tab();// SE再生
        m_tab = (m_tab + 1) % ACC_TAB.NUM;
        _draw_tab_icon();
        _set_cursor();
        m_parent._emote_up(_table[m_tab],0);
      }

      ::util_update_button_motion( m_motion );
      system_wait();
    }

    m_parent._emote_up(0,_emote_y_bak);

  }

  function _draw_tab_icon() {
    m_motion.setVariable("acc_player_chara", m_parent.m_cursor_chara_select);
    m_motion.setVariable("acc_tab", m_tab);
    m_motion.progress(1);
    _draw_icon(m_parent.m_cursor_chara_select);
  }


  function _draw_icon(_chara) {
    for (local i = 0;i < ACC_TAB.NUM;i++) {
//      _draw_icon_sub( i, c_table_name[i], c_icon_num[_chara][i], c_chara_name[_chara]);
      _draw_icon_sub( i, c_table_name[i], m_control.getRoomCharaAccessaryNum(_chara, i), c_chara_name[_chara]);
    }
  }
  function _draw_icon_sub( _tab, _name, _num, _chara_name) {
    local _chara = m_parent.m_cursor_chara_select;

    m_motion.setVariable(format("icon_%s_%s", _chara_name, _name), 0);
    for(local y = 0;y < c_icon_height;y++) {
      for(local x = 0;x < c_icon_width;x++) {
//        local _index = (m_scroll[_tab] + y) * c_icon_width + x;
        local _index = y * c_icon_width + x;
//はずすのぶん＋１して表示アイコン数チェック
        if (_index < _num + 1) {
          local _motion = m_motion.getLayerMotion(format("icon_%s_%s_x%1d_y%1d", _chara_name, _name, x + 1, y + 1));
          if (_motion) {
            if (_index != 0 && m_control.roomGuiGetAccPossession(_chara, _tab, _index - 1) > 0) {
              _motion.setVariable(format("icon_%s_%s", _chara_name, _name), _index);
            } else {
//未開放アイテムひとまず、０
              _motion.setVariable(format("icon_%s_%s", _chara_name, _name), 0);
            }
          }
        }
      }
    }
  }


  function _set_cursor() {
    m_motion.setVariable("acc_icon_pos_x", m_cursor_x);
    m_motion.setVariable("acc_icon_pos_y", m_cursor_y);
    m_motion.setVariable("acc_icon_cursor_disable", 0);

//フラッシュ処理ができる
    m_motion.setVariable("acc_icon_cursor", 0);

    local _chara = m_parent.m_cursor_chara_select;
    local _index = m_cursor_y * c_icon_width + m_cursor_x;
    local _grade = 0;
    if (_index > 0) _grade = m_control.roomGuiGetAccPossession(_chara, m_tab, _index - 1);
    if (_index < m_control.getRoomCharaAccessaryNum(_chara, m_tab) + 1 && _index > 0 && _grade > 0) {
      m_motion.setVariable("acc_grade_visible", 1);

      local _motion = m_motion.getLayerMotion("left_menu_grade_num_0");
      if (_motion) _motion.setVariable("acc_grade_num", _grade % 10);
      _motion = m_motion.getLayerMotion("left_menu_grade_num_1");
      if (_motion) _motion.setVariable("acc_grade_num", _grade > 9 ? (_grade / 10) % 10 : 10);
      _motion = m_motion.getLayerMotion("left_menu_grade_num_2");
      if (_motion) _motion.setVariable("acc_grade_num", _grade > 99 ? (_grade / 100) % 10 : 10);

      local _motion = m_motion.getLayerMotion("itemname");
      if (_motion) {
        _motion.setVariable("acc_player_chara", _chara);
        _motion.setVariable("acc_tab", m_tab);
        _motion.setVariable(format("icon_%s_%s", c_chara_name[_chara], c_table_name[m_tab]), _index);
      }
    } else {
      m_motion.setVariable("acc_grade_visible", 0);

      local _motion = m_motion.getLayerMotion("itemname");
      if (_motion) {
        _motion.setVariable(format("icon_%s_%s", c_chara_name[_chara], c_table_name[m_tab]), 0);
      }

    }
  }

  function _draw_room() {
    m_motion.setVariable("room_frame", m_parent.m_room["frame"] + 1);
    m_motion.setVariable("room_wall_type" , m_parent.m_room["room_wall_type"] + 1);
    m_motion.setVariable("room_wall_front" , m_parent.m_room["room_wall_front"]);
    m_motion.setVariable("wall_front_type" , m_parent.m_room["room_wall_front_type"]);
    m_motion.setVariable("room_wall_side" , m_parent.m_room["room_wall_side"]);
    m_motion.setVariable("room_floor", m_parent.m_room["floor"] + 1);
    m_motion.setVariable("room_floor_type", m_parent.m_room["floor_type"]);
    m_motion.setVariable("ceilling_parts", m_parent.m_room["ceilling_parts"]);


    local _table = ["petf_disp_dog","petf_disp_cat","petf_disp_bird","petf_disp_ham"];
    local _pet_pos = array(4);
    local _pet_type = array(4);
    for (local i=0;i<4;i++) {
      m_motion.setVariable(_table[i], 0);

      _pet_pos[i] = m_control.roomGuiGetCharaPetPos(m_parent.m_cursor_chara_select, i);
      _pet_type[i] = m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, i);
    }

    local  c_furniture_pet_kind = [0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,3,2,1, 4,4,0,0,0, 0,0,0,0,0,
    0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0, 0,0,0,0,0];

    for(local y = 0;y < HS_ROOM_LAYOUT_FURNITURE_HEIGHT;y++) {
      for(local x = 0;x < HS_ROOM_LAYOUT_FURNITURE_WIDTH;x++) {
        local _motion = m_motion.getLayerMotion(format("x%02d_y%02d",x + 1,y + 1));

//ペット家具かどうか、ペットの種類
        local _pet_kind = c_furniture_pet_kind[m_parent.m_data[x][y]] - 1;

        if (_motion) {//ペット位置で存在チェック
          if (_pet_kind >= 0) if (_pet_pos[_pet_kind] == y * 7 + x + 1) _motion.setVariable(_table[_pet_kind], _pet_type[_pet_kind]);
          _motion.setVariable("room_furniture", m_parent.m_data[x][y]);
        }
      }
    }
  }

}


class RoomPetMenu {
  m_layer = null;
  m_control = null;
  m_parent = null;
  m_input = null;

  m_motion = null;
  m_motion_ticket = null;

  m_cursor = null;
  c_cursor_num = 4;

  m_cursor_ticket = null;
  c_cursor_ticket_num = 3;

  constructor( _layer, _parent) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    m_motion = Motion(m_layer);
    m_motion.chara = "irori_feeding_pet";
    m_motion.motion = "stand";
    m_motion.visible = true;

    m_motion_ticket = Motion(m_layer);
    m_motion_ticket.chara = "irori_feeding_ticket";
    m_motion_ticket.motion = "stand";
    m_motion_ticket.visible = false;

    m_cursor = 0;
    m_cursor_ticket = 0;
  }

  function system_wait(_count = 1) {
    if (_count < 1) _count = 1;
    for (local i=0;i<_count;i++) {
      ::util_update_button_motion( m_motion );
      ::util_update_button_motion( m_motion_ticket );
      wait();
    }
  }

  function exec() {
    m_motion.setVariable("feeding_pet_cursor_pos_x", m_cursor);
//フラッシュ処理ができる
    m_motion.setVariable("feeding_pet_cursor", 0);

    m_motion.setVariable("top_status_pet_dog" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.DOG));
    m_motion.setVariable("top_status_pet_cat" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.CAT));
    m_motion.setVariable("top_status_pet_bird", m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.BIRD));
    m_motion.setVariable("top_status_pet_ham" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.HAM));

    system_wait();

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();  // SE再生
        m_motion.setVariable("feeding_pet_cursor", 1);
        system_wait(3);
        _exec_ticket();
        m_motion.setVariable("feeding_pet_cursor", 0);
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor -= 1;
          m_motion.setVariable("feeding_pet_cursor_pos_x", m_cursor);
//          m_motion.animateVariable("feeding_pet_cursor_pos_x", m_cursor,10);
//          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor < c_cursor_num - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor += 1;
          m_motion.setVariable("feeding_pet_cursor_pos_x", m_cursor);
//          m_motion.animateVariable("feeding_pet_cursor_pos_x", m_cursor,10);
//          system_wait(3);
        }
      }

      ::util_update_button_motion( m_parent.m_motion );
      system_wait();
    }

    m_motion.setVariable("feeding_pet_window", 2);
    system_wait(15);
  }

  function _update_ticket_sub(_motion,_v) {
    local _mot = _motion.getLayerMotion("feeding_ticket_num_0");
    if (_mot) _mot.setVariable("feeding_ticket_num", _v % 10);
    _mot = _motion.getLayerMotion("feeding_ticket_num_1");
    if (_mot) _mot.setVariable("feeding_ticket_num", _v < 10 ? 10 : (_v / 10) % 10);
    _mot = _motion.getLayerMotion("feeding_ticket_num_2");
    if (_mot) _mot.setVariable("feeding_ticket_num", _v < 100 ? 10 : (_v / 100) % 10);
    _mot = _motion.getLayerMotion("feeding_ticket_num_3");
    if (_mot) _mot.setVariable("feeding_ticket_num", _v < 1000 ? 10 : (_v / 1000) % 10);
  }

  function _update_ticket() {
    local _max = false;
    if (m_control.roomGuiGetCharaPetLevel(m_parent.m_cursor_chara_select,m_cursor) >= PET_LEVEL_MAX) _max = true;

    local _gold = m_control.roomGuiGetFeedTicket(0);
    local _motion = m_motion_ticket.getLayerMotion("gold_ticket_num");
    if (_motion) _update_ticket_sub(_motion,_gold);
    m_motion_ticket.setVariable("gold_disable"  , (_gold && _max == false) ? 0 : 1);

    local _silver = m_control.roomGuiGetFeedTicket(1);
    _motion = m_motion_ticket.getLayerMotion("silver_ticket_num");
    if (_motion) _update_ticket_sub(_motion,_silver);
    m_motion_ticket.setVariable("silver_disable", (_silver && _max == false) ? 0 : 1);

    local _bronze = m_control.roomGuiGetFeedTicket(2);
    _motion = m_motion_ticket.getLayerMotion("bronze_ticket_num");
    if (_motion) _update_ticket_sub(_motion,_bronze);
    m_motion_ticket.setVariable("bronze_disable", (_bronze && _max == false) ? 0 : 1);

    m_motion_ticket.setVariable("change_silver_disable", _silver < 10 ? 1 : 0);
    m_motion_ticket.setVariable("change_bronze_disable", _bronze < 10 ? 1 : 0);
  }

  function _update_pet() {
    local _level = m_control.roomGuiGetCharaPetLevel(m_parent.m_cursor_chara_select, m_cursor);
    if (_level == PET_LEVEL_MAX) {
      m_motion_ticket.setVariable("pet_level_max",1);
    } else {
      m_motion_ticket.setVariable("pet_level_max",0);
      local _motion_array = [];
      for (local i=0;i<2;i++) _motion_array.append(m_motion_ticket.getLayerMotion(format("pet_level_%1d",i)));
      gadget_motion_num_set_color2(_motion_array,"score_num",_level,2,"score_color",0);
    }

    local _motion_array = [];
    for (local i=0;i<5;i++) _motion_array.append(m_motion_ticket.getLayerMotion(format("pet_next_exp_%1d",i)));
    gadget_motion_num_set_color2(_motion_array,"score_num",m_control.roomGuiGetCharaPetEXPNext(m_parent.m_cursor_chara_select, m_cursor),5,"score_color",0);
    m_motion_ticket.setVariable("pet_exp_gauge",m_control.roomGuiGetCharaPetGuage(m_parent.m_cursor_chara_select, m_cursor));
  }

  function _exec_ticket() {
    m_motion_ticket.play("stand",MOTION.FORCE);

    m_motion_ticket.setVariable("feeding_cursor_pos", m_cursor_ticket);
    m_motion_ticket.setVariable("status_pet", m_cursor);
    m_motion_ticket.progress(1);

    _update_ticket();
    _update_pet();
//ペットの種類セット
    m_motion_ticket.setVariable("top_status_pet_dog" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.DOG));
    m_motion_ticket.setVariable("top_status_pet_cat" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.CAT));
    m_motion_ticket.setVariable("top_status_pet_bird", m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.BIRD));
    m_motion_ticket.setVariable("top_status_pet_ham" , m_control.roomGuiGetCharaPetType(m_parent.m_cursor_chara_select, ROOM_PET.HAM));

    m_motion_ticket.visible = true;

//    m_parent.m_emote.setScale(0.15);
    local _table = [-230,-200,-190,-190];
    m_parent.m_emote.setCoord( -250, _table[m_parent.m_cursor_chara_select]);
    m_parent.m_emote.visible = true;

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        if (m_cursor_ticket > 2) {
          local _grade = 4 - m_cursor_ticket;
          if (_grade < 0 || 1 < _grade) _grade = 0;
          if (m_control.roomGuiGetFeedTicket(_grade + 1) >= 10) {
            ::g_menu_sound.on_decide();  // SE再生
            m_control.roomGuiSetFeedTicket(_grade + 1 , m_control.roomGuiGetFeedTicket(_grade + 1) - 10);
            m_control.roomGuiSetFeedTicket(_grade , m_control.roomGuiGetFeedTicket(_grade) + 1);
            m_parent._draw_ticket();
            _update_ticket();
          }
        } else {
          local _grade = 2 - m_cursor_ticket;
          if (_grade < 0 || 2 < _grade) _grade = 0;
          if (m_control.roomGuiGetFeedTicket(_grade) > 0 && m_control.roomGuiGetCharaPetLevel(m_parent.m_cursor_chara_select,m_cursor) < PET_LEVEL_MAX) {
            ::g_menu_sound.on_decide();  // SE再生
            _ticket_use(_grade);
            _update_ticket();
          }
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor_ticket > 0 && m_cursor_ticket != 3) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_ticket -= 1;
          m_motion_ticket.setVariable("feeding_cursor_pos", m_cursor_ticket);
//          m_motion_ticket.animateVariable("feeding_cursor_pos", m_cursor_ticket,10);
          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor_ticket < c_cursor_ticket_num - 1 || m_cursor_ticket == 3) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_ticket += 1;
          m_motion_ticket.setVariable("feeding_cursor_pos", m_cursor_ticket);
//          m_motion_ticket.animateVariable("feeding_cursor_pos", m_cursor_ticket,10);
          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_ticket > c_cursor_ticket_num - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_ticket -= 2;
          m_motion_ticket.setVariable("feeding_cursor_pos", m_cursor_ticket);
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_ticket < c_cursor_ticket_num) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_ticket += (m_cursor_ticket == 0) ? 3 : 2;
          m_motion_ticket.setVariable("feeding_cursor_pos", m_cursor_ticket);
        }
      }

      ::util_update_button_motion( m_parent.m_motion );
      system_wait();
    }

//    m_parent.m_emote.setScale(0.15);
    m_parent._draw_emote();
    m_parent.m_emote.visible = false;

    m_motion_ticket.visible = false;
  }

  function _ticket_use(_grade) {
    m_control.playVoiceScene_petMeal(); // ボイス この3つのなかで一番きかせたいのはこれ ※3つを分割して鳴らしたいけど演出上1つのタイミングなので取捨選択します
    m_control.playSePetMogu();  // 新規ジングル演奏 いろりの部屋  この3つのなかで次にきかせたいのはこれ
//    m_control.playSePetExpUp(); // 新規ジングル演奏 いろりの部屋

    local _pet = m_cursor;

    m_control.roomGuiSetFeedTicket(_grade , m_control.roomGuiGetFeedTicket(_grade) - 1);
    m_parent._draw_ticket();
    _update_ticket();

    local _gain = m_control.getRoomPetGainExp(_grade);
    local _skip = false;
    local _old_level = m_control.roomGuiGetCharaPetLevel( m_parent.m_cursor_chara_select, _pet);
    local _old_leve2 = _old_level;

    while (_gain > 0) {
      local _up = (_skip ? _gain : (_gain < 47) ? _gain : 47);
      m_control.roomGuiSetCharaPetEXP( m_parent.m_cursor_chara_select, _pet , m_control.roomGuiGetCharaPetEXP( m_parent.m_cursor_chara_select, _pet) + _up);
      _gain -= _up;

      if (_old_leve2 < m_control.roomGuiGetCharaPetLevel( m_parent.m_cursor_chara_select, _pet)) {
        m_control.playSePetExpUp();         // 新規ジングル演奏 いろりの部屋
        m_control.playSeFukubikiGet(true);  // 新規ジングル演奏 いろりの部屋   ペットレベルアップジングル、ペットゲットジングルをここでも鳴らします
        _old_leve2 = m_control.roomGuiGetCharaPetLevel( m_parent.m_cursor_chara_select, _pet);
      }

      m_parent._draw_pet();
      _update_pet();

      ::util_update_button_motion( m_parent.m_motion );
      if (_skip == false) {
        system_wait();
        if (m_input.keyPressed(KEY.A) || m_input.keyPressed(KEY.B)) _skip = true;
      }
    }

    if (_old_level < m_control.roomGuiGetCharaPetLevel( m_parent.m_cursor_chara_select, _pet))
      ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_PET_LEVEL_UP");

    system_wait();
  }
}

//ペット選択 （0 = キャンセル : 1-6 ）
class RoomPetSelectMenu {
  m_layer = null;
  m_control = null;
  m_parent = null;
  m_input = null;

  m_kind = null;

  m_motion = null;

  m_cursor = null;
  m_cursor_max = null;
  c_num_table = [5,6,5,5];
  c_variable_table = ["select_dog_cursor_pos_x","select_cat_cursor_pos_x","select_bird_cursor_pos_x","select_ham_cursor_pos_x"];
  c_layer_table = ["icon_dog_x%1d","icon_cat_x%1d","icon_bird_x%1d","icon_ham_x%1d"];
  c_layer_variable_table = ["icon_pet_dog","icon_pet_cat","icon_pet_bird","icon_pet_ham"];

  constructor( _layer, _parent, _kind) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    m_kind = _kind;

    m_motion = Motion(m_layer);
    m_motion.chara = "irori_select_pet";
    m_motion.motion = "stand";
    m_motion.visible = true;

    m_cursor = 0;
    m_cursor_max = c_num_table[m_kind] - 1;
  }

  function system_wait(_count = 1) {
    if (_count < 1) _count = 1;
    for (local i=0;i<_count;i++) {
      ::util_update_button_motion( m_motion );
      wait();
    }
  }

  function _update_name() {
    local _motion = m_motion.getLayerMotion("itemname");

    local _grade = m_control.roomGuiGetPetPossession(m_kind, m_cursor);
    if (_grade == 0) {
      m_motion.setVariable("pet_grade_visible", 0);
      if (_motion) _motion.setVariable(c_layer_variable_table[m_kind], 0);
      return;
    }

    m_motion.setVariable("pet_grade_visible", 1);

    local _motion = m_motion.getLayerMotion("itemname");
    if (_motion) {
      _motion.setVariable(c_layer_variable_table[m_kind], m_cursor + 1);
    }

    _motion = m_motion.getLayerMotion("pet_grade_num_0");
    if (_motion) _motion.setVariable("pet_grade_num", _grade % 10);
    _motion = m_motion.getLayerMotion("pet_grade_num_1");
    if (_motion) _motion.setVariable("pet_grade_num", _grade > 9 ? (_grade / 10) % 10 : 10);
    _motion = m_motion.getLayerMotion("pet_grade_num_2");
    if (_motion) _motion.setVariable("pet_grade_num", _grade > 99 ? (_grade / 100) % 10 : 10);
  }

  function exec() {
    m_motion.setVariable("select_pet_type", m_kind);
    m_motion.progress(1);
    _update_icon();
    m_motion.setVariable(c_variable_table[m_kind], m_cursor);
//フラッシュ処理ができる
    m_motion.setVariable("select_pet_cursor", 0);
    _update_name();

    system_wait();

    local _ret = 0;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
//ペット所持状況によるチェック
        if (m_control.roomGuiGetPetPossession(m_kind, m_cursor)) {
          ::g_menu_sound.on_decide();  // SE再生
          m_control.playVoiceScene_petFurniturePetDecide(); // ボイス
          m_motion.setVariable("select_pet_cursor", 1);
          system_wait(3);
          _ret = m_cursor + 1;
          _exit = true;
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor -= 1;
          m_motion.setVariable(c_variable_table[m_kind], m_cursor);
          _update_name();
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor < m_cursor_max) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor += 1;
          m_motion.setVariable(c_variable_table[m_kind], m_cursor);
          _update_name();
        }
      }

      ::util_update_button_motion( m_parent.m_motion );
      system_wait();
    }

    m_motion.setVariable("select_pet_window", 2);
    system_wait(15);

    return _ret;
  }

  function _update_icon() {
    for (local i=0;i<c_num_table[m_kind];i++) {
      local _motion = m_motion.getLayerMotion(format(c_layer_table[m_kind],i+1));
      if (_motion) {
        if (m_control.roomGuiGetPetPossession(m_kind, i))
          _motion.setVariable(c_layer_variable_table[m_kind],i+1);
        else
          _motion.setVariable(c_layer_variable_table[m_kind],0);
      }
    }
  }
}


class RoomFukubikiMenu {
  m_layer = null;
  m_motion = null;
  m_control = null;
  m_parent = null;
  m_input = null;
  m_cursor = null;
  c_cursor_max = 1;

  m_skip = null;

  constructor( _layer, _parent) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    m_motion = Motion(m_layer);
    m_motion.chara = "irori_fukubiki";
    m_motion.motion = "stand";
    m_motion.visible = true;

    m_motion.setVariable("button_10ren_disable", (m_control.roomGuiGetGachaTicket() < 10) ? 1 : 0);
    m_motion.setVariable("button_single_disable", (m_control.roomGuiGetGachaTicket() < 1) ? 1 : 0);

    m_motion.setVariable("fukubiki_cursor_pos_x", m_cursor);
//フラッシュ処理ができる
    m_motion.setVariable("fukubiki_cursor", 0);

    m_cursor = 0;
    m_skip = false;


//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function system_wait(_count = 1) {
    if (_count < 1) _count = 1;
    for (local i=0;i<_count;i++) {
      ::util_update_button_motion( m_motion );
      wait();
    }
  }

  function exec() {
    system_wait();

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        if (m_control.roomGuiGetGachaTicket() > 0 && (m_cursor == 0 || m_control.roomGuiGetGachaTicket() >= 10)) {
          ::g_menu_sound.on_decide();  // SE再生
          m_motion.setVariable("fukubiki_cursor", 1);
          system_wait(3);
          _decide();
          m_motion.setVariable("fukubiki_cursor", 0);
        }
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor -= 1;
          m_motion.setVariable("fukubiki_cursor_pos_x", m_cursor);
//          m_motion.animateVariable("fukubiki_cursor_pos_x", m_cursor,10);
          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor < c_cursor_max) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor += 1;
          m_motion.setVariable("fukubiki_cursor_pos_x", m_cursor);
//          m_motion.animateVariable("fukubiki_cursor_pos_x", m_cursor,10);
          system_wait(3);
        }
      }

      ::util_update_button_motion( m_motion );
      system_wait();
    }

    m_motion.setVariable("fukubiki_window", 2);
    system_wait(10);
  }

  function _skip_check_wait(_frame) {
    local _wait_frame = _frame;
    while (m_skip == false && _wait_frame > 0) {
      _wait_frame--;
      if (m_input.keyPressed(KEY.A)) m_skip = true;
      system_wait();
    }
  }

  function _skip_check_wait_motion_playing() {
    while (m_skip == false && m_motion.getPlaying()) {
      if (m_input.keyPressed(KEY.A)) m_skip = true;
      system_wait();
    }
  }

  function _get_fukubiki_item(_data) {
    switch (_data.type) {
    case FUKUBIKI_ITEM.FRAME :
    case FUKUBIKI_ITEM.WALL :
    case FUKUBIKI_ITEM.WALL_FRONT :
    case FUKUBIKI_ITEM.WALL_SIDE :
    case FUKUBIKI_ITEM.FLOOR :
    case FUKUBIKI_ITEM.FLOOR_TYPE :
    case FUKUBIKI_ITEM.FURNITURE :
    case FUKUBIKI_ITEM.CEILLING :
      local _item = m_parent._calc_item_num(_data.type, _data.item );
      m_control.roomGuiSetItemLevel(_item , m_control.roomGuiGetItemLevel(_item) + 1);
//printf("_item = %d\n",_item);
      break;
    case FUKUBIKI_ITEM.FEED :
      local _grade = _data.item;
      m_control.roomGuiSetFeedTicket(_grade , m_control.roomGuiGetFeedTicket(_grade) + 1);
      break;
    case FUKUBIKI_ITEM.PET :
      local _kind = _data.pet_kind;
      local _pet = _data.item;
      m_control.roomGuiIncPetPossession(_kind, _pet);

//printf("pet_kind = %d item = %d\n",_data.pet_kind,_data.item);

      break;
    case FUKUBIKI_ITEM.ACC :
      local _part = _data.part;
      local _type = _data.item;
      m_control.roomGuiIncAccPossession(_data.chara, _part, _type);
      break;
    }
  }

  function _decide() {
    local _draw = m_cursor ? 10 : 1;

    local _get_pet = false;
    local _get_pet_kind = array(10,0);
    local _get_pet_num = 0;
    local _get_pet_data = null;

    local _get_data = [];

    local _voicePetType = 0;
    local _isKaburi = true;
    local _is10 = (_draw == 10) ? true : false;

    while (_draw > 0) {
      _draw--;
      m_control.roomGuiSetGachaTicket( m_control.roomGuiGetGachaTicket() - 1);

//      local _times = 1;
//マスタービルドでは開発用コードを実行しません 時短有効だと10倍の報酬ゲット
//      if (!isMasterBuild() && ::g_emu_task.getAttribute("x-roomjitan")) _times = 10;
//      for (local _fukubiki_time = 0; _fukubiki_time < _times;_fukubiki_time++) {

//ふくびきの引く処理
        local _data = m_control.roomGetFukubikiData(m_parent.m_cursor_chara_select, m_parent);

//デバッグ用を除く初回だけ
//        if (_fukubiki_time == 0) {
          _get_data.append(_data);//表示用バッファに追加
//新規ペットゲットでレア判定
          if (_data.type == FUKUBIKI_ITEM.PET) {
            local _kind = _data.pet_kind;
            local _pet = _data.item;
            if (m_control.roomGuiGetPetPossession(_kind, _pet) == 0) {
              _get_pet = true;
              _get_pet_kind[_get_pet_num++] = _kind;

              _get_pet_data = _data;

              _voicePetType = _kind;  // 新規ペットの最後の1匹の種類をボイスに反映する用、後着優先
              _isKaburi = false;
            }
          }
//        }

        _get_fukubiki_item(_data);

//被りチェック ボイス用 _get_fukubiki_item() 実行後に実施（でないと個数チェックできない）
        {
          switch (_data.type) {
          case FUKUBIKI_ITEM.FRAME :
          case FUKUBIKI_ITEM.WALL :
          case FUKUBIKI_ITEM.WALL_FRONT :
          case FUKUBIKI_ITEM.WALL_SIDE :
          case FUKUBIKI_ITEM.FLOOR :
          case FUKUBIKI_ITEM.FLOOR_TYPE :
          case FUKUBIKI_ITEM.FURNITURE :
          case FUKUBIKI_ITEM.CEILLING :
            if (!m_control.roomGuiGetItemLevel(m_parent._calc_item_num(_data.type, _data.item ))) _isKaburi = false; // 1つも持っていない場合
            break;
          case FUKUBIKI_ITEM.FEED :
            local _grade = _data.item;  // >_grade 金０銀１銅２
            if (_grade < 2) _isKaburi = false;  // 金銀エサチケは「被りなし」扱い。ペット成長でプレイヤーが攻略しやすくなるので。ブロンズエサチケはほぼ毎回排出されるので被り扱い（でないとnoPetボイスしか流れなくなる）
            break;
//          case FUKUBIKI_ITEM.PET :  // 上記で実施済み
          case FUKUBIKI_ITEM.ACC :
            if (!m_control.roomGuiGetAccPossession(_data.chara, _data.part, _data.item)) _isKaburi = false; // 1つも持っていない場合
            break;
          }
        }

//      }
    }

//ジングル再生場所をレア確定直後にします。セーブより先にします。（ボタン押してすぐレアジングル鳴らすことを優先します） ※[備忘] セーブダイアログ中にBGMも鳴っているのでダイアログ中にジングルが鳴っているのは問題ないと判断します
//現状レアはペットだけ
    local _isRare = _get_pet;
//新規ペット有がtrue、それ以外false
    m_control.playSeFukubikiStart(_get_pet); // 新規ジングル演奏 いろりの部屋

    ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WORK_HISTORY);
    if (::g_systemdata.IsRequestedAutosave()) ::g_systemdata.TryAutosave();     // AUTOセーブ（これまでのAUTOセーブ要求はクリアされる）

printf("fukubiki_screen 2\n");

    m_motion.setVariable("fukubiki_screen", 2);
    m_motion.setVariable("fukubiki_button_pos_x", 1);
    m_motion.setVariable("fukubiki_cursor_pos_x", 2);

    m_skip = false;

    _skip_check_wait(5);

printf("fukubiki_screen 3\n");

//福引チケット消費演出
    m_motion.setVariable("fukubiki_screen", 3);
//    m_motion.setVariable("result_icon_01", 1);
//    m_motion.setVariable("result_icon_10", 1);
    m_motion.setVariable("fukubiki_times", m_cursor);

    _skip_check_wait(m_cursor ? 100 : 60);

printf("fukubiki_screen 4\n");

//演出開始
    m_motion.setVariable("fukubiki_screen", 4);
    m_motion.setVariable("result_icon_01", 1);
    m_motion.setVariable("result_icon_10", 1);
    m_motion.setVariable("production", _isRare ? 1 : 0);
    m_motion.setVariable("production_normal", 0);

   _skip_check_wait(60);

    m_motion.setVariable("production_normal", 1);
    if (m_cursor) {
      _decide_draw_icon(10,_get_data,false);
    } else {
      _decide_draw_icon(1,_get_data,false);
    }


    _skip_check_wait(40 + 100 * m_cursor);

    if (_get_pet) 
{
printf("pet get\n\n");
//      for(local i=0;i<_get_pet_num;i++) {
      local i=_get_pet_num-1;//最後のひとつだけ
      {
        m_motion.setVariable("fukubiki_icon", 8 + _get_pet_kind[i]);
        local _table_name = ["icon_pet_dog", "icon_pet_cat", "icon_pet_bird", "icon_pet_ham"];
        m_motion.setVariable(_table_name[_get_pet_kind[i]], _get_pet_data.item + 1);

        m_motion.setVariable("fukubiki_screen", 5);
        m_motion.setVariable("fukubiki_pet_text", _get_pet_kind[i]);
//        _skip_check_wait(20);
//        m_motion.setVariable("fukubiki_screen", 4);
//        _skip_check_wait(1);
      }
      _skip_check_wait(300);
    }

    m_parent._draw_ticket();


//一瞬ペットがみえてたのはこれか？
    m_motion.setVariable("fukubiki_screen", 6);
    m_motion.setVariable("production", _isRare ? 1 : 0);
    _skip_check_wait(40);

//結果表示

    // ジングル鳴らすタイミングを「10連アイコンが10個並ぶタイミング」にします
    m_control.playSeFukubikiGet(_isRare); // 新規ジングル演奏 いろりの部屋
    m_control.playVoiceScene_fukubikiListGet(_isKaburi, !_get_pet, _voicePetType, _is10);

    m_motion.setVariable("fukubiki_screen", 1);
    if (m_cursor) {
      m_motion.setVariable("result_icon_10", 0);
      _decide_draw_icon(10,_get_data);
    } else {
      m_motion.setVariable("result_icon_01", 0);
      _decide_draw_icon(1,_get_data);
    }

    local _wait = true;
    while (_wait) {
      if (m_input.keyPressed(KEY.A)) _wait = false;
      system_wait();
    }

    if (m_cursor) {
      m_motion.setVariable("result_icon_10", 1);
      _decide_draw_icon(10,_get_data);
    } else {
      m_motion.setVariable("result_icon_01", 1);
      _decide_draw_icon(1,_get_data);
    }

    _skip_check_wait(40);

    m_motion.setVariable("fukubiki_screen", 0);
    m_motion.setVariable("fukubiki_button_pos_x", 0);
    m_motion.setVariable("fukubiki_cursor_pos_x", m_cursor);
    m_motion.setVariable("button_10ren_disable", (m_control.roomGuiGetGachaTicket() < 10) ? 1 : 0);
    m_motion.setVariable("button_single_disable", (m_control.roomGuiGetGachaTicket() < 1) ? 1 : 0);

    m_control.playVoiceScene_fukubikiGet(!_get_pet);  // ボイス
  }

  function _decide_draw_icon(_num, _get_data, _result = true) {
    m_motion.progress(1);

    local _mot = m_motion;
    if (_result) _mot = m_motion.getLayerMotion(format("fukubiki_result_icon_%02d",_num));
    if (_mot)
    for (local i=0;i<_num;i++) {
      local _icon = 0;
      local _var = 0;

      if (_get_data[i].type < FUKUBIKI_ITEM.FEED) {
        _icon = _get_data[i].type;
        _var = _get_data[i].item + 1;
      } else if (_get_data[i].type <= FUKUBIKI_ITEM.FEED) {
        _icon = 32;
        _var = (2 - _get_data[i].item) + 1;
      } else if (_get_data[i].type == FUKUBIKI_ITEM.PET) {
        _icon = 8 + _get_data[i].pet_kind;
        _var = _get_data[i].item + 1;

//printf("pet_kind = %d item = %d\n",_get_data[i].pet_kind,_get_data[i].item);

      } else if (_get_data[i].type == FUKUBIKI_ITEM.ACC) {
        _icon = 12 + _get_data[i].chara * 5 + _get_data[i].part;
        _var = _get_data[i].item + 1;
      }

printf("_icon = %d _var = %d\n",_icon,_var);

      local _motion = null;
      if (_result) _motion = _mot.getLayerMotion(format("fukubiki_result_icon_%02d",i+1));
      else _motion = _mot.getLayerMotion(format("icon_%02d",i+1));
      if (_motion) {
//printf("found ");

        _motion.setVariable("fukubiki_icon", _icon);
        local _table_name = ["icon_frame","icon_wall_type","icon_wall_front","icon_wall_side",
"icon_floor","icon_floor_type","icon_furniture","icon_ceilling",
"icon_pet_dog", "icon_pet_cat", "icon_pet_bird", "icon_pet_ham",
"icon_yusuke_glasses", "icon_yusuke_head", "icon_yusuke_breast", "icon_yusuke_arm", "icon_yusuke_leg",
"icon_jb_glasses", "icon_jb_head", "icon_jb_breast", "icon_jb_arm", "icon_jb_leg",
"icon_irori_glasses", "icon_irori_head", "icon_irori_breast", "icon_irori_arm", "icon_irori_leg",
"icon_alice_glasses", "icon_alice_head", "icon_alice_breast", "icon_alice_arm", "icon_alice_leg",
"icon_feed",
];
        _motion.setVariable(_table_name[_icon], _var);
      }


    }
  }
}


class RoomOtherMenu {
  m_layer = null;
  m_motion = null;

  m_control = null;

  m_parent = null;
  m_input = null;

  m_cursor_y = null;
  c_icon_height = 4;


  constructor( _layer, _parent) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();

    m_motion = Motion(m_layer);
    m_motion.chara = "irori_other";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.setVariable("button_caption", 2);

    m_cursor_y = 0;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }


  function system_wait(_count = 1) {
    if (_count < 1) _count = 1;
    for (local i=0;i<_count;i++) {
      ::util_update_button_motion( m_motion );
      wait();
    }
  }

  function exec() {
    m_motion.setVariable("other_cursor_pos_y", m_cursor_y);
//フラッシュ処理ができる
    m_motion.setVariable("other_button_cursor", 0);

    system_wait();

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        m_motion.setVariable("other_button_cursor", 1);
        system_wait(3);
        _exit = _decide();
        m_motion.setVariable("other_button_cursor", 0);
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      } else if (m_input.keyPressed(KEY.UP)) {
        if (m_cursor_y > 0) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y -= 1;
          m_motion.animateVariable("other_cursor_pos_y", m_cursor_y,10);
          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.DOWN)) {
        if (m_cursor_y < c_icon_height - 1) {
          ::g_menu_sound.on_move_cursor();// SE再生
          m_cursor_y += 1;
          m_motion.animateVariable("other_cursor_pos_y", m_cursor_y,10);
          system_wait(3);
        }
      }

      system_wait();
    }
  }

  function _decide() {
    local _ret = false;
      switch (m_cursor_y) {
      case 0:
        if (System.getSpec() != "win") {
          ::g_menu_sound.on_decide();
          if (ranking_is_network_ok_with_sign_in()) {
            local _ranking = RoomRankingViewer(m_parent.m_layer_ranking_bg,m_parent.m_layer_ranking_fg);
            _ranking.exec();
          } else {
            local _net = null;
            if (System.getSpec() == "nx")
              _net = ::g_CommonSession.net;
            else
              _net = NetworkModule(null);

        // サインアウトしている場合
            if (System.getSpec() == "ps4" && !_net.isSignedinUser()) {
              printf(">>>>>> Signed out.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_SIGNOUT);
            } else if (!_net.isConnected()) {
        // ネットワークステータスがエラーの場合
              printf(">>>>>> Network error.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            } else if (::g_network_status == NETWORK_STATUS_NONE) {
        // ネットワークステータスがなしの場合（念のためネットワークエラー扱い）
              printf(">>>>>> Status none.\n");
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            } else {
        //他のエラー
              ::motion_dialog_normal(DIALOG_NORMAL_INFO_NETWORK_ERROR);
            }
          }
        }
        break;
      case 1:
        m_parent.m_emote.pause(true);
        irori_room_func_play_movie();
        m_parent.m_emote.pause(false);
        break;
      case 2:
        m_parent.m_emote.pause(true);
        ::util_load_script( conv_path("script/title_mode_manual.nut") );
        mode_manual();
        m_parent.m_emote.pause(false);
        break;
      case 3:
        {
          if (m_parent._exec_chara_select()) _ret = true;
        }
        break;
      }
    return _ret;
  }
}

function irori_room_func_play_movie()
{
    if (System.getSpec() == "win") return;

    ::g_menu_sound.pause_bgm(true);

//ムービー再生
    if (!::g_movie_player) ::g_movie_player = Movie();

    local MOVIE_WIDTH = 1280;
    local MOVIE_HEIGHT = 720;

        // ムービーが画面に内接するようにスケール調整
    local bounds = System.getScreenBounds();
    local scale = min(bounds.width / MOVIE_WIDTH, bounds.height / MOVIE_HEIGHT);
    ::g_movie_player.setZoom(scale);
    ::g_movie_player.setOffset(MOVIE_WIDTH / 2, MOVIE_HEIGHT / 2);
    ::g_movie_player.setCenter(MOVIE_WIDTH / 2, MOVIE_HEIGHT / 2);
    ::g_movie_player.smoothing = true;
    ::g_movie_player.visible = true;

//ムービー側でラウドネス調整されたため、ボリュームは100%
    ::g_movie_player.volume = 1.0;

        // ムービー再生開始
    ::g_movie_player.play(conv_path("movie/title_tutorial.mp4"));

//いきなり停止するとフリーズする
    wait(30);

    while (::g_movie_player.getPlaying()) {
      if (::g_input.keyPressed(KEY.A)) break;
      if (::g_input.keyPressed(KEY.B)) break;
      if (::g_input.keyPressed(KEY.X)) break;
      if (::g_input.keyPressed(KEY.Y)) break;
      if (::g_input.keyPressed(KEY.START)) break;
      wait();
    }
    ::g_movie_player.stop();
    ::g_movie_player = null;

    wait();

    ::g_menu_sound.pause_bgm(false);
  }


class RoomCharaReleaseMenu {
  m_layer = null;
  m_motion = null;
  m_control = null;
  m_parent = null;
  m_input = null;
  m_chara_release = null;

  m_cursor = null;
  m_cursor_max = null;

  constructor( _layer, _parent, _chara_release = false) {
    m_layer = _layer.weakref();
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;
//参照が残らないように弱参照にします
    m_control = ::g_emu_task.getStandaloneControl().weakref();
    m_chara_release = _chara_release;

    // モーションを作成
    m_motion = Motion(m_layer);
    m_motion.chara = "irori_chara_release";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.setVariable("button_caption", 6);

    m_cursor = 0;
    m_cursor_max = 2;

//無駄なfail safe 仕様が変わると変更の必要がでるので削除
//    if (m_control.roomGuiGetAliceOpened() == 7 && m_control.roomGuiGetJudgeMoney() >= 10000)
    if (m_control.roomGuiGetAliceOpened() == 7)
      m_cursor_max = 3;

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }

  function system_wait(_count = 1) {
    if (_count < 1) _count = 1;
    for (local i=0;i<_count;i++) {
      ::util_update_button_motion( m_motion );
      wait();
    }
  }

  function exec() {
    m_motion.setVariable("irori_chara_cursor", m_cursor);
//フラッシュ処理ができる
    m_motion.setVariable("chara_release_cursor", 0);

    m_motion.setVariable("alice_secret", m_cursor_max == 2 ? 0 : 1);

    m_motion.progress(1);

    local _table = ["chara_release_yusuke","chara_release_jb","chara_release_irori","chara_release_alice"];
    local _opend = array(4);
    for (local i=0;i<4;i++) {
      _opend[i] = m_control.roomGuiGetCharaOpened(i);
      local _motion = m_motion.getLayerMotion(_table[i]);
      if (_motion) _motion.setVariable("chara_locked",_opend[i] ? 1 : 0);
    }

    system_wait();

    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A) && _opend[m_cursor] == false) {
        m_motion.setVariable("chara_release_cursor", 1);
        ::g_menu_sound.on_decide();  // SE再生

//メニューの選択時をトロフィー開放タイミング、セーブしていないのでリセットして複数回取得可能
//初回以外の開放時トロフィー、開放するたびに取得
        if (m_chara_release) ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_IRORI_ROOM_MEMBER2");

//アリス開放トロフィー
        if (m_cursor_max == 3) ::g_emu_task.getStandaloneControl().trophy_TrophyUnlock("MEDAL_IRORI_ROOM_ALL_MEMBER");

        system_wait(3);
        _exit = true;

        local _to_new = true;
        if (m_chara_release) {
          local _menu = RoomDialogMenu( m_parent, DIALOG.GOTO_NEW_ROOM);
          local _ret = _menu.exec();
          if (_ret == DIALOG.NO) _to_new = false;
        }
        if (_to_new) {
          m_control.roomGuiSetChara(m_cursor + 1);
          m_parent.m_cursor_chara_select = m_cursor;
        }

//開放
        m_control.roomGuiSetCharaOpened(m_cursor);

//        ::g_emu_task.getStandaloneControl().playVoiceScene_roomChangeAfter();  // ボイス
//        ::g_emu_task.getStandaloneControl().playSeRoomChange(); // 新規ジングル演奏 いろりの部屋
      } else if (m_input.keyPressed(KEY.LEFT)) {
        if (m_cursor > 0) {
          m_cursor--;
          ::g_menu_sound.on_move_cursor();// SE再生
          m_motion.animateVariable("irori_chara_cursor",m_cursor,10);
          system_wait(3);
        }
      } else if (m_input.keyPressed(KEY.RIGHT)) {
        if (m_cursor < m_cursor_max) {
          m_cursor++;
          ::g_menu_sound.on_move_cursor();// SE再生
          m_motion.animateVariable("irori_chara_cursor",m_cursor,10);
          system_wait(3);
        }
      }

      system_wait();
    }
  }

}




class RoomDialogMenu {
  m_parent = null;
  m_input = null;
  m_motion = null;

  constructor(_parent, _type) {
    m_parent = _parent.weakref();
    m_input = m_parent.m_input;

    // モーションを作成
    m_motion = Motion(m_parent.m_layer_fg);
    m_motion.chara = "irori_dialog";
    m_motion.motion = "stand";
    m_motion.visible = true;
    m_motion.setVariable("irori_dialog", _type);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }


  function system_wait() {
    ::util_update_button_motion( m_motion );
    wait();
  }

  function exec() {
    system_wait();

    local _ret = DIALOG.NO;
    local _exit = false;
    while(!_exit) {
      if (m_input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_decide();  // SE再生
        _ret = DIALOG.YES;
        _exit = true;
      } else if (m_input.keyPressed(KEY.B)) {
        ::g_menu_sound.on_back();  // SE再生
        _exit = true;
      }

      system_wait();
    }

    m_motion.setVariable("irori_dialog_anime", 2);
    system_wait();

    return _ret;
  }

}


