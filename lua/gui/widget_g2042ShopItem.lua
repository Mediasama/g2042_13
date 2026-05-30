local widget_base = require("ui.widget.widget_base")
local WidgetG2042ShopItem = Lib.derive(widget_base)

function WidgetG2042ShopItem:init()
  widget_base.init(self, "G2042ShopItem.json")
  self:initUI()
  self:initEvent()
end

function WidgetG2042ShopItem:initUI()
  self.imgBg1 = self:child("G2042ShopItem-Bg1")
  self.imgBg2 = self:child("G2042ShopItem-Bg2")
  self.lytPanel = self:child("G2042ShopItem-Panel")
  self.imgGiftIcon = self:child("G2042ShopItem-gift-icon")
  self.lytTitlePanel = self:child("G2042ShopItem-titlePanel")
  self.imgTitleBg = self:child("G2042ShopItem-TitleBg")
  self.txtTitleTxt = self:child("G2042ShopItem-TitleTxt")
  self.btnBuyBtn = self:child("G2042ShopItem-buyBtn")
  self.lytBtnDiscount = self:child("G2042ShopItem-btn-discount")
  self.imgDisDiaIcon = self:child("G2042ShopItem-dis-diaIcon")
  self.txtDisPrice = self:child("G2042ShopItem-dis-price")
  self.txtDisFirstPrice = self:child("G2042ShopItem-dis-firstPrice")
  self.imgDisLine = self:child("G2042ShopItem-dis-line")
  self.lytBtnNorCount = self:child("G2042ShopItem-btn-norCount")
  self.imgNorDiaIcon = self:child("G2042ShopItem-nor-diaIcon")
  self.txtNorPrice = self:child("G2042ShopItem-nor-price")
  self.lytTextList = self:child("G2042ShopItem-textList")
  self.txtText = self:child("G2042ShopItem-text")
  self.imgBuyHintBg = self:child("G2042ShopItem-buyHintBg")
  self.txtBugHint = self:child("G2042ShopItem-bugHintText")
  self.txtBugHint:SetText(Lang:toText("gui_not_can_buy"))
  self.txtSubscribeVip = self:child("G2042ShopItem-SubscribeVipFree")
  self:initList()
end

function WidgetG2042ShopItem:initList()
  self.textGrid = UIMgr:new_widget("grid_view")
  self.lytTextList:AddChildWindow(self.textGrid)
  self.textGrid:SetArea({0, 0}, {0, 0}, {1, 0}, {1, 0})
  self.textGrid:InitConfig(0, 0, 1)
  self.textGrid:AddItem(self.txtText)
end

function WidgetG2042ShopItem:initEvent()
  self:subscribe(self.btnBuyBtn, UIEvent.EventButtonClick, function()
    if self.data and self.shopName then
      Lib.emitEvent(Event.EVENT_BEFORE_BUY, self.shopName)
      Shop.Buy(self.shopName)
    end
  end)
  Lib.subscribeEvent(Event.EVENT_SUBSCRIPTION_PRIVILEGES_UPDATE_FREE_SHOP_ITEM_COUNT, function()
    if self.data and self.shopName and (self.freeCheck or Me:hasFreeShopItem(self.data.id)) then
      self:updateData(self.data)
    end
  end)
end

function WidgetG2042ShopItem:updateData(data)
  self.data = data
  self.freeCheck = false
  if data then
    self:showItem(true)
    self.txtText:SetText("")
    self.lytBtnDiscount:SetVisible(false)
    self.txtSubscribeVip:SetVisible(false)
    self.lytBtnNorCount:SetVisible(true)
    self.shopName = data.shopName
    if data.shopName then
      local shopCfg = Shop.Cfg(data.shopName)
      if not shopCfg then
        Lib.logError("no shop config", data)
        return
      end
      local shopId = data.id
      local freeCount = Me:getFreeShopItemCount(shopId)
      local showInfo = shopCfg:getShowInfo()
      local canBuy = shopCfg:preCheckCanBuy(nil, Me)
      self.imgBuyHintBg:SetVisible(not canBuy)
      self.btnBuyBtn:SetVisible(canBuy)
      if showInfo.shopDisplay then
        if showInfo.shopDisplay.lang then
          self.txtBugHint:SetText(Lang:toText(showInfo.shopDisplay.lang))
        end
        self:setImgByQuality(showInfo.shopDisplay.quality)
        self.txtText:SetText(Lang:toText(showInfo.shopDisplay.dec))
        self.txtTitleTxt:SetText(Lang:toText(showInfo.shopDisplay.name))
        self.imgGiftIcon:SetImage(showInfo.shopDisplay.icon)
        if showInfo.shopDisplay.originalPrice then
          self.lytBtnNorCount:SetVisible(false)
          self.lytBtnDiscount:SetVisible(true)
          self.txtDisFirstPrice:SetText(showInfo.shopDisplay.originalPrice)
        end
      end
      if 0 < freeCount then
        self.freeCheck = true
        self.lytBtnNorCount:SetVisible(false)
        self.lytBtnDiscount:SetVisible(false)
        self.txtSubscribeVip:SetVisible(true)
        self.txtSubscribeVip:SetText("VIP FREE " .. freeCount)
      else
        local iconImg = showInfo.price[1].icon
        self.imgDisDiaIcon:SetImage(iconImg)
        self.imgNorDiaIcon:SetImage(iconImg)
        self.txtDisPrice:SetText(showInfo.price[1].count)
        self.txtNorPrice:SetText(showInfo.price[1].count)
      end
    end
  else
    self.shopName = nil
    self:showItem(false)
  end
end

function WidgetG2042ShopItem:setImgByQuality(quality)
  local giftNameBoardImg = "set:g2042_shop.json image:img_9_giftnameboard_" .. quality
  local bg2Img = string.format("set:g2042_shop.json image:img_0_%s_light", quality)
  local frameImg = string.format("set:g2042_shop.json image:img_0_%s_dark", quality)
  self.imgTitleBg:SetImage(giftNameBoardImg)
  self.imgBg2:SetImage(bg2Img)
  self.imgBg1:SetImage(frameImg)
end

function WidgetG2042ShopItem:showItem(isShow)
  self.imgBg1:SetVisible(isShow)
  self.lytPanel:SetVisible(isShow)
  self:root():SetVisible(isShow)
end

function WidgetG2042ShopItem:onInvoke(key, ...)
  local fn = WidgetG2042ShopItem[key]
  assert(type(fn) == "function", key)
  return fn(self, ...)
end

return WidgetG2042ShopItem
