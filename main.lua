-- HUG TOGGLE MINI CIRCLE (R6 ONLY - PASTEL COLORS)

local Players = game:GetService("Players")
local player = Players.LocalPlayer

local hugging = false
local HugTrack
local animatorConnection
local dragging = false

-- Limpiar GUI anterior
if game.CoreGui:FindFirstChild("HUGUI") then
    game.CoreGui.HUGUI:Destroy()
end

local HUGUI = Instance.new("ScreenGui")
HUGUI.Name = "HUGUI"
HUGUI.ResetOnSpawn = false
HUGUI.Parent = game.CoreGui

-- Botón circular pequeño
local Button = Instance.new("TextButton")
Button.Size = UDim2.new(0,70,0,70)
Button.Position = UDim2.new(0.5,0,0.65,0)
Button.AnchorPoint = Vector2.new(0.5,0.5)
Button.BackgroundColor3 = Color3.fromRGB(255,180,180) -- OFF rojo pastel
Button.TextColor3 = Color3.fromRGB(255,255,255)
Button.TextScaled = true
Button.Font = Enum.Font.GothamBold
Button.Text = "OFF"
Button.Parent = HUGUI
Button.Active = true
Button.Draggable = true

local corner = Instance.new("UICorner", Button)
corner.CornerRadius = UDim.new(1,0)

-- Borde suave
local stroke = Instance.new("UIStroke", Button)
stroke.Thickness = 2
stroke.Color = Color3.fromRGB(255,200,200)

-- Función activar abrazo
local function enableHug(character)
    local hum = character:WaitForChild("Humanoid")
    if hum.RigType ~= Enum.HumanoidRigType.R6 then return end

    local animator = hum:FindFirstChildOfClass("Animator") or Instance.new("Animator", hum)

    for _,track in ipairs(animator:GetPlayingAnimationTracks()) do
        track:Stop()
    end

    local anim = Instance.new("Animation")
    anim.AnimationId = "rbxassetid://225975820"

    HugTrack = animator:LoadAnimation(anim)
    HugTrack.Priority = Enum.AnimationPriority.Action4
    HugTrack.Looped = true
    HugTrack:Play()

    if animatorConnection then
        animatorConnection:Disconnect()
    end

    animatorConnection = animator.AnimationPlayed:Connect(function(track)
        if hugging and track ~= HugTrack then
            task.wait()
            HugTrack:Play()
        end
    end)
end

-- Función desactivar abrazo
local function disableHug()
    if HugTrack then
        HugTrack:Stop()
    end
end

-- Detectar arrastre
Button.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    elseif input.UserInputType == Enum.UserInputType.MouseMovement then
        dragging = true
    end
end)

Button.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragging = true
    end
end)

-- Toggle ON/OFF solo al click, no al arrastrar
Button.MouseButton1Click:Connect(function()
    if dragging then return end -- si arrastra, no hacer nada

    if not hugging then
        hugging = true
        Button.Text = "ON"
        Button.BackgroundColor3 = Color3.fromRGB(180,255,180) -- verde pastel
        stroke.Color = Color3.fromRGB(200,255,200)
        if player.Character then
            enableHug(player.Character)
        end
    else
        hugging = false
        Button.Text = "OFF"
        Button.BackgroundColor3 = Color3.fromRGB(255,180,180) -- rojo pastel
        stroke.Color = Color3.fromRGB(255,200,200)
        disableHug()
    end
end)

-- Persistir después de morir
player.CharacterAdded:Connect(function(char)
    if hugging then
        task.wait(1)
        enableHug(char)
    end
end)
