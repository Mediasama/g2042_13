local WinRideTips = M

function WinRideTips:init()
  WinBase.init(self, "RideTips.json")
  self:initUI()
  self:initEvent()
end

function WinRideTips:initUI()
  self.imgBg = self:child("RideTips-Bg")
  self.txtTitle = self:child("RideTips-Title")
  self.txtDesc = self:child("RideTips-Desc")
  self.imgContentBg = self:child("RideTips-ContentBg")
  self.imgBarBg = self:child("RideTips-BarBg")
  self.imgPetLv1 = self:child("RideTips-PetLv1")
  self.imgPetLv1Icon = self:child("RideTips-PetLv1Icon")
  self.imgPetLv1Tip = self:child("RideTips-PetLv1Tip")
  self.txtLv1TipNum = self:child("RideTips-Lv1TipNum")
  self.imgPetLv2 = self:child("RideTips-PetLv2")
  self.imgPetLv2Icon = self:child("RideTips-PetLv2Icon")
  self.imgPetLv2Tip = self:child("RideTips-PetLv2Tip")
  self.txtLv2TipNum = self:child("RideTips-Lv2TipNum")
  self.imgPetLv3 = self:child("RideTips-PetLv3")
  self.imgPetLv3Icon = self:child("RideTips-PetLv3Icon")
  self.imgPetLv3Tip = self:child("RideTips-PetLv3Tip")
  self.txtLv3TipNum = self:child("RideTips-Lv3TipNum")
  self.imgButtonIcon = self:child("RideTips-ButtonIcon")
  self.imgLeftBg = self:child("RideTips-LeftBg")
  self.imgRightBg = self:child("RideTips-RightBg")
  self.txtTitle:SetText(Lang:toText("gui_ride_tip_title"))
  self.txtDesc:SetText(Lang:toText("gui_ride_tip_desc"))
end

function WinRideTips:initEvent()
end

function WinRideTips:subscribeEvent()
end

function WinRideTips:initView()
end

function WinRideTips:onHide()
  UI:closeWnd("rideTips")
end

function WinRideTips:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("rideTips")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinRideTips:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinRideTips:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinRideTips
