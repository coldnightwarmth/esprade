//----------------------------------------------------------------------
// 通知ダイアログ
//----------------------------------------------------------------------

class NoticeDialog extends DlgMenuFrameBase
{
	console = null;
	console_prohibition_w = null;

//	guide_handle = null;

	overlapObj = null;

	// アニメーションicon
	icon_motion = null;

	// アニメーションiconをReturnカーソルとして使用する？
	static ICON_MOTION_IS_RETURN_CURSOR = false;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor( _overlapObj = null, _layerFolder = null) 
	{
		::DlgMenuFrameBase.constructor( _layerFolder );

		overlapObj = _overlapObj;

		// プライオリティを極小にして絶対手前に表示されるようにする。
		layer.priority = PRIORITY_NOTIFY_DIALOG_LAYER;

		console_prohibition_w = 0;
	}

	//------------------------------
	// "notice.json"内で定義されたkeyが示す内容（文字列）を返す。
	// code_0_string : 通知メッセージ内にicon_code:0が使用されている場合に
	//                 icon文字の代わりに置換される文字列
	//------------------------------
	function ConvNoticeMsg(noticeKey, code_0_string=null) 
	{
		if (!layer) return "";

		local msg_string = "";

		switch (typeof(noticeKey))
		{
		case "array":
			foreach (key in noticeKey)
			{
				if (typeof(key) == "string") {
					msg_string += this._conv_key_to_string(key, code_0_string);
				}
			}
			break;

		case "string":
			msg_string = this._conv_key_to_string(noticeKey, code_0_string);
			break;

		default:
			break;
		}

		if ( msg_string == "" ) {
			msg_string = noticeKey + ": is \"\".";
		}

		return msg_string;
	}

	function _conv_key_to_string(key, code_0_string)  {
		return ::get_item_string(key, icon_code, code_0_string);
	}

	//------------------------------
	// アニメーションiconを開く
	//------------------------------
	function _open_icon_motion()
	{
		// overlapオブジェクトがicon_motionを必要としないなら省略
		if (overlapObj && overlapObj.not_icon_motion) 
			return;

		local x, y;

		// アニメーションiconをReturnカーソルとして使用する？
		if (ICON_MOTION_IS_RETURN_CURSOR)
		{
			// (なんか期待した位置にならんね)
			x = console.cursorX;
			y = console.cursorY;
		}
		else 
		{
			if (param) return;	// 選択肢付きの場合は、表示しない

			local w = DIALOG_BASE_SIZE;
			local h = DIALOG_BASE_SIZE;

/*
			// 操作ガイド位置(y)に合わせる
			if (guide_handle != null) 
			{
				local hh = ::g_menu_guide_manager.getHeight(guide_handle);
				if (hh) 
					h = hh;
			}
*/

			x = (frame_x + frame_w - w / 2);
			y = - (frame_y + h / 2);
		}

		// モーションを作成
		icon_motion = Motion(layer);
		icon_motion.chara = "anime_icon";

		// 表示位置
		icon_motion.setCoord(x, y);

		// 再生
		icon_motion.visible = true;
		icon_motion.play("stand", 0);
	}

	//------------------------------
	// アニメーションiconを閉じる
	//------------------------------
	function _close_icon_motion()
	{
		icon_motion = null;

		// (dialogフレームと同じMotionデータに入っているので不要)
		// レイヤからモーションリソースを登録解除
//		if (layer) layer.unregisterMotionResource(icon_motion_resourcelId);
//		icon_motion_resourcelId = null;
	}

	//------------------------------
	// 初期化
	//------------------------------
	function init() 
	{
		// コンソールを作成
		_create_console(
				NOTICE_DIALOG_SIZE_W, 
				NOTICE_DIALOG_SIZE_H
		);

		if (overlapObj) 
			overlapObj.init(this);

	}

	//------------------------------
	// コンソールを生成する
	//------------------------------
	function _create_console(w, h) 
	{
		// コンソール行間ドット
		local console_space = 5;
		// コンソールの横幅を禁則分だけ右に延長
//		console_prohibition_w = CONSOLE_PROHIBITION_WIDTH;

		local font = rsc.find(multi_font_path);

		if (console) 
			console = null;

		console = Console(layer, font, (w + console_prohibition_w), h);
		console.left = - (console.width - console_prohibition_w) / 2;
		console.top  = - console.height / 2;
		console.spaceY = console_space;
		console.fontSpeed = 0;
		console.scrollSpeed = 0;
		console.recognizeTag = true;	// タグ解釈：あり
		// 禁則の表示に使う幅(ドット数)
//		console.prohibitionWidth = console_prohibition_w;
		console.prohibitionWidth = CONSOLE_PROHIBITION_WIDTH;

		frame_w = console.width - console_prohibition_w;
		frame_h = console.height;
		frame_x = console.left;
		frame_y = console.top;

	}

	//------------------------------
	// frameサイズを再計算する
	//------------------------------
	function _resize_frame(msg_string) 
	{
		// 操作ガイドのサイズ(y)
		local guide_h = 48;

/*
		// 操作ガイド無し？
		if (!guideKey || (typeof guideKey) != "string" || guideKey == "NULL_DUMMY") 
			guide_h = 0;
*/
		local w = frame_w;
		local h = frame_h;
		if (overlapObj) 
		{
			w = overlapObj.frame_w;
			h = overlapObj.frame_h + guide_h;
		}

		local re_create = false;

		// フレームのサイズと座標を計算
		local frame_ww = w;
		w = (console.width - console_prohibition_w);
		if (w < frame_ww) 
		{
			w = frame_ww;
			re_create = true;
		}
		local frame_hh = h;
		h = console.height;
		if (h < frame_hh) 
		{
			h = frame_hh;
			re_create = true;
		}

		if (re_create) 
		{
			// コンソールを再生成する
			_create_console(w, h);

			// コンソールに文字列を表示する
			console.makeEmpty();	// 文字列を空に。print()は文字列を追加する
			console.print(msg_string);
			wait(0);
		}

	}

	//------------------------------
	// コンソール内メッセージサイズ(y)
	//------------------------------
	function get_console_msg_h(_font_h)
	{
		local msg_h = console.cursorY;

		// (1行分足りないのでfont_hを加算することで代用)
		msg_h += _font_h + console.spaceY * 2;

		return msg_h;
	}

	//------------------------------
	// ダイアログを開く
	//------------------------------
	function open_by_string(msg_string, guideKey = null) 
	{
		::g_menu_nowloading.visible(false);

		// overlapオブジェクトが(msg_string|noticeKey)/guideKeyを持ってるなら
		// そちらを優先する
		if (overlapObj) 
		{
			if (overlapObj.msg_string) 
				msg_string = overlapObj.msg_string;
			else
			if (overlapObj.noticeKey) 
				msg_string = ConvNoticeMsg(overlapObj.noticeKey);
			
			if (overlapObj.guideKey) 
				guideKey = overlapObj.guideKey;
		}

		layer.visible = true;

		// コンソールに文字列を表示する
		console.makeEmpty();	// 文字列を空に。print()は文字列を追加する
		console.print(msg_string);
		wait(0);

		if (overlapObj) 
			overlapObj.calc_size(this);

		// 表示位置サイズ再計算
		_resize_frame(msg_string);

		if (overlapObj) 
			overlapObj.calc_coord(this);

		// ダイアログ枠を作成。
		frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);

		// ダイアログ枠 表示開始。
		frame.open();

		console.visible = true;

/*
		// 操作ガイド 生成表示
		guide_handle = ::g_menu_guide_manager.push_create(
				layer, 
				guideKey, 
				frame_x + frame_w/2,
				frame_y + frame_h, 
				true  // 横方向は中心基準で配置
		);
*/

		// アニメーションiconを開く
		_open_icon_motion();

		if (overlapObj) 
			overlapObj.open(this);

	}

	//------------------------------
	// ダイアログを開く
	// @param noticeKey 通知メッセージ定義"notice.json"内で定義されたkey
	//------------------------------
	function open(noticeKey = null, guideKey = null) 
	{
		open_by_string(ConvNoticeMsg(noticeKey), guideKey);
	}

	//------------------------------
	// ダイアログを閉じる
	//------------------------------
	function close(is_wait=true) 
	{
		::g_menu_nowloading.visible(true);

		if (!frame) return;

		if (overlapObj) 
			overlapObj.close(this);

		// コンソール非表示
		console.visible = false;
		console.clear();

		// コンソール消去
//		console = null;

		// アニメーションiconを閉じる
		_close_icon_motion();

/*
		// 操作ガイド 削除
		if (guide_handle) 
		{
			::g_menu_guide_manager.pop_delete(guide_handle);
			guide_handle = null;
		}
*/

		// ダイアログ枠 閉じる
		frame.close(is_wait);	// （モーションが破棄される）

		// ダイアログ枠 消去
		frame = null;

		layer.visible = false;

	}

};

//----------------------------------------------------------------------
// NoticeDialog overlapオブジェクト Baseクラス
//----------------------------------------------------------------------

class NoticeDialogOverlapBase extends DlgMenuFrameBase
{
	msg_string = null;	// 親(NoticeDialog)から優先されるメッセージ文字列
	noticeKey = null;	// 親(NoticeDialog)から優先されるメッセージKey
	guideKey = null;	// 親(NoticeDialog)から優先される操作ガイドKey

	not_icon_motion = null;	// 親(NoticeDialog)が参照するicon_motion不要フラグ

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor()
	{
		::DlgMenuFrameBase.constructor();

	}

	//------------------------------
	// 初期化
	// (NoticeDialogから呼ばれる)
	//------------------------------
	function init(_parent) 
	{
	}

	//------------------------------
	// 表示に必要なサイズを設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_size(_parent) 
	{
		// frame_w/hに必要サイズを設定する
	}

	//------------------------------
	// 表示位置を設定
	// (NoticeDialogから呼ばれる)
	//------------------------------
	function calc_coord(_parent) 
	{
	}

	//------------------------------
	// 開く
	// (NoticeDialogから呼ばれる)
	//------------------------------
	function open(_parent) 
	{
	}

	//------------------------------
	// 閉じる
	// (NoticeDialogから呼ばれる)
	//------------------------------
	function close(_parent)
	{
	}

};


//----------------------------------------------------------------------
// NoticeDialog overlapオブジェクト (選択肢付きダイアログ)
//----------------------------------------------------------------------

class SelectNoticeDialogOverlap extends NoticeDialogOverlapBase
{
	indicatorList = null;

	font_w = null;
	font_h = null;

	code_0_string = null;

	//------------------------------
	// コンストラクタ
	//------------------------------
	constructor(_index_or_key, _param) 
	{
		::NoticeDialogOverlapBase.constructor();

		param = _param;
		layout = get_layout(param);
		_init_index(_index_or_key);

		// 親(NoticeDialog)から優先されるメッセージKey
		noticeKey = param.noticeKey;
		// 親(NoticeDialog)から優先される操作ガイドKey
		guideKey = param.guideKey;

		if ("code_0_string" in param) 
			code_0_string = param["code_0_string"];

		// icon_motionは不要
		not_icon_motion = true;
	}

	//------------------------------
	// itemstate変更（内部関数）
	//------------------------------
	function _update_itemstate(_parent, _index, itemstate, _visible=true) 
	{
		if (indicatorList && itemStateList) 
		{
			itemStateList[_index] = itemstate;
			local indicator = indicatorList[_index];
			local w_color_old = indicator.fontColor;
			switch (itemstate) 
			{
			case MenuItemStatus.DISABLE:
				indicator.visible = false;
				break;
			case MenuItemStatus.ENABLE:
				indicator.fontColor = 0xffffffff;
				indicator.visible = _visible;//true;
				break;
			case MenuItemStatus.GRAYOUT:
				indicator.fontColor = 0x808080ff;
				indicator.visible = _visible;//true;
				break;
			}

			if (w_color_old != indicator.fontColor) 
			{
				local item = _get_item(_index);
				local str = "";
				if (item) 
				{
					if ("string" in item && item["string"].len()) 
						str = item["string"];
					else 
					if ("noticeKey" in item) 
						str = _parent.ConvNoticeMsg(item.noticeKey);
				}
				// 文字列表示
				if( str != "" )
				{
					indicator.print(str);
				}
			}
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

		// フォントサイズ
		font_w = 0;
		font_h = 0;

		// 選択肢の数だけインジケーターを作成
		indicatorList = [];
		itemStateList = [];
		for (local i=0; i<layout.len(); i++) 
		{
			local item = _get_item(i);
			local str = "";
			if (item) 
			{
				if ("string" in item && item["string"].len()) 
					str = item["string"];
				else 
				if ("noticeKey" in item) 
					str = _parent.ConvNoticeMsg(item.noticeKey);
			}
			// インジケーター作成
			local indicator = Indicator(_parent.layer, font);
			indicator.recognizeTag = true;	// タグ解釈：あり
			// 文字列表示
			if( str != "" )
			{
				indicator.print(str);
			}
			// インジケーターリストに格納
			indicatorList.append(indicator);
			// フォントサイズ測定
			if (font_h < indicator.height) 
				font_h = indicator.height;
			if( str != "" )
			{
				if (font_w < indicator.width / str.mblen()) 
					font_w = indicator.width / str.mblen();
			}
			// itemstate初期化（初期値が与えられていたらそちらを採用）
			local itemstate = MenuItemStatus.ENABLE;
			if (item && ("state" in item)) 
				itemstate = item.state;
			itemStateList.append(itemstate);
		}

		// カーソル作成
		_create_cursor(_parent.layer);


		// 有効なcode_0_stringがある場合は、本文noticeKeyを文字列化する
		if (code_0_string) 
		{
			// 親(NoticeDialog)から優先されるメッセージ文字列
			msg_string = _parent.ConvNoticeMsg( param["noticeKey"], code_0_string);
		}

	}

	//------------------------------
	// 表示に必要なサイズを設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_size(_parent) 
	{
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
		h += (indicatorList.len() - 1) * space_y;

		// コンソール内メッセージサイズ(y)
		local msg_h = _parent.get_console_msg_h(font_h);

		// 選択肢ブロックの余白(y)
		local selblock_margin_y = (font_h + space_y);

		// 表示に必要なサイズを計算
		frame_w = w + frame_margin_x * 2;
		frame_h = msg_h + h + (selblock_margin_y * 2);
	}

	//------------------------------
	// 表示位置を設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_coord(_parent) 
	{
		// コンソール内メッセージサイズ(y)
		local msg_h = _parent.get_console_msg_h(font_h);

		// 選択肢ブロックの余白(y)
		local selblock_margin_y = (font_h + space_y);

		// インジケーターの表示位置を決定
		local x = _parent.console.left + frame_margin_x;
		local y = _parent.console.top + msg_h + selblock_margin_y;
		foreach (indicator in indicatorList) 
		{
			indicator.setCoord(x, y);
			if (0 < indicator.height) 
				y += indicator.height + space_y;
			else 
				y += font_h + space_y;
		}

		// カーソルの表示位置を決定
		_set_coord_cursor(indicatorList[index]);

	}

	//------------------------------
	// 開く
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function open(_parent) 
	{
		// インジケーターを全て表示
		foreach (i, indicator in indicatorList) 
		{
			_update_itemstate(_parent, i, itemStateList[i]);
		}

		// カーソルを表示
		_visible_cursor(true);

		// ↑↓キーリピート 設定
		_push_key_repeat(KEY.UP | KEY.DOWN);
	}

	//------------------------------
	// 閉じる
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function close(_parent)
	{
		// ↑↓キーリピート 解除
		_pop_key_repeat();

		// カーソルを非表示
		_visible_cursor(false);

		// インジケーターを全て非表示
		foreach (indicator in indicatorList) {
			indicator.visible = false;
		}
/*
		// 決定したインジケーターのみ点滅表示
		for (local i = 0; i < 2; i++) {
			indicatorList[index].visible = true;
			wait(0);
			indicatorList[index].visible = false;
			wait(0);
		}
*/
		layer = null;
	}

	//------------------------------
	// 選択肢ポーリング
	//------------------------------
	function poll_select()
	{
		local changed = MenuFramePollResult.NONE;
		local newIndex = index;

		// Aボタン押したら決定
		if (input.keyPressed(KEY.A)) {
			if (_is_item_enable(index)) {
				// SE再生
				::g_menu_sound.on_enter();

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
				if (0 != indicator.width 
				 && MenuItemStatus.DISABLE != itemstate) {
					break;
				}
			}
		}

		// カーソル用ポーリング
		_poll_cursor();

		// 更新があったらカーソル移動
		if (index != newIndex) {
			changed = MenuFramePollResult.INDEX_CHANGED;
			index = newIndex;

			// カーソル移動
			_animate_coord_cursor(indicatorList[index]);

			// SE再生
			::g_menu_sound.on_move_cursor();

		}
		// 1フレーム休む
//		wait(0);

		return changed;
	}

};

// ----

class IndicatorArrayDialog extends DlgMenuFrameBase {

  m_indicator_list = null;
//  m_guide          = null;

  constructor() {
    ::DlgMenuFrameBase.constructor();

    layer.priority = PRIORITY_NOTIFY_DIALOG_LAYER;  // プライオリティを極小にして絶対手前に表示されるようにする。

    m_indicator_list = null;
  }

  function open() {
    layer.visible = true;
    frame_w = NOTICE_DIALOG_SIZE_W;
    frame_h = NOTICE_DIALOG_SIZE_H;
    frame_x = -frame_w/2;
    frame_y = -frame_h/2;
    frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);
    frame.open();

    local guideKey = "GuideBody__CLOSE";

/*
    m_guide = ::g_menu_guide_manager.push_create(layer, 
                                                 guideKey, 
                                                 frame_x + frame_w/2,
                                                 frame_y + frame_h, 
                                                 true  // 横方向は中心基準で配置
                                                 );
*/
  }

  function close() {
    for (local no = 0; no < m_indicator_list.len(); no++) {
      m_indicator_list[no].visible = false;
    }
/*
    if (m_guide) {
      ::g_menu_guide_manager.pop_delete(m_guide);
      m_guide = null;
    }
*/
    frame.close();
    frame = null;
    layer.visible = false;
  }

  function print(_string_array) {
    local height   = this._create_indicator(_string_array);
    local last_x   = frame_x;
    local center_y = frame_y + height/2;
    for (local no = 0; no < m_indicator_list.len(); no++) {
      m_indicator_list[no].top  = center_y - m_indicator_list[no].height/2;
      m_indicator_list[no].left = last_x;
      m_indicator_list[no].visible = true;
      last_x = m_indicator_list[no].right;
    }
  }

  function _create_indicator(_string_array) {
    local height = 0;
    m_indicator_list = [];
    for (local no = 0; no < _string_array.len(); no++) {
      local indicator = Indicator(layer, rsc.find(multi_font_path));
      m_indicator_list.append( indicator );
      m_indicator_list[no].print(_string_array[no]);
      if (height < m_indicator_list[no].height) {
        height = m_indicator_list[no].height;
      }
    }
    return height;
  }

};

// --

function _notice_dialog_force_quit_check(_is_session_wait_check)
{
  if (_is_session_wait_check) {
    return ::g_CommonSession && session_wait_check(true);
  }
  else {
    return ::g_CommonSession && (session_wait_check(true) == SessionWaitCheckResult.ACCEPT_INVITE_RESET);
  }
}

//----------------------------------------------------------------------
// 汎用シーケンス
// （リザルトダイアログ ： 閉じる）
// timeout : 0でtimeout無し
//----------------------------------------------------------------------
function result_dialog_overlap(overlapObj, noticeKey, code_0_string=null, timeout=0, is_session_wait_check=true, layerFolder = null)
{
	local string = get_notice_string(noticeKey, code_0_string);
	return result_dialog_overlap_by_string(overlapObj, string, timeout, is_session_wait_check, layerFolder);
}

function result_dialog_overlap_by_string(_overlapObj, _string, timeout=0, is_session_wait_check=true, layerFolder = null)
{
printf("++++++++++++ result_dialog_overlap() start \n");
	if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
		return true;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local bSePausing = ::g_menu_sound.is_pause();

	if (bSePausing) 
		::g_menu_sound.pause(false);

	// ダイアログ生成
	local dialog = NoticeDialog(_overlapObj, layerFolder);
	dialog.init();
	dialog.open_by_string(_string, "GuideBody__CLOSE");

	local timer = timeout;
	while (true)
	{
		if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
			break;
		
		if (timeout) timer --;
		if (0 > timer) break;
		
		if (input.keyPressed(KEY.A)) 
		{
			break;
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	::g_menu_sound.on_back();

	dialog.close();

	dialog = null;

	if (bSePausing) 
		::g_menu_sound.pause(true);

printf("++++++++++++ result_dialog_overlap() end \n");
	return true;
}

function result_dialog_msg(noticeMsg, timeout=0, is_session_wait_check=true)
{
	return result_dialog_overlap_by_string(null, noticeMsg, timeout, is_session_wait_check);
}

function result_dialog(noticeKey, code_0_string=null, timeout=0, is_session_wait_check=true, layerFolder = null, control_input = null)
{
	return result_dialog_overlap(null, noticeKey, code_0_string, timeout, is_session_wait_check, layerFolder);
}

//----------------------------------------------------------------------
// 汎用シーケンス
// （待ちダイアログ ： キャンセル）
// get_terminate_function : 待ち解除関数のポインタ(引数無し)。
// cancel_function        : キャンセル時に呼ばれる関数のポインタ(引数無し)
//                          (キャンセルありの場合のみ)
//----------------------------------------------------------------------
function waiting_dialog_overlap(overlapObj, get_terminate_function, noticeKey, code_0_string=null, can_cancel=true, cancel_function=null, is_session_wait_check=true, layerFolder = null)
{
printf("------------ waiting_dialog_overlap() start \n");
	if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
		return true;

	local terminate = false;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local bSePausing = ::g_menu_sound.is_pause();

	if (bSePausing) 
		::g_menu_sound.pause(false);

	local guidKey = "GuideBody__NULL_DUMMY";//null
	if (can_cancel) 
		guidKey = "GuideBody__CANCEL";

	// ダイアログ生成
	local dialog = NoticeDialog(overlapObj, layerFolder);
	dialog.init();
	dialog.open_by_string(
			dialog.ConvNoticeMsg(noticeKey, code_0_string), 
			guidKey
	);

	for (;;) 
	{
		if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
			break;
		
		if (get_terminate_function && get_terminate_function()) 
		{
			terminate = true;
			break;
		}
		
		if (can_cancel && input.keyPressed(KEY.B)) 
		{
			cancel_function();
			break;
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (terminate) 
		::g_menu_sound.on_enter();
	else
		::g_menu_sound.on_back();

	// SE再生
	::g_menu_sound.on_back();

	dialog.close();

	dialog = null;

	if (bSePausing) 
		::g_menu_sound.pause(true);

printf("------------ waiting_dialog_overlap() end \n");
	return terminate;
}

function waiting_dialog(get_terminate_function, noticeKey, code_0_string=null, can_cancel=true, cancel_function=null, is_session_wait_check=true, layerFolder = null)
{
	return waiting_dialog_overlap(null, get_terminate_function, noticeKey, code_0_string, can_cancel, cancel_function, is_session_wait_check, layerFolder);
}

//----------------------------------------------------------------------
// 汎用シーケンス
// （確認ダイアログ ： はい／いいえ）
//----------------------------------------------------------------------
function confirm_dialog_overlap(overlapObj, noticeKey, code_0_string=null, is_session_wait_check=true, guide_type=null, layerFolder = null, get_terminate_function = null)
{
	local string = get_notice_string(noticeKey, code_0_string);
	return confirm_dialog_overlap_by_string(overlapObj, string, is_session_wait_check, guide_type, layerFolder, get_terminate_function);
}

function confirm_dialog_overlap_by_string(overlapObj, _string, is_session_wait_check=true, guide_type=null, layerFolder = null, get_terminate_function = null)
{
printf("############ confirm_dialog_overlap() start \n");
	if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
		return false;

	local exit_yes = false;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local bSePausing = ::g_menu_sound.is_pause();

	if (bSePausing) 
		::g_menu_sound.pause(false);

	local guideKey = "GuideBody__YES_NO";
	if (guide_type) 
		guideKey = guide_type;

	// ダイアログ生成
	local dialog = NoticeDialog(overlapObj, layerFolder);
	dialog.init();
	dialog.open_by_string(_string, guideKey);

	for (;;) 
	{
		if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
			break;
		
		if (get_terminate_function && get_terminate_function()) 
			break;
		
		if (input.keyPressed(KEY.B)) 	// キャンセル優先
		{
			break;
		}
		else 
		if (input.keyPressed(KEY.A)) 
		{
			exit_yes = true;
			break;
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (exit_yes) 
		::g_menu_sound.on_enter();
	else
		::g_menu_sound.on_back();

	dialog.close();

	dialog = null;

	if (bSePausing) 
		::g_menu_sound.pause(true);

printf("############ confirm_dialog_overlap() end \n");
	return exit_yes;
}

function confirm_dialog_msg(overlapObj, noticeMsg, is_session_wait_check=true, guide_type=null)
{
printf("############ confirm_dialog_msg() start \n");
	if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
		return false;

	local exit_yes = false;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	local bSePausing = ::g_menu_sound.is_pause();

	if (bSePausing) 
		::g_menu_sound.pause(false);

	local guideKey = "GuideBody__YES_NO";
	if (guide_type) 
		guideKey = guide_type;

	// ダイアログ生成
	local dialog = NoticeDialog(overlapObj);
	dialog.init();
	dialog.open_by_string(
			noticeMsg, 
			guideKey
	);

	for (;;) 
	{
		if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
			break;
		
		if (input.keyPressed(KEY.B)) 	// キャンセル優先
		{
			break;
		}
		else 
		if (input.keyPressed(KEY.A)) 
		{
			exit_yes = true;
			break;
		}
		// 1フレーム休む
		wait(0);
	}

	// SE再生
	if (exit_yes) 
		::g_menu_sound.on_enter();
	else
		::g_menu_sound.on_back();

	dialog.close();

	dialog = null;

	if (bSePausing) 
		::g_menu_sound.pause(true);

printf("############ confirm_dialog_msg() end \n");
	return exit_yes;
}

function confirm_dialog(noticeKey, code_0_string=null, is_session_wait_check=true, guide_type=null, layerFolder = null, get_terminate_function = null)
{
	return confirm_dialog_overlap(null, noticeKey, code_0_string, is_session_wait_check, guide_type, layerFolder, get_terminate_function);
}

//----------------------------------------------------------------------
// 汎用シーケンス
// （確認ダイアログ ： リトライ／キャンセル）
//----------------------------------------------------------------------
function retry_dialog_overlap(overlapObj, noticeKey, code_0_string=null, is_session_wait_check=true)
{
	return confirm_dialog_overlap(overlapObj, noticeKey, code_0_string, is_session_wait_check, "GuideBody__RETRY_CANCEL");
}

function retry_dialog(noticeKey, code_0_string=null, is_session_wait_check=true)
{
	return confirm_dialog_overlap(null, noticeKey, code_0_string, is_session_wait_check, "GuideBody__RETRY_CANCEL");
}

//----------------------------------------------------------------------
// 汎用シーケンス
// （選択肢付きダイアログ）
//----------------------------------------------------------------------
function select_dialog_create(index_or_key, param)
{
  local overlapObj = SelectNoticeDialogOverlap(index_or_key, param);
  local dialog = NoticeDialog(overlapObj);
  dialog.init();

  return dialog;
}

function select_dialog_poll(dialog, input, exit_itemKey=null, is_session_wait_check=true, cancel_key=null)
{
  local overlapObj = dialog.overlapObj;
  local itemKey = overlapObj.get_current_itemKey();
  local poll_result;
  local is_exit = false;

  if ( ::_notice_dialog_force_quit_check(is_session_wait_check) ) {
    itemKey = null;	// キャンセル時、itemKey : null
    is_exit = true;
  }

  if (cancel_key && input.keyPressed(cancel_key)) { // キャンセル優先
    itemKey = null;	// キャンセル時、itemKey : null
    is_exit = true;
  }
  else if ( poll_result = overlapObj.poll_select() ) {
    if ( itemKey == overlapObj.get_current_itemKey() ) {
      is_exit = true;
    }
  }

  if ( is_exit && ( null == itemKey ) ) {
    ::g_menu_sound.on_back(); // 決定音はpoll_select内で発行されるので、キャンセル音のみ発行
  }

  return {itemKey = itemKey, exit = is_exit};
}

function select_dialog(index_or_key, param, exit_itemKey=null, is_session_wait_check=true, can_cancel=true)
{
printf("============ select_dialog() start \n");
	if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
		return null;

	local bSePausing = ::g_menu_sound.is_pause();

	if (bSePausing) 
		::g_menu_sound.pause(false);

	local select_dialog = ::select_dialog_create(index_or_key, param);
	select_dialog.open();

	local itemKey = null;
	while (true) {
		local result = ::select_dialog_poll(select_dialog, ::g_input, exit_itemKey, is_session_wait_check, can_cancel ? KEY.B : null);
		itemKey = result.itemKey;
		if (result.exit)
			break;

		wait(0);
	}

	select_dialog.close();

	if (bSePausing) 
		::g_menu_sound.pause(true);

printf("============ select_dialog() end \n");
	return itemKey;
}

function create_notice_dialog(_noticeKey)
{
  local dialog = NoticeDialog();
  dialog.init();
  dialog.open_by_string(dialog.ConvNoticeMsg(_noticeKey, null), null);

  return dialog;
}

function get_notice_string(noticeKey, code_0_string=null)
{
	local dialog = NoticeDialog();
	dialog.init();
    local message_string = dialog.ConvNoticeMsg(noticeKey, code_0_string);

    return message_string;
}

// ----

function letsbuy_dialog_overlap_by_string(_overlapObj, _string, _guideKey, timeout=0, is_session_wait_check=true, with_motion = false)
{
  printf("++++++++++++ letsubuy_dialog_overlap() start \n");
  local game_exit = false;
  local input = ::g_input; // パッド入力
  local bSePausing = ::g_menu_sound.is_pause();
  local pad_id = null;

  local layer = null;
  local motion = null;
  if (with_motion) {
    local config = ::util_load_config( conv_path("config/title_lets_buy.psb", ::get_package_dev_id()) );
    layer = ScaledLayer();
    local rsc = Resource();
    local basename = ::get_item_string( config["motion_basename"] );
    local motion_path = conv_path( "motion/" + basename + ".psb", ::get_package_dev_id() );
    rsc.load(motion_path);
    while (rsc.loading)
      wait(0);

    layer.registerMotionResource( rsc.find(motion_path) );
    motion = Motion(layer);
    motion.chara  = config["motion_chara"];
    motion.motion = config["motion_label"];
    motion.visible = true;
    layer.visible = true;
  }

  if (bSePausing) 
    ::g_menu_sound.pause(false);

  // ダイアログ生成
//  local guide_handle = null;
  local dialog = null;
  if (with_motion) {
/*
    guide_handle = ::g_menu_guide_manager.push_create(layer, 
                                                      _guideKey, 
                                                      SCREEN_XSIZE/2*0.8,
                                                      SCREEN_YSIZE/2*0.8,
                                                      false
                                                      );
*/
  }
  else {
    dialog = NoticeDialog(_overlapObj);
    dialog.init();
    dialog.open_by_string(_string, _guideKey);
  }

  wait(15); // 入力禁止期間

  local result = LetsBuyDialogResult.CANCEL;
  local timer = timeout;
  while (true) {
    if ( ::_notice_dialog_force_quit_check(is_session_wait_check) )
      break;
		
    if (timeout) timer --;
    if (0 > timer)
      break;
		
    if (input.keyPressed(KEY.B)) {
      break;
    }
    else if ( input.keyPressed(KEY.A) && with_motion ) {
      result = LetsBuyDialogResult.DECIDE;
      break;
    }
    else if ( input.keyPressed(KEY.X) ) {
      pad_id = ::util_get_start_pad_id(KEY.X);
      result = LetsBuyDialogResult.TRY_PURCHASE;
      break;
    }

    wait(0); // 1フレーム休む
  }

  ::g_menu_sound.on_back(); // SE再生

  if (dialog)
    dialog.close();
  dialog = null;

/*
  if (guide_handle) {
    ::g_menu_guide_manager.pop_delete(guide_handle);
    guide_handle = null;
  }
*/

  if (bSePausing) 
    ::g_menu_sound.pause(true);

  printf("++++++++++++ letsubuy_dialog_overlap() end, result=%s \n", result);
  return { result = result, pad_id = pad_id};
}


function letsbuy_dialog(_noticeKey, _guideKey = null, _with_motion = false)
{
  local string = get_notice_string(_noticeKey, null);
  if ( null == _guideKey)
    _guideKey =  "GuideBody__LETS_BUY";
  local result = letsbuy_dialog_overlap_by_string(null, string, _guideKey, 0, true, _with_motion);
  if ( LetsBuyDialogResult.TRY_PURCHASE == result.result ) {
    ::util_buy_full_game( result.pad_id );
    return ::util_is_trial_version() ? LetsBuyDialogResult.CANCEL : LetsBuyDialogResult.PURCHASED;
  }
  else 
    return result.result;
}
