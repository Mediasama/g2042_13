local WinGraphic = M

function WinGraphic:init()
  WinBase.init(self, "Graphic.json")
  self:initUI()
  self:initEvent()
end

function WinGraphic:initUI()
  self.imgMain = self:child("Graphic-Main")
  self.imgGraphicBg = self:child("Graphic-BG")
  self.imgDetailBG = self:child("Graphic-DetailBG")
  self.txtDetail = self:child("Graphic-Detail")
  self.txtTitle = self:child("Graphic-Title")
  self.imgICON = self:child("Graphic-ICON")
  self.imgDecUp = self:child("Graphic-DecUp")
  self.imgDecLeft = self:child("Graphic-DecLeft")
  self.imgDecRight = self:child("Graphic-DecRight")
  self.txtQuit = self:child("Graphic-Quit")
  self.txtQuit:SetText(Lang:toText("gui_lang_close"))
  self.txtTitle:SetText(Lang:toText("gui_lang_introductions"))
  self.lytMain2 = self:child("Graphic-Main2")
  self.imgWidget = self:child("Graphic-Img2")
  self.txtDesc2 = self:child("Graphic-Desc2")
  self.lytCountDown = self:child("Graphic-CountDown")
  self.lytCountDown:SetVisible(false)
end

function WinGraphic:initEvent()
  self:subscribe(self.imgGraphicBg, UIEvent.EventWindowClick, function()
    if self.lytCountDown:IsVisible() then
      return
    end
    UI:closeWnd("graphic")
  end)
end

function WinGraphic:clearTimerCountDown()
  self.lytCountDown:SetVisible(false)
  if self.countDownWidget then
    self.lytCountDown:RemoveChildWindow1(self.countDownWidget)
    self.countDownWidget:invoke("destroy")
    self.countDownWidget = nil
  end
end

function WinGraphic:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_TIMER_COUNT_DOWN_INFO, function(name, startTs, timeLength)
    if name == "graphicCountDown" then
      self.lytCountDown:SetVisible(true)
      self.txtQuit:SetVisible(false)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TIMER_COUNT_DOWN_FINISH, function(name, startTs, timeLength)
    if name == "graphicCountDown" then
      self.lytCountDown:SetVisible(false)
      self.txtQuit:SetVisible(true)
    end
  end)
end

function WinGraphic:initView()
  self:root():SetLevel(World.cfg.guideUILevel)
end

function WinGraphic:updateView()
  local data = self.showData or {}
  if not data or not next(data) then
    return
  end
  local title = data.title or nil
  local img = data.img
  local detail = data.detail
  if not data.justShowMain2 then
    self.imgMain:SetVisible(true)
    self.lytMain2:SetVisible(false)
    local WH = data.WH
    if WH then
      self.imgLeft:SetWidth(WH.w or self.imgLeft:GetWidth())
      self.imgLeft:SetHeight(WH.h or self.imgLeft:GetHeight())
    end
    if title then
      self.txtTitle:SetText(Lang:toText(title))
    end
    self.imgICON:SetImage(img)
    self.txtDetail:SetText(Lang:toText(detail))
    self.txtQuit:SetText(Lang:toText("gui_lang_close"))
  else
    self.imgMain:SetVisible(false)
    self.lytMain2:SetVisible(true)
    self.txtDesc2:SetText(Lang:toText(detail))
    if string.find(img, ".effect") then
      self.imgWidget:SetEffectName(img)
      self.imgWidget:PlayEffect()
    else
      self.imgWidget:SetImage(img)
    end
    self.txtQuit:SetText(Lang:toText("gui_lang_free_close_illustration"))
  end
  if data.countDown and data.countDown > 0 then
    if not self.countDownWidget then
      self.countDownWidget = UIMgr:new_widget("timerCountDown", "graphicCountDown", 0, 0)
      self.lytCountDown:AddChildWindow(self.countDownWidget)
    end
    Lib.emitEvent(Event.EVENT_UPDATE_TIMER_COUNT_DOWN_INFO, "graphicCountDown", os.time(), data.countDown)
  end
end

function WinGraphic:onHide()
  UI:closeWnd("graphic")
end

function WinGraphic:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("graphic")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinGraphic:onOpen(data)
  if not data or not next(data) then
    return
  end
  self:clearTimerCountDown()
  self._allEvent = {}
  self.showData = Lib.copy(data)
  self:subscribeEvent()
  self:initView()
  self:updateView()
end

function WinGraphic:onClose(cancelEmitEvent)
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
  local cEmitKey = self.showData and self.showData.cEmitKey
  local cEmitData = self.showData and self.showData.cEmitData
  if cEmitKey and not cancelEmitEvent then
    Lib.emitEvent(Event.EVENT_UPDATE_UI_DATA, cEmitKey, cEmitData)
  end
  self:clearTimerCountDown()
end

return WinGraphic
