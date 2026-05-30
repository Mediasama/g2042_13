require("input_system")
local subscribeEvent = require("script_client.event_cache")
local WinChangeHouse = M
local setting = require("common.setting")
local EditWallTransparentConfig = T(Config, "EditWallTransparentConfig")
local ManorConfig = T(Config, "ManorConfig")
local OutDecorationConfig = T(Config, "OutDecorationConfig")
local toggleChatUIVisible, setSceneTimerGoing

local function getShopAuth(shopName)
  local shopCfg = Shop.Cfg(shopName, Me, {
    csv = "FurShopConfig"
  })
  return shopCfg.rewardParams.reward[1].name
end

local function getManorEntity(key)
  local entity = World.CurWorld:getEntity(Me:getHouseObjId(key))
  if not entity or not entity:isValid() then
    Lib.logInfo("decorate house error: not find house", key, Me:getHouseObjId(key))
    return false
  end
  return entity
end

local function tryToggleGuideEffectVisible(self)
  if not self.guideEffectCanShow or not self.scene then
    return
  end
  local show = (self.guideEffectCanShow[self.scene] or {}).canShow
  local buyFurInvisible = not self.lytBuyFur:IsVisible()
  self.imgGuideChooseContent:SetVisible(show and buyFurInvisible)
  self.imgGuideBuy:SetVisible(show and not buyFurInvisible)
  if show and buyFurInvisible then
    self.imgGuideChooseContent:PlayEffect()
  end
end

local function executeSceneGuideData(self)
  if not self.guideEffectCanShow or not self.scene then
    return
  end
  local data = (self.guideEffectCanShow[self.scene] or {}).data
  if not data then
    return
  end
  if type(data) == "function" then
    data()
  elseif type(data) == "table" then
  end
end

local function showOrHideBulletScreenBtn(self, isShow)
  self.btnBulletScreen:SetVisible(isShow)
  self.txtBulletScreenOff:SetVisible(isShow)
  self.txtBulletScreenOn:SetVisible(isShow)
  self.btnCleanBullet:SetVisible(isShow)
end

local function setBulletScreenBtn(self, isShow)
  if isShow then
    self.txtBulletScreenOff:SetVisible(false)
    self.txtBulletScreenOn:SetVisible(true)
    self.btnBulletScreen:SetNormalImage(Define.BulletScreenBtnImage.on)
    self.btnBulletScreen:SetPushedImage(Define.BulletScreenBtnImage.on)
  else
    self.txtBulletScreenOff:SetVisible(true)
    self.txtBulletScreenOn:SetVisible(false)
    self.btnBulletScreen:SetNormalImage(Define.BulletScreenBtnImage.off)
    self.btnBulletScreen:SetPushedImage(Define.BulletScreenBtnImage.off)
  end
end

function WinChangeHouse:init()
  WinBase.init(self, "ChangeHouse.json")
  self.pluginCfg = setting:fetch("ui_config", "myplugin/decoration") or {}
  self:initUI()
  self:initEvent()
  self:root():addMoneyWidget()
  self:initHouseList()
end

function WinChangeHouse:initUI()
  self.btnBack = self:child("ChangeHouse-Back")
  self.btnBuyIcon = self:child("ChangeHouse-BuyIcon")
  self.lytBuyFur = self:child("ChangeHouse-BuyFur")
  self.btnCancel = self:child("ChangeHouse-Cancel")
  self.imgPriceIcon = self:child("ChangeHouse-PriceIcon")
  self.txtPriceCount = self:child("ChangeHouse-PriceCount")
  self.lytHouseList = self:child("ChangeHouse-HouseList")
  self.imgBg = self:child("ChangeHouse-Bg")
  self.lytContent = self:child("ChangeHouse-Content")
  self.lytClassContent = self:child("ChangeHouse-ClassContent")
  self.lytSwitchIO = self:child("ChangeHouse-OutOrInner")
  self.btnSwitchInner = self:child("ChangeHouse-SwitchInner")
  self.btnSwitchOut = self:child("ChangeHouse-SwitchOut")
  self.cameraSlider = self:child("ChangeHouse-CameraSlider")
  self.btnChangeFloor = self:child("ChangeHouse-ChangeFloor")
  self.btnBulletScreen = self:child("ChangeHouse-BulletScreen")
  self.txtBulletScreenOff = self:child("ChangeHouse-BulletScreen-OffText")
  self.txtBulletScreenOn = self:child("ChangeHouse-BulletScreen-OnText")
  self.imgGuideChooseContent = self:child("ChangeHouse-GuideChooseContent")
  self.imgGuideBuy = self:child("ChangeHouse-GuideBuy")
  self.imgGuideInner = self:child("ChangeHouse-GuideInner")
  self.lytShieldClick = self:child("ChangeHouse-ShieldClick")
  self.btnCleanBullet = self:child("ChangeHouse-CleanBullet")
end

function WinChangeHouse:initHouseList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytContent)
  self.itemsGrid:SetName("lytItemsGridView")
  self.itemsGrid:InitConfig(0, 5 * ratio, 1)
  self.itemsAdapter = UIMgr:new_adapter("furItem", 149 * ratio, 170 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
  self.classGrid = UIMgr:new_widget("grid_view", self.lytClassContent)
  self.classGrid:InitConfig(0, 20 * ratio, 1)
  self.classAdapter = UIMgr:new_adapter("decorationBtnItem", 63 * ratio, 63 * ratio)
  self.classGrid:invoke("setAdapter", self.classAdapter)
  self.classAdapter:clearItems()
end

function WinChangeHouse:initEvent()
  self:subscribe(self.btnBack, UIEvent.EventButtonClick, function()
    if not Me:filterClick(self.btnBack:GetName()) then
      return
    end
    if self.scene == "innerDecoration" or self.scene == "outDecoration" then
      Entity.EditProp.resetBody(self.house)
      if self.annex and self.annex:isValid() then
        Entity.EditProp.resetBody(self.annex)
      end
    end
    if self.scene == "outHouse" then
      if self.className == "house" and self.selectShopName then
        local authKey = getShopAuth(self.selectShopName)
        if Me:checkAuth(authKey, World.cfg.freeAuthList) then
          Me:changeHouse(authKey)
        else
          local manorType = Me:getCurManorType()
          Me:previewHouseChange(nil, manorType)
          local entity = World.CurWorld:getEntity(Me:getHouseObjId("outHouse"))
          if not entity or not entity:isValid() then
            Lib.logError("decorate house error: not find house", "outHouse", Me:getHouseObjId("outHouse"))
          else
            entity:showEffect(entity:cfg().headEffect)
          end
        end
      end
      Me:resetOutUI()
    else
      Me:changeCameraMode("normalInner")
      self:resetTexture(true)
      self:resetMeshTransparentColor()
      Lib.emitEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI)
    end
    if Me.curPlayerCameraYaw and Me.curPlayerCameraPitch then
      Me:changeCameraView(nil, Me.curPlayerCameraYaw, Me.curPlayerCameraPitch)
    end
    if UI:isOpen("decorationEdit") then
      UI:closeWnd("decorationEdit")
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnBuyIcon, UIEvent.EventButtonClick, function()
    Shop.Buy(self.selectShopName, {
      autoFunc = "houseModify",
      csv = "FurShopConfig",
      type = self.scene,
      body = self.bodyPart,
      mesh = self.className
    })
  end)
  self:subscribe(self.btnCancel, UIEvent.EventButtonClick, function()
    self:clearChanges()
    self:resetTexture(true)
    tryToggleGuideEffectVisible(self)
    Lib.emitEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI)
  end)
  self:subscribe(self.btnSwitchInner, UIEvent.EventButtonClick, function()
    if not Me:filterClick(self.btnSwitchInner:GetName()) then
      return
    end
    self:clearChanges()
    self:resetTexture(true)
    self:initView("innerDecoration")
    Me:reportFurnitureUiTitle()
    Lib.emitEvent(Event.EVENT_NEWCOMER_GUIDE, "Special", "leave_outDec")
  end)
  self:subscribe(self.btnSwitchOut, UIEvent.EventButtonClick, function()
    if not Me:filterClick(self.btnSwitchOut:GetName()) then
      return
    end
    self:clearChanges()
    self:resetTexture(true)
    self:initView("outDecoration")
    Me:reportFurnitureUiTitle()
  end)
  self:subscribe(self.btnChangeFloor, UIEvent.EventButtonClick, function()
    self:changeFloor()
    self:setCameraView()
  end)
  self:subscribe(self.cameraSlider, UIEvent.EventWindowTouchMove, function()
    local progress = self.cameraSlider:GetProgress()
    if 0.9 < progress then
      self.cameraSlider:SetProgress(0.9)
    elseif progress < 0.1 then
      self.cameraSlider:SetProgress(0.1)
    end
    self:setCameraView()
  end)
  self:subscribe(self.btnBulletScreen, UIEvent.EventButtonClick, function()
    local isShow = not Me:getBulletScreenStatus()
    Me:setBulletScreenStatus(isShow)
    setBulletScreenBtn(self, isShow)
    Lib.emitEvent(Event.EVENT_TOGGLE_BULLET_SCENE_UI, isShow)
  end)
  self:subscribe(self.btnCleanBullet, UIEvent.EventButtonClick, function()
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "gui_clean_bullet_tip",
      titleText = "gui_common_dialog_title"
    }, function(isSure)
      if isSure then
        Me:sendPacket({
          pid = "CleanBulletContent"
        }, function()
          Lib.emitEvent(Event.EVENT_CLEAN_BULLET)
        end)
      end
    end)
  end)
end

function WinChangeHouse:setCameraView()
  local progress = self.cameraSlider:GetProgress()
  local cameraYaw = self.onOutdoor and self.outdoorCameraYaw or self.cameraYaw
  self:updateDeltaPosByProgress(progress)
  local cameraPitch = 90 * (1 - progress)
  local curCameraPos = self.onOutdoor and self.outdoorCameraPos or self.cameraPos
  local pos = curCameraPos + self.curDeltaPos
  Me:changeCameraView(pos, cameraYaw, cameraPitch)
end

function WinChangeHouse:getBarMaxProgressCameraPos()
  if not self.cameraYaw then
    self.cameraYaw = Blockman.instance:getViewerYaw()
    self.cameraPos = Blockman.instance:getViewerPos()
  end
  if not self.outdoorCameraYaw then
    self.outdoorCameraYaw = Blockman.instance:getViewerYaw()
    self.outdoorCameraPos = Blockman.instance:getViewerPos()
  end
  local progress = 0.1
  local cameraPosY = self.terrainClearance - self.terrainClearance * 2 * progress
  local cameraPosZ = -self.terrainClearance * math.sin(math.pi * progress) + self.terrainClearance
  local cameraYaw = self.onOutdoor and self.outdoorCameraYaw or self.cameraYaw
  local deltaPos = Lib.posAroundYaw(Lib.v3(0, cameraPosY, cameraPosZ), cameraYaw)
  local curCameraPos = self.onOutdoor and self.outdoorCameraPos or self.cameraPos
  local pos = curCameraPos + deltaPos
  return pos
end

function WinChangeHouse:changeFloor(isOpen)
  self.onOutdoor = false
  if isOpen then
    self.cameraPos = self.cameraPos and self.cameraPos or Blockman.instance:getViewerPos()
    self.cameraYaw = self.cameraYaw and self.cameraYaw or Blockman.instance:getViewerYaw()
  end
  if self.scene ~= "innerDecoration" or self.house:getFloorMax() == 1 then
    self.floor = "a"
    self.btnChangeFloor:SetVisible(false)
  else
    self.btnChangeFloor:SetVisible(true)
    if not self.floor or isOpen or self.floor == "b" then
      self.floor = "a"
      self.btnChangeFloor:SetNormalImage("set:g2042_decoretion.json image:btn_0_1f")
      self.btnChangeFloor:SetPushedImage("set:g2042_decoretion.json image:btn_0_1f")
    else
      self.floor = "b"
      self.btnChangeFloor:SetNormalImage("set:g2042_decoretion.json image:btn_0_2f")
      self.btnChangeFloor:SetPushedImage("set:g2042_decoretion.json image:btn_0_2f")
    end
  end
  local cameraCfg = Me.map.cfg.diyCameraMode.editInner
  if cameraCfg then
    self.cameraPos.y = cameraCfg.pos.y + self:getFloorSpacing()
    self.cameraOffset = cameraCfg.offset
  end
  Entity.EditProp.hideFloor(self.house, self.floor)
  local annex = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.Annex))
  if annex and annex:isValid() then
    Entity.EditProp.hideFloor(annex, self.floor)
  end
  self:updateTerrainInfo()
  World.Timer(10, function()
    self:updateCurrentBodyPart()
  end)
end

function WinChangeHouse:changeToTheOutdoor()
  self.onOutdoor = true
  self.outdoorCameraPos = self.outdoorCameraPos and self.outdoorCameraPos or Blockman.instance:getViewerPos()
  self.outdoorCameraYaw = self.outdoorCameraYaw and self.outdoorCameraYaw or Blockman.instance:getViewerYaw()
  local cameraCfg = Me.map.cfg.diyCameraMode.editOut
  if cameraCfg then
    self.cameraOffset = cameraCfg.offset
  end
  self:setTerrainClearance(self.outdoorCameraPos, Me.outDecorationPos)
  self:setCameraView()
end

function WinChangeHouse:getFloorSpacing()
  if self.floor == "b" then
    return Me.map.cfg.floor2Height
  end
  return 0
end

function WinChangeHouse:updateTerrainInfo()
  local pos = self.house:getPosition() + Lib.v3(0, self:getFloorSpacing(), 0)
  self:setTerrainClearance(self.cameraPos, pos)
  local topY = 2000
  if self.scene == "innerDecoration" then
    topY = Me:getTopY()
  end
  local allEntity = World.CurWorld:getAllEntity()
  for _, one in pairs(allEntity) do
    if one.objID ~= Me.objID and one.objID ~= self.house.objID and (not self.annex or one.objID ~= self.annex.objID) then
      if topY <= one:getPosition().y or topY <= one:getColliderOffset() + self.house:getPosition().y then
        one:setEntityHide(true)
        one.isCanMouseHit = false
      elseif one:cfg().entityType ~= Define.EntityType.Pet and one:cfg().entityType ~= Define.EntityType.GroundCollision then
        one:setEntityHide(false)
        one.isCanMouseHit = true
      end
    end
  end
end

