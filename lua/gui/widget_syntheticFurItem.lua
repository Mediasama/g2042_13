local widget_base = require("ui.widget.widget_base")
local WidgetSyntheticFurItem = Lib.derive(widget_base)

function WidgetSyntheticFurItem:init()
  widget_base.init(self, "SyntheticFurItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetSyntheticFurItem:initUI()
  self.imgFurSyntheticItemBg = self:child("FurSyntheticItem-Bg")
  self.imgIcon = self:child("SyntheticFurItem-Icon")
  self.imgSelect = self:child("SyntheticFurItem-Select")
  self.imgRedDot = self:child("SyntheticFurItem-RedDot")
end

function WidgetSyntheticFurItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgFurSyntheticItemBg, UIEvent.EventWindowClick, function()
    self:onSelect()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SYNTHESIS_SELECTED, function(data)
    if data.id ~= self.data.id then
      self:unSelect()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name == self.data.furId then
      self.imgRedDot:SetVisible(self.data.canSyntheticState == 1)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SYNTHESIS_SELECT_ITEM, function(furId)
    if furId == self.data.furId then
      self:onSelect()
    end
  end)
end

function WidgetSyntheticFurItem:onSelect()
  if not self.selected then
    self.selected = true
    Me:setSynthesisSelectId(self.data.id)
    self.imgSelect:SetVisible(true)
    self:updateUI()
  end
end

function WidgetSyntheticFurItem:onDataChanged(data)
  self.selected = false
  self.data = data
  self:updateUI()
end

function WidgetSyntheticFurItem:updateUI()
  local reward = self.data.rewardParams.reward[1]
  local selectId = Me:getSynthesisSelectId()
  self.selected = selectId == self.data.id
  self.imgSelect:SetVisible(self.selected)
  self.imgIcon:SetImage(reward.icon)
  if self.selected then
    Lib.emitEvent(Event.EVENT_SYNTHESIS_SELECTED, self.data)
  end
  self.imgRedDot:SetVisible(self.data.canSyntheticState == 1)
end

function WidgetSyntheticFurItem:unSelect()
  self.selected = false
  self.imgSelect:SetVisible(false)
end

function WidgetSyntheticFurItem:onDestroy()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.selected = false
  Me:setSynthesisSelectId(0)
end

return WidgetSyntheticFurItem
