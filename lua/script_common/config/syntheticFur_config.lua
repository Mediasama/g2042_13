local SyntheticFur = T(Config, "SyntheticFur")
local settings = {}
local syntheticList = {}

function SyntheticFur:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/syntheticFur.csv", 2)
  for _, cv in pairs(config) do
    local data = {
      id = tonumber(cv.n_id) or 0,
      furId = tonumber(cv.n_furId) or 0,
      sort = tonumber(cv.n_sort) or 0,
      price = {},
      rewardParams = {
        reward = {
          {
            subKey = cv.s_rewardSubKey or "",
            event = cv.s_rewardEvent or "",
            type = cv.s_rewardType or "",
            icon = cv.s_icon or ""
          }
        }
      },
      canSyntheticState = 0,
      type = cv.s_type or ""
    }
    data.fragmentIds = self:getFragmentIds(data.furId)
    table.insert(settings, data)
    syntheticList[data.furId] = data
  end
  table.sort(settings, function(a, b)
    return a.sort > b.sort
  end)
end

function SyntheticFur:getFragmentIds(furId)
  local ids = {}
  for i = 1, 4 do
    table.insert(ids, furId * 10 + i)
  end
  return ids
end

function SyntheticFur:getAllCfgs()
  return settings
end

function SyntheticFur:getCfgById(furId)
  return syntheticList[furId]
end

function SyntheticFur:getFurIconById(furId)
  local config = syntheticList[furId]
  if config then
    return config.rewardParams.reward[1].icon
  end
end

SyntheticFur:init()
return SyntheticFur
