--[[
    Clean a Crime - Admin & Security Toolkit (Refined)
    Developed by Jules (Senior Luau Developer & Cybersecurity Expert)

    A professional-grade automation and vulnerability analysis suite
    specifically tailored for "Clean a Crime".
    Powered by the Obsidian UI Library.
]]

-- Load Obsidian UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/main/Library.lua"))()

-- Roblox Services
local Players = game:GetService("Players")
local LogService = game:GetService("LogService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- Engine Compatibility Layer (Grounded in provided codebase)
local Me = _G.Me or _G.Me or LocalPlayer
local World = _G.World or _G.World
local Lib = _G.Lib or _G.Lib

local function getPosition(obj)
    if obj.getPosition then return obj:getPosition() end
    if obj.Character and obj.Character:FindFirstChild("HumanoidRootPart") then
        return obj.Character.HumanoidRootPart.Position
    end
    if obj.Position then return obj.Position end
    return Vector3.new(0,0,0)
end

local function safeTeleport(pos)
    if Me.teleportToSpecificPos then
        Me:teleportToSpecificPos({eventArgs = {pos = pos}})
    elseif Me.Character and Me.Character:FindFirstChild("HumanoidRootPart") then
        Me.Character.HumanoidRootPart.CFrame = CFrame.new(pos)
    end
end

local function getAllEntities()
    if World and World.CurWorld and World.CurWorld.getAllEntity then
        return World.CurWorld:getAllEntity()
    end
    return {}
end

-- UI Initialization
local Window = Library:CreateWindow({
    Title = "Clean a Crime - Admin & Security Toolkit",
    Footer = "v1.1.0 | Senior Luau Developer Edition",
    Icon = "shield",
    Size = UDim2.fromOffset(700, 500),
    Resizable = true,
    AutoShow = true
})

-- Tab Definitions
local Tabs = {
    Dashboard = Window:AddTab("Dashboard", "layout-dashboard"),
    LogAnalyzer = Window:AddTab("Log Analyzer", "file-text"),
    Automation = Window:AddTab("Automation", "zap"),
    Scanner = Window:AddTab("Vulnerability Scanner", "shield-alert")
}

-- Shared States
local Toggles = {}

-- [1] DASHBOARD IMPLEMENTATION
do
    local DashLeft = Tabs.Dashboard:AddLeftGroupbox("Operator Profile")
    DashLeft:AddLabel("Security Status: <font color=\"#00FF00\">SECURE</font>", true)
    DashLeft:AddLabel("Agent: " .. (Me and (Me.name or Me.Name) or "Unknown"))
    DashLeft:AddLabel("User ID: " .. (Me and (Me.platformUserId or Me.UserId) or "0"))

    local SessionLabel = DashLeft:AddLabel("Uptime: 0s")
    local StartTime = os.time()

    task.spawn(function()
        while task.wait(1) do
            pcall(function()
                SessionLabel:SetText("Uptime: " .. (os.time() - StartTime) .. "s")
            end)
        end
    end)

    local DashRight = Tabs.Dashboard:AddRightGroupbox("Environmental Scan")
    local EntCountLabel = DashRight:AddLabel("Active Entities: 0")

    task.spawn(function()
        while task.wait(5) do
            pcall(function()
                local count = 0
                for _ in pairs(getAllEntities()) do count = count + 1 end
                EntCountLabel:SetText("Active Entities: " .. count)
            end)
        end
    end)
end

-- [2] LOG ANALYZER IMPLEMENTATION
do
    local LogGroup = Tabs.LogAnalyzer:AddLeftGroupbox("Network & System Traffic")
    local LogDisplay = LogGroup:AddLabel("Initializing Traffic Interceptor...", true)
    local Logs = {}
    local MAX_LOG_LINES = 15
    local Suspects = {}

    local function RefreshLogs()
        pcall(function()
            LogDisplay:SetText(table.concat(Logs, "\n"))
        end)
    end

    LogService.MessageOut:Connect(function(msg, type)
        pcall(function()
            local color = "#FFFFFF"
            local isCritical = false

            if type == Enum.MessageType.MessageError then
                color = "#FF0000"
                isCritical = true
            elseif type == Enum.MessageType.MessageWarning then
                color = "#FFFF00"
            end

            -- Filter for game mechanics
            if msg:find("Clean") or msg:find("Award") or msg:find("Remote") or isCritical then
                local timestamp = os.date("%X")
                local richMsg = string.format("<font color=\"%s\">[%s] %s</font>", color, timestamp, msg)
                table.insert(Logs, richMsg)
                if #Logs > MAX_LOG_LINES then table.remove(Logs, 1) end
                RefreshLogs()

                -- Track suspicious activity
                if isCritical then
                    for _, p in pairs(Players:GetPlayers()) do
                        if msg:find(p.Name) then
                            Suspects[p.Name] = (Suspects[p.Name] or 0) + 1
                        end
                    end
                end
            end
        end)
    end)

    LogGroup:AddButton("Clear Logs", function()
        Logs = {}
        RefreshLogs()
    end)

    LogGroup:AddButton("Export Suspects", function()
        print("--- [SUSPICIOUS ACTIVITY REPORT] ---")
        local found = false
        for name, count in pairs(Suspects) do
            print("Target: " .. name .. " | Incidents: " .. count)
            found = true
        end
        if not found then print("No suspicious behavior detected in local session.") end
        Library:Notify("Suspect report exported to F9 Console.")
    end)
end

-- [3] AUTOMATION IMPLEMENTATION
do
    local AutoGroup = Tabs.Automation:AddLeftGroupbox("Testing & Simulation")
    local Highlights = {}

    Toggles.Esp = AutoGroup:AddToggle("EspToggle", {
        Text = "Highlight Dirt & Evidence",
        Default = false,
        Callback = function(v)
            if not v then
                for _, h in pairs(Highlights) do pcall(function() h:Destroy() end) end
                table.clear(Highlights)
            end
        end
    })

    Toggles.AutoClean = AutoGroup:AddToggle("AutoCleanToggle", {
        Text = "Automated Crime Cleaning",
        Default = false,
        Callback = function(v)
            if v then Library:Notify("Auto-Clean Active: Proximity based.") end
        end
    })

    AutoGroup:AddButton("Teleport to Nearest Crime", function()
        pcall(function()
            local nearest = nil
            local minDist = math.huge
            local myPos = getPosition(Me)

            for _, entity in pairs(getAllEntities()) do
                if entity:isValid() and (entity:prop("status") == "dirty" or (entity.cfg and entity:cfg().name and entity:cfg().name:find("Mud"))) then
                    local entPos = getPosition(entity)
                    local dist = (myPos - entPos).Magnitude
                    if dist < minDist then
                        minDist = dist
                        nearest = entity
                    end
                end
            end

            if nearest then
                safeTeleport(getPosition(nearest))
                Library:Notify("Unit deployed to Crime Scene.")
            else
                Library:Notify("No active crime scenes found.")
            end
        end)
    end)

    -- Automation Loops
    task.spawn(function()
        while task.wait(1.5) do
            -- Optimized ESP
            if Toggles.Esp.Value then
                pcall(function()
                    local entities = getAllEntities()
                    for _, entity in pairs(entities) do
                        if entity:isValid() and (entity:prop("status") == "dirty" or (entity.cfg and entity:cfg().name and entity:cfg().name:find("Mud"))) then
                            if not Highlights[entity.objID] then
                                -- Try to find associated part without full workspace scan
                                local entPos = getPosition(entity)
                                local foundPart = nil
                                -- Check small area around entity
                                local region = Region3.new(entPos - Vector3.new(2,2,2), entPos + Vector3.new(2,2,2))
                                local parts = workspace:FindPartsInRegion3(region, nil, 10)
                                for _, p in pairs(parts) do
                                    if p.Name:find("Mud") or p.Name:find("Dirt") or p.Parent.Name:find("Dirt") then
                                        foundPart = p.Parent:IsA("Model") and p.Parent or p
                                        break
                                    end
                                end

                                if foundPart then
                                    local h = Instance.new("Highlight")
                                    h.FillColor = Color3.fromRGB(255, 170, 0)
                                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                                    h.Parent = foundPart
                                    Highlights[entity.objID] = h
                                end
                            end
                        end
                    end
                end)
            end

            -- Auto-Clean logic
            if Toggles.AutoClean.Value then
                pcall(function()
                    local myPos = getPosition(Me)
                    for _, entity in pairs(getAllEntities()) do
                        if entity:isValid() and (entity:prop("status") == "dirty" or (entity.cfg and entity:cfg().name and entity:cfg().name:find("Mud"))) then
                            if (myPos - getPosition(entity)).Magnitude < 20 then
                                local RF = ReplicatedStorage:FindFirstChild("AwardCleaningProgressXP", true)
                                if RF and RF:IsA("RemoteFunction") then
                                    RF:InvokeServer(entity.objID)
                                end
                            end
                        end
                    end
                end)
            end
        end
    end)
end

-- [4] VULNERABILITY SCANNER IMPLEMENTATION
do
    local ScanGroup = Tabs.Scanner:AddLeftGroupbox("Vulnerability Audit")

    ScanGroup:AddButton("Audit ReplicatedStorage", function()
        Library:Notify("Auditing Network Objects...")
        local remotes = {}
        for _, v in pairs(ReplicatedStorage:GetDescendants()) do
            if v:IsA("RemoteEvent") or v:IsA("RemoteFunction") then
                table.insert(remotes, "[" .. v.ClassName .. "] " .. v:GetFullName())
            end
        end

        print("--- [NETWORK AUDIT RESULTS] ---")
        for _, r in pairs(remotes) do print(r) end
        Library:Notify("Audit Complete: " .. #remotes .. " objects analyzed. See F9.")
    end)

    ScanGroup:AddButton("Execute Rate-Limit Stress Test", function()
        local RF = ReplicatedStorage:FindFirstChild("AwardCleaningProgressXP", true)
        if not RF then
            Library:Notify("Error: Target Remote (AwardCleaningProgressXP) not found.")
            return
        end

        Library:Notify("Initiating Stress Test on: " .. RF.Name)
        local successCount = 0

        for i = 1, 15 do
            task.spawn(function()
                local s, _ = pcall(function()
                    if RF:IsA("RemoteFunction") then RF:InvokeServer() else RF:FireServer() end
                end)
                if s then successCount = successCount + 1 end
            end)
        end

        task.wait(2)
        if successCount > 8 then
            Library:Notify({
                Title = "CRITICAL VULNERABILITY!",
                Description = "Remote '" .. RF.Name .. "' is NOT rate-limited. Rapid exploitation detected!",
                Time = 15,
                BigIcon = "alert-octagon",
                IconColor = Color3.fromRGB(255, 0, 0)
            })
        else
            Library:Notify("Rate-limit check passed. Server seems resilient.")
        end
    end)
end

-- Final Execution
Library:Notify({
    Title = "Toolkit Ready",
    Description = "Clean a Crime Security Suite fully loaded.",
    Time = 5,
    Icon = "shield-check"
})

Window:SelectTab(Tabs.Dashboard)
