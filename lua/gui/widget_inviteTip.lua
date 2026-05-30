local widget_base = require("ui.widget.widget_base")
local WidgetInviteTip = Lib.derive(widget_base)
local defaultAvatar = World.cfg.defaultAvatar or "set:default_icon.json image:header_icon"
local operationType = FriendManager.operationType
local UIAnimationManager = T(UILib, "UIAnimationManager")
local clearTimer
local Bg = {
  [Define.InviteTipType.Normal] = "set:g2042_friends.json image:img_9_floor_cyan_tip",
  [Define.InviteTipType.Agree] = "set:g2042_friends.json image:img_9_floor_green_tip",
  [Define.InviteTipType.Refuse] = "set:g2042_friends.json image:img_9_floor_pink_tip"
}
local TipText = {
  [Define.InviteTipType.Normal] = "",
  [Define.InviteTipType.Agree] = "gui_friend_tip_agree",
  [Define.InviteTipType.Refuse] = "gui_friend_tip_refuse"
}
local TradeTipText = {
  [Define.InviteTipType.Normal] = "",
  [Define.InviteTipType.Agree] = "gui_trade_tip_agree",
  [Define.InviteTipType.Refuse] = "gui_trade_tip_refuse"
}
local TransportTipText = {
  [Define.InviteTipType.Normal] = "",
  [Define.InviteTipType.Agree] = "gui_transport_tip_agree",
  [Define.InviteTipType.Refuse] = "gui_transport_tip_refuse"
}
local MsgText = {
  [Define.InviteMsgType.Friend] = "gui_friend_tip_msg",
  [Define.InviteMsgType.Trade] = "gui_trade_tip_msg",
  [Define.InviteMsgType.Transport] = "gui_player_invite_text",
  [Define.InviteMsgType.OtherServerTransport] = "gui_player_invite_text"
}

function WidgetInviteTip:init()
  widget_base.init(self, "InviteTip.json")
  self._allEvent = {}
  self._timer = {}
  self:initUI()
end

function WidgetInviteTip:initUI()
  self.type = 0
  self.ani = nil
  self.lytTopTip = self:child("InviteTip-Top-Tip")
  self.imgHead = self:child("InviteTip-Head-Icon")
  self.imgSex = self:child("InviteTip-Sex")
  self.txtName = self:child("InviteTip-Name")
  self.txtLang = self:child("InviteTip-Lang")
  self.txtMsg = self:child("InviteTip-Msg")
  self.btnView = {}
  self.btnView[Define.InviteTipType.Normal] = self:child("InviteTip-Btn-List")
  self.btnYes = self:child("InviteTip-Yes")
  self.btnNo = self:child("InviteTip-No")
  self.btnView[Define.InviteTipType.Agree] = self:child("InviteTip-Agree")
  self.btnView[Define.InviteTipType.Refuse] = self:child("InviteTip-Refuse")
  self.lytCentreTip = self:child("InviteTip-Centre-Tip")
  self.txtCentreTip = self:child("InviteTip-Centre-Tip-Text")
end

function WidgetInviteTip:initEvent()
  if self.type == Define.InviteTipType.Normal then
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnYes, UIEvent.EventButtonClick, function()
      if self.msgType == Define.InviteMsgType.Friend then
        self:updateSelfView(Define.InviteTipType.Agree)
        Me:removeReadRequest({
          self.userId
        })
        AsyncProcess.FriendOperation(operationType.AGREE, self.userId)
      elseif self.msgType == Define.InviteMsgType.Trade then
        self:updateSelfView(Define.InviteTipType.Agree)
        Me:consentTradeRequest()
      elseif self.msgType == Define.InviteMsgType.Transport then
        self:updateSelfView(Define.InviteTipType.Agree)
        Me:sendPacket({
          pid = "OperateInviteTransport",
          userId = self.userId,
          agree = true
        })
      elseif self.msgType == Define.InviteMsgType.OtherServerTransport then
        self:updateSelfView(Define.InviteTipType.Agree)
        Me:sendPacket({
          pid = "PlayerBeInviteToOtherServer",
          userId = self.userId
        })
      end
    end)
    self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnNo, UIEvent.EventButtonClick, function()
      if self.msgType == Define.InviteMsgType.Friend then
        self:updateSelfView(Define.InviteTipType.Refuse)
        Me:removeReadRequest({
          self.userId
        })
        AsyncProcess.FriendOperation(operationType.REFUSE, self.userId)
      elseif self.msgType == Define.InviteMsgType.Trade then
        self:updateSelfView(Define.InviteTipType.Refuse)
        Me:refuseTradeRequest()
      elseif self.msgType == Define.InviteMsgType.Transport then
        self:updateSelfView(Define.InviteTipType.Refuse)
        Me:sendPacket({
          pid = "OperateInviteTransport",
          userId = self.userId,
          agree = false
        })
      end
    end)
  end
end

function WidgetInviteTip:initTip(data)
  if not data.type or not data.tipId then
    print(" ======= WidgetInviteTip:initTip ====== : data.type or data.tipId not exist")
    return
  end
  self.data = data
  self.userId = data.userId
  self.type = data.type
  self.id = data.tipId
  self.msgType = data.msgType
  self.imgHead:SetImage(defaultAvatar)
  local picUrl = data.picUrl
  if picUrl and 0 < #picUrl then
    self.imgHead:SetImageUrl(picUrl)
  end
  self.lytTopTip:SetBackImage(Bg[data.type])
  self.imgSex:SetImage(data.sex == 1 and "set:friend.json image:img_0_male" or "set:friend.json image:img_0_female")
  self.txtName:SetText(data.nickName)
  self.txtLang:SetText(string.format("%s:%s", Lang:toText("gui_friend_lang_text"), Lang:toText(data.language or "en")))
  for i, type in pairs(Define.InviteTipType) do
    self.btnView[type]:SetVisible(type == self.type)
  end
  self.lytCentreTip:SetVisible(self.type ~= Define.InviteTipType.Normal)
  local tipText = TipText
  if self.msgType == Define.InviteMsgType.Trade then
    tipText = TradeTipText
  elseif self.msgType == Define.InviteMsgType.Transport or self.msgType == Define.InviteMsgType.OtherServerTransport then
    tipText = TransportTipText
  end
  self.txtCentreTip:SetText(Lang:toText(tipText[self.type]))
  self.txtMsg:SetText(Lang:toText(MsgText[self.msgType] or ""))
  self:initEvent()
  self:playAni()
end

function WidgetInviteTip:updateSelfView(type)
  self.type = type
  self.lytTopTip:SetBackImage(Bg[type])
  for i, type in pairs(Define.InviteTipType) do
    self.btnView[type]:SetVisible(type == self.type)
  end
  self.lytCentreTip:SetVisible(self.type ~= Define.InviteTipType.Normal)
  local tipText = TipText
  if self.msgType == Define.InviteMsgType.Trade then
    tipText = TradeTipText
  elseif self.msgType == Define.InviteMsgType.Transport or self.msgType == Define.InviteMsgType.OtherServerTransport then
    tipText = TransportTipText
  end
  self.txtCentreTip:SetText(Lang:toText(tipText[self.type]))
  self:playAni()
end

function WidgetInviteTip:playAni()
  if self.ani then
    UIAnimationManager:stop(self.ani)
  end
  local MoveAni = self.msgType == Define.InviteMsgType.Trade and "tradeTipMove" or "friendTipMove"
  local StaticAni = self.msgType == Define.InviteMsgType.Trade and "tradeTipStatic" or "friendTipStatic"
  self.ani = UIAnimationManager:play(self.lytTopTip, self.type ~= Define.InviteTipType.Normal and StaticAni or MoveAni, function()
    if self.msgType == Define.InviteMsgType.Friend or self.msgType == Define.InviteMsgType.Transport or self.msgType == Define.InviteMsgType.OtherServerTransport then
      UI:getWnd("friend"):removeFriendTip(self.id, nil, self.msgType)
    end
    if self.msgType == Define.InviteMsgType.Trade then
      Me:removeTradeInitiateTipUI()
    end
  end)
end

function clearTimer(self)
  if self.showCentreTimer then
    self.showCentreTimer()
    self.showCentreTimer = nil
  end
end

function WidgetInviteTip:showCentreTip(data)
  self.tipStr = Lang:toText(data.tip)
  if data.duration then
    clearTimer(self)
    local duration = data.duration
    local str = self.tipStr
    local endTime = (data.startTime or Me:getCorrectTime()) + duration
    if data.showTime then
      str = self.tipStr .. "   " .. duration .. "s"
    end
    self.txtCentreTip:SetText(str)
    self.showCentreTimer = World.Timer(10, function()
      local countDown = endTime - Me:getCorrectTime()
      if data.showTime then
        local str = self.tipStr .. "   " .. countDown .. "s"
        self.txtCentreTip:SetText(str)
      end
      if countDown <= 0 then
        if data.msgType == Define.InviteMsgType.Trade then
          Me:removeTradeInitiateTipUI()
        else
          UI._desktop:RemoveChildWindow1(data.node)
          GUIWindowManager.instance:DestroyGUIWindow(data.node)
        end
        return false
      end
      return true
    end)
  else
    self.txtCentreTip:SetText(self.tipStr)
  end
end

function WidgetInviteTip:needKeep()
  return self.type == Define.InviteTipType.Normal
end

function WidgetInviteTip:getId()
  return self.id
end

function WidgetInviteTip:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  if self.ani then
    UIAnimationManager:stop(self.ani)
  end
  clearTimer(self)
end

return WidgetInviteTip
