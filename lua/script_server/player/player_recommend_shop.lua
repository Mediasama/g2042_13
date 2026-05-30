local RecommendTriggerType = Define.RecommendTriggerType
local GoldChangeState = Define.GoldChangeState

function Player:refreshRecommendCondData()
  local recommendCondData = self:getRecommendCondData() or {}
  for _, triggerType in pairs(Define.RecommendTriggerType) do
    recommendCondData[triggerType] = {}
  end
  for recommendType, shopName in pairs(Define.RecommendShopName) do
    local cfg = Shop.Cfg(shopName)
    local triggerRate = cfg.triggerRate
    local condData = recommendCondData[recommendType]
    if triggerRate then
      if condData == nil then
        condData = {}
        recommendCondData[recommendType] = condData
      end
      condData.canTrigger = triggerRate >= math.random(1, 100)
    else
      condData.canTrigger = true
    end
  end
  print("refreshRecommendCondData   ", Lib.v2s(recommendCondData))
  self:setRecommendCondData(recommendCondData)
end

function Player:initFirstRecommendTriggerStatus()
  local recommendCondData = self:getRecommendCondData() or {}
  for recommendType, _ in pairs(Define.RecommendShopName) do
    local condData = recommendCondData[recommendType]
    if condData == nil or condData and condData.canTrigger == nil then
      self:refreshRecommendCondData()
      print("initFirstRecommendTriggerStatus")
      break
    end
  end
end

function Player:recordGainGold(num)
  self:refreshRecordGoldData(RecommendTriggerType.GainGold, num)
end

function Player:recordConsumeGold(num)
  self:refreshRecordGoldData(RecommendTriggerType.ConsumeGold, num)
end

function Player:refreshRecordGoldData(triggerType, num)
  if num then
    local recommendCondData = self:getRecommendCondData() or {}
    local condData = recommendCondData[triggerType]
    if condData == nil then
      condData = {}
      recommendCondData[triggerType] = condData
    end
    local gainGold = condData.value or 0
    condData.value = gainGold + num
    self:setRecommendCondData(recommendCondData)
    if triggerType == RecommendTriggerType.GainGold then
      self:setRecordGoldChangeState(GoldChangeState.Gain)
    elseif triggerType == RecommendTriggerType.ConsumeGold then
      self:setRecordGoldChangeState(GoldChangeState.Consume)
    end
  end
end
