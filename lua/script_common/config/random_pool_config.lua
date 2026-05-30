local RandomPoolConfig = T(Config, "RandomPoolConfig")
local settings = {}
local poolTypes = {}

function RandomPoolConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/random_pool.csv", 2)
  for _, vConfig in pairs(config) do
    local poolType = vConfig.s_poolType
    if not settings[poolType] then
      settings[poolType] = {}
    end
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      poolType = vConfig.s_poolType or "",
      weight = tonumber(vConfig.n_weight) or 0,
      type = vConfig.s_type or "",
      event = vConfig.s_event or "",
      subKey = vConfig.s_subKey or ""
    }
    settings[poolType][data.id] = data
  end
  local poolTypeConfig = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/random_pool_type.csv", 2)
  for _, vConfig in pairs(poolTypeConfig) do
    local poolType = vConfig.s_poolType
    if not poolTypes[poolType] then
      poolTypes[poolType] = {}
    end
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      poolType = vConfig.s_poolType or "",
      count = tonumber(vConfig.n_count) or 0,
      weight = tonumber(vConfig.n_weight) or 0,
      subKey = vConfig.s_subKey or "",
      repeatable = tonumber(vConfig.n_repeatable) == 1
    }
    if not poolTypes[poolType][data.count] then
      poolTypes[poolType][data.count] = {}
    end
    poolTypes[poolType][data.count][data.id] = data
  end
end

function RandomPoolConfig:getPool(poolType)
  if not settings[poolType] then
    Lib.logError("can not find cfgRandomPoolConfig, poolType1:", poolType)
    return
  end
  return settings[poolType]
end

function RandomPoolConfig:getPoolInfoByPoolTypeAndCount(poolType, count)
  if not poolTypes[poolType] then
    Lib.logError("can not find cfgRandomPoolConfig, poolType2:", poolType)
    return {}
  end
  return poolTypes[poolType][count] or {}
end

function RandomPoolConfig:getAllCfgs()
  return settings
end

return RandomPoolConfig
