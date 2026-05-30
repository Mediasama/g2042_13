local WinCard = M
local PetConfig = T(Config, "PetConfig")
local maxPhotoCount = World.cfg.maxPhotoCount or 6
local CPBtnImg = {
  [Define.PlayerRelationship.None] = "set:g2042_business_card.json image:img_0_add_friend",
  [Define.PlayerRelationship.CP] = "set:g2042_business_card.json image:img_0_add_friend",
  [Define.PlayerRelationship.Friend] = "set:g2042_business_card.json image:img_0_bind_cp"
}

function WinCard:init()
  WinBase.init(self, "Card.json")
  self:initUI()
  self:initEvent()
end

function WinCard:initUI()
  self.imgBg = self:child("Card-Card-Bg")
  self.lytPlayerMsgContent = self:child("Card-Player-Msg-Content")
  self.imgHeadBg = self:child("Card-HeadBg")
  self.imgHead = self:child("Card-Head")
  self.imgSexIcon = self:child("Card-Sex-Icon")
  self.txtLang = self:child("Card-Lang")
  self.txtName = self:child("Card-Name")
  self.imgGoodImg = self:child("Card-Good-Img")
  self.btnGoodBtn = self:child("Card-Good-Btn")
  self.imgAutographBg = self:child("Card-Autograph-Bg")
  self.txtAutographText = self:child("Card-Autograph-Text")
  self.btnEditBtn = self:child("Card-Edit-Btn")
  self.txtGoodText = self:child("Card-Good-Text")
  self.imgLine1 = self:child("Card-Line1")
  self.txtPhotoTitle = self:child("Card-Photo-Title")
  self.lytPhotoLayout = self:child("Card-Photo-Layout")
  self.imgLine2 = self:child("Card-Line2")
  self.btnCPBtn = self:child("Card-CP-Btn")
  self.imgCPBtnImg = self:child("Card-CP-Btn-Img")
  self.txtCPBtnText = self:child("Card-CP-Btn-Text")
  self.btnPrivateChatBtn = self:child("Card-PrivateChat-Btn")
  self.imgPrivateChatBtnImg = self:child("Card-PrivateChat-Btn-Img")
  self.txtPrivateChatBtnText = self:child("Card-PrivateChat-Btn-Text")
  self.lytCPContent = self:child("Card-CP-Content")
  self.imgCPContentBg = self:child("Card-CP-Content-Bg")
  self.imgCPHeadBg = self:child("Card-CP-HeadBg")
  self.imgCPHead = self:child("Card-CP-Head")
  self.imgCPSex = self:child("Card-CP-Sex")
  self.txtCPName = self:child("Card-CP-Name")
  self.lytActorContent = self:child("Card-Actor-Content")
  self.actorLeftRoleActor = self:child("Card-Left-Role-Actor")
  self.actorRightRoleActor = self:child("Card-Right-Role-Actor")
  self.actorLeftPetActor = self:child("Card-Left-Pet-Actor")
  self.actorRightPetActor = self:child("Card-Right-Pet-Actor")
  self.btnCloseBtn = self:child("Card-Close-Btn")
  self.btnTakePhotoBtn = self:child("Card-TakePhoto-Btn")
  self:initPhotoList()
end

function WinCard:initEvent()
  self:subscribe(self.btnGoodBtn, UIEvent.EventButtonClick, function()
    if self.userId and self.userId ~= Me.platformUserId then
      Me:sendPacket({
        pid = "GiveLikeByCard",
        targetId = self.userId
      }, function(isSuccess)
        if isSuccess then
          self.btnGoodBtn:SetVisible(false)
        end
      end)
    end
  end)
  self:subscribe(self.imgAutographBg, UIEvent.EventWindowClick, function()
    if self.userId ~= Me.platformUserId then
      return
    end
    UI:openWnd("cardAutograph")
  end)
  self:subscribe(self.imgCPHeadBg, UIEvent.EventWindowClick, function()
    if not self.cpData then
      if self.userId == Me.platformUserId then
        Me:showCentreTip({
          tip = "gui_not_have_cp_tips",
          duration = 2
        })
      else
        Me:showCentreTip({
          tip = "gui_not_have_cp_tips_other",
          duration = 2
        })
      end
    else
      self:initView(self.cpData.userId)
    end
  end)
  self:subscribe(self.txtCPName, UIEvent.EventWindowClick, function()
    if self.cpData then
      self:initView(self.cpData.userId)
    end
  end)
  self:subscribe(self.btnPrivateChatBtn, UIEvent.EventButtonClick, function()
    Lib.emitEvent(Event.EVENT_OPEN_PRIVATE_CHAT, self.userId)
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnTakePhotoBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
    if UI:isOpen("phone") then
      UI:closeWnd("phone")
    end
    if Me.cameraTimer then
      Me.cameraTimer()
    end
    Me.cameraTimer = Me:lightTimer("open_camera_close_photo", tonumber(World.cfg.phoneActionTime.play2Away), function()
      Me:startCameraMode()
    end)
  end)
