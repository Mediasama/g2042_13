M.NotDialogWnd = true
local m_regId

function M:init()
  WinBase.init(self, "Dialog.json", false)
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
end

function M:initEvent()
  self:subscribe(self.redBtn, UIEvent.EventButtonClick, function()
    self:sendResult("left")
  end)
  self:subscribe(self.greenBtn, UIEvent.EventButtonClick, function()
    self:sendResult("right")
  end)
  self:subscribe(self.closeBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function M:onOpen(regId, title, content, btnInfo)
  m_regId = regId
  self:showUI(title, content, btnInfo)
end

function M:showUI(title, content, buttonInfo)
  self.titleText:SetText(Lang:toText(title or ""))
  local msg = ""
  if content then
    if content.msg and content.args then
      msg = {
        content.msg,
        table.unpack(content.args)
      }
    else
      msg = content
    end
  end
  self.contentText:SetText(Lang:toText(msg))
  if buttonInfo then
    self.redBtnText:SetText(Lang:toText(buttonInfo.leftContent or ""))
    self.greenBtnText:SetText(Lang:toText(buttonInfo.rightContent or ""))
    self.redBtn:SetVisible(not buttonInfo.hideBtns)
    self.greenBtn:SetVisible(not buttonInfo.hideBtns)
    if buttonInfo.countDownTime then
      local countDownTime = buttonInfo.countDownTime
      self.contentText:SetText(Lang:toText({msg, countDownTime}))
      self.timer = World.Timer(20, function()
        countDownTime = countDownTime - 1
        self.contentText:SetText(Lang:toText({msg, countDownTime}))
        if countDownTime <= 0 then
          self:sendResult("right")
          UI:closeWnd(self)
          return false
        end
        return true
      end)
    end
  end
end

function M:sendResult(buttonName)
  local regId = m_regId
  m_regId = nil
  if buttonName == "left" then
    Me:doCallBack("dialogTip", "commonDialog", regId, {button = "left"})
  elseif buttonName == "right" then
    Me:doCallBack("dialogTip", "commonDialog", regId, {button = "right"})
  end
  UI:closeWnd(self)
end

return M
