local LuaTimer = T(Lib, "LuaTimer")
local UIAnimationManager = T(UILib, "UIAnimationManager")
local PetConfig = T(Config, "PetConfig")
local WinPetEvolveDialog = M
local updateActorWnd, evolve, toggleEffectVisible, initSomeData

function WinPetEvolveDialog:init()
  WinBase.init(self, "PetEvolveDialog.json")
  self:initUI()
  self:initEvent()
end

function WinPetEvolveDialog:initUI()
  self.imgBg = self:child("PetEvolveDialog-Bg")
  self.actorActorWnd = self:child("PetEvolveDialog-ActorWnd")
  self.lytEffectBg = self:child("PetEvolveDialog-Effect-Bg")
  self.lytLightEffectBg = self:child("PetEvolveDialog-Light-Effect")
  self.txtClickTipsText = self:child("PetEvolveDialog-Click-Tips-Text")
  self.btnPetEvolveDialogClose = self:child("PetEvolveDialog-Close")
  self.btnPetEvolveDialogClose:SetText(Lang:toText("gui_lang_close"))
  self.txtClickTipsText:SetText(Lang:toText("gui_pet_evolve_click_tips"))
  self.lytRewardContent = self:child("PetEvolveDialog-Reward-Content")
  self.txtRewardCount = self:child("PetEvolveDialog-Reward-Count")
  self.txtRewardIcon = self:child("PetEvolveDialog-RewardIcon")
end

function WinPetEvolveDialog:initEvent()
  self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    if self.touch2Evolve then
      if self.uiSoundId then
        Me:stopSound(self.uiSoundId)
        self.uiSoundId = nil
      end
      if World.cfg.petEvolvingSound then
        self.evolvingSoundId = Me:playSound(World.cfg.petEvolvingSound)
      end
      evolve(self)
    end
  end)
  self:subscribe(self.lytLightEffectBg, UIEvent.EventWindowClick, function()
    self:onHide()
  end)
end

function WinPetEvolveDialog:subscribeEvent()
end

function WinPetEvolveDialog:ShowTips(tipsNode)
  self:ClearAnim()
  if tipsNode then
    tipsNode:SetVisible(true)
    self.ani = UIAnimationManager:play(tipsNode, "petHatchingTipsAnim")
  end
end

function WinPetEvolveDialog:HideTips(tipsNode)
  self:ClearAnim()
  if tipsNode then
    tipsNode:SetVisible(false)
  end
end

function WinPetEvolveDialog:ClearAnim()
  if self.ani then
    UIAnimationManager:stop(self.ani)
    self.ani = nil
  end
end

function toggleEffectVisible(self, visible, quality)
  if visible and quality then
    local effect = "g2042_pet_evolve_5.effect"
    self.lytEffectBg:SetEffectName(effect)
  end
  self.lytEffectBg:SetVisible(visible)
end

function evolve(self)
  self:HideTips(self.txtClickTipsText)
  self.touch2Evolve = nil
  updateActorWnd(self, self.oldPetData.actorName, self.oldPetData.skinName, "evolve")
  local sTime = os.time()
  toggleEffectVisible(self, true, self.newPetData.quality)
  self._timer[#self._timer + 1] = Me:lightTimer("evolveTimer", 10, function()
    if os.time() - sTime <= 1 then
      return true
    end
    self._timer[#self._timer + 1] = Me:lightTimer("evolveEffectEnd", 10, function()
      updateActorWnd(self, self.newPetData.actorName, self.newPetData.skinName, "pose_idle")
      self.lytEffectBg:SetAlwaysOnTop(true)
      self.actorActorWnd:SetAlwaysOnTop(false)
      self._timer[#self._timer + 1] = Me:lightTimer("toggleEffectVisible", 15, function()
        updateActorWnd(self, self.newPetData.actorName, self.newPetData.skinName, "pose")
        self.actorActorWnd:SetAlwaysOnTop(true)
        self.lytEffectBg:SetAlwaysOnTop(false)
        toggleEffectVisible(self, false)
        self.lytLightEffectBg:SetEffectName("g2042_choudan_bglight_" .. self.newPetData.quality .. ".effect")
        self.lytLightEffectBg:SetVisible(true)
        self.lytRewardContent:SetVisible(true)
        self._timer[#self._timer + 1] = Me:lightTimer("toggleActorState", 60, function()
          Me:playSound(World.cfg.GetPetSound)
          self.btnPetEvolveDialogClose:SetVisible(true)
          self.lytLightEffectBg:SetTouchable(true)
          updateActorWnd(self, self.newPetData.actorName, self.newPetData.skinName, "idle")
        end)
      end)
    end)
  end)
end

function updateActorWnd(self, actorName, skinName, action)
  if actorName ~= nil then
    self.actorActorWnd:SetActor1(actorName, action or "idle")
    self.actorActorWnd:SetRotateY(-30)
  end
  if skinName then
    for k, v in pairs(skinName) do
      self.actorActorWnd:UseBodyPart(k, v)
    end
  end
end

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

function WinPetEvolveDialog:setRewardUIData()
  local pet = Me:getPetDataByPetId(Me:getCurCarryPetId())
  local petCfg = PetConfig:getCfgById(pet.cfgId)
  local rewardGold = petCfg["evolutionGold" .. pet.level]
  if rewardGold then
    self.txtRewardIcon:SetVisible(true)
    self.txtRewardCount:SetVisible(true)
    self.txtRewardCount:SetText("+" .. rewardGold)
  end
  self.rewardGold = rewardGold
  Me:setPetStatusAddGold(rewardGold)
end

function WinPetEvolveDialog:initView()
  updateActorWnd(self, self.oldPetData.actorName, self.oldPetData.skinName, "idle")
  toggleEffectVisible(self, false)
  self.imgBg:SetTouchable(true)
  self.btnPetEvolveDialogClose:SetVisible(false)
  self.lytLightEffectBg:SetTouchable(false)
  self.lytLightEffectBg:SetVisible(false)
  self.actorActorWnd:SetTouchable(false)
  self.lytRewardContent:SetVisible(false)
  self.txtRewardIcon:SetVisible(false)
  self.txtRewardCount:SetVisible(false)
  self:ShowTips(self.txtClickTipsText)
  self:setRewardUIData()
end

function WinPetEvolveDialog:onHide()
  UI:closeWnd("petEvolveDialog")
end

function WinPetEvolveDialog:onOpen(newPetData, oldPetData)
  initSomeData(self)
  self.touch2Evolve = true
  self.newPetData = newPetData or {}
  self.oldPetData = oldPetData or {}
  self:subscribeEvent()
  self:initView()
  if World.cfg.petEvolveUiSound then
    Me:stopGameBgm()
    self.uiSoundId = Me:playSound(World.cfg.petEvolveUiSound)
  end
end

function WinPetEvolveDialog:onClose()
  initSomeData(self)
  self.touch2Evolve = nil
  self.actorName = nil
  self.skinName = nil
  self:ClearAnim()
  self.actorActorWnd:SetActor1("")
  self.lytEffectBg:SetVisible(false)
  self.lytEffectBg:SetEffectName("")
  Me:petPlayAction("pose_1", -1)
  if self.uiSoundId then
    Me:stopSound(self.uiSoundId)
    self.uiSoundId = nil
  end
  if self.evolvingSoundId then
    Me:stopSound(self.evolvingSoundId)
    self.evolvingSoundId = nil
  end
  Me:playGameBgm()
  if self.rewardGold then
    Me:syncPetHeadInfo(nil, Define.PetHeadInfo.AddGold)
    self.rewardGold = nil
  end
end

return WinPetEvolveDialog
