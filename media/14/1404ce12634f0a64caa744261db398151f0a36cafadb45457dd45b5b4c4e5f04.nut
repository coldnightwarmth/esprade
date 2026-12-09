//----------------------------------------------------------------------
// メニュー用 サウンド
//----------------------------------------------------------------------

const SOUND_CONFIG_FILENAME = "system/sound/menu_sound.psb";

SE_ID_TABLE <- {
  ENTER        = "se_enter",
  BACK         = "se_back",
  MOVE_CURSOR  = "se_move",
  VALUE_INC    = "se_increment",
  VALUE_DEC    = "se_decrement",
  DECIDE       = "se_decide",
  TOUCH        = "se_move",
  TOUCH_EXEC   = "se_enter",
  TOUCH_CANCEL = "se_back",
  POINT        = "se_move",
  POINT_EXEC   = "se_enter",
  POINT_CANCEL = "se_back",
  MATCHING_OK  = "se_open",
  NG           = "se_ng",
  SEARCHING    = "se_search", // loop
  MOVE_TAB     = "se_tab_move",
  LONG_PRESS   = "se_long_press",
};

// --

class MenuSound {

  m_config_path = null;

  m_bgm_id = null;
  m_bgm_id_main = null;
  m_bgm_id_table = null;
  m_bgm_locked = null;
  m_master_source_pan = null;

  m_se_paused = null;

  static SE_ARCHIVE = "se";
  static INVALID_PRONOUNCE_ID = -1;

  //------------------------------
  // コンストラクタ
  //------------------------------
  constructor()
  {
    m_config_path = null;

    m_bgm_locked = true;
    m_bgm_id = null;
    m_bgm_id_main = null;
    m_bgm_id_table = {};
    this._calc_master_source_pan(M2EpiSoundSourcePan.STEREO);

    m_se_paused = false;
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init()
  {
    m_config_path = conv_path(SOUND_CONFIG_FILENAME);

    local title_prof = get_current_title_prof();
    if ("use_title_sound_config" in  title_prof && title_prof.use_title_sound_config)
      m_config_path = conv_path("sound/title_menu_sound.psb");

    Sound.load(m_config_path);
    while ( Sound.getLoading(m_config_path) ) wait(0);


    this.setup_main_bgm();

    Sound.loadArchive(SE_ARCHIVE);
    while ( Sound.getArchiveLoading(SE_ARCHIVE) ) wait(0);

//title_profにBGM記述するようにしました
    if ("setting_sound_play_bgm" in  title_prof) {
      this.setup_bgm(title_prof.setting_sound_play_bgm);
      if (!this.is_bgm_setuped()) wait(0);
    }
    if ("setting_sound_play_se" in  title_prof) {
      this.setup_bgm(title_prof.setting_sound_play_se);
      if (!this.is_bgm_setuped()) wait(0);
    }
    if ("mode_staff_bgm" in  title_prof) {
      this.setup_bgm(title_prof.mode_staff_bgm);
      if (!this.is_bgm_setuped()) wait(0);
    }
  }

  //------------------------------
  // 解放
  //------------------------------
  function release()
  {
    Sound.stopAll();

    Sound.unloadArchive(SE_ARCHIVE);

    foreach (bgm_id in m_bgm_id_table) {
      Sound.unloadArchive(bgm_id);
    }

    Sound.unload(m_config_path);
  }

  function set_master_volume(_vol)
  {
//title_profにサウンドボリュームを設定しました
    local title_prof = get_current_title_prof();
    if ("title_ui_volume" in  title_prof) {
      Sound.setMasterVolume(title_prof.title_ui_volume);
    } else {
//従来タイトル、ガレッガと同じ60%にUIボリュームを固定します
      Sound.setMasterVolume(0.6);
    }

    if (::g_emu_task)
      ::g_emu_task.SetSoundMasterVolume(_vol);
  }

  function set_ch_mode_all(_mode) 
  {
    local pan = (_mode == 0) ? M2EpiSoundSourcePan.MONO : M2EpiSoundSourcePan.STEREO;
    this._calc_master_source_pan(pan);
    this._set_se_source_pan_all();
    this._set_bgm_source_pan();

    if (::g_emu_task)
      ::g_emu_task.setSoundSourcePan(pan);
  }

  function set_raw_volume(_vol)
  {
    /* Sound.raw_volume(_vol); */
  }

  function setup_main_bgm(id = null) {
    // sound testで各メニュー曲が聞けるように引数追加
    if (id == null)
      id = ::get_current_title_dev_id() ;
    local package_bgm = copy_PSBValue( ::get_title_menu_bgm( id ) );
    if ( null != package_bgm ) {
      m_bgm_id_main = package_bgm;
      this.setup_bgm(m_bgm_id_main);
    }
  }

  function setup_bgm(_name) 
  {
    m_bgm_id = _name;
    if ( !Sound.getArchiveLoaded(m_bgm_id) ) {
      Sound.loadArchive(m_bgm_id);
      if (! (m_bgm_id in m_bgm_id_table) ) {
        m_bgm_id_table[m_bgm_id] <- m_bgm_id;
      }
    }
  }

  function is_bgm_setuped()
  {
    return !Sound.getArchiveLoading(m_bgm_id);
  }

  function play_bgm(_fade_in_frame = 0)
  {
    if (m_bgm_id) {
      this.stop_bgm_all();
      Sound.playVoice(m_bgm_id);
      Sound.setVoiceSourcePan(m_bgm_id, m_master_source_pan);
    }
  }

  function stop_bgm_all() {
    foreach (bgm_id in m_bgm_id_table) {
      if ( Sound.getVoicePlaying(bgm_id) ) {
        Sound.stopVoice(bgm_id);
      }
    }
  }

  function stop_bgm(_fade_out_frame = 0)
  {
    if (m_bgm_id) {
      if (_fade_out_frame > 0)
        Sound.animateVoiceVolume(m_bgm_id, 0, _fade_out_frame, 0); // 音が消えても再生が止まらないのに注意
      else {
        Sound.stopVoice(m_bgm_id);
        m_bgm_id = null;
      }
    }
  }

  function set_bgm_volume(_vol)
  {
    if (m_bgm_id) 
      Sound.setVoiceVolume(m_bgm_id, _vol);
  }
  
  function _calc_master_source_pan(_source_pan)
  {
    m_master_source_pan = {};
    if ( _source_pan == M2EpiSoundSourcePan.STEREO ) {
      m_master_source_pan["source_l"] <- { l = 1.0, r = 0.0 };
      m_master_source_pan["source_r"] <- { l = 0.0, r = 1.0 };
    }
    else {
      m_master_source_pan["source_l"] <- { l = 0.5, r = 0.5 };
      m_master_source_pan["source_r"] <- { l = 0.5, r = 0.5 };
    }
    return m_master_source_pan;
  }

  function _set_bgm_source_pan(_bgm_source_pan = null)
  {
    if (m_bgm_id) {
      Sound.setVoiceSourcePan(m_bgm_id, m_master_source_pan);
    }
  }

  function _set_se_source_pan_all()
  {
    foreach (se_id in SE_ID_TABLE) {
      Sound.setVoiceSourcePan(se_id, m_master_source_pan);
    }
  }

  function pause_bgm(_pause)
  {
    if (m_bgm_id) {
      if (_pause)
        Sound.pauseVoice(m_bgm_id);
      else
        Sound.resumeVoice(m_bgm_id);
    }
  }

  function lock_bgm(_b, _fade_out_frame = 0)
  {
    if (_b) 
      this.stop_bgm(_fade_out_frame); // _fade_out_frame != 0だと音が消えても再生が止まらないのに注意
    else {
      if (m_bgm_id_main && (m_bgm_id != m_bgm_id_main || !Sound.getVoicePlaying(m_bgm_id)) ) {
        m_bgm_id = m_bgm_id_main;
        this.play_bgm();
      }
      this.set_bgm_volume(BGM_MAIN_VOLUME);
    }

    m_bgm_locked = _b;
  }

  function is_lock_bgm()
  {
    return m_bgm_locked;
  }

  function get_bgm_id()
  {
    return m_bgm_id;
  }

  // --

  // pasue / resume （SE用）
  function pause(_b)
  {
//メニューサウンドポーズをしないようにしました
    return;
  }

  // pasue / resume （sound_gallery用）
  function sound_ui_pause(_b)
  {
    if (m_se_paused == _b)
      return;

    if (_b) {
      foreach (se_id in SE_ID_TABLE) {
//独自関数なので変更自由、停止に変えてしまいます
        Sound.stopVoice(se_id);
      }
    }

    m_se_paused = _b;
  }

  // SEがpauseされている？
  function is_pause()
  {
    return m_se_paused;
  }


  // 各SE毎の再生
  function on_enter()
  {
    this.on_se(SE_ID_TABLE.ENTER);
  }

  function on_back()
  {
    this.on_se(SE_ID_TABLE.BACK);
  }

  function on_move_cursor()
  {
    this.on_se(SE_ID_TABLE.MOVE_CURSOR);
  }

  function on_move_tab()
  {
    this.on_se(SE_ID_TABLE.MOVE_TAB);
  }

  function on_value_inc()
  {
    this.on_se(SE_ID_TABLE.VALUE_INC);
  }

  function on_value_dec()
  {
    this.on_se(SE_ID_TABLE.VALUE_DEC);
  }

  function on_decide()
  {
    this.on_se(SE_ID_TABLE.DECIDE);
  }

  function on_ng()
  {
    this.on_se(SE_ID_TABLE.NG);
  }

  function on_matching_ok()
  {
    this.on_se(SE_ID_TABLE.MATCHING_OK);
  }

  function on_searching(_b=true)
  {
    // if (_b) 
    //   this.on_se(SE_ID_TABLE.SEARCHING);
    // else 
    //   Sound.stopVoice(SE_ID_TABLE.SEARCHING);
  }

  function on_long_press()
  {
    this.on_se(SE_ID_TABLE.LONG_PRESS);
  }

  function on_se(_id, _hid_mask = null)
  {
    if (m_se_paused)
      return;

    this._play_se(_id, _hid_mask);
  }

  function _play_se(_se_id, _hid_mask)
  {
    if ( _hid_mask != null ) {
      local param = { hidMask = _hid_mask };
      Sound.playVoice(SE_ARCHIVE, _se_id, param);
    }
    else {
      Sound.playVoice(SE_ARCHIVE, _se_id);
    }
    Sound.setVoiceSourcePan(_se_id, m_master_source_pan);
  }

  function _stop_se(_se_id)
  {
    Sound.stopVoice(_se_id);
  }
};

// --

class MenuSoundLockBgmRegion extends Object {
  m_menu_sound = null;
  m_last       = null;

  constructor(_menu_sound) {
    ::Object.constructor();

    m_menu_sound = _menu_sound;
    m_last = m_menu_sound.is_lock_bgm();
    if (!m_last)
      m_menu_sound.lock_bgm(true);
  }

  function destructor() {
    if (!m_last)
      m_menu_sound.lock_bgm(false);
  }
};

// -----------------------------------------------------------------------
function init_menu_sound()
{
  if (::g_menu_sound) 
    ::g_menu_sound.release();

  ::g_menu_sound = MenuSound();
  ::g_menu_sound.init();
}

