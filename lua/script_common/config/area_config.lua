local AreaConfig = T(Config, "AreaConfig")
local settings = {}

function AreaConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/area.csv", 2)
  for _, v in pairs(config) do
    local data = {
      key = v.key,
      map = v.map,
      region = {
        min = Lib.v3(tonumber(v.minX), tonumber(v.minY), tonumber(v.minZ)),
        max = Lib.v3(tonumber(v.maxX), tonumber(v.maxY), tonumber(v.maxZ))
      }
    }
    table.insert(settings, data)
  end
end

function AreaConfig:getCurAreaByPos(map, pos)
  for i, v in pairs(settings) do
    if map and map.name == v.map and Lib.isPosInRegion(v.region, pos) then
      return v.key
    end
  end
  Lib.logError("noArea", map and map.name or "no_map", Lib.v2s(pos))
  return "noArea"
end

AreaConfig:init()
return AreaConfig
