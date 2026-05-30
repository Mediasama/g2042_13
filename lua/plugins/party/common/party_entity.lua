local ValueDef = T(Entity, "ValueDef")
ValueDef.createFreePartyCount = {
  false,
  false,
  true,
  false,
  0,
  false
}
ValueDef.partyVoiceRoomId = {
  false,
  false,
  true,
  false,
  "",
  false
}
ValueDef.partyMasterId = {
  false,
  false,
  true,
  false,
  0,
  false
}

function Entity:setPartyVoiceRoomId(roomId)
  self:setValue("partyVoiceRoomId", roomId)
end

function Entity:getPartyVoiceRoomId()
  return self:getValue("partyVoiceRoomId")
end

function Entity:setPartyMasterId(userId)
  self:setValue("partyMasterId", userId)
end

function Entity:getPartyMasterId()
  return self:getValue("partyMasterId")
end
