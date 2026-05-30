local Handlers = T(Trigger, "Handlers")
local ManorManager = T(World, "ManorManager")
local StatusManager = T(World, "StatusManager")
local NewbieServer = require("script_server.newbie.newbie_server")
local NewbieManager = T(World, "NewbieManager")
local BasketballManager = T(World, "BasketballManager")

function Handlers.ENTITY_ENTER(context)
  local entity = context.obj1
  if not entity or not entity:isValid() then
    return
  end
  if entity.isPlayer then
    if entity:isOldPlayer() then
      entity:setNewcomerStep(Define.FinishGuide)
      if entity:getCurManorType() == 0 then
        entity:setCurManorType(1)
      end
      entity:setAuthInfo("house_auth_1", -1)
    end
    if Plugins.CallTargetPluginFunc("party", "isParty") then
      print("partyyyyyyyyyyyyyyyyy init")
      local attrInfo = entity:getPlayerAttrInfo()
      World.Timer(1, function()
        if attrInfo.mainInfo.targetUserId then
          local manor = ManorManager:newManor(attrInfo.mainInfo.targetUserId)
          if manor then
            if not manor:addGuest(entity) then
              entity:setMapPos(World.cfg.partySetting.map.name, World.cfg.partySetting.map.initPos, World.cfg.partySetting.map.initPos.yaw)
            end
          else
            entity:setMapPos(World.cfg.partySetting.map.name, World.cfg.partySetting.map.initPos, World.cfg.partySetting.map.initPos.yaw)
          end
        end
      end)
    else
      print("normalllllllllllll init")
      ManorManager:newManor(entity.platformUserId)
      entity:startNewcomerGuide()
    end
    entity:data("main").loginTime = os.time()
    entity:initPetListData()
    local allTimeBox = entity:getAllTimeBox()
    entity:syncAllData("timeBox", allTimeBox)
    entity:checkVisitInfo()
    entity:addBuff("myplugin/player_run_buff")
    entity:tickHookGold()
    entity:checkBuiltinGamesInfo()
    entity:autoDataExpire()
    entity:updateDailyGoldCoinTurntable()
    entity:initFirstRecommendTriggerStatus()
    CPManager:initPlayerCPData(entity)
    World.Timer(20, function()
      local petId = entity:getCurCarryPetId()
      if petId and petId ~= 0 then
        entity:createPetToWorld(petId)
      end
    end)
    entity:savePlatformClothes()
    entity:tryClearPetBox()
    entity:showPetData("login")
    print("!!!!!!!!!!!!!!!!!!", entity.platformUserId, entity.objID)
  else
    if context.mapEntityIndex then
      for _, player in pairs(Game.GetAllPlayers()) do
        local manor = player:getManor()
        if manor and manor.innerMap.id == entity.map.id then
          if context.mapEntityIndex == Define.EntityMapIndex.MainHouse and manor.detail.houseBodyMesh then
            entity:setBodyMesh(manor.detail.houseBodyMesh)
          end
          entity:setValue("ownerId", player.objID, true)
          player:setHouseObjMap(context.mapEntityIndex, entity.objID, true)
          break
        end
      end
    end
    if entity:cfg().entityType == Define.EntityType.Basketball then
      BasketballManager:addBallList(entity)
    end
  end
end

local function tryRemoveManor(entity)
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    local attrInfo = entity:getPlayerAttrInfo()
    if attrInfo.mainInfo.targetUserId ~= entity.platformUserId then
      print("#######  release party visitor UserManor", entity.platformUserId, entity.dispatchReqId)
      Server.CurServer:releaseUserManor(entity.platformUserId)
    end
    for _, player in pairs(Game.GetAllPlayers()) do
      if player and not player.removed then
        print("#######  ignore release party master UserManor", attrInfo.mainInfo.targetUserId)
        return false
      end
    end
    print("#######  release party master UserManor", attrInfo.mainInfo.targetUserId)
    Server.CurServer:releaseUserManor(attrInfo.mainInfo.targetUserId)
  else
    ManorManager:removeManor(entity.platformUserId)
    print("#######  releaseUserManor", entity.platformUserId, entity.dispatchReqId)
    Server.CurServer:releaseUserManor(entity.platformUserId, entity.dispatchReqId)
  end
  return true
end

function Handlers.ENTITY_LEAVE(context)
  print("debug monitor  entity leave trigger")
  local entity = context.obj1
  if not entity or not entity:isValid() then
    print("debug monitor  entity leave trigger, invalid")
    return
  end
  if entity.isPlayer then
    print("debug monitor  player leave", entity.platformUserId)
    tryRemoveManor(entity)
    entity:removePetFromWorld()
    NewbieServer.PlayerLeave(entity.objID)
    CPManager:updateCardData(entity)
    entity:showPetData("logout")
    entity:cancelTransaction()
  else
    print("debug monitor  entity leave trigger, not player")
    for _, key in pairs(entity:data("main").regionKeys or {}) do
      entity.map:removeRegion(key)
    end
    if entity:cfg().entityType == Define.EntityType.Basketball then
      BasketballManager:removeBallList(entity)
    end
  end
end

function Handlers.SKILL_CAST(context)
  local entity = context.obj1
  if not entity or not entity:isValid() then
    return
  end
  if context.fullName == "/jump_trigger" then
    local rideOnId = entity.rideOnId
    local rideOnEntity = World.CurWorld:getEntity(rideOnId)
    if rideOnEntity and rideOnEntity:isValid() and not rideOnEntity:cfg().driverJumpShiled then
      entity:clearRide()
    end
  end
  local cfg = Skill.Cfg(context.fullName)
  local fromObjID = entity:data("main").buffFromObjID
  if cfg and cfg.addBuffToFrom and fromObjID then
    local fromEntity = World.CurWorld:getEntity(fromObjID)
    if entity:isValid() and fromEntity then
      fromEntity:addBuff(cfg.addBuffToFrom)
      Lib.logDebug("addBuffToFrom  ", cfg.addBuffToFrom)
    end
  end
  entity:castSelfDefineSkillCallBack(context)
end

function Handlers.EDIT_OBJECT_ACTION(context)
  local entity = context.obj1
  local player = context.obj2
  if not (entity and entity:isValid() and player) or not player:isValid() then
    return
  end
  print("edit object action", Lib.v2s(context, 1))
  local manor = player:getManor()
  if context.action == "save" then
    manor:saveFur(entity, context.params)
  elseif context.action == "add" then
    manor:newFur(context.params)
  elseif context.action == "recycle" then
    entity:clearRide()
    manor:removeFur(entity.objID)
    entity:destroy()
  elseif context.action == "changeHouse" then
    manor:changeManorType(context.params.auth)
  elseif context.action == "bodyMesh" then
    manor:updateBodyMesh(context.params)
  end
  manor:saveManorInfo()
  NewbieManager:editObjectAction(player, context.action, context.params)
end

function Handlers.ENTITY_RIDE_OFF(context)
  local obj1 = context.obj1
  local obj2 = context.obj2
  obj2:removeInteraction()
  StatusManager:tryStopRelease(obj2, obj1)
  if obj1:cfg().carrierBuff and not next(obj1:data("passengers") or {}) then
    local buff = obj1:getTypeBuff("fullName", obj1:cfg().carrierBuff)
    if buff then
      obj1:removeTypeBuff("fullName", obj1:cfg().carrierBuff)
    end
  end
  obj1:removeTypeBuff("clearRideRemove", true)
  obj2:removeTypeBuff("clearRideRemove", true)
end

function Handlers.ENTITY_RIDE_ON(context)
  local obj1 = context.obj1
  local obj2 = context.obj2
  StatusManager:tryStartRelease(obj2, obj1)
  if obj1:cfg().carrierBuff then
    local buff = obj1:getTypeBuff("fullName", obj1:cfg().carrierBuff)
    if not buff then
      obj1:addBuff(obj1:cfg().carrierBuff)
    end
  end
end

function Handlers.BUY_SUCCESS(context)
  local player = context.obj
  local shop = context.cfg
  local packet = context.packet
  local name = packet and packet.name
  local csv = packet and packet.csv
  NewbieManager:buySuccess(player, name, csv)
  local manor = player:getManor()
  if packet.autoFunc == "houseModify" then
    local auth = shop.rewardParams.reward[1].name
    if packet.type == "outHouse" then
      manor:changeManorType(auth)
    else
      packet.tga = auth
      manor:updateBodyMesh(packet)
      manor:saveManorInfo()
    end
  end
  local target = packet.attachID and World.CurWorld:getEntity(packet.attachID)
  if target then
    if target:cfg().entityType == Define.EntityType.PartyEgg then
      target:impactOfShopConsumption(shop)
    elseif target:cfg().entityType == Define.EntityType.PartyEggRandomRewardItem then
      target:removeFromWorld(player, shop)
    end
  end
end

function Handlers.ENTER_MAP(context)
  NewbieManager:enterMap(context.obj1, context.map)
end

function Handlers.LEAVE_MAP(context)
  local obj = context.obj1
  if obj:isValid() and obj.isPlayer then
    obj:clearOvenData()
  end
end

function Handlers.USER_CONSUME_MONEY(context)
  local from = context.obj1
  if from and from:isValid() and context.coinName == "gold" then
    from:recordConsumeGold(context.count)
  end
end

function Handlers.ADD_CURRENCY(context)
  local from = context.obj1
  local coinCount = context.coincount
  local coinName = context.coinName
  if not from or not from:isValid() then
    return
  end
  if not (coinName and coinCount) or coinCount == 0 then
    return
  end
  if coinName == "gold" then
    from:recordGainGold(coinCount)
  end
  NewbieManager:finishSpecial(from, "addCurrency_" .. coinName .. "_" .. coinCount)
end

function Handlers.ENTITY_GET_PRIVILEGE(context)
  local from = context.obj1
  if from and from:isValid() and context.name and context.name == "privilege_gold" then
    from:supplementGiveTurntableReward()
    from:sendPacket({
      pid = "UpdatePrivilegeInfo",
      privilegeName = context.name
    })
  end
end

function Handlers.PLAYER_LOAD_DATA(context)
  local from = context.obj1
  if not from or not from:isValid() then
    return
  end
  local values = context.data.values
  if not values then
    return
  end
  if values.curManorType and values.curManorType > 0 then
    from:setValue("curManorType", values.curManorType)
    from:setValue("manorInfo", values.manorInfo)
  end
end

function Handlers.MISSILE_VANISH(context)
  local missile = context.missile
  local owner = context.obj2
  local cfg = missile:cfg() or {}
  if cfg._name == "shot_basketball" then
    BasketballManager:vanishBall(missile.objID)
    BasketballManager:createBall({
      map = missile.map.name,
      pos = Lib.v3add(missile:getPosition(), {
        x = 0,
        y = 1,
        z = 0
      })
    })
  elseif cfg._name == "shot_reward" then
    owner:createPartyEggRandomRewardItems(missile)
  end
end

function Handlers.HIT_ENTITY(context)
  local missile = context.missile
  local target = context.obj1
  local owner = context.obj2
  if not target or not target:isValid() then
    return
  end
  local targetType = target:cfg().entityType
  if missile:cfg()._name == "shot_basketball" and (targetType == Define.EntityType.BasketballHoopUp or targetType == Define.EntityType.BasketballHoopDown) then
    BasketballManager:touchHoop(target, missile)
  end
end

function Handlers.SAVE_PHOTO(context)
  local from = context.obj1
  CPManager:AddPhoto(from, context.data)
end
