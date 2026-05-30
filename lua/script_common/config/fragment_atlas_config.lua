local FragmentAtlasConfig = T(Config, "FragmentAtlasConfig")
local settings = {}

function FragmentAtlasConfig:init()
  local config = Lib.read_csv_file(Root.Instance():getGamePath() .. "config/fragment_atlas.csv", 2)
  for _, vConfig in pairs(config) do
    local data = {}
    data.id = tonumber(vConfig.n_id) or 0
    data.image = vConfig.s_image or ""
    data.backGroundImage = vConfig.s_background_image or ""
    data.frontImage = vConfig.s_front_image or ""
    data.type = vConfig.s_type or ""
    table.insert(settings, data)
  end
end

function FragmentAtlasConfig:getAllCfg()
  return settings
end
