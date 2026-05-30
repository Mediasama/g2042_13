local PartyRandomPoolConfig = T(Config, "PartyRandomPoolConfig")
local settings = {}

function PartyRandomPoolConfig:init()
  local function setTypeData(config)
    for _, vConfig in pairs(config) do
      local poolType = vConfig.n_poolType
      
      if not settings[poolType] then
        settings[poolType] = {}
      end
      local data = {
        id = tonumber(vConfig.n_id),
        poolType = vConfig.n_poolType,
        weight = tonumber(vConfig.n_weight),
        type = vConfig.n_type
      }
      table.insert(settings[poolType], data)
    end
  end
  
  setTypeData(Lib.read_csv_file(Root.Instance():getGamePath() .. "config/randomPoolDropEgg.csv", 2))
  setTypeData(Lib.read_csv_file(Root.Instance():getGamePath() .. "config/randomPoolDropItems.csv", 2))
end

function PartyRandomPoolConfig:getPoolByType(poolType)
  return settings[poolType]
end

PartyRandomPoolConfig:init()
return PartyRandomPoolConfig
