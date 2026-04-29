-- MADE BY RIP_gunapro###
-- send issues or suggestions to my discord:nothing

if not _G.Ignore then
    _G.Ignore = {} -- Add Instances to this table to ignore them (e.g. _G.Ignore = {workspace.Map, workspace.Map2})
end
if _G.SendNotifications == nil then
    _G.SendNotifications = nil -- Set to false if you don't want notifications
end
if _G.ConsoleLogs == nil then
    _G.ConsoleLogs = false -- Set to true if you want console logs (mainly for debugging)
end

if not game:IsLoaded() then
    repeat
        task.wait()
    until game:IsLoaded()
end

local Lighting = game:GetService("Lighting")

-- Lighting settings moved outside the table
Lighting.GlobalShadows = false
Lighting.FogEnd = 9e9

if not _G.Settings then
    _G.Settings = {
        Players = {
            ["Ignore Me"] = false,
            ["Ignore Others"] = false,
            ["Ignore Tools"] = false
        },
        Meshes = {
            NoMesh = false,     -- keep shapes
            NoTexture = true,   -- remove textures (big FPS boost)
            Destroy = false
        },
        MeshParts = {
            LowerQuality = true,
            Invisible = false,  -- IMPORTANT: keep visible
            NoTexture = true,
            NoMesh = false,
            Destroy = false
        },
        Particles = {
            Invisible = true,   -- remove effects (good FPS)
            Destroy = true
        },
        Explosions = {
            Smaller = true,
            Invisible = true,   -- less visual spam
            Destroy = true     -- fully remove (safer and less lag)
        }, 
        Other = {
            ["FPS Cap"] = true, -- Set this true to uncap FPS
            ["No Camera Effects"] = true,
            ["No Clothes"] = true,
            ["Low Water Graphics"] = true,
            ["No Shadows"] = true,
            ["Low Rendering"] = true,
            ["Low Quality Parts"] = true,
            ["Low Quality Models"] = true,
            ["Reset Materials"] = true,
            ["Lower Quality MeshParts"] = true,
            ClearNilInstances = false
        }
    }
end

local Players = game:GetService("Players")
local StarterGui = game:GetService("StarterGui")
local MaterialService = game:GetService("MaterialService")

local ME = Players.LocalPlayer
local CanBeEnabled = {"ParticleEmitter", "Trail", "Smoke", "Fire", "Sparkles"}

local function PartOfCharacter(Inst)
    for i, v in pairs(Players:GetPlayers()) do
        if v ~= ME and v.Character and Inst:IsDescendantOf(v.Character) then
            return true
        end
    end
    return false
end

local function DescendantOfIgnore(Inst)
    for i, v in pairs(_G.Ignore) do
        if Inst:IsDescendantOf(v) then
            return true
        end
    end
    return false
end

local function CheckIfBad(Inst)
    if not Inst:IsDescendantOf(Players) and
       ((_G.Settings.Players["Ignore Others"] and not PartOfCharacter(Inst)) or not _G.Settings.Players["Ignore Others"]) and
       ((_G.Settings.Players["Ignore Me"] and ME.Character and not Inst:IsDescendantOf(ME.Character)) or not _G.Settings.Players["Ignore Me"]) and
       ((_G.Settings.Players["Ignore Tools"] and not Inst:IsA("BackpackItem") and not Inst:FindFirstAncestorWhichIsA("BackpackItem")) or not _G.Settings.Players["Ignore Tools"]) and
       ((_G.Ignore and not table.find(_G.Ignore, Inst) and not DescendantOfIgnore(Inst)) or (not _G.Ignore or type(_G.Ignore) ~= "table" or #_G.Ignore <= 0)) then

        if Inst:IsA("DataModelMesh") then
            if Inst:IsA("SpecialMesh") then
                if _G.Settings.Meshes.NoMesh then
                    Inst.MeshId = ""
                end
                if _G.Settings.Meshes.NoTexture then
                    Inst.TextureId = ""
                end
            end
            if _G.Settings.Meshes.Destroy then
                Inst:Destroy()
            end 
        elseif Inst:IsA("FaceInstance") then
            -- Fixed to use correct settings
            if _G.Settings.Meshes.NoTexture then
                Inst.Texture = ""
            end
            if _G.Settings.Meshes.Destroy then
                Inst:Destroy()
            end
        elseif Inst:IsA("Explosion") then
            if _G.Settings.Explosions.Smaller then
                Inst.BlastRadius = Inst.BlastRadius / 2
                Inst.BlastPressure = Inst.BlastPressure / 2
            end
            if _G.Settings.Explosions.Invisible then
                Inst.Visible = false
            end
            if _G.Settings.Explosions.Destroy then
                Inst:Destroy()
            end
        elseif table.find(CanBeEnabled, Inst.ClassName) then
            if _G.Settings.Particles.Invisible then
                Inst.Enabled = false
            end
            if _G.Settings.Particles.Destroy then
                Inst:Destroy()
            end
        elseif Inst:IsA("TextLabel") or Inst:IsA("TextButton") or Inst:IsA("TextBox") then
            if _G.Settings.TextLabels and _G.Settings.TextLabels.LowerQuality then
                Inst.TextStrokeTransparency = 1
                Inst.TextTransparency = 0.5
            end
            if _G.Settings.TextLabels and _G.Settings.TextLabels.Invisible then
                Inst.TextTransparency = 1
            end
            if _G.Settings.TextLabels and _G.Settings.TextLabels.Destroy then
                Inst:Destroy()
            end
        elseif Inst:IsA("MeshPart") then
            if _G.Settings.MeshParts.LowerQuality then
                Inst.Material = Enum.Material.Plastic
            end
            if _G.Settings.MeshParts.Invisible then
                Inst.Transparency = 1
            end
            if _G.Settings.MeshParts.NoTexture then
                Inst.TextureID = ""
            end
            if _G.Settings.MeshParts.NoMesh then
                Inst.MeshId = ""
            end
            if _G.Settings.MeshParts.Destroy then
                Inst:Destroy()
            end
        end
    end
end

for _, v in pairs(game:GetDescendants()) do
    CheckIfBad(v)
end

game.DescendantAdded:Connect(function(v)
    CheckIfBad(v)
end)
