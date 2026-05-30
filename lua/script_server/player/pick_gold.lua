local StarposConfig = T(Config, "StarposConfig")

function Player:updateStarList()
  local goldIndex = self:getGoldIndex()
  local cfg = World.cfg.pickStarConfig.list[goldIndex]
  if not cfg then
    Lib.logInfo("pick gold cfg not find", goldIndex)
    self:syncStar()
    return
  end
  local starList = self:getStarList()
  local classList = {1, 2}
  for _, class in pairs(classList) do
    local leftList = {}
    local needMore = cfg["class" .. class]
    local classCfg = StarposConfig:getCfgByClass(class)
    for id, pos in pairs(classCfg) do
      if not starList[id] then
        table.insert(leftList, {
          weight = 1,
          id = id,
          num = #pos
        })
      end
    end
    if 0 < needMore then
      if 0 < #leftList and needMore <= #leftList then
        local ret = Lib.randomItemByWeight(needMore, leftList, true)
        self:addStarList(ret)
      else
        Lib.logError("need more bug left miss", cfg["class" .. class], needMore, #leftList)
      end
    end
  end
  self:syncStar()
  if self.generatorGoldTimer then
    self.generatorGoldTimer()
  end
  self:setGoldIndex(goldIndex + 1)
  local nextCfg = World.cfg.pickStarConfig.list[self:getGoldIndex()]
  if nextCfg and 0 < nextCfg.time then
    local nextTime = math.max(0, nextCfg.time - (os.time() - self:getDayLoginTime()))
    self.generatorGoldTimer = self:lightTimer("generator_gold_" .. goldIndex, nextTime * 20, function()
      self:updateStarList()
    end)
  end
end

function Player:pickStar(cfgId)
  if self:decStar(cfgId) then
    self:incrDayStar()
    self:addCurrency("star", 1, "pick_star")
  end
end

function Player:syncStar()
  self:sendPacket({
    pid = "ClientUpdateStars",
    stars = self:getStarList()
  })
end
