local ShopConfig = T(Config, "ShopConfig")
local WinG2042Shop = M
local findShopId
local itemWidth = 345
local itemHeight = 565

function WinG2042Shop:init()
  WinBase.init(self, "G2042Shop.json")
  self:initData()
  self:initUI()
  self:initEvent()
end

function WinG2042Shop:initData()
  self.shopData = ShopConfig:getShopData()
  self.selectTabId = 1
  self.tabCells = {}
  self.shopItems = {}
  self.ratio = UIMgr.UIShowManage:getAdapterRatio()
end

function WinG2042Shop:initUI()
  self.imgMask = self:child("G2042Shop-Mask")
  self.lytBg = self:child("G2042Shop-Bg")
  self:child("G2042Shop-Title"):SetText(Lang:toText("gui_shop"))
  self.btnClose = self:child("G2042Shop-Close")
  self.imgLeftBg = self:child("G2042Shop-left-bg")
  self.imgTouIcon = self:child("G2042Shop-touIcon")
  self.lytTabPanel = self:child("G2042Shop-tabPanel")
  self.lstContentList = self:child("G2042Shop-contentList")
  self:initList()
end

function WinG2042Shop:initEvent()
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    self:onHide()
  end)
end

function WinG2042Shop:initList()
  self.tabGrid = UIMgr:new_widget("grid_view")
  self.lytTabPanel:AddChildWindow(self.tabGrid)
  self.tabGrid:SetAutoColumnCount(false)
  self.tabGrid:SetMoveAble(false)
  self.tabGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.tabGrid:InitConfig(0, 16 * self.ratio, 1)
  self:initTabList()
end

function WinG2042Shop:initTabList()
  for i, v in pairs(self.shopData or {}) do
    local tab = UIMgr:new_widget("g2042ShopTab")
    tab:SetWidth({1, 0})
    local fun
    
    function fun(tabId)
      self:onTabClick(tabId)
    end
    
    local data = {tabId = i, fun = fun}
    tab:invoke("updateData", data)
    self.tabGrid:AddItem(tab)
    self.tabCells[i] = tab
  end
end

function WinG2042Shop:onTabClick(tabId, ignoreReport)
  for i, cell in pairs(self.tabCells) do
    if tabId == i then
      cell:invoke("onSelect", true)
    else
      cell:invoke("onSelect", false)
    end
  end
  self.selectTabId = tabId
  self:updateShopItemList(tabId)
  if not ignoreReport then
    Me:reportSelectShopType(self.selectTabId)
  end
end

function WinG2042Shop:updateShopItemList(tabId)
  for i, v in pairs(self.shopItems or {}) do
    v:invoke("updateData")
  end
  for i, data in pairs(self.shopData[tabId] or {}) do
    if self.shopItems[i] then
      self.shopItems[i]:invoke("updateData", data)
    else
      local cell = UIMgr:new_widget("g2042ShopItem")
      cell:SetWidth({
        0,
        self.ratio * itemWidth
      })
      cell:SetHeight({
        0,
        self.ratio * itemHeight
      })
      cell:invoke("updateData", data)
      self.lstContentList:AddItem(cell)
      self.shopItems[i] = cell
    end
  end
  self.lstContentList:SetScrollOffset(0)
end

function findShopId(self, name)
  for _, data in pairs(self.shopData or {}) do
    for _, good in pairs(data or {}) do
      if name == good.shopName then
        return good.id
      end
    end
  end
end

function WinG2042Shop:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if UI:isOpen(self) then
      self:onTabClick(self.selectTabId, true)
      Me:showCentreTip({
        tip = "gui_buy_success",
        duration = 2
      })
      local shopId = findShopId(self, packet.name)
      if shopId then
        Me:reportShopBuy(shopId)
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BEFORE_BUY, function(shopName)
    local shopId = findShopId(self, shopName)
    if shopId then
      Me:reportShopClickToBuy(shopId)
    end
  end)
end

function WinG2042Shop:initView(tabId)
  self:onTabClick(tabId or self.selectTabId)
end

function WinG2042Shop:onHide()
  UI:closeWnd("g2042Shop")
end

function WinG2042Shop:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("g2042Shop")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinG2042Shop:onOpen(tabId)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(tabId)
end

function WinG2042Shop:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinG2042Shop
