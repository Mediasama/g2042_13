local widget_base = require("ui.widget.widget_base")
local WidgetBulletScreenItem = Lib.derive(widget_base)

function WidgetBulletScreenItem:init()
  widget_base.init(self, "BulletScreenItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetBulletScreenItem:initUI()
end

function WidgetBulletScreenItem:initEvent()
end

function WidgetBulletScreenItem:updateInfo(str, color)
  local textLen = self._root:GetFont():GetTextExtent(str, 1.0)
  self._root:SetWidth({0, textLen})
  self._root:SetText(str)
  if color then
    self._root:SetTextColor(color)
  end
  return textLen
end

return WidgetBulletScreenItem
