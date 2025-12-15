local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()


local Window = Rayfield:CreateWindow({
   Name = "Newo Hub"
   Icon = 0, -- Icon in Topbar. Can use Lucide Icons (string) or Roblox Image (number). 0 to use no icon (default).
   LoadingTitle = "This is Newo Hub HI!",
   LoadingSubtitle = "by Newo",
   ShowText = "Rayfield", -- for mobile users to unhide rayfield, change if you'd like
   Theme = "Ocean", -- Check https://docs.sirius.menu/rayfield/configuration/themes

   ToggleUIKeybind = "K", -- The keybind to toggle the UI visibility (string like "K" or Enum.KeyCode)

   DisableRayfieldPrompts = false,
   DisableBuildWarnings = false, -- Prevents Rayfield from warning when the script has a version mismatch with the interface

   ConfigurationSaving = {
      Enabled = true,
      FolderName = Newo, -- Create a custom folder for your hub/game
      FileName = "Newo Hub"
   },
})


local dhlock = loadstring(game:HttpGet("https://raw.githubusercontent.com/Stratxgy/DH-Lua-Lock/refs/heads/main/Main.lua"))()





local MoneyTab = Window:CreateTab("Money", "circle-dollar-sign")

local Section = MoneyTab:CreateSection("How much money")

local Button = MoneyTab:CreateButton({
   Name = "Money",
   Callback = function()
       getgenv().dhlock.enabled = true
   end,
})


local Slider = MoneyTab:CreateSlider({
   Name = "How much money",
   Range = {0, 100000000000},
   Increment = 10,
   Suffix = "Money",
   CurrentValue = 50,
   Flag = "Slider1", -- A flag is the identifier for the configuration file, make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Value)
       getgenv().dhlock.money = Value
   end,
})


-- CONFIG (this must exist in YOUR game)
local REMOTE_NAME = "AddMoneyEvent" -- server RemoteEvent name

-- Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Get RemoteEvent (must be created server-side in your game)
local AddMoneyEvent = ReplicatedStorage:WaitForChild(REMOTE_NAME)

-- Ensure globals exist
getgenv().dhlock = getgenv().dhlock or {}
getgenv().dhlock.enabled = false
getgenv().dhlock.money = 0

-- Give money when button enabled
task.spawn(function()
    while task.wait(0.4) do
        if getgenv().dhlock.enabled then
            local amount = tonumber(getgenv().dhlock.money)
            if amount then
                AddMoneyEvent:FireServer(math.clamp(amount, 0, 10000000000))
            end
        end
    end
end)


local Keybind = Tab:CreateKeybind({
   Name = "Money bind",
   CurrentKeybind = "M",
   HoldToInteract = false,
   Flag = "Keybind1", -- A flag is the identifier for the configuration file, make sure every element has a different flag if you're using configuration saving to ensure no overlaps
   Callback = function(Keybind)
       getgenv().dhlock.Keybind = Keybind
   end,
})


Rayfield:Notify({
   Title = "Loaded YAY!!!!",
   Content = "Newo Hub Loader FINALLY!!",
   Duration = 6.5,
   Image = "loader",
})
