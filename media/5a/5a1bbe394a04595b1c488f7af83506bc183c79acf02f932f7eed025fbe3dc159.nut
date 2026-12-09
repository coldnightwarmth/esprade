//----------------------------------------------------------------------
// 汎用セッション設定画面
//----------------------------------------------------------------------

// セッション設定のタイトル依存な部分は、タイトル別に用意したスクリプト
// "title_session.nut"から情報を引っ張ってくる。

// セッション設定の内容自体はカスタム／クリエイト／招待のいずれも同じなため
// 呼び元で指定されたmodeで表示内容や処理を変更する。



function _session_setting__add_setting_item(param, session)
{
	local num = session.get_setting_num();

	for (local i=0; i<num; i++)
	{
		param[ session.get_itemKey(i) ] <- session.get_item(i);
	}
}

function _session_setting__change_setting_layout(param, session, key_base)
{
	local count = 0;
	local num = session.get_setting_num();

	local target = format("%s%d", key_base, count);
	local layout = get_layout(param);
	foreach (i, itemKey in layout) 
	{
		if (target == itemKey) 
		{
			if (count < num) 
				layout[i] = session.get_itemKey(count);
			else 
				layout[i] = null;

			count ++;
			target = format("%s%d", key_base, count);
		}
	}
}

// paramを改編(共通＆タイトル依存な設定部分をマージ)する
function _session_setting__merge_param(param)
{
	// item追加（弱参照）
	_session_setting__add_setting_item(param, ::g_CommonSession);
	_session_setting__add_setting_item(param, ::g_TitleSession);

	// layout差し替え
	_session_setting__change_setting_layout(param, ::g_CommonSession, "_common_")
	_session_setting__change_setting_layout(param, ::g_TitleSession, "_title_")

	// formを自動再生する
	::g_CommonSession.generate_subitem_format__request_game_regionTag(param);
	::g_CommonSession.generate_subitem_format__play_side(param, ::g_TitleSession.get_player_num());

	// ANY指定の表示文字列を各subitem.formに反映
	::g_CommonSession.set_subitem_strANY( param["strANY"] );
	::g_TitleSession.set_subitem_strANY( param["strANY"] );

/*	{
		print("--------------\n");
		local keys = param.keys();
		foreach (key in keys) 
		{
			print(format("%s\n", key));
			if (key == "layout") 
			{
				print("    --------------\n");
				foreach (i, val in param[key]) 
				{
					print(format("    %s\n", val));
					
				}
				print("    --------------\n");
			}
		}
		print("--------------\n");
	}
*/
}

function _session_setting__change_layout__start_(param, mode)
{
	local start_itemKey = 0;
	switch (mode) 
	{
//	case NetworkModeMenuTypes.QUICK_MATCH:
//		break;
	case NetworkModeMenuTypes.COOP_MATCH:
	case NetworkModeMenuTypes.PLAYER_MATCH:
	case NetworkModeMenuTypes.CUSTOM_SEARCH:
		::change_layout(param, "SessionCreate",            "SessionSearch");
		::change_layout(param, "SessionCreateInvite",      null);
		::change_layout(param, "SessionCreatePrivateSlot", null);
		::change_layout(param, "SessionCreateParty",       null);
		start_itemKey = "SessionSearch";
		break;
	case NetworkModeMenuTypes.CREATE_SESSION:
		if ( System.getSpec() != "x360" ) // XXX
			::change_layout(param, "SessionCreateParty", null);
		if (::isDebugBuild()) 
			::change_layout(param, "Exit", "_Debug_CreateManySessions");
		start_itemKey = "SessionCreate";
		break;
//	case NetworkModeMenuTypes.INVITE_MATCH:
//		break;
	}

	return start_itemKey;
}

function _session_setting__update_itemstate(session, mode, menu_frame, visible)
{
	if ( NetworkModeMenuTypes.CREATE_SESSION == mode) {
		if ( "isPartyJoining" in session.net && (!session.net.isPartyJoining() || session.net.getPartyMemberCount() < 2) ) {
			// menu_frame.update_itemstate("SessionCreateParty", MenuItemStatus.GRAYOUT, visible);
		}
	}
}


