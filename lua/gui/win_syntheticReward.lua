local WinSyntheticReward = M

function WinSyntheticReward:init()
  WinBase.init(self, "SyntheticReward.json")
  self:initUI()
  self:initEvent()
end

function WinSyntheticReward:initUI()
  self.imgBg = self:child("SyntheticReward-Bg")
  self.imgBgEmoji = self:child("SyntheticReward-Bg-Emoji")
  self.txtCountText = self:child("SyntheticReward-Count-Text")
  self.imgRewardIcon = self:child("SyntheticReward-Reward-Icon")
  self.imgEffect1 = self:child("SyntheticReward-Effect1")
end

function WinSyntheticReward:initEvent()
  self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    UI:closeWnd(self)
  end)
end

function WinSyntheticReward:subscribeEvent()
end

function WinSyntheticReward:initView(rewardData)
  self.imgEffect1:PlayEffect1("g2042_box_light_open.effect")
  self.txtCountText:SetText(rewardData.count)
  self.imgRewardIcon:SetImage(rewardData.icon)
end

function WinSyntheticReward:onHide()
  UI:closeWnd("syntheticReward")
end

function WinSyntheticReward:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("syntheticReward")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinSyntheticReward:onOpen(rewardData)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(rewardData)
end

function WinSyntheticReward:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinSyntheticReward
