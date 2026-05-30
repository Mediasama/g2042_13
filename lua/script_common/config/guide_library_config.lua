local GuideLibraryConfig = T(Config, "GuideLibraryConfig")
local settings = {}

function GuideLibraryConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/guide_library_config.csv", 2)
  for i, cv in pairs(config) do
    settings[i] = cv
  end
end

function GuideLibraryConfig:getAllCfgs()
  return settings
end

GuideLibraryConfig:init()
return GuideLibraryConfig
