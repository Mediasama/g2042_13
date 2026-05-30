local PlayerDBMgr = T(Lib, "PlayerDBMgr")
local LuaTimer = T(Lib, "LuaTimer")

function Player:onPlayerVisit(packet)
  local targetUserId = tonumber(packet.targetUserId)
  local content = packet.content or {}
  local target = Game.GetPlayerByUserId(targetUserId)
  if not target and packet.crossServer then
    self:playerOnVisitOtherServer(targetUserId, content)
    return
  end
  self:playerOnVisit(target, content)
end

function Player:playerOnVisitOtherServer(targetUserId, content)
  self:setVisitInfo(content)
  PlayerDBMgr.onSaveLoginDBData(self, function()
    self.visitCrossServerTimer = LuaTimer:scheduleTimer(function()
      if self and self:isValid() then
        Lib.logInfo("try visit other, out server", self.platformUserId, targetUserId)
        self:sendGotoOtherGame(targetUserId, World.GameName, "")
      end
    end, 500, 1)
  end)
end

function Player:playerOnVisit(targetPlayer, content)
  if not targetPlayer then
    self:sendTip(2, "gui_player_offline", 40)
    return
  end
  local entity = World.CurWorld:getEntity(targetPlayer.objID)
  if not entity or not entity:isValid() then
    self:sendTip(2, "gui_player_offline", 40)
    return
  end
  if entity:prop("decorating") > 0 then
    self:sendTip(2, "gui_owner_edit_house", 40)
    return
  end
  if content.isToHouse then
    local manor = entity:getManor()
    if not manor or not manor.innerMap then
      return
    end
    manor:addGuest(self)
  else
    local pos = entity:getPosition()
    self:setMapPos(entity.map, pos)
    local packet = {
      pid = "ShowTip",
      tipType = 2,
      textKey = "gui_player_transfer_to_you_text",
      keepTime = 40,
      textArgs = {
        self.name
      }
    }
    targetPlayer:sendPacket(packet)
  end
  self:reportTransfer()
  self:sendPacket({
    pid = "UpdateFriendOperationCdTime",
    userId = targetPlayer.platformUserId,
    operationType = "VISIT"
  })
end

function Player:onPlayerInvite(packet)
  local targetUserId = packet.targetUserId
  local owner = World.CurWorld:getEntity(self.objID)
  local content = packet.content or {}
  local crossServer = packet.crossServer
  if not targetUserId then
    return
  end
  local manor = owner:getManor()
  if not manor or not manor.innerMap then
    return
  end
  if type(targetUserId) ~= "table" then
    targetUserId = {
      tonumber(targetUserId)
    }
  end
  local targetIds = {}
  for _, id in ipairs(targetUserId) do
    id = tonumber(id)
    local target = Game.GetPlayerByUserId(id)
    if not target then
      targetIds[#targetIds + 1] = id
    elseif target.map.id == manor.innerMap.id then
      do
        local packet = {
          pid = "ShowTip",
          tipType = 2,
          textKey = "gui_already_in_house_text",
          keepTime = 40
        }
        self:sendPacket(packet)
      end
    else
      self:sendPacket({
        pid = "UpdateFriendOperationCdTime",
        userId = id,
        operationType = "INVITE"
      })
      target:playerInvite(self, content)
    end
  end
  if next(targetIds) and crossServer then
    content.regionId = self:data("mainInfo").regionId or 0
    for _, id in pairs(targetIds) do
      self:sendPacket({
        pid = "UpdateFriendOperationCdTime",
        userId = id,
        operationType = "INVITE"
      })
    end
    AsyncProcess.SendBroadcastMessage(targetIds, content, Define.BROADCAST_INVITE, "user")
  end
end

function Player:playerInvite(owner, content)
  if not owner then
    return
  end
  local packet = {
    pid = "OpenInvitePlayerTransportUI",
    userId = owner.platformUserId
  }
  self:sendPacket(packet)
end

function Player:checkVisitInfo()
  local visitInfo = Lib.copy(self:getVisitInfo())
  if not visitInfo or not visitInfo.userId then
    return
  end
  Lib.logInfo("try visit other", self.platformUserId, visitInfo.userId)
  local targetPlayer = Game.GetPlayerByUserId(visitInfo.userId)
  if targetPlayer and targetPlayer:isValid() then
    Lib.logInfo("visit other in time", self.platformUserId, visitInfo.userId)
    self:playerOnVisit(targetPlayer, visitInfo)
  end
  self:setVisitInfo()
end
