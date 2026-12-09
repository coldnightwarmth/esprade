class SystemDataSettingGame extends SystemDataValue {
  m_emu_attr = null;
};

// データ 初期化
function SystemDataSettingGame::init(param = null)
{
  local data = this.get_current_data();
  local num = ::get_game_region_num();
  this._init_attr( num );

  for (local data_no = 0; data_no < m_emu_attr.len(); data_no++) {
    this._init_one(data_no);
  }
}

function SystemDataSettingGame::_init_one(_data_no)
{
  local data = this.get_current_data();

  m_emu_attr[_data_no].reset();
  m_emu_attr[_data_no].get_to_struct( data[_data_no] );


//カスタムのもとになったゲームモード
  data[_data_no]._92_custom_base_setting = 0;//現状アーケードとなってはいる

  for (local i = 0; i < SETTING_GAME_CUSTOM_BASE_SETTING_MAX; i++)
    data[_data_no]._95_custom_settings[i] = 0;

  if (g_system_data_setting_game_custom_base_setting_default != null)
    for (local i = 0; i < g_system_data_setting_game_custom_base_setting_default.len(); i++)
      data[_data_no]._95_custom_settings[i] = g_system_data_setting_game_custom_base_setting_default[i];

  data[_data_no][SETTING_DATAKEY_PRESET_TYPE] = SettingPresetType.DEFAULT;
}

function SystemDataSettingGame::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataSettingGame::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataSettingGame::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataSettingGame::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }
  return 0;
}

function SystemDataSettingGame::update_system(param = null) 
{
  this.update_system_current(::g_emu_task); // ゲーム設定をsystemdataから反映
}

function SystemDataSettingGame::rollback(_is_update_system = false)
{
  SystemDataValue.rollback(_is_update_system);

  local data = this.get_current_data();
  for (local data_no = 0; data_no < m_emu_attr.len(); data_no++) {
    m_emu_attr[data_no].set_from_struct( data[data_no] );
  }
}

// --

function SystemDataSettingGame::is_change_current(_compare_attr)
{
  return this._get_emu_attr().is_changed(_compare_attr);
}

function SystemDataSettingGame::reset_only_current(bUpdateSystem = false)
{
  local data_no = this._get_current_attr_data_no();
  this._init_one(data_no);
}

function SystemDataSettingGame::update_system_current(_emu_task = null)
{
  if ( ::util_is_use_gamesettings() && _emu_task ) {
    this._get_emu_attr().apply_to_emu(_emu_task);
  }
}

function SystemDataSettingGame::set_index(_itemKey, _index)
{
  this._get_emu_attr().set_index(_itemKey, _index);

  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  this._get_emu_attr().get_to_struct( data[data_no] );
}
function SystemDataSettingGame::get_index(_itemKey)
{
  return this._get_emu_attr().get_index(_itemKey);
}

function SystemDataSettingGame::set_custom_base_setting(_index)
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  data[data_no]["_92_custom_base_setting"] = _index;
}
function SystemDataSettingGame::get_custom_base_setting()
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  return data[data_no]["_92_custom_base_setting"];
}

function SystemDataSettingGame::set_custom_setting(_index,_v)
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  data[data_no]["_95_custom_settings"][_index] = _v;
}
function SystemDataSettingGame::get_custom_setting(_index)
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  return data[data_no]["_95_custom_settings"][_index];
}

function SystemDataSettingGame::set_preset_type(_index)
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  data[data_no][SETTING_DATAKEY_PRESET_TYPE] = _index;
}
function SystemDataSettingGame::get_preset_type()
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  return data[data_no][SETTING_DATAKEY_PRESET_TYPE];
}

function SystemDataSettingGame::set_from_struct(_struct_value)
{
  local data = this.get_current_data();
  for (local data_no = 0; data_no < m_emu_attr.len(); data_no++) {
    m_emu_attr[data_no].set_from_struct( _struct_value[data_no] );
    m_emu_attr[data_no].get_to_struct( data[data_no] );
  }
}
function SystemDataSettingGame::get_to_struct(_struct_value)
{
  for (local data_no = 0; data_no < m_emu_attr.len(); data_no++) {
    m_emu_attr[data_no].get_to_struct(_struct_value[data_no]);
  }
}

function SystemDataSettingGame::get_current_to(_struct_value_one)
{
  this._get_emu_attr().get_to_struct(_struct_value_one);
}

function SystemDataSettingGame::set_current_from(_struct_value_one)
{
  local data = this.get_current_data();
  local data_no = this._get_current_attr_data_no();
  this._get_emu_attr().set_from_struct( _struct_value_one );
  this._get_emu_attr().get_to_struct( data[data_no] )
}

// ----

function SystemDataSettingGame::_is_attr_each() {
  local title_prof = ::get_current_title_prof();
  return ("attr_each" in title_prof.m2epi && title_prof.m2epi["attr_each"]); // ゲームバージョン毎に別々のゲーム設定を使用する
}

function SystemDataSettingGame::_init_attr(_data_num) {
  m_emu_attr = [];
  if ( !this._is_attr_each() ) {
    _data_num = 1; // ゲームバージョンに関係なく共通のゲーム設定を使用する場合は一個しか確保しない
  }
  for (local data_no = 0; data_no < _data_num; data_no++) {
    local emu_attr = EmuAttr();
    m_emu_attr.append( emu_attr );
  }
}

function SystemDataSettingGame::_get_current_attr_data_no() {
  local regionTag = m_parent.get_data_setting_etc__game_regionTag(); // XXX
  local data_no = this._get_attr_data_no_from_regionTag(regionTag);
  return data_no;
}

function SystemDataSettingGame::_get_attr_data_no_from_regionTag(regionTag) {
  local data_no = 0;
  if ( this._is_attr_each() ) {
    // ゲームバージョン毎に別々のゲーム設定を使用する
    data_no = ::crossconv_game_region(regionTag);
  }
  else {
    // デフォルトではゲームバージョンに関係なく共通のゲーム設定を使用する
    data_no = 0;
  }
  return data_no;
}

function SystemDataSettingGame::_get_emu_attr() {
  local data_no = this._get_current_attr_data_no();
  return m_emu_attr[data_no];
}

//systemdataの初期化前には各パラメータを読んでおく必要があります
g_system_data_setting_game_setting_num <- null;
g_system_data_setting_game_custom_base_setting_default <- null;

function system_data_setting_game_init()
{
  g_system_data_setting_game_custom_base_setting_default = [];

  if ( ::util_is_use_gamesettings() ) { 
    local path = conv_path( CONFIG_TITLE_SETTING_GAME_MENU_PATH );
    local _param = ::util_load_config(path).param;

//ARCADEの設定default_setting[0]をカスタムのデフォルトとして使います
    if ("custom_base_setting_default_is_arcade" in _param && _param.custom_base_setting_default_is_arcade ) {
      foreach (id in _param.layout) if ("default_setting" in _param[id]) {
        g_system_data_setting_game_custom_base_setting_default.append(_param[id].default_setting[0])
      }
    } else if ("custom_base_setting_default" in _param) {
      g_system_data_setting_game_custom_base_setting_default = _param.custom_base_setting_default;
    }
  }

  g_system_data_setting_game_setting_num = g_system_data_setting_game_custom_base_setting_default.len();
}

function system_data_setting_game_setting_num()
{
  return g_system_data_setting_game_setting_num;
}
