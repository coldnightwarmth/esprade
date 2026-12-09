class SystemDataSettingSound extends SystemDataValue {
};

// データ 初期化 （サウンド設定）
function SystemDataSettingSound::init(param = null)
{
  local data = this.get_current_data();
  local _title_prof = ::get_current_title_prof();


  // マスター音量
//  data._00_volume_master = 100;	// 100%
//  data._00_volume_master = 48;	// 100%
//LKFSを-24ぐらいへ調整
  data._00_volume_master = 60;	// 100%
//LKFSを-24ぐらいのまま、BGM

//フィーバロン調整値は84だがtitle_prof記述へ
  if ("master_volume" in _title_prof) data._00_volume_master = _title_prof.master_volume;

  // チャンネル
  data._01_channel = 1;	// index

  // アレンジBGM
  data._02_arrange_bgm = ForcedBool(false);	// OFF


  data._10_preset = 0;

//  data._20_bgm_set = 0;

  // BGM音量
//  data._30_volume_bgm = 100;	// 100%
  data._30_volume_bgm = 70;	// 100%//ここは使っていない
  // SE音量
//  data._31_volume_se = 100;	// 100%
  data._31_volume_se = 70;	// 100%//ここは使っていない

  data._40_eq_12k = 12;
  data._41_eq_3k  = 12;
  data._42_eq_750 = 12;
  data._43_eq_188 = 12;
  data._44_eq_47  = 12;

  if ("default_bgmmode_list" in _title_prof) {
    if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
      for(local i=0; i < data._50_bgm_set_mode.len() ;i++) data._50_bgm_set_mode[i] = _title_prof.default_bgmmode_list[i];
    } else {
      for(local i=0;i<=GameMode.CUSTOM;i++) data._50_bgm_set_mode[i] = _title_prof.default_bgmmode_list[i];
    }
  } else {
    local _default_bgmmode = 0;
    if ("default_bgmmode" in _title_prof) _default_bgmmode = _title_prof.default_bgmmode;

    if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
      for(local i=0; i < data._50_bgm_set_mode.len() ;i++) data._50_bgm_set_mode[i] = _default_bgmmode;
    } else {
//ゲームモードごとのBGM、system_structに依存しているがカスタムまでの4モード分記録
      for(local i=0;i<=GameMode.CUSTOM;i++) data._50_bgm_set_mode[i] = _default_bgmmode;
    }
  }
}

// データ 補正 （サウンド設定）
function SystemDataSettingSound::correct_struct_value(_struct_value) 
{
  local data = _struct_value;

  // マスター音量
  if (CheckIndex(data._00_volume_master) == false) {
    data._00_volume_master = ForcedIndex(data._00_volume_master);	// 0~100(integer)
  }
  data._00_volume_master = ClipIndex(data._00_volume_master, 0, 100);

  // チャンネル
  if (CheckIndex(data._01_channel) == false) {
    data._01_channel = ForcedIndex(data._01_channel);	// index
  }
  data._01_channel = ClipIndex(data._01_channel, 0, 2-1);

  // アレンジBGM
  if (CheckBool(data._02_arrange_bgm) == false) {
    data._02_arrange_bgm = ForcedBool(data._02_arrange_bgm);	// bool
  }


  if (CheckIndex(data._10_preset) == false) {
    data._10_preset = ForcedIndex(data._10_preset);	// index
  }
// 0からサウンドイコライザーのプリセット数までの範囲でクリップ
  data._10_preset = ClipIndex(data._10_preset, 0, util_get_kind_of_eq_preset());

/*
  if (CheckIndex(data._20_bgm_set) == false) {
    data._20_bgm_set = ForcedIndex(data._20_bgm_set);	// index
  }
  data._20_bgm_set = ClipIndex(data._20_bgm_set, 0, 4-1);
*/

  if (CheckIndex(data._30_volume_bgm) == false) {
    data._30_volume_bgm = ForcedIndex(data._30_volume_bgm);	// 0~100(integer)
  }
  data._30_volume_bgm = ClipIndex(data._30_volume_bgm, 0, 100);
  if (CheckIndex(data._31_volume_se) == false) {
    data._31_volume_se = ForcedIndex(data._31_volume_se);	// 0~100(integer)
  }
  data._31_volume_se = ClipIndex(data._31_volume_se, 0, 100);

  if (CheckIndex(data._40_eq_12k) == false) {
    data._40_eq_12k = ForcedIndex(data._40_eq_12k);
  }
  data._40_eq_12k = ClipIndex(data._40_eq_12k, 0, 24);
  if (CheckIndex(data._41_eq_3k) == false) {
    data._41_eq_3k = ForcedIndex(data._41_eq_3k);
  }
  data._41_eq_3k = ClipIndex(data._41_eq_3k, 0, 24);
  if (CheckIndex(data._42_eq_750) == false) {
    data._42_eq_750 = ForcedIndex(data._42_eq_750);
  }
  data._42_eq_750 = ClipIndex(data._42_eq_750, 0, 24);
  if (CheckIndex(data._43_eq_188) == false) {
    data._43_eq_188 = ForcedIndex(data._43_eq_188);
  }
  data._43_eq_188 = ClipIndex(data._43_eq_188, 0, 24);
  if (CheckIndex(data._44_eq_47) == false) {
    data._44_eq_47 = ForcedIndex(data._44_eq_47);
  }
  data._44_eq_47 = ClipIndex(data._44_eq_47, 0, 24);

  local _title_prof = ::get_current_title_prof();
  local _bgm_num = 4;
//BGMの数設定
  if ("bgmmode_num" in _title_prof) _bgm_num = _title_prof.bgmmode_num;
  if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
    for(local i=0;i < data._50_bgm_set_mode.len();i++) {
      if (CheckIndex(data._50_bgm_set_mode[i]) == false) {
        data._50_bgm_set_mode[i] = ForcedIndex(data._50_bgm_set_mode[i]);	// index
      }
      data._50_bgm_set_mode[i] = ClipIndex(data._50_bgm_set_mode[i], 0, _bgm_num - 1);
    }
  } else {
//ゲームモードごとのBGM、system_structに依存しているがカスタムまでの4モード分記録
    for(local i=0;i<=GameMode.CUSTOM;i++) {
      if (CheckIndex(data._50_bgm_set_mode[i]) == false) {
        data._50_bgm_set_mode[i] = ForcedIndex(data._50_bgm_set_mode[i]);	// index
      }
      data._50_bgm_set_mode[i] = ClipIndex(data._50_bgm_set_mode[i], 0, _bgm_num - 1);
    }
  }
}

// データ コピー （サウンド設定）
function SystemDataSettingSound::copy_struct_value(data_dst, data_src, filter)
{ 
  // マスター音量
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._00_volume_master = data_src._00_volume_master;
  }

  // チャンネル
  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._01_channel = data_src._01_channel;
  }

  // アレンジBGM
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._02_arrange_bgm = data_src._02_arrange_bgm;
  }


  if (filter & this.ope_bit_flag_common_of_both()) {
    data_dst._10_preset = data_src._10_preset;
//    data_dst._20_bgm_set = data_src._20_bgm_set;
    data_dst._30_volume_bgm = data_src._30_volume_bgm;
    data_dst._31_volume_se = data_src._31_volume_se;
    data_dst._40_eq_12k = data_src._40_eq_12k;
    data_dst._41_eq_3k = data_src._41_eq_3k;
    data_dst._42_eq_750 = data_src._42_eq_750;
    data_dst._43_eq_188 = data_src._43_eq_188;
    data_dst._44_eq_47 = data_src._44_eq_47;

    local _title_prof = ::get_current_title_prof();
    if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
      for(local i=0;i < data_src._50_bgm_set_mode.len();i++) {
        data_dst._50_bgm_set_mode[i] = data_src._50_bgm_set_mode[i];
      }
    } else {
//ゲームモードごとのBGM、system_structに依存しているがカスタムまでの4モード分記録
      for(local i=0;i<=GameMode.CUSTOM;i++) {
        data_dst._50_bgm_set_mode[i] = data_src._50_bgm_set_mode[i];
      }
    }
  }
}

// データ 変更チェック （サウンド設定）
function SystemDataSettingSound::is_change() 
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // マスター音量
  if (data_dst._00_volume_master != data_src._00_volume_master) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  // チャンネル
  if (data_dst._01_channel != data_src._01_channel) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  
  // アレンジBGM
  if (data_dst._02_arrange_bgm != data_src._02_arrange_bgm) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }


  if (data_dst._10_preset != data_src._10_preset) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
/*
  if (data_dst._20_bgm_set != data_src._20_bgm_set) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
*/
  if (data_dst._30_volume_bgm != data_src._30_volume_bgm) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._31_volume_se != data_src._31_volume_se) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._40_eq_12k != data_src._40_eq_12k) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._41_eq_3k != data_src._41_eq_3k) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._42_eq_750 != data_src._42_eq_750) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._43_eq_188 != data_src._43_eq_188) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }
  if (data_dst._44_eq_47 != data_src._44_eq_47) {
    flag = flag | this.ope_bit_flag_common_of_both();
  }

  local _title_prof = ::get_current_title_prof();
  if ("game_mode_add" in _title_prof && _title_prof.game_mode_add) {
    for(local i=0;i < data_src._50_bgm_set_mode.len();i++) {
      if (data_dst._50_bgm_set_mode[i] != data_src._50_bgm_set_mode[i]) {
        flag = flag | this.ope_bit_flag_common_of_both();
      }
    }
  } else {
//ゲームモードごとのBGM、system_structに依存しているがカスタムまでの4モード分記録
    for(local i=0;i<=GameMode.CUSTOM;i++) {
      if (data_dst._50_bgm_set_mode[i] != data_src._50_bgm_set_mode[i]) {
        flag = flag | this.ope_bit_flag_common_of_both();
      }
    }
  }

  return flag;
}

// システムに反映 （サウンド設定）
function SystemDataSettingSound::update_system(param = null) 
{
  local data = this.get_current_data();

  // マスター音量
  local level = data._00_volume_master / 100.0;
  ::g_menu_sound.set_master_volume(level);

  // チャンネル
  ::g_menu_sound.set_ch_mode_all(data._01_channel);
  
  // アレンジBGM
  if (null != ::g_emu_task) {
    ::g_emu_task.setArrSoundMode(data._02_arrange_bgm);
  }
}


// データ Set/Get （サウンド設定）
function SystemDataSettingSound::set_volume_master(volume_master) 
{
  local data = this.get_current_data();
  // マスター音量
  data._00_volume_master = volume_master;
}
function SystemDataSettingSound::get_volume_master() 
{
  local data = this.get_current_data();
  // マスター音量
  return data._00_volume_master;
}

function SystemDataSettingSound::set_channel(channel) 
{
  local data = this.get_current_data();
  // チャンネル
  data._01_channel = channel;
}
function SystemDataSettingSound::get_channel() 
{
  local data = this.get_current_data();
  // チャンネル
  return data._01_channel;
}

function SystemDataSettingSound::set_arrange_bgm(arrange_bgm) 
{
  local data = this.get_current_data();
  // アレンジBGM
  data._02_arrange_bgm = Index2Bool(arrange_bgm);
}
function SystemDataSettingSound::get_arrange_bgm() 
{
  local data = this.get_current_data();
  // アレンジBGM
  return Bool2Index(data._02_arrange_bgm);
}



function SystemDataSettingSound::set_preset(preset) 
{
  local data = this.get_current_data();
  data._10_preset = preset;
}
function SystemDataSettingSound::get_preset() 
{
  local data = this.get_current_data();
  return data._10_preset;
}
function SystemDataSettingSound::set_bgm_set(bgm_set) 
{
/*
  local data = this.get_current_data();
  data._20_bgm_set = bgm_set;
*/
}
function SystemDataSettingSound::get_bgm_set() 
{
/*
  local data = this.get_current_data();
  return data._20_bgm_set;
*/
}

function SystemDataSettingSound::set_bgm_set_mode(index,bgm_set) 
{
  local data = this.get_current_data();
  data._50_bgm_set_mode[index] = bgm_set;
}
function SystemDataSettingSound::get_bgm_set_mode(index) 
{
  local data = this.get_current_data();
  return data._50_bgm_set_mode[index];
}

function SystemDataSettingSound::set_volume_bgm(volume_bgm) 
{
  local data = this.get_current_data();
  data._30_volume_bgm = volume_bgm;
}
function SystemDataSettingSound::get_volume_bgm() 
{
  local data = this.get_current_data();
  return data._30_volume_bgm;
}
// データ Set/Get （サウンド設定）
function SystemDataSettingSound::set_volume_se(volume_se) 
{
  local data = this.get_current_data();
  // マスター音量
  data._31_volume_se = volume_se;
}
function SystemDataSettingSound::get_volume_se() 
{
  local data = this.get_current_data();
  // マスター音量
  return data._31_volume_se;
}


function SystemDataSettingSound::set_eq_0(eq_12k) 
{
  local data = this.get_current_data();
  data._40_eq_12k = eq_12k;
}
function SystemDataSettingSound::get_eq_0() 
{
  local data = this.get_current_data();
  return data._40_eq_12k;
}
function SystemDataSettingSound::set_eq_1(eq_3k) 
{
  local data = this.get_current_data();
  data._41_eq_3k = eq_3k;
}
function SystemDataSettingSound::get_eq_1() 
{
  local data = this.get_current_data();
  return data._41_eq_3k;
}
function SystemDataSettingSound::set_eq_2(eq_750) 
{
  local data = this.get_current_data();
  data._42_eq_750 = eq_750;
}
function SystemDataSettingSound::get_eq_2() 
{
  local data = this.get_current_data();
  return data._42_eq_750;
}
function SystemDataSettingSound::set_eq_3(eq_188) 
{
  local data = this.get_current_data();
  data._43_eq_188 = eq_188;
}
function SystemDataSettingSound::get_eq_3() 
{
  local data = this.get_current_data();
  return data._43_eq_188;
}
function SystemDataSettingSound::set_eq_4(eq_47) 
{
  local data = this.get_current_data();
  data._44_eq_47 = eq_47;
}
function SystemDataSettingSound::get_eq_4() 
{
  local data = this.get_current_data();
  return data._44_eq_47;
}

