local Party = T(PartyManager, "Party")
local LuaTimer = T(Lib, "LuaTimer")

function Party:init()
end

function Party:onCreateParty(player, requestBody)
  local function startCreateParty(ret)
    if not player or player.removed then
      return
    end
    print("---create-----ret--------", Lib.v2s(ret))
    if ret.code == 1 then
      local ownerPlatformUserId = player.platformUserId
      player.leaveInviteNum = requestBody.maxPlayerNum
      self:createPartySuccess(player, ownerPlatformUserId)
      if requestBody.createType == Define.CreatePartyType.FREE then
        player:GetCreateFreePartyCount()
      end
    else
      player:sendPacket({
        pid = "createPartyFailTip",
        tipType = Define.CREATE_PARTY_FAIL.API_ERROR
      })
    end
  end
  
  print("--------requestBody--------", Lib.v2s(requestBody))
  AsyncProcess.createParty(player, requestBody, startCreateParty)
end

function Party:createPartySuccess(master)
  master:partyMasterCrossServer()
  LuaTimer:scheduleTimer(function()
    if master and master:isValid() then
      print("kick player")
      Game.KickOutPlayer(master)
    end
  end, 7000, 1)
end
