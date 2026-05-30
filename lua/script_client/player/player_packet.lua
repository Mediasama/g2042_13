local handles = Player.PackageHandlers
local NewbieClient = require("script_client.newbie.newbie_client")

function handles:ShowCommonDialog(packet)
  local args = packet.args
  UI:openWnd("commonDialogS", packet.regId, table.unpack(args))
end

function handles:NoticeNotEnoughMoney(packet)
  if not packet.coinName then
    return
  end
  self:noticeNotEnoughMoney(packet.coinName)
end

function handles:SyncPetData(packet)
  local id = packet.id
  local data = packet.data
  local oldData = self:getPetData()
  self:setPetData(id, data)
  Me:syncPetHeadInfo(nil, Define.PetHeadInfo.Normal)
  if id == Me:getCurCarryPetId() then
    if data and oldData and oldData[id].level < data.level then
      local pet = World.CurWorld:getEntity(Me:getCurCarryPetObjId())
      if pet and pet:isValid() then
        pet:showEffect({
          effect = "@g2042_pet_evolve_outside.effect",
          once = true,
          pos = Lib.v3(0, 0, 0),
          scale = Lib.v3(1, 1, 1),
          yaw = 0
        })
      end
    end
    UI:getWnd("gameMain"):updateRidingOperation(id)
  end
end

function handles:SyncAllData(packet)
  local type = packet.type
  local data = packet.data
  if type == "petData" then
    self:setValue("petData", data, true)
  elseif type == "timeBox" then
    self:setValue("timeBoxInfos", data, true)
    for type, boxInfos in pairs(data) do
      for index, box in pairs(boxInfos) do
        Lib.emitEvent(Event.EVENT_SHOW_TIME_BOX_COUNT_DOWN, type, index, box)
      end
    end
  end
end

function handles:ResetPetInteractUI()
  local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if not pet then
    return
  end
  pet.petClickInteractionValue = nil
  self:recheckAllInteractionUIs()
end

function handles:TriggerPetEvolve(packet)
  local pet = World.CurWorld:getEntity(self:getCurCarryPetObjId())
  if not pet or self:getCurCarryPetId() ~= packet.petId then
    return
  end
  local quality = 0
  local pet = Me:getPetDataByPetId(Me:getCurCarryPetId())
  if pet then
    local PetConfig = T(Config, "PetConfig")
    quality = PetConfig:getQualityById(pet.cfgId)
  end
  UI:openWnd("petEvolveDialog", {
    actorName = packet.newActor,
    skinName = packet.newSkin,
    quality = quality
  }, {
    actorName = packet.oldActor,
    skinName = packet.oldSkin
  })
end

function handles:SyncPetHeadInfo(packet)
  Me:syncPetHeadInfo(packet.objID, packet.operate, packet.status)
end

function handles:ShowRideControls(packet)
  if not self.isPlayer then
    return
  end
  UI:getWnd("gameMain").llRidingOperation:SetVisible(packet.isShow)
end

function handles:UpdateFriendOperationCdTime(packet)
  if not packet.userId or not packet.operationType then
    return
  end
  FriendManager.UpdateCdTime(packet.userId, packet.operationType)
  Lib.emitEvent(Event.EVENT_UPDATE_FRIEND_OPERATION_CD_TIME, packet.userId, packet.operationType)
end

function handles:OnAddNewPet(packet)
  if not Me.newPetNum then
    Me.newPetNum = 1
  else
    Me.newPetNum = Me.newPetNum + 1
  end
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.PetBag, Me.newPetNum)
end

function handles:ShowHookGoldTip(packet)
  if not packet.num or packet.num <= 0 then
    return
  end
  Lib.emitEvent(Event.EVENT_SHOW_HOOK_GOLD_TIP, packet.num)
end

function handles:TakePhotos(packet)
  self:reportTakePhoto()
  if GUISystem.instance:GetRootWindow() then
    GUISystem.instance:GetRootWindow():SetVisible(false)
    Me:timer(5, function()
      Interface.onAppActionTrigger(8)
    end)
    Me:timer(60, function()
      if GUISystem.instance:GetRootWindow() then
        GUISystem.instance:GetRootWindow():SetVisible(true)
      end
      return false
    end)
  end
end

function handles:BuiltinGameReward(packet)
  UI:getWnd("builtinGameReward"):onShow(packet.rewards)
end

local EngineHandlesChangeMap = handles.ChangeMap

function handles:ChangeMap(packet)
  local weightBuffTime = World.cfg.mapWaitBuffTime and World.cfg.mapWaitBuffTime[packet.name] or 10
  Me:addClientBuff("myplugin/weightlessness_buff", nil, weightBuffTime)
  EngineHandlesChangeMap(self, packet)
  Lib.emitEvent(Event.EVENT_CHANGE_MAP, packet)
end

function handles:OpenTradeDialogTipUI(packet)
  if UI:getWnd("tradeDialogTip") then
    UI:openWnd("tradeDialogTip", packet)
  end
end

function handles:OpenTradeInitiateTipUI(packet)
  local data = Game.GetPlayerByUserId(packet.userId)
  if not data then
    return
  end
  data.type = Define.InviteTipType.Normal
  data.tipId = 0
  data.msgType = Define.InviteMsgType.Trade
  data.tip = Lang:toText({
    "gui_trade_dialog_top_msg",
    data.name
  })
  data.duration = packet.duration
  data.showTime = true
  data.startTime = packet.startTime
  Me:removeTradeInitiateTipUI()
  local tip = Me:showCentreTip(data)
  Me:setTradeInitiateTipUI(tip)
end

function handles:CloseTransactionRequestUI(packet)
  Me:removeTradeInitiateTipUI()
  if packet.type then
    local str = string.format("gui_stop_trade_request_%d", packet.type)
    Me:showCentreTip({tip = str, duration = 2})
  end
end

function handles:CloseTransactionBehavior(packet)
  Me:removeTradeInitiateTipUI()
  UI:closeWnd("g2042Transaction")
  if packet.reason then
    local str = string.format("gui_transaction_close_%d", packet.reason)
    Me:showCentreTip({tip = str, duration = 2})
  end
end

function handles:OpenTransactionUI(packet)
  Me:removeTradeInitiateTipUI()
  UI:openWnd("g2042Transaction", packet.trading)
end

function handles:UpdateTransactionUI(packet)
  UI:getWnd("g2042Transaction"):updateInfo(packet.trading)
  if packet.reason == Define.TransactionEvent.Finish or packet.reason == Define.TransactionEvent.Failed then
    local str = string.format("gui_transaction_close_%d", packet.reason)
    Me:showCentreTip({tip = str, duration = 2})
  end
end

function handles:CloseTransactionUI(packet)
  UI:closeWnd("g2042Transaction")
  if packet.cancelPlayer then
    local str = Lang:toText({
      "gui_cancel_transaction",
      packet.cancelPlayer
    })
    Me:showCentreTip({tip = str, duration = 2})
  end
end

function handles:OnSignInSuccess(packet)
  Lib.emitEvent(Event.EVENT_SIGN_SUCCESS, packet)
end

function handles:InitiateTradeFail(packet)
  Me:showCentreTip({
    tip = "gui_trade_tip_fail",
    duration = 2
  })
end

function handles:OpenInvitePlayerTransportUI(packet)
  Lib.emitEvent(Event.EVENT_OPEN_INVITE_TRANSPORT_UI, packet)
end

function handles:OpenOtherServerInvitePlayerTransportUI(packet)
  Lib.emitEvent(Event.EVENT_OPEN_OTHER_SERVER_INVITE_TRANSPORT_UI, packet)
end

function handles:UpdateLikeNum(packet)
  Lib.emitEvent(Event.EVENT_LIKE_NUM_UPDATE, packet.objID, packet.newNum)
end

function handles:ShowDailyGoldCoinTurntable()
  Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.GoldCoinTurntable, 1)
end

function handles:ShowTurntableRewardDialog(packet)
  if packet and packet.hit then
    UI:getWnd("turntableRewardDialog"):onShow(true, Define.TurntableType.DailyGoldCoin, packet.hit)
    if UI:isOpen("dailyGoldCoinTurntable") then
      UI:getWnd("dailyGoldCoinTurntable"):onShow(true)
    end
  end
end

function handles:UpdatePrivilegeInfo(packet)
  if packet and packet.privilegeName == "privilege_gold" and UI:isOpen("dailyGoldCoinTurntable") then
    UI:getWnd("dailyGoldCoinTurntable"):onShow(true)
  end
end

function handles:TriggerRecommendShop(packet)
  Me:showRecommendShop(packet.recommendType, packet.triggerType)
end

function handles:ClientUpdateStars(packet)
  self:tryRefreshStars(packet.stars)
end

function handles:SyncBodyMesh(packet)
  Me.outBodyMesh = packet.bodyMesh
end

function handles:ExecuteStepEndFunc(packet)
  NewbieClient.ExecuteStepEndFunc(packet.step)
end

