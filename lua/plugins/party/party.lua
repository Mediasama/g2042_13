require("common.party_entity")
require("common.party_define")
require("player.player_party")
require("player.party_packet")
if World.isClient then
  require("gm_party")
  require("entity.entity_value_func")
  Lib.subscribeEvent(Event.EVENT_SELF_EXIT_GAME, function()
    Me:tryExitVoiceRoom()
  end)
else
  require("async_process.async_party")
  require("party_utils")
end
local handlers = {}

function handlers.defaultSetting()
  return {
    map = {
      name = "map_party",
      initPos = {
        x = 30,
        y = 15,
        z = 30
      }
    },
    enableFreeCounter = true,
    pullColdDownSecond = 3,
    oncePageNum = 30,
    createFreePartyCount = 5,
    maxPartyNameLength = 16,
    maxPartyDescLength = 200,
    partyInviteNumFactor = 1,
    settingCDTime = 30,
    partyInfo = {
      {
        time = 1,
        price = 1,
        partyMaxPlayer = 3,
        canUseFree = true,
        discount = 100
      },
      {
        time = 5,
        price = 15,
        partyMaxPlayer = 3,
        canUseFree = false,
        discount = 0
      },
      {
        time = 15,
        price = 45,
        partyMaxPlayer = 3,
        canUseFree = false,
        discount = 0
      }
    }
  }
end

function handlers.ENTITY_ENTER(context)
  local entity = context.obj1
  if not entity or not entity:isValid() then
    return
  end
  if entity.isPlayer then
    entity:syncFreePartyCount()
    entity:tryAddPartyCounter()
    print("entity enter, voice check", Game.voiceRoomId)
    if Game.voiceRoomId then
      entity:setPartyVoiceRoomId(Game.voiceRoomId)
    elseif Server.CurServer:isGameParty() then
      entity:createVoiceRoom()
    else
      entity:setPartyVoiceRoomId("")
    end
  else
  end
end

function handlers.ENTITY_LEAVE(context)
  local entity = context.obj1
  if not entity or not entity:isValid() then
    return
  end
  if entity.isPlayer then
    print("party, entity leave", entity.platformUserId)
    entity:tryDecPartyCounter()
    if entity.leaveInviteNum and entity.leaveInviteNum > 0 then
      entity:inviteParty(entity.leaveInviteNum, "createParty")
    end
    if Game.GetAllPlayersCount() <= 1 then
      AsyncProcess.RemoveVoiceRoom(Game.voiceRoomId)
    else
    end
  end
end

function handlers.PLAYER_BE_SEND_MESSAGE(context)
  print("-------PLAYER_BE_SEND_MESSAGE--------", context.obj1.objID, Lib.v2s(context.content))
  local player = context.obj1
  local content = context.content
  if content and content.key == "createParty" then
    if not player:canJoinParty() then
      return
    end
    if player and player:isValid() then
      local msg = {
        "ui_create_a_party",
        content.name
      }
      local params = {
        targetId = content.userId
      }
      player:topWorldTips(msg, "joinParty", params)
    end
  elseif content.key == "inviteParty" then
    if not player:canJoinParty() then
      return
    end
    if player and player:isValid() then
      local msg = {
        "tip_party_new_egg",
        content.name
      }
      local params = {
        targetId = content.userId
      }
      player:topWorldTips(msg, "joinParty", params)
    end
  elseif content and content.key == "getGiveLove" and player and player:isValid() then
    player:getLoveNumByTargetId(player.platformUserId)
  end
end

function handlers.KICK_OUT_PARTY(context)
  local player = context.obj1
  print("-------KICK_OUT_PARTY--------", context.obj1.objID)
  if not (player and player:isValid()) or not Server.CurServer:isGameParty() then
    return
  end
  player:reenterGame()
end

function handlers.likeParty(player, targetId)
  local content = {
    key = "getGiveLove"
  }
  AsyncProcess.giveLove(player.platformUserId, targetId, function(ret)
    if not player or player.removed then
      return
    end
    print("--love-----ret------", Lib.v2s(ret))
    if ret.code == 1 then
      AsyncProcess.SendBroadcastMessageMsgSend({targetId}, content, Define.BROADCAST_SEND_MSG, "user")
    end
  end)
end

function handlers.inviteParty(inviter)
  local attrInfo = inviter:getPlayerAttrInfo()
  if not attrInfo.mainInfo.targetUserId then
    Lib.logError("no attr target", Lib.v2s(attrInfo), debug.traceback())
    return
  end
  AsyncProcess.GetPartyInfo(attrInfo.mainInfo.targetUserId, function(ret)
    print("----get--ret------", Lib.v2s(ret))
    if ret.code ~= 1 or not ret.data then
      return
    end
    local leftNum = ret.data.maxPlayerNum - ret.data.curPlayerNum
    if leftNum <= 0 then
      Lib.logDebug("left num return", leftNum)
      return
    end
    inviter:inviteParty(leftNum, "inviteParty")
  end)
end

function handlers.endParty(player)
  if World.isClient then
    Me:sendPacket({pid = "EndParty"})
  elseif player and player:isValid() then
    player:tryEndMyParty()
  end
end

function handlers.isParty()
  if World.isClient then
    return Game.IsGameParty()
  else
    return Server.CurServer:isGameParty()
  end
end

return function(name, ...)
  if type(handlers[name]) ~= "function" then
    return
  end
  return handlers[name](...)
end
