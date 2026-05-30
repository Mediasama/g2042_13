local widget_base = require("ui.widget.widget_base")
local WidgetSignRewardItem = Lib.derive(widget_base)

function WidgetSignRewardItem:init()
  widget_base.init(self, "SignRewardItem.json")
  self._allEvent = {}
  self.data = {}
  self:initUI()
  self:initEvent()
end

function WidgetSignRewardItem:initUI()
  self.imgBg = self:child("SignRewardItem-Bg")
  self.imgIcon = self:child("SignRewardItem-Icon")
  self.txtCount = self:child("SignRewardItem-Count")
  self.imgGetImg = self:child("SignRewardItem-Get")
  self.imgGetIcon = self:child("SignRewardItem-Get-Icon")
end

function WidgetSignRewardItem:UpdateUI()
  local signInfo = Me:getSignInfo()
  if signInfo then
    local receive = self.data.id <= (signInfo.index or 0)
    self.imgGetImg:SetVisible(receive)
  else
    self.imgGetImg:SetVisible(false)
  end
  local reward = self.data.rewardParams.reward[1]
  self.imgIcon:SetImage(reward.icon)
  self.txtCount:SetVisible(true)
  if reward.countType == Define.ItemCountType.Count then
    self.txtCount:SetText(reward.count)
  elseif reward.countType == Define.ItemCountType.Time then
    if reward.count ~= -1 then
      self.txtCount:SetText(Lib.getFormatSecondToDH(reward.count))
    elseif reward.count == -1 then
      self.txtCount:SetText("1")
    end
  end
end

function WidgetSignRewardItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventWindowClick, function(_, x, y)
  end)
end

function WidgetSignRewardItem:onDataChanged(data)
  self.data = data
  self:UpdateUI()
end

function WidgetSignRewardItem:onDestroy()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetSignRewardItem
