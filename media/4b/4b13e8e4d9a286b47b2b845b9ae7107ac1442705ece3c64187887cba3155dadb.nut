class SystemDataSettingNetwork extends SystemDataValue {
};

// データ 初期化 （ネットワーク設定）
function SystemDataSettingNetwork::init(param = null)
{
  local data = this.get_current_data();

  // ボイスチャット スピーカー出力 ミュート
  data._00_vc_spkr_mute = ForcedBool(false);	// OFF

  // ボイスチャット スピーカー出力 音量
  data._01_vc_spkr_volume = 100;	// index

  // ボイスチャット マイク入力 ミュート
  data._02_vc_mic_mute = ForcedBool(false);	// OFF

  // 通信プレイ中のplayer表示
  data._03_member_display = ForcedBool(true);	// ON
}

// データ 補正 （ネットワーク設定）
function SystemDataSettingNetwork::correct_struct_value(_struct_value) 
{
  local data = _struct_value;
  // ボイスチャット スピーカー出力 ミュート
  if (CheckBool(data._00_vc_spkr_mute) == false) {
    data._00_vc_spkr_mute = ForcedBool(data._00_vc_spkr_mute);	// bool
  }

  // ボイスチャット スピーカー出力 音量
  if (CheckIndex(data._01_vc_spkr_volume) == false) {
    data._01_channel = ForcedIndex(data._01_vc_spkr_volume);	// index
  }
  data._01_vc_spkr_volume = ClipIndex(data._01_vc_spkr_volume, 0, 500);

  // ボイスチャット マイク入力 ミュート
  if (CheckBool(data._02_vc_mic_mute) == false) {
    data._02_vc_mic_mute = ForcedBool(data._02_vc_mic_mute);	// bool
  }

  // 通信プレイ中のplayer表示
  if (CheckBool(data._03_member_display) == false) {
    data._03_member_display = ForcedBool(data._03_member_display);	// bool
  }
}

// データ コピー （ネットワーク設定）
function SystemDataSettingNetwork::copy_struct_value(data_dst, data_src, filter)
{
  // ボイスチャット スピーカー出力 ミュート
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._00_vc_spkr_mute = data_src._00_vc_spkr_mute;
  }

  // ボイスチャット スピーカー出力 音量
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._01_vc_spkr_volume = data_src._01_vc_spkr_volume;
  }

  // ボイスチャット マイク入力 ミュート
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._02_vc_mic_mute = data_src._02_vc_mic_mute;
  }

  // 通信プレイ中のplayer表示
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._03_member_display = data_src._03_member_display;
  }
}

// データ 変更チェック （ネットワーク設定）
function SystemDataSettingNetwork::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // ボイスチャット スピーカー出力 ミュート
  if (data_dst._00_vc_spkr_mute != data_src._00_vc_spkr_mute) 
    flag = flag | this.ope_bit_flag_common_of_both();

  // ボイスチャット スピーカー出力 音量
  if (data_dst._01_vc_spkr_volume != data_src._01_vc_spkr_volume) 
    flag = flag | this.ope_bit_flag_common_of_both();

  // ボイスチャット マイク入力 ミュート
  if (data_dst._02_vc_mic_mute != data_src._02_vc_mic_mute) 
    flag = flag | this.ope_bit_flag_common_of_both();

  // 通信プレイ中のplayer表示
  if (data_dst._03_member_display != data_src._03_member_display) 
    flag = flag | this.ope_bit_flag_common_of_both();

  return flag;
}

// システムに反映 （ネットワーク設定）
function SystemDataSettingNetwork::update_system(param = null) 
{
  // （やること無し）
}


// データ Set/Get （ネットワーク設定）
function SystemDataSettingNetwork::set_vc_spkr_mute(vc_spkr_mute) 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  data._00_vc_spkr_mute = Index2Bool(vc_spkr_mute);
}
function SystemDataSettingNetwork::get_vc_spkr_mute() 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  return Bool2Index(data._00_vc_spkr_mute);
}

function SystemDataSettingNetwork::set_vc_spkr_volume(vc_spkr_volume) 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  data._01_vc_spkr_volume = vc_spkr_volume;
}
function SystemDataSettingNetwork::get_vc_spkr_volume() 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  return data._01_vc_spkr_volume;
}

function SystemDataSettingNetwork::set_vc_mic_mute(vc_mic_mute) 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  data._02_vc_mic_mute = Index2Bool(vc_mic_mute);
}
function SystemDataSettingNetwork::get_vc_mic_mute() 
{
  local data = this.get_current_data();
  // ボイスチャット スピーカー出力 ミュート
  return Bool2Index(data._02_vc_mic_mute);
}

function SystemDataSettingNetwork::set_member_display(member_display) 
{
  local data = this.get_current_data();
  // 通信プレイ中のplayer表示
  data._03_member_display = Index2Bool(member_display);
}
function SystemDataSettingNetwork::get_member_display() 
{
  local data = this.get_current_data();
  // 通信プレイ中のplayer表示
  return Bool2Index(data._03_member_display);
}
