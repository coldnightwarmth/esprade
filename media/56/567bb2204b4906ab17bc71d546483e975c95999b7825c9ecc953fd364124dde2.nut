class MenuSettingPadRapid
{
	rsc = null;
	layer = null;
	frame = null;
	indicatorList = null;
	indicator_cap_icon = null;
	indicator_cap_text = null;
	cursorLeft = null;
	cursorRight = null;
	inputHub = null;
	input = null;
	itemStateList = null;

	offset_x = null;

	cursor_w = null;

	caption_h_base = null;

	frame_w = null;
	frame_h = null;
	frame_x = null;
	frame_y = null;

	moveInterval = null;

	index = null;	// インスタンス生成元も参照
	m_canceled = false;	// インスタンス生成元も参照
	m_repeat_setter = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor() 
	{
		m_canceled = false;
		m_repeat_setter = null;
	}

	//------------------------------
	// caption変更
	//------------------------------
	function update_caption(_caption_icon, _caption_text) 
	{
		if (indicator_cap_icon && indicator_cap_text) 
		{
			indicator_cap_icon.print(_caption_icon);
			indicator_cap_text.print(_caption_text);
			local width  = indicator_cap_icon.width + indicator_cap_text.width;
			local height_offset = (indicator_cap_icon.height - indicator_cap_text.height)/2;
			// 見出しの表示位置を決定
			indicator_cap_icon.setCoord(- width / 2,                            caption_h_base - indicator_cap_icon.height                );
			indicator_cap_text.setCoord(- width / 2 + indicator_cap_icon.width, caption_h_base - indicator_cap_icon.height + height_offset);
		}
	}
	
	//------------------------------
	// itemstate変更（0:disable, 1:enable, 2:gray_out）
	//------------------------------
	function update_itemstate(_index, itemstate, _visible=true) 
	{
		if (indicatorList && itemStateList) 
		{
			itemStateList[_index] = itemstate;
			local indicator = indicatorList[_index];
			local w_color_old = indicator.fontColor;
			switch (itemstate) 
			{
			case 0:
				indicator.visible = false;
				break;
			case 1:
				indicator.fontColor = 0xffffffff;
				indicator.visible = _visible;//true;
				break;
			case 2:
				indicator.fontColor = 0x808080ff;
				indicator.visible = _visible;//true;
				break;
			}

			if (w_color_old != indicator.fontColor) 
			{
				indicator.print(selectList[_index]);
			}
		}
	}
	
	//------------------------------
	// 初期化
	//------------------------------
	function init(_index, caption_icon, caption_text, selectList, _offset_x) 
	{
		index = _index;
		offset_x = _offset_x;

		// 必要なリソースをロード
		local multi_font_path    = conv_path(MENU_MULTI_FONT_PATH);
		rsc = Resource();
		rsc.load(
				multi_font_path 
		);
		while (rsc.loading)
			wait(0);

		// フォントサイズ
		local font_w = 0;
		local font_h = 0;
		// 各表示位置の画面中央からのオフセット(y)
		local screen_offset_y = - 150 / 2;
		// フレーム内の余白(x)
		local frame_margin_x = 48;
		// カーソルのサイズ(w)
		cursor_w = 64 + 12;

		// レイヤを作成
		layer = ScaledLayer();
		layer.priority = PRIORITY_SUBMENU_LAYER; // プライオリティ
		layer.smoothing = true;                  // レイヤスムージング
		layer.visible = false;
		::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録

		// 選択肢の数だけインジケーターを作成
		indicatorList = [];
		itemStateList = [];
		foreach (i, select in selectList) 
		{
			// インジケーター作成
			local indicator = Indicator(layer, rsc.find(multi_font_path));
			// 文字列表示
			indicator.print(select);
			// インジケーターリストに格納
			indicatorList.append(indicator);
			// フォントサイズ測定
			if (font_h < indicator.height) 
				font_h = indicator.height;
			if (font_w < indicator.width / select.mblen()) 
				font_w = indicator.width / select.mblen();
			// itemstate初期化
			itemStateList.append(1);
		}

		// 行間ドット
		local space = 10;

		// インジケーターを全て表示するのに必要な領域を計算する
		local w = 0, h = 0;
		foreach (indicator in indicatorList) 
		{
			if (w < indicator.width)
				w = indicator.width;
			if (0 < indicator.height) 
				h += indicator.height;
			else
				h += font_h;
		}
		h += (indicatorList.len() - 1) * space;

		// インジケーターの表示位置を決定
		local y = - h / 2 + screen_offset_y;
		foreach (indicator in indicatorList) 
		{
			indicator.setCoord(- w / 2 + offset_x, y);
			indicator.right = w / 2 + offset_x;	// 右詰め
			if (0 < indicator.height) 
				y += indicator.height + space;
			else 
				y += font_h + space;
		}

		// 見出しのインジケーター作成
		indicator_cap_icon = Indicator(layer, rsc.find(multi_font_path));
		indicator_cap_text = Indicator(layer, rsc.find(multi_font_path));
		caption_h_base = - h / 2 + screen_offset_y - space * 2;
		// caption文字 変更
		this.update_caption(caption_icon, caption_text);
		local cap_height = indicator_cap_icon.height > indicator_cap_text.height ? indicator_cap_icon.height : indicator_cap_text.height;
		// フレームのサイズと座標を計算
		frame_w = w + frame_margin_x * 2;
		frame_h = h + cap_height + space * 4;
		frame_x = - frame_w / 2 + offset_x;
		frame_y = - h / 2 + screen_offset_y - cap_height - space * 2;

		// カーソル作成
		{
			cursorLeft = Motion(layer, MOTION.FORE);
			cursorLeft.chara = "cursol";
			cursorLeft.motion = "stand";
			cursorRight = Motion(layer, MOTION.FORE);
			cursorRight.chara = "cursol";
			cursorRight.motion = "stand";
			cursorRight.flipX = true;
/*
			local indicator = indicatorList[index];
			cursorLeft.setCoord(
					indicator.left - cursor_w/2, 
					indicator.top + indicator.height/2
			);
			cursorRight.setCoord(
					indicator.right + cursor_w/2, 
					indicator.top + indicator.height/2
			);
*/		}

		// パッド入力
/*		inputHub = InputHub();
		input = inputHub.inputAt(0);
*/
		input = ::g_input;

		moveInterval = 0;
	}

	//------------------------------
	// 開く
	//------------------------------
	function open() 
	{
		layer.visible = true;

		// フレームを生成
		frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);
		frame.setAnimateFrame(FRAME_MENU_SETTING_ZOOM);

		// フレームを表示
		frame.open();

		// インジケーターを全て表示
		foreach (i, indicator in indicatorList) 
		{
			update_itemstate(i, itemStateList[i]);
		}
		// 見出しインジケーターの表示
		indicator_cap_icon.visible = true;
		indicator_cap_text.visible = true;

		// カーソルを表示
		{
			local indicator = indicatorList[index];
			cursorLeft.setCoord(
					indicator.left - cursor_w/2, 
					indicator.top + indicator.height/2
			);
			cursorRight.setCoord(
					indicator.right + cursor_w/2, 
					indicator.top + indicator.height/2
			);
			cursorLeft.visible = true;
			cursorRight.visible = true;
		}

		// ↑↓キーリピート 設定
		m_repeat_setter = input.createKeyRepeatSetter(KEY.UP | KEY.DOWN, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
	}

	//------------------------------
	// ポーリング（内部関数）
	//------------------------------
	function _poll_core()
	{
		local newIndex = index;

		// Bボタン押したらキャンセル
		if (input.keyPressed(KEY.B)){
			// SE再生
			::g_menu_sound.on_back();
			m_canceled = true;
			return true;
		}

		// Aボタン押したら決定
		if (input.keyPressed(KEY.A)) {
			if (1 == itemStateList[index]){
				// SE再生
				::g_menu_sound.on_enter();
			return true;
			}
			else {
				// SE再生
				::g_menu_sound.on_ng();
			}
		}

		// キー入力に合わせてインデックス更新
		local adding = 0;
		if (input.keyPressed(KEY.UP)) {
			adding = -1;
		}
		else
		if (input.keyPressed(KEY.DOWN)) {
			adding = 1;
		}
		if (0 != adding) {
			for (;;) {
				newIndex += adding;
				if (newIndex < 0) {
					newIndex = indicatorList.len() - 1;
				}
				else 
				if (newIndex > indicatorList.len() - 1) {
					newIndex = 0;
				}
				local indicator = indicatorList[newIndex];
				local itemstate = itemStateList[newIndex];
				if (0 != indicator.width && 0 != itemstate) {
					break;
				}
			}
		}

		moveInterval ++;

		// 更新があったらカーソル移動
		if (index != newIndex) {
			index = newIndex;
			local indicator = indicatorList[index];
			local frameCount = 10;
			if (moveInterval < frameCount) 
			{
				frameCount = 0;
			}
			moveInterval = 0;
			cursorLeft.animateCoord(
					indicator.left - cursor_w/2, 
					indicator.top + indicator.height/2, 
					frameCount, -2
			);
			cursorRight.animateCoord(
					indicator.right + cursor_w/2, 
					indicator.top + indicator.height/2, 
					frameCount, -2
			);
			// SE再生
			::g_menu_sound.on_move_cursor();
		}
		// 1フレーム休む
//		wait(0);

		return false;
	}

	//------------------------------
	// ポーリング（入力処理完了まで戻らない）
	//------------------------------
	function poll_wait()
	{
		local game_exit = false;
		
		m_canceled = false;
		while (false == _poll_core()) 
		{
			// 1フレーム休む
			wait(0);

			game_exit = session_wait_check();
			if (game_exit) break;

		}
		
		return game_exit;
	}

	//------------------------------
	// 閉じる
	//------------------------------
	function close()
	{
		if (!frame) return;

		// ↑↓キーリピート 解除
		m_repeat_setter = null;

		// カーソルを非表示
		cursorLeft.visible = false;
		cursorRight.visible = false;

		// インジケーターを全て非表示
		foreach (indicator in indicatorList) 
		{
			indicator.visible = false;
		}
		// 見出しインジケーターを非表示
		indicator_cap_icon.visible = false;
		indicator_cap_text.visible = false;
		// フレーム消去
		frame.close();

		frame = null;

		layer.visible = false;

		// 選択したインデックスを返す
//		return index;
	}

};




