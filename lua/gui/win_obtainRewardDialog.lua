local WinObtainRewardDialog = M
local UIAnimationManager = T(UILib, "UIAnimationManager")
local FragmentConfig = T(Config, "FragmentConfig")
local DEFINE_ACTOR_NAME = "g2042_gold.actor"
local DEFAULT_ACTOR_CLOSE_TIME = 25
local DEFINE_ACTOR_SIZE = {
  width = {1, 0},
  height = {0.5, 0}
}
local ChipNumberDesc = {
  "A",
  "B",
  "C",
  "D"
}
local ActorAnimConfig = {
  ["g2042_gold.actor"] = {
    open = "open",
    idle = "idle",
    close = "close",
    closeTime = DEFAULT_ACTOR_CLOSE_TIME
  },
  ["g2042_pizzabox.actor"] = {
    open = nil,
    idle = "idle",
    close = "close",
    closeTime = 20
  },
  ["g2042_fruitbox.actor"] = {
    open = nil,
    idle = "idle",
    close = "close",
    closeTime = 20
  },
  ["g2042_furbox.actor"] = {
    open = nil,
    idle = "idle",
    close = "close",
    closeTime = 20
  }
}
local ActorState = {
  Open = 1,
  Idle = 2,
  Close = 3
}
local RewardShowType = {
  Actor = 1,
  Image = 2,
  FurFragment = 3
}

function WinObtainRewardDialog:init()
  WinBase.init(self, "ObtainRewardDialog.json")
  self:initUI()
  self:initEvent()
end

function WinObtainRewardDialog:initUI()
  self.imgBg = self:child("ObtainRewardDialog-Bg")
  self.txtCountText = self:child("ObtainRewardDialog-Count-Text")
  self.imgLightEffect = self:child("ObtainRewardDialog-Light-Effect")
  self.actorRewardActorWnd = self:child("ObtainRewardDialog-Reward-ActorWnd")
  self.imgRewardIcon = self:child("ObtainRewardDialog-Reward-Icon")
  self.lyFragmentContent = self:child("ObtainRewardDialog-Fragment-Layout")
  self.imgFragmentIcon = self:child("ObtainRewardDialog-Fragment-Icon")
  self.txtFragmentNumber = self:child("ObtainRewardDialog-Fragment-Number")
  self.imgFragmentBg = self:child("ObtainRewardDialog-Fragment-Bg")
  self.imgFragmentMask = self:child("ObtainRewardDialog-Fragment-Mask")
end

function WinObtainRewardDialog:initEvent()
  self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    if not self:isNoneReward() then
      self:ShowNextItem()
    else
      UI:closeWnd(self)
    end
  end)
end

function WinObtainRewardDialog:subscribeEvent()
end

function WinObtainRewardDialog:isNoneReward()
  if self.rewardList == nil or #self.rewardList == 0 then
    return true
  end
  return false
end

function WinObtainRewardDialog:initView(rewardList, boxActorName)
  self.showRewardIndex = 0
  self.rewardList = rewardList or {}
  self.boxActorName = boxActorName
  if rewardList == nil or #rewardList == 0 then
    return
  end
  self.actorRewardActorWnd:SetClipChild(false)
  self.imgRewardIcon:SetVisible(false)
  self.lyFragmentContent:SetVisible(false)
  self.imgBg:SetTouchable(false)
  self.txtCountText:SetVisible(false)
  Me:lightTimer("ShowObtainRewardItemTimer", 3, function()
    self.imgBg:SetTouchable(true)
    self:ShowItem()
  end)
end

function WinObtainRewardDialog:onHide()
  UI:closeWnd("obtainRewardDialog")
end

function WinObtainRewardDialog:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("obtainRewardDialog")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinObtainRewardDialog:onOpen(rewardList, boxActorName)
  self._allEvent = {}
  self._animList = {}
  self._timer = {}
  self:subscribeEvent()
  if rewardList and rewardList.obtainRewardDialog_rewardList then
    rewardList = rewardList.obtainRewardDialog_rewardList
  end
  self:initView(rewardList, boxActorName)
end

function WinObtainRewardDialog:onClose()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self._allEvent = {}
  self:ClearTimer()
  self:ClearAnim()
end

function WinObtainRewardDialog:ClearTimer()
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._timer = {}
end

function WinObtainRewardDialog:ClearAnim()
  for _, anim in pairs(self._animList) do
    UIAnimationManager:stop(anim)
    self.ani = nil
  end
  self._animList = {}
end

function WinObtainRewardDialog:GetShowRewardData()
  local showRewardData = {}
  if self.boxActorName then
    self.showType = RewardShowType.Actor
    showRewardData.actorName = self.boxActorName
    self.boxActorName = nil
  else
    self.showRewardIndex = self.showRewardIndex + 1
    local rewardData = self.rewardList[self.showRewardIndex]
    Lib.pv(rewardData)
    if rewardData then
      if rewardData.event then
        if rewardData.type == "Coin" then
          if rewardData.name == "gold" then
            self.showType = RewardShowType.Actor
            showRewardData.actorName = "g2042_gold.actor"
          end
        elseif rewardData.type == "Event" and rewardData.event == "ADD_NEW_FRAGMENT" then
          self.showType = RewardShowType.FurFragment
          showRewardData.image = FragmentConfig:getFragmentIcon(rewardData.subKey)
          showRewardData.number = FragmentConfig:getFragmentNumber(rewardData.subKey)
          showRewardData.name = rewardData.name
          showRewardData.fragmentId = rewardData.subKey
        end
        showRewardData.count = rewardData.count
      else
        local rewardData = self.rewardList[self.showRewardIndex]
        if rewardData then
          if rewardData.actorName then
            self.showType = RewardShowType.Actor
            showRewardData.actorName = rewardData.actorName
          elseif rewardData.image then
            self.showType = RewardShowType.Image
            showRewardData.image = rewardData.image
          elseif rewardData.fragmentId then
            self.showType = RewardShowType.FurFragment
            showRewardData.image = FragmentConfig:getFragmentIcon(rewardData.fragmentId)
            showRewardData.number = FragmentConfig:getFragmentNumber(rewardData.subKey)
            showRewardData.name = rewardData.name
          end
          showRewardData.count = rewardData.count
        end
      end
    end
  end
  return showRewardData
end

function WinObtainRewardDialog:SetActorState(actorWnd, actorState)
  if actorWnd == nil then
    return
  end
  local actorAnimConfig = ActorAnimConfig[self.actorName]
  if actorAnimConfig then
    local animName
    if actorState == ActorState.Open then
      animName = actorAnimConfig.open
      if animName == nil then
        self:SetActorState(actorWnd, ActorState.Idle)
        return
      else
        self._timer[#self._timer + 1] = Me:lightTimer("RewardActorIdleTimer", 20, function()
          self:SetActorState(actorWnd, ActorState.Idle)
        end)
      end
    elseif actorState == ActorState.Idle then
      animName = actorAnimConfig.idle
    elseif actorState == ActorState.Close then
      animName = actorAnimConfig.close
      if self.actorName == DEFINE_ACTOR_NAME then
        UIAnimationManager:play(actorWnd, "obtainRewardActorScale")
      end
    end
    if animName then
      actorWnd:SetSkillName(animName)
    end
  end
end

function WinObtainRewardDialog:ResetActorWndSize()
  if self.actorRewardActorWnd then
    local size = DEFINE_ACTOR_SIZE
    self.actorRewardActorWnd:SetWidth(size.width)
    self.actorRewardActorWnd:SetHeight(size.height)
  end
end

function WinObtainRewardDialog:GetCloseTime()
  local actorAnimConfig = ActorAnimConfig[self.actorName]
  if actorAnimConfig then
    return actorAnimConfig.closeTime or DEFAULT_ACTOR_CLOSE_TIME
  end
  return DEFAULT_ACTOR_CLOSE_TIME
end

function WinObtainRewardDialog:ShowItem()
  self:ClearAnim()
  self.txtCountText:SetVisible(true)
  local showRewardData = self:GetShowRewardData()
  if self.showType == RewardShowType.Actor then
    self.imgRewardIcon:SetVisible(false)
    self.lyFragmentContent:SetVisible(false)
    local actorName = showRewardData.actorName
    if actorName == nil or string.len(actorName) <= 0 then
      return
    end
    self.actorName = actorName
    self:ResetActorWndSize()
    self.actorRewardActorWnd:SetVisible(true)
    self.actorRewardActorWnd:SetActor1(actorName)
    self.txtCountText:SetText(showRewardData.count)
    self:SetActorState(self.actorRewardActorWnd, ActorState.Open)
  elseif self.showType == RewardShowType.Image then
    self.actorRewardActorWnd:SetVisible(false)
    self.lyFragmentContent:SetVisible(false)
    self.imgRewardIcon:SetVisible(true)
    self.imgRewardIcon:SetImage(showRewardData.image)
    self.txtCountText:SetText(showRewardData.count or "")
  elseif self.showType == RewardShowType.FurFragment then
    self.actorRewardActorWnd:SetVisible(false)
    self.imgRewardIcon:SetVisible(false)
    self.lyFragmentContent:SetVisible(true)
    self.imgFragmentIcon:SetImage(showRewardData.image)
    self.txtCountText:SetText(showRewardData.name or "")
    self.txtFragmentNumber:SetText(ChipNumberDesc[tonumber(showRewardData.number)])
    self._animList[#self._animList + 1] = UIAnimationManager:play(self.lyFragmentContent, "obtainRewardFragmentScale")
    local imgNameCfg = FragmentConfig:getFragmentBgAndMaskName(showRewardData.fragmentId)
    if imgNameCfg then
      self.imgFragmentBg:SetImage(imgNameCfg.rewardBg)
      self.imgFragmentMask:SetImage(imgNameCfg.mask)
    end
  end
  self._animList[#self._animList + 1] = UIAnimationManager:play(self.txtCountText, "obtainRewardTxtScale")
end

function WinObtainRewardDialog:ShowNextItem()
  self.imgBg:SetTouchable(false)
  self:ClearTimer()
  local closeTime = 0
  if self.showType == RewardShowType.Actor then
    self:SetActorState(self.actorRewardActorWnd, ActorState.Close)
    self.txtCountText:SetVisible(false)
    closeTime = self:GetCloseTime()
  end
  self._timer[#self._timer + 1] = Me:lightTimer("hideRewardActorTimer", closeTime, function()
    if self.showRewardIndex >= #self.rewardList then
      UI:closeWnd(self)
    else
      self:ShowItem()
      self.imgBg:SetTouchable(true)
    end
  end)
end

return WinObtainRewardDialog
