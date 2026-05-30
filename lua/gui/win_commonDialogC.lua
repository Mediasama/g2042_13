M.NotDialogWnd = true

function M:init()
  WinBase.init(self, "Dialog.json", false)
  self.callBack = nil
  self:initContent()
  self:initEvent()
end

function M:initContent()
  self.redBtn = self:child("Dialog-red-btn")
  self.greenBtn = self:child("Dialog-green-btn")
  self.closeBtn = self:child("Dialog-close")
  self.redBtnText = self:child("Dialog-red-btn-text")
  self.greenBtnText = self:child("Dialog-green-btn-text")
  self.titleText = self:child("Dialog-title-text")
  self.contentText = self:child("Dialog-content")
  self.moneyIcon = self:child("Dialog-money-type")
end

function M:initEvent()
  self:subscribe(self.redBtn, UIEvent.EventButtonClick, function()
    if self.callBack then
      self.callBack(false)
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.greenBtn, UIEvent.EventButtonClick, function()
    if self.callBack then
      self.callBack(true)
    end
    UI:closeWnd(self)
  end)
  self:subscribe(self.closeBtn, UIEvent.EventButtonClick, function()
    if self.callBack then
      self.callBack(false)
    end
    UI:closeWnd(self)
  end)
end

function M:setData(args, callBack)
  if not args then
    return
  end
  self.callBack = callBack
  self.redBtnText:SetText(Lang:toText(args.leftText or ""))
  self.greenBtnText:SetText(Lang:toText(args.rightText or ""))
  self.titleText:SetText(Lang:toText(args.titleText or "gui_common_dialog_title"))
  self.moneyIcon:SetVisible(args.showMoneyIcon or false)
  self.redBtn:SetVisible(not args.hideBtns)
  self.greenBtn:SetVisible(not args.hideBtns)
  if args.countDownTime then
    local countDownTime = args.countDownTime
    
    local function tick()
      countDownTime = countDownTime - 1
      if not args.hideCountDownText then
        self.contentText:SetText(Lang:toText({
          args.msgText,
          math.ceil(countDownTime / 20)
        }))
      else
        self.contentText:SetText(Lang:toText({
          args.msgText or "",
          table.unpack(args.msgParams or {})
        }))
      end
      if countDownTime <= 0 then
        if self.callBack then
          self.callBack(false)
        end
        UI:closeWnd(self)
        return false
      end
      return true
    end
    
    self.timer = World.Timer(1, tick)
  else
    self.contentText:SetText(Lang:toText({
      args.msgText or "",
      table.unpack(args.msgParams or {})
    }))
  end
end

function M:onOpen(args, callBack)
  self:setData(args, callBack)
end

function M:onClose()
  if self.timer then
    self.timer()
    self.timer = nil
  end
end

return M
