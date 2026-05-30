local setting = require("common.setting")
local guide = require("guide.guide")
local M = L("M", {})
local CurGuide = L("CurGuide")
local call_step_end_func

function M.GotoStep(step)
  assert(not CurGuide)
  local cfg = Lib.copy(setting:fetch("guide", "myplugin/Guide_" .. step))
  if not cfg then
    return
  end
  CurGuide = {cfg = cfg, step = step}
  print("NEWCOMER_GUIDESTEP", step)
  if Me.GuideProp.step_func then
    Me.GuideProp.step_func(Me, cfg.step_activate_func, cfg.params)
  end
  if cfg.step_effect then
    guide.SetStep(tostring(cfg.step_effect))
  end
end

function M.SetStep(step)
  if not step then
    return
  end
  M.Close()
  if not M.listen then
    M.listen = Lib.subscribeEvent(Event.EVENT_NEWCOMER_GUIDE, function(keyType, subKey)
      M.CheckGotoNextStep(keyType, subKey)
    end)
  end
  M.GotoStep(step)
end

function M.Close()
  if not CurGuide then
    return
  end
  call_step_end_func(CurGuide.cfg.step_end_func, CurGuide.cfg.endParams, CurGuide.cfg.params)
  CurGuide = nil
end

function M.CheckGotoNextStep(keyType, subKey)
  if not CurGuide or not subKey then
    return
  end
  if Me:getIsFinishGuide() then
    return
  end
  local cfg = CurGuide.cfg
  local listen_key = tostring(cfg.step_listen_key)
  local listen_key_type = tostring(cfg.step_listen_type)
  if subKey == listen_key and keyType == listen_key_type then
    Me:sendPacket({
      pid = "CheckGotoNextStep",
      keyType = keyType,
      subKey = subKey
    })
  end
end

function call_step_end_func(func, endParams, params)
  if Me.GuideProp.step_end_func then
    Me.GuideProp.step_end_func(Me, func, endParams, params)
  end
end

function M.ExecuteStepEndFunc(step)
  local cfg = Lib.copy(setting:fetch("guide", "myplugin/Guide_" .. step))
  if not cfg then
    return
  end
  call_step_end_func(cfg.step_end_func, cfg.endParams, cfg.params)
end

RETURN(M)
