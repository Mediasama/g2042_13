local SyntheticFur = T(Config, "SyntheticFur")
local currSelectId = 0

function Player:setSynthesisSelectId(id)
  currSelectId = id
end

function Player:getSynthesisSelectId()
  return currSelectId
end

function Player:updateSyntheticState(fragmentData)
  local syntheticFurConfig = SyntheticFur:getAllCfgs()
  local state = false
  for _, config in pairs(syntheticFurConfig) do
    local canSynthetic = true
    for _, fragmentId in pairs(config.fragmentIds) do
      local count = fragmentData[fragmentId] or 0
      if count <= 0 then
        canSynthetic = false
        config.canSyntheticState = 0
        break
      end
    end
    if canSynthetic then
      state = true
      config.canSyntheticState = 1
    end
  end
  self:setCanSyntheticState(state)
end
