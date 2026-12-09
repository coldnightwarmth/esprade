//----------------------------------------------------------------------
// モードメニュー（マニュアル）
//----------------------------------------------------------------------

// motionとmotion_bgの初期化完了を同期させるためのグローバル変数
// open/change前に0を設定すること
s_SyncMotionInit <- null;

class ManualListItem extends SelectListItemBase
{
	page_no = null;
	disp_no = null;
	b_main_contents = null;
	b_current_page = null;

	no_form = null;
	name_offset_x = null;

	indicator_no = null;


	constructor(_parentFrame, _name_font, _page_no, _disp_no, _b_main_contents)
	{
		page_no = _page_no;
		disp_no = _disp_no;
		b_main_contents = _b_main_contents;
		b_current_page = false;

		indicator_no = Indicator(_parentFrame.layer, _name_font);

		name_offset_x = 0;
		if ("list_item" in _parentFrame.param) 
		{
			local list_item = _parentFrame.param.list_item;

			no_form       = get_item_string(list_item.no_form);
			name_offset_x = list_item.name_offset_x;
		}

		::SelectListItemBase.constructor(_parentFrame, _name_font);
	}

	function update()
	{
		local w_color_old = indicator_name.fontColor;

		local w_visible = visibled;
		local w_color = 0xffffffff;

		// メインコンテンツではない場合は、カーソルをskipしたい

		// 仕様：
		// ・GRAYOUT状態にはならない。
		// ・DISABLE状態はカーソルskipのためにだけ使用し、ENABLE状態と同じ表示

		if (!b_main_contents) 
			state = MenuItemStatus.DISABLE;

		if (state == MenuItemStatus.GRAYOUT) 
			state = MenuItemStatus.ENABLE;

		if (b_current_page) 
			w_color = 0xffff00ff;

		indicator_no.fontColor   = w_color;
		indicator_name.fontColor = w_color;

		indicator_no.visible   = w_visible;
		indicator_name.visible = w_visible;

		return (w_color_old != indicator_name.fontColor);
	}

	function print(_str)
	{
		name = _str;
		
//		update();
		
		local disp_no_str = "";
		if (b_main_contents) 
			disp_no_str = format(no_form, disp_no);

		indicator_no.print(disp_no_str);
		indicator_name.print(name);
		
		w_width  = indicator_name.width + name_offset_x;
		w_height = indicator_name.height;
		w_left   = indicator_name.left - name_offset_x;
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
		
		indicator_no.left   = w_left;
		indicator_name.left = w_left + name_offset_x;
		
		w_right = indicator_name.right;
//		w_width = indicator_name.width;
	}

	function setRight(_x)
	{
		w_right = _x;
		
		local move_x = indicator_name.right - w_right;
		
		indicator_no.right   += move_x;
		indicator_name.right = w_right;
		
		w_left = indicator_no.left;
//		w_width = indicator_name.width;
	}

	function setTop(_y)
	{
		w_top    = _y;
		
		indicator_no.top   = w_top;
		indicator_name.top = w_top;
		
		w_bottom = indicator_name.bottom;
//		w_height = indicator_name.height;
	}

	function setBottom(_y)
	{
		w_bottom  = _y;
		
		indicator_no.bottom   = w_bottom;
		indicator_name.bottom = w_bottom;
		
		w_top = indicator_name.top;
//		w_height = indicator_name.height;
	}

};

//----------------------------------------------------------------------

class ManualListCounter extends SelectListCounterBase
{
	text_form = null;
	page_num  = null;

	constructor(_parentFrame, _page_num)
	{
		page_num = _page_num;
		
		local _dispLeft = true;

		if ("list_counter" in _parentFrame.param) 
		{
			local list_counter = _parentFrame.param.list_counter;

			text_form = get_item_string(list_counter.text_form);
			_dispLeft = list_counter.dispLeft;
		}

		indicator_caption = Indicator(_parentFrame.layer, _parentFrame.rsc.find(_parentFrame.multi_font_path));

		::SelectListCounterBase.constructor(_parentFrame);

		dispLeft = _dispLeft;
	}

	function update(_parentFrame)
	{
		local index = _parentFrame.index;

		indicator_caption.print
		(
//			format(text_form, _parentFrame.itemList.len())
			format(text_form, page_num)
		);
	}

};

//----------------------------------------------------------------------

class ManualListFrame extends SelectListFrame
{
	manual_param = null;
	manual_layout = null;

	constructor(_manual_param, _max_w=0) 
	{
		if (_max_w <= 0) _max_w = 1;

		manual_param = _manual_param;
		manual_layout = get_layout(manual_param);

		::SelectListFrame.constructor(_max_w);

	}

	//------------------------------
	// 選択item更新
	// override
	//------------------------------
	function _update_select(indexOld, indexNew)
	{
		if (itemList.len()) 
		{

			local __set_select = function (i, b) {
				local page_no = itemList[i].page_no;
				for ( ; i<itemList.len(); i++) 
				{
					if (itemList[i].page_no != page_no) 
						break;
					itemList[i].setSelect(b);
				}
			};

			__set_select(indexOld, false);
			__set_select(indexNew, true);
		}
	}

	//------------------------------
	// 表示ライン更新
	// （現在のindexを基にitemListを更新する）
	// override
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

		// itemList内の終端itemがメインコンテンツではない場合の補正
		if (itemList[ itemList.len()-1 ].b_main_contents == false) 
		{
			// 最終ページに該当するitemにフォーカスした場合は
			// 最終ページに該当するitem群を表示エリアに入れるため
			// line_topをボトムアップで取り直す
			local page_num = manual_layout.len();
			if (itemList[index].page_no == page_num-1) 
			{
				line_top = (itemList.len()-1) - (line_num-1);
			}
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
	// itemListを生成する
	// override
	//------------------------------
	function _create_itemList()
	{
		::SelectListFrame._create_itemList();

		// manual_paramを精査して、目次リストを生成する
		local itemlist_font = rsc.find(multi_font_path);
		foreach (page_no, itemKey in manual_layout) 
		{
			local manual_item = manual_param[itemKey];
			if (typeof(manual_item.text) == "array") 
			{
				local b_main = true;
				foreach (text in manual_item.text) 
				{
					local item = ManualListItem(this, itemlist_font, page_no, manual_item.disp_no, b_main);
					itemList.append(item);
					item.print(text);
					b_main = false;
				}
			}
			else 
			{
					local item = ManualListItem(this, itemlist_font, page_no, manual_item.disp_no, true);
					itemList.append(item);
					item.print(manual_item.text);
			}
		}

	}

	//------------------------------
	// カウンタインジケータを生成する
	// override
	//------------------------------
	function _create_counter()
	{
		::SelectListFrame._create_counter();

		if ("list_counter" in param) 
		{
			indicator_counter = ManualListCounter(this, manual_layout.len());
		}
	}

	//------------------------------
	// indexを更新
	// （init()後にindexを外部から変更したい場合）
	// override
	//------------------------------
	function change_index(newIndex) 
	{
		::SelectListFrame.change_index(newIndex);

		// 各itemでこの瞬間のselect状態を記憶させて
		// 「現在のページ」情報とする
		foreach (i, item in itemList) 
		{
			item.b_current_page = item.selected;
			// openしてる場合
			if (frame) 
			{
				// fontColor変更が発生した場合に自動的にprintしなおす簡易処理
				item.setVisible(item.getVisible());
			}
		}

	}

	//------------------------------
	// 現在のpage_noを返す
	//------------------------------
	function get_current_page_no()
	{
		local ret = null;
		
		if (itemList && itemList[index]) 
		{
			ret = itemList[index].page_no;
		}
		
		return ret;
	}

	//------------------------------
	// 指定されたpage_noに該当するindexを返す
	//------------------------------
	function page_no2index(_page_no)
	{
		local ret = null;
		
		if (itemList && _page_no >= 0 && _page_no < manual_layout.len()) 
		{
			// （該当indexは少なくとも指定page_noより大きいハズ）
			local _index = _page_no;
			for ( ; _index < itemList.len(); _index++) 
			{
				if (itemList[_index].page_no == _page_no) 
				{
					ret = _index;
					break;
				}
			}
		}
		
		return ret;
	}

};

//----------------------------------------------------------------------
//	マニュアルインデックス処理
//		現在のページ数を取得して、変更後のページまでの差分を返す
//----------------------------------------------------------------------
function mode_manual_index(select_frame, param, manual, manual_bg)
{
	local adding = 0;
	local game_exit = 0;

	local info_frame = null;

	local page_no = manual.index_new;

	// 該当pageにカーソルを合わせる
	select_frame.change_index(
		select_frame.page_no2index(page_no)
	);

	// 開く
	select_frame.open();

	local input = ::g_input;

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

	//インデックス処理ループ
	local loop_exit = false;
	while (!loop_exit) 
	{
		// （シーケンス処理が完了してない可能性があるので）
		manual.on_process();
		manual_bg.on_process();

		if ( game_exit = session_wait_check() )
			break;

		//決定
		if (input.keyPressed(KEY.A)) 
		{
			// SE再生
			::g_menu_sound.on_enter();

			adding = select_frame.get_current_page_no() - page_no;
			// 終了
//			loop_exit = true;
			break;
		}
		//キャンセル
		else 
		if (input.keyPressed(KEY.B)) 
		{
			// 終了
			loop_exit = true;
		}
		else 
		// pauseメニューフレームをポーリングする
		if (select_frame.poll() ) 
		{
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

	// 閉じる
	if( info_frame )
	{
		info_frame.close();
	}
	select_frame.close();

	return { adding = adding, game_exit = game_exit };
}

//----------------------------------------------------------------------

class ManualMotion extends MotionProcessBase
{

	bg_mode = null;

	bit_mask = null;
	bit_flag = null;

	m_dev_id = null;

	static manual_move_base = SCREEN_XSIZE / 4;
	static manual_motion_name = "stand";

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_param, _index, _dev_id, _bg_mode=false) 
	{
		param = _param;
		layout = get_layout(param);
		bg_mode = _bg_mode;

		layer_priority = -1;
		if (bg_mode) 
			layer_priority = -2;

		bit_mask = 3;
		bit_flag = 1;
		m_dev_id = _dev_id;
		if (bg_mode) 
			bit_flag = 2;

		anime_fade_time = FRAME_MANUAL_FADE;

		::MotionProcessBase.constructor(_index);

	}

	//------------------------------
	// 同期待ち（内部関数）
	// override
	//------------------------------
	function _func__sync_wait()
	{

		s_SyncMotionInit = s_SyncMotionInit | bit_flag;

		if ((s_SyncMotionInit & bit_mask) == bit_mask) 
		{
			// 次のプロセスへ
			_next_process();
		}

	}

	// ----------------------------------
	// 初期化時のmotiondataファイル名
	// override
	// ----------------------------------
	function get_motion_datafile(_index)
	{
		// motiondataファイル名
		local item = _get_item(_index);
		if (bg_mode) 
			return conv_path(param.folder + item.bg + ".psb", m_dev_id);
		else {
			local language = get_manual_language_tag();
			return conv_path(param.folder + item.chara + "_" + language + ".psb", m_dev_id);
		}
	}

	// ----------------------------------
	// motionイン時のmotionキャラ名
	// override
	// ----------------------------------
	function get_motion_chara_name(_index)
	{
		// motionキャラ名
		local item = _get_item(_index);
		return (bg_mode) ? item.bg : item.chara;
	}

	// ----------------------------------
	// motionイン時のmotion名
	// override
	// ----------------------------------
	function get_motion_motion_name(_index)
	{
		return manual_motion_name;
	}

	// ----------------------------------
	// 切り替え時のイン/アウト移動量を設定（内部関数）
	// （open/close時は移動なし）
	// override
	// ----------------------------------
	function _set_change_motion_in_out__move_xy(adding, _index_new)
	{
		local moving = 0;

		if (!bg_mode) 
		{
			if( adding >= 0 )
				moving =  - manual_move_base;
			else
				moving =    manual_move_base;
		}

		motion_out__move_x =   moving;
		motion_in__move_x  = - moving;
		motion_out__move_y = 0;
		motion_in__move_y  = 0;
	}

	function getWidth() {
		return SCREEN_XSIZE;
	}

	function getHeight() {
		return SCREEN_YSIZE;
	}

};

function mode_manual()
{
	local game_exit = 0;

	// 必要なリソースをロード
	local config_path       = conv_path("system/config/mode_manual.psb");
	local title_manual_path = format(CONFIG_TITLE_MANUAL_PATH, get_manual_language_tag());
	local checked_path      = null;
	local dev_id            = ::get_package_dev_id();

	checked_path = conv_checked_path( title_manual_path, dev_id );
	if ( null == checked_path ) {
		dev_id = null
		checked_path = conv_checked_path( title_manual_path, dev_id ); // パッケージで見付からなければ、カレントタイトルから
	}
	if ( null == checked_path ) {
		wait(30);
		return game_exit;
	}

	local title_param = ::util_load_config(checked_path);
	local param       = ::util_load_config(config_path).param;

	local manual_layout = get_layout(title_param);
	if ( 0 == manual_layout.len() )
	  return game_exit;

	// 選択リストフレームを生成
	local select_frame = ManualListFrame(title_param, SCREEN_XSIZE/2);
	select_frame.init(0, param.IndexMode);

	// 生成
	local index     = getItemKey("mode_manual");
	local manual    = ManualMotion(title_param, index, dev_id);
	local manual_bg = ManualMotion(title_param, index, dev_id, true);

	// 説明フレームを生成
	local info_frame = null;

	// open/change前に0を設定すること
	::s_SyncMotionInit = 0;

	// 開く
	manual.open_seq(0);
	manual_bg.open_seq();

	local input              = ::g_input;	// パッド入力
	local repeat_setter      = input.createKeyRepeatSetter(KEY.LEFT | KEY.RIGHT, FRAME_KEY_REPEAT_FIRST, FRAME_KEY_REPEAT_NEXT); // ←→キーリピート 設定
	local use_cancel_process = true;//false; // motion/motion_bgのcancel_process()を発行するか？
	local first_set	         = true;
	local loop_exit          = false;
	local pages_move         = 10;
	local is_less_pages      = manual_layout.len() <= pages_move;
	local view_controller    = ("enable_control" in param["ViewMode"]) && param["ViewMode"]["enable_control"] ? ViewStateController(manual) : null;
	while (!loop_exit && !game_exit) 
	{
		local adding = 0;

		manual.on_process();
		manual_bg.on_process();

		game_exit = session_wait_check();
		if (game_exit) break;

		//インデックスを開く
		if (input.keyPressed(KEY.A))
		{
			// SE再生
			::g_menu_sound.on_enter();

			if( info_frame )
			{
				info_frame.close();
			}

			if (use_cancel_process) 
			{
				manual.cancel_process();
				manual_bg.cancel_process();
			}

			//マニュアルインデックス処理ループ
			local result = mode_manual_index(select_frame, param.IndexMode, manual, manual_bg);
			adding    = result["adding"];
			game_exit = result["game_exit"];
			if (game_exit) break;

			first_set = true;
		}
		else 
		if (input.keyPressed(KEY.B)) {
			if (use_cancel_process) 
			{
				manual.cancel_process();
				manual_bg.cancel_process();
			}
			loop_exit = true;
		}
		else if ( view_controller && view_controller.poll(input) ) {
			printf("view controlled.\n");
		}
		// キー入力に合わせてインデックス更新
		else 
		if (input.keyPressed(KEY.LEFT)) {
			adding = -1;
		}
		else 
		if (input.keyPressed(KEY.RIGHT)) {
			adding =  1;
		}
		else 
		if ( !is_less_pages && input.keyPressed(KEY.L) ) {
			adding = -pages_move;
		}
		else 
		if ( !is_less_pages && input.keyPressed(KEY.R) ) {
			adding =  pages_move;
		}

		if (0 != adding) {

			if (use_cancel_process) 
			{
				manual.cancel_process();
				manual_bg.cancel_process();
			}

			// manualのシーケンス処理の完了を待つ
			while (manual.is_process() || manual_bg.is_process()) 
			{
				manual.on_process();
				manual_bg.on_process();
				wait(0);
			}

			// open/change前に0を設定すること
			::s_SyncMotionInit = 0;

			local res = manual.change_seq(adding, 0);
			manual_bg.change_seq(adding);

			if (res) 
			{
				if (adding >= 0) 
					::g_menu_sound.on_value_inc();
				else 
					::g_menu_sound.on_value_dec();
			}

		}

		if( first_set == true )
		{
			local guideKey = null;

			if ( is_less_pages )
			{
				if ("guideKeyLessPages" in param.ViewMode) 
				{
					guideKey = get_item_string( param.ViewMode.guideKeyLessPages );
				}
			}
			else
			{
				if ("guideKey" in param.ViewMode) 
				{
					guideKey = get_item_string( param.ViewMode.guideKey );
				}
			}

			if( info_frame == null )
			{
				local frame = MenuGuideFrame();
				info_frame = frame;
				info_frame.init(true);
			}
			info_frame.set(null, guideKey, false);
			first_set = false;
		}

		// なんか入力あったら操作ガイドへ通知
		if ( info_frame ) 
		{
			if (!loop_exit && !game_exit && input.key(KEY.ALL)) 
			{
				info_frame.keep_alive();
			}
		}

		if( info_frame )
		{
			info_frame.draw();
		}
		// 1フレーム休む
		wait(0);
	}

	// ←→キーリピート 解除
	repeat_setter = null;

	// SE再生
	if (loop_exit) {
		::g_menu_sound.on_back();
	}

	// manualのシーケンス処理の完了を待つ
	while (manual.is_process() || manual_bg.is_process()) 
	{
		manual.on_process();
		manual_bg.on_process();
		wait(0);
	}

	// 閉じる
	if( info_frame )
	{
		info_frame.close(false);
	}
	manual.close_seq(true);
	manual_bg.close_seq(true);

	// manualのシーケンス処理の完了を待つ
	while (manual.is_process() || manual_bg.is_process()) 
	{
		manual.on_process();
		manual_bg.on_process();
		wait(0);
	}

	setItemKey("mode_manual", manual.index);

	s_SyncMotionInit = null;

	// 終了かを返す
	return game_exit;
}

// --

class ViewStateController {

  m_view              = null;
  m_zoom              = null;
  m_move_x            = null;
  m_move_y            = null;
  m_default_x         = null;
  m_default_y         = null;
  m_move_rate         = null;
  m_move_analog_boost = null;
  m_zoom_rate         = null;
  m_zoom_analog_boost = null;
  m_zoom_min          = null;
  m_zoom_max          = null;
  m_zoom_default      = null;
  m_default_x         = null;
  m_default_y         = null;

  constructor(_view, _digital_zoom_rate = 0.925, _zoom_analog_boost = 4.0, _zoom_min = 0.75, _zoom_max = 8.0) {
    m_view              = _view;
    m_zoom              = 1.0;
    m_move_x            = 0;
    m_move_y            = 0;
    m_default_x         = 0;
    m_default_y         = 0;
    m_move_rate         = 8.0;
    m_move_analog_boost = 4.0;
    m_zoom_rate         = _digital_zoom_rate;
    m_zoom_analog_boost = _zoom_analog_boost;
    m_zoom_min          = _zoom_min;
    m_zoom_max          = _zoom_max;
    m_zoom_default      = 1.0;
    m_default_x         = 0;
    m_default_y         = 0;
  }
  
  function poll(_input) {
    local moved = false;
    local res_key = _input.key(KEY.DIRECTION);
    local add_x = 0;
    local add_y = 0;
    if ( _input.getAnalogStickX() ) {
      add_x = _input.getAnalogStickX() * m_move_analog_boost;
    }
    if ( _input.getAnalogStickY() ) {
      add_y = _input.getAnalogStickY() * m_move_analog_boost;
    }
    if ( add_x != 0 || add_y != 0 ) {
      moved = this._add_picture_offset(add_x * m_move_rate, add_y * m_move_rate);
    }

    if ( _input.getRightAnalogStickY() ) {
      local value = - _input.getRightAnalogStickY(); // スティック値は下が正
      local zoom_rate = 1.0 + ( (1.0 - m_zoom_rate) * abs(value) * m_zoom_analog_boost);
      local zoom = value > 0 ? m_zoom * zoom_rate : m_zoom / zoom_rate;
      moved = this._set_view_zoom(zoom);
    }
    else if ( _input.key(KEY.X) ) {
      local zoom = m_zoom * m_zoom_rate;
      moved = this._set_view_zoom(zoom);
    }
    else if ( _input.key(KEY.Y) ) {
      local zoom = m_zoom / m_zoom_rate;
      moved = this._set_view_zoom(zoom);
    }
    else if ( _input.key(KEY.R3) ) {
      local zoom = 1.0 / m_zoom_default; 
      moved = this._set_view_zoom(zoom);
    }

    return moved;
  }

  function _set_view_zoom(_zoom) {
    if (_zoom > m_zoom_max)
      _zoom = m_zoom_max;
    else if (_zoom < m_zoom_min)
      _zoom = m_zoom_min;
    local dx = (m_move_x * _zoom/m_zoom) - m_move_x;
    local dy = (m_move_y * _zoom/m_zoom) - m_move_y;
    this._add_picture_offset(-dx, -dy);
    m_zoom = _zoom;
    local picture_zoom = m_zoom_default * m_zoom;

    m_view.set_motion_zoom(picture_zoom, picture_zoom);
    m_view.setSmoothing( picture_zoom != 1.0 );
    return true;
  }

  function _add_picture_offset(_dx, _dy) {
    local bounds = System.getScreenBounds();
    local screenWidth  = (bounds.right  - bounds.left);
    local screenHeight = (bounds.bottom - bounds.top );
    m_move_x = this._adjust_picture_offset_x( m_move_x - _dx, screenWidth );
    m_move_y = this._adjust_picture_offset_y( m_move_y - _dy, screenHeight );
    m_view.setOffset(m_default_x + m_move_x, m_default_y + m_move_y);
    return true;
  }

  function _adjust_picture_offset_x(_x, _adjustW) {
    local zoom_rate = m_zoom_default * m_zoom;
    local w = m_view.getWidth()*zoom_rate;
    if (_adjustW > w) {
      // 収めたい領域より画像が小さい場合は、両端が領域に収まるように
      if (_x - w/2 < -_adjustW/2)
        _x = -_adjustW/2 + w/2;
      else if (_x + w/2 > _adjustW/2) {
        _x =  _adjustW/2 - w/2;
      }
    }
    else {
      // 収めたい領域より画像が大きい場合は、片端が領域に収まるように
      if (_x - w/2 > -_adjustW/2)
        _x = -_adjustW/2 + w/2;
      else if (_x + w/2 < _adjustW/2) {
        _x =  _adjustW/2 - w/2;
      }
    }
    return _x;
  }

  function _adjust_picture_offset_y( _y, _adjustH) {
    local zoom_rate = m_zoom_default * m_zoom;
    local h = m_view.getHeight()*zoom_rate;
    if (_adjustH > h) {
      // 収めたい領域より画像が小さい場合は、両端が領域に収まるように
      if (_y - h/2 < -_adjustH/2)
        _y = -_adjustH/2 + h/2;
      else if (_y + h/2 > _adjustH/2) {
        _y =  _adjustH/2 - h/2;
      }
    }
    else {
      // 収めたい領域より画像が大きい場合は、片端が領域に収まるように
      if (_y - h/2 > -_adjustH/2)
        _y = -_adjustH/2 + h/2;
      else if (_y + h/2 < _adjustH/2) {
        _y =  _adjustH/2 - h/2;
      }
    }
    return _y;
  }

};
