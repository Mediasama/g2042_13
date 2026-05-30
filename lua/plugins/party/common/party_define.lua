Define.CreatePartyType = {FREE = 1, NOT_FREE = 2}
Define.CREATE_PARTY_FAIL = {
  IN_MY_PARTY = 1,
  NOT_INFO = 2,
  API_ERROR = 3
}
Define.JOIN_FAIL_TYPE = {
  PLAYER_MAX = 1,
  OVER = 2,
  ERROR = 3
}
Define.ABNORMAL_EXIT_PROMPT = {
  NOT_ABNORMAL = 0,
  EXPEL = 1,
  PARTY_OVER = 2
}
Define.Money = {Diamond = 0, Gold = 3}
Define.PartyListType = {
  newest = 0,
  playerNum = 1,
  LoveNum = 2,
  friend = 3,
  search = 4
}
if World.isClient then
  Event.register("EVENT_CLIENT_PARTY_LIST_DATA")
  Event.register("EVENT_CLIENT_PARTY_SEARCH_RESULT")
  Event.register("EVENT_CLIENT_PARTY_CREATE_SUCCESS")
  Event.register("EVENT_CLIENT_PARTY_SETTING_SUCCESS")
  Event.register("EVENT_CLIENT_PARTY_JOIN_RESULT")
  Event.register("EVENT_PARTY_ITEM_CLICK")
  Event.register("EVENT_CLIENT_PARTY_PLAYERS_DATA")
  Event.register("EVENT_UPDATE_PARTY_MASTER_USER")
end
