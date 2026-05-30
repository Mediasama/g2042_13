local WinRecommendShop = M
local RewardPos = {
  {175},
  {100, 250},
  {
    25,
    175,
    325
  }
}

function WinRecommendShop:init()
  WinBase.init(self, "RecommendShop.json")
  self:initUI()
  self:initEvent()
  self:root():addMoneyWidget()
  self:root():SetLevel(28)
end

function WinRecommendShop:initUI()
  self.imgMask = self:child("RecommendShop-Mask")
  self.imgBg = self:child("RecommendShop-Bg")
  self.imgContentBg = self:child("RecommendShop-Content-Bg")
  self.txtValueText = self:child("RecommendShop-Value-Text")
  self.txtRewardTitleText = self:child("RecommendShop-Reward-Title-Text")
  self.lytRewardContent = self:child("RecommendShop-Reward-Content")
  self.txtBottomTips = self:child("RecommendShop-Bottom-Tips")
  self.btnBuyBtn = self:child("RecommendShop-Buy-Btn")
  self.imgCurrencyIcon = self:child("RecommendShop-Currency-Icon")
  self.txtCurrencyPrice = self:child("RecommendShop-Currency-Price")
  self.imgAdvertisingImg = self:child("RecommendShop-Advertising-Img")
  self.btnCloseBtn = self:child("RecommendShop-Close-Btn")
  self.rewardItems = {}
end

function WinRecommendShop:initEvent()
  self:subscribe(self.btnBuyBtn, UIEvent.EventButtonClick, function()
    if self.shopName then
      Shop.DoBuy(self.shopName)
      Me:reportEvent(Define.newDesignEventKey.AdvertClick, {
        advert_trigger = self.shopName
      })
    end
  end)
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinRecommendShop:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if self.shopName == packet.name then
      UI:closeWnd(self)
      Me:reportEvent(Define.newDesignEventKey.AdvertBuy, {
        advert_trigger = self.shopName
      })
    end
  end)
end

function WinRecommendShop:initView(shopName)
  local shopCfg = Shop.Cfg(shopName)
  local showInfo = shopCfg:getShowInfo()
  self.shopName = shopName
  self.rewardItems = {}
  self.shopCfg = shopCfg
  self.imgCurrencyIcon:SetImage(showInfo.price[1].icon)
  self.txtCurrencyPrice:SetText(showInfo.price[1].count)
  local shopDisplay = showInfo.shopDisplay
  if shopDisplay then
    self.imgAdvertisingImg:SetImage(shopDisplay.advertisingImg)
    self.txtValueText:SetText(Lang:toText(shopDisplay.valueDesc))
    self.txtRewardTitleText:SetText(Lang:toText(shopDisplay.rewardTitle))
    self.txtBottomTips:SetText(Lang:toText(shopDisplay.bottomTips))
  end
  self:setRewardData(showInfo)
end

function WinRecommendShop:setRewardData(showInfo)
  if showInfo then
    local rewards = showInfo.rewards
    local rewardCount = #rewards
    local posCfg = RewardPos[rewardCount]
    for i = 1, rewardCount do
      local rewardData = rewards[i]
      if rewardData then
        local item = UIMgr:new_widget("recommendRewardItem")
        self.lytRewardContent:AddChildWindow(item)
        item:SetXPosition({
          0,
          posCfg[i]
        })
        item:invoke("initItem", rewardData)
        self.rewardItems[i] = item
      end
    end
  end
end

function WinRecommendShop:onHide()
  UI:closeWnd("recommendShop")
end

function WinRecommendShop:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("recommendShop")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinRecommendShop:onOpen(shopName)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(shopName)
end

function WinRecommendShop:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  for _, item in pairs(self.rewardItems) do
    item:invoke("destroy")
    self.lytRewardContent:RemoveChildWindow1(item)
  end
  self.rewardItems = {}
  Me:showCacheTriggerShop()
end

return WinRecommendShop
