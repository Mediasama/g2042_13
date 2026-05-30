local path = Root.Instance():getGamePath():gsub("\\", "/") .. "lua/gm_client.lua"
local file, err = io.open(path, "r")
local GMItem
if file then
  GMItem = require("gm_client")
  file:close()
end
GMItem = GMItem or GM:createGMItem()
GMItem["\230\180\190\229\175\185/\229\184\174\229\138\169"] = function(self)
  UI:openWnd("g2042PartyHelp")
end
GMItem["\230\180\190\229\175\185/\228\191\161\230\129\175\232\174\190\231\189\174"] = function(self)
  UI:openWnd("g2042PartySetting", {
    myPartyName = "diao\229\164\167\231\154\132\232\175\180\228\184\128\228\184\139",
    myPartyDesc = "stop looking. It's you"
  })
end
GMItem["\230\180\190\229\175\185/\229\136\155\229\187\186\231\149\140\233\157\162"] = function(self)
  UI:openWnd("g2042PartyCreate")
end
