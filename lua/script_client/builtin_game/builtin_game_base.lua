local BuiltinGame = Lib.class("BuiltinGame")
local setting = require("common.setting")
local gameUIFollowCancel = false

local function createMainNpc(self, mainNpc)
  if not mainNpc or not next(mainNpc) then
    return
  end
  local jsonInfo = setting:fetch("entity", mainNpc.cfg) or {}
  local entityInfo = {
    builtinGameType = self.typ,
    actorName = jsonInfo.actorName,
    skin = jsonInfo.skin,
    name = jsonInfo.name or "",
    map = mainNpc.map,
    pos = mainNpc.pos,
    rotationYaw = mainNpc.ry,
    fullName = mainNpc.cfg,
    cfgName = mainNpc.cfg,
    curHp = 9999999,
    headWnd = {showBuiltinGameRemain = true},
    mainNpc = true
  }
  Me:createMapClientEntity(World.CurWorld:getOrCreateStaticMap(entityInfo.map), entityInfo)
end

local rewardType = {direct = 1, checkJoinGameDirectReward = 2}

function BuiltinGame:ctor(config)
  self.typ = config.typ
  self.buff = config.buff
  self.npcBuff = config.npcBuff
  self.validNpcCount = config.validNpcCount
  self.finishCount = config.finishCount
  self.unfreezeShop = config.unfreezeShop
  self.freezeTask = config.freezeTask
  self.unfreezeCd = config.unfreezeCd
  self.taskCd = config.taskCd
  self.reward = config.reward
  self.gameTimer = nil
  self.directReward = config.directReward
  self.showTimeOut = config.showTimeOut
  self.mainNpcCfg = config.mainNpc
  return self
end

function BuiltinGame:join()
  Me:sendPacket({
    pid = "BuiltinGameBuff",
    typ = Define.Operate.Add,
    buffs = self.buff
  })
  local startTS = os.time()
  self.gameTimer = Me:lightTimer("BuiltinGameFruit:join type = " .. self.typ, 20, function()
    if os.time() - startTS >= self.taskCd then
      Me:setCurBuiltinGameVal({
        showTimeOut = self.showTimeOut
      }, true)
      self:leave()
      return false
    end
    return true
  end)
  return {
    typ = self.typ,
    startTS = startTS,
    endTS = nil,
    gotReward = nil,
    val = nil
  }
end

function BuiltinGame:leave(gotReward)
  if self.gameTimer then
    self.gameTimer()
  end
  local curGameVal = Me:getCurBuiltinGameVal()
  if curGameVal then
    Me:sendPacket({
      pid = "BuiltinGameBuff",
      typ = Define.Operate.Remove,
      buffs = self.buff
    })
    if gotReward then
      Me:reportTaskData("task_over")
    else
      Me:reportTaskData("task_lose")
    end
  end
  Me:setCurBuiltinGameVal(nil)
end

function BuiltinGame:initData()
  createMainNpc(self, self.mainNpcCfg)
end

function BuiltinGame:consumeOrder()
end

function BuiltinGame:shakeTree()
end

function BuiltinGame:touch()
end

function BuiltinGame:setNpcDynamicInfo()
end

function BuiltinGame:tryDirectReward()
  local bgVal = Me:getCurBuiltinGameVal()
  if not bgVal or bgVal.typ ~= self.typ or bgVal.gotReward then
    return
  end
  bgVal.guideMainNpc = nil
  bgVal.checkJoinGameDirectReward = nil
  bgVal.gotReward = true
  bgVal.endTS = os.time()
  Me:setCurBuiltinGameVal(bgVal)
end

function BuiltinGame:doReward()
  local bgVal = Me:getCurBuiltinGameVal()
  if not bgVal or bgVal.typ ~= self.typ or bgVal.gotReward then
    return
  end
  if self.directReward == rewardType.direct then
    self:tryDirectReward(Me)
  elseif self.directReward == rewardType.checkJoinGameDirectReward then
    bgVal.guideMainNpc = true
    bgVal.checkJoinGameDirectReward = true
    Me:setCurBuiltinGameVal(bgVal, true)
  end
end

function BuiltinGame:setMainNpc(npc)
  self.mainNpcId = npc.objID
end

function BuiltinGame:syncMainNpcHeadInfo(npc, info)
  npc = npc or self.mainNpcId and World.CurWorld:getEntity(self.mainNpcId)
  if not npc or not npc:isValid() then
    return
  end
  if info.showBuiltinGameRemain then
  end
end

return BuiltinGame
