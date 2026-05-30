local WinPetStarTips = M

function WinPetStarTips:init()
  WinBase.init(self, "PetStarTips.json")
  self:initUI()
  self:initEvent()
end

function WinPetStarTips:initUI()
  self.imgBg = self:child("PetStarTips-Bg")
  self.txtTitle = self:child("PetStarTips-Title")
  self.txtTitle:SetText(Lang:toText("gui_pet_star_tip"))
end

function WinPetStarTips:initEvent()
end

function WinPetStarTips:subscribeEvent()
end

function WinPetStarTips:initView()
end

function WinPetStarTips:onHide()
  UI:closeWnd("petStarTips")
end

function WinPetStarTips:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petStarTips")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetStarTips:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinPetStarTips:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetStarTips
