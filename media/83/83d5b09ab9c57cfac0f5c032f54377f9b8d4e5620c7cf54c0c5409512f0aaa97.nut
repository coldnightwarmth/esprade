//----------------------------------------------------------------------
// ダイアログ用の枠
//----------------------------------------------------------------------

class DialogFrame
{
	motion = null;
	mot_chara  = null;
	mot_name = null;
	bounds = null;
	opacity = null;
	opacity_sub = null;

	parts_size = null;

	m_anime_frame = null;
	m_enable_skip = null;

	//------------------------------
	// コンストラクタ
	// @param layer 枠を生成するレイヤ
	// @param _l 枠の左上X座標
	// @param _t 枠の左上Y座標
	// @param _w 枠の幅
	// @param _h 枠の大きさ
	//------------------------------
	constructor(layer, _mot_chara, _mot_name, _l, _t, _w, _h, _opacity=255) 
	{
		// モーション作成
		motion = Motion(layer);
		mot_chara = _mot_chara;
		mot_name = _mot_name;
		// バウンズを記録
		bounds = {
			l = _l.tofloat(),
			t = _t.tofloat(),
			w = _w.tofloat(),
			h = _h.tofloat(),
		};
		// 透明度
		opacity = _opacity;
		opacity_sub = 255;
		// ダイアログpartsの基本サイズ
		parts_size = 32.0;
		m_anime_frame = FRAME_DIALOG_ZOOM;
		m_enable_skip = false;
	}

	//------------------------------
	// opacity計算
	//------------------------------
	function _calc_opacity()
	{
		return (opacity * opacity_sub) / 255;
	}

	//------------------------------
	// 枠を開く
	//------------------------------
	function open(is_wait=true, motion_independentLayerInherit=true) 
	{
		// モーションンの再生を開始
//		motion.chara = "フレーム";
//		motion.motion = "stay";
		motion.chara = mot_chara;
		motion.motion = mot_name;
		motion.independentLayerInherit = motion_independentLayerInherit;
		// 座標設定
		motion.setCoord(bounds.l + bounds.w / 2, bounds.t + bounds.h / 2);
		motion.opacity = 0;
		motion.visible = true;
		// 拡大、透明度0->255のアニメーション開始
		motion.animateZoom(bounds.w / parts_size, bounds.h / parts_size, m_anime_frame, 0);
		motion.animateOpacity(_calc_opacity(), m_anime_frame, 0);
		if (is_wait) {
			// アニメーションが終わるまでウエイト
			while (motion.animating) { 
				wait(0);
				if ( m_enable_skip && ::g_input.keyPressed(KEY.ALL) ) {
					break;
				}
			}
			this.open_immediate();
		}
	}

	function open_immediate() {
		motion.stopAnime();
		motion.setZoom(bounds.w / parts_size, bounds.h / parts_size);
		motion.opacity = this._calc_opacity();
	}

	//------------------------------
	// 枠を閉じる
	//------------------------------
	function close(is_wait=true) 
	{
		if (!motion)
			return;

		// 縮小、透明度255->0のアニメーション開始
		motion.animateZoom(1, 1, m_anime_frame, 0);
		motion.animateOpacity(0, m_anime_frame, 0);
		if (is_wait) {
			// アニメーションが終わるまでウエイト
			while (motion.animating) {
				wait(0);
				if ( m_enable_skip && ::g_input.keyPressed(KEY.ALL) ) {
					break;
				}
			}
			// モーションを削除
			motion = null;
		}
	}

	//------------------------------
	// 
	//------------------------------
	function setSubOpacity(_opacity_sub, is_check=true) 
	{
		opacity_sub = _opacity_sub;
		if (is_check && motion.animating) 
			return;
		motion.opacity = _calc_opacity();
	}

	function getSubOpacity() 
	{
		return opacity_sub;
	}

	//------------------------------
	// 表示サイズ変更
	//------------------------------
	function setSize(_l, _t, _w, _h, is_wait = true, _time = null)
	{
		if (null == _time) {     
			_time = m_anime_frame;
		}

		_l = _l.tofloat();
		_t = _t.tofloat();
		_w = _w.tofloat();
		_h = _h.tofloat();

		local diff = false;
		if ((bounds.l != _l) 
		 || (bounds.t != _t) 
		 || (bounds.w != _w) 
		 || (bounds.h != _h) 
		) 
		{
			diff = true;
		}

		if (motion && diff) 
		{
			motion.animateCoord((_l + _w / 2), (_t + _h / 2), _time, 0);
			motion.animateZoom((_w / parts_size), (_h / parts_size), _time, 0);
			if (is_wait) 
			{
				// アニメーションが終わるまでウエイト
				while (motion.animating) 
					wait(0);
			}
		}

		bounds.l = _l;
		bounds.t = _t;
		bounds.w = _w;
		bounds.h = _h;
	}

	//------------------------------
	// 
	//------------------------------
	function getAnimating()
	{
		local ret = false;
		if (motion) 
			ret = motion.animating;
		return ret;
	}

	function setAnimateFrame(_frame)
	{
		m_anime_frame = _frame;
	}

	function setEnableAnimateSkip(_enable)
	{
		m_enable_skip = _enable;
	}

};


