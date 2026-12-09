s_medal_system <- null;

function init_medal_system()
{
  s_medal_system = MedalSystem();

  if ( ::util_is_medal_system_support() && s_medal_system.isAvailable() ) {
    printf("medal system initialize start.\n");
    local config = ::util_load_psb_get_by_instance( conv_path(CONFIG_TITLE_MEDAL_SYSTEM_PATH, ::get_package_dev_id() ) );

    s_medal_system.Initialize( config );

    s_medal_system.StartCheckRequiredSize();
    local result;
    do {
      result = s_medal_system.WaitCheckRequiredSize();
      wait(0);
    } while (null == result);
    if (typeof result == "integer" && result > 0) {
      check_free_disk_space(result);
    }

    s_medal_system.Install();
  }
}	

function set_medal_system_emulator()
{
  if ( ::util_is_medal_system_support() ) {
    local title_prof = ::get_current_title_prof();
    s_medal_system.SetEmulator(::g_emu_task, title_prof.title.dev_name);
    if ( "notify_position" in title_prof ) {
      s_medal_system.setNotifyPosition(title_prof["notify_position"]);
    }
  }
}

function set_medal_system_game_version(_game_version)
{
  if ( ::util_is_medal_system_support() ) {
    s_medal_system.SetGameVersion(_game_version);
  }
}

// ----

// タイトル間でも共通かつゲームに跨って永続的に有効な実績管理情報をsave用structにコピー
function get_medal_system_common_work_to(_array)
{
  if ( ::util_is_medal_system_support() ) {
    local medalsystem_work = s_medal_system.GetCommonWork();
    for (local no = 0; no < _array.len(); no++) {
      _array[no] = medalsystem_work[no];
    }
  }
}

// タイトル間でも共通かつゲームに跨って永続的に有効な実績管理情報をシステムに反映
function set_medal_system_common_work_from(_array)
{
  if ( ::util_is_medal_system_support() ) {
    for (local no = 0; no < _array.len(); no++) {
      s_medal_system.SetCommonWork(no, _array[no]);
    }
  }
}

// ゲームに跨って永続的に有効な実績管理情報をsave用structにコピー
function get_medal_system_backup_work_to(_array)
{
  if ( ::util_is_medal_system_support() ) {
    local medalsystem_work = s_medal_system.GetBackupWork();
    for (local no = 0; no < _array.len(); no++) {
      _array[no] = medalsystem_work[no];
    }
  }
}

// ゲームに跨って永続的に有効な実績管理情報をシステムに反映
function set_medal_system_backup_work_from(_array)
{
  if ( ::util_is_medal_system_support() ) {
    for (local no = 0; no < _array.len(); no++) {
      s_medal_system.SetBackupWork(no, _array[no]);
    }
  }
}

// 1ゲームのみ有効な実績管理情報をsave用structにコピー
function get_medal_system_1game_work_to(_array)
{
  if ( ::util_is_medal_system_support() ) {
    local medalsystem_work = s_medal_system.GetMemoryWork();
    for (local no = 0; no < _array.len(); no++) {
      _array[no] = medalsystem_work[no];
    }
  }
}

// 1ゲームのみ有効な実績管理情報をsave用structからシステムに反映
function set_medal_system_1game_work_from(_array)
{
  if ( ::util_is_medal_system_support() ) {
    for (local no = 0; no < _array.len(); no++) {
      s_medal_system.SetMemoryWork(no, _array[no]);
    }
  }
}

function set_medal_system_prohibit_give(_prohibit)
{
  s_medal_system.SetProhibitGive(_prohibit);
}

function resume_medal_system_check()
{
  s_medal_system.ResumeCheck();
}

function suspend_medal_system_check()
{
  s_medal_system.SuspendCheck();
}

function is_running_medal_system_check()
{
  return s_medal_system.isRunningCheck();
}

function show_medal_system_profile()
{
  s_medal_system.showProfile();
}

function set_medal_system_gamemode(_presence_id)
{
  if ( ::util_is_medal_system_support() ) {
    s_medal_system.setGameMode(_presence_id);
  }
}

s_medal_system_presence <- null;
s_medal_system_presence_context_value <- {};

function set_medal_system_presence(_presence_id, _player_index = null)
{
  if ( ::util_is_medal_system_support() ) {
    if (null == _player_index) {
      s_medal_system.setPresence(_presence_id);
      s_medal_system_presence = _presence_id;
    }
    else
      s_medal_system.setPresence(_presence_id, _player_index);
  }
}

function set_medal_system_context(_context_value_presence_id, _context_type, _player_index = null)
{
  if ( ::util_is_medal_system_support() ) {
    if (null == _player_index) {
      s_medal_system.setContext(_context_value_presence_id, _context_type);
      s_medal_system_presence_context_value[_context_type] <- _context_value_presence_id;
    }
    else
      s_medal_system.setContext(_context_value_presence_id, _context_type, _player_index);
  }
}

class MedalSystemPresenceRegion extends Object {
  m_presence_last               = null;
  m_context_type                = null;
  m_presence_context_value_last = null;
  m_player_index                = null;

  constructor(_presence_id, _context_type = null, _context_value_presence_id = null, _player_index = null) {
    ::Object.constructor();

    m_presence_last = s_medal_system_presence;
    m_context_type  = _context_type;
    m_player_index  = _player_index;
    ::set_medal_system_presence(_presence_id, _player_index);
    if ( _context_type in s_medal_system_presence_context_value ) {
      m_presence_context_value_last = s_medal_system_presence_context_value[_context_type];
    }
    ::set_medal_system_context(_context_value_presence_id, _context_type, _player_index);
  }

  function destructor() {
    if ( m_presence_last ) {
      ::set_medal_system_presence(m_presence_last, m_player_index);
    }
    if ( m_presence_context_value_last ) {
      ::set_medal_system_context(m_presence_context_value_last, m_context_type, m_player_index);
    }      
  }

};
