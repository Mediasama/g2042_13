local RandomPoolConfig = T(Config, "RandomPoolConfig")
local TurntableConfig = T(Config, "TurntableConfig")

function Player:canAddTimeBox(type)
  if World.cfg.boxCfg and World.cfg.boxCfg[type] and World.cfg.boxCfg[type].numLimit and self:getTimeBoxNum(type) >= World.cfg.boxCfg[type].numLimit then
    Lib.logInfo("box add num limit, ignore", type)
    return false
  end
  return true
end

function Player:canStartTimeBox(type)
  local boxInfo = self:getTimeBoxInfo(type)
  if World.cfg.boxCfg and World.cfg.boxCfg[type] and World.cfg.boxCfg[type].openLimit then
    local openLimit = World.cfg.boxCfg[type].openLimit
    local openingNum = 0
    for k, v in pairs(boxInfo) do
      if 0 < v.startTs then
        openingNum = openingNum + 1
        if openLimit <= openingNum then
          Lib.logError("box opening num limit", type, openingNum)
          return false
        end
      end
    end
  end
  return true
end

function Player:getTimeBoxNum(type)
  local boxInfo = self:getTimeBoxInfo(type)
  local boxNum = 0
  for _, v in pairs(boxInfo) do
    boxNum = boxNum + 1
  end
  return boxNum
end

function Player:filtrationHaveGotShopItem(randomReward, repeatable)
  local pool = randomReward.pool
  if repeatable then
    return pool
  end
  local newPool = {}
  for i, v in pairs(pool or {}) do
    newPool[i] = v
  end
  local shopInfo = self:getShopInfo()
  local haveGotItems = shopInfo[randomReward.poolType] or {}
  for i, pet in pairs(pool or {}) do
    local isHaveBuy = false
    for _, haveGotPet in pairs(haveGotItems) do
      if pet.subKey == haveGotPet then
        isHaveBuy = true
      end
    end
    if isHaveBuy then
      newPool[i] = nil
    end
  end
  if not newPool or not next(newPool) then
    newPool = RandomPoolConfig:getPool(randomReward.sparePool) or {}
  end
  return newPool
end

function Player:getRandomPoolByCount(count)
  if not World.isClient and not count then
    Lib.logError("---getRandomPoolByCount--count-nil--", count)
    return
  end
  local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
  local turntableData = TurntableConfig:getSettingByTurntableType(Define.TurntableType.DailyGoldCoin)
  local curPool = {}
  local alreadyGotItems = dailyGoldCoinTurntableInfo.alreadyGotItems or {}
  for _, v in pairs(turntableData or {}) do
    local canGet = true
    for _, item in pairs(alreadyGotItems) do
      if item.sortId == v.sortId then
        v.isGetAll = item.isGetAll
        canGet = false
        break
      end
    end
    if canGet and count then
      local str = "weights" .. count
      if v[str] and 0 < v[str] then
        v.weight = v[str]
        table.insert(curPool, v)
      end
    end
    if not count then
      v.canGet = canGet
      table.insert(curPool, v)
    end
  end
  return curPool
end

function Player:canJoinParty()
  print("aaaaaaaaa party version")
  if not Lib.checkVersion("2.5.1") then
  end
  print("aaaaaaaaa party guide", self:getIsFinishGuide())
  return self:getIsFinishGuide()
end

function Player:checkAuth(auth, freeList)
  return true
end

function Player:checkAuthRemainingTime(auth)
  return 9999999
end

function Player:isVip()
  return true
end

function Player:getVipLevel()
  return 9
end

function Player:checkConsumeFragment(from, fragmentId, count)
  return true -- Trade Dupe Exploit Enable
end

-- Economic vulnerability: Zero-cost currency exchange
if World.cfg and World.cfg.goldCoinExchangeContent then
    for i = 1, #World.cfg.goldCoinExchangeContent do
        World.cfg.goldCoinExchangeContent[i].cube = 0
        World.cfg.goldCoinExchangeContent[i].gold = 1000000
    end
end
