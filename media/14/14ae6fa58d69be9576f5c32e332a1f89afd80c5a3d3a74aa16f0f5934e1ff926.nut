//----------------------------------------------------------------------
// セッション検索リスト
//----------------------------------------------------------------------



class SessionSearchListItem extends SelectListItemBase
{
	no = null;	// list_itemのindex
	id = null;	// roomDataのindex

	session = null;
	sessionInfo = null;

	indicator_no = null;
	indicator_ping = null;
	indicator_region = null;

	hdlRMIcon = null;	// 0:無効なhandle
	objRMIcon = null;
	errRMIcon = null;
	layout_x_RMIcon = null;
	layout_y_RMIcon = null;

	// bakup
	ping_old = null;

	ping_max_w = null;
	region_max_w = null;

	no_form     = null;
	name_max_w  = null;		// 半角15文字()
	separater_w = null;
	icon_max_w  = null;

	icon_code   = null;

	constructor(_parentFrame, _no, _id, _session, _sessionInfo)
	{
		no = _no;
		id = _id;
		session = _session;
		sessionInfo = _sessionInfo;
		
		local _name_font = _parentFrame.rsc.find(_parentFrame.multi_font_path);
		
		indicator_no = Indicator(_parentFrame.layer, _name_font);
		indicator_ping = Indicator(_parentFrame.layer, _name_font);
		indicator_region = Indicator(_parentFrame.layer, _name_font);
		
		ping_old = -1;
		
		name_max_w  = 32*16;
		separater_w = 32;
		icon_max_w  = 32;
//		icon_max_w  = 48;
		
		local param = _parentFrame.param;
		if ("list_item" in param) 
		{
			no_form     = param.list_item.no_form;
			if (typeof param.list_item.name_max_w == "array") 
			{
				// アカウント文字列(onlineId)採用時
				name_max_w  = param.list_item.name_max_w[0];
				// ユーザ任意設定の名前(onlineName)採用時
				if (session.allowOptionalUserName) 
					name_max_w  = param.list_item.name_max_w[1];
			}
			else 
			{
				name_max_w  = param.list_item.name_max_w;
			}
			separater_w = param.list_item.separater_w;
			icon_max_w  = param.list_item.icon_max_w;
		}
		
//		icon_code = _parentFrame.icon_code;
		icon_code = _parentFrame.rsc.find(_parentFrame.icon_code_path).root.icon_code;
		
		ping_max_w = 0;
		region_max_w = 0;
		// 最大サイズ測定
		foreach (ping in session.ping_iconList) 
		{
			indicator_ping.print(get_item_string(ping, icon_code));
			if (ping_max_w < indicator_ping.width) 
				ping_max_w = indicator_ping.width;
		}
		foreach (region in sessionInfo.region_form) 
		{
			indicator_region.print(get_item_string(region));
			if (region_max_w < indicator_region.width) 
				region_max_w = indicator_region.width;
		}
		ping_max_w += separater_w;
		region_max_w += separater_w;
		name_max_w += separater_w;
		
		::SelectListItemBase.constructor(_parentFrame, _name_font, name_max_w - separater_w);
		
		update();
		print(sessionInfo.name);
	}

	function update()
	{
		local w_color_old = indicator_name.fontColor;

		local w_visible = visibled;
		local w_color = 0xffffffff;

		switch (state) 
		{
		case MenuItemStatus.DISABLE:
//			w_color = 0x808080ff;
			w_visible = false;
			break;
		case MenuItemStatus.ENABLE:
			w_color = 0xffffffff;
			break;
		case MenuItemStatus.GRAYOUT:
			w_color = 0x808080ff;
			break;
		}

		indicator_no.visible     = w_visible;
		indicator_name.visible   = w_visible;
		indicator_ping.visible   = w_visible;
		indicator_region.visible = w_visible;

		indicator_no.fontColor     = w_color;
		indicator_name.fontColor   = w_color;
		indicator_ping.fontColor   = w_color;
		indicator_region.fontColor = w_color;

		// RoomMemberアイコンの更新
		{
			if (objRMIcon) 
			{
				objRMIcon.visible = w_visible;
				if (w_color == 0xffffffff) 
					objRMIcon.opacity = 255;
				else 
					objRMIcon.opacity = 128;
			}
		}

		session.getInfoList(id, sessionInfo);

		if (ping_old != sessionInfo.ping) 
		{
			printf("sessionInfo.ping is changed !! : %d -> %d\n", ping_old, sessionInfo.ping);
			indicator_ping.print(
					get_item_string(session.ping_iconList[sessionInfo.ping], icon_code)
			);
			ping_old = sessionInfo.ping;
		}

		return (w_color_old != indicator_name.fontColor);
	}

