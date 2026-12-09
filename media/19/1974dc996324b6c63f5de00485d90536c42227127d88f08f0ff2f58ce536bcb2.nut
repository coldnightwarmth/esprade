class SystemDataWorkMedal extends SystemDataValue {
};

function SystemDataWorkMedal::init(param = null)
{
  local data = this.get_current_data();
  local num = data["_00_backup_work"].len();
  for (local no = 0; no < num; no++) 
    data["_00_backup_work"][no] = 0;
  local num = data["_10_common_work"].len();
  for (local no = 0; no < num; no++) 
    data["_10_common_work"][no] = 0;
}

function SystemDataWorkMedal::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataWorkMedal::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst["_00_backup_work"], data_src["_00_backup_work"]) ) {
      while (1) {
        printf("SystemDataWorkMedal::copy_struct_value failed!\n");
      }
    }
  }
  if (filter & this.ope_bit_flag_common()) {
    if ( !BinaryUtil.CopyStructValue(data_dst["_10_common_work"], data_src["_10_common_work"]) ) {
      while (1) {
        printf("SystemDataWorkMedal::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataWorkMedal::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;
  if ( BinaryUtil.IsChangeStructValue(data_dst["_00_backup_work"], data_src["_00_backup_work"]) ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if ( BinaryUtil.IsChangeStructValue(data_dst["_10_common_work"], data_src["_10_common_work"]) ) {
    flag = flag | this.ope_bit_flag_common();
  }

  return flag;
}

function SystemDataWorkMedal::update_system(param = null) 
{
  local data = this.get_current_data();
  ::set_medal_system_backup_work_from(data["_00_backup_work"]);
  ::set_medal_system_common_work_from(data["_10_common_work"]);
}

function SystemDataWorkMedal::capture_system() 
{
  local data = this.get_current_data();
  ::get_medal_system_backup_work_to(data["_00_backup_work"]);
  ::get_medal_system_common_work_to(data["_10_common_work"]);
}
