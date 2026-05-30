local TurntableConfig = T(Config, "TurntableConfig")
local Player = _ENV.Player

function Player:giveTurntableReward(rewardList)
  if rewardList and rewardList[1] then
    local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
    local isGetAll = false
    if rewardList[1].shop1 then
      local packet = {
        fromID = self.objID,
        name = rewardList[1].shop1,
        pid = "BuyShop"
      }
      Shop.BuyByClient(packet, self)
    end
    if rewardList[1].shop2 and self:checkAuth("privilege_gold") then
      isGetAll = true
      local packet = {
        fromID = self.objID,
        name = rewardList[1].shop2,
        pid = "BuyShop"
      }
      Shop.BuyByClient(packet, self)
    end
    local time = os.time()
    dailyGoldCoinTurntableInfo.useTime = time
    if not dailyGoldCoinTurntableInfo.alreadyGotItems then
      dailyGoldCoinTurntableInfo.alreadyGotItems = {}
    end
    table.insert(dailyGoldCoinTurntableInfo.alreadyGotItems, {
      sortId = rewardList[1].sortId,
      isGetAll = isGetAll,
      getTime = time
    })
    self:setDailyGoldCoinTurntableInfo(dailyGoldCoinTurntableInfo)
    self:reportEvent(Define.newDesignEventKey.TurntableGet, {
      turntable_ID = rewardList[1].sortId
    })
    local triggerType
    if self:getFirstTurntableLottery() then
      self:setFirstTurntableLottery(false)
      triggerType = Define.RecommendTriggerType.FirstTurntable
    elseif rewardList[1].bigReward then
      triggerType = Define.RecommendTriggerType.TurntableBigReward
    end
    if triggerType ~= nil then
      self:sendPacket({
        pid = "TriggerRecommendShop",
        recommendType = Define.RecommendType.GoldPrivilege,
        triggerType = triggerType
      })
    end
  end
end

function Player:supplementGiveTurntableReward()
  local turntableData = TurntableConfig:getSettingByTurntableType(Define.TurntableType.DailyGoldCoin)
  local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
  if dailyGoldCoinTurntableInfo.useTime and Lib.isSameDay(dailyGoldCoinTurntableInfo.useTime, os.time()) then
    for i, v in pairs(dailyGoldCoinTurntableInfo.alreadyGotItems or {}) do
      if v.getTime == dailyGoldCoinTurntableInfo.useTime and not v.isGetAll then
        local shop = turntableData[v.sortId] and turntableData[v.sortId].shop2 or nil
        if shop then
          local packet = {
            fromID = self.objID,
            name = shop,
            pid = "BuyShop"
          }
          Shop.BuyByClient(packet, self)
          dailyGoldCoinTurntableInfo.alreadyGotItems[i].isGetAll = true
          self:setDailyGoldCoinTurntableInfo(dailyGoldCoinTurntableInfo)
          self:sendPacket({
            pid = "ShowTurntableRewardDialog",
            hit = v.sortId
          })
        end
        return
      end
    end
  end
end

function Player:startDailyGoldCoinTurntableLottery()
  local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
  local canUse = false
  local count = 1
  if dailyGoldCoinTurntableInfo.useTime then
    if dailyGoldCoinTurntableInfo.useTime < os.time() and not Lib.isSameDay(dailyGoldCoinTurntableInfo.useTime, os.time()) then
      canUse = true
      count = dailyGoldCoinTurntableInfo.alreadyGotItems and #dailyGoldCoinTurntableInfo.alreadyGotItems + 1 or 1
    end
  else
    canUse = true
  end
  if canUse then
    local pool = self:getRandomPoolByCount(count)
    local rewardList = Lib.randomItemByWeight(1, pool, false)
    self:giveTurntableReward(rewardList)
    return rewardList
  end
  return false
end

function Player:updateDailyGoldCoinTurntable()
  if not self:getIsFinishGuide() then
    return
  end
  local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
  local turntableData = TurntableConfig:getSettingByTurntableType(Define.TurntableType.DailyGoldCoin)
  local timeJudgment
  if dailyGoldCoinTurntableInfo.useTime then
    timeJudgment = dailyGoldCoinTurntableInfo.useTime < os.time() and not Lib.isSameDay(dailyGoldCoinTurntableInfo.useTime, os.time())
    if dailyGoldCoinTurntableInfo.alreadyGotItems and #dailyGoldCoinTurntableInfo.alreadyGotItems >= #turntableData and timeJudgment then
      dailyGoldCoinTurntableInfo.alreadyGotItems = nil
    end
  else
    dailyGoldCoinTurntableInfo = {}
  end
  self:setDailyGoldCoinTurntableInfo(dailyGoldCoinTurntableInfo)
  if not dailyGoldCoinTurntableInfo.useTime or dailyGoldCoinTurntableInfo.useTime and timeJudgment then
    self:sendPacket({
      pid = "ShowDailyGoldCoinTurntable"
    })
  end
end
