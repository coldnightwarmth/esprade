//----------------------------------------------------------------------
// モードメニュー（ネットワーク）
//----------------------------------------------------------------------

// サブ処理

//----------------------------------------------------------------------
// クイックマッチ生成
function session_quick(session, mode)
{
	// ネットワーク接続確認
	if (::checkStartNetwork() != 0) {
		return session.wait_check(true);
	}
	// セッション開始可能なアイドル状態か
	if ( !session.isIdle() ) {
		::result_dialog("NoticeMsg__NET_SEQ_CONNECTION_FAILURE");
		return session.wait_check(true);
	}

	::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode(LastPlayMode.QUICK_MATCH);
	if (session.quick()) {
		// 待ちダイアログ（リザルトダイアログ付き）
		::g_menu_sound.on_searching(true);
		local res = session.waiting_dialog("NoticeMsg__NET_SEQ_PARTNER_SEARCHING");
		::g_menu_sound.on_searching(false);
		if (res) {
			session.keep();
			::util_load_script(conv_path(SCRIPT_PLAY_NETWORK_PATH));
			::play_match(session, mode, ::g_emu_task);
		}
		else
		{
			// ダイアログ表示中のログアウトエラーを検出
			local result = session.wait_check();
		}
		printf("session.quick done. (waiting res=%s)\n", res);
		// セッション終了
		session.done();
	} else {
		printf("session.quick failed\n");
	}
	return session.wait_check(true);
}


//----------------------------------------------------------------------
// 招待起動時用
function session_boot_invite(session, mode)
{
	return ::_session_recv_invite(session, mode, "acceptBootInvited");
}

//----------------------------------------------------------------------
// 招待されたセッションへ接続
function session_recv_invite(session, mode)
{
	return ::_session_recv_invite(session, mode, "recvInvite");
}

function _session_recv_invite(session, mode, join_func)
{
	// ネットワーク接続確認
	if (::checkStartNetwork() != 0) {
		session.cancelAcceptInvited();
		return session.wait_check(true);
	}
	//::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode(LastPlayMode.QUICK_MATCH);
	if (session[join_func]()) {
		// 待ちダイアログ（リザルトダイアログ付き）
		if (session.waiting_dialog("NoticeMsg__NET_SEQ_INVITE_SEARCHING")) {
			printf("invite wait succeeded\n");
			local room_dev_id = session.getInvitedDevId();
			if ( room_dev_id != ::get_current_title_dev_id() ) {
				printf("dev_id = %d -> room_dev_id = %s\n", ::get_current_title_dev_id(), room_dev_id);
				::mode_main_change_title_by_dev_id(room_dev_id); // 現在のゲームと招待されたゲームが違えば切替
			}
			else {
				::mode_main_set_presence_game_title(null); // リッチプレゼンスのタイトルのみ更新
			}
			::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE"); // ゲームタイトルが決定したので、リッチプレゼンス本文を更新
			// マッチプレイ開始
			session.init_setting_own(true, true);
			session.keep();
			::util_load_script(conv_path(SCRIPT_PLAY_NETWORK_PATH));
			::play_match(session, mode, ::g_emu_task);
			// セッション終了
			session.done();
		} else {
			// 招待セッション参加失敗
			local msgKey = session.getCurrentErrorMsgKeyRecvInvite();
			session.done();
			printf("invite wait failed\n");
			session.waiting_dialog( msgKey );
		}
	} else {
		// 招待確認で失敗(招待メール確認UIでキャンセルした場合も含む)
		printf("session.%s failed.\n", join_func);
	}

	local last_dev_id = ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).get_last_dev_id();
	if ( last_dev_id != ::get_current_title_dev_id() ) {
		::mode_main_change_title_by_dev_id(last_dev_id); // セッション接続に失敗した場合に備え、タイトル切替
	}
	::set_medal_system_presence("PRESENCE_PLAY_TEMPLATE"); // セッション接続に失敗した場合に備え、リッチプレゼンス本文を更新

	return session.wait_check(true);
}
