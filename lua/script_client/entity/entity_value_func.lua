local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local NewbieClient = require("script_client.newbie.newbie_client")
local oldBuiltinGameValValue

function Entity.ValueFunc:curBuiltinGameVal(value)
  if self.objID ~= Me.objID then
    return
  end
  UI:getWnd("gameMain"):setPhoneBtnVisible(not value)
  if not value or not next(value) then
    Me:setGuideTargetNew("BuiltinGameGuideTarget")
  end
  UI:getWnd("gameMain"):trySyncBuiltinGameVal(value, oldBuiltinGameValValue)
  if value and next(value) then
    if value.typ == Define.BuiltinGameType.Meituan then
      for _, v in pairs(value.val) do
        if v.enable then
          Me:setGuideTargetNew("BuiltinGameGuideTarget", v.map, v.pos)
        end
      end
    end
    if value.guideMainNpc and value.checkJoinGameDirectReward then
      local cfg = BuiltinGameManagerConfig:getTypeData(value.typ)
      Me:setGuideTargetNew("BuiltinGameGuideTarget", cfg.mainNpc.map, cfg.mainNpc.pos)
    end
  end
  oldBuiltinGameValValue = value
end

function Entity.ValueFunc:furBag(value)
  Lib.emitEvent(Event.EVENT_BUY_NEW_FUR)
end

function Entity.ValueFunc:ManorFurNum(value)
  Lib.emitEvent(Event.EVENT_BUY_NEW_FUR)
end

function Entity.ValueFunc:bodyMesh(value)
  for body, info in pairs(value) do
    for mesh, tga in pairs(info) do
      self:changeMeshTexture(body, mesh, tga)
    end
  end
end

function Entity.ValueFunc:atlasData(value)
  Lib.emitEvent(Event.EVENT_UPDATE_ATLAS_DATA)
end

function Entity.ValueFunc:curPetStatus(value)
  if self.objID ~= Me.objID then
    return
  end
  Me:syncPetHeadUI(value)
end

function Entity.ValueFunc:curCarryPetId(value)
  if self.objID ~= Me.objID then
    return
  end
  Lib.emitEvent(Event.EVENT_CURRENT_PET_CHANGES, value)
end

function Entity.ValueFunc:areaStatus(value)
  if not value or self.objID ~= Me.objID then
    return
  end
  if value == Define.AreaStatus.Business then
    Lib.emitEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, "home", "set:g2042_main_interface.json image:btn_0_sendhome")
    Me:setAreaStayTime(true, Define.AreaTimeType.BusinessTime, os.time())
  elseif value == Define.AreaStatus.Living then
    Lib.emitEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, "home", "set:g2042_main_interface.json image:btn_0_transfertothehall")
    Me:setAreaStayTime(true, Define.AreaTimeType.ResidentTime, os.time())
  elseif value == Define.AreaStatus.OtherHouse then
    Lib.emitEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, "home", "set:g2042_main_interface.json image:btn_0_sendmap")
  elseif value == Define.AreaStatus.MyHouse then
    Lib.emitEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, "home", "set:g2042_main_interface.json image:btn_0_transfertothehall")
    Me:setAreaStayTime(true, Define.AreaTimeType.MyHouseTime, os.time())
  elseif value == Define.AreaStatus.PetShop then
    Lib.emitEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, "home", "set:g2042_main_interface.json image:btn_0_sendhome")
    Me:setAreaStayTime(true, Define.AreaTimeType.PetShopTime, os.time())
  end
end

function Entity.ValueFunc:visitUserId(value)
  if not value or value == 0 or self.objID ~= Me.objID then
    return
  end
  if Me:isFriendShip(value) then
    Me:setAreaStayTime(true, Define.AreaTimeType.FriendHouseTime, os.time())
  else
    Me:setAreaStayTime(true, Define.AreaTimeType.OtherHouseTime, os.time())
  end
end

function Entity.ValueFunc:axis(value)
  self.axis = value
end

function Entity.ValueFunc:manorId(value)
  Me:createClientManorEntity()
end

function Entity.ValueFunc:curManorType(manorType)
  Me:createClientManorEntity()
end

function Entity.ValueFunc:builtinGamesInfo(value)
  if self.objID ~= Me.objID then
    return
  end
  if not value then
    return
  end
  local BuiltinGameManager = T(World, "BuiltinGameManager")
  BuiltinGameManager:syncMainNpcHeadInfo()
end

function Entity.ValueFunc.goldIndex(value)
  Lib.emitEvent(Event.EVENT_UPDATE_GOLD_STAR)
end

function Entity.ValueFunc:signInState(value)
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.SignIn, value and 1 or 0)
end

function Entity.ValueFunc:guideStep(value)
end

function Entity.ValueFunc:curNewbieStep(value)
  if self.objID ~= Me.objID then
    return
  end
  if not value then
    return
  end
  NewbieClient.SetStep(value)
end

function Entity.ValueFunc:fragmentData(value)
  if not value or self.objID ~= Me.objID then
    return
  end
  Me:updateSyntheticState(value)
end

function Entity.ValueFunc:canSynthetic(value)
  if self.objID ~= Me.objID then
    return
  end
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.Synthetic, value and 1 or 0)
end

function Entity.ValueFunc:authList(value)
  Lib.emitEvent(Event.EVENT_AUTH_UPDATE, self.objID, value)
end

function Entity.ValueFunc:recordGoldChangeState(val)
  Me:tryShowRecommendShopByGoldChange(val)
end

function Entity.ValueFunc:sendBulletScreenCount(value)
  if self.objID ~= Me.objID then
    return
  end
  Lib.emitEvent(Event.EVENT_UPDATE_BULLET_SCENE_COMMENT_COUNT)
end

function Entity.ValueFunc:newcomerStep(value)
  if self.objID == Me.objID and value == Define.FinishGuide then
    UI:getWnd("phone"):updatePhoneApp()
    Me.GuideProp:setCancelOpenChatMain(nil)
    Lib.emitEvent(Event.EVENT_NEWCOMER_GUIDE_FINISHED)
    UI:openWnd("chatMini")
  end
end

function Entity.ValueFunc:petEggCaches()
  Lib.emitEvent(Event.EVENT_EGG_CACHE_NUM_CHANGE)
end

function Entity.ValueFunc:lastLoginTime(value)
  if not (0 < value) or value < Define.ReleaseVersionTime then
  end
end

function Entity.ValueFunc:recommendShowTime(value)
  Lib.emitEvent(Event.EVENT_REFRESH_RECOMMEND_SHOP_ENTRANCE)
end

function Entity.ValueFunc:paletteData(value)
  if not value then
    return
  end
  Lib.emitEvent(Event.EVENT_UPDATE_PREVIEW_PALETTE, self.objID, value)
end

function Entity.ValueFunc:blackboardData(value)
  if not value then
    return
  end
  Lib.emitEvent(Event.EVENT_UPDATE_BLACKBOARD_TEXT, self.objID, value)
end

function Entity.ValueFunc:cardData(value)
  Lib.emitEvent(Event.EVENT_CARD_DATA_CHANGE, value)
end
