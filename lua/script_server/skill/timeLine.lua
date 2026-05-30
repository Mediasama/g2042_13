local SkillBase = Skill.GetType("Base")
local SkillTimeLine = Skill.GetType("TimeLine")
require("script_common.skill.timeLine")
local handleTarget = SkillTimeLine.handleTarget or {}
local behavior = SkillTimeLine.behavior or {}

function handleTarget:None(packet, from)
  if not packet.nextAction or not packet.nextAction.Pos then
    return false
  end
  local yaw = (360 - from:getRotationYaw() + 90) % 360
  local pos = Lib.tov3(Lib.copy(packet.nextAction.Pos.value))
  local new_off_x, new_off_y = pos.x, pos.z
  local arc1 = math.atan(new_off_y, -new_off_x)
  local deg1 = math.deg(arc1)
  local deg2 = yaw - (360 - deg1 + 90) % 360
  local arc2 = math.rad(deg2)
  local len = (new_off_x ^ 2 + new_off_y ^ 2) ^ 0.5
  local offx = len * math.cos(arc2)
  local offy = len * math.sin(arc2)
  pos.x = -offx
  pos.z = offy
  packet.targetDir = from:getPosition() + pos
  return true
end

function handleTarget:Target(packet, from)
  local vals = Lib.copy(packet.nextAction.Pos)
  local targetId = from:data("targetId")
  if not tonumber(targetId) then
    return false
  end
  local target = World.CurWorld:getEntity(targetId)
  if not target then
    return false
  end
  local distance = from:distance(target)
  if distance > vals.range then
    return false
  end
  local d = Lib.tov3(target:getPosition()) - from:getPosition()
  local yaw = math.atan(d.z, d.x)
  from:setRotationYaw(math.deg(yaw) - 90)
  return true
end

function behavior:Pos(packet, from, vals, time)
  local func = assert(handleTarget[self.targetType], self.targetType)
  if not func(self, packet, from) then
    handleTarget.None(self, packet, from)
  end
  local forceDelayTime = vals.forceDelayTime or 0
  vals.time = time
  local forceTime = vals.time - (packet.lastLinePos and packet.lastLinePos.time or 0) - forceDelayTime
  if 0 < forceDelayTime then
    World.Timer(forceDelayTime, function()
      if not from or from.removed then
        return
      end
      from:setForceMove(packet.targetDir, forceTime, self.isSimpleMove)
      from:syncForceMove()
    end)
  elseif from and 0 < forceTime then
    from:setForceMove(packet.targetDir, forceTime, self.isSimpleMove)
    from:syncForceMove()
  end
  packet.lastLinePos = vals
end

function behavior:Buff(packet, from, vals)
  from:addBuff(vals.value, vals.time)
  if vals.crashKeep then
    return
  end
  local timerLineData = from:data("skill").timerLineData
  if not timerLineData.buffList then
    timerLineData.buffList = {}
  end
  table.insert(timerLineData.buffList, {
    buffName = vals.value,
    endKeep = vals.endKeep
  })
end

function handleTarget:NoneRotate(packet, from)
  packet.targetYaw = packet.nextAction and packet.nextAction.Rotate and packet.nextAction.Rotate.yaw or 0
  return true
end

function behavior:Rotate(packet, from, vals, time)
  local func = assert(handleTarget[self.targetType], self.targetType)
  if not func(self, packet, from) then
    handleTarget.NoneRotate(self, packet, from)
  end
  local forceDelayTime = vals.forceDelayTime or 0
  vals.time = time
  local forceTime = vals.time - (packet.lastRotate and packet.lastRotate.time or 0) - forceDelayTime
  if 0 < forceDelayTime then
    World.Time(forceDelayTime, function()
      if not from or from.removed then
        return
      end
      if packet.nextAction and packet.nextAction.Rotate and packet.nextAction.Rotate.absoluteYaw then
        if 0 < forceTime then
          local targetYaw = packet.nextAction.Rotate.absoluteYaw - from:getRotationYaw()
          from:setRotationYaw(targetYaw)
        end
      else
        from:setForceRotateYaw(packet.targetYaw, forceTime)
      end
    end)
  end
  if from then
    if packet.nextAction and packet.nextAction.Rotate and packet.nextAction.Rotate.absoluteYaw then
      if 0 < forceTime then
        local targetYaw = packet.nextAction.Rotate.absoluteYaw - from:getRotationYaw()
        from:setRotationYaw(targetYaw)
      end
    else
      from:setForceRotateYaw(packet.targetYaw, forceTime)
    end
  end
  packet.lastRotate = vals
end

function behavior:Progress(packet, from, vals)
  from:setInteractionID(from.objID)
  from:incrInteractionSpeed(vals.value)
end

function behavior:Skill(packet, from, vals)
  if vals.value then
    local packet = packet or {}
    packet.needPre = true
    local skill = Skill.Cfg(vals.value)
    if vals.value ~= "/useitem" or skill.canCast(skill, packet, from) then
      Skill.Cast(vals.value, packet, from)
    end
  end
end

function SkillTimeLine:removeOldBuff(packet, from)
  local timerLineData = from:data("skill").timerLineData
  for _, list in pairs(timerLineData.buffList or {}) do
    from:removeTypeBuff("fullName", list.buffName)
  end
  timerLineData.buffList = {}
end
