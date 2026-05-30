local Player = _ENV.Player
local PlayerDBMgr = T(Lib, "PlayerDBMgr")
local ManorManager = T(World, "ManorManager")

function Player:syncFreePartyCount()
  AsyncProcess.getCreateFreePartyCount(self.platformUserId, function(ret)
    if not self or self.removed then
      return
    end
    if ret.code == 1 then
      print("-------createFreePartyCount--------", ret.data, World.cfg.partySetting.createFreePartyCount)
      self:setValue("createFreePartyCount", World.cfg.partySetting.createFreePartyCount - ret.data)
    end
  end)
end

function Player:initiateCreateParty(params)
  if self:getPartyMasterId() == self.platformUserId then
    self:sendPacket({
      pid = "createPartyFailTip",
      tipType = Define.CREATE_PARTY_FAIL.IN_MY_PARTY
    })
    return
  end
  local partyInfo = World.cfg.partySetting.partyInfo[params.index]
  if not partyInfo then
    self:sendPacket({
      pid = "createPartyFailTip",
      tipType = Define.CREATE_PARTY_FAIL.NOT_INFO
    })
    return
  end
  local createType = Define.CreatePartyType.NOT_FREE
  local createFreePartyCount = self:getValue("createFreePartyCount")
  print("-----createFreePartyCount------", createFreePartyCount)
  if params.createType == Define.CreatePartyType.FREE and partyInfo.canUseFree and 0 < createFreePartyCount then
    createType = Define.CreatePartyType.FREE
  end
  local price = partyInfo.price
  if createType == Define.CreatePartyType.FREE then
    price = 0
  end
  local requestBody = {
    userId = self.platformUserId,
    name = World.getEntityOriginalName(self.name),
    currency = Define.Money.Diamond,
    quantity = price,
    partyName = params.partyName,
    partyDesc = params.partyDesc,
    time = partyInfo.time,
    maxPlayerNum = partyInfo.partyMaxPlayer,
    createType = createType
  }
  PartyManager.Party:onCreateParty(self, requestBody)
end

function Player:getFriendPartyList()
  AsyncProcess.getFriendPartyInfo(self.platformUserId, function(ret)
    if not self or self.removed then
      return
    end
    print("fffffffffffffffff", Lib.v2s(ret))
    if ret.code == 1 and ret.data then
      self:sendPacket({
        pid = "backPartyList",
        listType = Define.PartyListType.friend,
        data = ret.data
      })
    end
  end)
end

function Player:updatePartyListPageInfo(listType, pageNo, pageSize)
  AsyncProcess.getPartyListByListTypeAndPage(listType, pageNo, pageSize, function(ret)
    if not self or self.removed then
      return
    end
    if ret.code == 1 and ret.data then
      self:sendPacket({
        pid = "backPartyList",
        listType = listType,
        data = ret.data
      })
    end
  end)
end

local function JoinPartyFail(self, failType)
  self:sendPacket({
    pid = "joinPartyFail",
    failType = failType
  })
end

function Player:joinTheParty(targetId)
  AsyncProcess.GetPartyInfo(targetId, function(ret)
    if not self or self.removed then
      return
    end
    print("----join--ret------", Lib.v2s(ret))
    if ret.code == 1 and ret.data then
      if self.platformUserId ~= targetId then
        if ret.data.curPlayerNum >= ret.data.maxPlayerNum then
          JoinPartyFail(self, Define.JOIN_FAIL_TYPE.PLAYER_MAX)
          return
        end
        if ret.data.leftTime / 1000 - os.time() <= 10 then
          JoinPartyFail(self, Define.JOIN_FAIL_TYPE.OVER)
          return
        end
      end
      self:crossServerLogin(tonumber(targetId))
    else
      JoinPartyFail(self, Define.JOIN_FAIL_TYPE.ERROR)
    end
  end)
end

function Player:getLoveNumByTargetId(targetId)
  AsyncProcess.getLoveNum(targetId, function(ret)
    if not self or self.removed then
      return
    end
    if ret.code == 1 and ret.data then
      self:sendPacket({
        pid = "updateLoveNum",
        loveNum = ret.data
      })
    end
  end)
end

function Player:onApplyParty(params)
  AsyncProcess.applyParty(self.platformUserId, params.partyName, params.partyDesc, function(ret)
    if not self or self.removed then
      return
    end
    self:sendPacket({
      pid = "partyDecRevisedFeedback",
      feedback = ret.code
    })
  end)
end

function Player:updateCanGiveLikeInfo()
  local giveLikeInfo = self:getValue("giveLikeInfo")
  local oldTime = giveLikeInfo.time
  local curTime = os.time()
  if oldTime == 0 then
    giveLikeInfo.time = curTime
    giveLikeInfo.canGiveLike = true
    self:setValue("giveLikeInfo", giveLikeInfo)
    return
  end
  if not Lib.isSameDay(oldTime, curTime) then
    giveLikeInfo.time = curTime
    giveLikeInfo.canGiveLike = true
    self:setValue("giveLikeInfo", giveLikeInfo)
  end
end

function Player:GetCreateFreePartyCount()
  AsyncProcess.getCreateFreePartyCount(self.platformUserId, function(ret)
    if not self or self.removed then
      return
    end
    if ret.code == 1 then
      print("-------createFreePartyCount--------", ret.data, World.cfg.partySetting.createFreePartyCount - ret.data)
      self:setValue("createFreePartyCount", World.cfg.partySetting.createFreePartyCount - ret.data)
    end
  end)
end

local LuaTimer = T(Lib, "LuaTimer")

function Player:partyMasterCrossServer()
  if self.masterCrossServerTimer then
    LuaTimer:cancel(self.masterCrossServerTimer)
    self.masterCrossServerTimer = nil
  end
  print("----partyMasterCrossServer----", self.platformUserId)
  PlayerDBMgr.onSaveLoginDBData(self, function()
    self.masterCrossServerTimer = LuaTimer:scheduleTimer(function()
      print("11111111111111111")
      if self and self:isValid() then
        print("2222222222222222222", World.GameName)
        self:sendGotoOtherGame(self.platformUserId, World.GameName, "")
      else
        print("333333333333333333", World.GameName)
        if self then
          LuaTimer:cancel(self.masterCrossServerTimer)
          self.masterCrossServerTimer = nil
        end
      end
    end, 500, -1)
  end)
end

local function trySetTimerKick(masterId)
  if not Game.partyAlmostOverTimer then
    Game.partyAlmostOverTimer = {}
  end
  if not Game.partyOverTimer then
    Game.partyOverTimer = {}
  end
  if Game.partyOverTimer[masterId] and Game.partyAlmostOverTimer[masterId] then
    return
  end
  print("-----try set party timer-----", masterId)
  AsyncProcess.GetPartyInfo(masterId, function(ret)
    if not (ret.code == 1 and ret.data) or not ret.data.leftTime then
      Lib.logError("----init kick timer --error----", Lib.v2s(ret))
      return
    end
    local leftSecond = ret.data.leftTime / 1000 - os.time()
    print("----init kick timer ------", leftSecond)
    Game.partyAlmostOverTimer[masterId] = World.Timer((leftSecond - 60) * 20, function()
      print("-------PARTY_ALMOST_OVER--------")
      for _, player in pairs(Game.GetAllPlayers()) do
        if player and not player:isValid() then
          player:sendTip(1, "ui_party_almost_over", 60)
        end
      end
      Game.partyAlmostOverTimer[masterId] = nil
    end)
    Game.partyOverTimer[masterId] = World.Timer(leftSecond * 20, function()
      print("-------PARTY_OVER--------")
      for _, player in pairs(Game.GetAllPlayers()) do
        player:sendTip(1, "ui_party_over", 60)
        player:reenterGame()
      end
      print("#######  release party UserManor", masterId)
      Server.CurServer:releaseUserManor(masterId)
      ManorManager:removeManor(masterId)
      Game.partyOverTimer[masterId] = nil
    end)
  end)
end

function Player:tryAddPartyCounter()
  if not Server.CurServer:isGameParty() then
    print("not party server, ignore count")
    return
  end
  local attrInfo = self:getPlayerAttrInfo()
  if not attrInfo.mainInfo.targetUserId then
    Lib.logError("party bug not target", Lib.v2s(attrInfo))
    return
  end
  self:setPartyMasterId(attrInfo.mainInfo.targetUserId)
  trySetTimerKick(attrInfo.mainInfo.targetUserId)
  if attrInfo.mainInfo.targetUserId == self.platformUserId then
    print("party master, ignore count")
    return
  end
  print("-----partyAddPlayer---1", attrInfo.mainInfo.targetUserId)
  AsyncProcess.partyAddPlayer(self.platformUserId, attrInfo.mainInfo.targetUserId, function(ret)
    print("-----partyAddPlayer---2", Lib.v2s(ret))
    if not self or self.removed then
      return
    end
    if ret.code == 1 then
      self.visiting = true
    elseif ret.code == 2029 then
      self:sendTip(1, "ui_party_player_max", 60)
    end
    print("-----partyAddPlayer---3", Lib.v2s(ret))
  end)
end

function Player:tryDecPartyCounter()
  if not Server.CurServer:isGameParty() or not self.visiting then
    return
  end
  local attrInfo = self:getPlayerAttrInfo()
  if not attrInfo.mainInfo.targetUserId or attrInfo.mainInfo.targetUserId == self.platformUserId then
    return
  end
  print("-----partyDecPlayer---1", attrInfo.mainInfo.targetUserId)
  AsyncProcess.partyReducePlayer(self.platformUserId, attrInfo.mainInfo.targetUserId, function(ret)
    print("-----partyReducePlayer---2", Lib.v2s(ret))
  end)
end

function Player:findPartyByUserIdOrName(target)
  AsyncProcess.GetPartyInfo(target, function(ret)
    if not self or self.removed then
      return
    end
    print("-find-----ret------", Lib.v2s(ret))
    self:sendPacket({
      pid = "backFindPartyInfo",
      code = ret.code,
      PartyInfo = ret.data
    })
  end)
end

function Player:topWorldTips(msgInfo, event, params)
  self:sendPacket({
    pid = "worldCommonTips",
    msgInfo = msgInfo,
    event = event,
    params = params
  })
end

function Player:inviteParty(leftNum, key)
  local inviterUserId = self.platformUserId
  local factor = World.cfg.partySetting.partyInviteNumFactor or 1
  UserInfoCache.LoadCacheByUserIds({inviterUserId}, function()
    local selfInfo = UserInfoCache.GetCache(inviterUserId)
    print("cacheeeeeeeeeeee", Lib.v2s(selfInfo))
    local content = {
      key = key,
      userId = inviterUserId,
      name = self.name,
      count = math.floor(factor * leftNum),
      regionId = self:data("mainInfo").regionId or 0,
      lang = selfInfo.language
    }
    AsyncProcess.SendBroadcastMessage(nil, content, Define.BROADCAST_SEND_MSG, "game")
  end)
end

function Player:createVoiceRoom()
  if Game.voiceRoomId == "creating" then
    return
  end
  AsyncProcess.CreateVoiceRoom(self.platformUserId, function(roomId)
    for _, entity in pairs(Game.GetAllPlayers()) do
      if entity.isPlayer then
        entity:setPartyVoiceRoomId(roomId)
      end
    end
    print("voice room", roomId, self.platformUserId)
    Game.voiceRoomId = roomId
  end)
  Game.voiceRoomId = "creating"
end

function Player:tryEndMyParty()
  if not Server.CurServer:isGameParty() then
    print("not party server, ignore count")
    return
  end
  local attrInfo = self:getPlayerAttrInfo()
  if not attrInfo.mainInfo.targetUserId then
    Lib.logError("party bug not target", Lib.v2s(attrInfo))
    return
  end
  if attrInfo.mainInfo.targetUserId ~= self.platformUserId then
    print("not my party, ignore end")
    return
  end
  local userId = self.platformUserId
  AsyncProcess.partyEndByMaster(userId, function(ret)
    print("----get--ret------", Lib.v2s(ret))
    if ret.code ~= 1 then
      return
    end
    print("#######  release party UserManor", userId)
    Server.CurServer:releaseUserManor(userId)
    ManorManager:removeManor(userId)
    for _, player in pairs(Game.GetAllPlayers()) do
      if player and player:isValid() then
        print("master end party, kick", userId)
        player:sendTip(1, "ui_party_over_manual", 60)
        player:reenterGame()
      end
    end
    if Game.partyAlmostOverTimer[userId] then
      Game.partyAlmostOverTimer[userId]()
      Game.partyAlmostOverTimer[userId] = nil
    end
    if Game.partyOverTimer[userId] then
      Game.partyOverTimer[userId]()
      Game.partyOverTimer[userId] = nil
    end
  end)
end
