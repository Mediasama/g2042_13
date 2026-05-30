local widget_base = require("ui.widget.widget_base")
local WidgetPetSellBoardItem = Lib.derive(widget_base)

function WidgetPetSellBoardItem:init()
  widget_base.init(self, "PetSellBoardItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetPetSellBoardItem:initUI()
  self.imgItemBg = self:child("PetSellBoardItem-Bg")
  self.imgQuality = self:child("PetSellBoardItem-Quality")
  self.txtQualityText = self:child("PetSellBoardItem-Quality-Text")
  self.txtProbability = self:child("PetSellBoardItem-Probability")
end

function WidgetPetSellBoardItem:initEvent()
end

function WidgetPetSellBoardItem:onDataChanged(data)
  if not data then
    return
  end
  local quality = data.quality
  local text = data.text
  self.imgItemBg:SetImage(Define.PetQualityItemBg[quality] or "")
  self.imgQuality:SetImage(Define.PetQualityIcon[quality] or "")
  self.txtQualityText:SetText(Lang:toText(Define.PetQualityLang[quality]) or "")
  self.txtQualityText:SetTextColor(Define.PetQualityColor[quality])
  self.txtProbability:SetText(Lang:toText(text) or "")
  self.txtProbability:SetTextColor(Define.PetQualityColor[quality])
end

return WidgetPetSellBoardItem
