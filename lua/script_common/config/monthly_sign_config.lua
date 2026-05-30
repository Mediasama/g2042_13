local MonthlySignConfig = T(Config, "MonthlySignConfig")
local settings = {}

function MonthlySignConfig:init()
  self:InitSetting()
end

function MonthlySignConfig:InitSetting()
  settings = {}
  for i = 1, 12 do
    local monthCfg = {}
    local config = Lib.read_csv_file(self:getConfigPath(i), 2)
    for _, vConfig in pairs(config) do
      local data = {
        id = tonumber(vConfig.n_id) or 0,
        rewardParams = {
          reward = {
            {
              subKey = vConfig.s_rewardSubKey,
              event = vConfig.s_rewardEvent,
              type = vConfig.s_rewardType,
              icon = vConfig.s_rewardIcon,
              showNameTxt = vConfig.s_rewardName,
              name = vConfig.s_keyName,
              countType = tonumber(vConfig.n_countType),
              count = tonumber(vConfig.n_rewardCount) or 0
            }
          }
        },
        describe = vConfig.s_rewardDescribe
      }
      monthCfg[data.id] = data
    end
    settings[i] = monthCfg
  end
end

function MonthlySignConfig:getConfigPath(month)
  local path = Root.Instance():getGamePath() .. "config/monthly_sign_" .. month .. ".csv"
  if not Lib.fileExists(path) then
    path = Root.Instance():getGamePath() .. "config/monthly_sign_1.csv"
  end
  return path
end

function MonthlySignConfig:getCfgByMonthAndId(month, id)
  local monthCfg = settings[month]
  if not monthCfg then
    Lib.logError("can not find MonthlySignConfig, month:", month)
    return
  end
  if not monthCfg[id] then
    Lib.logError("can not find MonthlySignConfig.monthCfg, id:", id)
    return
  end
  return monthCfg[id]
end

function MonthlySignConfig:getCfgCountByMonth(month)
  print(month, #settings[month])
  return #settings[month]
end

function MonthlySignConfig:getAllCfgsByMonth(month)
  return settings[month]
end

return MonthlySignConfig
