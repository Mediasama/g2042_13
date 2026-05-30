local BuiltinGameManager = T(World, "BuiltinGameManager")
local bm = Blockman.Instance()
local ti = TouchManager:Instance()
local petUIFollow = false

function Player:showPaletteWnd()
  UI:openWnd("palette")
end

function Player:showCommonDialog(params, callBack)
  UI:openWnd("commonDialogC", params, callBack)
end

local lastKeyState = L("lastKeyState", {})

local function checkNewState(key, new)
  if lastKeyState[key] == new then
    return false
  end
  lastKeyState[key] = new
  return true
end

function Player:simulationClickOnScene()
  local touch = ti:getTouch(ti:getActiveTouch())
  if not touch then
    return
  end
  local hit = bm:getRayTraceResult(touch:getTouchPoint(), -1, true, false, false, {})
  local packet = {}
  if hit.type == "ENTITY" then
    packet.targetID = hit.objID
    packet.targetPos = hit.hitPos
  end
  PlayerControl.processClick(hit, packet)
end

function Player:changeCameraMode(mode, decView)
  if not self.map.cfg.diyCameraMode or not self.map.cfg.diyCameraMode[mode] then
    Lib.logError("not find camera mode", mode)
    return
  end
  local cameraCfg = self.map.cfg.diyCameraMode[mode]
  if cameraCfg.personView == 4 then
    Blockman.instance:setPersonView(cameraCfg.personView)
  end
  self:changeCameraView(cameraCfg.pos or Me:getPosition(), cameraCfg.yaw, cameraCfg.pitch, cameraCfg.distance, cameraCfg.smooth)
  Blockman.instance:setCanSwitchView(cameraCfg.canSwitch)
  Blockman.instance:setReachDistance(cameraCfg.reachDistance)
  Me:setProp("reachDistance", cameraCfg.reachDistance)
  if cameraCfg.personView == 3 then
    Blockman.instance:setPersonView(cameraCfg.personView)
  end
  if cameraCfg.edit then
    UI:closeWnd("actionControl")
    UI:closeWnd("gameMain")
    UIMgr:register(UI.openWnd, nil, UI, "decorationHouse", decView or "innerDecoration")
  else
    UI:closeWnd("decorationHouse")
    UI:openWnd("actionControl")
    UI:openWnd("gameMain")
  end
  Me:sendPacket({
    pid = "SwitchEditMode",
    mode = mode,
    edit = cameraCfg.edit
  })
end

function Player:noticeNotEnoughCoin(coinName)
  if coinName == "gold" then
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "gui_lang_not_enough_gold_tip",
      titleText = "gui_lang_not_enough_gold_title"
    }, function(isSure)
      if isSure then
        if not World.cfg.openShop then
          UI:notOpenError()
          return false
        end
        UI:openWnd("g2042GoldExchange")
      end
    end)
  elseif coinName == "star" then
    Client.ShowTip(3, "gui_fragment_star_not_enough", 40)
  end
end

function Player:selectBuiltinGame(gameType)
  if not gameType or gameType == Define.BuiltinGameType.None then
    BuiltinGameManager:leave()
    return
  end
  return BuiltinGameManager:join(gameType)
end

function Player:checkJoinGame(typ)
  if not typ then
    return
  end
  local curGameVal = self:getCurBuiltinGameVal()
  if curGameVal then
    if curGameVal.checkJoinGameDirectReward and curGameVal.typ == typ then
      BuiltinGameManager:tryDirectReward(typ)
    end
  else
    self:csCheckJoinGame(typ, function(isSuccess)
      if isSuccess then
        UI:getWnd("builtinGame"):onShow({typ = typ})
      elseif isSuccess ~= nil then
        UI:getWnd("buyBuiltinGame"):onShow({typ = typ})
      end
    end)
  end
end

function Player:csCheckJoinGame(gameType, cb)
  Me:sendPacket({
    pid = "CheckJoinGame",
    gameType = gameType
  }, cb)
end

function Player:syncPetHeadInfo(objID, operate, status, taskId, ...)
  objID = objID or self:getCurCarryPetObjId()
  if not objID then
    return
  end
  if Me:data("main").hidePetHeadUI and Me:data("main").hidePetHeadUI[objID] then
    return
  end
  if Me:isPetMaxLevel() and operate ~= Define.PetHeadInfo.AddGold then
    UI:closeWnd("petHeadInfo")
    return
  end
  local petHeadUI = UI:openWnd("petHeadInfo", operate, status, taskId, ...)
  if petUIFollow then
    petUIFollow()
  end
  if not petHeadUI then
    return
  end
  petHeadUI:root():SetLevel(100)
  petHeadUI:updateView(operate, status, taskId, ...)
  petUIFollow = UILib.uiFollowObject(petHeadUI:root(), objID, {
    anchor = {x = 0.5, y = 1.3},
    minScale = 0.7,
    maxScale = 1,
    autoScale = true,
    rateTime = 3
  })
end

function Player:petPlayAction(actionName, actionTime)
  local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if not pet then
    return
  end
  if actionName and actionName ~= "" then
    pet:updateUpperAction(actionName, actionTime)
  end
end

function Player:addCameraPos(posDiff, newYaw, newPitch, newDis, smooth)
  local pos = Blockman.instance:viewerRenderPos()
  local yaw = Blockman.instance:viewerRenderYaw()
  local pitch = Blockman.instance:viewerRenderPitch()
  local distance = Blockman.instance:viewerRenderDistance()
  Blockman.instance:setPersonView(4)
  Blockman.instance:changeCameraView(pos, yaw, pitch, distance, 0)
  local newPos = pos + posDiff
  Blockman.instance:changeCameraView(newPos, newYaw or yaw, newPitch or pitch, newDis or distance, smooth or 100)
  self.lastCameraParams = {
    pos = pos,
    yaw = yaw,
    pitch = pitch,
    distance = distance
  }
end

function Player:changeCameraPos(newPos, newYaw, newPitch, newDis, smooth)
  local pos = Blockman.instance:viewerRenderPos()
  local yaw = Blockman.instance:viewerRenderYaw()
  local pitch = Blockman.instance:viewerRenderPitch()
  local distance = Blockman.instance:viewerRenderDistance()
  Blockman.instance:setPersonView(4)
  Blockman.instance:changeCameraView(pos, yaw, pitch, distance, 0)
  Blockman.instance:changeCameraView(newPos, newYaw or yaw, newPitch or pitch, newDis or distance, smooth or 100)
  self.lastCameraParams = {
    pos = pos,
    yaw = yaw,
    pitch = pitch,
    distance = distance
  }
end

function Player:resetCamera(pos, yaw, pitch, dis, smooth)
  if not self.lastCameraParams then
    return
  end
  local cfg = self.lastCameraParams
  local distance = dis
  if World.cfg.cameraCfg.viewModeConfig[4] then
    distance = World.cfg.cameraCfg.viewModeConfig[4].distance or dis
  end
  Blockman.instance:changeCameraView(pos or cfg.pos, yaw or cfg.yaw, pitch or cfg.pitch, distance or cfg.distance, smooth or 100)
  World.Timer(smooth, function()
    Blockman.instance:setPersonView(3)
  end)
end

function Player:playPhone(typ)
  self:sendPacket({pid = "PlayPhone", typ = typ})
end

function Player:getFurnitureType()
  return UI:getWnd("decorationHouse"):GetCurClass()
end

function Player:getFurnitureTitle()
  return UI:getWnd("decorationHouse"):GetCurScene()
end

function Player:getCurBuiltinGameTimeLength()
  local bgVal = self:getCurBuiltinGameVal()
  if not bgVal then
    return
  end
  return os.time() - bgVal.startTS
end

function Player:getFurnitureId()
  if UI:isOpen("decorationHouse") then
    return UI:getWnd("decorationHouse"):GetCurFur()
  end
end

function Player:showExpectation()
  Me:showCommonDialog({
    hideBtns = true,
    msgText = "gui_lang_expectation_tip",
    titleText = "gui_lang_expectation_title"
  })
end

function Player:addReadRequest(data)
  local readList = self:getReadRequestList()
  if data and 0 < #data then
    local needUpdate = false
    for _, userId in pairs(data) do
      if not readList[userId] then
        readList[userId] = true
        needUpdate = true
      end
    end
    if needUpdate then
      self:setReadRequestList(readList)
    end
  end
end

function Player:removeReadRequest(data)
  local readList = self:getReadRequestList()
  if data and 0 < #data then
    local needUpdate = false
    for _, userId in pairs(data) do
      if readList[userId] then
        readList[userId] = nil
        needUpdate = true
      end
    end
    if needUpdate then
      self:setReadRequestList(readList)
    end
  end
end

function Player:consentTradeRequest(isNoMoreTrade)
  Me:sendPacket({
    pid = "ConsentTradeRequest",
    isNoMoreTrade = isNoMoreTrade
  })
end

function Player:refuseTradeRequest(isNoMoreTrade)
  Me:sendPacket({
    pid = "RefuseTradeRequest",
    isNoMoreTrade = isNoMoreTrade
  })
end

function Player:cancelTransaction()
  Me:sendPacket({
    pid = "CancelTransaction"
  })
end

function Player:removeTradeInitiateTipUI()
  if self.tradeInitiateTipUI then
    UI._desktop:RemoveChildWindow1(self.tradeInitiateTipUI)
    GUIWindowManager.instance:DestroyGUIWindow(self.tradeInitiateTipUI)
    self:setTradeInitiateTipUI()
  end
  UI:closeWnd("tradeDialogTip")
end

function Player:getCorrectTime()
  return os.time()
end

function Player:showCentreTip(data)
  local tip = UIMgr:new_widget("inviteTip")
  UI._desktop:AddChildWindow(tip)
  tip:SetTouchable(false)
  data.node = tip
  tip:invoke("showCentreTip", data)
  return tip
end

function Player:setTradeInitiateTipUI(tip)
  self.tradeInitiateTipUI = tip
end

function Player:setCacheOutHousePosition(position)
  self:data("main").cacheOutHousePosition = position
end

function Player:getCacheOutHousePosition()
  return self:data("main").cacheOutHousePosition
end

function Player:startDailyGoldCoinTurntableLottery(callback)
  self:sendPacket({
    pid = "StartDailyGoldCoinTurntableLottery"
  }, callback)
end

function Player:teleportToMyHouse(data)
  local objID = data.objID
  self:sendPacket({
    pid = "teleportToMeOrHouse",
    isToHouse = true,
    objID = objID
  })
end

function Player:teleportNextToMe(data)
  local objID = data.objID
  self:sendPacket({
    pid = "teleportToMeOrHouse",
    isToHouse = false,
    platId = data.platId,
    objID = objID
  })
end

function Player:teleportToSpecificPos(data)
  local eventArgs = data.eventArgs
  self:sendPacket({
    pid = "TeleportToSpecificPos",
    eventArgs = eventArgs
  })
end

local StarposConfig = T(Config, "StarposConfig")
local TempObj = T(World, "TempObj")

function Player:tryRefreshStars(starList)
  if not TempObj.stars then
    TempObj.stars = {}
  end
  local freeSize = World.cfg.pickStarConfig.clientShowLimit
  for id, num in pairs(TempObj.stars) do
    if 0 < num then
      freeSize = freeSize - 1
    end
  end
  if freeSize <= 0 then
    Lib.logDebug("star size limit, return")
    return
  end
  local goodsList = {}
  for id, num in pairs(starList or {}) do
    if not TempObj.stars[id] or num > TempObj.stars[id] then
      Lib.logDebug("create star", id, num)
      TempObj.stars[id] = 0
      local cfg = StarposConfig:getCfgById(id)
      for posKey, pos in pairs(cfg or {}) do
        local goodsInfo = {
          pos = pos,
          curHp = 9999999,
          cfgName = "myplugin/client_gold_star",
          props = {starCfgId = id}
        }
        table.insert(goodsList, goodsInfo)
        TempObj.stars[id] = TempObj.stars[id] + 1
        if num <= TempObj.stars[id] then
          break
        end
      end
      freeSize = freeSize - 1
      if freeSize <= 0 then
        Lib.logDebug("free size limit, other stars hide")
        break
      end
    end
  end
  if 0 < #goodsList then
    self:createMapClientEntitys({mapId = 1, entitysInfo = goodsList})
  end
end

function Player:sendTopWorldCommonTips(msgInfo)
  self:sendPacket({
    pid = "TopWorldCommonTips",
    msgInfo = msgInfo
  })
end

function Player:getPlayerRelationship(targetId)
  if targetId == Me.platformUserId then
    return Define.PlayerRelationship.Me
  end
  local isCP
  local cardData = Me:getCardData()
  if cardData then
    local cpData = cardData.cpData or {}
    local cpUserId = cpData.userId or 0
    isCP = cpUserId == targetId
  end
  if isCP then
    return Define.PlayerRelationship.CP
  elseif FriendManager.friendsMap[targetId] then
    return Define.PlayerRelationship.Friend
  else
    return Define.PlayerRelationship.None
  end
end

function Player:isHaveCP()
  local cardData = Me:getCardData()
  if cardData and cardData.cpData then
    return true
  else
    return false
  end
end

function Player:syncPetHeadUI(value)
  local objID = self:getCurCarryPetObjId()
  if objID == 0 then
    self:closePetHeadUI()
    return
  end
  local operate
  local status = value and value[Define.KeyWords.Status]
  local usedTime = value and value[Define.KeyWords.UsedT]
  local startTime = value and value[Define.KeyWords.StartT]
  local taskId = value and value[Define.KeyWords.TaskId]
  if not value then
    operate = Define.PetHeadInfo.StatusFinish
  elseif usedTime and 0 <= usedTime then
    if startTime and 0 < startTime then
      operate = Define.PetHeadInfo.StatusRelease
    else
      operate = Define.PetHeadInfo.StatusSuspend
    end
  else
    print("Define.PetHeadInfo.StatusBroadcast", status)
    operate = Define.PetHeadInfo.StatusBroadcast
  end
  self:syncPetHeadInfo(nil, operate, status, usedTime, taskId)
  self:recheckAllInteractionUIs()
end

function Player:closePetHeadUI()
  if UI:isOpen("petHeadInfo") then
    UI:closeWnd("petHeadInfo")
    if petUIFollow then
      petUIFollow()
      petUIFollow = false
    end
  end
end

function Player:showPetHeadUIByClient()
  self:syncPetHeadUI(self:getCurStatus(nil, Define.EntityType.Pet))
end

function Player:getFriendCPData(friendList)
  local friendCPDataList = self:data("main").friendCPDataList or {}
  local requestUserIds = {}
  for _, v in pairs(friendList) do
    if not friendCPDataList[v.userId] then
      table.insert(requestUserIds, v.userId)
    end
  end
  if 0 < #requestUserIds then
    Me:sendPacket({
      pid = "GetFriendCPDataByList",
      userIds = requestUserIds
    })
  end
end

function Player:getLocalFriendCPData(userId)
  local friendCPDataList = self:data("main").friendCPDataList or {}
  return friendCPDataList[userId]
end

function Player:savePhoto(info)
  local cardData = self:getCardData() or {}
  local photoList = cardData.photoList or {}
  if #photoList >= World.cfg.maxPhotoCount then
    UI:openWnd("cardDeletePhoto", Define.CardPhotoWndType.Delete, info)
    Me:showCentreTip({
      tip = Lang:toText("gui_card_photo_full"),
      duration = 2
    })
    return
  end
  self:uploadPhoto(info)
end

function Player:uploadPhoto(info)
  local file, errmsg = io.open(info)
  if not file then
    print("[error]  events:onGameActionTrigger , error message :", errmsg)
    return
  end
  file:close()
  local fileName = tostring(Me.platformUserId) .. "_" .. tostring(os.time()) .. ".png"
  AsyncProcess.UploadFile(fileName, info, "photo", function(response)
    if response.code == 1 then
      Lib.logDebug("upload photo success")
      Me:sendTrigger(Me, "SAVE_PHOTO", Me, nil, {
        data = response.data
      })
    end
  end)
end

function Player:checkTenDialogList()
  if not self.curTenDialogList or not self.curTenDialogList[1] then
    self.inShowPetHatchingDialog = false
    return
  end
  local petId = self.curTenDialogList[1].petId
  table.remove(self.curTenDialogList, 1)
  UI:openWnd("petHatchingDialog", {
    notHatchPet = true,
    shopDisplay = {
      name = "gui.limit.time.activity.title"
    },
    petId = petId
  })
end
