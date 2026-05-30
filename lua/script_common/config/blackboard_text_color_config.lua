local BlackboardTextColorConfig = T(Config, "BlackboardTextColorConfig")
local settings = {}

function BlackboardTextColorConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/blackboard_text_color.csv", 2)
  for _, v in pairs(config) do
    local data = {
      colorId = tonumber(v.colorId),
      icon = v.icon or "",
      color = v.color or ""
    }
    settings[tonumber(v.colorId)] = data
  end
end

function BlackboardTextColorConfig:getAllCfgs()
  return settings
end

function BlackboardTextColorConfig:getCfgColor(colorId)
  local cfg = settings[colorId]
  if cfg then
    return cfg.color
  else
    Lib.logDebug("BlackboardTextColorConfig  can find colorId ", colorId)
  end
end

BlackboardTextColorConfig:init()
return BlackboardTextColorConfig
