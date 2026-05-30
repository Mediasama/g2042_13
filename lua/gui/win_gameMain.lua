local WinGameMain = M
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local UIAnimationManager = T(UILib, "UIAnimationManager")
local PetConfig = T(Config, "PetConfig")
local subscribeEvent = require("script_client.event_cache")
local initTimer
local REC_ENTRANCE_SIZE = 107
local REC_ENTRANCE_SPACE = 18

function WinGameMain:init()
  WinBase.init(self, "GameMain.json")
  self.builtinGame = {}
  self:initUI()
  self:initEvent()
end

function WinGameMain:initUI()
  self:root():addMoneyWidget()
  self.btnDecoration = self:child("GameMain-Decoration")
  self.btnParty = self:child("GameMain-Party")
  self.btnParty:SetVisible(Me:canJoinParty())
  self.btnPhone = self:child("GameMain-Phone-Btn")
  self.btnDancePlay = self:child("GameMain-DancePlay")
  self.btnDanceSelect = self:child("GameMain-DanceSelect")
  self.lytDance = self:child("GameMain-Dance")
  self.lytPetSkill = self:child("GameMain-Pet-Skill")
  self.btnPetSkill = self:child("GameMain-Pet-Skill-Btn")
  self.imgBuiltinGame = self:child("GameMain-BuiltinGame")
  self.imgBuiltinGameCDRing = self:child("GameMain-BuiltinGame-CDRing")
  self.imgBuiltinGameCDRing:SetImage("plugin/myplugin/image/pbar_0_countdown_board.png")
  self.lytBuiltinGameCD = self:child("GameMain-BuiltinGame-CD")
  self.btnBuiltinGameClose = self:child("GameMain-BuiltinGame-Close")
  self.imgBuiltinGameTimeout = self:child("GameMain-TimeOutImg")
  self.txtBuiltinGameTimeout = self:child("GameMain-TimeOutTxt")
  self.collectItems = {
    [Define.BuiltinGameType.Meituan] = {
      root = self:child("GameMain-Collect-Meituan"),
      contents = {
        [1] = {
          icon = self:child("GameMain-Collect-Meituan-Icon1"),
          complete = self:child("GameMain-Collect-Meituan-Complete1")
        },
        [2] = {
          icon = self:child("GameMain-Collect-Meituan-Icon2"),
          complete = self:child("GameMain-Collect-Meituan-Complete2")
        },
        [3] = {
          icon = self:child("GameMain-Collect-Meituan-Icon3"),
          complete = self:child("GameMain-Collect-Meituan-Complete3")
        }
      }
    },
    [Define.BuiltinGameType.Fruit] = {
      root = self:child("GameMain-Collect-Fruit"),
      contents = {
        [Define.FruitType.Apple] = {
          icon = self:child("GameMain-Collect-Fruit1Icon"),
          count = self:child("GameMain-Collect-Fruit1Count")
        },
        [Define.FruitType.WaterMelon] = {
          icon = self:child("GameMain-Collect-Fruit2Icon"),
          count = self:child("GameMain-Collect-Fruit2Count")
        },
        [Define.FruitType.Pineapple] = {
          icon = self:child("GameMain-Collect-Fruit3Icon"),
          count = self:child("GameMain-Collect-Fruit3Count")
        }
      }
    }
  }
  self.llRidingOperation = self:child("GameMain-Riding-Operation")
  self.btnRidingFlight = self:child("GameMain-Riding-Flight")
  self.btnRidingSwitch = self:child("GameMain-Riding-Switch")
  self.effectRiding = self:child("GameMain-RideEffect")
  self.lytTransitions = self:child("GameMain-Transitions")
  self.imgPhoneIcon = self:child("GameMain-Phone-Icon")
  self.imgPhoneEffect = self:child("GameMain-Phone-Effect")
  self.imgBuiltinGame:SetVisible(false)
  self.lytHookGoldTip = self:child("GameMain-Hook-Gold-Tip")
  self.txtHookGoldTip = self:child("GameMain-Hook-Tip-Text")
  self.imgGuideChooseHouse = self:child("GameMain-GuideChooseHouse")
  self.imgGuideChooseHouse:SetVisible(false)
  self.lytHookGoldTip:SetVisible(false)
  self.lytRightBtns = self:child("GameMain-RightBtns")
  self.lytRecommendEntrance = self:child("GameMain-RecommendEntrance")
  self.lytDistanceContent = self:child("GameMain-DistanceContent")
  self.txtDistancePlayer = self:child("GameMain-PlayerName")
  self.btnDistanceFriend = self:child("GameMain-Friend")
  self.btnDistanceTransition = self:child("GameMain-Transition")
  self.btnDistanceCard = self:child("GameMain-Card")
  self.btnDistanceTransition:SetText(Lang:toText("ui_transaction"))
  self.btnDistanceCard:SetText(Lang:toText("gui_card"))
  self.txtPartyMaster = self:child("GameMain-PartyMaster")
  self:setSystemBtn()
  self:initRecEntranceGrid()
  self.lytPartyVoice = self:child("GameMain-PartyVoice")
  self.btnPartyVoiceListener = self:child("GameMain-Listener")
  self.partyListener = true
  CGame.instance:getShellInterface():changeLisenterState(self.partyListener)
  self.btnPartyVoiceListener:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_listen1")
  self.btnPartyVoiceListener:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_listen1")
  self.btnPartyVoiceMic = self:child("GameMain-Mic")
  self.partyMic = false
  CGame.instance:getShellInterface():changeMicState(self.partyMic)
  self.btnPartyVoiceMic:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_voice2")
  self.btnPartyVoiceMic:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_voice2")
  print("init party voice, listener:", self.partyListener, "mic", self.partyMic)
  if Me:getPartyMasterId() > 0 then
    self:showPartyInfo()
  end
end

function WinGameMain:setSystemBtn()
  local space = 25
  local btnSize = 79
  self.btnGrid = UIMgr:new_widget("grid_view", self.lytRightBtns)
  self.btnGrid:InitConfig(space, 0, 10)
  self.btnGrid:SetMoveAble(false)
  self.itemsAdapter = UIMgr:new_adapter("phoneBtnItem", btnSize, btnSize)
  self.btnGrid:invoke("setAdapter", self.itemsAdapter)
  self.btnGrid:SetClipChild(false)
  self.itemsAdapter:clearItems()
  self:updateSystemBtnShow()
end

function WinGameMain:updateSystemBtnShow()
  local space = 25
  local btnSize = 79
  local showList = UI:filterPhoneBtn(World.cfg.mainSystemBtnList or {})
  self.lytRightBtns:SetWidth({
    0,
    #showList * (btnSize + space)
  })
  self.itemsAdapter:setData(showList)
end

function WinGameMain:initRecEntranceGrid()
  self.recEntranceGrid = UIMgr:new_widget("grid_view", self.lytRecommendEntrance)
  self.recItemsAdapter = UIMgr:new_adapter("recommendShopEntrance", REC_ENTRANCE_SIZE, REC_ENTRANCE_SIZE)
  self.recEntranceGrid:invoke("setAdapter", self.recItemsAdapter)
  self.recEntranceGrid:SetClipChild(false)
  self.recEntranceGrid:SetMoveAble(false)
  self.recEntranceGrid:InitConfig(REC_ENTRANCE_SPACE, 0, 10)
  self.recItemsAdapter:clearItems()
end

function WinGameMain:showTransitions()
  self.lytTransitions:SetVisible(true)
  initTimer(self)
  self.lytTransitions:addUIShowEffects1(nil, self._timer, true, function()
    self.lytTransitions:SetVisible(false)
  end, "g2042_transition.effect")
end

