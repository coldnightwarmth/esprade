//----------------------------------------------------------------------
// テスト ： メニュー用input（IntegratedInput）
//----------------------------------------------------------------------

function test_input()
{

	// 必要なリソースをロード
	local font_path = conv_path(MENU_MULTI_FONT_PATH);
	local rsc = Resource();
	rsc.load(
			font_path 
	);
	while (rsc.loading)
		wait(0);

	// レイヤを作成
	local layer = ScaledLayer();
	layer.smoothing = true; // レイヤスムージング

	// msgIdインジケーター作成
	local indicator = Indicator(layer, rsc.find(font_path));
	// msgIdインジケーター表示位置を決定
	indicator.setCoord(0,0);
	// msgIdインジケーター文字列
	indicator.print("-1");
	// msgIdインジケーター表示
	indicator.visible = true;

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;

	for (;;) {
		if (input.keyPressed(KEY.B)) {
			break;
		}
		// getStick()の内容を表示
		indicator.print("IntegratedInput::getStick() is " + input.getStick().tostring());
		indicator.setCoord(- indicator.width / 2, 0);
		// 1フレーム休む
		wait(0);
	}

}


// テスト実行
test_input();

// 関数定義をメモリから消去
test_input = null;

