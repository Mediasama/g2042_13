local handles = T(Player, "PackageHandlers")
local SPGMHelperServer = T(Lib, "SPGMHelperServer")

function handles:C2SSPGMHandle(packet)
  local player = self
  SPGMHelperServer:onCommandHandle(player, packet)
end