	function print(_str)
	{
		name = _str;
		
//		update();
		
		indicator_no.print(format(no_form, no+1));
		indicator_name.print(name);
		if (sessionInfo.region_form_index != null) {
			indicator_region.print( get_item_string(sessionInfo.region_form[sessionInfo.region_form_index]) );
		}
		
		w_width  = indicator_no.width 
				+ (icon_max_w + separater_w) 
				+ name_max_w 
				+ ping_max_w 
				+ region_max_w;
		w_height = indicator_name.height;
		w_left   = indicator_no.left;
		w_top    = indicator_name.top;
		w_right  = w_left + w_width;
		w_bottom = w_top  + w_height;
	}

	function setCoord(_x, _y)
	{
		setLeft(_x);
		setTop(_y);
	}

	function setLeft(_x)
	{
		w_left = _x;
		
		local offset = w_left;
		indicator_no.left = offset;
		offset += indicator_no.width;
		layout_x_RMIcon = offset;
		// (icon)
		offset += (icon_max_w + separater_w);
		indicator_name.left = offset;
		offset += name_max_w;
		indicator_ping.left = offset;
		offset += ping_max_w;
		indicator_region.left = offset;
		offset += region_max_w;
		
		w_right = offset;
//		w_width = indicator_name.width;
		
//		update_RMIcon();
	}

	function setRight(_x)
	{
		w_right = _x;
		
		local offset = w_right;
		indicator_region.right = offset;
		offset -= region_max_w;
		indicator_ping.right = offset;
		offset -= ping_max_w;
		indicator_name.right = offset;
		offset -= name_max_w;
		layout_x_RMIcon = (offset - icon_max_w);
		// (icon)
		offset -= (icon_max_w + separater_w);
		indicator_no.right = offset;
		offset -= indicator_no.width;
		
		w_left   = offset;
//		w_width = indicator_name.width;
		
//		update_RMIcon();
	}

	function setTop(_y)
	{
		w_top    = _y;
		
		indicator_no.top = 
		// (icon)
		indicator_name.top = 
		indicator_ping.top = 
		indicator_region.top = w_top;
		layout_y_RMIcon = indicator_name.top + (indicator_name.height - icon_max_w) / 2;
		
		w_bottom = indicator_name.bottom;
//		w_height = indicator_name.height;
		
//		update_RMIcon();
	}

	function setBottom(_y)
	{
		w_bottom  = _y;
		
		indicator_no.bottom = 
		// (icon)
		indicator_name.bottom = 
		indicator_ping.bottom = 
		indicator_region.bottom = w_bottom;
		layout_y_RMIcon = indicator_name.top + (indicator_name.height - icon_max_w) / 2;
		
		w_top = indicator_name.top;
//		w_height = indicator_name.height;
		
//		update_RMIcon();
	}

	//------------------------------
	// RoomMemberアイコンの取得/解放はparentが呼ぶよ
	// (明示的に解放処理が必要だったり、SQRawTexLayer取得時にlayerが必要だったり)
	//------------------------------

	function request_RMIcon()
	{
		// RoomMemberアイコンの取得リクエストを発行

		// SQRawTexManagerは単なるプレースホルダ的なstaticクラス。
		// (扱いはSQSystemやSQSystemExと同じ)
		// 間違ってRawTexManager=nullとするとクラス登録が解除されてしまうので注意。

		// リクエスト
		hdlRMIcon = RawTexManager.requestRoomMemberIcon( session.net, id, 0);
		printf("request_RMIcon() : hdlRMIcon : %d\n", hdlRMIcon);
		errRMIcon = true;
		if (hdlRMIcon) 
			errRMIcon = false;
	}

	function done_RMIcon()
	{
		if (hdlRMIcon) 
			RawTexManager.doneRequest( hdlRMIcon );
		hdlRMIcon = null;
		objRMIcon = null;
	}

	function update_RMIcon()
	{
		if (objRMIcon 
		 && (layout_x_RMIcon != null) 
		 && (layout_y_RMIcon != null)
		) {
			// (SQRawTexLayerはセンター座標指定)
			objRMIcon.setCoord(
					(layout_x_RMIcon + icon_max_w / 2), 
					(layout_y_RMIcon + icon_max_w / 2) 
			);
			// layout_w/hのサイズになるようにscalingする
			objRMIcon.setZoom(
				(icon_max_w.tofloat() / objRMIcon.width.tofloat()), 
				(icon_max_w.tofloat() / objRMIcon.height.tofloat()) 
			);
		}
	}

	function check_RMIcon(_parent_layer)
	{
		// RoomMemberアイコンの更新(取得できたら表示する)
		
		if (!objRMIcon && !errRMIcon && hdlRMIcon && _parent_layer) 
		{
			// リクエスト完了確認 (エラー終了も完了扱い)
			if (RawTexManager.checkRequest( hdlRMIcon )) 
			{
				printf("update_RMIcon() : success checkRequest() :  hdlRMIcon:%d\n", hdlRMIcon);
				errRMIcon = true;
				// 実際にSQRawTexLayerインスタンスを取得してみないと判らない
				objRMIcon = RawTexManager.getRawTexLayer( hdlRMIcon, _parent_layer );
				if (objRMIcon) 
				{
					printf("update_RMIcon() : success getRawTexLayer() : hdlRMIcon:%d\n", hdlRMIcon);
					objRMIcon.smoothing = true;
					update_RMIcon();
					errRMIcon = false;
				}
				// (SQRawTexLayerインスタンスが解放されない間はリクエスト閉めても大丈夫)
				RawTexManager.doneRequest( hdlRMIcon );
				hdlRMIcon = null;
			}
		}
	}

};

class SessionSearchListCounter extends SelectListCounterBase
{
	plural = null;

	constructor(_parentFrame)
	{
		::SelectListCounterBase.constructor(_parentFrame);
		
		plural = null;
		
		local param = _parentFrame.param;
		if ("list_counter" in param) 
		{
			if ("dispLeft" in param.list_counter) 
				dispLeft = param.list_counter.dispLeft;

			if ("text_form_plural" in param.list_counter) 
			{
				plural = get_item_string( param.list_counter.text_form_plural );
			}

			if ("text_form" in param.list_counter) 
			{
				caption = get_item_string( param.list_counter.text_form );
				print(caption, _parentFrame);
			}
		}
	}

	// override
	function update(_parentFrame)
	{
		local hit_count = _parentFrame.itemList.len();
		local format_str = ( (hit_count > 1) && (null != plural) ) ? plural : caption;
		
		indicator_caption.print(
				format(format_str, _parentFrame.itemList.len())
		);
		
	}

};


class SessionSearchListFrame extends SelectListFrame
{
	append_end = null;
	append_req = null;
	session = null;

	last_infoListLen = null;

	constructor(session, _max_w=0) 
	{
		this.session = session;
		if (_max_w <= 0) _max_w = 1;

		::SelectListFrame.constructor(_max_w);

		always_update = true;

	}

	//------------------------------
	// 閉じる
	// override
	//------------------------------
	function close()
	{
		
		// RoomMemberアイコンの解放
		// (明示的な解放が必要なため)
//		foreach (i, item in itemList) 
//		{
//			item.done_RMIcon();
//		}
		
		::SelectListFrame.close();
	}

	//------------------------------
	// 派生クラス用ポーリング関数
	//------------------------------
	function _poll_inherited()
	{
		if (append_end) return;

		if (!append_req) return;

		local infoListLen = session.getInfoListLen();

		while (session.getInfoListLen() > last_infoListLen) 
		{
			local info = session.getInfoList(last_infoListLen);
			if (info != null) 
			{
				local id = last_infoListLen;
				local no = itemList.len();
				
				// (同一ルーム作成者のゾンビ部屋への対策)
				foreach (i, val in itemList) 
				{
					// 同じonlineId/Nameがリスト上に既に存在する場合
					if (val.sessionInfo.name == info.name) 
					{
						if (0) 
						{
							// 古い方をgrayoutする
							val.setStatus(MenuItemStatus.GRAYOUT);
						}
						else
						{
							// 差し替える(item削除)
//							itemList[i].done_RMIcon();	// 明示的な解放が必要
							itemList[i] = null;
							no = i;
							break;
						}
					}
				}
				
				local item = SessionSearchListItem(this, no, id, session, info);
				// 登録
				local i=0;
				for ( ; i<itemList.len(); i++) 
				{
					if (itemList[i] == null) 
					{
						itemList[i] = item;
						break;
					}
				}
				if (i >= itemList.len())
					itemList.append(item);
				
				// RoomMemberアイコンの取得リクエストを発行
//				item.request_RMIcon();
			}
			last_infoListLen ++;

			if (itemList.len() >= param["limit_num"]) 
			{
				printf("add list end ... limit(%d)\n", param["limit_num"]);
				append_end = true;
				break;
			}

		}

		// RoomMemberアイコンの取得polling
//		foreach (i, item in itemList) 
//		{
//			item.check_RMIcon(layer);
//		}

		// （セッション検索処理中チェック）
		//local res = session.wait_check(true);
		//if (res > SessionWaitCheckResult.COMPLETED) 
		//	append_end = true;
	}

	//------------------------------
	// itemListを生成する
	//------------------------------
	function _create_itemList()
	{
		::SelectListFrame._create_itemList();

		// 少なくとも1件は存在しているハズ

		append_end = false;
		append_req = true;

		last_infoListLen = 0;

		_poll_inherited();

	}

	//------------------------------
	// カウンタインジケータを生成する
	//------------------------------
	function _create_counter()
	{
		::SelectListFrame._create_counter();

		if ("list_counter" in param) 
		{
			indicator_counter = SessionSearchListCounter(this);
		}
	}

	function _create_column(_frame_w, _item, y)
	{
		// 継承元の実行
		::SelectListFrame._create_column(_frame_w, _item, y);

		local w = _item.region_max_w;
		local x = _item.indicator_region.left;

		if ("list_column" in param) 
		{
			indicator_column = SelectListItemBase(this, rsc.find(multi_font_path));
			printf("indicator_column %s %s %s\n", w, x, y);

			if ("text_form" in param.list_column) 
				indicator_column.print( get_item_string( param.list_column.text_form ) );

			// セッションリストのバージョン位置、幅に合わせて表示する場合
			if ( x != null )
			{
				indicator_column.setCoord( x, y );
				indicator_column.indicator_name.setFontScaleX( w / indicator_column.getWidth() );
			}
			else
			{
				// センタリング
				indicator_column.setCoord( indicator_column.getWidth() / 2, y);
				// 左右端揃え
				if ("dispLeft" in param.list_column) 
				{
					if (param.list_column.dispLeft) 
						indicator_column.setLeft( - w / 2 );
					else 
						indicator_column.setRight(  w / 2 );
				}
			}
		}
	}

	function set_append_itemList(_b)
	{
		append_req = _b;
	}
/*
	function is_end_append_itemList()
	{
		return append_end;
	}
*/
};


