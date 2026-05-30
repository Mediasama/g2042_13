local eventCache = {}

local function useEvent(event)
  if eventCache[event] ~= nil then
    return
  end
  local queue = {}
  eventCache[event] = {
    queue = queue,
    unsubscribe = Lib.subscribeEvent(event, function(...)
      table.insert(queue, {
        ...
      })
    end)
  }
end

local function subscribeEvent(event, callback)
  World.LightTimer(nil, 1, function()
    local cache = eventCache[event]
    if cache ~= nil then
      for _, params in ipairs(cache.queue) do
        callback(table.unpack(params))
      end
      cache.unsubscribe()
      eventCache[event] = nil
    end
    Lib.subscribeEvent(event, callback)
  end)
end

useEvent(Event.EVENT_SHOW_TIME_BOX_COUNT_DOWN)
useEvent(Event.EVENT_CURRENT_PET_CHANGES)
useEvent(Event.EVENT_CHANGE_CURRENCY)
useEvent(Event.EVENT_LOAD_WORLD_END)
useEvent(Event.EVENT_TOGGLE_GUIDE_TIP_VISIBLE)
useEvent(Event.EVENT_TOGGLE_GUIDE_EDIT_TIP_VISIBLE)
useEvent(Event.EVENT_GUIDE_UI_EFFECT_CAN_SHOW)
return subscribeEvent
