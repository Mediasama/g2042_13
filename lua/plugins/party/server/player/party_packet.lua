local handles = T(Player, "PackageHandlers")

function handles:JoinTheParty(packet)
  self:joinTheParty(packet.targetId)
end

function handles:EndParty(packet)
  self:tryEndMyParty()
end

function handles:requestPartyListPageInfo(packet)
  if packet.listType == Define.PartyListType.friend then
    self:getFriendPartyList()
  else
    self:updatePartyListPageInfo(packet.listType, packet.pageNo, packet.pageSize)
  end
end

function handles:requestCreateParty(packet)
  self:initiateCreateParty({
    partyName = packet.partyName,
    partyDesc = packet.partyDesc,
    index = packet.index,
    msgTips = "msg",
    createType = packet.createType
  })
end

function handles:requestChangeParty(packet)
  self:onApplyParty({
    partyName = packet.partyName,
    partyDesc = packet.partyDesc
  })
end

function handles:requestPartyByUserIdOrName(packet)
  self:findPartyByUserIdOrName(packet.searchText)
end

function handles:kickOutParty(packet)
  local player = Game.GetPlayerByUserId(packet.userId)
  if player and player:isValid() then
    player:showCommonDialog("KICK_OUT_PARTY", "gui_common_dialog_title", "ui_abnormal_exit_1", {
      countDownTime = 3,
      leftContent = "gui_sell_left_btn_text",
      rightContent = "gui_sell_right_btn_text"
    })
  end
end

function handles:GetPartyPlayersInfo(packet)
  local userIds = {}
  for _, player in pairs(Game.GetAllPlayers()) do
    table.insert(userIds, player.platformUserId)
  end
  UserInfoCache.LoadCacheByUserIds(userIds, function()
    local selfInfo = UserInfoCache.GetCache(self.platformUserId)
    local playerData = {}
    local rankNum = 1
    table.insert(playerData, {
      name = self.name,
      rankNum = rankNum,
      lang = selfInfo.language,
      likeNum = self:getLikeNum(),
      userId = self.platformUserId
    })
    for _, player in pairs(Game.GetAllPlayers()) do
      if player.platformUserId ~= self.platformUserId then
        selfInfo = UserInfoCache.GetCache(player.platformUserId)
        rankNum = rankNum + 1
        table.insert(playerData, {
          name = player.name,
          rankNum = rankNum,
          lang = selfInfo.language,
          likeNum = player:getLikeNum(),
          userId = player.platformUserId
        })
      end
    end
    self:sendPacket({
      pid = "SendPartyPlayersInfo",
      data = playerData
    })
  end)
end
