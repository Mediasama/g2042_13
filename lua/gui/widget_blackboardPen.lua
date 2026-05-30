local widget_base = require("ui.widget.widget_base")
local WidgetBlackboardPen = Lib.derive(widget_base)
local OFFSET_POS_Y = -20

function WidgetBlackboardPen:init()
  widget_base.init(self, "BlackboardPen.json")
  self:initUI()
  self._allEvent = {}
  self:initEvent()
end

function WidgetBlackboardPen:initUI()
  self.btnPen = self:child("BlackboardPen-Pen-Btn")
end

function WidgetBlackboardPen:initEvent()
  self:subscribe(self.btnPen, UIEvent.EventButtonClick, function()
    Lib.emitEvent(Event.EVENT_CHANGE_BLACKBOARD_TEXT_COLOR, self.data.colorId)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CHANGE_BLACKBOARD_TEXT_COLOR, function(colorId)
    if self.data.colorId == colorId then
      self:setPenStatus(true)
    else
      self:setPenStatus(false)
    end
  end)
end

function WidgetBlackboardPen:setPenStatus(isSelect)
  if isSelect then
    self.btnPen:SetYPosition({0, OFFSET_POS_Y})
  else
    self.btnPen:SetYPosition({0, 0})
  end
end

function WidgetBlackboardPen:onDataChanged(data)
  self.data = data
  self.btnPen:SetNormalImage(self.data.icon)
  self.btnPen:SetPushedImage(self.data.icon)
end

function WidgetBlackboardPen:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self._allEvent = {}
end

return WidgetBlackboardPen
