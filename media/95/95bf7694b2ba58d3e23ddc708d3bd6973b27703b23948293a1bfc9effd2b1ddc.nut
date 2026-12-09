//----------------------------------------------------------------------
// モーションデータのopen/close/changeをシーケンス処理で行うbaseクラス
// （）
//----------------------------------------------------------------------

enum PFTypes {
  FADE_OUT,
  RELEASE,
  NEW_INDEX,
  INITIALIZE,
  SYNC_WAIT,
  FADE_IN,
  RESET_CAMERA,
  CREATE_BACKUP,
  DELETE_BACKUP,
};

class MotionProcessBase extends MenuFrameBase {
  motion = null;
  layer_priority = null;
  layer_split_threshold_x = null;
  layer_split_threshold_y = null;
  m_layerFolder = null;

  m_layer_back  = null;
  m_rsc_back    = null;
  m_motion_back = null;

  process_types = null;
  process_funcs = null;
  process_args  = null;
  process_cancel = null;
  step = null;

  optimize_process = null;

  index_new = null;
  motion_init__datafile  = null;
  motion_in__chara_name  = null;
  motion_in__motion_name = null;
  motion_in__move_x      = null;
  motion_in__move_y      = null;
  motion_out__move_x     = null;
  motion_out__move_y     = null;
  motion_zoom_x          = null;
  motion_zoom_y          = null;
  end_x = null;
  end_y = null;

  test_count = null;

  // 派生クラスで初期化
  anime_fade_time = null;

  enable_layer_camera = null;

  // ----------------------------------
  // コンストラクタ
  // ----------------------------------
  constructor(_index = 0, _layerFolder = null) {
    m_layerFolder = _layerFolder;
    if (layer_priority == null) 
      layer_priority = 0;

    if (layer_split_threshold_x == null || layer_split_threshold_y == null) {
      layer_split_threshold_x = 0;
      layer_split_threshold_y = 0;
    }

    enable_layer_camera = false;

    ::MenuFrameBase.constructor(_layerFolder);

    m_layer_back  = null;
    m_rsc_back    = null;
    m_motion_back = null;

    index     = _index;
    index_new = _index;

    optimize_process = false;

    if (anime_fade_time == null) 
      anime_fade_time = 30;

    motion_zoom_x = 1.0;
    motion_zoom_y = 1.0;

    this._clear_process();
  }

  //------------------------------
  // レイヤを作成
  // override
  //------------------------------
  function _create_layer(_menu_layerFolder=null) {
    if (layer)
      layer = null;

    if (enable_layer_camera == false) {
      m_layerFolder = _menu_layerFolder;
      ::MenuFrameBase._create_layer(_menu_layerFolder);
    }
    else {
      // (::MenuFrameBase._create_layer()の差し替え)
			
      // レイヤを作成
      layer = LayerEx();	// (座標アニメ付き 拡張レイヤー)
      layer_scale = set_layer_scale(layer);	// （将来的には廃止）
      layer.exZoom = layer_scale;
      layer.smoothing = true; // レイヤスムージング
    }

    layer.priority = layer_priority;

    if (layer_split_threshold_x && layer_split_threshold_y) 
      layer.setMotionLayerSplitThreshold(
                                         layer_split_threshold_x, 
                                         layer_split_threshold_y
                                         );

    layer.visible = false;
  }

  //------------------------------
  // プロセスのクリア（内部関数）
  //------------------------------
  function _clear_process() {
    process_types = null;
    process_funcs = null;
    process_args  = null;
    process_cancel = false;
    optimize_process = false;
    step = 0;
  }

  //------------------------------
  // プロセスの登録（内部関数）
  //------------------------------
  function _append_process(type, func, array_args) {
    if (process_types == null) 
      process_types = [];
    if (process_funcs == null) 
      process_funcs = [];
    if (process_args  == null) 
      process_args  = [];

    process_types.append( type );
    process_funcs.append( func );
    process_args.append( array_args );
  }

