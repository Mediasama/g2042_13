function Player:modifyMapClientEntityDynamicInfo(mapId, objID, infos)
  if not World.cfg.enableClientEntity or not objID then
    return
  end
  local map_clientEntitys = self:data("clientEntitys")[mapId]
  if not map_clientEntitys then
    return
  end
end

function Player:getMapClientEntityInfo(mapId, objID)
  local map_clientEntitys = self:data("clientEntitys")[mapId]
  if not map_clientEntitys then
    return
  end
  return map_clientEntitys[objID]
end

function Player:touchClientEntity(entity)
  if entity:cfg().shieldTouch then
    return
  end
  local builtinGame = entity:getBuiltinGame()
  if builtinGame then
    builtinGame:touch(entity)
  end
end

function Player:getMapClientEntityInfo(mapId, objID)
  local clientEntities = self:data("clientEntitys")
  local map_clientEntities = clientEntities[mapId]
  return map_clientEntities[objID]
end
