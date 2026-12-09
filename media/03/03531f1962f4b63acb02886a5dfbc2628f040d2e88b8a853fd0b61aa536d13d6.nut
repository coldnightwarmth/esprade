class SystemDataWorkRanking extends SystemDataValue {
};

function SystemDataWorkRanking::init(param = null)
{
  local data = this.get_current_data();

  for (local _n = 0; _n < data.len(); _n++) {
    data[_n]["_00_score"]  = 0;
    data[_n]["_01_stage"]  = 0;
    data[_n]["_02_mode"]   = 0;
    data[_n]["_03_chara"]  = 0;
    data[_n]["_04_replay"] = -1;
    data[_n]["_05_extra"]  = 0;
    data[_n]["_06_date"]   = "1900/01/01 00:00";
    if ("_07_soldier" in data[_n]) data[_n]["_07_soldier"] = 0;
    if ("_10_stg1" in data[_n]) for (local _m = 0; _m < data[_n]["_10_stg1"].len(); _m++) data[_n]["_10_stg1"][_m] = 0;
    if ("_10_stg1" in data[_n]) for (local _m = 0; _m < data[_n]["_10_stg1"].len(); _m++) data[_n]["_10_stg1"][_m] = 0;
    if ("_11_stg2" in data[_n]) for (local _m = 0; _m < data[_n]["_11_stg2"].len(); _m++) data[_n]["_11_stg2"][_m] = 0;
    if ("_12_stg3" in data[_n]) for (local _m = 0; _m < data[_n]["_12_stg3"].len(); _m++) data[_n]["_12_stg3"][_m] = 0;
    if ("_13_stg4" in data[_n]) for (local _m = 0; _m < data[_n]["_13_stg4"].len(); _m++) data[_n]["_13_stg4"][_m] = 0;
    if ("_14_stg5" in data[_n]) for (local _m = 0; _m < data[_n]["_14_stg5"].len(); _m++) data[_n]["_14_stg5"][_m] = 0;
    if ("_15_tatk" in data[_n]) for (local _m = 0; _m < data[_n]["_15_tatk"].len(); _m++) data[_n]["_15_tatk"][_m] = 0;
    if ("_07_bit" in data[_n]) data[_n]["_07_bit"] = 0;
    if ("_10_stage" in data[_n]) for (local _m = 0; _m < data[_n]["_10_stage"].len(); _m++) data[_n]["_10_stage"][_m] = 0;
  }
}

function SystemDataWorkRanking::correct_struct_value(_struct_value) 
{
  // なにもしない
}

function SystemDataWorkRanking::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & SystemDataOpeBitFlag.TITLE) {
    for (local _n = 0; _n < data_src.len(); _n++) {
      data_dst[_n]["_00_score"]  = data_src[_n]["_00_score"];
      data_dst[_n]["_01_stage"]  = data_src[_n]["_01_stage"];
      data_dst[_n]["_02_mode"]   = data_src[_n]["_02_mode"];
      data_dst[_n]["_03_chara"]  = data_src[_n]["_03_chara"];
      data_dst[_n]["_04_replay"] = data_src[_n]["_04_replay"];
      data_dst[_n]["_05_extra"]  = data_src[_n]["_05_extra"];
      data_dst[_n]["_06_date"]   =  data_src[_n]["_06_date"];
      if ("_07_soldier" in data_src[_n]) data_dst[_n]["_07_soldier"] =  data_src[_n]["_07_soldier"];
      if ("_10_stg1" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_10_stg1"].len(); _m++) data_dst[_n]["_10_stg1"][_m] = data_src[_n]["_10_stg1"][_m];
      if ("_11_stg2" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_11_stg2"].len(); _m++) data_dst[_n]["_11_stg2"][_m] = data_src[_n]["_11_stg2"][_m];
      if ("_12_stg3" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_12_stg3"].len(); _m++) data_dst[_n]["_12_stg3"][_m] = data_src[_n]["_12_stg3"][_m];
      if ("_13_stg4" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_13_stg4"].len(); _m++) data_dst[_n]["_13_stg4"][_m] = data_src[_n]["_13_stg4"][_m];
      if ("_14_stg5" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_14_stg5"].len(); _m++) data_dst[_n]["_14_stg5"][_m] = data_src[_n]["_14_stg5"][_m];
      if ("_15_tatk" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_15_tatk"].len(); _m++) data_dst[_n]["_15_tatk"][_m] = data_src[_n]["_15_tatk"][_m];
      if ("_07_bit" in data_src[_n]) data_dst[_n]["_07_bit"] =  data_src[_n]["_07_bit"];
      if ("_10_stage" in data_src[_n]) for (local _m = 0; _m < data_src[_n]["_10_stage"].len(); _m++) data_dst[_n]["_10_stage"][_m] = data_src[_n]["_10_stage"][_m];
    }
  }
}

function SystemDataWorkRanking::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();
  local flag = 0;

  for (local _n = 0; _n < data_src.len(); _n++) {
    if (data_dst[_n]["_00_score"] != data_src[_n]["_00_score"] ||
        data_dst[_n]["_05_extra"] != data_src[_n]["_05_extra"] ){
      flag = 1;
      break;
    }
  }

  return flag;
}

function SystemDataWorkRanking::update_system(param = null) 
{
  local data = this.get_current_data();
}

function SystemDataWorkRanking::capture_system() 
{
  local data = this.get_current_data();
}

// ====

function SystemDataWorkRanking::set_score(_n, _score) 
{
  local data = this.get_current_data();
  data[_n]._00_score = _score;
}

function SystemDataWorkRanking::get_score(_n) 
{
  local data = this.get_current_data();

  return data[_n]._00_score;
}

function SystemDataWorkRanking::set_stage(_n, _stage) 
{
  local data = this.get_current_data();
  data[_n]._01_stage = _stage;
}

function SystemDataWorkRanking::get_stage(_n) 
{
  local data = this.get_current_data();

  return data[_n]._01_stage;
}

function SystemDataWorkRanking::set_mode(_n, _mode) 
{
  local data = this.get_current_data();
  data[_n]._02_mode = _mode;
}

function SystemDataWorkRanking::get_mode(_n) 
{
  local data = this.get_current_data();

  return data[_n]._02_mode;
}

function SystemDataWorkRanking::set_chara(_n, _chara) 
{
  local data = this.get_current_data();
  data[_n]._03_chara = _chara;
}

function SystemDataWorkRanking::get_chara(_n) 
{
  local data = this.get_current_data();

  return data[_n]._03_chara;
}

function SystemDataWorkRanking::set_replay(_n, _replay) 
{
  local data = this.get_current_data();
  data[_n]._04_replay = _replay;
}

function SystemDataWorkRanking::get_replay(_n) 
{
  local data = this.get_current_data();

  return data[_n]._04_replay;
}

function SystemDataWorkRanking::set_extra(_n, _extra) 
{
  local data = this.get_current_data();
  data[_n]._05_extra = _extra;
}

function SystemDataWorkRanking::get_extra(_n) 
{
  local data = this.get_current_data();

  return data[_n]._05_extra;
}

function SystemDataWorkRanking::set_date(_n, _date) 
{
  local data = this.get_current_data();

  data[_n]["_06_date"] = _date;
}

function SystemDataWorkRanking::get_date(_n) 
{
  local data = this.get_current_data();

  return data[_n]._06_date;
}

function SystemDataWorkRanking::set_soldier(_n, _soldier) 
{
  local data = this.get_current_data();

  if ("_07_soldier" in data[_n]) data[_n]["_07_soldier"] = _soldier;
}

function SystemDataWorkRanking::get_soldier(_n) 
{
  local data = this.get_current_data();

  if ("_07_soldier" in data[_n])
    return data[_n]._07_soldier;

  return 0;  
}

function SystemDataWorkRanking::set_bit(_n, _bit) 
{
  local data = this.get_current_data();

  if ("_07_bit" in data[_n]) data[_n]["_07_bit"] = _bit;
}

function SystemDataWorkRanking::get_bit(_n) 
{
  local data = this.get_current_data();

  if ("_07_bit" in data[_n])
    return data[_n]._07_bit;

  return 0;  
}

function SystemDataWorkRanking::set_stagescore(_n, _stg, _score) 
{
  local data = this.get_current_data();
  local name = [ "_10_stg1", "_11_stg2", "_12_stg3", "_13_stg4", "_14_stg5", "_15_tatk" ];

  for (local i = 0; i < 6; i++) data[_n][name[_stg]][i] = _score[i];
}

function SystemDataWorkRanking::get_stagescore(_n, _stg) 
{
  local data = this.get_current_data();
  local score = 0;

  switch(_stg) {
    case 0: score = data[_n]._10_stg1; break;
    case 1: score = data[_n]._11_stg2; break;
    case 2: score = data[_n]._12_stg3; break;
    case 3: score = data[_n]._13_stg4; break;
    case 4: score = data[_n]._14_stg5; break;
    case 5: score = data[_n]._15_tatk; break;
    default: break;
  }

  return score;
}

function SystemDataWorkRanking::set_record(_idx, _score, _stage, _mode, _chara, _replay, _extra, _date) 
{
  local data = this.get_current_data();
  local _n, _m;

  _m = _idx + 10;
  for (_n = _idx; _n < _m; _n++) {
    if (data[_n]["_00_score"] < _score) {
      break;
    }
  }

  /// XXX isshiki 登録前確認用
  if (false) {
    printf("\t>>> befor rankng : %d\n", _idx);
    this.dump_ranking(_idx, _m);
  }

  if (_n < _m) {
    printf("\t>>> rank in record : %d\n", _n + 1);
    for (local _l = _m - 1; _l > _n; _l--) {
      data[_l]["_00_score"]  = data[_l - 1]["_00_score"];
      data[_l]["_01_stage"]  = data[_l - 1]["_01_stage"];
      data[_l]["_02_mode"]   = data[_l - 1]["_02_mode"] ;
      data[_l]["_03_chara"]  = data[_l - 1]["_03_chara"] ;
      data[_l]["_04_replay"] = data[_l - 1]["_04_replay"];
      data[_l]["_05_extra"]  = data[_l - 1]["_05_extra"];
      data[_l]["_06_date"]   = data[_l - 1]["_06_date"];
    }
    data[_n]["_00_score"]  = _score;
    data[_n]["_01_stage"]  = _stage;
    data[_n]["_02_mode"]   = _mode;
    data[_n]["_03_chara"]  = _chara;
    data[_n]["_04_replay"] = _replay;
    data[_n]["_05_extra"]  = _extra;
    data[_n]["_06_date"]   = _date;
    this.dump_ranking(_idx, _m);
  }

}

function SystemDataWorkRanking::set_record_feveron(_idx, _score, _stage, _mode, _chara, _soldier, _replay, _extra, _date, _stg_score) 
{
  local data = this.get_current_data();
  local _n, _m;

  _m = _idx + 10;
  for (_n = _idx; _n < _m; _n++) {
    if (data[_n]["_00_score"] < _score) {
      break;
    }
  }

  /// XXX isshiki 登録前確認用
  if (false) {
    printf("\t>>> befor rankng : %d\n", _idx);
    this.dump_ranking(_idx, _m);
  }

  if (_n < _m) {
    printf("\t>>> rank in record : %d\n", _n + 1);
    for (local _l = _m - 1; _l > _n; _l--) {
      data[_l]["_00_score"]  = data[_l - 1]["_00_score"];
      data[_l]["_01_stage"]  = data[_l - 1]["_01_stage"];
      data[_l]["_02_mode"]   = data[_l - 1]["_02_mode"] ;
      data[_l]["_03_chara"]  = data[_l - 1]["_03_chara"] ;
      data[_l]["_04_replay"] = data[_l - 1]["_04_replay"];
      data[_l]["_05_extra"]  = data[_l - 1]["_05_extra"];
      data[_l]["_06_date"]   = data[_l - 1]["_06_date"];
      if ("_07_soldier" in data[_l]) data[_l]["_07_soldier"] = data[_l - 1]["_07_soldier"];
      if ("_10_stg1" in data[_l]) for (local _o = 0; _o < data[_l]["_10_stg1"].len(); _o++) data[_l]["_10_stg1"][_o] = data[_l - 1]["_10_stg1"][_o];
      if ("_11_stg2" in data[_l]) for (local _o = 0; _o < data[_l]["_11_stg2"].len(); _o++) data[_l]["_11_stg2"][_o] = data[_l - 1]["_11_stg2"][_o];
      if ("_12_stg3" in data[_l]) for (local _o = 0; _o < data[_l]["_12_stg3"].len(); _o++) data[_l]["_12_stg3"][_o] = data[_l - 1]["_12_stg3"][_o];
      if ("_13_stg4" in data[_l]) for (local _o = 0; _o < data[_l]["_13_stg4"].len(); _o++) data[_l]["_13_stg4"][_o] = data[_l - 1]["_13_stg4"][_o];
      if ("_14_stg5" in data[_l]) for (local _o = 0; _o < data[_l]["_14_stg5"].len(); _o++) data[_l]["_14_stg5"][_o] = data[_l - 1]["_14_stg5"][_o];
      if ("_15_tatk" in data[_l]) for (local _o = 0; _o < data[_l]["_15_tatk"].len(); _o++) data[_l]["_15_tatk"][_o] = data[_l - 1]["_15_tatk"][_o];
    }
    data[_n]["_00_score"]  = _score;
    data[_n]["_01_stage"]  = _stage;
    data[_n]["_02_mode"]   = _mode;
    data[_n]["_03_chara"]  = _chara;
    data[_n]["_04_replay"] = _replay;
    data[_n]["_05_extra"]  = _extra;
    data[_n]["_06_date"]   = _date;
    if ("_07_soldier" in data[_n]) data[_n]["_07_soldier"] = _soldier;
    if (_stg_score) {
      if ("_10_stg1" in data[_n]) for (local _o = 0; _o < data[_n]["_10_stg1"].len(); _o++) data[_n]["_10_stg1"][_o] = _stg_score[0][_o];
      if ("_11_stg2" in data[_n]) for (local _o = 0; _o < data[_n]["_11_stg2"].len(); _o++) data[_n]["_11_stg2"][_o] = _stg_score[1][_o];
      if ("_12_stg3" in data[_n]) for (local _o = 0; _o < data[_n]["_12_stg3"].len(); _o++) data[_n]["_12_stg3"][_o] = _stg_score[2][_o];
      if ("_13_stg4" in data[_n]) for (local _o = 0; _o < data[_n]["_13_stg4"].len(); _o++) data[_n]["_13_stg4"][_o] = _stg_score[3][_o];
      if ("_14_stg5" in data[_n]) for (local _o = 0; _o < data[_n]["_14_stg5"].len(); _o++) data[_n]["_14_stg5"][_o] = _stg_score[4][_o];
      if ("_15_tatk" in data[_n]) for (local _o = 0; _o < data[_n]["_15_tatk"].len(); _o++) data[_n]["_15_tatk"][_o] = _stg_score[5][_o];
    }
    this.dump_ranking(_idx, _m);
  }

}

function SystemDataWorkRanking::set_record_mahodss(_idx, _score, _stage, _mode, _chara, _bit, _replay, _extra, _date, _stg_score = null) 
{
  local data = this.get_current_data();
  local _n, _m;

  _m = _idx + 10;
  for (_n = _idx; _n < _m; _n++) {
    if (data[_n]["_00_score"] < _score) {
      break;
    }
  }

  /// XXX isshiki 登録前確認用
  if (false) {
    printf("\t>>> befor rankng : %d\n", _idx + 1);
    this.dump_ranking(_idx, _m);
  }

  if (_n < _m) {
    printf("\t>>> rank in record : %d\n", _n + 1);
    for (local _l = _m - 1; _l > _n; _l--) {
      data[_l]["_00_score"]  = data[_l - 1]["_00_score"];
      data[_l]["_01_stage"]  = data[_l - 1]["_01_stage"];
      data[_l]["_02_mode"]   = data[_l - 1]["_02_mode"] ;
      data[_l]["_03_chara"]  = data[_l - 1]["_03_chara"] ;
      data[_l]["_04_replay"] = data[_l - 1]["_04_replay"];
      data[_l]["_05_extra"]  = data[_l - 1]["_05_extra"];
      data[_l]["_06_date"]   = data[_l - 1]["_06_date"];
      if ("_07_bit" in data[_l]) data[_l]["_07_bit"] = data[_l - 1]["_07_bit"];
      if ("_10_stage" in data[_l]) for (local _o = 0; _o < data[_l]["_10_stage"].len(); _o++) data[_l]["_10_stage"][_o] = data[_l - 1]["_10_stage"][_o];
    }
    data[_n]["_00_score"]  = _score;
    data[_n]["_01_stage"]  = _stage;
    data[_n]["_02_mode"]   = _mode;
    data[_n]["_03_chara"]  = _chara;
    data[_n]["_04_replay"] = _replay;
    data[_n]["_05_extra"]  = _extra;
    data[_n]["_06_date"]   = _date;
    if ("_07_bit" in data[_n]) data[_n]["_07_bit"] = _bit;
    if (_stg_score) {
      if ("_10_stage" in data[_n]) for (local _o = 0; _o < data[_n]["_10_stage"].len(); _o++) data[_n]["_10_stage"][_o] = _stg_score[0][_o];
    }
    this.dump_ranking(_idx, _m);
  }

}

function SystemDataWorkRanking::get_rankmax(_idx)
{
  local data = this.get_current_data();
  local ret = 0;
  local _m = _idx + getLocalEntryMax();

  for (local _n = _idx; _n < _m; _n++) {
    if (data[_n]["_00_score"] == 0) break;
    ret++;
  }

  return ret;
}

function SystemDataWorkRanking::dump_ranking(_idx, _max) 
{
  local data = this.get_current_data();

  for (local _n = _idx; _n < _max; _n++) {
    printf("%3d:%010d %2d %02x %03x %02x, %08x %s\n", _n + 1, data[_n]["_00_score"], data[_n]["_01_stage"],  data[_n]["_02_mode"], data[_n]["_03_chara"], data[_n]["_04_replay"], data[_n]["_05_extra"], data[_n]["_06_date"]);
  }
}

function SystemDataWorkRanking::delete_record(_ship, _score, _date) 
{
  local data = this.get_current_data();
  local _n, _m;

  printf("search record (%02x, %08d, %s)\n", _ship, _score, _date);

  _n = -1;
  for (local _l = 0; _l < (4 * 10 * 4); _l++) {
    if (data[_l]["_03_chara"] != _ship)  continue;
    if (data[_l]["_00_score"] != _score) continue;
    if (data[_l]["_06_date"]  != _date)  continue;
    _n = _l;
    printf("found record : %d\n", _n + 1);
    break;
  }

  if (_n >= 0) {
    _m = ((_n / 10) * 10) + 10;
    printf("sort record : %d to %d\n", _n, _m);
    for (local _l = _n; _l < _m - 1; _l++) {
      data[_l]["_00_score"]  = data[_l + 1]["_00_score"];
      data[_l]["_01_stage"]  = data[_l + 1]["_01_stage"];
      data[_l]["_02_mode"]   = data[_l + 1]["_02_mode"] ;
      data[_l]["_03_chara"]  = data[_l + 1]["_03_chara"] ;
      data[_l]["_04_replay"] = data[_l + 1]["_04_replay"];
      data[_l]["_05_extra"]  = data[_l + 1]["_05_extra"];
      data[_l]["_06_date"]   = data[_l + 1]["_06_date"];
      if ("_07_soldier" in data[_n]) data[_n]["_07_soldier"] = _soldier;
      if ("_07_bit" in data[_l]) data[_l]["_07_bit"] = data[_l + 1]["_07_bit"];
      if ("_10_stage" in data[_l]) for (local _o = 0; _o < data[_l]["_10_stage"].len(); _o++) data[_l]["_10_stage"][_o] = data[_l + 1]["_10_stage"][_o];
    }
    data[_m - 1]["_00_score"] = 0;
  }


  return _n >= 0 ? true : false;
}

