local widget_base = require("ui.widget.widget_base")
local WidgetRecommendRewardItem = Lib.derive(widget_base)

function WidgetRecommendRewardItem:init()
  widget_base.init(self, "RecommendRewardItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetRecommendRewardItem:initUI()
  self.imgBg = self:child("RecommendRewardItem-Bg")
  self.imgFrame = self:child("RecommendRewardItem-Frame")
  self.imgRewardIcon = self:child("RecommendRewardItem-Reward-Icon")
end

function WidgetRecommendRewardItem:initEvent()
end

function WidgetRecommendRewardItem:initItem(rewardData)
  self.imgRewardIcon:SetImage(rewardData.icon)
  self.imgFrame:SetImage(rewardData.frameImg)
  self.imgBg:SetImage(rewardData.bg)
end

return WidgetRecommendRewardItem
