//----------------------------------------------------------------------
// メニューBG
//----------------------------------------------------------------------

class MenuBG extends MotionProcessBase
{
	ssbv_mode = null;

	bg_num = null;

	at_first = null;

	menu_bg_thread = null;

	m_debug_safe_screen = null;

	static menu_bg_chara_name  = "bg";
	static menu_bg_motion_name = "stand";

	static use_cancel_process = true;

	static notify_process_end   = "menu_bg_process_end";
	static notify_process_start = "menu_bg_process_start";

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_layerFolder = null) 
	{
		// プライオリティを極大にして絶対奥に表示されるようにする。
		layer_priority = PRIORITY_BG_LAYER;

		// layerの自動分割閾値（0：分割しない）
		layer_split_threshold_x = 0;
		layer_split_threshold_y = 0;

		anime_fade_time = FRAME_MENU_BG_FADE;

//外部からレイヤーフォルダー指定できるようにしました
		if (_layerFolder != null)
			::MotionProcessBase.constructor(0, _layerFolder);
		else
			::MotionProcessBase.constructor(0, ::util_get_menu_bg_layerFolder());

		local scale = get_scale_value_to_fit_wide();
		this.set_motion_zoom(scale, scale);

		ssbv_mode = 0;

		// param生成
		this._create_param();

		index = 
		index_new = 0;

		at_first = true;

		// debug
		setSafeScreenBoundsView(ssbv_mode);

		// thread起動
		menu_bg_thread = fork( _menu_bg_thread_func.bindenv(this) );

	}

	//------------------------------
	// param生成
	//------------------------------
	function _create_param()
	{
		bg_num        = g_systemdata.get_wallpaper_num(true);

		// paramを生成する

		if (param) param = null;
		if (layout) layout = null;
		layout = [];
		param = {};
		param.layout <- layout;

		for (local i=0; i<bg_num; i++) 
		{
			local itemKey = format("bg_%04d", i);
			local item;

			layout.append( itemKey );
			param[itemKey] <- {};
			item = param[itemKey];

			local filename = null;
			if (i == 0) 
				filename = MENU_BG_MOTION_PATH;
			else 
				filename = g_systemdata.get_wallpaper_filename(i);
			
			item["datafile"] <- conv_path(filename);
			item["chara"]    <- menu_bg_chara_name;
			item["motion"]   <- menu_bg_motion_name;
		}

	}

	//------------------------------
	// セーフ領域 表示モード 取得
	// (0:disable, 1:enable16:9, 2:enable4:3)
	//------------------------------
	function getSafeScreenBoundsView() 
	{
		return ssbv_mode;
	}

	//------------------------------
	// セーフ領域 表示モード 設定
	// (0:disable, 1:enable16:9, 2:enable4:3)
	//------------------------------
	function setSafeScreenBoundsView(_mode) 
	{
		if (_mode > 0 && _mode < 3) 
		{
			ssbv_mode = _mode;
			if (layer && ssbv_mode) 
			{
				local layer_scale = layer.getFitScale();
				local rect = SystemEtc.getSafeScreenBounds();
				print(
					"SystemEtc.getSafeScreenBounds()" + 
					"\nrect.left   :" + rect.left.tostring() + 
					"\nrect.top    :" + rect.top.tostring() + 
					"\nrect.right  :" + rect.right.tostring() + 
					"\nrect.bottom :" + rect.bottom.tostring() + 
					"\nrect.width  :" + rect.width.tostring() + 
					"\nrect.height :" + rect.height.tostring() + 
					"\n(layer.zoom :" + layer_scale.tostring() + 
					")\n"
				);
				// （layerのclippingはlayer.zoomに影響される）
				if (layer_scale < 1.0) 
				{
					local invert = 1.0 / layer_scale;
					foreach (key, val in rect) 
					{
						rect[key] *= invert;
					}
					print(
						"Re-Scale SafeScreenBounds" + 
						"\nrect.left   :" + rect.left.tostring() + 
						"\nrect.top    :" + rect.top.tostring() + 
						"\nrect.right  :" + rect.right.tostring() + 
						"\nrect.bottom :" + rect.bottom.tostring() + 
						"\nrect.width  :" + rect.width.tostring() + 
						"\nrect.height :" + rect.height.tostring() + 
						"\n"
					);
				}
				if (ssbv_mode == 2) 
				{
					local w = (rect.height / 3.0) * 4.0;
					if (rect.width > w + 20.0) 
					{
						// 4:3化
						rect.left  = - w / 2;
						rect.right =   w / 2;
						rect.width =   w;
					}
					print(
						"4:3 SafeScreenBounds mode" + 
						"\nrect.left   :" + rect.left.tostring() + 
						"\nrect.top    :" + rect.top.tostring() + 
						"\nrect.right  :" + rect.right.tostring() + 
						"\nrect.bottom :" + rect.bottom.tostring() + 
						"\nrect.width  :" + rect.width.tostring() + 
						"\nrect.height :" + rect.height.tostring() + 
						"\n"
					);
				}
				print("------------\n");
				if (layer) 
				{
					layer.setClip(rect.left, rect.top, rect.width, rect.height);
				}
				// 現在の解像度でのセーフ領域の表示/非表示
				// （m2libでデバッグ表示がサポートされている場合）
				SystemEtc.setDrawSafeScreenBounds(true);
				this._set_debug_safe_screen(true, rect);
			}
		}
		else 
		{
			ssbv_mode = 0;
			if (layer) 
			{
				layer.resetClip();
			}
			// 現在の解像度でのセーフ領域の表示/非表示
			// （m2libでデバッグ表示がサポートされている場合）
			SystemEtc.setDrawSafeScreenBounds(false);
			this._set_debug_safe_screen(false, null);
		}
	}

	//------------------------------
	// on_process()を回すthread
	// threadインスタンスはmenu_bg_threadに格納
	//------------------------------
	function _menu_bg_thread_func()
	{
		while (1) 
		{
			if (is_process()) 
			{
				on_process();
				wait(0);
			}
			else 
			{
				notify( notify_process_end );
				wait( notify_process_start );
			}
		}
	}

	//------------------------------
	// シーケンス処理の完了を待つ
	//------------------------------
	function wait_process() 
	{
		notify( notify_process_start );
		wait( notify_process_end );
	}

	//------------------------------
	// 開く
	//------------------------------
	function open(_async=false) 
	{
		if (motion && motion.visible) return;

		if (at_first) 
		{
			index = index_new = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper();
			at_first = false;
		}

		if (use_cancel_process) 
			cancel_process();

		// シーケンス処理の完了を待つ
		wait_process();

		local res = open_seq();

		if (res)
		{
			if (_async) 
			{
				notify( notify_process_start );
			}
			else 
			{
				// シーケンス処理の完了を待つ
				wait_process();
			}
		}
	}

	//------------------------------
	// 閉じる
	//------------------------------
	function close(_async=false)
	{
		if (!motion) return;
		if (!motion.visible) return;

		if (use_cancel_process) 
			cancel_process();

		// シーケンス処理の完了を待つ
		wait_process();

		local res = close_seq(false);

		if (res)
		{
			if (_async) 
			{
				notify( notify_process_start );
			}
			else 
			{
				// シーケンス処理の完了を待つ
				wait_process();
			}
		}
	}

	//------------------------------
	// 切り替え
	//------------------------------
	function change(_async = false, _force_change = false)
	{
		if (at_first) 
		{
			open(_async);
			return;
		}

		this._create_param();

		local _index = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).get_wallpaper();
//		if (use_cancel_process) 
//			cancel_process();

		// シーケンス処理の完了を待つ
//		wait_process();

		// process最適化：ON
		optimize_process = true;

		local res = change_seq( _index - index_new, null, _force_change );

		if (res)
		{
			if (_async) 
			{
				notify( notify_process_start );
			}
			else 
			{
				// シーケンス処理の完了を待つ
				wait_process();
			}
		}
	}

	//------------------------------
	// 表示／非表示
	//------------------------------
	function setVisible(_b)
	{
		if (motion) 
		{
			if (motion.visible != _b) 
			{
				motion.visible = _b;
				if (_b) motion.opacity = 255;
				else    motion.opacity = 0;
			}
		}
		if (layer) 
		{
			layer.visible = _b;
		}
	}
	function visible(_b)
	{
		setVisible(_b);
	}

	//------------------------------
	// 解放
	// （MenuBGのインスタンスを破棄する前に、明示的に呼んで下さい）
	//------------------------------
	function pre_release()
	{
		cancel_process();

		// シーケンス処理の完了を待つ
		wait_process();

		local res = release_seq();

		// シーケンス処理の完了を待つ
		wait_process();
	}

	//------------------------------
	function _set_debug_safe_screen(_visible, _rect) {
      if (_visible) {
        local coords = [
                        { left = -SCREEN_XSIZE/2, top = -SCREEN_YSIZE/2, width = (SCREEN_XSIZE - _rect.width)/2, height = SCREEN_YSIZE },
                        { left =  _rect.right,    top = -SCREEN_YSIZE/2, width = (SCREEN_XSIZE - _rect.width)/2, height = SCREEN_YSIZE },
                        { left = -SCREEN_XSIZE/2, top = -SCREEN_YSIZE/2, width = SCREEN_XSIZE, height = (SCREEN_YSIZE - _rect.height)/2 },
                        { left = -SCREEN_XSIZE/2, top = _rect.bottom,    width = SCREEN_XSIZE, height = (SCREEN_YSIZE - _rect.height)/2 },
                        ];
        m_debug_safe_screen = [];
        for (local no = 0; no < coords.len(); no++) {
          m_debug_safe_screen.append( WipeFrame() );
          m_debug_safe_screen[no].init();
          m_debug_safe_screen[no].setColorWeight(0x008000ff);
          m_debug_safe_screen[no].layer.setClip(coords[no].left, coords[no].top, coords[no].width, coords[no].height);
          m_debug_safe_screen[no].open(false, 1, 64);
        }
      }
      else {
        if (m_debug_safe_screen) { 
          for (local no = 0; no < m_debug_safe_screen.len(); no++) {
            m_debug_safe_screen[no].close(true, 1, 0);
            m_debug_safe_screen[no] = null;
          }
          m_debug_safe_screen = null;
        }
      }
    }
};
