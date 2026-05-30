local AreaConfig = T(Config, "AreaConfig")
local getUiStayTotalTime

function Player:getArea()
  if self.map and self.map.id == self:getHouseObjId("homeMap") then
    return "myhouse"
  elseif self:getAreaStatus() == Define.AreaStatus.OtherHouse and self:getVisitUserId() ~= 0 then
    local curVisitId = self:getVisitUserId()
    if self:isFriend(curVisitId) then
      return "infriend"
    end
    return "inother"
  end
  return AreaConfig:getCurAreaByPos(self.map, self:getPosition())
end

function Player:getCurPlayTimeLength()
  local loginTime = self:data("main").loginTime or os.time()
  return os.time() - loginTime
end

local function getCurrency(player, coinName)
  return player:getCurrency(coinName, true) or {}
end

function Player:getCurCoinsNum()
  return getCurrency(self, "gold").count or 0
end

function Player:getCurGCubeNum()
  return getCurrency(self, "gDiamonds").count or 0
end

function Player:getCurPetsNum()
  return Lib.getTableSize(self:getPetData())
end

function Player:getCurFurniturePutNum()
  local manorFurNum = self:getValue("ManorFurNum")
  local manorType = self:getCurManorType()
  local curFurniturePutNum = 0
  for _, v in pairs(manorFurNum[manorType] or {}) do
    curFurniturePutNum = curFurniturePutNum + tonumber(v)
  end
  return curFurniturePutNum
end

function Player:getCurHousesNum()
  return Lib.getTableSize(self:getValue("manorInfo"))
end

function Player:getCurFurnitureNum()
  local furBag = self:getValue("furBag")
  local num = 0
  for _, _ in pairs(furBag or {}) do
    num = num + 1
  end
  return num
end

function Player:getCurLikesNum()
  return self:getLikeNum()
end

function Player:getCurInteraction()
  return self:getLastInteraction()
end

function Player:getStayTime(type)
  local time = self:getAreaStayTime(type)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getUiReportName(uiName)
  return Define.needDataReportUi[uiName] or uiName
end

function Player:getUiOpenLength(uiName)
  return getUiStayTotalTime(uiName)
end

function Player:getCurBuiltinGameType()
  local curVal = self:getCurBuiltinGameVal()
  return curVal and curVal.typ
end

function Player:getCurFriendsNum()
  return Lib.getTableSize(self:getFriends())
end

function Player:getMyHouseStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.MyHouseTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getOtherHouseStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.OtherHouseTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getFriendHouseStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.FriendHouseTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getBusinessStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.BusinessTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getResidentStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.ResidentTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function Player:getPetShopStayTime()
  local time = self:getAreaStayTime(Define.AreaTimeType.PetShopTime)
  if not time then
    return 0
  end
  return 0 < time and time or 0
end

function getUiStayTotalTime(uiName)
  local wnd = UI:getWnd(uiName, true)
  return wnd and wnd:root():getTotalOpenTime() or 0
end

function Player:getUICoinBuyStayTime()
  return getUiStayTotalTime("g2042GoldExchange")
end

function Player:getUIPhoneStayTime()
  return getUiStayTotalTime("phone")
end

function Player:getUIChatStayTime()
  return getUiStayTotalTime("chatMain")
end

function Player:getUIDanceStayTime()
  return getUiStayTotalTime("dance")
end

function Player:getUIFurnitureStayTime()
  local wnd = UI:getWnd("decorationHouse", true)
  if wnd then
    return wnd:getUIDecorationStayTime()
  end
end

function Player:getUIHouseStayTime()
  local wnd = UI:getWnd("decorationHouse", true)
  if wnd then
    return wnd:getUIOutHouseStayTime()
  end
end

function Player:getUIEggBuyStayTime()
  return getUiStayTotalTime("petEggBuyConfirm")
end

function Player:getUIEggStayTime()
  return getUiStayTotalTime("petHatchingDialog")
end

function Player:getUIPetBookStayTime()
  return getUiStayTotalTime("petAtlas2D")
end

function Player:getUIPetStayTime()
  return getUiStayTotalTime("petBag")
end

function Player:getUIFriendStayTime()
  return getUiStayTotalTime("friend")
end

function Player:getCurPetLv()
  local pet = self:getPetDataByPetId(self:getCurCarryPetId())
  if not pet then
    return
  end
  return pet.level
end

function Player:getCurPetId()
  local pet = self:getPetDataByPetId(self:getCurCarryPetId())
  if not pet then
    return
  end
  return pet.cfgId
end

function Player:getCurPetEggBoxName()
  local boxInfo = self:getTimeBoxInfo(Define.BoxType.PetEgg)
  if boxInfo[1] then
    local eggBoxName = boxInfo[1].name
    return eggBoxName
  end
end

function Player:getPetEggBornTime()
  local boxInfo = self:getTimeBoxInfo(Define.BoxType.PetEgg)
  if boxInfo[1] then
    local startTs = boxInfo[1].startTs or 0
    return os.time() - startTs
  end
end

function Player:getPetUpgradeTime()
  local pet = self:getPetDataByPetId(self:getCurCarryPetId())
  if pet then
    local upgradeTime = pet.upgradeTime or 0
    return os.time() - upgradeTime
  end
end

function Player:getIsVip()
  return self:checkAuth("privilege_gold") or false
end

function Player:getTurntableGotNum()
  local dailyGoldCoinTurntableInfo = self:getDailyGoldCoinTurntableInfo()
  local gotItems = dailyGoldCoinTurntableInfo and dailyGoldCoinTurntableInfo.alreadyGotItems or {}
  return #gotItems
end
