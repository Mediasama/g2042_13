local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local PetConfig = T(Config, "PetConfig")
local NewbieManager = T(World, "NewbieManager")
local NewbieServer = require("script_server.newbie.newbie_server")

local function try2FreezeBuiltinGame(curInfo, config)
  if curInfo.count < config.freezeTask then
    curInfo.count = curInfo.count + 1
    if curInfo.unfreeze == 0 then
      local now = os.time()
      curInfo.unfreeze = now + config.unfreezeCd
      curInfo.freezeStartTs = now
    end
  end
end

local function rewardExp(entity, typ)
  local addExp = BuiltinGameManagerConfig:getPetExp(typ)
  local oldData = {}
  if addExp and 0 < addExp then
    local petId = entity:getCurCarryPetId()
    if petId and 0 < petId then
      local oldPetData = entity:getPetDataByPetId(petId)
      if oldPetData then
        oldData = {
          cfgId = oldPetData.cfgId,
          level = oldPetData.level,
          currExp = oldPetData.exp,
          maxExp = PetConfig:getCurLevelExp(oldPetData.cfgId, oldPetData.level)
        }
      end
      entity:addPetDataExp(petId, addExp)
    end
    return oldData
  end
end

local function rewardByUsedTime(entity, typ, startTS, endTS, packet)
  local star, shopName = BuiltinGameManagerConfig:getStar(typ, startTS, endTS)
  if shopName then
    local packet = {
      fromID = entity.objID,
      name = shopName,
      pid = "BuyShop"
    }
    Shop.BuyByClient(packet, entity)
    return star, packet.rewardItems
  end
end

local function try2RewardTreasure(entity, curInfo, config)
  curInfo.treasure = curInfo.treasure + 1
  if curInfo.treasure >= config.treasure.count then
    curInfo.treasure = 0
    local tCfg = config.treasure.cfg
    if tCfg then
      local packet = {
        fromID = entity.objID,
        name = tCfg,
        pid = "BuyShop"
      }
      Shop.BuyByClient(packet, entity)
      return packet.rewardItems
    end
  end
end

local function broadcastRewardPacket(self, gameType, star, rewardNormal, rewardTreasure, petOldExp)
  local rewards = {
    gameType = gameType,
    star = star,
    pet = petOldExp,
    normal = {},
    treasure = {}
  }
  
  local function formatData(v)
    local data = v.data
    local ret = {
      type = data.type,
      count = v.count
    }
    if data.type == "Coin" then
      ret.name = data.name
    elseif data.event == "ADD_NEW_FUR" then
      ret.subKey = data.subKey
      ret.isFur = true
    end
    return ret
  end
  
  for _, v in pairs(rewardNormal or {}) do
    table.insert(rewards.normal, formatData(v))
  end
  for _, v in pairs(rewardTreasure or {}) do
    table.insert(rewards.treasure, formatData(v))
  end
  self:sendPacket({
    pid = "BuiltinGameReward",
    rewards = rewards
  })
end

function Entity.ValueFunc:curBuiltinGameVal(value)
  if not (self.isPlayer and value) or type(value) ~= "table" then
    return
  end
  local typ = value.typ or 0
  local gotReward = value.gotReward
  local config = BuiltinGameManagerConfig:getTypeData(typ)
  if not config or not next(config) then
    return
  end
  if gotReward then
    local gamesInfo = self:getBuiltinGamesInfo()
    local curInfo = gamesInfo[typ]
    if curInfo.count < config.freezeTask then
      local rewardTreasure = try2RewardTreasure(self, curInfo, config)
      local star, rewardNormal = rewardByUsedTime(self, value.typ, value.startTS, value.endTS)
      local petOldExp = rewardExp(self, typ)
      try2FreezeBuiltinGame(curInfo, config)
      self:setBuiltinGamesInfo(gamesInfo)
      broadcastRewardPacket(self, typ, star, rewardNormal, rewardTreasure, petOldExp)
    end
  end
end

function Entity.ValueFunc:manorInfo(value)
  self:updateSimpleManorInfo()
end

function Entity.ValueFunc:clientGold(value)
  if not self.isPlayer then
    return
  end
  local curYearDay = Lib.getYearDayStr(os.time())
  if not value or value.yearDay ~= curYearDay then
    self:setClientGold({yearDay = curYearDay, gold = 0})
    return
  end
end

local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")

local function try2ResetNewUnfreeze(player, typ)
  local latestInfo = player:getBuiltinGameTypeInfo(typ)
  if not latestInfo then
    return
  end
  local now = os.time()
  local csvCfg = BuiltinGameManagerConfig:getTypeData(typ) or {}
  local timer = player:data("main").builtinGameTimer or {}
  latestInfo.count = BuiltinGameManagerConfig:calAfterFreezeTask(typ, latestInfo.count)
  latestInfo.unfreeze = 0
  latestInfo.freezeStartTs = 0
  if latestInfo.count > 0 then
    latestInfo.unfreeze = now + csvCfg.unfreezeCd
    latestInfo.freezeStartTs = now
  end
  if timer[typ] then
    timer[typ]()
    timer[typ] = nil
  end
  player:setSingleBuiltinGameInfo(typ, latestInfo)
end

function Entity.ValueFunc:builtinGamesInfo(value)
  if not self.isPlayer or not value then
    return
  end
  if not self:data("main").builtinGameTimer then
    self:data("main").builtinGameTimer = {}
  end
  local timer = self:data("main").builtinGameTimer
  for typ, info in pairs(value) do
    if info.unfreeze > os.time() and not timer[typ] then
      timer[typ] = self:lightTimer("builtinGamesInfo freeze timer" .. typ, 20, function()
        if info.unfreeze - os.time() >= 0 then
          return true
        end
        try2ResetNewUnfreeze(self, typ)
        return false
      end)
    end
  end
end

function Entity.ValueFunc:curNewbieStep(value)
  if not value then
    return
  end
  NewbieServer.SetStep(self, value)
end

function Entity.ValueFunc:areaStatus(value)
  if not value or not self.isPlayer then
    return
  end
  NewbieManager:areaStatus(self, value)
  NewbieManager:changeStepByAreaStatus(self, value)
end
