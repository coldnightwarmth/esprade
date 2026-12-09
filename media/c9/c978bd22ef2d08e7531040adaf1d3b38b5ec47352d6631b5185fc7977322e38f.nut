//----------------------------------------------------------------------
// 画面フェード用
//----------------------------------------------------------------------

class WipeFrame
{
	rsc = null;
	layer = null;
	motion = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor() 
	{
	}

	//------------------------------
	// 初期化
	//------------------------------
	function init() 
	{
		// 必要なリソースをロード
		local wipe_motion_path = conv_path(MENU_WIPE_MOTION_PATH);
		rsc = Resource();
		rsc.load(
				wipe_motion_path
		);
		while (rsc.loading)
			wait(0);

		// レイヤを作成
		layer = ScaledLayer();
		layer.smoothing = true; // レイヤスムージング
		layer.registerMotionResource(rsc.find(wipe_motion_path)); // レイヤにモーションリソースを登録

		// モーションを作成
		motion = Motion(layer);
		motion.visible = true;
		motion.chara = "plate";	// メニューのmotionキャラ名

		// 
		setDefault();

		motion.play("stand", 0);
//		while (motion.playing)
//			wait(0);

	}



	//------------------------------
	// 設定値初期化
	//  表示優先・カラー・透過度
	//------------------------------
	function setDefault()
	{
		if (layer)
		{
			layer.priority = PRIORITY_WIPE_LAYER;
			layer.visible = false;
		}

		if (motion)
		{
			motion.colorWeight = (0x000000 << 8) | MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA;
			motion.opacity = 0;
		}
	}

	//------------------------------
	// カラー変更
	//------------------------------
	function setColorWeight(color)
	{
		if (!motion) return;

		motion.colorWeight = color;
	}

	function getColorWeight()
	{
		if (!motion) return (0x000000 << 8) | MOTION_COLOR_WEIGHT_CENTER_VALUE_ALPHA;

		return motion.colorWeight;
	}

	function getOpacity()
	{
		if (!motion) return 0;

		return motion.opacity;
	}

	//------------------------------
	// プライオリティ変更
	//------------------------------
	function setPriority(prio)
	{
		if (!layer) return;

		layer.priority = prio;
	}

	function getPriority()
	{
		if (!layer) return PRIORITY_WIPE_LAYER;

		return layer.priority;
	}



	//------------------------------
	// 開く
	//------------------------------
	function open(is_wait=true, frame=30, opacity=255,_zoom = 1.0) 
	{
		if (!motion) return;

		layer.visible = true;

		layer.setZoom(_zoom);

		motion.animateOpacity(opacity, frame, 0);
		while (is_wait && motion.animating) 
			wait(0);
	}

	//------------------------------
	// 閉じる
	//------------------------------
	function close(is_wait=true, frame=30, opacity=0)
	{
		if (!motion) return;

		motion.animateOpacity(opacity, frame, 0);
		while (is_wait && motion.animating) 
			wait(0);

		if (is_wait)
			layer.visible = false;
	}

	//------------------------------
	// 表示切替
	//------------------------------
	function setVisible(mode)
	{
		if( motion )
		{
			motion.visible = mode;
		}
		if (layer) 
		{
			layer.visible = mode;
		}
	}

	//------------------------------
	// 表示切替
	//------------------------------
	function isFade()
	{
		local ret = false;
		if (motion && motion.animating) 
			ret = true;
		return ret;
	}
};


//----------------------------------------------------------------------
// NowLoading
//----------------------------------------------------------------------

class MenuNowLoading
{
	rsc = null;
	layer = null;
	layer_own = null;
	motion = null;
	resourcelId = null;
	visible_set = true;

	x = null;
	y = null;

	chara_type = null;

	m_tips_no = null;

	static chara = [
		"now_loading",
		"now_connecing",
		"please_wait",
		"make_savedata",
		"gallery_loading",
	];

	nowloading_motion_path = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor() 
	{
		nowloading_motion_path = conv_path(MENU_NOWLOADING_MOTION_PATH);
	}

	//------------------------------
	// 初期化
	//------------------------------
	function init() 
	{
		local _load_files = [nowloading_motion_path];

//追加のモーション
		local title_prof = ::get_current_title_prof();
		if ("loading_motion_added" in title_prof) {
			foreach(_file in title_prof.loading_motion_added)
				_load_files.append(conv_path(_file));
		}

		// 必要なリソースをロード
		rsc = Resource();
		rsc.load(_load_files);
		while (rsc.loading) wait(0);

		x = 0;
		y = 0;
	}

	//------------------------------
	// 
	//------------------------------
	function setCoord(_x, _y) 
	{
		x = _x;
		y = _y;

		if (motion) 
			motion.setCoord(x, y);
	}

	//------------------------------
	// 開く
	//------------------------------
	function open(_type, _layer=null) 
	{
		if (motion) return;

		chara_type = _type;
		if (chara_type < 0 || chara_type >= NowLoadingTypes.ENUM_MAX_NUM) 
		{
			return;
		}
		
		layer = _layer;
		
		if (!layer) 
		{
			if (chara_type == NowLoadingTypes.MAKE_SAVEDATA || chara_type == NowLoadingTypes.NOW_PLEASEWAIT) {
				layer_own = ScaledLayer(util_get_session_dialog_layerFolder());
//				layer_own.priority = PRIORITY_NOTIFY_DIALOG_LAYER;//モーションダイアログのプライオリティー
// プライオリティを最大にして絶対手前に表示されるようにする。
				layer_own.priority = PRIORITY_WIPE_LAYER; // プライオリティ：
			} else {
			// レイヤを作成
				layer_own = ScaledLayer();
				layer_own.priority = PRIORITY_NOWLOADING_LAYER; // プライオリティ：
			}

			layer_own.smoothing = true;                     // レイヤスムージング
			layer_own.visible = true;

			layer = layer_own;
		}

		// レイヤにモーションリソースを登録
		resourcelId = layer.registerMotionResource(rsc.find(nowloading_motion_path));

//追加のモーション
		local title_prof = ::get_current_title_prof();
		if ("loading_motion_added" in title_prof) {
			foreach(_file in title_prof.loading_motion_added)
				layer.registerMotionResource(rsc.find(conv_path(_file)));
		}

		// モーションを作成
		motion = Motion(layer);
		motion.visible = visible_set;
		motion.chara = chara[chara_type];	// motionキャラ名

		setCoord(x, y);

		// 再生
		motion.play("stand", 0);

//NOWLOADING中のTIPS
		update_tips(0);
		if (chara_type == NowLoadingTypes.MAKE_SAVEDATA)
			motion.priority = 10;
	}

  function update_tips(_update = 0)
  {
//NOWLOADING中のTIPS
    if (chara_type == NowLoadingTypes.NOW_LOADING) {
      local title_prof = ::get_current_title_prof();
      if ("loading_tips_variable" in title_prof && "loading_tips_num" in title_prof && "loading_tips_variable_yajirushi" in title_prof) {
        if (_update == 0) {
          srand(System.getSystemMilliSecond());
          m_tips_no = (rand() % title_prof.loading_tips_num);
        } else if (_update == 1) {
          if (m_tips_no > 0) m_tips_no--;
        } else if (_update == 2) {
          if (m_tips_no < title_prof.loading_tips_num - 1) m_tips_no++;
        }
        motion.setVariable(title_prof.loading_tips_variable, m_tips_no );
        local _yajirushi = m_tips_no == 0 ? 0 : (m_tips_no == title_prof.loading_tips_num - 1 ? 2 : 1);
        motion.setVariable(title_prof.loading_tips_variable_yajirushi, _yajirushi);
      } else if ("loading_tips_variable" in title_prof && "loading_tips_num" in title_prof ) {
        srand(System.getSystemMilliSecond());
        m_tips_no = (rand() % title_prof.loading_tips_num);
        motion.setVariable(title_prof.loading_tips_variable, m_tips_no + 1);
      }
    }
  }

	//------------------------------
	// 動作させたまま表示だけ切り替え
	//------------------------------
	function setVisible(_b)
	{
		visible_set = _b;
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
	// 閉じる
	//------------------------------
	function close()
	{
		if (!motion) return;

		// 停止

		// モーションを削除
		motion = null;

		// レイヤからモーションリソースを削除
		layer.unregisterMotionResource(resourcelId);
		resourcelId = null;

		//レイヤーの削除
		layer = null;
		layer_own = null;

	}

	//------------------------------
	// 確認
	//------------------------------
	function is_open()
	{
		return (motion != null);
	}

};


function init_nowloading()
{
}


// ----
function init_wipe_and_nowloading()
{
  local wipe_motion_path       = conv_path(MENU_WIPE_MOTION_PATH);
  local nowloading_motion_path = conv_path(MENU_NOWLOADING_MOTION_PATH);//"motion/title_ui_loading.psb"
  local rsc = Resource();
  rsc.load([wipe_motion_path, nowloading_motion_path]);
  while (rsc.loading)
    wait(0);

  // 画面フェードを生成
  ::g_wipe = WipeFrame();
  ::g_wipe.init();

  // NowLoadingを定義
  ::g_menu_nowloading = MenuNowLoading();
  ::g_menu_nowloading.init();
}

g_thread_nowloading_tips_stop <- null;

function thread_nowloading_tips()
{
  local _count = 0;
  while(g_thread_nowloading_tips_stop != true) {
/*
    if (++_count >= 600) {
      _count = 0;
      ::g_menu_nowloading.update_tips();
    }
*/
    if (::g_input.keyPressed(KEY.LEFT)) {
      _count = 0;
      ::g_menu_nowloading.update_tips(1);
    } else if (::g_input.keyPressed(KEY.RIGHT)) {
      _count = 0;
      ::g_menu_nowloading.update_tips(2);
    }

    wait(0);
  }

}

