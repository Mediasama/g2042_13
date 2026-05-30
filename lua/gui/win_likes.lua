local WinLikes = M

function WinLikes:init()
  WinBase.init(self, "Likes.json")
  self:initUI()
  self:initEvent()
end

function WinLikes:initUI()
  self.imgBG = self:child("LikesBG")
  self.imgTitleBG = self:child("TitleBG")
  self.txtTitle = self:child("Title")
  self.imgLikesSumBG = self:child("LikesSumBG")
  self.imgLikesIcon = self:child("LikesIcon")
  self.txtLikesSum = self:child("LikesSum")
  self.imgVisitorsBG = self:child("VisitorsBG")
  self.txtVisitorsTitle = self:child("VisitorsTitle")
  self.imgVisitorsSumBG = self:child("VisitorsSumBG")
  self.imgVisitorsIcon = self:child("VisitorsIcon")
  self.txtVisitorsSum = self:child("VisitorsSum")
  self.lytLikesEffect = self:child("Likes-Effect")
end

function WinLikes:initEvent()
end

function WinLikes:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_LIKE_NUM_UPDATE, function(objID, num)
    if objID == self.entity.objID then
      self.txtLikesSum:SetText(string.format("%03d", num))
    end
  end)
end

function WinLikes:initView()
  self.txtTitle:SetText(Lang:toText("gui_lang_like"))
  self.txtVisitorsTitle:SetText(Lang:toText("gui_lang_visitors"))
  Me:sendPacket({
    pid = "getLikeData",
    objID = self.objID
  }, function(ret)
    if not ret then
      return
    end
    self.txtLikesSum:SetText(string.format("%03d", ret.like or 0))
    self.txtVisitorsSum:SetText(string.format("%03d", ret.guest or 0))
  end)
end

function _ENV:initSomeData()
  for _, fun in pairs(self._allEvent or {}) do
    fun()
  end
  for _, timer in pairs(self._timer or {}) do
    if timer then
      timer()
    end
  end
  self._allEvent = {}
  self._timer = {}
end

function WinLikes:onOpen(_, objID)
  self.uiSoundId = Me:playSound(World.cfg.openLikeUi)
  initSomeData(self)
  self.objID = objID
  self.entity = World.CurWorld:getEntity(objID)
  if not self.entity then
    UI:closeWnd(self)
    return
  end
  self:subscribeEvent()
  self:initView()
  self.lytLikesEffect:addUIShowEffects1(self.imgBG, self._timer, true, nil, "g2042_ui_dianzhan.effect")
end

function WinLikes:triggerUiClose(fun)
  initSomeData(self)
  self.lytLikesEffect:addUIShowEffects1(self.imgBG, self._timer, false, function()
    fun()
  end, "g2042_ui_dianzhan_01.effect")
end

function WinLikes:onClose()
  self.uiSoundId = Me:playSound(World.cfg.closeLikeUi)
  initSomeData(self)
end

return WinLikes
