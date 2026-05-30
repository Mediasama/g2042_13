local OvenStatus = Define.OvenStatus

function Player:addPizzaFood(params)
  local preBuffCfg = params.preBuffCfg
  local addBuffCfg = params.addBuffCfg
  local canAdd = false
  if self.handItems and self.handItems[1] then
    local handItemBuff = self:getTypeBuff("fullName", self.handItems[1])
    if handItemBuff then
      if preBuffCfg then
        if handItemBuff.cfg.fullName == preBuffCfg then
          canAdd = true
        end
      else
        canAdd = true
      end
    else
      canAdd = false
    end
  end
  if canAdd then
    self:addBuff(addBuffCfg)
    local list = self:data("main").pizzaList
    if list == nil then
      list = {}
      self:data("main").pizzaList = list
    end
    list[addBuffCfg] = true
  else
    self:showOvenOperationTips(params.errorTips)
  end
end

function Player:ovenStart(ovenObjId, params)
  self:data("main").ovenPizzaData = nil
  local preBuffCfg = params.preBuffCfg
  local ovenStartBuff = params.ovenStartBuff
  local ovenFinishBuff = params.ovenFinishBuff
  local canUse = false
  if self.handItems and self.handItems[1] then
    local buff = self:getTypeBuff("fullName", self.handItems[1])
    if preBuffCfg then
      if buff.cfg.fullName == preBuffCfg then
        local buffName = table.remove(self.handItems, 1)
        local buff = self:getTypeBuff("fullName", buffName)
        self:removeBuff(buff)
        canUse = true
      end
    else
      canUse = true
    end
  end
  if canUse then
    self:setOvenStatus(OvenStatus.Working)
    self:sendPacket({
      pid = "OvenUse",
      objID = ovenObjId,
      buff = ovenStartBuff,
      isAdd = true
    })
    local pizzaList = Lib.copy(self:data("main").pizzaList or {})
    self:data("main").ovenTimer = World.Timer(params.ovenTime, function()
      if self and self:isValid() then
        if self:getOvenStatus() ~= OvenStatus.Working then
          return
        end
        self:setOvenStatus(OvenStatus.Finish)
        local PizzaConfig = T(Config, "PizzaConfig")
        local cfg = PizzaConfig:getAllCfgs()
        local getPizzaCfg
        local pizzaListLen = 0
        for _, _ in pairs(pizzaList) do
          pizzaListLen = pizzaListLen + 1
        end
        for _, v in pairs(cfg) do
          local matching = true
          local subBuffList = v.subBuffList or {}
          local listCount = #subBuffList
          if pizzaListLen == listCount then
            for _, subBuff in pairs(subBuffList) do
              if not pizzaList[subBuff] then
                matching = false
                break
              end
            end
          else
            matching = false
          end
          if matching then
            getPizzaCfg = v
            break
          end
        end
        if getPizzaCfg then
          self:data("main").ovenPizzaData = {
            buffName = getPizzaCfg.buffName,
            pizzaName = getPizzaCfg.pizzaName
          }
        else
          Lib.logDebug("not find pizza config", pizzaList)
        end
        self:sendPacket({
          pid = "OvenUse",
          objID = ovenObjId,
          buff = ovenFinishBuff,
          isAdd = true
        })
        self:data("main").pizzaList = {}
      end
    end)
  else
    self:showOvenOperationTips(params.errorTips)
  end
end

function Player:ovenWorking(params)
  self:showOvenOperationTips(params.usingTips)
end

function Player:getOvenFood(ovenObjId, params)
  self:setOvenStatus(OvenStatus.Free)
  local ovenFinishBuff = params.ovenFinishBuff
  local ovenPizzaData = self:data("main").ovenPizzaData
  if ovenPizzaData then
    self:addHandItemToQueue(ovenPizzaData.buffName)
    if ovenPizzaData.pizzaName ~= "" then
      self:showOvenOperationTips("gui_get_pizza_formula", ovenPizzaData.pizzaName)
    end
  end
  self:setEatOvenPizzaStatus(true)
  self:data("main").ovenPizzaData = nil
  if ovenFinishBuff then
    self:sendPacket({
      pid = "OvenUse",
      objID = ovenObjId,
      buff = ovenFinishBuff,
      isAdd = false
    })
  end
end

function Player:eatPizza(context)
  if self:getEatOvenPizzaStatus() then
    self:useHandItems(context)
    self:setEatOvenPizzaStatus(false)
  end
end

function Player:showOvenOperationTips(textKey, pizzaName)
  local packet = {
    pid = "ShowOvenCentreTip",
    textKey = textKey,
    time = 2,
    pizzaName = pizzaName
  }
  self:sendPacket(packet)
end

function Player:clearOvenData()
  local ovenTimer = self:data("main").ovenTimer
  if ovenTimer then
    ovenTimer()
    self:data("main").ovenTimer = nil
  end
  self:data("main").ovenPizzaData = nil
  self:data("main").pizzaList = {}
  self:setOvenStatus(Define.OvenStatus.Free)
end
