//----------------------------------------------------------------------
// メニュー操作ガイド
//----------------------------------------------------------------------


class GuideItem
{
	indicatorList = null;
	stringList = null;
	m_iconList = null;

	// 外部からは参照のみ可
	width  = null;
	height = null;
	left   = null;
	right  = null;
	top    = null;
	bottom = null;

	height_icon = null;
	height_text = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_parent, layer, itemKey) 
	{
		itemKey = this._check_replace_special_item(_parent, itemKey);

		if (!(itemKey in _parent.rsc.find(_parent.guide_parts_path).root.root))  {
			printf("\n\tGuideItem::contructor itemKey='%s' is not found!\n\n", itemKey); 
			return;
		}

//print("GuideItem ------------01\n");
		local codeList = _parent.rsc.find(_parent.icon_code_path).root.icon_code;
		local iconList = _parent.rsc.find(_parent.guide_parts_path).root.root[itemKey].icon;
		local text     = _parent.rsc.find(_parent.guide_parts_path).root.root[itemKey].text;
		local bCircleButtonIsDecide = SystemEtc.IsCircleButtonAssignedDecide();
		local bFontIcon = false;
		if (iconList && iconList[0] == FONT_ICON_CODE_0_TAG)
			bFontIcon = true;
//print("GuideItem ------------02\n");

		indicatorList = [];
		stringList = [];
		m_iconList = iconList;

		height_icon = 0;
		height_text = 0;

		// icon
		foreach (i, iconId in iconList) 
		{
			indicatorList.append(
					Indicator(layer, _parent.rsc.find(_parent.multi_font_path))
			);
			if (false == bCircleButtonIsDecide) 
			{
				switch (iconId)
				{
				case FontIconCodeIDs.CIRCLE:	// circle_button icon
					iconId = FontIconCodeIDs.CROSS;
					break;
				case FontIconCodeIDs.CROSS:	// cross_button icon
					iconId = FontIconCodeIDs.CIRCLE;
					break;
				case FontIconCodeIDs.CIRCLE__T:	// circle_button icon
					iconId = FontIconCodeIDs.CROSS__T;
					break;
				case FontIconCodeIDs.CROSS__T:	// cross_button icon
					iconId = FontIconCodeIDs.CIRCLE__T;
					break;
				}
			}
			stringList.append( (iconId > 0 ? codeList[iconId] : "") );
			local parts = indicatorList.top();
			parts.print( stringList.top() );
			if (height_icon < parts.height) 
				height_icon = parts.height;
		}
//print("GuideItem ------------03\n");
		// text
		{
			indicatorList.append(
					Indicator(layer, _parent.rsc.find(_parent.multi_font_path))
			);
			stringList.append( ::get_item_string(text) );
			local parts = indicatorList.top();
			parts.print( stringList.top() );
			height_text = parts.height;
		}
//print("GuideItem ------------04\n");

		width = 0;
		height = 0;
		foreach (i, parts in indicatorList) 
		{
//			parts.print( stringList[i] );
			width += parts.width;
			if (height < parts.height) 
				height = parts.height;
		}
//print("GuideItem ------------05\n");

		left   = 0;
		right  = width;
		top    = 0;
		bottom = height;

		setVisible(false);
	}

	function _check_replace_special_item(_parent, _itemKey) {
		local value = _parent.rsc.find(_parent.replace_path).root.guide;
		if ( _itemKey in value )
			_itemKey = value[_itemKey];

		if ("GuideParts__CHOICE_MENU_ITEM_AUTO_HV" == _itemKey) {
			_itemKey = ::is_menu_motion_vertical() ? "GuideParts__CHOICE_MENU_ITEM_VERTICAL" : "GuideParts__CHOICE_MENU_ITEM_HORIZONTAL";
		}
		return _itemKey;
	}

	//------------------------------
	// 表示座標 指定
	//------------------------------
	function setCoord(x, y) 
	{
		left   = x;
		right  = x + width;
		top    = y;
		bottom = y + height;

		local offset_x = 0;
		foreach (parts in indicatorList) 
		{
			parts.setCoord(
					x + offset_x,
					y + (height - parts.height) / 2
			);
			offset_x += parts.width;
		}

	}

	// 左の座標を再設定する
	function adjustCoord(_left) 
	{
		local itemNum = indicatorList.len();
		local r = indicatorList[itemNum-1].right;
		local last_w = indicatorList[0].left - r;
		for (local no = 0; no < itemNum - 1; no++) {
			// 右端の最後以外のindicatorを左の座標を基準に均等に再配置する
			local parts = indicatorList[no]; 
			local rate = (r - parts.left)/last_w.tofloat();
			local l = (r - _left)*rate + r;
			parts.setCoord( l, parts.top );
		}
		width  = r - _left;
		left   = _left;
		right  = _left + width;
	}

	function getCoordLeft() {
		return indicatorList[0].left; 
	}

	function getCoordRight() {
		return indicatorList[ indicatorList.len() - 1 ].right; 
	}

	function getCoordY() {
		return indicatorList[0].top - (height - indicatorList[0].height) / 2;
	}

	//------------------------------
	// 表示
	//------------------------------
	function setVisible(b) 
	{
		foreach (parts in indicatorList) 
		{
			parts.visible = b;
		}
	}

	// ----------------------------------
	// opacity
	// ----------------------------------
	function setOpacity(_opacity) 
	{
		local opa = _opacity.tointeger();
		if (opa <   0) opa =   0;
		if (opa > 255) opa = 255;
		foreach (i, parts in indicatorList) 
		{
			parts.fontColor = (parts.fontColor & ~0x000000ff) | opa;
			parts.print( stringList[i] );
		}
	}

	function isIncludeIcon(_checkIcons) 
	{
		local include = false;
		foreach (i, iconId in m_iconList) {
			for (local no = 0; no < _checkIcons.len(); no++) {
				if (iconId == _checkIcons[no]) {
					include = true;
					break;
				}
			} 
			if (include)
				break;
		}
		return include;
	}
};


class MenuGuide
{
	guideitemList = null;
	height = null;

	// 引数が長くなるので一時的に置く
	_parent = null;
	_layer  = null;

	// 共用
	static align_x     = 32;//64;//96;
	// 縦配置用
	static v_space_y     = 5;//10;
	// 横配置用
	static h_space_y     = 0;//10;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(__parent, __layer, itemKeyList, _right, _bottom, _right_is_center, _adjust_for_rect = false, _add_space_y = 0) 
	{
		guideitemList = [];

		// 引数が長くなるので一時的に置く
		_parent = __parent;
		_layer  = __layer;

		if (typeof(itemKeyList[0]) == "array") 
			height = _create_horizontally_multi(itemKeyList, guideitemList, _right, _bottom, _right_is_center, _adjust_for_rect, _add_space_y);
		else 
			height = _create_horizontally_unit(itemKeyList, guideitemList, _right, _bottom, _right_is_center);

		// 弱参照 終了
		_parent = null;
		_layer  = null;

	}

  function _check_and_exchange_parts_layout(_guideitemList) {
    if ( SystemEtc.isNeedExchangeCircleAndCrossButtonLayout() ) {
      this._check_and_exchange_circle_and_cross(_guideitemList);
    }
  }

  function _check_and_exchange_circle_and_cross(_guideitemList) {
    local include_circle_index = null;
    local include_cross_index  = null;
    for (local no = 0; no < _guideitemList.len(); no++) {
      local item = _guideitemList[no];
      if (item) {
        if (item.isIncludeIcon([FontIconCodeIDs.CIRCLE, FontIconCodeIDs.CIRCLE__T])) {
          include_circle_index = no;
        }
        else if (item.isIncludeIcon([FontIconCodeIDs.CROSS, FontIconCodeIDs.CROSS__T])) {
          include_cross_index = no;
        }
      }
    }
    if ( null != include_circle_index && null != include_cross_index ) {
      local temp = _guideitemList[include_circle_index];
      _guideitemList[include_circle_index] = _guideitemList[include_cross_index];
      _guideitemList[include_cross_index]  = temp;
    }
  }

  function _calc_width(_guideitemList, _align_x) {
    local width = 0;
    for (local i = _guideitemList.len()-1; i >= 0; i--) {
      width += this._calc_guide_item_width(_guideitemList[i], _align_x);
    }
    return width;
  }

  function _calc_guide_item_width(_guideitem, _align_x) {
    local width = _align_x;
    if (_guideitem && _guideitem.width) {
      width = ((_guideitem.width + _align_x-1) / _align_x) * _align_x;
	}
    return width;
  }

  // 矩形に近い形に収まるように位置を調整する
  function _adjust_coord_for_rect(_most_left) {
    local multiNum  = guideitemList.len();
    for (local no = 0; no < multiNum; no++) {
      local list = guideitemList[no];
      local itemNum = list.len();
      local right   = list[itemNum-1].getCoordRight();
      local left    = list[0].getCoordLeft();
      local y       = list[0].getCoordY();
      local last_w  = right - left;

      for (local i = itemNum - 1; i >= 0; i--) {
        local guideitem = list[i];
        local rate = (right - guideitem.getCoordLeft())/last_w.tofloat();
        local x = (_most_left - right)*rate + right;
        if (guideitem) {
          guideitem.adjustCoord(x);
        }
      }
    }
  }

	//------------------------------
	// GuideItem生成 & guideitemListへ追加
	// (arrayが階層化していても一元化する)
	//------------------------------
	function _create_guideitem_recursive(_itemKeyList, _guideitemList)
	{
		foreach (i, itemKey in _itemKeyList) 
		{
			if (typeof(itemKey) == "array") 
			{
				_create_guideitem_recursive(itemKey, _guideitemList);	// 再帰
			}
			else 
			{
				if (itemKey != null) 
				{
//					printf("key is \"%s\"\n", itemKey);
					_guideitemList.append(
							GuideItem(_parent, _layer, itemKey)
					);
				}
				else 
				{
					_guideitemList.append(null);
				}
			}
		}
	}

	//------------------------------
	// 初期化 (横に配置) (1行分)
	//------------------------------
	function _create_horizontally_unit(_itemKeyList, _guideitemList, _right, _bottom, _right_is_center) 
	{
		local ret = 0;

		local _align_x = align_x;
		local _space_y = h_space_y;

		// GuideItem生成 & guideitemListへ追加
		// (arrayが階層化していても一元化する)
		_create_guideitem_recursive(_itemKeyList, _guideitemList);

		{
			// 横に
			local x = _right;
			if ( _right_is_center )
				x += this._calc_width(guideitemList, _align_x)/2;
			local y = 0;
			local max_h = 0;
			local max_icon_h = 0;
			local max_text_h = 0;
			// iconサイズ(h)がバラけている可能性があるので
			// 各アイテムの高さのmaxを測定する
			foreach (guideitem in _guideitemList) 
			{
				if (guideitem) 
				{
					if (max_h < guideitem.height) 
						max_h = guideitem.height;
					if (max_icon_h < guideitem.height_icon) 
						max_icon_h = guideitem.height_icon;
					if (max_text_h < guideitem.height_text) 
						max_text_h = guideitem.height_text;
				}
			}

			this._check_and_exchange_parts_layout(_guideitemList); // 必要があればパーツの配置を入れ替える

			//右端のアイテムから順番に、
			// 「ガイドアイテムの幅 ＋ アライメントサイズの余白」で
			//アライメントサイズ境界位置に配置する
			for (local i=_guideitemList.len()-1; i>=0; i--) 
			{
				local guideitem = _guideitemList[i];
				local width = this._calc_guide_item_width(guideitem, _align_x);
				x -= width;
				if (guideitem) 
				{
					y = _bottom - guideitem.height - (max_h - guideitem.height)/2;
					guideitem.setCoord(x, y);
					guideitem.setVisible(true);
				}
			}
			ret = max_h - iabs(max_icon_h - max_text_h)/2;
		}

		return ret;
	}

	//------------------------------
	// 初期化 (横に配置) (複数行)
	//------------------------------
	function _create_horizontally_multi(_itemKeyList, _guideitemList, _right, _bottom, _right_is_center, _adjust_for_rect, _add_space_y) 
	{
		// itemKeyListは2階層までの配列を許可し、複数行の設定に対応する。
		local _space_y = h_space_y;
		_space_y += _add_space_y;

		local w_bottom = _bottom;
		local most_left = _right;

		for (local i=_itemKeyList.len()-1; i>=0; i--) 
		{
			local itemKey = _itemKeyList[i];
			if (typeof(itemKey) == "array") 
			{
				local newlist = [];
				_guideitemList.append( newlist );
				local h = _create_horizontally_unit(itemKey, newlist, _right, _bottom, _right_is_center);
				_bottom -= (h + _space_y);
				if ( most_left >  newlist[0].getCoordLeft() )
					most_left = newlist[0].getCoordLeft();
			}
			else 
			{
				// 無視
			}
		}

		if (_adjust_for_rect)
			this._adjust_coord_for_rect(most_left);

		return iabs(_bottom - w_bottom);
	}

	//------------------------------
	// 表示
	//------------------------------
	function _setVisible_recurcive(_guideitemList, b)
	{
		foreach (guideitem in _guideitemList) 
		{
			if (typeof(guideitem) == "array") 
			{
				_setVisible_recurcive(guideitem, b);	// 再帰
			}
			else 
			{
				if (guideitem) 
					guideitem.setVisible(b);
			}
		}
	}

	function setVisible(b) 
	{
		_setVisible_recurcive(guideitemList, b);
	}

	// ----------------------------------
	// opacity
	// ----------------------------------
	function _setOpacity_recurcive(_guideitemList, _opacity)
	{
		foreach (guideitem in _guideitemList) 
		{
			if (typeof(guideitem) == "array") 
			{
				_setOpacity_recurcive(guideitem, _opacity);	// 再帰
			}
			else 
			{
				if (guideitem) 
					guideitem.setOpacity(_opacity);
			}
		}
	}

