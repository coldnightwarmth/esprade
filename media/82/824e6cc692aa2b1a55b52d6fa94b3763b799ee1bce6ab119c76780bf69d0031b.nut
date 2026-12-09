//----------------------------------------------------------------------
// Popupダイアログ
//----------------------------------------------------------------------

// NetworkModuleなどのcallback内からも呼べるように
// 別スレッドで駆動させる


class PopupDialog extends NoticeDialog
{
	closed = null;
	move_count = null;

	menu_info_top = null;
	frame_opacity = null;

	frameCount = null;

	msg = null;
	thread_func = null;

	static move_w = POPUP_DIALOG_SIZE_W + DIALOG_BASE_SIZE * 2;
	static move_h = POPUP_DIALOG_SIZE_H + DIALOG_BASE_SIZE * 2;

	// 配置情報
	static POS_VX = 1;	// -1:左 1:右
	static POS_VY = 1;	// -1:上 1:下

	// menu_infoのおおよそのtop
	static MENU_INFO_TOP = 310;

	static FRAME_OPACITY = 255;

	// ----------------------------------
	// コンストラクタ
	//
	// override
	// ----------------------------------
	constructor(_multi_popup=false)
	{
		::NoticeDialog.constructor();

		console_prohibition_w = 0;

		menu_info_top = MENU_INFO_TOP;
		frame_opacity = FRAME_OPACITY;

		// 複数表示時
		if (_multi_popup) 
		{
			thread_func = multi_popup_thread_func;
		}
	}

	//------------------------------
	// レイヤを作成
	// 
	// override
	//------------------------------
	function _create_layer(_menu_layerFolder=null)
	{
		if (layer) return;

		// レイヤを作成
		layer = LayerEx(_menu_layerFolder);	// (座標アニメ付き 拡張レイヤー)
		layer_scale = set_layer_scale(layer);	// （将来的には廃止）
		// レイヤスムージング
		layer.smoothing = true;

		layer.visible = false;
	}

	//------------------------------
	// layer.setOffset()のラッパー
	// 
	// override
	//------------------------------
	function set_layer_offset(_x, _y)
	{
		layer.setExOffset(_x, _y);
	}

	//------------------------------
	// ダイアログのRectを返す
	// 
	// override
	//------------------------------
	function get_frame_rect()
	{
		local frame_rect = Rect();
		frame_rect.setWidth(frame_w + DIALOG_EDGE_SIZE * 2);
		frame_rect.setHeight(frame_h + DIALOG_EDGE_SIZE * 2);
		frame_rect.setCoord(
				(frame_x - DIALOG_EDGE_SIZE) + coord.x, 
				(frame_y - DIALOG_EDGE_SIZE) + coord.y
	);

		return frame_rect;
	}

	// ----------------------------------
	// _update_coord()用のscreen_boundsの取得
	// 
	// override
	// ----------------------------------
	function _get_screen_bounds_4_update_coord() 
	{
		local _bounds = ::DlgMenuFrameBase._get_screen_bounds_4_update_coord();

		// 配置(下)の場合は、menu_infoに被らない位置にする
		if (POS_VY > 0) 
			_bounds.bottom = menu_info_top;

		return _bounds;
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function calcCoord()
	{
		// layer移動でまかなう。

		if (!coord) 
			coord = Coord();

		// 確実に画面外の座標を設定
		coord.x = 1920 / 2;
		coord.y = 1080 / 2;

		if (POS_VX < 0) coord.x *= -1;
		if (POS_VY < 0) coord.y *= -1;

		// 表示座標の更新(領域内への補正付き)
		_update_coord();

		// (ココまでの処理で表示完了時のlayer位置が決定した)

//		printf("coord.x : %d, layer.coordX : %d\n", coord.x, layer.coordX);
//		printf("coord.y : %d, layer.coordY : %d\n", coord.y, layer.coordY);
		coord.x = layer.coordX;		// 拡張レイヤの機能
		coord.y = layer.coordY;		// 拡張レイヤの機能

		// 画面外へ配置

		local out_x = move_w / 2;
		if (POS_VX < 0) 
			out_x *= -1;

		layer.setCoord(coord.x + out_x, coord.y);	// 拡張レイヤの機能

		// 移動カウント 初期化
		move_count = 0;
	}

	//------------------------------
	// 
	//------------------------------
	function animateCoord()
	{
		local x = coord.x;
		local y = coord.y;

		y += move_h * move_count * (- POS_VY);

		layer.animateCoord(x, y, 10, 0);	// 拡張レイヤの機能

		// 移動カウント 更新
		move_count ++;
	}

	//------------------------------
	// 初期化
	//
	// override
	//------------------------------
	function init() 
	{
		// コンソール行間ドット
		local console_space = 5;
		// コンソールの横幅を禁則分だけ右に延長
//		console_prohibition_w = CONSOLE_PROHIBITION_WIDTH;

		// コンソールを作成
		local font = rsc.find(multi_font_path);
		console = Console(layer, font, POPUP_DIALOG_SIZE_W + console_prohibition_w, POPUP_DIALOG_SIZE_H);
		console.setCoord(- (console.width - console_prohibition_w) / 2, - console.height / 2);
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
	// 
	//------------------------------
	function set_msg(msg_string) 
	{
		msg = msg_string;

		// popupマジ見落とす
		printf("popup_dialog : set_msg\n");
		printf("%s", msg);
		printf("\n");

		// コンソールに文字列を表示する
		console.clear();
		console.makeEmpty();	// 文字列を空に。print()は文字列を追加する
		console.print(msg);

	}

	function set_msgKey(noticeKey, code_0_string=null) 
	{
		set_msg( ConvNoticeMsg(noticeKey, code_0_string) );
	}

	//------------------------------
	// 
	//------------------------------
	function start()
	{
		// 複数表示時
		if (thread_func) 
		{
			fork(thread_func.bindenv(this));
			thread_func = null;
		}
	}

	//------------------------------
	// ダイアログを開く
	//------------------------------
	function open() 
	{
//		::g_menu_nowloading.visible(false);

		// ダイアログ枠を作成。
		local chara = "popup";
		frame = DialogFrame(layer, chara, "stand", frame_x, frame_y, frame_w, frame_h, frame_opacity);

		calcCoord();

		layer.visible = true;

		// 移動アニメ (0回目：画面外からIN)
		animateCoord();

		// frameカウント
		frameCount = FrameCount();

		// ダイアログ枠 表示開始。
		frame.open();

		console.visible = true;

	}

	//------------------------------
	// ダイアログを閉じる
	//
	// override
	//------------------------------
	function close() 
	{
//		::g_menu_nowloading.visible(true);

		if (!frame) return;

		// ダイアログ表示期間の最低保証
		local remainCount = POPUP_DIALOG_WARRANTY_TIME - frameCount.count;
		if (remainCount > 0) 
			wait(remainCount-1);

		// コンソール非表示
		console.visible = false;
		console.clear();

		// コンソール消去
//		console = null;

		// ダイアログ枠 閉じる
		frame.close();	// （モーションが破棄される）

		// ダイアログ枠 消去
		frame = null;

		layer.visible = false;

		closed = true;
	}

	//------------------------------
	// 複数表示時の制御thread
	//------------------------------
	function multi_popup_thread_func()
	{
		local dialog_count;

		dialog_count = s_PopupDialogCount;

		open();

		while (1) 
		{
			// ダイアログが追加されたら移動アニメ
			if (dialog_count != s_PopupDialogCount) 
				animateCoord();

			dialog_count = s_PopupDialogCount;

			// ダイアログ表示期間の最低保証 をチェック
			local remainCount = POPUP_DIALOG_WARRANTY_TIME - frameCount.count;
			if (remainCount <= 0) 
				break;

			// 
			local over_num = s_PopupDialogList.len() - s_PopupDialogNumMax;
			if (over_num > 0) 
			{
				local need_end = false;
				foreach (i, obj in s_PopupDialogList) 
				{
					if (obj == this && i < over_num) 
					{
						need_end = true;
						break;
					}
				}
				if (need_end) 
					break;
			}

			wait(0);
		}

		close();

		// exit(0);
	}

	//------------------------------
	// ダイアログが閉じたか？
	// (複数表示時の場合では制御threadの終了も兼ねる)
	//------------------------------
	function is_closed()
	{
		return (closed == true);
	}

};


class PopupInfo 
{
	noticeKey = null;
	code_0_string = null;
	time = null;

	constructor(_noticeKey, _code_0_string, _time)
	{
		noticeKey = _noticeKey;
		code_0_string = _code_0_string;
		time = _time;
	}
}

s_PopupInfoQueue <- null;
s_PopupDialogFlag <- null;
s_PopupDialogNumMax <- null;
s_PopupDialogList <- null;
s_PopupDialogCount <- null;
s_PopupDialogThread <- null;
s_PopupDialogDeleteThread <- null;

const POPUP_DIALOG_NOTIFY_START = "popup_dialog_noify_start";
const POPUP_DIALOG_NOTIFY_END   = "popup_dialog_noify_end";

function PopupDialogThreadFunc()
{
	while (1) 
	{
		if (s_PopupInfoQueue.len()) 
		{
			// メッセージを取り出す
			local popupInfo = s_PopupInfoQueue[0];
			s_PopupInfoQueue[0] = null;
			s_PopupInfoQueue.remove(0);

			// ダイアログを生成
			s_PopupDialogCount ++;
			s_PopupDialogList.append( PopupDialog((s_PopupDialogNumMax > 1)) );
			s_PopupDialogList.top().init();
			s_PopupDialogList.top().set_msgKey(
					popupInfo.noticeKey, 
					popupInfo.code_0_string
			);

			if (s_PopupDialogNumMax == 1) 
			{
				// ダイアログを開く
				s_PopupDialogList.top().open();
				// ダイアログを閉じる
				s_PopupDialogList.top().close();
				s_PopupDialogList.remove(0);
				wait(0);
			}
			else 
			{
				// ダイアログthread開始
				s_PopupDialogList.top().start();
				wait(0);
				// (ダイアログ最大数を下回るまで待つ)
				while (s_PopupDialogList.len() >= s_PopupDialogNumMax) 
					wait(0);
			}
		}
		else
		{
			s_PopupDialogFlag = false;
			notify(POPUP_DIALOG_NOTIFY_END);
			wait(POPUP_DIALOG_NOTIFY_START);
		}
	}
	exit(0);
}

function _recursive_tail_call__PopupDialogDelete() 
{
	if (! s_PopupDialogList.len()) 
		return 0;
	if (! s_PopupDialogList[0].is_closed()) 
		return s_PopupDialogList.len();
	
	s_PopupDialogList.remove(0);
	
	return _recursive_tail_call__PopupDialogDelete();
}

function PopupDialogDeleteThreadFunc()
{
	local count_old = 0;

	while (1) 
	{
		// 閉じ終わった分を削除
		_recursive_tail_call__PopupDialogDelete();
/*
		if (count_old != s_PopupDialogList.len()) 
		{
			printf("s_PopupDialogList.len() : %d -> %d\n", count_old, s_PopupDialogList.len());
			count_old = s_PopupDialogList.len();
		}
*/
		wait(0);
	}
	exit(0);
}

// popupダイアログの表示登録
function popup_dialog(noticeKey, code_0_string=null)
{
	local popupInfo = 
	s_PopupInfoQueue.append( PopupInfo(noticeKey, code_0_string, 0) );
	notify(POPUP_DIALOG_NOTIFY_START);
	s_PopupDialogFlag = true;
}

// popupダイアログの表示登録（時間指定版）
function popup_dialog_time(noticeKey, code_0_string=null, time=NOTICE_DIALOG_TIMEOUT)
{
	local popupInfo = 
	s_PopupInfoQueue.append(PopupInfo(noticeKey, code_0_string, time));
	notify(POPUP_DIALOG_NOTIFY_START);
	s_PopupDialogFlag = true;
}

// いらんと思うけど・・・
function wait_popup_dialog()
{
	wait(POPUP_DIALOG_NOTIFY_END);
}

// ダイアログが表示中かどうかを外部からチェックする
function check_popup_dialog()
{
	return( s_PopupDialogFlag );
}


// 初期化
function init_popup_dialog()
{
	local dialog_num_max = 3;

	s_PopupInfoQueue = [];
	s_PopupDialogFlag = false;
	s_PopupDialogNumMax = dialog_num_max;
	s_PopupDialogList = [];
	s_PopupDialogCount = 0;
	s_PopupDialogThread = fork(PopupDialogThreadFunc);
	if (s_PopupDialogNumMax > 1) 
		s_PopupDialogDeleteThread = fork(PopupDialogDeleteThreadFunc);
}

