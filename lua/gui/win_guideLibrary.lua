local GuideLibraryConfig = T(Config, "GuideLibraryConfig")
local WinGuideLibrary = M

function WinGuideLibrary:init()
  WinBase.init(self, "GuideLibrary.json")
  self.index = 1
  self:initUI()
  self:initEvent()
  self:initLibraryData()
end

function WinGuideLibrary:initUI()
  self.imgBG = self:child("GuideLibrary-BG")
  self.imgMain = self:child("GuideLibrary-Main")
  self.imgDetailBG = self:child("GuideLibrary-DetailBG")
  self.txtDetail = self:child("GuideLibrary-Detail")
  self.txtTitle = self:child("GuideLibrary-Title")
  self.imgICON = self:child("GuideLibrary-ICON")
  self.imgDecUp = self:child("GuideLibrary-DecUp")
  self.imgDecLeft = self:child("GuideLibrary-DecLeft")
  self.imgDecRight = self:child("GuideLibrary-DecRight")
  self.btnPrevBtn = self:child("GuideLibrary-PrevBtn")
  self.btnNextBtn = self:child("GuideLibrary-NextBtn")
  self.btnCloseBtn = self:child("GuideLibrary-CloseBtn")
  self.txtTitle:SetText(Lang:toText("gui_lang_introductions"))
end

function WinGuideLibrary:initEvent()
  self:subscribe(self.btnPrevBtn, UIEvent.EventButtonClick, function()
    self.index = self.index - 1
    if self.index < 1 then
      self.index = #self.guideConfig
    end
    self:showData(self.index)
  end)
  self:subscribe(self.btnNextBtn, UIEvent.EventButtonClick, function()
    self.index = self.index + 1
    if self.index > #self.guideConfig then
      self.index = 1
    end
    self:showData(self.index)
  end)
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinGuideLibrary:subscribeEvent()
end

function WinGuideLibrary:initLibraryData()
  self.guideConfig = GuideLibraryConfig:getAllCfgs()
end

function WinGuideLibrary:initView()
  self.index = 1
  self:showData(self.index)
end

function WinGuideLibrary:showData(index)
  local data = self.guideConfig[index]
  if data then
    local img = data.icon_path
    local detail = data.detail
    local title = data.title
    self.imgICON:SetImage(img)
    self.txtDetail:SetText(Lang:toText(detail))
    if title then
      self.txtTitle:SetText(Lang:toText(title))
    end
  end
end

function WinGuideLibrary:onHide()
  UI:closeWnd("guideLibrary")
end

function WinGuideLibrary:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("guideLibrary")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinGuideLibrary:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinGuideLibrary:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinGuideLibrary
