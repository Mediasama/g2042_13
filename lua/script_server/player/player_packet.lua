local handles = T(Player, "PackageHandlers")
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local ManorManager = T(World, "ManorManager")
local NewbieServer = require("script_server.newbie.newbie_server")

function handles:CheckFinishHatch()
  if not self:checkFinishHatch() then
    local petEggData = self:getPetEggData()
    local startTs = petEggData.startTs
    return false, startTs
  end
  return true
end

function handles:ShowFollowPet(packet)
  local curCarryPetId = self:getCurCarryPetId()
  if curCarryPetId ~= 0 then
    self:removePetFromWorld(true)
  end
  local petId = packet.petId
  if petId ~= curCarryPetId then
    self:createPetToWorld(petId)
  end
  return self:getCurCarryPetId()
end

function handles:TransactionOperations(packet)
  self:transactionOperations(packet)
end

function handles:RidingPet()
  self:ridingPet()
end

function handles:CancelRide()
  self:cancelRide()
end

function handles:CancelPetStatus()
  self:cancelPetStatus(true)
end

function handles:SellPet(packet)
  local id = packet.id
  if not id then
    return false
  end
  if self:sellPet(id) then
    local curCarryPetId = self:getCurCarryPetId()
    if curCarryPetId == id then
      self:removePetFromWorld(true)
    end
    return true
  end
  return false
end

function handles:BuiltinGameBuff(packet)
  local typ = packet.typ
  local buffs = packet.buffs
  for _, buff in pairs(buffs or {}) do
    if typ == Define.Operate.Add then
      self:addBuff(buff)
    elseif typ == Define.Operate.Remove then
      self:removeTypeBuff("fullName", buff)
    end
  end
  return true
end

function handles:SwitchEditMode(packet)
  if packet.edit then
    self:addBuff("myplugin/player_decorating_buff")
    local objID = self:getCurCarryPetObjId()
    local entity = World.CurWorld:getEntity(objID)
    if entity then
      entity:addBuff("myplugin/player_decorating_buff")
    end
    local manor = self:getManor()
    if not manor then
      return
    end
    manor:startEdit()
  else
    self:removeTypeBuff("fullName", "myplugin/player_decorating_buff")
    local objID = self:getCurCarryPetObjId()
    local entity = World.CurWorld:getEntity(objID)
    if entity then
      entity:removeTypeBuff("fullName", "myplugin/player_decorating_buff")
    end
    local manor = self:getManor()
    if not manor then
      return
    end
    manor:endEdit()
  end
end

function handles:CheckJoinGame(packet)
  local gameType = packet.gameType
  if not gameType then
    return
  end
  local curBuiltinGameVal = self:getCurBuiltinGameVal()
  if curBuiltinGameVal and next(curBuiltinGameVal) and curBuiltinGameVal.typ ~= Define.BuiltinGameType.None then
    return
  end
  local bgsInfo = self:getBuiltinGamesInfo()
  if not bgsInfo or not bgsInfo[gameType] then
    return
  end
  local csvCfg = BuiltinGameManagerConfig:getTypeData(gameType) or {}
  return bgsInfo[gameType].count < (csvCfg.freezeTask or 1)
end

function handles:TryPickClientGold(_)
  self:tryPickClientGold()
end

function handles:SetFly(packet)
  local rideOnId = self.rideOnId
  local rideOnEntity = World.CurWorld:getEntity(rideOnId)
  if rideOnEntity and rideOnEntity:isValid() then
    rideOnEntity:setPetFly(self)
  end
end

function handles:PetRename(packet)
  return self:petRename(packet.petId, packet.name)
end

function handles:getLikeData(packet)
  local ret = {like = 0, guest = 0}
  local entity = World.CurWorld:getEntity(packet.objID)
  if not (entity and entity.ownerId) or entity.ownerId == 0 then
    return ret
  end
  local owner = World.CurWorld:getEntity(entity.ownerId)
  if not owner or not owner:isValid() then
    return ret
  end
  local manor = owner:getManor()
  if not manor then
    return ret
  end
  return {
    like = owner:getLikeNum(),
    guest = manor:getGuestNum()
  }
end

function handles:visitPlayer(packet)
  if not packet.object then
    return
  end
  local player = Game.GetPlayerByUserId(packet.object)
  if not player then
    return
  end
  local entity = World.CurWorld:getEntity(player.objID)
  if not entity or not entity:isValid() then
    return
  end
  local manor = entity:getManor()
  if not manor or not manor.innerMap then
    return
  end
  manor:addGuest(self)
end

function handles:GetOutMesh(packet)
  local manor = self:getManor()
  if not manor then
    return {}
  end
  if manor.detail.outBodyMesh then
    return manor.detail.outBodyMesh
  end
  return {}
end

function handles:PortalToBusiness(packet)
  local pos = World.cfg.businessPos
  self:setMapPos(pos.map, pos.pos, nil, nil, false, {
    yaw = pos.cameraYaw
  })
end

function handles:PortalToDoor(packet)
  local manor = self:getManor()
  if not manor or not manor.innerMap then
    return
  end
  manor:toOutSideHomePosition(self, true)
end

function handles:PlayPhone(packet)
  self:playPhone(packet.typ)
end

function handles:PlayChatBubbleEffect(packet)
  self:chatBubbleType(packet.typ)
end

function handles:ConsentTradeRequest(packet)
  self:consentTradeRequest(packet.isNoMoreTrade)
end

function handles:RefuseTradeRequest(packet)
  self:refuseTradeRequest(packet.isNoMoreTrade)
end

function handles:CancelTransaction()
  self:cancelTransaction()
end

function handles:GetGoldByExchanging(packet)
  self:getGoldByExchanging(packet.grade)
end

function handles:OnSignIn(packet)
  self:onSignIn(packet)
end

function handles:PickStar(packet)
  self:pickStar(packet.cfgId)
end

function handles:CheckGotoNextStep(packet)
  NewbieServer.CheckGotoNextStep(self, packet.keyType, packet.subKey)
end

function handles:OperateInviteTransport(packet)
  local userId = packet.userId
  local agree = packet.agree
  local player = Game.GetPlayerByUserId(userId)
  if not player then
    return
  end
  local entity = self
  local owner = World.CurWorld:getEntity(player.objID)
  if not (entity and entity:isValid() and entity.isPlayer and not entity:isWatch() and owner and owner:isValid() and owner.isPlayer) or owner:isWatch() then
    return
  end
  if not agree then
    owner:sendTip(2, "tip_refuse_transport", 40)
  else
    if entity:prop("decorating") > 0 or owner:prop("decorating") > 0 then
      entity:sendTip(3, "tip_refuse_decorating", 40)
      return
    end
    local manor = owner:getManor()
    if not manor or not manor.innerMap then
      return
    end
    manor:addGuest(entity)
    local data = {
      pid = "ShowTip",
      tipType = 2,
      textKey = "tip_invite_accept",
      keepTime = 40,
      textArgs = {
        entity.name
      }
    }
    owner:sendPacket(data)
  end
end

function handles:PlayerBeInviteToOtherServer(packet)
  local userId = packet.userId
  local content = Lib.copy(self.otherServerContent)
  if not content or not content[userId] then
    return
  end
  self.otherServerContent[userId] = nil
  self:playerOnVisitOtherServer(userId, content[userId])
end

function handles:teleportToMeOrHouse(packet)
  local objID = packet.objID
  local isToHouse = packet.isToHouse
  local platId = packet.platId
  local entity = World.CurWorld:getEntity(objID)
  if not entity and platId then
    local player = Game.GetPlayerByUserId(platId)
    if player and player:isValid() then
      entity = World.CurWorld:getEntity(player.objID)
    end
  end
  if not entity or not entity:isValid() then
    self:sendTip(2, "gui_player_not_in_current_room", 40)
    return
  end
  if entity:prop("decorating") > 0 then
    self:sendTip(2, "gui_owner_edit_house", 40)
    return
  end
  if isToHouse then
    local manor = entity:getManor()
    if not manor or not manor.innerMap then
      return
    end
    manor:addGuest(self)
    local data = {
      pid = "ShowTip",
      tipType = 2,
      textKey = "tip_invite_accept",
      keepTime = 40,
      textArgs = {
        entity.name
      }
    }
    entity:sendPacket(data)
  else
    if objID == self.objID then
      return
    end
    local pos = entity:getPosition()
    self:setMapPos(entity.map, pos)
    local data = {
      pid = "ShowTip",
      tipType = 2,
      textKey = "gui_player_transfer_to_you_text",
      keepTime = 40,
      textArgs = {
        self.name
      }
    }
    entity:sendPacket(data)
  end
end

function handles:TeleportToSpecificPos(packet)
  local eventArgs = packet.eventArgs
  local pos = Lib.splitString(eventArgs, ",")
  local x = pos[1]
  local y = pos[2]
  local z = pos[3]
  if not (x and y) or not z then
    return
  end
  local targetPos = Lib.v3(x, y, z)
  self:setMapPos("map001", targetPos)
end

function handles:GetBulletScreenData(packet)
  local mapID = packet.mapID
  if not mapID or mapID == 0 then
    return {}
  end
  local userId = ManorManager:getOwnerIdByMap(mapID)
  local owner = Game.GetPlayerByUserId(userId)
  if not owner or not owner:isValid() then
    return {}
  end
  return owner:getBulletScreenContent()
end

function handles:WriteBulletScreen(packet)
  local mapID = packet.mapID
  local msg = packet.msg
  if not (mapID and mapID ~= 0 and msg) or msg == "" then
    return 0
  end
  local userId = ManorManager:getOwnerIdByMap(mapID)
  local owner = Game.GetPlayerByUserId(userId)
  if not owner or not owner:isValid() then
    return 0
  end
  local count = self:getBulletScreenCount(owner.platformUserId)
  if count >= World.cfg.bulletScreenSetting.maxCommentCount then
    return 0
  end
  self:addBulletScreenCount(owner.platformUserId)
  return owner:addBulletScreenContent(msg)
end

function handles:CleanBulletContent(packet)
  return self:cleanBulletScreenContent()
end

function handles:GetHouseOwnerUserID(packet)
  local mapID = packet.mapID
  local userId = ManorManager:getOwnerIdByMap(mapID)
  local owner = Game.GetPlayerByUserId(userId)
  if not owner or not owner:isValid() then
    return 0
  end
  return owner.platformUserId
end

function handles:StartDailyGoldCoinTurntableLottery()
  return self:startDailyGoldCoinTurntableLottery()
end

function handles:TopWorldCommonTips(packet)
  self:sendTopWorldCommonTips(packet.msgInfo)
end

function handles:GuideTimeoutDelivery(packet)
  if not self.GuideProp.timeoutDelivery then
    return
  end
  self.GuideProp.timeoutDelivery(self)
end

function handles:OperatePalette(packet)
  local data = packet.data
  local targetObjID = packet.targetObjID
  local type = packet.type
  local target = World.CurWorld:getEntity(targetObjID)
  if not target then
    return
  end
  if type == "Save" then
    target:setPaletteData(data)
  elseif type == "Close" and targetObjID == self.rideOnId then
    self:clearRide()
  end
end

function handles:OperateBlackboard(packet)
  self:removeTypeBuff("fullName", "myplugin/school_blackboard_buff")
end

function handles:SaveBlackBoardData(packet)
  local targetObjID = packet.targetObjID
  local data = packet.data
  local target = World.CurWorld:getEntity(targetObjID)
  if not target then
    return
  end
  target:setBlackboardData(data)
end

function handles:TradeTarget(packet)
  local target = Game.GetPlayerByUserId(packet.userId)
  if not target or not target:isValid() then
    return
  end
  TradingManager:initiateTradeRequest(self, target)
end

function handles:InviteCP(packet)
  CPManager:showCPInvite(self, packet)
end

function handles:AgreeCP(packet)
  CPManager:setPlayerCPData(self, packet)
end

function handles:RemoveCP(packet)
  CPManager:removePlayerCPData(self)
end

function handles:GetCardDataByUserId(packet)
  CPManager:getCardDataByUserId(self, packet.userId)
end

function handles:CardSaveAutograph(packet)
  CPManager:saveCardAutograph(self, packet.msg)
end

function handles:GiveLikeByCard(packet)
  return CPManager:giveLikeByCard(self, packet.targetId)
end

function handles:GetFriendCPDataByList(packet)
  CPManager:getFriendCPDataByList(self, packet.userIds)
end

function handles:CardDeletePhoto(packet)
  CPManager:DeletePhoto(self, packet.deleteIndex)
end

function handles:CardTopPhoto(packet)
  CPManager:TopPhoto(self, packet.topIndex)
end
