local path = Root.Instance():getGamePath():gsub("\\", "/") .. "lua/gm_client.lua"
local file, err = io.open(path, "r")
local GMItem
if file then
  GMItem = require("gm_client")
  file:close()
end
GMItem = GMItem or GM:createGMItem()
local SPGMHelperClient = T(Lib, "SPGMHelperClient")
GMItem["\231\137\185\230\157\131VIP/\232\174\190\231\189\174\232\174\162\233\152\133"] = function()
  SPGMHelperClient:GMSetSubscribeState(Me, true)
end
GMItem["\231\137\185\230\157\131VIP/\229\143\150\230\182\136\232\174\162\233\152\133"] = function()
  SPGMHelperClient:GMSetSubscribeState(Me, false)
end
GMItem["\231\137\185\230\157\131VIP/\232\174\190\231\189\174\230\153\174V"] = function()
  SPGMHelperClient:GMSetVipStage(Me, Define.SubscribeVIPStage.Normal)
end
GMItem["\231\137\185\230\157\131VIP/\232\174\190\231\189\174\233\171\152V"] = function()
  SPGMHelperClient:GMSetVipStage(Me, Define.SubscribeVIPStage.Height)
end
GMItem["\231\137\185\230\157\131VIP/\229\143\150\230\182\136VIP"] = function()
  SPGMHelperClient:GMSetVipStage(Me, Define.SubscribeVIPStage.None)
end
GMItem["\231\137\185\230\157\131VIP/\230\184\133\233\153\164\230\149\176\230\141\174"] = function()
  SPGMHelperClient:GMClearData(Me)
end
