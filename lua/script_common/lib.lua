local cjson = require("cjson")

function Lib.calcAddExp(cfg, curLevel, curExp, addExp)
  if not addExp or addExp <= 0 then
    Lib.logInfo("Lib.calcAddExp : can not add exp , exp = ", addExp)
    return curLevel, curExp
  end
  local newLevel = curLevel
  local newExp = curExp + addExp
  local curMaxExp = cfg[newLevel] and cfg[newLevel].exp
  while cfg[newLevel] and cfg[newLevel].exp do
    local exp = cfg[newLevel].exp
    if not exp or exp <= 0 then
      newExp = curExp
      break
    end
    if exp > newExp then
      break
    end
    newLevel = newLevel + 1
    newExp = newExp - exp
  end
  return newLevel, newExp, curMaxExp
end

function Lib.getCurrentCenterInfo()
  local screenPos = {x = 0, y = 0}
  local ri = Root.Instance()
  screenPos.x = screenPos.x + ri:getRealWidth() / 2
  screenPos.y = screenPos.y + ri:getRealHeight() / 2
  local hit = Blockman.instance:getRayTraceResult(screenPos, 200, false, false, false, {})
  if hit.type == "ENTITY" then
    local entity = World.CurWorld:getEntity(hit.objID)
    if entity and entity:isValid() then
      return hit
    end
  end
end

function Lib.getFormatTime(time)
  local seconds = string.format("%02d", math.floor(time % 60))
  local min = string.format("%02d", math.floor(time / 60 % 60))
  local hour = string.format("%02d", math.floor(time / 3600))
  local decTime = hour .. ":" .. min .. ":" .. seconds
  return decTime
end

function Lib.getFormatSecondToDH(second)
  local ONE_DAY_SECOND = 84600
  if second then
    local day = math.floor(second / ONE_DAY_SECOND)
    local hour = math.floor((second - day * ONE_DAY_SECOND) / 3600)
    local str = ""
    if 0 < day then
      str = str .. Lang:toText({
        "gui_sign_reward_day",
        day
      })
    end
    if 0 < hour then
      str = str .. Lang:toText({
        "gui_sign_reward_hour",
        hour
      })
    end
    return str
  end
end

function Lib.checkVersion(need_version)
  if World.isGameServer or CGame.instance:getPlatformId() == 1 then
    return true
  end
  local client_info = cjson.decode(CGame.instance:getShellInterface():getClientInfo())
  local appVerArr = Lib.splitString(client_info.app_version, ".")
  local needVerArr = Lib.splitString(need_version, ".")
  for k, num in ipairs(needVerArr) do
    if appVerArr[k] then
      if tonumber(appVerArr[k]) > tonumber(num) then
        print("check version true", k, num, appVerArr[k])
        return true
      elseif tonumber(appVerArr[k]) < tonumber(num) then
        print("check version false", k, num, appVerArr[k])
        return false
      end
    end
  end
  print("check true", need_version, client_info.app_version)
  return true
end

function Lib.isSameDay(time1, time2)
  local timeZoneDiff = World.cfg.timeZoneDiff or 0
  local date1 = os.date("!*t", time1 + timeZoneDiff * 3600)
  local date2 = os.date("!*t", time2 + timeZoneDiff * 3600)
  return date1.year == date2.year and date1.yday == date2.yday
end
