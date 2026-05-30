local SkillBase = Skill.GetType("Base")
local SkillMissile = Skill.GetType("Missile")
SkillMissile.targetType = "Any"
local handleTarget = SkillMissile.handleTarget or {}

function handleTarget:Viewer(packet, from)
  local yaw = math.rad(Blockman.instance:getViewerYaw())
  local pitch = math.rad(Blockman.instance:getViewerPitch())
  local pos = self:getStartPos(from)
  pos.x = pos.x - math.sin(yaw) * math.cos(pitch)
  pos.y = pos.y - math.sin(pitch)
  pos.z = pos.z + math.cos(yaw) * math.cos(pitch)
  packet.targetPos = pos
  return true
end
