function M:init()
  WinBase.init(self, "G2042GoldExchange.json", false)
  
  self:initUI()
end

function M:initUI()
  self.tsTitle = self:child("G2042GoldExchange-title_text")
  self.tsTitle:SetText(Lang:toText("gui_gold_exchange"))
  self.tsCubeNum = self:child("G2042GoldExchange-cube_num")
  self.tsGoldNum = self:child("G2042GoldExchange-gold_num")
  self.tsPbNum = self:child("G2042GoldExchange-progress_text")
  self.btnClose = self:child("G2042GoldExchange-close_btn")
  self.btnSub = self:child("G2042GoldExchange-sub_btn")
  self.btnAdd = self:child("G2042GoldExchange-add_btn")
  self.btnMax = self:child("G2042GoldExchange-max_btn")
  self.btnConfirm = self:child("G2042GoldExchange-confirm_btn")
  self.btnCancel = self:child("G2042GoldExchange-cancel_btn")
  self.txtCancel = self:child("G2042GoldExchange-Cancel-Text")
  self.txtConfirm = self:child("G2042GoldExchange-Confirm-Text")
  self.txtConfirmPrice = self:child("G2042GoldExchange-Confirm-Gold-Num")
  self.txtCancel:SetText(Lang:toText("cancel"))
  self.txtConfirm:SetText(Lang:toText("sure"))
  self.sdQuantity = self:child("G2042GoldExchange-slider")
  self:initEvent()
end

function M:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    UI:closeWnd("g2042GoldExchange")
  end)
  self:subscribe(self.btnSub, UIEvent.EventButtonClick, function()
    self:setExchangeInfoByGrade(self.grade - 1)
  end)
  self:subscribe(self.btnAdd, UIEvent.EventButtonClick, function()
    self:setExchangeInfoByGrade(self.grade + 1)
  end)
  self:subscribe(self.btnMax, UIEvent.EventButtonClick, function()
    local Contents = World.cfg.goldCoinExchangeContent
    self:setExchangeInfoByGrade(#Contents)
  end)
  self:subscribe(self.btnConfirm, UIEvent.EventButtonClick, function()
    if self:checkItemMoney(self.cube) then
      Me:showCommonDialog({
        leftText = "cancel",
        rightText = "sure",
        msgText = "gui_exchange_tips",
        msgParams = table.pack(self.cube, self.gold),
        titleText = "gui_exchange_tip_title"
      }, function(isSure)
        if isSure then
          local packet = {
            pid = "GetGoldByExchanging",
            grade = self.grade
          }
          Me:sendPacket(packet)
          UI:closeWnd("g2042GoldExchange")
        end
      end)
    end
  end)
  self:subscribe(self.btnCancel, UIEvent.EventButtonClick, function()
    UI:closeWnd("g2042GoldExchange")
  end)
  self:subscribe(self.sdQuantity, UIEvent.EventWindowTouchUp, function()
    local progress = self.sdQuantity:GetProgress()
    self:setExchangeInfo(progress)
  end)
  self:subscribe(self.sdQuantity, UIEvent.EventWindowTouchMove, function()
    local progress = self.sdQuantity:GetProgress()
    self:setExchangeInfo(progress)
  end)
  self:subscribe(self.sdQuantity, UIEvent.EventMotionRelease, function()
    self:adjustQuantitySlider()
  end)
end

function M:setExchangeInfo(progress)
  local Contents = World.cfg.goldCoinExchangeContent
  local ratio = math.floor(progress * (#Contents - 1) + 0.5)
  local nowProgress = ratio / (#Contents - 1)
  if self.progress ~= nowProgress then
    self.progress = nowProgress
    self.grade = ratio + 1
    local amount = Contents[self.grade]
    self.cube = amount.cube
    self.gold = amount.gold
    self.tsCubeNum:SetText(amount.cube)
    self.tsGoldNum:SetText(amount.gold)
    self.txtConfirmPrice:SetText("+ " .. amount.gold)
    self.tsPbNum:SetText(amount.cube .. "/" .. Contents[#Contents].cube)
  end
end

function M:adjustQuantitySlider()
  self.sdQuantity:SetProgress(self.progress)
end

function M:setExchangeInfoByGrade(grade)
  local Contents = World.cfg.goldCoinExchangeContent
  if 0 < grade and grade <= #Contents then
    self.grade = grade
    self.progress = (grade - 1) / (#Contents - 1)
    local amount = Contents[grade]
    self.cube = amount.cube
    self.gold = amount.gold
    self.tsCubeNum:SetText(amount.cube)
    self.tsGoldNum:SetText(amount.gold)
    self.txtConfirmPrice:SetText("+ " .. amount.gold)
    self.tsPbNum:SetText(amount.cube .. "/" .. Contents[#Contents].cube)
    self:adjustQuantitySlider()
  end
end

function M:checkItemMoney(cubeCost)
  local wallet = Me:data("wallet")
  if wallet.gDiamonds then
    local asset = wallet.gDiamonds.count + (wallet.gameCashCoupon and wallet.gameCashCoupon.count or 0)
    if cubeCost <= asset then
      return true
    else
      Me:noticeNotEnoughMoney("gDiamonds")
    end
  end
  return false
end

function M:onOpen()
  self:setExchangeInfoByGrade(1)
end

function M:onClose()
end

return M
