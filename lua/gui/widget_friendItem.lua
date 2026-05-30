local widget_base = require("ui.widget.widget_base")
local WidgetFriendItem = Lib.derive(widget_base)
local defaultAvatar = World.cfg.defaultAvatar or "set:default_icon.json image:header_icon"
local operationType = FriendManager.operationType
local canCrossServerInvite = World.cfg.canCrossServerInvite or true
local canCrossServerVisit = World.cfg.canCrossServerVisit or true
local GameId = World.GameName

function WidgetFriendItem:init()
  widget_base.init(self, "FriendItem.json")
  self._allEvent = {}
  self._timer = {}
  operationType.TRANSFER = "TRANSFER"
  self:initUI()
end

function WidgetFriendItem:initUI()
  self.type = 0
  self.imgHead = self:child("FriendItem-Head")
  self.imgSex = self:child("FriendItem-Sex-Icon")
  self.txtName = self:child("FriendItem-Name")
  self.txtLang = self:child("FriendItem-Lang")
  self.btnInfo = self:child("FriendItem-Btn-Info")
  self.btnView = {}
  self.btnView[Define.FriendTabType.Request] = self:child("FriendItem-Request-View")
  self.btnYes = self:child("FriendItem-Btn-Yes")
  self.btnNo = self:child("FriendItem-Btn-No")
  self.btnView[Define.FriendTabType.Near] = self:child("FriendItem-Near-View")
  self.btnTransfer = self:child("FriendItem-Btn-Transfer")
  self.btnAdd = self:child("FriendItem-Btn-Add")
  self.btnView[Define.FriendTabType.Friend] = self:child("FriendItem-Friend-View")
  self.btnTransferFriend = self:child("FriendItem-Btn-Transfer-Friend")
  self.btnInvite = self:child("FriendItem-Btn-Invite")
  self.btnDelete = self:child("FriendItem-Btn-Delete")
  self.imgOffLine = self:child("FriendItem-OffLine")
  self:child("FriendItem-OffLine-Text"):SetText(Lang:toText("gui_friend_offline_text"))
  self.redDot = self:child("FriendItem-Red-Dot")
  self.redDot:SetVisible(false)
end

function WidgetFriendItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnInfo, UIEvent.EventButtonClick, function()
    UI:openWnd("card", self.userId)
  end)
  if self.type == Define.FriendTabType.Friend then
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnTransferFriend, UIEvent.EventButtonClick, function()
      if not FriendManager.CanVisit(self.userId) then
        Client.ShowTip(3, Lang:toText("gui_already_visit_text"), 40)
        return
      end
      self:friendOperation(operationType.TRANSFER)
    end)
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnInvite, UIEvent.EventButtonClick, function()
      if not FriendManager.CanInvite(self.userId) then
        Client.ShowTip(3, Lang:toText("gui_already_invite_text"), 40)
        return
      end
      self:friendOperation(operationType.INVITE)
    end)
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnDelete, UIEvent.EventButtonClick, function()
      Me:showCommonDialog({
        leftText = "cancel",
        rightText = "sure",
        msgText = "gui_delete_friend_tip",
        titleText = "gui_delete_friend_title"
      }, function(isSure)
        if isSure then
          self:friendOperation(operationType.DELETE)
        end
      end)
    end)
  elseif self.type == Define.FriendTabType.Near then
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnTransfer, UIEvent.EventButtonClick, function()
      if not FriendManager.CanVisit(self.userId) then
        Client.ShowTip(3, Lang:toText("gui_already_visit_text"), 40)
        return
      end
      self.doNotCrossServer = true
      self:friendOperation(operationType.TRANSFER)
    end)
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnAdd, UIEvent.EventButtonClick, function()
      if self.btnAdd:IsEnabled() then
        Client.ShowTip(3, Lang:toText("gui_already_add_friend_text1"), 40)
      else
        Client.ShowTip(3, Lang:toText("gui_already_add_friend_text2"), 40)
      end
      if not FriendManager.CanAddFriend(self.userId) then
        return
      end
      if self:friendOperation(operationType.ADD_FRIEND) then
        FriendManager.UpdateCdTime(self.userId, operationType.ADD_FRIEND)
        self:setCd(self.btnAdd, operationType.ADD_FRIEND)
      end
    end)
  elseif self.type == Define.FriendTabType.Request then
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnYes, UIEvent.EventButtonClick, function()
      Me:reportRespond()
      Me:removeReadRequest({
        self.userId
      })
      self:friendOperation(operationType.AGREE)
      Client.ShowTip(3, Lang:toText("gui_friend_tip_agree"), 40)
    end)
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnNo, UIEvent.EventButtonClick, function()
      Me:reportRespond()
      Me:removeReadRequest({
        self.userId
      })
      self:friendOperation(operationType.REFUSE)
      Client.ShowTip(3, Lang:toText("gui_friend_tip_refuse"), 40)
    end)
  end
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_FRIEND_OPERATION_CD_TIME, function(id, operation)
    if id ~= self.userId or self.type == Define.FriendTabType.Request then
      return
    end
    if self.type == Define.FriendTabType.Friend then
      if operation == operationType.VISIT then
        self:setCd(self.btnTransferFriend, operationType.VISIT)
      elseif operation == operationType.INVITE then
        self:setCd(self.btnInvite, operationType.INVITE)
      end
    elseif self.type == Define.FriendTabType.Near then
      if operation == operationType.VISIT then
        self:setCd(self.btnTransfer, operationType.VISIT)
      elseif operation == operationType.ADD_FRIEND then
        self:setCd(self.btnAdd, operationType.ADD_FRIEND)
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_FRIEND_CP_DATA, function()
    self:refreshCPTips()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_FRIEND_UPDATE_STATUS, function(uId, status)
    if self.data and uId == self.userId and self.type == Define.FriendTabType.Friend then
      self:refreshOnlineState()
    end
  end)
