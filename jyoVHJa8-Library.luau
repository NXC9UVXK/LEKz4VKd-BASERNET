--[[ Ro-Netrium V5.11 — Updated by Zaycapcay. Execute whole file as ONE loadstring. USAGE at end of file. ]]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local TextService = game:GetService("TextService")
local LocalPlayer = Players.LocalPlayer

--// Anti duplicate environment
local Env = (typeof(getgenv) == "function" and getgenv()) or _G
local Generation = (type(Env) == "table" and tonumber(Env.ZethHubGeneration) or 0) + 1
if type(Env) == "table" then Env.ZethHubGeneration = Generation end

local function purgeOldGuis()
	local targets = {
		"Ro-Netrium", "Ro-NetriumUPD", "Ro-NetriumV4", "Ro-NetriumV5",
		"ZethHubV5", "ZethNotifies", "ZethGameChecker", "RoNetriumNotifies", "RoNetriumMini",
		"JoinLeaveNotificationGui", "ZethFallbackNotify",
	}
	local parents = {
		game:GetService("CoreGui"),
		LocalPlayer:FindFirstChild("PlayerGui"),
	}
	if typeof(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and hui then table.insert(parents, hui) end
	end
	for _, parent in ipairs(parents) do
		if parent then
			for _, child in ipairs(parent:GetChildren()) do
				if child:IsA("ScreenGui") then
					for _, name in ipairs(targets) do
						if child.Name == name then pcall(function() child:Destroy() end) end
					end
				end
			end
		end
	end
end

local PreviousLibrary = type(Env) == "table" and Env.ZethHubLibrary or nil
if PreviousLibrary and type(PreviousLibrary.Destroy) == "function" then
	pcall(function() PreviousLibrary:Destroy() end)
end
purgeOldGuis()

local Library = {
	Version = "5.11.5",
	Accent = Color3.fromRGB(255, 255, 255),
	Rainbow = true,
	ToggleKey = Enum.KeyCode.RightShift,
	Open = true,
	Flags = {},
	Generation = Generation,
	_connections = {},
	_windows = {},
	_destroyed = false,
	AnimationSpeed = 1,
	_searchIndex = {},
	_elements = {},
	_saveFile = "autosave",
	_autoLoaded = false,
	_loading = false,
	_gameChecked = false,
	SessionStart = os.clock(),
	AutoSave = { Enabled = false, Interval = 60, File = "autosave" },
	AutoLoad = { Enabled = true, File = "autosave" },
	Effects = { Particles = true, Crystals = true, GridOverlay = true, Glow = true, Ripple = true, Shadow = true },
	Locked = false,
	_lockables = {},
	_layout = {},
	NotificationMax = 4, -- [12] max simultaneous notifications
	_notifyOrder = 0,
}

local Theme = {
	Background = Color3.fromRGB(12, 12, 14),
	Sidebar = Color3.fromRGB(8, 8, 10),
	Element = Color3.fromRGB(22, 22, 26),
	ElementHover = Color3.fromRGB(32, 32, 38),
	Border = Color3.fromRGB(70, 70, 78),
	Text = Color3.fromRGB(255, 255, 255),
	SubText = Color3.fromRGB(165, 165, 172),
	MainBorderThickness = 3,
	ElementBorderThickness = 1.6,
	BorderThickness = 1.6,
	BorderTransparency = 0,
	BorderGlow = true,
	GlowTransparency = 0.68,
	RainbowSpeed = 0.12,
	ParticleCount = 28,
	CrystalCount = 12,
	GridSpacing = 26,
	GridThickness = 2,
	GridTransparency = 0.82,
	ScanThickness = 3,
	ScanTransparency = 0.55,
}
Theme.Close = Color3.fromRGB(225, 70, 70)
Theme.CloseHover = Color3.fromRGB(255, 95, 95)
Theme.ClosePressed = Color3.fromRGB(185, 45, 45)
Theme.CloseText = Color3.fromRGB(255, 255, 255)
Theme.ConfirmBackground = Color3.fromRGB(18, 18, 18)
Theme.ConfirmText = Color3.fromRGB(255, 255, 255)
Theme.ConfirmSubText = Color3.fromRGB(180, 180, 180)
Theme.Neutral = Color3.fromRGB(60, 60, 60)
Theme.NeutralHover = Color3.fromRGB(85, 85, 85)
Theme.Disabled = Color3.fromRGB(100, 100, 100)
Theme.DisabledText = Color3.fromRGB(150, 150, 150)

Theme.Presets = {
	["Solid"] = { Rainbow = false, Accent = Color3.fromRGB(255, 255, 255), Colors = {
		Background = Color3.fromRGB(12, 12, 14), Sidebar = Color3.fromRGB(8, 8, 10),
		Element = Color3.fromRGB(22, 22, 26), ElementHover = Color3.fromRGB(32, 32, 38),
		Border = Color3.fromRGB(70, 70, 78), Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(165, 165, 172) } },
	["RGB Rainbow"] = { Rainbow = true, Colors = {
		Background = Color3.fromRGB(10, 10, 12), Sidebar = Color3.fromRGB(7, 7, 9),
		Element = Color3.fromRGB(20, 20, 24), ElementHover = Color3.fromRGB(30, 30, 36),
		Border = Color3.fromRGB(80, 80, 90), Text = Color3.fromRGB(255, 255, 255), SubText = Color3.fromRGB(170, 170, 178) } },
	["Neon Blue"] = { Rainbow = false, Accent = Color3.fromRGB(60, 170, 255), Colors = {
		Background = Color3.fromRGB(9, 12, 18), Sidebar = Color3.fromRGB(6, 9, 14),
		Element = Color3.fromRGB(18, 24, 34), ElementHover = Color3.fromRGB(28, 38, 54),
		Border = Color3.fromRGB(55, 90, 130), Text = Color3.fromRGB(240, 248, 255), SubText = Color3.fromRGB(150, 175, 200) } },
	["Emerald"] = { Rainbow = false, Accent = Color3.fromRGB(46, 230, 110), Colors = {
		Background = Color3.fromRGB(10, 14, 12), Sidebar = Color3.fromRGB(7, 10, 9),
		Element = Color3.fromRGB(18, 26, 22), ElementHover = Color3.fromRGB(28, 40, 34),
		Border = Color3.fromRGB(50, 90, 70), Text = Color3.fromRGB(240, 255, 245), SubText = Color3.fromRGB(150, 190, 165) } },
	["Sunset"] = { Rainbow = false, Accent = Color3.fromRGB(255, 120, 60), Colors = {
		Background = Color3.fromRGB(16, 11, 12), Sidebar = Color3.fromRGB(11, 8, 9),
		Element = Color3.fromRGB(28, 20, 22), ElementHover = Color3.fromRGB(42, 30, 34),
		Border = Color3.fromRGB(100, 60, 55), Text = Color3.fromRGB(255, 245, 240), SubText = Color3.fromRGB(200, 160, 150) } },
	["Ocean"] = { Rainbow = false, Accent = Color3.fromRGB(40, 210, 220), Colors = {
		Background = Color3.fromRGB(8, 14, 16), Sidebar = Color3.fromRGB(5, 10, 12),
		Element = Color3.fromRGB(16, 26, 30), ElementHover = Color3.fromRGB(24, 38, 44),
		Border = Color3.fromRGB(45, 95, 105), Text = Color3.fromRGB(235, 255, 255), SubText = Color3.fromRGB(145, 185, 190) } },
	["Violet"] = { Rainbow = false, Accent = Color3.fromRGB(170, 90, 255), Colors = {
		Background = Color3.fromRGB(13, 10, 18), Sidebar = Color3.fromRGB(9, 7, 13),
		Element = Color3.fromRGB(24, 18, 34), ElementHover = Color3.fromRGB(36, 28, 50),
		Border = Color3.fromRGB(85, 60, 120), Text = Color3.fromRGB(248, 240, 255), SubText = Color3.fromRGB(180, 160, 205) } },
	["Crimson"] = { Rainbow = false, Accent = Color3.fromRGB(255, 70, 90), Colors = {
		Background = Color3.fromRGB(16, 9, 11), Sidebar = Color3.fromRGB(11, 6, 8),
		Element = Color3.fromRGB(30, 16, 20), ElementHover = Color3.fromRGB(44, 24, 30),
		Border = Color3.fromRGB(110, 45, 55), Text = Color3.fromRGB(255, 240, 242), SubText = Color3.fromRGB(205, 150, 158) } },
	["Gold"] = { Rainbow = false, Accent = Color3.fromRGB(255, 200, 70), Colors = {
		Background = Color3.fromRGB(15, 13, 9), Sidebar = Color3.fromRGB(10, 9, 6),
		Element = Color3.fromRGB(28, 24, 16), ElementHover = Color3.fromRGB(42, 36, 24),
		Border = Color3.fromRGB(105, 88, 45), Text = Color3.fromRGB(255, 250, 235), SubText = Color3.fromRGB(205, 190, 150) } },
	["Cyberpunk"] = { Rainbow = false, Accent = Color3.fromRGB(255, 40, 200), Colors = {
		Background = Color3.fromRGB(10, 8, 16), Sidebar = Color3.fromRGB(6, 5, 11),
		Element = Color3.fromRGB(20, 14, 32), ElementHover = Color3.fromRGB(32, 22, 50),
		Border = Color3.fromRGB(90, 40, 130), Text = Color3.fromRGB(255, 240, 255), SubText = Color3.fromRGB(190, 150, 210) } },
	["Toxic"] = { Rainbow = false, Accent = Color3.fromRGB(170, 255, 60), Colors = {
		Background = Color3.fromRGB(10, 13, 8), Sidebar = Color3.fromRGB(7, 9, 5),
		Element = Color3.fromRGB(18, 24, 14), ElementHover = Color3.fromRGB(28, 38, 22),
		Border = Color3.fromRGB(65, 95, 40), Text = Color3.fromRGB(240, 255, 230), SubText = Color3.fromRGB(160, 190, 135) } },
	["Sakura"] = { Rainbow = false, Accent = Color3.fromRGB(255, 140, 190), Colors = {
		Background = Color3.fromRGB(16, 11, 14), Sidebar = Color3.fromRGB(11, 8, 10),
		Element = Color3.fromRGB(30, 20, 26), ElementHover = Color3.fromRGB(44, 30, 38),
		Border = Color3.fromRGB(110, 70, 90), Text = Color3.fromRGB(255, 242, 248), SubText = Color3.fromRGB(205, 165, 185) } },
	["Ice"] = { Rainbow = false, Accent = Color3.fromRGB(150, 220, 255), Colors = {
		Background = Color3.fromRGB(10, 13, 16), Sidebar = Color3.fromRGB(7, 9, 12),
		Element = Color3.fromRGB(18, 24, 30), ElementHover = Color3.fromRGB(28, 38, 46),
		Border = Color3.fromRGB(60, 95, 120), Text = Color3.fromRGB(240, 250, 255), SubText = Color3.fromRGB(160, 185, 205) } },
	["Blood Moon"] = { Rainbow = false, Accent = Color3.fromRGB(220, 40, 60), Colors = {
		Background = Color3.fromRGB(12, 7, 8), Sidebar = Color3.fromRGB(8, 5, 6),
		Element = Color3.fromRGB(24, 12, 15), ElementHover = Color3.fromRGB(38, 20, 24),
		Border = Color3.fromRGB(95, 35, 45), Text = Color3.fromRGB(255, 235, 238), SubText = Color3.fromRGB(195, 140, 148) } },
	["Forest"] = { Rainbow = false, Accent = Color3.fromRGB(90, 200, 120), Colors = {
		Background = Color3.fromRGB(9, 12, 10), Sidebar = Color3.fromRGB(6, 8, 7),
		Element = Color3.fromRGB(16, 22, 18), ElementHover = Color3.fromRGB(26, 34, 28),
		Border = Color3.fromRGB(45, 80, 58), Text = Color3.fromRGB(238, 255, 244), SubText = Color3.fromRGB(150, 185, 160) } },
	["Royal"] = { Rainbow = false, Accent = Color3.fromRGB(120, 90, 255), Colors = {
		Background = Color3.fromRGB(11, 10, 17), Sidebar = Color3.fromRGB(7, 7, 12),
		Element = Color3.fromRGB(20, 18, 32), ElementHover = Color3.fromRGB(32, 28, 50),
		Border = Color3.fromRGB(75, 65, 125), Text = Color3.fromRGB(245, 242, 255), SubText = Color3.fromRGB(170, 165, 210) } },
	["Amber"] = { Rainbow = false, Accent = Color3.fromRGB(255, 170, 50), Colors = {
		Background = Color3.fromRGB(15, 12, 8), Sidebar = Color3.fromRGB(10, 8, 5),
		Element = Color3.fromRGB(28, 22, 14), ElementHover = Color3.fromRGB(42, 34, 22),
		Border = Color3.fromRGB(105, 80, 40), Text = Color3.fromRGB(255, 248, 235), SubText = Color3.fromRGB(205, 180, 140) } },
	["Mono"] = { Rainbow = false, Accent = Color3.fromRGB(210, 210, 210), Colors = {
		Background = Color3.fromRGB(14, 14, 14), Sidebar = Color3.fromRGB(9, 9, 9),
		Element = Color3.fromRGB(24, 24, 24), ElementHover = Color3.fromRGB(34, 34, 34),
		Border = Color3.fromRGB(70, 70, 70), Text = Color3.fromRGB(245, 245, 245), SubText = Color3.fromRGB(160, 160, 160) } },
	["Lava"] = { Rainbow = false, Accent = Color3.fromRGB(255, 90, 30), Colors = {
		Background = Color3.fromRGB(14, 8, 6), Sidebar = Color3.fromRGB(9, 5, 4),
		Element = Color3.fromRGB(26, 14, 10), ElementHover = Color3.fromRGB(40, 22, 16),
		Border = Color3.fromRGB(100, 45, 30), Text = Color3.fromRGB(255, 240, 230), SubText = Color3.fromRGB(200, 150, 130) } },
	["Mint"] = { Rainbow = false, Accent = Color3.fromRGB(80, 240, 190), Colors = {
		Background = Color3.fromRGB(9, 14, 13), Sidebar = Color3.fromRGB(6, 10, 9),
		Element = Color3.fromRGB(16, 26, 24), ElementHover = Color3.fromRGB(24, 38, 35),
		Border = Color3.fromRGB(45, 95, 85), Text = Color3.fromRGB(235, 255, 250), SubText = Color3.fromRGB(145, 190, 180) } },
	["Peach"] = { Rainbow = false, Accent = Color3.fromRGB(255, 155, 120), Colors = {
		Background = Color3.fromRGB(16, 12, 11), Sidebar = Color3.fromRGB(11, 8, 7),
		Element = Color3.fromRGB(30, 22, 20), ElementHover = Color3.fromRGB(44, 32, 29),
		Border = Color3.fromRGB(110, 75, 68), Text = Color3.fromRGB(255, 245, 240), SubText = Color3.fromRGB(205, 170, 160) } },
	["Aurora"] = { Rainbow = false, Accent = Color3.fromRGB(80, 255, 180), Colors = {
		Background = Color3.fromRGB(7, 13, 15), Sidebar = Color3.fromRGB(5, 9, 11),
		Element = Color3.fromRGB(13, 25, 27), ElementHover = Color3.fromRGB(20, 38, 40),
		Border = Color3.fromRGB(40, 105, 90), Text = Color3.fromRGB(232, 255, 248), SubText = Color3.fromRGB(140, 195, 180) } },
	["Synthwave"] = { Rainbow = false, Accent = Color3.fromRGB(255, 60, 170), Colors = {
		Background = Color3.fromRGB(16, 8, 24), Sidebar = Color3.fromRGB(11, 5, 18),
		Element = Color3.fromRGB(28, 14, 44), ElementHover = Color3.fromRGB(42, 20, 64),
		Border = Color3.fromRGB(120, 50, 160), Text = Color3.fromRGB(255, 235, 250), SubText = Color3.fromRGB(200, 150, 220) } },
	["Dracula"] = { Rainbow = false, Accent = Color3.fromRGB(189, 147, 249), Colors = {
		Background = Color3.fromRGB(24, 25, 34), Sidebar = Color3.fromRGB(18, 19, 27),
		Element = Color3.fromRGB(36, 38, 52), ElementHover = Color3.fromRGB(50, 52, 70),
		Border = Color3.fromRGB(68, 71, 90), Text = Color3.fromRGB(248, 248, 242), SubText = Color3.fromRGB(150, 152, 180) } },
	["Nord"] = { Rainbow = false, Accent = Color3.fromRGB(136, 192, 208), Colors = {
		Background = Color3.fromRGB(24, 28, 36), Sidebar = Color3.fromRGB(18, 21, 28),
		Element = Color3.fromRGB(40, 46, 58), ElementHover = Color3.fromRGB(54, 62, 78),
		Border = Color3.fromRGB(76, 86, 106), Text = Color3.fromRGB(236, 239, 244), SubText = Color3.fromRGB(160, 170, 190) } },
	["Rose Gold"] = { Rainbow = false, Accent = Color3.fromRGB(255, 170, 160), Colors = {
		Background = Color3.fromRGB(20, 13, 14), Sidebar = Color3.fromRGB(14, 9, 10),
		Element = Color3.fromRGB(36, 24, 26), ElementHover = Color3.fromRGB(52, 34, 37),
		Border = Color3.fromRGB(130, 85, 90), Text = Color3.fromRGB(255, 240, 238), SubText = Color3.fromRGB(210, 170, 170) } },
	["Matcha"] = { Rainbow = false, Accent = Color3.fromRGB(170, 220, 120), Colors = {
		Background = Color3.fromRGB(13, 16, 10), Sidebar = Color3.fromRGB(9, 11, 7),
		Element = Color3.fromRGB(24, 30, 18), ElementHover = Color3.fromRGB(36, 45, 27),
		Border = Color3.fromRGB(80, 105, 55), Text = Color3.fromRGB(245, 252, 235), SubText = Color3.fromRGB(180, 200, 150) } },
	["Deep Sea"] = { Rainbow = false, Accent = Color3.fromRGB(30, 140, 255), Colors = {
		Background = Color3.fromRGB(5, 10, 20), Sidebar = Color3.fromRGB(3, 7, 14),
		Element = Color3.fromRGB(10, 20, 38), ElementHover = Color3.fromRGB(16, 31, 56),
		Border = Color3.fromRGB(30, 70, 130), Text = Color3.fromRGB(230, 242, 255), SubText = Color3.fromRGB(140, 170, 210) } },
	["Galaxy"] = { Rainbow = false, Accent = Color3.fromRGB(140, 110, 255), Colors = {
		Background = Color3.fromRGB(10, 8, 20), Sidebar = Color3.fromRGB(7, 5, 14),
		Element = Color3.fromRGB(20, 16, 40), ElementHover = Color3.fromRGB(31, 25, 60),
		Border = Color3.fromRGB(70, 55, 140), Text = Color3.fromRGB(240, 238, 255), SubText = Color3.fromRGB(170, 160, 220) } },
	["Candy Pop"] = { Rainbow = false, Accent = Color3.fromRGB(255, 110, 180), Colors = {
		Background = Color3.fromRGB(22, 12, 20), Sidebar = Color3.fromRGB(15, 8, 14),
		Element = Color3.fromRGB(38, 20, 34), ElementHover = Color3.fromRGB(55, 30, 49),
		Border = Color3.fromRGB(140, 70, 110), Text = Color3.fromRGB(255, 240, 250), SubText = Color3.fromRGB(220, 170, 200) } },
	["Obsidian Gold"] = { Rainbow = false, Accent = Color3.fromRGB(255, 190, 60), Colors = {
		Background = Color3.fromRGB(8, 8, 8), Sidebar = Color3.fromRGB(5, 5, 5),
		Element = Color3.fromRGB(18, 18, 18), ElementHover = Color3.fromRGB(30, 28, 22),
		Border = Color3.fromRGB(90, 75, 40), Text = Color3.fromRGB(255, 248, 230), SubText = Color3.fromRGB(190, 175, 140) } },
	["Arctic"] = { Rainbow = false, Accent = Color3.fromRGB(190, 230, 255), Colors = {
		Background = Color3.fromRGB(12, 16, 22), Sidebar = Color3.fromRGB(8, 11, 16),
		Element = Color3.fromRGB(22, 30, 40), ElementHover = Color3.fromRGB(33, 45, 60),
		Border = Color3.fromRGB(80, 110, 140), Text = Color3.fromRGB(245, 250, 255), SubText = Color3.fromRGB(170, 195, 220) } },
	["Inferno"] = { Rainbow = false, Accent = Color3.fromRGB(255, 60, 20), Colors = {
		Background = Color3.fromRGB(16, 6, 4), Sidebar = Color3.fromRGB(11, 4, 3),
		Element = Color3.fromRGB(30, 12, 8), ElementHover = Color3.fromRGB(46, 19, 12),
		Border = Color3.fromRGB(120, 40, 20), Text = Color3.fromRGB(255, 238, 230), SubText = Color3.fromRGB(210, 150, 130) } },
	["Matrix"] = { Rainbow = false, Accent = Color3.fromRGB(0, 255, 90), Colors = {
		Background = Color3.fromRGB(4, 10, 5), Sidebar = Color3.fromRGB(2, 7, 3),
		Element = Color3.fromRGB(8, 20, 10), ElementHover = Color3.fromRGB(12, 32, 16),
		Border = Color3.fromRGB(20, 110, 45), Text = Color3.fromRGB(220, 255, 225), SubText = Color3.fromRGB(120, 200, 140) } },
	["Twilight"] = { Rainbow = false, Accent = Color3.fromRGB(255, 140, 100), Colors = {
		Background = Color3.fromRGB(14, 10, 22), Sidebar = Color3.fromRGB(9, 7, 16),
		Element = Color3.fromRGB(26, 18, 40), ElementHover = Color3.fromRGB(39, 28, 58),
		Border = Color3.fromRGB(100, 70, 130), Text = Color3.fromRGB(250, 240, 255), SubText = Color3.fromRGB(190, 165, 215) } },
	["Coffee"] = { Rainbow = false, Accent = Color3.fromRGB(210, 160, 110), Colors = {
		Background = Color3.fromRGB(16, 12, 9), Sidebar = Color3.fromRGB(11, 8, 6),
		Element = Color3.fromRGB(30, 23, 17), ElementHover = Color3.fromRGB(44, 34, 25),
		Border = Color3.fromRGB(105, 80, 55), Text = Color3.fromRGB(250, 243, 235), SubText = Color3.fromRGB(195, 175, 150) } },
	["Bubblegum"] = { Rainbow = false, Accent = Color3.fromRGB(120, 220, 255), Colors = {
		Background = Color3.fromRGB(14, 14, 24), Sidebar = Color3.fromRGB(9, 9, 17),
		Element = Color3.fromRGB(24, 26, 44), ElementHover = Color3.fromRGB(36, 39, 64),
		Border = Color3.fromRGB(80, 110, 170), Text = Color3.fromRGB(240, 248, 255), SubText = Color3.fromRGB(165, 190, 225) } },
}

Library._confirmOpen = false
Library._buttonPressLock = false
Library._actionOpen = false

local H_ELEMENT = 38
local H_SLIDER = 46
local H_SECTION = 20
local H_TAB = 34
local TOPBAR_H = 58

--// ==========================================================
--// ICON SYSTEM (fallback + Rayfield source)
--// ==========================================================
Library.Lucide = {}
Library.LucideRect = {}
local fallbackIcons = {
	["home"]="rbxassetid://7733960981", ["settings"]="rbxassetid://7734053495", ["settings-2"]="rbxassetid://8997386997",
	["shield"]="rbxassetid://7734056608", ["shield-check"]="rbxassetid://7734056411", ["key"]="rbxassetid://7733965118",
	["gamepad-2"]="rbxassetid://7733799795", ["folder"]="rbxassetid://7733799185", ["file-text"]="rbxassetid://7733789088",
	["palette"]="rbxassetid://7734021595", ["wrench"]="rbxassetid://7743878358", ["hammer"]="rbxassetid://7733955511",
	["heart"]="rbxassetid://7733956134", ["star"]="rbxassetid://7734068321", ["check"]="rbxassetid://7733715400",
	["x"]="rbxassetid://7743878857", ["search"]="rbxassetid://7734052925", ["globe"]="rbxassetid://7733954760",
	["cpu"]="rbxassetid://7733765045", ["activity"]="rbxassetid://7733655755", ["gauge"]="rbxassetid://7733799969",
	["map-pin"]="rbxassetid://7733992789", ["eye"]="rbxassetid://7733774602", ["eye-off"]="rbxassetid://7733774495",
	["lock"]="rbxassetid://7733992528", ["unlock"]="rbxassetid://7743875263", ["send"]="rbxassetid://7734053039",
	["message-square"]="rbxassetid://7733993369", ["download"]="rbxassetid://7733770755", ["upload"]="rbxassetid://7743875428",
	["refresh-cw"]="rbxassetid://7734051052", ["play"]="rbxassetid://7743871480", ["pause"]="rbxassetid://7734021897",
	["music"]="rbxassetid://7734020554", ["image"]="rbxassetid://7733964126", ["camera"]="rbxassetid://7733708692",
	["mail"]="rbxassetid://7733992732", ["wifi"]="rbxassetid://7743878148", ["sun"]="rbxassetid://7734068495",
	["moon"]="rbxassetid://7743870134", ["cloud"]="rbxassetid://7733746980", ["flame"]="rbxassetid://7733798747",
	["crown"]="rbxassetid://7733765398", ["gem"]="rbxassetid://7733942651", ["banknote"]="rbxassetid://7733674153",
	["shopping-cart"]="rbxassetid://7734056813", ["gift"]="rbxassetid://7733946818", ["package"]="rbxassetid://7734021469",
	["box"]="rbxassetid://7733917120", ["trash-2"]="rbxassetid://7743873772", ["pencil"]="rbxassetid://7734022107",
	["clipboard"]="rbxassetid://7733734762", ["book-open"]="rbxassetid://7733687281", ["calendar"]="rbxassetid://7733919198",
	["timer"]="rbxassetid://7743873443", ["alarm-clock"]="rbxassetid://7733656100", ["watch"]="rbxassetid://7743877668",
	["megaphone"]="rbxassetid://7733993049", ["monitor"]="rbxassetid://7734002839", ["smartphone"]="rbxassetid://7734058979",
	["laptop"]="rbxassetid://7733965386", ["database"]="rbxassetid://7743866778", ["server"]="rbxassetid://7734053426",
	["link"]="rbxassetid://7733978098", ["external-link"]="rbxassetid://7743866903", ["qr-code"]="rbxassetid://7743871575",
	["scan"]="rbxassetid://8997386861", ["flag"]="rbxassetid://7733798691", ["compass"]="rbxassetid://7733924216",
	["map"]="rbxassetid://7733992829", ["navigation"]="rbxassetid://7734020989", ["crosshair"]="rbxassetid://7733765307",
	["target"]="rbxassetid://7743872758", ["bell"]="rbxassetid://7733911828", ["bell-ring"]="rbxassetid://7733675275",
	["info"]="rbxassetid://7733964719", ["terminal"]="rbxassetid://7743872929", ["check-circle"]="rbxassetid://7733919427",
	["x-circle"]="rbxassetid://7743878496", ["help-circle"]="rbxassetid://7733956210", ["user"]="rbxassetid://7743875962",
	["users"]="rbxassetid://7743876054", ["chevron-down"]="rbxassetid://7733717447", ["chevron-right"]="rbxassetid://7733717755",
	["chevron-left"]="rbxassetid://7733717651", ["chevron-up"]="rbxassetid://7733919605", ["log-out"]="rbxassetid://7733992677",
	["log-in"]="rbxassetid://7733992604", ["power"]="rbxassetid://7734042493", ["toggle-left"]="rbxassetid://7734091286",
	["toggle-right"]="rbxassetid://7743873539", ["type"]="rbxassetid://7743874740", ["menu"]="rbxassetid://7733993211",
	["layout-dashboard"]="rbxassetid://7733970318", ["grid"]="rbxassetid://7733955179", ["sidebar"]="rbxassetid://7734058260",
	["shovel"]="rbxassetid://7734056878", ["sliders"]="rbxassetid://7734058803", ["coin"]="rbxassetid://7743866529",
	["wallet"]="rbxassetid://7743877573", ["piggy-bank"]="rbxassetid://7734034513", ["ticket"]="rbxassetid://7734086558",
	["badge-check"]="rbxassetid://7743875503", ["badge"]="rbxassetid://7733692043", ["award"]="rbxassetid://7733673987",
	["battery"]="rbxassetid://7733674820", ["battery-charging"]="rbxassetid://7733674402", ["lightbulb"]="rbxassetid://7733975185",
	["locate"]="rbxassetid://7733992469", ["locate-fixed"]="rbxassetid://7733992424",
	["house"]="rbxassetid://7733960981", ["gear"]="rbxassetid://7734053495", ["dashboard"]="rbxassetid://7733970318",
	["sliders-horizontal"]="rbxassetid://7734058803", ["sparkles"]="rbxassetid://7734068321",
	["droplet"]="rbxassetid://7734021595", ["border-all"]="rbxassetid://7733955179",
	["border-inner"]="rbxassetid://7734058260", ["clock"]="rbxassetid://7743873443",
	["save"]="rbxassetid://7733770755", ["load"]="rbxassetid://7743875428",
	["theme"]="rbxassetid://7734021595", ["layers"]="rbxassetid://7733917120",
	["copy"]="rbxassetid://7733734762", ["list"]="rbxassetid://7733789088",
	["shuffle"]="rbxassetid://7734051052", ["rotate-ccw"]="rbxassetid://7734051052",
	["shield-alert"]="rbxassetid://7734056608", ["zap"]="rbxassetid://7733798747",
	["pin"]="rbxassetid://7734020989", ["pin-off"]="rbxassetid://7734020989",
	["alert-triangle"]="rbxassetid://7734056608", ["hourglass"]="rbxassetid://7743873443",
}
for name, asset in pairs(fallbackIcons) do Library.Lucide[name] = asset end

local IconCache = (type(Env) == "table" and Env.ZethHubIconCache) or { Loaded = false, Lucide = {}, Rect = {} }
if type(Env) == "table" then Env.ZethHubIconCache = IconCache end
for name, asset in pairs(IconCache.Lucide) do Library.Lucide[name] = asset end
for name, rect in pairs(IconCache.Rect) do Library.LucideRect[name] = rect end

local function fetchRayfieldIconSource()
	local url = "https://raw.githubusercontent.com/SiriusSoftwareLtd/Rayfield/refs/heads/main/icons.lua"
	local ok, body = pcall(function() return game:HttpGet(url) end)
	if ok and type(body) == "string" and #body > 0 then return body end
	local requestFunc = (syn and syn.request) or (fluxus and fluxus.request) or (http and http.request) or http_request or request
	if requestFunc then
		local okReq, res = pcall(function() return requestFunc({ Url = url, Method = "GET" }) end)
		if okReq and type(res) == "table" and type(res.Body) == "string" and #res.Body > 0 then return res.Body end
	end
	return nil
end

local function loadRayfieldIcons()
	if IconCache.Loaded then return end
	local source = fetchRayfieldIconSource()
	if not source then
		warn("[Ro-Netrium] Failed to fetch Rayfield icons.lua, using fallback icons.")
		return
	end
	local ok, Icons = pcall(function() return loadstring(source)() end)
	if not ok or type(Icons) ~= "table" then
		warn("[Ro-Netrium] Rayfield icons.lua failed to execute, using fallback icons.")
		return
	end
	local iconTable = Icons["48px"] or Icons
	for name, data in pairs(iconTable) do
		if type(name) == "string" and type(data) == "table" then
			local assetId, rectSize, rectOffset = data[1], data[2], data[3]
			if type(assetId) == "number" and type(rectSize) == "table" and type(rectOffset) == "table"
				and rectSize[1] and rectSize[2] and rectOffset[1] and rectOffset[2] then
				local asset = "rbxassetid://" .. assetId
				local rect = {
					ImageRectOffset = Vector2.new(rectOffset[1], rectOffset[2]),
					ImageRectSize = Vector2.new(rectSize[1], rectSize[2]),
				}
				IconCache.Lucide[name] = asset
				IconCache.Rect[name] = rect
				Library.Lucide[name] = asset
				Library.LucideRect[name] = rect
			end
		end
	end
	IconCache.Loaded = true
end
loadRayfieldIcons()

local function resolveIcon(icon)
	if icon == nil or icon == false or icon == 0 or icon == "" then return nil, nil, nil end
	if type(icon) == "number" then return "rbxassetid://" .. icon, nil, nil end
	if type(icon) == "string" then
		if icon:sub(1, 12) == "rbxassetid://" or icon:sub(1, 10) == "rbxasset://"
			or icon:sub(1, 11) == "rbxthumb://" or icon:sub(1, 7) == "http://" or icon:sub(1, 8) == "https://" then
			return icon, nil, nil
		end
		local key = string.match(string.lower(icon), "^%s*(.-)%s*$")
		local asset = Library.Lucide[key]
		local rect = Library.LucideRect[key]
		if not asset or asset == "" then
			asset = Library.Lucide["info"]
			rect = Library.LucideRect["info"]
		end
		return asset, rect and rect.ImageRectOffset, rect and rect.ImageRectSize
	end
	return nil, nil, nil
end

local function setIcon(instance, icon)
	if not instance then return end
	if not (instance:IsA("ImageLabel") or instance:IsA("ImageButton")) then return end
	local asset, offset, size = resolveIcon(icon)
	instance.Image = asset or ""
	if offset and size then
		instance.ImageRectOffset = offset
		instance.ImageRectSize = size
	else
		instance.ImageRectOffset = Vector2.new(0, 0)
		instance.ImageRectSize = Vector2.new(0, 0)
	end
end

local function makeIcon(parent, icon, size, pos, color)
	local asset, offset, rectSize = resolveIcon(icon)
	if not asset or asset == "" then return nil end
	local im = Instance.new("ImageLabel")
	im.Name = "Icon"
	im.Size = size or UDim2.new(0, 16, 0, 16)
	im.Position = pos or UDim2.new(0, 12, 0.5, -8)
	im.BackgroundTransparency = 1
	im.Image = asset
	im.ImageColor3 = color or Theme.Text
	if offset and rectSize then
		im.ImageRectOffset = offset
		im.ImageRectSize = rectSize
	end
	im.Parent = parent
	return im
end

--// ==========================================================
--// CORE HELPERS
--// ==========================================================
local function Tween(obj, dur, props, style, dir)
	local speed = math.max(0.05, tonumber(Library.AnimationSpeed) or 1)
	local info = TweenInfo.new((dur or .3) / speed, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local tw = TweenService:Create(obj, info, props)
	tw:Play()
	return tw
end

local function Corner(p, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 7)
	c.Parent = p
	return c
end

local function Stroke(p, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or Theme.Border
	s.Thickness = th or Theme.BorderThickness
	s.Transparency = Theme.BorderTransparency or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = p
	return s
end

local function Pad(p, t, l, b, r)
	local d = Instance.new("UIPadding")
	d.PaddingTop = UDim.new(0, t or 0)
	d.PaddingLeft = UDim.new(0, l or 0)
	d.PaddingBottom = UDim.new(0, b or 0)
	d.PaddingRight = UDim.new(0, r or 0)
	d.Parent = p
	return d
end

local function isPressInput(inp)
	return inp ~= nil and (
		inp.UserInputType == Enum.UserInputType.MouseButton1 or
		inp.UserInputType == Enum.UserInputType.Touch
	)
end

local function contrastOn(bg)
	local b = (bg.R + bg.G + bg.B) / 3
	return b > 0.6 and Color3.fromRGB(0, 0, 0) or Color3.fromRGB(255, 255, 255)
end

local function fitKeyText(fullText, maxWidth, textSize, font)
	fullText = tostring(fullText or "")
	local big = Vector2.new(999999, 999999)
	local b0 = TextService:GetTextSize(fullText, textSize, font, big)
	if b0.X <= maxWidth then return fullText end
	local lo, hi, best = 1, #fullText, ""
	while lo <= hi do
		local mid = math.floor((lo + hi) / 2)
		local cand = string.sub(fullText, 1, mid) .. "..."
		local bb = TextService:GetTextSize(cand, textSize, font, big)
		if bb.X <= maxWidth then best = cand; lo = mid + 1 else hi = mid - 1 end
	end
	if best == "" then best = "..." end
	return best
end

local function playCloseBlur(btn, overlay, scale, lines, pressColor, textColor)
	if not btn or not btn.Parent then return end
	if overlay and overlay.Parent then
		overlay.Visible = true
		overlay.Size = UDim2.new(0, 0, 0, 0)
		overlay.BackgroundColor3 = pressColor or Theme.ClosePressed
		overlay.BackgroundTransparency = 0.12
		Tween(overlay, 0.34, { Size = UDim2.new(0, 76, 0, 76), BackgroundTransparency = 1 }, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
		task.delay(0.35, function() if overlay and overlay.Parent then overlay.Visible = false end end)
	end
	if scale and scale.Parent then
		Tween(scale, 0.08, {Scale = 0.82}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
	end
	Tween(btn, 0.08, {BackgroundColor3 = pressColor or Theme.ClosePressed})
	if lines then
		for _, l in ipairs(lines) do
			if l and l.Parent then Tween(l, 0.08, {BackgroundColor3 = textColor or Theme.CloseText}) end
		end
	end
end

--// Connection manager (generation-aware, auto disconnect)
local function Connect(signal, callback, owner)
	local conn
	conn = signal:Connect(function(...)
		if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then
			pcall(function() if conn then conn:Disconnect() end end)
			return
		end
		if owner and owner._destroyed then
			pcall(function() if conn then conn:Disconnect() end end)
			return
		end
		callback(...)
	end)
	table.insert(Library._connections, conn)
	if owner and owner._connections then table.insert(owner._connections, conn) end
	return conn
end

--// [1] AUTO-SHRINK TEXT
local function bindAutoShrink(box, baseSize, minSize, owner)
	baseSize = tonumber(baseSize) or 12
	minSize = tonumber(minSize) or 8
	local big = Vector2.new(1000000, 1000000)
	local function apply()
		if not box or not box.Parent then return end
		local w = box.AbsoluteSize.X - 16
		if w <= 4 then return end
		local txt = box.Text or ""
		if txt == "" then
			box.TextSize = baseSize
			return
		end
		local size = baseSize
		local ok, bounds = pcall(function()
			return TextService:GetTextSize(txt, size, box.Font, big)
		end)
		if not ok then return end
		while bounds.X > w and size > minSize do
			size = size - 1
			local ok2, b2 = pcall(function()
				return TextService:GetTextSize(txt, size, box.Font, big)
			end)
			if not ok2 then break end
			bounds = b2
		end
		box.TextSize = size
	end
	Connect(box:GetPropertyChangedSignal("Text"), apply, owner)
	Connect(box:GetPropertyChangedSignal("AbsoluteSize"), apply, owner)
	task.defer(apply)
	return apply
end

function Library:GetFlag(flag) return Library.Flags[flag] end

--// ==========================================================
--// FPS / PING TRACKERS (used by NetBar + Home only) [6]
--// ==========================================================
local fpsFrames, fpsLast = 0, os.clock()
Connect(RunService.RenderStepped, function() fpsFrames += 1 end)
local currentFps, currentPing = 0, 0
task.spawn(function()
	while true do
		task.wait(1)
		if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
		local now = os.clock()
		currentFps = math.floor(fpsFrames / math.max(now - fpsLast, 0.0001))
		fpsFrames, fpsLast = 0, now
		pcall(function() currentPing = math.floor(LocalPlayer:GetNetworkPing() * 1000) end)
	end
end)

--// ==========================================================
--// GLOBAL HELPERS
--// ==========================================================
local function formatDuration(sec)
	sec = math.max(0, math.floor(tonumber(sec) or 0))
	local h = math.floor(sec / 3600)
	local m = math.floor((sec % 3600) / 60)
	local s = sec % 60
	return string.format("%dh %02dm %02ds", h, m, s)
end

local function copyToClipboard(text)
	text = tostring(text or "")
	local fn =
		(typeof(setclipboard) == "function" and setclipboard)
		or (typeof(toclipboard) == "function" and toclipboard)
		or (typeof(setrbxclipboard) == "function" and setrbxclipboard)
		or (typeof(writeclipboard) == "function" and writeclipboard)
		or (syn and typeof(syn.write_clipboard) == "function" and syn.write_clipboard)
		or (typeof(Clipboard) == "table" and typeof(Clipboard.set) == "function" and Clipboard.set)
		or nil
	if not fn then return false end
	local ok = pcall(fn, text)
	return ok
end

local function readClipboard()
	local fn =
		(typeof(getclipboard) == "function" and getclipboard)
		or (typeof(readclipboard) == "function" and readclipboard)
		or (syn and typeof(syn.read_clipboard) == "function" and syn.read_clipboard)
		or (typeof(Clipboard) == "table" and typeof(Clipboard.get) == "function" and Clipboard.get)
		or nil
	if not fn then return nil end
	local ok, res = pcall(fn)
	if ok and type(res) == "string" and #res > 0 then return res end
	return nil
end

local function rejoinServer()
	local ok, err = pcall(function()
		TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
	end)
	if ok then return true end
	local ok2, err2 = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
	if ok2 then return true end
	return false, err2 or err
end

local function joinScriptText()
	return string.format(
		'game:GetService("TeleportService"):TeleportToPlaceInstance(%d, "%s", game:GetService("Players").LocalPlayer)',
		game.PlaceId, tostring(game.JobId)
	)
end

local function executeRemoteScript(url, name)
	name = tostring(name or url)
	task.spawn(function()
		local ok, source = pcall(function() return game:HttpGet(url) end)
		if not ok or type(source) ~= "string" or source == "" then
			Library:Notify("Fetch failed: " .. name, 5, "Error", "x-circle")
			return
		end
		local chunk, loadErr = loadstring(source)
		if not chunk then
			Library:Notify("Load error: " .. name .. "\n" .. tostring(loadErr), 5, "Error", "x-circle")
			return
		end
		local ran, runErr = pcall(chunk)
		if not ran then
			Library:Notify("Runtime error: " .. name .. "\n" .. tostring(runErr), 5, "Error", "x-circle")
		else
			Library:Notify("Executed: " .. name, 4, "Success", "check-circle")
		end
	end)
end

--// ==========================================================
--// MOVEMENT MODULE
--// ==========================================================
Library.Movement = {
	InfJump = false,
	WalkSpeedActive = false, WalkSpeedValue = 16,
	JumpPowerActive = false, JumpPowerValue = 50,
}
local Movement = Library.Movement

local function getHumanoid()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
end

local function applyMovement()
	local hum = getHumanoid()
	if not hum then return end
	pcall(function()
		if Movement.WalkSpeedActive then hum.WalkSpeed = Movement.WalkSpeedValue end
		if Movement.JumpPowerActive then
			hum.UseJumpPower = true
			hum.JumpPower = Movement.JumpPowerValue
		end
	end)
end

function Movement:SetInfJump(on) self.InfJump = on and true or false end
function Movement:SetWalkSpeedActive(on)
	self.WalkSpeedActive = on and true or false
	if on then applyMovement()
	else local hum = getHumanoid() if hum then pcall(function() hum.WalkSpeed = 16 end) end end
end
function Movement:SetWalkSpeed(v)
	self.WalkSpeedValue = tonumber(v) or 16
	if self.WalkSpeedActive then applyMovement() end
end
function Movement:SetJumpPowerActive(on)
	self.JumpPowerActive = on and true or false
	if on then applyMovement()
	else local hum = getHumanoid() if hum then pcall(function() hum.JumpPower = 50 end) end end
end
function Movement:SetJumpPower(v)
	self.JumpPowerValue = tonumber(v) or 50
	if self.JumpPowerActive then applyMovement() end
end

Connect(UserInputService.JumpRequest, function()
	if Movement.InfJump then
		local hum = getHumanoid()
		if hum then pcall(function() hum:ChangeState(Enum.HumanoidStateType.Jumping) end) end
	end
end)
Connect(LocalPlayer.CharacterAdded, function()
	task.wait(0.5)
	applyMovement()
end)
task.spawn(function()
	while true do
		task.wait(0.5)
		if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
		if Movement.WalkSpeedActive or Movement.JumpPowerActive then applyMovement() end
	end
end)

local function serverHop()
	task.spawn(function()
		Library:Notify("Searching for another server...", 3, "Server Hop", "shuffle")
		local ok, body = pcall(function()
			return game:HttpGet("https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100")
		end)
		if ok and type(body) == "string" then
			local okJ, data = pcall(function() return HttpService:JSONDecode(body) end)
			if okJ and type(data) == "table" and type(data.data) == "table" then
				local candidates = {}
				for _, s in ipairs(data.data) do
					if type(s) == "table" and type(s.id) == "string" and s.id ~= game.JobId
						and (tonumber(s.playing) or 0) < (tonumber(s.maxPlayers) or math.huge) then
						candidates[#candidates + 1] = s.id
					end
				end
				if #candidates > 0 then
					local target = candidates[math.random(1, #candidates)]
					local okT = pcall(function()
						TeleportService:TeleportToPlaceInstance(game.PlaceId, target, LocalPlayer)
					end)
					if okT then return end
				end
			end
		end
		local okF = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		if not okF then Library:Notify("Server hop failed.", 4, "Server Hop", "x-circle") end
	end)
end

local function resetPlayer()
	local hum = getHumanoid()
	if hum then
		local ok = pcall(function() hum.Health = 0 end)
		if ok then
			Library:Notify("Character reset.", 3, "Player", "rotate-ccw")
			return
		end
	end
	local char = LocalPlayer.Character
	if char then
		local ok = pcall(function() char:BreakJoints() end)
		if ok then
			Library:Notify("Character reset.", 3, "Player", "rotate-ccw")
			return
		end
	end
	Library:Notify("No character to reset.", 3, "Player", "x-circle")
end

--// ==========================================================
--// [10] FALLBACK NOTIFICATION (independent of Library state)
--// Works even when the main UI failed to build. Shows the
--// error message + line number so problems can be located.
--// ==========================================================
local function fallbackNotify(title, message, duration)
	duration = tonumber(duration) or 10
	local ok = pcall(function()
		local g = Instance.new("ScreenGui")
		g.Name = "ZethFallbackNotify"
		g.ResetOnSpawn = false
		g.DisplayOrder = 10000
		g.IgnoreGuiInset = true
		g.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		pcall(function() g.Parent = game:GetService("CoreGui") end)
		if not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end

		local f = Instance.new("Frame")
		f.Name = "Fallback"
		f.AnchorPoint = Vector2.new(1, 0)
		f.Position = UDim2.new(1, -16, 0, 16)
		f.Size = UDim2.new(0, 340, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.BackgroundColor3 = Color3.fromRGB(18, 10, 12)
		f.BorderSizePixel = 0
		f.Parent = g
		Corner(f, 10)
		Stroke(f, Color3.fromRGB(255, 70, 70), 1.6)
		Pad(f, 12, 12, 12, 12)
		local lay = Instance.new("UIListLayout")
		lay.Padding = UDim.new(0, 6)
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Parent = f

		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, 0, 0, 0)
		t.AutomaticSize = Enum.AutomaticSize.Y
		t.BackgroundTransparency = 1
		t.Text = tostring(title or "Error")
		t.TextColor3 = Color3.fromRGB(255, 90, 90)
		t.TextSize = 14
		t.Font = Enum.Font.GothamBold
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextWrapped = true
		t.LayoutOrder = 1
		t.Parent = f

		local m = Instance.new("TextLabel")
		m.Size = UDim2.new(1, 0, 0, 0)
		m.AutomaticSize = Enum.AutomaticSize.Y
		m.BackgroundTransparency = 1
		m.Text = tostring(message or "Unknown error")
		m.TextColor3 = Color3.fromRGB(225, 225, 225)
		m.TextSize = 12
		m.Font = Enum.Font.Gotham
		m.TextXAlignment = Enum.TextXAlignment.Left
		m.TextYAlignment = Enum.TextYAlignment.Top
		m.TextWrapped = true
		m.LayoutOrder = 2
		m.Parent = f

		task.delay(duration, function()
			if g and g.Parent then g:Destroy() end
		end)
	end)
	if not ok then
		warn("[Ro-Netrium] " .. tostring(title) .. ": " .. tostring(message))
	end
end
Library._fallbackNotify = fallbackNotify

--// [10] Safe window creator: catches build errors, extracts the
--// line number and reports it through the fallback notification.
--// RECOMMENDED: Library:SafeCreateWindow({ Title = "..." })
function Library:SafeCreateWindow(config)
	local ok, result = xpcall(function()
		return Library:CreateWindow(config)
	end, function(err)
		if debug and typeof(debug.traceback) == "function" then
			return debug.traceback(tostring(err), 2)
		end
		return tostring(err)
	end)
	if ok then return result end
	local trace = tostring(result)
	local line = trace:match(":(%d+):")
	fallbackNotify(
		"UI Failed to Load",
		("Error at line %s:\n%s"):format(line or "?", trace),
		12
	)
	return nil
end



--// ==========================================================
--// THEME MANAGER
--// ==========================================================
local ThemeManager = {
	Mode = Library.Rainbow and "RGB Rainbow" or "Solid",
	PresetName = Library.Rainbow and "RGB Rainbow" or "Solid",
	Time = 0,
	Dirty = true,
	Gradients = {},
	Strokes = {},
}

local function rainbowSeq()
	return ColorSequence.new{
		ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
		ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 150, 0)),
		ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 120)),
		ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 200, 255)),
		ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 80, 255)),
		ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 200)),
		ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
	}
end

local function accentSeq(c)
	c = (typeof(c) == "Color3" and c) or Color3.new(1, 1, 1)
	return ColorSequence.new{
		ColorSequenceKeypoint.new(0, c:Lerp(Color3.new(0, 0, 0), .45)),
		ColorSequenceKeypoint.new(.5, c:Lerp(Color3.new(1, 1, 1), .2)),
		ColorSequenceKeypoint.new(1, c:Lerp(Color3.new(0, 0, 0), .45)),
	}
end

local function currentRainbowColor(offset)
	offset = tonumber(offset) or 0
	local speed = tonumber(Theme.RainbowSpeed) or 0.12
	local hue = ((ThemeManager.Time * speed) + offset) % 1
	return Color3.fromHSV(hue, 1, 1)
end

function ThemeManager:GetColor(offset)
	if ThemeManager.Mode == "RGB Rainbow" then return currentRainbowColor(offset) end
	return Library.Accent
end

local function refreshRGBColors()
	for i = #ThemeManager.Gradients, 1, -1 do
		local g = ThemeManager.Gradients[i]
		if g and g.Parent then
			g.Color = ThemeManager.Mode == "RGB Rainbow" and rainbowSeq() or accentSeq(Library.Accent)
		else
			table.remove(ThemeManager.Gradients, i)
		end
	end
end

function ThemeManager:NotifyWindows()
	for _, w in ipairs(Library._windows) do
		if w and not w._destroyed then
			w.accent = Library.Accent
			if type(w.listeners) == "table" then
				for _, fn in ipairs(w.listeners) do pcall(fn, w.accent) end
			end
		end
	end
end

function ThemeManager:RefreshWindows()
	for _, w in ipairs(Library._windows) do
		if w and not w._destroyed and type(w.ApplyTheme) == "function" then
			pcall(function() w:ApplyTheme() end)
		end
	end
end

function ThemeManager:Update()
	if ThemeManager.Mode == "RGB Rainbow" then
		Library.Accent = currentRainbowColor(0)
		refreshRGBColors()
		ThemeManager:NotifyWindows()
		ThemeManager.Dirty = false
	elseif ThemeManager.Dirty then
		refreshRGBColors()
		ThemeManager:NotifyWindows()
		ThemeManager.Dirty = false
	end
end

function ThemeManager:SetMode(mode)
	ThemeManager.Mode = mode
	Library.Rainbow = (mode == "RGB Rainbow")
	if not Library.Rainbow and typeof(Library.Accent) ~= "Color3" then
		Library.Accent = Color3.new(1, 1, 1)
	end
	ThemeManager.Dirty = true
	ThemeManager:Update()
end

local function registerRGB(parent)
	if not parent then return nil end
	if parent:IsA("UIStroke") then
		local data = { obj = parent, offset = math.random() }
		table.insert(ThemeManager.Strokes, data)
		if ThemeManager.Mode == "RGB Rainbow" then
			parent.Color = currentRainbowColor(data.offset)
		else
			parent.Color = Library.Accent
		end
		return parent
	end
	local g = Instance.new("UIGradient")
	g.Color = ThemeManager.Mode == "RGB Rainbow" and rainbowSeq() or accentSeq(Library.Accent)
	g.Rotation = 35
	g.Parent = parent
	table.insert(ThemeManager.Gradients, g)
	return g
end

--// Single throttled render loop for all theme animation
do
	local strokeAcc, gradientAcc, accentAcc = 0, 0, 0
	Connect(RunService.RenderStepped, function(dt)
		dt = tonumber(dt) or 0.016
		ThemeManager.Time += dt

		strokeAcc += dt
		if strokeAcc >= 0.03 then
			strokeAcc = 0
			for i = #ThemeManager.Strokes, 1, -1 do
				local data = ThemeManager.Strokes[i]
				if data.obj and data.obj.Parent then
					if ThemeManager.Mode == "RGB Rainbow" then
						data.obj.Color = currentRainbowColor(data.offset + ThemeManager.Time * 0.08)
					else
						data.obj.Color = Library.Accent
					end
				else
					table.remove(ThemeManager.Strokes, i)
				end
			end
		end

		gradientAcc += dt
		if gradientAcc >= 0.04 then
			gradientAcc = 0
			local off = (ThemeManager.Time * 0.18) % 1
			local rot = 35 + math.sin(ThemeManager.Time * 0.7) * 12
			for i = #ThemeManager.Gradients, 1, -1 do
				local g = ThemeManager.Gradients[i]
				if g and g.Parent then
					g.Offset = Vector2.new(off, 0)
					g.Rotation = rot
				else
					table.remove(ThemeManager.Gradients, i)
				end
			end
		end

		accentAcc += dt
		if accentAcc >= 0.10 then
			accentAcc = 0
			ThemeManager:Update()
		end
	end)
end

function Library:SetRainbow(on)
	ThemeManager:SetMode(on and "RGB Rainbow" or "Solid")
end

function Library:SetAccent(c)
	if typeof(c) ~= "Color3" then return end
	Library.Accent = c
	ThemeManager.Dirty = true
	if ThemeManager.Mode ~= "RGB Rainbow" then ThemeManager:Update() end
end

function Library:SetTheme(name)
	local preset = Theme.Presets[name]
	if not preset then return false end
	ThemeManager.PresetName = name
	if type(preset.Colors) == "table" then
		for k, v in pairs(preset.Colors) do Theme[k] = v end
	end
	if preset.Accent then Library.Accent = preset.Accent end
	if preset.Rainbow ~= nil then
		ThemeManager:SetMode(preset.Rainbow and "RGB Rainbow" or "Solid")
	else
		ThemeManager.Dirty = true
		ThemeManager:Update()
	end
	ThemeManager:RefreshWindows()
	return true
end

--// ==========================================================
--// LOCK MODE
--// ==========================================================
local lockNotifyAt = 0

local function registerLock(frame)
	if not frame then return end
	local ov = Instance.new("Frame")
	ov.Name = "LockOverlay"
	ov.Size = UDim2.new(1, 0, 1, 0)
	ov.BackgroundColor3 = Theme.Background
	ov.BackgroundTransparency = 0.55
	ov.BorderSizePixel = 0
	ov.Visible = Library.Locked and true or false
	ov.Active = true
	ov.ZIndex = (frame.ZIndex or 1) + 6
	ov.Parent = frame
	Corner(ov, 8)
	local ic = makeIcon(ov, "lock", UDim2.new(0, 14, 0, 14), UDim2.new(0.5, -7, 0.5, -7), Theme.SubText)
	if ic then ic.ZIndex = ov.ZIndex + 1 end
	Connect(ov.InputBegan, function(inp)
		if not Library.Locked then return end
		if isPressInput(inp) then
			local now = os.clock()
			if now - lockNotifyAt > 1.2 then
				lockNotifyAt = now
				Library:Notify("Controls are LOCKED. Disable Lock Mode first.", 3, "Locked", "lock")
			end
		end
	end)
	table.insert(Library._lockables, ov)
	return ov
end

function Library:SetLocked(v)
	Library.Locked = v and true or false
	for i = #Library._lockables, 1, -1 do
		local ov = Library._lockables[i]
		if ov and ov.Parent then
			ov.Visible = Library.Locked
		else
			table.remove(Library._lockables, i)
		end
	end
	--// [LOCK FIX] one window-wide overlay + UNLOCK pill per window
	for _, w in ipairs(Library._windows) do
		if w and not w._destroyed then
			if w._winLockOverlay and w._winLockOverlay.Parent then
				w._winLockOverlay.Visible = Library.Locked
			end
			if w._winUnlockPill and w._winUnlockPill.Parent then
				w._winUnlockPill.Visible = Library.Locked
			end
		end
	end
	if Library.Flags then Library.Flags["RoNet_Locked"] = Library.Locked end
end

--// ==========================================================
--// STAGGERED REVEAL (also used by the sequential tab intro [9])
--// ==========================================================
local function revealChildren(container, stagger)
	if not container then return end
	stagger = stagger or 0.02
	local idx = 0
	for _, child in ipairs(container:GetChildren()) do
		if child:IsA("GuiObject") and child.Name ~= "LockOverlay" then
			idx += 1
			local scale = child:FindFirstChildOfClass("UIScale")
			if not scale then
				scale = Instance.new("UIScale")
				scale.Parent = child
			end
			scale.Scale = 0.98
			local fadeProp = nil
			if child:IsA("CanvasGroup") then
				fadeProp = "GroupTransparency"
			elseif child:IsA("TextLabel") or child:IsA("TextButton") then
				fadeProp = "TextTransparency"
			elseif child:IsA("ImageLabel") or child:IsA("ImageButton") then
				fadeProp = "ImageTransparency"
			end
			if fadeProp then pcall(function() child[fadeProp] = 1 end) end
			local delayTime = math.min(idx * stagger, 0.6)
			task.delay(delayTime, function()
				if Library._destroyed or not child.Parent then return end
				Tween(scale, 0.25, {Scale = 1}, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				if fadeProp then
					pcall(function() Tween(child, 0.25, {[fadeProp] = 0}) end)
				end
			end)
		end
	end
end

--// ==========================================================
--// PARTICLE BACKGROUND (dots + crystals, one render loop)
--// ==========================================================
local function createParticleBackground(parent, count, owner)
	local layer = Instance.new("Frame")
	layer.Name = "ParticleBackground"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.BackgroundTransparency = 1
	layer.BorderSizePixel = 0
	layer.ClipsDescendants = true
	layer.ZIndex = 40
	layer.Parent = parent

	local dotLayer = Instance.new("Frame")
	dotLayer.Name = "DotParticles"
	dotLayer.Size = UDim2.new(1, 0, 1, 0)
	dotLayer.BackgroundTransparency = 1
	dotLayer.BorderSizePixel = 0
	dotLayer.ZIndex = 40
	dotLayer.Visible = Library.Effects.Particles and true or false
	dotLayer.Parent = layer

	count = math.clamp(tonumber(count) or Theme.ParticleCount or 28, 0, 80)
	local particles = {}
	for _ = 1, count do
		local size = math.random(2, 6)
		local nx, ny = math.random(), math.random()
		local p = Instance.new("Frame")
		p.Name = "Dot"
		p.AnchorPoint = Vector2.new(0.5, 0.5)
		p.Size = UDim2.new(0, size, 0, size)
		p.Position = UDim2.new(nx, 0, ny, 0)
		p.BackgroundColor3 = Library.Accent
		p.BackgroundTransparency = math.random(55, 88) / 100
		p.BorderSizePixel = 0
		p.ZIndex = 40
		p.Active = false
		p.Parent = dotLayer
		Corner(p, 99)
		table.insert(particles, {
			f = p, nx = nx, ny = ny,
			vx = (math.random() - 0.5) * 18,
			vy = (math.random() - 0.5) * 18,
			baseT = p.BackgroundTransparency,
			phase = math.random() * math.pi * 2,
			speed = 0.8 + math.random() * 1.2,
			hueOffset = math.random(),
		})
	end

	local crystalLayer = Instance.new("Frame")
	crystalLayer.Name = "CrystalParticles"
	crystalLayer.Size = UDim2.new(1, 0, 1, 0)
	crystalLayer.BackgroundTransparency = 1
	crystalLayer.BorderSizePixel = 0
	crystalLayer.ZIndex = 40
	crystalLayer.Visible = Library.Effects.Crystals and true or false
	crystalLayer.Parent = layer

	local crystalCount = math.clamp(tonumber(Theme.CrystalCount) or 12, 0, 40)
	local crystals = {}
	for _ = 1, crystalCount do
		local size = math.random(6, 12)
		local nx, ny = math.random(), math.random()
		local c = Instance.new("Frame")
		c.Name = "Crystal"
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.Size = UDim2.new(0, size, 0, size)
		c.Position = UDim2.new(nx, 0, ny, 0)
		c.BackgroundColor3 = Color3.new(1, 1, 1)
		c.BackgroundTransparency = math.random(30, 55) / 100
		c.BorderSizePixel = 0
		c.Rotation = 45
		c.ZIndex = 40
		c.Active = false
		c.Parent = crystalLayer
		Corner(c, 2)
		registerRGB(c)
		local st = Instance.new("UIStroke")
		st.Color = Color3.new(1, 1, 1)
		st.Thickness = 1
		st.Transparency = 0.65
		st.Parent = c
		local facet = Instance.new("Frame")
		facet.Name = "Facet"
		facet.Size = UDim2.new(0, 1, 0.7, 0)
		facet.Position = UDim2.new(0.35, 0, 0.15, 0)
		facet.BackgroundColor3 = Color3.new(1, 1, 1)
		facet.BackgroundTransparency = 0.5
		facet.BorderSizePixel = 0
		facet.ZIndex = 40
		facet.Parent = c
		table.insert(crystals, {
			f = c, nx = nx, ny = ny,
			vx = (math.random() - 0.5) * 10,
			vy = (math.random() - 0.5) * 10 - 4,
			rot = 45, spin = (math.random() - 0.5) * 24,
			baseT = c.BackgroundTransparency,
			phase = math.random() * math.pi * 2,
			speed = 0.6 + math.random() * 0.8,
		})
	end

	local wasHidden = false
	local lastColorUpdate = 0
	local function reseed()
		for _, d in ipairs(particles) do d.nx, d.ny = math.random(), math.random() end
		for _, d in ipairs(crystals) do d.nx, d.ny = math.random(), math.random() end
	end

	Connect(RunService.RenderStepped, function(dt)
		if not layer or not layer.Parent then return end
		dt = math.min(tonumber(dt) or 0.016, 0.05)
		local size = layer.AbsoluteSize
		if size.X <= 2 or size.Y <= 2 then
			wasHidden = true
			return
		end
		if wasHidden then
			wasHidden = false
			reseed()
		end
		local t = os.clock()
		local updateColor = false
		if t - lastColorUpdate > 0.10 then
			updateColor = true
			lastColorUpdate = t
		end
		if dotLayer.Visible then
			for _, d in ipairs(particles) do
				if d.f and d.f.Parent then
					d.nx += (d.vx * dt) / size.X
					d.ny += (d.vy * dt) / size.Y
					if d.nx < -0.04 then d.nx = 1.04 elseif d.nx > 1.04 then d.nx = -0.04 end
					if d.ny < -0.04 then d.ny = 1.04 elseif d.ny > 1.04 then d.ny = -0.04 end
					d.f.Position = UDim2.new(d.nx, 0, d.ny, 0)
					local pulse = 0.5 + 0.5 * math.sin(t * d.speed + d.phase)
					d.f.BackgroundTransparency = math.clamp(d.baseT - pulse * 0.18, 0.05, 0.95)
					if updateColor then
						if ThemeManager.Mode == "RGB Rainbow" then
							d.f.BackgroundColor3 = currentRainbowColor(d.hueOffset)
						else
							d.f.BackgroundColor3 = Library.Accent
						end
					end
				end
			end
		end
		if crystalLayer.Visible then
			for _, d in ipairs(crystals) do
				if d.f and d.f.Parent then
					d.nx += (d.vx * dt) / size.X
					d.ny += (d.vy * dt) / size.Y
					d.rot += d.spin * dt
					if d.nx < -0.05 then d.nx = 1.05 elseif d.nx > 1.05 then d.nx = -0.05 end
					if d.ny < -0.05 then d.ny = 1.05 elseif d.ny > 1.05 then d.ny = -0.05 end
					d.f.Position = UDim2.new(d.nx, 0, d.ny, 0)
					d.f.Rotation = d.rot
					local pulse = 0.5 + 0.5 * math.sin(t * d.speed + d.phase)
					d.f.BackgroundTransparency = math.clamp(d.baseT - pulse * 0.15, 0.1, 0.8)
				end
			end
		end
	end, owner)

	return layer, dotLayer, crystalLayer
end

--// ==========================================================
--// GRID OVERLAY + SCANLINE
--// ==========================================================
local function createGridOverlay(parent, owner)
	local layer = Instance.new("Frame")
	layer.Name = "GridOverlay"
	layer.Size = UDim2.new(1, 0, 1, 0)
	layer.BackgroundTransparency = 1
	layer.BorderSizePixel = 0
	layer.ClipsDescendants = true
	layer.ZIndex = 40
	layer.Visible = Library.Effects.GridOverlay and true or false
	layer.Parent = parent

	local spacing = math.max(14, tonumber(Theme.GridSpacing) or 26)
	local gth = math.max(1, tonumber(Theme.GridThickness) or 2)
	local gtr = tonumber(Theme.GridTransparency) or 0.82
	local vLines, hLines = {}, {}

	local function build()
		local sz = parent.AbsoluteSize
		-- [5] reference size matches the new 660x460 window
		local refX = (sz.X > 2) and sz.X or 660
		local refY = (sz.Y > 2) and sz.Y or 460
		local nv = math.floor(refX / spacing) + 1
		local nh = math.floor(refY / spacing) + 1
		for i = 1, nv do
			local l = vLines[i]
			if not l then
				l = Instance.new("Frame")
				l.BorderSizePixel = 0
				l.ZIndex = 40
				l.BackgroundColor3 = Library.Accent
				l.BackgroundTransparency = gtr
				l.Parent = layer
				vLines[i] = l
			end
			l.Size = UDim2.new(0, gth, 1, 0)
			l.Position = UDim2.new(i / nv, 0, 0, 0)
			l.Visible = true
		end
		for i = nv + 1, #vLines do vLines[i].Visible = false end
		for i = 1, nh do
			local l = hLines[i]
			if not l then
				l = Instance.new("Frame")
				l.BorderSizePixel = 0
				l.ZIndex = 40
				l.BackgroundColor3 = Library.Accent
				l.BackgroundTransparency = gtr
				l.Parent = layer
				hLines[i] = l
			end
			l.Size = UDim2.new(1, 0, 0, gth)
			l.Position = UDim2.new(0, 0, i / nh, 0)
			l.Visible = true
		end
		for i = nh + 1, #hLines do hLines[i].Visible = false end
	end
	task.defer(build)

	local scan = Instance.new("Frame")
	scan.Name = "Scanline"
	scan.Size = UDim2.new(1, 0, 0, math.max(2, tonumber(Theme.ScanThickness) or 3))
	scan.Position = UDim2.new(0, 0, 0, -4)
	scan.BackgroundColor3 = Color3.new(1, 1, 1)
	scan.BackgroundTransparency = tonumber(Theme.ScanTransparency) or 0.55
	scan.BorderSizePixel = 0
	scan.ZIndex = 40
	scan.Parent = layer
	registerRGB(scan)

	task.spawn(function()
		while layer.Parent do
			if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
			if layer.Visible then
				scan.Position = UDim2.new(0, 0, 0, -4)
				Tween(scan, 5.5, {Position = UDim2.new(0, 0, 1, 4)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(6.5)
			else
				task.wait(1)
			end
		end
	end)

	do
		local acc = 0
		Connect(RunService.RenderStepped, function(dt)
			if not layer.Parent or not layer.Visible then return end
			acc += tonumber(dt) or 0.016
			if acc < 0.15 then return end
			acc = 0
			for i, l in ipairs(vLines) do
				if l.Visible then l.BackgroundColor3 = ThemeManager:GetColor(i * 0.01) end
			end
			for i, l in ipairs(hLines) do
				if l.Visible then l.BackgroundColor3 = ThemeManager:GetColor(0.5 + i * 0.01) end
			end
		end, owner)
	end

	return layer
end

--// ==========================================================
--// SEARCH BACKEND
--// [8] SearchGrouped() returns matches grouped by element type
--//     so the popup can render section headers.
--// ==========================================================
Library.SearchTypeOrder = {
	"toggle", "button", "slider", "dropdown", "multidropdown",
	"keybind", "colorpicker", "textbox", "input", "paragraph", "label",
}
Library.SearchTypeTitles = {
	toggle = "Toggles", button = "Buttons", slider = "Sliders",
	dropdown = "Dropdowns", multidropdown = "Multi Dropdowns",
	keybind = "Keybinds", colorpicker = "Color Pickers",
	textbox = "Textboxes", input = "Inputs",
	paragraph = "Paragraphs", label = "Labels",
}

function Library:_RegisterSearch(data)
	if Library._destroyed then return end
	data.Index = #Library._searchIndex + 1
	data._removed = false
	table.insert(Library._searchIndex, data)
end

function Library:Search(query)
	query = string.lower(tostring(query or ""))
	local out = {}
	if query == "" then return out end
	for _, item in ipairs(Library._searchIndex) do
		if not item._removed then
			if item.Window and item.Window._destroyed then
			elseif item.Frame and not item.Frame.Parent then
			else
				local keywords = ""
				if type(item.Keywords) == "table" then
					for _, v in ipairs(item.Keywords) do keywords = keywords .. " " .. tostring(v) end
				end
				local hay = string.lower(table.concat({
					tostring(item.Name or ""), tostring(item.Type or ""),
					tostring(item.TabName or ""), tostring(item.Flag or ""), keywords,
				}, " "))
				if string.find(hay, query, 1, true) then table.insert(out, item) end
			end
		end
	end
	table.sort(out, function(a, b)
		return string.len(tostring(a.Name or "")) < string.len(tostring(b.Name or ""))
	end)
	return out
end

--// [8] Grouped results: { {Type, Title, Items}, ... } in display order
function Library:SearchGrouped(query)
	local matches = Library:Search(query)
	local buckets = {}
	for _, item in ipairs(matches) do
		local t = string.lower(tostring(item.Type or "other"))
		buckets[t] = buckets[t] or {}
		table.insert(buckets[t], item)
	end
	local groups = {}
	for _, t in ipairs(Library.SearchTypeOrder) do
		if buckets[t] and #buckets[t] > 0 then
			table.insert(groups, {
				Type = t,
				Title = Library.SearchTypeTitles[t] or t,
				Items = buckets[t],
			})
			buckets[t] = nil
		end
	end
	for t, items in pairs(buckets) do
		table.insert(groups, {
			Type = t,
			Title = Library.SearchTypeTitles[t] or (t:gsub("^%l", string.upper)),
			Items = items,
		})
	end
	return groups, #matches
end

local function registerElement(windowRef, tabRef, tabName, frameRef, cfgRef, elementType, objRef)
	cfgRef = cfgRef or {}
	local displayName = cfgRef.Name or cfgRef.Title or elementType
	local flag = cfgRef.Flag
	if flag and flag ~= "" then
		Library._elements[flag] = {
			Type = elementType, Object = objRef, Name = displayName,
			Tab = tabRef, TabName = tabName, Frame = frameRef,
			Window = windowRef, Config = cfgRef,
		}
	end
	Library:_RegisterSearch({
		Name = displayName, Type = elementType, Tab = tabRef, TabName = tabName,
		Frame = frameRef, Flag = flag, Keywords = cfgRef.Keywords, Window = windowRef,
	})
	return objRef
end

--// SAVE / LOAD / EXPORT / IMPORT — V2 [2] + V2.1 PER-GAME CONFIG STORAGE
--// Configs are stored PER GAME: Ro-Netrium/Saves/<PlaceId>/<name>.json
--// Auto Load only ever restores a config that was saved in the game you are
--// currently playing, so configs can never leak between games.
local SAVE_FOLDER = "Ro-Netrium/Saves"
local REGISTRY_PATH = "Ro-Netrium/registry.json"
local LEGACY_SAVE_FOLDERS = { "ZethHub/Saves", "Zeutron/Saves", "ZethHub", "Zeutron" }

local function sanitizeFileName(name)
	name = tostring(name or "autosave")
	name = name:gsub("[^%w_%-%.]", "_")
	name = name:gsub("^_+", ""):gsub("_+$", "")
	if name == "" then name = "autosave" end
	if #name > 64 then name = name:sub(1, 64) end
	return name
end

--// [PER-GAME] stable key of the game being played right now
local CURRENT_PLACE_ID = 0
pcall(function() CURRENT_PLACE_ID = tonumber(game.PlaceId) or 0 end)

local function gameKey()
	return sanitizeFileName(tostring(CURRENT_PLACE_ID))
end

local function gameLabel()
	if CURRENT_PLACE_ID > 0 then return "Game " .. tostring(CURRENT_PLACE_ID) end
	return "Studio"
end

local function saveFolderPath()
	return SAVE_FOLDER .. "/" .. gameKey()
end

local function saveFilePath(name)
	return saveFolderPath() .. "/" .. sanitizeFileName(name) .. ".json"
end

local function ensureFolder()
	if typeof(makefolder) ~= "function" then return end
	pcall(makefolder, "Ro-Netrium")
	pcall(makefolder, SAVE_FOLDER)
	pcall(makefolder, saveFolderPath())
end

--// [PER-GAME] loose .json files directly inside Ro-Netrium/Saves
--// (the old flat format from before per-game folders existed)
local function listFlatSavePaths()
	local paths = {}
	if typeof(listfiles) ~= "function" then return paths end
	local ok, res = pcall(listfiles, SAVE_FOLDER)
	if ok and type(res) == "table" then
		for _, v in ipairs(res) do
			local s = tostring(v)
			if s:match("([%w_%-%.]+)%.json$") then paths[#paths + 1] = s end
		end
	end
	return paths
end

--// [PER-GAME] lists ONLY the saves of the game currently being played
local function listSaveFiles()
	local files = {}
	if typeof(listfiles) ~= "function" then return files end
	ensureFolder()
	local ok, res = pcall(listfiles, saveFolderPath())
	if ok and type(res) == "table" then
		for _, v in ipairs(res) do
			local s = tostring(v)
			local name = s:match("([%w_%-%.]+)%.json$")
			if name and name ~= "" then files[#files + 1] = name end
		end
	end
	table.sort(files)
	return files
end

local function getSaveOptions()
	local files = listSaveFiles()
	if #files == 0 then return { "(no saves)" } end
	return files
end

--// [6] one-time migration: old ZethHub / Zeutron save folders
--// are copied into "Ro-Netrium/Saves" so nothing is lost.
local legacySavesMigrated = false
local function migrateLegacySaves()
	if legacySavesMigrated then return end
	legacySavesMigrated = true
	if typeof(listfiles) ~= "function" or typeof(readfile) ~= "function" or typeof(writefile) ~= "function" then return end
	if #listFlatSavePaths() > 0 then return end
	for _, legacy in ipairs(LEGACY_SAVE_FOLDERS) do
		local ok, files = pcall(listfiles, legacy)
		if ok and type(files) == "table" then
			for _, path in ipairs(files) do
				local name = tostring(path):match("([%w_%-%.]+)%.json$")
				if name then
					local okR, content = pcall(readfile, tostring(path))
					if okR and type(content) == "string" and #content > 0 then
						pcall(writefile, SAVE_FOLDER .. "/" .. name .. ".json", content)
					end
				end
			end
		end
	end
end

--// [PER-GAME] one-time migration: flat saves in "Ro-Netrium/Saves" are moved
--// into per-game subfolders using the PlaceId stored inside each file's Meta.
--// Old configs keep working AND stay separated per game. Files without a
--// valid PlaceId stay untouched (their game is unknown).
local flatSavesMigrated = false
local function migrateFlatSavesToGameFolders()
	if flatSavesMigrated then return end
	flatSavesMigrated = true
	if typeof(listfiles) ~= "function" or typeof(readfile) ~= "function" or typeof(writefile) ~= "function" then return end
	local del = nil
	if typeof(delfile) == "function" then del = delfile
	elseif typeof(deletefile) == "function" then del = deletefile end
	for _, path in ipairs(listFlatSavePaths()) do
		local name = tostring(path):match("([%w_%-%.]+)%.json$")
		if name then
			local okR, content = pcall(readfile, tostring(path))
			if okR and type(content) == "string" and #content > 0 then
				local placeId = 0
				local okD, data = pcall(function() return HttpService:JSONDecode(content) end)
				if okD and type(data) == "table" and type(data.Meta) == "table" then
					placeId = tonumber(data.Meta.PlaceId) or 0
				end
				if placeId > 0 then
					local targetFolder = SAVE_FOLDER .. "/" .. sanitizeFileName(tostring(placeId))
					local targetPath = targetFolder .. "/" .. name .. ".json"
					local exists = false
					if typeof(isfile) == "function" then
						local okE, e = pcall(isfile, targetPath)
						exists = okE and e or false
					end
					if not exists then
						if typeof(makefolder) == "function" then
							pcall(makefolder, "Ro-Netrium")
							pcall(makefolder, SAVE_FOLDER)
							pcall(makefolder, targetFolder)
						end
						local okW = pcall(writefile, targetPath, content)
						if okW and del then pcall(del, tostring(path)) end
					end
				end
			end
		end
	end
end
migrateLegacySaves()
migrateFlatSavesToGameFolders()


local function writeSaveRaw(name, text)
	if typeof(writefile) ~= "function" then
		return false, "writefile is not available in this executor."
	end
	ensureFolder()
	local ok = pcall(writefile, saveFilePath(name), text)
	return ok, ok and nil or "Failed to write file."
end

local function readSaveRaw(name)
	if typeof(readfile) ~= "function" then
		return nil, "readfile is not available in this executor."
	end
	if typeof(isfile) == "function" then
		local ok, exists = pcall(isfile, saveFilePath(name))
		if not ok or not exists then return nil, "File not found." end
	end
	local ok, content = pcall(readfile, saveFilePath(name))
	if ok and type(content) == "string" and #content > 0 then return content end
	return nil, "Failed to read file."
end

--// [PER-GAME] reads only the Meta block of a save file
local function readSaveMeta(name)
	local raw = readSaveRaw(name)
	if not raw then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(data) ~= "table" or type(data.Meta) ~= "table" then return nil end
	return data.Meta
end

--// [PER-GAME] registry (Ro-Netrium/registry.json): remembers the last config
--// the player saved/loaded in EACH game, so Auto Load restores the correct
--// config for the game being played.
local function readRegistry()
	if typeof(readfile) ~= "function" then return {} end
	if typeof(isfile) == "function" then
		local ok, exists = pcall(isfile, REGISTRY_PATH)
		if not ok or not exists then return {} end
	end
	local ok, content = pcall(readfile, REGISTRY_PATH)
	if not ok or type(content) ~= "string" or #content == 0 then return {} end
	local okD, data = pcall(function() return HttpService:JSONDecode(content) end)
	if not okD or type(data) ~= "table" then return {} end
	return data
end

local function setLastUsedFile(name)
	name = sanitizeFileName(name)
	if name == "" then return end
	if typeof(writefile) ~= "function" then return end
	local reg = readRegistry()
	if type(reg) ~= "table" then reg = {} end
	reg[gameKey()] = { File = name, SavedAt = os.time() }
	pcall(function()
		if typeof(makefolder) == "function" then pcall(makefolder, "Ro-Netrium") end
		writefile(REGISTRY_PATH, HttpService:JSONEncode(reg))
	end)
end

local function getLastUsedFile()
	local reg = readRegistry()
	local entry = reg[gameKey()]
	if type(entry) == "table" and type(entry.File) == "string" and entry.File ~= "" then
		return entry.File
	end
	return nil
end

--// [PER-GAME] Auto Load target resolution, STRICTLY for the current game:
--// 1) the config the player last saved/loaded in this game (registry)
--// 2) otherwise the newest save that belongs to this game
--// 3) otherwise nil -> Auto Load does NOTHING (never another game's config)
local function getAutoLoadTarget()
	local last = getLastUsedFile()
	if last and readSaveMeta(last) then return last end
	local best, bestAt = nil, -1
	for _, fname in ipairs(listSaveFiles()) do
		local meta = readSaveMeta(fname)
		if meta then
			--// [PER-GAME] extra guard: the save must belong to THIS game
			local pid = tonumber(meta.PlaceId)
			if pid == nil or pid == CURRENT_PLACE_ID then
				local at = tonumber(meta.SavedAt) or 0
				if at >= bestAt then best, bestAt = fname, at end
			end
		end
	end
	return best
end

local function encodeValue(v)
	if typeof(v) == "Color3" then
		return { __type = "Color3", R = v.R, G = v.G, B = v.B }
	elseif typeof(v) == "EnumItem" and v.EnumType == Enum.KeyCode then
		return { __type = "KeyCode", Name = v.Name }
	end
	return v
end

local function decodeValue(v)
	if type(v) == "table" then
		if v.__type == "Color3" then
			return Color3.new(v.R or 1, v.G or 1, v.B or 1)
		elseif v.__type == "KeyCode" then
			return Enum.KeyCode[v.Name] or Enum.KeyCode.Unknown
		end
	end
	return v
end

local function buildPayload(name)
	local values = {}
	for flag, val in pairs(Library.Flags) do values[flag] = encodeValue(val) end
	local placeId = 0
	pcall(function() placeId = game.PlaceId end)
	return {
		Meta = {
			Library = "Ro-Netrium", Version = "5.11.5",
			SavedAt = os.time(), PlaceId = placeId, FileName = name or Library._saveFile,
		},
		LayoutVersion = 2,
		Values = values,
		Layout = Library._layout,
		Locked = Library.Locked,
		Theme = {
			Preset = ThemeManager.PresetName,
			Rainbow = Library.Rainbow,
			Accent = encodeValue(Library.Accent),
			RainbowSpeed = Theme.RainbowSpeed,
			MainBorderThickness = Theme.MainBorderThickness,
			ElementBorderThickness = Theme.ElementBorderThickness,
			AnimationSpeed = Library.AnimationSpeed,
			Particles = Library.Effects.Particles,
			Crystals = Library.Effects.Crystals,
			GridOverlay = Library.Effects.GridOverlay,
			Glow = Library.Effects.Glow,
		},
	}
end

function Library:SaveToFile(name, noRegistry)
	name = sanitizeFileName(name)
	local okEnc, encoded = pcall(function()
		return HttpService:JSONEncode(buildPayload(name))
	end)
	if not okEnc then return false, "Failed to encode JSON." end
	local ok, err = writeSaveRaw(name, encoded)
	--// [PER-GAME] remember this as the player's config for THIS game
	--// (background auto-saves do not change the player's choice)
	if ok and not noRegistry then setLastUsedFile(name) end
	return ok, err
end

function Library:ExportConfig()
	local ok, encoded = pcall(function()
		return HttpService:JSONEncode(buildPayload(Library._saveFile))
	end)
	if ok then return encoded end
	return nil, "Failed to encode config."
end

local function applyPayload(data)
	if type(data) ~= "table" then return false, "Invalid config data." end
	Library._loading = true
	local ok, err = pcall(function()
		--// 1) Element values (fires callbacks -> visibility applies)
		for flag, encoded in pairs(data.Values or {}) do
			local value = decodeValue(encoded)
			Library.Flags[flag] = value
			local el = Library._elements[flag]
			if el and el.Object then
				pcall(function()
					if el.Type == "toggle" or el.Type == "slider" then
						el.Object:Set(value)
					elseif el.Type == "textbox" or el.Type == "input" then
						el.Object:Set(tostring(value or ""))
					elseif el.Type == "dropdown" then
						el.Object:Set(tostring(value or ""))
					elseif el.Type == "multidropdown" then
						el.Object:Set(value)
					elseif el.Type == "keybind" then
						local kc = value
						if typeof(kc) == "string" then kc = Enum.KeyCode[kc] or Enum.KeyCode.Unknown end
						if typeof(kc) == "EnumItem" and kc.EnumType == Enum.KeyCode then
							el.Object:SetKey(kc)
						end
					elseif el.Type == "colorpicker" then
						if typeof(value) == "Color3" then el.Object:Set(value) end
					end
				end)
			end
		end

		--// 2) Theme / effects
		local t = data.Theme
		local savedAccent
		if type(t) == "table" then
			if type(t.Preset) == "string" and Theme.Presets[t.Preset] then
				Library:SetTheme(t.Preset)
			end
			if t.Rainbow ~= nil then Library:SetRainbow(t.Rainbow and true or false) end
			savedAccent = decodeValue(t.Accent)
			if typeof(savedAccent) == "Color3" and not Library.Rainbow then
				Library:SetAccent(savedAccent)
			end
			if tonumber(t.RainbowSpeed) then Theme.RainbowSpeed = tonumber(t.RainbowSpeed) end
			if tonumber(t.MainBorderThickness) then Theme.MainBorderThickness = tonumber(t.MainBorderThickness) end
			if tonumber(t.ElementBorderThickness) then
				Theme.ElementBorderThickness = tonumber(t.ElementBorderThickness)
				Theme.BorderThickness = Theme.ElementBorderThickness
			end
			if tonumber(t.AnimationSpeed) then Library.AnimationSpeed = tonumber(t.AnimationSpeed) end
			if t.Particles ~= nil then Library.Effects.Particles = t.Particles and true or false end
			if t.Crystals ~= nil then Library.Effects.Crystals = t.Crystals and true or false end
			if t.GridOverlay ~= nil then Library.Effects.GridOverlay = t.GridOverlay and true or false end
			if t.Glow ~= nil then
				Library.Effects.Glow = t.Glow and true or false
				Theme.BorderGlow = Library.Effects.Glow
			end
			local sync = {
				RoNet_ThemePreset = ThemeManager.PresetName,
				RoNet_Rainbow = Library.Rainbow,
				RoNet_Accent = Library.Accent,
				RoNet_RainbowSpeed = Theme.RainbowSpeed,
				RoNet_MainBorderThickness = Theme.MainBorderThickness,
				RoNet_ElementBorderThickness = Theme.ElementBorderThickness,
				RoNet_AnimationSpeed = Library.AnimationSpeed,
				RoNet_Particles = Library.Effects.Particles,
				RoNet_Crystals = Library.Effects.Crystals,
				RoNet_GridOverlay = Library.Effects.GridOverlay,
				RoNet_Glow = Library.Effects.Glow,
			}
			for flag, val in pairs(sync) do
				local el = Library._elements[flag]
				if el and el.Object then pcall(function() el.Object:Set(val) end) end
			end
			ThemeManager:RefreshWindows()
		end

		--// 3) Layout v2: position + size + panel open states [2]
		if type(data.Layout) == "table" then
			Library._layout = data.Layout
			for _, w in ipairs(Library._windows) do
				if w and not w._destroyed and type(w._applyLayout) == "function" then
					pcall(function() w:_applyLayout() end)
				end
			end
		end

		--// 4) Lock state
		if data.Locked ~= nil then
			Library:SetLocked(data.Locked)
			local el = Library._elements["RoNet_Locked"]
			if el and el.Object then pcall(function() el.Object:Set(Library.Locked) end) end
		end

		--// 5) [2] Visibility fix: force panels to re-read saved flags
		for _, w in ipairs(Library._windows) do
			if w and not w._destroyed and type(w._refreshVisibility) == "function" then
				pcall(function() w:_refreshVisibility() end)
			end
		end
	end)
	Library._loading = false
	if not ok then return false, tostring(err) end
	return true
end

function Library:LoadFromFile(name)
	name = sanitizeFileName(name)
	local raw, err = readSaveRaw(name)
	if not raw then return false, err end
	local ok, data = pcall(function() return HttpService:JSONDecode(raw) end)
	if not ok or type(data) ~= "table" then
		return false, "Save file is corrupted / not valid JSON."
	end
	local okApply, errApply = applyPayload(data)
	if not okApply then return false, errApply end
	Library._saveFile = name
	--// [PER-GAME] loading a config makes it this game's auto-load config
	setLastUsedFile(name)
	return true
end

function Library:ImportConfig(text)
	if type(text) ~= "string" or text:gsub("%s", "") == "" then
		return false, "Config is empty."
	end
	local ok, data = pcall(function() return HttpService:JSONDecode(text) end)
	if not ok or type(data) ~= "table" then
		return false, "Config is not valid JSON."
	end
	if type(data.Meta) ~= "table"
		or (data.Meta.Library ~= "Ro-Netrium" and data.Meta.Library ~= "ZethHub") then
		return false, "Config does not belong to Ro-Netrium."
	end
	return applyPayload(data)
end

function Library:DeleteSave(name)
	name = sanitizeFileName(name)
	local del = nil
	if typeof(delfile) == "function" then del = delfile
	elseif typeof(deletefile) == "function" then del = deletefile end
	if not del then return false, "delfile / deletefile is not available." end
	local ok = pcall(del, saveFilePath(name))
	return ok, ok and nil or "Failed to delete file."
end

--// [2] Debounced layout persistence: drag/resize handlers call
--// _markLayoutDirty(); the loop saves 2s after the last change
--// (only when AutoSave is enabled), plus the regular interval.
local layoutDirtyAt = 0
function Library:_markLayoutDirty()
	layoutDirtyAt = os.clock()
end

task.spawn(function()
	local timer = 0
	while true do
		task.wait(1)
		if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
		if Library.AutoSave.Enabled then
			timer += 1
			local interval = math.max(5, tonumber(Library.AutoSave.Interval) or 60)
			local dirtyReady = layoutDirtyAt > 0 and (os.clock() - layoutDirtyAt) >= 2
			if timer >= interval or dirtyReady then
				timer = 0
				layoutDirtyAt = 0
				pcall(function()
					Library:SaveToFile(Library._saveFile or Library.AutoSave.File or "autosave", true)
				end)
			end
		else
			timer = 0
		end
	end
end)

--// NOTIFICATION SYSTEM V2 — X (close) / PIN / QUEUE [12]
Library.NotificationWidth = Library.NotificationWidth or 320
Library.NotificationRightOffset = Library.NotificationRightOffset or 16
Library.NotificationTopOffset = Library.NotificationTopOffset or 12
Library.MiniSafeMargin = Library.MiniSafeMargin or 8

local NotifGui = Instance.new("ScreenGui")
NotifGui.Name = "RoNetriumNotifies"
NotifGui.ResetOnSpawn = false
NotifGui.DisplayOrder = 9999
NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
NotifGui.IgnoreGuiInset = true
pcall(function() NotifGui.Parent = game:GetService("CoreGui") end)
if not NotifGui.Parent then
	pcall(function() NotifGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)
end

local notifyContainer
local notifyList

local function rebuildNotifyContainer()
	if not NotifGui or not NotifGui.Parent then
		NotifGui = Instance.new("ScreenGui")
		NotifGui.Name = "RoNetriumNotifies"
		NotifGui.ResetOnSpawn = false
		NotifGui.DisplayOrder = 9999
		NotifGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		NotifGui.IgnoreGuiInset = true
		pcall(function() NotifGui.Parent = game:GetService("CoreGui") end)
		if not NotifGui.Parent then
			pcall(function() NotifGui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)
		end
	end
	if not notifyContainer or not notifyContainer.Parent then
		notifyContainer = Instance.new("Frame")
		notifyContainer.Name = "NotifyContainer"
		notifyContainer.Size = UDim2.new(0, Library.NotificationWidth, 1, -24)
		notifyContainer.Position = UDim2.new(1, -(Library.NotificationWidth + Library.NotificationRightOffset), 0, Library.NotificationTopOffset)
		notifyContainer.BackgroundTransparency = 1
		notifyContainer.BorderSizePixel = 0
		notifyContainer.Parent = NotifGui
		notifyList = Instance.new("UIListLayout")
		notifyList.SortOrder = Enum.SortOrder.LayoutOrder
		notifyList.Padding = UDim.new(0, 8)
		notifyList.HorizontalAlignment = Enum.HorizontalAlignment.Center
		notifyList.VerticalAlignment = Enum.VerticalAlignment.Top
		notifyList.Parent = notifyContainer
	end
end
rebuildNotifyContainer()

local function notifyToText(value)
	if type(value) == "table" then return table.concat(value, "\n") end
	return tostring(value or "")
end

--// [12] Queue state
local NOTIFY_QUEUE_MAX = 30
local notifyActive = 0
local notifyQueue = {}
local processNotifyQueue -- forward declaration, assigned below

--// Builder is its own function = fresh local-register budget [3]
local function showNotification(cfg)
	if Library._destroyed then
		notifyActive = math.max(0, notifyActive - 1)
		return
	end
	rebuildNotifyContainer()

	local content = cfg.Content
	local title = cfg.Title
	local image = cfg.Image
	local duration = cfg.Duration
	local accent = cfg.Accent
	local hasTitle = title ~= ""
	local hasContent = content ~= ""
	local hasIcon = image ~= nil and image ~= "" and image ~= 0

	local holder = Instance.new("Frame")
	holder.Name = "NotifyHolder"
	holder.Size = UDim2.new(1, 0, 0, 0)
	holder.AutomaticSize = Enum.AutomaticSize.Y
	holder.BackgroundTransparency = 1
	holder.BorderSizePixel = 0
	holder.ClipsDescendants = true
	holder.LayoutOrder = cfg.Order
	holder.Parent = notifyContainer

	local n = Instance.new("Frame")
	n.Name = "Notification"
	n.Size = UDim2.new(1, 0, 0, 0)
	n.AutomaticSize = Enum.AutomaticSize.Y
	n.BackgroundColor3 = Theme.Element
	n.BackgroundTransparency = 1
	n.BorderSizePixel = 0
	n.ClipsDescendants = true
	n.Position = UDim2.new(1, 36, 0, 0)
	n.Parent = holder
	Corner(n, 10)
	local stroke = Stroke(n, Color3.new(1, 1, 1), 1.5)
	stroke.Transparency = 1
	registerRGB(stroke)

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, 0, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.Parent = n
	local nPad = Instance.new("UIPadding")
	nPad.PaddingTop = UDim.new(0, 12)
	nPad.PaddingLeft = UDim.new(0, 12)
	nPad.PaddingBottom = UDim.new(0, 10)
	nPad.PaddingRight = UDim.new(0, 12)
	nPad.Parent = body
	local nList = Instance.new("UIListLayout")
	nList.SortOrder = Enum.SortOrder.LayoutOrder
	nList.Padding = UDim.new(0, 8)
	nList.HorizontalAlignment = Enum.HorizontalAlignment.Center
	nList.VerticalAlignment = Enum.VerticalAlignment.Top
	nList.Parent = body

	local row = Instance.new("Frame")
	row.Name = "Row"
	row.Size = UDim2.new(1, 0, 0, 0)
	row.AutomaticSize = Enum.AutomaticSize.Y
	row.BackgroundTransparency = 1
	row.BorderSizePixel = 0
	row.LayoutOrder = 1
	row.Parent = body
	local rowLayout = Instance.new("UIListLayout")
	rowLayout.FillDirection = Enum.FillDirection.Horizontal
	rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
	rowLayout.Padding = UDim.new(0, 10)
	rowLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	rowLayout.Parent = row

	local icon
	if hasIcon then
		icon = Instance.new("ImageLabel")
		icon.Name = "Icon"
		icon.Size = UDim2.new(0, 32, 0, 32)
		icon.BackgroundTransparency = 1
		icon.ImageTransparency = 1
		icon.ImageColor3 = accent
		icon.LayoutOrder = 1
		icon.Parent = row
		setIcon(icon, image)
	end

	local textBox = Instance.new("Frame")
	textBox.Name = "TextBox"
	textBox.Size = UDim2.new(1, hasIcon and -42 or 0, 0, 0)
	textBox.AutomaticSize = Enum.AutomaticSize.Y
	textBox.BackgroundTransparency = 1
	textBox.BorderSizePixel = 0
	textBox.LayoutOrder = 2
	textBox.Parent = row
	local textList = Instance.new("UIListLayout")
	textList.SortOrder = Enum.SortOrder.LayoutOrder
	textList.Padding = UDim.new(0, 3)
	textList.HorizontalAlignment = Enum.HorizontalAlignment.Left
	textList.VerticalAlignment = Enum.VerticalAlignment.Top
	textList.Parent = textBox

	local titleLbl, contentLbl
	if hasTitle then
		titleLbl = Instance.new("TextLabel")
		titleLbl.Name = "Title"
		titleLbl.Size = UDim2.new(1, -50, 0, 0)
		titleLbl.AutomaticSize = Enum.AutomaticSize.Y
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = title
		titleLbl.TextColor3 = accent
		titleLbl.TextSize = 14
		titleLbl.Font = Enum.Font.GothamBold
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextYAlignment = Enum.TextYAlignment.Top
		titleLbl.TextWrapped = true
		titleLbl.TextTransparency = 1
		titleLbl.LayoutOrder = 1
		titleLbl.Parent = textBox
	end
	if hasContent then
		contentLbl = Instance.new("TextLabel")
		contentLbl.Name = "Content"
		contentLbl.Size = UDim2.new(1, -50, 0, 0)
		contentLbl.AutomaticSize = Enum.AutomaticSize.Y
		contentLbl.BackgroundTransparency = 1
		contentLbl.Text = content
		contentLbl.TextColor3 = Color3.fromRGB(232, 232, 232)
		contentLbl.TextSize = 12
		contentLbl.Font = Enum.Font.Gotham
		contentLbl.TextXAlignment = Enum.TextXAlignment.Left
		contentLbl.TextYAlignment = Enum.TextYAlignment.Top
		contentLbl.TextWrapped = true
		contentLbl.TextTransparency = 1
		contentLbl.LayoutOrder = 2
		contentLbl.Parent = textBox
	end

	local track = Instance.new("Frame")
	track.Name = "ProgressTrack"
	track.Size = UDim2.new(1, 0, 0, 4)
	track.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
	track.BackgroundTransparency = 0.25
	track.BorderSizePixel = 0
	track.ClipsDescendants = true
	track.LayoutOrder = 2
	track.Parent = body
	Corner(track, 99)
	local fill = Instance.new("Frame")
	fill.Name = "ProgressFill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = accent
	fill.BorderSizePixel = 0
	fill.Parent = track
	Corner(fill, 99)

	local ctrl = Instance.new("Frame")
	ctrl.Name = "Controls"
	ctrl.AnchorPoint = Vector2.new(1, 0)
	ctrl.Position = UDim2.new(1, -6, 0, 6)
	ctrl.Size = UDim2.new(0, 46, 0, 20)
	ctrl.BackgroundTransparency = 1
	ctrl.BorderSizePixel = 0
	ctrl.ZIndex = 6
	ctrl.Parent = n
	local ctrlLayout = Instance.new("UIListLayout")
	ctrlLayout.FillDirection = Enum.FillDirection.Horizontal
	ctrlLayout.SortOrder = Enum.SortOrder.LayoutOrder
	ctrlLayout.Padding = UDim.new(0, 4)
	ctrlLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	ctrlLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	ctrlLayout.Parent = ctrl

	local pinned = false
	local dismissed = false

	local pinBtn = Instance.new("ImageButton")
	pinBtn.Name = "Pin"
	pinBtn.Size = UDim2.new(0, 20, 0, 20)
	pinBtn.BackgroundColor3 = Theme.Background
	pinBtn.BackgroundTransparency = 0.4
	pinBtn.BorderSizePixel = 0
	pinBtn.AutoButtonColor = false
	pinBtn.ImageColor3 = Theme.SubText
	pinBtn.LayoutOrder = 1
	pinBtn.ZIndex = 7
	pinBtn.Parent = ctrl
	Corner(pinBtn, 5)
	setIcon(pinBtn, "pin")

	local xBtn = Instance.new("ImageButton")
	xBtn.Name = "Close"
	xBtn.Size = UDim2.new(0, 20, 0, 20)
	xBtn.BackgroundColor3 = Theme.Background
	xBtn.BackgroundTransparency = 0.4
	xBtn.BorderSizePixel = 0
	xBtn.AutoButtonColor = false
	xBtn.ImageColor3 = Theme.SubText
	xBtn.LayoutOrder = 2
	xBtn.ZIndex = 7
	xBtn.Parent = ctrl
	Corner(xBtn, 5)
	setIcon(xBtn, "x")

	--// [12] Slot release happens exactly once, after the exit
	--// animation, then the next queued notification is shown.
	local function releaseSlot()
		notifyActive = math.max(0, notifyActive - 1)
		processNotifyQueue()
	end

	local function dismiss()
		if dismissed then return end
		dismissed = true
		if holder and holder.Parent then
			Tween(n, 0.3, { Position = UDim2.new(1, 36, 0, 0), BackgroundTransparency = 1 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			Tween(stroke, 0.3, {Transparency = 1})
			if icon then Tween(icon, 0.25, {ImageTransparency = 1}) end
			if titleLbl then Tween(titleLbl, 0.25, {TextTransparency = 1}) end
			if contentLbl then Tween(contentLbl, 0.25, {TextTransparency = 1}) end
			Tween(pinBtn, 0.2, {ImageTransparency = 1, BackgroundTransparency = 1})
			Tween(xBtn, 0.2, {ImageTransparency = 1, BackgroundTransparency = 1})
		end
		task.delay(0.32, function()
			if holder and holder.Parent then holder:Destroy() end
			releaseSlot()
		end)
	end

	Connect(pinBtn.MouseButton1Click, function()
		pinned = not pinned
		if pinned then
			pinBtn.ImageColor3 = accent
			pinBtn.BackgroundTransparency = 0.15
			fill.Size = UDim2.new(1, 0, 1, 0)
		else
			pinBtn.ImageColor3 = Theme.SubText
			pinBtn.BackgroundTransparency = 0.4
			task.delay(2, function() if not pinned then dismiss() end end)
		end
	end)
	Connect(xBtn.MouseButton1Click, dismiss)
	Connect(xBtn.MouseEnter, function() Tween(xBtn, .15, {ImageColor3 = Theme.Close, BackgroundTransparency = 0.15}) end)
	Connect(xBtn.MouseLeave, function() Tween(xBtn, .15, {ImageColor3 = Theme.SubText, BackgroundTransparency = 0.4}) end)

	task.wait()
	if Library._destroyed or not holder.Parent then
		dismiss()
		return
	end
	Tween(n, 0.35, { Position = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 0 }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	Tween(stroke, 0.35, {Transparency = 0})
	if icon then Tween(icon, 0.28, {ImageTransparency = 0}) end
	if titleLbl then Tween(titleLbl, 0.28, {TextTransparency = 0}) end
	if contentLbl then Tween(contentLbl, 0.28, {TextTransparency = 0}) end
	Tween(fill, duration, {Size = UDim2.new(0, 0, 1, 0)}, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
	task.delay(duration, function()
		if pinned or dismissed then return end
		dismiss()
	end)
end

processNotifyQueue = function()
	if Library._destroyed then
		notifyQueue = {}
		notifyActive = 0
		return
	end
	local maxVisible = math.clamp(tonumber(Library.NotificationMax) or 4, 1, 8)
	while notifyActive < maxVisible and #notifyQueue > 0 do
		local cfg = table.remove(notifyQueue, 1)
		notifyActive += 1
		task.spawn(showNotification, cfg)
	end
end

function Library:Notify(...)
	if Library._destroyed then return end
	local first = ...
	local cfg
	if type(first) == "table" then
		cfg = first
	else
		cfg = { Content = first, Duration = select(2, ...), Title = select(3, ...), Image = select(4, ...) }
	end

	local content = notifyToText(cfg.Content or cfg.Text or cfg.Message or "")
	local title = notifyToText(cfg.Title or cfg.title or "")
	local image = cfg.Image or cfg.Icon or cfg.icon
	if image == nil and (title ~= "" or content ~= "") then image = "info" end
	local duration = tonumber(cfg.Duration or cfg.duration) or 5
	if duration < 0.1 then duration = 0.1 end
	local accent = cfg.Color or cfg.Accent or Library.Accent
	if typeof(accent) ~= "Color3" then accent = Library.Accent end

	if title == "" and content == "" and (image == nil or image == "" or image == 0) then return end

	Library._notifyOrder = (Library._notifyOrder or 0) - 1
	table.insert(notifyQueue, {
		Content = content,
		Title = title,
		Image = image,
		Duration = duration,
		Accent = accent,
		Order = Library._notifyOrder,
	})
	--// Spam protection: cap the waiting line, drop the oldest
	if #notifyQueue > NOTIFY_QUEUE_MAX then
		table.remove(notifyQueue, 1)
	end
	processNotifyQueue()
end



--// ==========================================================
--// CREATE WINDOW — THIN ORCHESTRATOR
--// ==========================================================
function Library:CreateWindow(config)
	if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then
		return nil
	end
	config = config or {}

	local window = {
		accent = config.Accent or Library.Accent,
		closeColor = config.CloseColor,
		closeHoverColor = config.CloseHoverColor,
		closePressedColor = config.ClosePressedColor,
		closeTextColor = config.CloseTextColor,
		listeners = {},
		offset = Vector2.new(0, 0),
		_connections = {},
		_extraCleanups = {},
		_destroyed = false,
		_themeRefs = {},
		_closeConfirmCleanup = nil,
		-- [5] bigger default size
		_openSize = UDim2.new(0, 660, 0, 460),
		_dragging = false,
		_resizing = false,
		_windowOpen = true,
		-- [9] sequential intro state
		_tabQueue = {},
		_tabOrder = 0,
		_introDone = false,
		_introPlaying = false,
	}
	table.insert(Library._windows, window)

	if config.Accent and typeof(config.Accent) == "Color3" then
		Library.Accent = config.Accent
		ThemeManager.Dirty = true
	end

	Library:_BuildWindowChrome(window, config)
	Library:_BuildWindowLayout(window, config)

	if type(Library._BuildWindowPanels) == "function" then
		Library:_BuildWindowPanels(window, config)
	else
		window._introDone = true
		for _, entry in ipairs(window._tabQueue) do entry.btn.Visible = true end
		window._tabQueue = {}
		fallbackNotify("Missing PART 5/5", "Panels/built-in tabs were not built. Paste PART 5 below PART 4.", 10)
	end

	if type(Library._BuildBuiltinTabs) == "function" then
		Library:_BuildBuiltinTabs(window, config)
	end

	return window
end

--// ==========================================================
--// WINDOW CHROME (GUI / main / shadow / layers / tooltip /
--// topbar / tags / min+close buttons / theme & destroy methods)
--// ==========================================================
function Library:_BuildWindowChrome(window, config)
	local title = config.Title or "Ro-Netrium"
	local subtitle = config.Subtitle or "Powered By Zaycapcay"

	local gui = Instance.new("ScreenGui")
	gui.Name = "Ro-NetriumV5"
	gui.ResetOnSpawn = false
	gui.DisplayOrder = 998
	gui.IgnoreGuiInset = true
	gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	pcall(function() gui.Parent = game:GetService("CoreGui") end)
	if not gui.Parent then gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end
	window._gui = gui

	local themeRefs = window._themeRefs
	local function registerThemeRef(obj, prop, key)
		if not obj then return end
		table.insert(themeRefs, {obj = obj, prop = prop, key = key})
	end
	window._registerThemeRef = registerThemeRef

	local main = Instance.new("Frame")
	main.Name = "Main"
	main.AnchorPoint = Vector2.new(0.5, 0.5)
	main.Position = UDim2.new(0.5, 0, 0.5, 0)
	main.Size = window._openSize
	main.BackgroundColor3 = Theme.Background
	main.BorderSizePixel = 0
	main.ClipsDescendants = true
	main.Active = true
	main.ZIndex = 40
	main.Parent = gui
	Corner(main, 12)
	registerThemeRef(main, "BackgroundColor3", "Background")
	window._main = main

	--// [9] smooth window pop-in
	do
		local mainScale = Instance.new("UIScale")
		mainScale.Scale = 0.94
		mainScale.Parent = main
		Tween(mainScale, 0.4, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
	end

	local mainStroke = Stroke(main, Color3.new(1, 1, 1), Theme.MainBorderThickness)
	registerRGB(mainStroke)
	window._mainStroke = mainStroke

	local mainGlow
	if Theme.BorderGlow and Library.Effects.Glow then
		mainGlow = Instance.new("UIStroke")
		mainGlow.Name = "MainBorderGlow"
		mainGlow.Thickness = Theme.MainBorderThickness + 2.2
		mainGlow.Transparency = Theme.GlowTransparency or 0.68
		mainGlow.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
		mainGlow.Parent = main
		registerRGB(mainGlow)
	end
	window._mainGlow = mainGlow

	--// Shadow: one throttled loop, no AbsoluteSize/Position signals
	do
		if Library.Effects.Shadow then
			local shadow = Instance.new("ImageLabel")
			shadow.Name = "Shadow"
			shadow.BackgroundTransparency = 1
			shadow.Image = "rbxassetid://6014261991"
			shadow.ImageColor3 = Color3.new(0, 0, 0)
			shadow.ImageTransparency = 0.5
			shadow.ScaleType = Enum.ScaleType.Slice
			shadow.SliceCenter = Rect.new(496, 496, 496, 496)
			shadow.ZIndex = 39
			shadow.Parent = gui
			local sAcc = 0
			local lastPos, lastSize = nil, nil
			local function syncShadow()
				if not main.Parent then return end
				local p, s = main.AbsolutePosition, main.AbsoluteSize
				if lastPos and lastSize and p == lastPos and s == lastSize and shadow.Visible == main.Visible then return end
				lastPos, lastSize = p, s
				shadow.Position = UDim2.new(0, p.X - 24, 0, p.Y - 18)
				shadow.Size = UDim2.new(0, s.X + 48, 0, s.Y + 48)
				shadow.Visible = main.Visible
			end
			Connect(RunService.RenderStepped, function(dt)
				sAcc += tonumber(dt) or 0.016
				if sAcc < 0.1 then return end
				sAcc = 0
				syncShadow()
			end, window)
			task.defer(syncShadow)
		end
	end

	window._gridLayer = createGridOverlay(main, window)
	local particleLayer, dotLayer, crystalLayer = createParticleBackground(main, Theme.ParticleCount, window)
	window._dotLayer = dotLayer
	window._crystalLayer = crystalLayer

	--// ==========================================================
	--// [11] TOOLTIP — multiline, auto-size, clamped to viewport
	--// ==========================================================
	do
		local TT_MAX_W = 260
		local Tooltip = Instance.new("Frame")
		Tooltip.Name = "Tooltip"
		Tooltip.Size = UDim2.new(0, 10, 0, 22)
		Tooltip.BackgroundColor3 = Color3.fromRGB(5, 5, 5)
		Tooltip.BorderSizePixel = 0
		Tooltip.ZIndex = 200
		Tooltip.Visible = false
		Tooltip.Parent = gui
		Corner(Tooltip, 4)
		Stroke(Tooltip, Color3.fromRGB(255, 255, 255), 1).Transparency = 0.8

		local ttText = Instance.new("TextLabel")
		ttText.Size = UDim2.new(1, -14, 1, -8)
		ttText.Position = UDim2.new(0, 7, 0, 4)
		ttText.BackgroundTransparency = 1
		ttText.TextColor3 = Color3.fromRGB(255, 255, 255)
		ttText.TextSize = 11
		ttText.Font = Enum.Font.Gotham
		ttText.TextXAlignment = Enum.TextXAlignment.Left
		ttText.TextYAlignment = Enum.TextYAlignment.Center
		ttText.TextWrapped = true
		ttText.ZIndex = 201
		ttText.Parent = Tooltip

		local function ShowTooltip(text)
			text = tostring(text or "")
			ttText.Text = text
			local ok, bounds = pcall(function()
				return TextService:GetTextSize(text, 11, Enum.Font.Gotham, Vector2.new(TT_MAX_W, 1000000))
			end)
			if not ok or typeof(bounds) ~= "Vector2" then bounds = Vector2.new(120, 14) end
			local w = math.min(math.ceil(bounds.X), TT_MAX_W) + 14
			local h = math.ceil(bounds.Y) + 10
			Tooltip.Size = UDim2.new(0, w, 0, h)
			Tooltip.Visible = true
		end
		local function HideTooltip() Tooltip.Visible = false end

		window._addTooltip = function(obj, text)
			if not obj or not text or text == "" then return end
			Connect(obj.MouseEnter, function() ShowTooltip(text) end, window)
			Connect(obj.MouseLeave, HideTooltip, window)
		end

		Connect(RunService.RenderStepped, function()
			if not Tooltip.Visible then return end
			local m = UserInputService:GetMouseLocation()
			local vp = workspace.CurrentCamera.ViewportSize
			local sz = Tooltip.AbsoluteSize
			local x, y = m.X + 15, m.Y + 15
			if x + sz.X > vp.X - 6 then x = m.X - sz.X - 12 end
			if y + sz.Y > vp.Y - 6 then y = m.Y - sz.Y - 12 end
			Tooltip.Position = UDim2.new(0, math.max(6, x), 0, math.max(6, y))
		end, window)
	end

	--// Topbar
	local topbar = Instance.new("Frame")
	topbar.Name = "Topbar"
	topbar.Size = UDim2.new(1, 0, 0, TOPBAR_H)
	topbar.BackgroundTransparency = 1
	topbar.ZIndex = 45
	topbar.Parent = main
	window._topbar = topbar

	local titleRow = Instance.new("Frame")
	titleRow.Size = UDim2.new(1, -110, 0, 24)
	titleRow.Position = UDim2.new(0, 16, 0, 7)
	titleRow.BackgroundTransparency = 1
	titleRow.ZIndex = 46
	titleRow.Active = false
	titleRow.Parent = topbar
	local titleLayout = Instance.new("UIListLayout")
	titleLayout.FillDirection = Enum.FillDirection.Horizontal
	titleLayout.SortOrder = Enum.SortOrder.LayoutOrder
	titleLayout.Padding = UDim.new(0, 8)
	titleLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	titleLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	titleLayout.Parent = titleRow

	--// Status dot (pulsing)
	do
		local dotHolder = Instance.new("Frame")
		dotHolder.Name = "StatusDotHolder"
		dotHolder.Size = UDim2.new(0, 14, 0, 14)
		dotHolder.BackgroundTransparency = 1
		dotHolder.BorderSizePixel = 0
		dotHolder.LayoutOrder = 1
		dotHolder.ZIndex = 47
		dotHolder.Parent = titleRow
		local statusDot = Instance.new("Frame")
		statusDot.Name = "StatusDot"
		statusDot.AnchorPoint = Vector2.new(0.5, 0.5)
		statusDot.Position = UDim2.new(0.5, 0, 0.5, 0)
		statusDot.Size = UDim2.new(0, 8, 0, 8)
		statusDot.BackgroundColor3 = Color3.fromRGB(46, 230, 110)
		statusDot.BorderSizePixel = 0
		statusDot.ZIndex = 47
		statusDot.Parent = dotHolder
		Corner(statusDot, 99)
		local dotScale = Instance.new("UIScale")
		dotScale.Scale = 1
		dotScale.Parent = statusDot
		task.spawn(function()
			while dotHolder.Parent and statusDot.Parent do
				if Library._destroyed or window._destroyed
					or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
				Tween(statusDot, 0.6, {BackgroundTransparency = 0.45})
				Tween(dotScale, 0.6, {Scale = 1.35})
				task.wait(0.62)
				if not statusDot.Parent then return end
				Tween(statusDot, 0.6, {BackgroundTransparency = 0})
				Tween(dotScale, 0.6, {Scale = 1})
				task.wait(0.62)
			end
		end)
	end

	local titleSeparator = Instance.new("Frame")
	titleSeparator.Name = "TitleSeparator"
	titleSeparator.Size = UDim2.new(0, 1, 0, 14)
	titleSeparator.BackgroundColor3 = Theme.Border
	titleSeparator.BorderSizePixel = 0
	titleSeparator.LayoutOrder = 2
	titleSeparator.ZIndex = 47
	titleSeparator.Parent = titleRow
	registerThemeRef(titleSeparator, "BackgroundColor3", "Border")

	local titleLbl = Instance.new("TextLabel")
	titleLbl.Size = UDim2.new(0, 0, 0, 18)
	titleLbl.AutomaticSize = Enum.AutomaticSize.X
	titleLbl.BackgroundTransparency = 1
	titleLbl.Text = title
	titleLbl.TextColor3 = Theme.Text
	titleLbl.TextSize = 15
	titleLbl.Font = Enum.Font.GothamBold
	titleLbl.TextXAlignment = Enum.TextXAlignment.Left
	titleLbl.LayoutOrder = 3
	titleLbl.ZIndex = 47
	titleLbl.Parent = titleRow
	--// [RGB TITLE] animated rainbow gradient on the title
	titleLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Name = "TitleRGB"
	titleGrad.Color = rainbowSeq()
	titleGrad.Rotation = 0
	titleGrad.Parent = titleLbl
	do
		local titleAcc = 0
		Connect(RunService.RenderStepped, function(dt)
			titleAcc += (tonumber(dt) or 0.016)
			if titleAcc < 0.03 then return end
			titleAcc = 0
			if not titleGrad.Parent then return end
			local t = ThemeManager.Time
			titleGrad.Offset = Vector2.new((t * 0.22) % 1, 0)
			titleGrad.Rotation = math.sin(t * 0.8) * 12
		end, window)
	end

	local subLbl = Instance.new("TextLabel")
	subLbl.Size = UDim2.new(0.6, 0, 0, 14)
	subLbl.Position = UDim2.new(0, 16, 0, 31)
	subLbl.BackgroundTransparency = 1
	subLbl.Text = subtitle
	subLbl.TextColor3 = Theme.SubText
	subLbl.TextSize = 11
	subLbl.Font = Enum.Font.Gotham
	subLbl.TextXAlignment = Enum.TextXAlignment.Left
	subLbl.ZIndex = 46
	subLbl.Parent = topbar
	registerThemeRef(subLbl, "TextColor3", "SubText")

	local tagRow = Instance.new("Frame")
	tagRow.Size = UDim2.new(0, 0, 0, 22)
	tagRow.AutomaticSize = Enum.AutomaticSize.X
	tagRow.BackgroundTransparency = 1
	tagRow.ZIndex = 47
	tagRow.Active = false
	tagRow.LayoutOrder = 4
	tagRow.Parent = titleRow
	window._tagRow = tagRow
	local tagLayout = Instance.new("UIListLayout")
	tagLayout.FillDirection = Enum.FillDirection.Horizontal
	tagLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tagLayout.Padding = UDim.new(0, 6)
	tagLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	tagLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	tagLayout.Parent = tagRow

	--// Close color helpers (shared with PART 5 confirm modal)
	local function getCloseColor()
		return window.closeColor or window.accent or Library.Accent
	end
	local function getCloseHoverColor()
		return window.closeHoverColor or getCloseColor():Lerp(Color3.new(1, 1, 1), 0.18)
	end
	local function getClosePressedColor()
		return window.closePressedColor or getCloseColor():Lerp(Color3.new(0, 0, 0), 0.3)
	end
	local function getCloseTextColor()
		return window.closeTextColor or contrastOn(getCloseColor())
	end
	window._getCloseColor = getCloseColor
	window._getCloseHoverColor = getCloseHoverColor
	window._getClosePressedColor = getClosePressedColor
	window._getCloseTextColor = getCloseTextColor

	--// Minimize / Close buttons
	local function iconButton(xoff, kind)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0, 26, 0, 26)
		b.Position = UDim2.new(1, xoff, 0.5, -13)
		b.BackgroundColor3 = Theme.Element
		b.BorderSizePixel = 0
		b.Text = ""
		b.AutoButtonColor = false
		b.ZIndex = 48
		b.Parent = topbar
		Corner(b, 6)
		registerThemeRef(b, "BackgroundColor3", "Element")
		local scale = Instance.new("UIScale")
		scale.Parent = b
		local lines = {}
		local overlay
		if kind == "close" then
			local cs = Stroke(b, config.CloseColor or Library.Accent, 1.2)
			cs.Transparency = 0.5
			if not config.CloseColor then registerRGB(cs) end
			overlay = Instance.new("Frame")
			overlay.Name = "CloseBlur"
			overlay.AnchorPoint = Vector2.new(0.5, 0.5)
			overlay.Position = UDim2.new(0.5, 0, 0.5, 0)
			overlay.Size = UDim2.new(0, 0, 0, 0)
			overlay.BackgroundColor3 = getCloseColor()
			overlay.BackgroundTransparency = 1
			overlay.BorderSizePixel = 0
			overlay.ZIndex = 48
			overlay.Visible = false
			overlay.Parent = b
			Corner(overlay, 99)
			for _, rot in ipairs({45, -45}) do
				local l = Instance.new("Frame")
				l.Size = UDim2.new(0, 12, 0, 2)
				l.Position = UDim2.new(0.5, -6, 0.5, -1)
				l.Rotation = rot
				l.BackgroundColor3 = Theme.SubText
				l.BorderSizePixel = 0
				l.ZIndex = 49
				l.Parent = b
				table.insert(lines, l)
				registerThemeRef(l, "BackgroundColor3", "SubText")
			end
			Connect(b.MouseEnter, function()
				if Library._confirmOpen then return end
				Tween(b, .2, {BackgroundColor3 = getCloseHoverColor()})
				for _, l in ipairs(lines) do Tween(l, .2, {BackgroundColor3 = getCloseTextColor()}) end
			end, window)
			Connect(b.MouseLeave, function()
				Tween(b, .2, {BackgroundColor3 = Theme.Element})
				for _, l in ipairs(lines) do Tween(l, .2, {BackgroundColor3 = Theme.SubText}) end
			end, window)
		else
			local l = Instance.new("Frame")
			l.Size = UDim2.new(0, 12, 0, 2)
			l.Position = UDim2.new(0.5, -6, 0.5, -1)
			l.BackgroundColor3 = Theme.SubText
			l.BorderSizePixel = 0
			l.ZIndex = 49
			l.Parent = b
			table.insert(lines, l)
			registerThemeRef(l, "BackgroundColor3", "SubText")
			Connect(b.MouseEnter, function()
				if Library._confirmOpen then return end
				Tween(b, .2, {BackgroundColor3 = Theme.ElementHover})
				for _, line in ipairs(lines) do Tween(line, .2, {BackgroundColor3 = Theme.Text}) end
			end, window)
			Connect(b.MouseLeave, function()
				Tween(b, .2, {BackgroundColor3 = Theme.Element})
				for _, line in ipairs(lines) do Tween(line, .2, {BackgroundColor3 = Theme.SubText}) end
			end, window)
		end
		Connect(b.InputBegan, function(inp)
			if isPressInput(inp) then
				Library._buttonPressLock = true
				if kind == "close" then
					playCloseBlur(b, overlay, scale, lines, getClosePressedColor(), getCloseTextColor())
				else
					Tween(scale, .08, {Scale = .86}, Enum.EasingStyle.Back, Enum.EasingDirection.In)
					Tween(b, .08, {BackgroundColor3 = Theme.ElementHover})
					for _, line in ipairs(lines) do Tween(line, .08, {BackgroundColor3 = Theme.Text}) end
				end
			end
		end, window)
		Connect(b.InputEnded, function(inp)
			if isPressInput(inp) then
				if not Library._confirmOpen then Library._buttonPressLock = false end
				local hovered = false
				pcall(function() hovered = b:IsHovered() end)
				if kind == "close" then
					Tween(b, .16, {BackgroundColor3 = hovered and getCloseHoverColor() or Theme.Element})
					for _, l in ipairs(lines) do
						Tween(l, .16, {BackgroundColor3 = hovered and getCloseTextColor() or Theme.SubText})
					end
				else
					Tween(b, .16, {BackgroundColor3 = hovered and Theme.ElementHover or Theme.Element})
					for _, l in ipairs(lines) do
						Tween(l, .16, {BackgroundColor3 = hovered and Theme.Text or Theme.SubText})
					end
				end
				if scale and scale.Parent then
					Tween(scale, .14, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end
			end
		end, window)
		return b, {btn = b, lines = lines, overlay = overlay, scale = scale}
	end

	local minimizeBtn, minimizeBtnData = iconButton(-62, "min")
	local closeBtn, closeBtnData = iconButton(-32, "close")
	window._minimizeButton = minimizeBtn
	window._closeButton = closeBtn
	window._minimizeButtonData = minimizeBtnData
	window._closeButtonData = closeBtnData

	--// Theme / lifecycle methods
	function window:ApplyTheme()
		if self._destroyed then return end
		for _, ref in ipairs(themeRefs) do
			if ref.obj and ref.obj.Parent then
				local c = Theme[ref.key]
				if c then pcall(function() ref.obj[ref.prop] = c end) end
			end
		end
		refreshRGBColors()
	end

	function window:Destroy()
		if self._destroyed then return end
		self._destroyed = true
		for _, fn in ipairs(self._extraCleanups or {}) do pcall(fn) end
		self._extraCleanups = {}
		if self._closeConfirmCleanup then pcall(self._closeConfirmCleanup) end
		for _, conn in ipairs(self._connections) do pcall(function() conn:Disconnect() end) end
		self._connections = {}
		self.listeners = {}
		self._themeRefs = {}
		self._tabQueue = {}
		local removeFlags = {}
		for flag, el in pairs(Library._elements) do
			if el.Window == self then removeFlags[#removeFlags + 1] = flag end
		end
		for _, flag in ipairs(removeFlags) do Library._elements[flag] = nil end
		for _, item in ipairs(Library._searchIndex) do
			if item.Window == self then item._removed = true end
		end
		pcall(function() if self._gui then self._gui:Destroy() end end)
		for i, w in ipairs(Library._windows) do
			if w == self then table.remove(Library._windows, i) break end
		end
		if #Library._windows == 0 then Library.Open = false end
	end

	function window:onAccent(fn)
		table.insert(self.listeners, fn)
		fn(self.accent)
	end

	--// [TOPBAR DIVIDER] thick accent line between the header (Title / Subtitle
	--// / Tags) and the tab + element area below it. Same style as the
	--// Paragraph title/content divider: solid, runs edge to edge across the
	--// whole window, follows the window width on resize, and follows the
	--// theme accent (RGB Rainbow included) so it matches the rest of the UI.
	local topDivider = Instance.new("Frame")
	topDivider.Name = "TopbarDivider"
	topDivider.AnchorPoint = Vector2.new(0, 1)
	topDivider.Position = UDim2.new(0, 0, 1, -1)
	topDivider.Size = UDim2.new(1, 0, 0, 3)
	topDivider.BackgroundColor3 = window.accent or Library.Accent
	topDivider.BorderSizePixel = 0
	topDivider.ZIndex = 45
	topDivider.Parent = topbar
	window:onAccent(function(c)
		topDivider.BackgroundColor3 = c
	end)

	function window:SetCloseColor(color, hover, pressed, text)
		if typeof(color) == "Color3" then self.closeColor = color end
		if typeof(hover) == "Color3" then self.closeHoverColor = hover end
		if typeof(pressed) == "Color3" then self.closePressedColor = pressed end
		if typeof(text) == "Color3" then self.closeTextColor = text end
	end

	function window:AddTag(cfg)
		cfg = cfg or {}
		local bg = cfg.Color or window.accent
		local tc = cfg.TextColor or cfg.TextColor3 or contrastOn(bg)
		local holder = Instance.new("Frame")
		holder.Name = "Tag"
		holder.Size = UDim2.new(0, 0, 0, 22)
		holder.AutomaticSize = Enum.AutomaticSize.X
		holder.BackgroundColor3 = bg
		holder.BorderSizePixel = 0
		holder.ZIndex = 47
		holder.Active = false
		holder.Parent = tagRow
		Corner(holder, 99)
		Pad(holder, 0, 8, 0, 10)
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 5)
		lay.VerticalAlignment = Enum.VerticalAlignment.Center
		lay.HorizontalAlignment = Enum.HorizontalAlignment.Left
		lay.Parent = holder
		local icon
		if cfg.Icon then
			icon = makeIcon(holder, cfg.Icon, UDim2.new(0, 12, 0, 12), nil, tc)
			if icon then icon.LayoutOrder = 1; icon.ZIndex = 48 end
		end
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0, 0, 0, 22)
		lbl.AutomaticSize = Enum.AutomaticSize.X
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Text or cfg.Name or cfg.Title or "Tag"
		lbl.TextColor3 = tc
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Center
		lbl.LayoutOrder = 2
		lbl.ZIndex = 48
		lbl.Parent = holder
		if cfg.FollowAccent then
			window:onAccent(function(c)
				holder.BackgroundColor3 = c
				local ntc = cfg.TextColor or cfg.TextColor3 or contrastOn(c)
				lbl.TextColor3 = ntc
				if icon then icon.ImageColor3 = ntc end
			end)
		end
		return holder
	end

	--// Config tags
	do
		local tagCount = 0
		local function addConfigTag(v)
			tagCount += 1
			local index = tagCount
			if type(v) == "string" then v = {Text = v} end
			local bg = v.Color or v.BackgroundColor3
			local followAccent = false
			local iconName = v.Icon
			if not bg then
				if index == 1 then
					bg = Color3.fromRGB(255, 204, 0)
					iconName = iconName or "sparkles"
				elseif index == 2 then
					bg = Color3.fromRGB(46, 230, 110)
					iconName = iconName or "gauge"
				else
					bg = window.accent
					followAccent = true
					iconName = iconName or "badge"
				end
			end
			window:AddTag({
				Text = v.Text or v.Name or v.Title or "Tag",
				Icon = iconName,
				Color = bg,
				TextColor = v.TextColor or v.TextColor3 or contrastOn(bg),
				FollowAccent = followAccent,
			})
		end
		local tagsConfig = config.Tags
		if tagsConfig == nil then
			tagsConfig = {
				{Text = "V5.11.5", Icon = "sparkles", Color = Color3.fromRGB(255, 204, 0), TextColor = Color3.fromRGB(0, 0, 0)},
				{Text = "Quick Bar", Icon = "gauge", Color = Color3.fromRGB(46, 230, 110), TextColor = Color3.fromRGB(0, 0, 0)},
			}
		end
		if tagsConfig ~= false and type(tagsConfig) == "table" then
			if tagsConfig.Text or tagsConfig.Name or tagsConfig.Title then
				addConfigTag(tagsConfig)
			else
				for _, v in ipairs(tagsConfig) do addConfigTag(v) end
			end
		end
	end
end

--// ==========================================================
--// WINDOW LAYOUT (sidebar [6] / search [8][8F] / content /
--// keybind list / drag + resize [2][5])
--// ==========================================================
function Library:_BuildWindowLayout(window, config)
	local gui = window._gui
	local main = window._main
	local topbar = window._topbar
	local registerThemeRef = window._registerThemeRef

	local SIDE_PAD = 8
	local SEARCH_H = 34
	local SIDEBAR_W = 150

	--// [6] Sidebar: search + tab list ONLY. No Ping/FPS here.
	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.Size = UDim2.new(0, SIDEBAR_W, 1, -TOPBAR_H)
	sidebar.Position = UDim2.new(0, 0, 0, TOPBAR_H)
	sidebar.BackgroundColor3 = Theme.Sidebar
	sidebar.BorderSizePixel = 0
	sidebar.ClipsDescendants = true
	sidebar.ZIndex = 41
	sidebar.Parent = main
	Corner(sidebar, 10)
	registerThemeRef(sidebar, "BackgroundColor3", "Sidebar")
	local sideStroke = Stroke(sidebar, Theme.Border, 1.2)
	sideStroke.Transparency = 0.35
	registerThemeRef(sideStroke, "Color", "Border")
	window._sidebar = sidebar

	local searchBar = Instance.new("Frame")
	searchBar.Name = "SearchBar"
	searchBar.Size = UDim2.new(1, -(SIDE_PAD * 2), 0, SEARCH_H)
	searchBar.Position = UDim2.new(0, SIDE_PAD, 0, SIDE_PAD)
	searchBar.BackgroundColor3 = Theme.Element
	searchBar.BackgroundTransparency = 0.08
	searchBar.BorderSizePixel = 0
	searchBar.ZIndex = 43
	searchBar.Parent = sidebar
	Corner(searchBar, 8)
	registerThemeRef(searchBar, "BackgroundColor3", "Element")
	local searchStroke = Stroke(searchBar, Theme.Border, 1.4)
	registerThemeRef(searchStroke, "Color", "Border")
	window._searchBar = searchBar

	local searchIcon = makeIcon(searchBar, "search", UDim2.new(0, 14, 0, 14), UDim2.new(0, 10, 0.5, -7), Theme.SubText)
	if searchIcon then registerThemeRef(searchIcon, "ImageColor3", "SubText") end
	local searchIconOffset = searchIcon and 32 or 12

	local searchInput = Instance.new("TextBox")
	searchInput.Name = "SearchInput"
	searchInput.Size = UDim2.new(1, -(searchIconOffset + 10), 0, 26)
	searchInput.Position = UDim2.new(0, searchIconOffset, 0.5, -13)
	searchInput.BackgroundTransparency = 1
	searchInput.BorderSizePixel = 0
	searchInput.PlaceholderText = "Search..."
	searchInput.PlaceholderColor3 = Theme.SubText
	searchInput.Text = ""
	searchInput.TextColor3 = Theme.Text
	searchInput.TextSize = 12
	searchInput.Font = Enum.Font.GothamMedium
	searchInput.TextXAlignment = Enum.TextXAlignment.Left
	searchInput.TextYAlignment = Enum.TextYAlignment.Center
	searchInput.ClearTextOnFocus = false
	searchInput.TextTruncate = Enum.TextTruncate.AtEnd
	searchInput.ZIndex = 44
	searchInput.Parent = searchBar
	registerThemeRef(searchInput, "TextColor3", "Text")
	registerThemeRef(searchInput, "PlaceholderColor3", "SubText")
	bindAutoShrink(searchInput, 12, 8, window)
	window._searchInput = searchInput

	local tabScroll = Instance.new("ScrollingFrame")
	tabScroll.Name = "TabScroll"
	tabScroll.Size = UDim2.new(1, -(SIDE_PAD * 2), 1, -(SEARCH_H + SIDE_PAD * 2 + 6))
	tabScroll.Position = UDim2.new(0, SIDE_PAD, 0, SEARCH_H + SIDE_PAD + 6)
	tabScroll.BackgroundTransparency = 1
	tabScroll.BorderSizePixel = 0
	tabScroll.ScrollBarThickness = 3
	tabScroll.ScrollBarImageColor3 = window.accent
	tabScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	tabScroll.ScrollingDirection = Enum.ScrollingDirection.Y
	tabScroll.ElasticBehavior = Enum.ElasticBehavior.Always
	tabScroll.ZIndex = 42
	tabScroll.Parent = sidebar
	window._tabScroll = tabScroll
	window:onAccent(function(c) tabScroll.ScrollBarImageColor3 = c end)
	local sideList = Instance.new("UIListLayout")
	sideList.SortOrder = Enum.SortOrder.LayoutOrder
	sideList.Padding = UDim.new(0, 5)
	sideList.Parent = tabScroll
	local sidePad = Instance.new("UIPadding")
	sidePad.PaddingTop = UDim.new(0, 2)
	sidePad.PaddingBottom = UDim.new(0, 14)
	sidePad.PaddingRight = UDim.new(0, 4)
	sidePad.Parent = tabScroll

	--// Content
	local content = Instance.new("ScrollingFrame")
	content.Name = "Content"
	content.Size = UDim2.new(1, -SIDEBAR_W, 1, -TOPBAR_H)
	content.Position = UDim2.new(0, SIDEBAR_W, 0, TOPBAR_H)
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.ScrollBarThickness = 3
	content.ScrollBarImageColor3 = window.accent
	content.AutomaticCanvasSize = Enum.AutomaticSize.Y
	content.CanvasSize = UDim2.new(0, 0, 0, 0)
	content.ZIndex = 41
	content.Parent = main
	window._content = content
	window:onAccent(function(c) content.ScrollBarImageColor3 = c end)

	local container = Instance.new("Frame")
	container.Name = "Container"
	container.Size = UDim2.new(1, -24, 0, 0)
	container.Position = UDim2.new(0, 12, 0, 10)
	container.BackgroundTransparency = 1
	container.AutomaticSize = Enum.AutomaticSize.Y
	container.Parent = content
	window._container = container
	local containerList = Instance.new("UIListLayout")
	containerList.SortOrder = Enum.SortOrder.LayoutOrder
	--// [FX] FIX: UIListLayout.Padding expects UDim, NOT UDim2.
	--// (old code: UDim2.new(0, 8) -> runtime error, window never built)
	containerList.Padding = UDim.new(0, 8)
	containerList.Parent = container
	local containerPad = Instance.new("UIPadding")
	containerPad.PaddingBottom = UDim.new(0, 16)
	containerPad.Parent = container

	--// ==========================================================
	--// [8] SEARCH RESULTS POPUP — SECTIONED BY ELEMENT TYPE
	--// [8F] FIX: parented to MAIN with a STATIC local position
	--// directly BELOW the search bar. It can no longer cover the
	--// input, so you can keep typing / refining the query.
	--// Height is clamped to the window; click-outside closes.
	--// ==========================================================
	do
		local POPUP_X = 4
		local POPUP_Y = TOPBAR_H + SIDE_PAD + SEARCH_H + 4
		local POPUP_W = 240

		local searchResults = Instance.new("ScrollingFrame")
		searchResults.Name = "SearchResults"
		searchResults.Size = UDim2.new(0, POPUP_W, 0, 0)
		searchResults.Position = UDim2.new(0, POPUP_X, 0, POPUP_Y)
		searchResults.BackgroundColor3 = Theme.Element
		searchResults.BackgroundTransparency = 0.02
		searchResults.BorderSizePixel = 0
		searchResults.ScrollBarThickness = 2
		searchResults.ScrollBarImageColor3 = Theme.Border
		searchResults.AutomaticCanvasSize = Enum.AutomaticSize.Y
		searchResults.CanvasSize = UDim2.new(0, 0, 0, 0)
		searchResults.Visible = false
		searchResults.ZIndex = 250
		searchResults.Parent = main
		Corner(searchResults, 8)
		registerThemeRef(searchResults, "BackgroundColor3", "Element")
		local searchResStroke = Stroke(searchResults, Theme.Border, 1.5)
		registerThemeRef(searchResStroke, "Color", "Border")
		Pad(searchResults, 4, 4, 4, 4)
		local searchResultList = Instance.new("UIListLayout")
		searchResultList.SortOrder = Enum.SortOrder.LayoutOrder
		searchResultList.Padding = UDim.new(0, 4)
		searchResultList.Parent = searchResults

		local function popupMaxHeight()
			local mh = main.AbsoluteSize.Y - POPUP_Y - 8
			return math.max(96, mh)
		end

		local function clearSearchResults()
			for _, c in ipairs(searchResults:GetChildren()) do
				if c.Name == "SearchResult" or c.Name == "SearchSection" or c.Name == "EmptyResult" then
					c:Destroy()
				end
			end
		end
		local function closeSearchResults()
			searchResults.Visible = false
			searchResults.Size = UDim2.new(0, POPUP_W, 0, 0)
		end
		window._closeSearchResults = closeSearchResults

		local function pulseFrame(f)
			if not f or not f.Parent or window._destroyed then return end
			local st = Instance.new("UIStroke")
			st.Name = "SearchPulse"
			st.Color = window.accent
			st.Thickness = 2.5
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = f
			Tween(st, .7, {Transparency = 1})
			task.delay(.72, function() if st and st.Parent then st:Destroy() end end)
		end
		local function scrollToFrame(f)
			if not f or not f.Parent or not content.Parent then return end
			task.delay(0.08, function()
				if not f.Parent or not content.Parent then return end
				local targetY = f.AbsolutePosition.Y - content.AbsolutePosition.Y + content.CanvasPosition.Y - 70
				content.CanvasPosition = Vector2.new(0, math.max(0, targetY))
			end)
		end

		--// Section header (e.g. "TOGGLES")
		local function addSectionHeader(titleText, count, order)
			local h = Instance.new("Frame")
			h.Name = "SearchSection"
			h.Size = UDim2.new(1, 0, 0, 18)
			h.BackgroundTransparency = 1
			h.LayoutOrder = order
			h.ZIndex = 251
			h.Parent = searchResults
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(0, 3, 0, 10)
			bar.Position = UDim2.new(0, 2, 0.5, -5)
			bar.BackgroundColor3 = window.accent
			bar.BorderSizePixel = 0
			bar.ZIndex = 252
			bar.Parent = h
			Corner(bar, 2)
			local t = Instance.new("TextLabel")
			t.Size = UDim2.new(1, -40, 1, 0)
			t.Position = UDim2.new(0, 10, 0, 0)
			t.BackgroundTransparency = 1
			t.Text = string.upper(tostring(titleText or ""))
			t.TextColor3 = Theme.SubText
			t.TextSize = 10
			t.Font = Enum.Font.GothamBold
			t.TextXAlignment = Enum.TextXAlignment.Left
			t.TextYAlignment = Enum.TextYAlignment.Center
			t.ZIndex = 252
			t.Parent = h
			local n = Instance.new("TextLabel")
			n.Size = UDim2.new(0, 30, 1, 0)
			n.Position = UDim2.new(1, -32, 0, 0)
			n.BackgroundTransparency = 1
			n.Text = tostring(count or 0)
			n.TextColor3 = window.accent
			n.TextSize = 10
			n.Font = Enum.Font.GothamBold
			n.TextXAlignment = Enum.TextXAlignment.Right
			n.TextYAlignment = Enum.TextYAlignment.Center
			n.ZIndex = 252
			n.Parent = h
		end

		--// Result row: name left, TAB NAME right (type = section)
		local function addSearchResult(item, order)
			local b = Instance.new("TextButton")
			b.Name = "SearchResult"
			b.Size = UDim2.new(1, 0, 0, 30)
			b.BackgroundColor3 = Theme.Element
			b.BackgroundTransparency = 0.18
			b.BorderSizePixel = 0
			b.Text = ""
			b.AutoButtonColor = false
			b.LayoutOrder = order
			b.ZIndex = 251
			b.Parent = searchResults
			Corner(b, 6)
			local nameLabel = Instance.new("TextLabel")
			nameLabel.Name = "Name"
			nameLabel.Size = UDim2.new(1, -92, 1, 0)
			nameLabel.Position = UDim2.new(0, 8, 0, 0)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = item.Name or "Unknown"
			nameLabel.TextColor3 = Theme.Text
			nameLabel.TextSize = 12
			nameLabel.Font = Enum.Font.GothamMedium
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextYAlignment = Enum.TextYAlignment.Center
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.ZIndex = 252
			nameLabel.Parent = b
			local tabLabel = Instance.new("TextLabel")
			tabLabel.Name = "TabName"
			tabLabel.Size = UDim2.new(0, 80, 1, 0)
			tabLabel.Position = UDim2.new(1, -86, 0, 0)
			tabLabel.BackgroundTransparency = 1
			tabLabel.Text = tostring(item.TabName or "?")
			tabLabel.TextColor3 = window.accent
			tabLabel.TextSize = 10
			tabLabel.Font = Enum.Font.GothamBold
			tabLabel.TextXAlignment = Enum.TextXAlignment.Right
			tabLabel.TextYAlignment = Enum.TextYAlignment.Center
			tabLabel.TextTruncate = Enum.TextTruncate.AtEnd
			tabLabel.ZIndex = 252
			tabLabel.Parent = b
			Connect(b.MouseEnter, function()
				Tween(b, .14, {BackgroundTransparency = .08})
			end, window)
			Connect(b.MouseLeave, function() Tween(b, .14, {BackgroundTransparency = .18}) end, window)
			Connect(b.MouseButton1Click, function()
				closeSearchResults()
				pcall(function() searchInput:ReleaseFocus() end)
				if item.Window and item.Window._destroyed then return end
				if item.Tab and item.Tab.Activate then item.Tab:Activate() end
				if item.Frame then
					scrollToFrame(item.Frame)
					pulseFrame(item.Frame)
				end
			end, window)
		end

		local MAX_ITEMS = 14
		local function updateSearchResults()
			clearSearchResults()
			local query = searchInput.Text or ""
			if #query < 1 then closeSearchResults() return end
			local groups = Library:SearchGrouped(query)
			local shown, headers, order = 0, 0, 0
			for _, group in ipairs(groups) do
				if shown >= MAX_ITEMS then break end
				order += 1
				addSectionHeader(group.Title, #group.Items, order)
				headers += 1
				for _, item in ipairs(group.Items) do
					if shown >= MAX_ITEMS then break end
					order += 1
					addSearchResult(item, order)
					shown += 1
				end
			end
			local h
			if shown == 0 then
				local empty = Instance.new("TextLabel")
				empty.Name = "EmptyResult"
				empty.Size = UDim2.new(1, 0, 0, 28)
				empty.BackgroundTransparency = 1
				empty.Text = "No results"
				empty.TextColor3 = Theme.SubText
				empty.TextSize = 12
				empty.Font = Enum.Font.Gotham
				empty.TextXAlignment = Enum.TextXAlignment.Center
				empty.TextYAlignment = Enum.TextYAlignment.Center
				empty.ZIndex = 251
				empty.Parent = searchResults
				h = 36
			else
				local total = headers + shown
				h = headers * 18 + shown * 30 + math.max(0, total - 1) * 4 + 10
			end
			searchResults.Size = UDim2.new(0, POPUP_W, 0, math.min(h, popupMaxHeight()))
			searchResults.Visible = true
		end

		Connect(searchInput:GetPropertyChangedSignal("Text"), updateSearchResults, window)
		Connect(main:GetPropertyChangedSignal("AbsoluteSize"), function()
			if searchResults.Visible then updateSearchResults() end
		end, window)
		Connect(UserInputService.InputBegan, function(inp, gp)
			if gp then return end
			if inp.KeyCode == Enum.KeyCode.Escape then
				closeSearchResults()
				pcall(function() searchInput:ReleaseFocus() end)
				return
			end
			--// [8F] click outside popup & outside search bar -> close
			if searchResults.Visible and isPressInput(inp) then
				local mp = inp.Position
				local p0 = searchResults.AbsolutePosition
				local p1 = p0 + searchResults.AbsoluteSize
				local s0 = searchBar.AbsolutePosition
				local s1 = s0 + searchBar.AbsoluteSize
				local inPopup = mp.X >= p0.X and mp.X <= p1.X and mp.Y >= p0.Y and mp.Y <= p1.Y
				local inBar = mp.X >= s0.X and mp.X <= s1.X and mp.Y >= s0.Y and mp.Y <= s1.Y
				if not inPopup and not inBar then
					closeSearchResults()
				end
			end
		end, window)
	end

	--// ==========================================================
	--// KEYBIND LIST (floating, bottom-right)
	--// ==========================================================
	do
		local kbEnabled = true
		local kbRows = 0
		local KeybindList = Instance.new("Frame")
		KeybindList.Name = "KeybindList"
		KeybindList.AnchorPoint = Vector2.new(1, 1)
		KeybindList.Position = UDim2.new(1, -12, 1, -12)
		KeybindList.Size = UDim2.new(0, 190, 0, 30)
		KeybindList.BackgroundColor3 = Theme.Background
		KeybindList.BackgroundTransparency = 0.1
		KeybindList.BorderSizePixel = 0
		KeybindList.ZIndex = 100
		KeybindList.AutomaticSize = Enum.AutomaticSize.Y
		KeybindList.Visible = false
		KeybindList.Parent = gui
		Corner(KeybindList, 8)
		registerThemeRef(KeybindList, "BackgroundColor3", "Background")
		registerRGB(Stroke(KeybindList, Color3.new(1, 1, 1), 2.2))
		window._keybindList = KeybindList

		local kbIcon = makeIcon(KeybindList, "key", UDim2.new(0, 14, 0, 14), UDim2.new(0, 9, 0, 7), Theme.Text)
		if kbIcon then registerThemeRef(kbIcon, "ImageColor3", "Text") end
		local kbTitle = Instance.new("TextLabel")
		kbTitle.Size = UDim2.new(1, -32, 0, 28)
		kbTitle.Position = UDim2.new(0, 27, 0, 0)
		kbTitle.BackgroundTransparency = 1
		kbTitle.Text = "KEYBINDS"
		kbTitle.TextColor3 = Theme.Text
		kbTitle.TextSize = 10
		kbTitle.Font = Enum.Font.GothamBold
		kbTitle.TextXAlignment = Enum.TextXAlignment.Left
		kbTitle.TextYAlignment = Enum.TextYAlignment.Center
		kbTitle.Parent = KeybindList
		registerThemeRef(kbTitle, "TextColor3", "Text")
		local kbRowsFrame = Instance.new("Frame")
		kbRowsFrame.Size = UDim2.new(1, -12, 0, 0)
		kbRowsFrame.Position = UDim2.new(0, 6, 0, 28)
		kbRowsFrame.BackgroundTransparency = 1
		kbRowsFrame.AutomaticSize = Enum.AutomaticSize.Y
		kbRowsFrame.Parent = KeybindList
		local kbRowList = Instance.new("UIListLayout")
		kbRowList.SortOrder = Enum.SortOrder.LayoutOrder
		kbRowList.Padding = UDim.new(0, 3)
		kbRowList.Parent = kbRowsFrame
		local kbBottomPad = Instance.new("UIPadding")
		kbBottomPad.PaddingBottom = UDim.new(0, 8)
		kbBottomPad.Parent = KeybindList

		local function refreshKbVis()
			KeybindList.Visible = window._windowOpen and kbEnabled and kbRows > 0
		end
		window._refreshKbVis = refreshKbVis

		function window:ToggleKeybindList(state)
			kbEnabled = (state == nil) and not kbEnabled or (state and true or false)
			refreshKbVis()
		end

		function window:AddKeybind(name, keyName)
			kbRows += 1
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, 0, 0, 16)
			row.BackgroundTransparency = 1
			row.Parent = kbRowsFrame
			local KEY_W = 66
			local nLbl = Instance.new("TextLabel")
			nLbl.Size = UDim2.new(1, -(KEY_W + 8), 1, 0)
			nLbl.BackgroundTransparency = 1
			nLbl.Text = name
			nLbl.TextColor3 = Theme.SubText
			nLbl.TextSize = 11
			nLbl.Font = Enum.Font.Gotham
			nLbl.TextXAlignment = Enum.TextXAlignment.Left
			nLbl.TextYAlignment = Enum.TextYAlignment.Center
			nLbl.TextTruncate = Enum.TextTruncate.AtEnd
			nLbl.Parent = row
			registerThemeRef(nLbl, "TextColor3", "SubText")
			local kLbl = Instance.new("TextLabel")
			kLbl.Size = UDim2.new(0, KEY_W, 1, 0)
			kLbl.Position = UDim2.new(1, -KEY_W, 0, 0)
			kLbl.BackgroundTransparency = 1
			kLbl.Text = fitKeyText(keyName, KEY_W, 11, Enum.Font.GothamBold)
			kLbl.TextColor3 = window.accent
			kLbl.TextSize = 11
			kLbl.Font = Enum.Font.GothamBold
			kLbl.TextXAlignment = Enum.TextXAlignment.Right
			kLbl.TextYAlignment = Enum.TextYAlignment.Center
			kLbl.TextTruncate = Enum.TextTruncate.AtEnd
			kLbl.Parent = row
			window:onAccent(function(c) kLbl.TextColor3 = c end)
			refreshKbVis()
			return {
				Set = function(self, k)
					kLbl.Text = fitKeyText(k, KEY_W, 11, Enum.Font.GothamBold)
				end,
			}
		end
	end

	--// ==========================================================
	--// DRAG + RESIZE  [2][5]
	--// ==========================================================
	do
		local resizeHandle = Instance.new("TextButton")
		resizeHandle.Name = "ResizeHandle"
		resizeHandle.Size = UDim2.new(0, 14, 0, 14)
		resizeHandle.Position = UDim2.new(1, -15, 1, -15)
		resizeHandle.BackgroundTransparency = 1
		resizeHandle.Text = ""
		resizeHandle.AutoButtonColor = false
		resizeHandle.ZIndex = 50
		resizeHandle.Parent = main
		for i = 0, 2 do
			local d = Instance.new("Frame")
			d.Size = UDim2.new(0, 2 + i * 4, 0, 2)
			d.AnchorPoint = Vector2.new(1, 1)
			d.Position = UDim2.new(1, -2, 1, -2 - i * 4)
			d.BackgroundColor3 = Theme.SubText
			d.BorderSizePixel = 0
			d.ZIndex = 51
			d.Parent = resizeHandle
			registerThemeRef(d, "BackgroundColor3", "SubText")
		end

		local resizeStart, resizeOrig = nil, nil
		local resizeChanged = false
		local function getInputPosition(inp)
			if inp.UserInputType == Enum.UserInputType.Touch
				or inp.UserInputType == Enum.UserInputType.MouseMovement
				or inp.UserInputType == Enum.UserInputType.MouseButton1 then
				return inp.Position
			end
			return nil
		end
		local function saveMainLayout()
			Library._layout.Main = {
				X = math.floor(window.offset.X),
				Y = math.floor(window.offset.Y),
				W = math.floor(main.Size.X.Offset),
				H = math.floor(main.Size.Y.Offset),
			}
			Library:_markLayoutDirty()
		end
		window._saveMainLayout = saveMainLayout

		Connect(resizeHandle.InputBegan, function(inp)
			if Library.Locked or Library._confirmOpen or Library._buttonPressLock then return end
			if isPressInput(inp) then
				window._resizing = true
				resizeChanged = false
				resizeStart = getInputPosition(inp)
				resizeOrig = main.Size
			end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if Library._confirmOpen or Library._buttonPressLock then window._resizing = false return end
			if window._resizing then
				local pos = getInputPosition(inp)
				if pos and resizeStart then
					local d = pos - resizeStart
					-- [5] clamp range for the bigger window
					main.Size = UDim2.new(
						0, math.clamp(resizeOrig.X.Offset + d.X, 540, 1100),
						0, math.clamp(resizeOrig.Y.Offset + d.Y, 380, 760)
					)
					window._openSize = main.Size
					resizeChanged = true
				end
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if isPressInput(inp) then
				if window._resizing and resizeChanged then saveMainLayout() end
				window._resizing = false
				if not Library._confirmOpen then Library._buttonPressLock = false end
			end
		end, window)

		local dragStart, dragOrig
		local dragChanged = false
		Connect(topbar.InputBegan, function(inp)
			if Library.Locked or Library._confirmOpen or Library._buttonPressLock then return end
			if isPressInput(inp) then
				window._dragging = true
				dragChanged = false
				dragStart = inp.Position
				dragOrig = window.offset
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if isPressInput(inp) then
				if window._dragging and dragChanged then saveMainLayout() end
				window._dragging = false
				if not Library._confirmOpen then Library._buttonPressLock = false end
			end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if Library._confirmOpen or Library._buttonPressLock then window._dragging = false return end
			if window._dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - dragStart
				local vp = workspace.CurrentCamera.ViewportSize
				local x = math.clamp(dragOrig.X + d.X, -(vp.X / 2 - 80), vp.X / 2 - 80)
				local y = math.clamp(dragOrig.Y + d.Y, -(vp.Y / 2 - 60), vp.Y / 2 - 60)
				window.offset = Vector2.new(x, y)
				main.Position = UDim2.new(0.5, x, 0.5, y)
				dragChanged = true
			end
		end, window)
	end

	--// Public tab factory -> implementation below (spans PART 3-4)
	function window:CreateTab(tabName, icon)
		return Library._CreateTabImpl(self, tabName, icon)
	end
end

--// TAB IMPLEMENTATION — FIRST HALF
function Library._CreateTabImpl(window, name, icon)
	local tabScroll = window._tabScroll
	local container = window._container
	local content = window._content
	local registerThemeRef = window._registerThemeRef
	local addTooltip = window._addTooltip

	window._tabOrder += 1

	local btn = Instance.new("TextButton")
	btn.Name = "TabBtn"
	btn.Size = UDim2.new(1, 0, 0, H_TAB)
	btn.BackgroundColor3 = window.accent
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.LayoutOrder = window._tabOrder
	btn.ZIndex = 42
	btn.Parent = tabScroll
	Corner(btn, 7)

	local ind = Instance.new("Frame")
	ind.Size = UDim2.new(0, 3, 0, 16)
	ind.Position = UDim2.new(0, 6, 0.5, -8)
	ind.BackgroundColor3 = window.accent
	ind.BackgroundTransparency = 1
	ind.BorderSizePixel = 0
	ind.ZIndex = 43
	ind.Parent = btn
	Corner(ind, 2)

	local tabIcon = makeIcon(btn, icon, UDim2.new(0, 16, 0, 16), UDim2.new(0, 14, 0.5, -8), Theme.SubText)
	if tabIcon then
		tabIcon.ZIndex = 43
		registerThemeRef(tabIcon, "ImageColor3", "SubText")
	end
	local labelX = tabIcon and 36 or 14
	local tabLbl = Instance.new("TextLabel")
	tabLbl.Size = UDim2.new(1, -(labelX + 8), 1, 0)
	tabLbl.Position = UDim2.new(0, labelX, 0, 0)
	tabLbl.BackgroundTransparency = 1
	tabLbl.Text = name
	tabLbl.Font = Enum.Font.GothamMedium
	tabLbl.TextSize = 13
	tabLbl.TextColor3 = Theme.SubText
	tabLbl.TextXAlignment = Enum.TextXAlignment.Left
	tabLbl.TextYAlignment = Enum.TextYAlignment.Center
	tabLbl.TextTruncate = Enum.TextTruncate.AtEnd
	tabLbl.ZIndex = 43
	tabLbl.Parent = btn
	registerThemeRef(tabLbl, "TextColor3", "SubText")

	local tabContent = Instance.new("Frame")
	tabContent.Name = "TabContent"
	tabContent.Size = UDim2.new(1, 0, 0, 0)
	tabContent.BackgroundTransparency = 1
	tabContent.AutomaticSize = Enum.AutomaticSize.Y
	tabContent.Visible = false
	tabContent.LayoutOrder = btn.LayoutOrder
	tabContent.Parent = container
	local tabList = Instance.new("UIListLayout")
	tabList.SortOrder = Enum.SortOrder.LayoutOrder
	tabList.Padding = UDim.new(0, 8)
	tabList.Parent = tabContent

	local tab = { content = tabContent, btn = btn, ind = ind, window = window, name = name }

	-- [9] queue for the sequential intro
	if not window._introDone and not window._introPlaying then
		btn.Visible = false
		table.insert(window._tabQueue, {btn = btn, content = tabContent, tab = tab})
	end

	local function curAccent() return window.accent end
	local function setActive(on)
		if on then
			Tween(btn, .2, {BackgroundColor3 = curAccent(), BackgroundTransparency = .84})
			Tween(tabLbl, .2, {TextColor3 = Theme.Text})
			Tween(ind, .2, {BackgroundTransparency = 0})
			if tabIcon then Tween(tabIcon, .2, {ImageColor3 = curAccent()}) end
		else
			Tween(btn, .2, {BackgroundTransparency = 1})
			Tween(tabLbl, .2, {TextColor3 = Theme.SubText})
			Tween(ind, .2, {BackgroundTransparency = 1})
			if tabIcon then Tween(tabIcon, .2, {ImageColor3 = Theme.SubText}) end
		end
	end

	function tab:Activate()
		if window.currentTab == tabContent then return end
		if window.currentTab then
			window.currentTab.Visible = false
			if window.currentTabData then window.currentTabData.setActive(false) end
		end
		setActive(true)
		window.currentTab = tabContent
		window.currentTabData = {setActive = setActive}
		content.CanvasPosition = Vector2.new(0, 0)
		if window._introDone then
			tabContent.Visible = true
			revealChildren(tabContent, 0.02)
		else
			-- [9] _PlayIntro reveals this content when its turn comes
			tabContent.Visible = false
		end
	end

	Connect(btn.MouseEnter, function()
		if window.currentTab ~= tabContent then
			Tween(tabLbl, .2, {TextColor3 = Theme.Text})
			Tween(btn, .2, {BackgroundTransparency = .93})
		end
	end, window)
	Connect(btn.MouseLeave, function()
		if window.currentTab ~= tabContent then
			Tween(tabLbl, .2, {TextColor3 = Theme.SubText})
			Tween(btn, .2, {BackgroundColor3 = curAccent(), BackgroundTransparency = 1})
		end
	end, window)
	Connect(btn.MouseButton1Click, function()
		if Library.Locked then return end
		tab:Activate()
	end, window)
	window:onAccent(function(c)
		ind.BackgroundColor3 = c
		if window.currentTab == tabContent then btn.BackgroundColor3 = c end
	end)
	if not window.currentTab then tab:Activate() end

	--// Shared element helpers
	local function elementFrame(h, noLock)
		local f = Instance.new("CanvasGroup")
		f.Size = UDim2.new(1, 0, 0, h)
		f.BackgroundColor3 = Theme.Element
		f.BorderSizePixel = 0
		f.GroupTransparency = 0
		f.Parent = tabContent
		Corner(f, 8)
		registerThemeRef(f, "BackgroundColor3", "Element")
		local s = Stroke(f, Theme.Border, Theme.ElementBorderThickness)
		registerThemeRef(s, "Color", "Border")
		if not noLock then registerLock(f) end
		return f, s
	end
	local function hoverBorder(f, s, colFn)
		Connect(f.MouseEnter, function()
			Tween(f, .18, {BackgroundColor3 = Theme.ElementHover})
			Tween(s, .18, {
				Color = (colFn and colFn()) or window.accent,
				Thickness = Theme.ElementBorderThickness + 0.4,
			})
		end, window)
		Connect(f.MouseLeave, function()
			Tween(f, .18, {BackgroundColor3 = Theme.Element})
			Tween(s, .18, {Color = Theme.Border, Thickness = Theme.ElementBorderThickness})
		end, window)
	end

	--// ---------- SECTION ----------
	function tab:CreateSection(text)
		local holder = Instance.new("CanvasGroup")
		holder.Size = UDim2.new(1, 0, 0, H_SECTION)
		holder.BackgroundTransparency = 1
		holder.GroupTransparency = 0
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
		lbl.Text = tostring(text or ""):upper()
		lbl.TextColor3 = Theme.SubText
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.Parent = holder
		registerThemeRef(lbl, "TextColor3", "SubText")
		window:onAccent(function(c) bar.BackgroundColor3 = c end)
		return holder
	end

	--// ---------- LABEL ----------
	function tab:CreateLabel(text)
		text = tostring(text or "")
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 0, 18)
		lbl.BackgroundTransparency = 1
		lbl.Text = text
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 12
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextWrapped = true
		lbl.Parent = tabContent
		registerThemeRef(lbl, "TextColor3", "Text")
		local obj = { Set = function(self, t) lbl.Text = tostring(t or "") end }
		registerElement(window, tab, name, lbl, { Name = text, Keywords = {"label", "text", "info"} }, "label", obj)
		return obj
	end

	--// ---------- PARAGRAPH ----------
	function tab:CreateParagraph(cfg)
		cfg = cfg or {}
		local function toText(v)
			if type(v) == "table" then return table.concat(v, "\n") end
			return tostring(v or "")
		end
		local titleText = toText(cfg.Title)
		local contentText = toText(cfg.Content)
		local hasTitle = titleText ~= ""
		local hasContent = contentText ~= ""

		local f = Instance.new("CanvasGroup")
		f.Size = UDim2.new(1, 0, 0, 0)
		f.AutomaticSize = Enum.AutomaticSize.Y
		f.BackgroundColor3 = Theme.Element
		f.GroupTransparency = 0
		f.BorderSizePixel = 0
		f.Parent = tabContent
		Corner(f, 8)
		registerThemeRef(f, "BackgroundColor3", "Element")
		local s = Stroke(f, Theme.Border, Theme.ElementBorderThickness)
		registerThemeRef(s, "Color", "Border")
		Pad(f, 12, 12, 12, 12)
		local layout = Instance.new("UIListLayout")
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Parent = f
		local sizeConstraint = Instance.new("UISizeConstraint")
		sizeConstraint.MinSize = Vector2.new(0, 58)
		sizeConstraint.Parent = f

		local titleRow2 = Instance.new("Frame")
		titleRow2.Size = UDim2.new(1, 0, 0, 0)
		titleRow2.AutomaticSize = Enum.AutomaticSize.Y
		titleRow2.BackgroundTransparency = 1
		titleRow2.LayoutOrder = 1
		titleRow2.Parent = f
		local rowLayout = Instance.new("UIListLayout")
		rowLayout.FillDirection = Enum.FillDirection.Horizontal
		rowLayout.SortOrder = Enum.SortOrder.LayoutOrder
		rowLayout.Padding = UDim.new(0, 8)
		rowLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		rowLayout.Parent = titleRow2

		local iconOffset = 0
		if cfg.Icon and cfg.Icon ~= "" then
			local icon = makeIcon(titleRow2, cfg.Icon, UDim2.new(0, 18, 0, 18), nil, window.accent)
			if icon then
				icon.LayoutOrder = 1
				window:onAccent(function(c) if icon.Parent then icon.ImageColor3 = c end end)
				iconOffset = 26
			end
		end
		local titleObj = Instance.new("TextLabel")
		titleObj.Size = UDim2.new(1, -iconOffset, 0, 0)
		titleObj.AutomaticSize = Enum.AutomaticSize.Y
		titleObj.BackgroundTransparency = 1
		titleObj.Text = titleText
		titleObj.TextColor3 = Theme.Text
		titleObj.TextSize = 13
		titleObj.Font = Enum.Font.GothamBold
		titleObj.TextXAlignment = Enum.TextXAlignment.Left
		titleObj.TextYAlignment = Enum.TextYAlignment.Top
		titleObj.TextWrapped = true
		titleObj.LayoutOrder = 2
		titleObj.Visible = hasTitle
		titleObj.Parent = titleRow2
		registerThemeRef(titleObj, "TextColor3", "Text")
		titleRow2.Visible = (iconOffset > 0) or hasTitle

		local titleSpacer = Instance.new("Frame")
		titleSpacer.Name = "TitleSpacer"
		titleSpacer.Size = UDim2.new(1, 0, 0, 10)
		titleSpacer.BackgroundTransparency = 1
		titleSpacer.BorderSizePixel = 0
		titleSpacer.LayoutOrder = 2
		titleSpacer.Visible = hasTitle and hasContent
		titleSpacer.Parent = f
		local divider = Instance.new("Frame")
		divider.Name = "Divider"
		divider.Size = UDim2.new(1, 0, 0, 2)
		divider.BackgroundColor3 = window.accent
		divider.BackgroundTransparency = 0.25
		divider.BorderSizePixel = 0
		divider.LayoutOrder = 3
		divider.Visible = hasTitle and hasContent
		divider.Parent = f
		Corner(divider, 1)
		window:onAccent(function(c)
			if divider.Parent then divider.BackgroundColor3 = c end
		end)
		local dividerSpacer = Instance.new("Frame")
		dividerSpacer.Name = "DividerSpacer"
		dividerSpacer.Size = UDim2.new(1, 0, 0, 10)
		dividerSpacer.BackgroundTransparency = 1
		dividerSpacer.BorderSizePixel = 0
		dividerSpacer.LayoutOrder = 4
		dividerSpacer.Visible = hasTitle and hasContent
		dividerSpacer.Parent = f

		local contentObj = Instance.new("TextLabel")
		contentObj.Size = UDim2.new(1, 0, 0, 0)
		contentObj.AutomaticSize = Enum.AutomaticSize.Y
		contentObj.BackgroundTransparency = 1
		contentObj.Text = contentText
		contentObj.TextColor3 = Theme.SubText
		contentObj.TextSize = 12
		contentObj.Font = Enum.Font.Gotham
		contentObj.TextXAlignment = Enum.TextXAlignment.Left
		contentObj.TextYAlignment = Enum.TextYAlignment.Top
		contentObj.TextWrapped = true
		contentObj.LayoutOrder = 5
		contentObj.Visible = hasContent
		contentObj.Parent = f
		registerThemeRef(contentObj, "TextColor3", "SubText")
		hoverBorder(f, s, function() return window.accent end)

		local para = {}
		function para:Set(newCfg)
			if type(newCfg) == "table" then
				if newCfg.Title ~= nil then
					titleText = toText(newCfg.Title)
					hasTitle = titleText ~= ""
					titleObj.Text = titleText
					titleObj.Visible = hasTitle
					titleRow2.Visible = (iconOffset > 0) or hasTitle
				end
				if newCfg.Content ~= nil then
					contentText = toText(newCfg.Content)
					hasContent = contentText ~= ""
					contentObj.Text = contentText
					contentObj.Visible = hasContent
				end
			else
				contentText = toText(newCfg)
				hasContent = contentText ~= ""
				contentObj.Text = contentText
				contentObj.Visible = hasContent
			end
			local showLine = hasTitle and hasContent
			titleSpacer.Visible = showLine
			divider.Visible = showLine
			dividerSpacer.Visible = showLine
		end
		registerElement(window, tab, name, f, cfg, "paragraph", para)
		return para
	end

	--// ---------- TOGGLE ----------
	function tab:CreateToggle(cfg)
		cfg = cfg or {}
		local col = cfg.Color
		local isLockToggle = (cfg.Flag == "RoNet_Locked")
		local f, s = elementFrame(H_ELEMENT, isLockToggle)
		local hasIcon = makeIcon(f, cfg.Icon)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 56), 1, 0)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Toggle"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")

		local switch = Instance.new("TextButton")
		switch.Size = UDim2.new(0, 40, 0, 20)
		switch.Position = UDim2.new(1, -52, 0.5, -10)
		switch.BackgroundColor3 = Theme.Border
		switch.BorderSizePixel = 0
		switch.Text = ""
		switch.AutoButtonColor = false
		switch.Parent = f
		Corner(switch, 99)
		registerThemeRef(switch, "BackgroundColor3", "Border")
		local circle = Instance.new("Frame")
		circle.Size = UDim2.new(0, 14, 0, 14)
		circle.Position = UDim2.new(0, 3, 0, 3)
		circle.BackgroundColor3 = Theme.SubText
		circle.BorderSizePixel = 0
		circle.Parent = switch
		Corner(circle, 99)
		registerThemeRef(circle, "BackgroundColor3", "SubText")

		local enabled = cfg.Default and true or false
		local function accent() return col or window.accent end
		local function update()
			if enabled then
				Tween(switch, .2, {BackgroundColor3 = accent()})
				Tween(circle, .2, {Position = UDim2.new(1, -17, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1)})
			else
				Tween(switch, .2, {BackgroundColor3 = Theme.Border})
				Tween(circle, .2, {Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = Theme.SubText})
			end
			if cfg.Flag then Library.Flags[cfg.Flag] = enabled end
		end
		update()
		window:onAccent(function() update() end)
		hoverBorder(f, s, accent)
		Connect(switch.MouseButton1Click, function()
			if Library.Locked and not isLockToggle then return end
			enabled = not enabled
			update()
			if cfg.Callback then task.spawn(cfg.Callback, enabled) end
		end, window)
		addTooltip(f, cfg.Tooltip)
		local obj = {
			Set = function(self, v)
				enabled = v and true or false
				update()
				if cfg.Callback then task.spawn(cfg.Callback, enabled) end
			end,
		}
		registerElement(window, tab, name, f, cfg, "toggle", obj)
		return obj
	end

	--// ---------- SLIDER ----------
	function tab:CreateSlider(cfg)
		cfg = cfg or {}
		local min, max = cfg.Min or 0, cfg.Max or 100
		local value = cfg.Default or min
		local col = cfg.Color
		local f, s = elementFrame(H_SLIDER)
		local hasIcon = makeIcon(f, cfg.Icon, UDim2.new(0, 16, 0, 16), UDim2.new(0, 12, 0, 7))
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.6, -lx, 0, 16)
		lbl.Position = UDim2.new(0, lx, 0, 7)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Slider"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")
		--// [SLIDER INPUT] click the value to type an exact number
		local val = Instance.new("TextBox")
		val.Name = "ValueInput"
		val.Size = UDim2.new(0.4, -12, 0, 16)
		val.Position = UDim2.new(0.6, 0, 0, 7)
		val.BackgroundColor3 = Theme.Background
		val.BackgroundTransparency = 1
		val.BorderSizePixel = 0
		val.Text = tostring(value)
		val.PlaceholderText = ""
		val.PlaceholderColor3 = Theme.SubText
		val.TextColor3 = col or window.accent
		val.TextSize = 13
		val.Font = Enum.Font.GothamBold
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.TextYAlignment = Enum.TextYAlignment.Center
		val.ClearTextOnFocus = false
		val.TextEditable = true
		val.TextTruncate = Enum.TextTruncate.AtEnd
		val.Parent = f
		Corner(val, 4)
		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -24, 0, 6)
		track.Position = UDim2.new(0, 12, 0, 30)
		track.BackgroundColor3 = Theme.Border
		track.BorderSizePixel = 0
		track.Parent = f
		Corner(track, 99)
		registerThemeRef(track, "BackgroundColor3", "Border")
		local fill = Instance.new("Frame")
		fill.BackgroundColor3 = col or window.accent
		fill.BorderSizePixel = 0
		fill.Parent = track
		Corner(fill, 99)
		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.BackgroundColor3 = Color3.new(1, 1, 1)
		knob.BorderSizePixel = 0
		knob.Parent = track
		Corner(knob, 99)
		local knobStroke = Stroke(knob, col or window.accent, 2)
		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, -24, 0, 18)
		hit.Position = UDim2.new(0, 12, 0, 24)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.Parent = f
		local step = tonumber(cfg.Step) or 1
		if step <= 0 then step = 1 end
		local function snap(x)
			local n = math.floor((x / step) + 0.5)
			local v = n * step
			return math.floor(v * 1000000 + 0.5) / 1000000
		end
		local editingValue = false
		local function apply(v, fire)
			value = math.clamp(snap(v), min, max)
			local range = math.max(0.0001, max - min)
			local rel = (value - min) / range
			fill.Size = UDim2.new(rel, 0, 1, 0)
			knob.Position = UDim2.new(rel, -6, 0.5, -6)
			if not editingValue then
				if cfg.Format then
					val.Text = cfg.Format(value)
				elseif step < 1 then
					val.Text = string.format("%.2f", value)
				else
					val.Text = tostring(value)
				end
			end
			if cfg.Flag then Library.Flags[cfg.Flag] = value end
			if fire and cfg.Callback then task.spawn(cfg.Callback, value) end
		end
		apply(value, false)
		window:onAccent(function(c)
			if not col then
				val.TextColor3 = c
				fill.BackgroundColor3 = c
				knobStroke.Color = c
			end
		end)
		local sliding = false
		Connect(hit.InputBegan, function(inp)
			if Library.Locked then return end
			if isPressInput(inp) then
				sliding = true
				local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				apply(min + (max - min) * rel, true)
			end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				apply(min + (max - min) * rel, true)
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if isPressInput(inp) then sliding = false end
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)
		--// [SLIDER INPUT] Enter/commit: the typed number is
		--// clamped to Min/Max and snapped to Step
		--// (150 on a 0-100 slider becomes 100)
		Connect(val.Focused, function()
			if Library.Locked then
				pcall(function() val:ReleaseFocus() end)
				return
			end
			editingValue = true
			val.BackgroundTransparency = 0.85
			val.Text = tostring(value)
		end, window)
		Connect(val.FocusLost, function()
			if not editingValue then return end
			editingValue = false
			val.BackgroundTransparency = 1
			local raw = tostring(val.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
			local num = tonumber(raw)
			if num and num == num then
				apply(num, true)
			else
				apply(value, false)
			end
		end, window)

		local obj = { Set = function(self, v) apply(v, true) end }
		registerElement(window, tab, name, f, cfg, "slider", obj)
		return obj
	end

	--// ==========================================================
	--// END OF PART 3/5 — _CreateTabImpl IS STILL OPEN!
	--// PASTE PART 4/5 DIRECTLY BELOW. IT CONTINUES THIS FUNCTION
	--// (Button / Textbox / Input / Dropdown / MultiDropdown /
	--// Keybind / ColorPicker) AND CLOSES IT WITH: return tab end
	--// DO NOT EXECUTE YET.
	--// ==========================================================

	--// ==========================================================
	--// PART 4/5 — TAB IMPLEMENTATION (SECOND HALF)
	--// Continues Library._CreateTabImpl from PART 3.
	--// Paste directly below PART 3. DO NOT execute yet.
	--// ==========================================================

	--// Shared truncation helper for value labels
	local function fitText(textObj, fullText)
		if not textObj or not textObj.Parent then return end
		local w = textObj.AbsoluteSize.X - 2
		if w <= 1 then textObj.Text = "" return end
		textObj.Text = fitKeyText(fullText, w, textObj.TextSize, textObj.Font)
	end

	--// ---------- BUTTON (+ RequireConfirm) ----------
	function tab:CreateButton(cfg)
		cfg = cfg or {}
		local col = cfg.Color
		local f, s = elementFrame(H_ELEMENT)
		local hasIcon = makeIcon(f, cfg.Icon)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 24), 1, 0)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Button"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 20, 1, 0)
		arrow.Position = UDim2.new(1, -28, 0, 0)
		arrow.BackgroundTransparency = 1
		arrow.Text = ">"
		arrow.TextColor3 = col or window.accent
		arrow.TextSize = 18
		arrow.Font = Enum.Font.GothamBold
		arrow.TextYAlignment = Enum.TextYAlignment.Center
		arrow.Parent = f
		window:onAccent(function(c) if not col then arrow.TextColor3 = c end end)
		hoverBorder(f, s, function() return col or window.accent end)

		local click = Instance.new("TextButton")
		click.Size = UDim2.new(1, 0, 1, 0)
		click.BackgroundTransparency = 1
		click.Text = ""
		click.AutoButtonColor = false
		click.ZIndex = 2
		click.Parent = f

		Connect(click.MouseButton1Click, function()
			if Library.Locked then return end
			--// Ripple
			if Library.Effects.Ripple then
				f.ClipsDescendants = true
				local ripple = Instance.new("Frame")
				ripple.Name = "Ripple"
				ripple.AnchorPoint = Vector2.new(0.5, 0.5)
				ripple.Position = UDim2.new(0.5, 0, 0.5, 0)
				ripple.Size = UDim2.new(0, 0, 0, 0)
				ripple.BackgroundColor3 = col or window.accent
				ripple.BackgroundTransparency = 0.55
				ripple.BorderSizePixel = 0
				ripple.ZIndex = (f.ZIndex or 1) + 1
				ripple.Parent = f
				Corner(ripple, 99)
				Tween(ripple, .45, {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1}, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
				task.delay(.46, function() if ripple and ripple.Parent then ripple:Destroy() end end)
			end
			--// Press bounce
			Tween(f, .1, {Size = UDim2.new(1, -6, 0, H_ELEMENT - 2)}, Enum.EasingStyle.Back)
			task.delay(.12, function()
				if f.Parent then Tween(f, .15, {Size = UDim2.new(1, 0, 0, H_ELEMENT)}, Enum.EasingStyle.Back) end
			end)
			--// Confirmation modal (assigned by PART 5)
			if cfg.RequireConfirm and type(window._showActionConfirm) == "function" then
				window._showActionConfirm({
					Title = cfg.ConfirmTitle or ("Confirm: " .. tostring(cfg.Name or cfg.Title or "Action")),
					Content = cfg.ConfirmContent or cfg.ConfirmSubtitle or "Are you sure you want to run this action?",
					Icon = cfg.ConfirmIcon or cfg.Icon or "alert-triangle",
					Cooldown = tonumber(cfg.ConfirmCooldown) or 3,
					YesText = cfg.ConfirmYesText or "YES",
					NoText = cfg.ConfirmNoText or "NO",
					AccentColor = cfg.ConfirmColor or col,
					OnYes = function()
						if cfg.Callback then task.spawn(cfg.Callback) end
					end,
					OnNo = cfg.OnCancel,
				})
				return
			end
			if cfg.Callback then task.spawn(cfg.Callback) end
		end, window)

		addTooltip(f, cfg.Tooltip)
		registerElement(window, tab, name, f, cfg, "button", nil)
		return f
	end

	--// ---------- TEXTBOX  [1] auto-shrink ----------
	function tab:CreateTextbox(cfg)
		cfg = cfg or {}
		local col = cfg.Color
		local f, s = elementFrame(H_ELEMENT)
		local hasIcon = makeIcon(f, cfg.Icon)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 172), 1, 0)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Textbox"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 160, 0, 24)
		box.Position = UDim2.new(1, -172, 0.5, -12)
		box.BackgroundColor3 = Theme.Background
		box.BorderSizePixel = 0
		box.PlaceholderText = cfg.PlaceholderText or cfg.Placeholder or "Type here..."
		box.PlaceholderColor3 = Theme.SubText
		box.Text = cfg.Default or ""
		box.TextColor3 = col or window.accent
		box.TextSize = 12
		box.Font = Enum.Font.Gotham
		box.ClearTextOnFocus = false
		box.TextEditable = not Library.Locked
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextYAlignment = Enum.TextYAlignment.Center
		-- [1] final guard: never let glyphs spill outside the box
		box.TextTruncate = Enum.TextTruncate.AtEnd
		box.Parent = f
		Corner(box, 6)
		registerThemeRef(box, "BackgroundColor3", "Background")
		registerThemeRef(box, "PlaceholderColor3", "SubText")
		local boxStroke = Stroke(box, Theme.Border, 1)
		registerThemeRef(boxStroke, "Color", "Border")
		Pad(box, 0, 8, 0, 8)
		-- [1] shrink font 12 -> 8 while the text is wider than the box
		bindAutoShrink(box, 12, 8, window)

		if cfg.Flag then Library.Flags[cfg.Flag] = box.Text end
		window:onAccent(function(c) if not col then box.TextColor3 = c end end)
		Connect(box:GetPropertyChangedSignal("Text"), function()
			if Library.Locked then return end
			if cfg.Flag then Library.Flags[cfg.Flag] = box.Text end
			if cfg.Callback then task.spawn(cfg.Callback, box.Text) end
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)

		local obj = {
			Set = function(self, t) box.Text = tostring(t or "") end,
			Get = function() return box.Text end,
		}
		registerElement(window, tab, name, f, cfg, "textbox", obj)
		return obj
	end

	--// ---------- INPUT  [1] auto-shrink ----------
	function tab:CreateInput(cfg)
		cfg = cfg or {}
		local col = cfg.Color
		local value = cfg.CurrentValue or cfg.Default or ""
		local f, s = elementFrame(H_ELEMENT)
		local hasIcon = makeIcon(f, cfg.Icon)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 172), 1, 0)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Input"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")

		local box = Instance.new("TextBox")
		box.Size = UDim2.new(0, 160, 0, 24)
		box.Position = UDim2.new(1, -172, 0.5, -12)
		box.BackgroundColor3 = Theme.Background
		box.BorderSizePixel = 0
		box.PlaceholderText = cfg.PlaceholderText or cfg.Placeholder or "Input here..."
		box.PlaceholderColor3 = Theme.SubText
		box.Text = value
		box.TextColor3 = col or window.accent
		box.TextSize = 12
		box.Font = Enum.Font.Gotham
		box.ClearTextOnFocus = false
		box.TextEditable = not Library.Locked
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.TextYAlignment = Enum.TextYAlignment.Center
		box.TextTruncate = Enum.TextTruncate.AtEnd
		box.Parent = f
		Corner(box, 6)
		registerThemeRef(box, "BackgroundColor3", "Background")
		registerThemeRef(box, "PlaceholderColor3", "SubText")
		local boxStroke = Stroke(box, Theme.Border, 1)
		registerThemeRef(boxStroke, "Color", "Border")
		Pad(box, 0, 8, 0, 8)
		bindAutoShrink(box, 12, 8, window)

		if cfg.Flag then Library.Flags[cfg.Flag] = value end
		local suppress = false
		window:onAccent(function(c) if not col then box.TextColor3 = c end end)
		Connect(box:GetPropertyChangedSignal("Text"), function()
			if suppress or Library.Locked then return end
			value = box.Text
			if cfg.Flag then Library.Flags[cfg.Flag] = value end
			if cfg.Callback then task.spawn(cfg.Callback, value) end
		end, window)
		Connect(box.FocusLost, function()
			if cfg.RemoveTextAfterFocusLost then
				suppress = true
				box.Text = ""
				suppress = false
			end
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)

		local obj = {
			Set = function(self, t)
				value = tostring(t or "")
				box.Text = value
				if cfg.Flag then Library.Flags[cfg.Flag] = value end
			end,
			Get = function() return value end,
		}
		registerElement(window, tab, name, f, cfg, "input", obj)
		return obj
	end

	--// ---------- DROPDOWN ----------
	function tab:CreateDropdown(cfg)
		cfg = cfg or {}
		local options = cfg.Options or {}
		local col = cfg.Color
		local headerH = H_ELEMENT
		local gap = 4
		local SEARCH_H = 28
		local listH, openH = 0, 0
		local f, s = elementFrame(headerH)
		f.ClipsDescendants = true

		local hasIcon = makeIcon(f, cfg.Icon, UDim2.new(0, 16, 0, 16), UDim2.new(0, 12, 0, 11), Theme.SubText)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "SubText") end
		local lx = hasIcon and 34 or 12

		local nameFull = cfg.Name or cfg.Title or "Dropdown"
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.5, -lx - 10, 0, headerH)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = ""
		lbl.TextColor3 = Theme.SubText
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "SubText")

		local valueFull = tostring(cfg.Default or (options[1] or "..."))
		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0.5, -40, 0, headerH)
		val.Position = UDim2.new(0.5, 6, 0, 0)
		val.BackgroundTransparency = 1
		val.Text = ""
		val.TextColor3 = Theme.Text
		val.TextSize = 13
		val.Font = Enum.Font.GothamMedium
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.TextYAlignment = Enum.TextYAlignment.Center
		val.TextTruncate = Enum.TextTruncate.AtEnd
		val.Parent = f
		registerThemeRef(val, "TextColor3", "Text")

		local function refreshLbl() fitText(lbl, nameFull) end
		local function refreshVal() fitText(val, valueFull) end
		task.spawn(function() task.wait(); refreshLbl(); refreshVal() end)
		Connect(lbl:GetPropertyChangedSignal("AbsoluteSize"), refreshLbl, window)
		Connect(val:GetPropertyChangedSignal("AbsoluteSize"), refreshVal, window)
		if cfg.Flag then Library.Flags[cfg.Flag] = valueFull end

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 16, 0, 16)
		arrow.Position = UDim2.new(1, -26, 0, 11)
		arrow.BackgroundTransparency = 1
		arrow.Text = ">"
		arrow.TextColor3 = Theme.SubText
		arrow.TextSize = 16
		arrow.Font = Enum.Font.GothamBold
		arrow.Rotation = 90
		arrow.Parent = f
		registerThemeRef(arrow, "TextColor3", "SubText")

		local list = Instance.new("ScrollingFrame")
		list.Size = UDim2.new(1, -12, 0, 0)
		list.Position = UDim2.new(0, 6, 0, headerH + gap)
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
		local optionRecords = {}

		local function computeHeights(visibleCount)
			listH = math.min(visibleCount * 30 + SEARCH_H, 168)
			openH = headerH + gap + listH + 6
		end
		computeHeights(#options)

		--// [SEARCH] filter box on top of the option list
		local searchRow = Instance.new("Frame")
		searchRow.Name = "SearchRow"
		searchRow.Size = UDim2.new(1, 0, 0, 24)
		searchRow.BackgroundColor3 = Theme.Background
		searchRow.BackgroundTransparency = 0.25
		searchRow.BorderSizePixel = 0
		searchRow.LayoutOrder = -1
		searchRow.Parent = list
		Corner(searchRow, 5)
		registerThemeRef(searchRow, "BackgroundColor3", "Background")
		local searchIco = makeIcon(searchRow, "search", UDim2.new(0, 12, 0, 12), UDim2.new(0, 7, 0.5, -6), Theme.SubText)
		if searchIco then registerThemeRef(searchIco, "ImageColor3", "SubText") end
		local searchBox = Instance.new("TextBox")
		searchBox.Name = "OptionSearch"
		searchBox.Size = UDim2.new(1, -28, 1, 0)
		searchBox.Position = UDim2.new(0, 25, 0, 0)
		searchBox.BackgroundTransparency = 1
		searchBox.PlaceholderText = "Search options..."
		searchBox.PlaceholderColor3 = Theme.SubText
		searchBox.Text = ""
		searchBox.TextColor3 = Theme.Text
		searchBox.TextSize = 11
		searchBox.Font = Enum.Font.Gotham
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.TextYAlignment = Enum.TextYAlignment.Center
		searchBox.ClearTextOnFocus = false
		searchBox.TextTruncate = Enum.TextTruncate.AtEnd
		searchBox.Parent = searchRow
		registerThemeRef(searchBox, "TextColor3", "Text")
		registerThemeRef(searchBox, "PlaceholderColor3", "SubText")

		local noResult = Instance.new("TextLabel")
		noResult.Name = "NoResult"
		noResult.Size = UDim2.new(1, 0, 0, 22)
		noResult.BackgroundTransparency = 1
		noResult.Text = "No matching options"
		noResult.TextColor3 = Theme.SubText
		noResult.TextSize = 11
		noResult.Font = Enum.Font.Gotham
		noResult.TextXAlignment = Enum.TextXAlignment.Center
		noResult.TextYAlignment = Enum.TextYAlignment.Center
		noResult.LayoutOrder = 9999
		noResult.Visible = false
		noResult.Parent = list
		registerThemeRef(noResult, "TextColor3", "SubText")

		local function toggleOpen()
			isOpen = not isOpen
			if isOpen then
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, openH)})
				Tween(list, .3, {Size = UDim2.new(1, -12, 0, listH)})
				Tween(arrow, .3, {Rotation = -90, TextColor3 = col or window.accent})
			else
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, headerH)})
				Tween(list, .3, {Size = UDim2.new(1, -12, 0, 0)})
				Tween(arrow, .3, {Rotation = 90, TextColor3 = Theme.SubText})
				if searchBox.Text ~= "" then searchBox.Text = "" end
			end
		end

		local function applySearch()
			local q = string.lower(tostring(searchBox.Text or "")):gsub("^%s+", ""):gsub("%s+$", "")
			local visibleCount = 0
			for _, rec in ipairs(optionRecords) do
				local match = (q == "") or (string.find(string.lower(rec.text), q, 1, true) ~= nil)
				if rec.btn.Parent then rec.btn.Visible = match end
				if match then visibleCount += 1 end
			end
			noResult.Visible = (visibleCount == 0)
			computeHeights(math.max(visibleCount, 1))
			if isOpen then
				Tween(f, .25, {Size = UDim2.new(1, 0, 0, openH)})
				Tween(list, .25, {Size = UDim2.new(1, -12, 0, listH)})
			end
		end
		Connect(searchBox:GetPropertyChangedSignal("Text"), applySearch, window)
		local function setValue(t)
			valueFull = tostring(t or "")
			refreshVal()
			if cfg.Flag then Library.Flags[cfg.Flag] = valueFull end
		end
		local function addOption(opt)
			opt = tostring(opt or "")
			local o = Instance.new("TextButton")
			o.Size = UDim2.new(1, 0, 0, 28)
			o.BackgroundColor3 = Color3.new(1, 1, 1)
			o.BackgroundTransparency = 1
			o.BorderSizePixel = 0
			o.Text = opt
			o.TextColor3 = Theme.SubText
			o.TextSize = 12
			o.Font = Enum.Font.Gotham
			o.TextXAlignment = Enum.TextXAlignment.Left
			o.TextYAlignment = Enum.TextYAlignment.Center
			o.TextTruncate = Enum.TextTruncate.AtEnd
			o.AutoButtonColor = false
			o.LayoutOrder = #optionRecords + 1
			o.Parent = list
			Corner(o, 5)
			Pad(o, 0, 8, 0, 8)
			Connect(o.MouseEnter, function()
				Tween(o, .15, {BackgroundTransparency = .85, BackgroundColor3 = col or window.accent, TextColor3 = Theme.Text})
			end, window)
			Connect(o.MouseLeave, function()
				Tween(o, .15, {BackgroundTransparency = 1, TextColor3 = Theme.SubText})
			end, window)
			Connect(o.MouseButton1Click, function()
				if Library.Locked then return end
				setValue(opt)
				toggleOpen()
				if cfg.Callback then task.spawn(cfg.Callback, opt) end
			end, window)
			optionRecords[#optionRecords + 1] = {btn = o, text = opt}
		end
		for _, opt in ipairs(options) do addOption(opt) end

		local head = Instance.new("TextButton")
		head.Size = UDim2.new(1, 0, 0, headerH)
		head.BackgroundTransparency = 1
		head.Text = ""
		head.AutoButtonColor = false
		head.Parent = f
		Connect(head.MouseButton1Click, function()
			if Library.Locked then return end
			toggleOpen()
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)

		local obj = {
			Refresh = function(self, newOpts)
				for _, rec in ipairs(optionRecords) do
					if rec.btn and rec.btn.Parent then rec.btn:Destroy() end
				end
				optionRecords = {}
				options = newOpts or {}
				if searchBox.Text ~= "" then searchBox.Text = "" end
				computeHeights(#options)
				for _, opt in ipairs(options) do addOption(opt) end
				noResult.Visible = false
				refreshVal()
				if isOpen then
					Tween(f, .25, {Size = UDim2.new(1, 0, 0, openH)})
					Tween(list, .25, {Size = UDim2.new(1, -12, 0, listH)})
				end
			end,
			Set = function(self, t)
				setValue(t)
				if cfg.Callback then task.spawn(cfg.Callback, valueFull) end
			end,
			Get = function() return valueFull end,
		}
		registerElement(window, tab, name, f, cfg, "dropdown", obj)
		return obj
	end

	--// ---------- MULTI DROPDOWN ----------
	function tab:CreateMultiDropdown(cfg)
		cfg = cfg or {}
		local options = {}
		for _, v in ipairs(cfg.Options or {}) do table.insert(options, tostring(v)) end
		local col = cfg.Color
		local headerH = H_ELEMENT
		local gap = 4
		local actionH = 30
		local optH = 30
		local maxList = 180
		local SEARCH_H = 26
		local selected, selectedMap = {}, {}

		local function initSelected(def)
			selected = {}
			selectedMap = {}
			if type(def) == "table" then
				for _, v in ipairs(def) do
					local sv = tostring(v)
					if not selectedMap[sv] then selectedMap[sv] = true; table.insert(selected, sv) end
				end
			elseif type(def) == "string" and def ~= "" then
				for part in def:gmatch("[^,]+") do
					local sv = part:gsub("^%s*(.-)%s*$", "%1")
					if sv ~= "" and not selectedMap[sv] then selectedMap[sv] = true; table.insert(selected, sv) end
				end
			end
		end
		initSelected(cfg.Default)

		local listH = math.min(#options * optH + actionH + SEARCH_H, maxList)
		local openH = headerH + gap + listH + 6
		local f, s = elementFrame(headerH)
		f.ClipsDescendants = true
		local hasIcon = makeIcon(f, cfg.Icon, UDim2.new(0, 16, 0, 16), UDim2.new(0, 12, 0, 11), Theme.SubText)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "SubText") end
		local lx = hasIcon and 34 or 12

		local nameFull = cfg.Name or cfg.Title or "Multi Select"
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.5, -lx - 10, 0, headerH)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = ""
		lbl.TextColor3 = Theme.SubText
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "SubText")

		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0.5, -40, 0, headerH)
		val.Position = UDim2.new(0.5, 6, 0, 0)
		val.BackgroundTransparency = 1
		val.Text = ""
		val.TextColor3 = Theme.Text
		val.TextSize = 13
		val.Font = Enum.Font.GothamMedium
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.TextYAlignment = Enum.TextYAlignment.Center
		val.TextTruncate = Enum.TextTruncate.AtEnd
		val.Parent = f
		registerThemeRef(val, "TextColor3", "Text")

		local function formatValue()
			if cfg.Format then return tostring(cfg.Format(selected)) end
			local n = #selected
			if n == 0 then return cfg.Placeholder or "None"
			elseif n == 1 then return selected[1]
			else return n .. " selected" end
		end
		local function refreshLbl() fitText(lbl, nameFull) end
		local function refreshVal() fitText(val, formatValue()) end
		task.spawn(function() task.wait(); refreshLbl(); refreshVal() end)
		Connect(lbl:GetPropertyChangedSignal("AbsoluteSize"), refreshLbl, window)
		Connect(val:GetPropertyChangedSignal("AbsoluteSize"), refreshVal, window)
		if cfg.Flag then Library.Flags[cfg.Flag] = table.clone(selected) end

		local arrow = Instance.new("TextLabel")
		arrow.Size = UDim2.new(0, 16, 0, 16)
		arrow.Position = UDim2.new(1, -26, 0, 11)
		arrow.BackgroundTransparency = 1
		arrow.Text = ">"
		arrow.TextColor3 = Theme.SubText
		arrow.TextSize = 16
		arrow.Font = Enum.Font.GothamBold
		arrow.Rotation = 90
		arrow.Parent = f
		registerThemeRef(arrow, "TextColor3", "SubText")

		local list = Instance.new("ScrollingFrame")
		list.Size = UDim2.new(1, -12, 0, 0)
		list.Position = UDim2.new(0, 6, 0, headerH + gap)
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

		local actionBar = Instance.new("Frame")
		actionBar.Size = UDim2.new(1, 0, 0, actionH - 4)
		actionBar.BackgroundTransparency = 1
		actionBar.BorderSizePixel = 0
		actionBar.LayoutOrder = 0
		actionBar.Parent = list
		local actionLayout = Instance.new("UIListLayout")
		actionLayout.FillDirection = Enum.FillDirection.Horizontal
		actionLayout.SortOrder = Enum.SortOrder.LayoutOrder
		actionLayout.Padding = UDim.new(0, 6)
		actionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		actionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
		actionLayout.Parent = actionBar

		local function actionButton(text, order, fn)
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0.5, -3, 1, -4)
			b.BackgroundColor3 = Theme.ElementHover
			b.BackgroundTransparency = 0.25
			b.BorderSizePixel = 0
			b.Text = text
			b.TextColor3 = Theme.SubText
			b.TextSize = 11
			b.Font = Enum.Font.GothamBold
			b.AutoButtonColor = false
			b.LayoutOrder = order
			b.Parent = actionBar
			Corner(b, 5)
			Connect(b.MouseEnter, function() Tween(b, .14, {BackgroundTransparency = 0, TextColor3 = Theme.Text}) end, window)
			Connect(b.MouseLeave, function() Tween(b, .14, {BackgroundTransparency = 0.25, TextColor3 = Theme.SubText}) end, window)
			Connect(b.MouseButton1Click, fn, window)
			return b
		end

		local optionRows = {}
		local optionOrder = {}
		local function refreshRowVisual(opt)
			local row = optionRows[opt]
			if not row then return end
			local isOn = selectedMap[opt] == true
			local ac = col or window.accent
			if isOn then
				Tween(row.box, .15, {BackgroundColor3 = ac})
				row.box.BackgroundTransparency = 0
				row.check.ImageTransparency = 0
				row.check.ImageColor3 = contrastOn(ac)
				Tween(row.lbl, .15, {TextColor3 = Theme.Text})
				Tween(row.row, .15, {BackgroundTransparency = 0.9})
			else
				Tween(row.box, .15, {BackgroundColor3 = Color3.fromRGB(0, 0, 0)})
				row.box.BackgroundTransparency = 0.4
				row.check.ImageTransparency = 1
				Tween(row.lbl, .15, {TextColor3 = Theme.SubText})
				Tween(row.row, .15, {BackgroundTransparency = 1})
			end
		end
		local function refreshAllVisuals()
			for opt in pairs(optionRows) do refreshRowVisual(opt) end
			refreshVal()
		end
		local function commit(fire)
			if cfg.Flag then Library.Flags[cfg.Flag] = table.clone(selected) end
			refreshVal()
			if fire and cfg.Callback and not Library._loading then
				task.spawn(cfg.Callback, table.clone(selected))
			end
		end
		local function toggleOption(opt)
			opt = tostring(opt)
			if selectedMap[opt] then
				selectedMap[opt] = nil
				for i = #selected, 1, -1 do
					if selected[i] == opt then table.remove(selected, i) break end
				end
			else
				selectedMap[opt] = true
				table.insert(selected, opt)
			end
			refreshRowVisual(opt)
			commit(true)
		end
		actionButton("Select All", 1, function()
			if Library.Locked then return end
			selected = {}
			selectedMap = {}
			for _, opt in ipairs(options) do selectedMap[opt] = true; table.insert(selected, opt) end
			refreshAllVisuals()
			commit(true)
		end)
		actionButton("Clear All", 2, function()
			if Library.Locked then return end
			selected = {}
			selectedMap = {}
			refreshAllVisuals()
			commit(true)
		end)

		local function addOption(opt, order)
			opt = tostring(opt or "")
			local row = Instance.new("TextButton")
			row.Size = UDim2.new(1, 0, 0, optH)
			row.BackgroundColor3 = Color3.new(1, 1, 1)
			row.BackgroundTransparency = 1
			row.BorderSizePixel = 0
			row.Text = ""
			row.AutoButtonColor = false
			row.LayoutOrder = order
			row.Parent = list
			Corner(row, 5)
			Pad(row, 0, 8, 0, 8)
			local box = Instance.new("Frame")
			box.AnchorPoint = Vector2.new(0, 0.5)
			box.Size = UDim2.new(0, 16, 0, 16)
			box.Position = UDim2.new(0, 0, 0.5, 0)
			box.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			box.BackgroundTransparency = 0.4
			box.BorderSizePixel = 0
			box.Parent = row
			Corner(box, 4)
			Stroke(box, Theme.Border, 1.2)
			local check = Instance.new("ImageLabel")
			check.AnchorPoint = Vector2.new(0.5, 0.5)
			check.Size = UDim2.new(0, 12, 0, 12)
			check.Position = UDim2.new(0.5, 0, 0.5, 0)
			check.BackgroundTransparency = 1
			check.ImageTransparency = 1
			check.ImageColor3 = Color3.fromRGB(255, 255, 255)
			check.Parent = box
			setIcon(check, "check")
			local lblOpt = Instance.new("TextLabel")
			lblOpt.Size = UDim2.new(1, -28, 1, 0)
			lblOpt.Position = UDim2.new(0, 24, 0, 0)
			lblOpt.BackgroundTransparency = 1
			lblOpt.Text = opt
			lblOpt.TextColor3 = Theme.SubText
			lblOpt.TextSize = 12
			lblOpt.Font = Enum.Font.Gotham
			lblOpt.TextXAlignment = Enum.TextXAlignment.Left
			lblOpt.TextYAlignment = Enum.TextYAlignment.Center
			lblOpt.TextTruncate = Enum.TextTruncate.AtEnd
			lblOpt.Parent = row
			Connect(row.MouseEnter, function()
				if not selectedMap[opt] then Tween(row, .14, {BackgroundTransparency = 0.9}) end
			end, window)
			Connect(row.MouseLeave, function()
				if not selectedMap[opt] then Tween(row, .14, {BackgroundTransparency = 1}) end
			end, window)
			Connect(row.MouseButton1Click, function()
				if Library.Locked then return end
				toggleOption(opt)
			end, window)
			optionRows[opt] = {row = row, box = box, check = check, lbl = lblOpt}
			optionOrder[#optionOrder + 1] = opt
			refreshRowVisual(opt)
		end
		for i, opt in ipairs(options) do addOption(opt, i) end

		local isOpen = false

		--// [SEARCH] filter box on top of the option list
		local searchRow = Instance.new("Frame")
		searchRow.Name = "SearchRow"
		searchRow.Size = UDim2.new(1, 0, 0, 22)
		searchRow.BackgroundColor3 = Theme.Background
		searchRow.BackgroundTransparency = 0.25
		searchRow.BorderSizePixel = 0
		searchRow.LayoutOrder = -1
		searchRow.Parent = list
		Corner(searchRow, 5)
		registerThemeRef(searchRow, "BackgroundColor3", "Background")
		local searchIco = makeIcon(searchRow, "search", UDim2.new(0, 12, 0, 12), UDim2.new(0, 7, 0.5, -6), Theme.SubText)
		if searchIco then registerThemeRef(searchIco, "ImageColor3", "SubText") end
		local searchBox = Instance.new("TextBox")
		searchBox.Name = "OptionSearch"
		searchBox.Size = UDim2.new(1, -28, 1, 0)
		searchBox.Position = UDim2.new(0, 25, 0, 0)
		searchBox.BackgroundTransparency = 1
		searchBox.PlaceholderText = "Search options..."
		searchBox.PlaceholderColor3 = Theme.SubText
		searchBox.Text = ""
		searchBox.TextColor3 = Theme.Text
		searchBox.TextSize = 11
		searchBox.Font = Enum.Font.Gotham
		searchBox.TextXAlignment = Enum.TextXAlignment.Left
		searchBox.TextYAlignment = Enum.TextYAlignment.Center
		searchBox.ClearTextOnFocus = false
		searchBox.TextTruncate = Enum.TextTruncate.AtEnd
		searchBox.Parent = searchRow
		registerThemeRef(searchBox, "TextColor3", "Text")
		registerThemeRef(searchBox, "PlaceholderColor3", "SubText")

		local noResult = Instance.new("TextLabel")
		noResult.Name = "NoResult"
		noResult.Size = UDim2.new(1, 0, 0, 20)
		noResult.BackgroundTransparency = 1
		noResult.Text = "No matching options"
		noResult.TextColor3 = Theme.SubText
		noResult.TextSize = 11
		noResult.Font = Enum.Font.Gotham
		noResult.TextXAlignment = Enum.TextXAlignment.Center
		noResult.TextYAlignment = Enum.TextYAlignment.Center
		noResult.LayoutOrder = 9999
		noResult.Visible = false
		noResult.Parent = list
		registerThemeRef(noResult, "TextColor3", "SubText")

		local visibleCount = #options
		local function applySearch()
			local q = string.lower(tostring(searchBox.Text or "")):gsub("^%s+", ""):gsub("%s+$", "")
			local count = 0
			for _, opt in ipairs(optionOrder) do
				local rec = optionRows[opt]
				if rec and rec.row and rec.row.Parent then
					local match = (q == "") or (string.find(string.lower(opt), q, 1, true) ~= nil)
					rec.row.Visible = match
					if match then count += 1 end
				end
			end
			noResult.Visible = (count == 0 and #optionOrder > 0)
			visibleCount = count
			listH = math.min(math.max(count, 1) * optH + actionH + SEARCH_H, maxList)
			openH = headerH + gap + listH + 6
			if isOpen then
				Tween(f, .25, {Size = UDim2.new(1, 0, 0, openH)})
				Tween(list, .25, {Size = UDim2.new(1, -12, 0, listH)})
			end
		end
		Connect(searchBox:GetPropertyChangedSignal("Text"), applySearch, window)

		local function toggleOpen()
			isOpen = not isOpen
			if isOpen then
				listH = math.min(math.max(visibleCount, 1) * optH + actionH + SEARCH_H, maxList)
				openH = headerH + gap + listH + 6
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, openH)})
				Tween(list, .3, {Size = UDim2.new(1, -12, 0, listH)})
				Tween(arrow, .3, {Rotation = -90, TextColor3 = col or window.accent})
			else
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, headerH)})
				Tween(list, .3, {Size = UDim2.new(1, -12, 0, 0)})
				Tween(arrow, .3, {Rotation = 90, TextColor3 = Theme.SubText})
				if searchBox.Text ~= "" then searchBox.Text = "" end
			end
		end
		local head = Instance.new("TextButton")
		head.Size = UDim2.new(1, 0, 0, headerH)
		head.BackgroundTransparency = 1
		head.Text = ""
		head.AutoButtonColor = false
		head.Parent = f
		Connect(head.MouseButton1Click, function()
			if Library.Locked then return end
			toggleOpen()
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)
		window:onAccent(function() refreshAllVisuals() end)

		local obj = {
			Refresh = function(self, newOpts)
				for _, c in ipairs(list:GetChildren()) do
					if c:IsA("TextButton") then c:Destroy() end
				end
				optionRows = {}
				optionOrder = {}
				options = {}
				for _, v in ipairs(newOpts or {}) do table.insert(options, tostring(v)) end
				local newMap = {}
				for _, opt in ipairs(options) do newMap[opt] = true end
				local newArr = {}
				for _, opt in ipairs(selected) do
					if newMap[opt] then table.insert(newArr, opt) end
				end
				selected = newArr
				selectedMap = {}
				for _, opt in ipairs(selected) do selectedMap[opt] = true end
				for i, opt in ipairs(options) do addOption(opt, i) end
				if searchBox.Text ~= "" then searchBox.Text = "" end
				noResult.Visible = false
				visibleCount = #options
				refreshAllVisuals()
				if isOpen then
					listH = math.min(#options * optH + actionH + SEARCH_H, maxList)
					openH = headerH + gap + listH + 6
					Tween(f, .25, {Size = UDim2.new(1, 0, 0, openH)})
					Tween(list, .25, {Size = UDim2.new(1, -12, 0, listH)})
				end
			end,
			Set = function(self, t)
				initSelected(t)
				refreshAllVisuals()
				commit(true)
			end,
			Get = function() return table.clone(selected) end,
			GetString = function(self, sep)
				local s = sep
				if type(s) ~= "string" then
					if type(self) == "string" then s = self else s = ", " end
				end
				return table.concat(selected, s)
			end,
			Count = function() return #selected end,
		}
		registerElement(window, tab, name, f, cfg, "multidropdown", obj)
		return obj
	end

	--// ---------- KEYBIND ----------
	function tab:CreateKeybind(cfg)
		cfg = cfg or {}
		local col = cfg.Color
		local f, s = elementFrame(H_ELEMENT)
		local hasIcon = makeIcon(f, cfg.Icon)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "Text") end
		local lx = hasIcon and 34 or 12

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 100), 1, 0)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = cfg.Name or cfg.Title or "Keybind"
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")

		local badge = Instance.new("TextButton")
		badge.Size = UDim2.new(0, 88, 0, 22)
		badge.Position = UDim2.new(1, -100, 0.5, -11)
		badge.BackgroundColor3 = Theme.Background
		badge.BorderSizePixel = 0
		badge.TextColor3 = col or window.accent
		badge.TextSize = 11
		badge.Font = Enum.Font.GothamBold
		badge.AutoButtonColor = false
		badge.TextTruncate = Enum.TextTruncate.AtEnd
		badge.Parent = f
		Corner(badge, 5)
		registerThemeRef(badge, "BackgroundColor3", "Background")
		local badgeStroke = Stroke(badge, Theme.Border, 1)
		registerThemeRef(badgeStroke, "Color", "Border")

		local current = cfg.CurrentKeybind or cfg.Default or Enum.KeyCode.Unknown
		if type(current) == "string" then current = Enum.KeyCode[current] or Enum.KeyCode.Unknown end
		local hold = cfg.HoldToInteract or false
		local binding, holding = false, false
		badge.Text = (current ~= Enum.KeyCode.Unknown) and current.Name or "None"
		if cfg.Flag then Library.Flags[cfg.Flag] = current.Name end
		local kbRow = window:AddKeybind(cfg.Name or cfg.Title or "Keybind", (current ~= Enum.KeyCode.Unknown) and current.Name or "None")

		local function setKey(k)
			current = k
			badge.Text = (current ~= Enum.KeyCode.Unknown) and current.Name or "None"
			kbRow:Set((current ~= Enum.KeyCode.Unknown) and current.Name or "None")
			if cfg.Flag then Library.Flags[cfg.Flag] = current.Name end
		end
		window:onAccent(function(c) if not col and not binding then badge.TextColor3 = c end end)
		Connect(badge.MouseButton1Click, function()
			if Library.Locked then return end
			binding = true
			badge.Text = "..."
			badge.TextColor3 = col or window.accent
		end, window)
		Connect(UserInputService.InputBegan, function(inp, gp)
			if gp then return end
			if binding and inp.UserInputType == Enum.UserInputType.Keyboard then
				if inp.KeyCode == Enum.KeyCode.Escape then
					binding = false
					badge.Text = (current ~= Enum.KeyCode.Unknown) and current.Name or "None"
					badge.TextColor3 = col or window.accent
					return
				end
				binding = false
				setKey(inp.KeyCode)
				badge.TextColor3 = col or window.accent
				if cfg.Callback then task.spawn(cfg.Callback, current) end
			elseif not binding and current ~= Enum.KeyCode.Unknown and inp.KeyCode == current then
				if Library.Locked then return end
				if hold then
					holding = true
					if cfg.Callback then task.spawn(cfg.Callback, true) end
				else
					if cfg.Callback then task.spawn(cfg.Callback, current) end
				end
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if holding and inp.KeyCode == current then
				holding = false
				if cfg.Callback then task.spawn(cfg.Callback, false) end
			end
		end, window)
		hoverBorder(f, s, function() return col or window.accent end)
		addTooltip(f, cfg.Tooltip)

		local obj = {
			SetKey = function(self, k)
				if type(k) == "string" then k = Enum.KeyCode[k] or Enum.KeyCode.Unknown end
				if typeof(k) == "EnumItem" and k.EnumType == Enum.KeyCode then setKey(k) end
			end,
			GetKey = function() return current end,
		}
		registerElement(window, tab, name, f, cfg, "keybind", obj)
		return obj
	end

	--// ---------- COLOR PICKER  [4] + DIVIDER + COPY BUTTONS ----------
	function tab:CreateColorPicker(cfg)
		cfg = cfg or {}
		local startCol = (typeof(cfg.Default) == "Color3" and cfg.Default) or Color3.fromRGB(255, 80, 80)
		local h0, s0, v0 = startCol:ToHSV()
		local hue, sat, val = h0, s0, v0
		local col = Color3.fromHSV(hue, sat, val)

		local f, s = elementFrame(H_ELEMENT)
		f.ClipsDescendants = true
		local hasIcon = makeIcon(f, cfg.Icon, UDim2.new(0, 16, 0, 16), UDim2.new(0, 12, 0, 11), Theme.SubText)
		if hasIcon then registerThemeRef(hasIcon, "ImageColor3", "SubText") end
		local lx = hasIcon and 34 or 12

		local nameFull = cfg.Name or cfg.Title or "Color Picker"
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -(lx + 78), 0, H_ELEMENT)
		lbl.Position = UDim2.new(0, lx, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = ""
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 13
		lbl.Font = Enum.Font.Gotham
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.TextTruncate = Enum.TextTruncate.AtEnd
		lbl.Parent = f
		registerThemeRef(lbl, "TextColor3", "Text")
		local function refreshLbl() fitText(lbl, nameFull) end
		task.spawn(function() task.wait(); refreshLbl() end)
		Connect(lbl:GetPropertyChangedSignal("AbsoluteSize"), refreshLbl, window)

		local swatch = Instance.new("TextButton")
		swatch.Size = UDim2.new(0, 42, 0, 20)
		swatch.Position = UDim2.new(1, -54, 0, 9)
		swatch.BackgroundColor3 = col
		swatch.BorderSizePixel = 0
		swatch.Text = ""
		swatch.AutoButtonColor = false
		swatch.Parent = f
		Corner(swatch, 5)
		Stroke(swatch, Color3.new(1, 1, 1), 1).Transparency = .75

		--// Layout metrics
		--// header -> SV pad -> hue bar -> preset grid
		--// -> DIVIDER -> [RGB][HEX] -> [COPY RGB][COPY HEX]
		local padTop = H_ELEMENT + 6
		local svH = 84
		local hueH = 12
		local gridCell, gridPad, gridCols = 20, 4, 6
		local presets = {
			Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 120, 60), Color3.fromRGB(255, 170, 50),
			Color3.fromRGB(255, 215, 60), Color3.fromRGB(220, 240, 60), Color3.fromRGB(150, 235, 70),
			Color3.fromRGB(80, 230, 110), Color3.fromRGB(50, 225, 160), Color3.fromRGB(50, 220, 210),
			Color3.fromRGB(60, 180, 240), Color3.fromRGB(70, 130, 255), Color3.fromRGB(110, 90, 255),
			Color3.fromRGB(150, 80, 255), Color3.fromRGB(190, 80, 250), Color3.fromRGB(230, 80, 220),
			Color3.fromRGB(255, 80, 170), Color3.fromRGB(255, 90, 130), Color3.fromRGB(255, 255, 255),
			Color3.fromRGB(200, 200, 210), Color3.fromRGB(150, 150, 160), Color3.fromRGB(110, 110, 120),
			Color3.fromRGB(70, 70, 80), Color3.fromRGB(40, 40, 48), Color3.fromRGB(15, 15, 20),
		}
		local gridRows = math.ceil(#presets / gridCols)
		local gridH = gridRows * (gridCell + gridPad) - gridPad
		local hueY = padTop + svH + 6
		local gridY = hueY + hueH + 6
		local dividerY = gridY + gridH + 8
		local codeY = dividerY + 9
		local codeH = 34
		local copyY = codeY + codeH + 6
		local copyH = 24
		local openH = copyY + copyH + 8

		--// Saturation / Value pad
		local svPad = Instance.new("Frame")
		svPad.Size = UDim2.new(1, -16, 0, svH)
		svPad.Position = UDim2.new(0, 8, 0, padTop)
		svPad.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		svPad.BorderSizePixel = 0
		svPad.Parent = f
		Corner(svPad, 6)
		local satLayer = Instance.new("Frame")
		satLayer.Size = UDim2.new(1, 0, 1, 0)
		satLayer.BackgroundColor3 = Color3.new(1, 1, 1)
		satLayer.BorderSizePixel = 0
		satLayer.Parent = svPad
		local satGrad = Instance.new("UIGradient")
		satGrad.Color = ColorSequence.new(Color3.new(1, 1, 1))
		satGrad.Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1),
		}
		satGrad.Rotation = 0
		satGrad.Parent = satLayer
		local valLayer = Instance.new("Frame")
		valLayer.Size = UDim2.new(1, 0, 1, 0)
		valLayer.BackgroundColor3 = Color3.new(0, 0, 0)
		valLayer.BorderSizePixel = 0
		valLayer.Parent = satLayer
		local valGrad = Instance.new("UIGradient")
		valGrad.Color = ColorSequence.new(Color3.new(0, 0, 0))
		valGrad.Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0),
		}
		valGrad.Rotation = 90
		valGrad.Parent = valLayer
		local svPointer = Instance.new("Frame")
		svPointer.AnchorPoint = Vector2.new(0.5, 0.5)
		svPointer.Size = UDim2.new(0, 12, 0, 12)
		svPointer.Position = UDim2.new(sat, 0, 1 - val, 0)
		svPointer.BackgroundColor3 = Color3.new(1, 1, 1)
		svPointer.BorderSizePixel = 0
		svPointer.ZIndex = 2
		svPointer.Parent = valLayer
		Corner(svPointer, 99)
		Stroke(svPointer, Color3.new(0, 0, 0), 1.5)

		--// Hue bar
		local hueBar = Instance.new("Frame")
		hueBar.Size = UDim2.new(1, -16, 0, hueH)
		hueBar.Position = UDim2.new(0, 8, 0, hueY)
		hueBar.BackgroundColor3 = Color3.new(1, 1, 1)
		hueBar.BorderSizePixel = 0
		hueBar.Parent = f
		Corner(hueBar, 99)
		local hueGrad = Instance.new("UIGradient")
		hueGrad.Color = ColorSequence.new{
			ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(0.16, Color3.fromRGB(255, 150, 0)),
			ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 120)),
			ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 200, 255)),
			ColorSequenceKeypoint.new(0.66, Color3.fromRGB(80, 80, 255)),
			ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 200)),
			ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
		}
		hueGrad.Rotation = 0
		hueGrad.Parent = hueBar
		local huePointer = Instance.new("Frame")
		huePointer.AnchorPoint = Vector2.new(0.5, 0.5)
		huePointer.Size = UDim2.new(0, 10, 0, hueH + 4)
		huePointer.Position = UDim2.new(hue, 0, 0.5, 0)
		huePointer.BackgroundColor3 = Color3.new(1, 1, 1)
		huePointer.BorderSizePixel = 0
		huePointer.ZIndex = 2
		huePointer.Parent = hueBar
		Corner(huePointer, 99)

		--// Preset grid
		local gridFrame = Instance.new("Frame")
		gridFrame.Size = UDim2.new(1, -16, 0, gridH)
		gridFrame.Position = UDim2.new(0, 8, 0, gridY)
		gridFrame.BackgroundTransparency = 1
		gridFrame.BorderSizePixel = 0
		gridFrame.Parent = f
		local grid = Instance.new("UIGridLayout")
		grid.CellSize = UDim2.new(0, gridCell, 0, gridCell)
		grid.CellPadding = UDim2.new(0, gridPad, 0, gridPad)
		grid.SortOrder = Enum.SortOrder.LayoutOrder
		grid.Parent = gridFrame

		--// ======================================================
		--// [NEW] DIVIDER — separates presets from the code section
		--// ======================================================
		do
			local divider = Instance.new("Frame")
			divider.Name = "PickerDivider"
			divider.Size = UDim2.new(1, -16, 0, 2)
			divider.Position = UDim2.new(0, 8, 0, dividerY)
			divider.BackgroundColor3 = window.accent
			divider.BackgroundTransparency = 0.35
			divider.BorderSizePixel = 0
			divider.Parent = f
			Corner(divider, 99)
			local dg = Instance.new("UIGradient")
			dg.Transparency = NumberSequence.new{
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.12, 0),
				NumberSequenceKeypoint.new(0.88, 0),
				NumberSequenceKeypoint.new(1, 1),
			}
			dg.Parent = divider
			window:onAccent(function(c)
				if divider.Parent then divider.BackgroundColor3 = c end
			end)
		end

		--// ======================================================
		--// [4] RGB + HEX CODE BOXES (live while dragging, editable)
		--// ======================================================
		local rgbBox, hexBox
		do
			local function makeCodeBox(scaleX, posX, caption, placeholder)
				local holder = Instance.new("Frame")
				holder.Size = UDim2.new(scaleX, -11, 0, codeH)
				holder.Position = UDim2.new(posX, posX == 0 and 8 or 3, 0, codeY)
				holder.BackgroundTransparency = 1
				holder.BorderSizePixel = 0
				holder.Parent = f
				local cap = Instance.new("TextLabel")
				cap.Size = UDim2.new(1, 0, 0, 10)
				cap.BackgroundTransparency = 1
				cap.Text = caption
				cap.TextColor3 = Theme.SubText
				cap.TextSize = 9
				cap.Font = Enum.Font.GothamBold
				cap.TextXAlignment = Enum.TextXAlignment.Left
				cap.TextYAlignment = Enum.TextYAlignment.Center
				cap.Parent = holder
				registerThemeRef(cap, "TextColor3", "SubText")
				local b = Instance.new("TextBox")
				b.Size = UDim2.new(1, 0, 0, 22)
				b.Position = UDim2.new(0, 0, 0, 12)
				b.BackgroundColor3 = Theme.Background
				b.BorderSizePixel = 0
				b.PlaceholderText = placeholder
				b.PlaceholderColor3 = Theme.SubText
				b.Text = ""
				b.TextColor3 = Theme.Text
				b.TextSize = 11
				b.Font = Enum.Font.GothamMedium
				b.ClearTextOnFocus = false
				b.TextXAlignment = Enum.TextXAlignment.Left
				b.TextYAlignment = Enum.TextYAlignment.Center
				b.TextTruncate = Enum.TextTruncate.AtEnd
				b.Parent = holder
				Corner(b, 5)
				registerThemeRef(b, "BackgroundColor3", "Background")
				registerThemeRef(b, "TextColor3", "Text")
				registerThemeRef(b, "PlaceholderColor3", "SubText")
				local st = Stroke(b, Theme.Border, 1)
				registerThemeRef(st, "Color", "Border")
				Pad(b, 0, 6, 0, 6)
				bindAutoShrink(b, 11, 8, window)
				return b
			end
			rgbBox = makeCodeBox(0.5, 0, "RGB", "rgb(255, 80, 80)")
			hexBox = makeCodeBox(0.5, 0.5, "HEX", "#ff5050")
		end

		--// Color -> text helpers (shared by boxes + copy buttons)
		local function colToRGB()
			return math.clamp(math.floor(col.R * 255 + 0.5), 0, 255),
				math.clamp(math.floor(col.G * 255 + 0.5), 0, 255),
				math.clamp(math.floor(col.B * 255 + 0.5), 0, 255)
		end
		local function rgbString()
			local r, g, b = colToRGB()
			return string.format("rgb(%d, %d, %d)", r, g, b)
		end
		local function hexString()
			local r, g, b = colToRGB()
			return string.format("#%02x%02x%02x", r, g, b)
		end
		local function refreshCodeTexts()
			if rgbBox and rgbBox.Parent and not rgbBox:IsFocused() then
				rgbBox.Text = rgbString()
			end
			if hexBox and hexBox.Parent and not hexBox:IsFocused() then
				hexBox.Text = hexString()
			end
		end

		--// ======================================================
		--// [NEW] COPY RGB / COPY HEX BUTTONS
		--// ======================================================
		do
			local function makeCopyButton(scaleX, posX, label, shortName, getFn)
				local b = Instance.new("TextButton")
				b.Name = "Copy" .. shortName
				b.Size = UDim2.new(scaleX, -11, 0, copyH)
				b.Position = UDim2.new(posX, posX == 0 and 8 or 3, 0, copyY)
				b.BackgroundColor3 = Theme.Background
				b.BorderSizePixel = 0
				b.Text = ""
				b.AutoButtonColor = false
				b.Parent = f
				Corner(b, 5)
				registerThemeRef(b, "BackgroundColor3", "Background")
				local st = Stroke(b, Theme.Border, 1)
				registerThemeRef(st, "Color", "Border")
				local ic = makeIcon(b, "copy", UDim2.new(0, 12, 0, 12), UDim2.new(0, 8, 0.5, -6), window.accent)
				if ic then
					window:onAccent(function(c) if ic.Parent then ic.ImageColor3 = c end end)
				end
				local tl = Instance.new("TextLabel")
				tl.Size = UDim2.new(1, -26, 1, 0)
				tl.Position = UDim2.new(0, 24, 0, 0)
				tl.BackgroundTransparency = 1
				tl.Text = label
				tl.TextColor3 = Theme.Text
				tl.TextSize = 10
				tl.Font = Enum.Font.GothamBold
				tl.TextXAlignment = Enum.TextXAlignment.Center
				tl.TextYAlignment = Enum.TextYAlignment.Center
				tl.TextTruncate = Enum.TextTruncate.AtEnd
				tl.Parent = b
				registerThemeRef(tl, "TextColor3", "Text")

				local busy = false
				Connect(b.MouseEnter, function()
					Tween(b, .15, {BackgroundColor3 = Theme.ElementHover})
					Tween(st, .15, {Color = window.accent})
				end, window)
				Connect(b.MouseLeave, function()
					Tween(b, .15, {BackgroundColor3 = Theme.Background})
					Tween(st, .15, {Color = Theme.Border})
				end, window)
				Connect(b.MouseButton1Click, function()
					if Library.Locked or busy then return end
					busy = true
					local txt = getFn()
					local ok = copyToClipboard(txt)
					tl.Text = ok and "COPIED!" or "FAILED"
					Library:Notify(
						ok and (shortName .. " copied: " .. txt) or "Clipboard is not available in this executor",
						3, "Color Picker", ok and "check-circle" or "x-circle"
					)
					task.delay(1.2, function()
						if tl.Parent then tl.Text = label end
						busy = false
					end)
				end, window)
				return b
			end
			makeCopyButton(0.5, 0, "COPY RGB", "RGB", rgbString)
			makeCopyButton(0.5, 0.5, "COPY HEX", "HEX", hexString)
		end

		local isOpen = false
		local function applyVisuals(fire)
			col = Color3.fromHSV(hue, sat, val)
			svPad.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
			svPointer.Position = UDim2.new(sat, 0, 1 - val, 0)
			huePointer.Position = UDim2.new(hue, 0, 0.5, 0)
			swatch.BackgroundColor3 = col
			refreshCodeTexts()
			if cfg.Flag then Library.Flags[cfg.Flag] = col end
			if fire and cfg.Callback and not Library._loading then
				task.spawn(cfg.Callback, col)
			end
		end
		applyVisuals(false)

		local function setColorFrom(c, fire)
			local hh, ss, vv = c:ToHSV()
			hue, sat, val = hh, ss, vv
			applyVisuals(fire)
		end
		local function parseRGB(text)
			local r, g, b = tostring(text or ""):match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
			if not r then return nil end
			return Color3.fromRGB(
				math.clamp(tonumber(r) or 0, 0, 255),
				math.clamp(tonumber(g) or 0, 0, 255),
				math.clamp(tonumber(b) or 0, 0, 255)
			)
		end
		local function parseHex(text)
			local h = tostring(text or ""):gsub("[#%s]", "")
			if #h == 3 then
				h = h:sub(1, 1):rep(2) .. h:sub(2, 2):rep(2) .. h:sub(3, 3):rep(2)
			end
			if #h ~= 6 or h:match("[^%x]") then return nil end
			return Color3.fromRGB(
				tonumber(h:sub(1, 2), 16),
				tonumber(h:sub(3, 4), 16),
				tonumber(h:sub(5, 6), 16)
			)
		end
		Connect(rgbBox.FocusLost, function()
			if Library.Locked then refreshCodeTexts() return end
			local c = parseRGB(rgbBox.Text)
			if c then setColorFrom(c, true) else refreshCodeTexts() end
		end, window)
		Connect(hexBox.FocusLost, function()
			if Library.Locked then refreshCodeTexts() return end
			local c = parseHex(hexBox.Text)
			if c then setColorFrom(c, true) else refreshCodeTexts() end
		end, window)

		local function togglePicker()
			if Library.Locked then return end
			isOpen = not isOpen
			if isOpen then
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, openH)})
			else
				Tween(f, .3, {Size = UDim2.new(1, 0, 0, H_ELEMENT)})
			end
		end

		--// SV drag
		local dragSV = false
		local function svFromInput(inp)
			local abs, sz = svPad.AbsolutePosition, svPad.AbsoluteSize
			if sz.X < 1 or sz.Y < 1 then return end
			sat = math.clamp((inp.Position.X - abs.X) / sz.X, 0, 1)
			val = 1 - math.clamp((inp.Position.Y - abs.Y) / sz.Y, 0, 1)
			applyVisuals(false)
		end
		Connect(svPad.InputBegan, function(inp)
			if not isOpen or Library.Locked then return end
			if isPressInput(inp) then dragSV = true; svFromInput(inp) end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if dragSV and isOpen then
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					svFromInput(inp)
				end
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if dragSV and isPressInput(inp) then dragSV = false; applyVisuals(true) end
		end, window)

		--// Hue drag
		local dragHue = false
		local function hueFromInput(inp)
			local abs, sz = hueBar.AbsolutePosition, hueBar.AbsoluteSize
			if sz.X < 1 then return end
			hue = math.clamp((inp.Position.X - abs.X) / sz.X, 0, 1)
			applyVisuals(false)
		end
		Connect(hueBar.InputBegan, function(inp)
			if not isOpen or Library.Locked then return end
			if isPressInput(inp) then dragHue = true; hueFromInput(inp) end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if dragHue and isOpen then
				if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
					hueFromInput(inp)
				end
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if dragHue and isPressInput(inp) then dragHue = false; applyVisuals(true) end
		end, window)

		--// Preset clicks
		for i, pc in ipairs(presets) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(0, gridCell, 0, gridCell)
			b.BackgroundColor3 = pc
			b.BorderSizePixel = 0
			b.Text = ""
			b.AutoButtonColor = false
			b.LayoutOrder = i
			b.Parent = gridFrame
			Corner(b, 5)
			Connect(b.MouseButton1Click, function()
				if Library.Locked then return end
				setColorFrom(pc, true)
			end, window)
		end

		Connect(swatch.MouseButton1Click, togglePicker, window)
		hoverBorder(f, s, function() return col end)
		addTooltip(f, cfg.Tooltip)

		local obj = {
			Set = function(self, c)
				if typeof(c) ~= "Color3" then return end
				setColorFrom(c, true)
			end,
			Get = function() return col end,
			GetRGB = function() return colToRGB() end,
			GetHex = function() return hexString() end,
			GetRGBString = function() return rgbString() end,
			CopyRGB = function() return copyToClipboard(rgbString()) end,
			CopyHex = function() return copyToClipboard(hexString()) end,
		}
		registerElement(window, tab, name, f, cfg, "colorpicker", obj)
		return obj
	end

	return tab
end



--// ==========================================================
--// MODAL PARTICLE BACKGROUND (self-cleanup)
--// ==========================================================
local function spawnModalParticles(host, window)
	if not host then return end
	host.ClipsDescendants = true
	local dots, crystals = {}, {}
	for _ = 1, 18 do
		local size = math.random(2, 5)
		local nx, ny = math.random(), math.random()
		local d = Instance.new("Frame")
		d.AnchorPoint = Vector2.new(0.5, 0.5)
		d.Size = UDim2.new(0, size, 0, size)
		d.Position = UDim2.new(nx, 0, ny, 0)
		d.BackgroundColor3 = Library.Accent
		d.BackgroundTransparency = math.random(40, 75) / 100
		d.BorderSizePixel = 0
		d.ZIndex = host.ZIndex + 1
		d.Active = false
		d.Parent = host
		Corner(d, 99)
		table.insert(dots, {f = d, nx = nx, ny = ny, vx = (math.random() - 0.5) * 12, vy = (math.random() - 0.5) * 12, phase = math.random() * 6.28, speed = 0.8 + math.random()})
	end
	for _ = 1, 8 do
		local size = math.random(5, 10)
		local nx, ny = math.random(), math.random()
		local c = Instance.new("Frame")
		c.AnchorPoint = Vector2.new(0.5, 0.5)
		c.Size = UDim2.new(0, size, 0, size)
		c.Position = UDim2.new(nx, 0, ny, 0)
		c.BackgroundColor3 = Color3.new(1, 1, 1)
		c.BackgroundTransparency = math.random(35, 60) / 100
		c.BorderSizePixel = 0
		c.Rotation = 45
		c.ZIndex = host.ZIndex + 1
		c.Active = false
		c.Parent = host
		Corner(c, 2)
		registerRGB(c)
		table.insert(crystals, {f = c, nx = nx, ny = ny, vx = (math.random() - 0.5) * 8, vy = (math.random() - 0.5) * 8 - 3, rot = 45, spin = (math.random() - 0.5) * 20, phase = math.random() * 6.28, speed = 0.6 + math.random() * 0.8})
	end
	local colorAcc = 0
	Connect(RunService.RenderStepped, function(dt)
		if not host or not host.Parent then return end
		dt = math.min(tonumber(dt) or 0.016, 0.05)
		local sz = host.AbsoluteSize
		if sz.X <= 2 or sz.Y <= 2 then return end
		local t = os.clock()
		colorAcc += dt
		local updateColor = colorAcc >= 0.1
		if updateColor then colorAcc = 0 end
		for _, d in ipairs(dots) do
			if d.f and d.f.Parent then
				d.nx += (d.vx * dt) / sz.X
				d.ny += (d.vy * dt) / sz.Y
				if d.nx < -0.05 then d.nx = 1.05 elseif d.nx > 1.05 then d.nx = -0.05 end
				if d.ny < -0.05 then d.ny = 1.05 elseif d.ny > 1.05 then d.ny = -0.05 end
				d.f.Position = UDim2.new(d.nx, 0, d.ny, 0)
				local pulse = 0.5 + 0.5 * math.sin(t * d.speed + d.phase)
				d.f.BackgroundTransparency = math.clamp(0.5 - pulse * 0.25, 0.1, 0.85)
				if updateColor then
					d.f.BackgroundColor3 = ThemeManager.Mode == "RGB Rainbow" and currentRainbowColor(d.phase / 6.28) or Library.Accent
				end
			end
		end
		for _, c in ipairs(crystals) do
			if c.f and c.f.Parent then
				c.nx += (c.vx * dt) / sz.X
				c.ny += (c.vy * dt) / sz.Y
				c.rot += c.spin * dt
				if c.nx < -0.05 then c.nx = 1.05 elseif c.nx > 1.05 then c.nx = -0.05 end
				if c.ny < -0.05 then c.ny = 1.05 elseif c.ny > 1.05 then c.ny = -0.05 end
				c.f.Position = UDim2.new(c.nx, 0, c.ny, 0)
				c.f.Rotation = c.rot
				local pulse = 0.5 + 0.5 * math.sin(t * c.speed + c.phase)
				c.f.BackgroundTransparency = math.clamp(0.4 - pulse * 0.2, 0.15, 0.75)
			end
		end
	end, window)
end

--// ==========================================================
--// GENERIC ACTION CONFIRM  -> window._showActionConfirm
--// ==========================================================
local function buildActionConfirm(window)
	window._showActionConfirm = function(cfg)
		cfg = cfg or {}
		if window._destroyed then return end
		if Library._actionOpen or Library._confirmOpen then return end
		Library._actionOpen = true
		Library._confirmOpen = true
		Library._buttonPressLock = true
		window._dragging = false
		window._resizing = false

		local main = window._main
		local hostParent = cfg.Host or main
		local accentColor = (typeof(cfg.AccentColor) == "Color3" and cfg.AccentColor) or window._getCloseColor()
		local hoverColor = (typeof(cfg.HoverColor) == "Color3" and cfg.HoverColor) or accentColor:Lerp(Color3.new(1, 1, 1), 0.18)
		local pressColor = (typeof(cfg.PressColor) == "Color3" and cfg.PressColor) or accentColor:Lerp(Color3.new(0, 0, 0), 0.3)
		local textColor = (typeof(cfg.TextColor) == "Color3" and cfg.TextColor) or contrastOn(accentColor)
		local cooldown = math.max(0, math.floor(tonumber(cfg.Cooldown) or 3))

		local blocker = Instance.new("Frame")
		blocker.Name = "ActionBlocker"
		blocker.Size = UDim2.new(1, 0, 1, 0)
		blocker.BackgroundColor3 = Color3.new(0, 0, 0)
		blocker.BackgroundTransparency = 0.35
		blocker.BorderSizePixel = 0
		blocker.ZIndex = 9998
		blocker.Active = true
		blocker.Parent = hostParent

		local modal = Instance.new("Frame")
		modal.Name = "ActionModal"
		modal.AnchorPoint = Vector2.new(0.5, 0.5)
		modal.Position = UDim2.new(0.5, 0, 0.5, 0)
		modal.Size = UDim2.new(0, 360, 0, 210)
		modal.BackgroundColor3 = Theme.ConfirmBackground
		modal.BackgroundTransparency = 0.18
		modal.BorderSizePixel = 0
		modal.ClipsDescendants = true
		modal.ZIndex = 9999
		modal.Parent = hostParent
		Corner(modal, 12)
		local modalStroke = Stroke(modal, accentColor, 1.6)
		modalStroke.Transparency = 0.45
		if not cfg.FixedColor then registerRGB(modalStroke) end
		spawnModalParticles(modal, window)
		local modalScale = Instance.new("UIScale")
		modalScale.Scale = 0.88
		modalScale.Parent = modal
		Tween(modalScale, .22, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		Tween(modal, .18, {BackgroundTransparency = 0})
		Tween(modalStroke, .22, {Transparency = 0.18})
		Tween(blocker, .22, {BackgroundTransparency = 0.55})

		local header = Instance.new("Frame")
		header.Size = UDim2.new(1, -28, 0, 40)
		header.Position = UDim2.new(0, 14, 0, 14)
		header.BackgroundTransparency = 1
		header.ZIndex = 10000
		header.Parent = modal
		local headerLayout = Instance.new("UIListLayout")
		headerLayout.FillDirection = Enum.FillDirection.Horizontal
		headerLayout.SortOrder = Enum.SortOrder.LayoutOrder
		headerLayout.Padding = UDim.new(0, 10)
		headerLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		headerLayout.Parent = header
		local headIcon = Instance.new("ImageLabel")
		headIcon.Size = UDim2.new(0, 22, 0, 22)
		headIcon.BackgroundTransparency = 1
		headIcon.ImageColor3 = accentColor
		headIcon.LayoutOrder = 1
		headIcon.ZIndex = 10001
		headIcon.Parent = header
		setIcon(headIcon, cfg.Icon or "alert-triangle")
		local cTitle = Instance.new("TextLabel")
		cTitle.Size = UDim2.new(1, -32, 0, 22)
		cTitle.BackgroundTransparency = 1
		cTitle.Text = tostring(cfg.Title or "System")
		cTitle.TextColor3 = Theme.ConfirmText
		cTitle.TextTransparency = 1
		cTitle.TextSize = 17
		cTitle.Font = Enum.Font.GothamBlack
		cTitle.TextXAlignment = Enum.TextXAlignment.Left
		cTitle.TextYAlignment = Enum.TextYAlignment.Center
		cTitle.TextTruncate = Enum.TextTruncate.AtEnd
		cTitle.LayoutOrder = 2
		cTitle.ZIndex = 10001
		cTitle.Parent = header
		Tween(cTitle, .22, {TextTransparency = 0})

		local divider = Instance.new("Frame")
		divider.Size = UDim2.new(1, -28, 0, 1)
		divider.Position = UDim2.new(0, 14, 0, 58)
		divider.BackgroundColor3 = accentColor
		divider.BackgroundTransparency = 0.55
		divider.BorderSizePixel = 0
		divider.ZIndex = 10000
		divider.Parent = modal
		Corner(divider, 99)
		local divGrad = Instance.new("UIGradient")
		divGrad.Transparency = NumberSequence.new{
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.12, 0),
			NumberSequenceKeypoint.new(0.88, 0), NumberSequenceKeypoint.new(1, 1),
		}
		divGrad.Parent = divider

		local cSub = Instance.new("TextLabel")
		cSub.Size = UDim2.new(1, -28, 0, 56)
		cSub.Position = UDim2.new(0, 14, 0, 68)
		cSub.BackgroundTransparency = 1
		cSub.Text = tostring(cfg.Content or cfg.Subtitle or "")
		cSub.TextColor3 = Theme.ConfirmSubText
		cSub.TextTransparency = 1
		cSub.TextSize = 12
		cSub.Font = Enum.Font.Gotham
		cSub.TextXAlignment = Enum.TextXAlignment.Left
		cSub.TextYAlignment = Enum.TextYAlignment.Top
		cSub.TextWrapped = true
		cSub.ZIndex = 10000
		cSub.Parent = modal
		Tween(cSub, .26, {TextTransparency = 0})

		local btnContainer = Instance.new("Frame")
		btnContainer.Size = UDim2.new(1, -28, 0, 40)
		btnContainer.Position = UDim2.new(0, 14, 1, -54)
		btnContainer.BackgroundTransparency = 1
		btnContainer.ZIndex = 10000
		btnContainer.Parent = modal
		local layout = Instance.new("UIListLayout")
		layout.FillDirection = Enum.FillDirection.Horizontal
		layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
		layout.VerticalAlignment = Enum.VerticalAlignment.Center
		layout.SortOrder = Enum.SortOrder.LayoutOrder
		layout.Padding = UDim.new(0, 12)
		layout.Parent = btnContainer

		local destroyed = false
		local function destroyAction()
			if destroyed then return end
			destroyed = true
			Library._actionOpen = false
			Library._confirmOpen = false
			Library._buttonPressLock = false
			if window and not window._destroyed then window._closeConfirmCleanup = nil end
			if blocker and blocker.Parent then pcall(function() blocker:Destroy() end) end
			if modal and modal.Parent then pcall(function() modal:Destroy() end) end
		end
		window._closeConfirmCleanup = destroyAction

		local noBtn = Instance.new("TextButton")
		noBtn.Size = UDim2.new(0, 100, 0, 36)
		noBtn.BackgroundColor3 = Theme.Neutral
		noBtn.Text = tostring(cfg.NoText or "NO")
		noBtn.TextColor3 = Theme.ConfirmText
		noBtn.TextSize = 14
		noBtn.Font = Enum.Font.GothamMedium
		noBtn.AutoButtonColor = false
		noBtn.LayoutOrder = 1
		noBtn.ZIndex = 10001
		noBtn.Parent = btnContainer
		Corner(noBtn, 7)
		Connect(noBtn.MouseEnter, function() Tween(noBtn, .15, {BackgroundColor3 = Theme.NeutralHover}) end, window)
		Connect(noBtn.MouseLeave, function() Tween(noBtn, .15, {BackgroundColor3 = Theme.Neutral}) end, window)
		Connect(noBtn.MouseButton1Click, function()
			destroyAction()
			if cfg.OnNo then pcall(cfg.OnNo) end
		end, window)

		local yesBtn = Instance.new("TextButton")
		yesBtn.Size = UDim2.new(0, 100, 0, 36)
		yesBtn.BackgroundColor3 = accentColor
		yesBtn.Text = tostring(cfg.YesText or "YES")
		yesBtn.TextColor3 = textColor
		yesBtn.TextSize = 14
		yesBtn.Font = Enum.Font.GothamBold
		yesBtn.AutoButtonColor = false
		yesBtn.LayoutOrder = 2
		yesBtn.ZIndex = 10001
		yesBtn.Parent = btnContainer
		Corner(yesBtn, 7)
		local canClickYes = false
		Connect(yesBtn.MouseEnter, function() if canClickYes then Tween(yesBtn, .15, {BackgroundColor3 = hoverColor}) end end, window)
		Connect(yesBtn.MouseLeave, function() if canClickYes then Tween(yesBtn, .15, {BackgroundColor3 = accentColor}) end end, window)
		Connect(yesBtn.InputBegan, function(inp)
			if isPressInput(inp) and canClickYes then Tween(yesBtn, .08, {BackgroundColor3 = pressColor}) end
		end, window)
		Connect(yesBtn.InputEnded, function(inp)
			if isPressInput(inp) and canClickYes then Tween(yesBtn, .12, {BackgroundColor3 = accentColor}) end
		end, window)
		if cooldown > 0 then
			task.spawn(function()
				yesBtn.BackgroundColor3 = Theme.Disabled
				yesBtn.TextColor3 = Theme.DisabledText
				for i = cooldown, 1, -1 do
					if destroyed or not yesBtn.Parent then return end
					yesBtn.Text = "WAIT (" .. i .. ")"
					task.wait(1)
				end
				if destroyed or not yesBtn.Parent then return end
				yesBtn.Text = tostring(cfg.YesText or "YES")
				yesBtn.BackgroundColor3 = accentColor
				yesBtn.TextColor3 = textColor
				canClickYes = true
			end)
		else
			canClickYes = true
		end
		Connect(yesBtn.MouseButton1Click, function()
			if not canClickYes then
				Tween(yesBtn, .07, {Rotation = -5})
				task.delay(.07, function() if yesBtn.Parent then Tween(yesBtn, .07, {Rotation = 5}) end end)
				task.delay(.14, function() if yesBtn.Parent then Tween(yesBtn, .07, {Rotation = 0}) end end)
				return
			end
			destroyAction()
			if cfg.OnYes then pcall(cfg.OnYes) end
		end, window)
		Connect(UserInputService.InputBegan, function(inp, gp)
			if gp or destroyed then return end
			if inp.KeyCode == Enum.KeyCode.Escape then
				destroyAction()
				if cfg.OnNo then pcall(cfg.OnNo) end
			end
		end, window)
		Connect(window._main:GetPropertyChangedSignal("Visible"), function()
			if not window._main.Visible then destroyAction() end
		end, window)
	end
end

--// MINI TOGGLE / MINI-BOX  [1] SAFE SAVE + SAFE LOAD
local function buildMiniToggle(window)
	if not window or window._destroyed then return end
	local gui = window._gui
	local main = window._main
	if not gui or not main then return end
	local registerThemeRef = window._registerThemeRef or function() end
	Library._layout = Library._layout or {}

	local MINI_W, MINI_H, MINI_ICON, MINI_LINE = 168, 42, 22, 3

	local MiniToggle = Instance.new("TextButton")
	MiniToggle.Name = "RoNetriumMini"
	MiniToggle.AnchorPoint = Vector2.new(0.5, 0.5)
	MiniToggle.Position = UDim2.new(0, 112, 0.5, 0)
	MiniToggle.Size = UDim2.new(0, MINI_W, 0, MINI_H)
	MiniToggle.BackgroundColor3 = Theme.Background
	MiniToggle.BackgroundTransparency = 0.05
	MiniToggle.BorderSizePixel = 0
	MiniToggle.Text = ""
	MiniToggle.AutoButtonColor = false
	MiniToggle.ZIndex = 60
	MiniToggle.Parent = gui
	Corner(MiniToggle, 12)
	registerThemeRef(MiniToggle, "BackgroundColor3", "Background")
	local miniStroke = Stroke(MiniToggle, Color3.new(1, 1, 1), Theme.MainBorderThickness)
	if registerRGB then registerRGB(miniStroke) end
	Pad(MiniToggle, 0, 14, 0, 14)
	window._mini = MiniToggle

	--// ---------- [1] SAFE POSITION HELPERS ----------
	local MINI_MARGIN = 6
	local function miniViewport()
		local cam = workspace.CurrentCamera
		local vp = (cam and cam.ViewportSize) or Vector2.new(1280, 720)
		if vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1280, 720) end
		return vp
	end
	local function clampMini(x, y)
		local vp = miniViewport()
		local sz = MiniToggle.AbsoluteSize
		local halfW = ((sz.X > 0 and sz.X) or MINI_W) / 2
		local halfH = ((sz.Y > 0 and sz.Y) or MINI_H) / 2
		local minX, maxX = halfW + MINI_MARGIN, vp.X - halfW - MINI_MARGIN
		local minY, maxY = halfH + MINI_MARGIN, vp.Y - halfH - MINI_MARGIN
		if maxX < minX then minX, maxX = halfW, halfW end
		if maxY < minY then minY, maxY = halfH, halfH end
		x, y = tonumber(x), tonumber(y)
		if not x or x ~= x or x == math.huge or x == -math.huge then x = 112 end
		if not y or y ~= y or y == math.huge or y == -math.huge then y = vp.Y / 2 end
		return math.clamp(x, minX, maxX), math.clamp(y, minY, maxY)
	end
	local function setMiniPos(x, y)
		local cx, cy = clampMini(x, y)
		MiniToggle.Position = UDim2.new(0, cx, 0, cy)
		return cx, cy
	end

	--// called by window:_applyLayout() on every config load
	function window:_applyMiniLayout(mini)
		if self._destroyed or not MiniToggle.Parent then return end
		MiniToggle.Visible = true
		if type(mini) == "table" and tonumber(mini.X) and tonumber(mini.Y) then
			setMiniPos(mini.X, mini.Y)
		elseif MiniToggle.AbsoluteSize.X > 0 then
			local c = MiniToggle.AbsolutePosition + MiniToggle.AbsoluteSize / 2
			setMiniPos(c.X, c.Y)
		else
			MiniToggle.Position = UDim2.new(0, 112, 0.5, 0)
		end
		-- re-clamp once layout has settled (viewport may resize late)
		task.defer(function()
			if self._destroyed or not MiniToggle.Parent then return end
			if MiniToggle.AbsoluteSize.X <= 0 then return end
			local c = MiniToggle.AbsolutePosition + MiniToggle.AbsoluteSize / 2
			setMiniPos(c.X, c.Y)
		end)
	end

	function window:ResetMiniPosition()
		if self._destroyed or not MiniToggle.Parent then return end
		MiniToggle.Visible = true
		MiniToggle.Position = UDim2.new(0, 112, 0.5, 0)
		Library._layout = Library._layout or {}
		Library._layout.Mini = nil
		if type(Library._markLayoutDirty) == "function" then Library:_markLayoutDirty() end
	end

	--// resolution / orientation change -> keep it on screen
	do
		local cam = workspace.CurrentCamera
		if cam then
			Connect(cam:GetPropertyChangedSignal("ViewportSize"), function()
				if window._destroyed or not MiniToggle.Parent then return end
				task.defer(function()
					if window._destroyed or not MiniToggle.Parent then return end
					if MiniToggle.AbsoluteSize.X <= 0 then return end
					local c = MiniToggle.AbsolutePosition + MiniToggle.AbsoluteSize / 2
					setMiniPos(c.X, c.Y)
				end)
			end, window)
		end
	end

	local miniLayout = Instance.new("UIListLayout")
	miniLayout.FillDirection = Enum.FillDirection.Horizontal
	miniLayout.SortOrder = Enum.SortOrder.LayoutOrder
	miniLayout.Padding = UDim.new(0, 10)
	miniLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	miniLayout.HorizontalAlignment = Enum.HorizontalAlignment.Left
	miniLayout.Parent = MiniToggle

	local miniIconFrame = Instance.new("Frame")
	miniIconFrame.Name = "MiniIcon"
	miniIconFrame.Size = UDim2.new(0, MINI_ICON, 0, MINI_ICON)
	miniIconFrame.BackgroundTransparency = 1
	miniIconFrame.BorderSizePixel = 0
	miniIconFrame.LayoutOrder = 1
	miniIconFrame.ZIndex = 61
	miniIconFrame.Parent = MiniToggle

	local miniLines = {}
	local function makeMiniLine(y)
		local l = Instance.new("Frame")
		l.AnchorPoint = Vector2.new(0.5, 0.5)
		l.Position = UDim2.new(0.5, 0, 0.5, y)
		l.Size = UDim2.new(0, MINI_ICON, 0, MINI_LINE)
		l.BackgroundColor3 = Theme.Text
		l.BorderSizePixel = 0
		l.ZIndex = 62
		l.Parent = miniIconFrame
		Corner(l, 2)
		table.insert(miniLines, l)
		registerThemeRef(l, "BackgroundColor3", "Text")
		return l
	end
	makeMiniLine(-8)
	makeMiniLine(0)
	makeMiniLine(8)

	local miniSeparator = Instance.new("Frame")
	miniSeparator.Name = "MiniSeparator"
	miniSeparator.Size = UDim2.new(0, 1, 0, MINI_ICON)
	miniSeparator.BackgroundColor3 = Theme.Border
	miniSeparator.BorderSizePixel = 0
	miniSeparator.LayoutOrder = 2
	miniSeparator.ZIndex = 61
	miniSeparator.Parent = MiniToggle
	registerThemeRef(miniSeparator, "BackgroundColor3", "Border")

	local miniLbl = Instance.new("TextLabel")
	miniLbl.Name = "MiniLabel"
	miniLbl.Size = UDim2.new(0, 0, 0, MINI_ICON)
	miniLbl.AutomaticSize = Enum.AutomaticSize.X
	miniLbl.BackgroundTransparency = 1
	miniLbl.Text = "Hide UI"
	miniLbl.TextColor3 = Theme.Text
	miniLbl.TextSize = 12
	miniLbl.Font = Enum.Font.GothamBold
	miniLbl.TextXAlignment = Enum.TextXAlignment.Left
	miniLbl.TextYAlignment = Enum.TextYAlignment.Center
	miniLbl.LayoutOrder = 3
	miniLbl.ZIndex = 61
	miniLbl.Parent = MiniToggle
	registerThemeRef(miniLbl, "TextColor3", "Text")

	Connect(MiniToggle.MouseEnter, function()
		Tween(MiniToggle, .2, {BackgroundColor3 = Theme.ElementHover})
	end, window)
	Connect(MiniToggle.MouseLeave, function()
		Tween(MiniToggle, .2, {BackgroundColor3 = Theme.Background})
	end, window)

	local function setMiniIcon(open)
		local lineSize = UDim2.new(0, MINI_ICON, 0, MINI_LINE)
		local emptySize = UDim2.new(0, 0, 0, MINI_LINE)
		if open then
			Tween(miniLines[1], .25, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = 45, BackgroundTransparency = 0, Size = lineSize})
			Tween(miniLines[2], .25, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = -45, BackgroundTransparency = 0, Size = lineSize})
			Tween(miniLines[3], .15, {BackgroundTransparency = 1, Size = emptySize})
		else
			Tween(miniLines[1], .25, {Position = UDim2.new(0.5, 0, 0.5, -8), Rotation = 0, BackgroundTransparency = 0, Size = lineSize})
			Tween(miniLines[2], .25, {Position = UDim2.new(0.5, 0, 0.5, 0), Rotation = 0, BackgroundTransparency = 0, Size = lineSize})
			Tween(miniLines[3], .25, {Position = UDim2.new(0.5, 0, 0.5, 8), Rotation = 0, BackgroundTransparency = 0, Size = lineSize})
		end
	end
	local function setMiniLabel(open)
		miniLbl.Text = open and "Hide UI" or "Show UI"
		Tween(miniLbl, .2, {TextColor3 = open and Theme.Text or Theme.SubText})
	end

	--// ---------- DRAG (previous method: free, no clamp) ----------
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

	--// ---------- Show / hide window ----------
	function window:Toggle(force)
		if self._destroyed then return end
		if self._closeConfirmCleanup then pcall(self._closeConfirmCleanup) end
		if self._closeSearchResults then pcall(self._closeSearchResults) end
		local open = (force ~= nil) and force or not Library.Open
		Library.Open = open
		self._windowOpen = open
		if open then
			main.Visible = true
			Tween(main, .35, {Size = self._openSize or UDim2.new(0, 660, 0, 460)}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
		else
			Tween(main, .25, {Size = UDim2.new(0, 0, 0, 0)}, Enum.EasingStyle.Quint, Enum.EasingDirection.In).Completed:Connect(function()
				if not Library.Open and not self._destroyed and main.Parent then main.Visible = false end
			end)
		end
		setMiniIcon(open)
		setMiniLabel(open)
		if self._refreshKbVis then pcall(self._refreshKbVis) end
	end

	Connect(MiniToggle.MouseButton1Click, function()
		if mMoved > 8 then return end
		window:Toggle()
	end, window)

	function window:SetInfoCard(vis) end

	if window._minimizeButton then
		Connect(window._minimizeButton.MouseButton1Click, function()
			if Library.Locked then return end
			window:Toggle(false)
		end, window)
	end

	setMiniIcon(true)
	setMiniLabel(true)
end

--// ==========================================================
--// QUICK BAR  [2] saves {X,Y,Open}
--// ==========================================================
local function buildQuickBar(window, config)
	if config.QuickBar == false then return end
	local gui = window._gui
	local registerThemeRef = window._registerThemeRef
	local QB_W, QB_HEADER_H = 232, 30

	local quickBar = Instance.new("Frame")
	quickBar.Name = "QuickBar"
	quickBar.AnchorPoint = Vector2.new(0.5, 0)
	quickBar.Position = UDim2.new(0.5, 0, 0, 92)
	quickBar.Size = UDim2.new(0, QB_W, 0, QB_HEADER_H)
	quickBar.BackgroundColor3 = Theme.Background
	quickBar.BackgroundTransparency = 0.12
	quickBar.BorderSizePixel = 0
	quickBar.ClipsDescendants = true
	quickBar.ZIndex = 70
	quickBar.Parent = gui
	Corner(quickBar, 9)
	registerThemeRef(quickBar, "BackgroundColor3", "Background")
	registerRGB(Stroke(quickBar, Color3.new(1, 1, 1), 1.6))
	window._qbFrame = quickBar

	local qbHeader = Instance.new("TextButton")
	qbHeader.Name = "Header"
	qbHeader.Size = UDim2.new(1, 0, 0, QB_HEADER_H)
	qbHeader.BackgroundTransparency = 1
	qbHeader.Text = ""
	qbHeader.AutoButtonColor = false
	qbHeader.ZIndex = 71
	qbHeader.Parent = quickBar
	local qbIcon = makeIcon(qbHeader, "gauge", UDim2.new(0, 14, 0, 14), UDim2.new(0, 10, 0.5, -7), Theme.Text)
	if qbIcon then registerThemeRef(qbIcon, "ImageColor3", "Text") end
	local qbTitle = Instance.new("TextLabel")
	qbTitle.Size = UDim2.new(1, -60, 1, 0)
	qbTitle.Position = UDim2.new(0, 30, 0, 0)
	qbTitle.BackgroundTransparency = 1
	qbTitle.Text = config.QuickBarTitle or "Quick Bar 1"
	qbTitle.TextColor3 = Theme.Text
	qbTitle.TextSize = 12
	qbTitle.Font = Enum.Font.GothamBold
	qbTitle.TextXAlignment = Enum.TextXAlignment.Left
	qbTitle.TextYAlignment = Enum.TextYAlignment.Center
	qbTitle.ZIndex = 71
	qbTitle.Parent = qbHeader
	registerThemeRef(qbTitle, "TextColor3", "Text")
	local qbChevron = Instance.new("TextLabel")
	qbChevron.Size = UDim2.new(0, 16, 0, 16)
	qbChevron.Position = UDim2.new(1, -24, 0.5, -8)
	qbChevron.BackgroundTransparency = 1
	qbChevron.Text = ">"
	qbChevron.TextColor3 = Theme.SubText
	qbChevron.TextSize = 14
	qbChevron.Font = Enum.Font.GothamBold
	qbChevron.Rotation = 90
	qbChevron.ZIndex = 71
	qbChevron.Parent = qbHeader
	registerThemeRef(qbChevron, "TextColor3", "SubText")

	local qbBody = Instance.new("Frame")
	qbBody.Name = "Body"
	qbBody.Size = UDim2.new(1, -12, 0, 0)
	qbBody.Position = UDim2.new(0, 6, 0, QB_HEADER_H + 2)
	qbBody.BackgroundTransparency = 1
	qbBody.BorderSizePixel = 0
	qbBody.ZIndex = 71
	qbBody.Parent = quickBar
	local qbList = Instance.new("UIListLayout")
	qbList.SortOrder = Enum.SortOrder.LayoutOrder
	qbList.Padding = UDim.new(0, 5)
	qbList.Parent = qbBody
	local qbBodyPad = Instance.new("UIPadding")
	qbBodyPad.PaddingBottom = UDim.new(0, 6)
	qbBodyPad.Parent = qbBody

	local qbOpen = true
	local function setQuickBarOpen(on, instant)
		qbOpen = on and true or false
		local bodyH = qbOpen and (qbList.AbsoluteContentSize.Y + 8) or 0
		local targetH = QB_HEADER_H + 2 + bodyH
		if instant then
			quickBar.Size = UDim2.new(0, QB_W, 0, targetH)
			qbBody.Visible = qbOpen
		else
			if qbOpen then qbBody.Visible = true end
			Tween(quickBar, 0.25, {Size = UDim2.new(0, QB_W, 0, targetH)})
			if not qbOpen then
				task.delay(0.26, function()
					if quickBar.Parent and not qbOpen then qbBody.Visible = false end
				end)
			end
		end
		Tween(qbChevron, 0.25, {Rotation = qbOpen and 90 or -90})
	end
	window._qbSetOpen = setQuickBarOpen
	Connect(qbList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if qbOpen and quickBar.Parent then
			quickBar.Size = UDim2.new(0, QB_W, 0, QB_HEADER_H + 2 + qbList.AbsoluteContentSize.Y + 8)
		end
	end, window)

	local function qbToggleRow(title, default, callback, flag)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 24)
		row.BackgroundColor3 = Theme.Element
		row.BackgroundTransparency = 0.35
		row.BorderSizePixel = 0
		row.ZIndex = 72
		row.Parent = qbBody
		Corner(row, 6)
		registerThemeRef(row, "BackgroundColor3", "Element")
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -48, 1, 0)
		lbl.Position = UDim2.new(0, 8, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = title
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.ZIndex = 73
		lbl.Parent = row
		registerThemeRef(lbl, "TextColor3", "Text")
		local sw = Instance.new("TextButton")
		sw.Size = UDim2.new(0, 32, 0, 16)
		sw.Position = UDim2.new(1, -40, 0.5, -8)
		sw.BackgroundColor3 = Theme.Border
		sw.BorderSizePixel = 0
		sw.Text = ""
		sw.AutoButtonColor = false
		sw.ZIndex = 73
		sw.Parent = row
		Corner(sw, 99)
		registerThemeRef(sw, "BackgroundColor3", "Border")
		local knob = Instance.new("Frame")
		knob.Size = UDim2.new(0, 12, 0, 12)
		knob.Position = UDim2.new(0, 2, 0, 2)
		knob.BackgroundColor3 = Theme.SubText
		knob.BorderSizePixel = 0
		knob.ZIndex = 74
		knob.Parent = sw
		Corner(knob, 99)
		registerThemeRef(knob, "BackgroundColor3", "SubText")
		local on = default and true or false
		local function update()
			if on then
				Tween(sw, .2, {BackgroundColor3 = window.accent})
				Tween(knob, .2, {Position = UDim2.new(1, -14, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1)})
			else
				Tween(sw, .2, {BackgroundColor3 = Theme.Border})
				Tween(knob, .2, {Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = Theme.SubText})
			end
			if flag then Library.Flags[flag] = on end
		end
		update()
		window:onAccent(function() update() end)
		Connect(sw.MouseButton1Click, function()
			if Library.Locked then return end
			on = not on
			update()
			if callback then task.spawn(callback, on) end
		end, window)
		local obj = { Set = function(self, v)
			on = v and true or false
			update()
			if callback then task.spawn(callback, on) end
		end }
		if flag then
			registerElement(window, nil, "Quick Bar", row, {Name = title .. " (QB)", Flag = flag}, "toggle", obj)
		end
		return obj
	end

	local function qbSliderRow(title, min, max, default, callback, flag)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, 32)
		row.BackgroundColor3 = Theme.Element
		row.BackgroundTransparency = 0.35
		row.BorderSizePixel = 0
		row.ZIndex = 72
		row.Parent = qbBody
		Corner(row, 6)
		registerThemeRef(row, "BackgroundColor3", "Element")
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.6, -8, 0, 14)
		lbl.Position = UDim2.new(0, 8, 0, 4)
		lbl.BackgroundTransparency = 1
		lbl.Text = title
		lbl.TextColor3 = Theme.Text
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamMedium
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.ZIndex = 73
		lbl.Parent = row
		registerThemeRef(lbl, "TextColor3", "Text")
		local val = Instance.new("TextLabel")
		val.Size = UDim2.new(0.4, -8, 0, 14)
		val.Position = UDim2.new(0.6, 0, 0, 4)
		val.BackgroundTransparency = 1
		val.Text = tostring(default)
		val.TextColor3 = window.accent
		val.TextSize = 11
		val.Font = Enum.Font.GothamBold
		val.TextXAlignment = Enum.TextXAlignment.Right
		val.TextYAlignment = Enum.TextYAlignment.Center
		val.ZIndex = 73
		val.Parent = row
		local track = Instance.new("Frame")
		track.Size = UDim2.new(1, -16, 0, 4)
		track.Position = UDim2.new(0, 8, 0, 21)
		track.BackgroundColor3 = Theme.Border
		track.BorderSizePixel = 0
		track.ClipsDescendants = true
		track.ZIndex = 73
		track.Parent = row
		Corner(track, 99)
		registerThemeRef(track, "BackgroundColor3", "Border")
		local fill = Instance.new("Frame")
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = window.accent
		fill.BorderSizePixel = 0
		fill.ZIndex = 74
		fill.Parent = track
		Corner(fill, 99)
		local value = default
		local function apply(v, fire)
			value = math.clamp(math.floor(v + 0.5), min, max)
			local rel = (value - min) / math.max(0.0001, max - min)
			fill.Size = UDim2.new(rel, 0, 1, 0)
			val.Text = tostring(value)
			if flag then Library.Flags[flag] = value end
			if fire and callback then task.spawn(callback, value) end
		end
		apply(value, false)
		window:onAccent(function(c) val.TextColor3 = c; fill.BackgroundColor3 = c end)
		local hit = Instance.new("TextButton")
		hit.Size = UDim2.new(1, -16, 0, 14)
		hit.Position = UDim2.new(0, 8, 0, 16)
		hit.BackgroundTransparency = 1
		hit.Text = ""
		hit.AutoButtonColor = false
		hit.ZIndex = 75
		hit.Parent = row
		local sliding = false
		Connect(hit.InputBegan, function(inp)
			if Library.Locked then return end
			if isPressInput(inp) then
				sliding = true
				local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				apply(min + (max - min) * rel, true)
			end
		end, window)
		Connect(UserInputService.InputChanged, function(inp)
			if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local rel = math.clamp((inp.Position.X - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
				apply(min + (max - min) * rel, true)
			end
		end, window)
		Connect(UserInputService.InputEnded, function(inp)
			if isPressInput(inp) then sliding = false end
		end, window)
		local obj = { Set = function(self, v) apply(v, true) end }
		if flag then
			registerElement(window, nil, "Quick Bar", row, {Name = title .. " Value (QB)", Flag = flag}, "slider", obj)
		end
		return obj
	end

	qbToggleRow("Inf Jump", false, function(on) Library.Movement:SetInfJump(on) end, "QB_InfJump")
	qbToggleRow("WalkSpeed", false, function(on) Library.Movement:SetWalkSpeedActive(on) end, "QB_WalkSpeed")
	qbSliderRow("WalkSpeed", 0, 500, 16, function(v) Library.Movement:SetWalkSpeed(v) end, "QB_WalkSpeedValue")
	qbToggleRow("JumpPower", false, function(on) Library.Movement:SetJumpPowerActive(on) end, "QB_JumpPower")
	qbSliderRow("JumpPower", 0, 500, 50, function(v) Library.Movement:SetJumpPower(v) end, "QB_JumpPowerValue")
	setQuickBarOpen(true, true)
	task.defer(function() if quickBar.Parent then setQuickBarOpen(qbOpen, true) end end)

	local function saveQB()
		Library._layout.QuickBar = {
			X = math.floor(quickBar.Position.X.Offset),
			Y = math.floor(quickBar.Position.Y.Offset),
			Open = qbOpen,
		}
		Library:_markLayoutDirty()
	end
	local qbDrag, qbStart, qbMoved = false, nil, 0
	local qbOrigX, qbOrigY = 0, 92
	Connect(qbHeader.InputBegan, function(inp)
		if Library.Locked then return end
		if isPressInput(inp) then
			qbDrag = true
			qbMoved = 0
			qbStart = inp.Position
			qbOrigX = quickBar.Position.X.Offset
			qbOrigY = quickBar.Position.Y.Offset
		end
	end, window)
	Connect(UserInputService.InputChanged, function(inp)
		if qbDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - qbStart
			qbMoved = math.max(qbMoved, math.abs(d.X) + math.abs(d.Y))
			quickBar.Position = UDim2.new(0.5, qbOrigX + d.X, 0, qbOrigY + d.Y)
		end
	end, window)
	Connect(UserInputService.InputEnded, function(inp)
		if isPressInput(inp) then
			if qbDrag and qbMoved > 6 then saveQB() end
			qbDrag = false
		end
	end, window)
	Connect(qbHeader.MouseButton1Click, function()
		if Library.Locked then return end
		if qbMoved > 6 then return end
		setQuickBarOpen(not qbOpen)
		saveQB()
	end, window)

	function window:SetQuickBarVisible(v) quickBar.Visible = v and true or false end
	function window:ToggleQuickBar(force) setQuickBarOpen((force == nil) and not qbOpen or force) end
end

--// ==========================================================
--// NET PERFORMANCE BAR  [2] saves {X,Y,Open}  [6] no sidebar
--// ==========================================================
local function buildNetBar(window, config)
	if config.NetStatsBar == false or config.NetPerformanceBar == false then return end
	local gui = window._gui
	local registerThemeRef = window._registerThemeRef
	local NSB_W, NSB_HEADER_H = 200, 28

	local netStatsBar = Instance.new("Frame")
	netStatsBar.Name = "NetPerformanceBar"
	netStatsBar.AnchorPoint = Vector2.new(0.5, 0)
	netStatsBar.Position = UDim2.new(0.5, 0, 0, 130)
	netStatsBar.Size = UDim2.new(0, NSB_W, 0, NSB_HEADER_H)
	netStatsBar.BackgroundColor3 = Theme.Background
	netStatsBar.BackgroundTransparency = 0.12
	netStatsBar.BorderSizePixel = 0
	netStatsBar.ClipsDescendants = true
	netStatsBar.ZIndex = 70
	netStatsBar.Parent = gui
	Corner(netStatsBar, 9)
	registerThemeRef(netStatsBar, "BackgroundColor3", "Background")
	registerRGB(Stroke(netStatsBar, Color3.new(1, 1, 1), 1.6))
	window._nsbFrame = netStatsBar

	local nsbHeader = Instance.new("TextButton")
	nsbHeader.Name = "Header"
	nsbHeader.Size = UDim2.new(1, 0, 0, NSB_HEADER_H)
	nsbHeader.BackgroundTransparency = 1
	nsbHeader.Text = ""
	nsbHeader.AutoButtonColor = false
	nsbHeader.ZIndex = 71
	nsbHeader.Parent = netStatsBar
	local nsbIcon = makeIcon(nsbHeader, "wifi", UDim2.new(0, 14, 0, 14), UDim2.new(0, 10, 0.5, -7), Theme.Text)
	if nsbIcon then registerThemeRef(nsbIcon, "ImageColor3", "Text") end
	local nsbTitle = Instance.new("TextLabel")
	nsbTitle.Size = UDim2.new(1, -60, 1, 0)
	nsbTitle.Position = UDim2.new(0, 30, 0, 0)
	nsbTitle.BackgroundTransparency = 1
	nsbTitle.Text = config.NetPerformanceBarTitle or config.NetStatsBarTitle or "Net Performance"
	nsbTitle.TextColor3 = Theme.Text
	nsbTitle.TextSize = 12
	nsbTitle.Font = Enum.Font.GothamBold
	nsbTitle.TextXAlignment = Enum.TextXAlignment.Left
	nsbTitle.TextYAlignment = Enum.TextYAlignment.Center
	nsbTitle.ZIndex = 71
	nsbTitle.Parent = nsbHeader
	registerThemeRef(nsbTitle, "TextColor3", "Text")
	local nsbChevron = Instance.new("TextLabel")
	nsbChevron.Size = UDim2.new(0, 16, 0, 16)
	nsbChevron.Position = UDim2.new(1, -24, 0.5, -8)
	nsbChevron.BackgroundTransparency = 1
	nsbChevron.Text = ">"
	nsbChevron.TextColor3 = Theme.SubText
	nsbChevron.TextSize = 14
	nsbChevron.Font = Enum.Font.GothamBold
	nsbChevron.Rotation = 90
	nsbChevron.ZIndex = 71
	nsbChevron.Parent = nsbHeader
	registerThemeRef(nsbChevron, "TextColor3", "SubText")

	local nsbBody = Instance.new("Frame")
	nsbBody.Name = "Body"
	nsbBody.Size = UDim2.new(1, -12, 0, 0)
	nsbBody.Position = UDim2.new(0, 6, 0, NSB_HEADER_H + 2)
	nsbBody.BackgroundTransparency = 1
	nsbBody.BorderSizePixel = 0
	nsbBody.ZIndex = 71
	nsbBody.Parent = netStatsBar
	local nsbList = Instance.new("UIListLayout")
	nsbList.SortOrder = Enum.SortOrder.LayoutOrder
	nsbList.Padding = UDim.new(0, 4)
	nsbList.Parent = nsbBody
	local nsbBodyPad = Instance.new("UIPadding")
	nsbBodyPad.PaddingBottom = UDim.new(0, 6)
	nsbBodyPad.Parent = nsbBody

	local nsbOpen = true
	local function setNetStatsBarOpen(on, instant)
		nsbOpen = on and true or false
		local bodyH = nsbOpen and (nsbList.AbsoluteContentSize.Y + 8) or 0
		local targetH = NSB_HEADER_H + 2 + bodyH
		if instant then
			netStatsBar.Size = UDim2.new(0, NSB_W, 0, targetH)
			nsbBody.Visible = nsbOpen
		else
			if nsbOpen then nsbBody.Visible = true end
			Tween(netStatsBar, 0.25, {Size = UDim2.new(0, NSB_W, 0, targetH)})
			if not nsbOpen then
				task.delay(0.26, function()
					if netStatsBar.Parent and not nsbOpen then nsbBody.Visible = false end
				end)
			end
		end
		Tween(nsbChevron, 0.25, {Rotation = nsbOpen and 90 or -90})
	end
	window._nsbSetOpen = setNetStatsBarOpen
	Connect(nsbList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if nsbOpen and netStatsBar.Parent then
			netStatsBar.Size = UDim2.new(0, NSB_W, 0, NSB_HEADER_H + 2 + nsbList.AbsoluteContentSize.Y + 8)
		end
	end, window)

	local function nsbStatRow(labelText, initText)
		local r = Instance.new("Frame")
		r.Size = UDim2.new(1, 0, 0, 22)
		r.BackgroundColor3 = Theme.Element
		r.BackgroundTransparency = 0.35
		r.BorderSizePixel = 0
		r.ZIndex = 72
		r.Parent = nsbBody
		Corner(r, 6)
		registerThemeRef(r, "BackgroundColor3", "Element")
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(0.5, -8, 1, 0)
		l.Position = UDim2.new(0, 8, 0, 0)
		l.BackgroundTransparency = 1
		l.Text = labelText
		l.TextColor3 = Theme.Text
		l.TextSize = 11
		l.Font = Enum.Font.GothamMedium
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Center
		l.ZIndex = 73
		l.Parent = r
		registerThemeRef(l, "TextColor3", "Text")
		local v = Instance.new("TextLabel")
		v.Size = UDim2.new(0.5, -8, 1, 0)
		v.Position = UDim2.new(0.5, 0, 0, 0)
		v.BackgroundTransparency = 1
		v.Text = initText
		v.TextColor3 = window.accent
		v.TextSize = 11
		v.Font = Enum.Font.GothamBold
		v.TextXAlignment = Enum.TextXAlignment.Right
		v.TextYAlignment = Enum.TextYAlignment.Center
		v.ZIndex = 73
		v.Parent = r
		window:onAccent(function(c) v.TextColor3 = c end)
		return v
	end
	local nsbPingVal = nsbStatRow("Ping", "-- ms")
	local nsbFpsVal = nsbStatRow("FPS", "-- FPS")
	setNetStatsBarOpen(true, true)
	task.defer(function() if netStatsBar.Parent then setNetStatsBarOpen(nsbOpen, true) end end)

	local function saveNSB()
		Library._layout.NetBar = {
			X = math.floor(netStatsBar.Position.X.Offset),
			Y = math.floor(netStatsBar.Position.Y.Offset),
			Open = nsbOpen,
		}
		Library:_markLayoutDirty()
	end
	local nsbDrag, nsbStart, nsbMoved = false, nil, 0
	local nsbOrigX, nsbOrigY = 0, 130
	Connect(nsbHeader.InputBegan, function(inp)
		if Library.Locked then return end
		if isPressInput(inp) then
			nsbDrag = true
			nsbMoved = 0
			nsbStart = inp.Position
			nsbOrigX = netStatsBar.Position.X.Offset
			nsbOrigY = netStatsBar.Position.Y.Offset
		end
	end, window)
	Connect(UserInputService.InputChanged, function(inp)
		if nsbDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - nsbStart
			nsbMoved = math.max(nsbMoved, math.abs(d.X) + math.abs(d.Y))
			netStatsBar.Position = UDim2.new(0.5, nsbOrigX + d.X, 0, nsbOrigY + d.Y)
		end
	end, window)
	Connect(UserInputService.InputEnded, function(inp)
		if isPressInput(inp) then
			if nsbDrag and nsbMoved > 6 then saveNSB() end
			nsbDrag = false
		end
	end, window)
	Connect(nsbHeader.MouseButton1Click, function()
		if Library.Locked then return end
		if nsbMoved > 6 then return end
		setNetStatsBarOpen(not nsbOpen)
		saveNSB()
	end, window)

	task.spawn(function()
		while netStatsBar.Parent do
			task.wait(1)
			if window._destroyed or Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
			nsbPingVal.Text = currentPing .. " ms"
			nsbFpsVal.Text = math.min(currentFps, 999) .. " FPS"
		end
	end)

	function window:SetNetStatsBarVisible(v) netStatsBar.Visible = v and true or false end
	function window:ToggleNetStatsBar(force) setNetStatsBarOpen((force == nil) and not nsbOpen or force) end
	window.SetNetPerformanceBarVisible = window.SetNetStatsBarVisible
	window.ToggleNetPerformanceBar = window.ToggleNetStatsBar
end

--// SERVER PANEL (built-in, works in ANY game)
local function buildServerPanel(window, config)
	if config.ServerPanel == false then return end
	local gui = window._gui
	local registerThemeRef = window._registerThemeRef
	local SP_W, SP_HEADER_H, SP_MAX_BODY = 320, 30, 384
	local SP_GREEN = Color3.fromRGB(46, 230, 110)
	local SP_CYAN = Color3.fromRGB(0, 245, 195)

	local sp = {
		list = {}, loading = false, sortMode = "Default Sort", hideFull = false,
		joinBtns = {}, open = true, visible = true,
	}

	local frame = Instance.new("Frame")
	frame.Name = "ServerPanel"
	frame.AnchorPoint = Vector2.new(0.5, 0)
	frame.Position = UDim2.new(0.5, -300, 0, 92)
	frame.Size = UDim2.new(0, SP_W, 0, SP_HEADER_H)
	frame.BackgroundColor3 = Theme.Background
	frame.BackgroundTransparency = 0.12
	frame.BorderSizePixel = 0
	frame.ClipsDescendants = true
	frame.ZIndex = 70
	frame.Parent = gui
	Corner(frame, 9)
	registerThemeRef(frame, "BackgroundColor3", "Background")
	registerRGB(Stroke(frame, Color3.new(1, 1, 1), 1.6))
	window._spFrame = frame

	local header = Instance.new("TextButton")
	header.Name = "Header"
	header.Size = UDim2.new(1, 0, 0, SP_HEADER_H)
	header.BackgroundTransparency = 1
	header.Text = ""
	header.AutoButtonColor = false
	header.ZIndex = 71
	header.Parent = frame
	local spIcon = makeIcon(header, "server", UDim2.new(0, 14, 0, 14), UDim2.new(0, 10, 0.5, -7), Theme.Text)
	if spIcon then registerThemeRef(spIcon, "ImageColor3", "Text") end
	local spTitle = Instance.new("TextLabel")
	spTitle.Size = UDim2.new(1, -60, 1, 0)
	spTitle.Position = UDim2.new(0, 30, 0, 0)
	spTitle.BackgroundTransparency = 1
	spTitle.Text = config.ServerPanelTitle or "Server Panel"
	spTitle.TextColor3 = Theme.Text
	spTitle.TextSize = 12
	spTitle.Font = Enum.Font.GothamBold
	spTitle.TextXAlignment = Enum.TextXAlignment.Left
	spTitle.TextYAlignment = Enum.TextYAlignment.Center
	spTitle.ZIndex = 71
	spTitle.Parent = header
	registerThemeRef(spTitle, "TextColor3", "Text")
	local spChevron = Instance.new("TextLabel")
	spChevron.Size = UDim2.new(0, 16, 0, 16)
	spChevron.Position = UDim2.new(1, -24, 0.5, -8)
	spChevron.BackgroundTransparency = 1
	spChevron.Text = ">"
	spChevron.TextColor3 = Theme.SubText
	spChevron.TextSize = 14
	spChevron.Font = Enum.Font.GothamBold
	spChevron.Rotation = 90
	spChevron.ZIndex = 71
	spChevron.Parent = header
	registerThemeRef(spChevron, "TextColor3", "SubText")

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "Scroll"
	scroll.Size = UDim2.new(1, -10, 1, -SP_HEADER_H - 4)
	scroll.Position = UDim2.new(0, 5, 0, SP_HEADER_H + 2)
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = Theme.Border
	scroll.ZIndex = 71
	scroll.Parent = frame
	registerThemeRef(scroll, "ScrollBarImageColor3", "Border")

	local body = Instance.new("Frame")
	body.Name = "Body"
	body.Size = UDim2.new(1, -6, 0, 0)
	body.AutomaticSize = Enum.AutomaticSize.Y
	body.BackgroundTransparency = 1
	body.BorderSizePixel = 0
	body.ZIndex = 72
	body.Parent = scroll
	local bodyList = Instance.new("UIListLayout")
	bodyList.SortOrder = Enum.SortOrder.LayoutOrder
	bodyList.Padding = UDim.new(0, 6)
	bodyList.Parent = body
	local bodyPad = Instance.new("UIPadding")
	bodyPad.PaddingBottom = UDim.new(0, 4)
	bodyPad.Parent = body

	local spRenderServers -- forward declared (used by sort/filter controls)

	--// card factory (Quick Bar style)
	local function spCard(order, title, dotColor)
		local card = Instance.new("Frame")
		card.Name = "SPCard"
		card.Size = UDim2.new(1, 0, 0, 0)
		card.AutomaticSize = Enum.AutomaticSize.Y
		card.BackgroundColor3 = Theme.Element
		card.BackgroundTransparency = 0.35
		card.BorderSizePixel = 0
		card.LayoutOrder = order
		card.ZIndex = 72
		card.Parent = body
		Corner(card, 8)
		registerThemeRef(card, "BackgroundColor3", "Element")
		local cPad = Instance.new("UIPadding")
		cPad.PaddingTop = UDim.new(0, 8)
		cPad.PaddingBottom = UDim.new(0, 8)
		cPad.PaddingLeft = UDim.new(0, 8)
		cPad.PaddingRight = UDim.new(0, 8)
		cPad.Parent = card
		local cList = Instance.new("UIListLayout")
		cList.SortOrder = Enum.SortOrder.LayoutOrder
		cList.Padding = UDim.new(0, 5)
		cList.Parent = card
		local head = Instance.new("Frame")
		head.Size = UDim2.new(1, 0, 0, 14)
		head.BackgroundTransparency = 1
		head.BorderSizePixel = 0
		head.LayoutOrder = 0
		head.ZIndex = 73
		head.Parent = card
		local dot = Instance.new("Frame")
		dot.Size = UDim2.new(0, 6, 0, 6)
		dot.Position = UDim2.new(0, 2, 0.5, -3)
		dot.BackgroundColor3 = dotColor or window.accent
		dot.BorderSizePixel = 0
		dot.ZIndex = 74
		dot.Parent = head
		Corner(dot, 99)
		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, -14, 1, 0)
		lbl.Position = UDim2.new(0, 14, 0, 0)
		lbl.BackgroundTransparency = 1
		lbl.Text = title
		lbl.TextColor3 = Theme.SubText
		lbl.TextSize = 9
		lbl.Font = Enum.Font.GothamBold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextYAlignment = Enum.TextYAlignment.Center
		lbl.ZIndex = 74
		lbl.Parent = head
		registerThemeRef(lbl, "TextColor3", "SubText")
		return card, lbl, dot
	end

	--// connection emoji per server (public API has no region
	--// field, so the emoji follows the server's own ping)
	local function spPingEmoji(p)
		if p <= 60 then return "🟢"
		elseif p <= 120 then return "🟡"
		elseif p <= 200 then return "🟠"
		else return "🔴" end
	end

	local function spHttpJson(url)
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if ok and type(body) == "string" and #body > 10 then
			local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
			if ok2 and type(data) == "table" and type(data.data) == "table" then return data end
		end
		return nil
	end

	local function spMyPing()
		local p = 50
		pcall(function() p = math.round(LocalPlayer:GetNetworkPing() * 1000) end)
		if p <= 0 then p = 50 end
		return p
	end

	--// ===== CARD 1: PLAYER PROFILE =====
	local profCard = spCard(1, "PLAYER PROFILE", SP_GREEN)
	local profRow = Instance.new("Frame")
	profRow.Size = UDim2.new(1, 0, 0, 44)
	profRow.BackgroundTransparency = 1
	profRow.LayoutOrder = 1
	profRow.ZIndex = 73
	profRow.Parent = profCard
	local avatar = Instance.new("ImageLabel")
	avatar.Size = UDim2.new(0, 40, 0, 40)
	avatar.Position = UDim2.new(0, 0, 0, 0)
	avatar.BackgroundColor3 = Theme.Background
	avatar.BorderSizePixel = 0
	avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
	avatar.ZIndex = 74
	avatar.Parent = profRow
	Corner(avatar, 99)
	registerThemeRef(avatar, "BackgroundColor3", "Background")
	registerRGB(Stroke(avatar, Color3.new(1, 1, 1), 1.6))
	local profName = Instance.new("TextLabel")
	profName.Size = UDim2.new(1, -48, 0, 14)
	profName.Position = UDim2.new(0, 48, 0, 2)
	profName.BackgroundTransparency = 1
	profName.Text = LocalPlayer.DisplayName
	profName.TextColor3 = Theme.Text
	profName.TextSize = 12
	profName.Font = Enum.Font.GothamBold
	profName.TextXAlignment = Enum.TextXAlignment.Left
	profName.TextTruncate = Enum.TextTruncate.AtEnd
	profName.ZIndex = 74
	profName.Parent = profRow
	registerThemeRef(profName, "TextColor3", "Text")
	local profUser = Instance.new("TextLabel")
	profUser.Size = UDim2.new(1, -48, 0, 12)
	profUser.Position = UDim2.new(0, 48, 0, 17)
	profUser.BackgroundTransparency = 1
	profUser.Text = "@" .. LocalPlayer.Name
	profUser.TextColor3 = Theme.SubText
	profUser.TextSize = 10
	profUser.Font = Enum.Font.Gotham
	profUser.TextXAlignment = Enum.TextXAlignment.Left
	profUser.TextTruncate = Enum.TextTruncate.AtEnd
	profUser.ZIndex = 74
	profUser.Parent = profRow
	registerThemeRef(profUser, "TextColor3", "SubText")
	local profStats = Instance.new("TextLabel")
	profStats.Size = UDim2.new(1, -48, 0, 12)
	profStats.Position = UDim2.new(0, 48, 0, 31)
	profStats.BackgroundTransparency = 1
	profStats.Text = "PLAYERS: --   PING: -- ms"
	profStats.TextColor3 = window.accent
	profStats.TextSize = 10
	profStats.Font = Enum.Font.GothamBold
	profStats.TextXAlignment = Enum.TextXAlignment.Left
	profStats.TextTruncate = Enum.TextTruncate.AtEnd
	profStats.ZIndex = 74
	profStats.Parent = profRow
	window:onAccent(function(c) if profStats.Parent then profStats.TextColor3 = c end end)

	--// ===== CARD 2: GAME & SERVER (auto-detected game) =====
	local gameCard = spCard(2, "GAME & SERVER", SP_CYAN)
	local gameRow = Instance.new("Frame")
	gameRow.Size = UDim2.new(1, 0, 0, 40)
	gameRow.BackgroundTransparency = 1
	gameRow.LayoutOrder = 1
	gameRow.ZIndex = 73
	gameRow.Parent = gameCard
	local gameIcon = Instance.new("ImageLabel")
	gameIcon.Size = UDim2.new(0, 36, 0, 36)
	gameIcon.Position = UDim2.new(0, 2, 0, 2)
	gameIcon.BackgroundColor3 = Theme.Background
	gameIcon.BorderSizePixel = 0
	gameIcon.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.PlaceId) .. "&w=150&h=150"
	gameIcon.ZIndex = 74
	gameIcon.Parent = gameRow
	Corner(gameIcon, 8)
	registerThemeRef(gameIcon, "BackgroundColor3", "Background")
	local gameName = Instance.new("TextLabel")
	gameName.Size = UDim2.new(1, -46, 0, 14)
	gameName.Position = UDim2.new(0, 46, 0, 0)
	gameName.BackgroundTransparency = 1
	gameName.Text = "Detecting game..."
	gameName.TextColor3 = Theme.Text
	gameName.TextSize = 11
	gameName.Font = Enum.Font.GothamBold
	gameName.TextXAlignment = Enum.TextXAlignment.Left
	gameName.TextTruncate = Enum.TextTruncate.AtEnd
	gameName.ZIndex = 74
	gameName.Parent = gameRow
	registerThemeRef(gameName, "TextColor3", "Text")
	local gameSub = Instance.new("TextLabel")
	gameSub.Size = UDim2.new(1, -46, 0, 24)
	gameSub.Position = UDim2.new(0, 46, 0, 15)
	gameSub.BackgroundTransparency = 1
	gameSub.Text = "PlaceId: " .. tostring(game.PlaceId)
	gameSub.TextColor3 = Theme.SubText
	gameSub.TextSize = 9
	gameSub.Font = Enum.Font.Code
	gameSub.TextXAlignment = Enum.TextXAlignment.Left
	gameSub.TextWrapped = true
	gameSub.ZIndex = 74
	gameSub.Parent = gameRow
	registerThemeRef(gameSub, "TextColor3", "SubText")
	task.spawn(function()
		local name = "Unknown Place"
		pcall(function()
			local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
			if info and info.Name then name = info.Name end
		end)
		if gameName.Parent and not window._destroyed then
			gameName.Text = name
		end
	end)

	local jobRow = Instance.new("Frame")
	jobRow.Size = UDim2.new(1, 0, 0, 16)
	jobRow.BackgroundTransparency = 1
	jobRow.LayoutOrder = 2
	jobRow.ZIndex = 74
	jobRow.Parent = gameCard
	local jobLbl = Instance.new("TextLabel")
	jobLbl.Size = UDim2.new(1, -64, 1, 0)
	jobLbl.BackgroundTransparency = 1
	jobLbl.Text = "ID: " .. (game.JobId ~= "" and game.JobId or "Private Instance")
	jobLbl.TextColor3 = SP_CYAN
	jobLbl.TextSize = 8
	jobLbl.Font = Enum.Font.Code
	jobLbl.TextXAlignment = Enum.TextXAlignment.Left
	jobLbl.TextTruncate = Enum.TextTruncate.AtEnd
	jobLbl.ZIndex = 75
	jobLbl.Parent = jobRow
	local copyIdBtn = Instance.new("TextButton")
	copyIdBtn.Size = UDim2.new(0, 58, 1, 0)
	copyIdBtn.Position = UDim2.new(1, -58, 0, 0)
	copyIdBtn.BackgroundColor3 = window.accent
	copyIdBtn.BorderSizePixel = 0
	copyIdBtn.Text = "COPY ID"
	copyIdBtn.TextColor3 = Theme.Text
	copyIdBtn.TextSize = 8
	copyIdBtn.Font = Enum.Font.GothamBold
	copyIdBtn.AutoButtonColor = false
	copyIdBtn.ZIndex = 76
	copyIdBtn.Parent = jobRow
	Corner(copyIdBtn, 5)

	local actGrid = Instance.new("Frame")
	actGrid.Size = UDim2.new(1, 0, 0, 52)
	actGrid.BackgroundTransparency = 1
	actGrid.LayoutOrder = 3
	actGrid.ZIndex = 74
	actGrid.Parent = gameCard
	local agl = Instance.new("UIGridLayout")
	agl.CellSize = UDim2.new(0.5, -3, 0, 23)
	agl.CellPadding = UDim2.new(0, 6, 0, 6)
	agl.FillDirection = Enum.FillDirection.Horizontal
	agl.HorizontalAlignment = Enum.HorizontalAlignment.Center
	agl.SortOrder = Enum.SortOrder.LayoutOrder
	agl.Parent = actGrid
	local function spActionBtn(text, accent)
		local b = Instance.new("TextButton")
		b.BackgroundColor3 = accent and window.accent or Theme.Background
		b.BackgroundTransparency = 0.15
		b.BorderSizePixel = 0
		b.Text = text
		b.TextColor3 = Theme.Text
		b.TextSize = 9
		b.Font = Enum.Font.GothamBold
		b.AutoButtonColor = false
		b.ZIndex = 75
		b.Parent = actGrid
		Corner(b, 6)
		return b
	end
	local bRejoin = spActionBtn("REJOIN", false)
	local bHop = spActionBtn("SERVER HOP", false)
	local bPing = spActionBtn("LOWEST PING", false)
	local bRefresh = spActionBtn("REFRESH LIST", true)

	--// ===== CARD 3: SERVER BROWSER =====
	local srvCard, srvLbl, srvDot = spCard(3, "SERVER BROWSER (0)", nil)

	local sortBar = Instance.new("TextButton")
	sortBar.Size = UDim2.new(1, 0, 0, 24)
	sortBar.BackgroundColor3 = Theme.Background
	sortBar.BackgroundTransparency = 0.2
	sortBar.BorderSizePixel = 0
	sortBar.Text = "SORT: DEFAULT"
	sortBar.TextColor3 = Theme.Text
	sortBar.TextSize = 9
	sortBar.Font = Enum.Font.GothamBold
	sortBar.AutoButtonColor = false
	sortBar.LayoutOrder = 1
	sortBar.ZIndex = 74
	sortBar.Parent = srvCard
	Corner(sortBar, 6)
	registerThemeRef(sortBar, "BackgroundColor3", "Background")
	registerThemeRef(sortBar, "TextColor3", "Text")

	local sortList = Instance.new("Frame")
	sortList.Size = UDim2.new(1, 0, 0, 0)
	sortList.AutomaticSize = Enum.AutomaticSize.Y
	sortList.BackgroundColor3 = Theme.Background
	sortList.BackgroundTransparency = 0.2
	sortList.BorderSizePixel = 0
	sortList.Visible = false
	sortList.LayoutOrder = 2
	sortList.ZIndex = 74
	sortList.Parent = srvCard
	Corner(sortList, 6)
	registerThemeRef(sortList, "BackgroundColor3", "Background")
	local sortListLay = Instance.new("UIListLayout")
	sortListLay.SortOrder = Enum.SortOrder.LayoutOrder
	sortListLay.Parent = sortList

	local sortOptions = { "Default Sort", "Small Servers", "Best Connections" }
	local sortBtns = {}
	local function refreshSortBtns()
		for opt, b in pairs(sortBtns) do
			if b.Parent then
				b.Text = (sp.sortMode == opt) and ("> " .. opt) or opt
				b.TextColor3 = (sp.sortMode == opt) and window.accent or Theme.SubText
			end
		end
	end
	for i, opt in ipairs(sortOptions) do
		local ob = Instance.new("TextButton")
		ob.Size = UDim2.new(1, 0, 0, 22)
		ob.BackgroundTransparency = 1
		ob.BorderSizePixel = 0
		ob.Text = opt
		ob.TextColor3 = Theme.SubText
		ob.TextSize = 10
		ob.Font = Enum.Font.Gotham
		ob.TextXAlignment = Enum.TextXAlignment.Left
		ob.LayoutOrder = i
		ob.ZIndex = 75
		ob.Parent = sortList
		Pad(ob, 0, 8, 0, 8)
		sortBtns[opt] = ob
		Connect(ob.MouseButton1Click, function()
			if Library.Locked then return end
			sp.sortMode = opt
			refreshSortBtns()
			sortBar.Text = "SORT: " .. string.upper(opt)
			sortList.Visible = false
			spRenderServers()
		end, window)
	end
	refreshSortBtns()
	Connect(sortBar.MouseButton1Click, function()
		if Library.Locked then return end
		sortList.Visible = not sortList.Visible
	end, window)

	local fullRow = Instance.new("Frame")
	fullRow.Size = UDim2.new(1, 0, 0, 20)
	fullRow.BackgroundTransparency = 1
	fullRow.LayoutOrder = 3
	fullRow.ZIndex = 74
	fullRow.Parent = srvCard
	local fullLbl = Instance.new("TextLabel")
	fullLbl.Size = UDim2.new(1, -42, 1, 0)
	fullLbl.BackgroundTransparency = 1
	fullLbl.Text = "HIDE FULL SERVERS"
	fullLbl.TextColor3 = Theme.SubText
	fullLbl.TextSize = 9
	fullLbl.Font = Enum.Font.GothamBold
	fullLbl.TextXAlignment = Enum.TextXAlignment.Left
	fullLbl.TextYAlignment = Enum.TextYAlignment.Center
	fullLbl.ZIndex = 75
	fullLbl.Parent = fullRow
	registerThemeRef(fullLbl, "TextColor3", "SubText")
	local fullSw = Instance.new("TextButton")
	fullSw.Size = UDim2.new(0, 30, 0, 15)
	fullSw.Position = UDim2.new(1, -32, 0.5, -8)
	fullSw.BackgroundColor3 = Theme.Border
	fullSw.BorderSizePixel = 0
	fullSw.Text = ""
	fullSw.AutoButtonColor = false
	fullSw.ZIndex = 75
	fullSw.Parent = fullRow
	Corner(fullSw, 99)
	registerThemeRef(fullSw, "BackgroundColor3", "Border")
	local fullKnob = Instance.new("Frame")
	fullKnob.Size = UDim2.new(0, 11, 0, 11)
	fullKnob.Position = UDim2.new(0, 2, 0, 2)
	fullKnob.BackgroundColor3 = Theme.SubText
	fullKnob.BorderSizePixel = 0
	fullKnob.ZIndex = 76
	fullKnob.Parent = fullSw
	Corner(fullKnob, 99)
	registerThemeRef(fullKnob, "BackgroundColor3", "SubText")
	local function refreshFullSw()
		if sp.hideFull then
			Tween(fullSw, .2, {BackgroundColor3 = window.accent})
			Tween(fullKnob, .2, {Position = UDim2.new(1, -13, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1)})
		else
			Tween(fullSw, .2, {BackgroundColor3 = Theme.Border})
			Tween(fullKnob, .2, {Position = UDim2.new(0, 2, 0, 2), BackgroundColor3 = Theme.SubText})
		end
	end
	Connect(fullSw.MouseButton1Click, function()
		if Library.Locked then return end
		sp.hideFull = not sp.hideFull
		refreshFullSw()
		spRenderServers()
	end, window)

	local filterBox = Instance.new("TextBox")
	filterBox.Size = UDim2.new(1, 0, 0, 22)
	filterBox.BackgroundColor3 = Theme.Background
	filterBox.BackgroundTransparency = 0.2
	filterBox.BorderSizePixel = 0
	filterBox.Font = Enum.Font.Gotham
	filterBox.PlaceholderText = "Filter by JobId / paste JobId + Enter to join..."
	filterBox.PlaceholderColor3 = Theme.SubText
	filterBox.Text = ""
	filterBox.TextColor3 = Theme.Text
	filterBox.TextSize = 9
	filterBox.TextXAlignment = Enum.TextXAlignment.Left
	filterBox.ClearTextOnFocus = false
	filterBox.TextTruncate = Enum.TextTruncate.AtEnd
	filterBox.LayoutOrder = 4
	filterBox.ZIndex = 74
	filterBox.Parent = srvCard
	Corner(filterBox, 5)
	registerThemeRef(filterBox, "BackgroundColor3", "Background")
	registerThemeRef(filterBox, "PlaceholderColor3", "SubText")
	registerThemeRef(filterBox, "TextColor3", "Text")
	Pad(filterBox, 0, 8, 0, 8)

	local listHolder = Instance.new("Frame")
	listHolder.Size = UDim2.new(1, 0, 0, 0)
	listHolder.AutomaticSize = Enum.AutomaticSize.Y
	listHolder.BackgroundTransparency = 1
	listHolder.LayoutOrder = 5
	listHolder.ZIndex = 74
	listHolder.Parent = srvCard
	local listHolderLay = Instance.new("UIListLayout")
	listHolderLay.SortOrder = Enum.SortOrder.LayoutOrder
	listHolderLay.Padding = UDim.new(0, 5)
	listHolderLay.Parent = listHolder

	--// ===== DATA: fetch + filter + render =====
	local function spFetchServers()
		local list, seen = {}, {}
		local jobId = tostring(game.JobId)
		if jobId ~= "" then
			list[#list + 1] = {
				id = jobId, playing = #Players:GetPlayers(),
				maxPlayers = Players.MaxPlayers, ping = spMyPing(), fps = 0, isCurrent = true,
			}
			seen[jobId] = true
		end
		local placeId = game.PlaceId
		for _, url in ipairs({
			string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=2&excludeFullGames=false&limit=100", placeId),
			string.format("https://games.roproxy.com/v1/games/%d/servers/Public?sortOrder=2&excludeFullGames=false&limit=100", placeId),
		}) do
			local data = spHttpJson(url)
			if data and #data.data > 0 then
				for _, s in ipairs(data.data) do
					if type(s) == "table" and s.id and #list < 100 then
						local id = tostring(s.id)
						local playing = tonumber(s.playing) or 0
						if playing > 0 and not seen[id] then
							seen[id] = true
							list[#list + 1] = {
								id = id, playing = playing,
								maxPlayers = tonumber(s.maxPlayers) or Players.MaxPlayers,
								ping = math.round(tonumber(s.ping) or 999),
								fps = math.round(tonumber(s.fps) or 0),
								isCurrent = false,
							}
						end
					end
				end
				break
			end
		end
		sp.list = list
		return list
	end

	local function spFiltered()
		local out = {}
		for _, sv in ipairs(sp.list) do
			if sv.isCurrent or (not sp.hideFull) or (sv.playing < sv.maxPlayers) then
				out[#out + 1] = sv
			end
		end
		table.sort(out, function(a, b)
			if a.isCurrent ~= b.isCurrent then return a.isCurrent end
			if sp.sortMode == "Small Servers" then
				if a.playing ~= b.playing then return a.playing < b.playing end
				return a.ping < b.ping
			elseif sp.sortMode == "Best Connections" then
				local pa, pb = a.ping or 999, b.ping or 999
				if pa ~= pb then return pa < pb end
				return (a.fps or 0) > (b.fps or 0)
			end
			if a.playing ~= b.playing then return a.playing > b.playing end
			return a.ping < b.ping
		end)
		return out
	end

	spRenderServers = function()
		if not listHolder or not listHolder.Parent then return end
		for _, ch in ipairs(listHolder:GetChildren()) do
			if ch:IsA("Frame") or ch:IsA("TextLabel") then ch:Destroy() end
		end
		sp.joinBtns = {}
		local q = string.lower(tostring(filterBox.Text or "")):gsub("^%s+", ""):gsub("%s+$", "")
		local jobId = tostring(game.JobId)
		local shown = 0
		for index, sv in ipairs(spFiltered()) do
			if q == "" or string.find(string.lower(sv.id), q, 1, true) then
				shown += 1
				local here = sv.id == jobId
				local ping = tonumber(sv.ping) or 999
				local pingHex = (ping <= 60 and "#2ee66e") or (ping <= 120 and "#ffd147") or (ping <= 200 and "#ffab4f") or "#ff4f6d"
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, 0, 0, 46)
				row.BackgroundColor3 = Theme.Background
				row.BackgroundTransparency = 0.25
				row.BorderSizePixel = 0
				row.LayoutOrder = index
				row.ZIndex = 74
				row.Parent = listHolder
				Corner(row, 7)
				local rst = Stroke(row, here and SP_CYAN or Theme.Border, 1)
				rst.Transparency = here and 0.1 or 0.35
				local stat = Instance.new("TextLabel")
				stat.Size = UDim2.new(1, -106, 0, 15)
				stat.Position = UDim2.new(0, 8, 0, 6)
				stat.BackgroundTransparency = 1
				stat.RichText = true
				stat.Text = string.format("%s  <font color='#00f5c3'><b>%d/%d</b></font>  <font color='%s'><b>%dms</b></font>", spPingEmoji(ping), sv.playing, sv.maxPlayers, pingHex, ping)
				stat.TextColor3 = Theme.SubText
				stat.TextSize = 9
				stat.Font = Enum.Font.GothamBold
				stat.TextXAlignment = Enum.TextXAlignment.Left
				stat.TextYAlignment = Enum.TextYAlignment.Center
				stat.TextTruncate = Enum.TextTruncate.AtEnd
				stat.ZIndex = 75
				stat.Parent = row
				local idL = Instance.new("TextLabel")
				idL.Size = UDim2.new(1, -106, 0, 13)
				idL.Position = UDim2.new(0, 8, 0, 24)
				idL.BackgroundTransparency = 1
				idL.Text = "ID: " .. sv.id
				idL.TextColor3 = here and SP_CYAN or Theme.SubText
				idL.TextSize = 8
				idL.Font = Enum.Font.Code
				idL.TextXAlignment = Enum.TextXAlignment.Left
				idL.TextTruncate = Enum.TextTruncate.AtEnd
				idL.ZIndex = 75
				idL.Parent = row
				local joinB = Instance.new("TextButton")
				joinB.Size = UDim2.new(0, 54, 0, 22)
				joinB.Position = UDim2.new(1, -60, 0.5, -11)
				joinB.BackgroundColor3 = here and Theme.Background or window.accent
				joinB.BorderSizePixel = 0
				joinB.Text = here and "HERE" or "JOIN"
				joinB.TextColor3 = here and SP_CYAN or Theme.Text
				joinB.TextSize = 8
				joinB.Font = Enum.Font.GothamBold
				joinB.AutoButtonColor = false
				joinB.ZIndex = 75
				joinB.Parent = row
				Corner(joinB, 5)
				local copyB = Instance.new("TextButton")
				copyB.Size = UDim2.new(0, 40, 0, 22)
				copyB.Position = UDim2.new(1, -118, 0.5, -11)
				copyB.BackgroundColor3 = Theme.Background
				copyB.BackgroundTransparency = 0.2
				copyB.BorderSizePixel = 0
				copyB.Text = "COPY"
				copyB.TextColor3 = Theme.SubText
				copyB.TextSize = 8
				copyB.Font = Enum.Font.GothamBold
				copyB.AutoButtonColor = false
				copyB.ZIndex = 75
				copyB.Parent = row
				Corner(copyB, 5)
				local idJoin = tostring(sv.id)
				Connect(joinB.MouseButton1Click, function()
					if Library.Locked then return end
					if here then
						Library:Notify("You are already in this server.", 2, "Server Panel", "info")
						return
					end
					Library:Notify("Joining server of this game...", 3, "Server Panel", "log-in")
					pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, idJoin, LocalPlayer) end)
				end, window)
				Connect(copyB.MouseButton1Click, function()
					if Library.Locked then return end
					local ok = copyToClipboard(idJoin)
					Library:Notify(ok and "Server ID copied." or "Clipboard not available.", 2, "Server Panel", ok and "check-circle" or "x-circle")
				end, window)
				if not here then sp.joinBtns[#sp.joinBtns + 1] = joinB end
			end
		end
		if shown == 0 then
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, 0, 0, 18)
			empty.BackgroundTransparency = 1
			empty.Text = "No servers found. Try REFRESH LIST."
			empty.TextColor3 = Theme.SubText
			empty.TextSize = 9
			empty.Font = Enum.Font.Gotham
			empty.TextXAlignment = Enum.TextXAlignment.Left
			empty.LayoutOrder = 9999
			empty.ZIndex = 75
			empty.Parent = listHolder
			registerThemeRef(empty, "TextColor3", "SubText")
		end
		srvLbl.Text = string.format("SERVER BROWSER (%d)", shown)
	end

	local function spRefreshServers(notify)
		if sp.loading then return end
		sp.loading = true
		if bRefresh.Parent then bRefresh.Text = "LOADING..." end
		task.spawn(function()
			pcall(spFetchServers)
			if not window._destroyed then pcall(spRenderServers) end
			if bRefresh.Parent then bRefresh.Text = "REFRESH LIST" end
			sp.loading = false
			if notify and not Library._destroyed then
				Library:Notify(string.format("Loaded %d server(s) for this game.", #sp.list), 3, "Server Panel", "server")
			end
		end)
	end

	Connect(bRefresh.MouseButton1Click, function()
		if Library.Locked then return end
		spRefreshServers(true)
	end, window)
	Connect(bRejoin.MouseButton1Click, function()
		if Library.Locked then return end
		Library:Notify("Rejoining current server...", 3, "Server Panel", "refresh-cw")
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, tostring(game.JobId), LocalPlayer) end)
	end, window)
	Connect(bHop.MouseButton1Click, function()
		if Library.Locked then return end
		Library:Notify("Server hopping...", 3, "Server Panel", "globe")
		task.spawn(function()
			if #sp.list <= 1 then pcall(spFetchServers) end
			for _, sv in ipairs(spFiltered()) do
				if not sv.isCurrent and sv.playing < sv.maxPlayers then
					pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, sv.id, LocalPlayer) end)
					return
				end
			end
			pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
		end)
	end, window)
	Connect(bPing.MouseButton1Click, function()
		if Library.Locked then return end
		Library:Notify("Finding lowest ping server...", 3, "Server Panel", "gauge")
		task.spawn(function()
			if #sp.list <= 1 then pcall(spFetchServers) end
			local best
			for _, sv in ipairs(sp.list) do
				if not sv.isCurrent and sv.playing < sv.maxPlayers then
					if not best or (sv.ping or 999) < (best.ping or 999) then best = sv end
				end
			end
			if best then
				pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, best.id, LocalPlayer) end)
			else
				Library:Notify("No alternative servers available right now.", 3, "Server Panel", "x-circle")
			end
		end)
	end, window)
	Connect(copyIdBtn.MouseButton1Click, function()
		if Library.Locked then return end
		local id = tostring(game.JobId)
		if id == "" then
			Library:Notify("No server ID in this instance.", 2, "Server Panel", "x-circle")
			return
		end
		local ok = copyToClipboard(id)
		Library:Notify(ok and "Server ID copied." or "Clipboard not available.", 2, "Server Panel", ok and "check-circle" or "x-circle")
	end, window)

	Connect(filterBox:GetPropertyChangedSignal("Text"), function()
		spRenderServers()
	end, window)
	Connect(filterBox.FocusLost, function(enter)
		if not enter or Library.Locked then return end
		local txt = tostring(filterBox.Text or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if #txt >= 24 and string.find(txt, "-", 1, true) then
			Library:Notify("Joining server: " .. txt, 3, "Server Panel", "log-in")
			pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, txt, LocalPlayer) end)
		end
	end, window)

	--// ===== collapse + drag + layout =====
	local function spResize(instant)
		if not frame.Parent then return end
		local h = SP_HEADER_H
		if sp.open and bodyList then
			h = SP_HEADER_H + 2 + math.min(bodyList.AbsoluteContentSize.Y + 10, SP_MAX_BODY)
		end
		local target = UDim2.new(0, SP_W, 0, h)
		if instant then
			frame.Size = target
		else
			Tween(frame, 0.22, {Size = target})
		end
	end
	local function spSetOpen(on, instant)
		sp.open = on and true or false
		if scroll then
			if sp.open then
				scroll.Visible = true
			else
				task.delay(0.24, function()
					if scroll.Parent and not sp.open then scroll.Visible = false end
				end)
			end
		end
		if spChevron then Tween(spChevron, 0.22, {Rotation = sp.open and 90 or -90}) end
		spResize(instant)
	end
	window._spSetOpen = spSetOpen
	Connect(bodyList:GetPropertyChangedSignal("AbsoluteContentSize"), function()
		if sp.open and frame.Parent then spResize(true) end
	end, window)

	local function spSaveLayout()
		Library._layout.ServerPanel = {
			X = math.floor(frame.Position.X.Offset),
			Y = math.floor(frame.Position.Y.Offset),
			Open = sp.open,
		}
		Library:_markLayoutDirty()
	end
	local spDrag, spStart, spMoved = false, nil, 0
	local spOrigX, spOrigY = -300, 92
	Connect(header.InputBegan, function(inp)
		if Library.Locked then return end
		if isPressInput(inp) then
			spDrag = true
			spMoved = 0
			spStart = inp.Position
			spOrigX = frame.Position.X.Offset
			spOrigY = frame.Position.Y.Offset
		end
	end, window)
	Connect(UserInputService.InputChanged, function(inp)
		if spDrag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			local d = inp.Position - spStart
			spMoved = math.max(spMoved, math.abs(d.X) + math.abs(d.Y))
			frame.Position = UDim2.new(0.5, spOrigX + d.X, 0, spOrigY + d.Y)
		end
	end, window)
	Connect(UserInputService.InputEnded, function(inp)
		if isPressInput(inp) then
			if spDrag and spMoved > 6 then spSaveLayout() end
			spDrag = false
		end
	end, window)
	Connect(header.MouseButton1Click, function()
		if Library.Locked then return end
		if spMoved > 6 then return end
		spSetOpen(not sp.open)
		spSaveLayout()
	end, window)

	window:onAccent(function(c)
		if bRefresh.Parent then bRefresh.BackgroundColor3 = c end
		if copyIdBtn.Parent then
			copyIdBtn.BackgroundColor3 = c
			copyIdBtn.TextColor3 = contrastOn(c)
		end
		if srvDot and srvDot.Parent then srvDot.BackgroundColor3 = c end
		for _, jb in ipairs(sp.joinBtns or {}) do
			if jb.Parent then
				jb.BackgroundColor3 = c
				jb.TextColor3 = contrastOn(c)
			end
		end
	end)

	--// live profile stats (players + own ping)
	task.spawn(function()
		while frame.Parent do
			task.wait(1)
			if window._destroyed or Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
			if profStats.Parent then
				local pc = #Players:GetPlayers()
				local mp = 0
				pcall(function() mp = Players.MaxPlayers end)
				profStats.Text = string.format("PLAYERS: %d/%d   PING: %d ms", pc, (mp and mp > 0) and mp or pc, currentPing or 0)
			end
		end
	end)

	function window:SetServerPanelVisible(v)
		sp.visible = v and true or false
		if frame.Parent then frame.Visible = sp.visible end
	end
	function window:ToggleServerPanel(force)
		spSetOpen((force == nil) and not sp.open or force)
	end

	task.defer(function()
		local L = Library._layout
		if L and L.ServerPanel and frame.Parent then
			frame.Position = UDim2.new(0.5, L.ServerPanel.X or -300, 0, L.ServerPanel.Y or 92)
		end
	end)
	spSetOpen(true, true)
	task.defer(function() if frame.Parent then spResize(true) end end)
	task.delay(1.2, function()
		if not window._destroyed then spRefreshServers(false) end
	end)
end
--// WINDOW LOCK OVERLAY + UNLOCK PILL  [LOCK FIX]
local function buildWindowLockOverlay(window)
	local main = window._main
	if not main then return end
	local registerThemeRef = window._registerThemeRef

	local ov = Instance.new("Frame")
	ov.Name = "WindowLockOverlay"
	ov.Size = UDim2.new(1, 0, 1, 0)
	ov.BackgroundColor3 = Theme.Background
	ov.BackgroundTransparency = 0.55
	ov.BorderSizePixel = 0
	ov.Visible = Library.Locked and true or false
	ov.Active = true
	ov.ZIndex = 300
	ov.Parent = main
	Corner(ov, 12)
	local ovIcon = makeIcon(ov, "lock", UDim2.new(0, 26, 0, 26), UDim2.new(0.5, -13, 0.5, -34), Theme.SubText)
	if ovIcon then ovIcon.ZIndex = 301 end
	local ovText = Instance.new("TextLabel")
	ovText.Size = UDim2.new(1, -20, 0, 14)
	ovText.Position = UDim2.new(0, 10, 0.5, 0)
	ovText.BackgroundTransparency = 1
	ovText.Text = "CONTROLS ARE LOCKED"
	ovText.TextColor3 = Theme.SubText
	ovText.TextSize = 11
	ovText.Font = Enum.Font.GothamBold
	ovText.TextXAlignment = Enum.TextXAlignment.Center
	ovText.TextYAlignment = Enum.TextYAlignment.Center
	ovText.ZIndex = 301
	ovText.Parent = ov
	registerThemeRef(ovText, "TextColor3", "SubText")
	Connect(ov.InputBegan, function(inp)
		if not Library.Locked then return end
		if isPressInput(inp) then
			local now = os.clock()
			if now - lockNotifyAt > 1.2 then
				lockNotifyAt = now
				Library:Notify("Controls are LOCKED. Click UNLOCK at the top of the window.", 3, "Locked", "lock")
			end
		end
	end, window)
	window._winLockOverlay = ov

	local pill = Instance.new("TextButton")
	pill.Name = "UnlockPill"
	pill.AnchorPoint = Vector2.new(0.5, 0)
	pill.Position = UDim2.new(0.5, 0, 0, 66)
	pill.Size = UDim2.new(0, 120, 0, 26)
	pill.BackgroundColor3 = window.accent
	pill.BorderSizePixel = 0
	pill.Text = "UNLOCK"
	pill.TextColor3 = contrastOn(window.accent)
	pill.TextSize = 11
	pill.Font = Enum.Font.GothamBold
	pill.AutoButtonColor = false
	pill.ZIndex = 302
	pill.Visible = Library.Locked and true or false
	pill.Parent = main
	Corner(pill, 99)
	window:onAccent(function(c)
		if pill.Parent then
			pill.BackgroundColor3 = c
			pill.TextColor3 = contrastOn(c)
		end
	end)
	Connect(pill.MouseButton1Click, function()
		if not Library.Locked then return end
		Library:SetLocked(false)
		local el = Library._elements["RoNet_Locked"]
		if el and el.Object then pcall(function() el.Object:Set(false) end) end
		Library:Notify("Controls unlocked.", 3, "Locked", "unlock")
	end, window)
	window._winUnlockPill = pill
end

--// ==========================================================
--// CLOSE CONFIRM + TOGGLE KEY
--// ==========================================================
local function buildCloseConfirm(window, config)
	window.confirmTitle = config.ConfirmTitle or "System"
	window.confirmSubtitle = config.ConfirmSubtitle or "You are about to close this window. This action cannot be undone and all unsaved changes will be lost."
	function window:SetConfirmText(title, subtitle)
		if title ~= nil then self.confirmTitle = tostring(title) end
		if subtitle ~= nil then self.confirmSubtitle = tostring(subtitle) end
	end
	local CONFIRM_COOLDOWN = 3
	local function showCloseConfirmation()
		if window._destroyed then return end
		if Library.Locked then
			Library:Notify("Controls are LOCKED. Click UNLOCK at the top of the window.", 3, "Locked", "lock")
			return
		end
		if Library._confirmOpen or Library._actionOpen then return end
		if window._closeSearchResults then window._closeSearchResults() end
		local cd = window._closeButtonData
		if cd and cd.btn and cd.btn.Parent then
			pcall(function() Tween(cd.btn, .15, {BackgroundColor3 = Theme.Element}) end)
			if cd.lines then
				for _, l in ipairs(cd.lines) do pcall(function() Tween(l, .15, {BackgroundColor3 = Theme.SubText}) end) end
			end
		end
		window._showActionConfirm({
			Title = window.confirmTitle or "System",
			Content = window.confirmSubtitle or "",
			Icon = "x-circle",
			Cooldown = CONFIRM_COOLDOWN,
			AccentColor = window._getCloseColor(),
			HoverColor = window._getCloseHoverColor(),
			PressColor = window._getClosePressedColor(),
			TextColor = window._getCloseTextColor(),
			FixedColor = window.closeColor ~= nil,
			YesText = "YES",
			NoText = "NO",
			OnYes = function() window:Destroy() end,
		})
	end
	Connect(window._closeButton.MouseButton1Click, showCloseConfirmation, window)
	Connect(UserInputService.InputBegan, function(inp, gp)
		if gp then return end
		if Library._confirmOpen or Library._actionOpen then return end
		if inp.KeyCode == Library.ToggleKey then window:Toggle() end
	end, window)
end

--// ==========================================================
--// LAYOUT V2 [2] + SEQUENTIAL INTRO [9] + VISIBILITY REFRESH
--// [1] Mini restore now goes through _applyMiniLayout (clamped)
--// ==========================================================
local function buildLayoutAndIntro(window)
	local main = window._main

	function window:_applyLayout()
		local L = Library._layout or {}
		if L.Main then
			if L.Main.X and L.Main.Y then
				self.offset = Vector2.new(L.Main.X, L.Main.Y)
				main.Position = UDim2.new(0.5, L.Main.X, 0.5, L.Main.Y)
			end
			if L.Main.W and L.Main.H then
				local w = math.clamp(L.Main.W, 540, 1100)
				local h = math.clamp(L.Main.H, 380, 760)
				main.Size = UDim2.new(0, w, 0, h)
				self._openSize = main.Size
			end
		end
		if L.QuickBar and self._qbFrame then
			self._qbFrame.Position = UDim2.new(0.5, L.QuickBar.X or 0, 0, L.QuickBar.Y or 92)
			if L.QuickBar.Open ~= nil and self._qbSetOpen then
				self._qbSetOpen(L.QuickBar.Open, true)
			end
		end
		if L.NetBar and self._nsbFrame then
			self._nsbFrame.Position = UDim2.new(0.5, L.NetBar.X or 0, 0, L.NetBar.Y or 130)
			if L.NetBar.Open ~= nil and self._nsbSetOpen then
				self._nsbSetOpen(L.NetBar.Open, true)
			end
		end
		if L.ServerPanel and self._spFrame then
			self._spFrame.Position = UDim2.new(0.5, L.ServerPanel.X or -300, 0, L.ServerPanel.Y or 92)
			if L.ServerPanel.Open ~= nil and self._spSetOpen then
				self._spSetOpen(L.ServerPanel.Open, true)
			end
		end
		-- [1] safe mini restore (validated + clamped + visible)
		if self._applyMiniLayout then
			pcall(function() self:_applyMiniLayout(L.Mini) end)
		end
	end

	function window:ResetLayout()
		if self._destroyed then return end
		Library._layout.QuickBar = nil
		Library._layout.NetBar = nil
		Library._layout.ServerPanel = nil
		Library._layout.Main = nil
		self.offset = Vector2.new(0, 0)
		self._openSize = UDim2.new(0, 660, 0, 460)
		if main and main.Parent then
			main.Position = UDim2.new(0.5, 0, 0.5, 0)
			main.Size = self._openSize
		end
		if self.ResetMiniPosition then
			pcall(function() self:ResetMiniPosition() end)
		end
		if self._qbFrame and self._qbFrame.Parent then self._qbFrame.Position = UDim2.new(0.5, 0, 0, 92) end
		if self._nsbFrame and self._nsbFrame.Parent then self._nsbFrame.Position = UDim2.new(0.5, 0, 0, 130) end
		if self._spFrame and self._spFrame.Parent then self._spFrame.Position = UDim2.new(0.5, -300, 0, 92) end
		Library:_markLayoutDirty()
	end

	-- [9] reveal queued tabs one-by-one (staggered, anti-lag)
	function window:_PlayIntro()
		if self._introDone or self._introPlaying then return end
		self._introPlaying = true
		task.spawn(function()
			local queue = self._tabQueue
			table.sort(queue, function(a, b)
				return (a.btn and a.btn.LayoutOrder or 0) < (b.btn and b.btn.LayoutOrder or 0)
			end)
			for _, entry in ipairs(queue) do
				if self._destroyed then return end
				if entry.btn and entry.btn.Parent then
					entry.btn.Visible = true
					local sc = entry.btn:FindFirstChildOfClass("UIScale")
					if not sc then
						sc = Instance.new("UIScale")
						sc.Parent = entry.btn
					end
					sc.Scale = 0.9
					Tween(sc, 0.25, {Scale = 1}, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
				end
				if self.currentTab == entry.content and entry.content and entry.content.Parent then
					entry.content.Visible = true
					revealChildren(entry.content, 0.02)
				end
				task.wait(0.12)
			end
			self._tabQueue = {}
			self._introPlaying = false
			self._introDone = true
		end)
	end

	-- [2] visibility refresh: panels re-read saved flags after load
	function window:_refreshVisibility()
		local function flagVal(flag)
			local v = Library.Flags[flag]
			if v == nil then return nil end
			return v and true or false
		end
		local kb = flagVal("RN_ShowKeybindList")
		if kb ~= nil and self.ToggleKeybindList then pcall(function() self:ToggleKeybindList(kb) end) end
		local qb = flagVal("RN_ShowQuickBar")
		if qb ~= nil and self.SetQuickBarVisible then pcall(function() self:SetQuickBarVisible(qb) end) end
		local ns = flagVal("RN_ShowNetStats")
		if ns ~= nil and self.SetNetStatsBarVisible then pcall(function() self:SetNetStatsBarVisible(ns) end) end
		local spv = flagVal("RN_ShowServerPanel")
		if spv ~= nil and self.SetServerPanelVisible then pcall(function() self:SetServerPanelVisible(spv) end) end
	end
end

--// ==========================================================
--// PANELS ORCHESTRATOR
--// ==========================================================
function Library:_BuildWindowPanels(window, config)
	buildActionConfirm(window)
	buildMiniToggle(window)
	buildQuickBar(window, config)
	buildNetBar(window, config)
	buildServerPanel(window, config)
	buildWindowLockOverlay(window)
	buildCloseConfirm(window, config)
	buildLayoutAndIntro(window)
	task.defer(function() if not window._destroyed then window:_applyLayout() end end)
end

--// ==========================================================
--// BUILT-IN TABS — each builder is its own function [3]
--// ==========================================================

--// ---------- HOME TAB  [7] Coming Soon ----------
local function buildHomeTab(window, config)
	local registerThemeRef = window._registerThemeRef
	local homeTab = window:CreateTab(config.InfoTabName or "Home", "home")
	homeTab.btn.LayoutOrder = -100
	homeTab.content.LayoutOrder = -100

	local function infoRow(height)
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, 0, 0, height)
		row.BackgroundTransparency = 1
		row.Parent = homeTab.content
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 8)
		lay.Parent = row
		return row
	end
	local function infoCard(parent, titleText, iconName, height, scaleX, offsetX)
		local card = Instance.new("Frame")
		card.Size = UDim2.new(scaleX or 0.5, offsetX or -4, 0, height)
		card.BackgroundColor3 = Theme.Element
		card.BorderSizePixel = 0
		card.ZIndex = 1
		card.Parent = parent
		Corner(card, 8)
		registerThemeRef(card, "BackgroundColor3", "Element")
		local st = Stroke(card, Theme.Border, Theme.ElementBorderThickness)
		registerThemeRef(st, "Color", "Border")
		local ic = makeIcon(card, iconName, UDim2.new(0, 14, 0, 14), UDim2.new(0, 10, 0, 9), window.accent)
		if ic then
			ic.ZIndex = 2
			window:onAccent(function(c) if ic.Parent then ic.ImageColor3 = c end end)
		end
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, -34, 0, 16)
		t.Position = UDim2.new(0, 30, 0, 8)
		t.BackgroundTransparency = 1
		t.Text = tostring(titleText or ""):upper()
		t.TextColor3 = Theme.SubText
		t.TextSize = 10
		t.Font = Enum.Font.GothamBold
		t.TextXAlignment = Enum.TextXAlignment.Left
		t.TextYAlignment = Enum.TextYAlignment.Center
		t.TextTruncate = Enum.TextTruncate.AtEnd
		t.ZIndex = 2
		t.Parent = card
		registerThemeRef(t, "TextColor3", "SubText")
		local body = Instance.new("Frame")
		body.Size = UDim2.new(1, -16, 1, -30)
		body.Position = UDim2.new(0, 8, 0, 28)
		body.BackgroundTransparency = 1
		body.ZIndex = 2
		body.Parent = card
		return card, body
	end
	local function infoButtonRow(parent, posY, height)
		local r = Instance.new("Frame")
		r.Size = UDim2.new(1, 0, 0, height or 24)
		r.Position = UDim2.new(0, 0, 0, posY)
		r.BackgroundTransparency = 1
		r.ZIndex = 3
		r.Parent = parent
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 6)
		lay.Parent = r
		return r
	end
	local function infoButton(parent, text, order, callback)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.5, -3, 1, 0)
		b.LayoutOrder = order or 1
		b.BackgroundColor3 = Theme.Background
		b.BorderSizePixel = 0
		b.Text = text
		b.TextColor3 = Theme.Text
		b.TextSize = 10
		b.Font = Enum.Font.GothamBold
		b.AutoButtonColor = false
		b.ZIndex = 4
		b.Parent = parent
		Corner(b, 5)
		registerThemeRef(b, "BackgroundColor3", "Background")
		registerThemeRef(b, "TextColor3", "Text")
		local bs = Stroke(b, Theme.Border, 1)
		registerThemeRef(bs, "Color", "Border")
		Connect(b.MouseEnter, function() Tween(b, .15, {BackgroundColor3 = Theme.ElementHover}) end, window)
		Connect(b.MouseLeave, function() Tween(b, .15, {BackgroundColor3 = Theme.Background}) end, window)
		Connect(b.MouseButton1Click, function()
			if Library.Locked then return end
			if callback then task.spawn(callback) end
		end, window)
		return b
	end
	local function infoLabel(parent, posY, height, textSize, font, themeKey, truncate)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(1, 0, 0, height)
		l.Position = UDim2.new(0, 0, 0, posY)
		l.BackgroundTransparency = 1
		l.TextColor3 = Theme[themeKey] or Theme.Text
		l.TextSize = textSize
		l.Font = font
		l.TextXAlignment = Enum.TextXAlignment.Left
		l.TextYAlignment = Enum.TextYAlignment.Center
		if truncate then l.TextTruncate = Enum.TextTruncate.AtEnd end
		l.ZIndex = 3
		l.Parent = parent
		registerThemeRef(l, "TextColor3", themeKey or "Text")
		return l
	end
	local function makeSparkline(parent, barCount)
		barCount = barCount or 22
		local holder = Instance.new("Frame")
		holder.Size = UDim2.new(1, 0, 0, 16)
		holder.BackgroundTransparency = 1
		holder.ClipsDescendants = true
		holder.ZIndex = 3
		holder.Parent = parent
		local lay = Instance.new("UIListLayout")
		lay.FillDirection = Enum.FillDirection.Horizontal
		lay.SortOrder = Enum.SortOrder.LayoutOrder
		lay.Padding = UDim.new(0, 2)
		lay.VerticalAlignment = Enum.VerticalAlignment.Bottom
		lay.Parent = holder
		local bars = {}
		for i = 1, barCount do
			local bar = Instance.new("Frame")
			bar.Size = UDim2.new(1 / barCount, -2, 0.08, 0)
			bar.BackgroundColor3 = window.accent
			bar.BorderSizePixel = 0
			bar.LayoutOrder = i
			bar.Parent = holder
			Corner(bar, 1)
			bars[i] = bar
		end
		window:onAccent(function(c)
			for _, bar in ipairs(bars) do if bar.Parent then bar.BackgroundColor3 = c end end
		end)
		local history = {}
		local spark = {}
		function spark:Push(value, maxV)
			table.insert(history, tonumber(value) or 0)
			if #history > barCount then table.remove(history, 1) end
			maxV = math.max(tonumber(maxV) or 1, 1)
			for i = 1, barCount do
				local idx = #history - barCount + i
				local v = (idx >= 1) and history[idx] or 0
				local rel = math.clamp(v / maxV, 0.06, 1)
				bars[i].Size = UDim2.new(1 / barCount, -2, rel, 0)
			end
		end
		return spark, holder
	end

	--// GRUP A: Operator + Place
	do
		local MarketplaceService = game:GetService("MarketplaceService")
		local row1 = infoRow(150)
		local opCard, opBody = infoCard(row1, "Operator", "user", 150, 0.5, -4)
		local avatar = Instance.new("ImageLabel")
		avatar.Size = UDim2.new(0, 44, 0, 44)
		avatar.BackgroundColor3 = Theme.Background
		avatar.BorderSizePixel = 0
		avatar.ZIndex = 3
		avatar.Parent = opBody
		Corner(avatar, 99)
		registerThemeRef(avatar, "BackgroundColor3", "Background")
		registerRGB(Stroke(avatar, Color3.new(1, 1, 1), 2))
		pcall(function() avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=420&h=420" end)
		local opName = infoLabel(opBody, 0, 16, 12, Enum.Font.GothamBold, "Text", true)
		opName.Position = UDim2.new(0, 52, 0, 0)
		opName.Size = UDim2.new(1, -52, 0, 16)
		opName.Text = LocalPlayer.DisplayName
		local opUser = infoLabel(opBody, 17, 13, 10, Enum.Font.Gotham, "SubText", true)
		opUser.Position = UDim2.new(0, 52, 0, 17)
		opUser.Size = UDim2.new(1, -52, 0, 13)
		opUser.Text = "@" .. LocalPlayer.Name
		local opId = infoLabel(opBody, 31, 13, 10, Enum.Font.Gotham, "SubText", true)
		opId.Position = UDim2.new(0, 52, 0, 31)
		opId.Size = UDim2.new(1, -52, 0, 13)
		opId.Text = "UserId " .. tostring(LocalPlayer.UserId)
		local opActionRow = infoButtonRow(opBody, 58, 24)
		infoButton(opActionRow, "Server Hop", 1, function() serverHop() end)
		infoButton(opActionRow, "Reset Player", 2, function() resetPlayer() end)
		local opBtnRow = infoButtonRow(opBody, 86, 24)
		infoButton(opBtnRow, "Copy UserId", 1, function()
			local ok = copyToClipboard(tostring(LocalPlayer.UserId))
			Library:Notify(ok and ("UserId copied: " .. LocalPlayer.UserId) or "Clipboard is not available in this executor", 3, "Operator", ok and "check-circle" or "x-circle")
		end)
		infoButton(opBtnRow, "Copy Name", 2, function()
			local ok = copyToClipboard(LocalPlayer.Name)
			Library:Notify(ok and ("Name copied: " .. LocalPlayer.Name) or "Clipboard is not available in this executor", 3, "Operator", ok and "check-circle" or "x-circle")
		end)

		local plCard, plBody = infoCard(row1, "Place", "map-pin", 150, 0.5, -4)
		local placeId = game.PlaceId or 0
		local plName = infoLabel(plBody, 0, 16, 12, Enum.Font.GothamBold, "Text", true)
		plName.Text = "Loading place..."
		task.spawn(function()
			local name = "Unknown Place"
			pcall(function()
				local productInfo = MarketplaceService:GetProductInfo(placeId)
				if productInfo and productInfo.Name then name = productInfo.Name end
			end)
			if plName.Parent and not window._destroyed then plName.Text = name end
		end)
		local plId = infoLabel(plBody, 18, 13, 10, Enum.Font.Gotham, "SubText", true)
		plId.Text = "PlaceId " .. tostring(placeId)
		local plJob = infoLabel(plBody, 33, 13, 10, Enum.Font.Gotham, "SubText", true)
		plJob.Text = "JobId " .. tostring(game.JobId or "Unknown")
		local plDivider = Instance.new("Frame")
		plDivider.Size = UDim2.new(1, 0, 0, 1)
		plDivider.Position = UDim2.new(0, 0, 0, 52)
		plDivider.BackgroundColor3 = Theme.Border
		plDivider.BorderSizePixel = 0
		plDivider.ZIndex = 3
		plDivider.Parent = plBody
		registerThemeRef(plDivider, "BackgroundColor3", "Border")
		local plBtnRowA = infoButtonRow(plBody, 58, 24)
		infoButton(plBtnRowA, "Rejoin Server", 1, function()
			Library:Notify("Rejoining server...", 3, "Place", "refresh-cw")
			local ok, err = rejoinServer()
			if not ok then Library:Notify("Rejoin Failed: " .. tostring(err), 4, "Place", "x-circle") end
		end)
		infoButton(plBtnRowA, "Copy Job ID", 2, function()
			local ok = copyToClipboard(tostring(game.JobId))
			Library:Notify(ok and "Job ID copied." or "Clipboard not available", 3, "Place", ok and "check-circle" or "x-circle")
		end)
		local plBtnRowB = infoButtonRow(plBody, 86, 24)
		infoButton(plBtnRowB, "Copy PlaceId", 1, function()
			local ok = copyToClipboard(tostring(game.PlaceId))
			Library:Notify(ok and ("PlaceId copied: " .. game.PlaceId) or "Clipboard not available", 3, "Place", ok and "check-circle" or "x-circle")
		end)
		infoButton(plBtnRowB, "Copy Join Script", 2, function()
			local ok = copyToClipboard(joinScriptText())
			Library:Notify(ok and "Join script copied." or "Clipboard not available", 3, "Place", ok and "check-circle" or "x-circle")
		end)
	end

	--// GRUP B: Stats + update loop
	do
		local row2 = infoRow(86)
		local fpsCard, fpsBody = infoCard(row2, "Frame Rate", "activity", 86, 1 / 3, -6)
		local fpsValue = infoLabel(fpsBody, 2, 20, 16, Enum.Font.GothamBlack, "Text", false)
		fpsValue.Text = "-- FPS"
		window:onAccent(function(c) if fpsValue.Parent then fpsValue.TextColor3 = c end end)
		local fpsSpark, fpsHolder = makeSparkline(fpsBody, 22)
		fpsHolder.Position = UDim2.new(0, 0, 1, -16)
		local pingCard, pingBody = infoCard(row2, "Network Ping", "wifi", 86, 1 / 3, -6)
		local pingValue = infoLabel(pingBody, 2, 20, 16, Enum.Font.GothamBlack, "Text", false)
		pingValue.Text = "-- ms"
		window:onAccent(function(c) if pingValue.Parent then pingValue.TextColor3 = c end end)
		local pingSpark, pingHolder = makeSparkline(pingBody, 22)
		pingHolder.Position = UDim2.new(0, 0, 1, -16)
		local sesCard, sesBody = infoCard(row2, "Session & Server", "clock", 86, 1 / 3, -6)
		local sesValue = infoLabel(sesBody, 0, 18, 14, Enum.Font.GothamBold, "Text", false)
		sesValue.Text = "0h 00m 00s"
		local sesPlayers = infoLabel(sesBody, 20, 13, 10, Enum.Font.Gotham, "SubText", true)
		sesPlayers.Text = "Players: --/--"
		local sesServer = infoLabel(sesBody, 34, 13, 10, Enum.Font.Gotham, "SubText", true)
		sesServer.Text = "Server up: --"
		task.spawn(function()
			while homeTab.content.Parent do
				task.wait(1)
				if window._destroyed or Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
				if not fpsValue.Parent then return end
				local fps = tonumber(currentFps) or 0
				local ping = tonumber(currentPing) or 0
				fpsValue.Text = math.min(fps, 999) .. " FPS"
				pingValue.Text = ping .. " ms"
				fpsSpark:Push(fps, math.max(120, fps))
				pingSpark:Push(ping, math.max(200, ping))
				sesValue.Text = formatDuration(os.clock() - (Library.SessionStart or 0))
				local pc = #Players:GetPlayers()
				local mp = 0
				pcall(function() mp = Players.MaxPlayers end)
				sesPlayers.Text = "Players: " .. pc .. "/" .. ((mp and mp > 0) and mp or pc)
				local up = 0
				pcall(function() up = workspace.DistributedGameTime end)
				sesServer.Text = "Server up: " .. formatDuration(up)
			end
		end)
	end

	--// [7] GRUP C: COMING SOON (replaces the dead Website card)
	do
		local row4 = infoRow(64)
		local webCard, webBody = infoCard(row4, "Website", "globe", 64, 1, 0)
		local badge = Instance.new("Frame")
		badge.Name = "ComingSoonBadge"
		badge.AnchorPoint = Vector2.new(0.5, 0.5)
		badge.Position = UDim2.new(0.5, 0, 0.5, -6)
		badge.Size = UDim2.new(0, 150, 0, 24)
		badge.BackgroundColor3 = window.accent
		badge.BorderSizePixel = 0
		badge.ZIndex = 4
		badge.Parent = webBody
		Corner(badge, 99)
		local badgeScale = Instance.new("UIScale")
		badgeScale.Scale = 1
		badgeScale.Parent = badge
		local badgeIcon = makeIcon(badge, "sparkles", UDim2.new(0, 12, 0, 12), UDim2.new(0, 12, 0.5, -6), contrastOn(window.accent))
		if badgeIcon then badgeIcon.ZIndex = 5 end
		local badgeLbl = Instance.new("TextLabel")
		badgeLbl.Size = UDim2.new(1, -30, 1, 0)
		badgeLbl.Position = UDim2.new(0, 26, 0, 0)
		badgeLbl.BackgroundTransparency = 1
		badgeLbl.Text = "COMING SOON"
		badgeLbl.TextColor3 = contrastOn(window.accent)
		badgeLbl.TextSize = 11
		badgeLbl.Font = Enum.Font.GothamBlack
		badgeLbl.TextXAlignment = Enum.TextXAlignment.Center
		badgeLbl.TextYAlignment = Enum.TextYAlignment.Center
		badgeLbl.ZIndex = 5
		badgeLbl.Parent = badge
		window:onAccent(function(c)
			badge.BackgroundColor3 = c
			local tc = contrastOn(c)
			badgeLbl.TextColor3 = tc
			if badgeIcon then badgeIcon.ImageColor3 = tc end
		end)
		local soonMsg = Instance.new("TextLabel")
		soonMsg.Size = UDim2.new(1, 0, 0, 12)
		soonMsg.Position = UDim2.new(0, 0, 1, -12)
		soonMsg.BackgroundTransparency = 1
		soonMsg.Text = ""
		soonMsg.TextColor3 = Theme.SubText
		soonMsg.TextSize = 10
		soonMsg.Font = Enum.Font.Gotham
		soonMsg.TextXAlignment = Enum.TextXAlignment.Center
		soonMsg.TextYAlignment = Enum.TextYAlignment.Center
		soonMsg.ZIndex = 3
		soonMsg.Parent = webBody
		registerThemeRef(soonMsg, "TextColor3", "SubText")
		task.spawn(function()
			while badge.Parent do
				if window._destroyed or Library._destroyed then return end
				Tween(badgeScale, 0.8, {Scale = 1.05}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(0.82)
				if not badge.Parent then return end
				Tween(badgeScale, 0.8, {Scale = 1}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
				task.wait(0.82)
			end
		end)
	end
end

--// ---------- INTERFACE TAB  [2] flag-driven visibility ----------
local function buildInterfaceTab(window, config)
	local InterfaceTab = window:CreateTab(config.InterfaceTabName or "Interface", "eye")
	InterfaceTab.btn.LayoutOrder = 9996
	InterfaceTab.content.LayoutOrder = 9996
	local IS_MOBILE = UserInputService.TouchEnabled and not UserInputService.MouseEnabled

	local function flagVal(flag, default)
		local v = Library.Flags[flag]
		if v == nil then return default end
		return v and true or false
	end
	local function applyVis()
		pcall(function() window:ToggleKeybindList(flagVal("RN_ShowKeybindList", not IS_MOBILE)) end)
		if window.SetQuickBarVisible then
			pcall(function() window:SetQuickBarVisible(flagVal("RN_ShowQuickBar", not IS_MOBILE)) end)
		end
		if window.SetNetStatsBarVisible then
			pcall(function() window:SetNetStatsBarVisible(flagVal("RN_ShowNetStats", not IS_MOBILE)) end)
		end
		if window.SetServerPanelVisible then
			pcall(function() window:SetServerPanelVisible(flagVal("RN_ShowServerPanel", true)) end)
		end
	end

	InterfaceTab:CreateSection("Interface")
	InterfaceTab:CreateKeybind({
		Name = "Hide/Show Interface", Icon = "eye", Flag = "Bind_ToggleUI",
		CurrentKeybind = Enum.KeyCode.RightControl, Tooltip = "Toggle the whole interface",
		Callback = function() window:Toggle() end,
	})
	InterfaceTab:CreateSection("Visibility")
	InterfaceTab:CreateToggle({
		Name = "Show Keybind List", Icon = "key", Flag = "RN_ShowKeybindList", Default = not IS_MOBILE,
		Tooltip = "Show/hide the floating Keybinds panel",
		Callback = function(v) pcall(function() window:ToggleKeybindList(v) end) end,
	})
	InterfaceTab:CreateToggle({
		Name = "Show Quick Bar 1", Icon = "gauge", Flag = "RN_ShowQuickBar", Default = not IS_MOBILE,
		Tooltip = "Show/hide the floating Quick Bar panel",
		Callback = function(v) if window.SetQuickBarVisible then window:SetQuickBarVisible(v) end end,
	})
	InterfaceTab:CreateToggle({
		Name = "Show Net Performance", Icon = "activity", Flag = "RN_ShowNetStats", Default = not IS_MOBILE,
		Tooltip = "Show/hide the Net performance panel",
		Callback = function(v) if window.SetNetStatsBarVisible then window:SetNetStatsBarVisible(v) end end,
	})
	InterfaceTab:CreateToggle({
		Name = "Show Server Panel", Icon = "server", Flag = "RN_ShowServerPanel", Default = true,
		Tooltip = "Show/hide the floating Server Panel (servers of the game you are playing)",
		Callback = function(v) if window.SetServerPanelVisible then window:SetServerPanelVisible(v) end end,
	})
	InterfaceTab:CreateButton({
		Name = "Hide All Floating Panels", Icon = "eye-off",
		Callback = function()
			for _, flag in ipairs({"RN_ShowKeybindList", "RN_ShowQuickBar", "RN_ShowNetStats", "RN_ShowServerPanel"}) do
				local el = Library._elements[flag]
				if el and el.Object and el.Object.Set then pcall(function() el.Object:Set(false) end) end
			end
			Library:Notify("All floating panels hidden.", 3, "Interface", "eye-off")
		end,
	})
	InterfaceTab:CreateButton({
		Name = "Show All Floating Panels", Icon = "eye",
		Callback = function()
			for _, flag in ipairs({"RN_ShowKeybindList", "RN_ShowQuickBar", "RN_ShowNetStats", "RN_ShowServerPanel"}) do
				local el = Library._elements[flag]
				if el and el.Object and el.Object.Set then pcall(function() el.Object:Set(true) end) end
			end
			Library:Notify("All floating panels shown.", 3, "Interface", "eye")
		end,
	})
	InterfaceTab:CreateSection("Layout")
	InterfaceTab:CreateButton({
		Name = "Reset Panel Positions", Icon = "rotate-ccw",
		Tooltip = "Reset Main / Quick Bar / Net Bar / Mini to default",
		Callback = function()
			if window.ResetLayout then window:ResetLayout() end
			Library:Notify("Panel positions reset to default.", 3, "Layout", "rotate-ccw")
		end,
	})
	InterfaceTab:CreateButton({
		Name = "Reset Mini-Box Position", Icon = "locate-fixed",
		Tooltip = "Bring the Mini-Box back to the left-center of the screen",
		Callback = function()
			if window.ResetMiniPosition then window:ResetMiniPosition() end
			Library:Notify("Mini-Box position reset.", 3, "Layout", "locate-fixed")
		end,
	})

	applyVis()
	task.delay(1, function() if not window._destroyed then applyVis() end end)
	task.delay(3, function() if not window._destroyed then applyVis() end end)
end

--// ---------- TOOLS TAB ----------
local function buildToolsTab(window, config)
	local ToolsTab = window:CreateTab("Tools", "wrench")
	ToolsTab.btn.LayoutOrder = 9997
	ToolsTab.content.LayoutOrder = 9997
	local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

	ToolsTab:CreateSection("External Scripts")
	ToolsTab:CreateParagraph({
		Title = "System Information",
		Content = "All these scripts work with all games",
		Icon = "shield",
	})
	local TOOL_SCRIPT_OPTIONS = {
		"Infinite Yield [BASIC]", "Infinite Yield [RGB]", "Ro-Netrium [Legacy]", "Executor Editor [BETA]", "Waypoint Manager [S.W.P]",
		"Anti-Fling [Protection]", "Animation Roblox [Working]", "Esp Monster [Beta]", "Kentamine [SPY]",
	}
	local TOOL_SCRIPT_URLS = {
		["Infinite Yield [BASIC]"] = "https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source",
		["Infinite Yield [RGB]"] = "https://raw.githubusercontent.com/NXC9UVXK/fJoKiecq-LOCALRNET/refs/heads/main/9mHxGGqh-Yield.lua",
		["Ro-Netrium [Legacy]"] = "https://raw.githubusercontent.com/NXC9UVXK/T6PiXcaE-MAINRNET/refs/heads/main/3HJFfbbJ-Legacy.lua",
		["Executor Editor [BETA]"] = "https://raw.githubusercontent.com/zeutronxsite/nf5guunQd-exec/refs/heads/main/executor.luau",
		["Waypoint Manager [S.W.P]"] = "https://raw.githubusercontent.com/Uo2iQnNhD/Maintenance/refs/heads/main/xtvqz7us-Waypoint.lua",
		["Anti-Fling [Protection]"] = "https://pastebin.com/raw/MhJDcWjR",
		["Animation Roblox [Working]"] = "https://raw.githubusercontent.com/Bac0nHck/Scripts/refs/heads/main/BundleAnimations.lua",
		["Esp Monster [Beta]"] = "https://raw.githubusercontent.com/Uo2iQnNhD/Maintenance/refs/heads/main/aXXcS4rE-Esp%20Monster.lua",
	    ["Kentamine [SPY]"] = "https://raw.githubusercontent.com/InfernusScripts/Ketamine/refs/heads/main/Ketamine.lua",
	}
	local selectedToolScripts = {}
	ToolsTab:CreateMultiDropdown({
		Name = "Select Scripts", Icon = "layers",
		Options = TOOL_SCRIPT_OPTIONS, Default = {},
		Placeholder = "None selected", Flag = "ToolsScriptMulti",
		Tooltip = "Select one or more external scripts",
		Callback = function(list)
			if type(list) == "string" then selectedToolScripts = {list}
			elseif type(list) == "table" then selectedToolScripts = list
			else selectedToolScripts = {} end
		end,
	})
	ToolsTab:CreateButton({
		Name = "Execute Selected Scripts", Icon = "play",
		Tooltip = "Run all selected external scripts",
		Callback = function()
			if type(selectedToolScripts) ~= "table" or #selectedToolScripts == 0 then
				Library:Notify("Please select at least one script!", 5, "Error", "x-circle")
				return
			end
			local count = #selectedToolScripts
			Library:Notify("Executing " .. count .. " script(s)...", 4, "Status", "check")
			task.spawn(function()
				for i, scriptName in ipairs(selectedToolScripts) do
					local url = TOOL_SCRIPT_URLS[scriptName]
					if url then
						executeRemoteScript(url, scriptName)
					else
						Library:Notify("URL not found: " .. tostring(scriptName), 5, "Error", "x-circle")
					end
					if i < count then task.wait(1.2) end
				end
				Library:Notify("All selected scripts executed.", 4, "Done", "check-circle")
			end)
		end,
	})

	ToolsTab:CreateSection("More Tools")

	--// Join / Leave notification (compact, self-cleanup)
	do
		_G.JoinLeaveEnabled = false
		local Notification_Gui = Instance.new("ScreenGui")
		Notification_Gui.Name = "JoinLeaveNotificationGui"
		Notification_Gui.ResetOnSpawn = false
		Notification_Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		Notification_Gui.IgnoreGuiInset = true
		Notification_Gui.DisplayOrder = 999999
		Notification_Gui.Parent = PlayerGui
		local activeNotifications = {}
		local function getAvatarUrl(userId)
			if not userId or userId == 0 then return "rbxasset://textures/ui/GuiImagePlaceholder.png" end
			return "rbxthumb://type=AvatarHeadShot&id=" .. userId .. "&w=150&h=150"
		end
		local function showPlayerNotification(playerName, userId, isJoining)
			if Library._destroyed or window._destroyed then return end
			local themeColor = isJoining and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(255, 80, 80)
			local actionText = isJoining and "Joined the Server" or "Left the Server"
			local notifFrame = Instance.new("Frame")
			notifFrame.Name = "PlayerNotification"
			notifFrame.Size = UDim2.new(0, 320, 0, 80)
			notifFrame.Position = UDim2.new(1, 20, 1, -(100 + #activeNotifications * 90))
			notifFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
			notifFrame.BorderSizePixel = 0
			notifFrame.Parent = Notification_Gui
			Corner(notifFrame, 10)
			local stroke = Instance.new("UIStroke")
			stroke.Color = themeColor
			stroke.Thickness = 2
			stroke.Parent = notifFrame
			local avatarImage = Instance.new("ImageLabel")
			avatarImage.Size = UDim2.new(0, 50, 0, 50)
			avatarImage.Position = UDim2.new(0, 12, 0, 15)
			avatarImage.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
			avatarImage.BorderSizePixel = 0
			avatarImage.Image = getAvatarUrl(userId)
			avatarImage.Parent = notifFrame
			Corner(avatarImage, 99)
			local titleLabel = Instance.new("TextLabel")
			titleLabel.Size = UDim2.new(1, -75, 0, 20)
			titleLabel.Position = UDim2.new(0, 72, 0, 12)
			titleLabel.BackgroundTransparency = 1
			titleLabel.Text = actionText
			titleLabel.TextColor3 = themeColor
			titleLabel.TextSize = 14
			titleLabel.Font = Enum.Font.GothamBold
			titleLabel.TextXAlignment = Enum.TextXAlignment.Left
			titleLabel.Parent = notifFrame
			local nameLabel = Instance.new("TextLabel")
			nameLabel.Size = UDim2.new(1, -75, 0, 20)
			nameLabel.Position = UDim2.new(0, 72, 0, 30)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Text = playerName
			nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
			nameLabel.TextSize = 15
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.Parent = notifFrame
			local infoLbl = Instance.new("TextLabel")
			infoLbl.Size = UDim2.new(1, -75, 0, 18)
			infoLbl.Position = UDim2.new(0, 72, 0, 50)
			infoLbl.BackgroundTransparency = 1
			infoLbl.Text = "Players: " .. #Players:GetPlayers() .. " | " .. os.date("%H:%M:%S")
			infoLbl.TextColor3 = Color3.fromRGB(150, 150, 150)
			infoLbl.TextSize = 11
			infoLbl.Font = Enum.Font.Gotham
			infoLbl.TextXAlignment = Enum.TextXAlignment.Left
			infoLbl.Parent = notifFrame
			table.insert(activeNotifications, notifFrame)
			Tween(notifFrame, 0.4, {Position = UDim2.new(1, -340, 1, -(100 + (#activeNotifications - 1) * 90))})
			task.delay(4, function()
				if not notifFrame.Parent then return end
				Tween(notifFrame, 0.4, {Position = UDim2.new(1, 20, 1, 20), BackgroundTransparency = 1})
				Tween(avatarImage, 0.4, {ImageTransparency = 1})
				Tween(titleLabel, 0.4, {TextTransparency = 1})
				Tween(nameLabel, 0.4, {TextTransparency = 1})
				Tween(infoLbl, 0.4, {TextTransparency = 1})
				task.wait(0.45)
				if notifFrame.Parent then notifFrame:Destroy() end
				for idx, frame in ipairs(activeNotifications) do
					if frame == notifFrame then table.remove(activeNotifications, idx) break end
				end
			end)
		end
		Connect(Players.PlayerAdded, function(player)
			if not _G.JoinLeaveEnabled then return end
			showPlayerNotification(player.Name, player.UserId, true)
		end, window)
		Connect(Players.PlayerRemoving, function(player)
			if not _G.JoinLeaveEnabled then return end
			showPlayerNotification(player.Name, player.UserId, false)
		end, window)
		ToolsTab:CreateToggle({
			Name = "Player Notification", Default = false, Flag = "JoinLeaveNotifToggle", Icon = "users",
			Tooltip = "Show player join/leave notifications",
			Callback = function(value)
				_G.JoinLeaveEnabled = value
				if value then
					showPlayerNotification(LocalPlayer.Name .. " (You)", LocalPlayer.UserId, true)
				end
			end,
		})
		table.insert(window._extraCleanups, function()
			_G.JoinLeaveEnabled = false
			activeNotifications = {}
			pcall(function() if Notification_Gui and Notification_Gui.Parent then Notification_Gui:Destroy() end end)
		end)
	end


	ToolsTab:CreateButton({
		Name = "Korblox & Headless", Icon = "gem",
		Tooltip = "This script is client only and not real",
		Callback = function()
			executeRemoteScript("https://raw.githubusercontent.com/Uo2iQnNhD/Maintenance/refs/heads/main/SYtg4g76-Korblox%20%26%20Headless.lua", "Korblox & Headless")
		end,
	})
end

--// ---------- THEME TAB ----------
local function buildThemeTab(window, config)
	local themeTab = window:CreateTab("Theme & Settings", "palette")
	themeTab.btn.LayoutOrder = 9998
	themeTab.content.LayoutOrder = 9998
	local mainStrokeRef = window._mainStroke
	local mainGlowRef = window._mainGlow
	local dotLayerRef, crystalLayerRef, gridLayerRef = window._dotLayer, window._crystalLayer, window._gridLayer

	local presetNames = {}
	for k in pairs(Theme.Presets) do table.insert(presetNames, k) end
	table.sort(presetNames)

	themeTab:CreateSection("Theme Engine")
	themeTab:CreateDropdown({
		Name = "Theme Preset", Options = presetNames,
		Default = ThemeManager.PresetName or (ThemeManager.Mode == "RGB Rainbow" and "RGB Rainbow" or "Solid"),
		Flag = "RoNet_ThemePreset", Icon = "palette",
		Callback = function(v)
			Library:SetTheme(v)
			if not Library._loading then
				local rb = Library._elements["RoNet_Rainbow"]
				if rb and rb.Object then rb.Object:Set(ThemeManager.Mode == "RGB Rainbow") end
			end
		end,
	})
	themeTab:CreateToggle({
		Name = "RGB Rainbow", Flag = "RoNet_Rainbow", Default = Library.Rainbow, Icon = "activity",
		Callback = function(v) Library:SetRainbow(v) end,
	})
	themeTab:CreateColorPicker({
		Name = "Accent Color", Default = Library.Accent, Flag = "RoNet_Accent", Icon = "droplet",
		Tooltip = "Drag the pad, or type RGB / HEX below",
		Callback = function(c) Library:SetAccent(c) end,
	})
	themeTab:CreateSlider({
		Name = "Rainbow Speed", Min = 0.02, Max = 0.5, Default = Theme.RainbowSpeed, Step = 0.01,
		Flag = "RoNet_RainbowSpeed", Icon = "activity",
		Format = function(v) return string.format("%.2f", v) end,
		Callback = function(v) Theme.RainbowSpeed = v end,
	})
	themeTab:CreateSlider({
		Name = "Main Border Thickness", Min = 1, Max = 6, Default = Theme.MainBorderThickness, Step = 0.1,
		Flag = "RoNet_MainBorderThickness", Icon = "border-all",
		Format = function(v) return string.format("%.1f", v) end,
		Callback = function(v)
			Theme.MainBorderThickness = v
			if mainStrokeRef then mainStrokeRef.Thickness = v end
			if mainGlowRef then mainGlowRef.Thickness = v + 2.2 end
		end,
	})
	themeTab:CreateSlider({
		Name = "Element Border Thickness", Min = 0.5, Max = 4, Default = Theme.ElementBorderThickness, Step = 0.1,
		Flag = "RoNet_ElementBorderThickness", Icon = "border-inner",
		Format = function(v) return string.format("%.1f", v) end,
		Callback = function(v)
			Theme.ElementBorderThickness = v
			Theme.BorderThickness = v
		end,
	})

	themeTab:CreateSection("Interface Effects")
	themeTab:CreateToggle({
		Name = "Dot Particles", Flag = "RoNet_Particles", Default = Library.Effects.Particles, Icon = "sparkles",
		Tooltip = "Dot particles follow the theme color",
		Callback = function(v)
			Library.Effects.Particles = v
			if dotLayerRef then pcall(function() dotLayerRef.Visible = v end) end
		end,
	})
	themeTab:CreateToggle({
		Name = "Crystal Particles", Flag = "RoNet_Crystals", Default = Library.Effects.Crystals, Icon = "gem",
		Tooltip = "Spinning crystals follow the theme color",
		Callback = function(v)
			Library.Effects.Crystals = v
			if crystalLayerRef then pcall(function() crystalLayerRef.Visible = v end) end
		end,
	})
	themeTab:CreateToggle({
		Name = "Grid Overlay", Flag = "RoNet_GridOverlay", Default = Library.Effects.GridOverlay, Icon = "grid",
		Tooltip = "Grid + scanline follow the theme color",
		Callback = function(v)
			Library.Effects.GridOverlay = v
			if gridLayerRef then pcall(function() gridLayerRef.Visible = v end) end
		end,
	})
	themeTab:CreateToggle({
		Name = "Border Glow", Flag = "RoNet_Glow", Default = Library.Effects.Glow and Theme.BorderGlow, Icon = "sun",
		Callback = function(v)
			Theme.BorderGlow = v
			Library.Effects.Glow = v
			if mainGlowRef then pcall(function() mainGlowRef.Enabled = v end) end
		end,
	})
	themeTab:CreateSlider({
		Name = "Animation Speed", Min = 0.25, Max = 2, Default = Library.AnimationSpeed, Step = 0.05,
		Flag = "RoNet_AnimationSpeed", Icon = "gauge",
		Format = function(v) return string.format("%.2fx", v) end,
		Callback = function(v) Library.AnimationSpeed = v end,
	})

	themeTab:CreateSection("Security")
	themeTab:CreateToggle({
		Name = "Lock Mode (Batch Control)", Flag = "RoNet_Locked", Default = Library.Locked, Icon = "lock",
		Tooltip = "Lock ALL controls (window + panels). Unlock with the UNLOCK button at the top of the window.",
		Callback = function(v) Library:SetLocked(v) end,
	})

	themeTab:CreateSection("Settings")
	themeTab:CreateButton({
		Name = "Go Back to Ro-Net Hub", Icon = "home",
		Callback = function()
			Library:Notify("Ro-Net Hub is under maintenance.", 3, "Navigation", "x")
		end,
	})
	themeTab:CreateButton({
		Name = "Destroy Interface", Icon = "trash-2",
		RequireConfirm = true,
		ConfirmTitle = "Self-Destruct",
		ConfirmContent = "Are you sure you want to destroy the entire interface? This cannot be undone without re-executing the script",
		ConfirmCooldown = 3,
		Callback = function()
			Library:Notify("Self-destructing in 7 seconds...", 7, "Warning", "shield-alert")
			task.wait(7)
			Library:Destroy()
		end,
	})
end

--// ---------- SAVE / LOAD TAB ----------
local function buildSaveLoadTab(window, config, performAutoLoad)
	local systemTab = window:CreateTab("Save / Load", "database")
	systemTab.btn.LayoutOrder = 9999
	systemTab.content.LayoutOrder = 9999

	systemTab:CreateSection("File Manager")
	systemTab:CreateParagraph({
		Title = "Per-Game Config Storage",
		Content = "Configs are stored separately for every game (currently: "
			.. gameLabel() .. "). Auto Load only loads a config that was saved in the "
			.. "game you are playing right now, never a config from another game.",
		Icon = "info",
	})
	local fileNameInput = systemTab:CreateInput({
		Name = "File Name", Flag = "RoNet_FileName",
		CurrentValue = getLastUsedFile() or Library._saveFile or "autosave",
		PlaceholderText = "autosave", Icon = "file-text",
	})
	local fileDropdown = systemTab:CreateDropdown({
		Name = "Saved Files (" .. gameLabel() .. ")", Options = getSaveOptions(),
		Flag = "RoNet_SelectedSave", Icon = "folder",
	})
	--// [PER-GAME] keeps the File Name input + dropdown in sync with the
	--// config Auto Load actually restored for this game
	Library._syncSaveFileUI = function(name)
		if Library._destroyed then return end
		if fileNameInput and fileNameInput.Set then
			pcall(function() fileNameInput:Set(tostring(name)) end)
		end
		if fileDropdown and fileDropdown.Set then
			pcall(function()
				fileDropdown:Refresh(getSaveOptions())
				fileDropdown:Set(tostring(name))
			end)
		end
	end
	systemTab:CreateButton({
		Name = "Refresh Saves", Icon = "refresh-cw",
		Callback = function()
			fileDropdown:Refresh(getSaveOptions())
			Library:Notify("Save list updated.", 3, "Save/Load", "refresh-cw")
		end,
	})
	systemTab:CreateButton({
		Name = "Save Current Config", Icon = "download",
		Tooltip = "Save all toggles, sliders, dropdowns, keybinds, themes, effects & panel layout",
		Callback = function()
			local fname = fileNameInput:Get()
			if fname == "" then fname = Library._saveFile or "autosave" end
			local ok, err = Library:SaveToFile(fname)
			if ok then
				Library._saveFile = fname
				fileDropdown:Refresh(getSaveOptions())
				fileDropdown:Set(fname)
				Library:Notify("Successfully saved: " .. fname, 4, "Saved", "check-circle")
			else
				Library:Notify(err or "Failed to save file.", 4, "Error", "x-circle")
			end
		end,
	})
	systemTab:CreateButton({
		Name = "Overwrite Config", Icon = "pencil",
		Tooltip = "Update selected file with all current settings",
		Callback = function()
			local fname = fileDropdown:Get()
			if not fname or fname == "" or fname == "(no saves)" then fname = fileNameInput:Get() end
			if not fname or fname == "" or fname == "(no saves)" then
				Library:Notify("Select a config file to overwrite.", 4, "Overwrite", "info")
				return
			end
			fname = sanitizeFileName(fname)
			local exists = false
			for _, f in ipairs(listSaveFiles()) do if f == fname then exists = true break end end
			if not exists then
				Library:Notify("File '" .. fname .. "' not found. Use Save Current Config to create it.", 5, "Overwrite", "x-circle")
				return
			end
			local ok, err = Library:SaveToFile(fname)
			if ok then
				Library._saveFile = fname
				fileNameInput:Set(fname)
				fileDropdown:Refresh(getSaveOptions())
				fileDropdown:Set(fname)
				Library:Notify("Config overwritten: " .. fname, 4, "Overwrite", "check-circle")
			else
				Library:Notify(err or "Failed to overwrite config.", 4, "Overwrite", "x-circle")
			end
		end,
	})
	systemTab:CreateButton({
		Name = "Load Selected File", Icon = "upload",
		Callback = function()
			local fname = fileDropdown:Get()
			if not fname or fname == "" or fname == "(no saves)" then fname = fileNameInput:Get() end
			if not fname or fname == "" or fname == "(no saves)" then
				Library:Notify("Please select a save file first.", 4, "Load", "info")
				return
			end
			local ok, err = Library:LoadFromFile(fname)
			if ok then
				fileNameInput:Set(fname)
				fileDropdown:Refresh(getSaveOptions())
				fileDropdown:Set(fname)
				Library:Notify("Successfully loaded: " .. fname, 4, "Loaded", "check-circle")
			else
				Library:Notify(err or "Failed to load file.", 4, "Error", "x-circle")
			end
		end,
	})
	systemTab:CreateButton({
		Name = "Delete Selected File", Icon = "trash-2",
		RequireConfirm = true,
		ConfirmTitle = "Delete Config",
		ConfirmContent = "Permanently delete this config file? This action cannot be undone.",
		ConfirmCooldown = 2,
		Callback = function()
			local fname = fileDropdown:Get()
			if not fname or fname == "" or fname == "(no saves)" then
				Library:Notify("No file selected.", 4, "Delete", "info")
				return
			end
			local ok, err = Library:DeleteSave(fname)
			if ok then
				fileDropdown:Refresh(getSaveOptions())
				Library:Notify("File deleted: " .. fname, 4, "Deleted", "trash-2")
			else
				Library:Notify(err or "Failed to delete file.", 4, "Error", "x-circle")
			end
		end,
	})

	systemTab:CreateSection("Export / Import Config")
	systemTab:CreateParagraph({
		Title = "Share Config",
		Content = "Export produces complete JSON (values + themes + effects + layout). Import receives JSON from the clipboard or textbox below.",
		Icon = "send",
	})
	systemTab:CreateButton({
		Name = "Export Config (Clipboard)", Icon = "copy",
		Callback = function()
			local json, err = Library:ExportConfig()
			if not json then
				Library:Notify(err or "Export failed.", 4, "Export", "x-circle")
				return
			end
			local ok = copyToClipboard(json)
			Library:Notify(ok and "Config exported to clipboard!" or "Clipboard not available.", 4, "Export", ok and "check-circle" or "x-circle")
		end,
	})
	systemTab:CreateButton({
		Name = "Export Config (File)", Icon = "download",
		Callback = function()
			local fname = fileNameInput:Get()
			if fname == "" then fname = Library._saveFile or "autosave" end
			local ok, err = Library:SaveToFile(fname)
			if ok then
				fileDropdown:Refresh(getSaveOptions())
				Library:Notify("Config exported to file: " .. fname, 4, "Export", "check-circle")
			else
				Library:Notify(err or "Export failed.", 4, "Export", "x-circle")
			end
		end,
	})
	local jsonInput = systemTab:CreateInput({
		Name = "Config JSON", Flag = "RoNet_ConfigJSON", CurrentValue = "",
		PlaceholderText = "Paste config JSON here...", Icon = "clipboard",
	})
	systemTab:CreateButton({
		Name = "Import from Textbox", Icon = "upload",
		Callback = function()
			local ok, err = Library:ImportConfig(jsonInput:Get())
			if ok then
				Library:Notify("Config imported successfully!", 4, "Import", "check-circle")
			else
				Library:Notify(err or "Import failed.", 5, "Import", "x-circle")
			end
		end,
	})
	systemTab:CreateButton({
		Name = "Import from Clipboard", Icon = "clipboard",
		Callback = function()
			local txt = readClipboard()
			if not txt then
				Library:Notify("Clipboard read not supported. Paste manually into Config JSON", 5, "Import", "x-circle")
				return
			end
			local ok, err = Library:ImportConfig(txt)
			if ok then
				jsonInput:Set(txt)
				Library:Notify("Config imported from clipboard!", 4, "Import", "check-circle")
			else
				Library:Notify(err or "Import failed.", 5, "Import", "x-circle")
			end
		end,
	})

	systemTab:CreateSection("Automation")
	systemTab:CreateToggle({
		Name = "Auto Save", Flag = "RoNet_AutoSave", Default = Library.AutoSave.Enabled, Icon = "timer",
		Tooltip = "Also auto-saves panel positions 2s after you drag/resize",
		Callback = function(v) Library.AutoSave.Enabled = v end,
	})
	systemTab:CreateSlider({
		Name = "Auto Save Interval (sec)", Min = 10, Max = 600, Default = Library.AutoSave.Interval, Step = 1,
		Flag = "RoNet_AutoSaveInterval", Icon = "clock",
		Callback = function(v) Library.AutoSave.Interval = v end,
	})
	systemTab:CreateToggle({
		Name = "Auto Load On Start", Flag = "RoNet_AutoLoad", Default = Library.AutoLoad.Enabled, Icon = "power",
		Tooltip = "Only loads a config that was saved in the game you are currently playing",
		Callback = function(v)
			Library.AutoLoad.Enabled = v
			if v and performAutoLoad then performAutoLoad(0.3) end
		end,
	})
end

--// ==========================================================
--// BUILT-IN TABS ORCHESTRATOR  [10] per-tab xpcall guard
--// ==========================================================
function Library:_BuildBuiltinTabs(window, config)
	if Library._destroyed or (type(Env) == "table" and Env.ZethHubGeneration ~= Library.Generation) then return end
	if not window or window._destroyed then return end
	config = config or {}

	local function safeBuild(name, fn, ...)
		local ok, err = xpcall(fn, function(e)
			if debug and typeof(debug.traceback) == "function" then
				return debug.traceback(tostring(e), 2)
			end
			return tostring(e)
		end, ...)
		if not ok then
			local trace = tostring(err)
			local line = trace:match(":(%d+):")
			fallbackNotify("Tab Failed: " .. name, ("Error at line %s:\n%s"):format(line or "?", trace), 10)
		end
	end

	local function performAutoLoad(delayTime)
		if not Library.AutoLoad.Enabled or Library._autoLoaded then return end
		Library._autoLoaded = true
		task.delay(delayTime or 0, function()
			if Library._destroyed or window._destroyed then return end
			--// [PER-GAME] only load a config that was saved in the game being
			--// played right now. If this game has no saved config, do nothing.
			local target = getAutoLoadTarget()
			if not target then return end
			local ok = Library:LoadFromFile(target)
			if ok then
				Library._saveFile = target
				if Library._syncSaveFileUI then pcall(Library._syncSaveFileUI, target) end
				Library:Notify("Auto-loaded config for this game: " .. target, 3, "Loader Information", "upload")
			end
		end)
	end

	if config.InfoTab ~= false then safeBuild("Home", buildHomeTab, window, config) end
	if config.InterfaceTab ~= false then safeBuild("Interface", buildInterfaceTab, window, config) end
	if config.ToolsTab ~= false then safeBuild("Tools", buildToolsTab, window, config) end
	if config.ThemeTab ~= false then safeBuild("Theme", buildThemeTab, window, config) end
	if config.SaveLoad ~= false then safeBuild("Save/Load", buildSaveLoadTab, window, config, performAutoLoad) end

	if Library.AutoLoad.Enabled then performAutoLoad(1.5) end
	task.defer(function()
		if not window._destroyed and window._PlayIntro then window:_PlayIntro() end
	end)
end

--// ==========================================================
--// LIBRARY DESTROY (total purge of all GUIs & effects)
--// ==========================================================
function Library:Destroy()
	if Library._destroyed then return end
	Library._destroyed = true
	pcall(function()
		if Movement then
			Movement.InfJump = false
			Movement.WalkSpeedActive = false
			Movement.JumpPowerActive = false
		end
		local hum = getHumanoid()
		if hum then hum.WalkSpeed = 16 hum.JumpPower = 50 end
	end)
	for _, w in ipairs(table.clone(Library._windows or {})) do
		pcall(function() w:Destroy() end)
	end
	for _, conn in ipairs(Library._connections or {}) do
		pcall(function() conn:Disconnect() end)
	end
	Library._connections = {}
	pcall(function() if NotifGui and NotifGui.Parent then NotifGui:Destroy() end end)
	pcall(function()
		local parents = {LocalPlayer:FindFirstChild("PlayerGui"), game:GetService("CoreGui")}
		if typeof(gethui) == "function" then
			local ok, h = pcall(gethui)
			if ok and h then table.insert(parents, h) end
		end
		local names = {
			JoinLeaveNotificationGui = true, ZethNotifies = true, ZethHubV5 = true,
			["Ro-NetriumV4"] = true, ["Ro-NetriumV5"] = true, RoNetriumGUI = true,
			ZethGameChecker = true, RoNetGameChecker = true, ZethFallbackNotify = true, RoNetriumNotifies = true,
		}
		for _, parent in ipairs(parents) do
			if parent then
				for _, child in ipairs(parent:GetChildren()) do
					if child:IsA("ScreenGui") and names[child.Name] then
						pcall(function() child:Destroy() end)
					end
				end
			end
		end
	end)
	_G.JoinLeaveEnabled = false
	notifyQueue = {}
	notifyActive = 0
	Library._confirmOpen = false
	Library._actionOpen = false
	Library._buttonPressLock = false
	Library.Locked = false
	Library.Flags = {}
	Library._elements = {}
	Library._searchIndex = {}
	Library._windows = {}
	Library._lockables = {}
	Library._layout = {}
	if type(Env) == "table" then
		if Env.ZethHubLibrary == Library then Env.ZethHubLibrary = nil end
		if Env.RoNetLibrary == Library then Env.RoNetLibrary = nil end
	end
end

--// ==========================================================
--// BOOT
--// ==========================================================
if type(Env) == "table" then
	Env.ZethHubLibrary = Library
	Env.RoNetLibrary = Library
end

return Library

--// USAGE:
--// local Library = loadstring(source)()
--// local Window = Library:SafeCreateWindow({ Title = "Ro-Netrium", Subtitle = "Powered By Zaycapcay" })
--// local Tab = Window:CreateTab("My Tab", "home")
--// Tab:CreateToggle({ Name = "Example", Flag = "MyToggle", Default = false, Callback = function(v) print(v) end })
--//
--// NOTE (V5.11.5 - Per-Game Configs): saves are stored per game at
--// Ro-Netrium/Saves/<PlaceId>/<name>.json and Ro-Netrium/registry.json remembers
--// the last config you saved/loaded in each game. Auto Load checks the game you
--// are currently playing: if a config exists for THAT game it is loaded,
--// otherwise nothing is loaded (configs never leak between games).
