local PetTaskConfig = T(Config, "PetTaskConfig")
local BASE = {
  speed = 0,
  reward = {}
}
local taskSettings = {}
local taskPoolSettings = {}
local taskOrderSettings = {}

function PetTaskConfig:init()
  self:InitPetTaskConfig()
  self:InitPetTaskPool()
  self:InitPetTaskOrder()
end

function PetTaskConfig:InitPetTaskConfig()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/petTask.csv", 2)
  for _, cv in pairs(config) do
    local typ = cv.typ
    local reward = {
      Item = cv.reward_item and cv.reward_item ~= "" and Lib.stringToTable(cv.reward_item) or nil,
      Coin = cv.reward_coin and cv.reward_coin ~= "" and tonumber(cv.reward_coin) or nil,
      Exp = cv.reward_exp and cv.reward_exp ~= "" and tonumber(cv.reward_exp) or nil
    }
    local data = {
      typ = typ,
      speed = cv.speed and cv.speed ~= "" and tonumber(cv.speed) or nil,
      reward = next(reward) and reward or nil,
      taskId = tonumber(cv.task_id)
    }
    if typ == "BASE" then
      BASE.reward = data.reward
      BASE.speed = data.speed
    end
    taskSettings[tonumber(cv.task_id)] = data
  end
end

function PetTaskConfig:InitPetTaskPool()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/petTaskPool.csv", 2)
  for _, cv in pairs(config) do
    local taskPool = taskPoolSettings[cv.key_pool]
    if taskPool == nil then
      taskPool = {
        taskList = {},
        totalWeight = 0
      }
      taskPoolSettings[cv.key_pool] = taskPool
    end
    local endWeight = taskPool.totalWeight + cv.weight
    local taskData = {
      taskId = tonumber(cv.task_id),
      startWeight = taskPool.totalWeight + 1,
      endWeight = endWeight
    }
    taskPool.totalWeight = endWeight
    table.insert(taskPool.taskList, taskData)
  end
end

function PetTaskConfig:ResetPetTaskPoolByRemoveOldTask(taskPool, oldTaskId)
  if not oldTaskId then
    return taskPool
  end
  local pool = Lib.copy(taskPool) or {}
  local oldTaskIdx
  pool.totalWeight = 0
  for k, v in pairs(pool.taskList) do
    if v.taskId ~= oldTaskId then
      local curWidget = v.endWeight - v.startWeight + 1
      local endWeight = pool.totalWeight + curWidget
      v.startWeight = pool.totalWeight + 1
      v.endWeight = endWeight
      pool.totalWeight = endWeight
    else
      oldTaskIdx = k
    end
  end
  if oldTaskIdx then
    table.remove(pool.taskList, oldTaskIdx)
  end
  return pool
end

function PetTaskConfig:InitPetTaskOrder()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/petTaskOrder.csv", 2)
  for _, cv in pairs(config) do
    local data = {}
    data.timeList = cv.time_list and cv.time_list ~= "" and Lib.stringToTable(cv.time_list) or nil
    data.taskPool = cv.task_pool
    taskOrderSettings[tonumber(cv.order_Id)] = data
  end
end

function PetTaskConfig:getTaskConfig()
  return taskSettings
end

function PetTaskConfig:getTaskPoolConfig()
  return taskPoolSettings
end

function PetTaskConfig:getTaskOrderConfig()
  return taskOrderSettings
end

function PetTaskConfig:getTaskPoolByKey(key)
  return taskPoolSettings[key]
end

function PetTaskConfig:getTaskDataById(taskId)
  local data = taskSettings[taskId]
  if not data then
    return
  end
  local ret = {
    typ = data.typ,
    speed = data.speed or BASE.speed,
    reward = data.reward or BASE.reward,
    taskId = data.taskId
  }
  return ret
end

local function init()
  PetTaskConfig:init()
end

init()
return PetTaskConfig
