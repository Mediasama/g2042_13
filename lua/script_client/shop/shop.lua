require("common.shop.entity_shop")
require("script_common.shop.shop")
require("client.shop.base")
require("client.shop.money_shop")
require("script_client.shop.synthetic_shop")
local setting = require("common.setting")
local ShopBase = Shop.GetType("Base")
local lastBuyTime = 0

local function getShopRewardShowInfo(reward)
  local rewardCfg = false
  if reward.type == "Item" then
    rewardCfg = setting:fetch("item", reward.name)
  elseif reward.type == "Entity" then
    rewardCfg = setting:fetch("entity", reward.name)
  elseif reward.type == "Event" and reward.cfg then
    rewardCfg = setting:fetch("shop", reward.cfg)
  end
  local desc = rewardCfg and (rewardCfg.itemintroduction or rewardCfg.desc) or false
  local rewardName = rewardCfg and (rewardCfg.itemname or rewardCfg.name) or false
  local rewardIcon = rewardCfg and rewardCfg.icon or false
  if reward.rewardIcon then
    rewardIcon = reward.rewardIcon
  end
  if reward.desc then
    desc = reward.desc
  end
  if reward.rewardName then
    rewardName = reward.rewardName
  end
  return {
    icon = rewardIcon,
    desc = desc,
    name = rewardName,
    count = reward.count or 1,
    bg = reward.bg or "",
    type = reward.type,
    isMainProp = reward.isMainProp,
    tab = reward.tab or {},
    frameImg = reward.frameImg or ""
  }
end

function ShopBase:getShowInfo()
  local infos = {
    rewards = {},
    price = {},
    cdSource = nil,
    randomPool = {},
    tab = {}
  }
  for k, reward in pairs(self.rewardParams.reward or {}) do
    table.insert(infos.rewards, getShopRewardShowInfo(reward))
  end
  for k, reward in pairs(self.randomReward and self.randomReward.pool or {}) do
    table.insert(infos.randomPool, getShopRewardShowInfo(reward))
  end
  local showPrice = self.price
  if self.specialPrice and self:checkPriceEnough(self.specialPrice, Me) then
    showPrice = self.specialPrice
  end
  if self.shopDisplay then
    infos.shopDisplay = self.shopDisplay
  end
  for coinName, priceCount in pairs(showPrice) do
    if 0 < priceCount then
      table.insert(infos.price, {
        icon = Coin:iconByCoinName(coinName),
        count = priceCount,
        coinName = coinName
      })
    end
  end
  if #infos.price <= 0 then
    infos.price = {
      {
        icon = Coin:iconByCoinName("gold"),
        count = 0,
        coinName = 0
      }
    }
  end
  return infos
end

function Shop.DoBuy(shopName, packet)
  local cfg = Shop.Cfg(shopName, Me, packet)
  packet = packet or {}
  if not cfg:canBuy(packet) then
    Lib.logDebug("no auth to buy")
    if cfg.canNotBuyUIName then
      UI:openWnd(cfg.uiParams.canNotBuyUIName, cfg)
    end
    return
  end
  if 0 < lastBuyTime and World.Now() - lastBuyTime < 100 then
    Me:showMsgTip("tip_lang_buy_waiting_last_end")
    return false
  end
  if cfg.debug then
    print("client Shop.DoBuy -", Me.name, cfg.fullName)
  end
  packet.pid = "BuyShop"
  packet.name = shopName
  packet.fromID = Me and Me.objID
  lastBuyTime = World.Now()
  Player.CurPlayer:sendPacket(packet)
end

function Shop.Buy(shopName, packet)
  local cfg = Shop.Cfg(shopName, Me, packet)
  if cfg.uiParams and cfg.uiParams.confirmUIName then
    UI:openWnd(cfg.uiParams.confirmUIName, shopName, packet)
  else
    Shop.DoBuy(shopName, packet)
  end
end

function Shop.BuySuccess(packet)
  lastBuyTime = 0
  Lib.emitEvent(Event.EVENT_BUY_SUCCESS, packet)
end

RETURN()
