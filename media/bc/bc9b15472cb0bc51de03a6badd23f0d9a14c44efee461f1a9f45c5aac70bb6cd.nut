//----------------------------------------------------------------------
// 常駐リソースのload
//----------------------------------------------------------------------

s_rsc <- null;

function preload()
{
  local path_list = [
                     conv_path(MENU_MULTI_FONT_PATH) 
                     , conv_path(MENU_NOWLOADING_MOTION_PATH)
                     , conv_path(CONFIG_FONT_ICON_CODE_PATH)
                     , ::get_config_notice_path()
                     , ::get_config_menu_info_path()

                     , ::get_config_menu_item_path()//menu_item.json

                     , conv_path(CONFIG_MENU_STR_REPLACE_PATH)
                     , conv_path(CONFIG_MENU_CURSOR_PATH)

//                     , conv_path(CONFIG_GUIDE_PARTS_PATH) //menu_guide.nut >> mode_staff.nut title_mode_staff.json
//                     , conv_path(CONFIG_GUIDE_BODY_PATH)

                     , conv_path(CONFIG_SESSION_PATH) //session_common.nut
                     , conv_path(CONFIG_SETTING_SCREEN_PATH) //systemdata,nut setting_screen_motion.nut
//                     , conv_path(CONFIG_KINSOKU_PATH)

                     , conv_path(STRUCT_SAVEDATA_DUMMY_PATH) //backup.nut struct_savedata_dummy.json
                     , conv_path(STRUCT_SYSTEMDATA_PATH)
                     , conv_path(STRUCT_SYSTEMDATA_TITLE_PATH)
                     , conv_path(STRUCT_SYSTEMDATA_TITLES_PATH)
                     , conv_path(STRUCT_SOUND_PLAY_LIST_PATH)

                     , conv_path(STRUCT_SRAM_IMAGE_PATH) //backup.nut sram 未使用

                     , conv_path(STRUCT_STATEDATA_PATH)
                     , conv_path(STRUCT_REPLAY_PATH)
                     , conv_path(STRUCT_REPLAYDATA_PATH)

                     , conv_path(STRUCT_STATEDATA_EXTEND_PATH) //emulator.nut _init_structでロード 実際には未使用と思われる
                     , conv_path(STRUCT_SETTING_GAME_IMAGE_PATH) //setting_game.incだけで作られたstruct

                     , conv_path(STRUCT_RULE_SETTING_PATH) // session_rule.nut
                     , conv_path(STRUCT_RULE_PLAYSIDE_PATH)

                     , conv_path(CONFIG_PAUSE_MAIN_PATH)//pause_main.json 常駐リソース追加
                     ];
  path_list.extend( ::get_dialog_motion_paths() );

//ビジュアルギャラリーのリソースキャッシュ
  local title_prof = get_current_title_prof();
  if ("visual_gallery_motion_cache" in  title_prof && title_prof.visual_gallery_motion_cache) {
    local _visual_num = 7;
    if ("visual_gallery_visual_num" in  title_prof) _visual_num = title_prof.visual_gallery_visual_num;
    for (local i = 0;i < _visual_num;i++) path_list.append(conv_path(format("motion/title_ui_materials_visual_%02d.psb",i + 1)));
  }

  if ("title_motion_cache_list" in  title_prof) {
    foreach(_filename in title_prof.title_motion_cache_list) {
      path_list.append(conv_path(_filename));
    }
  }


  // 必要なリソースをロード
  s_rsc = Resource();
  s_rsc.load( path_list );
  while (s_rsc.loading)
	wait(0);

  // その他、一度だけしか使用しないリソースの読み込み＆使用
//  Console.setProhibitionString(s_rsc.find(conv_path(CONFIG_KINSOKU_PATH)).root.kinsoku); // コンソールの禁則文字を設定
}
