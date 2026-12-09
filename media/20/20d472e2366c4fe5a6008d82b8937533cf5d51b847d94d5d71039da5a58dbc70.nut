//----------------------------------------------------------------------
// サウンドギャラリー
//----------------------------------------------------------------------
function mode_sound_gallery()
{
  local menu = SoundGallery(::g_CommonSession);
  return menu.exec();
}

class SoundGallery extends SoundGalleryBase {
  m_volume_bgm = null;
  m_volume_se = null;
  m_gamemode = null;

  c_bgm_num_table = [15,15,20];
  c_bgm_table = [8,0,1,2,9,3,4,6,5,7,11,10   ,2048,2049,2050 ,0,0,0,0,0 ];      // アケ&ステレオ
  c_bgm_table_sweep = [8,0,1,2,9,3,4,6,5,519,11,10   ,529,530,531, 524,525,526,527,528 ]; // sweep
  c_bgm_table_motion = [8,0,1,2,9,3,4,6,5,7,11,10   ,12,13,14 ,15,16,17,18,19 ];

  constructor(_session) {
    SoundGalleryBase.constructor(_session);

    m_se_num = 46 + 30;
  }

  function mainloop_begin_sub_before_reset() {
//エミュをSOUND_MODEに切り替える仕組み
//メニューの要素再設定
    m_param["PlaySE"].subitem.form[1] = m_se_num-1;
    _exec_BGMSet();

    m_volume_bgm = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeBGM");
    m_volume_se = ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("VolumeSE");

    ::g_emu_task.setAttribute("x-alice", 0);//Ψセットを強制０にして、新ボイスを鳴らさないようにします
    ::g_emu_task.setAttribute("x-detailalice", 0);//Ψセットを強制０にして、新ボイスを鳴らさないようにします

    ::g_emu_task.setAttribute("x_sound_test", 1);
  }

//リセット要求直後に呼ばれる関数
  function mainloop_begin_sub_before_reset2() {
    ::g_emu_task.setAttribute("s-bgm_vol", 0);
    ::g_emu_task.setAttribute("s-se_vol" , 0);

//    ::g_emu_task.runSpeed = 4;
    ::g_emu_task.runSpeed = 16;//2 1

    ::g_emu_task.setAttribute("x-overdrive", 0);
  }

  function mainloop_begin_sub_after_reset() {
//READY FALSEのままだと待つ
    while(!g_emu_task.getRamValue(32,EXRAM_SOUNDGALLERY_READY)) {
      printf("EXRAM_SOUNDGALLERY_READY wait\n");
      ::util_update_button_motion( m_menu_frame.m_motion );
      wait(0);
    }

    ::g_emu_task.setAttribute("s-bgm_vol", m_volume_bgm);
    ::g_emu_task.setAttribute("s-se_vol", m_volume_se);
  }

  function mainloop_end_sub_before_reset() {
//必要ないかもしれないが元に戻します
    ::g_emu_task.setAttribute("s-bgm_vol", m_volume_bgm);
    ::g_emu_task.setAttribute("s-se_vol", m_volume_se);

    ::g_emu_task.setAttribute("x_sound_test", 0);

    ::g_emu_task.setAttribute("x-overdrive", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("OverDrive"));

    ::g_emu_task.setAttribute("x-alice", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("Alice"));
    ::g_emu_task.setAttribute("x-detailalice", ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).get_index("DetailAlice"));
  }

  function _exec_BGMSet_sub(index) {
    m_bgmMode = index;

    m_param["BGMSet"].subitem.form = ["arrange","Original","soundtrack"];
    m_param["PlayBGM"].subitem.form[1] = c_bgm_num_table[m_bgmMode] - 1;

    if (index < 2) {
      if (m_param["PlayBGM"].subitem.index >= 15) {
        m_param["PlayBGM"].subitem.index = 14;
        m_menu_frame.reset();//index変更による移動範囲の再設定
      }
    }
  }

  function _motion_BGMSet(_value) {
    m_menu_frame.m_motion.setVariable(m_param["BGMSet"].motion_variable,m_offset_bgmmode + _value);

    local _motion = m_menu_frame.m_motion.getLayerMotion("game_mode_state");
    if (_motion) {
      local _itemnum = m_param["BGMSet"].subitem.form.len();
      _motion.setVariable("sankaku",(_value == 0) ? 1 : ((_value == _itemnum - 1) ? 6 : 2) );
    }
  }

  function _get_BGMSet() {
    local _bgmset = m_menu_frame.get_subitem_index("BGMSet");
    return _bgmset;
  }

  function _play_bgm_sub(index) {
    ::g_emu_task.setAttribute("s-bgm_vol", m_volume_bgm);

//フェードアウトパラメータリセットのために一度停止して再生
    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_STOP_STATUS,EXRAM_EVENT_STATUS_FIRE);
    wait();

    if (index < 2) {
      g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_NUMBER,c_bgm_table[index]);
    } else {
      g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_NUMBER,c_bgm_table_sweep[index]);
    }

    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_PLAY_STATUS,EXRAM_EVENT_STATUS_FIRE);
  }

  function _motion_PlayBGM_sub_get_data() {
    local _ret = {var = 0,sankaku = 0};
    local _bgmset = _get_BGMSet();
    local _index = m_menu_frame.get_subitem_index("PlayBGM");

    local _offset_table = [1,20,60];

    _ret.var = c_bgm_table_motion[_index] + _offset_table[_bgmset] ;
    if (_index == 0) {
      _ret.sankaku = 1;
    } else if ( _index == c_bgm_num_table[m_bgmMode] - 1) {
      _ret.sankaku = 3;
    } else {
      _ret.sankaku = 2;
    }
    return _ret;
  }

  function _exec_PlaySE_sub(index) {
//TESTMODE に入っているので鳴らすことができる
//0x0c - 0x39  0x57 //12  57
//なりっぱなしのSEがあるので、いったん停止

//新録ボイス５４(リクエスト65 0x41)はおちる

    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_STOP_STATUS,EXRAM_EVENT_STATUS_FIRE);
    wait(2);

    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_NUMBER,index + 0x0c);
    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_PLAY_STATUS,EXRAM_EVENT_STATUS_FIRE);

    ::util_update_button_motion( m_menu_frame.m_motion );

    wait(5);
  }

  function _fade_bgm_sub() {
    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_FADEOUT_STATUS,EXRAM_EVENT_STATUS_FIRE);
  }

  function _sound_stop_sub() {
    ::g_emu_task.pause = false;
    g_emu_task.setRamValue(32,EXRAM_SOUND_TEST_STOP_STATUS,EXRAM_EVENT_STATUS_FIRE);
    wait(0);
  }

  function mainloop_action_sub() {
    ::util_update_button_motion( m_menu_frame.m_motion );

    if (!(m_bgmPlay == true && m_bgmPause == false)) return;

    local _bgmset = _get_BGMSet();
    local _table = [
      [0,0,0,0,387, 0,0,0,0, 0, 0, 0   , 0, 0, 0 ,0,0,0,0,0],
      [0,0,0,0,387, 0,0,0,0, 0, 0, 0   , 0, 0, 0 ,0,0,0,0,0],
      [0,0,0,0,387, 0,0,0,0, 0, 0, 0   , 0, 0, 0 ,0,0,0,0,0],
    ];
    local _limit_time = _table[_bgmset][m_bgmIndex];

    m_play_time++;
//    if (_limit_time > 0) printf("m_play_time = %d\n",m_play_time);
    if (_limit_time > 0 && m_play_time >= _limit_time) _stop_PlayBGM();
  }

  function _on_move_cursor_sub() {
    ::g_emu_task.pause = true;

//説明文の更新
    m_menu_frame.m_motion.setVariable("button_caption", (m_menu_frame.index == 3) ? 1 : 0);
  }
};

/*
//ループではないBGMを強制的に止めておきます

用の情報、以下に共有いたします

Kudo 14:28
サウンドギャラリー向け時間計測:
ステージクリア曲の再生時間は、頭から後ろまでを切り詰めると
6.45sec
になりました。
(一応サンプル数で言うと 309600 でした。)
計測に使用した実データはこちらに置いておきます。
https://member.mtwo.co.jp/m2folder/kudo_temp/esprade/時間計測/
*/
