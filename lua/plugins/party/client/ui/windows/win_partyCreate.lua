local WinPartyCreate = M

function M:checkItemMoney()
  local partyInfo = World.cfg.partySetting.partyInfo
  local wallet = Me:data("wallet")
  if wallet.gDiamonds then
    local asset = wallet.gDiamonds.count + (wallet.gameCashCoupon and wallet.gameCashCoupon.count or 0)
    if asset >= partyInfo[self.curSelectTime].price then
      return true
    else
      Me:noticeNotEnoughMoney("gDiamonds")
    end
  end
  return false
end

function WinPartyCreate:init()
  WinBase.init(self, "PartyCreate.json")
  self:initUI()
  self:initEvent()
end

function WinPartyCreate:initUI()
  self.imgBg = self:child("PartyCreate-bg")
  self.txtTitleTxt = self:child("PartyCreate-titleTxt")
  self.lytDiamondPanel = self:child("PartyCreate-diamondPanel")
  self.imgDiamondBg = self:child("PartyCreate-diamondBg")
  self.imgDiamondIcon = self:child("PartyCreate-diamondIcon")
  self.txtDiamondNum = self:child("PartyCreate-diamondNum")
  self.txtCashCouponNum = self:child("PartyCreate-cashCouponNum")
  self.btnAddBtn = self:child("PartyCreate-addBtn")
  self.btnCancel = self:child("PartyCreate-cancel")
  self.btnTips = self:child("PartyCreate-tips")
  self.lytContent = self:child("PartyCreate-content")
  self.imgContentBg = self:child("PartyCreate-contentBg")
  self.txtSmallTitle1 = self:child("PartyCreate-smallTitle1")
  self.imgTitleEditBg = self:child("PartyCreate-titleEditBg")
  self.editTitleEdit = self:child("PartyCreate-titleEdit")
  self.txtTitleHint = self:child("PartyCreate-titleHint")
  self.txtTitleHint:SetText(Lang:toText("ui_party_create_room_name"))
  self.txtSmallTitle2 = self:child("PartyCreate-smallTitle2")
  self.imgDescEditBg = self:child("PartyCreate-descEditBg")
  self.editDescEdit = self:child("PartyCreate-descEdit")
  self.txtDescHint = self:child("PartyCreate-descHint")
  self.txtDescHint:SetText(Lang:toText("ui_party_create_room_desc"))
  self.btnTimePanel1 = self:child("PartyCreate-timePanel1")
  self.imgTimeBg1 = self:child("PartyCreate-timeBg1")
  self.imgTimeHua1 = self:child("PartyCreate-timeHua1")
  self.txtTimeCount1 = self:child("PartyCreate-timeCount1")
  self.txtTimeRate1 = self:child("PartyCreate-timeRate1")
  self.btnTimePanel2 = self:child("PartyCreate-timePanel2")
  self.imgTimeBg2 = self:child("PartyCreate-timeBg2")
  self.imgTimeHua2 = self:child("PartyCreate-timeHua2")
  self.txtTimeCount2 = self:child("PartyCreate-timeCount2")
  self.txtTimeRate2 = self:child("PartyCreate-timeRate2")
  self.btnTimePanel3 = self:child("PartyCreate-timePanel3")
  self.imgTimeBg3 = self:child("PartyCreate-timeBg3")
  self.imgTimeHua3 = self:child("PartyCreate-timeHua3")
  self.txtTimeCount3 = self:child("PartyCreate-timeCount3")
  self.txtTimeRate3 = self:child("PartyCreate-timeRate3")
  self.btnCreateBtn = self:child("PartyCreate-createBtn")
  self.imgBuyDiamond = self:child("PartyCreate-buyDiamond")
  self.txtCreatePrice = self:child("PartyCreate-createPrice")
  self.btnSettingConfirm = self:child("PartyCreate-settingConfirm")
  self.btnSettingConfirm:SetText(Lang:toText("ui_party_main_setting_party"))
  self.editTitleEdit:SetMaxLength(World.cfg.partySetting.maxPartyNameLength)
  self.editDescEdit:SetMaxLength(World.cfg.partySetting.maxPartyDescLength)
  self.txtSmallTitle1:SetText(Lang:toText("ui_party_create_title2"))
  self.txtSmallTitle2:SetText(Lang:toText("ui_party_create_title3"))
  self.remainTip = self:child("PartyCreate-remainTip")
  self.miniMapName = self:child("PartyCreate-mapName")
  self.miniMapName:SetText(Lang:toText("gui_party_map_name"))
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self:child("PartyCreate-visitorList"))
  self.itemsGrid:InitConfig(17 * ratio, 17 * ratio, 2)
  self.itemsAdapter = UIMgr:new_adapter("partyPlayerItem", 307 * ratio, 120 * ratio)
  self:child("PartyCreate-visitorList"):SetClipChild(true)
  self.itemsGrid:SetClipChild(false)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
  self.lastSettingTime = 0
end

function WinPartyCreate:initEvent()
  self:subscribe(self.btnAddBtn, UIEvent.EventButtonClick, function()
    Interface.onRecharge(1)
  end)
  self:subscribe(self.btnCancel, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  self:subscribe(self.btnTips, UIEvent.EventButtonClick, function()
  end)
  self:subscribe(self.btnSettingConfirm, UIEvent.EventButtonClick, function()
    if os.time() - self.lastSettingTime <= World.cfg.partySetting.settingCDTime then
      return
    end
    Me:sendPacket({
      pid = "requestChangeParty",
      partyName = World.CurWorld:filterWord(self.sendTitleText),
      partyDesc = World.CurWorld:filterWord(self.sendDescText)
    })
    self.btnSettingConfirm:SetEnabled(false)
    self:onHide()
  end)
  self:subscribe(self.btnCreateBtn, UIEvent.EventButtonClick, function()
    local partyInfo = World.cfg.partySetting.partyInfo
    local createFreePartyCount = Me:getValue("createFreePartyCount")
    local createType = Define.CreatePartyType.NOT_FREE
    if partyInfo[self.curSelectTime].canUseFree and 0 < createFreePartyCount then
      createType = Define.CreatePartyType.FREE
    end
    if createType == Define.CreatePartyType.NOT_FREE and not self:checkItemMoney() then
      return
    end
    local packet = {
      pid = "requestCreateParty",
      partyName = World.CurWorld:filterWord(self.sendTitleText),
      partyDesc = World.CurWorld:filterWord(string.gsub(self.sendDescText, "_", "")),
      index = self.curSelectTime,
      msgTips = "msg",
      createType = createType
    }
    Me:sendPacket(packet)
    Lib.emitEvent(Event.EVENT_CLIENT_PARTY_JOIN_RESULT, true)
    self:onHide()
  end)
  self:subscribe(self.editTitleEdit, UIEvent.EventEditTextInput, function()
    self.sendTitleText = string.format(self.editTitleEdit:GetPropertyString("Text", ""))
    self.txtTitleHint:SetVisible(false)
  end)
  self:subscribe(self.editDescEdit, UIEvent.EventEditTextInput, function()
    self.sendDescText = string.format(self.editDescEdit:GetPropertyString("Text", ""))
    self.txtDescHint:SetVisible(false)
  end)
  for i = 1, 3 do
    self:subscribe(self["btnTimePanel" .. i], UIEvent.EventButtonClick, function()
      self.curSelectTime = i
      self:updateCreateTypeShow()
    end)
  end
end

function WinPartyCreate:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CHANGE_CURRENCY, function()
    self:updateDiamonds()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_SETTING_SUCCESS, function()
    self.lastSettingTime = os.time()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_PLAYERS_DATA, function(playerData)
    self.itemsAdapter:setData(playerData)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_PLAYER_LOGOUT, function(playerInfo)
    if self.isSetting then
      Me:partyPlayerData()
    end
  end)
end

function M:updateDiamonds()
  local wallet = Me:data("wallet")
  self.txtDiamondNum:SetText(wallet.gDiamonds and wallet.gDiamonds.count or 0)
  self.txtCashCouponNum:SetText(wallet.gameCashCoupon and wallet.gameCashCoupon.count or 0)
end

function WinPartyCreate:initView(isSetting, partyInfo)
  self.isSetting = isSetting
  self.curSelectTime = 1
  if partyInfo and partyInfo.name then
    self.sendTitleText = partyInfo.name
    self.txtTitleHint:SetVisible(false)
    self.editTitleEdit:SetProperty("Text", partyInfo.name)
  else
    self.sendTitleText = Lang:toText("ui_party_create_room_name")
    self.txtTitleHint:SetVisible(true)
  end
  print("tttttttttttt", self.sendTitleText)
  if partyInfo and partyInfo.desc then
    self.sendDescText = partyInfo.desc
    self.txtDescHint:SetVisible(false)
    self.editDescEdit:SetProperty("Text", partyInfo.desc)
  else
    self.sendDescText = Lang:toText("ui_party_create_room_desc")
    self.txtDescHint:SetVisible(true)
  end
  print("dddddddddddd", self.sendDescText)
  self:updateCreateTypeShow()
  self:updateDiamonds()
  self.btnSettingConfirm:SetVisible(isSetting)
  self.btnCreateBtn:SetVisible(not isSetting)
  self.btnTimePanel1:SetVisible(not isSetting)
  self.btnTimePanel2:SetVisible(not isSetting)
  self.btnTimePanel3:SetVisible(not isSetting)
  self.remainTip:SetVisible(isSetting)
  self:child("PartyCreate-mapPreview"):SetVisible(not isSetting)
  self:child("PartyCreate-mapName"):SetVisible(not isSetting)
  self.txtTitleTxt:SetText(Lang:toText("ui_party_create_title1"))
  if isSetting then
    self.txtTitleTxt:SetText(Lang:toText("ui_party_setting_title"))
    self.remainTip:SetText(Lang:toText({
      "gui_party_remain_time",
      math.ceil(partyInfo.remainTime / 60)
    }))
    Me:partyPlayerData()
    self.btnSettingConfirm:SetEnabled(true)
  end
end

function WinPartyCreate:showEditHint(editNode, hintNode)
  if editNode:GetPropertyString("Text", "") == "" then
    hintNode:SetVisible(true)
  else
    hintNode:SetVisible(false)
  end
end

function WinPartyCreate:updateCreateTypeShow()
  local createFreePartyCount = Me:getValue("createFreePartyCount")
  local partyInfo = World.cfg.partySetting.partyInfo
  for i = 1, 3 do
    if partyInfo[i] then
      self["btnTimePanel" .. i]:SetVisible(true)
      self["btnTimePanel" .. i]:SetText(partyInfo[i].time .. "min")
      if self.curSelectTime == i then
        self["btnTimePanel" .. i]:SetNormalImage("set:g2042_party.json image:btn_9_general_button_2")
        self["btnTimePanel" .. i]:SetPushedImage("set:g2042_party.json image:btn_9_general_button_2")
        self["btnTimePanel" .. i]:SetTextColor({
          0,
          0,
          0
        })
      else
        self["btnTimePanel" .. i]:SetNormalImage("set:g2042_party.json image:btn_9_general_button_1")
        self["btnTimePanel" .. i]:SetPushedImage("set:g2042_party.json image:btn_9_general_button_1")
        self["btnTimePanel" .. i]:SetTextColor({
          0.2235294117647059,
          0.9529411764705882,
          1
        })
      end
      if partyInfo[i].canUseFree and 0 < createFreePartyCount then
        self["imgTimeBg" .. i]:SetVisible(true)
        self["imgTimeHua" .. i]:SetVisible(true)
        self["txtTimeCount" .. i]:SetVisible(true)
        self["txtTimeCount" .. i]:SetText("x" .. createFreePartyCount)
        if 0 < partyInfo[i].discount then
          self["txtTimeRate" .. i]:SetText("-" .. partyInfo[i].discount .. "%")
          self["txtTimeRate" .. i]:SetVisible(true)
        else
          self["txtTimeRate" .. i]:SetVisible(false)
        end
      else
        self["imgTimeBg" .. i]:SetVisible(false)
      end
    else
      self["btnTimePanel" .. i]:SetVisible(false)
    end
  end
  if partyInfo[self.curSelectTime].canUseFree and 0 < createFreePartyCount then
    self.txtCreatePrice:SetText(0)
  else
    self.txtCreatePrice:SetText(partyInfo[self.curSelectTime].price)
  end
end

function WinPartyCreate:validationInputInfo(editNode)
  local text = editNode:GetPropertyString("Text", "")
  local validationText = World.CurWorld:filterWord(text)
  if validationText ~= text then
    editNode:SetProperty("Text", validationText)
  end
  return validationText
end

function WinPartyCreate:onHide()
  UI:closeWnd("partyCreate")
end

function WinPartyCreate:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("partyCreate")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinPartyCreate:onOpen(isSetting, partyName, partyDesc)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(isSetting, partyName, partyDesc)
end

function WinPartyCreate:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinPartyCreate
