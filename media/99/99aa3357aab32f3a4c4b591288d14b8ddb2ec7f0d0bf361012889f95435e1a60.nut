//----------------------------------------------------------------------
// スクリーン設定
//----------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_setting_screen_config <- ResourceCache();

// ----

function setting_screen(info_frame)
{
  local game_exit = false;

  // emu状態を保存
  local emu_flags = {};
  emu_flags.null_input <- ::g_emu_task.nullInput;
  emu_flags.pause      <- ::g_emu_task.pause;
  emu_flags.visible    <- ::g_emu_task.visible;
  emu_flags.opacity    <- ::g_emu_task.opacity;

  if ( !::session_isInNetworkGame(::g_CommonSession) ) {
    // emuを動かす（暫定）
    ::g_emu_task.nullInput = true;
    ::g_emu_task.pause     = true;
    ::g_emu_task.visible   = true;
    ::g_emu_task.opacity   = 255;
  }

  // スクリーン設定メニュー用 補助スクリプト
  ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_SUB_PATH) );
  ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_SYS_PATH) );
  ::update_emu_screen_info(::g_emu_task);

  local itemKey = getItemKey("setting_screen"); // 開始itemKey（もしくはindex値)
  local input = ::g_input;

  local path = conv_path(CONFIG_SETTING_SCREEN_PATH);
  s_rsc_setting_screen_config.init(path);

  local param = ::g_systemdata.ss_param;	// 流用
  ::_setting_screen__init_item(param);
  ::setting_screen_init_subitem(param);
  ::_setting_screen__init_subitem_index(param); // subitem初期値

  // 設定メニューフレームを生成
  local menu_frame = SettingScreenMenuFrame();
  menu_frame.init(itemKey, param);

  // 
  ::_update_itemstate__size_xy(param, menu_frame, true);
  ::_update_itemstate__ratio(param, menu_frame, true);
  ::_update_itemstate__scanline(param, menu_frame, true);
  ::setting_screen_update_itemstate__wallpaper(param, menu_frame, true);
  ::setting_screen_update_itemstate__3d(param, menu_frame, true);


  // （無いなら）説明フレームを生成
  local frame = null;
  if (!info_frame) {
    frame = MenuInfoFrame();
    info_frame = frame;
    info_frame.init();
    info_frame.open(false);
  }

  // 開く
  menu_frame.open();
  menu_frame.reset();

  itemKey = menu_frame.get_current_itemKey();
  info_frame.set_param(param, itemKey);       // 説明メッセージ更新

  local loop_exit = false;
  while (!loop_exit && !game_exit) {
    local poll_result;

    game_exit = session_wait_check();
    if (game_exit)
      break;

    if (input.keyPressed(KEY.B)) {
      // 終了
      ::g_menu_sound.on_back(); // SE再生
      loop_exit = true;
    }
    else if (poll_result = menu_frame.poll()) { // メニューフレームをポーリングする
      // なんか変化あり
      if (itemKey == menu_frame.get_current_itemKey()) {
        // 決定ボタンが押された(columnなし)
        // columnが変化した
        switch (itemKey) {
        case "AutoSize":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;
            _update_itemstate__size_xy(param, menu_frame, true);
            _update_itemstate__ratio(param, menu_frame, true);
            _update_itemstate__scanline(param, menu_frame, true);

            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            local value_mode = menu_frame.get_current_subitem_value(itemKey);
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_auto( value_mode );
            _set_subitem_index__size_xy(param);
            _set_screen_parameter(param, true);
            _update_itemstate__by_autosize(param, menu_frame);
            menu_frame.reset();
          }
          break;

        case "SizeXY":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            _update_itemstate__scanline(param, menu_frame, true);
            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          break;

        case "PosXY":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          break;

        case "SizeX":
          menu_frame.backup();
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_x( menu_frame.get_current_subitem_index() );
          // MANUAL時のみsystemdataのmanual_size_x/yを更新
          if ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) == SizeAutoIndex.MANUAL ) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x( menu_frame.get_current_subitem_index() );
          }
          _set_screen_parameter(param, false);
          break;

        case "SizeY":
          menu_frame.backup();
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_y( menu_frame.get_current_subitem_index() );
          // MANUAL時のみsystemdataのmanual_size_x/yを更新
          if ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) == SizeAutoIndex.MANUAL ) {
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y( menu_frame.get_current_subitem_index() );
          }
          _set_screen_parameter(param, false);
          _update_itemstate__scanline(param, menu_frame);
          break;

        case "PosX":
          menu_frame.backup();
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_pos_x( menu_frame.get_current_subitem_index() );
          _set_screen_parameter(param, false);
          break;

        case "PosY":
          menu_frame.backup();
          ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_pos_y( menu_frame.get_current_subitem_index() );
          _set_screen_parameter(param, false);
          break;

        case "AspectRatio":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            _update_itemstate__scanline(param, menu_frame, true);
            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_ratio( menu_frame.get_current_subitem_index() );
            _set_screen_parameter(param, true);
            _update_itemstate__scanline(param, menu_frame);
            menu_frame.reset();
          }
          break;

        case "Scanline":
          if (poll_result == MenuFramePollResult.DECIDE)  {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_scanline( menu_frame.get_current_subitem_index() );
            _set_screen_parameter(param, false);
          }
          break;

        case "Smoothing":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_smoothing( menu_frame.get_current_subitem_index() );
            _set_screen_parameter(param, false);
          }
          break;

        case "Wallpaper":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            ::g_emu_task.animateOpacity(0, FRAME_EMU_TASK_FADE);
            if ( ::g_replay_control ) {
              ::g_replay_control.disp_set(false);
            }
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit) 
              break;

            ::setting_screen_update_itemstate__wallpaper(param, menu_frame);
            if ( ::g_replay_control ) {
              ::g_replay_control.disp_set(true);
            }
            ::g_emu_task.animateOpacity(255, FRAME_EMU_TASK_FADE);
            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper( menu_frame.get_current_subitem_index() );
            _set_screen_parameter(param, false);
          }
          else if (poll_result == MenuFramePollResult.SECRET_OPENED) {
            local secretOpened = menu_frame.get_current_item().secretOpened;
            local preOpened = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper_secret_opened();
            if (preOpened != secretOpened) {
              if (::g_systemdata.get_wallpaper_num(preOpened) != ::g_systemdata.get_wallpaper_num(secretOpened)) {
                ::g_menu_sound.on_enter();
                ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper_secret_opened(secretOpened);
                _setting_screen__init_subitem_index(param);
                ::setting_screen_update_itemstate__wallpaper(param, menu_frame);
              }
            }
          }
          break;

        case "3DMode":
        case "3DDepth":
        case "3DOffset":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            _update_itemstate__by_autosize(param, menu_frame, true);
            ::setting_screen_update_itemstate__3d(param, menu_frame, true, true);
            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            local value_3d = menu_frame.get_current_subitem_value(itemKey);
            ::setting_screen_change_3d(param, menu_frame, itemKey, value_3d);
            _update_itemstate__by_autosize(param, menu_frame);
            ::setting_screen_update_itemstate__3d(param, menu_frame, false, true);
            menu_frame.reset();
          }
          else if (itemKey == "3DMode" && poll_result == MenuFramePollResult.SECRET_OPENED) {
            local secretOpened = menu_frame.get_current_item().secretOpened;
            local preOpened = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode_secret_opened();
            if (preOpened != secretOpened) {
              ::g_menu_sound.on_enter();
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_secret_opened(secretOpened);
              _setting_screen__init_subitem_index(param);
              ::setting_screen_update_itemstate__3d(param, menu_frame, false, true);
              menu_frame.reset();
            }
          }
          break;

        case "RotateMode":
          if (poll_result == MenuFramePollResult.DECIDE) {
            menu_frame.backup();
            local window_param = _setting_screen_get_window_param(s_rsc_setting_screen_config.get(path).root, itemKey);
            local subitemWindow = SettingScreenSubitemWindowFrame();
            subitemWindow.init(window_param, param);
            info_frame.close(false);
            menu_frame.close();

            game_exit = subitemWindow.exec(subitemWindow, itemKey);
            if (game_exit)
              break;

            menu_frame.reset();
            info_frame.open(false);
            menu_frame.open();
            info_frame.set_param(param, itemKey);
          }
          else if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_rot_mode( menu_frame.get_current_subitem_index() );
            _set_screen_parameter(param, true); // まず回転角度を反映
            _set_subitem_index__size_xy(param);
            _set_screen_parameter(param, true);
            _update_itemstate__scanline(param, menu_frame);
            menu_frame.reset();
          }
          break;

        case "ViewType":
          if (poll_result == MenuFramePollResult.SUBITEM_CHANGED) {
            menu_frame.backup();
            ::g_emu_task.viewType = menu_frame.get_current_subitem_index();
          }
          break;

        case "ResetSettings":
          if (confirm_dialog("NoticeMsg__SETTINGS_RESET")) {
            // 設定リセット
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).reset(true);
            ::g_systemdata.get_value(SystemDataValueIndex.WINDOW_INFO).reset(true);
            _setting_screen__init_subitem_index(param);
            _update_itemstate__by_autosize(param, menu_frame);
            ::setting_screen_update_itemstate__wallpaper(param, menu_frame);
            ::setting_screen_update_itemstate__3d(param, menu_frame, false, true);
            menu_frame.reset();

            result_dialog("NoticeMsg__RES_SETTINGS_RESET");
          }

          _set_screen_parameter(param, true);
          menu_frame.reset();

          game_exit = session_wait_check();
          break;

        case "Exit":
          //					menu_frame.backup();
          loop_exit = true;
          break;
        }

        if (loop_exit) 
          break;
      }
      else {
        itemKey = menu_frame.get_current_itemKey(); // メニューアイテム変更
        info_frame.set_param(param, itemKey);       // 説明メッセージ更新
      }
    }

    info_frame.draw();
    wait(0); // 1フレーム休む
  }

  // 設定変更を完了する
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_SCREEN);
  ::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.WINDOW_INFO);

  // （生成したなら）説明フレーム 閉じる
  if (frame) {
    info_frame.close(false);
  }
  // 閉じる
  menu_frame.close();

  if ( !::session_isInNetworkGame(::g_CommonSession) ) {
    // emuを元の状態に戻す
    ::g_emu_task.nullInput = emu_flags.null_input;
    ::g_emu_task.pause     = emu_flags.pause;
    ::g_emu_task.visible   = emu_flags.visible;
    ::g_emu_task.opacity   = emu_flags.opacity;
    if (game_exit) 
      ::g_emu_task.visible = false;
  }

  setItemKey("setting_screen",itemKey);

  // ゲーム終了かを返す
  return game_exit;
}

// ----
// ----

function _set_screen_parameter(param, updateAutoSize)
{
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(); // 反映
}

function _set_subitem_index__size_xy(param)
{
  if ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) == SizeAutoIndex.MANUAL) {
    param["SizeX"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_x();
    param["SizeY"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_y();
  }
  else {
    param["SizeX"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_x();
    param["SizeY"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_y();
  }
}

function _setting_screen__init_item(param) 
{
  if ( !::util_is_use_3dmode() ) {
    ::change_layout(param, "3DMode",   null);
    ::change_layout(param, "3DDepth",  null);
    ::change_layout(param, "3DOffset", null);
  }
  if ( !::is_enable_screen_rotate() ) {
    ::change_layout(param, "RotateMode", null);
  }

  // XXX デバッグ版でのみCRT風設定可能に
  if ( ::isDebugBuild() ) {
    ::change_layout(param, "ResetSettings", "ViewType");
  }
}

function _setting_screen__init_subitem_index(param)
{
  local value = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_auto();
  ::setting_subitem_set_value( param["AutoSize"]["subitem"], value );
	
  _set_subitem_index__size_xy(param);
	
  param["PosX"].subitem.index        = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_pos_x();
  param["PosY"].subitem.index        = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_pos_y();
  param["AspectRatio"].subitem.index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_ratio();
  param["Scanline"].subitem.index    = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_scanline();
  param["Smoothing"].subitem.index   = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_smoothing();
  param["Wallpaper"].subitem.index   = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper();
  param["Wallpaper"].secretOpened    = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper_secret_opened();

  param["3DMode"].subitem.index      = setting_subitem_get_index_from_value( param["3DMode"]["subitem"], ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode() );
  param["3DMode"].secretOpened       = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode_secret_opened();
  param["3DDepth"].subitem.index     = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_depth();
  param["3DOffset"].subitem.index    = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_offset();
};

function _update_itemstate__size_xy(param, menu_frame, init = false)
{
  local state = MenuItemStatus.ENABLE;
  if ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) != SizeAutoIndex.MANUAL) {
    state = MenuItemStatus.GRAYOUT;
  }

  local visible = true;
  if (init) 
    visible = false;

  menu_frame.update_itemstate("SizeXY", state, visible);
}

function _update_itemstate__ratio(param, menu_frame, init = false)
{
  local state = MenuItemStatus.ENABLE;
  switch ( ::setting_subitem_get_value_current( param["AutoSize"]["subitem"] ) ) {
  case SizeAutoIndex.FULL:
  case SizeAutoIndex.ORIGINAL:
  case SizeAutoIndex.MANUAL:
    // アスペクト比無視のモード
    state = MenuItemStatus.GRAYOUT;  
    break;
  }

  local visible = true;
  if (init) 
    visible = false;

  menu_frame.update_itemstate("AspectRatio", state, visible);
}

function _update_itemstate__scanline(param, menu_frame, init=false)
{
  local state = MenuItemStatus.ENABLE;
  // scanlineエフェクトをONにしても良いか？
  if (_is_permit_scanline( ::g_emu_task, param["SizeX"].subitem.index, param["SizeY"].subitem.index ) == false) 
    state = MenuItemStatus.GRAYOUT;

  local visible = true;
  if (init) 
    visible = false;

  menu_frame.update_itemstate("Scanline", state, visible);
}

function _update_itemstate__by_autosize(param, menu_frame, init = false)
{
  ::_update_itemstate__size_xy(param, menu_frame, init);
  ::_update_itemstate__ratio(param, menu_frame, init);
  ::_update_itemstate__scanline(param, menu_frame, init);
}

function setting_screen_update_itemstate__wallpaper(param, menu_frame, init = false)
{
  // 壁紙のsubitem初期化
  ::setting_screen_generate_subitem_format__wallpaper(::g_systemdata, param);

  menu_frame.reinit("Wallpaper");
}

function setting_screen_update_itemstate__3d(param, menu_frame, init = false, _reinit = false)
{
  if ( ::util_is_use_3dmode() ) {
    // 3Dモードの時のみDepthとOffsetを有効にする
    local state = MenuItemStatus.ENABLE;
    local visible = true;
    if (init) 
      visible = false;

    local value_3dmode = setting_subitem_get_index_from_value(param["3DMode"]["subitem"], param["3DMode"]["subitem"].index);
    if ( M2Epi3DMode.NONE == value_3dmode ) {
      state = MenuItemStatus.GRAYOUT;
    }
    if (menu_frame) {
      menu_frame.update_itemstate("3DDepth",  state, visible);
      menu_frame.update_itemstate("3DOffset", state, visible);
    }

    // 有効でないモードを選択不可にする
    local num = param["3DMode"].subitem.form.len();
    for (local index = 0; index < num; index++) {
      local form_item = param["3DMode"].subitem.form[index];
      local value = setting_subitem_get_value(param["3DMode"]["subitem"], index);
      if ( ::util_is_need_system_3d(value) ) {
        if ( !("enable" in form_item) )
          form_item.enable <- true;
        form_item.enable = System.getStereo3DAvailable();
      }
      else if ( M2Epi3DMode.REDBLUE_GRAY == value) {
        if ( !("enable" in form_item) )
          form_item.enable <- true;
        form_item.enable = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode_secret_opened();
      }
    }
    if (menu_frame && _reinit) {
      menu_frame.reinit("3DMode");
    }
    ::setting_screen_init_subitem(param); // 3DModeが変わると解像度が変わる可能性があるので、サイズ関連を再初期化
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).recorrect(true); // 再初期化に伴う値補正
    ::_setting_screen__init_subitem_index(param); // subitem初期値
    if (menu_frame && _reinit) {
      menu_frame.reinit("PosXY");
      menu_frame.reinit("SizeXY");
    }
  }
}

function setting_screen_change_3d(param, menu_frame, itemKey, index)
{
  local table_3d_set_func = {
    ["3DMode"]   = "set_3d_mode", 
    ["3DDepth"]  = "set_3d_depth", 
    ["3DOffset"] = "set_3d_offset", 
  };
  ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN)[ table_3d_set_func[itemKey] ]( index );
  ::g_emu_task.updateEmuScreen();
  _set_screen_parameter(param, true);
  wait(0); // XXX プラットフォームによっては3Dモード切替直後は反映されていないので、1フレ待つ
}

function setting_screen_get_default_size_auto(_param)
{
  local value = 0;
  local form = _param["AutoSize"].subitem.form;
  for (local no = 0; no < form.len(); no++) {
    local form_item = form[no];
    if ( ! ("enable" in form_item && !form_item["enable"]) ) {
      value = form_item["value"];
      break;
    }
  }
  return value;
}

function setting_screen_correct_size_auto(_param, _value)
{
  local form = _param["AutoSize"].subitem.form;
  for (local no = 0; no < form.len(); no++) {
    local form_item = form[no];
    if ( form_item["value"] == _value) {
      if ( ! ("enable" in form_item && !form_item["enable"]) ) {
        return form_item["value"];
      }
    }
  }

  return ::setting_screen_get_default_size_auto(_param);
}

function setting_screen_default_rot_mode()
{
  return RotateMode.NONE;
}

function setting_screen_get_default_3d_mode()
{
  return ::_setting_screen_get_default_3d_param("3DMode");
}

function setting_screen_get_default_3d_depth()
{
  return ::_setting_screen_get_default_3d_param("3DDepth");
}

function setting_screen_get_default_3d_offset()
{
  return ::_setting_screen_get_default_3d_param("3DOffset");
}

function _setting_screen_get_default_3d_param(_indexKey)
{
  local path = conv_path(CONFIG_SETTING_SCREEN_PATH);
  s_rsc_setting_screen_config.init(path);

  return s_rsc_setting_screen_config.get(path).root.param[_indexKey].subitem.index; // インデックス初期値取得
}

function _setting_screen_get_window_param(_config_instance, _itemKey)
{
  return copy_PSBValue( _config_instance["param_subitem_window__" + _itemKey] );
}
