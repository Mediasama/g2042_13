local SyntheticShop = Shop.GetType("SyntheticShop")
local SyntheticFur = T(Config, "SyntheticFur")

function SyntheticShop:canBuy(packet, from)
  if not packet then
    return
  end
  local count = packet.count
  local furId = packet.furId
  local furSyntheticConfig = SyntheticFur:getCfgById(furId)
  for _, fragmentId in pairs(furSyntheticConfig.fragmentIds) do
    if not from:checkConsumeFragment(from, fragmentId, count) then
      return false
    end
  end
  return true
end

function SyntheticShop:doPay(packet, from)
  local furSyntheticConfig = SyntheticFur:getCfgById(packet.furId)
  for _, fragmentId in pairs(furSyntheticConfig.fragmentIds) do
    from:consumeFragment(from, fragmentId, packet.count)
  end
  Lib.logDebug("cost fragment success, reward now")
  self:rewardCallBack(packet, from)
  return true
end

function SyntheticShop:buy(packet, from)
  return self:doPay(packet, from)
end

function SyntheticShop:rewardCallBack(packet, from)
  local cfg = Shop.Cfg(packet.name, from, packet)
  cfg.rewardParams.reward[1].count = packet.count
  from:reward(cfg.rewardParams, packet)
  self:successNotice(packet, from)
end

function SyntheticShop:successNotice(packet, from)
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
    count = packet.count
  })
end
