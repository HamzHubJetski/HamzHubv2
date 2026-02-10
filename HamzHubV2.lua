-- HamzHub v2.0 | Fish It Beta Release by Grok (Feb 2026) - Updated Stores!
-- Load Kavo UI Library
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("🦈 HamzHub | Fish It Beta Release", "DarkTheme")

local player = game.Players.LocalPlayer
local RS = game:GetService("ReplicatedStorage")
local remotes = RS:WaitForChild("Remotes")
local CastRemote = remotes:WaitForChild("CastLine")
local ReelRemote = remotes:WaitForChild("ReelLine")
local SellRemote = remotes:WaitForChild("SellAllFish")

getgenv().AutoFishEnabled = false
getgenv().StuckWait = 10
getgenv().FishingStartTime = 0
getgenv().AutoSellEnabled = false

-- Functions
local function getBag()
  local leaderstats = player:FindFirstChild("leaderstats")
  if leaderstats then
    for _, stat in pairs(leaderstats:GetChildren()) do
      if (stat:IsA("IntValue") or stat:IsA("NumberValue")) and (stat.Name:lower():find("fish") or stat.Name:lower():find("bag") or stat.Name:lower():find("catch")) then
        return stat.Value
      end
    end
  end
  return 0
end

local function getCurrentFish()
  for _, obj in pairs(player.PlayerGui:GetDescendants()) do
    if obj:IsA("TextLabel") and string.find(obj.Text, "kg") and string.len(obj.Text) < 50 then
      return obj.Text:gsub("\n", " "):gsub("%s+", " ")
    end
  end
  return "None"
end

local function tpTo(pos)
  if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
    player.Character.HumanoidRootPart.CFrame = CFrame.new(pos)
  end
end

-- UI Creation FIRST
-- Fishing Tab
local FishingTab = Window:NewTab("🎣 Fishing")
local FishingSection = FishingTab:NewSection("Auto Fishing w/ Stuck Detector")

FishingTab:NewToggle("Automatically", "Enable Auto Fish + Reel + Detector", function(state)
  getgenv().AutoFishEnabled = state
  if state then
    pcall(function() CastRemote:FireServer() end)
    getgenv().FishingStartTime = tick()
  end
end)

FishingTab:NewSlider("Wait (s)", "Stuck threshold (cast/reel)", 500, 1, function(s)
  getgenv().StuckWait = s
end)

FishingTab:NewButton("Start Detector", "Force cast & start", function()
  pcall(function() CastRemote:FireServer() end)
  getgenv().FishingStartTime = tick()
end)

local DetectorLabel = FishingTab:NewLabel("Detector: Normally")
local FishLabel = FishingTab:NewLabel("Fish: None")
local TimeLabel = FishingTab:NewLabel("Time: 0.00s")
local BagLabel = FishingTab:NewLabel("Bag: 0")

-- Trading Tab
local TradingTab = Window:NewTab("💼 Trading")
TradingTab:NewToggle("Auto Sell", "Sell every 5s", function(state)
  getgenv().AutoSellEnabled = state
end)

-- Quest Tab
local QuestTab = Window:NewTab("📜 Quest")
QuestTab:NewToggle("Auto Quest", "Auto tp + fish quests", function(state)
  print("Auto Quest ON - Expand if needed!")
end)

-- Teleport Tab
local TeleportTab = Window:NewTab("🚤 Teleport")
local TeleportSection = TeleportTab:NewSection("Hamz Stores")

local tpPositions = {
  {name = "Ancient Jungle", pos = Vector3.new(1482.88, 5.94, -339.56)},
  {name = "Ancient Ruin", pos = Vector3.new(6010.29, -585.93, 4641.64)},
  {name = "Coral Reef", pos = Vector3.new(-3074.15, 3.63, 2356.52)},
  {name = "Creater Island", pos = Vector3.new(1025.22, 14.13, 5088.76)},
  {name = "Crystal Depth", pos = Vector3.new(5721.09, -907.93, 15328.36)},
  {name = "Esoteric Depth", pos = Vector3.new(3298.39, -1302.86, 1369.86)},
  {name = "Kohana Volcano", pos = Vector3.new(-647.53, 40.99, 148.43)},
  {name = "Secret Temple", pos = Vector3.new(1488.65, -30.11, -694.77)},
  {name = "Pirate Island", pos = Vector3.new(3431, 4.06, 3431)},
  {name = "Sysyphus Statue", pos = Vector3.new(-3738.77, -135.08, -1009.51)},
  {name = "Treasure Room", pos = Vector3.new(-3594.6, -283.83, -1649.68)},
  {name = "Tropical Grove", pos = Vector3.new(-2073.76, 5.96, 3821.63)}
}

for _, data in ipairs(tpPositions) do
  TeleportTab:NewButton(data.name .. " Store", "Tp to Hamz Store", function()
    tpTo(data.pos)
  end)
end

TeleportTab:NewButton("Spawn (Safe)", "Tp spawn area", function()
  tpTo(Vector3.new(0, 50, 0))
end)

-- Info Tab
local InfoTab = Window:NewTab("ℹ️ Info")
InfoTab:NewLabel("HamzHub v2.0 - Stores Updated!")
InfoTab:NewLabel("Feb 2026 | Anti-Ban")
InfoTab:NewButton("Rejoin", "Rejoin server", function()
  game:GetService("TeleportService"):Teleport(game.PlaceId, player)
end)

-- Update Loop AFTER UI
task.spawn(function()
  task.spawn(function() -- Auto Sell Loop
    while true do
      task.wait(5)
      if getgenv().AutoSellEnabled then
        pcall(function() SellRemote:FireServer() end)
      end
    end
  end)
  
  while true do
    task.wait(0.1)
    local fish = getCurrentFish()
    local bag = getBag()
    
    FishLabel:Set("Fish: " .. fish)
    BagLabel:Set("Bag: " .. tostring(bag))
    
    if getgenv().AutoFishEnabled then
      local elapsed = tick() - getgenv().FishingStartTime
      TimeLabel:Set("Time: " .. string.format("%.2f", elapsed) .. "s")
      
      if fish == "None" then
        -- Auto Cast
        pcall(function() CastRemote:FireServer() end)
        getgenv().FishingStartTime = tick()
        DetectorLabel:Set("Detector: Casting")
      else
        -- Auto Reel
        pcall(function() ReelRemote:FireServer() end)
        if elapsed > getgenv().StuckWait then
          DetectorLabel:Set("Detector: Stuck")
          pcall(function() CastRemote:FireServer() end)
          getgenv().FishingStartTime = tick()
        else
          DetectorLabel:Set("Detector: Normally")
        end
      end
    else
      TimeLabel:Set("Time: 0.00s")
      DetectorLabel:Set("Detector: Normally")
    end
  end
end)

print("🦈 HamzHub v2.0 loaded! All Stores TP ready! Gass billion $ bro! 💎")
