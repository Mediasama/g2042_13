local BasketballManager = T(World, "BasketballManager")

function Entity.ClickProp:clickPublicFurniture(params, from)
  if not from:isValid() then
    return
  end
  local owner = World.CurWorld:getEntity(self.ownerId)
  if owner and owner:prop("decorating") > 0 then
    return
  end
  local rps = self:cfg().ridePos or {}
  local passengers = self:data("passengers")
  local idx
  for i, v in pairs(rps) do
    if not passengers[i] then
      idx = i
    end
  end
  if idx then
    from:clearRide()
    if self:cfg().passengerUseAttachPointBuff then
      from:addBuff(self:cfg().passengerUseAttachPointBuff)
    end
    from:rideOn(self, false, idx)
    from.curFurName = self:cfg().fullName
  end
  from:reportFurnitureInteractive()
end

function Entity.ClickProp:click_switch(params, from)
  if not from:isValid() then
    return
  end
  local tvBuffList = self:cfg().tvBuffList
  if not tvBuffList then
    return
  end
  if not self.curBuffIndex then
    self.curBuffIndex = 0
  end
  self.curBuffIndex = self.curBuffIndex + 1
  if self.curBuffIndex > #tvBuffList and self.tvCurrentBuff ~= nil then
    self.curBuffIndex = 0
    self:removeBuff(self.tvCurrentBuff)
    self.tvCurrentBuff = nil
  else
    self.tvCurrentBuff = self:addBuff(tvBuffList[self.curBuffIndex])
  end
end

function Entity.ClickProp:addPizzaSkin(params, from)
  if not from:isValid() then
    return
  end
  from:addPizzaFood(params)
end

function Entity.ClickProp:useOven(params, from)
  if not from:isValid() then
    return
  end
  local OvenStatus = Define.OvenStatus
  local ovenStatus = from:getOvenStatus()
  if ovenStatus == OvenStatus.Free then
    from:ovenStart(self.objID, params)
  elseif ovenStatus == OvenStatus.Working then
    from:ovenWorking(params)
  elseif ovenStatus == OvenStatus.Finish then
    from:getOvenFood(self.objID, params)
  end
end

function Entity.ClickProp:handBasketball(params, from)
  if not from:isValid() then
    return
  end
  if self:cfg().entityType == Define.EntityType.Basketball then
    BasketballManager:destroyBall(self)
  end
  if params.cfg then
    from:addHandItemToQueue(params.cfg)
  end
end

function Entity.ClickProp:addBuff(params, from)
  from:addBuff(params.name)
end
