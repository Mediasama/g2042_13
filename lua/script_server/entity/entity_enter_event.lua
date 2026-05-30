local ManorManager = T(World, "ManorManager")

local function getManor(ownerId)
  local manor
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    manor = ManorManager:getManorById(Define.PartyManorId)
  else
    local owner = World.CurWorld:getEntity(ownerId)
    if not owner or not owner:isValid() then
      return
    end
    manor = owner:getManor()
  end
  if not manor or not manor.innerMap then
    return nil
  end
  return manor
end

function EntityServer:enterHouse(params, entity)
  if not (self:isValid() and entity:isValid()) or entity:cfg().entityType ~= Define.EntityType.Player then
    return
  end
  local manor = getManor(self.ownerId)
  if not manor then
    Lib.logError("enter house not manor, errorlog", self.ownerId)
    return
  end
  manor:addGuest(entity)
end

function EntityServer:leaveHouse(params, entity)
  if not (self:isValid() and entity:isValid()) or entity:cfg().entityType ~= Define.EntityType.Player then
    return
  end
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    return
  end
  local manor = getManor(self.ownerId)
  if not manor then
    Lib.logError("enter house not manor, errorlog", self.ownerId)
    return
  end
  manor:toOutSideHomePosition(entity)
end

function EntityServer:teleportMapPos(params, entity)
  if not (self:isValid() and entity:isValid()) or not entity.isPlayer then
    return
  end
  if not params.map or not params.pos then
    return
  end
  entity:setMapPos(params.map, params.pos, params.yaw or 0, nil, nil, {
    yaw = params.yaw or 0,
    pitch = params.pitch
  })
end

function EntityServer:addBuffByEntityEnter(params, entity)
  if not self:isValid() or not entity:isValid() then
    return
  end
  entity:addBuff(params.buff, nil, self)
end

function EntityServer:removeBuffByEntityEnter(params, entity)
  if not self:isValid() or not entity:isValid() then
    return
  end
  entity:removeTypeBuff("fullName", params.buff)
end

function EntityServer:enterTrigger(params, entity)
  if not (self:isValid() and entity:isValid()) or entity:cfg().entityType ~= Define.EntityType.Player then
    return
  end
  if params.skillName then
    Skill.Cast(params.skillName, nil, entity)
  end
end

function EntityServer:showExpectation(params, entity)
  if not (self:isValid() and entity:isValid()) or entity:cfg().entityType ~= Define.EntityType.Player then
    return
  end
  entity:showCommonDialog(nil, "gui_lang_expectation_title", "gui_lang_expectation_tip", {hideBtns = true})
end

function EntityServer:enterGroundDieEntity(params, entity)
  if not self:isValid() or not entity:isValid() then
    return
  end
  local manor = entity:getManor()
  if not manor then
    return
  end
  manor:toOutSideHomePosition(entity, true)
end
