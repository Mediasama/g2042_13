local WinBottomTip = M

function WinBottomTip:init()
  WinBase.init(self, "BottomTip.json")
  self:initUI()
  self:initEvent()
end

function WinBottomTip:initUI()
  self.lytGuide = self:child("GuideBottomTip")
  self.imgGuideBG = self:child("GuideBottomTip-BG")
  self.txtGuideText = self:child("GuideBottomTip-Text")
end

function WinBottomTip:initEvent()
end

function WinBottomTip:subscribeEvent()
end

function WinBottomTip:updateView(tip)
  self.lytGuide:SetVisible(true)
  self.txtGuideText:SetText(Lang:toText(tip))
end

function WinBottomTip:onHide()
  UI:closeWnd("bottomTip")
end

function WinBottomTip:onShow(data)
  if not UI:isOpen(self) then
    UI:openWnd("bottomTip")
  end
  self:updateView(data)
end

function WinBottomTip:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
end

function WinBottomTip:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinBottomTip
