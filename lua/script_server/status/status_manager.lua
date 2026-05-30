local StatusManager = T(World, "StatusManager")
local NewbieManager = T(World, "NewbieManager")
local PetConfig = T(Config, "PetConfig")
local PetTaskConfig = T(Config, "PetTaskConfig")
local DEFAULT_TASK_REFRESH_TIME = 10

local function saveStatusHistory(entity, taskId)
  entity:data("main").statusHistory = taskId
end

local function getStatusHistory(entity)
  return entity and entity:isValid() and entity:data("main").statusHistory
end

function StatusManager:getTaskData(entity)
  local taskOrderCfg = PetTaskConfig:getTaskOrderConfig()
  local owner = entity:owner()
  local petId = owner:getCurCarryPetId()
  local petData = owner:getPetDataById(petId)
  local taskOrder = petData.taskOrder or 1
  Lib.logDebug("petTaskOrder : ", taskOrder)
  local cfg = taskOrderCfg[taskOrder]
  if cfg == nil then
    cfg = taskOrderCfg[0]
  end
  local petCfg = PetConfig:getCfgById(petData.cfgId)
  local time = DEFAULT_TASK_REFRESH_TIME
  if petCfg then
    time = (petCfg.timeList[petData.level] or DEFAULT_TASK_REFRESH_TIME) * 20
  end
  Lib.logDebug("task time ----", time)
  local taskPool = PetTaskConfig:ResetPetTaskPoolByRemoveOldTask(PetTaskConfig:getTaskPoolByKey(cfg.taskPool), getStatusHistory(entity))
  local val = math.random(1, taskPool.totalWeight)
  local taskData
  for _, task in pairs(taskPool.taskList) do
    if val >= task.startWeight and val <= task.endWeight then
      taskData = PetTaskConfig:getTaskDataById(task.taskId)
      break
    end
  end
  return time, taskData
end

function StatusManager:create(entity)
  if not entity or not entity:isValid() then
    return
  end
  if entity:data("main").broadcastTimer then
    entity:data("main").broadcastTimer()
  end
  if entity:isPetMaxLevel() then
    return
  else
    local owner = entity:owner()
    local petId = owner:getCurCarryPetId()
    local petData = owner:getPetDataById(petId)
    if petData.canUpgraded then
      return
    end
  end
  if entity:getCurStatus(Define.KeyWords.Status) == nil then
    local time, taskData = self:getTaskData(entity)
    entity:data("main").broadcastTimer = entity:lightTimer("StatusManager:create", time, function()
      if entity:getCurStatus(Define.KeyWords.Status) then
        return
      end
      self:add(entity, taskData)
    end)
  end
end

function StatusManager:add(entity, taskData, isGuideStatus)
  if not (entity and entity:isValid()) or entity:isPetMaxLevel() then
    return
  end
  if not taskData then
    return
  end
  entity:data("main").isGuideStatus = isGuideStatus
  entity:setCurStatus(Define.KeyWords.TaskId, taskData.taskId, true)
  entity:setCurStatus(Define.KeyWords.Status, taskData.typ)
  self:tryStartRelease(entity, entity:getCarrier())
end

function StatusManager:release(entity)
  if not entity or not entity:isValid() then
    return
  end
  local taskId = entity:getCurStatus(Define.KeyWords.TaskId)
  if not taskId then
    return
  end
  local taskData = PetTaskConfig:getTaskDataById(taskId)
  entity:clearRide()
  local owner = entity:owner()
  local addGold = taskData.reward.Coin
  local petId = owner:getCurCarryPetId()
  local petData = owner:getPetDataById(petId)
  if addGold then
    local petCfg = PetConfig:getCfgById(petData.cfgId)
    if petCfg then
      addGold = addGold * (1 + petCfg.goldAddition)
      owner:addCurrency("gold", addGold, "status_reward")
    end
  end
  entity:setCurStatus(nil)
  if addGold then
    owner:setPetStatusAddGold(addGold)
  end
  petData.taskOrder = (petData.taskOrder or 1) + 1
  entity:owner():setPetData(petId, petData)
  if entity:isPetMaxLevel() then
    return
  end
  for typ, v in pairs(taskData.reward or {}) do
    if typ == "Exp" and entity:cfg().entityType == Define.EntityType.Pet then
      local petId = owner:getCurCarryPetId()
      owner:addPetDataExp(petId, v)
    end
  end
  NewbieManager:finishReleaseStatus(owner, taskData.typ)
  if not entity:data("main").isGuideStatus then
    saveStatusHistory(entity, taskData.taskId)
    entity:data("main").isGuideStatus = nil
  end
  self:create(entity)
end

function StatusManager:tryStartRelease(entity, carrier, designateStatus)
  if not (entity and entity:isValid()) or entity:isPetMaxLevel() then
    return
  end
  local curStatusData = entity:getCurStatus()
  if not curStatusData then
    return
  end
  local taskId = curStatusData[Define.KeyWords.TaskId]
  if not taskId then
    return
  end
  local taskData = PetTaskConfig:getTaskDataById(taskId)
  local carrierReleaseStatus
  if designateStatus then
    carrierReleaseStatus = designateStatus
  elseif carrier and carrier:isValid() then
    local cfgReleaseStatus = carrier:cfg().releaseStatus or {}
    carrierReleaseStatus = cfgReleaseStatus[entity.rideOnIdx + 1]
    carrierReleaseStatus = carrierReleaseStatus or cfgReleaseStatus[1]
  end
  if not carrierReleaseStatus or taskData.typ ~= carrierReleaseStatus then
    return
  end
  if entity:data("main").StatusReleaseTimer then
    entity:data("main").StatusReleaseTimer()
  end
  local usedTime = curStatusData[Define.KeyWords.UsedT] or 0
  local startTime = os.time()
  local speed = entity:owner():getGuideReleaseStatusSpeed() or taskData.speed
  local cd = speed - usedTime
  entity:setCurStatus(Define.KeyWords.UsedT, usedTime, true)
  entity:setCurStatus(Define.KeyWords.StartT, startTime)
  entity:data("main").StatusReleaseTimer = entity:lightTimer("StatusReleaseTimer", 20, function()
    if os.time() - startTime >= cd then
      StatusManager:release(entity)
      return false
    end
    return true
  end)
end

function StatusManager:tryStopRelease(entity)
  if not entity or not entity:isValid() then
    return
  end
  local curStatusData = entity:getCurStatus()
  if not curStatusData then
    return
  end
  if entity:data("main").StatusReleaseTimer then
    entity:data("main").StatusReleaseTimer()
  end
  local curT = os.time()
  local startT = curStatusData[Define.KeyWords.StartT] or curT
  local usedT = curT - startT
  entity:setCurStatus(Define.KeyWords.StartT, nil, true)
  entity:setCurStatus(Define.KeyWords.UsedT, usedT)
end

return StatusManager
