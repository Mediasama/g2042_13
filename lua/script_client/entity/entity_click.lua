local ManorManagerConfig = T(Config, "ManorManagerConfig")
local ManorConfig = T(Config, "ManorConfig")

function Entity.ClickProp:editOutFace(params, from)
  if not from:isValid() or from.objID ~= Me.objID then
    return
  end
  Me:sendPacket({
    pid = "SwitchEditMode",
    edit = true
  })
  local manorId = Me:getManorId()
  local cfg = ManorManagerConfig:getCfgById(manorId)
  local manorType = Me:getCurManorType()
  local manorCfg = ManorConfig:getCfgById(manorType)
  local diffX = -manorCfg.editCenterDis * math.sin(math.rad(manorCfg.editCenterYaw + cfg.yaw))
  local diffZ = manorCfg.editCenterDis * math.cos(math.rad(manorCfg.editCenterYaw + cfg.yaw))
  local pos = cfg.pos + Lib.v3(diffX, 0, diffZ)
  Me:setPos(pos)
  World.Timer(1, function()
    Me:addCameraPos(manorCfg.cameraPos, cfg.yaw + 200, manorCfg.cameraPitch, manorCfg.cameraDis, World.cfg.buildParams.outCameraSmooth)
  end)
  local Recorder = T(Lib, "Recorder")
  if not Recorder.hideUi then
    local win = UI:getWnd("gameMain")
    if win then
      win:root():SetVisible(false)
    end
    local win = UI:getWnd("actionControl")
    if win then
      win:root():SetVisible(false)
    end
  end
  UI:openWnd("decorationHouse", "outHouse")
  Me:closePetHeadUI()
end

function Entity.ClickProp:checkJoinGame(params, from)
  local typ = params.gameType
  if not from:isValid() or from.objID ~= Me.objID or typ == nil then
    return
  end
  Me:checkJoinGame(typ)
end

function Entity.ClickProp:decorationEdit(params, from)
  if not from:isValid() or from.objID ~= Me.objID or Me:prop("decorating") <= 0 then
    return
  end
  if UI:isOpen("decorationEdit") then
    if UI:getWnd("decorationEdit").objID == self.objID then
      return
    end
    UI:closeWnd("decorationEdit")
  end
  UI:openWnd("decorationEdit", self.objID)
  Lib.emitEvent(Event.EVENT_TOGGLE_HOUSE_LIST_VISIBLE, false)
  Lib.emitEvent(Event.EVENT_TOGGLE_SWITCH_IO_VISIBLE, false)
end

function Entity.ClickProp:showPetInteractionUI(params, from)
  if not from:isValid() or from.objID ~= Me.objID then
    return
  end
  self.petClickInteractionValue = true
  from:recheckAllInteractionUIs()
end

function Entity.ClickProp:shakeTree(params, from)
  local builtinGame = self:getBuiltinGame()
  if not from:isValid() or not builtinGame then
    return
  end
  if Me.objID ~= from.objID then
    return
  end
  builtinGame:shakeTree(self, params.buff)
end

function Entity.ClickProp:consumeOrder(_, from)
  if not from:isValid() or from.objID ~= Me.objID then
    return
  end
  local builtinGame = self:getBuiltinGame()
  if builtinGame then
    builtinGame:consumeOrder(self)
  end
end

function Entity.ClickProp:showPlayerInteractionUI(params, from)
  if not from:isValid() or from.objID ~= Me.objID or from.objID == self.objID then
    return
  end
  from.clickPlayerObjID = self.objID
  from:recheckAllInteractionUIs()
end

function Entity.ClickProp:openHatchUI(params, from)
  if not from:isValid() or from.objID ~= Me.objID then
    return
  end
  local boxInfo = self:owner():getTimeBoxInfo(Define.BoxType.PetEgg)
  if not boxInfo or #boxInfo <= 0 then
    return
  end
  if self:owner().objID == Me.objID then
    Lib.emitEvent(Event.EVENT_OPEN_PET_HATCHING_UI)
  else
  end
end

function Entity.ClickProp:buyItem(params, from)
  if not from:isValid() or from.objID ~= Me.objID then
    return
  end
  if Me:prop("decorating") > 0 then
    return
  end
  Shop.Buy(params.shopCfg)
end

function Entity.ClickProp:openUI(params, from)
  if not from:isValid() or from.objID ~= Me.objID or from.objID == self.objID then
    return
  end
  if self:cfg().entityType == Define.EntityType.Palette then
    UI:openWnd("palette", self:getPaletteData(), self.objID)
  elseif self:cfg().entityType == Define.EntityType.BlackboardText then
    UI:openWnd("blackboard", self:getBlackboardData(), self.objID)
  end
end
