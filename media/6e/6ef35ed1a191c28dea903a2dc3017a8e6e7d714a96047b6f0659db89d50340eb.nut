//----------------------------------------------------------------------
// その他 設定
//----------------------------------------------------------------------

g_sq_heap_flg <- null;
g_debug_menu_par <- null;
g_debug_menu_par_menu_frame <- null;
g_debug_menu_dump <- null;
g_debug_memdump <- null;

// バージョン表記
class DebugDispVersion
{
	rsc = null;
	layer = null;
	indicator = null;
	font_path = null;

	static bDebug = true;	// デバッグ機能

	constructor()
	{
		// レイヤを作成
		_create_layer();

		// 必要なリソースをロード
		font_path = conv_path(MENU_MULTI_FONT_PATH);
		rsc = Resource();
		rsc.load(
				font_path 
		);
		while (rsc.loading)
			wait(0);
	}

	//------------------------------
	// レイヤを作成
	//------------------------------
	function _create_layer()
	{
		if (layer) return;

		// レイヤを作成
		layer = ScaledLayer();
		layer.smoothing = true; // レイヤスムージング
		layer.visible = false;
	}

	//------------------------------
	// （デバッグ用）
	//------------------------------
	function _debug_init()
	{
		if (bDebug && System.getDebugBuild()) 
		{
			local debug_x = - SCREEN_XSIZE / 2;
			local debug_y = - SCREEN_YSIZE / 2;
			local debug_color = 0xffffffff;//0xff0000ff;
			indicator = Indicator(layer, rsc.find(font_path));
			indicator.setCoord(debug_x, debug_y);
			indicator.visible = true;
			indicator.fontColor = debug_color;
		}
	}

	function _debug_end()
	{
		if (bDebug && System.getDebugBuild()) 
		{
			indicator.visible = false;
			indicator = null;
		}
	}

	//------------------------------
	// バージョン取得
	//------------------------------
	function _get_version()
	{
		if (bDebug && System.getDebugBuild()) 
		{
			local ver_emu = ::g_emu_task.emuVersion;
			local dev_id = (ver_emu >>  8) & 0x00ff;
			local ver_str = format("emu_ver : 0x%08x (%d.%d, acc : %d (dev_id : %d \"%s\"))", 
                    					ver_emu, 
                    					(ver_emu >> 24) & 0x00ff,
                    					(ver_emu >> 16) & 0x00ff,
                    					(ver_emu >>  0) & 0x00ff,
                    					dev_id,
                    					((dev_id == 0) ? "" : get_title_dev_name(dev_id))
                    				);

			indicator.print(ver_str);
		}
	}

	function open()
	{
		_debug_init();

		_get_version();

		layer.visible = true;
	}

	function close()
	{

		_debug_end();

		layer.visible = false;
	}

}

// メモリダンプ表示
class DebugMemoryDump
{
	rsc = null;
	layer = null;
	indicator = null;
	font_path = null;
	input = null;
  emu_task = null;
  bExec = null;

	dump_x = null;
	dump_y = null;
	dump_color = null;
	dump_str = null;

  dump_addr = null;
  dump_w = null;
  dump_h = null;

	static bDebug = true;	// デバッグ機能

	constructor()
	{
    printf("Memory dump debug : costructor.\n");
		// レイヤを作成
		_create_layer();
		// 必要なリソースをロード
		font_path = conv_path(MENU_MULTI_FONT_PATH);
		rsc = Resource();
		rsc.load(
				font_path 
		);
		while (rsc.loading)
			wait(0);
    dump_init();
	}

	//------------------------------
	// レイヤを作成
	//------------------------------
	function _create_layer()
	{
		if (layer) return;

		// レイヤを作成
		layer = ScaledLayer();
		layer.smoothing = true; // レイヤスムージング
		layer.visible = false;
	}

	//------------------------------
	// （デバッグ用）
	//------------------------------
	function dump_init()
	{
		if (bDebug && System.getDebugBuild()) 
		{
    	input = ::g_input;
      bExec = false;

			dump_x = - SCREEN_XSIZE / 2 + 64;
			dump_y = - SCREEN_YSIZE / 2 + 192;
			dump_color = 0x07;
			dump_str = "";
      dump_addr = 0x00000;
      dump_w = 8;
      dump_h = 8;

			indicator = Indicator(layer, rsc.find(font_path));
			indicator.setCoord(dump_x, dump_y);
			dump_set_color();
			indicator.setFontScaleX(1.25);
			indicator.visible = true;
			indicator.print(dump_str);

		}
	}

	function dump_end()
	{
		if (bDebug && System.getDebugBuild()) 
		{
			indicator.visible = false;
			indicator = null;
		}
	}

  function dump_set_color()
  {
		if (bDebug && System.getDebugBuild()) 
		{
			local color = (((dump_color&0x1)*0xff) << 24) | ((((dump_color>>1)&0x1)*0xff) << 16) | ((((dump_color>>2)&0x1) * 0xff) << 8) | (0xff);
			indicator.fontColor = color;
    }
  }

	function open()
	{
		if (bDebug && System.getDebugBuild()) 
		{
      printf("Memory dump debug : open.\n");
      emu_task = ::g_emu_task;
  		layer.visible = true;
      bExec = true;
    }
	}

	function close()
	{
		if (bDebug && System.getDebugBuild()) 
		{
      printf("Memory dump debug : close.\n");
      emu_task = null;
  		layer.visible = false;
      bExec = false;
    }
	}

	function update()
	{
		if (bDebug && System.getDebugBuild()) 
		{
      local addr = 0;
      if ((input.key(KEY.L) && input.key(KEY.B)) || input.keyPressed(KEY.L)) addr = 0 - 1;
      if ((input.key(KEY.R) && input.key(KEY.B)) || input.keyPressed(KEY.R)) addr = 0 + 1;
  		dump_addr += addr * (dump_w * dump_h * 2);
  		if (dump_addr < 0x000000) dump_addr = 0x000000;
      local view_addr = dump_addr;
  		local adr0 = 0;
  		local adr1 = 0;
      dump_str = format("m_DumpAddr %08X - %08X\n", view_addr, view_addr + (dump_w * dump_h * 2) - 1);
  		for(local y = 0 ; y < dump_h ; y++)
  		{
  			for(local x = 0 ; x < dump_w ; x++)
  			{
  				adr0 = emu_task.getRamValue(8, view_addr+0);
  				adr1 = emu_task.getRamValue(8, view_addr+1);
  				dump_str += format("%02x%02x ", adr0, adr1);
  				view_addr += 2;
  			}
  			dump_str += "\n";
  		}
      indicator.print(dump_str);
    }
  }

	function exec()
	{
		if (bDebug && System.getDebugBuild()) 
		{
      if (input == null) return;
      if (input.key(KEY.R3) && input.keyPressed(KEY.L2))
      {
    		if (bExec == false)
    		{
          if (::g_emu_task != null)
          {
            open();
          }
        }
        else
        {
          close();
        }
      }
      if (input.key(KEY.R3) && input.keyPressed(KEY.R2))
      {
        dump_color++;
        dump_color %= 0x08;
        dump_set_color();
      }
  		if (bExec == true)
  		{
        update();
      }
  	}
  }
}

function _debug_menu__search_subitem_value_index(subitem, value)
{
	local index = 0;
	foreach (i, val in subitem.value)
	{
		if (val == value) 
		{
			index = i;
			break;
		}
	}
	return index;
}

function _debug_menu__init_subitem_index(param)
{
	{
		if ("ResourceMater" in param) 
		{
			param["ResourceMater"].subitem.index = 
					System.getResourceMeter().tointeger();
		}
		if ("SquirrelHeap" in param) 
		{
			::g_sq_heap_flg = false;
			param["SquirrelHeap"].subitem.index = 
					::g_sq_heap_flg.tointeger();
		}
		if ("ValiableFramerate" in param) 
		{
			param["ValiableFramerate"].subitem.index = 
					System.getVariableFrame().tointeger();
		}
		if ("FPS" in param) 
		{
			param["FPS"].subitem.index = 
					_debug_menu__search_subitem_value_index(
							param["FPS"].subitem, System.getInterval()
					);
		}
		if ("DrawLatency" in param) 
		{
			param["DrawLatency"].subitem.index = 
					param["DrawLatency"].subitem.value.find(
							System.getDrawLatency()
					);
		}
		if ("SafeScreenBounds" in param) 
		{
			param["SafeScreenBounds"].subitem.index = 
					::g_menu_bg.getSafeScreenBoundsView();
		}
		if ("EmulatorOverdrive" in param) 
		{
			param["EmulatorOverdrive"].subitem.index = 
					::g_emu_task.getOverdrive();
		}
		if ("EmulatorPreamp" in param) 
		{
			param["EmulatorPreamp"].subitem.index = 
					(::g_emu_task.getPreamp() * 100).tointeger();
		}
		if ("EmulatorLoudness" in param) 
		{
			param["EmulatorLoudness"].subitem.index = 
					(::g_emu_task.getSoundLoudnessAverage() * 100).tointeger();
		}
		if ("EmulatorBrightness" in param) 
		{
			param["EmulatorBrightness"].subitem.index = 
					(::g_emu_task.getBrightness() * 100).tointeger();
		}
		if ("EmulatorLogging" in param) 
		{
			param["EmulatorLogging"].subitem.index = 
					::g_emu_task.getEnableLogging() ? 1 : 0;
		}
		if ("FastForwardSpeed" in param) 
		{
			param["FastForwardSpeed"].subitem.index = 
					::g_emu_task.getPlayReplayFastForwardSpeed();
		}
		if ("SlowExp" in param) 
		{
			param["SlowExp"].subitem.index = 
					::g_emu_task.getPlayReplaySlowExp();
		}
		if ("PackageRegion" in param) 
		{
			param["PackageRegion"].subitem.index = 
					get_package_regionID();
		}
		if ("Language" in param) 
		{
			local languageTag = sys_get_language_tag();
			for (local no = 0; no < param["Language"].subitem.form.len(); no++) {
				if (languageTag == param["Language"].subitem.form[no]) {
					param["Language"].subitem.index = no;
				}
			}
		}
		if ("EmuBootingAntiInput" in param) 
		{
			param["EmuBootingAntiInput"].subitem.index = 
					::g_emu_task.getBootingAntiInput();
		}
	}

	if (System.getSpec() == "ps3") 
	{
		if ("VoiceChatBitrate" in param) 
		{
			param["VoiceChatBitrate"].subitem.index = 
					::g_CommonSession.get_voiceChatBitrate();
			if (! ("form" in param["VoiceChatBitrate"].subitem) ) 
				param["VoiceChatBitrate"].subitem["form"] <- ::g_CommonSession.get_form_voiceChatBitrate();
		}
	}
}

function debug_menu_core(index_or_key, param, sq_heap_max)
{
	local game_exit = false;

	// 開始itemKey（もしくはindex値)
	local itemKey = index_or_key;//"ResourceMater";

	// パッド入力
	local input = ::g_input;

	// subitem初期値
	_debug_menu__init_subitem_index(param);

	// 設定メニューフレームを生成
	local menu_frame = SettingMenuFrame();
	menu_frame.init(itemKey, param);


	// 開く
	menu_frame.open();
	menu_frame.reset();

	// version表示を開く
	local disp_version = DebugDispVersion();
	disp_version.open();


	itemKey = menu_frame.get_current_itemKey();

	local first_set = true;
	local loop_exit = false;
	while (!loop_exit && !game_exit) 
	{
		if (input.keyPressed(KEY.B)) 
		{
		    // 終了
		    loop_exit = true;
		}
		else 
		// pauseメニューフレームをポーリングする
		if (menu_frame.poll() || first_set) 
		{
			// なんか変化あり
			if (itemKey == menu_frame.get_current_itemKey() && !first_set) 
			{
				// 決定ボタンが押された(columnなし)
				// columnが変化した
				switch (itemKey) 
				{
				case "ResourceMater":
					{
					menu_frame.backup();
					System.setResourceMeter(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "SquirrelHeap":
					{
					menu_frame.backup();
					if( menu_frame.get_current_subitem_index() )
					{
						::g_sq_heap_flg = true;
						printf("SqHeap Now%f%% Max%f%%\n",System.getSqHeapLoad(),sq_heap_max);
					}
					else
					{
						::g_sq_heap_flg = false;
					}
					break;
					}
				case "ValiableFramerate":
					{
					menu_frame.backup();
					System.setVariableFrame(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "FPS":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					System.setInterval(
							subitem.value[subitem.index]
					);
					break;
					}
				case "DrawLatency":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					System.setDrawLatency(
							subitem.value[subitem.index]
					);
					break;
					}
				case "SafeScreenBounds":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_menu_bg.setSafeScreenBoundsView(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "EmulatorOverdrive":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setOverdrive(
							menu_frame.get_current_subitem_index()
					);
					debug_set_init_emulator_overdrive(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "EmulatorPreamp":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setPreamp(
							menu_frame.get_current_subitem_index() / 100.0
					);
					break;
					}
				case "EmulatorBrightness":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setBrightness(
							menu_frame.get_current_subitem_index() / 100.0
					);
					break;
					}
				case "EmulatorLogging":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setEnableLogging(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "FastForwardSpeed":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setPlayReplayFastForwardSpeed(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "SlowExp":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setPlayReplaySlowExp(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "PackageRegion":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					debug_set_package_region(
							menu_frame.get_current_subitem_index()
					);
					// backup_controlを作り直す
					local backup_control = get_backup_control();
					backup_control.init();
					// タイトルBG情報を作り直す
					if (g_menu_bg)
						g_menu_bg._create_param();
					break;
					}
				case "Language":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					debug_sys_set_language_tag( subitem.form[menu_frame.get_current_subitem_index()] );
					break;
					}
				case "EmuBootingAntiInput":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_emu_task.setBootingAntiInput(
							menu_frame.get_current_subitem_index()
					);
					break;
					}
				case "VoiceChatBitrate":
					{
					menu_frame.backup();
					local subitem = menu_frame.get_current_subitem_param();
					::g_CommonSession.set_voiceChatBitrate(
							menu_frame.get_current_subitem_index()
					);
					break;
					}

				case "CPU_Clock":
					break;

				case "PixelFormat":
					break;

				case "DitherMode":
					break;

				case "DisplayList":
					break;

				case "PowerSave":
					break;

				case "Exit":
//					menu_frame.backup();
					loop_exit = true;
					break;
				}
			}
			else 
			{
				// メニューアイテム変更
				itemKey = menu_frame.get_current_itemKey();;
			}
			first_set = false;
		}
		// printf("Loudness: momentary=%6.2f[dB] average=%6.2f[dB]\n", ::g_emu_task.getSoundLoudnessMomentary(), ::g_emu_task.getSoundLoudnessAverage());

		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	// version表示を閉じる
	disp_version.close();

	// 閉じる
	menu_frame.close();

	// indexかitemKeyを返す
	return itemKey;
}


function debug_menu()
{
	// デバッグメニューを開くキー
	local comboKey = KEY.L | KEY.R | KEY.SELECT;

	// 初期化
	local input = ::g_input;

	local path = conv_path("system/config/_debug.psb");
	// 必要なリソースをロード
	local rsc = Resource();
	rsc.load(
			path
	);
	while (rsc.loading)
		wait(0);
	
	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param);

	local index_or_key = 0;

	local sq_heap_max = System.getSqHeapLoad();
	local heap_regist = 0;

  g_debug_memdump = DebugMemoryDump();  // メモリダンプ表示

	// 無限ループ
	for (;;) 
	{
		// LとRが同時押しされるまで待つ（メイン中）
		while ( ::g_input && ! input.isComboKeyPressed(comboKey) )
		{
			if( ::g_sq_heap_flg )
			{
				//SqHeap最大値更新時に表示
				if( sq_heap_max < System.getSqHeapLoad() )
				{
					sq_heap_max = System.getSqHeapLoad();
					printf("SqHeap Update %f%%\n",sq_heap_max);
				}
			}
      if (::g_debug_menu_par) {
        ::g_debug_menu_par.Poll();
      }
      g_debug_memdump.exec();
			wait();
		}

		if( ::g_input == null )
		{
			exit(0);
		}

    ::g_emu_task.pause = true;
    ::g_menu_sound.pause(false);
		::g_menu_sound.on_enter();

		// デバッグメニュー開始をシステムに通知
		System.setDebugMenuActive(true);

		// 自分以外のスレッドを休止状態にする
		local runningThreadList = [];
		foreach (thread in getThreadList())
		{
			if (thread.status == THREADSTATUS.RUN
			|| thread.status == THREADSTATUS.WAIT)
			{
				thread.stop();
				runningThreadList.append(thread);
			}
		}
		getCurrentThread().run();
		wait(0);

		// 
		index_or_key = debug_menu_core(index_or_key, param, sq_heap_max);

		// 休止中のスレッドを再開する
		foreach(thread in runningThreadList)
		{
			thread.run();
		}
		runningThreadList.clear();
		runningThreadList = null;
		wait(0);

		// デバッグメニュー終了をシステムに通知
		System.setDebugMenuActive(false);

    ::g_emu_task.pause = false;
    ::g_menu_sound.pause(true);
	}

	delete debug_menu_core;
	delete _debug_menu__init_subitem_index;
	delete _debug_menu__search_subitem_value_index;

	delete DebugDispVersion;

	exit(0);
}

// 別スレッドにてデバッグメニューを起動
if (!isMasterBuild()) fork(debug_menu);
