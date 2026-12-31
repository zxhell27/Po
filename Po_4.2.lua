--[[ GloryBound Hub (tablet friendly)
  Auto Push    : TrainRep ke server, 3 rep/dtk (batas server), batch 0.5 dtk
  Auto Click   : tekan E (keybind push game) -> game yang hitung
  Auto x2/x3   : tekan lingkaran pengali (BarbellTargetsU9) otomatis, ~0.45 dtk setelah muncul
                 (server menolak tap yang terlalu cepat, jadi sengaja ditunda)
  Auto Rebirth : barbell penuh -> tahan E di mesin (cadangan: jalan ke patung lalu balik)
  Auto Attack  : Archer. Kamu yang membidik (tengah layar/kamera), script yang menembak.
                 Quick  = spam tembakan cepat (tiap ke-3 otomatis Volley 3 panah) -> DPS tertinggi
                 Charged= tahan penuh lalu lepas (dmg 2.2x, tembus 2 musuh) -> bagus untuk barisan musuh
  JANGAN pakai remote AddStrength/GiveCash/AdminGive/AutoFarm: itu jebakan anti-cheat.
]]
if getgenv().GB_AT then pcall(getgenv().GB_AT.kill) end

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VIM = game:GetService("VirtualInputManager")
local lp = Players.LocalPlayer
local Remotes = RS:WaitForChild("Remotes")
local TrainRep = Remotes:WaitForChild("TrainRep")

local RATE, SEND_EVERY = 3, 0.5
pcall(function()
    local T = require(RS.Shared.Config).Training
    RATE = tonumber(T.MaxRepsPerSecond) or 3
    SEND_EVERY = math.max(0.2, tonumber(T.RepSendInterval) or 0.5)
end)

local S = {
    mode = "off", rebirth = false, tap = false, attack = false, atkMode = "quick",
    alive = true, sent = 0, taps = 0, shots = 0, busy = false, lastBench = nil, info = "", st = {}, conns = {},
}
getgenv().GB_AT = S

local function training() local t = lp:GetAttribute("Training") return type(t) == "string" and t ~= "" end
local function mult() return 2 ^ math.max(0, math.floor(tonumber(lp:GetAttribute("StrengthBoostTier")) or 0)) end
local function hrp() local c = lp.Character return c and c:FindFirstChild("HumanoidRootPart") end
local function alive()
    local c = lp.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return h and h.Health > 0
end
-- loop aman: error di satu putaran tidak mematikan loop
local function loop(interval, fn)
    task.spawn(function()
        while S.alive do
            local ok, err = pcall(fn)
            if not ok then S.info = "err: " .. tostring(err):sub(1, 60) end
            task.wait(type(interval) == "function" and interval() or interval)
        end
    end)
end
local function click(x, y, hold)
    VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
    task.wait(hold or 0.04)
    VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
end

-- ===== State server =====
table.insert(S.conns, Remotes.StateSync.OnClientEvent:Connect(function(m)
    if type(m) == "table" and type(m.data) == "table" and m.full then
        for k, v in pairs(m.data) do if type(v) ~= "table" then S.st[k] = v end end
    end
end))
local function sync() pcall(function() Remotes.RequestSync:FireServer() end) end

-- ===================== UI (tablet) =====================
local gui = Instance.new("ScreenGui")
gui.Name = "GB_Hub"; gui.ResetOnSpawn = false; gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.DisplayOrder = 50
gui.Parent = (gethui and gethui()) or game:GetService("CoreGui")

local scale = Instance.new("UIScale", gui)
local function rescale()
    local cam = workspace.CurrentCamera
    local v = cam and cam.ViewportSize or Vector2.new(1024, 768)
    -- panel 260x~420 harus muat; tablet kecil dikecilkan, layar besar sedikit dibesarkan
    scale.Scale = math.clamp(math.min(v.X / 900, v.Y / 520), 0.7, 1.25)
end
rescale()
table.insert(S.conns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale))

local C_BG, C_OFF, C_ON, C_TXT = Color3.fromRGB(22, 20, 28), Color3.fromRGB(52, 49, 64), Color3.fromRGB(46, 150, 84), Color3.new(1, 1, 1)

local main = Instance.new("Frame", gui)
main.Size = UDim2.fromOffset(264, 0); main.AutomaticSize = Enum.AutomaticSize.Y
main.Position = UDim2.fromOffset(16, 70); main.BackgroundColor3 = C_BG; main.Active = true
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)
local pad = Instance.new("UIPadding", main)
pad.PaddingLeft, pad.PaddingRight, pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 10), UDim.new(0, 10), UDim.new(0, 8), UDim.new(0, 10)
local list = Instance.new("UIListLayout", main)
list.Padding = UDim.new(0, 8); list.SortOrder = Enum.SortOrder.LayoutOrder

-- title bar (drag + minimize)
local bar = Instance.new("Frame", main)
bar.Size = UDim2.new(1, 0, 0, 40); bar.BackgroundTransparency = 1; bar.LayoutOrder = 0; bar.Active = true
local title = Instance.new("TextLabel", bar)
title.Size = UDim2.new(1, -50, 1, 0); title.BackgroundTransparency = 1; title.Font = Enum.Font.GothamBlack
title.TextSize = 17; title.TextColor3 = C_TXT; title.TextXAlignment = Enum.TextXAlignment.Left; title.Text = "GloryBound Hub"
local minBtn = Instance.new("TextButton", bar)
minBtn.Size = UDim2.fromOffset(44, 36); minBtn.Position = UDim2.new(1, -44, 0, 2)
minBtn.BackgroundColor3 = C_OFF; minBtn.Font = Enum.Font.GothamBlack; minBtn.TextSize = 22; minBtn.TextColor3 = C_TXT; minBtn.Text = "–"
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 8)

local body = Instance.new("Frame", main)
body.Size = UDim2.new(1, 0, 0, 0); body.AutomaticSize = Enum.AutomaticSize.Y; body.BackgroundTransparency = 1; body.LayoutOrder = 1
local grid = Instance.new("UIGridLayout", body)
grid.CellSize = UDim2.new(0.5, -4, 0, 48); grid.CellPadding = UDim2.fromOffset(8, 8); grid.SortOrder = Enum.SortOrder.LayoutOrder

local status = Instance.new("TextLabel", main)
status.Size = UDim2.new(1, 0, 0, 0); status.AutomaticSize = Enum.AutomaticSize.Y; status.BackgroundTransparency = 1
status.Font = Enum.Font.GothamMedium; status.TextSize = 13; status.TextColor3 = Color3.fromRGB(205, 205, 215)
status.TextWrapped = true; status.TextXAlignment = Enum.TextXAlignment.Left; status.LayoutOrder = 2; status.Text = ""

local toggles = {}
local function toggle(order, text, get, set)
    local b = Instance.new("TextButton", body)
    b.LayoutOrder = order; b.BackgroundColor3 = C_OFF; b.AutoButtonColor = true
    b.Font = Enum.Font.GothamBold; b.TextSize = 15; b.TextColor3 = C_TXT; b.TextWrapped = true; b.Text = text
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.Activated:Connect(function() pcall(set) end)   -- Activated = klik mouse & sentuhan
    table.insert(toggles, { b = b, get = get, text = text })
    return b
end
toggle(1, "Auto Push", function() return S.mode == "push" end, function() S.mode = (S.mode == "push") and "off" or "push" end)
toggle(2, "Auto Click", function() return S.mode == "click" end, function() S.mode = (S.mode == "click") and "off" or "click" end)
toggle(3, "Auto x2 Tap", function() return S.tap end, function() S.tap = not S.tap end)
toggle(4, "Auto Rebirth", function() return S.rebirth end, function() S.rebirth = not S.rebirth; if S.rebirth then sync() end end)
toggle(5, "Auto Attack", function() return S.attack end, function() S.attack = not S.attack end)
local modeBtn = toggle(6, "Mode: Quick", function() return false end, function() S.atkMode = (S.atkMode == "quick") and "charged" or "quick" end)
local closeBtn = toggle(7, "Tutup Hub", function() return false end, function() S.kill() end)
closeBtn.BackgroundColor3 = Color3.fromRGB(130, 40, 44)

-- tombol kecil saat diciutkan
local pill = Instance.new("TextButton", gui)
pill.Size = UDim2.fromOffset(64, 48); pill.Position = main.Position; pill.Visible = false
pill.BackgroundColor3 = C_ON; pill.Font = Enum.Font.GothamBlack; pill.TextSize = 18; pill.TextColor3 = C_TXT; pill.Text = "GB"
Instance.new("UICorner", pill).CornerRadius = UDim.new(0, 12)
minBtn.Activated:Connect(function() pill.Position = main.Position; main.Visible = false; pill.Visible = true end)

-- drag (mouse + touch) untuk panel & pill
local function draggable(handle, target, onTap)
    local dragging, start, startPos, moved
    handle.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, start, startPos = true, false, i.Position, target.Position
            local c; c = i.Changed:Connect(function()
                if i.UserInputState == Enum.UserInputState.End then
                    dragging = false; c:Disconnect()
                    if not moved and onTap then onTap() end
                end
            end)
        end
    end)
    table.insert(S.conns, UIS.InputChanged:Connect(function(i)
        if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            local d = (i.Position - start) / scale.Scale
            if d.Magnitude > 6 then moved = true end
            target.Position = UDim2.fromOffset(startPos.X.Offset + d.X, startPos.Y.Offset + d.Y)
        end
    end))
end
draggable(bar, main)
draggable(pill, pill, function() main.Position = pill.Position; pill.Visible = false; main.Visible = true end)

function S.kill()
    S.alive = false; S.mode = "off"; S.rebirth = false; S.tap = false; S.attack = false
    for _, c in ipairs(S.conns) do pcall(function() c:Disconnect() end) end
    pcall(function() VIM:SendMouseButtonEvent(0, 0, 0, false, game, 0) end)
    pcall(function() gui:Destroy() end)
end

-- ===================== Auto Push =====================
do
    local acc, last = 0, os.clock()
    loop(SEND_EVERY, function()
        local now = os.clock()
        if S.mode == "push" and not S.busy and training() then
            acc += (now - last) * RATE
            local n = math.floor(acc)
            if n > 0 then acc -= n; TrainRep:FireServer(n); S.sent += n end
        else
            acc = 0
        end
        last = now
    end)
end

-- ===================== Auto Click (E) =====================
loop(function() return 1 / RATE + 0.02 end, function()
    if S.mode == "click" and not S.busy and training() then
        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        task.wait(0.03)
        VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game)
        S.sent += 1
    end
end)

-- ===================== Auto x2/x3 Tap =====================
do
    local TAP_DELAY = 0.45          -- server: tap < ~0.3 dtk setelah muncul = ditolak ("floor")
    local curKey, seenAt, clicked = nil, 0, false
    loop(0.05, function()
        if not S.tap then curKey = nil return end
        local g = lp.PlayerGui:FindFirstChild("BarbellTargetsU9")
        local hit = g and g:FindFirstChild("Hit")
        if not (hit and hit.Visible and g.Enabled) then curKey = nil return end
        local key = tostring(hit.AbsolutePosition)
        if key ~= curKey then curKey, seenAt, clicked = key, os.clock(), false end
        if not clicked and os.clock() - seenAt >= TAP_DELAY then
            clicked = true
            -- AbsolutePosition = koordinat GUI (tanpa topbar); VIM = koordinat layar -> selalu + inset
            local gp = hit.AbsolutePosition + hit.AbsoluteSize / 2
            -- pengaman: tombol paling atas di titik ini HARUS lingkaran x2, kalau bukan (mis. tombol toko) batal
            local okTop = false
            pcall(function()
                for _, o in ipairs(lp.PlayerGui:GetGuiObjectsAtPosition(gp.X, gp.Y)) do
                    if o == hit then okTop = true break end
                    if o:IsA("GuiButton") or (o:IsA("GuiObject") and o.Active and o.BackgroundTransparency < 1) then break end
                end
            end)
            if okTop then
                local p = gp + GuiService:GetGuiInset()
                -- kalau lingkaran ada di bawah panel hub, sembunyikan panel sebentar supaya klik tidak kena hub
                local hidden = {}
                for _, o in ipairs({ main, pill }) do
                    if o.Visible then
                        local a, s = o.AbsolutePosition, o.AbsoluteSize
                        if gp.X >= a.X - 4 and gp.X <= a.X + s.X + 4 and gp.Y >= a.Y - 4 and gp.Y <= a.Y + s.Y + 4 then
                            o.Visible = false; table.insert(hidden, o)
                        end
                    end
                end
                if #hidden > 0 then task.wait(0.05) end
                click(p.X, p.Y, 0.04)
                for _, o in ipairs(hidden) do o.Visible = true end
                S.taps += 1
            else
                S.info = "x2: tertutup UI lain, dilewati"
            end
        end
    end)
end

-- ===================== Auto Attack (Archer) =====================
local function isRanged()
    local k = tostring(lp:GetAttribute("Kit") or "")
    return k == "Archer" or k:lower():find("arch") ~= nil or k:lower():find("bow") ~= nil
