local entityEventEngineHandler = L("entityEventEngineHandler", entity_event)
local events = {}

function entity_event(entity, event, ...)
  if not entity or not entity:isValid() then
    return
  end
  entityEventEngineHandler(entity, event, ...)
  local func = events[event]
  if func then
    func(entity, ...)
  end
end

local function resetPetClickInteractionValue(entity)
  if Me:getCurCarryPetObjId() ~= entity.objID then
    return
  end
  if entity.petClickInteractionValue then
    entity.petClickInteractionValue = nil
  end
end

local function resetClickPlayerObjID(entity)
  if Me.objID == entity.objID then
    if Me.clickPlayerObjID then
      Me.clickPlayerObjID = nil
    end
  elseif Me.clickPlayerObjID == entity.objID then
    Me.clickPlayerObjID = nil
  end
end

function events:moveStatusChange(entityId, newState, oldState)
  local entity = World.CurWorld:getObject(entityId)
  if not entity or not entity:isValid() then
    return
  end
  resetPetClickInteractionValue(entity)
  resetClickPlayerObjID(entity)
end

function events:entityTouchAll(entity)
  if self.isMainPlayer and entity.isClientEntity then
    self:touchClientEntity(entity)
  elseif entity.isMainPlayer and self.isClientEntity then
    entity:touchClientEntity(self)
  end
  print("entityTouchAll", self.objID, self:cfg().fullName, entity.objID, entity:cfg().fullName)
end

function events:entityEnter(entity)
  if not (self and self:isValid() and entity and entity:isValid()) or not not entity:isWatch() then
    Lib.logDebug("entity enter client error, self or entity invalid")
    return
  end
  if not self:cfg() or not self:cfg().enterEntityParams then
    Lib.logDebug("entity enter client error, no enter cfg")
    return
  end
  local params = self:cfg().enterEntityParams
  if entity.isMainPlayer and params.showTransitions then
    UI:getWnd("gameMain"):showTransitions()
  end
  if params.playSound and entity.objID == Me.objID then
    Me.enterSoundId = Me:playSound(params.playSound)
  end
  if params.functionName and EntityClient.EnterProp[params.functionName] then
    World.Timer(1, function()
      if self:isValid() then
        Lib.logDebug("entity enter client", self.objID, self:cfg().fullName, params.functionName)
        EntityClient.EnterProp[params.functionName](self, params, entity)
      end
    end)
  end
end

function events:entityLeave(entity)
end

function events:entityHit(entity, hitPos, hitNormal, hitDistance)
end
