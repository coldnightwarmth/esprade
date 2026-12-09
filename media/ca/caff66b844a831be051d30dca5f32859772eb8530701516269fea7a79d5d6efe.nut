class SystemDataSettingSystemSetting extends SystemDataValue {
};

function SystemDataSettingSystemSetting::init(param = null)
{
  local data = this.get_current_data();

  data._00_ranking_auto = ForcedBool(false);
  data._01_replay_auto   = ForcedBool(true);//リプレイ自動記録をデフォルトONにします

  local _title_prof = ::get_current_title_prof();
  if ("use_setting_play_side" in _title_prof && _title_prof.use_setting_play_side) {
    data._02_play_side = ForcedBool(false);
  }
}


function SystemDataSettingSystemSetting::correct_struct_value(_struct_value) 
{
}

function SystemDataSettingSystemSetting::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataSettingGame::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataSettingSystemSetting::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }
  return 0;
}

function SystemDataSettingSystemSetting::update_system(param = null) 
{
}

// --

function SystemDataSettingSystemSetting::is_change_current(_compare_attr)
{
  return 0;
}

function SystemDataSettingSystemSetting::reset_only_current(bUpdateSystem = false)
{
}

function SystemDataSettingSystemSetting::update_system_current(_emu_task = null)
{
}


function SystemDataSettingSystemSetting::set_ranking_auto( _value)
{
  local data = this.get_current_data();
  data._00_ranking_auto = _value; 
}

function SystemDataSettingSystemSetting::get_ranking_auto()
{
  local data = this.get_current_data();
  return data._00_ranking_auto;
}

function SystemDataSettingSystemSetting::set_replay_auto(_value)
{
  local data = this.get_current_data();
  data._01_replay_auto = _value;
}
function SystemDataSettingSystemSetting::get_replay_auto()
{
  local data = this.get_current_data();
  return data._01_replay_auto;
}

function SystemDataSettingSystemSetting::set_play_side( _value)
{
  local _title_prof = ::get_current_title_prof();
  if ("use_setting_play_side" in _title_prof && _title_prof.use_setting_play_side) {
    local data = this.get_current_data();
    data._02_play_side = _value;
  }
}

function SystemDataSettingSystemSetting::get_play_side()
{
  local _title_prof = ::get_current_title_prof();
  if ("use_setting_play_side" in _title_prof && _title_prof.use_setting_play_side) {
    local data = this.get_current_data();
    return data._02_play_side;
  }
  return 0;
}

