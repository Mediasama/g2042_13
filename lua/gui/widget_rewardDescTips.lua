local widget_base = require("ui.widget.widget_base")
local WidgetRewardDescTips = Lib.derive(widget_base)
local MAX_WIDTH = 450
local MIN_HEIGHT = 250
local ICON_WIDTH = 113
local ICON_HEIGHT = 113
local EDGE_WIDTH = 50

function WidgetRewardDescTips:init()
  widget_base.init(self, "RewardDescTips.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetRewardDescTips:initUI()
  self.imgBg = self:child("RewardDescTips-Bg")
  self.imgRewardBg = self:child("RewardDescTips-Reward-Bg")
  self.imgRewardIcon = self:child("RewardDescTips-Reward-Icon")
  self.txtRewardName = self:child("RewardDescTips-Reward-Name")
  self.txtRewardDesc = self:child("RewardDescTips-Reward-Desc")
end

function WidgetRewardDescTips:initEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SET_REWARD_TIPS_DISPLAY, function(param)
    if param.rewardData then
      self:root():SetVisible(true)
      self:UpdateUI(param.rewardData)
      local w = self.imgBg:GetPixelSize().x
      local h = self.imgBg:GetPixelSize().y
      self.imgBg:SetXPosition({
        0,
        param.x - w
      })
      self.imgBg:SetYPosition({
        0,
        param.y - h
      })
    end
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self:root(), UIEvent.EventWindowTouchUp, function()
    self:root():SetVisible(false)
  end)
end

function WidgetRewardDescTips:UpdateUI(rewardData)
  local reward = rewardData.rewardParams.reward[1]
  self.imgRewardIcon:SetImage(reward.icon)
  self.txtRewardName:SetText(reward.showNameTxt)
  self.txtRewardDesc:SetText(rewardData.describe)
  local textLen = self.txtRewardDesc:GetFont():GetTextExtent(rewardData.describe, 1.0)
  local nameTextLen = self.txtRewardName:GetFont():GetTextExtent(reward.showNameTxt, 1.0)
  local minWidth = nameTextLen + ICON_WIDTH + EDGE_WIDTH
  local widgetWidth = 0
  if textLen > MAX_WIDTH then
    widgetWidth = MAX_WIDTH + EDGE_WIDTH
  elseif textLen < minWidth then
    widgetWidth = minWidth
  end
  local textHeight = self.txtRewardDesc:GetTextHeight()
  local widgetHeight = textHeight + ICON_HEIGHT + EDGE_WIDTH
  if widgetHeight < MIN_HEIGHT then
    widgetHeight = MIN_HEIGHT
  end
  self.imgBg:SetWidth({0, widgetWidth})
  self.imgBg:SetHeight({0, widgetHeight})
end

function WidgetRewardDescTips:onDestroy()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetRewardDescTips
