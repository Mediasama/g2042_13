local entityEventEngineHandler = L("entityEventEngineHandler", entity_event)
local events = {}

function entity_event(entity, event, ...)
  entityEventEngineHandler(entity, event, ...)
  local func = events[event]
  if func then
    func(entity, ...)
  end
end

local function checkEnterEvent(self, params, entity)
  if not params or not params.functionName then
    return
  end
  local func = self[params.functionName]
  if not func then
    return
  end
  func(self, params, entity)
end

local function syncTriggerEventToPassenger(self, params, passengers)
  if params and params.notTriggerEventToPassenger then
    return
  end
  for _, pObjID in pairs(passengers or {}) do
    local passenger = World.CurWorld:getEntity(pObjID)
    if passenger and passenger.isPlayer and passenger:isValid() then
      checkEnterEvent(self, params, passenger)
    end
  end
end

function events:entityEnter(entity)
  if not (self and self:isValid() and entity and entity:isValid()) or not not entity:isWatch() then
    return
  end
  local params = self:cfg().enterEntityParams
  local passengers = entity:data("passengers")
  checkEnterEvent(self, params, entity)
  if not entity.isPlayer then
    syncTriggerEventToPassenger(self, params, passengers)
  end
end

function events:entityLeave(entity)
  if not (self and self:isValid() and entity and entity:isValid()) or not not entity:isWatch() then
    return
  end
  local params = self:cfg().leaveEntityParams
  local passengers = entity:data("passengers")
  checkEnterEvent(self, params, entity)
  if not entity.isPlayer then
    syncTriggerEventToPassenger(self, params, passengers)
  end
end
