//----------------------------------------------------------------------
// pasue（par）
//----------------------------------------------------------------------

function pause_par(_session)
{
  local itemKey = 0;
  if (null != ::g_debug_menu_par && null != ::g_debug_menu_par.m_itemKey) {
    itemKey = ::g_debug_menu_par.m_itemKey;
  }
  if (null == ::g_debug_menu_par) {
    local path = conv_path("system/config/_test_pause_par.psb");
    // 必要なリソースをロード
    local rsc = Resource();
    rsc.load(path);
    while (rsc.loading)
      wait(0);
	
    // 定義jsonのparamから、書き換え可能なコピーを生成する
    local param = copy_PSBValue(rsc.find(path).root.param);

    printf("MenuPar generated\n");
    ::g_debug_menu_par            = MenuPar();
    ::g_debug_menu_par_menu_frame = SettingMenuFrame();
    local end_offset = ::g_debug_menu_par.get_ram_size() - 1;
    param.EndAddress.subitem.index     = end_offset;
    param.EndAddress.subitem.form[1]   = end_offset;
    param.StartAddress.subitem.form[1] = end_offset;
    ::g_debug_menu_par_menu_frame.init(itemKey, param);
  }
  // メニューフレームを生成
  local menu_frame = ::g_debug_menu_par_menu_frame;
  menu_frame.open(); // 開く
  itemKey = menu_frame.get_current_itemKey();

  local loop_exit = false;
  local input     = ::g_input;
  while (!loop_exit) {
    if (input.keyPressed(KEY.B) || input.keyPressed(KEY.SELECT)) {
      // 終了
      loop_exit = true;
    }
    else if (menu_frame.poll()) {
      // なんか変化あり
      if (itemKey == menu_frame.get_current_itemKey()) {
        ::g_debug_menu_par.m_itemKey = itemKey;
        // 決定ボタンが押された
        loop_exit = true;
        switch (itemKey) {
        case "Mode":
          local mode = menu_frame.get_subitem_work(itemKey).index;
          ::g_debug_menu_par.SetMode(mode);
          menu_frame.update_itemstate("Endian",      mode == 0 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
          menu_frame.update_itemstate("EqualValue1", mode == 0 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
          menu_frame.update_itemstate("EqualValue2", mode <= 1 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
          menu_frame.update_itemstate("EqualValue3", mode <= 1 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
          loop_exit = false;
          break;

        case "Endian":
          ::g_debug_menu_par.SetLittleEndian(menu_frame.get_subitem_work(itemKey).index);
          loop_exit = false;
          break;

        case "Initialize":
        case "Store":
        case "Unchanged":
        case "Changed":
          ::g_debug_menu_par[itemKey]();
          break;

        case "Increased":
        case "Decreased":
          if (input.keyPressed(KEY.A)) {
            local value = menu_frame.get_subitem_work(itemKey).index;
            ::g_debug_menu_par[itemKey](value);
          }
          else {
            loop_exit = false;
          }
          break;

        case "About":
          if (input.keyPressed(KEY.A)) {
            local subitem_index = menu_frame.get_subitem_work(itemKey).index;
            local subitem_value = menu_frame.get_subitem_param(itemKey).form[subitem_index];
            ::g_debug_menu_par[itemKey](subitem_value.tofloat());
          }
          else {
            loop_exit = false;
          }
          break;

        case "EqualValue0":
        case "EqualValue1":
        case "EqualValue2":
        case "EqualValue3":
          if (input.keyPressed(KEY.A)) {
            local value = [];
            value.append(menu_frame.get_subitem_work("EqualValue0").index);
            value.append(menu_frame.get_subitem_work("EqualValue1").index);
            value.append(menu_frame.get_subitem_work("EqualValue2").index);
            value.append(menu_frame.get_subitem_work("EqualValue3").index);
            ::g_debug_menu_par.EqualValue(value);
          }
          else {
            loop_exit = false;
          }
          break;

        case "Cheat0":
        case "Cheat1":
          local enable = menu_frame.get_subitem_work(itemKey).index;
          ::g_debug_menu_par.SetCheatEnable((itemKey.slice(5,6)).tointeger(), enable);
          menu_frame.update_itemstate(itemKey + "Address", enable ? MenuItemStatus.ENABLE : MenuItemStatus.GRAYOUT);
          menu_frame.update_itemstate(itemKey + "Value",   enable ? MenuItemStatus.ENABLE : MenuItemStatus.GRAYOUT);
          loop_exit = false;
          break;

        case "Cheat0Address":
        case "Cheat1Address":
          local address = menu_frame.get_subitem_work(itemKey).index;
          ::g_debug_menu_par.SetCheatAddress( (itemKey.slice(5,6)).tointeger(), address );
          loop_exit = false;
          break;

        case "Cheat0Value":
        case "Cheat1Value":
          local value = menu_frame.get_subitem_work(itemKey).index;
          ::g_debug_menu_par.SetCheatValue( (itemKey.slice(5,6)).tointeger(), value );
          loop_exit = false;
          break;

        case "StartAddress":
        case "EndAddress":
          local address = menu_frame.get_subitem_work(itemKey).index;
          ::g_debug_menu_par["Set" + itemKey]( address );
          loop_exit = false;
          break;

        default:
          loop_exit = false;
          break;
        }
      }
      else {
        itemKey = menu_frame.get_current_itemKey();  // メニューアイテム変更
      }
    }

    // 1フレーム休む
    wait(0);
  }

  menu_frame.close(); // 閉じる

  // ゲーム終了かを返す
  return false;
}

// ----

class MenuPar {
  static m_cheat_num = 2;

  m_ram_size      = 0;
  m_ram_buffer    = null;
  m_work_buffer   = null;
  m_itemKey       = null;
  m_little_endian = 0;
  m_add           = 1 << 0;
  m_bit_width     = 8;
  m_cheat_table   = null;
  m_start_address = null;
  m_end_address   = null;

  constructor() {
    m_ram_size    = this.get_ram_size();
    m_ram_buffer  = [];
    m_work_buffer = [];
    for (local no = 0; no < m_ram_size; no++) {
      m_ram_buffer.append(0);
      m_work_buffer.append(0);
    }
    m_cheat_table = [];
    for (local no = 0; no < m_cheat_num; no++) {
      local table = {enable = false address = 0 value = 0};
      m_cheat_table.append(table);
    }
    m_start_address = 0;
    m_end_address   = m_ram_size - 1;
  }

  function Poll() {
    for (local no = 0; no < m_cheat_num; no++) {
      if ( m_cheat_table[no].enable ) {
        this._set_ram(8, m_cheat_table[no].address, m_cheat_table[no].value);
      }
    }
  }

  function SetMode(_shift) {
    m_add         = 1 << _shift;
    m_bit_width   = 8 * m_add;
  }

  function SetLittleMode(_littleEndian) {
    m_little_endian = _littleEndian;
  }

  function Initialize() {
    for (local no = 0; no < m_ram_size; no += m_add) {
      m_work_buffer[no] = 0;
    }
    this.Store();
  }

  function Store() {
    for (local no = 0; no < m_ram_size; no += m_add) {
      m_ram_buffer[no] = this._get_ram(no);
    }
  }

  function EqualValue(_value) {
    local value = this._calc_value(_value);
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!(m_work_buffer[no]) && !(value == this._get_ram(no)) ) {
        m_work_buffer[no] = true;
      }
    }
    this._show();
    this.Store();
  }

  function Unchanged() {
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!(m_work_buffer[no]) && !(m_ram_buffer[no] == this._get_ram(no)) ) {
        m_work_buffer[no] = true;
      }
    }
    this._show();
    this.Store();
  }

  function Changed() {
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!(m_work_buffer[no]) && !(m_ram_buffer[no] != this._get_ram(no)) ) {
        m_work_buffer[no] = true;
      }
    }
    this._show();
    this.Store();
  }

  function Increased(_value) {
    printf("_value=%s\n", _value);
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!(m_work_buffer[no]) && !(
                                    (0 == _value && m_ram_buffer[no]           < this._get_ram(no)) ||
                                    (0 != _value && m_ram_buffer[no] + _value == this._get_ram(no))
                                    ) ) {
        m_work_buffer[no] = true;
      }
    }
    this._show();
    this.Store();
  }

  function Decreased(_value) {
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!(m_work_buffer[no]) && !(
                                    (0 == _value && m_ram_buffer[no]           > this._get_ram(no)) ||
                                    (0 != _value && m_ram_buffer[no] - _value == this._get_ram(no))
                                    ) ) {
        m_work_buffer[no] = true;
      }
    }
    this._show();
    this.Store();
  }

  function About(_rate) {
    for (local no = 0; no < m_ram_size; no += m_add) {
      if (!m_work_buffer[no]) {
        local val_work    = m_ram_buffer[no];
        local val_current = this._get_ram(no);
        if ( val_work == 0 || !(val_work*_rate*0.8 <= val_current && val_current <= val_work*_rate/0.8) ) {
          m_work_buffer[no] = true;
        }
      }
    }
    this._show();
    this.Store();
  }

  function SetCheatEnable(_no, _enable) {
    m_cheat_table[_no].enable = _enable;
  }

  function SetCheatAddress(_no, _address) {
    m_cheat_table[_no].address = _address;
  }

  function SetCheatValue(_no, _value) {
    m_cheat_table[_no].value = _value;
  }

  function SetStartAddress(_address) {
    m_start_address = _address;
  }

  function SetEndAddress(_address) {
    m_end_address = _address;
  }

  function _show() {
    local num = 0;
    local all_string = "";
    for (local no = m_start_address; no <= m_end_address; no += m_add) {
      if ( !m_work_buffer[no] ) {
        local val_work    = m_ram_buffer[no];
        local val_current = this._get_ram(no);
        local put_string  = "";
        switch (m_bit_width) {
        case  8: put_string = format("0x%06X: 0x%02X -> 0x%02X\n", no, val_work, val_current); break;
        case 16: put_string = format("0x%06X: 0x%04X -> 0x%04X\n", no, val_work, val_current); break;
        case 32: put_string = format("0x%06X: 0x%08X -> 0x%08X\n", no, val_work, val_current); break;
        }
        print(put_string);
        num++;
        const print_num_max = 9;
        if (num <= print_num_max) {
          all_string += put_string;
          if (num == print_num_max) {
            all_string += "... ";
          }
        }
      }
    }
    local put_string = format("num=%d\n", num);
    print(put_string);
    all_string += put_string;
    
    local dialog = NoticeDialog();
    dialog.init();
    dialog.open_by_string(all_string, null);
	while (true) {
      if (::g_input.keyPressed(KEY.A|KEY.B))
        break;
      wait(0);
	}
    dialog.close();
  }

  function _calc_value(_value) {
    local value = 0;
    switch (m_bit_width) {
    case 32:
      value = value | (_value[2] << 16) | (_value[3] << 24);
    case 16:
      value = value | (_value[1] << 8);
    case 8:
      value = value | _value[0];
      break;
    }
    return value;
  }

  function get_ram_size() {
    return ::g_emu_task.getRamSize();
  }

  function _get_ram(_offset) {
    return ::g_emu_task.getRamValue(m_bit_width, _offset);
  }

  function _set_ram(_bit_width, _offset, _value) {
    return ::g_emu_task.setRamValue(_bit_width, _offset, _value);
  }
};
