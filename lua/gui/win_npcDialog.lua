local WinNpcDialog = M
local addCurIndex

function WinNpcDialog:init()
  WinBase.init(self, "NpcDialog.json")
  self:initUI()
  self:initEvent()
end

function WinNpcDialog:initUI()
  self.imgBG = self:child("NpcDialog-BG")
  self.imgContents = self:child("NpcDialog-Contents")
  self.imgPanel = self:child("NpcDialog-Panel")
  self.imgPanelDec = self:child("NpcDialog-PanelDec")
  self.imgIcon = self:child("NpcDialog-Icon")
  self.txtName = self:child("NpcDialog-Name")
  self.txtDetail = self:child("NpcDialog-Detail")
  self.btnNext = self:child("NpcDialog-Next")
end

function addCurIndex(self)
  local index = self.curIndex + 1
  if index > #self.showData then
    index = #self.showData
  end
  self.curIndex = index
end

function WinNpcDialog:initEvent()
  self:subscribe(self.btnNext, UIEvent.EventButtonClick, function()
    addCurIndex(self)
    self:updateView()
  end)
  self:subscribe(self:root(), UIEvent.EventWindowClick, function()
    if self.ready2Quit then
      UI:closeWnd("npcDialog")
    else
      addCurIndex(self)
      self:updateView()
    end
  end)
end

function WinNpcDialog:subscribeEvent()
end

function WinNpcDialog:updateView()
  if not self.showData or not self.curIndex then
    return
  end
  local curIndexInfo = self.showData[self.curIndex]
  if not curIndexInfo then
    return
  end
  self.ready2Quit = self.curIndex == #self.showData
  self.txtDetail:SetText(Lang:toText(curIndexInfo.detailText))
  self.txtName:SetText(Lang:toText(curIndexInfo.name))
end

function WinNpcDialog:onHide()
  UI:closeWnd("npcDialog")
end

function WinNpcDialog:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("npcDialog")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinNpcDialog:initView()
  self:root():SetLevel(World.cfg.guideUILevel)
end

function WinNpcDialog:onOpen(data)
  if not data or not next(data) then
    UI:closeWnd("npcDialog")
    return
  end
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self.curIndex = 1
  self.ready2Quit = false
  self.showData = data
  self:updateView()
end

function WinNpcDialog:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinNpcDialog
