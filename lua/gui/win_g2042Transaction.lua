local WinG2042Transaction = M
local PetConfig = T(Config, "PetConfig")
local FragmentConfig = T(Config, "FragmentConfig")
local SyntheticFur = T(Config, "SyntheticFur")
local petRarityIcon = {
  [Define.PetQuality.no] = "set:g2042_transaction.json image:img_0_rarity_no",
  [Define.PetQuality.white] = "set:g2042_transaction.json image:img_0_rarity_white",
  [Define.PetQuality.green] = "set:g2042_transaction.json image:img_0_rarity_green",
  [Define.PetQuality.blue] = "set:g2042_transaction.json image:img_0_rarity_blue",
  [Define.PetQuality.purple] = "set:g2042_transaction.json image:img_0_rarity_purple",
  [Define.PetQuality.orange] = "set:g2042_transaction.json image:img_0_rarity_orange"
}
local showBagType = {pet = 1, chip = 2}
local rarityBtnIcon = {
  pet_on = "set:g2042_transaction.json image:chb_0_pet_on",
  pet_normal = "set:g2042_transaction.json image:chb_0_pet_normal",
  chip_on = "set:g2042_transaction.json image:chb_0_puzzle_on",
  chip_normal = "set:g2042_transaction.json image:chb_0_puzzle_normal"
}
local filtrateWndHeightMin = 50
local filtrateWndHeightMax = 294
local transactionItemWidth = 95
local transactionItemHeight = 95
local bagItemWidth = 105
local bagItemHeight = 105
local MAX_SELECT_COUNT = 6

function WinG2042Transaction:init()
  WinBase.init(self, "G2042Transaction.json")
  self:initData()
  self:initUI()
  self:initEvent()
  self:initList()
  self:root():addMoneyWidget()
end

function WinG2042Transaction:initData()
  self.meItems = {}
  self.targetItems = {}
  self.filtrateQuality = Define.PetQuality.no
  self.petData = Me:getPetData()
  self.chipData = self:getChipData()
  self.showType = showBagType.pet
end

function WinG2042Transaction:initUI()
  self.lytMask = self:child("G2042Transaction-mask")
  self.imgBg = self:child("G2042Transaction-bg")
  self.imgLeftBg = self:child("G2042Transaction-left-bg")
  self:child("G2042Transaction-left-title"):SetText(Lang:toText("ui_transaction"))
  self.imgMe = self:child("G2042Transaction-me")
  self:child("G2042Transaction-me-title"):SetText(Lang:toText("ui_me"))
  self.imgMeCurrencyIcon = self:child("G2042Transaction-me-currency-icon")
  self.imgMeCurrencyContent = self:child("G2042Transaction-me-currency-content")
  self.imgMeCurrencyOperation = self:child("G2042Transaction-me-currency-operation")
  self.edMeCurrencyNum = self:child("G2042Transaction-me-currency-num")
  self.edMeCurrencyNum:SetTextHorzAlign(1)
  self.edMeCurrencyNum:SetTextVertAlign(1)
  self.edMeCurrencyNum:getEditBoxImpl():setInputMode(2)
  self.lytMeItemList = self:child("G2042Transaction-me-item-list")
  self.imgMeLock = self:child("G2042Transaction-me-lock")
  self.imgMeLockIcon = self:child("G2042Transaction-me-lock-icon")
  self.imgTarget = self:child("G2042Transaction-target")
  self.txtTargetTitle = self:child("G2042Transaction-target-title")
  self.imgTargetCurrencyIcon = self:child("G2042Transaction-target-currency-icon")
  self.imgTargetCurrencyContent = self:child("G2042Transaction-target-currency-content")
  self.txtTargetCurrencyNum = self:child("G2042Transaction-target-currency-num")
  self.lytTargetItemList = self:child("G2042Transaction-target-item-list")
  self.imgTargetLock = self:child("G2042Transaction-target-lock")
  self.imgTargetLockIcon = self:child("G2042Transaction-target-lock-icon")
  self.btnTransactionBtn = self:child("G2042Transaction-transaction-btn")
  self.btnTransactionBtn:SetText(Lang:toText("gui_transaction"))
  self.btnCancelBtn = self:child("G2042Transaction-cancel-btn")
  self.btnCancelBtn:SetText(Lang:toText("gui_transaction_cancel"))
  self.btnLockBtn = self:child("G2042Transaction-lock-btn")
  self.btnLockBtn:SetText(Lang:toText("ui_lock"))
  self.lytRight = self:child("G2042Transaction-right")
  self:child("G2042Transaction-right-title"):SetText(Lang:toText("ui_bag"))
  self.lytRightList = self:child("G2042Transaction-right-list")
  self.lytRightTab = self:child("G2042Transaction-right-tab")
  self.imgRightTabBg = self:child("G2042Transaction-right-tab-bg")
  self.btnRightBtnPet = self:child("G2042Transaction-right-btn-pet")
  self.btnRightBtnChip = self:child("G2042Transaction-right-btn-chip")
  self.imgRightFiltrate = self:child("G2042Transaction-right-filtrate")
  self.imgRarityIcon = self:child("G2042Transaction-rarity-icon")
  self.btnRaritySwitch = self:child("G2042Transaction-rarity-switch")
  self.btnClose = self:child("G2042Transaction-close")
  self.lytTransactionBtnMask = self:child("G2042Transaction-transaction-btn-mask")
