--[[
  GABUNGKAN MANTRA - Auto Roll + Auto Fuse (final)

  Mekanisme (hasil bongkar FusionClient UI.lua):
    Roll : Fusion.Remotes.Act:InvokeServer("roll", jumlah)   -> {ok, list={{el, n, mut, isNew}}, err}
           - harus dalam jarak STATION_RANGE (16) dari Hub<world>.RollStone
           - server membatasi ~0,35 dtk per roll ("Slow down")
           - animasi hanya di klien (showRoll); remote dipanggil langsung = TANPA animasi
    Fuse : Act:InvokeServer("fuse", {e1, e2 [, e3]})          -> {ok, spell, isNew, level, fizzle}
           - memakai 1 dari tiap elemen; 3 elemen butuh upgrade "triple"
    Dunia: Act:InvokeServer("world", i)                        -> {ok}
    Resep: Spells.Defs (pair, cross, special 3 elemen) + Limited yang eventnya aktif (bukan drop/mesin)
    Inventaris: Fusion.Remotes.State (OnClientEvent)

  Hanya menggabungkan spell yang BELUM dimiliki (tidak menaikkan level spell lama).
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LP = Players.LocalPlayer

local Fusion = RS:WaitForChild("Fusion")
local Remotes = Fusion:WaitForChild("Remotes")
local Shared = Fusion:WaitForChild("Shared")
local Act = Remotes:WaitForChild("Act")
local Spells = require(Shared.Spells)
local Worlds = require(Shared.Worlds)
local Config = require(Shared.Config)
local G = getgenv()

if G.MSFuse and G.MSFuse.stop then pcall(G.MSFuse.stop) end

local S = {
	running = true,
	autoRoll = true, autoFuse = true, smart = true,
	world = nil,          -- dunia pilihan manual (nil = dunia sekarang)
	reserve = 0,          -- koin yang tidak boleh dipakai roll
	gap = 0.36,           -- jeda antar aksi (menyesuaikan sendiri)
	rolls = 0, fused = 0, status = "Mulai...",
	log = {},
}
G.MSFuse = S

-- ================= STATE =================
S.state = G.MS_state
local conns = {}
table.insert(conns, Remotes.State.OnClientEvent:Connect(function(s)
	if type(s) == "table" and type(s.elements) == "table" then S.state = s; G.MS_state = s end
end))

local RAR = { Common = 1, Uncommon = 2, Rare = 3, Epic = 4, Legendary = 5, Secret = 6 }
local tried = {}

local function fmt(n)
	n = tonumber(n) or 0
	local suf = { "", "K", "M", "B", "T", "Qa", "Qi" }
	local i = 1
	while math.abs(n) >= 1000 and i < #suf do n = n / 1000; i += 1 end
	return (i == 1 and tostring(math.floor(n)) or string.format("%.2f", n)) .. suf[i]
end

local function tulis(t)
	table.insert(S.log, 1, os.date("%H:%M:%S ") .. t)
	if #S.log > 40 then table.remove(S.log) end
	if S.refreshLog then S.refreshLog() end
end

local function jumlah(e)
	local E = S.state and S.state.elements[e]
	return E and tonumber(E.n) or 0
end

local function recipesAll()
	local now = workspace:GetServerTimeNow()
	local list = {}
	for id, d in pairs(Spells.Defs) do
		if type(d.recipe) == "table" and #d.recipe >= 2 then
			local ok = true
			if d.event then
				local ev = Spells.eventOf(id)
				ok = (not d.drop) and (not d.how) and ev ~= nil and ev.at <= now and now < ev.ends
			end
			if ok then
				table.insert(list, { id = id, name = d.name, rec = d.recipe, rar = RAR[Spells.rarity(id)] or 1 })
			end
		end
	end
	return list
end

-- resep spell yang belum dimiliki dan bisa dibuat sekarang
local function kandidat()
	local st = S.state
	if not st then return {} end
	local out = {}
	for _, r in ipairs(recipesAll()) do
		if not st.spells[r.id] and not tried[Spells.key(r.rec)] and (#r.rec < 3 or (st.up and st.up.triple)) then
			local minN = math.huge
			for _, e in ipairs(r.rec) do minN = math.min(minN, jumlah(e)) end
			if minN >= 1 then r.minN = minN; table.insert(out, r) end
		end
	end
	table.sort(out, function(a, b)
		local la, lb = math.min(a.minN, 5), math.min(b.minN, 5)
		if la ~= lb then return la > lb end
		if a.rar ~= b.rar then return a.rar > b.rar end
		return a.name < b.name
	end)
	return out
end

-- dunia yang paling banyak membuka resep baru (elemen kurang semuanya dari dunia itu)
local function duniaPintar()
	local st = S.state
	local wmax = st.wmax or 1
	local score, sisa = {}, 0
	for _, r in ipairs(recipesAll()) do
		if not st.spells[r.id] and (#r.rec < 3 or st.up.triple) then
			local need, bisa = nil, true
			for _, e in ipairs(r.rec) do
				local w = Worlds.ofElement(e) or 1
				if w > wmax then bisa = false break end
				if jumlah(e) < 1 then
					if need and need ~= w then need = -1 else need = need or w end
				end
			end
			if bisa and need and need > 0 then score[need] = (score[need] or 0) + 1; sisa += 1 end
		end
	end
	local best, bs = nil, 0
	for w = 1, wmax do
		if (score[w] or 0) > bs then best, bs = w, score[w] end
	end
	return best, bs, sisa
end

-- ================= AKSI =================
local function act(a, b)
	local ok, res = pcall(function() return Act:InvokeServer(a, b) end)
	if not ok or type(res) ~= "table" then return { ok = false, err = tostring(res) } end
	return res
end

local function hrp()
	local c = LP.Character
	return c and c:FindFirstChild("HumanoidRootPart")
end

local function dekatkanKeBatu()
	local st = S.state
	local hub = Worlds.hub(st.world or 1)
	local stone = hub and hub:FindFirstChild("RollStone", true)
	local h = hrp()
	if not (stone and stone:IsA("BasePart") and h) then return false end
	local range = (Config.STATION_RANGE or 16)
	if (h.Position - stone.Position).Magnitude > range - 3 then
		h.AssemblyLinearVelocity = Vector3.zero
		h.CFrame = CFrame.new(stone.Position + Vector3.new(0, 3, -math.min(8, range - 6)), stone.Position)
		task.wait(0.15)
	end
	return true
end

local function fuse(r)
	local res = act("fuse", r.rec)
	if not res.ok then
		if res.err == "Slow down" then S.gap = math.min(S.gap + 0.05, 2); return false end
		tried[Spells.key(r.rec)] = true
		tulis("Gagal fuse " .. r.name .. ": " .. tostring(res.err))
		return false
	end
	if res.fizzle then
		tried[Spells.key(r.rec)] = true
		tulis("Fizzle: " .. table.concat(r.rec, "+"))
		return false
	end
	S.fused += 1
	S.state.spells[res.spell or r.id] = res.level or 1
	for _, e in ipairs(r.rec) do
		local E = S.state.elements[e]; if E then E.n = (tonumber(E.n) or 1) - 1 end
	end
	tulis("FUSE BARU: " .. r.name .. "  (" .. table.concat(r.rec, " + ") .. ")")
	return true
end

local function pindahDunia(w)
	S.status = "Pindah ke World " .. w .. "..."
	local res = act("world", w)
	if not res.ok then
		tulis("Gagal pindah World " .. w .. ": " .. tostring(res.err))
		return false
	end
	local t = os.clock()
	while S.running and (S.state.world ~= w) and os.clock() - t < 6 do task.wait(0.1) end
	S.state.world = w
	task.wait(1.2) -- tunggu hub dimuat
	tulis("Pindah ke World " .. w .. " (" .. tostring((Worlds.get(w) or {}).name) .. ")")
	return true
end

local lastErr = ""
local function roll()
	local st = S.state
	local n = (st.passes and st.passes.roll10) and 10 or (st.up and st.up.multi) or 1
	local biaya = (st.rollCost or 0) * n
	if (st.freeRolls or 0) <= 0 and (st.coins or 0) - biaya < S.reserve then
		S.status = "Koin kurang (butuh " .. fmt(biaya) .. ")"
		task.wait(1.5)
		return
	end
	if not dekatkanKeBatu() then S.status = "Roll Stone tidak ditemukan"; task.wait(1); return end
	local res = act("roll", n)
	if res.ok then
		S.rolls += 1
		S.gap = math.max(0.34, S.gap - 0.005)
		local got = {}
		for _, it in ipairs(res.list or { res }) do
			if it.el then
				local E = st.elements[it.el]
				if E then E.n = it.n or E.n else st.elements[it.el] = { n = it.n or 1, m = it.mut or 0 } end
				if it.isNew then tulis("ELEMEN BARU: " .. it.el) end
				table.insert(got, it.el)
			end
		end
		S.status = "Roll x" .. n .. ": " .. table.concat(got, ", ")
		lastErr = ""
	else
		local e = tostring(res.err)
		if e == "Slow down" then
			S.gap = math.min(S.gap + 0.03, 2)
		elseif e:find("Roll Stone") then
			dekatkanKeBatu()
		else
			S.status = "Roll gagal: " .. e
			if e ~= lastErr then tulis("Roll gagal: " .. e) end
			lastErr = e
			task.wait(1)
		end
	end
end

-- ================= LOOP UTAMA =================
task.spawn(function()
	while S.running do
		local st = S.state
		if not st then
			S.status = "Menunggu data inventaris..."
			task.wait(0.5)
		else
			local kerja = false
			if S.autoFuse then
				local c = kandidat()
				if #c > 0 then fuse(c[1]); kerja = true end
			end
			if not kerja and S.autoRoll then
				local target = S.world or st.world or 1
				if S.smart then
					local w = duniaPintar()
					if w then target = w end
				end
				target = math.clamp(target, 1, st.wmax or 1)
				if target ~= st.world then
					pindahDunia(target)
				else
					roll()
				end
				kerja = true
			end
			if not kerja then S.status = "Diam (Auto Roll & Fuse mati)"; task.wait(0.5) end
			task.wait(S.gap)
		end
	end
end)

-- ================= UI =================
local C = {
	bg = Color3.fromRGB(22, 16, 36), panel = Color3.fromRGB(34, 26, 54), accent = Color3.fromHex("#b65cff"),
	on = Color3.fromRGB(64, 170, 96), off = Color3.fromRGB(86, 72, 110), text = Color3.fromRGB(240, 235, 255),
	sub = Color3.fromRGB(180, 165, 215), gold = Color3.fromRGB(255, 210, 80),
}
local function new(cls, props, kids)
	local o = Instance.new(cls)
	for k, v in pairs(props or {}) do if k ~= "Parent" then o[k] = v end end
	for _, k in ipairs(kids or {}) do k.Parent = o end
	o.Parent = props and props.Parent
	return o
end
local function corner(r) return new("UICorner", { CornerRadius = UDim.new(0, r or 8) }) end
local function txt(props)
	props.BackgroundTransparency = 1
	props.Font = props.Font or Enum.Font.GothamMedium
	props.TextColor3 = props.TextColor3 or C.text
	props.TextSize = props.TextSize or 13
	props.TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left
	return new("TextLabel", props)
end

local gui = new("ScreenGui", { Name = "MSAutoFuse", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
pcall(function() gui.Parent = gethui() end)
if not gui.Parent then gui.Parent = game:GetService("CoreGui") end

local main = new("Frame", {
	Size = UDim2.fromOffset(330, 430), Position = UDim2.new(1, -350, 0.5, -215),
	BackgroundColor3 = C.bg, Parent = gui,
}, { corner(12), new("UIStroke", { Color = C.accent, Thickness = 2 }) })

-- header (drag)
local head = new("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.panel, Parent = main }, { corner(12) })
txt({ Text = "✦ Gabungkan Mantra • Auto", Font = Enum.Font.GothamBold, TextSize = 15, Size = UDim2.new(1, -80, 1, 0), Position = UDim2.fromOffset(12, 0), Parent = head })
local function hbtn(t, x, col)
	return new("TextButton", { Text = t, Size = UDim2.fromOffset(26, 24), Position = UDim2.new(1, x, 0, 6), BackgroundColor3 = col,
		TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 14, AutoButtonColor = true, Parent = head }, { corner(6) })
end
local bMin = hbtn("–", -62, C.off)
local bClose = hbtn("X", -32, Color3.fromRGB(190, 55, 70))

do -- drag
	local drag, start, pos
	head.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			drag, start, pos = true, i.Position, main.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			main.Position = UDim2.new(pos.X.Scale, pos.X.Offset + d.X, pos.Y.Scale, pos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then drag = false end
	end)
end

local body = new("Frame", { Size = UDim2.new(1, -20, 1, -46), Position = UDim2.fromOffset(10, 42), BackgroundTransparency = 1, Parent = main })

-- statistik
local stats = new("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundColor3 = C.panel, Parent = body }, { corner(8) })
local lCoin = txt({ Text = "", TextColor3 = C.gold, Font = Enum.Font.GothamBold, Size = UDim2.new(0.5, -8, 0, 20), Position = UDim2.fromOffset(8, 4), Parent = stats })
local lWorld = txt({ Text = "", Size = UDim2.new(0.5, -8, 0, 20), Position = UDim2.new(0.5, 0, 0, 4), Parent = stats })
local lCount = txt({ Text = "", TextColor3 = C.sub, Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 23), Parent = stats })
local lStatus = txt({ Text = "", TextColor3 = C.sub, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Size = UDim2.new(1, -16, 0, 18), Position = UDim2.fromOffset(8, 41), Parent = stats })

-- toggle
local toggles = {}
local function toggle(label, key, y, x, w)
	local b = new("TextButton", { Size = UDim2.new(w, -4, 0, 32), Position = UDim2.new(x, x > 0 and 4 or 0, 0, y),
		Font = Enum.Font.GothamBold, TextSize = 13, TextColor3 = C.text, AutoButtonColor = true, Parent = body }, { corner(8) })
	local function paint()
		b.Text = label .. (S[key] and ": ON" or ": OFF")
		b.BackgroundColor3 = S[key] and C.on or C.off
	end
	b.MouseButton1Click:Connect(function() S[key] = not S[key]; paint() end)
	toggles[key] = paint
	paint()
end
toggle("Auto Roll", "autoRoll", 70, 0, 0.5)
toggle("Auto Fuse", "autoFuse", 70, 0.5, 0.5)
toggle("Dunia Pintar", "smart", 106, 0, 1)

-- pilih dunia manual
txt({ Text = "Dunia manual (dipakai saat Dunia Pintar OFF / tidak ada kebutuhan):", TextColor3 = C.sub, TextSize = 11, Size = UDim2.new(1, 0, 0, 16), Position = UDim2.fromOffset(0, 142), Parent = body })
local wrow = new("Frame", { Size = UDim2.new(1, 0, 0, 28), Position = UDim2.fromOffset(0, 160), BackgroundTransparency = 1, Parent = body },
	{ new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 4) }) })
local wbtns = {}
for i = 1, 9 do
	local b = new("TextButton", { Text = tostring(i), Size = UDim2.fromOffset(30, 28), Font = Enum.Font.GothamBold, TextSize = 13,
		TextColor3 = C.text, BackgroundColor3 = C.off, Parent = wrow }, { corner(6) })
	b.MouseButton1Click:Connect(function()
		if S.state and i <= (S.state.wmax or 1) then S.world = (S.world == i) and nil or i end
	end)
	wbtns[i] = b
end

-- cadangan koin
txt({ Text = "Sisakan koin minimal:", TextColor3 = C.sub, Size = UDim2.new(0.5, 0, 0, 28), Position = UDim2.fromOffset(0, 194), Parent = body })
local box = new("TextBox", { Text = "0", PlaceholderText = "mis. 50M", ClearTextOnFocus = false, Size = UDim2.new(0.5, 0, 0, 28), Position = UDim2.new(0.5, 0, 0, 194),
	BackgroundColor3 = C.panel, TextColor3 = C.gold, Font = Enum.Font.GothamBold, TextSize = 13, Parent = body }, { corner(6) })
box.FocusLost:Connect(function()
	local t = box.Text:upper():gsub("%s", "")
	local num, suf = t:match("^([%d%.]+)(%a*)$")
	local mult = ({ [""] = 1, K = 1e3, M = 1e6, B = 1e9, T = 1e12, QA = 1e15, QI = 1e18 })[suf or ""]
	S.reserve = (tonumber(num) and mult) and tonumber(num) * mult or 0
	box.Text = fmt(S.reserve)
end)

-- log
local logF = new("ScrollingFrame", { Size = UDim2.new(1, 0, 1, -232), Position = UDim2.fromOffset(0, 230), BackgroundColor3 = C.panel,
	ScrollBarThickness = 4, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, BorderSizePixel = 0, Parent = body }, { corner(8) })
local logL = txt({ Text = "", TextSize = 12, Font = Enum.Font.Code, TextColor3 = Color3.fromRGB(200, 255, 215), TextWrapped = true,
	TextYAlignment = Enum.TextYAlignment.Top, Size = UDim2.new(1, -12, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Position = UDim2.fromOffset(6, 4), Parent = logF })
function S.refreshLog() logL.Text = table.concat(S.log, "\n") end

-- minimize
local mini = false
bMin.MouseButton1Click:Connect(function()
	mini = not mini
	body.Visible = not mini
	TweenService:Create(main, TweenInfo.new(0.2), { Size = mini and UDim2.fromOffset(330, 36) or UDim2.fromOffset(330, 430) }):Play()
end)

-- refresh statistik
task.spawn(function()
	while S.running do
		local st = S.state
		if st then
			local w, skor, sisa = duniaPintar()
			lCoin.Text = "💰 " .. fmt(st.coins)
			lWorld.Text = "🌍 World " .. tostring(st.world) .. " / " .. tostring(st.wmax)
			local k = #kandidat()
			lCount.Text = ("Roll: %d  •  Fuse baru: %d  •  Siap fuse: %d"):format(S.rolls, S.fused, k)
			lStatus.Text = S.status .. ((S.smart and w) and ("  |  target W" .. w .. " (" .. skor .. " resep)") or "")
			for i, b in ipairs(wbtns) do
				local open = i <= (st.wmax or 1)
				b.BackgroundColor3 = (S.world == i) and C.accent or (i == st.world and C.on) or (open and C.off) or Color3.fromRGB(50, 44, 60)
				b.TextColor3 = open and C.text or Color3.fromRGB(110, 100, 120)
			end
		end
		task.wait(0.5)
	end
end)

function S.stop()
	S.running = false
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	pcall(function() gui:Destroy() end)
end
bClose.MouseButton1Click:Connect(S.stop)

tulis("Script aktif. Animasi roll & fuse dilewati (remote langsung).")
