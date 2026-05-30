local PetConfig = T(Config, "PetConfig")
local StatusManager = T(World, "StatusManager")

function EntityServer:initPetListData()
  self.petList = Lib.copy(self:getPetData())
  self:syncAllData("petData", self.petList)
end

function EntityServer:getPetListData()
  return self.petList
end

function EntityServer:getPetDataById(id)
  return self.petList[id]
end

function EntityServer:addPetDataToList(petData)
  local data = {
    id = #self.petList + 1,
    exp = 0,
    level = petData.level or 1,
    name = petData.name,
    cfgId = petData.cfgId,
    cfgName = petData.cfgName,
    quality = petData.quality,
    birthday = os.time(),
    upgradeTime = os.time(),
    canUpgraded = false,
    isFly = false,
    isRide = false
  }
  self:updatePetData(data.id, data)
  return data.id
end

function EntityServer:tradeForPetDataToList(petData)
  local data = {
    id = #self.petList + 1,
    exp = petData.exp,
    level = petData.level,
    name = petData.name,
    cfgId = petData.cfgId,
    cfgName = petData.cfgName,
    quality = petData.quality,
    taskOrder = petData.taskOrder,
    birthday = os.time(),
    upgradeTime = os.time(),
    canUpgraded = false,
    isFly = false,
    isRide = false
  }
  print("---tradeForPet----", self.tradingId, self.platformUserId, data.id, data.cfgName, data.level, data.name)
  self:reportEvent("tradeForPet", {
    tradingId = self.tradingId,
    petId = data.id,
    petCfgName = data.cfgName,
    petLevel = data.level,
    petName = data.name
  })
  self:updatePetData(data.id, data)
  self:sendPacket({
    pid = "OnAddNewPet"
  })
end

function EntityServer:removePetDataById(id)
  return self:updatePetData(id, nil)
end

function EntityServer:getPetActorAndSkinById(id)
  local petData = self:getPetDataById(id)
  if not petData then
    return nil, nil
  end
  return PetConfig:getActorAndSkin(petData.cfgId, petData.level)
end

function EntityServer:getNextLevelPetActorAndSkinById(id)
  local petData = self:getPetDataById(id)
  if not petData then
    return nil, nil
  end
  return PetConfig:getActorAndSkin(petData.cfgId, petData.level + 1)
end

function EntityServer:addPetDataExp(petId, exp)
  local petData = self:getPetDataById(petId)
  if not petData then
    return
  end
  local addition = self:getPetExpAddition()
  if 0 < addition then
    exp = math.ceil(exp * (1 + addition))
  end
  local oldActor, oldSkin = self:getPetActorAndSkinById(petId)
  local cfg = PetConfig:getPetLevelInfo(petData.cfgId)
  local newLevel, newExp, curMaxExp = Lib.calcAddExp(cfg, petData.level, petData.exp, exp)
  if newLevel > petData.level then
    local nextActor = self:getNextLevelPetActorAndSkinById(petId)
    if oldActor ~= nextActor then
      petData.exp = curMaxExp
      petData.canUpgraded = true
      self:updatePetData(petData.id, petData)
      self:sendPacket({
        pid = "ResetPetInteractUI"
      })
      return
    end
    self:reportPetUpgrade()
    petData.upgradeTime = os.time()
  end
  petData.level = newLevel
  petData.exp = newExp
  petData.canUpgraded = false
  self:updatePetData(petData.id, petData)
  local newActor, newSkin = self:getPetActorAndSkinById(petId)
  self:petLevelUpChangeActor(petId, oldActor, oldSkin, newActor, newSkin)
  local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if pet and pet:isPetMaxLevel() then
    StatusManager:tryStopRelease(pet)
    pet:setCurStatus(nil)
  end
end
