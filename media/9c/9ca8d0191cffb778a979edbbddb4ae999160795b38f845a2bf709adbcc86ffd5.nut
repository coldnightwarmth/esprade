//----------------------------------------------------------------------
// セッション生成
//----------------------------------------------------------------------

const FRAME_QUICK_HOST_TIMEOUT_BASE  = 1800; // セッション募集を維持して待つ最低フレーム数
const FRAME_QUICK_HOST_TIMEOUT_RANGE =  300; // セッション募集を維持して待つフレーム数変動分
const FRAME_SEARCH_PERIOD            =  180; // 再検索のインターバルフレーム数
const FRAME_SESSION_END_WAIT         =   60; // セッション自動終了に終了シグナルを投げて待つ時間

enum GetSignalAllMode {
  OR,
  AND,

  NUM
};

// セッション中の他ユーザへのリクエストビット
enum SessionRequestSignal {
  REQUEST_LOGOUT       = 0x0001,  // セッション終了要求
  REQUEST_RESET        = 0x0002,  // リセット要求
  AUTO_TERMINATED      = 0x0010,  // セッション自動終了
};

//----------------------------------------------------------------------
// 共通なセッション設定の管理
//----------------------------------------------------------------------

// セッション設定の項目数は
// const.nutで定義されている SESSION_SETTING_NUM_MAX より
// 多くてはいけない。

// 複数機種共通セッション

class CommonSessionBase extends SessionBase
{
	// net module
	net = null;

	// rule module
	rule = null;

	// 検索中のタイムアウト用カウント
	search_period = 0;
	// セッション維持タイムアウト
	session_timeout = 0;
	// セッションの許可モード
	session_any_mode = null;

	// version
	version = null;

	last_checkPing = null; // 検索動作専用

	// rsc
	resource_list = null;

	member_display = null;

	// error XXXX ネットモジュールから取得するように直すこと
	lastErrorCode = null;
	wait_check_dialog_displayed = null;
	m_request_bit = null;
	m_received_signal = null;
	m_quick_match = null;
	m_session_end_count = 0;
	m_last_member_count = null;
	m_last_result = 0;

	static SessionOperateTypesTag = [
		"QUICK_MATCH", 			// クイックマッチ
		"CUSTOM_SEARCH", 		// カスタム(検索)
		"JOIN_SESSION", 		// (検索)セッションに接続
		"CREATE_SESSION", 		// クリエイトセッション
		"CREATE_IV_SESSION", 	// クリエイトセッション（招待）
		"WAIT_IV_RESULT", 	    // クリエイトセッション（招待）
		"INVITE_MATCH", 		// 招待(された)マッチ
		"KEEP_SESSIONT",		// セッション維持
		"CANCEL",				// キャンセル処理中
		"ERROR",				// エラー処理中
		"TERMINATED",			// 正常終了状態
		"",                     // (type外でエラーダイアログを出す用)
	];

	m_signout_is_fatal = false;
	m_signout_detected = null;
	m_signout_dialog_ready = null;
	m_game_mode = SessionGameMode.NORMAL;
	m_input_must_connected = null;
	m_input_must_dialog_ready = null;

	/**
	 * コンストラクタ
	 * _path コンフィグ情報のパス
	 */
	constructor(_path) 
	{
		::SessionBase.constructor(_path);

		initResource();

		// リソースロード
		rsc = Resource();
		rsc.load( resource_list );
		while (rsc.loading)
			wait(0);

		s_SessionOperateMode = SessionOperateTypes.ENUM_MAX_NUM;

		preNetwork();

		// ネットワークモジュール生成
		// delegate 指定でイベントをこのオブジェクトに送る
		if( System.getSpec() == "nx" ) {
			if( GameContent.IsNetworkModule() ) {
				net = NetworkModule(this);
			}
		} else {
			net = NetworkModule(this);
		}

		postNetwork();

		initVoiceChat();

		session_any_mode = false;

		member_display = 1;

		m_signout_is_fatal = false;
		m_signout_detected = false;
		m_signout_dialog_ready = true;
		m_game_mode = SessionGameMode.NORMAL;
		m_input_must_dialog_ready = true;

		wait_check_dialog_displayed = false;
		m_request_bit = 0x0000;
		m_received_signal = [];
		for (local no = 0; no < GetSignalAllMode.NUM; no++)
			m_received_signal.append(0x0000);
		m_quick_match = false;
		m_session_end_count = 0;
	}

	// タイトル切り替え時に必要な再初期化
	function reinit() {
		::SessionBase.reinit();
	}

	// --

	function set_signout_is_fatal(_is_fatal) {
		m_signout_is_fatal = _is_fatal;
	}

	function get_signout_is_fatal() {
		return m_signout_is_fatal;
	}

	function set_game_mode(_mode) {
		m_game_mode = _mode;
	}

	function get_game_mode() {
		return m_game_mode;
	}

	function set_input_must_connected(_input) {
		m_input_must_connected = _input;
	}

	function get_input_must_connected() {
		return m_input_must_connected;
	}

	// ネットワーク機能を使う権限があるか
	function checkPrivilege() {
		return true;
	}

	function initResource(){};

	function preNetwork(){};
	function postNetwork(){};

	// ボイスチャット初期化用
	function initVoiceChat(){};

	// 適切にログインできてるかどうか
	function checkLogin() {
		return false;
	}

	// 通知メッセージの表示待ちをすべき状態か
	function isNeedWaitMessageResult(_result) {
		return false;
	}

	//----------------------------------------------------------------------
	// 一緒に遊んだプレイヤー(プレイヤー履歴) 関連
	//----------------------------------------------------------------------

	// 対戦相手を一緒に遊んだプレイヤーリストに登録
	function addPlayerHistory(description=null)
	{
/*
		// NetworkModule::addHistory(const SQChar *)は引数にnullを渡すと
		// SQChar*の仕様により文字列"null(0x0)"が渡されてしまう。
		if (description == null) 
			description = "";

		// とりあえず投げっぱなし
		local res = net.addHistory( description );
		printf("addHistory() : res=%s\n", res.tostring());
		if (res) 
		{
			res = null;
			while (1)
			{
				res = net.checkAddHistory();
				if (res != null) break;
				wait(0);
			}
			printf("checkAddHistory() : res=0x%08x\n", res);
		}
*/
	}

	function get_dev_id() 
	{
		// 現在のタイトルのdev_id (TitleSession)
		return ::g_TitleSession.get_dev_id();
	}

	function get_ver_emu() 
	{
		// emulatorバージョン（おそらく動作保証された最新のemulator）
		return ::g_emu_task.emuVersion;
//		printf("CommonSessionWithRule : ver_emu = %x\n", ver_emu);
	}

	function get_ver_title() 
	{
		// 「タイトル依存なセッション設定」のバージョン
		return ::g_TitleSession.get_version();
	}

	function get_ver_region() 
	{
		// game_region定義のバージョン
		return ::get_game_region_version();
	}

	// ----------------------------------
	// 参加者全員がANY指定だった場合の決定値を返す。
	// 戻り値が0(ANY指定)のままだったらエラー
	// userId :  0:Host, 1:Client0, 2:Client1, ...
	// ----------------------------------
	function get_default_setting_as_everyone_ANY(no_or_key, userId)
	{
		local ret = 0;

		// （扱ってる各設定はルール関連ではない）

		return ret;
	}

	// ----------------------------------
	// このクラス(class CommonSession)および派生クラスで使用する
	// リソースを登録する。
	// （コンストラクタ用）
	// ----------------------------------
	function add_resource( ... )
	{
		if (resource_list == null) 
			resource_list = [];

		for (local i=0; i<vargc; i++)
		{
			resource_list.append(vargv[i]);
		}
	}

	//----------------------------------------------------------------------
	// ルーム条件設定 関連
	//----------------------------------------------------------------------

	// ルームメンバー情報表示のON/OFF
	function set_memberDisplay(b)
	{
		// フラグを設定
		member_display = (b ? 1 : 0);
		apply_memberDisplay();
	}

	// 取得
	function get_memberDisplay()
	{
		return member_display;
	}

	// 実際の反映
	function apply_memberDisplay()
	{
		// (派生クラスで実装してね)
	}

	// ルームメンバ情報の取得
	function get_RoomMemberInfo(bSelfMember, params)
///	function get_RoomMemberInfo(bSelfMember, params=NETWORK_USERDATA.ALL)
	{
		local ret = null;

		// 後で考える
		//if (bSelfMember) 
		//	ret = net.getSelfMember(params);
		//else 
		//	ret = net.getPeerMember(params);

		local Member = net.getSessionMembers();
		if( Member )
		{
			//info
			//	name
			//	isLocal
			//	rtt
			//２人にしか対応していない
			foreach(info in Member)
			{
				if (bSelfMember)
				{
					if(info.isLocal)
					{
						return info;
					}
				}
				else
				{
					if( !info.isLocal)
					{
						return info;
					}
				}
			}
		}

		return ret;
	}

	// ----------------------------------------------------------

	// セッション処理のモード
	s_SessionOperateMode = null;

	// セッション生成／検索処理以外から状態フラグをクリアする用
	function clearStatus()
	{
		print("Session::clearStatus()\n");
		s_SessionOperateMode = SessionOperateTypes.ENUM_MAX_NUM;
		wait_check_dialog_displayed = false;
		m_request_bit = 0x0000;
		for (local no = 0; no < m_received_signal.len(); no++)
			m_received_signal[no] = 0x0000;
		m_quick_match = false;
		m_session_end_count = 0;
		m_last_member_count = null;
		m_last_result = 0;
		stop_view_nowloading();
	}

	function keep()
	{
		s_SessionOperateMode = SessionOperateTypes.KEEP_SESSIONT;
	}

	function isInNetworkGame()
	{
		return s_SessionOperateMode == SessionOperateTypes.KEEP_SESSIONT;
	}

	/*
	 * セッション処理へのキャンセル要求
	 */
	function cancel()
	{
		printf("Session::cancel\n");
		if (s_SessionOperateMode < SessionOperateTypes.ENUM_MAX_NUM) {
			s_SessionOperateMode = SessionOperateTypes.CANCEL;
			wait_check_dialog_displayed = false;
//			start_view_nowloading( NowLoadingTypes.PLEASE_WAIT );
			this.waitLeave();
		}
	}

