local LuaTimer = T(Lib, "LuaTimer")
local UIAnimationManager = T(UILib, "UIAnimationManager")
local WinPetHatchingDialog = M
local updateActorWnd, hatch, showAttribute, showPet
local PetConfig = T(Config, "PetConfig")
local locate = {
  Lu = 4,
  Ld = 3,
  Ru = 2,
  Rd = 1
}
local locateTitle = {
  [locate.Lu] = "gui_pet_bag_info_varieties_title",
  [locate.Ld] = "gui_pet_bag_info_Race_title",
  [locate.Ru] = "gui_pet_bag_info_rarity_title",
  [locate.Rd] = "gui_pet_bag_info_skill_title"
}
local locateContents = {
  [locate.Lu] = function(self)
    self.lytAttribute.attribute[locate.Lu].contents:SetText(Lang:toText(self.petData.name))
  end,
  [locate.Ld] = function(self)
    self.lytAttribute.attribute[locate.Ld].contents:SetText(Lang:toText(self.petData.race))
  end,
  [locate.Ru] = function(self)
    self.lytAttribute.attribute[locate.Ru].contents:SetText(Lang:toText(Define.PetQualityLang[self.petData.quality]))
  end,
  [locate.Rd] = function(self)
    local skillIcons = {}
    local skillStatus = PetConfig:getPetSkillStatus(self.petData.cfgId, 5)
    for _, skill in pairs(skillStatus or {}) do
      local skillInfo = PetConfig:getPetSkillInfo(skill.skillId)
      if skillInfo then
        table.insert(skillIcons, skillInfo.notUnlockIcon)
      end
    end
    self:child("skillItems"):invoke("updateView", skillIcons)
  end
}

local function initAttributeChild(self)
  local attribute = {}
  for k, v in pairs(locate) do
    attribute[v] = {
      box = self:child(k .. "Box"),
      effect = self:child(k .. "Effect"),
      title = self:child(k .. "Title"),
      contents = self:child(k .. "Contents")
    }
    attribute[v].title:SetText(Lang:toText(locateTitle[v]))
    if v == locate.Rd then
      attribute[v].contents:addSkillItemsWidget()
    end
  end
  return attribute
end

local function showPetIdle(self)
  self.imgChouDanEffect:SetEffectName("g2042_choudan_bg_" .. self.petData.quality .. ".effect")
  self.imgChouDanLightEffect:SetEffectName("g2042_choudan_bglight_" .. self.petData.quality .. ".effect")
  self.imgChouDanEffect:SetVisible(true)
  self.imgChouDanLightEffect:SetVisible(true)
  self.btnSkip:SetVisible(false)
  if self.petData.quality == Define.PetQuality.orange then
    Me:sendTopWorldCommonTips({
      "gui_new_orange_pet",
      Me.name,
      self.eggData.shopDisplay and self.eggData.shopDisplay.name or "",
      self.petData.name
    })
  end
  updateActorWnd(self, self.petData.actorName, self.petData.skinName, "idle")
  showAttribute(self)
  self._timer[#self._timer + 1] = Me:lightTimer("afterPlayPoseAction", 50, function()
    Me:playSound(World.cfg.GetPetSound)
    self.imgBg:SetTouchable(true)
    self:ShowTips(self.txtClose)
  end)
end

function WinPetHatchingDialog:skipAnimation()
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._timer = {}
  self:HideTips(self.txtClickTipsText)
  self.touch2Hatch = nil
  showPetIdle(self)
  if not self.showIdle then
    self.actorActorWnd:SetActorScale(1.5)
  end
end

function WinPetHatchingDialog:init()
  WinBase.init(self, "PetHatchingDialog.json")
  self:initUI()
  self:initEvent()
end

function WinPetHatchingDialog:initUI()
  self.imgBg = self:child("PetHatchingDialog-Bg")
  self.actorActorWnd = self:child("PetHatchingDialog-ActorWnd")
  self.lytEffectBg = self:child("PetHatchingDialog-Effect-Bg")
  self.imgChouDanEffect = self:child("choudan-effect")
  self.imgChouDanLightEffect = self:child("choudan-light-effect")
  self.lytAttribute = {
    root = self:child("Attribute"),
    attribute = initAttributeChild(self)
  }
  self.txtClose = self:child("Close")
  self.txtClose:SetText(Lang:toText("gui_lang_close"))
  self.txtClose:SetVisible(false)
  self.txtClickTipsText = self:child("PetHatchingDialog-Click-Tips_Text")
  self.txtClickTipsText:SetText(Lang:toText("gui_pet_hatching_click_tips"))
  self.txtClickTipsText:SetVisible(true)
  self.btnSkip = self:child("PetHatchingDialog-Skip")
  self.btnSkip:SetText(Lang:toText("gui_pet_hatching_skip"))
end

function WinPetHatchingDialog:initEvent()
  self:subscribe(self.btnSkip, UIEvent.EventButtonClick, function()
    self:skipAnimation()
  end)
end

function WinPetHatchingDialog:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    if self.touch2Hatch then
      if World.cfg.petHatchingSound then
        self.hatchSoundId = Me:playSound(World.cfg.petHatchingSound)
      end
      hatch(self)
    else
      self:onHide()
    end
  end)
end

function WinPetHatchingDialog:ShowTips(tipsNode)
  self:ClearAnim()
  if tipsNode then
    tipsNode:SetVisible(true)
    self.ani = UIAnimationManager:play(tipsNode, "petHatchingTipsAnim")
  end
end

function WinPetHatchingDialog:HideTips(tipsNode)
  self:ClearAnim()
  if tipsNode then
    tipsNode:SetVisible(false)
  end
end

function WinPetHatchingDialog:ClearAnim()
  if self.ani then
    UIAnimationManager:stop(self.ani)
    self.ani = nil
  end
end

function showAttribute(self, disableTimer)
  self.lytAttribute.root:SetVisible(true)
  local attribute = self.lytAttribute.attribute
  
  local function updateAttribute(index)
    attribute[index].box:SetVisible(true)
    locateContents[index](self)
  end
  
  for k, v in pairs(locate) do
    attribute[v].box:SetVisible(false)
    attribute[v].effect:PlayEffect()
    if disableTimer then
      updateAttribute(v)
    else
      self._timer[#self._timer + 1] = Me:lightTimer("showAttribute:" .. k, 20, function()
        updateAttribute(v)
      end)
    end
  end
end

function showPet(self)
  self.lytEffectBg:SetVisible(true)
  self.lytEffectBg:SetEffectName("g2042_choudan_boom_1.effect")
  self._timer[#self._timer + 1] = Me:lightTimer("hatchingEffectEnd", 10, function()
    self.showIdle = true
    updateActorWnd(self, self.petData.actorName, self.petData.skinName, "pose")
    self.actorActorWnd:SetActorScale(0.5)
    self.imgChouDanEffect:SetEffectName("g2042_choudan_bg_" .. self.petData.quality .. ".effect")
    self.imgChouDanLightEffect:SetEffectName("g2042_choudan_bglight_" .. self.petData.quality .. ".effect")
    self.imgChouDanEffect:SetVisible(true)
    self.imgChouDanLightEffect:SetVisible(true)
    self._timer[#self._timer + 1] = Me:lightTimer("afterPlayPoseAction", 40, function()
      showPetIdle(self)
      self.actorActorWnd:SetActorScale(0.5)
    end)
  end)
end

function hatch(self)
  self:HideTips(self.txtClickTipsText)
  self.touch2Hatch = nil
  self.imgBg:SetTouchable(false)
  updateActorWnd(self, self.eggData.actorName, self.eggData.skin, "hatch")
  self.actorActorWnd:SetActorScale(0.5)
  local sTime = os.time()
  self._timer[#self._timer + 1] = Me:lightTimer("hatchingTimer", 10, function()
    if os.time() - sTime <= 4 then
      return true
    end
    showPet(self)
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

function WinPetHatchingDialog:resetEventAndTimer()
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

function WinPetHatchingDialog:getPetData(petId)
  local actorName = ""
  local quality = 0
  local skinName = {}
  local name = ""
  local race = ""
  local pet = Me:getPetDataByPetId(petId or Me:getCurCarryPetId())
  if pet then
    local petInfo = PetConfig:getCfgById(pet.cfgId)
    race = petInfo.race
    name = petInfo.name
    actorName, skinName = PetConfig:getActorAndSkin(pet.cfgId, pet.level)
    quality = PetConfig:getQualityById(pet.cfgId)
  else
    return
  end
  local petData = {
    actorName = actorName,
    skinName = skinName,
    quality = quality,
    name = name,
    race = race,
    cfgId = pet.cfgId
  }
  return petData
end

function WinPetHatchingDialog:initView()
  self.showIdle = false
  self.lytAttribute.root:SetVisible(false)
  self.imgChouDanEffect:SetVisible(false)
  self.imgChouDanLightEffect:SetVisible(false)
  self.txtClose:SetVisible(false)
  if not self.eggData.notHatchPet then
    self.lytEffectBg:SetVisible(false)
    updateActorWnd(self, self.eggData.actorName, self.eggData.skin, "hatch_idle")
    self.actorActorWnd:SetActorScale(0.5)
    self.touch2Hatch = true
    self.imgBg:SetTouchable(true)
    self:ShowTips(self.txtClickTipsText)
  else
    self.imgBg:SetTouchable(false)
    self:HideTips(self.txtClickTipsText)
    showPet(self)
  end
end

function WinPetHatchingDialog:onHide()
  UI:closeWnd("petHatchingDialog")
end

function WinPetHatchingDialog:onOpen(shopData)
  self.eggData = shopData or {}
  self.petData = self:getPetData(self.eggData.petId) or {}
  self:resetEventAndTimer()
  self:initView()
  self:subscribeEvent()
  self.btnSkip:SetVisible(true)
end

function WinPetHatchingDialog:onClose()
  self:resetEventAndTimer()
  self:ClearAnim()
  self.touch2Hatch = nil
  self.actorName = nil
  self.skinName = nil
  self.actorActorWnd:SetActor1("")
  self.lytEffectBg:SetVisible(false)
  Me:petPlayAction("pose_1", -1)
  if self.hatchSoundId then
    Me:stopSound(self.hatchSoundId)
    self.hatchSoundId = nil
  end
  Me:playGameBgm()
  Me:tryShowRecommendShopByGetPet()
  Me:checkTenDialogList()
end

return WinPetHatchingDialog