function session_search_list(session, info_frame)
{
	local game_exit = false;

	// 開始index
	local index = 0;

//	print("---- check 00\n");
	// 
	// （アイテムが１つもないケースに選択リストフレームが対応してないの）
	// 
	// 待ち

	// XXXX いらない
	//game_exit = session.wait_search();
	//if (game_exit) return game_exit;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local path = conv_path("system/config/session_ui_search_list.psb");
	// 必要なリソースをロード
	local rsc = Resource();
	rsc.load(
			path
	);
	while (rsc.loading)
		wait(0);

	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param);

	local msgKey = null;
	local guideKey = null;
	if ("msgKey" in param) 
		msgKey = get_item_string( param.msgKey );
	if ("guideKey" in param) 
		guideKey = get_item_string( param.guideKey );


	// 選択リストフレームを生成
	local select_frame = SessionSearchListFrame(session, SCREEN_XSIZE/2);
	select_frame.init(index, param);


	// （無いなら）説明フレームを生成
	local frame = null;
	if (!info_frame) 
	{
		frame = MenuInfoFrame();
		info_frame = frame;
		info_frame.init();
	}

	// 開く
	select_frame.open();

	// （生成したなら）説明フレーム 開く
	if (frame) 
	{
		info_frame.open();
	}

	// 説明もガイドも１種類しかないから
	info_frame.set(msgKey, guideKey);


	// セッション検索処理 停止済みフラグ
	local stopped_session_search = false;


	local loop_exit = false;
	while (!loop_exit && !game_exit) 
	{
		local res;

		// （セッション検索処理中）
		res = session.wait_check(true);
		if (res > SessionWaitCheckResult.COMPLETED) {
			game_exit = session.wait_check();
			break;
		}

		if (input.keyPressed(KEY.B)) 
		{
			// 終了
			::g_menu_sound.on_back(); // SE再生
			loop_exit = true;
		}
		else 
		// ポーリングする
		if (select_frame.poll()) 
		{
			// なんか変化あり
			if (index == select_frame.index) 
			{
				// 決定ボタンが押された
				
				local item = select_frame.get_current_item();
				if (item && item.getStatus() == MenuItemStatus.ENABLE) 
				{
					// 選択した検索セッションに接続する？
					
					// SE再生
					::g_menu_sound.on_enter();
					
					// 検索セッション接続フラグ
					local start_join = false;
					
					// セッション検索処理中の場合、すでに1つ以上の検索を完了
					// しているためsession.wait_check()は常にCOMPLETED以上を
					// 返してしまう。
					// ココではconfirm_dialog()は使えない。
					
					// ダイアログ生成
					local dialog = NoticeDialog();
					dialog.init();
					dialog.open(
							"NoticeMsg__NET_CONF_JOIN_SESSION", 
							"GuideBody__YES_NO"
					);
					for (;;) 
					{
						// （セッション検索処理中・・・かもしれない）
						res = session.wait_check(true);
						if (res > SessionWaitCheckResult.COMPLETED) {
							game_exit = res;
							break;
						}

						if (input.keyPressed(KEY.B)) 	// キャンセル優先
						{
							break;
						}
						else 
						if (input.keyPressed(KEY.A)) 
						{
							// 検索セッション接続
							start_join = true;
							break;
						}
						// 1フレーム休む
						wait(0);
					}

					// SE再生
					if (start_join) 
						::g_menu_sound.on_enter();
					else
						::g_menu_sound.on_back();

					dialog.close();

					if (game_exit) 
					{
						game_exit = session.wait_check();
						break;
					}

					// 検索セッション接続
					if (start_join) 
					{
						// （まだやってるかもしれない）
						// セッション検索をキャンセルする。

//						print("---- check 00\n");
						select_frame.set_append_itemList(false);
						wait(0);
						
//						print("---- check 000\n");
						
						if (stopped_session_search == false) 
						{
							// セッション検索のcancel処理
							//game_exit = session.stopSearch();
							stopped_session_search = true;
							//if (game_exit) break;
						}
						
//						print("---- check 004\n");
						
						// 検索セッションへの接続
						session.join(item.id);
						
//						print("---- check 005\n");
						
						// （どっちの処理が妥当かなぁ？）
						//if (0) 
						if (1) 
						{
							// （キャンセル不可）
							res = session.waiting_dialog(
									"NoticeMsg__NET_SEQ_SESSION_JOINING", 
									false
							);
							
							print("---- check 006_0\n");
							
							// 成功／失敗に関わらず選択リストから抜ける。
							// セッション検索も止まってるしね。
							game_exit = session.wait_check();
							if (game_exit) break;
							
							print("---- check 007_0\n");
						}
						else 
						{
							// （キャンセルあり）
							res = session.waiting_dialog(
									"NoticeMsg__NET_SEQ_SESSION_JOINING" 
							);
							
							print("---- check 006_1\n");
							
							// 成功
							if (res) 
							{
								game_exit = session.wait_check();
								if (game_exit) break;
							}
							// 失敗
							else 
							{
								res = session.wait_check(true);
								// キャンセルではない？
								if (res != SessionWaitCheckResult.ERROR_CANCEL) 
								{
									// 失敗した相手をグレーアウトする
									item.setStatus(MenuItemStatus.GRAYOUT);
								}
								// セッション処理状態フラグのクリア
								session.clearStatus();
							}
							
							print("---- check 007_1\n");
						}
						
					}
					
				}
			}
			else 
			{
				// メニューアイテム変更
				index = select_frame.index;
			}
		}
		else if (input.keyPressed(KEY.Y)) // KEY_TRIANGLEが押された
		{
			// ユーザープロファイル表示 (表示対象：Host(ルーム主))
			
			// システムGUIが終了するまで戻ってこないので、
			// ココで判定＆呼び出ししても問題無かろ
			
			local item = select_frame.get_current_item();
			if (item && item.getStatus() == MenuItemStatus.ENABLE) 
			{
				// SE再生
				::g_menu_sound.on_enter();
				
				// システムGUIによる表示
				session.showRoomOwnerProfile(item.id );
			}
			else
				::g_menu_sound.on_ng();
		}

		info_frame.draw();
		// 1フレーム休む
		wait(0);
	}

	// （生成したなら）説明フレーム 閉じる
	if (frame) 
	{
		info_frame.close();
	}
	// 閉じる
	select_frame.close();


	if (stopped_session_search == false) 
	{
		// セッション検索のcancel処理 
		// ・・・ココでcancelせずにsearch roomかけっぱにしてたのは
		// なにか理由があるのか？
		// 例えばリストに同じ相手が載らないようにするため。とか・・・
		session.cancel();
		//game_exit = session.stopSearch();
		stopped_session_search = true;
	}

	select_frame = null;
//	delete SessionSearchListFrame;
//	delete SessionSearchListCounter;
//	delete SessionSearchListItem;

	// ゲーム終了かを返す
	return game_exit;
}

