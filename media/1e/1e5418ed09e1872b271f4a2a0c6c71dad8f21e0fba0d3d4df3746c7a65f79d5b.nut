//----------------------------------------------------------------------
// sessionルール 決定済みルール情報ダイアログ overlapオブジェクト
//----------------------------------------------------------------------

class SessionRuleInformationOverlap extends NoticeDialogOverlapBase
{
	indicatorList = null;
	separatorList = null;
	subitemList = null;
	memberItemList = null;
	cloneRMIconList = null;

	font_w = null;
	font_h = null;

	sub_y = null;

	session = null;
	opened = null;
	forced_update = null;

	playside_updated = null;

	parent_layer = null;

	static memberItemAnimateFrameCount = 10;
	static cloneRMIconAnimateFrameCount = 10;
	static cloneRMIconDisplaySize = 192.0;

	frameCount = null;	// frameカウント

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_param, _session, _forced_update=false) 
	{
		::NoticeDialogOverlapBase.constructor();

		param = _param;
		layout = get_layout(param);

		session = _session;
		opened = false;
		forced_update = _forced_update;

		playside_updated = false;

		// 親(NoticeDialog)から優先されるメッセージ文字列
		// layout分の改行のみの文字列を作成
		msg_string = "";
		for (local i=0; i<layout.len(); i++) 
		{
			local tmp = msg_string;
			tmp += "\n";
			msg_string = tmp;
		}
	}

	//------------------------------
	// 初期化
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function init(_parent) 
	{
		local font = _parent.rsc.find(_parent.multi_font_path);

		sub_y = 0;

		// フォントサイズ
		font_w = 0;
		font_h = 0;

		// 
		local str_separator = get_item_string( param["string"]["separator"], icon_code );

		// インジケーターを作成
		indicatorList = [];
		separatorList = [];
		subitemList = [];
		for (local i=0; i<layout.len(); i++) 
		{
			indicatorList.append(null);
			separatorList.append(null);
			subitemList.append(null);
			
			local item = _get_item(i);
			if (item == null) 
			{
				continue;
			}
			// 
			local str = _get_item_text(i);
			if( str != "" )
			{
				indicatorList[i] = Indicator(_parent.layer, font);
				indicatorList[i].print(str);
				if (font_h < indicatorList[i].height) 
					font_h = indicatorList[i].height;
			}
			// separator
			{
				separatorList[i] = Indicator(_parent.layer, font);
				separatorList[i].print(str_separator);
			}
			// 
			local subitem_param = _get_subitem_param(i);
			if (subitem_param) 
			{
				subitemList[i] = Indicator(_parent.layer, font);
			}
		}

		// member表示を作成
		memberItemList = [];
		for (local i=0; i<session.get_playerNum(); i++) 
		{
			local memberItem = SessionMemberItem(i, (i == session.get_own_playerID()), session.ping_iconList, false);
			
//printf("---------------------------- _parent.layer.priority : %d\n", _parent.layer.priority);
			memberItem.setPriority(_parent.layer.priority);
			
			memberItemList.append( memberItem );
		}
		cloneRMIconList = array(session.get_playerNum(), null);

		// caption
		indicator_cap = Indicator(_parent.layer, font);

	}

	//------------------------------
	// 表示に必要なサイズを設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_size(_parent) 
	{
		// 表示に必要なサイズを計算
		frame_w = _parent.frame_w;	//NOTICE_DIALOG_SIZE_W 992
		if (memberItemList) 
		{
//			frame_w = 32*(16+4)*2;
			frame_w = 32*4;
			foreach (i, memberItem in memberItemList) 
			{
				frame_w += memberItem.frame_w;
			}
		}
		frame_h = (font_h + _parent.console.spaceY) * layout.len();
	}

	//------------------------------
	// 表示位置を設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_coord(_parent) 
	{
		frame_x = _parent.frame_x;
		frame_y = _parent.frame_y;
		space_y = _parent.console.spaceY;

		// インジケーターの表示位置を決定
		local x = frame_x;
		local y = frame_y;
		for (local i=0; i<layout.len(); i++) 
		{
			if (indicatorList[i]) 
				indicatorList[i].setCoord(x + param["left"]["text"], y);
			if (separatorList[i]) 
				separatorList[i].setCoord(x + param["left"]["separator"], y);
			if (subitemList[i]) 
				subitemList[i].setCoord(x + param["left"]["index"], y);
			
			y += font_h + space_y;
		}
		sub_y = y + font_h + space_y;

		// member表示の表示位置を決定
		// (とりあえずセンタリング&縦列)
		if (memberItemList) 
		{
			// M2NEOGEOと同じ動きだとやばいので動かないようにしてみる
			{
				x = frame_x + param["left"]["member"] + memberItemList[0].frame_w / 2;
				y = frame_y + (font_h + space_y) * 2;
				foreach (i, memberItem in memberItemList) 
				{
					memberItem.initCoord(x, y);

					memberItem.setSymmetric(true);
					x *= -1;
				}
			}
		}

		// caption : (NoticeDialog系では未使用な機能なので、独自に設定する)
		caption_h_base = frame_y + font_h;
		update_caption("caption");

		

	}

	//------------------------------
	// 開く
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function open(_parent) 
	{
		// インジケーターを全て表示
		for (local i=0; i<layout.len(); i++) 
		{
			if ( _get_subitem_index(i) > 0 ) {
				if (indicatorList[i]) 
					indicatorList[i].visible = true;
				if (separatorList[i]) 
					separatorList[i].visible = true;
				if (subitemList[i]) 
					subitemList[i].visible = true;
			}
		}

		// member表示をopen
		if (memberItemList) 
		{
			foreach (i, memberItem in memberItemList) 
			{
				memberItem.open();
				memberItem.setVisible(true);
			}
		}
		// member表示polling用スレッドを作成
		fork( _memberItem_poll_thread_func.bindenv(this) );

		// caption
		if (indicator_cap) 
			indicator_cap.visible = true;

		opened = true;
		parent_layer = _parent.layer;

		if (forced_update) 
		{
			// 内部からの強制updateを行うスレッドを生成
			fork( _forced_update_thread_func.bindenv(this) );
			
		}

	}

	//------------------------------
	// 閉じる
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function close(_parent)
	{
		opened = false;
		parent_layer = null;
		wait(0);

		// インジケーターを全て非表示
		for (local i=0; i<layout.len(); i++) 
		{
			if (indicatorList[i]) 
				indicatorList[i].visible = false;
			if (separatorList[i]) 
				separatorList[i].visible = false;
			if (subitemList[i]) 
				subitemList[i].visible = false;
		}

		indicatorList = null;
		separatorList = null;
		subitemList = null;

		// member表示を非表示に
		if (memberItemList) 
		{
			foreach (i, memberItem in memberItemList) 
			{
//				memberItem.close();
				memberItem.setVisible(false);
			}
		}
		// (member表示の解放はスレッド関数内で行われる)

		// caption
		if (indicator_cap) 
		{
			indicator_cap.visible = false;
			indicator_cap = null;
		}

		// 
		if (frameCount) 
			frameCount = null;

		layer = null;
	}

	//------------------------------
	// 内部からの強制updateを行うスレッド関数
	//------------------------------
	function _forced_update_thread_func()
	{
		// subitemインジケーターの表示を更新
		update_subitem_indicator();

		while (1) 
		{
			if (! memberItemList) exit(0);
			
			local need_wait = false;
			foreach (i, memberItem in memberItemList) 
			{
				if (memberItem.is_opened() == false) 
				{
					need_wait = true;
					break;
				}
			}
			if (! need_wait) break;
			wait(0);
		}

		// member表示を更新
		update_member();

		exit(0);
	}

	//------------------------------
	// update_member()から呼ばれる、後処理スレッド関数
	//------------------------------
	function _post_update_member_thread_func(_index, x, y)
	{
		// memberItemの座標アニメ完了待ち
		while (memberItemList && memberItemList[_index].getAnimating()) 
		{
			if (!opened) break;
			wait(0);
		}
		// memberItemからRoomMemberアイコンのクローン(SQRawTexLayer)を取得待ち
		while (memberItemList && parent_layer) 
		{
			local cloneRMIcon = memberItemList[_index].cloneRMIcon(parent_layer);
			if (cloneRMIcon) 
			{
				cloneRMIcon.setCoord(
						x, 
						y - (font_h + space_y) * 3
				);
				local size = cloneRMIconDisplaySize.tofloat();
				cloneRMIcon.setZoom(0.0, 0.0);
				cloneRMIcon.animateZoom(
						(size / cloneRMIcon.width.tofloat()),
						(size / cloneRMIcon.height.tofloat())
						memberItemAnimateFrameCount, 0
				);
				cloneRMIcon.smoothing = true;
				cloneRMIcon.visible = true;
				
				if (cloneRMIconList) 
					cloneRMIconList[_index] = cloneRMIcon;
				
				break;
			}
			wait(0);
		}

		exit(0);
	}

	//------------------------------
	// member表示polling用スレッド関数
	//------------------------------
	function _memberItem_poll_thread_func()
	{
		while (opened)
		{
			if (memberItemList) 
			{
				foreach (i, memberItem in memberItemList) 
				{
					memberItem.poll();
				}
			}
			wait(0);
		}

		if (memberItemList) 
			memberItemList = null;
		if (cloneRMIconList) 
			cloneRMIconList = null;

		exit(0);
	}

	//------------------------------
	// 情報は全て表示更新済みか？
	//------------------------------
	function _check_update_already()
	{
		// subitem
		for (local i=0; i<layout.len(); i++) 
		{
//			if (subitemList[i] && _get_subitem_index(i) > 0) 
			if (subitemList[i] && subitemList[i].visible == false) 
				return false;
		}
		// メンバー情報
		if (! playside_updated) 
			return false;
		
		return true;
	}

	//------------------------------
	// subitemインジケーターの表示を更新
	// 外部から呼ばれる
	// (クラス内からはルールが決定したかを一切監視しない)
	//------------------------------
	function update_subitem_indicator()
	{
		printf("---------------------------  SessionRuleInformationOverlap::update_subitem_indicator() layer=%s\n", layer);
		if (! layer) return;
		// subitemインジケーターを表示(indexが0(ANY指定)以外の場合に非表示->表示に変更する)
		foreach (i, itemKey in layout) 
		{
			local subitem_param = _get_subitem_param(i);
			if (subitem_param && subitemList[i]) 
			{
				// session_ownの値：0はANY指定であり決定ルールではない
				local val = session.get_setting_own_value(itemKey);
				if (val > 0) 
				{
					subitem_param["index"] = val;
					switch (subitem_param["types"]) 
					{
					case 0:	// SUBITEMTYPE_LEVEL
						subitemList[i].print(
								  subitem_param["index"].tostring() 
								+ get_item_string( subitem_param["form"][2], icon_code )
						);
						break;
					case 1:	// SUBITEMTYPE_STRINGS
					case 2:	// SUBITEMTYPE_STRINGS_PARAGRAPH
						subitemList[i].print(
								get_item_string( ::setting_subitem_string_get_string(subitem_param, subitem_param["index"]), icon_code )
						);
						break;
					}
					// 
					if (opened && subitem_param["index"] > 0) 
					{
						if ( this._is_invalid_item(subitem_param) ) {
							indicatorList[i] = null;
							separatorList[i] = null;
							subitemList[i]   = null;
						}
						else {
							indicatorList[i].visible = true;
							separatorList[i].visible = true;
							subitemList[i].visible   = true;
						}
					}
				}
			}
		}
		// 情報は全て表示更新済みか？
		if (_check_update_already()) 
		{
			// 決定済みルール情報 ダイアログ表示期間の最低保証
			// カウント開始
			if (! frameCount) 
				frameCount = FrameCount();	// frameカウント
		}
	}

	// 現在のルールで無効な条件か？
	function _is_invalid_item(subitem)
	{
		local is_invalid = false;
		if ("invalid_when" in subitem) {
			foreach (key,value in subitem["invalid_when"]) {
				if ( value == session.get_setting_own_value(key) ) {
					is_invalid = true;
					break;
				}
			}
		}
		return is_invalid;
	}

	//------------------------------
	// member表示を更新
	// 外部から呼ばれる
	// (クラス内からはルールが決定したかを一切監視しない)
	//------------------------------
	function update_member()
	{
		if (! playside_updated) 
		{
			playside_updated = true;
			
			// member表示をplayside
			if (memberItemList) 
			{
				local x = frame_x + param["left"]["member"] + memberItemList[0].frame_w / 2;
				local y = frame_y + (font_h + space_y) * 7;
				local yy = sub_y;
				{
					y = frame_y + (font_h + space_y) * 2;
				}
				foreach (i, memberItem in memberItemList) 
				{
					local playsideNo = session.get_playside(i);
					
					memberItem.setSymmetric(true);
					
					if (playsideNo == 0) 
					{
						// 観戦者？
						memberItem.animateCoord(0, yy, memberItemAnimateFrameCount);
						yy += memberItem.frame_h + font_h / 2;
					}
					else 
					{
						memberItem.animateCoord(x, y, memberItemAnimateFrameCount);
						// 後処理スレッドを作成
						fork( _post_update_member_thread_func.bindenv(this), i, x, y);
						x *= -1;
					}
				}
			}
		}
		// 情報は全て表示更新済みか？
		if (_check_update_already()) 
		{
			// 決定済みルール情報 ダイアログ表示期間の最低保証
			// カウント開始
			if (! frameCount) 
				frameCount = FrameCount();	// frameカウント
		}
	}

	//------------------------------
	// subitemインジケータ類が全て更新表示されるまで、この関数内で待つ
	// (ダイアログ表示期間の最低保証 あり)
	//------------------------------
	function wait_warranty_disp()
	{
		while (! frameCount) 
		{
			wait(1);
		}
		// ダイアログ表示期間の最低保証 をチェック
		local remainCount = RULE_INFO_DIALOG_WARRANTY_TIME - frameCount.count;
		if (remainCount > 0) 
			wait(remainCount-1);
	}

};


// 
// 生成時に使用するグローバル関数群
// (めんどくさいので登録しっぱなしにしておく)
// 


function _session_rule_info__copy_setting_item(param, session)
{
	local num = session.get_setting_num();
	local layout = get_layout(param);

	for (local i=0; i<num; i++)
	{
		local key = session.get_itemKey(i);

		// "Request_Ping"は扱わない
		if ("Request_Ping" == key) 
		{
			continue;
		}
		if ("Request_CpuClockup" == key) 
		{
			// emulator CPU(m68k) clockup が未サポートor機能凍結されてる場合
			if (! ::g_emu_task.clockupSupport) 
			{
				continue;
			}
		}
		// 「player間で排他な設定」は扱わない
		if (("exclusive" in session.get_item(i)["subitem"]) 
		 && (session.get_item(i)["subitem"]["exclusive"])
		) {
			continue;
		}

		// copy_PSBValue()でPSBValueから複製したsquirrelインスタンスは
		// 再度copy_PSBValue()で孫複製することができる
		param[ key ] <- copy_PSBValue( session.get_item(i) );

		// "Request_GameRegion"は
		//   「(entity制限なしの)全game_regionを対象としたindex」
		// がルール配布されるで、表示用formもそちら用のに差し替える
		if ("Request_GameRegion" == key) 
		{
			// (これらは弱参照で差し替えられる)
			param[ key ]["subitem"]["form"] = session.region_all_form["form"];
			param[ key ]["subitem"]["regionIds"] = session.region_all_form["regionIds"];
			param[ key ]["subitem"]["regionTags"] = session.region_all_form["regionTags"];
		}

		// subitem.indexを初期化
		param[ key ]["subitem"]["index"] = 0;
		// layoutに追加
		layout.append( key );
	}
}

// paramを改編(共通＆タイトル依存な設定部分をマージ)する
function _session_rule_info__marge_param(param)
{
	local layout = get_layout(param);

	layout.append( null );
	layout.append( null );

	// item追加（複製）
	// ついでにlayoutに追加
	_session_rule_info__copy_setting_item(param, ::g_CommonSession);
	layout.append( null );
	_session_rule_info__copy_setting_item(param, ::g_TitleSession);
//	layout.append( null );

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


// overlapObjの生成
// 外部でwaiting_dialog_overlap()やresult_dialog_overlap()を使って
// dialog表示するのを想定している。
// (生成したoverlapObjはdialog解放後に別途解放すること)
function _create_session_rule_info_overlapObj( session, forced_update=false )
{
	local path = conv_path("system/config/session_rule_info.psb");
	local param = ::util_load_config(path).param;

	// paramを改編する
	_session_rule_info__marge_param( param );

	// 
	local overlapObj = SessionRuleInformationOverlap( param, session, forced_update );

	return overlapObj;
}


// 通信プレイ中のpauseメニューから決定済みルール情報ダイアログを呼び出す用
function result_session_rule_info_dialog( session )
{
	local overlapObj = _create_session_rule_info_overlapObj( session, true );

	result_dialog_overlap( overlapObj, null );

	overlapObj = null;
}


