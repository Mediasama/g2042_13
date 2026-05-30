local WinTransitions = M

function WinTransitions:init()
  WinBase.init(self, "Transitions.json")
  self:initUI()
  self:initEvent()
end

function WinTransitions:initUI()
end

function WinTransitions:initEvent()
end

function WinTransitions:subscribeEvent()
end

function WinTransitions:initView()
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

function WinTransitions:onHide()
  UI:closeWnd("transitions")
end

function WinTransitions:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("transitions")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinTransitions:onOpen()
  initSomeData(self)
  self:subscribeEvent()
  self:initView()
  self:root():addUIShowEffects1(nil, self._timer, true, function()
    self:onHide()
  end, "g2042_transition.effect")
end

function WinTransitions:onClose()
  initSomeData(self)
end

return WinTransitions
