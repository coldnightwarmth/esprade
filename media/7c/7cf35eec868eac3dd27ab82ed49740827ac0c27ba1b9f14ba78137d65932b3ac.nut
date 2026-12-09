//----------------------------------------------------------------------
// セッション設定の管理ベースクラス
//----------------------------------------------------------------------

// セッション設定の項目数は
// const.nutで定義されている SESSION_SETTING_NUM_MAX より
// 多くてはいけない。

// タイトル依存なセッション設定の項目数は
// const.nutで定義されている TITLE_SESSION_SETTING_NUM_MAX より
// 多くてはいけない。


class SessionBase
{
	rsc = null;
	param = null;
	layout = null;
	rand_value = null;
	m_config_path = null;

	// ----------------------------------
	// コンストラクタ
	// ----------------------------------
	constructor(_path) 
	{
		m_config_path = _path;
		this._init_param();
		rand_value = 0;
	}

	function _init_param() {
		param = ::util_load_config(m_config_path).param;
		layout = ::get_layout(param);
	}

	// タイトル切り替え時に必要な再初期化
	function reinit() {
		this._init_param();
	}

	// ----------------------------------
	// 
	// ----------------------------------
	function _get_no(no_or_key)
	{
		local no = null;

		switch (typeof no_or_key)
		{
		case "string":
			if (no_or_key in param) 
			{
				foreach (i, val in layout) 
				{
					if (val == no_or_key) 
					{
						no = i;
			break;
					}
				}
			}
			break;
		case "integer":
			if (no_or_key >= 0 && no_or_key < layout.len()) 
				no = no_or_key;
		}

		if (no == null) 
			no = layout.len();

		return no;
	}

	// ----------------------------------
	// アイテム
	// ----------------------------------
	function get_itemKey(no_or_key)
	{
		local ret = null;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			ret = layout[no];
		}

		return ret;
	}

	function is_itemKey(key)
	{
		local ret = false;

		foreach (i, val in layout) 
		{
			if (val == key) 
			{
				ret = true;
				break;
	}
		}
		return ret;
	}

	function get_item(no_or_key)
	{
		local ret = null;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			ret = param[ layout[no] ];
		}

		return ret;
	}

	// ----------------------------------
	// サブアイテム
	// ----------------------------------
	function get_subitem_param(no_or_key)
	{
		local ret = null;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			ret = param[ layout[no] ].subitem;
		}

		return ret;
	}

	// ----------------------------------
	// サブアイテムIndex
	// ----------------------------------
	function get_subitem_index(no_or_key)
	{
		local ret = 0;//null;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			ret = param[ layout[no] ].subitem.index;
		}

		return ret;
	}

	function set_subitem_index(no_or_key, index)
	{

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			param[ layout[no] ].subitem.index = index;
		}

	}

	function reset_subitem_index()
	{

		for (local no = 0; no < layout.len(); no++) 
		{
			param[ layout[no] ].subitem.index = 0;
		}

	}

	// ----------------------------------
	// 受け取ったANY指定の表示文字列をsubitem.formに反映する
	// ----------------------------------
	function set_subitem_strANY(strANY)
	{
		foreach (i, val in layout) 
		{
			param[ val ].subitem.form[0] = strANY;
		}
	}

	// ----------------------------------
	// 設定の個数を返す
	// ----------------------------------
	function get_setting_num()
	{
		return layout.len();
	}

	// ----------------------------------
	// セッション設定の値の最大値を返す（ANY指定(index:0)を含む）
	// ----------------------------------
	function get_setting_value_max(no_or_key)
	{
		local ret = 0;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			ret = param[ layout[no] ].subitem.form.len();
		}

		return ret;
	}

	// ----------------------------------
	// セッション設定の値の優先値を返す（ANY指定(index:0)を含む）
	// 
	// エラーやprioが設定されてない場合はANY指定(index:0)を返す
	// ----------------------------------
	function get_setting_prior_value(no_or_key)
	{
		local ret = 0;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			local item = param[ layout[no] ];
			if ("prior" in item.subitem) 
				ret = item.subitem.prior;
		}

		return ret;
	}

	// ----------------------------------
	// Player間で排他にしなければならない設定か？
	// 
	// ANY指定(index:0)以外の項目に各Playerを排他的に割り当てる必要がある設定。
	// ex.
	// 		"PLAY SIDE" : ANY指定, 1P, 2P
	// 		"CHARACTOR" : (同キャラが選べないゲームなど)
	// ----------------------------------
	function is_exclusive_setting(no_or_key)
	{
		local ret = false;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			local item = param[ layout[no] ];
			if ("exclusive" in item.subitem) 
			{
				ret = item.subitem.exclusive;
			}
		}

		return ret;
	}

	// ----------------------------------
	// 参加者全員がANY指定だった場合の決定値を返す。
	// 戻り値が0(ANY指定)のままだったらエラー
	// userId :  0:Host, 1:Client0, 2:Client1, ...
	// 
	// （内容を変更したい場合は、派生クラスで実装(override)してね）
	// ----------------------------------
	function get_default_setting_as_everyone_ANY(no_or_key, userId)
	{
		local ret = 0;

		local no = _get_no(no_or_key);

		if (no < layout.len()) 
		{
			local item = param[ layout[no] ];
			if ("exclusive" in item.subitem) 
			{
				if (item.subitem.exclusive) 
					ret = userId + 1;	// "1P"～
			}
			if (ret == 0) 
			{
				if ("prior" in item.subitem) 
					ret = item.subitem.prior;

				if ("random" in item.subitem)
				{
					// 必ず userId 0 から順番に呼び出さないと全員に同じ値が設定されないので、単体で呼び出されると危険
					if( userId == 0 )
					{
						rand_value = ( rand() % (get_setting_value_max(no)-1) ) + 1;
					}
					ret = rand_value;
				}
			}
		}

		return ret;
	}


};


