local SPGMHelperServer = T(Lib, "SPGMHelperServer")
local PlayerDataHelper = T(Lib, "PlayerDataHelper")

function SPGMHelperServer:onCommandHandle(player, packet)
  if not World.openGM then
    return
  end
  local command = packet.command
  if command == Define.SPGM_COMMAMD.CLEAR_DATA then
    player:setSubscribeVipStage(Define.SubscribeVIPStage.None)
    player:setSubscribeRewardState({})
    player:setSubscribeGameState(false)
    player:setFreeShopItemData({})
    player:setDailyFreeLimitDrawData({})
    player:setLimitCardRewarded(0)
  elseif command == Define.SPGM_COMMAMD.SET_VIP_STAGE then
    local vipStage = packet.vipStage
    player:setSubscribeVipStage(vipStage)
    PlayerDataHelper:dealSubscribeVipReward(player)
  elseif command == Define.SPGM_COMMAMD.SET_SUBSCRIBE_STATE then
    local state = packet.state
    player:setSubscribeGameState(state)
    PlayerDataHelper:dealSubscribeStateReward(player)
  end
end

return SPGMHelperServer
