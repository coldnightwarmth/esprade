
// ACチャレンジ用ステートセーブ ========================

  // ステートセーブ
  // emuのバージョンが変わるたびにセーブ作業をすること
  //  理想はJenkinsだが、実際は福井が毎週合間(食事時や帰宅時や土日自宅？)に1h使ってセーブ、の想定
  function TitleStandAloneControl::devSaveAtSceneDetailChange() {
    if (::System.getSpec() != "win") return;    // Windows版以外はセーブしない
    if (::is_cabinet_play()) return;            // AMATSUKIフィールドテスト時はセーブしない
    if (!isTripOrMidBossOrStageBoss()) return;  // ステージクリア等はセーブしない
    if (!g_emu_task.getRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE)) return; // モードOFF 時はセーブしない

    // path決定
    local _gameMode = getGameMode();
    local _playSide = getPlaySideForRanking();
    local _fighter  = getFighterTypeForRanking();
    local _route    = getRoute();
    local _detail   = g_emu_task.getRamValue(32, EXRAM_DEV_EVENT_ARGS + (DEV_EVENT_ARG_TARGET_SCNDTL * 4));
    local _form     = getGadgetBossOrMidBossForm();
    local _missionId = g_emu_task.getRamValue(32, EXRAM_DEV_EVENT_ARGS + (DEV_EVENT_ARG_MISSION_ID * 4));
    local _path = createSceneDetailStateFileName(_gameMode, _playSide, _fighter, _route, _detail, _form, _missionId);

    winPrintf("mission用save : ");

    // 退避
    pushRamToVarPreAcChallengeStateSave();
    // 上書き
    udpateRamForAcChallengeStateSave();
    // ステートセーブ
    g_emu_task.host_save_statedata_rawimage(_path);
    // 復帰
    popRamFromVarAfterAcChallengeStateSave();
  }
  // path決定
  function TitleStandAloneControl::createSceneDetailStateFileName(_gameMode, _playSide, _fighter, _route, _detail, _form, _missionId) {
    // [イメージ] "sds<gameMode0or2>_<playSide0～1>_<fighterType0～3>_<route1～2>_<sceneDetail0～>_<form0～4>.bin" と "mission_<missionId001～999>_<fighterType0～3>.bin"
    local _base = getWindowsStateFileNameBase();
    local _path;
    if (_missionId) {
      _path = format(_base + "mission_%03d_%1d.bin", _missionId, _fighter);
    } else {
      _path = format(_base + "sds%1d_%1d_%1d_%1d_%02d_%1d.bin", _gameMode, _playSide, _fighter, _route, _detail, _form);
    }
    return _path;
  }
  // base
  function TitleStandAloneControl::getWindowsStateFileNameBase() {
    return "../m2engage_resource/files/Esprade/state/";
  }
  function TitleStandAloneControl::pushRamToVarPreAcChallengeStateSave() {
    // 退避
    // TODO ケツイから適宜移植する
    m_dev_AcChallengeStateSave_EXRAM_DEV_EVENT_STATUS = g_emu_task.getRamValue(32, EXRAM_DEV_EVENT_STATUS);
    m_dev_AcChallengeStateSave_EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE = g_emu_task.getRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE);
  }
  function TitleStandAloneControl::udpateRamForAcChallengeStateSave() {
    // 上書き   ※セーブステートとして使いやすいデータにするため。ライフ1等を想定
    // TODO ケツイから適宜移植する
    // 保存するステートは、EXRAM_DEV_EVENT_STATUS 等をFALSEの状態にする。でないと、ACチャレロード直後に「ACチャレ用ステート保存モード」になってしまう
    g_emu_task.setRamValue(32, EXRAM_DEV_EVENT_STATUS, 0);
    g_emu_task.setRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE, 0);
  }
  function TitleStandAloneControl::popRamFromVarAfterAcChallengeStateSave() {
    // 復帰
    // TODO ケツイから適宜移植する
    g_emu_task.setRamValue(32, EXRAM_DEV_EVENT_STATUS, m_dev_AcChallengeStateSave_EXRAM_DEV_EVENT_STATUS);
    g_emu_task.setRamValue(32, EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE, m_dev_AcChallengeStateSave_EXRAM_DEV_SCENE_DETAIL_SELECT_SAVE_MODE);
  }


  // helper。ここでのみ使うので処理速度度外視でよい
  function TitleStandAloneControl::isTripOrMidBossOrStageBoss() {
    switch (getSceneDetail()) {
    case SCENEDETAIL_STAGE_A_START: // OP中のステート
    case SCENEDETAIL_STAGE_A_A_TRIP:
    case SCENEDETAIL_STAGE_A_B_MID_BOSS:
    case SCENEDETAIL_STAGE_A_C_TRIP:
    case SCENEDETAIL_STAGE_A_BOSS:
    case SCENEDETAIL_STAGE_B_START: // OP中のステート
    case SCENEDETAIL_STAGE_B_A_TRIP:
    case SCENEDETAIL_STAGE_B_B_MID_BOSS:
    case SCENEDETAIL_STAGE_B_C_TRIP:
    case SCENEDETAIL_STAGE_B_BOSS:
    case SCENEDETAIL_STAGE_C_START: // OP中のステート
    case SCENEDETAIL_STAGE_C_A_TRIP:
    case SCENEDETAIL_STAGE_C_B_MID_BOSS:
    case SCENEDETAIL_STAGE_C_C_TRIP:
    case SCENEDETAIL_STAGE_C_BOSS:
    case SCENEDETAIL_STAGE4A_TRIP:
    case SCENEDETAIL_STAGE4B_MID_BOSS:
    case SCENEDETAIL_STAGE4C_TRIP:
    case SCENEDETAIL_STAGE4BOSS:
    case SCENEDETAIL_STAGE5A1_TRIP:
    case SCENEDETAIL_STAGE5A2_TRIP:
    case SCENEDETAIL_STAGE5A3_TRIP:
    case SCENEDETAIL_STAGE5B_MID_BOSS:
    case SCENEDETAIL_STAGE5C_TRIP:
    case SCENEDETAIL_STAGE5D_MID_BOSS:
    case SCENEDETAIL_STAGE5BOSS:
    case SCENEDETAIL_STAGE5SECRET_BOSS:
      return true;
      break;
    }
    return false;
  }

