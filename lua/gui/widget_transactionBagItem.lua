local widget_base = require("ui.widget.widget_base")
local WidgetTransactionBagItem = Lib.derive(widget_base)
local PetConfig = T(Config, "PetConfig")
local FragmentConfig = T(Config, "FragmentConfig")
local DEFAULT_BG = "set:g2042_transaction.json image:img_0_frame_ordinary"
local ChipNumberDesc = {
  "A",
  "B",
  "C",
  "D"
}

function WidgetTransactionBagItem:init()
  widget_base.init(self, "TransactionBagItem.json")
  self.itemType = "bag"
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetTransactionBagItem:initUI()
  self.imgBg = self:child("TransactionBagItem-bg")
  self.imgIcon = self:child("TransactionBagItem-icon")
  self.imgFrame = self:child("TransactionBagItem-frame")
  self.imgSelect = self:child("TransactionBagItem-select")
  self.imgSelectIcon = self:child("TransactionBagItem-select-icon")
  self.txtCount = self:child("TransactionBagItem-count-text")
  self.lyChipContent = self:child("TransactionBagItem-chip-content")
  self.imgChipIcon = self:child("TransactionBagItem-chip-icon")
  self.txtChipNumber = self:child("TransactionBagItem-chip-number")
  self.imgChipNone = self:child("TransactionBagItem-chip-none")
  self.imgChipBg = self:child("TransactionBagItem-chip-Bg")
  self.imgChipMask = self:child("TransactionBagItem-chip-mask")
  self.imgIsUse = self:child("TransactionBagItem-is_use")
  self:child("TransactionBagItem-use_text"):SetText(Lang:toText("gui_is_use"))
end

function WidgetTransactionBagItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventWindowClick, function()
    if self.fun then
      self.fun(self.data.id, self.itemType)
    end
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventWindowLongTouchStart, function()
    if self.fun then
      self:longTouchStart()
    end
  end)
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.imgBg, UIEvent.EventMotionRelease, function()
    if self.fun then
      self:longTouchEnd()
    end
  end)
end

function WidgetTransactionBagItem:onDataChanged(data)
  self.itemType = "bag"
  self.data = data
  if data then
    self.imgFrame:SetVisible(true)
    if data.dataType == "pet" then
      self:setPetData(data)
      self.imgSelect:SetVisible(data.isSelect)
    elseif data.dataType == "chip" then
      self:setChipData(data)
      self.imgSelect:SetVisible(false)
    end
    self.fun = data.fun
  end
end

function WidgetTransactionBagItem:initItemType(itemType)
  if itemType then
    self.itemType = itemType
  end
end

function WidgetTransactionBagItem:setTargetItemIdentification(isTarget)
  if isTarget then
    self.isTargetItem = isTarget
  end
end

function WidgetTransactionBagItem:setPetData(data)
  if data.id then
    local isShowUse = not self.isTargetItem and data.id == Me:getCurCarryPetId()
    self.imgIsUse:SetVisible(isShowUse)
    self.lyChipContent:SetVisible(false)
    self.imgChipIcon:SetVisible(false)
    self.imgFrame:SetVisible(true)
    self.imgIcon:SetVisible(true)
    self.txtCount:SetVisible(false)
    local icon = PetConfig:getNormalIcon(data.cfgId, data.level)
    self.imgBg:SetImage(Define.PetItemBgIcon[data.quality] or "")
    self.imgFrame:SetImage(Define.transactionItemFrame[data.quality] or "")
    self.imgIcon:SetImage(icon)
  end
end

function WidgetTransactionBagItem:setChipData(data)
  self.imgIsUse:SetVisible(false)
  self.lyChipContent:SetVisible(true)
  self.imgChipIcon:SetVisible(true)
  self.imgIcon:SetVisible(false)
  self.txtCount:SetVisible(true)
  self.imgFrame:SetVisible(true)
  self.txtChipNumber:SetText(ChipNumberDesc[data.number])
  self.imgFrame:SetImage(Define.transactionItemFrame[1])
  self:refreshCount()
  self.imgChipIcon:SetImage(data.icon or "")
  local imgNameCfg = FragmentConfig:getFragmentBgAndMaskName(data.id)
  if imgNameCfg then
    self.imgChipBg:SetImage(imgNameCfg.bg)
    self.imgChipMask:SetImage(imgNameCfg.mask)
  end
end

function WidgetTransactionBagItem:emptyItem()
  self.imgBg:SetImage(DEFAULT_BG)
  self.txtCount:SetVisible(false)
  self.lyChipContent:SetVisible(false)
  self.imgIcon:SetVisible(false)
  self.imgChipIcon:SetVisible(false)
  self.imgFrame:SetVisible(false)
  self.imgSelect:SetVisible(false)
  self.imgIsUse:SetVisible(false)
end

function WidgetTransactionBagItem:updateInfo(data)
  if data then
    self.data = data
    if data.dataType == "pet" then
      self:setPetData(data)
    elseif data.dataType == "chip" then
      self:setChipData(data)
    end
    self.fun = data.fun
  else
    self.data = nil
    self.fun = nil
    self:emptyItem()
  end
end

function WidgetTransactionBagItem:getData()
  return self.data
end

function WidgetTransactionBagItem:refreshCount()
  if self.itemType == "bag" then
    local remainCount = self.data.count - self.data.tradingCount
    self.imgChipNone:SetVisible(remainCount == 0)
    self.txtCount:SetText("x" .. remainCount)
  elseif self.itemType == "shop" then
    self.txtCount:SetText("x" .. self.data.tradingCount)
  end
end

function WidgetTransactionBagItem:longTouchStart()
  if self.data.dataType == "chip" then
    if not self.data.isSelect then
      Lib.emitEvent(Event.EVENT_TRANSACTION_CHANGE_COUNT, self.itemType, self.data)
    end
    self.longTouchTimer = World.Timer(5, function()
      if self.itemType == "bag" then
        if self.data.tradingCount <= self.data.count then
          self.data.tradingCount = math.min(self.data.count, self.data.tradingCount + 1)
          self:refreshCount()
          Lib.emitEvent(Event.EVENT_TRANSACTION_CHANGE_COUNT, self.itemType, self.data)
          return true
        end
        return false
      elseif self.itemType == "shop" and self.data.tradingCount > 0 then
        local tradingCount = math.max(0, self.data.tradingCount - 1)
        self.data.tradingCount = tradingCount
        self:refreshCount()
        Lib.emitEvent(Event.EVENT_TRANSACTION_CHANGE_COUNT, self.itemType, self.data)
        if tradingCount == 0 then
          return false
        else
          return true
        end
      end
    end)
  end
end

function WidgetTransactionBagItem:longTouchEnd()
  if self.fun then
    if self.longTouchTimer then
      Lib.emitEvent(Event.EVENT_TRANSACTION_LONG_TOUCH_END)
    end
    self:cancelTimer()
  end
end

function WidgetTransactionBagItem:onInvoke(key, ...)
  local fn = WidgetTransactionBagItem[key]
  assert(type(fn) == "function", key)
  return fn(self, ...)
end

function WidgetTransactionBagItem:cancelTimer()
  if self.longTouchTimer then
    self.longTouchTimer()
    self.longTouchTimer = nil
  end
end

function WidgetTransactionBagItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  self:cancelTimer()
end

return WidgetTransactionBagItem
