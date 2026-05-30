local PlayerDataHelper = T(Lib, "PlayerDataHelper")
local LimitedTimeCardConfig = T(Config, "LimitedTimeCardConfig")
local LimitedTimeActivityConfig = T(Config, "LimitedTimeActivityConfig")
local LimitedTimeActivityMgr = _ENV.LimitedTimeActivityMgr

function PlayerDataHelper:dealSubscribeStateReward(player)
  if not player or not player:isValid() then
    return
  end
  if player:getSubscribeGameState() then
    self:gainSubscribeReward(player)
  end
end

function PlayerDataHelper:dealSubscribeVipReward(player)
  if not player or not player:isValid() then
    return
  end
  if player:isPremiumVip() then
    self:gainOrdinaryVipReward(player)
    self:gainPremiumVipReward(player)
  elseif player:isOrdinaryVip() then
    self:gainOrdinaryVipReward(player)
  end
end

function PlayerDataHelper:gainSubscribeReward(player)
end

function PlayerDataHelper:gainOrdinaryVipReward(player)
  player:refreshFreeShopItemData()
  player:refreshDailyFreeLimitDrawData()
  self:gainLimitCardReward(player)
end

function PlayerDataHelper:gainPremiumVipReward(player)
  player:refreshFreeShopItemData()
  player:refreshDailyFreeLimitDrawData()
end

function PlayerDataHelper:gainLimitCardReward(player)
  local cfg = World.cfg.subscribe_vipSetting
  if cfg.ordinaryVipFreeLimitCard then
    if not cfg.ordinaryVipFreeLimitCardAutoPurchase and player:isLimitCardRewarded() then
      return
    end
    player:setLimitCardRewarded(1)
    local cfgs = LimitedTimeActivityConfig:getAllCfgs()
    if cfgs then
      local add = false
      local curLimitedTimeCardData = player:getLimitedTimeCardData() or {}
      local curTime = os.time()
      for activityId, activityCfg in pairs(cfgs) do
        if activityCfg.type == Define.LIMITED_TIME_ACTIVITY_TYPE.LIMITED_TIME_CARD and LimitedTimeActivityMgr:isActivityStart(activityId) then
          local cardCfg = LimitedTimeCardConfig:getCfgByActivityIdAndType(activityId, 2)
          if cardCfg then
            local cardId = cardCfg.id
            local awardCount = cardCfg.awardCount
            if not curLimitedTimeCardData[cardId] then
              add = true
              curLimitedTimeCardData[cardId] = {count = awardCount}
            else
              local count = curLimitedTimeCardData[cardId].count
              if count < awardCount - 1 then
                add = true
                local needGrantNum = 0
                local timeNow = curLimitedTimeCardData[cardId].timeNow
                if timeNow then
                  needGrantNum = Lib.getDifferDayNum(timeNow, curTime)
                end
                curLimitedTimeCardData[cardId].count = awardCount - 1 + needGrantNum
              end
            end
          end
        end
      end
      if add then
        player:setLimitedTimeCardData(curLimitedTimeCardData)
        player:grantLimitedTimeCardAward()
      end
    end
  end
end

return PlayerDataHelper
