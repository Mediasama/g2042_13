local setting = require("common.setting")
local M = L("M", {})
local CurGuide = L("CurGuide", {})
local call_step_end_func

function M.GotoStep(player, step)
  if not player or not player:isValid() then
    return
  end
  assert(not CurGuide[player.objID])
  local cfg = Lib.copy(setting:fetch("guide", "myplugin/Guide_" .. step))
  if not cfg then
    return
  end
  CurGuide[player.objID] = {cfg = cfg, step = step}
  if player.GuideProp.step_func then
    player.GuideProp.step_func(player, cfg.step_activate_func, cfg.params)
  end
end

function M.CurGuide(player)
  return player and player:isValid() and CurGuide[player.objID]
end

function M.SetStep(player, step)
  if not step then
    return
  end
  player:setGuideStep(nil)
  M.Close(player)
  M.GotoStep(player, step)
end

function M.Close(player)
  if not (player and player:isValid()) or not CurGuide[player.objID] then
    return
  end
  local playerCurGuide = CurGuide[player.objID]
  local cfg = playerCurGuide.cfg
  call_step_end_func(player, cfg.step_end_func, cfg.endParams, cfg.params)
  CurGuide[player.objID] = nil
end

function M.CheckGotoNextStep(player, key_type, subKey)
  if not (player and player:isValid() and CurGuide[player.objID] and subKey) or not key_type then
    return
  end
  local playerCurGuide = Lib.copy(CurGuide[player.objID])
  local cfg = playerCurGuide.cfg
  local listen_key = tostring(cfg.step_listen_key)
  local listen_key_type = tostring(cfg.step_listen_type)
  if subKey ~= listen_key or key_type ~= listen_key_type then
    return
  end
  M.Close(player)
  Lib.emitEvent(Event.EVENT_FINISH_NEWBIE_STEP, player, playerCurGuide.step, cfg.step_also_finish)
  local save_step = cfg.save_step
  local next_step = cfg.next_step
  if save_step then
    player:setNewcomerStep(save_step)
  end
  if next_step then
    player:setCurNewbieStep(next_step)
  else
    player:sendPacket({
      pid = "ExecuteStepEndFunc",
      step = playerCurGuide.step
    })
  end
end

function M.CheckSaveStep(player, type, key)
  if not (player and player:isValid() and CurGuide[player.objID] and type) or not key then
    return
  end
  local playerCurGuide = Lib.copy(CurGuide[player.objID])
  local cfg = playerCurGuide.cfg
  local listen_key = tostring(cfg.step_save_listen_key)
  local listen_key_type = tostring(cfg.step_save_listen_type)
  if key ~= listen_key or type ~= listen_key_type then
    return
  end
  Lib.emitEvent(Event.EVENT_FINISH_NEWBIE_STEP, player, playerCurGuide.step, cfg.step_also_finish)
  local save_step = cfg.save_step
  if save_step then
    player:setNewcomerStep(save_step)
  end
end

function M.CheckExecuteReconnectActivateFunc(player, step)
  if not (player and player:isValid()) or not step then
    return
  end
  local cfg = Lib.copy(setting:fetch("guide", "myplugin/Guide_" .. step))
  if not cfg or not cfg.reconnect then
    return
  end
  if cfg.reconnect.activate_func and player.GuideProp[cfg.reconnect.activate_func] then
    player.GuideProp[cfg.reconnect.activate_func](player, cfg.reconnect.params)
  end
end

function call_step_end_func(player, func, endParams, params)
  if player.GuideProp.step_end_func then
    player.GuideProp.step_end_func(player, func, endParams, params)
  end
end

function M.PlayerLeave(objID)
  CurGuide[objID] = nil
end

RETURN(M)
