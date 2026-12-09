//----------------------------------------------------------------------
// テスト ： 通知ダイアログ
//----------------------------------------------------------------------

function _test_notice_get_string(_keys, _index)
{
  local num = 0;
  foreach (key,value in _keys) {
    if (num++ == _index) {
      return ::get_item_string(value);
    }
  }
  return null;
}

function _test_notice_get_entry_num(_keys)
{
  local num = 0;
  foreach (key,value in _keys) {
    num++;
  }
  return num;
}

function test_notice()
{

	// 必要なリソースをロード
	local font_path = conv_path(MENU_MULTI_FONT_PATH);
	local notice_path = ::get_config_notice_path();
	local rsc = Resource();
	rsc.load(
			font_path,
			notice_path
	);
	while (rsc.loading)
		wait(0);

	// 
	local keys = rsc.find(notice_path).root.message;
    local keys_len = ::_test_notice_get_entry_num(keys);
	local indicator_x = -SCREEN_XSIZE/2*3/4*0.85;
	local indicator_y =  SCREEN_YSIZE/2/2;

	// レイヤを作成
	local layer = ScaledLayer();
	layer.smoothing = true; // レイヤスムージング

	// msgKeyインジケーター作成
	local indicator = Indicator(layer, rsc.find(font_path));
	// msgKeyインジケーター表示位置を決定
	indicator.setCoord(indicator_x, indicator_y);
	// msgKeyインジケーター文字列
	indicator.print("-1");
	// msgKeyインジケーター表示
	indicator.visible = true;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	// ダイアログ生成
	local dialog = NoticeDialog();
	dialog.init();

	// メッセージ表示テスト
	local index = ::getItemKey("test_notice_index", 0);
    local str = ::_test_notice_get_string(keys, index)
	dialog.open(str);
	indicator.print(format("%03d : %s", index, str));
	// (popupダイアログ)
	popup_dialog(str);

	for (;;) {
		if (input.keyPressed(KEY.B)) {
			break;
		}
		// キー入力に合わせてindexを更新
		local newIndex = index;
		local adding = 0;
		if (input.keyPressed(KEY.UP)) {
			adding = -1;
		}
		else if (input.keyPressed(KEY.DOWN)) {
			adding = 1;
		}
		else if (input.keyPressed(KEY.LEFT)) {
			adding = -10;
		}
		else if (input.keyPressed(KEY.RIGHT)) {
			adding = 10;
		}
		else if (input.keyPressed(KEY.L)) {
			adding = -100;
		}
		else if (input.keyPressed(KEY.R)) {
			adding = 100;
		}
		if (0 != adding) {
			for (;;) {
				newIndex += adding;
				if (newIndex < 0) {
					newIndex = keys_len - 1;
				}
				else 
				if (newIndex > keys_len - 1) {
					newIndex = 0;
				}
				// （条件を満たしたら更新終了）
				if (1) {
					break;
				}
			}
		}
		// msgIdが更新された？
		if (index != newIndex) {
			index = newIndex;
			dialog.close();
            local str = ::_test_notice_get_string(keys, index);
			dialog.open(str);
			indicator.print(format("%03d : %s", index, str));
			// (popupダイアログ)
			popup_dialog(str);
		}
		// 1フレーム休む
		wait(0);
	}

	dialog.close();

//	dialog = null;

	::setItemKey("test_notice_index", index);
}


// テスト実行
test_notice();

// 関数定義をメモリから消去
test_notice = null;

