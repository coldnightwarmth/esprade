
//----------------------------------------------------------------------------
// 選択リスト タイプ表示インジケータ(base)
//----------------------------------------------------------------------------
class SelectListTypeBase extends Rect
{
	index				= null;
	layer				= null;
	font				= null;
	itemList			= null;

	caption				= null;
	indicator_caption	= null;

	dispLeft			= null;	// SelectListFrameが参照して表示位置を微調整してくれる

	visibled			= null;

	str_width			= null;
	str_height			= null;

	constructor(_layer, _font, _itemList, _dispLeft=true) 
	{
		::Rect.constructor();

		layer		= _layer;
		font		= _font;
		itemList	= _itemList;

		dispLeft	= _dispLeft;

		caption		= "";
		indicator_caption = Indicator(layer, font);

		//横に表示する項目の最大サイズを求める
		local w = 0;
		local h = 0;
		foreach (item in itemList) 
		{
			if( w < item.getWidth() )
			{
				w = item.getWidth()
			}
			if( h < item.getHeight() )
			{
				h = item.getHeight()
			}
		}

		str_width  = w;
		str_height = h;

		print("");

		visibled = false;
	}

	function update()
	{
		index = 0;
		foreach (i, item in itemList) 
		{
			if (item.getSelect()) 
			{
				index = i;
				break;
			}
		}
		
		indicator_caption.print(format("%s%s", caption, itemList[index].type_name));
		
	}

	function print(_caption)
	{
		caption = _caption;
		
		update();
		
		w_width  = indicator_caption.width;
		w_height = indicator_caption.height;
		w_left   = indicator_caption.left;
		w_top    = indicator_caption.top;

		w_right  = w_left + w_width;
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
		
		w_right = indicator_caption.right + str_width;
//		w_width = indicator_caption.width;
	}

	function setRight(_x)
	{
		w_right = _x - str_width;
		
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

//----------------------------------------------------------------------------
//
//
//	上下と左右の両項目で選択、表示するリスト
//
//
//----------------------------------------------------------------------------
class DoubleSelectListFrame
{
	rsc						= null;
	layer					= null;
	frame					= null;
	indicator_cap			= null;	// 見出し
	cursorLeft				= null;
	cursorRight				= null;
/*	inputHub				= null;*/
	input					= null;

	//更新関数ポインタ
	item1stUpdateFuncP		= null;
	item2ndUpdateFuncP		= null;
	//終了関数ポインタ
	item1stCloseFuncP		= null;
	item2ndCloseeFuncP		= null;

	itemList1st				= null;
	itemList2nd				= null;
	typeList				= null;
	line_top1st				= null;	// itemList1stの表示中先頭index
	line_num1st				= null;	// リスト表示数
	line_top2nd				= null;	// itemList2ndの表示中先頭index
	line_num2nd				= null;	// リスト表示数の幅に収まる現在ページでのリスト項目数

	indicator_term_top		= null;	// Indicator.TermIndicator
	indicator_term_btm		= null;	// Indicator.TermIndicator
	indicator_term_left		= null;	// Indicator.TermIndicator
	indicator_term_right	= null;	// Indicator.TermIndicator

	indicator_counter		= null;	// SelectListCounterBase
	indicator_type			= null;	// SelectListTypeBase

	list_pos1st				= null;	// 各リスト単位の表示位置
	list_pos2nd				= null;
	list_size1st			= null;	// 各リスト単位の表示幅
	list_size2nd			= null;
	max_w					= null;
	space					= null;

	cursor_w				= null;

	icon_w					= null;
	icon_h					= null;

	//登録したフォントデータのサイズが取得できるならば設定不要
	font_w					= null;
	font_h					= null;

	caption_h_base			= null;

	frame_w					= null;
	frame_h					= null;
	frame_x					= null;
	frame_y					= null;

	moveInterval			= null;

	index					= null;	// （itemList1stのindex）	// インスタンス生成元も参照
	ipage					= null;
	itype					= null;
	max_page				= null;


	multi_font_path    = null;
	icon_code_path     = null;

	m_repeat_setter = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor( _max_w=0, _font_w=32, _font_h=32,_icon_w=0, _icon_h=0) 
	{
		// 必要なリソースをロード
		multi_font_path    = conv_path(MENU_MULTI_FONT_PATH);
		icon_code_path     = conv_path(CONFIG_FONT_ICON_CODE_PATH);
		rsc = Resource();
		rsc.load
		(
			multi_font_path, 
			icon_code_path, 
		);
		while (rsc.loading)
		{
			wait(0);
		}

		// レイヤを作成
		layer = ScaledLayer();
		layer.smoothing = true; // レイヤスムージング
		layer.visible = false;
		::register_dialog_motion_to_layer(layer); // レイヤに標準ダイアログモーションリソースを登録

		max_w	= _max_w;
		font_w	= _font_w;
		font_h	= _font_h;
		icon_w	= _icon_w;
		icon_h	= _icon_h;

		m_repeat_setter = null;
	}

	//------------------------------
	// caption変更
	//------------------------------
	function update_caption(_caption) 
	{
		if (indicator_cap) 
		{
			// 文字列表示
			if( _caption != "" )
			{
				indicator_cap.print(_caption);
			}

			// 見出しの表示位置を決定
			indicator_cap.setCoord
			(
				- indicator_cap.width / 2,
				- indicator_cap.height + caption_h_base
			);
		}
	}
	
	//------------------------------
	// 選択リスト終端インジケーターの表示更新
	// （line_topの更新を先に行っておくこと）
	//------------------------------
	function update_termIndicator()
	{
		indicator_term_top.visible		= true;
		indicator_term_btm.visible		= true;
		indicator_term_left.visible		= true;
		indicator_term_right.visible	= true;

		if (line_top1st == 0)
		{
			indicator_term_top.visible = false;
		}
		if (line_top1st + line_num1st >= itemList1st.len())
		{
			indicator_term_btm.visible = false;
		}

		if (ipage == 0)
		{
			indicator_term_left.visible = false;
		}
		if (ipage >= max_page)
		{
			indicator_term_right.visible = false;
		}
	}
	
	//------------------------------
	// itemList更新
	//------------------------------
	function update_itemList(indexOld, indexNew, pageOld, pageNew, typeOld, typeNew)
	{
		itemList1st[indexOld].setSelect(false);
		itemList1st[indexNew].setSelect(true);

		if( typeList != null )
		{
			typeList[typeOld].setSelect(false);
			typeList[typeNew].setSelect(true);
		}
	}


	//------------------------------
	// インジケーター更新
	// （現在のindexを基にitemListを更新する）
	//------------------------------
	function update_indicatorList()
	{
		if (index < line_top1st) 
		{
			line_top1st = index;
		}
		else 
		if (index > line_top1st + (line_num1st-1)) 
		{
			line_top1st = index - (line_num1st-1);
		}

		//アイテムリスト表示更新
		if( item1stUpdateFuncP )
		{
			item1stUpdateFuncP();
		}
		if( item2ndUpdateFuncP )
		{
			item2ndUpdateFuncP();
		}

		//１アイテムごとの幅を加算して
		//ページ先頭に該当するindexと、表示行数を求める
		line_top2nd	= 0;
		line_num2nd	= 0;
		max_page	= 0;

		local	h		= 0;
		local	line	= 0;
		foreach( i, list in itemList2nd )
		{
			h += list.getHeight();

			if( h > list_size2nd.y )
			{
				max_page++;
				if( (ipage+0) == max_page )
				{
					line_top2nd = i;
				}
				if( (ipage+1) == max_page )
				{
					line_num2nd = line;
//					break;
				}
				h = list.getHeight();
				line = 0;
			}
			line++;
		}
		if( line_num2nd == 0 )
		{
			line_num2nd = line;
		}

		//ページ数表示のために選択状態にしておく
		if( itemList2nd.len() != 0 )
		{
			if( itemList2nd[line_top2nd] != null )
			{
				itemList2nd[line_top2nd].setSelect(true);
			}
		}

		//１ｓｔリストの表示位置更新
		local h = 0;
		foreach (i, item in itemList1st) 
		{
			if
			(
				(i >= line_top1st)
			&&	(i < (line_top1st + line_num1st))
			)
			{
				item.setCoord
				(
					list_pos1st.x,
					list_pos1st.y + h
				);
				h += item.getHeight() + space;

				item.setVisible(true);
			}
			else 
			{
				item.setVisible(false);
			}
		}

		//２ｎｄリストの表示位置更新
		h = 0;
		foreach (i, item in itemList2nd) 
		{
			if
			(
				(i >= line_top2nd)
			&&	(i < (line_top2nd + line_num2nd))
			)
			{
				item.setCoord
				(
					list_pos2nd.x,
					list_pos2nd.y + h
				);
				h += item.getHeight() + space;

				item.setVisible(true);
			}
			else 
			{
				item.setVisible(false);
			}
		}
	}

	//------------------------------
	// 初期化
	//------------------------------
	function init(_index, _ipage, caption, _line_num, _counter = null, _type = null) 
	{
		index				= _index;
		ipage				= _ipage;

//		itemList1st			= _itemList1st;
//		itemList2nd			= _itemList2nd;
		line_num1st			= _line_num;

		indicator_counter	= _counter;
		indicator_type		= _type;
//print(format("indicator_type %s\n",indicator_type.caption));
/*		if ( typeList != null )
		{
			foreach (type_code in typeList) 
			{
				print(format("type_name %s\n",type_code.type_name));
			}
		}
*/
		// index範囲チェック
		if (index < 0)
		{
			index = 0;
		}
		if (index > itemList1st.len()-1)
		{
			index = itemList1st.len()-1;
			if( index < 0 )
			{
				index = 0;
			}
		}

		// 指定されたindexから、表示先頭index(line_top1st)を決定する
		if( index >= line_num1st )
		{
			line_top1st = index;
		}
		else
		{
			line_top1st = 0;
		}
		if (line_num1st <= itemList1st.len())
		{
			if (line_top1st + line_num1st > itemList1st.len())
			{
				line_top1st = itemList1st.len() - line_num1st;
			}
		}

		line_top2nd = 0;
		line_num2nd = (line_num1st / 2);


		// 各表示位置の画面中央からのオフセット(y)
		local screen_offset_y = - 150 / 2;
		// フレーム内の余白(x)
		local frame_margin_x = 48;

		// カーソルのサイズ(w)
		cursor_w = 64 + 12;

		// 行間ドット
		space = 10;


		// itemインジケーターの最大サイズ
		local max_h1st = 0;
		local max_h2nd = 0;
		local max_w1st = 0;
		local max_w2nd = 0;

		// １ｓｔitemインジケーターの最大サイズを測定
		foreach (i, item in itemList1st)
		{
			if (max_h1st < item.getHeight())
			{
				max_h1st = item.getHeight();
			}
			if (max_w1st < item.getWidth())
			{
				max_w1st = item.getWidth();
			}
		}

		//１ｓｔitemインジケーターは常に８文字＋アイコンサイズ分の幅を確保する
		{
			max_w1st = (font_w * 8) + icon_w;
		}
		list_size1st = Coord();
		list_size1st.x = max_w1st;
		list_size1st.y = ((max_h1st + space) * line_num1st);


		// ２ｎｄitemインジケーターの最大サイズを測定
		foreach (i, item in itemList2nd)
		{
			if (max_h2nd < item.getHeight())
			{
				max_h2nd = item.getHeight();
			}
			if (max_w2nd < item.getWidth())
			{
				max_w2nd = item.getWidth();
			}
		}

		//２ｎｄitemインジケーターは常に１７文字分の幅を確保する
		{
			max_w2nd = font_w * 17;
		}
		list_size2nd = Coord();
		list_size2nd.x = max_w2nd;
		list_size2nd.y = list_size1st.y;	//今回は1stと同じ縦幅

		indicator_counter.listsize_h = list_size2nd.y;

		// 選択リスト終端インジケーター
		indicator_term_top		= TermIndicator(this, FONT_ASCII_LIST_TOP);
		indicator_term_btm		= TermIndicator(this, FONT_ASCII_LIST_BTM);
		indicator_term_left		= TermIndicator(this, FONT_ASCII_BACK);
		indicator_term_right	= TermIndicator(this, FONT_ASCII_FORWARD);


		// インジケーターを全て表示するのに必要な領域を計算する
		local h = 0;

		// 見出しのインジケーター作成
		indicator_cap = Indicator(layer, rsc.find(multi_font_path));
		indicator_cap.print(caption);

		h += indicator_cap.height;

		//カウンタとタイプは同じ行に表示する
		{
			local h0 = 0;
			local h1 = 0;

			if (indicator_counter) 
			{
				h0 = indicator_counter.getHeight() + space;
			}
			if (indicator_type)
			{
				h1 = indicator_type.getHeight() + space;
			}

			if( h0 < h1 )
			{
				h0 = h1;
			}
			h += h0;
		}

			h += indicator_term_top.height + space;
			h += list_size1st.y;
			h += indicator_term_btm.height + space;


		// インジケーターの表示位置を決定
		local y = - (h / 2) + screen_offset_y;

		caption_h_base = y - (space * 2);
		// 見出しの表示位置を決定
		indicator_cap.setCoord
		(
			- indicator_cap.width / 2,
			caption_h_base
		);

		y += indicator_cap.height;

		{
			local y0 = 0;
			local y1 = 0;

			//オプションカウンター表示
			if (indicator_counter) 
			{
				// センタリング（仮）
				indicator_counter.setCoord
				(
					- indicator_counter.getWidth() / 2,
					y
				);
				y0 = indicator_counter.getHeight() + space;
			}
			//オプションタイプ表示
			if (indicator_type)
			{
				// センタリング（仮）
				indicator_type.setCoord
				(
					- indicator_type.getWidth() / 2,
					y
				);
				y1 = indicator_type.getHeight() + space;
			}

			if( y0 < y1 )
			{
				y0 = y1;
			}
			y += y0;
		}


		//全体の幅
		{
			if( max_w < (max_w1st + max_w2nd) )
			{
				max_w = max_w1st + max_w2nd;
			}

			if (max_w < indicator_cap.width)
			{
				max_w = indicator_cap.width;
			}

			{
				local w0 = 0;

				if (indicator_counter) 
				{
					w0 += indicator_counter.getWidth();
				}
				if (indicator_type)
				{
					w0 += indicator_type.getWidth();
				}

				if (max_w < w0)
				{
					max_w = w0;
				}
			}
		}


		//インジケータートップ
		{
			indicator_term_top.setCoord
			(
				- (max_w / 2) + (max_w1st / 2),
				y
			);
			y += indicator_term_top.height + space;
		}

		local list_topy = y;

		//リスト１ｓｔ
		{
			list_pos1st = Coord();
			list_pos1st.x = (- max_w / 2) + icon_w;
			list_pos1st.y = y;

			y += (max_h1st + space) * line_num1st;
		}

		//インジケーターボトム
		{
			indicator_term_btm.setCoord
			(
				- (max_w / 2) + (max_w1st / 2),
				y
			);
			y += indicator_term_btm.height + space;
		}



		//インジケーター左端
		local x = - (max_w / 2);

		x += max_w1st;

		{
			indicator_term_left.setCoord
			(
				x,
				list_topy + (list_size1st.y / 2)
			);
			x += indicator_term_left.width;
		}

		//リスト２ｎｄ
		{
			list_pos2nd = Coord();
			list_pos2nd.x = x;
			list_pos2nd.y = list_topy;

			x += max_w2nd;
		}

		//インジケーター右端
		{
			local xx = x;
			xx = x + (x / 2) + 64;		// XXX D5時で目合わせ調整
			indicator_term_right.setCoord
			(
				xx,
				list_topy + (list_size1st.y / 2)
			);
			x += indicator_term_right.width;
		}


		// フレームのサイズと座標を計算
		frame_w = max_w + (frame_margin_x * 2);
		frame_h = h + (space * 4);
		frame_x = - (frame_w / 2);
		frame_y = - (h / 2) + screen_offset_y - (space * 2);

print(format("framw_w %d frame_h %d frame_x %d frame_y %d\n",frame_w,frame_h,frame_x,frame_y));

		// カウンタインジケーターの表示位置を決定
		{
			if (indicator_counter) 
			{
				indicator_counter.update(this);

				if (indicator_counter.dispLeft)
				{
					if (indicator_type)
					{
						indicator_type.update();

						//左左
						if (indicator_type.dispLeft)
						{
							indicator_counter.setLeft( - frame_w / 2 + frame_margin_x );
							indicator_type.setLeft( - frame_w / 2 + indicator_counter.getWidth() );
						}
						//左右
						else
						{
							indicator_counter.setLeft( - frame_w / 2 + frame_margin_x );
							indicator_type.setRight(  frame_w / 2 - frame_margin_x );
						}
					}
					else
					{
						//左
						indicator_counter.setLeft( - frame_w / 2 + frame_margin_x );
					}
				}
				else
				{
					if (indicator_type)
					{
						indicator_type.update();
						//右左
						if (indicator_type.dispLeft)
						{
							indicator_counter.setRight(  frame_w / 2 - frame_margin_x );
							indicator_type.setLeft( - frame_w / 2 + frame_margin_x );
						}
						//右右
						else
						{
							indicator_counter.setRight(  frame_w / 2 - indicator_type.getWidth() );
							indicator_type.setRight( frame_w / 2 - frame_margin_x );
						}
					}
					else
					{
						//右
						indicator_counter.setRight(  frame_w / 2 - frame_margin_x );
					}
				}
			}
			else
			if (indicator_type)
			{
				indicator_type.update();
				if (indicator_type.dispLeft)
				{
					//左
					indicator_type.setLeft( - frame_w / 2 + frame_margin_x );
				}
				else
				{
					//右
					indicator_type.setRight(  frame_w / 2 - frame_margin_x );
				}
			}
		}

		// itemList更新
//		update_itemList(index, index, ipage, ipage, itype, itype);
		update_itemList(0, index, ipage, ipage, itype, itype);

		//１ｓｔリストの表示位置更新
		local h = 0;
		foreach (i, item in itemList1st) 
		{
			if
			(
				(i >= line_top1st)
			&&	(i < (line_top1st + line_num1st))
			)
			{
				item.setCoord
				(
					list_pos1st.x,
					list_pos1st.y + h
				);
				h += item.getHeight() + space;
			}
		}

		//２ｎｄリストの表示位置更新
		h = 0;
		foreach (i, item in itemList2nd) 
		{
			if
			(
				(i >= line_top2nd)
			&&	(i < (line_top2nd + line_num2nd))
			)
			{
				item.setCoord
				(
					list_pos2nd.x,
					list_pos2nd.y + h
				);
				h += item.getHeight() + space;
			}
		}

		// カーソル作成
		{
			cursorLeft			= Motion(layer, MOTION.FORE);
			cursorLeft.chara	= "cursol";
			cursorLeft.motion	= "stand";

			cursorRight			= Motion(layer, MOTION.FORE);
			cursorRight.chara	= "cursol";
			cursorRight.motion	= "stand";
			cursorRight.flipX	= true;

			if (itemList1st.len()) 
			{
				local indicator = itemList1st[index];

				cursorLeft.setCoord
				(
					indicator.getLeft() - (cursor_w / 2) - icon_w, 
					indicator.getTop() + (indicator.getHeight() / 2)
				);
				cursorRight.setCoord
				(
					indicator.getRight() + (cursor_w / 2), 
					indicator.getTop() + (indicator.getHeight() / 2)
				);
			}
		}

		// パッド入力
/*
		inputHub = InputHub();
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

		// 会話フレームを生成
		frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);

		// 会話フレームを表示
		frame.open();

		// 見出しインジケーターの表示
		indicator_cap.visible = true;

		// インジケーター更新（line_topも更新）
		update_indicatorList();
		// 選択リスト終端インジケーターの表示更新
		update_termIndicator();

		// カウンタインジケーターの表示
		if (indicator_counter)
		{
			indicator_counter.update(this);
			indicator_counter.setVisible(true);
		}
		if (indicator_type)
		{
			indicator_type.update();
			indicator_type.setVisible(true);
		}

		// カーソルを表示
		cursorLeft.visible = true;
		cursorRight.visible = true;

		// ↑↓←→キーリピート 設定
        m_repeat_setter = input.createKeyRepeatSetter(KEY.DIRECTION, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT);
	}

	//------------------------------
	// ポーリング
	//------------------------------
	function poll()
	{
		local changed	= false;
		local newIndex	= index;
		local newPage	= ipage;
		local newType	= itype;
/*
		// Aボタン押したら決定
		if (input.keyPressed(KEY.A))
		{
			return true;
		}
*/
		// キー入力に合わせてインデックス更新
		local adding = 0;
		local paging = 0;
		local typing = 0;
		if (input.keyPressed(KEY.UP))
		{
			adding = -1;
		}
		else
		if (input.keyPressed(KEY.DOWN))
		{
			adding = 1;
		}
		//２ｎｄリストが登録されている場合のみ反応
		else
		if (input.keyPressed(KEY.LEFT))
		{
			if
			(
				( itemList2nd.len() != 0 )
			&&	( line_num2nd != 0 )
			)
			{
				paging = -1;
			}
		}
		else
		if (input.keyPressed(KEY.RIGHT))
		{
			if
			(
				( itemList2nd.len() != 0 )
			&&	( line_num2nd != 0 )
			)
			{
				paging =  1;
			}
		}
		//タイプリストが登録されている場合のみ反応
		else
		if (input.keyPressed(KEY.A))
		{
			if( typeList != null )
			{
				typing = 1;
			}
		}

		if (0 != adding)
		{
			newPage = 0;
			for (;;)
			{
				newIndex += adding;
				if (newIndex < 0)
				{
					newIndex = itemList1st.len() - 1;
				}
				else 
				if (newIndex > itemList1st.len() - 1)
				{
					newIndex = 0;
				}

				if (1)
				{
					break;
				}
			}
		}

		if (0 != paging)
		{
			for (;;)
			{
				newPage += paging;
				if (newPage < 0)
				{
					newPage = 0;
				}
				else 
				if (newPage > max_page )
				{
					newPage = max_page;
				}

				if (1)
				{
					break;
				}
			}
		}

		if (0 != typing)
		{
			newPage = 0;
			for (;;)
			{
				newType += typing;
				if (newType < 0)
				{
					newType = typeList.len() - 1;
				}
				else 
				if (newType > typeList.len() - 1 )
				{
					newType = 0;
				}

				if (1)
				{
					break;
				}
			}
		}


		moveInterval++;

		// SE再生
		if (index != newIndex) {
			::g_menu_sound.on_move_cursor();
		}
		else 
		if (itype != newType) {
			::g_menu_sound.on_enter();
		}
		else 
		if (ipage != newPage) {
			if (ipage < newPage) 
				::g_menu_sound.on_value_inc();
			else 
				::g_menu_sound.on_value_dec();
		}

		// 更新があったらカーソル移動
		if
		(
			(index != newIndex)
		||	(ipage != newPage)
		||	(itype != newType)
		)
		{
			changed = true;
			// itemList更新
			update_itemList(index, newIndex, ipage, newPage, itype, newType);
			index = newIndex;
			ipage = newPage;
			itype = newType;
//print(format("index %d ipage %d itype %d\n",index,ipage,itype));
			// インジケーター更新（line_topも更新）
			update_indicatorList();
			// 選択リスト終端インジケーターの表示更新
			update_termIndicator();
			// カウンタインジケーターの表示更新
			if (indicator_counter)
			{
				indicator_counter.update(this);
			}
			if (indicator_type)
			{
				indicator_type.update();
//print(format("indicator_type %s%s\n", indicator_type.caption, indicator_type.itemList[indicator_type.index].type_name));
			}

			// カーソル移動
			local frameCount = 10;
			if (moveInterval < frameCount) 
			{
				frameCount = 0;
			}
			moveInterval = 0;
			if (itemList1st.len())
			{
				local indicator = itemList1st[index];

				cursorLeft.animateCoord
				(
					indicator.getLeft() - (cursor_w / 2) - icon_w, 
					indicator.getTop() + (indicator.getHeight() / 2)
					frameCount, -2
				);
				cursorRight.animateCoord
				(
					indicator.getRight() + (cursor_w /2),
					indicator.getTop() + (indicator.getHeight() / 2)
					frameCount, -2
				);
			}
		}

		// 1フレーム休む
//		wait(0);

		return changed;
	}

	//------------------------------
	// 閉じる
	//------------------------------
	function close()
	{
		if (!frame)
		{
			return;
		}

		// ↑↓キーリピート 解除
		m_repeat_setter = null;

		// カーソルを非表示
		cursorLeft.visible	= false;
		cursorRight.visible	= false;

		// 選択リスト終端インジケーターの表示更新
		indicator_term_top.visible		= false;
		indicator_term_btm.visible		= false;
		indicator_term_left.visible		= false;
		indicator_term_right.visible	= false;

		// カウンタインジケーターを非表示
		if (indicator_counter)
		{
			indicator_counter.setVisible(false);
		}
		if (indicator_type)
		{
			indicator_type.setVisible(false);
		}

		// インジケーターをline_num1stだけ非表示
		foreach (i, item in itemList1st) 
		{
			if
			(
				(i >= line_top1st)
			&&	(i < (line_top1st + line_num1st))
			)
			{
				item.setVisible(false);
			}
		}

		foreach (i, item in itemList2nd) 
		{
			if
			(
				(i >= line_top2nd)
			&&	(i < (line_top2nd + line_num2nd))
			)
			{
				item.setVisible(false);
			}
		}
/*
		// 決定したインジケーターのみ点滅表示
		for (local i = 0; i < 2; i++)
		{
			itemList1st[index].setVisible(true);
			wait(0);
			itemList1st[index].setVisible(false);
			wait(0);
		}
*/
		// 見出しインジケーターを非表示
		indicator_cap.visible = false;

		if( item1stCloseFuncP )
		{
			item1stCloseFuncP();
		}
		if( item2ndCloseeFuncP )
		{
			item2ndCloseeFuncP();
		}

		// フレーム消去
		frame.close();

		frame = null;

		layer.visible = false;

		// 選択したインデックスを返す
//		return index;
	}

};

//----------------------------------------------------------------------
// コマンドリスト
//----------------------------------------------------------------------
class SelectListItemChar extends SelectListItemBase
{
	chara_name	= null;
	chara_id	= null;

	important	= null;

	constructor(_parentFrame, _name_font)
	{
		::SelectListItemBase.constructor(_parentFrame, _name_font);

	}

};
class SelectListItemType extends SelectListItemBase
{
	type_name	= null;

	constructor(_parentFrame, _name_font)
	{
		::SelectListItemBase.constructor(_parentFrame, _name_font);

	}

};

class SelectListCounter extends SelectListCounterBase
{
	listsize_h	= null;

	itemList = null;

	constructor(_parentFrame, _itemList, _dispLeft=true, _listsize_h=0)
	{
		listsize_h = _listsize_h;
		itemList = _itemList;

		::SelectListCounterBase.constructor(_parentFrame);

		dispLeft = _dispLeft;

	}

	// override
	function update(_parentFrame)
	{
		local	page	= 0;
		local	total	= 0;

		if (_parentFrame.ipage != null) 
			page = _parentFrame.ipage;
		if (_parentFrame.max_page != null) 
			total = _parentFrame.max_page;

		total += 1;
		page  += 1;
/*
		local index = _parentFrame.index;

		//ページ数表示のために、１アイテムごとの幅を加算して
		//indexに該当するページと全体のページ数を求める
		local	page	= 0;
		local	total	= 0;
		local	h		= 0;

		if( itemList.len() != 0 )
		{
			foreach( i, list in itemList )
			{
				h += list.getHeight();

				if( h > listsize_h )
				{
					total++;
					h = list.getHeight();
				}

				if( i == index )
				{
					page = total;
				}
			}
			//リストが１つでもある時は１オリジンで表示する
			total += 1;
			page  += 1;
		}
*/
		indicator_caption.print(format("%s%01d / %01d", caption, page, total));
	}
};

class SelectListType extends SelectListTypeBase
{
	constructor(_layer, _font, _itemList, _dispLeft=true)
	{
		::SelectListTypeBase.constructor(_layer, _font, _itemList, _dispLeft);
		
	}
};

//DoubleSelectListFrameを使用した、フレーム枠ごとの独自更新処理
class DoubleListCommand extends DoubleSelectListFrame
{
	charList	= null;
	icon		= null;
//	motion		= null;
	param		= null;

	langTag		= null;
	regionTag	= null;

	//---------------------------------
	//初期化
	//---------------------------------
	constructor( _max_w, _font_w, _font_h, chara_id, _ipage, _itype, _line, _charList, _typeList=null, _icon_w=0, _icon_h=0, _icon_motion=null, _param=null )
	{
		::DoubleSelectListFrame.constructor(_max_w,_font_w,_font_h,_icon_w,_icon_h);

		charList			= _charList;
		line_num1st			= _line;
		line_top1st			= 0;
		param				= _param;

		langTag = ::sys_get_language_tag();
		regionTag = conv_basic_game_region(
//				::g_systemdata.get_data_setting_etc__game_regionTag()
//				get_last_init_emulator_country()
				get_last_request_re_init_emulator_regionTag()
		);

		if( _typeList != null )
		{
			itype = _itype;

			typeList = [];

			foreach ( type_code in _typeList) 
			{
				local item = SelectListItemType(this, rsc.find(multi_font_path));

				item.type_name = type_code.name[langTag];
				if( item.type_name != "" )
				{
					item.print(item.type_name);
				}
//print(format("type_name %s %d %d\n",item.type_name,item.getWidth(),item.getHeight()));
				// 登録
				typeList.append(item);
			}
		}

		if( _icon_motion != null )
		{
			//レイヤに顔アイコンモーションを追加する
			layer.registerMotionResource(rsc.find(_icon_motion));
		}

		//リスト作成、初期化
		init_list1st();

		//リストの中からchara_idに該当するindex番号を求める
		index = chara_id2index(chara_id,index);

		init_list2nd();

		//index変更( update_indicatorList() )時に動作する更新関数
		{
			item1stUpdateFuncP	= update_list1st;
			item2ndUpdateFuncP	= update_list2nd;
			item1stCloseFuncP	= close_list1st;
			item2ndCloseeFuncP	= close_list2nd;
		}

		//カウンタ表示
		local itemcounter = null;
		{
			itemcounter = SelectListCounter(this, itemList2nd, false);
			local form = null;
			if( param )
			{
				form = param.list_counter.text_form_counter;
			}
			itemcounter.print(form, this);
		}

		//タイプ表示
		local itemtype = null;
		{
			itemtype = SelectListType(layer, rsc.find(multi_font_path), typeList, true);
//print(format("%d %d\n",itemtype.str_width,itemtype.str_height));
			local form = null;
			if( param )
			{
				form = param.list_counter.text_form_type[langTag];
			}
			itemtype.print(form);
		}

		local caption = null;
		if( param )
		{
			caption = param.caption;
		}
		::DoubleSelectListFrame.init(index, _ipage, caption, _line, itemcounter, itemtype);
	}

	//---------------------------------
	//リストの中からchara_idに該当するindex番号を求める
	//---------------------------------
	function chara_id2index(chara_id, index)
	{
		if( chara_id == null )
		{
			return index;
		}

printf("chara_id %x ",chara_id);

		foreach( i, item in itemList1st )
		{
			foreach( tgt in item.chara_id )
			{
				if( format("%x",chara_id) == itemList1st[i].chara_id )
				{
					index = i;
printf("index %d\n",chara_id,index);
					return index;
				}
			}
		}
print("\n");

		return index;
	}

	//---------------------------------
	//リストの中からindexに該当するchara_idを求める
	//---------------------------------
	function index2chara_id(_index)
	{
		if( (itemList1st.len() - 1) < _index )
		{
			printf( "index %d len %d\n",_index, itemList1st.len() );
			return null;
		}

		local num;

		num = hexstr_tointeger(itemList1st[_index].chara_id);

		printf( "index %d ret %d %x\n",_index, num, num );

		return num;
	}

	//------------------------------
	//第一リスト初期化
	//------------------------------
	function init_list1st()
	{
		if( itemList1st == null )
		{
			//新規作成
			itemList1st = [];
		}
		else
		{
			//登録リスト削除
			itemList1st.clear();
		}

		foreach( i, charalist in charList )
		{
			local item = SelectListItemChar(this, rsc.find(multi_font_path));
			local name = null;
			local id = null;

			{
				name = charalist.chara_name_short[langTag];
				id = charalist.chara_id[0];
			}

			if( name == null )
			{
				continue;
			}

			item.chara_name	= name;
			item.chara_id	= id;
			item.print(name);
//print(format("%s %s\n",name,id));
			// 登録
			itemList1st.append(item);
			i++;
		}

		//init_list2ndのために、定義されていない場合は0初期化しておく
		if( index == null )
		{
			index = 0;
		}
	}

	//------------------------------
	//第二リスト初期化
	//	現在選択されているキャラで、表示タイプに該当するコマンドをリストに登録する
	//------------------------------
	function init_list2nd()
	{
		if( itemList2nd == null )
		{
			//新規作成
			itemList2nd = [];
		}
		else
		{
			// 登録リスト削除
			itemList2nd.clear();
		}

		local iconId = [
			FontIconCodeIDs._DUMMY_,		// 0

			FontIconCodeIDs.COMMAND_DL_T,	// 1
			FontIconCodeIDs.COMMAND_D__T,	// 2
			FontIconCodeIDs.COMMAND_DR_T,	// 3
			FontIconCodeIDs.COMMAND_L__T,	// 4
			FontIconCodeIDs._DUMMY_,		// 5
			FontIconCodeIDs.COMMAND_R__T,	// 6
			FontIconCodeIDs.COMMAND_UL_T,	// 7
			FontIconCodeIDs.COMMAND_U__T,	// 8
			FontIconCodeIDs.COMMAND_UR_T,	// 9

			FontIconCodeIDs.COMMAND_A_T,	// 10
			FontIconCodeIDs.COMMAND_B_T,	// 11
			FontIconCodeIDs.COMMAND_C_T,	// 12
			FontIconCodeIDs.COMMAND_D_T,	// 13

			FontIconCodeIDs.SELECT__T,		// 14
		];

		// 現在のキーコンフィグに合わせて NEOGEOのボタンをPSPのボタンに変換する
		{
			local paramLists_btn = mode_setting_pad_create_paramLists_btn();

			// ボタン設定と表示ボタンの置き換えテーブル
			local btn2font_tbl =
			[
				FontIconCodeIDs.CIRCLE__T,		// ○
				FontIconCodeIDs.CROSS__T,		// ×
				FontIconCodeIDs.TRIANGLE__T,	// △
				FontIconCodeIDs.SQUARE__T,		// □
				FontIconCodeIDs.R1__T,			// R1
				FontIconCodeIDs.R2__T,			// R2
				FontIconCodeIDs.R3__T,			// R3
				FontIconCodeIDs.L1__T,			// L1
				FontIconCodeIDs.L2__T,			// L2
				FontIconCodeIDs.L3__T,			// L3
			];

			// emu_key とiconIdの置き換えテーブル
			local emu_key2iconId_tbl =
			[
				10,	// A
				11,	// B
				12,	// C
				13,	// D
				14,	// SL
			];

			::util_load_script( conv_path(SCRIPT_SETTING_CONTROLLER_PATH) );
			local setting_pad_config = mode_setting_pad_get_config();
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).get_emu_key(paramLists_btn, setting_pad_config.emukey_subitemList_btn);

			// neogeo使用ボタン情報
			local title_prof = ::get_current_title_prof();
			local usekey = title_prof.controller.use_emu_key;

			// 単独登録キーを優先して設定
			foreach ( k, chgkey in emu_key2iconId_tbl )
			{
				// null初期化
				iconId[chgkey] = null;

				// ボタンにどのemu_keyが設定されているかを調べる
				foreach ( i, font in btn2font_tbl )
				{
					local btn_bit = 0;
					foreach ( j, id in emu_key2iconId_tbl )
					{
						// 1P(0) 限定で判定
						if ( paramLists_btn[0][i][j] )
						{
							if( (usekey & (1<<j)) )
							{
								btn_bit += (1<<j);
							}
						}
					}

					// 対象のボタンが単独で設定されていたら確定
					if( btn_bit == (1<<k) )
					{
/*
						printf("single  btn %d", k);
						if( iconId[chgkey] )
							printf(" set %d", iconId[chgkey]);
						printf("\n");
*/
						iconId[chgkey] = font;
						break;
					}
				}
			}

			// 複数登録キーを、なるべく重複しないように登録
			foreach ( k, chgkey in emu_key2iconId_tbl )
			{
				// 単独キーがなかった
				if( iconId[chgkey] == null )
				{
					local first_key = null;
					local overlap_key = null;

					// emu_keyがどのボタンに設定されているかを順に調べる
					foreach ( i, font in btn2font_tbl )
					{
						if ( paramLists_btn[0][i][k] )
						{
							if( first_key == null )
							{
								first_key = font;
								// 既に設定されたボタンと同じだった場合は登録しない
								foreach ( l, decidekey in emu_key2iconId_tbl )
								{
									if( first_key == iconId[decidekey] )
									{
										first_key = null;
										break;
									}
								}
							}
							// 全てどこかとかぶった場合は、仕方がないので最初に見つけたボタンで重複
							if( overlap_key == null )
							{
								overlap_key = font;
							}
						}
					}

					if( first_key )
					{
						iconId[chgkey] = first_key;
					}
					// 他のボタンと重複していて登録されていない
					else
					{
						// 重複複合キーもなければ結局nullになる
						iconId[chgkey] = overlap_key;
					}
/*
					printf("overlap btn %d", k);
					if( iconId[chgkey] )
						printf(" set %d", iconId[chgkey]);
					if( first_key )
						printf(" first %d", first_key);
					if( overlap_key )
						printf(" overlap %d", overlap_key);
					printf("\n");
*/
				}
			}

			if ( ::isDebugBuild() )
			{
				local btn_name =
				[
					"○",
					"×",
					"△",
					"□",
					"L1",
					"L2",
					"L3",
					"R1",
					"R2",
					"R3",
				];

				local emukey_name =
				[
					" A ",
					" B ",
					" C ",
					" D ",
					"SEL",
				];

				foreach ( k, chgkey in emu_key2iconId_tbl )
				{
					printf("btn %s", emukey_name[k]);
					if( iconId[chgkey] )
					{
						printf(" %s", btn_name[ iconId[chgkey] - FontIconCodeIDs.CIRCLE__T ]);
					}
					else
					{
						printf(" non");
					}
					printf("\n");
				}
			}
		}

		// ボタンFontコードテーブル
		local icon_code = rsc.find(icon_code_path).root.icon_code;

		foreach (command_list in charList[index].command_list) 
		{
			local item = SelectListItemChar(this, rsc.find(multi_font_path));

			item.important		= command_list.important;

//print(format("command_list.command_type %d\n",command_list.command_type));

			//全表示以外で
			//設定タイプとコマンドのタイプが違う時は登録しない
			if
			(
				( itype != 0 )
			&&	( itype != command_list.command_type )
			)
			{
				continue;
			}

			local dispname = command_list.name[langTag] + "\n　";

			local matching_command_list = command_list.command[langTag];

			// リージョン設定されている場合だけ
			if( matching_command_list.type() == 7/*PSB_TYPE_OBJECT*/ )
			{
				matching_command_list = matching_command_list[regionTag];
			}

			foreach( command in matching_command_list )
			{
				//数値データは特殊コマンド扱い
				if ((typeof command) == "integer")
				{
					if
					(
						(command >= 0)
					&&	(command < iconId.len())
					)
					{
						// ボタンが設定されていない場合の表示
						if( iconId[command] == null )
						{
							dispname += "？";
						}
						else
						{
						dispname += icon_code[iconId[command]];
					}
					}
					//用意したアイコンテーブル範囲外
					else
					{
						//デバッグ時のみ、範囲外を示すために■を表示する
						if ( ::isDebugBuild() ) 
						{
							dispname += "■";
						}
						//何もしない
						else
						{
//							dispname += command.tostring();
						}
					}
				}
				else
				{
					dispname += command;
				}
			}
//print(dispname + "\n" );
			item.print(dispname);

			// 登録
			itemList2nd.append(item);
		}
	}

	//---------------------------------
	//1stリスト登録更新（charList変更時）
	//---------------------------------
	function update_list1st()
	{
//		init_list1st();

		local w = icon_w;
		local h = icon_h;

		if( icon == null )
		{
			icon = [];

			foreach ( i, charalist in charList ) 
			{
				// モーションを作成
				icon.append(Motion(layer));
				icon[i].visible = false;

				local set = 0;
				foreach( id, charatgt in charList )
				{
					foreach( tgt in charatgt.chara_id )
					{
						if( format("%x",id) == itemList1st[i].chara_id )
						{
//print(format("%s %s\n",format("%x",id), itemList1st[i].chara_id));
							set = 1;
							icon[i].chara = format("%02x",id);
							icon[i].motion = "stand";
							break;
						}
					}
					if( set )
					{
						break;
					}
				}
			}
		}

		// モーションの座標、表示を変更
		local y = 0;
		foreach ( i, charalist in charList) 
		{
			if
			(
				(i >= line_top1st)
			&&	(i < (line_top1st + line_num1st))
			)
			{
				icon[i].visible = true;
				icon[i].setCoord
				(
					list_pos1st.x - (w / 2),
					list_pos1st.y + (h / 2) + y
				);

				y += itemList1st[i].getHeight() + space;
			}
			else
			{
				icon[i].visible = false;
			}
			i++;
		}
	}

	//---------------------------------
	//2ndリスト登録更新（charList、index変更時）
	//---------------------------------
	function update_list2nd()
	{
		init_list2nd();
	}

	function close_list1st()
	{
		icon.clear();
	}

	function close_list2nd()
	{
	}
}

function mode_command( auto_select = false )
{
	local game_exit = false;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local command_list_path = conv_path(CONFIG_COMMAND_LIST_PATH);
//	local state_check_path  = conv_path(CONFIG_STATE_CHECK_PATH);
	local command_face_motion_path = conv_path(MENU_COMMAND_FACE_MOTION_PATH);

	// 必要なリソースをロード
	local path = conv_path("system/config/mode_command.psb");
	local rsc = Resource();
	rsc.load
	(
		command_list_path,
//		state_check_path,
		command_face_motion_path,
		path
	);
	while (rsc.loading)
	{
		wait(0);
	}

	// コマンドリストから必要な情報を取得
	local typeList = rsc.find(command_list_path).root.root.type_code;
	local charList = rsc.find(command_list_path).root.root.command_info;

	// 定義jsonのparamから、書き換え可能なコピーを生成する
	local param = copy_PSBValue(rsc.find(path).root.param);

	// 生成
	local select_frame;

	// 説明フレームを生成
	local info_frame = null;

	//フレーム作成
	{
		local	framesize	= 1106;
		local	font_w		= 32;
		local	font_h		= 32;
		local	line		= 12;
		local	icon_w		= 32;
		local	icon_h		= 32;
		local	chara_id	= null;
		local	ipage		= 0;
		local	itype		= 0;

/*
		//現在プレイ中のゲーム内キャラＩＤを取得
		if( auto_select == true )
		{
			local state_check_char = rsc.find(state_check_path).root.root.player_chara;

			//emulator.nut
			chara_id = getStateCharId(state_check_char,0,null);

			//前回閉じた時と同じキャラだった場合だけ、ページを反映させる
			if( chara_id == getItemKey("mode_command") )
			{
				ipage = getItemKey("mode_command.ipage");
		}
		}
		else
		{
			chara_id = getItemKey("mode_command");
			ipage = getItemKey("mode_command.ipage");
		}
*/
		chara_id = getItemKey("mode_command");
		ipage = getItemKey("mode_command.ipage");
		itype = getItemKey("mode_command.itype");

		select_frame =	DoubleListCommand
						(
							framesize,
							font_w,
							font_h,
							chara_id,
							ipage,
							itype,
							line,
							charList,
							typeList,
							icon_w,
							icon_h,
							command_face_motion_path,
							param
						);
	}


	// 開く
	select_frame.open();

	local index		= select_frame.index;
	local first_set	= true;
	local loop_exit	= false;

	while (!loop_exit && !game_exit) 
	{
		local addtype = 0;
		local addchar = 0;
		local addcomm = 0;

		game_exit = session_wait_check();
		if (game_exit) break;

		if (input.keyPressed(KEY.B)) 
		{
//			cancel_abort = true;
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
				
			}
			if( first_set == true )
			{
				local guideKey = null;

				if ("guideKey" in param) 
				{
					guideKey = get_item_string( param.guideKey );
				}

				if( info_frame == null )
				{
					local frame = MenuGuideFrame();
					info_frame = frame;
					info_frame.init();
				}
				info_frame.set(null, guideKey);
				info_frame.open();
			}
			first_set = false;
		}

		if( info_frame )
		{
			info_frame.draw();
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	if( info_frame )
	{
		info_frame.close();
	}

	setItemKey("mode_command",select_frame.index2chara_id(select_frame.index));
	setItemKey("mode_command.ipage",select_frame.ipage);
	setItemKey("mode_command.itype",select_frame.itype);

	// 閉じる
	select_frame.close();

	// 終了かを返す
	return game_exit;
}

// 実行
//mode_command(vargv[0]);

// 関数定義をメモリから消去
//mode_command = null;
