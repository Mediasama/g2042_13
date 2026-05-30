local UIAnimationManager = T(UILib, "UIAnimationManager")
local WinOpenApplicationJumpAnimation = M

function WinOpenApplicationJumpAnimation:init()
  WinBase.init(self, "OpenApplicationJumpAnimation.json")
  self:initUI()
  self:initEvent()
  self:root():SetLevel(40)
end

function WinOpenApplicationJumpAnimation:initUI()
  self:root():addMoneyWidget()
  self.lytEffectWnd = self:child("OpenApplicationJumpAnimation-Effect-Wnd")
end

function WinOpenApplicationJumpAnimation:initEvent()
end

function WinOpenApplicationJumpAnimation:subscribeEvent()
end

function WinOpenApplicationJumpAnimation:initView(node, uiName)
  self.lytEffectWnd:SetImage("set:g2042_pet_bag.json image:img_0_bg")
  if not node then
    self:onHide()
    return
  end
  local rect = node:root():GetUnclippedOuterRect()
  if rect then
    local nodeX = node:root():GetPixelSize().x
    local nodeY = node:root():GetPixelSize().y
    local wndX = self:root():GetPixelSize().x
    local wndY = self:root():GetPixelSize().y
    self.lytEffectWnd:SetArea({
      0,
      rect[1]
    }, {
      0,
      rect[2]
    }, {0, nodeX}, {0, nodeY})
    local param = {
      [1] = {
        moveStart = rect[1] / wndX .. ",0," .. rect[2] / wndY .. ",0",
        moveEnd = "0,0,0,0"
      },
      [2] = {
        sizeStart = nodeX / wndX .. ",0.0," .. nodeY / wndY .. ",0.0",
        sizeEnd = "1.0, 0.0, 1.0, 0.0"
      }
    }
    UIAnimationManager:play(self.lytEffectWnd, "open_app", function()
      self._timer[#self._timer + 1] = World.Timer(1, function()
        if uiName then
          UI:openWnd(uiName)
        end
        self._timer[#self._timer + 1] = World.Timer(3, function()
          self:onHide()
        end)
      end)
    end, param)
  else
    self:onHide()
  end
end

function WinOpenApplicationJumpAnimation:onHide()
  UI:closeWnd("openApplicationJumpAnimation")
end

function WinOpenApplicationJumpAnimation:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("openApplicationJumpAnimation")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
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

function WinOpenApplicationJumpAnimation:onOpen(node, uiName)
  initSomeData(self)
  self:subscribeEvent()
  self:initView(node, uiName)
end

function WinOpenApplicationJumpAnimation:onClose()
  initSomeData(self)
end

return WinOpenApplicationJumpAnimation
