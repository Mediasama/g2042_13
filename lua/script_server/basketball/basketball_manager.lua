local BasketballManager = T(World, "BasketballManager")
local ballList = {}
local cfgPath = "myplugin/basketball"
local hitHoopTimer = {}
local maxCount = World.cfg.basketball.maxCount
local waitHitHoopDownSec = World.cfg.basketball.waitHitHoopDownSec

local function cancelBasketballMissileHitHoopTimer(objID)
  if hitHoopTimer[objID] then
    hitHoopTimer[objID]()
  end
  hitHoopTimer[objID] = nil
end

local function createBasketballMissileHitHoopTimer(objID)
  cancelBasketballMissileHitHoopTimer(objID)
  hitHoopTimer[objID] = World.LightTimer("basketball timer", waitHitHoopDownSec * 20, function()
    cancelBasketballMissileHitHoopTimer(objID)
  end)
end

function BasketballManager:addBallList(ball)
  if not (ball and ball:isValid()) or ball:cfg().entityType ~= Define.EntityType.Basketball then
    return
  end
  if not self:checkCanRebornBall() then
    local oldData = table.remove(ballList, 1)
    local oldestBall = World.CurWorld:getEntity(oldData.objID)
    if oldestBall then
      self:destroyBall(oldestBall)
    end
  end
  table.insert(ballList, {
    objID = ball.objID
  })
  print("::::::::::::::..............add ball list", Lib.v2s(ballList))
end

function BasketballManager:removeBallList(ball)
  if not (ball and ball:isValid()) or ball:cfg().entityType ~= Define.EntityType.Basketball then
    return
  end
  local idx
  for k, v in pairs(ballList) do
    if v.objID == ball.objID then
      idx = k
      break
    end
  end
  if idx then
    table.remove(ballList, idx)
  end
  print("::::::::::::::--------------remove ball list", Lib.v2s(ballList))
end

function BasketballManager:checkCanRebornBall()
  return #ballList < maxCount
end

function BasketballManager:vanishBall(basketball_missile_objID)
  cancelBasketballMissileHitHoopTimer(basketball_missile_objID)
end

function BasketballManager:createBall(reborn)
  local ball = EntityServer.Create({
    cfgName = cfgPath,
    map = reborn.map,
    pos = reborn.pos
  })
  self:addBallList(ball)
end

function BasketballManager:destroyBall(ball)
  if not (ball and ball.isEntity and ball:isValid()) or ball:cfg().entityType ~= Define.EntityType.Basketball then
    return
  end
  ball:destroy()
end

function BasketballManager:touchHoop(hoop, basketball_missile)
  if not (hoop and hoop:isValid() and basketball_missile and basketball_missile:isValid() and basketball_missile.cfg) or basketball_missile:cfg()._name ~= "shot_basketball" then
    return
  end
  local basketball_objID = basketball_missile.objID
  if hoop:cfg().entityType == Define.EntityType.BasketballHoopUp then
    createBasketballMissileHitHoopTimer(basketball_objID)
  elseif hoop:cfg().entityType == Define.EntityType.BasketballHoopDown then
    if not hitHoopTimer[basketball_objID] then
      return
    end
    local buff = hoop:cfg().hitHoopBuff
    if buff.path then
      hoop:addBuff(buff.path, buff.time)
    end
  end
end

return BasketballManager
