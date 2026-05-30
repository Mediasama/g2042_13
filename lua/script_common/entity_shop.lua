function Entity:checkPetNumOverflow()
  local petData = self:getPetData()
  
  local petNum = 0
  for i, v in pairs(petData) do
    petNum = petNum + 1
  end
  return petNum >= World.cfg.maxPetNum
end

function Entity:checkPacketAttachFreezeTimeOver(_, packet)
  local attachID = packet and packet.attachID
  local attach = attachID and World.CurWorld:getEntity(attachID)
  local freezeTime = attach and attach:getFreezeTime() or {}
  if freezeTime.endT and freezeTime.endT > os.time() then
    return false
  end
  return true
end

function Entity:canSpeedBoxTime(shopCfg, packet)
  local boxInfo = self:getTimeBoxInfo(packet.boxType)
  if not boxInfo[packet.boxIndex] then
    Lib.logError("can speed, box not found", packet.boxType, packet.boxIndex)
    return false
  end
  local perBoxLimit = shopCfg.perBoxLimit
  local speedUseCount = boxInfo[packet.boxIndex].speedUseCount
  if perBoxLimit and speedUseCount and perBoxLimit <= speedUseCount then
    return false
  end
  return true
end

function Entity:hasHandItem(shopCfg)
  local canHasItem = true
  local rewardParams = shopCfg.rewardParams
  local reward = rewardParams.reward[1]
  local handItemBuff = reward.subKey
  if self.handItems and self.handItems[1] and self.handItems[1] == handItemBuff then
    canHasItem = false
  end
  return canHasItem
end

function Entity:getMaxLevelAuth(key)
  local max = 1
  if not key then
    return max
  end
  for authkey, expire in pairs(self:getValue("authList") or {}) do
    if expire == -1 or expire > os.time() then
      local ret = string.find(authkey, key)
      if ret and 0 < ret then
        local level = tonumber(string.sub(authkey, string.len(authkey) - 2))
        if max < level then
          max = level
        end
      end
    end
  end
  return max
end

function Entity:checkCanPickPartyEggAnyMoreRewards(shopCfg, packet)
  local pickType = shopCfg.pickType
  if not pickType then
    return
  end
  local attachID = packet and packet.attachID
  local attach = attachID and World.CurWorld:getEntity(attachID)
  local attachOwner = attach and attach:owner()
  if not attachOwner or not attachOwner:isValid() then
    return
  end
  local playerPicks = attachOwner:getPartyEggRandomList("playerPicks")
  local curPicks = playerPicks and playerPicks[pickType] or {}
  local impactCfg = attachOwner:cfg().impactOfShopConsumption
  local dropItemCfg = impactCfg and impactCfg.cacheDropRandomItems
  local canPick = false
  local failMsg
  for _, v in pairs(dropItemCfg or {}) do
    if v.poolType == pickType then
      canPick = (curPicks[self.objID] or 0) < (v.pickLimitNum or 999)
      failMsg = {
        "gui_lang_cant_pick_anymore",
        v.pickLimitNum
      }
      break
    end
  end
  if failMsg and not canPick then
    self:showCenterTip({showTime = 40, msg = failMsg})
  end
  return canPick
end
