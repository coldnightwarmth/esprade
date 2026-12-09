//----------------------------------------------------------------------
// テスト ： メニューアイテム説明
//----------------------------------------------------------------------

function test_menu_info()
{

	// 必要なリソースをロード
	local font_path = conv_path(MENU_MULTI_FONT_PATH);
	local menu_info_path = ::get_config_menu_info_path();
	local rsc = Resource();
	rsc.load(
			font_path,
			menu_info_path
	);
	while (rsc.loading)
		wait(0);

	// 
	local keys = rsc.find(menu_info_path).root.message.keys();
/*	local keys = [];
	local message = rsc.find(menu_info_path).root.message;
	foreach (key, val in message) 
		keys.append(key);
*/

	// レイヤを作成
	local layer = ScaledLayer();
	layer.smoothing = true; // レイヤスムージング

	// msgKeyインジケーター作成
	local indicator = Indicator(layer, rsc.find(font_path));
	// msgKeyインジケーター表示位置を決定
	indicator.setCoord(System.getScreenBounds().left, 0);
	// msgKeyインジケーター文字列
	indicator.print("-1");
	// msgKeyインジケーター表示
	indicator.visible = true;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	// メニューアイテム説明フレーム生成
	local frame = MenuInfoFrame();
	frame.init();

	// 開く
	frame.open();

	// メッセージ表示テスト
	local index = 0;
	frame.set(keys[index]);
	indicator.print(format("%03d : %s", index, keys[index]));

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
		else
		if (input.keyPressed(KEY.DOWN)) {
			adding = 1;
		}
		if (0 != adding) {
			for (;;) {
				newIndex += adding;
				if (newIndex < 0) {
					newIndex = keys.len() - 1;
				}
				else 
				if (newIndex > keys.len() - 1) {
					newIndex = 0;
				}
				// （条件を満たしたら更新終了）
				if (1) {
					break;
				}
			}
		}
		// indexが更新された？
		if (index != newIndex) {
			index = newIndex;
			frame.set(keys[index]);
			indicator.print(format("%03d : %s", index, keys[index]));
		}
		frame.draw();
		// 1フレーム休む
		wait(0);
	}

	frame.close();

//	flame = null;

	// 

}


// テスト実行
test_menu_info();

// 関数定義をメモリから消去
test_menu_info = null;

