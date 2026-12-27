--[[
  Pixel Odyssey - Auto Perfect  v4.3  (PC + Android)
  Kelas: Aion (Ouroboros / Eternity) · Auto Battle · Auto Build · Rapikan · Upgrade potensi · Umbra · Form · Skip ULTRA

  CARA PAKAI DI HP:
    1. Salin folder AutoKK (isi: po_terbaru.lua + pixelodyssey.json) ke folder workspace executor HP.
    2. Jalankan:  loadstring(readfile("AutoKK/po_terbaru.lua"))()
    Tanpa pixelodyssey.json skrip tetap jalan dengan pengaturan bawaan.


  Sumber waktu (dibaca dari game, bukan ditebak):
    PO2_Beats   (atribut pemain)  : jadwal ketukan semua prompt tekan (ring, impact, rhythm, clock,
                                    decree, hours, feint, double, blind, beam ...)  -> tekan tepat waktu
    PO2_Hold    (atribut pemain)  : lama tahan untuk QTE hold pemain                 -> tekan, tahan, lepas
    PO2_Sigil   (atribut pemain)  : urutan arah sigil 1=atas 2=kanan 3=bawah 4=kiri  -> ketik arah
    BeatRing.Beat (atribut GUI)   : waktu ketukan Boss Hold & Swing                   -> tahan/lepas, panah arah
    MashPlate / "BREAK FREE"      : mash & lepas cengkeraman                          -> tekan beruntun
    PO2Dodge / PO2Trial           : minigame menghindar & trial bos                   -> jiwa dipindah ke titik aman
  Analisis: pesan server (Remotes.Event) + Rules.preview -> saran langkah tiap giliran.
]]

local VERSI = "4.3"
local G = (getgenv and getgenv()) or _G
if G.POAP and G.POAP.Stop then pcall(G.POAP.Stop) end
if G.PO_SPY then pcall(G.PO_SPY) end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local RS = game:GetService("ReplicatedStorage")
local VIM = nil
pcall(function() VIM = game:GetService("VirtualInputManager") end)
local lp = Players.LocalPlayer
local pg = lp:WaitForChild("PlayerGui")
local HP = UIS.TouchEnabled and not UIS.KeyboardEnabled

--------------------------------------------------------------------- file aman
local fs = {}
function fs.ada(f) local ok, r = pcall(function() return isfile and isfile(f) end) return ok and r end
function fs.baca(f) local ok, r = pcall(function() return readfile(f) end) return ok and r or nil end
function fs.tulis(f, x) pcall(function() writefile(f, x) end) end
function fs.tambah(f, x)
  if appendfile and pcall(appendfile, f, x) then return end
  fs.tulis(f, (fs.baca(f) or "") .. x)
end
pcall(function() if isfolder and not isfolder("AutoKK") then makefolder("AutoKK") end end)

local PO2 = RS:FindFirstChild("PO2")
local function req(m) local ok, r = pcall(require, m) if ok then return r end end
local Settings = req(lp:WaitForChild("PlayerScripts"):WaitForChild("PO2"):WaitForChild("Settings", 5))
local Rules = PO2 and PO2:FindFirstChild("Rules") and req(PO2.Rules)
local Data = PO2 and PO2:FindFirstChild("Data") and req(PO2.Data)
local Modes = PO2 and PO2:FindFirstChild("Modes") and req(PO2.Modes)

--------------------------------------------------------------------- config
local FILE = "AutoKK/pixelodyssey.json"
local cfg = {
  Aktif = true, Kalibrasi = true, Hindar = true, Trial = true, Mash = true, Layar = true,
  Analisis = true, Log = false, Graze = false, AutoBattle = true, JedaBattle = 0.6,
  AutoLanjut = true, Rute = "untung",   -- untung | sulit | aman
  AutoBuild = true, BuildMode = "nm", Respec = true,   -- op | bos | nm | tank
  AutoJual = false, JualKelasLain = true, JualTempa = false, MailPilih = true, MailSemuaGear = true, SisaTas = 2, AutoPasang = false, LindungiEcl = 50, LindungiPlus = 3, LindungiModeLain = true,   -- auto jual OFF: nyalakan sendiri bila perlu
  SkipUlti = "ultra",   -- tekan tombol SKIP resmi di sinematik ULTRA: off | ultra
  AutoSkip = true, JedaAct = 3, JedaSkip = 1.5, SkipCepat = false, EclJedaKalah = 6, AutoPulang = true,   -- lewati cutscene/layar hasil · jeda Eclipse sesudah kalah (jam, 0 = tidak)
  UIJeda = 0, JedaHud = 0, JedaBuild = 0, KandidatSlot = 0, SkalaUI = 1,   -- 0 = otomatis (HP/PC)
  CfgVer = 39,   -- jual gear tak berguna · klaim surat yang berguna saja
  BudgetBeli = 0.5, AutoDuel = false, AutoDraft = true, AutoAct = "next", AutoBakat = true, AutoUpgrade = true, UpgradePotensi = true, BudgetUpgrade = 0.3, AutoSupport = true, MaksSupport = 2,   -- next | retry | off
  -- Eclipse & Godspire
  AutoForm = true,   -- klaim form yang syaratnya terpenuhi & pasang Super/Ultra terkuat
  AutoUmbra = true, AutoLegacy = true, BudgetLegacy = 0.8, AutoAltar = true, AutoAltarGlory = true,
  AutoCrucible = false, CrucibleCoba = 2, AutoAbyss = false, AbyssUlang = false,
  AutoEclipse = false, EclRush = false, EclHatiMin = 3,
  EclLevel = 0, EclKali = 0,   -- EclKali: berapa run Eclipse/Boss Rush lalu Auto Eclipse berhenti sendiri (0 = terus)   -- level Eclipse yang dimainkan: 0 = tertinggi, mis. 70 = Eclipse 70 (maks clear terbaik + 1)
  EclUlang = "", EclUlangKali = 3, EclUlangHati = 2, EclUlangPulang = false,   -- Eclipse: stage yang diulang ("2,5"), berapa kali, heart minimal, pulang sesudah stage terakhir yang dipilih
  UrlSkrip = "https://raw.githubusercontent.com/zxhell27/Po/refs/heads/main/Po_4.2.lua",   -- cadangan bila file lokal tidak ada (pindah server)
  IkutTeleport = true,
  ModeBattle = "analis", -- "brutal": damage maksimum, inti dulu, tanpa basa-basi · "analis": baca katalog makhluk (pola, elemen, kelemahan)
  Simulasi = false,  -- (eksperimen, tidak akurat di klien) simulasi mesin game (Rules.heroAct/enemyAct)
  Lead = { prompt = 0.016, hold = 0, bhold = 0.016, swing = 0.016, ring = 0.012, impact = 0.012 },
  KRing = 0.955, KImpact = 0.066,
  TrialK = 0.46, TrialAman = 7,   -- radius bahaya peluru trial = TrialK * setengah ukuran sprite (dikalibrasi)
}
local BAWAAN = HttpService:JSONDecode(HttpService:JSONEncode(cfg))   -- salinan bawaan untuk tombol reset
pcall(function()
  if fs.ada(FILE) then
    local t = HttpService:JSONDecode(fs.baca(FILE))
    -- migrasi: sebelum v3.9 auto jual menyala sendiri -> matikan, pengguna menyalakan sendiri bila perlu
    if (tonumber(t.CfgVer) or 0) < 39 then t.AutoJual = false; t.CfgVer = 39 end
    for k, v in pairs(t) do
      if k == "Lead" and type(v) == "table" then
        for j, x in pairs(v) do if type(x) == "number" and cfg.Lead[j] then cfg.Lead[j] = x end end
      elseif cfg[k] ~= nil and type(v) == type(cfg[k]) then cfg[k] = v end
    end
  end
end)
local cfgTersimpan = ""
local function simpan()
  pcall(function()
    local j = HttpService:JSONEncode(cfg)
    if j ~= cfgTersimpan then cfgTersimpan = j; fs.tulis(FILE, j) end   -- tulis hanya bila berubah
  end)
end
-- nilai pengaturan: 0 / kosong = otomatis (nilai HP atau PC)
local function nilaiAuto(v, hp, pc)
  v = tonumber(v)
  if v and v > 0 then return v end
  return HP and hp or pc
end
local function log(s)
  if cfg.Log then fs.tambah("AutoKK/pixelodyssey_log.txt", string.format("[%.3f] %s\n", os.clock(), s)) end
end

local stat = { tekan = 0, perfect = 0, good = 0, off = 0, terakhir = "-", ms = nil, jenis = "-",
  mode = "-", dodgeKena = 0, dodgeSesi = 0, trialSesi = 0, trialKena = 0, mash = 0, sigil = 0, lonceng = 0 }
local conns = {}
local function hubung(sig, f) local c = sig:Connect(f) table.insert(conns, c) return c end
local LEAD_MIN, LEAD_MAX = -0.08, 0.12
local hidup = true

--------------------------------------------------------------------- input dasar
local function kodeTombol()
  local k = Settings and Settings.get and select(2, pcall(Settings.get, "key"))
  local ok, kc = pcall(function() return Enum.KeyCode[k] end)
  return (ok and kc) or Enum.KeyCode.Space
end
local VK = { Space = 0x20, E = 0x45, F = 0x46, Q = 0x51, Z = 0x5A, X = 0x58, C = 0x43, Return = 0x0D,
  W = 0x57, A = 0x41, S = 0x53, D = 0x44, Up = 0x26, Down = 0x28, Left = 0x25, Right = 0x27 }

-- kirim tombol naik/turun; VIM dulu (jalan walau jendela tidak fokus), keypress sebagai cadangan
local function kunci(kc, turun)
  if VIM and pcall(function() VIM:SendKeyEvent(turun, kc, false, game) end) then return true end
  local vk = VK[kc.Name]
  if vk and keypress and keyrelease then return pcall(turun and keypress or keyrelease, vk) end
  return false
end
local function ketuk(kc, lama)
  kunci(kc, true)
  task.delay(lama or 0.03, function() kunci(kc, false) end)
end

local function titikAman()
  -- titik sentuh/klik yang tidak menimpa tombol: tengah atas layar (panggung)
  local vp = workspace.CurrentCamera.ViewportSize
  return Vector2.new(vp.X * 0.5, vp.Y * 0.32)
end

-- cara tekan untuk prompt: key / touch / mouse, dipilih otomatis lewat PO2_Presses
local CARA = {}
function CARA.key(turun) if not kunci(kodeTombol(), turun) then error("tanpa input keyboard") end end
function CARA.touch(turun)
  local p = titikAman()
  VIM:SendTouchEvent(7, turun and 0 or 2, p.X, p.Y)
end
function CARA.mouse(turun)
  local p = titikAman()
  VIM:SendMouseButtonEvent(p.X, p.Y, 0, turun, game, 0)
end
local URUTAN = HP and { "key", "touch", "mouse" } or { "key", "mouse", "touch" }
local input = { idx = 1, gagal = 0 }
local function caraSekarang() return URUTAN[input.idx] end
local function gantiCara(alasan)
  input.idx = input.idx % #URUTAN + 1; input.gagal = 0
  log("input tekan ganti ke " .. caraSekarang() .. " (" .. alasan .. ")")
end
local function tombol(turun)
  local ok, e = pcall(CARA[caraSekarang()], turun)
  if not ok then gantiCara("error: " .. tostring(e)); pcall(CARA[caraSekarang()], turun) end
end

local tunggu = nil        -- tekanan skrip yang menunggu PO2_PressMs { jenis, t }
local terakhirTekan = 0
-- tekan sekali (prompt). verifikasi: PO2_Presses harus naik
local function tekan(jenis, tanpaJeda)
  local now = os.clock()
  if not tanpaJeda and now - terakhirTekan < 0.095 then return false end
  terakhirTekan = now
  local sebelum = lp:GetAttribute("PO2_Presses") or 0
  tombol(true)
  task.delay(0.03, function() tombol(false) end)
  if jenis == "prompt" or jenis == "ring" or jenis == "impact" then
    task.delay(0.25, function()
      if (lp:GetAttribute("PO2_Presses") or 0) > sebelum then input.gagal = 0
      else input.gagal += 1; if input.gagal >= 2 then gantiCara("tekanan tidak terbaca game") end end
    end)
    tunggu = { jenis = jenis, t = now }
  end
  stat.tekan += 1; stat.jenis = jenis
  return true
end

--------------------------------------------------------------------- penjadwal presisi
local antre = {}
local function jadwal(t, f, tag) table.insert(antre, { t = t, f = f, tag = tag }) end
local function batal(tag) for i = #antre, 1, -1 do if antre[i].tag == tag then table.remove(antre, i) end end end
local function adaJadwal(tag) for _, e in ipairs(antre) do if e.tag == tag then return true end end return false end
local dtFrame = 1 / 60
hubung(RunService.RenderStepped, function(dt)
  dtFrame = dt
  local now = os.clock()
  for i = #antre, 1, -1 do
    local e = antre[i]
    if e.t <= now + dt * 0.5 then
      table.remove(antre, i)
      local ok, err = pcall(e.f)
      if not ok then log("jadwal error " .. tostring(err)) end
    end
  end
end)

--------------------------------------------------------------------- 1. prompt tekan (PO2_Beats)
local prompt = { sampai = 0, jamBeda = false, kunciBeat = {} }
local function parseAngka(s)
  local t = {}
  for x in string.gmatch(s, "[^,]+") do local n = tonumber(x) if n then table.insert(t, n) end end
  return t
end
hubung(lp:GetAttributeChangedSignal("PO2_Beats"), function()
  local s = lp:GetAttribute("PO2_Beats")
  if type(s) ~= "string" or s == "" then return end
  local beats = parseAngka(s)
  if #beats == 0 then return end
  local now = os.clock()
  -- jam game & executor harus sama; kalau tidak, pakai cadangan pembaca layar
  if math.abs(beats[1] - now) > 20 then
    prompt.jamBeda = true
    log("PO2_Beats tidak sejalan dengan os.clock (selisih " .. math.floor(beats[1] - now) .. " s) -> pakai pembaca layar")
    return
  end
  prompt.jamBeda = false
  batal("prompt")
  prompt.sampai = beats[#beats] + 0.35
  stat.mode = "prompt x" .. #beats
  if not cfg.Aktif then return end
  for _, b in ipairs(beats) do
    if b > now - 0.04 then
      prompt.kunciBeat[math.floor(b * 1000 + 0.5)] = true
      jadwal(b - cfg.Lead.prompt, function() if cfg.Aktif then tekan("prompt") end end, "prompt")
    end
  end
  log(string.format("prompt %d ketukan, pertama %.3f s lagi", #beats, beats[1] - now))
end)

--------------------------------------------------------------------- 2. hold pemain (PO2_Hold)
local hold = { terakhir = 0 }
hubung(lp:GetAttributeChangedSignal("PO2_Hold"), function()
  local L = lp:GetAttribute("PO2_Hold")
  hold.terakhir = os.clock()
  if type(L) ~= "number" or L <= 0 or not cfg.Aktif then return end
  stat.mode = string.format("hold %.2fs", L)
  batal("hold")
  jadwal(os.clock() + 0.05, function()
    tombol(true)
    local t0 = os.clock()
    tunggu = { jenis = "hold", t = t0 + L }
    jadwal(t0 + L - cfg.Lead.hold, function() tombol(false) end, "hold")
  end, "hold")
  log("hold " .. L)
end)

--------------------------------------------------------------------- 3. sigil (PO2_Sigil)
local ARAH_KEY = { [1] = Enum.KeyCode.W, [2] = Enum.KeyCode.D, [3] = Enum.KeyCode.S, [4] = Enum.KeyCode.A }
hubung(lp:GetAttributeChangedSignal("PO2_Sigil"), function()
  local s = lp:GetAttribute("PO2_Sigil")
  if type(s) ~= "string" or s == "" or not cfg.Aktif then return end
  local seq = parseAngka(s)
  stat.mode = "sigil x" .. #seq
  batal("sigil")
  local t = os.clock() + 0.32
  for i, d in ipairs(seq) do
    local kc = ARAH_KEY[d]
    if kc then jadwal(t + (i - 1) * 0.075, function() ketuk(kc, 0.03) end, "sigil") end
  end
  stat.sigil += 1
  log("sigil " .. s)
end)

--------------------------------------------------------------------- kalibrasi dari PO2_PressMs
hubung(lp:GetAttributeChangedSignal("PO2_PressMs"), function()
  local ms = lp:GetAttribute("PO2_PressMs")
  if type(ms) ~= "number" then return end
  local milik = tunggu and math.abs(os.clock() - tunggu.t) < 0.3
  local jenis = milik and tunggu.jenis or nil
  tunggu = nil
  if not milik then return end
  stat.ms = ms
  local a = math.abs(ms)
  if a <= 70 then stat.perfect += 1; stat.terakhir = "PERFECT"
  elseif a <= 160 then stat.good += 1; stat.terakhir = "good"
  else stat.off += 1; stat.terakhir = "off" end
  if cfg.Kalibrasi and a < 250 and jenis and cfg.Lead[jenis] then
    -- ms > 0 = terlambat -> lead bertambah
    cfg.Lead[jenis] = math.clamp(cfg.Lead[jenis] + (ms / 1000) * 0.5, LEAD_MIN, LEAD_MAX)
  end
  log(string.format("%s %+dms -> %s, lead %.3f", tostring(jenis), ms, stat.terakhir, jenis and cfg.Lead[jenis] or 0))
end)

--------------------------------------------------------------------- 4. HUD: boss hold, swing, cadangan
local hud, terlihat, hudInfo
do
hud = function()
  local w = pg:FindFirstChild("PO2World")
  local st = w and w:FindFirstChild("Stage")
  return st and st:FindFirstChild("Hud")
end
terlihat = function(o)
  while o and o:IsA("GuiObject") do
    if not o.Visible then return false end
    o = o.Parent
  end
  return not (o and o:IsA("LayerCollector") and not o.Enabled)
end

hudInfo = { bhold = false, swing = false, mash = false, beats = {}, panah = nil, t = 0 }
local sudahBeat = {}      -- beat (ms) yang sudah dijadwalkan oleh jalur HUD
local SWING_ROT = { [0] = "right", [180] = "left", [-180] = "left", [-90] = "up", [270] = "up" }
local SWING_KEY = { right = Enum.KeyCode.D, left = Enum.KeyCode.A, up = Enum.KeyCode.W }

local function arahPanah()
  local a = hudInfo.panah
  if not (a and a.Parent) then return nil end
  local r = math.floor(a.Rotation + 0.5) % 360
  if r > 180 then r -= 360 end
  if math.abs(r) < 20 then return "right" end
  if math.abs(math.abs(r) - 180) < 20 then return "left" end
  if math.abs(r + 90) < 20 then return "up" end
  return nil
end

local mashRef, mashCari = nil, -99
pcall(function()
  pg.DescendantAdded:Connect(function(d)
    if d.Name == "MashPlate" or d.Name == "MashCells" then mashRef = d end
  end)
end)
local function pindaiHud()
  local h = hud()
  if h and not terlihat(h) then h = nil end   -- HUD tersembunyi (di luar battle): tidak perlu dipindai
  local info = { bhold = false, swing = false, mash = false, beats = {}, panah = nil }
  if h then
    for _, d in ipairs(h:GetDescendants()) do
      if d:IsA("TextLabel") then
        local tx = d.Text
        if tx ~= "" and terlihat(d) then
          if tx == "HOLD" or tx == "HOLDING..." then info.bhold = true
          elseif tx:find("ARROW'S WAY") then info.swing = true
          elseif tx:find("^BREAK FREE") and not tx:find("!") then info.mash = true
          elseif tx:find("^MASH ") then info.mash = true end
        end
      elseif d.Name == "BeatRing" then
        local b = d:GetAttribute("Beat")
        if type(b) == "number" then info.beats[math.floor(b * 1000 + 0.5)] = b end
      elseif d:IsA("ImageLabel") and d.ImageRectSize == Vector2.new(16, 16) and d.ImageRectOffset == Vector2.zero
        and d.Size.X.Offset > 0 and d.AnchorPoint == Vector2.new(0.5, 0.5) then
        local r = math.floor(d.Rotation + 0.5)
        if r == 0 or r == 180 or r == -90 then info.panah = info.panah or d end
      end
    end
  end
  -- MashUI (layar penuh) di mana pun di PlayerGui
  local plate = mashRef
  if not (plate and plate.Parent) then
    local now = os.clock()
    if now - mashCari > (HP and 4 or 2) then   -- DescendantAdded sudah menangkap MashPlate; ini hanya cadangan
      mashCari = now
      plate = pg:FindFirstChild("MashPlate", true) or pg:FindFirstChild("MashCells", true)
      mashRef = plate
    end
  end
  if plate and plate.Parent and terlihat(plate) then info.mash = true end
  return info
end

local mashLoop = false
local function mulaiMash()
  if mashLoop then return end
  mashLoop = true
  stat.mash += 1
  task.spawn(function()
    local akhir = os.clock()
    while hidup and cfg.Aktif and cfg.Mash do
      local now = os.clock()
      if hudInfo.mash then akhir = now + 0.25 end
      if now > akhir then break end
      if now >= prompt.sampai then tekan("mash", true) end
      task.wait(0.045)
    end
    mashLoop = false
  end)
end

local jedaPindai = 0
hubung(RunService.RenderStepped, function(dt)
  if not cfg.Aktif then return end
  jedaPindai += dt
  if jedaPindai < nilaiAuto(cfg.JedaHud, 0.1, 0.05) then return end
  jedaPindai = 0
  local ok, info = pcall(pindaiHud)
  if not ok then return end
  hudInfo = info
  local now = os.clock()
  if info.mash and cfg.Mash then stat.mode = "mash"; mulaiMash() end
  if prompt.jamBeda then return end
  for k, b in pairs(info.beats) do
    if not sudahBeat[k] and not prompt.kunciBeat[k] and b > now + 0.02 then
      if info.bhold and cfg.Aktif then
        sudahBeat[k] = true
        stat.mode = "boss hold"
        -- boleh ditekan bila ketukan <= 1.1 s lagi; lepas tepat di ketukan
        jadwal(math.max(now + 0.02, b - 0.55), function() tombol(true) end, "bhold")
        jadwal(b - cfg.Lead.bhold, function() tombol(false); tunggu = { jenis = "bhold", t = os.clock() } end, "bhold")
      elseif info.swing then
        sudahBeat[k] = true
        stat.mode = "swing"
        jadwal(b - cfg.Lead.swing, function()
          local arah = arahPanah() or "up"
          ketuk(SWING_KEY[arah], 0.03)
          log("swing " .. arah)
        end, "swing")
      elseif now > prompt.sampai and b - now < 1.5 then
        -- prompt tanpa PO2_Beats (cadangan): ketukan dari atribut BeatRing
        task.delay(0.12, function()
          if prompt.kunciBeat[k] or sudahBeat[k] or os.clock() < prompt.sampai then return end
          sudahBeat[k] = true
          jadwal(b - cfg.Lead.prompt, function() tekan("prompt") end, "ringattr")
        end)
      end
    end
  end
end)

end   -- akhir blok
--------------------------------------------------------------------- 5. cadangan pembaca layar (ring/impact)
do
local lacak = setmetatable({}, { __mode = "k" })
local function ukur(obj, x, now)
  local s = lacak[obj]
  if not s then s = { x = x, t = now, v = 0, sudah = false }; lacak[obj] = s; return s, false end
  local dt = now - s.t
  if dt > 0 then
    local vb = (s.x - x) / dt
    s.v = (s.v == 0) and vb or (s.v * 0.4 + vb * 0.6)
    if vb < -40 then s.v = vb end
  end
  s.x, s.t = x, now
  return s, true
end
local function cekPrediksi(s, sisa, jenis, dt)
  if s.sudah then if sisa > 25 or s.v < -40 then s.sudah = false end return end
  if s.v < 20 then return end
  local waktuSisa = sisa / s.v
  if waktuSisa <= (cfg.Lead[jenis] or 0.012) + dt * 0.5 and waktuSisa > -0.12 then
    if tekan(jenis) then s.sudah = true end
  end
end
hubung(RunService.RenderStepped, function(dt)
  if not (cfg.Aktif and cfg.Layar) then return end
  local now = os.clock()
  -- hanya bila tidak ada jadwal pasti dari game
  if (now < prompt.sampai and not prompt.jamBeda) or hudInfo.bhold or hudInfo.swing or hudInfo.mash then return end
  if next(hudInfo.beats) and not prompt.jamBeda then return end
  local h = hud()
  if not h or not terlihat(h) then return end
  for _, q in ipairs(h:GetChildren()) do
    if q:IsA("GuiObject") and q.Visible and q.Name:sub(1, 4) == "QTE_" then
      if q.Name == "QTE_ring" then
        local target = q:FindFirstChild("Target")
        local tS = target and target.AbsoluteSize.X or 0
        if tS > 0 then
          for _, r in ipairs(q:GetChildren()) do
            if r.Name == "BeatRing" and r:IsA("GuiObject") and r.Visible then
              local x = r.AbsoluteSize.X
              local s, ada = ukur(r, x, now)
              if ada then cekPrediksi(s, x - tS * cfg.KRing, "ring", dt) end
            end
          end
        end
      elseif q.Name == "QTE_impact" then
        local tr = q:FindFirstChild("Track")
        local ham = tr and tr:FindFirstChild("CA_qv_hammer")
        local anv = tr and tr:FindFirstChild("CA_qv_anvil")
        if ham and anv and ham.Visible then
          local bawah = ham.AbsolutePosition.Y + ham.AbsoluteSize.Y
          local sasaran = anv.AbsolutePosition.Y + ham.AbsoluteSize.Y * cfg.KImpact
          local s, ada = ukur(ham, sasaran - bawah, now)
          if ada then cekPrediksi(s, sasaran - bawah, "impact", dt) end
        end
      end
    end
  end
end)

end   -- akhir blok
--------------------------------------------------------------------- 6. gerak jiwa (drag instan / tombol)
-- Drag relatif: jiwa = jiwaAwal + (jari - jariAwal)/skala, tanpa batas kecepatan -> jiwa bisa
-- langsung dipindah ke titik aman. Tombol (WASD) dibatasi 0.95 kotak/detik (cadangan).
local KEYS = { W = Enum.KeyCode.W, A = Enum.KeyCode.A, S = Enum.KeyCode.S, D = Enum.KeyCode.D }
local gerak = {
  urutan = HP and { "key", "touch", "mouse" } or { "key", "touch", "mouse" },
  idx = 1, tahan = {}, drag = nil, uji = nil,
}
local function caraGerak() return gerak.urutan[gerak.idx] end
local function lepasDrag()
  local d = gerak.drag
  if not d then return end
  gerak.drag = nil
  pcall(function()
    if d.cara == "touch" then VIM:SendTouchEvent(8, 2, d.x, d.y)
    else VIM:SendMouseButtonEvent(d.x, d.y, 0, false, game, 0) end
  end)
end
local function lepasTombol()
  for nama, kc in pairs(KEYS) do if gerak.tahan[nama] then kunci(kc, false) end end
  table.clear(gerak.tahan)
end
local function lepasSemua() lepasTombol(); lepasDrag() end
local function gantiGerak(alasan)
  lepasSemua()
  gerak.idx = gerak.idx % #gerak.urutan + 1
  gerak.uji = nil
  log("input gerak ganti ke " .. caraGerak() .. " (" .. alasan .. ")")
end
local function setTombol(mau)
  lepasDrag()
  for nama, kc in pairs(KEYS) do
    local m = mau[nama] == true
    if m ~= (gerak.tahan[nama] == true) then kunci(kc, m); gerak.tahan[nama] = m or nil end
  end
end
-- pindahkan jiwa ke posisi layar `target` (px absolut); `jiwa` = posisi layar jiwa sekarang
local function dragKe(jiwa, target, paksaCara)
  local cara = paksaCara or caraGerak()
  local inset = GuiService:GetGuiInset()
  local vp = workspace.CurrentCamera.ViewportSize
  local d = gerak.drag
  if not d or d.cara ~= cara then
    lepasTombol(); lepasDrag()
    d = { cara = cara, x = jiwa.X + inset.X, y = jiwa.Y + inset.Y, jx = jiwa.X, jy = jiwa.Y }
    if cara == "touch" then VIM:SendTouchEvent(8, 0, d.x, d.y)
    else VIM:SendMouseMoveEvent(d.x, d.y, game); VIM:SendMouseButtonEvent(d.x, d.y, 0, true, game, 0) end
    gerak.drag = d
    return
  end
  -- sinkron ulang: bila jiwa tidak berada di target sebelumnya (mis. tertahan dinding kotak),
  -- pemetaan jari->jiwa sudah meleset; lepas & mulai drag baru dari posisi jiwa sekarang
  if d.tLama then
    local err = (jiwa - d.tLama).Magnitude
    local diam = d.jLama and (jiwa - d.jLama).Magnitude < 2
    if err > 9 and diam then d.salah = (d.salah or 0) + 1 else d.salah = 0 end
    if d.salah >= 3 then lepasDrag(); return end
  end
  d.tLama, d.jLama = target, jiwa
  -- jari = jariAwal + (target - jiwaAwal)
  local nx = d.x + (target.X - d.jx)
  local ny = d.y + (target.Y - d.jy)
  if nx < 2 or ny < 2 or nx > vp.X - 2 or ny > vp.Y - 2 then
    lepasDrag()   -- jari keluar layar: mulai drag baru dari posisi jiwa
    return
  end
  if math.abs(nx - (d.lx or -1)) < 0.5 and math.abs(ny - (d.ly or -1)) < 0.5 then return end
  d.lx, d.ly = nx, ny
  if cara == "touch" then VIM:SendTouchEvent(8, 1, nx, ny)
  else VIM:SendMouseMoveEvent(nx, ny, game) end
end
-- verifikasi: jiwa harus mengikuti; kalau tidak, ganti cara gerak
local function cekGerak(now, jiwaPx, ingin)
  local u = gerak.uji
  if not ingin then gerak.uji = nil return end
  if not u then gerak.uji = { t = now, p = jiwaPx } return end
  if now - u.t > 0.4 then
    if (jiwaPx - u.p).Magnitude < 2 then gantiGerak("jiwa tidak bergerak") end
    gerak.uji = nil
  end
end

--------------------------------------------------------------------- 7. perencana titik aman
local nilaiTitik, cariAman, kecepatan
do
-- obj: { x, y, vx, vy, r (radius bahaya), rect = {cx,cy,hx,hy,cos,sin} opsional }
local function jarakObj(px, py, o, tau)
  local cx, cy = o.x + o.vx * tau, o.y + o.vy * tau
  if o.hx then
    -- persegi panjang berputar
    local dx, dy = px - cx, py - cy
    local lx = math.abs(dx * o.c + dy * o.s) - o.hx
    local ly = math.abs(-dx * o.s + dy * o.c) - o.hy
    local ox, oy = math.max(lx, 0), math.max(ly, 0)
    local luar = math.sqrt(ox * ox + oy * oy)
    return (lx > 0 or ly > 0) and luar - o.r or math.max(lx, ly) - o.r
  end
  local dx, dy = px - cx, py - cy
  return math.sqrt(dx * dx + dy * dy) - o.r
end
local TAUS = { 0, 0.035, 0.07, 0.12 }
local PRED = { taus = TAUS, bobot = 0.033 }        -- dodge (satuan kotak 0..1)
nilaiTitik = function(px, py, objs, pr)
  pr = pr or PRED
  local m = math.huge
  local batas = pr.putus
  for _, o in ipairs(objs) do
    -- lewati objek yang terlalu jauh untuk mencapai titik ini dalam horizon
    local jauh = o.jang and (math.abs(px - o.x) > o.jang or math.abs(py - o.y) > o.jang)
    if not jauh then
      for _, tau in ipairs(pr.taus) do
        local d = jarakObj(px, py, o, tau) + tau * pr.bobot * 3.6   -- bahaya dekat lebih berat
        if d < m then m = d end
      end
      if batas and m < batas then return m end
    end
  end
  return m
end
-- cari titik aman dalam kotak [x0,x1]x[y0,y1]; kembalikan titik & nilainya
cariAman = function(sx, sy, objs, x0, x1, y0, y1, N, aman, tengahX, tengahY, skalaJarak, pr)
  local cur = nilaiTitik(sx, sy, objs, pr)
  if cur >= aman then return sx, sy, cur end      -- diam bila sudah aman (penting untuk "STILL")
  local bx, by, bs = sx, sy, cur - 1e-3
  for i = 0, N do
    local px = x0 + (x1 - x0) * i / N
    for j = 0, N do
      local py = y0 + (y1 - y0) * j / N
      local v = nilaiTitik(px, py, objs, pr)
      local cap = math.min(v, aman * 1.6)
      -- sedikit pilih yang dekat posisi sekarang & dekat tengah
      local skor = cap - 0.02 * skalaJarak * (math.abs(px - sx) + math.abs(py - sy))
        - 0.01 * skalaJarak * (math.abs(px - tengahX) + math.abs(py - tengahY))
      if skor > bs then bs, bx, by = skor, px, py end
    end
  end
  return bx, by, nilaiTitik(bx, by, objs, pr)
end

-- pelacak kecepatan objek layar
local jejak = setmetatable({}, { __mode = "k" })
kecepatan = function(o, x, y, now, batasLoncat)
  local p = jejak[o]
  local vx, vy = 0, 0
  if p and now > p.t then
    local dt = now - p.t
    local ddx, ddy = x - p.x, y - p.y
    if dt < 0.15 and ddx * ddx + ddy * ddy < batasLoncat * batasLoncat then
      vx = p.vx * 0.45 + (ddx / dt) * 0.55
      vy = p.vy * 0.45 + (ddy / dt) * 0.55
    end
  end
  jejak[o] = { x = x, y = y, vx = vx, vy = vy, t = now }
  return vx, vy
end

end   -- akhir blok
--------------------------------------------------------------------- 8. PO2Dodge
-- Model QTEDodge.run (koordinat kotak 0..1): jiwa r=0.032, kena < 0.032+0.8r, "good" bila < 0.032+r+0.05.
-- r proyektil 0.024..0.034 -> perfect bila jarak > 0.032+0.034+0.05.
local dodge = { aktif = false, kenaFlag = false }
local ARAH = {
  { 0, 0, {} }, { 0, -1, { W = true } }, { 0, 1, { S = true } }, { -1, 0, { A = true } }, { 1, 0, { D = true } },
  { -0.7071, -0.7071, { W = true, A = true } }, { 0.7071, -0.7071, { W = true, D = true } },
  { -0.7071, 0.7071, { S = true, A = true } }, { 0.7071, 0.7071, { S = true, D = true } },
}
local function langkahDodge(box, now, dt)
  local soul = box:FindFirstChild("Soul")
  if not soul then return end
  local W = box.Size.X.Offset
  if W < 10 then W = box.AbsoluteSize.X end
  if W < 10 then return end
  local function pos(o) return o.Position.X.Offset / W, o.Position.Y.Offset / W end
  local sx, sy = pos(soul)
  local kenaSekarang = soul.ImageRectOffset.X == 32
  if kenaSekarang and not dodge.kenaFlag then stat.dodgeKena += 1; log("dodge: KENA") end
  dodge.kenaFlag = kenaSekarang
  local objs = {}
  for _, o in ipairs(box:GetChildren()) do
    if o ~= soul and o:IsA("ImageLabel") and o.Visible and o.ImageTransparency < 0.95 then
      local x, y = pos(o)
      local vx, vy = kecepatan(o, x, y, now, 0.2)
      table.insert(objs, { x = x, y = y, vx = vx, vy = vy, r = 0.034 + 0.032 })
    end
  end
  local rS = 0.032
  local AMAN = 0.062   -- margin di atas batas "good" (0.05) -> perfect
  local cara = caraGerak()
  if cara ~= "key" then
    local tx, ty = cariAman(sx, sy, objs, rS, 1 - rS, rS, 1 - rS, 16, AMAN, 0.5, 0.6, 1)
    local bp = box.AbsolutePosition
    local skala = box.AbsoluteSize.X
    local jiwaPx = Vector2.new(bp.X + sx * skala, bp.Y + sy * skala)
    local targetPx = Vector2.new(bp.X + tx * skala, bp.Y + ty * skala)
    dragKe(jiwaPx, targetPx)
    cekGerak(now, jiwaPx, (targetPx - jiwaPx).Magnitude > 6)
    return
  end
  -- mode tombol: rencana arah dengan kecepatan 0.95/s
  local best, bestSkor = 1, -math.huge
  for i, a in ipairs(ARAH) do
    local skor = math.huge
    for k = 1, 9 do
      local t = 0.3 * k / 9
      local px = math.clamp(sx + a[1] * 0.95 * t, rS, 1 - rS)
      local py = math.clamp(sy + a[2] * 0.95 * t, rS, 1 - rS)
      for _, b in ipairs(objs) do
        local d = math.sqrt((px - b.x - b.vx * t) ^ 2 + (py - b.y - b.vy * t) ^ 2) - (b.r + 0.05)
        local w = d * (1 + (9 - k) * 0.08)
        if w < skor then skor = w end
      end
    end
    if skor == math.huge then skor = 1 end
    skor = math.min(skor, 0.25)
    local ex = math.clamp(sx + a[1] * 0.14, rS, 1 - rS)
    local ey = math.clamp(sy + a[2] * 0.14, rS, 1 - rS)
    skor = skor - 0.08 * math.sqrt((ex - 0.5) ^ 2 + (ey - 0.6) ^ 2)
    if i == (dodge.arahLama or 1) then skor = skor + 0.004 end
    if skor > bestSkor then bestSkor, best = skor, i end
  end
  dodge.arahLama = best
  setTombol(ARAH[best][3])
  local bp, skala = box.AbsolutePosition, box.AbsoluteSize.X
  cekGerak(now, Vector2.new(bp.X + sx * skala, bp.Y + sy * skala), best ~= 1
    and sx > rS + 0.01 and sx < 1 - rS - 0.01 and sy > rS + 0.01 and sy < 1 - rS - 0.01)
end

--------------------------------------------------------------------- 9. PO2Trial
local trial
do
-- Peluru = ImageLabel di Box; jiwa = "Ember". Kena: jarak < rJiwa + 0.85 r; 0 kena = perfect.
-- STILL: peluru melukai bila bergerak; MOVE: melukai bila diam. Lonceng: Space / ketuk dua kali.
trial = { aktif = false, diam = false, gerakFase = false, gravitasi = false, loncengT = 0, lompatT = 0, jitter = 1,
  cara = "touch", gagal = 0, cek = nil, id = nil, t0 = 0, sentuhGagal = 0 }
local TrialData = PO2 and PO2:FindFirstChild("TrialData") and req(PO2.TrialData)
-- jendela waktu gravitasi dari data trial (detik sejak jurus mulai); nil = tidak diketahui
local function jendelaGravitasi(id)
  local T = TrialData and TrialData.T and id and TrialData.T[id]
  if type(T) ~= "table" or type(T.moves) ~= "table" then return nil end
  local w = {}
  for _, mv in ipairs(T.moves) do
    if mv.m == "gravity" then table.insert(w, { (mv.t or 0), (mv.t or 0) + (mv.d or 0) }) end
  end
  return w
end
local function teksTrial(g)
  local still, move, siap = false, false, false
  for _, d in ipairs(g:GetDescendants()) do
    if d:IsA("TextLabel") and d.Visible and d.TextTransparency < 0.9 then
      local tx = d.Text
      if tx == "STILL" then still = true
      elseif tx == "MOVE" then move = true
      elseif tx == "SPACE" or tx == "DOUBLE-TAP" then siap = terlihat(d) end
    end
  end
  return still, move, siap
end
local function bunyikanLonceng()
  local now = os.clock()
  if now - trial.loncengT < 0.8 then return end
  trial.loncengT = now
  stat.lonceng += 1
  if VIM and kunci(Enum.KeyCode.Space, true) then
    task.delay(0.04, function() kunci(Enum.KeyCode.Space, false) end)
  elseif VIM then
    local p = titikAman()
    pcall(function()
      VIM:SendTouchEvent(9, 0, p.X, p.Y); VIM:SendTouchEvent(9, 2, p.X, p.Y)
      task.wait(0.08)
      VIM:SendTouchEvent(9, 0, p.X, p.Y); VIM:SendTouchEvent(9, 2, p.X, p.Y)
    end)
  end
  log("trial: lonceng")
end
local function langkahTrial(g, now, dt)
  local box = g:FindFirstChild("Box")
  local ember = box and box:FindFirstChild("Ember")
  if not ember then return end
  local bp, bs = box.AbsolutePosition, box.AbsoluteSize
  if bs.X < 20 then return end
  local function c(o) return o.AbsolutePosition + o.AbsoluteSize * 0.5 end
  local e = c(ember)
  -- gravitasi: dari data trial bila id diketahui; kalau tidak, deteksi ketat (bukan saat kotak baru dibuka)
  local eyRel = e.Y - bp.Y   -- relatif ke kotak (kotak bisa bergeser/beranimasi)
  local umur = now - trial.t0
  if trial.jendela then
    local lead = (TrialData and TrialData.LEAD) or 0.7
    local g = false
    for _, w in ipairs(trial.jendela) do if umur >= w[1] + lead - 0.25 and umur <= w[2] + lead + 0.3 then g = true end end
    if g ~= trial.gravitasi then trial.gravitasi = g; log("trial: gravitasi " .. (g and "ON" or "OFF") .. " (data)") end
  elseif umur > 1.2 and trial.yLama and eyRel - trial.yLama > 1.5 and (trial.tyLama == nil or trial.tyLama < eyRel - 3) then
    trial.turun = (trial.turun or 0) + 1
    if trial.turun >= 8 and not trial.gravitasi then trial.gravitasi = true; log("trial: mode gravitasi (deteksi)") end
  else
    trial.turun = 0
  end
  trial.yLama = eyRel
  local still, move, siap = teksTrial(g)
  if siap then bunyikanLonceng() end
  local K = cfg.TrialK
  local rJiwa = math.min(ember.AbsoluteSize.X, ember.AbsoluteSize.Y) * 0.16
  local objs = {}
  for _, o in ipairs(box:GetChildren()) do
    if o ~= ember and o:IsA("GuiObject") and o.Visible and o.Name ~= "Pulse" then
      local tr = o:IsA("ImageLabel") and o.ImageTransparency or o.BackgroundTransparency
      if tr < 0.9 and o.AbsoluteSize.X > 1 then
        local p = c(o)
        local w, h = o.AbsoluteSize.X, o.AbsoluteSize.Y
        local vx, vy = kecepatan(o, p.X, p.Y, now, 60)
        local ob = { x = p.X, y = p.Y, vx = vx, vy = vy }
        if math.max(w, h) > 2.2 * math.min(w, h) or math.max(w, h) > bs.X * 0.3 then
          local a = math.rad(o.Rotation)
          ob.hx, ob.hy, ob.c, ob.s = w * 0.5 * 0.92, h * 0.5 * 0.92, math.cos(a), math.sin(a)
          ob.r = rJiwa
        else
          ob.r = rJiwa + K * math.min(w, h) * 0.5
        end
        table.insert(objs, ob)
      end
    end
  end
  local x0, x1 = bp.X + 6, bp.X + bs.X - 6
  local y0, y1 = bp.Y + 7, bp.Y + bs.Y - 9
  local AMAN = cfg.TrialAman or 7
  -- adaptif: kalau perangkat berat (fps turun), kurangi hitungan
  trial.dtRata = (trial.dtRata or dt) * 0.9 + dt * 0.1
  local berat = trial.dtRata > 1 / 35
  local PR = (trial.cara == "key") and { taus = { 0, 0.05, 0.1, 0.16 }, bobot = 6 }
    or (berat and { taus = { 0, 0.08, 0.18, 0.32 }, bobot = 6 })
    or { taus = { 0, 0.05, 0.1, 0.16, 0.24, 0.35 }, bobot = 6 }
  -- jangkauan tiap objek dalam horizon (untuk mempercepat; penting di HP)
  local hor = PR.taus[#PR.taus]
  for _, ob in ipairs(objs) do
    ob.jang = (ob.hx and math.max(ob.hx, ob.hy) or 0) + ob.r + math.sqrt(ob.vx * ob.vx + ob.vy * ob.vy) * hor + AMAN * 2 + 4
  end
  PR.putus = -6
  local tx, ty
  if trial.gravitasi then
    -- hanya sumbu X yang bisa digeser; lompat bila tetap berbahaya
    tx, ty = cariAman(e.X, e.Y, objs, x0, x1, e.Y, e.Y, 24, AMAN, bp.X + bs.X / 2, e.Y, 0.05, PR)
    local v = nilaiTitik(tx, ty, objs, PR)
    if v < 2 and now - trial.lompatT > 0.35 then
      trial.lompatT = now
      ketuk(Enum.KeyCode.W, 0.12)
    end
  else
    tx, ty = cariAman(e.X, e.Y, objs, x0, x1, y0, y1, berat and 11 or (HP and 14 or 18), AMAN, bp.X + bs.X / 2, bp.Y + bs.Y * 0.55, 0.05, PR)
  end
  if still and nilaiTitik(e.X, e.Y, objs, PR) > 0 then tx, ty = e.X, e.Y end
  if move and math.abs(tx - e.X) + math.abs(ty - e.Y) < 2 then
    trial.jitter = -trial.jitter
    tx = math.clamp(e.X + 3 * trial.jitter, x0, x1)
  end
  -- Trial: tombol hanya 104 unit/s, drag sentuh memindah jiwa seketika -> sentuh dulu, cek, cadangan tombol
  local tgt = Vector2.new(tx, ty)
  trial.tyLama = ty - bp.Y
  local c = trial.cek
  if c and now - c.t > 0.15 then
    -- berhasil bila jiwa bergerak searah perintah (target bisa berganti tiap frame)
    local rel = e - bp
    local gerakJ = rel - c.p0
    if trial.gravitasi then gerakJ = Vector2.new(gerakJ.X, 0) end
    local searah = gerakJ.Magnitude > 4 and gerakJ:Dot(c.dir) > 0
    if not searah then
      trial.gagal += 1
      -- ganti cara hanya bila cara ini belum pernah berhasil sama sekali di trial ini
      if trial.gagal >= 12 and (trial.sukses or 0) == 0 and trial.cara ~= "key" then
        lepasSemua()
        if trial.cara == "touch" then trial.sentuhGagal += 1 end
        trial.cara = (trial.cara == "touch") and "mouse" or "key"
        trial.sukses = 0
        trial.gagal = 0
        log("trial: gerak ganti ke " .. trial.cara)
      end
    else
      trial.gagal = math.max(0, trial.gagal - 1)
      trial.sukses = (trial.sukses or 0) + 1
    end
    trial.cek = nil
  end
  if trial.cara == "key" then
    local dx, dy = tx - e.X, ty - e.Y
    setTombol({ A = dx < -3 or nil, D = dx > 3 or nil, W = (not trial.gravitasi and dy < -3) or nil, S = (not trial.gravitasi and dy > 3) or nil })
  else
    if next(gerak.tahan) then lepasTombol() end
    dragKe(e, tgt, trial.cara)
    local arah = tgt - e
    if trial.gravitasi then arah = Vector2.new(arah.X, 0) end
    if not trial.cek and arah.Magnitude > 12 then trial.cek = { t = now, p0 = e - bp, dir = arah } end
  end
end

hubung(RunService.RenderStepped, function(dt)
  local now = os.clock()
  -- dodge
  local g = pg:FindFirstChild("PO2Dodge")
  local box = g and g:FindFirstChild("Box")
  if cfg.Aktif and cfg.Hindar and box then
    if not dodge.aktif then dodge.aktif = true; stat.dodgeSesi += 1; stat.mode = "dodge"; log("dodge mulai") end
    local ok, e = pcall(langkahDodge, box, now, dt)
    if not ok then log("dodge error: " .. tostring(e)) end
  elseif dodge.aktif then
    dodge.aktif = false; lepasSemua(); log("dodge selesai")
  end
  -- trial
  local tg = pg:FindFirstChild("PO2Trial")
  if cfg.Aktif and cfg.Trial and tg then
    if not trial.aktif then
      trial.aktif = true; trial.gravitasi = false; trial.yLama = nil; trial.cek = nil; trial.gagal = 0
      trial.t0 = os.clock(); trial.turun = 0; trial.sukses = 0
      -- tiap trial mulai lagi dengan geser sentuh (kecuali sentuh terbukti gagal 2x)
      trial.cara = trial.sentuhGagal >= 2 and "mouse" or "touch"
      trial.jendela = jendelaGravitasi(trial.id)
      log("trial mulai id=" .. tostring(trial.id) .. (trial.jendela and (" gravitasi " .. #trial.jendela .. " fase") or ""))
      stat.trialSesi += 1; stat.mode = "trial"; log("trial mulai")
    end
    local ok, e = pcall(langkahTrial, tg, now, dt)
    if not ok then log("trial error: " .. tostring(e)) end
  elseif trial.aktif then
    trial.aktif = false; trial.id = nil; lepasSemua(); log("trial selesai")
  end
end)

end   -- akhir blok
--------------------------------------------------------------------- 10. analisis & strategi
local an = { state = nil, me = nil, actions = nil, teks = "Menunggu pertarungan...", jurus = "", mode = nil,
  ringkas = "", contoh = {}, atur = nil }   -- atur: aturan mode (crucible: par & oath, abyss, eclipse)
local function num(x) return type(x) == "number" and x or nil end
local function pick(t, ...) if type(t) ~= "table" then return nil end for _, k in ipairs({ ... }) do if t[k] ~= nil then return t[k] end end end
local function fmt(n) n = tonumber(n) or 0 if n >= 1e6 then return string.format("%.1fM", n / 1e6) elseif n >= 1e4 then return string.format("%.1fk", n / 1e3) end return tostring(math.floor(n + 0.5)) end
local NAMA_QTE = { mash = "MASH (tekan cepat)", hold = "HOLD (tahan lalu lepas)", breakfree = "BREAK FREE (tekan cepat)",
  swing = "SWING (arah panah)", dodge = "DODGE (hindari peluru)", blind = "BLIND (lingkaran menghilang)",
  double = "DOUBLE (dua lingkaran)", feint = "FEINT (tipuan)" }

local function namaMusuh(e) return tostring(pick(e, "name", "label", "type", "id") or "?") end
local function hpOf(u) return num(pick(u, "hp", "HP", "health")), num(pick(u, "maxHp", "mhp", "maxHP", "max")) end

local function niatTeks(e)
  local it = type(e) == "table" and e.intent
  if type(it) ~= "table" then return "", nil end
  local k = tostring(it.k or it.kind or "")
  local nm = it.name and tostring(it.name) or ""
  local nx = type(it.next) == "table" and it.next or nil
  local tag
  if it.doom or it.hint == "lh_doom" then tag = "doom"
  elseif it.ub or (nx and nx.ub) then tag = "ub"
  elseif k == "windup" then tag = "windup"
  elseif k == "guard" then tag = "guard"
  elseif it.heavy then tag = "heavy" end
  local s = (nm ~= "" and nm or k)
  if it.dmg then s = s .. " " .. fmt(it.dmg) end
  if type(it.beats) == "table" and #it.beats > 1 then s = s .. " x" .. #it.beats end
  if it.qte and NAMA_QTE[it.qte] then s = s .. " [" .. NAMA_QTE[it.qte] .. "]" end
  if nx and nx.name then s = s .. " -> " .. tostring(nx.name) end
  return s, tag
end

local function daftarMusuh(state)
  local out = {}
  local en = type(state) == "table" and state.enemies
  if type(en) ~= "table" then return out end
  for _, e in pairs(en) do
    if type(e) == "table" then
      local hp = hpOf(e)
      if not e.dead and (hp == nil or hp > 0) then table.insert(out, e) end
    end
  end
  return out
end

--------------------------------------------------------------------- 10b. OTAK PERTARUNGAN (analisis + strategi + auto serang/bertahan)
local CmdRemote, otak, rentan, putuskan, kirimRencana, hitungSaran
do
-- Membaca: HP/poise/stagger/recovering/weak/guard musuh, niat (intent) & pola jurus (pnames/step),
-- focus/cooldown/block hero, lalu memilih skill + target terbaik dan (bila Auto Battle ON) mengirimnya
-- persis seperti tombol GO di game: Cmd {t='plan', seq, skill, target, tipSec}.
local Skills = Data and Data.Skills or {}
CmdRemote = PO2 and PO2:FindFirstChild("Remotes") and PO2.Remotes:FindFirstChild("Cmd")
otak = { k = nil, terakhir = nil, rencana = nil, dikirim = {}, log = {} }

local function heroSaya(st)
  if type(st) ~= "table" or type(st.heroes) ~= "table" then return nil end
  if an.me ~= nil and st.heroes[an.me] == nil and st.heroes[tonumber(an.me) or -1] == nil then an.me = nil end
  if an.me == nil then
    -- cari hero milik pemain ini: id = UserId, atau satu-satunya hero
    local n, satu = 0, nil
    for k, h in pairs(st.heroes) do
      n += 1; satu = k
      if type(h) == "table" and (h.id == lp.UserId or h.userId == lp.UserId or h.owner == lp.Name) then an.me = k end
    end
    if an.me == nil and n == 1 then an.me = satu end
  end
  if an.me == nil then return nil end
  return st.heroes[an.me] or st.heroes[tostring(an.me)] or st.heroes[tonumber(an.me) or -1]
end
rentan = function(e)
  return e.recovering or e.weak or e.mark or (num(e.stagger) or 0) > 0 or e.vuln or e.vulnerable or e.exposed
end
-- daftar pola musuh berikutnya dari pnames + step
local function polaBerikut(e, n)
  local p = type(e.pnames) == "table" and e.pnames
  local s = num(e.step)
  if not p or not s or #p == 0 then return {} end
  local out = {}
  for i = 1, n do
    local idx = ((s + i - 2) % #p) + 1
    table.insert(out, tostring(p[idx]))
  end
  return out
end
local function ancaman(e, me)
  local it = type(e.intent) == "table" and e.intent or nil
  if not it then return 0, false, "" end
  local tg = it.target
  local kena = tg == nil or tg == me or tostring(tg) == tostring(me) or (type(tg) == "table")
  local ub = (it.ub and not it.trial) or false
  local doom = it.doom or it.hint == "lh_doom" or false
  local hits = math.max(1, num(it.hits) or (type(it.beats) == "table" and #it.beats) or 1)
  return kena and (num(it.dmg) or 0) or 0, ub and true or false, tostring(it.name or it.k or ""), doom and true or false, hits
end

-- KATALOG MAKHLUK (Bestiary = Data.Enemies + Items.BANE/elemFactor): pola jurus berurutan (step),
-- pola fase 2/3 di bawah phaseAt/phase3At, elemen & kelemahan, DEF, inti/bagian.
otak.ITEMS = PO2 and PO2:FindFirstChild("Items") and req(PO2.Items)
otak.katalog = function(e)
  local ED = Data and Data.Enemies or {}
  local d = ED[e.type]
  if not d then for _, dd in pairs(ED) do if type(dd) == "table" and dd.name == e.name then d = dd break end end end
  if type(d) ~= "table" then return nil end
  local pat = (Rules and Rules.patOf and select(2, pcall(Rules.patOf, e, d))) or d.pattern
  if type(pat) ~= "table" then pat = d.pattern or {} end
  local n = #pat
  local st = math.clamp(num(e.step) or 1, 1, math.max(n, 1))
  local function di(i) return n > 0 and pat[((st - 1 + i) % n) + 1] or nil end
  local I = otak.ITEMS
  local lemah = e.element and I and I.BANE and I.BANE[e.element]
  return { d = d, pat = pat, kini = di(0), nanti = di(1), nanti2 = di(2), elem = e.element, lemah = lemah,
    def = num(e.def), phaseAt = num(d.phaseAt), phase3At = num(d.phase3At), summonAt = num(d.summonAt) }
end
-- damage nyata jurus katalog: base x skala musuh (dipelajari dari niat yang terlihat: intent.dmg / base)
otak.skE = {}
otak.dmgNyata = function(e, mv)
  if type(mv) ~= "table" then return 0 end
  local it = type(e.intent) == "table" and e.intent
  local kt0 = nil
  if it and num(it.dmg) and num(it.dmg) > 0 then
    local d = Data and Data.Enemies and Data.Enemies[e.type]
    local pat = d and ((Rules and Rules.patOf and select(2, pcall(Rules.patOf, e, d))) or d.pattern)
    local cur = type(pat) == "table" and pat[num(e.step) or 1]
    if type(cur) == "table" and num(cur.dmg) and cur.dmg > 0 then otak.skE[tostring(e.name)] = it.dmg / cur.dmg end
  end
  local sk = otak.skE[tostring(e.name)]
  if not sk then return 0 end
  return (num(mv.dmg) or 0) * math.max(1, num(mv.hits) or 1) * sk
end
otak.faktorElemen = function(hero, e)
  local I = otak.ITEMS
  local he = type(hero) == "table" and type(hero.gear) == "table" and hero.gear.element
  if not (I and I.elemFactor and he and e.element) then return 1 end
  local ok, f = pcall(I.elemFactor, he, e.element)
  return ok and num(f) or 1
end

-- perkiraan damage nyata sebuah skill ke musuh e
-- mengikuti Rules.preview: VULN bila rentan / break menghabiskan poise; marked+open; guard x GUARD_STANCE
local function nilaiSkill(id, sk, e, hero, sendirian)
  local base = num(sk.dmg) or 0
  if sendirian and num(sk.soloDmg) then base = num(sk.soloDmg) end
  local sup = hero and type(hero.sockets) == "table" and hero.sockets[id]
  local supD = sup and Data and Data.Supports and Data.Supports[sup]
  base *= (supD and num(supD.mult)) or 1
  local VULN = (Data and num(Data.VULN)) or 1.5
  local GST = (Data and num(Data.GUARD_STANCE)) or 0.6
  local brk = num(sk.brk) or ((e.guard and num(sk.guardBrk)) or 0)
  -- pasif "bloom" (Aion Recurrence): dari ronde 6 tiap skill damage juga Break 1
  if base > 0 and otak.bloom then brk += 1 end
  local poise = num(e.poise) or 0
  local stag0 = num(e.stagger) or 0
  local buka = brk > 0 and stag0 == 0 and poise - brk <= 0       -- break ini membuka musuh
  local mult = 1
  if rentan(e) or buka then mult *= (num(sk.mercy) or VULN) end
  if e.mark and (e.recovering or stag0 > 0 or buka) then mult *= VULN end
  -- unguard (Aion Coil) membuang Guard di ketukan pertama, sebelum damage dihitung
  if e.guard and not sk.pierce and not sk.unguard and not buka then mult *= GST end
  -- faktor damage dipelajari per musuh (resist/cap/segmen) -> prediksi kill akurat
  local k = (otak.kE and otak.kE[tostring(e.name)]) or ((otak.k or 1) * otak.faktorElemen(hero, e))
  local per = math.max(1, base * mult * k)
  local beats = num(sk.beats) or 1
  local est = base > 0 and per * beats or 0
  if supD and num(supD.extraBeats) then est += per * (num(supD.extraEff) or 0.5) * num(supD.extraBeats) end
  if supD and num(supD.perfectMult) then est *= supD.perfectMult end          -- Auto Perfect: selalu aktif
  if supD and num(supD.dmgMult) then est *= supD.dmgMult end
  local bonus = 0
  -- Starfall / Chain Spark: tiap ketukan Perfect juga mengenai musuh lain
  local nLain = math.max(0, (otak.nMusuh or 1) - 1)
  if base > 0 and supD and nLain > 0 then
    if num(supD.starfall) then bonus += est * supD.starfall * nLain * 0.9 end
    if num(supD.splash) then bonus += est * supD.splash * 0.9 end
  end
  if base > 0 and supD and num(supD.starfall) then est *= 1 + supD.starfall end   -- bintang juga jatuh ke target
  -- racun (Aion Recurrence, Venom Edge): menumpuk sampai 5 dosis, damage di akhir ronde berikutnya
  if base > 0 and type(sk.venom) == "table" then
    bonus += (num(sk.venom.dmg) or 0) * (num(sk.venom.rounds) or 1) * ((otak.kE and otak.kE[tostring(e.name)]) or (otak.k or 1)) * 0.85
  end
  if base > 0 and supD and type(supD.venomOnHit) == "table" and not e.venom then
    local v = supD.venomOnHit
    bonus += (num(v.dmg) or num(v[1]) or 8) * (num(v.rounds) or num(v[2]) or 3) * (otak.k or 1) * 0.5
  end
  -- unguard: pukulan berikutnya ke musuh ini tidak lagi dipotong Guard
  if sk.unguard and e.guard and not sk.pierce then bonus += 10 * (otak.k or 1) * (1 - GST) * 1.5 end
  -- DELAY (Aion The Eternal Return): musuh yang belum bertindak kehilangan gilirannya (bos/inti: sekali per pertarungan)
  if sk.delay and not e.acted and not (sk.delayOnce and e.heldOnce) then
    local it0 = type(e.intent) == "table" and e.intent or nil
    if it0 and it0.k ~= "staggered" and it0.k ~= "held" then
      local d, ub, _, doom, hits = ancaman(e, an.me)
      d = (d or 0) * (hits or 1)
      local perfDef = (Data and Data.PERFECT_DEFENSE) or 0.01
      local efek = doom and d or (ub and d * 0.75 or d * (cfg.Aktif and perfDef * 3 or 0.5))
      bonus += efek * 1.2 + 13 * (otak.k or 1)
    end
  end
  if brk > 0 and poise > 0 and stag0 == 0 then
    -- stagger -> giliran depan semua pukulan x1.5 (Punish 13 x1.5)
    bonus = buka and 13 * VULN * k * 0.8 or brk / math.max(poise, 1) * 13 * k * 0.35
    if e.guard then bonus += base * k * 0.3 end
  end
  -- Sky Lance dsb: membatalkan charge (windup) = serangan berat musuh batal
  local it = type(e.intent) == "table" and e.intent or nil
  if sk.interrupt and it and (it.k == "windup" or it.charge) then
    bonus += math.max(13 * k, (num(it.dmg) or 0) * 2)
  elseif buka and it and it.k == "windup" and cfg.ModeBattle ~= "brutal" then
    -- katalog: stagger saat windup -> skipNext, jurus berat sesudahnya DILEWATI
    local kt = otak.katalog(e)
    local berat = kt and kt.nanti and otak.dmgNyata(e, kt.nanti) or 0
    local mh = hero and num(hero.maxHp) or 1
    bonus += 13 * k * (1.5 + 4 * math.min(berat / math.max(mh, 1), 1))
  end
  return est, bonus, (base > 0) and (mult * beats * (base / math.max(num(sk.dmg) or base, 1))) or 1
end

local simulasi
-- SIMULASI 2 LANGKAH memakai mesin pertarungan game sendiri (Rules.heroAct + Rules.enemyAct) pada SALINAN state:
-- tiap skill x target dicoba dengan hasil Perfect, lalu giliran semua musuh disimulasikan (pertahanan Perfect).
-- Nilai = progres membunuh (dinormalisasi HP musuh) + kill + stagger (Punish x1.5 berikutnya) + energy
--         - HP yang hilang (dinormalisasi HP maks, bobot sesuai mode & sisa HP). Tidak ada yang dikirim ke server.
local function klon(t, seen)
  if type(t) ~= "table" then return t end
  seen = seen or {}
  if seen[t] then return seen[t] end
  local o = {}
  seen[t] = o
  for k, v in pairs(t) do o[klon(k, seen)] = klon(v, seen) end
  return o
end
local GRADES = { "perfect", "perfect", "perfect", "perfect", "perfect", "perfect", "perfect", "perfect" }
local function heroDari(s, me) return s.heroes and (s.heroes[me] or s.heroes[tostring(me)] or s.heroes[tonumber(me) or -1]) end
local function hidupE(e) return type(e) == "table" and not e.dead and (num(e.hp) or 1) > 0 end
simulasi = function(st, me, acts, ctx)
  if not (Rules and Rules.heroAct and Rules.enemyAct and type(st) == "table" and type(st.enemies) == "table") then return nil end
  local h0 = heroDari(st, me)
  if type(h0) ~= "table" then return nil end
  local mhp = num(h0.maxHp) or 1
  local hp0 = num(h0.hp) or mhp
  local Etot, adaBos = 0, false
  for _, e in pairs(st.enemies) do
    if hidupE(e) then Etot += num(e.hp) or 0; if e.boss then adaBos = true end end
  end
  if Etot <= 0 then return nil end
  local A = ctx.A or {}
  -- bobot nyawa: makin kecil HP makin hati-hati
  local frac = math.max(hp0 / mhp, 0.05)
  local wH = 0.6 / frac
  if A.jenis == "abyss" then wH *= 2.2 elseif A.jenis == "eclipse" then wH *= 1.6
  elseif A.jenis == "crucible" and A.perluSwift ~= false then wH *= 0.45 end
  if ctx.duel then wH *= 0.35 end
  if A.oath == "unbowed" and A.perluOath ~= false then wH *= 2.5 end
  if A.oath == "untouched" and A.perluOath ~= false then wH *= 2 end
  local hasil = {}
  for _, a in ipairs(acts) do
    local id = type(a) == "table" and a.id or a
    local sk = Skills[id] or {}
    local ok = (type(a) ~= "table" or a.ok ~= false) and (num(sk.cost) or 0) <= (num(h0.focus) or 0)
    -- larangan OATH (kecuali giliran ini bisa jatuh)
    if ok and A.perluOath ~= false then
      if A.oath == "ironwill" and sk.brace and not ctx.lethal then ok = false end
      if A.oath == "noprayers" and (num(sk.heal) or sk.hp) and not ctx.lethal then ok = false end
    end
    if ok then
      local targets = {}
      if sk.target == "enemy" then
        for uid, e in pairs(st.enemies) do
          if hidupE(e) and not (ctx.fokusBos and not e.boss) then table.insert(targets, e.uid or uid) end
        end
      elseif sk.target == "all" then
        for uid, e in pairs(st.enemies) do if hidupE(e) then table.insert(targets, e.uid or uid) break end end
      else
        table.insert(targets, me)
      end
      for _, tg in ipairs(targets) do
        local s2 = klon(st)
        local okA = pcall(Rules.heroAct, s2, me, id, tg, GRADES)
        if okA then
          local dmg, kill, stag, menang, bloodHit, nBrk, fase = 0, 0, 0, true, false, 0, false
          for uid, e in pairs(st.enemies) do
            if hidupE(e) then
              local e2 = s2.enemies[uid] or {}
              local d = math.max(0, (num(e.hp) or 0) - (num(e2.hp) or 0))
              local w = 1
              if ctx.fokusBos then w = e.boss and 1.3 or 0.3 end
              dmg += d * w
              if d >= (num(e.maxHp) or math.huge) * 0.12 then bloodHit = true end
              if not hidupE(e2) then
                if e.boss and e.phase ~= nil then fase = true end   -- bos berfase: server bisa lanjut ke fase berikut
                -- membunuh menghapus ancamannya: nilai = jurusnya + sisa HP yang tak perlu dipukul lagi
                local it = type(e.intent) == "table" and e.intent or {}
                kill += 0.15 + ((num(it.dmg) or 0) * math.max(1, num(it.hits) or 1)) / mhp * wH * 0.5
              else
                menang = false
                if (num(e.stagger) or 0) == 0 and ((num(e2.stagger) or 0) > 0 or e2.recovering) then stag += 1; nBrk += 1 end
              end
            end
          end
          -- giliran musuh berikutnya
          local hp1 = num((heroDari(s2, me) or {}).hp) or hp0
          local hpEnd = hp1
          if not menang then
            for _, e in pairs(s2.enemies) do
              if hidupE(e) then pcall(Rules.enemyAct, s2, e, GRADES) end
            end
            hpEnd = num((heroDari(s2, me) or {}).hp) or hp1
          end
          local h2 = heroDari(s2, me) or {}
          local rugi = math.max(0, hp0 - hpEnd)
          local f = (num(h2.focus) or 0) - (num(h0.focus) or 0)
          local skor = dmg / Etot + kill
          skor += stag * (A.oath == "nomercy" and A.perluOath ~= false and (A.breaks or 0) < 2 and 0.6 or 0.12)
          if A.oath == "bloodletter" and A.perluOath ~= false and not A.darah and bloodHit then skor += 1 end
          skor += f * 0.03                                   -- energy = skill besar giliran depan
          skor -= rugi / mhp * wH
          if hpEnd <= 0 then skor -= 1e6 end
          if menang and fase then menang = false; skor += 0.3 - (num(sk.cost) or 0) * 0.02   -- hemat energi untuk fase berikut
          elseif menang then skor += 1e5 end
          -- interupsi charge (windup): jurus berat giliran depan batal
          if sk.interrupt then
            for _, e in pairs(st.enemies) do
              local it = hidupE(e) and type(e.intent) == "table" and e.intent
              if it and (it.k == "windup" or it.charge) then
                local nx = type(it.next) == "table" and it.next or {}
                skor += 0.15 + (num(nx.dmg) or num(it.dmg) or 0) * 3 / mhp * wH
              end
            end
          end
          table.insert(hasil, { id = id, target = tg, skor = skor, dmg = dmg, rugi = rugi, kill = kill > 0, menang = menang,
            stag = stag, f = f, hpEnd = hpEnd })
        end
      end
    end
  end
  if #hasil == 0 then return nil end
  table.sort(hasil, function(x, y) return x.skor > y.skor end)
  local b = hasil[1]
  local alasan
  if b.menang then alasan = "MENANG giliran ini"
  elseif b.kill then alasan = "membunuh musuh"
  elseif b.stag > 0 then alasan = "break -> stagger (Punish x1.5 berikutnya)"
  elseif Skills[b.id] and Skills[b.id].brace then alasan = string.format("brace: HP hilang %s saja +1 energy", fmt(b.rugi))
  else alasan = string.format("damage %.1f%% HP musuh, HP hilang %s", b.dmg / Etot * 100, fmt(b.rugi)) end
  local ringkas = {}
  for i = 1, math.min(4, #hasil) do
    local x = hasil[i]
    table.insert(ringkas, string.format("%s→%s %.3f", tostring(x.id), tostring(x.target), x.skor))
  end
  return { id = b.id, target = b.target, skor = b.skor, alasan = "SIM: " .. alasan, ringkas = table.concat(ringkas, " · ") }
end

putuskan = function(msg)
  local st = an.state
  local hero = heroSaya(st)
  local acts = type(msg) == "table" and msg.actions or an.actions
  if type(hero) ~= "table" or type(acts) ~= "table" then return nil end
  local me = an.me
  local hp, mhp = hpOf(hero)
  hp, mhp = hp or 1, mhp or 1
  local focus = num(hero.focus) or 0
  local fmax = num(hero.focusMax) or (Data and Data.FOCUS_MAX) or 4
  local musuh = daftarMusuh(st)
  if #musuh == 0 then return nil end
  otak.nMusuh = #musuh
  -- pasif bloom (Aion): Break +1 untuk skill damage mulai ronde 6
  do
    local rd = num(type(st) == "table" and st.round) or 0
    local okB, adaB = pcall(function() return Rules and Rules.hasPassive and Rules.hasPassive(hero, "bloom") end)
    otak.bloom = okB and adaB and rd >= 6 or false
  end

  -- ancaman masuk
  -- Rumus game (Rules.enemyAct): perfect = 1% damage; UNBLOCKABLE mengabaikan hasil QTE
  -- (hanya BRACE x0.5 + def/gear); DOOM = damage penuh, hanya block/barrier/HP yang menahan.
  local totalDmg, adaUb, ubDmg, adaDoom, doomDmg = 0, false, 0, false, 0
  for _, e in ipairs(musuh) do
    local d, ub, _, doom, hits = ancaman(e, me)
    d = d * (hits or 1)
    if doom then adaDoom = true; doomDmg += d
    elseif ub then adaUb = true; ubDmg += d
    else totalDmg += d end
  end
  local blk = (num(hero.block) or 0) + (num(hero.barrier) or 0)
  local perfDef = (Data and Data.PERFECT_DEFENSE) or 0.01
  local reduksi = (num(hero.def) and hero.def > 0) and 0.75 or 1     -- perkiraan kasar def/gear
  local masuk = doomDmg + ubDmg * reduksi + totalDmg * (cfg.Aktif and perfDef * 3 or 0.5)
  local masukBrace = doomDmg + ubDmg * reduksi * 0.5 + totalDmg * (cfg.Aktif and perfDef * 3 or 0.5) * 0.7
  local bahaya = masuk - blk >= hp * 0.6

  -- DUEL (PvP): harus menghabisi semua ghost sebelum batas ronde -> kejar damage
  local duel = type(st) == "table" and st.duel ~= nil
  local totalHpMusuh = 0
  for _, e in ipairs(musuh) do totalHpMusuh += hpOf(e) or 0 end
  local sisaRonde = math.max(1, (an.duelCap or (duel and type(st.duel) == "table" and st.duel.cap) or 15) - (an.duelRonde or 1) + 1)
  local kejar = false
  if duel then
    local perGiliran = (otak.dealtRata or 0)
    kejar = perGiliran <= 0 or perGiliran * sisaRonde < totalHpMusuh * 1.15
    bahaya = masuk - blk >= hp * 0.9                   -- di duel hanya bertahan bila benar-benar mematikan
  end
  -- ATURAN MODE (Godspire / Eclipse)
  local A = type(an.atur) == "table" and an.atur or {}
  -- Eclipse (heart dipertaruhkan) tetap memakai pertahanan Analis
  local brutal = cfg.ModeBattle == "brutal" and not duel and A.jenis ~= "eclipse"
  local ronde = num(type(st) == "table" and st.round) or 0
  local healAmbang = kejar and 0.25 or 0.45
  local lethal = masuk - blk >= hp                     -- giliran ini bisa membuat jatuh
  local oath = A.perluOath ~= false and A.oath or nil  -- hanya ditaati bila bintang OATH belum didapat
  if A.jenis == "crucible" then
    -- SWIFT: menang dalam <= par ronde -> kejar damage seperti duel
    if A.perluSwift ~= false and num(A.par) then
      sisaRonde = math.max(1, A.par - math.max(ronde, 1) + 1)
      local perG = otak.dealtRata or 0
      local hpBos = 0
      for _, e in ipairs(musuh) do if e.boss then hpBos += hpOf(e) or 0 end end
      -- bos punya beberapa fase (HP fase berikut belum terlihat) -> selalu kejar selama SWIFT belum didapat
      kejar = true
      if perG > 0 and perG * sisaRonde < (hpBos > 0 and hpBos or totalHpMusuh) then A.swiftSulit = true end
      -- tiap BRACE = satu ronde hilang: hanya bila hampir mematikan
      bahaya = masuk - blk >= hp * 0.85
    end
    if oath == "unbowed" then          -- akhiri di atas 60% HP
      bahaya = bahaya or (hp - (masuk - blk)) < mhp * 0.62
      healAmbang = 0.72
    elseif oath == "untouched" then    -- maks 3 pukulan masuk
      bahaya = bahaya or masuk - blk >= hp * 0.15
    end
  elseif A.jenis == "abyss" then
    -- satu nyawa, HP terbawa antar lantai, tak ada heal gratis: hemat HP
    bahaya = bahaya or masuk - blk >= hp * 0.4
    healAmbang = 0.55
  elseif A.jenis == "eclipse" then
    bahaya = bahaya or masuk - blk >= hp * 0.5
    healAmbang = 0.5
  end
  -- jendela serangan: musuh sedang/akan istirahat (Catching Breath, recovering, stagger)
  local jendela = false
  for _, e in ipairs(musuh) do
    local nx = polaBerikut(e, 1)[1] or ""
    local it = type(e.intent) == "table" and e.intent or {}
    if rentan(e) or tostring(it.k) == "rest" or tostring(it.name or ""):find("Breath") or nx:find("Breath") then jendela = true end
  end
  local boros = kejar or jendela                       -- boleh menghabiskan focus

  local kandidat = {}
  local function tambah(id, target, skor, alasan)
    table.insert(kandidat, { id = id, target = target, skor = skor, alasan = alasan })
  end
  -- INTI & BAGIAN (Rules.linkParts): inti (Data.Enemies[type].parts) mati -> semua bagiannya mati;
  -- bagian (Data.Enemies[type].core) mati -> inti langsung stagger (guard & poise hilang, serangannya batal)
  local L = { def = {}, inti = {}, nBag = {}, hpBag = {}, thrBag = {} }
  do
    local ED = Data and Data.Enemies or {}
    for _, x in ipairs(musuh) do
      local d = ED[x.type]
      if not d then for _, dd in pairs(ED) do if type(dd) == "table" and dd.name == x.name then d = dd break end end end
      L.def[x] = d or {}
      if d and d.parts then L.inti[x.type or x.name] = x end
    end
    for _, x in ipairs(musuh) do
      local c = L.def[x].core and L.inti[L.def[x].core]
      if c then
        L.nBag[c] = (L.nBag[c] or 0) + 1
        L.hpBag[c] = (L.hpBag[c] or 0) + (hpOf(x) or 0)
        local dx, _, _, _, hx = ancaman(x, me)
        L.thrBag[c] = (L.thrBag[c] or 0) + (dx or 0) * (hx or 1)
      end
    end
  end

  -- ART (energi 3-4) adalah damage terbesar per energi bagi kelas seperti Aion:
  -- jangan habiskan energi untuk skill kecil bila itu menunda ART yang hampir terjangkau.
  local ART = nil
  do
    local gratis = 0
    for _, a in ipairs(acts) do
      local id = type(a) == "table" and a.id or a
      local sk = Skills[id] or {}
      if (num(sk.cost) or 0) == 0 and (sk.target == "enemy" or sk.target == "all") then
        for _, e in ipairs(musuh) do gratis = math.max(gratis, (nilaiSkill(id, sk, e, hero, #musuh == 1))) end
      end
    end
    for _, a in ipairs(acts) do
      local id = type(a) == "table" and a.id or a
      local sk = Skills[id] or {}
      local c = num(sk.cost) or 0
      if sk.art and c > 0 and (sk.target == "all" or sk.target == "enemy") then
        local v = 0
        for _, e in ipairs(musuh) do
          local x, b2 = nilaiSkill(id, sk, e, hero, #musuh == 1)
          if sk.target == "all" then v += math.min(x, hpOf(e) or math.huge) + b2 else v = math.max(v, math.min(x, hpOf(e) or math.huge) + b2) end
        end
        local pf = (v - gratis) / c
        if not ART or pf > ART.pf then ART = { id = id, cost = c, pf = pf, v = v } end
      end
    end
    otak.gratisEst = gratis
  end
  local function biayaEfektif(id, sk)
    local c = num(sk.cost) or 0
    local sup = hero and type(hero.sockets) == "table" and hero.sockets[id]
    local sd = sup and Data and Data.Supports and Data.Supports[sup]
    if c > 0 and sd and sd.focusOnPerfect and cfg.Aktif then c -= 1 end   -- Odyssey: aksi berbayar Perfect +1 energi
    return math.max(0, c)
  end

  for _, a in ipairs(acts) do
    local id = type(a) == "table" and a.id or a
    local ok = type(a) ~= "table" or a.ok ~= false
    local sk = Skills[id] or {}
    local cost = num(sk.cost) or 0
    local costE = biayaEfektif(id, sk)
    if ok and cost <= focus then
      local tgt = sk.target
      if id == "brace" and oath == "ironwill" and not lethal then
        -- OATH IRON WILL: menang tanpa Brace
      elseif id == "brace" then
        -- brace memotong unblockable 50% (+ serangan biasa x0.7); tidak berguna melawan DOOM
        -- brace = satu giliran tanpa damage: hanya bila unblockable benar-benar menyakitkan
        local ambangUb = duel and 0.5 or ((A.jenis == "abyss" or A.jenis == "eclipse") and 0.3 or 0.4)
        if brutal then ambangUb = math.huge end              -- BRUTAL: brace hanya bila giliran ini mematikan
        if A.oath == "unbowed" and A.perluOath ~= false then ambangUb = 0.15 end
        if adaUb and (lethal or masuk - blk >= hp * ambangUb) then
          tambah(id, me, 1e6 + ubDmg, "serangan TAK BISA DITANGKIS: brace potong 50%")
        elseif bahaya and not adaDoom and (not brutal or lethal) then
          tambah(id, me, 5e5, "damage masuk mematikan")
        end
      elseif tgt == "enemy" or tgt == "all" then
        -- Crucible SWIFT: pertarungan selesai saat bos mati -> abaikan add, damage murni ke bos
        local fokusBos = false
        if A.jenis == "crucible" and kejar then
          for _, e in ipairs(musuh) do if e.boss then fokusBos = true end end
        end
        -- skill area: total damage efektif ke semua musuh (dihitung sekali, target = musuh pertama)
        local areaEst, areaBonus, areaMati = nil, 0, 0
        if tgt == "all" then
          areaEst = 0
          for _, e2 in ipairs(musuh) do
            local x, b2 = nilaiSkill(id, sk, e2, hero, #musuh == 1)
            local h2 = hpOf(e2) or math.huge
            areaEst += math.min(x, h2); areaBonus += b2
            if x * 0.92 >= h2 then areaMati += 1 end
          end
        end
        for ie, e in ipairs(musuh) do
          if fokusBos and not e.boss and tgt ~= "all" then continue end
          if tgt == "all" and ie > 1 then break end
          local est, bonus, multE = nilaiSkill(id, sk, e, hero, #musuh == 1)
          if fokusBos then bonus *= 0.4 end
          if areaEst then
            if areaMati == #musuh then est = math.huge else est = areaEst end
            bonus = areaBonus
          end
          local ehp = hpOf(e) or math.huge
          if areaEst and areaMati < #musuh then ehp = math.huge end
          -- damage di atas sisa HP terbuang: nilai efektif = min(est, hp)
          local skor = math.min(est, ehp) + bonus
          local alasan = ""
          local nBag = L.nBag[e] or 0                         -- e = inti dengan bagian hidup
          local intiE = L.def[e].core and L.inti[L.def[e].core]   -- e = bagian dari inti yang hidup
          local margin = math.min(est / math.max(ehp, 1), 3) * 1e3  -- pukulan terbesar = kill paling pasti
          if est * 0.95 >= ehp then
            skor = 1e5 + (num(e.intent and e.intent.dmg) or 0) + margin
            alasan = "MEMBUNUH " .. namaMusuh(e)
            -- membunuh > BRACE bila: musuh terakhir / bos (pertarungan selesai), atau ancamannya ikut hilang
            local dE, ubE, _, doomE, hitsE = ancaman(e, me)
            dE = (dE or 0) * (hitsE or 1)
            if nBag > 0 then dE += L.thrBag[e] or 0 end
            local efek = doomE and dE or (ubE and dE * reduksi or dE * (cfg.Aktif and perfDef * 3 or 0.5))
            local selesai = #musuh == 1 or (nBag > 0 and nBag + 1 >= #musuh)
            if selesai or e.boss or nBag > 0 or (masuk - efek - blk) < hp * 0.6 then
              skor = 3e6 + efek + margin + (selesai and 1e6 or 0) + nBag * 2e5
              alasan = "MEMBUNUH " .. namaMusuh(e) .. (nBag > 0 and string.format(" = INTI: %d bagian ikut mati", nBag) or "")
                .. (selesai and " (pertarungan selesai)" or (nBag > 0 and "" or " (ancaman hilang, tak perlu brace)"))
            elseif intiE and (num(intiE.stagger) or 0) == 0 then
              -- putus bagian -> inti stagger: serangannya batal + giliran depan x1.5
              local dI, _, _, _, hI = ancaman(intiE, me)
              skor += (dI or 0) * (hI or 1) * 0.5 + 13 * ((Data and num(Data.VULN)) or 1.5) * (otak.k or 1)
              alasan = "MEMBUNUH " .. namaMusuh(e) .. " -> inti " .. namaMusuh(intiE) .. " stagger"
            end
          else
            local d = ancaman(e, me)
            skor += d * 0.002                                          -- sedikit prioritas musuh berbahaya
            skor += (1 - math.min(1, ehp / ((hpOf(e) and select(2, hpOf(e))) or ehp))) * 2   -- yang sudah luka
            if rentan(e) and est > 0 and (id == "punish") then alasan = namaMusuh(e) .. " rentan -> x1.5" end
            if bonus > 0 then alasan = alasan ~= "" and alasan or ("break poise " .. namaMusuh(e)) end
            if nBag > 0 then
              -- damage ke inti = damage ke semua (bagian mati bersamanya)
              skor *= 1 + 0.4 * nBag
              if alasan == "" then alasan = string.format("INTI %s: mati = %d bagian ikut mati", namaMusuh(e), nBag) end
            elseif intiE and not areaEst then
              skor *= 0.3                                      -- memukul bagian tanpa membunuh = terbuang
            end
          end
          -- hemat focus: skill mahal hanya bila focus penuh atau ada peluang
          -- serangan terkuat diutamakan (tidak menimbun focus); gratis hanya menang tipis saat damage setara
          if costE == 0 and focus < fmax and not boros then skor += (otak.k or 1) * 0.3 end
          -- biaya peluang: energi yang dipakai di sini menunda ART (bukan bila skill ini sendiri ART / membunuh)
          if ART and not sk.art and costE > 0 and not (est * 0.95 >= ehp) and focus - costE + 1 < ART.cost then
            local spf = (math.min(est, ehp) + bonus - (otak.gratisEst or 0)) / costE
            if ART.pf > spf then skor -= costE * (ART.pf - spf) * 0.7 end
          end
          if brutal then
            -- BRUTAL: murni damage; break/stagger hanya bonus kecil
            if alasan:sub(1, 5) == "break" then skor -= bonus * 0.5 end
          elseif not (est * 0.95 >= ehp) then
            -- ANALIS: katalog -> giliran depan musuh RECOVER (celah x1.5): simpan focus, pukul besar nanti
            local kt = otak.katalog(e)
            if kt and kt.nanti and kt.nanti.k == "recover" and not rentan(e) then
              if cost > 0 and focus < fmax then
                skor -= cost * (otak.k or 1) * 2
              elseif cost == 0 then
                skor += (otak.k or 1) * 2
                if alasan == "" or alasan == "damage tertinggi" then alasan = "KATALOG: " .. namaMusuh(e) .. " recover giliran depan -> simpan focus" end
              end
            end
            -- elemen: target yang lemah terhadap elemenmu lebih cepat mati
            local fE = otak.faktorElemen(hero, e)
            if fE > 1.05 and alasan == "" then alasan = string.format("KATALOG: %s lemah ke elemenmu (x%.2f)", namaMusuh(e), fE) end
          end
          if boros and cost > 0 then skor *= 1.15 end
          -- OATH NO MERCY: pecahkan poise 2 kali
          if oath == "nomercy" and (A.breaks or 0) < 2 and bonus > 0 then
            skor += bonus * 2 + 2e3
            alasan = alasan ~= "" and alasan or string.format("OATH No Mercy: break poise (%d/2)", A.breaks or 0)
          end
          -- OATH BLOODLETTER: satu pukulan >= 12% HP maks musuh
          if oath == "bloodletter" and not A.darah then
            local mh = select(2, hpOf(e)) or ehp
            if est >= mh * 0.12 then
              skor += 3e4
              alasan = "OATH Bloodletter: pukulan ≥12% HP"
            elseif cost == 0 then
              skor += (otak.k or 1) * 2       -- kumpulkan focus untuk satu pukulan besar
            elseif cost > 0 then
              skor -= cost * (otak.k or 1) * 3
            end
          end
          if kejar and alasan == "" then
            alasan = A.jenis == "crucible" and string.format("SWIFT: %d ronde tersisa dari par %s", sisaRonde, tostring(A.par))
              or string.format("DUEL: kejar %d ronde tersisa", sisaRonde)
          end
          if jendela and alasan == "" then alasan = "jendela serangan: musuh lengah" end
          tambah(id, e.uid, skor, alasan ~= "" and alasan or "damage tertinggi")
          kandidat[#kandidat].mult = multE
        end
      else
        -- skill bertahan/dukungan (block, heal, buff)
        local nilai = 0
        local heal = num(sk.heal) or num(sk.hp) or num(sk.partyHeal)   -- Aion Rewind: partyHeal
        local block = num(sk.block)
        if heal and hp < mhp * (brutal and math.min(healAmbang, 0.35) or healAmbang) then nilai = 8e4 + (mhp - hp) end
        -- OATH NO PRAYERS: menang tanpa heal (kecuali akan jatuh)
        if heal and oath == "noprayers" and not lethal and hp > mhp * 0.2 then heal = nil; nilai = 0 end
        if block and (bahaya or (adaDoom and doomDmg - blk >= hp * 0.3)) then
          -- DOOM hanya bisa ditahan block/barrier
          nilai = math.max(nilai, (adaDoom and 2e6 or 9e4) + block)
        end
        if heal and adaDoom and doomDmg - blk >= hp then nilai = math.max(nilai, 1.5e6 + heal) end
        if nilai > 0 then tambah(id, me, nilai, adaDoom and "DOOM datang: hanya block/barrier yang menahan" or (heal and "HP rendah" or "tahan serangan besar")) end
      end
    end
  end
  table.sort(kandidat, function(x, y) return x.skor > y.skor end)
  local pilih = kandidat[1]
  if not pilih then
    for _, a in ipairs(acts) do
      if type(a) == "table" and a.ok ~= false and Skills[a.id] and Skills[a.id].target == "enemy" then
        pilih = { id = a.id, target = musuh[1].uid, skor = 0, alasan = "cadangan" } break
      end
    end
  end
  -- keputusan akhir: simulasi mesin game (cadangan: penilaian di atas)
  otak.simInfo = nil
  if cfg.Simulasi ~= false then
    local fokusBos = false
    if A.jenis == "crucible" and kejar then for _, e in ipairs(musuh) do if e.boss then fokusBos = true end end end
    local okS, sres
    if otak.simKey == st and otak.simActs == acts then okS, sres = true, otak.simRes
    else
      okS, sres = pcall(simulasi, st, me, acts, { A = A, lethal = lethal, duel = duel, fokusBos = fokusBos })
      otak.simKey, otak.simActs, otak.simRes = st, acts, okS and sres or nil
    end
    if okS and sres then pilih = sres; otak.simInfo = sres.ringkas
    elseif not okS then otak.simErr = tostring(sres) end
  end
  return pilih, { masuk = masuk, ub = adaUb, doom = adaDoom, bahaya = bahaya, focus = focus, fmax = fmax,
    duel = duel, kejar = kejar, sisaRonde = sisaRonde, hpMusuh = totalHpMusuh, jendela = jendela }
end

-- belajar skala damage nyata: hero.rl.lastDealt / dmg dasar skill terakhir
local function belajar(st)
  local hero = heroSaya(st)
  local last = otak.terakhir or {}
  if not (hero and type(hero.rl) == "table") then return end
  local dealt = num(hero.rl.lastDealt)
  -- pelacak OATH: jumlah break poise (No Mercy) & pukulan >= 12% HP (Bloodletter)
  local A = an.atur
  if type(A) == "table" then
    A.stag = A.stag or {}
    for _, e in ipairs(daftarMusuh(st)) do
      local s = (num(e.stagger) or 0) > 0 or (num(e.poise) == 0 and num(e.maxPoise) ~= nil)
      if s and not A.stag[e.uid or e] then A.breaks = (A.breaks or 0) + 1 end
      A.stag[e.uid or e] = s
      local mh = select(2, hpOf(e))
      if dealt and mh and dealt >= mh * 0.12 then A.darah = true end
    end
  end
  local sk = Skills[last.id]
  local base = sk and num(sk.dmg)
  if not otak.k and dealt and dealt > 0 then otak.k = dealt / 12 end
  if dealt and base and base > 0 and dealt > 0 and dealt ~= otak.dealtLama then
    otak.dealtLama = dealt
    local k = dealt / (base * (last.mult or 1))
    otak.k = otak.k and (otak.k * 0.6 + k * 0.4) or k
    if last.nama and not last.area then
      otak.kE = otak.kE or {}
      local lama = otak.kE[last.nama]
      otak.kE[last.nama] = lama and (lama * 0.5 + k * 0.5) or k
    end
    otak.dealtRata = otak.dealtRata and (otak.dealtRata * 0.6 + dealt * 0.4) or dealt
  end
end

kirimRencana = function(msg, pilih)
  if not (CmdRemote and pilih and type(msg) == "table" and msg.seq) then return false end
  if otak.dikirim[msg.seq] then return false end
  otak.dikirim[msg.seq] = true
  local e = an.state and type(an.state.enemies) == "table" and an.state.enemies[pilih.target]
  otak.terakhir = { id = pilih.id, mult = pilih.mult or ((pilih.id == "punish" and e and rentan(e)) and 1.5 or 1),
    nama = e and tostring(e.name) or nil, area = Skills[pilih.id] and Skills[pilih.id].target == "all" }
  pcall(function()
    otak.pakai = otak.pakai or (function()
      local okJ, t = pcall(function() return HttpService:JSONDecode(fs.baca("AutoKK/pakai_skill.json") or "{}") end)
      return okJ and type(t) == "table" and t or {}
    end)()
    otak.pakai[pilih.id] = (otak.pakai[pilih.id] or 0) + 1
    otak.nPakai = (otak.nPakai or 0) + 1
    if otak.nPakai % 10 == 0 then fs.tulis("AutoKK/pakai_skill.json", HttpService:JSONEncode(otak.pakai)) end
  end)
  local ok = pcall(function()
    CmdRemote:FireServer({ t = "plan", seq = msg.seq, skill = pilih.id, target = pilih.target, tipSec = msg.tipSec })
    otak.kirim = { id = pilih.id, target = pilih.target, st = otak.simKey or an.state, me = an.me, sim = pilih.alasan and pilih.alasan:sub(1, 4) == "SIM:" }
  end)
  log(string.format("AUTO BATTLE: %s -> %s (%s) %s", tostring(pilih.id), tostring(pilih.target), pilih.alasan or "", ok and "terkirim" or "GAGAL"))
  return ok
end

hitungSaran = function()
  local st, me = an.state, an.me
  if type(st) ~= "table" then return end
  belajar(st)
  local hero = heroSaya(st)
  local musuh = daftarMusuh(st)
  local baris, langkah = {}, {}
  local modeId = pick(st, "mode", "difficulty", "diff") or an.mode
  local M = Modes and Modes.LIST and modeId and (Modes.LIST[modeId] or (modeId == "hard" and Modes.LIST.normal))
  if M then table.insert(baris, string.format("Mode %s: HP musuh x%.1f, damage x%.1f", tostring(M.name or modeId), M.hp or 1, M.dmg or 1)) end
  local A = an.atur
  if type(A) == "table" and A.jenis then
    local s = "ATURAN: " .. string.upper(A.jenis)
    if A.jenis == "crucible" then
      s ..= string.format(" lantai %s · ronde %s/%s%s", tostring(A.floor), tostring(type(st) == "table" and st.round or "?"), tostring(A.par),
        A.perluSwift == false and " (Swift sudah)" or " (kejar SWIFT)")
      if A.oathNama then
        s ..= " · OATH " .. tostring(A.oathNama) .. (A.perluOath == false and " (sudah)" or "")
        if A.oath == "nomercy" then s ..= string.format(" [break %d/2]", A.breaks or 0) end
        if A.oath == "bloodletter" then s ..= A.darah and " [✓]" or " [belum]" end
      end
    elseif A.jenis == "abyss" then s ..= ": satu nyawa, HP terbawa -> hemat HP, heal < 55%"
    elseif A.jenis == "eclipse" then s ..= ": heart dipertaruhkan -> bertahan lebih awal, heal < 50%" end
    table.insert(baris, s)
  end
  if type(hero) == "table" then
    local h, mh = hpOf(hero)
    local s = string.format("KAMU: HP %s/%s  Focus %s/%s", fmt(h or 0), fmt(mh or 0), tostring(hero.focus or "?"), tostring(hero.focusMax or "?"))
    if (num(hero.block) or 0) > 0 then s = s .. "  Block " .. fmt(hero.block) end
    if (num(hero.barrier) or 0) > 0 then s = s .. "  Barrier " .. fmt(hero.barrier) end
    if hero.exposed then s = s .. "  [TERBUKA]" end
    table.insert(baris, s)
  end
  for i, e in ipairs(musuh) do
    local h, mh = hpOf(e)
    local nt, tag = niatTeks(e)
    local s = string.format("%d. %s  HP %s/%s (%d%%)", i, namaMusuh(e), fmt(h or 0), fmt(mh or 0),
      (h and mh and mh > 0) and math.floor(h / mh * 100) or 0)
    if num(e.maxPoise) then s = s .. string.format("  Poise %s/%s", tostring(e.poise), tostring(e.maxPoise)) end
    local st2 = {}
    if (num(e.stagger) or 0) > 0 then table.insert(st2, "STAGGER") end
    if e.recovering then table.insert(st2, "RECOVERING") end
    if e.weak then table.insert(st2, "LEMAH") end
    if e.guard then table.insert(st2, "GUARD") end
    if e.mark then table.insert(st2, "TERTANDA") end
    if #st2 > 0 then s = s .. "  [" .. table.concat(st2, ",") .. "]" end
    if nt ~= "" then s = s .. "\n   niat: " .. nt end
    local kt = otak.katalog(e)
    if kt and #kt.pat > 0 then
      local function nmMv(mv)
        if type(mv) ~= "table" then return "?" end
        local tg = ({ windup = "WINDUP", heavy = "BERAT", recover = "CELAH", guard = "GUARD", summon = "PANGGIL", roar = "ROAR", sweep = "SAPU", flurry = "MASH", beam = "BEAM" })[mv.k]
        return tostring(mv.name) .. (tg and ("[" .. tg .. (mv.ub and ",UB" or "") .. "]") or (mv.ub and "[UB]" or ""))
      end
      s = s .. "\n   pola: " .. nmMv(kt.kini) .. " > " .. nmMv(kt.nanti) .. " > " .. nmMv(kt.nanti2)
      local I = {}
      if kt.elem then table.insert(I, string.format("elemen %s, lemah ke %s (x%.2f bagimu)", string.upper(kt.elem), string.upper(tostring(kt.lemah or "-")), otak.faktorElemen(hero, e))) end
      if kt.def then table.insert(I, "DEF " .. tostring(kt.def)) end
      if kt.phaseAt then table.insert(I, string.format("fase 2 < %d%%", kt.phaseAt * 100)) end
      if kt.phase3At then table.insert(I, string.format("fase 3 < %d%%", kt.phase3At * 100)) end
      if kt.summonAt then table.insert(I, string.format("memanggil < %d%%", kt.summonAt * 100)) end
      if kt.d.parts then table.insert(I, "INTI: mati = bagian ikut mati") end
      if kt.d.core then table.insert(I, "BAGIAN: mati -> inti stagger") end
      if #I > 0 then s = s .. "\n   katalog: " .. table.concat(I, " · ") end
      if kt.nanti and kt.nanti.k == "recover" then table.insert(langkah, namaMusuh(e) .. " RECOVER giliran depan: simpan focus untuk Punish x1.5.") end
      if kt.kini and kt.kini.k == "windup" and kt.nanti and kt.nanti.k == "heavy" then
        table.insert(langkah, 1, string.format("%s menyiapkan %s: Sky Lance (interupsi) atau break poise -> jurus itu DILEWATI.", namaMusuh(e), tostring(kt.nanti.name)))
      end
    else
      local pola = polaBerikut(e, 3)
      if #pola > 0 then s = s .. "\n   pola berikut: " .. table.concat(pola, " > ") end
    end
    if (num(e.poise) or 1) <= 0 or rentan(e) then table.insert(langkah, namaMusuh(e) .. " sedang rentan: pakai skill terkuat (Punish x1.5).") end
    if tag == "ub" then table.insert(langkah, 1, namaMusuh(e) .. ": serangan TAK BISA DITANGKIS (perfect tidak menahan) -> BRACE potong 50%.") end
    if tag == "doom" then table.insert(langkah, 1, namaMusuh(e) .. ": DOOM tembus penuh -> pasang block/barrier atau heal, brace tidak berguna.") end
    if tag == "windup" then table.insert(langkah, namaMusuh(e) .. " windup: serangan berat berikutnya; break poise-nya atau siapkan block.") end
    table.insert(baris, s)
  end
  local pilih, info = putuskan(nil)
  if pilih then
    local sk = Skills[pilih.id]
    local tn = "kamu"
    for _, e in ipairs(musuh) do if e.uid == pilih.target then tn = namaMusuh(e) end end
    otak.rencana = string.format(">> LANGKAH: %s -> %s  (%s)", sk and sk.name or pilih.id, tn, pilih.alasan or "")
    table.insert(langkah, 1, otak.rencana:sub(4))
  end
  if info then
    if otak.simInfo then table.insert(baris, "Simulasi: " .. otak.simInfo) end
    table.insert(baris, string.format("Damage masuk perkiraan: %s%s%s  · skala dmg %.0f", fmt(info.masuk),
      info.ub and " (ADA UNBLOCKABLE: perfect tidak menahan)" or "", info.doom and " (DOOM: tembus penuh)" or "", otak.k or 0))
  end
  local out = {}
  for _, b in ipairs(baris) do table.insert(out, b) end
  if #langkah > 0 then
    table.insert(out, "STRATEGI:")
    for i, l in ipairs(langkah) do table.insert(out, i .. ") " .. l) end
  end
  an.teks = table.concat(out, "\n")
end

end   -- akhir blok
--------------------------------------------------------------------- 10c. AUTO LANJUT (pilih rute berikutnya)
local rute, pilihRute
local pilihDraft, setelahAct   -- diisi di bagian build (butuh model build)
do
-- Pesan 'choice' berisi options {kind, danger, reward, trade/payoff (gold, gear), foes}.
-- Balasan sama seperti tombol game: Cmd {t='choice', seq, pick=i} (atau {t='vote', pick} di party).
rute = { terakhir = nil, teks = "" }
local function emasDari(o)
  local s = tostring(o.trade or "") .. " " .. tostring(o.payoff or "")
  return tonumber(s:match("(%d+)%s*Gold")) or 0
end
local function nilaiRute(o, hpFrac, mode)
  local kind = tostring(o.kind or "")
  local danger = num(o.danger) or 0
  local reward = num(o.reward) or 0
  local teks = (tostring(o.trade or "") .. " " .. tostring(o.payoff or "") .. " " .. tostring(o.tag or "")):lower()
  local gold = emasDari(o)
  local gear = teks:find("guaranteed gear") and 1 or 0
  local mat = (teks:find("material") and 1 or 0)
  local hpMusuh = 0
  if type(o.foes) == "table" then for _, f in pairs(o.foes) do hpMusuh += num(f.hp) or 0 end end
  local skor
  if mode == "sulit" then
    skor = danger * 100 + reward * 10 + gold * 0.1 + hpMusuh * 0.001
  elseif mode == "aman" then
    skor = reward * 10 + gold * 0.2 + gear * 20 - danger * 25
  else -- untung: hadiah terbesar, bahaya hanya sedikit mengurangi
    skor = reward * 20 + gold * 0.5 + gear * 40 + mat * 10 + (kind == "boss" and 60 or 0) + (kind == "elite" and 15 or 0) - danger * 2
  end
  -- pengaman HP: kalau HP rendah, utamakan pemulihan dan hindari pertarungan berat
  if hpFrac < 0.45 then
    if kind == "service" or teks:find("heal") or teks:find("rest") then skor += 1000 end
    skor -= danger * 60
  elseif hpFrac < 0.65 then
    skor -= danger * 15
  end
  return skor
end
-- pilihan tanpa rute (Tinker, Waystone, event): nilai dari teks deskripsi
local function nilaiBoon(o, hpFrac, modeRun)
  local d = (tostring(o.desc or "") .. " " .. tostring(o.title or "")):lower()
  local tag = tostring(o.tag or ""):upper()
  local nm = modeRun == "nightmare"
  if tag == "SAFE" then return nm and 100 or 40 end
  if tag == "RISK" then return (not nm and hpFrac >= 0.7) and 60 or 5 end
  local pct = tonumber(d:match("(%d+)%%")) or 0
  local gold = tonumber(d:match("(%d+)%s*gold")) or 0
  if d:find("restore") or d:find("heal") then return pct * (1 - hpFrac) * 3 + (hpFrac < 0.5 and 40 or 0) end
  if d:find("less") or d:find("reduc") or d:find("taken") or d:find("resist") then
    return pct * (d:find("heavy") and 0.8 or 1.2) * (nm and 1.6 or 1)
  end
  if d:find("max hp") or d:find("vitality") then return pct * 1.6 * (nm and 1.4 or 1) end
  if d:find("damage") or d:find("attack") then return pct * 2.2 end
  if d:find("crit") then return pct * 1.5 end
  if d:find("focus") or d:find("energy") then return 14 end
  if gold > 0 then return gold * 0.05 end
  return 5
end
pilihRute = function(m)
  if type(m) ~= "table" or type(m.options) ~= "table" then return end
  rute.tPesan = os.clock()
  local adaRute = false
  for _, o in pairs(m.options) do if type(o) == "table" and (o.danger or o.reward or o.kind or o.route) then adaRute = true end end
  local modeRun = type(m.exp) == "table" and m.exp.mode or an.mode
  local hp = num(m.hp) or (type(m.exp) == "table" and num(m.exp.hp)) or 1
  local mhp = num(m.maxHp) or (type(m.exp) == "table" and num(m.exp.maxHp)) or hp
  local hpFrac = mhp > 0 and hp / mhp or 1
  rute.hpFrac = hpFrac
  if type(m.exp) == "table" and m.exp.mode then rute.modeRun = m.exp.mode; an.mode = an.mode or m.exp.mode end
  local best, bi, baris = -math.huge, nil, {}
  for i, o in pairs(m.options) do
    if type(o) == "table" and not o.locked and o.ok ~= false then
      local sk = adaRute and nilaiRute(o, hpFrac, cfg.Rute) or nilaiBoon(o, hpFrac, modeRun)
      table.insert(baris, string.format("%s%s: bahaya %s hadiah %s gold %d -> %.0f", tostring(o.title or o.route or i),
        o.tag and (" [" .. tostring(o.tag) .. "]") or "", tostring(o.danger or 0), tostring(o.reward or 0), emasDari(o), sk))
      if sk > best then best, bi = sk, i end
    end
  end
  if not bi then return end
  local o = m.options[bi]
  rute.teks = string.format("%s (%s, HP %d%%): pilih %s\n%s", adaRute and "RUTE" or tostring(m.title or "PILIHAN"), adaRute and cfg.Rute or tostring(modeRun), math.floor(hpFrac * 100), tostring(o.title or o.route), table.concat(baris, "\n"))
  log("rute: " .. rute.teks:gsub("\n", " | "))
  if not cfg.AutoLanjut then return end
  task.delay(1.2, function()
    if rute.terakhir == m.seq or not cfg.AutoLanjut then return end
    rute.terakhir = m.seq
    local ok = pcall(function()
      if m.vote then CmdRemote:FireServer({ t = "vote", pick = bi })
      else CmdRemote:FireServer({ t = m.t, seq = m.seq, pick = bi }) end
    end)
    log("AUTO LANJUT: pick " .. tostring(bi) .. " (" .. tostring(o.title or o.route) .. ") " .. (ok and "terkirim" or "GAGAL"))
  end)
end

-- analisis berat (hitungSaran -> putuskan) maks 4x/detik (HP 2x), selalu dengan state terbaru
an.saranNanti = function()
  if an._sj then return end
  an._sj = true
  local tunggu = math.max(0, (an._ts or 0) + (HP and 0.5 or 0.25) - os.clock())
  task.delay(tunggu, function()
    an._sj = false
    an._ts = os.clock()
    pcall(hitungSaran)
  end)
end
local function giliranSaya(m)
  an.planMsg = m
  pcall(hitungSaran)
  if not (cfg.AutoBattle and cfg.Analisis) then return end
  local pilih = putuskan(m)
  if not pilih then log("AUTO BATTLE: tidak ada pilihan (me=" .. tostring(an.me) .. ")") return end
  -- beri jeda singkat seperti pemain (UI giliran sempat muncul)
  task.delay(cfg.JedaBattle or 0.6, function()
    if an.planMsg == m and cfg.AutoBattle then kirimRencana(m, pilih) end
  end)
end

local function catatContoh(m)
  if not cfg.Log then return end
  local t = tostring(m.t)
  an.contoh[t] = (an.contoh[t] or 0) + 1
  if an.contoh[t] > 2 then return end
  local function ser(v, d, seen)
    d = d or 0; seen = seen or {}
    if type(v) ~= "table" then return type(v) == "string" and ('"' .. v:sub(1, 60) .. '"') or tostring(v) end
    if seen[v] or d > 5 then return "{..}" end
    seen[v] = true
    local p, n = {}, 0
    for k, x in pairs(v) do n += 1 if n > 40 then table.insert(p, "..") break end table.insert(p, tostring(k) .. "=" .. ser(x, d + 1, seen)) end
    return "{" .. table.concat(p, ",") .. "}"
  end
  fs.tambah("AutoKK/po_battle.txt", string.format("[%.3f] %s %s\n", os.clock(), t, ser(m)))
end

local function saranJurus(spec)
  if type(spec) ~= "table" then return "" end
  local nm = tostring(spec.name or spec.k or "Serangan")
  local q = spec.qte
  local nb = type(spec.beats) == "table" and #spec.beats or 0
  local s = "Jurus musuh: " .. nm
  if spec.heavy then s = s .. " (BERAT)" end
  if nb > 1 then s = s .. " x" .. nb end
  if spec.dmg then s = s .. " dmg " .. fmt(spec.dmg) end
  if spec.trial then s = s .. "\n-> TRIAL: hindari semua peluru (0 kena = perfect), lonceng otomatis."
  elseif spec.ub then s = s .. "\n-> TAK BISA DITANGKIS: hanya brace yang mengurangi damage."
  elseif spec.k == "beam" then s = s .. "\n-> BEAM: tekan tiap kali sinar mencapai kamu (otomatis)."
  elseif q and NAMA_QTE[q] then s = s .. "\n-> " .. NAMA_QTE[q] .. " (otomatis)."
  else s = s .. "\n-> tekan tepat saat lingkaran menutup (otomatis)." end
  return s
end

pcall(function()
  local ev = PO2 and PO2:WaitForChild("Remotes", 5) and PO2.Remotes:FindFirstChild("Event")
  if not ev then return end
  hubung(ev.OnClientEvent, function(m)
    if type(m) ~= "table" then return end
    if m.t == "choice" then pcall(pilihRute, m) return end
    if m.t == "bossDraft" then pcall(pilihDraft, m) return end
    if m.t == "results" then pcall(setelahAct, m) end
    if m.t == "battleEnd" or m.t == "loot" then rute.tBattleEnd = os.clock() end
    if not cfg.Analisis then return end
    local t = m.t
    if t == "presence" or t == "standings" then return end
    pcall(catatContoh, m)
    if type(m.state) == "table" then an.state = m.state end
    if (t == "battleStart" or t == "plan") and (type(m.me) == "number" or type(m.me) == "string") then an.me = m.me end
    if type(an.me) == "table" then an.me = nil end
    if t == "duelRound" then an.duelRonde = num(m.round); an.duelCap = num(m.cap) or an.duelCap end
    if t == "battleStart" then an.tBattle = os.clock() end
    if t == "battleEnd" then an.tBattle = nil; an.tBattleSelesai = os.clock() end
    if t == "battleStart" then
      an.duelRonde, an.duelCap = nil, (type(m.duel) == "table" and num(m.duel.cap)) or nil
      otak.dealtRata = nil
      an.mode = pick(m, "mode", "difficulty") or (type(m.state) == "table" and pick(m.state, "mode", "difficulty")) or an.mode
      an.jurus = ""
      stat.perfect, stat.good, stat.off = 0, 0, 0
    elseif t == "plan" then
      an.actions = m.actions
      an.jurus = ""
      giliranSaya(m)
    elseif t == "heroAct" then
      log("heroAct hero=" .. tostring(m.hero) .. " skill=" .. tostring(m.skill) .. " target=" .. tostring(m.target))
      if tostring(m.hero) == tostring(an.me) and m.skill then
        local e = an.state and type(an.state.enemies) == "table" and an.state.enemies[m.target]
        if not (otak.terakhir and otak.terakhir.id == m.skill) then
          otak.terakhir = { id = m.skill, mult = (m.skill == "punish" and e and rentan(e)) and 1.5 or 1 }
        end
      end
    elseif t == "enemyAct" then
      an.jurus = saranJurus(m.spec)
      if type(m.spec) == "table" and m.spec.trial then
        local tid = m.spec.trial
        if type(tid) == "table" then tid = tid.id or tid.trial end
        trial.id = type(tid) == "string" and tid or nil
      end
    elseif t == "battleEnd" then
      an.jurus = string.format("Pertarungan selesai. Perfect %d · Good %d · Off %d", stat.perfect, stat.good, stat.off)
    end
    an.saranNanti()
  end)
end)

-- CADANGAN LAYAR: bila pesan 'choice' / 'results' terlewat (mis. script baru dijalankan sesudah teleport),
-- baca kartu di layar dan ketuk yang terbaik (ketukan biasa, sama seperti jari pemain)
-- koordinat ketukan VIM = AbsolutePosition + koreksi. Koreksinya dikalibrasi sekali (tombol uji tak terlihat di pojok),
-- karena PC / HP / tablet berbeda (di PC terukur: selalu + inset bilah atas, apa pun IgnoreGuiInset).
local klikOffset
local function kirimKlik(x, y)
  if HP then VIM:SendTouchEvent(9, 0, x, y); task.wait(0.06); VIM:SendTouchEvent(9, 2, x, y)
  else VIM:SendMouseButtonEvent(x, y, 0, true, game, 0); task.wait(0.06); VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end
end
local function kalibrasiKlik()
  if klikOffset or not VIM then return end
  local inset = game:GetService("GuiService"):GetGuiInset()
  local hasil
  pcall(function()
    local g = Instance.new("ScreenGui")
    g.Name = "POAP_Kal"; g.DisplayOrder = 999999; g.ResetOnSpawn = false; g.IgnoreGuiInset = true; g.Parent = pg
    local b = Instance.new("TextButton")
    b.Text = ""; b.BackgroundTransparency = 1; b.AutoButtonColor = false; b.Size = UDim2.fromOffset(26, 26); b.Position = UDim2.new(1, -34, 1, -34); b.Parent = g
    local kena = false
    b.Activated:Connect(function() kena = true end)
    task.wait(0.25)
    local p = b.AbsolutePosition + b.AbsoluteSize / 2
    for _, off in ipairs({ inset, Vector2.zero, -inset }) do
      kena = false
      kirimKlik(p.X + off.X, p.Y + off.Y)
      task.wait(0.3)
      if kena then hasil = off break end
    end
    g:Destroy()
  end)
  klikOffset = hasil or inset
  log("kalibrasi ketukan: koreksi " .. tostring(klikOffset) .. (hasil and " (terbukti)" or " (bawaan)"))
end
task.delay(3, function() pcall(kalibrasiKlik) end)
local function titikGui(o)
  return o.AbsolutePosition + o.AbsoluteSize / 2 + (klikOffset or game:GetService("GuiService"):GetGuiInset())
end
local function klikGui(o)
  if not VIM then return false end
  local p = titikGui(o)
  return pcall(kirimKlik, p.X, p.Y)
end
getgenv().POAP_klikGui = klikGui
local function terlihatDi(o, akar)
  local x = o
  while x and x ~= akar do
    if x:IsA("GuiObject") and not x.Visible then return false end
    x = x.Parent
  end
  return akar.Enabled ~= false
end
local langkahHasil, langkahSisip
pcall(function()
  local e = HttpService:JSONDecode(fs.baca("AutoKK/ecl_run.json") or "{}")
  if type(e) == "table" and e.mode and os.time() - (tonumber(e.t) or 0) < 3 * 3600 then
    rute.eclMode = e.mode
    rute.eclActs = type(e.acts) == "table" and e.acts or nil
    rute.eclTahap = tonumber(e.tahap) or 1
    rute.eclUlangN = type(e.ulang) == "table" and e.ulang or {}
  end
end)
-- ===== ECLIPSE: ULANG BERKALI-KALI DI LEVEL PILIHAN =====
rute.bacaRun = function()
  local ok, e = pcall(function() return HttpService:JSONDecode(fs.baca("AutoKK/ecl_ulang.json") or "{}") end)
  return (ok and type(e) == "table") and e or {}
end
rute.hitungRun = function(menang)
  local e = rute.bacaRun()
  e.n = (tonumber(e.n) or 0) + 1
  e.menang = (tonumber(e.menang) or 0) + (menang and 1 or 0)
  e.t = os.time()
  fs.tulis("AutoKK/ecl_ulang.json", HttpService:JSONEncode(e))
  local batas = tonumber(cfg.EclKali) or 0
  log(string.format("Eclipse: run ke-%d selesai (%s)%s", e.n, menang and "menang" or "kalah", batas > 0 and (" dari " .. batas) or ""))
  if batas > 0 and e.n >= batas and cfg.AutoEclipse then
    cfg.AutoEclipse = false
    rute.pulangTerakhir = true   -- run terakhir tetap ditutup dengan RETURN HOME
    simpan()
    log("Eclipse: " .. e.n .. " run selesai -> Auto Eclipse dimatikan")
  end
end
rute.resetRun = function() fs.tulis("AutoKK/ecl_ulang.json", "{}") end
-- ===== ECLIPSE: ULANG STAGE TERTENTU =====
-- Stage = urutan act harian Eclipse (Boss Rush: bos ke-1..10, rantai: act ke-1..3). Diulang lewat tombol resmi
-- "PLAY IT AGAIN" (go=retry) sesudah MENANG. Tidak pernah forfeit/abandon (itu memakan heart).
rute.stageDipilih = function(n)
  if not n then return false end
  for a, b in tostring(cfg.EclUlang or ""):gmatch("(%d+)%s*%-?%s*(%d*)") do
    local x, y = tonumber(a), tonumber(b) or tonumber(a)
    if x and y and n >= math.min(x, y) and n <= math.max(x, y) then return true end
  end
  return false
end
rute.stageTerakhir = function()
  local m = 0
  for a, b in tostring(cfg.EclUlang or ""):gmatch("(%d+)%s*%-?%s*(%d*)") do m = math.max(m, tonumber(b) or 0, tonumber(a) or 0) end
  return m
end
rute.simpanEclRun = function()
  pcall(function()
    local e = HttpService:JSONDecode(fs.baca("AutoKK/ecl_run.json") or "{}")
    if type(e) ~= "table" then e = {} end
    e.mode = e.mode or rute.eclMode
    e.t = e.t or os.time()
    e.acts = rute.eclActs or e.acts
    e.tahap = rute.eclTahap or 1
    e.ulang = rute.eclUlangN or {}
    fs.tulis("AutoKK/ecl_run.json", HttpService:JSONEncode(e))
  end)
end
rute.actDari = function(a)
  if type(a) == "number" then return a end
  if type(a) == "string" then
    if tonumber(a) then return tonumber(a) end
    -- server mengirim id teks (mis. "the_watchman_s_hill"): cari nomornya di Data.Acts
    local ok, n = pcall(function()
      for i, x in pairs(Data and Data.Acts or {}) do
        if type(x) == "table" and (x.id == a or x.key == a or x.slug == a) then return tonumber(i) or tonumber(x.n) end
      end
    end)
    return ok and n or nil
  end
  if type(a) == "table" then return tonumber(a.n) or tonumber(a.act) or tonumber(a.num) or tonumber(a.id) or tonumber(a.i) or tonumber(a.index) end
end
-- stage keberapa: dari nomor act di pesan server (cocokkan dengan daftar act harian), cadangan: hitungan sendiri
rute.tahapEclipse = function(m)
  local exp = type(m) == "table" and type(m.exp) == "table" and m.exp or {}
  local n = rute.actDari(exp.act) or rute.eclActKini
  local acts = rute.eclActs
  if not acts then
    pcall(function()
      local c = HttpService:JSONDecode(fs.baca("AutoKK/camp_cache.json") or "{}")
      if type(c) == "table" and type(c.eclipse) == "table" and type(c.eclipse.acts) == "table" then acts = c.eclipse.acts end
    end)
  end
  if n and type(acts) == "table" then
    local urut = {}
    for _, x in pairs(acts) do if tonumber(x) then table.insert(urut, tonumber(x)) end end
    table.sort(urut)
    for i, x in ipairs(urut) do if x == n then return i, n end end
  end
  return rute.eclTahap or 1, n
end
local function bacaKartu(c)
  local teksL = {}
  for _, d in ipairs(c:GetDescendants()) do
    if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" then table.insert(teksL, d.Text) end
  end
  local semua = table.concat(teksL, " | ")
  local danger, reward
  for i, t in ipairs(teksL) do
    local u = t:upper()
    if u == "DANGER" and teksL[i + 1] then danger = tonumber(teksL[i + 1]:match("(%d)%s*/%s*5")) end
    if u == "REWARD" and teksL[i + 1] then reward = tonumber(teksL[i + 1]:match("(%d)%s*/%s*5")) end
  end
  local gold = tonumber(semua:match("(%d+)%s*[Gg]old")) or 0
  local judul
  for _, t in ipairs(teksL) do
    local u = t:upper()
    if u ~= "DANGER" and u ~= "REWARD" and not t:match("^%s*%d") and #t > 3 then judul = t break end
  end
  return { teks = semua, danger = danger or 0, reward = reward or 0, gold = gold, judul = judul or c.Name }
end
-- ===== layar hasil & pelewat cutscene (Auto Eclipse tanpa sentuhan) =====
local function tombolTampak(ui, nama)
  local b = ui:FindFirstChild(nama, true)
  if b and b:IsA("GuiButton") and terlihatDi(b, ui) and b.AbsoluteSize.X > 20 then return b end
end
local function catatMacet(alasan)
  if os.clock() - (rute.tMacet or -99) < 30 then return end
  rute.tMacet = os.clock()
  pcall(function()
    local baris = { os.date("%H:%M:%S") .. "  " .. alasan }
    for _, g in ipairs(pg:GetChildren()) do
      if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "POAP_UI" then
        for _, c in ipairs(g:GetChildren()) do
          if c:IsA("GuiObject") and c.Visible then
            local t, n = {}, 0
            for _, d in ipairs(c:GetDescendants()) do
              if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text ~= "" and terlihatDi(d, g) then
                n += 1; table.insert(t, (d:IsA("TextButton") and "[B]" or "") .. d.Name .. "=" .. d.Text:sub(1, 40))
                if n >= 8 then break end
              end
            end
            table.insert(baris, g.Name .. "/" .. c.Name .. "  " .. table.concat(t, " | "))
          end
        end
      end
    end
    fs.tulis("AutoKK/layar_macet.txt", table.concat(baris, "\n"))
  end)
  log("layar macet: " .. alasan .. " -> AutoKK/layar_macet.txt")
end
langkahHasil = function(ui, now)
  local bNext, bDone, bRetry = tombolTampak(ui, "NextAct"), tombolTampak(ui, "Done"), tombolTampak(ui, "Retry")
  -- tombol "Done" juga dipakai panel lain (mis. Training): hanya yang berbunyi RETURN / SPEND, atau sesudah pesan hasil
  if bDone and not (bNext or bRetry) then
    local u = bDone.Text:upper()
    if not (u:find("RETURN", 1, true) or u:find("SPEND", 1, true)) and now - (rute.tHasil or -999) > 300 then bDone = nil end
  end
  if not (bNext or bDone or bRetry) then rute.hasilLayar = nil return false end
  if not rute.hasilLayar then rute.hasilLayar = now; rute.hasilKlik = 0 end
  local mode = rute.hasilMode or rute.modeRun
  local ecl = mode == "eclipse" or mode == "eclipseRush" or rute.eclMode ~= nil or (mode == nil and cfg.AutoEclipse)
  -- beri kesempatan perintah server lebih dulu, lalu tekan tombolnya seperti jari
  if now - rute.hasilLayar < (cfg.JedaAct or 3) + 3 or now - (rute.tKlikHasil or -99) < 3 then return true end
  if rute.hasilKlik >= 4 then catatMacet("layar hasil tidak tertutup") return true end
  local b
  local PETA = { next = bNext, retry = bRetry, home = bDone, stay = nil }
  if rute.hasilGo and now - (rute.tHasil or -999) < 300 then
    b = PETA[rute.hasilGo]                       -- keputusan dari pesan server: tekan tombol yang sama
    if not b and rute.hasilGo ~= "home" and cfg.AutoPulang then b = bDone end
  elseif ecl then
    if not (cfg.AutoEclipse or cfg.AutoAct ~= "off") then return true end
    local hati = rute.hasilHati
    if bNext and rute.hasilMenang ~= false and not (hati and hati <= 1) then b = bNext else b = bDone or bNext end
  elseif cfg.AutoPulang and (cfg.AutoAct ~= "off" or cfg.AutoEclipse) and not bNext and not bRetry then
    b = bDone                                    -- tidak ada pilihan lain: pulang
  else
    if cfg.AutoAct == "off" then return true end
    local aman = mode == "easy" or mode == "hard"
    if not aman and (rute.hasilMenang == false or (rute.hasilHati and rute.hasilHati <= 1) or mode == nil) then return true end
    if cfg.AutoAct == "retry" then b = bRetry else b = bNext or bRetry end
  end
  if not b then return true end
  rute.hasilKlik += 1
  rute.tKlikHasil = now
  local ok = klikGui(b)
  log("AUTO HASIL (layar): ketuk " .. b.Name .. (ok and " ok" or " GAGAL"))
  return true
end
-- cutscene / layar sisipan: peti item, ECLIPSE BROKEN, naik rank, level up, victory...
local POLA_SISIP = { "eclipseup", "rankup", "coffer", "chest", "actclear", "unlock", "chronicle", "badge", "prize", "cutscene", "medal" }
local KATA_TAP = { "TAP TO CONTINUE", "CLICK TO CONTINUE", "TAP ANYWHERE", "CLICK ANYWHERE", "TAP TO OPEN", "CLICK TO OPEN",
  "TAP TO CLOSE", "CLICK TO CLOSE", "PRESS ANY KEY", "TAP TO PROCEED", "CLICK TO PROCEED", "TAP TO CLAIM" }
local KATA_TOMBOL = { "CONTINUE", "SKIP", "OK", "CLOSE", "CLAIM", "OPEN", "COLLECT", "NEXT", "GOT IT", "NICE" }
local KATA_LARANG = { "RETURN HOME", "FORFEIT", "LEAVE", "QUIT", "SELL", "BUY", "DELETE", "RESET", "RETIRE", "RESPEC" }
local function cocok(u, daftar) for _, k in ipairs(daftar) do if u:find(k, 1, true) then return k end end end
local sisip = {}   -- [objek] = { t0, n, tKlik }
-- tulisan "selesai" di cutscene tanpa tombol (mis. cutscene item): ketuk layar sesudah tulisan muncul.
-- Dideteksi saat label dibuat / teksnya diisi (DescendantAdded) -> tanpa pindai ribuan elemen tiap detik.
local KATA_AKSI = { "TAP", "CLICK", "PRESS" }
local KATA_LANJUT = { "CONTINUE", "GO ON", "PROCEED", "ANYWHERE", "ANY KEY", "TO CLOSE", "TO CLAIM", "TO COLLECT", "TO DISMISS" }
local KATA_BUKAN = { "SKILL", "ENEMY", "TARGET", "ACTION", "RUNE", "FAST", "SKIP", "SOCKET", "PIECE", "ROAD", "GHOST", "AGAIN", "SPACE TO" }
local tulisanLanjut = setmetatable({}, { __mode = "k" })   -- [label] = true
local rekamTeks = {}
local function teksLanjut(tx)
  if type(tx) ~= "string" or #tx > 60 then return false end
  local u = tx:upper()
  if u:find("SPACE TO GO ON", 1, true) then return true end
  return cocok(u, KATA_AKSI) ~= nil and cocok(u, KATA_LANJUT) ~= nil and cocok(u, KATA_BUKAN) == nil
end
local function periksaLabel(d)
  if not (d:IsA("TextLabel") or d:IsA("TextButton")) or d:FindFirstAncestor("POAP_UI") then return end
  local tx = d.Text
  if teksLanjut(tx) then
    tulisanLanjut[d] = true
    local g = d:FindFirstAncestorOfClass("ScreenGui")
    local k = (g and g.Name or "?") .. " · " .. tx
    if not rekamTeks[k] then
      rekamTeks[k] = true
      pcall(function() fs.tambah("AutoKK/rekam_teks.txt", os.date("%H:%M:%S") .. "  " .. d:GetFullName() .. "  \"" .. tx .. "\"\n") end)
    end
  end
end
hubung(pg.DescendantAdded, function(d)
  if not (d:IsA("TextLabel") or d:IsA("TextButton")) then return end
  task.defer(periksaLabel, d)
  task.delay(0.6, function() if d.Parent then periksaLabel(d) end end)   -- teks diisi sesudah dibuat
end)
for _, d in ipairs(pg:GetDescendants()) do if d:IsA("TextLabel") or d:IsA("TextButton") then periksaLabel(d) end end
-- target ketuk untuk label: tombol layar penuh di atasnya (fungsi klik game), atau tengah layar
local function tombolLayar(d)
  local o = d.Parent
  while o and not o:IsA("ScreenGui") do
    if o:IsA("GuiButton") and o.AbsoluteSize.X > 200 then return o end
    for _, c in ipairs(o:GetChildren()) do
      if c:IsA("GuiButton") and c.Visible and c.AbsoluteSize.X >= workspace.CurrentCamera.ViewportSize.X * 0.6 then return c end
    end
    o = o.Parent
  end
end
local function cariTulisanLanjut()
  for d in pairs(tulisanLanjut) do
    if not d.Parent or not teksLanjut(d.Text) then tulisanLanjut[d] = nil
    else
      local g = d:FindFirstAncestorOfClass("ScreenGui")
      local sudahPasti = g and (g.Name == "PO2Moments" or g.Name == "PO2Recap" or g.Name == "PO2LevelUp")   -- ditangani khusus
      if g and not sudahPasti and g.Enabled and d.Visible and d.TextTransparency < 0.6 and terlihatDi(d, g) and d.AbsoluteSize.X > 0 then return d end
    end
  end
end
local tPindaiTeks = 0
local function cariSisipan(now)
  local hasil = {}
  local dekat = now - (rute.tHasil or -99) < 150 or now - (rute.tBattleEnd or -99) < 25
  for _, g in ipairs(pg:GetChildren()) do
    if g:IsA("ScreenGui") and g.Enabled and g.Name ~= "POAP_UI" and g.Name ~= "PO2Dodge" and g.Name ~= "PO2Trial" and g.Name ~= "PO_Loading"
      and g.Name ~= "PO2Moments" and g.Name ~= "PO2Recap" and g.Name ~= "PO2LevelUp" then
      for _, c in ipairs(g:GetChildren()) do
        if c:IsA("GuiObject") and c.Visible then
          local nm = c.Name:lower()
          for _, p in ipairs(POLA_SISIP) do if nm:find(p, 1, true) then table.insert(hasil, c) break end end
        end
      end
    end
  end
  -- tulisan "TAP TO CONTINUE" dkk di layar mana pun (cutscene item, dll)
  if #hasil == 0 then
    local d = cariTulisanLanjut()
    if d then table.insert(hasil, d) end
  end
  if #hasil == 0 and dekat and now - tPindaiTeks > (HP and 4 or 2) then
    tPindaiTeks = now
    local ui = pg:FindFirstChild("PO2UI")
    if ui then
      for _, d in ipairs(ui:GetDescendants()) do
        local tx = d:IsA("TextLabel") and d.Text
        if tx and (tx:find("TAP", 1, true) or tx:find("CLICK", 1, true) or tx:find("PRESS", 1, true)) and d.Visible
          and d.TextTransparency < 0.5 and cocok(tx:upper(), KATA_TAP) and terlihatDi(d, ui) then
          table.insert(hasil, d) break
        end
      end
    end
  end
  return hasil
end
local function tombolDalam(o)
  for _, d in ipairs(o:GetDescendants()) do
    if d:IsA("TextButton") and d.Visible and d.Text ~= "" and d.AbsoluteSize.X > 20 then
      local u = d.Text:upper()
      if not cocok(u, KATA_LARANG) and cocok(u, KATA_TOMBOL) then return d end
    end
  end
end
local function ketukTitik(x, y)
  if not VIM then return false end
  local off = klikOffset or game:GetService("GuiService"):GetGuiInset()
  return pcall(kirimKlik, x + off.X, y + off.Y)
end
-- layar dari kode game (Screens/MomentFx/LevelUpUI/Panels.reward):
--   PO2Moments.Skip (act clear) · PO2Recap.Skip · PO2LevelUp.Veil · PO2UI..Reveal: RevealSkip -> (Done) RevealDone "CONTINUE"
local function targetPasti(ui, now)
  local t = {}
  for _, nm in ipairs({ "PO2Moments", "PO2Recap" }) do
    local g = pg:FindFirstChild(nm)
    local b = g and g:IsA("ScreenGui") and g.Enabled and g:FindFirstChild("Skip", true)
    if b and b:IsA("GuiButton") then table.insert(t, { b = b }) end
  end
  local lv = pg:FindFirstChild("PO2LevelUp")
  local v = lv and lv:FindFirstChild("Veil", true)
  if v and v:IsA("GuiButton") then table.insert(t, { b = v }) end
  local rv = ui and ui:FindFirstChild("Reveal", true)
  if rv and rv:IsA("GuiObject") and terlihatDi(rv, ui) then
    local bd, bs = rv:FindFirstChild("RevealDone"), rv:FindFirstChild("RevealSkip")
    if rv:GetAttribute("Done") and bd and bd:IsA("GuiButton") and bd.Visible then
      table.insert(t, { b = bd, jeda = 0.6 })                          -- animasi selesai: CONTINUE
    elseif bs and bs:IsA("GuiButton") then
      table.insert(t, { b = bs, jeda = cfg.SkipCepat and (cfg.JedaSkip or 1.5) or 12 })   -- tunggu animasi; cadangan 12 dtk
    end
  end
  return t
end
langkahSisip = function(ui, now)
  if not cfg.AutoSkip then return end
  if not (cfg.AutoEclipse or cfg.AutoAct ~= "off" or cfg.AutoLanjut) then return end
  do
    local pasti = targetPasti(ui, now)
    if #pasti > 0 then
      local ada = {}
      for _, x in ipairs(pasti) do
        ada[x.b] = true
        local st = sisip[x.b]
        if not st then st = { t0 = now, n = 0, tKlik = -99 }; sisip[x.b] = st end
        if now - st.t0 >= (x.jeda or cfg.JedaSkip or 1.5) and now - st.tKlik >= 1.2 then
          if st.n >= 5 then catatMacet("cutscene tidak tertutup: " .. x.b:GetFullName())
          else
            st.n += 1; st.tKlik = now
            local ok = klikGui(x.b)
            log("AUTO SKIP: " .. x.b:GetFullName() .. (ok and " ok" or " GAGAL"))
          end
        end
        break   -- satu layar per langkah (yang paling depan)
      end
      for o in pairs(sisip) do if not ada[o] then sisip[o] = nil end end
      return
    end
  end
  -- jangan mengetuk di atas pilihan penting: kartu rute / hadiah bos / tombol hasil (ditangani sendiri)
  if ui and (tombolTampak(ui, "Card1") or tombolTampak(ui, "NextAct") or tombolTampak(ui, "Done") or tombolTampak(ui, "Retry")) then return end
  local ch = ui and ui:FindFirstChild("Choices", true)
  if ch and ch:IsA("GuiObject") and terlihatDi(ch, ui) then return end
  local ada = {}
  for _, o in ipairs(cariSisipan(now)) do
    ada[o] = true
    local st = sisip[o]
    if not st then st = { t0 = now, n = 0, tKlik = -99 }; sisip[o] = st end
    -- tunggu animasi selesai (JedaSkip), lalu ketuk; maks 5 kali per layar
    if now - st.t0 >= (cfg.JedaSkip or 1.5) and now - st.tKlik >= 1.2 then
      if st.n >= 5 then catatMacet("cutscene tidak tertutup: " .. o.Name)
      else
        st.n += 1; st.tKlik = now
        local b = (o:IsA("TextLabel") or o:IsA("TextButton")) and tombolLayar(o) or tombolDalam(o)
        local ok
        if b then ok = klikGui(b)
        else
          local vp = workspace.CurrentCamera.ViewportSize
          local p = o.AbsolutePosition + o.AbsoluteSize / 2
          if o.AbsoluteSize.X < 40 or o:IsA("TextLabel") then p = Vector2.new(vp.X / 2, vp.Y * 0.6) end
          ok = ketukTitik(p.X, p.Y)
        end
        log("AUTO SKIP: " .. o:GetFullName() .. (b and (" [" .. b.Text .. "]") or "") .. (ok and " ok" or " GAGAL"))
      end
    end
  end
  for o in pairs(sisip) do if not ada[o] then sisip[o] = nil end end
end
rute.uji = { hasil = function(...) return langkahHasil(...) end, sisip = function(...) return langkahSisip(...) end, offset = function() return klikOffset end }
local function skorKartu(k, hpFrac, mode)
  local u = k.teks:upper()
  local servis = u:find("CAMP") or u:find("REST") or u:find("HEAL") or u:find("SERVICE") or u:find("TINKER")
  if hpFrac < 0.45 then return (servis and 60 or 0) - k.danger * 25 + k.reward * 3 end
  if mode == "sulit" then return k.danger * 20 + k.reward * 6 + k.gold * 0.2 end
  if mode == "aman" then return -k.danger * 18 + k.reward * 6 + (servis and 15 or 0) end
  return k.reward * 20 + k.gold * 0.8 - k.danger * 3
end
task.spawn(function()
  while hidup do
    task.wait(HP and 1.2 or 1)
    pcall(function()
      -- 0) layar loading sesudah ganti act: "READY / CLICK TO BEGIN" -> klik layar agar menu rute terbuka
      local ld = pg:FindFirstChild("PO_Loading")
      if (cfg.AutoLanjut or cfg.AutoAct ~= "off") and ld and ld:IsA("ScreenGui") and ld.Enabled and os.clock() - (rute.tLoading or -99) > 2 then
        local siap = false
        for _, d in ipairs(ld:GetDescendants()) do
          if d:IsA("TextLabel") and terlihatDi(d, ld) then
            local u = d.Text:upper()
            if u == "READY" or u:find("CLICK TO BEGIN") or u:find("TAP TO BEGIN") then siap = true break end
          end
        end
        if siap then
          rute.tLoading = os.clock()
          local sc = ld:FindFirstChild("Scene", true)
          local ok = klikGui((sc and sc:IsA("GuiObject")) and sc or ld:FindFirstChildWhichIsA("GuiObject", true))
          log("LOADING: siap -> klik layar " .. (ok and "ok" or "GAGAL"))
          return
        end
      end
      local ui = pg:FindFirstChild("PO2UI")
      pcall(langkahSisip, ui, os.clock())
      if not ui then return end
      -- 1) layar rute
      if cfg.AutoLanjut and os.clock() - (rute.tPesan or -99) > 8 and os.clock() - (rute.tKlik or -99) > 6 then
        local kartu = {}
        for i = 1, 4 do
          local c = ui:FindFirstChild("Card" .. i, true)
          if c and c:IsA("GuiButton") and terlihatDi(c, ui) and c.AbsoluteSize.X > 50 then
            local k = bacaKartu(c)
            if k.teks:upper():find("DANGER") then table.insert(kartu, { c = c, k = k }) end
          end
        end
        -- kunci layar: judul semua kartu; maks 3 ketukan per layar yang sama
        local kunciLayar = {}
        for _, x in ipairs(kartu) do table.insert(kunciLayar, x.k.judul) end
        kunciLayar = table.concat(kunciLayar, "|")
        if kunciLayar ~= rute.layarKunci then rute.layarKunci = kunciLayar; rute.layarCoba = 0 end
        if #kartu >= 2 and (rute.layarCoba or 0) < 3 then
          rute.layarCoba = (rute.layarCoba or 0) + 1
          local best
          for _, x in ipairs(kartu) do
            x.s = skorKartu(x.k, rute.hpFrac or 1, cfg.Rute)
            if not best or x.s > best.s then best = x end
          end
          rute.tKlik = os.clock()
          -- PC: tombol angka 1-3 (game: "1-3 OR CLICK TAKES A ROAD"); HP: ketuk kartu
          local nomor = tonumber(best.c.Name:match("(%d+)$"))
          local ok
          if not HP and nomor and VIM then
            local kc = ({ Enum.KeyCode.One, Enum.KeyCode.Two, Enum.KeyCode.Three, Enum.KeyCode.Four })[nomor]
            ok = pcall(function() VIM:SendKeyEvent(true, kc, false, game); task.wait(0.05); VIM:SendKeyEvent(false, kc, false, game) end)
          else
            ok = klikGui(best.c)
          end
          log(string.format("AUTO LANJUT (layar): ketuk %s [bahaya %d hadiah %d] %s", best.k.judul, best.k.danger, best.k.reward, ok and "ok" or "GAGAL"))
        end
      end
      -- 2) layar hasil act (juga Eclipse / Boss Rush): tekan NEXT ACT / RETURN TO THE SQUARE bila perintah server tidak menutupnya
      langkahHasil(ui, os.clock())
    end)
  end
end)
end   -- akhir blok
--------------------------------------------------------------------- 10d. BUILD OPTIMIZER (rumus resmi Items.total / Items.rawSheet)
local Items = PO2 and PO2:FindFirstChild("Items") and req(PO2.Items)
local upgradeGear, cariSupport, aturSupport
local rapikanInventaris
local MODE_BUILD, SLOT_URUT, NAMA_SLOT, NAMA_ATTR, build, namaItem, rel, cariBakat, cariBuild, hitungUlangMode, pasangGear, aturBakat, bagiAtribut, bazar, cariBazar, beliRencana, duelInfo, olahDuel
do
-- Mencari kombinasi gear + pembagian poin atribut + form terbaik dari inventarismu sendiri.
-- Memasang memakai perintah yang sama dengan tombol game: stash ke tas -> equip {uid, slot}; atribut {op='attr', add}.
MODE_BUILD = {
  { id = "op", nama = "Overpower", ket = "Damage setinggi mungkin" },
  { id = "bos", nama = "Bos", ket = "Damage terbesar ke bos" },
  { id = "nm", nama = "Nightmare", ket = "Kuat dan sulit mati (aman)" },
  { id = "tank", nama = "Tank", ket = "Paling sulit mati" },
}
SLOT_URUT = { "weapon", "head", "body", "legs", "acc1", "acc2" }
NAMA_SLOT = { weapon = "Senjata", head = "Kepala", body = "Badan", legs = "Kaki", acc1 = "Aksesori 1", acc2 = "Aksesori 2" }
NAMA_ATTR = { mig = "MIG (Might)", vit = "VIT (Vitality)", res = "RES (Resolve)", int = "INT (Intellect)", spi = "SPI (Spirit)" }
build = {
  jalan = false, status = "Belum dihitung. Tekan 'Cari build terbaik'.", hasil = nil, camp = nil,
  model = nil, versi = 0, notice = nil, upgrade = false, tLast = 0,
}

local function rata(x)
  if type(x) == "number" then return x end
  if type(x) == "table" then local s, n = 0, 0 for _, v in pairs(x) do if type(v) == "number" then s += v n += 1 end end if n > 0 then return s / n end end
  return 1
end
namaItem = function(it)
  local b = Items and Items.DEFS and Items.DEFS[it.id]
  return (b and b.name or tostring(it.id)) .. (((it.plus or 0) > 0) and (" +" .. it.plus) or "")
end

-- model dari data camp: lembar stat untuk daftar item apa pun + penilaian
local function buatModel(camp)
  local LV, KIT = camp.level, camp.kit
  local items, equipped = {}, {}
  for _, it in pairs(camp.items) do
    table.insert(items, it)
    if tostring(it.loc):sub(1, 6) == "equip:" then table.insert(equipped, it) end
  end
  local function angka(t) local o = {} for k, v in pairs(t or {}) do if type(v) == "number" then o[k] = v end end return o end
  -- profil (eclipse.best) & kelas wajib: server membatasi Eclipse tiap gear ke clear terbaikmu + kurva gear (perfect/hpPct/def)
  local base0 = angka(Items.total(equipped, LV, nil, KIT, camp))
  local delta = {}
  for k, v in pairs(angka(camp.gear)) do delta[k] = v - (base0[k] or 0) end
  local CAPS = Items.CAPS or {}
  -- mentah: stat gear + selisih server (bakat, set, pet...) tanpa batas; tutup: + tambahan lalu batas resmi
  local function mentah(list)
    local g = Items.total(list, LV, nil, KIT, camp)
    for k, v in pairs(delta) do if g[k] == nil or type(g[k]) == "number" then g[k] = (g[k] or 0) + v end end
    return g
  end
  local function tutup(g0, add)
    local g = table.clone(g0)
    if add then for k, v in pairs(add) do g[k] = (g[k] or 0) + v end end
    for k, cap in pairs(CAPS) do if type(g[k]) == "number" and g[k] > cap then g[k] = cap end end
    return g
  end
  local function sheetOf(list, add) return tutup(mentah(list), add) end
  local camHp = (camp.raw and camp.raw.hp) or 1000
  local curG = sheetOf(equipped)
  local function flatHp(g) return (g.hp or 0) + (g.hpRaw or 0) end
  -- serangan efektif PERSIS mesin battle (Rules: atkMult x (1 + attackPct)):
  --   (ATK level + rawAttack/100) x kitDmgK(kelas, form, level, gear) x (1 + attackPct/100)
  -- Hybrid (Aion, Primordial...): rawAttack = atkRaw + magRaw, attackPct = might + patk + matk.
  local LS = (Items.levelStats and Items.levelStats(LV)) or { atk = 1 }
  local function seranganEfektif(g, r)
    local ok, v = pcall(function()
      local raw = (Items.rawAttack and Items.rawAttack(g, KIT) or (g.atkRaw or 0)) / (Items.RAW_BASE or 100)
      local k = (Rules and Rules.kitDmgK) and Rules.kitDmgK(KIT, camp.form, LV, g) or 1
      local pct = Items.attackPct and Items.attackPct(g, KIT) or ((g.might or 0) + (g.patk or 0))
      return (LS.atk + raw) * k * (1 + pct / 100)
    end)
    return (ok and type(v) == "number" and v > 0) and v or (r.atk or 1)
  end
  -- bobot bonus gear per jenis skill (basic/skill/art) dari skill kelas + rantai form yang dipakai:
  -- porsi damage dasar tiap jenis (dmg x jumlah ketukan + racun). Cadangan: bobot lama.
  local BOBOT = { basic = 0.5, skill = 0.5, art = 0.25 }
  pcall(function()
    local ids = {}
    local kd = Data and Data.Kits and Data.Kits[KIT]
    for _, x in pairs(kd and kd.skills or {}) do table.insert(ids, x) end
    local f = camp.form
    for _ = 1, 6 do
      local fd = f and Data.Forms and Data.Forms[f]
      if not fd then break end
      for _, x in ipairs(fd.adds or {}) do table.insert(ids, x) end
      f = fd.parent
    end
    local per, jumlah = { basic = 0, skill = 0, art = 0 }, 0
    for _, id in ipairs(ids) do
      local sk = type(id) == "string" and Data.Skills[id] or id
      if type(sk) == "table" and (tonumber(sk.dmg) or 0) > 0 then
        local okK, kind = pcall(function() return Rules and Rules.kindOf and Rules.kindOf(sk) end)
        kind = (okK and kind) or (sk.category == "basic" and "basic") or "skill"
        if per[kind] then
          -- ART butuh energi banyak: dipakai lebih jarang (biaya 3-4 vs 0-1)
          local frek = 1 / math.max(1, (tonumber(sk.cost) or 0) + (tonumber(sk.cd) or 0))
          local v = (tonumber(sk.dmg) * (tonumber(sk.beats) or tonumber(sk.hits) or 1)
            + (type(sk.venom) == "table" and (tonumber(sk.venom.dmg) or 0) * (tonumber(sk.venom.rounds) or 1) or 0)) * frek
          per[kind] += v; jumlah += v
        end
      end
    end
    if jumlah > 0 then BOBOT = { basic = per.basic / jumlah, skill = per.skill / jumlah, art = per.art / jumlah } end
  end)
  local function nilai(g)
    local r = Items.rawSheet(g, KIT, LV)
    local cr = math.min(r.crit or 5, 95) / 100
    local cd = (r.critDmg or 150) / 100
    -- auto perfect selalu perfect -> stat 'perfect' = pengali damage murni
    local dmg = seranganEfektif(g, r) * (1 + cr * (cd - 1)) * (1 + (g.perfect or 0) / 100)
      * (1 + ((g.basic or 0) * BOBOT.basic + (g.skill or 0) * BOBOT.skill + (g.art or 0) * BOBOT.art) / 100) * (1 + math.min(g.pen or 0, 40) / 100 * 0.6)
      -- stat situasional (bakat/pasif): bobot = seberapa sering kondisinya terjadi
      * (1 + ((g.s_vuln or 0) * 0.35 + (g.s_exec or 0) * 0.45 + (g.s_aoe or 0) * 0.2 + (g.dot or 0) * 0.1
        + (g.brk or 0) * 0.12) / 100)
      * (((g.ks_flow or 0) > 0) and 1.11 or 1)   -- auto perfect: hampir tiap aksi dapat +12%
    local hp = (camHp + flatHp(g) - flatHp(curG)) * (1 + (g.hpPct or 0) / 100) / (1 + (curG.hpPct or 0) / 100)
    local ehp = math.max(1, hp) / math.max(0.05, 1 - (r.dr or 0) / 100) / math.max(0.3, 1 - (g.guard or 0) / 100)
      * (1 + (g.barrier or 0) / 100) * (1 + (g.leech or 0) / 200)
      * (1 + (g.dr_heavy or 0) / 100 * 0.5) * (1 + (g.regen or 0) * 0.06) * (1 + (g.heal or 0) / 100 * 0.2)
      * (((g.ks_undying or 0) > 0) and 1.15 or 1) * (((g.ks_bloodletter or 0) > 0) and (1 + cr * 0.12) or 1)
    return { dmg = dmg, bos = dmg * (1 + (g.boss or 0) / 100), ehp = ehp, r = r, g = g }
  end
  -- kandidat per slot
  local slot = { weapon = {}, head = {}, body = {}, legs = {}, acc = {} }
  for _, it in ipairs(items) do
    local b = Items.DEFS[it.id]
    if b and b.slot and slot[b.slot] then
      local pakai = tostring(it.loc):sub(1, 6) == "equip:"
      local okc, can = pcall(Items.canEquip, it, KIT)
      local okb, canb = pcall(Items.canEquip, b, KIT)
      local boleh = (okc and can ~= false) or (okb and canb ~= false)
      if b.class and b.class ~= KIT then boleh = false end
      if pakai then boleh = true end
      if boleh then table.insert(slot[b.slot], it) end
    end
  end
  local cur = nilai(curG)
  -- efek atribut dari data game
  local ATTR = {}
  for k, a in pairs(Items.ATTR or {}) do
    if k ~= "spi" and type(a) == "table" and a.stat and a.per then ATTR[k] = { stat = a.stat, per = a.per } end
  end
  if not next(ATTR) then ATTR = { mig = { stat = "patk", per = 1 }, vit = { stat = "hpPct", per = 1 }, res = { stat = "def", per = 0.6 } } end
  -- poin atribut: attrPts = TOTAL poin; yang bebas = total - yang sudah dibagi
  local attrNow, dipakai = {}, 0
  for k, v in pairs(camp.attr or {}) do if type(v) == "number" then attrNow[k] = v; dipakai += v end end
  local total = num(camp.attrPts) or dipakai
  -- efek atribut yang sekarang terpasang (dikurangkan bila reset)
  local basis = {}
  local EF = {}
  for k, a in pairs(Items.ATTR or {}) do if type(a) == "table" and a.stat and a.per then EF[k] = a end end
  for k, n in pairs(attrNow) do local a = EF[k] or ATTR[k] if a then basis[a.stat] = (basis[a.stat] or 0) - a.per * n end end
  return {
    camp = camp, LV = LV, KIT = KIT, mentah = mentah, tutup = tutup, items = items, equipped = equipped, slot = slot, sheetOf = sheetOf, nilai = nilai,
    cur = cur, ATTR = ATTR, BOBOT = BOBOT, form = camp.form, unlocked = camp.unlocked or {},
    total = total, free = math.max(0, total - dipakai), attrNow = attrNow, basis = basis, respecCost = camp.respecCost,
  }
end

local function skorMode(mode, rd, rb, re)
  if mode == "op" then return rd * re ^ 0.05
  elseif mode == "bos" then return rb * re ^ 0.05
  elseif mode == "tank" then return re * rd ^ 0.15
  else return 1 / (0.5 / rd + 0.5 / re) end   -- rata-rata harmonik: damage & tahan sama-sama harus naik
end
rel = function(M, v) return v.dmg / M.cur.dmg, v.bos / M.cur.bos, v.ehp / M.cur.ehp end

-- skor 1 item bila dipasang menggantikan item sejenis yang sekarang terpasang (semua mode sekaligus)
local SEMUA_MODE = { "op", "bos", "nm", "tank" }
local function skorGanti(M, it)
  local b = Items.DEFS[it.id]
  if not (b and b.slot) then return nil end
  local hasil
  local function coba(lepas)
    local list = {}
    for _, x in ipairs(M.equipped) do if x ~= lepas and x ~= it then table.insert(list, x) end end
    table.insert(list, it)
    local ok, v = pcall(function() return M.nilai(M.sheetOf(list)) end)
    if not ok then return end
    local rd, rb, re = rel(M, v)
    hasil = hasil or {}
    for _, m in ipairs(SEMUA_MODE) do
      local x = skorMode(m, rd, rb, re)
      if not hasil[m] or x > hasil[m] then hasil[m] = x end
    end
  end
  local sejenis = {}
  for _, x in ipairs(M.equipped) do local d = Items.DEFS[x.id] if d and d.slot == b.slot then table.insert(sejenis, x) end end
  if #sejenis == 0 then coba(nil) else for _, x in ipairs(sejenis) do coba(x) end end
  return hasil
end
-- peringkat tiap slot untuk tiap mode; kombinasi hanya dari kandidat teratas (+ yang sedang terpasang)
local function pangkasSlot(M, mode)
  M.skorItem, M.peringkat = {}, {}
  local K = math.floor(nilaiAuto(cfg.KandidatSlot, 3, 5))
  local out, n = {}, 0
  for sl, daftar in pairs(M.slot) do
    local per = {}
    for _, m in ipairs(SEMUA_MODE) do per[m] = {} end
    for _, it in ipairs(daftar) do
      local sk = skorGanti(M, it) or {}
      M.skorItem[it] = sk
      for _, m in ipairs(SEMUA_MODE) do table.insert(per[m], { it = it, s = sk[m] or -math.huge }) end
      n += 1
      if n % (HP and 10 or 40) == 0 then task.wait() end
    end
    for _, m in ipairs(SEMUA_MODE) do table.sort(per[m], function(a, b) return a.s > b.s end) end
    M.peringkat[sl] = per
    local batas = sl == "acc" and K + 1 or K
    local o = {}
    for i, x in ipairs(per[mode] or per.nm) do
      if i <= batas or tostring(x.it.loc):sub(1, 6) == "equip:" then table.insert(o, x.it) end
    end
    out[sl] = o
  end
  return out
end

-- semua kombinasi gear (sekali per data camp)
local function semuaKombinasi(M)
  local s = pangkasSlot(M, cfg.BuildMode)
  local pairsAcc = {}
  for i = 1, #s.acc do for j = i + 1, #s.acc do table.insert(pairsAcc, { s.acc[i], s.acc[j] }) end end
  if #pairsAcc == 0 then pairsAcc = { { s.acc[1] } } end
  local function atau(t) return #t > 0 and t or { false } end
  local hasil, n = {}, 0
  for _, w in ipairs(atau(s.weapon)) do for _, h in ipairs(atau(s.head)) do for _, bd in ipairs(atau(s.body)) do
    for _, l in ipairs(atau(s.legs)) do for _, ap in ipairs(pairsAcc) do
      local list = {}
      for _, x in ipairs({ w, h, bd, l, ap[1], ap[2] }) do if x then table.insert(list, x) end end
      local okv, v = pcall(function() return M.nilai(M.sheetOf(list)) end)
      if okv then v.list = list; table.insert(hasil, v) end
      n += 1
      if n % (HP and 20 or 120) == 0 then task.wait() end
    end end
  end end end
  return hasil
end

-- bagi poin atribut satu per satu ke atribut yang paling menaikkan skor mode
local function bagiPoin(M, list, mode)
  -- dengan reset: semua poin dibagi dari nol; tanpa reset: hanya poin bebas
  local reset = cfg.Respec ~= false
  local pts = reset and M.total or M.free
  local alloc, add = {}, reset and table.clone(M.basis) or {}
  local basis = table.clone(add)
  for k in pairs(M.ATTR) do alloc[k] = 0 end
  local function evalAdd(a)
    local v = M.nilai(M.sheetOf(list, a))
    local rd, rb, re = rel(M, v)
    return skorMode(mode, rd, rb, re), v
  end
  local best, vBest = evalAdd(add)
  if pts <= 0 then return alloc, vBest, best, basis end
  local step = math.max(1, math.ceil(pts / 40))
  local sisa = pts
  local n = 0
  while sisa > 0 do
    local s = math.min(step, sisa)
    local kBest, sk, vk = nil, -math.huge, nil
    for k, a in pairs(M.ATTR) do
      local t = table.clone(add)
      t[a.stat] = (t[a.stat] or 0) + a.per * s
      local x, v = evalAdd(t)
      if x > sk then kBest, sk, vk = k, x, v end
    end
    if not kBest then break end
    local a = M.ATTR[kBest]
    add[a.stat] = (add[a.stat] or 0) + a.per * s
    alloc[kBest] += s
    best, vBest = sk, vk
    sisa -= s
    n += 1
    if n % (HP and 2 or 8) == 0 then task.wait() end
  end
  return alloc, vBest, best, basis
end
local function addDari(M, h)
  local add = table.clone(h.basis or {})
  for k, n in pairs(h.alloc or {}) do local a = M.ATTR[k] if a then add[a.stat] = (add[a.stat] or 0) + a.per * n end end
  return add
end

local function hitungMode(M, kombinasi, mode)
  -- urutkan gear menurut skor mode (tanpa atribut), lalu optimalkan poin atribut di 8 teratas
  local daftar = {}
  for _, v in ipairs(kombinasi) do
    local rd, rb, re = rel(M, v)
    table.insert(daftar, { v = v, s = skorMode(mode, rd, rb, re) })
  end
  table.sort(daftar, function(a, b) return a.s > b.s end)
  local terbaik
  for i = 1, math.min(HP and 4 or 8, #daftar) do
    local alloc, v, s, basis = bagiPoin(M, daftar[i].v.list, mode)
    if not terbaik or s > terbaik.s then terbaik = { list = daftar[i].v.list, alloc = alloc, v = v, s = s, basis = basis } end
  end
  if not terbaik then return nil end
  -- reset atribut berbayar? hanya disarankan bila untungnya >= 3%
  do
    local vKini = M.nilai(M.sheetOf(terbaik.list))
    local sKini = skorMode(mode, rel(M, vKini))
    if (num(M.respecCost) or 0) > 0 and terbaik.basis and next(terbaik.basis) and terbaik.s / sKini < 1.03 then
      terbaik.alloc, terbaik.basis, terbaik.v, terbaik.s = table.clone(M.attrNow), {}, vKini, sKini
      terbaik.tanpaReset = true
    end
  end
  -- form terbaik untuk mode ini
  local FD, FT = Rules and Rules.FORM_DMGK or {}, Rules and Rules.FORM_TAKENK or {}
  local fdCur, ftCur = rata(FD[M.form]), rata(FT[M.form])
  local rd, rb, re = rel(M, terbaik.v)
  local forms = {}
  local kandForm = {}
  for f in pairs(M.unlocked) do
    local df = Data and Data.Forms and Data.Forms[f]
    if f == M.form or (df and df.kit == M.KIT) then kandForm[f] = true end
  end
  if M.form then kandForm[M.form] = true end
  for f in pairs(kandForm) do
    local fd, ft = rata(FD[f]) / fdCur, ftCur / rata(FT[f])
    table.insert(forms, { id = f, rd = rd * fd, rb = rb * fd, re = re * ft, s = skorMode(mode, rd * fd, rb * fd, re * ft), dk = rata(FD[f]), tk = rata(FT[f]) })
  end
  table.sort(forms, function(a, b) return a.s > b.s end)
  -- penempatan slot: item yang sudah terpasang tetap di slotnya
  local slotOf, accBaru, dipakai = {}, {}, {}
  for _, it in ipairs(terbaik.list) do
    local b = Items.DEFS[it.id]
    if b.slot == "acc" then
      local cur = tostring(it.loc):match("^equip:(acc%d)$")
      if cur then slotOf[cur] = it; dipakai[cur] = true else table.insert(accBaru, it) end
    else
      slotOf[b.slot] = it
    end
  end
  for _, s in ipairs({ "acc1", "acc2" }) do
    if not dipakai[s] and #accBaru > 0 then slotOf[s] = table.remove(accBaru, 1) end
  end
  local ganti = 0
  local lama = {}
  for _, it in ipairs(M.equipped) do local s = tostring(it.loc):match("^equip:(%w+)$") if s then lama[s] = it end end
  for _, s in ipairs(SLOT_URUT) do
    local it = slotOf[s]
    if it and tostring(it.loc) ~= "equip:" .. s then ganti += 1 end
  end
  -- kontribusi tiap item (berapa skor turun kalau item dilepas)
  local kontribusi = {}
  for s, it in pairs(slotOf) do
    local tanpa = {}
    for _, x in ipairs(terbaik.list) do if x ~= it then table.insert(tanpa, x) end end
    local ok, v = pcall(function() return M.nilai(M.sheetOf(tanpa)) end)
    if ok then
      local a, b2, c = rel(M, v)
      local base = skorMode(mode, rel(M, M.nilai(M.sheetOf(terbaik.list))))
      kontribusi[s] = (1 - skorMode(mode, a, b2, c) / base) * 100
    end
  end
  -- prioritas upgrade stat: kenaikan skor per +1 tiap stat
  local g0 = terbaik.v.g
  local base = terbaik.s
  local UJI = { { "crit", 1, "Crit", "%" }, { "critDmg", 5, "Crit Dmg", "%" }, { "perfect", 1, "Perfect", "%" },
    { "pen", 1, "Pen", "%" }, { "patk", 1, "Phys Atk", "%" }, { "atkRaw", 10, "Atk", "" }, { "boss", 1, "Boss Dmg", "%" },
    { "hpPct", 1, "HP", "%" }, { "def", 5, "Def", "" }, { "guard", 1, "Guard", "%" } }
  local addAttr = {}
  addAttr = addDari(M, terbaik)
  -- berapa yang didapat hanya dari pembagian ulang atribut (gear sama)
  local skAttrKini = skorMode(mode, rel(M, M.nilai(M.sheetOf(terbaik.list))))
  local attrGain = (terbaik.s / skAttrKini - 1) * 100
  local saran = {}
  for _, u in ipairs(UJI) do
    local t = table.clone(addAttr)
    t[u[1]] = (t[u[1]] or 0) + u[2]
    local ok, v = pcall(function() return M.nilai(M.sheetOf(terbaik.list, t)) end)
    if ok then
      local a, b2, c = rel(M, v)
      local naik = (skorMode(mode, a, b2, c) / base - 1) * 100
      local cap = Items.CAPS and Items.CAPS[u[1]]
      table.insert(saran, { nama = u[3], unit = "+" .. u[2] .. u[4], naik = naik, nilai = g0[u[1]] or 0, cap = cap })
    end
  end
  table.sort(saran, function(a, b) return a.naik > b.naik end)
  -- kelebihan / kekurangan
  local r, g = terbaik.v.r, terbaik.v.g
  local plus, minus = {}, {}
  if (g.perfect or 0) >= 20 then table.insert(plus, string.format("Perfect +%.0f%%: pengali damage murni karena semua ketukan perfect", g.perfect)) end
  if (r.critDmg or 0) >= 220 then table.insert(plus, string.format("Crit Dmg %.0f%% sudah tinggi", r.critDmg)) end
  if (r.dr or 0) >= 50 then table.insert(plus, string.format("DR %.0f%%: damage fisik yang masuk banyak terpotong", r.dr)) end
  if (r.crit or 0) < 80 then table.insert(minus, string.format("Crit baru %.0f%% (batas 95%%): peningkatan termurah", r.crit or 0)) end
  if (g.pen or 0) < 40 then table.insert(minus, string.format("Pen %.0f%% (batas 40%%)", g.pen or 0)) end
  if (g.guard or 0) < 20 then table.insert(minus, string.format("Guard %.0f%% (batas 40%%): sedikit perlindungan dari unblockable", g.guard or 0)) end
  if (g.boss or 0) < 5 then table.insert(minus, "Hampir tidak ada Boss Dmg") end
  return {
    mode = mode, slotOf = slotOf, lama = lama, ganti = ganti, alloc = terbaik.alloc, basis = terbaik.basis, respec = cfg.Respec ~= false and not terbaik.tanpaReset,
    attrNow = M.attrNow, total = M.total, free = M.free, attrGain = attrGain, respecCost = M.respecCost,
    rd = rd, rb = rb, re = re, forms = forms, formKini = M.form, kontribusi = kontribusi, saran = saran,
    plus = plus, minus = minus, r = r, g = g,
  }
end


--------------------------------------------------------------------- 10d2. POHON BAKAT (aturan resmi Items.canTalent)
local function bakatNyala(set)
  local o, n = {}, 0
  for id, v in pairs(set or {}) do if (tonumber(v) or (v == true and 1) or 0) > 0 then o[id] = true; n += 1 end end
  return o, n
end
local function statBakat(set)
  local T, s = Items.TALENTS or {}, {}
  for id in pairs(set) do local t = T[id] if t then for k, v in pairs(t.stats or {}) do s[k] = (s[k] or 0) + v end end end
  return s
end
-- kosong=true: rencana untuk pohon yang dikosongkan (sesudah reset)
cariBakat = function(M, h, kosong)
  local T = Items.TALENTS
  if not (T and M and h) then return nil end
  local poin = (Items.talentPoints and Items.talentPoints(M.LV)) or num(M.camp.talentPts) or 0
  local kini, nKini = bakatNyala(M.camp.talents)
  local mulai = kosong and {} or table.clone(kini)
  -- canTalent: bintang boleh dinyalakan bila root, atau salah satu links-nya menyala
  local balik = {}
  for id, t in pairs(T) do for _, l in pairs(t.links or {}) do balik[l] = balik[l] or {}; table.insert(balik[l], id) end end
  local list0 = {}
  for _, sl in ipairs(SLOT_URUT) do if h.slotOf[sl] then table.insert(list0, h.slotOf[sl]) end end
  local add0 = addDari(M, h)
  for k, v in pairs(statBakat(kini)) do add0[k] = (add0[k] or 0) - v end   -- bakat sekarang sudah ada di data server
  local gm = M.mentah(list0)
  local function skor(set)
    local add = table.clone(add0)
    for k, v in pairs(statBakat(set)) do add[k] = (add[k] or 0) + v end
    return skorMode(h.mode, rel(M, M.nilai(M.tutup(gm, add))))
  end
  local function cabang(set, br) local n = 0 for id in pairs(set) do if T[id].branch == br then n += 1 end end return n end
  local function hitung(set) local n = 0 for _ in pairs(set) do n += 1 end return n end
  local function langkah(set, sisa, saring)
    local dist, prev, antri = {}, {}, {}
    for id, t in pairs(T) do
      if not set[id] then
        local bisa = t.root == true
        if not bisa then for _, l in pairs(t.links or {}) do if set[l] then bisa = true break end end end
        if bisa then dist[id] = 1; table.insert(antri, id) end
      end
    end
    local i = 1
    while antri[i] do
      local u = antri[i]; i += 1
      if dist[u] < math.min(sisa, 5) then
        for _, v in ipairs(balik[u] or {}) do
          if not set[v] and not dist[v] then dist[v] = dist[u] + 1; prev[v] = u; table.insert(antri, v) end
        end
      end
    end
    local sk0 = skor(set)
    local best, bestPath, evals = nil, nil, 0
    for id, d in pairs(dist) do
      if d <= sisa and (not saring or saring(id)) then
        local path, u = {}, id
        while u do table.insert(path, 1, u); u = prev[u] end
        local coba, ok = table.clone(set), true
        for _, p in ipairs(path) do
          if T[p].need and cabang(coba, T[p].branch) < T[p].need then ok = false break end
          coba[p] = true
        end
        if ok then
          local g = (skor(coba) - sk0) / #path
          evals += 1
          if not best or g > best then best, bestPath = g, path end
        end
      end
    end
    return bestPath
  end
  local KS = {}
  for id, t in pairs(T) do if t.kind == "keystone" then table.insert(KS, id) end end
  table.sort(KS)
  local terbaik
  for mask = 0, 2 ^ #KS - 1 do
    local set, urut = table.clone(mulai), {}
    local sisa = poin - hitung(set)
    local function pasang(path) for _, p in ipairs(path) do set[p] = true; table.insert(urut, p) end sisa -= #path end
    local gagal = false
    for i, ks in ipairs(KS) do
      if bit32.band(mask, 2 ^ (i - 1)) ~= 0 and not set[ks] then
        local br, need = T[ks].branch, T[ks].need or 0
        while sisa > 0 and cabang(set, br) < need do
          local pth = langkah(set, sisa, function(id) return T[id].branch == br and T[id].kind ~= "keystone" end)
          if not pth then break end
          pasang(pth)
          task.wait()
        end
        local pth = sisa > 0 and langkah(set, sisa, function(id) return id == ks end)
        if not pth then gagal = true break end
        pasang(pth)
      end
    end
    if not gagal then
      while sisa > 0 do
        local pth = langkah(set, sisa, nil)
        if not pth then break end
        pasang(pth)
        task.wait()
      end
      local s = skor(set)
      if not terbaik or s > terbaik.s then terbaik = { s = s, set = set, urut = urut } end
    end
  end
  if not terbaik then return nil end
  local sKini = skor(kini)
  local per = {}
  for id in pairs(terbaik.set) do local b = T[id].branch per[b] = (per[b] or 0) + 1 end
  local ks = {}
  for _, id in ipairs(KS) do if terbaik.set[id] then table.insert(ks, T[id].name or id) end end
  local beda = 0
  for id in pairs(terbaik.set) do if not kini[id] then beda += 1 end end
  for id in pairs(kini) do if not terbaik.set[id] then beda += 1 end end
  return { set = terbaik.set, urut = terbaik.urut, s = terbaik.s, naik = (terbaik.s / sKini - 1) * 100, poin = poin,
    dipakai = hitung(terbaik.set), kini = nKini, bebas = poin - nKini, perCabang = per, keystone = ks, kosong = kosong, beda = beda }
end

-- ambil data camp penuh (perintah yang sama dengan game)
local hitungBakat
local function ambilCamp(batas)
  local lama = build.camp
  build.campBaru = nil
  pcall(function() CmdRemote:FireServer({ t = "camp", op = "cvFull" }) end)
  local t0 = os.clock()
  while os.clock() - t0 < (batas or 5) do
    if build.campBaru then return build.campBaru end
    task.wait(0.1)
  end
  return lama
end

-- rencana bakat: lanjut dari pohon sekarang; bila reset (atribut) direncanakan / lebih baik >3%, rencana dari kosong
local cacheBakat = {}
function hitungBakat(M, h)
  -- kunci cache: bakat + gear (uid/plus/gem) + atribut + mode + level
  local k = {}
  local tb = {}
  for id, v in pairs(M.camp.talents or {}) do if (tonumber(v) or 0) > 0 then table.insert(tb, id) end end
  table.sort(tb)
  table.insert(k, table.concat(tb, ","))
  for _, sl in ipairs(SLOT_URUT) do
    local it = h.slotOf[sl]
    if it then table.insert(k, tostring(it.uid) .. "+" .. tostring(it.plus or 0) .. "[" .. table.concat(it.roll and it.roll.gems or {}, ",") .. "]") end
  end
  for _, a in ipairs({ "mig", "vit", "res", "int", "spi" }) do table.insert(k, a .. tostring(h.alloc and h.alloc[a] or 0)) end
  table.insert(k, tostring(h.mode) .. tostring(M.LV) .. tostring(h.respec) .. tostring((build.emas or 0) >= (num(M.respecCost) or 0)))
  local kunci = table.concat(k, "|")
  if cacheBakat.kunci == kunci and cacheBakat.hasil then
    h.bakat = cacheBakat.hasil
    if cacheBakat.respecBakat then h.respec = true; h.respecBakat = true end
    return
  end
  local okL, lanjut = pcall(cariBakat, M, h, false)
  -- rencana dari pohon kosong hanya dihitung bila reset memang mungkin
  local bisaReset = cfg.Respec ~= false and (h.respec or (num(M.respecCost) or 0) <= (build.emas or 0))
  local okP, penuh = true, nil
  if bisaReset then okP, penuh = pcall(cariBakat, M, h, true) end
  lanjut = okL and lanjut or nil
  penuh = okP and penuh or nil
  if not okL then log("bakat: " .. tostring(lanjut)) end
  if penuh and cfg.Respec ~= false and (h.respec or (lanjut and penuh.s > lanjut.s * 1.03 and (num(M.respecCost) or 0) <= (build.emas or 0))) then
    if not h.respec then h.respec = true; h.respecBakat = true end
    h.bakat = penuh
  else
    h.bakat = lanjut or penuh
  end
  cacheBakat = { kunci = kunci, hasil = h.bakat, respecBakat = h.respecBakat }
end
local function sidikCamp(c)
  local t = {}
  for _, it in pairs(c.items or {}) do
    local d = Items.DEFS and Items.DEFS[it.id]
    if d and d.slot then
      local g = ""
      pcall(function() g = table.concat(it.roll and it.roll.gems or {}, ",") end)
      table.insert(t, tostring(it.uid) .. "@" .. tostring(it.loc) .. "+" .. tostring(it.plus or 0) .. "[" .. g .. "]")
    end
  end
  table.sort(t)
  local a, tb = {}, {}
  for k, v in pairs(c.attr or {}) do table.insert(a, tostring(k) .. tostring(v)) end
  for k, v in pairs(c.talents or {}) do if (tonumber(v) or 0) > 0 then table.insert(tb, tostring(k)) end end
  table.sort(a); table.sort(tb)
  local sk = ""
  pcall(function() sk = HttpService:JSONEncode({ c.sockets, c.supports }) end)
  return table.concat({ table.concat(t, ";"), table.concat(a, ","), table.concat(tb, ","), tostring(c.level), tostring(c.kit),
    tostring(c.form), tostring(c.attrPts), tostring(c.talentPts), tostring(cfg.BuildMode), tostring(cfg.Respec), sk,
    tostring(type(c.eclipse) == "table" and c.eclipse.best or 0) }, "|")   -- clear Eclipse terbaik = batas Eclipse semua gear
end
-- level upgrade maksimal resmi: senjata forge s/d FORGE_MAX, lainnya temper s/d MAX_PLUS (mirrored tidak bisa ditempa)
local function plusMaks(it)
  local d = Items.DEFS[it.id]
  if not d then return tonumber(it.plus) or 0 end
  if d.slot == "weapon" then return Items.FORGE_MAX or 10 end
  if it.mirrored then return tonumber(it.plus) or 0 end
  return Items.MAX_PLUS or 3
end
local function versiMaks(it)
  local mx = plusMaks(it)
  if (tonumber(it.plus) or 0) >= mx then return it end
  local c = table.clone(it)
  c.plus = mx
  return c
end
-- bandingkan secara adil: build terbaik dengan SEMUA gear-nya di level maksimal vs build yang sama
-- dengan satu gear diganti kandidat (juga di level maksimal). Atribut & bakat rencana ikut dihitung.
local function cariPotensi(M, h)
  local out = {}
  if not (M and h and h.slotOf) then return out end
  local add = addDari(M, h)
  local dasar = {}
  for _, sl in ipairs(SLOT_URUT) do if h.slotOf[sl] then dasar[sl] = versiMaks(h.slotOf[sl]) end end
  local function nilaiDari(map)
    local list = {}
    for _, sl in ipairs(SLOT_URUT) do if map[sl] then table.insert(list, map[sl]) end end
    local ok, v = pcall(function() return M.nilai(M.sheetOf(list, add)) end)
    return ok and v or nil
  end
  local v0 = nilaiDari(dasar)
  if not v0 then return out end
  local dipakai = {}
  for _, it in pairs(h.slotOf) do dipakai[it] = true end
  local n = 0
  for sl, daftar in pairs(M.slot) do
    local slots = sl == "acc" and { "acc1", "acc2" } or { sl }
    for _, it in ipairs(daftar) do
      local mx = plusMaks(it)
      if not dipakai[it] and (tonumber(it.plus) or 0) < mx then
        local itM = versiMaks(it)
        local terbaik = nil
        for _, s2 in ipairs(slots) do
          local map = table.clone(dasar)
          map[s2] = itM
          local v = nilaiDari(map)
          if v then
            local per = {}
            for _, m in ipairs(SEMUA_MODE) do per[m] = skorMode(m, v.dmg / v0.dmg, v.bos / v0.bos, v.ehp / v0.ehp) / skorMode(m, 1, 1, 1) end
            if not terbaik or per[cfg.BuildMode] > terbaik.per[cfg.BuildMode] then terbaik = { per = per, slot = s2, ganti = h.slotOf[s2] } end
          end
        end
        if terbaik then
          local naik = terbaik.per[cfg.BuildMode]
          local lain = false
          for _, m in ipairs(SEMUA_MODE) do if m ~= cfg.BuildMode and terbaik.per[m] > 1.005 then lain = true end end
          if naik > 1.005 or (cfg.LindungiModeLain and lain) then
            table.insert(out, { it = it, uid = it.uid, slot = terbaik.slot, ganti = terbaik.ganti, naik = (naik - 1) * 100,
              plus = tonumber(it.plus) or 0, maks = mx, modeIni = naik > 1.005, per = terbaik.per })
          end
        end
      end
      n += 1
      if n % (HP and 6 or 30) == 0 then task.wait() end
    end
  end
  table.sort(out, function(a, b) return a.naik > b.naik end)
  return out
end

cariBuild = function(campSiap, paksa)
  if build.jalan then return end
  if not (Items and Items.total and Items.rawSheet and CmdRemote) then build.status = "Modul Items tidak tersedia." return end
  build.jalan = true
  build.status = "Mengambil inventaris..."
  local sama = false
  local ok, err = pcall(function()
    local camp = campSiap or ambilCamp(5)
    if not (camp and camp.items and camp.gear) then
      local okC, c = pcall(function() return HttpService:JSONDecode(fs.baca("AutoKK/camp_cache.json") or "") end)
      if okC and type(c) == "table" and c.items and c.gear then camp = c; build.dariCache = true end
    else build.dariCache = false end
    assert(camp and camp.items and camp.gear, "Data inventaris belum datang. Buka menu kemah lalu coba lagi.")
    -- inventaris sama dengan perhitungan terakhir: tidak perlu dihitung ulang (hemat CPU di HP)
    local sig = sidikCamp(camp)
    if not paksa and build.hasil and build.model and sig == build.sig then
      sama = true
      build.model.camp = camp
      build.status = string.format("%d kombinasi dicek · tidak ada perubahan · %s", build.hasil.jumlah or 0, os.date("%H:%M"))
      return
    end
    build.sig = nil
    build.status = "Menghitung semua kombinasi..."
    local M = buatModel(camp)
    M.kombinasi = semuaKombinasi(M)
    build.model = M
    build.status = "Membagi poin atribut..."
    local h = hitungMode(M, M.kombinasi, cfg.BuildMode)
    assert(h, "Tidak ada kombinasi gear yang bisa dihitung.")
    h.jumlah = #M.kombinasi
    build.status = "Menyusun pohon bakat..."
    build.versi += 1
    hitungBakat(M, h)
    local okS, sp = pcall(cariSupport, camp)
    build.support = okS and sp or nil
    if not okS then log("support: " .. tostring(sp)) end
    build.hasil = h
    build.status = "Menilai potensi upgrade..."
    local okP, pot = pcall(cariPotensi, M, h)
    build.potensi = okP and pot or {}
    build.potensiUid = {}
    for _, p in ipairs(build.potensi) do if p.uid and p.modeIni then build.potensiUid[p.uid] = true end end
    if not okP then log("potensi: " .. tostring(pot)) end
    build.upgrade = (h.ganti > 0) or (h.attrGain or 0) > 2
    build.status = string.format("%d kombinasi dicek · %s", #M.kombinasi, os.date("%H:%M"))
    build.sig = sig
    build.versi += 1
    log(string.format("build: mode %s dmg x%.2f tahan x%.2f ganti %d", h.mode, h.rd, h.re, h.ganti))
  end)
  if not ok then build.status = "Gagal: " .. tostring(err):gsub("^.-:%d+: ", "") build.versi += 1 end
  build.jalan = false
  build.tLast = os.clock()
  return sama
end
-- ganti mode: pakai kombinasi yang sudah dihitung (cepat)
local function pasangBilaPerlu()
  if not (cfg.AutoPasang and build.hasil and (build.hasil.ganti or 0) > 0) then return end
  if build.jalan or build.jualJalan or build.upJalan then return end
  if os.clock() - (build.tPasangAuto or -99) < 60 then return end
  build.tPasangAuto = os.clock()
  log("auto pasang: " .. build.hasil.ganti .. " gear (mode " .. tostring(cfg.BuildMode) .. ")")
  pasangGear()
end
build.pasangBilaPerlu = pasangBilaPerlu
hitungUlangMode = function()
  -- kandidat gear dipangkas per mode: ganti mode = hitung penuh, lalu pasang (Auto Pasang) termasuk dari brankas
  build.sig = nil
  task.spawn(function()
    cariBuild(nil, true)
    build.tPasangAuto = nil
    pasangBilaPerlu()
  end)
end

local function tungguNotice(t)
  local t0 = os.clock()
  while os.clock() - t0 < t do task.wait(0.1) end
  local n = build.notice
  build.notice = nil
  return n
end

pasangGear = function()
  local h = build.hasil
  if not h or build.jalan then return end
  build.jalan = true
  local gagal = {}
  local ok, err = pcall(function()
    for _, s in ipairs(SLOT_URUT) do
      local it = h.slotOf[s]
      if it and tostring(it.loc) ~= "equip:" .. s then
        build.status = "Memasang " .. namaItem(it) .. "..."
        build.versi += 1
        build.notice = nil
        if tostring(it.loc) ~= "bag" then
          CmdRemote:FireServer({ t = "camp", op = "stash", uid = it.uid, to = "bag" })
          local n = tungguNotice(0.7)
          if n then table.insert(gagal, namaItem(it) .. ": " .. n) end
        end
        CmdRemote:FireServer({ t = "camp", op = "equip", uid = it.uid, slot = s })
        local n = tungguNotice(0.7)
        if n then table.insert(gagal, namaItem(it) .. ": " .. n) end
      end
    end
  end)
  build.jalan = false
  build.tLast = os.clock()
  local camp = ambilCamp(5)
  -- cek hasil
  local salah = 0
  if camp and camp.items then
    local loc = {}
    for _, it in pairs(camp.items) do loc[it.uid] = it.loc end
    for s, it in pairs(h.slotOf) do if loc[it.uid] ~= "equip:" .. s then salah += 1 end end
  end
  cariBuild(camp)
  if not ok then build.pesan = "Gagal memasang: " .. tostring(err)
  elseif salah == 0 then build.pesan = "Gear terpasang." .. (#gagal > 0 and (" Catatan: " .. gagal[1]) or "")
    if cfg.AutoUpgrade and upgradeGear then task.spawn(upgradeGear) end
  else build.pesan = string.format("%d item belum terpasang. %s", salah, gagal[1] or "Coba lagi di kemah (home).") end
  build.versi += 1
end

-- tombol game hanya mengirim +1 / +5 per kali -> kirim bertahap. Bila semua poin sudah terpakai: reset (respec) dulu.
local function jumlahAttr(c) local t = 0 for _, v in pairs(c and c.attr or {}) do if type(v) == "number" then t += v end end return t end
-- (dideklarasikan di depan blok) local aturBakat
bagiAtribut = function()
  local h = build.hasil
  if not h or build.jalan then return end
  build.jalan = true
  build.pesan = nil
  local catatan, terkirim = nil, 0
  local ok, err = pcall(function()
    local camp = ambilCamp(4)
    assert(camp and camp.attr, "Data karakter tidak datang.")
    local total = num(camp.attrPts) or 0
    local bebas = total - jumlahAttr(camp)
    local target = h.alloc
    if h.respec then
      -- sudah sesuai? tidak perlu reset
      local sama = true
      for k, n in pairs(target) do if (camp.attr[k] or 0) ~= n then sama = false end end
      for k, n in pairs(camp.attr) do if (target[k] or 0) ~= n and type(n) == "number" and n > 0 then sama = false end end
      if sama and not h.respecBakat then build.pesan = "Atribut sudah optimal." return end
      if bebas < total then
        build.status = "Reset atribut (respec)..."
        build.versi += 1
        build.notice = nil
        CmdRemote:FireServer({ t = "camp", op = "respec" })
        task.wait(1.2)
        catatan = build.notice
        camp = ambilCamp(4)
        bebas = total - jumlahAttr(camp)
        assert(bebas > 0, "Reset ditolak game" .. (catatan and (": " .. catatan) or "."))
      end
    end
    for _, k in ipairs({ "mig", "vit", "res", "int", "spi" }) do
      local n = (target[k] or 0) - (h.respec and 0 or 0)
      if not h.respec then n = math.min(n, bebas) end
      while n > 0 and bebas > 0 do
        local st = (n >= 5 and bebas >= 5) and 5 or 1
        build.notice = nil
        CmdRemote:FireServer({ t = "camp", op = "attr", add = { [k] = st } })
        build.status = string.format("Membagi %s +%d (sisa %d)...", string.upper(k), st, n - st)
        build.versi += 1
        task.wait(0.35)
        if build.notice and build.notice:lower():find("not enough") then catatan = build.notice; bebas = 0 break end
        n -= st; bebas -= st; terkirim += st
      end
    end
  end)
  build.jalan = false
  build.tLast = os.clock()
  local camp = ambilCamp(5)
  cariBuild(camp)
  if not ok then build.pesan = "Gagal: " .. tostring(err):gsub("^.-:%d+: ", "")
  elseif not build.pesan or build.pesan == "" or terkirim > 0 then
    local t = {}
    for _, k in ipairs({ "mig", "vit", "res", "int", "spi" }) do local v = camp and camp.attr and camp.attr[k] if v and v > 0 then table.insert(t, string.upper(k) .. " " .. v) end end
    build.pesan = string.format("Atribut sekarang: %s%s", table.concat(t, " · "), catatan and (" (" .. catatan .. ")") or "")
  end
  build.versi += 1
  -- reset juga mengosongkan pohon bakat: susun ulang langsung
  if ok and camp and camp.talents then
    local _, n = bakatNyala(camp.talents)
    local poin = (Items.talentPoints and Items.talentPoints(camp.level)) or 0
    if n < poin then aturBakat() end
  end
end

-- nyalakan bintang sesuai rencana (perintah sama dengan tombol STAR di game: {op='talent', id})
aturBakat = function()
  if build.bakatJalan then return end
  build.bakatJalan = true
  local nyala, catatan = 0, nil
  local ok, err = pcall(function()
    local camp = ambilCamp(4)
    assert(camp and camp.gear, "Data karakter tidak datang.")
    local tunggu = 0
    while build.jalan and tunggu < 30 do task.wait(0.5); tunggu += 1 end
    cariBuild(camp)
    local h = build.hasil
    local b = h and h.bakat
    assert(b, "Rencana bakat tidak bisa dihitung.")
    local kini = bakatNyala(camp.talents)
    if b.kosong and next(kini) then
      -- rencana butuh pohon kosong, tapi reset belum dilakukan: tambah saja dari pohon sekarang
      local okL, l = pcall(cariBakat, build.model, h, false)
      b = okL and l or b
    end
    for _, id in ipairs(b.urut) do
      if not kini[id] then
        build.notice = nil
        CmdRemote:FireServer({ t = "camp", op = "talent", id = id })
        build.status = string.format("Menyalakan bintang %s (%d/%d)...", tostring(Items.TALENTS[id].name or id), nyala + 1, #b.urut)
        build.versi += 1
        local t0 = os.clock()
        while os.clock() - t0 < 1.5 and not build.notice do task.wait(0.05) end
        local n = tostring(build.notice or ""):lower()
        if n:find("lit") then nyala += 1; kini[id] = true
        elseif n ~= "" then catatan = build.notice break
        else catatan = "tidak ada jawaban dari game" break end
        task.wait(0.15)
      end
    end
  end)
  build.bakatJalan = false
  build.tLast = os.clock()
  cariBuild(ambilCamp(5))
  build.pesanBakat = ok and string.format("Bakat: %d bintang dinyalakan.%s", nyala, catatan and (" Berhenti: " .. catatan) or "")
    or ("Bakat gagal: " .. tostring(err):gsub("^.-:%d+: ", ""))
  log(build.pesanBakat)
  build.versi += 1
end


--------------------------------------------------------------------- UPGRADE & GEM (perintah sama dengan menu Enchant game)
-- forge {uid, req} senjata s/d FORGE_MAX (gagal = level tetap) · temper {uid} lainnya s/d MAX_PLUS
-- gemMerge {gem} 3 sejenis -> 1 tingkat lebih tinggi · gemTake {uid, at} · gemSet {uid, gem}
local function tierGem(id) return tonumber(tostring(id):match("_(%d+)$")) or 0 end
local function jenisGem(id) return tostring(id):match("^gem_(%a+)_%d+$") end
local function kirimTunggu(pesan, batas)
  build.notice = nil
  pcall(function() CmdRemote:FireServer(pesan) end)
  local t0 = os.clock()
  while os.clock() - t0 < (batas or 2) and not build.notice do task.wait(0.05) end
  task.wait(0.15)
  return build.notice
end
local function cariUid(camp, uid) for _, it in pairs(camp.items) do if it.uid == uid then return it end end end
upgradeGear = function()
  if build.upJalan then return end
  build.upJalan = true
  local catat, pakaiGold = {}, 0
  local function status(t) build.status = t; build.versi += 1 end
  local ok, err = pcall(function()
    local camp = ambilCamp(4)
    assert(camp and camp.items, "Data karakter tidak datang.")
    local gold0 = num(camp.gold) or 0
    local batas = gold0 * (cfg.BudgetUpgrade or 0.3)
    local function emas(c) return num(c and c.gold) or gold0 end
    -- 1) plus: forge senjata / temper lainnya sampai maksimal
    local uids = {}
    for _, it in pairs(camp.items) do if tostring(it.loc):sub(1, 6) == "equip:" then table.insert(uids, it.uid) end end
    local potensiN = 0
    if cfg.UpgradePotensi ~= false and type(build.potensi) == "table" then
      local perSlot = {}
      for _, p in ipairs(build.potensi) do
        if p.modeIni and p.naik >= 1 and not perSlot[p.slot] and cariUid(camp, p.uid) then
          perSlot[p.slot] = true
          table.insert(uids, p.uid); potensiN += 1
          table.insert(catat, string.format("potensi %s +%d->+%d (+%.1f%%)", namaItem(p.it), p.plus, p.maks, p.naik))
        end
      end
    end
    for _, uid in ipairs(uids) do
      local gagalBeruntun = 0
      for _ = 1, 40 do
        local it = cariUid(camp, uid)
        if not it then break end
        -- gear potensi bisa tersimpan di gudang (titipGudang): keluarkan ke tas dulu supaya bisa ditempa
        if tostring(it.loc) == "vault" then
          kirimTunggu({ t = "camp", op = "stash", uid = uid, to = "bag" }, 1.5)
          camp = ambilCamp(3)
          it = cariUid(camp, uid)
          if not it or tostring(it.loc) == "vault" then table.insert(catat, "tas penuh: " .. tostring(uid)) break end
        end
        local plus = it.plus or 0
        -- forgeable() memeriksa definisi item (slot/stats), bukan item di tas (tanpa field slot)
        local okF, bisaF = pcall(Items.forgeable, Items.DEFS[it.id])
        local op
        if okF and bisaF then op = "forge"
        elseif not (Items.DEFS[it.id] and Items.DEFS[it.id].slot == "weapon") and plus < (Items.MAX_PLUS or 3) and not it.mirrored then op = "temper"
        else break end
        if gold0 - emas(camp) >= batas then table.insert(catat, "anggaran habis") break end
        status(string.format("%s %s +%d...", op == "forge" and "Forge" or "Temper", namaItem(it), plus))
        local g1 = emas(camp)
        local pesan = { t = "camp", op = op, uid = uid }
        if op == "forge" then pesan.req = game:GetService("HttpService"):GenerateGUID(false) end
        local n = kirimTunggu(pesan, op == "forge" and 4.5 or 2)
        camp = ambilCamp(3)
        local baru = cariUid(camp, uid)
        local naik = baru and (baru.plus or 0) > plus
        if naik then gagalBeruntun = 0
        elseif emas(camp) < g1 then gagalBeruntun += 1   -- forge gagal: biaya hilang, level tetap
          if gagalBeruntun >= 15 then table.insert(catat, "forge gagal 15x beruntun") break end
        else if n then table.insert(catat, namaItem(it) .. ": " .. n) end break end   -- ditolak (bahan/gold kurang)
      end
    end
    -- kandidat potensi sudah dinaikkan: build dihitung ulang supaya gear itu langsung masuk perbandingan
    if potensiN > 0 then
      build.sig = nil
      task.defer(function()
        task.wait(1)
        local hs = cariBuild(ambilCamp(5), true)
        if cfg.AutoPasang and build.hasil and build.hasil.ganti > 0 then pasangGear() end
      end)
    end
    -- 2) gem
    local M0 = buatModel(camp)
    local function skorList(M, list) return skorMode(cfg.BuildMode, rel(M, M.nilai(M.sheetOf(list)))) end
    -- jenis gem yang berguna untuk build ini (stat-nya menaikkan skor)
    local berguna = {}
    do
      local base = skorList(M0, M0.equipped)
      for jenis, g in pairs(Items.GEMS or {}) do
        local add = { [g.stat] = 3 }
        local okS, v = pcall(function() return skorMode(cfg.BuildMode, rel(M0, M0.nilai(M0.sheetOf(M0.equipped, add)))) end)
        berguna[jenis] = okS and v > base * 1.0005
      end
    end
    local function stokGem(c)
      local st = {}
      for _, it in pairs(c.items) do if jenisGem(it.id) and it.loc == "bag" then st[it.id] = (st[it.id] or 0) + (it.q or 1) end end
      return st
    end
    -- 2a) gem terpasang dinaikkan tingkatnya bila ada 2 kembaran di tas (lepas -> gabung 3 -> pasang lagi)
    for _, it in pairs(camp.items) do
      if tostring(it.loc):sub(1, 6) == "equip:" and it.roll and type(it.roll.gems) == "table" then
        for j = #it.roll.gems, 1, -1 do
          local g = it.roll.gems[j]
          local st = stokGem(camp)
          if tierGem(g) < 5 and (st[g] or 0) >= 2 and gold0 - emas(camp) < batas then
            status("Naikkan gem " .. g .. "...")
            kirimTunggu({ t = "camp", op = "gemTake", uid = it.uid, at = j }, 2)
            kirimTunggu({ t = "camp", op = "gemMerge", gem = g }, 2)
            camp = ambilCamp(3)
          end
        end
      end
    end
    -- 2b) gabung gem berguna di tas dari tingkat terendah
    for t = 1, 4 do
      local st = stokGem(camp)
      for id, q in pairs(st) do
        local jenis = jenisGem(id)
        if tierGem(id) == t and berguna[jenis] then
          local k = math.floor(q / 3)
          for _ = 1, k do
            if gold0 - emas(camp) >= batas then break end
            status("Gabung 3× " .. id .. "...")
            kirimTunggu({ t = "camp", op = "gemMerge", gem = id }, 2)
          end
          if k > 0 then camp = ambilCamp(3) end
        end
      end
    end
    -- 2c) isi tiap soket dengan gem terbaik (termasuk gem dari item lama di tas)
    for _ = 1, 16 do
      local M = buatModel(camp)
      local list = M.equipped
      local base = skorList(M, list)
      local pool = stokGem(camp)
      local sumber = {}   -- gem yang masih menempel di item lama (di tas)
      for _, it in pairs(camp.items) do
        if it.loc == "bag" and it.roll and type(it.roll.gems) == "table" then
          for j, g in ipairs(it.roll.gems) do
            if not sumber[g] then sumber[g] = { uid = it.uid, at = j }; pool[g] = (pool[g] or 0) + 1 end
          end
        end
      end
      local best
      for i, e in ipairs(list) do
        local soket = (e.roll and num(e.roll.sockets)) or 0
        local gems = (e.roll and type(e.roll.gems) == "table") and e.roll.gems or {}
        for j = 1, math.min(soket, #gems + 1) do
          local kini = gems[j]
          for g, q in pairs(pool) do
            if q > 0 and g ~= kini then
              local c = table.clone(e); c.roll = table.clone(e.roll); c.roll.gems = table.clone(gems); c.roll.gems[j] = g
              local l2 = table.clone(list); l2[i] = c
              local okS, sk = pcall(skorList, M, l2)
              if okS then
                local naik = sk / base - 1
                if naik > 0.001 and (not best or naik > best.naik) then best = { naik = naik, e = e, j = j, kini = kini, g = g } end
              end
            end
          end
        end
      end
      if not best then break end
      if gold0 - emas(camp) >= batas then table.insert(catat, "anggaran habis") break end
      status(string.format("Pasang %s di %s (+%.1f%%)...", best.g, namaItem(best.e), best.naik * 100))
      local stokTas = stokGem(camp)[best.g] or 0
      if stokTas <= 0 and sumber[best.g] then
        kirimTunggu({ t = "camp", op = "gemTake", uid = sumber[best.g].uid, at = sumber[best.g].at }, 2)
      end
      if best.kini then kirimTunggu({ t = "camp", op = "gemTake", uid = best.e.uid, at = best.j }, 2) end
      local n = kirimTunggu({ t = "camp", op = "gemSet", uid = best.e.uid, gem = best.g }, 2)
      local baru = ambilCamp(3)
      local it2 = cariUid(baru, best.e.uid)
      local terpasang = false
      for _, g in ipairs(it2 and it2.roll and it2.roll.gems or {}) do if g == best.g then terpasang = true end end
      camp = baru
      if terpasang then table.insert(catat, best.g:gsub("^gem_", "") .. " → " .. namaItem(best.e))
      else table.insert(catat, "gagal pasang " .. best.g .. (n and (": " .. n) or "")) break end
    end
    pakaiGold = gold0 - emas(camp)
  end)
  build.upJalan = false
  build.tLast = os.clock()
  cariBuild(ambilCamp(5))
  build.pesanUpgrade = ok and string.format("Upgrade selesai (-%d gold). %s", pakaiGold, #catat > 0 and table.concat(catat, " · ") or "Semua sudah maksimal.")
    or ("Upgrade gagal: " .. tostring(err):gsub("^.-:%d+: ", ""))
  log(build.pesanUpgrade)
  build.versi += 1
end


--------------------------------------------------------------------- SUPPORT SKILL (pasif per skill: {op='socket', skill, support})
-- porsi pemakaian tiap jenis skill oleh Auto Battle (dasar 0 energi dipakai paling sering)
local function nilaiSupport(S, sk, skill)
  -- kembalikan: pengali damage untuk skill ini, tambahan energi per aksi, sumbangan tahan per aksi
  if not S then return 1, 0, 0 end
  local kena = skill.dmg ~= nil
  local m, en, th = 1, 0, 0
  if S.extraBeats then m *= 1 + S.extraBeats * (S.extraEff or 0.5) end
  if S.mult then m *= S.mult end
  if S.exposed then m *= 0.85; th -= 0.4 end
  if S.perfectMult then m *= S.perfectMult end      -- auto perfect: selalu aktif
  if S.dmgMult then m *= S.dmgMult end
  if S.starfall then m *= 1 + S.starfall * 1.25 end   -- tiap beat Perfect ke SEMUA musuh
  if S.splash then m *= 1 + S.splash * 0.5 end
  if S.execute then m *= 1 + (S.execute[2] - 1) * 0.4 end
  if S.lowHp then m *= 1 + (S.lowHp[2] - 1) * 0.15 end
  if S.bossMult then m *= 1 + (S.bossMult - 1) * ((cfg.BuildMode == "bos") and 1 or 0.55) end
  if S.markOnHit then m *= 1.2 end
  if S.firstMult then m *= 1 + (S.firstMult - 1) * 0.12 end
  if S.venomOnHit then m *= 1.03 end
  -- "A paid Perfect action refunds 1 Energy" (Odyssey, Phoenix): skill gratis tidak dapat apa-apa.
  -- Energy Lens ("A fully Perfect action grants 1 Energy") berlaku untuk aksi apa pun.
  if S.focusOnPerfect and ((tonumber(skill.cost) or 0) > 0 or not tostring(S.desc or ""):lower():find("paid")) then en += 1 end
  if S.blockPct then th += S.blockPct * 2 end
  if S.energyEvery then en += 1 / S.energyEvery end
  if S.healMaxPct then th += S.healMaxPct * 12 end
  if S.blockMaxPct then th += S.blockMaxPct * 12 end
  if S.blockOnGrade then th += (S.blockOnGrade[2] or 0) / 25 end
  if S.veilOnGrade then th += 0.3 end
  if S.lifesteal then th += S.lifesteal * 2 end
  if S.healFlat then th += 0.03 end
  if S.onKill then th += (S.onKill[1] or 0) * 2 end
  if not kena then
    -- skill bertahan: efek (mag) memperbesar block, support damage tidak berguna
    local blk = (S.cat == "mag") and (m - 1) or 0
    return 1, en, th + blk * 0.8
  end
  return m, en, th
end
local PORSI = { strike = 0.5, bash = 0.15, punish = 0.2, bulwark = 0.15 }
-- porsi pemakaian per skill: dari catatan Auto Battle (AutoKK/pakai_skill.json, >= 30 aksi), cadangan dari biaya & jeda
local function porsiSkill(skills)
  local okJ, P = pcall(function() return HttpService:JSONDecode(fs.baca("AutoKK/pakai_skill.json") or "{}") end)
  P = okJ and type(P) == "table" and P or {}
  if otak and type(otak.pakai) == "table" then P = otak.pakai end
  local tot = 0
  for _, sk in ipairs(skills) do tot += tonumber(P[sk]) or 0 end
  local out, jml = {}, 0
  for _, sk in ipairs(skills) do
    local d = Data.Skills[sk] or {}
    local prior
    if PORSI[sk] then prior = PORSI[sk]
    elseif d.dmg then prior = 1 / (1 + (tonumber(d.cost) or 0) + (tonumber(d.cd) or 0))
    else prior = 0.08 end
    out[sk] = prior; jml += prior
  end
  for sk, v in pairs(out) do out[sk] = v / math.max(jml, 1e-6) end
  -- campuran Bayes: tiap aksi nyata Auto Battle menggeser porsi dari perkiraan ke pemakaian sebenarnya
  jml = 0
  for _, sk in ipairs(skills) do
    local v = math.max(0.02, ((tonumber(P[sk]) or 0) + out[sk] * 12) / (tot + 12))
    out[sk] = v; jml += v
  end
  for sk, v in pairs(out) do out[sk] = v / math.max(jml, 1e-6) end
  return out
end
-- aturan resmi game: Data.canSocket(support, skill) atau Data.Socketable[support][skill]
local function bolehSocket(id, sk)
  if Data.canSocket then
    local ok, r = pcall(Data.canSocket, id, sk)
    if ok and r then return true end
  end
  local t = Data.Socketable and Data.Socketable[id]
  return (t and t[sk]) and true or false
end
cariSupport = function(camp)
  local Sup = Data and Data.Supports
  local kitD = Data and Data.Kits and Data.Kits[camp.kit]
  if not (Sup and kitD and type(camp.supports) == "table") then return nil end
  local skills = {}
  local ada = {}
  for _, sk in pairs(kitD.skills or {}) do if Data.Skills[sk] and not ada[sk] then ada[sk] = true; table.insert(skills, sk) end end
  -- skill tambahan dari rantai form (mis. Aion Ouroboros -> Coil) juga bisa dipasangi support
  do
    local f = camp.form
    for _ = 1, 6 do
      local fd = f and Data.Forms and Data.Forms[f]
      if not fd then break end
      for _, x in ipairs(fd.adds or {}) do
        local d = Data.Skills[x]
        if d and not ada[x] and not d.art then ada[x] = true; table.insert(skills, x) end
      end
      f = fd.parent
    end
  end
  table.sort(skills)
  local punya = {}
  for id, v in pairs(camp.supports) do if v and Sup[id] then table.insert(punya, id) end end
  table.insert(punya, false)   -- boleh kosong
  local share = porsiSkill(skills)
  local totDmg = 0
  local function dmgDasar(d) return (tonumber(d.dmg) or 0) * (tonumber(d.beats) or tonumber(d.hits) or 1)
    + (type(d.venom) == "table" and (tonumber(d.venom.dmg) or 0) * (tonumber(d.venom.rounds) or 1) or 0) end
  for _, sk in ipairs(skills) do
    local d = Data.Skills[sk]
    if d.dmg then totDmg += share[sk] * dmgDasar(d) end
  end
  local function skor(pasang)
    local D, en, E = 0, 0, 1
    for _, sk in ipairs(skills) do
      local d = Data.Skills[sk]
      local m, e2, t2 = nilaiSupport(pasang[sk] and Sup[pasang[sk]], sk, d)
      if d.dmg then D += share[sk] * dmgDasar(d) * m end
      en += share[sk] * e2
      E += share[sk] * t2
    end
    D = D / math.max(1e-6, totDmg) * (1 + en * 0.9)   -- 1 energi ~ satu Punish ekstra
    local mode = cfg.BuildMode
    if mode == "op" or mode == "bos" then return D * E ^ 0.05, D, E
    elseif mode == "tank" then return E * D ^ 0.15, D, E end
    return 1 / (0.5 / D + 0.5 / E), D, E
  end
  -- kandidat per skill: 8 terbaik bila dipasang sendirian (memangkas pencarian dari ~300rb ke ~4rb)
  local cand = {}
  for _, sk in ipairs(skills) do
    local l = {}
    for _, id in ipairs(punya) do
      if id and bolehSocket(id, sk) then local sc = skor({ [sk] = id }) table.insert(l, { id = id, s = sc }) end
    end
    table.sort(l, function(a, b) return a.s > b.s end)
    cand[sk] = { false }
    for i = 1, math.min(8, #l) do table.insert(cand[sk], l[i].id) end
  end
  -- brute force (support unik per skill)
  local best, bestP = -1, nil
  local pasang, dipakai, nPakai = {}, {}, 0
  local MAKS = cfg.MaksSupport or 2   -- game hanya mengizinkan 2 support terpasang
  local function rek(i)
    if i > #skills then
      local s = skor(pasang)
      if s > best then best = s; bestP = table.clone(pasang) end
      return
    end
    for _, id in ipairs(cand[skills[i]]) do
      if id == false or (not dipakai[id] and nPakai < MAKS) then
        pasang[skills[i]] = id or nil
        if id then dipakai[id] = true; nPakai += 1 end
        rek(i + 1)
        if id then dipakai[id] = nil; nPakai -= 1 end
        pasang[skills[i]] = nil
      end
    end
  end
  rek(1)
  local kini = {}
  for sk, id in pairs(camp.sockets or {}) do if id then kini[sk] = id end end
  local sKini, dK, eK = skor(kini)
  local _, dB, eB = skor(bestP)
  local beda = 0
  for _, sk in ipairs(skills) do if (bestP[sk] or false) ~= (kini[sk] or false) then beda += 1 end end
  return { pasang = bestP, kini = kini, skills = skills, naik = (best / sKini - 1) * 100, beda = beda,
    rd = dB / dK, re = eB / eK }
end
aturSupport = function()
  if build.supJalan then return end
  build.supJalan = true
  local hasil, catat = 0, nil
  local ok, err = pcall(function()
    local camp = ambilCamp(4)
    assert(camp and camp.supports, "Data support tidak datang.")
    local r = cariSupport(camp)
    assert(r, "Data skill/support tidak tersedia.")
    -- 1) lepas dulu support di skill yang berubah (support = nil, sama seperti tombol game)
    for _, sk in ipairs(r.skills) do
      if r.kini[sk] and r.kini[sk] ~= r.pasang[sk] then
        build.notice = nil
        CmdRemote:FireServer({ t = "camp", op = "socket", skill = sk })
        task.wait(0.6)
      end
    end
    -- 2) pasang yang baru
    for _, sk in ipairs(r.skills) do
      local mau = r.pasang[sk]
      if mau and r.kini[sk] ~= mau then
        build.status = string.format("Support %s → %s...", sk, tostring(Data.Supports[mau].name or mau))
        build.versi += 1
        build.notice = nil
        CmdRemote:FireServer({ t = "camp", op = "socket", skill = sk, support = mau })
        local t0 = os.clock()
        while os.clock() - t0 < 1.5 and not build.notice do task.wait(0.05) end
        task.wait(0.2)
        -- aturan server: "Only N supports can be equipped." -> simpan batasnya
        local nMaks = tonumber(tostring(build.notice or ""):match("Only (%d+) supports"))
        if nMaks then cfg.MaksSupport = nMaks; simpan() end
        hasil += 1
      end
    end
    local c2 = ambilCamp(4)
    local salah = 0
    for _, sk in ipairs(r.skills) do if r.pasang[sk] and (c2.sockets or {})[sk] ~= r.pasang[sk] then salah += 1 end end
    if salah > 0 then catat = string.format("%d skill belum sesuai%s", salah, build.notice and (" (" .. build.notice .. ")") or "") end
    build.support = cariSupport(c2)
  end)
  build.supJalan = false
  build.pesanSupport = ok and (string.format("Support: %d skill diatur.", hasil) .. (catat and (" " .. catat) or ""))
    or ("Support gagal: " .. tostring(err):gsub("^.-:%d+: ", ""))
  log(build.pesanSupport)
  build.versi += 1
end

--------------------------------------------------------------------- 10e. BAZAAR: cari & beli item yang paling menaikkan build
bazar = { daftar = nil, waktu = 0, saran = {}, rencana = {}, status = "Belum dicari.", jalan = false }
local function itemPasar(l)
  local it = type(l.item) == "table" and l.item or {}
  return { uid = "mk:" .. tostring(l.id), id = it.id, plus = it.plus, roll = it.roll, q = it.q or 1, loc = "market" }
end
local function ambilPasar()
  bazar.baru = nil
  pcall(function() CmdRemote:FireServer({ t = "camp", op = "bazaar", act = "open" }) end)
  local t0 = os.clock()
  while os.clock() - t0 < 4 and not bazar.baru do task.wait(0.1) end
  if not bazar.baru then
    pcall(function() CmdRemote:FireServer({ t = "camp", op = "bazaar", act = "refresh" }) end)
    t0 = os.clock()
    while os.clock() - t0 < 4 and not bazar.baru do task.wait(0.1) end
  end
  return bazar.baru or bazar.daftar
end
-- nilai build bila item pasar menggantikan satu slot dari build terbaik saat ini
local function cobaGanti(M, h, list0, it, slotDef)
  local terbaik, slotPilih = nil, nil
  local slots = slotDef == "acc" and { "acc1", "acc2" } or { slotDef }
  local add = addDari(M, h)
  for _, s in ipairs(slots) do
    local list = {}
    local lama = h.slotOf[s]
    for _, x in ipairs(list0) do if x ~= lama then table.insert(list, x) end end
    table.insert(list, it)
    local ok, v = pcall(function() return M.nilai(M.sheetOf(list, add)) end)
    if ok then
      local rd, rb, re = rel(M, v)
      local sk = skorMode(h.mode, rd, rb, re)
      if not terbaik or sk > terbaik then terbaik, slotPilih = sk, s end
    end
  end
  return terbaik, slotPilih
end
cariBazar = function()
  if bazar.jalan then return end
  bazar.jalan = true
  bazar.status = "Membuka bazaar..."
  local ok, err = pcall(function()
    if not build.hasil then cariBuild() end
    local M, h = build.model, build.hasil
    assert(M and h, "Hitung build dulu.")
    local pasar = ambilPasar()
    assert(pasar and type(pasar.browse) == "table", "Data bazaar tidak datang. Dekati Bazaar di kota lalu coba lagi.")
    bazar.daftar = pasar
    local emas = num(M.camp.gold) or 0
    local budget = emas * (cfg.BudgetBeli or 0.5)
    -- daftar item build sekarang (slot -> item)
    local list0 = {}
    for _, s in ipairs(SLOT_URUT) do if h.slotOf[s] then table.insert(list0, h.slotOf[s]) end end
    local add = addDari(M, h)
    local v0 = M.nilai(M.sheetOf(list0, add))
    local base = skorMode(h.mode, rel(M, v0))
    local saran, n = {}, 0
    for _, l in ipairs(pasar.browse) do
      local it = itemPasar(l)
      local b = it.id and Items.DEFS[it.id]
      local price = num(l.price) or math.huge
      if b and b.slot and (b.slot ~= "acc" or true) and (not b.class or b.class == M.KIT) and l.seller ~= lp.Name then
        local sk, s = cobaGanti(M, h, list0, it, b.slot)
        if sk and sk > base * 1.005 then
          table.insert(saran, { l = l, it = it, slot = s, naik = (sk / base - 1) * 100, harga = price, bisa = price <= budget })
        end
      end
      n += 1
      if n % 25 == 0 then task.wait() end
    end
    table.sort(saran, function(a, b2) return a.naik > b2.naik end)
    bazar.saran = saran
    -- rencana beli: per slot ambil kenaikan terbesar yang muat budget (rakus, satu per slot)
    local rencana, pakai, sisa = {}, {}, budget
    local urutHemat = table.clone(saran)
    table.sort(urutHemat, function(a, b2) return a.naik / math.max(1, a.harga) > b2.naik / math.max(1, b2.harga) end)
    for _, x in ipairs(saran) do
      if not pakai[x.slot] and x.harga <= sisa then pakai[x.slot] = true; sisa -= x.harga; table.insert(rencana, x) end
    end
    bazar.rencana = rencana
    bazar.status = string.format("%d barang dicek · %d menaikkan build · emas %d (budget %d)", #pasar.browse, #saran, emas, math.floor(budget))
  end)
  if not ok then bazar.status = "Gagal: " .. tostring(err):gsub("^.-:%d+: ", "") end
  bazar.jalan = false
  bazar.waktu = os.clock()
  build.versi += 1
end
beliRencana = function()
  if bazar.jalan or #bazar.rencana == 0 then return end
  bazar.jalan = true
  local beli, gagal = 0, {}
  for _, x in ipairs(bazar.rencana) do
    local berhasil, pesan = false, nil
    for coba = 1, 2 do
      build.notice = nil
      local emas0 = build.emas
      bazar.status = "Membeli " .. namaItem(x.it) .. (coba > 1 and " (ulang)" or "") .. "..."
      build.versi += 1
      pcall(function() CmdRemote:FireServer({ t = "camp", op = "bazaar", act = "buy", id = x.l.id, price = x.l.price }) end)
      -- sukses = pesan "Bought ..." atau emas berkurang
      local t0 = os.clock()
      while os.clock() - t0 < 4 do
        task.wait(0.1)
        if build.notice then break end
        if emas0 and build.emas and build.emas < emas0 then break end
      end
      pesan = build.notice
      if (pesan and pesan:lower():find("bought")) or (emas0 and build.emas and build.emas < emas0) then berhasil = true break end
      if pesan then break end           -- ditolak dengan alasan jelas: jangan diulang
      task.wait(1.5)
    end
    if berhasil then
      beli += 1
      log("bazaar: beli " .. tostring(x.it.id) .. " " .. tostring(x.l.price))
    else
      table.insert(gagal, namaItem(x.it) .. ": " .. (pesan or "tidak ada jawaban"))
    end
    task.wait(1.5)   -- jeda antar pembelian (server menolak yang terlalu cepat)
  end
  -- barang pasar bisa masuk lewat surat: ambil semua surat
  if not cfg.MailPilih then pcall(function() CmdRemote:FireServer({ t = "camp", op = "mail", all = true }) end) end
  task.wait(1)
  bazar.jalan = false
  bazar.rencana = {}
  build.tLast = os.clock()
  local camp = ambilCamp(5)
  cariBuild(camp)
  if cfg.MailPilih and beli > 0 then build.tJual = nil; task.spawn(function() rapikanInventaris(true) end) end
  build.pesan = string.format("Bazaar: %d dari %d dibeli.%s", beli, beli + #gagal, #gagal > 0 and (" Gagal: " .. gagal[1]) or " Tekan 'Pasang gear ini' untuk memakainya.")
  build.versi += 1
end

--------------------------------------------------------------------- 10e2. HADIAH BOS & ACT BERIKUTNYA
pilihDraft = function(m)
  if type(m.cards) ~= "table" then return end
  if not build.hasil then   -- baru masuk tempat run: hitung build dulu (maks 8 dtk)
    task.spawn(cariBuild)
    local t0 = os.clock()
    while os.clock() - t0 < 8 and not build.hasil do task.wait(0.2) end
  end
  local M, h = build.model, build.hasil
  local list0 = {}
  if h then for _, s2 in ipairs(SLOT_URUT) do if h.slotOf[s2] then table.insert(list0, h.slotOf[s2]) end end end
  local base
  if M and h then base = skorMode(h.mode, rel(M, M.nilai(M.sheetOf(list0, addDari(M, h))))) end
  local best, bi, baris = -math.huge, nil, {}
  for i, c in pairs(m.cards) do
    if type(c) == "table" then
      local it = { uid = "draft:" .. i, id = c.id, roll = c.roll, plus = c.plus or 0, q = 1, loc = "draft" }
      local b = Items and Items.DEFS and Items.DEFS[c.id]
      local naik = -100
      if b and M and h and c.usable ~= false and b.slot and (not b.class or b.class == M.KIT) then
        local sk = cobaGanti(M, h, list0, it, b.slot)
        if sk and base then naik = (sk / base - 1) * 100 end
      end
      -- tak ada yang menaikkan build: utamakan kelangkaan (nilai jual / bahan) dan item yang bisa dipakai
      local r = b and ((num(b.rarity) or 1) * 10 + (num(b.tier) or 0) * 3 + (num(b.value) or 0) * 0.05) or 0
      local cocok = b and (not b.class or (M and b.class == M.KIT)) and 8 or 0
      local skor = (naik > 0 and (1000 + naik * 10) or 0) + r + cocok + (c.usable ~= false and 5 or 0) + math.max(naik, -50) * 0.1
      table.insert(baris, string.format("%s: build %s · rarity %s", namaItem(it), naik > -100 and string.format("%+.1f%%", naik) or "-", tostring(b and b.rarity or "?")))
      if skor > best then best, bi = skor, i end
    end
  end
  if not bi then return end
  rute.teks = "HADIAH BOS: pilih #" .. bi .. "\n" .. table.concat(baris, "\n")
  log("draft: " .. rute.teks:gsub("\n", " | "))
  if not cfg.AutoDraft then return end
  task.delay(1.5, function()
    if rute.draftSeq == m.seq then return end
    rute.draftSeq = m.seq
    pcall(function() CmdRemote:FireServer({ t = m.t, seq = m.seq, pick = bi }) end)
    log("AUTO HADIAH: pick " .. bi)
  end)
end

setelahAct = function(m)
  rute.tHasil = os.clock()
  rute.actCoba = 0
  local after = type(m.after) == "table" and m.after or {}
  local menang = m.outcome == "clear"
  -- mode run: dari pesan, atau dari pesan rute terakhir (exp.mode). Tidak diketahui = anggap berisiko.
  local modeRun = (type(m.exp) == "table" and m.exp.mode) or m.mode or rute.modeRun or an.mode
  if (modeRun == nil or modeRun == "nightmare") and (m.eclipseUp or rute.eclMode) then modeRun = rute.eclMode or "eclipse" end
  local hati = num(m.hearts)
  rute.hasilMode, rute.hasilMenang, rute.hasilHati, rute.hasilLayar, rute.hasilGo = modeRun, menang, hati, nil, nil
  -- hitungan run Eclipse / Boss Rush yang selesai (dibaca di server mana pun lewat file)
  if (modeRun == "eclipse" or modeRun == "eclipseRush") and rute.hitungRun and (modeRun == "eclipseRush" or not (menang and (type(m.after) == "table" and m.after.next))) then
    pcall(rute.hitungRun, menang)
  end
  -- Eclipse kalah: catat, supaya Auto Eclipse di home tidak langsung mencoba lagi
  if (modeRun == "eclipse" or modeRun == "eclipseRush") and not menang then
    fs.tulis("AutoKK/ecl_kalah.txt", tostring(os.time()))
    log("Eclipse kalah -> Auto Eclipse berhenti " .. tostring(cfg.EclJedaKalah) .. " jam")
  end
  local go
  local eclRun = modeRun == "eclipse" or modeRun == "eclipseRush"
  local pulangTerakhir = rute.pulangTerakhir
  rute.pulangTerakhir = nil
  if eclRun and (cfg.AutoEclipse or pulangTerakhir or cfg.AutoAct ~= "off" or tostring(cfg.EclUlang or ""):find("%d")) then
    -- Eclipse: menang + ada act berikut -> NEXT ACT; rantai selesai / kalah -> RETURN HOME (pindah ke lobby)
    go = (menang and after.next and (not hati or hati > 1)) and "next" or "home"
    -- ulang stage pilihan lewat PLAY IT AGAIN (hanya sesudah menang, heart cukup, batas kali belum habis)
    local tahap, actNo = rute.tahapEclipse(m)
    rute.eclUlangN = rute.eclUlangN or {}
    local kunci = tostring(tahap)
    local sudah = tonumber(rute.eclUlangN[kunci]) or 0
    local batas = tonumber(cfg.EclUlangKali) or 3
    local hatiOk = not hati or hati >= (tonumber(cfg.EclUlangHati) or 2)
    local ulang = false
    if menang and rute.stageDipilih(tahap) and (batas <= 0 or sudah < batas) and hatiOk then
      if after.retry then go = "retry"; ulang = true; rute.eclUlangN[kunci] = sudah + 1
      else log("Eclipse: stage " .. tahap .. " dipilih untuk diulang, tetapi server tidak memberi PLAY IT AGAIN") end
    end
    if pulangTerakhir then go = "home"; ulang = false end
    if not ulang and go == "next" then
      rute.eclTahap = tahap + 1
      if cfg.EclUlangPulang and rute.stageTerakhir() > 0 and tahap >= rute.stageTerakhir() then go = "home" end
    end
    pcall(function()
      local ks = {}
      for k, v in pairs(after) do if v then table.insert(ks, tostring(k)) end end
      fs.tambah("AutoKK/ecl_hasil.txt", string.format("%s mode=%s stage=%s act=%s hasil=%s heart=%s pilihan=%s -> %s%s\n",
        os.date("%m-%d %H:%M"), tostring(modeRun), tostring(tahap), tostring(actNo), tostring(m.outcome), tostring(hati),
        table.concat(ks, ","), go, ulang and (" (ulang " .. rute.eclUlangN[kunci] .. "/" .. (batas <= 0 and "∞" or batas) .. ")") or ""))
    end)
    rute.simpanEclRun()
    rute.hasilGo = go
    log(string.format("Eclipse selesai (%s, heart %s): %s dalam %s dtk", tostring(m.outcome), tostring(hati), go, tostring(cfg.JedaAct)))
    task.delay(cfg.JedaAct or 3, function()
      if rute.actSeq == m.seq then return end
      rute.actSeq = m.seq
      pcall(function() CmdRemote:FireServer({ t = m.t, seq = m.seq, go = go }) end)
      log("AUTO ECLIPSE: " .. go)
      if go == "home" then rute.eclMode = nil; rute.eclTahap = 1; rute.eclUlangN = {}; rute.eclActs = nil; fs.tulis("AutoKK/ecl_run.json", "{}") end
      -- cadangan: bila server menolak / layar masih terbuka, kirim pulang sekali lagi
      if go == "home" then
        task.delay(12, function()
          if hidup and rute.actSeq == m.seq then pcall(function() CmdRemote:FireServer({ t = m.t, seq = m.seq, go = "home" }) end) end
        end)
      end
    end)
    return
  end
  if cfg.AutoAct == "next" then go = (menang and after.next) and "next" or (after.retry and "retry" or nil)
  elseif cfg.AutoAct == "retry" then go = after.retry and "retry" or nil end
  -- pengaman Nightmare/Eclipse/mode tak dikenal: heart tinggal 1 atau kalah -> jangan lanjut/ulang; pulang (aman, tanpa sentuhan)
  local berisiko = modeRun == nil or modeRun == "nightmare" or modeRun == "eclipse" or modeRun == "eclipseRush"
  if go and berisiko and ((hati and hati <= 1) or not menang) then
    log("act: " .. tostring(modeRun or "mode tak diketahui") .. ", " .. (menang and ("heart tinggal " .. tostring(hati)) or "kalah") .. " -> tidak lanjut demi keamanan")
    go = nil
  end
  -- tidak ada lanjutan (rantai habis / kalah / Off): kembali ke kota otomatis
  if not go and cfg.AutoPulang and (cfg.AutoAct ~= "off" or cfg.AutoEclipse) then go = "home" end
  rute.hasilGo = go
  if not go then return end
  log(string.format("act selesai (%s): %s dalam %s dtk", tostring(m.outcome), go, tostring(cfg.JedaAct)))
  task.delay(cfg.JedaAct or 3, function()
    if rute.actSeq == m.seq then return end
    rute.actSeq = m.seq
    pcall(function() CmdRemote:FireServer({ t = m.t, seq = m.seq, go = go }) end)
    log("AUTO ACT: " .. go)
  end)
end

--------------------------------------------------------------------- 10f. AUTO DUEL (PvP Ghost Duel)
-- ratio dari game = (power lawan / power kamu)^2. Lawan DEADLY = hampir mustahil menang.
duelInfo = { v = nil, teks = "", tRefresh = 0, tFight = 0, token = nil }
local function nilaiLawan(o)
  local r = num(o.ratio) or 999
  local pw = math.sqrt(math.max(r, 0))
  local peluang
  if pw <= 0.8 then peluang = 0.9 elseif pw <= 1 then peluang = 0.7 elseif pw <= 1.2 then peluang = 0.45
  elseif pw <= 1.5 then peluang = 0.2 elseif pw <= 2 then peluang = 0.05 else peluang = 0 end
  local ev = peluang * (num(o.gain) or 0) + (1 - peluang) * (num(o.loss) or 0)
  return pw, peluang, ev
end
task.spawn(function()
  while hidup do
    task.wait(HP and 6 or 4)
    if cfg.AutoDuel and game.PlaceId == 85497205535559 then
      local b = an.tBattle
      if b and os.clock() - b > 600 then an.tBattle = nil; b = nil end      -- pengaman: battle macet
      local now = os.clock()
      if not b and now - duelInfo.tFight > 15 and now - (an.tBattleSelesai or -99) > 5 and now - (duelInfo.tMinta or -99) > 12 then
        duelInfo.tMinta = now
        pcall(function() CmdRemote:FireServer({ t = "duel", op = "view" }) end)
      end
    end
  end
end)
olahDuel = function(v)
  duelInfo.v = v
  if type(v) ~= "table" or type(v.opp) ~= "table" then return end
  local baris, terbaik, bi = {}, nil, nil
  for i, o in pairs(v.opp) do
    local pw, pel, ev = nilaiLawan(o)
    local lv = 0
    if type(o.heroes) == "table" then for _, hh in pairs(o.heroes) do lv = math.max(lv, num(hh.lv) or 0) end end
    table.insert(baris, string.format("%d. %s  Lv%d  %s  power ×%.1f  menang ~%d%%  (+%s / %s)",
      i, tostring(o.name), lv, tostring(o.diff), pw, math.floor(pel * 100), tostring(o.gain), tostring(o.loss)))
    local kuat = num(o.P) or (num(o.ratio) or math.huge)
    if not terbaik or kuat < terbaik then terbaik, bi = kuat, i end   -- incar lawan paling lemah
  end
  local atkP = type(v.atk) == "table" and num(v.atk.P) or nil
  local nTim = 0
  if type(v.atkList) == "table" then for _ in pairs(v.atkList) do nTim += 1 end end
  local nSlot = 0
  if type(v.slots) == "table" then for _ in pairs(v.slots) do nSlot += 1 end end
  local o = bi and v.opp[bi]
  local pw, pel = 0, 0
  if o then pw, pel = nilaiLawan(o) end
  local saran = {}
  if (num(v.paidLeft) or 0) <= 0 then table.insert(saran, "Hadiah gold + gem hari ini sudah habis (5 menang pertama). Duel tetap jalan untuk rating.") end
  if nTim < (num(v.maxTeam) or 1) then
    if nSlot > nTim then table.insert(saran, string.format("Tim serang baru %d dari %d hero: tambahkan hero lain (tim penuh jauh lebih kuat).", nTim, v.maxTeam))
    else table.insert(saran, string.format("Tim maks %d hero, kamu baru punya %d karakter. Karakter tambahan = damage tim berlipat.", v.maxTeam, nSlot)) end
  end
  duelInfo.teks = string.format("Power kamu %s · rating %s (%s)\n%s\n\nTerbaik: %s\n%s",
    tostring(atkP or "?"), tostring(v.r), tostring(v.rank), table.concat(baris, "\n"),
    o and string.format("#%s %s · power %s (paling rendah) · hadiah tersisa %s/%s · M%s K%s", tostring(bi), tostring(o.name), tostring(o.P or "?"), tostring(v.paidLeft or "?"), tostring(v.paidMax or 5), tostring(v.w or 0), tostring(v.l or 0)) or "-",
    table.concat(saran, "\n"))
  if not cfg.AutoDuel then return end
  -- tim penuh otomatis
  if nSlot > nTim and nTim < (num(v.maxTeam) or 1) and os.clock() - (duelInfo.tTim or 0) > 30 then
    duelInfo.tTim = os.clock()
    local list = {}
    for i in pairs(v.slots) do if #list < v.maxTeam then table.insert(list, i) end end
    pcall(function() CmdRemote:FireServer({ t = "duel", op = "team", which = "atk", list = list }) end)
    log("duel: tim serang " .. #list .. " hero")
  end
  -- tanpa batas aman: selalu lawan yang power-nya paling rendah; berhenti hanya bila jatah gratis habis
  if o and v.open ~= false and not an.tBattle and os.clock() - duelInfo.tFight > 8 then
    duelInfo.tFight = os.clock()
    local idx = tonumber(bi) or bi
    log(string.format("duel: lawan #%s %s power %s (paling rendah)", tostring(idx), tostring(o.name), tostring(o.P)))
    task.delay(1.2, function() pcall(function() CmdRemote:FireServer({ t = "duel", op = "fight", i = idx }) end) end)
  end
end

--------------------------------------------------------------------- 10f. JUAL GEAR TAK BERGUNA · KLAIM SURAT PILIHAN
-- perintah sama dengan tombol game: {op='sell', uid} · {op='mail', list={idx}} · {op='mailSell', list={idx}}
-- "berguna" = LEBIH UNGGUL dari gear yang sedang kamu pakai di slot itu (mode build aktif),
-- atau sedang terpasang / dipakai di build terbaik. Yang lain dijual.
local JANGAN_JUAL = { reforge_stone = true, socket_awl = true, sovereign_stone = true, heart_crystal = true }
local function rollMitik(roll)
  if type(roll) == "table" and type(roll.subs) == "table" then
    for _, x in ipairs(roll.subs) do if x.m or x.p then return true end end
  end
  return false
end
local function punyaGem(it)
  local g = it.roll and it.roll.gems
  if type(g) ~= "table" then return false end
  for _, v in pairs(g) do if v and v ~= "" and v ~= false then return true end end
  return false
end
local function bolehPakai(M, it, d)
  if d.class and d.class ~= M.KIT then return false end
  local okc, can = pcall(Items.canEquip, it, M.KIT)
  local okb, canb = pcall(Items.canEquip, d, M.KIT)
  return (okc and can ~= false) or (okb and canb ~= false)
end
-- lebih unggul dari gear yang sedang dipakai di slotnya (mode build aktif)? 1.0 = sama dengan yang terpasang
local function lebihUnggul(sk)
  local m = cfg.BuildMode
  local dasar = skorMode(m, 1, 1, 1)
  return sk ~= nil and sk[m] ~= nil and sk[m] > dasar * 1.002
end
-- gear Eclipse tinggi yang belum ditempa: bisa menyalip sesudah ditempa -> jangan dijual (kelasmu saja)
local function eclBelumTempa(it, d)
  local batas = tonumber(cfg.LindungiEcl) or 0
  if batas <= 0 or not d.slot then return false end
  local e = type(it.roll) == "table" and tonumber(it.roll.ecl) or 0
  if e < batas or (tonumber(it.plus) or 0) >= (tonumber(cfg.LindungiPlus) or 3) then return false end
  local M = build.model
  local kit = M and M.KIT
  if d.class and kit and d.class ~= kit then return false end
  if not (M and M.equipped) then return true end            -- belum ada model: amankan dulu
  return build.layakSimpan(M, it, d) ~= nil
end
-- alasan sebuah gear layak disimpan; nil = tidak berguna (aman dijual). Dinilai sekarang DAN sesudah upgrade maks.
build.layakSimpan = function(M, it, d)
  d = d or Items.DEFS[it.id]
  if not (d and d.slot) then return nil end
  if not bolehPakai(M, it, d) then return nil end
  local function cek(sk, label)
    if not sk then return nil end
    if lebihUnggul(sk) then return label end
    if cfg.LindungiModeLain then
      for _, m in ipairs(SEMUA_MODE) do if (sk[m] or 0) > 1.002 then return label .. " (mode " .. m .. ")" end end
    end
  end
  local sk = (M.skorItem and M.skorItem[it]) or skorGanti(M, it)
  local r = cek(sk, "unggul")
  local mx = versiMaks(it)
  local skM = (mx ~= it) and skorGanti(M, mx) or sk
  if not r and mx ~= it then r = cek(skM, "unggul bila diupgrade") end
  if not r then return nil end
  if lebihUnggul(sk) then return r end                     -- menang di mode aktif sekarang: selalu simpan
  -- peringkat per slot per mode dari semua gear milikmu (versi maksimal), dihitung sekali per model
  if not M.peringkatMaks then
    M.peringkatMaks = {}
    local n = 0
    for sl, daftar in pairs(M.slot) do
      local per = {}
      for _, m in ipairs(SEMUA_MODE) do per[m] = {} end
      for _, x in ipairs(daftar) do
        local okx, sx = pcall(skorGanti, M, versiMaks(x))
        if okx and sx then for _, m in ipairs(SEMUA_MODE) do table.insert(per[m], { it = x, s = sx[m] or 0 }) end end
        n += 1
        if n % (HP and 6 or 25) == 0 then task.wait() end
      end
      M.peringkatMaks[sl] = per
    end
  end
  local per = M.peringkatMaks[d.slot]
  if not per then return r end
  local K = (d.slot == "acc") and 2 or 1                    -- aksesori: 2 slot
  for _, m in ipairs(SEMUA_MODE) do
    local nilaiIni = skM[m] or 0
    if nilaiIni > 1.002 then
      local lebih = 0
      for _, y in ipairs(per[m]) do
        if y.it ~= it and (y.it.uid == nil or y.it.uid ~= it.uid) and y.s > nilaiIni + 1e-9 then lebih += 1 end
      end
      if lebih < K then return r end                         -- masuk K besar di mode ini: berguna
    end
  end
  return nil                                                 -- berlebih: selalu ada yang lebih kuat di slotnya
end
local function itemDilindungi(it, d)
  return eclBelumTempa(it, d) or (build.potensiUid and it.uid and build.potensiUid[it.uid]) or it.locked or it.inPreset or it.inReforge or it.hidden or d.relic or d.cos or d.cat == "cosmetic" or d.use
    or JANGAN_JUAL[it.id] or (not cfg.JualTempa and (tonumber(it.plus) or 0) >= 5)
end
-- daftar gear sampah di bag/vault
local function gearSampah(M)
  local h = build.hasil
  local dipakaiBuild = {}
  if h and h.slotOf then for _, it in pairs(h.slotOf) do dipakaiBuild[it] = true; if it.uid then dipakaiBuild[it.uid] = true end end end
  local out = {}
  for _, it in ipairs(M.items) do
    local d = Items.DEFS[it.id]
    local loc = tostring(it.loc)
    if d and d.slot and M.slot[d.slot] and (loc == "bag" or loc == "vault") and not dipakaiBuild[it] and not dipakaiBuild[it.uid]
      and not itemDilindungi(it, d) and not punyaGem(it) then
      local sampah
      if not bolehPakai(M, it, d) then
        -- kelas lain yang PERNAH kamu mainkan (form terbuka / hero sebelumnya): simpan, mungkin dipakai lagi
        local pernah = {}
        for f in pairs((M.camp and M.camp.unlocked) or {}) do local df = Data and Data.Forms and Data.Forms[f] if df and df.kit then pernah[df.kit] = true end end
        local ph = M.camp and M.camp.pastHero
        if type(ph) == "string" then pernah[ph] = true elseif type(ph) == "table" then for k, v in pairs(ph) do pernah[type(k) == "string" and k or tostring(v)] = true end end
        sampah = cfg.JualKelasLain and not (d.class and pernah[d.class])
      else
        -- berguna sekarang, di mode lain, atau sesudah upgrade maksimal: simpan
        sampah = build.layakSimpan(M, it, d) == nil
      end
      if sampah then table.insert(out, it) end
    end
  end
  return out
end
-- isi surat TIDAK PERNAH dijual langsung. Semua diklaim ke tas dulu (sesuai ruang), lalu diperiksa build;
-- yang tidak berguna baru dijual dari tas, dan hanya bila Auto Jual ON.
local function slotTas(d) local ok, n = pcall(Items.capSlotsOf, d) return (ok and tonumber(n)) or 1 end
local function ruangTas(camp)
  local isi = 0
  for _, it in pairs(camp.items or {}) do
    if tostring(it.loc) == "bag" then isi += slotTas(Items.DEFS[it.id]) end
  end
  return (tonumber(camp.bagCap) or Items.BAG_CAP or 30) - isi
end
-- hasil: indeks surat yang diklaim (muat di tas), jumlah yang ditunda (tas penuh / dibiarkan), jumlah gear unggul
local function nilaiSurat(M, camp)
  local ruang = ruangTas(camp) - (tonumber(cfg.SisaTas) or 2)
  local klaim, calon, tinggal, unggul = {}, {}, 0, 0
  build.suratSampah = 0
  local n = 0
  for i, e in ipairs(camp.mail or {}) do
    local item = e.item
    local d = item and Items.DEFS[item.id]
    if not item then
      if e.gold then table.insert(klaim, i) else tinggal += 1 end       -- gold: selalu
    elseif not d then
      tinggal += 1
    else
      local sl = slotTas(d)
      local pr                                                        -- prioritas: kecil = diambil dulu
      local it = { id = item.id, roll = item.roll, plus = item.plus, q = item.q or 1, loc = "mail", uid = "mail" .. i }
      if d.cos or d.cat == "cosmetic" then pr = 4
      elseif not d.slot or not M.slot[d.slot] then pr = 0            -- bahan, gem, telur, relic, konsumsi
      elseif bolehPakai(M, it, d) then
        local sk = skorGanti(M, it)
        n += 1
        if n % (HP and 8 or 30) == 0 then task.wait() end
        local alasan = build.layakSimpan(M, it, d)
        if sk and lebihUnggul(sk) then pr = 1; unggul += 1
        elseif alasan then pr = 1.5
        else pr = 2 end
        it.nilai = sk and sk[cfg.BuildMode] or 0
      else pr = 3 end                                                 -- gear kelas lain
      -- gear tak berguna / kelas lain: diambil hanya untuk dijual (Auto Jual ON). Auto Jual OFF = biarkan di surat
      if pr >= 2 and pr < 4 and (not cfg.MailSemuaGear or not cfg.AutoJual) then tinggal += 1; build.suratSampah = (build.suratSampah or 0) + 1
      else table.insert(calon, { i = i, pr = pr, sl = sl, v = it.nilai or 0 }) end
    end
  end
  table.sort(calon, function(a, b) if a.pr ~= b.pr then return a.pr < b.pr end return a.v > b.v end)
  for _, c in ipairs(calon) do
    if c.sl <= 0 or c.sl <= ruang then table.insert(klaim, c.i); ruang -= math.max(c.sl, 0)
    else tinggal += 1 end
  end
  table.sort(klaim)
  return klaim, tinggal, unggul
end
build.ujiSurat = function(M, camp) return nilaiSurat(M, camp) end
build.ujiSampah = function(M) return gearSampah(M) end
local function tungguJawab(pesan, batas)
  build.notice = nil
  pcall(function() CmdRemote:FireServer(pesan) end)
  local t0 = os.clock()
  while os.clock() - t0 < (batas or 1.5) and not build.notice do task.wait(0.05) end
  local n = build.notice
  task.wait(HP and 0.45 or 0.3)
  return n
end
local function ruangGudang(camp)
  local isi = 0
  for _, it in pairs(camp.items or {}) do
    if tostring(it.loc) == "vault" then isi += slotTas(Items.DEFS[it.id]) end
  end
  return (tonumber(camp.vaultCap) or Items.VAULT_CAP or 60) - isi
end
-- gear di tas yang tidak dipakai build: yang berguna (mode lain / potensi) dititipkan ke gudang.
-- Gear potensi mode ini tetap di tas (siap diupgrade). Hasil: jumlah yang dipindah.
local function titipGudang(M, camp, perlu)
  local h = build.hasil
  local pakai = {}
  if h and h.slotOf then for _, it in pairs(h.slotOf) do if it.uid then pakai[it.uid] = true end end end
  local potIni = {}
  for _, p in ipairs(build.potensi or {}) do if p.modeIni and p.uid then potIni[p.uid] = true end end
  local calon = {}
  for _, it in pairs(camp.items or {}) do
    local d = Items.DEFS[it.id]
    if tostring(it.loc) == "bag" and d and d.slot and it.uid and not pakai[it.uid] and not potIni[it.uid] and slotTas(d) > 0 then
      local alasan = build.layakSimpan(M, it, d)
      -- berguna -> titip; tak berguna & Auto Jual OFF -> juga titip (pemain yang memutuskan jual), yang berguna dulu
      if alasan or not cfg.AutoJual then table.insert(calon, { it = it, pr = alasan and 0 or 1 }) end
    end
  end
  table.sort(calon, function(a, b) return a.pr < b.pr end)
  local ruang = ruangGudang(camp) - 1
  local n = 0
  for _, c in ipairs(calon) do
    if n >= perlu or ruang <= 0 then break end
    local jawab = tungguJawab({ t = "camp", op = "stash", uid = c.it.uid, to = "vault" }, 1.5)
    if jawab and (jawab:lower():find("full") or jawab:lower():find("no room") or jawab:lower():find("cannot")) then log("gudang: " .. jawab) break end
    n += 1; ruang -= 1
    log("gudang: titip " .. namaItem(c.it) .. (c.pr == 0 and "" or " (tak berguna, jual sendiri bila mau)"))
  end
  return n
end
local function jualSampahTas(M, maks)
  local dijual = 0
  local sampah = gearSampah(M)
  table.sort(sampah, function(a, b) return tostring(a.loc) < tostring(b.loc) end)   -- "bag" sebelum "vault"
  for i, it in ipairs(sampah) do
    if i > maks then break end
    if tostring(it.loc) == "vault" then
      local n = tungguJawab({ t = "camp", op = "stash", uid = it.uid, to = "bag" }, 1.5)
      if n and (n:lower():find("full") or n:lower():find("no room")) then break end
    end
    build.status = string.format("Menjual %s (%d/%d)...", namaItem(it), i, math.min(#sampah, maks))
    local n = tungguJawab({ t = "camp", op = "sell", uid = it.uid }, 1.5)
    if n and (n:lower():find("cannot") or n:lower():find("can't")) then log("jual gagal: " .. n) else dijual += 1; log("jual: " .. namaItem(it))
      pcall(function() fs.tambah("AutoKK/riwayat_jual.txt", os.date("%Y-%m-%d %H:%M  ") .. namaItem(it) .. "  (Eclipse " .. tostring(it.roll and it.roll.ecl or "-") .. ")\n") end) end
  end
  return dijual
end
local titipN = 0
rapikanInventaris = function(paksa)
  if build.jualJalan or build.upJalan or build.bakatJalan or build.supJalan or (bazar and bazar.jalan) then return end
  local sisa = 90 - (os.clock() - (build.tJual or -999))
  if not paksa and sisa > 0 then
    if not build.rapiUlang then
      build.rapiUlang = true
      task.delay(sisa + 1, function() build.rapiUlang = false; pcall(rapikanInventaris) end)
    end
    return
  end
  if not (cfg.AutoJual or cfg.MailPilih) then return end
  build.jualJalan = true
  build.tJual = os.clock()
  local dijual, gold0, klaimN, unggulN, tinggal, putaran = 0, build.emas, 0, 0, 0, 0
  titipN = 0
  local ok, err = pcall(function()
    local tunggu = 0
    while build.jalan and tunggu < 40 do task.wait(0.5); tunggu += 1 end
    local M = build.model
    if not (M and M.peringkat and build.hasil) or build.dariCache then cariBuild(ambilCamp(5), build.dariCache); M = build.model end
    assert(M and M.peringkat, "build belum dihitung")
    assert(not build.dariCache, "data inventaris dari cache, buka kemah dulu")
    local maks = HP and 20 or 40
    -- 1) Auto Jual ON: kosongkan dulu gear yang sudah terbukti tidak berguna (supaya surat muat)
    if cfg.AutoJual then dijual += jualSampahTas(M, maks) end
    -- 2) surat -> tas (diperiksa), hitung ulang build dengan item baru, ulangi selama surat masih ada & tas muat
    if cfg.MailPilih then
      for r = 1, (cfg.AutoJual and 4 or 2) do
        local camp = ambilCamp(5)
        if not (camp and camp.mail and #camp.mail > 0) then break end
        local M2 = buatModel(camp)
        M2.peringkat, M2.skorItem = M.peringkat, M.skorItem
        local klaim, t, u = nilaiSurat(M2, camp)
        tinggal = t
        -- tas penuh padahal ada surat berguna: titipkan gear simpanan ke gudang lalu nilai ulang
        local nilaiTunda = t - (build.suratSampah or 0)
        if nilaiTunda > 0 and r <= 2 then
          local dipindah = titipGudang(M2, camp, nilaiTunda)
          titipN = (titipN or 0) + dipindah
          if dipindah > 0 then
            task.wait(0.5)
            camp = ambilCamp(5)
            M2 = buatModel(camp)
            M2.peringkat, M2.skorItem = M.peringkat, M.skorItem
            klaim, t, u = nilaiSurat(M2, camp)
            tinggal = t
          end
        end
        if #klaim == 0 then break end
        build.status = string.format("Mengambil %d surat ke tas untuk diperiksa...", #klaim)
        build.versi += 1
        tungguJawab({ t = "camp", op = "mail", list = klaim }, 2)
        klaimN += #klaim; unggulN += u; putaran = r
        -- periksa: build dihitung ulang dengan item yang baru masuk tas
        task.wait(0.5)
        build.sig = nil
        cariBuild(ambilCamp(5), true)
        M = build.model
        if cfg.AutoPasang and build.hasil and build.hasil.ganti > 0 then
          build.status = "Memasang gear yang lebih unggul..."
          pasangGear()
          M = build.model
        end
        -- sesudah diperiksa: yang tidak lebih unggul dijual dari tas (hanya Auto Jual ON)
        if not cfg.AutoJual then break end
        dijual += jualSampahTas(M, maks)
      end
    end
  end)
  build.jualJalan = false
  local dapat = (build.emas and gold0) and (build.emas - gold0) or nil
  local adaAksi = (klaimN + titipN + dijual) > 0
  if ok and not adaAksi then
    local M = build.model
    local nS = (M and #gearSampah(M)) or 0
    build.rapiInfo = (nS == 0) and "semua gear di tas & brankas berguna (tidak ada sampah)"
      or (cfg.AutoJual and (nS .. " gear sampah belum terjual") or (nS .. " gear sampah · nyalakan Auto Jual untuk menjual"))
  else build.rapiInfo = nil end
  local sSampah = build.suratSampah or 0
  local sBerguna = math.max(0, tinggal - sSampah)
  build.pesanJual = ok and string.format("Rapikan: surat %d masuk tas (%d lebih unggul) · %d gear dititip ke gudang · %d gear dijual%s%s%s",
    klaimN, unggulN, titipN, dijual, (dapat and dapat > 0) and (" · +" .. dapat .. " gold") or "",
    (sSampah > 0 and not cfg.AutoJual) and (" · " .. sSampah .. " gear tak berguna dibiarkan di surat (jual: Mail > SELL PICKED / nyalakan Auto Jual)") or "",
    sBerguna > 0 and (" · " .. sBerguna .. " surat berguna menunggu: tas & gudang penuh") or "")
    or ("Rapikan gagal: " .. tostring(err):gsub("^.-:%d+: ", ""))
  if ok and not adaAksi then
    build.pesanJual = "Rapikan " .. os.date("%H:%M") .. ": " .. (build.rapiInfo or "tidak ada yang perlu dirapikan")
      .. (build.pesanJualAksi and ("\nTerakhir: " .. build.pesanJualAksi) or "")
  elseif ok and adaAksi then build.pesanJual = build.pesanJual .. " · " .. os.date("%H:%M"); build.pesanJualAksi = build.pesanJual end
  log(build.pesanJual)
  build.versi += 1
  if ok and dijual > 0 then task.wait(1); cariBuild(ambilCamp(5)) end
end

-- dengarkan data camp: hitung ulang otomatis saat inventaris berubah
pcall(function()
  local ev = PO2.Remotes:FindFirstChild("Event")
  hubung(ev.OnClientEvent, function(m)
    if type(m) ~= "table" then return end
    if m.t == "camp" and type(m.items) == "table" and m.gear then
      -- simpan salinan data karakter: dipakai di server run (di sana inventaris tidak dikirim)
      if os.clock() - (build.tCache or -99) > (HP and 300 or 60) then
        build.tCache = os.clock()
        task.spawn(function() pcall(function() fs.tulis("AutoKK/camp_cache.json", HttpService:JSONEncode(m)) end) end)
      end
      build.camp = m
      build.campBaru = m
      build.emas = num(m.gold) or build.emas
      -- surat baru (jumlah berubah): ambil ke tas walau inventaris lain sama / jeda build belum lewat
      local nMail = type(m.mail) == "table" and #m.mail or 0
      if cfg.MailPilih and nMail > 0 and nMail ~= build.nMail then
        build.nMail = nMail
        task.delay(HP and 8 or 3, function() if not build.jalan then pcall(rapikanInventaris) end end)
      elseif nMail == 0 then build.nMail = 0 end
      if cfg.AutoBuild and not build.jalan and not build.jualJalan and os.clock() - build.tLast > nilaiAuto(cfg.JedaBuild, 20, 6) then
        task.spawn(function()
          local sama = cariBuild(m)
          if not sama then pcall(build.pasangBilaPerlu) end
          if (cfg.AutoJual or (cfg.MailPilih and type(m.mail) == "table" and #m.mail > 0)) and (not sama or not build.tJual) then
            task.spawn(rapikanInventaris)
          end
          local b = build.hasil and build.hasil.bakat
          -- poin bakat menganggur (mis. sesudah reset): nyalakan otomatis, gratis; maks sekali per menit
          if cfg.AutoBakat and b and b.bebas > 0 and not build.bakatJalan and os.clock() - (build.bakatAuto or -99) > 60 then
            build.bakatAuto = os.clock()
            aturBakat()
          end
          if cfg.AutoUpgrade and cfg.UpgradePotensi ~= false and type(build.potensi) == "table" and not build.upJalan
            and os.clock() - (build.potAuto or -99) > 300 then
            for _, p in ipairs(build.potensi) do
              if p.modeIni and p.naik >= 1 then build.potAuto = os.clock(); task.spawn(upgradeGear) break end
            end
          end
          local sp = build.support
          if cfg.AutoSupport and sp and sp.beda > 0 and sp.naik > 2 and os.clock() - (build.supAuto or -99) > 120 then
            build.supAuto = os.clock()
            aturSupport()
          end
        end)
      end
    elseif m.t == "duelView" then
      pcall(olahDuel, m.v)
    elseif m.t == "campDelta" then
      if type(m.set) == "table" and m.set.notice then build.notice = tostring(m.set.notice) end
      if type(m.set) == "table" and num(m.set.gold) then build.emas = m.set.gold; if build.camp then build.camp.gold = m.set.gold end end
      if type(m.set) == "table" and type(m.set.market) == "table" and type(m.set.market.browse) == "table" then
        bazar.daftar = m.set.market; bazar.baru = m.set.market
      end
      if type(m.set) == "table" and num(m.set.attrPts) then build.ptsDelta = m.set.attrPts; if build.camp then build.camp.attrPts = m.set.attrPts end end
      if cfg.AutoBuild and type(m.items) == "table" and ((m.items.put and #m.items.put > 0) or (m.items.gone and #m.items.gone > 0)) then
        build.kotor = os.clock()
      end
    end
  end)
  task.spawn(function()
    task.wait(4)
    if cfg.AutoBuild and hidup then
      cariBuild()
      if (cfg.AutoJual or cfg.MailPilih) and build.hasil then task.delay(HP and 15 or 5, function() pcall(rapikanInventaris) end) end
    end
    while hidup do
      task.wait(3)
      if build.kotor and os.clock() - build.kotor > nilaiAuto(cfg.JedaBuild, 20, 12) and not build.jalan and not build.jualJalan and cfg.AutoBuild then
        build.kotor = nil
        cariBuild()
      end
    end
  end)
end)

end   -- akhir blok
--------------------------------------------------------------------- 10g. ECLIPSE · UMBRA · GODSPIRE · LEGACY · ALTAR
-- Semua perintah sama dengan tombol game:
--   Umbra   {t='camp', op='umbra', u='route', ids} · {u='unlight', id}   (aturan resmi Umbra.canLight / pathTo)
--   Legacy  {t='camp', op='legacy', act='raise'}
--   Eclipse {t='camp', op='start', act, mode='eclipse'|'eclipseRush', ecl}
--   Spire   {t='spire', op='view'|'fight', floor|'buy', id}
--   Abyss   {t='spire', op='abStart', from|'abFight'|'abPick', id|'abChoose', c}
local GS = { status = "Menunggu data...", log = {}, v = nil, tView = -99, tAksi = -99, gagal = {}, umbra = nil,
  umbraTeks = "", crucTeks = "", abyssTeks = "", eclTeks = "", legacyTeks = "", dalamBattle = false, tSelesai = -99 }
-- hitungan gagal Crucible disimpan 12 jam (tidak mengulang lantai yang belum mampu setelah reload)
GS.GAGAL_FILE = "AutoKK/crucible_gagal.json"
pcall(function()
  if isfile and isfile(GS.GAGAL_FILE) then
    local d = HttpService:JSONDecode(readfile(GS.GAGAL_FILE))
    if type(d) == "table" and os.time() - (tonumber(d.t) or 0) < 12 * 3600 and type(d.g) == "table" then
      for f, n in pairs(d.g) do GS.gagal[tonumber(f) or f] = tonumber(n) end
    end
  end
end)
GS.simpanGagal = function()
  pcall(function()
    local g = {}
    for f, n in pairs(GS.gagal) do g[tostring(f)] = n end
    writefile(GS.GAGAL_FILE, HttpService:JSONEncode({ t = os.time(), g = g }))
  end)
end
do
local Umbra = PO2 and PO2:FindFirstChild("Umbra") and req(PO2.Umbra)
local UD = PO2 and PO2:FindFirstChild("UmbraData") and req(PO2.UmbraData)
local SpireData = PO2 and PO2:FindFirstChild("SpireData") and req(PO2.SpireData)
local AbyssData = PO2 and PO2:FindFirstChild("AbyssData") and req(PO2.AbyssData)

local function kirim(p)
  if not CmdRemote then return false end
  return pcall(function() CmdRemote:FireServer(p) end)
end
local function catat(s)
  GS.status = s
  log("GS: " .. s)
  table.insert(GS.log, 1, os.date("%H:%M ") .. s)
  while #GS.log > 10 do table.remove(GS.log) end
end
local function campNow() return build.campBaru or build.camp end
local function segarkanCamp(tunggu)
  local lama = build.camp
  kirim({ t = "camp", op = "cvFull" })
  local t0 = os.clock()
  while tunggu and os.clock() - t0 < 6 and build.camp == lama do task.wait(0.2) end
  return build.camp
end
local function hitung(t) local n = 0 for _ in pairs(t or {}) do n += 1 end return n end
local function salin(t) local o = {} for k, v in pairs(t) do o[k] = v end return o end

------------------------------------------------------------------ UMBRA
-- nilai tiap 1 poin stat (perkiraan % kekuatan efektif). Auto Perfect hampir selalu PERFECT -> stat perfect bernilai tinggi.
local BOBOT = {
  u_perfect = 0.9, u_boss = 0.75, u_crit = 0.3, u_exec = 0.45, u_high = 0.55, u_low = 0.2, u_skill = 0.6, u_art = 0.25,
  u_basic = 0.35, u_open = 0.35, u_aoe = 0.15, u_dot = 0.1, u_first = 0.1, u_counter = 0.35,
  u_heavy = 0.45, u_ub = 0.4, u_good = 0.05, u_lowdr = 0.35, u_dr = 1.1, u_hp = 1.0,
  barrier = 0.6, regen = 3, leech = 3, heal = 0.25, brk = 0.35, flow = 0.9, energy0 = 12,
}
-- keystone: nilai setara % (sudah dikurangi harganya). Tempo kuat karena Auto Perfect.
local KS_NILAI = {
  ks_u_pdark = 28, ks_u_unbroken = 32, ks_u_perpetual = 14, ks_u_instant = 24, ks_u_flare = 10, ks_u_longnight = 18,
  ks_u_redtide = 4, ks_u_horizon = 4, ks_u_plague = 0, ks_u_mirror = 10, ks_u_supernova = 14, ks_u_totality = 5,
  ks_u_nightever = 16, ks_u_noon = 12, ks_u_dilation = 12, ks_u_ironsun = 10, ks_u_wall = 18, ks_u_blacksun = 10,
  ks_u_diamond = 24, ks_u_forged = 14, ks_u_hunger = 0, ks_u_witness = 8, ks_u_channel = 3, ks_u_bsky = 0,
  ks_u_bloodecl = 6, ks_u_scrown = 6, ks_u_debt = 3, ks_u_rotstars = 0, ks_u_longrot = 0, ks_u_carrion = 0,
  ks_u_coronal = 6, ks_u_pstars = 0,
}
local KS_BERTAHAN = { ks_u_longnight = true, ks_u_wall = true, ks_u_nightever = true, ks_u_ironsun = true, ks_u_mirror = true, ks_u_forged = true }
local function bobot(st)
  local fam = UD and UD.FAMILY and UD.FAMILY[st] or "EXIST"
  local m = cfg.BuildMode
  local w = BOBOT[st] or 0.2
  if fam == "DAMAGE" then
    w *= (m == "op" and 1.35) or (m == "tank" and 0.6) or 1
    if m == "bos" and st == "u_boss" then w *= 1.6 end
  elseif fam == "GUARD" or fam == "VIGOR" then
    w *= (m == "tank" and 1.7) or (m == "op" and 0.6) or 1.15
  end
  return w, fam
end
local function nilaiLit(lit, best, cls)
  if not (Umbra and UD) then return 0 end
  local ok, b = pcall(Umbra.bonusOf, lit, best, cls)
  local v = 0
  if ok and type(b) == "table" then
    local okT, tot = pcall(Umbra.totals, b)
    for st, x in pairs(type(b.s) == "table" and b.s or {}) do
      local w, fam = bobot(st)
      local k = 1
      local T = okT and type(tot) == "table" and tot[fam]
      if T and (num(T.sum) or 0) > 0 then k = (num(T.eff) or T.sum) / T.sum end   -- batas lunak (soft cap) resmi
      v += (num(x) or 0) * w * k
    end
  end
  for id in pairs(lit) do
    local n = UD.BY_ID[id]
    if n and n.k == "keystone" then
      local kv = KS_NILAI[n.key] or 3
      if KS_BERTAHAN[n.key] then kv *= (cfg.BuildMode == "tank" and 1.4) or (cfg.BuildMode == "op" and 0.6) or 1 end
      v += kv
    elseif n and n.k == "sigil" then v += 15 end
  end
  return v
end
local function litDari(c)
  local u = type(c) == "table" and c.umbra
  local L = {}
  if type(u) == "table" and type(u.lit) == "table" then
    for k, x in pairs(u.lit) do
      if type(x) == "string" then L[x] = true elseif x == true then L[k] = true end
    end
  end
  return L
end
-- salinan camp untuk fungsi resmi Umbra: Umbra.state() membuang entri lit yang bukan `true`,
-- padahal server mengirim lit sebagai DAFTAR id -> memanggilnya pada camp asli menghapus semua bintang menyala.
local function salinUmbra(c)
  local c2 = table.clone(c)
  c2.umbra = table.clone(c.umbra)
  c2.umbra.lit = litDari(c)
  c2.umbra.plan = {}
  return c2
end
-- BFS seperti Umbra.pathTo: dari bintang menyala / akar, lewat bintang terbuka; keystone/sigil/corona tidak bisa dilewati
-- batas resmi (Umbra.canLight): maks ksMax(best) keystone biasa, maks APEX_MAX apex
local function bolehKeystone(n, L, best)
  if n.k ~= "keystone" then return true end
  local nK, nA = 0, 0
  for id in pairs(L) do
    local m = UD.BY_ID[id]
    if m and m.k == "keystone" then if m.apex then nA += 1 else nK += 1 end end
  end
  if n.apex then return nA < (num(Umbra.APEX_MAX) or 1) end
  if not Umbra.KS_MAX then return true end
  local okM, mx = pcall(Umbra.ksMax, best)
  return nK < ((okM and num(mx)) or 2)
end
local function jangkau(L, best, cls, batas)
  local N = UD.N
  local parent, dist, antri, kepala = {}, {}, {}, 1
  for i, n in ipairs(N) do
    if not L[n.id] and not Umbra.lockOf(n, best, cls) and bolehKeystone(n, L, best) then
      local dekat = n.root
      if not dekat then for _, j in ipairs(n.l or {}) do if N[j] and L[N[j].id] then dekat = true break end end end
      if dekat then dist[i] = 1; table.insert(antri, i) end
    end
  end
  while kepala <= #antri do
    local i = antri[kepala]; kepala += 1
    local n = N[i]
    if dist[i] < batas and n.k ~= "keystone" and n.k ~= "sigil" and n.k ~= "corona" then
      for _, j in ipairs(n.l or {}) do
        local m = N[j]
        if m and not dist[j] and not L[m.id] and not Umbra.lockOf(m, best, cls) and bolehKeystone(m, L, best) then
          dist[j] = dist[i] + 1; parent[j] = i; table.insert(antri, j)
        end
      end
    end
  end
  return dist, parent
end
local function jalurKe(i, parent)
  local p = {}
  while i do table.insert(p, 1, UD.N[i].id); i = parent[i] end
  return p
end
-- rencana: rakus berdasarkan nilai per poin, cakrawala = poin bebas + 8 (arah ke keystone/notable berikutnya)
local function rencana(L0, best, cls, poin, ekstra)
  local L = salin(L0)
  local urutan, langkahN = {}, 0
  local horizon = poin + (ekstra or 8)
  while #urutan < horizon do
    local v0 = nilaiLit(L, best, cls)
    local dist, parent = jangkau(L, best, cls, math.min(8, horizon - #urutan))
    local terbaik, pilihJ = 0, nil
    for i, d in pairs(dist) do
      local p = jalurKe(i, parent)
      local L2 = salin(L)
      local sah = true
      for _, id in ipairs(p) do
        local okC, bisa = pcall(Umbra.canLight, id, L2, best, cls, 999)
        if okC and bisa == false then sah = false break end
        L2[id] = true
      end
      local g = sah and (nilaiLit(L2, best, cls) - v0) / #p or 0
      if sah and g > terbaik + 1e-6 then terbaik, pilihJ = g, p end
      langkahN += 1
      if langkahN % 60 == 0 then task.wait() end
    end
    if not pilihJ then break end
    for _, id in ipairs(pilihJ) do
      if #urutan < horizon then L[id] = true; table.insert(urutan, id) end
    end
  end
  return urutan, nilaiLit(L, best, cls)
end
local function namaBintang(id)
  local n = UD and UD.BY_ID[id]
  if not n then return tostring(id) end
  if n.nm then return n.nm end
  local s = {}
  for st, x in pairs(n.st or {}) do
    local t = UD.STAT_TEXT and UD.STAT_TEXT[st] or st
    table.insert(s, (t:gsub("{v}", tostring(x))))
  end
  return table.concat(s, ", ")
end
GS.cariUmbra = function(c)
  c = c or campNow()
  if not (Umbra and UD and type(c) == "table" and type(c.umbra) == "table") then GS.umbraTeks = "Data Umbra belum ada (buka di home)." return nil end
  local L = litDari(c)
  local best = Umbra.best(c)
  local cls = c.class or c.kit
  local poin = (num(Umbra.points(c)) or 0) - hitung(L)
  -- rencana mahal (ratusan poin sesudah reset): pakai ulang bila pohon/poin/Eclipse/kelas/mode sama
  local kunci = {}
  for id in pairs(L) do table.insert(kunci, id) end
  table.sort(kunci)
  kunci = table.concat(kunci, ",") .. "|" .. tostring(poin) .. "|" .. tostring(best) .. "|" .. tostring(cls) .. "|" .. tostring(cfg.BuildMode)
  if GS.umbra and GS.umbraKunci == kunci then return GS.umbra end
  GS.umbraTeks = string.format("Menghitung rencana Umbra (%d poin bebas)...", math.max(poin, 0))
  -- tukar tanpa reset: padamkan bintang ujung yang nilainya rendah (biaya 100 gold x bintang menyala) bila penggantinya jauh lebih baik
  local tukar = {}
  local Lk = salin(L)
  local biaya = (num(Umbra.UNLIGHT_GOLD) or 100) * hitung(L)
  for _ = 1, 3 do
    local vL = nilaiLit(Lk, best, cls)
    local terburuk, idB, rugi = nil, nil, math.huge
    for id in pairs(Lk) do
      if Umbra.connected(Lk, id) then
        local L2 = salin(Lk); L2[id] = nil
        local r = vL - nilaiLit(L2, best, cls)
        if r < rugi then rugi, idB = r, id end
      end
    end
    if not idB then break end
    local L2 = salin(Lk); L2[idB] = nil
    local alt = rencana(L2, best, cls, 1, 0)
    local L3 = salin(L2)
    for _, id in ipairs(alt) do L3[id] = true end
    local untung = nilaiLit(L3, best, cls) - vL
    if #alt == 1 and alt[1] ~= idB and untung > 0.5 and (build.emas or 0) > biaya * 5 then
      table.insert(tukar, { padam = idB, nyala = alt[1], untung = untung })
      Lk = L3
    else break end
  end
  -- rencana dari pohon SESUDAH tukar (jumlah poin sama)
  local urutan = rencana(Lk, best, cls, math.max(poin, 0), 8)
  local h = { L = L, best = best, cls = cls, poin = poin, urutan = urutan, tukar = tukar, biaya = biaya,
    nilai = nilaiLit(L, best, cls), resetCost = num(c.umbra.resetCost) }
  GS.umbra = h
  GS.umbraKunci = kunci
  GS._nilai = function(L2) return nilaiLit(L2, best, cls) end
  local baris = { string.format("Poin: %d dari %d · bebas %d · Eclipse terbaik %d",
    hitung(L), num(Umbra.points(c)) or 0, math.max(poin, 0), best) }
  local lit = {}
  for id in pairs(L) do table.insert(lit, namaBintang(id)) end
  table.insert(baris, "Menyala: " .. (#lit > 0 and table.concat(lit, " · ") or "-"))
  for _, t in ipairs(tukar) do
    table.insert(baris, string.format("TUKAR (tanpa reset): padamkan %s -> nyalakan %s (+%.1f)", namaBintang(t.padam), namaBintang(t.nyala), t.untung))
  end
  if #urutan > 0 then
    local s = {}
    for i, id in ipairs(urutan) do
      if i > 10 then break end
      table.insert(s, (i <= poin and "● " or "○ ") .. namaBintang(id))
    end
    table.insert(baris, "Rencana (● = sekarang, ○ = poin berikutnya):\n" .. table.concat(s, "\n"))
  else
    table.insert(baris, "Tidak ada bintang terbuka yang menambah build. Naikkan Eclipse untuk membuka cincin berikutnya.")
  end
  GS.umbraTeks = table.concat(baris, "\n")
  return h
end
-- tunggu camp yang jumlah bintang menyalanya berubah dari n0 (cvFull diulang)
local function tungguLit(n0, batas)
  local t0, c = os.clock(), nil
  repeat
    c = segarkanCamp(true)
    if c and hitung(litDari(c)) ~= n0 then return c end
    task.wait(0.6)
  until os.clock() - t0 > (batas or 9)
  return c
end
GS.aturUmbra = function()
  if GS.umbraJalan then return end
  GS.umbraJalan = true
  local ok, err = pcall(function()
    local c = segarkanCamp(true)
    GS.umbraKunci = nil
    local h = GS.cariUmbra(c)
    if not h then catat("Umbra: data belum ada") return end
    local n0 = hitung(h.L)
    for _, t in ipairs(h.tukar) do
      local nA = hitung(litDari(c))
      kirim({ t = "camp", op = "umbra", u = "unlight", id = t.padam })
      c = tungguLit(nA, 6)
      kirim({ t = "camp", op = "umbra", u = "route", ids = { t.nyala } })
      c = tungguLit(hitung(litDari(c)), 6)
      catat("Umbra: tukar " .. namaBintang(t.padam) .. " -> " .. namaBintang(t.nyala))
    end
    local potong = math.max(1, math.min(40, (num(Umbra.ROUTE_MAX) or 80) - 5))
    local nAkhir, ditolak = hitung(litDari(c)), nil
    n0 = math.min(n0, nAkhir)
    -- ulangi: rencana dari data server terbaru -> ambil awalan yang lolos Umbra.route -> kirim -> tunggu
    for _ = 1, 12 do
      GS.umbraKunci = nil
      h = GS.cariUmbra(c)
      if not h or h.poin <= 0 then break end
      local ids = {}
      for i = 1, math.min(h.poin, #h.urutan, potong) do table.insert(ids, h.urutan[i]) end
      if #ids == 0 then break end
      -- validasi resmi; bila bintang ke-k ditolak, kirim k-1 bintang pertama saja
      local okR, res, why = pcall(Umbra.route, salinUmbra(c), ids, h.cls)
      if okR and res == nil then
        local k = tonumber(tostring(why):match("^Star (%d+) of the route"))
        if k and k > 1 then
          for j = #ids, k, -1 do table.remove(ids, j) end
        else
          ditolak = tostring(why) break
        end
      end
      build.notice = nil
      kirim({ t = "camp", op = "umbra", u = "route", ids = ids })
      local c2 = tungguLit(nAkhir, 9)
      local n1 = c2 and hitung(litDari(c2)) or nAkhir
      if n1 <= nAkhir then ditolak = tostring(build.notice or "server tidak menjawab") break end
      c, nAkhir = c2, n1
    end
    if nAkhir > n0 then catat(string.format("Umbra: %d bintang dinyalakan", nAkhir - n0)) end
    if ditolak then catat("Umbra: berhenti (" .. ditolak .. ")") end
    GS.umbraKunci = nil
    GS.cariUmbra(c)
  end)
  if not ok then catat("Umbra galat: " .. tostring(err)) end
  GS.umbraJalan = false
end

------------------------------------------------------------------ FORM (pohon kelas: {t='talents', op='claim'|'route', form})
-- Super (tier 2) = rute aktif; Ultra (tier 3) dipasang di atasnya. Klaim bila semua syarat terpenuhi.
GS.aturForm = function(c)
  if type(c) ~= "table" or type(c.tree) ~= "table" then return false end
  local F = Data and Data.Forms or {}
  local un = type(c.unlocked) == "table" and c.unlocked or {}
  GS.tFormId = GS.tFormId or {}
  local function simpul(f)
    for _, cab in pairs(c.tree) do
      if type(cab) == "table" then
        for _, n in pairs(cab) do if type(n) == "table" and n.id then f(n) end end
      end
    end
  end
  local aksi = nil
  -- 1) klaim form yang semua syaratnya terpenuhi
  simpul(function(n)
    if aksi or un[n.id] or n.state == "unlocked" then return end
    local penuh, ada = true, false
    for _, r in pairs(type(n.rows) == "table" and n.rows or {}) do
      ada = true
      if (num(r.have) or 0) < (num(r.n) or 1) then penuh = false end
    end
    if ada and penuh and os.clock() - (GS.tFormId[n.id] or -999) > 300 then aksi = { op = "claim", form = n.id } end
  end)
  -- 2) pasang Ultra terkuat yang sudah dimiliki; Super: pertahankan, atau pilih bila belum ada
  if not aksi then
    local ultra, superB = nil, nil
    simpul(function(n)
      local fd = F[n.id] or {}
      local t = num(fd.tier) or 0
      if un[n.id] or n.state == "unlocked" then
        if t >= 3 and fd.parent == c.active and not n.active and not ultra then ultra = n.id end
        if t == 2 and not superB then superB = n.id end
      end
    end)
    if not c.active and superB then aksi = { op = "route", form = superB }
    elseif ultra and os.clock() - (GS.tFormId[ultra] or -999) > 300 then aksi = { op = "route", form = ultra } end
  end
  if not aksi then return false end
  GS.tFormId[aksi.form] = os.clock()
  kirim({ t = "talents", op = aksi.op, form = aksi.form })
  local nm = (F[aksi.form] and F[aksi.form].name) or aksi.form
  catat(string.format("Form: %s %s", aksi.op == "claim" and "klaim" or "pasang", tostring(nm)))
  task.wait(1.5)
  segarkanCamp(true)
  return true
end

------------------------------------------------------------------ LEGACY (Hall of Heroes)
GS.cekLegacy = function(c)
  c = c or campNow()
  local lg = type(c) == "table" and c.legacy
  if type(lg) ~= "table" then GS.legacyTeks = "-" return end
  local emas = num(c.gold) or build.emas or 0
  GS.legacyTeks = string.format("Rank %d · ×%.3f semua stat · Glory %d · naik: %d Glory + %s Gold",
    num(lg.rank) or 0, num(lg.mult) or 1, num(lg.glory) or 0, num(lg.cost) or 0, fmt(num(lg.gold) or 0))
  return lg, emas
end
GS.naikLegacy = function(maks)
  if GS.legacyJalan then return end
  GS.legacyJalan = true
  pcall(function()
    local n = 0
    for _ = 1, maks or 5 do
      local c = campNow()
      local lg, emas = GS.cekLegacy(c)
      if not lg then break end
      local okG = (num(lg.glory) or 0) >= (num(lg.cost) or math.huge)
      local okE = emas * (cfg.BudgetLegacy or 0.8) >= (num(lg.gold) or math.huge)
      if not (okG and okE) then break end
      local r0 = num(lg.rank)
      kirim({ t = "camp", op = "legacy", act = "raise" })
      local c2 = segarkanCamp(true)
      local r1 = c2 and type(c2.legacy) == "table" and num(c2.legacy.rank)
      if not (r1 and r0 and r1 > r0) then catat("Legacy: ditolak server (" .. tostring(build.notice or "?") .. ")") break end
      n += 1
      catat(string.format("Legacy naik ke rank %d (×%.3f)", r1, num(c2.legacy.mult) or 0))
    end
    GS.cekLegacy()
  end)
  GS.legacyJalan = false
end

------------------------------------------------------------------ GODSPIRE: view, altar
local function mintaView()
  GS.tView = os.clock()
  kirim({ t = "spire", op = "view" })
end
local function cariItemTas(id)
  local c = campNow()
  if type(c) ~= "table" or type(c.items) ~= "table" then return nil end
  for _, it in pairs(c.items) do
    if type(it) == "table" and it.id == id and (it.loc == nil or it.loc == "bag") then return it end
  end
end
GS.altar = function()
  local v, c = GS.v, campNow()
  if type(v) ~= "table" or type(c) ~= "table" then return end
  local ichor = num(v.ichor) or 0
  local hati = num(c.hearts) or 3
  local function slot(id)
    for _, a in pairs(type(v.altar) == "table" and v.altar or {}) do if type(a) == "table" and a.id == id then return a end end
  end
  -- 1) heart crystal: kembalikan heart yang hilang (maks 3)
  if hati < 3 then
    local it = cariItemTas("heart_crystal")
    if it and it.uid then
      kirim({ t = "camp", op = "useItem", uid = it.uid })
      catat("Altar: Heart Crystal dipakai (heart " .. hati .. " -> " .. (hati + 1) .. ")")
      task.wait(1.5); segarkanCamp(false)
      return true
    end
    local a = slot("heart_crystal")
    if a and (num(a.left) or 0) > 0 and ichor >= (num(a.cost) or 35) then
      kirim({ t = "spire", op = "buy", id = "heart_crystal" })
      catat("Altar: beli Heart Crystal (" .. tostring(a.cost) .. " ichor)")
      task.wait(1.5); segarkanCamp(true); mintaView()
      return true
    end
  end
  -- 2) Glory Ember: Glory untuk Legacy (sisakan ichor untuk heart crystal bila heart kurang)
  local cadangan = hati < 3 and 35 or 0
  local a = slot("glory_ember")
  if cfg.AutoAltarGlory and a and (num(a.left) or 0) > 0 and ichor - cadangan >= (num(a.cost) or 120) then
    kirim({ t = "spire", op = "buy", id = "glory_ember" })
    catat("Altar: beli Glory Ember (" .. tostring(a.cost) .. " ichor)")
    task.wait(1.5); segarkanCamp(false); mintaView()
    return true
  end
end

------------------------------------------------------------------ CRUCIBLE (12 lantai, bintang SLAY / SWIFT / OATH)
local OATH_ID = {}
if SpireData and type(SpireData.OATHS) == "table" then
  for _, o in pairs(SpireData.OATHS) do if type(o) == "table" then OATH_ID[o.name] = o.id end end
end
local function band(a, b) return bit32.band(math.floor(num(a) or 0), b) ~= 0 end
GS.pilihLantai = function(v)
  if type(v) ~= "table" or type(v.floors) ~= "table" then return nil end
  for f = 1, 12 do
    local fl = v.floors[f] or v.floors[tostring(f)]
    if type(fl) == "table" and not fl.locked and (num(fl.st) or 0) < 7 and (GS.gagal[f] or 0) < (cfg.CrucibleCoba or 2) then
      return f, fl
    end
  end
end
GS.teksCrucible = function(v)
  if type(v) ~= "table" or type(v.floors) ~= "table" then GS.crucTeks = "Buka Godspire / tunggu data." return end
  local baris = { string.format("Bintang %s/%s · Reign: %s", tostring(v.stars), tostring(v.maxStars),
    type(v.reign) == "table" and tostring(v.reign.name) or "-") }
  for f = 1, 12 do
    local fl = v.floors[f] or v.floors[tostring(f)]
    if type(fl) == "table" then
      local s = (band(fl.st, 1) and "★" or "☆") .. (band(fl.st, 2) and "★" or "☆") .. (band(fl.st, 4) and "★" or "☆")
      table.insert(baris, string.format("%2d. %s %s · par %s · ancaman %s%s%s", f, s, tostring(fl.name), tostring(fl.par),
        fmt(num(fl.threat) or 0), fl.locked and " · TERKUNCI" or "", (GS.gagal[f] or 0) > 0 and (" · kalah " .. GS.gagal[f] .. "x") or ""))
    end
  end
  for i, ci in pairs(type(v.circles) == "table" and v.circles or {}) do
    if type(ci) == "table" then
      table.insert(baris, string.format("Lingkar %s: OATH %s · %s / %s", tostring(i),
        type(ci.oath) == "table" and tostring(ci.oath.name) or "-", type(ci.bane) == "table" and tostring(ci.bane.name) or "-",
        type(ci.boon) == "table" and tostring(ci.boon.name) or "-"))
    end
  end
  GS.crucTeks = table.concat(baris, "\n")
end
local function lawanCrucible(v)
  local f, fl = GS.pilihLantai(v)
  if not f then return false end
  local ci = type(v.circles) == "table" and (v.circles[fl.circle] or v.circles[tostring(fl.circle)]) or nil
  local oathNama = ci and type(ci.oath) == "table" and ci.oath.name
  an.atur = { jenis = "crucible", floor = f, par = num(fl.par), oath = oathNama and OATH_ID[oathNama],
    oathNama = oathNama, perluSwift = not band(fl.st, 2), perluOath = not band(fl.st, 4), t = os.clock(),
    breaks = 0, darah = false, st0 = num(fl.st) or 0 }
  GS.lantai = f
  GS.aturTerakhir = an.atur
  catat(string.format("Crucible: lantai %d %s (par %s, oath %s)", f, tostring(fl.name), tostring(fl.par), tostring(oathNama)))
  kirim({ t = "spire", op = "fight", floor = f })
  return true
end

------------------------------------------------------------------ INVERTED ABYSS (satu nyawa, HP terbawa)
local POWER_NILAI = {
  emptycrown = 100, eclipseheart = 98, worldspine = 95, grace = 92, devouring = 90, suneater = 70,
  tide = 60, chassis = 58, titanguard = 55, hunger = 54, rebirth = 52, heartwood = 50, wind = 48,
  firstwound = 44, bulwark = 42, fullmoon = 40, edge = 38, breaker = 36, longnight = 34, artofwar = 26,
  overclock = 30, firstlight = 22, hollow = 18, bloodprice = 15,
}
local function nilaiPower(p)
  local id = type(p) == "table" and (p.id or p.power) or p
  local x = POWER_NILAI[id] or 20
  if cfg.BuildMode == "tank" and (id == "chassis" or id == "titanguard" or id == "heartwood" or id == "bulwark") then x += 15 end
  if cfg.BuildMode == "op" and (id == "fullmoon" or id == "edge" or id == "breaker" or id == "bloodprice") then x += 12 end
  return x, id
end
GS.teksAbyss = function(v)
  local a = type(v) == "table" and v.abyss
  if type(a) ~= "table" then GS.abyssTeks = "Buka Godspire / tunggu data." return end
  local run = type(a.run) == "table" and a.run or nil
  local baris = { string.format("Terdalam minggu ini: %s · rekor %s · ichor %s", tostring(a.best), tostring(a.pb), tostring(v.ichor)) }
  if run then
    table.insert(baris, string.format("RUN aktif: lantai %s · HP %d%%", tostring(run.floor), math.floor((num(run.hp) or 1) * 100)))
    local ps = {}
    for _, p in pairs(type(run.powers) == "table" and run.powers or {}) do table.insert(ps, tostring(p.name or p.id)) end
    if #ps > 0 then table.insert(baris, "Stolen Powers: " .. table.concat(ps, ", ")) end
  else
    table.insert(baris, "Tidak ada run aktif.")
  end
  local nx = type(a.next) == "table" and a.next or nil
  if nx then
    local bs = {}
    for _, b in pairs(type(nx.bosses) == "table" and nx.bosses or {}) do table.insert(bs, string.format("%s (%s)", tostring(b.name), fmt(num(b.threat) or 0))) end
    table.insert(baris, string.format("Berikut: lantai %s %s · %s · %s", tostring(nx.n), tostring(nx.kind), tostring(nx.band), table.concat(bs, ", ")))
    if nx.corruptText then table.insert(baris, "Korupsi: " .. tostring(nx.corruptText)) end
  end
  GS.abyssTeks = table.concat(baris, "\n")
end
-- daftar pilihan power yang sedang ditawarkan (bentuk data bisa berbeda: run.pick / run.drafting / a.draft)
local function tawaranPower(a, run)
  for _, src in ipairs({ run and run.pick, run and run.drafting, run and run.offer, a.draft, a.pick, a.offer }) do
    if type(src) == "table" then
      local list = {}
      for _, p in pairs(src) do
        if type(p) == "table" and (p.id or p.power) then table.insert(list, p)
        elseif type(p) == "string" then table.insert(list, p) end
      end
      if #list > 0 then return list end
    end
  end
end
local function lawanAbyss(v)
  local a = type(v) == "table" and v.abyss
  if type(a) ~= "table" or a.open == false then return false end
  local run = type(a.run) == "table" and a.run or nil
  if not run then
    if not cfg.AbyssUlang and GS.abyssPernah then return false end
    local from, kept = 1, -1
    for i, s in pairs(type(a.starts) == "table" and a.starts or {}) do
      local inf = type(a.startInfo) == "table" and a.startInfo[i] or {}
      local k = num(type(inf) == "table" and inf.kept) or 0
      if num(s) and (num(s) > from or (num(s) == from and k > kept)) then from, kept = num(s), k end
    end
    catat("Abyss: mulai dari lantai " .. from)
    GS.abyssPernah = true
    kirim({ t = "spire", op = "abStart", from = from })
    return true
  end
  -- pilih Stolen Power
  local tawar = tawaranPower(a, run)
  if tawar then   -- run.pick ada = pilihan menunggu (draftLeft bisa 0 untuk pilihan Pantheon)
    local best, bid = -1, nil
    for _, p in ipairs(tawar) do local x, id = nilaiPower(p) if x > best then best, bid = x, id end end
    if bid then
      catat("Abyss: ambil power " .. tostring(bid))
      kirim({ t = "spire", op = "abPick", id = bid })
      return true
    end
  end
  -- portent (sanctuary / wager)
  local nx = type(a.next) == "table" and a.next or {}
  local por = nx.portent or run.portent
  local pid = type(por) == "table" and (por.id or por.kind) or por
  local hp = num(run.hp) or 1
  if pid == "sanctuary" then
    local c = hp < 0.6 and "heal" or "power"
    catat("Abyss: Sanctuary -> " .. c)
    kirim({ t = "spire", op = "abChoose", c = c })
    return true
  elseif pid == "wager" then
    local c = hp >= 0.7 and "pay" or "fight"
    catat("Abyss: Wager -> " .. c)
    kirim({ t = "spire", op = "abChoose", c = c })
    return true
  end
  an.atur = { jenis = "abyss", t = os.clock(), hp0 = hp }
  catat(string.format("Abyss: lawan lantai %s (HP %d%%)", tostring(nx.n or run.floor), math.floor(hp * 100)))
  kirim({ t = "spire", op = "abFight" })
  return true
end

------------------------------------------------------------------ ECLIPSE RIFT
GS.teksEclipse = function(c)
  c = c or campNow()
  local e = type(c) == "table" and c.eclipse
  if type(e) ~= "table" then GS.eclTeks = "Data Eclipse belum ada." return end
  local acts = {}
  for _, a in pairs(type(e.acts) == "table" and e.acts or {}) do table.insert(acts, tostring(a)) end
  local M = Modes and Modes.forRun and select(2, pcall(Modes.forRun, "eclipse", num(e.level) or 1))
  local s = string.format("Level %s (terbaik %s) · rantai %s/3 · heart %s\nAct hari ini: %s (kekuatan min Act %s)",
    tostring(e.level), tostring(e.best), tostring(e.done), tostring(c.hearts), table.concat(acts, ", "), tostring(e.minAct))
  if type(M) == "table" then s ..= string.format("\nMusuh: HP ×%.2f · damage ×%.2f (Nightmare ×2.6 / ×2.1)", num(M.hp) or 0, num(M.dmg) or 0) end
  if GS.eclBerhenti then s ..= "\n! Auto Eclipse berhenti: " .. GS.eclBerhenti end
  do
    local r = rute.bacaRun()
    local batas = tonumber(cfg.EclKali) or 0
    s = s .. string.format("\nRun %s di %s: %d selesai (%d menang)%s", cfg.EclRush and "Boss Rush" or "3 act",
      (tonumber(cfg.EclLevel) or 0) > 0 and ("E" .. cfg.EclLevel) or "level tertinggi", tonumber(r.n) or 0, tonumber(r.menang) or 0,
      batas > 0 and (" dari " .. batas) or "")
  end
  GS.eclTeks = s
end
local function pilihActEclipse(e)
  local list = {}
  for _, a in pairs(type(e.acts) == "table" and e.acts or {}) do if num(a) then table.insert(list, num(a)) end end
  table.sort(list)
  -- semua act di bawah minAct dimainkan dengan kekuatan minAct: ambil act terendah (bos paling dikenal & rute terpendek)
  return list[1]
end
local function mulaiEclipse(c)
  local e = type(c) == "table" and c.eclipse
  if type(e) ~= "table" or not e.open then return false end
  local hati = num(c.hearts) or 0
  if hati < (cfg.EclHatiMin or 3) then GS.eclBerhenti = "heart " .. hati .. " < " .. (cfg.EclHatiMin or 3) return false end
  -- kalah di Eclipse (dicatat di server run) = build belum cukup: jangan mulai lagi otomatis selama 6 jam
  local tk = tonumber(fs.baca("AutoKK/ecl_kalah.txt") or "")
  local jamJeda = tonumber(cfg.EclJedaKalah) or 6
  if jamJeda > 0 and tk and tk > 0 and os.time() - tk < jamJeda * 3600 then
    GS.eclBerhenti = "kalah di Eclipse jam " .. os.date("%H:%M", tk) .. ". Perkuat build/Legacy, lalu tekan Reset."
    return false
  end
  if GS.eclBerhenti then return false end
  local mode = cfg.EclRush and "eclipseRush" or "eclipse"
  local act = pilihActEclipse(e)
  if mode == "eclipseRush" then
    -- seperti tombol START BOSS RUSH: act terakhir dari 10 act harian
    local urut = {}
    for _, a in pairs(type(e.acts) == "table" and e.acts or {}) do if num(a) then table.insert(urut, num(a)) end end
    table.sort(urut)
    act = urut[#urut] or act
  end
  if not act then return false end
  local lv = num(e.level)
  local pilih = tonumber(cfg.EclLevel) or 0
  if pilih > 0 then lv = math.clamp(math.floor(pilih), 1, math.max(1, (num(e.best) or 0) + 1)) end
  catat(string.format("Eclipse: mulai %s level %s di Act %s (pindah server)", mode, tostring(lv), tostring(act)))
  kirim({ t = "camp", op = "start", act = act, mode = mode, ecl = lv })
  rute.eclActs, rute.eclTahap, rute.eclUlangN = e.acts, 1, {}
  fs.tulis("AutoKK/ecl_run.json", HttpService:JSONEncode({ mode = mode, t = os.time(), level = lv, acts = e.acts, tahap = 1, ulang = {} }))
  return true
end

GS.eclReset = function()
  fs.tulis("AutoKK/ecl_kalah.txt", "0")
  GS.eclBerhenti = nil
  catat("Eclipse: penghenti direset")
end

------------------------------------------------------------------ LOOP OTOMATIS
local function sibuk()
  return GS.dalamBattle or GS.umbraJalan or GS.legacyJalan or build.jalan or os.clock() - GS.tSelesai < 4
end
GS.langkah = function()
  local c = campNow()
  if type(c) ~= "table" then
    -- belum ada data karakter (mis. baru dimuat ulang): minta, sama seperti menu game
    if os.clock() - (GS.tCamp or -99) > 15 then GS.tCamp = os.clock(); kirim({ t = "camp", op = "cvFull" }) end
    return
  end
  -- 1) Legacy dulu: pengganda semua stat, kunci Eclipse
  if cfg.AutoLegacy then
    local lg, emas = GS.cekLegacy(c)
    if lg and (num(lg.glory) or 0) >= (num(lg.cost) or math.huge) and emas * (cfg.BudgetLegacy or 0.8) >= (num(lg.gold) or math.huge) then
      GS.naikLegacy(5) return
    end
  end
  -- 1b) Form kelas: klaim & pasang Super/Ultra (Aion: Ouroboros -> Eternity)
  if cfg.AutoForm and os.clock() - (GS.tForm or -99) > 60 then
    GS.tForm = os.clock()
    local okF, adaF = pcall(GS.aturForm, c)
    if okF and adaF then return end
  end
  -- 2) Umbra: poin bebas atau tukar yang menguntungkan
  if cfg.AutoUmbra and Umbra and type(c.umbra) == "table" then
    local poin = (num(Umbra.points(c)) or 0) - hitung(litDari(c))
    if poin > 0 and os.clock() - (GS.tUmbra or -99) > 30 then GS.tUmbra = os.clock(); GS.aturUmbra() return end
  end
  -- 3) data Godspire
  if (cfg.AutoCrucible or cfg.AutoAbyss or cfg.AutoAltar) and os.clock() - GS.tView > 20 then mintaView() return end
  if cfg.AutoAltar and GS.altar() then return end
  if os.clock() - GS.tAksi < 8 then return end
  -- 4) satu pertarungan per langkah: Crucible -> Abyss -> Eclipse
  local v = GS.v
  if cfg.AutoCrucible and type(v) == "table" and not v.busy and GS.pilihLantai(v) then
    GS.tAksi = os.clock(); lawanCrucible(v) return
  end
  if cfg.AutoAbyss and type(v) == "table" and not v.busy then
    if lawanAbyss(v) then GS.tAksi = os.clock() return end
  end
  if cfg.AutoEclipse and os.clock() - (GS.tEcl or -99) > 45 then
    GS.tEcl = os.clock()
    if mulaiEclipse(c) then GS.tAksi = os.clock() return end
  end
end

pcall(function()
  local ev = PO2.Remotes:FindFirstChild("Event")
  hubung(ev.OnClientEvent, function(m)
    if type(m) ~= "table" then return end
    if m.t == "spView" and type(m.v) == "table" then
      GS.v = m.v
      -- sesudah pertarungan Crucible: bintang tidak bertambah = percobaan gagal (maks CrucibleCoba per lantai)
      local cb = GS.cekBintang
      if cb and type(m.v.floors) == "table" then
        GS.cekBintang = nil
        local fl = m.v.floors[cb.floor] or m.v.floors[tostring(cb.floor)]
        local st = type(fl) == "table" and num(fl.st) or 0
        if st > cb.st then
          catat(string.format("Crucible: lantai %d bintang %d -> %d", cb.floor, cb.st, st))
          GS.gagal[cb.floor] = 0
        else
          GS.gagal[cb.floor] = (GS.gagal[cb.floor] or 0) + 1
          catat(string.format("Crucible: lantai %d tanpa bintang baru (%dx)", cb.floor, GS.gagal[cb.floor]))
        end
        GS.simpanGagal()
      end
      pcall(GS.teksCrucible, m.v); pcall(GS.teksAbyss, m.v)
    elseif m.t == "battleStart" then
      GS.dalamBattle = true
      local exp = type(m.exp) == "table" and m.exp or {}
      local A = an.atur
      if not (A and os.clock() - (A.t or 0) < 40) then
        -- bukan pertarungan yang kita mulai: kenali dari mode run
        local md = exp.mode or (type(m.state) == "table" and m.state.mode) or rute.modeRun
        local nm = tostring(exp.name or m.name or "")
        if nm:find("^ABYSS") then an.atur = { jenis = "abyss", t = os.clock() }            -- pantheon 2/3, 3/3
        elseif nm:find("^FLOOR") and GS.aturTerakhir then an.atur = GS.aturTerakhir; an.atur.t = os.clock()
        else an.atur = (md == "eclipse" or md == "eclipseRush") and { jenis = "eclipse", t = os.clock() } or nil end
      end
      if an.atur then an.atur.mulai = os.clock() end
      if exp.ecl or exp.mode == "eclipse" or exp.mode == "eclipseRush" then rute.eclActKini = rute.actDari(exp.act) or rute.eclActKini end
      log("battleStart exp.act=" .. tostring(exp.act) .. " name=" .. tostring(exp.name) .. " atur=" .. tostring(an.atur and an.atur.jenis))
    elseif m.t == "battleEnd" then
      GS.dalamBattle = false
      GS.tSelesai = os.clock()
      local A = an.atur
      local ks = {}
      for k in pairs(m) do table.insert(ks, tostring(k)) end
      log("battleEnd keys=" .. table.concat(ks, ",") .. " result=" .. tostring(m.result) .. " hp=" .. tostring(m.hp) .. "/" .. tostring(m.maxHp) .. " atur=" .. tostring(A and A.jenis))
      if A and A.jenis == "crucible" and A.floor then GS.cekBintang = { floor = A.floor, st = A.st0 or 0 } end
      an.atur = (A and A.jenis == "eclipse") and A or nil
      task.delay(3, function() if hidup then mintaView() end end)
    elseif m.t == "camp" and type(m.umbra) == "table" then
      task.defer(function() pcall(GS.cariUmbra, m); pcall(GS.cekLegacy, m); pcall(GS.teksEclipse, m) end)
    end
  end)
  task.spawn(function()
    task.wait(6)
    pcall(function() local c = campNow() if c then GS.cariUmbra(c); GS.cekLegacy(c); GS.teksEclipse(c) end end)
    mintaView()
    while hidup do
      task.wait(3)
      if not sibuk() and (cfg.AutoForm or cfg.AutoUmbra or cfg.AutoLegacy or cfg.AutoCrucible or cfg.AutoAbyss or cfg.AutoEclipse or cfg.AutoAltar) then
        local ok, err = pcall(GS.langkah)
        if not ok then catat("galat: " .. tostring(err)) end
      end
    end
  end)
end)
end   -- akhir blok 10g
--------------------------------------------------------------------- UI
local gui = Instance.new("ScreenGui")
local segar
do   -- blok UI: variabel lokal UI tidak memenuhi batas 200 register di tingkat atas
gui.Name = "POAP_UI"; gui.ResetOnSpawn = false; gui.DisplayOrder = 999; gui.IgnoreGuiInset = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
do
  local ok = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
  if not ok or not gui.Parent then gui.Parent = pg end
end

local WARNA = {
  latar = Color3.fromRGB(17, 17, 23), kartu = Color3.fromRGB(27, 27, 36), kartu2 = Color3.fromRGB(37, 37, 49),
  emas = Color3.fromRGB(241, 205, 132), teks = Color3.fromRGB(236, 236, 242), redup = Color3.fromRGB(150, 150, 166),
  hijau = Color3.fromRGB(76, 190, 120), merah = Color3.fromRGB(228, 92, 92), kuning = Color3.fromRGB(240, 190, 80),
  garis = Color3.fromRGB(52, 52, 68), mati = Color3.fromRGB(66, 66, 82),
}
local FONT, FONT_B = Enum.Font.GothamMedium, Enum.Font.GothamBold
local LEBAR, TINGGI, KEPALA, TABH = 300, 430, HP and 42 or 36, HP and 42 or 32   -- HP: sasaran sentuh lebih besar

local function buat(kelas, sifat, induk)
  local o = Instance.new(kelas)
  for k, v in pairs(sifat) do o[k] = v end
  if induk then o.Parent = induk end
  return o
end
local function sudut(o, r) buat("UICorner", { CornerRadius = UDim.new(0, r or 8) }, o) return o end
local function pad(o, a, b) buat("UIPadding", { PaddingLeft = UDim.new(0, a), PaddingRight = UDim.new(0, a), PaddingTop = UDim.new(0, b or a), PaddingBottom = UDim.new(0, b or a) }, o) end
local function tumpuk(o, jarak, arah)
  return buat("UIListLayout", { Padding = UDim.new(0, jarak or 6), SortOrder = Enum.SortOrder.LayoutOrder,
    FillDirection = arah or Enum.FillDirection.Vertical }, o)
end
local urutan = 0
local function urut() urutan += 1 return urutan end

local frame = buat("Frame", { Size = UDim2.fromOffset(LEBAR, TINGGI), Position = UDim2.new(0, 16, 0.5, -TINGGI / 2),
  BackgroundColor3 = WARNA.latar, BorderSizePixel = 0, Active = true, ClipsDescendants = true }, gui)
sudut(frame, 12)
buat("UIStroke", { Color = WARNA.garis, Thickness = 1 }, frame)
local uiScale = buat("UIScale", {}, frame)
local function aturSkala()
  local vp = workspace.CurrentCamera.ViewportSize
  uiScale.Scale = (HP and math.clamp(vp.Y / 600, 0.62, 1.05) or math.clamp(vp.Y / 860, 0.85, 1.2)) * math.clamp(tonumber(cfg.SkalaUI) or 1, 0.5, 1.6)
end
aturSkala()
hubung(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"), aturSkala)

-- kepala (pegangan geser)
local kepala = buat("Frame", { Size = UDim2.new(1, 0, 0, KEPALA), BackgroundColor3 = WARNA.kartu, BorderSizePixel = 0, Active = true }, frame)
buat("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -60, 1, 0),
  Font = FONT_B, TextSize = 14, TextColor3 = WARNA.emas, TextXAlignment = Enum.TextXAlignment.Left, RichText = true,
  Text = 'Pixel Odyssey  <font color="#8f8fa3" size="11">Auto v' .. VERSI .. '</font>' }, kepala)
local bMin = buat("TextButton", { Size = HP and UDim2.fromOffset(40, 32) or UDim2.fromOffset(28, 24), Position = HP and UDim2.new(1, -46, 0.5, -16) or UDim2.new(1, -36, 0.5, -12), BackgroundColor3 = WARNA.kartu2,
  BorderSizePixel = 0, Font = FONT_B, TextSize = 16, TextColor3 = WARNA.teks, Text = "–", AutoButtonColor = true }, kepala)
sudut(bMin, 6)
do
  local seret, awal, posAwal
  kepala.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
      seret, awal, posAwal = i, i.Position, frame.Position
    end
  end)
  hubung(UIS.InputChanged, function(i)
    if seret and (i == seret or (seret.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)) then
      local d = (i.Position - awal) / uiScale.Scale
      frame.Position = UDim2.new(posAwal.X.Scale, posAwal.X.Offset + d.X, posAwal.Y.Scale, posAwal.Y.Offset + d.Y)
    end
  end)
  hubung(UIS.InputEnded, function(i)
    if i == seret or (seret and seret.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1) then seret = nil end
  end)
end

-- tab
local barTab = buat("Frame", { Position = UDim2.fromOffset(8, KEPALA + 6), Size = UDim2.new(1, -16, 0, TABH - 4),
  BackgroundColor3 = WARNA.kartu, BorderSizePixel = 0 }, frame)
sudut(barTab, 8)
pad(barTab, 3, 3)
local NAMA_TAB = { "Auto", "Battle", "Eclipse", "Build", "Atur", "Info" }
local tabs, halaman = {}, {}
local lebarTab = (LEBAR - 16 - 6) / #NAMA_TAB
for i, nm in ipairs(NAMA_TAB) do
  local b = buat("TextButton", { Size = UDim2.fromOffset(lebarTab - 2, TABH - 10), Position = UDim2.fromOffset((i - 1) * lebarTab, 0),
    BackgroundColor3 = WARNA.kartu2, BackgroundTransparency = 1, BorderSizePixel = 0, Font = FONT_B, TextSize = 11,
    TextColor3 = WARNA.redup, Text = nm, AutoButtonColor = false }, barTab)
  sudut(b, 6)
  tabs[i] = b
  local s = buat("ScrollingFrame", { Position = UDim2.fromOffset(0, KEPALA + TABH + 8), Size = UDim2.new(1, 0, 1, -(KEPALA + TABH + 8)),
    BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = WARNA.mati,
    CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollingDirection = Enum.ScrollingDirection.Y,
    Visible = i == 1 }, frame)
  pad(s, 10, 4)
  tumpuk(s, 6)
  halaman[i] = s
end
local tabAktif = 1
local indeksHal = {}
for i, p in ipairs(halaman) do indeksHal[p] = i end
local function halDari(o)
  while o do
    if indeksHal[o] then return indeksHal[o] end
    o = o.Parent
  end
end
local function pilihTab(i)
  tabAktif = i
  for j, p in ipairs(halaman) do
    p.Visible = j == i
    tabs[j].BackgroundTransparency = j == i and 0 or 1
    tabs[j].TextColor3 = j == i and WARNA.emas or WARNA.redup
  end
  if segar then task.defer(function() pcall(segar) end) end
end
for i, b in ipairs(tabs) do b.MouseButton1Click:Connect(function() pilihTab(i) end) end
pilihTab(1)

-- komponen
local function judul(induk, teks)
  return buat("TextLabel", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 22),
    Font = FONT_B, TextSize = 11, TextColor3 = WARNA.emas, TextXAlignment = Enum.TextXAlignment.Left,
    TextYAlignment = Enum.TextYAlignment.Bottom, Text = string.upper(teks) }, induk)
end
local function kartu(induk, jarak)
  local k = buat("Frame", { LayoutOrder = urut(), BackgroundColor3 = WARNA.kartu, BorderSizePixel = 0,
    Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, induk)
  sudut(k, 10)
  pad(k, 10, 8)
  tumpuk(k, jarak or 6)
  return k
end
local function teks(induk, isi, ukuran, warna, tebal)
  return buat("TextLabel", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0),
    AutomaticSize = Enum.AutomaticSize.Y, Font = tebal and FONT_B or FONT, TextSize = ukuran or 12, RichText = true,
    TextColor3 = warna or WARNA.teks, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
    TextWrapped = true, LineHeight = 1.12, Text = isi or "" }, induk)
end
local function tombol(induk, isi, utama)
  local b = buat("TextButton", { LayoutOrder = urut(), Size = UDim2.new(1, 0, 0, 34), BorderSizePixel = 0,
    BackgroundColor3 = utama and WARNA.emas or WARNA.kartu2, Font = FONT_B, TextSize = 13,
    TextColor3 = utama and Color3.fromRGB(30, 24, 12) or WARNA.teks, Text = isi, AutoButtonColor = true }, induk)
  sudut(b, 8)
  return b
end
-- tombol dua-tekan untuk aksi yang mengubah karakter
local function tombolKonfirmasi(induk, isi, aksi)
  local b = tombol(induk, isi, true)
  local siap = 0
  b.MouseButton1Click:Connect(function()
    if os.clock() - siap < 3 then
      siap = 0; b.Text = isi
      task.spawn(aksi)
    else
      siap = os.clock(); b.Text = "Tekan lagi untuk konfirmasi"
      task.delay(3, function() if os.clock() - siap >= 3 then b.Text = isi end end)
    end
  end)
  return b
end
local saklarList = {}
local function saklar(induk, key, nama, ket)
  local r = buat("TextButton", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, ket and 36 or 26),
    Text = "", AutoButtonColor = false }, induk)
  buat("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -56, 0, 17), Font = FONT_B, TextSize = 13,
    TextColor3 = WARNA.teks, TextXAlignment = Enum.TextXAlignment.Left, Text = nama }, r)
  if ket then
    buat("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, -56, 0, 15),
      Font = FONT, TextSize = 11, TextColor3 = WARNA.redup, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ket }, r)
  end
  local pil = buat("Frame", { Size = UDim2.fromOffset(42, 22), Position = UDim2.new(1, -42, 0.5, -11), BackgroundColor3 = WARNA.mati, BorderSizePixel = 0 }, r)
  sudut(pil, 11)
  local bulat = buat("Frame", { Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(2, 2), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0 }, pil)
  sudut(bulat, 9)
  r.MouseButton1Click:Connect(function()
    cfg[key] = not cfg[key]
    if not cfg[key] and (key == "Hindar" or key == "Trial" or key == "Aktif") then lepasSemua() end
    simpan()
  end)
  table.insert(saklarList, { key = key, pil = pil, bulat = bulat, hal = halDari(induk) })
end
local segmenList = {}
local function segmen(induk, opsi, getter, setter)
  local r = buat("Frame", { LayoutOrder = urut(), BackgroundColor3 = WARNA.kartu2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, 30) }, induk)
  sudut(r, 8)
  pad(r, 3, 3)
  local bs = {}
  for i, o in ipairs(opsi) do
    local b = buat("TextButton", { Size = UDim2.new(1 / #opsi, -2, 1, 0), Position = UDim2.new((i - 1) / #opsi, 1, 0, 0),
      BorderSizePixel = 0, BackgroundColor3 = WARNA.emas, BackgroundTransparency = 1, Font = FONT_B, TextSize = 12,
      TextColor3 = WARNA.redup, Text = o[2], AutoButtonColor = false }, r)
    sudut(b, 6)
    b.MouseButton1Click:Connect(function() setter(o[1]) end)
    bs[i] = { b = b, id = o[1] }
  end
  table.insert(segmenList, { bs = bs, getter = getter, hal = halDari(induk) })
end
-- pemilih stage Eclipse 1..10 (multi pilih, disimpan sebagai teks "2,5,7")
rute.buatPilihStage = function(induk)
  for baris = 0, 1 do
    local r = buat("Frame", { LayoutOrder = urut(), BackgroundColor3 = WARNA.kartu2, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, HP and 34 or 30) }, induk)
    sudut(r, 8)
    pad(r, 3, 3)
    for j = 1, 5 do
      local n = baris * 5 + j
      local b = buat("TextButton", { Size = UDim2.new(0.2, -2, 1, 0), Position = UDim2.new((j - 1) / 5, 1, 0, 0),
        BorderSizePixel = 0, BackgroundColor3 = WARNA.emas, BackgroundTransparency = 1, Font = FONT_B, TextSize = 12,
        TextColor3 = WARNA.redup, Text = "Act " .. n, AutoButtonColor = false }, r)
      sudut(b, 6)
      b.MouseButton1Click:Connect(function()
        local set = {}
        for x in tostring(cfg.EclUlang or ""):gmatch("%d+") do set[tonumber(x)] = true end
        set[n] = not set[n] or nil
        local o = {}
        for k in pairs(set) do table.insert(o, k) end
        table.sort(o)
        local t = {}
        for _, k in ipairs(o) do table.insert(t, tostring(k)) end
        cfg.EclUlang = table.concat(t, ",")
        simpan()
      end)
      table.insert(segmenList, { bs = { { b = b, id = true } }, getter = function() return rute.stageDipilih(n) end, hal = halDari(induk) })
    end
  end
end
-- pengatur angka:  nama  [ − ]  nilai  [ + ]
local stepList = {}
local function stepper(induk, nama, ket, get, set, mn, mx, step, fmt)
  local tinggi = ket and 40 or 30
  local r = buat("Frame", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, tinggi) }, induk)
  local lebarB = HP and 34 or 28
  buat("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, -(lebarB * 2 + 64), 0, 17), Font = FONT_B, TextSize = 12,
    TextColor3 = WARNA.teks, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = nama }, r)
  if ket then
    buat("TextLabel", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, -(lebarB * 2 + 64), 0, 15),
      Font = FONT, TextSize = 10, TextColor3 = WARNA.redup, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = ket }, r)
  end
  local function tb(teksB, x)
    local b = buat("TextButton", { Size = UDim2.fromOffset(lebarB, 26), Position = UDim2.new(1, x, 0.5, -13), BackgroundColor3 = WARNA.kartu2,
      BorderSizePixel = 0, Font = FONT_B, TextSize = 15, TextColor3 = WARNA.teks, Text = teksB, AutoButtonColor = true }, r)
    sudut(b, 6)
    return b
  end
  local bPlus = tb("+", -lebarB)
  local lNilai = buat("TextLabel", { BackgroundTransparency = 1, Size = UDim2.fromOffset(60, 26), Position = UDim2.new(1, -lebarB - 62, 0.5, -13),
    Font = FONT_B, TextSize = 12, TextColor3 = WARNA.emas, Text = "" }, r)
  local bMinus = tb("−", -lebarB * 2 - 64)
  local function ubah(arah)
    local v = (tonumber(get()) or mn) + arah * step
    v = math.clamp(math.floor(v / step + 0.5) * step, mn, mx)
    set(v)
    lNilai.Text = fmt(v)
    simpan()
  end
  bMinus.MouseButton1Click:Connect(function() ubah(-1) end)
  bPlus.MouseButton1Click:Connect(function() ubah(1) end)
  lNilai.Text = fmt(tonumber(get()) or mn)
  table.insert(stepList, { l = lNilai, get = get, fmt = fmt, hal = halDari(induk) })
end
local function fAuto(satuan, desimal)
  return function(v) if not v or v <= 0 then return "Auto" end return string.format("%." .. (desimal or 0) .. "f%s", v, satuan or "") end
end
local function fAngka(satuan, desimal, kali)
  return function(v) return string.format("%." .. (desimal or 0) .. "f%s", (v or 0) * (kali or 1), satuan or "") end
end
-- angka cfg biasa
local function stepCfg(induk, key, nama, ket, mn, mx, step, fmt)
  stepper(induk, nama, ket, function() return cfg[key] end, function(v) cfg[key] = v end, mn, mx, step, fmt)
end
-- bagian yang bisa dibuka-tutup (hemat ruang di layar tablet)
local function bagian(induk, nama, buka)
  local kepalaB = buat("TextButton", { LayoutOrder = urut(), Size = UDim2.new(1, 0, 0, HP and 34 or 28), BorderSizePixel = 0,
    BackgroundColor3 = WARNA.kartu2, Font = FONT_B, TextSize = 12, TextColor3 = WARNA.emas, TextXAlignment = Enum.TextXAlignment.Left,
    Text = "", AutoButtonColor = true }, induk)
  sudut(kepalaB, 8)
  pad(kepalaB, 10, 0)
  local k = kartu(induk, 4)
  k.Visible = buka and true or false
  local function judulB() kepalaB.Text = (k.Visible and "▾  " or "▸  ") .. string.upper(nama) end
  judulB()
  kepalaB.MouseButton1Click:Connect(function() k.Visible = not k.Visible; judulB() end)
  return k
end

-- baris angka besar
local function angkaBesar(induk, kolom)
  local r = buat("Frame", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 44) }, induk)
  local out = {}
  for i, k in ipairs(kolom) do
    local c = buat("Frame", { BackgroundColor3 = WARNA.kartu2, BorderSizePixel = 0, Size = UDim2.new(1 / #kolom, -4, 1, 0),
      Position = UDim2.new((i - 1) / #kolom, 2, 0, 0) }, r)
    sudut(c, 8)
    local v = buat("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 3),
      Font = FONT_B, TextSize = 18, TextColor3 = k[2] or WARNA.teks, Text = "0" }, c)
    buat("TextLabel", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 13), Position = UDim2.fromOffset(0, 28),
      Font = FONT, TextSize = 10, TextColor3 = WARNA.redup, Text = k[1] }, c)
    out[i] = v
  end
  return out
end
local function bersih(o) for _, c in ipairs(o:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end end
local function esc(x) return (tostring(x or ""):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")) end
local function hex(c) return string.format("#%02x%02x%02x", c.R * 255, c.G * 255, c.B * 255) end
local function kali(x)
  local w = x > 1.005 and WARNA.hijau or (x < 0.995 and WARNA.merah or WARNA.teks)
  return string.format('<font color="%s">×%.2f</font>', hex(w), x)
end

---------------------------------------------------------------- halaman AUTO
local A = halaman[1]
judul(A, "Auto Perfect")
local kA = kartu(A, 4)
saklar(kA, "Aktif", "Auto Perfect", "Tekan semua QTE tepat waktu")
saklar(kA, "Hindar", "Auto Dodge", "Gerakkan jiwa menghindari peluru")
saklar(kA, "Trial", "Auto Trial", "Minigame ultimate bos")
saklar(kA, "Mash", "Auto Mash", "Tekan cepat & lepas cengkeraman")
judul(A, "Pertempuran")
local kB = kartu(A, 4)
saklar(kB, "AutoBattle", "Auto Battle", "Pilih skill & target sendiri")
teks(kB, "Sinematik ULTRA: tekan tombol SKIP game otomatis", 11, WARNA.redup)
segmen(kB, { { "off", "Tidak" }, { "ultra", "Tekan SKIP" } }, function() return cfg.SkipUlti == "off" and "off" or "ultra" end, function(v) cfg.SkipUlti = v; simpan() end)
teks(kB, "Gaya bertarung", 11, WARNA.redup)
segmen(kB, { { "brutal", "Brutal" }, { "analis", "Analis" } },
  function() return cfg.ModeBattle end, function(v) cfg.ModeBattle = v; simpan() end)
saklar(kB, "AutoLanjut", "Auto Lanjut", "Pilih rute setelah pertarungan")
saklar(kB, "AutoDraft", "Auto Hadiah Bos", "Pilih item terbaik dari 3 kartu")
teks(kB, "Setelah act selesai", 11, WARNA.redup)
segmen(kB, { { "next", "Act berikut" }, { "retry", "Ulangi" }, { "off", "Off" } },
  function() return cfg.AutoAct end, function(v) cfg.AutoAct = v; simpan() end)
teks(kB, "Prioritas rute", 11, WARNA.redup)
segmen(kB, { { "untung", "Untung" }, { "sulit", "Tersulit" }, { "aman", "Aman" } },
  function() return cfg.Rute end, function(v) cfg.Rute = v; simpan() end)
judul(A, "Statistik")
local kS = kartu(A, 6)
local angkaQ = angkaBesar(kS, { { "PERFECT", WARNA.hijau }, { "GOOD", WARNA.kuning }, { "OFF", WARNA.merah } })
local lTerakhir = teks(kS, "", 12)
local lMini = teks(kS, "", 11, WARNA.redup)
local lPerangkat = teks(kS, "", 10, WARNA.redup)
local lPerangkatAtur

---------------------------------------------------------------- halaman BATTLE
local Bt = halaman[2]
judul(Bt, "Langkah berikutnya")
local lRencana = teks(kartu(Bt), "", 13, WARNA.teks, true)
judul(Bt, "Jurus musuh")
local lJurus = teks(kartu(Bt), "", 12)
judul(Bt, "Analisis lawan")
local lAn = teks(kartu(Bt), "", 12)
judul(Bt, "PvP · Ghost Duel")
local kDuel = kartu(Bt, 6)
saklar(kDuel, "AutoDuel", "Auto Duel", "Selalu lawan yang power-nya paling rendah")
teks(kDuel, "Tanpa batas aman · terus berulang di kemah, tanpa buka menu", 11, WARNA.redup)
local lDuel = teks(kDuel, "", 12)
judul(Bt, "Rute berikutnya")
local lRute = teks(kartu(Bt), "", 12)

---------------------------------------------------------------- halaman ECLIPSE
local Ec = halaman[3]
judul(Ec, "Eclipse Rift")
local kEc = kartu(Ec, 6)
local lEcl = teks(kEc, "", 12)
saklar(kEc, "AutoEclipse", "Auto Eclipse", "Mulai Eclipse level tertinggi (pindah server)")
saklar(kEc, "IkutTeleport", "Ikut pindah server", "Script jalan lagi di server run & lobby (semua mode)")
saklar(kEc, "AutoPulang", "Pulang otomatis", "Rantai habis / kalah: RETURN HOME sendiri")
saklar(kEc, "AutoSkip", "Lewati cutscene & layar hasil", "Peti item, ECLIPSE BROKEN, NEXT ACT, kembali ke lobby")
segmen(kEc, { { false, "3 act berantai" }, { true, "Boss Rush" } },
  function() return cfg.EclRush end, function(v) cfg.EclRush = v; simpan() end)
stepCfg(kEc, "EclLevel", "Level Eclipse", "0 = tertinggi · maks clear terbaik + 1", 0, 500, 1, function(v) return v <= 0 and "Tertinggi" or ("E" .. v) end)
stepCfg(kEc, "EclKali", "Jumlah run", "Sesudah ini Auto Eclipse berhenti · 0 = terus", 0, 200, 1, function(v) return v <= 0 and "Terus" or (v .. " run") end)
tombol(kEc, "Reset hitungan run").MouseButton1Click:Connect(function() rute.resetRun() end)
teks(kEc, "Ulang act tertentu (mode 3 act berantai; Boss Rush tidak bisa diulang per bos) · ketuk nomor", 11, WARNA.redup)
rute.buatPilihStage(kEc)
teks(kEc, "Mulai hanya bila heart minimal", 11, WARNA.redup)
segmen(kEc, { { 2, "2 heart" }, { 3, "3 heart (aman)" } },
  function() return cfg.EclHatiMin end, function(v) cfg.EclHatiMin = v; simpan() end)
tombol(kEc, "Reset penghenti Eclipse").MouseButton1Click:Connect(function() GS.eclReset() end)
judul(Ec, "Legacy · Hall of Heroes")
local kLg = kartu(Ec, 6)
local lLegacy = teks(kLg, "", 12)
saklar(kLg, "AutoLegacy", "Auto Legacy", "Naik rank bila Glory & Gold cukup")
tombolKonfirmasi(kLg, "Naikkan Legacy sekarang", function() GS.naikLegacy(5) end)
judul(Ec, "Umbra")
local kUm = kartu(Ec, 6)
saklar(kUm, "AutoUmbra", "Auto Umbra", "Bintang sesuai tujuan build, tanpa reset")
saklar(kUm, "AutoForm", "Auto Form", "Klaim form baru & pasang Super/Ultra terkuat")
local lUmbra = teks(kUm, "", 12)
tombolKonfirmasi(kUm, "Nyalakan bintang sekarang", function() GS.aturUmbra() end)
tombol(kUm, "Hitung ulang rencana").MouseButton1Click:Connect(function() GS.umbraKunci = nil; task.spawn(GS.cariUmbra) end)
judul(Ec, "Godspire · The Crucible")
local kCr = kartu(Ec, 6)
saklar(kCr, "AutoCrucible", "Auto Crucible", "Kejar 3 bintang: SLAY · SWIFT · OATH")
local lCruc = teks(kCr, "", 11)
judul(Ec, "Godspire · Inverted Abyss")
local kAb = kartu(Ec, 6)
saklar(kAb, "AutoAbyss", "Auto Abyss", "Turun lantai, pilih Power & Portent")
saklar(kAb, "AbyssUlang", "Mulai ulang otomatis", "Sesudah jatuh, mulai dari waystone terdalam")
local lAbyss = teks(kAb, "", 12)
judul(Ec, "Ichor Altar")
local kAl = kartu(Ec, 4)
saklar(kAl, "AutoAltar", "Auto Heart Crystal", "Beli & pakai saat heart < 3 (35 ichor)")
saklar(kAl, "AutoAltarGlory", "Auto Glory Ember", "Ichor sisa -> Glory untuk Legacy")
judul(Ec, "Catatan")
local lGSLog = teks(kartu(Ec), "", 11, WARNA.redup)

---------------------------------------------------------------- halaman BUILD
local Bd = halaman[4]
judul(Bd, "Tujuan build")
segmen(Bd, { { "op", "OP" }, { "bos", "Bos" }, { "nm", "Nightmare" }, { "tank", "Tank" } },
  function() return cfg.BuildMode end,
  function(v) if cfg.BuildMode ~= v then cfg.BuildMode = v; simpan(); task.spawn(hitungUlangMode) end end)
local lModeKet = teks(Bd, "", 11, WARNA.redup)
local kRing = kartu(Bd, 6)
local angkaB = angkaBesar(kRing, { { "DAMAGE" }, { "VS BOS" }, { "TAHAN" } })
local lStatusB = teks(kRing, "", 11, WARNA.redup)
local bCari = tombol(Bd, "Cari build terbaik")
bCari.MouseButton1Click:Connect(function() task.spawn(cariBuild, nil, true) end)
do local k = kartu(Bd, 4) saklar(k, "AutoBuild", "Cari otomatis", "Hitung ulang saat inventaris berubah")
  saklar(k, "AutoBakat", "Auto bakat", "Nyalakan bintang bila ada poin sisa")
  saklar(k, "AutoUpgrade", "Auto upgrade & gem", "Ganti gear: temper/forge & atur gem")
  saklar(k, "AutoSupport", "Auto support skill", "Pasang pasif terbaik ke tiap skill (gratis)")
  saklar(k, "UpgradePotensi", "Upgrade gear berpotensi", "Naikkan gear tas/vault yang unggul bila +maks (anggaran upgrade)") end
do local k = kartu(Bd, 4)
  saklar(k, "AutoJual", "Auto jual gear tak berguna", "Simpan hanya gear yang lebih unggul dari yang dipakai")
  saklar(k, "JualKelasLain", "Jual gear kelas lain", "Gear yang tidak bisa dipakai kelasmu")
  saklar(k, "JualTempa", "Jual gear tempa +5 ke atas", "Mati = gear +5..+10 tidak dijual walau kalah")
  saklar(k, "MailPilih", "Ambil surat ke tas", "Diperiksa build dulu, surat tak pernah dijual langsung")
  saklar(k, "AutoPasang", "Pasang gear unggul otomatis", "Sesudah surat diperiksa / build berubah")
  local bRapi = tombol(k, "Rapikan inventaris sekarang")
  bRapi.MouseButton1Click:Connect(function() task.spawn(rapikanInventaris, true) end) end
local isiBuild = buat("Frame", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, Bd)
tumpuk(isiBuild, 6)
local lPesan = teks(Bd, "", 12, WARNA.emas, true)
judul(Bd, "Bazaar · cari & beli upgrade")
local kBz = kartu(Bd, 6)
teks(kBz, "Budget maksimal dari emasmu", 11, WARNA.redup)
segmen(kBz, { { 0.25, "25%" }, { 0.5, "50%" }, { 1, "100%" } },
  function() return cfg.BudgetBeli end, function(v) cfg.BudgetBeli = v; simpan() end)
local bBazar = tombol(kBz, "Cari di Bazaar")
bBazar.MouseButton1Click:Connect(function() task.spawn(cariBazar) end)
local lBazar = teks(kBz, "", 11, WARNA.redup)
local isiBazar = buat("Frame", { LayoutOrder = urut(), BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y }, Bd)
tumpuk(isiBazar, 6)

local versiTampil = -1
local function tampilBazar()
  bersih(isiBazar)
  if #bazar.saran == 0 then return end
  local k = kartu(isiBazar, 4)
  teks(k, "<b>Upgrade terbaik di Bazaar</b>", 12, WARNA.emas)
  for i = 1, math.min(8, #bazar.saran) do
    local x = bazar.saran[i]
    teks(k, string.format('%s  <font color="%s">+%.1f%%</font>\n<font color="#8f8fa3" size="10">%s · %s emas%s</font>',
      esc(namaItem(x.it)), hex(WARNA.hijau), x.naik, NAMA_SLOT[x.slot] or x.slot, tostring(x.harga), x.bisa and "" or " · di atas budget"), 12)
  end
  if #bazar.rencana > 0 then
    local tot, naik = 0, 0
    for _, x in ipairs(bazar.rencana) do tot += x.harga; naik += x.naik end
    local k2 = kartu(isiBazar, 4)
    teks(k2, string.format("<b>Rencana beli</b> · %d barang · %d emas · ±+%.1f%%", #bazar.rencana, tot, naik), 12, WARNA.emas)
    for _, x in ipairs(bazar.rencana) do teks(k2, "• " .. esc(namaItem(x.it)) .. " (" .. tostring(x.harga) .. ")", 12) end
    tombolKonfirmasi(isiBazar, "Beli rencana ini", beliRencana)
  end
end
local function tampilBuild()
  pcall(tampilBazar)
  bersih(isiBuild)
  local h = build.hasil
  if not h then return end
  -- gear
  judul(isiBuild, h.ganti > 0 and string.format("Gear · %d ganti", h.ganti) or "Gear · sudah optimal")
  local kg = kartu(isiBuild, 5)
  for _, s in ipairs(SLOT_URUT) do
    local it = h.slotOf[s]
    if it then
      local beda = tostring(it.loc) ~= "equip:" .. s
      local kon = h.kontribusi[s]
      local baris = string.format('<font color="#8f8fa3">%s</font>   %s%s', NAMA_SLOT[s],
        beda and ('<font color="' .. hex(WARNA.emas) .. '"><b>' .. namaItem(it) .. '</b></font>') or namaItem(it),
        kon and string.format('  <font color="#8f8fa3" size="10">%.0f%%</font>', kon) or "")
      if beda and h.lama[s] then baris = baris .. '\n<font color="#8f8fa3" size="10">      ganti dari ' .. namaItem(h.lama[s]) .. '</font>' end
      teks(kg, baris, 12)
    end
  end
  teks(kg, "Angka % = sumbangan item ke build (makin besar makin penting).", 10, WARNA.redup)
  if h.ganti > 0 then tombolKonfirmasi(isiBuild, "Pasang gear ini", pasangGear) end
  -- atribut
  do
    local beda = false
    for _, k in ipairs({ "mig", "vit", "res", "int", "spi" }) do if (h.alloc[k] or 0) ~= (h.attrNow[k] or 0) then beda = true end end
    judul(isiBuild, beda and string.format("Atribut · %d poin%s", h.total, h.respec and " (bagi ulang)" or "") or "Atribut · sudah optimal")
    local ka = kartu(isiBuild, 4)
    for _, k in ipairs({ "mig", "vit", "res", "int", "spi" }) do
      local a, b2 = h.attrNow[k] or 0, h.alloc[k] or 0
      if a > 0 or b2 > 0 then
        local w = b2 > a and hex(WARNA.hijau) or (b2 < a and hex(WARNA.merah) or hex(WARNA.teks))
        teks(ka, string.format('%s   <font color="#8f8fa3">%d</font>  →  <b><font color="%s">%d</font></b>', NAMA_ATTR[k] or k, a, w, b2), 13)
      end
    end
    if beda then
      teks(ka, string.format('Hanya dari atribut: <font color="%s">+%.1f%%</font>%s', hex(WARNA.hijau), h.attrGain or 0,
        h.respec and string.format(" · perlu reset (biaya %s)", tostring(h.respecCost or "?")) or ""), 11, WARNA.redup)
      tombolKonfirmasi(isiBuild, h.respec and "Reset & bagi ulang atribut" or "Bagi poin bebas", bagiAtribut)
    end
  end
  -- upgrade & gem
  judul(isiBuild, "Upgrade & batu ajaib")
  do
    local ku = kartu(isiBuild, 4)
    local kurang = {}
    for _, sl in ipairs(SLOT_URUT) do
      local it = h.slotOf[sl]
      if it then
        local soket = it.roll and num(it.roll.sockets) or 0
        local ng = it.roll and type(it.roll.gems) == "table" and #it.roll.gems or 0
        local d = Items.DEFS[it.id]
        local maks = (d and d.slot == "weapon") and (Items.FORGE_MAX or 10) or (Items.MAX_PLUS or 3)
        if (it.plus or 0) < maks or ng < soket then
          table.insert(kurang, string.format("%s  +%d/%d · gem %d/%d", namaItem(it), it.plus or 0, maks, ng, soket))
        end
      end
    end
    teks(ku, #kurang > 0 and esc(table.concat(kurang, "\n")) or "Semua gear sudah maksimal & soket terisi.", 12)
    local pot = {}
    for i, p in ipairs(build.potensi or {}) do
      if i > 6 then break end
      table.insert(pot, string.format("%s %s +%d→+%d: %s%.1f%%%s", p.modeIni and "▲" or "·", namaItem(p.it), p.plus, p.maks,
        p.naik >= 0 and "+" or "", p.naik, p.modeIni and (" (ganti " .. (p.ganti and namaItem(p.ganti) or p.slot) .. ")") or " (unggul di mode lain)"))
    end
    teks(ku, #pot > 0 and ("POTENSI bila diupgrade maksimal:\n" .. esc(table.concat(pot, "\n")))
      or "Tidak ada gear di tas/vault yang bisa menyalip build ini walau diupgrade maksimal.", 11, #pot > 0 and WARNA.kuning or WARNA.redup)
    teks(ku, string.format("Anggaran: %d%% gold. Forge gagal tidak menurunkan level.", math.floor((cfg.BudgetUpgrade or 0.3) * 100)), 10, WARNA.redup)
    if build.pesanUpgrade then teks(ku, esc(build.pesanUpgrade), 11, WARNA.emas) end
    tombolKonfirmasi(isiBuild, "Upgrade & pasang gem terbaik", upgradeGear)
  end
  -- support skill
  local sp = build.support
  if sp then
    judul(isiBuild, "Support skill (pasif)" .. (sp.beda == 0 and " · optimal" or ""))
    local ks = kartu(isiBuild, 4)
    for _, sk in ipairs(sp.skills) do
      local a, b2 = sp.kini[sk], sp.pasang[sk]
      local nm = function(id) return id and tostring(Data.Supports[id] and Data.Supports[id].name or id) or "-" end
      local w = (a ~= b2) and hex(WARNA.emas) or hex(WARNA.teks)
      teks(ks, string.format('<font color="#8f8fa3">%s</font>   %s%s', esc(Data.Skills[sk] and Data.Skills[sk].name or sk),
        (a ~= b2) and (esc(nm(a)) .. "  →  ") or "", '<b><font color="' .. w .. '">' .. esc(nm(b2)) .. '</font></b>'), 12)
    end
    if sp.beda > 0 then
      teks(ks, string.format('Perkiraan: damage %s · tahan %s · skor <font color="%s">+%.0f%%</font>', kali(sp.rd), kali(sp.re), hex(WARNA.hijau), sp.naik), 11, WARNA.redup)
      tombolKonfirmasi(isiBuild, "Pasang support ini", aturSupport)
    end
    if build.pesanSupport then teks(ks, esc(build.pesanSupport), 11, WARNA.emas) end
  end
  -- pohon bakat
  local bk = h.bakat
  if bk then
    local NC = { wrath = "Wrath", bulwark = "Bulwark", rhythm = "Rhythm", ring = "Ring" }
    local perlu = bk.beda > 0
    judul(isiBuild, string.format("Pohon bakat · %d/%d poin%s", bk.kini, bk.poin, perlu and "" or " · optimal"))
    local kb = kartu(isiBuild, 4)
    local cab = {}
    for _, c in ipairs({ "wrath", "bulwark", "rhythm", "ring" }) do if bk.perCabang[c] then table.insert(cab, NC[c] .. " " .. bk.perCabang[c]) end end
    teks(kb, "Rencana: <b>" .. table.concat(cab, " · ") .. "</b>", 12)
    teks(kb, "Keystone: <b>" .. (#bk.keystone > 0 and table.concat(bk.keystone, ", ") or "-") .. "</b>", 12)
    if perlu then
      teks(kb, string.format('Kenaikan build: <font color="%s">+%.1f%%</font>%s', hex(WARNA.hijau), math.max(0, bk.naik),
        bk.kosong and bk.kini > 0 and " · perlu reset" or (bk.bebas > 0 and string.format(" · %d poin menganggur", bk.bebas) or "")), 11, WARNA.redup)
    end
    if build.pesanBakat then teks(kb, esc(build.pesanBakat), 11, WARNA.emas) end
    if perlu then
      if bk.kosong and bk.kini > 0 then
        tombolKonfirmasi(isiBuild, string.format("Reset & susun ulang bakat (%s gold)", tostring(h.respecCost or "?")), bagiAtribut)
      elseif bk.bebas > 0 then
        tombolKonfirmasi(isiBuild, "Nyalakan bintang", aturBakat)
      end
    end
  end
  -- form
  if #h.forms > 0 then
    judul(isiBuild, "Form")
    local kf = kartu(isiBuild, 4)
    for i, f in ipairs(h.forms) do
      local nm = (f.id:gsub("^%l", string.upper))
      local tag = (f.id == h.formKini) and '  <font color="#8f8fa3" size="10">(aktif)</font>' or ""
      local w = i == 1 and hex(WARNA.emas) or hex(WARNA.teks)
      teks(kf, string.format('<font color="%s"><b>%s%s</b></font>%s\n<font color="#8f8fa3" size="10">damage %s · tahan %s</font>',
        w, i == 1 and "★ " or "", nm, tag, kali(f.rd), kali(f.re)), 12)
    end
    teks(kf, "Angka = pengali dasar form saja, belum termasuk skill/ART khusus form (mis. Eternity). Ganti form di game (Training Yard).", 10, WARNA.redup)
  end
  -- prioritas stat
  judul(isiBuild, "Prioritas upgrade stat")
  local kp = kartu(isiBuild, 3)
  for i = 1, math.min(6, #h.saran) do
    local s = h.saran[i]
    local cap = s.cap and string.format("  (%.0f / %d)", s.nilai, s.cap) or ""
    teks(kp, string.format('<b>%d. %s</b> %s  →  <font color="%s">+%.2f%%</font><font color="#8f8fa3" size="10">%s</font>',
      i, s.nama, s.unit, hex(WARNA.hijau), s.naik, cap), 12)
  end
  teks(kp, "Pakai untuk memilih substat, gem & reforge.", 10, WARNA.redup)
  -- kelebihan / kekurangan
  if #h.plus + #h.minus > 0 then
    judul(isiBuild, "Kelebihan & kekurangan")
    local kk = kartu(isiBuild, 3)
    for _, s in ipairs(h.plus) do teks(kk, '<font color="' .. hex(WARNA.hijau) .. '">+</font>  ' .. s, 12) end
    for _, s in ipairs(h.minus) do teks(kk, '<font color="' .. hex(WARNA.merah) .. '">−</font>  ' .. s, 12) end
  end
end

---------------------------------------------------------------- halaman ATUR (pengaturan detail)
local At = halaman[5]
teks(At, "Semua pengaturan tersimpan otomatis. <b>Auto</b> = nilai terbaik untuk perangkatmu (HP/tablet atau PC).", 11, WARNA.redup)
do
  local k = bagian(At, "Performa · tablet / HP", true)
  stepCfg(k, "UIJeda", "Refresh panel", "Makin besar makin ringan", 0, 3, 0.25, fAuto(" dtk", 2))
  stepCfg(k, "JedaHud", "Pindai layar battle", "Makin kecil makin responsif, makin berat", 0, 0.3, 0.01, fAuto(" dtk", 2))
  stepCfg(k, "JedaBuild", "Jeda hitung build otomatis", "Minimal jarak antar hitung ulang", 0, 180, 5, fAuto(" dtk"))
  stepCfg(k, "KandidatSlot", "Kandidat gear per slot", "Makin kecil makin ringan (HP: 3)", 0, 8, 1, fAuto())
  stepper(k, "Ukuran panel", "Perbesar / perkecil UI", function() return cfg.SkalaUI end,
    function(v) cfg.SkalaUI = v; pcall(aturSkala) end, 0.5, 1.6, 0.05, fAngka("%", 0, 100))
  saklar(k, "Analisis", "Baca data pertarungan", "Wajib untuk Auto Battle & tab Battle")
  saklar(k, "Log", "Catat log ke file", "Untuk diagnosa saja (memperberat)")
end
do
  local k = bagian(At, "Timing QTE (ms lebih awal)")
  local function lead(key, nama, ket)
    stepper(k, nama, ket, function() return cfg.Lead[key] end, function(v) cfg.Lead[key] = v end, LEAD_MIN, LEAD_MAX, 0.001, fAngka(" ms", 0, 1000))
  end
  lead("prompt", "Prompt (tekan)", "Ketukan biasa")
  lead("hold", "Hold (lepas)", "Tahan lalu lepas")
  lead("bhold", "Boss hold", "Tahan saat bos")
  lead("swing", "Swing (panah)", "Arah panah")
  lead("ring", "Ring (cadangan layar)", "Lingkaran menutup")
  lead("impact", "Impact (cadangan layar)", "Palu jatuh")
  stepCfg(k, "KRing", "Titik ring", "Posisi tekan pada lingkaran", 0.9, 1, 0.005, fAngka("", 3))
  stepCfg(k, "KImpact", "Titik impact", "Posisi tekan pada palu", 0.02, 0.14, 0.002, fAngka("", 3))
  saklar(k, "Kalibrasi", "Kalibrasi otomatis", "Menyetel timing dari hasil ketukan")
  saklar(k, "Layar", "Cadangan layar", "Baca layar bila jam game berbeda")
  tombol(k, "Reset timing").MouseButton1Click:Connect(function()
    cfg.Lead = { prompt = 0.016, hold = 0, bhold = 0.016, swing = 0.016, ring = 0.012, impact = 0.012 }; simpan()
  end)
end
do
  local k = bagian(At, "Dodge & Trial")
  saklar(k, "Hindar", "Auto Dodge", "Gerakkan jiwa menghindari peluru")
  saklar(k, "Graze", "Graze (nyerempet peluru)", "Bonus, tapi lebih berisiko")
  saklar(k, "Trial", "Auto Trial", "Minigame ultimate bos")
  stepCfg(k, "TrialK", "Radius bahaya peluru", "Makin besar makin jauh menghindar", 0.2, 0.9, 0.02, fAngka("", 2))
  stepCfg(k, "TrialAman", "Jarak aman trial", "Piksel tambahan dari peluru", 0, 24, 1, fAngka(" px"))
  saklar(k, "Mash", "Auto Mash", "Tekan cepat & lepas cengkeraman")
end
do
  local k = bagian(At, "Battle")
  saklar(k, "AutoBattle", "Auto Battle", "Pilih skill & target sendiri")
  segmen(k, { { "brutal", "Brutal" }, { "analis", "Analis" } }, function() return cfg.ModeBattle end, function(v) cfg.ModeBattle = v; simpan() end)
  stepCfg(k, "JedaBattle", "Jeda sebelum aksi", "Kecil = cepat; terlalu kecil bisa ditolak server", 0.1, 3, 0.1, fAngka(" dtk", 1))
  saklar(k, "Simulasi", "Simulasi mesin game", "Eksperimen, kurang akurat di klien")
end
do
  local k = bagian(At, "Run, rute & layar hasil")
  saklar(k, "AutoLanjut", "Auto Lanjut", "Pilih rute setelah pertarungan")
  segmen(k, { { "untung", "Untung" }, { "sulit", "Tersulit" }, { "aman", "Aman" } }, function() return cfg.Rute end, function(v) cfg.Rute = v; simpan() end)
  saklar(k, "AutoDraft", "Auto Hadiah Bos", "Pilih item terbaik dari 3 kartu")
  segmen(k, { { "next", "Act berikut" }, { "retry", "Ulangi" }, { "off", "Off" } }, function() return cfg.AutoAct end, function(v) cfg.AutoAct = v; simpan() end)
  stepCfg(k, "JedaAct", "Jeda layar hasil", "Tunggu sebelum lanjut / pulang", 0.5, 15, 0.5, fAngka(" dtk", 1))
  saklar(k, "AutoPulang", "Pulang otomatis", "Tidak ada lanjutan / kalah: RETURN HOME")
  saklar(k, "AutoSkip", "Lewati cutscene", "Peti item, naik rank, level up, Eclipse")
  stepCfg(k, "JedaSkip", "Tunggu animasi cutscene", "Ketuk sesudah animasi selesai", 0.3, 6, 0.1, fAngka(" dtk", 1))
  saklar(k, "SkipCepat", "Lewati animasi peti langsung", "OFF: tunggu animasi selesai lalu CONTINUE")
end
do
  local k = bagian(At, "Eclipse · Godspire · Altar")
  saklar(k, "AutoEclipse", "Auto Eclipse", "Mulai Eclipse level tertinggi")
  saklar(k, "IkutTeleport", "Ikut pindah server", "Script jalan lagi di server baru")
  segmen(k, { { false, "3 act berantai" }, { true, "Boss Rush" } }, function() return cfg.EclRush end, function(v) cfg.EclRush = v; simpan() end)
  stepCfg(k, "EclHatiMin", "Heart minimal untuk mulai", "Di bawah ini Eclipse tidak dimulai", 1, 3, 1, fAngka(" heart"))
  stepCfg(k, "EclLevel", "Level Eclipse", "0 = tertinggi · maks clear terbaik + 1", 0, 500, 1, function(v) return v <= 0 and "Tertinggi" or ("E" .. v) end)
  stepCfg(k, "EclKali", "Jumlah run", "Sesudah ini Auto Eclipse berhenti · 0 = terus", 0, 200, 1, function(v) return v <= 0 and "Terus" or (v .. " run") end)
  teks(k, "Ulang act tertentu · mode 3 act berantai (Boss Rush tidak punya PLAY IT AGAIN)", 11, WARNA.redup)
  rute.buatPilihStage(k)
  stepCfg(k, "EclUlangKali", "Ulang tiap stage", "0 = terus selama aman", 0, 50, 1, function(v) return v <= 0 and "Terus" or (v .. "x") end)
  stepCfg(k, "EclUlangHati", "Heart minimal untuk ulang", "Di bawah ini lanjut ke stage berikut", 1, 3, 1, fAngka(" heart"))
  saklar(k, "EclUlangPulang", "Pulang sesudah stage terakhir", "Lewati stage sisanya, mulai lagi dari awal")
  stepCfg(k, "EclJedaKalah", "Istirahat sesudah kalah", "0 = langsung coba lagi", 0, 24, 1, function(v) return v <= 0 and "Tidak" or string.format("%d jam", v) end)
  saklar(k, "AutoUmbra", "Auto Umbra", "Bintang sesuai tujuan build")
  saklar(k, "AutoLegacy", "Auto Legacy", "Naik rank bila Glory & Gold cukup")
  stepCfg(k, "BudgetLegacy", "Budget gold Legacy", "Maksimal dari gold", 0.1, 1, 0.05, fAngka("%", 0, 100))
  saklar(k, "AutoAltar", "Auto Heart Crystal", "Beli & pakai saat heart < 3")
  saklar(k, "AutoAltarGlory", "Auto Glory Ember", "Ichor sisa -> Glory")
  saklar(k, "AutoCrucible", "Auto Crucible", "Kejar 3 bintang tiap lantai")
  stepCfg(k, "CrucibleCoba", "Percobaan per lantai", "Sebelum pindah lantai", 1, 6, 1, fAngka("x"))
  saklar(k, "AutoAbyss", "Auto Abyss", "Turun lantai Inverted Abyss")
  saklar(k, "AbyssUlang", "Abyss mulai ulang", "Sesudah jatuh, mulai lagi")
end
do
  local k = bagian(At, "Build & upgrade")
  saklar(k, "AutoBuild", "Cari build otomatis", "Hitung ulang saat inventaris berubah")
  segmen(k, { { "op", "OP" }, { "bos", "Bos" }, { "nm", "NM" }, { "tank", "Tank" } }, function() return cfg.BuildMode end,
    function(v) if cfg.BuildMode ~= v then cfg.BuildMode = v; simpan(); task.spawn(hitungUlangMode) end end)
  saklar(k, "Respec", "Izinkan reset atribut", "Bila build jauh lebih baik")
  saklar(k, "AutoBakat", "Auto bakat", "Nyalakan bintang bila ada poin sisa")
  saklar(k, "AutoUpgrade", "Auto upgrade & gem", "Sesudah ganti gear")
  stepCfg(k, "BudgetUpgrade", "Budget upgrade", "Maksimal dari gold", 0, 1, 0.05, fAngka("%", 0, 100))
  saklar(k, "AutoSupport", "Auto support skill", "Pasif terbaik ke tiap skill")
  stepCfg(k, "MaksSupport", "Support per skill", "Batas game: 2", 1, 3, 1, fAngka())
  stepCfg(k, "BudgetBeli", "Budget Bazaar", "Maksimal dari gold", 0.05, 1, 0.05, fAngka("%", 0, 100))
end
do
  local k = bagian(At, "Inventaris & surat")
  saklar(k, "AutoJual", "Auto jual gear tak berguna", "OFF bawaan. Simpan yang lebih unggul saja")
  saklar(k, "JualKelasLain", "Jual gear kelas lain", "Hanya bila Auto jual ON")
  saklar(k, "JualTempa", "Jual gear tempa +5 ke atas", "Hanya bila Auto jual ON")
  saklar(k, "MailPilih", "Ambil surat ke tas", "Gear unggul diambil duluan, lalu diperiksa build")
  saklar(k, "MailSemuaGear", "Ambil juga gear biasa", "OFF: hanya gold, bahan & gear yang lebih unggul")
  saklar(k, "LindungiModeLain", "Simpan gear unggul mode lain", "Unggul di OP/Bos/NM/Tank mana pun = tidak dijual")
  stepCfg(k, "LindungiEcl", "Lindungi gear Eclipse ≥", "Belum ditempa = tidak dijual · 0 = mati", 0, 150, 5, function(v) return v <= 0 and "Mati" or ("E" .. v) end)
  stepCfg(k, "LindungiPlus", "…selama tempa di bawah", "Sesudah setinggi ini dinilai biasa", 1, 10, 1, function(v) return "+" .. v end)
  stepCfg(k, "SisaTas", "Sisakan slot tas", "Ruang kosong yang dijaga saat ambil surat", 0, 10, 1, fAngka(" slot"))
  saklar(k, "AutoPasang", "Pasang gear unggul otomatis", "Sesudah surat diperiksa build")
end
do
  local k = bagian(At, "PvP · Ghost Duel")
  saklar(k, "AutoDuel", "Auto Duel", "Pilih lawan termudah")
end
do
  local k = bagian(At, "Simpan & reset")
  tombol(k, "Simpan sekarang").MouseButton1Click:Connect(function() cfgTersimpan = ""; simpan() end)
  tombolKonfirmasi(k, "Kembalikan semua ke bawaan", function()
    for kk, v in pairs(BAWAAN) do
      if type(v) == "table" then cfg[kk] = HttpService:JSONDecode(HttpService:JSONEncode(v)) else cfg[kk] = v end
    end
    simpan(); pcall(aturSkala)
  end)
  lPerangkatAtur = teks(k, "", 10, WARNA.redup)
end

---------------------------------------------------------------- halaman INFO
local I = halaman[6]
local function info(j, baris)
  judul(I, j)
  local k = kartu(I, 4)
  for _, b in ipairs(baris) do teks(k, b, 12) end
end
info("Cara pakai", {
  "• Fitur utama sudah ON. Cukup masuk pertarungan. Auto jual OFF: nyalakan sendiri di tab Build / Atur.",
  "• Geser panel lewat judul di atas. Tombol – untuk mengecilkan (paling ringan saat dikecilkan).",
  "• Tab <b>Atur</b>: semua angka & saklar. Bagian dibuka-tutup dengan mengetuk judulnya.",
  "• Uji dulu di <b>Easy</b> sebelum Nightmare.",
})
info("Kenapa damage tetap masuk?", {
  "• <b>Perfect</b> masih memasukkan 1% damage per pukulan.",
  "• <b>Tak bisa ditangkis</b>: hasil QTE diabaikan. Hanya BRACE (×0.5), Def & Guard yang mengurangi.",
  "• <b>DOOM</b>: damage penuh. Hanya Block/Barrier yang menahan.",
  "• Pukulan beruntun dinilai satu per satu.",
  "Auto Battle sudah memperhitungkan semua ini.",
})
info("Nightmare", {
  "• HP musuh ×2.6, damage ×2.1. Kalau kalah, karakter bisa hilang.",
  "• Pakai tujuan build <b>Nightmare</b> di tab Build.",
  "• Bunuh musuh kecil dulu; simpan Focus untuk fase bos.",
  "• Auto Lanjut otomatis memilih heal saat HP di bawah 45%.",
})
info("PvP · Ghost Duel", {
  "• Kamu harus menghabisi SEMUA HP tim lawan sebelum ronde 15. Lawan Lv100 bisa punya jutaan HP.",
  "• Angka power = kekuatan lawan dibanding kamu. Di atas ×1.5 hampir mustahil menang.",
  "• Kalah hanya −9 rating, menang +23: lawan dengan peluang ≥30% tetap menguntungkan.",
  "• Auto Duel: pilih lawan termudah, minta lawan baru bila semua terlalu kuat, dan isi tim serang penuh.",
  "• Di duel Auto Battle memakai mode KEJAR: focus dihabiskan, bertahan hanya bila mematikan.",
})
info("Auto Battle", {
  "Urutan pilihan: bunuh musuh sekali pukul → Punish ×1.5 ke musuh stagger/lemah → pecah poise → damage tertinggi.",
  "BRACE otomatis untuk serangan tak bisa ditangkis; Block/Heal saat HP rendah atau DOOM.",
})
info("Build", {
  "• Mesin mencoba semua kombinasi gear, lalu membagi poin atribut satu per satu ke stat yang paling menguntungkan.",
  "• <b>Pasang gear ini</b> & <b>Bagi poin atribut</b> perlu ditekan dua kali. Memakai perintah yang sama dengan tombol game.",
  "• Angka × adalah perkiraan dari rumus item game, untuk membandingkan.",
  "• <b>Pohon bakat</b>: aturan resmi (harus tersambung, keystone butuh 10 poin cabang). Reset atribut juga mengosongkan bakat, jadi script menyusunnya ulang otomatis.",
  "• <b>Upgrade & gem</b>: temper/forge s/d maksimal (forge gagal = level tetap), gem dari item lama dipindah, 3 gem sejenis digabung, tiap soket diisi gem terbaik. Anggaran 30% gold.",
  "• <b>Support skill</b>: game hanya mengizinkan 2 support; dipilih yang paling menaikkan build.",
})
info("Eclipse · Umbra · Godspire", {
  "• <b>Eclipse</b>: 3 clear berturut-turut di act hari ini menaikkan level (+1 poin Umbra, Glory, peti). Kalah = −1 heart dan rantai putus. Auto Eclipse berhenti 6 jam sesudah kalah, dan hanya mulai bila heart cukup.",
  "• <b>Legacy</b> (Glory + Gold) mengalikan semua stat: cara utama mengejar Eclipse yang makin berat. Dinaikkan otomatis.",
  "• <b>Umbra</b>: 1 poin per level Eclipse terbaik. Bintang dipilih dengan rumus resmi (soft cap) sesuai tujuan build; bintang lemah di ujung dipadamkan (100 gold/bintang) lalu diganti, tanpa reset 7000 gold.",
  "• <b>Crucible</b>: tiap lantai 3 bintang. SWIFT = menang dalam par ronde (Auto Battle mengejar damage). OATH ditaati: Iron Will tanpa Brace, No Prayers tanpa heal, No Mercy break 2x, Bloodletter pukulan 12%, Unbowed sisa HP >60%.",
  "• <b>Inverted Abyss</b>: satu nyawa, HP terbawa. Auto Battle hemat HP; Power terbaik diambil (godly dulu); Sanctuary heal bila HP <60%, Wager bayar HP bila HP ≥70%.",
  "• Pertarungan Godspire tidak memakan heart.",
})
info("Run otomatis", {
  "• <b>Auto Lanjut</b> memilih rute, <b>Auto Hadiah Bos</b> memilih 1 dari 3 item, <b>Act berikut</b> lanjut tanpa pulang.",
  "• Nightmare: berhenti otomatis bila kalah atau heart tinggal 1.",
  "• Pindah server (run / Eclipse / lobby): script ikut otomatis bila <b>Ikut pindah server</b> ON. Simpan script sebagai <b>workspace/AutoKK/po_terbaru.lua</b>.",
  "• Sesudah act: cutscene act clear, level up & peti item dilewati otomatis (peti ditunggu sampai animasinya selesai, lalu CONTINUE), lalu NEXT ACT atau RETURN HOME.",
})

---------------------------------------------------------------- penyegaran
local function ms(x) return math.floor(x * 1000 + 0.5) end
local function setT(o, v)
  if o.Text ~= v then o.Text = v end
end
segar = function()
  local t = tabAktif
  for _, s in ipairs(saklarList) do
    if s.hal == t or not s.hal then
      local on = cfg[s.key] and true or false
      s.pil.BackgroundColor3 = on and WARNA.hijau or WARNA.mati
      s.bulat.Position = on and UDim2.fromOffset(22, 2) or UDim2.fromOffset(2, 2)
    end
  end
  for _, sg in ipairs(segmenList) do
    if sg.hal == t or not sg.hal then
      local v = sg.getter()
      for _, x in ipairs(sg.bs) do
        local a = x.id == v
        x.b.BackgroundTransparency = a and 0 or 1
        x.b.TextColor3 = a and Color3.fromRGB(30, 24, 12) or WARNA.redup
      end
    end
  end
  setT(tabs[4], build.upgrade and "Build •" or "Build")
  if t == 1 then
    setT(angkaQ[1], tostring(stat.perfect)); setT(angkaQ[2], tostring(stat.good)); setT(angkaQ[3], tostring(stat.off))
    setT(lTerakhir, string.format('Terakhir: <b>%s</b> %s <font color="#8f8fa3">%s</font>', stat.terakhir,
      stat.ms and string.format("%+d ms", stat.ms) or "", stat.jenis))
    setT(lMini, string.format("Dodge %d (kena %d) · Trial %d · Mash %d · Sigil %d\nMode: %s",
      stat.dodgeSesi, stat.dodgeKena, stat.trialSesi, stat.mash, stat.sigil, tostring(stat.mode)))
    setT(lPerangkat, string.format("%s · input %s · gerak %s · timing prompt %d ms%s", HP and "HP/tablet" or "PC", caraSekarang(), caraGerak(),
      ms(cfg.Lead.prompt), prompt.jamBeda and "\n! jam game beda: memakai cadangan layar" or ""))
  elseif t == 5 then
    for _, st in ipairs(stepList) do local v = tonumber(st.get()); if v then setT(st.l, st.fmt(v)) end end
    if lPerangkatAtur then
      setT(lPerangkatAtur, string.format("Perangkat: %s · memori Lua %.0f MB · v%s", HP and "HP/tablet" or "PC", collectgarbage("count") / 1024, VERSI))
    end
  end
  if t ~= 2 and t ~= 3 and t ~= 4 then return end
  -- battle
  setT(lRencana, otak.rencana and esc(otak.rencana) or "Menunggu giliranmu...")
  setT(lJurus, (an.jurus ~= "" and esc(an.jurus)) or '<font color="#8f8fa3">Belum ada serangan musuh.</font>')
  setT(lAn, esc(an.teks))
  setT(lDuel, (duelInfo.teks ~= "" and esc(duelInfo.teks)) or '<font color="#8f8fa3">Buka menu Duel (The Ring) di game untuk melihat lawan.</font>')
  setT(lBazar, (bazar.jalan and "⏳ " or "") .. esc(bazar.status))
  setT(bBazar, bazar.jalan and "Mencari..." or "Cari di Bazaar")
  setT(lRute, (rute.teks ~= "" and esc(rute.teks)) or '<font color="#8f8fa3">Muncul saat layar pilihan rute terbuka.</font>')
  -- build
  for _, m in ipairs(MODE_BUILD) do if m.id == cfg.BuildMode then lModeKet.Text = m.ket end end
  local h = build.hasil
  setT(angkaB[1], h and string.format("×%.2f", h.rd) or "–")
  setT(angkaB[2], h and string.format("×%.2f", h.rb) or "–")
  setT(angkaB[3], h and string.format("×%.2f", h.re) or "–")
  for i, x in ipairs({ h and h.rd, h and h.rb, h and h.re }) do
    angkaB[i].TextColor3 = (x and x > 1.005) and WARNA.hijau or ((x and x < 0.995) and WARNA.merah or WARNA.teks)
  end
  setT(lStatusB, (build.jalan and "⏳ " or "") .. esc(build.status) .. (h and "\nDibanding build kamu sekarang." or ""))
  setT(lPesan, esc((build.pesan or "") .. (build.pesanJual and ((build.pesan and build.pesan ~= "" and "\n" or "") .. (build.jualJalan and "⏳ " or "") .. build.pesanJual) or "")))
  setT(bCari, build.jalan and "Menghitung..." or "Cari build terbaik")
  -- eclipse
  setT(lEcl, esc(GS.eclTeks ~= "" and GS.eclTeks or "Menunggu data karakter..."))
  setT(lLegacy, esc(GS.legacyTeks ~= "" and GS.legacyTeks or "-"))
  setT(lUmbra, (GS.umbraJalan and "⏳ " or "") .. esc(GS.umbraTeks ~= "" and GS.umbraTeks or "Menghitung..."))
  setT(lCruc, esc(GS.crucTeks ~= "" and GS.crucTeks or "Menunggu data Godspire..."))
  setT(lAbyss, esc(GS.abyssTeks ~= "" and GS.abyssTeks or "Menunggu data Godspire..."))
  setT(lGSLog, esc(#GS.log > 0 and table.concat(GS.log, "\n") or GS.status))
  if t == 4 and build.versi ~= versiTampil then versiTampil = build.versi; pcall(tampilBuild) end
end

local kecil = false
local function aturKecil(v)
  kecil = v
  frame.Size = UDim2.fromOffset(LEBAR, kecil and KEPALA or TINGGI)
  barTab.Visible = not kecil
  for i, p in ipairs(halaman) do p.Visible = (not kecil) and i == tabAktif end
  bMin.Text = kecil and "+" or "–"
  if not kecil then pcall(segar) end
end
bMin.MouseButton1Click:Connect(function() aturKecil(not kecil) end)
if HP then
  frame.Position = UDim2.new(0, 8, 0, 8)
  aturKecil(true)
end
task.spawn(function()
  while hidup and gui.Parent do
    if not kecil then pcall(segar) end
    task.wait(nilaiAuto(cfg.UIJeda, 1, 0.5))
  end
end)
end   -- akhir blok UI

--------------------------------------------------------------------- simpan & stop
local jedaSimpan = 0
hubung(RunService.Heartbeat, function(dt)
  jedaSimpan += dt
  if jedaSimpan > 30 then jedaSimpan = 0; simpan() end
end)
-- SKIP SINEMATIK ULTRA: tombol resmi game "SKIP >>" (TextButton "Skip", kanan bawah) yang muncul di film ULTRA
-- yang sudah pernah ditonton (canSkip). Ditekan sama seperti jari/mouse: film berhenti lewat jalur resmi game,
-- sinematik selesai normal, lalu giliran musuh & QTE bertahan berjalan seperti biasa.
local function tombolSkipFilm(o)
  if not (o:IsA("TextButton") and o.Name == "Skip" and tostring(o.Text):upper():find("SKIP") ~= nil) then return false end
  -- HANYA tombol di film sinematik (PO2_AionFilm / *Film*). Tombol Skip lain (mis. hadiah bos BossDraft) = jangan disentuh
  local x = o.Parent
  while x and x ~= pg do
    local n = tostring(x.Name)
    if n:find("Draft") or n:find("Choice") or n:find("Overlay") then return false end
    if n:find("Film") then return true end
    x = x.Parent
  end
  return false
end
local function tekanSkipFilm(o)
  if cfg.SkipUlti == "off" or not hidup then return end
  task.spawn(function()
    task.wait(0.35)
    for _ = 1, 8 do
      if not (hidup and o.Parent) or cfg.SkipUlti == "off" then return end
      if o.Visible and o.AbsoluteSize.X > 0 then
        local okK, hasilK = pcall(getgenv().POAP_klikGui, o)
        if not (okK and hasilK) then
          -- executor tanpa VirtualInputManager (sebagian HP): panggil sambungan klik tombol langsung
          pcall(function()
            if getconnections then
              for _, sig in ipairs({ o.MouseButton1Click, o.Activated }) do
                for _, c in ipairs(getconnections(sig)) do pcall(function() if c.Fire then c:Fire() elseif c.Function then c.Function() end end) end
              end
            elseif firesignal then firesignal(o.MouseButton1Click) end
          end)
        end
        stat.skipUlti = (stat.skipUlti or 0) + 1
        log("skip sinematik: tombol " .. o:GetFullName())
      end
      task.wait(0.6)
    end
  end)
end
for _, akar in ipairs({ pg, (gethui and pcall(gethui)) and gethui() or nil }) do
  if akar and akar ~= gui then
    pcall(function()
      hubung(akar.DescendantAdded, function(o) if tombolSkipFilm(o) then tekanSkipFilm(o) end end)
    end)
  end
end
G.POAP = {
  versi = VERSI, cfg = cfg, stat = stat, an = an, prompt = prompt, otak = otak, putuskan = putuskan, hitungSaran = hitungSaran, cariBuild = cariBuild, hitungUlangMode = hitungUlangMode, build = build, bazar = bazar, cariBazar = cariBazar, duelInfo = duelInfo, olahDuel = olahDuel, bagiAtribut = bagiAtribut, pasangGear = pasangGear, beliRencana = beliRencana, pilihRute = pilihRute, rute = rute, trial = trial,
  aturBakat = aturBakat, cariBakat = cariBakat, GS = GS, upgradeGear = upgradeGear, cariSupport = cariSupport, aturSupport = aturSupport, pilihDraft = pilihDraft, setelahAct = setelahAct,
  Stop = function()
    hidup = false
    for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
    table.clear(antre)
    pcall(lepasSemua)
    pcall(function() tombol(false) end)
    pcall(function() gui:Destroy() end)
    simpan()
  end,
}
segar()
-- IKUT PINDAH SERVER: Eclipse = lobby -> server run -> lobby. Antrekan script ini untuk teleport berikutnya
-- (bukan autoexec: hanya berlaku selama script jalan & Auto Eclipse ON; kode antrean membaca setelan dulu).
local KODE_ANTRE = [==[
task.wait(2)
if not game:IsLoaded() then game.Loaded:Wait() end
local okC, c = pcall(readfile, "AutoKK/pixelodyssey.json")
if okC and type(c) == "string" and c:find('"IkutTeleport":false') and not c:find('"AutoEclipse":true') then return end
-- hanya file terbaru (versi lama tidak pernah dimuat lagi), lalu cadangan internet
for _, p in ipairs({ "AutoKK/po_terbaru.lua" }) do
  local ok, src = pcall(readfile, p)
  if ok and type(src) == "string" and #src > 5000 then
    local f = loadstring(src)
    if f then task.spawn(f) return end
  end
end
-- cadangan: ambil dari internet (UrlSkrip di pengaturan, mis. GitHub raw)
local url = okC and type(c) == "string" and c:match('"UrlSkrip":"([^"]+)"')
url = url and url:gsub("\\/", "/") or "https://raw.githubusercontent.com/zxhell27/Po/refs/heads/main/Po_4.2.lua"
local okH, src = pcall(function() return game:HttpGet(url) end)
if okH and type(src) == "string" and #src > 5000 then
  local f = loadstring(src)
  if f then task.spawn(f) return end
end
warn("[POAP] file script tidak ditemukan untuk dijalankan ulang (simpan sebagai AutoKK/po_terbaru.lua)")
]==]
local function antreTeleport()
  if G.POAP_ANTRE or not (cfg.IkutTeleport or cfg.AutoEclipse) then return end
  local q = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport)
  if type(q) ~= "function" then log("queue_on_teleport tidak ada di executor ini") return end
  if pcall(q, KODE_ANTRE) then G.POAP_ANTRE = true; log("script diantrekan untuk pindah server berikutnya") end
end
antreTeleport()
task.spawn(function() while hidup do task.wait(5); pcall(antreTeleport) end end)
-- setelah teleport ke run: pesan pilihan rute bisa terlewat -> minta server mengirim ulang layar
task.delay(2.5, function()
  pcall(function()
    local ui = pg:FindFirstChild("PO2UI")
    local kartu1 = ui and ui:FindFirstChild("Card1", true)
    if kartu1 and kartu1.Visible and CmdRemote then
      log("start: layar rute sudah terbuka -> minta kirim ulang")
      CmdRemote:FireServer({ t = "ready" })
    end
  end)
end)
print("[POAP] Pixel Odyssey Auto Perfect v" .. VERSI .. " aktif (" .. (HP and "HP" or "PC") .. ")")
