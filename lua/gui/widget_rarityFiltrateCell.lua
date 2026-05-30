local widget_base = require("ui.widget.widget_base")
local WidgetRarityFiltrateCell = Lib.derive(widget_base)

function WidgetRarityFiltrateCell:init()
  widget_base.init(self, "RarityFiltrateCell.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetRarityFiltrateCell:initUI()
  self.imgRarityIcon = self:child("RarityFiltrateCell-rarity-icon")
end

function WidgetRarityFiltrateCell:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self:root(), UIEvent.EventWindowClick, function()
    if self.fun and self.rarity then
      self.fun(self.rarity)
    end
  end)
end

function WidgetRarityFiltrateCell:updateInfo(data)
  self.imgRarityIcon:SetImage(data.img)
  self.rarity = data.rarity
  self.fun = data.callback
end

function WidgetRarityFiltrateCell:onInvoke(key, ...)
  local fn = WidgetRarityFiltrateCell[key]
  assert(type(fn) == "function", key)
  return fn(self, ...)
end

function WidgetRarityFiltrateCell:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetRarityFiltrateCell
