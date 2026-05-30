local widget_base = require("ui.widget.widget_base")
local WidgetCardPhotoItem = Lib.derive(widget_base)

function WidgetCardPhotoItem:init()
  widget_base.init(self, "CardPhotoItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetCardPhotoItem:initUI()
  self.imgBg = self:child("CardPhotoItem-Bg")
  self.imgPhotoImg = self:child("CardPhotoItem-Photo-Img")
end

function WidgetCardPhotoItem:initEvent()
  self:subscribe(self.imgPhotoImg, UIEvent.EventWindowClick, function()
    if self.data.url then
      UI:openWnd("cardDeletePhoto", Define.CardPhotoWndType.See)
    end
  end)
end

function WidgetCardPhotoItem:onDataChanged(data)
  self.data = data
  if data.url then
    self.imgPhotoImg:SetImageUrl(data.url)
  else
    self.imgPhotoImg:SetImageUrl("")
  end
end

return WidgetCardPhotoItem
