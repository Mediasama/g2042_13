local subscribeEvent = require("script_client.event_cache")
local TempObj = T(World, "TempObj")
local dynamicGround = false
local collisionEntity = false
local WinDecorationEdit = M
local kCollision = 0.05
local lineOffset = Lib.v3(0, 0.1, 0)
local effectInitPos = World.cfg.buildParams.effectInitPos

local function isFly(entity)
end

function WinDecorationEdit:getEdgePos(pos, wallYaw)
  local diffX, diffY, diffZ = 0, 0, 0
  if not wallYaw then
    diffY = 0.01
  elseif wallYaw == 0 then
    diffZ = -1
  elseif wallYaw == 45 then
    diffX = -1
    diffZ = -1
  elseif wallYaw == 90 then
    diffX = -1
  elseif wallYaw == 135 then
    diffX = -1
    diffZ = 1
  elseif wallYaw == 180 then
    diffZ = 1
  elseif wallYaw == 225 then
    diffX = 1
    diffZ = 1
  elseif wallYaw == 270 then
    diffX = 1
  elseif wallYaw == 315 then
    diffX = 1
    diffZ = -1
  end
  return pos + Lib.v3(diffX * 0.5, diffY, diffZ * 0.5)
end

function WinDecorationEdit:tryMoveFur(pos, upVal)
  local height = math.min(math.min(self.boxOffset.x, self.boxOffset.y), self.boxOffset.z)
  local topY = Me:getTopY()
  local groundY = Me:getPosInHouseGroundY(pos.y)
  local isArriveGroundOrTop = false
  if upVal then
    pos.y = pos.y + upVal
  else
    pos.y = pos.y + self.flyUpPosY
  end
  if pos.y > self.entity:getPosition().y and topY <= pos.y + height then
    pos.y = topY - height
    if self.flyUpPosY ~= 0 then
      self.flyUpPosY = topY - height - groundY - 0.2
    end
    isArriveGroundOrTop = true
  elseif pos.y < self.entity:getPosition().y then
    if upVal then
      collisionEntity:setPosition(pos - Lib.v3(0, 0.1, 0))
      local collisionList = collisionEntity:getCollisionList()
      local isOnGround = false
      for _, objID in pairs(collisionList or {}) do
        local entity = World.CurWorld:getEntity(objID)
        if entity and entity:isValid() and entity:cfg().entityType == Define.EntityType.House then
          isOnGround = true
          break
        end
      end
      if isOnGround then
        pos.y = groundY
        self.flyUpPosY = 0
        isArriveGroundOrTop = true
      end
    elseif groundY > pos.y then
      pos.y = groundY
      self.flyUpPosY = 0
      isArriveGroundOrTop = true
    end
  end
  if upVal and not isArriveGroundOrTop then
    self.flyUpPosY = self.flyUpPosY + upVal
  end
  local lastPos = self.entity:getPosition()
  self.entity:setPosition(pos)
  local collisionList = self.entity:getCollisionList()
  for _, objID in pairs(collisionList or {}) do
    local entity = World.CurWorld:getEntity(objID)
    if entity and entity:isValid() then
      local offsetY = entity:getColliderOffset() or 0
      if pos.y > lastPos.y and not entity:cfg().raw_y and offsetY > lastPos.y then
        self.entity:setPosition(lastPos)
        return false
      end
      if upVal and pos.y < lastPos.y and pos.y < Me:getGroundY() then
        self.entity:setPosition(lastPos)
        self.flyUpPosY = 0
        return false
      end
    end
  end
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE, Define.GuideTip.DragFur)
  return true
end

function WinDecorationEdit:initObject()
  local objMap = TempObj[Me.map.id]
  collisionEntity = World.CurWorld:getEntity(objMap.collisionObjID)
  local mapEffects = {
    "g2042_mapping_green.effect",
    "g2042_mapping_red.effect"
  }
  for _, effect in pairs(mapEffects) do
    local mapEffect = WorldEffectManager:Instance():getSimpleEffect(effect, effectInitPos)
    if mapEffect then
      mapEffect:setScale({
        x = math.abs(self.boxOffset.x) + 1,
        y = 0,
        z = math.abs(self.boxOffset.z) + 1
      })
    end
  end
end

function WinDecorationEdit:clearObject()
  if self.lastEffect then
    local mapEffect = WorldEffectManager:Instance():getSimpleEffect(self.lastEffect, effectInitPos)
    if mapEffect then
      mapEffect.mPosition = effectInitPos
    end
    self.lastEffect = nil
    self.oldPos = nil
    local lineEffect = WorldEffectManager:Instance():getSimpleEffect("g2042_greenline.effect", effectInitPos)
    if lineEffect then
      lineEffect.mPosition = effectInitPos
      lineEffect:setScale({
        x = 1,
        y = 1,
        z = 1
      })
    end
  end
end

function WinDecorationEdit:setFurMouseHit(canHit)
  local allEntity = World.CurWorld:getAllEntity()
  for _, one in pairs(allEntity) do
    if one:cfg().entityType == Define.EntityType.Furniture then
      one.isCanMouseHit = canHit
    end
  end
end

function WinDecorationEdit:updateEffect(pos)
  local effect = "g2042_mapping_green.effect"
  if self.entity:canPutHouse() then
    self.btnConfirm:SetEnabled(true)
    self.btnBuyFur:SetEnabled(true)
  else
    effect = "g2042_mapping_red.effect"
    self.btnConfirm:SetEnabled(false)
    self.btnBuyFur:SetEnabled(false)
  end
  if self.lastEffect ~= effect then
    local mapEffect = WorldEffectManager:Instance():getSimpleEffect(self.lastEffect, effectInitPos)
    if mapEffect then
      mapEffect.mPosition = effectInitPos
      mapEffect:rotate(0, self.entity:getBodyYaw(), 0)
    end
  end
  pos = pos or self.oldPos or self.entity:getPosition()
  pos.y = Me:getPosInHouseGroundY(pos.y) + 0.2
  self.oldPos = pos
  local mapEffect = WorldEffectManager:Instance():getSimpleEffect(effect, effectInitPos)
  if mapEffect then
    mapEffect:rotate(self.entity:getRotationPitch(), -self.entity:getRotationYaw(), self.entity:getRotationRoll())
    mapEffect.mPosition = pos
  end
  self.lastEffect = effect
  local lineEffect = WorldEffectManager:Instance():getSimpleEffect("g2042_greenline.effect", effectInitPos)
  if lineEffect then
    local heightRatio = math.abs(self.entity:getPosition().y - pos.y) * 15
    lineEffect.mPosition = pos + lineOffset
    lineEffect:setScale({
      x = 0.1,
      y = heightRatio,
      z = 0.1
    })
    lineEffect:rotate(self.entity:getRotationPitch(), self.entity:getBodyYaw(), self.entity:getRotationRoll())
  end
end

function WinDecorationEdit:init()
  WinBase.init(self, "DecorationEdit.json")
  self:initUI()
  self:initEvent()
end

function WinDecorationEdit:initUI()
  self.imgBg = self:child("DecorationEdit-Bg")
  self.btnRecycle = self:child("DecorationEdit-Recycle")
  self.btnConfirm = self:child("DecorationEdit-Confirm")
  self.btnLeftRotation = self:child("DecorationEdit-LeftRotation")
  self.btnRightRotation = self:child("DecorationEdit-RightRotation")
  self.btnUpDown = self:child("DecorationEdit-UpDown")
  self.btnMove = self:child("DecorationEdit-MoveBg")
  self.btnBuyFur = self:child("DecorationEdit-BuyFur")
  self.imgPriceBg = self:child("DecorationEdit-PriceBg")
  self.imgPriceIcon = self:child("DecorationEdit-PriceIcon")
  self.txtPriceCount = self:child("DecorationEdit-PriceCount")
  self.touchEndBg = self:child("DecorationEdit-TouchEndBg")
  self.lytGuide = self:child("DecorationEdit-Guide")
  self.imgGuideDrag = self:child("DecorationEdit-GuideDrag")
  self.imgGuidePut = self:child("DecorationEdit-GuidePut")
  self.lytGuide:SetVisible(false)
end

function WinDecorationEdit:initEvent()
  self:subscribe(self.btnRecycle, UIEvent.EventButtonClick, function()
    if not Me:filterClick(self.btnRecycle:GetName()) then
      return
    end
    Entity.EditProp.recycle(self.entity)
  end)
  self:subscribe(self.btnConfirm, UIEvent.EventButtonClick, function()
    if self.entity.isClientEntity then
      Entity.EditProp.add(self.entity)
    else
      Entity.EditProp.save(self.entity)
    end
    Me:reportFurniturePut()
  end)
  self:subscribe(self.btnLeftRotation, UIEvent.EventButtonClick, function()
    Entity.EditProp.leftRotation(self.entity)
    self:updateEffect()
  end)
  self:subscribe(self.btnRightRotation, UIEvent.EventButtonClick, function()
    Entity.EditProp.rightRotation(self.entity)
    self:updateEffect()
  end)
  self.btnUpDown:subscribe(UIEvent.EventWindowTouchDown, function(window, dx, dy)
    self.touchEndBg:SetVisible(true)
    self.touchEndBg:SetLevel(1)
    self.touchUpMove = self:subscribe(self.touchEndBg, UIEvent.EventWindowTouchMove, function(window, x, y)
      if not self.lastMousePosY then
        self.lastMousePosY = y
        return
      end
      local sensitivity = World.cfg.buildParams.upDownSensitivity or 0.1
      local dis = (self.lastMousePosY - y) * sensitivity
      if math.abs(dis) >= kCollision then
        local up = math.abs(dis) / dis
        local ratio = dis / kCollision * up
        for i = 1, ratio do
          if not self:tryMoveFur(self.entity:getPosition(), kCollision * up) then
            break
          end
        end
      else
        self:tryMoveFur(self.entity:getPosition(), dis)
      end
      self.lastMousePosY = y
      self:updateEffect()
    end)
    self.touchUpCancel = self:subscribe(self.touchEndBg, UIEvent.EventWindowTouchUp, function()
      self.lastMousePosY = nil
      self.touchEndBg:SetVisible(false)
      self:unsubscribe(self.touchEndBg)
    end)
  end)
  self:subscribe(self.btnBuyFur, UIEvent.EventButtonClick, function()
    Shop.Buy(self.shopName, {
      csv = "FurShopConfig"
    })
  end)
  self:tryMove()
end

function WinDecorationEdit:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_NEW_FUR, function()
    if self.entity.isClientEntity then
      Entity.EditProp.add(self.entity)
    end
    Me:reportFurniturePut()
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE, function(type, visible)
    if type == Define.GuideTip.EditConfirm then
      if visible then
        self.imgGuideDrag:SetVisible(true)
        self.imgGuidePut:SetVisible(false)
      end
      self.lytGuide:SetVisible(visible)
      self.btnUpDown:SetTouchable(not visible)
      Lib.emitEvent(Event.EVENT_HOUSE_GRID_TOUCH_ABLE, visible)
    elseif type == Define.GuideTip.DragFur then
      if not self.lytGuide:IsVisible() then
        return
      end
      self.imgGuideDrag:SetVisible(false)
      self.imgGuidePut:SetVisible(false)
      Me.GuideProp.bottomTip(Me, false, {})
    elseif type == Define.GuideTip.PutFur then
      if not self.lytGuide:IsVisible() then
        return
      end
      local confirm = self.btnConfirm:IsEnabled()
      self.imgGuidePut:SetVisible(confirm)
      self.imgGuideDrag:SetVisible(not confirm)
      Me.GuideProp.bottomTip(Me, not confirm, {
        tip = "gui_lang_cant_put_here"
      })
    end
  end)
end

function WinDecorationEdit:tryMove()
  self.btnMove:subscribe(UIEvent.EventWindowTouchDown, function(window, dx, dy)
    if self.isMovingEntity then
      return
    end
    self:setFurMouseHit(false)
    self.isMovingEntity = true
    self.touchEndBg:SetVisible(true)
    self.touchEndBg:SetLevel(1)
    self.entity.lastPosition = self.entity:getPosition()
    self.touchMoveCancel = self:subscribe(self.touchEndBg, UIEvent.EventWindowTouchMove, function(window, dx, dy)
      local touch = TouchManager:Instance():getTouch(TouchManager:Instance():getActiveTouch())
      local mouseHit = Blockman.instance:getRayTraceResult(touch:getTouchPoint(), -1, true, false, false, {
        self.objID
      })
      if mouseHit.type ~= "ENTITY" then
        Lib.logDebug("not hit houseeeeeeeee", Lib.v2s(mouseHit))
        return
      end
      local hitEntity = World.CurWorld:getEntity(mouseHit.objID)
      local wallYaw = 0
      if hitEntity then
        wallYaw = hitEntity:cfg().raw_y
      end
      local pos = self:getEdgePos(mouseHit.hitPos, wallYaw)
      if not wallYaw then
        self.curGroundY = pos.y
      end
      self:tryMoveFur(pos)
      if tonumber(self.lastWallYaw) ~= tonumber(wallYaw) then
        if wallYaw then
          Entity.EditProp.setAxis(self.entity, wallYaw)
          self.btnUpDown:SetVisible(false)
        else
          Entity.EditProp.setAxis(self.entity)
          self.btnUpDown:SetVisible(true)
        end
        self.lastWallYaw = tonumber(wallYaw)
      end
      self.entity.lastPosition = self.entity:getPosition()
      self:updateEffect(self.entity.lastPosition)
    end)
    self:subscribe(self.touchEndBg, UIEvent.EventWindowTouchUp, function()
      if not self.isMovingEntity then
        return
      end
      self:setFurMouseHit(true)
      self.isMovingEntity = false
      self.touchEndBg:SetVisible(false)
      self.entity.lastPosition = nil
      self.house.isCanMouseHit = false
      self:unsubscribe(self.touchEndBg)
      Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE, Define.GuideTip.PutFur)
    end)
  end)
