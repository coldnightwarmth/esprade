class SystemDataSettingGameSetting extends SystemDataValue {
};

function SystemDataSettingGameSetting::init(param = null)
{
  local data = this.get_current_data();

  data._00_secret_character = ForcedBool(false);
  data._01_quick_restart = 0;	// index
  data._02_free_play   = ForcedBool(false);
  data._03_neon   = 0;
}


function SystemDataSettingGameSetting::correct_struct_value(_struct_value) 
{
}

function SystemDataSettingGameSetting::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataSettingGame::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataSettingGameSetting::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }
  return 0;
}

function SystemDataSettingGameSetting::update_system(param = null) 
{
}

// --

function SystemDataSettingGameSetting::is_change_current(_compare_attr)
{
  return 0;
}

function SystemDataSettingGameSetting::reset_only_current(bUpdateSystem = false)
{
}

function SystemDataSettingGameSetting::update_system_current(_emu_task = null)
{
}


function SystemDataSettingGameSetting::set_secret_character(_value)
{
  local data = this.get_current_data();
  data._00_secret_character = _value;
}
function SystemDataSettingGameSetting::get_secret_character()
{
  local data = this.get_current_data();
  return data._00_secret_character;
}

function SystemDataSettingGameSetting::set_quick_restart(_value)
{
  local data = this.get_current_data();
  data._01_quick_restart = _value;
}
function SystemDataSettingGameSetting::get_quick_restart()
{
  local data = this.get_current_data();
  return data._01_quick_restart;
}

function SystemDataSettingGameSetting::set_free_play(_value)
{
  local data = this.get_current_data();
  data._02_free_play = _value;
}
function SystemDataSettingGameSetting::get_free_play()
{
  local data = this.get_current_data();
  return data._02_free_play;
}

//フィーバロン追加
function SystemDataSettingGameSetting::set_neon(_value)
{
  local data = this.get_current_data();
  data._03_neon = _value;
}
function SystemDataSettingGameSetting::get_neon()
{
  local data = this.get_current_data();
  return data._03_neon;
}
