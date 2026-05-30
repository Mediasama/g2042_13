local ManorConfig = T(Config, "ManorConfig")
local settings = {}

function ManorConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/manor.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id) or 0,
      houseCfg = vConfig.s_houseCfg or "",
      editCenterDis = tonumber(vConfig.n_editCenterDis) or 0,
      editCenterYaw = tonumber(vConfig.n_editCenterYaw) or 0,
      houseCenterDis = tonumber(vConfig.n_houseCenterDis) or 0,
      houseCenterYaw = tonumber(vConfig.n_houseCenterYaw) or 0,
      houseYaw = tonumber(vConfig.n_houseYaw) or 0,
      decorationMinX = tonumber(vConfig.n_decorationMinX) or 0,
      decorationMaxX = tonumber(vConfig.n_decorationMaxX) or 0,
      decorationMinZ = tonumber(vConfig.n_decorationMinZ) or 0,
      decorationMaxZ = tonumber(vConfig.n_decorationMaxZ) or 0,
      praiseCenterDis = tonumber(vConfig.n_praiseCenterDis) or 0,
      praiseCenterYaw = tonumber(vConfig.n_praiseCenterYaw) or 0,
      praiseYaw = tonumber(vConfig.n_praiseYaw) or 0,
      petCenterDis = tonumber(vConfig.n_petCenterDis) or 0,
      petCenterYaw = tonumber(vConfig.n_petCenterYaw) or 0,
      petYaw = tonumber(vConfig.n_petYaw) or 0,
      upgradeCfg = vConfig.s_upgradeCfg or "",
      upgradeCenterDis = tonumber(vConfig.n_upgradeCenterDis) or 0,
      upgradeCenterYaw = tonumber(vConfig.n_upgradeCenterYaw) or 0,
      upgradeYaw = tonumber(vConfig.n_upgradeYaw) or 0,
      boxCenterDis = tonumber(vConfig.n_boxCenterDis) or 0,
      boxCenterYaw = tonumber(vConfig.n_boxCenterYaw) or 0,
      boxYaw = tonumber(vConfig.n_boxYaw) or 0,
      doorCfg = vConfig.s_doorCfg or "",
      doorCenterDis = tonumber(vConfig.n_doorCenterDis) or 0,
      doorCenterYaw = tonumber(vConfig.n_doorCenterYaw) or 0,
      doorYaw = tonumber(vConfig.n_doorYaw) or 0,
      doorDiffY = tonumber(vConfig.n_doorDiffY) or 0,
      in_default_fur = vConfig.s_in_default_fur or "",
      cameraPos = Lib.v3(tonumber(vConfig.n_cameraPosX), tonumber(vConfig.n_cameraPosY), tonumber(vConfig.n_cameraPosZ)),
      cameraPitch = tonumber(vConfig.n_cameraPitch) or 0,
      cameraDis = tonumber(vConfig.n_cameraDis) or 0
    }
    settings[data.id] = data
  end
end

function ManorConfig:getCfgById(id)
  if not settings[id] then
    Lib.logError("can not find cfgManorConfig, id:", id)
    return
  end
  return settings[id]
end

function ManorConfig:getAllCfgs()
  return settings
end

return ManorConfig
