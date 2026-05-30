local BuiltinGameManager = T(World, "BuiltinGameManager")
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local BuiltinGameList = T(World, "BuiltinGameList")
local ManagerConfig = Lib.copy(BuiltinGameManagerConfig:getAllTypeData())

function BuiltinGameManager:join(typ)
  local curBuiltinGameVal = Me:getCurBuiltinGameVal()
  if curBuiltinGameVal and next(curBuiltinGameVal) and curBuiltinGameVal.typ ~= Define.BuiltinGameType.None then
    return "playing.other.game"
  end
  if not typ or not BuiltinGameList[typ] then
    return "not.this.game"
  end
  Me:csCheckJoinGame(typ, function(isSuccess)
    if isSuccess then
      BuiltinGameList[typ]:join()
      Me:reportTaskData("task_start")
    end
  end)
end

function BuiltinGameManager:leave(typ, gotReward)
  if not typ then
    for _, builtinGame in pairs(BuiltinGameList) do
      builtinGame:leave(gotReward)
    end
  elseif BuiltinGameList[typ] then
    BuiltinGameList[typ]:leave(gotReward)
  end
end

function BuiltinGameManager:tryDirectReward(typ)
  if BuiltinGameList[typ] then
    BuiltinGameList[typ]:tryDirectReward()
  end
end

function BuiltinGameManager:syncMainNpcHeadInfo(typ)
  local function syncFunc(t)
    if BuiltinGameList[t] then
      BuiltinGameList[t]:syncMainNpcHeadInfo(nil, {showBuiltinGameRemain = true})
    end
  end
  
  if not typ then
    for t, _ in pairs(BuiltinGameList) do
      syncFunc(t)
    end
  else
    syncFunc(typ)
  end
end

function BuiltinGameManager:init()
  for typ, cfg in pairs(ManagerConfig) do
    local BuiltinGame = Define.BuiltinGameBase[typ]
    if BuiltinGame and not BuiltinGameList[typ] then
      BuiltinGameList[typ] = BuiltinGame.new(cfg)
      BuiltinGameList[typ]:initData()
    end
  end
end

function BuiltinGameManager:getBuiltinGame(typ)
  return typ and BuiltinGameList[typ]
end

Lib.subscribeEvent(Event.EVENT_PLAYER_LOGIN, function(playerInfo)
  if not playerInfo.isFollowMode and Me.objID == playerInfo.objID then
    BuiltinGameManager:init()
  end
end)
Lib.subscribeEvent(Event.EVENT_ENTITY_SPAWN, function(objID)
  local clientEntitys = Me:data("clientEntitys") or {}
  local map_clientEntitys = clientEntitys[Me.map.id]
  if not map_clientEntitys or not map_clientEntitys[objID] then
    return
  end
  local entity = Me.world:getEntity(objID)
  if not entity and not entity.isClientEntity then
    return
  end
  local info = map_clientEntitys[objID]
  entity:setBuiltinGameType(info.builtinGameType)
  entity:setClientEntityOwnerId(info.ownerId)
  entity:setClientEntityHeadWnd(info.headWnd)
  entity:setMainNpc(info.mainNpc)
  for _, buff in pairs(info.npcBuff and info.npcBuff.paths or {}) do
    local buffFrom = info.npcBuff.fromId and World.CurWorld:getEntity(info.npcBuff.fromId) or nil
    entity:addClientBuff(buff, nil, nil, buffFrom)
  end
end)
Lib.subscribeEvent(Event.EVENT_CLOSE_BUILTIN_GAME_REWARD_UI, function()
  local curBuiltinGameVal = Me:getCurBuiltinGameVal()
  if not curBuiltinGameVal or not next(curBuiltinGameVal) then
    return
  end
  local gameType = curBuiltinGameVal.typ
  local gotReward = curBuiltinGameVal.gotReward
  if not gameType then
    return
  end
  BuiltinGameManager:leave(gameType, gotReward)
end)
