local WinBuiltinGame = M
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local contents = setmetatable({
  [Define.BuiltinGameType.Meituan] = {
    titleTxt = "gui_builtin_game_meituan_title",
    titleIcon = "set:g2042_little_game.json image:img_0_title_pizzaicon",
    detailTxt = "gui_builtin_game_meituan_detail",
    treasureIcon = "set:g2042_little_game.json image:img_0_pizza_parcel",
    collectItemArea = {
      {0, 0},
      {0, 0},
      {0, 124},
      {0, 59}
    },
    collectIcon = Define.MeituanIcon
  },
  [Define.BuiltinGameType.Fruit] = {
    titleTxt = "gui_builtin_game_fruit_title",
    titleIcon = "set:g2042_little_game.json image:img_0_title_fruiticon",
    detailTxt = "gui_builtin_game_fruit_detail",
    treasureIcon = "set:g2042_little_game.json image:img_0_fruit_parcel",
    collectItemArea = {
      {0, 0},
      {0, 0},
      {0, 85},
      {0, 42}
    },
    collectIcon = Define.FruitIcon
  }
}, {
  __index = function()
    return {}
  end
})

local function getCollectIcon(typ, idx)
  return contents[typ].collectIcon and contents[typ].collectIcon[idx] or ""
end

function WinBuiltinGame:init()
  WinBase.init(self, "BuiltinGame.json")
  self.typ = nil
  self:initUI()
  self:initEvent()
end

function WinBuiltinGame:initUI()
  self.imgMain = self:child("BuiltinGame-Main")
  self.lytTitle = self:child("BuiltinGame-Title")
  self.imgTitleBG = self:child("BuiltinGame-TitleBG")
  self.imgTitleIcon = self:child("BuiltinGame-TitleIcon")
  self.txtTitleTxt = self:child("BuiltinGame-TitleTxt")
  self.btnClose = self:child("BuiltinGame-Close")
  self.txtDetailTxt = self:child("BuiltinGame-DetailTxt")
  self.lytTreasure = self:child("BuiltinGame-Treasure")
  self.txtCountTxt = self:child("BuiltinGame-CountTxt")
  self.grdProgress = self:child("BuiltinGame-Progress")
  self.imgTreasureIcon = self:child("BuiltinGame-TreasureIcon")
  self.lytCD = self:child("BuiltinGame-CD")
  self.txtCDTxt = self:child("BuiltinGame-CDTxt")
  self.btnSure = self:child("BuiltinGame-Sure")
  self.btnSure:SetText(Lang:toText("gui_builtin_game_start"))
  self.collectItems = {
    [Define.BuiltinGameType.Meituan] = {
      root = self:child("BuiltinGame-Collect-Meituan"),
      contents = {
        [1] = {
          icon = self:child("BuiltinGame-Collect-MeituanIcon"),
          count = self:child("BuiltinGame-Collect-MeituanCount")
        }
      }
    },
    [Define.BuiltinGameType.Fruit] = {
      root = self:child("BuiltinGame-Collect-Fruit"),
      contents = {
        [Define.FruitType.Apple] = {
          icon = self:child("BuiltinGame-Collect-Fruit1Icon"),
          count = self:child("BuiltinGame-Collect-Fruit1Count")
        },
        [Define.FruitType.WaterMelon] = {
          icon = self:child("BuiltinGame-Collect-Fruit2Icon"),
          count = self:child("BuiltinGame-Collect-Fruit2Count")
        },
        [Define.FruitType.Pineapple] = {
          icon = self:child("BuiltinGame-Collect-Fruit3Icon"),
          count = self:child("BuiltinGame-Collect-Fruit3Count")
        }
      }
    }
  }
end

function WinBuiltinGame:updateData(params)
  self.typ = params.typ or Define.BuiltinGameType.None
  self.imgTitleIcon:SetImage(contents[self.typ].titleIcon)
  self.txtTitleTxt:SetText(Lang:toText(contents[self.typ].titleTxt))
  self.txtDetailTxt:SetText(Lang:toText(contents[self.typ].detailTxt))
  self.imgTreasureIcon:SetImage(contents[self.typ].treasureIcon)
  local gameInfo = Me:getBuiltinGameTypeInfo(self.typ)
  local managerConfig = BuiltinGameManagerConfig:getTypeData(self.typ)
  self.txtCountTxt:SetText(Lang:toText({
    "gui_builtin_game_count",
    gameInfo.treasure,
    managerConfig.treasure.count
  }))
  self.grdProgress:SetProgress(gameInfo.treasure / managerConfig.treasure.count)
  self.txtCDTxt:SetText(Lang:toText({
    "gui_builtin_game_task_cd",
    managerConfig.taskCd
  }))
  local cots
  for k, v in pairs(self.collectItems) do
    local visible = false
    if k == self.typ then
      visible = true
      cots = v.contents
    end
    v.root:SetVisible(visible)
  end
  if not cots then
    return
  end
  local collectTab = managerConfig.finishCount or {}
  for k, v in pairs(collectTab) do
    if cots[k] then
      cots[k].icon:SetImage(getCollectIcon(self.typ, k))
      cots[k].count:SetText("X" .. v)
    end
  end
end

function WinBuiltinGame:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnSure, UIEvent.EventButtonClick, function()
    Me:selectBuiltinGame(self.typ)
    UI:closeWnd(self)
  end)
end

function WinBuiltinGame:subscribeEvent()
end

function WinBuiltinGame:initView()
end

function WinBuiltinGame:onHide()
  UI:closeWnd("builtinGame")
end

function WinBuiltinGame:onShow(params)
  if not UI:isOpen(self) then
    UI:openWnd("builtinGame")
  end
  self:updateData(params)
end

function WinBuiltinGame:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinBuiltinGame:onClose()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinBuiltinGame
