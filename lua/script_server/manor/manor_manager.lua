local ManorManagerConfig = T(Config, "ManorManagerConfig")
local ManorManager = T(World, "ManorManager")
local ManorData = {}
local map2OwnerId = {}
local ManorServer = require("script_server.manor.manor_server")

function ManorManager:init()
  local configs = ManorManagerConfig:getAllCfgs()
  for _, v in pairs(configs) do
    ManorData[v.id] = {ownerId = 0}
  end
end

function ManorManager:getAllManorData()
  return ManorData
end

function ManorManager:getAvailableManorId()
  for id, data in pairs(ManorData) do
    if data.ownerId == 0 then
      return id
    end
  end
  return nil
end

function ManorManager:newManor(fromUserId)
  for id, data in pairs(ManorData) do
    if data.ownerId == fromUserId and data.manor.innerMap then
      data.manor:bindOwner(id, fromUserId)
      return data.manor
    end
  end
  local manorId = ManorManager:getAvailableManorId()
  if not manorId then
    return false
  end
  local cfg = ManorManagerConfig:getCfgById(manorId)
  ManorData[manorId] = {
    manor = ManorServer.new(cfg, fromUserId),
    ownerId = fromUserId
  }
  local from = Game.GetPlayerByUserId(fromUserId)
  if from and from:isValid() then
    from:setManorId(manorId)
  end
  return ManorData[manorId].manor
end

function ManorManager:removeManor(userId)
  local manorId
  for id, data in pairs(ManorData) do
    if data.ownerId == userId then
      manorId = id
      break
    end
  end
  if not manorId then
    Lib.logError("not find manor, can't remove userId", userId)
    return
  end
  local manor = ManorData[manorId].manor
  if manor.innerMap then
    map2OwnerId[manor.innerMap.id] = nil
  end
  manor:dctor()
  ManorData[manorId].manor = nil
  ManorData[manorId].ownerId = 0
end

function ManorManager:getManorById(id)
  if not ManorData[id] or not ManorData[id].manor then
    Lib.logDebug("ManorManager:getManorById , can not find id =", id)
    return nil
  end
  return ManorData[id].manor
end

function ManorManager:updateMap2OwnerId(oldMapId, newMapId, ownerId)
  if oldMapId then
    map2OwnerId[oldMapId] = nil
  end
  map2OwnerId[newMapId] = ownerId
end

function ManorManager:getOwnerIdByMap(mapId)
  if not map2OwnerId[mapId] then
    Lib.logError("not find map return", mapId, Lib.v2s(map2OwnerId))
    return nil
  end
  return map2OwnerId[mapId]
end
