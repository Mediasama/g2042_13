local widget_base = require("ui.widget.widget_base")
local WidgetPetAtlasItem = Lib.derive(widget_base)
local questionRgba = setmetatable({
  [1] = {
    1,
    1,
    1,
    1
  },
  [2] = {
    0.19607843137254902,
    1,
    0.19607843137254902,
    1
  },
  [3] = {
    0.19607843137254902,
    0.19607843137254902,
    1,
    1
  },
  [4] = {
    0.7843137254901961,
    0.19607843137254902,
    1,
    1
  },
  [5] = {
    1,
    0.7843137254901961,
    0.19607843137254902,
    1
  }
}, {
  __index = function()
    return {
      1,
      1,
      1,
      1
    }
  end
})
local imageBg = setmetatable({
  [1] = "set:g2042_map.json image:img_0_white",
  [2] = "set:g2042_map.json image:img_0_green",
  [3] = "set:g2042_map.json image:img_0_blue",
  [4] = "set:g2042_map.json image:img_0_purple",
  [5] = "set:g2042_map.json image:img_0_orange"
}, {
  __index = function()
    return "set:g2042_map.json image:img_0_dark"
  end
})

function WidgetPetAtlasItem:init()
  widget_base.init(self, "PetAtlasItem.json")
  self:initUI()
  self:initEvent()
  self:root():SetTouchable(false)
end

function WidgetPetAtlasItem:initUI()
  self.imgBg = self:child("PetAtlasItem-Bg")
  self.imgIcon = self:child("PetAtlasItem-Icon")
  self.imgQuestion = self:child("PetAtlasItem-question")
end

function WidgetPetAtlasItem:initEvent()
end

function WidgetPetAtlasItem:onDataChanged(data)
  if not data then
    return
  end
  self.imgIcon:SetImage(data.normalIcon)
  self.imgBg:SetImage(imageBg[data.got and data.quality or -1])
  if data.got then
    self.imgIcon:SetDrawColor({
      1,
      1,
      1,
      1
    })
    self.imgQuestion:SetVisible(false)
  elseif data.quality then
    self.imgIcon:SetDrawColor({
      0,
      0,
      0,
      1
    })
    self.imgQuestion:SetDrawColor(questionRgba[data.quality])
    self.imgQuestion:SetVisible(true)
  end
end

return WidgetPetAtlasItem
