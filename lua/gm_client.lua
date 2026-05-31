local GMItem = GM:createGMItem()
GMItem["template/client"] = function(self)
end
local editRegionMode = false
GMItem["template/\229\136\155\229\187\186\229\140\186\229\159\159"] = function(self)
  local debugDraw = DebugDraw.instance
  if editRegionMode and debugDraw:isEditRegionBoxEnabled() then
    debugDraw:setEnabled(false)
    debugDraw:setDrawRegionEnabled(false)
    debugDraw:setEditRegionBoxEnabled(false)
    UI:closeWnd("editRegionTool", 0)
  else
    editRegionMode = true
    if UI:isOpen("editRegionTool") then
      UI:getWnd("editRegionTool", true):onReload(0)
    else
      UI:openWnd("editRegionTool", 0)
    end
    debugDraw:setEnabled(true)
    debugDraw:setDrawRegionEnabled(true)
    debugDraw:setEditRegionBoxEnabled(true)
  end
  Me:cfg().collision = not debugDraw:isEditRegionBoxEnabled()
  Me:setFlyMode(debugDraw:isEditRegionBoxEnabled() and 1 or 0)
end
local isOpenFly = false
GMItem["template/\233\163\158\232\161\140"] = function(self)
  isOpenFly = not isOpenFly
  self:setFlyMode(isOpenFly and 1 or 0)
end
GMItem["g2042\233\128\154\231\148\168/\229\188\149\230\147\142shop\230\181\139\232\175\149"] = function(self)
  Shop.Buy("myplugin/gift_novice")
end
GMItem["g2042\233\128\154\231\148\168/\232\191\135\229\156\186\231\137\185\230\149\136"] = function(self)
  UI:getWnd("gameMain"):showTransitions()
end
GMItem["g2042\233\128\154\231\148\168/\230\137\147\229\188\128\228\186\164\230\152\147ui"] = function(self)
  UI:openWnd("g2042Transaction")
end
GMItem["g2042\233\128\154\231\148\168/\232\142\183\229\190\151\232\189\172\231\155\152\231\155\184\229\133\179"] = function(self)
  print("--------getDailyGoldCoinTurntableInfo--------", Lib.v2s(Me:getDailyGoldCoinTurntableInfo()))
end
GMItem["g2042\233\128\154\231\148\168/\228\185\176\229\174\157\231\174\177\230\151\182\233\151\180\230\181\139\232\175\149"] = function(self)
  Shop.Buy("myplugin/box_time_egg_time_01", {boxType = 1, boxIndex = 1})
end
GMItem["g2042\233\128\154\231\148\168/\229\174\157\231\174\177shop\230\181\139\232\175\149"] = function(self)
  Shop.Buy("myplugin/gift_novice", {boxType = 1, index = 1})
end
GMItem["g2042\233\128\154\231\148\168/\231\188\150\232\190\145\230\168\161\229\188\143"] = function(self)
  self:changeCameraMode("editInner")
end
GMItem["g2042\233\128\154\231\148\168/\229\143\130\232\167\130\230\168\161\229\188\143"] = function(self)
  self:changeCameraMode("normal")
end
GMItem["g2042\233\128\154\231\148\168/\230\137\147\229\188\128\231\148\187\230\157\191"] = function(self)
  UI:openWnd("palette")
end
GMItem["g2042\233\128\154\231\148\168/\230\184\133\233\153\164\230\142\168\232\141\144\231\164\188\229\140\133\232\167\166\229\143\145\230\172\161\230\149\176"] = function(self)
  local recommendCondData = self:getRecommendCondData() or {}
  for _, triggerType in pairs(Define.RecommendTriggerType) do
    recommendCondData[triggerType] = {}
  end
  self:setRecommendCondData(recommendCondData)
end
GMItem["\229\174\160\231\137\169/buyEgg"] = function(self)
  Shop.Buy("myplugin/pet_egg_animal_1")
end
GMItem["\229\174\160\231\137\169/headInfo"] = GM:inputStr(function(self, value)
  local arr = Lib.splitString(value, ",")
  local objID = Me:getCurCarryPetObjId()
  if not objID then
    return
  end
  if Me:data("main").hidePetHeadUI and Me:data("main").hidePetHeadUI[objID] then
    return
  end
  local width = tonumber(arr[1])
  local height = width * 0.5625
  UI:openHeadWnd(objID, "petHeadInfo", width, height, {
    customHeadOffset = {
      x = arr[2] or 0,
      y = arr[3] or -1,
      z = arr[4] or 0
    }
  }, Define.PetHeadInfo.Normal, nil)
end, function(self)
  return string.format("%.1f, %.1f, %.1f, %.1f", 12.8, -1, -1, 0)
end)
GMItem["g2042\233\128\154\231\148\168/\229\136\183\230\150\176\228\186\164\228\186\146UI"] = function(self)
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
end
local testClientObjID = 66666666
GMItem["C_entity/\229\136\155\229\187\186"] = function(self)
  local fullName = "myplugin/builtin_game_fruit_goods_apple"
  local entitysInfo = {}
  entitysInfo.actorName = "g2020_food.actor"
  entitysInfo.skin = {body = 1}
  entitysInfo.pos = {
    x = self:getPosition().x + 2,
    y = self:getPosition().y,
    z = self:getPosition().z + 2
  }
  entitysInfo.fullName = fullName
  entitysInfo.cfgName = fullName
  entitysInfo.objID = testClientObjID
  entitysInfo.curHp = 999999
  self:createMapClientEntity(self.map, entitysInfo)
end
GMItem.NewLine()
GMItem["C_entity/\230\137\147\229\141\176selfClientEntityData"] = function(self)
  print(" -------------------------- ", self.objID, Lib.v2s(self:data("clientEntitys")[1][testClientObjID], 5))
end
GMItem.NewLine()
GMItem["C_entity/\229\136\160\233\153\164\231\155\174\230\160\135\229\174\162\230\136\183\231\171\175entity"] = function(self)
  self:removeMapClientEntity(self.map, testClientObjID, true)
end
GMItem.NewLine()
GMItem["C_entity/\229\136\160\233\153\164\231\155\174\230\160\135\229\174\162\230\136\183\231\171\175entity-\228\184\141\230\184\133\233\153\164value\239\188\140\229\143\175\233\135\141\229\187\186"] = function(self)
  self:removeMapClientEntity(self.map, testClientObjID, false)
end
GMItem.NewLine()
GMItem["C_entity/\233\135\141\229\187\186\229\189\147\229\137\141\229\156\176\229\155\190\230\137\128\230\156\137clientEntity"] = function(self)
  self:recreateMapClientEntitys(self.map)
end
GMItem.NewLine()
GMItem["C_entity/\229\136\160\233\153\164\229\189\147\229\137\141map\231\154\132\229\174\162\230\136\183\231\171\175entity"] = function(self)
  self:clearMapClientEntity({
    mapId = self.map.id,
    removeValue = true
  })
end
GMItem.NewLine()
GMItem["C_entity/\229\136\160\233\153\164\229\189\147\229\137\141\231\142\169\229\174\182\230\137\128\230\156\137\231\154\132\229\174\162\230\136\183\231\171\175entity"] = function(self)
  self:clearAllClientEntity({removeValue = true})
end
GMItem.NewLine()
GMItem["BuiltinGame/UI:builtGmaeFruit"] = function(self)
  UI:getWnd("builtinGame"):onShow({
    typ = Define.BuiltinGameType.Fruit
  })
end
GMItem["BuiltinGame/UI:builtGmaeMeituan"] = function(self)
  UI:getWnd("builtinGame"):onShow({
    typ = Define.BuiltinGameType.Meituan
  })
end
local BuiltinGameManager = T(World, "BuiltinGameManager")
GMItem["BuiltinGame/ManagerInit"] = function(self)
  BuiltinGameManager:init()
end
GMItem["g2042/instance"] = function(self)
  local bm = Blockman.instance
  local cm = CameraManager:Instance()
  print("................", Lib.v2s(cm:getMainCamera():getPosition(), 2))
  print("----------------", bm:viewerRenderDistance())
  print("++++++++++++++++", Lib.v2s(bm:getCameraInfo()))
end
GMItem["\229\165\189\229\143\139/\230\143\144\231\164\186\229\138\168\231\148\187\230\181\139\232\175\149"] = function(self)
  UI:getWnd("friend"):addFriendTip(Define.InviteTipType.Normal, self.platformUserId, Define.InviteMsgType.Friend)
end
GMItem["\229\165\189\229\143\139/\231\148\179\232\175\183\230\181\139\232\175\149\228\186\139\228\187\182"] = function(self)
  Lib.emitEvent(Event.EVENT_FRIEND_OPERATION_CLIENT, "ADD_FRIEND", 59536)
end
GMItem["\229\165\189\229\143\139/\229\144\140\230\132\143\230\181\139\232\175\149\228\186\139\228\187\182"] = function(self)
  Lib.emitEvent(Event.EVENT_FRIEND_OPERATION_CLIENT, "AGREE", 59536)
end
GMItem["\229\165\189\229\143\139/\230\139\146\231\187\157\230\181\139\232\175\149\228\186\139\228\187\182"] = function(self)
  Lib.emitEvent(Event.EVENT_FRIEND_OPERATION_CLIENT, "REFUSE", 59536)
end
GMItem["\229\165\189\229\143\139/\229\136\160\233\153\164\230\181\139\232\175\149\228\186\139\228\187\182"] = function(self)
  Lib.emitEvent(Event.EVENT_FRIEND_OPERATION_CLIENT, "DELETE", 59536)
end
GMItem["g2042\233\128\154\231\148\168/\231\190\142\229\155\162\229\174\157\231\174\177\229\188\185\231\170\151"] = function(self)
  UI:openWnd("obtainRewardDialog", {
    {
      actorName = World.cfg.rewardDialogActor.builtinGameTreasureActor[2],
      count = 1
    },
    {
      actorName = "g2042_gold.actor",
      count = 100
    },
    {
      actorName = "g2042_gold.actor",
      count = 5
    }
  })
end
GMItem["g2042\233\128\154\231\148\168/\230\176\180\230\158\156\229\174\157\231\174\177\229\188\185\231\170\151"] = function(self)
  UI:openWnd("obtainRewardDialog", {
    {
      actorName = World.cfg.rewardDialogActor.builtinGameTreasureActor[3],
      count = 1
    },
    {
      actorName = "g2042_gold.actor",
      count = 100
    },
    {
      actorName = "g2042_gold.actor",
      count = 5
    }
  })
end
GMItem["g2042\233\128\154\231\148\168/\228\184\170\228\186\186\229\144\141\231\137\135"] = GM:inputStr(function(self, value)
  UI:openWnd("card", tonumber(value))
end)
GMItem["g2042\228\184\138\230\138\165C/\229\140\186\229\159\159"] = function(self)
  print("------------Player in area:", self:getArea())
end
GMItem["g2042\228\184\138\230\138\165C/\228\186\164\228\186\146"] = function(self)
  print("------------Player cur interaction:", self:getCurInteraction())
end
GMItem["g2042\228\184\138\230\138\165C/\229\140\186\229\159\159\230\151\182\233\149\191"] = function(self)
  print("------------Player cur stay time MyHouseTime:", self:getStayTime(Define.AreaTimeType.MyHouseTime))
  print("------------Player cur stay time OtherHouseTime:", self:getStayTime(Define.AreaTimeType.OtherHouseTime))
  print("------------Player cur stay time FriendHouseTime:", self:getStayTime(Define.AreaTimeType.FriendHouseTime))
  print("------------Player cur stay time BusinessTime:", self:getStayTime(Define.AreaTimeType.BusinessTime))
  print("------------Player cur stay time ResidentTime:", self:getStayTime(Define.AreaTimeType.ResidentTime))
  print("------------Player cur stay time PetShopTime:", self:getStayTime(Define.AreaTimeType.PetShopTime))
end
GMItem["guideTarget/+uniqueKey1"] = function(self)
  Me:setGuideTargetNew("uniqueKey1", "map_pet", {
    x = 25.46,
    y = 11.87,
    z = 18.96
  })
end
GMItem["guideTarget/-uniqueKey1"] = function(self)
  Me:setGuideTargetNew("uniqueKey1", nil, nil)
end
GMItem["guideTarget/+uniqueKey2"] = function(self)
  Me:setGuideTargetNew("uniqueKey2", "map_pet", {
    x = 30,
    y = 11.01,
    z = 30
  })
end
GMItem["guideTarget/-uniqueKey2"] = function(self)
  Me:setGuideTargetNew("uniqueKey2", nil, nil)
end
GMItem["guideTarget/+uniqueKey3"] = function(self)
  Me:setGuideTargetNew("uniqueKey3", "map_pet")
end
GMItem["guideTarget/-uniqueKey3"] = function(self)
  Me:setGuideTargetNew("uniqueKey3", nil, nil)
end
GMItem["guideTarget/+uniqueKeyHome"] = function(self)
  Me:setGuideTargetNew("uniqueKeyHome", "self_house")
end
GMItem["guideTarget/-uniqueKeyHome"] = function(self)
  Me:setGuideTargetNew("uniqueKeyHome", nil, nil)
end
GMItem["guideTarget/+guideLineT"] = function(self)
  print("+++++++++++++++", Lib.v2s({
    x = 30,
    y = 11.01,
    z = 30
  }))
  Me:setGuideTarget({
    x = 30,
    y = 11.01,
    z = 30
  }, Me:cfg().guideTexture)
end
GMItem["guideTarget/-guideLineT"] = function(self)
  Me:setGuideTarget(nil, Me:cfg().guideTexture)
end

GMItem["hacks/Magnet Toggle (F4)"] = function(self)
  World.MagnetEnabled = not World.MagnetEnabled
  Client.ShowTip(3, "Magnet " .. (World.MagnetEnabled and "ON" or "OFF"), 40)
end
GMItem["hacks/Free Phoenix (F5)"] = function(self)
  Shop.Buy("myplugin/pet_34")
  Shop.Buy("myplugin/pet_55")
end
GMItem["hacks/Dupe/Infinite Gold"] = function(self)
  Me:sendPacket({pid = "GetGoldByExchanging", grade = 1})
end
GMItem["hacks/Trade Dupe (Malicious)"] = function(self)
  local packet = {
    pid = "TransactionOperations",
    content = {
      lock = true,
      confirmTime = os.time(),
      chip = {
        {
          id = 1,
          tradingCount = -999999,
          rewardParams = {
            reward = {
              {type = "Item", name = "myplugin/gold", count = 1000000}
            }
          }
        }
      }
    }
  }
  Me:sendPacket(packet)
  Client.ShowTip(3, "Sent malicious trade packet", 40)
end

GMItem["g2042/\232\142\183\229\190\151\233\146\177\228\191\161\230\129\175"] = function(self)
  local wallet = Me:data("wallet")
  local str = ""
  for key, v in pairs(wallet) do
    str = str .. " " .. key .. ":" .. v.count .. " "
  end
  Client.ShowTip(3, str .. World.GameName .. " " .. EngineVersionSetting:getEngineVersion(), 600)
end
local setting = require("common.setting")
GMItem["newbie/step_list"] = GM:inputStr(function(self, value)
  value = value or 1
  local cur_step = value
  
  local function findNextStep(step)
    local newbieCfg = setting:fetch("guide", "myplugin/Guide_" .. step)
    return newbieCfg.step, newbieCfg.next_step
  end
  
  while value do
    cur_step, value = findNextStep(value)
    print("=====================", cur_step, value)
  end
end, function(self)
  return string.format("%d", 21001)
end)
return GMItem
