//----------------------------------------------------------------------
// スクリーン設定画面のサブスクリプト
//----------------------------------------------------------------------

// スクリーン設定専用メニューフレーム
// （SettingMenuFrameの派生クラス）
class SettingScreenMenuFrame extends SettingMenuFrame {

  //------------------------------
  // subitemインジケーター生成（内部関数）
  // override
  //------------------------------
  function _item_indicator_init(_index) {
    local itemindicator = ::SettingMenuFrame._item_indicator_init(_index);

    if ( itemindicator != null ) {
      return itemindicator;
    }

    local subitem	  = subitemList[_index];
    local itemstate = itemStateList[_index];
    if (
        ( subitem )
        &&	( _get_subitem_param(_index) )
        &&	( itemstate != MenuItemStatus.DISABLE )
        ) {
      local type = null;
      local posy;
      local opacity = 255;

      {
        type = 1;
        posy = indicatorList[_index].getTop();
        if ((_get_subitem_param(_index).types & (SettingSubItemTypes.INHERRITED_SUBITEM_CLASS-1)) == SettingSubItemTypes.STRINGS_PARAGRAPH)
          {
            posy += indicatorList[_index].height + space_y;
          }
      }

      local subitem_x = subitem.subitem_x;
      if ( subitem_x ) {
        itemindicator = ItemIndicator();
        itemindicator.subitem = subitem_x;
        if ( type == 1 ) {
          itemindicator.init(
                             subitem_x.index_min(),
                             subitem_x.index_max(),
                             type,
                             false,
                             opacity
                             );

          // 表示幅の半分サイズ
          itemindicator.set_size( subitem.get_total_width() / 2 );
        }
        else {
          itemindicator.init(
                             subitem_x.index_min(),
                             subitem_x.index_max(),
                             type,
                             true,
                             opacity
                             );

          itemindicator.set_size( null, subitem.height );
        }

        // 左詰
        itemindicator.set_pos_left( subitem.left_fix, posy, indicatorList[_index].height );
      }

      local subitem_y = subitem.subitem_y;
      if ( subitem_y ) {
        local itemindicator_y = ItemIndicator();
        itemindicator_y.subitem = subitem_y;
        if ( type == 1 ) {
          itemindicator_y.init(
                             subitem_y.index_min(),
                             subitem_y.index_max(),
                             type,
                             false,
                             opacity
                             );

          // 表示幅の半分サイズ
          itemindicator_y.set_size( subitem.get_total_width() / 2 );
        }
        else {
          itemindicator_y.init(
                             subitem_y.index_min(),
                             subitem_y.index_max(),
                             type,
                             true,
                             opacity
                             );

          itemindicator_y.set_size( null, subitem.height );
        }

        // 右詰
        itemindicator_y.set_pos_right( subitem.right_fix, posy, indicatorList[_index].height );
        if ( itemindicator ) {
          // Ｘ座標表示の子供としてリンクさせる
          itemindicator.next = itemindicator_y;
        }
        else {
          itemindicator = itemindicator_y;
        }
      }
    }

    return itemindicator;
  }

  function _create_setting_subitem(_index, _itemKey, _item_param, _subitem_param) {

    local ret = ::SettingMenuFrame._create_setting_subitem(_index, _itemKey, _item_param, _subitem_param);
    if (!ret && _subitem_param) {
      local subitem_x = null;
      local subitem_y = null;

      local paragraph_y = 0;
      if ((_subitem_param.types & (SettingSubItemTypes.INHERRITED_SUBITEM_CLASS-1)) == SettingSubItemTypes.STRINGS_PARAGRAPH) 
        paragraph_y = indicatorList[_index].height + space_y;

      switch (_itemKey) {
      case "SizeXY":
        ret = SettingScreenSubItem__SizeXY(this, _item_param, subitem_right_base, indicatorList[_index].top + paragraph_y);
        subitem_x = _create_setting_subitem(null, "SizeX", param["SizeX"], param["SizeX"].subitem);
        subitem_y = _create_setting_subitem(null, "SizeY", param["SizeY"], param["SizeY"].subitem);
        ret.set_subitem_x(subitem_x);
        ret.set_subitem_y(subitem_y);
        break;
      case "PosXY":
        ret = SettingScreenSubItem__PosXY(this, _item_param, subitem_right_base, indicatorList[_index].top + paragraph_y);
        subitem_x = _create_setting_subitem(null, "PosX", param["PosX"], param["PosX"].subitem);
        subitem_y = _create_setting_subitem(null, "PosY", param["PosY"], param["PosY"].subitem);
        ret.set_subitem_x(subitem_x);
        ret.set_subitem_y(subitem_y);
        break;
      }
    }

    return ret;
  }
};

//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------

// subitem（XY表示用のbaseクラス）
class SettingScreenSubItem__XY extends SettingSubItemBase {
  print_form = null;

  // reset()/backup()をコイツと同期させる
  subitem_x = null;
  subitem_y = null;

  constructor(_parentFrame, _item_param) {
    if (_item_param.subitem.form.len() == 0) {
      print("SettingScreenSubItem__XY::constructor : not match form length\n");
    }

    print_form = get_item_string(_item_param.subitem.form[0]);

    ::SettingSubItemBase.constructor(_parentFrame, _item_param);
  }

  function reinit(_subitem_param, _parentFrame) {
    this._init_max_w(_parentFrame);
    this.reset(_parentFrame);
  }

  function reset(_parentFrame) {
    ::SettingSubItemBase.reset(_parentFrame);

    if (subitem_x)
      subitem_x.reset(_parentFrame);
    if (subitem_y)
      subitem_y.reset(_parentFrame);
  }

  function backup() {
    ::SettingSubItemBase.backup();

    if (subitem_x)
      subitem_x.backup();
    if (subitem_y)
      subitem_y.backup();
  }

  function set_subitem_x(_subitem_x) {
    subitem_x = _subitem_x;
  }

  function set_subitem_y(_subitem_y) {
    subitem_y = _subitem_y;
  }

  function index_min() {
    return 0;
  }

  function index_max() {
    return 0;
  }
};

//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------

// subitem（SizeXY）
class SettingScreenSubItem__SizeXY extends SettingScreenSubItem__XY {

  constructor(_parentFrame, _item_param, _x_fix, _top, _x_anchor = SettingSubitemAnchor.RIGHT) {
    ::SettingScreenSubItem__XY.constructor(_parentFrame, _item_param);
    this.init(_parentFrame, _x_fix, _top, _x_anchor);
  }

  function _init_max_w(_parentFrame) {
    ::SettingSubItemBase._init_max_w(_parentFrame);

    // クロージャ
    local _calc_max_w = function (formX, formY, w) : (_parentFrame) {
      local str = format(
                         print_form,
                         _parentFrame.param["SizeX"].subitem.form[formX],
                         _parentFrame.param["SizeY"].subitem.form[formY]
                         );
      print( str );
      if (w < width) 
        w = width;
      return w;
    }

    max_w = _calc_max_w(0, 0, max_w);
    max_w = _calc_max_w(0, 1, max_w);
    max_w = _calc_max_w(1, 0, max_w);
    max_w = _calc_max_w(1, 1, max_w);
  }

  function _update_print(_index, _parentFrame) {
    local str = format(
                       print_form,
                       _parentFrame.param["SizeX"].subitem.index,
                       _parentFrame.param["SizeY"].subitem.index
                       );
    print( str );
  }

};

// subitem（PosXY）
class SettingScreenSubItem__PosXY extends SettingScreenSubItem__XY {

  constructor(_parentFrame, _item_param, _x_fix, _top, _x_anchor = SettingSubitemAnchor.RIGHT) {
    ::SettingScreenSubItem__XY.constructor(_parentFrame, _item_param);
    this.init(_parentFrame, _x_fix, _top, _x_anchor);
  }

  function _init_max_w(_parentFrame) {
    ::SettingSubItemBase._init_max_w(_parentFrame);

    // クロージャ
    local _calc_max_w = function (formX, formY, w) : (_parentFrame) {
      local str = format(
                         print_form,
                         _parentFrame.param["PosX"].subitem.form[formX],
                         _parentFrame.param["PosY"].subitem.form[formY]
                         );
      print( str );
      if (w < width) 
        w = width;
      return w;
    }

    max_w = _calc_max_w(0, 0, max_w);
    max_w = _calc_max_w(0, 1, max_w);
    max_w = _calc_max_w(1, 0, max_w);
    max_w = _calc_max_w(1, 1, max_w);
  }

  function _update_print(_index, _parentFrame) {
    local str = format(
                       print_form,
                       _parentFrame.param["PosX"].subitem.index,
                       _parentFrame.param["PosY"].subitem.index
                       );
    print( str );
  }

};

//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------
//---------------------------------------------------------------------------------------------

// subitem_window（ScreenSettingが扱うsubitem_window全てに対応）
class SettingScreenSubitemWindowFrame extends SubitemWindowFrameBase {
  main_itemKey = null;

  base_accl    = null;
  analog_accl  = null;

  adding       = null;
  under_wipe   = null;
  guide_frame  = null;

  ope_mode     = null;
  opelation_IM = null;

  subitem_x    = null;
  subitem_y    = null;

  blink_timer  = null; // ウインドウ移動時の点滅タイマー

  static KEY_BACK = (KEY.A | KEY.B);
  static KEY_MODE = (KEY.X);
  static KEY_IM   = (KEY.Y);

  static ITEMINDICATOR_OFFSET_Y = 64;

  // ----------------------------------
  // コンストラクタ
  // override
  // ----------------------------------
  constructor() {
    ::SubitemWindowFrameBase.constructor();

    base_accl   = 5.0;
    analog_accl = 5.0;

    adding = Coord();

    opelation_IM = false;

    under_wipe = WipeFrame();
    under_wipe.init();
    under_wipe.setPriority(layer.priority-1);

    guide_frame = MenuGuideFrame();
    guide_frame.init(true);
  }

  //------------------------------
  // _update_coord()用のscreen_boundsの取得
  // override
  //------------------------------
  function _get_screen_bounds_4_update_coord() {
    local _bounds = ::DlgMenuFrameBase._get_screen_bounds_4_update_coord();

    if (guide_frame) 
      _bounds.bottom = guide_frame.get_frame_rect().getTop();

    return _bounds;
  }

  //------------------------------
  // subitemインジケーター生成（内部関数）
  // override
  //------------------------------
  function _item_indicator_init(_index) {
    local itemindicator = ::SubitemWindowFrameBase._item_indicator_init(_index);

    local subitem		= subitemList[_index];
    local itemstate		= itemStateList[_index];

    if ( itemindicator != null ) {
      itemindicator.set_pos_center( subitem.left + subitem.width/2, subitem.getTop() + ::ItemIndicator.MOTION_BASE_OFFSET_Y + ITEMINDICATOR_OFFSET_Y, subitem.height ); // 位置調整
      return itemindicator;
    }

    if ( ( subitem )
         &&	( _get_reference_item(_index).subitem )
         &&	( itemstate != MenuItemStatus.DISABLE )
         ) {
      local type = null;
      local posy;
      local opacity = 255;

      type = 1;
      posy = subitem.getTop();
      if ((_get_reference_item(_index).subitem.types & (SettingSubItemTypes.INHERRITED_SUBITEM_CLASS-1)) == SettingSubItemTypes.STRINGS_PARAGRAPH) {
        posy += subitem.height + space_y;
      }

      posy += ::ItemIndicator.MOTION_BASE_OFFSET_Y + ITEMINDICATOR_OFFSET_Y;

      if ( subitem_x ) {
        itemindicator = ItemIndicator();
        itemindicator.subitem = subitem_x;
        if ( type == 1 ) {
          itemindicator.init(subitem_x.index_min(),
                             subitem_x.index_max(),
                             type,
                             false,
                             opacity
                             );

          // 表示幅の半分サイズ
          itemindicator.set_size( subitem.get_total_width() / 2 );
        }
        else {
          itemindicator.init(subitem_x.index_min(),
                             subitem_x.index_max(),
                             type,
                             true,
                             opacity
                             );

          itemindicator.set_size( null, subitem.height );
        }

        // 左詰
        itemindicator.set_pos_left( subitem.left_fix, posy, subitem.height );
      }

      if ( subitem_y ) {
        local itemindicator_y = ItemIndicator();
        itemindicator_y.subitem = subitem_y;
        if ( type == 1 ) {
          itemindicator_y.init(subitem_y.index_min(),
                             subitem_y.index_max(),
                             type,
                             false,
                             opacity
                             );

          // 表示幅の半分サイズ
          itemindicator_y.set_size( subitem.get_total_width() / 2 );
        }
        else {
          itemindicator_y.init(subitem_y.index_min(),
                             subitem_y.index_max(),
                             type,
                             true,
                             opacity
                             );

          itemindicator_y.set_size( null, subitem.height );
        }

        // 右詰
        itemindicator_y.set_pos_right( subitem.right_fix, posy, subitem.height );
        if ( itemindicator ) {
          // Ｘ座標表示の子供としてリンクさせる
          itemindicator.next = itemindicator_y;
        }
        else {
          itemindicator = itemindicator_y;
        }
      }
    }

    return itemindicator;
  }

  function _create_setting_subitem(_index, _itemKey, _item_param, _subitem_param) {
    local ret = ::SubitemWindowFrameBase._create_setting_subitem(_index, _itemKey, _item_param, _subitem_param);
		
    if (!ret && _subitem_param) {
      switch (_itemKey) {
      case "SizeXY":
        ret = SettingScreenSubItem__SizeXY(this, _item_param, 0, 0, 0);
        subitem_x = _create_setting_subitem(null, "SizeX", param["SizeX"], param["SizeX"].subitem);
        subitem_y = _create_setting_subitem(null, "SizeY", param["SizeY"], param["SizeY"].subitem);
        ret.set_subitem_x(subitem_x);
        ret.set_subitem_y(subitem_y);
        break;
      case "PosXY":
        ret = SettingScreenSubItem__PosXY(this, _item_param, 0, 0, 0);
        subitem_x = _create_setting_subitem(null, "PosX", param["PosX"], param["PosX"].subitem);
        subitem_y = _create_setting_subitem(null, "PosY", param["PosY"], param["PosY"].subitem);
        ret.set_subitem_x(subitem_x);
        ret.set_subitem_y(subitem_y);
        break;
      }
    }

    return ret;
  }

  //------------------------------
  // 表示座標のload/save
  //------------------------------
  function _load_coord() {
    local w_coord = null;

    w_coord = ::g_systemdata.get_value(SystemDataValueIndex.WINDOW_INFO).get_coord_by_key(main_itemKey);
    if (w_coord) {
      set_coord( w_coord.x, w_coord.y );
    }
  }

  function _save_coord() {
    _backup_coord();

    ::g_systemdata.get_value(SystemDataValueIndex.WINDOW_INFO).set_coord_by_key(main_itemKey, coord);
  }

  //------------------------------
  // ポーリング
  //------------------------------
  function _poll_move_x() {
    if (input.keyPressed(KEY.LEFT)) {
      adding.x -= 1.0;
    }
    else if (input.keyPressed(KEY.RIGHT)) {
      adding.x += 1.0;
    }
    
    if (_is_opelation_IM() == false) {
      local accl = 1.0;
      local add_count = 0;

      if (input.key(KEY.L)) {
        add_count ++;
      }
      if (input.key(KEY.R)) {
        add_count ++;
      }

      if (add_count) 
        accl = base_accl * add_count;

      adding.x += input.getAnalogStickX() * analog_accl;

      adding.x *= accl;

    }

    adding.x = _halfup_float2integer(adding.x);

    return (adding.x != 0);
  }

  function _poll_move_y() {
    if (input.keyPressed(KEY.UP)) {
      adding.y -= 1.0;
    }
    else if (input.keyPressed(KEY.DOWN)) {
      adding.y += 1.0;
    }

    if (_is_opelation_IM() == false) {
      local accl = 1.0;
      local add_count = 0;

      if (input.key(KEY.L)) {
        add_count ++;
      }
      if (input.key(KEY.R)) {
        add_count ++;
      }

      if (add_count) 
        accl = base_accl * add_count;

      adding.y += input.getAnalogStickY() * analog_accl;

      adding.y *= accl;

    }

    adding.y = _halfup_float2integer(adding.y);

    return (adding.y != 0);
  }

  function _poll_select() {
    local changed = MenuFramePollResult.NONE;
    local adding_sub = 0;
    local subitem = subitemList[0];

    // key入力
    if (input.keyPressed(KEY.LEFT)) {
      adding_sub = -1;
    }
    else if (input.keyPressed(KEY.RIGHT)) {
      adding_sub = 1;
    }
    else {
      if ( this.check_secret_flag(0, input, main_itemKey) ) {
        changed = MenuFramePollResult.SECRET_OPENED;
      }
    }

    // 左右が入った（サブアイテム）
    if (0 != adding_sub) {
      if (subitem) {
        local subitem_index = subitem.index;
        subitem.move_cursor(this, adding_sub);
        if (subitem_index != subitem.index) {
          changed = MenuFramePollResult.SUBITEM_CHANGED;
        }
      }
    }

    return changed;
  }

  function poll() {
    local changed = MenuFramePollResult.NONE;
    local res;
    local flip_y = 1;

    adding.x = 0.0;
    adding.y = 0.0;

    switch (window_param.operation[ope_mode]) {
    case "Select":
      changed = _poll_select();
      break;

    case "MoveWindow":
      _poll_move_x();
      _poll_move_y();
      coord.x += adding.x;
      coord.y += adding.y;
      _update_coord();

      // 点滅タイマー
      blink_timer = ++blink_timer % 60;
      layer.visible = true;
      if ( ( adding.x == 0.0 )
           &&	( adding.y == 0.0 )
           ) {
        if( blink_timer >= 30 ) {
          layer.visible = false;
        }
      }
      else {
        blink_timer = 0;
      }
      break;

    case "SizeFree":
      flip_y = -1;
    case "MoveFree":
      res = _poll_move_x();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      res = _poll_move_y();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      adding.y *= flip_y;
      _move_cursor__correct_operation_IM(subitem_x, adding.x);
      _move_cursor__correct_operation_IM(subitem_y, adding.y);
      break;

    case "SizeX":
    case "MoveX":
      changed = _poll_move_x();
      _move_cursor__correct_operation_IM(subitem_x, adding.x);
      break;
  
    case "SizeY":
      flip_y = -1;
    case "MoveY":
      res = _poll_move_y();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      adding.y *= flip_y;
      _move_cursor__correct_operation_IM(subitem_y, adding.y);
      break;
    }

    // メーター表示アニメーションのために毎サイクル更新判定を行う
    foreach (i, itemindicator in itemindicatorList) {
      if (itemindicator) {
        local opacity = 255;
        itemindicator.update( null, opacity );
      }
    }

    return changed;
  }

  //------------------------------
  // 整数倍操作？
  //------------------------------
  function _is_opelation_IM() {
    local ret = false;

    if ( opelation_IM && input.key(KEY_IM) ) 
      ret = true;

    return ret;
  }

  //------------------------------
  // 整数倍補正付きsubitem_indicator.move_cursor()
  //------------------------------
  function _move_cursor__correct_operation_IM(subitem_indicator, adding) {
    if (_is_opelation_IM() == false) {
      subitem_indicator.move_cursor(this, adding);
      return;
    }

    local grid = 100;

    local subitem_index = subitem_indicator.index;

    if (adding > 0) {
      if ((subitem_index + grid) < 0) 
        subitem_index += 1;
      else 
        subitem_index += grid;
      subitem_index /= grid;
      subitem_index *= grid;
    }
    else if (adding < 0) {
      if ((subitem_index - grid) < 0) 
        subitem_index -= grid;
      else 
        subitem_index -= 1;
      subitem_index /= grid;
      subitem_index *= grid;
    }

    if (adding != 0) {
      local index_max = subitem_indicator.index_max();
      {
        if (index_max < 0) {
          index_max -= grid-1;
        }
        index_max /= grid;
        index_max *= grid;
      }
      local index_min = subitem_indicator.index_min();
      {
        if (index_min > 0) {
          index_min += grid-1;
        }
        index_min /= grid;
        index_min *= grid;
      }

      if (subitem_index < index_min) {
        subitem_index = index_min;
      }
      else if (subitem_index > index_max) {
        subitem_index = index_max;
      }
    }

    // SE再生
    if (subitem_indicator.index != subitem_index) {
      if (subitem_indicator.index < subitem_index) 
        ::g_menu_sound.on_value_inc();
      else 
        ::g_menu_sound.on_value_dec();
    }

    subitem_indicator.index = subitem_index;
    subitem_indicator.move_cursor(this, 0);
  }

  //------------------------------
  // モード変更
  //------------------------------
  function _change_mode(endof = false) {
    layer.visible = true;

    if (ope_mode != null) {
      switch (window_param.operation[ope_mode]) {
      case "Select":
        break;

      case "MoveWindow":
        blink_timer = null;
        under_wipe.close(false, 30, 0x0000);
        break;

      case "SizeFree":
      case "SizeX":
      case "SizeY":
        opelation_IM = false;
        break;

      case "MoveFree":
      case "MoveX":
      case "MoveY":
        break;
      }
    }

    if (ope_mode == null) 
      ope_mode = -1;

    ope_mode ++;
    if (ope_mode >= window_param.operation.len()) 
      ope_mode = 0;

    if (endof == false) {
      switch (window_param.operation[ope_mode]) {
      case "Select":
        break;

      case "MoveWindow":
        blink_timer = 0;
        under_wipe.open(false, 30, 0x00c0);
        break;

      case "SizeFree":
      case "SizeX":
      case "SizeY":
        opelation_IM = true;
        break;

      case "MoveFree":
      case "MoveX":
      case "MoveY":
        break;
      }
    }

    guide_frame.set(null, window_param[ window_param.operation[ope_mode] ].guideKey);
  }


  //------------------------------
  // 実行処理
  //------------------------------
  function exec(_parentFrame, _itemKey) {
    local game_exit = false;
		
    main_itemKey = _itemKey;
    ope_mode = null;
		
		
    _change_mode();
		
    _load_coord();
    open(_parentFrame);
    guide_frame.open();
		
    local loop_exit = false;
    while (!loop_exit && !game_exit) {
      game_exit = session_wait_check();
      if (game_exit) {
        _change_mode(true);
        break;
      }

      // 時間で説明表示を消す
      local recover_from_hide = false;
      if (input.key(KEY.ALL)) {
        guide_frame.keep_alive();
        if (layer.visible == false) {
          layer.visible     = true;
          recover_from_hide = true;
        }
      }
      else {
        if ( guide_frame.is_vanished() ) {
          layer.visible = false;
        }
      }

      if ( recover_from_hide && (null == blink_timer) ) {
        // 表示復帰したフレームは何もしない
      }
      else if (input.keyPressed(KEY_BACK)) {
        _change_mode(true);
        loop_exit = true; // 終了
      }
      else if (input.keyPressed(KEY_MODE)) {
        // SE再生
        ::g_menu_sound.on_enter();
        _change_mode();
      }
      else {
        local poll_result = this.poll();
        if ( poll_result != MenuFramePollResult.NONE )  {
          switch (main_itemKey) {
          case "AutoSize":
            backup();
            local value = ::setting_subitem_get_value(param[main_itemKey]["subitem"], get_subitem_index(main_itemKey));
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_auto( value );
            _set_subitem_index__size_xy(param);
            _set_screen_parameter(param, true);
            reset(this);
            break;

          case "SizeXY":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_x( get_subitem_index("SizeX") );
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_y( get_subitem_index("SizeY") );
            // MANUAL時のみsystemdataのmanual_size_x/yを更新
            if (param["AutoSize"].subitem.index == ::setting_screen_get_spec_size_auto_index__MANUAL(param)) {
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x( get_subitem_index("SizeX") );
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y( get_subitem_index("SizeY") );
            }
            _set_screen_parameter(param, false);
            reset(this);
            break;

          case "PosXY":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_pos_x( get_subitem_index("PosX") );
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_pos_y( get_subitem_index("PosY") );
            _set_screen_parameter(param, false);
            reset(this);
            break;

          case "AspectRatio":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_ratio( get_subitem_index(main_itemKey) );
            _set_screen_parameter(param, true);
            reset(this);
            break;

          case "Scanline":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_scanline( get_subitem_index(main_itemKey) );
            _set_screen_parameter(param, false);
            // reset(this);
            break;

          case "Smoothing":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_smoothing( get_subitem_index(main_itemKey) );
            _set_screen_parameter(param, false);
            // reset(this);
            break;

          case "Wallpaper":
            backup();
            if ( poll_result == MenuFramePollResult.SECRET_OPENED )  {
              local secretOpened = param["Wallpaper"].secretOpened;
              local preOpened = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper_secret_opened();
              if (preOpened != secretOpened) {
                ::g_menu_sound.on_enter();
                ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper_secret_opened(secretOpened);
                ::setting_screen_update_itemstate__wallpaper(param, this);
              }
            }
            else {
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_wallpaper( get_subitem_index(main_itemKey) );
              _set_screen_parameter(param, false);
              // reset(this);
            }
            break;

          case "3DMode":
            if ( poll_result == MenuFramePollResult.SECRET_OPENED )  {
              local secretOpened = param["3DMode"].secretOpened;
              local preOpened = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_3d_mode_secret_opened();
              if (preOpened != secretOpened) {
                ::g_menu_sound.on_enter();
                ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_secret_opened(secretOpened);
                ::setting_screen_update_itemstate__3d(param, this, false, true);
              }
              break;
            }
            // fall through
          case "3DDepth":
          case "3DOffset":
            backup();
            local value_3d = this.get_subitem_value(ope_mode);
            setting_screen_change_3d(param, this, main_itemKey, value_3d);
            reset(this);
            break;

          case "RotateMode":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_rot_mode( get_subitem_index(main_itemKey) );
            _set_subitem_index__size_xy(param);
            _set_screen_parameter(param, true);
            reset(this);
            break;
          }
        }
      }

      guide_frame.draw();
      wait(0);
    }

    // SE再生
    if (loop_exit) {
      ::g_menu_sound.on_back();
    }

    guide_frame.close();
    close();
    _save_coord();
		
    guide_frame = null;
		
    return game_exit;
  }

};


// ----
// 操作ガイドをモーションだけにして作ります
class MenuGuideFrame_motion {
    m_rsc = null;
    m_layer = null;
    m_motion = null;

  //------------------------------
  // 初期化
  //------------------------------
  function init() 
  {
    // リソースロード
    m_rsc = Resource();
    m_rsc.load( conv_path("motion/title_ui_option.psb") );
    while (m_rsc.loading) wait(0);
  }
  //------------------------------
  function open(_is_wait = true) 
  {
    // レイヤ作成
    m_layer = ScaledLayer();
    m_layer.priority  = PRIORITY_NOTIFY_LAYER; // プライオリティを極小にして絶対手前に表示されるようにする。
    m_layer.smoothing = true;
    m_layer.registerMotionResource( m_rsc.find(conv_path("motion/title_ui_option.psb")) ); // レイヤにモーションリソースを登録
    m_layer.registerMotionResource( ::g_common_ui_rsc ); // レイヤに共通UIモーションリソースを登録

    m_motion = Motion(m_layer);
    m_motion.visible = true;
    m_motion.chara = "screen_size_setting";
    m_motion.play("stand", 0);

//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign )
        m_motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
    }

    m_motion.progress(1);
  }
  function close(_is_wait = true) 
  {
  }

  function set(msgKey, guideKey = null, is_wait = true) {}
};

//モーションをつかったサブアイテムウインドー
class SettingScreenSubitemWindowFrame_motion extends SettingScreenSubitemWindowFrame {

  m_backup_sixe_x = null;
  m_backup_sixe_y = null;
  m_backup_manual_sixe_x = null;
  m_backup_manual_sixe_y = null;

  constructor() {
    ::SubitemWindowFrameBase.constructor();

    base_accl   = 5.0;
    analog_accl = 5.0;

    adding = Coord();

    opelation_IM = false;

    under_wipe = WipeFrame();
    under_wipe.init();
    under_wipe.setPriority(layer.priority-1);

    guide_frame = MenuGuideFrame_motion();
    guide_frame.init();

    m_backup_sixe_x = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_x( );
    m_backup_sixe_y = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_size_y( );
    m_backup_manual_sixe_x = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_x( );
    m_backup_manual_sixe_y = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_manual_size_y( );
  }

  //------------------------------
  // _update_coord()用のscreen_boundsの取得
  // override
  //------------------------------
  function _get_screen_bounds_4_update_coord() {
    local _bounds = ::DlgMenuFrameBase._get_screen_bounds_4_update_coord();
    return _bounds;
  }

  function poll() {
    local changed = MenuFramePollResult.NONE;
    local res;
    local flip_y = 1;

    adding.x = 0.0;
    adding.y = 0.0;

    switch (window_param.operation[ope_mode]) {
    case "Select":
      changed = _poll_select();
      break;

    case "MoveWindow":
      _poll_move_x();
      _poll_move_y();
      coord.x += adding.x;
      coord.y += adding.y;
      _update_coord();

      // 点滅タイマー
      blink_timer = ++blink_timer % 60;
      layer.visible = true;
      if ( ( adding.x == 0.0 )
           &&	( adding.y == 0.0 )
           ) {
        if( blink_timer >= 30 ) {
          layer.visible = false;
        }
      }
      else {
        blink_timer = 0;
      }
      break;

    case "SizeFree":
      flip_y = -1;
    case "MoveFree":
      res = _poll_move_x();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      res = _poll_move_y();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      adding.y *= flip_y;
      _move_cursor__correct_operation_IM(subitem_x, adding.x);
      _move_cursor__correct_operation_IM(subitem_y, adding.y);
      break;

    case "SizeX":
    case "MoveX":
      changed = _poll_move_x();
      _move_cursor__correct_operation_IM(subitem_x, adding.x);
      break;
  
    case "SizeY":
      flip_y = -1;
    case "MoveY":
      res = _poll_move_y();
      if (res)
        changed = MenuFramePollResult.MOVED_COORD;
      adding.y *= flip_y;
      _move_cursor__correct_operation_IM(subitem_y, adding.y);
      break;
    }

    return changed;
  }

  //------------------------------
  // 実行処理
  //------------------------------
  function exec(_parentFrame, _itemKey) {
    local game_exit = false;
    layer.visible = false;
    main_itemKey = _itemKey;
    ope_mode = null;
    _change_mode();
    _load_coord();
    // キーリピート 設定
    this._push_key_repeat(KEY.LEFT | KEY.RIGHT | KEY.UP | KEY.DOWN);


    guide_frame.open();

//モーションの初期更新
    _update_motion();

    local loop_exit = false;
    while (!loop_exit && !game_exit) {
      ::util_update_button_motion( guide_frame.m_motion );

      // 時間で説明表示を消す
      local recover_from_hide = false;
      layer.visible = false;

//L2かR2を押している間、ガイドモーションの表示を消します
      if (input.key(KEY.L2) || input.key(KEY.R2)) {
        guide_frame.m_motion.visible = false;
        while (input.key(KEY.L2) || input.key(KEY.R2)) wait(0);
        guide_frame.m_motion.visible = true;
      }

      if ( recover_from_hide && (null == blink_timer) ) {
        // 表示復帰したフレームは何もしない
      }
      else if (input.keyPressed(KEY.A)) {
        _change_mode(true);
        loop_exit = true; // 終了
      } else if (input.keyPressed(KEY.B)) {
        _change_mode(true);
        loop_exit = true; // 終了

        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_x( m_backup_sixe_x );
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_y( m_backup_sixe_y );
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x( m_backup_manual_sixe_x );
        ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y( m_backup_manual_sixe_y );
      }
      else {
        local poll_result = this.poll();
        if ( poll_result != MenuFramePollResult.NONE )  {
          switch (main_itemKey) {
          case "SizeXY":
            backup();
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_x( get_subitem_index("SizeX") );
            ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_size_y( get_subitem_index("SizeY") );
            // MANUAL時のみsystemdataのmanual_size_x/yを更新
            if (param["AutoSize"].subitem.index == ::setting_screen_get_spec_size_auto_index__MANUAL(param)) {
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_x( get_subitem_index("SizeX") );
              ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).set_manual_size_y( get_subitem_index("SizeY") );
            }
            _set_screen_parameter(param, false);

            _update_motion();

            reset(this);
            break;
          }
        }
      }

      wait(0);
    }

    // SE再生
    if (loop_exit) {
      ::g_menu_sound.on_back();
    }

    _save_coord();

    guide_frame = null;

    return game_exit;
  }

  function _update_motion() {
    local index = get_subitem_index("SizeX");
    local _motion = null;
    for(local i=0;i<4;i++) {
      _motion = guide_frame.m_motion.getLayerMotion(format("set02_state_1_%1d",i));
      if (_motion) _motion.setVariable("num",index % 10);
      index /= 10;
    }

    index = get_subitem_index("SizeY");
    for(local i=0;i<4;i++) {
      _motion = guide_frame.m_motion.getLayerMotion(format("set02_state_2_%1d",i));
      if (_motion) _motion.setVariable("num",index % 10);
      index /= 10;
    }
  }
}
