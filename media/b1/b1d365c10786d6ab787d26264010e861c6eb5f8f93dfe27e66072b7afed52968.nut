//----------------------------------------------------------------------
// （コールバックを設定するための）
// SoundTestTaskの派生クラス
//----------------------------------------------------------------------
class SoundTestTaskCallback extends SoundTestTask
{

	constructor()
	{
		::SoundTestTask.constructor( util_get_menu_layerFolder() );
		::SoundTestTask.setPackageRegionTag( get_package_regionTag() );
		::SoundTestTask.setLanguageTag( ::sys_get_language_tag() );
		rsc_sndlist = null;
		soundlist_json = null;
		devid = ::get_current_title_dev_id();
		local title_item = ::copy_PSBValue(::get_title_item(devid));
		local specTag = System.getSpec();
		if ( (specTag in title_item) && ("install_rom" in title_item[specTag]) ) {
			::SoundTestTask.setInstallRom( title_item[specTag]["install_rom"] );
		}
		if (specTag == "win"){
			devid = 1;
		}
	}

//	function onFilepath(path, dev_id)
	function onFilepath(params)
	{
		local checked_path = conv_checked_path(params.short_path, params.dev_id);
		if (checked_path == null) 
			checked_path = "";	// 空文字にしておく
		printf("onFilepath(\"%s\", %d) : %s\n", params.short_path, params.dev_id, checked_path);
		
		params.short_path = checked_path;
		params.dev_id = get_conv_path_result_dev_id();
		
		return params;
	}

	function onGetBackupObjects(params)
	{
		local ret = null;
		return ret;
	}

	function save_playlist()
	{
		system(conv_path("system/script/backup_playlist.nut"));
		local backup_playlist = BackupPlaylist(this);
		backup_playlist.autosave_playlist();
		backup_playlist = null;
		BackupPlaylist = null;
	}

	function load_playlist(_config)
	{
		system(conv_path("system/script/backup_playlist.nut"));
		local backup_playlist = BackupPlaylist(this);
		if ( !::get_backup_is_disabled() && !backup_playlist.autoload_playlist() ) 
		{
			local is_create_playlist = false;
			if ( backup_playlist.autoload_playlist_old_version() ) { // 存在しなかった場合、古い物も読んでみる
				// 古い物が存在した場合、インポートを選択肢に追加
				local result = ::select_dialog("Import", _config["param_confirm_import"], "No");
				switch (result) {
				case "Yes":
					this.ClearPlaylist();
					is_create_playlist = true;
					break;

				case "Import":
					is_create_playlist = true;
					break;

				case "No":
					this.ClearPlaylist();
					break;
				}
			}
			else if (confirm_dialog("NoticeMsg__SOUNDMODE_MAKESAVEDATA")) 
			{
				is_create_playlist = true;
			}
			if ( is_create_playlist )
			{
				//新規でファイルを作成
				backup_playlist.autosave_playlist();
			}
		}
		backup_playlist = null;
		BackupPlaylist = null;
	}

	// ---- ROMのパッチ当て
	function set_patch(id = 0)
	{
		if(id) devid = id;
		//パッチ適用
		{
			local path = conv_path("system/config/soundlist.psb");
			if(rsc_sndlist == null){
				// 必要なリソースをロード
				rsc_sndlist = Resource();
				rsc_sndlist.load(path);
				while (rsc_sndlist.loading)	wait(0);
			}
			//指定されたidのデータを取得
			if("soundplayer" in rsc_sndlist.find(path).root){
				local soundlist = rsc_sndlist.find(path).root.soundplayer;
				foreach (val in soundlist) 
				{
					local id = val.game_id;
					if(id == devid){
						soundlist_json = val;
						print(format("+++++ find from sound list %d[%s]\n", id, get_item_string(val.title)));
					}
				}
			}else{
				soundlist_json = rsc_sndlist.find(path).root;
			}
			//アレンジサウンドのファイルリスト取得
			if("arrenge_sound" in rsc_sndlist.find(path).root){
				arrenge_list_json = rsc_sndlist.find(path).root.arrenge_sound;
			}
		}

		if(soundlist_json != null){
			if ("patch" in soundlist_json) {
				local patchlist = soundlist_json.patch;
				foreach (val in patchlist) 
				{
					local adr = val.address;
					local org = val.org;
					local dat = val.patch;
					print(format("+++++ patch %06X:%02X\n", adr,dat));
					if(::g_emu_task.getRomValue(8,adr) != org){
						print(format("----------------- patch error  %X:%X(%X) -> %X\n", adr,org,::g_emu_task.getRomValue(8,adr),dat));
					}
					::g_emu_task.setRomValue(8,adr,dat);
				}
			}
			if ("stopmaincpu" in soundlist_json) {		//指定フレーム後にメインCPUをとめる
				local time = soundlist_json.stopmaincpu;
				::g_emu_task.pause = false;
				wait(time);
				::g_emu_task.stopMainCpu();
				::g_emu_task.pause = true;
			}else{
				wait(10);
			}
		}
	}
	function unset_patch()
	{
		//パッチを戻す
		if(soundlist_json != null){
			if ("patch" in soundlist_json) {
				local patchlist = soundlist_json.patch;
				foreach (val in patchlist) 
				{
					local adr = val.address;
					local org = val.org;
					local dat = val.patch;
					print(format("+++++ patch %X:%X\n", adr,org));
					::g_emu_task.setRomValue(8,adr,org);
				}
			}
		}
	}
	function getArrengeFilename(id)
	{
		if(arrenge_list_json != null){
			id = id - 0x101;
		    return arrenge_list_json[id];

		}else return null;
	}

	rsc_sndlist = null;
	soundlist_json = null;
	arrenge_list_json = null;
	devid = 0;
};


//----------------------------------------------------------------------
// サウンドテスト
//----------------------------------------------------------------------
function play_soundmode()
{
	local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE_ONLY_MODE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_JUKEBOX");
	local game_exit = 0;
	::g_menu_nowloading.setCoord(0,0);
	::g_menu_nowloading.open(NowLoadingTypes.NOW_LOADING, null);

	// コマンド用ローカル変数
	local cmd,req;
	local itemKey = "SoundListNormal";
	local is_loadrom = false;
	local is_noerror = true;
	// SoundTestTask 生成
	local soundtest_task = SoundTestTaskCallback();
	local devid = ::get_current_title_dev_id();

	// sound task 初期化
	local repeat_setter = ::g_input.createKeyRepeatSetter(KEY.DIRECTION|KEY.L|KEY.R, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
	soundtest_task.totalInput = ::g_input;
	soundtest_task.emuTask = ::g_emu_task;
	soundtest_task.PackageDevId = devid;

	::g_emu_task.overdrive = 0;

	// エミュレータ作動
	while(!::g_emu_task.initialized) 
		wait(0);

//	print("--- soundsetting %d\n",::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_channel());
	// emuのOverDriveを行わない。
	::g_emu_task.overdrive = 0;

	// メニューBGM 停止
	::g_menu_sound.lock_bgm(true);

	::g_emu_task.pause = true;
	// EmuTaskがInitializeSuccessでない可能性があるため
	// PS3でも同様に再初期化を兼ねて行う。
	// ↓

	//PSPではポーズ解除時に表示管理用のワークを確保するため
	//サウンドモードであることを先に設定しておく
	{
		::g_emu_task.enterSoundTest();
		request_re_init_emulator();
		re_init_emulator();

		// エミュレータ作動
		if(!::g_emu_task.initialized) 
			wait(0);
	}
	::g_emu_task.pause = true;
	::g_emu_task.visible = false;
	::g_emu_task.reset(false);
	::g_emu_task.enterSoundTest();


	set_layer_scale(soundtest_task);	// （将来的には廃止）

	//開いている間にほかのリソースをロード
	local path = conv_path("system/config/mode_soundmode.psb");
    local config = ::util_load_config(path);
    local param = config["param"];

	// クロージャ
	// 初期化フローでのロード失敗系comd処理
	local _sound_cmd__on_boot = function(_is_noerror) : (soundtest_task)
	{
		local cmd;
		do{
			cmd = soundtest_task.Cmd;
			if(cmd != 0){
				switch(cmd) {
				case 0xec:		// 致命的エラー
					{
						// 必要データのロード失敗
						local errKey = [
								"NoticeMsg__SOUNDMODE_LOAD_FAILED",
								"NoticeMsg__SOUNDMODE_ERROR_EXIT"
						];
						// ロード失敗 & 終了を通知ダイアログで表示
						result_dialog(errKey);
						soundtest_task.Message = 0;
						_is_noerror = false;
					}
					print("--- load fail\n");
					break;
				case 0xed:		// リトライダイアログ
					{
						// 必要データのロード失敗
						local errKey = [
								"NoticeMsg__SHARED_DATA_LOADING_FAILED__SOUNDDATA",
						];
						// (リトライのときだけMessage2を使う：多重読み込みが発生するため)
						// 通知ダイアログ (リトライ無し)
						result_dialog(errKey);
						soundtest_task.Message2 = 0;	// キャンセル(諦める)
					}
					break;
				}
			}
		}while(cmd == 0xed);		//リトライが発生した場合はもう一回回す(#0013727)
		return _is_noerror;
	}

	// サウンドプレイヤ初期化待ち(サウンドプレイヤ基本リソースロードエラー処理)
	do{
		// 初期化フローでのロード失敗系comd処理
		is_noerror = _sound_cmd__on_boot(is_noerror);
		wait(0);
	}while(!soundtest_task.initialized && (is_noerror == true));

	////////////////////////////////////////////////// モノラル/ステレオ設定
	if(::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).get_channel() == 0){
		//mono
		print("+++++ SETTING_SOUND : mono\n");
		soundtest_task.setChModeMono();
	}else{
		print("+++++ SETTING_SOUND : stereo\n");
		soundtest_task.setChModeStereo();
	}


	// 説明フレームを生成
	local info_frame = MenuInfoFrame();
	info_frame.init();
	
	if(!is_noerror){
		::g_menu_nowloading.close();	// 「is_noerror」が 0 の時にローディングが消されずにここまですっ飛ばされるのでここで消去
	}else{
		// add isshiki
		// bug tracks 13320
		// 主にサウンドデータが読めなかったので終了
		if (::g_emu_task.getInitializeSuccess() == false)
		{
			// ロード失敗 & 終了を通知ダイアログで表示
			::g_menu_nowloading.close();
			result_dialog("NoticeMsg__SOUNDMODE_ERROR_EXIT");
			wait(1);
			::g_emu_task.pause = true;
			::g_emu_task.leaveSoundTest();
//			request_re_init_emulator();
			soundtest_task = null;
			::g_menu_sound.lock_bgm(false);
			info_frame = null;
			return game_exit;
		}
		print("--- soundtest_task initialized \n");
		//揮発メモリを破壊するセーブ、ロードが終わるまではエミュレータを止めておく
		::g_emu_task.pause = true;

		//パッチ適用
		soundtest_task.set_patch();

		// specによってはセーブに必要な容量があるかチェックして警告
		local free_ok = ::is_backup_free_space_ok([BackupSegmentTypes.SOUND_PLAY_LIST, BackupSegmentTypes.TITLE_SOUND_PLAY_LIST]);

		// playlist読み込み
		if ( free_ok )
			soundtest_task.load_playlist(config);

		//現在インストールされているタイトルデータ読み込み(XBOX360で16まである)
		for (local i = 1; i <= 20 ; i++){
			local purchased = ::g_systemdata.get_data_purchase_record( i );
			if(purchased){
				soundtest_task.EnableGameTitle(i);
			}
			if (System.getSpec() == "win"){
				soundtest_task.EnableGameTitle(i);
			}
		}

	    //ロード、セーブが終わったのでエミュレータの動作を再開（ユーティリティで破壊された揮発メモリへのサウンド読み込みが行われる）
//	    ::g_emu_task.pause = false;				//常に1本目からROMを読むようになったのでポーズ解除の必要なし
	    wait(1);

	    //読み終わったらオープン
	    soundtest_task.Open();
	
		// 画面が出るまで待つ
		while(soundtest_task.isWindowOpen() == 0)
			wait(0);

		info_frame.open();
		info_frame.set_param(param, itemKey);
	

		//読み込み完了したのでNowLoadingを消す
		::g_menu_nowloading.close();
		if(is_noerror){
		}

		for (;is_noerror;) {
			game_exit = session_wait_check();
			if (game_exit) {
				soundtest_task.Message = 1;
				break;
			}

			local req = 0;
			cmd = soundtest_task.Cmd;
			if(cmd != 0){
				switch(cmd) {
				case 1:			//曲リクエスト
					req = soundtest_task.Req;
//					print(format("+++++ sound req : %x\n", req));
					if((req & 0xffff) < 0x100){
						::g_emu_task.setSoundTest(req & 0xffff);
					}else{
						if((req & 0xff00) == 0x200){
							wait(req & 0xff);
							break;
						}
						if((req & 0xffff) == (0x100+99)){		// アレンジリクエスト99：曲FADE OUT
							::g_menu_sound.stop_bgm(60);			//1000msでフェード
						}else if((req & 0xffff) == (0x100+100)){		// アレンジリクエスト100：曲ストップ
							::g_menu_sound.stop_bgm(2);			//10msでフェード
						}else{
							soundtest_task.setMenuBgmCapture( ::g_menu_sound.get_bgm_id(), false );
						    ::g_menu_sound.stop_bgm();
						    ::g_menu_sound.setup_main_bgm(req&0xff);
						    while (!::g_menu_sound.is_bgm_setuped())
						      wait(0);

						    ::g_menu_sound.lock_bgm(false);
							soundtest_task.setMenuBgmCapture( ::g_menu_sound.get_bgm_id(), true );
						}
					}
					break;
				case 2:			// 説明メッセージ更新
					soundtest_task.getGuide();
					info_frame.set_param(param, soundtest_task.Guide);
					break;
				case 0x10:			//曲リクエスト(memwrite)メモリIOに直接書き込み
					req = soundtest_task.Req;
					::g_emu_task.stopArrSound();
					::g_emu_task.setRomValue(8,soundtest_task.Address , req);
//					print(format("+++++ sound req mem : %x:%x\n", soundtest_task.Address,req));
					break;
				case 0x11:			//曲リクエスト(ramwrite)
					req = soundtest_task.Req;
					::g_emu_task.stopArrSound();
					::g_emu_task.setRamValue(8,soundtest_task.Address , req);
//					print(format("+++++ sound req ram : %x:%x\n", soundtest_task.Address,req));
					break;
				case 0xe0:		// USER Listに追加
					{
						local strfmt = get_notice_string("NoticeMsg__SOUNDMODE_APPEND", null);
						local msg = format(strfmt, soundtest_task.StrResult,soundtest_task.IntResult);
						if (confirm_dialog_msg(null,msg)){
							soundtest_task.Message = 1;
						}else{
							soundtest_task.Message = 0;
						}
						break;
					}
					break;
				case 0xe1:		// USER Listから削除
					{
						local strfmt = get_notice_string("NoticeMsg__SOUNDMODE_REMOVE", null);
						local msg = format(strfmt, soundtest_task.StrResult,soundtest_task.IntResult);
						if (confirm_dialog_msg(null,msg)){
							soundtest_task.Message = 1;
						}else{
							soundtest_task.Message = 0;
						}
						break;
					}
					break;
				case 0xe2:		// USER List最大
					result_dialog("NoticeMsg__SOUNDMODE_COUNTOVER");
					soundtest_task.Message = 0;
					break;
				case 0xec:		// 致命的エラー
					{
						// 必要データのロード失敗
						local errKey = [
								"NoticeMsg__SOUNDMODE_LOAD_FAILED",
								"NoticeMsg__SOUNDMODE_ERROR_EXIT"
						];
						// ロード失敗 & 終了を通知ダイアログで表示
						result_dialog(errKey);
						soundtest_task.Message = 0;
					}
					break;
				case 0xed:		// リトライダイアログ
					{
						// 必要データのロード失敗
						local errKey = [
								"NoticeMsg__SHARED_DATA_LOADING_FAILED__SOUNDDATA",
								"NoticeMsg__AUTO_LOADING_FAILED__ADD_CONF__RETRY"
						];
						// 確認ダイアログ(リトライのときだけMessage2を使う：多重読み込みが発生するため)
						if (confirm_dialog(errKey)) 
							soundtest_task.Message2 = 1;	// リトライ
						else 
							soundtest_task.Message2 = 0;	// キャンセル(諦める)
						
					}
					break;
				case 0xf0:		// サウンド用ROM読み込み
					printf("+++++ rom loaded %s(%s)\n", soundtest_task.RomName,soundtest_task.RomArch);
					soundtest_task.TimerPause = true;
					//エミュレータ終了
					::g_emu_task.pause = true;
					reset_emulator();
					wait(1);
					::g_emu_task.enterSoundTest();
					is_loadrom = false;
					while (1) 
					{
						//サウンドテストはすべて一番先頭のリージョンで処理する
						local regionTag = get_first_game_regionTag();
//						::g_emu_task.request_re_init_emulator(regionTag, soundtest_task.RomName, soundtest_task.RomArch, soundtest_task.Volume);
						request_re_init_emulator(regionTag, soundtest_task.RomName, soundtest_task.RomArch, soundtest_task.Volume);
						// emu再初期化
//						::g_emu_task.re_init_emulator();
						re_init_emulator();
						::g_emu_task.overdrive = 0;
	
						while (!::g_emu_task.initialized) {
							wait(0);
						}

						// 初期化成功？
						if (::g_emu_task.initializeSuccess) 
						{
							is_loadrom = true;
							break;
						}

						// 失敗
						local errKey = [
								"NoticeMsg__SHARED_DATA_LOADING_FAILED__SOUNDDATA",
								"NoticeMsg__AUTO_LOADING_FAILED__ADD_CONF__RETRY"
						];
						// 確認ダイアログ
						if (retry_dialog(errKey)) 
							continue;	// リトライ
						else 
							break;	// キャンセル(諦める)
					}
					if (is_loadrom) 
					{
						::g_emu_task.pause = true;
						::g_emu_task.visible = false;
						::g_emu_task.reset(false);
						::g_emu_task.enterSoundTest();
						soundtest_task.set_patch(soundtest_task.getNewDevId());
						::g_emu_task.pause = false;
						wait(soundtest_task.EmuWait+3);				//Z80初期化のため数フレーム回す
						soundtest_task.TimerPause = false;
						soundtest_task.Message3 = 0;	// ロード終了通知(0:正常終了)
					}
					else 
						soundtest_task.Message3 = 1;	// ロード終了通知(1:ロード失敗)
					break;
				case 0xf1:		// WAIT
					wait(0);
					break;
				case 0xf3:		//SoundVolume
					break;
				case 0xe8:		// SAVE問い合わせ
					if ( !::get_backup_is_disabled() ) {
						// specによってはセーブに必要な容量があるかチェックして警告
						local exec_save = false;
						local check_segments = [{type = BackupSegmentTypes.SOUND_PLAY_LIST}, {type = BackupSegmentTypes.TITLE_SOUND_PLAY_LIST}];
						local free_ok = ::is_backup_free_space_ok(check_segments);
						if ( free_ok ) {
							local existent = true;
							for (local no = 0; no < check_segments.len(); no++) { 
								if ( "existent" in check_segments[no] && !check_segments[no]["existent"]) { 
									existent = false;
								}
							}
							exec_save = ::confirm_dialog( existent ? "NoticeMsg__SOUNDMODE_SAVE" : "NoticeMsg__SOUNDMODE_MAKESAVEDATA" );
						}
						if ( exec_save ) 
							soundtest_task.save_playlist(); //セーブします
						else {
							::result_dialog( "NoticeMsg__AUTO_SAVING_PLAYLIST_FAILED" );
						}
						soundtest_task.Message = 1;
					}else{
						soundtest_task.Message = 0;
					}
					break;
				case 0xfe:		// 終了通知
					if (confirm_dialog("NoticeMsg__SOUNDMODE_EXIT")) {
						soundtest_task.Message = 1;
					}else{
						soundtest_task.Message = 0;
					}
					break;
				}
				if ((cmd == 0xff)||(cmd == 0xec)) {		//終了
					break;
				}
			}
			if (SystemEtc.IsNeedPausing()) {
				local timer = 0;
				::g_emu_task.pause = true;
				soundtest_task.TimerPause = true;
				::g_menu_sound.pause_bgm(true);
				while (SystemEtc.IsNeedPausing()) 
				{
					timer = 30;
					wait(0);
				}
				while (--timer > 0) wait(0);
				::g_menu_sound.pause_bgm(false);
				::g_emu_task.pause = false;
				soundtest_task.TimerPause = false;
			}
			info_frame.draw();
			// 1フレーム休む
			wait(0);
		}
	}

	// 閉じる
	info_frame.close();

	//パッチを戻す
	soundtest_task.setMenuBgmCapture( ::g_menu_sound.get_bgm_id(), false );
	soundtest_task.unset_patch();
	soundtest_task = null;
	::g_emu_task.pause = true;
	::g_emu_task.leaveSoundTest();

	//ROMを戻す
	request_re_init_emulator();
	// emu強制再初期化
	re_init_emulator(null, true);
	while (!::g_emu_task.initialized) {
		wait(0);
	}
	::g_emu_task.pause = true;
	reset_emulator();
	wait(15);				//終了エフェクト待ち
	info_frame = null;


	// メニューBGM 再生
    ::g_menu_sound.stop_bgm();
    ::g_menu_sound.setup_main_bgm();
    while (!::g_menu_sound.is_bgm_setuped())
      wait(0);
	::g_menu_sound.lock_bgm(false);

	return game_exit;
}
