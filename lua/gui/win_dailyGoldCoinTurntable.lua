local TurntableConfig = T(Config, "TurntableConfig")
local WinDailyGoldCoinTurntable = M
local initSomeData, organizeArray
local dailyGoldCoinTurntableInfo = World.cfg.dailyGoldCoinTurntableInfo or {}
local initialRate = dailyGoldCoinTurntableInfo.initialRate or 14
local minRate = dailyGoldCoinTurntableInfo.minRate or 2
local accelerate = dailyGoldCoinTurntableInfo.accelerate or 4
local slowDown = dailyGoldCoinTurntableInfo.slowDown or 2
local startSlowDown = dailyGoldCoinTurntableInfo.startSlowDown or 7
local endTipCount = dailyGoldCoinTurntableInfo.endTipCount or 3
local inherentQuantity = dailyGoldCoinTurntableInfo.inherentQuantity or 14
local variable = dailyGoldCoinTurntableInfo.variable or 2
local GetDayRemainingTime

function GetDayRemainingTime()
  local toYear = os.date("*t").year
  local toMonth = os.date("*t").month
  local toDay = os.date("*t").day
  local toTime = os.time({
    year = toYear,
    month = toMonth,
    day = toDay,
    hour = 23,
    min = 59,
    sec = 59
  })
  local time = os.time()
  return toTime - time + 1
end

function WinDailyGoldCoinTurntable:init()
  WinBase.init(self, "DailyGoldCoinTurntable.json")
  self:initData()
  self:initUI()
  self:initEvent()
end

function WinDailyGoldCoinTurntable:initData()
  self.turntableData = Me:getRandomPoolByCount()
  self.canTurntable = false
  local dailyGoldCoinTurntableInfo = Me:getDailyGoldCoinTurntableInfo()
  if dailyGoldCoinTurntableInfo.useTime then
    if dailyGoldCoinTurntableInfo.useTime < os.time() and not Lib.isSameDay(dailyGoldCoinTurntableInfo.useTime, os.time()) then
      self.canTurntable = true
    end
  else
    self.canTurntable = true
  end
end

function WinDailyGoldCoinTurntable:initUI()
  self.lytMask = self:child("DailyGoldCoinTurntable-mask")
  self.lytWnd = self:child("DailyGoldCoinTurntable-wnd")
  self.imgTurntable = self:child("DailyGoldCoinTurntable-turntable")
  self.lytAwardList = self:child("DailyGoldCoinTurntable-awardList")
  self.txtAverageReward = {}
  self.txtPrivilegesReward = {}
  self.imgAverageMask = {}
  self.imgPrivilegesMask = {}
  self.lytRouletteEffect = {}
  self.imgAverageMaskIcon = {}
  self.imgPrivilegesMaskIcon = {}
  for i = 1, 7 do
    self.txtAverageReward[i] = self:child(string.format("DailyGoldCoinTurntable-averageReward_%d", i))
    self.txtPrivilegesReward[i] = self:child(string.format("DailyGoldCoinTurntable-privilegesReward_%d", i))
    self.imgAverageMask[i] = self:child(string.format("DailyGoldCoinTurntable-averageMask_%d", i))
    self.imgPrivilegesMask[i] = self:child(string.format("DailyGoldCoinTurntable-privilegesMask_%d", i))
    self.lytRouletteEffect[i] = self:child(string.format("DailyGoldCoinTurntable-rouletteEffect_%d", i))
    self.imgAverageMaskIcon[i] = self:child(string.format("DailyGoldCoinTurntable-averageMaskIcon_%d", i))
    self.imgPrivilegesMaskIcon[i] = self:child(string.format("DailyGoldCoinTurntable-privilegesMaskIcon_%d", i))
  end
  self.imgCentre = self:child("DailyGoldCoinTurntable-centre")
  self.btnCentreBtn = self:child("DailyGoldCoinTurntable-centreBtn")
  self.lytInfo = self:child("DailyGoldCoinTurntable-info")
  self.imgIconBg = self:child("DailyGoldCoinTurntable-iconBg")
  self.imgDecorate1 = self:child("DailyGoldCoinTurntable-decorate1")
  self.imgDecorate2 = self:child("DailyGoldCoinTurntable-decorate2")
  self.imgIcon = self:child("DailyGoldCoinTurntable-icon")
  self.imgDecBg = self:child("DailyGoldCoinTurntable-decBg")
  self:child("DailyGoldCoinTurntable-decTitle"):SetText(Lang:toText("gui_turntable_dec_title"))
  self:child("DailyGoldCoinTurntable-dec"):SetText(Lang:toText("gui_turntable_dec"))
  self.btnBecomeVIP = self:child("DailyGoldCoinTurntable-becomeVIP")
  self.btnBecomeVIP:SetText(Lang:toText("gui_become_a_vip"))
  self.imgCountDown = self:child("DailyGoldCoinTurntable-countDown")
  self.txtCountDownText = self:child("DailyGoldCoinTurntable-countDownText")
  self.btnClose = self:child("DailyGoldCoinTurntable-close")
  self.btnBecomeVIP:SetText(Lang:toText("gui_become_vip"))
  self.imgCountdownBg = self:child("DailyGoldCoinTurntable-countdownBg")
  self.txtCountdownText = self:child("DailyGoldCoinTurntable-countdownText")
  self.imgCentreEffect = self:child("DailyGoldCoinTurntable-centre_effect")
end

function WinDailyGoldCoinTurntable:initEvent()
  self:subscribe(self.btnCentreBtn, UIEvent.EventButtonClick, function()
    if self.inLottery then
      return
    end
    self:initTurntableTimer()
    self.inLottery = true
    Me:startDailyGoldCoinTurntableLottery(function(ret)
      if ret and ret[1] then
        self:startSpinningTurntable(ret[1].sortId)
      else
        self.inLottery = false
      end
    end)
  end)
  self:subscribe(self.btnBecomeVIP, UIEvent.EventButtonClick, function()
    if self.inLottery then
      return
    end
    Me:reportEvent(Define.newDesignEventKey.TurntableClickVip)
    UI:openWnd("recommendShop", "myplugin/recommend_vip")
  end)
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    if self.inLottery then
      return
    end
    self:onHide()
  end)
end

function WinDailyGoldCoinTurntable:subscribeEvent()
end

function WinDailyGoldCoinTurntable:initView()
  self:initData()
  for i, v in pairs(self.lytRouletteEffect) do
    v:SetVisible(false)
  end
  self:updateTurntableInfo()
  if self.canTurntable then
    self:initSpinningTurntable()
  end
end

function WinDailyGoldCoinTurntable:showUpdateCountdown()
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self.imgCountdownBg:SetVisible(not self.canTurntable)
  if not self.canTurntable then
    local GetDayRemainingTime = GetDayRemainingTime()
    self.txtCountdownText:SetText(Lib.getFormatTime(GetDayRemainingTime))
    self._timer[#self._timer + 1] = World.Timer(20, function()
      GetDayRemainingTime = GetDayRemainingTime - 1
      if 0 < GetDayRemainingTime then
        self.txtCountdownText:SetText(Lib.getFormatTime(GetDayRemainingTime))
        return true
      end
      return false
    end)
  end
  local remainingTime = Me:checkAuthRemainingTime("privilege_gold")
  if remainingTime and 0 < remainingTime then
    self.btnBecomeVIP:SetVisible(false)
    self.imgCountDown:SetVisible(true)
    self.txtCountDownText:SetText(Lib.getFormatTime(remainingTime))
    self._timer[#self._timer + 1] = World.Timer(20, function()
      remainingTime = remainingTime - 1
      if 0 < remainingTime then
        self.txtCountDownText:SetText(Lib.getFormatTime(remainingTime))
        return true
      end
      self.btnBecomeVIP:SetVisible(true)
      self.imgCountDown:SetVisible(false)
      return false
    end)
  else
    self.btnBecomeVIP:SetVisible(true)
    self.imgCountDown:SetVisible(false)
  end
end

function WinDailyGoldCoinTurntable:updateTurntableInfo()
  self.surplus = {}
  for i, v in ipairs(self.txtAverageReward or {}) do
    self:updateItemInfo(i, self.turntableData[i])
  end
  self.btnCentreBtn:SetEnabled(self.canTurntable)
  self.btnCentreBtn:SetTouchable(self.canTurntable)
  self.imgCentreEffect:SetVisible(self.canTurntable)
  self.inLottery = false
  self:showUpdateCountdown()
end

function WinDailyGoldCoinTurntable:updateItemInfo(index, data)
  if not data then
    Lib.logError("--updateItemInfo-data-nil-", index)
    return
  end
  if data.shop1 then
    local shop1 = Shop.Cfg(data.shop1)
    if not shop1 then
      Lib.logError("no shop1 config", data)
      return
    end
    local shop1Info = shop1:getShowInfo()
    self.txtAverageReward[index]:SetText(shop1Info.rewards[1].count)
  end
  if data.shop2 then
    local shop2 = Shop.Cfg(data.shop2)
    if not shop2 then
      Lib.logError("no shop2 config", data)
      return
    end
    local shop2Info = shop2:getShowInfo()
    self.txtPrivilegesReward[index]:SetText(shop2Info.rewards[1].count)
  end
  self.imgAverageMask[index]:SetVisible(not data.canGet)
  self.imgPrivilegesMask[index]:SetVisible(not data.canGet and data.isGetAll)
  self.imgAverageMaskIcon[index]:SetVisible(not data.canGet and not data.isGetAll)
  self.imgPrivilegesMaskIcon[index]:SetVisible(not data.canGet and data.isGetAll)
  if data.canGet then
    table.insert(self.surplus, index)
  end
end

function WinDailyGoldCoinTurntable:onHide()
  UI:closeWnd("dailyGoldCoinTurntable")
end

function WinDailyGoldCoinTurntable:showTurntableEffect(node)
  if self.turntableSoundId then
    Me:stopSound(self.turntableSoundId)
    self.turntableSoundId = nil
  end
  if World.cfg.GetTurntableSound then
    self.turntableSoundId = Me:playSound(World.cfg.GetTurntableSound)
  end
  node:SetVisible(true)
  node:PlayEffect()
end

function WinDailyGoldCoinTurntable:initSpinningTurntable()
  self:initTurntableTimer()
  local surplus = self.surplus
  local i = 1
  if not surplus[i] then
    self.curPosition = nil
    return
  end
  self:showTurntableEffect(self.lytRouletteEffect[surplus[i]])
  self.curPosition = surplus[i]
  self.turntableTimer[#self.turntableTimer + 1] = World.Timer(20, function()
    i = i + 1
    if i > #surplus then
      i = 1
    end
    self:showTurntableEffect(self.lytRouletteEffect[surplus[i]])
    self.curPosition = surplus[i]
    return true
  end)
end

function WinDailyGoldCoinTurntable:initTurntableTimer()
  for _, timer in pairs(self.turntableTimer or {}) do
    if timer then
      timer()
    end
  end
  self.turntableTimer = {}
end

function organizeArray(self, hit)
  local surplus = self.surplus
  local data = {}
  local maxNum = #surplus * variable + inherentQuantity
  local arrCount = #surplus
  local onFindHit = false
  for i = 1, maxNum do
    if surplus[arrCount] == hit then
      onFindHit = true
    end
    if onFindHit then
      table.insert(data, surplus[arrCount])
    end
    arrCount = arrCount - 1
    if arrCount < 1 then
      arrCount = #surplus
    end
  end
  if self.curPosition then
    local errorPosition = true
    local backup = Lib.copy(data)
    for i = #data, 1, -1 do
      if data[i] == self.curPosition then
        errorPosition = false
        break
      end
      data[i] = nil
    end
    if errorPosition then
      data = backup
    end
  end
  return data
end

function WinDailyGoldCoinTurntable:startSpinningTurntable(hit)
  self:initTurntableTimer()
  local surplus = self.surplus
  local data
  if 1 < #surplus then
    data = organizeArray(self, hit)
  else
    data = surplus
  end
  if #data <= 0 then
    return
  end
  initialRate = dailyGoldCoinTurntableInfo.initialRate or 14
  local count = #data
  local i = 0
  self:showTurntableEffect(self.lytRouletteEffect[data[count]])
  count = count - 1
  self.turntableTimer[#self.turntableTimer + 1] = World.Timer(1, function()
    i = i + 1
    if i == initialRate then
      i = 0
      if initialRate > minRate and count > #surplus then
        initialRate = initialRate - accelerate
        initialRate = initialRate < minRate and minRate or initialRate
      end
      if count <= startSlowDown then
        initialRate = initialRate + slowDown
      end
      if 0 < count then
        self:showTurntableEffect(self.lytRouletteEffect[data[count]])
        count = count - 1
      end
      if count == 0 then
        local j = 0
        self.turntableTimer[#self.turntableTimer + 1] = World.Timer(5, function()
          j = j + 1
          self:showTurntableEffect(self.lytRouletteEffect[data[1]])
          if j < endTipCount then
            return true
          end
          self:initView()
          UI:getWnd("turntableRewardDialog"):onShow(true, Define.TurntableType.DailyGoldCoin, hit)
        end)
        return false
      end
    end
    return true
  end)
end

function WinDailyGoldCoinTurntable:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("dailyGoldCoinTurntable")
    else
      self:initView()
    end
  else
    self:onHide()
  end
end

function WinDailyGoldCoinTurntable:onOpen()
  initSomeData(self)
  self:subscribeEvent()
  self:initView()
end

function initSomeData(self)
  for _, fun in pairs(self._allEvent or {}) do
    fun()
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._allEvent = {}
  self._timer = {}
end

function WinDailyGoldCoinTurntable:onClose()
  initSomeData(self)
  self:initTurntableTimer()
end

return WinDailyGoldCoinTurntable
