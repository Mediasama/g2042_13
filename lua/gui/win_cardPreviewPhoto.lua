local WinCardPreviewPhoto = M

function WinCardPreviewPhoto:init()
  WinBase.init(self, "CardPreviewPhoto.json")
  self:initUI()
  self:initEvent()
end

function WinCardPreviewPhoto:initUI()
  self.imgBg = self:child("CardPreviewPhoto-Bg")
  self.imgPreviewImg = self:child("CardPreviewPhoto-Preview-Img")
  self.btnDelete = self:child("CardPreviewPhoto-Delete-Btn")
  self.btnBack = self:child("CardPreviewPhoto-Back-Btn")
  self.btnTop = self:child("CardPreviewPhoto-Top-Btn")
  self.btnLeft = self:child("CardPreviewPhoto-Left-Btn")
  self.btnRight = self:child("CardPreviewPhoto-Right-Btn")
  self.btnClose = self:child("CardPreviewPhoto-Close-Btn")
end

function WinCardPreviewPhoto:initEvent()
  self:subscribe(self.btnBack, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnTop, UIEvent.EventButtonClick, function()
    local photoData = table.remove(self.cardPhotoList, self.index)
    table.insert(self.cardPhotoList, 1, photoData)
    Me:sendPacket({
      pid = "CardTopPhoto",
      topIndex = self.index
    })
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnLeft, UIEvent.EventButtonClick, function()
    self.index = math.max(self.index - 1, 1)
    self:showCurPhoto()
  end)
  self:subscribe(self.btnRight, UIEvent.EventButtonClick, function()
    self.index = math.min(self.index + 1, self.photoCount)
    self:showCurPhoto()
  end)
  self:subscribe(self.btnDelete, UIEvent.EventButtonClick, function()
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "gui_card_delete_one_photo"
    }, function(reply)
      if reply then
        table.remove(self.cardPhotoList, self.index)
        if self.index then
          Me:sendPacket({
            pid = "CardDeletePhoto",
            deleteIndex = {
              self.index
            }
          })
        end
        UI:closeWnd(self)
      end
    end)
  end)
end

function WinCardPreviewPhoto:subscribeEvent()
end

function WinCardPreviewPhoto:initView()
  self.btnDelete:SetVisible(self.userId == Me.platformUserId)
  self.btnTop:SetVisible(self.userId == Me.platformUserId)
  self:showCurPhoto()
end

function WinCardPreviewPhoto:showCurPhoto()
  local data = self.cardPhotoList[self.index]
  if data and data.url then
    self.imgPreviewImg:SetImageUrl(data.url)
  end
  self:refreshBtnState()
end

function WinCardPreviewPhoto:refreshBtnState()
  self.btnLeft:SetEnabled(self.index > 1 and 1 < self.photoCount)
  self.btnRight:SetEnabled(self.index < self.photoCount and 1 < self.photoCount)
  self.btnTop:SetEnabled(self.index ~= 1)
end

function WinCardPreviewPhoto:onHide()
  UI:closeWnd("cardPreviewPhoto")
end

function WinCardPreviewPhoto:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("cardPreviewPhoto")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinCardPreviewPhoto:onOpen(data)
  self.cardPhotoList = Me:data("main").curCardPhotoList
  self.photoCount = 0
  for _, v in pairs(self.cardPhotoList) do
    if v.url then
      self.photoCount = self.photoCount + 1
    end
  end
  self.index = data.index
  self.userId = data.userId
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinCardPreviewPhoto:onClose()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinCardPreviewPhoto
