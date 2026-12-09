class SystemDataSettingSaveData extends SystemDataValue {
};

// データ 初期化 （セーブデータ設定）
function SystemDataSettingSaveData::init(param = null)
{
  local data = this.get_current_data();
  // オートセーブ
  data._00_autosave = ForcedBool(true);	// ON

  // emuメモリカード
  data._01_emu_buram = ForcedBool(false);	// OFF

  // リプレイ最大記録時間（分）
  local title_prof = ::get_current_title_prof();
  local config = title_prof.replay;
  data._02_replay_record_time = config.init_replay_record_time;	// indexではなく直値

  // リプレイ記録
//  data._03_record_replay = ForcedBool(false);	// OFF
//ガレッガでは常時リプレイ記録します
  data._03_record_replay = ForcedBool(true);
}

// データ 補正 （セーブデータ設定）
function SystemDataSettingSaveData::correct_struct_value(_struct_value) 
{
  local data = _struct_value;

  // オートセーブ
  if (CheckBool(data._00_autosave) == false) {
    data._00_autosave = ForcedBool(data._00_autosave);	// bool
  }

  // emuメモリカード
  if (CheckBool(data._01_emu_buram) == false) {
    data._01_emu_buram = ForcedBool(data._01_emu_buram);	// bool
  }
  
  // リプレイ最大記録時間（分）
  if (CheckIndex(data._02_replay_record_time) == false) {
    data._02_replay_record_time = ForcedIndex(data._02_replay_record_time);
  }

  // indexではなく直値(しかも候補リストがあるタイプ)
  local title_prof = ::get_current_title_prof();
  local config = title_prof.replay;
  local max_val = 0;
  foreach (val in config.replay_record_time_list) {
    if (data._02_replay_record_time < val) 
      break;
    max_val = val;
  }
  data._02_replay_record_time = max_val;

  // リプレイ記録
  if (CheckBool(data._03_record_replay) == false) {
    data._03_record_replay = ForcedBool(data._03_record_replay);	// bool
  }
}

// データ コピー （セーブデータ設定）
function SystemDataSettingSaveData::copy_struct_value(data_dst, data_src, filter)
{
  // オートセーブ
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._00_autosave = data_src._00_autosave;
  }

  // emuメモリカード
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._01_emu_buram = data_src._01_emu_buram;
  }

  // リプレイ最大記録時間（分）
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._02_replay_record_time = data_src._02_replay_record_time;
  }

  // リプレイ記録
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._03_record_replay = data_src._03_record_replay;
  }
}

// データ 変更チェック （セーブデータ設定）
function SystemDataSettingSaveData::is_change() 
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // オートセーブ
  if (data_dst._00_autosave != data_src._00_autosave) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // emuメモリカード
  if (data_dst._01_emu_buram != data_src._01_emu_buram) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // リプレイ最大記録時間（分）
  if (data_dst._02_replay_record_time != data_src._02_replay_record_time) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  
  // リプレイ記録
  if (data_dst._03_record_replay != data_src._03_record_replay) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  return flag;
}

// システムに反映 （セーブデータ設定）
function SystemDataSettingSaveData::update_system(param = null) 
{
  local data = this.get_current_data();

  // emuメモリカード
  if (null != ::g_emu_task) {
    // リプレイ再生中はemuに反映しない
    printf("::g_emu_task.replayMode is \"%s\"\n", ::g_emu_task.replayMode);
    if (::g_emu_task.replayMode != "play") {
      ::g_emu_task.sram = (data._01_emu_buram != 0);
    }
  }
}


// データ Set/Get （セーブデータ設定）
function SystemDataSettingSaveData::set_autosave(autosave) 
{
  local data = this.get_current_data();
  // オートセーブ
  data._00_autosave = Index2Bool(autosave);
}
function SystemDataSettingSaveData::get_autosave() 
{
  local data = this.get_current_data();
  // オートセーブ
  return Bool2Index(data._00_autosave);
}

function SystemDataSettingSaveData::set_emu_buram(emu_buram) 
{
  local data = this.get_current_data();
  // emuメモリカード
  data._01_emu_buram = Index2Bool(emu_buram);
}
function SystemDataSettingSaveData::get_emu_buram() 
{
  local data = this.get_current_data();
  // emuメモリカード
  return Bool2Index(data._01_emu_buram);
}

function SystemDataSettingSaveData::set_replay_record_time_index(replay_record_time_index) 
{
  local data = this.get_current_data();
  local title_prof = ::get_current_title_prof();
  local config = title_prof.replay;
  // リプレイ最大記録時間（分）
  local valList = config.replay_record_time_list;
  data._02_replay_record_time = valList[replay_record_time_index];
}
function SystemDataSettingSaveData::get_replay_record_time_index() 
{
  local data = this.get_current_data();
  local title_prof = ::get_current_title_prof();
  local config = title_prof.replay;
  // リプレイ最大記録時間（分）
  local valList = config.replay_record_time_list;
  // 検索（indexではなく直値なんで）
  foreach (i, val in valList) {
    if (val == data._02_replay_record_time) {
      // ゲット
      return i;
    }
  }
  // （該当なしの場合はindex:0）
  return 0;
}
function SystemDataSettingSaveData::get_replay_record_time() 
{
  local data = this.get_current_data();
  // リプレイ最大記録時間（分）
  return data._02_replay_record_time;
}

function SystemDataSettingSaveData::set_record_replay(record_replay) 
{
  local data = this.get_current_data();
  // リプレイ記録
  data._03_record_replay = Index2Bool(record_replay);
}
function SystemDataSettingSaveData::get_record_replay() 
{
  local data = this.get_current_data();
  // リプレイ記録
  return Bool2Index(data._03_record_replay);
}

