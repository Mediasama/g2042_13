require("common.shop.entity_shop")
require("script_common.shop.shop")
require("server.shop.money_shop")
require("script_server.shop.synthetic_shop")
local ShopConfig = T(Config, "ShopConfig")
local ShopBase = Shop.GetType("Base")

function ShopBase:doPay(packet, from)
  local fullName = packet.name or self.fullName or ""
  local config = ShopConfig:getCfgByShopName(fullName)
  if config and from and from:isValid() then
    local freeCount = from:getFreeShopItemCount(config.id)
    if 0 < freeCount and from:consumeFreeShopItemCount(config.id) then
      self:rewardCallBack(packet, from)
      from:reportEvent(Define.newDesignEventKey.CoinUpdate, {
        money_type = "subscribe_vip_free",
        amount = -1,
        shop_name = self.fullName or packet.name or ""
      })
      return true
    end
  end
  local costPrice = self.price
  if self.specialPrice and self:checkPriceEnough(self.specialPrice, from) then
    costPrice = self.specialPrice
  end
  local diamondsCount = 0
  for coinName, priceCount in pairs(costPrice) do
    if coinName == "gDiamonds" then
      diamondsCount = priceCount
    elseif not from:payCurrency(coinName, priceCount, false, false, self.fullName or packet.name) then
      from:noticeNotEnoughMoney(coinName)
      return false
    end
  end
  if 0 < diamondsCount then
    from:consumeDiamonds("gDiamonds", diamondsCount, function(ret)
      if ret then
        Lib.logDebug("consume diamonds success")
        self:rewardCallBack(packet, from)
        from:reportEvent(Define.newDesignEventKey.CoinUpdate, {
          money_type = "gDiamonds",
          amount = -diamondsCount,
          shop_name = self.fullName or packet.name or ""
        })
        return true
      else
        Lib.logDebug("consume diamonds error")
        from:noticeNotEnoughMoney("gDiamonds")
        return false
      end
    end, packet.name)
  else
    self:rewardCallBack(packet, from)
    Lib.logDebug("cost money success, reward now")
    return true
  end
  return false
end

function ShopBase:successNotice(packet, from)
  if self.limit and self.limit.num then
    from:recordShop(self.fullName or packet.name)
  end
  local context = {
    obj = from,
    cfg = self,
    packet = packet
  }
  Trigger.CheckTriggers(self, "BUY_SUCCESS", context)
  from:sendPacket({
    pid = "BuySuccess",
    csv = packet.csv,
    name = packet.name,
    randomRewardList = self.randomRewardList
  })
end

function ShopBase:updateRandomReward(packet, from)
  if not self.randomReward then
    return
  end
  if self.orgRewardParams then
    self.rewardParams = Lib.copy(self.orgRewardParams)
  else
    self.orgRewardParams = Lib.copy(self.rewardParams)
  end
  local rewardList = Lib.randomItemByWeight(self.randomReward.num, self.randomReward.pool, self.randomReward.ifReduce)
  if not rewardList then
    Lib.logError("----rewardList-nil---", packet.name)
  end
  for _, item in pairs(rewardList or {}) do
    table.insert(self.rewardParams.reward, item)
  end
  self.randomRewardList = rewardList
end

function ShopBase:rewardCallBack(packet, from)
  self:updateTimeBox(packet, from)
  local ret, rewardTb = from:reward(self.rewardParams, packet)
  if ret and packet then
    packet.rewardItems = Lib.copy(rewardTb)
  end
  if self.randomRewardList and self.randomReward.obtainRecords then
    self:buyInfoRecord(packet, from)
  end
  self:buyRecordDetection(packet, from, self)
  ShopBase.successNotice(self, packet, from)
  for k, v in pairs(packet.rewardItems) do
    if k ~= "Coin" then
      from:reportEvent(Define.newDesignEventKey.ShopReward, {
        reward_type = v.data.type,
        reward_name = v.data.name,
        reward_subKey = v.data.subKey,
        shop_name = self.fullName or packet.name or "",
        amount = v.count
      })
    end
  end
end

function ShopBase:updateTimeBox(packet, from)
  if packet.boxType and packet.boxIndex then
    if packet.boxType == Define.BoxType.PetEgg then
      if self.price.gDiamonds and self.price.gDiamonds > 0 then
        from:reportPetHatchGcubeSuccess()
      elseif self.price.gold and 0 < self.price.gold then
        from:reportPetHatchCoinSuccess()
      end
    end
    if self.decBoxTime then
      from:decBoxTime(packet.boxType, packet.boxIndex, self.decBoxTime)
    else
      from:removeTimeBox(packet.boxType, packet.boxIndex)
    end
  end
end

function ShopBase:buyRecordDetection(packet, from, cfg)
  if cfg.rewardParams.reward[1] and cfg.rewardParams.reward[1].event == "ADD_NEW_PET" then
    from:reportPetBorn()
  end
end

function ShopBase:buyInfoRecord(packet, from)
  local shopInfo = from:getShopInfo()
  local haveBuyCount = from:getHaveBuyCount()
  local poolType = self.randomReward.poolType
  if not haveBuyCount[poolType] then
    haveBuyCount[poolType] = 1
  else
    haveBuyCount[poolType] = haveBuyCount[poolType] + 1
  end
  for i, reward in pairs(self.randomRewardList) do
    if not shopInfo[poolType] then
      shopInfo[poolType] = {}
    end
    table.insert(shopInfo[poolType], reward.subKey)
  end
  from:setShopInfo(shopInfo)
  from:setHaveBuyCount(haveBuyCount)
end

function Shop.BuyByClient(packet, from)
  local cfg = Shop.Cfg(packet.name, from, packet)
  if not cfg:canBuy(packet, from) then
    return
  end
  cfg:updateRandomReward(packet, from)
  if not cfg:buy(packet, from) then
    return
  end
end

RETURN()
