local MonthlySignConfig = T(Config, "MonthlySignConfig")

function Player:initSignIn()
  self:refreshSignIn()
end

function Player:refreshSignIn()
  local signInfo = self:getSignInfo()
  if self:canSignIn(os.time(), signInfo.signTime) then
    self:setSignInState(true)
  end
end

function Player:canSignIn(currTime, historyTime)
  if historyTime == nil then
    return true
  end
  if Lib.isSameDay(currTime, historyTime) then
    return false
  else
    return true
  end
end

function Player:doSignIn(signInfo, year, month, index)
  local packet = {
    pid = "OnSignInSuccess",
    month = month,
    success = true
  }
  if not self:canSignIn(os.time(), signInfo.signTime) then
    packet.success = false
    self:sendPacket(packet)
    return
  end
  local signData = MonthlySignConfig:getCfgByMonthAndId(month, index)
  if signData then
    signInfo.index = index
    signInfo.month = month
    signInfo.year = year
    signInfo.signTime = os.time()
    self:setSignInfo(signInfo)
    self:setSignInState(false)
    local reward = signData.rewardParams.reward[1]
    if reward.type == "Shop" then
      local data = {
        name = reward.subKey
      }
      local cfg = Shop.Cfg(reward.subKey, self)
      cfg:updateRandomReward(data, self)
      self:reward(cfg.rewardParams)
      cfg:successNotice(data, self)
      packet.notShowRewardDialog = true
    else
      self:reward(signData.rewardParams)
    end
    self:sendPacket(packet)
  end
end

function Player:onSignIn()
  local currTime = os.time()
  local month = tonumber(Lib.getMonth(currTime))
  local year = tonumber(Lib.getYear(currTime))
  local signInfo = self:getSignInfo()
  if signInfo.signTime then
    local signIndex = signInfo.index or 0
    local signTotalCount = MonthlySignConfig:getCfgCountByMonth(month)
    if signIndex >= signTotalCount then
      self:doSignIn(signInfo, year, month, 1)
    else
      self:doSignIn(signInfo, year, month, signIndex + 1)
    end
  else
    self:doSignIn(signInfo, year, month, 1)
  end
end
