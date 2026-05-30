local widget_base = require("ui.widget.widget_base")
local WidgetPetAtlasQualityItem = Lib.derive(widget_base)

function WidgetPetAtlasQualityItem:init()
  widget_base.init(self, "PetAtlasQualityItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetPetAtlasQualityItem:initUI()
  self.imgBg = self:child("PetAtlasQualityItem-Bg")
  self.imgIcon = self:child("PetAtlasQualityItem-Icon")
  self.txtTxt = self:child("PetAtlasQualityItem-Txt")
  self.edge = self:child("PetAtlasQualityItem-Edge")
  self.touch = self:child("PetAtlasQualityItem-touch")
  self.edge:SetVisible(false)
end

function WidgetPetAtlasQualityItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.touch, UIEvent.EventButtonClick, function()
    if self.quality then
      Lib.emitEvent(Event.EVENT_SHOW_PET_ATLAS_ITEM_EDGE, self.quality)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SHOW_PET_ATLAS_ITEM_EDGE, function(quality)
    if self.quality == quality then
      local isShow = self.edge:IsVisible()
      self.edge:SetVisible(not isShow)
    else
      self.edge:SetVisible(false)
    end
  end)
end

function WidgetPetAtlasQualityItem:onDataChanged(data)
  self.quality = data.quality
  self.imgIcon:SetImage(Define.PetQualityIcon[data.quality])
  self.txtTxt:SetText(data.current .. "/" .. data.total)
end

function WidgetPetAtlasQualityItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetPetAtlasQualityItem
