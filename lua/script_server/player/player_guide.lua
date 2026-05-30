Player.GuideProp = {}
local genericFuncs = {}
local customFuncs = {}
local setting = require("common.setting")
local NewbieManager = T(World, "NewbieManager")
local StatusManager = T(World, "StatusManager")
local PetTaskConfig = T(Config, "PetTaskConfig")

local function teleportMapPos(player, toMap, toPos, toYaw, cameraYaw)
  toMap = toMap or "map001"
  if toMap == "self_house" then
    local manor = player:getManor()
    if not manor then
      return
    end
    manor:addGuest(player)
  else
    if not toPos then
      local doorCfg = setting:fetch("entity", "myplugin/door_to_" .. toMap)
      if doorCfg and doorCfg.enterEntityParams then
        local data = doorCfg.enterEntityParams
        toPos = data.pos
        toYaw = toYaw or data.yaw
        cameraYaw = cameraYaw or data.yaw
      end
    end
    if toPos then
      player:setMapPos(toMap, toPos, toYaw or 0, nil, nil, {
        yaw = cameraYaw or toYaw or 0
      })
    else
      Lib.logError("not input custom toPos and not find door_to_map", toMap)
    end
  end
end

function customFuncs.guideReleaseStatus(player, params)
  player:setGuideReleaseStatusSpeed(params.releaseSpeedSec)
  local pet = World.CurWorld:getEntity(player:getCurCarryPetObjId())
  if pet and params.status_taskId then
    StatusManager:add(pet, PetTaskConfig:getTaskDataById(params.status_taskId), true)
  end
end

function customFuncs.finishGuideReleaseStatus(player, params)
  player:setGuideReleaseStatusSpeed(nil)
end

function customFuncs.choosePhoneEffectGuide(player, params)
  NewbieManager:finishSpecial(player, "choosePhoneEffectGuide")
  player:delayCall(function()
    if player:getAreaStatus() == Define.AreaStatus[params.area] then
      NewbieManager:changeStepByAreaStatus(player, player:getAreaStatus())
    else
      player:setCurNewbieStep(params.step1)
    end
  end)
end

function customFuncs.checkExecutePhoneGuide(player, params)
  NewbieManager:finishSpecial(player, "checkExecutePhoneGuide")
  local finishGuideList = player:getFinishGuideList()
  player:delayCall(function()
    if finishGuideList[params.step1] then
      NewbieManager:changeStepByAreaStatus(player, player:getAreaStatus())
    else
      player:setCurNewbieStep(params.step1)
    end
  end)
end

function customFuncs.obtainHouseFund(player, params)
  if not params.startingFund or params.startingFund <= 0 then
    return
  end
  player:addCurrency("gold", params.startingFund, "guide_fund")
end

function genericFuncs.navigation(player, params)
  if (params.toMap ~= "self_house" and player.map.name == params.toMap or player.map.id == player:getHouseObjId("homeMap")) and params.toPos then
    player:face2Pos(params.toPos)
  end
  local data = params.timeout_delivery
  if not data or not next(data) then
    return
  end
  if not data.sec or data.sec <= 0 then
    return
  end
  player:data("main").guide_navigation = {
    sTime = os.time(),
    params = params
  }
end

function genericFuncs.close_navigation(player, params)
  player:data("main").guide_navigation = nil
end

function genericFuncs.forceTeleport(player, params)
  teleportMapPos(player, params.toMap, params.toPos, params.toYaw)
end

local function findAndExecuteFunc(player, tab, name, args)
  if not tab[name] then
    return
  end
  tab[name](player, args)
end

function Player.GuideProp:step_func(funcName, params)
  for k, v in pairs(params or {}) do
    findAndExecuteFunc(self, genericFuncs, k, v)
  end
  findAndExecuteFunc(self, customFuncs, funcName, params)
end

function Player.GuideProp:step_end_func(funcName, endParams, params)
  for k, v in pairs(params or {}) do
    findAndExecuteFunc(self, genericFuncs, "close_" .. k, v)
  end
  for k, v in pairs(endParams or {}) do
    findAndExecuteFunc(self, genericFuncs, k, v)
  end
  findAndExecuteFunc(self, customFuncs, funcName, params)
end

function Player:executeFinishNewcomerStep()
  self:updateDailyGoldCoinTurntable()
end

function Player.GuideProp:jump2DecGuidePos(_)
  teleportMapPos(self, "self_house")
end

function Player.GuideProp:jump2PetGuidePos(_)
  teleportMapPos(self, "map_pet")
end

function Player.GuideProp:timeoutDelivery()
  if self:prop("decorating") > 0 then
    return
  end
  local data = self:data("main").guide_navigation
  if not (data and data.sTime) or not data.params then
    return
  end
  local timeout_params = data.params.timeout_delivery
  if os.time() - data.sTime < timeout_params.sec then
    return
  end
  local telData = timeout_params.teleport or {}
  teleportMapPos(self, telData.toMap or data.params.toMap, telData.toPos or data.params.toPos, telData.toYaw)
end
