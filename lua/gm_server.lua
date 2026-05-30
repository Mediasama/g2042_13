local GMItem = GM:createGMItem()
local BuiltinGameManager = T(World, "BuiltinGameManager")
local MonthlySignConfig = T(Config, "MonthlySignConfig")
local FragmentConfig = T(Config, "FragmentConfig")
GMItem["template/server"] = function(self)
end
GMItem["g2042\233\128\154\231\148\168/+10000\229\133\131"] = function(self)
  self:addCurrency("gold", 10000, "gm")
end
GMItem["g2042\233\128\154\231\148\168/+N\229\133\131"] = GM:inputStr(function(self, value)
  self:addCurrency("gold", tonumber(value), "gm")
end)
GMItem["g2042\233\128\154\231\148\168/+N\228\184\170\230\152\159\230\152\159"] = GM:inputStr(function(self, value)
  self:addCurrency("star", tonumber(value), "gm")
end)
GMItem["g2042\233\128\154\231\148\168/ltqp"] = function(self)
  self:chatBubbleType(Define.ChatBubbleEffectType.In)
end
GMItem["g2042\233\128\154\231\148\168/\230\184\133\233\153\164\232\189\172\231\155\152\228\191\161\230\129\175"] = function(self)
  self:setDailyGoldCoinTurntableInfo({})
end
GMItem["g2042\233\128\154\231\148\168/remove ltqp"] = function(self)
  self:chatBubbleType(Define.ChatBubbleEffectType.Out)
end
GMItem["g2042\233\128\154\231\148\168/builtinGameOver"] = function(self)
  BuiltinGameManager:leave(nil)
end
GMItem["g2042\233\128\154\231\148\168/\230\184\133\233\153\164\231\173\190\229\136\176\232\174\176\229\189\149"] = function(self)
  self:setSignInfo({})
end
GMItem["g2042\233\128\154\231\148\168/\232\161\165\233\162\134"] = function(self)
  self:supplementGiveTurntableReward()
end
GMItem["g2042\233\128\154\231\148\168/\230\153\174\233\128\154\232\183\145\233\169\172\231\129\175"] = function(self)
  self:sendTopWorldCommonTips("\232\191\153\230\152\175\228\184\128\230\157\161\232\183\145\233\169\172\231\129\175")
end
GMItem["g2042\233\128\154\231\148\168/\231\173\190\229\136\176\230\181\139\232\175\149"] = function(self)
  local signInfo = self:getSignInfo()
  local signTotalCount = MonthlySignConfig:getCfgCountByMonth(signInfo.month)
  if signTotalCount <= signInfo.index then
    signInfo.index = 1
  else
    signInfo.index = signInfo.index + 1
  end
  local signData = MonthlySignConfig:getCfgByMonthAndId(signInfo.month, signInfo.index)
  if signData then
    self:setSignInfo(signInfo)
    self:reward(signData.rewardParams)
    local packet = {
      pid = "OnSignInSuccess",
      month = signInfo.month,
      success = true
    }
    self:sendPacket(packet)
  end
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160\231\162\142\231\137\135A"] = function(self)
  local config = FragmentConfig:getAllCfgs()
  for _, cv in pairs(config) do
    if cv.number == 1 then
      self:reward(cv.rewardParams)
    end
  end
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160\231\162\142\231\137\135B"] = function(self)
  local config = FragmentConfig:getAllCfgs()
  for _, cv in pairs(config) do
    if cv.number == 2 then
      self:reward(cv.rewardParams)
    end
  end
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160\231\162\142\231\137\135C"] = function(self)
  local config = FragmentConfig:getAllCfgs()
  for _, cv in pairs(config) do
    if cv.number == 3 then
      self:reward(cv.rewardParams)
    end
  end
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160\231\162\142\231\137\135D"] = function(self)
  local config = FragmentConfig:getAllCfgs()
  for _, cv in pairs(config) do
    if cv.number == 4 then
      self:reward(cv.rewardParams)
    end
  end
end
GMItem["\229\174\160\231\137\169/newPet"] = function(self)
  if self:checkPetNumOverflow() then
    self:showMsgTip("gui_max_pet_num")
    return
  end
  self:addNewPet(1)
end
GMItem["\229\174\160\231\137\169/GetPet"] = GM:inputStr(function(self, value)
  if self:checkPetNumOverflow() then
    self:showMsgTip("gui_max_pet_num")
    return
  end
  local arr = Lib.splitString(value, ",")
  self:addNewPet(tonumber(arr[1]))
  local petId = self:getCurCarryPetId()
  local petData = self:getPetDataById(petId)
  if not petData then
    return
  end
  local oldActor, oldSkin = self:getPetActorAndSkinById(petId)
  petData.level = tonumber(arr[2] or 1)
  self:updatePetData(petData.id, petData)
  local newActor, newSkin = self:getPetActorAndSkinById(petId)
  self:petLevelUpChangeActor(petId, oldActor, oldSkin, newActor, newSkin)
end, function(self)
  return string.format("%d, %d", 1, 1)
end)
GMItem["\229\174\160\231\137\169/newPetExp"] = function(self)
  local petId = self:getCurCarryPetId()
  self:addPetDataExp(petId, 100)
end
GMItem["g2042\233\128\154\231\148\168/\231\175\174\231\144\131"] = function(self)
  self:addHandItemToQueue("myplugin/hand_basketball")
end
GMItem["g2042\233\128\154\231\148\168/palette"] = function(self)
  self:setMapPos("map_school", {
    x = 45.68,
    y = 11.1,
    z = 44.08
  }, 180, nil, nil, {yaw = 180})
end
GMItem["g2042\233\128\154\231\148\168/jump"] = function(self)
  self:setMapPos("map001", {
    x = 45.58,
    y = 117,
    z = 153.16
  }, 83.15, nil, nil, {yaw = 83.15})
end
GMItem["g2042\233\128\154\231\148\168/\230\184\133\233\153\164\231\164\188\229\140\133\230\149\176\230\141\174"] = function(self)
  self:setValue("recommendCondData", {})
  self:setValue("authList", {})
  self:setDailyGoldCoinTurntableInfo({})
  self:setFirstTurntableLottery(true)
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160\230\137\139\230\140\129\231\137\169"] = function(self)
  if not self.handItems then
    self.handItems = {}
  end
  if self.handItems[1] == "myplugin/hand_buff_1" then
    return
  end
  self:addBuff("myplugin/hand_buff_1")
  table.insert(self.handItems, 1, "myplugin/hand_buff_1")
end
GMItem["g2042\233\128\154\231\148\168/\230\183\187\229\138\160buff"] = GM:inputStr(function(self, value)
  self:addBuff("myplugin/" .. value)
end)
GMItem["S_entity/\229\136\155\229\187\186"] = function(self)
  local fullName = "myplugin/builtin_game_fruit_goods_apple"
  local entitysInfo = {}
  entitysInfo.actorName = "g2020_food.actor"
  entitysInfo.skin = {body = 1}
  entitysInfo.pos = {
    x = self:getPosition().x + 2,
    y = self:getPosition().y,
    z = self:getPosition().z + 2
  }
  entitysInfo.fullName = fullName
  entitysInfo.cfgName = fullName
  entitysInfo.eventCallbackFunc = {
    EVENT_TOUCH = function(mapId, objID, fullName)
      print(" --  eventCallbackFunc EVENT_TOUCH ", mapId, objID, fullName)
    end
  }
  self:createMapClientEntitys(self.map, {
    [1] = entitysInfo
  }, function(eventType, mapId, objID, fullName)
    print(" --  globalCallbackFunc ", eventType, mapId, objID, fullName)
    self:removeMapClientEntity(World:getMapById(mapId), objID)
  end)
end
GMItem.NewLine()
GMItem["S_entity/\230\137\147\229\141\176\229\189\147\229\137\141\231\142\169\229\174\182\231\154\132\229\174\162\230\136\183\231\171\175entity\230\149\176\230\141\174"] = function(self)
  print(" -------------------------- ", self.objID, Lib.v2s(self:data("clientEntitys"), 5))
end
GMItem.NewLine()
GMItem["AAA-S-\230\181\139\232\175\149\229\174\162\230\136\183\231\171\175entity/\233\154\143\230\156\186\229\136\160\233\153\164\228\184\128\228\184\170\229\174\162\230\136\183\231\171\175entity"] = function(self)
  for mapId, entitysInfo in pairs(self:data("clientEntitys")) do
    for objID, info in pairs(entitysInfo) do
      self:removeMapClientEntity(World:getMapById(mapId), objID)
      break
    end
  end
end
GMItem.NewLine()
GMItem["S_entity/\229\136\160\233\153\164\229\189\147\229\137\141map\231\154\132\229\174\162\230\136\183\231\171\175entity"] = function(self)
  self:clearMapClientEntity(self.map)
end
GMItem.NewLine()
GMItem["S_entity/\229\136\160\233\153\164\229\189\147\229\137\141\231\142\169\229\174\182\230\137\128\230\156\137\231\154\132\229\174\162\230\136\183\231\171\175entity"] = function(self)
  self:clearAllClientEntity()
end
GMItem.NewLine()
GMItem["g2042\228\184\138\230\138\165S/\229\140\186\229\159\159"] = function(self)
  print("------------Player in area:", self:getArea())
end
GMItem["g2042\228\184\138\230\138\165S/\228\186\164\228\186\146"] = function(self)
  print("------------Player cur interaction:", self:getCurInteraction())
end
GMItem["g2042\228\184\138\230\138\165S/\229\140\186\229\159\159\230\151\182\233\149\191"] = function(self)
  print("------------Player cur stay time MyHouseTime:", self:getStayTime(Define.AreaTimeType.MyHouseTime))
  print("------------Player cur stay time OtherHouseTime:", self:getStayTime(Define.AreaTimeType.OtherHouseTime))
  print("------------Player cur stay time FriendHouseTime:", self:getStayTime(Define.AreaTimeType.FriendHouseTime))
  print("------------Player cur stay time BusinessTime:", self:getStayTime(Define.AreaTimeType.BusinessTime))
  print("------------Player cur stay time ResidentTime:", self:getStayTime(Define.AreaTimeType.ResidentTime))
  print("------------Player cur stay time PetShopTime:", self:getStayTime(Define.AreaTimeType.PetShopTime))
end
local NewbieServer = require("script_server.newbie.newbie_server")
GMItem["g2042/\232\183\179\232\191\135\229\188\149\229\175\188"] = function(self)
  NewbieServer.Close(self)
  self:setNewcomerStep(Define.FinishGuide)
  if self:getCurManorType() == 0 then
    self:setCurManorType(1)
  end
  self:setAuthInfo("house_auth_1", -1)
end
return GMItem
