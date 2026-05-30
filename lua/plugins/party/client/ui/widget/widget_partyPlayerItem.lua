local widget_base = require("ui.widget.widget_base")
local WidgetPartyPlayerItem = Lib.derive(widget_base)

function WidgetPartyPlayerItem:init()
  widget_base.init(self, "PartyPlayerItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetPartyPlayerItem:initUI()
  self.imgBg = self:child("PartyPlayerItem-bg")
  self.txtRankNum = self:child("PartyPlayerItem-rank_num")
  self.lytHeadPanel = self:child("PartyPlayerItem-head_panel")
  self.imgHeadFrame = self:child("PartyPlayerItem-head_frame")
  self.imgHeadIcon = self:child("PartyPlayerItem-head_icon")
  self.lytPanel = self:child("PartyPlayerItem_panel")
  self.imgBgPlayerIcon = self:child("PartyPlayerItem-bg_player_icon")
  self.imgLikeIcon = self:child("PartyPlayerItem-likeIcon")
  self.txtLikeNum = self:child("PartyPlayerItem-like_num")
  self.txtLang = self:child("PartyPlayerItem-lang")
  self.txtPlayerName = self:child("PartyPlayerItem-playerName")
  self.imgSelectIcon = self:child("PartyPlayerItem-selectIcon")
  self.btnKick = self:child("PartyPlayerItem-kick")
end

function WidgetPartyPlayerItem:initEvent()
  self:subscribe(self.btnKick, UIEvent.EventButtonClick, function()
    if self.userId == Me.platformUserId then
      return
    end
    self.btnKick:SetEnabled(false)
    Me:sendPacket({
      pid = "kickOutParty",
      userId = self.userId
    })
  end)
end

function WidgetPartyPlayerItem:onDataChanged(data)
  if not data then
    return
  end
  self.userId = data.userId
  self.btnKick:SetEnabled(true)
  print("aaaaaaaaaaaaaa", Lib.v2s(data))
  if data.userId == Me.platformUserId then
    self.btnKick:SetNormalImage("set:g2042_party.json image:img_0_homeowner")
    self.btnKick:SetPushedImage("set:g2042_party.json image:img_0_homeowner")
    self.btnKick:SetText(Lang:toText("ui_party_host"))
    self.btnKick:SetTextColor({
      1,
      1,
      1,
      1
    })
    self.imgBg:SetImage("set:g2042_party.json image:img_9_room_bottom_2")
  else
    self.btnKick:SetNormalImage("set:g2042_party.json image:btn_9_kicked_out")
    self.btnKick:SetPushedImage("set:g2042_party.json image:btn_9_kicked_out")
    self.btnKick:SetText(Lang:toText("ui_party_kick"))
    self.btnKick:SetTextColor({
      0.796078431372549,
      0.23529411764705882,
      1.0627450980392157,
      1
    })
    self.imgBg:SetImage("set:g2042_party.json image:img_9_room_bottom_1")
  end
  if data.picUrl and #data.picUrl > 0 then
    self.imgHeadIcon:SetImageUrl(data.picUrl)
  else
    self.imgHeadIcon:SetImage(World.cfg.defaultAvatar)
  end
  self.rankNum = data.rankNum
  self.txtRankNum:SetText(data.rankNum)
  self.txtPlayerName:SetText(data.name)
  self.txtLang:SetText(Lang:toText({
    "ui_lang_show",
    data.lang or "en"
  }))
  self.txtLikeNum:SetText(data.likeNum)
end

return WidgetPartyPlayerItem
