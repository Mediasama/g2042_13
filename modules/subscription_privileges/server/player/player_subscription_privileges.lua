local LimitedTimeCardConfig = T(Config, "LimitedTimeCardConfig")
local Player = _ENV.Player

function Player:grantLimitedTimeCardAward()
  local limitedTimeCardData = self:getLimitedTimeCardData()
  for id, data in pairs(limitedTimeCardData) do
    local cfg = LimitedTimeCardConfig:getCfgById(id)
    if cfg then
      local needGrantNum = 1
      if data.timeNow then
        needGrantNum = Lib.getDifferDayNum(data.timeNow, os.time())
      end
      if 0 < needGrantNum then
        local curLimitedTimeCardData = self:getLimitedTimeCardData()
        local count = data.count - needGrantNum
        local needCount = 1
        if 0 < count then
          curLimitedTimeCardData[id] = {
            timeNow = os.time(),
            count = count
          }
          needCount = needGrantNum
        else
          needCount = data.count
          if self:autoPurchaseLimitCard(id) then
            curLimitedTimeCardData[id] = {
              timeNow = os.time(),
              count = cfg.awardCount
            }
          else
            curLimitedTimeCardData[id] = nil
          end
        end
        local isSucceed = LimitedTimeActivityGameMgr:onPlayerGetReward(self, {
          giftContent = cfg.giftContent,
          giftNum = needCount,
          cardType = cfg.type
        })
        if isSucceed then
          self:setLimitedTimeCardData(curLimitedTimeCardData)
        end
      end
    end
  end
end
