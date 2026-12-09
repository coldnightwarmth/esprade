class SystemDataSettingEtc extends SystemDataValue {
};

// データ 初期化 （その他設定）
function SystemDataSettingEtc::init(param = null)
{
  local data = this.get_current_data();

  // メニュー バイパス
  data._00_menu_bypass = ForcedBool(false);	// OFF

  // オリジナルBUGの再現
  data._01_org_bug_emulate = ForcedBool(false);	// OFF

  // ゲームリージョン設定
  data._02_game_regionTag = ::get_default_game_regionTag();	// string

  // NormalMode開始時のstatedataチェック&ロード
  data._03_nosey_normal_mode = ::util_is_no_update_sram_when_state_load() ? ForcedBool(false) : ForcedBool(true);


  data._10_dialog_ranking_2pstart = ForcedBool(false);	// OFF
  data._11_dialog_ranking_2ponly = ForcedBool(false);	// OFF
  data._12_dialog_ranking_continue = ForcedBool(false);	// OFF

  data._13_dialog_gamemode_supereasy = ForcedBool(false);	// OFF
  data._14_dialog_gamemode_fever = ForcedBool(false);	// OFF
}

// データ 補正 （その他設定）
function SystemDataSettingEtc::correct_struct_value(_struct_value) 
{
  local data = _struct_value;
  
  // メニュー バイパス
  if (CheckBool(data._00_menu_bypass) == false) {
    data._00_menu_bypass = ForcedBool(data._00_menu_bypass);	// bool
  }

  // オリジナルBUGの再現
  if (CheckBool(data._01_org_bug_emulate) == false) {
    data._01_org_bug_emulate = ForcedBool(data._01_org_bug_emulate);	// bool
  }

  // ゲームリージョン設定
  if ((CheckString(data._02_game_regionTag) == false) 
      || (is_entity_game_region(data._02_game_regionTag) == false) 
      )	{
    // (初期化)
    data._02_game_regionTag = ::get_default_game_regionTag();	// string
  }

  // NormalMode開始時のstatedataチェック&ロード
  if (CheckBool(data._03_nosey_normal_mode) == false) {
    data._03_nosey_normal_mode = ForcedBool(data._03_nosey_normal_mode);	// bool
  }

  if (CheckBool(data._10_dialog_ranking_2pstart) == false) {
    data._10_dialog_ranking_2pstart = ForcedBool(data._10_dialog_ranking_2pstart);	// bool
  }
  if (CheckBool(data._11_dialog_ranking_2ponly) == false) {
    data._11_dialog_ranking_2ponly = ForcedBool(data._11_dialog_ranking_2ponly);	// bool
  }
  if (CheckBool(data._12_dialog_ranking_continue) == false) {
    data._12_dialog_ranking_continue = ForcedBool(data._12_dialog_ranking_continue);	// bool
  }

  if (CheckBool(data._13_dialog_gamemode_supereasy) == false) {
    data._13_dialog_gamemode_supereasy = ForcedBool(data._13_dialog_gamemode_supereasy);	// bool
  }
  if (CheckBool(data._14_dialog_gamemode_fever) == false) {
    data._14_dialog_gamemode_fever = ForcedBool(data._14_dialog_gamemode_fever);	// bool
  }
}

// データ コピー （その他設定）
function SystemDataSettingEtc::copy_struct_value(data_dst, data_src, filter)
{
  // メニュー バイパス
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._00_menu_bypass = data_src._00_menu_bypass;
  }

  // オリジナルBUGの再現
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._01_org_bug_emulate = data_src._01_org_bug_emulate;
  }

  // ゲームリージョン設定
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._02_game_regionTag = data_src._02_game_regionTag;
  }

  // NormalMode開始時のstatedataチェック&ロード
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._03_nosey_normal_mode = data_src._03_nosey_normal_mode;
  }


  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._10_dialog_ranking_2pstart = data_src._10_dialog_ranking_2pstart;
  }
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._11_dialog_ranking_2ponly = data_src._11_dialog_ranking_2ponly;
  }
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._12_dialog_ranking_continue = data_src._12_dialog_ranking_continue;
  }

  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._13_dialog_gamemode_supereasy = data_src._13_dialog_gamemode_supereasy;
  }
  if (filter & SystemDataOpeBitFlag.TITLE) {
    data_dst._14_dialog_gamemode_fever = data_src._14_dialog_gamemode_fever;
  }
}

// データ 変更チェック （その他設定）
function SystemDataSettingEtc::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  // メニュー バイパス
  if (data_dst._00_menu_bypass != data_src._00_menu_bypass) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // オリジナルBUGの再現
  if (data_dst._01_org_bug_emulate != data_src._01_org_bug_emulate) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // ゲームリージョン設定
  if (data_dst._02_game_regionTag != data_src._02_game_regionTag) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  // NormalMode開始時のstatedataチェック&ロード
  if (data_dst._03_nosey_normal_mode != data_src._03_nosey_normal_mode) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  if (data_dst._10_dialog_ranking_2pstart != data_src._10_dialog_ranking_2pstart) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._11_dialog_ranking_2ponly != data_src._11_dialog_ranking_2ponly) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._12_dialog_ranking_continue != data_src._12_dialog_ranking_continue) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  if (data_dst._13_dialog_gamemode_supereasy != data_src._13_dialog_gamemode_supereasy) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  if (data_dst._14_dialog_gamemode_fever != data_src._14_dialog_gamemode_fever) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }
  
  return flag;
}

// システムに反映
function SystemDataSettingEtc::update_system(param = null) 
{
  local data = this.get_current_data();

  ::set_medal_system_game_version(data._02_game_regionTag);
}


// データ Set/Get （その他設定）
function SystemDataSettingEtc::set_menu_bypass(menu_bypass) 
{
  local data = this.get_current_data();
  // メニュー バイパス
  data._00_menu_bypass = Index2Bool(menu_bypass);
}
function SystemDataSettingEtc::get_menu_bypass() 
{
  local data = this.get_current_data();
  // メニュー バイパス
  return Bool2Index(data._00_menu_bypass);
}

function SystemDataSettingEtc::set_org_bug_emulate(org_bug_emulate) 
{
  local data = this.get_current_data();
  // オリジナルBUGの再現
  data._01_org_bug_emulate = Index2Bool(org_bug_emulate);
}
function SystemDataSettingEtc::get_org_bug_emulate() 
{
  local data = this.get_current_data();
  // オリジナルBUGの再現
  return Bool2Index(data._01_org_bug_emulate);
}
function SystemDataSettingEtc::set_game_regionTag(regionTag) 
{
  local data = this.get_current_data();
  // ゲームリージョン設定
  data._02_game_regionTag = regionTag;

  if ( ::isDebugBuild() && (data._02_game_regionTag.len() < regionTag.len()) ) {
    printf("\nregionTag %s is too long! (must be len() <= %s)\n", regionTag, data._02_game_regionTag.len());
    error;
  }
}
function SystemDataSettingEtc::get_game_regionTag() 
{
  local data = this.get_current_data();
  // ゲームリージョン設定
  return data._02_game_regionTag;
}

function SystemDataSettingEtc::set_nosey_normal_mode(nosey_normal_mode) 
{
  local data = this.get_current_data();
  // NormalMode開始時のstatedataチェック&ロード
  data._03_nosey_normal_mode = Index2Bool(nosey_normal_mode);
}
function SystemDataSettingEtc::get_nosey_normal_mode() 
{
  local data = this.get_current_data();
  // NormalMode開始時のstatedataチェック&ロード
  return Bool2Index(data._03_nosey_normal_mode);
}



// データ Set/Get 確認ダイアログの非表示（その他設定）
function SystemDataSettingEtc::set_dialog_ranking_2pstart(_flag) 
{
  local data = this.get_current_data();
  data._10_dialog_ranking_2pstart = Index2Bool(_flag);
}
function SystemDataSettingEtc::get_dialog_ranking_2pstart() 
{
  local data = this.get_current_data();
  return Bool2Index(data._10_dialog_ranking_2pstart);
}

function SystemDataSettingEtc::set_dialog_ranking_2ponly(_flag) 
{
  local data = this.get_current_data();
  data._11_dialog_ranking_2ponly = Index2Bool(_flag);
}
function SystemDataSettingEtc::get_dialog_ranking_2ponly() 
{
  local data = this.get_current_data();
  return Bool2Index(data._11_dialog_ranking_2ponly);
}
function SystemDataSettingEtc::set_dialog_ranking_continue(_flag) 
{
  local data = this.get_current_data();
  data._12_dialog_ranking_continue = Index2Bool(_flag);
}
function SystemDataSettingEtc::get_dialog_ranking_continue() 
{
  local data = this.get_current_data();
  return Bool2Index(data._12_dialog_ranking_continue);
}

function SystemDataSettingEtc::set_dialog_gamemode_supereasy(_flag) 
{
  local data = this.get_current_data();
  data._13_dialog_gamemode_supereasy = Index2Bool(_flag);
}
function SystemDataSettingEtc::get_dialog_gamemode_supereasy() 
{
  local data = this.get_current_data();
  return Bool2Index(data._13_dialog_gamemode_supereasy);
}
function SystemDataSettingEtc::set_dialog_gamemode_fever(_flag) 
{
  local data = this.get_current_data();
  data._14_dialog_gamemode_fever = Index2Bool(_flag);
}
function SystemDataSettingEtc::get_dialog_gamemode_fever() 
{
  local data = this.get_current_data();
  return Bool2Index(data._14_dialog_gamemode_fever);
}
