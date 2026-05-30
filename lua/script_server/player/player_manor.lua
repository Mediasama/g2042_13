local PlayerDBMgr = T(Lib, "PlayerDBMgr")

local function onSaveManorFunc(player)
  local manorData = {
    curManorType = player:getValue("curManorType"),
    manorInfo = player:getValue("manorInfo")
  }
  return manorData
end

function Player:onGetManorFunc(subKey, data)
  self:setValue("curManorType", data.curManorType)
  self:setValue("manorInfo", data.manorInfo)
end

PlayerDBMgr.registerLoginDBDataRequestFunc(Define.dbHandlerDataKey.manorData, Player.onGetManorFunc, onSaveManorFunc)