function WinGameMain:initEvent()
  self:subscribe(self.btnPhone, UIEvent.EventButtonClick, function()
    if Me:getCurBuiltinGameVal() then
      return
    end
    UI:openWnd("phone")
  end)
  self:subscribe(self.imgGuideChooseHouse, UIEvent.EventWindowClick, function()
    Entity.ClickProp:editOutFace(nil, Me)
    self.imgGuideChooseHouse:SetVisible(false)
  end)
  self:subscribe(self.btnDecoration, UIEvent.EventButtonClick, function()
    if self.isRide then
      self:cancelRide()
    end
    Me.curPlayerCameraYaw = Blockman.instance:getViewerYaw()
    Me.curPlayerCameraPitch = Blockman.instance:getViewerPitch()
    Me:changeCameraMode("editInner")
    Me:closePetHeadUI()
  end)
  self:subscribe(self.btnParty, UIEvent.EventButtonClick, function()
    if not Me:canJoinParty() then
      return
    end
    UI:openWnd("party")
  end)
  self:subscribe(self.btnBuiltinGameClose, UIEvent.EventButtonClick, function()
    local bgVal = Me:getCurBuiltinGameVal()
    if not bgVal or not next(bgVal) then
      self:toggleBuiltinGameInfoMoneyItems({force = true})
      return
    end
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "gui_lang_quit_game_msg",
      titleText = "gui_lang_quit_game_title"
    }, function(reply)
      if reply then
        self:toggleBuiltinGameInfoMoneyItems({force = true})
        Me:selectBuiltinGame()
      end
    end)
  end)
  self:subscribe(self.btnDancePlay, UIEvent.EventButtonClick, function()
    self:updateDancePlay()
  end)
  self:subscribe(self.btnDanceSelect, UIEvent.EventButtonClick, function()
    UI:openWnd("dance")
  end)
  self:subscribe(self.btnPetSkill, UIEvent.EventButtonClick, function()
    if self.lastPetSkillTime and os.time() - self.lastPetSkillTime < World.cfg.petSkillCD then
      Client.ShowTip(3, "tip_lang_buy_waiting_last_end", 20)
      return
    end
    if self.petSkillName then
      self:petUseSkill()
    end
    self.lastPetSkillTime = os.time()
  end)
  self:subscribe(self.btnRidingSwitch, UIEvent.EventWindowClick, function()
    if not self.petCanRide then
      Me:showCentreTip({
        tip = "gui_ride_tip_desc",
        duration = 2
      })
      return
    end
    if self.isRide then
      self:cancelRide()
    else
      Me:setLastInteraction(Define.InteractionType.Ride)
      self:rideCurrentPet()
    end
    Me.clickRide = true
  end)
  self:subscribe(self.btnRidingFlight, UIEvent.EventWindowClick, function()
    if not self.petCanFly then
      return
    end
    Me:sendPacket({pid = "SetFly"})
  end)
  self:subscribe(self.btnDistanceFriend, UIEvent.EventButtonClick, function()
    if self.distancePlayerUserId then
      if not FriendManager.CanAddFriend(self.distancePlayerUserId) then
        return
      end
      AsyncProcess.FriendOperation(FriendManager.operationType.ADD_FRIEND, self.distancePlayerUserId)
      FriendManager.UpdateCdTime(self.distancePlayerUserId, FriendManager.operationType.ADD_FRIEND)
      self.btnDistanceFriend:SetEnabled(false)
    end
  end)
  self:subscribe(self.btnDistanceTransition, UIEvent.EventButtonClick, function()
    if self.distancePlayerUserId then
      local playerInfo = Game.GetPlayerByUserId(self.distancePlayerUserId)
      local target = playerInfo and World.CurWorld:getEntity(playerInfo.objID)
      if target and Me:isRefuseTargetTransaction(target) then
        Me:showCenterTip({
          showTime = 40,
          msg = "gui_lang_target_refuse_trade_with_you"
        })
        return
      end
      Me:sendPacket({
        pid = "TradeTarget",
        userId = self.distancePlayerUserId
      })
    end
  end)
  self:subscribe(self.btnDistanceCard, UIEvent.EventButtonClick, function()
    if self.distancePlayerUserId then
      UI:openWnd("card", self.distancePlayerUserId)
    end
  end)
  self:subscribe(self.btnPartyVoiceListener, UIEvent.EventButtonClick, function()
    self.partyListener = not self.partyListener
    print("update voice listener", self.partyListener)
    CGame.instance:getShellInterface():changeLisenterState(self.partyListener)
    if self.partyListener then
      self.btnPartyVoiceListener:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_listen1")
      self.btnPartyVoiceListener:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_listen1")
    else
      self.btnPartyVoiceListener:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_listen2")
      self.btnPartyVoiceListener:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_listen2")
    end
  end)
  self:subscribe(self.btnPartyVoiceMic, UIEvent.EventButtonClick, function()
    self.partyMic = not self.partyMic
    print("update voice mic", self.partyMic)
    CGame.instance:getShellInterface():changeMicState(self.partyMic)
    if self.partyMic then
      self.btnPartyVoiceMic:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_voice1")
      self.btnPartyVoiceMic:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_voice1")
    else
      self.btnPartyVoiceMic:SetPushedImage("set:g2042_main_interface.json image:btn_0_party_voice2")
      self.btnPartyVoiceMic:SetNormalImage("set:g2042_main_interface.json image:btn_0_party_voice2")
    end
  end)
  Plugins.CallPluginFunc("linkRedDotAction", Define.RD_KEY.PhoneBtn, function(show)
    if not Me:getIsFinishGuide() then
      return
    end
    if 0 < show then
      self.imgPhoneEffect:SetVisible(true)
      self.imgPhoneIcon:SetVisible(false)
    else
      self.imgPhoneIcon:SetVisible(true)
      self.imgPhoneEffect:SetVisible(false)
    end
  end)
