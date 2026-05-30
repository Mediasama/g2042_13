local widget_base = require("ui.widget.widget_base")
local WidgetDanceTab = Lib.derive(widget_base)

function WidgetDanceTab:init()
  widget_base.init(self, "DanceTab.json")
  self:initUI()
  self:initEvent()
end

function WidgetDanceTab:initUI()
  self.imgIcon = self:child("DanceTab-Icon")
end

function WidgetDanceTab:initEvent()
  self:subscribe(self.imgIcon, UIEvent.EventWindowClick, function()
    if self.data.id then
      Lib.emitEvent(Event.EVENT_DANCE_ACTION_TAB_CLICK, self.data.id)
    end
  end)
end

function WidgetDanceTab:updateInfo(data)
  self.data = data
  self.imgIcon:SetImage(data.normalIcon)
end

function WidgetDanceTab:onChecked(isChecked)
  local icon = isChecked and self.data.selectIcon or self.data.normalIcon
  self.imgIcon:SetImage(icon)
end

function WidgetDanceTab:onInvoke(key, ...)
  local fn = WidgetDanceTab[key]
  assert(type(fn) == "function", key)
  return fn(self, ...)
end

return WidgetDanceTab
