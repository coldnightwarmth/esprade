//----------------------------------------------------------------------
// テスト ： Fontアイコン（外字）
//----------------------------------------------------------------------

function test_font_icon()
{

	// 必要なリソースをロード
	local icon_code_path = conv_path(CONFIG_FONT_ICON_CODE_PATH);
	local rsc = Resource();
	rsc.load(
			icon_code_path
	);
	while (rsc.loading)
		wait(0);

	// レイヤを作成
	local layer = ScaledLayer();
	layer.smoothing = true; // レイヤスムージング

	// パッド入力
/*	local inputHub = InputHub();
	local input = inputHub.inputAt(0);
*/
	local input = ::g_input;


	// 
	local caption = [
			"Multi Font\n\n",
			"Ascii Font\n\n",
	];
	local msg_string = "";
	local str = "";
	local icon_code = rsc.find(icon_code_path).root.icon_code;
	foreach (i, code in icon_code) 
	{
		str = msg_string + code;
		msg_string = str;
		if (!(i % 16)) 
		{
			str = msg_string + "\n";
			msg_string = str;
		}
	}
	


	// ダイアログ生成
	local dialog = NoticeDialog();
	dialog.init();

	// メッセージ表示テスト
	local index = 0;
	dialog.open_by_string(caption[index] + msg_string);

	for (;;) {
		if (input.keyPressed(KEY.B)) {
			break;
		}
		// キー入力に合わせてmsgIdを更新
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
					newIndex = caption.len() - 1;
				}
				else 
				if (newIndex > caption.len() - 1) {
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
			dialog.open_by_string(caption[index] + msg_string);
		}
		// 1フレーム休む
		wait(0);
	}

	dialog.close();

//	dialog = null;

}


// テスト実行
test_font_icon();

// 関数定義をメモリから消去
test_font_icon = null;

