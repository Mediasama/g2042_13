local ShopConfig = T(Config, "ShopConfig")
local settings = {}
local tableSort

function ShopConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/shop.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      tabId = tonumber(vConfig.n_tabId) or 0,
      sortId = tonumber(vConfig.n_sortId) or 0,
      shopName = vConfig.s_shopName or ""
    }
    settings[data.id] = data
  end
end

function ShopConfig:getCfgById(id)
  if not settings[id] then
    Lib.logError("can not find cfgShopConfig, id:", id)
    return
  end
  return settings[id]
end

function ShopConfig:getAllCfgs()
  return settings
end

function tableSort(data)
  for i, v in pairs(data) do
    table.sort(v, function(a, b)
      return a.sortId < b.sortId
    end)
  end
end

function ShopConfig:getShopData()
  local data = {}
  for i, v in pairs(settings or {}) do
    if not data[v.tabId] then
      data[v.tabId] = {}
      table.insert(data[v.tabId], v)
    else
      table.insert(data[v.tabId], v)
    end
  end
  tableSort(data)
  return data
end

function ShopConfig:getCfgByShopName(shopName)
  for _, data in pairs(settings) do
    if data.shopName == shopName then
      return data
    end
  end
  return nil
end

return ShopConfig
