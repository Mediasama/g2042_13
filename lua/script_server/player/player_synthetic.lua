function Player:consumeFragment(from, fragmentId, count)
  local fragmentData = from:getFragmentData()
  
  local fragmentCount = fragmentData[fragmentId] or 0
  if count <= fragmentCount then
    local remain = fragmentCount - count
    from:setFragmentData(fragmentId, remain)
  end
end

function Player:checkConsumeFragment(from, fragmentId, count)
  local fragmentData = from:getFragmentData()
  local fragmentCount = fragmentData[fragmentId] or 0
  if count <= fragmentCount then
    return true
  else
    Lib.logDebug("consume fragment fail ", fragmentId, count)
    return false
  end
end
