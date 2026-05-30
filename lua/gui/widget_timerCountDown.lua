local widget_base = require("ui.widget.widget_base")
local M = Lib.derive(widget_base)

function M:init(name, startTs, timeLength, formatType, formatColor)
  widget_base.init(self, "TimerCountDown.json")
  self._allEvent = {}
  self.name = name
  self.startTs = startTs
  self.timeLength = timeLength
  self.formatType = formatType
  self.formatColor = formatColor
  self:initUI()
  self:initEvent()
end

local function formatTime(self, time)
  if self.formatType == "second" or self.formatType == "second_without_unit" then
    self:formatSecondTime(time)
  else
    self:formatTime(time)
  end
end

local function formatColor(self, left)
  local color = self.formatColor
  if not color or not next(color) then
    return
  end
  local leftRate = 1 - left / self.timeLength
  local index
  for i, v in ipairs(color.rate) do
    if v <= leftRate then
      index = i
      break
    end
  end
  local rgba = index and color.rgba[index]
  if rgba then
    self:setTextColor({
      rgba[1] / 255,
      rgba[2] / 255,
      rgba[3] / 255,
      rgba[4] / 255
    })
  end
end

function M:initUI()
  self.txtTime = self:child("TimerCountDown-TimerText")
  local showTime = self.startTs + self.timeLength - os.time()
  if not showTime or showTime < 0 then
    showTime = 0
  end
  formatTime(self, showTime)
  formatColor(self, self.timeLength)
  self.updateTimer = World.Timer(20, function()
    local left = self.timeLength + self.startTs - os.time()
    formatColor(self, left)
    if left < 0 then
      left = 0
      Lib.emitEvent(Event.EVENT_TIMER_COUNT_DOWN_FINISH, self.name)
      return false
    end
    formatTime(self, left)
    return true
  end)
end

function M:initEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_TIMER_COUNT_DOWN_INFO, function(name, startTs, timeLength)
    if self.name ~= name then
      return
    end
    if startTs then
      self.startTs = startTs
    end
    if timeLength then
      self.timeLength = timeLength
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_STOP_COUNT_DOWN_TIMER, function(name, startTs)
    self:destroy()
  end)
end

function M:formatSecondTime(left)
  left = math.floor(left)
  if self.formatType == "second" then
    left = left .. "s"
  end
  self.txtTime:SetText(left)
end

function M:formatTime(left)
  self.txtTime:SetText(Lib.getFormatTime(left))
end

function M:setTextColor(color)
  self.txtTime:SetTextColor(color)
end

function M:setTextFontSize(size)
  self.txtTime:SetFontSize(size)
end

function M:setTextBoader(boaderColor)
  self.txtTime:SetTextBoader(boaderColor)
end

function M:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.updateTimer()
  self.updateTimer = nil
end

return M