  //------------------------------
  // 次のプロセスへ（内部関数）
  //------------------------------
  function _next_process() {
    local count = 0;
    local jump_index = 0;

    if (optimize_process) {
      // 残り登録processを最適化
      local i=0;
      local last_same = 0;
      for ( ; i<process_types.len(); i++) {
        if (process_types[i] == process_types[0]) {
          last_same = i;
        }
      }
      if (last_same) {
        jump_index = last_same;
        local jump_next;
        local dir = 0;
        switch (process_types[0]) {
        case PFTypes.FADE_OUT:
          jump_next = PFTypes.RELEASE;
          dir = 1;
          break;
        case PFTypes.RELEASE:
          jump_next = PFTypes.NEW_INDEX;
          dir = 1;
          break;
        case PFTypes.INITIALIZE:
          jump_next = PFTypes.RELEASE;
          dir = -1;
          break;
        case PFTypes.SYNC_WAIT:
          jump_next = PFTypes.RELEASE;
          dir = -1;
          break;
        case PFTypes.FADE_IN:
          jump_next = PFTypes.RELEASE;
          dir = -1;
          break;
        }
        if (dir > 0) {
          for ( ; jump_index < process_types.len(); jump_index++) {
            if (process_types[jump_index] == jump_next) {
              break;
            }
          }
          if ( !(jump_index < process_types.len()) ) {
            dir = 0;
            jump_index = 0;
          }
        }
        else if (dir < 0) {
          for ( ; jump_index >= 0; jump_index--) {
            if (process_types[jump_index] == jump_next) {
              break;
            }
          }
          if ( !(jump_index >= 0) ){
            dir = 0;
            jump_index = 0;
          }
        }
        if (0 != dir) {
          count = jump_index-1;
          print(format("optimize process ... jump_index : %d   type : %d -> %d", jump_index, process_types[0], process_types[jump_index]));
        }
      }
    }

    // 削除（通常処理分も含む）
    for ( ; count >= 0; count--) {
      process_types.remove(0);
      process_funcs.remove(0);
      process_args.remove(0);
    }
    step = 0;

    if (process_funcs.len() == 0) {
      this._clear_process();
    }

    if (jump_index) 
      print(format("  ... next process type : %d\n", process_types[0]));
  }

  //------------------------------
  // プロセス実行
  //------------------------------
  function on_process() {
    if (!process_funcs)
      return;
		
    process_funcs[0].acall(process_args[0]);
  }

  //------------------------------
  // プロセス完了？
  //------------------------------
  function is_process() {
    return (process_funcs != null);
  }

  //------------------------------
  // プロセスをキャンセルする
  //------------------------------
  function cancel_process() {
    if (!this.is_process())
      return;

    process_cancel = true;
  }

  //------------------------------
  // 拡大率指定
  //------------------------------
  function set_motion_zoom(_zoom_x, _zoom_y) {
    motion_zoom_x = _zoom_x;
    motion_zoom_y = _zoom_y;
    if (motion) {
      motion.setZoom(motion_zoom_x, motion_zoom_y);
    }
  }

  function setScale(_zoom_x, _zoom_y) {
    this.set_motion_zoom(_zoom_x, _zoom_y);
  }

  function setOffset(_x, _y) {
    layer.setOffset(_x, _y);
  }

  function setSmoothing(_state) {
    layer.setSmoothing(_state);
  }

  function getSmoothing() {
    return layer.getSmoothing();
  }

  //------------------------------
  // （内部関数）
  //------------------------------
  function _check_skip() {
    return process_cancel;
  }

  //------------------------------
  // 同期待ち（内部関数）
  //------------------------------
  function _func__sync_wait() {
    // 必要なら派生クラスで実装してね

    this._next_process(); // 次のプロセスへ
  }

  //------------------------------
  // indexを新しいのに差し替え（内部関数）
  //------------------------------
  function _func__set_new_index(_index_new) {
    index = _index_new;

    this._next_process(); // 次のプロセスへ
  }

  //------------------------------
  // 初期化（内部関数）
  //------------------------------
  function _func__motion_init(_datafile) {
    //    printf("instance=%s motion_init step=%d datafile=%s\n", this, step, motion_init__datafile);
    switch (step) {
    case 0:
      // 必要なリソースをロード
      rsc = Resource();
      rsc.load( _datafile );
      if (layer == null) {
        this._create_layer( m_layerFolder );
      }
      step ++;
      break;

    case 1:
      // ロード待ち
      if (!rsc.loading)
        step ++;
      break;

    case 2:
      // レイヤにモーションリソースを登録
      local motion_psb = rsc.find(_datafile);
      if (null == motion_psb) {
        printf("Can't open file %s.\n", _datafile);
      }
      else {
        layer.registerMotionResource(motion_psb);

        // モーションを生成
        motion = Motion(layer);
        motion.visible = false;
        this.set_motion_zoom(motion_zoom_x, motion_zoom_y);
        this._next_process(); // 次のプロセスへ
      }
      break;
    }
  }

  //------------------------------
  // 解放（内部関数）
  //------------------------------
  function _func__motion_release() {
    //    printf("instance=%s motion_release next_datafile=%s\n", this, motion_init__datafile);
    motion = null; // モーション削除
    layer  = null; // レイヤの削除
    rsc    = null; // リソース削除

    this._next_process(); // 次のプロセスへ
  }

  //------------------------------
  // motion：イン（内部関数）
  //------------------------------
  function _func__motion_in(_chara_name, _motion_name, _move_x, _move_y, _fade_time) {
    //    printf("instance=%s motion_in step=%d\n", this, step);
    switch (step) {
    case 0:
      layer.visible = true;
      motion.visible = true;
      motion.chara = _chara_name;
      motion.play(_motion_name, 0);
      motion.opacity = 0;
      end_x = motion.left;
      end_y = motion.top;
      if (_move_x || _move_y) {
        motion.left += _move_x;
        motion.top  += _move_y;
      }
      // step ++;
      step += 2; // XXX 謎のハングの原因特定のためstopをやめてみる
      break;

    case 1:
      // フェードインでmotionの先頭が見えないのを防ぐ
      motion.stop();
      step ++;
      break;

    case 2:
      // フェードイン開始
      if (_fade_time > 0) {
        motion.animateOpacity(255, _fade_time, 0);
        if (_move_x || _move_y) 
          motion.animateCoord(end_x, end_y, _fade_time, 0);
        step ++;
      }
      else {
        step += 2;
      }
      break;

    case 3:
      // フェードイン待ち
      if ( !motion.animating || this._check_skip() ) {
        step ++;
      }
      break;

    case 4:
      motion.stopAnime();
      motion.opacity = 255;
      motion.setCoord(end_x, end_y);
      // motion.play(motion_in__motion_name, MOTION.FORCE); // XXX 謎のハングの原因特定のためstopをやめてみる
      this._next_process(); // 次のプロセスへ
      break;
    }
  }

  //------------------------------
  // motion：アウト（内部関数）
  //------------------------------
  function _func__motion_out(_move_x, _move_y) {
    //    printf("instance=%s motion_out step=%d skip=%s\n", this, step, this._check_skip());
    switch (step) {
    case 0:
      // フェードアウト開始
      motion.animateOpacity(0, anime_fade_time, 0);
      end_x = motion.left + _move_x;
      end_y = motion.top  + _move_y;
      if (_move_x || _move_y) 
        motion.animateCoord(end_x, end_y, anime_fade_time, 0);
      step ++;
      break;

    case 1:
      // フェードアウト待ち
      if ( !motion.animating || this._check_skip() ) {
        step ++;
      }
      break;

    case 2:
      motion.visible = false;
      layer.visible = false;
      if (motion.playing) 
        motion.stop();

      this._next_process(); // 次のプロセスへ
      break;
    }
  }

  // motion：バックアップを作成して後ろにおき、移動モードなら移動しつつフェードアウト
  function _func__create_backup(_move_x, _move_y) {
    m_rsc_back    = rsc;
    m_layer_back  = layer;
    m_motion_back = motion;
    m_layer_back.priority = layer.priority - 1;
    if (_move_x || _move_y) {
      motion.animateOpacity(0, anime_fade_time, 0); // フェードアウト開始
      motion.animateCoord(motion.left + _move_x, motion.top  + _move_y, anime_fade_time, 0);
    }
    this._next_process(); // 次のプロセスへ
  }

  function _func__delete_backup() {
    m_motion_back = null;
    m_layer_back  = null;
    if (m_rsc_back) {
      m_rsc_back.unload();
      m_rsc_back = null;
    }
    this._next_process(); // 次のプロセスへ
  }

  //------------------------------
  // layer：カメラリセット（内部関数）
  //------------------------------
  function _func__layer_camera_reset() {
    switch (step) {
    case 0:
      // アニメ開始
      if (enable_layer_camera) {
        layer.animateZoom(layer_scale * 1.0, anime_fade_time, 0);
        layer.animateCoord(0.0, 0.0, anime_fade_time, 0);
      }
      step ++;
      break;

    case 1:
      // layerアニメ完了待ち
      if ( !(enable_layer_camera && layer.animating) || this._check_skip() )  {
        step ++;
      }
      break;

    case 2:
      this._next_process(); // 次のプロセスへ
      break;
    }
  }

  // ----------------------------------
  // 初期化時のmotiondataファイル名を設定（内部関数）
  // ----------------------------------
  function _set_motion_init__datafile(_index) {
    // motiondataファイル名
    local new_datafile = this.get_motion_datafile(_index);
    local is_changed = motion_init__datafile != new_datafile;
    motion_init__datafile = new_datafile;
    return is_changed;
  }

  // ----------------------------------
  // motionイン時のmotionキャラ名を設定（内部関数）
  // ----------------------------------
  function _set_motion_in__chara_name(_index) {
    // motionキャラ名
    motion_in__chara_name = this.get_motion_chara_name(_index);
  }

  // ----------------------------------
  // motionイン時のmotion名を設定（内部関数）
  // ----------------------------------
  function _set_motion_in__motion_name(_index) {
    // motion名
    motion_in__motion_name = this.get_motion_motion_name(_index);
  }

  // ----------------------------------
  // change時のイン/アウト移動量を設定（内部関数）
  // （open/close時は移動なし）
  // ----------------------------------
  function _set_change_motion_in_out__move_xy(adding, _index_new) {
    motion_out__move_x = 0;
    motion_in__move_x  = 0;
    motion_out__move_y = 0;
    motion_in__move_y  = 0;
  }

  function get_motion_datafile(_index) {
    return this._get_item(_index).datafile;
  }
  function get_motion_chara_name(_index) {
    return this._get_item(_index).chara;
  }
  function get_motion_motion_name(_index) {
    return this._get_item(_index).motion;
  }


  //------------------------------
  // 初期化シーケンス開始
  //------------------------------
  function init_seq(_index = 0) {
    if ( this.is_process() )
      return false;

    this._set_motion_init__datafile(_index);
    if (motion) {
      // 解放シーケンスを先頭に挿入
      local res = this.release_seq();
      if (!res) 
        return false;
    }

    // indexを新しいのに差し替え
    index_new = _index;
    this._append_process(PFTypes.NEW_INDEX, _func__set_new_index, 
                         [this, index_new] 
                         );
    
    // 初期化
    this._append_process(PFTypes.INITIALIZE, _func__motion_init, 
                         [this, motion_init__datafile] 
                         );
    
    // 同期待ち
    this._append_process(PFTypes.SYNC_WAIT, _func__sync_wait, 
                         [this] 
                         );

    return true;
  }

  //------------------------------
  // 開くシーケンス開始
  //------------------------------
  function open_seq(_in_frame = null) {
    if ( this.is_process() || (motion && motion.visible) )
      return false;

    if (null == _in_frame)
      _in_frame = anime_fade_time;

    this._set_motion_in__chara_name(index);
    this._set_motion_in__motion_name(index);

    if (!motion) {
      // 初期化シーケンスを先頭に挿入
      if ( !this.init_seq(index) ) 
        return false;
    }

    // motion：イン
    motion_in__move_x  = 0;
    motion_in__move_y  = 0;
    this._append_process(PFTypes.FADE_IN, _func__motion_in, 
                         [this, motion_in__chara_name, motion_in__motion_name, motion_in__move_x, motion_in__move_y, _in_frame] 
                         );
    
    return true;
  }

  //------------------------------
  // 閉じるシーケンス開始
  //------------------------------
  function close_seq(b_release = false) { 
    if ( this.is_process() || !motion) 
      return false;

    if (enable_layer_camera) {
      // layer：カメラリセット
      this._append_process(PFTypes.RESET_CAMERA, _func__layer_camera_reset, 
                           [this] 
                           );
    }

    if (motion.visible) {
      // motion：アウト
      motion_out__move_x = 0;
      motion_out__move_y = 0;
      this._append_process(PFTypes.FADE_OUT, _func__motion_out, 
                           [this, motion_out__move_x, motion_out__move_y] 
                           );
    }

    if (b_release) {
      // 解放
      this._append_process(PFTypes.RELEASE, _func__motion_release, 
                           [this] 
                           );
    }

    return true;
  }

  //------------------------------
  // 解放シーケンス開始
  //------------------------------
  function release_seq() {
    if ( this.is_process() || !motion ) 
      return false;

    if (motion.visible) {
      // 閉じるシーケンスを先頭に挿入
      if ( !this.close_seq() ) 
        return false;
    }

    // 解放
    this._append_process(PFTypes.RELEASE, _func__motion_release, 
                         [this] 
                         );

    return true;
  }

  //------------------------------
  // カメラリセットシーケンス開始
  //------------------------------
  function camera_reset_seq() {
    if ( this.is_process() )
      return false;

    if (!layer)
      return false;

    if (enable_layer_camera) {
      // layer：カメラリセット
      this._append_process(PFTypes.RESET_CAMERA, _func__layer_camera_reset, 
                           [this] 
                           );
    }

    return true;
  }

  //------------------------------
  // 切り替えシーケンス開始
  //------------------------------
  function change_seq(_adding, _in_frame = null, _force_change = false) {
    if (null == _in_frame)
      _in_frame = anime_fade_time;

    if ( !optimize_process && this.is_process() )
      return false;

    if (0 == _adding && !_force_change)
      return false;

    local _index_new;
    local num = layout.len();
    if (_adding >= 0)
      _index_new = (index_new + (                 _adding)) % num;
    else 
      _index_new = (index_new + ((-_adding*num) + _adding)) % num;

    // 切り替え先が同じ？
    if (_index_new == index_new && !_force_change) {
      // カメラリセットシーケンス
      return this.camera_reset_seq();
    }

    local file_changed = this._set_motion_init__datafile(_index_new);
    // printf("instance=%s index_new:%s -> _index_new:%s num=%s changed=%s\n", this, index_new, _index_new, num, file_changed);
    this._set_motion_in__chara_name(_index_new);
    this._set_motion_in__motion_name(_index_new);
    this._set_change_motion_in_out__move_xy(_adding, _index_new);

    // layer：カメラリセット
    if (optimize_process || enable_layer_camera) {
      this._append_process(PFTypes.RESET_CAMERA, _func__layer_camera_reset, 
                           [this] );
    }

    if (file_changed) {
      // motion：バックアップを作成して後ろにおき、移動モードなら移動しつつフェードアウト
      if (optimize_process || motion) {
        this._append_process(PFTypes.CREATE_BACKUP, _func__create_backup,
                             [this, motion_out__move_x, motion_out__move_y] );
      }

      // 解放
      if (optimize_process || motion) {
        this._append_process(PFTypes.RELEASE, _func__motion_release, 
                             [this] 
                             );
      }
    }

    // indexを新しいのに差し替え
    index_new = _index_new;
    this._append_process(PFTypes.NEW_INDEX, _func__set_new_index, 
                         [this, index_new] 
                         );

    if (file_changed) {
      // 初期化
      this._append_process(PFTypes.INITIALIZE, _func__motion_init, 
                           [this, motion_init__datafile] 
                           );
    }

    // 同期待ち
    this._append_process(PFTypes.SYNC_WAIT, _func__sync_wait, 
                         [this] 
                         );

    if (file_changed) {
      // motion：イン
      this._append_process(PFTypes.FADE_IN, _func__motion_in, 
                           [this, motion_in__chara_name, motion_in__motion_name, motion_in__move_x, motion_in__move_y, _in_frame] 
                           );

      // バックアップを削除
      if (optimize_process || m_motion_back) {
        this._append_process(PFTypes.DELETE_BACKUP, _func__delete_backup,
                             [this] );
      }
    }

    return true;
  }

};
