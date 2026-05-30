local WinFragmentPool = M
local FragmentAtlasConfig = T(Config, "FragmentAtlasConfig")

function WinFragmentPool:init()
  WinBase.init(self, "FragmentPool.json")
  self:initUI()
  self:initEvent()
  self:initGridView()
end

function WinFragmentPool:initUI()
  self.imgBg = self:child("FragmentPool-Bg")
  self.txtTitle = self:child("FragmentPool-Title")
  self.btnQuitBtn = self:child("FragmentPool-Quit-Btn")
  self.lyContent = self:child("FragmentPool-Item-Content")
  self.imgEdge1 = self:child("FragmentPool-edge1")
  self.txtTitle:SetText(Lang:toText("gui_fragment_poor_title"))
end

function WinFragmentPool:initEvent()
  self:subscribe(self.btnQuitBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd("fragmentPool")
  end)
end

function WinFragmentPool:initGridView()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lyContent)
  self.itemsGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.itemsGrid:InitConfig(50 * ratio, 20 * ratio, 4)
  self.itemsAdapter = UIMgr:new_adapter("fragmentPoolItem", 145 * ratio, 145 * ratio)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
  self.itemsAdapter:clearItems()
  local data = FragmentAtlasConfig:getAllCfg()
  self.itemsAdapter:setData(data)
end

function WinFragmentPool:subscribeEvent()
end

function WinFragmentPool:initView()
end

function WinFragmentPool:onHide()
  UI:closeWnd("fragmentPool")
end

function WinFragmentPool:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("fragmentPool")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinFragmentPool:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinFragmentPool:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinFragmentPool
