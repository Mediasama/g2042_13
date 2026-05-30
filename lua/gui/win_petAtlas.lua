local WinPetAtlas = M
local ratio = UIMgr.UIShowManage:getAdapterRatio()

local function toggleMainWndsVisible(self, visible)
  local customWnd = {"chatBar"}
  if not visible then
    table.insert(customWnd, "chatMain")
  end
  for _, wnds in pairs({
    UI:getBaseMainWndListNormal(),
    UI:getCustomMainWndList()
  }) do
    for _, name in pairs(wnds or {}) do
      table.insert(customWnd, name)
    end
  end
  UI:toggleWndsVisible(customWnd, visible)
end

function WinPetAtlas:init()
  WinBase.init(self, "PetAtlas.json")
  self:initUI()
  self:initEvent()
  self:initItemList()
  self:initQualityList()
  self:toggleChildTouchable(false)
end

function WinPetAtlas:initUI()
  self.imgBg = self:child("PetAtlas-Bg")
  self.imgEdge = self:child("PetAtlas-Edge")
  self.imgTitleBg = self:child("PetAtlas-Title-Bg")
  self.txtTitleText = self:child("PetAtlas-Title-Text")
  self.lytQuality = self:child("PetAtlas-Quality")
  self.lytContent = self:child("PetAtlas-Content")
  self.imgBottom = self:child("PetAtlas-Bottom")
  self.btnClose = self:child("PetAtlas-Close")
  self.txtTitleText:SetText(Lang:toText("gui_pet_atlas_title"))
  self.qualityIndex = 0
  self.btnClose:SetVisible(false)
end

function WinPetAtlas:initQualityList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.qualityGrid = UIMgr:new_widget("grid_view", self.lytQuality)
  self.qualityGrid:invoke("INIT_CONFIG", 0, 0 * ratio, 5)
  self.qualityAdapter = UIMgr:new_adapter("petAtlasQualityItem", {0.2, 0}, {1, 0})
  self.qualityGrid:invoke("setAdapter", self.qualityAdapter)
  self.qualityGrid:invoke("MOVE_ABLE", false)
end

function WinPetAtlas:initItemList()
  self.itemGrid = UIMgr:new_widget("grid_view", self.lytContent)
  self.itemGrid:SetAutoColumnCount(false)
  self.itemAdapter = UIMgr:new_adapter("petAtlasItem", {0.144724, 0}, {0.317181, 0})
  self.itemGrid:invoke("setAdapter", self.itemAdapter)
end

function WinPetAtlas:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    self:toggleChildTouchable(false)
    self:changePlayerCameraView(true)
  end)
end

function WinPetAtlas:setQualityAdapterData()
  local qualityData = {}
  for index = 1, 5 do
    local data = {
      quality = index,
      total = Me:getTotalPetNumByQuality(index),
      current = Me:getCurrentPetNumByQuality(index)
    }
    table.insert(qualityData, data)
  end
  self.qualityAdapter:setData(qualityData)
end

function WinPetAtlas:setItemAdapterData()
  local atlasData = Me:getPetAtlasData(self.qualityIndex)
  self.itemAdapter:setData(atlasData)
end

function WinPetAtlas:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_ATLAS_DATA, function()
    self:updateView()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_PET_ATLAS_ITEM_EDGE, function(qualityIndex)
    if self.qualityIndex == qualityIndex then
      self.qualityIndex = 0
    else
      self.qualityIndex = qualityIndex
    end
    self:setItemAdapterData()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_PLAYER_MOVE_STATUS_CHANGE, function(switch)
    if self.isGaze then
      self:toggleChildTouchable(false)
      self:changePlayerCameraView(true)
    end
  end)
end

function WinPetAtlas:updateView()
  self.qualityAdapter:clearItems()
  self.itemAdapter:clearItems()
  self:setQualityAdapterData()
  self:setItemAdapterData()
end

function WinPetAtlas:onHide()
  UI:closeWnd("petAtlas")
end

function WinPetAtlas:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petAtlas")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetAtlas:changePlayerCameraView(showPlayerView)
  local smooth = World.cfg.InterractiveCameraSpdIn or 20
  if showPlayerView then
    self.isGaze = nil
    Me:resetCamera(nil, nil, nil, nil, smooth)
    self.btnClose:SetVisible(false)
    toggleMainWndsVisible(self, true)
    return
  end
  self.isGaze = true
  self.btnClose:SetVisible(true)
  toggleMainWndsVisible(self, false)
  local cfg = self.sceneCfg and self.sceneCfg.camera or {}
  local offset = Vector3.fromTable(cfg.offset or {
    x = 5,
    y = 10,
    z = 5
  })
  local attachObj = World.CurWorld:getEntity(self.attachObjId)
  if not attachObj then
    Lib.logError("not found pet atlas attach obj")
    return
  end
  local newPos = attachObj:getPosition() + Lib.posAroundYaw(offset, attachObj:getRotationYaw())
  local newYaw = cfg.yaw
  local newPitch = cfg.pitch
  local newDis = cfg.distance or 6
  Me:changeCameraPos(newPos, newYaw, newPitch, newDis, smooth)
end

function WinPetAtlas:toggleChildTouchable(switch)
  local findNodeWithIndex
  
  function findNodeWithIndex(root)
    local count = root:GetChildCount()
    for i = 1, count do
      local child = root:GetChildByIndex(i - 1)
      child:SetTouchable(switch)
      findNodeWithIndex(child)
    end
  end
  
  findNodeWithIndex(self:root())
end

function WinPetAtlas:onOpen(cfg, objID)
  self._allEvent = {}
  self.attachObjId = objID
  self.sceneCfg = cfg
  self:subscribeEvent()
  local interval = (self.sceneCfg.width and {
    self.sceneCfg.width / 0.64
  } or {
    self.sceneCfg.height * 0.64
  })[1] or 20
  self.itemGrid:InitConfig(interval * ratio, interval * ratio, 6)
  self:updateView()
  self:toggleChildTouchable(false)
end

function WinPetAtlas:onClose()
  self.attachObjId = nil
  self.sceneCfg = nil
  self.isGaze = nil
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetAtlas
