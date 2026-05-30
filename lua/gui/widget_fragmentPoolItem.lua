local widget_base = require("ui.widget.widget_base")
local WidgetFragmentPoolItem = Lib.derive(widget_base)

function WidgetFragmentPoolItem:init()
  widget_base.init(self, "FragmentPoolItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetFragmentPoolItem:initUI()
  self.imgBg = self:child("FragmentPoolItem-Bg")
  self.imgFg = self:child("FragmentPoolItem-Fg")
  self.imgIcon = self:child("FragmentPoolItem-Icon")
  self.txtType = self:child("FragmentPoolItem-Tyep-Text")
end

function WidgetFragmentPoolItem:initEvent()
end

function WidgetFragmentPoolItem:onDataChanged(data)
  local image = data.image
  local backGroundImage = data.backGroundImage
  local type = data.type
  local frontImage = data.frontImage
  self.imgBg:SetImage(backGroundImage)
  self.imgFg:SetImage(frontImage)
  self.imgIcon:SetImage(image)
  self.txtType:SetText(type)
end

return WidgetFragmentPoolItem
