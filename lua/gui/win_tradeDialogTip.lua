local WinTradeDialogTip = M

function WinTradeDialogTip:init()
  WinBase.init(self, "TradeDialogTip.json")
  self:initUI()
  self:initEvent()
end

function WinTradeDialogTip:initUI()
  self.imgBg = self:child("TradeDialogTip-Bg")
  self.txtTopMsg = self:child("TradeDialogTip-TopMsg")
  self.txtCountDown = self:child("TradeDialogTip-CountDown")
  self.txtDownMsg = self:child("TradeDialogTip-DownMsg")
  self.btnBtn = self:child("TradeDialogTip-Btn")
  self.txtBtnTxt = self:child("TradeDialogTip-Btn-Txt")
  self.btnConsentBtn = self:child("TradeDialogTip-Btn_0")
  self:child("TradeDialogTip-Btn-Txt_0"):SetText(Lang:toText("gui_accept"))
  self.btnCloseBtn = self:child("TradeDialogTip-Close-Btn")
  self.lytRefuseTransaction = self:child("TradeDialogTip-refuseTransaction")
  self.txtRefuseMsg = self:child("TradeDialogTip-refuseMsg")
  self.imgRefuseSelect = self:child("TradeDialogTip-refuseSelect")
  self.btnRefuseConfirm = self:child("TradeDialogTip-refuseConfirm")
  self.txtRefuseMsg:SetText(Lang:toText("gui_lang_refuse_transaction_target"))
end

local function isNoMoreTrade(self)
  return self.imgRefuseSelect:IsVisible()
end

function WinTradeDialogTip:initEvent()
  self:subscribe(self.btnBtn, UIEvent.EventButtonClick, function()
    Me:refuseTradeRequest(isNoMoreTrade(self))
    self:onHide()
  end)
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    Me:refuseTradeRequest(isNoMoreTrade(self))
    self:onHide()
  end)
  self:subscribe(self.btnConsentBtn, UIEvent.EventButtonClick, function()
    Me:consentTradeRequest(isNoMoreTrade(self))
    self:onHide()
  end)
  self:subscribe(self.btnRefuseConfirm, UIEvent.EventButtonClick, function()
    self.imgRefuseSelect:SetVisible(true)
  end)
end

function WinTradeDialogTip:subscribeEvent()
end

function WinTradeDialogTip:initView()
end

function WinTradeDialogTip:onHide()
  UI:closeWnd("tradeDialogTip")
end

function WinTradeDialogTip:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("tradeDialogTip")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinTradeDialogTip:onOpen(data)
  self.imgRefuseSelect:SetVisible(false)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self.startTime = data.startTime
  self.duration = data.duration
  self.objID = data.objID
  if not self.duration or self.duration <= 0 or not self.objID then
    return
  end
  self:updateCountDown()
end

function WinTradeDialogTip:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

function WinTradeDialogTip:updateCountDown()
  if self.CountDownTimer then
    self.CountDownTimer()
    self.CountDownTimer = nil
  end
  local target = World.CurWorld:getEntity(self.objID)
  if not target or not target:isValid() then
    return
  end
  local entityName = World.getEntityOriginalName(target.name)
  self.txtTopMsg:SetText(Lang:toText({
    "gui_trade_dialog_top_msg_1",
    entityName
  }))
  self.txtBtnTxt:SetText(Lang:toText("gui_button_refuse_text"))
  local endTime = 1
  if self.startTime then
    endTime = self.startTime + self.duration
  end
  self.txtCountDown:SetText(endTime - Me:getCorrectTime())
  self.CountDownTimer = World.LightTimer("WinTradeDialogTip:updateCountDown", 10, function()
    local countDown = endTime - Me:getCorrectTime()
    self.txtCountDown:SetText(math.floor(countDown))
    if countDown <= 0 then
      self:onHide()
      return false
    end
    return true
  end)
end

return WinTradeDialogTip
