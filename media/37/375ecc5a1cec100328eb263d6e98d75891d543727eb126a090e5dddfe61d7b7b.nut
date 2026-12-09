//----------------------------------------------------------------------
// リーダーボード
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_mode_leaderboard <- ResourceCache();

// ----

class RankingListMenuBase extends DlgMenuFrameBase {

  function _set_coord_cursor(_index) {
    cursorLeft.setCoord( this._cursor_coord_x_left(_index),  this._cursor_coord_y(_index));
    cursorRight.setCoord(this._cursor_coord_x_right(_index), this._cursor_coord_y(_index));
  }

  function _animate_coord_cursor(_nextIndex) {
    local frameCount = 10;
    if (moveInterval < frameCount){
      frameCount = 0;
    }
    moveInterval = 0;

    cursorLeft.animateCoord( this._cursor_coord_x_left(_nextIndex),  this._cursor_coord_y(_nextIndex), frameCount, -2);
    cursorRight.animateCoord(this._cursor_coord_x_right(_nextIndex), this._cursor_coord_y(_nextIndex), frameCount, -2);
  }

};

// ----

// リーダーボードエントリー詳細表示

enum RankingDetailItem {
  NAME      = 0,
  REPLAY    = 1,
  BACK      = 2,
  NUM_INDEX = 3,
};

class RankingDetailMenuFrame extends RankingListMenuBase {
  static m_width                = 704;
  static m_height               = 384;
  static m_header_h             = 80;
  static m_item_h               = 40;
  static m_record_date_offset_y = 64;
  static m_arrow_margin         = 30;

  m_list_num       = 0;
  m_ranking_id     = 0;
  m_entry_info     = null;
  m_indicators     = null;
  m_menu_list      = null;

  function _cursor_coord_x_left(_index) {
    return m_menu_list[_index].indicator.left - m_arrow_margin;
    return frame_x;
  }
  function _cursor_coord_x_right(_index) {
    return m_menu_list[_index].indicator.right + m_arrow_margin;
    return frame_x + frame_w;
  }
  function _cursor_coord_y(_index) {
    return this._get_coord_y_by_index(_index) + m_item_h/2;
  }


  function _init(_parent_menu, _ranking_id, _entryInfo) {
    frame_w = m_width;
    frame_h = m_height;
    frame_x = -m_width/2;
    frame_y = -m_height/2;
    m_ranking_id = _ranking_id;
    m_entry_info  = _entryInfo;

    m_indicators = {};
    local font_path = multi_font_path;
    local indicator = IndicatorFitMaxWidth(layer, rsc.find(font_path), m_width);
    local player_name_caption = ::get_item_string("MenuItemText__LEADERBOARDS_DETAIL_PLAYER_NAME");
    local player_name_str = player_name_caption != "" ? format("%s %s", get_item_string("MenuItemText__LEADERBOARDS_DETAIL_PLAYER_NAME"), m_entry_info.m_player_name) : m_entry_info.m_player_name;
    indicator.print( player_name_str );
    indicator.setCoord(frame_x, frame_y);
    m_indicators.player_name <- indicator;

    local indicator = IndicatorFitMaxWidth(layer, rsc.find(font_path), m_width);
    indicator.print( format("%s %s", get_item_string("MenuItemText__LEADERBOARDS_DETAIL_RECORD_DATE"), m_entry_info.m_record_date) );
    indicator.setCoord(frame_x, frame_y + m_record_date_offset_y);
    m_indicators.recored_date <- indicator;

    m_menu_list = [];
    local indicator = Indicator(layer, rsc.find(font_path));
    local key = "MenuItemText__LEADERBOARDS_DETAIL_PROFILE";
    m_menu_list.append( {indicator = indicator, enable = true, key = key} );
    indicator.print( get_item_string(key) );
    
    local indicator = Indicator(layer, rsc.find(font_path));
    local key = "MenuItemText__LEADERBOARDS_DETAIL_DOWNLOAD";
    local replay_enable = _parent_menu.is_prohibit_download() ? false : m_entry_info.m_has_attachment;
    m_menu_list.append( {indicator = indicator, enable = replay_enable, key = key, grayout = ::util_is_trial_version() } );
    indicator.print( get_item_string(key) );

    local indicator = Indicator(layer, rsc.find(font_path));
    local key = "MenuItemText__COMMON_BACK";
    m_menu_list.append( {indicator = indicator, enable = true, key = key} );
    indicator.print( get_item_string(key) );

    for (local no = 0; no < m_menu_list.len(); no++) {
      m_menu_list[no].indicator.setCoord(frame_x + m_width/2 - m_menu_list[no].indicator.width/2, this._get_coord_y_by_index(no));
    }

    m_list_num = m_menu_list.len();
    index = replay_enable ? RankingDetailItem.REPLAY :  RankingDetailItem.BACK; 

    // カーソル作成
    this._create_cursor();
    this._set_coord_cursor(index);
  }

  function _get_coord_y_by_index(_index) {
    return frame_y + m_header_h + (_index + 1) * (m_height - m_header_h)/(RankingDetailItem.NUM_INDEX+1);
  }
  
  function _set_indicator_visible(_visible) {
    foreach (indicator in m_indicators) {
      indicator.visible = _visible;
    }

    foreach (menu_list in m_menu_list) {
      menu_list.indicator.visible = (_visible && menu_list.enable);
      menu_list.indicator.fontColor = "grayout" in menu_list && menu_list["grayout"] ? 0x808080ff : 0xffffffff;
      menu_list.indicator.print( get_item_string(menu_list.key) );
    }
  }

  function _open(_parent_menu) {
    layer.visible = true;

    local param = _parent_menu.get_leaderboard_param();
    frame = DialogFrame(layer, param["detail_motion_chara"], param["detail_motion_label"], frame_x, frame_y, frame_w, frame_h);
    frame.setAnimateFrame(FRAME_LEADERBOARD_ZOOM);
    this._update_coord();
    frame.open();

    // キーリピート 設定
    this._push_key_repeat(KEY.LEFT | KEY.RIGHT | KEY.UP | KEY.DOWN);

    this._set_indicator_visible(true);
    this._visible_cursor(true); 
  }

  function _close() {
    this._visible_cursor(false); 
    this._set_indicator_visible(false);

    if (!frame)
      return;

    this._pop_key_repeat();      // キーリピートを解除
    frame.close(); // フレーム消去
    frame = null;

    layer.visible = false;
  }

  function _show_player_property(_parent_menu) {
    local result = _parent_menu.get_ranking_manager().showPlayerProperty(m_entry_info);
  }

  function _download_replay(_session, _parent_menu) {
    ::is_backup_free_space_ok([BackupSegmentTypes.EMU_REPLAY1]); // specによってはセーブに必要な容量があるかチェックして警告
    local replay_data_downloaded = _parent_menu.download_replay_get_data(m_ranking_id, m_entry_info);
    if (replay_data_downloaded) {
      local last_fatal = _session.get_signout_is_fatal();
      _session.set_signout_is_fatal(false);

      local replay_struct = get_backup_struct(BackupSegmentTypes.EMU_REPLAY1);
      BinaryUtil.Struct2Struct(replay_struct, replay_data_downloaded);
      if ( !m_entry_info.m_is_mine ) {
        replay_struct.root._01_added_value._07_bitflag = replay_struct.root._01_added_value._07_bitflag | BackupReplaydataBitFlag.DISABLE_SNS;
      }

      this.set_menu_visible_recursive(_parent_menu, false);
      local replay_success = false;
      {
        local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
        local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_REPLAY");
        local last_regionTag = ::get_last_request_re_init_emulator_regionTag(); // XXX タイトル切替直後等ではemulator再初期化前の可能性があるのでrequestを使用
        local state_struct = ::get_backup_struct(BackupSegmentTypes.EMU_STATE);
        ::g_emu_task.CaptureStateDataStruct(state_struct);

        replay_success = ::play_rankingattack_replay(true);

        ::request_re_init_emulator(last_regionTag);
        ::re_init_emulator();  // 必要ならemulatorを再初期化
        ::g_emu_task.ApplyStateDataStruct(state_struct, false);
      }
      wait(10);
      this.set_menu_visible_recursive(_parent_menu, true);

      if ( replay_success && (! ::get_backup_is_disabled()) && confirm_dialog("NoticeMsg__RANKING_REPLAY_SAVE_CONFIRM") ) 
        ::save_replay_data();

      _session.set_signout_is_fatal(last_fatal);
      return true;
    }
    else
      return false;
  }

  function set_menu_visible_recursive(_parent_menu, _visible) {
    layer.visible = _visible;
    _parent_menu.set_menu_visible_recursive(_visible);
  }

  function _mainloop(_session, _parent_menu, _info_frame) {
    local game_exit = 0;
    local exit = false;
    do {
      if ( game_exit = _session.wait_check() ) {
        break;
      }
      else if ( input.keyPressed(KEY.B) ) {
        ::g_menu_sound.on_back();
        exit = true;
      }
      else if (input.keyPressed(KEY.A)) {
        ::g_menu_sound.on_enter();
        if ( "grayout" in m_menu_list[index] && m_menu_list[index]["grayout"] ) {
          letsbuy_dialog("NoticeMsg__LETS_BUY_6");
          m_menu_list[index]["grayout"] = ::util_is_trial_version();
          this._set_indicator_visible(true);
          if ( ::util_is_trial_version() )
            continue;
        }
        exit = this._decide(_session, _parent_menu);
      }
      else {
        this._move_check();
      }

      _info_frame.draw();

      wait(0);
    } while (!exit);

    return game_exit;
  }

  function _decide(_session, _parent_menu) {
    local exit = false;

    switch (index) {
    case RankingDetailItem.NAME:
      this._show_player_property(_parent_menu);
      break;

    case RankingDetailItem.REPLAY:
      if ( !m_entry_info.m_is_mine && !_parent_menu.get_ranking_manager().isPermittedDownloadAttachmentData(m_entry_info) ) {
        result_dialog( "NoticeMsg__RANKING_LEADER_BOARD_DOWNLOAD_REPLAY_RESTRICTED" );
        ::g_menu_sound.on_ng();
      }
      else if ( false == this._download_replay(_session, _parent_menu) ) {
        ::g_menu_sound.on_ng();
        exit = true; // リプレイロードに失敗したら、詳細を閉じる
      }
      break;

    case RankingDetailItem.BACK:
      exit = true;
      break;
    }
    return exit;
  }

  function _move_check() {
    local newIndex = index;
    if (input.keyPressed(KEY.UP)) {
      do {
        if (--newIndex < 0) 
          newIndex = m_list_num > 0 ? m_list_num - 1 : 0;
      } while ( !m_menu_list[newIndex].enable );
    }
    else if (input.keyPressed(KEY.DOWN)) {
      do {
        if (++newIndex > m_list_num - 1) 
          newIndex = 0;
      } while ( !m_menu_list[newIndex].enable );
    }

    this._poll_cursor();  // カーソル用ポーリング

    // 更新があったらカーソル移動
    if (index != newIndex) {
      index = newIndex;
      ::g_menu_sound.on_move_cursor();  // SE再生
      this._animate_coord_cursor(index);  // カーソル移動
    }
  }

  // 詳細表示メインループ
  function mainloop(_session, _parent_menu, _info_frame, _ranking_id, _entryInfo) {

    _info_frame.set(null, "GuideBody__MENU_SETTING_0");

    this._init(_parent_menu, _ranking_id, _entryInfo);
    this._open(_parent_menu);
    local game_exit = this._mainloop(_session, _parent_menu, _info_frame);
    this._close();

    return game_exit;
  }

};

// ----

// リーダーボード用ランキングリスト表示

enum RankingListItem {
  ITEM_HAS_REPLAY,
  ITEM_RANKING_NO,
  ITEM_SCORE,
  ITEM_SUB_KIND,
  ITEM_PLAYER_NAME,
  NUM_ITEM,
};

class RankingMenuFrame extends RankingListMenuBase {
  static m_pos_y               = -140;
  static m_header_h            = 96;
  static m_item_h              = 40;
  static m_cursor_offset_x     = 64;
  static m_list_max_num        = 10;
  static m_list_item_offset_x  = 112;
  static m_total_offset_x      = 0;
  static m_total_offset_y      = 8;
  static m_page_offset_y       = 8;
  static m_item_right_offset_x = -32; // 右寄で表示する場合の開始位置

  m_indicatorList       = null;
  m_indicatorTotal      = null;
  m_indicatorPage       = null;
  m_indicatorNoEntry    = null;
  m_indicatorItemName   = null;
  m_itemRightList       = null;
  m_replay_data_cache   = null;
  m_list_num            = 10;
  m_player_filter       = null;
  m_parent_mode_frame   = null;
  m_config              = null;
  m_start_no            = 1;
  m_top_entry_index     = 0;
  m_entry_info          = null;
  m_total_entries       = 0;
  m_page_no             = 0;
  m_page_num            = 0;
  m_control_ui_visible  = false;
  m_motion              = {
    location_bar = null,
    page_minus   = null,
    page_plus    = null,
  };
  m_parent_menu         = null;
  m_struct_resource     = null;
  m_game_exit           = false;

