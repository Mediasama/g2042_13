local StatusConfig = T(Config, "StatusConfig")
local BASE = {
  statusList = {},
  timeList = {},
  speed = 0,
  reward = {}
}
local settings = {}

function StatusConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/status.csv", 2)
  for _, cv in pairs(config) do
    local typ = cv.typ
    local reward = {
      Item = cv.reward_item and cv.reward_item ~= "" and Lib.stringToTable(cv.reward_item) or nil,
      Coin = cv.reward_coin and cv.reward_coin ~= "" and tonumber(cv.reward_coin) or nil,
      Exp = cv.reward_exp and cv.reward_exp ~= "" and tonumber(cv.reward_exp) or nil
    }
    local data = {
      typ = typ,
      speed = cv.speed and cv.speed ~= "" and tonumber(cv.speed) or nil,
      reward = next(reward) and reward or nil,
      timeList = cv.timeList and cv.timeList ~= "" and Lib.stringToTable(cv.timeList) or nil
    }
    if typ == "BASE" then
      BASE.timeList = data.timeList
      BASE.reward = data.reward
      BASE.speed = data.speed
    else
      table.insert(BASE.statusList, typ)
      settings[typ] = data
    end
  end
end

function StatusConfig:getBaseData()
  return BASE
end

function StatusConfig:getStatusData(status)
  local data = status and settings[status]
  if not data then
    return
  end
  local ret = {
    typ = data.typ,
    speed = data.speed or BASE.speed,
    reward = data.reward or BASE.reward
  }
  return ret
end

local function init()
  StatusConfig:init()
end

init()
return StatusConfig
