function Entity:setClientEntityOwnerId(ownerID)
  if not self.isClientEntity then
    return
  end
  self:data("main").ownerID = ownerID
end

function Entity:getClientEntityOwner()
  if not self.isClientEntity then
    return
  end
  local objID = self:data("main").ownerID
  return objID and World.CurWorld:getEntity(objID)
end

local function doRadiusSth(npc, val)
  local retCancel = {}
  for k, v in pairs(val) do
    if k == "buff" then
      local buff = npc:addClientBuff(v.path)
      table.insert(retCancel, function()
        npc:removeClientBuff(buff)
      end)
    elseif k == "facePlayer" then
      local entityPos = npc:getPosition()
      npc:setMove(0, entityPos, Lib.v3AngleXZ(Lib.v3cut(Me:getPosition(), entityPos)), npc:getRotationPitch(), npc:cfg().posSyncDelay or 1, 0)
    end
  end
  return retCancel
end

function Entity:setDistanceDynamicInfo()
  if not (self and self:isValid()) or not self:cfg().actRadius then
    return
  end
  local radiusInfo = self:cfg().actRadius
  if not self:data("main").actTimer then
    self:data("main").actTimer = {
      timer = nil,
      radiusSth = {}
    }
  end
  local npcData = self:data("main").actTimer
  if npcData.timer then
    npcData.timer()
  end
  local entityPos = self:getPosition()
  npcData.timer = radiusInfo and next(radiusInfo) and self:lightTimer("npc_say_hi_and_effect_timer", 10, function()
    local distance = Lib.getPosDistance(entityPos, Me:getPosition())
    for radius, val in pairs(radiusInfo) do
      radius = tonumber(radius)
      if distance <= radius and (not val.conditions or Lib.canMeetTheCondition(self, Me, val.conditions)) then
        if not npcData.radiusSth[radius] then
          npcData.radiusSth[radius] = doRadiusSth(self, val)
        end
      elseif npcData.radiusSth[radius] then
        for _, func in pairs(npcData.radiusSth[radius]) do
          func()
        end
        npcData.radiusSth[radius] = nil
      end
    end
    return true
  end)
end

function Entity:setClientEntityHeadWnd(info)
  if not (self.isClientEntity and info) or not next(info) then
    return
  end
  local builtinGame = self:getBuiltinGame()
  if builtinGame then
    builtinGame:syncMainNpcHeadInfo(self, info)
  end
end

function Entity:setMainNpc(isMain)
  if not self.isClientEntity or not isMain then
    return
  end
  local builtinGame = self:getBuiltinGame()
  if builtinGame then
    builtinGame:setMainNpc(self)
  end
end
