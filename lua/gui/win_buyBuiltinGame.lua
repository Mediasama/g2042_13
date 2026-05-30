local WinBuyBuiltinGame = M
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")

function WinBuyBuiltinGame:init()
  WinBase.init(self, "BuyBuiltinGame.json")
  self:initUI()
  self:initEvent()
end

function WinBuyBuiltinGame:initUI()
  self.imgMain = self:child("BuyBuiltinGame-Main")
  self.txtTitle = self:child("BuyBuiltinGame-Title")
  self.btnClose = self:child("BuyBuiltinGame-Close")
  self.lytWait = self:child("BuyBuiltinGame-Wait")
  self.imgWaitBG = self:child("BuyBuiltinGame-WaitBG")
  self.txtWaitTitle = self:child("BuyBuiltinGame-WaitTitle")
  self.lytCD = self:child("BuyBuiltinGame-CD")
  self.imgCDBG = self:child("BuyBuiltinGame-CDBG")
  self.lytBuy = self:child("BuyBuiltinGame-Buy")
  self.imgBuyBG = self:child("BuyBuiltinGame-BuyBG")
  self.txtBuyTitle = self:child("BuyBuiltinGame-BuyTitle")
  self.btnBuySure = self:child("BuyBuiltinGame-BuySure")
  self.lytPrice = self:child("BuyBuiltinGame-Price")
  self.imgPriceIcon = self:child("BuyBuiltinGame-PriceIcon")
  self.txtPriceTxt = self:child("BuyBuiltinGame-PriceTxt")
  self.imgRemainBG = self:child("BuyBuiltinGame-RemainBG")
  self.remain = {
    icon = self:child("BuyBuiltinGame-ItemIcon"),
    count = self:child("BuyBuiltinGame-ItemCount")
  }
  self.buyDetail = {
    icon = self:child("BuyBuiltinGame-BuyItemIcon"),
    count = self:child("BuyBuiltinGame-BuyItemCount")
  }
  self.waitDetail = {
    icon = self:child("BuyBuiltinGame-WaitItemIcon"),
    count = self:child("BuyBuiltinGame-WaitItemCount")
  }
  self.txtTitle:SetText(Lang:toText("gui_not_enough_time"))
  self.txtWaitTitle:SetText(Lang:toText("gui_wait_time"))
  self.txtBuyTitle:SetText(Lang:toText("gui_get_it_now"))
end

function WinBuyBuiltinGame:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnBuySure, UIEvent.EventButtonClick, function()
    if self.shopName then
      Shop.Buy(self.shopName)
    end
    UI:closeWnd(self)
  end)
end

function WinBuyBuiltinGame:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TIMER_COUNT_DOWN_FINISH, function(cdName)
    if cdName == "BuiltinGame_Not_Enough_CD" then
      UI:closeWnd(self)
    end
  end)
end

function WinBuyBuiltinGame:updateData(params)
  self.typ = params.typ or Define.BuiltinGameType.None
  local bgsInfo = Me:getBuiltinGamesInfo()
  if not bgsInfo or not bgsInfo[self.typ] then
    return
  end
  local curInfo = bgsInfo[self.typ]
  local cd = curInfo.unfreeze - curInfo.freezeStartTs
  if self.CDWidget == nil then
    self.CDWidget = UIMgr:new_widget("timerCountDown", "BuiltinGame_Not_Enough_CD", curInfo.freezeStartTs, cd, nil, World.cfg.CustomTextColor.BuiltinGame_Not_Enough_CD)
    self.lytCD:AddChildWindow(self.CDWidget)
  end
  local managerCfg = BuiltinGameManagerConfig:getTypeData(self.typ)
  self.remain.icon:SetImage(Define.BuiltinGameTypeIcon.Normal[self.typ])
  self.remain.count:SetText(curInfo.count .. "/" .. managerCfg.freezeTask)
  self.waitDetail.icon:SetImage(Define.BuiltinGameTypeIcon.Big[self.typ])
  self.waitDetail.count:SetText("+" .. managerCfg.unfreezeTask)
  local cfg = Shop.Cfg(managerCfg.unfreezeShop, Me, {})
  if not cfg or not cfg.price then
    Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
    return
  end
  local showInfo = cfg:getShowInfo()
  if not (showInfo and showInfo.rewards) or not showInfo.rewards[1] then
    Lib.logError("UI open fail, showInfo error", Lib.v2s(showInfo))
    return
  end
  self.shopName = managerCfg.unfreezeShop
  local reward = showInfo.rewards[1]
  local price = showInfo.price[1]
  self.buyDetail.icon:SetImage(reward.icon)
  self.buyDetail.count:SetText("+" .. reward.count)
  self.imgPriceIcon:SetImage(price.icon)
  self.txtPriceTxt:SetText(price.count)
end

function WinBuyBuiltinGame:initView()
end

function WinBuyBuiltinGame:onHide()
  UI:closeWnd("buyBuiltinGame")
end

function WinBuyBuiltinGame:onShow(params)
  self:updateData(params)
  if not UI:isOpen(self) then
    UI:openWnd("buyBuiltinGame")
  end
end

function WinBuyBuiltinGame:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinBuyBuiltinGame:onClose()
  if self.CDWidget then
    self.lytCD:RemoveChildWindow1(self.CDWidget)
    self.CDWidget:invoke("destroy")
    self.CDWidget = nil
  end
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.shopName = nil
end

return WinBuyBuiltinGame
