local WinBlackboard = M
local BlackboardTextColorConfig = T(Config, "BlackboardTextColorConfig")
local PEN_HEIGHT = 110
local PEN_WIDTH = 62
local PEN_SPACE = 31

function WinBlackboard:init()
  WinBase.init(self, "Blackboard.json")
  self:initUI()
  self:initEvent()
end

function WinBlackboard:initUI()
  self.imgBg = self:child("Blackboard-Bg")
  self.txtTitle = self:child("Blackboard-Title")
  self.editInputEdit = self:child("Blackboard-Input-Edit")
  self.txtContent = self:child("Blackboard-Content")
  self.closeBtn = self:child("Blackboard-Close-Btn")
  self.okBtn = self:child("Blackboard-Ok-Btn")
  self.imgColorTab = self:child("Blackboard-Color-Tab")
  self.imgColorLyt = self:child("Blackboard-Color-Layout")
  self.editInputEdit:SetMaxLength(World.cfg.blackboardMaxChatCount or 80)
  self.penGrid = UIMgr:new_widget("grid_view", self.imgColorLyt)
  self.penGrid:InitConfig(PEN_SPACE, 0, 20)
  self.itemsAdapter = UIMgr:new_adapter("blackboardPen", PEN_WIDTH, PEN_HEIGHT)
  self.penGrid:invoke("setAdapter", self.itemsAdapter)
  self.penGrid:SetClipChild(false)
  self.penGrid:SetMoveAble(false)
  self.itemsAdapter:clearItems()
  self:initPen()
end

function WinBlackboard:initEvent()
  self:subscribe(self.closeBtn, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.okBtn, UIEvent.EventButtonClick, function()
    self:saveMsg()
    UI:closeWnd(self)
  end)
  self:subscribe(self.editInputEdit, UIEvent.EventEditTextInput, function(window, trigger)
    if not self.blackboardData then
      return
    end
    local inputStr = self.editInputEdit:GetPropertyString("Text", "")
    local validationMsg = World.CurWorld:filterWord(inputStr)
    if validationMsg ~= inputStr then
      Me:showCentreTip({
        tip = Lang:toText("gui_blackboard_msg_wrongful"),
        duration = 2
      })
      self.editInputEdit:SetProperty("Text", "")
      return
    end
    self.blackboardData.msg = inputStr
    self:setMsg()
  end)
end

function WinBlackboard:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CHANGE_BLACKBOARD_TEXT_COLOR, function(colorId)
    self.blackboardData.colorId = colorId
    self:setMsg()
  end)
end

function WinBlackboard:initPen()
  local cfg = BlackboardTextColorConfig:getAllCfgs()
  self.imgColorLyt:SetWidth({
    0,
    #cfg * (PEN_WIDTH + PEN_SPACE)
  })
  self.itemsAdapter:setData(cfg)
end

function WinBlackboard:setMsg()
  local color = BlackboardTextColorConfig:getCfgColor(self.blackboardData.colorId or 1)
  local msg = self.blackboardData.msg
  local str = ""
  if color then
    if msg then
      str = color .. msg
    end
  else
    str = msg
  end
  self.txtContent:SetText(str)
  self.editInputEdit:SetProperty("Text", msg)
end

function WinBlackboard:initView()
  if self.blackboardData then
    Lib.emitEvent(Event.EVENT_CHANGE_BLACKBOARD_TEXT_COLOR, self.blackboardData.colorId or 1)
  end
end

function WinBlackboard:onHide()
  UI:closeWnd("blackboard")
end

function WinBlackboard:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("blackboard")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinBlackboard:onOpen(blackboardData, attachObjID)
  self.attachObjID = attachObjID
  self.blackboardData = blackboardData or {}
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinBlackboard:saveMsg()
  if self.blackboardData then
    Me:sendPacket({
      pid = "SaveBlackBoardData",
      data = self.blackboardData,
      targetObjID = self.attachObjID
    })
  end
end

function WinBlackboard:onClose()
  Lib.logWarning("onClose")
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  Me:sendPacket({
    pid = "OperateBlackboard",
    type = "Close",
    targetObjID = self.attachObjID
  })
  self.attachObjID = nil
  self.blackboardData = nil
end

return WinBlackboard
