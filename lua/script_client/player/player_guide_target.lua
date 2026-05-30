local setting = require("common.setting")
local getGuideTargetGather, setGuideTargetGatherUniqueKeyData, getGuideTargetGatherLatestUniqueKeyData, getGuideTargetGatherIndexByKey, calculatePathToGuideTarget, tryShowLatestUniqueKeyData

function getGuideTargetGather()
  return Me:getValue("guideTargetGather")
end

function setGuideTargetGatherUniqueKeyData(uniqueKey, uniqueKeyData, isRemove)
  local gatherData = getGuideTargetGather()
  local index = getGuideTargetGatherIndexByKey(uniqueKey)
  if isRemove then
    if index then
      local oldGatherDataTabSize = #gatherData
      local removeValue = table.remove(gatherData, index)
      if index == oldGatherDataTabSize then
        Me:setGuideTarget(nil, removeValue.data.image, removeValue.data.speed)
      end
    end
  else
    if index then
      table.remove(gatherData, index)
    end
    table.insert(gatherData, {uniqueKey = uniqueKey, data = uniqueKeyData})
  end
  if gatherData and gatherData[#gatherData] and gatherData[#gatherData].data then
    local data = gatherData[#gatherData].data
    data.path = calculatePathToGuideTarget(data.target_map, data.target_position)
  end
  Me:setValue("guideTargetGather", gatherData, true)
  tryShowLatestUniqueKeyData()
end

function tryShowLatestUniqueKeyData(hide)
  local latestUniqueKeyData = getGuideTargetGatherLatestUniqueKeyData()
  local packet = {target_arrow = nil, target_arrow_pos = nil}
  if not latestUniqueKeyData or not next(latestUniqueKeyData) then
  elseif not hide then
    local data = latestUniqueKeyData.data
    local path = data.path and data.path[1] and data.path[1]
    Me:setGuideTarget(path.toPos or nil, data.image, data.speed)
    packet.target_arrow = data.target_show_arrow
    packet.target_arrow_pos = path.toPos
  else
    local data = latestUniqueKeyData.data
    Me:setGuideTarget(nil, data.image, data.speed)
  end
  Me:optNavigationEntity(packet)
end

function getGuideTargetGatherLatestUniqueKeyData()
  local data = getGuideTargetGather()
  return data[#data]
end

function getGuideTargetGatherIndexByKey(key)
  local data = getGuideTargetGather()
  local index
  for i = #data, 1, -1 do
    if data[i] and data[i].uniqueKey == key then
      index = i
      break
    end
  end
  return index
end

function calculatePathToGuideTarget(target_map, target_position)
  local path = {}
  local cur_map = Me.map.name
  local cur_map_id = Me.map.id
  if cur_map == target_map then
  elseif target_map == "self_house" then
    if cur_map_id == Me:getHouseObjId("homeMap") then
    elseif cur_map == "map001" then
      path = {
        [1] = {
          toMap = "self_house",
          toPos = Me:getCacheOutHousePosition()
        }
      }
    else
      local cur_map_path_cfg = setting:fetch("map_path", "myplugin/map_path_start_" .. cur_map)
      if not (cur_map_path_cfg and cur_map_path_cfg.map001) or not cur_map_path_cfg.map001[1] then
        return
      end
      path = {
        [1] = {
          toMap = "map001",
          toPos = cur_map_path_cfg.map001[1]
        },
        [2] = {
          toMap = "self_house",
          toPos = Me:getCacheOutHousePosition()
        }
      }
    end
  else
    local cur_map_path_cfg = setting:fetch("map_path", "myplugin/map_path_start_" .. cur_map)
    if not cur_map_path_cfg then
      return
    end
    if not cur_map_path_cfg[target_map] then
      if not cur_map_path_cfg.map001 or not cur_map_path_cfg.map001[1] then
        return
      end
      local map001_path_cfg = setting:fetch("map_path", "myplugin/map_path_start_map001")
      if not map001_path_cfg[target_map] or not map001_path_cfg[target_map][1] then
        return
      end
      path = {
        [1] = {
          toMap = "map001",
          toPos = cur_map_path_cfg.map001[1]
        },
        [2] = {
          toMap = target_map,
          toPos = map001_path_cfg[target_map][1]
        }
      }
    elseif cur_map_path_cfg[target_map][1] then
      path = {
        [1] = {
          toMap = target_map,
          toPos = cur_map_path_cfg[target_map][1]
        }
      }
    end
  end
  if target_position then
    table.insert(path, {toMap = target_map, toPos = target_position})
  end
  return path
end

function Player:setGuideTargetNew(uniqueKey, target_map, target_position, image, speed, target_show_arrow)
  assert(uniqueKey, "must have unique Key")
  if (not target_position or not next(target_position)) and not target_map then
    setGuideTargetGatherUniqueKeyData(uniqueKey, nil, true)
    return
  end
  target_map = target_map or Me.map.name
  local path = calculatePathToGuideTarget(target_map, target_position)
  if not path or not next(path) then
    Lib.logError("not way from " .. Me.map.name .. " to target_map:", Lib.v2s(target_map))
    return
  end
  setGuideTargetGatherUniqueKeyData(uniqueKey, {
    image = image or "plugin/myplugin/image/guide_arrow.png",
    speed = speed or 0,
    path = path,
    target_map = target_map,
    target_position = target_position,
    target_show_arrow = target_show_arrow
  })
end

Lib.subscribeEvent(Event.EVENT_CHANGE_MAP, function(packet)
  local map_name = packet.name
  local map_id = packet.id
  local guideTargetLatest = getGuideTargetGatherLatestUniqueKeyData() or {}
  local latestUniqueKeyData = guideTargetLatest.data
  local latestUniqueKey = guideTargetLatest.uniqueKey
  if not (latestUniqueKey and latestUniqueKeyData) or not latestUniqueKeyData.path then
    return
  end
  local cur_path = latestUniqueKeyData.path[1]
  if not cur_path then
    Lib.logError("no way to go !! cur_map_name:", map_name, Lib.v2s(getGuideTargetGather()))
    return
  end
  if cur_path.toMap == map_name or cur_path.toMap == "self_house" and map_id == Me:getHouseObjId("homeMap") then
    table.remove(latestUniqueKeyData.path, 1)
    setGuideTargetGatherUniqueKeyData(latestUniqueKey, latestUniqueKeyData)
  else
    print("---------------- recalculate path to ", latestUniqueKeyData.target_map, "Me.map.name:", Me.map.name)
    Me:setGuideTargetNew(latestUniqueKey, latestUniqueKeyData.target_map, latestUniqueKeyData.target_position, latestUniqueKeyData.image, latestUniqueKeyData.speed, latestUniqueKeyData.target_show_arrow)
  end
end)
Lib.subscribeEvent(Event.EVENT_ENTITY_HIDE_ACTOR, function(objID, isHide)
  if objID ~= Me.objID then
    return
  end
  tryShowLatestUniqueKeyData(isHide)
end)

function Player:optNavigationEntity(packet)
  local data = Me:data("main").navigationEntity
  if data and data.objID and data.mapId then
    Me:removeMapClientEntitys({
      mapId = data.mapId,
      objIDs = {
        [1] = data.objID
      },
      removeValue = true
    })
  end
  data = {objID = nil, mapId = nil}
  if packet.target_arrow and packet.target_arrow_pos then
    local entityInfo = {
      pos = packet.target_arrow_pos,
      curHp = 9999999,
      cfgName = "myplugin/navigation_entity",
      buffList = {
        packet.target_arrow
      }
    }
    Me:createMapClientEntity(Me.map, entityInfo)
    local entity = entityInfo.entity
    data.objID = entity.objID
    data.mapId = entity.map.id
  end
  Me:data("main").navigationEntity = data
end
