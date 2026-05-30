local WinBlackboardText = M
local BlackboardTextColorConfig = T(Config, "BlackboardTextColorConfig")

function WinBlackboardText:init()
  WinBase.init(self, "BlackboardText.json")
  self:initUI()
  self:initEvent()
end

function WinBlackboardText:initUI()
  self.txtContent = self:child("BlackboardText-Content")
  self.txtContent:SetProperty("Font", World.cfg.blackboardFont or "NF14")
end

function WinBlackboardText:initEvent()
end

function WinBlackboardText:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_BLACKBOARD_TEXT, function(objID, data)
    if self.attachObjID ~= objID then
      return
    end
    self:setMsg(data)
  end)
end

function WinBlackboardText:setMsg(data)
  local str = ""
  if data then
    local color = BlackboardTextColorConfig:getCfgColor(data.colorId or 1)
    local msg = data.msg
    if color then
      if msg then
        str = color .. msg
      end
    else
      str = msg
    end
  end
  self.txtContent:SetText(str)
end

function WinBlackboardText:initView()
  local attach = World.CurWorld:getEntity(self.attachObjID)
  if not attach then
    return
  end
  self:setMsg(attach:getBlackboardData())
end

function WinBlackboardText:onHide()
  UI:closeWnd("blackboardText")
end

function WinBlackboardText:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("blackboardText")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinBlackboardText:onOpen(cfg, objID)
  self._allEvent = {}
  self.attachObjID = objID
  self:subscribeEvent()
  self:initView()
end

function WinBlackboardText:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinBlackboardText
