M.NotDialogWnd = true

function M:init()
  WinBase.init(self, "CommonDialog.json", false)
  self.callBack = nil
  self:initContent()
  self:initEvent()
end

function M:initContent()
  self.closeBtn = self:child("CommonDialog-close")
  self.titleText = self:child("CommonDialog-title-text")
  self.contentText = self:child("CommonDialog-content")
  self.btnCancel = self:child("Cancel_btn")
  self.txtCancel = self:child("Cancel-Text")
  self.btnConfirm = self:child("Confirm_btn")
  self.txtConfirm = self:child("Confirm-Text")
  self.txtCancel:SetText(Lang:toText("buy_cancel"))
  self.txtConfirm:SetText(Lang:toText("buy_sure"))
end

function M:initEvent()
  self:subscribe(self.btnCancel, UIEvent.EventButtonClick, function()
    if self.callbackFunc then
      self.callbackFunc(false)
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnConfirm, UIEvent.EventButtonClick, function()
    if self.callbackFunc then
      self.callbackFunc(true)
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.closeBtn, UIEvent.EventButtonClick, function()
    if self.callbackFunc then
      self.callbackFunc(false)
    end
    UI:closeWnd(self)
  end)
end

function M:onOpen(titleStr, contentStr, callbackFunc)
  self.callbackFunc = callbackFunc
  self.titleText:SetText(Lang:toText(titleStr))
  self.contentText:SetText(Lang:toText(contentStr))
end

function M:onClose()
end

return M
