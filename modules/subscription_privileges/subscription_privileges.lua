require("common.entity_subscription_privileges")
require("common.event_subscription_privileges")
require("common.define_subscription_privileges")
if World.isClient then
  require("client.helper.sp_gm_helper")
  require("client.player.player_subscription_privileges")
  require("client.player.packet_subscription_privileges")
  require("client.entity.entity_subscription_privileges")
  require("client.entity.entity_value_func_subscription_privileges")
  require("client.gm_subscription_privileges")
else
  require("server.helper.player_data_helper")
  require("server.helper.sp_gm_helper")
  require("server.player.player_subscription_privileges")
  require("server.player.packet_subscription_privileges")
  require("server.entity.entity_subscription_privileges")
  require("server.gm_subscription_privileges")
end
local handlers = {}
local SubscribeVipHelper = _ENV.SubscribeVipHelper
if World.isClient then
  local SubscribeVipHelper = SubscribeVipHelper
  
  function SubscribeVipHelper:clientClickSubscribeVipReward()
  end
  
  function SubscribeVipHelper:updateSubscribeMainBtnRedDot(value)
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.SubscribeVip, 0)
  end
else
  local PlayerDataHelper = T(Lib, "PlayerDataHelper")
  local LimitedTimeActivityGameMgr = _ENV.LimitedTimeActivityGameMgr
  local LimitedTimeActivityMgr = _ENV.LimitedTimeActivityMgr
  
  function LimitedTimeActivityMgr:isActivityStart(activityId)
    local status = self.activityStatus[activityId]
    if status and status == Define.LIMITED_TIME_ACTIVITY_STATUS.START then
      return true
    end
    return false
  end
  
  function LimitedTimeActivityGameMgr:operationBuy(player, item, callback)
    local isCanBuy = self:checkIsCanBuy(player, item)
    if isCanBuy then
      if item.type == Define.LIMITED_TIME_ACTIVITY_TYPE.LIMITED_TIME_DRAW then
        local consumeCount = 0
        if item.luckyDrawType == 1 then
          consumeCount = 1
        elseif item.luckyDrawType == 2 then
          consumeCount = 10
        end
        if 0 < consumeCount and player:consumeFreeLimitDrawCount(consumeCount) then
          self:onBuySuccess(player, item)
          if callback then
            callback(true, item)
          end
          return
        end
      end
      local totalPrice = item.price
      if totalPrice < 0 then
        if callback then
          callback(false, item)
        end
        self:pushClientBoughtResult(player, item, false)
        return
      end
      if totalPrice == 0 then
        self:onBuySuccess(player, item)
        if callback then
          callback(true, item)
        end
      else
        local uniqueId = "limited_time_activity_" .. (item.activityId or 0) .. "_" .. (item.id or 0)
        Lib.payMoney(player, uniqueId, 0, totalPrice, function(isSucceed)
          if isSucceed then
            self:onBuySuccess(player, item)
          else
            self:pushClientBoughtResult(player, item, false)
          end
          if callback then
            callback(isSucceed, item)
          end
        end)
      end
    elseif callback then
      callback(false, item)
    end
  end
  
  function SubscribeVipHelper:dealSubscribeStateReward(player)
    PlayerDataHelper:dealSubscribeStateReward(player)
  end
  
  function SubscribeVipHelper:dealSubscribeVipReward(player)
    PlayerDataHelper:dealSubscribeVipReward(player)
  end
end
return function(name, ...)
  if type(handlers[name]) ~= "function" then
    return
  end
  return handlers[name](...)
end
