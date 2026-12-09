//----------------------------------------------------------------------
// モードメニュー（ノーマル）
//----------------------------------------------------------------------

function mode_normal(info_frame)
{
  local game_exit = false;
  local presence = MedalSystemPresenceRegion("PRESENCE_PLAY_TEMPLATE", "CONTEXT_TYPE_PLAYMODE", "PLAYMODE_LOCAL_MODE");

  if (info_frame) {
    info_frame.close(); // （あるなら）閉じる
  }

  ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_play_mode( LastPlayMode.NORMAL_MODE ); // 「最後に遊んだゲームモード」として設定

  local segment_lists = [BackupSegmentTypes.EMU_STATE];
  if ( ::g_systemdata.get_data_setting_savedata__record_replay() ) 
    segment_lists.append(BackupSegmentTypes.EMU_REPLAY1);
  ::is_backup_free_space_ok(segment_lists); // specによってはセーブに必要な容量があるかチェックして警告

  ::request_re_init_emulator(); // emulator 再初期化 リクエスト登録（引数無し：systemセーブデータを使用）

  // ノーマルモード開始
  ::util_load_script( conv_path(SCRIPT_PLAY_STANDALONE_PATH) );
  {
    local bgm = MenuSoundLockBgmRegion(::g_menu_sound);
    game_exit = ::play_standalone(false);
  }

  hookEmulateOriginalBug(); // Original Bug Emulate フック解除

  ::g_systemdata.CheckValueChangeAutosave(); // SystemDataに変化があればオートセーブ発動(SRAMやFlagsが変化の可能性あり)
  ::g_systemdata.TryAutosave();              // AUTOセーブを試みる（これまでのAUTOセーブ要求はクリアされる）

  return game_exit;
}