end

function WinCard:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_GET_CARD_DATA_BY_USERID_SUCCESS, function(data)
    self:setActorView(data.cardData, data.userId)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CARD_DATA_CHANGE, function(cardData)
    self:refreshBtn()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CARD_AUTOGRAPH_UPDATE, function(msg)
    self:setAutograph(msg)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CARD_ADD_CP_SUCCESS, function(data)
    self:setActorView(data.cardData, data.userId)
    self:setActorView(data.cpCardData, data.cpUserId)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CARD_REMOVE_CP, function(userIds)
    for _, id in pairs(userIds) do
      if id == self.userId then
        self:resetCPData()
        self.cpData = nil
        break
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_FRIEND_OPERATION_CLIENT, function(opType, userId)
    if opType == "AGREE" and userId == self.userId then
      self:refreshBtn()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_LIKE_NUM_UPDATE, function(objID, num)
    local player = Game.GetPlayerByUserId(self.userId)
    if objID == player.objID then
      self.txtGoodText:SetText(num or 0)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_REFRESH_PHOTO, function(packet)
    self:updatePhotoList(packet.cardData.photoList)
  end)
end

function WinCard:initView(userId)
  self:resetCPData()
  self.photoGridAdapter:clearItems()
  self.actorLeftRoleActor:SetActor1("", "")
  self.actorLeftPetActor:SetActor1("", "")
  self.txtAutographText:SetText("")
  self.txtGoodText:SetText("")
  self.btnCPBtn:SetVisible(false)
  self.btnPrivateChatBtn:SetVisible(false)
  self.btnCPBtn:SetEnabled(true)
  if userId == nil then
    self.userId = Me.platformUserId
  else
    self.userId = userId
  end
  self.btnEditBtn:SetVisible(self.userId == Me.platformUserId)
  self.btnTakePhotoBtn:SetVisible(self.userId == Me.platformUserId)
  if self.userId == Me.platformUserId then
    self.btnGoodBtn:SetVisible(false)
  else
    self.btnGoodBtn:SetVisible(Me:checkCanLike(self.userId))
  end
  AsyncProcess.CardGetPlayerActorInfo(self.userId, function(data)
    self:setCardData(data)
    if self.userId then
      Me:sendPacket({
        pid = "GetCardDataByUserId",
        userId = self.userId
      })
    end
  end)
  if self.userId == Me.platformUserId then
    local cardData = Me:getCardData() or {}
    self:updatePhotoList(cardData.photoList)
  end
end

function WinCard:updatePhotoList(photoList)
  photoList = photoList or {}
  self.photoGridAdapter:clearItems()
  for i = 1, maxPhotoCount do
    local url = photoList[i]
    local data = self.photoList[i]
    if data == nil then
      data = {}
      self.photoList[i] = data
    end
    data.url = url
    data.index = i
    data.userId = self.userId
  end
  self.photoGridAdapter:setData(self.photoList)
  Me:data("main").curCardPhotoList = self.photoList
  Lib.emitEvent(Event.EVENT_REFRESH_PHOTO_LIST)
end

function WinCard:initPhotoList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.photoGrid = UIMgr:new_widget("grid_view", self.lytPhotoLayout)
  self.photoGrid:InitConfig(15 * ratio, 13 * ratio, 3)
  self.photoGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.photoGridAdapter = UIMgr:new_adapter("cardPhotoItem", 177 * ratio, 99 * ratio)
  self.photoGrid:invoke("setAdapter", self.photoGridAdapter)
  self.photoList = {}
end

function WinCard:showPet(userId, petData)
  if petData then
    local actorWnd
    if self.userId == userId then
      actorWnd = self.actorLeftPetActor
    else
      actorWnd = self.actorRightPetActor
    end
    local actorName, skinName = PetConfig:getActorAndSkin(petData.cfgId, petData.level)
    if actorName then
      actorWnd:SetActor1(actorName, "idle")
    end
    if skinName then
      for k, v in pairs(skinName) do
        actorWnd:UseBodyPart(k, v)
      end
    end
  end
end

function WinCard:resetCPData()
  self.txtCPName:SetText("")
  self.imgCPHead:SetVisible(false)
  self.actorRightRoleActor:SetActor1("", "")
  self.actorRightPetActor:SetActor1("", "")
end

function WinCard:refreshBtn()
  if self.userId then
    local relationship = Me:getPlayerRelationship(self.userId)
    self:setCPBtnData(relationship)
    if self.userId ~= Me.platformUserId then
      self.btnPrivateChatBtn:SetVisible(true)
    else
      self.btnPrivateChatBtn:SetVisible(false)
    end
  else
    self.btnPrivateChatBtn:SetVisible(false)
    self.btnCPBtn:SetVisible(false)
  end
end

function WinCard:setCardData(data)
  self.currPlayerActorInfo = data
  if data then
    self.txtName:SetText(data.nickName)
    self.imgSexIcon:SetImage(data.sex == 1 and "set:g2042_friends.json image:img_0_male" or "set:g2042_friends.json image:img_0_female")
    self.txtLang:SetText(string.format("%s:%s", Lang:toText("gui_friend_lang_text"), Lang:toText(data.language or "en")))
    if data.picUrl and #data.picUrl > 0 then
      self.imgHead:SetImageUrl(data.picUrl)
    else
      self.imgHead:SetImage("set:default_icon.json image:header_icon")
    end
    self.txtPhotoTitle:SetText(Lang:toText("gui_card_title_photo"))
    self.txtCPBtnText:SetText(Lang:toText("gui_card_cp_btn_text"))
    self.txtPrivateChatBtnText:SetText(Lang:toText("gui_card_private_btn_text"))
    if Me.platformUserId == self.userId then
      self:showActor(self:getPlayerActorName(self.currPlayerActorInfo.sex), 1, nil, self.currPlayerActorInfo.skin)
      local petId = Me:getCurCarryPetId()
      local petData = Me:getPetDataByPetId(petId)
      self:showPet(self.userId, petData)
    end
  end
end

function WinCard:refreshCPData(cardData, userId)
  if userId then
    AsyncProcess.CardGetPlayerActorInfo(userId, function(data)
      self.txtCPName:SetText(data.nickName)
      self.imgCPHead:SetVisible(true)
      self.imgCPSex:SetImage(data.sex == 1 and "set:g2042_friends.json image:img_0_male" or "set:g2042_friends.json image:img_0_female")
      if data.picUrl and #data.picUrl > 0 then
        self.imgCPHead:SetImageUrl(data.picUrl)
      else
        self.imgCPHead:SetImage("set:default_icon.json image:header_icon")
      end
      self:showActor(self:getPlayerActorName(data.sex), 2, nil, data.skin)
    end)
  end
  if cardData and cardData.petData then
    self:showPet(userId, cardData.petData)
  end
end

function WinCard:setActorView(cardData, userId)
  if userId == self.userId then
    self:refreshBtn()
    if cardData then
      self:setAutograph(cardData.autograph)
      self.cpData = cardData.cpData
      self.txtGoodText:SetText(cardData.likeNum or 0)
      if userId ~= Me.platformUserId then
        local petData = cardData.petData
        self:showActor(self:getPlayerActorName(self.currPlayerActorInfo.sex), 1, nil, self.currPlayerActorInfo.skin)
        self:showPet(userId, petData)
        self:updatePhotoList(cardData.photoList)
      end
    else
      self:setAutograph(nil)
    end
  else
    self:refreshCPData(cardData, userId)
  end
end

function WinCard:setAutograph(msg)
  if msg == nil or msg == "" then
    self.txtAutographText:SetText(Lang:toText("gui_autograph_default_text"))
  else
    self.txtAutographText:SetText(msg)
  end
end

function WinCard:getPlayerActorName(sex)
  local actorName
  if sex == 1 then
    actorName = "g2042_boy.actor"
  else
    actorName = "g2042_girl.actor"
  end
  return actorName
end

function WinCard:showActor(actorName, pos, action, skin)
  action = action or "idle"
  local actorWnd
  if pos == 2 then
    actorWnd = self.actorRightRoleActor
  else
    actorWnd = self.actorLeftRoleActor
  end
  actorWnd:SetVisible(true)
  actorWnd:SetActor1(actorName, action)
  for k, v in pairs(skin) do
    if v == "" then
      actorWnd:UnloadBodyPart(k)
    else
      actorWnd:UseBodyPart(k, v)
    end
  end
end

function WinCard:setCPBtnData(type)
  self:unsubscribe(self.btnCPBtn)
  if type == Define.PlayerRelationship.Me then
    if Me:isHaveCP() then
      self.btnCPBtn:SetNormalImage("set:g2042_business_card.json image:btn_9_button")
      self.btnCPBtn:SetPushedImage("set:g2042_business_card.json image:btn_9_button")
      self.btnCPBtn:SetEnabled(true)
      self.btnCPBtn:SetVisible(true)
      self.txtCPBtnText:SetText(Lang:toText("gui.card.removeCP"))
      self.imgCPBtnImg:SetImage("set:g2042_business_card.json image:img_0_remove_cp")
      self:subscribe(self.btnCPBtn, UIEvent.EventButtonClick, function()
        Me:showCommonDialog({
          leftText = "cancel",
          rightText = "sure",
          msgText = "gui_dialog_card_remove_cp",
          titleText = "gui_common_dialog_title"
        }, function(isSure)
          if isSure then
            Me:sendPacket({pid = "RemoveCP"})
          end
        end)
      end)
    else
      self.btnCPBtn:SetVisible(false)
    end
  elseif type == Define.PlayerRelationship.Friend then
    self.imgCPBtnImg:SetImage(CPBtnImg[type])
    if Me:isHaveCP() then
      self.btnCPBtn:SetVisible(false)
    else
      self.btnCPBtn:SetNormalImage("set:g2042_business_card.json image:btn_9_button2")
      self.btnCPBtn:SetPushedImage("set:g2042_business_card.json image:btn_9_button2")
      self.btnCPBtn:setEnabled(true)
      self.btnCPBtn:SetVisible(true)
      self.txtCPBtnText:SetText(Lang:toText("gui_card_cp_btn_text"))
      self:subscribe(self.btnCPBtn, UIEvent.EventButtonClick, function()
        Me:sendPacket({
          pid = "InviteCP",
          userId = self.userId
        })
      end)
    end
  elseif type == Define.PlayerRelationship.CP then
    self.imgCPBtnImg:SetImage(CPBtnImg[type])
    self.btnCPBtn:SetVisible(false)
  elseif type == Define.PlayerRelationship.None then
    self.btnCPBtn:SetNormalImage("set:g2042_business_card.json image:btn_9_button")
    self.btnCPBtn:SetPushedImage("set:g2042_business_card.json image:btn_9_button")
    self.imgCPBtnImg:SetImage(CPBtnImg[type])
    self.btnCPBtn:SetEnabled(true)
    self.btnCPBtn:SetVisible(true)
    self.txtCPBtnText:SetText(Lang:toText("ui.chat.addFriend"))
    self:subscribe(self.btnCPBtn, UIEvent.EventButtonClick, function()
      if not FriendManager.CanAddFriend(self.userId) then
        return
      end
      AsyncProcess.FriendOperation(FriendManager.operationType.ADD_FRIEND, self.userId)
      FriendManager.UpdateCdTime(self.userId, FriendManager.operationType.ADD_FRIEND)
    end)
  end
end

function WinCard:onHide()
  UI:closeWnd("card")
end

function WinCard:onShow(isShow, userId)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("card", userId)
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinCard:onOpen(userId)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(userId)
end

function WinCard:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.userId = nil
  self.currPlayerActorInfo = nil
  self.cpData = nil
end

return WinCard
