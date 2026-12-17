local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local map = Instance.new("Folder")
map.Name = "DebatorsMap"
map.Parent = workspace

local carpet = Instance.new("Part")
carpet.Name = "DebatorCarpet"
carpet.Size = Vector3.new(12, 1, 190)
carpet.Position = Vector3.new(0, 0, 0)
carpet.Anchored = true
carpet.BrickColor = BrickColor.new("Really black")
carpet.Parent = map

local bases = {}
local debatorCount = 0

for i = 1, 8 do
    local side = i <= 4 and -1 or 1
    local row = (i - 1) % 4

    local base = Instance.new("Part")
    base.Name = "Base" .. i
    base.Size = Vector3.new(20, 1, 20)
    base.Position = Vector3.new(side * 25, 0, -60 + row * 40)
    base.Anchored = true
    base.BrickColor = BrickColor.new("Bright blue")
    base.Parent = map

    local sign = Instance.new("BillboardGui")
    sign.Size = UDim2.fromOffset(160, 50)
    sign.StudsOffset = Vector3.new(0, 5, 0)
    sign.AlwaysOnTop = true
    sign.Parent = base

    local label = Instance.new("TextLabel")
    label.Size = UDim2.fromScale(1, 1)
    label.BackgroundTransparency = 1
    label.Text = "Unclaimed Base"
    label.TextScaled = true
    label.TextColor3 = Color3.new(1, 1, 1)
    label.Parent = sign

    bases[i] = {
        part = base,
        label = label,
        owner = nil,
        units = 0
    }
end

Players.PlayerAdded:Connect(function(player)
    local stats = Instance.new("Folder")
    stats.Name = "leaderstats"
    stats.Parent = player

    local cash = Instance.new("IntValue")
    cash.Name = "Cash"
    cash.Value = 100
    cash.Parent = stats

    for _, base in ipairs(bases) do
        if not base.owner then
            base.owner = player
            base.label.Text = player.Name .. "'s Base"
            player:SetAttribute("BasePosition", base.part.Position.X)
            break
        end
    end
end)

Players.PlayerRemoving:Connect(function(player)
    for _, base in ipairs(bases) do
        if base.owner == player then
            base.owner = nil
            base.units = 0
            base.label.Text = "Unclaimed Base"

            for _, item in ipairs(map:GetChildren()) do
                if item:GetAttribute("OwnerUserId") == player.UserId then
                    item:Destroy()
                end
            end
        end
    end
end)

local function spawnDebator()
    debatorCount += 1

    local debator = Instance.new("Part")
    debator.Name = "Debator"
    debator.Size = Vector3.new(3, 4, 3)
    debator.Position = Vector3.new(0, 3, -85)
    debator.Anchored = true
    debator.BrickColor = BrickColor.Random()
    debator.Parent = map

    local gui = Instance.new("BillboardGui")
    gui.Size = UDim2.fromOffset(180, 60)
    gui.StudsOffset = Vector3.new(0, 3, 0)
    gui.AlwaysOnTop = true
    gui.Parent = debator

    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = "DEBATOR - $50"
    text.TextColor3 = Color3.new(1, 1, 1)
    text.TextScaled = true
    text.Parent = gui

    local prompt = Instance.new("ProximityPrompt")
    prompt.ActionText = "Buy"
    prompt.ObjectText = "Debator - $50"
    prompt.HoldDuration = 0.5
    prompt.MaxActivationDistance = 12
    prompt.Parent = debator

    local bought = false

    prompt.Triggered:Connect(function(player)
        if bought then return end

        local cash = player:FindFirstChild("leaderstats")
            and player.leaderstats:FindFirstChild("Cash")

        if not cash or cash.Value < 50 then return end

        local baseFound

        for _, base in ipairs(bases) do
            if base.owner == player then
                baseFound = base
                break
            end
        end

        if not baseFound or baseFound.units >= 6 then return end

        bought = true
        cash.Value -= 50
        baseFound.units += 1
        prompt:Destroy()

        local slot = baseFound.units
        local target = baseFound.part.Position
            + Vector3.new(0, 3, (slot - 3) * 3)

        local tween = TweenService:Create(
            debator,
            TweenInfo.new(2),
            {Position = target}
        )

        tween:Play()
        tween.Completed:Wait()

        if not debator.Parent then return end

        debator:SetAttribute("OwnerUserId", player.UserId)

        task.spawn(function()
            while debator.Parent and player.Parent do
                task.wait(1)
                if debator.Parent and player:FindFirstChild("leaderstats") then
                    player.leaderstats.Cash.Value += 5
                end
            end
        end)
    end)

    local walk = TweenService:Create(
        debator,
        TweenInfo.new(35, Enum.EasingStyle.Linear),
        {Position = Vector3.new(0, 3, 85)}
    )

    walk:Play()

    task.delay(36, function()
        if debator.Parent and not bought then
            debator:Destroy()
        end
    end)
end

while true do
    spawnDebator()
    task.wait(8)
end
