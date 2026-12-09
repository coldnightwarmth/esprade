//----------------------------------------------------------------------
// M2ガジェット ～ リプレイ情報表示
//----------------------------------------------------------------------

class GadgetReplayInfoLeft extends TitleGadget {
  m_parent   = null;

  m_mot_replay_e = null;
  m_mot_replay_t = null;
  c_digit_timer = 6;

  m_lever_val = [
      -1,   // 0x00 NONE（無）
       6,   // 0x01 左
       4,   // 0x02 下
       5,   // 0x03 左下
       2,   // 0x04 右
      -1,   // 0x05 NONE（左右）
       3,   // 0x06 右下
      -1,   // 0x07 NONE（左右下）
       0,   // 0x08 上
       7,   // 0x09 左上
      -1,   // 0x0A NONE（上下）
      -1,   // 0x0B NONE（上下左）
       1,   // 0x0C 右上
      -1,   // 0x0D NONE（上下左）
      -1,   // 0x0E NONE（上下右）
      -1,   // 0x0F NONE（上下左右）
  ];

  function constructor(_parent, _layer, _emu_task) {
    m_parent   = _parent.weakref();   // 親子で相互参照するとデストラクトされなくなるので、弱参照にします
  }

  function init(_gadget) {
    m_mot_replay_e = [];
    m_mot_replay_t = [];
    if (m_mot_replay_e.len() == 0) {
      local _mot = _gadget.motion.getLayerMotion("elapsed_time");
      if (_mot) for (local i=0;i<c_digit_timer;i++) {
        m_mot_replay_e.append(_mot.getLayerMotion(format("timer_num_%1d",i)));
      }
    }
    if (m_mot_replay_t.len() == 0) {
      local _mot = _gadget.motion.getLayerMotion("total_time");
      if (_mot) for (local i=0;i<c_digit_timer;i++) {
        m_mot_replay_t.append(_mot.getLayerMotion(format("timer_num_%1d",i)));
      }
    }

    m_parent.m_replay_pause = false;
  }

  function exec(_gadget, _f = false) {
    if (::g_emu_task.replayMode != "play") return;
//    if (m_parent.m_exist_replay == false) return;

    local _motion = _gadget.motion;

    if (::g_replay_control) {
      local _h = ::g_emu_task.getPlayReplayFastForwardSpeed() / 2;
      local _l = ::g_emu_task.getPlayReplaySlowExp() / 2;
      local _p = ::g_emu_task.getPlayReplayMode();
      if (_p != PlayReplayMode.PAUSE) {
        if (_h > 0) {
          _motion.setVariable("rep_info_button", 3);
          _motion.setVariable("playspeed_num", _h );
        } else
        if (_l > 0) {
          _motion.setVariable("rep_info_button", 4);
          _motion.setVariable("playspeed_num", _l );
        } else {
          if (m_parent.m_replay_pause != _p) {
            _motion.setVariable("rep_info_button", 0);
            _motion.setVariable("playspeed_num", 0);
          }
        }
      } else {
        _motion.setVariable("rep_info_button", 2);
        _motion.setVariable("playspeed_num", 0);
      }

      m_parent.m_replay_pause = _p;

      local _elasped = ::g_emu_task.getPlayReplayCurrentTime();
      m_mot_replay_e[0].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;
      m_mot_replay_e[1].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;
      m_mot_replay_e[2].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;
      m_mot_replay_e[3].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;
      m_mot_replay_e[4].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;
      m_mot_replay_e[5].setVariable("reptimer_num", _elasped & 0x0f); _elasped = _elasped >> 4;

      local _total = ::g_emu_task.getPlayReplayTotalTime();
      m_mot_replay_t[0].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;
      m_mot_replay_t[1].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;
      m_mot_replay_t[2].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;
      m_mot_replay_t[3].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;
      m_mot_replay_t[4].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;
      m_mot_replay_t[5].setVariable("reptimer_num", _total & 0x0f); _total = _total >> 4;


      local button = ::g_emu_task.getEmulatorButton(0); // 1Pしか見ない
      if (button & 0x01)  _motion.setVariable("push_shot", 1);
      else                _motion.setVariable("push_shot", 0);
      if (button & 0x02)  _motion.setVariable("push_powershot", 1);
      else                _motion.setVariable("push_powershot", 0);
      if (button & 0x04)  _motion.setVariable("push_barrier", 1);
      else                _motion.setVariable("push_barrier", 0);
      if (button & 0xFC0) {
        local _dir = 0;
        if (button & 0x00000080) _dir = _dir | 0x01;
        if (button & 0x00000040) _dir = _dir | 0x02;
        if (button & 0x00000100) _dir = _dir | 0x04;
        if (button & 0x00000800) _dir = _dir | 0x08;
        if (m_lever_val[_dir] >= 0) {
          _motion.setVariable("arrow_anim", 1);
          _motion.setVariable("dir_arrow", m_lever_val[_dir]);
        }
      } else {
        _motion.setVariable("arrow_anim", 0);
      }
    }
  }
}


class GadgetReplayInfoRight extends TitleGadget {
  function constructor(_parent, _layer, _emu_task) {}
  function init(_gadget) {
//PS4はSDK6以降、決定ボタン変更対応必須
    if (System.getSpec() == "ps4") {
      local _title_prof = ::get_current_title_prof();
      if ( "ps4_decide_button_assign" in _title_prof && _title_prof.ps4_decide_button_assign ) {
        _gadget.motion.setVariable("button_type", ::SystemEtc.IsCircleButtonAssignedDecide() ? 0 : 1);
      }
    }
  }
  function exec(_gadget, _f = false) {
    if (::g_emu_task.replayMode != "play") return;

    ::util_update_button_motion( _gadget.motion );

    if (::g_replay_control) {
      local _p = ::g_emu_task.getPlayReplayMode();

      if (_p == PlayReplayMode.PAUSE || _p == PlayReplayMode.FRAMESTEP) {
        _gadget.motion.setVariable("rep_ctrl_a", 1);
      } else {
        _gadget.motion.setVariable("rep_ctrl_a", 0);
      }
    }
  }
}
