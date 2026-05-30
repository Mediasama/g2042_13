local Player = _ENV.Player

function Player:playLimitedTimeDraw(params)
  if self.inPlayLimitedTimeDraw then
    return
  end
  if not (params and params.luckyDrawType and params.id) or not params.price then
    return
  end
  local freeCount = Me:getFreeLimitDrawCount()
  if params.luckyDrawType == Define.LUCKY_DRAW_TYPE.SINGLE and 0 < freeCount then
    self.inPlayLimitedTimeDraw = true
    Me:sendPacket({
      pid = "PlayLimitedTimeDraw",
      params = params
    })
    return
  elseif params.luckyDrawType == Define.LUCKY_DRAW_TYPE.TEN and 10 <= freeCount then
    self.inPlayLimitedTimeDraw = true
    Me:sendPacket({
      pid = "PlayLimitedTimeDraw",
      params = params
    })
    return
  end
  if not Lib.checkMoney(Me, 0, params.price, true) then
    LimitedTimeActivityGameMgr:showBuyFailTip()
    return
  end
  if not LimitedTimeActivityGameMgr:checkDrawContent(params.luckyDrawType) then
    return
  end
  self.inPlayLimitedTimeDraw = true
  Me:sendPacket({
    pid = "PlayLimitedTimeDraw",
    params = params
  })
end
