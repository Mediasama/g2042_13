local customCheckFuncs = {}

function Player:customCheckCond(checkCond, objID)
  local func = customCheckFuncs[checkCond.funcName]
  if not func then
    print("not defined custom check function! ", checkCond.funcName)
    return false
  end
  return func(Me, checkCond, objID)
end

function customCheckFuncs.CheckShowLikes(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  return Lib.canMeetTheCondition(target, Me, checkCond.conditions)
end

function customCheckFuncs.CheckShowPetTouchUI(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  if Me:getCurCarryPetObjId() ~= targetObjID then
    return false
  end
  if target.rideOnId == Me.objID or Me.rideOnId == targetObjID then
    return false
  end
  if Lib.canMeetTheCondition(target, Me, checkCond.conditions) then
    return true
  end
  return false
end

function customCheckFuncs.CheckShowPetInterruptUI(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  if Me:getCurCarryPetObjId() ~= targetObjID then
    return false
  end
  if Lib.canMeetTheCondition(target, Me, checkCond.conditions) then
    return true
  end
  return false
end

function customCheckFuncs.CheckShowPetFurnitureUI(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  local pet = World.CurWorld:getEntity(Me:getCurCarryPetObjId())
  if not pet then
    return false
  end
  if pet.rideOnId == target.objID then
    return false
  end
  
  local function hadFreeSeats()
    local ridePos = target:cfg().ridePos or {}
    local passengers = target:data("passengers") or {}
    for idx, _ in ipairs(ridePos) do
      if not passengers[idx] then
        return true
      end
    end
    return false
  end
  
  if Lib.canMeetTheCondition(target, Me, checkCond.conditions) and hadFreeSeats() then
    return true
  end
  return false
end

function customCheckFuncs.CheckShowPlayerInteractionUI(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  return Lib.canMeetTheCondition(target, Me, checkCond.conditions)
end

function customCheckFuncs.CheckShowBuyEggInteractionUI(entity, checkCond, targetObjID)
  local target = World.CurWorld:getObject(targetObjID)
  if not target then
    return false
  end
  return Lib.canMeetTheCondition(target, Me, checkCond.conditions)
end

function Player:getStatusInteractionIcon(interactId, idx)
  local retIcon
  local curStatus = Me:getCurStatus(Define.KeyWords.Status, Define.EntityType.Pet)
  
  local function getRetIcon(interactStatus)
    local icon = Define.StatusInteractIcon[interactStatus]
    local ret = icon and icon[Define.StatusSwitch.Normal]
    if curStatus and curStatus == interactStatus then
      ret = icon and icon[Define.StatusSwitch.On]
    end
    return ret
  end
  
  if interactId == self:getCurCarryPetObjId() then
    retIcon = getRetIcon("bored")
  else
    idx = idx or 1
    local interact = World.CurWorld:getEntity(interactId)
    if not interact or not interact:cfg().releaseStatus then
      return
    end
    retIcon = getRetIcon(interact:cfg().releaseStatus[idx])
  end
  return retIcon
end
