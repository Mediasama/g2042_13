local handles = T(Player, "PackageHandlers")

function handles:RequestChangeParty(packet)
  print("------RequestChangeParty--------", Lib.v2s(packet))
end

function handles:backPartyList(packet)
  if packet.listType == Define.PartyListType.friend then
    Lib.emitEvent(Event.EVENT_CLIENT_PARTY_LIST_DATA, packet.listType, packet.data)
  else
    Lib.emitEvent(Event.EVENT_CLIENT_PARTY_LIST_DATA, packet.listType, packet.data.data)
  end
end

function handles:syncNotifyParty(packet)
  local content = packet.content
  if not (content and content.userId) or not content.name then
    print("notify returnnnnnnnnnnnnnn ", Lib.v2s(content))
    return
  end
  UI:getWnd("main"):showNotifyParty(content)
  Lib.emitEvent(Event.EVENT_CLIENT_PARTY_CREATE_SUCCESS, content)
end

function handles:giveLoveFeedback(packet)
  local str = "gui_give_love_fail"
  if packet.feedback == 1 then
    str = "gui_give_love_success"
  elseif packet.feedback == 999 then
    str = "ui_inability_give_love"
  end
  local amg = {tip = str, duration = 2}
  Me:showCentreTip(amg)
end

function handles:joinPartyFail(packet)
  Lib.emitEvent(Event.EVENT_CLIENT_PARTY_JOIN_RESULT, false)
  local amg = {
    tip = string.format("gui_join_party_fail_%d", packet.failType),
    duration = 2
  }
  Me:showCentreTip(amg)
end

function handles:createPartyFailTip(packet)
  Lib.emitEvent(Event.EVENT_CLIENT_PARTY_JOIN_RESULT, false)
  local amg = {
    tip = string.format("ui_create_party_fail_%d", packet.tipType),
    duration = 2
  }
  Me:showCentreTip(amg)
end

function handles:partyDecRevisedFeedback(packet)
  if packet.feedback == 1 then
    Lib.emitEvent(Event.EVENT_CLIENT_PARTY_SETTING_SUCCESS)
  end
end

function handles:showAbnormalExitPrompt(packet)
  local str = string.format("ui_abnormal_exit_%d", packet.prompt)
  UI:openWnd("commonDialog"):initView({
    content = Lang:toText(str),
    contentCenter = true,
    txtTitle = Lang:toText("gui_tip"),
    hideClose = true,
    leftCb = function()
    end,
    rightCb = function()
    end
  })
end

function handles:backFindPartyInfo(packet)
  Lib.emitEvent(Event.EVENT_CLIENT_PARTY_SEARCH_RESULT, packet)
end

function handles:SendPartyPlayersInfo(packet)
  Lib.emitEvent(Event.EVENT_CLIENT_PARTY_PLAYERS_DATA, packet.data)
end
