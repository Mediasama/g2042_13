function M:init()
  WinBase.init(self, "BuyConfirm.json", false)
  
  self:initUI()
  self:initEvent()
end

function M:initUI()
  self.lytBuyConfirm = self:child("BuyConfirm")
  self.lytBuyConfirmContent = self:child("BuyConfirm-Content")
  self.imgBuyConfirmBg = self:child("BuyConfirm-Bg")
  self.imgBuyConfirmIcon = self:child("BuyConfirm-Icon")
  self.txtBuyConfirmDesc = self:child("BuyConfirm-Desc")
  self.btnBuyConfirmBuyBtn = self:child("BuyConfirm-BuyBtn")
  self.imgBuyConfirmBtnPriceIcon = self:child("BuyConfirm-BtnPriceIcon")
  self.txtBuyConfirmBtnPriceCount = self:child("BuyConfirm-BtnPriceCount")
  self.imgBuyConfirmClose = self:child("BuyConfirm-Close")
  self.imgBuyConfirmTab = self:child("BuyConfirm-Tab")
  self.imgBuyConfirmTabIcon = self:child("BuyConfirm-Tab-Icon")
end

function M:initEvent()
  self:subscribe(self.btnBuyConfirmBuyBtn, UIEvent.EventButtonClick, function()
    if self.shopName then
      Shop.DoBuy(self.shopName, self.packet)
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.imgBuyConfirmClose, UIEvent.EventWindowClick, function()
    UI:closeWnd(self)
  end)
end

function M:subscribeEvent()
end

function M:initView()
end

function M:onHide()
  UI:closeWnd("BuyConfirm")
end

function M:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("BuyConfirm")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function M:onOpen(fullName, packet)
  self._allEvent = {}
  self.shopName = nil
  self.packet = nil
  self:subscribeEvent()
  self:initView()
  local cfg = Shop.Cfg(fullName, Me, packet)
  if not cfg or not cfg.price then
    Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
    return
  end
  self.imgBuyConfirmTab:SetVisible(false)
  self.shopName = fullName
  self.packet = packet
  local showInfo = cfg:getShowInfo()
  if not (showInfo and showInfo.rewards) or not showInfo.rewards[1] then
    Lib.logError("UI open fail, showInfo error", Lib.v2s(showInfo))
    return
  end
  self.imgBuyConfirmIcon:SetImage(showInfo.rewards[1].icon)
  self.imgBuyConfirmBtnPriceIcon:SetImage(showInfo.price[1].icon)
  self.txtBuyConfirmBtnPriceCount:SetText(showInfo.price[1].count)
  self.txtBuyConfirmDesc:SetText(Lang:toText(showInfo.rewards[1].name))
  if showInfo.rewards[1].tab and showInfo.rewards[1].tab[1] then
    self.imgBuyConfirmTab:SetVisible(true)
    self.imgBuyConfirmTabIcon:SetImage(showInfo.rewards[1].tab[1])
  end
end

function M:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return M
