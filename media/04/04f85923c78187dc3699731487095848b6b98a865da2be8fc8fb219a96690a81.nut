//----------------------------------------------------------------------
// subitem window
//----------------------------------------------------------------------

class SubitemWindowFrameBase extends DlgMenuFrameBase {
  subitemList = null;
  subitem_correct_x = null;

  window_param = null;
  window_layout = null;
  param4caption = null;

  move_lock_backup = null;
  m_font_path = null;
  m_secret_frame = 0;

  itemindicatorList = null;

  //------------------------------
  // itemstate変更（0:disable, 1:enable, 2:gray_out）
  //------------------------------
  function update_itemstate(_parentFrame, _index, itemstate, _visible = true) {
    if (subitemList && itemStateList) {
      itemStateList[_index] = itemstate;
      local subitem = subitemList[_index];
      switch (itemstate) {
      case MenuItemStatus.DISABLE:
        subitem.close();
        break;

      case MenuItemStatus.ENABLE:
        if (_visible) 
          subitem.open(_parentFrame, 0xffffffff);
        else 
          subitem.close();
        break;

      case MenuItemStatus.GRAYOUT:
        if (_visible) 
          subitem.open(_parentFrame, 0x808080ff);
        else 
          subitem.close();
        break;
      }
    }
  }
	
  //------------------------------
  // subitemインジケーター生成（内部関数）
  // (overrideあり)
  //------------------------------
  function _item_indicator_init(_index) {
    local subitem		= subitemList[_index];
    local itemstate		= itemStateList[_index];
    local itemindicator	= null;

    if ( subitem
        &&	( _get_reference_item(_index).subitem )
        &&	( itemstate != MenuItemStatus.DISABLE )
        ) {
      local type = null;
      local posy = subitem.getTop();
      local opacity = 255;

      switch (_get_reference_item(_index).subitem.types)  {
      case SettingSubItemTypes.LEVEL:
        type = 1;
        break;

      case SettingSubItemTypes.STRINGS:
        type = 0;
        break;

      case SettingSubItemTypes.STRINGS_PARAGRAPH:
        type = 0;
        posy += subitem.height + space_y;
        break;
      }

      if ( type != null ) {
        itemindicator = ItemIndicator();
        itemindicator.subitem = subitem;
        if ( type == 1 ) {
          itemindicator.init(subitem.index_min(),
                             subitem.index_max(),
                             type,
                             false,
                             opacity
                             );

          // 表示幅いっぱいに伸ばす
          itemindicator.set_size( subitem.get_total_width(), subitem.height );
        }
        else {
          itemindicator.init(subitem.index_min(),
                             subitem.index_max(),
                             type,
                             true,
                             opacity
                             );

          itemindicator.set_size( null, subitem.height );
        }

        // 左詰
        itemindicator.set_pos_left( subitem.right_fix, posy, subitem.height );
      }
    }

    return itemindicator;
  }

  function _item_indicator_open(_itemindicator) {
    local ofst_y = 8 + 4;
    _itemindicator.open(_itemindicator.subitem.index, layer, null, ofst_y);
  }

  function _create_setting_subitem(_index, _itemKey, _item_param, _subitem_param) {
    local ret = null;

    if (_subitem_param) {
      local top = 0;
      switch (_subitem_param.types) {
      case SettingSubItemTypes.LEVEL:
        ret = SettingSubItem_level(this, _item_param);
        break;

      case SettingSubItemTypes.STRINGS:
        ret = SettingSubItem_strings(this, _item_param);
        break;

      case SettingSubItemTypes.STRINGS_PARAGRAPH:
        ret = SettingSubItem_strings(this, _item_param);
        top = indicator_cap.height + space_y;
        break;
      }
      if (ret) {
        ret.init(this, 0, top, 0);
      }
    }

    return ret;
  }

  //------------------------------
  // 
  //------------------------------
  function _reset_coord(){
    if ("coord" in window_param) {
      coord.x = window_param.coord.x;
      coord.y = window_param.coord.y;
    }
    _update_coord();
  }

  function _backup_coord() {
    if ("coord" in window_param) {
      window_param.coord.x = coord.x;
      window_param.coord.y = coord.y;
    }
  }

  //------------------------------
  // 
  //------------------------------
  function _get_reference_item(_index) {
    local ret = null;
    local itemKey = window_layout[_index];

    if (param && (itemKey in param)) {
      ret = param[itemKey];
    }

    return ret;
  }

  function _get_window_item(_index) {
    local ret = null;
    local itemKey = window_layout[_index];

    if (itemKey in window_param) {
      ret = window_param[itemKey];
    }

    return ret;
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init(_window_param, _reference_param = null) {
    window_param = _window_param;
    window_layout = get_layout(window_param);
    param = _reference_param;

    m_font_path = multi_font_path;

    // caption参照先の決定
    if ("caption" in window_param) {
      param4caption = window_param;
      captionKey = "caption";
    }
    else {
      local item = _get_reference_item(0);
      if (item && ("text" in item)) {
        param4caption = item;
        captionKey = "text";
      }
      // （無ければparam.captionが使用される）
    }

    // window表示座標
    if (("coord" in window_param) == false)  {
      window_param["coord"] <- { x=0, y=0 };
    }
    else {
      if (("x" in window_param.coord) == false) 
        window_param.coord["x"] <- 0;
      if (("y" in window_param.coord) == false) 
        window_param.coord["y"] <- 0;
    }
    _reset_coord();

    // フォントサイズ
    local font_w = 0;
    local font_h = 0;
    // フレームの横幅は固定
    frame_w = 1920 / 2;
    // サブアイテム表示位置(x)の内側寄せ幅
    subitem_correct_x = 80;

    // 
    screen_offset_y = 0;

    // subitemインジケーター生成
    local w = 0, h = 0;
    subitemList = [];
    move_lock_backup = [];
    itemStateList = [];
    for (local i=0; i<window_layout.len(); i++) {
      local itemKey = window_layout[i];
      local item = _get_reference_item(i);
      if ("subitem" in item) {
        subitemList.append( _create_setting_subitem(i, itemKey, item, item.subitem) );
        // フォントサイズ測定
        if (font_h < subitemList[i].height) 
          font_h = subitemList[i].height;
        // move_lockパラメータをバックアップ＆いったん無効化する
        move_lock_backup.append(subitemList[i].is_lock_move());
        subitemList[i].lock_move(this, false);
      }
      else {
        subitemList.append(null);
        move_lock_backup.append(null);
      }

      // itemstate初期化（初期値が与えられていたらそちらを採用）
      local itemstate = MenuItemStatus.ENABLE;
      if (item && ("state" in item)) 
        itemstate = item.state;
      itemStateList.append(itemstate);
    }

    // subitemインジケーターを全て表示するのに必要な領域を計算する
    local w = 0, h = 0;
    foreach (subitem in subitemList) {
      if (subitem) {
        local ww = subitem.get_total_width();
        if (w < ww) 
          w = ww;
        if (0 < subitem.height)
          h += subitem.height;
        else 
          h += font_h;
      }
    }
    h += (subitemList.len() - 1) * space_y;

    // 見出しのインジケーター作成
    indicator_cap = Indicator(layer, rsc.find(m_font_path));
    caption_h_base = - h / 2 + screen_offset_y - space_y * 2;
    // caption文字 変更
    update_caption( captionKey, param4caption );

    // フレームの横幅 やっぱり可変
    frame_w = w + frame_margin_x * 2;

    // subitemインジケーターの表示位置を決定
    local x = - frame_w / 2 + frame_margin_x;
    local y = - h / 2 + screen_offset_y;
    foreach (i, subitem in subitemList) {
      if (subitem) {
        local x_fix = 0;
        local x_anchor = SettingSubitemAnchor.CENTER;
        local window_item = _get_window_item(i);
        if ( "x_anchor" in window_item ) {
          x_anchor = window_item.x_anchor.tointeger();
        }
        if (x_anchor == SettingSubitemAnchor.LEFT) 
          x_fix = x;
        if (x_anchor == SettingSubitemAnchor.RIGHT) 
          x_fix = - x;

        subitem.update_anchor(x_fix, y, x_anchor);
        if (0 < subitem.height) 
          y += subitem.height + space_y;
        else 
          y += font_h + space_y;
      }
    }

    // フレームのサイズと座標を計算
    //		frame_w = w + frame_margin_x * 2;
    frame_h = h + indicator_cap.height + space_y * 4;
    frame_x = - frame_w / 2;
    frame_y = - h / 2 + screen_offset_y - indicator_cap.height - space_y * 2;

    itemindicatorList = [];
    for (local i = 0; i < window_param.layout.len(); i++) {
      local itemindicator = this._item_indicator_init(i);
      itemindicatorList.append(itemindicator);
    }
    m_secret_frame = 0;
  }

  //------------------------------
  // リセット
  //------------------------------
  function reset(_parentFrame) {
    foreach (i, subitem in subitemList) {
      if (subitem) {
        subitem.reset(_parentFrame);
      }
    }
    _reset_coord();
  }

  //------------------------------
  // バックアップ
  //------------------------------
  function backup() {
    foreach (i, subitem in subitemList) {
      if (subitem) {
        subitem.backup();
      }
    }
    _backup_coord();
  }

  //------------------------------
  // 開く
  //------------------------------
  function open(_parentFrame) {
    layer.visible = true;

    // フレームを生成
    frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);
    frame.setAnimateFrame(FRAME_SUBITEM_WINDOW_ZOOM);

    _update_coord(); // 表示座標の更新

    frame.open();    // フレームを表示

    // アイテムインジケータを表示
    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) {
        itemindicator.set_coord(0, -1); // XXX set_coordしないとmotion表示がおかしい?
        this._item_indicator_open(itemindicator);
      }
    }

    // インジケーターを全て表示
    foreach (i, itemState in itemStateList) {
      update_itemstate(_parentFrame, i, itemState);
    }

    update_caption( captionKey, param4caption ); // caption文字 変更
    indicator_cap.visible = true; // 見出しインジケーターの表示
    _push_key_repeat(KEY.LEFT | KEY.RIGHT | KEY.UP | KEY.DOWN); // キーリピート 設定
  }

  //------------------------------
  // 閉じる
  //------------------------------
  function close() {
    if (!frame) 
      return;

    _pop_key_repeat(); // キーリピートを解除
    indicator_cap.visible = false;  // 見出しインジケーターを非表示

    // サブアイテムを全て非表示
    foreach (subitem in subitemList) {
      if (subitem) 
        subitem.close();
    }

    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) 
        itemindicator.close();
    }

    // move_lockパラメータを元に戻す
    foreach (i, subitem in subitemList) {
      if (subitem) {
        subitem.lock_move(this,move_lock_backup[i]);
        subitem.backup();
      }
    }

    // フレーム消去
    frame.close();

    frame = null;

    layer.visible = false;

  }

  //------------------------------
  // ポーリング
  //------------------------------
  function poll() { // 派生クラスで実装
    return MenuFramePollResult.NONE;
  }

  function get_subitem_value(_ope_mode) {
    return subitemList[_ope_mode].get_value();
  }

  function check_secret_flag(_ope_mode, _input, _itemKey) {
    local opened = false;
    if ( _input.key(KEY.RIGHT) ) {
      local item_param = param[_itemKey];
      if ( "secretOpened" in item_param && !item_param.secretOpened ) {
        if (subitemList[ _ope_mode ].index == subitemList[ _ope_mode ].index_max()) {
          if (m_secret_frame >= SECRET_OPEN_FRAME) {
            item_param.secretOpened = true;
            printf("(%s) Secret opened\n", _itemKey);
            opened = true;
          }
          m_secret_frame += FRAME_KEY_REPEAT_NEXT + (FRAME_KEY_REPEAT_NEXT-1) ; // キーリピートでonになることを考慮
        }
      }
    }
    if (m_secret_frame > 0) {
      m_secret_frame--;
    }
    return opened;
  }

  function reinit(_itemKey) {
    local index   = 0;
    local subitem = subitemList[index];
    subitem.reinit(param[_itemKey].subitem, this);
    if (itemindicatorList && itemindicatorList[index]) {
      itemindicatorList[index] = this._item_indicator_init(index); // 古いものを新しいものに入替
      foreach (itemindicator in itemindicatorList) {
        if (itemindicator) {
          itemindicator.set_coord(0, -1); // XXX set_coordしないとmotion表示がおかしい?
          this._item_indicator_open(itemindicator);
        }
      }
    }
  }

  function get_width_for_subitem() {
    return 0;
  }
};
