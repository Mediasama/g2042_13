Player.GuideProp = {}
local customFuncs = {}
local genericFuncs = {}

local function toggleBottomTip(visible, tipParams)
  if not tipParams then
    return
  end
  local timerKey = tipParams.timerKey or "defaultTimerKey"
  if not Me.GuideBottomTipTimer then
    Me.GuideBottomTipTimer = {}
  end
  if Me.GuideBottomTipTimer[timerKey] then
    Me.GuideBottomTipTimer[timerKey]()
  end
  UI:closeWnd("bottomTip")
  if visible then
    local tip = tipParams.tip or "none"
    local showTime = tipParams.showTime
    UI:getWnd("bottomTip"):onShow(tip)
    if not showTime or showTime <= 0 then
      return
    end
    Me.GuideBottomTipTimer[timerKey] = Me:lightTimer("NewbieBottomTipTimer", showTime * 20, function()
      UI:closeWnd("bottomTip")
    end)
  end
end

local function findAndExecuteFunc(tab, name, args)
  if not tab[name] then
    return
  end
  tab[name](args)
end

function Player.GuideProp:step_func(funcName, params)
  for k, v in pairs(params or {}) do
    findAndExecuteFunc(genericFuncs, k, v)
  end
  findAndExecuteFunc(customFuncs, funcName, params)
end

function Player.GuideProp:step_end_func(funcName, endParams, params)
  for k, v in pairs(params or {}) do
    findAndExecuteFunc(genericFuncs, "close_" .. k, v)
  end
  for k, v in pairs(endParams or {}) do
    findAndExecuteFunc(genericFuncs, k, v)
  end
  findAndExecuteFunc(customFuncs, funcName, params)
end

function customFuncs.guideBuyHouse(params)
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE, Define.GuideTip.OutDec, true)
end

function customFuncs.closeBuyHouse(params)
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE, Define.GuideTip.OutDec, false)
  UI:openWnd("chatMini")
end

function customFuncs.guideToSelfHouse(params)
  UI:closeWnd("chatMain")
  local outSideDoor = World.CurWorld:getEntity(Me:getHouseObjId("outSideDoor") or 0)
  if outSideDoor and params.outSideDoorBuff then
    outSideDoor:addClientBuff(params.outSideDoorBuff)
  end
end

function customFuncs.closeGuideToSelfHouse(params)
  local outSideDoor = World.CurWorld:getEntity(Me:getHouseObjId("outSideDoor") or 0)
  if outSideDoor and params.outSideDoorRemoveBuff then
    outSideDoor:removeClientTypeBuff("fullName", params.outSideDoorRemoveBuff)
  end
end

function customFuncs.showDecEditTip(params)
  if Me:prop("decorating") <= 0 then
    Me.curPlayerCameraYaw = Blockman.instance:getViewerYaw()
    Me.curPlayerCameraPitch = Blockman.instance:getViewerPitch()
    Me:changeCameraMode("editInner", "innerDecoration")
  end
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE, Define.GuideTip.InnerDec, true)
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE, Define.GuideTip.EditConfirm, true)
end

function customFuncs.closeDecEditTip(params)
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE, Define.GuideTip.InnerDec, false)
  Lib.emitEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE, Define.GuideTip.EditConfirm, false)
end

function customFuncs.showFreeChoiceEffect(params)
  Lib.emitEvent(Event.EVENT_GUIDE_UI_EFFECT_CAN_SHOW, "outDecoration", true, function()
    toggleBottomTip(true, params._bottomTip)
  end)
end

function customFuncs.closeFreeChoiceEffect(params)
  Lib.emitEvent(Event.EVENT_GUIDE_UI_EFFECT_CAN_SHOW, "outDecoration", false)
end

function customFuncs.checkOpenedDecOutUI(params)
  if Me:prop("decorating") <= 0 then
    Me.curPlayerCameraYaw = Blockman.instance:getViewerYaw()
    Me.curPlayerCameraPitch = Blockman.instance:getViewerPitch()
    Me:changeCameraMode("editInner", "outDecoration")
  end
  Lib.emitEvent(Event.EVENT_UPDATE_UI_DATA, "showSwitchInnerEffect", {
    visible = true,
    page = params.page,
    func = function()
      toggleBottomTip(true, params._pageBottomTip)
    end
  })
end

function customFuncs.closeDecOutGuide(params)
  Lib.emitEvent(Event.EVENT_UPDATE_UI_DATA, "showSwitchInnerEffect", {
    visible = false,
    func = function()
      toggleBottomTip(false, {})
    end
  })
end

function customFuncs.guideBuyInnerWallPaper(params)
  if Me:prop("decorating") <= 0 then
    Me.curPlayerCameraYaw = Blockman.instance:getViewerYaw()
    Me.curPlayerCameraPitch = Blockman.instance:getViewerPitch()
    Me:changeCameraMode("editInner", "innerDecoration")
  end
end

function customFuncs.teachSceneSpin(params)
  if Me:prop("decorating") <= 0 then
    Me.curPlayerCameraYaw = Blockman.instance:getViewerYaw()
    Me.curPlayerCameraPitch = Blockman.instance:getViewerPitch()
    Me:changeCameraMode("editInner", "innerDecoration")
  end
end

function customFuncs.finishTeachSceneSpin(params)
  Lib.emitEvent(Event.EVENT_UPDATE_UI_DATA, "showFreeChoiceContent", {visible = true})
end

local directConfirmBuy

function customFuncs.guide2BuyGuideEgg(params)
  directConfirmBuy = {
    confirmName = params.confirmName,
    shopCfg = params.shopCfg
  }
end

function customFuncs.closeGuide2BuyGuideEgg(params)
  directConfirmBuy = nil
end

function customFuncs.updatePhoneBtnList(params)
  UI:getWnd("phone"):updatePhoneApp()
  UI:openWnd("g2042SignIn")
end

Lib.subscribeEvent(Event.EVENT_OBJECT_INTERACTION_CHECKIN, function(objID, isEnter)
  if Me.getIsFinishGuide and Me:getIsFinishGuide() then
    return
  end
  if not isEnter then
    return
  end
  local obj = World.CurWorld:getEntity(objID)
  if not obj then
    return
  end
  local name = obj:cfg()._name
  Lib.emitEvent(Event.EVENT_NEWCOMER_GUIDE, "EnterInteractionArea", name)
  if directConfirmBuy and directConfirmBuy.confirmName == name .. "_direct_confirm" then
    Shop.Buy(directConfirmBuy.shopCfg)
  end
end)
Lib.subscribeEvent(Event.EVENT_CLOSE_WINDOW, function(uiName)
  if Me.getIsFinishGuide and Me:getIsFinishGuide() then
    return
  end
  if not Me.data then
    return
  end
  if type(uiName) ~= "string" then
    return
  end
  local data = Me:data("main").guide_navigation
  if data and data.params == "timeout_delivery_" .. uiName then
    Me:sendPacket({
      pid = "GuideTimeoutDelivery"
    })
  end
end)

function Player.GuideProp:setCancelOpenChatMain(value)
  Me.cancelOpenChatMain = value or nil
end

function Player.GuideProp:isCancelOpenChatMain()
  return Me.cancelOpenChatMain
end

function Player.GuideProp:bottomTip(visible, tipParams)
  toggleBottomTip(visible, tipParams)
end

function genericFuncs.openUI(params)
  UI:openWnd(params.uiName, params.uiData)
end

local function closeGuideNavigationTimer()
  if not Me:data("main").guide_navigation then
    Me:data("main").guide_navigation = {timer = nil, params = nil}
  end
  if not Me:data("main").guide_navigation.timer then
    return
  end
  Me:data("main").guide_navigation.timer()
  Me:data("main").guide_navigation.timer = nil
  Me:data("main").guide_navigation.params = nil
end

function genericFuncs.navigation(params)
  closeGuideNavigationTimer()
  Me:setGuideTargetNew(params.uniqueKey, params.toMap, params.toPos, params.image, params.speed, params.target_show_arrow)
  if not params.timeout_delivery or not next(params.timeout_delivery) then
    return
  end
  local timeout_params = params.timeout_delivery
  local sec = timeout_params.sec
  if not sec or sec <= 0 then
    return
  end
  Me:data("main").guide_navigation.timer = Me:lightTimer("navigationTimer", sec * 20, function()
    if Me:prop("decorating") <= 0 and (params.toPos and Lib.getPosDistance(Me:getPosition(), params.toPos) > (timeout_params.dis or 5) or params.toMap == "self_house" and Me.map.id ~= Me:getHouseObjId("homeMap") or Me.map.name ~= params.toMap) then
      Me:data("main").guide_navigation.params = "timeout_delivery_" .. timeout_params.uiName
      UI:openWnd(timeout_params.uiName, timeout_params.uiData)
    end
    return true
  end)
end

function genericFuncs.close_navigation(params)
  closeGuideNavigationTimer()
  Me:setGuideTargetNew(params.uniqueKey)
end

function genericFuncs.bottomTip(params)
  toggleBottomTip(true, params)
end

function genericFuncs.close_bottomTip(params)
  toggleBottomTip(false, params)
end

function genericFuncs.hideChatMain(value)
  Me.GuideProp:setCancelOpenChatMain(value)
  if value then
    UI:closeWnd("chatMain")
    UI:closeWnd("chatMini")
  end
end

function genericFuncs.close_hideChatMain(_)
  Me.GuideProp:setCancelOpenChatMain(nil)
end
