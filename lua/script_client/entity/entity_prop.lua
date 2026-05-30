function Entity.EntityProp:hideActor(value, add, cfg, id)
  if add and value then
    self:setEntityHide(true)
  else
    self:setEntityHide(false)
  end
  Lib.emitEvent(Event.EVENT_ENTITY_HIDE_ACTOR, self.objID, add and value)
end

function Entity.EntityProp:areaStatus(value, add, cfg, id)
  if self.objID ~= Me.objID then
    return
  end
  if add then
    if not value then
      return
    end
    Me:setAreaStatus(value)
  else
    if value == Define.AreaStatus.Business then
      Me:setAreaStayTime(false, Define.AreaTimeType.BusinessTime)
    elseif value == Define.AreaStatus.Living then
      Me:setAreaStayTime(false, Define.AreaTimeType.ResidentTime)
    elseif value == Define.AreaStatus.OtherHouse then
      Me:setAreaStayTime(false, Define.AreaTimeType.FriendHouseTime)
      Me:setAreaStayTime(false, Define.AreaTimeType.OtherHouseTime)
    elseif value == Define.AreaStatus.MyHouse then
      Me:setAreaStayTime(false, Define.AreaTimeType.MyHouseTime)
    elseif value == Define.AreaStatus.PetShop then
      Me:setAreaStayTime(false, Define.AreaTimeType.PetShopTime)
    end
    for _, buff in pairs(Me:data("buff")) do
      if buff.cfg.areaStatus then
        Me:setAreaStatus(buff.cfg.areaStatus)
        break
      end
    end
  end
end

local function resetActionMapQueue(entity, buff_id, skinQueue)
  for i = #skinQueue, 1, -1 do
    local skinData = skinQueue[i]
    if skinData and skinData.buff_id == buff_id then
      table.remove(skinQueue, i)
      break
    end
  end
  return (0 < #skinQueue and skinQueue[#skinQueue] or {}).value
end

function Entity.EntityProp:actionMap(value, add, buff)
  local buff_id = buff.id
  if not self.actionMapQueue then
    self.actionMapQueue = {}
  end
  if add then
    for src, dst in pairs(value) do
      self:setActionMapping(src, dst)
    end
    table.insert(self.actionMapQueue, {value = value, buff_id = buff_id})
  else
    for src, dst in pairs(value) do
      self:removeActionMapping(src)
    end
    local reset = resetActionMapQueue(self, buff_id, self.actionMapQueue)
    for src, dst in pairs(reset or {}) do
      self:setActionMapping(src, dst)
    end
  end
end

function Entity.EntityProp:refreshAllInteractionUI(value)
  Me:timer(1, function()
    Me:recheckAllInteractionUIs()
  end)
end

function Entity.EntityProp:effects(value, add, buff)
  for index, effect in pairs(value) do
    local name = string.format("buff_%d_%d_%d", self.objID, buff.id, index)
    if add then
      self:showEffect(effect, buff.cfg, name)
    else
      self:delEffect(name, effect.smoothRemove)
    end
  end
end

function Entity.EntityProp:hideMainJumpBtn(value, add, buff)
  if add then
    UI:getWnd("actionControl"):setMainJumpBtnDisplay(false)
  else
    UI:getWnd("actionControl"):setMainJumpBtnDisplay(true)
  end
end

function Entity.EntityProp:saveFrom(value, add, buff)
  if add then
    self:data("main").buffFromObjID = buff.from.objID
  else
    self:data("main").buffFromObjID = nil
  end
end

function Entity.EntityProp:buffAction(value, add, buff)
  if not value.isClient then
    return
  end
  local actionData
  if add then
    actionData = value.startAction
  else
    actionData = value.endAction
  end
  if actionData then
    local actionName = actionData.actionName
    local time = actionData.time or -1
    if actionName and actionName ~= "" then
      self:updateUpperAction(actionName, time)
    end
  end
end

function Entity.EntityProp:lockBodyRotation(value, add, buff)
  if add then
    Blockman.Instance().gameSettings:setLockBodyRotation(value)
  else
    Blockman.Instance().gameSettings:setLockBodyRotation(not value)
  end
end

function Entity.EntityProp:actorAlpha(value, add, cfg, id)
  if add then
    self:setAlpha(value)
  else
    self:setAlpha(1)
  end
end