end
local function aimPoint()
    -- kamera = arah bidik game (crosshair tengah). Di PC tanpa shift-lock pakai posisi mouse.
    if not UIS.TouchEnabled and UIS.MouseBehavior ~= Enum.MouseBehavior.LockCenter then
        local m = UIS:GetMouseLocation()
        return m.X, m.Y
    end
    local v = workspace.CurrentCamera.ViewportSize
    return v.X / 2, v.Y * 0.42
end
local function overOurGui(x, y)
    local inset = GuiService:GetGuiInset()
    x, y = x - inset.X, y - inset.Y   -- layar -> koordinat GUI
    for _, o in ipairs({ main, pill }) do
        if o.Visible then
            local a, s = o.AbsolutePosition, o.AbsoluteSize
            if x >= a.X and x <= a.X + s.X and y >= a.Y and y <= a.Y + s.Y then return true end
        end
    end
    return false
end
loop(function() return S.atkMode == "quick" and 0.09 or 0.05 end, function()
    if not (S.attack and not S.busy and alive() and not training()) then return end
    if lp:GetAttribute("Spectating") == true then return end
    local x, y = aimPoint()
    if overOurGui(x, y) then return end
    if S.atkMode == "quick" then
        -- tahan < 0.2 dtk = quick shot; klik saat cooldown di-buffer game -> tembak tepat saat siap
        click(x, y, 0.05)
    else
        -- charged: tahan sampai penuh (maxCharge 1 dtk) lalu lepas
        VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        local t0 = os.clock()
        while S.alive and S.attack and os.clock() - t0 < 1.12 do task.wait(0.03) end
        VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        task.wait(0.5)
    end
    S.shots += 1
end)

-- ===================== Auto Rebirth =====================
-- Server mengembalikan teleport jarak jauh, jadi karakter BERJALAN (pathfinding) ke tujuan.
local PFS = game:GetService("PathfindingService")
local function walkTo(goal, near, timeout)
    local c = lp.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local root = hrp()
    if not (h and root) then return false end
    local function close() return (Vector3.new(goal.X, root.Position.Y, goal.Z) - root.Position).Magnitude <= near end
    if close() then return true end
    local t0 = os.clock()
    local path = PFS:CreatePath({ AgentRadius = 2, AgentHeight = 5, AgentCanJump = true })
    local okc = pcall(function() path:ComputeAsync(root.Position, goal) end)
    if okc and path.Status == Enum.PathStatus.Success then
        for _, w in ipairs(path:GetWaypoints()) do
            if not S.alive or os.clock() - t0 > timeout then break end
            if w.Action == Enum.PathWaypointAction.Jump then h.Jump = true end
            h:MoveTo(w.Position)
            local t1 = os.clock()
            while os.clock() - t1 < 2 and (Vector3.new(w.Position.X, root.Position.Y, w.Position.Z) - root.Position).Magnitude > 2.5 do task.wait(0.05) end
            if close() then break end
        end
    end
    while not close() and os.clock() - t0 < timeout do h:MoveTo(goal); task.wait(0.2) end  -- sisa jarak
    return close()
end
S.walkTo = walkTo

local function doRebirth()
    local root = hrp(); if not root then return false end
    local st = workspace:FindFirstChild("Lobby") and workspace.Lobby:FindFirstChild("Stations")
    local shrine = st and st:FindFirstChild("RebirthShrine") and st.RebirthShrine:FindFirstChild("PromptPart")
    if not shrine then S.info = "Patung rebirth tidak ketemu" return false end

    S.busy = true
    local ok = false
    pcall(function()
        local bench = training() and lp:GetAttribute("Training") or S.lastBench
        local back = root.Position
        local r0 = tonumber(lp:GetAttribute("Rebirth")) or 0
        S.info = "Rebirth: keluar mesin..."
        if training() then Remotes.TrainStop:FireServer(); task.wait(0.8) end
        S.info = "Rebirth: jalan ke patung..."
        if not walkTo(shrine.Position, 6, 25) then S.info = "Rebirth: patung tidak terjangkau" return end
        task.wait(0.3)
        S.info = "Rebirth: di patung..."
        Remotes.Rebirth:FireServer()
        local t0 = os.clock()
        while os.clock() - t0 < 8 and (tonumber(lp:GetAttribute("Rebirth")) or 0) == r0 do task.wait(0.2) end
        ok = (tonumber(lp:GetAttribute("Rebirth")) or 0) > r0
        S.info = ok and ("Rebirth sukses -> " .. tostring(lp:GetAttribute("Rebirth"))) or "Rebirth gagal"
        S.st.RebirthReady = false
        task.wait(2)
        local pr = bench and workspace.Lobby:FindFirstChild("Gym")
        pr = pr and pr:FindFirstChild("Barbells") and pr.Barbells:FindFirstChild(bench)
        pr = pr and pr:FindFirstChild("Prompt") and pr.Prompt:FindFirstChild("TrainPrompt")
        S.info = "Rebirth: balik ke mesin..."
        walkTo(pr and pr.Parent.Position or back, 3, 25)
        task.wait(0.3)
        if pr then --STATUE_END
            for _ = 1, 4 do
                if training() then break end
                pcall(fireproximityprompt, pr); task.wait(1)
            end
        end
        task.wait(1); sync()
    end)
    S.busy = false
    return ok
end
-- Cara utama: di mesin, saat barbell penuh tombol push jadi "REBIRTH [E] - HOLD TO REBIRTH" -> tahan E.
local function holdRebirth()
    if not training() then return false end
    S.busy = true
    local r0 = tonumber(lp:GetAttribute("Rebirth")) or 0
    local ok = false
    S.info = "Rebirth: tahan E..."
    task.wait(0.15)   -- biarkan tap E dari Auto Click yang sedang jalan selesai dulu
    pcall(function()
        VIM:SendKeyEvent(true, Enum.KeyCode.E, false, game)
        local t0 = os.clock()
        while S.alive and os.clock() - t0 < 6 and (tonumber(lp:GetAttribute("Rebirth")) or 0) == r0 do task.wait(0.1) end
    end)
    pcall(function() VIM:SendKeyEvent(false, Enum.KeyCode.E, false, game) end)
    ok = (tonumber(lp:GetAttribute("Rebirth")) or 0) > r0
    S.info = ok and ("Rebirth sukses -> " .. tostring(lp:GetAttribute("Rebirth"))) or "Tahan E gagal"
    if ok then
        S.st.RebirthReady = false
        task.wait(2.5)   -- efek/cutscene rebirth
        -- kalau terlempar dari mesin, duduk lagi (mesin ada di dekat)
        if not training() and S.lastBench then
            local pr = workspace.Lobby.Gym.Barbells:FindFirstChild(S.lastBench)
            pr = pr and pr:FindFirstChild("Prompt") and pr.Prompt:FindFirstChild("TrainPrompt")
            if pr then
                walkTo(pr.Parent.Position, 3, 15)
                for _ = 1, 4 do if training() then break end pcall(fireproximityprompt, pr); task.wait(1) end
            end
        end
        sync()
    end
    S.busy = false
    return ok
end
S.holdRebirth = holdRebirth

do
    local lastSync, fails = 0, 0
    loop(0.5, function()
        if training() then S.lastBench = lp:GetAttribute("Training") end
        if not (S.rebirth and not S.busy and lp:GetAttribute("Zone") == "Lobby") then return end
        if os.clock() - lastSync > 5 then lastSync = os.clock(); sync() end
        if S.st.RebirthReady == true and (training() or S.lastBench) then
            local ok = training() and holdRebirth()
            if not ok and fails >= 1 then ok = doRebirth() end   -- cadangan: jalan ke patung
            fails = ok and 0 or fails + 1
            if fails >= 3 then S.rebirth = false; S.info = "Auto Rebirth mati: gagal 3x" end
            lastSync = 0
        end
    end)
end

-- ===================== Status =====================
loop(0.25, function()
    for _, t in ipairs(toggles) do
        if t.get() then t.b.BackgroundColor3 = C_ON elseif t.b ~= closeBtn then t.b.BackgroundColor3 = C_OFF end
    end
    modeBtn.Text = S.atkMode == "quick" and "Mode: Quick" or "Mode: Charged"
    local st = S.st
    status.Text = string.format(
        "%s\nRep %d | Tap x2 %d | Tembak %d\nStr %s/%s | Rebirth %s%s | Boost x%d%s%s",
        training() and ("Mesin " .. tostring(lp:GetAttribute("Training"))) or "Tidak di mesin",
        S.sent, S.taps, S.shots,
        tostring(st.Strength or "?"), tostring(st.StrengthCap or "?"), tostring(lp:GetAttribute("Rebirth") or "?"),
        st.RebirthReady and " READY" or "", mult(),
        (S.attack and not isRanged()) and "\n(Kit bukan Archer)" or "",
        S.info ~= "" and ("\n" .. S.info) or "")
end)

sync()
print("[GB Hub] siap")
