local WinFriend = M
local operationType = FriendManager.operationType
local GameId = World.GameName
local playerImgPool = {}
local NoneTip = {
  [Define.FriendTabType.Friend] = "gui_none_friend_tip",
  [Define.FriendTabType.Near] = "gui_none_near_tip",
  [Define.FriendTabType.Request] = "gui_none_request_tip"
}
local PlayerState = {LogIn = 0, Logout = 1}

function WinFriend:init()
  WinBase.init(self, "Friend.json")
  self:initUI()
  self:initEvent()
end

function WinFriend:initUI()
  self.tipId = 0
  self.isFirst = true
  self.btnClose = self:child("Friend-Close")
  self.dataList = {}
  self.tipList = {}
  self.tipInfoList = {}
  self.friendRed = {}
  self.redDotNum = {}
  self.newFriends = {}
  self.tabList = {}
  self.tabList[Define.FriendTabType.Friend] = self:child("Friend-Friend-Btn")
  self.tabList[Define.FriendTabType.Near] = self:child("Friend-Near-Btn")
  self.tabList[Define.FriendTabType.Request] = self:child("Friend-Request-Btn")
  self.tabList[Define.FriendTabType.Friend]:SetText(Lang:toText("gui_tab_friend_text"))
  self.tabList[Define.FriendTabType.Near]:SetText(Lang:toText("gui_tab_near_text"))
  self.tabList[Define.FriendTabType.Request]:SetText(Lang:toText("gui_tab_request_text"))
  for i, type in pairs(Define.FriendTabType) do
    self.tabList[type]:SetTextColor({
      0.8235294117647058,
      0.8823529411764706,
      0.9176470588235294,
      1
    })
    self.tabList[type]:SetNormalImage("set:g2042_friends.json image:tgl_9_normal")
  end
  self.lytNoneTip = self:child("Friend-None")
  self.txtNoneTip = self:child("Friend-None-Tip")
  self.lytNoneTip:SetVisible(false)
  self.lytBottomTip = self:child("Friend-Bottom-Tip")
  self.txtBottomTip = self:child("Friend-Bottom-Tip-Text")
  self.lytBottomTip:SetVisible(false)
  self.lytContent = self:child("Friend-Content")
  self.gvContent = UIMgr:new_widget("grid_view")
  self.lytContent:AddChildWindow(self.gvContent)
  self.gvContent:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.gvContent:InitConfig(0, 6, 1)
  local itemWidth = self.gvContent:GetPixelSize().x
  local itemHeight = (self.gvContent:GetPixelSize().y - 24) / 4.3
  self.contentAdapter = UIMgr:new_adapter("friendItem", itemWidth, itemHeight)
  self.gvContent:invoke("setAdapter", self.contentAdapter)
  Plugins.CallPluginFunc("redDotBuild", self.tabList[Define.FriendTabType.Request], Define.RD_KEY.FriendRequest, Define.RD_KEY.Friend, {
    offset = {x = 10, y = -10}
  })
  Plugins.CallPluginFunc("redDotBuild", self.tabList[Define.FriendTabType.Friend], Define.RD_KEY.FriendNew, Define.RD_KEY.Friend, {
    offset = {x = 10, y = -10}
  })
end

