-- ============================================================
-- MYTHIC TERMINAL v1.0 // ALL-IN-ONE SYSTEM
-- Dev: fall-debug | Mobile & PC Executor Ready
-- ============================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer

-- Shared Bus untuk sinkronisasi dengan script lain (PP7, FPS V2, dll)
getgenv().MythicBus = getgenv().MythicBus or {
    Lockdown = false,
    Stealth = false,
    SafePos = nil,
    Blacklist = {},
    Macros = {
        war = ";autorecover on | ;jp 100 | ;savepos",
        reset = ";ws 16 | ;jp 50 | ;autorecover off | ;blink off"
    }
}
local Bus = getgenv().MythicBus

-- Hapus UI lama jika di-execute ulang
local oldUI = CoreGui:FindFirstChild("MythicTerminalUI")
if oldUI then oldUI:Destroy() end

-- ============================================================
-- 1. PEMBUATAN UI TERMINAL (NEON GREEN DARK THEME)
-- ============================================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "MythicTerminalUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pcall(function() ScreenGui.Parent = CoreGui end)
if not ScreenGui.Parent then
    ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")
end

-- Frame Utama
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 460, 0, 270)
MainFrame.Position = UDim2.new(0.5, -230, 0.18, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(14, 17, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner", MainFrame)
MainCorner.CornerRadius = UDim.new(0, 8)

local MainStroke = Instance.new("UIStroke", MainFrame)
MainStroke.Color = Color3.fromRGB(0, 255, 136)
MainStroke.Thickness = 1.5

-- Header Bar
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 32)
Header.BackgroundColor3 = Color3.fromRGB(20, 25, 29)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local HeaderCorner = Instance.new("UICorner", Header)
HeaderCorner.CornerRadius = UDim.new(0, 8)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -80, 1, 0)
Title.Position = UDim2.new(0, 12, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = ">_ MYTHIC TERMINAL v1.0 // FALL-DEBUG"
Title.TextColor3 = Color3.fromRGB(0, 255, 136)
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = Header

-- Tombol Minimize (-)
local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 26, 0, 22)
MinBtn.Position = UDim2.new(1, -60, 0, 5)
MinBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 44)
MinBtn.Text = "-"
MinBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 14
MinBtn.Parent = Header
Instance.new("UICorner", MinBtn).CornerRadius = UDim.new(0, 5)

-- Tombol Close / Hide (X)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 26, 0, 22)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.Font = Enum.Font.Code
CloseBtn.TextSize = 13
CloseBtn.Parent = Header
Instance.new("UICorner", CloseBtn).CornerRadius = UDim.new(0, 5)

-- Floating Toggle Button (Muncul saat terminal di-hide/stealth)
local TogglePill = Instance.new("TextButton")
TogglePill.Size = UDim2.new(0, 95, 0, 28)
TogglePill.Position = UDim2.new(0, 12, 0.45, 0)
TogglePill.BackgroundColor3 = Color3.fromRGB(14, 17, 20)
TogglePill.Text = ">_ MYTHIC"
TogglePill.TextColor3 = Color3.fromRGB(0, 255, 136)
TogglePill.Font = Enum.Font.Code
TogglePill.TextSize = 12
TogglePill.Visible = false
TogglePill.Active = true
TogglePill.Draggable = true
TogglePill.Parent = ScreenGui
Instance.new("UICorner", TogglePill).CornerRadius = UDim.new(0, 6)
local PillStroke = Instance.new("UIStroke", TogglePill)
PillStroke.Color = Color3.fromRGB(0, 255, 136)
PillStroke.Thickness = 1.2

-- Area Log Output (ScrollingFrame)
local LogScroll = Instance.new("ScrollingFrame")
LogScroll.Size = UDim2.new(1, -16, 1, -112)
LogScroll.Position = UDim2.new(0, 8, 0, 38)
LogScroll.BackgroundColor3 = Color3.fromRGB(10, 12, 14)
LogScroll.BorderSizePixel = 0
LogScroll.ScrollBarThickness = 4
LogScroll.ScrollBarImageColor3 = Color3.fromRGB(0, 255, 136)
LogScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
LogScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
LogScroll.Parent = MainFrame
Instance.new("UICorner", LogScroll).CornerRadius = UDim.new(0, 6)

local LogLayout = Instance.new("UIListLayout", LogScroll)
LogLayout.Padding = UDim.new(0, 3)
LogLayout.SortOrder = Enum.SortOrder.LayoutOrder

local LogPadding = Instance.new("UIPadding", LogScroll)
LogPadding.PaddingLeft = UDim.new(0, 8)
LogPadding.PaddingTop = UDim.new(0, 6)
LogPadding.PaddingBottom = UDim.new(0, 6)

-- Quick Command Bar (Horizontal Scroll)
local QuickBar = Instance.new("ScrollingFrame")
QuickBar.Size = UDim2.new(1, -16, 0, 28)
QuickBar.Position = UDim2.new(0, 8, 1, -68)
QuickBar.BackgroundTransparency = 1
QuickBar.ScrollBarThickness = 0
QuickBar.CanvasSize = UDim2.new(0, 0, 0, 0)
QuickBar.AutomaticCanvasSize = Enum.AutomaticSize.X
QuickBar.ScrollingDirection = Enum.ScrollingDirection.X
QuickBar.Parent = MainFrame

local QuickLayout = Instance.new("UIListLayout", QuickBar)
QuickLayout.FillDirection = Enum.FillDirection.Horizontal
QuickLayout.Padding = UDim.new(0, 6)

-- Kotak Input Command
local InputFrame = Instance.new("Frame")
InputFrame.Size = UDim2.new(1, -16, 0, 30)
InputFrame.Position = UDim2.new(0, 8, 1, -36)
InputFrame.BackgroundColor3 = Color3.fromRGB(20, 25, 29)
InputFrame.Parent = MainFrame
Instance.new("UICorner", InputFrame).CornerRadius = UDim.new(0, 6)
local InputStroke = Instance.new("UIStroke", InputFrame)
InputStroke.Color = Color3.fromRGB(45, 55, 65)

local CmdBox = Instance.new("TextBox")
CmdBox.Size = UDim2.new(1, -65, 1, 0)
CmdBox.Position = UDim2.new(0, 10, 0, 0)
CmdBox.BackgroundTransparency = 1
CmdBox.PlaceholderText = "Ketik command (contoh: ;help | ;lua return ws.Gravity)..."
CmdBox.PlaceholderColor3 = Color3.fromRGB(110, 120, 130)
CmdBox.Text = ""
CmdBox.TextColor3 = Color3.fromRGB(255, 255, 255)
CmdBox.Font = Enum.Font.Code
CmdBox.TextSize = 12
CmdBox.TextXAlignment = Enum.TextXAlignment.Left
CmdBox.ClearTextOnFocus = false
CmdBox.Parent = InputFrame

local RunBtn = Instance.new("TextButton")
RunBtn.Size = UDim2.new(0, 50, 0, 22)
RunBtn.Position = UDim2.new(1, -54, 0, 4)
RunBtn.BackgroundColor3 = Color3.fromRGB(0, 255, 136)
RunBtn.Text = "EXEC"
RunBtn.TextColor3 = Color3.fromRGB(10, 15, 15)
RunBtn.Font = Enum.Font.Code
RunBtn.TextSize = 11
RunBtn.Parent = InputFrame
Instance.new("UICorner", RunBtn).CornerRadius = UDim.new(0, 4)

-- ============================================================
-- 2. SISTEM LOG & FUNGSI UTILITAS
-- ============================================================
local function AddLog(text, color)
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -10, 0, 0)
    lbl.AutomaticSize = Enum.AutomaticSize.Y
    lbl.BackgroundTransparency = 1
    lbl.Text = "> " .. tostring(text)
    lbl.TextColor3 = color or Color3.fromRGB(210, 220, 230)
    lbl.Font = Enum.Font.Code
    lbl.TextSize = 12
    lbl.TextWrapped = true
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = LogScroll

    task.defer(function()
        LogScroll.CanvasPosition = Vector2.new(0, LogScroll.AbsoluteCanvasSize.Y)
    end)
end

-- Helper Target Selector (@nearest)
local function ResolveTarget(arg)
    if not arg or arg == "" then return nil end
    if arg:lower() == "@nearest" then
        local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if not myRoot then return nil end
        local closest, dist = nil, math.huge
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (p.Character.HumanoidRootPart.Position - myRoot.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = p
                end
            end
        end
        return closest
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Name:lower():find(arg:lower(), 1, true) or p.DisplayName:lower():find(arg:lower(), 1, true) then
            return p
        end
    end
    return nil
end

-- ============================================================
-- 3. FITUR BACKGROUND (AUTORECOVER & BLINK)
-- ============================================================
local AutoRecoverActive = false
local LastSafeCFrame = nil
local BlinkActive = false

RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")

    if AutoRecoverActive and hum and hrp then
        if hum.FloorMaterial ~= Enum.Material.Air and hrp.Velocity.Magnitude < 60 then
            LastSafeCFrame = hrp.CFrame
        elseif hrp.Position.Y < -80 and LastSafeCFrame then
            hrp.Velocity = Vector3.zero
            hrp.CFrame = LastSafeCFrame + Vector3.new(0, 3, 0)
            AddLog("[AUTORECOVER] Menyelamatkan karakter ke pijakan terakhir!", Color3.fromRGB(0, 255, 200))
        end
    end
end)

-- ============================================================
-- 4. COMMAND PARSER (SUPPORT ;lua, ;pipe |, ;macro, ;if)
-- ============================================================
local ExecuteSingleCommand

local function ExecuteLuaCode(rawCode)
    if not rawCode or rawCode:match("^%s*$") then
        AddLog("[ERROR] Masukkan kode Lua! Contoh: ;lua hum.WalkSpeed = 80", Color3.fromRGB(255, 80, 80))
        return
    end
    local loadFunc = loadstring or load
    if not loadFunc then
        AddLog("[ERROR] Executor tidak mendukung loadstring.", Color3.fromRGB(255, 80, 80))
        return
    end

    local fn, err = loadFunc(rawCode)
    if not fn then
        AddLog("[SYNTAX ERR] " .. tostring(err), Color3.fromRGB(255, 90, 90))
        return
    end

    local env = getfenv(fn)
    env.lp = LocalPlayer
    env.char = LocalPlayer.Character
    env.hum = env.char and env.char:FindFirstChildOfClass("Humanoid")
    env.hrp = env.char and env.char:FindFirstChild("HumanoidRootPart")
    env.ws = Workspace
    env.bus = Bus
    env.log = function(m) AddLog(m, Color3.fromRGB(100, 220, 255)) end

    local ok, res = pcall(fn)
    if ok then
        if res ~= nil then
            AddLog("[LUA OUT] => " .. tostring(res), Color3.fromRGB(0, 255, 136))
        else
            AddLog("[LUA OK] Eksekusi berhasil.", Color3.fromRGB(0, 255, 136))
        end
    else
        AddLog("[RUNTIME ERR] " .. tostring(res), Color3.fromRGB(255, 90, 90))
    end
end

ExecuteSingleCommand = function(rawInput, pipeData)
    local trimmed = rawInput:match("^%s*(.-)%s*$")
    if trimmed == "" then return end

    -- 1. Cek jika command adalah ;lua (jangan di-split pakai |)
    if trimmed:sub(1, 5):lower() == ";lua " then
        ExecuteLuaCode(trimmed:sub(6))
        return
    end

    -- 2. Cek conditional logic sederhana: ;if $hp < 50 then ;loadpos
    if trimmed:sub(1, 4):lower() == ";if " then
        local cond, action = trimmed:match("^;[iI][fF]%s+(.-)%s+[tT][hH][eE][nN]%s+(.+)$")
        if cond and action then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            local hp = hum and hum.Health or 100
            cond = cond:gsub("%$hp", tostring(hp))
            local fn = (loadstring or load)("return (" .. cond .. ")")
            if fn then
                local ok, pass = pcall(fn)
                if ok and pass then
                    AddLog("[IF TRUE] Menjalankan: " .. action, Color3.fromRGB(255, 220, 80))
                    ExecuteSingleCommand(action)
                else
                    AddLog("[IF FALSE] Kondisi tidak terpenuhi.", Color3.fromRGB(150, 150, 150))
                end
            end
        else
            AddLog("[ERROR] Format: ;if $hp < 50 then ;tp @nearest", Color3.fromRGB(255, 80, 80))
        end
        return
    end

    -- Pisahkan argumen
    local args = {}
    for word in trimmed:gmatch("%S+") do
        table.insert(args, word)
    end
    local cmd = (args[1] or ""):lower()

    if cmd == ";help" then
        AddLog("=== DAFTAR COMMAND MYTHIC ===", Color3.fromRGB(0, 255, 136))
        AddLog(";lua [kode] | ;macro [war/reset] | ;if $hp<50 then [cmd]", Color3.fromRGB(180, 255, 210))
        AddLog(";ws [num] | ;jp [num] | ;savepos | ;loadpos | ;tp [@nearest]", Color3.fromRGB(180, 255, 210))
        AddLog(";autorecover [on/off] | ;blink [on/off] | ;fireprompt | ;stealth", Color3.fromRGB(180, 255, 210))
        AddLog(";blacklist [nama] | ;scan | ;clear | Gunakan '|' untuk pipe!", Color3.fromRGB(180, 255, 210))

    elseif cmd == ";clear" then
        for _, child in ipairs(LogScroll:GetChildren()) do
            if child:IsA("TextLabel") then child:Destroy() end
        end

    elseif cmd == ";ws" then
        local val = tonumber(args[2]) or 16
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = val end
        AddLog("[SPEED] WalkSpeed diatur ke: " .. val, Color3.fromRGB(0, 255, 136))

    elseif cmd == ";jp" then
        local val = tonumber(args[2]) or 50
        local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = val
        end
        AddLog("[JUMP] JumpPower diatur ke: " .. val, Color3.fromRGB(0, 255, 136))

    elseif cmd == ";savepos" then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp then
            Bus.SafePos = hrp.CFrame
            AddLog(string.format("[SAVEPOS] Disimpan: (%.0f, %.0f, %.0f)", hrp.Position.X, hrp.Position.Y, hrp.Position.Z), Color3.fromRGB(0, 255, 136))
        end

    elseif cmd == ";loadpos" then
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and Bus.SafePos then
            hrp.CFrame = Bus.SafePos
            AddLog("[LOADPOS] Kembali ke titik aman!", Color3.fromRGB(0, 255, 136))
        else
            AddLog("[ERROR] Belum ada titik ;savepos!", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";tp" then
        local targetName = pipeData or args[2]
        local target = ResolveTarget(targetName)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") and hrp then
            hrp.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            AddLog("[TP] Teleport ke: " .. target.Name, Color3.fromRGB(0, 255, 136))
        else
            AddLog("[ERROR] Target tidak ditemukan!", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";autorecover" then
        local state = (args[2] or "on"):lower()
        AutoRecoverActive = (state == "on")
        AddLog("[AUTORECOVER] Status: " .. (AutoRecoverActive and "ON" or "OFF"), Color3.fromRGB(0, 255, 200))

    elseif cmd == ";blink" then
        local state = (args[2] or (BlinkActive and "off" or "on")):lower()
        BlinkActive = (state == "on")
        pcall(function()
            settings().Network.IncomingReplicationLag = BlinkActive and 1000 or 0
        end)
        AddLog("[BLINK / DESYNC] Status: " .. (BlinkActive and "ACTIVE" or "OFF"), Color3.fromRGB(255, 200, 50))

    elseif cmd == ";fireprompt" then
        local count = 0
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and fireproximityprompt then
            for _, obj in ipairs(Workspace:GetDescendants()) do
                if obj:IsA("ProximityPrompt") and obj.Parent and obj.Parent:IsA("BasePart") then
                    if (obj.Parent.Position - hrp.Position).Magnitude <= 35 then
                        fireproximityprompt(obj)
                        count = count + 1
                    end
                end
            end
            AddLog("[FIREPROMPT] Memicu " .. count .. " prompt di sekitar!", Color3.fromRGB(0, 255, 136))
        else
            AddLog("[INFO] Tidak ada prompt dalam jarak 35 studs / tidak didukung.", Color3.fromRGB(255, 180, 80))
        end

    elseif cmd == ";scan" then
        local foundSuspicious = nil
        AddLog("[SCAN] Memindai seluruh pemain di server...", Color3.fromRGB(100, 200, 255))
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then
                local hum = p.Character:FindFirstChildOfClass("Humanoid")
                if hum and (hum.WalkSpeed > 22 or hum.JumpPower > 60) then
                    foundSuspicious = p.Name
                    AddLog(string.format("[ALERT] %s -> WS:%.0f | JP:%.0f", p.Name, hum.WalkSpeed, hum.JumpPower), Color3.fromRGB(255, 80, 80))
                end
            end
        end
        if not foundSuspicious then
            AddLog("[SCAN] Server bersih. Tidak ada kecepatan abnormal.", Color3.fromRGB(0, 255, 136))
        end
        return foundSuspicious

    elseif cmd == ";blacklist" then
        local targetName = pipeData or args[2]
        local target = ResolveTarget(targetName)
        if target then
            Bus.Blacklist[target.UserId] = target.Name
            AddLog("[BLACKLIST] " .. target.Name .. " (" .. target.UserId .. ") ditambahkan!", Color3.fromRGB(255, 90, 90))
        else
            AddLog("[ERROR] Target untuk blacklist tidak ditemukan.", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";macro" then
        local macroName = (args[2] or ""):lower()
        local macroChain = Bus.Macros[macroName]
        if macroChain then
            AddLog("[MACRO] Menjalankan preset: " .. macroName, Color3.fromRGB(0, 255, 200))
            return "MACRO:" .. macroChain
        else
            AddLog("[ERROR] Macro tidak ada! Tersedia: war, reset", Color3.fromRGB(255, 80, 80))
        end

    elseif cmd == ";stealth" then
        MainFrame.Visible = false
        TogglePill.Visible = true

    else
        AddLog("[UNKNOWN] Command tidak dikenal: " .. cmd .. " (ketik ;help)", Color3.fromRGB(255, 120, 80))
    end
end

local function ProcessFullInput(text)
    if not text or text:match("^%s*$") then return end

    -- Jika langsung ;lua, eksekusi utuh tanpa split pipe
    if text:match("^%s*;[lL][uU][aA]%s+") then
        ExecuteSingleCommand(text)
        return
    end

    -- Cek apakah user memanggil ;macro terlebih dahulu
    if text:match("^%s*;[mM][aA][cC][rR][oO]%s+") then
        local res = ExecuteSingleCommand(text)
        if type(res) == "string" and res:sub(1, 6) == "MACRO:" then
            text = res:sub(7)
        else
            return
        end
    end

    -- Eksekusi berantai menggunakan pemisah pipe '|'
    local lastOutput = nil
    for segment in text:gmatch("[^|]+") do
        lastOutput = ExecuteSingleCommand(segment, lastOutput)
    end
end

-- ============================================================
-- 5. TOMBOL QUICK BAR & EVENT UI
-- ============================================================
local quickCommands = {
    ";help", ";savepos", ";loadpos", ";scan", ";autorecover on", ";fireprompt", ";macro war", ";clear"
}

for _, qCmd in ipairs(quickCommands) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, (#qCmd * 7) + 18, 1, 0)
    btn.BackgroundColor3 = Color3.fromRGB(22, 28, 33)
    btn.Text = qCmd
    btn.TextColor3 = Color3.fromRGB(0, 255, 136)
    btn.Font = Enum.Font.Code
    btn.TextSize = 11
    btn.Parent = QuickBar
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 5)
    local s = Instance.new("UIStroke", btn)
    s.Color = Color3.fromRGB(0, 140, 80)

    btn.MouseButton1Click:Connect(function()
        ProcessFullInput(qCmd)
    end)
end

RunBtn.MouseButton1Click:Connect(function()
    local txt = CmdBox.Text
    CmdBox.Text = ""
    ProcessFullInput(txt)
end)

CmdBox.FocusLost:Connect(function(enterPressed)
    if enterPressed and CmdBox.Text ~= "" then
        local txt = CmdBox.Text
        CmdBox.Text = ""
        ProcessFullInput(txt)
    end
end)

-- Minimize & Hide Logic
local isMinimized = false
MinBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    LogScroll.Visible = not isMinimized
    QuickBar.Visible = not isMinimized
    InputFrame.Visible = not isMinimized
    MainFrame.Size = isMinimized and UDim2.new(0, 460, 0, 32) or UDim2.new(0, 460, 0, 270)
    MinBtn.Text = isMinimized and "+" or "-"
end)

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    TogglePill.Visible = true
end)

TogglePill.MouseButton1Click:Connect(function()
    TogglePill.Visible = false
    MainFrame.Visible = true
end)

-- Pesan Pembuka
AddLog("MYTHIC TERMINAL v1.0 READY // FALL-DEBUG", Color3.fromRGB(0, 255, 136))
AddLog("Ketik ;help untuk melihat daftar command atau gunakan ;lua", Color3.fromRGB(160, 175, 190))