end

function WidgetFriendItem:onDataChanged(data)
  self:clear()
  if not data.type then
    return
  end
  self.data = data
  self.userId = data.userId
  self.type = data.type
  self.imgHead:SetImage(defaultAvatar)
  local picUrl = data.picUrl
  if picUrl and 0 < #picUrl then
    self.imgHead:SetImageUrl(picUrl)
  end
  self.imgSex:SetImage(data.sex == 1 and "set:g2042_friends.json image:img_0_male" or "set:g2042_friends.json image:img_0_female")
  self.txtName:SetText(data.nickName)
  self.txtLang:SetText(string.format("%s:%s", Lang:toText("gui_friend_lang_text"), Lang:toText(data.language or "en")))
  for i, type in pairs(Define.FriendTabType) do
    self.btnView[type]:SetVisible(type == self.type)
  end
  if self.data.isNew then
    self.redDot:SetVisible(true)
  else
    self.redDot:SetVisible(false)
  end
  if self.type == Define.FriendTabType.Friend then
    self:refreshOnlineState()
    self:setCd(self.btnInvite, operationType.INVITE)
    self:setCd(self.btnTransferFriend, operationType.VISIT)
  elseif self.type == Define.FriendTabType.Near then
    local canOperate = not FriendManager.friendsMap[self.userId]
    self.btnAdd:SetVisible(canOperate)
    self:setCd(self.btnAdd, operationType.ADD_FRIEND)
    self:setCd(self.btnTransfer, operationType.VISIT)
  end
  self:refreshCPTips()
  self:initEvent()
end

function WidgetFriendItem:refreshOnlineState()
  local isSameServer = Game.GetPlayerByUserId(self.data.userId) and true or false
  local isOnline = World.GameName == self.data.gameId or isSameServer
  self.btnTransferFriend:SetVisible(isOnline)
  self.btnInvite:SetVisible(isOnline)
  self.imgOffLine:SetVisible(not isOnline)
end

function WidgetFriendItem:refreshCPTips()
  local cardData = Me:getLocalFriendCPData(self.userId) or {}
  local cpData = cardData.cpData
  if cpData then
    self.txtName:SetText(self.data.nickName .. "     " .. Lang:toText({
      "gui_friend_cp_tips",
      cpData.name
    }))
  else
    self.txtName:SetText(self.data.nickName)
  end
end

function WidgetFriendItem:friendOperation(opType)
  if not self.userId then
    return
  end
  local selfInfo = UserInfoCache.GetCache(Me.platformUserId)
  if not selfInfo then
    Client.ShowTip(3, Lang:toText("tip.try.again"), 40)
    return false
  end
  local content = {
    userId = self.userId,
    isToHouse = true,
    nickName = selfInfo.nickName,
    fromUserId = Me.platformUserId
  }
  if opType == operationType.INVITE then
    Me:reportInvite()
    Me:sendPlayerInvite(self.userId, content, canCrossServerInvite)
  elseif opType == operationType.VISIT then
    Me:sendPlayerVisit(self.userId, content, canCrossServerVisit)
    UI:closeWnd("friend")
  elseif opType == operationType.TRANSFER then
    content.isToHouse = false
    if self.doNotCrossServer then
      canCrossServerVisit = false
      self.doNotCrossServer = nil
    end
    Me:sendPlayerVisit(self.userId, content, canCrossServerVisit)
    UI:closeWnd("friend")
  else
    AsyncProcess.FriendOperation(opType, self.userId)
  end
  return true
end

function WidgetFriendItem:clear()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
end

function WidgetFriendItem:onDestroy()
  self:clear()
end

function WidgetFriendItem:setCd(btn, type)
  local time = FriendManager.GetLastCdTime(self.userId, type)
  btn:SetEnabled(true)
  if time <= 0 then
    return
  end
  btn:SetEnabled(false)
  self._timer[#self._timer + 1] = Me:lightTimer("friendBtnCdTime", time * 20, function()
    btn:SetEnabled(true)
  end)
end

return WidgetFriendItem
