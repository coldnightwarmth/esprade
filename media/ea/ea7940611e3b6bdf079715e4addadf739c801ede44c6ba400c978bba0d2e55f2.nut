
function pause_materials()
{
  local menu = MenuPauseMaterials();
  return menu.exec();
}

// ----

class MenuPauseMaterials extends MenuSettingBase {
  m_bu_prio = null;
  m_gadget_logo_disp = null;
  m_gadget_demo_disp = null;
  m_gadget_opening_disp = null;
  m_gadget_ending_disp = null;

  constructor() {
    ::MenuSettingBase.constructor(null, null, true);
  }

  function init() {
    if (!::g_replay_end_bypass) {
      m_itemKey = ::getItemKey("pause_materials");                  // 開始itemKey（もしくはindex値)
    } else {
      // リプレイからのメニューバイパス
      m_itemKey = ::getItemKey("pause_materials", "ReplayTheater"); // 開始itemKey（もしくはindex値)
    }

//タイトル固有のマテリアル定義を使うか
    local title_prof = ::get_current_title_prof();
    if ("material_title_param_use" in title_prof && title_prof.material_title_param_use) {
      this.init_param(m_itemKey, conv_path("config/title_pause_materials.psb"));
    } else {
      this.init_param(m_itemKey, "config/pause_materials.psb");
    }

    this._init_menu();

    m_menu_frame.set_motion_menu(conv_path(m_param["motion_path"]),m_param["motion_chara"],m_param["motion_play"]);//menu_frame_base.nut

    if (::g_replay_end_bypass) {
      m_bypass_menu_frame = true;
    }
  }

  function _init_menu() {
  }

  function mainloop_begin() {
    ::g_wallpaper.set_mode(4);

    local _open = ::g_replay_end_bypass ? false : true;
    this.open(false, _open);

    if (::g_title_gadget) {
      ::g_title_gadget.allOffGadget();
      ::g_title_gadget.allSetOpacity(0);
      m_gadget_logo_disp = ::g_title_gadget.m_logo_disp;
      m_gadget_demo_disp = ::g_title_gadget.m_demo_disp;
      if ("m_opening_disp" in ::g_title_gadget) m_gadget_opening_disp = ::g_title_gadget.m_opening_disp;
      else                                      m_gadget_opening_disp = false;
      if ("m_ending_disp"  in ::g_title_gadget) m_gadget_ending_disp  = ::g_title_gadget.m_ending_disp;
      else                                      m_gadget_ending_disp  = false;
      ::g_title_gadget.corpLogoGadgetOnOff(false);
      ::g_title_gadget.playDemoGadgetOnOff(false);
      ::g_title_gadget.movieGadgetOnOff(false);
      if ("openingGadgetDispOnOff" in ::g_title_gadget) ::g_title_gadget.openingGadgetDispOnOff(false);
      if ("openingGadgetOnOff"     in ::g_title_gadget) ::g_title_gadget.openingGadgetOnOff(false);
      if ("endingGadgetOnOff"      in ::g_title_gadget) ::g_title_gadget.endingGadgetOnOff(false);
    }
  }
  
  function mainloop_end() {
    local _logodemo_disp = function () {
      if (m_gadget_logo_disp) ::g_title_gadget.corpLogoGadgetOnOff();
      else                    ::g_title_gadget.corpLogoGadgetOnOff(false);
      if (m_gadget_demo_disp) ::g_title_gadget.playDemoGadgetOnOff();
      else                    ::g_title_gadget.playDemoGadgetOnOff(false);
    }

    if (::g_title_gadget) {
      if (m_gadget_logo_disp || m_gadget_demo_disp) {
        ::g_title_gadget.allOffGadget();
        ::g_title_gadget.allSetOpacity(0);
        _logodemo_disp();
      } else {
        // 魔法は専用処理
        if (::util_is_mahodss() == true) {
          if (m_gadget_opening_disp == true) {
            ::g_title_gadget.allOffGadget();
            ::g_title_gadget.allSetOpacity(0);
            ::g_title_gadget.playDemoGadgetOnOff();
            m_gadget_demo_disp = true;  // デモガジェットを表示していることにする
          } else
          if (m_gadget_ending_disp == true) {
            ::g_title_gadget.endingGadgetOnOff(true);
          } else
          if ("isGadgetPlay" in ::g_title_gadget && ::g_title_gadget.isGadgetPlay == true) {
            ::g_title_gadget.onoffGadget();
          }
        } else
//オープニングガジェット再生中はガジェット非表示にします
        if ("openingGadgetDispOnOff" in ::g_title_gadget) {
          if (m_gadget_opening_disp == true) {
            ::g_title_gadget.allOffGadget();
            ::g_title_gadget.allSetOpacity(0);
            ::g_title_gadget.openingGadgetDispOnOff();
          } else {
            if (m_gadget_logo_disp == false && m_gadget_demo_disp == false) {
              ::g_title_gadget.allOnGadget();
              ::g_title_gadget.allSetOpacity(255);
//セッティングガジェットの内容を再現させるようにしました
              ::g_title_gadget.onoffGadget();
//魔法だけ別処理にします
              if (::util_is_mahodss() == true) {
//プレイ中でない（メモリチェックなどの）場合はガジェットを消します
                local _ctrl = ::g_emu_task.getStandaloneControl();
                if ("m_gadget_mode" in _ctrl && _ctrl.m_gadget_mode != GADGET_MODE_PLAY) {
                  ::g_title_gadget.allOffGadget();
                  ::g_title_gadget.allSetOpacity(0);
                }
              }
            }
            ::g_title_gadget.openingGadgetOnOff(false);
          }
          _logodemo_disp();
        } else {
//ムービー再生中はガジェット非表示にします
          if (::g_movie_player) {
            ::g_title_gadget.allOffGadget();
            ::g_title_gadget.allSetOpacity(0);
          } else {
            ::g_title_gadget.allOnGadget();
            ::g_title_gadget.allSetOpacity(255);
//セッティングガジェットの内容を再現させるようにしました
            ::g_title_gadget.onoffGadget();
          }
          ::g_title_gadget.corpLogoGadgetOnOff(false);
          ::g_title_gadget.playDemoGadgetOnOff(false);
        }
      }
      ::g_title_gadget.movieGadgetOnOff(true);
    }

    this.close();
    ::setItemKey("pause_materials", m_itemKey);

    ::set_wallpaper();
  }

