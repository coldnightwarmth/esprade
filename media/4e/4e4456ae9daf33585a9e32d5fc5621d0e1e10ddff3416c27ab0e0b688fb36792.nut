
class BackupControl extends BackupControlBase {

  static CONFIG_SAVEDATA_STRING_PATH = "system/config/nx_savedata_string.psb";

  function get_save_data_string_path() {
    return CONFIG_SAVEDATA_STRING_PATH;
  }

  function set_segment_info_emu_state(_segment, _title_no = 0, _on_init = false) {
    if ( _on_init ) {
      this._set_list_resource(_segment);
    }
    else {
      if ( "icon" in _segment ) {
        _segment.icon = capture;
      }
    }
    _segment.comment = this.get_join_message_title("statedata_comment");
    // detailはbackup_statedataで指定
  }

  function set_segment_info_emu_replay(_segment, _title_no = 0, _on_init = false) {
    if ( _on_init ) {
      this._set_list_resource(_segment);
    }
    else {
      if ( "icon" in _segment ) {
        _segment.icon = capture;
      }
    }
    _segment.comment = this.get_join_message_title("replaydata_comment");
    // detailはbackup_replaydataで指定
  }

  function _set_list_resource(_segment) {
    local motion_path = conv_checked_path("motion/backup_list.psb");
    if ( motion_path ) {
      local rsc = Resource();
      local font_path   = MENU_MULTI_FONT_PATH;
      rsc.load(font_path, motion_path);
      while (rsc.loading)
        wait();
    
      if ( "listMotionResource" in _segment ) {
      	_segment.listMotionResource = rsc.find(motion_path);
      }
      if ( "listFontResource" in _segment ) {
      	_segment.listFontResource   = rsc.find(font_path);
      }
    }
  }
};
