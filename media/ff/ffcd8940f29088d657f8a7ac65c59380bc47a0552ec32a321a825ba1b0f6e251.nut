//----------------------------------------------------------------------
// セッションルール処理
//----------------------------------------------------------------------

// CommonSessionが思いのほか肥大化したため、ルール関連をこちらに移動しました。
// スクリプトファイルを分ける手段はいくつかありますが、このケースでは
// 移動元のCommonSessionの派生クラスとして実装します。

//----------------------------------------------------------------------
// 
//----------------------------------------------------------------------


//----------------------------------------------------------------------
// 共通なセッション設定の管理
//----------------------------------------------------------------------

// セッション設定の項目数は
// const.nutで定義されている SESSION_SETTING_NUM_MAX より
// 多くてはいけない。

class CommonSessionWithRule extends CommonSession
{
	// recv_splitter module
///	recv_splitter = null;
	// greeting module
	greeting = null;

	setting_own = null;
	playside_list = null;
	playerID_own = null;
	
	// XXX 暫定：
	// SessionRule内でSQStructを生成してたんだけど、どうもうまく行かないので
	// スクリプト上で生成したのをSessionRuleに登録する形式にしとく。
	settingStructList = null;
	playsideStructList   = null;
	// SessionGreetingも同様
	greetingStructList = null;

	// 
	regionNormalMode = null;
	region_all_form = null;
	regionTag4any = null;

	// RoomMember表示
	memberItems = null;

	struct_rule_setting_path  = null;
	struct_rule_playside_path = null;
	struct_greeting_path      = null;
	mail_string_path          = null;

	// pingアイコンList
	ping_iconList = null;

	// ユーザ任意設定のオンライン名を許可するか？
	// (session_ui_search_list.nutからも参照するよ)
	allowOptionalUserName = false;

	m_game_prepared = false;

	/**
	 * コンストラクタ
	 * _path コンフィグ情報のパス
	 */
	constructor(_path) 
	{
		struct_rule_setting_path  = conv_path(STRUCT_RULE_SETTING_PATH);
		struct_rule_playside_path = conv_path(STRUCT_RULE_PLAYSIDE_PATH);
///		struct_greeting_path     = conv_path(STRUCT_GREETING_PATH);
///		mail_string_path         = conv_path(CONFIG_MAIL_STRING_PATH);
		// リソース登録
		add_resource(
			STRUCT_RULE_SETTING_PATH
			, STRUCT_RULE_PLAYSIDE_PATH
///			, STRUCT_GREETING_PATH
///			, CONFIG_MAIL_STRING_PATH
		);

		::CommonSession.constructor(_path);

		version = 5;                        // システム（通信処理）のバージョン？ // XXX（暫定）
		regionTag4any = "";                 // game_regionTagとしてありえない文字列を入れる
		ping_iconList = param["ping_icon"]; // pingアイコンList

		this._init_title_resource();
	}

	function _init_title_resource() {
		this.create_region_all_form(); // (entity制限ではなく)全game_regionで表示用form(region_all_form)を作る
		this._make_codeList();         // 招待(invite)メッセージ & プレイヤー履歴説明 用 codeList生成
	}

	// タイトル切り替え時に必要な再初期化
	function reinit() {
		::CommonSession.reinit();
		setting_own = null;
		m_game_prepared = false;
		this._init_title_resource();
	}

	//----------------------------------------------------------------------
	// ルーム条件設定 関連
	//----------------------------------------------------------------------

	// rule由来のplayerID(own)を返す
	function get_own_playerID()
	{
		return playerID_own;
	}

	// rule由来のplayerNumを返す
	function get_playerNum()
	{
		// playside_listを流用する
		if (playside_list) 
			return playside_list.len();
		return 0;
	}

	// 指定されたplayerIDのplaysideを返す
	// playside : 1, 2, 3, ...
	function get_playside(_playerID)
	{
		// (決定PlaySide(playside_list:0,1,2,...)を流用する)
		if (playside_list && (_playerID < playside_list.len())) 
		{
			local _playside = playside_list[_playerID];
			_playside += 1;
			return _playside;
		}
		return 0;
	}

	// 指定されたkeyのsetting_own内の値を返す
	function get_setting_own_value(key)
	{
		if (setting_own && (key in setting_own)) 
		{
			return setting_own[key];
		}
		return null;
	}

	// setting_ownの該当keyをindexに変換する
	function setting_own_index(_key)
	{
		local list = setting_own.keys();
		foreach (i, key in list) 
		{
			if (_key == key) 
				return i;
		}
		return null;
	}

	// setting_ownの該当indexをkeyに変換する
	function setting_own_key(_index)
	{
		local i=0;
		foreach (key, val in setting_own) 
		{
			if (i == _index) 
				return key;
			i ++;
		}
		return null;
	}

	// ping値[us]をindexに変換する
	// joinする前のping取得は[us]？
	function ping2index(ping)
	{
		if (ping < 0) 
			return param["ping_threshold"].len();	// 計測不能
		
		for (local i=0; i<param["ping_threshold"].len()-1; i++) 
		{
			if ((ping <  param["ping_threshold"][i  ] * 1000) 
			 && (ping >= param["ping_threshold"][i+1] * 1000) 
			) {
				return i+1;
			}
		}
		return 0;
	}

	// "Request_GameRegion"の表示用formをparam上の該当subitemに追加する
	function generate_subitem_format__request_game_regionTag(_param)
	{
		local key = "Request_GameRegion";

		if (! (key in _param)) return;

		add_subitem_format__game_regionTag(_param[key].subitem);

		// index:0に挿入
		_param[key].subitem["form"].insert(0, null);	// 後で<ANY>指定の文字を入れる
		_param[key].subitem["regionIds"].insert(0, -1);
		_param[key].subitem["regionTags"].insert(0, regionTag4any);// game_regionTagとしてありえない文字列を入れる
///*
		printf("form : \n");
		foreach (val in _param[key].subitem["form"]) 
		{
			printf("  %s,\n", val);
		}
		printf("regionIds : \n");
		foreach (val in _param[key].subitem["regionIds"]) 
		{
			printf("  %d,\n", val);
		}
		printf("regionTags : \n");
		foreach (val in _param[key].subitem["regionTags"]) 
		{
			printf("  %s,\n", val);
		}
//*/
	}

	function generate_subitem_format__play_side(_param, _player_num)
	{
		local key = "PlaySide";

		if (! (key in _param)) return;
		if ( !("form" in _param[key].subitem) ) {
			// form未定義の場合自動生成
			_param[key].subitem["form"] <- [ null ];
			for (local no = 0; no < _player_num; no++) {
				local fmt = get_item_string("MenuItemText__OPTIONS_CONTROLLER_PAD_ID_PLAYER");
				_param[key].subitem["form"].append( format(fmt, no+1) );
			}
		}

		printf("form : \n");
		foreach (val in _param[key].subitem["form"]) 
		{
			printf("  %s,\n", val);
		}
	}

	// (entity制限ではなく)全game_regionで表示用form(region_all_form)を作る
	function create_region_all_form()
	{
		// 
		region_all_form = {};
		add_subitem_format__game_regionTag(region_all_form, false);
		// index:0に挿入
		region_all_form["form"].insert(0, null);
		region_all_form["regionIds"].insert(0, -1);
		region_all_form["regionTags"].insert(0, regionTag4any);
		// entity制限でform_index順のbitflagを作る
		local bits = 0;
		foreach (i, val in region_all_form["regionTags"]) 
		{
			if (is_entity_game_region(val)) 
				bits = bits | (1 << i);
		}
		region_all_form["bits"] <- bits;
	}

	// region_all_formにANI指定文字を設定する
	function set_region_all_form_strANY(strANY)
	{
		// region_all_form["form"][0]がまだ設定されてない？
//		if (region_all_form["form"][0] == null) 
		{
			region_all_form["form"][0] = strANY;//get_subitem_param(0)["form"][0].slice(0);
		}
	}

	//geme_reginTagを 該当するregion_all_formのindexに変換する
	function region_all_form_index(_reginTag)
	{
		foreach (i, val in region_all_form["regionTags"]) 
		{
			if (val == _reginTag) 
			{
				return i;
			}
		}
		return 0;
	}

	// region_all_formのindexを該当geme_reginTagに変換する
	function region_all_form_tag(_index)
	{
		if (_index == null) {
			return "";
		}
		local base = getval(region_all_form, "regionTags");
		return base != null ? base[_index] : "";
	}

	function region_all_form_len()
	{
		local base = getval(region_all_form, "regionTags");
		return base != null ? base.len() : 0;
	}

	/**
	 * 個別検索完了時呼び出し
	 * refineCondition で絞り込まれた後に呼び出されます。
	 * @param room ルーム情報 (getRoomData()で取得できるものから idx をのぞいたもの)
	 * @return リストに残すなら true
	 */
	// callback : 検索時のフィルタリング
	// XXX（このコード、2人Playまでしか通用しないんで注意）
	function onSearchRoom(room)
	{
		printf("onSearchRoom() : setting_own:%s room.attribute:%s\n", setting_own, room.attribute);
		if (setting_own == null)     return false;
		if (room == null)            return false;
///		if (room.conditions == null) return false;
		if (room.attribute  == null) return false;
		printf("onSearchRoom() : setting_own.len():%d\n", setting_own.len());
///		printf("onSearchRoom() : room.conditions.len():%d\n", room.conditions.len());
		printf("onSearchRoom() : room.attribute.len():%d\n", room.attribute.len());
		// 満室チェック
		//if (room.curMemberNum >= room.maxMemberNum) 
		//{
		//	printf("room.curMemberNum(%d) >= room.maxMemberNum(%d)\n", room.curMemberNum, room.maxMemberNum);
		//}
/*
		foreach (i, val in room.conditions) 
			printf("room.conditions[%d] : %d\n", i, val);

		// 念のため鯖上でフィルタされてる分もチェックしておく
		{
//			if (room.conditions[SearchCondition.TYPE]  != last_type) 
//				return false;
			if (room.conditions[SearchCondition.DEVID]   != dev_id) 
				return false;
			if (room.conditions[SearchCondition.VERSION] != version) 
				return false;
			if (room.conditions[SearchCondition.VER_EMU] != ver_emu) 
				return false;
			if (room.conditions[SearchCondition.VER_TITLE] != ver_title) 
				return false;
			if (room.conditions[SearchCondition.VER_REGION] != ver_region) 
				return false;
		}
*/
		foreach (i, val in room.attribute) 
			printf("room.attribute[%d] : %s\n", i, val);

		// 検索した側が後で参照して絞り込みをかける系の条件は
		// addAttribute()で登録されているものとする。
		local setting_room = room.attribute;
		
		foreach (key, val in setting_own) 
		{
			local exclusive = null;
			if (is_itemKey(key)) 
			{
				exclusive = is_exclusive_setting(key);
//				printf("exclusive (common) : %s\n", typeof(exclusive));
			}
			else 
			if (::g_TitleSession.is_itemKey(key)) 
			{
				exclusive = ::g_TitleSession.is_exclusive_setting(key);
//				printf("exclusive (title)  : %s\n", typeof(exclusive));
			}

			local id = setting_own_index(key);

			printf("setting_own : id:%d  val:%d  key:\"%s\"  %s\n", id, val, key, typeof(exclusive));
			
			switch (key) 
			{
			case "Request_Ping":
				// (自身:検索側が)ping測定を無効にしている場合は判定を省略
				if (! last_checkPing) 
				{
					printf("omit filtering [%s] ... because last_checkPing is %s \n", key, last_checkPing);
					break;
				}
				// 実測pingが計測不能(-1)な場合は、双方ANY指定のみ許可する
				if (room.ping < 0) 
				{
					if (!(!val && !setting_room[id])) 
						return false;
				}
				else 
				{
					local ping_index = ping2index(room.ping);
					
					if (val && (val > ping_index)) 
						return false;
					if (setting_room[id] && (setting_room[id] > ping_index)) 
						return false;
				}
				break;
			case "Request_GameRegion":
				{
					if (val && setting_room[id] && (val != setting_room[id])) 
						return false;
					if (!val && setting_room[id]) 
					{
						local tag = region_all_form_tag(setting_room[id]);
						if (! is_entity_game_region(tag)) 
							return false;
					}
					if (val && !setting_room[id]) 
					{
//						local indexFormH = setting_room[id];
						local indexForm  = val;
						local bitsH = setting_room[setting_own_index("ZZZ_GameRegionBits")];
//						local bits  = setting_own("ZZZ_GameRegionBits");
//						local maskH = (1 << indexFormH);
						local mask  = (1 << indexForm );
						if (! (bitsH & mask)) 
							return false;
					}
				}
				break;
			default:
				if (exclusive != null) 
				{
					// Player間で排他にしなければならない設定か？
					if (exclusive) 
					{
						local bit = 0;
						if (val) 
							bit = bit | (1 << (val-1));
						if (setting_room[id]) 
							if (bit & (1 << (setting_room[id]-1))) 
								return false;
					}
					else 
					{
						if (val && setting_room[id] && (val != setting_room[id])) 
							return false;
					}
				}
				break;
			}
		}
		
		printf("onSearchRoom() : all pass\n");
		return true;
	}

	// setting_ownを初期化する
	function init_setting_own(set_any_common, set_any_title)
	{
		// セッション生成／検索で使用するセッション設定（条件？）
		// 
		// ・共通なセッション設定（最大 COMMON_SESSION_SETTING_NUM_MAX 個）
		// ・タイトル依存なセッション設定（最大 TITLE_SESSION_SETTING_NUM_MAX 個）
		// ・いろんなバージョン番号
		// セッション設定については全て「0がANY指定」となっている。

		if (setting_own == null) 
			setting_own = {};
		
		// 「NormalMode用のGAME REGION設定」をregion_all_formのindex化
		regionNormalMode = region_all_form_index(
				::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).get_game_regionTag()
		);
		
		local set_table = function (key, val) : (setting_own)
		{
			if (key in setting_own) 
				setting_own[key] = val;
			else 
				setting_own[key] <- val;
            printf("set_table key=%s val=%s\n", key, val);
		}
		
		local no;
		
		{
			set_table("ZZZ_GameRegionBits", region_all_form["bits"]);	// 
		}
		for (no=0; no<get_setting_num(); no++) 
		{
			local key = get_itemKey(no);
			local val = get_subitem_index(no);
			if (key == "Request_GameRegion") 
			{
				local param = get_subitem_param(no);
				if ("regionTags" in param) {
					val = region_all_form_index(param["regionTags"][val]);
				}
				if (set_any_common) val = 0;
			}
///			else 
///			if (key == "Request_CpuClockup") 
///			{
///				// emulator CPU(m68k) clockup が未サポートor機能凍結されてる場合
///				if (! ::g_emu_task.clockupSupport) 
///				{
///					// フィルタ対象外
///					continue;
///				}
///				else 
///				if (set_any_common) val = 0;
///			}
			else 
			if (set_any_common) val = 0;
			
			set_table(key, val);
		}
		for (no=0; no<::g_TitleSession.get_setting_num(); no++) 
		{
			local key = ::g_TitleSession.get_itemKey(no);
			local val = ::g_TitleSession.get_subitem_index(no);
			if (set_any_title) val = 0;
			
			set_table(key, val);
		}

		m_game_prepared = false;
	}

	// override
	// addCondition()/addSearchCondition()を行う
	function setup_condition(matchType, set_any_common=false ,set_any_title=false) 
	{
/*
		// これらは絞りこみ指定パラメータ
		// 検索した側が後で参照して絞り込みをかけることになる。
		// XXX まだインターフェースがありません!
		init_setting_own(set_any_common, set_any_title);

		net.clearCondition();
		net.clearAttribute();
		
		printf("last_type:%d\n", last_type);
		
		// 検索動作
		if (matchType & 0x01) 
		{
			if (last_type <= 1) // QUICK 生成:0(EQ) 検索:1(LE)
			{
				net.addSearchCondition(
					SearchCondition.TYPE,           1,    SEARCHCONDITION.LE
				);
			}
			else 
			{
				net.addSearchCondition(
					SearchCondition.TYPE,   last_type,    SEARCHCONDITION.EQ
				);
			}
			net.addSearchCondition(
					SearchCondition.DEVID,     dev_id,    SEARCHCONDITION.EQ
			);
			net.addSearchCondition(
					SearchCondition.VERSION,   version,   SEARCHCONDITION.EQ
			);
			net.addSearchCondition(
					SearchCondition.VER_EMU,   ver_emu,   SEARCHCONDITION.EQ
			);
			net.addSearchCondition(
					SearchCondition.VER_TITLE, ver_title, SEARCHCONDITION.EQ
			);
			net.addSearchCondition(
					SearchCondition.VER_REGION, ver_region, SEARCHCONDITION.EQ
			);

			// 属性ベース絞り込み処理条件登録
			//net.addRefineCondition(1, 1, SEARCHCONDITION.EQ);
		}
		// 待ちうけ動作
		if (matchType & 0x02) 
		{
			net.addCondition(SearchCondition.TYPE,      last_type);
			net.addCondition(SearchCondition.DEVID,     dev_id);
			net.addCondition(SearchCondition.VERSION,   version);
			net.addCondition(SearchCondition.VER_EMU,   ver_emu);
			net.addCondition(SearchCondition.VER_TITLE, ver_title);
			net.addCondition(SearchCondition.VER_REGION, ver_region);
			// 属性登録 真偽値、整数、実数、文字列いずれも可
			// ルーム情報としてクライアントから使える他、
			// クライアントサイドでの絞り込みにも使える
//			net.addAttribute(0, true);
//			net.addAttribute(1, 1);
//			net.addAttribute(2, 2.3);
//			net.addAttribute(3, "test");

			// 検索した側が後で参照して絞り込みをかける系の条件を
			// addAttribute()で登録する。
			{
				local id = 0;
				foreach (key, val in setting_own) 
				{
					net.addAttribute(id++, val);
				}
			}
		}
*/
	}

	//----------------------------------------------------------------------
	// ルール情報やり取り 関連
	//----------------------------------------------------------------------

	// 指定したidxのvalを全員分、配列に格納
	function get_rule_val_list(idx)
	{
		local val_list = null;
		if (!rule) return val_list;
		
		if (idx >= setting_own.len()) return val_list;	// 省略
		
		printf("get_rule_val_list() : idx=%d\n", idx);
		
		val_list = [];
		for (local i=0; i<rule.playerNum; i++) 
		{
//			local settingStruct = rule.getSettingStruct(i);
			local settingStruct = settingStructList[i];

			foreach (item in settingStruct.root) 
			{
				printf("settingStruct[%d][%d] : %d\n", i, idx, item[idx]);
				val_list.append(item[idx]);
				break;	// 先頭のアイテムのみ
			}
		}
		return val_list;
	}

	// 指定したidxのvalとして値を全員分書き出し
	function set_rule_val_list(idx, val_list)
	{
		if (!rule) return;
		
		if (idx >= setting_own.len()) return;	// 省略
		
		printf("set_rule_val_list() : idx=%d\n", idx);
		
		for (local i=0; i<rule.playerNum; i++) 
		{
//			local settingStruct = rule.getSettingStruct(i);
			local settingStruct = settingStructList[i];

			foreach (item in settingStruct.root) 
			{
				item[idx] = val_list[i];
				break;	// 先頭のアイテムのみ
			}
		}
	}

	// 指定したidxのvalとして値を全員分書き出し
	function set_rule_val(idx, val)
	{
		if (!rule) return;
		
		if (idx >= setting_own.len()) return;	// 省略
		
		printf("set_rule_val() : idx=%d\n", idx);
		
		for (local i=0; i<rule.playerNum; i++) 
		{
//			local settingStruct = rule.getSettingStruct(i);
			local settingStruct = settingStructList[i];

			foreach (item in settingStruct.root) 
			{
				item[idx] = val;
				break;	// 先頭のアイテムのみ
			}
		}
	}

	// 指定したidxから全員分のvalを吟味し、配布値を決定する
	function decide_rule_val_list(idx, val_list, key)
	{
		if (!rule) return false;
		
		if (idx >= setting_own.len()) return false;	// 省略
		
		printf("decide_rule_val_list() : idx=%d key=\"%s\"\n", idx, key);
		
		// check
		foreach (i, val in val_list) 
			printf("val_list[%d] : %d\n", i, val);
		
		local common = null;
		local exclusive = null;
		if (is_itemKey(key)) 
		{
			common = true;
			exclusive = is_exclusive_setting(key);
//			printf("exclusive (common) : %s\n", typeof(exclusive));
		}
		else 
		if (::g_TitleSession.is_itemKey(key)) 
		{
			common = false;
			exclusive = ::g_TitleSession.is_exclusive_setting(key);
//			printf("exclusive (title)  : %s\n", typeof(exclusive));
		}
		
		// クロージャ(全員ANYか？)
		local check_everyone_ANY = function () : (val_list) 
		{
			local all_any = true;
			foreach (i, val in val_list)
			{
				if (val) {
					all_any = false;
					break;
				}
			}
			return all_any;
		}
		
		// 値のbitを検索してoffなbitのindexを返す
		local search_off_bit = function (bit, num_max=32)
		{
			local i;
			local mask = 1;
			for (i=0; i<num_max; i++) 
			{
				if (!(bit & mask)) break;
				mask = mask << 1;
			}
			return i;
		}
		
		// クロージャ(決定値の取得(not everyone ANY))
		local decide_setting = function (obj) : (val_list, key, exclusive, search_off_bit) 
		{
			printf("decide_setting() : exclusive=%s\n", exclusive.tonumber());
			if (exclusive) 
			{
				// 先頭から順に早い者勝ちで要望を聞く。
				// 次に、重複した残念な人に空きを割り当てる。（先頭から順に）
				// ANY指定な人は最後に余ったのを割り当てる。（先頭から順に）
				local decide_list = [];
				foreach (i, val in val_list) 
				{
					decide_list.append(null);
				}
				
				local error_flag = false;
				local bit_num_max = obj.get_setting_value_max(key) - 1;
				
				// 1st
				local bit = 0;
				foreach (i, val in val_list) 
				{
					if (val) 
					{
						local req_bit = (1 << (val-1));
						if (!(bit & req_bit)) 
						{
							bit = bit | req_bit;
							decide_list[i] = val;
						}
					}
				}
				// 2nd
				foreach (i, val in val_list) 
				{
					if (decide_list[i] != null) continue;
					
					if (val) 
					{
						local idx = search_off_bit(bit, bit_num_max);
						if (idx < val_list.len()) 
						{
							bit = bit | (1 << idx);
							decide_list[i] = idx+1;
						}
						else 
						{
							// オカシイ
							printf("2nd -------------- search_off_bit(%d, %d) failed ... \n", bit, bit_num_max);
							decide_list[i] = 0;
						}
					}
				}
				// last
				foreach (i, val in val_list) 
				{
					if (decide_list[i] != null) continue;
					
						local idx = search_off_bit(bit, bit_num_max);
						if (idx < bit_num_max) 
						{
							bit = bit | (1 << idx);
							decide_list[i] = idx+1;
						}
						else 
						{
							// オカシイ
							printf("last -------------- search_off_bit(%d, %d) failed ... \n", bit, bit_num_max);
							decide_list[i] = 0;
						}
				}
				// 決定値を全員に設定
				foreach (i, val in val_list)
				{
					val_list[i] = decide_list[i];
				}
			}
			else 
			{
				// 先頭から順にANY以外の値を検索して、見つかったらソレが決定値
				local decide_val = 0;
				foreach (i, val in val_list)
				{
					if (val) {
						decide_val = val;
						break;
					}
				}
				// これはオカシイ
				if (decide_val == 0) 
				{
					printf("invalid val_list (all ANY) : key = \"%s\" exclusive = %s\n", key, exclusive.tostring());
					// いちおうpriorを採用してみる
					decide_val = obj.get_setting_prior_value(key);
					// それでもダメなら
					if (decide_val == 0) 
					{
						decide_val = 1;	// XXX
					}
				}
				// 決定値を全員に設定
				foreach (i, val in val_list)
				{
					val_list[i] = decide_val;
				}
			}
		}
		
		// クロージャ(全員ANYの場合の決定値の取得)
		local decide_setting_as_everyone_ANY = function (obj) : (rule, val_list, key, exclusive, decide_setting) 
		{
			printf("decide_setting_as_everyone_ANY()\n");
			local i;
			for (i=0; i<rule.playerNum; i++)
			{
				local val = obj.get_default_setting_as_everyone_ANY(key, i);
				if (val == 0) break;
				val_list[i] = val;
			}
			// エラー出てない？
			if (i < rule.playerNum) 
			{
				// （決定方法を変更）
				decide_setting(obj);
			}
		}
		
		// クロージャ(全員ANYの場合のGameRegion決定値の取得)
		local decide_setting_as_everyone_ANY_GameRegion = function (obj) : (rule, val_list, key, exclusive, decide_setting) 
		{
			// 全員が所有しているものだけをbitflag化する
			local bits = -1;
			{
				local bits_list = get_rule_val_list(setting_own_index("ZZZ_GameRegionBits"));
				foreach (val in bits_list) 
					bits = bits & val;
			}
			printf("decide_setting_as_everyone_ANY_GameRegion() : bits = %d\n", bits);
			// 1) Hostの「NormalMode用のgameRegion設定」を採用する
			local decide_val = regionNormalMode;
				printf("step 1 : %d\n", decide_val);
			// 2) 1)を全員が持ってない場合は、1)の基本gameReginを採用する
			if (! (bits & (1 << decide_val))) 
			{
				decide_val = region_all_form_index(
						conv_basic_game_region(
								region_all_form_tag(regionNormalMode)
						)
				);
				printf("step 2 : %d\n", decide_val);
			}
			// 3) 2)を全員が持ってない場合は、gameRegionIDの若い順から全員が持ってるものを探して採用する
			if (! (bits & (1 << decide_val))) 
			{
				decide_val = 0;
				local num = region_all_form_len();
				for (local i=0; i<num; i++) 
				{
					if (bits & (1 << i)) 
					{
						decide_val = i;
						break;
					}
				}
				printf("step 3 : %d\n", decide_val);
				// これはオカシイ
				if (decide_val == 0) 
				{
					decide_val = 1;	// XXX
				}
				printf("step 3 : %d\n", decide_val);
			}
			// 決定値を全員に設定
			foreach (i, val in val_list)
			{
				val_list[i] = decide_val;
			}
		}
		
		// 本体
		
		if (key.find("ZZZ_") == 0) 
		{
			printf("skip Un-Rule \"%s\"\n", key);
		}
		else 
		{
			switch (key) 
			{
			case "Request_Ping":
				printf("skip Un-Rule \"%s\"\n", key);
				break;
//			case "Request_GameRegion":
//				break;
			default:
				if (common != null) 
				{
					// 全員ANYか？
					if (check_everyone_ANY()) 
					{
						if (common) 
						{
							if (key == "Request_GameRegion") 
								decide_setting_as_everyone_ANY_GameRegion(this);
							else 
								decide_setting_as_everyone_ANY(this);
						}
						else 	// title_session
						{
							decide_setting_as_everyone_ANY(::g_TitleSession);
						}
					}
					else 
					{
						decide_setting((common ? this : ::g_TitleSession));
					}
				}
				else 
				{
					// commonでもtitleでもなければルール設定じゃないだろう。
					// 無視する
				}
				break;
			}
		}
		
		// check
		foreach (i, val in val_list) 
			printf("val_list[%d] : %d\n", i, val);
		
		return true;
	}

	//----------------------------------------------------------------------

	// callback : (Hostのみ)全員のルール要求から配布ルールを決定する
	function onMakeDecideSetting()
	{
		printf("call onMakeDecideSetting\n");
		if (setting_own == null) return;
		
		if (rule.isHost() == false) {
			printf("I'm not HOST ... playerID : %d\n", rule.playerID);
			return;
		}

		local setting_own_keys = setting_own.keys();

		// 全員のルール構造体の内容を吟味して、決定した内容を全員分書き戻す
		
		for (local i=0; i<setting_own_keys.len(); i++) 
		{
			local key = setting_own_keys[i];
			printf("@@@@@@@ %d : \"%s\"\n", i, key);
			
			local val_list = get_rule_val_list(i);
			if (val_list != null) 
			{
				local res = decide_rule_val_list(i, val_list, key);
				if (res != false) 
				{
					set_rule_val_list(i, val_list);
				}
			}
			else 
			{
				printf("val_list is null ... \n");
			}
		}

	}

	// callback : (Hostのみ)全員のルール要求からPlaySideを決定する
	function onMakeDecidePlaySide()
	{
		printf("call onMakeDecidePlaySide\n");
		if (setting_own == null) return;
		
		if (rule.isHost() == false) {
			printf("I'm not HOST ... playerID : %d\n", rule.playerID);
			return;
		}

		// クロージャ（指定したidxのvalとして値を全員分書き出し）
		local set_playside_val = function (idx, val) : (rule, playsideStructList) 
		{
			for (local i=0; i<rule.playerNum; i++) 
			{
				local playsideStruct = playsideStructList[i];

				foreach (item in playsideStruct.root) 
				{
					item[idx] = val;
					break;	// 先頭のアイテムのみ
				}
			}
		}

		// 実際の1P/2Pの担当を決定する
		// （全員分の"PlaySide"が決定していなければならない）
		if ("PlaySide" in setting_own) 
		{
			local playside_list = get_rule_val_list(setting_own_index("PlaySide"));
			for (local i=0; i<rule.playerNum; i++) 
			{
				local _playerID = i;//0;
				foreach (ii, val in playside_list) 
				{
					if (val == i+1) 
					{
						_playerID = ii;
						break;
					}
				}
				printf("playside[%d] : %d\n", i, _playerID);
				set_playside_val(i, _playerID);
			}
		}

	}

	// callback : rule内のルール構造体の生成を行う
	function onCreateSettingStruct()
	{
		printf("call onCreateSettingStruct\n");

		// XXX 暫定：
		// SessionRule内でSQStructを生成してたんだけど、どうもうまく行かないので
		// スクリプト上で生成したのをSessionRuleに登録する形式にしとく。
		settingStructList = [];
		for (local i=0; i<rule.playerNum; i++) 
		{
			local settingStruct = Struct(rsc.find(struct_rule_setting_path));
			settingStructList.append(settingStruct);
			rule.setSettingStruct(settingStruct, i);
		}

		// playerID(own)を保持
		playerID_own = rule.playerID;

		// playside_list 生成 & 初期化
		if (playside_list) 
			playside_list = null;

		playside_list = [];
		for (local i=0; i<rule.playerNum; i++) 
		{
			playside_list.append( -1 );
		}

	}

	// callback : rule内のPlaySide構造体の生成を行う
	function onCreatePlaySideStruct()
	{
		printf("call onCreatePlaySideStruct\n");

		// XXX 暫定：
		// SessionRule内でSQStructを生成してたんだけど、どうもうまく行かないので
		// スクリプト上で生成したのをSessionRuleに登録する形式にしとく。
		playsideStructList = [];
		for (local i=0; i<rule.playerNum; i++) 
		{
			local playsideStruct = Struct(rsc.find(struct_rule_playside_path));
			playsideStructList.append(playsideStruct);
			rule.setPlaySideStruct(playsideStruct, i);
		}

	}

	// callback : rule内のルール構造体に自分の値を入れる
	function onSetYourSetting()
	{
		printf("call onSetYourSetting\n");
		if (setting_own == null) return;

		local settingStruct = settingStructList[rule.playerID];

		if (settingStruct) 
		{
			local setting_own_keys = setting_own.keys();
			
			foreach (item in settingStruct.root) 
			{
				local i;
				for (local i=0; i<item.len(); i++)
				{
					if (i >= setting_own.len()) 
						break;
					item[i] = setting_own[setting_own_keys[i]];
					printf("settingStruct[%d][%d] <- setting_own[\"%s\"] : %d (%d)\n", rule.playerID, i, setting_own_keys[i], item[i], setting_own[setting_own_keys[i]]);
				}
				
				if (item.len() < setting_own.len()) 
					printf("too small settingStruct(%d) < setting_own(%d)\n", table.len(), setting_own.len());
				
				break;	// 先頭のアイテムのみ
			}
		}
	}

	// callback : 配布ルール(settingのみ)が決定/受け取った際のイベント
	function onDecideSetting()
	{
		printf("call onDecideSetting: rule_info_overlapObj=%s\n", rule_info_overlapObj);

		// setting
		if (settingStructList) 
		{
			local settingStruct = settingStructList[rule.playerID];
			
			// setting_ownにコピー
			local setting_own_keys = setting_own.keys();
			foreach (item in settingStruct.root) 
			{
				for (local i=0; i<item.len(); i++) 
				{
					if (i >= setting_own.len()) 
						break;
					setting_own[setting_own_keys[i]] = item[i];
					printf("settingStruct[0][%d] : %d (\"%s\")\n", i, item[i], setting_own_keys[i]);
				}
				
				if (item.len() < setting_own.len()) 
					printf("too small settingStruct(%d) < setting_own(%d)\n", table.len(), setting_own.len());
				
				break;	// 先頭のアイテムのみ
			}
			// ckeck
			foreach (key, val in setting_own) 
				printf("setting_own : \"%s\" %d\n", key, val);
		}

		// 決定済みルール情報ダイアログを更新
		if (rule_info_overlapObj) 
			rule_info_overlapObj.update_subitem_indicator();

	}

	// callback : PlaySideが決定/受け取った際のイベント
	function onDecidePlaySide()
	{
		// playside
		if (playsideStructList) 
		{
			local playsideStruct = playsideStructList[rule.playerID];
			
			// playside_listにコピー
			foreach (item in playsideStruct.root) 
			{
				for (local i=0; i<rule.playerNum; i++) 
				{
					printf("playside[%d] : playerId=%d\n", i, item[i]);
					playside_list[i] = item[i];
				}
				break;	// 先頭のアイテムのみ
			}
		}

		// 決定済みルール情報ダイアログを更新
		if (rule_info_overlapObj) 
			rule_info_overlapObj.update_member();

	}

	//----------------------------------------------------------------------

	// 決定済みルール情報ダイアログ (通信プレイ開始前 用)
	// (メニューSEはpauseされていないものとする)

	rule_info_dialog = null;
	rule_info_overlapObj = null;

	// open
	function open_rule_info_dialog()
	{
		if (rule_info_dialog) return;

		printf("------------ open_rule_info_dialog() start \n");

		// (メニューSEはpauseされていないものとする)

		local guidKey = "GuideBody__NULL_DUMMY";//null

		rule_info_overlapObj = _create_session_rule_info_overlapObj(this);

		// ダイアログ生成
		rule_info_dialog = NoticeDialog(rule_info_overlapObj);
		rule_info_dialog.init();
		rule_info_dialog.open_by_string(
				rule_info_dialog.ConvNoticeMsg(null, null), 
				guidKey
		);
		::g_menu_sound.on_matching_ok();
	}

	// close
	// (warranty_disp : true で表示期間の最低保証 あり)
	function close_rule_info_dialog(warranty_disp=false)
	{
		printf("------------ close_rule_info_dialog() start \n");
		if (warranty_disp) 
		{
			// subitemインジケータ類が全て更新表示されるまで待つ
			// (ダイアログ表示期間の最低保証 あり)
			rule_info_overlapObj.wait_warranty_disp();
		}

		// (メニューSEはpauseされていないものとする)

		if (rule_info_dialog) 
		{
			// SE再生
			::g_menu_sound.on_back();

			rule_info_dialog.close();
		}

		rule_info_dialog = null;
		rule_info_overlapObj = null;

		printf("------------ close_rule_info_dialog() end \n");
	}

	//----------------------------------------------------------------------

	// member表示 生成
	function create_memberItem()
	{
		if (rule) 
		{
			memberItems = [];
			for (local i=0; i<rule.playerNum; i++) 
			{
				memberItems.append(
					SessionMemberItem(i, (i == rule.playerID), ping_iconList, true)
				);
			}
		}
	}

	// member表示 解放
	function release_memberItem()
	{
		if (memberItems) 
		{
			foreach (i, item in memberItems) 
			{
				item.close();
				item.poll();
			}
			wait(0);
			foreach (i, item in memberItems) 
			{
				while (item.frame != null) 
				{
					item.poll();
					wait(0);
				}
			}
			foreach (i, item in memberItems) 
			{
				memberItems[i] = null;
			}
		}
		memberItems = null;
	}

	// member表示 開始
	function open_memberItem()
	{
		// 表示ON
		if (memberItems) 
		{
			foreach (item in memberItems) 
			{
				item.setVisible(member_display ? true : false);
				item.open();
			}
		}
	}

	// セッション維持でゲームプレイ中に呼ぶ処理
	// @param  常にタイトルの処理を呼ぶか
	// @return ゲーム終了か
	// (override : CommonSession)
	function poll_game_play(_force_exec_title = false)
	{
		if (memberItems) 
		{
			// 情報の更新
			foreach (item in memberItems) 
			{
				item.poll();
			}
		}
		if (m_game_prepared || _force_exec_title) // XXX セッション中はステートの準備が終わってから、リプレイ再生中はステートの準備が済んでからしか呼ばれないので常に呼ぶ
			return ::g_TitleSession.poll_game_play(::g_emu_task, ::g_systemdata); 
		else
			return false;
	}

	// ルームメンバー情報表示のON/OFF
	// 実際の反映
	// (override : CommonSession)
	function apply_memberDisplay()
	{
		if (memberItems) 
		{
			foreach (item in memberItems) 
			{
				item.setVisible(member_display ? true : false);
			}
		}
	}

	// (override : CommonSession)
	function done() {
		::g_TitleSession.done(::g_emu_task, ::g_systemdata); 
		::CommonSession.done();
		m_game_prepared = false;
	}

	//----------------------------------------------------------------------

	// RoomMemberInfoManager
	memberInfoManager = null;

	// memberInfoManager 生成
	function create_memberInfoManager()
	{
		if (rule) 
		{
			memberInfoManager = SessionMemberInfoManager(rule.playerNum, rule.playerID, false);
		}
	}

	// memberInfoManager 解放
	function release_memberInfoManager()
	{
		if (memberInfoManager) 
		{
			memberInfoManager.release();
			memberInfoManager = null;
		}
	}

	// ルームメンバ情報の取得 (SessionMemberInfoManagerから取得)
	function get_MemberInfo(_playerID)
	{
		local ret = null;
		
		if (memberInfoManager) 
		{
			ret = memberInfoManager.getInfo(_playerID);
		}
		
		return ret;
	}

	function is_debug_MemberInfo()
	{
		if (memberInfoManager) 
		{
			return memberInfoManager.debug
		}
		return false;
	}

	//----------------------------------------------------------------------

	// ルールやり取り 開始
	function start_rule()
	{
/*		if (! recv_splitter) 
		{
			// recv_splitter 生成
			local res = create_recv_splitter();
			if (!res) 
			{
				printf("start_rule() : create_recv_splitter() is result:false\n");
				onError(-1);
				cancel(true);	// 終了（とりあえずcancel処理）
				return false;
			}
		}*/

		if (rule) rule = null;
		rule = SessionRule(this);
		
		if (rule.init(net, NOTICE_DIALOG_TIMEOUT) == false) 
///		if (rule.init(net, recv_splitter, NOTICE_DIALOG_TIMEOUT) == false) 
		{
			printf("start_rule() : rule.init() is result:false\n");
			rule = null;
			setError();
			return false;
		}

		// memberInfoManager 開始
		// (解放はsweep_rule()が行う
		create_memberInfoManager();

		return true;
	}

	// ルールやり取り 実際の通信処理開始
	function start_rule_communication() 
	{
		if (rule) 
			rule.start(); 
	}

	// ルール処理の終了確認
	function is_rule_termination()
	{
		local ret = true;
		if (rule) 
		{
			ret = rule.termination;
			if (rule.error != SessionRuleError.NORMAL) 
			{
				printf("is_rule_termination() : SessionRuleError !! ... %s\n", rule.error);
				setError();
				ret = true;	// 呼び元のループ内のwait_check()にエラーを拾わせる
			}
		}
		return ret;
	}

	// ルールやり取り 終了（完了後に実行）
	function done_rule()
	{
		local ret = false;
		
		printf("done_rule() : start\n");
		if (rule && rule.termination && rule.error == SessionRuleError.NORMAL) 
		{
			// 配布ルールをsetting_ownへコピー済み (onDecideSetting()イベント)
			
			// 決定PlaySideをplayside_listへコピー済み (onDecidePlaySide()イベント)
			
			// padinfo emu反映 開始
			::g_emu_task.begin_update_padinfo();
			
			// PlaySide情報のplayerIDを登録
			if (playside_list) 
			{
				for (local i=0; i<rule.playerNum; i++) 
				{
					::g_emu_task.setNetPlayerId(playside_list[i], i);
				}
			}
			
			// emuKeyFilterの登録
			{
				local emu_key_filter = ::g_TitleSession.get_emu_key_filter();
				printf("emu_key_filter : %04x\n", emu_key_filter);
				for (local i=0; i<::g_TitleSession.get_player_num(); i++) 
				{
					::g_emu_task.setEmuKeyFilter(i, emu_key_filter);
				}
				::g_emu_task.setSystemKeyInit();
			}
			
			// padinfo emu反映 終了
			::g_emu_task.end_update_padinfo();
			
			ret = true;
		}
		else 
		if (rule && rule.error != SessionRuleError.NORMAL) 
		{
			printf("done_rule() : rule error wait\n");
			setError();
		}
		else 
		{
			printf("done_rule() : error wait\n");
			setError();
		}

		printf("done_rule() : release rule\n");
		// XXX 暫定：
		// SessionRule内でSQStructを生成してたんだけど、どうもうまく行かないので
		// スクリプト上で生成したのをSessionRuleに登録する形式にしとく。
		if (settingStructList) settingStructList = null;
		if (playsideStructList) playsideStructList   = null;

		if (ret) 
		{
			// member表示 生成
			create_memberItem();
		}

		rule = null;

		printf("done_rule() : done.\n");

		return ret;
	}

	// ルールの後始末
	function sweep_rule()
	{
		printf("sweep_rule()\n");

		// 通知イベント(汎用)を直接使ってmatch_play終了イベントを実行する
		onNotify("signal_match_play_done");

		// 対戦相手を一緒に遊んだプレイヤーリストに登録
		addPlayerHistory();

		// ローカル環境の設定に戻す 
		{
			// Original Bug Emulate フック解除
			hookEmulateOriginalBug();
			
			// emuKeyFilterの登録解除
			{
				// padinfo emu反映 開始
				::g_emu_task.begin_update_padinfo();
				
				local emu_key_filter = ::g_TitleSession.get_emu_key_filter();
				local use_emu_key = ::g_TitleSession.get_use_emu_key();
				emu_key_filter = emu_key_filter & ~use_emu_key;
				for (local i=0; i<::g_TitleSession.get_player_num(); i++) 
				{
					::g_emu_task.setEmuKeyFilter(i, emu_key_filter);
				}
				::g_emu_task.setSystemKeyInit();
				
				// padinfo emu反映 終了
				::g_emu_task.end_update_padinfo();
			}
			
			// システムに反映 （コントローラ設定）(padinfo)
			::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system();
			// SRAMのON/OFF
			::g_emu_task.sram = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SAVEDATA).get_emu_buram();
			// emulator CPU(m68k) clockup
///			::g_emu_task.clockup = ::g_systemdata.get_data_setting_etc__cpu_m68k_clockup();
		}

		// member表示 解放
		release_memberItem();

		// (done_rule()が呼ばれてない可能性)
		rule = null;

		// あいさつ機構 終了
		done_greeting();

		// memberInfoManager 解放
		release_memberInfoManager();

		// recv_splitter 解放
///		release_recv_splitter();

		// playside_list 解放
		playside_list = null;

		// playerID(own)をクリア
		playerID_own = null;

	}

	// 
	function prepare_game_play()
	{
		// （XXX 暫定）
		
		if (setting_own == null) 
		{
			// 
		}
		
		// PlaySideはrule_done()でemuに反映済み
		
		
		// Original Bug Emulate フック登録
		// (再初期化/リセットより前にフック登録しなければならない)
		hookEmulateOriginalBug(false);	// バグ修正ありを強制
		
		// 強制 SRAM：OFF (SramEnableは再初期化/リセットでも保持され続ける)
		// 
		// 基本的には頭出しstateデータ内のSRAM ON/OFF値が採用されるのだが
		// 頭出しstateデータ自体が用意されてない場合を考慮して
		// 事前に設定しておく。
		::g_emu_task.sram = false;
		
		// 強制 emulator CPU(m68k) clockup：OFF (CpuClockupEnableは再初期化/リセットでも保持され続ける)
		// 
		// (頭出しstateデータ内には記録されていない)
///		::g_emu_task.clockup = false;
		
		
		// member表示 開始
		member_display = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).get_member_display();
		open_memberItem();
		
		
		// 指定されたタイトル依存な設定値でゲームPlayするための準備を行う
		
		// emulator CPU(m68k) clockup
///		{
///			local val = get_setting_own_value("Request_CpuClockup");
///			if (val) 
///			{
///				val -= 1;	// (val:0はANY指定)
///				::g_emu_task.clockup = (val > 0);
///			}
///		}
		
		local sdi_regionTag = region_all_form_tag(
				setting_own["Request_GameRegion"]
		);
		// (テスト)
		if (is_entity_game_region(sdi_regionTag) == false) 
		{
			for (local i=0; i<16; i++) printf("=");
			printf(" prepare_game_play() : not entity_game_region ... %s\n", sdi_regionTag);
		}
		// （戻り値は「emuリセット済みか？」）
		local resetted = ::g_TitleSession.prepare_game_play(setting_own, sdi_regionTag);
		if (!resetted) 
		{
			reset_emulator();
			// ↑でsystemデータ設定が反映されてしまうので
			// もっかいSRAM:OFFにする
			::g_emu_task.sram = false;
		}

		m_game_prepared = true;
	}

	//----------------------------------------------------------------------
	// あいさつ関連
	//----------------------------------------------------------------------

	// callback : greeting内の構造体の生成を行う
	function onCreateGreetingStruct()
	{
		printf("call onCreateGreetingStruct\n");

		// XXX 暫定：
		// SessionRuleと同様に、スクリプトからSQStructインスタンスを渡してやる

		greetingStructList = [];
		for (local i=0; i<greeting.playerNum; i++) 
		{
			local greetingStruct = Struct(rsc.find(struct_greeting_path));
			greetingStructList.append(greetingStruct);
			greeting.setStruct(greetingStruct, i);
		}

	}

	// あいさつ機構 開始
	function start_greeting()
	{
		if (! recv_splitter) 
		{
			// recv_splitter 生成
			local res = create_recv_splitter();
			if (!res) 
			{
				printf("start_greeting() : create_recv_splitter() is result:false\n");
				onError(-1);
				cancel(true);	// 終了（とりあえずcancel処理）
				return false;
			}
		}

		if (greeting) greeting = null;
		greeting = SessionGreeting(this);
		
		if (greeting.init(net, recv_splitter) == false) 
		{
			printf("start_greeting() : greeting.init() is result:false\n");
			greeting = null;
			onError(-1);
			cancel(true);	// 終了（とりあえずcancel処理）
			return false;
		}

		return true;
	}

	// あいさつ機構 終了
	function done_greeting()
	{
		greeting = null;

		if (greetingStructList) greetingStructList = null;
	}

	// あいさつ送信 開始
	// no      : 1以上 (0は未受信用)
	// goodbye : trueで「終了あいさつ」として扱う
	function send_greeting(no, goodbye)
	{
		if (! greeting) 
			return false;	// 失敗

		if (!greeting.sending && no > 0) 
		{
			return greeting.send(no, goodbye);
		}

		return false;	// 失敗
	}

	// あいさつ送信中チェック
	function check_sending_greeting()
	{
		if (! greeting) 
			return false;	// 完了扱い？

		return greeting.sending;
	}

	// 受信あいさつ 取得
	// (自身が送ったあいさつも取得可)
	function received_greeting(_playerID)
	{
		local ret = 0;	// (0は未受信用)

		if (greeting) 
		{
			ret = greeting.getReceived(_playerID);
		}

		return ret;
	}

	// 受信あいさつ 取得
	// xxx : 暫定
	// 自分と相手一人しかいない場合を想定
	function received_greeting__pair(_bSelfMember=false)
	{
		local ret = 0;	// (0は未受信用)

		if (greeting) 
		{
			local _playerID = greeting.playerID;
			if (! _bSelfMember) 
				_playerID = _playerID ^ 1;

			ret = greeting.getReceived(_playerID);
		}

		return ret;
	}

	// 終了あいさつチェック
	// (自身が送った終了あいさつもチェック可)
	function is_goodbye(_playerID)
	{
		local ret = false;

		if (greeting) 
		{
			ret = greeting.getGoodbye(_playerID);
		}

		return ret;
	}

	// 終了あいさつチェック (全員分)
	function is_goodbye_all()
	{
		if (! greeting) 
			return false;

		for (local i=0; i<greeting.playerNum; i++) 
		{
			if (greeting.getGoodbye(i)) 
				return true;
		}

		return false;
	}

	// 終了あいさつチェック (自分以外)
	function is_goodbye_other()
	{
		if (! greeting) 
			return false;

		for (local i=0; i<greeting.playerNum; i++) 
		{
			if (i == greeting.playerID) 
				continue;
			if (greeting.getGoodbye(i)) 
				return true;
		}

		return false;
	}

	//----------------------------------------------------------------------
	// recv_splitter 関連
	//----------------------------------------------------------------------

	// recv_splitter 生成
	function create_recv_splitter()
	{
		// recv_splitter 解放
		if (recv_splitter) recv_splitter = null;

		recv_splitter = SessionRecvSplitter(this);
		if (recv_splitter.init(net) == false) 
		{
			printf("create_recv_splitter() : recv_splitter.init() is result:false\n");
			recv_splitter = null;
		
		}

		return (recv_splitter != null);
	}

	// recv_splitter 解放
	function release_recv_splitter()
	{
		printf("release_recv_splitter() : \n");

		recv_splitter = null;
	}


	//----------------------------------------------------------------------
	// 招待(invite)メッセージ 関連
	//----------------------------------------------------------------------

	codeList = null;

//	static codeList = ["", null, "\x0a"];
//	static codeList = ["", null, "\n"];

	// 招待(invite)メッセージ & プレイヤー履歴説明 用 codeList生成
	function _make_codeList()
	{
		codeList = [
			get_item_string( get_title_item(this.get_dev_id()).name ), 
			get_item_string( get_system_prof().root["series_name"] ), 
			"\x0a", //"\n",
		];
	}

	// override
	// 招待メールのsubject文字列を返す
	function get_invite_mail_subject()
	{
		local key = "MailMsg__INVITE_SUBJECT";
		return get_item_string(
				rsc.find(mail_string_path).root.message[key], 
				codeList, 
				codeList[0]
		);
	}

	// override
	// 招待メールの本文(body)文字列を返す
	function get_invite_mail_body()
	{
		local key = "MailMsg__INVITE_SUBJECT";
		switch (::g_TitleSession.get_play_type()) 
		{
		case "vs":
			key = "MailMsg__INVITE_BODY_VS";
			break;
		case "coop":
			key = "MailMsg__INVITE_BODY_COOP";
			break;
		case "alt":
		default:
			key = "MailMsg__INVITE_BODY_ALT";
			break;
		}
		return get_item_string(
				rsc.find(mail_string_path).root.message[key], 
				codeList, 
				codeList[0]
		);
	}

	//----------------------------------------------------------------------
	// 一緒に遊んだプレイヤー(プレイヤー履歴) 関連
	//----------------------------------------------------------------------

	// 対戦相手を一緒に遊んだプレイヤーリストに登録
	// (override)
	function addPlayerHistory(description=null)
	{
/*
		if (description == null) 
		{
			description = get_item_string(
					rsc.find(mail_string_path).root.player_history["HistoryMsg__DESCRIPTION"], 
					codeList, 
					codeList[0]
			);
		}
*/
		::CommonSession.addPlayerHistory( description );
	}

	//----------------------------------------------------------------------
	// カスタム検索（セッション検索）
	//----------------------------------------------------------------------

	// 情報の数を取得
	function getInfoListLen() 
	{
		return getRoomCount();
	}

	function getval(table, name, defaultValue=null) {
		return (name in table) ? table[name] : defaultValue;
	}
	

	// 情報のデータを取得
	function getInfoList(index, table=null) 
	{
		local room = getRoomData(index);
		if (room != null) 
		{
			if (table == null) 
			{
				table = {
					icon   = null,
					name   = null,
					ping   = null,
					region_form = null,
					region_form_index = null,
					regionTag = null,
				};
			}
			table.icon   = null;
			table.name   = room.name;
			table.ping   = ping2index(room.ping);
			table.region_form = region_all_form["form"];
			{
				// region_all_form["form"][0]がまだ設定されてない？
				if (region_all_form["form"][0] == null) 
				{
					// この時点なら確実に<ANY>指定文字が各subitem.formに
					// 設定されているハズ
					region_all_form["form"][0] = get_subitem_param(0)["form"][0].slice(0);
				}
			}
			table.region_form_index = room.attribute[setting_own_index("Request_GameRegion")];
			table.regionTag = region_all_form_tag(table.region_form_index);

			// printf("getInfoList(%d) : name = \"%s\" ping = %s[us]\n", index, room.name, room.ping);
			return table;
		}
		return null;
	}
}


//----------------------------------------------------------------------
// 
//----------------------------------------------------------------------

// セッションルール関連 準備
function prepare_session_rule()
{
	// formを自動生成する
	::g_CommonSession.generate_subitem_format__request_game_regionTag( ::g_CommonSession.param );
	::g_CommonSession.generate_subitem_format__play_side( ::g_TitleSession.param, ::g_TitleSession.get_player_num() );

	// ANY指定の表示文字列を各subitem.formに反映
	::g_CommonSession.set_subitem_strANY( ::g_CommonSession.param["strANY"] );
	::g_TitleSession.set_subitem_strANY( ::g_CommonSession.param["strANY"] );

	// region_all_formにANI指定文字を設定する
	::g_CommonSession.set_region_all_form_strANY( ::g_CommonSession.param["strANY"] );


	::util_load_script( conv_path("system/script/session_ui_member.nut") );
	// ダミーインスタンスを生成してクラス登録する
	local test = SessionMemberInfoManager(0, 0);
	test = null;
	test = SessionMemberItem(0, false, ::g_CommonSession.ping_iconList, true, false);
	test = null;

	::util_load_script( conv_path("system/script/session_rule_info.nut"));
	// ダミーインスタンスを生成してクラス登録する
	test = _create_session_rule_info_overlapObj(null);
	test = null;
/*
	// あいさつ表示系もついでに
	system(conv_path("system/script/session_greeting.nut"));
	// ダミーインスタンスを生成してクラス登録する
	test = SessionGreetingParamObject();
	test = null;
	// ダミーインスタンスを生成してクラス登録する
	test = ResultWithGreetingOverlap(null, 0);
	test = null;
*/
}