end

function WinG2042Transaction:initEvent()
  self:subscribe(self.btnTransactionBtn, UIEvent.EventButtonClick, function()
    self.confirmTime = os.time()
    self:contentChange()
  end)
  self:subscribe(self.lytTransactionBtnMask, UIEvent.EventWindowClick, function()
    Me:showCentreTip({
      tip = "gui_transaction_lock_tip",
      duration = 2
    })
  end)
  self:subscribe(self.btnCancelBtn, UIEvent.EventButtonClick, function()
    self.isLock = nil
    self.confirmTime = nil
    self:contentChange()
  end)
  self:subscribe(self.btnLockBtn, UIEvent.EventButtonClick, function()
    self.isLock = os.time()
    self:contentChange()
  end)
  self:subscribe(self.btnRightBtnPet, UIEvent.EventButtonClick, function()
    self.showType = showBagType.pet
    self.imgRightFiltrate:SetVisible(true)
    self:showBagInfo()
  end)
  self:subscribe(self.btnRightBtnChip, UIEvent.EventButtonClick, function()
    self.showType = showBagType.chip
    self.imgRightFiltrate:SetVisible(false)
    self:showBagInfo()
  end)
  self:subscribe(self.btnRaritySwitch, UIEvent.EventButtonClick, function()
    self.isOpenFiltrate = not self.isOpenFiltrate
    self:updateFiltrateWnd()
  end)
  self:subscribe(self.btnClose, UIEvent.EventButtonClick, function()
    self:onHide()
  end)
  self:subscribe(self.edMeCurrencyNum, UIEvent.EventEditTextInput, function()
    self:verifyInputMoney()
    self:contentChange()
  end)
end

function WinG2042Transaction:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TRANSACTION_CHANGE_COUNT, function(type, itemData)
    self:refreshTradingCount(type, itemData)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TRANSACTION_LONG_TOUCH_END, function()
    self:contentChange()
  end)
end

function WinG2042Transaction:initList()
  self.filtrateGrid = UIMgr:new_widget("grid_view")
  self.filtrateGrid:SetVisible(false)
  self.imgRightFiltrate:AddChildWindow(self.filtrateGrid)
  self.filtrateGrid:SetAutoColumnCount(false)
  self.filtrateGrid:SetMoveAble(false)
  self.filtrateGrid:SetArea({0, 0}, {0, 6}, {1, 0}, {1, -6})
  self.filtrateGrid:InitConfig(0, 12, 1)
  self:initFiltrateList()
  self.meItemGrid = UIMgr:new_widget("grid_view")
  self.lytMeItemList:AddChildWindow(self.meItemGrid)
  self.meItemGrid:SetMoveAble(false)
  self.meItemGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.meItemGrid:InitConfig(0, 0, 2)
  self:initTransactionItemList(self.meItemGrid, self.meItems)
  self.targetItemGrid = UIMgr:new_widget("grid_view")
  self.lytTargetItemList:AddChildWindow(self.targetItemGrid)
  self.targetItemGrid:SetMoveAble(false)
  self.targetItemGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.targetItemGrid:InitConfig(0, 0, 2)
  self:initTransactionItemList(self.targetItemGrid, self.targetItems, true)
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.rightItemsGrid = UIMgr:new_widget("grid_view", self.lytRightList)
  self.rightItemsGrid:InitConfig(0, 0, 4)
  self.rightItemsAdapter = UIMgr:new_adapter("transactionBagItem", bagItemWidth * ratio, bagItemHeight * ratio)
  self.rightItemsGrid:invoke("setAdapter", self.rightItemsAdapter)
end

function WinG2042Transaction:showBagInfo()
  if self.showType == showBagType.pet then
    self:updatePetItems()
    self.btnRightBtnPet:SetNormalImage(rarityBtnIcon.pet_on)
    self.btnRightBtnPet:SetPushedImage(rarityBtnIcon.pet_on)
    self.btnRightBtnChip:SetNormalImage(rarityBtnIcon.chip_normal)
    self.btnRightBtnChip:SetPushedImage(rarityBtnIcon.chip_normal)
  elseif self.showType == showBagType.chip then
    self:updateChipItems()
    self.btnRightBtnPet:SetNormalImage(rarityBtnIcon.pet_normal)
    self.btnRightBtnPet:SetPushedImage(rarityBtnIcon.pet_normal)
    self.btnRightBtnChip:SetNormalImage(rarityBtnIcon.chip_on)
    self.btnRightBtnChip:SetPushedImage(rarityBtnIcon.chip_on)
  end
end

function WinG2042Transaction:performFiltrate()
  local data = {}
  if self.filtrateQuality == Define.PetQuality.no then
    data = self.petData or {}
  else
    for i, pet in pairs(self.petData or {}) do
      if pet.quality == self.filtrateQuality then
        table.insert(data, pet)
      end
    end
  end
  return data
end

function WinG2042Transaction:verifyInputMoney()
  local gold = self.edMeCurrencyNum:GetPropertyString("Text", "")
  local InputGold = tonumber(gold) or 0
  InputGold = math.abs(InputGold)
  if InputGold ~= gold then
    self.edMeCurrencyNum:SetProperty("Text", InputGold)
  end
  local goldCount = Coin:countByCoinName(Me, "gold")
  if InputGold > goldCount then
    self.edMeCurrencyNum:SetProperty("Text", goldCount)
  end
end

function WinG2042Transaction:buildChipInfoData(id, count)
  local chipConfig = FragmentConfig:getCfgById(id)
  if chipConfig then
    local data = {
      id = id,
      count = count,
      furId = chipConfig.furId,
      number = chipConfig.number,
      rewardParams = chipConfig.rewardParams,
      tradingCount = 0,
      icon = SyntheticFur:getFurIconById(chipConfig.furId),
      dataType = "chip"
    }
    return data
  end
end

function WinG2042Transaction:getChipData()
  local fragmentData = Me:getFragmentData()
  local chipData = {}
  for id, count in pairs(fragmentData) do
    local data = self:buildChipInfoData(id, count)
    if data then
      chipData[id] = data
    end
  end
  return chipData
end

function WinG2042Transaction:updateChipItems()
  local fragmentData = Me:getFragmentData()
  for id, count in pairs(fragmentData) do
    if self.chipData[id] then
      self.chipData[id].count = count
    else
      self.chipData[id] = self:buildChipInfoData(id, count)
    end
  end
  local data = {}
  for _, chip in pairs(self.chipData) do
    if chip.count > 0 then
      function chip.fun(id, type)
        if self.lock or self.isWaiting then
          return
        end
        self:tradingChipOperation(id, type)
      end
      
      table.insert(data, chip)
    end
  end
  table.sort(data, function(a, b)
    if a.furId == b.furId then
      return a.number < b.number
    else
      return a.furId < b.furId
    end
  end)
  self.rightItemsAdapter:setData(data)
end

function WinG2042Transaction:updatePetItems()
  local data = {}
  local sortPetData = {}
  local petData = self:performFiltrate()
  for _, v in pairs(petData) do
    table.insert(sortPetData, v)
  end
  table.sort(sortPetData, function(a, b)
    local aSort = PetConfig:getCfgById(a.cfgId).petSort
    local bSort = PetConfig:getCfgById(b.cfgId).petSort
    if a.quality ~= b.quality then
      return a.quality > b.quality
    elseif aSort == bSort then
      if a.level == b.level then
        return a.birthday < b.birthday
      else
        return a.level > b.level
      end
    else
      return aSort > bSort
    end
  end)
  for i, v in ipairs(sortPetData) do
    function v.fun(id)
      if self.lock or self.isWaiting then
        return
      end
      self:tradingPetOperation(id)
    end
    
    v.dataType = "pet"
    data[i] = v
  end
  self.rightItemsAdapter:setData(data)
end

function WinG2042Transaction:getSelectCount()
  local count = 0
  for _, pet in pairs(self.petData or {}) do
    if pet.isSelect then
      count = count + 1
    end
  end
  for _, chip in pairs(self.chipData or {}) do
    if chip.isSelect then
      count = count + 1
    end
  end
  return count
end

function WinG2042Transaction:isFullSelectCount()
  local currSelectCount = self:getSelectCount()
  local isFull = currSelectCount >= MAX_SELECT_COUNT
  if isFull then
    Me:showCentreTip({
      tip = "gui_trading_max_tips",
      duration = 2
    })
  end
  return isFull
end

function WinG2042Transaction:tradingPetOperation(id)
  for _, dataInfo in pairs(self.petData) do
    if dataInfo.id == id then
      local isSelect = not dataInfo.isSelect
      if isSelect and self:isFullSelectCount() then
        return
      end
      dataInfo.isSelect = isSelect
      for i, v in pairs(self.meItems or {}) do
        local data = v:invoke("getData")
        if isSelect and not data then
          dataInfo.shopId = i
          v:invoke("updateInfo", dataInfo)
          self:contentChange()
          break
        elseif not isSelect and data and data.id == id then
          dataInfo.shopId = nil
          v:invoke("updateInfo")
          self:contentChange()
          break
        end
      end
    end
  end
  if self.showType == showBagType.pet then
    self:updatePetItems()
  end
end

function WinG2042Transaction:tradingChipOperation(id, type)
  if type == "bag" then
    for _, dataInfo in pairs(self.chipData) do
      if dataInfo.id == id then
        if not dataInfo.isSelect then
          if self:isFullSelectCount() then
            return
          end
          for i, v in pairs(self.meItems or {}) do
            local data = v:invoke("getData")
            if not data then
              dataInfo.shopId = i
              dataInfo.isSelect = true
              dataInfo.tradingCount = 1
              break
            end
          end
          if dataInfo.shopId == nil then
          end
          break
        end
        dataInfo.tradingCount = math.min(dataInfo.count, dataInfo.tradingCount + 1)
        do
          local item = self.meItems[dataInfo.shopId]
          if item and item:invoke("getData") then
            item:invoke("updateInfo", dataInfo)
          end
        end
        break
      end
    end
  elseif type == "shop" then
    for _, dataInfo in pairs(self.chipData) do
      if dataInfo.id == id and dataInfo.isSelect then
        dataInfo.tradingCount = math.max(0, dataInfo.tradingCount - 1)
        local item = self.meItems[dataInfo.shopId]
        if item then
          if dataInfo.tradingCount > 0 then
            if item and item:invoke("getData") then
              item:invoke("updateInfo", dataInfo)
            end
            break
          end
          dataInfo.shopId = nil
          dataInfo.tradingCount = 0
          item:invoke("updateInfo")
        end
        break
      end
    end
  end
  self:contentChange()
  if self.showType == showBagType.chip then
    self:updateChipItems()
  end
end

function WinG2042Transaction:refreshTradingCount(type, itemData)
  if itemData.dataType == "chip" then
    if type == "bag" then
      if not itemData.isSelect then
        self:tradingChipOperation(itemData.id, type)
      else
        local shopId = itemData.shopId
        if shopId == nil then
          return
        end
        local item = self.meItems[shopId]
        if item and item:invoke("getData") then
          item:invoke("updateInfo", itemData)
        end
      end
    elseif type == "shop" then
      if self.showType == showBagType.chip then
        self:updateChipItems()
      end
      if itemData.tradingCount == 0 and itemData.isSelect then
        self:tradingChipOperation(itemData.id, type)
      end
    end
  end
end

function WinG2042Transaction:initTransactionItemList(gridView, items, isTargetItem)
  for i = 1, 6 do
    local item = UIMgr:new_widget("transactionBagItem")
    item:SetWidth({0, transactionItemWidth})
    item:SetHeight({0, transactionItemHeight})
    gridView:AddItem(item)
    item:invoke("initItemType", "shop")
    item:invoke("setTargetItemIdentification", isTargetItem)
    items[i] = item
  end
end

function WinG2042Transaction:updateTransactionItems(items, data)
  if not data or type(data) ~= "table" then
    data = {}
  end
  for i, item in pairs(items or {}) do
    item:invoke("updateInfo", data[i])
  end
end

function WinG2042Transaction:initTargetItemList()
end

function WinG2042Transaction:initFiltrateList()
  for i, img in pairs(petRarityIcon or {}) do
    local cell = UIMgr:new_widget("rarityFiltrateCell")
    local fun
    
    function fun(rarity)
      self:checkedPetRarity(rarity)
    end
    
    local data = {
      img = img,
      rarity = i,
      callback = fun
    }
    cell:invoke("updateInfo", data)
    self.filtrateGrid:AddItem(cell)
  end
end

function WinG2042Transaction:checkedPetRarity(rarity)
  self.filtrateQuality = rarity
  self.imgRarityIcon:SetImage(petRarityIcon[rarity])
  self.isOpenFiltrate = false
  self:updateFiltrateWnd()
  self:showBagInfo()
end

function WinG2042Transaction:updateFiltrateWnd()
  local height = self.isOpenFiltrate and filtrateWndHeightMax or filtrateWndHeightMin
  self.imgRightFiltrate:SetHeight({0, height})
  self.filtrateGrid:SetVisible(self.isOpenFiltrate)
  local btnIcon = self.isOpenFiltrate and "set:g2042_transaction.json image:btn_0_arrow_up" or "set:g2042_transaction.json image:btn_0_arrow_down"
  self.btnRaritySwitch:SetNormalImage(btnIcon)
  self.btnRaritySwitch:SetPushedImage(btnIcon)
  self.imgRarityIcon:SetVisible(not self.isOpenFiltrate)
end

function WinG2042Transaction:initView(trading)
  self.imgRightFiltrate:SetVisible(true)
  self.isOpenFiltrate = false
  self.target = nil
  self.objectContent = {}
  self.meContent = {}
  self.isWaiting = false
  self.petData = Me:getPetData()
  self.chipData = self:getChipData()
  self:updateFiltrateWnd()
  if not trading then
    self:onHide()
  end
  local userId = trading.initiatorId
  local role = "initiator"
  local meRole = "target"
  if trading.initiatorId == Me.platformUserId then
    userId = trading.targetId
    role = "target"
    meRole = "initiator"
  end
  if trading.content and trading.content[meRole] then
    self.meContent = trading.content[meRole]
  end
  local playerInfo = Game.GetPlayerByUserId(userId)
  local target
  if playerInfo then
    target = World.CurWorld:getEntity(playerInfo.objID)
  end
  if target and target:isValid() then
    self.target = target
    self.txtTargetTitle:SetText(target.name)
    if trading.content and trading.content[role] then
      self.objectContent = trading.content[role]
    end
  else
    self:onHide()
  end
  self.showType = showBagType.pet
  self:checkedPetRarity(Define.PetQuality.no)
  self.imgMeLock:SetVisible(false)
  self.imgTargetLock:SetVisible(false)
  self.edMeCurrencyNum:SetProperty("Text", 0)
  self:setNodeInteraction(self.btnTransactionBtn, false)
  self.lytTransactionBtnMask:SetVisible(true)
  self:showLockBtn(true)
  self.isLock = nil
  self.confirmTime = nil
  self.targetLockTime = self.objectContent.lock
  self.imgTargetLock:SetVisible(self.targetLockTime)
  self:SyncInterfaceDisplay(self.meContent, self.objectContent)
end

function WinG2042Transaction:emptyListInfo()
  for i = 1, 6 do
    if self.meItems[i] then
      self.meItems[i]:invoke("updateInfo")
    end
    if self.targetItems[i] then
      self.targetItems[i]:invoke("updateInfo")
    end
  end
end

function WinG2042Transaction:SyncInterfaceDisplay(meContent, targetContent)
  self.isWaiting = false
  self:emptyListInfo()
  if meContent and next(meContent) then
    for _, pet in pairs(self.petData or {}) do
      pet.isSelect = false
      pet.shopId = nil
      for i, v in pairs(meContent.pet or {}) do
        if pet.id == v.id then
          pet.isSelect = true
          pet.shopId = i
          if self.meItems[i] then
            self.meItems[i]:invoke("updateInfo", pet)
          end
          break
        end
      end
    end
    for _, chip in pairs(self.chipData or {}) do
      chip.isSelect = false
      chip.shopId = nil
      for i, v in pairs(meContent.chip or {}) do
        if chip.id == v.id then
          chip.isSelect = true
          chip.shopId = i
          if self.meItems[i] then
            self.meItems[i]:invoke("updateInfo", chip)
          end
          break
        end
      end
    end
    self.edMeCurrencyNum:SetProperty("Text", meContent.gold or 0)
    if self.showType == showBagType.pet then
      self:updatePetItems()
    elseif self.showType == showBagType.chip then
      self:updateChipItems()
    end
  else
    self.edMeCurrencyNum:SetProperty("Text", 0)
  end
  if targetContent and next(targetContent) then
    for i, v in pairs(targetContent.pet or {}) do
      if self.targetItems[i] then
        self.targetItems[i]:invoke("updateInfo", v)
      end
    end
    for i, v in pairs(targetContent.chip or {}) do
      if self.targetItems[i] then
        self.targetItems[i]:invoke("updateInfo", v)
      end
    end
    self.txtTargetCurrencyNum:SetText(targetContent.gold or 0)
  else
    self.txtTargetCurrencyNum:SetText(0)
  end
end

function WinG2042Transaction:showLockBtn(isShow)
  self.btnLockBtn:SetVisible(isShow)
  self.btnCancelBtn:SetVisible(not isShow)
  self.imgMeLock:SetVisible(not isShow)
  self.lock = not isShow
end

function WinG2042Transaction:setNodeInteraction(node, isInteraction)
  node:SetEnabled(isInteraction)
  node:SetTouchable(isInteraction)
end

function WinG2042Transaction:contentChange()
  self.isWaiting = true
  local gold = self.edMeCurrencyNum:GetPropertyString("Text", "")
  gold = tonumber(gold)
  local pet = self:getSelectedPet()
  local chip = self:getSelectedChip()
  local content = {
    gold = gold,
    pet = pet,
    chip = chip,
    lock = self.isLock,
    confirmTime = self.confirmTime,
    targetLockTime = self.targetLockTime
  }
  Me:sendPacket({
    pid = "TransactionOperations",
    content = content
  })
end

function WinG2042Transaction:getSelectedPet()
  local pets = {}
  for i, pet in pairs(self.petData) do
    if pet.isSelect and pet.shopId then
      local data = Lib.copy(pet)
      data.fun = nil
      pets[pet.shopId] = data
    end
  end
  return pets
end

function WinG2042Transaction:getSelectedChip()
  local chips = {}
  for _, chip in pairs(self.chipData) do
    if chip.isSelect and chip.shopId then
      local data = Lib.copy(chip)
      data.fun = nil
      chips[chip.shopId] = data
    end
  end
  return chips
end

function WinG2042Transaction:updateInfo(trading)
  if trading then
    local meRole = "target"
    local tRole = "initiator"
    if trading.initiatorId == Me.platformUserId then
      meRole = "initiator"
      tRole = "target"
    end
    self:showLockBtn(not trading.content[meRole].lock)
    local canTransaction = false
    self.lytTransactionBtnMask:SetVisible(true)
    if trading.content then
      if not trading.content[meRole].confirmTime and trading.content[meRole].lock and trading.content[tRole].lock then
        canTransaction = true
        self.lytTransactionBtnMask:SetVisible(false)
      elseif trading.content[meRole].confirmTime then
        self.lytTransactionBtnMask:SetVisible(false)
      end
      self.objectContent = trading.content[tRole]
      self.meContent = trading.content[meRole]
    end
    self:setNodeInteraction(self.btnTransactionBtn, canTransaction)
    self.confirmTime = trading.content[meRole].confirmTime
    self.targetLockTime = trading.content[meRole].targetLockTime
    self.isLock = trading.content[meRole].lock
    self.imgTargetLock:SetVisible(self.targetLockTime)
    if trading.isFinish then
      self:onHide()
    end
    self:SyncInterfaceDisplay(self.meContent, self.objectContent)
  else
    self:onHide()
  end
end

function WinG2042Transaction:onHide()
  UI:closeWnd("g2042Transaction")
end

function WinG2042Transaction:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("g2042Transaction")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinG2042Transaction:onOpen(trading)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(trading)
end

function WinG2042Transaction:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  Me:cancelTransaction()
end

return WinG2042Transaction
