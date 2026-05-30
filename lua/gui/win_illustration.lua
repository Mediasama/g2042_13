local WinIllustration = M
local subCurIndex, addCurIndex

function WinIllustration:init()
  WinBase.init(self, "Illustration.json")
  self:initUI()
  self:initEvent()
end

function WinIllustration:initUI()
  self.imgBG = self:child("Illustration-BG")
  self.imgLeft = self:child("Illustration-Left")
  self.imgRight = self:child("Illustration-Right")
  self.btnLBtn = self:child("Illustration-LBtn")
  self.btnRBtn = self:child("Illustration-RBtn")
  self.txtQuit = self:child("Illustration-Quit")
  self.txtQuit:SetText(Lang:toText("gui_lang_free_close_illustration"))
  self.txtQuit:SetVisible(false)
end

function subCurIndex(self)
  local index = self.curIndex - 1
  if index < 0 then
    index = 0
  end
  self.curIndex = index
end

function addCurIndex(self)
  local index = self.curIndex + 1
  if index > #self.listInfo then
    index = #self.listInfo
  end
  self.curIndex = index
end

function WinIllustration:initEvent()
  self:subscribe(self.btnLBtn, UIEvent.EventButtonClick, function()
    subCurIndex(self)
    self:updateView()
  end)
  self:subscribe(self.btnRBtn, UIEvent.EventButtonClick, function()
    addCurIndex(self)
    self:updateView()
  end)
  self:subscribe(self:root(), UIEvent.EventWindowClick, function()
    if self.ready2Quit then
      UI:closeWnd("illustration")
    else
      addCurIndex(self)
      self:updateView()
    end
  end)
end

function WinIllustration:subscribeEvent()
end

function WinIllustration:updateView()
  if not self.listInfo or not self.curIndex then
    return
  end
  local curIndexInfo = self.listInfo[self.curIndex]
  if not curIndexInfo then
    return
  end
  self.ready2Quit = self.curIndex == #self.listInfo
  self.txtQuit:SetVisible(self.curIndex == #self.listInfo)
  self.btnLBtn:SetVisible(self.curIndex ~= 1 and self.curIndex ~= #self.listInfo)
  self.btnRBtn:SetVisible(self.curIndex ~= #self.listInfo)
  self.imgLeft:SetImage(curIndexInfo.leftImg)
  self.imgRight:SetImage(curIndexInfo.rightImg)
  if curIndexInfo.leftWH then
    self.imgLeft:SetWidth(curIndexInfo.leftWH.w or self.imgLeft:GetWidth())
    self.imgLeft:SetHeight(curIndexInfo.leftWH.h or self.imgLeft:GetHeight())
  end
  if curIndexInfo.rightWH then
    self.imgRight:SetWidth(curIndexInfo.rightWH.w or self.imgRight:GetWidth())
    self.imgRight:SetHeight(curIndexInfo.rightWH.h or self.imgRight:GetHeight())
  end
end

function WinIllustration:onHide()
  UI:closeWnd("illustration")
end

function WinIllustration:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("illustration")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinIllustration:initView()
  self:root():SetLevel(World.cfg.guideUILevel)
end

function WinIllustration:onOpen(list)
  if not list or not next(list) then
    UI:closeWnd("illustration")
    return
  end
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self.curIndex = 1
  self.listInfo = list
  self.ready2Quit = false
  self:updateView()
end

function WinIllustration:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinIllustration
