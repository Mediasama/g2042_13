local WinG2042SignIn = M
local MonthlySignConfig = T(Config, "MonthlySignConfig")
local MonthText = {
  "January",
  "February",
  "March",
  "April",
  "May",
  "June",
  "July",
  "August",
  "September",
  "October",
  "November",
  "December"
}
local ROW_HEIGHT = 183

function WinG2042SignIn:init()
  WinBase.init(self, "SignIn.json")
  self:initUI()
  self:initEvent()
end

function WinG2042SignIn:initUI()
  self.imgThemeImg = self:child("SignIn-Theme-Img")
  self.imgPanelBg = self:child("SignInPanel-Bg")
  self.txtDateText = self:child("SignIn-Date-Text")
  self.txtRewardTipsText = self:child("SignIn-Reward-Tips-Text")
  self.btnCloseBtn = self:child("SignIn-Close-Btn")
  self.imgGridBg = self:child("SignIn-Grid-Bg")
  self.lytGridContent = self:child("SignIn-Grid-Item-Layout")
  self:InitGridView()
end

function WinG2042SignIn:initEvent()
  self:subscribe(self.btnCloseBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
end

function WinG2042SignIn:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SIGN_SUCCESS, function(packet)
    self:UpdateList(packet.month)
    if packet.success and not packet.notShowRewardDialog then
      UI:openWnd("signInRewardDialog", packet.month)
    end
  end)
end

function WinG2042SignIn:UpdateList(month)
  local signList = MonthlySignConfig:getAllCfgsByMonth(month)
  self.itemsAdapter:setData(signList or {})
  local signInfo = Me:getSignInfo()
  local signInRow = math.ceil(signInfo.index / self.itemsAdapter.view:ROW_SIZE())
  local offset = math.max(0, ROW_HEIGHT * signInRow - self.lytGridContent:GetPixelSize().y)
  self.itemsAdapter:setScrollOffset(-offset)
end

function WinG2042SignIn:initView()
  local month = tonumber(Lib.getMonth(os.time()))
  self.txtDateText:SetVisible(false)
  self.txtDateText:SetText(Lang:toText(MonthText[month]))
  self.txtRewardTipsText:SetText(Lang:toText("gui_sign_reward"))
  if self.descWidget == nil then
    self.descWidget = UIMgr:new_widget("rewardDescTips")
    self:root():AddChildWindow(self.descWidget)
    self.descWidget:SetVisible(false)
  end
end

function WinG2042SignIn:InitGridView()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytGridContent)
  self.itemsGrid:InitConfig(15 * ratio, 13 * ratio, 5)
  self.itemsAdapter = UIMgr:new_adapter("signRewardItem", 133 * ratio, 170 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinG2042SignIn:onHide()
  UI:closeWnd("signIn")
end

function WinG2042SignIn:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("signIn")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinG2042SignIn:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  local packet = {pid = "OnSignIn"}
  Me:sendPacket(packet)
end

function WinG2042SignIn:onClose()
  if self._allEvent then
    for _, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self.itemsAdapter:clearItems()
  if self.descWidget then
    self:root():RemoveChildWindow1(self.descWidget)
    self.descWidget:invoke("destroy")
    self.descWidget = nil
  end
end

return WinG2042SignIn
