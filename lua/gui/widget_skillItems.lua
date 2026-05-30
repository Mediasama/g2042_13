local widget_base = require("ui.widget.widget_base")
local WidgetSkillItems = Lib.derive(widget_base)

local function hideAllLyt(self)
  for _, v in pairs(self.lytSkillCount) do
    v:SetVisible(false)
  end
end

function WidgetSkillItems:init()
  widget_base.init(self, "SkillItems.json")
  self:initUI()
  self:initEvent()
end

function WidgetSkillItems:initUI()
  self.lytSkillC1 = self:child("SkillCount1")
  self.imgSkillC1IMG1 = self:child("SkillC1IMG1")
  self.lytSkillC2 = self:child("SkillCount2")
  self.imgSkillC2IMG1 = self:child("SkillC2IMG1")
  self.imgSkillC2IMG2 = self:child("SkillC2IMG2")
  self.lytSkillC3 = self:child("SkillCount3")
  self.imgSkillC3IMG1 = self:child("SkillC3IMG1")
  self.imgSkillC3IMG2 = self:child("SkillC3IMG2")
  self.imgSkillC3IMG3 = self:child("SkillC3IMG3")
  self.lytSkillCount = {
    [1] = self.lytSkillC1,
    [2] = self.lytSkillC2,
    [3] = self.lytSkillC3
  }
  hideAllLyt(self)
end

local function showLytSkillImg(self, data)
  data = data or {}
  local dataCount = #data
  if self.lytSkillCount[dataCount] then
    for k, v in pairs(data) do
      if self["imgSkillC" .. dataCount .. "IMG" .. k] then
        self["imgSkillC" .. dataCount .. "IMG" .. k]:SetImage(v)
      else
      end
    end
    self.lytSkillCount[dataCount]:SetVisible(true)
  else
  end
end

function WidgetSkillItems:updateView(data)
  hideAllLyt(self)
  showLytSkillImg(self, data)
end

function WidgetSkillItems:initEvent()
end

function WidgetSkillItems:onDestroy()
  if self._allEvent then
    for k, fun in pairs(self._allEvent) do
      fun()
    end
  end
end

return WidgetSkillItems
