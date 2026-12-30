-- WOW Cracked Item Giver | Only for Ohio Game
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer
local RS = ReplicatedStorage

local genv = (typeof(getgenv)=="function" and getgenv()) or _G
genv.__wowItemGiver = genv.__wowItemGiver or {}
local store = genv.__wowItemGiver
store.injected = store.injected or {}

local function randomString(length)
    length = length or 16
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local out=""
    for i=1,length do
        local r=math.random(1,#chars)
        out=out..string.sub(chars,r,r)
    end
    return out
end

local function copyTable(t)
    local d={}
    for k,v in pairs(t) do d[k]=v end
    return d
end

local Devv = nil
do
    local ok,mod = pcall(function() return require(RS.devv) end)
    if ok and type(mod)=="table" and type(mod.load)=="function" then
        Devv = mod
    end
end

local function loadMod(name)
    if not Devv then return nil end
    local ok,v = pcall(function() return Devv.load(name) end)
    if ok then return v end
    return nil
end

local v3item = loadMod("v3item")
local inv = (type(v3item)=="table" and v3item.inventory) or nil

local function addToInventory(data)
    if not inv or type(data)~="table" then return false end
    if not data.guid then
        data.guid = randomString(32)
    end
    store.injected[data.guid] = data
    if inv.add then
        pcall(function() inv.add(data,false) end)
    end
    if inv.currentItemsData then
        table.insert(inv.currentItemsData,data)
    end
    if inv.rerender then
        pcall(function() inv:rerender() end)
    end
    return true
end

local getItemBin = function()
    local d = RS:FindFirstChild("devv")
    for _,seg in ipairs({"shared","Indicies","v3items","bin"}) do
        if not d then return nil end
        d = d:FindFirstChild(seg)
    end
    return d
end

local function scanItemNames()
    local names={}
    local bin = getItemBin()
    if bin then
        for _,v in ipairs(bin:GetDescendants()) do
            if v:IsA("ModuleScript") then
                table.insert(names,v.Name)
            end
        end
    end
    table.sort(names)
    return names
end

local function resolveItemData(name)
    local bin = getItemBin()
    if not bin then return nil end
    local node = bin:FindFirstChild(name,true)
    if not node or not node:IsA("ModuleScript") then return nil end
    local ok,d = pcall(require,node)
    if not ok or type(d)~="table" then return nil end
    if type(d.items)=="table" and type(d.items[name])=="table" then
        local e = d.items[name]
        if type(e.data)=="table" then d=e.data else d=e end
    elseif type(d.data)=="table" then
        d = d.data
    end
    return d
end

local function giveItem(name)
    if not inv or type(name)~="string" or name=="" then
        return false,"Module not loaded or empty name"
    end
    local data = resolveItemData(name)
    if not data then
        return false,"Item not found: "..tostring(name)
    end
    local item = copyTable(data)
    item.guid = randomString(32)
    local ok = addToInventory(item)
    if ok then
        return true,"Success: "..name
    else
        return false,"Failed add to inventory"
    end
end

local function getAllItemList()
    return scanItemNames()
end

_G.giveItem = giveItem
_G.getAllItemList = getAllItemList

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "WOW_Cracked_ItemGiver"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() screenGui.Parent = CoreGui end)
if not screenGui.Parent then screenGui.Parent = LocalPlayer.PlayerGui end

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0,320,0,180)
mainFrame.Position = UDim2.new(0.02,0,0.3,0)
mainFrame.BackgroundColor3 = Color3.fromRGB(22,22,26)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

local uiCorner = Instance.new("UICorner")
uiCorner.CornerRadius = UDim.new(0,8)
uiCorner.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,0,0,30)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "WOW Cracked Item Giver"
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextSize =16
titleLabel.TextColor3 = Color3.new(1,1,1)
titleLabel.Parent = mainFrame

local textBox = Instance.new("TextBox")
textBox.Size = UDim2.new(0.9,0,0,34)
textBox.Position = UDim2.new(0.05,0,0,40)
textBox.BackgroundColor3 = Color3.fromRGB(40,40,46)
textBox.PlaceholderText = "Input item name"
textBox.Text = ""
textBox.TextColor3 = Color3.new(1,1,1)
textBox.Font = Enum.Font.Gotham
textBox.TextSize =14
textBox.Parent = mainFrame
local tbCorner = Instance.new("UICorner")
tbCorner.CornerRadius = UDim.new(0,6)
tbCorner.Parent = textBox

local getBtn = Instance.new("TextButton")
getBtn.Size = UDim2.new(0.9,0,0,36)
getBtn.Position = UDim2.new(0.05,0,0,82)
getBtn.BackgroundColor3 = Color3.fromRGB(220,40,40)
getBtn.Text = "Spawn Item"
getBtn.Font = Enum.Font.GothamBold
getBtn.TextSize =15
getBtn.TextColor3 = Color3.new(1,1,1)
getBtn.Parent = mainFrame
local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0,6)
btnCorner.Parent = getBtn

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.92,0,0,40)
statusLabel.Position = UDim2.new(0.04,0,0,128)
statusLabel.BackgroundTransparency =1
statusLabel.Text = "Waiting for item input"
statusLabel.Font = Enum.Font.Gotham
statusLabel.TextSize =13
statusLabel.TextColor3 = Color3.fromRGB(180,180,180)
statusLabel.TextWrapped = true
statusLabel.Parent = mainFrame

local function onClickGet()
    local inputName = textBox.Text
    local ok,msg = giveItem(inputName)
    if ok then
        statusLabel.TextColor3 = Color3.fromRGB(80,220,100)
    else
        statusLabel.TextColor3 = Color3.fromRGB(255,90,90)
    end
    statusLabel.Text = msg
end

getBtn.Activated:Connect(onClickGet)
textBox.ReturnPressedFromOnScreenKeyboard:Connect(onClickGet)

StarterGui:SetCore("SendNotification",{
    Title="WOW Cracked Item Giver",
    Text="UI Loaded",
    Duration=3
})