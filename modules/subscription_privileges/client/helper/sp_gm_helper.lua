local SPGMHelperClient = T(Lib, "SPGMHelperClient")

function SPGMHelperClient:GMClearData(player)
  player:sendPacket({
    pid = "C2SSPGMHandle",
    command = Define.SPGM_COMMAMD.CLEAR_DATA
  })
end

function SPGMHelperClient:GMSetVipStage(player, vipStage)
  player:sendPacket({
    pid = "C2SSPGMHandle",
    command = Define.SPGM_COMMAMD.SET_VIP_STAGE,
    vipStage = vipStage
  })
end

function SPGMHelperClient:GMSetSubscribeState(player, state)
  player:sendPacket({
    pid = "C2SSPGMHandle",
    command = Define.SPGM_COMMAMD.SET_SUBSCRIBE_STATE,
    state = state
  })
end

return SPGMHelperClient
