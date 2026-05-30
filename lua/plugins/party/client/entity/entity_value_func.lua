function Entity.ValueFunc:partyVoiceRoomId(roomId, oldRoomId)
  Lib.logInfo("party voice room id:", roomId, oldRoomId)
  
  if not roomId or roomId == "" or oldRoomId and oldRoomId ~= "" then
    Lib.logInfo("set voice:", false)
    CGame.instance:getShellInterface():leaveVoiceRoomKey()
    CGame.instance:getShellInterface():changeLisenterState(false)
    CGame.instance:getShellInterface():changeMicState(false)
  end
  if roomId ~= "" then
    print("set voice", true)
    CGame.instance:getShellInterface():leaveVoiceRoomKey()
    CGame.instance:getShellInterface():EnterVoiceRoomKey(roomId)
    CGame.instance:getShellInterface():changeLisenterState(true)
    CGame.instance:getShellInterface():changeMicState(false)
  end
end

function Entity.ValueFunc:partyMasterId(userId)
  Lib.emitEvent(Event.EVENT_UPDATE_PARTY_MASTER_USER, userId)
end
