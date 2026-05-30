local PetConfig = T(Config, "PetConfig")
local PartyRandomPoolConfig = T(Config, "PartyRandomPoolConfig")
local impactFuncs = {}

function impactFuncs.freezeSeconds(entity, seconds)
  local now = os.time()
  entity:setFreezeTime({
    startT = now,
    endT = now + seconds
  })
end

function impactFuncs.buff(entity, buff)
  entity:addBuff(buff.path, buff.sec * 20)
end

function impactFuncs.skill(entity, skill)
  Skill.Cast(skill.path, nil, entity)
end

function impactFuncs.showRewardActor(entity, cfg, shop)
  local offset = cfg.offset or {
    x = 0,
    y = 0,
    z = 0
  }
  local duration = cfg.durationSeconds
  for index, reward in pairs(shop.rewardParams.reward) do
    if reward.event == "ADD_NEW_PET" then
      local petId = tonumber(reward.subKey)
      local petCfg = PetConfig:getCfgById(petId)
      if not petCfg then
        return
      end
      local pet = EntityServer.Create({
        cfgName = petCfg.cfgName,
        map = entity.map,
        pos = Lib.v3add(entity:getPosition(), offset),
        ry = entity:getRotationYaw(),
        owner = entity
      })
      pet:stopAI()
      local actorName, skin = PetConfig:getActorAndSkin(petId, 1)
      if actorName then
        pet:changeActor(actorName, true)
      end
      if skin then
        pet:changeSkin(skin)
      end
      pet:addBuff("myplugin/weightlessness_buff")
      if duration then
        pet:lightTimer("self_destroy_timer", duration * 20, function()
          pet:destroy()
        end)
      end
      break
    end
  end
end

function impactFuncs.cacheDropRandomItems(entity, randomItems)
  local randomData = {}
  for k, v in pairs(randomItems or {}) do
    local pool = Lib.copy(PartyRandomPoolConfig:getPoolByType(v.poolType))
    for _, item in pairs(Lib.randomItemByWeight(v.num, pool, false)) do
      table.insert(randomData, item)
    end
  end
  entity:setPartyEggRandomRewardsList(randomData)
end

function EntityServer:resetPartyEggRandomList()
  self:setPartyEggRandomRewardsList({})
  self:removeSelfDropItemFromWorld()
  self:resetPartyEggPlayerPickList()
end

function EntityServer:impactOfShopConsumption(shop)
  if self:cfg().entityType ~= Define.EntityType.PartyEgg then
    return
  end
  self:resetPartyEggRandomList()
  local data = self:cfg().impactOfShopConsumption
  for k, v in pairs(data or {}) do
    if impactFuncs[k] then
      if type(v) == "table" and v.delaySeconds and v.delaySeconds > 0 then
        self:lightTimer("impactOfShopConsumptionTimer", v.delaySeconds * 20, function()
          impactFuncs[k](self, v, shop)
        end)
      else
        impactFuncs[k](self, v, shop)
      end
    end
  end
end

function EntityServer:createPartyEggRandomRewardItems(missile)
  local randomList = self:getPartyEggRandomList("rewards")
  if not randomList or not next(randomList) then
    return
  end
  local rData = table.remove(randomList, 1)
  self:setPartyEggRandomRewardsList(randomList)
  if not next(randomList) then
    local destroyCfg = self:cfg().destroyDropItem or {}
    local cd = destroyCfg.delaySeconds or 30
    if self:data("main").destroyDropItemTimer then
      self:data("main").destroyDropItemTimer()
    end
    self:data("main").destroyDropItemTimer = self:lightTimer("party_egg_destroy_drop_item_timer", cd * 20, function()
      self:removeSelfDropItemFromWorld()
    end)
  end
  local cfgName = rData.type
  if not cfgName or cfgName == "" then
    return
  end
  if not string.find(cfgName, "myplugin/") then
    cfgName = "myplugin/" .. cfgName
  end
  local entity = EntityServer.Create({
    cfgName = cfgName,
    map = missile.map,
    pos = missile:getPosition(),
    ry = missile:getRotationYaw(),
    owner = self
  })
  self:setPartyEggRandomIdList(true, entity.objID)
end

function EntityServer:removeFromWorld(customer, shop)
  if self:cfg().entityType ~= Define.EntityType.PartyEggRandomRewardItem then
    return
  end
  local owner = self:owner()
  local objID = self.objID
  self:destroy()
  if owner then
    if customer and shop then
      owner:setPartyEggPlayerPickList(shop.pickType, customer and customer.objID)
    end
    owner:setPartyEggRandomIdList(false, objID)
    local objIDs = owner:getPartyEggRandomList("objIDs")
    if (not objIDs or not next(objIDs)) and self:data("main").destroyDropItemTimer then
      self:data("main").destroyDropItemTimer()
      self:data("main").destroyDropItemTimer = nil
    end
  end
end

function EntityServer:removeSelfDropItemFromWorld()
  local objIDs = Lib.copy(self:getPartyEggRandomList("objIDs"))
  for objID, _ in pairs(objIDs or {}) do
    local obj = World.CurWorld:getEntity(objID)
    if obj then
      obj:removeFromWorld()
    end
  end
  if self:data("main").destroyDropItemTimer then
    self:data("main").destroyDropItemTimer()
    self:data("main").destroyDropItemTimer = nil
  end
end
