local setting = require("common.setting")
local ReportConfig = T(Config, "ReportConfig")

local function NormalReport(player, type, extraData)
  local cfg = ReportConfig:getCfgByEvent(type)
  if not cfg then
    Lib.logError("report type cfg not find", debug.traceback())
    return
  end
  local data = extraData or {}
  for i, key in ipairs(cfg) do
    local fName = ReportConfig:getFuncNameByKey(key)
    local func = fName and player[fName]
    if func then
      data[key] = func(player)
    end
  end
  GameAnalytics.NewDesign(type, data)
end

function Player:reportInvite()
  NormalReport(self, Define.newDesignEventKey.Friend_Invite)
end

function Player:reportUiOpen(uiName)
  assert(uiName, "uiName must exist")
  local cfg = ReportConfig:getCfgByEvent(Define.newDesignEventKey.UIOpen)
  if not cfg then
    return
  end
  local data = {}
  for i, key in ipairs(cfg) do
    local fName = ReportConfig:getFuncNameByKey(key)
    local func = fName and self[fName]
    if func then
      local val
      if fName == "getUiOpenLength" or fName == "getUiReportName" then
        val = func(self, uiName)
      else
        val = func(self)
      end
      data[key] = val
    end
  end
  GameAnalytics.NewDesign(Define.newDesignEventKey.UIOpen, ReportConfig:convertDataType(data))
end

function Player:reportUiClose(uiName)
  assert(uiName, "uiName must exist")
  local cfg = ReportConfig:getCfgByEvent(Define.newDesignEventKey.UIClose)
  if not cfg then
    return
  end
  local data = {}
  for i, key in ipairs(cfg) do
    local fName = ReportConfig:getFuncNameByKey(key)
    local func = fName and self[fName]
    if func then
      local val
      if fName == "getUiOpenLength" or fName == "getUiReportName" then
        val = func(self, uiName)
      else
        val = func(self)
      end
      data[key] = val
    end
  end
  GameAnalytics.NewDesign(Define.newDesignEventKey.UIClose, ReportConfig:convertDataType(data))
end

function Player:reportRequest()
  NormalReport(self, Define.newDesignEventKey.Friend_Add)
end

function Player:reportRespond()
  NormalReport(self, Define.newDesignEventKey.Friend_Respond)
end

function Player:reportDance()
  NormalReport(self, Define.newDesignEventKey.Dance)
end

function Player:reportSendVoice()
  NormalReport(self, Define.newDesignEventKey.Chat_Voice)
end

function Player:reportSendMsg()
  NormalReport(self, Define.newDesignEventKey.Chat_Text)
end

function Player:reportTakePhoto()
  NormalReport(self, Define.newDesignEventKey.Photo)
end

function Player:reportFurnitureUiTitle()
  NormalReport(self, Define.newDesignEventKey.Furniture_UiTitle)
end

function Player:reportFurnitureUiType()
  NormalReport(self, Define.newDesignEventKey.Furniture_UiType)
end

function Player:reportFurnitureChoose()
  NormalReport(self, Define.newDesignEventKey.Furniture_Choose)
end

function Player:reportFurniturePut()
  NormalReport(self, Define.newDesignEventKey.Furniture_Put)
end

function Player:reportFurnitureBuy()
  NormalReport(self, Define.newDesignEventKey.Furniture_Buy)
end

function Player:reportTaskData(type)
  NormalReport(self, type)
end

function Player:reportPlayerIn()
  NormalReport(self, "player_in")
end

function Player:reportPlayerOut()
  NormalReport(self, "player_out")
end

function Player:reportPetHatchCoinClick()
  NormalReport(self, Define.newDesignEventKey.PetHatchCoinClick)
end

function Player:reportPetHatchGcubeClick()
  NormalReport(self, Define.newDesignEventKey.PetHatchGcubeClick)
end

function Player:reportPetInteractive()
  NormalReport(self, Define.newDesignEventKey.PetInteractive)
end

local LastReportFPSTime = os.time()
local TotalFPS = 0
local GetFPSTimes = 0
local FirstCanReport = false

function Player:reportFps()
  if os.time() - LastReportFPSTime < 60 then
    TotalFPS = TotalFPS + Root.Instance():getFPS()
    GetFPSTimes = GetFPSTimes + 1
    return
  end
  LastReportFPSTime = os.time()
  if not FirstCanReport then
    FirstCanReport = true
    TotalFPS = 0
    GetFPSTimes = 0
    return
  end
  local fps = math.floor(TotalFPS / GetFPSTimes + 0.5)
  NormalReport(self, Define.newDesignEventKey.FPS, {fps = fps})
  TotalFPS = 0
  GetFPSTimes = 0
end

function Player:reportSelectShopType(selectType)
  NormalReport(self, Define.newDesignEventKey.SelectShopType, {shop_Type = selectType})
end

function Player:reportShopBuy(shop_ID)
  NormalReport(self, Define.newDesignEventKey.ShopBuy, {shop_ID = shop_ID})
end

function Player:reportShopClickToBuy(shop_ID)
  NormalReport(self, Define.newDesignEventKey.ShopClickToBuy, {shop_ID = shop_ID})
end

function Player:reportEvent(type, defaultData)
  NormalReport(self, type, defaultData)
end