function WinFriend:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  Lib.subscribeEvent(Event.EVENT_FRIEND_OPERATION_NOTICE, function(opType, playerPlatformId)
    self:loadData()
    if opType == operationType.ADD_FRIEND then
      self:addFriendTip(Define.InviteTipType.Normal, playerPlatformId, Define.InviteMsgType.Friend)
    end
    if opType == operationType.REFUSE then
      Client.ShowTip(3, Lang:toText("tip.add.friend.be.refused"), 40)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_FINISH_LOAD_FRIEND_DATA, function()
    self:refreshData(Define.FriendTabType.Friend)
    self:refreshData(Define.FriendTabType.Near)
  end)
  Lib.subscribeEvent(Event.EVENT_FINISH_PARSE_REQUESTS_DATA, function()
    self:refreshData(Define.FriendTabType.Request)
  end)
  Lib.subscribeEvent(Event.EVENT_PLAYER_STATUS, function(status, uId, uName)
    print("EVENT_PLAYER_STATUS", status, uId, uName)
    if self.curTab ~= Define.FriendTabType.Near then
      self:refreshData(Define.FriendTabType.Near)
    end
    local data = self.dataList[Define.FriendTabType.Friend]
    if data then
      local itemData
      for _, friend in pairs(data) do
        if friend.userId == uId then
          itemData = friend
          break
        end
      end
      if status == PlayerState.LogIn then
        local info = UserInfoCache.GetCache(uId)
        if info then
          info.gameId = GameId
        end
        if itemData then
          itemData.gameId = GameId
        end
      elseif status == PlayerState.Logout then
        local info = UserInfoCache.GetCache(uId)
        if info then
          info.gameId = nil
        end
        if itemData then
          itemData.gameId = nil
        end
      end
      if UI:isOpen("friend") then
        self:updateFriendTabText(data)
      end
      Lib.emitEvent(Event.EVENT_FRIEND_UPDATE_STATUS, uId, status)
    end
  end)
  for i, type in pairs(Define.FriendTabType) do
    self:subscribe(self.tabList[type], UIEvent.EventRadioStateChanged, function()
      self:onRadioChanged(type)
    end)
  end
  Lib.subscribeEvent(Event.EVENT_UPDATE_NEAR_PLAYER, function()
    local playersInfo = Game.GetAllPlayersInfo()
    local data = {}
    for _, info in pairs(playersInfo) do
      if info.userId ~= Me.platformUserId then
        local _info = Lib.copy(UserInfoCache.GetCache(info.userId))
        if _info then
          _info.type = Define.FriendTabType.Near
          table.insert(data, _info)
        end
      end
    end
    self.dataList[Define.FriendTabType.Near] = data
    self.tabList[Define.FriendTabType.Near]:SetText(#data <= 0 and Lang:toText("gui_tab_near_text") or string.format("%s(%d)", Lang:toText("gui_tab_near_text"), #data))
  end)
  
  local function updateTipList(self, inviteTipType)
    local info = self.tipInfoList[#self.tipInfoList]
    local data = Lib.copy(UserInfoCache.GetCache(info.userId))
    if not data then
      return
    end
    data.type = info.type
    data.tipId = info.id
    data.msgType = inviteTipType
    local tip = UIMgr:new_widget("inviteTip")
    UI._desktop:AddChildWindow(tip)
    tip:SetTouchable(false)
    tip:invoke("initTip", data)
    table.insert(self.tipList, tip)
  end
  
  Lib.subscribeEvent(Event.EVENT_UPDATE_FRIEND_TIP, function()
    updateTipList(self, Define.InviteMsgType.Friend)
  end)
  Lib.subscribeEvent(Event.EVENT_UPDATE_TRANSPORT_TIP, function()
    updateTipList(self, Define.InviteMsgType.Transport)
  end)
  Lib.subscribeEvent(Event.EVENT_UPDATE_OTHER_SERVER_TRANSPORT_TIP, function()
    updateTipList(self, Define.InviteMsgType.OtherServerTransport)
  end)
  Lib.subscribeEvent(Event.EVENT_OPEN_INVITE_TRANSPORT_UI, function(data)
    local userId = data.userId
    self:addFriendTip(Define.InviteTipType.Normal, userId, Define.InviteMsgType.Transport)
  end)
  Lib.subscribeEvent(Event.EVENT_OPEN_OTHER_SERVER_INVITE_TRANSPORT_UI, function(data)
    local userId = data.userId
    self:addFriendTip(Define.InviteTipType.Normal, userId, Define.InviteMsgType.OtherServerTransport)
  end)
end

function WinFriend:recordReadRequestList()
  local data = self.dataList[Define.FriendTabType.Request]
  if not data or #data == 0 then
    return
  end
  local userIds = {}
  for _, info in pairs(data) do
    table.insert(userIds, info.userId)
  end
  Me:addReadRequest(userIds)
end

function WinFriend:onRadioChanged(type)
  self.tabList[type]:SetTextColor(self.tabList[type]:IsSelected() and {
    0.07058823529411765,
    0.2627450980392157,
    0.2784313725490196,
    1
  } or {
    0.8235294117647058,
    0.8823529411764706,
    0.9176470588235294,
    1
  })
  self.tabList[type]:SetNormalImage(self.tabList[type]:IsSelected() and "set:g2042_friends.json image:tgl_9_press" or "set:g2042_friends.json image:tgl_9_normal")
  if self.tabList[type]:IsSelected() then
    self.curTab = type
    self:updateContent()
  end
  if type == Define.FriendTabType.Friend then
    self.newFriends = {}
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendNew, 0)
  elseif type == Define.FriendTabType.Request then
    self:recordReadRequestList()
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendRequest, 0)
  elseif type == Define.FriendTabType.Near then
    self:refreshData(Define.FriendTabType.Near)
  end
