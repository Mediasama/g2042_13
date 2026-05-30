local widget_base = require("ui.widget.widget_base")
local WidgetCardDeletePhotoItem = Lib.derive(widget_base)
local CardPhotoWndType = Define.CardPhotoWndType

function WidgetCardDeletePhotoItem:init()
  widget_base.init(self, "CardDeletePhotoItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetCardDeletePhotoItem:initUI()
  self.imgPhotoImg = self:child("CardDeletePhotoItem-Photo-Img")
  self.imgSelectImg = self:child("CardDeletePhotoItem-Select-Img")
  self.isSelect = false
end

function WidgetCardDeletePhotoItem:initEvent()
  self:subscribe(self.imgPhotoImg, UIEvent.EventWindowClick, function()
    if self.data.wndType == CardPhotoWndType.Delete then
      self.isSelect = not self.isSelect
      self.imgSelectImg:SetVisible(self.isSelect)
      local cardDeletePhoto = Me:data("main").cardDeletePhoto or {}
      cardDeletePhoto[self.data.index] = self.isSelect
    elseif self.data.wndType == CardPhotoWndType.See and self.data.url then
      UI:openWnd("cardPreviewPhoto", self.data)
    end
  end)
end

function WidgetCardDeletePhotoItem:onDataChanged(data)
  self.data = data
  self.isSelect = false
  if self.data.wndType == CardPhotoWndType.Delete then
    self.imgSelectImg:SetVisible(self.isSelect)
  elseif self.data.wndType == CardPhotoWndType.See then
    self.imgSelectImg:SetVisible(false)
  end
  self.imgPhotoImg:SetImageUrl(data.url)
end

return WidgetCardDeletePhotoItem
