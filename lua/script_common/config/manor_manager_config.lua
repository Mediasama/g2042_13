local ManorManagerConfig = T(Config, "ManorManagerConfig")
local settings = {}
local party_settings = {}

function ManorManagerConfig:init()
  local file = "config/manor_manager.csv"
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. file, 2)
  for _, vConfig in pairs(config) do
    local map = vConfig.s_map
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      pos = Lib.v3(tonumber(vConfig.n_x), tonumber(vConfig.n_y), tonumber(vConfig.n_z)),
      yaw = tonumber(vConfig.n_yaw) or 0
    }
    if vConfig.s_map == "map_party" then
      party_settings[data.id] = data
    else
      settings[data.id] = data
    end
  end
end

function ManorManagerConfig:getCfgById(id)
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    if not party_settings[id] then
      Lib.logError("can not find cfgManorManagerConfig, id:", id)
      return
    end
    return party_settings[id]
  else
    if not settings[id] then
      Lib.logError("can not find cfgManorManagerConfig, id:", id)
      return
    end
    return settings[id]
  end
end

function ManorManagerConfig:getAllCfgs()
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    return party_settings
  end
  return settings
end

return ManorManagerConfig
