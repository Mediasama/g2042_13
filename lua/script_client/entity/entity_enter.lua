local TempObj = T(World, "TempObj")
EntityClient.EnterProp = {}

function EntityClient.EnterProp:pickStar(params, entity)
  if entity.objID ~= Me.objID then
    print("touchhhhhhhhhhhh other", entity.objID)
    return
  end
  local starId = self:prop("starCfgId")
  Me:removeMapClientEntity(self.map, self.objID, true)
  if TempObj.stars[starId] then
    TempObj.stars[starId] = TempObj.stars[starId] - 1
  end
  Me:sendPacket({pid = "PickStar", cfgId = starId})
end

function EntityClient.EnterProp:touchFruit(params, entity)
  if entity.objID ~= Me.objID then
    print("touchhhhhhhhhhhh other", entity.objID)
    return
  end
  local builtinGame = self:getBuiltinGame()
  if builtinGame then
    builtinGame:touch(self)
  end
end

function EntityClient.EnterProp:leaveHouse(params, entity)
  if entity.objID ~= Me.objID then
    print("touchhhhhhhhhhhh other", entity.objID)
    return
  end
  if UI:isOpen("decorationHouse") then
    Me:changeCameraMode("normalInner")
  end
  if Plugins.CallTargetPluginFunc("party", "isParty") then
    if Me:getPartyMasterId() == Me.platformUserId then
      Me:showCommonDialog({
        leftText = "cancel",
        rightText = "sure",
        msgText = "tip_party_master_jump_confirm",
        titleText = "gui_common_dialog_title"
      }, function(isSure)
        if isSure then
          Plugins.CallTargetPluginFunc("party", "endParty")
        end
      end)
    else
      Me:showCommonDialog({
        leftText = "cancel",
        rightText = "sure",
        msgText = "tip_party_leave_confirm",
        titleText = "gui_common_dialog_title"
      }, function(isSure)
        if isSure then
          Me:switchGameMode("")
        end
      end)
    end
  end
end

function EntityClient.EnterProp:jumpServer(params, entity)
  if entity.objID ~= Me.objID then
    print("touchhhhhhhhhhhh other", entity.objID)
    return
  end
  Me:tryExitVoiceRoom()
  if Plugins.CallTargetPluginFunc("party", "isParty") and Me:getPartyMasterId() == Me.platformUserId then
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "tip_party_master_jump_confirm",
      titleText = "gui_common_dialog_title"
    }, function(isSure)
      if isSure then
        Plugins.CallTargetPluginFunc("party", "endParty")
      end
    end)
  else
    Me:showCommonDialog({
      leftText = "cancel",
      rightText = "sure",
      msgText = "tip_party_leave_confirm",
      titleText = "gui_common_dialog_title"
    }, function(isSure)
      if isSure then
        Me:switchGameMode("")
      end
    end)
  end
end
