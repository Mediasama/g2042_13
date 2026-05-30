local NewbieManager = T(World, "NewbieManager")
local setting = require("common.setting")
local NewbieServer = require("script_server.newbie.newbie_server")
local FurShopConfig = T(Config, "FurShopConfig")
local areaConvertStr = {
  [Define.AreaStatus.OtherHouse] = "OtherHouse",
  [Define.AreaStatus.Business] = "Business",
  [Define.AreaStatus.Living] = "Living",
  [Define.AreaStatus.MyHouse] = "MyHouse",
  [Define.AreaStatus.PetShop] = "PetShop"
}

function NewbieManager:areaStatus(entity, areaStatus)
  if not (entity and entity:isValid() and entity.isPlayer and areaStatus) or entity:getIsFinishGuide() then
    return
  end
  NewbieServer.CheckGotoNextStep(entity, "EnterRegion", areaConvertStr[areaStatus])
end

function NewbieManager:changeStepByAreaStatus(entity, areaStatus)
  if not (entity and entity:isValid() and entity.isPlayer) or entity:getIsFinishGuide() then
    return
  end
  local curGuide = NewbieServer.CurGuide(entity)
  if curGuide and curGuide.cfg.step_strong_guide_cant_change_by_area then
    return
  end
  local undoStep
  local firstGuideStep = World.cfg.firstGuideStep
  if areaStatus ~= Define.AreaStatus.Living and areaStatus ~= Define.AreaStatus.MyHouse then
    undoStep = self:findNextUndoStep(entity, firstGuideStep.pet) or self:findNextUndoStep(entity, firstGuideStep.starting) or self:findNextUndoStep(entity, firstGuideStep.ending)
  elseif areaStatus ~= Define.AreaStatus.Business and areaStatus ~= Define.AreaStatus.PetShop then
    undoStep = self:findNextUndoStep(entity, firstGuideStep.starting) or self:findNextUndoStep(entity, firstGuideStep.pet) or self:findNextUndoStep(entity, firstGuideStep.ending)
  end
  if curGuide and curGuide.step == undoStep then
    return
  end
  entity:setCurNewbieStep(undoStep)
end

Lib.subscribeEvent(Event.EVENT_FINISH_NEWBIE_STEP, function(player, step, step_also_finish)
  if player and player:isValid() and step then
    local needReport = not player:getIsFinishGuideStep(step)
    player:setFinishGuideStep(step)
    print("::::::::::::::::::::::::::::", step)
    for _, v in pairs(step_also_finish or {}) do
      player:setFinishGuideStep(v)
    end
    if needReport then
      player:reportGuideStepOver(step)
    end
  end
end)

function NewbieManager:findNextStep(step)
  local newbieCfg = setting:fetch("guide", "myplugin/Guide_" .. step)
  return newbieCfg.next_step
end

function NewbieManager:findNextUndoStep(player, step)
  local finishList = player:getFinishGuideList()
  while step and finishList[step] do
    step = self:findNextStep(step)
  end
  return step
end

function NewbieManager:editObjectAction(player, action, params)
  if not (player and player:isValid() and action) or type(action) ~= "string" then
    return
  end
  NewbieServer.CheckGotoNextStep(player, action, params.fullName)
end

function NewbieManager:enterMap(entity, map)
  if not (entity and entity:isValid() and entity.isPlayer) or entity:getIsFinishGuide() then
    return
  end
  local subKey = map.name
  local map_id = map.id
  local homeMapId = entity:getHouseObjId("homeMap")
  if map_id == homeMapId then
    subKey = "self_house"
  end
  NewbieServer.CheckGotoNextStep(entity, "EnterMap", subKey)
end

function NewbieManager:buySuccess(entity, fullName, csv)
  if not (entity and entity:isValid() and entity.isPlayer) or entity:getIsFinishGuide() then
    return
  end
  if fullName then
    local shopCfgPacket = {}
    if csv then
      shopCfgPacket = {csv = csv}
    end
    local cfg = Shop.Cfg(fullName, entity, shopCfgPacket)
    local subKey = tostring(fullName)
    if cfg.buyEgg then
      subKey = "buyEgg"
    elseif FurShopConfig:getCfgById(fullName) then
      subKey = "buyFur"
    end
    NewbieServer.CheckSaveStep(entity, "BuySuccess", subKey)
    NewbieServer.CheckGotoNextStep(entity, "BuySuccess", subKey)
  end
end

function NewbieManager:finishReleaseStatus(entity, status)
  if not (entity and entity:isValid() and entity.isPlayer and status) or entity:getIsFinishGuide() then
    return
  end
  NewbieServer.CheckGotoNextStep(entity, "ReleaseStatus", "release_" .. status)
end

function NewbieManager:finishSpecial(entity, key)
  if not (entity and entity:isValid() and entity.isPlayer and key) or entity:getIsFinishGuide() then
    return
  end
  NewbieServer.CheckSaveStep(entity, "Special", key)
  NewbieServer.CheckGotoNextStep(entity, "Special", key)
end
