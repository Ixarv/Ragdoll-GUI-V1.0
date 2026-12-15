
-- Ragdoll GUI

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer

local Duration = 5
local Active = false
local Token = 0
local OriginalGettingUp = true

local Rayfield = loadstring(game:HttpGet(
    "https://sirius.menu/rayfield"
))()

local Window = Rayfield:CreateWindow({
    Name = "Sleep GUI v1.0",
    LoadingTitle = "Sleep GUI",
    LoadingSubtitle = "Cysmic30",
    ConfigurationSaving = {
        Enabled = false
    }
})

local Tab = Window:CreateTab("Main", 4483362458)

local function GetHumanoid()
    local Character = Player.Character
    return Character and Character:FindFirstChildOfClass("Humanoid")
end

local function Disable()
    Token += 1

    if not Active then return end
    Active = false

    local Humanoid = GetHumanoid()

    if Humanoid then
        Humanoid:SetStateEnabled(
            Enum.HumanoidStateType.GettingUp,
            OriginalGettingUp
        )

        Humanoid:ChangeState(
            Enum.HumanoidStateType.GettingUp
        )
    end
end

local function Activate()
    if Active then return end

    local Humanoid = GetHumanoid()

    if not Humanoid or Humanoid.Health <= 0 then
        return
    end

    Active = true
    Token += 1

    local MyToken = Token

    OriginalGettingUp = Humanoid:GetStateEnabled(
        Enum.HumanoidStateType.GettingUp
    )

    Humanoid:SetStateEnabled(
        Enum.HumanoidStateType.GettingUp,
        false
    )

    local Infinite = Duration == math.huge
    local EndTime = Infinite and math.huge or
        os.clock() + Duration

    task.spawn(function()
        while Active and Token == MyToken do

            if not Infinite and os.clock() >= EndTime then
                break
            end

            if not Humanoid.Parent or Humanoid.Health <= 0 then
                break
            end

            Humanoid:ChangeState(
                Enum.HumanoidStateType.FallingDown
            )

            task.wait(0.1)
        end

        if Active and Token == MyToken then
            Disable()
        end
    end)
end

Tab:CreateInput({
    Name = "Duration (Seconds / inf)",
    PlaceholderText = "5 or inf",
    CurrentValue = "5",
    RemoveTextAfterFocusLost = false,

    Callback = function(Value)
        local Lower = string.lower(Value)

        if Lower == "inf" or Lower == "infinity" then
            Duration = math.huge
        else
            local Number = tonumber(Value)

            if Number and Number >= 0.1 then
                Duration = Number
            end
        end
    end
})

Tab:CreateButton({
    Name = "Activate Sleep [T]",
    Callback = Activate
})

Tab:CreateButton({
    Name = "Disable Sleep [Y]",
    Callback = Disable
})

UIS.InputBegan:Connect(function(Input, Processed)
    if Processed then return end

    if Input.KeyCode == Enum.KeyCode.T then
        Activate()
    elseif Input.KeyCode == Enum.KeyCode.Y then
        Disable()
    end
end)

Player.CharacterAdded:Connect(function()
    Token += 1
    Active = false
end)

Rayfield:Notify({
    Title = "Sleep",
    Content = "Sleep GUI loaded!",
    Duration = 5
})