//----------------------------------------------------------------------
// EmuのSRAM 管理
//----------------------------------------------------------------------

class EmuSram {
  m_psb = null;

  m_sram_image_struct = null;
  m_sram_struct_is_valid = null; 

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor() {
    local struct_sram_image_path = conv_path(STRUCT_SRAM_IMAGE_PATH);
    m_psb = ::util_load_psb_get_by_instance( struct_sram_image_path );
    m_sram_image_struct = Struct( m_psb );
    this._clear_data();
  }

  function _clear_data() {
    m_sram_image_struct.clear();
    m_sram_struct_is_valid = false;
  }

  function apply_to_emu(_emu_task) {
    local ret = false;

    if (!_emu_task || !_emu_task.initialized) 
      return ret;

    local struct_sram = m_sram_image_struct;
    if ( !m_sram_struct_is_valid ) {
      printf("::EmuSRAM.apply_to_emu: falied (SramStructAttr.INVALID), force clear sram ...\n");
      struct_sram = null; // 正規SRAMデータがない場合はSRAM Entriesをクリアする
      // this.load_default_image(); // 反映できてない場合デフォルトのSRAMイメージを読み込む
    }

    ret = _emu_task.CopyStructArray2Sram(struct_sram, true);
    printf("::EmuSRAM.apply_to_emu: (valid=%s) %s\n", m_sram_struct_is_valid, ret ? "success !!" : "falied ...");

    return ret;
  }

  function capture_from_emu(_emu_task) {
    local ret = false;

    if (!_emu_task || !_emu_task.initialized) 
      return ret;

    local struct_sram = m_sram_image_struct;
    ret = _emu_task.CopySram2StructArray(struct_sram, true);
    if (ret)  {
      m_sram_struct_is_valid = true;
    }
    printf("::EmuSRAM.capture_from_emu: %s\n", ret ? "success !!" : "falied ...");

    return ret;
  }

  function reset_with_emu(_emu_task) {
    if (!_emu_task || !_emu_task.initialized) 
      return false;

    _emu_task.CopyStructArray2Sram(null, true);
    _emu_task.reset(false);
    this._clear_data();

    printf("::EmuSRAM.reset_with_emu(): succeeded.\n");

    return true;
  }

  function is_equal_in_emu_task(_emu_task) {
    local struct_sram_emu = Struct( m_psb );
    // emu_taskのSramEntriesからstructへ取り込む(emuから直接取り込むわけではない)
    local res = _emu_task.CopySram2StructArray(struct_sram_emu, false);
    if (res)  {
      return BinaryUtil.IsChangeStructValue(struct_sram_emu, m_sram_image_struct);
    }
    else
      return false;
  }

  //----

  function is_equal(_emu_sram) {
    return !BinaryUtil.IsChangeStructValue(_emu_sram.m_sram_image_struct, m_sram_image_struct);
  }

  function erase() {
    this._clear_data();
  }

  function is_exist_valid_data() {
    return m_sram_struct_is_valid;
  }

  function copy_from(_src_struct_value) {
    local ret = false;

    local dst_struct = m_sram_image_struct;
    local copied = BinaryUtil.CopyStructValue(dst_struct.root["_00_sram_data"], _src_struct_value);
    if (copied)  {
      m_sram_struct_is_valid = true;
      ret = true;
    }
    // printf("::EmuSRAM.copy_from() : %s\n", ret ? "success !!" : "falied ...");
    return ret;
  }

  function copy_to(_dst_struct_value) {
    local ret = false;

    local src_struct = m_sram_image_struct;
    local copied = BinaryUtil.CopyStructValue(_dst_struct_value, src_struct.root["_00_sram_data"]);
    if (copied)  {
      ret = true;
    }
    // printf("::EmuSRAM.copy_to(%s) : %s\n", _dst_struct_value, ret ? "success !!" : "falied ...");
    return ret;
  }

};
