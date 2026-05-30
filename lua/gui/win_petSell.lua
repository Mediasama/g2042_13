local PetConfig = T(Config, "PetConfig")
local WinPetSell = M

function WinPetSell:init()
  WinBase.init(self, "PetSell.json")
  self:initUI()
  self:initEvent()
end

function WinPetSell:initUI()
  self.imgBg = self:child("PetSell-Bg")
  self.txtTitle = self:child("PetSell-Title")
  self.txtContent = self:child("PetSell-content")
  self.imgItemBg = self:child("PetSell-Item-Bg")
  self.imgItemIcon = self:child("PetSell-Item-Icon")
  self.imgItemQuality = self:child("PetSell-Item-Quality")
  self.imgItemLevelBg = self:child("PetSell-Item-Level-Bg")
  self.txtItemLevelText = self:child("PetSell-Item-Level-Text")
  self.txtMaxText = self:child("PetSell-Item-Max-Text")
  self.grdItemLevelProgressBar = self:child("PetSell-Item-Level-ProgressBar")
  self.txtWarmingText = self:child("PetSell-Warming-Text")
  self.btnLeftBtn = self:child("PetSell-Left-Btn")
  self.txtLeftBtnText = self:child("PetSell-Left-Btn-Text")
  self.btnRightBtn = self:child("PetSell-Right-Btn")
  self.txtRightBtnText = self:child("PetSell-Right-Btn-Text")
  self.imgPriceIcon = self:child("PetSell-Price-Icon")
  self.txtPriceText = self:child("PetSell-Price-Text")
  self.txtTitle:SetText(Lang:toText("gui_sell_title_text"))
  self.txtContent:SetText(Lang:toText("gui_sell_content_text"))
  self.txtWarmingText:SetText(Lang:toText("gui_sell_warming_text"))
  self.txtLeftBtnText:SetText(Lang:toText("gui_sell_left_btn_text"))
  self.txtRightBtnText:SetText(Lang:toText("gui_sell_right_btn_text"))
end

function WinPetSell:initEvent()
  self:subscribe(self.btnLeftBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnRightBtn, UIEvent.EventButtonClick, function()
    Me:sendPacket({
      pid = "SellPet",
      id = self.id
    }, function(result)
      if result then
        Lib.emitEvent(Event.UPDATE_BAG_ITEM_UI)
        UI:closeWnd(self)
      end
    end)
  end)
end

function WinPetSell:subscribeEvent()
end

function WinPetSell:initView()
  local pet = Me:getPetDataByPetId(self.id)
  if not pet then
    return
  end
  local price = PetConfig:getSellPrice(pet.cfgId, pet.level)
  local icon = PetConfig:getNormalIcon(pet.cfgId, pet.level)
  local exp = PetConfig:getCurLevelExp(pet.cfgId, pet.level)
  self.imgItemIcon:SetImage(icon)
  self.txtItemLevelText:SetText(pet.level)
  self.imgItemQuality:SetImage(Define.PetQualityIcon[pet.quality])
  self.grdItemLevelProgressBar:SetProgress(exp == 0 and 1 or pet.exp / exp)
  self.txtMaxText:SetVisible(exp == 0)
  self.txtPriceText:SetText("+" .. price)
end

function WinPetSell:onHide()
  UI:closeWnd("petSell")
end

function WinPetSell:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petSell")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetSell:onOpen(id)
  self._allEvent = {}
  self.id = id
  self:subscribeEvent()
  self:initView()
end

function WinPetSell:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPetSell
