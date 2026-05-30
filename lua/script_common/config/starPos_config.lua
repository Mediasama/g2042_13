local StarposConfig = T(Config, "StarposConfig")
local settings = {}

function StarposConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/starPos.csv", 2)
  for _, vConfig in pairs(config) do
    local class = tonumber(vConfig.s_class)
    if not settings[class] then
      settings[class] = {}
    end
    local id = tonumber(vConfig.n_id)
    settings[class][id] = {
      Lib.strToV3(vConfig.p_pos1) or Lib.v3(0, 0, 0),
      Lib.strToV3(vConfig.p_pos2) or Lib.v3(0, 0, 0),
      Lib.strToV3(vConfig.p_pos3) or Lib.v3(0, 0, 0),
      Lib.strToV3(vConfig.p_pos4) or Lib.v3(0, 0, 0),
      Lib.strToV3(vConfig.p_pos5) or Lib.v3(0, 0, 0)
    }
  end
end

function StarposConfig:getCfgByClass(class)
  if not settings[class] then
    Lib.logError("can not find cfgStarposConfig, class:", class)
    return
  end
  return settings[class]
end

function StarposConfig:getAllCfgs()
  return settings
end

function StarposConfig:getCfgById(id)
  for class, info in pairs(settings) do
    if info[id] then
      return info[id]
    end
  end
  Lib.logError("starPos error! not find", id)
  return false
end

return StarposConfig
