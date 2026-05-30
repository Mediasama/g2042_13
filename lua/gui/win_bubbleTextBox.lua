local WinBubbleTextBox = M

function WinBubbleTextBox:init()
  WinBase.init(self, "BubbleTextBox.json")
  self:initUI()
  self:initEvent()
end

function WinBubbleTextBox:initUI()
  self.imgBg = self:child("BubbleTextBox-bg")
  self.txtText = self:child("BubbleTextBox-text")
  self.llMask = self:child("BubbleTextBox-mask")
  self.defaultWidth = self.imgBg:GetPixelSize().x
  self.defaultHeight = self.imgBg:GetPixelSize().y
  self.maxWidth = 350
end

function WinBubbleTextBox:initEvent()
  self:subscribe(self.llMask, UIEvent.EventWindowTouchDown, function()
    UI:closeWnd("bubbleTextBox")
  end)
end

function WinBubbleTextBox:initView(param)
  local textStr = Lang:toText(param.text)
  self.txtText:SetText(textStr)
  local textLen = self.txtText:GetFont():GetTextExtent(textStr, 1.0)
  if textLen > self.maxWidth then
    textLen = self.maxWidth
  end
  local textHeight = self.txtText:GetTextHeight()
  self.imgBg:SetWidth({
    0,
    textLen + 30
  })
  self.imgBg:SetHeight({
    0,
    textHeight + 30
  })
  local w = self.imgBg:GetPixelSize().x
  local h = self.imgBg:GetPixelSize().y
  self.imgBg:SetXPosition({
    0,
    param.x - w + 37
  })
  self.imgBg:SetYPosition({
    0,
    param.y - h - 5
  })
end

function WinBubbleTextBox:onHide()
  UI:closeWnd("bubbleTextBox")
end

function WinBubbleTextBox:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("bubbleTextBox")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinBubbleTextBox:onOpen(param)
  self._allEvent = {}
  self:initView(param)
end

function WinBubbleTextBox:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.imgBg:SetWidth({
    0,
    self.defaultWidth
  })
  self.imgBg:SetHeight({
    0,
    self.defaultHeight
  })
end

return WinBubbleTextBox
