local ReportConfig = T(Config, "ReportConfig")
local settings = {}
local keyFuncConverts = {}

function ReportConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/report.csv", 2)
  for _, v in pairs(config) do
    local event = v.event
    local key = {}
    for i = 1, 50 do
      local kVal = v["key" .. i]
      if kVal and kVal ~= "" then
        table.insert(key, kVal)
      end
    end
    settings[event] = key
  end
end

function ReportConfig:initKeyFuncConvert()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/reportKeyFuncConvert.csv", 2)
  for _, v in pairs(config) do
    assert(v.type and v.type ~= "", "must have return type")
    local rType = v.type
    if rType == "int" then
      rType = "number"
    elseif rType == "bool" then
      rType = "boolean"
    end
    keyFuncConverts[v.key] = {
      funcName = v.func ~= "" and v.func,
      rType = rType
    }
  end
end

function ReportConfig:getFuncNameByKey(key)
  return (keyFuncConverts[key] or {}).funcName or false
end

function ReportConfig:convertType(key, val)
  local rType = (keyFuncConverts[key] or {}).rType
  if rType == "number" then
    val = math.tointeger(val) or 0
  elseif rType == "string" then
    val = tostring(val)
  elseif rType == "boolean" then
    if type(val) == "number" then
      val = val ~= 0
    elseif type(val) == "string" then
      val = string.lower(val) == "true"
    end
  end
  if type(val) ~= rType then
    Lib.logError("key:", key, ", val:", val, "can't convert to", rType)
  end
  return val
end

function ReportConfig:convertDataType(data)
  for k, v in pairs(data or {}) do
    data[k] = self:convertType(k, v)
  end
  return data
end

function ReportConfig:getCfgByEvent(event)
  return settings[event]
end

ReportConfig:init()
ReportConfig:initKeyFuncConvert()
return ReportConfig
