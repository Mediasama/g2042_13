local Player = _ENV.Player
local duration = World.cfg.tradingRequestWaitingTime or 15
local FragmentConfig = T(Config, "FragmentConfig")

function Player:tradingRequestFeedback(role)
  self:sendPacket({
    pid = "onTradingRequest",
    onTrading = self.onTrading,
    role = role
  })
end

function Player:setTradingId(tradingId)
  self.tradingId = tradingId
end

function Player:getTradingId()
  return self.tradingId
end

function Player:initiateTradeRequestFeedback(data)
  if data then
    local initiatorId = data.initiatorId
    local targetId = data.targetId
    local initiator = Game.GetPlayerByUserId(initiatorId)
    if initiatorId == self.platformUserId then
      self:sendPacket({
        pid = "OpenTradeInitiateTipUI",
        startTime = data.startTime,
        duration = duration,
        userId = targetId
      })
    elseif targetId == self.platformUserId then
      self:sendPacket({
        pid = "OpenTradeDialogTipUI",
        startTime = data.startTime,
        duration = duration,
        objID = initiator.objID
      })
    end
  else
    self:sendPacket({
      pid = "InitiateTradeFail"
    })
  end
end

function Player:manageTransactionFeedback(data)
  if not data then
    self:sendPacket({
      pid = "TransactionCancelled"
    })
  end
end

function Player:consentTradeRequest(isNoMoreTrade)
  print("------consentTradeRequest------", self.tradingId)
  if self.tradingId then
    TradingManager:openingTransaction(self, isNoMoreTrade)
  end
end

function Player:refuseTradeRequest(isNoMoreTrade)
  if self.tradingId then
    TradingManager:stopTradeRequest(self, isNoMoreTrade)
  end
end

function Player:cancelTransaction()
  if self.tradingId then
    TradingManager:cancelTransaction(self)
  end
end

function Player:transactionOperations(packet)
  if self.tradingId and packet.content then
    TradingManager:occurContentChange(self, packet.content)
  end
end

function Player:verifyPetBag(gain, give)
  local petData = self:getPetData()
  local gainPetCount = Lib.getTableSize(gain.pet or {})
  local petNum = Lib.getTableSize(petData or {})
  local petEggNum = self:getTimeBoxNum(Define.BoxType.PetEgg)
  local isValid = true
  local givePetCount = 0
  for _, pet in pairs(give.pet or {}) do
    givePetCount = givePetCount + 1
    for i, v in pairs(petData) do
      if v.id == pet.id then
        isValid = true
        break
      end
      if petNum == givePetCount and v.id ~= pet.id then
        isValid = false
      end
    end
  end
  if petEggNum + petNum + gainPetCount - givePetCount > World.cfg.maxPetNum then
    self:showTransactionTip("gui_max_pet_num")
    return false
  end
  return isValid
end

function Player:verifyPlayerBag(gain, give)
  if not self:verifyPetBag(gain, give) then
    print("----verifyPetBag-----")
    return false
  end
  if not self:verifyChip(give) then
    print("----verifyChip-----")
    return false
  end
  return true
end

function Player:verifyChip(give)
  for _, chip in pairs(give.chip) do
    if not self:checkConsumeFragment(self, chip.id, chip.tradingCount) then
      return false
    end
  end
  return true
end

function Player:consumeTransactionContent(give)
  for _, chip in pairs(give.chip or {}) do
    if not self:checkConsumeFragment(self, chip.id, chip.tradingCount) then
      return false
    end
  end
  local petData = self:getPetData()
  for i, pet in pairs(petData) do
    for i, v in pairs(give.pet or {}) do
      if v.id == self:getCurCarryPetId() then
        self:removePetFromWorld(true)
      end
      if v.id == pet.id then
        self:removePetDataById(pet.id)
        print("---removePet----", self.tradingId, self.platformUserId, pet.id, pet.cfgName, pet.level, pet.name)
        self:reportEvent("tradeRemovePet", {
          tradingId = self.tradingId,
          targetUserId = TradingManager:getTradingTargetId(self.tradingId, self.platformUserId),
          petId = pet.id,
          petCfgName = pet.cfgName,
          petLevel = pet.level,
          petName = pet.name
        })
      end
    end
  end
  for _, chip in pairs(give.chip or {}) do
    self:consumeFragment(self, chip.id, chip.tradingCount)
  end
  return true
end

function Player:gainTransactionContent(gain)
  for i, pet in pairs(gain.pet or {}) do
    self:tradeForPetDataToList(pet)
  end
  for _, chip in pairs(gain.chip) do
    chip.rewardParams.reward[1].count = chip.tradingCount
    self:reward(chip.rewardParams)
  end
end

function Player:showTransactionTip(textKey)
  local packet = {
    pid = "ShowTip",
    tipType = 2,
    textKey = textKey,
    keepTime = 40
  }
  self:sendPacket(packet)
end
