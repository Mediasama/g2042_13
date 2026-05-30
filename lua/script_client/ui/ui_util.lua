local GUIWindow = _ENV.GUIWindow
local setting = require("common.setting")
local _worksTextures = {}

function GUIWindow:addMoneyWidget()
  local widget = UIMgr:new_widget("moneyItems")
  self:AddChildWindow(widget, "moneyItems")
end

function GUIWindow:addSkillItemsWidget()
  local widget = UIMgr:new_widget("skillItems")
  self:AddChildWindow(widget, "skillItems")
end

function GUIWindow:addUIShowEffects1(showNode, timerData, isShow, callback, effectName)
  local time = 1
  if effectName then
    time = self:SetEffectName(effectName)
    if time < 0 then
      time = 1
    end
  end
  self:PlayEffect()
  if showNode then
    showNode:SetVisible(false)
    self:SetVisible(true)
  end
  time = math.floor(time * 1000 / 50)
  timerData[#timerData + 1] = World.Timer(time, function()
    if showNode then
      showNode:SetVisible(isShow)
      self:SetVisible(not isShow)
    end
    if callback then
      callback()
    end
  end)
end

function GUIWindow:uiContinuousEffectSwitch(effects, timerData, callback)
  local fun
  
  function fun(effect, i)
    local time = self:SetEffectName(effect)
    time = math.floor(time * 1000 / 50)
    if time < 0 then
      time = 1
    end
    timerData[#timerData + 1] = World.Timer(time, function()
      if effects[i + 1] then
        fun(effects[i + 1], i + 1)
      elseif callback then
        callback()
      end
    end)
  end
  
  if effects[1] then
    fun(effects[1], 1)
  end
end

function UI:toggleWndsVisible(wnds, visible)
  for _, wndName in pairs(wnds or {}) do
    if not visible then
      UI:closeWnd(wndName)
    else
      UI:openWnd(wndName)
    end
  end
end

Lib.subscribeEvent(Event.EVENT_OPEN_WINDOW, function(uiName)
  Lib.emitEvent(Event.EVENT_NEWCOMER_GUIDE, "OpenUI", uiName)
  if Me and Me.reportUiOpen then
    Me:reportUiOpen(uiName)
  end
end)
local EngineUiCloseWnd = UI.closeWnd

function UI:closeWnd(name, ...)
  local uiName = name
  if type(name) == "table" and name:root() then
    local rootName = name:root():GetName()
    for k, v in pairs(self._windows) do
      if v:root():GetName() == rootName then
        uiName = k
        break
      end
    end
  end
  Lib.emitEvent(Event.EVENT_NEWCOMER_GUIDE, "CloseUI", uiName)
  Lib.emitEvent(Event.EVENT_CLOSE_WINDOW, uiName)
  if Define.needDataReportUi[uiName] then
    Me:reportUiClose(uiName)
  end
  EngineUiCloseWnd(self, name, ...)
end

function UI:toggleChildTouchable(wnd, switch)
  local findNodeWithIndex
  
  function findNodeWithIndex(root)
    local count = root:GetChildCount()
    for i = 1, count do
      local child = root:GetChildByIndex(i - 1)
      child:SetTouchable(switch)
      findNodeWithIndex(child)
    end
  end
  
  findNodeWithIndex(wnd:root())
end

function UI:filterPhoneBtn(orgList)
  local btnList = {}
  local jsonData = setting:fetch("ui_config", "myplugin/phone")
  for _, btnName in pairs(orgList) do
    local data = Lib.copy(jsonData[btnName])
    if not data then
      Lib.LogError("UI:getPhoneJsonData: [", btnName, "] not found !!!")
    elseif data.checkActivityShow and LimitedTimeActivityGameMgr then
      table.insert(btnList, btnName)
    elseif not data.checkCanShow or Lib.canMeetTheCondition(Me, nil, data.checkCanShow.conditions) then
      table.insert(btnList, btnName)
    end
  end
  return btnList
end

function UI:filterPhoneShowBtn(orgList)
  local btnList = {}
  local jsonData = setting:fetch("ui_config", "myplugin/phone")
  for _, btnName in pairs(orgList) do
    local data = Lib.copy(jsonData[btnName])
    if not data then
      Lib.LogError("UI:getPhoneJsonData: [", btnName, "] not found !!!")
    elseif data.checkActivityShow and LimitedTimeActivityGameMgr then
      if LimitedTimeActivityGameMgr[data.checkActivityShow] and LimitedTimeActivityGameMgr[data.checkActivityShow](LimitedTimeActivityGameMgr) then
        table.insert(btnList, btnName)
      end
    elseif not data.checkCanShow or Lib.canMeetTheCondition(Me, nil, data.checkCanShow.conditions) then
      table.insert(btnList, btnName)
    end
  end
  return btnList
end

function UI:setViewTexture(key, view)
  local texture = _worksTextures[key]
  if not texture then
    texture = Lib.derive(require("special.block_color_texture"))
    texture:initFromWin(key)
    texture:loadColorInfoFromUrl(key)
    _worksTextures[key] = texture
  end
  texture:show()
  view:SetImage(texture:getTextureName())
end
