//----------------------------------------------------------------------------
//
//
//	アイテムインジケーター表示設定
//		（コールバックを受けるためのMotion派生クラス）
//
//
//----------------------------------------------------------------------------

// リリース時キャッシュするリソース
s_rsc_itemindicator_motion <- ResourceCache();

//--

class ItemIndicatorCallbackMotion extends Motion
{
	itemindicator	= null;
	init_flg		= null;
	cnt				= 0;

	index			= null;
	scale_x			= null;
	scale_y			= null;
	max				= null;
	animate			= null;
	now_rate		= null;
	disp_max		= 0;

	constructor(layer)
	{
		::Motion.constructor(layer);
		init_flg = false;
	}

	// 本来はmotion名のすげ替えしか出来ないコールバックだが
	// 検索時には１つ前のモーション設定が完了していることを利用してlayer名による変更を行う
	function onFindMotion(params)
	{
		if( init_flg == false )
		{
//			printf("%d %s %s\n",cnt, params.chara, params.motion);

			//----------------------------
			// 選択型
			//----------------------------
			if( params.motion == "select" )
			{
			}

			if( params.chara == "bit" )
			{
				if( cnt == 0 )
				{
					getLayerSetter("all").setZoom( scale_x, scale_y );
					// 初期モーションで表示最大数分のスケールが掛けてあるので割る必要がある
					getLayerSetter("base").setZoom( (max+1) * scale_x / disp_max, scale_y);
					visible = true;
				}

				if( cnt == index )
				{
					if( animate == true )
					{
						params.motion = "in";
					}
					else
					{
						params.motion = "stand";
					}
				}
				else
				{
					params.motion = "stop";
				}

				if( cnt > max )
				{
					getLayerSetter(cnt.tostring()).visible = false;
				}
				cnt++;
			}

			//----------------------------
			// メーター型
			//----------------------------
			if( params.motion == "meter" )
			{
			}

			if( params.chara == "slash" )
			{
				{
					getLayerSetter("all").setZoom( scale_x, scale_y );
					getLayerSetter("base").setZoom( scale_x, scale_y );
					getLayerSetter("clip").zoomX = now_rate;
					visible = true;
				}
			}
		}

		return params;
	}
}

//----------------------------------------------------------------------------
//
//
//	アイテムインジケーター
//
//
//----------------------------------------------------------------------------
class ItemIndicator
{
	// モーションデータに用意した選択肢の最大数
	SELECTOR_MAX	= 10;

	layer_set		= null;
	motion_set		= null;
	motion_coord_x	= 0;
	motion_coord_y	= 0;
	parent_coord_x	= 0;
	parent_coord_y	= 0;

	animate_motion	= null;
	animate_layer	= null;

	type_name =
	[
		"select",
		"meter"
	];

	type		= 0;
	animate		= true;
	opacity		= 128;
	subitem		= null;
	index		= 0;
	index_min	= 0;
	index_max	= 10;
	index_sub	= 10;
	index_num	= 11;
	pos_x		= 0;
	pos_y		= 0;

	next		= null;

	scale_x		= 1.0;
	scale_y		= 1.0;
	bit_size	= null;
	frame_size	= null;
	base_size_y	= null;

	src_rate	= null;
	tgt_rate	= null;
	now_rate	= null;
	rate_time	= null;

	initflg		= false;
	step		= 0;

	static MOTION_BASE_OFFSET_Y = -28.0;

	//------------------------------------------------------------------------
	//
	// コンストラクタ
	//
	//------------------------------------------------------------------------
	constructor()
	{
		// 必要なリソースをロード
		s_rsc_itemindicator_motion.init( conv_path(MENU_ITEM_INDICATOR_MOTION_PATH) );

		bit_size = 16.0;
		frame_size = 8.0;
		base_size_y = 32.0;

		motion_coord_x	= 0;
		motion_coord_y	= 0;
		parent_coord_x	= 0;
		parent_coord_y	= 0;

		initflg		= false;
	}

	//------------------------------------------------------------------------
	//
	// 初期化
	//
	//------------------------------------------------------------------------
	function init( _index_min = 0, _index_max = 1, _type = 0, _animate = true, _opacity = 128, _pos_x = null, _pos_y = null)
	{
		index_min	= _index_min;
		index_max	= _index_max;
		if ( null == subitem ) {
			index_sub	= index_max - index_min;
			if ( index_sub < 0 ) {
				index_sub = -index_sub;
			}
			index_num	= index_sub + 1;
		}
		else {
			index_num = subitem.get_sequencial_num();
			index_sub = index_num - 1;
		}
		type		= _type;
		animate		= _animate;
		opacity		= _opacity;
		pos_x		= _pos_x;
		pos_y		= _pos_y;

		step		= 0;

		initflg		= true;


//		printf("min %d max %d\n",index_min,index_max);
	}

	//------------------------------------------------------------------------
	//
	// 全体の表示サイズを設定
	//
	//------------------------------------------------------------------------
	function set_size( size_x = null, size_y = null, correct = true )
	{
		if( size_x != null )
		{
//			printf("size x %f\n", size_x.tofloat());

			if( correct == true )
			{
				// base枠も含めたサイズで計算
				size_x -= frame_size * 2;
			}

			switch( type )
			{
			case 0:
				scale_x = size_x / bit_size / index_num;
			break;
			case 1:
				scale_x = size_x / bit_size;
			break;
			}
		}

		if( size_y != null )
		{
//			printf("size y %f\n", size_y.tofloat());

			scale_y = size_y / base_size_y;
		}
	}

	//------------------------------------------------------------------------
	//
	// 全体の表示割合を設定
	//
	//------------------------------------------------------------------------
	function set_scale( _scale_x = null, _scale_y = null )
	{
		if( _scale_x != null )
		{
			switch( type )
			{
			case 0:
				scale_x = _scale_x;
			break;
			case 1:
				scale_x = _scale_x;
			break;
			}
		}

		if( _scale_x != null )
		{
			switch( type )
			{
			case 0:
				scale_y = _scale_y;
			break;
			case 1:
				scale_y = _scale_y;
			break;
			}
		}
	}

	//------------------------------------------------------------------------
	//
	// 左端の表示座標で設定
	//
	//------------------------------------------------------------------------
	function set_pos_left( _pos_x = null, _pos_y = null, height = null, correct = true )
	{
		if( _pos_x != null )
		{
			if( correct == true )
			{
				// base枠も含めたサイズで計算
				_pos_x += frame_size;
			}

			switch( type )
			{
			case 0:
				pos_x = _pos_x;
			break;
			case 1:
				pos_x = _pos_x;
			break;
			}
		}
		if( _pos_y != null )
		{
			pos_y = _pos_y;
			if( height != null )
			{
				pos_y += (height - bit_size) / 2 + bit_size;
			}
		}
	}

	//------------------------------------------------------------------------
	//
	// 右端の表示座標で指定
	//
	//------------------------------------------------------------------------
	function set_pos_right( _pos_x = null, _pos_y = null, height = null, correct = true )
	{
		if( _pos_x != null )
		{
			if( correct == true )
			{
				// base枠も含めたサイズで計算
				_pos_x -= frame_size;
			}

			switch( type )
			{
			case 0:
				pos_x = _pos_x - (scale_x * bit_size * index_num);
			break;
			case 1:
				pos_x = _pos_x - (scale_x * bit_size);
			break;
			}
		}
		if( _pos_y != null )
		{
			pos_y = _pos_y;
			if( height != null )
			{
				pos_y += (height - bit_size) / 2 + bit_size;
			}
		}
	}

	//------------------------------------------------------------------------
	//
	// 左右中央の表示座標で指定
	//
	//------------------------------------------------------------------------
	function set_pos_center( _pos_x = null, _pos_y = null, height = null, correct = true )
	{
		if( _pos_x != null )
		{
			if( correct == true )
			{
				// base枠も含めたサイズで計算
				_pos_x -= frame_size;
			}

			switch( type )
			{
			case 0:
				pos_x = _pos_x - (scale_x * bit_size * index_num) / 2;
			break;
			case 1:
				pos_x = _pos_x - (scale_x * bit_size) / 2;
			break;
			}
		}
		if( _pos_y != null )
		{
			pos_y = _pos_y;
			if( height != null )
			{
				pos_y += (height - bit_size) / 2 + bit_size;
			}
		}
	}

