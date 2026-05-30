local DanceConfig = T(Config, "DanceConfig")
local WinDance = M
local tabIcon = {
  {
    normalIcon = "set:g2042_action.json image:btn_0_dance_moves_normal",
    selectIcon = "set:g2042_action.json image:btn_0_dance_moves_on"
  },
  {
    normalIcon = "set:g2042_action.json image:btn_0_common_action_normal",
    selectIcon = "set:g2042_action.json image:btn_0_common_action_on"
  },
  {
    normalIcon = "set:g2042_action.json image:btn_0_expression_normal",
    selectIcon = "set:g2042_action.json image:btn_0_expression_on"
  }
}
local initActionId = World.cfg.initActionId or 1

function WinDance:init()
  WinBase.init(self, "Dance.json")
  self:initData()
  self:initUI()
  self:initEvent()
end

function WinDance:initUI()
  self.lytMask = self:child("Dance-mask")
  self.imgInterface = self:child("Dance-Interface")
  self.lytInterfaceDataList = self:child("Dance-Interface-Data-List")
  self.btnClose = self:child("Dance-Close")
  self.lytInterfaceTabList = self:child("Dance-Interface-Tab-List")
  self.lytDanceEffect = self:child("Dance-Effect")
  self:initTab()
  self:initTabList()
  self:selectDance(initActionId)
end

function WinDance:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    self:onHide()
  end)
  self:subscribe(self.lytMask, UIEvent.EventWindowClick, function()
    self:onHide()
  end)
  Lib.subscribeEvent(Event.EVENT_DANCE_ACTION_CLICK, function(actionId)
    self:selectDance(actionId, true)
  end)
  Lib.subscribeEvent(Event.EVENT_DANCE_ACTION_TAB_CLICK, function(tabId)
    self:onCheckedTab(tabId)
  end)
end

function WinDance:subscribeEvent()
end

function WinDance:selectDance(actionId, startNow)
  local dance
  if actionId then
    for _, info in pairs(self.danceInfo or {}) do
      if info.id == actionId then
        info.select = true
        dance = info
      else
        info.select = false
      end
    end
  end
  self:updateList(self.tabId)
  UI:getWnd("gameMain"):updateCurrentDanceMoves(dance, startNow)
end

function WinDance:getCurDance()
  for _, info in pairs(self.danceInfo or {}) do
    if info.select then
      return info.id
    end
  end
end

function WinDance:initData()
  self.tabId = 1
  self.tabs = {}
  self.danceInfo = DanceConfig:getAllCfgs() or {}
end

function WinDance:initTab()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytInterfaceDataList)
  self.itemsGrid:InitConfig(28 * ratio, 22 * ratio, 2)
  self.itemsAdapter = UIMgr:new_adapter("danceItem", 100 * ratio, 100 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinDance:initTabList()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.tabGrid = UIMgr:new_widget("grid_view", self.lytInterfaceTabList)
  self.tabGrid:SetMoveAble(false)
  self.tabGrid:InitConfig(0, 20 * ratio, 1)
  for i, info in ipairs(tabIcon or {}) do
    info.id = i
    if not self.tabs[i] then
      local item = UIMgr:new_widget("danceTab")
      item:invoke("updateInfo", info)
      self.tabGrid:AddItem(item)
      self.tabs[i] = item
    end
  end
end

function WinDance:onCheckedTab(tabId)
  for i, tabItem in ipairs(self.tabs or {}) do
    if tabId == i then
      tabItem:invoke("onChecked", true)
    else
      tabItem:invoke("onChecked", false)
    end
  end
  self:updateList(tabId)
end

function WinDance:initView()
  self:onCheckedTab(self.tabId or 1)
end

function WinDance:updateList(tabId)
  tabId = tabId or self.tabId
  local data = {}
  for _, info in pairs(self.danceInfo or {}) do
    if info.type == tabId then
      table.insert(data, info)
    end
  end
  self.itemsAdapter:setData(data)
  self.tabId = tabId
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

function WinDance:onHide()
  UI:closeWnd("dance")
end

function WinDance:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("dance")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinDance:onOpen()
  initSomeData(self)
  self:subscribeEvent()
  self:initView()
  self.lytDanceEffect:addUIShowEffects1(self.imgInterface, self._timer, true, nil, "g2042_ui_lankuang.effect")
  UI:getWnd("gameMain").lytDance:SetVisible(false)
end

function WinDance:onClose()
  initSomeData(self)
  local wnd = UI:getWnd("gameMain")
  wnd.lytDance:SetVisible(not wnd.isRide)
end

return WinDance
