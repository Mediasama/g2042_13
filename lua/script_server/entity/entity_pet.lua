local PetConfig = T(Config, "PetConfig")
local StatusManager = T(World, "StatusManager")
local playerEntity = EntityServer
local petEntity = EntityServer

function playerEntity:addNewPet(cfgId, level)
  local petCfg = PetConfig:getCfgById(cfgId)
  if not petCfg then
    return
  end
  local petData = {
    cfgId = cfgId,
    name = petCfg.name,
    cfgName = petCfg.cfgName,
    quality = petCfg.quality,
    level = level
  }
  local petId = self:addPetDataToList(petData)
  self:removePetFromWorld(true)
  self:createPetToWorld(petId)
  self:sendPacket({
    pid = "OnAddNewPet"
  })
  return petId
end

function playerEntity:createPetToWorld(petId)
  if not self:isValid() then
    return
  end
  local petData = self:getPetDataById(petId)
  if not petData then
    return
  end
  self:cancelPetStatus(true)
  local pos = self:getFrontPos(-1, true, false)
  local map = self.map
  local cfgName = petData.cfgName
  local entity = EntityServer.Create({
    cfgName = cfgName,
    map = map,
    pos = pos,
    ry = self:getRotationYaw(),
    owner = self
  })
  if not entity then
    return
  end
  local aiControl = entity:getAIControl()
  aiControl:setFollowTarget(self)
  local stateMachine = aiControl:getMachine()
  local followState = stateMachine:getState("AIStateFollowEntity")
  if followState then
    stateMachine:setState(followState)
  end
  if petData.name then
    entity:setEntityName(petData.name)
  end
  local actorName, skin = self:getPetActorAndSkinById(petId)
  if actorName then
    entity:changeActor(actorName, true)
  end
  if skin then
    entity:changeSkin(skin)
  end
  self:setCurCarryPetId(petId)
  self:setCurCarryPetObjId(entity.objID)
  self:recheckAllInteractionUIs()
  if self.isPlayer then
    self:syncPetHeadInfo(entity.objID, Define.PetHeadInfo.Normal)
  end
  StatusManager:create(entity)
end

function playerEntity:removePetFromWorld(isCallBack)
  local objID = self:getCurCarryPetObjId()
  local entity = World.CurWorld:getEntity(objID)
  if entity then
    local aiControl = entity:getAIControl()
    aiControl:setFollowTarget(nil)
    entity:destroy()
  end
  self:cancelPetStatus(true)
  self:setCurCarryPetObjId(0)
  if isCallBack then
    self:setCurCarryPetId(0)
  end
  self:setCurStatus(nil, nil, false, Define.EntityType.Pet)
  self:recheckAllInteractionUIs()
end

function playerEntity:sellPet(id)
  local petData = self:getPetDataById(id)
  if not petData then
    return false
  end
  local cfgId = petData.cfgId
  local level = petData.level
  local price = PetConfig:getSellPrice(cfgId, level)
  if self:removePetDataById(id) then
    self:addCurrency("star", price, "sellPet")
    return true
  end
  return false
end

function playerEntity:petLevelUpChangeActor(petId, oldActor, oldSkin, newActor, newSkin)
  if self:getCurCarryPetId() ~= 0 and self:getCurCarryPetId() ~= petId then
    return
  end
  if oldActor == newActor and oldSkin == newSkin then
    return
  end
  local entity = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if not entity then
    return
  end
  if newActor then
    entity:changeActor(newActor, true)
  end
  if newSkin then
    entity:changeSkin(newSkin)
  end
end

function petEntity:petInteractWithFurniture()
  local objData = self.waitForInteract
  if not objData or not objData.objID then
    self.waitForInteract = nil
    return
  end
  self.waitForInteract = nil
  local target = World.CurWorld:getEntity(objData.objID)
  if target and target:isValid() then
    self:addBuff("myplugin/reset_attach_point_index")
    self:rideOn(target, false, objData.ridePosIndex)
  end
  local owner = World.CurWorld:getEntity(self.ownerId)
  if owner and owner:isValid() then
    owner:recheckAllInteractionUIs()
  end
end

function petEntity:petInteractWithPlayer()
  if not self.waitForInteractWithPlayer then
    return
  end
  local owner = World.CurWorld:getEntity(self.ownerId)
  if not owner then
    return
  end
  local duration = owner:cfg().touchPetDuration
  owner:addBuff("myplugin/can_not_move_buff", duration)
  self:addBuff("myplugin/unfollow_owner_buff", duration)
  self:setRotationYaw(owner:getRotationYaw())
  EntityServer.playAction({
    entity = self,
    actionName = self:cfg().touchPetAction,
    actionTime = -1,
    includeSelf = true
  })
  EntityServer.playAction({
    entity = owner,
    actionName = owner:cfg().touchPetAction,
    actionTime = duration,
    includeSelf = true
  })
  self.waitForInteractWithPlayer = nil
end

function petEntity:setPetFly(host)
  local buff = self:getTypeBuff("fullName", "myplugin/pet_fly_buff")
  local isFly = true
  if buff then
    print(" =====  ..... ========")
    self:removeBuff(buff)
    isFly = false
  else
    self:addBuff("myplugin/pet_fly_buff")
  end
  local petData = host:getPetDataByPetId(host:getCurCarryPetId())
  if petData then
    petData.isFly = isFly
    host:updatePetData(petData.id, petData)
  end
end

function playerEntity:petRename(petId, name)
  if not (name and petId) or petId and petId == 0 then
    return false
  end
  local validationName = World.CurWorld:filterWord(name)
  if validationName ~= name then
    return false
  end
  local petData = self:getPetDataByPetId(petId)
  if petData then
    petData.name = validationName
    self:updatePetData(petData.id, petData)
    if self:getCurCarryPetId() == petId then
      local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
      if pet and pet:isValid() then
        pet:setEntityName(validationName)
      end
    end
  else
    return false
  end
  return true
end

function playerEntity:ridingPet()
  local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if not pet or not pet:isValid() then
    return
  end
  if pet.rideOnId ~= 0 then
    Lib.logError("ride pet error, pet already ride on ", pet.rideOnId)
    return
  end
  local petData = self:getPetDataByPetId(self:getCurCarryPetId())
  if not PetConfig:canRide(petData.cfgId, petData.level) then
    return
  end
  if not self:isAlivePlayer() then
    Lib.logError("ride pet error, self not alive", self.objID, self.platformUserId)
    return
  end
  self:rideOn(pet, true)
  if self.rideOnId ~= 0 then
    petData.isRide = true
    self:updatePetData(petData.id, petData)
  end
end

function playerEntity:cancelRide()
  local rideOnId = self.rideOnId
  local rideOnEntity = World.CurWorld:getEntity(rideOnId)
  if rideOnEntity and rideOnEntity:isValid() then
    self:clearRide()
  end
end

function playerEntity:cancelPetStatus(isSyncData)
  local petData = self:getPetDataByPetId(self:getCurCarryPetId())
  if petData and petData.isRide then
    petData.isRide = false
    petData.isFly = false
    local rideOnId = self.rideOnId
    local rideOnEntity = World.CurWorld:getEntity(rideOnId)
    if rideOnEntity and rideOnEntity:isValid() then
      local buff = rideOnEntity:getTypeBuff("fullName", "myplugin/pet_fly_buff")
      if buff then
        rideOnEntity:removeBuff(buff)
      end
    end
    if isSyncData then
      self:updatePetData(petData.id, petData)
    end
  end
end

function playerEntity:resetPlayerRidingState(map, pos, yaw, pitch, canRide, cameraParam)
  local petData = self:getPetDataByPetId(self:getCurCarryPetId())
  if petData then
    local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
    if not pet or not pet:isValid() then
      return
    end
    if petData.isRide and self.rideOnId == 0 then
      pet:setMapPos(map, pos, yaw, pitch, canRide, cameraParam)
      self:rideOn(pet, true)
      if petData.isFly then
        World.Timer(10, function()
          if pet and pet:isValid() then
            pet:addBuff("myplugin/pet_fly_buff")
          end
        end)
      end
    end
  end
end

function playerEntity:getPetId(id)
  local petData = self:getPetDataByPetId(id)
  if petData then
    return petData.cfgId
  end
end

function playerEntity:getPetLevel(id)
  local petData = self:getPetDataByPetId(id)
  if petData then
    return petData.level
  end
end

function playerEntity:sendTopWorldCommonTips(msgInfo, event, params)
  local packet = {
    pid = "worldCommonTips",
    msgInfo = msgInfo,
    event = event,
    params = params
  }
  WorldServer.BroadcastPacket(packet)
end
