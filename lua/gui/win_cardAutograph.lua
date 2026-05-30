local WinCardAutograph = M

function WinCardAutograph:init()
  WinBase.init(self, "CardAutograph.json")
  self:initUI()
  self:initEvent()
end

function WinCardAutograph:initUI()
  self.imgBg = self:child("CardAutograph-Bg")
  self.btnCloseBtn = self:child("CardAutograph-Close-Btn")
  self.imgImg = self:child("CardAutograph-Img")
  self.txtTitle = self:child("CardAutograph-Title")
  self.editInputEdit = self:child("CardAutograph-Input-Edit")
  self.txtContent = self:child("CardAutograph-Content")
  self.btnOkBtn = self:child("CardAutograph-Ok-Btn")
  self.txtTitle:SetText(Lang:toText("gui_card_autograph"))
  self.editInputEdit:SetMaxLength(World.cfg.cardAutographMaxChatCount or 80)
end

function WinCardAutograph:initEvent()
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnOkBtn, UIEvent.EventButtonClick, function()
    self:saveMsg()
    UI:closeWnd(self)
  end)
  self:subscribe(self.editInputEdit, UIEvent.EventEditTextInput, function(window, trigger)
    local inputStr = self.editInputEdit:GetPropertyString("Text", "")
    local validationMsg = World.CurWorld:filterWord(inputStr)
    if validationMsg ~= inputStr then
      Me:showCentreTip({
        tip = Lang:toText("gui_blackboard_msg_wrongful"),
        duration = 2
      })
      self.editInputEdit:SetProperty("Text", "")
      return
    end
    self.msg = inputStr
    self:setMsg()
  end)
end

function WinCardAutograph:subscribeEvent()
end

function WinCardAutograph:initView()
end

function WinCardAutograph:setMsg()
  self.txtContent:SetText(self.msg)
end

function WinCardAutograph:saveMsg()
  if self.msg then
    Me:sendPacket({
      pid = "CardSaveAutograph",
      msg = self.msg
    })
    Lib.emitEvent(Event.EVENT_CARD_AUTOGRAPH_UPDATE, self.msg)
  end
end

function WinCardAutograph:onHide()
  UI:closeWnd("cardAutograph")
end

function WinCardAutograph:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("cardAutograph")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinCardAutograph:onOpen()
  self.editInputEdit:SetProperty("Text", "")
  self._allEvent = {}
  self.msg = ""
  self:subscribeEvent()
  self:initView()
end

function WinCardAutograph:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinCardAutograph
