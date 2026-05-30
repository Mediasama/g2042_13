local FurShopConfig = T(Config, "FurShopConfig")
local settings = {}
local shopList = {}

function FurShopConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/furShop.csv", 2)
  for _, vConfig in pairs(config) do
    local shopType = vConfig.s_shop
    if not shopList[shopType] then
      shopList[shopType] = {}
    end
    local page = vConfig.s_page
    if not shopList[shopType][page] then
      shopList[shopType][page] = {}
    end
    local ignoreHouseList = {}
    if vConfig.s_ignoreHouse ~= "" then
      ignoreHouseList = Lib.splitString(vConfig.s_ignoreHouse, "#")
    end
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      price = {
        gold = tonumber(vConfig.n_gold) or 0,
        gDiamonds = tonumber(vConfig.n_gDiamonds) or 0
      },
      ignoreHouseList = ignoreHouseList,
      order = tonumber(vConfig.n_order) or 0,
      showWhenHave = 0 < tonumber(vConfig.n_showWhenHave) and true or false,
      reportType = vConfig.s_reportType or "",
      rewardParams = {
        reason = vConfig.s_reason or "",
        reward = {
          {
            name = vConfig.s_reward1Name or "",
            type = vConfig.s_reward1Type or "",
            rewardIcon = vConfig.s_reward1Icon or "",
            count = tonumber(vConfig.n_reward1Count) or 0,
            event = vConfig.s_reward1Event or "",
            subKey = vConfig.s_reward1SubKey or ""
          },
          {
            name = vConfig.s_reward2Name or "",
            type = vConfig.s_reward2Type or "",
            count = tonumber(vConfig.n_reward2Count) or 0
          },
          {
            name = vConfig.s_reward3Name or "",
            type = vConfig.s_reward3Type or "",
            count = tonumber(vConfig.n_reward3Count) or 0
          }
        }
      },
      type = vConfig.s_type or ""
    }
    if 0 >= data.price.gDiamonds then
      data.price.gDiamonds = nil
    end
    table.insert(shopList[shopType][page], data.id)
    settings[data.id] = data
  end
end

function FurShopConfig:getCfgById(id)
  if not settings[id] then
    Lib.logError("can not find cfgFurshopConfig, id:", id)
    return
  end
  return Lib.copy(settings[id])
end

function FurShopConfig:getShopList(shopType, page)
  if not shopList[shopType] or not shopList[shopType][page] then
    Lib.logError("can not find cfg Fur shop Config, shopType, page:", shopType, page)
    return
  end
  return shopList[shopType][page]
end

function FurShopConfig:getAllCfgs()
  return settings
end

return FurShopConfig
