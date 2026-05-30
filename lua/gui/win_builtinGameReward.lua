local WinBuiltinGameReward = M
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local PetConfig = T(Config, "PetConfig")
local setting = require("common.setting")
local contents = setmetatable({
  [Define.BuiltinGameType.Meituan] = {
    titleTxt = "gui_builtin_game_meituan_title_reward",
    titleIcon = "set:g2042_little_game.json image:img_0_title_pizzaicon",
    bigIcon = "set:g2042_little_game_reward_bg.json image:img_0_pizza_illustrations"
  },
  [Define.BuiltinGameType.Fruit] = {
    titleTxt = "gui_builtin_game_fruit_title_reward",
    titleIcon = "set:g2042_little_game.json image:img_0_title_fruiticon",
    bigIcon = "set:g2042_little_game_reward_bg.json image:img_0_fruit_illustrations"
  }
}, {
  __index = function()
    return {}
  end
})

function WinBuiltinGameReward:init()
  WinBase.init(self, "BuiltinGameReward.json")
  self:initUI()
  self:initEvent()
end

function WinBuiltinGameReward:initUI()
  self.imgMain = self:child("BuiltinGameReward-Main")
  self.imgTitleBG = self:child("BuiltinGameReward-TitleBG")
  self.imgTitleIcon = self:child("BuiltinGameReward-TitleIcon")
  self.txtTitleTxt = self:child("BuiltinGameReward-TitleTxt")
  self.lytDetail = self:child("BuiltinGameReward-Detail")
  self.imgDetailBG = self:child("BuiltinGameReward-DetailBG")
  self.lytEXP = self:child("BuiltinGameReward-EXP")
  self.imgEXPIcon = self:child("BuiltinGameReward-EXPIcon")
  self.grdProgress = self:child("BuiltinGameReward-Progress")
  self.imgLevel = self:child("BuiltinGameReward-Level")
  self.txtLevelTxt = self:child("BuiltinGameReward-LevelTxt")
  self.txtExpGain = self:child("BuiltinGameReward-ExpGain")
  self.btnAccept = self:child("BuiltinGameReward-Accept")
  self.txtPetTipsTxt = self:child("BuiltinGameReward-Pet-Tips")
  self.txtMaxTxt = self:child("BuiltinGameReward-Max")
  self.coin = {
    icon = self:child("BuiltinGameReward-CoinIcon"),
    count = self:child("BuiltinGameReward-CoinCount")
  }
  self.stars = {
    [1] = self:child("BuiltinGameReward-1Star"),
    [2] = self:child("BuiltinGameReward-2Star"),
    [3] = self:child("BuiltinGameReward-3Star")
  }
  self.rewardDialog = {}
  self.btnAccept:SetText(Lang:toText("gui_builtinGame_reward_sure_btn"))
  self.txtPetTipsTxt:SetText(Lang:toText("gui_builtinGame_reward_pet_tips"))
  self.txtPetTipsTxt:SetVisible(false)
  self.bigImg = self:child("BuiltinGameReward-bigImg")
end

function WinBuiltinGameReward:initEvent()
  self:subscribe(self.btnAccept, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinBuiltinGameReward:subscribeEvent()
end

function WinBuiltinGameReward:initView()
end

function WinBuiltinGameReward:StartAddExpAnim(currPg, currLevel, newLevel, totalAddPg, maxLevel)
  local animTime = 20
  local frameCount = 0
  local isMaxLevel = maxLevel <= currLevel
  local addPgOnce = totalAddPg / animTime
  self.addExpTimer = World.LightTimer("add_pet_exp", 1, function()
    frameCount = frameCount + 1
    if frameCount > animTime then
      self.txtLevelTxt:SetText(newLevel)
      self:SetExpProgress(isMaxLevel, currPg)
      return false
    end
    currPg = currPg + addPgOnce
    if 1 <= currPg then
      currPg = 0
      currLevel = currLevel + 1
      isMaxLevel = currLevel >= maxLevel
      self.txtLevelTxt:SetText(currLevel)
    end
    self:SetExpProgress(isMaxLevel, currPg)
    if isMaxLevel then
      return false
    end
    return true
  end)
end

function WinBuiltinGameReward:SetPetExp(params, typ)
  local petData = params.pet
  local hadPet = petData and next(petData) and true or false
  self.txtPetTipsTxt:SetVisible(not hadPet)
  self.lytEXP:SetVisible(hadPet)
  if not hadPet then
    return
  end
  if hadPet then
    local currPg = petData.currExp / petData.maxExp
    local addExp = BuiltinGameManagerConfig:getPetExp(typ)
    local cfg = PetConfig:getPetLevelInfo(petData.cfgId)
    local maxLevel = PetConfig:getMaxLevelById(petData.cfgId)
    local currLevel = petData.level
    local isMaxLevel = maxLevel <= currLevel
    local oldActor = PetConfig:getActorAndSkin(petData.cfgId, petData.level)
    self:SetExpProgress(isMaxLevel, maxLevel <= currLevel and 1 or currPg)
    self.txtLevelTxt:SetText(petData.level)
    self.txtMaxTxt:SetVisible(isMaxLevel)
    if isMaxLevel then
      return
    end
    if addExp and 0 < addExp then
      self.txtExpGain:SetText(string.format(Lang:toText("gui_builtinGame_pet_exp"), addExp))
      local newLevel, newExp, newCurMaxExp = Lib.calcAddExp(cfg, petData.level, petData.currExp, addExp)
      local newPg = newExp / newCurMaxExp
      local totalAddPg = 0
      if currLevel == newLevel then
        if 1 <= currPg then
          self.txtLevelTxt:SetText(currLevel)
          self:SetExpProgress(isMaxLevel, currPg)
          return
        end
        totalAddPg = newPg - currPg
      elseif currLevel < newLevel then
        if self:IsPetCanUpgrade(oldActor, petData.cfgId, currLevel) then
          if 1 <= currPg then
            self.txtLevelTxt:SetText(currLevel)
            self:SetExpProgress(isMaxLevel, currPg)
            return
          else
            totalAddPg = 1 - currPg
            newLevel = currLevel
          end
        else
          local levelCount = newLevel - currLevel
          for i = currLevel, levelCount do
            if self:IsPetCanUpgrade(oldActor, petData.cfgId, i) then
              newLevel = i
              break
            end
          end
          totalAddPg = 1 * (newLevel - currLevel - 1) + (1 - currPg) + newPg
        end
      end
      self:StartAddExpAnim(currPg, currLevel, newLevel, totalAddPg, maxLevel)
    end
  end
end

function WinBuiltinGameReward:IsPetCanUpgrade(oldActor, cfgId, level)
  local nextActor = PetConfig:getActorAndSkin(cfgId, level + 1)
  if oldActor ~= nextActor then
    return true
  end
  return false
end

function WinBuiltinGameReward:SetExpProgress(isMaxLevel, val)
  self.txtExpGain:SetVisible(not isMaxLevel)
  self.txtMaxTxt:SetVisible(isMaxLevel)
  self.grdProgress:SetProgress(isMaxLevel and 1 or val)
end

function WinBuiltinGameReward:onHide()
  UI:closeWnd("builtinGameReward")
end

local function setRewardDialogData(self, typ, params)
  self.rewardDialog = {}
  if params.treasure and next(params.treasure) then
    table.insert(self.rewardDialog, {
      actorName = World.cfg.rewardDialogActor.builtinGameTreasureActor[typ],
      count = 1
    })
  end
  for _, v in pairs(params.normal or {}) do
    if v.type == "Coin" then
      self.coin.icon:SetImage("set:g2042_gold_exchange.json image:img_0_gold")
      self.coin.count:SetText("x" .. v.count)
      table.insert(self.rewardDialog, {
        actorName = "g2042_gold.actor",
        count = v.count
      })
    else
    end
  end
  for _, v in pairs(params.treasure) do
    if v.isFur then
      local subKey = tonumber(v.subKey)
      local cfg = Shop.Cfg(subKey, Me, {
        csv = "FurShopConfig"
      })
      if cfg then
        subKey = cfg.rewardParams.reward[1].subKey
        local jsonInfo = setting:fetch("entity", subKey)
        if jsonInfo then
          table.insert(self.rewardDialog, {
            actorName = jsonInfo.actorName,
            count = 1
          })
        end
      end
    end
    if v.type == "Coin" then
      table.insert(self.rewardDialog, {
        actorName = "g2042_gold.actor",
        count = v.count
      })
    end
  end
end

function WinBuiltinGameReward:onShow(params)
  if not UI:isOpen(self) then
    UI:openWnd("builtinGameReward")
  end
  local mainWnd = UI:getWnd("gameMain", true)
  if mainWnd then
    mainWnd:toggleBuiltinGameInfoMoneyItems({force = true}, false)
    self._allEvent[#self._allEvent + 1] = function()
      if UI:isOpen("gameMain") then
        mainWnd:toggleBuiltinGameInfoMoneyItems({force = true})
      end
    end
  end
  local typ = tonumber(params.gameType)
  local star = tonumber(params.star)
  self.imgTitleIcon:SetImage(contents[typ].titleIcon)
  self.txtTitleTxt:SetText(Lang:toText(contents[typ].titleTxt))
  self.bigImg:SetImage(contents[typ].bigIcon)
  for k, v in pairs(self.stars) do
    v:SetVisible(k == star)
  end
  setRewardDialogData(self, typ, params)
  self:SetPetExp(params, typ)
end

function WinBuiltinGameReward:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinBuiltinGameReward:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  if self.rewardDialog and next(self.rewardDialog) then
    UI:openWnd("obtainRewardDialog", self.rewardDialog)
  end
  self.rewardDialog = nil
  if self.addExpTimer then
    self.addExpTimer()
  end
  Lib.emitEvent(Event.EVENT_CLOSE_BUILTIN_GAME_REWARD_UI)
end

return WinBuiltinGameReward
