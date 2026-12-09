function pause_dump(_session)
{
  if (null == ::g_debug_menu_dump) {
    ::g_debug_menu_dump = MenuDumpView();
    ::g_debug_menu_dump.init();
  }

  ::g_debug_menu_dump.mainloop();

  return false;
}

// ----

class MenuDumpView {
  m_itemKey    = 0;
  m_menu_frame = 0;
  m_mode       = 0;
  m_offset     = 0;

  function init() {
    local path = conv_path("system/config/_test_pause_dump.psb");
    local rsc = Resource();
    rsc.load(path);
    while (rsc.loading)
      wait(0);
	
    // 定義jsonのparamから、書き換え可能なコピーを生成する
    local param = copy_PSBValue(rsc.find(path).root.param);
    local end_offset =  ::g_emu_task.getRamSize() - 1;
    param.EndAddress.subitem.index     = end_offset;
    param.EndAddress.subitem.form[1]   = end_offset;
    param.StartAddress.subitem.form[1] = end_offset;
    param.EditAddress.subitem.form[1]  = end_offset;
    m_menu_frame = SettingMenuFrame();
    m_menu_frame.init(m_itemKey, param);
  }

  function mainloop() {
    this._open();

    local loop_exit = false;
    local input     = ::g_input;
    while (!loop_exit) {
      if (input.keyPressed(KEY.B) || input.keyPressed(KEY.SELECT)) {
        // 終了
        loop_exit = true;
      }
      else if (m_menu_frame.poll()) {
        // なんか変化あり
        if (m_itemKey == m_menu_frame.get_current_itemKey()) {
          // 決定ボタンが押された
          switch (m_itemKey) {
          case "Mode":
            m_mode = m_menu_frame.get_subitem_work(m_itemKey).index;
            m_menu_frame.update_itemstate("WriteValue1", m_mode == 0 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
            m_menu_frame.update_itemstate("WriteValue2", m_mode <= 1 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
            m_menu_frame.update_itemstate("WriteValue3", m_mode <= 1 ? MenuItemStatus.GRAYOUT : MenuItemStatus.ENABLE);
            this._update_edit_value();
            break;

          case "EditAddress":
            m_offset = m_menu_frame.get_subitem_work(m_itemKey).index;
            this._update_edit_value();
            break;

          case "WriteValue0":
          case "WriteValue1":
          case "WriteValue2":
          case "WriteValue3":
            if (input.keyPressed(KEY.A)) {
              local value = [];
              value.append(m_menu_frame.get_subitem_work("WriteValue0").index);
              value.append(m_menu_frame.get_subitem_work("WriteValue1").index);
              value.append(m_menu_frame.get_subitem_work("WriteValue2").index);
              value.append(m_menu_frame.get_subitem_work("WriteValue3").index);
              this._write_value(value);
              this._update_edit_value();
              loop_exit = true;
            }
            break;

          case "ReadPatchFromFile":
            ::g_emu_task.readRamPatchFromFile("dump_patch.txt");
            break;

          case "Dump":
            this._dump_memory();
            break;
          }
        }
        else {
          m_itemKey = m_menu_frame.get_current_itemKey();  // メニューアイテム変更
        }
      }

      // 1フレーム休む
      wait(0);
    }
    
    this._close();
  }

  function _open() {
    m_menu_frame.open();
    m_itemKey = m_menu_frame.get_current_itemKey();
    this._update_edit_value();
  }

  function _close() {
    m_menu_frame.close();
  }

  function _write_value(_value) {
    switch (m_mode) {
    case 0:
      ::g_emu_task.setRamValue(8, m_offset, _value[0]);
      break;

    case 1:
      ::g_emu_task.setRamValue(16, m_offset, _value[0] | (_value[1] << 8));
      break;

    case 2:
      ::g_emu_task.setRamValue(32, m_offset, _value[0] | (_value[1] << 8) | (_value[2] << 16) | (_value[3] << 24));
      break;
    }
  }

  function _read_value(_offset) {
    local value = 0;
    switch (m_mode) {
    case 0:
      value = ::g_emu_task.getRamValue(8, _offset);
      break;

    case 1:
      value = ::g_emu_task.getRamValue(16, _offset);
      break;

    case 2:
      value = ::g_emu_task.getRamValue(32, _offset);
      break;
    }
    return value;
  }

  function _update_edit_value() {
    local value = this._read_value(m_offset);
    m_menu_frame.get_subitem_work("EditAddressValue").index = value;
    m_menu_frame.get_subitem_work("EditAddressValue").update(m_menu_frame);
    for (local no = 0; no < 4; no++) {
      local key = format("WriteValue%d", no);
      m_menu_frame.get_subitem_work( key ).index = value & 0xff;
      m_menu_frame.get_subitem_work( key ).update(m_menu_frame);
      value = value >> 8;
    }
  }

  function _dump_memory() {
    local start_address = m_menu_frame.get_subitem_work("StartAddress").index;
    local end_address   = m_menu_frame.get_subitem_work("EndAddress").index;
    local add           = 1 << m_mode;

    local all_string = "";
    local num = 0;
    local print_end = false;
    const num_par_line = 8;
    local print_num_max = num_par_line*9;
    for (local no = start_address; no <= end_address; no += add) {
      local value = this._read_value(no);
      local put_string  = "";
      if (0 == (num % num_par_line) ) {
        put_string = format("0x%06X: ", no);
      }
      switch (m_mode) {
      case 0: put_string += format("0x%02X ", value); break;
      case 1: put_string += format("0x%04X ", value); break;
      case 2: put_string += format("0x%08X ", value); break;
      }
      num += add;
      if ( 0 == (num % num_par_line) ) {
        put_string += "\n";
      }

      print(put_string);
      if (num <= print_num_max) {
        all_string += put_string;
        if (num >= print_num_max && !print_end) {
          all_string += "... ";
          print_end = true;
        }
      }
    }
    print("\n");
    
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

};

