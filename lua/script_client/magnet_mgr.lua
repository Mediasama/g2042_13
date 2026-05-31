local MagnetMgr = T(World, "MagnetMgr")
MagnetMgr.enabled = true

function MagnetMgr:init()
    World.LightTimer("LootMagnetTimer", 20, function()
        if not self.enabled then
            return true
        end

        if not Me or not Me:isValid() then
            return true
        end

        local myPos = Me:getPosition()
        local entities = World.CurWorld:getAllEntity()
        for _, entity in pairs(entities) do
            if entity and entity:isValid() then
                local fullName = entity:cfg().fullName
                if fullName == "myplugin/client_gold_star" or (fullName and string.find(fullName, "myplugin/party_random_reward_gold_")) then
                    local entPos = entity:getPosition()
                    local dist = Lib.getPosDistanceSqr(myPos, entPos)
                    if dist < 100 then -- 10 blocks squared is 100
                        entity:setPosition(myPos)
                    end
                end
            end
        end
        return true
    end)
end

MagnetMgr:init()

return MagnetMgr
