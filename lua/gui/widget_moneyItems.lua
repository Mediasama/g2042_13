local widget_base = require("ui.widget.widget_base")
local M = Lib.derive(widget_base)
local subscribeEvent = require("script_client.event_cache")

function M:init()
  widget_base.init(self, "MoneyItems.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function M:initUI()
  self.lytMoneyItemsDiamondLayout = self:child("MoneyItems-DiamondLayout")
  self.imgMoneyItemsDiamondIcon = self:child("MoneyItems-DiamondIcon")
  self.txtMoneyItemsDiamondNum = self:child("MoneyItems-DiamondNum")
  self.txtMoneyItemsCashCouponNum = self:child("MoneyItems-CashCouponNum")
  self.btnMoneyItemsCashCouponBtn = self:child("MoneyItems-CashCouponBtn")
  self.btnMoneyItemsDiamondBtn = self:child("MoneyItems-DiamondBtn")
  self.lytMoneyItemsGoldLayout = self:child("MoneyItems-GoldLayout")
  self.imgMoneyItemsGoldIcon = self:child("MoneyItems-GoldIcon")
  self.txtMoneyItemsGoldNum = self:child("MoneyItems-GoldNum")
  self.btnMoneyItemsGoldBtn = self:child("MoneyItems-GoldBtn")
  self.btnMoneyItemsStarBtn = self:child("MoneyItems-StarBtn")
  self.txtMoneyItemsStarNum = self:child("MoneyItems-StarNum")
  self.btnMoneyItemsShopBtn = self:child("MoneyItems-ShopBtn")
  self.txtMoneyItemsStarNum:SetText(Coin:countByCoinName(Me, "star"))
  local goldCount = Coin:countByCoinName(Me, "gold")
  self.txtMoneyItemsGoldNum:SetText(goldCount)
  self.targetVal = goldCount
  self.prevGoldCount = goldCount
  self:changeCurrency()
end

function M:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnMoneyItemsDiamondBtn, UIEvent.EventButtonClick, function()
    Interface.onRecharge(1)
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnMoneyItemsStarBtn, UIEvent.EventButtonClick, function()
    UI:openWnd("g2042StarProgress")
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnMoneyItemsCashCouponBtn, UIEvent.EventButtonClick, function()
    Interface.onRecharge(5)
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnMoneyItemsGoldBtn, UIEvent.EventButtonClick, function()
    if not World.cfg.openShop then
      UI:notOpenError()
      return false
    end
    UI:openWnd("g2042GoldExchange")
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnMoneyItemsShopBtn, UIEvent.EventButtonClick, function()
    if not World.cfg.openShop then
      UI:notOpenError()
      return false
    end
    if not Me:filterClick(self.btnMoneyItemsShopBtn:GetName()) then
      return
    end
    UI:openWnd("g2042Shop")
  end)
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_CHANGE_CURRENCY, function()
    self:changeCurrency()
  end)
end

function M:ClearTimer()
  if self.timer then
    self.timer()
    self.timer = nil
  end
end

function M:PlayTextJump(targetVal)
  self:ClearTimer()
  self.targetVal = targetVal
  local currVal = self.prevGoldCount or 0
  if currVal == targetVal then
    return
  end
  if self:root():IsVisible() then
    local offset = (targetVal - currVal) / 20
    if 0 < offset then
      offset = math.ceil(offset)
    else
      offset = math.floor(offset)
    end
    local forward = targetVal > currVal
    if self.goldSoundId then
      Me:stopSound(self.goldSoundId)
      self.goldSoundId = nil
    end
    if forward then
      self.goldSoundId = Me:playSound(World.cfg.GetGoldSound)
    end
    local isArrive = false
    self.timer = World.Timer(1, function()
      currVal = currVal + offset
      if forward then
        if currVal > targetVal then
          currVal = targetVal
          isArrive = true
        end
      elseif currVal < targetVal then
        currVal = targetVal
        isArrive = true
      end
      self.txtMoneyItemsGoldNum:SetText(currVal)
      if isArrive then
        self.timer = nil
        self.txtMoneyItemsGoldNum:SetText(targetVal)
        self.prevGoldCount = targetVal
        return false
      end
      return true
    end)
  else
    self.txtMoneyItemsGoldNum:SetText(targetVal)
    self.prevGoldCount = targetVal
  end
end

function M:changeCurrency()
  local wallet = Me:data("wallet")
  if wallet.gDiamonds then
    self.txtMoneyItemsDiamondNum:SetText(wallet.gDiamonds.count or 0)
  end
  if wallet.star then
    self.txtMoneyItemsStarNum:SetText(wallet.star.count or 0)
  end
  if wallet.gameCashCoupon then
    self.txtMoneyItemsCashCouponNum:SetText(wallet.gameCashCoupon.count or 0)
  end
  local num = Coin:countByCoinName(Me, "gold")
  self.imgMoneyItemsGoldIcon:SetImage(Coin:iconByCoinName("gold"))
  self:PlayTextJump(num)
end

function M:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self:ClearTimer()
end

return M
