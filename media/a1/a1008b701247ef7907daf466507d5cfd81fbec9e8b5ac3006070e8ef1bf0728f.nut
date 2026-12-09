//----------------------------------------------------------------------
// autosave用ダイアログ(thread駆動)
//----------------------------------------------------------------------

class AutosaveWaitDialog
{
	msgKey = null;

	autosave_dialog_abort = null;
	autosave_dialog_end = null;
	autosave_dialog_opened = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_msgKey) 
	{
		msgKey = _msgKey;

		autosave_dialog_abort = false;
		autosave_dialog_end = true;
		autosave_dialog_opened = false;
	}

	//------------------------------
	// TryAutosave() 用 通知ダイアログ表示
	// （open/closeの時間が惜しいからthreadで処理する）
	//------------------------------
	function _autosave_wait_dialog_thread()
	{
		autosave_dialog_end = false;
		print("_autosave_wait_dialog_thread()\n");

//新規モーションダイアログへの置き換え
		local dialog = MotionDialogInfo();

		local _msg = 0;
		local _caution = DIALOG_INFO_CAUTION_NO;
		if (msgKey == "NoticeMsg__AUTO_SAVING_SYTEMDATA") {
			_msg = DIALOG_INFO_SAVEDATA_SAVE;
			_caution = DIALOG_INFO_CAUTION_YES;
		} else if (msgKey == "NoticeMsg__AUTO_SAVING_REPLAYDATA") {
			_msg = DIALOG_INFO_REPLAYDATA_SAVE;
			_caution = DIALOG_INFO_CAUTION_YES;
		} else if (msgKey == "NoticeMsg__AUTO_LOADING_REPLAYDATA") {
			_msg = DIALOG_INFO_REPLAYDATA_LOAD;
		} else if (msgKey == "NoticeMsg__RANKING_LEADER_BOARD_DOWNLOADING_REPLAY") {
			_msg = DIALOG_INFO_LEADERBOARD_REPLAYDATA_DOWNLOAD;
		} else if (msgKey == "NoticeMsg__FAIL_SCORE_UPLOAD") {
			_msg = DIALOG_INFO_LEADERBOARD_REPLAYDATA_UPLOAD;
		} else if (msgKey == "NoticeMsg__AUTO_SAVING_SYTEMDATA_LOCALRANKING_DEL") {
			_msg = DIALOG_INFO_LOCALRANKING_DEL;
			_caution = DIALOG_INFO_CAUTION_YES;
		}

		dialog.init(_msg,_caution);
		dialog.direct_open();

		
		autosave_dialog_opened = true;
		
		while (!autosave_dialog_abort) 
			wait(0);
		
		dialog.close();
		
		dialog = null;
		
		autosave_dialog_abort = false;
		autosave_dialog_end = true;
		autosave_dialog_opened = false;
		// thread終了
	}

	//------------------------------
	// 
	//------------------------------
	function Start(openedWait=false) 
	{
		::g_menu_nowloading.visible(false);
		if (autosave_dialog_end == true) 
		{
			// autosave_waitダイアログをthreadで表示
			autosave_dialog_abort = false;
			fork( _autosave_wait_dialog_thread.bindenv(this) );
			// 
			if (openedWait) 
			{
				while (!autosave_dialog_opened) 
					wait(0);
			}
		}
	}

	//------------------------------
	// 
	//------------------------------
	function IsOpened() 
	{
		return (autosave_dialog_opened == true);
	}

	//------------------------------
	// 
	//------------------------------
	function IsEnd() 
	{
		return (autosave_dialog_end == true);
	}

	//------------------------------
	// 
	//------------------------------
	function WaitEnd() 
	{
		// autosave_waitダイアログclose
		if (autosave_dialog_end == false) 
		{
			autosave_dialog_abort = true;
			
			while (autosave_dialog_abort) 
				wait(0);
		}
		::g_menu_nowloading.visible(true);
	}

};




