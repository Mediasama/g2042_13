local setting = require("common.setting")
local ReportConfig = T(Config, "ReportConfig")

local function NormalReport(player, type, defaultData)
  local cfg = ReportConfig:getCfgByEvent(type)
  if not cfg then
    Lib.logError("report type cfg not find", debug.traceback())
    return
  end
  local data = defaultData or {}
  for i, key in ipairs(cfg) do
    local fName = ReportConfig:getFuncNameByKey(key)
    local func = fName and player[fName]
    if func then
      data[key] = func(player)
    end
  end
  GameAnalytics.NewDesign(player.platformUserId, type, ReportConfig:convertDataType(data))
end

function Player:reportTransfer()
  NormalReport(self, Define.newDesignEventKey.Friend_Teleport)
end

function Player:reportFurnitureInteractive()
  NormalReport(self, Define.newDesignEventKey.Furniture_Interactive)
end

function Player:reportPetEggBuy()
  NormalReport(self, Define.newDesignEventKey.PetEggBuy)
end

function Player:reportPetBorn()
  NormalReport(self, Define.newDesignEventKey.PetBorn)
end

function Player:reportPetUpgrade()
  NormalReport(self, Define.newDesignEventKey.PetUpgrade)
end

function Player:reportPetInteractive()
  NormalReport(self, Define.newDesignEventKey.PetInteractive)
end

function Player:reportPetHatchCoinSuccess()
  NormalReport(self, Define.newDesignEventKey.PetHatchCoinSuccess)
end

function Player:reportPetHatchGcubeSuccess()
  NormalReport(self, Define.newDesignEventKey.PetHatchGcubeSuccess)
end

function Player:reportLike()
  NormalReport(self, Define.newDesignEventKey.Like)
end

function Player:reportGuideStepOver(step)
  NormalReport(self, Define.newDesignEventKey.GuideStepOver, {guide_ID = step})
end

function Player:reportEvent(type, defaultData)
  NormalReport(self, type, defaultData)
end
