local RedDotConfig = T(Config, "RedDotConfig")
RedDotConfig.profile = {}
local prefix = "rd"
local allocatedKeys = {}

function RedDotConfig:allocateKey(level)
  if type(level) ~= "number" or level < 1 then
    return ""
  end
  local key = prefix
  for i = 1, level do
    if not allocatedKeys[i] then
      allocatedKeys[i] = 0
    end
    local idx = i == level and allocatedKeys[i] + 1 or allocatedKeys[i]
    if i == level then
      allocatedKeys[i] = allocatedKeys[i] + 1
    end
    key = key .. "_" .. idx
  end
  return key
end

return RedDotConfig
