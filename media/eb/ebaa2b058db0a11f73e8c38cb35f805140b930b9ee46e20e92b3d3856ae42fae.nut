//----------------------------------------------------------------------
// テスト ： BGM再生
//----------------------------------------------------------------------



class ArrangeBgmListItem extends SelectListItemBase
{
	req = null;
	track = null;
	filepath = null;

	no = null;

	constructor(_parentFrame, _no, _req, _track, _filepath=null)
	{
		::SelectListItemBase.constructor(_parentFrame, _parentFrame.rsc.find(conv_path(MENU_MULTI_FONT_PATH)));

		no = _no;
		req = _req;
		track = _track;
		filepath = _filepath;

		local param = _parentFrame.param;
		if ("list_item" in param) 
		{
			if (filepath) 
			{
				if ("text_form2" in param.list_item) 
				{
					local form = get_item_string( param.list_item.text_form );
					local parsed = fileparse(filepath);
					name = parsed.name;
					update();
					print(name);
				}
			}
			else 
			if (track >= 0) 
			{
				if ("text_form" in param.list_item) 
				{
					local form = get_item_string( param.list_item.text_form );
					name = format(form, no, req, track);
					update();
					print(name);
				}
			}
			else 
			{
				// 仕切り
				name = "----------------------";
				update();
				print(name);
			}
		}
	}

};

class ArrangeBgmListCounter extends SelectListCounterBase
{

	constructor(_parentFrame)
	{
		::SelectListCounterBase.constructor(_parentFrame);

		local param = _parentFrame.param;
		if ("list_counter" in param) 
		{
			if ("dispLeft" in param.list_counter) 
				dispLeft = param.list_counter.dispLeft;

			if ("text" in param.list_counter) 
			{
				caption = get_item_string( param.list_counter.text );
				print(caption, _parentFrame);
			}
		}
	}

};

class ArrangeBgmListFrame extends SelectListFrame
{

	// 追加BGM以外のBGMリスト（メニューBGMなど）
	static name_list = [
			MENU_BGM_PATH_BASE, 
			MENU_OPENING_BGM_PATH_BASE,
			null,	// (仕切りitem指定)
	];

	constructor(_max_w=0) 
	{
		::SelectListFrame.constructor(_max_w);

	}

	//------------------------------
	// itemListを生成する
	//------------------------------
	function _create_itemList()
	{
		::SelectListFrame._create_itemList();

		// 追加BGM以外(メニューBGMなど)
		{
			foreach (i, name in name_list)
			{
				local item = ArrangeBgmListItem(this, i, -1, -1, name);
				if (name == null) 
					item.setStatus( MenuItemStatus.GRAYOUT );
				// 登録
				itemList.append(item);
			}
		}

		local root = ::get_current_title_prof();
		if ( "arrange_sound" in root )
		{
			if ( "track_data" in root.arrange_sound ) 
			{
				local track_data = root.arrange_sound.track_data;
				foreach (i, val in track_data) 
				{
//	if (1) break;
					local item = ArrangeBgmListItem(this, i, val.req, val.track);
					if (val.track == 0) 
						item.setStatus( MenuItemStatus.GRAYOUT );
					// 登録
					itemList.append(item);
				}
			}
		}

	}

	//------------------------------
	// カウンタインジケータを生成する
	//------------------------------
	function _create_counter()
	{
		::SelectListFrame._create_counter();

		if ("list_counter" in param) 
		{
			indicator_counter = ArrangeBgmListCounter(this);
		}
	}

};


function select_arrange_bgm(path, result, info_frame=null)
{
//	local game_exit = false;

	// 開始index
	local index = 0;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local path = conv_path("system/config/_test_bgm.psb");
	// 必要なリソースをロード
	local rsc = Resource();
	rsc.load(
			path
	);
	while (rsc.loading)
		wait(0);
	
	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param_bgm_list);

	// 選択リストフレームを生成
	local select_frame = ArrangeBgmListFrame();
	select_frame.init(index, param);


	// （無いなら）説明フレームを生成
	local frame = null;
/*	if (!info_frame) 
	{
		frame = MenuInfoFrame();
		info_frame = frame;
		info_frame.init();
	}
*/

	// 開く
	select_frame.open();
//	info_frame.open();


	local success = false;

	local first_set = true;
	local loop_exit = false;
	while (!loop_exit) 
	{
		if (input.keyPressed(KEY.B)) 
		{
			// 終了
			loop_exit = true;
		}
		else 
		// pauseメニューフレームをポーリングする
		if (select_frame.poll() || first_set) 
		{
			// なんか変化あり
			if (index == select_frame.index && !first_set) 
			{
				// 決定ボタンが押された
				
				local item = select_frame.get_current_item();
				if (item && item.getStatus() == MenuItemStatus.ENABLE) 
				{
					// SE再生
					::g_menu_sound.on_enter();
					
					result.req      = item.req;
					result.track    = item.track;
					result.filepath = item.filepath;
					success = true;
					// 終了
					loop_exit = true;
					break;
				}
			}
			else {
				// メニューアイテム変更
				index = select_frame.index;
				// 説明メッセージ更新
//				info_frame.set(msgKey, guideKey);
			}
			first_set = false;
		}
//		info_frame.draw();
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	// （生成したなら）説明フレーム 閉じる
	if (frame) 
	{
		info_frame.close();
	}
	// 閉じる
	select_frame.close();

	// 選択したかを返す
	return success;
}




function _test_bgm__init_subitem_index(param, title_prof_root)
{
	local vol = 100;
	if ( "arrange_sound" in title_prof_root )
	{
		if ( "volume" in title_prof_root.arrange_sound ) 
		{
			vol = title_prof_root.arrange_sound.volume;
			vol *= 100;
			vol = vol.tointeger();
		}
	}
	param["Volume"].subitem.index = vol;
}

function _get_slotNo(menu_frame)
{
	return menu_frame.get_subitem_index("SlotChange");
}
function _get_loopNum(menu_frame)
{
	return menu_frame.get_subitem_index("LoopNum");
}
function _get_volumeLevel(menu_frame)
{
	return menu_frame.get_subitem_index("Volume") / 100.0;
}
function _get_fadeTime(menu_frame)
{
	return menu_frame.get_subitem_index("FadeTime") * 10;
}


function test_bgm()
{
	local game_exit = false;

	// 開始index
	local itemKey = 0;//"SlotChange";
	itemKey = getItemKey("test_bgm");

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local path = conv_path("system/config/_test_bgm.psb");
	// 必要なリソースをロード
	local rsc = Resource();
	rsc.load(
			path
	);
	while (rsc.loading)
		wait(0);
	
	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param);

	// 
	local title_prof = ::get_current_title_prof();
	_test_bgm__init_subitem_index(param, title_prof);

	// 設定メニューフレームを生成
	local menu_frame = SettingMenuFrame();
	menu_frame.init(itemKey, param);


	// 説明フレームを生成
//	local info_frame = MenuInfoFrame();
//	info_frame.init();

	// 開く
	menu_frame.open();
	menu_frame.reset();
//	info_frame.open();


	local slotNo      = _get_slotNo(menu_frame);
	local loopNum     = _get_loopNum(menu_frame);
	local volumeLevel = _get_volumeLevel(menu_frame);
	local fadeTime    = _get_fadeTime(menu_frame);


	itemKey = menu_frame.get_current_itemKey();

	local first_set = true;
	local loop_exit = false;
	while (!loop_exit) 
	{
//		local cancel_abort = false;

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
				case "SlotChange":
					{
					menu_frame.backup();
					slotNo = _get_slotNo(menu_frame);
					break;
					}
				case "LoopNum":
					{
					menu_frame.backup();
					loopNum = _get_loopNum(menu_frame);
					print("loopNum : " + loopNum.tostring() + "\n");
					break;
					}
				case "Volume":
					{
					menu_frame.backup();
					volumeLevel = _get_volumeLevel(menu_frame);
					break;
					}
				case "FadeTime":
					{
					menu_frame.backup();
					fadeTime = _get_fadeTime(menu_frame);
					break;
					}
				case "Command_Setup":
					{
					// リスト表示
					local result = {
						req = 0,
						track = 0,
						filepath = null,
					};
					if (select_arrange_bgm(path, result)) 
					{
						local name;
						if (result.filepath) 
							name = result.filepath;
						else 
							name = format("bgm/%02d", result.track);
						Sound.bgm_setup(slotNo, name);
					}
					break;
					}
				case "Command_SetLoopNum":
					{
					Sound.bgm_loop(slotNo, loopNum);
					break;
					}
				case "Command_SetVolume":
					{
					Sound.bgm_volume(slotNo, volumeLevel);
					break;
					}
				case "Command_Play":
					{
					Sound.bgm_play(slotNo, fadeTime);
					break;
					}
				case "Command_Stop":
					{
					Sound.bgm_stop(slotNo, fadeTime);
					break;
					}
				case "Command_Pause":
					{
					Sound.bgm_pause(slotNo, fadeTime);
					break;
					}
				case "Command_Resume":
					{
					Sound.bgm_resume(slotNo, fadeTime);
					break;
					}
				case "SettingSound":
					{
					// 閉じる
//					info_frame.close();
					menu_frame.close();
					system(conv_path(SCRIPT_SETTING_SOUND_PATH));
					setting_sound(null);
					setting_sound = null;
					// 開く
					menu_frame.open();
//					info_frame.open();
					// 説明メッセージ更新
//					info_frame.set_param(param, itemKey);
					break;
					}
				case "Exit":		// EXIT
					loop_exit = true;
					break;
				}
			}
			else {
				// メニューアイテム変更
				itemKey = menu_frame.get_current_itemKey();;
				// 説明メッセージ更新
//				info_frame.set_param(param, itemKey);
			}
			first_set = false;
		}

//		info_frame.draw();
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	// 閉じる
//	info_frame.close();
	menu_frame.close();

	setItemKey("test_bgm",itemKey);

	delete _get_fadeTime;
	delete _get_volumeLevel;
	delete _get_loopNum;
	delete _get_slotNo;
	delete _test_bgm__init_subitem_index;
	delete select_arrange_bgm;

	delete ArrangeBgmListFrame;
	delete ArrangeBgmListCounter;
	delete ArrangeBgmListItem;

	// ゲーム終了かを返す
	return game_exit;
}


// テスト実行
test_bgm();

// 関数定義をメモリから消去
test_bgm = null;