  function mainloop_action(_input) {
    ::util_update_button_motion( m_menu_frame.m_motion );

    return false;
  }

  function _exec_ReplayTheater() {
    this.close();

//意味がないコードっぽいがタイトルプロフに記述するようにしました
    local title_prof = ::get_current_title_prof();
    if ("title_replay_before_allongadget" in title_prof && title_prof.title_replay_before_allongadget)
      ::g_title_gadget.allOnGadget();

    local _ret = true;
    local _ctrl = ::g_emu_task.getStandaloneControl();

    if (!::g_replay_end_bypass) {
      if (_ctrl && _ctrl.isPlaying()) {
        if (!::motion_dialog_confirm(DIALOG_NORMAL_REPLAY_THEATER)) {
          _ret = false;
        } else {
          ::stop_replay();

//連続して決定されないように１フレウェイトを入れます
          wait();
        }
      }
    }

    if (_ret) {
      m_child_result = mode_replayviewer(ReplayViwerTypes.VIEWER);
    }

    if (::g_title_gadget) {
      ::g_title_gadget.allOffGadget();
      ::g_title_gadget.allSetOpacity(0);
    }
    this.open();
  }

  function _exec_VisualGallery() {
    this.close(); // 閉じる
    ::util_load_script( conv_path(SCRIPT_MODE_VISUAL_GALLERY_PATH) );
    m_child_result = mode_visual_gallery();
    this.open();
  }

  function _exec_CardGallery() {
    this.close(); // 閉じる
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_CARD_GALLERY_PATH) );
    m_child_result = mode_card_gallery();
    this.open();
  }

  function _exec_IllustGallery() {
    this.close(); // 閉じる
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_ILLUST_GALLERY_PATH) );
    m_child_result = mode_illust_gallery();
    this.open();
  }

  function _exec_SoundGallery() {
    local title_prof = ::get_current_title_prof();
    if (!("sound_gallery_material_menu_not_close" in title_prof && title_prof.sound_gallery_material_menu_not_close))
      this.close(); // 閉じる
    ::util_load_script( conv_path(SCRIPT_MODE_SOUND_GALLERY_PATH) );
    ::util_load_script( conv_path(SCRIPT_TITLE_MODE_SOUND_GALLERY_PATH) );
    m_child_result = mode_sound_gallery();
    if (!("sound_gallery_material_menu_not_close" in title_prof && title_prof.sound_gallery_material_menu_not_close))
      this.open();
  }

  function _exec_BattleHistory() {
    this.close(); // 閉じる

    ::util_load_script( conv_path(SCRIPT_MODE_HISTORY_PATH) );
    m_child_result = mode_history();

    this.open();
  }

  function _exec_StaffCredit() {
// wipeのプライオリティをmenuより下げる
    m_bu_prio = ::g_wipe.getPriority();
    ::g_wipe.setPriority(-1);
    ::g_wipe.open(false, 0, 0x00ff,4.0);

    this.close(); // 閉じる

    ::util_load_script( conv_path(SCRIPT_MODE_STAFF_PATH) );
    m_child_result = mode_staff();

    this.open();

// wipeのプライオリティを元に戻す
    ::g_wipe.close(false, 0, 0x0000);
    ::g_wipe.setPriority(m_bu_prio);
  }



  function _exec_StageSelect() {
    this.close(); // 閉じる
    ::util_load_script( conv_path("script/title_mode_stage_select.nut") );
    m_child_result = mode_stage_select();
    this.open();
  }

};
