local MonthlySignConfig = T(Config, "MonthlySignConfig")
local WinSignInRewardDialog = M

function WinSignInRewardDialog:init()
  WinBase.init(self, "SignInRewardDialog.json")
  self:initUI()
  self:initEvent()
end

function WinSignInRewardDialog:initUI()
  self.imgBg = self:child("SignInRewardDialog-Bg")
  self.imgRewardBg = self:child("SignInRewardDialog-Reward-Bg")
  self.imgRewardItemBg = self:child("SignInRewardDialog-Reward-Item-Bg")
  self.imgRewardIcon = self:child("SignInRewardDialog-Reward-Icon")
  self.txtRewardCount = self:child("SignInRewardDialog-Reward-Count")
  self.txtClickTips = self:child("SignInRewardDialog-Click-Tips")
  self.txtClickTips:SetText(Lang:toText("gui_sign_reward_click_tips"))
end

function WinSignInRewardDialog:initEvent()
  self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    UI:closeWnd(self)
  end)
end

function WinSignInRewardDialog:subscribeEvent()
end

function WinSignInRewardDialog:initView(month)
  local signInfo = Me:getSignInfo() or {}
  if signInfo then
    local signData = MonthlySignConfig:getCfgByMonthAndId(month, signInfo.index)
    if signData then
      local reward = signData.rewardParams.reward[1]
      self.imgRewardIcon:SetImage(reward.icon)
      self.txtRewardCount:SetVisible(reward.count > 0)
      if reward.countType == Define.ItemCountType.Count then
        self.txtRewardCount:SetText(reward.count)
      elseif reward.countType == Define.ItemCountType.Time then
        self.txtRewardCount:SetText(Lib.getFormatSecondToDH(reward.count))
      end
    end
  end
end

function WinSignInRewardDialog:onHide()
  UI:closeWnd("signInRewardDialog")
end

function WinSignInRewardDialog:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("signInRewardDialog")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinSignInRewardDialog:onOpen(month)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(month)
end

function WinSignInRewardDialog:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinSignInRewardDialog
