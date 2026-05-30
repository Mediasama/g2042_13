local BuiltinGameFruit = Lib.class("BuiltinGameFruit", require("script_client.builtin_game.builtin_game_base"))
local BuiltinGameConfig = T(Config, "BuiltinGameConfig")
local setting = require("common.setting")
local destroyGoods, createGoods, createFreeProducer, createProducerGoods, addGoodsCount

local function getFruitType(producer)
  return producer:cfg().FruitType
end

function createGoods(self, producer, freeIdx)
  local pPos = producer:getPosition()
  local pCfg = producer:cfg()
  if not pCfg.goodsCfg then
    return
  end
  local fruitType = getFruitType(producer)
  local jsonInfo = setting:fetch("entity", pCfg.goodsCfg)
  for _, v in pairs(pCfg.goodsArea or {}) do
    local goodsInfo = {
      actorName = jsonInfo.actorName,
      builtinGameType = self.typ,
      ownerId = producer.objID,
      skin = jsonInfo.skin,
      name = jsonInfo.name or "",
      map = producer.map,
      pos = Lib.v3add(pPos, v),
      curHp = 9999999,
      fullName = pCfg.goodsCfg,
      cfgName = pCfg.goodsCfg,
      npcBuff = {
        paths = self.npcBuff,
        fromId = producer.objID
      }
    }
    Me:createMapClientEntity(producer.map, goodsInfo)
    if goodsInfo.entity then
      local goods = goodsInfo.entity
      if not self.producer[fruitType][producer.objID] then
        self.producer[fruitType][producer.objID] = {}
      end
      self.producer[fruitType][producer.objID][goods.objID] = goods
    end
  end
  if self.producer[fruitType][producer.objID] then
    table.remove(self.freeProducerId[fruitType], freeIdx)
  end
end

function destroyGoods(self, producer, goods)
  local fruitType = getFruitType(producer)
  self.producer[fruitType][producer.objID][goods.objID] = nil
  Me:removeMapClientEntity(producer.map, goods.objID, true)
  if not next(self.producer[fruitType][producer.objID]) then
    self.producer[fruitType][producer.objID] = nil
    createProducerGoods(self, producer:cfg().FruitType)
    table.insert(self.freeProducerId[fruitType], producer.objID)
  end
end

function createFreeProducer(self)
  local simpleCfgs = BuiltinGameConfig:getTypeRandomCfgs(self.typ)
  for _, scfg in pairs(simpleCfgs or {}) do
    local jsonInfo = setting:fetch("entity", scfg.cfgName) or {}
    local producerInfo = {
      builtinGameType = self.typ,
      actorName = jsonInfo.actorName,
      skin = jsonInfo.skin,
      name = jsonInfo.name or "",
      map = scfg.map,
      pos = scfg.pos,
      fullName = scfg.cfgName,
      curHp = 9999999,
      rotationYaw = scfg.ry,
      cfgName = scfg.cfgName
    }
    Me:createMapClientEntity(World.CurWorld:getOrCreateStaticMap(scfg.map), producerInfo)
    local producer = producerInfo.entity
    if producer then
      local fruitType = jsonInfo.FruitType
      if not self.freeProducerId[fruitType] then
        self.freeProducerId[fruitType] = {}
      end
      table.insert(self.freeProducerId[fruitType], producer.objID)
    end
  end
end

function createProducerGoods(self, fruitType)
  local function tryToCreateGoods(fType)
    if not self.producer[fType] then
      self.producer[fType] = {}
    end
    while Lib.getTableSize(self.producer[fType]) < self.validNpcCount[fType] do
      local rIdx = math.random(#self.freeProducerId[fType])
      local producerId = self.freeProducerId[fType][rIdx]
      local producer = World.CurWorld:getEntity(producerId)
      if producer and producer:isValid() and not self.producer[fType][producer.objID] then
        createGoods(self, producer, rIdx)
      end
    end
  end
  
  if fruitType then
    tryToCreateGoods(fruitType)
  else
    for typ, _ in pairs(self.freeProducerId) do
      tryToCreateGoods(typ)
    end
  end
end

function addGoodsCount(self, producer)
  local bgVal = Me:getCurBuiltinGameVal()
  if not bgVal or bgVal.typ ~= self.typ then
    return
  end
  local val = bgVal.val
  local fruitType = getFruitType(producer)
  local finishCount = self.finishCount[fruitType]
  val[fruitType].count = val[fruitType].count + 1
  if finishCount <= val[fruitType].count then
    val[fruitType].count = finishCount
  end
  for _, v in pairs(val) do
    if v.count < self.finishCount[v.fruitType] then
      Me:setCurBuiltinGameVal(bgVal, true)
      return
    end
  end
  Me:setCurBuiltinGameVal(bgVal, true)
  self:doReward()
end

function BuiltinGameFruit:touch(goods)
  if not goods or not goods:isValid() then
    return
  end
  local producer = goods:getClientEntityOwner()
  if not producer then
    Lib.logError("BuiltinGameFruit:pick Not Producer")
    return
  end
  local fruitType = getFruitType(producer)
  if not self.producer[fruitType][producer.objID] then
    Lib.logError("BuiltinGameFruit:pick Use Producer")
    return
  end
  destroyGoods(self, producer, goods)
  addGoodsCount(self, producer)
  Me:addClientBuff("myplugin/player_pick_fruit_buff")
end

function BuiltinGameFruit:shakeTree(producer, buff)
  if not producer or not producer:isValid() then
    return
  end
  local fruitType = getFruitType(producer)
  for objID, _ in pairs(self.producer[fruitType][producer.objID] or {}) do
    local goods = World.CurWorld:getEntity(objID)
    if goods and goods:isValid() then
      do
        local endPosY = producer:getPosition().y
        local curTime = 0
        local oldTime = 0
        goods:lightTimer("GravitationalAccelerationTimer", 1, function()
          curTime = curTime + 1
          local keep = true
          local pos = goods:getPosition()
          local s = 0.5 * Define.GravitationalAcceleration * (curTime ^ 2 - oldTime ^ 2)
          pos.y = pos.y - s
          if pos.y <= endPosY then
            pos.y = endPosY
            keep = false
          end
          oldTime = curTime
          goods:setMove(0, pos, goods:getRotationYaw(), goods:getRotationPitch(), goods:cfg().posSyncDelay or 5, 0)
          return keep
        end)
      end
    end
  end
end

local function setAllFruitInitVal()
  local ret = {}
  for k, v in pairs(Define.FruitType) do
    ret[v] = {fruitType = v, count = 0}
  end
  return ret
end

local BASE_ENTITY_JOIN = BuiltinGameFruit.join

function BuiltinGameFruit:join()
  local curGameVal = BASE_ENTITY_JOIN(self)
  if curGameVal then
    curGameVal.val = setAllFruitInitVal()
    Me:setCurBuiltinGameVal(curGameVal, true)
  end
end

local BASE_CTOR = BuiltinGameFruit.ctor

function BuiltinGameFruit:ctor(config)
  BASE_CTOR(self, config)
  self.producer = {}
  self.freeProducerId = {}
  self.fruitType = {}
  return self
end

local BASE_INIT_DATA = BuiltinGameFruit.initData

function BuiltinGameFruit:initData()
  BASE_INIT_DATA(self)
  createFreeProducer(self)
  createProducerGoods(self)
end

return BuiltinGameFruit
