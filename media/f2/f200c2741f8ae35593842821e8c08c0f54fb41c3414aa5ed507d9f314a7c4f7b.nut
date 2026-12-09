//----------------------------------------------------------------------
// サウンドギャラリー
//----------------------------------------------------------------------

const FRAME_FADE_VOLUME_TO_PAUSE_HALF = 5;
const FRAME_FADE_VOLUME_TO_PAUSE = 10;

function mode_sound_gallery()
{
  local menu = SoundGallery(::g_CommonSession);
  return menu.exec();
}

// --

class SoundGalleryBase extends MenuSettingBase {
  m_use_motion = true;

  m_bgmMode_backup = null;
  m_bgmMode = null;

  m_bgmIndex = null;
  m_bgmPlay = null;
  m_bgmPause = null;
  m_play_time = null;

  m_offset_bgmmode = null;

  m_se_num = null;

  constructor(_session) {
    MenuSettingBase.constructor(_session, null);

    m_bgmMode_backup = 0;
    m_bgmMode = 0;
    m_play_time = 0;

    m_offset_bgmmode = 0;

    m_se_num = 80;
  }

  function init() {
    m_itemKey = ::getItemKey("mode_sound_gallery");

    this.init_param(m_itemKey, "config/mode_sound_gallery.psb");
    this._init_menu();

    if (m_use_motion)
    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut

    m_bgmIndex = -1;
    m_bgmPlay = false;
    m_bgmPause = false;

//決定音を鳴らさないようにします
    m_menu_frame.m_is_play_menu_sound_decide = false;

//ステートセーブ
    ::g_emu_task.CaptureStateDataStruct(g_state_struct_sound_gallery);
  }
  function _init_menu() {
    this._init_subitem_index();
  }
  function _init_subitem_index() {
    m_param["BGMSet"].subitem.index = 0;//m_bgmMode - m_offset_bgmmode;
    m_bgmMode_backup = m_bgmMode;
  }

  function mainloop_begin() {
    this.open();

//SOUND_SETでだけUI操作音あり
    ::g_menu_sound.sound_ui_pause(m_menu_frame.index == 1 ? false : true);

    _motion_BGMSet(m_param["BGMSet"].subitem.index);
    _motion_PlayBGM();
    _motion_PlaySE(1);

//リセット前にサウンドテストへ入る処理
    mainloop_begin_sub_before_reset();
    ::reset_emulator("hot_reset");
    ::g_emu_task.nullInput = true;

    ::g_emu_task.visible = false;
//エミュの描画抑制？
    ::g_emu_task.emuDraw = false;
    ::g_emu_task.runSpeed = 3;
    ::g_emu_task.pause = false;

    local _title_prof = ::get_current_title_prof();
    if ("sound_gallery_reset_use2" in _title_prof && _title_prof.sound_gallery_reset_use2) {
      mainloop_begin_sub_before_reset2();
    } else {
//高速にテストモードへ入っておきます
      wait(35);
    }

//resetで解除されているので、ここで再設定
    ::g_emu_task.setAttribute("x-bgm", m_bgmMode);

    mainloop_begin_sub_after_reset();

    ::g_emu_task.runSpeed = 0;

    _sound_stop_sub();
    ::g_emu_task.pause = true;
  }

  function mainloop_end() {
//これが正解っぽい
    _sound_stop_sub();
    wait(0);

    ::g_menu_sound.sound_ui_pause(false);
    ::g_emu_task.pause = true;

    wait(0);

    this.close();
    setItemKey("mode_sound_gallery", m_itemKey);

    mainloop_end_sub_before_reset();

//この中のどこかに魔法がある
    _sound_stop_sub();
    wait(0);

    ::reset_emulator("hot_reset");

    wait(0);

//エミュをSOUND_MODEからもとに戻す仕組みが必要
    ::g_emu_task.pause = true;
    ::g_emu_task.nullInput = false;

    mainloop_end_sub_after_reset();

    wait(FRAME_FADE_VOLUME_TO_PAUSE);
//この中のどこかに魔法がある
    ::g_emu_task.pauseSound();
    ::g_emu_task.pause = true;
//ステートを元に戻します
    ::g_emu_task.ApplyStateDataStruct(g_state_struct_sound_gallery, false);
    ::g_emu_task.visible = true;
    ::g_emu_task.emuDraw = true;
    ::g_emu_task.pause = false;
    ::g_emu_task.pause = true;

    wait(0);
  }

  function _exec_BGMSet() {
    m_menu_frame.backup();
    local index = m_menu_frame.get_current_subitem_index()

    _exec_BGMSet_sub(index);

    _motion_BGMSet(index);
    _motion_PlayBGM();


    ::g_emu_task.setAttribute("x-bgm", m_bgmMode);
  }
  function _motion_BGMSet(_value) {
    m_menu_frame.m_motion.setVariable(m_param["BGMSet"].motion_variable,m_offset_bgmmode + _value);

    local _motion = m_menu_frame.m_motion.getLayerMotion("game_mode_state");
    if (_motion) {
      local _itemnum = m_param["BGMSet"].subitem.form.len();
      _motion.setVariable("sankaku",(_value == 0) ? 1 : ((_value == _itemnum - 1) ? 3 : 2) );
    }
  }

