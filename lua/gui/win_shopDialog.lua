local ShopConfig = T(Config, "ShopConfig")
M.NotDialogWnd = true

function M:init()
  WinBase.init(self, "ShopDialog.json", false)
  self.callBack = nil
  self:initContent()
  self:initEvent()
end

function M:initContent()
  self.closeBtn = self:child("Dialog-close")
  self.titleText = self:child("Dialog-title-text")
  self.contentText = self:child("Dialog-content")
  self.btnCancel = self:child("Cancel_btn")
  self.txtCancel = self:child("Cancel-Text")
  self.btnConfirm = self:child("Confirm_btn")
  self.txtConfirm = self:child("Confirm-Text")
  self.imgConfirmGold = self:child("Confirm-Gold")
  self.txtConfirmGold = self:child("Confirm-Gold-Num")
  self.lytConfirmPrice = self:child("Confirm-Price")
  self.txtSubscribeVipFree = self:child("Dialog-SubscribeVipFree")
end

function M:initEvent()
  self:subscribe(self.btnCancel, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnConfirm, UIEvent.EventButtonClick, function()
    Shop.DoBuy(self.shopName, self.packet)
    UI:closeWnd(self)
  end)
  self:subscribe(self.closeBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function M:onOpen(shopName, packet)
  local cfg = Shop.Cfg(shopName, Me, packet)
  if not cfg or not cfg.price then
    Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
    return
  end
  self.shopName = shopName
  self.packet = packet
  local showInfo = cfg:getShowInfo()
  if not (showInfo and showInfo.rewards) or not showInfo.rewards[1] then
    Lib.logError("UI open fail, showInfo error", Lib.v2s(showInfo))
    return
  end
  local fullName = shopName or packet and packet.name or ""
  local config = ShopConfig:getCfgByShopName(fullName)
  if config and Me:getFreeShopItemCount(config.id) > 0 then
    local freeCount = Me:getFreeShopItemCount(config.id)
    self.lytConfirmPrice:SetVisible(false)
    self.txtSubscribeVipFree:SetVisible(true)
    self.txtSubscribeVipFree:SetText("VIP FREE " .. freeCount)
  else
    self.txtSubscribeVipFree:SetVisible(false)
    self.lytConfirmPrice:SetVisible(true)
    if showInfo.price and showInfo.price[1] then
      self.txtConfirmGold:SetText(showInfo.price[1].count)
      self.imgConfirmGold:SetImage(showInfo.price[1].icon)
    end
  end
  local uiArgs = cfg.uiParams and cfg.uiParams.args
  if not uiArgs then
    return
  end
  self.txtCancel:SetText(Lang:toText(uiArgs.cancel or ""))
  self.txtConfirm:SetText(Lang:toText(uiArgs.confirm or ""))
  self.titleText:SetText(Lang:toText(uiArgs.title or "gui_common_dialog_title"))
  self.contentText:SetText(Lang:toText(uiArgs.content or ""))
end

function M:onClose()
  if self.timer then
    self.timer()
    self.timer = nil
  end
end

return M