end

function WinFriend:getHeadImg(userId)
  local headImg = {
    isUrl = false,
    img = "set:default_icon.json image:header_icon"
  }
  if not playerImgPool[userId] then
    AsyncProcess.GetUserDetail(userId, function(_data)
      if _data and _data.picUrl and #_data.picUrl > 0 then
        headImg.isUrl = true
        headImg.img = _data.picUrl
        playerImgPool[userId] = headImg
      end
    end)
  else
    headImg = playerImgPool[userId]
  end
  return headImg
end

function WinFriend:refreshData(type)
  if type == Define.FriendTabType.Friend then
    self:refreshFriendData()
  elseif type == Define.FriendTabType.Near then
    self:refreshNearData()
  elseif type == Define.FriendTabType.Request then
    self:refreshRequestData()
  end
  if self.curTab == type then
    self:updateContent()
  end
end

function WinFriend:updateContent()
  local data = self.dataList[self.curTab]
  if not data or #data == 0 then
    self.gvContent:SetVisible(false)
    self.lytNoneTip:SetVisible(true)
    self.txtNoneTip:SetText(Lang:toText(NoneTip[self.curTab]))
    return
  end
  local num = 0
  if self.curTab == Define.FriendTabType.Friend then
    for _, v in pairs(data) do
      v.isNew = false
      if self.newFriends[tostring(v.userId)] then
        v.isNew = true
      end
    end
  elseif self.curTab == Define.FriendTabType.Request then
    local table = {
      key = Define.RD_KEY.FriendRequest,
      num = 0
    }
    Plugins.CallPluginFunc("getRedDotShow", table)
    num = table.num
    local i = 0
    for _, v in pairs(data) do
      i = i + 1
      v.isNew = false
      if num >= i then
        v.isNew = true
      end
    end
  end
  Me:getFriendCPData(data)
  self.contentAdapter:clearItems()
  self.contentAdapter:setData(data)
  self.lytNoneTip:SetVisible(false)
  self.gvContent:SetVisible(true)
end

