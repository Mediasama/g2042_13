local RecommendTriggerType = Define.RecommendTriggerType
local RecommendType = Define.RecommendType
local GoldChangeState = Define.GoldChangeState
local RecommendShopName = Define.RecommendShopName
local shopQueue = {}

function Player:tryShowRecommendShopByGoldChange(val)
  if val == GoldChangeState.Gain then
    self:showRecommendShop(RecommendType.GoldPrivilege, RecommendTriggerType.GainGold)
  elseif val == GoldChangeState.Consume then
    self:showRecommendShop(RecommendType.GoldPrivilege, RecommendTriggerType.ConsumeGold)
  end
end

function Player:tryShowRecommendShopByGetPet()
  Me:lightTimer("showRecommendShop", 10, function()
    self:showRecommendShop(RecommendType.Pet, RecommendTriggerType.GetPet)
  end)
end

function Player:getShopNameAndShopCfg(recommendType)
  local shopName = RecommendShopName[recommendType]
  local shopCfg
  if recommendType == RecommendType.Pet then
    local baseConfig = Shop.Cfg(shopName)
    if baseConfig then
      local num = Me.platformUserId % 100
      print("checkPetShop  % userId", num)
      for _, name in pairs(baseConfig.recommendPetShopNames or {}) do
        local cfg = Shop.Cfg(name)
        if cfg then
          for _, id in pairs(cfg.triggerUserIds) do
            if num == id then
              shopName = name
              shopCfg = cfg
              break
            end
          end
        end
      end
    end
  else
    shopCfg = Shop.Cfg(shopName)
  end
  return shopName, shopCfg
end

function Player:showRecommendShop(recommendType, triggerType, params)
  if recommendType == nil or triggerType == nil then
    return
  end
  local shopName, cfg = self:getShopNameAndShopCfg(recommendType)
  local recommendCondData = self:getRecommendCondData() or {}
  print("showRecommendShop", recommendType, triggerType, Lib.v2s(recommendCondData))
  if cfg then
    if self:isHaveItemByShopName(cfg.triggerLimitShopName) or self:isLimitCount(cfg, recommendCondData, triggerType) or recommendCondData[recommendType] and recommendCondData[recommendType].canTrigger == false then
      return
    end
    if self:checkCanShow(cfg, recommendType, recommendCondData, triggerType, params) then
      if UI:isOpen("recommendShop") or UI:isOpen("dailyGoldCoinTurntable") then
        self:cacheTriggerShop(shopName)
      else
        UI:openWnd("recommendShop", shopName)
        print("recommendShop", recommendType, triggerType)
      end
      self:refreshTriggerCount(recommendCondData, triggerType, cfg, shopName)
      return true
    else
      print("\232\167\166\229\143\145\231\164\188\229\140\133 \228\184\141\231\172\166\229\144\136\232\167\166\229\143\145\230\157\161\228\187\182  ", recommendType, triggerType)
    end
  else
    print("setting \230\178\161\230\156\137\231\164\188\229\140\133\233\133\141\231\189\174 recommendType :", recommendType)
  end
  return false
end

function Player:cacheTriggerShop(shopName)
  table.insert(shopQueue, shopName)
  print("cacheTriggerShop", shopName)
end

function Player:showCacheTriggerShop()
  if 0 < #shopQueue then
    local shopName = table.remove(shopQueue, 1)
    print("showCacheTriggerShop", shopName)
    UI:openWnd("recommendShop", shopName)
  end
end

function Player:checkCanShow(cfg, type, recommendCondData, triggerType, params)
  if type == RecommendType.Hatch then
    return self:checkHatchShop(triggerType, params, cfg)
  elseif type == RecommendType.GoldPrivilege then
    if not self:getIsFinishGuide() then
      return false
    end
    return self:checkVipShop(recommendCondData, triggerType, cfg)
  elseif type == RecommendType.Pet then
    return self:checkPetShop(cfg)
  end
end

function Player:checkHatchShop(triggerType, params, cfg)
  if triggerType == RecommendTriggerType.AccHatch then
    return self:isHaveItemByShopName(cfg.triggerPetHatch)
  elseif triggerType == RecommendTriggerType.BuyEgg then
    if params and params.shopName and params.shopName == cfg.buyEggTrigger and self:isHaveItemByShopName(cfg.triggerPetHatch) then
      return true
    end
  elseif triggerType == RecommendTriggerType.BuyPetHatch and params and params.shopName and params.shopName == cfg.triggerPetHatch then
    return true
  end
end

function Player:checkVipShop(recommendCondData, triggerType, cfg)
  if triggerType == RecommendTriggerType.ConsumeGold then
    if cfg.consumeGold then
      local condData = recommendCondData[triggerType]
      if condData then
        local consumeCount = condData.value or 0
        if consumeCount >= cfg.consumeGold then
          return true
        end
      end
    end
  elseif triggerType == RecommendTriggerType.GainGold then
    if cfg.gainGold then
      local condData = recommendCondData[triggerType]
      if condData then
        local gainCount = condData.value or 0
        if gainCount >= cfg.gainGold then
          return true
        end
      end
    end
  elseif triggerType == RecommendTriggerType.FirstTurntable then
    return true
  elseif triggerType == RecommendTriggerType.TurntableBigReward then
    return true
  end
end

function Player:checkPetShop(cfg)
  local canTrigger = true
  local petData = Me:getPetData()
  if canTrigger then
    local havePetNum = 0
    for _, _ in pairs(petData) do
      havePetNum = havePetNum + 1
    end
    if havePetNum <= cfg.havePetNum then
      print("checkPetShop cond havePetNum failed")
      canTrigger = false
    end
  end
  if canTrigger then
    local haveLimitPetNum = 0
    for _, id in pairs(cfg.NoPetIds) do
      for _, pet in pairs(petData) do
        if pet.cfgId == id then
          haveLimitPetNum = haveLimitPetNum + 1
          break
        end
      end
    end
    if haveLimitPetNum == #cfg.NoPetIds then
      print("checkPetShop cond haveLimitPetNum failed")
      canTrigger = false
    end
  end
  return canTrigger
end

function Player:isHaveItemByShopName(shopName)
  local isHave = Me:checkAuth(shopName)
  return isHave
end

function Player:refreshTriggerCount(recommendCondData, triggerType, cfg, shopName)
  local condData = recommendCondData[triggerType]
  if condData == nil then
    condData = {}
    recommendCondData[triggerType] = condData
  end
  local count = condData.triggerCount or 0
  condData.triggerCount = count + 1
  if triggerType == RecommendTriggerType.GainGold or triggerType == RecommendTriggerType.ConsumeGold then
    condData.value = 0
  end
  local showTimeData = Me:getRecommendShowTime() or {}
  local showTime = cfg.showTime or 0
  if 0 < showTime then
    showTimeData[shopName] = os.time() + showTime
  end
  Me:setRecommendShowTime(showTimeData)
  Me:setRecommendCondData(recommendCondData)
  Me:reportEvent(Define.newDesignEventKey.AdvertOpen, {advert_trigger = shopName})
end

function Player:isLimitCount(cfg, recommendCondData, triggerType)
  local limitCount = cfg.triggerCount[triggerType]
  if limitCount == nil or limitCount == 0 then
    return true
  end
  local condData = recommendCondData[triggerType] or {}
  if condData then
    local count = condData.triggerCount or 0
    limitCount = cfg.triggerCount[triggerType]
    if limitCount then
      return count >= limitCount
    end
  end
  return false
end

function Player:refreshRecommendEntrance(shopName)
  local showTimeData = Me:getRecommendShowTime() or {}
  showTimeData[shopName] = nil
  Me:setRecommendShowTime(showTimeData)
end
