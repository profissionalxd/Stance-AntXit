-- AntXit Loader Base

if not game:IsLoaded() then
    game.Loaded:Wait()
end

if getgenv().AntXitLoaded then return end
getgenv().AntXitLoaded = true

local config = {
    speed = 0.05,
    delay = 0.2,
    burst = 3
}

local P = game:GetService("Players")
local W = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")

local player = P.LocalPlayer
local Cars = W:WaitForChild("Cars")
local gui = player:WaitForChild("PlayerGui")

local parts = {}
local enabled = true

local function isLight(p)
    if not p:IsA("BasePart") then return end
    local s, c = p.Size.Magnitude, p.Color
    if s > 6 or s < 0.2 then return end
    if c.R < .1 and c.G < .1 and c.B < .1 then return end
    if math.abs(c.R - c.G) < .05 and math.abs(c.G - c.B) < .05 and c.R < .6 then return end
    return true
end

local function cache()
    parts = {}
    for _, car in pairs(Cars:GetChildren()) do
        for _, v in pairs(car:GetDescendants()) do
            if isLight(v) then
                parts[#parts + 1] = v
            end
        end
    end
end

Cars.ChildAdded:Connect(function()
    task.wait(0.5)
    cache()
end)

Cars.ChildRemoved:Connect(function()
    task.wait(0.2)
    cache()
end)

local function set(list, state)
    for _, p in ipairs(list) do
        if p and p.Parent then
            p.Material = state and Enum.Material.Neon or Enum.Material.Plastic
        end
    end
end

task.spawn(function()
    while true do
        if enabled and #parts > 0 then
            local L, R = {}, {}

            for i, v in ipairs(parts) do
                if i % 2 == 0 then
                    L[#L + 1] = v
                else
                    R[#R + 1] = v
                end
            end

            for _ = 1, config.burst do
                set(L, true)
                task.wait(config.speed)
                set(L, false)

                task.wait(0.05)

                set(R, true)
                task.wait(config.speed)
                set(R, false)

                task.wait(0.05)
            end

            task.wait(config.delay)
        else
            task.wait(0.2)
        end
    end
end)

local function new(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local sg = new("ScreenGui", {}, gui)

local icon = new("TextButton", {
    Size = UDim2.new(0, 40, 0, 40),
    Position = UDim2.new(0, 100, 0, 200),
    Text = "A",
    TextScaled = true,
    BackgroundColor3 = Color3.fromRGB(10, 10, 10),
    TextColor3 = Color3.new(1, 1, 1),
    BorderSizePixel = 0
}, sg)

new("UICorner", { CornerRadius = UDim.new(0, 6) }, icon)

local frame = new("Frame", {
    Size = UDim2.new(0, 220, 0, 200),
    Position = UDim2.new(0.5, -110, 0.5, -100),
    BackgroundColor3 = Color3.new(0, 0, 0),
    Visible = false
}, sg)

new("UICorner", { CornerRadius = UDim.new(0, 8) }, frame)

new("TextButton", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.new(0, 10, 0, 20),
    Text = "ON/OFF",
    BackgroundColor3 = Color3.fromRGB(20, 20, 20),
    TextColor3 = Color3.new(1, 1, 1)
}, frame).MouseButton1Click:Connect(function()
    enabled = not enabled
end)

icon.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

cache()
