local widget_base = require("ui.widget.widget_base")
local WidgetRecommendShopEntrance = Lib.derive(widget_base)

function WidgetRecommendShopEntrance:init()
  widget_base.init(self, "RecommendShopEntrance.json")
  self._allEvent = {}
  self._timer = {}
  self:initUI()
  self:initEvent()
end

function WidgetRecommendShopEntrance:initUI()
  self.btn = self:child("RecommendShopEntrance-Btn")
  self.lytTimeContent = self:child("RecommendShopEntrance-Time-Content")
end

function WidgetRecommendShopEntrance:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btn, UIEvent.EventButtonClick, function()
    UI:openWnd("recommendShop", self.shopName)
  end)
end

function WidgetRecommendShopEntrance:onDataChanged(data)
  self.shopName = data.shopName
  self.showEndTime = data.showEndTime or 0
  local cfg = Shop.Cfg(self.shopName)
  if cfg.entranceIcon then
    self.btn:SetNormalImage(cfg.entranceIcon)
    self.btn:SetPushedImage(cfg.entranceIcon)
  end
  if self.remainTimeWidget == nil then
    self.remainTimeWidget = UIMgr:new_widget("timerCountDown", self.shopName, self.showEndTime - cfg.showTime, cfg.showTime)
    self.remainTimeWidget:invoke("setTextFontSize", "NF14")
    self.remainTimeWidget:invoke("setTextColor", {
      0.8627450980392157,
      0.0784313725490196,
      0.23529411764705882,
      1
    })
    self.lytTimeContent:AddChildWindow(self.remainTimeWidget)
  end
end

function WidgetRecommendShopEntrance:onDestroy()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
  if self.remainTimeWidget then
    self.lytTimeContent:RemoveChildWindow1(self.remainTimeWidget)
    self.remainTimeWidget:invoke("destroy")
    self.remainTimeWidget = nil
  end
end

return WidgetRecommendShopEntrance
