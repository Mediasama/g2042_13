local TurntableConfig = T(Config, "TurntableConfig")
local WinTurntableRewardDialog = M
local getShopInfo, initSomeData

function initSomeData(self)
  for _, fun in pairs(self._allEvent or {}) do
    fun()
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._allEvent = {}
  self._timer = {}
end

function WinTurntableRewardDialog:init()
  WinBase.init(self, "TurntableRewardDialog.json")
  self:initUI()
  self:initEvent()
end

function WinTurntableRewardDialog:initUI()
  self.imgBg = self:child("TurntableRewardDialog-Bg")
  self.lytMask = self:child("TurntableRewardDialog-mask")
  self.imgOrdinaryBg = self:child("TurntableRewardDialog-Ordinary-Bg")
  self.imgOrdinaryRewardIcon = self:child("TurntableRewardDialog-Ordinary-Reward-Icon")
  self:child("TurntableRewardDialog-Ordinary-Reward-Text"):SetText(Lang:toText("gui_gained"))
  self.imgOrdinarySelect = self:child("TurntableRewardDialog-Ordinary-Select")
  self.txtOrdinaryRewardCount = self:child("TurntableRewardDialog-Ordinary-Reward-Count")
  self:child("TurntableRewardDialog-Ordinary-Title-Text"):SetText(Lang:toText("gui_ordinary"))
  self.imgVipBg = self:child("TurntableRewardDialog-Vip-Bg")
  self.imgVipRewardIcon = self:child("TurntableRewardDialog-Vip-Reward-Icon")
  self.txtVipRewardText = self:child("TurntableRewardDialog-Vip-Reward-Text")
  self.imgVipSelect = self:child("TurntableRewardDialog-Vip-Select")
  self.imgVipTitleBg = self:child("TurntableRewardDialog-Vip-Title-Bg")
  self:child("TurntableRewardDialog-Vip-Title-Text"):SetText(Lang:toText("gui_vip"))
  self.txtVipRewardCount = self:child("TurntableRewardDialog-Vip-Reward-Count")
  self.imgTitleBg = self:child("TurntableRewardDialog-Title-Bg")
  self:child("TurntableRewardDialog-Title-Text"):SetText(Lang:toText("gui_turntable_reward_title"))
  self.imgLeftImg = self:child("TurntableRewardDialog-Left-Img")
  self.imgRightImg = self:child("TurntableRewardDialog-Right-Img")
  self.btnVipBecomeBtn = self:child("TurntableRewardDialog-Vip-become-btn")
  self.btnVipBecomeBtn:SetText(Lang:toText("gui_become_vip"))
end

function WinTurntableRewardDialog:initEvent()
  self:subscribe(self.btnVipBecomeBtn, UIEvent.EventButtonClick, function()
    if Me:checkAuth("privilege_gold") then
      return
    end
    Me:reportEvent(Define.newDesignEventKey.TurntableGetClickVip, {
      turntable_ID = self.sortId
    })
    UI:openWnd("recommendShop", "myplugin/recommend_vip")
    self:onHide()
  end)
  self:subscribe(self.lytMask, UIEvent.EventWindowClick, function()
    self:onHide()
  end)
end

function WinTurntableRewardDialog:subscribeEvent()
end

function getShopInfo(shopName)
  local shop = Shop.Cfg(shopName)
  if not shop then
    Lib.logError("no shop config", data)
    return
  end
  local shopInfo = shop:getShowInfo()
  return shopInfo
end

function WinTurntableRewardDialog:initView(turntableType, sortId)
  self.canClose = false
  local turntableInfo = TurntableConfig:getSettingByTurntableType(turntableType)
  local dailyGoldCoinTurntableInfo = Me:getDailyGoldCoinTurntableInfo()
  self.imgVipSelect:SetVisible(false)
  if turntableInfo and turntableInfo[sortId] and dailyGoldCoinTurntableInfo.alreadyGotItems then
    local isGetAll = false
    for i, v in pairs(dailyGoldCoinTurntableInfo.alreadyGotItems) do
      if v.sortId == sortId then
        isGetAll = v.isGetAll
      end
    end
    self.imgVipBg:SetEnabled(isGetAll)
    self.txtVipRewardText:SetText(Lang:toText(isGetAll and "gui_gained" or "gui_vip_gained"))
    self.imgVipSelect:SetVisible(isGetAll)
    if turntableInfo[sortId].shop1 then
      local shop1Info = getShopInfo(turntableInfo[sortId].shop1)
      if shop1Info then
        self.txtOrdinaryRewardCount:SetText(shop1Info.rewards[1].count)
      end
    end
    if turntableInfo[sortId].shop2 then
      local shop2Info = getShopInfo(turntableInfo[sortId].shop2)
      if shop2Info then
        self.txtVipRewardCount:SetText(shop2Info.rewards[1].count)
      end
    end
  end
  local isVip = Me:checkAuth("privilege_gold")
  self.btnVipBecomeBtn:SetVisible(not isVip)
  self._timer[#self._timer + 1] = World.Timer(20, function()
    self.canClose = true
  end)
end

function WinTurntableRewardDialog:onHide()
  if self.canClose then
    UI:closeWnd("turntableRewardDialog")
  end
end

function WinTurntableRewardDialog:onShow(isShow, turntableType, sortId)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("turntableRewardDialog", turntableType, sortId)
    else
      self:updateViewInfo(turntableType, sortId)
    end
  else
    self:onHide()
  end
end

function WinTurntableRewardDialog:updateViewInfo(turntableType, sortId)
  self.sortId = sortId
  self:initView(turntableType, sortId)
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.GoldCoinTurntable, 0)
end

function WinTurntableRewardDialog:onOpen(turntableType, sortId)
  self.type = turntableType
  initSomeData(self)
  self:subscribeEvent()
  self:updateViewInfo(turntableType, sortId)
end

function WinTurntableRewardDialog:onClose()
  initSomeData(self)
  Me:showCacheTriggerShop()
end

return WinTurntableRewardDialog
