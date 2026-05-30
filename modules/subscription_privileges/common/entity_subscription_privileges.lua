local LimitedTimeCardConfig = T(Config, "LimitedTimeCardConfig")
local ValueDef = T(Entity, "ValueDef")
ValueDef.freeShopItemData = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.dailyFreeLimitDrawData = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.limitCardRewarded = {
  false,
  false,
  true,
  false,
  0,
  true
}
local Entity = _ENV.Entity

function Entity:isOrdinaryVip()
  local vipLv = self:getSubscribeVipStage() or Define.SubscribeVIPStage.None
  return vipLv == Define.SubscribeVIPStage.Normal
end

function Entity:isPremiumVip()
  local vipLv = self:getSubscribeVipStage() or Define.SubscribeVIPStage.None
  return vipLv == Define.SubscribeVIPStage.Height
end

function Entity:setLimitCardRewarded(value)
  self:setValue("limitCardRewarded", value)
end

function Entity:setFreeShopItemData(value)
  self:setValue("freeShopItemData", value)
end

function Entity:getFreeShopItemData()
  return self:getValue("freeShopItemData")
end

function Entity:setDailyFreeLimitDrawData(value)
  self:setValue("dailyFreeLimitDrawData", value)
end

function Entity:isLimitCardRewarded()
  local limitCardRewarded = self:getValue("limitCardRewarded")
  if limitCardRewarded and limitCardRewarded == 1 then
    return true
  end
  return false
end

function Entity:getPetExpAddition()
  local addition = 0
  local cfg = World.cfg.subscribe_vipSetting
  if self:getSubscribeGameState() then
    addition = addition + cfg.privilegePetExpAddition or 0
  end
  return addition
end

function Entity:autoPurchaseLimitCard(cardId)
  if self:isOrdinaryVip() or self:isPremiumVip() then
    local cfg = World.cfg.subscribe_vipSetting
    if cfg.ordinaryVipFreeLimitCard and cfg.ordinaryVipFreeLimitCardAutoPurchase then
      local config = LimitedTimeCardConfig:getCfgById(cardId)
      if config and config.type == 2 then
        return true
      end
    end
  end
  return false
end

function Entity:refreshDailyFreeLimitDrawData()
  local lv = self:getSubscribeVipStage() or Define.SubscribeVIPStage.None
  if lv ~= Define.SubscribeVIPStage.None then
    local data = self:getValue("dailyFreeLimitDrawData") or {}
    local curTime = os.time()
    if not (data.time and Lib.isSameDay(curTime, data.time)) or lv > data.lv then
      local cfg = World.cfg.subscribe_vipSetting
      if not data.time or not Lib.isSameDay(curTime, data.time) then
        if lv == Define.SubscribeVIPStage.Normal then
          data.count = cfg.ordinaryVipDailyFreeLimitDrawCount or 0
        elseif lv == Define.SubscribeVIPStage.Height then
          data.count = (cfg.ordinaryVipDailyFreeLimitDrawCount or 0) + (cfg.premiumVipDailyFreeLimitDrawCount or 0)
        end
      else
        data.count = data.count + (cfg.premiumVipDailyFreeLimitDrawCount or 0)
      end
      data.time = curTime
      data.lv = lv
      self:setValue("dailyFreeLimitDrawData", data)
    end
  end
end

function Entity:refreshFreeShopItemData()
  local lv = self:getSubscribeVipStage() or Define.SubscribeVIPStage.None
  if lv ~= Define.SubscribeVIPStage.None then
    local data = self:getValue("freeShopItemData") or {}
    if not data.time or lv > data.lv then
      local cfg = World.cfg.subscribe_vipSetting
      local list = {}
      if data.lv and lv > data.lv then
        local shopItemList = cfg.premiumVipFreeShopItemList
        if shopItemList and 0 < #shopItemList then
          for _, shopItem in pairs(shopItemList) do
            list[#list + 1] = shopItem
          end
        end
      elseif lv == Define.SubscribeVIPStage.Normal then
        local shopItemList = cfg.ordinaryVipFreeShopItemList
        if shopItemList and 0 < #shopItemList then
          for _, shopItem in pairs(shopItemList) do
            list[#list + 1] = shopItem
          end
        end
      elseif lv == Define.SubscribeVIPStage.Height then
        local shopItemList = cfg.ordinaryVipFreeShopItemList
        if shopItemList and 0 < #shopItemList then
          for _, shopItem in pairs(shopItemList) do
            list[#list + 1] = shopItem
          end
        end
        shopItemList = cfg.premiumVipFreeShopItemList
        if shopItemList and 0 < #shopItemList then
          for _, shopItem in pairs(shopItemList) do
            list[#list + 1] = shopItem
          end
        end
      end
      if 0 < #list then
        data.time = os.time()
        data.lv = lv
        local items = data.items or {}
        for _, shopItem in pairs(list) do
          local shopId = shopItem.shopId
          local count = shopItem.count
          items[shopId] = (items[shopId] or 0) + count
        end
        data.items = items
        self:setValue("freeShopItemData", data)
      end
    end
  end
end

function Entity:getFreeShopItemCount(shopId)
  if self:isOrdinaryVip() or self:isPremiumVip() then
    local data = self:getValue("freeShopItemData")
    if data and data.items then
      return data.items[shopId] or 0
    end
  end
  return 0
end

function Entity:hasFreeShopItem(shopId)
  if self:isOrdinaryVip() or self:isPremiumVip() then
    local data = self:getValue("freeShopItemData")
    if data and data.items and data.items[shopId] then
      return true
    end
  end
  return false
end

function Entity:consumeFreeShopItemCount(shopId)
  if self:isOrdinaryVip() or self:isPremiumVip() then
    local data = self:getValue("freeShopItemData")
    if data and data.items and data.items[shopId] and data.items[shopId] > 0 then
      data.items[shopId] = data.items[shopId] - 1
      self:setValue("freeShopItemData", data)
      return true
    end
  end
  return false
end

function Entity:getFreeLimitDrawCount()
  local data = self:getValue("dailyFreeLimitDrawData")
  if data and data.count then
    return data.count
  end
  return 0
end

function Entity:consumeFreeLimitDrawCount(count)
  count = count or 1
  local data = self:getValue("dailyFreeLimitDrawData")
  if data and data.count and count <= data.count then
    data.count = data.count - count
    self:setValue("dailyFreeLimitDrawData", data)
    return true
  end
  return false
end
