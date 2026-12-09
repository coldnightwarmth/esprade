//----------------------------------------------------------------------
// stateセーブデータ ロード時の確認ダイアログ overlapオブジェクト
//----------------------------------------------------------------------

class BackupStatedataConfirmOverlap extends NoticeDialogOverlapBase
{
	indicatorList = null;
	separatorList = null;
	subitemList0 = null;
	subitemList1 = null;
	arrowList = null;

	font_w = null;
	font_h = null;

    static INDEX_LENGTH_MAX = 32*8;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_param) 
	{
		::NoticeDialogOverlapBase.constructor();

		param = _param;
		layout = get_layout(param);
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

		// 
		local str_separator = get_item_string( param["string"]["separator"], icon_code );
		local str_arrow     = get_item_string( param["string"]["arrow"], icon_code );
		local str_same      = _parent.ConvNoticeMsg(param["string"]["noticeKey"]["same"]);
		local str_differ    = _parent.ConvNoticeMsg(param["string"]["noticeKey"]["differ"]);

		// インジケーターを作成
		indicatorList = [];
		separatorList = [];
		subitemList0 = [];
		subitemList1 = [];
		arrowList = [];
		for (local i=0; i<layout.len(); i++) 
		{
			indicatorList.append(null);
			separatorList.append(null);
			subitemList0.append(null);
			subitemList1.append(null);
			arrowList.append(null);
			
			local item = _get_item(i);
			if (item == null) 
			{
				continue;
			}
			// 
			local str = _get_item_text(i);
			if( str != "" )
			{
				indicatorList[i] = Indicator(_parent.layer, font);
				indicatorList[i].print(str);
				if (font_h < indicatorList[i].height) 
					font_h = indicatorList[i].height;
			}
			// separator
			{
				separatorList[i] = Indicator(_parent.layer, font);
				separatorList[i].print(str_separator);
			}
			// 
			local subitem_param = _get_subitem_param(i);
			if (subitem_param) 
			{
				subitemList0[i] = Indicator(_parent.layer, font);
				if (subitem_param["index_0"] == subitem_param["index_1"]) 
				{
					subitemList0[i].print(str_same);
				}
				else 
				{
					switch (subitem_param["types"]) 
					{
					case 0:	// SUBITEMTYPE_LEVEL
						subitemList1[i] = Indicator(_parent.layer, font);
						arrowList[i]    = Indicator(_parent.layer, font);
						subitemList0[i].print(
								  subitem_param["index_0"].tostring() 
								+ get_item_string( subitem_param["form"][2], icon_code )
						);
						subitemList1[i].print(
								  subitem_param["index_1"].tostring() 
								+ get_item_string( subitem_param["form"][2], icon_code )
						);
						arrowList[i].print(str_arrow);
						break;
					case 1:	// SUBITEMTYPE_STRINGS
						subitemList1[i] = Indicator(_parent.layer, font);
						arrowList[i]    = Indicator(_parent.layer, font);
						subitemList0[i].print(
								get_item_string( subitem_param["form"][subitem_param["index_0"]], icon_code )
						);
						subitemList1[i].print(
								get_item_string( subitem_param["form"][subitem_param["index_1"]], icon_code )
						);
						arrowList[i].print(str_arrow);
						break;
					case 2:	// SUBITEMTYPE_ONLY_COMPARE
						subitemList0[i].print(str_differ);
						break;
					}
				}
			}
		}

	}

	//------------------------------
	// 表示に必要なサイズを設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_size(_parent) 
	{
		// 表示に必要なサイズを計算
		frame_w = _parent.frame_w;
		frame_h = (font_h + _parent.console.spaceY) * layout.len();
	}

	//------------------------------
	// 表示位置を設定
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function calc_coord(_parent) 
	{
		// インジケーターの表示位置を決定
		local y = _parent.frame_y;
		for (local i=0; i<layout.len(); i++) 
		{
			local x = _parent.frame_x;
			if (indicatorList[i]) {
				x += param["offset"]["text"];
				indicatorList[i].setCoord(x, y);
				x += indicatorList[i].width;
			}
			if (separatorList[i]) {
				x += param["offset"]["separator"];
				separatorList[i].setCoord(x, y);
				x += separatorList[i].width;
			}
			if (subitemList0[i]) {
				x += param["offset"]["index_0"];
				subitemList0[i].setCoord(x, y);
				x += this._calc_index_width(subitemList0[i]);
			}
			if (arrowList[i]) {
				x += param["offset"]["arrow"];
				arrowList[i].setCoord(x, y);
				x += arrowList[i].width;
			}
			if (subitemList1[i]) {
				x += param["offset"]["index_1"];
				subitemList1[i].setCoord(x, y);
				x += this._calc_index_width(subitemList1[i]);
			}
			
			y += font_h + _parent.console.spaceY;
		}
	}

	function _calc_index_width(_indicator) {
		local width = _indicator.width;
		if (width >= INDEX_LENGTH_MAX) {
			_indicator.setFontScaleX(INDEX_LENGTH_MAX/width);
			width = _indicator.width;
		}
		return width;
	}

	//------------------------------
	// 開く
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function open(_parent) 
	{
		// インジケーターを全て表示
		for (local i=0; i<layout.len(); i++) 
		{
			if (indicatorList[i]) 
				indicatorList[i].visible = true;
			if (separatorList[i]) 
				separatorList[i].visible = true;
			if (subitemList0[i]) 
				subitemList0[i].visible = true;
			if (arrowList[i]) 
				arrowList[i].visible = true;
			if (subitemList1[i]) 
				subitemList1[i].visible = true;
		}
	}

	//------------------------------
	// 閉じる
	// (NoticeDialogから呼ばれる)
	// override
	//------------------------------
	function close(_parent)
	{
		// インジケーターを全て非表示
		for (local i=0; i<layout.len(); i++) 
		{
			if (indicatorList[i]) 
				indicatorList[i].visible = false;
			if (separatorList[i]) 
				separatorList[i].visible = false;
			if (subitemList0[i]) 
				subitemList0[i].visible = false;
			if (arrowList[i]) 
				arrowList[i].visible = false;
			if (subitemList1[i]) 
				subitemList1[i].visible = false;
		}

		indicatorList = null;
		separatorList = null;
		subitemList0 = null;
		subitemList1 = null;
		arrowList = null;

		layer = null;
	}

};


