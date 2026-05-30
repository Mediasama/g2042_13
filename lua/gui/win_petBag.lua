local PetConfig = T(Config, "PetConfig")
local WinPetBag = M
local TabIndex = {PetInfo = 1, Bag = 2}
local TabBtnImage = {
  {
    Normal = "set:g2042_pet_bag.json image:chb_0_info_normal",
    HighLight = "set:g2042_pet_bag.json image:chb_0_info_click"
  },
  {
    Normal = "set:g2042_pet_bag.json image:chb_0_bag_normal",
    HighLight = "set:g2042_pet_bag.json image:chb_0_bag_click"
  }
}
local questionRgba = setmetatable({
  [1] = {
    1,
    1,
    1,
    1
  },
  [2] = {
    0.19607843137254902,
    1,
    0.19607843137254902,
    1
  },
  [3] = {
    0.19607843137254902,
    0.19607843137254902,
    1,
    1
  },
  [4] = {
    0.7843137254901961,
    0.19607843137254902,
    1,
    1
  },
  [5] = {
    1,
    0.7843137254901961,
    0.19607843137254902,
    1
  }
}, {
  __index = function()
    return {
      1,
      1,
      1,
      1
    }
  end
})
local DEFAULT_PET_WIN_ACTOR_ROTATE_Y = -45

function WinPetBag:init()
  WinBase.init(self, "PetBag.json")
  self:initUI()
  self:initValue()
  self:initEvent()
  self:root():addMoneyWidget()
end

function WinPetBag:initUI()
  self.imgBg = self:child("PetBag-Bg")
  self.btnExitBtn = self:child("PetBag-Exit-Btn")
  self.btnPetInfoBtn = self:child("PetBag-PetInfo-Btn")
  self.btnBagBtn = self:child("PetBag-Bag-Btn")
  self.lytBagItemContentLy = self:child("PetBag-BagItemContentLy")
  self.lytBagItemContent = self:child("PetBag-BagItemContent")
  self.lytPetInfoContent = self:child("PetBag-PetInfo-Content")
  self:initPetInfoUI()
  self:initBagItemUI()
  self:initBagPetInfoUI()
  self:initPetRenameUI()
end

function WinPetBag:initPetRenameUI()
  self.llPetRename = self:child("PetBag-Pet-Rename")
  self.llPetRenameMask = self:child("PetBag-Pet-Rename-Mask")
  self:child("PetBag-Pet-Rename-Title"):SetText(Lang:toText("gui_pet_rename_title"))
  self.textPetRenameHint = self:child("PetBag-Pet-Rename-Hint")
  self.textPetRenameHint:SetText(Lang:toText("gui_pet_rename_hint"))
  self.edPetRename = self:child("PetBag-Pet-Rename-Edit")
  self.btnPetRenameConfirm = self:child("PetBag-Pet-Rename-Confirm")
end

