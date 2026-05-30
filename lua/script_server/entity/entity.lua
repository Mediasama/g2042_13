function EntityServer:setEntityName(name)
  self.name = name or ""
  
  local packet = {
    pid = "SetEntityName",
    objID = self.objID,
    name = self.name
  }
  self:sendPacketToTracking(packet, true)
end

function EntityServer.playAction(params)
  local entity = params.entity
  local target = params.target
  local actionName = params.actionName
  local actionTime = params.actionTime
  local includeSelf = params.includeSelf or false
  local packet = {
    pid = "EntityPlayAction",
    objID = entity.objID,
    action = actionName,
    time = actionTime
  }
  if target and target.isPlayer then
    target:sendPacket(packet)
  else
    entity:sendPacketToTracking(packet, includeSelf)
  end
end

function player_touchdown(entity)
  if entity.isPlayer then
    entity.isDropDown = true
    if entity.map.cfg.initPos then
      entity:setPos(entity.map.cfg.initPos, entity.map.cfg.initPos.yaw)
    elseif Plugins.CallTargetPluginFunc("party", "isParty") then
      local map = World.CurWorld:getMap("map_party")
      entity:setMapPos("map_party", map.cfg.initPos, map.cfg.initPos.yaw)
    else
      entity:setMapPos("map001", World.cfg.initPos)
    end
  end
end

function release_manor(platformUserId)
  Server.CurServer:releaseUserManor(platformUserId, "")
end

local function removeInteractionInfo(entity)
  if not entity.interactionBuff then
    return
  end
  entity:setInteractionId(0)
  entity:removeBuff(entity.interactionBuff)
  entity.interactionBuff = nil
  EntityServer.playAction({
    entity = entity,
    actionName = "idle",
    actionTime = 0,
    includeSelf = true
  })
end

function EntityServer:removeInteraction()
  local interactionId = self:getInteractionId()
  if interactionId ~= 0 then
    local target = World.CurWorld:getEntity(interactionId)
    if target and target:isValid() then
      removeInteractionInfo(target)
    end
  end
  removeInteractionInfo(self)
end

function EntityServer:onAIArrived()
  self:petInteractWithFurniture()
  self:petInteractWithPlayer()
end

function EntityServer:timeLineSkillEndRun()
  local timerLineData = self:data("skill").timerLineData or {}
  for _, list in pairs(timerLineData.buffList or {}) do
    if not list.endKeep then
      self:removeTypeBuff("fullName", list.buffName)
    end
  end
  timerLineData.buffList = {}
end

function EntityServer:setForceRotateYaw(targetYaw, forceTime)
  local function resetYaw(self)
    if self and self:isValid() and self.targetYaw then
      self:setRotationYaw(self.targetYaw)
      
      self.targetYaw = nil
    end
  end
  
  if self.tTimer then
    self.tTimer()
    self.tTimer = nil
    resetYaw(self)
  end
  local duration = 3
  local yaw = targetYaw / forceTime * duration
  self.targetYaw = self:getRotationYaw() + targetYaw
  self.forceTime = forceTime
  self.tTimer = self:timer(duration, function()
    if self.forceTime <= 0 then
      resetYaw(self)
      return false
    end
    self:setRotationYaw(self:getRotationYaw() + yaw)
    self:syncPosDelay(1)
    self.forceTime = self.forceTime - duration
    return true
  end)
end

local oldClearRide = Entity.clearRide

function Entity:clearRide()
  self:cancelPetStatus(true)
  oldClearRide(self)
end

local oldSetMapPos = EntityServer.setMapPos

function EntityServer:setMapPos(map, pos, yaw, pitch, canRide, cameraParam)
  if self.isPlayer then
    self:cancelPetStatus(self.isDropDown)
  end
  if self.rideOnId then
    local entity = World.CurWorld:getEntity(self.rideOnId)
    if entity and entity:isValid() and entity:cfg().entityType == Define.EntityType.Furniture then
      self:clearRide()
    end
  end
  cameraParam = cameraParam or {}
  if not cameraParam.pitch then
    cameraParam.pitch = World.cfg.cameraCfg.defaultPitch
  end
  oldSetMapPos(self, map, pos, yaw, pitch, canRide, cameraParam)
  if self.isPlayer and not self.isDropDown then
    self:resetPlayerRidingState(map, pos, yaw, pitch, canRide, cameraParam)
  end
  self.isDropDown = false
end

local EngineServeLeaveMap = EntityServer.leaveMap

function EntityServer:leaveMap()
  EngineServeLeaveMap(self)
  self:removeTypeBuff("leaveMapRemove", true)
end

function EntityServer:savePlatformClothes()
  self:setDefaultSkin(self:data("skin"))
end

local EngineRemoveBuff = EntityServer.removeBuff

function EntityServer:removeBuff(buff)
  if buff then
  end
  if not self:isValid() or not buff then
    Lib.logError("remove buff, errorlog", self:cfg().fullName)
    return
  end
  EngineRemoveBuff(self, buff)
  local legacyRemoveBuff = buff.cfg.legacyRemoveBuff
  for _, buffName in pairs(legacyRemoveBuff or {}) do
    self:removeTypeBuff("fullName", buffName)
  end
end

local function getSync(value)
  return (not value or value == true) and "all" or value
end

local function resetSkinQueue(entity, buff_id, skinQueue, reset, defaultQueue)
  for i = #skinQueue, 1, -1 do
    local skinData = skinQueue[i]
    if skinData and skinData.buff_id == buff_id then
      table.remove(skinQueue, i)
      break
    end
  end
  for k, v in pairs(defaultQueue and defaultQueue.value or {}) do
    reset[k] = v
  end
  for _, queue in ipairs(skinQueue or {}) do
    for k, v in pairs(queue.value or {}) do
      reset[k] = v
    end
  end
end

function Entity.EntityProp:skin(value, add, buff)
  local sync = getSync(buff.cfg.sync)
  local buff_id = buff.id
  if not self.skinQueue then
    self.skinQueue = {}
  end
  if not self:getDefaultSkin() then
    local skinData = self:data("skin")
    if not skinData or not next(skinData) then
      skinData = self:cfg().skin
    end
    self:setDefaultSkin(skinData)
  end
  local defaultSkin = self:getDefaultSkin() or {}
  if add then
    self:changeSkinPart(value, sync)
    table.insert(self.skinQueue, {value = value, buff_id = buff_id})
  else
    local reset = {}
    for m, _ in pairs(value) do
      reset[m] = ""
    end
    resetSkinQueue(self, buff_id, self.skinQueue, reset, {value = defaultSkin})
    self:changeSkinPart(reset, sync)
  end
end

function Entity.EntityProp:unfollowOwner(value, add, buff)
  if self:cfg().entityType ~= Define.EntityType.Pet then
    return
  end
  local aiControl = self:getAIControl()
  if not aiControl then
    return
  end
  if add then
    aiControl:setFollowTarget(nil)
  else
    aiControl:setFollowTarget(self:owner())
  end
end

function Entity.EntityProp:timerTrigger(value, add, buff)
  local buffTimerTrigger = self:data("buffTimerTrigger")
  buffTimerTrigger = buffTimerTrigger or {}
  local buffId = buff.id
  if add then
    buffTimerTrigger[buffId] = World.Timer(value.time, function()
      buffTimerTrigger[buffId] = nil
      if not self or not self:isValid() then
        return
      end
      if not value.triggerReserved then
        self:removeBuff(buff)
        if buff.cfg.skin and buff.cfg.skin.custom_hand then
          table.remove(self.handItems, 1)
          self:updateHandItem()
        end
      end
      local buffInfo = value.buffInfo
      if buffInfo then
        self:addBuff(buffInfo.buff, buffInfo.time)
      end
    end)
  else
    local timer = buffTimerTrigger[buffId]
    if timer then
      timer()
      buffTimerTrigger[buffId] = nil
    end
  end
end

function Entity.EntityProp:buffAction(value, add, buff)
  if value.isClient then
    return
  end
  local actionData
  if add then
    actionData = value.startAction
  else
    actionData = value.endAction
  end
  if actionData then
    local actionName = actionData.actionName
    local time = actionData.time or -1
    if actionName and actionName ~= "" then
      EntityServer.playAction({
        entity = self,
        actionName = actionName,
        actionTime = time,
        includeSelf = true
      })
    end
  end
end