	/*
	 * セッション処理へのエラー要求
	 */
	function setError(errorCode=-1)
	{
		printf("session error\n");
		this.waitLeave();
		lastErrorCode = errorCode;
		s_SessionOperateMode = SessionOperateTypes.ERROR;
	}

	/**
	 * セッションの終了待ち
	 */
	function done() {
		printf("session done\n");
		this.waitLeave();
		clearStatus();
	}

	/**
	 * セッション終了待ち
	 */
	function waitLeave(timeout = 0)
	{
		local counter = 0;
		while (net.checkLeave() == null) {
			wait(0);
			counter++;
			if (timeout && counter >= timeout)
				break;
		}
		printf("leave end (counter=%d, timeout=%d)\n", counter, timeout);
	}

	/**
	 * セッションがアイドル状態か
	 */
	function isIdle() {
		if ( null != net.checkLeave() )
			return true;
		else {
			this.waitLeave(); // 通常はここには来ないはず、leave処理が終わるのをもう一回待ってみる
			return null != net.checkLeave();
		}
	}

	/*
		シグナル設定
	*/
	function SetSignal(signal)
	{
		::g_emu_task.setSignal(signal);
	}

	/*
		履歴論理和での全員分シグナルを受信
	*/
	function GetAccumulatedSignalAll(mode)
	{
		local current_signal = ::g_emu_task.getSignalAll(mode);
		m_received_signal[mode] = m_received_signal[mode] | current_signal;
		return m_received_signal[mode];
	}

	// 切断要求
	function RequestLogout()
	{
		m_request_bit = m_request_bit | SessionRequestSignal.REQUEST_LOGOUT;
		SetSignal(SessionRequestSignal.REQUEST_LOGOUT);
	}


	function GetMode()
	{
		return s_SessionOperateMode;
	}

	// 待ち系のセッション中かどうか
	function isWaiting() {
		switch (s_SessionOperateMode) {
		case SessionOperateTypes.CUSTOM_SEARCH:
		case SessionOperateTypes.CREATE_SESSION:
		case SessionOperateTypes.CREATE_IV_SESSION:
		case SessionOperateTypes.WAIT_IV_RESULT:
			return true;
		}
		return false;
	}
  
	// エラーダイアログを擬似的に出す
	function phony_error_dialog( _errorCode )
	{
		s_SessionOperateMode = SessionOperateTypes.GENERAL_DUMMY;
		lastErrorCode = _errorCode;
		wait_check();
		clearStatus();
	}

	//----------------------------------------------------------------------

	/**
	 * 検索条件情報を返す処理
	 */
	function get_searchCondition(set_any_common=false ,set_any_title=false) 
	{
		init_setting_own(set_any_common, set_any_title);
		return {};
	}

	/**
	 * 作成条件情報を返す処理
	 */
	function get_createCondition(set_any_common=false ,set_any_title=false, invite=false) 
	{
		init_setting_own(set_any_common, set_any_title);
		return { maxMember = ::g_TitleSession.get_player_num() };
	}

	/**
	 * セッション生成
	 * @param invite 招待セッション
	 */
	function create(invite=false) {
		printf("session_create(%s)\n", invite);
		// 最大player人数
		if (checkLogin() && net.createSession(get_createCondition(false, false, invite))) {
			s_SessionOperateMode = invite ? SessionOperateTypes.CREATE_IV_SESSION : SessionOperateTypes.CREATE_SESSION;
			last_checkPing = (invite ? false : true); // 検索動作専用
			return true;
		}
		done();
		return false;
	}

	// ---------------------------------------------
	// 招待受理系

	function onRecvInvite() {
		printf("onRecvInvite called\n");
	}

	// 招待確認処理
	function _recvInvite() {
		return false;
	}

	/**
	 * 招待メール受信
	 * @return 受信成功したら true
	 */
	function recvInvite() {
		printf("call recvInvite\n");
		if (_recvInvite()) {
			last_checkPing = false; // 検索動作専用
			s_SessionOperateMode = SessionOperateTypes.INVITE_MATCH;
			printf("recvInvite success\n");
			return true;
		}
		printf("recvInvite failed\n");
		return false;
	}

	// 招待確認処理
	function _acceptBootInvite() {
		return false;
	}
	
	/**
	 * 起動時招待の受理。接続処理も開始される
	 * @return 受信成功したら true
	 */
	function acceptBootInvited() {
		if (_acceptBootInvited()) {
			last_checkPing = false; // 検索動作専用
			s_SessionOperateMode = SessionOperateTypes.INVITE_MATCH;
			printf("acceptBootInvite success\n");
			return true;
		}
		printf("acceptBootInvite failed\n");
		return false;
	}

	/**
	 * 招待起動受諾での自動起動状態をキャンセルする
	 */
	function _cancelAcceptInvited() {
	}

	function cancelAcceptInvited() {
		this._cancelAcceptInvited();
		printf("Cancel accept invited.\n");
	}

	// ---------------------------------------------
	// 招待送付系

	function _sendInvite() {
		return false;
	}

	function _waitSystemUIFinished() {
	}

	/**
	 * 招待メール送信。招待処理が完了した状態で送ること
	 * @return 送信成功したら true
	 */
	function sendInvite() {
		if (_sendInvite()) {
			s_SessionOperateMode = SessionOperateTypes.WAIT_IV_RESULT;
			printf("sendInvite success\n");
			_waitSystemUIFinished();
			return true;
		}
		return false;
	}

	function _isInvited() {
		return false;
	}

	/**
	 * 招待を受理済みか
	 * @return 受理済みなら true
	 */
	function isInvited() {
		return _isInvited();
	}

	function _getInvitedDevId() {
		return get_dev_id(); // XXX
	}

	/**
	 * 招待されたゲームのdev_idを取得
	 * @return dev_id integer
	 */
	function getInvitedDevId() {
		return _getInvitedDevId();
	}


	function _isDenyInvited() {
		return false;
	}

	function isDenyInvited() {
		return _isDenyInvited();
	}

	function _sendParty() {
		return false;
	}

	function sendParty() {
		if (_sendParty()) {
			s_SessionOperateMode = SessionOperateTypes.WAIT_IV_RESULT;
			_waitSystemUIFinished();
			return true;
		}
		return false;
	}

	// 招待セッション作成後に招待可能か
	function isEnableInviteAfterCreateSession() {
		return false;
	}

	// ------------------------------------------------

	function getRoomCount() {
		return 0;
	}

	function getRoomData(idx) {
		return null;
	}

	/**
	 * ルームに参加
	 * @return 参加成功したら true
	 */
	function joinRoom(idx) {
	}

	/**
	 * 指定したルームのオーナーのプロフィール表示
	 */
	function showRoomOwnerProfile(idx) {
	}

	function onSearchStart() {
	}

	/**
	 * 検索開始
	 */
	function search(timeout=0) {
		printf("session_search()\n");
		clearStatus();
		session_any_mode = false;
		onSearchStart();
		if (checkLogin() && net.searchSession(get_searchCondition())) {
			s_SessionOperateMode = SessionOperateTypes.CUSTOM_SEARCH;
			search_period = FRAME_SEARCH_PERIOD;
			last_checkPing = true; // 検索動作専用
			return true;
		}
		done();
		return false;
	}

	/*
	 * 検索セッションへの接続
	 * @param index セッション番号(リストから指定)。未指定の場合は自分が作ったセッションで処理を開始するだけになる
	 */
	function join(index) {
		printf("session_join to %s\n", index);
		clearStatus();
		if (joinRoom(index)) {
			s_SessionOperateMode = SessionOperateTypes.JOIN_SESSION;
		} else {
			s_SessionOperateMode = SessionOperateTypes.ERROR;
		}
	}

	/**
	 * クイックサーチ処理
	 * 条件無しでの検索＞待ちを繰り返す
	 */
	function quick( any=true ) {
		printf("session_quick()\n");
		clearStatus();
		m_quick_match = true;
		session_any_mode = any;
		onSearchStart();
		if (checkLogin() && net.searchSession(get_searchCondition(session_any_mode, session_any_mode))) {
			s_SessionOperateMode = SessionOperateTypes.QUICK_MATCH;
			search_period = 0;
			last_checkPing = true; // 検索動作専用
			return true;
		} else {
			printf("quick search start failed\n");
		}
		done();
		return false;
	}

	/**
	 * タイトル用ストレージの情報取得
	 */
	function recvTitleStorage() {
		return null;
	}

	//----------------------------------------------------------------------
	// loaading表示制御用
	//----------------------------------------------------------------------

	s_view_nowloading__keep_alive = null;
	s_view_nowloading__exit = null;

	s_view_nowloading_threadObj = null;

	static view_nowloading__TIMER = (60 * 2);

	function view_nowloading_thread_func(_type)
	{
		// クロージャ
		local _swap_view = function (view) : (_type)
		{
			if (::g_menu_nowloading != null) {
				if (view) 
				{
					::g_menu_nowloading.setCoord(0,0);
					::g_menu_nowloading.open(
						NowLoadingTypes.NOW_LOADING + _type, 
						null
						);
				}
				else 
				{
					::g_menu_nowloading.close();
				}
			}
		}

		printf("session : start thread view_nowloading_thread_func()\n");

		s_view_nowloading__keep_alive = false;

		local timer = view_nowloading__TIMER;

		while (!s_view_nowloading__exit) 
		{
			if (s_view_nowloading__keep_alive) 
				timer = view_nowloading__TIMER;

			if (--timer < 0) 
			{
				_swap_view(true);
				timer = 0;
			}
			else 
			{
				_swap_view(false);
			}

			s_view_nowloading__keep_alive = false;
			wait(0);
		}
		printf("session : exit thread view_nowloading_thread_func()\n");

		// 表示OFF
		_swap_view(false);

		s_view_nowloading__keep_alive = null;
		s_view_nowloading__exit = null;

		exit(0);
	}

	function start_view_nowloading(_type=0)
	{
		printf("start view nowloading:%s\n", _type);

		if (s_view_nowloading_threadObj) 
		{
			while (s_view_nowloading_threadObj.status != THREADSTATUS.NONE) 
			{
				s_view_nowloading__exit = true;
				wait(0);
			}
			s_view_nowloading_threadObj = null;
		}
		s_view_nowloading__exit = false;
		s_view_nowloading_threadObj = 
			fork( view_nowloading_thread_func.bindenv(this), _type );
	}

	function stop_view_nowloading()
	{
		printf("stop view nowloading\n");
		s_view_nowloading__exit = true;
	}

	function keep_alive_view_nowloading()
	{
		s_view_nowloading__keep_alive = true;
	}

	// "signal_match_play_start"用
	function _match_play_start_thread_func()
	{
		start_view_nowloading( NowLoadingTypes.NOW_ACCESSING );
		exit(0);
	}

	/**
	 * 通知イベント(汎用)
	 * @notice 通知文字列
	 */
	function onNotify(notice)
	{
		printf("onNotify:%s\n", notice);
		switch (notice)
		{
		case "signal_match_play_start":	{
			// EmuTaskがNetworkModuleを介して通知してくる。
			// EmuTask初期化完了通知(match_play開始)
			// (コールバック内では待ち処理はダメ)
			fork( _match_play_start_thread_func.bindenv(this) );
			break;	}
		case "signal_match_playing":	{
			// EmuTaskがNetworkModuleを介して毎フレーム通知してくる。
			// 受信データが枯渇するとemuが回せなくなり通知が停止する。
			keep_alive_view_nowloading();
			break;	}
		case "signal_match_play_done":	{
			// session_ruleが直接通知してくる。
			// match_play終了
			stop_view_nowloading();
			break;	}
		}
	}

	//----------------------------------------------------------------------
	// セッションの待機中ダイアログ（リザルトダイアログ付き）
	//----------------------------------------------------------------------

	waiting_result = null;

	function waiting_dialog(waiting_msgKey, can_cancel=true)
	{
		waiting_result = 0;
		local result = ::waiting_dialog(
			function(){ waiting_result = wait_check(true); return waiting_result; }.bindenv(this),
			waiting_msgKey, 
			null, 
			can_cancel, 
			function(){ return cancel(); }.bindenv(this),
			false
			);
		printf("result %d waiting_result %d s_SessionOperateMode %d %s\n", result, waiting_result, s_SessionOperateMode, wait_check_dialog_displayed);
		return result && waiting_result == SessionWaitCheckResult.COMPLETED;
	}

	function _get_network_signout_msg_key() {
		local msg = null;
		switch (m_game_mode) {
		case SessionGameMode.RANKING:
			msg = "NoticeMsg__RANKING_NETWORK_SIGN_OUT";
			break;

		case SessionGameMode.MULTIPLAY:
			msg = "NoticeMsg__MULTIPLAY_NETWORK_SIGN_OUT";
			break;
		}
		return msg;
	}

	//----------------------------------------------------------------------
	// セッション処理完了待ちチェック（リザルトダイアログ付き）
	// 戻り値： enum SessionWaitCheckStates
	//----------------------------------------------------------------------
	function wait_check(check_only=false)
	{
		if (System.getSpec() == "nx")
			return SessionWaitCheckResult.OPERATING_OR_NONE;

		if ( m_signout_detected ) {
			// 既にネットワークからサインアウトしてしまった
			if ( m_signout_dialog_ready && !check_only ) {
				m_signout_dialog_ready = false;
				local msg = this._get_network_signout_msg_key();
				if ( msg ) {
					local last_pause = ::g_emu_task.pause;
					::g_emu_task.pause = true;
					::result_dialog( msg, null, 0, false, ::util_get_session_dialog_layerFolder() );
					::g_emu_task.pause = last_pause;
				}
			}
			if ( m_signout_is_fatal ) {
				return SessionWaitCheckResult.SIGNOUT_NETWORK;
			}
		}
		if ( m_input_must_connected && !m_input_must_connected.isConnected() ) {
			// 必須な入力が切断された
			if ( m_input_must_dialog_ready && !check_only ) {
				m_input_must_dialog_ready = false;
				::result_dialog( "NoticeMsg__INPUT_FATAL_BY_DISCONNECTED", null, 0, false, ::util_get_session_dialog_layerFolder(), m_input_must_connected );
				m_input_must_dialog_ready = true;
			}
		}

		local result = SessionWaitCheckResult.OPERATING_OR_NONE;

		if (s_SessionOperateMode == SessionOperateTypes.ENUM_MAX_NUM) {
			return SessionWaitCheckResult.OPERATING_OR_NONE;
		} else {

			switch (s_SessionOperateMode) {
			//----------------------------------------------------------------
			case SessionOperateTypes.QUICK_MATCH: // クイックマッチ
				switch (net.getSearchState()) {
				case 0: // 検索中
					break;
				case 1: // 検索完了
					local count = getRoomCount();
					local joinSuccess = false;
					if (count > 0) {
						// 見つけたルームに参加
						if (joinRoom(0)) {
							joinSuccess = true;
							s_SessionOperateMode = SessionOperateTypes.JOIN_SESSION;
						} else {
							// result = SessionWaitCheckResult.ERROR_DISCONNECT; // ルームに参加時失敗しても、無視してセッション作成へ
						}
					}
					if (!joinSuccess) {
						printf("abort quick search\n");
						// 検索を中断してセッション作成
						net.abortSearch();
						while (net.checkLeave() == null) wait(0);
						if (checkLogin() && net.createSession(get_createCondition(session_any_mode, session_any_mode))) {
							session_timeout = (FRAME_QUICK_HOST_TIMEOUT_BASE + (rand() % FRAME_QUICK_HOST_TIMEOUT_RANGE)); // 同時に検索を始めると問題があるので時間をずらす
							printf("quick create (timeout=%d)\n", session_timeout);
						} else {
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						}
					}
					break;
				default: // 検索してない = セッション募集処理中
					local ret = net.checkStartSession();
					if (ret != null) {
						if (ret < 0) {
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						} else {
							if (net.getMemberCount() > 1) { // XXX ゲーム開始できる条件・2人以上だとなにか考える必要あり
								s_SessionOperateMode = SessionOperateTypes.JOIN_SESSION;
							} else {
								if (session_timeout-- < 0) {
									// セッション作成を中断して検索開始
									printf("quick create timeout, change to quick search\n");
									while (net.checkLeave() == null) wait(0);
									if (!checkLogin() || !net.searchSession(get_searchCondition(session_any_mode, session_any_mode))) {
										result = SessionWaitCheckResult.ERROR_DISCONNECT;
									}
								}
							}
						}
					}
					break;
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.CUSTOM_SEARCH: // カスタム(検索)
				switch (net.getSearchState()) {
				case 0: // 検索中
					break;
				case 1: // 検索完了
					local count = getRoomCount();
					if (count > 0) {
						result = SessionWaitCheckResult.COMPLETED;
					} else {
						if (search_period-- < 0) {
							net.reSearch();
							search_period = FRAME_SEARCH_PERIOD;
						}
					}
					break;
				default:
					result = SessionWaitCheckResult.ERROR_DISCONNECT;
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.CREATE_SESSION: // クリエイトセッション
				{
					local ret = net.checkStartSession();
					if (ret != null) {
						if (ret < 0) {
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						} else {
							if (net.getMemberCount() > 1) { // XXX ゲーム開始できる条件
								s_SessionOperateMode = SessionOperateTypes.JOIN_SESSION;
							}
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.CREATE_IV_SESSION: // クリエイトセッション（招待）
				{
					// セッション開始を待つ
					local ret = net.checkStartSession();
					if (ret != null) {
						printf("invite session waiting:%s\n", ret);
						if (ret < 0) {
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						} else {
							result = SessionWaitCheckResult.COMPLETED;
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.WAIT_IV_RESULT: // 招待リザルト待ち
				{
					local ret = net.checkStartSession();
					if (ret != null) {
						if (ret < 0) {
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						} else {
							if (net.getMemberCount() > 1) { // XXX ゲーム開始できる条件
								s_SessionOperateMode = SessionOperateTypes.JOIN_SESSION;
							}
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.INVITE_MATCH: // 招待(された)マッチ
			//----------------------------------------------------------------
			case SessionOperateTypes.JOIN_SESSION:   // (検索/募集)セッションに接続
				{
					// ゲーム開始を待つ
					local ret = net.checkStartGame();
					local count = net.getMemberCount();
					if (count != m_last_member_count || ret != m_last_result) {
						m_last_member_count = count;
						m_last_result = ret;
						printf("join session waiting: ret=%s memberCount=%s\n", ret, count);
					}
					if (ret != null) {
						if (ret < 0) {
							printf("join session error, ret=%s\n", ret);
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
						} else {
							result = SessionWaitCheckResult.COMPLETED;
						}
					}
					if (net.isInSession() && net.getMemberCount() < 2) {
						// joinする側はセッション参加まで間があるのでセッション加入状態で人数判定する必要がある
						printf("no member and logout\n");
						while (net.checkLeave() == null) wait(0);
						result = SessionWaitCheckResult.ERROR_DISCONNECT; // 回線不良ではない意図的な切断だが、ゲーム開始前なので通信エラー扱い
					}
					if ( result == SessionWaitCheckResult.ERROR_DISCONNECT || result == SessionWaitCheckResult.ERROR_LOGOUT ) {
						if ( m_quick_match && this.quick() ) {
							// quick matchで接続時失敗しても、無視して再検索
							s_SessionOperateMode = SessionOperateTypes.QUICK_MATCH;
							printf("restart quick match, result=%s\n", result);
							result = SessionWaitCheckResult.OPERATING_OR_NONE;
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.KEEP_SESSIONT: // ゲーム状態維持
				{
					local received_signal = this.GetAccumulatedSignalAll(GetSignalAllMode.OR); // 誰かの要求を取得
					if ( !net.isInGame()
						|| (net.getMemberCount() < 2)
						) {
						// セッションがゲーム状態でなくなった
						while (net.checkLeave() == null) wait(0);
						if ( received_signal & SessionRequestSignal.REQUEST_LOGOUT )
							result = SessionWaitCheckResult.ERROR_LOGOUT; // 誰かの切断要求があった場合、意図的な切断終了フローへ
						else
							result = SessionWaitCheckResult.ERROR_DISCONNECT;
					}
					else {
						if ( received_signal & SessionRequestSignal.REQUEST_LOGOUT ) {
							printf("recv logout req\n");
							SetSignal(SessionRequestSignal.REQUEST_LOGOUT); // 誰かの切断要求があれば切断受領応答
						}

						if ( (received_signal & SessionRequestSignal.AUTO_TERMINATED) || this.poll_game_play() ) {
							// スクリプト通知によるセッション自動終了
							printf("session auto terminated by script.\n");
							s_SessionOperateMode = SessionOperateTypes.TERMINATED;
							m_session_end_count = 0;
						}
						else if ( this.isAllPlayerSentSessionEndSignal() ) {
							// 全員が切断要求受領状態
							printf("logout\n");
							while (net.checkLeave() == null) wait(0);
							result = SessionWaitCheckResult.ERROR_LOGOUT; // 回線不良ではない意図的な切断
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.TERMINATED:// 正常終了状態
				if ( !net.isInGame()
					|| (net.getMemberCount() < 2)
					|| (m_session_end_count++ >= FRAME_SESSION_END_WAIT)
					) {
					while (net.checkLeave() == null) wait(0);
					result = SessionWaitCheckResult.ERROR_AUTO_TERMINATED;
				}
				else {
					printf("session end wait %d.\n", m_session_end_count);
					this.SetSignal(SessionRequestSignal.AUTO_TERMINATED);
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.CANCEL:// セッション待避中
				{
					local ret = net.checkLeave();
					if (ret != null) {
						if (ret < 0) {
							result = SessionWaitCheckResult.ERROR_CANCEL;
						} else {
							result = SessionWaitCheckResult.ERROR_CANCEL;
						}
					}
				}
				break;
			//----------------------------------------------------------------
			case SessionOperateTypes.ERROR:// エラー状態
				result = SessionWaitCheckResult.ERROR_DISCONNECT;
				break;
			}
		}

		// エラー時処理
		switch (result) {
		case SessionWaitCheckResult.ERROR_AUTO_TERMINATED:
		case SessionWaitCheckResult.ERROR_LOGOUT:
		case SessionWaitCheckResult.ERROR_DISCONNECT:
		case SessionWaitCheckResult.ERROR_CANCEL:
		case SessionWaitCheckResult.LOGOUT_RESET:
			if (rule) rule.stop();
			//done_voiceChat();
			stop_view_nowloading();
		}

		// メッセージ表示処理
		if (result >= SessionWaitCheckResult.COMPLETED) {
			::g_emu_task.pause = true;
			if (!check_only && !wait_check_dialog_displayed) {
				printf("wait_check msg result %d %s %s\n", result, check_only, wait_check_dialog_displayed);
				// システムメニュー表示中にサインアウトすると切断エラーを表示してしまう場合があるため
				// 閉じた時の最終的な result を使用する
				while( this.isNeedWaitMessageResult(result) )
				{
					// エラーチェックのみのモードで自分を呼び出す
					local wait_result = wait_check(true);
					// 他のエラーになった場合は変更する
					if
					(
						( wait_result >= SessionWaitCheckResult.COMPLETED )
					&&	( wait_result != result )
					)
					{
						printf("result %d -> %d\n", result, wait_result);
						result = wait_result;
					}
					wait(0);
				}

				local msg = getResultMessage(s_SessionOperateMode, result);
				printf("s_SessionOperateMode:%d result:%s message:%s\n", s_SessionOperateMode, result, msg);
				if (msg) {
					local error = result != SessionWaitCheckResult.COMPLETED;
					::result_dialog_msg(msg, error ? 0 : NOTICE_DIALOG_TIMEOUT, false);
					if (error) {
						wait_check_dialog_displayed = true;
					}
				}
			}
		}

		return result;
	}

	function getCurrentErrorMessage() {
		local error = net.getError();
		return ::get_notice_string("NoticeMsg__NET_ERR_DISCONNECT");
	}

	function getCurrentErrorMsgKeyRecvInvite() {
		return "NoticeMsg__NET_ERR_SESSION_JOINING";
	}

	/** 
	 * 結果メッセージを返す
	 * @param mode 動作モード SessionOperateTypes
	 * @param result 結果
	 */
	function getResultMessage(mode, result) {

		// 成功時
		switch (result) {
		case SessionWaitCheckResult.COMPLETED:
			{
				local success = {};
				success[SessionOperateTypes.QUICK_MATCH]    <- "NoticeMsg__NET_SEQ_PARTNER_SEARCHED";	// クイックマッチ
				success[SessionOperateTypes.CUSTOM_SEARCH]  <- "NoticeMsg__NET_SEQ_SESSION_SEARCHED";	// カスタム(検索)
				success[SessionOperateTypes.CREATE_SESSION] <- "NoticeMsg__NET_SEQ_PLAYER_JOINED";		// クリエイトセッション
				success[SessionOperateTypes.WAIT_IV_RESULT] <- "NoticeMsg__NET_SEQ_FRIEND_JOINED";		// 招待リザルト待ち
				success[SessionOperateTypes.INVITE_MATCH]   <- "NoticeMsg__NET_SEQ_INVITE_SEARCHED";	// 招待(された)マッチ
				if (mode in success) {
					return ::get_notice_string(success[mode]);
				}
			}
			break;

		// 相手の意図的な切断時
		case SessionWaitCheckResult.ERROR_LOGOUT:
			if ( m_request_bit & SessionRequestSignal.REQUEST_LOGOUT ) {
				// 自分が切断要求を出していた場合
				return ::get_notice_string("NoticeMsg__NET_SEQ_SESSION_END");
			}

			// 他の切断要求を受領した場合
			return ::get_notice_string("NoticeMsg__NET_SEQ_SESSION_ENDED");

		case SessionWaitCheckResult.ERROR_DISCONNECT:
			if ( m_request_bit & SessionRequestSignal.REQUEST_LOGOUT ) {
				// 自分が切断要求を出していた場合
				return ::get_notice_string("NoticeMsg__NET_SEQ_SESSION_END");
			}

			return getCurrentErrorMessage();

		// セッション自動終了
		case SessionWaitCheckResult.ERROR_AUTO_TERMINATED:
			return ::get_notice_string("NoticeMsg__NET_SEQ_SESSION_END");
		}

		return null;
	}

	/** 
	 * 参加プレイヤー全員が終了信号を送ったか
	 */
	function isAllPlayerSentSessionEndSignal() {
		local receipt_signal = this.GetAccumulatedSignalAll(GetSignalAllMode.AND);  // 全員に受領された要求を取得
		return ( receipt_signal & SessionRequestSignal.REQUEST_LOGOUT ); // 全員が受領状態?
	}

	/** 
	 * プレイ中のセッションを終了待ちする
	 */
	function waitTerminateSession() {
		local logout_frame = 3*60; // XXX このフレームの間セッション終了を送り続けて全員からの応答があれば終了
		for (local no = 0; no < logout_frame; no++) {
			this.RequestLogout();
			if ( this.isAllPlayerSentSessionEndSignal() )
				break;
			wait(0);
		}
	}

	/** 
	 * ネットワークにサインインしているか
	 */
	function isSigniningNetwork() {
		return !m_signout_detected;
	}

	/** 
	 * ユーザアカウントにログインしているか
	 */
	function isLogining() {
		return SystemEtc.IsLogining();
	}

	/** 
	 * ログアウトなどでリセットが必要になったか
	 */
	function reset_check(check_only=false) {
		return ( SessionWaitCheckResult.ACCEPT_INVITE_RESET <= this.wait_check(check_only) );
	}

	/** 
	 * セッション維持でゲームプレイ中に呼ぶ処理
	 * @param  常にタイトルの処理を呼ぶか
	 * @return ゲーム終了か
	 */
	function poll_game_play(_force_exec_title = false) {
		return false;
	}
};


class CommonSession extends CommonSessionBase
{
	constructor(_path) {
		CommonSessionBase.constructor(_path);
	}
}

//----------------------------------------------------------------------
// セッション生成
//----------------------------------------------------------------------

// セッション設定のタイトル依存な部分は、タイトル別に用意したスクリプト
// "title_session.nut"から情報を引っ張ってくる。

// 共通なセッション関連 生成（グローバル）
function init_common_session()
{
	// インスタンス生成
	::g_CommonSession = CommonSessionWithRule(conv_path(CONFIG_SESSION_PATH));
}

// タイトル切り替え時に必要な再初期化
function reinit_common_session()
{
	if ( ::g_CommonSession ) {
		::g_CommonSession.reinit();
	}
}

/**
 * 帰り値が 0:接続して処理開始できる
 * それ以外: なんらかのエラー
 */
function checkStartNetwork(chat_restriction_check = true, rating_check = true)
{
	return ::g_CommonSession != null ? ::g_CommonSession.checkStart(chat_restriction_check, rating_check) : -1;
}

// 互換用
// 戻り値： enum SessionWaitCheckResult
// 		0:処理中or未処理
// 		1:正常終了
// 		2:エラー（切断）
// 		3:キャンセル
// 		4:タイムアウト
// 		5:サインアウト
function session_wait_check(check_only=false)
{
	return ::g_CommonSession != null ? ::g_CommonSession.wait_check(check_only) : SessionWaitCheckResult.ERROR_DISCONNECT;
}

function session_isWaiting()
{
	return ::g_CommonSession != null ? ::g_CommonSession.isWaiting() : false;
}

function session_isInNetworkGame(_session)
{
	return (_session != null) ? _session.isInNetworkGame() : false;
}

function session_isInSessionWaitingGame(_session)
{
  if (System.getSpec() == "nx") return false;

	return ( _session != null) ? (_session.GetMode() < SessionOperateTypes.ENUM_MAX_NUM) : false; // セッション待ちゲー時
}

