local handles = T(Player, "PackageHandlers")
local StatusManager = T(World, "StatusManager")

function handles:InteractWithEntity(packet)
  local entity = World.CurWorld:getEntity(packet.objID)
  if not entity then
    return
  end
  local cfgKey, cfgIndex, btnType, btnIndex = packet.cfgKey, packet.cfgIndex, packet.btnType, packet.btnIndex
  local cfg = entity:cfg()[cfgKey]
  if cfgIndex then
    cfg = cfg[cfgIndex]
  end
  local btnCfg = cfg[btnType][btnIndex]
  if btnCfg.event and entity[btnCfg.event] and type(entity[btnCfg.event]) == "function" then
    entity[btnCfg.event](entity, self, btnCfg)
    if btnCfg.releaseDesignateStatus then
      StatusManager:tryStartRelease(entity, self, btnCfg.releaseDesignateStatus)
    end
  end
end
