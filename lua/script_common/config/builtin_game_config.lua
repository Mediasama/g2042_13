local BuiltinGameConfig = T(Config, "BuiltinGameConfig")
local settings = {}

function BuiltinGameConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/builtin_game.csv", 2)
  for _, v in pairs(config) do
    local typ = tonumber(v.type)
    local singleVisible = tonumber(v.singleVisible or 0) == 1
    local data = {
      idx = tonumber(v.idx),
      map = v.map ~= "" and v.map or "map001",
      cfgName = v.cfgName,
      pos = Lib.strToV3(v.pos),
      syncTime = v.syncTime and v.syncTime ~= "" and tonumber(v.syncTime) or nil,
      ry = tonumber(v.ry),
      singleVisible = singleVisible
    }
    if not settings[typ] then
      settings[typ] = {}
    end
    table.insert(settings[typ], data)
  end
end

function BuiltinGameConfig:getTypeData(typ)
  return settings[typ]
end

function BuiltinGameConfig:getAllType()
  local ret = {}
  for typ, _ in pairs(settings) do
    table.insert(ret, typ)
  end
  return ret
end

function BuiltinGameConfig:getTypeRandomCfgs(typ, count)
  count = count and tonumber(count) or nil
  local ret = {}
  local data = settings[typ]
  if not data or not next(data) then
  elseif count == nil or count == #data then
    ret = data
  else
    while count > Lib.getTableSize(ret) do
      local rIdx = math.random(#data)
      local idx = data[rIdx].idx
      if not ret[idx] then
        ret[idx] = data[rIdx]
      end
    end
  end
  return ret
end

BuiltinGameConfig:init()
return BuiltinGameConfig
