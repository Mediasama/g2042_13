local ManorServer = Lib.class("ManorServer")
local ManorConfig = T(Config, "ManorConfig")
local ManorManager = T(World, "ManorManager")
local DefaultFurnitureConfig = T(Config, "DefaultFurnitureConfig")
local DBHandler = require("dbhandler")
local misc = require("misc")
local seri = require("seri")

function ManorServer:createEntity(cfgName, dis, centerYaw, yaw, extraParams)
  local diffX = -dis * math.sin(math.rad(centerYaw + self.yaw))
  local diffZ = dis * math.cos(math.rad(centerYaw + self.yaw))
  local param = {
    map = self.outMap,
    cfgName = cfgName,
    pos = self.pos + Lib.v3(diffX, extraParams and extraParams.diffY or 0, diffZ),
    ry = self.yaw + yaw,
    owner = self.owner,
    name = extraParams and extraParams.name or ""
  }
  return EntityServer.Create(param)
end

function ManorServer:bindOwner(manorId, userId)
  local from = Game.GetPlayerByUserId(userId)
  print("bbbbbbbbbbbbb", manorId, userId)
  if from and from:isValid() then
    self.owner = from
    for _, entity in pairs(self.entityList) do
      entity:setOwnerUserId(userId)
      entity:setValue("ownerId", from.objID)
    end
    self.owner:setHouseObjMap("homeMap", self.innerMap.id)
    self.owner:setHouseObjMap("outHouse", self.entityList.house.objID)
    self.owner:setHouseObjMap("outSideDoor", self.entityList.outSideDoor.objID)
    from:setManorId(manorId)
  end
end

function ManorServer:ctor(cfg, fromUserId)
  self.outMap = World.CurWorld:getOrCreateStaticMap("map001")
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    self.outMap = World.CurWorld:getOrCreateStaticMap("map_party")
  end
  self.entityList = {}
  self.furnitureList = {}
  self.createTime = os.time()
  self.pos = cfg.pos
  self.yaw = cfg.yaw
  self.fromUserId = fromUserId
  self.furObj2Index = {}
  self:initHouse(fromUserId)
end

function ManorServer:initHouse(userId)
  local from = Game.GetPlayerByUserId(userId)
  print("mmmmmmmmmmmmmmmmmmm", userId, from)
  if from and from:isValid() then
    self.owner = from
    self.manorType = from:getCurManorType()
    self.cfg = ManorConfig:getCfgById(self.manorType)
    self.detail = from:getManorInfo(self.manorType)
    self:initInfo()
    self:initOwnerPos()
  else
    self:loadManorInfo(self.fromUserId)
  end
end

function ManorServer:loadManorInfo(userId)
  local function syncManorData(manorData)
    self.manorType = manorData.curManorType or 0
    
    self.detail = manorData.manorInfo and manorData.manorInfo[self.manorType] or {}
    self.cfg = ManorConfig:getCfgById(self.manorType)
    self:initInfo()
    self:initOwnerPos()
  end
  
  DBHandler:getDataByUserId(userId, Define.dbHandlerDataKey.manorData, function(userId, data)
    if not data then
      Lib.logError("getDataByUserId fail", userId)
      return
    end
    local manorData = seri.deseristring_string(misc.base64_decode(data))
    print("-----manorData------", Lib.v2s(manorData))
    syncManorData(manorData)
  end, function(userId, isEmptyData)
    if isEmptyData then
      syncManorData({})
    end
  end)
end

function ManorServer:dctor()
  self:destroyInnerHouseMap()
  for type, entity in pairs(self.entityList) do
    if entity and entity:isValid() then
      entity:destroy()
    end
  end
  self.entityList = {}
end

function ManorServer:initInfo()
  self.entityList.house = self:createEntity(self.cfg.houseCfg, self.cfg.houseCenterDis, self.cfg.houseCenterYaw, self.cfg.houseYaw, {
    name = self.owner and self.owner.name or ""
  })
  local houseBody = "1.1"
  local bodyMeshMap = {}
  bodyMeshMap[houseBody] = {}
  if self.detail.outBodyMesh then
    for mesh, tga in pairs(self.detail.outBodyMesh[houseBody] or {}) do
      bodyMeshMap[houseBody][mesh] = tga
    end
  end
  self.entityList.house:setBodyMesh(bodyMeshMap)
  self.entityList.praise = self:createEntity("myplugin/manor_likeStand", self.cfg.praiseCenterDis, self.cfg.praiseCenterYaw, self.cfg.praiseYaw)
  self.entityList.praise:setOwnerUserId(self.fromUserId)
  self.entityList.outSideDoor = self:createEntity(self.cfg.doorCfg, self.cfg.doorCenterDis, self.cfg.doorCenterYaw, self.cfg.doorYaw, {
    diffY = self.cfg.doorDiffY
  })
  if self.owner and self.owner:isValid() then
    self.owner:setHouseObjMap("outHouse", self.entityList.house.objID)
    self.owner:setHouseObjMap("outSideDoor", self.entityList.outSideDoor.objID)
  end
  self:createInnerHouseMap()
end

function ManorServer:changeManorType(houseAuth)
  if not self.owner:checkAuth(houseAuth, World.cfg.freeAuthList) then
    Lib.logError("change house error, no auth", houseAuth)
    return
  end
  local strArr = Lib.splitString(houseAuth, "_")
  local manorType = tonumber(strArr[#strArr])
  Lib.logInfo("change manor type", houseAuth, manorType)
  self.owner:setCurManorType(manorType)
  self.detail = self.owner:getManorInfo(manorType)
  self.cfg = ManorConfig:getCfgById(manorType)
  self:dctor()
  self:initInfo()
end

function ManorServer:createInnerHouseMap()
  local mapName = self.entityList.house:cfg().innerHouseMapName
  if not mapName then
    return
  end
  local oldMapId = self.innerMap and self.innerMap.id
  self.innerMap = World.CurWorld:createDynamicMap(mapName)
  print("aaaaaaaaaaaaaaaaa", self.innerMap.id)
  self:createInsideFurniture()
  if self.owner and self.owner:isValid() then
    self.owner:setHouseObjMap("homeMap", self.innerMap.id)
  end
  ManorManager:updateMap2OwnerId(oldMapId, self.innerMap.id, self.fromUserId)
end

function ManorServer:createInsideFurniture()
  if not next(self.detail.furniture or {}) then
    self.detail.furniture = DefaultFurnitureConfig:getDataByStrIds(self.cfg.in_default_fur)
    self:saveManorInfo()
  end
  local furs = Lib.copy(self.detail.furniture)
  for index, cfg in pairs(furs) do
    local furniture = EntityServer.Create({
      map = self.innerMap,
      cfgName = cfg.fullName,
      pos = cfg.pos,
      owner = self.owner
    })
    furniture:setAxis(cfg.axis)
    furniture:setRotation(cfg.yaw, cfg.pitch, cfg.roll)
    self.furnitureList[furniture.objID] = furniture
    self.furObj2Index[furniture.objID] = index
  end
end

function ManorServer:destroyInnerHouseMap()
  if not self.innerMap then
    return
  end
  for _, player in pairs(self.innerMap.players) do
    player:setMapPos(self.entityList.house.map, self:getTranslatePos())
  end
  for _, furniture in pairs(self.furnitureList) do
    if furniture and furniture:isValid() then
      furniture:destroy()
    end
  end
  print("ManorServer:destroyInnerHouseMap  userID[" .. self.fromUserId .. "]'s inner map close")
  self.innerMap:close()
end

function ManorServer:getHouseEditPos()
  local diffX = -self.cfg.editCenterDis * math.sin(math.rad(self.cfg.editCenterYaw + self.yaw))
  local diffZ = self.cfg.editCenterDis * math.cos(math.rad(self.cfg.editCenterYaw + self.yaw))
  return self.pos + Lib.v3(diffX, 0, diffZ)
end

function ManorServer:getTranslatePos()
  return self:getHouseEditPos() + Lib.v3(0, 1, 0)
end

function ManorServer:initOwnerPos()
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    for _, player in pairs(Game.GetAllPlayers()) do
      self:addGuest(player)
    end
  else
    local pos = self:getTranslatePos()
    if self.owner and self.owner:isValid() then
      self.owner:setMapPos(self.outMap, pos, self.yaw, nil, false, {
        yaw = self.yaw + 217
      })
    end
  end
end

function ManorServer:newFur(params)
  if self.owner:getLeftFurNum(params.fullName) <= 0 then
    Lib.logError("fur num not enough", params.fullName)
    return
  end
  local index = #self.detail.furniture + 1
  self.detail.furniture[index] = {
    pos = {
      x = params.pos.x,
      y = params.pos.y,
      z = params.pos.z
    },
    axis = {
      x = params.axis.x,
      y = params.axis.y,
      z = params.axis.z
    },
    yaw = params.yaw,
    pitch = params.pitch,
    roll = params.roll,
    fullName = params.fullName
  }
  local furniture = EntityServer.Create({
    map = self.innerMap,
    pos = params.pos,
    cfgName = params.fullName,
    owner = self.owner
  })
  furniture:setRotation(params.yaw, params.pitch, params.roll)
  furniture:setAxis(params.axis)
  self.furObj2Index[furniture.objID] = index
  self.furnitureList[furniture.objID] = furniture
end

function ManorServer:saveFur(entity, params)
  local index = self.furObj2Index[entity.objID]
  if not index then
    Lib.logError("save fur", index)
    return
  end
  entity:setAxis(params.axis)
  entity:setPosition(params.pos)
  self.detail.furniture[index] = {
    pos = {
      x = params.pos.x,
      y = params.pos.y,
      z = params.pos.z
    },
    axis = {
      x = params.axis.x,
      y = params.axis.y,
      z = params.axis.z
    },
    yaw = params.yaw,
    pitch = params.pitch,
    roll = params.roll,
    fullName = entity:cfg().fullName
  }
  entity:setRotation(params.yaw, params.pitch, params.roll)
end

function ManorServer:removeFur(objID)
  local index = self.furObj2Index[objID]
  if not index then
    Lib.logError("save fur", index)
    return
  end
  self.detail.furniture[index] = nil
  self.furObj2Index[objID] = nil
end

function ManorServer:saveManorInfo()
  if self.owner and self.owner:isValid() then
    local manorType = self.owner:getCurManorType()
    local manorInfo = self.owner:getValue("manorInfo")
    manorInfo[manorType] = self.detail
    self.owner:setValue("manorInfo", manorInfo)
  end
end

function ManorServer:updateBodyMesh(params)
  if not (params.body and params.mesh) or not params.tga then
    Lib.logError("update body mesh, param invalid", Lib.v2s(params))
    return
  end
  if not self.owner:checkAuth(params.tga, World.cfg.freeAuthList) then
    Lib.logError("update body mesh, no auth", params.tga)
    return
  end
  if params.type == "outDecoration" then
    self.entityList.house:updateBodyMesh("1.1", params.mesh, params.tga)
    self.detail.outBodyMesh = self.entityList.house:getBodyMesh()
    self.owner:sendPacket({
      pid = "SyncBodyMesh",
      bodyMesh = self.detail.outBodyMesh
    })
  elseif params.type == "innerDecoration" then
    local mainHouse = World.CurWorld:getEntity(self.owner:getHouseObjId(Define.EntityMapIndex.MainHouse))
    if mainHouse and mainHouse:isValid() then
      mainHouse:updateBodyMesh(params.body, params.mesh, params.tga)
      self.detail.houseBodyMesh = mainHouse:getBodyMesh()
    end
  end
end

function ManorServer:addGuest(entity)
  if self.owner and self.owner:isValid() and self.owner:prop("decorating") > 0 then
    local packet = {
      pid = "ShowTip",
      tipType = 2,
      textKey = "gui_owner_edit_house",
      keepTime = 40
    }
    entity:sendPacket(packet)
    return
  end
  local door = self.entityList.outSideDoor
  if not (door and door:cfg()) or not door:cfg().enterEntityParams then
    return
  end
  local posParmas = door:cfg().enterEntityParams
  entity:setMapPos(self.innerMap, posParmas.pos, posParmas.yaw, nil, false, {
    yaw = posParmas.yaw
  })
  if entity.platformUserId ~= self.fromUserId then
    entity:addBuff("myplugin/region_visit_buff")
    entity:setVisitUserId(self.fromUserId)
  else
    entity:addBuff("myplugin/region_my_house_buff")
  end
  return true
end

function ManorServer:toOutSideHomePosition(entity, noSync)
  local outsideHouseMap = self.entityList.house.map
  if not outsideHouseMap then
    return
  end
  local pos = self:getTranslatePos()
  if not pos then
    return
  end
  local outYaw = self.yaw
  local yaw = 0 <= outYaw and -(143 - outYaw) or 217 + outYaw
  entity:setMapPos(outsideHouseMap, pos, outYaw, nil, nil, {yaw = yaw})
  entity:setVisitUserId(0)
  local buff = entity:getTypeBuff("fullName", "myplugin/region_visit_buff")
  if buff then
    entity:removeBuff(buff)
  end
  local _buff = entity:getTypeBuff("fullName", "myplugin/region_my_house_buff")
  if _buff then
    entity:removeBuff(_buff)
  end
end

function ManorServer:startEdit()
  if self.entityList.house and self.entityList.house:cfg().editBuff then
    self.entityList.house:addBuff(self.entityList.house:cfg().editBuff)
  end
  self:clearGuest()
end

function ManorServer:endEdit()
  if self.entityList.house and self.entityList.house:cfg().editBuff then
    self.entityList.house:removeTypeBuff("fullName", self.entityList.house:cfg().editBuff)
  end
end

function ManorServer:clearGuest()
  for _, player in pairs(self.innerMap.players) do
    if player.platformUserId ~= self.fromUserId then
      self:toOutSideHomePosition(player, true)
    end
  end
end

function ManorServer:getGuestNum()
  local guest = 0
  for _, player in pairs(self.innerMap.players) do
    guest = guest + 1
  end
  return guest
end

return ManorServer
