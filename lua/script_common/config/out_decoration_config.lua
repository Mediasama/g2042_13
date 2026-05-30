local OutDecorationConfig = T(Config, "OutDecorationConfig")
local settings = {}

function OutDecorationConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/outDecoration.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      name = vConfig.page_name,
      normalIcon = vConfig.normalIcon,
      selectIcon = vConfig.selectIcon
    }
    local n_id = tonumber(vConfig.n_id)
    local p_idx = tonumber(vConfig.p_idx)
    if not settings[n_id] then
      settings[n_id] = {}
    end
    if not settings[n_id][p_idx] then
      settings[n_id][p_idx] = {}
    end
    settings[n_id][p_idx] = data
  end
end

function OutDecorationConfig:getCfgById(n_id)
  return settings[tonumber(n_id)]
end

return OutDecorationConfig
