local ManorManager = T(World, "ManorManager")
local PetConfig = T(Config, "PetConfig")
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local NewbieServer = require("script_server.newbie.newbie_server")
local PlayerDBMgr = T(Lib, "PlayerDBMgr")

function Player:crossServerLogin(targetUserId)
  PlayerDBMgr.onSaveLoginDBData(self, function()
    if self and self:isValid() then
      self:sendGotoOtherGame(targetUserId, World.GameName, "")
    end
  end)
end

function Player:reenterGame()
  PlayerDBMgr.onSaveLoginDBData(self, function()
    if self and self:isValid() then
      self:sendGotoOtherGame(self.platformUserId, World.GameName, "")
    end
  end)
end

function Player:reenterGameByMode(attributes)
  PlayerDBMgr.onSaveLoginDBData(self, function()
    print("zyy: reenterGameByMode attributes:", attributes)
    if self and self:isValid() then
      self:sendGotoOtherGame(self.platformUserId, World.GameName, "", attributes or "")
    end
  end)
end

function Player:showCommonDialog(event, title, content, btnInfo, context)
  local regId = event and self:regCallBack("dialogTip", {commonDialog = event}, false, true, context)
  local args = {
    title,
    content,
    btnInfo
  }
  self:sendPacket({
    pid = "ShowCommonDialog",
    regId = regId,
    args = args
  })
end

function Player:getManor()
  return ManorManager:getManorById(self:getManorId())
end

function Player:updatePetData(id, data)
  if not self.petList then
    return false
  end
  self.petList[id] = data
  self:setPetData(id, data)
  self:syncPetData(id, data)
  if data then
    self:addAtlasData(data.cfgId, data.level)
  end
  return true
end

function Player:addAtlasData(cfgId, level)
  if level < 3 then
    level = 1
  elseif level < 5 then
    level = 3
  end
  if level ~= 1 and level ~= 3 and level ~= 5 then
    return
  end
  local atlasData = self:getAtlasData()
  local infoId = PetConfig:getInfoId(cfgId, level)
  if not atlasData[infoId] then
    atlasData[infoId] = infoId
    self:setAtlasData(atlasData)
  end
end

function Player:syncAllData(type, data)
  self:sendPacket({
    pid = "SyncAllData",
    type = type,
    data = data
  })
end

function Player:syncPetData(id, data)
  self:sendPacket({
    pid = "SyncPetData",
    id = id,
    data = data
  })
end

function Player:syncBoxInfo(type, index, box)
  self:sendPacket({
    pid = "SyncTimeBox",
    type = type,
    index = index,
    box = box
  })
end

function Player:addTimeBox(type, name)
  if not self:canAddTimeBox(type) then
    if type == Define.BoxType.PetEgg then
      Lib.logDebug("peg egg incr, put cache", name)
      self:pushPetEggCache(name)
    end
    return false
  end
  local boxInfo = self:getTimeBoxInfo(type)
  local index = #boxInfo + 1
  boxInfo[index] = {startTs = -1, name = name}
  Lib.logDebug("add time box", type, name, index)
  self:updateTimeBoxInfo(type, boxInfo)
  self:syncBoxInfo(type, index, boxInfo[index])
  return index
end

function Player:startTimeBox(type, index)
  if not self:canStartTimeBox(type) then
    return false
  end
  local boxInfo = self:getTimeBoxInfo(type)
  if not boxInfo[index] then
    Lib.logError("start box, box not found", type, index)
    return
  end
  boxInfo[index].startTs = os.time()
  self:updateTimeBoxInfo(type, boxInfo)
  self:syncBoxInfo(type, index, boxInfo[index])
end

function Player:removeTimeBox(type, index)
  local boxInfo = self:getTimeBoxInfo(type)
  if not boxInfo[index] then
    Lib.logError("remove box, box not found", type, index)
    return
  end
  boxInfo[index] = nil
  self:updateTimeBoxInfo(type, boxInfo)
  self:syncBoxInfo(type, index, boxInfo[index])
end

function Player:decBoxTime(type, index, time)
  local boxInfo = self:getTimeBoxInfo(type)
  if not boxInfo[index] then
    Lib.logError("dec box time error, not find box", type, index)
    return
  end
  if not boxInfo[index].startTs or boxInfo[index].startTs <= 0 then
    boxInfo[index].startTs = os.time() - time
  else
    boxInfo[index].startTs = boxInfo[index].startTs - time
  end
  boxInfo[index].speedUseCount = boxInfo[index].speedUseCount and boxInfo[index].speedUseCount + 1 or 1
  self:updateTimeBoxInfo(type, boxInfo)
  self:syncBoxInfo(type, index, boxInfo[index])
end

function Player:updateShowPetsOnEnterMap(map, pos)
  local objID = self:getCurCarryPetObjId()
  local entity = World.CurWorld:getEntity(objID)
  if entity then
    entity:setMapPos(map, pos, self:getRotationYaw(), 0)
  end
end

function Player:updateShowPetsOnLeaveMap(map)
  local objID = self:getCurCarryPetObjId()
  local entity = World.CurWorld:getEntity(objID)
  if entity then
    entity:leaveMap()
  end
end

function Player:updateSimpleManorInfo()
  local furNums = {}
  for type, detail in pairs(self:getValue("manorInfo") or {}) do
    furNums[type] = {}
    for index, cfg in pairs(detail.furniture) do
      furNums[type][cfg.fullName] = furNums[type][cfg.fullName] and furNums[type][cfg.fullName] + 1 or 1
    end
  end
  self:setManorFurNum(furNums)
end

function Player:recheckAllInteractionUIs()
  self:sendPacket({
    pid = "RecheckAllInteractionUIs"
  })
end

function Player:resetPetInteractionUI()
  self:sendPacket({
    pid = "ResetPetInteractionUI"
  })
end

function Player:syncPetHeadInfo(objID, operate, status)
  self:sendPacket({
    pid = "SyncPetHeadInfo",
    objID = objID,
    status = status,
    operate = operate
  })
end

function Player:addHandItemToQueue(handItemBuff)
  if not self.handItems then
    self.handItems = {}
  end
  if self.handItems[1] then
    local buffName = table.remove(self.handItems, 1)
    local buff = self:getTypeBuff("fullName", buffName)
    self:removeBuff(buff)
  end
  table.insert(self.handItems, 1, handItemBuff)
  self:updateHandItem()
end

function Player:updateHandItem()
  if self.handItems and self.handItems[1] then
    self:addBuff(self.handItems[1])
  end
  self:setEatOvenPizzaStatus(false)
end

function Player:chatBubbleType(typ)
  if not self:data("main").chatBubbleData then
    self:data("main").chatBubbleData = {timer = nil, oldType = nil}
  end
  local bubble = self:data("main").chatBubbleData
  if bubble.timer then
    bubble.timer()
  end
  
  local function removeAll()
    for _, v in pairs({
      "myplugin/ltqp_1",
      "myplugin/ltqp_2",
      "myplugin/ltqp_3"
    }) do
      self:removeTypeBuff("fullName", v)
    end
  end
  
  if typ == Define.ChatBubbleEffectType.In then
    self:addBuff("myplugin/ltqp_1", 60)
    bubble.timer = self:lightTimer("chat_Bubble_In", 20, function()
      self:addBuff("myplugin/ltqp_2")
    end)
  elseif typ == Define.ChatBubbleEffectType.Out then
    if bubble.oldType == Define.ChatBubbleEffectType.In then
      self:addBuff("myplugin/ltqp_3", 60)
      bubble.timer = self:lightTimer("chat_Bubble_Out", 20, function()
        self:removeTypeBuff("fullName", "myplugin/ltqp_2")
      end)
    else
      removeAll()
    end
  elseif typ == Define.ChatBubbleEffectType.SendMsg then
    removeAll()
    local time_ms = (World.cfg.chatSetting and World.cfg.chatSetting.chatBubbleSetting or {}).time or 5000
    local cd = time_ms / 50
    bubble.timer = self:lightTimer("chat_Bubble_In", cd, function()
      self:chatBubbleType(Define.ChatBubbleEffectType.In)
    end)
  end
  bubble.oldType = typ
end

function Player:playPhone(typ)
  if not self:data("main").playPhoneAction then
    self:data("main").playPhoneAction = {timer = nil, oldType = nil}
  end
  local pAct = self:data("main").playPhoneAction
  if pAct.timer then
    pAct.timer()
  end
  local get2Play = World.cfg.phoneActionTime.get2Play
  local play2Away = World.cfg.phoneActionTime.play2Away
  if typ == Define.Switch.On then
    self:addBuff("myplugin/phone_get")
    pAct.timer = self:lightTimer("play_phone_action", tonumber(get2Play), function()
      self:addBuff("myplugin/phone_play")
    end)
  elseif typ == Define.Switch.Off then
    self:addBuff("myplugin/phone_put_away", tonumber(play2Away))
  end
end

function Player:tickHookGold()
  local setting = World.cfg.hookGoldSetting
  if not setting or setting.num <= 0 then
    return
  end
  if not self.firstHook then
    self.firstHook = true
  else
    local cur = self:getHookGoldTimes()
    local count = setting.num
    local lastTime = cur.time
    local curSum = cur.num
    if self:checkAuth("privilege_gold") then
      count = count + setting.vipAdd
    end
    if not Lib.isSameDay(lastTime, os.time()) then
      curSum = 0
    end
    if not setting.max or curSum < setting.max then
      if setting.max then
        curSum = curSum + 1
      end
      self:addCurrency("gold", count, "hookGold")
      self:sendPacket({
        pid = "ShowHookGoldTip",
        num = count
      })
      self:setHookGoldTimes({
        time = os.time(),
        num = curSum
      })
    end
  end
  self:lightTimer("tickHookGoldTimer", setting.time * 20, function()
    self:tickHookGold()
  end)
end

function Player:getGoldByExchanging(grade)
  local amount = World.cfg.goldCoinExchangeContent[grade]
  if not amount then
    return
  end
  self:consumeDiamonds("gDiamonds", amount.cube, function(ret)
    if ret then
      self:addCurrency("gold", amount.gold, "exchanging")
      self:reportEvent(Define.newDesignEventKey.CoinUpdate, {
        money_type = "gDiamonds",
        amount = -amount.cube,
        shop_name = "exchanging"
      })
      self:bhvLog("diamond_exchange_gold", string.format("diamond exchange gold:diamond:%s,gold:%s", amount.cube, amount.gold))
      return true
    else
      self:noticeNotEnoughMoney("gDiamonds")
    end
  end)
end

function Player:getFurnitureId()
  return self.curFurName or ""
end

function Player:checkBuiltinGamesInfo()
  local latestInfo = self:getBuiltinGamesInfo()
  if not latestInfo then
    local ret = {}
    for _, typ in pairs(Define.BuiltinGameType) do
      ret[typ] = {
        count = 0,
        treasure = 0,
        unfreeze = 0,
        freezeStartTs = 0
      }
    end
    latestInfo = ret
  end
  local timer = self:data("main").builtinGameTimer or {}
  for typ, value in pairs(latestInfo) do
    if value.count ~= 0 and value.unfreeze < os.time() and 0 < value.freezeStartTs then
      local now = os.time()
      local csvCfg = BuiltinGameManagerConfig:getTypeData(typ) or {}
      local remainTime = (now - value.freezeStartTs) % csvCfg.unfreezeCd
      local unfreezeTask = math.floor((now - value.freezeStartTs) / csvCfg.unfreezeCd) * csvCfg.unfreezeTask
      value.count = BuiltinGameManagerConfig:calAfterFreezeTask(typ, value.count, unfreezeTask)
      value.unfreeze = 0
      value.freezeStartTs = 0
      if value.count > 0 then
        value.unfreeze = now + csvCfg.unfreezeCd - remainTime
        value.freezeStartTs = now
      end
      if timer[typ] then
        timer[typ]()
        timer[typ] = nil
      end
    end
  end
  self:setBuiltinGamesInfo(latestInfo)
end

function Player:buyBuiltinGameUnfreeze(gameType, count)
  local bgsInfo = self:getBuiltinGamesInfo()
  if not bgsInfo or not bgsInfo[gameType] then
    return
  end
  local info = bgsInfo[gameType]
  info.unfreeze = 0
  info.freezeStartTs = 0
  info.count = BuiltinGameManagerConfig:calAfterFreezeTask(gameType, info.count, count)
  local csvCfg = BuiltinGameManagerConfig:getTypeData(gameType) or {}
  if 0 < info.count then
    local now = os.time()
    info.unfreeze = now + csvCfg.unfreezeCd
    info.freezeStartTs = now
  end
  local timer = self:data("main").builtinGameTimer or {}
  if timer[gameType] then
    timer[gameType]()
    timer[gameType] = nil
  end
  self:reportEvent(Define.newDesignEventKey.BuyTask, {gameType = gameType})
  self:setSingleBuiltinGameInfo(gameType, info)
end

function Player:autoDataExpire()
  local lastLoginTime = self:getLastLoginTime()
  local nowTime = os.time()
  if not Lib.isSameWeek(lastLoginTime, nowTime) then
  end
  if lastLoginTime and not Lib.isSameDay(lastLoginTime, nowTime) then
    self:resetStarList()
    self:updateDayLoginTime()
    self:resetLikeList()
    self:updateDailyGoldCoinTurntable()
    self:resetBulletScreenCount()
    self:refreshRecommendCondData()
    self:refreshSignIn()
  end
  Plugins.CallPluginFunc("refreshFreeSoundTimes", self)
  self:updateLastLoginTime()
  self:updateStarList()
end

function Player:startNewcomerGuide()
  if self:getIsFinishGuide() then
    return
  end
  self:setGuideStep(nil)
  NewbieServer.CheckExecuteReconnectActivateFunc(self, self:getNewcomerStep())
end

function Player:isOldPlayer()
  local lastLoginTime = self:getLastLoginTime()
  return 0 < lastLoginTime and lastLoginTime < Define.ReleaseVersionTime
end

function Player:tryClearPetBox()
  local boxInfo = self:getTimeBoxInfo(Define.BoxType.PetEgg)
  if not boxInfo or #boxInfo <= 0 then
    return
  end
  local box = boxInfo[1]
  self:removeTimeBox(Define.BoxType.PetEgg, 1)
  local shop = Shop.Cfg(box.name, self)
  shop:updateRandomReward({
    name = "timeBoxExpire"
  })
  self:reward(shop.rewardParams)
end

local oldResLog = Player.resLog

function Player:resLog(args, related)
  oldResLog(self, args, related)
  if args.count == 0 or args.type ~= "currency" then
    return
  end
  self:reportEvent(Define.newDesignEventKey.CoinUpdate, {
    money_type = args.name,
    amount = args.count,
    shop_name = args.reason
  })
end

function Player:showCenterTip(args)
  self:sendPacket({
    pid = "ShowCenterTip",
    args = args
  })
end

function Player:showPetData(opportunity)
  if self and self:isValid() then
    local pets = self:getPetData()
    local count = 0
    for i, pet in pairs(pets) do
      count = count + 1
      print("--master--", self.platformUserId, "--pet-", i, "--data--", pet.cfgName, pet.level, pet.name, pet.birthday)
    end
    print("--pet-count--", count, "-opportunity-", opportunity)
  end
end
