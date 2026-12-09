//----------------------------------------------------------------------
// システムデータ管理クラス
//----------------------------------------------------------------------

const SYSTEMDATA_KEY_SETTING_GAME   = "_20_setting_game";
const SYSTEMDATA_KEY_SETTING_GAME_SETTING   = "_21_setting_game_setting";
const SYSTEMDATA_KEY_SETTING_GADGET = "_23_setting_gadget";
const SYSTEMDATA_KEY_SRAM_DATA      = "_92_sram_datas";

enum SystemDataCopyFromStructResult {
  UNINITIALIZED,  // 未初期化
  DIFFER_VERSION, // バージョンが違った
  SUCCESS,        // コピー成功
};

class SystemData {
  ss_param = null;

  dataStruct = null;	// [2]
  current = null;		// current^1 : 巻き戻し用バックアップのindex

  m_autosave_req = null;
  m_autosave_dialog = null;

  m_load_result = 0;

  m_title_prof = null;

  m_values = null;  

  constructor() {
    m_values = null;
  }

  //------------------------------
  // 初期化
  //------------------------------
  function init() {
    this._init();
    this.copy_to_backup_struct(); // タイトルのデータをバックアップ構造体にコピー
  }

  function _init() {
    m_title_prof = ::get_current_title_prof();

    local setting_screen_json_path = conv_path(CONFIG_SETTING_SCREEN_PATH);
    ss_param = ::util_load_config(setting_screen_json_path).param;
    // ----------------------------------------------------------------
    // "setting_screen.nut"のform差し替え関数を使用する
    // ----------------------------------------------------------------
    {
      ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_PATH) );
      ::util_load_script( conv_path(SCRIPT_SETTING_SCREEN_SYS_PATH) );
      ::update_emu_screen_info(::g_emu_task);
      ::setting_screen_init_subitem(ss_param);
    }

    // システムデータ構造体のインスタンスを生成（2つ分）
    local struct_system_path = conv_path(STRUCT_SYSTEMDATA_PATH);
    local psb = ::util_load_psb_get_by_instance(struct_system_path);
    dataStruct = [];
    dataStruct.append(Struct(psb));
    dataStruct.append(Struct(psb));
    current = 0;

    dataStruct[0].clear();
    dataStruct[1].clear();

    m_autosave_req = 0;

    // 初期化
    this._init_data_all();
    this._copy_data_all(current^1, current); // 巻き戻し用バックアップに退避
    if ( ::get_config_use_purchase_record() ) {
      this.set_data_purchase_record_myself();  // 自身の購入履歴をset
    }
  }

  //------------------------------
  // ユーザログイン時のオートロード、システムデータ作成
  //------------------------------
  function login_game_start(_start_pad_id = null, _skip_init_data = false) {
    ::clear_systemdata_backup_struct();

    if ( !_skip_init_data ) {
      if ( !::isDebugBuild() ) {
        this.init_all_title();      // 初期化した全タイトル分のデータをバックアップ構造体にコピー
      }
      this.reset_data_all();
    }

    this.copy_to_backup_struct(); // とりあえずカレントタイトルの初期化したデータをバックアップ構造体にコピー

    ::login_backup_specdepend(_start_pad_id, _skip_init_data); // specによってはここでシステムセーブデータ作成

    if ( !_skip_init_data ) {
      local result = this.init_autoload(_start_pad_id); // システムデータautoloadを試みる
      this.recorrect_all(true);
      this.init_save_check( result );
    }
  }

  //------------------------------
  // オートロードによる初期化
  //------------------------------
  function init_autoload(_start_pad_id = null) {

    // ストレージからロードしてみる
    local res = this.ExecAutoload();	// 起動時オートロード
    if (res) {
      // ロード成功、load処理の最後で反映処理済み
    }
    else {
      this.update_system_all();
      this.complete_all();
    }
    ::request_re_init_emulator(); // タイトル画面ありではエミュレータの初期化がロードの前なので、ここで発行する

    return res;
  }

  //------------------------------
  // 初期化時のオートロード結果に合わせたセーブチェック
  //------------------------------
  function init_save_check(res) {

    local is_title_first_boot = (0 == (res & SystemDataOpeBitFlag.TITLE)); // 初回起動か

    if ( is_title_first_boot
         && !::util_is_exist_title_screen()
         && ::util_is_use_3dmode()
         && System.getStereo3DAvailable() ) {
      // 3D対応タイトル初回起動時に確認ダイアログ
      local is_3d_on = confirm_dialog("NoticeMsg__CONFIRM_CHANGE_3D_DISPLAY_MODE");
      this.get_value(SystemDataValueIndex.SETTING_SCREEN).set_3d_mode_default(is_3d_on) ;
      this.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system(true);
    }

    local bAutoSave = false;
    // 新規にセーブデータを保存する？
    if (res != SystemDataOpeBitFlag.BOTH) {
      printf("save new title systemdata\n"); 

    if (::g_menu_savedata_create) {
      ::g_menu_savedata_create.init();
      ::g_menu_savedata_create.open(3, null); // make_savedata表示 開始
    }

      this.TryAutosave(true);
      bAutoSave = true;
    }

    // セーブデータがあった場合でも、このタイトルが初起動なら
    // オートセーブ発動。
    if (bAutoSave == false) {
      if ( this.is_change_data_all() ) {
        this.TryAutosave(true);
        bAutoSave = true;
      }
    }

    this._clear_load_result();
  }

//システムデータロード直後にセッティングクリアダイアログ
  function boot_setting_reset_check() {
//    if (!(g_input.key(KEY.L) && g_input.key(KEY.R) && g_input.key(KEY.L2) && g_input.key(KEY.R2))) return;
//意味が分からないが4ボタン同時押しチェックができない
    if (!(g_input.key(KEY.L) && g_input.key(KEY.R) && g_input.key(KEY.START))) return;
//    if (!(g_input.key(KEY.L2) && g_input.key(KEY.R2))) return;

//  if (::motion_dialog_confirm(::DIALOG_NORMAL_SETTING_RESET) ) {
    if (!::motion_dialog_confirm(15)) return;

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_ETC).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).init();
//コントローラの即時反映
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_PAD).update_system();

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).init();
//画面ローテートの即時反映
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SCREEN).update_system();

    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SOUND).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SAVEDATA).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_NETWORK).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME).init();
    ::g_systemdata.get_value(SystemDataValueIndex.BACKUP_FLAGS).init();
    ::g_systemdata.get_value(SystemDataValueIndex.WINDOW_INFO).init();
    ::g_systemdata.get_value(SystemDataValueIndex.WORK_MEDAL).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GADGET).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SRAM_DATA).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_SYSTEM_SETTING).init();
    ::g_systemdata.get_value(SystemDataValueIndex.SETTING_GAME_SETTING).init();

    ::g_systemdata.copy_to_backup_struct();
    ::g_systemdata.TryAutosave(true);
  }

  //------------------------------
  // 強制的にオートセーブをOFFにする
  //------------------------------
  function force_autosave_off() {
    this._autosave_error_off();
    this.update_system_all();
  }

  //------------------------------
  // 各種値管理クラス取得
  //------------------------------
  function get_value(_index) {
    return m_values[_index];
  }

  //------------------------------
  // 初期化した全タイトル分のデータをバックアップ構造体にコピー
  //------------------------------
  function init_all_title() {
    local current_dev_id = ::get_current_title_dev_id();
    local dev_id_list = [];
    local dev_name_list = ::get_package_title_dev_name_list();
    for (local no = 0; no < dev_name_list.len(); no++) {
      local dev_id = ::get_title_dev_id(dev_name_list[no]);
      if (dev_id == current_dev_id) 
        dev_id_list.append(dev_id); // currentのdev_idが変化しないように、最後に初期化
      else
        dev_id_list.insert(0, dev_id);
    }
    for (local no = 0; no < dev_id_list.len(); no++) {
      ::set_current_title_dev_id(dev_id_list[no]);
      this._init();
      this.copy_to_backup_struct(); // タイトルのデータをバックアップ構造体にコピー
    }
  }

  //------------------------------
  // タイトル切替
  //------------------------------
  function change_title(_dev_id) {

    this.copy_to_backup_struct(); // 古いタイトルのデータをバックアップ構造体に保存

    ::set_current_title_dev_id(_dev_id);
    ::util_set_system_3d_mode(M2Epi3DMode.NONE); // XXX screen関連計算のためsystemdata初期化の前に戻しておく

    this._init();

    local copy_result = this.copy_from_backup_struct(); // 新しいタイトルのデータをバックアップ構造体からコピー
    this.complete_all();
    this.get_value(SystemDataValueIndex.BACKUP_FLAGS).set_last_dev_id(_dev_id); // 最後に遊んだタイトルを変更
    if ( SystemDataCopyFromStructResult.SUCCESS != copy_result ) {
      this.copy_to_backup_struct(); // 未初期化やバージョン違いの場合、初期化した新しいタイトルのデータをバックアップ構造体にコピー
      this.TryAutosave(true);
    }
  }

  // (エラーによる) AUTOSAVE : OFF 
  function _autosave_error_off() {
    local w_current = current;
    this.set_data_setting_savedata__autosave(false);
    current = current ^ 1;
    this.set_data_setting_savedata__autosave(false);
    current = w_current;
  }

  // データ 初期化 （ALL）
  function _init_data_all() {
    m_values = [];
    for (local no = 0; no < SystemDataValueIndex.ENUM_MAX_NUM; no++) {
      m_values.append(null);
    }
    local tables = [
                    { index = SystemDataValueIndex.SETTING_ETC,      name = SystemDataSettingEtc,       key = "_05_setting_etc"}, // ゲームバージョン初期値を決定するため一番最初
                    { index = SystemDataValueIndex.SETTING_PAD,      name = SystemDataSettingPad,       key = "_01_setting_pad"},
                    { index = SystemDataValueIndex.SETTING_SCREEN,   name = SystemDataSettingScreen,    key = "_02_setting_screen"},
                    { index = SystemDataValueIndex.SETTING_SOUND,    name = SystemDataSettingSound,     key = "_03_setting_sound"},
                    { index = SystemDataValueIndex.SETTING_SAVEDATA, name = SystemDataSettingSaveData,  key = "_04_setting_savedata"},
                    { index = SystemDataValueIndex.SETTING_NETWORK,  name = SystemDataSettingNetwork,   key = "_10_setting_network"},
                    { index = SystemDataValueIndex.SETTING_GAME,     name = SystemDataSettingGame,      key = SYSTEMDATA_KEY_SETTING_GAME},
                    { index = SystemDataValueIndex.BACKUP_FLAGS,     name = SystemDataBackupFlags,      key = "_06_backup_flags"},
                    { index = SystemDataValueIndex.WINDOW_INFO,      name = SystemDataWindowInfo,       key = "_07_window_info"},
                    { index = SystemDataValueIndex.WORK_MEDAL,       name = SystemDataWorkMedal,        key = "_11_medal_system"},
                    { index = SystemDataValueIndex.SETTING_GADGET,   name = SystemDataSettingGadget,    key = SYSTEMDATA_KEY_SETTING_GADGET},
                    { index = SystemDataValueIndex.SRAM_DATA,        name = SystemDataSramData,         key = SYSTEMDATA_KEY_SRAM_DATA},

                    { index = SystemDataValueIndex.SETTING_SYSTEM_SETTING, name = SystemDataSettingSystemSetting, key = "_12_setting_system_setting"},
                    { index = SystemDataValueIndex.SETTING_GAME_SETTING,   name = SystemDataSettingGameSetting,   key = SYSTEMDATA_KEY_SETTING_GAME_SETTING},
                    { index = SystemDataValueIndex.WORK_HISTORY,       name = SystemDataWorkHistory,        key = "_24_battle_history"},
                    { index = SystemDataValueIndex.WORK_RANKING,       name = SystemDataWorkRanking,        key = "_25_local_ranking"},
                    ];
    if ( ::get_config_use_purchase_record() ) {
      tables.append({ index = SystemDataValueIndex.PURCHASE_RECORD,  name = SystemDataPurchaseRecord,   key = "_09_purchase_record"});
    }

    for (local no = 0; no < tables.len(); no++) {
      m_values[ tables[no]["index"] ] = tables[no]["name"](this, this._get_data(0), this._get_data(1), tables[no]["key"]);
      m_values[ tables[no]["index"] ].init();
    }
  }

  // データ 補正 （ALL）
  function _correct_struct_all(_struct_value) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].correct(_struct_value);
      }
    }
  }

  // データ コピー （ALL）
  function _copy_data_all(index_dst, index_src) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].copy(index_dst, index_src);
      }
    }
  }
  function _copy_struct_all(struct_dst, struct_src, filter) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].copy_struct(struct_dst, struct_src, filter);
      }
    }
  }

  //------------------------------
  // データ 変更チェック
  //------------------------------
  function is_change_data_all() {
    local res = 0;
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        res = res | m_values[no].is_change();
      }
    }
    return res;
  }

  //------------------------------
  // データ 巻き戻し （ALL）
  //------------------------------
  function rollback_data_all(bUpdateSystem = false) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].rollback(bUpdateSystem);
      }
    }
  }

  //------------------------------
  // データ リセット
  //------------------------------
  function reset_data_all(bUpdateSystem = false) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].reset(bUpdateSystem);
      }
    }
  }

  //------------------------------
  // 設定処理の完了
  //------------------------------
  function complete_all(bUpdateSystem = false) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].complete(bUpdateSystem);
      }
    }
  }

  //------------------------------
  // システムに反映
  //------------------------------
  function update_system_all() {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].update_system();
      }
    }
  }

  //------------------------------
  // システムから状態を取得
  //------------------------------
  function capture_system_all() {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].capture_system();
      }
    }
  }

  //------------------------------
  // 再補正 （ALL）
  //------------------------------
  function recorrect_all(bUpdateSystem = false) {
    for (local no = 0; no < m_values.len(); no++) {
      if ( m_values[no] ) {
        m_values[no].recorrect(bUpdateSystem);
      }
    }
  }


  //------------------------------
  // データ Set/Get （セーブデータ設定）
  //------------------------------
  function set_data_setting_savedata__autosave(autosave) {
    m_values[SystemDataValueIndex.SETTING_SAVEDATA].set_autosave(autosave);
  }
  function get_data_setting_savedata__autosave() 
  {
    return m_values[SystemDataValueIndex.SETTING_SAVEDATA].get_autosave();
  }

  function set_data_setting_savedata__emu_buram(emu_buram) {
    m_values[SystemDataValueIndex.SETTING_SAVEDATA].set_emu_buram(emu_buram);
  }
  function get_data_setting_savedata__emu_buram() 
  {
    return m_values[SystemDataValueIndex.SETTING_SAVEDATA].get_emu_buram();
  }

  function set_data_setting_savedata__replay_record_time_index(replay_record_time_index) {
    m_values[SystemDataValueIndex.SETTING_SAVEDATA].set_replay_record_time_index(replay_record_time_index);
  }
  function get_data_setting_savedata__replay_record_time_index() 
  {
    return m_values[SystemDataValueIndex.SETTING_SAVEDATA].get_replay_record_time_index();
  }
  function get_data_setting_savedata__replay_record_time() 
  {
    return m_values[SystemDataValueIndex.SETTING_SAVEDATA].get_replay_record_time();
  }

  function set_data_setting_savedata__record_replay(record_replay) {
    m_values[SystemDataValueIndex.SETTING_SAVEDATA].set_record_replay(record_replay);
  }
  function get_data_setting_savedata__record_replay() {
    return m_values[SystemDataValueIndex.SETTING_SAVEDATA].get_record_replay();
  }

//リプレイのオートセーブ、ひとまずリプレイセーブするか
  function set_data_setting_system_setting__replay_auto_save(_v) {
    m_values[SystemDataValueIndex.SETTING_SYSTEM_SETTING].set_replay_auto(_v);
  }
  function get_data_setting_system_setting__replay_auto_save() {
    return m_values[SystemDataValueIndex.SETTING_SYSTEM_SETTING].get_replay_auto();
  }

  //------------------------------
  // データ Set/Get （その他設定）
  //------------------------------
  function set_data_setting_etc__menu_bypass(menu_bypass) {
    m_values[SystemDataValueIndex.SETTING_ETC].set_menu_bypass(menu_bypass);
  }
  function get_data_setting_etc__menu_bypass() {
    return m_values[SystemDataValueIndex.SETTING_ETC].get_menu_bypass();
  }

  function set_data_setting_etc__org_bug_emulate(org_bug_emulate) {
    m_values[SystemDataValueIndex.SETTING_ETC].set_org_bug_emulate(org_bug_emulate);
  }
  function get_data_setting_etc__org_bug_emulate() {
    return m_values[SystemDataValueIndex.SETTING_ETC].get_org_bug_emulate();
  }

  function set_data_setting_etc__game_regionTag(regionTag) {
    m_values[SystemDataValueIndex.SETTING_ETC].set_game_regionTag(regionTag);
  }
  function get_data_setting_etc__game_regionTag() {
    return m_values[SystemDataValueIndex.SETTING_ETC].get_game_regionTag();
  }

  function set_data_setting_etc__nosey_normal_mode(nosey_normal_mode) {
    m_values[SystemDataValueIndex.SETTING_ETC].set_nosey_normal_mode(nosey_normal_mode);
  }
  function get_data_setting_etc__nosey_normal_mode() {
    return m_values[SystemDataValueIndex.SETTING_ETC].get_nosey_normal_mode();
  }

  //------------------------------
  // データ Set/Get （購入履歴）
  //------------------------------
  function set_data_purchase_record_myself() {
    if ( ::is_package_containing_multi_title() ) {
      // XXX 複数パックに含まれるdev_idをすべて購入セット
      local title_list = ::get_package_title_dev_name_list();
      for (local no = 0; no < title_list.len(); no++) {
        local dev_id = ::get_title_dev_id( title_list[no] );
        m_values[SystemDataValueIndex.PURCHASE_RECORD].set(dev_id);
      }
    }
    else {
      local dev_id = this._get_dev_id_myself();
      m_values[SystemDataValueIndex.PURCHASE_RECORD].set(dev_id);
    }
  }
  function get_data_purchase_record_myself() {
    if ( ::is_package_containing_multi_title() ) {
      local result = false;
      local title_list = ::get_package_title_dev_name_list();
      for (local no = 0; no < title_list.len(); no++) {
        local dev_id = ::get_title_dev_id( title_list[no] );
        if (m_values[SystemDataValueIndex.PURCHASE_RECORD].get(dev_id))
          result = true;
      }
      return result;
    }
    else {
      local dev_id = this._get_dev_id_myself();
      return m_values[SystemDataValueIndex.PURCHASE_RECORD].get(dev_id);
    }
  }
  function _get_dev_id_myself() {
    return ::get_package_dev_id();
  }
  function get_data_purchase_record(_dev_id) {
    return m_values[SystemDataValueIndex.PURCHASE_RECORD].get(_dev_id);
  }

  //--

  function get_wallpaper_config() {
//m2engageのwallpaperを使えるように、タイトルプロフで判定
    if ("use_wallpaper" in m_title_prof && m_title_prof.use_wallpaper)
      return m_title_prof.wallpaper;
    else
      return null;
  }

  function get_wallpaper_num(_secret_opened) {
//m2engageのwallpaperを使えるように、タイトルプロフで判定
    if (!("use_wallpaper" in m_title_prof && m_title_prof.use_wallpaper)) return 0;

    local num        = 1; // XXX +1 はsystemデフォBGの分
    local secret_num = 0;
    local config = this.get_wallpaper_config();
    if (typeof config.max_num == "integer") {
      num += config.max_num;
      if ("secret_num" in config) {
        secret_num = config.secret_num;
      }
    }
    else if (typeof config.max_num == "table") {
      local packageRegion = get_package_regionTag();
      local table = config.max_num[packageRegion];
      num += table["list"].len();
      if ( "secret_num" in table ) {
        secret_num = table.secret_num;
      }
    }

    if ( !_secret_opened ) {
      num -= secret_num;
    }

    return num;
  }

  function get_wallpaper_filename(index) {
    local config  = this.get_wallpaper_config();
    local filename_form = config.datafile.slice(0);
    if (typeof config.max_num == "table") {
      local packageRegion = get_package_regionTag();
      local table = config.max_num[packageRegion];
      if (index > 0) {
        index = table["list"][index-1];
      }
    }
    return format(filename_form, index);
  }

  function _get_data(_index) {
    return dataStruct[_index]["root"]["data"];
  }

};

// ----

class SystemDataValue {
  m_parent = null;
  m_data = null;
  m_field = null;
  m_ope_bit_flag_common         = null;
  m_ope_bit_flag_common_of_both = null;

  constructor(_parent, _data0, _data1, _field) {
    m_parent = _parent.weakref();
    m_data = [];
    m_data.append(_data0);
    m_data.append(_data1);
    m_field = _field;
    m_ope_bit_flag_common         = SystemDataOpeBitFlag.COMMON;
    m_ope_bit_flag_common_of_both = SystemDataOpeBitFlag.COMMON;
    if ( !::is_package_use_common_save_data() ) {
      // 共通セーブなし動作時は、すべてタイトル固有データとみなす
      m_ope_bit_flag_common         = SystemDataOpeBitFlag.TITLE;
      m_ope_bit_flag_common_of_both = SystemDataOpeBitFlag.TITLE;
    }
    local title_item = ::get_title_item( ::get_package_dev_id() );
    if (title_item != null && ("common_of_both_is_title" in title_item) && title_item["common_of_both_is_title"]) {
      m_ope_bit_flag_common_of_both = SystemDataOpeBitFlag.TITLE; // 共通必須でない共通データをすべてタイトル固有データとみなす
    }
  }

  // ---- 継承用
  function init(param = null);
  function correct_struct_value(_struct_value);
  function copy_struct_value(data_dst, data_src, filter);
  function is_change();
  function update_system(_param = null);
  function capture_system() {
  }

  function reset(_is_update_system = false, param = null) {
    this.init(param);
    if (_is_update_system) {
      this.update_system();
    }
  }
  function recorrect(_is_update_system = false) {
    this.correct( m_data[m_parent.current] );
    if (_is_update_system) {
      this.update_system();
    }
  }
  function rollback(_is_update_system = false) {
    this.copy(m_parent.current, m_parent.current^1); // 巻き戻し用バックアップから復元
    if (_is_update_system) {
      this.update_system();
    }
  }
  function complete(_is_update_system = false) {
    this.copy(m_parent.current^1, m_parent.current); // 巻き戻し用バックアップに保存
    if (_is_update_system) {
      this.update_system();
    }
  }

  // ----
  function correct(_struct_value) {
    this.correct_struct_value(_struct_value[m_field]);
  }

  function copy(index_dst, index_src) {
    this.copy_struct_value(m_data[index_dst][m_field], m_data[index_src][m_field], SystemDataOpeBitFlag.BOTH);
  }

  function copy_struct(data_dst, data_src, filter) {
    this.copy_struct_value(data_dst[m_field], data_src[m_field], filter);
  }

  // ----

  function get_current_data() {
    local data = m_data[m_parent.current][m_field];
    return data;
  }

  function get_backup_data() {
    local data = m_data[m_parent.current^1][m_field];
    return data;
  }

  function get_data(_index) {
    local data = m_data[_index][m_field];
    return data;
  }

  function Bool2Index(val){
    local res = 0;
    if (val) 
      res = 1;
    return res;
  }

  function Index2Bool(val) {
    local res = 0;//false;
    if (val)
      res = 1;//true;
    return res;
  }

  function CheckBool(val) {
    return (val == 0 || val == 1);
  }

  function ForcedBool(val) {
    local res = val;
    if ((typeof val) == "integer") {
      res = Index2Bool(val);
    }
    else {
      res = val.tonumber();
      if (res) 
        res = 1;//true;
      else     
        res = 0;//false;
    }
    return res;
  }

  function CheckIndex(val) {
    return ((typeof val) == "integer");
  }

  function ForcedIndex(val) {
    return val.tonumber();
  }

  function ClipIndex(val, min_val, max_val) {
    if (val < min_val) 
      val = min_val;
    if (val > max_val) 
      val = max_val;
    return val;
  }

  function CheckString(val) {
    return ((typeof val) == "string");
  }

  // COMMONのみに置けるもののフラグ(通常はCOMMONだが、共通データなし動作時にはTITLEになる)
  function ope_bit_flag_common() {
    return m_ope_bit_flag_common_of_both;
  }

  // TITLEとCOMMONどちらにも置けるが、共通と見なすもののフラグ(通常はCOMMONだが、package.profの定義でTITLEにもできる)
  function ope_bit_flag_common_of_both() {
    return m_ope_bit_flag_common_of_both;
  }
};
