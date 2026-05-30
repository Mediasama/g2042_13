local BuiltinGameManagerConfig = T(Config, "BuiltinGameManagerConfig")
local settings = {}

function BuiltinGameManagerConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/builtin_game_manager.csv", 2)
  for _, v in pairs(config) do
    local function getReward()
      local ret = {
        stars = v.reward_stars ~= "" and Lib.stringToTable(v.reward_stars) or {
          1,
          
          0,
          0
        },
        reward_config = {}
      }
      local reward_config = v.reward_config ~= "" and v.reward_config or nil
      if reward_config then
        for k, _ in pairs(ret.stars) do
          ret.reward_config[k] = reward_config .. k
        end
      end
      return ret
    end
    
    local data = {
      typ = v.type ~= "" and tonumber(v.type) or 0,
      mainNpc = {
        cfg = v.mainNpc ~= "" and v.mainNpc or nil,
        pos = v.mainNpcPos ~= "" and Lib.strToV3(v.mainNpcPos) or nil,
        ry = v.mainNpcYaw ~= "" and tonumber(v.mainNpcYaw) or nil,
        map = v.mainNpcMap ~= "" and v.mainNpcMap or nil
      },
      buff = v.buff ~= "" and Lib.stringToTable(v.buff) or nil,
      npcBuff = v.npcBuff ~= "" and Lib.stringToTable(v.npcBuff) or nil,
      validNpcCount = v.validNpcCount ~= "" and Lib.stringToTable(v.validNpcCount) or {0},
      finishCount = v.finishCount ~= "" and Lib.stringToTable(v.finishCount) or {1},
      unfreezeShop = v.unfreezeShop ~= "" and v.unfreezeShop or nil,
      unfreezeTask = v.unfreezeTask ~= "" and tonumber(v.unfreezeTask) or 1,
      freezeTask = v.freezeTask ~= "" and tonumber(v.freezeTask) or 0,
      unfreezeCd = v.unfreezeCd ~= "" and tonumber(v.unfreezeCd) or 0,
      taskCd = v.taskCd ~= "" and tonumber(v.taskCd) or nil,
      treasure = {
        count = v.treasureTask ~= "" and tonumber(v.treasureTask) or 1,
        cfg = v.treasureCfg ~= "" and v.treasureCfg or "myplugin/builtin_game_treasure"
      },
      reward = getReward(),
      directReward = v.directReward ~= "" and tonumber(v.directReward) or 0,
      showTimeOut = v.showTimeOut and v.showTimeOut ~= "" and tonumber(v.showTimeOut) or 4,
      petExp = v.petExp ~= "" and tonumber(v.petExp) or 0
    }
    settings[data.typ] = data
  end
end

function BuiltinGameManagerConfig:getStar(typ, st, et)
  local data = typ and settings[typ] or nil
  if not data then
    return
  end
  local rate = (et - st) / data.taskCd
  for k, v in ipairs(data.reward.stars or {}) do
    if v <= rate then
      return k, data.reward.reward_config[k]
    end
  end
end

function BuiltinGameManagerConfig:getPetExp(typ)
  local data = typ and settings[typ] or nil
  if not data then
    return
  end
  return data.petExp
end

function BuiltinGameManagerConfig:getTypeReward(typ)
  return typ and settings[typ] and settings[typ].reward or {}
end

function BuiltinGameManagerConfig:getAllTypeData()
  return settings
end

function BuiltinGameManagerConfig:getTypeFreezeTask(typ)
  return typ and settings[typ] and settings[typ].freezeTask or 0
end

function BuiltinGameManagerConfig:getTypeData(typ)
  return typ and settings[typ] or {}
end

function BuiltinGameManagerConfig:calAfterFreezeTask(typ, oldVal, unfreezeTask)
  unfreezeTask = unfreezeTask or typ and settings[typ] and settings[typ].unfreezeTask or 1
  local freezeTask = typ and settings[typ] and settings[typ].freezeTask or 1
  if oldVal > freezeTask then
    oldVal = freezeTask
  end
  local newVal = oldVal - unfreezeTask
  if newVal < 0 then
    newVal = 0
  end
  return newVal
end

function BuiltinGameManagerConfig:getTypeFinishCount(gameType, itemType)
  local data = settings[gameType]
  if not data then
    return
  end
  return itemType and data.finishCount[itemType] or data.finishCount[1]
end

BuiltinGameManagerConfig:init()
return BuiltinGameManagerConfig
