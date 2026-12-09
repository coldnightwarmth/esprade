//----------------------------------------------------------------------
// ネットワーク 設定
//----------------------------------------------------------------------


function _update_itemstate__VCSpeakerVolume(param, menu_frame, init=false)
{
	local state = MenuItemStatus.ENABLE;
	if (param["VCSpeakerMute"].subitem.index != 0) 
	{
		state = MenuItemStatus.GRAYOUT;
	}

	local visible = true;
	if (init) 
		visible = false;

	menu_frame.update_itemstate("VCSpeakerVolume", state, visible);
}

function _setting_network__init_subitem_index(param)
{
	param["VCMicMute"].subitem.index = 
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_vc_mic_mute();
	param["VCSpeakerMute"].subitem.index = 
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_vc_spkr_mute();
	param["VCSpeakerVolume"].subitem.index = 
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_vc_spkr_volume();
	param["MemberDisplay"].subitem.index = 
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_member_display();

}


function setting_network(info_frame, pause_menu=null, session=null)
{
	local game_exit = false;

	// 開始itemKey（もしくはindex値)
	local itemKey = 0;//"MenuBypass";
	itemKey = getItemKey("setting_network");

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local path = conv_path("system/config/setting_network.psb");
	local param = ::util_load_config(path).param;

	// subitem初期値
	_setting_network__init_subitem_index(param);


	// 設定メニューフレームを生成
	local menu_frame = SettingMenuFrame();
	menu_frame.init(itemKey, param);

	// 
	_update_itemstate__VCSpeakerVolume(param, menu_frame, true);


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
	while (!loop_exit && !game_exit) 
	{

		game_exit = session_wait_check();
		if (game_exit) break;

		if (input.keyPressed(KEY.B)) 
		{
			// 終了
			::g_menu_sound.on_back(); // SE再生
			loop_exit = true;
		}
		else 
		// pauseメニューフレームをポーリングする
		if (menu_frame.poll()) 
		{
			// なんか変化あり
			if (itemKey == menu_frame.get_current_itemKey()) 
			{
				// 決定ボタンが押された(columnなし)
				// columnが変化した
				switch (itemKey) 
				{
				case "VCMicMute":
				{
					menu_frame.backup();
					::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_mic_mute(
							menu_frame.get_current_subitem_index()
					);
				}
				break;

				case "VCSpeakerMute":
				{
					menu_frame.backup();
					::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_spkr_mute(
							menu_frame.get_current_subitem_index()
					);
					_update_itemstate__VCSpeakerVolume(param, menu_frame);
				}
				break;

				case "VCSpeakerVolume":
				{
					menu_frame.backup();
					::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_vc_spkr_volume(
							menu_frame.get_current_subitem_index()
					);
				}
				break;

				case "MemberDisplay":
				{
					menu_frame.backup();
					::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).set_member_display(
							menu_frame.get_current_subitem_index()
					);
				}
				break;

				case "ResetSettings":
				{
					if (confirm_dialog("NoticeMsg__SETTINGS_RESET")) 
					{
						// 設定リセット
						::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).reset();
						_setting_network__init_subitem_index(param);
						_update_itemstate__VCSpeakerVolume(param, menu_frame);
						menu_frame.reset();

						result_dialog("NoticeMsg__RES_SETTINGS_RESET");
					}

					game_exit = session_wait_check();

				}
				break;

				case "Exit":	// EXIT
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
		}

		info_frame.draw();
		// 1フレーム休む
		wait(0);
	}

	// 設定変更を完了する
	::g_systemdata.CheckValueChangeAutosave(SystemDataValueIndex.SETTING_NETWORK);


	// （生成したなら）説明フレーム 閉じる
	if (frame) 
	{
		info_frame.close();
	}
	// 閉じる
	menu_frame.close();

	setItemKey("setting_network",itemKey);


	// ゲーム終了かを返す
	return game_exit;
}
