//----------------------------------------------------------------------
// 選択リストメニュー
//----------------------------------------------------------------------

// このFrameクラスは基本的に派生クラスを作成することを前提にしている
// 
// またこのクラスは、選択アイテムとしてSelectListItemBaseの派生クラスの
// インスタンスで構成された配列を必要とする。
// 
// さらにオプションとしてSelectListCounterBaseの派生クラスのインスタンスを
// カウンター表示用のインジケータとして使用可能である。

//----------------------------------------------------------------------
// 選択アイテム(base)
//----------------------------------------------------------------------
class SelectListItemBase extends Rect
{
	name_font = null;

	indicator_name = null;

	name = null;
	selected = null;
	visibled = null;
	state    = null;

	constructor(_parentFrame, _name_font, _max_w = 0)
	{
		::Rect.constructor();

		name_font = _name_font;

		indicator_name = IndicatorFitMaxWidth(_parentFrame.layer, name_font, _max_w);

		name = "";
		selected = false;
		visibled = false;
		state    = MenuItemStatus.ENABLE;

		update();
		print(name);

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

		indicator_name.fontColor = w_color;
		indicator_name.visible   = w_visible;

		return (w_color_old != indicator_name.fontColor);
	}

	function setSelect(_b)
	{
		selected = _b;
		
		if (update())
			print(name);
	}
	function getSelect()
	{
		return selected;
	}

	function setVisible(_b)
	{
		visibled = _b;
		
		if (update())
			print(name);
	}
	function getVisible()
	{
		return visibled;
	}

	function setStatus(_state)
	{
		state = _state;
		
		if (update())
			print(name);
	}
	function getStatus()
	{
		return state;
	}
	function getWidth()
	{
		return w_width;
	}

	function print(_str)
	{
		name = _str;
		
//		update();
		
		indicator_name.print(name);
		
		w_width  = indicator_name.width;
		w_height = indicator_name.height;
		w_left   = indicator_name.left;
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
		
		indicator_name.left = w_left;
		
		w_right = indicator_name.right;
//		w_width = indicator_name.width;
	}

	function setRight(_x)
	{
		w_right = _x;
		
		indicator_name.right = w_right;
		
		w_left = indicator_name.left;
//		w_width = indicator_name.width;
	}

	function setTop(_y)
	{
		w_top    = _y;
		
		indicator_name.top = w_top;
		
		w_bottom = indicator_name.bottom;
//		w_height = indicator_name.height;
	}

	function setBottom(_y)
	{
		w_bottom  = _y;
		
		indicator_name.bottom = w_bottom;
		
		w_top = indicator_name.top;
//		w_height = indicator_name.height;
	}

};

//----------------------------------------------------------------------
// 選択リスト カウンターインジケータ(base)
//----------------------------------------------------------------------
class SelectListCounterBase extends Rect
{
	caption = null;
	indicator_caption = null;

	dispLeft = null;	// SelectListFrameが参照して表示位置を微調整してくれる

	visibled = null;

	constructor(_parentFrame) 
	{
		::Rect.constructor();

		dispLeft = false;

		caption = "";
		if (!indicator_caption) 
			indicator_caption = Indicator(_parentFrame.layer, _parentFrame.rsc.find(_parentFrame.multi_font_path));

		::SelectListCounterBase.print(caption,_parentFrame);

		visibled = false;
	}

	function update(_parentFrame)
	{
		local index = _parentFrame.index;

		indicator_caption.print(
				format("%s%02d / %02d", caption, index+1, _parentFrame.itemList.len())
		);

	}

	function print(_caption, _parentFrame)
	{
		caption = _caption;
		
		update(_parentFrame);
		
		w_width  = indicator_caption.width;
		w_height = indicator_caption.height;
		w_left   = indicator_caption.left;
		w_right  = w_left + w_width;
		w_top    = indicator_caption.top;
		w_bottom = w_top + w_height;
	}

	function setVisible(_b)
	{
		visibled = _b;
		
		indicator_caption.visible = visibled;
	}

