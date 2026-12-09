//----------------------------------------------------------------------
// settingメニュー
// （pauseメニューの機能も含む）
//----------------------------------------------------------------------

class SettingMenuFrame extends DlgMenuFrameBase
{
  indicatorList = null;
  subitemList = null;

  indexList = null;

  subitem_correct_x = null;
  subitem_right_base = null;

  itemindicatorList = null;
  m_font_path = null;    
  m_secret_frame = 0;
  m_width_for_subitem = 0;

  m_is_play_menu_sound_decide = true;

  static ITEM_INDICATOR_OFST_Y   = 48;
  static ITEM_AND_SUBITEM_MARGIN = 32;

  //------------------------------
  // itemstate変更（内部関数）
  //------------------------------
  function _update_itemstate(_index, itemstate, _visible = true) {
    if (indicatorList && itemStateList) {
      itemStateList[_index] = itemstate;
      local indicator = indicatorList[_index];
      local subitem = subitemList[_index];
      local w_color_old = indicator.fontColor;
      switch (itemstate) {
      case MenuItemStatus.DISABLE:
        indicator.visible = false;
        if (subitem) 
          subitem.close();
        break;
      
      case MenuItemStatus.ENABLE:
        indicator.fontColor = 0xffffffff;
        indicator.visible = _visible;//true;
        if (subitem) {
          if (_visible) 
            subitem.open(this,indicator.fontColor);
          else 
            subitem.close();
        }
        break;

      case MenuItemStatus.GRAYOUT:
        indicator.fontColor = 0x808080ff;
        indicator.visible = _visible;//true;
        if (subitem) {
          if (_visible) 
            subitem.open(this,indicator.fontColor);
          else 
            subitem.close();
        }
        break;
      }

      if (w_color_old != indicator.fontColor) {
        local str = _get_item_text(_index);
        // 文字列表示
        if ( str != "" ) {
          indicator.print(str);
        }
      }
    }
  }

  //------------------------------
  // subitemインジケーター生成（内部関数）
  //------------------------------
  function _item_indicator_init(_index) {
    local subitem		= subitemList[_index];
    local itemstate		= itemStateList[_index];
    local itemindicator	= null;

    if ( subitem
         &&	( _get_subitem_param(_index) )
         &&	( itemstate != MenuItemStatus.DISABLE )
         ) {
      local type = null;
      local posy = subitem.getTop();
      local opacity = 255;

      switch (_get_subitem_param(_index).types) {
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

//モーションを使ったメニューではインジケータを作りません
      if ( !m_motion_menu && type != null ) {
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

        // 右詰
        itemindicator.set_pos_right( subitem.right_fix, posy, indicatorList[_index].height );
      }
    }

    return itemindicator;
  }

  function _item_indicator_open(itemindicator) {
    if (itemindicator) {
      itemindicator.open(itemindicator.subitem.index, null, null, ITEM_INDICATOR_OFST_Y);
      itemindicator.setPriority(PRIORITY_ITEMINDICATOR_LAYER);
    }
  }

  function _create_setting_subitem(_index, _itemKey, _item_param, _subitem_param) {
    local ret = null;
    local max_width = this._get_width_for_subitem(_index);

    if (_subitem_param) {
      switch (_subitem_param.types) {
      case SettingSubItemTypes.LEVEL:
        ret = SettingSubItem_level(this, _item_param, max_width);
        break;

      case SettingSubItemTypes.STRINGS:
        ret = SettingSubItem_strings(this, _item_param, max_width);
        break;

      case SettingSubItemTypes.STRINGS_PARAGRAPH:
        ret = SettingSubItem_strings(this, _item_param, max_width);
        break;
      }
    }

    return ret;
  }

  function _init_subitem(_index, _subitem_param) {
    if (subitemList[_index]) {
      local _top    = 0;
      local _height = 0;
      if ((_index != null) && _index < indicatorList.len()) {
        _top    = indicatorList[_index].top;
        _height = indicatorList[_index].height;
      }
      switch (_subitem_param.types) {
      case SettingSubItemTypes.STRINGS_PARAGRAPH:
        _top += _height + space_y;
        break;
      }
      local x_anchor  = SettingSubitemAnchor.RIGHT;
      local x_subitem = subitem_right_base;
      if ( "x_anchor_left" in _subitem_param && _subitem_param["x_anchor_left"] ) {
        x_anchor  = SettingSubitemAnchor.LEFT;
        x_subitem = indicatorList[_index].right + ITEM_AND_SUBITEM_MARGIN;
      }
      subitemList[_index].init(this, x_subitem, _top, x_anchor);
    }
  }

  function _create_subitem() {
    subitemList = [];
    for (local i = 0; i < layout.len(); i++) {
      local itemKey = _get_itemKey(i);
      local item = _get_item(i);
      local subitem = _get_subitem_param(i);
      local subitem_instance = this._create_setting_subitem(i, itemKey, item, subitem);
      subitemList.append( subitem_instance );
    }
    for (local i = 0; i < layout.len(); i++) {
      local subitem = _get_subitem_param(i);
      this._init_subitem(i, subitem);
    }
  }

  function _get_width_for_subitem(_index) {
    local width = 0;
    if (m_width_for_subitem > 0) {
      local indicator = ( indicatorList && (null != _index) ) ? indicatorList[_index] : null;
      width = m_width_for_subitem - (indicator ? indicator.width : 0) - ITEM_AND_SUBITEM_MARGIN;
    }
    return width;
  }

  function _init_param(_param) {
    for (local no = 0; no < _param.layout.len(); no++) {
      local itemKey = _param.layout[no];
      if (null != itemKey
          && itemKey in _param) {
         if ( util_is_trial_version()
              && MENU_ITEMKEY_DISABLE_ON_TRIAL_VERSION in _param[itemKey]
              && _param[itemKey][MENU_ITEMKEY_DISABLE_ON_TRIAL_VERSION] ) {
           _param[itemKey].state <- MenuItemStatus.GRAYOUT;
         } 
      }
    }
  }

  function _calc_font_h() {
    local indicator = Indicator(layer, rsc.find(m_font_path));
    indicator.print("W");
    return indicator.height;
  }

  function _strip_null_line( _layout, _index, _strip_lines ) {
    local last_null_line = -1;
    for (local no = _index + 1; no < _layout.len() && _strip_lines > 0; no++) {
      if ( null == _layout[no] ) {
        if (last_null_line == no - 1) {
          _layout.remove(no);
          _strip_lines--;
        }
        else {
          last_null_line = no;
        }
      }
    }
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init(_index_or_key, _param, bForcedAdjust = false) {
    param = _param;
    layout = get_layout(param);

    this._init_param(param);

    m_secret_frame = 0;
    m_font_path = multi_font_path;

    // フォントサイズ
    local font_h = this._calc_font_h();
    local name_width_max_default = SCREEN_XSIZE / 2 * 0.625; // 選択肢が３文字で丁度くらいを最大項目名幅に
    frame_w           = SCREEN_XSIZE / 2; // フレームの横幅
    subitem_correct_x = 80;               // サブアイテム表示位置(x)の内側寄せ幅

    // 選択肢の数だけインジケーターを作成
    local bSubitem = false;
    indicatorList = [];
    itemStateList = [];
    for (local i = 0; i < layout.len(); i++) {
      local item = _get_item(i);
      local str  = _get_item_text(i);
      local indicator = IndicatorFitMaxWidth(layer, rsc.find(m_font_path), name_width_max_default);
      if ( str != "" ) {
        indicator.print(str);
        local lines = indicator.height / font_h;
        if ( lines > 1 ) 
          this._strip_null_line( layout, i, lines - 1 ); // XXX 2行以上になる場合、連続nullの行があれば自動で詰める
      }
      indicatorList.append(indicator);
      // itemstate初期化（初期値が与えられていたらそちらを採用）
      local itemstate = MenuItemStatus.ENABLE;
      if ( item && ("state" in item) ) 
        itemstate = item.state;
      itemStateList.append(itemstate);
      // subitemはあるか？
      if ( _get_subitem_param(i) ) 
        bSubitem = true;
    }

    this._init_index(_index_or_key);
    if (index == null) index = 0;

    subitem_right_base = 0;		// 仮設定

    // インジケーターを全て表示するのに必要な領域を計算する
    local name_w_max = 0, h = 0;
    foreach (indicator in indicatorList) {
      if (name_w_max < indicator.width)
        name_w_max = indicator.width;
      if (0 < indicator.height) 
        h += indicator.height;
      else
        h += font_h;
    }
    h += (indicatorList.len() - 1) * space_y;

    // frame_wを可変にする
    if (!bSubitem) {
      // subitemが１つも無い場合
      frame_w = name_w_max + frame_margin_x * 2;
    }
    else if (bForcedAdjust) {
      // subitem有りで、強制サイズ可変が有効な場合
      subitem_right_base = 0; // 仮設定
      this._create_subitem(); // subitemインジケーター生成
      local indicator_w_max = 0;
      for (local no = 0; no < layout.len(); no++) {
        local indicator = indicatorList[no];
        local w = indicator ? indicator.width : 0;
        local subitem = subitemList[no];
        if (subitem) {
          w += subitem.get_total_width();
        }
        if ( indicator_w_max < w )
          indicator_w_max = w;
      }
      frame_w = indicator_w_max + subitem_correct_x + frame_margin_x * 2;
    }
    m_width_for_subitem = frame_w - (frame_margin_x*2);

    // インジケーターの表示位置を決定
    local x = - frame_w / 2 + frame_margin_x;
    local y = - h / 2 + screen_offset_y;
    foreach (indicator in indicatorList) {
      indicator.setCoord(x, y);
      if (0 < indicator.height) 
        y += indicator.height + space_y;
      else 
        y += font_h + space_y;
    }

    subitem_right_base = - x - subitem_correct_x;
    if (!subitemList) {
      // subitemインジケーター生成
      this._create_subitem();
    }
    else {
      // (おそらく強制サイズ可変が有効なケースで先に生成してる)
      // subitemの表示位置を決定
      foreach (i, subitem in subitemList) {
        if (subitem) {
          local y = indicatorList[i].top;
          local x_anchor = SettingSubitemAnchor.RIGHT;	// 右寄せ
          subitem.update_anchor(subitem_right_base, y, x_anchor);
        }
      }
    }

    // 見出しのインジケーター作成
    indicator_cap = Indicator(layer, rsc.find(m_font_path));
    caption_h_base = - h / 2 + screen_offset_y - space_y * 2;
    // caption文字 変更
    update_caption( captionKey );

    // フレームのサイズと座標を計算
    frame_h = h + indicator_cap.height + space_y * 4;
    frame_x = - frame_w / 2;
    frame_y = - h / 2 + screen_offset_y - indicator_cap.height - space_y * 2;

    // カーソル作成
    {
      this._create_cursor();

      local correct_right = 0;
      if (subitemList[index]) 
        correct_right = (subitemList[index].right - indicatorList[index].right) + subitem_correct_x;

      _set_coord_cursor(indicatorList[index], 0, correct_right);
    }

    itemindicatorList = [];
    for (local i = 0; i < param.layout.len(); i++) {
      local itemindicator = this._item_indicator_init(i);
      itemindicatorList.append(itemindicator);
    }
    this._update_preset_type( false );
    
    if (m_motion_menu) {
      foreach (indicator in indicatorList) indicator.visible = false;
    }
  }

  //------------------------------
  // 特定のitemを再初期化
  //------------------------------
  function reinit(_itemKey) {
    local index   = get_layout_index(param, _itemKey);
    local subitem = subitemList[index];
    subitem.reinit(param[_itemKey].subitem, this);
    if (itemindicatorList && itemindicatorList[index]) {
      local itemindicator = this._item_indicator_init(index);
      itemindicatorList[index] = itemindicator;
      itemindicator.set_coord(this.coord.x, this.coord.y); // XXX set_coordしないとmotion表示がおかしい?
      this._item_indicator_open(itemindicator);
    }
    // itemstate初期化
    local item = this._get_item(index);
    local itemstate = (item && ("state" in item)) ? item.state : MenuItemStatus.ENABLE;
    itemStateList[index] = itemstate;
    this._update_itemstate(index, itemStateList[index], indicatorList[index].visible);
  }

  //------------------------------
  // リセット
  //------------------------------
  function reset() {
    foreach (i, subitem in subitemList) {
      if (subitem) {
        subitem.reset(this);
      }
    }
    this._update_preset_type();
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
  }

  //------------------------------
  // 開く
  //------------------------------
  function open() {
    layer.visible = true;

    // フレームを生成
    frame = DialogFrame(layer, "dialog2", "stand", frame_x, frame_y, frame_w, frame_h);
    frame.setAnimateFrame(FRAME_MENU_SETTING_ZOOM);
    frame.setEnableAnimateSkip(true);

    // 表示座標の更新
    this._update_coord();

//モーションを使ったメニューではフレームを表示しないようにします
    if (m_motion_menu) frame.motion.visible = false; else
    // フレームを表示
    frame.open();

    // インジケーターを全て表示
    foreach (i, indicator in indicatorList) {
//      this._update_itemstate(i, itemStateList[i]);
//モーションを使ったメニューではサブアイテムを表示しないようにします
      this._update_itemstate(i, itemStateList[i] ,m_motion_menu ? false : true);
    }

    // caption文字 変更
    this.update_caption( captionKey );

    // 見出しインジケーターの表示
    indicator_cap.visible = true;

    // サブアイテムが表示されないと座標が確定しない？
    if (subitemList[index]) {
      local correct_right = 0;
      correct_right = (subitemList[index].right - indicatorList[index].right) + subitem_correct_x;
      this._set_coord_cursor(indicatorList[index], 0, correct_right);
    }

    // カーソルを表示
    this._visible_cursor(true);

    // アイテムインジケータを表示
    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) {
        itemindicator.set_coord(this.coord.x, this.coord.y);
        this._item_indicator_open(itemindicator);
      }
    }

    // キーリピート 設定
    this._push_key_repeat(KEY.LEFT | KEY.RIGHT | KEY.UP | KEY.DOWN);
  }

  //------------------------------
  // 閉じる
  //------------------------------
  function close() {
    if (!frame)      return;

    // キーリピートを解除
    this._pop_key_repeat();

    // カーソルを非表示
    this._visible_cursor(false);

    // インジケーターを全て非表示
    foreach (indicator in indicatorList) {
      indicator.visible = false;
    }
    // 見出しインジケーターを非表示
    indicator_cap.visible = false;

    // サブアイテムを全て非表示
    foreach (subitem in subitemList) {
      if (subitem) 
        subitem.close();
    }

    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) 
        itemindicator.close();
    }
    // フレーム消去
    frame.close();

    frame = null;

    layer.visible = false;
  }

  function is_opened() {
    return frame != null;
  }

  //------------------------------
  // ポーリング
  //------------------------------
  function poll() {
    local changed = MenuFramePollResult.NONE;

    local newIndex = index;
    local adding = 0;
    local adding_sub = 0;

    local subitem = subitemList[index];

    local move_LR = false;
    if (subitem && !subitem.is_lock_move()) 
      move_LR = true;

    local decide_btn = true;
    if (subitem && !subitem.is_button_decide()) 
      decide_btn = false;
    local decide_btn_square = false;
    if (subitem && subitem.is_button_decide_square()) 
      decide_btn_square = true;

    // キー入力に合わせてインデックス更新
    if (decide_btn && input && input.keyPressed(KEY.A)) {
      if (_is_item_enable(index)) {
        // SE再生
//        ::g_menu_sound.on_enter();

        if (m_is_play_menu_sound_decide)
          ::g_menu_sound.on_decide();

        return MenuFramePollResult.DECIDE;
      }
      else {
        // SE再生
        ::g_menu_sound.on_ng();
      }
    } else
    if (decide_btn_square && input && input.keyPressed(KEY.Y)) {
      if (_is_item_enable(index)) {
        // SE再生
//        ::g_menu_sound.on_enter();
        if (m_is_play_menu_sound_decide)//決定音抑制を□にも適用します
          ::g_menu_sound.on_decide();

        return MenuFramePollResult.DECIDE_SQUARE;
      }
      else {
        // SE再生
        ::g_menu_sound.on_ng();
      }
    }
    else if (move_LR && input && input.keyPressed(KEY.LEFT)) {
      if( _is_item_enable(index)){
        adding_sub = -1;
      }
      else {
        // SE再生
        ::g_menu_sound.on_ng();
      }
    }
    else if (move_LR && input && input.keyPressed(KEY.RIGHT)) {
      if( _is_item_enable(index)){
        adding_sub = 1;
      }
      else {
        // SE再生
        ::g_menu_sound.on_ng();
      }
    }
    else if (input && input.keyPressed(KEY.UP)) {
      adding = -1;
    }
    else if (input && input.keyPressed(KEY.DOWN)) {
      adding = 1;
    }
    else {
      if (this._check_secret_flag(move_LR, input)) {
        return MenuFramePollResult.SECRET_OPENED;
      }
    }

    if (0 != adding) {
      for (;;) {
        newIndex += adding;
        if (newIndex < 0) {
          newIndex = indicatorList.len() - 1;
        }
        else if (newIndex > indicatorList.len() - 1) {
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
    this._poll_cursor();

    // 更新があったらカーソル移動
    if (index != newIndex) {
      changed = MenuFramePollResult.INDEX_CHANGED;
      index = newIndex;

      subitem = subitemList[index];	// 以降の処理用に更新

      local correct_right = 0;
      if (subitem) 
        correct_right = (subitem.right - indicatorList[index].right) + subitem_correct_x;

      // SE再生
      ::g_menu_sound.on_move_cursor();

      // カーソル移動
      _animate_coord_cursor(indicatorList[index], 0, correct_right);
    }

    // 左右が入った（サブアイテム）
    if (0 != adding_sub) {
/*
//タブ切り替えにLRを使うため、未使用にします
      if ( (SettingSubItemTypes.LEVEL == _get_subitem_param(index).types) )  {
        if ( input.key(KEY.R|KEY.L) )
          adding_sub *= 10;
        else if ( input.key(KEY.R2|KEY.L2) )
          adding_sub *= 256;
        else if ( ::isDebugBuild() && input.key(KEY.R3|KEY.L3) )
          adding_sub *= 0x1000;
      }
*/
      if ( (SettingSubItemTypes.LEVEL == _get_subitem_param(index).types) )  {
        if ( input && input.key(KEY.R2|KEY.L2) ) adding_sub *= 10;
      }

      if (subitem) {
        local subitem_index = subitem.index;
        subitem.move_cursor(this, adding_sub);
        if (subitem_index != subitem.index) {
          changed = MenuFramePollResult.SUBITEM_CHANGED;
          this._update_preset_type();
        }
      }
    }

    // メーター表示アニメーションのために毎サイクル更新判定を行う
    foreach (i, itemindicator in itemindicatorList) {
      if (itemindicator){
        local opacity = 255;
        if ( i == index ) {
          itemindicator.setVisible(true);
          itemindicator.update(null, opacity);
        }
        else {
          itemindicator.setVisible(false);
        }
      }
    }

    return changed;
  }

  function _check_secret_flag(move_LR, input) {
    local opened = false;
    if (move_LR && input && input.key(KEY.RIGHT)) {
      local item_param = this._get_item(index);
      if ("secretOpened" in item_param && !item_param.secretOpened) {
        if (subitemList[ index ].index == subitemList[ index ].index_max()) {
          if (m_secret_frame >= SECRET_OPEN_FRAME) {
            item_param.secretOpened = true;
            printf("(%s) Secret opened\n", this._get_itemKey(index));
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

  function is_exist(_itemKey)
  {
    return null != get_layout_index(param, _itemKey);
  }

  function get_subitem_work(_itemKey)
  {
    return subitemList[ get_layout_index(param, _itemKey) ];
  }

  function get_subitem_param(_itemKey)
  {
    return param[ _itemKey ].subitem;
  }

  function get_current_subitem_value(_itemKey)
  {
    local subitem = this.get_subitem_work(_itemKey);
    return subitem.get_value();
  }

//サブアイテムのインデックス値をvalue変換せずに直接返します
  function get_base_subitem_index(_itemKey)
  {
    local subitem = this.get_subitem_work(_itemKey);
    return subitem.index;
  }

  function show_cursor() {
    this._visible_cursor(true);
  }

  function hide_cursor() {
    this._visible_cursor(false);
  }

  function set_coord(_x, _y) {
    ::DlgMenuFrameBase.set_coord(_x, _y);

    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) {
        itemindicator.set_coord(this.coord.x, this.coord.y);
      }
    }
  }

  function set_visible(_visible) {
    ::DlgMenuFrameBase.set_visible(_visible);

    foreach (itemindicator in itemindicatorList) {
      if (itemindicator) {
        itemindicator.set_visible(_visible);
      }
    }
  }

  function _update_preset_type(_visible = true) {
    if ( null != get_layout_index(param, SETTING_ITEMKEY_PRESET_TYPE) ) {
      local subitem_work = this.get_subitem_work(SETTING_ITEMKEY_PRESET_TYPE);
      this._set_item_status_by_preset(subitem_work.index, _visible);
      this._set_item_index_by_preset(subitem_work.index);
    }
  }

  function _set_item_status_by_preset(_index, _visible) {
    local preset_param = this.get_subitem_param( SETTING_ITEMKEY_PRESET_TYPE);
	foreach (i, itemKey in layout) {
      switch (itemKey) {
      case null:
      case SETTING_ITEMKEY_PRESET_TYPE:
      case SETTING_ITEMKEY_TO_DEFAULT:
      case SETTING_ITEMKEY_EXIT:
        break; // 影響のないitem

      default: // それ以外
        local state = MenuItemStatus.ENABLE;
        local preset_type = setting_subitem_get_value(param[SETTING_ITEMKEY_PRESET_TYPE]["subitem"], _index);
        if (preset_type != SettingPresetType.CUSTOM) {
          local preset_index = setting_subitem_get_index_from_value(param[SETTING_ITEMKEY_PRESET_TYPE]["subitem"], preset_type);
          if ( "presets" in preset_param.form[preset_index] && (itemKey in preset_param.form[preset_index]["presets"]) ) {
            state = MenuItemStatus.GRAYOUT;
          }
        }
        this.update_itemstate(itemKey, state, _visible);
        break;
      }
    }
  }

  function _set_item_index_by_preset(_preset_index) {
    local preset_param  = this.get_subitem_param(SETTING_ITEMKEY_PRESET_TYPE);
    if ( "presets" in preset_param.form[_preset_index] ) {
      foreach ( key, value in preset_param.form[_preset_index]["presets"] ) {
        local set_index = setting_subitem_get_index_from_value(param[key]["subitem"], value);
        local sub_work = this.get_subitem_work(key);
        sub_work.index = set_index;
        sub_work.update(this);
      }
    }
  }
};