  function _cursor_coord_x_left(_index) {
    return frame_x           + m_cursor_offset_x;
  }
  function _cursor_coord_x_right(_index) {
    return frame_x + frame_w - m_cursor_offset_x;
  }
  function _cursor_coord_y(_index) {
    return frame_y + m_header_h + m_item_h*_index + m_item_h/2;
  }


  function _set_ranking_item(_listIndex, _entryInfo) {
    for (local itemNo = 0; itemNo <  m_indicatorList[_listIndex].len(); itemNo++) {
      local indicator = m_indicatorList[_listIndex][itemNo];
      local color = 0xffffffff;
      if ( _entryInfo.m_is_mine ) {
        local param = this.get_leaderboard_param();
        if ( "font_color_mine" in param["list_item"][itemNo] ) {
          color = param["list_item"][itemNo]["font_color_mine"];
        }
        else {
          color = 0xffff80ff;
        }
      }
      indicator.setFontColor( color );
      switch (itemNo) {
      case RankingListItem.ITEM_HAS_REPLAY:
        indicator.print( _entryInfo.m_has_attachment ? ::get_item_string("MenuItemText__LEADERBOARDS_HAS_REPLAY_ATTACHMENT", icon_code) : "" );
        break;

      case RankingListItem.ITEM_RANKING_NO:
        indicator.print( ::string_half_space_to_wide_space(format("%7d", _entryInfo.m_ranking_no)) );
        break;

      case RankingListItem.ITEM_SCORE:
        local title_control = TitleLeaderboardControl();
        indicator.print( title_control.get_score_string(::get_rankingattack_kind_kind(this._get_kind()), _entryInfo.m_score, 2) );
        indicator.setRight(m_itemRightList[itemNo]);
        break;
        
      case RankingListItem.ITEM_SUB_KIND:
        indicator.print( this._get_ranking_item_sub_kind_string(_entryInfo) );
        break;

      case RankingListItem.ITEM_PLAYER_NAME:
        indicator.print( _entryInfo.m_player_name );
        break;
      }
    }
  }

  function _get_ranking_item_sub_kind_string(_entryInfo) {
    if ( ::has_rankingattack_kind_sub( this._get_kind() ) && (LEADERBOARD_COLUMN_ID_SUB_KIND in _entryInfo.m_columns) ) {
      return ::get_rankingattack_sub_kind_text( this._get_kind(), _entryInfo.m_columns[ LEADERBOARD_COLUMN_ID_SUB_KIND ] );
    }
    else
      return "";
  }

  // 初期化
  function init(_parent_menu, _motion_resource, _struct_resource) {
    m_parent_menu     = _parent_menu.weakref();
    m_struct_resource = _struct_resource;

    frame_w = m_parent_menu.m_param["list_width"];
    frame_h = m_header_h + m_item_h*m_list_max_num;
    frame_x = - frame_w / 2;
    frame_y = m_pos_y;
    index = 0;
    local param = this.get_leaderboard_param();
    frame = DialogFrame(layer, param["list_motion_chara"], param["list_motion_label"], frame_x, frame_y, frame_w, frame_h);
    frame.setAnimateFrame(FRAME_LEADERBOARD_ZOOM);

    this._init_ranking_list();
    this._init_indicator();
    this._init_list_motion(_motion_resource);

    // カーソル作成
    this._create_cursor();
    this._set_coord_cursor(index);
  }

  // 開く
  function open(_is_wait) {
    layer.visible = true;

    this._update_coord();
    frame.open(_is_wait);
  }

  function _show_indicator() {
    for (local i = 0; i < m_list_max_num; i++) {
      foreach (indicator in m_indicatorList[i]) {
        indicator.visible = true
      }
    }
    for (local itemNo = 0; itemNo < RankingListItem.NUM_ITEM; itemNo++) {
      if (m_indicatorItemName[itemNo]) {
        m_indicatorItemName[itemNo].visible = true;
      }
    }
    m_indicatorTotal.visible = true;
    m_indicatorPage.visible = true;
  }
  function _hide_indicator(_start_no = 0) {
    for (local i = _start_no; i < m_list_max_num; i++) {
      foreach (indicator in m_indicatorList[i]) {
        indicator.visible = false;
      }
    }
    if (0 == _start_no ) {
      for (local itemNo = 0; itemNo < RankingListItem.NUM_ITEM; itemNo++) {
        if (m_indicatorItemName[itemNo]) {
          m_indicatorItemName[itemNo].visible = false;
        }
      }
      m_indicatorTotal.visible   = false;
      m_indicatorPage.visible    = false;
      m_indicatorNoEntry.visible = false;
    }
  }
  function _show_entry_indicator(_on_error = false) {
    this._show_indicator();
    this._hide_indicator(m_list_num);
    m_indicatorNoEntry.visible = (0 == m_list_num) && !_on_error;
  }


  // 閉じる
  function close(_is_wait) {
    if (!frame)
      return;

    this._set_control_ui_visible(false);  // UI操作系のmotionを非表示
    this._hide_indicator();               // インジケーターを全て非表示

    frame.close(_is_wait); // フレーム消去
  }

  function _init_ranking_list() {
    m_indicatorList = [];
    m_itemRightList = [];
    for (local listNo = 0; listNo < m_list_max_num; listNo++) {
      local itemIndicatorList = [];
      local x = m_list_item_offset_x;
      for (local itemNo = 0; itemNo < RankingListItem.NUM_ITEM; itemNo++) {
        local font = null;
        switch (itemNo) {
        case RankingListItem.ITEM_RANKING_NO:
        case RankingListItem.ITEM_SCORE:
          font = s_rsc_mode_leaderboard.get(conv_path(MENU_FIXED_FONT_PATH));
          break;
        default:
          font = rsc.find(multi_font_path);
          break;
        }
        local indicator = Indicator(layer, font);
        indicator.setCoord(frame_x + x, frame_y + m_header_h + m_item_h*listNo);
        itemIndicatorList.append(indicator);
        x += this.get_leaderboard_param()["list_item"][itemNo]["width"];
        if (listNo == 0) {
          m_itemRightList.append( frame_x + x + m_item_right_offset_x );
        }
      }
      m_indicatorList.append(itemIndicatorList);
    }
  }

  function _init_indicator() {
    local font_path = multi_font_path;
    m_indicatorTotal = Indicator(layer, rsc.find(font_path));
    m_indicatorTotal.setCoord(frame_x + m_total_offset_x, frame_y + m_total_offset_y);
    m_indicatorPage  = Indicator(layer, rsc.find(font_path));
    m_indicatorPage.setTop(frame_y + m_page_offset_y);
    m_indicatorNoEntry = Indicator(layer, rsc.find(font_path));
    m_indicatorNoEntry.print( get_item_string("MenuInfoMsg__LEADER_BOARD_NO_ENTRY") );
    m_indicatorNoEntry.setCoord(frame_x + frame_w/2 - m_indicatorNoEntry.width/2, frame_y + frame_h/2 - m_item_h/2);

    m_indicatorItemName = [];
    local param = this.get_leaderboard_param();
    local x = m_list_item_offset_x;
    for (local itemNo = 0; itemNo < RankingListItem.NUM_ITEM; itemNo++) {
      if ( "list_show_item_name" in param && param["list_show_item_name"] ) {
        local font_path = multi_font_path;
        local indicator = Indicator(layer, rsc.find(font_path));
        local item_x = frame_x + x;
        local item_w = param["list_item"][itemNo]["width"]
        indicator.print( ::get_item_string(param["list_item"][itemNo]["text"], icon_code) );
        if ( "align" in param["list_item"][itemNo] ) {
          switch ( param["list_item"][itemNo]["align"] ) {
          case "center": item_x += (item_w - indicator.getWidth())/2; break;
          case "right" : item_x += (item_w - indicator.getWidth());   break;
          }
        }
        indicator.setCoord(item_x, frame_y + m_header_h - m_item_h);
        x += item_w;
        m_indicatorItemName.append(indicator);
      }
      else {
        m_indicatorItemName.append(null);
      }
    }
  }

  function _init_list_motion( _motion_resource ) {
    layer.registerMotionResource( _motion_resource ); // レイヤにモーションリソースを登録
    local param = this.get_leaderboard_param();
    if ( "list_show_location_bar" in param && param["list_show_location_bar"] ) {
      m_motion.location_bar = Motion(layer);
      m_motion.location_bar.chara  = "location_bar";
      m_motion.location_bar.motion = "stand";
      m_motion.location_bar.setCoord( frame_x + frame_w/2, frame_y + m_item_h + (m_header_h - m_item_h)/2  );
      m_motion.location_bar.setSpeed(0);
    }

    m_motion.page_minus = Motion(layer);
    m_motion.page_minus.chara  = "page_minus";
    m_motion.page_minus.motion = "stand";
    m_motion.page_minus.setCoord( frame_x,          frame_y + frame_h/2 );

    m_motion.page_plus = Motion(layer);
    m_motion.page_plus.chara  = "page_plus";
    m_motion.page_plus.motion = "stand";
    m_motion.page_plus.setCoord( frame_x + frame_w, frame_y + frame_h/2 );
  }

  function _set_control_ui_pause(_pause) {
    local speed = _pause ? 0.0 : 1.0;
    m_motion.page_plus.setSpeed(speed);
    m_motion.page_minus.setSpeed(speed);
    this._set_cursor_animation_speed(speed);
  }

  function _set_control_ui_visible(_visible) {
    m_control_ui_visible = _visible;

    this._visible_cursor( _visible );

    if ( _visible )
      this._show_control_ui_motion();
    else
      this._hide_control_ui_motion();
  }

  function _set_control_ui_ranking_index() {
    if (m_entry_info != null) {
      local ranking_no = m_entry_info[index].m_ranking_no;
      local value = 0.5;
      if (m_total_entries > 1) {
        value = (ranking_no - 1)/(m_total_entries - 1).tofloat();
      }
      if (m_motion.location_bar) {
        m_motion.location_bar.setTickCount(100.0 * value);
      }
    }
  }

  function _show_control_ui_motion() {
    if (!m_control_ui_visible)
      return;

    if (m_motion.location_bar) {
      m_motion.location_bar.visible = m_list_num != 0;
    }
    m_motion.page_plus.visible    = (m_page_no < m_page_num);
    m_motion.page_minus.visible   = (m_page_no > 1);
  }

  function _hide_control_ui_motion() {
    foreach (motion in m_motion) {
      if (motion) {
        motion.visible = false;
      }
    }
  }

  function _set_ranking_list() {
    local num = 0;
    for (local entryNo = m_top_entry_index; (entryNo < m_entry_info.len()) && (num < m_list_max_num); entryNo++) {
      if (0 != m_entry_info[entryNo].m_ranking_no) {
        this._set_ranking_item(entryNo - m_top_entry_index, m_entry_info[entryNo]);
        m_replay_data_cache.append(null);
        num++;
      }
    }
    m_list_num = num;
    this._set_page_no();
  }

  function _set_total_entries(_ranking_id) {
    m_total_entries = m_parent_menu.get_ranking_manager().getTotalEntryNum(_ranking_id);
    local format_string = get_item_string( m_parent_mode_frame.param.total_entries_caption );
    m_indicatorTotal.print( format(format_string, m_total_entries) );
    this._set_page_no();
  }

  function _get_my_ranking_data(_skip_update_total = false) {
    local ranking_id = ::get_rankingattack_board_ranking_id( this._get_kind(), this._get_time_filter());
    local entry = m_parent_menu.get_ranking_manager().readEntry(ranking_id.tostring(), LEADERBOARD_PLAYER_FILTER_MINE, 1, 1);
    if ( !m_parent_menu.get_ranking_manager().isSucceeded(entry) ) {
      ::result_dialog( "NoticeMsg__RANKING_DOWNLOAD_FAILURE" );
      return false;
    }
    else {
      local my_entry = null;
      local boardIndex = 0;
      if ( (typeof entry) == "array" && (typeof entry[boardIndex]) == "array" && (0 < entry[boardIndex].len()) ) {
        local entryIndex = 0;
        my_entry = entry[boardIndex][entryIndex];
        if ( !_skip_update_total ) {
          this._set_total_entries(ranking_id);
        }
      }
      return my_entry;
    }
  }

