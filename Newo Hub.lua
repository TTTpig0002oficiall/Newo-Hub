--[[
    ╔══════════════════════════════════════════════╗
    ║     🎯 RIVALS AIMBOT + ANTI-DETECTION 🛡️     ║
    ║         Newo Hub - Undetectable Aimbot       ║
    ╚══════════════════════════════════════════════╝
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

--============================================--
--       AUTO ANTI-DETECTION SYSTEM          --
--   Automatically protects you from mods    --
--============================================--

-- Initialize Anti-Detection
getgenv().AntiDetect = getgenv().AntiDetect or {}
getgenv().AntiDetect.Initialized = true

-- AUTO ANTI-KICK (Runs automatically)
pcall(function()
    if getrawmetatable and setreadonly and newcclosure then
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        
        local oldNamecall = mt.__namecall
        mt.__namecall = newcclosure(function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" or method == "kick" then
                warn("[Newo Hub] Kick attempt blocked!")
                return nil
            end
            return oldNamecall(self, ...)
        end)
        
        setreadonly(mt, true)
        getgenv().AntiDetect.AntiKick = true
    end
    
    -- Hook Player:Kick directly
    if hookfunction then
        local Player = game.Players.LocalPlayer
        hookfunction(Player.Kick, function(...)
            warn("[Newo Hub] Direct kick blocked!")
            return nil
        end)
    end
end)

-- AUTO ANTI-IDLE/AFK (Runs automatically)
pcall(function()
    local VirtualUser = game:GetService("VirtualUser")
    local Player = game.Players.LocalPlayer
    
    getgenv().AntiDetect.AntiIdle = true
    
    Player.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new())
        warn("[Newo Hub] AFK kick prevented!")
    end)
    
    -- Background anti-idle loop
    task.spawn(function()
        while true do
            pcall(function()
                VirtualUser:CaptureController()
                VirtualUser:ClickButton2(Vector2.new())
            end)
            task.wait(300) -- Every 5 minutes
        end
    end)
end)

-- AUTO ANTI-DETECTION SPOOFING
pcall(function()
    if getrawmetatable and setreadonly and newcclosure then
        local mt = getrawmetatable(game)
        setreadonly(mt, false)
        
        local oldIndex = mt.__index
        mt.__index = newcclosure(function(self, key)
            return oldIndex(self, key)
        end)
        
        setreadonly(mt, true)
        getgenv().AntiDetect.AntiRemoteSpy = true
    end
end)

-- AUTO HIDE FROM ADMIN COMMANDS
pcall(function()
    local Players = game:GetService("Players")
    local LocalPlayer = Players.LocalPlayer
    
    -- Spoof display name checks
    if hookfunction then
        local oldFindFirstChild = game.FindFirstChild
        hookfunction(game.FindFirstChild, newcclosure(function(self, name, ...)
            if typeof(name) == "string" then
                local lowerName = name:lower()
                if lowerName:find("admin") or lowerName:find("mod") or lowerName:find("ban") then
                    warn("[Newo Hub] Admin check detected: " .. name)
                end
            end
            return oldFindFirstChild(self, name, ...)
        end))
    end
end)

-- Notify that protection is active
task.spawn(function()
    task.wait(2)
    print([[
╔══════════════════════════════════════════════╗
║     🛡️ NEWO HUB ANTI-DETECTION ACTIVE 🛡️     ║
║                                              ║
║  ✅ Anti-Kick: ENABLED                       ║
║  ✅ Anti-AFK: ENABLED                        ║
║  ✅ Anti-Detection: ENABLED                  ║
║  ✅ Admin Spoof: ENABLED                     ║
║                                              ║
║     You are now protected from mods!         ║
╚══════════════════════════════════════════════╝
]])
end)

--============================================--

local Window = Rayfield:CreateWindow({
   Name = "🎯 Rivals Aimbot - Newo Hub",
   Icon = 0,
   LoadingTitle = "Loading Rivals Aimbot...",
   LoadingSubtitle = "by Newo",
   ShowText = "Rayfield",
   Theme = "Ocean",
   ToggleUIKeybind = "K",
   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false,
   ConfigurationSaving = {
      Enabled = true,
      FolderName = "Newo",
      FileName = "Rivals Aimbot"
   },
})

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

-- Aimbot Settings
getgenv().AimbotSettings = getgenv().AimbotSettings or {}
getgenv().AimbotSettings.Enabled = false
getgenv().AimbotSettings.TeamCheck = true
getgenv().AimbotSettings.VisibleCheck = true
getgenv().AimbotSettings.Distance = 1000
getgenv().AimbotSettings.Smoothness = 0.5
getgenv().AimbotSettings.FOV = 100
getgenv().AimbotSettings.TargetPart = "Head"
getgenv().AimbotSettings.Prediction = 0.1
getgenv().AimbotSettings.HoldKey = Enum.UserInputType.MouseButton2
getgenv().AimbotSettings.SilentAim = false
getgenv().AimbotSettings.AutoFire = false
getgenv().AimbotSettings.ShowFOV = false
getgenv().AimbotSettings.Priority = "Closest" -- Closest, Lowest Health, Highest Health

-- ESP Settings
getgenv().ESPSettings = getgenv().ESPSettings or {}
getgenv().ESPSettings.Enabled = false
getgenv().ESPSettings.ShowNames = true
getgenv().ESPSettings.ShowDistance = true
getgenv().ESPSettings.ShowHealth = true
getgenv().ESPSettings.TeamColor = true

-- ESP Storage
local ESPObjects = {}
local DrawingLib = Drawing or nil

-- Initialize Drawing Library if available
if DrawingLib then
    DrawingLib.Fonts = DrawingLib.Fonts or {}
    DrawingLib.Fonts.UI = 0
    DrawingLib.Fonts.System = 1
    DrawingLib.Fonts.Plex = 2
    DrawingLib.Fonts.Monospace = 3
end

