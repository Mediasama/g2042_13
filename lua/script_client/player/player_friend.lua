function Player:isFriendShip(platformUserId)
  return FriendManager.friendsMap[platformUserId]
end

function Player:tryInitFriends()
  if not self.loadFriends or not self.loadDef then
    return
  end
  self:initFriends()
end

function Player:initFriends()
  local friends = FriendManager.friends
  local friendMap = {}
  for _, id in pairs(friends) do
    friendMap[tostring(id)] = true
  end
  self.initFriends = true
  if self:getFirstInit() then
    self:setFirstInit(false)
    self:setFriends(friendMap)
  else
    self:updateFriends(friendMap)
  end
  UI:getWnd("friend")
end

function Player:updateFriends(data)
  if not self.initFriends then
    return
  end
  local curFriend = Me:getFriends()
  local newFriends = {}
  local new = 0
  for id, status in pairs(data) do
    if not curFriend[tostring(id)] then
      new = new + 1
      newFriends[tostring(id)] = true
    end
  end
  if 0 < new then
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.FriendNew, new)
  end
  self:setFriends(data)
  return newFriends
end
