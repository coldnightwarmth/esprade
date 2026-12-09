class SystemDataSettingGadget extends SystemDataValue {
};

function SystemDataSettingGadget::init(param = null)
{
  local data = this.get_current_data();

  // ガジェットを使うか
  data._00_trigger = ForcedBool(true);	// ON

  // プリセット
  data._01_preset = 0;	// index

  // カスタム（現状未使用）
  data._02_custom = 0;	// ひとまず０固定

//  foreach (v in data._10_details) v = ForcedBool(true);

  for (local i = 0;i<64;i++) data._10_details[i] = ForcedBool(true);

}


function SystemDataSettingGadget::correct_struct_value(_struct_value) 
{
}

function SystemDataSettingGadget::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataSettingGame::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataSettingGadget::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }
  return 0;
}

function SystemDataSettingGadget::update_system(param = null) 
{
}

// --

function SystemDataSettingGadget::is_change_current(_compare_attr)
{
  return 0;
}

function SystemDataSettingGadget::reset_only_current(bUpdateSystem = false)
{
}

function SystemDataSettingGadget::update_system_current(_emu_task = null)
{
}


function SystemDataSettingGadget::set_detail( _index,_value)
{
  local data = this.get_current_data();
  data._10_details[_index] = _value; 
}

function SystemDataSettingGadget::get_detail(_index)
{
  local data = this.get_current_data();
  return data._10_details[_index];
}

function SystemDataSettingGadget::set_trigger(_value)
{
  local data = this.get_current_data();
  // ガジェットを使うか
  data._00_trigger = _value;
}
function SystemDataSettingGadget::get_trigger()
{
  local data = this.get_current_data();

  // ガジェットを使うか
  return data._00_trigger;
}

function SystemDataSettingGadget::set_preset(_value)
{
  local data = this.get_current_data();
  // プリセット
  data._01_preset = _value;
}
function SystemDataSettingGadget::get_preset()
{
  local data = this.get_current_data();

  // プリセット
  return data._01_preset;
}


function SystemDataSettingGadget::set_from_struct(_struct_value)
{
}

function SystemDataSettingGadget::get_to_struct(_struct_value)
{
}

function SystemDataSettingGadget::get_current_to(_struct_value_one)
{
}

function SystemDataSettingGadget::set_current_from(_struct_value_one)
{
}
