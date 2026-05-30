local WinPetAtlas2D = M
local ratio = UIMgr.UIShowManage:getAdapterRatio()

function WinPetAtlas2D:init()
  WinBase.init(self, "PetAtlas2D.json")
  self:initUI()
  self:initEvent()
  self:initItemList()
  self:initQualityList()
end

function WinPetAtlas2D:initUI()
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
end

function WinPetAtlas2D:initQualityList()
  self.qualityGrid = UIMgr:new_widget("grid_view", self.lytQuality)
  self.qualityGrid:invoke("INIT_CONFIG", 0 * ratio, 0 * ratio, 5)
  self.qualityAdapter = UIMgr:new_adapter("petAtlasQualityItem", {0.193182, 0}, {0.970874, 0})
  self.qualityGrid:invoke("setAdapter", self.qualityAdapter)
  self.qualityGrid:SetClipChild(false)
  self.qualityGrid:invoke("MOVE_ABLE", false)
end

function WinPetAtlas2D:initItemList()
  self.itemGrid = UIMgr:new_widget("grid_view", self.lytContent)
  self.itemGrid:SetAutoColumnCount(false)
  self.itemAdapter = UIMgr:new_adapter("petAtlasItem", {0.145854, 0}, {0.337209, 0})
  self.itemGrid:invoke("setAdapter", self.itemAdapter)
end

function WinPetAtlas2D:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinPetAtlas2D:setQualityAdapterData()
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

function WinPetAtlas2D:setItemAdapterData()
  local atlasData = Me:getPetAtlasData(self.qualityIndex)
  self.itemAdapter:setData(atlasData)
end

function WinPetAtlas2D:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_ATLAS_DATA, function()
    self:updateView()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_PET_ATLAS_ITEM_EDGE, function(qualityIndex)
    if self.qualityIndex == qualityIndex then
      self.qualityIndex = 0
    else
      self.qualityIndex = qualityIndex
    end
    self.itemAdapter:setScrollOffset(0)
    self:setItemAdapterData()
  end)
end

function WinPetAtlas2D:updateView()
  self.qualityAdapter:clearItems()
  self.itemAdapter:clearItems()
  self:setQualityAdapterData()
  self:setItemAdapterData()
end

function WinPetAtlas2D:onHide()
  UI:closeWnd("petAtlas2D")
end

function WinPetAtlas2D:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petAtlas2D")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetAtlas2D:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  local interval = 20
  self.itemGrid:InitConfig(interval * ratio, interval * ratio, 6)
  self:updateView()
end

function WinPetAtlas2D:onClose()
  Lib.emitEvent(Event.EVENT_SHOW_PET_ATLAS_ITEM_EDGE, self.qualityIndex or 0)
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetAtlas2D
