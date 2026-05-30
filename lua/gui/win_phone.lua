local WinPhone = M
local itemList = {
  "shop",
  "gift",
  "pet",
  "signIn",
  "party",
  "photo",
  "announce",
  "home",
  "guide",
  "synthetic",
  "fragmentLottery"
}

function WinPhone:init()
  WinBase.init(self, "Phone.json")
  self:initUI()
  self:initContent()
  self:initEvent()
end

function WinPhone:initUI()
  self.touch = self:child("Phone-Touch")
  self.imgSignal = self:child("Phone-Signal")
  self.txtTime = self:child("Phone-Time")
  self.imgBattery = self:child("Phone-battery")
  self.lytContent = self:child("Phone-Content")
  self.imgBottomBg = self:child("Phone-Bottom-Bg")
  self.btnEmail = self:child("Phone-Email")
  self.btnVideo = self:child("Phone-Video")
  self.btnSetting = self:child("Phone-Setting")
  self.lytEffectBg = self:child("Phone-Effect")
  self.lytPhoneBg = self:child("Phone-Bg")
end

function WinPhone:initContent()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytContent)
  self.itemsGrid:InitConfig(23 * ratio, 16 * ratio, 3)
  self.itemsAdapter = UIMgr:new_adapter("phoneBtnItem", 112 * ratio, 112 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
  self.itemsAdapter:clearItems()
  local showList = UI:filterPhoneBtn(World.cfg.phoneBtnList or itemList)
  self.itemsAdapter:setData(showList)
end

function WinPhone:updatePhoneApp()
  self.itemsAdapter:clearItems()
  local showList = UI:filterPhoneBtn(World.cfg.phoneBtnList or itemList)
  self.itemsAdapter:setData(showList)
end

function WinPhone:initEvent()
  self:subscribe(self.touch, UIEvent.EventWindowClick, function()
    self:onHide()
  end)
  self:subscribe(self.btnEmail, UIEvent.EventButtonClick, function()
  end)
  self:subscribe(self.btnSetting, UIEvent.EventButtonClick, function()
    UI:openWnd("setting")
  end)
  self:subscribe(self.btnVideo, UIEvent.EventButtonClick, function()
    Plugins.CallTargetPluginFunc("new_video", "updateNewVideoShow", true)
    self:onHide()
  end)
end

function WinPhone:subscribeEvent()
end

function WinPhone:initView()
end

function WinPhone:onHide()
  self.lytEffectBg:addUIShowEffects1(self.lytPhoneBg, self._timer, false, function()
    UI:closeWnd("phone")
  end, "g2042_ui_shouji_3.effect")
end

function _ENV:initSomeData()
  for _, fun in pairs(self._allEvent or {}) do
    fun()
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._allEvent = {}
  self._timer = {}
end

function WinPhone:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("phone")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPhone:onOpen()
  initSomeData(self)
  self:subscribeEvent()
  self:initView()
  UI:getWnd("gameMain").btnPhone:SetVisible(false)
  self.lytEffectBg:addUIShowEffects1(self.lytPhoneBg, self._timer, true, nil, "g2042_ui_shouji.effect")
  Me:playPhone(Define.Switch.On)
  UI:getWnd("gameMain"):stopDance()
end

function WinPhone:onClose()
  initSomeData(self)
  UI:getWnd("gameMain").btnPhone:SetVisible(true)
  Me:playPhone(Define.Switch.Off)
end

return WinPhone
