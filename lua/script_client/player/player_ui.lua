local PetConfig = T(Config, "PetConfig")
local RandomPoolConfig = T(Config, "RandomPoolConfig")
local setting = require("common.setting")
local event = {}

function event.shopBtnClick()
  Me:showExpectation()
end

function event.giftBtnClick()
  Me:showExpectation()
end

function event.petBtnClick(node)
  UI:openWnd("openApplicationJumpAnimation", node, "petBag")
end

function event.signInBtnClick()
  UI:openWnd("g2042SignIn")
end

function event.photoBtnClick()
  UI:closeWnd("phone")
  if Me.cameraTimer then
    Me.cameraTimer()
  end
  Me.cameraTimer = Me:lightTimer("open_camera_close_photo", tonumber(World.cfg.phoneActionTime.play2Away), function()
    Me:startCameraMode()
  end)
end

function event.announceBtnClick()
  Me:showExpectation()
end

function event.homeBtnClick()
  local status = Me:getAreaStatus()
  if status == Define.AreaStatus.Business or status == Define.AreaStatus.OtherHouse or status == Define.AreaStatus.PetShop then
    Me:sendPacket({
      pid = "PortalToDoor"
    })
  else
    Me:sendPacket({
      pid = "PortalToBusiness"
    })
  end
end

function event.syntheticBtnClick()
  UI:openWnd("synthetic")
end

function event.guideBtnClick()
  UI:openWnd("guideLibrary")
end

function event.fragmentLotteryBtnClick()
  UI:openWnd("fragmentLottery")
end

function event.dailyTurntableBtnClick()
  UI:openWnd("dailyGoldCoinTurntable")
end

function event.friendBtnClick()
  UI:openWnd("friend")
end

function event.subscribeVipClick()
  Plugins.CallTargetPluginFunc("subscribe_vip", "UpdateSubscribeVipUIOpen", true)
end

function event.cardBtnClick()
  UI:openWnd("card")
end

function event.LimitTimeCombinedFunc()
  Plugins.CallTargetPluginFunc("limited_time_activity", "openLimitTimeCombinedWnd")
end

function event.LimitTimeSignalFunc()
  Plugins.CallTargetPluginFunc("limited_time_activity", "openLimitTimeSignalWnd")
end

function event.LimitTimeActivityFunc()
  Plugins.CallTargetPluginFunc("limited_time_activity", "openLimitTimeActivityWnd")
end

function Player:getPhoneBtnUIData(name)
  local uiPhoneData = setting:fetch("ui_config", "myplugin/phone")
  local data = Lib.copy(uiPhoneData)
  if not data[name] then
    Lib.LogError("Player:getPhoneBtnUIData: [", name, "] not found !!!")
    return nil
  end
  if data[name].touchCallBack then
    data[name].touchCallBack = event[data[name].touchCallBack]
  end
  return data[name]
end

function Player:getPetAtlasData(quality)
  local atlasCfgData = Lib.copy(PetConfig:getAllAtlasData())
  local atlasData = self:getAtlasData()
  local data = {}
  for _, cfgData in pairs(atlasCfgData) do
    for _, atlasId in pairs(atlasData) do
      if atlasId == cfgData.infoId then
        cfgData.got = true
      end
    end
    if quality == cfgData.quality then
      table.insert(data, cfgData)
    end
  end
  if not quality or quality == 0 then
    data = atlasCfgData
  end
  table.sort(data, function(a, b)
    return a.infoId < b.infoId
  end)
  return data
end

function Player:getPetRandomPoolAtlasData(poolType, showLevel)
  local pool = RandomPoolConfig:getPool(poolType)
  local ret = {}
  for _, v in pairs(pool or {}) do
    local petId = tonumber(v.subKey)
    local data = {
      petId = petId,
      got = true,
      normalIcon = PetConfig:getNormalIcon(petId, showLevel or 1),
      quality = PetConfig:getQualityById(petId)
    }
    table.insert(ret, data)
  end
  table.sort(ret, function(a, b)
    if a.quality > b.quality then
      return true
    elseif a.quality < b.quality then
      return false
    end
    return a.petId < b.petId
  end)
  return ret
end

function Player:getTotalPetNumByQuality(index)
  local num = 0
  local atlasCfgData = PetConfig:getAllAtlasData()
  for i, cfgData in pairs(atlasCfgData) do
    if cfgData.quality == index then
      num = num + 1
    end
  end
  return num
end

function Player:getCurrentPetNumByQuality(index)
  local num = 0
  local atlasData = self:getAtlasData()
  for _, infoId in pairs(atlasData) do
    if PetConfig:getQualityByInfoId(infoId) == index then
      num = num + 1
    end
  end
  return num
end

function Player:getCurDanceId()
  return UI:getWnd("dance"):getCurDance()
end

function Player:showCenterTip(args)
  UI:openWnd("centerTip", args)
end
