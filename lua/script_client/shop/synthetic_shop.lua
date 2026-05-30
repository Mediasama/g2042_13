local SyntheticShop = Shop.GetType("SyntheticShop")
local SyntheticFur = T(Config, "SyntheticFur")

function SyntheticShop:canBuy(packet)
  if not packet then
    return
  end
  local count = packet.count
  local furId = packet.furId
  local furSyntheticConfig = SyntheticFur:getCfgById(furId)
  local fragmentData = Me:getFragmentData()
  for _, fragmentId in pairs(furSyntheticConfig.fragmentIds) do
    local fragmentCount = fragmentData[fragmentId] or 0
    if count == 0 or count > fragmentCount then
      print("synthetic fragment count error", fragmentCount, count)
      return false
    end
  end
  return true
end
