class SystemDataWorkTrial extends SystemDataValue {
};

function SystemDataWorkTrial::init(param = null)
{
  local data = this.get_current_data();
  local num = data.len();
  for (local no = 0; no < num; no++) 
    data[no] = 0;
}

function SystemDataWorkTrial::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataWorkTrial::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataWorkTrial::copy_struct_value failed!\n");
      }
    }
  }
}

function SystemDataWorkTrial::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return SystemDataOpeBitFlag.TITLE;
  }

  return 0;
}

function SystemDataWorkTrial::update_system(param = null) 
{
  // （やること無し）
}

function SystemDataWorkTrial::set_value(_index, _value)
{
  local data = this.get_current_data();
  data[_index] = _value;
}

function SystemDataWorkTrial::get_value(_index)
{
  local data = this.get_current_data();
  return data[_index];
}

function SystemDataWorkTrial::get_size()
{
  local data = this.get_current_data();
  return data.len();
}
