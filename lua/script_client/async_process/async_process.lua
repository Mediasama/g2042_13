function AsyncProcess.LoadFriend()
  local player = Game.GetPlayerByUserId(Me.platformUserId)
  
  local language = "en_US"
  if player then
    local userCache = UserInfoCache.GetCache(Me.platformUserId)
    language = userCache and userCache.language or "en_US"
  end
  AsyncProcess.ClientGetChatFriendWithGameId(language, Define.chatFriendType.game, 0, 50, function(data)
    FriendManager.ParseFriendData(data)
  end)
end

function AsyncProcess.CardGetPlayerActorInfo(userId, callback)
  AsyncProcess.GetUserDetail(userId, function(userInfo)
    local info = {
      sex = 1,
      nickName = "",
      skin = {}
    }
    if userInfo then
      info.sex = userInfo.sex
      info.nickName = userInfo.nickName
      info.picUrl = userInfo.picUrl
      info.status = userInfo.status
      info.language = userInfo.language
    end
    AsyncProcess.GetUserDecoration(userId, function(data)
      info.skin = data
      callback(info)
    end)
  end)
end
