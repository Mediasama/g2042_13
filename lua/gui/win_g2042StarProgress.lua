local WinG2042StarProgress = M

function WinG2042StarProgress:init()
  WinBase.init(self, "G2042StarProgress.json")
  self:initUI()
  self:initEvent()
end

function WinG2042StarProgress:initUI()
  self.imgBg = self:child("G2042StarProgress-Bg")
  self.imgContentBg = self:child("G2042StarProgress-ContentBg")
  self.imgHeadIcon = self:child("G2042StarProgress-HeadIcon")
  self.txtCurrentNum = self:child("G2042StarProgress-CurrentNum")
  self.grdProgress = self:child("G2042StarProgress-Progress")
  self.imgStarIcon = self:child("G2042StarProgress-StarIcon")
  self.btnConfirmBtn = self:child("G2042StarProgress-ConfirmBtn")
  self.imgLeftIn = self:child("G2042StarProgress-LeftIn")
  self.imgDecRight = self:child("G2042StarProgress-DecRight")
  self.imgHeadImg = self:child("G2042StarProgress-HeadImg")
  self.lytCountDownContent = self:child("G2042StarProgress-NextCountDown")
  self.lytCountDown = self:child("G2042StarProgress-TimeCountDown")
  self.imgCountDown = self:child("G2042StarProgress-timeCountDownIcon")
  self.btnClose = self:child("G2042StarProgress-Close")
  self.todayStage = {
    {
      icon = self:child("G2042StarProgress-Progress1"),
      txt = self:child("G2042StarProgress-Progress1Num")
    },
    {
      icon = self:child("G2042StarProgress-Progress2"),
      txt = self:child("G2042StarProgress-Progress2Num")
    },
    {
      icon = self:child("G2042StarProgress-Progress3"),
      txt = self:child("G2042StarProgress-Progress3Num")
    },
    {
      icon = self:child("G2042StarProgress-Progress4"),
      txt = self:child("G2042StarProgress-Progress4Num")
    },
    {
      icon = self:child("G2042StarProgress-Progress5"),
      txt = self:child("G2042StarProgress-Progress5Num")
    }
  }
  self.btnConfirmBtn:SetText(Lang:toText("gui_lang_open_fragment_lottery"))
  local sum = 0
  for index, cfg in pairs(World.cfg.pickStarConfig.list) do
    sum = sum + (cfg.class1 + cfg.class2) * 5
    self.todayStage[index].txt:SetText(sum)
  end
end

function WinG2042StarProgress:initEvent()
  self:subscribe(self.btnConfirmBtn, UIEvent.EventButtonClick, function()
    UI:openWnd("fragmentLottery")
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinG2042StarProgress:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CHANGE_CURRENCY, function()
    self:initView()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_GOLD_STAR, function()
    self:refreshCountDown()
  end)
end

function WinG2042StarProgress:initView()
  local todayStarCount = Me:getDayStar()
  self.txtCurrentNum:SetText("x" .. todayStarCount)
  self.grdProgress:SetProgress(todayStarCount / 100)
end

function WinG2042StarProgress:refreshCountDown()
  local goldIndex = Me:getGoldIndex()
  local nextCfg = World.cfg.pickStarConfig.list[goldIndex]
  if nextCfg and nextCfg.time > 0 then
    local loginTime = Me:getDayLoginTime()
    self.lytCountDownContent:SetVisible(true)
    if self.countDownWidget == nil then
      self.countDownWidget = UIMgr:new_widget("timerCountDown", "starCountDown", loginTime, nextCfg.time)
      self.countDownWidget:GetChildByIndex(1):SetTextBoader({
        0,
        0,
        0,
        1
      })
      self.lytCountDown:AddChildWindow(self.countDownWidget)
    else
      Lib.emitEvent(Event.EVENT_UPDATE_TIMER_COUNT_DOWN_INFO, "starCountDown", loginTime, nextCfg.time)
    end
  else
    self.lytCountDownContent:SetVisible(false)
    self:clearTimerCountDown()
  end
  for index = 1, goldIndex - 1 do
    if not self.todayStage[index] then
      break
    end
    self.todayStage[index].icon:SetImage("set:g2042_star.json image:img_0_refreshed")
  end
  if self.todayStage[goldIndex] then
    self.lytCountDownContent:SetXPosition(self.todayStage[goldIndex].icon:GetXPosition())
  end
end

function WinG2042StarProgress:clearTimerCountDown()
  self.imgCountDown:SetVisible(false)
  if self.countDownWidget then
    self.lytCountDown:RemoveChildWindow1(self.countDownWidget)
    self.countDownWidget:invoke("destroy")
    self.countDownWidget = nil
  end
end

function WinG2042StarProgress:onHide()
  UI:closeWnd("g2042StarProgress")
end

function WinG2042StarProgress:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("g2042StarProgress")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinG2042StarProgress:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self:refreshCountDown()
end

function WinG2042StarProgress:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinG2042StarProgress
