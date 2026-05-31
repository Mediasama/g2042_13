require("script_client.shop.shop")
require("script_client.player.player")
require("script_client.player.player_ui")
require("script_client.player.player_box")
require("script_client.player.player_packet")
require("script_client.player.player_interaction_event")
require("script_client.player.player_client_entitys_mgr")
require("script_client.player.player_friend")
require("script_client.player.player_report")
require("script_client.player.player_guide")
require("script_client.player.player_synthesis")
require("script_client.player.player_recommend_shop")
require("script_client.player.player_guide_target")
require("script_client.player.player_event")
require("script_client.entity.entity")
require("script_client.entity.entity_prop")
require("script_client.entity.entity_event")
require("script_client.entity.entity_click")
require("script_client.entity.entity_edit")
require("script_client.entity.entity_enter")
require("script_client.entity.entity_condition")
require("script_client.entity.entity_value_func")
require("script_client.entity.client_entity")
require("script_client.entity.entity_interaction_event")
require("script_client.builtin_game.builtin_game_manager")
require("script_client.skill.timeLine")
require("script_client.skill.oven_pizza_skill")
require("input_system")
require("script_client.event_cache")
require("script_client.ui.ui_util")
require("script_client.async_process.async_process")
require("script_client.skill.skill_missile")
local main = {}
local Pool = {}
local tickEngineHandler = L("tickEngineHandler", handle_tick)
local poolClass = require("script_client.pool.pool")

function handle_tick(frameTime)
  tickEngineHandler(frameTime)
end

function main:init()
  self:initLog()
  self:setGlobalProperty()
  self:loadConfig()
  CGame.instance:toggleDebugMessageShown(false)
  Blockman.instance:setRayTraceMesh(true)
  self:initPool()
  self:initGlobalEvent()
  UIMgr:registerWindow("openApplicationJumpAnimation")
  Plugins.CallPluginFunc("registerProfile", Define.profile)
  UIMgr:registerWindow("phone")
  UIMgr:registerWindow("dance")
  self:initGlobalTimer()
end

function main:initGlobalTimer()
  local disInteractionObjID = false
  World.LightTimer("mainGlobalTimer", 20, function()
    local myPos = Me:getPosition()
    if World.MagnetEnabled then
        local entities = World.CurWorld:getAllEntity()
        for _, entity in pairs(entities) do
            if entity and entity:isValid() then
                local cfg = entity:cfg()
                local fullName = cfg.fullName
                if fullName == "myplugin/client_gold_star" then
                    local props = entity:data("props") or {}
                    if props.starCfgId then
                        Me:sendPacket({pid = "PickStar", cfgId = props.starCfgId})
                    end
                elseif (fullName and string.find(fullName, "reward_gold")) or cfg.entityType == Define.EntityType.PartyEggRandomRewardItem then
                    local entPos = entity:getPosition()
                    local dist = Lib.getPosDistanceSqr(myPos, entPos)
                    if dist < 900 then -- 30 blocks
                        entity:setPosition(myPos)
                    end
                end
            end
        end
    end
    if Me:getIsFinishGuide() then
      local minDis = World.cfg.interactionDis
      local showPlayerInfo = false
      if disInteractionObjID then
        local player = World.CurWorld:getEntity(disInteractionObjID)
        if not (player and player:isValid()) or minDis < Lib.getPosDistanceSqr(myPos, player:getPosition()) then
          disInteractionObjID = false
          Lib.emitEvent(Event.EVENT_DISTANCE_INTERACTION, false)
        end
      else
        for objID, info in pairs(Game.GetAllPlayersInfo() or {}) do
          if objID ~= Me.objID then
            local player = World.CurWorld:getEntity(objID)
            if player and player:isValid() and player:getIsFinishGuide() and player:prop("decorating") <= 0 then
              local dis = Lib.getPosDistanceSqr(myPos, player:getPosition())
              if minDis > dis then
                showPlayerInfo = info
                minDis = dis
                disInteractionObjID = objID
              end
            end
          end
        end
        Lib.emitEvent(Event.EVENT_DISTANCE_INTERACTION, showPlayerInfo)
      end
    else
      Lib.emitEvent(Event.EVENT_DISTANCE_INTERACTION, false)
    end
    return true
  end)
end

