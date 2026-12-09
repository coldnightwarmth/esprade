// ----

// インタフェースはspec間共通

function SystemEtc::isSupportInvite()
{
  return false;
}

function SystemEtc::isSupportBackup()
{
  return true;
}

function SystemEtc::isSupportMovieRecordAndUpload()
{
  return false;
}

function SystemEtc::isSupportImageCaptureAndUpload()
{
  return false;
}

function SystemEtc::isEconomyMemory()
{
  return false;
}

function SystemEtc::isSafeScreenBoundsMust()
{
  return false;
}

function SystemEtc::isSupportMultiView()
{
  return false;
}

function SystemEtc::isEnableChangeControllerId()
{
  return false;
}

function SystemEtc::isExistPrimaryController()
{
  return false;
}

function SystemEtc::isNeedExchangeCircleAndCrossButtonLayout()
{
  return false;
}

function SystemEtc::isShowEsrbLogo()
{
  return false;
}

function SystemEtc::isShowWarning3DLogoBeforeNoCopy()
{
  return false;
}

function SystemEtc::isAllowIgnoreLogoDispMustTime()
{
  return false;
}

function SystemEtc::isManualRegionWorldCommon()
{
  return false;
}

function SystemEtc::hasReplayChildMenu()
{
  return false;
}

// --

function check_bypass(can_menu_bypass, can_boot_attr=true)
{
  return false;
}

function create_layer_folders()
{
  ::util_create_layerFolders();
}

// ----