function WinChangeHouse:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DECORATION_SELECTED_FUR, function(shopName)
    if UI:isOpen("decorationEdit") then
      UI:closeWnd("decorationEdit")
    end
    self:resetTexture(true)
    if not shopName then
      self:clearChanges()
      return
    end
    local cfg = Shop.Cfg(shopName, Me, {
      csv = "FurShopConfig"
    })
    self.curFurId = cfg.id
    local reward = cfg.rewardParams.reward[1]
    if reward.type == "Privilege" then
      local authKey = getShopAuth(shopName)
      self.selectShopName = shopName
      self.lastBodyPart = self.bodyPart
      self.lastAuthKey = authKey
      Me:changeTexture(self.scene, self.className, self.bodyPart, authKey)
      local showInfo = cfg:getShowInfo()
      if showInfo.rewards[1] and Me:checkAuth(authKey, World.cfg.freeAuthList) then
        self.lytBuyFur:SetVisible(false)
        if self.className == "wall" or self.className == "ground" then
          Me:modifyBodyMesh(self.scene, self.bodyPart, self.className, authKey)
          Me:showCentreTip({
            tip = "gui_exchange_tga_tip",
            duration = 2
          })
        elseif self.className == "page1" or self.className == "page2" or self.className == "page3" then
          Me:modifyBodyMesh(self.scene, self.bodyPart, self.className, authKey)
          Me:showCentreTip({
            tip = "gui_exchange_tga_tip",
            duration = 2
          })
        else
          Me:changeHouse(authKey)
          Me:showCentreTip({
            tip = "gui_exchange_house_tip",
            duration = 2
          })
        end
        self:clearChanges()
        self:resetTexture()
      else
        self.lytBuyFur:SetVisible(true)
        self.imgPriceIcon:SetImage(showInfo.price[1].icon)
        self.txtPriceCount:SetText(showInfo.price[1].count)
        if self.scene == "outHouse" then
          self:toggleShowCancelBtn(false)
        else
          self:toggleShowCancelBtn(true)
        end
      end
    elseif reward.type == "Event" then
      self.lytBuyFur:SetVisible(false)
      if reward.event == "ADD_NEW_FUR" then
        local entityInfo = {
          cfgName = reward.subKey,
          pos = self.groundPos or Me:getPosition(),
          curHp = 999
        }
        Me:createMapClientEntity(Me.map, entityInfo)
        local entity = entityInfo.entity
        if entity:cfg().skin then
          entity:applySkin(entity:cfg().skin)
        end
        entity.axis = Lib.v3(0, 1, 0)
        UI:openWnd("decorationEdit", entity.objID, shopName)
        self:toggleSwitchIOVisible(false)
      end
    end
    Me:reportFurnitureChoose()
    tryToggleGuideEffectVisible(self)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name == self.selectShopName then
      if self.className == "wall" or self.className == "ground" then
        Me:showCentreTip({
          tip = "gui_exchange_tga_tip",
          duration = 2
        })
      elseif self.className == "page1" or self.className == "page2" or self.className == "page3" then
        Me:showCentreTip({
          tip = "gui_exchange_tga_tip",
          duration = 2
        })
      else
        Me:showCentreTip({
          tip = "gui_exchange_house_tip",
          duration = 2
        })
      end
      self:resetTexture()
      self:clearChanges()
      self.lytBuyFur:SetVisible(false)
      tryToggleGuideEffectVisible(self)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DECORATION_CLASS_CLICK, function(className)
    if self.showImgGuideInner and self.showImgGuideInner.page == className then
      self.imgGuideInner:SetVisible(true)
      self.imgGuideChooseContent:SetVisible(true)
      self.imgGuideInner:PlayEffect()
      self.imgGuideChooseContent:PlayEffect()
      if self._allTimer.hideGuideChooseContent then
        self._allTimer.hideGuideChooseContent()
      end
      self._allTimer.hideGuideChooseContent = Me:lightTimer("hideGuideChooseContent", 40, function()
        self.imgGuideChooseContent:SetVisible(false)
      end)
      if self.showImgGuideInner.func then
        self.showImgGuideInner.func()
      end
    end
    if self.className == className then
      return
    end
    self:clearChanges()
    self:resetTexture(true)
    self.className = className
    self.itemsAdapter:clearItems()
    for _, v in pairs(self.cfg) do
      if v.name == className then
        self.itemsAdapter:setData(Me:filterShowWhenHave(self.scene, self.className))
        break
      end
    end
    self:setDefaultItem()
    Me:reportFurnitureUiType()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SCENE_TOUCH_BEGIN, function(x, y, preX, preY)
    if self.scene == "outHouse" then
      return
    end
    self.cameraMoving = true
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SCENE_TOUCH_MOVE, function(x, y, preX, preY)
    if self.scene == "outHouse" or not self.cameraMoving then
      return
    end
    local pos = Blockman.instance:getViewerPos()
    local rotationYaw = Blockman.instance:viewerRenderYaw() % 360
    local dx = (x - preX) * 0.02
    local dz = (y - preY) * 0.02
    local deltaPos = Lib.posAroundYaw(Lib.v3(dx, 0, dz), rotationYaw)
    local curPos = pos + deltaPos
    self:onOverstepTheBoundary(curPos)
    Me:changeCameraView(curPos)
    self:withCurDeltaPosResetCameraPos(curPos)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SCENE_TOUCH_END, function(x, y, preX, preY)
    if self.scene == "outHouse" or not self.cameraMoving then
      return
    end
    self.cameraMoving = false
    self:updateCurrentBodyPart()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI, function()
    UI:closeWnd("decorationEdit")
    if self.scene == "innerDecoration" and self.house:getFloorMax() == 2 then
      self.btnChangeFloor:SetVisible(true)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_OPEN_DECORATION_EDIT_UI, function()
    self.btnChangeFloor:SetVisible(false)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TOGGLE_SWITCH_IO_VISIBLE, function(visible)
    self:toggleSwitchIOVisible(visible)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TOGGLE_HOUSE_LIST_VISIBLE, function(visible)
    self:toggleHouseListVisible(visible)
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_GUIDE_UI_EFFECT_CAN_SHOW, function(scene, canShow, data)
    if not self.guideEffectCanShow then
      self.guideEffectCanShow = {}
    end
    if not self.guideEffectCanShow[scene] then
      self.guideEffectCanShow[scene] = {}
    end
    self.guideEffectCanShow[scene] = {canShow = canShow, data = data}
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_HOUSE_GRID_TOUCH_ABLE, function(touch_able)
    self.lytShieldClick:SetVisible(touch_able)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_UI_DATA, function(uiName, data)
    if uiName == "showFreeChoiceContent" and self.imgGuideChooseContent then
      self.imgGuideChooseContent:SetVisible(data.visible)
      self.imgGuideChooseContent:PlayEffect()
    elseif uiName == "showSwitchInnerEffect" then
      self.showImgGuideInner = data.visible and data or nil
      if not data.visible then
        self.imgGuideChooseContent:SetVisible(false)
        self.imgGuideInner:SetVisible(false)
        if data.func then
          data.func()
        end
      end
    elseif uiName == "updateGuideEffect" then
      if data and type(data) == "function" then
        data()
      end
      tryToggleGuideEffectVisible(self)
    end
  end)
end

function WinChangeHouse:toggleHouseListVisible(visible)
  self.lytHouseList:SetVisible(visible)
end

function WinChangeHouse:toggleSwitchIOVisible(visible)
  self.lytSwitchIO:SetVisible(visible)
end

function WinChangeHouse:toggleShowCancelBtn(visible)
  if visible then
    self.lytBuyFur:SetWidth({0, 200})
  else
    self.lytBuyFur:SetWidth({0, 100})
  end
  self.btnCancel:SetVisible(visible)
end

function WinChangeHouse:setDefaultItem()
  local authKey = ""
  if self.scene == "outHouse" then
    local manorType = Me:getCurManorType()
    authKey = "house_auth_" .. manorType
  else
    local bodyMeshMap = self.house and self.house:isValid() and self.house:getBodyMesh()
    if self.scene == "outDecoration" then
      bodyMeshMap = Me.outBodyMesh
    end
    authKey = bodyMeshMap and bodyMeshMap[self.bodyPart] and bodyMeshMap[self.bodyPart][self.className] or ""
  end
  Lib.emitEvent(Event.EVENT_DECORATION_DEFAULT_SELECT, authKey)
end

local function getLocalVecByYaw(yaw)
  yaw = (360 + yaw % 360) % 360
  local vec = Lib.v3(0, 0, 0)
  if yaw < 22.5 then
    vec = Lib.v3(0, 0, 1)
  elseif 22.5 <= yaw and yaw < 67.5 then
    vec = Lib.v3(1, 0, 1)
  elseif 67.5 <= yaw and yaw < 112.5 then
    vec = Lib.v3(1, 0, 0)
  elseif 112.5 <= yaw and yaw < 157.5 then
    vec = Lib.v3(1, 0, -1)
  elseif 157.5 <= yaw and yaw < 202.5 then
    vec = Lib.v3(0, 0, -1)
  elseif 202.5 <= yaw and yaw < 247.5 then
    vec = Lib.v3(-1, 0, -1)
  elseif 247.5 <= yaw and yaw < 292.5 then
    vec = Lib.v3(-1, 0, 0)
  elseif 292.5 <= yaw and yaw < 337.5 then
    vec = Lib.v3(-1, 0, 1)
  else
    vec = Lib.v3(0, 0, 1)
  end
  return vec
end

local function updateWallMouseHit(self)
  local camVec = Camera:getActiveCamera():getDirection()
  camVec = Lib.v3(math.floor(camVec.x / 0.1) * -0.1, 0, math.floor(camVec.z / 0.1) * 0.1)
  for _, one in pairs(World.CurWorld:getAllEntity() or {}) do
    if one:getInvisible() then
      one.isCanMouseHit = false
    elseif one:cfg().raw_y then
      local yaw = one:cfg().raw_y
      local vec = getLocalVecByYaw(-yaw + 180)
      local value = camVec:dot(vec)
      local meshCenterPos = one:getColliderPos()
      meshCenterPos.y = 0
      if 0 < value then
        one.isCanMouseHit = false
      else
        one.isCanMouseHit = true
      end
    end
  end
end

local function updateMeshTransparentColor(self, entity)
  if not entity or not entity:isValid() then
    return
  end
  
  local function getRollCfg(meshName)
    local str = Lib.splitString(meshName, ".")[1]
    return tonumber(string.sub(str, string.len(str) - 2))
  end
  
  local bodyMeshMap = entity:getBodyMeshMap()
  if not bodyMeshMap or not bodyMeshMap[self.bodyPart] then
    Lib.logError("body mesh errorrrrrrrrrr", entity:cfg().fullName, self.bodyPart)
    return
  end
  local camVec = Camera:getActiveCamera():getDirection()
  camVec = Lib.v3(math.floor(camVec.x / 0.1) * -0.1, 0, math.floor(camVec.z / 0.1) * 0.1)
  local changeMeshName = {}
  local recordMesh = {}
  for _, key in pairs({
    "wall",
    "white",
    "red",
    "window"
  }) do
    for _, meshName in pairs(bodyMeshMap[self.bodyPart]) do
      local ret = string.find(meshName, key)
      if ret and 0 < ret then
        local yaw = getRollCfg(meshName)
        local vec = getLocalVecByYaw(yaw)
        local value = camVec:dot(vec)
        if 0.1 < value then
          table.insert(changeMeshName, meshName)
          table.insert(self.changeMeshRecord, {
            bodyName = self.bodyPart,
            meshName = meshName
          })
          entity:setTransparentPureColorMode(self.bodyPart, meshName, 0.4)
        else
          entity:setTransparentPureColorMode(self.bodyPart, meshName, 1)
          local tab = EditWallTransparentConfig:getTransparentWall(meshName)
          if next(tab) then
            for _, name2 in pairs(tab) do
              recordMesh[name2] = name2
            end
          end
        end
      end
    end
  end
  for bodyName, meshList in pairs(bodyMeshMap) do
    for _, meshName in pairs(meshList) do
      for _, v in pairs(recordMesh) do
        if v == meshName then
          entity:setTransparentPureColorMode(bodyName, meshName, 1)
        end
      end
    end
  end
  local nameData = {}
  for _, name1 in pairs(changeMeshName) do
    local tab = EditWallTransparentConfig:getTransparentWall(name1)
    if next(tab) then
      for _, name2 in pairs(tab) do
        nameData[name2] = name2
      end
    end
  end
  if not next(nameData) then
    return
  end
  for bodyName, meshList in pairs(bodyMeshMap) do
    for _, meshName in pairs(meshList) do
      for _, v in pairs(nameData) do
        if v == meshName then
          table.insert(self.changeMeshRecord, {bodyName = bodyName, meshName = meshName})
          entity:setTransparentPureColorMode(bodyName, meshName, 0.4)
        end
      end
    end
  end
end

function WinChangeHouse:updateCurrentBodyPart()
  if self.scene == "outDecoration" then
    self.bodyPart = "1.1"
    return
  elseif self.scene == "outHouse" then
    return
  end
  for _, entity in pairs(World.CurWorld:getAllEntity() or {}) do
    if entity.objID ~= self.house.objID then
      entity.isCanMouseHit = false
    end
  end
  self.house.isCanMouseHit = true
  local bodyMeshMap = self.house:getBodyMeshMap()
  local hitInfo = Lib.getCurrentCenterInfo()
  if hitInfo then
    local ret = string.find(hitInfo.bodyPartName, "floor_" .. self.floor)
    if ret and 0 < ret and self.bodyPart ~= hitInfo.bodyPartName then
      self:resetMeshTransparentColor()
      self.bodyPart = hitInfo.bodyPartName
      for bodyPart, _ in pairs(bodyMeshMap) do
        if bodyPart == self.bodyPart then
          self.house:changeMeshTexture(bodyPart, "red", "g2042_interior_red.tga")
        else
          self.house:changeMeshTexture(bodyPart, "red", "")
        end
      end
    end
  end
  if not self.bodyPart then
    self.house.isCanMouseHit = false
    return
  end
  for _, meshName in pairs(bodyMeshMap and bodyMeshMap[self.bodyPart] or {}) do
    local ret = string.find(meshName, "ground")
    if ret and 0 < ret then
      local box = self.house:getPartsAABB(meshName)
      if box.vMin and box.vMax then
        local diffY = World.cfg.buildParams.entityGroundDiffY or 0.1
        self.groundPos = (box.vMin + box.vMax) / 2 + Lib.v3(0, diffY, 0)
        self.groundRadius = math.max(box.vMax.x - box.vMin.x, box.vMax.z - box.vMin.z)
        break
      end
    end
  end
  Entity.EditProp.hideFloor(self.house, self.floor)
  if self.annex and self.annex:isValid() then
    Entity.EditProp.hideFloor(self.annex, self.floor)
  end
  updateMeshTransparentColor(self, self.house)
  updateMeshTransparentColor(self, self.annex)
  self:updateTerrainInfo()
  updateWallMouseHit(self)
  self.house.isCanMouseHit = false
end

function WinChangeHouse:clearChanges()
  self.lytBuyFur:SetVisible(false)
  self.selectShopName = nil
  if self.scene == "outHouse" then
    self:toggleSwitchIOVisible(false)
  else
    self:toggleSwitchIOVisible(true)
  end
end

function WinChangeHouse:resetTexture(needReset)
  if not self.house or not self.house:isValid() then
    return
  end
  if needReset and self.lastBodyPart and self.lastAuthKey then
    local entity = self.house
    local bodyMeshMap = entity:getBodyMesh()
    if self.scene == "outDecoration" then
      entity = Me:getOutEditHouse()
      bodyMeshMap = Me.outBodyMesh
    end
    if not entity or not entity:isValid() then
      return
    end
    local oldMesh = bodyMeshMap and bodyMeshMap[self.lastBodyPart] and bodyMeshMap[self.lastBodyPart][self.className] or ""
    entity:changeMeshTexture(self.lastBodyPart, self.className, oldMesh)
  end
  self.lastAuthKey = false
  self.lastBodyPart = false
end

function WinChangeHouse:resetMeshTransparentColor()
  for _, v in pairs(self.changeMeshRecord or {}) do
    self.house:setTransparentPureColorMode(v.bodyName, v.meshName, 1)
    if self.annex and self.annex:isValid() then
      self.annex:setTransparentPureColorMode(v.bodyName, v.meshName, 1)
    end
  end
  self.changeMeshRecord = {}
end

function WinChangeHouse:initView(scene)
  self.scene = scene
  self.cfg = self.pluginCfg[scene]
  if #self.cfg == 1 then
    self.className = self.cfg[1].name
    self.itemsAdapter:setData(Me:filterShowWhenHave(scene, "house"))
    self.cameraSlider:SetVisible(false)
    self.lytSwitchIO:SetVisible(false)
    self:changeClassLayout(false)
  else
    if scene == "outDecoration" then
      local manorType = Me:getCurManorType()
      local cfg = ManorConfig:getCfgById(manorType)
      self.cfg = OutDecorationConfig:getCfgById(cfg.id) or self.cfg
    end
    self.classAdapter:setData(self.cfg)
    self.cameraSlider:SetVisible(true)
    self.lytSwitchIO:SetVisible(true)
    self:changeClassLayout(true)
    Lib.emitEvent(Event.EVENT_DECORATION_CLASS_CLICK, self.cfg[1].name)
  end
  self.itemsAdapter:setScrollOffset(0)
  if scene == "innerDecoration" then
    self.btnSwitchInner:SetNormalImage("set:g2042_decoretion.json image:chb_0_indoor_2")
    self.btnSwitchInner:SetPushedImage("set:g2042_decoretion.json image:chb_0_indoor_2")
    self.btnSwitchOut:SetNormalImage("set:g2042_decoretion.json image:chb_0_outdoor_1")
    self.btnSwitchOut:SetPushedImage("set:g2042_decoretion.json image:chb_0_outdoor_1")
    Me:changeCameraMode("editInner")
    self:changeFloor(true)
    self:setCameraView()
    if self.annex then
      self.annex.isCanMouseHit = false
    end
    local door = getManorEntity(Define.EntityMapIndex.InsideDoor)
    if door then
      door.isCanMouseHit = false
    end
    local ground = getManorEntity(Define.EntityMapIndex.Ground)
    if ground then
      ground.isCanMouseHit = false
    end
    local top = getManorEntity(Define.EntityMapIndex.Top)
    if top then
      top.isCanMouseHit = false
    end
  elseif scene == "outDecoration" then
    self.btnSwitchInner:SetNormalImage("set:g2042_decoretion.json image:chb_0_indoor_1")
    self.btnSwitchInner:SetPushedImage("set:g2042_decoretion.json image:chb_0_indoor_1")
    self.btnSwitchOut:SetNormalImage("set:g2042_decoretion.json image:chb_0_outdoor_2")
    self.btnSwitchOut:SetPushedImage("set:g2042_decoretion.json image:chb_0_outdoor_2")
    self.btnChangeFloor:SetVisible(false)
    print("-----outDecoration-------")
    Me:changeCameraMode("editOut")
    self:changeToTheOutdoor()
    self:showAllEntity()
    self.groundPos = Me.outDecorationPos
    self.bodyPart = "1.1"
  end
  self:clearChanges()
  self:setDefaultItem()
  executeSceneGuideData(self)
  tryToggleGuideEffectVisible(self)
end

function WinChangeHouse:changeClassLayout(isShow)
  if isShow then
    self.lytHouseList:SetXPosition({0, -21})
  else
    self.lytHouseList:SetXPosition({0, 96})
  end
end

function WinChangeHouse:onHide()
  UI:closeWnd("decorationHouse")
end

function WinChangeHouse:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("decorationHouse")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function toggleChatUIVisible(visible)
  local wnds = {"chatBar", "chatMini"}
  if not visible then
    table.insert(wnds, "chatMain")
  end
  UI:toggleWndsVisible(wnds, visible)
end

function setSceneTimerGoing(self, start)
  if not self.scene then
    Lib.logDebug("set scene timer going, not self.scene", debug.traceback())
    return
  end
  local timeData = self:root():data("open_time_data")
  timeData = timeData or {}
  if not timeData[self.scene] then
    timeData[self.scene] = {openTime = nil, totalStayTime = nil}
  end
  local data = timeData[self.scene]
  if start then
    data.openTime = os.time()
  elseif data.openTime then
    local oldTimeLength = data.totalStayTime or 0
    data.totalStayTime = oldTimeLength + os.time() - data.openTime
    data.openTime = nil
  end
  self:root():setData("open_time_data", timeData)
end

local function getSceneStayTime(self, scene)
  local timeData = self:root():data("open_time_data")
  if not timeData or not timeData[scene] then
    return 0
  end
  local data = timeData[scene]
  local stayTime = data.totalStayTime or 0
  if data.openTime then
    stayTime = stayTime + os.time() - data.openTime
  end
  return stayTime
end

function WinChangeHouse:getUIOutHouseStayTime()
  return getSceneStayTime(self, "outHouse")
end

function WinChangeHouse:getUIDecorationStayTime()
  return getSceneStayTime(self, "innerDecoration") + getSceneStayTime(self, "outDecoration")
end

function WinChangeHouse:onOpen(scene)
  World.Timer(10, function()
    self._root:SetVisible(true)
  end)
  self._allEvent = {}
  self._allTimer = {}
  self.scene = scene
  self:subscribeEvent()
  self.changeMeshRecord = {}
  self.cameraMoving = false
  if scene == "outHouse" then
    self.btnChangeFloor:SetVisible(false)
    Me.curPlayerCameraPitch = nil
    Me.curPlayerCameraYaw = nil
  else
    self.house = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
    self.annex = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.Annex))
    Me:createOutHouseDecor()
    Me:createTempObject()
  end
  self:initView(scene)
  self.imgGuideChooseContent:SetVisible(false)
  self.imgGuideBuy:SetVisible(false)
  self.imgGuideInner:SetVisible(false)
  self.lytShieldClick:SetVisible(false)
  setSceneTimerGoing(self, true)
  toggleChatUIVisible(false)
  showOrHideBulletScreenBtn(self, scene ~= "outHouse")
  setBulletScreenBtn(self, Me:getBulletScreenStatus())
end

function WinChangeHouse:onClose()
  self.alreadyInitTransparent = nil
  self.guideEffectCanShow = nil
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  for _, fun in pairs(self._allTimer or {}) do
    fun()
  end
  setSceneTimerGoing(self, false)
  self:showAllEntity()
  toggleChatUIVisible(true)
  Me:showPetHeadUIByClient()
  local pet = World.CurWorld:getEntity(Me:getCurCarryPetObjId())
  if pet then
    pet.isCanMouseHit = true
  end
end

function WinChangeHouse:showAllEntity()
  if self.scene ~= "outHouse" then
    local allEntity = World.CurWorld:getAllEntity()
    for _, one in pairs(allEntity) do
      one:setEntityHide(false)
    end
  end
end

function WinChangeHouse:rotateCamera(yawOffset)
  local desktop = GUISystem.instance:GetRootWindow()
  local x = desktop:GetPixelSize().x / 2
  local y = desktop:GetPixelSize().y / 2
  local logicPos = GUISystem.instance:LogicPositionToScreenPosition({x = x, y = y})
  local ray = Blockman.instance:getScreenToPos(logicPos, 50)
  local pos = Blockman.instance:viewerRenderPos()
  local offsetVec = Lib.v3(ray.oPosition.x, pos.y, ray.oPosition.z)
  local transVec = pos - offsetVec
  local quat = Quaternion.rotateAxis(Lib.v3(0, 1, 0), -yawOffset)
  local rotateVec = quat * transVec
  local newPos = rotateVec + offsetVec
  local newYaw
  if self.onOutdoor then
    self.outdoorCameraYaw = self.outdoorCameraYaw + yawOffset
    newYaw = self.outdoorCameraYaw
  else
    self.cameraYaw = self.cameraYaw + yawOffset
    newYaw = self.cameraYaw
  end
  Me:changeCameraView(newPos, newYaw)
  self:withCurDeltaPosResetCameraPos(newPos)
  self:updateCurrentBodyPart()
end

function WinChangeHouse:pinchCamera(len)
  local camDir = Camera:getActiveCamera():getDirection()
  local pos = Blockman.instance:viewerRenderPos()
  local offsetVec = Lib.v3(camDir.x, camDir.y, camDir.z)
  local newPos = pos + offsetVec * len / World.cfg.buildParams.pinchLengthRatio
  local isYOverstep = self:onOverstepTheBoundary(newPos)
  local oldYOverstep = self:onOverstepTheBoundary(pos, true)
  if isYOverstep and not oldYOverstep then
    return
  end
  Me:changeCameraView(newPos)
  self:withCurDeltaPosResetCameraPos(newPos, not isYOverstep)
end

function WinChangeHouse:withCurDeltaPosResetCameraPos(newPos, isChangeY)
  if self.onOutdoor then
    newPos.y = self:getCurCameraPosY(newPos.y, Me.outDecorationPos)
    if self.curDeltaPos then
      newPos.x = newPos.x - self.curDeltaPos.x
      newPos.z = newPos.z - self.curDeltaPos.z
    end
    local y = isChangeY and newPos.y or self.outdoorCameraPos.y
    self.outdoorCameraPos = Lib.v3(newPos.x, y, newPos.z)
  else
    newPos.y = self:getCurCameraPosY(newPos.y, self.groundPos)
    if self.curDeltaPos then
      newPos.x = newPos.x - self.curDeltaPos.x
      newPos.z = newPos.z - self.curDeltaPos.z
    end
    local y = isChangeY and newPos.y or self.cameraPos.y
    self.cameraPos = Lib.v3(newPos.x, y, newPos.z)
  end
end

function WinChangeHouse:setTerrainClearance(cameraPos, curGroundPos)
  if cameraPos and curGroundPos then
    self.terrainClearance = cameraPos.y - (curGroundPos.y + 1)
  end
end

function WinChangeHouse:getCurCameraPosY(y, groundPos)
  local curY = y
  if groundPos then
    local progress = self.cameraSlider:GetProgress()
    if progress == 1 then
      curY = groundPos.y + 1
    else
      local rate = 1 - 2 * progress
      local param1 = (groundPos.y + 1) * rate
      curY = (y + param1) / (1 + rate)
    end
    self.terrainClearance = curY - (groundPos.y + 1)
    self:updateDeltaPosByProgress(progress)
  end
  return curY
end

function WinChangeHouse:updateDeltaPosByProgress(progress)
  local cameraPosY = self.terrainClearance - self.terrainClearance * 2 * progress
  local cameraPosZ = -self.terrainClearance * math.sin(math.pi * progress) + self.terrainClearance
  local cameraYaw = self.onOutdoor and self.outdoorCameraYaw or self.cameraYaw
  local deltaPos = Lib.posAroundYaw(Lib.v3(0, cameraPosY, cameraPosZ), cameraYaw)
  self.curDeltaPos = deltaPos
end

function WinChangeHouse:onOverstepTheBoundary(newPos, verify)
  local BarMaxCameraPos = self:getBarMaxProgressCameraPos()
  local deltaPos = newPos - BarMaxCameraPos
  local copyPos = newPos
  local isYOverstep = false
  if self.cameraOffset then
    newPos.x = BarMaxCameraPos.x < self.cameraOffset.x.min and self.cameraOffset.x.min + deltaPos.x or newPos.x
    newPos.x = BarMaxCameraPos.x > self.cameraOffset.x.max and self.cameraOffset.x.max + deltaPos.x or newPos.x
    if newPos.y < self.cameraOffset.y.min then
      newPos.y = self.cameraOffset.y.min
      isYOverstep = true
    end
    if newPos.y > self.cameraOffset.y.max then
      newPos.y = self.cameraOffset.y.max
      isYOverstep = true
    end
    newPos.z = BarMaxCameraPos.z < self.cameraOffset.z.min and self.cameraOffset.z.min + deltaPos.z or newPos.z
    newPos.z = BarMaxCameraPos.z > self.cameraOffset.z.max and self.cameraOffset.z.max + deltaPos.z or newPos.z
  end
  if verify then
    newPos = copyPos
  end
  return isYOverstep
end

local function getLength(v)
  return math.sqrt(v.x * v.x + v.y * v.y)
end

local function getAngle(v1, v2)
  local dir = v1.x * v2.y - v2.x * v1.y > 0 and 1 or -1
  local len1 = getLength(v1)
  local len2 = getLength(v2)
  local mr = len1 * len2
  if mr == 0 then
    return 0
  end
  local r = (v1.x * v2.x + v1.y * v2.y) / mr
  if 1 < r then
    r = 1
  end
  if r < -1 then
    r = -1
  end
  return math.acos(r) * dir * 180 / math.pi
end

local function twoFingerTouch(self, input)
  if self.startMoveCam then
    local first = input.touches[1]
    local second = input.touches[2]
    if not self.preVec then
      self.preVec = {
        x = first.position.x - second.position.x,
        y = first.position.y - second.position.y
      }
    end
    local curVec = {
      x = first.position.x - second.position.x,
      y = first.position.y - second.position.y
    }
    local preLength = getLength(self.preVec)
    local curLength = getLength(curVec)
    local deltaLength = curLength - preLength
    local deltaAngle = getAngle(self.preVec, curVec)
    if not self.moveStyle then
      if math.abs(deltaAngle) > World.cfg.buildParams.rotateAngleBoundary then
        self.moveStyle = "rotate"
      elseif math.abs(deltaLength) > World.cfg.buildParams.pinchLengthBoundary then
        self.moveStyle = "pinch"
      else
        return true
      end
    end
    if self.moveStyle == "rotate" then
      if math.abs(deltaAngle) > World.cfg.buildParams.rotateAngleMin and deltaAngle < World.cfg.buildParams.rotateAngleBoundary then
        self:rotateCamera(-deltaAngle)
      end
    else
      self:pinchCamera(deltaLength)
    end
    self.preVec = curVec
    return true
  end
end

function WinChangeHouse:GestureHandler(input)
  if input.type == InputType.Mouse then
    if self.startMoveCam then
      if not self.prePos then
        self.prePos = input.position
      end
      local pos = input.position
      local yaw = pos.x - self.prePos.x > 0 and 5 or -5
      self:rotateCamera(yaw)
      self.prePos = pos
    end
    if input.subtype == MouseInputSubType.RightDown then
      self.startMoveCam = true
      return true
    elseif input.subtype == MouseInputSubType.RightUp then
      self.startMoveCam = nil
      self.prePos = nil
      return false
    end
  end
  if input.type == InputType.TouchScreen then
    if input.subtype == TouchScreenInputSubType.TouchDown or input.subtype == TouchScreenInputSubType.TouchMove then
      if not input.touches[1] or not input.touches[2] then
        return false
      end
      twoFingerTouch(self, input)
      self.startMoveCam = true
      self.cameraMoving = false
      return true
    elseif input.subtype == TouchScreenInputSubType.TouchUp or input.subtype == TouchScreenInputSubType.TouchCancel then
      self.startMoveCam = nil
      self.touchPos = nil
      self.moveStyle = nil
      self.preVec = nil
      return false
    end
  end
end

function WinChangeHouse:GetCurClass()
  return self.className
end

function WinChangeHouse:GetCurScene()
  return self.scene
end

function WinChangeHouse:GetCurFur()
  return self.curFurId or 0
end

return WinChangeHouse