	function setOpacity(_opacity) 
	{
		_setOpacity_recurcive(guideitemList, _opacity);
	}

};


class MenuGuideManager
{
	rsc = null;

	layerList = null;
	guideList = null;

	stack_count = null;

	multi_font_path  = null;
	icon_code_path   = null;
	guide_parts_path = null;
	replace_path     = null;
	guide_body_path  = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor() 
	{
		layerList = [];
		guideList = [];

		stack_count = 0;

		multi_font_path  = conv_path(MENU_MULTI_FONT_PATH);
		icon_code_path   = conv_path(CONFIG_FONT_ICON_CODE_PATH);
		guide_parts_path = conv_path(CONFIG_GUIDE_PARTS_PATH);
		replace_path     = conv_path(CONFIG_MENU_STR_REPLACE_PATH);
		guide_body_path  = conv_path(CONFIG_GUIDE_BODY_PATH);
	}

	// ----------------------------------
	// 初期化
	// ----------------------------------
	function init() 
	{
		// リソースロード
		rsc = Resource();
		rsc.load(
				multi_font_path,
				icon_code_path,
				guide_parts_path,
				replace_path,
				guide_body_path
		);
		while (rsc.loading)
			wait(0);
	}

	// ----------------------------------
	// 生成
	// ----------------------------------
	function push_create(_layer, _guideKey, _right, _bottom, _vertically=false, _adjust_for_rect=false, _add_space_y=0) 
	{
		if (!_guideKey || (typeof _guideKey) != "string" || _guideKey.len()==0) 
			return 0;	// 生成失敗
		if (!(_guideKey in rsc.find(guide_body_path).root.root)) 
			return 0;	// 生成失敗

		if (0 != stack_count) 
		{
			// 最新のlayerインスタンスと一致している場合は差し替えとみなす
			if (layerList[stack_count-1] == _layer) 
			{
				// List（スタック）から削除
				pop_delete(stack_count);
			}
		}

		if (0 != stack_count) 
			{
				// 最新の操作ガイドを表示OFF
			if (guideList[stack_count-1]) 
			{
				guideList[stack_count-1].setVisible(false);
			}
		}

		// 
		local itemKeyList = rsc.find(guide_body_path).root.root[_guideKey];
		if (typeof itemKeyList == "table") {
			local langTag = ::sys_get_language_tag();
			if ( !( langTag in itemKeyList ) ) {
				langTag = ::get_item_string_default_language();
			}
			itemKeyList = itemKeyList[langTag];
		}

		// 生成
		layerList.append(_layer);
		guideList.append(
				MenuGuide(this, _layer, itemKeyList, _right, _bottom, _vertically, _adjust_for_rect, _add_space_y)
		);
		stack_count++;

		// 表示ON
		guideList[stack_count-1].setVisible(true);

		return stack_count;
	}

	// ----------------------------------
	// 削除
	// ----------------------------------
	function pop_delete(_stack_count) 
	{
		if ((_stack_count <= 0) 
		 || (_stack_count > stack_count) 
		 || (0 == stack_count) 
		) 
		{
			printf("can not pop_delete! %d/%d\n", _stack_count, stack_count);
		}

		// 削除 (スロット途中にも対応)

		// まず対象を空スロットにする
		layerList[_stack_count-1] = null;
		guideList[_stack_count-1] = null;

		// 次にスタック最上位より連続した空スロットを削除する
		// (スタックのシュリンク)
		while (stack_count > 0) 
		{
			if (guideList[stack_count-1] != null) 
				break;
		stack_count--;
		}
		layerList.resize(stack_count);
		guideList.resize(stack_count);

		// スタック最上位を表示ONにする
		if (0 != stack_count) 
		{
			if (guideList[stack_count-1] != null) 
			guideList[stack_count-1].setVisible(true);
		}

	}

	// ----------------------------------
	// opacity
	// ----------------------------------
	function setOpacity(_stack_count, _opacity) 
	{
		if (_stack_count > 0 && _stack_count <= stack_count) 
		{
			if (guideList[_stack_count-1] != null) 
			guideList[_stack_count-1].setOpacity(_opacity);
		}
	}

	// ----------------------------------
	// height取得
	// ----------------------------------
	function getHeight(_stack_count) 
	{
		local ret = 0;
		if (_stack_count > 0 && _stack_count <= stack_count) 
		{
			if (guideList[_stack_count-1] != null) 
				ret = guideList[_stack_count-1].height;
		}
		return ret;
	}

};


