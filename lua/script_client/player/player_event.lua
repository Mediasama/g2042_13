local playerEventEngineHandler = L("playerEventEngineHandler", player_event)
local events = {}
local resetGameResultType = {
  [2] = "ACCESS_FAILED",
  [3] = "TRANSFER_FAILED",
  [4] = "VISITOR_FULLED",
  [5] = "VERSION_UNMATCHED",
  [6] = "NETWORK_CONNECT_FAILED",
  [7] = "UNKNOW_ERROR"
}
local ignoreEngineEvents = {resetGameResult = true}

function player_event(player, event, ...)
  if not ignoreEngineEvents[event] then
    playerEventEngineHandler(player, event, ...)
  end
  local func = events[event]
  if func then
    func(player, ...)
  end
end

function events:resetGameResult(resultCode, networkConnected)
  Lib.logWarning("resetGameResult  ", resultCode, networkConnected)
  if networkConnected then
    self:sendPacket({
      pid = "ResetGameFailed",
      resultCode = resultCode,
      resultType = resetGameResultType[resultCode]
    })
    local langKey = ""
    if resultCode == 4 then
      langKey = "game_allocation_failure_user_full"
    elseif resultCode == 5 then
      langKey = "game_allocation_failure_version_mismatch"
    else
      langKey = "game_allocation_failure"
    end
    Me:showCommonDialog({
      msgText = langKey,
      leftText = "cancel",
      rightText = "sure"
    })
  else
    loadingPage(20)
  end
end

function events:onGameActionTrigger(type, info)
  if type == Define.GAME_ACTION_SAVE_PHOTO then
    Me:savePhoto(info)
  end
end
