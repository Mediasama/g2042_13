function EntityServer:castSelfDefineSkillCallBack(context)
  local fullName = context.fullName
  
  local skill = Skill.Cfg(fullName)
  if not skill or not skill.callBackSelfDefineSkill then
    return
  end
  local func = self[skill.callBackSelfDefineSkill]
  if not func then
    return
  end
  func(self, context)
end

function EntityServer:castSelfDefineSkillAction(context)
  local obj1 = context.obj1
  local obj2 = context.obj2
  if not (obj1 and obj1:isValid() and obj2) or not obj2:isValid() then
    return
  end
  local rideOnId = obj1.rideOnId
  local rideOnEntity = World.CurWorld:getEntity(rideOnId)
  if rideOnEntity and rideOnEntity:isValid() then
    obj1:clearRide()
  end
  local Obj2RideOnId = obj2.rideOnId
  if Obj2RideOnId == obj1.objID then
    return
  end
  local fullName = context.fullName
  local skill = Skill.Cfg(fullName)
  local rideIndex = skill.rideIndex
  local buffName = skill.buffName
  local castActionTime = skill.castActionTime
  if castActionTime and castActionTime == 0 then
    castActionTime = nil
  end
  for _, obj in pairs({obj1, obj2}) do
    EntityServer.playAction({
      entity = obj,
      actionName = "idle",
      actionTime = 0,
      includeSelf = true
    })
    obj.interactionBuff = obj:addBuff(buffName, castActionTime)
    local interactionId = obj1.objID
    if obj.objID == obj1.objID then
      interactionId = obj2.objID
    end
    obj:setInteractionId(interactionId)
  end
  obj1:rideOn(obj2, false, rideIndex)
  obj2:sendPacket({
    pid = "ShowRideControls",
    isShow = false
  })
end

function EntityServer:castSelfDefineSkillCloseRide(context)
  local player = context.obj1
  if not player or not player:isValid() then
    return
  end
  player:clearRide()
  player:sendPacket({
    pid = "ShowRideControls",
    isShow = true
  })
end

function EntityServer:useHandItems(context)
  local player = context.obj1
  if not player or not player:isValid() then
    return
  end
  if player.handItems and player.handItems[1] then
    local buff = player:getTypeBuff("fullName", player.handItems[1])
    player:removeBuff(buff)
    table.remove(player.handItems, 1)
    local legacyHandItem = buff.cfg.legacyHandItem
    if legacyHandItem then
      self:addHandItemToQueue(legacyHandItem)
    else
      player:updateHandItem()
    end
  end
end

function EntityServer:eatOvenPizza(context)
  local player = context.obj1
  if not player or not player:isValid() then
    return
  end
  player:eatPizza(context)
end
