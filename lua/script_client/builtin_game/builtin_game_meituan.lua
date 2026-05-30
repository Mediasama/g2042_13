local BuiltinGameMeituan = Lib.class("BuiltinGameMeituan", require("script_client.builtin_game.builtin_game_base"))
local BuiltinGameConfig = T(Config, "BuiltinGameConfig")
local setting = require("common.setting")
local createNpc, setNpcEnable

function createNpc(self)
  local npc_seq = {}
  local randomCfgs = BuiltinGameConfig:getTypeRandomCfgs(self.typ, self.validNpcCount[1])
  for _, cfg in pairs(randomCfgs or {}) do
    local jsonInfo = setting:fetch("entity", cfg.cfgName) or {}
    local npcInfo = {
      builtinGameType = self.typ,
      actorName = jsonInfo.actorName,
      skin = jsonInfo.skin,
      name = jsonInfo.name or "",
      map = cfg.map or Me.map,
      pos = cfg.pos,
      rotationYaw = cfg.ry,
      fullName = cfg.cfgName,
      cfgName = cfg.cfgName,
      curHp = 9999999
    }
    local map = World.CurWorld:getOrCreateStaticMap(npcInfo.map)
    Me:createMapClientEntity(map, npcInfo)
    local npc = npcInfo.entity
    if npc and npc:isValid() then
      self.npcList[npc.objID] = map.id
      table.insert(npc_seq, {
        objID = npc.objID,
        pos = cfg.pos,
        mapId = map.id,
        map = cfg.map,
        complete = false,
        enable = #npc_seq == 0
      })
    end
  end
  return npc_seq
end

local function checkOrder(val, npc)
  local index
  for k, v in ipairs(val or {}) do
    if v.enable and npc.objID == v.objID then
      index = k
      break
    end
  end
  return index
end

function setNpcEnable(self, npc_seq)
  local gotFirstEnable
  for k, v in ipairs(npc_seq) do
    if not gotFirstEnable and not v.complete then
      v.enable = true
      gotFirstEnable = k
      Me:modifyMapClientEntityDynamicInfo(v.mapId, v.objID, {
        builtinGame = {meituanNpcActTimer = true}
      })
    end
    if gotFirstEnable ~= k then
      v.enable = false
      Me:modifyMapClientEntityDynamicInfo(v.mapId, v.objID, {
        builtinGame = {meituanNpcActTimer = nil}
      })
    end
  end
end

local BASE_CTOR = BuiltinGameMeituan.ctor

function BuiltinGameMeituan:ctor(config)
  BASE_CTOR(self, config)
  self.npcList = {}
  return self
end

local BASE_ENTITY_JOIN = BuiltinGameMeituan.join

function BuiltinGameMeituan:join()
  local curGameVal = BASE_ENTITY_JOIN(self)
  if curGameVal then
    curGameVal.val = createNpc(self)
    Me:setCurBuiltinGameVal(curGameVal, true)
  end
end

local BASE_ENTITY_LEAVE = BuiltinGameMeituan.leave

function BuiltinGameMeituan:leave(gotReward)
  BASE_ENTITY_LEAVE(self, gotReward)
  for npcId, mapId in pairs(self.npcList) do
    Me:removeMapClientEntitys({
      mapId = mapId,
      objIDs = {
        [1] = npcId
      },
      removeValue = true
    })
  end
  self.npcList = {}
end

function BuiltinGameMeituan:consumeOrder(npc)
  if not npc or not npc:isValid() then
    return
  end
  local bgVal = Me:getCurBuiltinGameVal()
  if not bgVal or bgVal.typ ~= self.typ then
    return
  end
  local orderIdx = checkOrder(bgVal.val, npc)
  if not orderIdx or not self.npcList[npc.objID] then
    return
  end
  local receiveBuff = npc:cfg().receiveBuff
  if receiveBuff then
    npc:addClientBuff(receiveBuff.path, nil, receiveBuff.time)
  end
  bgVal.val[orderIdx].complete = true
  bgVal.val[orderIdx].enable = false
  if orderIdx >= #bgVal.val then
    Me:setCurBuiltinGameVal(bgVal, true)
    self:doReward()
  else
    setNpcEnable(self, bgVal.val)
    Me:setCurBuiltinGameVal(bgVal, true)
  end
end

return BuiltinGameMeituan
