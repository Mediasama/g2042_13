local debugPort = require("common.debugport")
local self = AsyncProcess
local allPartyListApi = "/gameaide/api/v1/inner/game/party/list/{gameId}"
local createPartyApi = "/gameaide/api/v1/inner/game/party/create"
local giveLoveApi = "/gameaide/api/v1/inner/game/party/like"
local loveNumApi = "/gameaide/api/v1/inner/game/party/like/{gameId}/{userId}"
local getPartyInfo = "/gameaide/api/v1/inner/game/party/get"
local friendPartyListApi = "/gameaide/api/v1/inner/friend/game/party/list/{gameId}/{userId}"
local getFreeCreateApi = "/gameaide/api/v1/inner/game/party/freeTime/{gameId}/{userId}"
local applyPartyApi = "/gameaide/api/v1/inner/game/party/update"
local addPlayerApi = "/gameaide/api/v1/inner/game/party/add"
local reducePlayerApi = "/gameaide/api/v1/inner/game/party/reduce"
local gameName = World.GameName

function AsyncProcess.createParty(player, data, callback)
  local url = self.ServerHttpHost .. createPartyApi
  UserInfoCache.LoadCacheByUserIds({
    player.platformUserId
  }, function()
    local selfInfo = UserInfoCache.GetCache(player.platformUserId)
    local body = {
      currency = data.currency,
      gameId = gameName,
      maxPlayerNum = data.maxPlayerNum,
      partyDesc = tostring(data.partyDesc) .. "_" .. selfInfo.language .. "_" .. os.time(),
      partyName = tostring(data.partyName),
      quantity = data.quantity,
      time = data.time,
      userId = data.userId,
      userName = data.name,
      likeNum = player.getLikeNum and player:getLikeNum() or 0,
      notFreeCount = World.cfg.partySetting.enableFreeCounter and 0 or 1,
      engineVersion = tonumber(debugPort.engineVersion),
      gameCashCoupon = player:getCurrency("gameCashCoupon", true).count,
      gameType = gameName
    }
    print("--------body--------", Lib.v2s(body))
    self.HttpRequest("POST", url, {}, callback, body)
  end)
end

function AsyncProcess.GetPartyInfo(target, callback)
  local url = self.ServerHttpHost .. getPartyInfo
  local params = {
    {"gameId", gameName},
    {
      "searchStr",
      tostring(target)
    }
  }
  print("get party infooooooooooooooo", Lib.v2s(target))
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.getFriendPartyInfo(userId, callback)
  local url = self.ServerHttpHost .. friendPartyListApi
  url = string.gsub(url, "{gameId}", gameName)
  url = string.gsub(url, "{userId}", tostring(userId))
  local params = {
    {"gameId", gameName},
    {"userId", userId}
  }
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.getPartyListByListType(listType, callback)
  local url = self.ServerHttpHost .. allPartyListApi
  url = string.gsub(url, "{gameId}", gameName)
  local params = {
    {"type", listType},
    {"gameId", gameName}
  }
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.getPartyListByListTypeAndPage(listType, pageNo, pageSize, callback)
  local url = self.ServerHttpHost .. allPartyListApi
  url = string.gsub(url, "{gameId}", gameName)
  local params = {
    {"type", listType},
    {"gameId", gameName},
    {"pageNo", pageNo},
    {"pageSize", pageSize}
  }
  print("gettttttttttt", url, Lib.v2s(params))
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.giveLove(userId, targetId, callback)
  local url = self.ServerHttpHost .. giveLoveApi
  local params = {
    {
      "targetUserId",
      targetId
    },
    {"userId", userId},
    {"gameId", gameName}
  }
  self.HttpRequest("POST", url, params, callback)
end

function AsyncProcess.getLoveNum(targetId, callback)
  local url = self.ServerHttpHost .. loveNumApi
  url = string.gsub(url, "{gameId}", gameName)
  url = string.gsub(url, "{userId}", tostring(targetId))
  local params = {
    {
      "userId",
      tostring(targetId)
    },
    {"gameId", gameName}
  }
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.getCreateFreePartyCount(userId, callback)
  local url = self.ServerHttpHost .. getFreeCreateApi
  url = string.gsub(url, "{gameId}", gameName)
  url = string.gsub(url, "{userId}", tostring(userId))
  local params = {
    {
      "userId",
      tostring(userId)
    },
    {"gameId", gameName}
  }
  self.HttpRequest("GET", url, params, callback)
end

function AsyncProcess.applyParty(userId, partyName, partyDesc, callback)
  local url = self.ServerHttpHost .. applyPartyApi
  local body = {
    partyDesc = tostring(partyDesc),
    partyName = tostring(partyName),
    userId = userId,
    gameId = gameName
  }
  self.HttpRequest("POST", url, {}, callback, body)
end

function AsyncProcess.partyAddPlayer(userId, targetUserId, callback)
  local path = self.ServerHttpHost .. addPlayerApi
  local params = {
    {
      "targetUserId",
      targetUserId
    },
    {"userId", userId},
    {"gameId", gameName}
  }
  self.HttpRequest("POST", path, params, callback)
end

function AsyncProcess.partyReducePlayer(userId, targetUserId, callback)
  local path = self.ServerHttpHost .. reducePlayerApi
  local params = {
    {
      "targetUserId",
      targetUserId
    },
    {"userId", userId},
    {"gameId", gameName}
  }
  self.HttpRequest("POST", path, params, callback)
end

function AsyncProcess.partyEndByMaster(userId, callback)
  local path = self.ServerHttpHost .. "/gameaide/api/v1/inner/game/party/close"
  local params = {
    {"userId", userId},
    {"gameId", gameName}
  }
  self.HttpRequest("POST", path, params, callback)
end