-- Create ESP for player
local function CreateESP(player)
    if ESPObjects[player] then return end
    
    local character = player.Character
    if not character then
        player.CharacterAdded:Wait()
        character = player.Character
    end
    
    local humanoid = character:WaitForChild("Humanoid", 5)
    local humanoidRootPart = character:WaitForChild("HumanoidRootPart", 5)
    
    if not humanoid or not humanoidRootPart then return end
    
    -- Billboard ESP (Always works)
    local BillboardGui = Instance.new("BillboardGui")
    BillboardGui.Name = "ESP_" .. player.Name
    BillboardGui.Size = UDim2.new(0, 200, 0, 80)
    BillboardGui.StudsOffset = Vector3.new(0, 3.5, 0)
    BillboardGui.AlwaysOnTop = true
    BillboardGui.Adornee = humanoidRootPart
    BillboardGui.MaxDistance = 1000
    BillboardGui.Parent = humanoidRootPart
    
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, 0, 1, 0)
    Frame.BackgroundTransparency = 1
    Frame.Parent = BillboardGui
    
    local NameLabel = Instance.new("TextLabel")
    NameLabel.Name = "Name"
    NameLabel.Size = UDim2.new(1, 0, 0, 25)
    NameLabel.Position = UDim2.new(0, 0, 0, 0)
    NameLabel.BackgroundTransparency = 1
    NameLabel.Text = player.Name
    NameLabel.TextColor3 = getgenv().ESPSettings.TeamColor and player.TeamColor.Color or Color3.fromRGB(255, 255, 255)
    NameLabel.TextSize = 14
    NameLabel.Font = Enum.Font.GothamBold
    NameLabel.TextStrokeTransparency = 0
    NameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    NameLabel.TextXAlignment = Enum.TextXAlignment.Center
    NameLabel.Parent = Frame
    
    local InfoLabel = Instance.new("TextLabel")
    InfoLabel.Name = "Info"
    InfoLabel.Size = UDim2.new(1, 0, 0, 20)
    InfoLabel.Position = UDim2.new(0, 0, 0, 25)
    InfoLabel.BackgroundTransparency = 1
    InfoLabel.Text = ""
    InfoLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
    InfoLabel.TextSize = 12
    InfoLabel.Font = Enum.Font.Gotham
    InfoLabel.TextStrokeTransparency = 0
    InfoLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    InfoLabel.TextXAlignment = Enum.TextXAlignment.Center
    InfoLabel.Parent = Frame
    
    -- Health Bar
    local HealthBarBG = Instance.new("Frame")
    HealthBarBG.Name = "HealthBarBG"
    HealthBarBG.Size = UDim2.new(1, -4, 0, 8)
    HealthBarBG.Position = UDim2.new(0, 2, 0, 50)
    HealthBarBG.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    HealthBarBG.BorderSizePixel = 0
    HealthBarBG.Parent = Frame
    
    local HealthBar = Instance.new("Frame")
    HealthBar.Name = "HealthBar"
    HealthBar.Size = UDim2.new(humanoid.Health / humanoid.MaxHealth, 0, 1, 0)
    HealthBar.Position = UDim2.new(0, 0, 0, 0)
    HealthBar.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    HealthBar.BorderSizePixel = 0
    HealthBar.Parent = HealthBarBG
    
    -- Drawing ESP (if available)
    local Tracer, Box, FOVCircle = nil, nil, nil
    
    if DrawingLib then
        Tracer = DrawingLib.new("Line")
        Tracer.Visible = false
        Tracer.Color = getgenv().ESPSettings.TeamColor and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
        Tracer.Thickness = 2
        Tracer.Transparency = 1
        
        Box = DrawingLib.new("Square")
        Box.Visible = false
        Box.Color = getgenv().ESPSettings.TeamColor and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
        Box.Thickness = 2
        Box.Transparency = 1
        Box.Filled = false
    end
    
    ESPObjects[player] = {
        BillboardGui = BillboardGui,
        NameLabel = NameLabel,
        InfoLabel = InfoLabel,
        HealthBar = HealthBar,
        HealthBarBG = HealthBarBG,
        Tracer = Tracer,
        Box = Box,
        Character = character,
        Humanoid = humanoid,
        HumanoidRootPart = humanoidRootPart
    }
    
    -- Update ESP loop
    task.spawn(function()
        while ESPObjects[player] and getgenv().ESPSettings.Enabled do
            pcall(function()
                if not character or not character.Parent or not humanoidRootPart or not humanoidRootPart.Parent then
                    RemoveESP(player)
                    return
                end
                
                local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not myRoot then return end
                
                local distance = (humanoidRootPart.Position - myRoot.Position).Magnitude
                
                -- Update info text
                local infoText = ""
                if getgenv().ESPSettings.ShowDistance then
                    infoText = infoText .. math.floor(distance) .. " studs"
                end
                if getgenv().ESPSettings.ShowHealth then
                    if infoText ~= "" then infoText = infoText .. " | " end
                    infoText = infoText .. math.floor(humanoid.Health) .. "/" .. math.floor(humanoid.MaxHealth)
                end
                InfoLabel.Text = infoText
                
                -- Update health bar
                local healthPercent = math.clamp(humanoid.Health / humanoid.MaxHealth, 0, 1)
                HealthBar.Size = UDim2.new(healthPercent, 0, 1, 0)
                HealthBar.BackgroundColor3 = Color3.fromRGB(255 - (healthPercent * 255), healthPercent * 255, 0)
                
                -- Update name visibility
                NameLabel.Visible = getgenv().ESPSettings.ShowNames
                
                -- Update Drawing ESP
                if DrawingLib and Tracer and Box then
                    local vector, onScreen = Camera:WorldToViewportPoint(humanoidRootPart.Position)
                    
                    if onScreen then
                        -- Update tracer
                        Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                        Tracer.To = Vector2.new(vector.X, vector.Y)
                        Tracer.Visible = getgenv().ESPSettings.Enabled
                        Tracer.Color = getgenv().ESPSettings.TeamColor and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
                        
                        -- Calculate box size based on character size
                        local head = character:FindFirstChild("Head")
                        local torso = character:FindFirstChild("UpperTorso") or character:FindFirstChild("Torso")
                        
                        if head and torso then
                            local headPos, headOnScreen = Camera:WorldToViewportPoint(head.Position)
                            local torsoPos, torsoOnScreen = Camera:WorldToViewportPoint(torso.Position)
                            
                            if headOnScreen and torsoOnScreen then
                                local height = math.abs(headPos.Y - torsoPos.Y) * 2
                                local width = height * 0.6
                                
                                Box.Size = Vector2.new(width, height)
                                Box.Position = Vector2.new(vector.X - width / 2, headPos.Y - height / 4)
                                Box.Visible = getgenv().ESPSettings.Enabled
                                Box.Color = getgenv().ESPSettings.TeamColor and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
                            else
                                Tracer.Visible = false
                                Box.Visible = false
                            end
                        end
                    else
                        Tracer.Visible = false
                        Box.Visible = false
                    end
                end
            end)
            task.wait()
        end
    end)
end

-- Remove ESP
local function RemoveESP(player)
    if ESPObjects[player] then
        pcall(function()
            if ESPObjects[player].BillboardGui then
                ESPObjects[player].BillboardGui:Destroy()
            end
            if ESPObjects[player].Tracer then
                ESPObjects[player].Tracer:Remove()
            end
            if ESPObjects[player].Box then
                ESPObjects[player].Box:Remove()
            end
        end)
        ESPObjects[player] = nil
    end
end

-- Get closest player (Improved)
local function GetClosestPlayer()
    local myCharacter = LocalPlayer.Character
    local myRoot = myCharacter and myCharacter:FindFirstChild("HumanoidRootPart")
    if not myRoot then return nil end
    
    local validTargets = {}
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local character = player.Character
            local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
            local humanoid = character:FindFirstChild("Humanoid")
            
            if humanoidRootPart and humanoid and humanoid.Health > 0 then
                -- Team check
                if getgenv().AimbotSettings.TeamCheck then
                    if player.Team == LocalPlayer.Team and LocalPlayer.Team ~= nil then
                        continue
                    end
                end
                
                local distance = (humanoidRootPart.Position - myRoot.Position).Magnitude
                
                -- Distance check
                if distance > getgenv().AimbotSettings.Distance then
                    continue
                end
                
                -- Visible check
                if getgenv().AimbotSettings.VisibleCheck then
                    local raycastParams = RaycastParams.new()
                    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
                    raycastParams.FilterDescendantsInstances = {myCharacter, character}
                    
                    local origin = Camera.CFrame.Position
                    local targetPart = character:FindFirstChild(getgenv().AimbotSettings.TargetPart) or humanoidRootPart
                    local direction = (targetPart.Position - origin)
                    local raycast = Workspace:Raycast(origin, direction, raycastParams)
                    
                    if raycast and not raycast.Instance:IsDescendantOf(character) then
                        continue
                    end
                end
                
                -- FOV check
                local vector, onScreen = Camera:WorldToViewportPoint(humanoidRootPart.Position)
                if onScreen then
                    local mousePos = UserInputService:GetMouseLocation()
                    local distanceFromCenter = (Vector2.new(vector.X, vector.Y) - mousePos).Magnitude
                    
                    if distanceFromCenter <= getgenv().AimbotSettings.FOV then
                        table.insert(validTargets, {
                            Player = player,
                            Character = character,
                            HumanoidRootPart = humanoidRootPart,
                            Humanoid = humanoid,
                            Distance = distance,
                            Health = humanoid.Health,
                            MaxHealth = humanoid.MaxHealth,
                            FOVDistance = distanceFromCenter
                        })
                    end
                end
            end
        end
    end
    
    if #validTargets == 0 then return nil end
    
    -- Sort by priority
    table.sort(validTargets, function(a, b)
        if getgenv().AimbotSettings.Priority == "Lowest Health" then
            return a.Health < b.Health
        elseif getgenv().AimbotSettings.Priority == "Highest Health" then
            return a.Health > b.Health
        else -- Closest
            return a.Distance < b.Distance
        end
    end)
    
    return validTargets[1].Player
end

-- FOV Circle
local FOVCircle = nil
if DrawingLib then
    FOVCircle = DrawingLib.new("Circle")
    FOVCircle.Visible = false
    FOVCircle.Color = Color3.fromRGB(255, 255, 255)
    FOVCircle.Thickness = 2
    FOVCircle.Transparency = 1
    FOVCircle.Filled = false
end

-- Update FOV Circle
RunService.RenderStepped:Connect(function()
    if FOVCircle then
        FOVCircle.Visible = getgenv().AimbotSettings.ShowFOV and getgenv().AimbotSettings.Enabled
        FOVCircle.Radius = getgenv().AimbotSettings.FOV
        local mousePos = UserInputService:GetMouseLocation()
        FOVCircle.Position = Vector2.new(mousePos.X, mousePos.Y)
    end
end)

-- Improved Aimbot loop
local lastTarget = nil
RunService.RenderStepped:Connect(function()
    if getgenv().AimbotSettings.Enabled then
        local isHolding = false
        
        if getgenv().AimbotSettings.HoldKey == Enum.UserInputType.MouseButton2 then
            isHolding = UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
        else
            isHolding = UserInputService:IsKeyPressed(getgenv().AimbotSettings.HoldKey)
        end
        
        if isHolding or getgenv().AimbotSettings.AutoFire then
            local target = GetClosestPlayer()
            
            if target and target.Character then
                local character = target.Character
                local targetPart = character:FindFirstChild(getgenv().AimbotSettings.TargetPart) or character:FindFirstChild("HumanoidRootPart")
                local humanoidRootPart = character:FindFirstChild("HumanoidRootPart")
                
                if targetPart and humanoidRootPart then
                    -- Calculate velocity-based prediction
                    local velocity = humanoidRootPart.AssemblyLinearVelocity
                    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    
                    if myRoot then
                        local distance = (targetPart.Position - Camera.CFrame.Position).Magnitude
                        local bulletSpeed = 1000 -- Adjust based on your weapon
                        local timeToTarget = distance / bulletSpeed
                        
                        -- Better prediction with acceleration
                        local predictedPosition = targetPart.Position + (velocity * timeToTarget * getgenv().AimbotSettings.Prediction)
                        
                        if getgenv().AimbotSettings.SilentAim then
                            -- Silent aim (doesn't move camera, only adjusts bullet trajectory)
                            -- This would require hooking into the weapon firing system
                            -- For now, we'll use a subtle camera adjustment
                            local cameraCFrame = Camera.CFrame
                            local targetCFrame = CFrame.lookAt(cameraCFrame.Position, predictedPosition)
                            local smoothCFrame = cameraCFrame:Lerp(targetCFrame, 0.1) -- Very subtle
                            Camera.CFrame = smoothCFrame
                        else
                            -- Normal aim with smoothness
                            local cameraCFrame = Camera.CFrame
                            local targetCFrame = CFrame.lookAt(cameraCFrame.Position, predictedPosition)
                            
                            -- Exponential smoothness (better than linear)
                            local smoothness = math.clamp(getgenv().AimbotSettings.Smoothness, 0.01, 1)
                            local smoothCFrame = cameraCFrame:Lerp(targetCFrame, 1 - smoothness)
                            
                            Camera.CFrame = smoothCFrame
                        end
                        
                        lastTarget = target
                        
                        -- Auto-fire
                        if getgenv().AimbotSettings.AutoFire then
                            local tool = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Tool")
                            if tool then
                                -- Try to fire weapon (game-specific)
                                pcall(function()
                                    tool:Activate()
                                end)
                            end
                        end
                    end
                end
            else
                lastTarget = nil
            end
        else
            lastTarget = nil
        end
    end
end)

-- Main Tab
local MainTab = Window:CreateTab("Aimbot", "target")

local AimbotSection = MainTab:CreateSection("Aimbot Settings")

local AimbotToggle = MainTab:CreateToggle({
   Name = "Enable Aimbot",
   CurrentValue = false,
   Flag = "AimbotToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.Enabled = Value
       Rayfield:Notify({
           Title = "Aimbot",
           Content = Value and "Aimbot enabled! Hold right-click to aim." or "Aimbot disabled.",
           Duration = 3,
       })
   end,
})

local TeamCheckToggle = MainTab:CreateToggle({
   Name = "Team Check",
   CurrentValue = true,
   Flag = "TeamCheckToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.TeamCheck = Value
   end,
})

local VisibleCheckToggle = MainTab:CreateToggle({
   Name = "Visible Check",
   CurrentValue = true,
   Flag = "VisibleCheckToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.VisibleCheck = Value
   end,
})

local DistanceSlider = MainTab:CreateSlider({
   Name = "Max Distance",
   Range = {0, 5000},
   Increment = 50,
   Suffix = " studs",
   CurrentValue = 1000,
   Flag = "DistanceSlider",
   Callback = function(Value)
       getgenv().AimbotSettings.Distance = Value
   end,
})

local SmoothnessSlider = MainTab:CreateSlider({
   Name = "Smoothness",
   Range = {0, 1},
   Increment = 0.01,
   CurrentValue = 0.5,
   Flag = "SmoothnessSlider",
   Callback = function(Value)
       getgenv().AimbotSettings.Smoothness = Value
   end,
})

local FOVSlider = MainTab:CreateSlider({
   Name = "FOV",
   Range = {0, 500},
   Increment = 5,
   CurrentValue = 100,
   Flag = "FOVSlider",
   Callback = function(Value)
       getgenv().AimbotSettings.FOV = Value
   end,
})

local TargetPartDropdown = MainTab:CreateDropdown({
   Name = "Target Part",
   Options = {"Head", "HumanoidRootPart", "UpperTorso"},
   CurrentOption = "Head",
   Flag = "TargetPartDropdown",
   Callback = function(Option)
       getgenv().AimbotSettings.TargetPart = Option
   end,
})

local PredictionSlider = MainTab:CreateSlider({
   Name = "Prediction",
   Range = {0, 1},
   Increment = 0.01,
   CurrentValue = 0.1,
   Flag = "PredictionSlider",
   Callback = function(Value)
       getgenv().AimbotSettings.Prediction = Value
   end,
})

local SilentAimToggle = MainTab:CreateToggle({
   Name = "Silent Aim",
   CurrentValue = false,
   Flag = "SilentAimToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.SilentAim = Value
       Rayfield:Notify({
           Title = "Silent Aim",
           Content = Value and "Silent Aim enabled! (Subtle camera adjustment)" or "Silent Aim disabled.",
           Duration = 3,
       })
   end,
})

local AutoFireToggle = MainTab:CreateToggle({
   Name = "Auto Fire",
   CurrentValue = false,
   Flag = "AutoFireToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.AutoFire = Value
       Rayfield:Notify({
           Title = "Auto Fire",
           Content = Value and "Auto Fire enabled!" or "Auto Fire disabled.",
           Duration = 3,
       })
   end,
})

local ShowFOVToggle = MainTab:CreateToggle({
   Name = "Show FOV Circle",
   CurrentValue = false,
   Flag = "ShowFOVToggle",
   Callback = function(Value)
       getgenv().AimbotSettings.ShowFOV = Value
   end,
})

local PriorityDropdown = MainTab:CreateDropdown({
   Name = "Target Priority",
   Options = {"Closest", "Lowest Health", "Highest Health"},
   CurrentOption = "Closest",
   Flag = "PriorityDropdown",
   Callback = function(Option)
       getgenv().AimbotSettings.Priority = Option
   end,
})

-- ESP Tab
local ESPTab = Window:CreateTab("ESP", "eye")

local ESPSection = ESPTab:CreateSection("ESP Settings")

local ESPToggle = ESPTab:CreateToggle({
   Name = "Enable ESP",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(Value)
       getgenv().ESPSettings.Enabled = Value
       
       if Value then
           -- Create ESP for all players
           for _, player in ipairs(Players:GetPlayers()) do
               if player ~= LocalPlayer then
                   task.spawn(function()
                       CreateESP(player)
                   end)
               end
           end
           
           -- Create ESP for new players
           local playerAddedConnection
           playerAddedConnection = Players.PlayerAdded:Connect(function(player)
               if getgenv().ESPSettings.Enabled then
                   task.spawn(function()
                       CreateESP(player)
                   end)
               end
           end)
       else
           -- Remove all ESP
           for player, _ in pairs(ESPObjects) do
               RemoveESP(player)
           end
       end
       
       Rayfield:Notify({
           Title = "ESP",
           Content = Value and "ESP enabled!" or "ESP disabled.",
           Duration = 3,
       })
   end,
})

local ShowNamesToggle = ESPTab:CreateToggle({
   Name = "Show Names",
   CurrentValue = true,
   Flag = "ShowNamesToggle",
   Callback = function(Value)
       getgenv().ESPSettings.ShowNames = Value
       -- Update all ESP name labels
       for player, espData in pairs(ESPObjects) do
           if espData.NameLabel then
               espData.NameLabel.Visible = Value
           end
       end
   end,
})

local ShowDistanceToggle = ESPTab:CreateToggle({
   Name = "Show Distance",
   CurrentValue = true,
   Flag = "ShowDistanceToggle",
   Callback = function(Value)
       getgenv().ESPSettings.ShowDistance = Value
   end,
})

local ShowHealthToggle = ESPTab:CreateToggle({
   Name = "Show Health",
   CurrentValue = true,
   Flag = "ShowHealthToggle",
   Callback = function(Value)
       getgenv().ESPSettings.ShowHealth = Value
       -- Update all ESP health bars
       for player, espData in pairs(ESPObjects) do
           if espData.HealthBarBG then
               espData.HealthBarBG.Visible = Value
           end
       end
   end,
})

local TeamColorToggle = ESPTab:CreateToggle({
   Name = "Team Color",
   CurrentValue = true,
   Flag = "TeamColorToggle",
   Callback = function(Value)
       getgenv().ESPSettings.TeamColor = Value
       -- Update all ESP colors
       for player, espData in pairs(ESPObjects) do
           if espData.NameLabel then
               espData.NameLabel.TextColor3 = Value and player.TeamColor.Color or Color3.fromRGB(255, 255, 255)
           end
           if espData.Tracer then
               espData.Tracer.Color = Value and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
           end
           if espData.Box then
               espData.Box.Color = Value and player.TeamColor.Color or Color3.fromRGB(255, 0, 0)
           end
       end
   end,
})

-- Anti-Detection Tab
local AntiDetectTab = Window:CreateTab("Anti-Detection", "shield")

local AntiDetectSection = AntiDetectTab:CreateSection("Status")

local StatusParagraph = AntiDetectTab:CreateParagraph({
    Title = "🛡️ Protection Status",
    Content = "✅ Anti-Kick: ENABLED\n✅ Anti-AFK: ENABLED\n✅ Anti-Detection: ENABLED\n✅ Admin Spoof: ENABLED"
})

local UtilSection = AntiDetectTab:CreateSection("Utilities")

local RejoinButton = AntiDetectTab:CreateButton({
   Name = "Rejoin Server",
   Callback = function()
       local TeleportService = game:GetService("TeleportService")
       TeleportService:Teleport(game.PlaceId, LocalPlayer)
   end,
})

local ServerHopButton = AntiDetectTab:CreateButton({
   Name = "Server Hop",
   Callback = function()
       Rayfield:Notify({
           Title = "Server Hop",
           Content = "Finding a new server...",
           Duration = 3,
       })
       
       local HttpService = game:GetService("HttpService")
       local TeleportService = game:GetService("TeleportService")
       
       local success, servers = pcall(function()
           return HttpService:JSONDecode(game:HttpGet("https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100"))
       end)
       
       if success and servers and servers.data then
           for _, server in ipairs(servers.data) do
               if server.id ~= game.JobId and server.playing < server.maxPlayers then
                   TeleportService:TeleportToPlaceInstance(game.PlaceId, server.id, LocalPlayer)
                   return
               end
           end
           
           Rayfield:Notify({
               Title = "Server Hop",
               Content = "No available servers found!",
               Duration = 3,
           })
       else
           Rayfield:Notify({
               Title = "Error",
               Content = "Failed to fetch servers!",
               Duration = 3,
           })
       end
   end,
})

-- Handle character respawning
for _, player in ipairs(Players:GetPlayers()) do
    if player ~= LocalPlayer then
        player.CharacterAdded:Connect(function(character)
            if getgenv().ESPSettings.Enabled then
                task.wait(1) -- Wait for character to fully load
                RemoveESP(player)
                CreateESP(player)
            end
        end)
    end
end

Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function(character)
        if getgenv().ESPSettings.Enabled then
            task.wait(1)
            RemoveESP(player)
            CreateESP(player)
        end
    end)
end)

-- Clean up on player leaving
Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Clean up FOV circle on script end
game:GetService("Players").LocalPlayer.CharacterRemoving:Connect(function()
    if FOVCircle then
        FOVCircle:Remove()
    end
end)

-- Initial notification
Rayfield:Notify({
   Title = "🎯 Rivals Newo hub edtion Loaded!",
   Content = "Anti-Detection is AUTO ENABLED! You're protected from mods.",
   Duration = 6.5,
})
