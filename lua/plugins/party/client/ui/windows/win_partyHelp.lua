local WinPartyHelp = M

function WinPartyHelp:init()
  WinBase.init(self, "PartyHelp.json")
  self:initUI()
  self:initEvent()
end

function WinPartyHelp:initUI()
  self.lytTouchLayer = self:child("PartyHelp-touchLayer")
  self.imgBg = self:child("PartyHelp-Bg")
  self.btnClose = self:child("PartyHelp-Close")
  self.txtTextTitle = self:child("PartyHelp-TextTitle")
  self.txtDesc = self:child("PartyHelp-Desc")
end

function WinPartyHelp:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinPartyHelp:subscribeEvent()
end

function WinPartyHelp:initView()
  self.txtTextTitle:SetText(Lang:toText("ui_party_help_title"))
  self.txtDesc:SetText(Lang:toText("ui_party_help_content"))
end

function WinPartyHelp:onHide()
  UI:closeWnd("partyHelp")
end

function WinPartyHelp:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("partyHelp")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPartyHelp:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinPartyHelp:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPartyHelp
