TradingManager.tradingList = {}
TradingManager.tradingRequestList = {}
TradingManager.tradingRefuseList = {}
local tradingRequestWaitingTime = World.cfg.tradingRequestWaitingTime or 15
local tradeDemandDistance = World.cfg.tradeDemandDistance or 15
local tradingRequestInterval = World.cfg.tradingRequestInterval or 10
local getPetData

function getPetData(pets)
  local data = {}
  for i, v in pairs(pets or {}) do
    table.insert(data, {
      id = v.id,
      cfgName = v.cfgName,
      level = v.level,
      name = v.name
    })
  end
  return data
end

function TradingManager:init()
  self.tradingId = 0
end

function TradingManager:initiateTradeRequest(initiator, target)
  local tradingRequest
  if self:determineWhetherTrading(initiator, target) then
    self.tradingId = self.tradingId + 1
    local tradingId = string.format("%#x", self.tradingId)
    initiator:setTradingId(tradingId)
    target:setTradingId(tradingId)
    self.tradingRequestList[tradingId] = {
      tradingId = tradingId,
      initiatorId = initiator.platformUserId,
      targetId = target.platformUserId,
      startTime = os.time()
    }
    tradingRequest = self.tradingRequestList[tradingId]
  end
  self:transactionFeedback("EVENT_TRANSACTION_REQUEST", {
    initiator = initiator,
    target = target,
    trading = tradingRequest
  })
end

function TradingManager:stopTradeRequest(player, isNoMoreTrade)
  local tradingId = player:getTradingId()
  if not tradingId then
    return
  end
  local tradingRequest = self.tradingRequestList[tradingId]
  if not tradingRequest then
    return
  end
  local initiator = Game.GetPlayerByUserId(tradingRequest.initiatorId)
  local target = Game.GetPlayerByUserId(tradingRequest.targetId)
  if initiator and initiator:isValid() and isNoMoreTrade then
    initiator:setRefuseTargetTransaction(target)
  end
  if not (initiator and initiator:isValid() and target) or not target:isValid() then
    self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
      reason = Define.TransactionEvent.PlayerLeave,
      trading = self.tradingRequestList[tradingId]
    })
    self:clearTransactionState(self.tradingRequestList[tradingId])
    return
  end
  local stopTradeRequestType = Define.stopTradeRequestType.Refuse
  if initiator.platformUserId == player.platformUserId then
    stopTradeRequestType = Define.stopTradeRequestType.Cancel
  end
  local data = {
    type = stopTradeRequestType,
    trading = self.tradingRequestList[tradingId]
  }
  self:transactionFeedback("EVENT_TRANSACTION_REQUEST_STOP", data)
  if initiator and initiator:isValid() then
    initiator:setTradingId()
  end
  if target and target:isValid() then
    target:setTradingId()
  end
  self.tradingRefuseList[tradingId] = self.tradingRequestList[tradingId]
  self.tradingRefuseList[tradingId].startTime = os.time()
  self:clearTransactionState(self.tradingRequestList[tradingId])
end

function TradingManager:determineWhetherTrading(initiator, target)
  if initiator.platformUserId == target.platformUserId then
    return false
  end
  if not (initiator and initiator:isValid()) or initiator.Logouting or initiator:getTradingId() or not initiator:getIsFinishGuide() then
    return false
  end
  if not (target and target:isValid()) or target.Logouting or target:getTradingId() or not target:getIsFinishGuide() then
    return false
  end
  for i, v in pairs(self.tradingRefuseList) do
    if v.initiatorId == initiator.platformUserId and v.targetId == target.platformUserId then
      return false
    end
  end
  if initiator:isRefuseTargetTransaction(target) then
    return false
  end
  return true
end

function TradingManager:tradingListProcessing()
  for i, tradingRequest in pairs(self.tradingRequestList) do
    if os.time() - tradingRequest.startTime > tradingRequestWaitingTime then
      self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
        reason = Define.TransactionEvent.Timeout,
        trading = tradingRequest
      })
      self:clearTransactionState(self.tradingRequestList[i])
    elseif not self:distanceDetection(tradingRequest) then
      self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
        reason = Define.TransactionEvent.PlayerLeave,
        trading = tradingRequest
      })
      self:clearTransactionState(self.tradingRequestList[i])
    end
  end
  for i, trading in pairs(self.tradingList) do
    local initiator = Game.GetPlayerByUserId(trading.initiatorId)
    local target = Game.GetPlayerByUserId(trading.targetId)
    local tradingId = trading.tradingId
    if not (initiator and target and initiator:isValid()) or not target:isValid() then
      self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
        reason = Define.TransactionEvent.PlayerLeave,
        trading = trading
      })
      self:clearTransactionState(self.tradingList[i])
    else
      local initiatorTID = initiator:getTradingId()
      local targetTID = target:getTradingId()
      if initiatorTID ~= tradingId or targetTID ~= tradingId then
        self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
          reason = Define.TransactionEvent.ErrorTradingId,
          trading = trading
        })
        self:clearTransactionState(self.tradingList[i])
      elseif not self:distanceDetection(trading) then
        self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
          reason = Define.TransactionEvent.PlayerLeave,
          trading = trading
        })
        self:clearTransactionState(self.tradingList[i])
      end
    end
  end
  for i, v in pairs(self.tradingRefuseList) do
    if os.time() - v.startTime > tradingRequestInterval then
      self.tradingRefuseList[i] = nil
    end
  end
end

function TradingManager:distanceDetection(trading)
  local isNormalRange = true
  if trading then
    local initiator = Game.GetPlayerByUserId(trading.initiatorId)
    local target = Game.GetPlayerByUserId(trading.targetId)
    if initiator and initiator:isValid() and target and target:isValid() then
      local pos1 = initiator:getPosition()
      local pos2 = target:getPosition()
      local distance = Lib.getPosDistance(pos1, pos2)
      if distance > tradeDemandDistance then
        isNormalRange = false
      end
      if initiator.map.id ~= target.map.id then
        isNormalRange = false
      end
    end
  end
  return isNormalRange
end

function TradingManager:openingTransaction(surePlayer, isNoMoreTrade)
  local tradingId = surePlayer:getTradingId()
  local tradingRequest = self.tradingRequestList[tradingId]
  if tradingRequest then
    local initiator = Game.GetPlayerByUserId(tradingRequest.initiatorId)
    local target = Game.GetPlayerByUserId(tradingRequest.targetId)
    if target and target:isValid() and target.platformUserId == surePlayer.platformUserId and initiator and initiator:isValid() then
      tradingRequest.content = {
        initiator = {},
        target = {}
      }
      self.tradingList[tradingId] = tradingRequest
      self.tradingRequestList[tradingId] = nil
      self:transactionFeedback("EVENT_TRANSACTION_OPENING", {
        trading = self.tradingList[tradingId]
      })
    else
      self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
        reason = Define.TransactionEvent.PlayerLeave,
        trading = self.tradingRequestList[tradingId]
      })
      self:clearTransactionState(self.tradingRequestList[tradingId])
    end
    if initiator and initiator:isValid() and isNoMoreTrade then
      initiator:setRefuseTargetTransaction(target)
    end
  else
    self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
      player = surePlayer,
      reason = Define.TransactionEvent.Nonentity
    })
    surePlayer:setTradingId()
  end
end

function TradingManager:transactionFeedback(event, content)
  if not event then
    return
  end
  Trigger.CheckTriggers(nil, event, content)
end

function TradingManager:occurContentChange(player, content)
  local tradingId = player:getTradingId()
  if not tradingId then
    self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
      player = player,
      reason = Define.TransactionEvent.ErrorTradingId
    })
    return
  end
  local trading = self.tradingList[tradingId]
  if not trading then
    self:clearPlayerTransactionState(player)
    self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
      player = player,
      reason = Define.TransactionEvent.Nonentity
    })
    return
  end
  local initiator = Game.GetPlayerByUserId(trading.initiatorId)
  local target = Game.GetPlayerByUserId(trading.targetId)
  if not (initiator and initiator:isValid() and not initiator.Logouting and target and target:isValid()) or target.Logouting then
    self:transactionFeedback("EVENT_TRANSACTION_CLOSE", {
      reason = Define.TransactionEvent.PlayerLeave,
      trading = self.tradingList[tradingId]
    })
    self:clearTransactionState(self.tradingList[tradingId])
    return
  end
  if player.platformUserId == initiator.platformUserId then
    if trading.content.target.targetLockTime and content.lock ~= trading.content.target.targetLockTime then
      trading.content.target.confirmTime = nil
      content.targetLockTime = nil
      trading.content.target.lock = nil
    end
    trading.content.initiator = content
    trading.content.target.targetLockTime = content.lock
  end
  if player.platformUserId == target.platformUserId then
    if trading.content.initiator.targetLockTime and content.lock ~= trading.content.initiator.targetLockTime then
      trading.content.initiator.confirmTime = nil
      content.targetLockTime = nil
      trading.content.initiator.lock = nil
    end
    trading.content.target = content
    trading.content.initiator.targetLockTime = content.lock
  end
  local initiatorContent = trading.content.initiator
  local targetContent = trading.content.target
  local reason = Define.TransactionEvent.Update
  if initiatorContent and targetContent and initiatorContent.lock and targetContent.lock and initiatorContent.confirmTime and targetContent.confirmTime then
    trading.isFinish = true
    reason = Define.TransactionEvent.Finish
  end
  if trading.isFinish then
    self:settlementTransactions(tradingId)
    if not self.tradingList[tradingId].isFinish then
      reason = Define.TransactionEvent.Failed
    end
  end
  self:transactionFeedback("EVENT_TRANSACTION_UPDATE", {
    reason = reason,
    trading = self.tradingList[tradingId]
  })
  if self.tradingList[tradingId].isFinish then
    self:clearTransactionState(self.tradingList[tradingId])
  end
end

function TradingManager:settlementTransactions(tradingId)
  local trading = self.tradingList[tradingId]
  if not trading then
    return
  end
  if trading.isFinish then
    local initiator = Game.GetPlayerByUserId(trading.initiatorId)
    local target = Game.GetPlayerByUserId(trading.targetId)
    local verifyThrough = true
    if not initiator:verifyPlayerBag(trading.content.target, trading.content.initiator) or not target:verifyPlayerBag(trading.content.initiator, trading.content.target) then
      verifyThrough = false
    end
    local targetPet = getPetData(trading.content.target.pet)
    local initiatorPet = getPetData(trading.content.initiator.pet)
    if verifyThrough then
      if initiator:consumeTransactionContent(trading.content.initiator) and target:consumeTransactionContent(trading.content.target) then
        target:gainTransactionContent(trading.content.initiator)
        initiator:gainTransactionContent(trading.content.target)
        print("-Finish--initiator-consume-", Lib.v2s(initiatorPet))
        print("-Finish--initiator-gain-", Lib.v2s(targetPet))
        print("-Finish--target-consume-", Lib.v2s(targetPet))
        print("-Finish--target-gain-", Lib.v2s(initiatorPet))
        initiator:reportEvent("tradeFinish", {
          tradingId = tradingId,
          targetUserId = target.platformUserId,
          tradingConsume = initiatorPet,
          tradingGain = targetPet
        })
        target:reportEvent("tradeFinish", {
          tradingId = tradingId,
          targetUserId = initiator.platformUserId,
          tradingConsume = targetPet,
          tradingGain = initiatorPet
        })
      end
    else
      trading.content.initiator.confirmTime = nil
      trading.content.target.confirmTime = nil
      print("-Fail--initiator-consume-", Lib.v2s(initiatorPet))
      print("-Fail--initiator-gain-", Lib.v2s(targetPet))
      print("-Fail--target-consume-", Lib.v2s(targetPet))
      print("-Fail--target-gain-", Lib.v2s(initiatorPet))
      initiator:reportEvent("tradeFail", {
        tradingId = tradingId,
        targetUserId = target.platformUserId,
        tradingConsume = initiatorPet,
        tradingGain = targetPet
      })
      target:reportEvent("tradeFail", {
        tradingId = tradingId,
        targetUserId = initiator.platformUserId,
        tradingConsume = targetPet,
        tradingGain = initiatorPet
      })
      trading.isFinish = false
    end
  else
    trading.content.initiator.confirmTime = nil
    trading.content.target.confirmTime = nil
    trading.isFinish = false
  end
end

function TradingManager:clearTransactionState(trading)
  if trading then
    local initiator = Game.GetPlayerByUserId(trading.initiatorId)
    local target = Game.GetPlayerByUserId(trading.targetId)
    self:clearPlayerTransactionState(initiator)
    self:clearPlayerTransactionState(target)
    self.tradingList[trading.tradingId] = nil
    self.tradingRequestList[trading.tradingId] = nil
  end
end

function TradingManager:clearPlayerTransactionState(player)
  if player and player:isValid() then
    player:setTradingId()
  end
end

function TradingManager:cancelTransaction(player)
  if not player or not player:isValid() then
    return
  end
  local tradingId = player:getTradingId()
  local trading = self.tradingList[tradingId]
  if not trading then
    return
  end
  trading.isCancel = true
  local content = {
    cancelPlayer = player,
    reason = Define.TransactionEvent.Cancel,
    trading = trading
  }
  self:transactionFeedback("EVENT_TRANSACTION_CANCEL", content)
  self:clearTransactionState(self.tradingList[tradingId])
end

function TradingManager:getTradingTargetId(tradingId, meUserId)
  local trading = self.tradingList[tradingId]
  if not trading then
    return
  end
  if trading.initiatorId ~= meUserId then
    return trading.initiatorId
  elseif trading.targetId ~= meUserId then
    return trading.targetId
  end
  return
end

return TradingManager