  function _get_ranking_data(_no_dialog = false) {
    if ( this.check_game_exit() )
      return;
        
    local ranking_id = get_rankingattack_board_ranking_id( this._get_kind(), this._get_time_filter() );
    
    local dialog = null;
    if (!_no_dialog) 
      dialog = create_notice_dialog("NoticeMsg__RANKING_LEADER_BOARD_WAIT");
    m_top_entry_index = 0;
    m_replay_data_cache = [];
    local entry_info = m_parent_menu.get_ranking_manager().readEntry(ranking_id.tostring(), m_player_filter, m_start_no, m_list_max_num);
    if (dialog) {
      dialog.close();
      dialog = null;
    }
    if ( this.check_game_exit() )
      return;

    local on_error = false;
    if ( !m_parent_menu.get_ranking_manager().isSucceeded(entry_info) ) {
      on_error = true;
      ::result_dialog( "NoticeMsg__RANKING_DOWNLOAD_FAILURE" );
    }
    local boardIndex = 0;
    if ( (typeof entry_info) == "array" && (typeof entry_info[boardIndex]) == "array" && (0 < entry_info[boardIndex].len()) ) {
      m_entry_info = entry_info[boardIndex];
      if (m_entry_info.len() <= index) {
        index = m_entry_info.len() - 1;
        this._animate_coord_cursor(index);
      }
      this._set_ranking_list();
      this._set_total_entries(ranking_id);
      this._set_page_no();
      this._show_entry_indicator();
      this._show_control_ui_motion();
      this._set_control_ui_ranking_index();
    }
    else {
      this.clear_ranking_data(on_error);
    }
  }

  // ランキングエントリーを空にする
  function clear_ranking_data(_hide_no_entry_text = false) {
    m_entry_info = null;
    m_list_num = 0;
    m_page_no  = 0;
    m_page_num = 0;
    this._show_entry_indicator(_hide_no_entry_text);
    this._show_control_ui_motion();
    this._set_control_ui_ranking_index();
  }

  // ランキング取得
  function get_ranking_data(_mode_frame, _title_rankingattack_config, _player_filter, _start_no, _index) {
    m_parent_mode_frame  = _mode_frame.weakref();
    m_config             = _title_rankingattack_config;
    m_player_filter      = _player_filter;
    m_start_no           = _start_no;
    index                = _index;

    this._get_ranking_data(true);

    this._set_coord_cursor(index);
  }

  // ランキング添付データ取得
  function download_replay_get_data(_ranking_id, _entry_info) {
    local result = m_replay_data_cache[index];
    if (result == null) {
      local dialog = create_notice_dialog("NoticeMsg__RANKING_LEADER_BOARD_DOWNLOADING_REPLAY");
      local replay_struct = Struct(m_struct_resource);
      local read_result = m_parent_menu.get_ranking_manager().readAttachmentData(_ranking_id, _entry_info, replay_struct);
      dialog.close();
      if ( read_result != 0 ) {
        result_dialog( "NoticeMsg__RANKING_LEADER_BOARD_DOWNLOAD_REPLAY_FAILED" );
        this._get_ranking_data(); // XXX PS3の場合、LAN抜き等でエラーの時はMLeadeboard内部情報が壊れているので取得しなおし
      }
      else {
        result = replay_struct;
        m_replay_data_cache[index] = result;
      }
    }

    return result;
  }

  function get_my_ranking_start_no() {
    local start_no    = 0;
    local start_index = 0;
    local my_entry = this._get_my_ranking_data(true);
    if ( my_entry ) {
      start_no = ( (my_entry.m_ranking_no - 1) / m_list_max_num * m_list_max_num ) + 1;
      start_index = ( (my_entry.m_ranking_no - 1) % m_list_max_num );
    }
    return { start_no = start_no, start_index = start_index, on_error = (my_entry == false) };
  }

  function _set_page_no() {
    local page_string = "";
    if (m_list_num > 0) {
      switch (m_player_filter) {
      case LEADERBOARD_PLAYER_FILTER_ALL:
        m_page_num = (m_total_entries + (m_list_max_num - 1)) / m_list_max_num;
        m_page_no  = 1 + ( (m_start_no - 1) / m_list_max_num );
        break;
        
      default:
        m_page_num = (m_entry_info.len() + (m_list_max_num - 1)) / m_list_max_num;
        m_page_no  = 1 + ( m_top_entry_index / m_list_max_num );
        break;
      }
      local format_string = get_item_string( m_parent_mode_frame.param.page_caption );
      page_string = format(format_string, m_page_no, m_page_num) ;
    }
    m_indicatorPage.print( page_string );
    m_indicatorPage.setRight(frame_x + frame_w); // 右寄
  }

  function _calc_list_index(_add_num, _current_index, _total_num) {
    if (_add_num < 0) {
      if (0 == _current_index) {
        _current_index = (_total_num - 1)/m_list_max_num*m_list_max_num;
      }
      else {
        _current_index += _add_num;
        if (_current_index < 0) 
          _current_index = 0;
      }
    }
    else {
      if (_current_index + _add_num < _total_num) {
        _current_index += _add_num;
      }
      else if (_total_num - _current_index <= m_list_max_num ) {
        _current_index = 0;
      }
      else {
        _current_index = (_total_num - 1)/m_list_max_num*m_list_max_num;
      }
    }
    return _current_index;
  }

  function _change_list_all(_add_num, _index, _no_dialog = false, _force_get = false) {
    local last_no = m_start_no;
    m_start_no = this._calc_list_index(_add_num, m_start_no - 1, m_total_entries) + 1;

    if ( m_start_no != last_no || null == m_entry_info || _force_get ) {
      if (m_start_no + _index > m_total_entries) {
        _index = m_total_entries - m_start_no;
      }
      this._get_ranking_data(_no_dialog);
    }
    return _index;
  }

  function _change_list_friend(_add_num, _index) {
    local last_no = m_top_entry_index;
    m_top_entry_index = this._calc_list_index(_add_num, m_top_entry_index, m_entry_info.len());

    if (m_top_entry_index != last_no) {
      if (m_top_entry_index + _index > m_entry_info.len()) {
        _index = m_entry_info.len() - m_top_entry_index;
      }
      this._set_ranking_list();
      this._show_entry_indicator();
    }
    return _index;
  }

  function _change_list(_add_num, _index) {
    if (_add_num < 0)
      ::g_menu_sound.on_value_dec();
    else
      ::g_menu_sound.on_value_inc();

    switch (m_player_filter) {
    case LEADERBOARD_PLAYER_FILTER_ALL:
      _index = this._change_list_all(_add_num, _index);
      break;

    default:
      _index = this._change_list_friend(_add_num, _index);
      break;
    }
    return _index;
  }

  function _get_entry_no_of_mine() {
    local index_mine = -1;
    if (null != m_entry_info) {
      for (local no = 0; no < m_entry_info.len(); no++) {
        if (m_entry_info[no].m_is_mine) {
          index_mine = no;
          break;
        }
      }
    }
    return index_mine;
  }

  function _move_to_mine_all(_index) {
    local my_entry_no = this._get_entry_no_of_mine();
    if (my_entry_no >= 0) {
      // 現在表示中のリストに含まれていればそこに直接カーソル移動
      ::g_menu_sound.on_enter();
      _index = my_entry_no;
    }
    else {
      // なければ、自分のランクを取得してから、そこを含むリストを取得後移動
      local dialog = create_notice_dialog("NoticeMsg__RANKING_LEADER_BOARD_WAIT");
      local my_entry = this._get_my_ranking_data();
      if ( my_entry ) { 
        local my_ranking_no = my_entry.m_ranking_no;
        local current_page = (m_start_no    - 1)/m_list_max_num;
        local my_page      = (my_ranking_no - 1)/m_list_max_num;
        local add_num = (my_page - current_page)*m_list_max_num;
        this._change_list_all(add_num, _index, true, true);
        if ( m_game_exit ) // XXX change_list中のサインアウト対策
          _index = index;
        else {
          _index = my_ranking_no - m_start_no; // 自分にカーソル
          ::g_menu_sound.on_enter();
        }
        if (dialog) {
          dialog.close();
          dialog = null;
        }
      }
      else {
        if (dialog) {
          dialog.close();
          dialog = null;
        }
        if ( false != my_entry ) { // エラーの時は通知しない
          ::g_menu_sound.on_ng();
          ::result_dialog("NoticeMsg__RANKING_LEADER_BOARD_NOT_ENTRIED");
        }
        this._get_ranking_data(); // 表示していたリストの情報が失われているので、取得しなおし
      }
    }

    return _index;
  }

  function _move_to_mine_friend(_index) {
    local found_mine = false;
    local my_entry_no = this._get_entry_no_of_mine();
    if ( my_entry_no >= 0 ) {
      local current_page = m_top_entry_index/m_list_max_num;
      local my_page      = my_entry_no/m_list_max_num;
      local add_num = (my_page - current_page)*m_list_max_num;
      this._change_list_friend(add_num, _index);
      _index = my_entry_no - m_top_entry_index; // 自分にカーソル
      ::g_menu_sound.on_enter();
      found_mine = true;
    }

    if (found_mine)
      ::g_menu_sound.on_enter();
    else {
      ::g_menu_sound.on_ng();
      result_dialog("NoticeMsg__RANKING_LEADER_BOARD_NOT_ENTRIED");
    }

    return _index;
  }

  function _move_to_mine(_index) {
    switch (m_player_filter) {
    case LEADERBOARD_PLAYER_FILTER_ALL:
      _index = this._move_to_mine_all(_index);
      break;

    default:
      _index = this._move_to_mine_friend(_index);
      break;
    }
    return _index;
  }

  function _change_player_filter(_newIndex) {
    m_parent_menu.increase_player_filter();
    return _newIndex = index;
  }

  function _get_kind() {
    return m_parent_menu.get_kind();
  }

  function _get_time_filter() {
    return m_parent_menu.get_time_filter();
  }
    
  function _get_menu_guide_key() {
    return m_parent_menu.get_ranking_manager().isUsePlayerFilterMineItem() ? "GuideBody__LEADERBOARDS_LIST_USE_PLAYER_FILTER_MINE" : "GuideBody__LEADERBOARDS_LIST";
  }

  // リスト表示メインループ
  function mainloop(_info_frame) {
    m_game_exit = 0;
    local newIndex = index;

    _info_frame.set(null, this._get_menu_guide_key());
    this._set_control_ui_visible(true);

    do {
      local move_by_key = false;
      _info_frame.draw();
      wait(0);

      if ( this.check_game_exit() ) {
        break;
      }
      else if ( input.keyPressed(KEY.B) ) {
        ::g_menu_sound.on_back();
        break;
      }
      else if (input.keyPressed(KEY.X)) {
        ::g_menu_sound.on_enter();
        newIndex = this._change_player_filter(index);
      }
      else if (input.keyPressed(KEY.Y)) {
        if ( m_parent_menu.get_ranking_manager().isUsePlayerFilterMineItem() ) {
          if ( null != m_entry_info) 
            m_parent_menu.get_ranking_manager().showPlayerProperty(m_entry_info[index]); // プレイヤー区分に自分がある場合は、自分への移動でなくプロパティ表示
          else
            ::g_menu_sound.on_ng();
        }
        else {
          ::g_menu_sound.on_enter();
          newIndex = this._move_to_mine(index);
        }
      }
      else if (m_entry_info) {
        if (input.keyPressed(KEY.A)) {
          ::g_menu_sound.on_enter();
          this._set_control_ui_pause(true);
          local ranking_id = get_rankingattack_board_ranking_id( this._get_kind(), this._get_time_filter());
          local detail_frame = RankingDetailMenuFrame();
          m_game_exit = detail_frame.mainloop(this.get_session(), this, _info_frame, ranking_id, m_entry_info[index]);
          detail_frame = null;
          _info_frame.set(null, this._get_menu_guide_key());
          this._set_control_ui_pause(false);
        }
        else {
          if (input.keyPressed(KEY.UP)) {
            newIndex = index - 1;
            if (newIndex < 0) 
              newIndex = m_list_num > 0 ? m_list_num - 1 : 0;
            move_by_key = index != newIndex;
          }
          else if (input.keyPressed(KEY.DOWN)) {
            newIndex = index + 1;
            if (newIndex > m_list_num - 1) 
              newIndex = 0;
            move_by_key = index != newIndex;
          }
          else if (input.keyPressed(KEY.RIGHT)) 
            newIndex = this._change_list(  m_list_max_num, index);
          else if (input.keyPressed(KEY.LEFT)) 
            newIndex = this._change_list( -m_list_max_num, index);
          else if (input.keyPressed(KEY.R)) 
            newIndex = this._change_list(  m_list_max_num*10, index);
          else if (input.keyPressed(KEY.L)) 
            newIndex = this._change_list( -m_list_max_num*10, index);
          else if (input.keyPressed(KEY.R2)) 
            newIndex = this._change_list(  m_list_max_num*100, index);
          else if (input.keyPressed(KEY.L2)) 
            newIndex = this._change_list( -m_list_max_num*100, index);
        }
      }
      if (m_game_exit)
        break;

      this._poll_cursor();  // カーソル用ポーリング

      // 更新があったらカーソル移動
      if (index != newIndex) {
        index = newIndex;
        if (move_by_key) {
          ::g_menu_sound.on_move_cursor();  // SE再生
        }
        this._animate_coord_cursor(index);  // カーソル移動
        this._set_control_ui_ranking_index();
      }

    } while (!m_game_exit);

    this._set_control_ui_visible(false);
    this._hide_control_ui_motion();

    return m_game_exit;
  }

  function set_menu_visible_recursive(_visible) {
    layer.visible = _visible;
    m_parent_menu.set_menu_visible_recursive(_visible);
  }

  function is_prohibit_download() {
    return m_parent_menu.is_prohibit_download();
  }

  function get_ranking_manager() {
    return m_parent_menu.get_ranking_manager();
  }

  function get_leaderboard_param() {
    return m_parent_menu.m_param;
  }

  function get_session() {
    return m_parent_menu.m_session;
  }
  
  function check_game_exit() {
    m_game_exit = this.get_session().wait_check();
    return m_game_exit;
  }
};

// ----

// リーダーボード

class MenuModeLeaderBoard {
  m_itemKey                    = 0; // "RankingMode";  // 開始itemKey（もしくはindex値)
  m_ranking_manager            = null;
  m_parent_menu                = null;
  m_param                      = null;
  m_title_rankingattack_config = null;
  m_mode_frame                 = null;
  m_ranking_frame              = null;
  m_info_frame                 = null;
  m_prohibit_donwload          = null; 
  m_session                    = null; 

  function init(_ranking_manager, _menu_motion, _init_kind, _fix_kind, _prohibit_replay_donwload) {
    m_ranking_manager   = _ranking_manager.weakref();
    m_parent_menu       = _menu_motion ? _menu_motion.weakref() : null;
    m_prohibit_donwload = _prohibit_replay_donwload; 
    local init_kind = null != _init_kind ? _init_kind : ::getItemKey("mode_leaderboard");

    local config_path        = conv_path("system/config/mode_leaderboard.psb");
    local motion_path        = conv_path("system/motion/leaderboard.psb");
    local struct_replay_path = conv_path(STRUCT_REPLAYDATA_PATH);
//リプレイセーブデータストラクトをタイトル固有で設定できるようにしました
    local title_prof = ::get_current_title_prof();
    if ("use_title_struct_replaydata" in title_prof && title_prof.use_title_struct_replaydata) {
      struct_replay_path = conv_path(TITLE_STRUCT_REPLAYDATA_PATH);
    }

    local fixed_font_path    = conv_path(MENU_FIXED_FONT_PATH);
    s_rsc_mode_leaderboard.init([config_path, motion_path, struct_replay_path, fixed_font_path]);
    m_param = copy_PSBValue( s_rsc_mode_leaderboard.get(config_path).root.param );
    if ( !("rankingattack" in title_prof) )
      return false;

    m_title_rankingattack_config = title_prof.rankingattack;

    this._init_param(init_kind, _fix_kind); // ランキングモードの文字列差し替え

    system( conv_path(m_title_rankingattack_config.script) );  // 個別スクリプトをロード、タイトルが切り替わっても同じクラスなので毎回ロード

    m_info_frame = MenuGuideFrame();
    m_info_frame.init();

    m_mode_frame = SettingMenuFrame();
    m_mode_frame.init(m_itemKey, m_param);
    m_mode_frame.set_coord(m_param["mode_frame_x"], m_param["mode_frame_y"]);
    m_mode_frame.reset();

    m_ranking_frame = RankingMenuFrame();
    m_ranking_frame.init( this, s_rsc_mode_leaderboard.get(motion_path), s_rsc_mode_leaderboard.get(struct_replay_path)  );

    m_info_frame.open(false);
    m_ranking_frame.open(false);
    m_mode_frame.open();
    m_itemKey = m_mode_frame.get_current_itemKey();

    return true;
  }
  
  function _init_param(_init_kind, _fix_kind) {
    this._init_param_player_filter();
    m_param.RankingMode.subitem.form = leaderboard_get_title_form_value(m_title_rankingattack_config);
    if ( _init_kind ) {
      local init_kind_index     = ::get_rankingattack_kind_index(_init_kind);
      local init_kind_index_sub = ::get_rankingattack_kind_index_sub(_init_kind);
      m_param.RankingMode.subitem.index    = init_kind_index;
      m_param.RankingModeSub.subitem.index = init_kind_index_sub;
    }
    if ( _fix_kind ) {
      m_param.RankingMode.state <- MenuItemStatus.GRAYOUT;    // 種別固定
      m_param.RankingModeSub.state <- MenuItemStatus.GRAYOUT; // 種別固定
    }
    local rankingattack_kind = ::get_rankingattack_kind_from_index(m_param.RankingMode.subitem.index, m_param.RankingModeSub.subitem.index);
    if ( ::has_rankingattack_kind_sub(rankingattack_kind) ) {
      local kind = ::get_rankingattack_kind_kind(rankingattack_kind);
      m_param.RankingModeSub.subitem.form = leaderboard_get_title_form_value(m_title_rankingattack_config.kind[kind]);
    }
    else {
      // XXX 現状全種別に同一サブ種別があるのが前提
      foreach (idx, val in m_param.layout) {
        if ("RankingModeSub" == val) {
          m_param.layout.remove(idx);
          break;
        }
      }
    }
    if ( ::is_rankingattack_omit_time_filter_monthly(rankingattack_kind) ) {
      foreach (idx, val in m_param["TimeFilter"]["subitem"]["filter"]) {
        if ( LEADERBOARD_TIME_FILTER_MONTHLY == val ) {
          m_param["TimeFilter"]["subitem"]["form"][idx]["enable"] <- false;
          break;
        }
      }
    }
  }

  function _init_param_player_filter() {
    if ( ! m_ranking_manager.isUsePlayerFilterMineItem() ) {
      // プレイヤー区分から自分を削除
      local subitem = m_param["PlayerFilter"]["subitem"];
      for (local no = 0; no < subitem["filter"].len(); no++) {
        if ( LEADERBOARD_PLAYER_FILTER_MINE == subitem["filter"][no] ) {
          subitem["filter"].remove(no);
          subitem["form"].remove(no);
        }
      }
    }
  }

  function close() {
    // 閉じる
    m_info_frame.close(false);
    m_ranking_frame.close(false);
    m_ranking_frame = null;
    m_mode_frame.close();
    ::setItemKey( "mode_leaderboard", this.get_kind() );
  }

  function mainloop(_session) {
    local input = ::g_input;
    local game_exit = 0;
    local loop_exit = false;
    m_session = _session;
    m_info_frame.set_param(m_param, m_itemKey);
    if ( !this.is_update_only_when_move_to_list() ) {
      this._update_ranking_data();
    }

    while (!loop_exit && !game_exit) {
      game_exit = m_session.wait_check();
      if (game_exit) 
        break;

      local poll_result = m_mode_frame.poll()
        if (input.keyPressed(KEY.B)) {
          // 終了
          ::g_menu_sound.on_back(); // SE再生
          loop_exit = true;
        }
        else if ( poll_result ) {
          // なんか変化あり
          if (m_itemKey == m_mode_frame.get_current_itemKey()) {
            // 決定ボタンが押された(columnなし) or columnが変化した
            switch (m_itemKey) {
            case "Exit":
              loop_exit = true;
              break;

            case "Decide":
              this._decide();
              break;

            default:   
              if (MenuFramePollResult.DECIDE == poll_result) {
                game_exit = this._decide();
              }
              else {
                if ( !this.is_update_only_when_move_to_list() ) {
                  this._update_ranking_data();
                }
              }
              break;
            }
          }
          else {
            m_itemKey = m_mode_frame.get_current_itemKey(); // メニューアイテム変更
            m_info_frame.set_param(m_param, m_itemKey);
          }
        }

      m_info_frame.draw();
      wait(0);
    }

    this.close();

    return game_exit;  // ゲーム終了かを返す
  }

  function _update_ranking_data() {
    local player_filter_index = m_mode_frame.get_subitem_work("PlayerFilter").index;
    local player_filter       = m_mode_frame.get_subitem_param("PlayerFilter").filter[ player_filter_index ];
    local start_no = 1;
    local start_index = 0;
    local on_error = false;
    local dialog = ::create_notice_dialog("NoticeMsg__RANKING_LEADER_BOARD_WAIT");
    if ( LEADERBOARD_PLAYER_FILTER_MINE == player_filter ) {
      player_filter = LEADERBOARD_PLAYER_FILTER_ALL;
      local result = m_ranking_frame.get_my_ranking_start_no();
      start_no    = result.start_no;
      start_index = result.start_index;
      on_error    = result.on_error;
    }
    if (start_no > 0) {
      m_ranking_frame.get_ranking_data(m_mode_frame, m_title_rankingattack_config, player_filter, start_no, start_index);
      dialog.close();
      dialog = null;
    }
    else {
      dialog.close();
      dialog = null;
      m_ranking_frame.clear_ranking_data(on_error);
      ::g_menu_sound.on_ng();
      if (!on_error) {
        ::result_dialog("NoticeMsg__RANKING_LEADER_BOARD_NOT_ENTRIED");
      }
    }
  }

  function _decide() {
    m_mode_frame.hide_cursor();

    if ( this.is_update_only_when_move_to_list() )
      this._update_ranking_data();
    m_ranking_frame._push_key_repeat(KEY.UP | KEY.DOWN); // キーリピート 設定
    local game_exit = m_ranking_frame.mainloop( m_info_frame );
    m_ranking_frame._pop_key_repeat();                   // キーリピートを解除
    if ( this.is_update_only_when_move_to_list() )
      m_ranking_frame.clear_ranking_data(true);

    m_info_frame.set_param(m_param, m_itemKey);
    m_mode_frame.show_cursor();

    return game_exit;
  }

  function increase_player_filter() {
    local filter_num = m_mode_frame.get_subitem_param("PlayerFilter").filter.len();
    local filter_index = m_mode_frame.get_subitem_work("PlayerFilter").index;
    m_mode_frame.get_subitem_work("PlayerFilter").index = (filter_index + 1) % filter_num;
    m_mode_frame.get_subitem_work("PlayerFilter").update(m_mode_frame);
    this._update_ranking_data();
  }

  function get_kind() {
    local rankingMode    = m_mode_frame.get_subitem_work("RankingMode").index;
    local rankingModeSub = m_mode_frame.is_exist("RankingModeSub") ? m_mode_frame.get_subitem_work("RankingModeSub").index : 0;
    return ::get_rankingattack_kind_from_index(rankingMode, rankingModeSub);
  }

  function get_time_filter() {
    local filter_index = m_mode_frame.get_subitem_work("TimeFilter").index;
    return m_mode_frame.get_subitem_param("TimeFilter").filter[ filter_index ];
  }

  function set_menu_visible_recursive(_visible) {
    m_mode_frame.set_visible(_visible);
    m_info_frame.set_visible( _visible);

    if (m_parent_menu) {
      if (_visible) {
        m_parent_menu.reinit();
        m_parent_menu.screen_in();
      }
      else {
        m_parent_menu.screen_out();
      }
    }
  }

  function is_prohibit_download() {
    return m_prohibit_donwload;
  }

  function get_ranking_manager() {
    return m_ranking_manager;
  }

  function is_update_only_when_move_to_list() {
    return "update_only_when_move_to_list" in m_param && m_param["update_only_when_move_to_list"];
  }

};

// ----
//
// リーダーボード
//

function mode_leaderboard(_menu_motion, _init_kind = null, _fix_kind = false, _prohibit_replay_donwload = false)
{
  ::util_load_script( conv_path(SCRIPT_MODE_RANKING_PATH) );
  if ( !::mode_ranking_is_network_ok_with_sign_in(true) ) // サインインしているかチェックして、していない場合はサインインを試みる
    return false; // サインインしていなければ、上階層に戻る

  local result = false;
  local ranking_manager = RankingManager();
  ranking_manager.initialize();
  if ( !ranking_manager.isPermittedDownload() ) {
    ::result_dialog( "NoticeMsg__RANKING_LEADER_BOARD_DOWNLOAD_RESTRICTED" ); // ダウンロード制限されていれば上階層に戻る
  }
  else {
    local menu = MenuModeLeaderBoard();
    if ( menu.init(ranking_manager, _menu_motion, _init_kind, _fix_kind, _prohibit_replay_donwload) ) {
      local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_LEADERBOARD");
      local session = ::g_CommonSession ;
      local last_fatal = session.get_signout_is_fatal();
      local last_mode  = session.get_game_mode();
      session.set_signout_is_fatal(true);
      session.set_game_mode(SessionGameMode.RANKING);

      result = menu.mainloop(session);

      session.set_signout_is_fatal(last_fatal);
      session.set_game_mode(last_mode);
    }
  }
  ranking_manager.exit();
}
