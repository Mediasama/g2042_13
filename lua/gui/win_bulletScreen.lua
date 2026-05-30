local WinBulletScreen = M
local subscribeEvent = require("script_client.event_cache")

function WinBulletScreen:resetUI()
  self.btnOpen:SetVisible(false)
  self:toggleEditCommentUI(false)
end

function WinBulletScreen:refreshBulletScreenContent()
  self.showContent = Lib.copy(self.bulletScreenContent)
end

local function removeAllChildWnd(win)
  local count = win:GetChildCount()
  for i = 1, count do
    local child = win:GetChildByIndex(0)
    win:RemoveChildWindow1(child)
  end
end

function WinBulletScreen:resetBulletScreenValue()
  for _, v in pairs(self.danMaKu or {}) do
    v = nil
  end
  for _, timer in pairs(self.danMaKuTimer or {}) do
    if timer then
      timer()
      timer = nil
    end
  end
  self.newMsg = nil
  self.maxTrackNum = 5
  self.tracks = {}
  self.danMaKu = {}
  self.danMaKuTimer = {}
  self.danMaKuPositionCheck = {}
  for i = 1, self.maxTrackNum do
    self.tracks[i] = {canAdd = true}
  end
end

function WinBulletScreen:closeBulletScreenContent()
  self.showContent = {}
  removeAllChildWnd(self.lytTextContent)
  self:resetBulletScreenValue()
end

function WinBulletScreen:toggleBulletScreenCommentUI(isShow)
  self.lytTextContent:SetVisible(isShow)
  if isShow then
    self.isShow = true
    if self.bulletScreenContent and next(self.bulletScreenContent) then
      self:refreshBulletScreenContent()
    end
  else
    self.isShow = false
    self:closeBulletScreenContent()
  end
end

function WinBulletScreen:toggleEditCommentUI(isShow, status)
  self.lytInput:SetVisible(isShow)
  self.lytTouch:SetVisible(isShow)
  self:updateCommentCountUI()
  self:toggleBulletScreenBtn(Me:getBulletScreenStatus())
end

function WinBulletScreen:init()
  WinBase.init(self, "BulletScreen.json")
  self:initValue()
  self:initUI()
  self:initEvent()
end

function WinBulletScreen:initValue()
  self.messageText = ""
  self.isShow = false
  self.ownerUserID = 0
  self.showContent = {}
  self.bulletScreenContent = {}
  self:resetBulletScreenValue()
end

function WinBulletScreen:initUI()
  self.btnOpen = self:child("BulletScreen-Open")
  self.lytTouch = self:child("BulletScreen-Touch")
  self.lytInput = self:child("BulletScreen-Input")
  self.btnSwitch = self:child("BulletScreen-Switch")
  self.txtOnText = self:child("BulletScreen-On-Text")
  self.txtOffText = self:child("BulletScreen-Off-Text")
  self.lytTextInput = self:child("BulletScreen-Text-Input")
  self.lytTextContent = self:child("BulletScreen-Text-Content")
  self.imgTextInputBg = self:child("BulletScreen-Text-Input-Bg")
  self.btnTextInputSend = self:child("BulletScreen-Text-Input-Send")
  self.editTextInputEditBox = self:child("BulletScreen-Text-Input-Edit-Box")
  self.txtTextInputEditText = self:child("BulletScreen-Text-Input-Edit-Text")
  self.editTextInputEditBox:SetMaxLength(World.cfg.bulletScreenSetting.maxMsgSize or 50)
  self.txtTextInputEditText:SetText(Lang:toText({
    "gui_bullet_screen_input_text",
    3,
    3
  }))
  self:resetUI()
end

function WinBulletScreen:initEvent()
  self:subscribe(self.btnOpen, UIEvent.EventButtonClick, function()
    self:toggleEditCommentUI(true)
    UI:closeWnd("chatMain")
    UI:closeWnd("chatMini")
  end)
  self:subscribe(self.btnSwitch, UIEvent.EventButtonClick, function()
    local status = not Me:getBulletScreenStatus()
    Me:setBulletScreenStatus(status)
    self:toggleBulletScreenBtn(status)
    self:toggleBulletScreenCommentUI(status)
  end)
  self:subscribe(self.btnTextInputSend, UIEvent.EventButtonClick, function()
    if not self:checkCanSend() then
      self:updateCommentCountUI()
      return
    end
    self:sendMessage()
    self:updateCommentCountUI()
  end)
  self:subscribe(self.lytTouch, UIEvent.EventWindowClick, function()
    self:toggleEditCommentUI(false, Me:getBulletScreenStatus())
    UI:openWnd("chatMini")
  end)
  self:subscribe(self.editTextInputEditBox, UIEvent.EventEditTextInput, function(window, trigger)
    self.messageText = string.format(self.editTextInputEditBox:GetPropertyString("Text", ""))
    if trigger == 1 then
      self.txtTextInputEditText:SetText(self.messageText)
    elseif trigger == 0 and self:checkCanSend() then
      self:sendMessage()
    end
  end)
end

function WinBulletScreen:updateCommentCountUI()
  self.messageText = ""
  self.editTextInputEditBox:SetProperty("Text", "")
  local count = Me:getBulletScreenCount(self.ownerUserID)
  local remainingCount = World.cfg.bulletScreenSetting.maxCommentCount - count
  self.txtTextInputEditText:SetText(Lang:toText({
    "gui_bullet_screen_input_text",
    remainingCount,
    World.cfg.bulletScreenSetting.maxCommentCount or 3
  }))
end

function WinBulletScreen:subscribeEvent()
  self._allEvent[#self._allEvent + 1] = subscribeEvent(Event.EVENT_LOAD_WORLD_END, function()
    local mapCfg = Me.map.cfg
    if mapCfg.innerHouseMap then
      if Me.map.id == Me:getHouseObjId("homeMap") then
        self.ownerUserID = Me.platformUserId
        self.btnOpen:SetVisible(false)
      else
        self.btnOpen:SetVisible(true)
        Me:sendPacket({
          pid = "GetHouseOwnerUserID",
          mapID = Me.map.id
        }, function(ownerUserID)
          self.ownerUserID = ownerUserID
          self:updateCommentCountUI()
        end)
      end
      Me:sendPacket({
        pid = "GetBulletScreenData",
        mapID = Me.map.id
      }, function(data)
        self.bulletScreenContent = data
        self:toggleBulletScreenCommentUI(Me:getBulletScreenStatus())
      end)
    else
      self.ownerUserID = 0
      self.bulletScreenContent = {}
      self.btnOpen:SetVisible(false)
      self:toggleEditCommentUI(false)
      self:toggleBulletScreenCommentUI(false)
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_TOGGLE_BULLET_SCENE_UI, function(isShow)
    self:toggleBulletScreenCommentUI(isShow)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_UPDATE_BULLET_SCENE_COMMENT_COUNT, function()
    self:updateCommentCountUI()
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CLEAN_BULLET, function()
    self:toggleBulletScreenCommentUI(false)
    self.bulletScreenContent = {}
  end)
end

function WinBulletScreen:initView(edit)
  if edit then
    self.lytTouch:SetVisible(true)
    self.lytTextInput:SetVisible(true)
    self:updateCommentCountUI()
  end
end

function WinBulletScreen:startDanMaKuTimer(index, trackID)
  local time = 0
  local screenWidth = self.lytTextContent:GetPixelSize().x
  if not self.danMaKu[index] then
    self.danMaKu[index] = UIMgr:new_widget("bulletScreenItem")
    self.danMaKu[index]:SetXPosition({0, screenWidth})
    self.danMaKu[index]:SetYPosition({
      0,
      100 * trackID
    })
    self.lytTextContent:AddChildWindow(self.danMaKu[index])
    self.danMaKuPositionCheck[index] = true
  end
  local str = self.showContent[1]
  local color
  if str == self.newMsg then
    self.newMsg = nil
    color = {
      1.0,
      0.9490196078431372,
      0 / 255,
      1
    }
  end
  table.remove(self.showContent, 1)
  local textLen = self.danMaKu[index]:invoke("updateInfo", str, color)
  self.danMaKuTimer[index] = Me:lightTimer("WinBulletScreen:startDanMaKuTimer", 1, function()
    time = time + (World.cfg.bulletScreenSetting.speed or 5)
    self.danMaKu[index]:SetXPosition({
      0,
      screenWidth - time
    })
    local pos = self.danMaKu[index]:GetXPosition()
    if pos[2] + textLen <= screenWidth * 0.9 and self.danMaKuPositionCheck[index] == true then
      self.tracks[trackID].canAdd = true
      self.danMaKuPositionCheck[index] = nil
    end
    if 0 >= pos[2] + textLen then
      self.lytTextContent:RemoveChildWindow1(self.danMaKu[index])
      self.danMaKu[index] = nil
      return false
    end
    return true
  end)
end

local function checkCanShowComment(self)
  local id = 0
  for i, v in pairs(self.tracks) do
    if v.canAdd then
      id = i
      v.canAdd = false
      break
    end
  end
  return id
end

function WinBulletScreen:startTimer()
  self.timer = Me:lightTimer("WinBulletScreen:startTimer", 1, function()
    if self.isShow and next(self.showContent) then
      local trackID = checkCanShowComment(self)
      if trackID == 0 then
        return true
      end
      local index = #self.danMaKu + 1
      self:startDanMaKuTimer(index, trackID)
    end
    return true
  end)
end

function WinBulletScreen:onOpen(edit)
  self._allEvent = {}
  self:subscribeEvent()
  self:initView(edit)
  self:startTimer()
end

function WinBulletScreen:onClose()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

function WinBulletScreen:toggleBulletScreenBtn(isOn)
  if isOn then
    self.txtOffText:SetVisible(false)
    self.txtOnText:SetVisible(true)
    self.btnSwitch:SetNormalImage(Define.BulletScreenBtnImage.on)
    self.btnSwitch:SetPushedImage(Define.BulletScreenBtnImage.on)
  else
    self.txtOffText:SetVisible(true)
    self.txtOnText:SetVisible(false)
    self.btnSwitch:SetNormalImage(Define.BulletScreenBtnImage.off)
    self.btnSwitch:SetPushedImage(Define.BulletScreenBtnImage.off)
  end
end

function WinBulletScreen:checkCanSend()
  return true
end

function WinBulletScreen:sendMessage()
  local msg = self.messageText
  if not msg or #msg < 1 then
    return
  end
  if Me:getBulletScreenCount(self.ownerUserID) >= World.cfg.bulletScreenSetting.maxCommentCount then
    Me:showCenterTip({
      showTime = 40,
      msg = "gui_bullet_screen_comment_num_limit"
    })
    self:updateCommentCountUI()
    return
  end
  if #msg > World.cfg.bulletScreenSetting.maxInputSize then
    Me:showCenterTip({
      showTime = 40,
      msg = "gui_bullet_screen_word_num_limit"
    })
    self:updateCommentCountUI()
    return
  end
  msg = World.CurWorld:filterWord(msg)
  Me:sendPacket({
    pid = "WriteBulletScreen",
    mapID = Me.map.id,
    msg = msg
  }, function(msgIndex)
    self.newMsg = msg
    table.insert(self.showContent, 1, msg)
    self.bulletScreenContent[msgIndex] = msg
  end)
  self.editTextInputEditBox:SetProperty("Text", "")
  self.messageText = ""
end

return WinBulletScreen