function WinPetBag:initBagPetInfoUI()
  self.petInfoWindow = self:child("PetBag-Pet-Info")
  self.petInfoMask = self:child("PetBag-Pet-Mask")
  self.bagPetNameText = self:child("PetBag-Pet-Info-Name-Text")
  self.bagPetBirthdayText = self:child("PetBag-Pet-Info-Birthday-Text")
  self.bagPetGiftBtn = self:child("PetBag-Pet-Info-Gift-Btn")
  self.bagPetNameEditBtn = self:child("PetBag-Pet-Info-EditName-Btn")
  self.bagPetLevelNum = self:child("PetBag-Pet-Info-Level-Num")
  self.bagPetExpBar = self:child("PetBag-Pet-Info-Exp-Bar")
  self.bagPetMaxText = self:child("PetBag-Pet-Info-Max-Text")
  self:child("PetBag-Pet-Info-Level-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_level_title"))
  self.bagPetRarityImage = self:child("PetBag-Pet-Info-Rarity-Image")
  self.bagPetRarityText = self:child("PetBag-Pet-Info-Rarity-Text")
  self:child("PetBag-Pet-Info-Rarity-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_rarity_title"))
  self.bagPetLevelDecBtn = self:child("PetBag-Pet-Info-Level-Dec")
  self.bagPetLevelBar = self:child("PetBag-Pet-Info-Evolution-Level-Bar")
  self.bagPetLevelImage1 = self:child("PetBag-Pet-Info-Evolution-Pet-Image-Level-1")
  self.bagPetLevelImage3 = self:child("PetBag-Pet-Info-Evolution-Pet-Image-Level-3")
  self.bagPetLevelImage5 = self:child("PetBag-Pet-Info-Evolution-Pet-Image-Level-5")
  self.bagPetQuestionMark1 = self:child("PetBag-Pet-Info-Question-Mark-1")
  self.bagPetQuestionMark3 = self:child("PetBag-Pet-Info-Question-Mark-3")
  self.bagPetQuestionMark5 = self:child("PetBag-Pet-Info-Question-Mark-5")
  self:child("PetBag-Pet-Info-Evolution-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_evolution_title"))
  self.bagPetSkillDecBtn = self:child("PetBag-Pet-Info-Skill-Dec")
  self.bagSkillIcon = {}
  for i = 1, 3 do
    self.bagSkillIcon[i] = self:child(string.format("PetBag-Pet-Info-Skill-Icon-%d", i))
  end
  self:child("PetBag-Pet-Info-Skill-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_skill_title"))
  self.bagPetSkillEmptyText = self:child("PetBag-Pet-Info-Skill-Empty-Text")
  self.bagPetSkillEmptyText:SetText(Lang:toText("gui_pet_skill_empty"))
  self.bagPetRaceText = self:child("PetBag-Pet-Info-Race-Text")
  self:child("PetBag-Pet-Info-Race-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_Race_title"))
  self.bagPetReleaseBtn = self:child("PetBag-Pet-Release")
  self.bagPetReleaseBtn:SetText(Lang:toText("gui_release"))
end

function WinPetBag:initPetInfoUI()
  self.petActorWnd = self:child("PetBag-Panel-Pet-Actor-Window")
  self.petActorPlatform = self:child("PetBag-Panel-Pet-Platform")
  self.petNameText = self:child("PetBag-Panel-Info-Name-Text")
  self.petBirthdayText = self:child("PetBag-Panel-Info-Birthday-Text")
  self.petGiftBtn = self:child("PetBag-Panel-Info-Gift-Btn")
  self.petNameEditBtn = self:child("PetBag-Panel-Info-EditName-Btn")
  self.petMaxText = self:child("PetBag-Panel-Info-Max-Text")
  self.petLevelNum = self:child("PetBag-Panel-Info-Level-Num")
  self.petExpBar = self:child("PetBag-Panel-Info-Exp-Bar")
  self:child("PetBag-Panel-Info-Level-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_level_title"))
  self.petRarityImage = self:child("PetBag-Panel-Info-Rarity-Image")
  self.petRarityText = self:child("PetBag-Panel-Info-Rarity-Text")
  self:child("PetBag-Panel-Info-Rarity-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_rarity_title"))
  self.petLevelDecBtn = self:child("PetBag-Panel-Info-Level-Dec")
  self.petLevelBar = self:child("PetBag-Panel-Info-Evolution-Level-Bar")
  self.petLevelImage1 = self:child("PetBag-Panel-Info-Evolution-Pet-Image-Level-1")
  self.petLevelImage3 = self:child("PetBag-Panel-Info-Evolution-Pet-Image-Level-3")
  self.petLevelImage5 = self:child("PetBag-Panel-Info-Evolution-Pet-Image-Level-5")
  self.petQuestionMark1 = self:child("PetBag-Panel-Info-Question-Mark-1")
  self.petQuestionMark3 = self:child("PetBag-Panel-Info-Question-Mark-3")
  self.petQuestionMark5 = self:child("PetBag-Panel-Info-Question-Mark-5")
  self:child("PetBag-Panel-Info-Evolution-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_evolution_title"))
  self.petSkillDecBtn = self:child("PetBag-Panel-Info-Skill-Dec")
  self.skillIcon = {}
  for i = 1, 3 do
    self.skillIcon[i] = self:child(string.format("PetBag-Panel-Info-Skill-Icon-%d", i))
  end
  self:child("PetBag-Panel-Info-Skill-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_skill_title"))
  self.petSkillEmptyText = self:child("PetBag-Panel-Info-Skill-Empty-Text")
  self.petSkillEmptyText:SetText(Lang:toText("gui_pet_skill_empty"))
  self.petRaceText = self:child("PetBag-Panel-Info-Race-Text")
  self:child("PetBag-Panel-Info-Race-Title-Text"):SetText(Lang:toText("gui_pet_bag_info_Race_title"))
end

function WinPetBag:initBagItemUI()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytBagItemContent)
  self.itemsGrid:InitConfig(15 * ratio, 13 * ratio, 4)
  self.itemsAdapter = UIMgr:new_adapter("petBagItem", 242 * ratio, 301 * ratio)
  self.lytBagItemContentLy:SetClipChild(true)
  self.itemsGrid:SetClipChild(false)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinPetBag:initValue()
  self.curSelectTab = TabIndex.PetInfo
end

function WinPetBag:initEvent()
  self:subscribe(self.btnExitBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnPetInfoBtn, UIEvent.EventButtonClick, function()
    if self.curSelectTab ~= TabIndex.PetInfo then
      self:showTab(TabIndex.PetInfo)
    end
  end)
  self:subscribe(self.btnBagBtn, UIEvent.EventButtonClick, function()
    if self.curSelectTab ~= TabIndex.Bag then
      self:showTab(TabIndex.Bag)
    end
  end)
  self:subscribe(self.bagPetReleaseBtn, UIEvent.EventButtonClick, function()
    if self.curShowPetId then
      UI:openWnd("petSell", self.curShowPetId)
      self:showPetInfoWindow(false)
    end
  end)
  self:subscribe(self.petNameEditBtn, UIEvent.EventButtonClick, function()
    self:showPetRename(true)
  end)
  self:subscribe(self.bagPetNameEditBtn, UIEvent.EventButtonClick, function()
    self:showPetRename(true)
  end)
  self:subscribe(self.btnPetRenameConfirm, UIEvent.EventButtonClick, function()
    self:renameConfirm()
  end)
  self:subscribe(self.llPetRenameMask, UIEvent.EventWindowClick, function()
    self:showPetRename(false)
  end)
  self:subscribe(self.edPetRename, UIEvent.EventEditTextInput, function()
    if self.edPetRename:GetPropertyString("Text", "") == "" then
      self.textPetRenameHint:SetVisible(true)
    else
      self.textPetRenameHint:SetVisible(false)
    end
  end)
  self:subscribe(self.petInfoMask, UIEvent.EventWindowClick, function()
    self:showPetInfoWindow(false)
  end)
  self:subscribe(self.petLevelDecBtn, UIEvent.EventWindowClick, function(_, x, y)
    UI:openWnd("bubbleTextBox", {
      x = x,
      y = y,
      text = "ui_pet_bag_leveL_dec"
    })
  end)
  self:subscribe(self.petSkillDecBtn, UIEvent.EventWindowClick, function(_, x, y)
    UI:openWnd("bubbleTextBox", {
      x = x,
      y = y,
      text = "ui_pet_bag_skill_dec"
    })
  end)
  self:subscribe(self.bagPetLevelDecBtn, UIEvent.EventWindowClick, function(_, x, y)
    UI:openWnd("bubbleTextBox", {
      x = x,
      y = y,
      text = "ui_pet_bag_leveL_dec"
    })
  end)
  self:subscribe(self.bagPetSkillDecBtn, UIEvent.EventWindowClick, function(_, x, y)
    UI:openWnd("bubbleTextBox", {
      x = x,
      y = y,
      text = "ui_pet_bag_skill_dec"
    })
  end)
  for i, node in ipairs(self.skillIcon) do
    self:subscribe(node, UIEvent.EventWindowClick, function(_, x, y)
      UI:openWnd("bubbleTextBox", {
        x = x,
        y = y,
        text = Lang:toText("gui_pet_skill_desc" .. i)
      })
    end)
  end
  for i, node in ipairs(self.bagSkillIcon) do
    self:subscribe(node, UIEvent.EventWindowClick, function(_, x, y)
      UI:openWnd("bubbleTextBox", {
        x = x,
        y = y,
        text = Lang:toText("gui_pet_skill_desc" .. i)
      })
    end)
  end
end

function WinPetBag:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.UPDATE_BAG_ITEM_UI, function()
    self:initBagItemView(true)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_PET_BAG_ITEM_EDGE, function(id)
    self:setPetInfoBtnCanTouch()
  end)
end

function WinPetBag:updatePetInfoUI()
  local pet = Me:getPetDataByPetId(Me:getCurCarryPetId())
  if not pet then
    return
  end
  local year = Lib.getYear(pet.birthday)
  local month = Lib.getMonth(pet.birthday)
  local day = Lib.getDayOfMonth(pet.birthday)
  local exp = PetConfig:getCurLevelExp(pet.cfgId, pet.level)
  local actorName, skinName = PetConfig:getActorAndSkin(pet.cfgId, pet.level)
  if actorName then
    self.petActorWnd:SetActor1(actorName, "idle")
    self.petActorWnd:SetRotateY(DEFAULT_PET_WIN_ACTOR_ROTATE_Y)
  end
  if skinName then
    for k, v in pairs(skinName) do
      self.petActorWnd:UseBodyPart(k, v)
    end
  end
  self.petNameText:SetText(Lang:toText(pet.name))
  self.petBirthdayText:SetText(Lang:toText({
    "gui_pet_birthday",
    year,
    month,
    day
  }))
  self.petLevelNum:SetText(pet.level)
  self.petExpBar:SetProgress(exp == 0 and 1 or pet.exp / exp)
  self.petMaxText:SetVisible(exp == 0)
  self.petLevelBar:SetProgress((pet.level - 1) / 4)
  self.petRarityImage:SetImage(Define.PetQualityIcon[pet.quality] or "")
  self.petActorPlatform:SetImage(Define.PetActorPlatform[pet.quality] or "")
  self.petRarityText:SetText(Lang:toText(Define.PetQualityLang[pet.quality]))
  self.petRarityText:SetTextColor(Define.PetQualityColor[pet.quality])
  local icon, lockedIn = PetConfig:getPetIcon(pet.cfgId, pet.level)
  self.petLevelImage1:SetImage(icon[1])
  self.petLevelImage3:SetImage(icon[2])
  self.petLevelImage5:SetImage(icon[3])
  self.petQuestionMark1:SetVisible(false)
  self.petQuestionMark3:SetVisible(false)
  self.petQuestionMark5:SetVisible(false)
  self.petLevelImage1:SetDrawColor({
    1,
    1,
    1,
    1
  })
  self.petLevelImage3:SetDrawColor({
    1,
    1,
    1,
    1
  })
  self.petLevelImage5:SetDrawColor({
    1,
    1,
    1,
    1
  })
  if lockedIn[1] then
    self.petLevelImage1:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.petQuestionMark1:SetDrawColor(questionRgba[pet.quality])
    self.petQuestionMark1:SetVisible(true)
  end
  if lockedIn[2] then
    self.petLevelImage3:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.petQuestionMark3:SetDrawColor(questionRgba[pet.quality])
    self.petQuestionMark3:SetVisible(true)
  end
  if lockedIn[3] then
    self.petLevelImage5:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.petQuestionMark5:SetDrawColor(questionRgba[pet.quality])
    self.petQuestionMark5:SetVisible(true)
  end
  local skillStatus = PetConfig:getPetSkillStatus(pet.cfgId, pet.level)
  for _, node in pairs(self.skillIcon) do
    node:SetVisible(false)
  end
  for index, skill in pairs(skillStatus or {}) do
    local skillInfo = PetConfig:getPetSkillInfo(skill.skillId)
    if self.skillIcon[index] and skillInfo then
      self.skillIcon[index]:SetVisible(true)
      self.skillIcon[index]:SetImage(skill.status and skillInfo.unlockIcon or skillInfo.notUnlockIcon)
    end
  end
  self.petSkillEmptyText:SetVisible(#skillStatus == 0)
  local petInfo = PetConfig:getCfgById(pet.cfgId)
  self.petRaceText:SetText(Lang:toText(petInfo.race))
end

function WinPetBag:showPetInfoWindow(isShow, curPetId)
  self.curShowPetId = curPetId
  self.petInfoWindow:SetVisible(isShow)
end

function WinPetBag:showPetRename(isShow)
  self.llPetRename:SetVisible(isShow)
  if not isShow then
    self.edPetRename:SetProperty("Text", "")
    self.textPetRenameHint:SetVisible(true)
  end
end

function WinPetBag:showBagPetInfoUIByPetId(id)
  local pet = Me:getPetDataByPetId(id)
  if not pet then
    self:showPetInfoWindow(false)
    return
  end
  self:showPetInfoWindow(true, id)
  local year = Lib.getYear(pet.birthday)
  local month = Lib.getMonth(pet.birthday)
  local day = Lib.getDayOfMonth(pet.birthday)
  local exp = PetConfig:getCurLevelExp(pet.cfgId, pet.level)
  self.bagPetNameText:SetText(Lang:toText(pet.name))
  self.bagPetBirthdayText:SetText(Lang:toText({
    "gui_pet_birthday",
    year,
    month,
    day
  }))
  self.bagPetLevelNum:SetText(pet.level)
  self.bagPetExpBar:SetProgress(exp == 0 and 1 or pet.exp / exp)
  self.bagPetMaxText:SetVisible(exp == 0)
  self.bagPetLevelBar:SetProgress((pet.level - 1) / 4)
  self.bagPetRarityImage:SetImage(Define.PetQualityIcon[pet.quality] or "")
  self.bagPetRarityText:SetText(Lang:toText(Define.PetQualityLang[pet.quality]))
  self.bagPetRarityText:SetTextColor(Define.PetQualityColor[pet.quality])
  local icon, lockedIn = PetConfig:getPetIcon(pet.cfgId, pet.level)
  self.bagPetLevelImage1:SetImage(icon[1])
  self.bagPetLevelImage3:SetImage(icon[2])
  self.bagPetLevelImage5:SetImage(icon[3])
  self.bagPetQuestionMark1:SetVisible(false)
  self.bagPetQuestionMark3:SetVisible(false)
  self.bagPetQuestionMark5:SetVisible(false)
  self.bagPetLevelImage1:SetDrawColor({
    1,
    1,
    1,
    1
  })
  self.bagPetLevelImage3:SetDrawColor({
    1,
    1,
    1,
    1
  })
  self.bagPetLevelImage5:SetDrawColor({
    1,
    1,
    1,
    1
  })
  if lockedIn[1] then
    self.bagPetLevelImage1:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.bagPetQuestionMark1:SetDrawColor(questionRgba[pet.quality])
    self.bagPetQuestionMark1:SetVisible(true)
  end
  if lockedIn[2] then
    self.bagPetLevelImage3:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.bagPetQuestionMark3:SetDrawColor(questionRgba[pet.quality])
    self.bagPetQuestionMark3:SetVisible(true)
  end
  if lockedIn[3] then
    self.bagPetLevelImage5:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.bagPetQuestionMark5:SetDrawColor(questionRgba[pet.quality])
    self.bagPetQuestionMark5:SetVisible(true)
  end
  local skillStatus = PetConfig:getPetSkillStatus(pet.cfgId, pet.level)
  for _, node in pairs(self.bagSkillIcon) do
    node:SetVisible(false)
  end
  for index, skill in pairs(skillStatus or {}) do
    local skillInfo = PetConfig:getPetSkillInfo(skill.skillId)
    if self.bagSkillIcon[index] and skillInfo then
      self.bagSkillIcon[index]:SetVisible(true)
      self.bagSkillIcon[index]:SetImage(skill.status and skillInfo.unlockIcon or skillInfo.notUnlockIcon)
    end
  end
  self.bagPetSkillEmptyText:SetVisible(#skillStatus == 0)
  local petInfo = PetConfig:getCfgById(pet.cfgId)
  self.bagPetRaceText:SetText(Lang:toText(petInfo.race))
end

function WinPetBag:renameConfirm()
  local petId = self.curShowPetId
  petId = petId or Me:getCurCarryPetId()
  if petId == 0 then
    Me:showMsgTip("tip_error_petId")
    return
  end
  local pet = Me:getPetDataByPetId(petId)
  if not pet then
    return
  end
  local name = self.edPetRename:GetPropertyString("Text", "")
  if name == "" then
    Me:showMsgTip("tip_name_cannot_be_empty")
    return
  end
  if name == Lang:toText(pet.name) then
    Me:showMsgTip("tip_name_same")
    return
  end
  local validationName = World.CurWorld:filterWord(name)
  if validationName ~= name then
    Me:showMsgTip("tip_presence_sensitive_word")
    return
  end
  World.CurWorld:filterWord(self.sendDescText)
  local packet = {
    pid = "PetRename",
    petId = petId,
    name = validationName
  }
  Me:sendPacket(packet, function(ret)
    if not ret then
      Me:showMsgTip("tip_rename_fail")
      return
    end
    self:showTab(self.curSelectTab)
    if self.petInfoWindow:IsVisible() then
      self:showBagPetInfoUIByPetId(petId)
    end
    self:showPetRename(false)
  end)
end

function WinPetBag:setPetInfoBtnCanTouch()
  local canShow = Me:getCurCarryPetId() ~= 0
  self.btnPetInfoBtn:SetEnabled(canShow)
  self.btnPetInfoBtn:SetTouchable(canShow)
end

function WinPetBag:showOrHidePetInfoUI()
  local btnImage = TabBtnImage[TabIndex.PetInfo].Normal
  local show = self.curSelectTab == TabIndex.PetInfo
  if show then
    btnImage = TabBtnImage[TabIndex.PetInfo].HighLight
    self:updatePetInfoUI()
  end
  self.btnPetInfoBtn:SetNormalImage(btnImage)
  self.btnPetInfoBtn:SetPushedImage(btnImage)
  self.lytPetInfoContent:SetVisible(show)
  self:setPetInfoBtnCanTouch()
end

function WinPetBag:showOrHideBagItemUI()
  local btnImage = TabBtnImage[TabIndex.Bag].Normal
  local show = self.curSelectTab == TabIndex.Bag
  if show then
    self:initBagItemView()
    btnImage = TabBtnImage[TabIndex.Bag].HighLight
  end
  self.btnBagBtn:SetNormalImage(btnImage)
  self.btnBagBtn:SetPushedImage(btnImage)
  self.lytBagItemContentLy:SetVisible(show)
end

function WinPetBag:initBagItemView(saveOffset)
  local offset = self.itemsAdapter.offset
  self.itemsAdapter:clearItems()
  local data = {}
  for i = 1, World.cfg.maxPetNum do
    data[i] = {}
  end
  local sortPetData = {}
  local petData = Me:getPetData()
  for _, v in pairs(petData) do
    table.insert(sortPetData, v)
  end
  table.sort(sortPetData, function(a, b)
    local aSort = PetConfig:getCfgById(a.cfgId).petSort
    local bSort = PetConfig:getCfgById(b.cfgId).petSort
    if a.quality ~= b.quality then
      return a.quality > b.quality
    elseif aSort == bSort then
      if a.level == b.level then
        return a.birthday < b.birthday
      else
        return a.level > b.level
      end
    else
      return aSort > bSort
    end
  end)
  for i, v in ipairs(sortPetData) do
    data[i] = v
  end
  self.itemsAdapter:setData(data)
  if saveOffset then
    self.itemsAdapter:setScrollOffset(offset)
  end
end

function WinPetBag:showTab(selectTab)
  self.curSelectTab = selectTab
  self:showOrHidePetInfoUI()
  self:showOrHideBagItemUI()
end

function WinPetBag:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initShowTab()
  Me.newPetNum = 0
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.PetBag, Me.newPetNum)
end

function WinPetBag:initShowTab()
  local canShowPetInfo = Me:getCurCarryPetId() ~= 0
  local curSelectTab = self.curSelectTab
  if self.curSelectTab == TabIndex.PetInfo and not canShowPetInfo then
    curSelectTab = TabIndex.Bag
  end
  self:showTab(curSelectTab)
end

function WinPetBag:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petBag")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetBag:onHide()
  UI:closeWnd("petBag")
end

function WinPetBag:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetBag
