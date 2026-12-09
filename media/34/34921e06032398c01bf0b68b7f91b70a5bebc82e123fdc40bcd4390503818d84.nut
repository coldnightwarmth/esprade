class SystemDataWorkHistory extends SystemDataValue {
};

function SystemDataWorkHistory::init(param = null)
{
  local data = this.get_current_data();
  local num = data["_00_data"].len();
  for (local no = 0; no < num; no++) 
    data["_00_data"][no] = 0;

  data["_01_boot_time"] = 0;
  data["_02_play_time"] = 0;

  if ("_10_score_record" in data) {
    for (local no = 0; no < data["_10_score_record"].len(); no++) data["_10_score_record"][no] = 0;
  }
}

function SystemDataWorkHistory::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataWorkHistory::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst["_00_data"], data_src["_00_data"]) ) {
      while (1) {
        printf("SystemDataWorkHistory::copy_struct_value failed!\n");
      }
    }
    data_dst["_01_boot_time"] = data_src["_01_boot_time"];
    data_dst["_02_play_time"] = data_src["_02_play_time"];

    if ("_10_score_record" in data_src) {
      if ( !BinaryUtil.CopyStructValue(data_dst["_10_score_record"], data_src["_10_score_record"]) ) {
        while (1) {
          printf("SystemDataWorkHistory::copy_struct_value failed!\n");
        }
      }
    }
  }
}

function SystemDataWorkHistory::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;
  if ( BinaryUtil.IsChangeStructValue(data_dst["_00_data"], data_src["_00_data"]) ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

/*
//起動時間を変更チェック対象から外しました
  if ( data_dst["_01_boot_time"] != data_src["_01_boot_time"] ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
*/

  if ( data_dst["_02_play_time"] != data_src["_02_play_time"] ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  if ("_10_score_record" in data_src) {
    if ( BinaryUtil.IsChangeStructValue(data_dst["_10_score_record"], data_src["_10_score_record"]) ) {
      flag = flag | SystemDataOpeBitFlag.TITLE;
    }
  }

  return flag;
}

function SystemDataWorkHistory::update_system(param = null) 
{
  local data = this.get_current_data();
}

function SystemDataWorkHistory::capture_system() 
{
  local data = this.get_current_data();
}



// データ Set/Get
function SystemDataWorkHistory::set_boot_time(boot_time) 
{
  local data = this.get_current_data();
  data._01_boot_time = boot_time;
}
function SystemDataWorkHistory::get_boot_time() 
{
  local data = this.get_current_data();
  return data._01_boot_time;
}
function SystemDataWorkHistory::increase_boot_time() 
{
  local data = this.get_current_data();
  if (data._01_boot_time < 99*60*60+59*60+59) {
    data._01_boot_time++;
//printf("increase_boot_time data = %d\n", data._01_boot_time);
  } else {
//printf("increase_boot_time counter stop\n");
  }
}
//9999時間まで計測できるようにした起動時間増加
function SystemDataWorkHistory::increase_boot_time_ex() 
{
  local data = this.get_current_data();
  if (data._01_boot_time < 9999*60*60+59*60+59) {
    data._01_boot_time++;
  }
}

function SystemDataWorkHistory::set_play_time(play_time) 
{
  local data = this.get_current_data();
  data._02_play_time = play_time;
}
function SystemDataWorkHistory::get_play_time() 
{
  local data = this.get_current_data();
  return data._02_play_time;
}
function SystemDataWorkHistory::increase_play_time() 
{
  local data = this.get_current_data();
  if (data._02_play_time < 99*60*60+59*60+59) {
    data._02_play_time++;
//printf("increase_play_time data = %d\n", data._02_play_time);
  } else {
//printf("increase_play_time counter stop\n");
  }
}
//9999時間まで計測できるようにしたプレイ時間増加
function SystemDataWorkHistory::increase_play_time_ex() 
{
  local data = this.get_current_data();
  if (data._02_play_time < 9999*60*60+59*60+59) {
    data._02_play_time++;
  } else {
  }
}

function SystemDataWorkHistory::set_data(_index,_value) 
{
  local data = this.get_current_data();
  if (_index < 0 || data["_00_data"].len() <= _index) return;
  data._00_data[_index] = _value;
}
function SystemDataWorkHistory::get_data(_index) 
{
  local data = this.get_current_data();
  if (_index < 0 || data["_00_data"].len() <= _index) return 0;
  return data._00_data[_index];
}
function SystemDataWorkHistory::increase_data(_index) 
{
  local data = this.get_current_data();
  if (_index < 0 || data["_00_data"].len() <= _index) return;
//10億でカンストにしておきます
  if (data._00_data[_index] < 999999999) {
    data._00_data[_index]++;
//printf("increase_data index = %d data = %d\n",_index, data._00_data[_index]);
  } else {
//printf("increase_data index = %d counter stop\n",_index);
  }
}
function SystemDataWorkHistory::add_data(_index,_value) 
{
  local data = this.get_current_data();
  if (_index < 0 || data["_00_data"].len() <= _index) return;
//10億でカンストにしておきます
  data._00_data[_index]+=_value;
  if (data._00_data[_index] >= 999999999) {
    data._00_data[_index] = 999999999;
  }
}

function SystemDataWorkHistory::set_score_record(_index,_value) 
{
  local data = this.get_current_data();
  if ("_10_score_record" in data) {
    if (_index < 0 || data["_10_score_record"].len() <= _index) return;
    data._10_score_record[_index] = _value;
  }
}
function SystemDataWorkHistory::get_score_record(_index) 
{
  local data = this.get_current_data();
  if ("_10_score_record" in data) {
    if (_index < 0 || data["_10_score_record"].len() <= _index) return 0;
    return data._10_score_record[_index];
  }
  return 0;
}

function _thread_func_boot_time() {
  local count = 0;
  while(1) {
    count++;
    if (count >= 60) {
      count = 0;
      ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).increase_boot_time();
    }
    wait(0);
  }
}

//9999時間まで計測できるようにしたスレッド
function _thread_func_boot_time_ex() {
  local count = 0;
  while(1) {
    count++;
    if (count >= 60) {
      count = 0;
      ::g_systemdata.get_value(SystemDataValueIndex.WORK_HISTORY).increase_boot_time_ex();
    }
    wait(0);
  }
}

