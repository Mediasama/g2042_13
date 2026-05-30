local PizzaConfig = T(Config, "PizzaConfig")
local settings = {}

function PizzaConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/pizza.csv", 2)
  for _, v in pairs(config) do
    local data = {
      pizzaName = v.pizzaName or "",
      buffName = v.buffName or "",
      subBuffList = {}
    }
    for i = 1, 10 do
      local subBuff = v["subBuff" .. i]
      if subBuff and subBuff ~= "" then
        table.insert(data.subBuffList, subBuff)
      end
    end
    table.insert(settings, data)
  end
end

function PizzaConfig:getAllCfgs()
  return settings
end

PizzaConfig:init()
return PizzaConfig