end

function WinDecorationEdit:initView()
  local furName = self.entity:cfg().fullName
  local leftNum = Me:getLeftFurNum(furName)
  if self.entity.isClientEntity then
    leftNum = leftNum - 1
  end
  if 0 <= leftNum or not self.shopName then
    self.btnConfirm:SetVisible(true)
    self.btnBuyFur:SetVisible(false)
    self.btnRecycle:SetNormalImage("set:g2042_decoretion.json image:btn_0_recover")
    self.btnRecycle:SetPushedImage("set:g2042_decoretion.json image:btn_0_recover")
  else
    self.btnConfirm:SetVisible(false)
    self.btnBuyFur:SetVisible(true)
    self.btnRecycle:SetNormalImage("set:g2042_decoretion.json image:btn_0_cancel")
    self.btnRecycle:SetPushedImage("set:g2042_decoretion.json image:btn_0_cancel")
    if not self.shopName then
      Lib.logError("not find shop cfg, but no enough entity", self.shopName)
      return
    end
    local cfg = Shop.Cfg(self.shopName, Me, {
      csv = "FurShopConfig"
    })
    local showInfo = cfg:getShowInfo()
    self.imgPriceIcon:SetImage(showInfo.price[1].icon)
    self.txtPriceCount:SetText(showInfo.price[1].count)
  end
end

function WinDecorationEdit:onHide()
  UI:closeWnd("decorationEdit")
end

function WinDecorationEdit:onShow(isShow)
  if not isShow then
    self:onHide()
  end
end

function WinDecorationEdit:onOpen(objID, shopName)
  local newEntity = World.CurWorld:getEntity(objID)
  if not newEntity or not newEntity:isValid() then
    Lib.logError("edit around widget error", objID)
    return false
  end
  self.flyUpPosY = 0
  self.house = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
  if not self.house or not self.house:isValid() then
    Lib.logError("edit around widget error", objID)
    return false
  end
  self.followCancel = UILib.uiFollowObject(self:root(), objID)
  self.objID = objID
  self.entity = newEntity
  self.shopName = shopName
  local box = self.entity:getBoundingBox()
  self.boxOffset = box[3] - box[2]
  if not self.entity.axis or self.entity.axis == Lib.v3(0, 1, 0) then
    self.btnUpDown:SetVisible(true)
  else
    self.btnUpDown:SetVisible(false)
  end
  self.lytGuide:SetVisible(false)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self:initObject()
  Lib.emitEvent(Event.EVENT_OPEN_DECORATION_EDIT_UI)
  self:updateEffect()
end

function WinDecorationEdit:onClose()
  self.flyUpPosY = 0
  for k, fun in pairs(self._allEvent or {}) do
    fun()
  end
  if self.entity.isClientEntity then
    Me:removeMapClientEntity(Me.map, self.objID, true)
  elseif not self.entity:isValid() then
    Lib.logError("entity obj not found", self.entity:cfg().fullName, Me.map.name)
  elseif not self.entity:canPutHouse() then
    Entity.EditProp.recycle(self.entity)
  end
  if self.followCancel then
    self.followCancel()
  end
  UI:getWnd("decorationHouse"):changeClassLayout(true)
  UI:getWnd("decorationHouse"):toggleHouseListVisible(true)
  UI:getWnd("decorationHouse"):toggleSwitchIOVisible(true)
  self:clearObject()
end

return WinDecorationEdit
