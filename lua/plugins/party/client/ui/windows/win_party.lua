local WinParty = M
local TabToPartyType = {
  [1] = Define.PartyListType.LoveNum,
  [2] = Define.PartyListType.playerNum,
  [3] = Define.PartyListType.friend
}
local PartyTypeToTab = {
  [Define.PartyListType.LoveNum] = 1,
  [Define.PartyListType.playerNum] = 2,
  [Define.PartyListType.friend] = 3
}

function WinParty:init()
  WinBase.init(self, "Party.json")
  self:initUI()
  self:initEvent()
end

function WinParty:initUI()
  self.imgBackBg = self:child("Party-back_bg")
  self.imgTitleBg = self:child("Party-title_bg")
  self.txtTitleName = self:child("Party-title_name")
  self.btnHelpBtn = self:child("Party-helpBtn")
  self.lytPanel = self:child("Party-panel")
  self.lytItemPanel = self:child("Party-itemPanel")
  self.lytDescPanel = self:child("Party-descPanel")
  self.imgDescBg = self:child("Party-descBg")
  self.imgHeadFrame = self:child("Party-headFrame")
  self.imgHeadIcon = self:child("Party-headIcon")
  self.txtRoomName = self:child("Party-roomName")
  self.imgMasterBg = self:child("Party-masterBg")
  self.imgMasterIcon = self:child("Party-masterIcon")
  self.imgPlayerIcon = self:child("Party-PlayerIcon")
  self.txtPlayerName = self:child("Party-playerName")
  self.imgPraiseIcon = self:child("Party-praiseIcon")
  self.txtPraiseCount = self:child("Party-praiseCount")
  self.imgTimeIcon = self:child("Party-timeIcon")
  self.txtTimeTxt = self:child("Party-timeTxt")
  self.btnJoinBtn = self:child("Party-joinBtn")
  self.btnJoinBtn:SetText(Lang:toText("ui_party_main_join_btn"))
  self.txtDescTxt = self:child("Party-descTxt")
  self.lytLeftPanel = self:child("Party-leftPanel")
  self.imgLeftPanelBg = self:child("Party-leftPanelBg")
  self.lytLeftTab1 = self:child("Party-leftTab1")
  self.imgTabSelect1 = self:child("Party-tabSelect1")
  self.imgTabNormal1 = self:child("Party-tabNormal1")
  self.lytLeftTab2 = self:child("Party-leftTab2")
  self.imgTabSelect2 = self:child("Party-tabSelect2")
  self.imgTabNormal2 = self:child("Party-tabNormal2")
  self.lytLeftTab3 = self:child("Party-leftTab3")
  self.imgTabSelect3 = self:child("Party-tabSelect3")
  self.imgTabNormal3 = self:child("Party-tabNormal3")
  self.btnCreateBtn = self:child("Party-createBtn")
  self.txtCreateTxt = self:child("Party-createTxt")
  self.btnBtnBack = self:child("Party-btn_back")
  self.lytWaitPanel = self:child("Party-wait-panel")
  self.imgWaitBg = self:child("Party-wait-bg")
  self.txtWaitTips = self:child("Party-wait-tips")
  self:initPartyItemUI()
end

function WinParty:initPartyItemUI()
  local ratio = UIMgr.UIShowManage:getAdapterRatio()
  self.itemsGrid = UIMgr:new_widget("grid_view", self.lytItemPanel)
  self.itemsGrid:InitConfig(17 * ratio, 17 * ratio, 2)
  self.itemsAdapter = UIMgr:new_adapter("partyItem", 319 * ratio, 120 * ratio)
  self.lytItemPanel:SetClipChild(true)
  self.itemsGrid:SetClipChild(false)
  self.itemsGrid:invoke("setAdapter", self.itemsAdapter)
end

function WinParty:initEvent()
  self:subscribe(self.btnJoinBtn, UIEvent.EventButtonClick, function()
    if self.partyTabData[self.curSelectTab] and self.partyTabData[self.curSelectTab][self.curSelectRankNum] then
      local ownerPlatformUserId = tonumber(self.partyTabData[self.curSelectTab][self.curSelectRankNum].userId)
      Me:joinParty({targetId = ownerPlatformUserId})
      self:onTimingCloseWaitTip()
    end
  end)
  self:subscribe(self.btnCreateBtn, UIEvent.EventButtonClick, function()
    print("open ui", self.meHaveOneParty, Lib.v2s(self.myPartyInfo))
    if self.meHaveOneParty and Me:getPartyMasterId() ~= Me.platformUserId then
      Me:showCommonDialog({
        leftText = "cancel",
        rightText = "sure",
        msgText = "tip_party_leave_confirm",
        titleText = "gui_common_dialog_title"
      }, function(isSure)
        if isSure then
          Me:switchGameMode("")
        end
      end)
    else
      UI:openWnd("partyCreate", self.meHaveOneParty, self.myPartyInfo)
    end
  end)
  self:subscribe(self.btnHelpBtn, UIEvent.EventButtonClick, function()
    UI:openWnd("partyHelp")
  end)
  self:subscribe(self.btnBtnBack, UIEvent.EventButtonClick, function()
    UI:closeWnd(self)
  end)
  for i = 1, 3 do
    self:subscribe(self["lytLeftTab" .. i], UIEvent.EventWindowClick, function()
      self.curSelectTab = i
      self:updateTabListShow()
    end)
  end
end

function WinParty:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_LIST_DATA, function(listType, partyList)
    Lib.logDebug("party list", listType, Lib.v2s(partyList))
    local curTabType = PartyTypeToTab[listType]
    if not self.partyTabData[curTabType] then
      self.partyTabData[curTabType] = {}
    end
    for rankNum, val in ipairs(partyList) do
      local descArr = Lib.splitString(val.partyDesc, "_")
      val.partyDesc = descArr[1]
      val.language = descArr[2]
      local createTime = descArr[3]
      if not createTime or os.time() - createTime > 10 then
        local index = #self.partyTabData[curTabType] + 1
        val.rankNum = index
        self.partyTabData[curTabType][index] = val
      end
      if val.userId == Me.platformUserId then
        self.myPartyInfo = {
          name = val.partyName,
          desc = descArr[1],
          remainTime = val.leftTime / 1000 - os.time()
        }
      end
    end
    Lib.logDebug("patry data", self.pageNo, Lib.v2s(self.partyTabData))
    self.itemsAdapter:clearItems()
    self.itemsAdapter:setData(self.partyTabData[curTabType])
    if Lib.getTableSize(partyList) < World.cfg.partySetting.oncePageNum then
      Lib.logDebug("pull all, ignore new request", Lib.getTableSize(partyList))
      self.pullAll = true
    end
    if self.pageNo == 1 then
      Lib.emitEvent(Event.EVENT_PARTY_ITEM_CLICK, self.curSelectRankNum)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_SEARCH_RESULT, function(packet)
    Lib.logInfo("party log party search result", Lib.v2s(packet))
    if packet.code == 1 and packet.PartyInfo then
      local PartyInfo = packet.PartyInfo
      if PartyInfo and PartyInfo.userId and PartyInfo.userId == Me.platformUserId then
        self.meHaveOneParty = true
        self:updateLeftBtnState()
        local descArr = Lib.splitString(PartyInfo.partyDesc, "_")
        self.myPartyInfo = {
          name = PartyInfo.partyName,
          desc = descArr[1],
          remainTime = PartyInfo.leftTime / 1000 - os.time()
        }
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_CREATE_SUCCESS, function(PartyInfo)
    if PartyInfo.userId == Me.platformUserId then
      self.meHaveOneParty = true
      self:updateLeftBtnState()
      if self.curSelectTab == PartyTypeToTab[Define.PartyListType.newest] then
        self:getPartyListPageInfo()
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_SETTING_SUCCESS, function()
    if self.curSelectTab == PartyTypeToTab[Define.PartyListType.newest] then
      self:getPartyListPageInfo()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_CHANGE_SCENE_MAP, function()
    self:onStopWaitTiming()
    self:onHide()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLIENT_PARTY_JOIN_RESULT, function(state)
    if state then
      self:onTimingCloseWaitTip()
    else
      self:onStopWaitTiming()
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_PARTY_ITEM_CLICK, function(rankNum)
    self.curSelectRankNum = rankNum
    self:updateSelectedPartyInfo()
  end)
end

function WinParty:initView()
  self.lytWaitPanel:SetVisible(false)
  self.partyTabData = {}
  self.meHaveOneParty = false
  self:updateLeftBtnState()
  self.curSelectTab = 1
  self.curSelectRankNum = 1
  self:updateTabListShow()
  self:updateSelectedPartyInfo()
  Me:sendPacket({
    pid = "requestPartyByUserIdOrName",
    searchText = Me.platformUserId
  })
end

function WinParty:updateLeftBtnState()
  if self.meHaveOneParty then
    if Me:getPartyMasterId() == Me.platformUserId then
      self.txtCreateTxt:SetText(Lang:toText("ui_party_main_setting_party"))
    else
      self.txtCreateTxt:SetText(Lang:toText("ui_party_main_back_party"))
    end
  else
    self.txtCreateTxt:SetText(Lang:toText("ui_party_main_create_party"))
  end
end

function WinParty:updateTabListShow()
  self.pageNo = 0
  self.lastPullTime = nil
  self.pullAll = false
  self.partyTabData[self.curSelectTab] = {}
  for i = 1, 3 do
    if self.curSelectTab == i then
      self["imgTabNormal" .. i]:SetVisible(false)
      self["imgTabSelect" .. i]:SetVisible(true)
    else
      self["imgTabNormal" .. i]:SetVisible(true)
      self["imgTabSelect" .. i]:SetVisible(false)
    end
  end
  self.txtTitleName:SetText(Lang:toText("ui_party_main_title" .. self.curSelectTab))
  self:getPartyListPageInfo()
end

function WinParty:getPartyListPageInfo()
  if self.pullAll then
    return
  end
  if self.lastPullTime and os.time() - self.lastPullTime < World.cfg.partySetting.pullColdDownSecond then
    Lib.logDebug("pull too quick, ignore", self.lastPullTime, os.time())
    return
  end
  self.lastPullTime = os.time()
  Me:sendPacket({
    pid = "requestPartyListPageInfo",
    listType = TabToPartyType[self.curSelectTab],
    pageNo = self.pageNo,
    pageSize = World.cfg.partySetting.oncePageNum
  })
  self.pageNo = self.pageNo + 1
end

function WinParty:updateSelectedPartyInfo()
  Lib.logDebug("update party info", self.curSelectTab, self.curSelectRankNum)
  if not self.partyTabData[self.curSelectTab] or not self.partyTabData[self.curSelectTab][self.curSelectRankNum] then
    self.imgMasterBg:SetVisible(false)
    self.imgTimeIcon:SetVisible(false)
    self.btnJoinBtn:SetEnabled(false)
    self.txtTimeTxt:SetVisible(false)
    self.txtDescTxt:SetText(Lang:toText("tip_party_no_party"))
    Lib.logInfo("no page data, party info error")
    return
  end
  self.txtTimeTxt:SetVisible(true)
  self.imgMasterBg:SetVisible(true)
  self.imgTimeIcon:SetVisible(true)
  local data = self.partyTabData[self.curSelectTab][self.curSelectRankNum]
  if data.picUrl and #data.picUrl > 0 then
    self.imgPlayerIcon:SetImageUrl(data.picUrl)
  else
    self.imgPlayerIcon:SetImage(World.cfg.defaultAvatar)
  end
  self.txtPlayerName:SetText(data.userName)
  self.txtRoomName:SetText(data.partyName)
  self.txtDescTxt:SetText(data.partyDesc)
  self.txtPraiseCount:SetText(data.likeNum)
  local remainTime = data.leftTime / 1000 - os.time()
  if self.partyRemainTimer then
    self.partyRemainTimer()
    self.partyRemainTimer = nil
  end
  if remainTime <= 0 then
    self.btnJoinBtn:SetEnabled(false)
    remainTime = 0
  elseif data.userId == Me:getPartyMasterId() then
    self.btnJoinBtn:SetEnabled(false)
  else
    self.btnJoinBtn:SetEnabled(true)
  end
  local text = string.format("%02d:%02d:%02d", Lib.timeFormatting(remainTime))
  self.txtTimeTxt:SetText(text)
  self.partyRemainTimer = World.Timer(20, function()
    remainTime = remainTime - 1
    local text = string.format("%02d:%02d:%02d", Lib.timeFormatting(remainTime))
    self.txtTimeTxt:SetText(text)
    if 0 < remainTime then
      return true
    end
    local text = string.format("%02d:%02d:%02d", Lib.timeFormatting(0))
    self.txtTimeTxt:SetText(text)
    self.btnJoinBtn:SetEnabled(false)
    self.partyRemainTimer = nil
    return false
  end)
end

function WinParty:onTimingCloseWaitTip()
  if self.tipTimer then
    self.tipTimer()
  end
  self.lytWaitPanel:SetVisible(true)
  self.tipTimer = World.Timer(140, function()
    self.lytWaitPanel:SetVisible(false)
    self.tipTimer = nil
  end)
end

function WinParty:onStopWaitTiming()
  if self.tipTimer then
    self.tipTimer()
    self.tipTimer = nil
  end
  self.lytWaitPanel:SetVisible(false)
end

function WinParty:onHide()
  UI:closeWnd("party")
end

function WinParty:onShow(isShow)
  if isShow then
    if not UI:isOpen(self) then
      UI:openWnd("party")
    else
      self:onHide()
    end
  else
    self:onHide()
  end
end

function WinParty:onOpen()
  self._allEvent = {}
  self:subscribeEvent()
  self:initView()
end

function WinParty:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WinParty
