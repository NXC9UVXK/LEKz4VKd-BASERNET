
--[[ ============================================================
     MONKE HUB V4.1 — FULL SCRIPT (SATU SCRIPT, LANGSUNG EXECUTE)
     • [FIX 1] RGB pojok kiri-bawah pas dengan lengkungan window
     • [FIX 2] Mini-box drag: method delta + dragOrigin (user method)
     • [FIX 3] Logo "R"
     • 10 Theme • Partikel • Close confirm Yes/No • nil-safe API
============================================================ ]]
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

--// Anti double-execute: buang instance lama
for _, parent in ipairs({CoreGui, LocalPlayer:FindFirstChildOfClass("PlayerGui")}) do
	if parent then
		for _, g in ipairs(parent:GetChildren()) do
			if g.Name == "MonkeHubV4" or g.Name == "MonkeNotifiesV4" then
				pcall(function() g:Destroy() end)
			end
		end
	end
end

local Library = {
	Version = "4.1",
	Accent = Color3.fromRGB(124, 96, 255),
	Rainbow = true,
	Particles = true,
	ToggleKey = Enum.KeyCode.RightShift,
	Open = true,
	ThemeName = "Midnight",
	_layout = {},
}
function Library:_markLayoutDirty()
	self._layoutDirty = true
end

--// ============================================================
--// THEMES
--// ============================================================
local Themes = {
	Midnight = { Background = Color3.fromRGB(15,15,19), Sidebar = Color3.fromRGB(20,20,25), Element = Color3.fromRGB(27,27,34), ElementHover = Color3.fromRGB(35,35,44), Border = Color3.fromRGB(42,42,52), Text = Color3.fromRGB(238,238,244), SubText = Color3.fromRGB(148,148,160), Accent = Color3.fromRGB(124,96,255) },
	Dark = { Background = Color3.fromRGB(18,18,18), Sidebar = Color3.fromRGB(24,24,24), Element = Color3.fromRGB(32,32,32), ElementHover = Color3.fromRGB(42,42,42), Border = Color3.fromRGB(55,55,55), Text = Color3.fromRGB(245,245,245), SubText = Color3.fromRGB(160,160,160), Accent = Color3.fromRGB(255,255,255) },
	Ocean = { Background = Color3.fromRGB(10,18,28), Sidebar = Color3.fromRGB(14,24,38), Element = Color3.fromRGB(20,32,50), ElementHover = Color3.fromRGB(28,44,66), Border = Color3.fromRGB(38,58,84), Text = Color3.fromRGB(225,240,255), SubText = Color3.fromRGB(130,160,190), Accent = Color3.fromRGB(60,170,255) },
	Emerald = { Background = Color3.fromRGB(10,20,14), Sidebar = Color3.fromRGB(14,28,20), Element = Color3.fromRGB(20,38,28), ElementHover = Color3.fromRGB(28,50,38), Border = Color3.fromRGB(38,66,50), Text = Color3.fromRGB(225,255,235), SubText = Color3.fromRGB(130,175,150), Accent = Color3.fromRGB(70,220,130) },
	Sakura = { Background = Color3.fromRGB(26,16,22), Sidebar = Color3.fromRGB(34,20,28), Element = Color3.fromRGB(46,28,38), ElementHover = Color3.fromRGB(58,36,48), Border = Color3.fromRGB(78,48,64), Text = Color3.fromRGB(255,235,245), SubText = Color3.fromRGB(190,140,165), Accent = Color3.fromRGB(255,120,180) },
	Sunset = { Background = Color3.fromRGB(26,16,12), Sidebar = Color3.fromRGB(34,22,16), Element = Color3.fromRGB(46,30,22), ElementHover = Color3.fromRGB(58,38,28), Border = Color3.fromRGB(80,52,38), Text = Color3.fromRGB(255,240,228), SubText = Color3.fromRGB(195,150,120), Accent = Color3.fromRGB(255,140,60) },
	Crimson = { Background = Color3.fromRGB(22,10,12), Sidebar = Color3.fromRGB(30,14,16), Element = Color3.fromRGB(42,20,24), ElementHover = Color3.fromRGB(54,26,32), Border = Color3.fromRGB(76,36,44), Text = Color3.fromRGB(255,232,236), SubText = Color3.fromRGB(185,130,140), Accent = Color3.fromRGB(255,70,90) },
	Cyberpunk = { Background = Color3.fromRGB(12,10,24), Sidebar = Color3.fromRGB(18,14,34), Element = Color3.fromRGB(26,20,48), ElementHover = Color3.fromRGB(34,28,62), Border = Color3.fromRGB(50,40,88), Text = Color3.fromRGB(240,235,255), SubText = Color3.fromRGB(150,140,200), Accent = Color3.fromRGB(0,240,255) },
	Light = { Background = Color3.fromRGB(240,240,246), Sidebar = Color3.fromRGB(228,228,238), Element = Color3.fromRGB(255,255,255), ElementHover = Color3.fromRGB(235,235,245), Border = Color3.fromRGB(200,200,215), Text = Color3.fromRGB(30,30,40), SubText = Color3.fromRGB(110,110,130), Accent = Color3.fromRGB(100,80,240) },
	Mono = { Background = Color3.fromRGB(8,8,8), Sidebar = Color3.fromRGB(14,14,14), Element = Color3.fromRGB(22,22,22), ElementHover = Color3.fromRGB(32,32,32), Border = Color3.fromRGB(48,48,48), Text = Color3.fromRGB(250,250,250), SubText = Color3.fromRGB(140,140,140), Accent = Color3.fromRGB(200,200,200) },
}
local Theme = {}
for k, v in pairs(Themes.Midnight) do Theme[k] = v end

--// Theme binding registry (live re-color)
local themeBindings = {}
local function bind(o, p, r)
	o[p] = Theme[r]
	table.insert(themeBindings, {o = o, p = p, r = r})
	return o
end

--// ============================================================
--// HELPERS
--// ============================================================
local function Tween(obj, dur, props, style, dir)
	if not obj or not obj.Parent then return end
	local ok, tw = pcall(function()
		return TweenService:Create(obj, TweenInfo.new(dur or .3, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	end)
	if ok and tw then tw:Play() return tw end
end
local function Corner(p, r) local c = Instance.new("UICorner") c.CornerRadius = UDim.new(0, r or 8) c.Parent = p return c end
local function Stroke(p, col, th) local s = Instance.new("UIStroke") s.Color = col or Theme.Border s.Thickness = th or 1 s.Parent = p return s end
local function Pad(p, t, l, b, r) local d = Instance.new("UIPadding") d.PaddingTop = UDim.new(0,t or 0) d.PaddingLeft = UDim.new(0,l or 0) d.PaddingBottom = UDim.new(0,b or 0) d.PaddingRight = UDim.new(0,r or 0) d.Parent = p return d end
local function safeParent(gui)
	pcall(function() gui.Parent = CoreGui end)
	if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

--// [FIX 2] Helper koneksi (ter-track per window, auto-disconnect saat destroy)
local function Connect(signal, fn, win)
	local ok, c = pcall(function() return signal:Connect(fn) end)
	if ok and c then
		if win then
			win._connections = win._connections or {}
			table.insert(win._connections, c)
		end
		return c
	end
end
local function isPressInput(inp)
	return inp.UserInputType == Enum.UserInputType.MouseButton1
		or inp.UserInputType == Enum.UserInputType.Touch
end

--// FPS counter
local fpsFrames, fpsLast = 0, os.clock()
RunService.RenderStepped:Connect(function() fpsFrames += 1 end)

--// RGB Moving Border Engine
local rgbGradients = {}
local function rainbowSeq()
	local kp = {}
	for i = 0, 6 do table.insert(kp, ColorSequenceKeypoint.new(i/6, Color3.fromHSV(i/6, 1, 1))) end
	table.insert(kp, ColorSequenceKeypoint.new(1, Color3.fromHSV(0, 1, 1)))
	return ColorSequence.new(kp)
end
local function accentSeq(c)
	return ColorSequence.new{
		ColorSequenceKeypoint.new(0, c:Lerp(Color3.new(0,0,0), .45)),
		ColorSequenceKeypoint.new(.5, c:Lerp(Color3.new(1,1,1), .2)),
		ColorSequenceKeypoint.new(1, c:Lerp(Color3.new(0,0,0), .45)),
	}
end
local function refreshRGBColors()
	for _, g in ipairs(rgbGradients) do
		if g.Parent then g.Color = Library.Rainbow and rainbowSeq() or accentSeq(Library.Accent) end
	end
end
local function registerRGB(parent)
	local g = Instance.new("UIGradient")
	g.Color = Library.Rainbow and rainbowSeq() or accentSeq(Library.Accent)
	g.Rotation = 35
	g.Parent = parent
	table.insert(rgbGradients, g)
	return g
end
RunService.RenderStepped:Connect(function()
	local off = (os.clock() * 0.18) % 1
	for i = #rgbGradients, 1, -1 do
		local g = rgbGradients[i]
		if g.Parent then g.Offset = Vector2.new(off, 0) else table.remove(rgbGradients, i) end
	end
	for i = #themeBindings, 1, -1 do
		if not themeBindings[i].o.Parent then table.remove(themeBindings, i) end
	end
end)

--// ============================================================
--// GLOBAL API
--// ============================================================
local windows = {}

function Library:SetAccent(c)
	if self ~= Library then c = self end
	if typeof(c) ~= "Color3" then return end
	Library.Accent = c
	refreshRGBColors()
	for i = #windows, 1, -1 do
		local w = windows[i]
		if w.gui and w.gui.Parent then w:SetAccent(c) else table.remove(windows, i) end
	end
end
function Library:SetRainbow(on)
	if self ~= Library then on = self end
	Library.Rainbow = not not on
	refreshRGBColors()
end
function Library:SetParticles(on)
	if self ~= Library then on = self end
	Library.Particles = not not on
end
function Library:SetTheme(name)
	if self ~= Library then name = self end
	local t = Themes[name]
	if not t then return end
	Library.ThemeName = name
	for k, v in pairs(t) do Theme[k] = v end
	for i = #themeBindings, 1, -1 do
		local b = themeBindings[i]
		if b.o.Parent then b.o[b.p] = Theme[b.r] else table.remove(themeBindings, i) end
	end
	Library:SetAccent(t.Accent or Library.Accent)
end
function Library:GetThemes()
	local list = {}
	for n in pairs(Themes) do table.insert(list, n) end
	table.sort(list)
	return list
end

--// ============================================================
--// NOTIFICATIONS (dengan progress bar)
--// ============================================================
local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "MonkeNotifiesV4"
NotifGui.ResetOnSpawn = false
NotifGui.DisplayOrder = 999
NotifGui.IgnoreGuiInset = true
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(NotifGui)

local notifyContainer = Instance.new("Frame")
notifyContainer.Size = UDim2.new(0, 290, 1, -30)
notifyContainer.Position = UDim2.new(1, -302, 0, 15)
notifyContainer.BackgroundTransparency = 1
notifyContainer.Parent = NotifGui
local notifyList = Instance.new("UIListLayout")
notifyList.SortOrder = Enum.SortOrder.LayoutOrder
notifyList.Padding = UDim.new(0, 8)
notifyList.Parent = notifyContainer
local notifyOrder = 0

function Library:Notify(text, duration, title)
	if self ~= Library then text, duration, title = self, text, duration end
	text = tostring(text or "Notification")
	duration = tonumber(duration) or 5
	notifyOrder -= 1

	local n = Instance.new("Frame")
	n.Size = UDim2.new(1, 0, 0, title and 54 or 42)
	n.LayoutOrder = notifyOrder
	bind(n, "BackgroundColor3", "Element")
	n.BorderSizePixel = 0
	n.Parent = notifyContainer
	Corner(n, 10)
	registerRGB(Stroke(n, Color3.new(1,1,1), 1.5))

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 4, 1, -16)
	bar.Position = UDim2.new(0, 8, 0, 8)
	bar.BackgroundColor3 = Library.Accent
	bar.BorderSizePixel = 0
	bar.Parent = n
	Corner(bar, 2)

	if title then
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -26, 0, 16)
		t.Position = UDim2.new(0, 20, 0, 6)
		t.BackgroundTransparency = 1
		t.Text = tostring(title)
		t.TextColor3 = Library.Accent
		t.TextSize = 12
		t.Font = Enum.Font.GothamBold
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.Parent = n
	end
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -26, 0, title and 24 or 30)
	lbl.Position = UDim2.new(0, 20, 0, title and 22 or 6)
	lbl.BackgroundTransparency = 1
	lbl.Text = text
	bind(lbl, "TextColor3", "Text")
	lbl.TextSize = 12
	lbl.Font = Enum.Font.Gotham
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextYAlignment = Enum.TextYAlignment.Center
	lbl.TextWrapped = true
	lbl.Parent = n

	local prog = Instance.new("Frame")
	prog.Size = UDim2.new(1, -16, 0, 2)
	prog.Position = UDim2.new(0, 8, 1, -5)
	prog.BackgroundColor3 = Library.Accent
	prog.BackgroundTransparency = .3
	prog.BorderSizePixel = 0
	prog.Parent = n
	Corner(prog, 2)

	n.Position = UDim2.new(1, 40, 0, 0)
	Tween(n, .45, {Position = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	Tween(prog, duration, {Size = UDim2.new(0, 0, 0, 2)}, Enum.EasingStyle.Linear)
	task.delay(duration, function()
		if not n.Parent then return end
		local tw = Tween(n, .4, {Position = UDim2.new(1, 40, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if tw then tw.Completed:Connect(function() n:Destroy() end) else n:Destroy() end
	end)
end

--// ============================================================
--// PARTICLE ENGINE (kotak & titik melayang di background UI)
--// ============================================================
local function startParticles(layer, window)
	local rng = Random.new()
	local parts = {}
	for i = 1, 24 do
		local isDot = rng:NextNumber() < 0.5
		local f = Instance.new("Frame")
		f.BorderSizePixel = 0
		f.BackgroundColor3 = window.accent
		f.BackgroundTransparency = rng:NextNumber(0.6, 0.86)
		f.ZIndex = 1
		local s = isDot and rng:NextInteger(3, 5) or rng:NextInteger(4, 8)
		f.Size = UDim2.fromOffset(s, s)
		f.Parent = layer
		Corner(f, isDot and 99 or 2)
		table.insert(parts, {
			f = f, x = 0, y = 0, init = false,
			speed = rng:NextNumber(10, 26),
			swayA = rng:NextNumber(4, 14), swayF = rng:NextNumber(0.4, 1.2),
			phase = rng:NextNumber(0, 6.28),
			rot = rng:NextNumber(0, 360), rotS = isDot and 0 or rng:NextNumber(-40, 40),
			white = rng:NextNumber(0, 0.35),
		})
	end
	window:onAccent(function(c)
		for _, p in ipairs(parts) do
			if p.f.Parent then p.f.BackgroundColor3 = c:Lerp(Color3.new(1,1,1), p.white) end
		end
	end)
	local conn
	conn = RunService.RenderStepped:Connect(function(dt)
		if not layer.Parent then conn:Disconnect() return end
		if not Library.Particles or not layer.Visible then return end
		local w, h = layer.AbsoluteSize.X, layer.AbsoluteSize.Y
		if w < 20 or h < 20 then return end
		local t = os.clock()
		for _, p in ipairs(parts) do
			if not p.init then
				p.x = rng:NextNumber(0, w); p.y = rng:NextNumber(0, h); p.init = true
			end
			p.y -= p.speed * dt
			p.x += math.sin(t * p.swayF + p.phase) * p.swayA * dt
			p.rot += p.rotS * dt
			if p.y < -10 then p.y = h + 10 p.x = rng:NextNumber(0, w) end
			if p.x < -10 then p.x = w + 8 elseif p.x > w + 10 then p.x = -8 end
			p.f.Position = UDim2.fromOffset(p.x, p.y)
			p.f.Rotation = p.rot
		end
	end)
end

--// ============================================================
--// WINDOW
--// ============================================================
function Library:CreateWindow(config)
	if self ~= Library then config = self end
	config = type(config) == "table" and config or {}
	local title = tostring(config.Title or "Monke Hub")
	local subtitle = tostring(config.Subtitle or "V4.1 • Remake")
	local OPEN_SIZE = UDim2.new(0, 580, 0, 410)

	local gui = Instance.new("ScreenGui")
	gui.Name = "MonkeHubV4"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 998
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	safeParent(gui)

	local window = { accent = config.Accent or Library.Accent, listeners = {}, offset = Vector2.new(0, 0), gui = gui, _connections = {} }
	function window:onAccent(fn) if self ~= window then fn = self end if type(fn) ~= "function" then return end table.insert(self.listeners, fn) pcall(fn, self.accent) end
	function window:SetAccent(c)
		if self ~= window then c = self end
		if typeof(c) ~= "Color3" then return end
		self.accent = c
		for _, fn in ipairs(self.listeners) do pcall(fn, c) end
	end
	table.insert(windows, window)
	if config.Accent then Library.Accent = config.Accent refreshRGBColors() end

	--// MAIN
	local main = Instance.new("Frame")
	main.Name = "Main"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.new(0.5, 0, 0.5, 0)
	main.Size = OPEN_SIZE
	bind(main, "BackgroundColor3", "Background")
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Active = true
	main.ZIndex = 40
	main.Parent = gui
	Corner(main, 12)
	registerRGB(Stroke(main, Color3.new(1,1,1), 2))
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Rotation = 90
	bgGrad.Transparency = NumberSequence.new{
		NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.15),
	}
	bgGrad.Parent = main

	--// Responsive scale (HP)
	local uiScale = Instance.new("UIScale")
	uiScale.Parent = main
	local function updateScale()
		local cam = workspace.CurrentCamera
		if not cam then return end
		local vp = cam.ViewportSize
		uiScale.Scale = math.clamp(math.min(vp.X / 640, vp.Y / 480), 0.55, 1)
	end
	updateScale()

	--// Particle layer (paling belakang)
	local particleLayer = Instance.new("Frame")
	particleLayer.Name = "Particles"
	particleLayer.Size = UDim2.new(1, 0, 1, 0)
	particleLayer.BackgroundTransparency = 1
	particleLayer.ClipsDescendants = true
	particleLayer.ZIndex = 1
	particleLayer.Parent = main
	startParticles(particleLayer, window)

	--// TOPBAR
	local topbar = Instance.new("Frame")
	topbar.Size = UDim2.new(1, 0, 0, 48)
	topbar.BackgroundTransparency = 1
	topbar.ZIndex = 45
	topbar.Parent = main

	local logo = Instance.new("Frame")
	logo.Size = UDim2.new(0, 30, 0, 30)
	logo.Position = UDim2.new(0, 12, 0.5, -15)
	logo.BackgroundColor3 = window.accent
	logo.BorderSizePixel = 0
	logo.ZIndex = 46
	logo.Parent = topbar
	Corner(logo, 8)
	registerRGB(Stroke(logo, Color3.new(1,1,1), 1.5))
	local logoTxt = Instance.new("TextLabel")
	logoTxt.Size = UDim2.new(1, 0, 1, 0)
	logoTxt.BackgroundTransparency = 1
	logoTxt.Text = "R" --// [FIX 3] Logo R (bukan M)
	logoTxt.TextColor3 = Color3.new(1,1,1)
	logoTxt.TextSize = 16
	logoTxt.Font = Enum.Font.GothamBlack
	logoTxt.ZIndex = 47
	logoTxt.Parent = logo
	window:onAccent(function(c) logo.BackgroundColor3 = c end)

	--// ============================================================
	--// [TAG] Title + badge/tag berwarna di sampingnya
	--// ============================================================
	local function textWidth(str, size, font)
		local ok, b = pcall(function()
			return TextService:GetTextSize(tostring(str), size, font, Vector2.new(2000, 40))
		end)
		if ok and b then return b.X end
		return #tostring(str) * size * 0.6
	end
	local function contrastText(c)
		local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
		return (lum > 0.6) and Color3.fromRGB(20, 20, 25) or Color3.new(1, 1, 1)
	end

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0.6, 0, 0, 18)
	titleLbl.Position = UDim2.new(0, 52, 0, 8)
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	bind(titleLbl, "TextColor3", "Text")
	titleLbl.TextSize = 15
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.ZIndex = 46
	titleLbl.Parent = topbar

	--// Konfigurasi tag (default: versi library + warna accent)
	local tagText = (config.Tag ~= nil) and tostring(config.Tag) or ("V" .. Library.Version)
	local tagCustom = (typeof(config.TagColor) == "Color3")
	local tagColor = tagCustom and config.TagColor or window.accent

	local tag = Instance.new("Frame")
	tag.Name = "TitleTag"
	tag.Size = UDim2.new(0, 40, 0, 16)
	tag.Position = UDim2.new(0, 0, 0, 9)
	tag.BackgroundColor3 = tagColor
	tag.BackgroundTransparency = 0.15
	tag.BorderSizePixel = 0
	tag.ZIndex = 46
	tag.Visible = tagText ~= ""
	tag.Parent = topbar
	Corner(tag, 99)
	local tagStroke = Stroke(tag, tagColor, 1)
	tagStroke.Transparency = 0.4

	local tagLbl = Instance.new("TextLabel")
	tagLbl.Size = UDim2.new(1, 0, 1, 0)
	tagLbl.BackgroundTransparency = 1
	tagLbl.Text = tagText
	tagLbl.TextColor3 = contrastText(tagColor)
	tagLbl.TextSize = 10
	tagLbl.Font = Enum.Font.GothamBold
	tagLbl.TextXAlignment = Enum.TextXAlignment.Center
	tagLbl.ZIndex = 47
	tagLbl.Parent = tag

	local function layoutTag()
		local tw = textWidth(titleLbl.Text, 15, Enum.Font.GothamBold)
		local tagW = textWidth(tagLbl.Text, 10, Enum.Font.GothamBold) + 16
		tag.Size = UDim2.new(0, tagW, 0, 16)
		tag.Position = UDim2.new(0, 52 + tw + 8, 0, 9)
	end
	layoutTag()

	--// Kalau TagColor tidak di-set manual, tag ikut accent/theme
	window:onAccent(function(c)
		if not tagCustom then
			tagColor = c
			tag.BackgroundColor3 = c
			tagStroke.Color = c
			tagLbl.TextColor3 = contrastText(c)
		end
	end)

	--// API live: ubah tag & title kapan saja
	function window:SetTag(text, color)
		if self ~= window then text, color = self, text end
		if text ~= nil then
			tagLbl.Text = tostring(text)
			tag.Visible = tostring(text) ~= ""
		end
		if typeof(color) == "Color3" then
			tagCustom = true
			tagColor = color
			tag.BackgroundColor3 = color
			tagStroke.Color = color
			tagLbl.TextColor3 = contrastText(color)
		end
		layoutTag()
	end
	function window:SetTitle(text)
		if self ~= window then text = self end
		titleLbl.Text = tostring(text or "")
		layoutTag()
	end
    
	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(0.6, 0, 0, 14)
	subLbl.Position = UDim2.new(0, 52, 0, 26)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitle
	bind(subLbl, "TextColor3", "SubText")
	subLbl.TextSize = 11
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 46
	subLbl.Parent = topbar

	local divider = Instance.new("Frame")
	divider.Size = UDim2.new(1, -20, 0, 1)
	divider.Position = UDim2.new(0, 10, 0, 48)
	bind(divider, "BackgroundColor3", "Border")
	divider.BorderSizePixel = 0
	divider.ZIndex = 44
	divider.Parent = main

	local function iconButton(xoff, kind)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 26, 0, 26)
		b.Position = UDim2.new(1, xoff, 0.5, -13)
		bind(b, "BackgroundColor3", "Element")
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.ZIndex = 47
		b.Parent = topbar
		Corner(b, 7)
		local lines = {}
		if kind == "close" then
			for _, rot in ipairs({45, -45}) do
				local l = Instance.new("Frame")
				l.AnchorPoint = Vector2.new(0.5, 0.5)
				l.Size = UDim2.new(0, 12, 0, 2)
				l.Position = UDim2.new(0.5, 0, 0.5, 0)
				l.Rotation = rot
				bind(l, "BackgroundColor3", "SubText")
				l.BorderSizePixel = 0
				l.ZIndex = 48
				l.Parent = b
				Corner(l, 1)
				table.insert(lines, l)
			end
			b.MouseEnter:Connect(function() Tween(b, .2, {BackgroundColor3 = Color3.fromRGB(225, 70, 70)}) for _, l in ipairs(lines) do Tween(l, .2, {BackgroundColor3 = Color3.new(1,1,1)}) end end)
			b.MouseLeave:Connect(function() Tween(b, .2, {BackgroundColor3 = Theme.Element}) for _, l in ipairs(lines) do Tween(l, .2, {BackgroundColor3 = Theme.SubText}) end end)
		else
			local l = Instance.new("Frame")
			l.AnchorPoint = Vector2.new(0.5, 0.5)
			l.Size = UDim2.new(0, 12, 0, 2)
			l.Position = UDim2.new(0.5, 0, 0.5, 0)
			bind(l, "BackgroundColor3", "SubText")
			l.BorderSizePixel = 0
			l.ZIndex = 48
			l.Parent = b
			Corner(l, 1)
			b.MouseEnter:Connect(function() Tween(b, .2, {BackgroundColor3 = Theme.ElementHover}) end)
			b.MouseLeave:Connect(function() Tween(b, .2, {BackgroundColor3 = Theme.Element}) end)
		end
		return b
	end
	local minimizeBtn = iconButton(-66, "min")
	local closeBtn = iconButton(-34, "close")

	--// DRAG WINDOW (delta + clamp)
	local dragging, dragStart, dragOrig = false, nil, nil
	local confirmOpen = false
	topbar.InputBegan:Connect(function(inp)
		if confirmOpen then return end
		if isPressInput(inp) then
			dragging = true; dragStart = inp.Position; dragOrig = window.offset
		end
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if isPressInput(inp) then dragging = false end
	end)
	UserInputService.InputChanged:Connect(function(inp)
		if confirmOpen then dragging = false return end
		if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - dragStart
			local cam = workspace.CurrentCamera
			if not cam then return end
			local vp = cam.ViewportSize
			local x = math.clamp(dragOrig.X + d.X, -(vp.X/2 - 80), vp.X/2 - 80)
			local y = math.clamp(dragOrig.Y + d.Y, -(vp.Y/2 - 60), vp.Y/2 - 60)
			window.offset = Vector2.new(x, y)
			main.Position = UDim2.new(0.5, x, 0.5, y)
		end
	end)

	--// SIDEBAR
	local sidebar = Instance.new("Frame")
	sidebar.Size = UDim2.new(0, 152, 1, -49)
	sidebar.Position = UDim2.new(0, 0, 0, 49)
	bind(sidebar, "BackgroundColor3", "Sidebar")
	sidebar.BorderSizePixel = 0
	sidebar.ZIndex = 41
	sidebar.Parent = main
	--// [FIX 1] ClipsDescendants TIDAK mengikuti lengkungan UICorner.
	--// Sidebar siku persegi previously menonjol di pojok kiri-bawah & menutupi RGB.
	--// Solusi: corner sidebar = 12 (sama dgn main) + strip atas + patch kanan-bawah.
	Corner(sidebar, 12)
	local sideTop = Instance.new("Frame")
	sideTop.Size = UDim2.new(0, 152, 0, 12)
	sideTop.Position = UDim2.new(0, 0, 0, 49)
	bind(sideTop, "BackgroundColor3", "Sidebar")
	sideTop.BorderSizePixel = 0
	sideTop.ZIndex = 41
	sideTop.Parent = main
	local sideBR = Instance.new("Frame")
	sideBR.Size = UDim2.new(0, 12, 0, 12)
	sideBR.Position = UDim2.new(0, 140, 1, -12)
	bind(sideBR, "BackgroundColor3", "Sidebar")
	sideBR.BorderSizePixel = 0
	sideBR.ZIndex = 41
	sideBR.Parent = main

	local sideList = Instance.new("UIListLayout")
	sideList.SortOrder = Enum.SortOrder.LayoutOrder
	sideList.Padding = UDim.new(0, 5)
	sideList.Parent = sidebar
	Pad(sidebar, 10, 8, 10, 8)

	--// CONTENT
	local content = Instance.new("ScrollingFrame")
	content.Size = UDim2.new(1, -152, 1, -61)
	content.Position = UDim2.new(0, 152, 0, 49)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 3
	content.ScrollBarImageColor3 = window.accent
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.ZIndex = 41
	content.Parent = main
	window:onAccent(function(c) content.ScrollBarImageColor3 = c end)

	local container = Instance.new("Frame")
	container.Size = UDim2.new(1, -24, 0, 0)
	container.Position = UDim2.new(0, 12, 0, 10)
	container.BackgroundTransparency = 1
	container.AutomaticSize = Enum.AutomaticSize.Y
	container.Parent = content
	local containerList = Instance.new("UIListLayout")
	containerList.SortOrder = Enum.SortOrder.LayoutOrder
	containerList.Padding = UDim.new(0, 8)
	containerList.Parent = container
	local spacer = Instance.new("Frame")
	spacer.Size = UDim2.new(1, 0, 0, 6)
	spacer.BackgroundTransparency = 1
	spacer.LayoutOrder = 9999
	spacer.Parent = container

	local info = nil
	local tabOrder = 0

	--// ============================================================
	--// TABS + ELEMENTS
	--// ============================================================
	function window:CreateTab(name, builtin)
		if self ~= window then name, builtin = self, name end
		name = tostring(name or "Tab")
		tabOrder += 1

		local btn = Instance.new("TextButton")
		btn.Size = UDim2.new(1, 0, 0, 34)
		btn.BackgroundColor3 = window.accent
		btn.BackgroundTransparency = 1
		btn.BorderSizePixel = 0
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.LayoutOrder = builtin and 999 or tabOrder
		btn.Parent = sidebar
		Corner(btn, 7)
		local ind = Instance.new("Frame")
		ind.Size = UDim2.new(0, 3, 0, 16)
		ind.Position = UDim2.new(0, 5, 0.5, -8)
		ind.BackgroundColor3 = window.accent
		ind.BackgroundTransparency = 1
		ind.BorderSizePixel = 0
		ind.Parent = btn
		Corner(ind, 2)
		local tabLbl = Instance.new("TextLabel")
		tabLbl.Size = UDim2.new(1, -22, 1, 0)
		tabLbl.Position = UDim2.new(0, 14, 0, 0)
		tabLbl.BackgroundTransparency = 1
		tabLbl.Text = name
		tabLbl.Font = Enum.Font.GothamMedium
		tabLbl.TextSize = 13
		bind(tabLbl, "TextColor3", "SubText")
		tabLbl.TextXAlignment = Enum.TextXAlignment.Left
		tabLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tabLbl.Parent = btn

		local tabContent = Instance.new("Frame")
		tabContent.Size = UDim2.new(1, 0, 0, 0)
		tabContent.BackgroundTransparency = 1
		tabContent.AutomaticSize = Enum.AutomaticSize.Y
		tabContent.Visible = false
		tabContent.LayoutOrder = builtin and 999 or tabOrder
		tabContent.Parent = container
		local tabList = Instance.new("UIListLayout")
		tabList.SortOrder = Enum.SortOrder.LayoutOrder
		tabList.Padding = UDim.new(0, 8)
		tabList.Parent = tabContent

		local tab = { content = tabContent, btn = btn }
		local function curAccent() return window.accent end
		local function setActive(on)
			if on then
				Tween(btn, .2, {BackgroundColor3 = curAccent(), BackgroundTransparency = .84})
				Tween(tabLbl, .2, {TextColor3 = Theme.Text})
				Tween(ind, .2, {BackgroundTransparency = 0})
			else
				Tween(btn, .2, {BackgroundTransparency = 1})
				Tween(tabLbl, .2, {TextColor3 = Theme.SubText})
				Tween(ind, .2, {BackgroundTransparency = 1})
			end
		end
		btn.MouseEnter:Connect(function()
			if window.currentTab ~= tabContent then Tween(tabLbl, .2, {TextColor3 = Theme.Text}) Tween(btn, .2, {BackgroundTransparency = .93}) end
		end)
		btn.MouseLeave:Connect(function()
			if window.currentTab ~= tabContent then
				Tween(tabLbl, .2, {TextColor3 = Theme.SubText})
				Tween(btn, .2, {BackgroundColor3 = curAccent(), BackgroundTransparency = 1})
			end
		end)
		btn.MouseButton1Click:Connect(function()
			if window.currentTab == tabContent then return end
			if window.currentTab then window.currentTab.Visible = false if window.currentTabData then window.currentTabData.setActive(false) end end
			tabContent.Visible = true
			setActive(true)
			window.currentTab = tabContent
			window.currentTabData = { setActive = setActive }
			content.CanvasPosition = Vector2.new(0, 0)
		end)
		window:onAccent(function(c)
			ind.BackgroundColor3 = c
			if window.currentTab == tabContent then btn.BackgroundColor3 = c end
		end)
		if not window.currentTab and not builtin then
			tabContent.Visible = true
			setActive(true)
			window.currentTab = tabContent
			window.currentTabData = { setActive = setActive }
		end

		local function elementFrame(h)
			local f = Instance.new("Frame")
			f.Size = UDim2.new(1, 0, 0, h)
			bind(f, "BackgroundColor3", "Element")
			f.BorderSizePixel = 0
			f.Parent = tabContent
			Corner(f, 8)
			local s = Stroke(f)
			bind(s, "Color", "Border")
			return f, s
		end
		local function normCfg(self, cfg)
			if self ~= tab then cfg = self end
			if type(cfg) ~= "table" then cfg = { Title = type(cfg) == "string" and cfg or nil } end
			return cfg
		end

		function tab:CreateSection(text)
			if self ~= tab then text = self end
			text = tostring(text or "Section")
			local holder = Instance.new("Frame")
			holder.Size = UDim2.new(1, 0, 0, 20)
			holder.BackgroundTransparency = 1
			holder.Parent = tabContent
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 3, 0, 12)
			bar.Position = UDim2.new(0, 2, 0.5, -6)
			bar.BackgroundColor3 = window.accent
			bar.BorderSizePixel = 0
			bar.Parent = holder
			Corner(bar, 2)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -14, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = text:upper()
			bind(lbl, "TextColor3", "SubText")
			lbl.TextSize = 11
			lbl.Font = Enum.Font.GothamBold
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = holder
			window:onAccent(function(c) bar.BackgroundColor3 = c end)
			return holder
		end

		function tab:CreateLabel(text)
			if self ~= tab then text = self end
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, 0, 0, 18)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(text or "")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 12
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextWrapped = true
			lbl.Parent = tabContent
			local api = {}
			api.Set = function(s, t) if s ~= api then t = s end lbl.Text = tostring(t or "") end
			return setmetatable(api, {
				__index = function(_, k) return lbl[k] end,
				__newindex = function(_, k, v) lbl[k] = v end,
			})
		end

		function tab:CreateToggle(cfg)
			cfg = normCfg(self, cfg)
			local col = cfg.Color
			local f, s = elementFrame(38)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -60, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Toggle")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local switch = Instance.new("TextButton")
			switch.Size = UDim2.new(0, 40, 0, 20)
			switch.Position = UDim2.new(1, -52, 0.5, -10)
			bind(switch, "BackgroundColor3", "Border")
			switch.BorderSizePixel = 0
			switch.Text = ""
			switch.AutoButtonColor = false
			switch.Parent = f
			Corner(switch, 99)
			local circle = Instance.new("Frame")
			circle.Size = UDim2.new(0, 14, 0, 14)
			circle.Position = UDim2.new(0, 3, 0.5, -7)
			bind(circle, "BackgroundColor3", "SubText")
			circle.BorderSizePixel = 0
			circle.Parent = switch
			Corner(circle, 99)
			local enabled = cfg.Default or false
			local function accent() return col or window.accent end
			local function update()
				if enabled then
					Tween(switch, .2, {BackgroundColor3 = accent()})
					Tween(circle, .2, {Position = UDim2.new(1, -17, 0.5, -7), BackgroundColor3 = Color3.new(1,1,1)})
				else
					Tween(switch, .2, {BackgroundColor3 = Theme.Border})
					Tween(circle, .2, {Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = Theme.SubText})
				end
			end
			update()
			window:onAccent(function() update() end)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = accent()}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			switch.MouseButton1Click:Connect(function()
				enabled = not enabled
				update()
				if cfg.Callback then task.spawn(cfg.Callback, enabled) end
			end)
			local api = {}
			api.Set = function(s2, v) if s2 ~= api then v = s2 end enabled = not not v update() if cfg.Callback then task.spawn(cfg.Callback, enabled) end end
			return api
		end

		function tab:CreateSlider(cfg)
			cfg = normCfg(self, cfg)
			local min, max = cfg.Min or 0, cfg.Max or 100
			local value = cfg.Default or min
			local col = cfg.Color
			local f, s = elementFrame(52)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.6, -12, 0, 18)
			lbl.Position = UDim2.new(0, 12, 0, 7)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Slider")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local val = Instance.new("TextLabel")
			val.Size = UDim2.new(0.4, -12, 0, 18)
			val.Position = UDim2.new(0.6, 0, 0, 7)
			val.BackgroundTransparency = 1
			val.Text = tostring(value)
			val.TextColor3 = col or window.accent
			val.TextSize = 13
			val.Font = Enum.Font.GothamBold
			val.TextXAlignment = Enum.TextXAlignment.Right
			val.Parent = f
			local track = Instance.new("Frame")
			track.Size = UDim2.new(1, -24, 0, 6)
			track.Position = UDim2.new(0, 12, 0, 34)
			bind(track, "BackgroundColor3", "Border")
			track.BorderSizePixel = 0
			track.Parent = f
			Corner(track, 99)
			local fill = Instance.new("Frame")
			fill.BackgroundColor3 = col or window.accent
			fill.BorderSizePixel = 0
			fill.Parent = track
			Corner(fill, 99)
			local knob = Instance.new("Frame")
			knob.Size = UDim2.new(0, 12, 0, 12)
			knob.BackgroundColor3 = Color3.new(1,1,1)
			knob.BorderSizePixel = 0
			knob.Parent = track
			Corner(knob, 99)
			local knobStroke = Stroke(knob, col or window.accent, 2)
			local hit = Instance.new("TextButton")
			hit.Size = UDim2.new(1, -24, 0, 20)
			hit.Position = UDim2.new(0, 12, 0, 27)
			hit.BackgroundTransparency = 1
			hit.Text = ""
			hit.Parent = f
			local function apply(v, fire)
				value = math.clamp(math.floor(tonumber(v) or min), min, max)
				local rel = (value - min) / math.max(1, max - min)
				fill.Size = UDim2.new(rel, 0, 1, 0)
				knob.Position = UDim2.new(rel, -6, 0.5, -6)
				val.Text = tostring(value)
				if fire and cfg.Callback then task.spawn(cfg.Callback, value) end
			end
			apply(value, false)
			window:onAccent(function(c)
				if not col then val.TextColor3 = c fill.BackgroundColor3 = c knobStroke.Color = c end
			end)
			local sliding = false
			hit.InputBegan:Connect(function(inp)
				if isPressInput(inp) then
					sliding = true
					local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					apply(min + (max - min) * rel, true)
				end
			end)
			UserInputService.InputChanged:Connect(function(inp)
				if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1)
					apply(min + (max - min) * rel, true)
				end
			end)
			UserInputService.InputEnded:Connect(function(inp)
				if isPressInput(inp) then sliding = false end
			end)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = col or window.accent}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			local api = {}
			api.Set = function(s2, v) if s2 ~= api then v = s2 end apply(v, true) end
			return api
		end

		function tab:CreateButton(cfg)
			cfg = normCfg(self, cfg)
			local col = cfg.Color
			local f, s = elementFrame(34)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -24, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Button")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local arrow = Instance.new("TextLabel")
			arrow.Size = UDim2.new(0, 20, 1, 0)
			arrow.Position = UDim2.new(1, -28, 0, 0)
			arrow.BackgroundTransparency = 1
			arrow.Text = "›"
			arrow.TextColor3 = col or window.accent
			arrow.TextSize = 18
			arrow.Font = Enum.Font.GothamBold
			arrow.Parent = f
			window:onAccent(function(c) if not col then arrow.TextColor3 = c end end)
			f.MouseEnter:Connect(function() Tween(f, .2, {BackgroundColor3 = Theme.ElementHover}) Tween(s, .2, {Color = col or window.accent}) end)
			f.MouseLeave:Connect(function() Tween(f, .2, {BackgroundColor3 = Theme.Element}) Tween(s, .2, {Color = Theme.Border}) end)
			local click = Instance.new("TextButton")
			click.Size = UDim2.new(1, 0, 1, 0)
			click.BackgroundTransparency = 1
			click.Text = ""
			click.Parent = f
			click.MouseButton1Click:Connect(function()
				Tween(f, .1, {Size = UDim2.new(1, -6, 0, 32)}, Enum.EasingStyle.Back)
				task.delay(.12, function() if f.Parent then Tween(f, .15, {Size = UDim2.new(1, 0, 0, 34)}, Enum.EasingStyle.Back) end end)
				if cfg.Callback then task.spawn(cfg.Callback) end
			end)
			return f
		end

		function tab:CreateTextbox(cfg)
			cfg = normCfg(self, cfg)
			local col = cfg.Color
			local f, s = elementFrame(38)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -160, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Textbox")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local box = Instance.new("TextBox")
			box.Size = UDim2.new(0, 140, 0, 24)
			box.Position = UDim2.new(1, -150, 0.5, -12)
			bind(box, "BackgroundColor3", "Background")
			box.BorderSizePixel = 0
			box.PlaceholderText = tostring(cfg.Placeholder or "Type here...")
			bind(box, "PlaceholderColor3", "SubText")
			box.Text = tostring(cfg.Default or "")
			box.TextColor3 = col or window.accent
			box.TextSize = 12
			box.Font = Enum.Font.Gotham
			box.ClearTextOnFocus = cfg.ClearOnFocus or false
			box.Parent = f
			Corner(box, 6)
			local bs = Stroke(box)
			bind(bs, "Color", "Border")
			Pad(box, 0, 8, 0, 8)
			window:onAccent(function(c) if not col then box.TextColor3 = c end end)
			box:GetPropertyChangedSignal("Text"):Connect(function()
				if cfg.Callback then task.spawn(cfg.Callback, box.Text) end
			end)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = col or window.accent}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			local api = {}
			api.Set = function(s2, t) if s2 ~= api then t = s2 end box.Text = tostring(t or "") end
			return api
		end

		function tab:CreateDropdown(cfg)
			cfg = normCfg(self, cfg)
			local options = cfg.Options or {}
			local col = cfg.Color
			local openH = 44 + math.min(#options * 30, 150) + 6
			local f, s = elementFrame(38)
			f.ClipsDescendants = true
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.5, -12, 0, 38)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Dropdown")
			bind(lbl, "TextColor3", "SubText")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local val = Instance.new("TextLabel")
			val.Size = UDim2.new(0.5, -34, 0, 38)
			val.Position = UDim2.new(0.5, 0, 0, 0)
			val.BackgroundTransparency = 1
			val.Text = tostring(cfg.Default or (options[1] or "..."))
			bind(val, "TextColor3", "Text")
			val.TextSize = 13
			val.Font = Enum.Font.GothamMedium
			val.TextXAlignment = Enum.TextXAlignment.Right
			val.TextTruncate = Enum.TextTruncate.AtEnd
			val.Parent = f
			local arrow = Instance.new("TextLabel")
			arrow.Size = UDim2.new(0, 16, 0, 16)
			arrow.Position = UDim2.new(1, -26, 0, 11)
			arrow.BackgroundTransparency = 1
			arrow.Text = "›"
			bind(arrow, "TextColor3", "SubText")
			arrow.TextSize = 16
			arrow.Font = Enum.Font.GothamBold
			arrow.Rotation = 90
			arrow.Parent = f
			local list = Instance.new("ScrollingFrame")
			list.Size = UDim2.new(1, -12, 0, 0)
			list.Position = UDim2.new(0, 6, 0, 42)
			list.BackgroundTransparency = 1
			list.BorderSizePixel = 0
			list.ScrollBarThickness = 2
			list.ScrollBarImageColor3 = Theme.Border
			list.AutomaticCanvasSize = Enum.AutomaticSize.Y
			list.CanvasSize = UDim2.new(0, 0, 0, 0)
			list.Parent = f
			local listLayout = Instance.new("UIListLayout")
			listLayout.SortOrder = Enum.SortOrder.LayoutOrder
			listLayout.Padding = UDim.new(0, 2)
			listLayout.Parent = list
			local isOpen = false
			local function toggleOpen()
				isOpen = not isOpen
				if isOpen then
					Tween(f, .3, {Size = UDim2.new(1, 0, 0, openH)})
					Tween(list, .3, {Size = UDim2.new(1, -12, 0, math.min(#options * 30, 150))})
					Tween(arrow, .3, {Rotation = -90, TextColor3 = col or window.accent})
				else
					Tween(f, .3, {Size = UDim2.new(1, 0, 0, 38)})
					Tween(list, .3, {Size = UDim2.new(1, -12, 0, 0)})
					Tween(arrow, .3, {Rotation = 90, TextColor3 = Theme.SubText})
				end
			end
			local function addOption(opt)
				local o = Instance.new("TextButton")
				o.Size = UDim2.new(1, 0, 0, 28)
				o.BackgroundColor3 = col or window.accent
				o.BackgroundTransparency = 1
				o.BorderSizePixel = 0
				o.Text = tostring(opt)
				bind(o, "TextColor3", "SubText")
				o.TextSize = 12
				o.Font = Enum.Font.Gotham
				o.TextXAlignment = Enum.TextXAlignment.Left
				o.AutoButtonColor = false
				o.Parent = list
				Corner(o, 5)
				Pad(o, 0, 8, 0, 4)
				o.MouseEnter:Connect(function() Tween(o, .15, {BackgroundTransparency = .85, TextColor3 = Theme.Text}) end)
				o.MouseLeave:Connect(function() Tween(o, .15, {BackgroundTransparency = 1, TextColor3 = Theme.SubText}) end)
				o.MouseButton1Click:Connect(function()
					val.Text = tostring(opt)
					toggleOpen()
					if cfg.Callback then task.spawn(cfg.Callback, opt) end
				end)
			end
			for _, opt in ipairs(options) do addOption(opt) end
			local head = Instance.new("TextButton")
			head.Size = UDim2.new(1, 0, 0, 38)
			head.BackgroundTransparency = 1
			head.Text = ""
			head.Parent = f
			head.MouseButton1Click:Connect(toggleOpen)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = col or window.accent}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			local api = {}
			api.Refresh = function(s2, newOpts)
				if s2 ~= api then newOpts = s2 end
				newOpts = type(newOpts) == "table" and newOpts or {}
				for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
				options = newOpts
				openH = 44 + math.min(#options * 30, 150) + 6
				for _, opt in ipairs(options) do addOption(opt) end
				if isOpen then Tween(f, .2, {Size = UDim2.new(1, 0, 0, openH)}) Tween(list, .2, {Size = UDim2.new(1, -12, 0, math.min(#options * 30, 150))}) end
			end
			api.Set = function(s2, v) if s2 ~= api then v = s2 end val.Text = tostring(v or "...") if cfg.Callback then task.spawn(cfg.Callback, v) end end
			return api
		end

		function tab:CreateKeybind(cfg)
			cfg = normCfg(self, cfg)
			local col = cfg.Color
			local f, s = elementFrame(38)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -100, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Keybind")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local badge = Instance.new("TextButton")
			badge.Size = UDim2.new(0, 78, 0, 22)
			badge.Position = UDim2.new(1, -90, 0.5, -11)
			bind(badge, "BackgroundColor3", "Background")
			badge.BorderSizePixel = 0
			badge.Text = (cfg.Default and cfg.Default.Name) or "NONE"
			badge.TextColor3 = col or window.accent
			badge.TextSize = 11
			badge.Font = Enum.Font.GothamBold
			badge.AutoButtonColor = false
			badge.Parent = f
			Corner(badge, 5)
			local bgs = Stroke(badge)
			bind(bgs, "Color", "Border")
			local current = cfg.Default or Enum.KeyCode.Unknown
			local binding = false
			window:onAccent(function(c) if not col and not binding then badge.TextColor3 = c end end)
			badge.MouseButton1Click:Connect(function()
				binding = true
				badge.Text = "..."
				badge.TextColor3 = col or window.accent
			end)
			UserInputService.InputBegan:Connect(function(inp, gp)
				if gp then return end
				if binding and inp.UserInputType == Enum.UserInputType.Keyboard then
					current = inp.KeyCode
					binding = false
					badge.Text = current.Name
					badge.TextColor3 = col or window.accent
					if cfg.Callback then task.spawn(cfg.Callback, current) end
				elseif not binding and current ~= Enum.KeyCode.Unknown and inp.KeyCode == current then
					if cfg.Callback then task.spawn(cfg.Callback, current) end
				end
			end)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = col or window.accent}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			local api = {}
			api.SetKey = function(s2, k) if s2 ~= api then k = s2 end if typeof(k) == "EnumItem" then current = k badge.Text = k.Name end end
			return api
		end

		function tab:CreateColorPicker(cfg)
			cfg = normCfg(self, cfg)
			local col = cfg.Default or Color3.fromRGB(255, 80, 80)
			local f, s = elementFrame(38)
			f.ClipsDescendants = true
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -70, 1, 0)
			lbl.Position = UDim2.new(0, 12, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Text = tostring(cfg.Title or "Color Picker")
			bind(lbl, "TextColor3", "Text")
			lbl.TextSize = 13
			lbl.Font = Enum.Font.Gotham
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.Parent = f
			local swatch = Instance.new("TextButton")
			swatch.Size = UDim2.new(0, 42, 0, 20)
			swatch.Position = UDim2.new(1, -54, 0.5, -10)
			swatch.BackgroundColor3 = col
			swatch.BorderSizePixel = 0
			swatch.Text = ""
			swatch.Parent = f
			Corner(swatch, 5)
			Stroke(swatch, Color3.new(1,1,1), 1).Transparency = .75
			local picker = Instance.new("Frame")
			picker.Size = UDim2.new(1, -16, 0, 0)
			picker.Position = UDim2.new(0, 8, 0, 42)
			picker.BackgroundTransparency = 1
			picker.ClipsDescendants = true
			picker.Parent = f
			local grid = Instance.new("UIGridLayout")
			grid.CellSize = UDim2.new(0, 26, 0, 26)
			grid.CellPadding = UDim2.new(0, 5, 0, 5)
			grid.SortOrder = Enum.SortOrder.LayoutOrder
			grid.Parent = picker
			local isOpen = false
			local function togglePicker()
				isOpen = not isOpen
				if isOpen then
					Tween(f, .3, {Size = UDim2.new(1, 0, 0, 112)})
					Tween(picker, .3, {Size = UDim2.new(1, -16, 0, 62)})
				else
					Tween(f, .3, {Size = UDim2.new(1, 0, 0, 38)})
					Tween(picker, .3, {Size = UDim2.new(1, -16, 0, 0)})
				end
			end
			local presets = {
				Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 220, 60),
				Color3.fromRGB(90, 230, 90), Color3.fromRGB(60, 220, 220), Color3.fromRGB(70, 130, 255),
				Color3.fromRGB(140, 80, 255), Color3.fromRGB(255, 80, 180), Color3.fromRGB(0, 240, 255),
				Color3.fromRGB(255, 255, 255), Color3.fromRGB(160, 160, 160), Color3.fromRGB(124, 96, 255),
			}
			for _, pc in ipairs(presets) do
				local b = Instance.new("TextButton")
				b.BackgroundColor3 = pc
				b.BorderSizePixel = 0
				b.Text = ""
				b.Parent = picker
				Corner(b, 6)
				b.MouseButton1Click:Connect(function()
					col = pc
					swatch.BackgroundColor3 = pc
					togglePicker()
					if cfg.Callback then task.spawn(cfg.Callback, pc) end
				end)
			end
			swatch.MouseButton1Click:Connect(togglePicker)
			f.MouseEnter:Connect(function() Tween(s, .2, {Color = col}) end)
			f.MouseLeave:Connect(function() Tween(s, .2, {Color = Theme.Border}) end)
			local api = {}
			api.Set = function(s2, c) if s2 ~= api then c = s2 end if typeof(c) == "Color3" then col = c swatch.BackgroundColor3 = c if cfg.Callback then task.spawn(cfg.Callback, c) end end end
			return api
		end

		return tab
	end

	--// ============================================================
	--// MINI-BOX
	--// ============================================================
	local MINI_SIZE, MINI_MARGIN = 50, 4
	local MiniToggle = Instance.new("TextButton")
	MiniToggle.AnchorPoint = Vector2.new(0.5, 0.5)
	MiniToggle.Position = UDim2.new(0, 37, 0.5, 0)
	MiniToggle.Size = UDim2.new(0, MINI_SIZE, 0, MINI_SIZE)
	bind(MiniToggle, "BackgroundColor3", "Background")
	MiniToggle.BorderSizePixel = 0
	MiniToggle.Text = ""
	MiniToggle.AutoButtonColor = false
	MiniToggle.ZIndex = 60
	MiniToggle.Parent = gui
	Corner(MiniToggle, 12)
	registerRGB(Stroke(MiniToggle, Color3.new(1,1,1), 2))
	--// [FIX 2] restore posisi mini tersimpan (jika ada)
	if Library._layout and Library._layout.Mini then
		local mx = tonumber(Library._layout.Mini.X) or 37
		local my = tonumber(Library._layout.Mini.Y) or 200
		MiniToggle.Position = UDim2.new(0, mx, 0, my)
	end

	local iconLines = {}
	local function makeLine(y)
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.new(0.5, 0, 0.5, y)
		l.Size = UDim2.new(0, 22, 0, 3)
		bind(l, "BackgroundColor3", "Text")
		l.BorderSizePixel = 0
		l.ZIndex = 62
		l.Parent = MiniToggle
		Corner(l, 2)
		table.insert(iconLines, l)
	end
	makeLine(-8) makeLine(0) makeLine(8)
	local function setMiniIcon(open)
		if open then
			Tween(iconLines[1], .3, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = 45})
			Tween(iconLines[2], .3, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = -45})
			Tween(iconLines[3], .2, {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 3)})
		else
			Tween(iconLines[1], .3, {Position = UDim2.new(0.5, 0, 0.5, -8), Rotation = 0})
			Tween(iconLines[2], .3, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = 0})
			Tween(iconLines[3], .3, {BackgroundTransparency = 0, Size = UDim2.new(0, 22, 0, 3), Position = UDim2.new(0.5, 0, 0.5, 8), Rotation = 0})
		end
	end
	local function miniHalf()
		local sz = MiniToggle.AbsoluteSize
		return ((sz.X > 0) and sz.X or MINI_SIZE) / 2, ((sz.Y > 0) and sz.Y or MINI_SIZE) / 2
	end
	local function clampMini()
		local cam = workspace.CurrentCamera
		if not cam or not MiniToggle.Parent then return end
		local vp = cam.ViewportSize
		local hw, hh = miniHalf()
		local center = MiniToggle.AbsolutePosition + MiniToggle.AbsoluteSize / 2
		local x = math.clamp(center.X, hw + MINI_MARGIN, math.max(hw + MINI_MARGIN, vp.X - hw - MINI_MARGIN))
		local y = math.clamp(center.Y, hh + MINI_MARGIN, math.max(hh + MINI_MARGIN, vp.Y - hh - MINI_MARGIN))
		MiniToggle.Position = UDim2.new(0, x, 0, y)
	end
	--// [FIX 2] setMiniPos: clamp + set, return coords (dipakai saat save layout)
	local function setMiniPos(x, y)
		local cam = workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local hw, hh = miniHalf()
		local cx = math.clamp(x, hw + MINI_MARGIN, math.max(hw + MINI_MARGIN, vp.X - hw - MINI_MARGIN))
		local cy = math.clamp(y, hh + MINI_MARGIN, math.max(hh + MINI_MARGIN, vp.Y - hh - MINI_MARGIN))
		MiniToggle.Position = UDim2.new(0, cx, 0, cy)
		return cx, cy
	end

	--// ============================================================
	--// [FIX 2] MINI-BOX DRAG — method delta + dragOrigin (user method)
	--// ============================================================
	local dragOrigin = Instance.new("Frame")
	dragOrigin.Name = "MiniDragOrigin"
	dragOrigin.AnchorPoint = Vector2.new(0, 0)
	dragOrigin.Position = UDim2.new(0, 0, 0, 0)
	dragOrigin.Size = UDim2.new(0, 0, 0, 0)
	dragOrigin.BackgroundTransparency = 1
	dragOrigin.BorderSizePixel = 0
	dragOrigin.Active = false
	dragOrigin.ZIndex = 1
	dragOrigin.Parent = gui

	local mDrag, mStart, mMoved = false, nil, 0
	local mOrigX, mOrigY = 0, 0
	Connect(MiniToggle.InputBegan, function(inp)
		if not isPressInput(inp) then return end
		mDrag = true
		mMoved = 0
		mStart = inp.Position
		local size = MiniToggle.AbsoluteSize
		if size.X > 0 and size.Y > 0 then
			local center = MiniToggle.AbsolutePosition + size / 2 - dragOrigin.AbsolutePosition
			mOrigX, mOrigY = center.X, center.Y
		else
			mOrigX = MiniToggle.Position.X.Offset
			mOrigY = MiniToggle.Position.Y.Offset
		end
	end, window)
	Connect(UserInputService.InputChanged, function(inp)
		if not mDrag then return end
		if inp.UserInputType ~= Enum.UserInputType.MouseMovement
			and inp.UserInputType ~= Enum.UserInputType.Touch then return end
		if not MiniToggle.Parent or not mStart then mDrag = false return end
		local d = inp.Position - mStart
		mMoved = math.max(mMoved, math.abs(d.X) + math.abs(d.Y))
		MiniToggle.Position = UDim2.new(0, mOrigX + d.X, 0, mOrigY + d.Y)
	end, window)
	Connect(UserInputService.InputEnded, function(inp)
		if not isPressInput(inp) then return end
		local wasDrag, moved = mDrag, mMoved
		mDrag = false
		mStart = nil
		if wasDrag and moved > 8 and MiniToggle.Parent then
			pcall(function()
				-- [1] clamp BEFORE saving -> never store off-screen coords
				local cx, cy = setMiniPos(
					MiniToggle.Position.X.Offset,
					MiniToggle.Position.Y.Offset
				)
				Library._layout = Library._layout or {}
				Library._layout.Mini = { X = math.floor(cx), Y = math.floor(cy) }
				if type(Library._markLayoutDirty) == "function" then
					Library:_markLayoutDirty()
				end
			end)
		end
	end, window)
	Connect(MiniToggle.MouseButton1Click, function()
		if mMoved > 8 then return end --// drag bukan klik
		window:Toggle()
	end, window)

	--// Re-clamp saat resolusi / viewport berubah
	local function hookViewport()
		local cam = workspace.CurrentCamera
		if cam then
			cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
				task.defer(clampMini)
				task.defer(updateScale)
			end)
		end
	end
	hookViewport()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
		task.defer(function() hookViewport() clampMini() updateScale() end)
	end)

	--// ============================================================
	--// CLOSE CONFIRM (Yes / No / Escape)
	--// ============================================================
	local confirmBlocker, confirmModal = nil, nil
	local function destroyConfirm()
		if confirmBlocker then pcall(function() confirmBlocker:Destroy() end) confirmBlocker = nil end
		if confirmModal then pcall(function() confirmModal:Destroy() end) confirmModal = nil end
		confirmOpen = false
	end
	local function showCloseConfirm()
		if confirmOpen then return end
		confirmOpen = true
		dragging = false

		confirmBlocker = Instance.new("TextButton")
		confirmBlocker.Size = UDim2.new(1, 0, 1, 0)
		confirmBlocker.BackgroundColor3 = Color3.new(0, 0, 0)
		confirmBlocker.BackgroundTransparency = 0.45
		confirmBlocker.BorderSizePixel = 0
		confirmBlocker.Text = ""
		confirmBlocker.AutoButtonColor = false
		confirmBlocker.ZIndex = 90
		confirmBlocker.Parent = main

		confirmModal = Instance.new("Frame")
		confirmModal.AnchorPoint = Vector2.new(0.5, 0.5)
		confirmModal.Position = UDim2.new(0.5, 0, 0.5, 0)
		confirmModal.Size = UDim2.new(0, 300, 0, 150)
		bind(confirmModal, "BackgroundColor3", "Sidebar")
		confirmModal.BorderSizePixel = 0
		confirmModal.ZIndex = 91
		confirmModal.Parent = main
		Corner(confirmModal, 10)
		registerRGB(Stroke(confirmModal, Color3.new(1,1,1), 2))
		local mScale = Instance.new("UIScale")
		mScale.Scale = 0.9
		mScale.Parent = confirmModal
		Tween(mScale, .2, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

		local cTitle = Instance.new("TextLabel")
		cTitle.Size = UDim2.new(1, -32, 0, 20)
		cTitle.Position = UDim2.new(0, 16, 0, 14)
		cTitle.BackgroundTransparency = 1
		cTitle.Text = "Destroy Interface?"
		bind(cTitle, "TextColor3", "Text")
		cTitle.TextSize = 15
		cTitle.Font = Enum.Font.GothamBold
		cTitle.TextXAlignment = Enum.TextXAlignment.Left
		cTitle.ZIndex = 92
		cTitle.Parent = confirmModal
		local cSub = Instance.new("TextLabel")
		cSub.Size = UDim2.new(1, -32, 0, 34)
		cSub.Position = UDim2.new(0, 16, 0, 38)
		cSub.BackgroundTransparency = 1
		cSub.Text = "Are you sure want destroy this Interface?"
		bind(cSub, "TextColor3", "SubText")
		cSub.TextSize = 12
		cSub.Font = Enum.Font.Gotham
		cSub.TextXAlignment = Enum.TextXAlignment.Left
		cSub.TextYAlignment = Enum.TextYAlignment.Top
		cSub.TextWrapped = true
		cSub.ZIndex = 92
		cSub.Parent = confirmModal

		local btnRow = Instance.new("Frame")
		btnRow.Size = UDim2.new(1, -32, 0, 32)
		btnRow.Position = UDim2.new(0, 16, 1, -46)
		btnRow.BackgroundTransparency = 1
		btnRow.ZIndex = 92
		btnRow.Parent = confirmModal
		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Padding = UDim.new(0, 10)
		rowLayout.Parent = btnRow

		local noBtn = Instance.new("TextButton")
		noBtn.Size = UDim2.new(0, 80, 0, 32)
		bind(noBtn, "BackgroundColor3", "Element")
		noBtn.BorderSizePixel = 0
		noBtn.Text = "No"
		bind(noBtn, "TextColor3", "Text")
		noBtn.TextSize = 13
		noBtn.Font = Enum.Font.GothamMedium
		noBtn.AutoButtonColor = false
		noBtn.LayoutOrder = 1
		noBtn.ZIndex = 93
		noBtn.Parent = btnRow
		Corner(noBtn, 7)
		local ns = Stroke(noBtn)
		bind(ns, "Color", "Border")
		noBtn.MouseEnter:Connect(function() Tween(noBtn, .15, {BackgroundColor3 = Theme.ElementHover}) end)
		noBtn.MouseLeave:Connect(function() Tween(noBtn, .15, {BackgroundColor3 = Theme.Element}) end)
		noBtn.MouseButton1Click:Connect(destroyConfirm)

		local yesBtn = Instance.new("TextButton")
		yesBtn.Size = UDim2.new(0, 80, 0, 32)
		yesBtn.BackgroundColor3 = Color3.fromRGB(225, 70, 70)
		yesBtn.BorderSizePixel = 0
		yesBtn.Text = "Yes"
		yesBtn.TextColor3 = Color3.new(1, 1, 1)
		yesBtn.TextSize = 13
		yesBtn.Font = Enum.Font.GothamBold
		yesBtn.AutoButtonColor = false
		yesBtn.LayoutOrder = 2
		yesBtn.ZIndex = 93
		yesBtn.Parent = btnRow
		Corner(yesBtn, 7)
		yesBtn.MouseEnter:Connect(function() Tween(yesBtn, .15, {BackgroundColor3 = Color3.fromRGB(255, 95, 95)}) end)
		yesBtn.MouseLeave:Connect(function() Tween(yesBtn, .15, {BackgroundColor3 = Color3.fromRGB(225, 70, 70)}) end)
		yesBtn.MouseButton1Click:Connect(function()
			destroyConfirm()
			local tw = Tween(main, .25, {Size = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			if tw then tw.Completed:Connect(function() gui:Destroy() end) else gui:Destroy() end
		end)
	end

	--// ============================================================
	--// TOGGLE / DESTROY / INFO CARD
	--// ============================================================
	function window:Toggle(force)
		if self ~= window then force = self end
		destroyConfirm()
		local open = (force ~= nil) and force or not Library.Open
		Library.Open = open
		if info then info.Visible = open end
		if open then
			main.Visible = true
			Tween(main, .35, {Size = OPEN_SIZE}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			local tw = Tween(main, .25, {Size = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			if tw then tw.Completed:Connect(function() if not Library.Open then main.Visible = false end end)
			else main.Visible = false end
		end
		setMiniIcon(open)
	end
	function window:SetInfoCard(vis)
		if self ~= window then vis = self end
		if info then info.Visible = not not vis end
	end
	function window:Destroy()
		destroyConfirm()
		if self._connections then
			for _, c in ipairs(self._connections) do pcall(function() c:Disconnect() end) end
			self._connections = nil
		end
		pcall(function() gui:Destroy() end)
	end
	gui.Destroying:Connect(function()
		if window._connections then
			for _, c in ipairs(window._connections) do pcall(function() c:Disconnect() end) end
			window._connections = nil
		end
	end)

	minimizeBtn.MouseButton1Click:Connect(function() window:Toggle(false) end)
	closeBtn.MouseButton1Click:Connect(showCloseConfirm)
	UserInputService.InputBegan:Connect(function(inp, gp)
		if gp then return end
		if confirmOpen then
			if inp.KeyCode == Enum.KeyCode.Escape then destroyConfirm() end
			return
		end
		if inp.KeyCode == Library.ToggleKey then window:Toggle() end
	end)

	info = Instance.new("Frame")
	info.Size = UDim2.new(0, 230, 0, 74)
	info.Position = UDim2.new(0, 12, 1, -86)
	bind(info, "BackgroundColor3", "Background")
	info.BackgroundTransparency = 0.1
	info.BorderSizePixel = 0
	info.ZIndex = 55
	info.Parent = gui
	info.Visible = Library.Open
	Corner(info, 10)
	local is = Stroke(info)
	bind(is, "Color", "Border")
	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.new(0, 48, 0, 48)
	avatar.Position = UDim2.new(0, 13, 0.5, -24)
	bind(avatar, "BackgroundColor3", "Element")
	avatar.BorderSizePixel = 0
	avatar.Parent = info
	Corner(avatar, 99)
	registerRGB(Stroke(avatar, Color3.new(1,1,1), 2))
	avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=420&h=420"
	local nameLbl = Instance.new("TextLabel")
	nameLbl.Size = UDim2.new(1, -74, 0, 18)
	nameLbl.Position = UDim2.new(0, 70, 0, 11)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Text = LocalPlayer.DisplayName
	bind(nameLbl, "TextColor3", "Text")
	nameLbl.TextSize = 13
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.Parent = info
	local userLbl = Instance.new("TextLabel")
	userLbl.Size = UDim2.new(1, -74, 0, 14)
	userLbl.Position = UDim2.new(0, 70, 0, 29)
	userLbl.BackgroundTransparency = 1
	userLbl.Text = "@" .. LocalPlayer.Name
	bind(userLbl, "TextColor3", "SubText")
	userLbl.TextSize = 10
	userLbl.Font = Enum.Font.Gotham
	userLbl.TextXAlignment = Enum.TextXAlignment.Left
	userLbl.TextTruncate = Enum.TextTruncate.AtEnd
	userLbl.Parent = info
	local statsLbl = Instance.new("TextLabel")
	statsLbl.Size = UDim2.new(1, -74, 0, 14)
	statsLbl.Position = UDim2.new(0, 70, 0, 45)
	statsLbl.BackgroundTransparency = 1
	statsLbl.Text = "FPS -- | Ping --ms"
	statsLbl.TextColor3 = window.accent
	statsLbl.TextSize = 10
	statsLbl.Font = Enum.Font.GothamMedium
	statsLbl.TextXAlignment = Enum.TextXAlignment.Left
	statsLbl.Parent = info
	window:onAccent(function(c) statsLbl.TextColor3 = c end)
	task.spawn(function()
		while info.Parent do
			task.wait(1)
			local now = os.clock()
			local fps = math.floor(fpsFrames / math.max(now - fpsLast, 0.0001))
			fpsFrames, fpsLast = 0, now
			local ping = 0
			pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
			if statsLbl.Parent then statsLbl.Text = "FPS " .. math.min(fps, 999) .. " | Ping " .. ping .. "ms" end
		end
	end)

	--// ============================================================
	--// BUILT-IN TAB: INTERFACE
	--// ============================================================
	local uiTab = window:CreateTab("INTERFACE", true)
	uiTab:CreateSection("Appearance")
	uiTab:CreateDropdown({
		Title = "Theme",
		Options = Library:GetThemes(),
		Default = Library.ThemeName,
		Callback = function(opt)
			Library:SetTheme(opt)
			Library:Notify("Theme applied: " .. tostring(opt), 2.5, "Theme")
		end
	})
	uiTab:CreateToggle({
		Title = "Rainbow Border",
		Default = Library.Rainbow,
		Callback = function(v) Library:SetRainbow(v) end
	})
	uiTab:CreateToggle({
		Title = "Background Particles",
		Default = Library.Particles,
		Callback = function(v) Library:SetParticles(v) end
	})
	uiTab:CreateColorPicker({
		Title = "Accent Color",
		Default = Library.Accent,
		Callback = function(c)
			Library:SetRainbow(false)
			Library:SetAccent(c)
		end
	})
	uiTab:CreateSection("Behavior")
	uiTab:CreateKeybind({
		Title = "Toggle UI Key",
		Default = Library.ToggleKey,
		Callback = function(k) Library.ToggleKey = k end
	})
	uiTab:CreateToggle({
		Title = "Player Info Card",
		Default = true,
		Callback = function(v) window:SetInfoCard(v) end
	})
	uiTab:CreateSection("About")
	uiTab:CreateLabel("MONKE HUB V" .. Library.Version .. " • Full Remake")
	uiTab:CreateLabel("10 themes • particles • nil-safe API")

	setMiniIcon(true)
	task.defer(clampMini)
	return window
end

return Library