  function _play_bgm(index) {
    ::g_emu_task.pause = false;
    wait(FRAME_FADE_VOLUME_TO_PAUSE_HALF);

//TESTMODE に入った状態にしてあるので鳴らすことができる
    _play_bgm_sub(index);
/*
・ガレッガ同様に、attribute "x_sound_test"を1にしてemuを起動してください。
・ガレッガ同様に、EXRAM_SOUNDGALLERY_READY　がTRUEや1になるまで、ループ待ちしてください。
・EXRAM_SOUND_TEST_NUMBER　にBGM番号（0ならタイムアタック、等）を指定してください。
・EXRAM_SOUND_TEST_PLAY_STATUS　にEXRAM_EVENT_STATUS_FIRE を指定してください。
*/

    m_bgmIndex = index;
    m_bgmPause = false;
    m_bgmPlay = true;

    m_play_time = 0;
  }

//BGMが存在しないindexかチェック、ガレッガ以外はfalseを返す
  function _play_PlayBGM_check(index) {
    return false;
  }

  function _play_PlayBGM(index) {
    if (_play_PlayBGM_check(index)) return;

    if (m_bgmIndex == index) {
      if (m_bgmPlay) {
//同じ曲では鳴っていたらポーズをかけます
        m_bgmPlay = false;

         ::g_emu_task.pause = true;

        m_bgmPause = true;

        wait(FRAME_FADE_VOLUME_TO_PAUSE_HALF);
      } else {
        if (m_bgmPause) {
//ポーズがかかっていたら解除します
          ::g_emu_task.pause = false;

          m_bgmPause = false;
          m_bgmPlay = true;
        } else {
          local index = m_menu_frame.get_current_subitem_index(); 
          _play_bgm(index);
        }
      }
    } else {
//曲を変えているとき
      local index = m_menu_frame.get_current_subitem_index(); 
      _play_bgm(index);
    }
  }

  function _stop_PlayBGM() {
    _sound_stop_sub();

    wait(FRAME_FADE_VOLUME_TO_PAUSE_HALF);
    ::g_emu_task.pause = true;
    wait(FRAME_FADE_VOLUME_TO_PAUSE_HALF);

    m_bgmPlay = false;
    m_bgmPause = false;
  }

  function _exec_PlayBGM() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE_SQUARE) {
      _stop_PlayBGM();
    } else if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
      local _index = m_menu_frame.get_current_subitem_index(); 
      _play_PlayBGM(_index);
    } else {
      m_menu_frame.backup();
      _motion_PlayBGM();
    }
  }

  function _motion_PlayBGM() {
    local _data = _motion_PlayBGM_sub_get_data();

    m_menu_frame.m_motion.setVariable(m_param["PlayBGM"].motion_variable,_data.var);
    m_menu_frame.m_motion.setVariable("bgm_sankaku",_data.sankaku);
  }

  function _exec_PlaySE() {
    if (m_ret_menu_frame == MenuFramePollResult.DECIDE_SQUARE) {
      _sound_stop_sub();

      ::g_emu_task.pause = true;
      wait(FRAME_FADE_VOLUME_TO_PAUSE_HALF);

    } else if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
      local index = m_menu_frame.get_current_subitem_index(); 

      ::g_emu_task.pause = false;
      wait();

      _exec_PlaySE_sub(index);
    } else {
      m_menu_frame.backup();
      local index = m_menu_frame.get_current_subitem_index(); 
      if (m_use_motion)
        _motion_PlaySE(index + 1);
    }
  }
  function _motion_PlaySE(index) {
    local _motion = m_menu_frame.m_motion.getLayerMotion("sound_effect_state");
    if (_motion) {
      local _keta = 2;
      local _value = 0;
      local _motion_keta = null;

      _motion_keta = _motion.getLayerMotion("num_0xx");
      _value = (index / 100) % 10;
      if (_value == 0) _keta = 1;
      _motion_keta.setVariable("num",_value);

      _motion_keta = _motion.getLayerMotion("num_x0x");
      _value = (index / 10) % 10;
      if (_value == 0 && _keta == 1) _keta = 0;
      _motion_keta.setVariable("num",_value);

      _motion_keta = _motion.getLayerMotion("num_xx0");
      _value = (index ) % 10;
      _motion_keta.setVariable("num",_value);

      _motion.setVariable("keta",_keta);
      _motion.setVariable("sankaku", (index == 1) ? 1 : ((index == m_se_num) ? 3 : 2 ));
    }
  }


  function mainloop_action(_input) {
    mainloop_action_sub();

    if (_input.keyPressed(KEY.X)) {
//再生中かつ一時停止ではないとき
      if (m_bgmPlay == true && m_bgmPause == false) {
        _fade_bgm_sub();
        m_bgmPlay = false;
        wait(5);
      }
    }
  }

  function on_move_cursor() {
//SOUND_SETでだけUI操作音あり
    if (m_menu_frame.index == 1) {
      ::g_menu_sound.sound_ui_pause(false);
    } else {
      ::g_menu_sound.sound_ui_pause(true);
    }

//BGMの停止
    _sound_stop_sub()

    _on_move_cursor_sub();


    m_bgmPlay = false;
    m_bgmPause = false;
    m_bgmIndex = -1;
  }

  function is_mainloop_canceled(_input) {
    local _press_check = _input.keyPressed(KEY.B);
//操作音をなくしているのでポーズ解除します
    if (_press_check) ::g_menu_sound.sound_ui_pause(false);
    return _press_check;
  }


  function mainloop_begin_sub_before_reset() {}
  function mainloop_begin_sub_before_reset2() {}
  function mainloop_begin_sub_after_reset() {}
  function mainloop_end_sub_before_reset() {}
  function mainloop_end_sub_after_reset() {}
  function _sound_stop_sub() {}
  function _exec_BGMSet_sub(index) {}
  function _play_bgm_sub(index) {}
  function _motion_PlayBGM_sub_get_data() {}
  function _exec_PlaySE_sub(index) {}
  function _fade_bgm_sub() {}
  function _sound_stop_sub() {}
  function mainloop_action_sub() {}
  function _on_move_cursor_sub() {}
}

