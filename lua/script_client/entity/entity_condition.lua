function Entity:canReleasePetStatus()
  local curStatus = Me:getCurStatus(Define.KeyWords.Status, Define.EntityType.Pet)
  
  for idx, status in pairs(self:cfg().releaseStatus or {}) do
    if curStatus == status then
      return true
    end
  end
  return false
end