function WinFriend:refreshFriendData()
  local friends = FriendManager.friends
  local data = {}
  local friendMap = {}
  local onlineNum = 0
  for _, id in pairs(friends) do
    local info = Lib.copy(UserInfoCache.GetCache(id))
    if info then
      local isOnline = info.status ~= 30 and World.GameName == info.gameId
      info.type = Define.FriendTabType.Friend
      if isOnline then
        table.insert(data, 1, info)
        onlineNum = onlineNum + 1
      else
        table.insert(data, info)
      end
      print("friendData log  ", info.userId, info.nickName, "status: ", info.status, "gameId: ", info.gameId)
    end
    friendMap[tostring(id)] = true
  end
  local newFriends = Me:updateFriends(friendMap)
  self:updateNewFriends(newFriends)
  self.dataList[Define.FriendTabType.Friend] = data
  self.tabList[Define.FriendTabType.Friend]:SetText(#data <= 0 and Lang:toText("gui_tab_friend_text") or string.format("%s(%d / %d)", Lang:toText("gui_tab_friend_text"), onlineNum, #data))
end

function WinFriend:updateNewFriends(newFriends)
  if not next(newFriends) then
    return
  end
  for i, v in pairs(newFriends) do
    if not self.newFriends[tostring(i)] then
      self.newFriends[tostring(i)] = true
    end
  end
end

function WinFriend:refreshNearData()
  local userIds = {}
  local playersInfo = Game.GetAllPlayersInfo()
  for _, info in pairs(playersInfo) do
    table.insert(userIds, info.userId)
  end
  UserInfoCache.LoadCacheByUserIds(userIds, "EVENT_UPDATE_NEAR_PLAYER")
end

function WinFriend:getNewRequestNum(requests)
  local num = 0
  if requests and 0 < #requests then
    local readList = Me:getReadRequestList()
    for _, info in pairs(requests) do
      if not readList[info.userId] then
        num = num + 1
      end
    end
  end
  return num
end

function WinFriend:refreshRequestData()
  local requests = {}
  for _, info in pairs(FriendManager.requests) do
    local _info = Lib.copy(info)
    _info.type = Define.FriendTabType.Request
    table.insert(requests, _info)
  end
  self.dataList[Define.FriendTabType.Request] = requests
  self.tabList[Define.FriendTabType.Request]:SetText(#requests <= 0 and Lang:toText("gui_tab_request_text") or string.format("%s(%d)", Lang:toText("gui_tab_request_text"), #requests))
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendRequest, self:getNewRequestNum(requests))
end

function WinFriend:loadData()
  FriendManager.LoadFriendData(true)
  AsyncProcess.LoadUserRequests()
end

function WinFriend:updateTabText()
  for _, type in pairs(Define.FriendTabType) do
    local data = self.dataList[type]
    if data == nil then
      return
    end
    if type == Define.FriendTabType.Friend then
      self:updateFriendTabText(data)
    elseif type == Define.FriendTabType.Near then
      self.tabList[type]:SetText(#data <= 0 and Lang:toText("gui_tab_near_text") or string.format("%s(%d)", Lang:toText("gui_tab_near_text"), #data))
    elseif type == Define.FriendTabType.Request then
      self.tabList[type]:SetText(#data <= 0 and Lang:toText("gui_tab_request_text") or string.format("%s(%d)", Lang:toText("gui_tab_request_text"), #data))
    end
  end
end

function WinFriend:updateFriendTabText(data)
  local onlineNum = 0
  for _, info in ipairs(data) do
    local isOnline = info.status ~= 30 and World.GameName == info.gameId
    if isOnline then
      onlineNum = onlineNum + 1
    end
  end
  self.tabList[Define.FriendTabType.Friend]:SetText(#data <= 0 and Lang:toText("gui_tab_friend_text") or string.format("%s(%d / %d)", Lang:toText("gui_tab_friend_text"), onlineNum, #data))
end

function WinFriend:addFriendTip(type, userId, inviteTipType)
  self.tipId = self.tipId + 1
  table.insert(self.tipInfoList, {
    type = type,
    userId = userId,
    id = self.tipId
  })
  if 1 < #self.tipInfoList then
    local tip = self.tipList[#self.tipList]
    if tip then
      self:removeFriendTip(tip:invoke("getId"), tip:invoke("needKeep"), inviteTipType)
    end
  else
    self:openFriendTip(inviteTipType)
  end
end

function WinFriend:openFriendTip(inviteTipType)
  local info = self.tipInfoList[#self.tipInfoList]
  local userIds = {
    info.userId
  }
  if inviteTipType == Define.InviteMsgType.Friend then
    UserInfoCache.LoadCacheByUserIds(userIds, "EVENT_UPDATE_FRIEND_TIP")
  elseif inviteTipType == Define.InviteMsgType.Transport then
    UserInfoCache.LoadCacheByUserIds(userIds, "EVENT_UPDATE_TRANSPORT_TIP")
  elseif inviteTipType == Define.InviteMsgType.OtherServerTransport then
    UserInfoCache.LoadCacheByUserIds(userIds, "EVENT_UPDATE_OTHER_SERVER_TRANSPORT_TIP")
  end
end

function WinFriend:removeFriendTip(id, keepInfo, inviteTipType)
  for i, _tip in pairs(self.tipList) do
    if _tip:invoke("getId") == id then
      UI._desktop:RemoveChildWindow1(_tip)
      GUIWindowManager.instance:DestroyGUIWindow(_tip)
      table.remove(self.tipList, i)
      break
    end
  end
  if not keepInfo then
    for j, info in pairs(self.tipInfoList) do
      if info.id == id then
        table.remove(self.tipInfoList, j)
        break
      end
    end
  end
  if #self.tipInfoList > 0 then
    self:openFriendTip(inviteTipType)
  end
end

function WinFriend:onOpen()
  if self.isFirst then
    self.isFirst = false
    for i, type in pairs(Define.FriendTabType) do
      self:refreshData(type)
    end
    self.tabList[Define.FriendTabType.Friend]:SetSelected(true)
  end
  self:loadData()
  self:updateTabText()
  self.friendRed = {}
end

function WinFriend:onClose()
  self:recordReadRequestList()
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendNew, 0)
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendRequest, 0)
end

return WinFriend
