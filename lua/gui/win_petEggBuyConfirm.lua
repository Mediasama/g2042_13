local setting = require("common.setting")
local ShopConfig = T(Config, "ShopConfig")
local UIAnimationManager = T(UILib, "UIAnimationManager")
local WinPetEggBuyConfirm = M
local PLAY_EVOLVE_ANIM_TIME = 13

function WinPetEggBuyConfirm:init()
  WinBase.init(self, "PetEggBuyConfirm.json")
  self:initUI()
  self:initEvent()
  self:initList()
end

function WinPetEggBuyConfirm:initUI()
  self.lytMask = self:child("PetEggBuyConfirm-Mask")
  self.lytInfo = self:child("PetEggBuyConfirm-Info")
  self.imgInfoBg = self:child("PetEggBuyConfirm-Info-Bg")
  self.imgInfoBg1 = self:child("PetEggBuyConfirm-Info-Bg-1")
  self.imgInfoBg2 = self:child("PetEggBuyConfirm-Info-Bg-2")
  self.txtInfoTitle = self:child("PetEggBuyConfirm-Info-Title")
  self.txtInfoDec = self:child("PetEggBuyConfirm-Info-Dec")
  self.imgInfoTimeIcon = self:child("PetEggBuyConfirm-Info-Time-Icon")
  self.txtInfoTimeText = self:child("PetEggBuyConfirm-Info-Time-Text")
  self.imgInfoProbabilityBg = self:child("PetEggBuyConfirm-Info-Probability-Bg")
  self.lytInfoProbabilityList = self:child("PetEggBuyConfirm-Info-Probability-List")
  self.btnInfoBuy = self:child("PetEggBuyConfirm-Info-Buy")
  self.imgPriceIcon = self:child("PetEggBuyConfirm-Price-Icon")
  self.txtPriceText = self:child("PetEggBuyConfirm-Price-Text")
  self.lytShop = self:child("PetEggBuyConfirm-Shop")
  self.imgShopBg = self:child("PetEggBuyConfirm-Shop-Bg")
  self.actorShopActor = self:child("PetEggBuyConfirm-Shop-Actor")
  self.txtSubscribeVipFree = self:child("PetEggBuyConfirm-SubscribeVipFree")
end

function WinPetEggBuyConfirm:initEvent()
  self:subscribe(self.btnInfoBuy, UIEvent.EventButtonClick, function()
    local cfg = Shop.Cfg(self.shopName, Me, self.packet)
    if not cfg:canBuy(self.packet) then
      if cfg.canNotBuyUIName then
        UI:openWnd(cfg.uiParams.canNotBuyUIName, cfg)
      end
      return
    end
    local directBuy = true
    local msg
    if self.attachID then
      local attach = World.CurWorld:getEntity(self.attachID)
      if attach then
        directBuy = not next(attach:getPartyEggRandomList("objIDs"))
        msg = (attach:cfg().destroyDropItem or {}).confirmMsg
      end
    end
    if self.shopName then
      if not directBuy and msg then
        Me:showCommonDialog(msg, function(isSure)
          if isSure then
            Shop.DoBuy(self.shopName, self.packet)
          end
        end)
      else
        Shop.DoBuy(self.shopName, self.packet)
      end
    end
  end)
  self:subscribe(self.lytMask, UIEvent.EventWindowClick, function()
    UI:closeWnd(self)
  end)
end

function WinPetEggBuyConfirm:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_BUY_SUCCESS, function(packet)
    if packet.name ~= self.shopName then
      return
    end
    local cfg = Shop.Cfg(packet.name, Me, packet)
    if cfg.uiParams and cfg.uiParams.successOpenUI then
      UI:closeWnd(self)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TIMER_COUNT_DOWN_FINISH, function(name)
    if self.attachID and name == "partyBuyEggFreezeTimer" then
      self.imgPriceIcon:SetVisible(true)
      self.txtPriceText:SetVisible(true)
      self.countDownWidget:SetVisible(false)
      self:updateBtnState(true)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_SUBSCRIPTION_PRIVILEGES_UPDATE_FREE_SHOP_ITEM_COUNT, function()
    if self.shopName then
      self:updateBtnState()
    end
  end)
end

function WinPetEggBuyConfirm:updateBtnState(notToggle)
  if self.shopName then
    local config = ShopConfig:getCfgByShopName(self.shopName)
    if config then
      local freeCount = Me:getFreeShopItemCount(config.id)
      if 0 < freeCount then
        self.imgPriceIcon:SetVisible(false)
        self.txtPriceText:SetVisible(false)
        if self.countDownWidget then
          self.countDownWidget:SetVisible(false)
        end
        self.txtSubscribeVipFree:SetVisible(true)
        self.txtSubscribeVipFree:SetText("VIP FREE " .. freeCount)
        return
      end
    end
    self.txtSubscribeVipFree:SetVisible(false)
    if notToggle then
      return
    end
    self:toggleTimeAndPriceWidgetVisible()
  end
end

function WinPetEggBuyConfirm:initView()
  self.lytInfo:SetAlpha(1)
  self.imgShopBg:SetAlpha(1)
  self.actorShopActor:SetArea({0, 0}, {-0.315, 0}, {0, 372}, {0, 322})
  self.actorShopActor:SetVisible(true)
  self.lytMask:SetTouchable(true)
end

function WinPetEggBuyConfirm:initList()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytInfoProbabilityList)
  self.itemsGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.itemsGrid:SetAutoColumnCount(false)
  self.itemsGrid:SetMoveAble(false)
  self.itemsGrid:InitConfig(0, 6, 1)
  self.itemsAdapter = UIMgr:new_adapter("petSellBoardItem", {1, 0}, {0.185, 0})
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinPetEggBuyConfirm:PlayGetEggAnim()
  UIAnimationManager:play(self.actorShopActor, "buyEggScaleStart")
  UIAnimationManager:play(self.actorShopActor, "buyEggMoveStart", function()
    self.uiSoundId = Me:playSound(World.cfg.eggBuySound)
    self.actorShopActor:SetSkillName("buy")
    self._timer[#self._timer + 1] = Me:lightTimer("evolveTimer", PLAY_EVOLVE_ANIM_TIME, function()
      self.actorShopActor:SetActor1(self.actorName, "idle")
      UIAnimationManager:play(self.actorShopActor, "buyEggMoveEnd")
      UIAnimationManager:play(self.actorShopActor, "buyEggScaleEgg", function()
        self.actorShopActor:SetVisible(false)
        UI:closeWnd(self)
      end)
    end)
  end)
  UIAnimationManager:play(self.imgShopBg, "buyEggAlphaUI")
  UIAnimationManager:play(self.lytInfo, "buyEggAlphaUI")
end

function WinPetEggBuyConfirm:GetTime(time)
  local min = string.format("%02d", math.floor(time / 60 % 60))
  local hour = string.format("%02d", math.floor(time / 3600))
  return hour .. ":" .. min
end

function WinPetEggBuyConfirm:onHide()
  UI:closeWnd("petEggBuyConfirm")
end

function WinPetEggBuyConfirm:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("petEggBuyConfirm")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPetEggBuyConfirm:toggleTimeAndPriceWidgetVisible()
  local showPrice = true
  local attach = self.attachID and World.CurWorld:getEntity(self.attachID)
  local cfg = attach and attach:cfg()
  local freezeSeconds = cfg and cfg.impactOfShopConsumption and cfg.impactOfShopConsumption.freezeSeconds
  if freezeSeconds then
    local freezeTime = attach and attach:getFreezeTime() or {}
    if freezeTime.endT and freezeTime.endT > os.time() then
      showPrice = false
      if self.countDownWidget == nil then
        self.countDownWidget = UIMgr:new_widget("timerCountDown", "partyBuyEggFreezeTimer", freezeTime.startT, freezeSeconds)
        self.btnInfoBuy:AddChildWindow(self.countDownWidget)
      else
        Lib.emitEvent(Event.EVENT_UPDATE_TIMER_COUNT_DOWN_INFO, "partyBuyEggFreezeTimer", freezeTime.startT, freezeSeconds)
      end
      self.countDownWidget:invoke("setTextBoader", {
        0,
        0,
        0,
        1
      })
      self.countDownWidget:invoke("setTextColor", {
        1,
        0,
        0,
        1
      })
    end
  end
  if self.countDownWidget then
    self.countDownWidget:SetVisible(not showPrice)
  end
  self.txtPriceText:SetVisible(showPrice)
  self.imgPriceIcon:SetVisible(showPrice)
end

function WinPetEggBuyConfirm:onOpen(fullName, packet)
  self.txtInfoTimeText:SetVisible(false)
  self._allEvent = {}
  self._timer = {}
  self.shopName = nil
  self.packet = nil
  self.attachID = packet and packet.attachID or nil
  self.shopName = fullName
  self.packet = packet
  self:subscribeEvent()
  self:initView()
  local cfg = Shop.Cfg(fullName, Me, packet)
  if not cfg or not cfg.price then
    Lib.logError("UI open fail, cfg error", Lib.v2s(cfg))
    return
  end
  local showInfo = cfg:getShowInfo()
  if cfg.actorName then
    self.actorName = cfg.actorName
    self.actorShopActor:SetActor1(cfg.actorName, "idle")
  end
  self.txtInfoTitle:SetText(Lang:toText(cfg.fullName))
  self.imgPriceIcon:SetImage(showInfo.price[1].icon)
  self.txtPriceText:SetText(showInfo.price[1].count)
  self.txtInfoDec:SetText(string.format(Lang:toText("ui_egg_wishing_dec"), 5))
  if cfg.info and cfg.info.items then
    self.itemsAdapter:setData(cfg.info.items)
  end
  self:updateBtnState()
end

function WinPetEggBuyConfirm:onClose()
  self.actorName = nil
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
  if self._timer then
    for k, timer in pairs(self._timer) do
      timer()
    end
  end
  if self.countDownWidget then
    self.btnInfoBuy:RemoveChildWindow1(self.countDownWidget)
    self.countDownWidget:invoke("destroy")
    self.countDownWidget = nil
  end
end

return WinPetEggBuyConfirm
