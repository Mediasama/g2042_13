Entity.EditProp = {}
local ManorConfig = T(Config, "ManorConfig")
local FurShopConfig = T(Config, "FurShopConfig")
local TempObj = T(World, "TempObj")
local setting = require("common.setting")

function Entity.EditProp:save()
  local params = {
    axis = self.axis or Lib.v3(0, 1, 0),
    yaw = self:getRotationYaw(),
    pitch = self:getRotationPitch(),
    roll = self:getRotationRoll(),
    pos = self:getPosition()
  }
  Me:sendPacket({
    pid = "EditObjectAction",
    objID = self.objID,
    action = "save",
    params = params
  })
  Lib.emitEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI)
end

function Entity.EditProp:add()
  local params = {
    axis = self.axis or Lib.v3(0, 1, 0),
    yaw = self:getRotationYaw(),
    pitch = self:getRotationPitch(),
    roll = self:getRotationRoll(),
    pos = self:getPosition(),
    fullName = self:cfg().fullName
  }
  Me:sendPacket({
    pid = "EditObjectAction",
    objID = Me.objID,
    action = "add",
    params = params
  })
  Lib.emitEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI)
end

function Entity.EditProp:setAxis(yaw)
  local vec = Lib.v3(0, 1, 0)
  local initYaw = 0
  if yaw then
    yaw = (360 + yaw % 360) % 360
    if yaw < 22.5 then
      vec = Lib.v3(0, 0, -1)
      initYaw = -180
    elseif 22.5 <= yaw and yaw < 67.5 then
      vec = Lib.v3(-1, 0, -1)
      initYaw = -135
    elseif 67.5 <= yaw and yaw < 112.5 then
      vec = Lib.v3(-1, 0, 0)
      initYaw = -90
    elseif 112.5 <= yaw and yaw < 157.5 then
      vec = Lib.v3(-1, 0, 1)
      initYaw = -45
    elseif 157.5 <= yaw and yaw < 202.5 then
      vec = Lib.v3(0, 0, 1)
      initYaw = 0
    elseif 202.5 <= yaw and yaw < 247.5 then
      vec = Lib.v3(1, 0, 1)
      initYaw = 45
    elseif 247.5 <= yaw and yaw < 292.5 then
      vec = Lib.v3(1, 0, 0)
      initYaw = 90
    elseif 292.5 <= yaw and yaw < 337.5 then
      vec = Lib.v3(1, 0, -1)
      initYaw = 135
    else
      vec = Lib.v3(1, 0, 0)
    end
  end
  local targetYaw = 0
  if yaw then
    local xDir = Vector3.new(0, 0, 1)
    local cross = xDir:cross(vec)
    local angle = Vector3.angle(vec, xDir) * 180 / math.pi
    if 0 < cross.y then
      targetYaw = -angle
    else
      targetYaw = angle
    end
    self:setRotationPitch(90)
  else
    self:setRotationPitch(0)
  end
  self:setRotationYaw(targetYaw)
  self:setBodyYaw(targetYaw)
end

function Entity.EditProp:leftRotation()
  local targetYaw = self:getRotationYaw() - self:cfg().rotationYawModlus
  self:setRotationYaw(targetYaw)
  self:setBodyYaw(targetYaw)
end

function Entity.EditProp:rightRotation()
  local targetYaw = self:getRotationYaw() + self:cfg().rotationYawModlus
  self:setRotationYaw(targetYaw)
  self:setBodyYaw(targetYaw)
end

function Entity.EditProp:recycle()
  if not self.isClientEntity then
    Me:sendPacket({
      pid = "EditObjectAction",
      objID = self.objID,
      action = "recycle"
    })
  end
  Lib.emitEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI)
end

function Entity.EditProp:resetBody()
  if not self:isValid() then
    return
  end
  local actorName = self:cfg().actorName
  local defaultSkin = ActorManager:Instance():getActorDefaultBodyPart(actorName)
  self:applySkin(defaultSkin)
end

function Entity.EditProp:hideFloor(floor)
  local actorName = self:cfg().actorName
  local defaultSkin = ActorManager:Instance():getActorDefaultBodyPart(actorName)
  local newSkin = Lib.copy(defaultSkin)
  if floor == "a" then
    newSkin.floor_a_roof = ""
    for mesh, slave in pairs(defaultSkin) do
      local ret = string.find(mesh, "floor_b")
      if ret and 0 < ret then
        newSkin[mesh] = ""
      end
    end
  else
    newSkin.floor_b_roof = ""
    newSkin.floor_a_roof = ""
  end
  self.floor = floor
  self:applySkin(newSkin)
end

function Player:previewHouseChange(houseAuth, manorType)
  if not manorType then
    local strArr = Lib.splitString(houseAuth, "_")
    manorType = tonumber(strArr[#strArr])
  end
  local cfgName = ManorConfig:getCfgById(manorType).houseCfg
  local cfg = setting:fetch("entity", cfgName)
  local entity = World.CurWorld:getEntity(Me:getHouseObjId("outHouse"))
  if not entity or not entity:isValid() then
    Lib.logError("decorate house error: not find house", "outHouse", Me:getHouseObjId("outHouse"))
    return false
  end
  entity:changeActor(cfg.actorName)
  entity:applySkin(cfg.skin)
end

function Player:modifyBodyMesh(scene, body, mesh, tga)
  local params = {
    type = scene,
    body = body,
    mesh = mesh,
    tga = tga
  }
  Me:sendPacket({
    pid = "EditObjectAction",
    action = "bodyMesh",
    objID = self.objID,
    params = params
  })
end

function Player:changeHouse(houseAuth)
  Me:sendPacket({
    pid = "EditObjectAction",
    action = "changeHouse",
    objID = self.objID,
    params = {auth = houseAuth}
  })
end

function Player:resetOutUI()
  local manorId = Me:getManorId()
  local ManorManagerConfig = T(Config, "ManorManagerConfig")
  local cfg = ManorManagerConfig:getCfgById(manorId)
  Me:resetCamera(nil, nil, nil, nil, World.cfg.buildParams.outCameraSmooth)
  UI:closeWnd("decorationHouse")
  local Recorder = T(Lib, "Recorder")
  if not Recorder.hideUi then
    local win = UI:getWnd("gameMain")
    if win then
      win:root():SetVisible(true)
    end
    local win = UI:getWnd("actionControl")
    if win then
      win:root():SetVisible(true)
    end
  end
  Me:sendPacket({
    pid = "SwitchEditMode",
    edit = false
  })
end

function Player:changeTexture(scene, class, bodyPart, authKey)
  if scene == "innerDecoration" then
    local entity = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
    if not entity then
      return
    end
    entity:changeMeshTexture(bodyPart, class, authKey)
  elseif scene == "outDecoration" then
    local outHouse = Me:getOutEditHouse()
    if outHouse and outHouse:isValid() then
      outHouse:changeMeshTexture("1.1", class, authKey)
    else
      Lib.logError("changeTexture:, outHouse not find")
    end
  elseif scene == "outHouse" then
    Me:previewHouseChange(authKey)
  end
end

function Entity:canPutHouse()
  local collisionList = self:getCollisionList()
  for _, objID in pairs(collisionList or {}) do
    local entity = World.CurWorld:getEntity(objID)
    if entity and entity:isValid() then
      if objID == Me:getHouseObjId(Define.EntityMapIndex.Top) or entity:cfg().entityType == Define.EntityType.Furniture then
        return false
      end
      if objID == Me:getHouseObjId(Define.EntityMapIndex.MainHouse) then
        return false
      end
    end
  end
  return true
end

function Entity:getColliderOffset()
  if not self:cfg().collider or not self:cfg().collider.offset then
    return 0
  end
  if not (self:cfg().collider.child and self:cfg().collider.child[1]) or not self:cfg().collider.child[1].offset then
    return self:cfg().collider.offset.y
  end
  return self:cfg().collider.offset.y + self:cfg().collider.child[1].offset.y
end

function Entity:getColliderPos()
  if not self:cfg().collider or not self:cfg().collider.offset then
    return self:getPosition()
  end
  if not (self:cfg().collider.child and self:cfg().collider.child[1]) or not self:cfg().collider.child[1].offset then
    return self:getPosition() + self:cfg().collider.offset
  end
  return self:getPosition() + self:cfg().collider.offset + self:cfg().collider.child[1].offset
end

function Entity:getFloorMax()
  local defaultSkin = ActorManager:Instance():getActorDefaultBodyPart(self:cfg().actorName)
  if defaultSkin.floor_b_01 then
    return 2
  end
  return 1
end

function Player:getGroundY()
  local house = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
  local mapCfg = Me.map.cfg
  local groundY = house:getPosition().y
  if house.floor == "b" and mapCfg.floor1Height then
    groundY = groundY + mapCfg.floor1Height
  end
  return groundY
end

function Player:getPosInHouseGroundY(posY)
  local house = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
  local mapCfg = Me.map.cfg
  local groundY = house:getPosition().y
  local floor2GroundY
  if mapCfg.floor2Height then
    floor2GroundY = groundY + mapCfg.floor1Height
  end
  if not floor2GroundY then
    return groundY
  elseif posY > floor2GroundY then
    return floor2GroundY
  else
    return groundY
  end
end

function Player:getTopY()
  local house = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
  local mapCfg = Me.map.cfg
  local topY = house:getPosition().y + mapCfg.floor1Height
  if house.floor == "b" and mapCfg.floor2Height then
    topY = topY + mapCfg.floor2Height
  end
  return topY
end

function Player:getOutEditHouse()
  if not TempObj[Me.map.id] then
    TempObj[Me.map.id] = {}
  end
  local objMap = TempObj[Me.map.id]
  return World.CurWorld:getEntity(objMap.outHouseObjID)
end

function Player:createOutHouseDecor()
  local manorType = Me:getCurManorType()
  local cfg = ManorConfig:getCfgById(manorType)
  local manorPos = self.map.cfg.outDecorBasePos
  if not manorPos then
    local mainHouse = World.CurWorld:getEntity(Me:getHouseObjId(Define.EntityMapIndex.MainHouse))
    manorPos = mainHouse:getPosition() + Lib.v3(0, 150, 0)
  end
  if not TempObj[Me.map.id] then
    TempObj[Me.map.id] = {}
  end
  local objMap = TempObj[Me.map.id]
  local outHouse = World.CurWorld:getEntity(objMap.outHouseObjID)
  if not outHouse or not outHouse:isValid() then
    local diffX = -cfg.houseCenterDis * math.sin(math.rad(cfg.houseCenterYaw))
    local diffZ = cfg.houseCenterDis * math.cos(math.rad(cfg.houseCenterYaw))
    local houseInfo = {
      cfgName = cfg.houseCfg,
      pos = manorPos + Lib.v3(diffX, 0, diffZ),
      ry = cfg.houseYaw,
      curHp = 999
    }
    Me:createMapClientEntity(Me.map, houseInfo)
    objMap.outHouseObjID = houseInfo.entity.objID
    outHouse = houseInfo.entity
  end
  Me:sendPacket({pid = "GetOutMesh"}, function(value)
    for body, info in pairs(value) do
      for mesh, tga in pairs(info) do
        outHouse:changeMeshTexture(body, mesh, tga)
        Me.outBodyMesh = value
      end
    end
  end)
  self.outDecorationPos = manorPos + Lib.v3((cfg.decorationMinX + cfg.decorationMaxX) / 2, 0, (cfg.decorationMinZ + cfg.decorationMaxZ) / 2)
  local praise = World.CurWorld:getEntity(objMap.praiseObjID)
  if not praise or not praise:isValid() then
    local diffX = -cfg.praiseCenterDis * math.sin(math.rad(cfg.praiseCenterYaw))
    local diffZ = cfg.praiseCenterDis * math.cos(math.rad(cfg.praiseCenterYaw))
    local praiseInfo = {
      cfgName = "myplugin/manor_likeStand",
      pos = manorPos + Lib.v3(diffX, 0, diffZ),
      ry = cfg.praiseYaw,
      curHp = 999
    }
    Me:createMapClientEntity(Me.map, praiseInfo)
    objMap.praiseObjID = praiseInfo.entity.objID
  end
  local grass = World.CurWorld:getEntity(objMap.grassObjID)
  if not grass or not grass:isValid() then
    local grassInfo = {
      cfgName = "myplugin/manor_ground",
      pos = manorPos,
      curHp = 999
    }
    Me:createMapClientEntity(Me.map, grassInfo)
    objMap.grassObjID = grassInfo.entity.objID
  end
end

function Player:createTempObject()
  local effectInitPos = World.cfg.buildParams.effectInitPos
  Blockman.instance:playEffectByPos("g2042_mapping_green.effect", effectInitPos, 0, -1)
  Blockman.instance:playEffectByPos("g2042_mapping_red.effect", effectInitPos, 0, -1)
  Blockman.instance:playEffectByPos("g2042_greenline.effect", effectInitPos, 0, -1)
  if not TempObj[Me.map.id] then
    TempObj[Me.map.id] = {}
  end
  local objMap = TempObj[Me.map.id]
  local collisionEntity = World.CurWorld:getEntity(objMap.collisionObjID)
  if collisionEntity and collisionEntity:isValid() then
    print("collisionEntity re init")
    collisionEntity:setPosition(World.cfg.buildParams.effectInitPos)
  else
    local entityInfo = {
      cfgName = "myplugin/base_detect_spot",
      pos = World.cfg.buildParams.effectInitPos,
      curHp = 999
    }
    Me:createMapClientEntity(Me.map, entityInfo)
    collisionEntity = entityInfo.entity
    collisionEntity.isCanMouseHit = false
    objMap.collisionObjID = collisionEntity.objID
  end
end

function Player:filterShowWhenHave(scene, class)
  local orgList = FurShopConfig:getShopList(scene, class)
  local cfg, reward
  local leftNum = 0
  local list = {}
  for _, id in pairs(orgList) do
    cfg = FurShopConfig:getCfgById(id)
    local manorType = Me:getCurManorType()
    local canShow = true
    for _, ignoreType in pairs(cfg.ignoreHouseList) do
      if tonumber(ignoreType) == manorType then
        canShow = false
        break
      end
    end
    if canShow then
      reward = cfg.rewardParams.reward[1]
      local showWhenHave = cfg.showWhenHave
      local ignore = false
      local auth = 1
      if reward.type == "Privilege" then
        if not Me:checkAuth(reward.name, World.cfg.freeAuthList) then
          if scene ~= "outHouse" and cfg.price and not Me:getIsFinishGuideStep(22016) then
            ignore = cfg.price.gDiamonds and 0 < cfg.price.gDiamonds or cfg.price.gold and cfg.price.gold > World.cfg.buildParams.ignoreTgaGoldLimit
          end
          auth = 0
          ignore = showWhenHave or ignore and true
        end
      elseif reward.type == "Event" and reward.event == "ADD_NEW_FUR" then
        leftNum = self:getLeftFurNum(cfg.rewardParams.reward[1].subKey)
        if leftNum <= 0 then
          ignore = showWhenHave and true
        end
      end
      if not ignore then
        table.insert(list, {
          id = id,
          auth = auth,
          order = cfg.order,
          num = leftNum
        })
      end
    end
  end
  table.sort(list, function(a, b)
    if a.num > b.num then
      return true
    elseif a.num < b.num then
      return false
    elseif a.auth > b.auth then
      return true
    elseif a.auth < b.auth then
      return false
    end
    return a.order < b.order
  end)
  local ret = {}
  for _, info in pairs(list) do
    table.insert(ret, info.id)
  end
  return ret
end

function Player:createClientManorEntity()
  local manorId = Me:getManorId()
  local manorType = Me:getCurManorType()
  print("create manor decoration entity", manorId, manorType, Lib.getCallTag())
  if manorId <= 0 or manorType <= 0 then
    return
  end
  if Me.decorationObjID and 0 < Me.decorationObjID then
    Me:removeMapClientEntity(Me.map, Me.decorationObjID, true)
  end
  local ManorConfig = T(Config, "ManorConfig")
  local houseCfg = ManorConfig:getCfgById(manorType)
  local ManorManagerConfig = T(Config, "ManorManagerConfig")
  local manorCfg = ManorManagerConfig:getCfgById(manorId)
  local diffX = -houseCfg.upgradeCenterDis * math.sin(math.rad(houseCfg.upgradeCenterYaw + manorCfg.yaw))
  local diffZ = houseCfg.upgradeCenterDis * math.cos(math.rad(houseCfg.upgradeCenterYaw + manorCfg.yaw))
  local entityInfo = {
    cfgName = "myplugin/manor_decoration",
    pos = manorCfg.pos + Lib.v3(diffX, 0, diffZ),
    ry = manorCfg.yaw + houseCfg.upgradeYaw,
    curHp = 999
  }
  Me:createMapClientEntity(Me.map, entityInfo)
  Me.decorationObjID = entityInfo.objID
end

function Player:filterClick(widgetName)
  local jsonInfo = setting:fetch("ui_config", "myplugin/decoration") or {}
  if not (jsonInfo and jsonInfo.filterClick) or not jsonInfo.filterClick[widgetName] then
    Lib.logDebug("filter guide button", widgetName)
    return true
  end
  for _, con in ipairs(jsonInfo.filterClick[widgetName].conditions or {}) do
    if Lib.canMeetTheCondition(Me, nil, con) then
      return true
    end
  end
  Me:showCentreTip({
    tip = "gui_guide_decoration_forbid",
    duration = 2
  })
  return false
end