function handles:worldCommonTips(packet)
  print("ttttttttttttttttttttttt", Lib.v2s(packet))
  if (packet.msgInfo[1] == "tip_party_new_egg" or packet.msgInfo[1] == "ui_create_a_party") and not Me:canJoinParty() then
    return
  end
  local msg = Lang:toText(packet.msgInfo)
  UI:getWnd("pokemonWorldTips"):onShow(true)
  UI:getWnd("pokemonWorldTips"):pushWorldCommonTips(msg, packet)
  local msgPack = {
    event = packet.event,
    args = packet.params
  }
  Plugins.CallTargetPluginFunc("platform_chat", "systemMsgOne", Me, msg, msgPack)
end

function handles:UpdateOutsideDoorData(packet)
  Me:setCacheOutHousePosition(packet.pos)
end

function handles:OvenUse(packet)
  local entity = World.CurWorld:getEntity(packet.objID)
  if entity and entity:isValid() then
    if packet.isAdd then
      entity:addClientBuff(packet.buff)
    else
      entity:removeClientTypeBuff("fullName", packet.buff)
    end
  end
end

function handles:ShowOvenCentreTip(packet)
  local pizzaName
  if packet.pizzaName then
    pizzaName = Lang:toText(packet.pizzaName)
  end
  Me:showCentreTip({
    tip = Lang:toText({
      packet.textKey,
      pizzaName
    }),
    duration = packet.time
  })
end

function handles:ShowCenterTip(packet)
  UI:openWnd("centerTip", packet.args)
end

function handles:OpenCPInviteUI(packet)
  Me:showCommonDialog({
    leftText = "cancel",
    rightText = "sure",
    titleText = "gui_common_dialog_title",
    msgText = "gui_dialog_invite_tips",
    msgParams = table.pack(packet.userName),
    countDownTime = 200,
    hideCountDownText = true
  }, function(isSure)
    if isSure then
      Me:sendPacket({
        pid = "AgreeCP",
        cpData = {
          userId = packet.inviter
        }
      })
    end
  end)
end

function handles:ShowCPCentreTip(packet)
  Me:showCentreTip({
    tip = Lang:toText(packet.textKey),
    duration = packet.time
  })
end

function handles:GetCardDataSuccess(packet)
  local friendCPDataList = Me:data("main").friendCPDataList or {}
  friendCPDataList[packet.userId] = packet.cardData
  Lib.emitEvent(Event.EVENT_GET_CARD_DATA_BY_USERID_SUCCESS, packet)
  Lib.emitEvent(Event.EVENT_UPDATE_FRIEND_CP_DATA)
end

function handles:RemoveCP(packet)
  Lib.emitEvent(Event.EVENT_CARD_REMOVE_CP, packet.userIds)
  if packet.showTipsUserId == Me.platformUserId then
    Me:showCentreTip({
      tip = Lang:toText("gui_remove_cp_tips"),
      duration = 2
    })
  end
  local friendCPDataList = Me:data("main").friendCPDataList or {}
  for _, id in pairs(packet.userIds) do
    friendCPDataList[id] = nil
  end
  Lib.emitEvent(Event.EVENT_UPDATE_FRIEND_CP_DATA)
end

function handles:AddCPSuccess(packet)
  Lib.emitEvent(Event.EVENT_CARD_ADD_CP_SUCCESS, packet)
end

function handles:GetFriendCPDataListSuccess(packet)
  local friendCPDataList = Me:data("main").friendCPDataList or {}
  for userId, data in pairs(packet.friendCPData or {}) do
    friendCPDataList[userId] = data
  end
  Me:data("main").friendCPDataList = friendCPDataList
  Lib.emitEvent(Event.EVENT_UPDATE_FRIEND_CP_DATA)
end

function handles:CardDeletePhotoSuccess(packet)
  Me:showCentreTip({
    tip = Lang:toText("gui_card_delete_photo_tips"),
    duration = 2
  })
  Lib.emitEvent(Event.EVENT_REFRESH_PHOTO, packet)
end

function handles:CardTopPhotoSuccess(packet)
  Lib.emitEvent(Event.EVENT_REFRESH_PHOTO, packet)
end

function handles:BuyPetSuccess(packet)
  local pets = packet.pets
  if not pets or not pets[1] then
    return
  end
  if not self.curTenDialogList then
    self.curTenDialogList = {}
  end
  if not Me.inShowPetHatchingDialog then
    local petId = pets[1].petId
    self.inShowPetHatchingDialog = true
    UI:openWnd("petHatchingDialog", {
      notHatchPet = true,
      shopDisplay = {
        name = "gui.limit.time.activity.title"
      },
      petId = petId
    })
    table.remove(pets, 1)
  end
  for _, v in pairs(pets) do
    table.insert(self.curTenDialogList, {
      petId = v.petId
    })
  end
end
