local widget_base = require("ui.widget.widget_base")
local WidgetFurItem = Lib.derive(widget_base)

function WidgetFurItem:init()
  widget_base.init(self, "FurItem.json")
  self._allEvent = {}
  self:initUI()
  self:subscribeEvent()
end

function WidgetFurItem:initUI()
  self.imgSelectBg = self:child("FurItem-SelectBg")
  self.lytInnerMsg = self:child("FurItem-InnerMsg")
  self.lytGrayShield = self:child("FurItem-GrayShield")
  self.imgFurIcon = self:child("FurItem-FurIcon")
  self.imgDivideLine = self:child("FurItem-DivideLine")
  self.lytPrice = self:child("FurItem-PriceLayout")
  self.imgPriceIcon = self:child("FurItem-PriceIcon")
  self.txtPriceCount = self:child("FurItem-PriceCount")
  self.txtLeftNum = self:child("FurItem-LeftNum")
  self.imgSelected = self:child("FurItem-Selected")
  self.btnUIClick = self:child("FurItem-uiClick")
end

function WidgetFurItem:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.lytInnerMsg, UIEvent.EventWindowClick, function()
    if not self.selected then
      Lib.emitEvent(Event.EVENT_DECORATION_SELECTED_FUR, self.shopName)
      self.selected = true
      self.imgSelectBg:SetVisible(true)
      Me:data("main").curSelectedFurItem = self.shopName
    end
    if self.redDotKey and self.redDotView then
      self.redDotView:root():SetVisible(false)
      Me:setClickRedDot(self.redDotKey)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_NEW_FUR, function()
    if not self.shopName then
      return
    end
    local cfg = Shop.Cfg(self.shopName, Me, {
      csv = "FurShopConfig"
    })
    local reward = cfg.rewardParams.reward[1]
    if reward.type == "Privilege" then
      return
    end
    self:onDataChanged(self.shopName)
    if UI:isOpen("decorationHouse") then
      UI:getWnd("decorationHouse"):clearChanges()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name == self.shopName then
      self:onDataChanged(self.shopName)
      Me:reportFurnitureBuy()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DECORATION_SELECTED_FUR, function(shopName)
    if shopName ~= self.shopName then
      self:onDataChanged(self.shopName)
      self:unSelect()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLOSE_DECORATION_EDIT_UI, function()
    self:onDataChanged(self.shopName)
    self:unSelect()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DECORATION_DEFAULT_SELECT, function(authKey)
    if self.authKey and authKey == self.authKey then
      self.imgSelectBg:SetVisible(true)
    end
  end)
end

function WidgetFurItem:onDataChanged(shopName)
  self.redDotKey = nil
  if self.redDotView then
    self.redDotView:root():SetVisible(false)
  end
  self.shopName = shopName
  local cfg = Shop.Cfg(shopName, Me, {
    csv = "FurShopConfig"
  })
  if not cfg or not cfg.price then
    Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
    return
  end
  local showInfo = cfg:getShowInfo()
  if not (showInfo and showInfo.rewards) or not showInfo.rewards[1] then
    Lib.logError("UI open fail, showInfo error", Lib.v2s(showInfo))
    return
  end
  self:root():SetName("widget_furItem_" .. shopName)
  self.id = cfg.id
  self.selected = self.selected and Me:data("main").curSelectedFurItem == self.shopName
  self.imgSelectBg:SetVisible(Me:data("main").curSelectedFurItem == self.shopName)
  local needShowPrice = true
  local reward = cfg.rewardParams.reward[1]
  local leftNum = 0
  if reward.type == "Privilege" then
    if Me:checkAuth(reward.name, World.cfg.freeAuthList) then
      needShowPrice = false
    end
    self.authKey = reward.name
  elseif reward.type == "Event" and reward.event == "ADD_NEW_FUR" then
    leftNum = Me:getLeftFurNum(cfg.rewardParams.reward[1].subKey)
    if 0 < leftNum then
      needShowPrice = false
      if World.cfg.freeFurList[cfg.rewardParams.reward[1].subKey] then
        self.redDotKey = cfg.rewardParams.reward[1].subKey
      end
    end
  end
  if self.redDotKey and Me:needShowRedDot(self.redDotKey) then
    if not self.redDotView then
      self.redDotView = Plugins.CallTargetPluginFunc("red_dot", "redDotBuild", self._root, self.redDotKey, nil, {
        isShowNumber = false,
        imgSize = {x = 20, y = 20}
      })
    end
    self.redDotView:root():SetVisible(true)
  end
  if 0 < leftNum then
    self.txtLeftNum:SetVisible(true)
    self.txtLeftNum:SetText("X " .. leftNum)
    self.lytPrice:SetVisible(false)
  elseif needShowPrice then
    self.txtLeftNum:SetVisible(false)
    self.lytPrice:SetVisible(true)
    self.imgPriceIcon:SetImage(showInfo.price[1].icon)
    self.txtPriceCount:SetText(showInfo.price[1].count)
  else
    self.txtLeftNum:SetVisible(true)
    self.lytPrice:SetVisible(false)
    self.txtLeftNum:SetText(Lang:toText("gui_lang_already_had"))
  end
  self.imgFurIcon:SetImage(showInfo.rewards[1].icon)
end

function WidgetFurItem:unSelect()
  self.selected = false
  self.imgSelectBg:SetVisible(false)
  Me:data("main").curSelectedFurItem = nil
end

function WidgetFurItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetFurItem
