local WinLittleAtlas = M
local PetConfig = T(Config, "PetConfig")
local ratio = UIMgr.UIShowManage:getAdapterRatio()

function WinLittleAtlas:init()
  WinBase.init(self, "LittleAtlas.json")
  self:initUI()
  self:initEvent()
  self:initItemList()
  UI:toggleChildTouchable(self, false)
end

function WinLittleAtlas:initUI()
  self.imgBG = self:child("LittleAtlas-BG")
  self.imgBGLeftDec = self:child("LittleAtlas-BGLeftDec")
  self.imgBGRightDec = self:child("LittleAtlas-BGRightDec")
  self.lytContents = self:child("LittleAtlas-Contents")
  self.imgPrice = self:child("LittleAtlas-PriceIcon")
  self.txtPrice = self:child("LittleAtlas-PriceCount")
end

function WinLittleAtlas:initItemList()
  self.itemGrid = UIMgr:new_widget("grid_view", self.lytContents)
  self.itemGrid:SetAutoColumnCount(false)
  self.itemAdapter = UIMgr:new_adapter("petAtlasItem", {0.29918, 0}, {0.43284, 0})
  self.itemGrid:invoke("setAdapter", self.itemAdapter)
  self.itemGrid:SetAutoColumnCount(false)
end

function WinLittleAtlas:setItemAdapterData()
  local interval = (self.sceneCfg.width and {
    self.sceneCfg.width / 0.7
  } or {
    self.sceneCfg.height * 0.7
  })[1] or 20
  self.itemGrid:InitConfig(interval * ratio, interval * ratio, 3)
  if self.sceneCfg.shopName then
    local shop = Shop.Cfg(self.sceneCfg.shopName, Me)
    local showInfo = shop:getShowInfo()
    local price = showInfo.price[1]
    self.imgPrice:SetImage(price.icon)
    self.txtPrice:SetText(price.count)
    local atlasData = Me:getPetRandomPoolAtlasData(shop.randomReward.normalPool, 1)
    self.itemAdapter:setData(atlasData)
  end
end

function WinLittleAtlas:initEvent()
end

function WinLittleAtlas:subscribeEvent()
end

function WinLittleAtlas:onHide()
  UI:closeWnd("littleAtlas")
end

function WinLittleAtlas:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("littleAtlas")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinLittleAtlas:onOpen(cfg, objID)
  self._allEvent = {}
  self.attachObjId = objID
  self.sceneCfg = cfg
  self:subscribeEvent()
  self:setItemAdapterData()
  UI:toggleChildTouchable(self, false)
end

function WinLittleAtlas:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinLittleAtlas
