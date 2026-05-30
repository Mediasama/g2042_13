local DanceConfig = T(Config, "DanceConfig")
local settings = {}

function DanceConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/dance.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      type = tonumber(vConfig.n_type) or 0,
      normalIcon = vConfig.s_normalIcon or "",
      selectIcon = vConfig.s_selectIcon or "",
      skillName = vConfig.s_skillName or ""
    }
    settings[data.id] = data
  end
end

function DanceConfig:getCfgById(id)
  if not settings[id] then
    Lib.logError("can not find cfgDanceConfig, id:", id)
    return
  end
  return settings[id]
end

function DanceConfig:getAllCfgs()
  return settings
end

return DanceConfig
