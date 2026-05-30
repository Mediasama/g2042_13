local WinCardDeletePhoto = M
local CardPhotoWndType = Define.CardPhotoWndType

function WinCardDeletePhoto:init()
  WinBase.init(self, "CardDeletePhoto.json")
  self:initUI()
  self:initEvent()
end

function WinCardDeletePhoto:initUI()
  self.txtTitle = self:child("CardDeletePhoto-Title")
  self.lytPhotoLayout = self:child("CardDeletePhoto-Photo-Layout")
  self.btnCancelBtn = self:child("CardDeletePhoto-Cancel-Btn")
  self.btnSureBtn = self:child("CardDeletePhoto-Sure-Btn")
  self.btnCloseBtn = self:child("CardDeletePhoto-Close-Btn")
  self.btnCancelBtn:SetText(Lang:toText("buy_cancel"))
  self.btnSureBtn:SetText(Lang:toText("buy_sure"))
  self:initPhotoList()
end

function WinCardDeletePhoto:initEvent()
  self:subscribe(self.btnCancelBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnSureBtn, UIEvent.EventButtonClick, function()
    if self.wndType == CardPhotoWndType.Delete then
      local cardDeletePhoto = Me:data("main").cardDeletePhoto
      local deleteIndex = {}
      for index, isDelete in pairs(cardDeletePhoto) do
        if isDelete then
          table.insert(deleteIndex, index)
        end
      end
      if 0 < #deleteIndex then
        Me:showCommonDialog({
          leftText = "cancel",
          rightText = "sure",
          msgText = "gui_card_delete_photos",
          msgParams = table.pack(#deleteIndex)
        }, function(reply)
          if reply then
            Me:sendPacket({
              pid = "CardDeletePhoto",
              deleteIndex = deleteIndex
            })
            UI:closeWnd(self)
          end
        end)
      else
        UI:closeWnd(self)
      end
    else
      UI:closeWnd(self)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_REFRESH_PHOTO, function(packet)
    if self.savePhotoInfo then
      Me:uploadPhoto(self.savePhotoInfo)
      self.savePhotoInfo = nil
    end
  end)
end

function WinCardDeletePhoto:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_REFRESH_PHOTO_LIST, function()
    if self.wndType == CardPhotoWndType.See then
      self:refreshPhoto(Me:data("main").curCardPhotoList)
    end
  end)
end

function WinCardDeletePhoto:initPhotoList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.photoGrid = UIMgr:new_widget("grid_view", self.lytPhotoLayout)
  self.photoGrid:InitConfig(20 * ratio, 15 * ratio, 3)
  self.photoGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.photoGridAdapter = UIMgr:new_adapter("cardDeletePhotoItem", 243 * ratio, 133 * ratio)
  self.photoGrid:invoke("setAdapter", self.photoGridAdapter)
end

function WinCardDeletePhoto:initView()
  if self.wndType == CardPhotoWndType.See then
    self.btnSureBtn:SetArea({0, 409}, {0, 530}, {0, 233}, {0, 72})
    self.txtTitle:SetFontSize("NF30")
    self.txtTitle:SetText(Lang:toText("gui_card_title_photo"))
    self.btnCancelBtn:SetVisible(false)
    self:refreshPhoto(Me:data("main").curCardPhotoList)
  elseif self.wndType == CardPhotoWndType.Delete then
    self.btnCancelBtn:SetVisible(true)
    self.btnSureBtn:SetArea({0, 544}, {0, 530}, {0, 233}, {0, 72})
    self.txtTitle:SetFontSize("NF20")
    self.txtTitle:SetText(Lang:toText("gui_card_photo_full_title"))
    local cardData = Me:getCardData() or {}
    self:refreshPhoto(cardData.photoList)
  end
end

function WinCardDeletePhoto:refreshPhoto(photoList)
  self.photoGridAdapter:clearItems()
  self.photoList = photoList or {}
  if self.wndType == CardPhotoWndType.See then
    local data = {}
    for _, photo in ipairs(self.photoList) do
      table.insert(data, {
        index = photo.index,
        url = photo.url,
        userId = photo.userId,
        wndType = self.wndType
      })
    end
    self.photoGridAdapter:setData(data)
  elseif self.wndType == CardPhotoWndType.Delete then
    local data = {}
    for index, url in ipairs(self.photoList) do
      table.insert(data, {
        index = index,
        url = url,
        wndType = self.wndType
      })
    end
    Me:data("main").cardDeletePhoto = {}
    self.photoGridAdapter:setData(data)
  end
end

function WinCardDeletePhoto:onHide()
  UI:closeWnd("cardDeletePhoto")
end

function WinCardDeletePhoto:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("cardDeletePhoto")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinCardDeletePhoto:onOpen(wndType, savePhotoInfo)
  self._allEvent = {}
  self.wndType = wndType
  self.savePhotoInfo = savePhotoInfo
  self:subscribeEvent()
  self:initView()
end

function WinCardDeletePhoto:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  Me:data("main").cardDeletePhoto = {}
end

return WinCardDeletePhoto
