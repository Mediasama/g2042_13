local Player = _ENV.Player

function Player:joinParty(params)
  Me:sendPacket({
    pid = "JoinTheParty",
    targetId = params.targetId
  })
end

function Player:getVoiceCardTime()
  self:sendPacket({
    pid = "GetVoiceCardTime"
  })
end

function Player:isFriendShip(platformUserId)
  print("-------------isFriendShip-----" .. platformUserId .. " -----------------", Lib.v2s(FriendManager.friendsMap))
  print("-------------isFriendShip-----" .. platformUserId .. " -----------------", Lib.v2s(FriendManager.friendsMap))
  return FriendManager.friendsMap[platformUserId]
end

function Player:partyPlayerData()
  Me:sendPacket({
    pid = "GetPartyPlayersInfo"
  })
end

function Player:tryExitVoiceRoom()
  local oldRoomId = Me:getPartyVoiceRoomId()
  print("exit game,voice room:", oldRoomId)
  if oldRoomId ~= "" then
    CGame.instance:getShellInterface():leaveVoiceRoomKey()
    CGame.instance:getShellInterface():changeLisenterState(false)
    CGame.instance:getShellInterface():changeMicState(false)
  end
end
