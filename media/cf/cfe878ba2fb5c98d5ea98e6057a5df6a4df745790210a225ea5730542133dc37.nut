//----------------------------------------------------------------------
// 起動時テストメニュー
//----------------------------------------------------------------------

g_ResourceMeter <- false;


function bootup_test_menu()
{
//print("start test\n");

	local game_exit = false;

	// 開始itemKey（もしくはindex値)
	local itemKey = 0;  // "Setting";
	itemKey = getItemKey("bootup_test_menu");

	// パッド入力
	local input = ::g_input;

	local path = conv_path("system/config/_bootup_test_menu.psb");
	// 必要なリソースをロード
	local rsc = Resource();
	rsc.load(
			path
	);
	while (rsc.loading)
		wait(0);
	
	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param);

	local title_prof = get_current_title_prof();
	if ("ketsui_test_rewind" in title_prof) {//存在すればレイアウト変更
		param.layout = [
			"Test_GameStart", 
			"Test_ModeMain_Rewind", 
			"Test_ModeMain_DynamicTraining", 
			"Test_ModeMain_Osarai", 
			"Test_ModeMain_AcChallenge", 
		];
	}

	// メニューフレームを生成
	local menu_frame = SettingMenuFrame();
	menu_frame.init(itemKey, param);

	// 開く
	menu_frame.open();

	itemKey = menu_frame.get_current_itemKey();

	local first_set = true;
	local loop_exit = false;
	while (!loop_exit && !game_exit) 
	{
		if (System.getSpec() != "nx") {
			game_exit = session_wait_check();
			if (game_exit) break;
		}

		if (input.keyPressed(KEY.B)) 
		{
			// 終了（現状なにもしない）
		}
		else 
		// pauseメニューフレームをポーリングする
		if (menu_frame.poll() || first_set) 
		{
			// なんか変化あり
			if (itemKey == menu_frame.get_current_itemKey() && !first_set) 
			{
				// 決定ボタンが押された
				switch (itemKey) 
				{
				case "Test_GameStart":
				{
					menu_frame.close();
					::exec_mode_normal();
					menu_frame.open();
				}
				break;

				case "Test_ModeMain_Rewind":
				case "Test_ModeMain_DynamicTraining":
				case "Test_ModeMain_Osarai":
				case "Test_ModeMain_AcChallenge":
				{
					switch (itemKey) {
					case "Test_ModeMain_Rewind":          g_ketsui_test_force_rewind = 1;     break;
					case "Test_ModeMain_DynamicTraining": g_ketsui_test_dynamic_training = 1; break;
					case "Test_ModeMain_Osarai":          g_ketsui_test_osarai = 1;           break;
					case "Test_ModeMain_AcChallenge":     g_ketsui_test_ac_challenge = 1;     break;
					}

					menu_frame.close();
					::util_load_script( conv_path(SCRIPT_MODE_NORMAL_PATH) ); // 各タイトルを起動
					local result = ::mode_normal(null);
					menu_frame.open();
				}
				break;

				case "Test_ModeMain":
				{
					menu_frame.close();
					boot_menu(); // メインメニュー起動
					menu_frame.open();
				}
				break;

				case "Test_ModeLogo":
				{
					menu_frame.close();
					system(conv_path("system/script/mode_logo.nut"));
					mode_logo_all();	// (全部入りロゴ)
					sweep_mode_logo();
					delete sweep_mode_logo;
					menu_frame.open();
				}
				break;

				case "Test_ModeNormal":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system( conv_path(SCRIPT_MODE_NORMAL_PATH) );
					mode_normal(null);
					mode_normal = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_ModeNetwork":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system( conv_path(SCRIPT_MODE_NETWORK_PATH) );
					mode_network(null);
					mode_network = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_ModeNetwork_Adhoc":
				break;

				case "Test_ModeReplay":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system( conv_path(SCRIPT_MODE_REPLAY_PATH) );
					mode_replay(null);
					mode_replay = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_ModeSetting":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system( conv_path(SCRIPT_MODE_MISC_PATH) );
					mode_option(null);
					mode_option = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_Information":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path("system/script/mode_misc.nut"));
					mode_misc(null);
					mode_misc = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_ModeManual":
				{
					menu_frame.close();
					system(conv_path("system/script/motion_process.nut"));
					system(conv_path(SCRIPT_SOFTWARE_MANUAL_PATH));
					mode_manual();
					mode_manual = null;
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_CommandList":
				{
					menu_frame.close();
					system(conv_path("system/script/mode_command.nut"));
					mode_command(false);
					mode_command = null;
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SoundPlayer":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path("system/script/play_soundmode.nut"));
					play_soundmode();
					play_soundmode = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SettingController":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SETTING_CONTROLLER_PATH));
					mode_setting_pad(null);
					mode_setting_pad = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SettingScreen":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SETTING_SCREEN_PATH));
					setting_screen(null);
					setting_screen = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SettingSound":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SETTING_SOUND_PATH));
					setting_sound(null);
					setting_sound = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SettingSavedata":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SETTING_SAVEDATA_PATH));
					setting_savedata(null);
					setting_savedata = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_SettingEtc":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SETTING_ETC_PATH));
					setting_etc(null);
					setting_etc = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_NormalPlay":
				{
					menu_frame.close();
					system(conv_path(SCRIPT_PLAY_STANDALONE_PATH));
					::play_standalone();
					play_standalone = null;
					menu_frame.open();
				}
				break;

				case "Test_MatchPlay":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_play_match.nut"),0);
					menu_frame.open();
				}
				break;

				case "Test_TimeAttackPlay":
				{
					menu_frame.close();
					system(conv_path("system/script/play_timeattack.nut"));
					play_timeattack();
					play_timeattack = null;
					menu_frame.open();
				}
				break;

				case "Test_QuickMatch":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path("system/script/mode_network_sub.nut"));
					session_quick(::g_CommonSession, NetworkModeMenuTypes.QUICK_MATCH);
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_CustomSearch":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SESSION_UI_SETTING_PATH));
					session_setting(::g_CommonSession,NetworkModeMenuTypes.CUSTOM_SEARCH, null);
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_CreateMatch":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path(SCRIPT_SESSION_UI_SETTING_PATH));
					session_setting(::g_CommonSession,NetworkModeMenuTypes.CREATE_SESSION, null);
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_InviteCheck":
				{
				}
				break;

				case "Test_PlayOtherGames":
				{
					menu_frame.close();
					::g_menu_bg.open();
					system(conv_path("system/script/select_other_games.nut"));
					select_other_games(null);
					select_other_games = null;
					::g_menu_bg.close();
					::g_menu_bg.pre_release();
					menu_frame.open();
				}
				break;

				case "Test_Opening":
				{
					menu_frame.close();
					system(conv_path("system/script/menu_sound.nut"));
					system(conv_path("system/script/mode_opening.nut"));
					if ( ::g_wipe.getOpacity() != 0 ) 
						::g_wipe.close(false);
					menu_frame.open();
				}
				break;

				case "Test_NoticeMsg":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_notice.nut"));
					menu_frame.open();
				}
				break;

				case "Test_MenuInfoMsg":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_menu_info.nut"));
					menu_frame.open();
				}
				break;

				case "Test_FontIcon":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_font_icon.nut"));
					menu_frame.open();
				}
				break;

				case "Test_IntegratedInput":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_input.nut"));
					menu_frame.open();
				}
				break;

				case "Test_StreamingBGM":
				{
					menu_frame.close();
					system(conv_path("system/script/_test_bgm.nut"));
					menu_frame.open();
				}
				break;

				case "Test_DeleteSavedata":
				{
					local _printFreeSize = function()
					{
						if (System.getSpec() == "ps3") 
							printf("HDD FreeSize : %d[KiB]\n", GameContent.checkFreeSpace());
					}
					_printFreeSize();
					delete_allsavedata();	// リスト選択型削除(全対象)
					_printFreeSize();

				}
				break;

				case "Test_OutputEmuSRAM":
				{
					::g_emu_sram.host_save();
				}
				break;

				case "Test_OutputEmuStateData":
				{
					host_save_emulator_statedata();
				}
				break;

				case "Test_InputDelayCheck":
				{
					menu_frame.close();
					for (;;) 
					{
						// フレームバッファClearColor変更
						SystemEtc.setClearColor(0x000000FF);
						if (::g_input.keyPressed(KEY.B)) 
							break;
						if (::g_input.keyPressed(KEY.UP)) 
							SystemEtc.setClearColor(0x00FF0000);
						if (::g_input.keyPressed(KEY.LEFT)) 
							SystemEtc.setClearColor(0x0000FF00);
						if (::g_input.keyPressed(KEY.RIGHT)) 
							SystemEtc.setClearColor(0x00FF0000);
						// 
						wait(0);
					}
					menu_frame.open();
				}
				break;

				case "Test_ScriptTerminate":	// EXIT
				{
					loop_exit = true;
					game_exit = true;
				}
				break;

				case "Test_ResourceMeter":
				{
					g_ResourceMeter = !g_ResourceMeter;
					System.setResourceMeter( g_ResourceMeter );
				}
				break;

				}
				// ガーベージコレクタ
				collectgarbage();
				if (loop_exit || game_exit) 
					break;
			}
			else {
				// メニューアイテム変更
				itemKey = menu_frame.get_current_itemKey();;
			}
			first_set = false;
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	// 閉じる
	menu_frame.close();

	setItemKey("bootup_test_menu",itemKey);

	// ゲーム終了かを返す
	return game_exit;
}


// テスト実行
bootup_test_menu();

// 関数定義をメモリから消去
bootup_test_menu = null;

