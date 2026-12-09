class EmuAttr {

  m_param     = null;
  m_attr_data = null;
  m_psb       = null;
  m_index         = null;
  m_index_default = null;

  constructor() {
    m_param     = null;
    m_attr_data = null;;

    local struct_path = conv_path(STRUCT_SETTING_GAME_IMAGE_PATH);
    m_psb = ::util_load_psb_get_by_instance( struct_path );
    m_index         = Struct( m_psb );
    m_index_default = Struct( m_psb );

    this._init();
  }

};

// ----

function EmuAttr::_init() {
  m_attr_data = [];
  if ( ::util_is_use_gamesettings() ) { 
    local path = conv_path( CONFIG_TITLE_SETTING_GAME_PATH );
    m_param = ::util_load_config(path).param;
    local layout = m_param.layout;
    local num = layout.len();
    local attr_max_num = m_index.root["_00_setting_game"]["_00_settings"].len();
    local attr_no = 0;
    for (local no = 0; no < num; no++) {
      local itemKey = layout[ no ];
      if (itemKey) {
        local item = m_param[ itemKey ];
        if (attr_no >= attr_max_num) {
          while (1)
            printf("attr_num must be < %d\n", attr_max_num);
        }
        local name = "";
        if ("attrName" in item) {
          name = item["attrName"];
          local index_default = item.subitem.index;
          m_index.root[        "_00_setting_game"]["_00_settings"][attr_no] = index_default;
          m_index_default.root["_00_setting_game"]["_00_settings"][attr_no] = index_default;
        }
        local attr = {};
        attr["itemKey"] <- itemKey;
        attr["name"]    <- name;
        m_attr_data.append(attr);
        attr_no++;
      }
    }
  }
}

function EmuAttr::is_changed(_compare_attr) {
  return BinaryUtil.IsChangeStructValue(_compare_attr.m_index.root["_00_setting_game"]["_00_settings"], m_index.root["_00_setting_game"]["_00_settings"]);
}

function EmuAttr::reset() {
  BinaryUtil.CopyStructValue(m_index.root["_00_setting_game"]["_00_settings"], m_index_default.root["_00_setting_game"]["_00_settings"]);
}

function EmuAttr::apply_to_emu(_emu) {
  local num = m_attr_data.len();
  for (local no = 0; no < num; no++) {
    local attr_name = m_attr_data[no].name;
    if (0 != attr_name.len()) {
      local value = this._get_value(no);
      _emu.setAttribute( attr_name, value );
      printf("EmuAttr::apply_to_emu(%3d): set emu attribute[%s] = %s\n", no, attr_name, value);
    }
  }
}

function EmuAttr::capture_from_emu(_emu) {
  local num = m_attr_data.len();
  for (local no = 0; no < num; no++) {
    local attr_name = m_attr_data[no].name;
    if (0 != attr_name.len()) {
      local value = _emu.getAttribute( attr_name );
      this._set_value(no, value);
      printf("EmuAttr::capture_from_emu: get emu attribute[%s] = %s\n", attr_name, value);
    }
  }
}

function EmuAttr::set_from_instance(_emu_attr) {
  BinaryUtil.CopyStructValue(m_index.root["_00_setting_game"]["_00_settings"], _emu_attr.m_index.root["_00_setting_game"]["_00_settings"]);
}

function EmuAttr::set_from_struct(_struct_setting_game) {
  BinaryUtil.CopyStructValue(m_index.root["_00_setting_game"]["_00_settings"], _struct_setting_game["_00_settings"]);
}

function EmuAttr::get_to_struct(_struct_setting_game) {
  BinaryUtil.CopyStructValue(_struct_setting_game["_00_settings"], m_index.root["_00_setting_game"]["_00_settings"]);
}

function EmuAttr::get_index(_itemKey) {
  local attr_no = this._get_attr_no(_itemKey);

  if (attr_no >= 0)
    return m_index.root["_00_setting_game"]["_00_settings"][attr_no];
  else {
    printf("no exist itemKey %s!\n", _itemKey);
    return -1;
  }
}

function EmuAttr::set_index(_itemKey, _index) {
  local attr_no = this._get_attr_no(_itemKey);

  if (attr_no >= 0) {
    m_index.root["_00_setting_game"]["_00_settings"][attr_no] = _index;
  }
  else {
    printf("no exist itemKey %s!\n", _itemKey);
  }
}

// ----

function EmuAttr::_get_value(_attr_no) {
  local itemKey       = m_attr_data[_attr_no].itemKey;
  local index         = m_index.root["_00_setting_game"]["_00_settings"][_attr_no];

  switch ( m_param[ itemKey ].subitem.types ) {
  case SettingSubItemTypes.LEVEL:
    return index;
    break;

  case SettingSubItemTypes.STRINGS:
    local index_string  = m_param[ itemKey ].subitem.form[ index ];
    if (typeof index_string == "table") 
      return index_string.value;
    else 
      return index;
    break;

  default:
    printf("emu_attr: not support type %d\n", m_param[ itemKey ].subitem.types);
    break;
  }
}

function EmuAttr::_set_value(_attr_no, _value) {
  local itemKey = m_attr_data[_attr_no].itemKey;
  switch ( m_param[ itemKey ].subitem.types ) {
  case SettingSubItemTypes.LEVEL:
    m_index.root["_00_setting_game"]["_00_settings"][_attr_no] = _value;
    break;

  case SettingSubItemTypes.STRINGS:
    local index_string  = m_param[ itemKey ].subitem.form[0];
    if (typeof index_string == "table") {
      for (local no = 0; no < m_param[ itemKey ].subitem.form.len(); no++) {
        local index_string  = m_param[ itemKey ].subitem.form[no];
        if (index_string.value == _value) {
          m_index.root["_00_setting_game"]["_00_settings"][_attr_no] = no;
          break;
        }
      }
    }
    else {
      m_index.root["_00_setting_game"]["_00_settings"][_attr_no] = _value;
    }
    break;

  default:
    printf("emu_attr: not support type %d\n", m_param[ itemKey ].subitem.types);
    break;
  }
}

function EmuAttr::_get_attr_no(_itemKey) {
  local ret_attr_no = -1;
  local num = m_attr_data.len();
  for (local attr_no = 0; attr_no < num; attr_no++) {
    local itemKey = m_attr_data[attr_no].itemKey;
    if ( itemKey == _itemKey ){
      ret_attr_no = attr_no;
      break;
    }
  }

  return ret_attr_no;
}
