local widget_base = require("ui.widget.widget_base")
local WidgetPartyItem = Lib.derive(widget_base)

function WidgetPartyItem:init()
  widget_base.init(self, "PartyItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetPartyItem:initUI()
  self.imgBg = self:child("PartyItem-bg")
  self.txtRankNum = self:child("PartyItem-rank_num")
  self.imgBgRoomIcon = self:child("PartyItem-bg_room_icon")
  self.txtPlayerNum = self:child("PartyItem-playerNum")
  self.txtRoomName = self:child("PartyItem-roomName")
  self.lytHeadPanel = self:child("PartyItem-head_panel")
  self.imgHeadFrame = self:child("PartyItem-head_frame")
  self.imgHeadIcon = self:child("PartyItem-head_icon")
  self.lytPanel = self:child("PartyItem_panel")
  self.imgBgPlayerIcon = self:child("PartyItem-bg_player_icon")
  self.imgLikeIcon = self:child("PartyItem-likeIcon")
  self.txtLikeNum = self:child("PartyItem-like_num")
  self.txtLang = self:child("PartyItem-lang")
  self.txtPlayerName = self:child("PartyItem-playerName")
  self.imgSelectIcon = self:child("PartyItem-selectIcon")
end

function WidgetPartyItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self:root(), UIEvent.EventWindowClick, function()
    if self.select then
      return
    end
    Lib.emitEvent(Event.EVENT_PARTY_ITEM_CLICK, self.rankNum)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_PARTY_ITEM_CLICK, function(rankNum)
    if rankNum == self.rankNum then
      self.select = true
      self.imgSelectIcon:SetVisible(true)
    else
      self.select = false
      self.imgSelectIcon:SetVisible(false)
    end
  end)
end

function WidgetPartyItem:onDataChanged(data)
  self.select = false
  if not data then
    return
  end
  if data.picUrl and #data.picUrl > 0 then
    self.imgHeadIcon:SetImageUrl(data.picUrl)
  else
    self.imgHeadIcon:SetImage(World.cfg.defaultAvatar)
  end
  self.rankNum = data.rankNum
  self.txtRankNum:SetText(data.rankNum)
  self.txtRoomName:SetText(data.partyName)
  self.txtPlayerName:SetText(data.userName)
  self.txtLikeNum:SetText(data.likeNum)
  self.txtPlayerNum:SetText(data.curPlayerNum .. "/" .. data.maxPlayerNum)
  self.txtLang:SetText(Lang:toText({
    "ui_lang_show",
    data.language or "en"
  }))
end

function WidgetPartyItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetPartyItem
