//----------------------------------------------------------------------
// MATCH PLAY （ダミー）
//----------------------------------------------------------------------
local mode = vargc > 0 ? vargv[0] : null;

//function play_match_dummy(mode)
{
	if (::checkStartNetwork() != 0) {
		return;
	}
	local session = ::g_CommonSession;
	// クイックマッチ開始
	session.quick();
	// 待ちダイアログ（リザルトダイアログ付き）
	if (session.waiting_dialog("NoticeMsg__NET_SEQ_PARTNER_SEARCHING")) {
		// セッションを継続状態にする
		printf("wait done! session keeping\n");
		session.keep();
		system(conv_path(SCRIPT_PLAY_NETWORK_PATH));
		::play_match(session, null, ::g_emu_task);
	} else {
		printf("session start failed\n");
	}
	// セッション終了
	printf("matching done\n");
	session.done();
}

