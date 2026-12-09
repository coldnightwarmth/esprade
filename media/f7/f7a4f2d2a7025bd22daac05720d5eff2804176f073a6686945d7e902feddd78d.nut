//----------------------------------------------------------------------
// タイトル依存なセッション関連
//----------------------------------------------------------------------


//----------------------------------------------------------------------
// 
// テンプレート
// 
//----------------------------------------------------------------------


// タイトル依存なセッション設定の項目数は
// const.nutで定義されている TITLE_SESSION_SETTING_NUM_MAX より
// 多くてはいけない。


class TitleSession extends SessionBase {

  // このスクリプトのリビジョン
  static revision = "$Rev: 189 $";


  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_path) {
    ::SessionBase.constructor(_path);
  }

  // ----------------------------------
  // 「タイトル依存な設定」のバージョンを返す
  // ----------------------------------
  function get_version() {
    local ret = 0;
    // ex.
    // 		static revision = "$Rev: 189 $";
    ret = revision.slice(6, revision.len()-2).tointeger();

    return ret;
  }

  // ----------------------------------
  // 最大Play人数を返す
  // ----------------------------------
  function get_player_num() {
    local ret = ::get_current_title_prof().player_num;

    return ret;
  }

  // ----------------------------------
  // use_emu_keyを返す
  // ----------------------------------
  function get_use_emu_key() {
    local ret = 0;
    local controller = ::get_current_title_prof().controller;
    if ( "use_emu_key" in controller ) {
      ret = controller["use_emu_key"];
    }

    return ret;
  }

  // ----------------------------------
  // emu_key_filter(通信プレイ時用)を返す
  // ----------------------------------
  function get_emu_key_filter() {
    local ret = 0;
    local controller = ::get_current_title_prof().controller;
    if ( "emu_key_filter" in controller 
         && "on_network" in controller["emu_key_filter"] ) {
      ret = controller["emu_key_filter"]["on_network"];
    }

    return ret;
  }

  // ----------------------------------
  // このタイトルのdev_idを返す
  // ----------------------------------
  function get_dev_id() {
    local ret = get_title_dev_id( ::get_current_title_prof().title.dev_name );

    return ret;
  }

  // ----------------------------------
  // play_typeを返す
  // 戻り値 : 対戦:"vs", 協力:"coop", 交互:"alt", のいずれか
  // ----------------------------------
  function get_play_type() {
    local ret = null;
		
    local unknown = false;
    if (!("play_type" in param) || !param.play_type.len()) 
      unknown = true;
		
    if (unknown) {
      // 設定依存につき、各subitem_indexから割り出す必要がある。
			
      ret = "vs";	// （暫定）
    }
    else {
      ret = param.play_type;
    }
		
    return ret;
  }

  // ----------------------------------
  // 指定されたタイトル依存な設定値でゲームPlayするための準備を行う
  // indexList : subitem_indexList互換。
  //             各設定がなんらかの方法でANY指定以外に決定されたものが
  //             自分用の設定として渡される。
  // 戻り値 : リセット済みならtrue
  // ----------------------------------
  function prepare_game_play(settingList, regionTag) {
    local resetted = false;
    local res = false;

    local sdiKey = regionTag;
		
    // StateDataイメージのファイル名
    local image_path = null;
    if ("sdi_list" in param) {
      if (sdiKey in param.sdi_list) {
        // 
        local i = param.sdi_list[sdiKey].len();
				
        if (settingList && ("table" == typeof(settingList)) 
            //				 && ("Difficulty" in settingList)
            ) {
          // StateDataイメージ リスト
          // 列挙ルール： index = 0;
					
          i = 0;
          //					i = i + settingList["Difficulty"] - 1;
        }
				
        if (i >= 0 && i < param.sdi_list[sdiKey].len()) 
          image_path = param.sdi_list[sdiKey][i];
        else 
          printf("TitleSession.prepare_game_play() : invalid sdi_index ... %d (%d)\n", i, param.sdi_list[sdiKey].len());
      }
    }
		
    // StateDataイメージがあるなら
    if (image_path) {
      // StateDataイメージを読み込んでEmuに反映する
      res = setup_emulator_statedata(image_path);
      if (res) 
        resetted = true;
    }
		
    // StateDataイメージの反映に失敗したか、
    // そもそもStateDataイメージが無い場合、
    // 必要ならemulatorを再初期化する
    if (resetted == false) {
      // emulator 再初期化 リクエスト
      request_re_init_emulator(regionTag);
      // emulator 再初期化
      res = re_init_emulator();
      if (res) 
        resetted = true;
    }
		
    // 対戦ゲーの１セットの終了監視の準備をしたり
		
    // 
		
    return resetted;
  }

  // マルチプレイ中毎フレーム呼ばれる処理(ステートとして残らないことに注意)
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  // 返り値 bool マルチプレイ終了か
  function poll_game_play(_emu_task, _systemdata) { return false; }

  // マルチプレイ終了時に呼ばれる処理
  // @param EmuTaskWrapper _emu_task
  // @param SystemData     _systemdata
  function done(_emu_task, _systemdata) {}

};


