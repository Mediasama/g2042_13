local adapter_base = require("ui.adapter.adapter_base")
local M = Lib.derive(adapter_base)

function M:init(width, height)
  adapter_base.init(self)
  self.width = width
  self.height = height
end

function M:getWidgetName()
  return "petAtlasQualityItem"
end

function M:getJsonName()
  return "PetAtlasQualityItem.json"
end

function M:getItemWidth()
  return self.width
end

function M:getItemHeight()
  return self.height
end

return M
