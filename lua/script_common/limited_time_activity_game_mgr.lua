local setting = require("common.setting")
local LimitedTimeActivityGameMgr = _ENV.LimitedTimeActivityGameMgr
local LimitedTimeGiftItemConfig = T(Config, "LimitedTimeGiftItemConfig")
local MustWinLotteryAwardConfig = T(Config, "MustWinLotteryAwardConfig")
local PetConfig = T(Config, "PetConfig")
local LimitTimeClientHelper = T(Lib, "LimitTimeClientHelper")
local LimitedTimeGiftSignalConfig = T(Config, "LimitedTimeGiftSignalConfig")
if World.isClient then
  function LimitedTimeActivityGameMgr:checkLimitCombinedShow()
    return LimitedTimeActivityGameMgr.combinationBtnShow
  end
  
  function LimitedTimeActivityGameMgr:checkLimitSignalShow()
    return LimitedTimeActivityGameMgr.signalBtnShow
  end
  
  function LimitedTimeActivityGameMgr:checkLimitActivityShow()
    return LimitedTimeActivityGameMgr.limitActivityBtnShow
  end
  
  function LimitedTimeActivityGameMgr:updateCombinedLimitBtnShow(value)
    LimitedTimeActivityGameMgr.combinationBtnShow = value
    Lib.emitEvent(Event.EVENT_MAIN_SYSTEM_BTN_SHOW)
  end
  
  local function checkSignalItemCanLimitCounts(data, signalLimitGiftData)
    if data.limitCounts < 0 then
      return true
    end
    if signalLimitGiftData[data.giftKey] then
      local boughtNum = 0
      if signalLimitGiftData[data.giftKey] == true then
        boughtNum = 1
      else
        boughtNum = signalLimitGiftData[data.giftKey] or 0
      end
      return boughtNum < data.limitCounts
    else
      return true
    end
  end
  
  function LimitedTimeActivityGameMgr:updateSignalLimitBtnShow(value)
    if value then
      LimitedTimeActivityGameMgr.signalBtnShow = true
      local params = LimitTimeClientHelper:getParamsByActiveType(Define.LIMITED_TIME_ACTIVITY_TYPE.SIGNAL_GIFT)
      local activityData = LimitedTimeGiftSignalConfig:getCfgByActivityId(params.id)
      local signalGiftData = Me:getSignalLimitGiftData()
      local isAllHave = true
      for _, val in pairs(activityData) do
        local canBuy = checkSignalItemCanLimitCounts(val, signalGiftData)
        if canBuy then
          if #val.giftContent == 1 then
            local itemCfg = LimitedTimeGiftItemConfig:getCfgById(val.giftContent[1])
            if itemCfg.awardType == 3 then
              local shopCfg = Shop.Cfg(itemCfg.itemName)
              if shopCfg then
                if shopCfg:preCheckCanBuy(nil, Me) then
                  isAllHave = false
                end
              else
                isAllHave = false
              end
            else
              isAllHave = false
            end
          else
            isAllHave = false
          end
        end
      end
      LimitedTimeActivityGameMgr.signalBtnShow = not isAllHave
    else
      LimitedTimeActivityGameMgr.signalBtnShow = value
    end
    Lib.emitEvent(Event.EVENT_MAIN_SYSTEM_BTN_SHOW)
  end
  
  function LimitedTimeActivityGameMgr:updateLimitedTimeActivityBtnShow()
    local needShowLimitTimeActivity = LimitedTimeActivityGameMgr:checkGroupActivityIsCanShow(Define.LIMITED_TIME_ACTIVITY_WND.COMMON_WND)
    LimitedTimeActivityGameMgr.limitActivityBtnShow = needShowLimitTimeActivity
    Lib.emitEvent(Event.EVENT_MAIN_SYSTEM_BTN_SHOW)
  end
  
  function LimitedTimeActivityGameMgr:updateLimitedTimeActivityBtnRedDot(value)
    LimitedTimeActivityGameMgr.limitedTimeActivityRed = value
    LimitedTimeActivityGameMgr:refreshLimitedTimeActivityBtnRedDot()
  end
  
  function LimitedTimeActivityGameMgr:refreshLimitedTimeActivityBtnRedDot()
    if LimitedTimeActivityGameMgr.limitedTimeActivityRed then
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeActivity, 1)
    else
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeActivity, 0)
    end
  end
  
  function LimitedTimeActivityGameMgr:updateCombinedLimitBtnRedDot(value)
    LimitedTimeActivityGameMgr.limitedTimeCombinedRed = value
    LimitedTimeActivityGameMgr:refreshLimitedTimeCombinedBtnRedDot()
  end
  
  function LimitedTimeActivityGameMgr:refreshLimitedTimeCombinedBtnRedDot()
    if LimitedTimeActivityGameMgr.limitedTimeCombinedRed then
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeCombined, 1)
    else
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeCombined, 0)
    end
  end
  
  function LimitedTimeActivityGameMgr:updateSignalLimitBtnRedDot(value)
    LimitedTimeActivityGameMgr.limitedTimeSignalRed = value
    LimitedTimeActivityGameMgr:refreshLimitedTimeSignalBtnRedDot()
  end
  
  function LimitedTimeActivityGameMgr:refreshLimitedTimeSignalBtnRedDot()
    if LimitedTimeActivityGameMgr.limitedTimeSignalRed then
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeSignal, 1)
    else
      Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.LimitTimeSignal, 0)
    end
  end
  
  function LimitedTimeActivityGameMgr:checkSignalItemCanBought(data, signalLimitGiftData)
    local canBuy = checkSignalItemCanLimitCounts(data, signalLimitGiftData)
    if #data.giftContent == 1 then
      local itemCfg = LimitedTimeGiftItemConfig:getCfgById(data.giftContent[1])
      if itemCfg.awardType == 3 then
        local shopCfg = Shop.Cfg(itemCfg.itemName)
        if not shopCfg then
          Lib.logError("no shop config", itemCfg)
          return canBuy
        end
        local canBuy2 = shopCfg:preCheckCanBuy(nil, Me)
        return canBuy and canBuy2
      else
        return canBuy
      end
    else
      return canBuy
    end
  end
  
  function LimitedTimeActivityGameMgr:clientClickBoughtBtn(activityType, params)
    if activityType == Define.LIMITED_TIME_ACTIVITY_TYPE.COMBINATION_GIFT then
      if UI:getWnd("limitTimeCombination"):getBuyingState() then
        return
      end
      UI:openWnd("commonDialog", "buy_confirm_tip", "gui.limit.time.buy.confirm", function(ret)
        if not ret then
          return
        end
        Lib.emitEvent(Event.EVENT_LIMITED_TIME_BUY_RESULT, true)
        Me:sendPacket({
          pid = "CSBuyLimitCombinationGift",
          activityId = params.activityId,
          id = params.id
        })
      end)
    elseif activityType == Define.LIMITED_TIME_ACTIVITY_TYPE.SIGNAL_GIFT then
      if UI:getWnd("limitTimeSignalWnd"):getBuyingState() then
        return
      end
      Lib.emitEvent(Event.EVENT_LIMITED_TIME_BUY_RESULT, true)
      Me:sendPacket({
        pid = "CSBuyLimitSignalGift",
        activityId = params.activityId,
        id = params.id
      })
    end
  end
  
  function LimitedTimeActivityGameMgr:showBuyFailTip()
    Interface.onRecharge(1)
  end
  
  function LimitedTimeActivityGameMgr:getItemInfo(item)
    local data = Lib.copy(item)
    if item.awardType == 1 then
      local cfg = Shop.Cfg(item.itemId, Me, {
        csv = "FurShopConfig"
      })
      if not cfg then
        Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
        return data
      end
      local showInfo = cfg:getShowInfo()
      if not (showInfo and showInfo.rewards) or not showInfo.rewards[1] then
        Lib.logError("UI open fail, showInfo error", Lib.v2s(showInfo))
        return data
      end
      data.itemIcon = showInfo.rewards[1].icon
      data.itemCount = item.itemCount
      data.itemName = item.name
      data.dec = item.dec
    elseif item.awardType == 2 then
      data.itemIcon = item.itemIcon
      data.itemCount = item.itemCount
      data.itemName = item.name
      data.dec = item.dec
      data.actorName = PetConfig:getActorAndSkin(item.itemId, 5)
      local pet = PetConfig:getCfgById(item.itemId)
      data.uiScale = 0.5
      if pet then
        local cfg = setting:fetch("entity", pet.cfgName)
        if cfg then
          data.uiOffset = cfg.uiActorOffset
        end
      end
    elseif item.awardType == 3 then
      local shopCfg = Shop.Cfg(item.itemName)
      if not shopCfg then
        Lib.logError("no shop config", item)
        return {}
      end
      local showInfo = shopCfg:getShowInfo()
      data.itemIcon = showInfo.shopDisplay.icon
      data.itemCount = item.itemCount
      data.itemName = showInfo.shopDisplay.name
      data.dec = item.dec
    elseif item.awardType == 4 or item.awardType == 5 then
      data.itemIcon = item.itemIcon
      data.itemCount = item.itemCount
      data.itemName = item.name
      data.dec = item.dec
    end
    if item.quality then
      data.quality = item.quality
    end
    return data
  end
else
  function LimitedTimeActivityGameMgr:checkIsCanBuy(player, item)
    if not item then
      return false
    end
    local giftNum = item.giftNum or 1
    if giftNum <= 0 then
      giftNum = 1
    end
    local petData = player:getPetData()
    local petNum = Lib.getTableSize(petData or {})
    local buyNum = 0
    local packet = {}
    packet.fromID = player.platformUserId
    for _, val in pairs(item.giftContent) do
      local goodInfo = LimitedTimeGiftItemConfig:getCfgById(val)
      local totalCount = goodInfo.itemCount * giftNum
      if goodInfo.awardType == 2 then
        buyNum = buyNum + totalCount
      elseif goodInfo.awardType == 3 then
        packet.name = goodInfo.itemName
        for i = 1, totalCount do
          local shopCfg = Shop.Cfg(packet.name, player, packet)
          if shopCfg.base == "pet_egg_base" then
            buyNum = buyNum + 1
          end
        end
      end
    end
    if petNum + buyNum > World.cfg.maxPetNum then
      player:showTransactionTip("gui_max_pet_num")
      return false
    end
    return true
  end
  
  local callRewardArray
  
  local function callReward(reward, rewardTb)
    if not reward.countRange then
      reward.countRange = {min = 1, max = 1}
    end
    local rand = math.random(reward.countRange.min, reward.countRange.max)
    local count = reward.count or rand
    local icon = reward.icon or false
    if reward.type ~= "List" and 0 < rand then
      local save = {
        data = reward,
        count = count,
        icon = icon
      }
      table.insert(rewardTb, save)
      return
    else
      for i = 1, count do
        callRewardArray(reward.array, rewardTb)
      end
    end
  end
  
  function callRewardArray(array, rewardTb)
    local weight = 0
    for i, v in ipairs(array) do
      if v.weight and 0 < v.weight then
        weight = weight + v.weight
      else
        callReward(v, rewardTb)
      end
    end
    if 0 < weight then
      local getReward = math.random(1, weight)
      for i, v in ipairs(array) do
        if v.weight and 0 < v.weight then
          getReward = getReward - v.weight
          if getReward <= 0 then
            callReward(v, rewardTb)
            break
          end
        end
      end
    end
  end
  
  function LimitedTimeActivityGameMgr:createPetEggPet(rewardParams, player)
    local rewardTb = {}
    callRewardArray(rewardParams.reward, rewardTb)
    if not next(rewardTb) then
      return false
    end
    local petId
    for _, v in pairs(rewardTb) do
      if v.data and v.data.event == "ADD_NEW_PET" then
        petId = v.data.subKey
        break
      end
    end
    return player:addNewPet(tonumber(petId))
  end
  
  local function onGetReward(player, item, giftNum)
    local packet = {}
    packet.fromID = player.platformUserId
    local pets = {}
    for _, val in pairs(item.giftContent) do
      local goodInfo = LimitedTimeGiftItemConfig:getCfgById(val)
      local totalCount = goodInfo.itemCount * giftNum
      if goodInfo.awardType == 1 then
        packet.name = goodInfo.itemId
        packet.csv = "FurShopConfig"
        for i = 1, totalCount do
          local cfg = Shop.Cfg(packet.name, player, packet)
          cfg:updateRandomReward(packet, player)
          cfg:rewardCallBack(packet, player)
        end
      elseif goodInfo.awardType == 2 then
        local level = 1
        if goodInfo.extraParams and goodInfo.extraParams ~= "" then
          level = tonumber(goodInfo.extraParams)
        end
        for i = 1, totalCount do
          local petId = player:addNewPet(tonumber(goodInfo.itemId), level)
          table.insert(pets, {petId = petId})
        end
      elseif goodInfo.awardType == 3 then
        packet.name = goodInfo.itemName
        for i = 1, totalCount do
          local shopCfg = Shop.Cfg(packet.name, player, packet)
          if shopCfg.base == "pet_egg_base" then
            shopCfg:updateRandomReward(packet, player)
            local petId = LimitedTimeActivityGameMgr:createPetEggPet(shopCfg.rewardParams, player)
            if petId then
              table.insert(pets, {petId = petId})
            end
          else
            shopCfg:updateRandomReward(packet, player)
            shopCfg:rewardCallBack(packet, player)
          end
        end
      elseif goodInfo.awardType == 4 then
        player:addCurrency("star", totalCount, "limitActivity")
      elseif goodInfo.awardType == 5 then
        player:addCurrency("gold", totalCount, "limitActivity")
      end
    end
    if not Lib.table_is_empty(pets) then
      player:sendPacket({
        pid = "BuyPetSuccess",
        pets = pets
      })
    end
  end
  
  function LimitedTimeActivityGameMgr:onBuySuccess(player, item)
    local giftNum = item.giftNum or 1
    if giftNum <= 0 then
      giftNum = 1
    end
    onGetReward(player, item, giftNum)
    self:reportLimitTimeBuySuccess(player.platformUserId, item)
    self:pushClientBoughtResult(player, item, true)
  end
  
  function LimitedTimeActivityGameMgr:onPlayerGetReward(player, item)
    if not player or not player:isValid() then
      return false
    end
    local giftNum = item.giftNum or 1
    local isCanBuy = self:checkIsCanBuy(player, item)
    if not isCanBuy then
      return false
    end
    onGetReward(player, item, giftNum)
    self:pushClientGrantResult(player, item)
    return true
  end
end
