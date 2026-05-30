local Entity = _ENV.Entity
local ValueFunc = T(Entity, "ValueFunc")

function Entity.ValueFunc:subscribeVipStage(value)
  Lib.emitEvent(Event.EVENT_SUBSCRIPTION_PRIVILEGES_UPDATE_FREE_SHOP_ITEM_COUNT)
end

function Entity.ValueFunc:dailyFreeLimitDrawData(value)
  Lib.emitEvent(Event.EVENT_SUBSCRIPTION_PRIVILEGES_UPDATE_FREE_LIMIT_DRAW_COUNT)
end

function Entity.ValueFunc:freeShopItemData(value)
  Lib.emitEvent(Event.EVENT_SUBSCRIPTION_PRIVILEGES_UPDATE_FREE_SHOP_ITEM_COUNT)
end
