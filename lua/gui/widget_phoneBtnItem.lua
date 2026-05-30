local widget_base = require("ui.widget.widget_base")
local WidgetBtnItem = Lib.derive(widget_base)

function WidgetBtnItem:init()
  widget_base.init(self, "PhoneBtnItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function WidgetBtnItem:initUI()
  self.btnBtn = self:child("BtnItem-Btn")
  self.txtBtnName = self:child("BtnItem-Name")
  self.imgEffectIcon = self:child("BtnItem-EffectIcon")
  self.imgNewEffectIcon = self:child("BtnItem-NewEffectIcon")
  self.imgBtnIcon = self:child("BtnItem-BtnIcon")
  self.touchCallBack = nil
  self.txtBtnName:SetVisible(false)
end

function WidgetBtnItem:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnBtn, UIEvent.EventButtonClick, function()
    if self.touchCallBack then
      local checkCanTouch = self.data and self.data.checkCanTouch
      if checkCanTouch and not Lib.canMeetTheCondition(Me, nil, checkCanTouch.conditions) then
        Me:showCentreTip({
          tip = "gui_guide_decoration_forbid",
          duration = 2
        })
      else
        self.touchCallBack(self)
      end
    end
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_CHANGE_PHONE_BTN_ICON, function(name, normalIcon, pushedIcon)
    if self.name == name then
      self.btnBtn:SetNormalImage(normalIcon)
      self.btnBtn:SetPushedImage(pushedIcon and pushedIcon or normalIcon)
    end
  end)
end

function WidgetBtnItem:initRedNodeShow(name)
  if name == "pet" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.PetBag)
  elseif name == "signIn" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.SignIn, Define.RD_KEY.PhoneBtn)
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.SignIn, Me:getSignInState() and 1 or 0)
  elseif name == "synthetic" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.Synthetic, Define.RD_KEY.PhoneBtn, {isShowNumber = false})
    Plugins.CallPluginFunc("resetRedDotState", Define.RD_KEY.Synthetic, Me:getCanSyntheticState() and 1 or 0)
  elseif name == "dailyTurntable" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.GoldCoinTurntable, Define.RD_KEY.PhoneBtn)
    if not Me:getIsFinishGuide() then
      self:root():SetVisible(false)
      return
    end
  elseif name == "friend" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.Friend)
  elseif name == "limitTimeActivity" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.LimitTimeActivity, nil, {
      isShowNumber = false,
      customImage = "set:limited_time_activity.json image:img_0_red_dot"
    })
    LimitedTimeActivityGameMgr:refreshLimitedTimeActivityBtnRedDot()
  elseif name == "limitTimeCombined" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.LimitTimeCombined, nil, {
      isShowNumber = false,
      customImage = "set:limited_time_activity.json image:img_0_red_dot"
    })
    LimitedTimeActivityGameMgr:refreshLimitedTimeCombinedBtnRedDot()
  elseif name == "LimitTimeSignal" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.LimitTimeSignal, nil, {
      isShowNumber = false,
      customImage = "set:limited_time_activity.json image:img_0_red_dot"
    })
    LimitedTimeActivityGameMgr:refreshLimitedTimeSignalBtnRedDot()
  elseif name == "subscribeVip" then
    Plugins.CallPluginFunc("redDotBuild", self.btnBtn, Define.RD_KEY.SubscribeVip, nil, {
      isShowNumber = false,
      customImage = "set:limited_time_activity.json image:img_0_red_dot"
    })
  end
end

function WidgetBtnItem:onDataChanged(name)
  local data = Me:getPhoneBtnUIData(name)
  if not data then
    Lib.LogError("btnItem: [", name, "] not found !!!")
    return
  end
  self.btnBtn:SetName("phoneBtnItem_" .. name)
  if not self.initRedNode then
    self:initRedNodeShow(name)
    self.initRedNode = true
  end
  self.name = data.name
  self.data = data
  self.touchCallBack = data.touchCallBack
  if data.btnDisplayName then
    self.txtBtnName:SetVisible(true)
    self.txtBtnName:SetText(Lang:toText(data.btnDisplayName))
  else
    self.txtBtnName:SetVisible(false)
  end
  if name == "limitTimeActivity" or name == "limitTimeCombined" or name == "LimitTimeSignal" then
    local showList = UI:filterPhoneShowBtn(World.cfg.mainSystemBtnList or {})
    local canShow = false
    for _, curName in pairs(showList) do
      if self.name == curName then
        canShow = true
      end
    end
    self:root():SetVisible(canShow)
  end
  if data.pushedIcon and data.pushedIcon ~= "" then
    self.btnBtn:SetNormalImage(data.normalIcon)
    self.btnBtn:SetPushedImage(data.pushedIcon)
    self.imgBtnIcon:SetImage("")
  else
    self.btnBtn:SetNormalImage("")
    self.btnBtn:SetPushedImage("")
    self.imgBtnIcon:SetImage(data.normalIcon)
    if data.iconSizeX and data.iconSizeY then
      self.imgBtnIcon:SetArea({0, 0}, {0, 0}, {
        0,
        data.iconSizeX
      }, {
        0,
        data.iconSizeY
      })
    end
  end
  if data.effectName and data.effectName ~= "" then
    self.imgEffectIcon:SetVisible(true)
    self.imgEffectIcon:UnprepareEffect()
    self.imgEffectIcon:SetEffectName(data.effectName)
    if data.effectArea then
      local x = data.effectArea.x or {0, 0}
      local y = data.effectArea.y or {-0.5, 0}
      local w = data.effectArea.w or {1, 0}
      local h = data.effectArea.h or {1, 0}
      self.imgEffectIcon:SetArea({
        x[1],
        x[2]
      }, {
        y[1],
        y[2]
      }, {
        w[1],
        w[2]
      }, {
        h[1],
        h[2]
      })
    end
    if data.effectScale then
      self.imgEffectIcon:SetEffectScale(Lib.v2(data.effectScale.x, data.effectScale.y))
    end
  else
    self.imgEffectIcon:SetVisible(false)
  end
end

function WidgetBtnItem:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetBtnItem
