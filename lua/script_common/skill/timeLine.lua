local SkillBase = Skill.GetType("Base")
local SkillTimeLine = Skill.GetType("TimeLine")
SkillTimeLine.targetType = "None"
local handleTarget = L("handleTarget", {})
local behavior = {}
SkillTimeLine.behavior = behavior
SkillTimeLine.handleTarget = handleTarget

local function getTimerLine(self)
  local timerLine = self.timerLine or {}
  return timerLine
end

local function getPresetsDuration(self)
  local timerLine = getTimerLine(self)
  local len = #timerLine
  return timerLine[len] and timerLine[len].time or 0
end

function SkillTimeLine:nextAction(time)
  local timerLine = getTimerLine(self)
  for _, line in ipairs(timerLine or {}) do
    if time <= line.time then
      return line
    end
  end
end

local function getNextDisposeInterval(self, time)
  local timerLine = getTimerLine(self)
  for _, line in ipairs(timerLine) do
    if time < line.time then
      return line.time - time
    end
  end
  return 0
end

local function dispose(self, packet, from)
  local timerLineData = from:data("skill").timerLineData
  if not timerLineData.timer then
    return false
  end
  local nextAction = self:nextAction(timerLineData.time)
  if nextAction then
    for funcName, v in pairs(nextAction) do
      if funcName ~= "time" then
        local func = assert(behavior[funcName], funcName)
        func(self, packet, from, v, nextAction.time)
      end
    end
  end
  local bEnd = false
  local time = getPresetsDuration(self)
  local interval = getNextDisposeInterval(self, timerLineData.time)
  if time <= timerLineData.time then
    if self.repeatTimes then
      timerLineData.repeatTimes = timerLineData.repeatTimes + 1
      if self.repeatTimes > 0 and timerLineData.repeatTimes >= self.repeatTimes then
        bEnd = true
      else
        packet.nextAction = self:nextAction(0)
        timerLineData.time = 0
        interval = getNextDisposeInterval(self, timerLineData.time)
      end
    else
      bEnd = true
    end
  elseif interval <= 0 then
    bEnd = true
  end
  if bEnd or self.curHp and 0 >= self.curHp then
    timerLineData.timer = nil
    timerLineData.time = 0
    timerLineData.repeatTimes = 0
    self:endRun(packet, from)
    return false
  end
  timerLineData.time = timerLineData.time + timerLineData.timer(interval)
  return true
end

function behavior:Pos(packet, from, vals)
  local timerLineData = from:data("skill").timerLineData
  if not packet.nextAction or packet.nextAction.Pos then
    packet.nextAction = self:nextAction(timerLineData.time)
    return
  end
  local func = assert(handleTarget[vals.targetType or self.targetType], vals.targetType or self.targetType)
  func(self, packet, from)
end

function behavior:Rotate(packet, from, vals)
end

function behavior:Skill(packet, from, vals)
end

function behavior:None(packet, from, vals)
end

function behavior:Action(packet, from, vals)
end

function behavior:Buff(packet, from, vals)
end

function behavior:IconChanged(packet, from, vals)
end

function behavior:Function(packet, from, vals)
  for _, v in pairs(vals or {}) do
    local func = from[v.value]
    if func then
      func(from, packet, v)
    end
  end
end

function behavior:Progress(packet, from, vals)
end

function behavior:LockBodyRotation(packet, from, vals)
end

function SkillTimeLine:run(packet, from)
  local timerLineData = from:data("skill").timerLineData or {}
  local nextAction = self:nextAction(timerLineData.time or 0)
  if nextAction then
    packet.nextAction = nextAction
  end
  from:data("skill").timerLineData = timerLineData
  timerLineData.time = 1
  timerLineData.repeatTimes = 0
  timerLineData.timer = from:timer(1, dispose, self, packet, from)
end

function SkillTimeLine:endRun(packet, from)
  if from and from:isValid() then
    local func = from[self.endCallBack]
    if func then
      func(from, packet)
    end
    from:timeLineSkillEndRun()
  end
end

function SkillTimeLine:removeOldBuff(packet, from)
end

function SkillTimeLine:canCast(packet, from)
  if not SkillBase.canCast(self, packet, from) then
    return false
  end
  if self.isCancel then
    return true
  end
  local timerLineData = from:data("skill").timerLineData
  if timerLineData and timerLineData.timer then
    return false
  end
  if not self.timerLine or not next(self.timerLine) then
    return false
  end
  local func = from[self.checkCanCast]
  if func then
    func(from, packet)
  end
  return true
end

function SkillTimeLine:cancel(packet, from)
  local timerLineData = from:data("skill").timerLineData
  if timerLineData and timerLineData.timer then
    timerLineData.timer()
    timerLineData.timer = nil
    timerLineData.time = 0
    timerLineData.repeatTimes = 0
    self:removeOldBuff(packet, from)
  end
end

function SkillTimeLine:cast(packet, from)
  if self.isCancel then
    self:cancel(packet, from)
  end
  self:run(packet, from)
  SkillBase.cast(self, packet, from)
end