function _session_setting__set_last_play_mode(mode)
{
	switch (mode) 
	{
//	case NetworkModeMenuTypes.QUICK_MATCH:
//		break;
	case NetworkModeMenuTypes.COOP_MATCH:
		::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode( LastPlayMode.COOP_MATCH );
		break;
	case NetworkModeMenuTypes.PLAYER_MATCH:
		::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode( LastPlayMode.PLAYER_MATCH );
		break;
	case NetworkModeMenuTypes.CUSTOM_SEARCH:
		::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode( LastPlayMode.CUSTOM_SEARCH );
		break;
	case NetworkModeMenuTypes.CREATE_SESSION:
		::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode(	LastPlayMode.CREATE_SESSION );
		break;
//	case NetworkModeMenuTypes.INVITE_MATCH:
//		break;
	}
}

// subitem初期値
function _session_setting__init_subitem_index(param)
{
	::g_CommonSession.reset_subitem_index();
	::g_TitleSession.reset_subitem_index();
}

function _session_setting__init_subitem_enable(_menu_frame, _param)
{
  local layout = ::get_layout(_param);
  foreach (itemKey in layout) {
    if ( (null != itemKey)) {
      ::_session_setting_on_change(_menu_frame, _param, itemKey);
      if ( "on_change_setting_ui" in ::g_TitleSession ) {
        ::g_TitleSession.on_change_setting_ui(_menu_frame, _param, itemKey);
      }
    }
  }
}

function _session_setting_on_change(_menu_frame, _param, _itemKeyChanged)
{
  local layout = ::get_layout(_param);
  foreach (itemKey in layout) {
    if ( (null != itemKey) && ("subitem" in _param[itemKey]) && ("invalid_when" in _param[itemKey]["subitem"]) ) {
      foreach (key,value in _param[itemKey]["subitem"]["invalid_when"]) {
        if (_itemKeyChanged == key) {
          local index_changed = _menu_frame.get_current_subitem_value(_itemKeyChanged);
          local index = _menu_frame.get_current_subitem_value(itemKey);
          local state = MenuItemStatus.ENABLE;
          if ( index_changed == value ) {
            state = MenuItemStatus.GRAYOUT;
            index = 0; // XXX ANY
          }
          _param[itemKey]["state"] <- state;
          ::setting_subitem_set_value(_param[itemKey]["subitem"], index);
          _menu_frame.reinit(itemKey);
        }
      }
    }
  }
}

function _session_setting_start_select_dialog(_session, _param_confirm)
{
  local init_itemKey   = "Yes";
  local cancel_itemKey = "No";
  local play_itemKey   = "Yes_and_Play";
  local confirm_itemKey = null;

  // セッション開始可能なアイドル状態か
  if ( !_session.isIdle() ) {
    ::result_dialog("NoticeMsg__NET_SEQ_CONNECTION_FAILURE");
    return cancel_itemKey;
  }

  do { 
    confirm_itemKey = ::select_dialog( init_itemKey, _param_confirm, cancel_itemKey );
    if ( confirm_itemKey == play_itemKey ) {
      init_itemKey = confirm_itemKey;
      if (::confirm_dialog("NoticeMsg__NET_CONF_WAITINGPLAY_BREAK")) {
        break;
      }
    }
    else
      break;
  } while ( !_session.wait_check() );

  return confirm_itemKey;
}

function session_setting(session, mode, info_frame)
{
	local game_exit = false;

	switch( mode )
	{
	case NetworkModeMenuTypes.COOP_MATCH:
	case NetworkModeMenuTypes.PLAYER_MATCH:
		return session_quick_custom(session, mode);
	break;
	}


	// 開始itemKey（もしくはindex値)
	local itemKey = 0;//(layoutの先頭が不定なためindex値で指定);
	itemKey = getItemKey("session_setting");

	// パッド入力
	local input = ::g_input;

	local path = conv_path("system/config/session_ui_setting.psb");
	local config_root = ::util_load_config(path);
	local param = config_root.param;

	// paramを改編する
	_session_setting__merge_param(param);
	// layout変更
	itemKey = _session_setting__change_layout__start_(param, mode)
//	// subitem初期値
//	_session_setting__init_subitem_index(param);


	// 「最後に遊んだゲームモード」として設定
	_session_setting__set_last_play_mode(mode);


	// 設定メニューフレームを生成
	local menu_frame = SettingMenuFrame();
	menu_frame.init(itemKey, param);
	::_session_setting__update_itemstate(session, mode, menu_frame, false);

	// caption変更（init()後の必要あり）
	if (mode == NetworkModeMenuTypes.CREATE_SESSION) 
	{
		menu_frame.update_caption( "caption_2" );
	}


	// （無いなら）説明フレームを生成
	local frame = null;
	if (!info_frame) 
	{
		frame = MenuInfoFrame();
		info_frame = frame;
		info_frame.init();
	}

	// 開く
	menu_frame.open();
	menu_frame.reset();
	// （生成したなら）説明フレーム 開く
	if (frame) 
	{
		info_frame.open();
	}


	itemKey = menu_frame.get_current_itemKey();
	info_frame.set_param(param, itemKey);

	local loop_exit = false;
	while (!loop_exit) 
	{
		local poll_result;

		game_exit = session.wait_check();
		if ( game_exit || input.keyPressed(KEY.B) ) 
		{
			// 終了
			::g_menu_sound.on_back(); // SE再生
			loop_exit = true;
		}
		else 
		// メニューフレームをポーリングする
		if (poll_result = menu_frame.poll()) 
		{
			// なんか変化あり
			if (itemKey == menu_frame.get_current_itemKey()) 
			{
				// 決定ボタンが押された(columnなし)
				// columnが変化した
				switch (itemKey) 
				{
				case "SessionSearch":
				{
					::util_set_auto_pad_id(KEY.A); // 待ちゲーのコントローラ決定 (XXX 本来はselect_dialogで決定すべき)

					menu_frame.backup();
					
					// 待ちゲー開始フラグ
					local start_standby_play = false;
					// マッチプレイ開始フラグ
					local start_match_play = false;
					
					// 検索リスト開始フラグ
					local start_session_list = false;
					
					local confirm_itemKey = ::_session_setting_start_select_dialog(session, config_root.param_confirm_search);
					if (confirm_itemKey == "No" || confirm_itemKey == null) 
					{
						// "いいえ"
						break;
					}
					
					::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
					::set_medal_system_context("PLAYMODE_SEARCH_SESSION", "CONTEXT_TYPE_PLAYMODE");

					// ネットワーク接続確認
					if (::checkStartNetwork() != 0) {
						break;
					}
					
					if (confirm_itemKey == "Yes") 
					{
						// "はい"
						
						// 再検索フラグ
						local retry_search = false;
						
						do 
						{
							retry_search = false;
							
							// セッション検索
							session.search( SESSION_SEARCH_TIMEOUT );
							
							// 待ちダイアログ（リザルトダイアログ付き）
							::g_menu_sound.on_searching(true);
							local res = session.waiting_dialog("NoticeMsg__NET_SEQ_SESSION_SEARCHING");
							::g_menu_sound.on_searching(false);
							if (res) 
							{
								// 検索リスト開始
								start_session_list = true;
								break;	// do_while抜け
							}
							// タイムアウトだった？
							else 
							if (session.wait_check(true) == SessionWaitCheckResult.ERROR_TIMEOUT) 
							{
								// 再検索する？
								local retry_itemKey = select_dialog(
										"Retry", 
										config_root.param_confirm_search_retry, 
										"Back", 
										false
								);
								if (retry_itemKey == "Retry") 
								{
									// 再検索フラグ
									retry_search = true;
								}
							}
							
							// セッション処理状態フラグのクリア
							session.clearStatus();
							
						} while (retry_search)
						
					}
					else 
					if (confirm_itemKey == "Yes_and_Play") 
					{
						// "プレイしながら待つ"
						
						// セッション検索
						// （見つかるまで）
						session.search( 0 );
						
						// 待ちゲー開始
						start_standby_play = true;
					}
					
					// 待ちゲーモード？
					if (start_standby_play) 
					{
						// 監視を開始（現在のSRAMハッシュを保存）
						// 開始条件判定あり
//						::g_emu_sram.start_check( play_replay );
//						::g_emu_sram.start_check( false );
						// 閉じる
						info_frame.close();
						menu_frame.close();
//						::g_menu_bg.close();
						// 待ちゲープレイ開始
						::util_load_script(conv_path(SCRIPT_PLAY_STANDALONE_PATH));
						local res;
						{
							local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
							res = ::play_standalone();
						}
						::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
						::set_medal_system_context("PLAYMODE_SEARCH_SESSION", "CONTEXT_TYPE_PLAYMODE");
						if (res && session.wait_check(true) == SessionWaitCheckResult.COMPLETED) 
						{
							// 検索リスト開始
							start_session_list = true;
						}
						else 
						{
							// セッション処理状態フラグのクリア
							session.clearStatus();
							
							// 開く
//							::g_menu_bg.open();
							menu_frame.open();
							info_frame.open();
							// 説明メッセージ更新
							info_frame.set_param(param, itemKey);
						}
						
					}
					
					// 検索リスト開始
					if (start_session_list) 
					{
						print("start session list\n");
						// 閉じる
						info_frame.close();
						menu_frame.close();
//						::g_menu_bg.close();
						// カスタム検索
						::util_load_script(conv_path("system/script/session_ui_search_list.nut"));
						local res = session_search_list(session, null);
						if (res 
						 && session.wait_check(true) == SessionWaitCheckResult.COMPLETED
						 && session.GetMode() == SessionOperateTypes.JOIN_SESSION
						) {
							// マッチプレイ開始
							start_match_play = true;
						}
						else 
						{
							// 開く
//							::g_menu_bg.open();
							menu_frame.open();
							info_frame.open();
							// 説明メッセージ更新
							info_frame.set_param(param, itemKey);
						}
						
						// セッション処理状態フラグのクリア
						session.clearStatus();
						
					}
					
					// マッチプレイ開始
					if (start_match_play) 
					{
						print("start match play\n");
						
						// XXX : 
						// clearStatus() ~ keep()間は隙間があってはいけない
						session.keep();
						// 閉じる
						info_frame.close();
						menu_frame.close();
						// ::g_menu_bg.close();
						::util_load_script(conv_path(SCRIPT_PLAY_NETWORK_PATH));
						::play_match(session, mode, ::g_emu_task);
						session.done();

						// 開く
//						::g_menu_bg.open();
						menu_frame.open();
						info_frame.open();
						// 説明メッセージ更新
						info_frame.set_param(param, itemKey);
					}
					::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
					::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");
				}
				break;

				case "SessionCreate":
				case "SessionCreateInvite":
				case "SessionCreateParty":
				{
					::util_set_auto_pad_id(KEY.A); // 待ちゲーのコントローラ決定 (XXX 本来はselect_dialogで決定すべき)

					menu_frame.backup();
					
					// 待ちゲー開始フラグ
					local start_standby_play = false;
					// マッチプレイ開始フラグ
					local start_match_play = false;
					
					local param_confirm = config_root.param_confirm_create;
					if (itemKey == "SessionCreateInvite") 
							param_confirm = config_root.param_confirm_create_invite;
					local confirm_itemKey = ::_session_setting_start_select_dialog(session, param_confirm);
					
					if (confirm_itemKey == "No" || confirm_itemKey == null) 
					{
						// "いいえ"
						break;
					}
					
					// ネットワーク接続確認
					if (::checkStartNetwork() != 0) {
						break;
					}
					
					if (itemKey == "SessionCreate") 
					{
						// セッション生成
						if (session.create()) {
							if (confirm_itemKey == "Yes") 
							{
								// "はい"
								
								// 待ちダイアログ（リザルトダイアログ付き）
								::g_menu_sound.on_searching(true);
								local res = session.waiting_dialog("NoticeMsg__NET_SEQ_WAIT_PLAYER_JOIN");
								::g_menu_sound.on_searching(false);
								if (res) 
								{
									// マッチプレイ開始
									start_match_play = true;
								}
								else 
									session.wait_check(); // ダイアログ表示中のログアウトエラーを検出
								
								// セッション処理状態フラグのクリア
								session.clearStatus();
								
							}
							else if (confirm_itemKey == "Yes_and_Play") 
							{
								// "プレイしながら待つ"
								// 待ちゲー開始
								start_standby_play = true;
							}
						} else {
							printf("session.create failed\n");
						}
					}
					else
					//if (itemKey == "SessionCreateInvite") 
					{
						// セッション生成（招待）
						if (session.create(true)) {
							local res = session.waiting_dialog("NoticeMsg__NET_SEQ_WAIT_FRIEND_ROOM");
							if (res) {
								// 招待メールを送信するための処理
								// subject, bodyは関数内部で設定される
								local invite_result = (itemKey == "SessionCreateParty") ? session.sendParty() : session.sendInvite();

								if (invite_result)
								{
									// ダイアログ表示付でセッション状態をチェック
									if( session.wait_check(true) >= SessionWaitCheckResult.ERROR_DISCONNECT )
									{
										// ネットワークエラー
										invite_result = false;
									}
								}

								if (invite_result) {
									// 
									if (confirm_itemKey == "Yes") 
									{
										// "はい"
/*
										// 待ちダイアログ（リザルトダイアログ付き）
										local res = session.waiting_dialog(
											"NoticeMsg__NET_SEQ_WAIT_FRIEND_JOIN" // テキストは「招待した友達」でなく「友達」にすべき?
											);
*/
										// ダイアログ生成
										local guideKey = "GuideBody__CANCEL"; 
										if ( session.isEnableInviteAfterCreateSession() )
											guideKey = (itemKey == "SessionCreateParty") ? "GuideBody__Invite_Party" : "GuideBody__Invite";
										local dialog = NoticeDialog();
										dialog.init();
										dialog.open_by_string( dialog.ConvNoticeMsg("NoticeMsg__NET_SEQ_WAIT_FRIEND_JOIN"), guideKey);

										local input = ::g_input;

										::g_menu_sound.on_searching(true);
										for (;;) 
										{
											res = session.wait_check(true);
											if( res )
											{
												if (res == SessionWaitCheckResult.COMPLETED) 
												{
													// マッチプレイ開始
													start_match_play = true;
												}
												break;
											}

											if (input.keyPressed(KEY.B))
											{
												::g_menu_sound.on_back();
												break;
											}

											// X ボタンで再度招待
											if ( session.isEnableInviteAfterCreateSession() && input.keyPressed(KEY.X) )
											{
												::g_menu_sound.on_enter();
												invite_result = (itemKey == "SessionCreateParty") ? session.sendParty() : session.sendInvite();
												if (!invite_result)
												{
													break;
												}
											}

											wait(0);
										}
										::g_menu_sound.on_searching(false);

										dialog.close();

										dialog = null;

										// セッション処理状態フラグのクリア
										session.clearStatus();
									}
									else if (confirm_itemKey == "Yes_and_Play") 
									{
										// "プレイしながら待つ"
										// 待ちゲー開始
										start_standby_play = true;
									}
								} else {
									// XXX 招待失敗 XXX
//									::result_dialog("NoticeMsg__NET_ERR_DISCONNECT", null, 0, false);
									printf("sendInvite failed\n");
									session.done();
								}
							} else {
								session.wait_check(); // ダイアログ表示中のログアウトエラーを検出
								session.done();
							}
						} else {
							printf("session.create failed\n");
						}
					}
					
					// 待ちゲーモード？
					if (start_standby_play) 
					{
						// 監視を開始（現在のSRAMハッシュを保存）
						// 開始条件判定あり
//						::g_emu_sram.start_check( play_replay );
//						::g_emu_sram.start_check( false );
						// 閉じる
						info_frame.close();
						menu_frame.close();
//						::g_menu_bg.close();
						// 待ちゲープレイ開始
						::util_load_script(conv_path(SCRIPT_PLAY_STANDALONE_PATH));
						local res;
						{
							local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
							res = ::play_standalone();
						}
						::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
						::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");
						if (res && session.wait_check(true) == SessionWaitCheckResult.COMPLETED) 
						{
							// マッチプレイ開始
							start_match_play = true;
						}
						else 
						{
							// 開く
//							::g_menu_bg.open();
							menu_frame.open();
							info_frame.open();
							// 説明メッセージ更新
							info_frame.set_param(param, itemKey);
						}
						
						// セッション処理状態フラグのクリア
						session.clearStatus();
						
					}
					
					// マッチプレイ開始
					if (start_match_play) 
					{
						// マッチプレイ開始
						session.keep();
						// 閉じる
						info_frame.close();
						menu_frame.close();
						// ::g_menu_bg.close();
						::util_load_script(conv_path(SCRIPT_PLAY_NETWORK_PATH));
						::play_match(session, mode, ::g_emu_task);
						session.done();

						menu_frame.open();
						info_frame.open();
						// 説明メッセージ更新
						info_frame.set_param(param, itemKey);
					} else {
						session.done();
					}
					::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE");
					::set_medal_system_context("PLAYMODE_NETWORK_MODE", "CONTEXT_TYPE_PLAYMODE");
				}
				break;

				case "_Debug_CreateManySessions":
				if (poll_result == MenuFramePollResult.DECIDE) 
				{
					menu_frame.backup();
					local num = menu_frame.get_current_subitem_index();
					
					if (confirm_dialog("NoticeMsg__NET_CONF_CREATE_MANY_SESSIONS__DEBUG", num.tostring())) 
					{
						// 大量セッションの生成
						// (ココに記述してください)
						
						
						local timeout = 0;	//timeout無し
						result_dialog("NoticeMsg__NET_SEQ_CREATE_MANY_SESSIONS__DEBUG", num.tostring(), timeout);
						
						// 大量セッションの終了
						// (ココに記述してください)
						
						
					}
				}
				break;

				case "ResetSettings":
				{
					if (confirm_dialog("NoticeMsg__SETTINGS_RESET")) 
					{
						// 設定リセット
						::_session_setting__init_subitem_index(param);
						menu_frame.reset();
						::_session_setting__init_subitem_enable(menu_frame, param);

						result_dialog("NoticeMsg__RES_SETTINGS_RESET");
					}
				}
				break;

				case "Exit":		// EXIT
				{
//					menu_frame.backup();
					loop_exit = true;
				}
				break;

				}

				if (loop_exit) 
					break;

			}
			else 
			{
				// メニューアイテム変更
				itemKey = menu_frame.get_current_itemKey();;
				// 説明メッセージ更新
				info_frame.set_param(param, itemKey);
			}
			if ( poll_result == MenuFramePollResult.SUBITEM_CHANGED ) {
				::_session_setting_on_change(menu_frame, param, itemKey);
				if ( "on_change_setting_ui" in ::g_TitleSession ) {
					::g_TitleSession.on_change_setting_ui(menu_frame, param, itemKey);
				}
			}
		}

		info_frame.draw();
		// 1フレーム休む
		wait(0);
	}

	// 設定をバックアップする（否savedata）
	menu_frame.backup();
	

	// （生成したなら）説明フレーム 閉じる
	if (frame) 
	{
		info_frame.close();
	}
	// 閉じる
	menu_frame.close();

	setItemKey("session_setting",itemKey);

	// ゲーム終了かを返す
	return game_exit;
}

// ゲームモードのみ指定される実質クイックマッチ
function session_quick_custom(session, mode)
{
	local path = conv_path("system/config/session_ui_setting.psb");
	local config_root = ::util_load_config(path);
	local param = config_root.param;

	// paramを改編する
	_session_setting__merge_param(param);

	// 「最後に遊んだゲームモード」として設定
	_session_setting__set_last_play_mode(mode);

	// ゲームモードを設定
	if( "Mode" in param )
	{
		local val = 0;
		switch( mode )
		{
		// NORMAL
		case NetworkModeMenuTypes.COOP_MATCH:
			val = 1;
		break;
		// VERSUS
		case NetworkModeMenuTypes.PLAYER_MATCH:
			val = 2;
		break;
		}
		param["Mode"].subitem.index = val;
		printf("%s Mode %d\n", mode, val);
	}


	if ( session.quick(false) )
	{
		// 待ちダイアログ（リザルトダイアログ付き）
		::g_menu_sound.on_searching(true);
		local res = session.waiting_dialog("NoticeMsg__NET_SEQ_PARTNER_SEARCHING")
		::g_menu_sound.on_searching(false);
		if (res)
		{
			session.keep();
			::util_load_script(conv_path(SCRIPT_PLAY_NETWORK_PATH));
			::play_match(session, mode, ::g_emu_task);
		}
		else
		{
			// ダイアログ表示中のログアウトエラーを検出
			local result = session.wait_check();
		}
		// セッション終了
		session.done();
	}
	else
	{
		printf("session.quick failed\n");
	}

	return session.wait_check(true);
}
