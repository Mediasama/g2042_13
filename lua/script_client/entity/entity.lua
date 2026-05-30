local BuiltinGameManager = T(World, "BuiltinGameManager")

function Entity:getPetClickInteractionValue()
  return self.petClickInteractionValue
end

function Entity:canGiveLike()
  return Me:checkCanLike(self:getOwnerUserId())
end

function Entity:isPetInteractWithFurniture()
  local furniture = World.CurWorld:getEntity(self.rideOnId)
  if not furniture or not furniture:isValid() then
    return false
  end
  return furniture:cfg().interactType == Define.InteractType.ForPet
end

function Entity:isPetCanBeUpgraded()
  local owner = self:owner()
  if not owner or not owner:isValid() then
    return false
  end
  local petData = owner:getPetDataByPetId(owner:getCurCarryPetId())
  if not petData then
    return false
  end
  return petData.canUpgraded
end

function Entity:setBuiltinGameType(gameType)
  self:data("main").builtinGame = gameType
end

function Entity:getBuiltinGame()
  local gameType = self:data("main").builtinGame
  return BuiltinGameManager:getBuiltinGame(gameType)
end

local function updateEdgeColor(objID)
  local entity = World.CurWorld:getEntity(objID)
  if not entity or not entity:cfg().edgeConfig then
    return
  end
  local edgeCfg = entity:cfg().edgeConfig
  entity.edgeColorTimer = entity:timer(20, function()
    local distance = Lib.getPosDistance(entity:getPosition(), Me:getPosition())
    if distance < edgeCfg.distance and Me:prop("decorating") <= 0 then
      entity:setEdgeWithDepth(true, edgeCfg.color, edgeCfg.lineWidth or 0.035)
    else
      entity:setEdgeWithDepth(false, edgeCfg.color)
    end
    return true
  end)
end

local function updateHouseShowName(objID)
  local entity = World.CurWorld:getEntity(objID)
  if not entity or entity:cfg().entityType ~= Define.EntityType.OutSideHouse then
    return
  end
  entity.lastHideName = nil
  entity:timer(20, function()
    local distance = Lib.getPosDistance(entity:getPosition(), Me:getPosition())
    if distance < entity:cfg().showNameDistance then
      entity.hideName = nil
    else
      entity.hideName = true
    end
    if entity.lastHideName ~= entity.hideName then
      entity.lastHideName = entity.hideName
      entity:updateShowName()
    end
    return true
  end)
end

Lib.subscribeEvent(Event.EVENT_ENTITY_SPAWN, function(objID)
  updateEdgeColor(objID)
  updateHouseShowName(objID)
end)
local EngineAddClientBuff = EntityClient.addClientBuff

function EntityClient:addClientBuff(name, id, time, from)
  local cfg = Entity.BuffCfg(name)
  for _, nm in ipairs(cfg.avoidBuff or {}) do
    if not nm:find("/") then
      nm = cfg.plugin .. "/" .. nm
    end
    if self:getTypeBuff("fullName", nm) then
      return nil
    end
  end
  for _, nm in ipairs(cfg.removeBuff or {}) do
    if not nm:find("/") then
      nm = cfg.plugin .. "/" .. nm
    end
    local buff = self:getTypeBuff("fullName", nm)
    if buff then
      self:removeClientBuff(buff)
    end
  end
  local buff = EngineAddClientBuff(self, name, id, time, from)
  if buff and time and 0 <= time then
    buff.timer = self:timer(time, EntityClient.removeClientBuff, self, buff)
  end
  return buff
end

local EngineRemoveClientBuff = EntityClient.removeClientBuff

function EntityClient:removeClientBuff(buff)
  if not buff or not buff.id then
    return
  end
  EngineRemoveClientBuff(self, buff)
end

local EngineUpdateShowName = EntityClient.updateShowName

function EntityClient:updateShowName()
  if self:cfg().entityType == Define.EntityType.Pet then
    local passengers = self:data("passengers")
    local entity = World.CurWorld:getEntity(self.rideOnId)
    if next(passengers) or entity and entity.isPlayer then
      self:setShowName("\n")
      return
    end
  end
  if self:cfg().entityType == Define.EntityType.OutSideHouse and self.hideName then
    self:setShowName("\n")
    return
  end
  EngineUpdateShowName(self)
end

function Entity.EntityProp:skateCamera(value, add, buff)
  if self.objID ~= Me.objID then
    return
  end
  if Me.skateCameraTimer then
    Me.skateCameraTimer()
  end
  if add then
    local oriVal = value.skateCameraDis
    local curVal = 0
    Me.skateCameraTimer = Me:lightTimer("111111skateCameraTimer", 1, function()
      if Me.rideOnId == 0 then
        Blockman.instance.gameSettings:setExtraCameraDistance(curVal)
      end
      if oriVal <= curVal then
        return false
      end
      curVal = curVal + 0.015
      return true
    end)
  else
    local curVal = value.skateCameraDis
    Me.skateCameraTimer = Me:lightTimer("111111skateCameraTimer", 1, function()
      if Me.rideOnId == 0 then
        Blockman.instance.gameSettings:setExtraCameraDistance(curVal)
      end
      if curVal <= 0 then
        return false
      end
      curVal = curVal - 0.015
      return true
    end)
  end
end