end

function WinGameMain:petUseSkill()
  local petObjId = Me:getCurCarryPetObjId()
  if not petObjId or petObjId == 0 then
    return
  end
  local pet = World.CurWorld:getEntity(petObjId)
  if not pet or not pet:isValid() then
    return
  end
  local skillCfg = Skill.Cfg(self.petSkillName)
  if not skillCfg then
    return
  end
  Skill.Cast(self.petSkillName, {}, pet)
end

function WinGameMain:getBoxCDName()
  if not self.eggBoxType or not self.eggBoxIndex then
    return
  end
  return Me:getBoxCDWidgetName(self.eggBoxType, self.eggBoxIndex)
end

function WinGameMain:updateDancePlay()
  if self.playing or not self.danceSkillName then
    self:stopDance()
  else
    self:playDance()
  end
end

function WinGameMain:updateCurrentDanceMoves(dance, startNow)
  if dance then
    self.danceSkillName = dance.skillName
    self.btnDanceSelect:SetNormalImage(dance.normalIcon)
    self.btnDanceSelect:SetPushedImage(dance.normalIcon)
    if startNow then
      self:playDance()
    end
  end
end

function WinGameMain:playDance()
  self.btnDancePlay:SetNormalImage("set:g2042_operation_button.json image:btn_0_actionplay_on")
  self.btnDancePlay:SetPushedImage("set:g2042_operation_button.json image:btn_0_actionplay_on")
  if self.danceSkillName and self:verifyAndSetAutoStopDance(self.danceSkillName) then
    Skill.Cast(self.danceSkillName)
  end
  self.playing = true
end

function WinGameMain:stopDance()
  if self.playing == true then
    self.btnDancePlay:SetNormalImage("set:g2042_operation_button.json image:btn_0_actionplay_normal")
    self.btnDancePlay:SetPushedImage("set:g2042_operation_button.json image:btn_0_actionplay_normal")
    Skill.Cast("myplugin/stop_dance")
    self.playing = false
  end
end

function WinGameMain:verifyAndSetAutoStopDance(skillName)
  local cfg = Skill.Cfg(skillName)
  if cfg then
    if self.danceTimer then
      self.danceTimer()
    end
    if cfg.castActionTime ~= -1 then
      self.danceTimer = World.Timer(cfg.castActionTime, function()
        self:stopDance()
      end)
    end
    return true
  end
  return false
end

