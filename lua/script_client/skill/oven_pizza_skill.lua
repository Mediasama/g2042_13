local SkillBase = Skill.GetType("Base")
local OvenPizzaSkill = Skill.GetType("OvenPizzaSkill")

function OvenPizzaSkill:canCast(packet, from)
  if not from then
    return false
  end
  if not from:getEatOvenPizzaStatus() then
    Me:showCentreTip({
      tip = "gui_pizza_can_not_eat",
      duration = 2
    })
    return false
  end
  if self.target ~= "self" and not packet.targetID then
    return false
  end
  if not SkillBase.canCast(self, packet, from) then
    return false
  end
  return true
end
