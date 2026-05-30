local Handlers = T(Trigger, "Handlers")
local syncSendPacket

function syncSendPacket(packet, trading)
  local initiator = Game.GetPlayerByUserId(trading.initiatorId)
  local target = Game.GetPlayerByUserId(trading.targetId)
  if initiator and initiator:isValid() then
    initiator:sendPacket(packet)
  end
  if target and target:isValid() then
    target:sendPacket(packet)
  end
  return initiator, target
end

function Handlers.EVENT_TRANSACTION_REQUEST(context)
  if not context then
    return
  end
  local player = context.initiator
  local target = context.target
  if player and player:isValid() then
    player:initiateTradeRequestFeedback(context.trading)
  end
  if target and target:isValid() then
    target:initiateTradeRequestFeedback(context.trading)
  end
end

function Handlers.EVENT_TRANSACTION_CLOSE(context)
  if not context then
    return
  end
  if context.player and context.player:isValid() and context.reason then
    context.player:showMsgTip(string.format("gui_transaction_close_%d", context.reason))
  end
  local trading = context.trading
  if trading then
    local packet = {
      pid = "CloseTransactionBehavior",
      reason = context.reason
    }
    syncSendPacket(packet, trading)
  end
end

function Handlers.EVENT_TRANSACTION_REQUEST_STOP(context)
  if not context then
    return
  end
  local trading = context.trading
  if trading then
    local packet = {
      pid = "CloseTransactionRequestUI",
      type = context.type
    }
    syncSendPacket(packet, trading)
  end
end

function Handlers.EVENT_TRANSACTION_OPENING(context)
  if not context then
    return
  end
  local trading = context.trading
  if trading then
    local packet = {
      pid = "OpenTransactionUI",
      trading = trading
    }
    syncSendPacket(packet, trading)
  end
end

function Handlers.EVENT_TRANSACTION_UPDATE(context)
  if not context then
    return
  end
  local trading = context.trading
  if trading then
    local packet = {
      pid = "UpdateTransactionUI",
      reason = context.reason,
      trading = trading
    }
    syncSendPacket(packet, trading)
  end
end

function Handlers.EVENT_TRANSACTION_CANCEL(context)
  if not context then
    return
  end
  local trading = context.trading
  if trading then
    local packet = {
      pid = "CloseTransactionUI",
      trading = trading,
      cancelPlayer = context.cancelPlayer.name
    }
    syncSendPacket(packet, trading)
  end
end