	function getVisible()
	{
		return visibled;
	}

	function setCoord(_x, _y)
	{
		setLeft(_x);
		setTop(_y);
	}

	function setLeft(_x)
	{
		w_left = _x;
		
		indicator_caption.left = w_left;
		
		w_right = indicator_caption.right;
//		w_width = indicator_caption.width;
	}

	function setRight(_x)
	{
		w_right = _x;
		
		indicator_caption.right = w_right;
		
		w_left = indicator_caption.left;
//		w_width = indicator_caption.width;
	}

	function setTop(_y)
	{
		w_top    = _y;
		
		indicator_caption.top = w_top;
		
		w_bottom = indicator_caption.bottom;
//		w_height = indicator_caption.height;
	}

	function setBottom(_y)
	{
		w_bottom  = _y;
		
		indicator_caption.bottom = w_bottom;
		
		w_top = indicator_caption.top;
//		w_height = indicator_caption.height;
	}

};


//----------------------------------------------------------------------
// 選択リスト終端インジケーター
//----------------------------------------------------------------------
class TermIndicator extends Indicator
{

	constructor(_parentFrame, character) 
	{
		::Indicator.constructor(_parentFrame.layer, _parentFrame.rsc.find(_parentFrame.multi_font_path));

		print(character);

		visible = false;
	}

};

// 選択リストフレーム(base)
class SelectListFrame extends DlgMenuFrameBase
{

	itemList = null;
	line_top = null;	// itemListの表示中先頭index
	line_num = null;	// リスト表示数
	coordList = null;	// itemList用の表示位置リスト
	indicator_term_top = null;
	indicator_term_btm = null;
	indicator_counter = null;
	indicator_column = null;

	max_w = null;

	list_num_old = null;	// itemList増加確認用
	always_update = false;	// poll()で常に各update()を呼びたい場合はtrue
	m_list_centering = false;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_max_w=0) 
	{
		::DlgMenuFrameBase.constructor();

		max_w = _max_w;

		always_update = false;
	}

	//------------------------------
	// （継承クラスのオーバーライド）
	//------------------------------
	function get_current_item()
	{
		local item = null;

		if (itemList.len()) 
			item = itemList[index];

		return item;
	}

	function get_current_itemKey()
	{
		// ・・・nameでも返しとく？

		local name = null;

		if (itemList.len()) 
		{
			name = itemList[index].name;
			
		}

		return name;
	}

	function get_current_subitem_index()
	{
		return 0;
	}

	function get_subitem_index(_itemKey)
	{
		return 0;
	}

	function _is_item_enable(_index)
	{
		return (MenuItemStatus.ENABLE == itemList[_index].getStatus());
	}

	//------------------------------
	// 選択リスト終端インジケーターの表示更新
	// （line_topの更新を先に行っておくこと）
	//------------------------------
	function _update_termIndicator()
	{
		indicator_term_top.visible = true;
		indicator_term_btm.visible = true;
		
		if (line_top == 0) 
			indicator_term_top.visible = false;
		if (line_top + line_num >= itemList.len()) 
			indicator_term_btm.visible = false;
	}

	//------------------------------
	// itemstate変更（内部関数）
	//------------------------------
	function _update_itemstate(_index, itemstate, _visible=true) 
	{
		if (itemList.len()) 
		{
			itemList[_index].setVisible(_visible);
			itemList[_index].setStatus(itemstate);
		}
	}

	//------------------------------
	// 選択item更新
	//------------------------------
	function _update_select(indexOld, indexNew)
	{
		if (itemList.len()) 
		{
			itemList[indexOld].setSelect(false);
			itemList[indexNew].setSelect(true);
		}
	}

	//------------------------------
	// カウンタインジケーターの表示更新
	//------------------------------
	function _update_counter()
	{
		if (indicator_counter) 
		{
			indicator_counter.update(this);

			// 右詰の場合の位置補正も保険としてやっておく
			if (indicator_counter.dispLeft) 
				indicator_counter.setLeft( - frame_w / 2 );
			else 
				indicator_counter.setRight(  frame_w / 2 );
		}
	}

	//------------------------------
	// 表示ライン更新
	// （現在のindexを基にitemListを更新する）
	//------------------------------
	function _update_lines()
	{
//		local line_topOld = line_top;
		if (index < line_top) 
		{
			line_top = index;
		}
		else 
		if (index > line_top + line_num-1) 
		{
			line_top = index - (line_num-1);
		}
//		print(format("index : %d, line_num : %d, line_top : %d -> %d\n", index, line_num, line_topOld, line_top));
		
		local line = 0;
		foreach (i, item in itemList) 
		{
			if (i >= line_top && i < line_top + line_num) 
			{
				item.setVisible(true);
				item.setCoord(coordList[line].x, coordList[line].y);
				line ++;
			}
			else 
			{
				if (item.getVisible()) 
					item.setVisible(false);
			}
		}
		
	}

	//------------------------------
	// 派生クラス用ポーリング関数
	//------------------------------
	function _poll_inherited()
	{

		// （必要なら）派生クラスで実装してね

	}

	//------------------------------
	// itemListを生成する
	//------------------------------
	function _create_itemList()
	{
		if ( itemList) itemList.clear();
		if (!itemList) itemList = [];
		list_num_old = 0;

		// 派生クラスで実装してね

	}

	//------------------------------
	// カウンタインジケータを生成する
	//------------------------------
	function _create_counter()
	{
		if (indicator_counter) indicator_counter = null;

		// （必要なら）派生クラスで実装してね

	}

	function _create_column(_frame_w, _item, _y)
	{
		if (indicator_column) indicator_column = null;
	}


	//------------------------------
	// 初期化
	//------------------------------
	function init(_index, _param) 
	{
		param = _param;
//		layout = get_layout(param);
//		_init_index(_index_or_key);
		index = _index;

		line_num = 8;
		if ("line_num" in param) 
			line_num = param.line_num;

		if ("list_centering" in param) 
			m_list_centering = param["list_centering"];

		// itemList生成
		_create_itemList();

		// カウンタインジケータ生成
		_create_counter();

		// indexチェック
		if (index < 0) 
			index = 0;
		if (index > itemList.len()-1) 
			index = itemList.len()-1;
		
		// 指定されたindexから、表示先頭index(line_top)を決定する
		line_top = index;
		if (line_num <= itemList.len()) 
		{
			if (line_top + line_num > itemList.len()) 
			{
				line_top = itemList.len() - line_num;
			}
		}

		// itemインジケーターの最大サイズ
		local max_h = 0;
//		local max_w = 0;

		// line分のを作成
		coordList = [];
		for (local i=0; i<line_num; i++) 
		{
			// 表示座標テーブル作成
			local coord = Coord();
			// 表示座標テーブルリストに格納
			coordList.append(coord);
		}
		// itemインジケーターの最大サイズを測定
		foreach (i, item in itemList)
		{
			if (max_h < item.getHeight()) 
				max_h = item.getHeight();
			if (max_w < item.getWidth()) 
				max_w = item.getWidth();
		}

		// 選択リスト終端インジケーター
		indicator_term_top = TermIndicator(this, FONT_ASCII_LIST_TOP);
		indicator_term_btm = TermIndicator(this, FONT_ASCII_LIST_BTM);

		// インジケーターを全て表示するのに必要な領域を計算する
		local w = 0, h = 0;
			w  = max_w;	// item文字列の最大width
		if (indicator_counter) 
		{
			h += indicator_counter.getHeight() + space_y;
		}
			h += indicator_term_top.height + space_y;
		foreach (i, coord in coordList) 
		{
			h += max_h + space_y;
		}
			h += indicator_term_btm.height + space_y;

		// インジケーターの表示位置を決定
		local y = - h / 2 + screen_offset_y;
		if (indicator_counter) 
		{
			// センタリング（仮）
			indicator_counter.setCoord(- indicator_counter.getWidth() / 2, y);
			y += indicator_counter.getHeight() + space_y;
		}
			indicator_term_top.setCoord(- indicator_term_top.width / 2, y);
			y += indicator_term_top.height + space_y;
		foreach (i, coord in coordList) 
		{
			coord.x = - w / 2;
			coord.y = y;
			y += max_h + space_y;
		}
			indicator_term_btm.setCoord(- indicator_term_btm.width / 2, y);
			y += indicator_term_btm.height + space_y;

		// 見出しのインジケーター作成
		indicator_cap = Indicator(layer, rsc.find(multi_font_path));
		caption_h_base = - h / 2 + screen_offset_y - space_y * 2;
		// caption文字 変更
		update_caption( captionKey );

		if (w < indicator_cap.width)
			w = indicator_cap.width;
		if (indicator_counter) 
		{
			if (w < indicator_counter.getWidth())
				w = indicator_counter.getWidth();
		}

		// フレームのサイズと座標を計算
		frame_w = w + frame_margin_x * 2;
		frame_h = h + indicator_cap.height + space_y * 4;
		frame_x = - frame_w / 2;
		frame_y = - h / 2 + screen_offset_y - indicator_cap.height - space_y * 2;

		// カウンタインジケーターの表示位置を決定
		if (indicator_counter) 
		{
			if (indicator_counter.dispLeft) 
				indicator_counter.setLeft( - frame_w / 2 );
			else 
				indicator_counter.setRight(  frame_w / 2 );
		}

		// 選択item更新
		_update_select(index, index);

		// itemインジケーターをline_numだけ表示位置セット
		local line = 0;
		foreach (i, item in itemList) 
		{
			if (i >= line_top && i < line_top + line_num) 
			{
				if (m_list_centering)
					coordList[line].x = -item.getWidth()/2;
				item.setCoord(coordList[line].x, coordList[line].y);
				line ++;
			}
		}

		// カーソル作成
		{
			_create_cursor();

			if (itemList.len()) 
				_set_coord_cursor(itemList[index]);

		}

		if ( itemList.len() )
		{
			// セッションリストのバージョン位置、幅に合わせる
			_create_column
			(
				frame_w
				, itemList[0]
				, indicator_term_top.top	// indicator_counter.w_top
			);
		}
		else
		{
			// セッションリストがない状態では表示されないはず。
			// 空で表示されたとしても バージョン だけ書かれているのもおかしいので何も表示しない
		}
	}

	//------------------------------
	// open/close時の各種インジケータの表示/非表示（内部関数）
	//------------------------------
	function _visible_indicators(_b) 
	{
		if (_b) 
		{
			// caption文字 変更
			update_caption( captionKey );

			// 見出しインジケーターの表示
			indicator_cap.visible = true;

			// カウンタインジケーターの表示
			if (indicator_counter) 
				indicator_counter.setVisible(true);

			if (indicator_column) 
				indicator_column.setVisible(true);

			// itemインジケーターをline_numだけ表示
			local line = 0;
			foreach (i, item in itemList) 
			{
				if (i >= line_top && i < line_top + line_num) 
				{
					item.setVisible(true);
					line ++;
				}
			}

			// 選択リスト終端インジケーターの表示更新
			_update_termIndicator();

			// カーソルを表示
			_visible_cursor(true);

		}
		else 
		{
			// カーソルを非表示
			_visible_cursor(false);

			// 選択リスト終端インジケーターの表示更新
			indicator_term_top.visible = false;
			indicator_term_btm.visible = false;

			// カウンタインジケーターを非表示
			if (indicator_counter) 
				indicator_counter.setVisible(false);

			if (indicator_column) 
				indicator_column.setVisible(false);

			// インジケーターをline_numだけ非表示
			local line = 0;
			foreach (i, item in itemList) 
			{
				if (i >= line_top && i < line_top + line_num) 
				{
					item.setVisible(false);
					line ++;
				}
			}

			// 見出しインジケーターを非表示
			indicator_cap.visible = false;

		}
	}

	//------------------------------
	// indexを更新
	// （init()後にindexを外部から変更したい場合）
	//------------------------------
	function change_index(newIndex) 
	{
		if (!itemList) return;

		if (newIndex < 0) 
			newIndex = 0;
		if (newIndex > itemList.len()-1) 
			newIndex = itemList.len()-1;

		if (index != newIndex) 
		{
			// 選択item更新
			_update_select(index, newIndex);

			index = newIndex;

			// 表示line更新（line_topも更新）
			_update_lines();
			// 選択リスト終端インジケーターの表示更新
			_update_termIndicator();
			// カウンタインジケーターの表示更新
			_update_counter();

			// SE再生
//			::g_menu_sound.on_move_cursor();

			// カーソル移動
			if (itemList.len()) 
//				_animate_coord_cursor(itemList[index]);
				_set_coord_cursor(itemList[index]);

			// openしてない
			if (!frame) 
			{
				_visible_indicators(false);
			}

		}

	}

	//------------------------------
	// 開く
	//------------------------------
	function open() 
	{
		layer.visible = true;

		// 会話フレームを生成
		frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);
		frame.setAnimateFrame(FRAME_MENU_SELECTLIST_ZOOM);

		// 会話フレームを表示
		frame.open();

		_visible_indicators(true);

		// ↑↓キーリピート 設定
		_push_key_repeat(KEY.UP | KEY.DOWN);

	}

	//------------------------------
	// 閉じる
	//------------------------------
	function close()
	{
		if (!frame) return;

		// ↑↓キーリピート 解除
		_pop_key_repeat();

		_visible_indicators(false);

		// フレーム消去
		frame.close();

		frame = null;

		layer.visible = false;

		// 選択したインデックスを返す
//		return index;
	}

	//------------------------------
	// ポーリング
	//------------------------------
	function poll()
	{
		local changed = MenuFramePollResult.NONE;
		local newIndex = index;
		local paged = false;

		// 派生クラス用polling
		_poll_inherited();

		// Aボタン押したら決定
		if (input.keyPressed(KEY.A)) {
			if (_is_item_enable(index)) {
//				// SE再生
//				::g_menu_sound.on_enter();

				return MenuFramePollResult.DECIDE;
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
/*		else
		if (input.keyPressed(KEY.L)) {
			adding = - line_num;
			paged = true;
		}
		else
		if (input.keyPressed(KEY.R)) {
			adding = line_num;
			paged = true;
		}
*/		if (0 != adding) {
			for (;;) {
				newIndex += adding;
				if (newIndex < 0) {
					if (paged) 
						newIndex = 0;
					else 
						newIndex = itemList.len() - 1;
				}
				else 
				if (newIndex > itemList.len() - 1) {
					if (paged) 
						newIndex = itemList.len() - 1;
					else 
						newIndex = 0;
				}
				local item = itemList[newIndex];
				if (0 != item.getWidth() 
				 && MenuItemStatus.DISABLE != item.getStatus()) {
					break;
				}
			}
		}

		// カーソル用ポーリング
		_poll_cursor();

		// 更新があったらカーソル移動
		if (index != newIndex) {
			changed = MenuFramePollResult.INDEX_CHANGED;
			// 選択item更新
			_update_select(index, newIndex);
			index = newIndex;
			// 表示line更新（line_topも更新）
			_update_lines();
			// 選択リスト終端インジケーターの表示更新
			_update_termIndicator();
			// カウンタインジケーターの表示更新
			_update_counter();

			// SE再生
			::g_menu_sound.on_move_cursor();

			// カーソル移動
			if (itemList.len()) 
				_animate_coord_cursor(itemList[index]);
		}
		// （更新が無い場合でもitemListが増加しているかもしれないので）
		else 
		if (always_update || (list_num_old != itemList.len())) 
		{
			// 表示line更新（line_topも更新）
			_update_lines();
			// 選択リスト終端インジケーターの表示更新
			_update_termIndicator();
			// カウンタインジケーターの表示更新
			_update_counter();
		}
		// 1フレーム休む
//		wait(0);

		list_num_old = itemList.len();

		return changed;
	}

};




