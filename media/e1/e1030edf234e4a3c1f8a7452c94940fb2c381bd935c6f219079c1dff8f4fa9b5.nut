//----------------------------------------------------------------------
// セッション RoomMember情報の表示とか
//----------------------------------------------------------------------
// NetworkModuleから直接取得するRoomMember情報の取得タイミングを制御する目的で
// このManagerが最新の取得済みRoomMember情報を保持/管理する
// RoomMember情報取得関数(getRoomMembers()/getPeerMember()/getSelfMember())用
enum NETWORK_USERDATA {
	ONLINE_ID			= 0x00000000,
	ONLINE_NAME			= 0x00000001,
//	AVATER_URL			= 0x00000002,
	NAT_TYPE			= 0x00000004,

	PING				= 0x00000100,
	BANDWIDTH			= 0x00000200,

	VCHAT_JOINED		= 0x00010000,
	VCHAT_CONNECTED		= 0x00020000,
	VCHAT_MIC_ATTACHED	= 0x00040000,

/*
	PRIVATE	= (0x00000000
			| ONLINE_ID
			| ONLINE_NAME
//			| AVATER_URL
			| NAT_TYPE
	),
	USERDATA_TRAFFIC	= (0x00000000
						| PING
						| BANDWIDTH
	),
	USERDATA_VCHAT	= (0x00000000
					| VCHAT_JOINED
					| VCHAT_CONNECTED
					| VCHAT_MIC_ATTACHED
	),

	USERDATA_ALL	= (0x00000000
					| PRIVATE
					| TRAFFIC
					| VCHAT
	),
*/
};

//----------------------------------------------------------------------
// RoomMember情報取得制御マネージャ
//----------------------------------------------------------------------
class SessionMemberInfoManager extends Object
{
	session = null;
	debug = null;

	playerNum = null;
	playerID_own = null;

	infoList = null;
	infoListCount = null;

	hndlPollThread = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_playerNum, _playerID_own, _debug=false) 
	{
		::Object.constructor();

		session = ::g_CommonSession;
		debug = _debug;

		playerNum = _playerNum;
		playerID_own = _playerID_own;

		_init_infoList();

		hndlPollThread = fork( _poll_thread_func.bindenv(this) );
	}

	// ----------------------------------
	// デストラクタ
	// ----------------------------------
	function destructor() 
	{
		printf("SessionMemberInfoManager::destructor() \n");

		release();
	}

	// ----------------------------------
	// 解放
	// ----------------------------------
	function release() 
	{
		if (hndlPollThread != null) 
		{
			hndlPollThread.exit(0);
			hndlPollThread = null;
		}

		_release_infoList();
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function _is_selfMember(_playerID)
	{
		if (_playerID == playerID_own) 
			return true;
		return false;
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function _init_infoList()
	{
		infoListCount = 0;

		infoList = [];
		for (local i=0; i<playerNum; i++) 
		{
			local bSelfMember = _is_selfMember(i);

			local params = 0;

			{
				params = params | NETWORK_USERDATA.ONLINE_ID;
				params = params | NETWORK_USERDATA.ONLINE_NAME;
				if (debug) 
				{
//					params = params | NETWORK_USERDATA.AVATER_URL;
					params = params | NETWORK_USERDATA.NAT_TYPE;
				}
			}

			if (! bSelfMember) 
			{
				params = params | NETWORK_USERDATA.PING;
				if (debug) 
				{
					params = params | NETWORK_USERDATA.BANDWIDTH;
				}
			}

			{
				params = params | NETWORK_USERDATA.VCHAT_MIC_ATTACHED;
				if (debug) 
				{
					params = params | NETWORK_USERDATA.VCHAT_JOINED;
					params = params | NETWORK_USERDATA.VCHAT_CONNECTED;
				}
			}

			local info = session.get_RoomMemberInfo(bSelfMember, params);
			
			infoList.append( info );
		}

	}

	// ----------------------------------
	// 
	// ----------------------------------
	function _release_infoList()
	{
		if (infoList) 
		{
			foreach (i, info in infoList) 
			{
				infoList[i] = null;
			}
			infoList = null;
		}
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function _poll_thread_func()
	{
		printf("SessionMemberInfoManager::_poll_thread_func() : start\n");

		while (1) 
		{
			local params = 0;
			local bSelfMember = _is_selfMember(infoListCount);

			// 一人分だけ調べる

			// mic_attach調査
			params = params | NETWORK_USERDATA.VCHAT_MIC_ATTACHED;
			if (debug) 
			{
				params = params | NETWORK_USERDATA.VCHAT_JOINED;
				params = params | NETWORK_USERDATA.VCHAT_CONNECTED;
			}
			// ping調査
			if (! bSelfMember) 
			{
				params = params | NETWORK_USERDATA.PING;
				if (debug) 
				{
					params = params | NETWORK_USERDATA.BANDWIDTH;
				}
			}
			// RoomMember情報 取得
			if (infoList && infoList.len()) 
			{
				local infoSrc = session.get_RoomMemberInfo(bSelfMember, params);
				local infoDst = infoList[infoListCount];
				
				if (infoSrc && infoDst) 
				{
					foreach (key, val in infoSrc) 
					{
//						if (!(key in infoDst)) 
//							printf("SessionMemberInfoManager::_poll_thread_func() : infoDst[\"%s\"] is none ...\n", key);
						// _init_infoList()時に何らかの都合でスロットが欠落
						// している可能性を考慮して新規スロット代入にしておく
						// (既存ならば通常代入と同じになる)
						infoDst[key] <- val;
					}
				}
			}

			infoListCount ++;
			if (infoListCount >= playerNum) 
			{
				infoListCount = 0;
			}

			wait(0);
		}

		exit(0);
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function getInfo(_playerID)
	{
		if (infoList 
		 && _playerID >= 0
		 && _playerID < playerNum
		) {
			return infoList[_playerID];
		}
		return null;
	}

};

//----------------------------------------------------------------------
// RoomMember情報の表示クラス
//----------------------------------------------------------------------

// 全体の表示位置についてはlayer移動でまかなう。


class SessionMemberItem extends Object
{
	rsc = null;
	layer = null;
	layer_scale = null;
	frame = null;

	frame_w = null;
	frame_h = null;
	frame_x = null;
	frame_y = null;

	session = null;
	playerID = null;
	playsideNo = null;	// PlaySide (0:観戦？ 1:1P 2:2P ...)
	bSelfMember = null;
	bSymmetric = null;

	name = null;
	indicator_pside = null;
	indicator_name = null;
	indicator_vc = null;
	indicator_ping = null;
	debug_console = null;		// デバッグ用

	hdlRMIcon = null;	// 0:無効なhandle
	objRMIcon = null;
	errRMIcon = null;

	visibled = null;
	disp_ready = null;
	poll_step = null;

	icon_code = null;
	vc_icon = null;
	ping_icon = null;

	coord = null;

	// 
	layout_w_vc = null;
	layout_h_vc = null;
	// 
	layout_w_ping = null;
	layout_h_ping = null;
	// 
	static layout_w_name = [
		17*16, 		// アカウント文字列(onlineId)採用時
		32*16, 		// ユーザ任意設定の名前(onlineName)採用時
	];
	static layout_h_name = 32;
	// 
	layout_w_pside = null;
	layout_h_pside = null;
	// 
	static layout_w_RMIcon = 32;
	static layout_h_RMIcon = 32;
//	static layout_w_RMIcon = 48;
//	static layout_h_RMIcon = 48;
	layout_x_RMIcon = null;
	layout_y_RMIcon = null;
	// 
	static layout_w_space = 8;
	static layout_w_margin = 0;
	// ボイスチャットicon
	static VoiceChatICON = [
		[ 0 ],
		[ FontIconCodeIDs.NUM_MIC_MUTE_T ],
		[ FontIconCodeIDs.NUM_MIC_T ],
		[ FontIconCodeIDs.NUM_MIC_TALKING_T ],
	];
	// 自分自身の場合のfontColor (0xRRGGBBAA)
	static SelfMemberColor = 0xffff00ff;
	// pingアイコンList
	ping_iconList = null;


	multi_font_path    = null;
	icon_code_path     = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
///	constructor(_playerID, _bSelfMember, _ping_iconList, _symmetric=false, _requestRMIcon=true) 
	constructor(_playerID, _bSelfMember, _ping_iconList, _symmetric=false, _requestRMIcon=false) 
	{
		::Object.constructor();

		session = ::g_CommonSession;
		playerID = _playerID;
		bSelfMember = _bSelfMember;
		ping_iconList = _ping_iconList;
		bSymmetric = _symmetric;

		// レイヤを作成
		_create_layer();

		// 必要なリソースをロード
		multi_font_path    = conv_path(MENU_MULTI_FONT_PATH);
		icon_code_path     = conv_path(CONFIG_FONT_ICON_CODE_PATH);
		rsc = Resource();
		rsc.load(
				multi_font_path, 
				icon_code_path
		);
		while (rsc.loading)
			wait(0);

		::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録
		icon_code = rsc.find(icon_code_path).root.icon_code;

		local font = rsc.find(multi_font_path);

		indicator_pside = Indicator(layer, font);
		indicator_name = IndicatorFitMaxWidth(layer, font, this._get_name_area_width());
		indicator_vc = Indicator(layer, font);
		indicator_ping = Indicator(layer, font);

		// サイズ測定
		layout_w_vc = 0;
		layout_h_vc = 0;
		if (System.getSpec() == "ps3")
		{
			for (local i=0; i<VoiceChatICON.len(); i++)
			{
				update_vc(i);
				if (layout_w_vc < indicator_vc.width) 
					layout_w_vc = indicator_vc.width;
				if (layout_h_vc < indicator_vc.height) 
					layout_h_vc = indicator_vc.height;
			}
		}
		layout_w_ping = 0;
		layout_h_ping = 0;
		for (local i=0; i<ping_iconList.len(); i++)
		{
			local w_bSelfMember = bSelfMember;
			bSelfMember = false;
			update_ping(i);
			if (layout_w_ping < indicator_ping.width) 
				layout_w_ping = indicator_ping.width;
			if (layout_h_ping < indicator_ping.height) 
				layout_h_ping = indicator_ping.height;
			bSelfMember = w_bSelfMember;
		}
		layout_w_pside = 0;
		layout_h_pside = 0;
		// 0P～9P の最大文字幅を算出？
		for (local i=0; i<9; i++)
		{
			update_pside(i);
			if (layout_w_pside < indicator_pside.width) 
				layout_w_pside = indicator_pside.width;
			if (layout_h_pside < indicator_pside.height) 
				layout_h_pside = indicator_pside.height;
		}

		// frameサイズを計算する
		calc_frame()

		if (bSelfMember) 
			indicator_pside.fontColor = SelfMemberColor;
		update_pside(session.get_playside(playerID));	// playsideNoのセットも兼ねる

		// RoomMemberアイコンの取得リクエストを発行
		if (_requestRMIcon) 
		{
			// SQRawTexManagerは単なるプレースホルダ的なstaticクラス。
			// (扱いはSQSystemやSQSystemExと同じ)
			// 間違ってRawTexManager=nullとするとクラス登録が解除されてしまうので注意。

			// リクエスト
			hdlRMIcon = RawTexManager.requestRoomMemberIcon( session.net, -1, playerID );
			printf("hdlRMIcon : %d\n", hdlRMIcon);
			errRMIcon = true;
			if (hdlRMIcon) 
				errRMIcon = false;
		}

		name = "";
		visibled = false;
		layer.visible = true;
		disp_ready = false;
		poll_step = 0;

		if (session.is_debug_MemberInfo()) 
		{
			// コンソールを作成
			debug_console = Console(layer, font, 32*20, 32*10);
			debug_console.setCoord(0, 0);
			debug_console.spaceY = 0;
			debug_console.fontSpeed = 0;
			debug_console.scrollSpeed = 0;
			debug_console.recognizeTag = false;//true;	// タグ解釈：
		}

	}

	// ----------------------------------
	// デストラクタ
	// ----------------------------------
	function destructor() 
	{
		printf("SessionMemberItem::destructor() \n");

		rsc.unload();
		rsc = null;

		layer = null;

		session = null;

		indicator_pside = null;
		indicator_name = null;
		indicator_vc = null;
		indicator_ping = null;
		debug_console = null;

		if (hdlRMIcon) 
			RawTexManager.doneRequest( hdlRMIcon );
		hdlRMIcon = null;
		objRMIcon = null;

		icon_code = null;

		coord = null;
	}

	//------------------------------
	// レイヤを作成
	//------------------------------
	function _create_layer( _layerFolder = null )
	{
		if (layer) return;

		// レイヤを作成
		layer = LayerEx( _layerFolder ? _layerFolder : ::util_get_menu_layerFolder() );	// (座標アニメ付き 拡張レイヤー)
		layer.exZoom = 
			layer_scale = set_layer_scale(layer);	// （将来的には廃止）
		// レイヤスムージング
		layer.smoothing = true;
		layer.priority = PRIORITY_SUBMENU_LAYER;

		layer.visible = false;
	}

	// ----------------------------------
	// frameサイズを計算する
	// ----------------------------------
	function calc_frame()
	{
		frame_w = (0
			+ layout_w_pside//indicator_pside.width
			+ layout_w_space
			+ layout_w_vc//indicator_vc.width
			+ layout_w_ping//indicator_ping.width
			+ layout_w_space
			+ layout_w_RMIcon
			+ this._get_name_area_width()
			+ layout_w_margin * 2
		);
		frame_h = max(layout_h_pside, layout_h_vc, layout_h_ping, layout_h_RMIcon, layout_h_name);
		frame_x = - frame_w / 2;
		frame_y = - frame_h / 2;

printf("------------------ memberItem frame_w : %d, frame_h : %d, frame_x : %d, frame_y : %d\n", frame_w, frame_h, frame_x, frame_y);

		// ついでに各インジケータのy座標を設定
		indicator_pside.top = - frame_h / 2 + iabs(frame_h - layout_h_pside) / 2;
		indicator_vc.top    = - frame_h / 2 + iabs(frame_h - layout_h_vc) / 2;
		indicator_ping.top  = - frame_h / 2 + iabs(frame_h - layout_h_ping) / 2;
		indicator_name.top  = - frame_h / 2 + iabs(frame_h - layout_h_name) / 2;
		layout_y_RMIcon     = - frame_h / 2 + iabs(frame_h - layout_h_RMIcon) / 2;
	}

	function _get_name_area_width() {
		return layout_w_name[ session.allowOptionalUserName ? 1 : 0 ];
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function create_frame()
	{
		// 

		// 
		update_indicator_x();

		if (session.is_debug_MemberInfo()) 
		{
			debug_console.setCoord(frame_x, frame_y + frame_h*2);
		}

		// 縦を若干縮める
		local frame_hh = min(layout_h_pside, layout_h_vc, layout_h_ping, layout_h_RMIcon, layout_h_name) - DIALOG_EDGE_SIZE;
		local frame_yy = - frame_hh / 2;
		frame = DialogFrame(layer, "dialog", "stand", frame_x, frame_yy, frame_w, frame_hh, 192);

		calcCoord();
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function update_indicator_x()
	{
		if (bSymmetric && playsideNo == 1) 
		{
			local offset = 
			indicator_pside.right = frame_w / 2 - layout_w_margin;
			offset = 
			indicator_vc.right = (offset - layout_w_pside) - layout_w_space;
			offset = 
			indicator_ping.right = (offset - layout_w_vc);
			offset = 
			layout_x_RMIcon = (offset - layout_w_ping) - layout_w_space;
			layout_x_RMIcon -= layout_w_RMIcon;
			offset = 
			indicator_name.right = (offset - layout_w_RMIcon);
			// indicator_vcが空な場合、上記のright合わせだと
			// indicator_vc.leftはindicator_vc.rightと一致してしまうので
			// indicator_vc.leftを明示的に設定してやる
			indicator_ping.left  = indicator_ping.right  - layout_w_ping;
			indicator_vc.left    = indicator_vc.right    - layout_w_vc;
			indicator_pside.left = indicator_pside.right - layout_w_pside;
		}
		else 
		{
			local offset = 
			indicator_pside.left = - frame_w / 2 + layout_w_margin;
			offset = 
			indicator_vc.left = (offset + layout_w_pside) + layout_w_space;
			offset = 
			indicator_ping.left = (offset + layout_w_vc);
			offset = 
			layout_x_RMIcon = (offset + layout_w_ping) + layout_w_space;
			offset = 
			indicator_name.left = (offset + layout_w_RMIcon);
		}
/*
		printf("layout : \n");
		printf("\t [vc]   l:%03d, t:%03d, w:%03d, h:%03d, \n", indicator_vc.left, indicator_vc.top, indicator_vc.width, indicator_vc.height);
		printf("\t [ping] l:%03d, t:%03d, w:%03d, h:%03d, \n", indicator_ping.left, indicator_ping.top, indicator_ping.width, indicator_ping.height);
		printf("\t [name] l:%03d, t:%03d, w:%03d, h:%03d, \n", indicator_name.left, indicator_name.top, indicator_name.width, indicator_name.height);
*/
	}

	// ----------------------------------
	// 
	// ----------------------------------

	function set_layer_offset(_x, _y)
	{
		layer.setExOffset(_x, _y);
	}

	function get_frame_rect()
	{
		local frame_rect = Rect();
		frame_rect.setWidth(frame.bounds.w + DIALOG_EDGE_SIZE * 2);
		frame_rect.setHeight(frame.bounds.h + DIALOG_EDGE_SIZE * 2);
		frame_rect.setCoord(
				(frame.bounds.l - DIALOG_EDGE_SIZE) + coord.x, 
				(frame.bounds.t - DIALOG_EDGE_SIZE) + coord.y
		);

		return frame_rect;
	}

	function _get_screen_bounds_4_update_coord() 
	{
		local _bounds = SystemEtc.getSafeScreenBounds();

///		local invert = 1.0 / layer.fitScale;
		local invert = 1.0 / layer_scale;

		if ( !SystemEtc.isSafeScreenBoundsMust() )
			invert = invert * (1.0 / 0.85) * 0.9;

		foreach (key, val in _bounds) 
			_bounds[key] *= invert;

		return _bounds;
	}

	function _update_coord() 
	{
		if (frame) 
		{
			// 補正
			local screen_bounds = _get_screen_bounds_4_update_coord();
			local frame_rect = get_frame_rect();

			if (frame_rect.getLeft()   < screen_bounds.left) 
				coord.x -= (frame_rect.getLeft()   - screen_bounds.left);

			if (frame_rect.getRight()  > screen_bounds.right) 
				coord.x -= (frame_rect.getRight()  - screen_bounds.right);

			if (frame_rect.getTop()    < screen_bounds.top) 
				coord.y -= (frame_rect.getTop()    - screen_bounds.top);

			if (frame_rect.getBottom() > screen_bounds.bottom) 
				coord.y -= (frame_rect.getBottom() - screen_bounds.bottom);

		}

		if (layer) 
		{
//			layer.setOffset(
//				- coord.x.tointeger(), 
//				- coord.y.tointeger() 
//			);
			set_layer_offset(
				- (coord.x * layer_scale).tointeger(), 
				- (coord.y * layer_scale).tointeger() 
			);
		}
	}

	function calcCoord()
	{
		// layer移動でまかなう。

		if (!coord) 
		{
			coord = ::Coord();

			coord.x = - 1920 / 2;
			coord.y = - 1080 / 2;

			if (playsideNo != 1) 
				coord.x *= -1;
		}

		// 表示座標の更新(領域内への補正付き)
		_update_coord();

		getCoord();

		layer.setCoord(coord.x, coord.y);	// 拡張レイヤの機能

	}

	function update_vc(_vc_icon)
	{
		if (vc_icon != _vc_icon) 
		{
			local str = get_item_string(VoiceChatICON[_vc_icon], icon_code, " ");
//			printf("--------------------------- VoiceChat Icon : \"%s\"\n", str);
			indicator_vc.print(str);
			if (frame_h != null && layout_h_vc != null) 
				indicator_vc.top   = - frame_h / 2 + iabs(frame_h - layout_h_vc) / 2;
		}
		vc_icon = _vc_icon;
	}

	function update_ping(_ping_icon)
	{
		if (ping_icon != _ping_icon) 
		{
			local str = " ";
			if (! bSelfMember 
			 && _ping_icon < ping_iconList.len() 
			) {
				str = get_item_string(ping_iconList[_ping_icon], icon_code, " ");
			}
//			printf("--------------------------- ping Icon : \"%s\"\n", str);
			indicator_ping.print(str);
			if (frame_h != null && layout_h_ping != null) 
				indicator_ping.top   = - frame_h / 2 + iabs(frame_h - layout_h_ping) / 2;
		}
		ping_icon = _ping_icon;
	}

	function update_pside(_playsideNo)
	{
		if (playsideNo != _playsideNo) 
		{
			local str;
			if (_playsideNo == null || _playsideNo < 1) 
				str = " ";
			else 
				str = format("%dP", _playsideNo);

//			printf("--------------------------- pside : \"%s\" , playerID : %d\n", str, playerID);
			indicator_pside.print(str);
			if (frame_h != null && layout_h_pside != null) 
				indicator_pside.top   = - frame_h / 2 + iabs(frame_h - layout_h_pside) / 2;
		}
		playsideNo = _playsideNo;
	}

	function update_RMIcon()
	{
		if (objRMIcon 
		 && (layout_x_RMIcon != null) 
		 && (layout_y_RMIcon != null)
		) {
			// (SQRawTexLayerはセンター座標指定)
			objRMIcon.setCoord(
					(layout_x_RMIcon + layout_w_RMIcon / 2), 
					(layout_y_RMIcon + layout_h_RMIcon / 2) 
			);
			// layout_w/hのサイズになるようにscalingする
			objRMIcon.setZoom(
				(layout_w_RMIcon.tofloat() / objRMIcon.width.tofloat()), 
				(layout_h_RMIcon.tofloat() / objRMIcon.height.tofloat()) 
			);
		}
	}

	function check_RMIcon()
	{
		// RoomMemberアイコンの更新(取得できたら表示する)
		
		if (!objRMIcon && !errRMIcon && hdlRMIcon && layer) 
		{
			// リクエスト完了確認 (エラー終了も完了扱い)
			if (RawTexManager.checkRequest( hdlRMIcon )) 
			{
				printf("update_RMIcon() : success checkRequest() :  hdlRMIcon:%d\n", hdlRMIcon);
				errRMIcon = true;
				// 実際にSQRawTexLayerインスタンスを取得してみないと判らない
				objRMIcon = RawTexManager.getRawTexLayer( hdlRMIcon, layer );
				if (objRMIcon) 
				{
					printf("update_RMIcon() : success getRawTexLayer() : hdlRMIcon:%d\n", hdlRMIcon);
					objRMIcon.smoothing = true;
					update_RMIcon();
					errRMIcon = false;
				}
/*				// (SQRawTexLayerインスタンスが解放されない間はリクエスト閉めても大丈夫)
				RawTexManager.doneRequest( hdlRMIcon );
				hdlRMIcon = null;
*/			}
		}
	}

	function update()
	{
//		local info = session.get_RoomMemberInfo(bSelfMember);
		local info = session.get_MemberInfo( playerID );

		local name_key = "onlineId";
		if (session.allowOptionalUserName) 
			name_key = "onlineName";


		// 現在、get_RoomMemberInfo の実装が不完全
		name_key = "name";


		if (name.len() == 0 && (name_key in info)) 
		{
			if (bSelfMember) 
				indicator_name.fontColor = SelfMemberColor;
			name = info[name_key].slice(0);	// 完全な新規コピー
//			name = "MMMMMMMMMMMMMMMM";
			indicator_name.print(name);
			printf("name %s width %d\n", name, indicator_name.width);
			disp_ready = true;
		}

		indicator_pside.visible = visibled;
		indicator_name.visible = visibled;
		indicator_vc.visible = false;
		indicator_ping.visible = false;

		update_pside(session.get_playside(playerID));

		if ("mic_attached" in info) 
		{
			switch (session.get_state_voiceChat_MIC(info["mic_attached"])) 
			{
			case VoiceChatMIC.OFF:
				indicator_vc.visible = visibled;
				update_vc(1);
				break;
			case VoiceChatMIC.ON:
				indicator_vc.visible = visibled;
				update_vc(session.get_voiceChatTalking(playerID) ? 3 : 2);
				break;
			case VoiceChatMIC.DETACHED:
			case VoiceChatMIC.UNKNOWN:
			case VoiceChatMIC.ERROR:
				indicator_vc.visible = false;
				update_vc(0);
				break;
			}
		}

		if (! bSelfMember)
		{
			if ( "rtt" in info ) 
			{
				local ping_index = session.ping2index( info["rtt"] * 1000 );
				update_ping( ping_index );
				indicator_ping.visible = true;
			}
			else if ( "ping" in info ) 
			{
				local ping_index = session.ping2index( info["ping"] * 1000 );
				update_ping( ping_index );
				indicator_ping.visible = true;
			}
		}
/*	!!!未実装
		// RoomMemberアイコンの更新(取得できたら表示する)
		{
			check_RMIcon();
			if (objRMIcon) 
			{
				objRMIcon.visible = visibled;
				update_RMIcon();
			}
		}*/

		if (session.is_debug_MemberInfo() && debug_console != null) 
		{
			local str = format(" onlineId : \n   \"%s\"\n  onlineName : \n   \"%s\"\n natType : %d\n joined : %s\n connected : %s\n mic_attached : %d\n",
				("onlineId" in info) ? info["onlineId"] : "?",
				("onlineName" in info) ? info["onlineName"] : "?",
				("natType" in info) ? info["natType"] : -1,
				("joined" in info) ? info["joined"].tostring() : "?",
				("connected" in info) ? info["connected"].tostring() : "?",
				("mic_attached" in info) ? info["mic_attached"] : -1
			);
			if (! bSelfMember) 
			{
				str += format(" ping : %d\n bandwidth : %d\n",
					("ping" in info) ? info["ping"] : -1,
					("bandwidth" in info) ? info["bandwidth"] : 0
				);
			}
			debug_console.clear();
			debug_console.makeEmpty();	// 文字列を空に。print()は文字列を追加する
			debug_console.print(str);
			debug_console.visible = visibled;
		}

	}

	function poll()
	{
		switch (poll_step)
		{
		case 1:
			visibled = false;
			update();
			if (disp_ready) 
			{
				create_frame();
				poll_step ++;
			}
			break;
		case 2:
			if (frame) 
				frame.open(false);
			poll_step ++;
			break;
		case 3:
			if (! frame || ! frame.getAnimating()) 
			{
				poll_step ++;
			}
			break;
		case 4:
			visibled = true;
			update();
//			poll_step ++;
			break;
		case 5:
			visibled = false;
			update();
			if (frame) 
				frame.close(false);
			poll_step ++;
			break;
		case 6:
			if (! frame || ! frame.getAnimating()) 
			{
				frame = null;
				poll_step = 0;
			}
			break;
		default:
			break;
		}
	}

	function open()
	{
		poll_step = 1;
	}

	function close()
	{
		poll_step = 5;
	}

	function is_opened()
	{
		return (poll_step == 4);
	}

	function setVisible(_b)
	{
		layer.visible = _b;
	}

	function setSymmetric(_b)
	{
		if (bSymmetric != _b) 
		{
			bSymmetric = _b;
			update_pside(session.get_playside(playerID));
			update_indicator_x();
			update_RMIcon();
		}
	}

	// (layerExのcoord つまりframeの中心座標)
	function initCoord(_x, _y)
	{
		if (!coord) 
			coord = ::Coord();

		coord.x = _x;
		coord.y = _y;
	}

	// (layerExのcoord つまりframeの中心座標)
	function getCoord()
	{
		if (coord) 
		{
//			printf("coord.x : %d, layer.coordX : %d\n", coord.x, layer.coordX);
//			printf("coord.y : %d, layer.coordY : %d\n", coord.y, layer.coordY);
			coord.x = layer.coordX;		// 拡張レイヤの機能
			coord.y = layer.coordY;		// 拡張レイヤの機能
		}
		return coord;
	}

	// (layerExのcoord つまりframeの中心座標)
	function animateCoord(_x, _y, _frameCount=10)
	{
		layer.animateCoord(_x, _y, _frameCount, 0);	// 拡張レイヤの機能
	}

	function getAnimating()
	{
		return layer.animating;
	}

	function setPriority(_prio)
	{
		local old = layer.priority;
		layer.priority = _prio;
//printf("---------------------------- memberItem.layer.priority : %d -> %d\n", old, layer.priority);
		return old;
	}

	// 
	function cloneRMIcon(_layer)
	{
		local ret = null;
		// SQRawTexLayer取得実績がある、有効なhandle
		if (objRMIcon && hdlRMIcon) 
		{
			// SQRawTexLayer 取得
			ret = RawTexManager.getRawTexLayer( hdlRMIcon, _layer );
			if (ret) 
				printf("cloneRMIcon() : success getRawTexLayer() : hdlRMIcon:%d\n", hdlRMIcon);
		}
		return ret;
	}

};


