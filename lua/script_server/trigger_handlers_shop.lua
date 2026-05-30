local Handlers = T(Trigger, "Handlers")

function Handlers.BUY_PET_EGG(context)
  local player = context.obj1
  local boxName = context.subKey
  if not (player and player:isValid()) or not boxName then
    return
  end
  local index = player:addTimeBox(Define.BoxType.PetEgg, boxName)
  player:reportPetEggBuy()
  if index then
    player:startTimeBox(Define.BoxType.PetEgg, index)
  end
end

function Handlers.BUY_HAND_ITEM(context)
  local player = context.obj1
  local handItemBuff = context.subKey
  if not (player and player:isValid()) or not handItemBuff then
    return
  end
  player:addHandItemToQueue(handItemBuff)
end

function Handlers.ADD_NEW_PET(context)
  local player = context.obj1
  local petId = context.subKey
  if not (player and player:isValid()) or not petId then
    return
  end
  player:reportPetEggBuy()
  player:addNewPet(tonumber(petId))
end

function Handlers.ADD_NEW_FUR(context)
  local player = context.obj1
  local furName = context.subKey
  local count = context.count
  if not (player and player:isValid()) or not furName then
    return
  end
  player:addFur(furName, count)
end

function Handlers.BUILTIN_GAME_UNFREEZE(context)
  local player = context.obj1
  local count = tonumber(context.count)
  local gameType = tonumber(context.name)
  if not (player and player:isValid()) or not gameType then
    return
  end
  player:buyBuiltinGameUnfreeze(gameType, count)
end

function Handlers.ADD_NEW_FRAGMENT(context)
  local player = context.obj1
  local fragmentId = context.subKey
  local count = context.count
  if not (player and player:isValid()) or not fragmentId then
    return
  end
  fragmentId = tonumber(fragmentId)
  if count and 0 < count then
    local fragmentData = player:getFragmentData()
    player:setFragmentData(fragmentId, (fragmentData[fragmentId] or 0) + count)
  else
    print("ADD_NEW_FRAGMENT count error ", count)
  end
end

function Handlers.BROAD_CAST_PARTY(context)
  local player = context.obj1
  if not player or not player:isValid() then
    return
  end
  Plugins.CallTargetPluginFunc("party", "inviteParty", player)
end