function main:initPetSellBoardPool()
  local data = {
    name = "pet_sell_board",
    creator = function(param)
      local window = assert(UIMgr:new_wnd("petSellBoard"))
      return window
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 3
  }
  Pool.petSellBoard = poolClass.new(data)
end

function main:initPetAtlasPool()
  local data = {
    name = "pet_atlas",
    creator = function(param)
      local window = assert(UIMgr:new_wnd("petAtlas"))
      return window
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool.petAtlas = poolClass.new(data)
end

function main:initPetLittleAtlasPool()
  local data = {
    name = "little_atlas",
    creator = function(param)
      local window = assert(UIMgr:new_wnd("littleAtlas"))
      return window
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool.littleAtlas = poolClass.new(data)
end

function main:initPetRideTipPool()
  local data = {
    name = "pet_ride_tip",
    creator = function(param)
      local window = assert(UIMgr:new_wnd("rideTips"))
      return window
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool.rideTips = poolClass.new(data)
end

function main:initLikesPool()
  local data = {
    name = "likes",
    creator = function(param)
      return assert(UIMgr:new_wnd("likes"))
    end,
    destFun = function(window)
      if window.triggerUiClose then
        window:triggerUiClose(function()
          UI:closeSceneWnd(window:root():data("sceneKey"))
          UI:closeWnd(window)
        end)
      end
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:RemoveSceneWindowRender(key)
      end
    end,
    maxCount = 1
  }
  Pool.likes = poolClass.new(data)
end

function main:initPreviewPalettePool()
  local data = {
    name = "previewPalette",
    creator = function(param)
      return assert(UIMgr:new_wnd("previewPalette"))
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool.previewPalette = poolClass.new(data)
end

function main:initBlackboardPool()
  local data = {
    name = "blackboardText",
    creator = function(param)
      return assert(UIMgr:new_wnd("blackboardText"))
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool.blackboardText = poolClass.new(data)
end

function main:initSceneUIPool(uiName)
  local data = {
    name = "blackboardText",
    creator = function(param)
      return assert(UIMgr:new_wnd(uiName))
    end,
    destFun = function(window)
      UI:closeSceneWnd(window:root():data("sceneKey"))
      UI:closeWnd(window)
    end,
    formatFun = function(window)
      local key = window:root():data("sceneKey")
      if key then
        UI:closeWnd(window)
        window:root():setData("sceneKey", nil)
        GUISystem.instance:UnbindWorldWindow(key)
      end
    end,
    maxCount = 1
  }
  Pool[uiName] = poolClass.new(data)
end

function main:initPool()
  self:initPetSellBoardPool()
  self:initPetAtlasPool()
  self:initLikesPool()
  self:initPetLittleAtlasPool()
  self:initPetRideTipPool()
  self:initPreviewPalettePool()
  self:initBlackboardPool()
  self:initSceneUIPool("builtinGameRemain")
  self:initSceneUIPool("petStarTips")
end

function main:setGlobalProperty()
  GlobalProperty.Instance():setBoolProperty("DisableCheckBlockTouch", true)
end

function main:initLog()
  Lib.setDebugLog(CGame.Instance():isDebuging())
end

function main:loadConfig()
  local TurntableConfig = T(Config, "TurntableConfig")
  TurntableConfig:init()
  local ShopConfig = T(Config, "ShopConfig")
  ShopConfig:init()
  local StarposConfig = T(Config, "StarposConfig")
  StarposConfig:init()
  local DanceConfig = T(Config, "DanceConfig")
  DanceConfig:init()
  local FurShopConfig = T(Config, "FurShopConfig")
  FurShopConfig:init()
  local RandomPoolConfig = T(Config, "RandomPoolConfig")
  RandomPoolConfig:init()
  local PetConfig = T(Config, "PetConfig")
  PetConfig:init()
  local ManorConfig = T(Config, "ManorConfig")
  ManorConfig:init()
  local ManorManagerConfig = T(Config, "ManorManagerConfig")
  ManorManagerConfig:init()
  local EditWallTransparentConfig = T(Config, "EditWallTransparentConfig")
  EditWallTransparentConfig:init()
  local OutDecorationConfig = T(Config, "OutDecorationConfig")
  OutDecorationConfig:init()
  local MonthlySignConfig = T(Config, "MonthlySignConfig")
  MonthlySignConfig:init()
  local FragmentAtlasConfig = T(Config, "FragmentAtlasConfig")
  FragmentAtlasConfig:init()
end

local function togglePetHeadUIVisible(objID, rideOnId, hide)
  local petObjId = Me:getCurCarryPetObjId()
  if objID == petObjId and rideOnId == Me.objID or objID == Me.objID and rideOnId == petObjId then
    if not Me:data("main").hidePetHeadUI then
      Me:data("main").hidePetHeadUI = {}
    end
    Me:data("main").hidePetHeadUI[petObjId] = hide
    if hide then
      UI:closeHeadWnd(petObjId)
    else
      Me:syncPetHeadInfo(petObjId, Define.PetHeadInfo.Normal)
    end
  end
end

local function ridePetUpdate(objID, canClick)
  local entity = World.CurWorld:getEntity(objID)
  if not (entity and entity:isValid()) or entity:cfg().entityType ~= Define.EntityType.Pet then
    return
  end
  entity:updateShowName()
  entity.isCanMouseHit = canClick
end

function main:initGlobalEvent()
  Lib.subscribeKeyDownEvent("key.f5", function()
    Shop.Buy("myplugin/pet_34")
    Shop.Buy("myplugin/pet_55")
  end)
  Lib.subscribeKeyDownEvent("key.pull", function()
    local pos = Me:getPosition()
    local str = string.format("%.2f,%.2f,%.2f,%.2f", pos.x, pos.y, pos.z, Blockman.instance:viewerRenderYaw())
    PlatformUtil.copyToClipboard(str, string.len(str))
    print("PlatformUtil.copyToClipboard " .. str)
  end)
  Lib.subscribeKeyDownEvent("key.f4", function()
    World.MagnetEnabled = not World.MagnetEnabled
    Client.ShowTip(3, "Magnet " .. (World.MagnetEnabled and "ON" or "OFF"), 40)
    local setting = require("common.setting")
    local entityList = World.CurWorld:getAllEntity()
    for _, entity in pairs(entityList) do
      local cfg = setting:fetch("entity", entity:cfg().fullName)
      if cfg.interactionUI then
        local defaultCfg = cfg.interactionUI
        print(Lib.v2s(defaultCfg))
        Lib.emitEvent(Event.EVENT_OBJECT_INTERACTION_SET, entity.objID, true, defaultCfg)
      end
    end
  end)
  Lib.subscribeEvent(Event.EVENT_ENTITY_RIDE_ON, function(objID, rideOnId)
    if Me.objID == objID or Me:getCurCarryPetObjId() == objID then
      togglePetHeadUIVisible(objID, rideOnId, true)
      ridePetUpdate(objID, false)
      ridePetUpdate(rideOnId, false)
    end
    if Me.objID == objID then
      local target = World.CurWorld:getEntity(rideOnId)
      if target then
        if target:cfg().entityType == Define.EntityType.Palette then
          UI:openWnd("palette", target:getPaletteData(), rideOnId)
        elseif target:cfg().entityType == Define.EntityType.BlackboardText then
          UI:openWnd("blackboard", target:getBlackboardData(), rideOnId)
        end
      end
    end
  end)
  Lib.subscribeEvent(Event.EVENT_ENTITY_RIDE_OFF, function(objID, rideOnId)
    if Me.objID == objID or Me:getCurCarryPetObjId() == objID then
      togglePetHeadUIVisible(objID, rideOnId, false)
      ridePetUpdate(objID, true)
      ridePetUpdate(rideOnId, true)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_ENTITY_SPAWN, function(objID)
    local entity = World.CurWorld:getEntity(objID)
    if objID == Me:getHouseObjId("outHouse") then
      entity:showEffect(entity:cfg().headEffect)
    elseif objID == Me:getCurCarryPetObjId() then
      Me:showPetHeadUIByClient()
    end
    entity:setDistanceDynamicInfo()
    entity.isCanMouseHit = entity:cfg().canClick
    if not entity:cfg().sceneUI then
      return
    end
    local cfg = entity:cfg().sceneUI
    local pool = Pool[cfg.key]
    local ui
    local width = cfg.width
    local height = cfg.height
    assert(width or height, "must have width or height")
    if not width then
      width = height * Define.DefaultSceneRatio
    else
      height = height or width / Define.DefaultSceneRatio
    end
    if cfg.distance then
      if entity:data("main").sceneUITimer then
        entity:data("main").sceneUITimer()
      end
      entity:data("main").sceneUITimer = entity:lightTimer("sceneUITimer check distance", 10, function()
        ui = entity:data("main").petUi
        if Me:distance(entity) <= cfg.distance then
          ui = ui or pool:get()
          if ui and ui:root():data("sceneKey") ~= cfg.key .. objID then
            ui:root():setData("sceneKey", cfg.key .. objID)
            ui:show()
            ui:onOpen(cfg, objID)
            entity:data("main").petUi = ui
            if cfg.key == "likes" then
              GUISystem.instance:CreateSceneWindow(cfg.key .. objID, ui:root(), width, height, cfg.rotate, cfg.position, objID)
            else
              GUISystem.instance:BindWorldWindow(cfg.key .. objID, ui:root(), width, height, cfg.rotate, cfg.position, objID)
            end
          end
        elseif ui and ui:root():data("sceneKey") == cfg.key .. objID then
          pool:push(ui)
          entity:data("main").petUi = nil
        end
        return true
      end)
    else
      ui = pool:get()
      ui:root():setData("sceneKey", cfg.key .. objID)
      ui:show()
      ui:onOpen(cfg, objID)
      entity:data("main").petUi = ui
      if cfg.key == "likes" then
        GUISystem.instance:CreateSceneWindow(cfg.key .. objID, ui:root(), width, height, cfg.rotate, cfg.position, objID)
      else
        GUISystem.instance:BindWorldWindow(cfg.key .. objID, ui:root(), width, height, cfg.rotate, cfg.position, objID)
      end
    end
  end)
  Lib.subscribeEvent(Event.EVENT_ENTITY_REMOVED, function(objID)
    local entity = World.CurWorld:getEntity(objID)
    if not entity or not entity:cfg().sceneUI then
      return
    end
    local cfg = entity:cfg().sceneUI
    local pool = Pool[cfg.key]
    if entity:data("main").petUi then
      pool:push(entity:data("main").petUi)
      entity:data("main").petUi = nil
    end
  end)
  Lib.subscribeEvent(Event.EVENT_SCENE_TOUCH_MOVE, function()
    if Me.prop and Me:prop("decorating") > 0 then
      return
    end
    local cameraInfo = Blockman.instance:getCameraInfo(-1)
    local pitch = Blockman.instance:getViewerPitch()
    local maxPitch = World.cfg.cameraMaxPitch or 60
    if maxPitch < math.abs(pitch) then
      pitch = pitch < 0 and -1 * maxPitch or maxPitch
    end
    local dis = cameraInfo.viewCfg.distance * math.cos(math.rad(Blockman.instance:getViewerPitch()))
    local minDis = World.cfg.cameraCfg.cameraMinDis or 3
    if dis < minDis then
      dis = minDis
    end
    local curDis = dis - math.abs(Blockman.instance:getViewerPitch()) / cameraInfo.viewCfg.maxPitch * (dis - minDis)
    if Me.changeCameraView then
      Me:changeCameraView(nil, nil, nil, curDis, 0)
    else
      Lib.logError("not find function, changeCameraView")
    end
  end)
  Lib.subscribeEvent(Event.EVENT_CHECK_FRIEND, function(seleUid, seleObjId, seleName, btn)
    if not seleUid or not btn then
      return
    end
    btn:SetText(Lang:toText("ui.chat.addFriend"))
    if Me:isFriendShip(seleUid) then
      btn:SetText(Lang:toText("ui.chat.isFriend"))
    elseif FriendManager.requests[seleUid] then
      btn:SetText(Lang:toText("ui.chat.agreeFriend"))
    else
      local time = FriendManager.GetLastCdTime(seleUid, FriendManager.operationType.ADD_FRIEND)
      if 0 < time then
        btn:SetText(Lang:toText("gui_player_list_item_add_friend_msg_sent"))
      end
    end
  end)
  Lib.subscribeEvent(Event.EVENT_ADD_FRIEND, function(seleUid, seleObjId, seleName, btn)
    if not seleUid or not btn then
      return
    end
    if Me:isFriendShip(seleUid) then
      return
    elseif FriendManager.requests[seleUid] then
      AsyncProcess.FriendOperation(FriendManager.operationType.AGREE, seleUid)
      Client.ShowTip(3, Lang:toText("gui_friend_tip_agree"), 40)
    else
      local time = FriendManager.GetLastCdTime(seleUid, FriendManager.operationType.ADD_FRIEND)
      if time <= 0 then
        AsyncProcess.FriendOperation(FriendManager.operationType.ADD_FRIEND, seleUid)
        btn:SetText(Lang:toText("gui_player_list_item_add_friend_msg_sent"))
      end
    end
  end)
  Lib.subscribeEvent(Event.EVENT_FRIEND_OPERATION_NOTICE, function(operationType, playerPlatformId)
    local opType = FriendManager.operationType
    if operationType == opType.AGREE then
      operationType = 3
    elseif operationType == opType.ADD_FRIEND then
      operationType = 4
    end
    if type(operationType) == "number" then
      Lib.emitEvent(Event.EVENT_FRIEND_OPERATION_FOR_SERVER, operationType, playerPlatformId)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_FRIEND_OPERATION, function(operationType, userId)
    if operationType == 3 then
      Me:sendPacket({
        pid = "SendFriendOperation",
        operationType = operationType,
        userId = userId
      }, function()
      end)
    elseif operationType == 4 then
      Me:sendPacket({
        pid = "SendFriendOperation",
        operationType = operationType,
        userId = userId
      }, function()
      end)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_PLAYER_BEGIN, function()
    FriendManager.LoadFriendData(true)
  end)
  local oldChatViewStatus
  Lib.subscribeEvent(Event.EVENT_CHAT_VIEW_STATUS, function(status)
    if oldChatViewStatus == status then
      return
    end
    oldChatViewStatus = status
    local typ
    if status == Define.ChatViewStatus.Main then
      typ = Define.ChatBubbleEffectType.In
    elseif status == Define.ChatViewStatus.Hide or status == Define.ChatViewStatus.Mini then
      typ = Define.ChatBubbleEffectType.Out
    end
    if not typ then
      return
    end
    Me:sendPacket({
      pid = "PlayChatBubbleEffect",
      typ = typ
    })
  end)
  Lib.subscribeEvent(Event.EVENT_PLAYER_LOGIN, function(info)
    if info.userId == Me.platformUserId then
      Me:data("main").loginTime = os.time()
      Me:reportPlayerIn()
    end
  end)
  Lib.subscribeEvent(Event.EVENT_CHAT_MESSAGE, function(msg, fromname, voiceTime, emoji, args)
    if fromname ~= Me.name then
      return
    end
    if voiceTime then
      Me:reportSendVoice()
    else
      Me:reportSendMsg()
    end
  end)
  Lib.subscribeEvent(Event.EVENT_PLAYER_STATUS, function(status, uId, uName)
    if uId == Me.platformUserId and not Me.loadDef then
      Me.loadDef = true
      Me:tryInitFriends()
    end
  end)
  Lib.subscribeEvent(Event.EVENT_FINISH_LOAD_FRIEND_DATA, function()
    if not Me.loadFriends then
      Me.loadFriends = true
      Me:tryInitFriends()
    end
  end)
  Lib.subscribeEvent(Event.EVENT_SELF_EXIT_GAME, function()
    Me:reportPlayerOut()
  end)
  Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    local cfg = Shop.Cfg(packet.name, Me, packet)
    if cfg.uiParams and cfg.uiParams.successOpenUI then
      UI:openWnd(cfg.uiParams.successOpenUI, cfg)
    end
    if packet.name and type(packet.name) == "string" and packet.name:find("recommend") then
      Me:refreshRecommendEntrance(packet.name)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_LOAD_WORLD_END, function()
    if not UI:isOpen("bulletScreen") then
      UI:openWnd("bulletScreen")
    end
  end)
  local GestureHandler = {}
  
  function GestureHandler:handleInput(input)
    if UI:isOpen("decorationHouse") then
      local wnd = UI:getWnd("decorationHouse")
      if wnd.scene == "innerDecoration" or wnd.scene == "outDecoration" then
        return wnd:GestureHandler(input)
      end
    end
    return false
  end
  
  InputSystem.instance:addHandler(GestureHandler, 499)
end

main:init()
