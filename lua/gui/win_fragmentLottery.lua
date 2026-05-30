local WinFragmentLottery = M
local leftShopName = "myplugin/fragment_furniture_1"
local rightShopName = "myplugin/fragment_furniture_2"

function WinFragmentLottery:init()
  WinBase.init(self, "FragmentLottery.json")
  self:initUI()
  self:initEvent()
end

function WinFragmentLottery:initUI()
  self.imgBg = self:child("FragmentLottery-Bg")
  self.btnQuitBtn = self:child("FragmentLottery-Quit-Btn")
  self.imgItemBg = self:child("FragmentLottery-Item-Bg")
  self.actorItemActorWnd = self:child("FragmentLottery-Item-ActorWnd")
  self.btnLeftBtn = self:child("FragmentLottery-Left-Btn")
  self.txtLeftBtnText = self:child("FragmentLottery-Left-Btn-Text")
  self.imgLeftBtnPrice = self:child("FragmentLottery-Left-Btn-Price")
  self.txtLeftBtnPriceText = self:child("FragmentLottery-Left-Btn-Price-Text")
  self.btnRightBtn = self:child("FragmentLottery-Right-Btn")
  self.txtRightBtnText = self:child("FragmentLottery-Right-Btn-Text")
  self.imgRightBtnPrice = self:child("FragmentLottery-Right-Btn-Price")
  self.txtRightBtnPriceText = self:child("FragmentLottery-Right-Btn-Price-Text")
  self.btnQuestionMark = self:child("FragmentLottery-Question-Mark")
  self:root():addMoneyWidget()
end

function WinFragmentLottery:initEvent()
  self:subscribe(self.btnQuitBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd("fragmentLottery")
  end)
  self:subscribe(self.btnLeftBtn, UIEvent.EventButtonClick, function()
    Shop.DoBuy(leftShopName)
  end)
  self:subscribe(self.btnRightBtn, UIEvent.EventButtonClick, function()
  end)
  self:subscribe(self.btnQuestionMark, UIEvent.EventButtonClick, function()
    UI:openWnd("fragmentPool")
  end)
end

function WinFragmentLottery:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name == leftShopName and packet.randomRewardList and packet.randomRewardList[1] and packet.randomRewardList[1].subKey then
      UI:openWnd("obtainRewardDialog", packet.randomRewardList, Define.RewardBoxActor.Fragment)
    end
  end)
end

function WinFragmentLottery:initLeftBtn(leftShowInfo)
  local leftPriceInfo = leftShowInfo.price[1]
  self.txtLeftBtnPriceText:SetText(leftPriceInfo.count)
  self.imgLeftBtnPrice:SetImage(leftPriceInfo.icon)
  self.txtLeftBtnText:SetText(Lang:toText("gui_fragment_furniture_text_1"))
end

function WinFragmentLottery:initRightBtn()
end

function WinFragmentLottery:setActorWindow()
  if self.actorName then
    self.actorItemActorWnd:SetActor1(self.actorName, self.idleAction)
    self.actorItemActorWnd:SetActorScale(3)
  end
  if self.skin then
    for k, v in pairs(self.skin) do
      self.actorItemActorWnd:UseBodyPart(k, v)
    end
  end
end

function WinFragmentLottery:updateUI()
  self.actorName = nil
  self.skin = nil
  self.idleAction = nil
  local leftBtnCfg = Shop.Cfg(leftShopName, Me, {})
  if not leftBtnCfg or not leftBtnCfg.price then
    Lib.logError("UI open fail, leftCfg error", Lib.v2s(leftBtnCfg))
    return
  end
  local leftShowInfo = leftBtnCfg:getShowInfo()
  if not leftShowInfo then
    return
  end
  self.actorName = leftBtnCfg.actorName
  self.skin = leftBtnCfg.skin
  self.idleAction = leftBtnCfg.idleAction
  self:setActorWindow()
  self:initLeftBtn(leftShowInfo)
  self:initRightBtn()
end

function WinFragmentLottery:onHide()
  UI:closeWnd("fragmentLottery")
end

function WinFragmentLottery:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("fragmentLottery")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinFragmentLottery:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:updateUI()
end

function WinFragmentLottery:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinFragmentLottery
