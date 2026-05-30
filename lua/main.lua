require("script_common.define")
require("script_common.lib")
require("script_common.event_define")
require("script_common.config.turntable_config")
require("script_common.config.shop_config")
require("script_common.config.starPos_config")
require("script_common.config.dance_config")
require("script_common.config.furShop_config")
require("script_common.config.random_pool_config")
require("script_common.config.pet_config")
require("script_common.config.manor_config")
require("script_common.config.manor_manager_config")
require("script_common.config.default_furniture_config")
require("script_common.config.status_config")
require("script_common.config.builtin_game_config")
require("script_common.config.builtin_game_manager_config")
require("script_common.config.edit_wall_transparent_config")
require("script_common.config.out_decoration_config")
require("script_common.config.fragment_atlas_config")
require("script_common.entity")
require("script_common.entity_shop")
require("script_common.player")

-- mod: activate master switch
GM.isOpen = true
World.gameCfg.gm = true

require("common.gm")
require("script_common.player_report_method")
require("script_common.config.area_config")
require("script_common.config.report_config")
require("script_common.config.monthly_sign_config")
require("script_common.config.guide_library_config")
require("script_common.config.fragment_config")
require("script_common.config.syntheticFur_config")
require("script_common.config.petTask_config")
require("script_common.config.pizza_config")
require("script_common.config.blackboard_text_color_config")
require("script_common.config.party_random_pool_config")
require("script_common.limited_time_activity_game_mgr")

-- mod: global privilege escalation
local Entity = T(Entity, "Entity")
function Entity:isAdmin()
  return true
end

function Entity:isGM()
  return true
end

-- mod: bypass platform restrictions for debugging
if PlatformUtil.isPlatformWindows() then
  LogUtil.setMaxMessageSize(102400)
end

-- mod: force main entry execution
if World.isClient then
  -- mod: ui injection
  Lib.emitEvent("EVENT_OPEN_GM_PANEL", true)
  require("script_client.main")
else
  require("script_server.main")
end
