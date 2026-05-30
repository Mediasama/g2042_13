local PetConfig = T(Config, "PetConfig")
local setting = require("common.setting")
local settings = {}
local petSkills = {}

local function readPetCSV()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/pet.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id),
      cfgName = vConfig.s_cfgName or "",
      name = vConfig.s_name or "",
      quality = tonumber(vConfig.n_quality) or 0,
      race = vConfig.s_race or "",
      petSort = vConfig.n_sort or 0,
      goldAddition = tonumber(vConfig.n_goldAddition) or 0,
      evolutionGold3 = tonumber(vConfig.n_evolutionGold3) or 0,
      evolutionGold5 = tonumber(vConfig.n_evolutionGold5) or 0,
      timeList = vConfig.s_time_list and vConfig.s_time_list ~= "" and Lib.stringToTable(vConfig.s_time_list) or {},
      levelInfo = {}
    }
    settings[data.id] = data
  end
end

local function readPetInfoCSV()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/pet_level_info.csv", 2)
  local levelInfo = {}
  for _, vConfig in pairs(config) do
    local petId = tonumber(vConfig.n_petId)
    local level = tonumber(vConfig.n_level)
    if not settings[petId] then
      Lib.logError("petID not found, need cfg pet.csv first!!!", petId, debug.traceback())
      break
    end
    local skin = {}
    local part = Lib.splitString(vConfig.s_skin, "#")
    for _, v in pairs(part or {}) do
      local content = Lib.splitString(v, ":")
      local key = content[1]
      local value = content[2]
      skin[key] = value
    end
    levelInfo = {
      infoId = tonumber(vConfig.n_id),
      level = level,
      exp = tonumber(vConfig.n_exp) or 0,
      sellPrice = tonumber(vConfig.n_sellPrice) or 0,
      normalIcon = vConfig.s_normal_icon or "",
      actorName = vConfig.s_pet_actor_name,
      skin = skin,
      skillId = vConfig.s_skillId or ""
    }
    local skillIds = {}
    if levelInfo.skillId ~= "" then
      skillIds = Lib.splitString(tostring(levelInfo.skillId), "#")
    end
    levelInfo.skillId = skillIds
    settings[petId].levelInfo[level] = levelInfo
  end
end

local function readPetSkillCSV()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/pet_skill.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {
      id = tonumber(vConfig.n_id),
      notUnlockIcon = vConfig.s_notUnlockIcon or "",
      unlockIcon = vConfig.s_unlockIcon or "",
      skillName = vConfig.s_skillName or ""
    }
    petSkills[data.id] = data
  end
end

function PetConfig:init()
  readPetCSV()
  readPetInfoCSV()
  readPetSkillCSV()
end

function PetConfig:getCfgById(id)
  if not settings[id] then
    Lib.logError("can not find cfgPetConfig, id:", id)
    return
  end
  return settings[id]
end

function PetConfig:getPetLevelInfo(id)
  if not settings[id] or not settings[id].levelInfo then
    return {}
  end
  return settings[id].levelInfo
end

function PetConfig:getPetSkillStatus(id, level)
  local petSkillStatus = {}
  if not settings[id] or not settings[id].levelInfo then
    return petSkillStatus
  end
  for lv, info in pairs(settings[id].levelInfo) do
    for _, id in pairs(info.skillId or {}) do
      if lv <= level then
        table.insert(petSkillStatus, {
          skillId = tonumber(id),
          status = true
        })
      else
        table.insert(petSkillStatus, {
          skillId = tonumber(id),
          status = false
        })
      end
    end
  end
  return petSkillStatus
end

function PetConfig:getPetSkillInfo(skillId)
  if not petSkills[skillId] then
    return {}
  end
  return petSkills[skillId]
end

local function checkLevelCfg(id, level, funcName)
  if not (settings[id] and settings[id].levelInfo) or not settings[id].levelInfo[level] then
    Lib.logError(funcName, "-> checkLevelCfg error, id:", id, "level:", level)
    return false
  end
  return true
end

function PetConfig:getActorAndSkin(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getActorAndSkin") then
    return nil, nil
  end
  local actorName = settings[id].levelInfo[level].actorName
  local skin = settings[id].levelInfo[level].skin
  return actorName, skin
end

function PetConfig:getSellPrice(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getSellPrice") then
    return 0
  end
  return settings[id].levelInfo[level].sellPrice or 0
end

function PetConfig:getNormalIcon(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getNormalIcon") then
    return ""
  end
  return settings[id].levelInfo[level].normalIcon or ""
end

function PetConfig:getLockIcon(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getLockIcon") then
    return ""
  end
  return settings[id].levelInfo[level].lockIcon or ""
end

function PetConfig:getInfoId(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getInfoId") then
    return 0
  end
  return settings[id].levelInfo[level].infoId or 0
end

function PetConfig:getPetNormalIcon(id)
  local normalIcon1 = PetConfig:getNormalIcon(id, 1)
  local normalIcon3 = PetConfig:getNormalIcon(id, 3)
  local normalIcon5 = PetConfig:getNormalIcon(id, 5)
  return {
    normalIcon1,
    normalIcon3,
    normalIcon5
  }
end

function PetConfig:getPetLockIcon(id)
  local icon1 = PetConfig:getLockIcon(id, 1)
  local icon3 = PetConfig:getLockIcon(id, 3)
  local icon5 = PetConfig:getLockIcon(id, 5)
  return {
    icon1,
    icon3,
    icon5
  }
end

function PetConfig:getPetIcon(id, level)
  local normalIcon = PetConfig:getPetNormalIcon(id)
  local normalIcon1 = normalIcon[1]
  local normalIcon3 = normalIcon[2]
  local normalIcon5 = normalIcon[3]
  local lockedIn = {
    level < 1,
    level < 3,
    level < 5
  }
  return {
    normalIcon1,
    normalIcon3,
    normalIcon5
  }, lockedIn
end

function PetConfig:getMaxLevelById(id)
  if not settings[id] or not settings[id].levelInfo then
    return 0
  end
  return #settings[id].levelInfo
end

function PetConfig:getCurLevelExp(id, level)
  if not checkLevelCfg(id, level, "PetConfig:getCurLevelExp") then
    return ""
  end
  return settings[id].levelInfo[level].exp or 0
end

function PetConfig:getAllAtlasData()
  local data = {}
  for i, v in pairs(settings) do
    for _, info in pairs(v.levelInfo) do
      if info.level == 1 or info.level == 3 or info.level == 5 then
        local tmp = {
          petId = v.id,
          infoId = info.infoId,
          quality = v.quality,
          level = info.level,
          icon = info.lockIcon,
          normalIcon = info.normalIcon
        }
        table.insert(data, tmp)
      end
    end
  end
  return data
end

function PetConfig:getPetIdByInfoId(infoId)
  for _, v in pairs(settings) do
    for _, data in pairs(v.levelInfo) do
      if data.infoId == infoId then
        return v.id
      end
    end
  end
  return 0
end

function PetConfig:getQualityByInfoId(infoId)
  local petId = PetConfig:getPetIdByInfoId(infoId)
  if petId == 0 then
    return 0
  end
  return PetConfig:getQualityById(petId)
end

function PetConfig:getQualityById(petId)
  if not settings[petId] then
    Lib.logError("PetConfig:getQualityById  error, petId:", petId)
    return 0
  end
  return settings[petId].quality
end

function PetConfig:getPetEvolutionGold(cfgId, level)
  local petCfg = self:getCfgById(cfgId)
  local evolutionGold = petCfg["evolutionGold" .. level]
  if evolutionGold == nil then
    print("not find petEvolutionGold config : ", cfgId, level)
  end
  return evolutionGold or 0
end

function PetConfig:canRide(cfgId, level)
  local skillStatus = PetConfig:getPetSkillStatus(cfgId, level)
  self.petCanRide = false
  self.petCanFly = false
  for _, skill in pairs(skillStatus or {}) do
    if skill.skillId == Define.PetSkill.Ride then
      return true
    end
  end
  return false
end

return PetConfig
