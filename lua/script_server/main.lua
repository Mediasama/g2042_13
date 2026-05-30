Lib.declare("TradingManager", {})
Lib.declare("CPManager", {})
local LuaTimer = T(Lib, "LuaTimer")
require("script_server.player.player")
require("script_server.player.player_packet")
require("script_server.player.player_packet_interaction")
require("script_server.player.player_packet_test_tool")
require("script_server.player.player_friend")
require("script_server.player.player_report")
require("script_server.player.player_signIn")
require("script_server.player.player_trading")
require("script_server.player.player_guide")
require("script_server.player.player_lottery")
require("script_server.player.player_synthetic")
require("script_server.player.player_recommend_shop")
require("script_server.player.player_oven")
require("script_server.player.player_manor")
require("script_server.newbie.newbie_manager")
require("script_server.basketball.basketball_manager")
require("script_server.trading.trading_manager")
require("script_server.cp.cp_manager")
require("script_server.player.pick_gold")
require("script_server.trigger_handlers")
require("script_server.trigger_handlers_shop")
require("script_server.trigger_handlers_trading")
require("script_server.manor.manor_manager")
require("script_server.status.status_manager")
require("script_server.entity.entity")
require("script_server.entity.entity_click")
require("script_server.entity.entity_event")
require("script_server.entity.entity_enter_event")
require("script_server.entity.entity_interaction_event")
require("script_server.entity.entity_pet")
require("script_server.entity.entity_skill")
require("script_server.entity.entity_pet_data")
require("script_server.entity.entity_value_func")
require("script_server.entity.entity_party_egg")
require("script_server.shop.shop")
require("script_server.skill.timeLine")
require("script_server.game.game_friend")
local main = {}
local roomGameConfig = Server.CurServer:getConfig()

function main:init()
  math.randomseed(tostring(os.time()):reverse():sub(1, 7))
  self:setGlobalProperty()
  self:initLog()
  self:loadConfig()
  self:initGameData()
  self:startTimer()
end

function main:setGlobalProperty()
  GlobalProperty.Instance():setBoolProperty("DisableCheckBlockTouch", true)
end

function main:initLog()
  Lib.setDebugLog(roomGameConfig:isDebug())
end

function main:loadConfig()
  local TurntableConfig = T(Config, "TurntableConfig")
  TurntableConfig:init()
  local ShopConfig = T(Config, "ShopConfig")
  ShopConfig:init()
  local StarposConfig = T(Config, "StarposConfig")
  StarposConfig:init()
  local DanceConfig = T(Config, "DanceConfig")
  DanceConfig:init()
  local FurShopConfig = T(Config, "FurShopConfig")
  FurShopConfig:init()
  local RandomPoolConfig = T(Config, "RandomPoolConfig")
  RandomPoolConfig:init()
  local PetConfig = T(Config, "PetConfig")
  PetConfig:init()
  local ManorConfig = T(Config, "ManorConfig")
  ManorConfig:init()
  local ManorManagerConfig = T(Config, "ManorManagerConfig")
  ManorManagerConfig:init()
  local OutDecorationConfig = T(Config, "OutDecorationConfig")
  OutDecorationConfig:init()
  local MonthlySignConfig = T(Config, "MonthlySignConfig")
  MonthlySignConfig:init()
end

function main:initGameData()
  local ManorManager = T(World, "ManorManager")
  ManorManager:init()
  TradingManager:init()
  CPManager:init()
end

local lastTime = os.time()

function main:startTimer()
  LuaTimer:scheduleTimer(function()
    local nowTime = os.time()
    if not Lib.isSameDay(lastTime, nowTime) then
      lastTime = nowTime
      for _, player in pairs(Game.GetAllPlayers()) do
        if player and player:isValid() then
          player:autoDataExpire()
        end
      end
    end
    TradingManager:tradingListProcessing()
  end, 1000, -1)
end

main:init()
