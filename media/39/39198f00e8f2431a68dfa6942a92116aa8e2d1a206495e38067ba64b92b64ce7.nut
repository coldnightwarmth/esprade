class SystemDataPurchaseRecord extends SystemDataValue {
  static DATA_BITS = 8;
};

// 初期化 (購入履歴)
function SystemDataPurchaseRecord::init(param = null)
{
  local data = this.get_current_data();

  for (local i = 0; i < data.len(); i++) {
    data[i] = 0;
  }
}

// データ 補正 (購入履歴)
function SystemDataPurchaseRecord::correct_struct_value(_struct_value) 
{
  // 特になし
}

// データ コピー (購入履歴)
function SystemDataPurchaseRecord::copy_struct_value(data_dst, data_src, filter)
{
  if (filter & this.ope_bit_flag_common()) {
    if ( !BinaryUtil.CopyStructValue(data_dst, data_src) ) {
      while (1) {
        printf("SystemDataPurchseRecord::copy_struct_value failed!\n");
      }
    }
  }
}

// データ 変更チェック (購入履歴)
function SystemDataPurchaseRecord::is_change()
{
  local data_src = this.get_current_data();
  local data_dst = this.get_backup_data();

  if ( BinaryUtil.IsChangeStructValue(data_dst, data_src) ) {
    return this.ope_bit_flag_common();
  }

  return 0;
}

// システムに反映 （購入履歴）
function SystemDataPurchaseRecord::update_system(_param = null)
{
  // （やること無し）
}

// データ Set/Get （購入履歴）
function SystemDataPurchaseRecord::set(dev_id) 
{
  local data = this.get_current_data();
  if ( 0 < dev_id && dev_id <= data.len()*DATA_BITS )  {
    local i = (dev_id-1) / DATA_BITS;
    local j = (dev_id-1) % DATA_BITS;
    data[i] = data[i] | (1 << j);
  }
  else {
    printf("\n\tSystemDataPurchaseRecord::set: dev_id=%s is invalid! (max=%s) \n\n", dev_id, data.len()*DATA_BITS);
  }
}
function SystemDataPurchaseRecord::get(dev_id) 
{
  local data = this.get_current_data();
  local ret = false;
  if ( 0 < dev_id && dev_id <= data.len()*DATA_BITS )  {
    local i = (dev_id-1) / DATA_BITS;
    local j = (dev_id-1) % DATA_BITS;
    if (data[i] & (1 << j)) {
      ret = true;
    }
  }
  else {
    printf("\n\tSystemDataPurchaseRecord::get: dev_id=%s is invalid! (max=%s) \n\n", dev_id, data.len()*DATA_BITS);
  }
  return ret;
}

function SystemDataPurchaseRecord::reset(_is_update_system = false, param = null) 
{
  // 対象外、なにもしない
}

function SystemDataPurchaseRecord::rollback(bUpdateSystem = false) 
{
  // 対象外、なにもしない
}
