local WinBuiltinGameRemain = M
local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")

function WinBuiltinGameRemain:init()
  WinBase.init(self, "BuiltinGameRemain.json")
  self:initUI()
  self:initEvent()
  self.orgWidth = 198
  self.orgHeight = 140
end

function WinBuiltinGameRemain:initUI()
  self.imgBuyBG = self:child("BuyBuiltinGame-RemainBG")
  self.lytBuy = self:child("BuyBuiltinGame-Remain")
  self.imgBuyBuiltinGameItemIcon = self:child("BuyBuiltinGame-ItemIcon")
  self.txtBuyBuiltinGameItemCount = self:child("BuyBuiltinGame-ItemCount")
  self.btnRemain = self:child("BuiltinGameRemain-RemainBtn")
  self.lytBuiltinGameRemainTime = self:child("BuiltinGameRemain-Time")
  self.lytBuiltinGameRemainTime:SetVisible(false)
end

function WinBuiltinGameRemain:initEvent()
  self:subscribe(self.btnRemain, UIEvent.EventButtonClick, function()
    Me:checkJoinGame(self.type)
  end)
end

function WinBuiltinGameRemain:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLOSE_BUILTIN_GAME_REWARD_UI, function()
    if self.data then
      self:syncData(self.data)
    end
  end)
end

function WinBuiltinGameRemain:initView()
end

function WinBuiltinGameRemain:onHide()
  UI:closeWnd("builtinGameRemain")
end

function WinBuiltinGameRemain:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("builtinGameRemain")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinBuiltinGameRemain:syncData(data)
  self.type = data.builtinGameType
  local bgsInfo = Me:getBuiltinGamesInfo()
  if not bgsInfo or not bgsInfo[self.type] then
    return
  end
  local curInfo = bgsInfo[self.type]
  if not curInfo then
    Lib.logError("not BuiltinGamesInfo, type", self.type)
    return
  end
  local managerCfg = BuiltinGameManagerConfig:getTypeData(self.type)
  local remainCount = managerCfg.freezeTask - curInfo.count
  if remainCount < 0 then
    remainCount = 0
  end
  self.lytBuiltinGameRemainTime:SetVisible(curInfo.unfreeze ~= 0)
  if curInfo.unfreeze ~= 0 then
    local cd = curInfo.unfreeze - curInfo.freezeStartTs
    if not self.remainTimeWidget then
      self.remainTimeWidget = UIMgr:new_widget("timerCountDown", "BuiltinGame_Remain_CD" .. self.type, curInfo.freezeStartTs, cd)
      self.remainTimeWidget:invoke("setTextFontSize", "NF16")
      self.remainTimeWidget:invoke("setTextColor", {
        0.09019607843137255,
        1,
        1,
        1
      })
      self.lytBuiltinGameRemainTime:AddChildWindow(self.remainTimeWidget)
    else
    end
  end
  self.imgBuyBuiltinGameItemIcon:SetImage(Define.BuiltinGameTypeIcon.Normal[self.type])
  self.txtBuyBuiltinGameItemCount:SetText(remainCount .. "/" .. managerCfg.freezeTask)
end

function WinBuiltinGameRemain:onOpen(cfg, objID)
  self.data = {
    builtinGameType = cfg.gameType
  }
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
  self:syncData(self.data)
end

function WinBuiltinGameRemain:onClose()
  if self.remainTimeWidget then
    self.lytBuiltinGameRemainTime:RemoveChildWindow1(self.remainTimeWidget)
    self.remainTimeWidget:invoke("destroy")
    self.remainTimeWidget = nil
  end
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinBuiltinGameRemain
