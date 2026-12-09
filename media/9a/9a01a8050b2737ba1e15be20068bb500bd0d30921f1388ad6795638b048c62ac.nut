class SystemDataBackupFlags extends SystemDataValue {
};


// データ 初期化 （動作フラグ）
function SystemDataBackupFlags::init(param = null)
{
  local data = this.get_current_data();

  // 最後に遊んだゲームモード
  data._00_last_play_mode = GameMode.ARCADE;	// index

  // 最後に遊んだタイトル
  data._01_last_dev_id = ::get_package_boot_title_dev_id();	// index

  data._02_last_file_id_state  = 0;
  data._03_last_file_id_replay = 0;
  data._04_title_bit_flag      = 0;

  for (local i=0;i<BackupSegmentNum.EMU_STATE;i++) {
    data._50_state_save[i]._00_clock = 0;
    data._50_state_save[i]._10_round = 0;
    data._50_state_save[i]._20_type = 0;
    data._50_state_save[i]._30_score = 0;
  }

}

// データ 補正 （動作フラグ）
function SystemDataBackupFlags::correct_struct_value(_struct_value) 
{
  local data = _struct_value;

  // 最後に遊んだゲームモード
  if (CheckIndex(data._00_last_play_mode) == false) {
    data._00_last_play_mode = ForcedIndex(data._00_last_play_mode);
  }
  if (data._00_last_play_mode > LastPlayMode.ENUM_MAX_NUM) 
    data._00_last_play_mode = LastPlayMode.ENUM_MAX_NUM;

  // 最後に遊んだタイトル
  if (CheckIndex(data._01_last_dev_id) == false)  {
    data._01_last_dev_id = ForcedIndex(data._01_last_dev_id);
  }

  local max_num = ::get_backup_segment_num(BackupSegmentTypes.EMU_STATE)
  if ( null != max_num && max_num <= data._02_last_file_id_state) {
    data._02_last_file_id_state = 0;
  }
  local max_num = ::get_backup_segment_num(BackupSegmentTypes.EMU_REPLAY1)
  if ( null != max_num && max_num <= data._03_last_file_id_replay) {
    data._03_last_file_id_replay = 0;
  }
  if (CheckIndex(data._04_title_bit_flag) == false) {
    data._04_title_bit_flag = ForcedIndex(data._04_title_bit_flag);
  }


/*
  for (local i=0;i<BackupSegmentNum.EMU_STATE;i++) {
    data._50_state_save[i]._00_clock = 0;
    data._50_state_save[i]._10_round = 0;
    data._50_state_save[i]._20_type = 0;
    data._50_state_save[i]._30_score = 0;
  }
*/
}

// データ コピー （動作フラグ）
function SystemDataBackupFlags::copy_struct_value(data_dst, data_src, filter)
{
  // 最後に遊んだゲームモード
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._00_last_play_mode = data_src._00_last_play_mode;
  }

  // 最後に遊んだタイトル
  if (filter & this.ope_bit_flag_common()) {
    data_dst._01_last_dev_id = data_src._01_last_dev_id;
  }

  // 最後に保存した位置
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._02_last_file_id_state  = data_src._02_last_file_id_state;
    data_dst._03_last_file_id_replay = data_src._03_last_file_id_replay;
  }
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._04_title_bit_flag = data_src._04_title_bit_flag;
  }


  if (filter & SystemDataOpeBitFlag.TITLE) {
    for (local i=0;i<BackupSegmentNum.EMU_STATE;i++) {
      data_dst._50_state_save[i]._00_clock = data_src._50_state_save[i]._00_clock;
      data_dst._50_state_save[i]._10_round = data_src._50_state_save[i]._10_round;
      data_dst._50_state_save[i]._20_type  = data_src._50_state_save[i]._20_type;
      data_dst._50_state_save[i]._30_score = data_src._50_state_save[i]._30_score;
    }
  }
}

// データ 変更チェック （動作フラグ）
function SystemDataBackupFlags::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // 最後に遊んだゲームモード
  if (data_dst._00_last_play_mode != data_src._00_last_play_mode) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // 最後に遊んだタイトル
  if (data_dst._01_last_dev_id != data_src._01_last_dev_id) {
    flag = flag | this.ope_bit_flag_common();
  }

  // 最後に保存した位置
  if (data_dst._02_last_file_id_state != data_src._02_last_file_id_state) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._03_last_file_id_replay != data_src._03_last_file_id_replay) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  if (data_dst._04_title_bit_flag != data_src._04_title_bit_flag) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  for (local i=0;i<BackupSegmentNum.EMU_STATE;i++) {
    if (data_dst._50_state_save[i]._00_clock != data_src._50_state_save[i]._00_clock ||
        data_dst._50_state_save[i]._10_round != data_src._50_state_save[i]._10_round ||
        data_dst._50_state_save[i]._20_type  != data_src._50_state_save[i]._20_type ||
        data_dst._50_state_save[i]._30_score != data_src._50_state_save[i]._30_score)
      flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  return flag;
}

// システムに反映 （動作フラグ）
function SystemDataBackupFlags::update_system(param = null) 
{
  // （やること無し）
}


// データ Set/Get （動作フラグ）
function SystemDataBackupFlags::set_last_play_mode(last_play_mode) 
{
  if ( ::util_is_exist_title_screen() )
    return; // タイトル画面ありのタイトルではQuickStartは無効で保存する意味がない

  local data = this.get_current_data();
  // 最後に遊んだゲームモード
  data._00_last_play_mode = last_play_mode;
}
function SystemDataBackupFlags::get_last_play_mode() 
{
  local data = this.get_current_data();
  // 最後に遊んだゲームモード
  return data._00_last_play_mode;
}

function SystemDataBackupFlags::set_last_dev_id(last_dev_id) 
{
  local data = this.get_current_data();
  // 最後に遊んだタイトル
  data._01_last_dev_id = last_dev_id;
}
function SystemDataBackupFlags::get_last_dev_id() 
{
  local data = this.get_current_data();
  // 最後に遊んだタイトル
  return data._01_last_dev_id;
}

function SystemDataBackupFlags::set_last_file_id_state(_file_id) 
{
  local data = this.get_current_data();
  data._02_last_file_id_state = _file_id;
}
function SystemDataBackupFlags::get_last_file_id_state() 
{
  local data = this.get_current_data();
  return data._02_last_file_id_state;
}

function SystemDataBackupFlags::set_last_file_id_replay(_file_id) 
{
  local data = this.get_current_data();
  data._03_last_file_id_replay = _file_id;
}
function SystemDataBackupFlags::get_last_file_id_replay() 
{
  local data = this.get_current_data();
  return data._03_last_file_id_replay;
}

function SystemDataBackupFlags::set_title_bit_flag(_flag)
{
  local data = this.get_current_data();
  data._04_title_bit_flag = _flag;
}
function SystemDataBackupFlags::get_title_bit_flag() 
{
  local data = this.get_current_data();
  return data._04_title_bit_flag;
}

function SystemDataBackupFlags::reset_state_save_info(_index) 
{
  if (_index < 0 || BackupSegmentNum.EMU_STATE <= _index) return;

  local data = this.get_current_data();
  data._50_state_save[_index]._00_clock = 0;
  data._50_state_save[_index]._10_round = 0;
  data._50_state_save[_index]._20_type  = 0;
  data._50_state_save[_index]._30_score = 0;
}

function SystemDataBackupFlags::set_state_save_info(_index,_info) 
{
  if (_index < 0 || BackupSegmentNum.EMU_STATE <= _index) return;

  local data = this.get_current_data();
  data._50_state_save[_index]._00_clock = _info.clock;
  data._50_state_save[_index]._10_round = _info.round;
  data._50_state_save[_index]._20_type  = _info.type;
  data._50_state_save[_index]._30_score = _info.score;
}
function SystemDataBackupFlags::get_state_save_info(_index,_info) 
{
  if (_index < 0 || BackupSegmentNum.EMU_STATE <= _index) return;

  local data = this.get_current_data();
  _info.clock = data._50_state_save[_index]._00_clock;
  _info.round = data._50_state_save[_index]._10_round;
  _info.type = data._50_state_save[_index]._20_type;
  _info.score = data._50_state_save[_index]._30_score;

  return true;
}

