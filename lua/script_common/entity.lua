local ValueDef = T(Entity, "ValueDef")
local PetConfig = T(Config, "PetConfig")
ValueDef.cameraViewCache = {
  false,
  false,
  true,
  false,
  nil,
  false
}
ValueDef.petData = {
  false,
  false,
  false,
  false,
  {},
  true
}
ValueDef.curPetStatus = {
  false,
  false,
  true,
  false,
  nil,
  false
}
ValueDef.petStatusAddGold = {
  false,
  true,
  true,
  false,
  0,
  false
}
ValueDef.curCarryPetId = {
  false,
  false,
  true,
  false,
  0,
  true
}
ValueDef.curCarryPetObjId = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.timeBoxInfos = {
  false,
  false,
  false,
  false,
  {},
  true
}
ValueDef.builtinGamesInfo = {
  false,
  false,
  true,
  false,
  nil,
  true
}
ValueDef.curBuiltinGameVal = {
  false,
  true,
  false,
  false,
  nil,
  false
}
ValueDef.interactionId = {
  false,
  false,
  true,
  true,
  0,
  false
}
ValueDef.clientGold = {
  false,
  false,
  true,
  false,
  nil,
  true
}
ValueDef.likeList = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.likeNum = {
  false,
  false,
  false,
  false,
  0,
  true
}
ValueDef.reportUiData = {
  false,
  false,
  false,
  false,
  nil,
  false
}
ValueDef.lastLoginTime = {
  false,
  false,
  true,
  false,
  0,
  true
}
ValueDef.guideTargetGather = {
  false,
  false,
  false,
  false,
  {},
  false
}
ValueDef.petEggCaches = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.defaultSkin = {
  false,
  false,
  false,
  false,
  nil,
  false
}
ValueDef.redDotClickList = {
  false,
  true,
  true,
  false,
  {},
  true
}
ValueDef.paletteData = {
  false,
  true,
  false,
  true,
  nil,
  false
}
ValueDef.blackboardData = {
  false,
  true,
  false,
  true,
  {},
  false
}
ValueDef.refuseTransactionUserIDs = {
  false,
  false,
  true,
  true,
  nil,
  false
}
ValueDef.starList = {
  false,
  false,
  false,
  false,
  {},
  true
}
ValueDef.goldIndex = {
  false,
  false,
  true,
  false,
  1,
  true
}
ValueDef.dayLoginTime = {
  false,
  false,
  true,
  false,
  os.time(),
  true
}
ValueDef.dayStar = {
  false,
  false,
  true,
  false,
  0,
  true
}
ValueDef.curNewbieStep = {
  false,
  false,
  true,
  false,
  nil,
  false
}
ValueDef.newcomerStep = {
  false,
  false,
  true,
  true,
  World.cfg.firstGuideStep.starting,
  true
}
ValueDef.finishGuideList = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.guideReleaseStatusSpeed = {
  false,
  false,
  true,
  false,
  nil,
  false
}
ValueDef.manorId = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.curManorType = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.manorInfo = {
  false,
  false,
  false,
  false,
  {},
  false
}
ValueDef.outDecoration = {
  false,
  false,
  true,
  false,
  nil,
  true
}
ValueDef.furBag = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.ManorHouseObjId = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.ManorFurNum = {
  false,
  false,
  true,
  false,
  {},
  false
}
ValueDef.bodyMesh = {
  false,
  false,
  false,
  true,
  {},
  false
}
ValueDef.houseObjMap = {
  false,
  false,
  true,
  false,
  {},
  false
}
ValueDef.axis = {
  false,
  false,
  false,
  true,
  {
    x = 0,
    y = 1,
    z = 0
  },
  false
}
ValueDef.ownerUserId = {
  false,
  false,
  false,
  true,
  0,
  false
}
ValueDef.atlasData = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.areaStatus = {
  false,
  true,
  true,
  false,
  3,
  false
}
ValueDef.visitUserId = {
  false,
  true,
  true,
  false,
  0,
  false
}
ValueDef.lastInteraction = {
  false,
  true,
  true,
  false,
  "",
  false
}
ValueDef.areaStayTime = {
  false,
  true,
  true,
  false,
  {},
  false
}
ValueDef.hookGoldSum = {
  false,
  true,
  true,
  false,
  {time = 0, num = 0},
  true
}
ValueDef.hookGoldTimes = {
  false,
  true,
  true,
  false,
  {time = 0, num = 0},
  true
}
ValueDef.visitInfo = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.firstInit = {
  false,
  true,
  true,
  false,
  true,
  true
}
ValueDef.friendList = {
  false,
  true,
  true,
  false,
  {},
  true
}
ValueDef.readRequestList = {
  false,
  true,
  true,
  false,
  {},
  true
}
ValueDef.freezeTime = {
  false,
  false,
  false,
  true,
  nil,
  false
}
ValueDef.partyEggRandomList = {
  false,
  false,
  false,
  true,
  {},
  false
}
ValueDef.shopInfo = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.haveBuyCount = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.signInfo = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.signInState = {
  false,
  false,
  true,
  false,
  false,
  false
}
ValueDef.fragmentData = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.canSynthetic = {
  false,
  true,
  false,
  false,
  false,
  false
}
ValueDef.bulletScreenStatus = {
  false,
  true,
  true,
  false,
  true,
  true
}
ValueDef.bulletScreenContent = {
  false,
  false,
  false,
  false,
  {},
  true
}
ValueDef.curBulletScreenIndex = {
  false,
  false,
  false,
  false,
  1,
  true
}
ValueDef.sendBulletScreenCount = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.recommendCondData = {
  false,
  true,
  true,
  false,
  {},
  true
}
ValueDef.recordGoldChangeState = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.recommendShowTime = {
  false,
  true,
  true,
  false,
  {},
  true
}
ValueDef.dailyGoldCoinTurntableInfo = {
  false,
  false,
  true,
  false,
  {},
  true
}
ValueDef.firstTurntableLottery = {
  false,
  false,
  true,
  false,
  true,
  true
}
ValueDef.ovenStatus = {
  false,
  false,
  false,
  false,
  0,
  false
}
ValueDef.eatOvenPizzaStatus = {
  false,
  false,
  true,
  false,
  false,
  false
}
ValueDef.cardData = {
  false,
  false,
  true,
  false,
  nil,
  false
}

function Entity:getShopInfo()
  return self:getValue("shopInfo")
end

function Entity:setShopInfo(data)
  self:setValue("shopInfo", data)
end

function Entity:getHaveBuyCount()
  return self:getValue("haveBuyCount")
end

function Entity:setHaveBuyCount(data)
  self:setValue("haveBuyCount", data)
end

function Entity:setCameraViewCache(data, noSync)
  self:setValue("cameraViewCache", data, noSync)
end

function Entity:getCameraViewCache()
  return self:getValue("cameraViewCache") or {}
end

function Entity:setClientGold(data)
  self:setValue("clientGold", data)
end

function Entity:getClientGold()
  return self:getValue("clientGold")
end

function Entity:setCurBuiltinGameVal(data, noSync)
  self:setValue("curBuiltinGameVal", data, noSync)
end

function Entity:getCurBuiltinGameVal()
  return self:getValue("curBuiltinGameVal")
end

function Entity:getBuiltinGamesInfo()
  return self:getValue("builtinGamesInfo")
end

function Entity:getBuiltinGameTypeInfo(typ)
  local data = self:getValue("builtinGamesInfo") or {}
  return data[typ] or {}
end

function Entity:setBuiltinGamesInfo(data, noSync)
  self:setValue("builtinGamesInfo", data, noSync)
end

function Entity:setSingleBuiltinGameInfo(typ, data)
  local all_data = self:getValue("builtinGamesInfo")
  all_data[typ] = data
  self:setBuiltinGamesInfo(all_data)
end

function Entity:getAllTimeBox()
  return self:getValue("timeBoxInfos")
end

function Entity:getTimeBoxInfo(type)
  local boxInfos = self:getValue("timeBoxInfos")
  if not boxInfos[type] then
    return {}
  end
  return boxInfos[type]
end

function Entity:updateTimeBoxInfo(type, info)
  local boxInfos = self:getValue("timeBoxInfos")
  boxInfos[type] = info
  self:setValue("timeBoxInfos", boxInfos, true)
end

function Entity:getManorId()
  return self:getValue("manorId")
end

function Entity:setManorId(value)
  self:setValue("manorId", value)
end

function Entity:getManorInfo(typ)
  local manorInfo = self:getValue("manorInfo")
  if not manorInfo[typ] then
    return {}
  end
  return manorInfo[typ]
end

function Entity:getCurManorType()
  return self:getValue("curManorType")
end

function Entity:setCurManorType(value)
  self:setValue("curManorType", value)
end

function Entity:getLeftFurNum(furName)
  local allNum = self:getFurNum(furName)
  local manorFurNum = self:getValue("ManorFurNum")
  local manorType = self:getCurManorType()
  local usedNum = manorFurNum[manorType][furName] or 0
  return allNum - usedNum
end

function Entity:getPetData()
  return self:getValue("petData")
end

function Entity:setPetData(id, value)
  local data = self:getPetData()
  data[id] = value
  self:setValue("petData", data, true)
end

function Entity:getPetDataByPetId(petId)
  return self:getPetData()[petId]
end

function Entity:getCurStatus(key, typ)
  local owner = self:owner()
  local curVal
  if self:cfg().entityType == Define.EntityType.Pet or typ == Define.EntityType.Pet then
    curVal = owner:getValue("curPetStatus")
  end
  if not key then
    return curVal
  else
    return curVal and curVal[key]
  end
end

function Entity:setCurStatus(key, value, noSync, typ)
  local curVal = self:getCurStatus(nil, typ) or {}
  if key then
    curVal[key] = value
  else
    curVal = value
  end
  if self:cfg().entityType == Define.EntityType.Pet or typ == Define.EntityType.Pet then
    self:owner():setValue("curPetStatus", curVal, noSync)
  else
  end
end

function Entity:getCurCarryPetId()
  return self:getValue("curCarryPetId")
end

function Entity:setCurCarryPetId(petId)
  self:setValue("curCarryPetId", petId)
end

function Entity:getCurCarryPetObjId()
  return self:getValue("curCarryPetObjId")
end

function Entity:setCurCarryPetObjId(petId)
  self:setValue("curCarryPetObjId", petId)
end

function Entity:getInteractionId()
  return self:getValue("interactionId")
end

function Entity:setInteractionId(id)
  self:setValue("interactionId", id)
end

function Entity:addFur(furName, count)
  local furBag = self:getValue("furBag")
  local addNum = count or 1
  if not furBag[furName] then
    furBag[furName] = addNum
  else
    furBag[furName] = furBag[furName] + addNum
  end
  self:setValue("furBag", furBag)
end

function Entity:getFurNum(furName)
  local furBag = self:getValue("furBag")
  if not furBag[furName] then
    furBag[furName] = 0
  end
  if World.cfg.freeFurList and World.cfg.freeFurList[furName] then
    return furBag[furName] + World.cfg.freeFurList[furName]
  end
  return furBag[furName]
end

function Entity:setManorFurNum(value)
  self:setValue("ManorFurNum", value)
end

function Entity:getLeftFurNum(furName)
  local allNum = self:getFurNum(furName)
  local manorFurNum = self:getValue("ManorFurNum")
  local manorType = self:getCurManorType()
  local usedNum = manorFurNum[manorType][furName] or 0
  return allNum - usedNum
end

function Entity:setHouseObjMap(key, objId)
  local map = self:getValue("houseObjMap")
  map[key] = objId
  self:setValue("houseObjMap", map)
  if key == "outSideDoor" and self.isPlayer and not World.isClient then
    local outSideDoor = World.CurWorld:getEntity(objId)
    if outSideDoor then
      self:sendPacket({
        pid = "UpdateOutsideDoorData",
        map = outSideDoor.map and outSideDoor.map.name or "map001",
        pos = outSideDoor:getPosition()
      })
    end
  end
end

function Entity:getHouseObjId(key)
  local map = self:getValue("houseObjMap")
  if not map[key] then
    return 0
  end
  return map[key]
end

function Entity:updateBodyMesh(body, mesh, tga, noSync)
  local bodyMesh = self:getValue("bodyMesh")
  if not bodyMesh[body] then
    bodyMesh[body] = {}
  end
  bodyMesh[body][mesh] = tga
  self:setValue("bodyMesh", bodyMesh, noSync)
end

function Entity:getBodyMesh()
  return self:getValue("bodyMesh")
end

function Entity:setBodyMesh(bodyMesh)
  return self:setValue("bodyMesh", bodyMesh)
end

function Entity:getAtlasData()
  return self:getValue("atlasData")
end

function Entity:setAtlasData(data)
  self:setValue("atlasData", data)
end

function Entity:getCarrier()
  return World.CurWorld:getEntity(self.rideOnId)
end

function Entity:isPetMaxLevel()
  local ret = false
  
  local function isMax(owner)
    local petData = owner:getPetDataByPetId(owner:getCurCarryPetId())
    if not petData then
      return
    end
    local petCfgId = petData.cfgId
    if not petCfgId then
      return
    end
    local maxLevel = PetConfig:getMaxLevelById(petCfgId)
    return maxLevel <= petData.level
  end
  
  if self:cfg().entityType == Define.EntityType.Pet then
    ret = isMax(self:owner())
  elseif self.isPlayer and (not World.isClient or Me.objID == self.objID) then
    ret = isMax(self)
  end
  return ret
end

function Entity:setVisitInfo(data)
  self:setValue("visitInfo", data or {})
end

function Entity:getVisitInfo()
  return self:getValue("visitInfo")
end

function Entity:setAreaStatus(status)
  self:setValue("areaStatus", status)
end

function Entity:getAreaStatus()
  return self:getValue("areaStatus")
end

function Entity:setVisitUserId(userId)
  self:setValue("visitUserId", userId)
end

function Entity:getVisitUserId()
  return self:getValue("visitUserId")
end

function Entity:getAxis()
  return self:getValue("axis")
end

function Entity:setAxis(vec)
  self:setValue("axis", vec)
end

function Entity:setLastInteraction(type)
  self:setValue("lastInteraction", type)
  self:reportPetInteractive()
end

function Entity:getLastInteraction()
  return self:getValue("lastInteraction")
end

function Entity:setAreaStayTime(isStart, type, time)
  local data = self:getValue("areaStayTime")
  if isStart then
    if not data[type] then
      data[type] = {}
    end
    data[type].startTime = time or os.time()
  elseif data[type] and data[type].startTime > 0 and os.time() > data[type].startTime then
    local old = data[type].time or 0
    local cur = os.time() - data[type].startTime
    data[type].time = old + cur
    data[type].startTime = 0
  end
  self:setValue("areaStayTime", data)
end

function Entity:getAreaStayTime(type)
  local data = self:getValue("areaStayTime")
  if data[type] and data[type].time then
    return data[type].time
  end
  return 0
end

function Entity:getLikeNum()
  return self:getValue("likeNum")
end

function Entity:incrLikeNum()
  local num = self:getLikeNum()
  self:setValue("likeNum", num + 1)
  return num + 1
end

function Entity:getLikeList()
  return self:getValue("likeList")
end

function Entity:resetLikeList()
  self:setValue("likeList", {})
end

function Entity:checkCanLike(platformUserId)
  local likeData = self:getLikeList()
  if likeData[platformUserId] then
    return false
  end
  return true
end

function Entity:recordLike(platformUserId)
  local likeData = self:getLikeList()
  likeData[platformUserId] = true
  self:setValue("likeList", likeData)
end

function Entity:setFriends(friends)
  self:setValue("friendList", friends)
end

function Entity:getFriends()
  return self:getValue("friendList")
end

function Entity:isFriend(userId)
  local friends = self:getValue("friendList")
  if friends[tostring(userId)] then
    return true
  end
  return false
end

function Entity:setFirstInit(status)
  self:setValue("firstInit", status)
end

function Entity:getFirstInit()
  return self:getValue("firstInit")
end

function Entity:setHookGoldSum(data)
  self:setValue("hookGoldSum", data)
end

function Entity:getHookGoldSum()
  return self:getValue("hookGoldSum")
end

function Entity:setHookGoldTimes(data)
  self:setValue("hookGoldTimes", data)
end

function Entity:getHookGoldTimes()
  return self:getValue("hookGoldTimes")
end

function Entity:setReadRequestList(readList)
  self:setValue("readRequestList", readList)
end

function Entity:getReadRequestList()
  return self:getValue("readRequestList")
end

function Entity:setSignInfo(data)
  self:setValue("signInfo", data)
end

function Entity:getSignInfo()
  return self:getValue("signInfo")
end

function Entity:setSignInState(canSign)
  return self:setValue("signInState", canSign)
end

function Entity:getSignInState()
  return self:getValue("signInState")
end

function Entity:getLastLoginTime()
  return self:getValue("lastLoginTime")
end

function Entity:updateLastLoginTime()
  self:setValue("lastLoginTime", os.time())
end

function Entity:getStarList()
  return self:getValue("starList")
end

function Entity:resetStarList()
  self:setValue("starList", {})
  self:setGoldIndex(1)
  self:setValue("dayStar", 0)
end

function Entity:addStarList(news)
  local starList = self:getValue("starList")
  for _, info in pairs(news) do
    starList[info.id] = info.num
  end
  self:setValue("starList", starList)
end

function Entity:decStar(id)
  local starList = self:getValue("starList")
  if not starList[id] then
    return false
  end
  starList[id] = starList[id] - 1
  if starList[id] <= 0 then
    starList[id] = nil
    self:setValue("starList", starList)
    self:syncStar()
  else
    self:setValue("starList", starList)
  end
  return true
end

function Entity:getGoldIndex()
  return self:getValue("goldIndex")
end

function Entity:setGoldIndex(value)
  self:setValue("goldIndex", value)
end

function Entity:updateDayLoginTime()
  self:setValue("dayLoginTime", os.time())
end

function Entity:getDayLoginTime()
  return self:getValue("dayLoginTime")
end

function Entity:setNewcomerStep(value)
  self:setValue("newcomerStep", value)
  if value == Define.FinishGuide and self.executeFinishNewcomerStep then
    self:executeFinishNewcomerStep()
  end
end

function Entity:getNewcomerStep()
  return self:getValue("newcomerStep")
end

function Entity:getIsFinishGuide()
  return self:getValue("newcomerStep") == Define.FinishGuide
end

function Entity:getIsFinishGuideStep(step)
  local finishList = self:getFinishGuideList() or {}
  return step and finishList[step] or self:getIsFinishGuide()
end

function Entity:getDayStar()
  return self:getValue("dayStar")
end

function Entity:incrDayStar()
  local newNum = self:getDayStar() + 1
  self:setValue("dayStar", newNum)
end

function Entity:setCurNewbieStep(value)
  if not value then
    return
  end
  self:setValue("curNewbieStep", value)
end

function Entity:setGuideReleaseStatusSpeed(value)
  self:setValue("guideReleaseStatusSpeed", value)
end

function Entity:getGuideReleaseStatusSpeed()
  return self:getValue("guideReleaseStatusSpeed")
end

function Entity:setFragmentData(id, count)
  if count and 0 <= count then
    local fragmentData = self:getValue("fragmentData")
    fragmentData[id] = count
    self:setValue("fragmentData", fragmentData)
  end
end

function Entity:getFragmentData()
  return self:getValue("fragmentData")
end

function Entity:setCanSyntheticState(isCan)
  self:setValue("canSynthetic", isCan)
end

function Entity:getCanSyntheticState()
  return self:getValue("canSynthetic")
end

function Entity:getFinishGuideList()
  return self:getValue("finishGuideList")
end

function Entity:setFinishGuideStep(step)
  if not step then
    return
  end
  local list = self:getFinishGuideList()
  list[step] = true
  self:setValue("finishGuideList", list)
end

function Entity:setOwnerUserId(platformUserId)
  self:setValue("ownerUserId", platformUserId)
end

function Entity:getOwnerUserId()
  return self:getValue("ownerUserId")
end

function Entity:setBulletScreenStatus(isShow)
  self:setValue("bulletScreenStatus", isShow)
end

function Entity:getBulletScreenStatus()
  return self:getValue("bulletScreenStatus")
end

function Entity:getCurBulletScreenIndex()
  return self:getValue("curBulletScreenIndex")
end

function Entity:addCurBulletScreenIndex()
  local index = self:getCurBulletScreenIndex()
  index = index + 1
  local bulletScreenSetting = World.cfg.bulletScreenSetting or {}
  local maxMsgSize = bulletScreenSetting.maxMsgSize or 50
  if index > maxMsgSize then
    index = 1
  end
  self:setValue("curBulletScreenIndex", index)
end

function Entity:addBulletScreenContent(msg)
  local content = self:getBulletScreenContent()
  local curBulletScreenIndex = self:getCurBulletScreenIndex()
  content[curBulletScreenIndex] = msg
  self:setValue("bulletScreenContent", content)
  self:addCurBulletScreenIndex()
  return curBulletScreenIndex
end

function Entity:getBulletScreenContent()
  return self:getValue("bulletScreenContent")
end

function Entity:cleanBulletScreenContent()
  self:setValue("bulletScreenContent", {})
  self:setValue("curBulletScreenIndex", 1)
end

function Entity:getDailyGoldCoinTurntableInfo()
  return self:getValue("dailyGoldCoinTurntableInfo")
end

function Entity:setDailyGoldCoinTurntableInfo(data)
  self:setValue("dailyGoldCoinTurntableInfo", data)
end

function Entity:getFirstTurntableLottery()
  return self:getValue("firstTurntableLottery")
end

function Entity:setFirstTurntableLottery(val)
  self:setValue("firstTurntableLottery", val)
end

function Entity:setRecommendCondData(data)
  self:setValue("recommendCondData", data)
end

function Entity:getRecommendCondData()
  return self:getValue("recommendCondData")
end

function Entity:setRecordGoldChangeState(val)
  self:setValue("recordGoldChangeState", val)
end

function Entity:getRecommendShowTime()
  return self:getValue("recommendShowTime")
end

function Entity:setRecommendShowTime(val)
  self:setValue("recommendShowTime", val)
end

function Entity:getRecordGoldChangeState()
  return self:getValue("recordGoldChangeState")
end

function Entity:resetBulletScreenCount()
  self:setValue("sendBulletScreenCount", {})
end

function Entity:getBulletScreenCount(userId)
  local count = self:getValue("sendBulletScreenCount")
  return count[userId] or 0
end

function Entity:addBulletScreenCount(userId)
  local count = self:getValue("sendBulletScreenCount")
  if not count[userId] then
    count[userId] = 1
  else
    count[userId] = count[userId] + 1
  end
  self:setValue("sendBulletScreenCount", count)
end

function Entity:pushPetEggCache(eggName)
  local caches = self:getValue("petEggCaches")
  table.insert(caches, eggName)
  self:setValue("petEggCaches", caches)
end

function Entity:popPetEgg()
  if not self:canStartTimeBox() then
    Lib.logError("try pop egg, open num limit")
    return false
  end
  local caches = self:getValue("petEggCaches")
  if #caches <= 0 then
    return false
  end
  local eggName = table.remove(caches, 1)
  self:setValue("petEggCaches", caches)
  return eggName
end

function Entity:getEggCacheNum()
  local caches = self:getValue("petEggCaches")
  return #caches
end

function Entity:getDefaultSkin()
  return self:getValue("defaultSkin")
end

function Entity:setDefaultSkin(skins)
  if not skins or not next(skins) then
    return
  end
  self:setValue("defaultSkin", skins)
end

function Entity:setClickRedDot(key)
  local clickList = self:getValue("redDotClickList")
  clickList[key] = 1
  self:setValue("redDotClickList", clickList)
end

function Entity:needShowRedDot(key)
  local clickList = self:getValue("redDotClickList")
  if clickList[key] then
    return false
  end
  return true
end

function Entity:getPetStatusAddGold()
  return self:getValue("petStatusAddGold")
end

function Entity:setPetStatusAddGold(val)
  self:setValue("petStatusAddGold", val)
end

function Entity:getOvenStatus()
  return self:getValue("ovenStatus")
end

function Entity:setOvenStatus(val)
  self:setValue("ovenStatus", val)
end

function Entity:getEatOvenPizzaStatus()
  return self:getValue("eatOvenPizzaStatus")
end

function Entity:setEatOvenPizzaStatus(val)
  self:setValue("eatOvenPizzaStatus", val)
end

function Entity:setPaletteData(value)
  self:setValue("paletteData", value)
end

function Entity:getPaletteData()
  return self:getValue("paletteData")
end

function Entity:setBlackboardData(value)
  self:setValue("blackboardData", value)
end

function Entity:getBlackboardData()
  return self:getValue("blackboardData")
end

function Entity:setFreezeTime(value)
  self:setValue("freezeTime", value)
end

function Entity:getFreezeTime()
  return self:getValue("freezeTime")
end

function Entity:setPartyEggRandomRewardsList(value)
  local data = self:getValue("partyEggRandomList") or {}
  data.rewards = value
  self:setValue("partyEggRandomList", data)
end

function Entity:setPartyEggRandomIdList(isInsert, value)
  local data = self:getValue("partyEggRandomList") or {}
  if not data.objIDs then
    if not isInsert then
      return
    end
    data.objIDs = {}
  end
  data.objIDs[value] = isInsert or nil
  self:setValue("partyEggRandomList", data)
end

function Entity:setPartyEggPlayerPickList(pickType, player_objID)
  if not player_objID then
    return
  end
  local data = self:getValue("partyEggRandomList") or {}
  if not data.playerPicks then
    data.playerPicks = {}
  end
  if not data.playerPicks[pickType] then
    data.playerPicks[pickType] = {}
  end
  local curVal = data.playerPicks[pickType][player_objID] or 0
  data.playerPicks[pickType][player_objID] = curVal + 1
  self:setValue("partyEggRandomList", data)
end

function Entity:resetPartyEggPlayerPickList()
  local data = self:getValue("partyEggRandomList") or {}
  data.playerPicks = {}
  self:setValue("partyEggRandomList", data)
end

function Entity:getPartyEggRandomList(key)
  local data = self:getValue("partyEggRandomList") or {}
  if not key then
    return data
  end
  return data[key] or {}
end

function Entity:getRefuseTransactionUserIDs()
  return self:getValue("refuseTransactionUserIDs") or {}
end

function Entity:setRefuseTransactionUserIDs(value)
  self:setValue("refuseTransactionUserIDs", value)
end

function Entity:setRefuseTargetTransaction(target, isRemove)
  if not target or not target:isValid() then
    return
  end
  local self_data = self:getRefuseTransactionUserIDs()
  local target_data = target:getRefuseTransactionUserIDs()
  local isRefuse = not isRemove or nil
  self_data[target.platformUserId] = isRefuse
  target_data[self.platformUserId] = isRefuse
  self:setRefuseTransactionUserIDs(self_data)
  target:setRefuseTransactionUserIDs(target_data)
end

function Entity:isRefuseTargetTransaction(target)
  if not target or not target:isValid() then
    return
  end
  local self_data = self:getRefuseTransactionUserIDs()
  local target_data = target:getRefuseTransactionUserIDs()
  return self_data[target.platformUserId] or target_data[self.platformUserId]
end

function Entity:setCardData(value)
  self:setValue("cardData", value)
end

function Entity:getCardData()
  return self:getValue("cardData")
end
