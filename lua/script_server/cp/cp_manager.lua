function CPManager:init()
end

function CPManager:showCPInvite(player, packet)
  local targetId = packet.userId
  AsyncProcess.GetPlayerGameSpecialData({targetId}, function(data)
    if player and not player:isValid() then
      return
    end
    local cardData = data[1].data.cardData or {}
    if cardData.cpData then
      player:sendPacket({
        pid = "ShowCPCentreTip",
        textKey = "gui_can_not_invite_cp",
        time = 2
      })
      return
    end
    self:sendInvite(player, targetId)
  end)
end

function CPManager:sendInvite(player, targetId)
  player:sendPacket({
    pid = "ShowCPCentreTip",
    textKey = "gui_send_invite_cp_tips",
    time = 2
  })
  local target = Game.GetPlayerByUserId(targetId)
  if target and target:isValid() then
    target:sendPacket({
      pid = "OpenCPInviteUI",
      inviter = player.platformUserId,
      userName = player.name
    })
  end
end

function CPManager:setPlayerCPData(player, packet)
  local cpData = packet.cpData
  if cpData then
    local cpUserId = cpData.userId
    if cpUserId then
      AsyncProcess.GetPlayerGameSpecialData({
        player.platformUserId,
        cpData.userId
      }, function(data)
        for _, v in pairs(data) do
          local cardData = v.data.cardData or {}
          if v.userId == player.platformUserId then
            cardData.cpData = cpData
            local cp = Game.GetPlayerByUserId(cpUserId)
            if cp then
              cardData.cpData.name = cp.name
            end
          elseif v.userId == cpData.userId then
            cardData.cpData = {
              userId = player.platformUserId,
              name = player.name
            }
          end
          v.data.cardData = cardData
        end
        for _, v in pairs(data) do
          AsyncProcess.SavePlayerGameSpecialData(v.userId, v.data, function()
            local sendTarget
            if v.userId == player.platformUserId then
              sendTarget = player
            elseif v.userId == cpUserId then
              sendTarget = Game.GetPlayerByUserId(cpUserId)
            end
            if sendTarget and sendTarget:isValid() then
              local cardData = v.data.cardData
              local cpCardData = {}
              for _, dbData in pairs(data) do
                if dbData.userId ~= v.userId then
                  cpCardData = dbData.data.cardData
                  break
                end
              end
              sendTarget:setCardData(cardData)
              sendTarget:sendPacket({
                pid = "AddCPSuccess",
                userId = v.userId,
                cardData = cardData,
                cpUserId = cardData.cpData.userId,
                cpCardData = cpCardData
              })
              local entity = World.CurWorld:getEntity(sendTarget.objID)
              if entity then
                entity:setHeadText(0, -1, {
                  "gui_head_cp_tips",
                  cardData.cpData.name
                }, true)
              end
            end
          end)
        end
      end)
    end
    local targetInfo = Game.GetPlayerByUserId(cpData.userId)
    local meInfo = Game.GetPlayerByUserId(player.platformUserId)
    if targetInfo and meInfo then
      player:sendTopWorldCommonTips({
        "gui_become_cp_tips",
        targetInfo.name,
        meInfo.name
      })
    end
  end
end

function CPManager:removePlayerCPData(player)
  local cardData = player:getCardData() or {}
  local cpData = cardData.cpData
  local cpUserId
  if cpData then
    cpUserId = cpData.userId
  end
  if cpUserId then
    AsyncProcess.GetPlayerGameSpecialData({
      player.platformUserId,
      cpUserId
    }, function(data)
      for _, v in pairs(data) do
        local cardData = v.data.cardData or {}
        cardData.cpData = nil
        v.data.cardData = cardData
        AsyncProcess.SavePlayerGameSpecialData(v.userId, v.data, function()
          local sendTarget
          if v.userId == player.platformUserId then
            sendTarget = player
          elseif v.userId == cpUserId then
            sendTarget = Game.GetPlayerByUserId(cpUserId)
          end
          if sendTarget and sendTarget:isValid() then
            sendTarget:setCardData(cardData)
            sendTarget:sendPacket({
              pid = "RemoveCP",
              userIds = {
                cpUserId,
                player.platformUserId
              },
              showTipsUserId = player.platformUserId
            })
            local entity = World.CurWorld:getEntity(sendTarget.objID)
            if entity then
              entity:setHeadText(0, -1, "")
            end
          end
        end)
      end
    end)
  end
end

function CPManager:initPlayerCPData(player)
  AsyncProcess.GetPlayerGameSpecialData({
    player.platformUserId
  }, function(data)
    if player and not player:isValid() then
      return
    end
    local cardData = data[1].data.cardData or {}
    local petId = player:getCurCarryPetId()
    local petData = player:getPetDataById(petId)
    if petData then
      cardData.petData = {
        cfgId = petData.cfgId,
        level = petData.level
      }
    elseif cardData.petData then
      cardData.petData = nil
    end
    cardData.likeNum = player:getLikeNum()
    data[1].data.cardData = cardData
    player:setCardData(cardData)
    local entity = World.CurWorld:getEntity(player.objID)
    if entity and cardData and cardData.cpData and cardData.cpData.name then
      entity:setHeadText(0, -1, {
        "gui_head_cp_tips",
        cardData.cpData.name
      }, true)
    end
    AsyncProcess.SavePlayerGameSpecialData(player.platformUserId, data[1].data)
  end)
end

function CPManager:getCardDataByUserId(player, userId)
  if not userId then
    return
  end
  AsyncProcess.GetPlayerGameSpecialData({userId}, function(data1)
    if player and not player:isValid() then
      return
    end
    local cardData1 = data1[1].data.cardData or {}
    local userPlayer = Game.GetPlayerByUserId(userId)
    if userPlayer and userPlayer:isValid() then
      cardData1.likeNum = userPlayer:getLikeNum()
    end
    player:sendPacket({
      pid = "GetCardDataSuccess",
      cardData = cardData1,
      userId = userId
    })
    if cardData1.cpData and cardData1.cpData.userId then
      AsyncProcess.GetPlayerGameSpecialData({
        cardData1.cpData.userId
      }, function(data2)
        if player and not player:isValid() then
          return
        end
        local cardData2 = data2[1].data.cardData or {}
        player:sendPacket({
          pid = "GetCardDataSuccess",
          cardData = cardData2,
          userId = cardData1.cpData.userId
        })
      end)
    end
  end)
end

function CPManager:updateCardData(player)
  local cardData = player:getCardData() or {}
  local petId = player:getCurCarryPetId()
  local petData = player:getPetDataById(petId)
  local platformUserId = player.platformUserId
  if petData then
    cardData.petData = {
      cfgId = petData.cfgId,
      level = petData.level
    }
  elseif cardData.petData then
    cardData.petData = nil
  end
  cardData.likeNum = player:getLikeNum()
  AsyncProcess.GetPlayerGameSpecialData({platformUserId}, function(data)
    data[1].data.cardData = cardData
    AsyncProcess.SavePlayerGameSpecialData(platformUserId, data[1].data)
  end)
end

function CPManager:saveCardAutograph(player, msg)
  AsyncProcess.GetPlayerGameSpecialData({
    player.platformUserId
  }, function(data)
    if player and not player:isValid() then
      return
    end
    local cardData = data[1].data.cardData or {}
    cardData.autograph = msg
    data[1].data.cardData = cardData
    player:setCardData(cardData)
    AsyncProcess.SavePlayerGameSpecialData(player.platformUserId, data[1].data)
  end)
end

function CPManager:giveLikeByCard(player, targetId)
  local target = Game.GetPlayerByUserId(targetId)
  if not target or not target:isValid() then
    player:sendPacket({
      pid = "ShowCPCentreTip",
      textKey = "gui_player_not_in_the_room",
      time = 2
    })
    return false
  end
  if player:checkCanLike(target.platformUserId) then
    player:recordLike(target.platformUserId)
    local newNum = target:incrLikeNum()
    player:sendPacket({
      pid = "UpdateLikeNum",
      objID = target.objID,
      newNum = newNum
    })
    target:sendPacket({
      pid = "UpdateLikeNum",
      objID = target.objID,
      newNum = newNum
    })
    return true
  end
  return false
end

function CPManager:getFriendCPDataByList(player, userIds)
  if userIds and 0 < #userIds then
    AsyncProcess.GetPlayerGameSpecialData(userIds, function(data)
      if player and not player:isValid() then
        return
      end
      local friendCPData = {}
      for _, v in pairs(data) do
        friendCPData[v.userId] = v.data.cardData
      end
      player:sendPacket({
        pid = "GetFriendCPDataListSuccess",
        friendCPData = friendCPData
      })
    end)
  end
end

function CPManager:AddPhoto(player, photoUrl)
  local cardData = player:getCardData() or {}
  local photoList = cardData.photoList
  if photoList == nil then
    photoList = {}
    cardData.photoList = photoList
  end
  if #photoList >= World.cfg.maxPhotoCount then
    return
  end
  table.insert(photoList, 1, photoUrl)
  player:setCardData(cardData)
  AsyncProcess.GetPlayerGameSpecialData({
    player.platformUserId
  }, function(data)
    if player and not player:isValid() then
      return
    end
    data[1].data.cardData = cardData
    AsyncProcess.SavePlayerGameSpecialData(player.platformUserId, data[1].data)
    player:sendPacket({
      pid = "ShowCPCentreTip",
      textKey = "gui_card_save_photo_tips",
      time = 2
    })
  end)
end

function CPManager:DeletePhoto(player, deleteList)
  if deleteList == nil or #deleteList == 0 then
    return
  end
  local cardData = player:getCardData() or {}
  local photoList = cardData.photoList or {}
  for _, index in pairs(deleteList) do
    photoList[index] = false
  end
  local newPhotoList = {}
  for _, url in ipairs(photoList) do
    if url then
      table.insert(newPhotoList, url)
    end
  end
  cardData.photoList = newPhotoList
  player:setCardData(cardData)
  AsyncProcess.GetPlayerGameSpecialData({
    player.platformUserId
  }, function(data)
    if player and not player:isValid() then
      return
    end
    data[1].data.cardData = cardData
    AsyncProcess.SavePlayerGameSpecialData(player.platformUserId, data[1].data)
    player:sendPacket({
      pid = "CardDeletePhotoSuccess",
      cardData = cardData
    })
  end)
end

function CPManager:TopPhoto(player, topIndex)
  local cardData = player:getCardData() or {}
  local photoList = cardData.photoList or {}
  local url = table.remove(photoList, topIndex)
  table.insert(photoList, 1, url)
  cardData.photoList = photoList
  player:setCardData(cardData)
  AsyncProcess.GetPlayerGameSpecialData({
    player.platformUserId
  }, function(data)
    if player and not player:isValid() then
      return
    end
    data[1].data.cardData = cardData
    AsyncProcess.SavePlayerGameSpecialData(player.platformUserId, data[1].data)
    player:sendPacket({
      pid = "CardTopPhotoSuccess",
      cardData = cardData
    })
  end)
end

return CPManager
