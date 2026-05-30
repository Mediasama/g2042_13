local EditWallTransparentConfig = T(Config, "EditWallTransparentConfig")
local settings = {}

function EditWallTransparentConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/edit_wall_transparent.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {}
    data.id = tonumber(vConfig.id)
    data.name1 = vConfig.name1
    data.name2 = vConfig.name2
    settings[data.id] = data
  end
end

function EditWallTransparentConfig:getTransparentWall(name1)
  local data = {}
  for _, v in pairs(settings) do
    if v.name1 == name1 then
      table.insert(data, v.name2)
    end
  end
  return data
end

return EditWallTransparentConfig