	//------------------------------------------------------------------------
	//
	// 初期化
	//
	//------------------------------------------------------------------------
	function open(_index=null, _layer=null, _animate=false, _ofst_y=null)
	{
		if( initflg == false )
		{
			return;
		}

		if( _index != null )
		{
			index = _index;
		}
		else
		if( subitem )
		{
			index = subitem.index;
		}
		else
		{
			return;
		}
		index -= index_min;

		if( _layer != null )
		{
			layer_set = _layer;
		}
		else
		{
			layer_set = ScaledLayer();
		}
		// レイヤにモーションリソースを登録
		layer_set.registerMotionResource(s_rsc_itemindicator_motion.get(conv_path(MENU_ITEM_INDICATOR_MOTION_PATH)));

		// モーションを作成
//		motion_set = Motion(layer_set);
		motion_set = ItemIndicatorCallbackMotion(layer_set);

		// 差し替え情報をItemIndicatorCallbackMotionに設定
		motion_set.index	= index;
		motion_set.animate	= _animate;
		motion_set.scale_x	= scale_x;
		motion_set.scale_y	= scale_y;
		motion_set.disp_max	= SELECTOR_MAX;

		switch( type )
		{
		//----------------------------
		// 選択型
		//----------------------------
		case 0:
			motion_set.max	= index_sub;
		break;
		//----------------------------
		// メーター型
		//----------------------------
		case 1:

			if( animate == true )
			{
				src_rate	= 0.0;
				tgt_rate	= (1.0 * index / (index_sub));
				now_rate	= src_rate;
				rate_time	= 8;
			}
			else
			{
				src_rate	= (1.0 * index / (index_sub));
				tgt_rate	= (1.0 * index / (index_sub));
				now_rate	= src_rate;
				rate_time	= 0;
			}

			motion_set.now_rate = now_rate;
		break;
		}


		if( pos_x != null )
		{
			motion_coord_x = pos_x;
		}
		if( pos_y != null )
		{
			motion_coord_y = pos_y;
		}
		if( _ofst_y != null )
		{
			motion_coord_y += _ofst_y + MOTION_BASE_OFFSET_Y;
		}
		this.set_coord(parent_coord_x, parent_coord_y); 

		motion_set.chara = "indicator";	// メニューのmotionキャラ名
//		motion_set.opacity = opacity;
		// 再生開始と同時に非表示に出来ないため、透明度で非表示にする
		motion_set.opacity = 0;
		motion_set.play(type_name[type], MOTION.FORCE);

		step = 0;

		if( next )
		{
			next.open( null, _layer, _animate, _ofst_y );
		}
	}

	//------------------------------------------------------------------------
	//
	// 表示更新
	//
	//------------------------------------------------------------------------
	function update(_index=null,_opacity=null)
	{
		if( initflg == false )
		{
			return;
		}

		if(_index != null)
		{

		}
		else
		if( subitem )
		{
			_index = subitem.get_current_sequencial_index();
		}
		else
		{
			return;
		}

		if( opacity != null )
		{
			if( opacity != _opacity )
			{
//				printf("opacity %d -> %d\n", opacity, _opacity);
				opacity = _opacity;
				motion_set.opacity = opacity;
			}
		}

		switch( type )
		{
		//----------------------------
		// 選択型
		//----------------------------
		case 0:
			switch( step )
			{
			case 0:
				// コールバックによる設定が終わっていないので何もしない
				if(motion_set.playing)
				{
					break;
				}

				motion_set.opacity = opacity;
				animate_motion = [];

				for ( local i = 0 ; i < SELECTOR_MAX ; i++ )
				{
					local motion = motion_set.getLayerGetter(i.tostring()).motion;
					local layer = motion_set.getLayerSetter(i.tostring());

					animate_motion.append(motion);
				}
				motion_set.init_flg = true;
				step = 1;
//			break;
			case 1:

				if (index != _index)
				{
//					printf("%d %d\n",index, _index);

					if( animate == true )
					{
						animate_motion[index].play("out", MOTION.FORCE);

						animate_motion[_index].play("in", MOTION.FORCE);
					}
					else
					{
						animate_motion[index].play("stop", MOTION.FORCE);

						animate_motion[_index].play("stand", MOTION.FORCE);
					}

					index = _index;
				}
			break;
			}
		break;
		//----------------------------
		// メーター型
		//----------------------------
		case 1:
			switch( step )
			{
			case 0:
				// コールバックによる設定が終わっていないので何もしない
				if(motion_set.playing)
				{
					break;
				}

				motion_set.opacity = opacity;
				animate_layer = motion_set.getLayerSetter("clip");
				motion_set.init_flg = true;
				step = 1;
//			break;
			case 1:

				if (index != _index)
				{
//					printf("%d %d\n",index, _index);

//					src_rate	= tgt_rate;
					src_rate	= now_rate;
					tgt_rate	= (1.0 * _index / (index_sub));
					now_rate	= src_rate;
					rate_time	= 8;

					// 変更差分が１ドット以下の場合は１サイクルで変更する
					if( animate == true )
					{
						local sub_rate = tgt_rate - src_rate;
						if( sub_rate < 0 )
						{
							sub_rate = -sub_rate;
						}

						if( sub_rate * bit_size * scale_x  <= 1.0 )
						{
							rate_time = 1;
						}
					}
					else
					{
						{
							rate_time = 1;
						}
					}

					index = _index;
				}

				if( rate_time )
				{
					if( --rate_time <= 0 )
					{
						now_rate = tgt_rate;
					}
					else
					{
						now_rate = tgt_rate - (tgt_rate - src_rate) * (rate_time / 8.0);
					}
					animate_layer.zoomX = now_rate;
				}
			break;
			}
		break;
		}

		if( next )
		{
			next.update(null,_opacity);
		}
	}

	//------------------------------------------------------------------------
	//
	// 表示切替
	//
	//------------------------------------------------------------------------
	function setPriority( priority )
	{
		motion_set.priority = priority;
		if( next )
		{
			next.motion_set.priority = priority;
		}
	}

	//------------------------------------------------------------------------
	//
	// 表示切替
	//
	//------------------------------------------------------------------------
	function setVisible(_b)
	{
		motion_set.visible = _b;
		if( next )
		{
			next.motion_set.visible = _b;
		}
	}

	//------------------------------------------------------------------------
	//
	// 終了
	//
	//------------------------------------------------------------------------
	function close(release=false)
	{
		if( initflg == false )
		{
			return;
		}

		animate_motion	= null;
		animate_layer	= null;

		motion_set		= null;
		layer_set		= null;

		if( release == true )
		{
		}

		if( next )
		{
			next.close(release);
		}
	}

	function set_coord(_x, _y) {
		parent_coord_x = _x;
		parent_coord_y = _y;
		if (motion_set) {
			motion_set.left = parent_coord_x + motion_coord_x;
			motion_set.top  = parent_coord_y + motion_coord_y;
		}
		if( next )
		{
			next.set_coord(_x,_y);
		}
	}

	function set_visible(_visible) {
		if (layer_set) {
			layer_set.visible = _visible;
		}
	}
}

// ここのコメントアウトを外すと、このファイルを読み込んだ後にテスト動作が見られる
/*
	{
		g_menu_nowloading.close();

		local ind = [null, null] ;
		local index = 0;
		local index_min = 0;
		local index_max = 5;

		// 選択型
		ind[0] = ItemIndicator();
		ind[0].init(index_min, index_max, 0,-80, 0);
//		ind[1].set_size(160);
		ind[0].open(index);

		// メーター型
		ind[1] = ItemIndicator();
		ind[1].init(index_min, index_max, 1,-80,32);
		ind[1].set_size(160);
		ind[1].open(index);

		while(1)
		{
			local input = ::g_input;

			if (input.keyPressed(KEY.LEFT))
			{
				if( --index < index_min )
				{
					index = index_max;
				}
			}
			else
			if (input.keyPressed(KEY.RIGHT))
			{
				if( ++index > index_max )
				{
					index = index_min;
				}
			}
			else
			if (input.keyPressed(KEY.A))
			{
				ind[0].close();
				ind[1].close();
				ind[0].open(index);
				ind[1].open(index);
			}

			if (input.keyPressed(KEY.B))
			{
				break;
			}
			ind[0].update(index);
			ind[1].update(index);
			wait(0);
		}
	}
*/
