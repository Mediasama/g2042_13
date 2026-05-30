local WinCenterTip = M

function WinCenterTip:init()
  WinBase.init(self, "CenterTip.json")
  self:initUI()
  self:initEvent()
end

function WinCenterTip:initUI()
  self.imgBg = self:child("CenterTip-Bg")
  self.txtText = self:child("CenterTip-Text")
end

function WinCenterTip:initEvent()
end

function WinCenterTip:subscribeEvent()
end

function WinCenterTip:initView()
end

function WinCenterTip:updateUI(args)
  local showTime = args.showTime or 40
  local msg = args.msg
  if self.timer then
    self.timer()
  end
  self.txtText:SetText(Lang:toText(msg))
  local time = 0
  self.timer = Me:lightTimer("WinCenterTip updateUI", 20, function()
    time = time + 20
    if time >= showTime then
      UI:closeWnd("centerTip")
      return false
    end
    return true
  end)
end

function WinCenterTip:onOpen(args)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self:updateUI(args)
end

function WinCenterTip:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  if self.timer then
    self.timer()
    self.timer = nil
  end
end

return WinCenterTip
