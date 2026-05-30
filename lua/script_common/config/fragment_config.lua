local FragmentConfig = T(Config, "FragmentConfig")
local settings = {}
local numberStr = {
  "a",
  "b",
  "c",
  "d"
}
local fragmentBgAndMaskImgCfg = {}
local FragmentImageFormat = "set:g2042_synthetic.json image:img_0_pieces_%s"

function FragmentConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/fragment_config.csv", 2)
  for _, cv in pairs(config) do
    local id = tonumber(cv.n_id) or 0
    local number = tonumber(string.sub(tostring(id), -1))
    local furId = math.floor((id - number) * 0.1)
    local data = {
      id = id,
      price = {},
      rewardParams = {
        reward = {
          {
            subKey = id,
            event = cv.s_rewardEvent or "",
            type = cv.s_rewardType or "",
            count = 1,
            name = cv.n_name or ""
          }
        }
      },
      number = number,
      furId = furId,
      fragmentRewardBg = cv.s_fragmentRewardBg or ""
    }
    settings[data.id] = data
  end
end

function FragmentConfig:getCfgById(fragmentId)
  fragmentId = tonumber(fragmentId)
  local config = settings[fragmentId]
  if not config then
    print("FragmentConfig not find fragment Id:", fragmentId)
  end
  return config
end

function FragmentConfig:getAllCfgs()
  return settings
end

function FragmentConfig:getFragmentIcon(fragmentId)
  local SyntheticFur = T(Config, "SyntheticFur")
  local config = self:getCfgById(fragmentId)
  if config then
    return SyntheticFur:getFurIconById(config.furId)
  end
end

function FragmentConfig:getFragmentNumber(fragmentId)
  local config = self:getCfgById(fragmentId)
  if config then
    return config.number
  end
end

function FragmentConfig:getFragmentBgAndMaskName(fragmentId)
  local config = self:getCfgById(fragmentId)
  if config then
    local imgCfg = fragmentBgAndMaskImgCfg[config.number]
    if imgCfg == nil then
      local str = numberStr[config.number]
      imgCfg = {
        bg = string.format(FragmentImageFormat, str .. "1"),
        mask = string.format(FragmentImageFormat, str .. "2"),
        rewardBg = config.fragmentRewardBg
      }
      fragmentBgAndMaskImgCfg[config.number] = imgCfg
    end
    return imgCfg
  end
end

FragmentConfig:init()
return FragmentConfig
