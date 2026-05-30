local DefaultFurnitureConfig = T(Config, "DefaultFurnitureConfig")
local settings = {}

function DefaultFurnitureConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/default_furniture.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {}
    data.f_id = tonumber(vConfig.f_id)
    data.fullName = vConfig.fullName
    data.pos = Lib.strToV3(vConfig.pos)
    data.yaw = vConfig.yaw
    data.pitch = vConfig.pitch
    settings[data.f_id] = data
  end
end

function DefaultFurnitureConfig:getDataById(f_id)
  return settings[tonumber(f_id)] or {}
end

function DefaultFurnitureConfig:getDataByStrIds(s_id)
  local id_arr = Lib.splitString(s_id, ",", true)
  local ret = {}
  for _, f_id in ipairs(id_arr) do
    table.insert(ret, self:getDataById(f_id))
  end
  return ret
end

local function init()
  DefaultFurnitureConfig:init()
end

init()
return DefaultFurnitureConfig
