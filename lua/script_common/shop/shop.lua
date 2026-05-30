local setting = require("common.setting")
local RandomPoolConfig = T(Config, "RandomPoolConfig")
local CfgMod = setting:mod("shop")
local ShopType = L("ShopType", {})
local ShopConfig = T(Config, "ShopConfig")
local ShopBase = ShopType.Base
if not ShopBase then
  ShopBase = {}
  ShopBase.__index = ShopBase
  ShopType.Base = ShopBase
  
  function ShopBase:preCheckCanBuy(packet, from)
    if not self:checkRecordLimit(from) then
      Lib.logDebug("record error, can't buy")
      return false
    end
    packet = packet or {}
    local compFunc = {
      ["=="] = function(a, b)
        return a == b
      end,
      [">="] = function(a, b)
        return b <= a
      end,
      [">"] = function(a, b)
        return b < a
      end,
      ["<="] = function(a, b)
        return a <= b
      end,
      ["<"] = function(a, b)
        return a < b
      end,
      ["~="] = function(a, b)
        return a ~= b
      end,
      ["!="] = function(a, b)
        return a ~= b
      end
    }
    for _, condition in pairs(self.preCondition or {}) do
      local func = from[condition.valueKey]
      local value = (func and type(func) == "function" and {
        func(from, self, packet)
      } or {
        from:getValue(condition.valueKey)
      })[1]
      local opFunc = compFunc[condition.compType]
      if value == nil or type(opFunc) ~= "function" or not opFunc(value, condition.value) then
        Lib.logDebug("check value", condition.valueKey, value, condition.compType, "false")
        local failTips = condition.failTips
        if failTips then
          if type(failTips) == "table" and failTips.type == "centerTip" then
            from:showCenterTip({
              showTime = failTips.showTime or 40,
              msg = failTips.showText
            })
          else
            from:showMsgTip(condition.failTips)
          end
        end
        return false
      end
      Lib.logDebug("check value", condition.valueKey, value, condition.compType, "true")
    end
    return true
  end
  
  function ShopBase:canBuy(packet, from)
    if not World.cfg.openShop then
      return false
    end
    packet = packet or {}
    if not self:preCheckCanBuy(packet, from) then
      Lib.logDebug("pre condition check error, break", packet.reason)
      return false
    end
    local fullName = packet.name or self.fullName
    local config = ShopConfig:getCfgByShopName(fullName)
    if config and from and from:isValid() then
      local freeCount = from:getFreeShopItemCount(config.id)
      if 0 < freeCount then
        return true
      end
    end
    if self.specialPrice and self:checkPriceEnough(self.specialPrice, from) then
      return true
    end
    if packet.boxType and not self:checkTimePrice(packet, from) then
      return false
    end
    return self:checkPriceEnough(self.price, from, true)
  end
  
  function ShopBase:buy(packet, from)
  end
  
  function ShopBase:checkRecordLimit(from)
    if self.limit and self.limit.num and from:getRecordShop(self.fullName).num >= self.limit.num then
      Lib.logDebug("record limit", from:getRecordShop(self.fullName).num, self.limit.num)
      return false
    end
    return true
  end
  
  function ShopBase:checkPriceEnough(price, from, needNotice)
    if not self.price then
      Lib.logFatal("price must modified!")
    end
    local wallet = from:data("wallet")
    for coinName, priceCount in pairs(price) do
      local asset = wallet[coinName] and wallet[coinName].count or 0
      if coinName == "gDiamonds" then
        asset = asset + (wallet.gameCashCoupon and wallet.gameCashCoupon.count or 0)
      end
      if priceCount > asset then
        if needNotice then
          from:noticeNotEnoughMoney(coinName, self.fullName)
        end
        Lib.logDebug("check price, no enough")
        return false
      end
    end
    return true
  end
  
  function ShopBase:checkTimePrice(packet, from)
    local boxInfo = from:getTimeBoxInfo(packet.boxType)
    if not packet.boxIndex or not boxInfo[packet.boxIndex] then
      return false
    end
    return true
  end
  
  function ShopBase:updateTimePrice(type, index, from)
    if not self.timePrice then
      return true
    end
    if not self.price then
      self.price = {}
    end
    if self.orgPrice then
      self.price = Lib.copy(self.orgPrice)
    else
      self.orgPrice = Lib.copy(self.price)
    end
    local boxInfo = from:getTimeBoxInfo(type)
    if not boxInfo or not boxInfo[index] then
      return false
    end
    self.box = boxInfo[index]
    if self.box.startTs <= 0 then
      return false
    end
    local leftTime = math.max(self.timePrice.timeLength - (os.time() - self.box.startTs), 0)
    local price = math.ceil(leftTime / self.timePrice.perTime * self.timePrice.perPrice)
    if not self.price[self.timePrice.priceType] then
      self.price[self.timePrice.priceType] = 0
    end
    self.price[self.timePrice.priceType] = self.price[self.timePrice.priceType] + price
    return true
  end
end

function Shop.Cfg(name, from, packet)
  if not from and World.isClient then
    from = Me
  end
  local cfg
  if packet and packet.csv then
    local shopConfigs = T(Config, packet.csv)
    cfg = shopConfigs:getCfgById(name)
  else
    cfg = CfgMod:get(name)
  end
  cfg = Lib.copy(cfg)
  if not cfg then
    Lib.logError("shop cfg error", name, Lib.v2s(packet))
    return
  end
  setmetatable(cfg, Shop.GetType(cfg.type))
  if cfg.randomReward and cfg.randomReward.poolType then
    local poolType = cfg.randomReward.poolType
    local poolName, repeatable
    if cfg.randomReward.randomPool then
      poolName, repeatable = Shop.getRandomPoolInfo(name, from, poolType, cfg.randomReward.normalPool)
    end
    cfg.randomReward.pool = RandomPoolConfig:getPool(poolName or poolType)
    if cfg.randomReward.filtrationFun and not World.isClient then
      cfg.randomReward.pool = from[cfg.randomReward.filtrationFun](from, cfg.randomReward, repeatable)
    end
  end
  if packet and packet.boxType then
    cfg:updateTimePrice(packet.boxType, packet.boxIndex, from)
  end
  return cfg
end

function Shop.getRandomPoolInfo(name, from, poolType, normalPool)
  local haveBuyCount = from:getHaveBuyCount()
  local count = haveBuyCount[poolType] or 0
  local poolInfoList = RandomPoolConfig:getPoolInfoByPoolTypeAndCount(poolType, count)
  if not next(poolInfoList) then
    return normalPool, true
  end
  local poolInfo = Lib.randomItemByWeight(1, poolInfoList, false)
  return poolInfo[1].subKey, poolInfo[1].repeatable
end

function Shop.GetType(typ)
  local st = ShopType[typ]
  if not st then
    st = {}
    st.__index = st
    ShopType[typ] = setmetatable(st, ShopType.Base)
  end
  return st
end

local function init()
  local systemShop = World.cfg.systemShop or {}
  for _, cfg in ipairs(systemShop) do
    CfgMod:set(cfg)
  end
end

function CfgMod:onLoad(cfg, reload)
end

init()
RETURN()
