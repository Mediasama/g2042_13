local widget_base = require("ui.widget.widget_base")
local PetConfig = T(Config, "PetConfig")
local WidgetPetBagItem = Lib.derive(widget_base)

function WidgetPetBagItem:init()
  widget_base.init(self, "PetBagItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
  self.data = {}
  self.isShow = false
end

function WidgetPetBagItem:initUI()
  self.imgEdge = self:child("PetBagItem-edge")
  self.imgMask = self:child("PetBagItem-mask")
  self.imgBg = self:child("PetBagItem-bg")
  self.imgContentBg = self:child("PetBagItem-content-bg")
  self.imgItemBg = self:child("PetBagItem-item-bg")
  self.imgRarity = self:child("PetBagItem-rarity")
  self.txtName = self:child("PetBagItem-name")
  self.imgExp = self:child("PetBagItem-exp")
  self.grdExpBar = self:child("PetBagItem-exp-bar")
  self.imgLevel = self:child("PetBagItem-level")
  self.txtLevelTxt = self:child("PetBagItem-level-txt")
  self.btnInfoBtn = self:child("PetBagItem-info-btn")
  self.txtMaxTxt = self:child("PetBagItem-max")
  self.imgContentBg:SetVisible(false)
end

function WidgetPetBagItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnInfoBtn, UIEvent.EventButtonClick, function()
    if self.data.id then
      UI:getWnd("petBag"):showBagPetInfoUIByPetId(self.data.id)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_PET_BAG_ITEM_EDGE, function(id)
    if self.data.id then
      if self.data.id == id then
        self:showSelect(true)
      else
        self:showSelect(false)
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    if self.data.id then
      Me:sendPacket({
        pid = "ShowFollowPet",
        petId = self.data.id
      }, function(petId)
        self:showItemEdge(petId)
      end)
    end
  end)
end

function WidgetPetBagItem:showItemEdge(id)
  Lib.emitEvent(Event.EVENT_SHOW_PET_BAG_ITEM_EDGE, id)
end

function WidgetPetBagItem:showSelect(isShow)
  self.isShow = isShow
  self.imgMask:SetVisible(isShow)
  self.imgEdge:SetVisible(not isShow)
end

function WidgetPetBagItem:onDataChanged(data)
  self.data = data
  self.imgContentBg:SetVisible(false)
  self:showSelect(false)
  self.imgEdge:SetVisible(false)
  self.txtMaxTxt:SetVisible(false)
  if self.data.id then
    self.imgEdge:SetVisible(true)
    local icon = PetConfig:getNormalIcon(data.cfgId, data.level)
    local exp = PetConfig:getCurLevelExp(data.cfgId, data.level)
    self.imgContentBg:SetVisible(true)
    self.imgContentBg:SetImage(Define.PetItemBgIcon[data.quality] or "")
    self.imgEdge:SetImage(Define.PetItemSelectedIcon[data.quality] or "")
    self.txtLevelTxt:SetText(data.level)
    self.grdExpBar:SetProgress(exp == 0 and 1 or data.exp / exp)
    self.txtName:SetText(Lang:toText(data.name))
    self.imgRarity:SetImage(Define.PetQualityIcon[data.quality] or "")
    self.imgItemBg:SetImage(icon)
    self.txtMaxTxt:SetVisible(exp == 0)
    if Me:getCurCarryPetId() == self.data.id then
      self:showItemEdge(self.data.id)
    end
  end
end

function WidgetPetBagItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetPetBagItem
