class SystemDataSettingPad extends SystemDataValue {
};

// データ 初期化 （コントローラ設定）
function SystemDataSettingPad::init(id = null)
{
  local data = this.get_current_data();
  local title_prof = ::get_current_title_prof();
  local config  = title_prof.controller;
  local valList = title_prof.controller.init_emu_key;

  local _title_param = ::util_load_config(::conv_path(CONFIG_TITLE_SETTING_CONTROLLER_PATH));
  if (_title_param && "init_emu_key" in _title_param) {
    valList = _title_param.init_emu_key;
  }

  if ( ( id != null ) && ( id < data["_00_pads"].len() ) ) {
    this._init_set_pad(data, id, valList, config);
  }
  else {
    for (local id = 0; id < data["_00_pads"].len(); id++) {
      local pad = data["_00_pads"][id];
      this._init_set_pad(data, id, valList, config);
    }
    for (local no = 0; no < data["_02_ex_data"].len(); no++) {
      data["_02_ex_data"][no] = 0;
    }

    if (!::util_is_esprade())//エスプレイドには起動時2P割付がつくため
      this.init_only_IDs();
  }
}

function SystemDataSettingPad::_init_set_pad(_data, _id, _valList, _config)
{
  local initList;
  if ( typeof _valList[0] == "array" ) {
    local index = _id < _valList.len() ? _id : 0; // 初期化リスト配列に記述がなければ一番先頭のリストを使用
    initList = _valList[index];
  }
  else if ( typeof _valList[0] == "table" ) {
    local index = 0;  // 初期化リストテーブル配列にidがなければ一番先頭のリストを使用
    for (local no = 0; no < _valList.len(); no++) {
      if ( "id" in _valList[no] ) {
        for (local id_index = 0; id_index < _valList[no]["id"].len(); id_index++) {
          if ( _valList[no]["id"][id_index] == _id ) {
            index = no;
            break;
          }
        }
      }
    }
    initList = _valList[index]["emu_key"];
  }
  else {
    initList = _valList;
  }

  local pad = _data["_00_pads"][_id];
  local i = 0;
  for (; i < initList.len(); i++) {
    pad["_00_emu_key"][i]     = initList[i];
    pad["_01_rapid_speed"][i] = _config.init_rapid_speed;
  }
  for (; i < pad["_00_emu_key"].len(); i++) {
    local init_key = 0;
    if ( i == PlatFormButtonId.BUTTON_SELECT ) {
      init_key = M2EpiPadFlag.MENU; // SELECTボタンに対して初期値がなければ、暗黙的にメニュー呼出ボタンに割当
    }
    pad["_00_emu_key"][i]     = init_key;
    pad["_01_rapid_speed"][i] = _config.init_rapid_speed;
  }

  pad["_20_preset"] = 0;
}

// データ 初期化 （コントローラID単独）
function SystemDataSettingPad::init_only_IDs()
{
  local data = this.get_current_data();

  // IDs
  local player_num = ::util_get_player_input_num();
  if (is_cabinet_play()) {
    foreach (i, ID in data["_01_IDs"]) {
      if (i == 0 || i == 1)
        data["_01_IDs"][i] = i;
      else
        data["_01_IDs"][i] = -1;
    }
  } else {
    local _title_prof = ::get_current_title_prof();
    if ("use_setting_play_side" in _title_prof && _title_prof.use_setting_play_side) {
//エスプレイド、起動直後2Pに割り付けることができるようにします
      local _value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).get_play_side();
      if (_value > 1) _value = 0;

//NXひとまず、1p2pに割り付けておきます
      if (System.getSpec() == "nx") {
        foreach (i, ID in data["_01_IDs"]) {
          if (i <= 1) {
            if (i == _value)
              data["_01_IDs"][i] = 0;
            if (i == 1 - _value)
              data["_01_IDs"][i] = 1;
          } else
            data["_01_IDs"][i] = -1;
        }
      } else {
        foreach (i, ID in data["_01_IDs"]) {
          if (i == _value)
            data["_01_IDs"][i] = 0;
          else
            data["_01_IDs"][i] = -1;
        }
      }
    } else {
//NXひとまず、1p2pに割り付けておきます
      if (System.getSpec() == "nx") {
        foreach (i, ID in data["_01_IDs"]) {
          if (i == 0 || i == 1)
            data["_01_IDs"][i] = i;
          else
            data["_01_IDs"][i] = -1;
        }
      } else {
        foreach (i, ID in data["_01_IDs"]) {
          if (i == 0)
            data["_01_IDs"][i] = i;
          else
            data["_01_IDs"][i] = -1;
        }
      }
    }
  }
}

// データ リセット （コントローラID単独）
function SystemDataSettingPad::reset_only_IDs(_is_update_system = false)
{
  this.init_only_IDs();
  if (_is_update_system) {
    this.update_system_only_IDs();
  }
}

// データ 補正 （コントローラ設定）
function SystemDataSettingPad::correct_struct_value(_struct_value)
{
  local title_prof = ::get_current_title_prof();
  local config = title_prof.controller;
  local data = _struct_value;
  
  // pads
  foreach (pad in data["_00_pads"]) {
    for (local i = 0; i < pad["_00_emu_key"].len(); i++) {
      if (this.CheckIndex(pad["_00_emu_key"][i]) == false) {
        pad["_00_emu_key"][i] = ForcedIndex(pad["_00_emu_key"][i]);	//value
      }
    }
    for (local i = 0; i < pad["_01_rapid_speed"].len(); i++) {
      if (CheckIndex(pad["_01_rapid_speed"][i]) == false) {
        pad["_01_rapid_speed"][i] = ForcedIndex(pad["_01_rapid_speed"][i]);	// value
      }

      // indexではなく直値(しかも候補リストがあるタイプ)
      local max_val = 0;
      foreach (val in config.rapid_speed_list) {
        if (pad["_01_rapid_speed"][i] < val) 
          break;
        max_val = val;
      }
      pad["_01_rapid_speed"][i] = max_val;
    }

    if (this.CheckIndex(pad["_20_preset"]) == false) {
      pad["_20_preset"] = ForcedIndex(pad["_20_preset"]);	//value
    }

  }

  // IDs（いまのところ「IDの重複割り当て」を許可しとく）
  local padNum = ::g_inputHub.inputNum; // コントローラID数
  for (local i=0; i < data["_01_IDs"].len(); i++) {
    if (CheckIndex(data["_01_IDs"][i]) == false) {
      data["_01_IDs"][i] = ForcedIndex(data["_01_IDs"][i]);	// index
    }
    data["_01_IDs"][i] = ClipIndex(data["_01_IDs"][i], 0, padNum-1);
  }
}

// データ コピー （コントローラID単体）
function SystemDataSettingPad::copy_struct_value_only_IDs(data_dst, data_src, filter)
{
  // IDs
  if (filter & SystemDataOpeBitFlag.TITLE) {
    if ( !BinaryUtil.CopyStructValue(data_dst["_01_IDs"], data_src["_01_IDs"]) ) {
      while (1) {
        printf("SystemDataSettingPad::copy_struct_value_only_IDs failed!\n");
      }
    }
  }
}

// データ コピー （コントローラ設定）
function SystemDataSettingPad::copy_struct_value(data_dst, data_src, filter) 
{
  // pads
  if (filter & SystemDataOpeBitFlag.TITLE)  {
    if ( !BinaryUtil.CopyStructValue(data_dst["_00_pads"], data_src["_00_pads"]) ) {
      while (1) {
        printf("SystemDataSettingPad::copy_struct_value failed!\n");
      }
    }
  }
  // IDs
  this.copy_struct_value_only_IDs(data_dst, data_src, filter);

  if (filter & SystemDataOpeBitFlag.TITLE)  {
    if ( !BinaryUtil.CopyStructValue(data_dst["_02_ex_data"], data_src["_02_ex_data"]) ) {
      while (1) {
        printf("SystemDataSettingPad::copy_struct_value failed!\n");
      }
    }
  }
}


// データ 変更チェック （コントローラID単体）
function SystemDataSettingPad::is_change_only_IDs() 
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();

  if ( BinaryUtil.IsChangeStructValue(data_dst["_01_IDs"], data_src["_01_IDs"]) ) {
    return SystemDataOpeBitFlag.TITLE;
  }

  return 0;
}

// データ 変更チェック （コントローラ設定）
function SystemDataSettingPad::is_change() 
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();

  local flag = 0;

  if ( BinaryUtil.IsChangeStructValue(data_dst["_00_pads"], data_src["_00_pads"]) ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

/*
//コントローラ割り付けの変更チェック、セーブする必要がないのでチェック対象から外します
  // IDs
  local res = this.is_change_only_IDs();
  if (res) {
    flag = flag | res;
  }
*/

  if ( BinaryUtil.IsChangeStructValue(data_dst["_02_ex_data"], data_src["_02_ex_data"]) ) {
    flag = flag | SystemDataOpeBitFlag.TITLE;
  }

  return flag;
}

//この関数の引数はなにを表しているのかわからない[1p,2p]という配列想定？
function SystemDataSettingPad::_update_system_IDs(_pad_id = null)
{
  local data = this.get_current_data();

  if (SystemEtc.getHardware() == "nx") {
    // nxではプレイヤーに対するPadIdの割り当てを固定化する
    // ::g_emu_task.setInputReferConfigByPadId(true); // システムデータ内のキーコンフィグをプレイヤー単位ではなくPadId単位にする時設定する
    local pad_assign = [
                        [MInputPadId.PLAYER1, MInputPadId.HANDHELD, MInputPadId.DEBUGPAD], 
                        [MInputPadId.PLAYER2],
                        ];

    for (local player_no = 0; player_no < pad_assign.len(); player_no++) {
      if (_pad_id == null) {

//        ::g_emu_task.setPadID(player_no, pad_assign[player_no]);

//特定のコントローラ割り振りだけ
        if (data["_01_IDs"][player_no] == -1)
          ::g_emu_task.setPadID(player_no, -1);
        else
          ::g_emu_task.setPadID(player_no, pad_assign[data["_01_IDs"][player_no]]);

      } else 
      if (_pad_id.len() > player_no) {
        ::g_emu_task.setPadID(player_no, pad_assign[_pad_id[player_no]]);
      }
    }
    ::g_emu_task.updatePadBind();
  } else {
    for (local player_no = 0; player_no < data["_01_IDs"].len(); player_no++) {
      ::g_emu_task.setPadID(player_no, data["_01_IDs"][player_no]);
    }
    ::g_emu_task.updatePadBind();
  }
}

// システムに反映 （コントローラID単体）
function SystemDataSettingPad::update_system_only_IDs(_pad_id = null) 
{
  if (null == ::g_emu_task)
    return;

  ::g_emu_task.begin_update_padinfo();

  // IDs
  this._update_system_IDs(_pad_id);

  ::g_emu_task.end_update_padinfo();
}

// システムに反映 （コントローラ設定）
function SystemDataSettingPad::update_system(param = null)
{
  if (null == ::g_emu_task)
    return;

  ::g_emu_task.begin_update_padinfo();

  local menu_key = [null,null];
  local data = this.get_current_data();

  local restart_key = [0,0];//リスタートキーはなくなってもよい
  local rapid_key = [0,0];

  // pads
//  local player_num = ::util_get_player_input_num();
// XXX isshiki プレイヤー人数なのでreal_numで取得
  local player_num = ::util_get_player_real_num();
  for (local player_no = 0; player_no < player_num; player_no++) {
    local pad = data["_00_pads"][player_no];
    foreach (button_no, key in pad["_00_emu_key"]) {
      ::g_emu_task.setConfigEmuKey(player_no, button_no, key);                                 // ボタン
      ::g_emu_task.setConfigRapidSpeed(player_no, button_no, pad["_01_rapid_speed"][button_no]);  // 連射速度
      if ( key & M2EpiPadFlag.MENU ) {
        local sys_key = ::g_emu_task.getButtonSystemKey(button_no);
        menu_key[player_no] = ( null == menu_key[player_no] ) ? sys_key : menu_key[player_no] | sys_key;
      }

      if ( key & M2EpiPadFlag.RESTART ) {//restart
        local sys_key = ::g_emu_task.getButtonSystemKey(button_no);
        restart_key[player_no] = restart_key[player_no] | sys_key;
      }

      if ( key & M2EpiPadFlag.RPD_CHANGE ) {//rapid
        local sys_key = ::g_emu_task.getButtonSystemKey(button_no);
        rapid_key[player_no] = rapid_key[player_no] | sys_key;
      }
    }
  }

  // IDs
  this._update_system_IDs();

  local title_prof = ::get_current_title_prof();
  // アナログのデバイス割り当てを定義
  if ("analog_bind" in title_prof.controller) {
    // アナログ機能を持ったボタンを定義
//    local player_num = ::util_get_player_input_num();
    local info_table = title_prof.controller["analog_bind"];
    for (local player_no = 0; player_no < player_num; player_no++) {
      for (local no = 0; no < info_table.len(); no++) {
        local info = info_table[no];
        ::g_emu_task.setConfigAnalogBind(player_no, info.id, info.sign, info.device_flag, info.normalize_type);
        if ("emu_key" in info) {
          ::g_emu_task.setConfigAnalogButton(player_no, info.id, info.sign, info.emu_key);
        }
      }
    }
  }
  if ("rapid_mask_emu_key" in title_prof.controller) {
    // 連射機能を無効にするボタンを定義
    local mask = title_prof.controller["rapid_mask_emu_key"];
//    local player_num = ::util_get_player_input_num();
    for (local player_no = 0; player_no < player_num; player_no++) {
      ::g_emu_task.setEmuKeyRapidMask(player_no, mask);
    }
  }

  ::util_update_pad_key_for_menu(menu_key);
//リスタートキーの登録
  ::util_update_pad_key_for_restart(restart_key);
  ::util_update_pad_key_for_rapid(rapid_key);
  
  ::g_emu_task.end_update_padinfo();
}


// データ Set/Get （コントローラ設定）
// (構造体互換用／直値版)
function SystemDataSettingPad::set_rapid_speed_unit(i, paramList_rpd) 
{
  local data = this.get_current_data();

  // 連射速度
  local pad = data["_00_pads"][i];
  foreach (j, val in paramList_rpd) { 	// ○-L2（機種依存）
    pad["_01_rapid_speed"][j] = val;
  }
}

// （UI用／index版）
function SystemDataSettingPad::set_rapid_speed_index(paramLists_rpd_idx) 
{
  local data = this.get_current_data();
  local title_prof = ::get_current_title_prof();
  local config = title_prof.controller;
  // 連射速度
  local valList = config.rapid_speed_list;
  foreach (i, paramList in paramLists_rpd_idx) {// 1P-4P（機種依存）
    local pad = data["_00_pads"][i];
    foreach (j, params in paramList) { 	// ○-L2（機種依存）
      // セット
      pad["_01_rapid_speed"][j] = valList[params];	// indexではなく直値
    }
  }
}

// (構造体互換用／直値版)
function SystemDataSettingPad::get_rapid_speed_unit(i, paramList_rpd) 
{
  local data = this.get_current_data();
  
  // 連射速度
  local pad = data["_00_pads"][i];
  foreach (j, val in paramList_rpd) {	// ○-L2（機種依存）
    // ゲット
    paramList_rpd[j] = pad["_01_rapid_speed"][j];
  }
}

// （UI用／index版）
function SystemDataSettingPad::get_rapid_speed_index(paramLists_rpd_idx) 
{
  local data = this.get_current_data();
  local title_prof = ::get_current_title_prof();
  local config = title_prof.controller;
  // 連射速度

  local valList = config.rapid_speed_list;
  foreach (i, paramList in paramLists_rpd_idx) { // 1P-4P（機種依存）
    local pad = data["_00_pads"][i];
    foreach (j, params in paramList) {	// ○-L2（機種依存）
      local rapid_speed_index = 0;
      // 検索（indexではなく直値なんで）
      foreach (i, val in valList) {
        if (val == pad["_01_rapid_speed"][j]) {
          // ゲット
          rapid_speed_index = i;
        }
      }
      // （該当なしの場合はindex:0）
      paramList[j] = rapid_speed_index;
    }
  }
}

// (構造体互換用)
function SystemDataSettingPad::set_emu_key_unit(i, paramList_btn) 
{
  local data = this.get_current_data();
  // ボタン
  local pad = data["_00_pads"][i];
  foreach (j, val in paramList_btn) {	// ○-L2（機種依存）
    // セット
    pad["_00_emu_key"][j] = val;
  }
}

// (構造体互換用)
function SystemDataSettingPad::get_emu_key_unit(i, paramList_btn) 
{
  local data = this.get_current_data();
  // ボタン
  local pad = data["_00_pads"][i];
  foreach (j, val in paramList_btn) { // ○-L2（機種依存）
    // セット
    paramList_btn[j] = pad["_00_emu_key"][j];
  }
}

// （UI用）
function SystemDataSettingPad::set_emu_key(paramLists_btn) 
{
  local data = this.get_current_data();
  // ボタン
  foreach (i, paramList in paramLists_btn) { // 1P-4P（機種依存）
    local pad = data["_00_pads"][i];
    foreach (j, params in paramList) { // ○-L2（機種依存）
      local val = 0;
      foreach (k, flag in params) { // A-rapid
        if (params[k]) {
          val = val | flag;
        }
      }
      // セット
      pad["_00_emu_key"][j] = val;
    }
  }
}

// （UI用）
function SystemDataSettingPad::get_emu_key(paramLists_btn, emukey_table) 
{
  local data = this.get_current_data();
  // ボタン
  foreach (i, paramList in paramLists_btn) { // 1P-4P（機種依存）
    local pad = data["_00_pads"][i];
    foreach (j, params in paramList) { // ○-L2（機種依存）
      local val = pad["_00_emu_key"][j];
      foreach (k, flag in params) { // A-rapid
        params[k] = 0;
        if (k >= emukey_table.len())
          continue;

        local mask = emukey_table[k];
        if (val & mask) {
          // ゲット
          params[k] = mask;
        }
      }
    }
  }
}

function SystemDataSettingPad::set_IDs(paramLists_IDs) 
{
  local data = this.get_current_data();
  // IDs
  foreach (i, ID in paramLists_IDs) {
    data["_01_IDs"][i] = ID;
    // printf("setIDs [%d] = %d\n", i, ID);
  }
}

function SystemDataSettingPad::get_IDs() 
{
  local data = this.get_current_data();
  // IDs
  local paramLists_IDs = [];
  for (local player_no = 0; player_no < EmuTaskConst.PLAYER_NUM_MAX; player_no++) {
    paramLists_IDs.append(data["_01_IDs"][player_no]);
    // printf("getIDs [%d] = %d\n", player_no, paramLists_IDs[player_no]);
  }
  return paramLists_IDs;
}

function SystemDataSettingPad::set_ex_data(_index, _value) 
{
  local data = this.get_current_data();
  data["_02_ex_data"][_index] = _value;
}

function SystemDataSettingPad::get_ex_data(_index) 
{
  local data = this.get_current_data();
  return data["_02_ex_data"][_index];
}

function SystemDataSettingPad::set_preset(_index, _value) 
{
  local data = this.get_current_data();
  data["_00_pads"][_index]["_20_preset"] = _value;
}
function SystemDataSettingPad::get_preset(_index) 
{
  local data = this.get_current_data();
  return data["_00_pads"][_index]["_20_preset"];
}

// 設定処理の完了 （コントローラID単独）
function SystemDataSettingPad::complete_only_IDs(_is_update_system = false)
{
  this.copy_struct_value_only_IDs(this.get_backup_data(), this.get_current_data(), SystemDataOpeBitFlag.BOTH); // 巻き戻し用バックアップに保存
  if (_is_update_system) {
    this.update_system_only_IDs();
  }
}
