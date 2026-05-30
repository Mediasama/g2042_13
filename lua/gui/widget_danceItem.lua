local widget_base = require("ui.widget.widget_base")
local WidgetDanceItem = Lib.derive(widget_base)

function WidgetDanceItem:init()
  widget_base.init(self, "DanceItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetDanceItem:initUI()
  self.imgIcon = self:child("DanceItem-Icon")
end

function WidgetDanceItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgIcon, UIEvent.EventWindowClick, function()
    if self.id then
      Skill.Cast(self.skillName)
      Lib.emitEvent(Event.EVENT_DANCE_ACTION_CLICK, self.id)
    end
    Me:reportDance()
  end)
end

function WidgetDanceItem:onDataChanged(data)
  self.data = data
  if not data.id then
    self.imgIcon:SetImage()
    return
  end
  local icon = data.select and data.selectIcon or data.normalIcon
  self.skillName = data.skillName
  self.id = data.id
  self.imgIcon:SetImage(icon)
end

function WidgetDanceItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetDanceItem
