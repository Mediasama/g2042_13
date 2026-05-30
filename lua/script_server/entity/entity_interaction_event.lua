local LuaTimer = T(Lib, "LuaTimer")
local PetConfig = T(Config, "PetConfig")
local StatusManager = T(World, "StatusManager")

function EntityServer:interact_with_pet_hug(target, cfg)
  if not target or not target:isValid() then
    return
  end
  if self:owner().objID ~= target.objID then
    return
  end
  local packet = {
    targetID = target.objID
  }
  target:setLastInteraction(Define.InteractionType.Hug)
  self:addBuff("myplugin/reset_attach_point_index")
  local skillName = "myplugin/action_pet_hug"
  Skill.Cast(skillName, packet, self)
  target:sendPacket({
    pid = "ResetPetInteractUI"
  })
end

function EntityServer:interact_with_pet_touch(target, cfg)
  if not target or not target:isValid() then
    return
  end
  local offset = target:cfg().petTouchPosOffset
  if not offset then
    return
  end
  self:clearRide()
  local aiControl = self:getAIControl()
  if aiControl then
    target:setLastInteraction(Define.InteractionType.Stroke)
    local aroundPos = Lib.posAroundYaw(offset, target:getRotationYaw())
    aroundPos = aroundPos + target:getPosition()
    aiControl:setTargetPos(aroundPos, true)
    self.waitForInteractWithPlayer = true
  end
  target:sendPacket({
    pid = "ResetPetInteractUI"
  })
end

function EntityServer:social_contact_give_like(target, cfg)
  if target and target:isValid() and target.isPlayer then
    target:reportLike()
    local entity = World.CurWorld:getEntity(self.objID)
    if not (entity and entity.ownerId) or entity.ownerId == 0 then
      return
    end
    local owner = World.CurWorld:getEntity(entity.ownerId)
    if not owner or not owner:isValid() then
      return
    end
    if target:checkCanLike(owner.platformUserId) then
      target:recordLike(owner.platformUserId)
      local manor = owner:getManor()
      if not manor then
        return
      end
      local newNum = owner:incrLikeNum()
      target:recheckAllInteractionUIs()
      target:sendPacket({
        pid = "UpdateLikeNum",
        objID = self.objID,
        newNum = newNum
      })
      Plugins.CallTargetPluginFunc("party", "likeParty", target, owner.platformUserId)
    end
  end
end

function EntityServer:pet_cast_special_skill(target, cfg)
  if not target or not target:isValid() then
    return
  end
  local offset = target:cfg().petTouchPosOffset
  if not offset then
    return
  end
  self:clearRide()
  if not cfg.skillId then
    return
  end
  local skillInfo = PetConfig:getPetSkillInfo(cfg.skillId)
  if not skillInfo or not skillInfo.skillName then
    return
  end
  local skillFullName = skillInfo.skillName
  local skillCfg = Skill.Cfg(skillFullName)
  if not skillCfg then
    return
  end
  target:setLastInteraction(Define.InteractionType.Special)
  Skill.DoCast(skillCfg, {}, self)
  target:sendPacket({
    pid = "ResetPetInteractUI"
  })
end

function EntityServer:interact_with_pet_close(target, cfg)
  if not target or not target:isValid() then
    return
  end
  self:clearRide()
end

function EntityServer:complete_the_pet_evolve(target, cfg)
  if not target or not target:isValid() then
    return
  end
  if self:owner().objID ~= target.objID then
    return
  end
  local petId = target:getCurCarryPetId()
  local petData = target:getPetDataById(petId)
  if not petData then
    return
  end
  if not petData.canUpgraded then
    return
  end
  local oldActor, oldSkin = target:getPetActorAndSkinById(petId)
  local cfg = PetConfig:getPetLevelInfo(petData.cfgId)
  local newLevel = Lib.calcAddExp(cfg, petData.level, petData.exp, 1)
  petData.level = newLevel
  petData.exp = 0
  petData.canUpgraded = false
  target:reportPetUpgrade()
  petData.upgradeTime = os.time()
  target:updatePetData(petData.id, petData)
  local newActor, newSkin = target:getPetActorAndSkinById(petId)
  target:petLevelUpChangeActor(petId, oldActor, oldSkin, newActor, newSkin)
  local pet = self
  if pet then
    StatusManager:tryStopRelease(pet)
    pet:setCurStatus(nil)
    if not pet:isPetMaxLevel() and not petData.canUpgraded then
      local objID = self:owner():getCurCarryPetObjId()
      local petEntity = World.CurWorld:getEntity(objID)
      StatusManager:create(petEntity)
    end
  end
  local rewardGold = PetConfig:getPetEvolutionGold(petData.cfgId, petData.level)
  if rewardGold and 0 < rewardGold then
    target:addCurrency("gold", rewardGold, "pet_evolve")
  end
  target:sendPacket({
    pid = "ResetPetInteractUI"
  })
  target:sendPacket({
    pid = "TriggerPetEvolve",
    petId = petId,
    oldActor = oldActor,
    oldSkin = oldSkin,
    newActor = newActor,
    newSkin = newSkin
  })
  target:castSelfDefineSkillCloseRide({obj1 = target})
end

local function getInteractionTypeByReleaseStatus(releaseStatus)
  if releaseStatus == "hungry" then
    return Define.InteractionType.Eat
  elseif releaseStatus == "fatigue" then
    return Define.InteractionType.Sleep
  elseif releaseStatus == "dirty" then
    return Define.InteractionType.Shower
  elseif releaseStatus == "thirsty" then
    return Define.InteractionType.Drink
  end
  return nil
end

function EntityServer:interact_pet_furniture(target, cfg)
  if not target or not target:isValid() then
    return
  end
  local objID = target:getCurCarryPetObjId()
  local carryPet = World.CurWorld:getEntity(objID)
  if not carryPet or not carryPet:isValid() then
    return
  end
  local type = self:cfg().interactType
  if type ~= Define.InteractType.ForPet then
    return
  end
  local ridePosIndex = cfg.ridePosIndex
  if self:cfg().releaseStatus then
    for i, status in pairs(self:cfg().releaseStatus) do
      local type = getInteractionTypeByReleaseStatus(status)
      if type then
        target:setLastInteraction(type)
      end
    end
  end
  carryPet:clearRide()
  local aiControl = carryPet:getAIControl()
  if aiControl then
    aiControl:setTargetPos(self:getPosition(), true)
    carryPet.waitForInteract = {
      objID = self.objID,
      ridePosIndex = ridePosIndex
    }
  end
end

function EntityServer:television_switch(target, cfg)
  if not target or not target:isValid() then
    return
  end
  local tvBuffList = self:cfg().tvBuffList
  if not tvBuffList then
    return
  end
  if not self.curBuffIndex then
    self.curBuffIndex = 0
  end
  self.curBuffIndex = self.curBuffIndex + 1
  if self.curBuffIndex > #tvBuffList and self.tvCurrentBuff ~= nil then
    self.curBuffIndex = 0
    self:removeBuff(self.tvCurrentBuff)
    self.tvCurrentBuff = nil
  else
    self.tvCurrentBuff = self:addBuff(tvBuffList[self.curBuffIndex])
  end
end

function EntityServer:interaction_with_trigger_event(target, cfg)
  if not target or not target:isValid() then
    return
  end
  if self:cfg().triggerSkill then
    Skill.Cast(self:cfg().triggerSkill, nil, target)
  end
end
