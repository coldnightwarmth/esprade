class SystemDataSramData extends SystemDataValue {
  m_emu_sram = null;
};

// データ 初期化
function SystemDataSramData::init(param = null)
{
  local data = this.get_current_data();
  local num = ::get_game_region_num();
  this._init_sram( num );
}

function SystemDataSramData::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataSramData::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataSramData::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataSramData::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }
  return 0;
}

function SystemDataSramData::update_system(param = null) 
{
  this.update_system_current( ::g_emu_task );
}

function SystemDataSramData::capture_system(param = null) 
{
  this.capture_to_current( ::g_emu_task );
}

// --

function SystemDataSramData::update_system_current(_emu_task = null)
{
  if ( ::util_is_sram_support() && _emu_task )
    return this._get_emu_sram().apply_to_emu(_emu_task);
  else
    return true;
}

function SystemDataSramData::capture_to_current(_emu_task = null)
{
  if ( ::util_is_sram_support() && _emu_task ) {
    this._get_emu_sram().capture_from_emu(_emu_task);

    local data = this.get_current_data();
    local data_no_current = this._get_current_sram_data_no();
    this._get_emu_sram().copy_to(data[data_no_current]);
  }
}

function SystemDataSramData::is_equal_current_and_emu_task(_emu_task = null)
{
  return this._get_emu_sram().is_equal_in_emu_task(_emu_task);  // emu_taskのSramEntriesとemu_sramを比較
}

function SystemDataSramData::reset_with_emu(_emu_task = null)
{
  this._get_emu_sram().reset_with_emu(_emu_task);
}

function SystemDataSramData::erase()
{
  this._get_emu_sram().erase();
}

function SystemDataSramData::is_exist_current_data()
{
  return this._get_emu_sram().is_exist_valid_data();
}

function SystemDataSramData::load_from_struct(_struct_value)
{
  local apply = false;
  local data_no_current = this._get_current_sram_data_no();
  for (local data_no = 0; data_no < m_emu_sram.len(); data_no++) {
    if (_struct_value[data_no]["_00_sram_entries"][0]["_03_size_dec"] > 0) { // loadしたstruct内のSRAMイメージは有効なシロモノか？
      // printf("SystemDataSramData::load_from_struct: data_no=%d _08_sram_entries[0]._03_size_dec = %d\n", data_no, _struct_value[data_no]["_00_sram_entries"][0]._03_size_dec);

      // sramをsystemdataに登録
      local res = m_emu_sram[data_no].copy_from(_struct_value[data_no]); 
      // printf("SystemDataSramData::load_from_struct: data_no_current=%s data_no=%s res=%s\n", data_no_current, data_no, res);
      if (data_no_current == data_no && res) {
        apply = true;
      }
    }
    else {
      // printf("SystemDataSramData::load_from_struct: data_no=%d is invalid.\n", data_no);
      m_emu_sram[data_no].erase();
    }
  }

  return apply;
}

function SystemDataSramData::save_to_struct(_struct_value)
{
  for (local data_no = 0; data_no < m_emu_sram.len(); data_no++) {
    local res = m_emu_sram[data_no].copy_to(_struct_value[data_no]);
    if (!res) {
      printf("save_systemdata_title_get_sram() : data_no=%d Capture emulator SRAM IMAGE failed ...\n", data_no);
    }
  }
}

// 現在のタイトルのBackup用StructValueからカレントのSRAM保存用StructValueを取得する
function SystemDataSramData::get_current_struct_value_from_backup_struct_title_value(_backup_struct_title_value)
{
  local data_no_current = this._get_current_sram_data_no();
  return _backup_struct_title_value[m_field][data_no_current];
}

// ----

function SystemDataSramData::_is_sram_common() {
  local title_prof = ::get_current_title_prof();
  return ("sram_common" in title_prof.m2epi && title_prof.m2epi["sram_common"]);
}

function SystemDataSramData::_init_sram(_data_num) {
  m_emu_sram = [];
  if ( this._is_sram_common() ) {
    _data_num = 1; // ゲームバージョンに関係なく共通のSRAMを使用する場合は一個しか確保しない
  }
  for (local data_no = 0; data_no < _data_num; data_no++) {
    local emu_sram = EmuSram();
    m_emu_sram.append( emu_sram );
  }
}

function SystemDataSramData::_get_current_sram_data_no() {
  local regionTag = m_parent.get_data_setting_etc__game_regionTag(); // XXX
  local data_no = this._get_sram_data_no_from_regionTag(regionTag);
  return data_no;
}

function SystemDataSramData::_get_sram_data_no_from_regionTag(regionTag) {
  local data_no = 0;
  if ( this._is_sram_common() ) {
    // ゲームバージョンに関係なく共通のSRAMを使用する
    data_no = 0;
  }
  else {
    local title_prof = ::get_current_title_prof();
    local version_info = title_prof.m2epi.version[regionTag];
    if ("systemdata_sram_data_no" in version_info) {
      // ゲームバージョン定義に使用SRAMデータ番号があればその番号を使用
      data_no = version_info["systemdata_sram_data_no"];
    }
    else {
      // デフォルトではゲームバージョン毎に別々のSRAMを使用する
      data_no = crossconv_game_region(regionTag);
    }
  }
  return data_no;
}

function SystemDataSramData::_get_emu_sram() {
  local data_no = this._get_current_sram_data_no();
  return m_emu_sram[data_no];
}