function WinGameMain:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE, function(type, visible)
    if type == Define.GuideTip.InnerDec then
    elseif type == Define.GuideTip.OutDec then
      self.imgGuideChooseHouse:SetVisible(visible)
    end
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_LOAD_WORLD_END, function()
    print("aaaaaaaaaaaaaaaaa", Me.map.name)
    if Me.map.name == "map_party" then
      Me:createClientManorEntity()
    end
    self.btnDecoration:SetVisible(false)
    if Me.map.id == Me:getHouseObjId("homeMap") then
      self.btnDecoration:SetVisible(true)
      UI:getWnd("decorationHouse").cameraSlider:SetProgress(0.5)
      UI:getWnd("decorationHouse").cameraYaw = nil
      UI:getWnd("decorationHouse").outdoorCameraYaw = nil
      UI:getWnd("decorationHouse").cameraPos = nil
      UI:getWnd("decorationHouse").outdoorCameraPos = nil
    end
    if Me.map.cfg.mapReachDistance then
      Blockman.instance:setReachDistance(Me.map.cfg.mapReachDistance)
      Me:setProp("reachDistance", Me.map.cfg.mapReachDistance)
    end
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_CURRENT_PET_CHANGES, function(id)
    self:updateRidingOperation(id)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_OPEN_PET_HATCHING_UI, function()
    if not (self.eggBoxName and self.eggBoxType) or not self.eggBoxIndex then
      return
    end
    Shop.Buy(self.eggBoxName, {
      boxType = self.eggBoxType,
      boxIndex = self.eggBoxIndex
    })
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_HOOK_GOLD_TIP, function(num)
    if not num or num <= 0 then
      return
    end
    self:showHookGoldTip(num)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_REFRESH_RECOMMEND_SHOP_ENTRANCE, function()
    self:initRecommendShopEntrance()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TIMER_COUNT_DOWN_FINISH, function(name)
    local data = self.recItemsAdapter.data
    if 0 < #data then
      local needRefresh = false
      for _, data in pairs(data) do
        if data.shopName == name then
          needRefresh = true
          break
        end
      end
      if needRefresh then
        self:initRecommendShopEntrance()
        return false
      end
      return true
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DISTANCE_INTERACTION, function(playerInfo)
    if not playerInfo then
      self.lytDistanceContent:SetVisible(false)
      return
    end
    self.lytDistanceContent:SetVisible(true)
    self.txtDistancePlayer:SetText(playerInfo.name)
    self.distancePlayerUserId = playerInfo.userId
    if FriendManager.friendsMap[playerInfo.userId] then
      self.btnDistanceFriend:SetEnabled(false)
      self.btnDistanceFriend:SetText(Lang:toText("ui.chat.isFriend"))
    elseif not FriendManager.CanAddFriend(self.distancePlayerUserId) then
      self.btnDistanceFriend:SetEnabled(false)
      self.btnDistanceFriend:SetText(Lang:toText("ui.chat.addFriend"))
    else
      self.btnDistanceFriend:SetEnabled(true)
      self.btnDistanceFriend:SetText(Lang:toText("ui.chat.addFriend"))
    end
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_OPEN_CARD, function(playerId)
    UI:openWnd("card", playerId)
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_NEWCOMER_GUIDE_FINISHED, function(playerId)
    self.btnParty:SetVisible(true)
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_UPDATE_PARTY_MASTER_USER, function()
    self:showPartyInfo()
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_MAIN_SYSTEM_BTN_SHOW, function()
    self.itemsAdapter:notifyDataChange()
    LimitedTimeActivityGameMgr:refreshLimitedTimeActivityBtnRedDot()
  end)
end

function WinGameMain:showPartyInfo()
  local userId = Me:getPartyMasterId()
  local playerInfo = Game.GetPlayerByUserId(userId)
  if playerInfo and playerInfo.name then
    self.txtPartyMaster:SetVisible(true)
    self.txtPartyMaster:SetText(Lang:toText({
      "gui_partying_tip",
      playerInfo.name
    }))
  end
  self.lytPartyVoice:SetVisible(true)
end

function WinGameMain:initRecommendShopEntrance()
  self.recItemsAdapter:clearItems()
  local showTimeData = Me:getRecommendShowTime()
  local data = {}
  for shopName, showEndTime in pairs(showTimeData) do
    if showEndTime > os.time() then
      local cfg = Shop.Cfg(shopName)
      if cfg then
        data[#data + 1] = {shopName = shopName, showEndTime = showEndTime}
      end
    end
  end
  if 0 < #data then
    self.lytRecommendEntrance:SetWidth({
      0,
      #data * (REC_ENTRANCE_SIZE + REC_ENTRANCE_SPACE)
    })
    self.recItemsAdapter:setData(data)
  end
end

function WinGameMain:updateRidingOperation(id)
  if id == 0 then
    self.llRidingOperation:SetVisible(false)
    return
  end
  self.llRidingOperation:SetVisible(true)
  self.btnRidingFlight:SetVisible(false)
  local pet = Me:getPetDataByPetId(id)
  local flyImg = ""
  local rideImg = ""
  if not pet then
    self.btnRidingFlight:SetImage(flyImg)
    self.btnRidingSwitch:SetImage(rideImg)
    return
  end
  local skillStatus = PetConfig:getPetSkillStatus(pet.cfgId, pet.level)
  self.petCanRide = false
  self.petCanFly = false
  local specialSkillId
  for _, skill in pairs(skillStatus or {}) do
    if skill.skillId == Define.PetSkill.Ride then
      rideImg = "set:g2042_operation_button.json image:btn_0_ride_normal"
      self.petCanRide = skill.status
    elseif skill.skillId == Define.PetSkill.Flight then
      flyImg = "set:g2042_operation_button.json image:btn_0_fly_normal"
      self.petCanFly = skill.status
    else
      specialSkillId = skill.skillId
    end
  end
  self.isRide = pet.isRide
  self.isFly = pet.isFly
  if pet.isRide then
    self.btnRidingFlight:SetVisible(true)
    rideImg = "set:g2042_operation_button.json image:btn_0_ride_on"
    self:stopDance()
    UI:closeWnd("dance")
  end
  if pet.isFly then
    flyImg = "set:g2042_operation_button.json image:btn_0_fly_on"
  end
  self.btnRidingSwitch:SetImage(rideImg)
  self.btnRidingSwitch:setProgram(self.petCanRide and "NORMAL" or "GRAY")
  self.effectRiding:SetVisible(self.petCanRide and not Me.clickRide)
  self.btnRidingFlight:SetImage(flyImg)
  self.btnRidingFlight:setProgram(self.petCanFly and "NORMAL" or "GRAY")
  self.lytDance:SetVisible(not pet.isRide)
  self.petSkillName = nil
  self.lytPetSkill:SetVisible(specialSkillId and pet.isRide)
  if specialSkillId then
    local skillInfo = PetConfig:getPetSkillInfo(specialSkillId)
    if skillInfo then
      self.petSkillName = skillInfo.skillName
      self.btnPetSkill:SetNormalImage(skillInfo.unlockIcon)
      self.btnPetSkill:SetPushedImage(skillInfo.unlockIcon)
    end
  end
  self.llRidingOperation:SetVisible(rideImg ~= "")
  if next(Me:data("passengers")) then
    self.llRidingOperation:SetVisible(false)
  end
end

function WinGameMain:rideCurrentPet()
  Me:sendPacket({pid = "RidingPet"})
end

function WinGameMain:cancelRide()
  Me:sendPacket({pid = "CancelRide"})
end

function WinGameMain:initView()
  self:initRecommendShopEntrance()
end

function initTimer(self)
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._timer = {}
end

local function initSomeData(self)
  for _, fun in pairs(self._allEvent or {}) do
    fun()
  end
  self._allEvent = {}
  initTimer(self)
end

function WinGameMain:onHide()
  UI:closeWnd("gameMain")
end

function WinGameMain:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("gameMain")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinGameMain:onOpen()
  initSomeData(self)
  self:subscribeEvent()
  self:initView()
end

function WinGameMain:onClose()
  initSomeData(self)
  if self.hookGoldAni then
    UIAnimationManager:stop(self.hookGoldAni)
  end
end

function WinGameMain:toggleBuiltinGameInfoMoneyItems(data, switch)
  switch = switch == nil and true or switch
  local moneyItems = self:child("moneyItems")
  if not self.builtinGame.showTimeoutCd or data and data.force then
    if self.builtinGame.CDWidget then
      self.lytBuiltinGameCD:RemoveChildWindow1(self.builtinGame.CDWidget)
      self.builtinGame.CDWidget:invoke("destroy")
    end
    if self.builtinGame.CDAni then
      self.builtinGame.CDAni()
    end
    if self.builtinGame.showTimeoutCd then
      self.builtinGame.showTimeoutCd()
    end
    if self.builtinGame.widgetAni then
      UIAnimationManager:stop(self.builtinGame.widgetAni)
    end
    self.builtinGame = {}
    self.imgBuiltinGame:SetVisible(false)
    moneyItems:SetVisible(switch and not UI:isOpen("builtinGameReward"))
  end
end

local function showBuiltinGameTimeout(self, showTimeOut)
  if self.builtinGame.showTimeoutCd then
    self.builtinGame.showTimeoutCd()
  end
  for _, v in pairs(self.collectItems) do
    v.root:SetVisible(false)
  end
  self.txtBuiltinGameTimeout:SetText(Lang:toText("gui_builtin_game_timeout"))
  self.imgBuiltinGameTimeout:SetVisible(true)
  local startT = os.time()
  self.builtinGame.showTimeoutCd = World.LightTimer("toggleBuiltinGameInfo_CdTimer", 20, function()
    if os.time() - startT >= showTimeOut then
      self:toggleBuiltinGameInfoMoneyItems({force = true})
      return false
    end
    return true
  end)
end

function WinGameMain:toggleMoneyItemsBuiltinGameInfo(data)
  local moneyItems = self:child("moneyItems")
  if not data or not next(data) then
    self:toggleBuiltinGameInfoMoneyItems(data)
    return false
  end
  if data.showTimeOut then
    showBuiltinGameTimeout(self, data.showTimeOut)
    return false
  end
  local cfg = BuiltinGameManagerConfig:getTypeData(data.typ)
  if not cfg or not next(cfg) then
    Lib.logError("not BuiltinGameManagerConfig:getTypeData, type = ", data.typ)
    return false
  end
  if self.builtinGame.showTimeoutCd then
    self.builtinGame.showTimeoutCd()
  end
  if not self.builtinGame.CDWidget then
    self.builtinGame.CDWidget = UIMgr:new_widget("timerCountDown", "BuiltinGameCD" .. data.typ, data.startTS, cfg.taskCd, "second_without_unit", World.cfg.CustomTextColor.BuiltinGameCD)
    self.builtinGame.CDWidget:invoke("setTextFontSize", "HT20")
    self.lytBuiltinGameCD:AddChildWindow(self.builtinGame.CDWidget)
  end
  if not self.builtinGame.CDAni then
    local radius = self.imgBuiltinGameCDRing:GetWidth()[2] / 2
    self.builtinGame.CDAni = self.imgBuiltinGameCDRing:setRing(cfg.taskCd * 20, 1, radius - 10, radius)
  end
  moneyItems:SetVisible(false)
  self.imgBuiltinGameTimeout:SetVisible(false)
  self.imgBuiltinGame:SetVisible(true)
  return true
end

local function playPopAni(self, widget)
  if self.builtinGame.widgetAni then
    UIAnimationManager:stop(self.builtinGame.widgetAni)
  end
  self.builtinGame.widgetAni = UIAnimationManager:play(widget, "pop")
end

local function syncBuiltinGameVal(self, contents, data, oldData)
  for k, v in pairs(data.val) do
    local content = contents[k]
    if data.typ == Define.BuiltinGameType.Meituan then
      content.complete:SetVisible(v.complete)
      if v.complete then
        playPopAni(self, content.complete)
      end
    elseif data.typ == Define.BuiltinGameType.Fruit and contents[v.fruitType] then
      local csvCount = BuiltinGameManagerConfig:getTypeFinishCount(data.typ, v.fruitType)
      content = contents[v.fruitType]
      content.icon:SetImage(Define.FruitIcon[v.fruitType])
      content.count:SetText(v.count .. "/" .. csvCount)
      if v.count == csvCount then
        local rgba = World.cfg.CustomTextColor.FruitFullRgba
        content.count:SetTextColor(rgba and {
          rgba[1] / 255,
          rgba[2] / 255,
          rgba[3] / 255,
          rgba[4] / 255
        } or {
          1,
          0,
          0,
          1
        })
      elseif v.count == 0 then
        local rgba = World.cfg.CustomTextColor.FruitNotFullRgba
        content.count:SetTextColor(rgba and {
          rgba[1] / 255,
          rgba[2] / 255,
          rgba[3] / 255,
          rgba[4] / 255
        } or {
          1,
          0,
          0,
          1
        })
      end
      if oldData and v.count ~= oldData.val[k].count then
        playPopAni(self, content.icon)
      end
    end
  end
end

function WinGameMain:trySyncBuiltinGameVal(data, oldData)
  if not self:toggleMoneyItemsBuiltinGameInfo(data) then
    return
  end
  local contents
  for k, v in pairs(self.collectItems) do
    local visible = false
    if k == data.typ then
      visible = true
      contents = v.contents
    end
    v.root:SetVisible(visible)
  end
  if not contents then
    return
  end
  syncBuiltinGameVal(self, contents, data, oldData)
end

function WinGameMain:showHookGoldTip(num)
  if self.hookGoldAni then
    UIAnimationManager:stop(self.hookGoldAni)
  end
  self.txtHookGoldTip:SetText(string.format(Lang:toText("gui_hook_gold_tip_text"), num))
  self.lytHookGoldTip:SetVisible(true)
  self.hookGoldAni = UIAnimationManager:play(self.lytHookGoldTip, "hookGoldTipMove", function()
    self:hideHookGoldTip()
  end)
  self.lytHookGoldTip:SetVisible(true)
end

function WinGameMain:hideHookGoldTip()
  if self.hookGoldAni then
    UIAnimationManager:stop(self.hookGoldAni)
  end
  self.lytHookGoldTip:SetVisible(false)
end

function WinGameMain:setPhoneBtnVisible(visible)
  self:child("GameMain-Phone"):SetVisible(visible)
end

return WinGameMain
