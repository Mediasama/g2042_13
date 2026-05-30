local WinPetSellBoard = M

function WinPetSellBoard:init()
  WinBase.init(self, "PetSellBoard.json")
  self:initUI()
  self:initEvent()
  self:initItemList()
end

function WinPetSellBoard:toggleChildTouchable(switch)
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

function WinPetSellBoard:initUI()
  self.imgBg = self:child("PetSellBoard-Bg")
  self.imgLeftSide = self:child("PetSellBoard-LeftSide")
  self.imgRightSide = self:child("PetSellBoard-RightSide")
  self.txtTitle = self:child("PetSellBoard-Title")
  self.imgContentBg = self:child("PetSellBoard-Content-Bg")
  self.lytContent = self:child("PetSellBoard-Content")
  self.imgPriceBg = self:child("PetSellBoard-Price-Bg")
  self.imgIcon = self:child("PetSellBoard-Icon")
  self.txtPriceText = self:child("PetSellBoard-Price-Text")
end

function WinPetSellBoard:initItemList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytContent)
  self.itemsGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.itemsGrid:InitConfig(0, 10 * ratio, 1)
  self.itemsGrid:SetAutoColumnCount(false)
  self.itemsAdapter = UIMgr:new_adapter("petSellBoardItem", {1, 0}, {0.160714, 0})
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinPetSellBoard:initEvent()
end

function WinPetSellBoard:subscribeEvent()
end

function WinPetSellBoard:initView(cfg)
  if not cfg or not cfg.info then
    return
  end
  local info = cfg.info
  local shopCfg = Shop.Cfg(info.shopName)
  local showInfo = shopCfg:getShowInfo()
  local priceInfo = showInfo.price[1]
  local title = info.title
  self.txtTitle:SetText(Lang:toText(title))
  self.imgIcon:SetImage(priceInfo.icon)
  self.txtPriceText:SetText(priceInfo.count)
  self.itemsAdapter:clearItems()
  self.itemsAdapter:setData(info.items)
end

function WinPetSellBoard:onHide()
  UI:closeWnd("petSellBoard")
end

function WinPetSellBoard:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petSellBoard")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetSellBoard:onOpen(cfg)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(cfg)
  self:toggleChildTouchable(false)
end

function WinPetSellBoard:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetSellBoard
