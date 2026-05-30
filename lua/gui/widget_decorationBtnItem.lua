local widget_base = require("ui.widget.widget_base")
local M = Lib.derive(widget_base)

function M:init()
  widget_base.init(self, "BtnItem.json")
  self._allEvent = {}
  self:initUI()
  self:initEvent()
end

function M:initUI()
  self.name = ""
  self.btnBtnItemBtn = self:child("BtnItem-Btn")
  self.btnRedPoint = self:child("BtnItem-RedPoint")
  self.txtChatCnt = self:child("BtnItem-chatNum")
  self.txtName = self:child("BtnItem-Name")
  self.btnRedPoint:SetVisible(false)
  self.txtChatCnt:SetText("")
  self.txtName:SetVisible(false)
end

function M:initEvent()
  self._allEvent[#self._allEvent + 1] = self:subscribe(self.btnBtnItemBtn, UIEvent.EventButtonClick, function()
    Lib.emitEvent(Event.EVENT_DECORATION_CLASS_CLICK, self.data.name)
  end)
  self._allEvent[#self._allEvent + 1] = Lib.subscribeEvent(Event.EVENT_DECORATION_CLASS_CLICK, function(className)
    if className == self.data.name then
      self.btnBtnItemBtn:SetNormalImage(self.data.selectIcon)
      self.btnBtnItemBtn:SetPushedImage(self.data.selectIcon)
      if self.redDotKey then
        self.redDotView:root():SetVisible(false)
        Me:setClickRedDot(self.redDotKey)
      end
    else
      self.btnBtnItemBtn:SetNormalImage(self.data.normalIcon)
      self.btnBtnItemBtn:SetPushedImage(self.data.normalIcon)
    end
  end)
end

function M:onDataChanged(data)
  if self.redDotView then
    self.redDotView:root():SetVisible(false)
  end
  self.redDotKey = nil
  self.data = data
  self.btnBtnItemBtn:SetNormalImage(data.normalIcon)
  self.btnBtnItemBtn:SetPushedImage(data.normalIcon)
  if self.btnBtnItemBtn then
    self.btnBtnItemBtn:SetName("decoration_btn_" .. data.name)
  end
  if data.needRedDot and Me:needShowRedDot(data.name) then
    self.redDotKey = data.name
    if not self.redDotView then
      self.redDotView = Plugins.CallTargetPluginFunc("red_dot", "redDotBuild", self._root, self.redDotKey, nil, {
        isShowNumber = false,
        imgSize = {x = 20, y = 20}
      })
    end
    self.redDotView:root():SetVisible(true)
  end
end

function M:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

function M:onShowRedPoint(isShow)
  self.btnRedPoint:SetVisible(isShow)
end

return M
