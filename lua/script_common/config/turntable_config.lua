local TurntableConfig = T(Config, "TurntableConfig")
local settings = {}

function TurntableConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/turntable.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      turntableType = tonumber(vConfig.n_turntableType) or 0,
      sortId = tonumber(vConfig.n_sortId) or 0,
      shop1 = vConfig.s_shop1 or "",
      shop2 = vConfig.s_shop2 or "",
      bigReward = tonumber(vConfig.n_bigReward) or 0,
      weights1 = tonumber(vConfig.n_weights1) or 0,
      weights2 = tonumber(vConfig.n_weights2) or 0,
      weights3 = tonumber(vConfig.n_weights3) or 0,
      weights4 = tonumber(vConfig.n_weights4) or 0,
      weights5 = tonumber(vConfig.n_weights5) or 0,
      weights6 = tonumber(vConfig.n_weights6) or 0,
      weights7 = tonumber(vConfig.n_weights7) or 0
    }
    data.bigReward = data.bigReward == 1
    if not settings[data.turntableType] then
      settings[data.turntableType] = {}
    end
    table.insert(settings[data.turntableType], data)
  end
end

function TurntableConfig:getAllCfgs()
  return settings
end

function TurntableConfig:getSettingByTurntableType(turntableType)
  if not settings[turntableType] then
    Lib.logError("can not find cfgTurntableConfig, turntableType:", turntableType)
    return
  end
  return Lib.copy(settings[turntableType])
end

return TurntableConfig
