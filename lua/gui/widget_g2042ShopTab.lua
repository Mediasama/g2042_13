local widget_base = require("ui.widget.widget_base")
local WidgetG2042ShopTab = Lib.derive(widget_base)

function WidgetG2042ShopTab:init()
  widget_base.init(self, "G2042ShopTab.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetG2042ShopTab:initUI()
  self.lytBtn = self:child("G2042Shop-tabBtn")
  self.imgSelect = self:child("G2042Shop-tabSelect")
  self.imgUnSel = self:child("G2042Shop-tabUnSel")
  self.txtTxt = self:child("G2042Shop-tabTxt")
end

function WidgetG2042ShopTab:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.lytBtn, UIEvent.EventWindowClick, function()
    if self.data and self.data.fun then
      self.data.fun(self.data.tabId)
    end
  end)
end

function WidgetG2042ShopTab:updateData(data)
  self.data = data
  if data then
    self.txtTxt:SetText(Lang:toText(string.format("gui_shop_tab_%d", data.tabId)))
    self.txtTxt:SetTextColor({
      0.8235294117647058,
      0.8823529411764706,
      0.9176470588235294,
      1
    })
    self.imgUnSel:SetVisible(true)
    self.imgSelect:SetVisible(false)
  end
end

function WidgetG2042ShopTab:onSelect(isSelect)
  local color = {
    0.8235294117647058,
    0.8823529411764706,
    0.9176470588235294,
    1
  }
  if isSelect then
    color = {
      0.07058823529411765,
      0.2627450980392157,
      0.2784313725490196,
      1
    }
  end
  self.txtTxt:SetTextColor(color)
  self.imgUnSel:SetVisible(not isSelect)
  self.imgSelect:SetVisible(isSelect)
end

function WidgetG2042ShopTab:onInvoke(key, ...)
  local fn = WidgetG2042ShopTab[key]
  assert(type(fn) == "function", key)
  return fn(self, ...)
end

function WidgetG2042ShopTab:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetG2042ShopTab
