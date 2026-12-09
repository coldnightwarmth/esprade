//----------------------------------------------------------------------
// ゲーム設定
//----------------------------------------------------------------------


function mode_stage_select()
{
  local menu = ModeStageSelect();
  return menu.exec();
}

// --

class ModeStageSelect extends MenuSettingBase {
  constructor() {
    MenuSettingBase.constructor( null, null, false);
  }

  function init() {
    this.init_param(m_itemKey, "config/title_mode_stage_select.psb");

//前回設定値をセットするようにしました
    setting_subitem_set_value(m_param["ModeSelect"]["subitem"], ::getItemKey("mode_stage_select_m"));
    setting_subitem_set_value(m_param["CharaSelect"]["subitem"], ::getItemKey("mode_stage_select_c"));
    setting_subitem_set_value(m_param["StageSelect"]["subitem"], ::getItemKey("mode_stage_select"));
  }

  function mainloop_begin() {
    this.open();
  }
  
  function mainloop_end() {
    setItemKey("mode_stage_select_m", m_menu_frame.get_current_subitem_value("ModeSelect"));
    setItemKey("mode_stage_select_c", m_menu_frame.get_current_subitem_value("CharaSelect"));
    setItemKey("mode_stage_select", m_menu_frame.get_current_subitem_value("StageSelect"));
  }

  function mainloop_exec_custom() {
    switch (m_itemKey) {
    default: // 設定項目
      if (m_ret_menu_frame == MenuFramePollResult.DECIDE) {
        onDECIDE();
      }
      break;
    }
    return true;
  }

  function onDECIDE() {
    local _mode = m_menu_frame.get_current_subitem_value("ModeSelect");
    local _chara = m_menu_frame.get_current_subitem_value("CharaSelect");
    if (_chara > 2) _chara = 0;//ひとまずゆうすけといろりとJB

    local _value = m_menu_frame.get_current_subitem_value("StageSelect");
    local _list = [
"04_0","05_0","06_0","07_0",
"10_0","11_0","12_0","13_0",
"16_0","17_0","18_0","19_0",
"21_0","22_0","23_0","24_0",
"26_0","27_0","28_0","29_0",
"30_0","31_0","32_0","32_1","32_2","32_3","32_4",
];

    _value = adjustStageSelectValue(_value , _list.len() - 1);//範囲外にならないように補正
    local _playSide = ::g_emu_task.getStandaloneControl().getPlaySideForRanking();  // 仮
    local _route    = ::g_emu_task.getStandaloneControl().getRoute();               // 仮
    if (_route == ROUTE_UNDECIDED) _route = ROUTE_B;
    setup_emulator_statedata_rawimage( format(calcPathFormat(), _playSide, _chara, _route, _list[_value]) );

    updateRamEtcAfterStateload();

//アリス用フラグセット
    if (_mode == 1) {
      ::g_emu_task.setAttribute("x-gamemode", 2);
      ::g_emu_task.setAttribute("x-alice", 1);
      ::g_emu_task.setAttribute("x-detailalice", 0);//0がデフォ
      g_emu_task.setRamValue(32, EXRAM_GAME_MODE,2);
      g_emu_task.setRamValue(32, EXRAM_ALICEBOSS_ENABLE,1);
    }


// リプレイ記録停止
    if (::g_emu_task.replayMode == "record") ::stop_replay();
    ::g_emu_task.getStandaloneControl().m_is_ranking_regist = false;
    g_state_quick_loaded = true;//ランキング登録不可のフラグセットします
////返り値をセットして、メニューを終了します
    m_loop_result = 1;
  }

  function updateRamEtcAfterStateload() {
    //開発用ステージセレクト 仮仕様 styleをNORMALに戻します
    ::g_emu_task.setAttribute("x-style", STYLE_0_NORMAL);

    //「BGMがARCADE以外の場合、基板PCMのBGMがM2PCMとあわせて鳴ってしまうバグ」修正
    // [補足] 明示的にsetAttribute()することで、setVolumeBGM() とsetVolumeSE()を実行します。
    //        それにより、基板PCM(ICCS2115)のステートを、attributeどおりの値に更新します。
    local _bgmVol = ::g_emu_task.getAttribute("s-bgm_vol");
    ::g_emu_task.setAttribute("s-bgm_vol", _bgmVol);
    local _seVol = ::g_emu_task.getAttribute("s-se_vol");
    ::g_emu_task.setAttribute("s-se_vol", _seVol);
    // 残機変更 [目的] 「ステージセレクトで無敵なしノーコンティニューでミスあり調査」を可能にするため。ステートだと残0なので。
//    g_emu_task.setRamValue(16, 0x812472, 9);
      //g_emu_task.setRamValue(16, 0x812472, 99); // クリアボーナスのテスト用
    // emu側に「開発用ステージセレクトを行った」ことを通知します
//    g_emu_task.setRamValue(32, EXRAM_DEV_STAGE_SELECT_EVENT_STATUS, EXRAM_EVENT_STATUS_FIRE);
  }

  function adjustStageSelectValue(_value , _max) {
    if (_value > _max) _value = 0;
    return _value;
  }
  function calcPathFormat() {
    return "state/sds0_%1d_%1d_%1d_%s.bin"; // TODO _modeが1なら、sds2。[前提] sds2のステートファイルを作成済みであること
  }

};
