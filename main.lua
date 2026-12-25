-- ========================================================
-- ⚡ سكربت المهندس أدم وياسين - النسخة النهائية المعربة ⚡
-- ========================================================

local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local Lighting = game:GetService("Lighting")

---------------------------------------------------------
-- ⚙️ لوحة التحكم الرئيسية للصيانة:
local ScriptEnabled = true  
---------------------------------------------------------

local function showMaintenanceNotice()
	pcall(function()
		StarterGui:SetCore("SendNotification", {
			Title = "تنبيه صيانة ⚠️",
			Text = "نعتذر يوجد صيانة من المطور آدم يمكن غلق اللعبة وفتحها اذا لم يفتح لي فترة كبيرة من الوقت",
			Duration = 8
		})
	end)
end

if ScriptEnabled == false then
	showMaintenanceNotice()
	pcall(function()
		for _, gui in pairs(CoreGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Name == "Legendary_Core_UI" then
				gui:Destroy()
			end
		end
	end)
	return
end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local ProximityPromptService = game:GetService("ProximityPromptService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local SoundService = game:GetService("SoundService")
local Terrain = Workspace:FindFirstChildOfClass("Terrain")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local CurrentLang = "AR"
local SpeedEnabled = false
local NoclipEnabled = false
local FlyEnabled = false
local PlatformEnabled = false
local InstantInteractEnabled = false
local ESPEnabled = false
local MM2ESPEnabled = false
local MultiJumpEnabled = false

local MvsActiveState = false
local MvsLoadedInstance = nil

-- حالة زر "ماب سرقت البيض" (السكربت الثالث المدمج في آخر الملف)
local EggsMap = { Active = false, Loaded = nil, Before = {}, MvsBefore = {}, Source = "", Run = 0, BtnAlpha = 0.35 }
EggsMap.Ext = { State = setmetatable({}, {__mode = "k"}), Cache = {}, Queued = {}, Failed = {}, Queue = {}, Working = false, Owned = setmetatable({}, {__mode = "k"}), Kind = setmetatable({}, {__mode = "k"}), NextCheck = setmetatable({}, {__mode = "k"}), GradApplied = setmetatable({}, {__mode = "k"}), ScaleOrig = setmetatable({}, {__mode = "k"}), Count = 0 }
EggsMap.TeamGuis = setmetatable({}, {__mode = "k"})
EggsMap.EnforceSet = setmetatable({}, {__mode = "k"})
EggsMap.TitleSet = setmetatable({}, {__mode = "k"})
EggsMap.OnOffSet = setmetatable({}, {__mode = "k"})
EggsMap.IsMobile = false
EggsMap.MobileScale = 0.62

local WalkSpeedVal = 50
local FlySpeedVal = 50

local CurrentThemeColor = Color3.fromRGB(0, 255, 180)
local SavedPosition = nil

local FollowPlatformPart = nil
local BodyVelocity = nil
local BodyGyro = nil
local Connections = {}
local HighlightsTable = {}
local MM2HighlightsTable = {}

local AutoHopEnabled = false
local HopThreshold = 1

local CountryNamesAR = {
	["EG"] = "مصر", ["SA"] = "المملكة العربية السعودية", ["AE"] = "الإمارات العربية المتحدة",
	["KW"] = "الكويت", ["QA"] = "قطر", ["BH"] = "البحرين", ["OM"] = "سلطنة عمان",
	["JO"] = "الأردن", ["IQ"] = "العراق", ["LB"] = "لبنان", ["SY"] = "سوريا",
	["MA"] = "المغرب", ["DZ"] = "الجزائر", ["TN"] = "تونس", ["LY"] = "ليبيا",
	["SD"] = "السودان", ["YE"] = "اليمن", ["US"] = "الولايات المتحدة الأمريكية",
	["GB"] = "المملكة المتحدة", ["FR"] = "فرنسا", ["DE"] = "ألمانيا", ["TR"] = "تركيا"
}

local TitleLabel, LangBtnRef, SpeedBtnRef, FlyBtnRef, PlatformBtnRef
local TeleportBtnRef, TeleportInputRef, ServerHopPanelBtnRef, UpdatesPanelBtnRef, ThemePanelBtnRef
local SavePosBtnRef, LoadPosBtnRef
local CountryLabelRef, FooterLabelRef
local MVSButtonRef
local ServerHopFrame, ServerHopCloseBtn, ServerHopInfoLabel, ServerHopInput, HopOnceBtn, AutoHopBtn
local UpdatesFrame, UpdatesCloseBtn, UpdatesTitle
local ThemeFrame, ThemeCloseBtn, ThemeTitleText, ThemeGreenBtn, ThemeRedBtn, ThemeBlueBtn, ThemePurpleBtn

local Translations = {
	AR = {
		Title = "⚡ سكربت المهندس أدم وياسين ⚡",
		SpeedText = "سرعة المشي الخارقة",
		FlyText = "الطيران الحر المتقدم",
		NoclipText = "اختراق الجدران (Noclip)",
		PlatformText = "منصة الارتكاز الذكية",
		InstantInteractText = "التفاعل الفوري السريع",
		ESPText = "كشف اللاعبين عبر الجدران",
		MM2ESPText = "كشف أدوار MM2 🔪",
		MultiJumpText = "القفز المتعدد اللانهائي",
		MvsTextActive = "فريق: تفعيل",
		MvsTextClosed = "فريق: غلق",
		EggsMapText = "ماب سرقت البيض",
		TeleportBtn = "انتقال 🚀",
		TeleportPlaceholder = "اكتب اسم اللاعب...",
		ServerHopBtn = "نظام تبديل السيرفرات",
		UpdatesBtn = "كل ما يخص السكربت بالتفصيل 📜",
		ThemeBtn = "تغيير لون الواجهة 🎨",
		SavePosBtn = "حفظ المكان الحالي 📍",
		LoadPosBtn = "الانتقال للمحفوظ 🚀",
		
		ThemeTitle = "🎨 اختر لون الواجهة المفضل",
		ThemeGreen = "🟢 أخضر نيون",
		ThemeRed = "🔴 أحمر ناري",
		ThemeBlue = "🔵 أزرق سايبر",
		ThemePurple = "🟣 بنفسجي ملكي",
		
		ServerHopInfo = "الانتقال لسيرفرات هادئة وفارغة لسهولة اللعب وتجنب اللاج.",
		HopThresholdPlaceholder = "أقصى عدد لاعبين (مثال: 1-5)",
		HopOnceText = "انتقال لسيرفر الآن 🌐",
		AutoHopON = "التنقل التلقائي: تفعيل",
		AutoHopOFF = "التنقل التلقائي: غلق",
		
		UpdatesTitleText = "📜 دليل ومميزات السكربت الشاملة",
		UpdatesLogText = [[
⚡ دليل ومميزات سكربت المهندس أدم وياسين VIP الشامل ⚡

📜 قائمة بكل ما يحتوي عليه السكربت منذ إنشائه:
---------------------------------------------
1. 🏃 زيادة السرعة الخارقة: التحكم الكامل في سرعة المشي من (1 إلى 500).
2. 🦅 الطيران الحر (Flight): طيران احترافي سلس مع التحكم بالسرعة والأبعاد.
3. 👻 اختراق الجدران (Noclip): المرور من خلال المباني والألواح بسهولة.
4. 🏗️ منصة الارتكاز (Quantum Platform): إنشاء أرضية نيون تحتك (المفتاح الافتراضي F، دوس على [ F ] وبعدين أي زرار تاني عشان تغيّره).
5. ⚡ التفاعل الفوري (Instant Interact): فتح الأبواب والكلتشات بدون انتظار.
6. 👁️ كشف الأماكن (ESP): إظهار مجسمات جميع اللاعبين خلف الجدران مع التحديث التلقائي عند الموت والرسبون.
7. 🔪 كشف أدوار Murder Mystery 2: تحديد القاتل (أحمر)، الشريف (أزرق)، البريء (أصفر).
8. 🚀 القفز المتعدد اللانهائي: نط متعدد في الهواء بدون توقف.
9. ⚔️ فريق: نظام تفعيل وغلق تفاعلي بضغطة زر مع تنظيف كامل للذاكرة.
10. 📍 حفظ وإعادة الانتقال (Waypoint): حفظ الموقع والعودة إليه بزر الانتقال.
11. 👤 الانتقال للاعبين: الانتقال المباشر لأي لاعب بكتابة اسمه فقط.
12. 🌐 نظام تبديل السيرفرات (Server Hop): دخول سيرفرات فاضية بنقرة واحدة.
13. 🎨 مخصص الألوان (Theme Color): 12 لون للواجهة ووضع رينبو متحرك.
14. 📱💻 دعم جميع الأجهزة: وضع مخصص ومريح للكمبيوتر والموبايل.
15. ⚙️ نظام الصيانة الحية: نظام حماية وإغلاق فوري يدار بواسطة المهندس أدم.
16. 🚨 كشف الهاكرز (Steal a Brainrot): بيلوّن أي هاكر أحمر ويكتب فوقه "هاكر" مع تحذير (سرعة / طيران / تيليبورت / اختراق جدران).
17. 🪙 جمع الكوينز تلقائياً (MM2): ما بيعملش حاجة في اللوبي، وبيبدأ لما الجولة تبدأ والكوينز تظهر، ويقف لو مت أو الحقيبة اتملت ويكمل في الجولة الجاية.
18. 🎯 ايم بوت: دايرة على الشاشة بتتحكم في حجمها من الخانة جنب الزر (20-500)، أول ما أي جزء من جسم لاعب يلمس الدايرة بيتعلّم بالبرتقالي والكاميرا بتتصوّب على راسه فوراً مع توقّع حركته (ومش بيصوّب على اللي معاك في نفس الفريق). ولو اللعبة كل ضد كل فعّل زرار "كل ضد كل (FFA)" (أو بيكتشفها تلقائياً). زرار [ E ] جنب الإيم بوت بتدوس عليه وبعدين أي زرار تاني عشان تغيّر مفتاح التشغيل/الإيقاف.
19. 💾 حفظ الإعدادات: بيحفظ كمان الأزرار المفعّلة (سرعة، طيران، منصة، ايم بوت...)، وبتتفعّل لوحدها لما تشغّل السكربت تاني.
20. ⌨️ مفتاح القائمة: دوس على زرار "مفتاح فتح/غلق القائمة" وبعدين أي زرار تاني عشان تغيّره (الافتراضي LeftControl).
]],
		Country = "الموقع: ",
		CountryLoading = "الموقع: جاري التحميل...",
		CountryUnknown = "الموقع: غير متوفر",
		Footer = "Left Ctrl: إخفاء / إظهار الواجهة",
		ON = "ON",
		OFF = "OFF",
		LangBtn = "English"
	},
	EN = {
		Title = "⚡ ADAM & YASEEN CONTROLLER ⚡",
		SpeedText = "Walk Speed Boost",
		FlyText = "Free Flight System",
		NoclipText = "Wall Noclip Pass",
		PlatformText = "Quantum Stand Platform",
		InstantInteractText = "Instant Proximity Interact",
		ESPText = "Player Wallhack ESP",
		MM2ESPText = "Murder Mystery 2 Roles Reveal 🔪",
		MultiJumpText = "Infinite Air Jump",
		MvsTextActive = "Team: ON",
		MvsTextClosed = "Team: OFF",
		EggsMapText = "Steal the Eggs Map",
		TeleportBtn = "Teleport 🚀",
		TeleportPlaceholder = "Enter Player Name...",
		ServerHopBtn = "Server Hop Switcher",
		UpdatesBtn = "Full Changelog & Features 📜",
		ThemeBtn = "Theme UI Color 🎨",
		SavePosBtn = "Save Location 📍",
		LoadPosBtn = "Teleport Saved 🚀",
		
		ThemeTitle = "🎨 Choose Interface Color Theme",
		ThemeGreen = "🟢 Neon Green",
		ThemeRed = "🔴 Crimson Red",
		ThemeBlue = "🔵 Cyber Blue",
		ThemePurple = "🟣 Royal Purple",
		
		ServerHopInfo = "Switch to low population servers or filter by player count easily.",
		HopThresholdPlaceholder = "Max players (e.g. 1-5)",
		HopOnceText = "Hop Server Now 🌐",
		AutoHopON = "Auto Hop: ON",
		AutoHopOFF = "Auto Hop: OFF",
		
		UpdatesTitleText = "📜 Complete Script Features & History",
		UpdatesLogText = [[
⚡ ADAM & YASEEN VIP CONTROLLER FULL GUIDE ⚡

📜 LIST OF ALL INTEGRATED FEATURES:
---------------------------------------------
1. 🏃 Walk Speed Boost: Custom speed adjustment (1 to 500).
2. 🦅 Free Flight Glider: Smooth flight matrix with custom speed control.
3. 👻 Wall Noclip: Walk directly through walls and obstacles.
4. 🏗️ Quantum Platform: Creates a neon platform below player (default hotkey F, click [ F ] then press any key to change it).
5. ⚡ Instant Interact: Instant proximity prompts activation (0 Hold Delay).
6. 👁️ Player ESP: Highlights all players with flawless auto-respawn sync.
7. 🔪 MM2 Role Reveal: Identifies Murderers (Red), Sheriffs (Blue), and Innocents (Yellow).
8. 🚀 Infinite Multi-Jump: Infinite airborne jumping capability.
9. ⚔️ Team Hub: Interactive toggle script system with clean memory wipe.
10. 📍 Waypoint Teleport: Save position and teleport via buttons.
11. 👤 Player Teleport: Teleport directly to any player by entering their name.
12. 🌐 Server Hop System: Switch to smaller or custom player threshold servers.
13. 🎨 Theme Color Customizer: 12 interface colors plus an animated rainbow mode.
14. 📱💻 Dual Platform Support: Optimized layouts for both PC and Mobile devices.
15. ⚙️ Instant Maintenance System: Safety system managed by Developer Adam.
16. 🚨 Hack Detector (Steal a Brainrot): Marks hackers in red with a HACKER tag + warning (speed / fly / teleport / noclip).
17. 🪙 MM2 Auto Coin Collect: Idle in the lobby, starts when a round begins and coins appear, stops if you die or the bag is full, resumes next round.
18. 🎯 Aimbot: An on-screen circle whose size you set in the box next to the button (20-500). The moment any part of a player's body touches it they get marked in orange, and the camera snaps to their head instantly with movement prediction (and ignores your teammates). In free-for-all games enable the "Aimbot FFA Mode" toggle (it also auto-detects it). Click the [ E ] button next to it, then press any key, to change the on/off hotkey.
19. 💾 Save Settings: Also saves which toggles are ON (speed, fly, platform, aimbot...) and re-enables them automatically next time you run the script.
20. ⌨️ Menu key: Click the "Menu open/close key" button, then press any key to change it (default LeftControl).
]],
		Country = "Region: ",
		CountryLoading = "Region: Syncing...",
		CountryUnknown = "Region: Restricted",
		Footer = "Left Ctrl: Hide / Show UI",
		ON = "ON",
		OFF = "OFF",
		LangBtn = "عربي"
	}
}

task.spawn(function()
	pcall(function()
		local startupSound = Instance.new("Sound")
		startupSound.SoundId = "rbxassetid://4590657391"
		startupSound.Volume = 1.0
		startupSound.Parent = SoundService
		startupSound:Play()
		
		task.delay(3, function()
			if startupSound and startupSound.Parent then
				startupSound:Destroy()
			end
		end)
	end)
end)

local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
-- حذف أي نسخة قديمة من الواجهة (من أي مكان كانت فيه)
do
	local oldContainers = {PlayerGui, CoreGui}
	pcall(function()
		if typeof(gethui) == "function" then table.insert(oldContainers, gethui()) end
	end)
	for _, container in ipairs(oldContainers) do
		pcall(function()
			for _, gui in pairs(container:GetChildren()) do
				if gui.Name == "Legendary_Core_UI" then
					gui:Destroy()
				end
			end
		end)
	end
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Legendary_Core_UI"
ScreenGui.ResetOnSpawn = false

-- ✅ الواجهة تظهر فوق كل شيء (فوق قائمة ESC وكل صفحات اللعبة وروبلوكس)
ScreenGui.DisplayOrder = 2147483646
do
	local parented = pcall(function()
		if typeof(gethui) == "function" then
			ScreenGui.Parent = gethui()
		else
			ScreenGui.Parent = CoreGui
		end
	end)
	if not parented or not ScreenGui.Parent then
		pcall(function() ScreenGui.Parent = CoreGui end)
	end
	if not ScreenGui.Parent then
		ScreenGui.Parent = PlayerGui
	end
end

-- 🎵 موسيقى المقدمة (ملف MP3 مدمج في آخر السكربت، بيتشغّل عن طريق writefile + getcustomasset)
EggsMap.B64Decode = function(data)
	local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local lookup = {}
	for i = 1, #chars do lookup[chars:byte(i)] = i - 1 end
	data = data:gsub("[^%w%+/]", "")
	local out, o = {}, 0
	for i = 1, #data - 3, 4 do
		local a, b, c, d = data:byte(i, i + 3)
		local n = lookup[a] * 262144 + lookup[b] * 4096 + lookup[c] * 64 + lookup[d]
		o = o + 1
		out[o] = string.char(math.floor(n / 65536) % 256, math.floor(n / 256) % 256, n % 256)
	end
	return table.concat(out)
end

EggsMap.PlayIntroMusic = function()
	pcall(function()
		if typeof(writefile) ~= "function" or typeof(getcustomasset) ~= "function" then return end
		if not EggsMap.IntroAudio then return end
		local bytes = EggsMap.B64Decode(EggsMap.IntroAudio)
		local fileName = "AdamYaseen_Intro3.mp3"
		writefile(fileName, bytes)
		local snd = Instance.new("Sound")
		snd.Name = "AdamYaseen_IntroMusic"
		snd.SoundId = getcustomasset(fileName)
		snd.Volume = 0.75
		snd.Parent = game:GetService("SoundService")
		if not snd.IsLoaded then
			local t0 = os.clock()
			while not snd.IsLoaded and os.clock() - t0 < 3 do task.wait(0.03) end
		end
		snd.TimePosition = 0
		EggsMap.IntroSound = snd
		snd:Play()
		task.delay(11, function() pcall(function() snd:Destroy() end) end)
	end)
end

EggsMap.StopIntroMusic = function(fadeTime)
	local snd = EggsMap.IntroSound
	if not snd then return end
	EggsMap.IntroSound = nil
	pcall(function()
		game:GetService("TweenService"):Create(snd, TweenInfo.new(fadeTime), {Volume = 0}):Play()
		task.delay(fadeTime + 0.1, function() pcall(function() snd:Destroy() end) end)
	end)
end

-- 🎬 المقدمة السينمائية: "ادم وياسين" (متزامنة مع الموسيقى، للموبايل والكمبيوتر)
EggsMap.PlayIntro = function()
	if EggsMap.IntroPlayed then return end
	EggsMap.IntroPlayed = true
	local gui, blur, skipConn

	pcall(function()
		local TweenService = game:GetService("TweenService")
		local WHITE = Color3.fromRGB(255, 255, 255)
		local GOLD = Color3.fromRGB(255, 208, 90)
		local accent = CurrentThemeColor
		local rng = Random.new()
		local skipped = false

		local function make(class, props, parent)
			local o = Instance.new(class)
			for k, v in pairs(props) do o[k] = v end
			o.Parent = parent
			return o
		end
		local function tw(o, t, props, style, dir)
			TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props):Play()
		end
		local function box(parent, x, y, w, h, props)
			local f = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0, y),
				Size = UDim2.new(0, w, 0, h), BorderSizePixel = 0, BackgroundColor3 = WHITE,
			}, parent)
			for k, v in pairs(props or {}) do f[k] = v end
			return f
		end
		local function round(o, r)
			make("UICorner", {CornerRadius = r or UDim.new(1, 0)}, o)
		end
		local function text(parent, value, x, y, w, h, size, color, font)
			return make("TextLabel", {
				AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, x, 0, y),
				Size = UDim2.new(0, w, 0, h), BackgroundTransparency = 1, Text = value,
				TextSize = size, TextColor3 = color, Font = font, TextTransparency = 1,
			}, parent)
		end
		local function goldShine(o)
			return make("UIGradient", {Rotation = 20, Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 190, 60)),
				ColorSequenceKeypoint.new(0.45, Color3.fromRGB(255, 232, 160)),
				ColorSequenceKeypoint.new(0.5, WHITE),
				ColorSequenceKeypoint.new(0.55, Color3.fromRGB(255, 232, 160)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 190, 60)),
			}), Offset = Vector2.new(-1, 0)}, o)
		end

		gui = make("ScreenGui", {
			Name = "Legendary_Intro", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 2147483647,
		}, ScreenGui.Parent or PlayerGui)

		local back = make("CanvasGroup", {
			Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0),
			BorderSizePixel = 0, GroupTransparency = 1, Active = true,
		}, gui)

		-- توهج الخلفية
		local sky = make("Frame", {Size = UDim2.new(1, 0, 1, 0), BorderSizePixel = 0, BackgroundColor3 = WHITE, BackgroundTransparency = 1}, back)
		make("UIGradient", {Rotation = 90, Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(4, 4, 12)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(30, 24, 70)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(4, 4, 12)),
		})}, sky)

		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(800, 450)
		local base = math.clamp(math.min(vp.X / 720, vp.Y / 420), 0.45, 1.25)

		-- جزيئات بتتجمع في النص قبل الانفجار
		local dots = {}
		for i = 1, 40 do
			local a = rng:NextNumber(0, math.pi * 2)
			local size = rng:NextInteger(2, 5)
			local dot = make("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, size, 0, size),
				Position = UDim2.new(0.5 + math.cos(a) * 0.65, 0, 0.5 + math.sin(a) * 0.65, 0),
				BackgroundColor3 = (i % 2 == 0) and GOLD or accent, BorderSizePixel = 0,
			}, back)
			round(dot)
			dots[i] = dot
		end

		local stage = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, 700, 0, 400), BackgroundTransparency = 1,
		}, back)
		local stageScale = make("UIScale", {Scale = base}, stage)

		-- شعار: معينين بيلفوا حوالين A·Y
		local emblem = {}
		for i, info in ipairs({{92, accent, 3}, {70, GOLD, 2}}) do
			local d = box(stage, 0, 108, info[1], info[1], {BackgroundTransparency = 1, Rotation = -135})
			round(d, UDim.new(0, 14))
			local st = make("UIStroke", {Color = info[2], Thickness = info[3], Transparency = 1}, d)
			local sc = make("UIScale", {Scale = 3}, d)
			emblem[i] = {frame = d, stroke = st, scale = sc}
		end
		local mono = text(stage, "A·Y", 0, 108, 100, 40, 28, WHITE, Enum.Font.GothamBlack)

		-- الأسماء
		local adam = text(stage, "ادم", 520, 225, 180, 90, 68, WHITE, Enum.Font.GothamBlack)
		local andW = text(stage, "و", 18, 228, 50, 70, 40, WHITE, Enum.Font.GothamBlack)
		local yaseen = text(stage, "ياسين", -520, 225, 220, 90, 68, WHITE, Enum.Font.GothamBlack)
		adam.Position = UDim2.new(0.5, 520, 0, 225)
		local shines = {goldShine(adam), goldShine(yaseen)}
		for _, o in ipairs({adam, andW, yaseen}) do
			make("UIStroke", {Color = Color3.fromRGB(70, 40, 0), Thickness = 1.5, Transparency = 0.4}, o)
		end

		local divider = box(stage, 0, 274, 0, 3, {BackgroundColor3 = GOLD})
		make("UIGradient", {Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
		})}, divider)

		local eng = text(stage, "A D A M   ×   Y A S E E N", 0, 298, 500, 24, 18, WHITE, Enum.Font.GothamBold)
		eng.TextTransparency = 0
		eng.MaxVisibleGraphemes = 0
		local tag = text(stage, "L E G E N D A R Y    E D I T I O N", 0, 324, 500, 18, 12, accent:Lerp(WHITE, 0.4), Enum.Font.GothamBold)

		local track = box(stage, 0, 362, 300, 4, {BackgroundColor3 = Color3.fromRGB(45, 45, 70), BackgroundTransparency = 1})
		round(track)
		local fill = make("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0}, track)
		round(fill)
		make("UIGradient", {Color = ColorSequence.new(accent, GOLD)}, fill)

		-- شرايط السينما فوق وتحت
		local bars = {}
		for i, y in ipairs({0, 1}) do
			bars[i] = make("Frame", {
				AnchorPoint = Vector2.new(0, y), Position = UDim2.new(0, 0, y, 0), Size = UDim2.new(1, 0, 0.2, 0),
				BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 8,
			}, back)
		end
		local flash = make("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 10}, back)
		local hint = make("TextLabel", {
			AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -10), Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1, Text = (CurrentLang ~= "EN") and "اضغط للتخطي" or "Tap to skip",
			TextSize = 12, Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(150, 150, 175), ZIndex = 12,
		}, back)
		local skipBtn = make("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", ZIndex = 20}, back)

		local T0 = os.clock()
		local function skip()
			if os.clock() - T0 > 0.7 then skipped = true end
		end
		skipBtn.MouseButton1Click:Connect(skip)
		skipConn = UserInputService.InputBegan:Connect(function(input)
			if input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return then skip() end
		end)

		local function at(sec)
			while os.clock() - T0 < sec and not skipped do task.wait() end
			return not skipped
		end

		-- ضربة: وميض + موجة + اهتزاز
		local function hit(power)
			flash.BackgroundTransparency = 1 - power
			tw(flash, 0.6, {BackgroundTransparency = 1})
			for i = 1, 3 do
				local ring = box(stage, 0, 200, 40, 40, {BackgroundTransparency = 1})
				round(ring)
				local st = make("UIStroke", {Color = (i == 2) and GOLD or accent, Thickness = 6 - i, Transparency = 0.1}, ring)
				local t = 0.5 + i * 0.25
				tw(ring, t, {Size = UDim2.new(0, 500 + i * 250, 0, 500 + i * 250)})
				tw(st, t, {Transparency = 1}, Enum.EasingStyle.Sine)
			end
			task.spawn(function()
				local start = os.clock()
				while os.clock() - start < 0.35 and stage.Parent do
					local k = (1 - (os.clock() - start) / 0.35) * 14 * power
					stage.Position = UDim2.new(0.5, rng:NextNumber(-k, k), 0.5, rng:NextNumber(-k, k))
					task.wait()
				end
				stage.Position = UDim2.new(0.5, 0, 0.5, 0)
			end)
		end

		tw(back, 0.25, {GroupTransparency = 0})
		EggsMap.PlayIntroMusic()
		T0 = os.clock()

		pcall(function()
			blur = make("BlurEffect", {Name = "AdamIntroBlur", Size = 0}, Lighting)
			tw(blur, 1, {Size = 18})
		end)

		local function timeline()
			-- 0 → 2 ث: تجميع الطاقة
			for _, dot in ipairs(dots) do
				tw(dot, rng:NextNumber(1.4, 1.95), {Position = UDim2.new(0.5, 0, 0.5, 0)}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			end
			if not at(2) then return end

			-- 2 ث: الانفجار
			for _, dot in ipairs(dots) do
				local a = rng:NextNumber(0, math.pi * 2)
				local r = rng:NextNumber(0.2, 0.55)
				tw(dot, 1.2, {Position = UDim2.new(0.5 + math.cos(a) * r, 0, 0.5 + math.sin(a) * r, 0)})
				task.delay(1.2, function()
					if dot.Parent then tw(dot, 4, {Position = dot.Position - UDim2.new(0, 0, 0.12, 0), BackgroundTransparency = 0.6}, Enum.EasingStyle.Linear) end
				end)
			end
			hit(0.9)
			tw(sky, 0.5, {BackgroundTransparency = 0})
			tw(bars[1], 0.7, {Size = UDim2.new(1, 0, 0.09, 0)})
			tw(bars[2], 0.7, {Size = UDim2.new(1, 0, 0.09, 0)})
			for i, e in ipairs(emblem) do
				tw(e.stroke, 0.3, {Transparency = 0})
				tw(e.scale, 0.7, {Scale = 1}, Enum.EasingStyle.Back)
				tw(e.frame, 1.1, {Rotation = (i == 1) and 45 or 225})
			end
			tw(mono, 0.5, {TextTransparency = 0})

			-- 2.5 ث: الاسمين بيدخلوا من الجنبين
			if not at(2.5) then return end
			for _, info in ipairs({{adam, 120}, {yaseen, -105}}) do
				tw(info[1], 0.5, {Position = UDim2.new(0.5, info[2], 0, 225), TextTransparency = 0}, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
			end
			if not at(3) then return end
			hit(0.35)
			tw(andW, 0.3, {TextTransparency = 0})
			tw(divider, 0.8, {Size = UDim2.new(0, 420, 0, 3)})

			-- 4 ث: الاسم بالإنجليزي
			if not at(4) then return end
			hit(0.25)
			tw(eng, 1, {MaxVisibleGraphemes = #eng.Text}, Enum.EasingStyle.Linear)
			tw(tag, 1, {TextTransparency = 0})
			tw(track, 0.3, {BackgroundTransparency = 0})
			tw(fill, 1.9, {Size = UDim2.new(1, 0, 1, 0)}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
			for _, s in ipairs(shines) do tw(s, 1.4, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Linear) end

			-- 6 ث: الختام
			if not at(6) then return end
			hit(0.8)
			tw(stageScale, 1.8, {Scale = base * 1.08}, Enum.EasingStyle.Sine)
			for _, s in ipairs(shines) do
				s.Offset = Vector2.new(-1, 0)
				tw(s, 1.2, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Linear)
			end
			for i, e in ipairs(emblem) do
				tw(e.frame, 1.5, {Rotation = (i == 1) and 225 or 45})
			end
			at(7.7)
		end
		timeline()

		-- الاختفاء
		local outT = skipped and 0.35 or 0.8
		if skipped then EggsMap.StopIntroMusic(0.4) end
		tw(stageScale, outT, {Scale = base * 1.2}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		tw(back, outT, {GroupTransparency = 1}, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		if blur then tw(blur, outT, {Size = 0}) end
		task.wait(outT + 0.05)
	end)

	-- تنظيف مضمون (حتى لو حصل خطأ في المنتصف)
	pcall(function() if skipConn then skipConn:Disconnect() end end)
	pcall(function() if blur then blur:Destroy() end end)
	pcall(function() if gui then gui:Destroy() end end)
	EggsMap.IntroDone = true
end

local SelectorGui = Instance.new("Frame")
SelectorGui.Size = UDim2.new(0, 320, 0, 190)
SelectorGui.Position = UDim2.new(0.5, -160, 0.5, -95)
SelectorGui.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
SelectorGui.BorderSizePixel = 0
SelectorGui.Active = true
SelectorGui.Draggable = true
SelectorGui.Parent = ScreenGui

local SelectorCorner = Instance.new("UICorner")
SelectorCorner.CornerRadius = UDim.new(0, 14)
SelectorCorner.Parent = SelectorGui

local SelectorStroke = Instance.new("UIStroke")
SelectorStroke.Thickness = 2.5
SelectorStroke.Color = CurrentThemeColor
SelectorStroke.Parent = SelectorGui

local SelectorTitle = Instance.new("TextLabel")
SelectorTitle.Size = UDim2.new(1, 0, 0, 50)
SelectorTitle.BackgroundTransparency = 1
SelectorTitle.Text = "اختر نوع جهازك للتشغيل أولاً 🎮"
SelectorTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
SelectorTitle.TextSize = 15
SelectorTitle.Font = Enum.Font.GothamBold
SelectorTitle.Parent = SelectorGui

local PCBtn = Instance.new("TextButton")
PCBtn.Size = UDim2.new(0.85, 0, 0, 45)
PCBtn.Position = UDim2.new(0.075, 0, 0.35, 0)
PCBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 110)
PCBtn.Text = "💻 كمبيوتر (PC Mode)"
PCBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
PCBtn.TextSize = 16
PCBtn.Font = Enum.Font.GothamBold
PCBtn.Parent = SelectorGui

local PCCorner = Instance.new("UICorner")
PCCorner.CornerRadius = UDim.new(0, 8)
PCCorner.Parent = PCBtn

local MobileBtn = Instance.new("TextButton")
MobileBtn.Size = UDim2.new(0.85, 0, 0, 45)
MobileBtn.Position = UDim2.new(0.075, 0, 0.65, 0)
MobileBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 220)
MobileBtn.Text = "📱 هاتف (Mobile Compact Mode)"
MobileBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MobileBtn.TextSize = 16
MobileBtn.Font = Enum.Font.GothamBold
MobileBtn.Parent = SelectorGui

local MobileCorner = Instance.new("UICorner")
MobileCorner.CornerRadius = UDim.new(0, 8)
MobileCorner.Parent = MobileBtn

local BaseWidth, BaseHeight = 310, 410

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, BaseWidth, 0, BaseHeight)
MainFrame.Position = UDim2.new(0.05, 0, 0.02, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(12, 15, 22)
MainFrame.BackgroundTransparency = 0 
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Visible = false 
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 14)
MainCorner.Parent = MainFrame

local MainStroke = Instance.new("UIStroke")
MainStroke.Thickness = 2.5
MainStroke.Color = CurrentThemeColor
MainStroke.Parent = MainFrame

local GradientStroke = Instance.new("UIGradient")
GradientStroke.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, CurrentThemeColor),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(100, 100, 255)),
	ColorSequenceKeypoint.new(1, CurrentThemeColor)
})
GradientStroke.Parent = MainStroke

local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "Legendary_ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 158, 0, 52)
ToggleBtn.Position = UDim2.new(0.02, 0, 0.2, 0)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255) -- اللون الفعلي بييجي من التدرّج (UIGradient)
ToggleBtn.BackgroundTransparency = 0.04
ToggleBtn.Text = ""
ToggleBtn.AutoButtonColor = false
ToggleBtn.Active = true
ToggleBtn.Draggable = true
ToggleBtn.Visible = false
ToggleBtn.Parent = ScreenGui

local ToggleStroke = Instance.new("UIStroke")
ToggleStroke.Thickness = 2.5
ToggleStroke.Color = CurrentThemeColor
ToggleStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
ToggleStroke.Parent = ToggleBtn

-- ============================================================
-- 👑 الزر الخارجي الأسطوري: حدود مضيئة بمذنّب بيلف + هالة نابضة + لمعة بتعدّي
--    + نجوم بتلمع + نبضة لما تضغط + حركة ظهور للواجهة (كلها بتتبع لون الثيم)
--    لو حصل أي خطأ في التأثيرات الزر بيفضل شغّال عادي (كلها داخل pcall).
-- ============================================================
ToggleBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = not MainFrame.Visible
end)

pcall(function()
	local TweenService = game:GetService("TweenService")
	local WHITE = Color3.fromRGB(255, 255, 255)

	local function tw(obj, t, props, style, dir)
		local x = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		x:Play()
		return x
	end
	local function loopTw(obj, t, props, style, dir, reverses)
		TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Linear, dir or Enum.EasingDirection.In, -1, reverses or false), props):Play()
	end
	local function corner(obj, r)
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = obj
		return c
	end
	local function stroke(obj, thick, color, transp)
		local s = Instance.new("UIStroke")
		s.Thickness = thick
		s.Color = color
		s.Transparency = transp or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = obj
		return s
	end

	-- الخلفية: تدرّج غامق + زوايا دائرية (شكل كبسولة)
	corner(ToggleBtn, 26)
	local bgGrad = Instance.new("UIGradient")
	bgGrad.Color = ColorSequence.new(Color3.fromRGB(38, 44, 74), Color3.fromRGB(8, 10, 18))
	bgGrad.Rotation = 90
	bgGrad.Parent = ToggleBtn

	-- الحدود: مذنّب مضيء بيلف حوالين الزر
	local comet = Instance.new("UIGradient")
	comet.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.1),
		NumberSequenceKeypoint.new(0.55, 0.92),
		NumberSequenceKeypoint.new(0.9, 0.92),
		NumberSequenceKeypoint.new(1, 0),
	})
	comet.Parent = ToggleStroke
	loopTw(comet, 2.2, {Rotation = 360})

	-- هالة مضيئة حوالين الزر (نابضة)
	local halos = {}
	local function halo(grow, thick, base)
		local f = Instance.new("Frame")
		f.Name = "AdamHalo"
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, grow, 1, grow)
		f.BackgroundTransparency = 1
		corner(f, 26 + math.floor(grow / 2))
		local s = stroke(f, thick, CurrentThemeColor, base)
		f.Parent = ToggleBtn
		loopTw(s, 1.3, {Transparency = base - 0.12}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, true)
		table.insert(halos, {stroke = s, thick = thick})
	end
	halo(10, 8, 0.88)
	halo(22, 12, 0.94)

	-- إطار داخلي رفيع
	local rim = Instance.new("Frame")
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.new(0.5, 0, 0.5, 0)
	rim.Size = UDim2.new(1, -8, 1, -8)
	rim.BackgroundTransparency = 1
	corner(rim, 22)
	local rimStroke = stroke(rim, 1, CurrentThemeColor, 0.7)
	rim.Parent = ToggleBtn

	-- الأيقونة (دائرية بحلقة ملوّنة)
	local FlagIcon = Instance.new("ImageLabel")
	FlagIcon.Size = UDim2.new(0, 30, 0, 30)
	FlagIcon.Position = UDim2.new(0, 12, 0.5, -15)
	FlagIcon.BackgroundTransparency = 1
	FlagIcon.Image = "rbxassetid://111333712"
	FlagIcon.Parent = ToggleBtn
	corner(FlagIcon, 15)
	local flagStroke = stroke(FlagIcon, 2, CurrentThemeColor, 0)

	-- النص: ADAM بتدرّج لوني بيتحرك + سطر صغير تحته
	local BtnText = Instance.new("TextLabel")
	BtnText.Size = UDim2.new(1, -78, 0, 24)
	BtnText.Position = UDim2.new(0, 52, 0, 7)
	BtnText.BackgroundTransparency = 1
	BtnText.Text = "ADAM"
	BtnText.TextColor3 = WHITE
	BtnText.TextSize = 19
	BtnText.Font = Enum.Font.GothamBlack
	BtnText.TextXAlignment = Enum.TextXAlignment.Left
	BtnText.Parent = ToggleBtn
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Parent = BtnText
	titleGrad.Offset = Vector2.new(-1, 0)
	loopTw(titleGrad, 2.2, {Offset = Vector2.new(1, 0)})

	local SubText = Instance.new("TextLabel")
	SubText.Size = UDim2.new(1, -78, 0, 14)
	SubText.Position = UDim2.new(0, 52, 0, 31)
	SubText.BackgroundTransparency = 1
	SubText.Text = "⚡ LEGENDARY"
	SubText.TextColor3 = CurrentThemeColor
	SubText.TextSize = 9
	SubText.Font = Enum.Font.GothamBold
	SubText.TextXAlignment = Enum.TextXAlignment.Left
	SubText.Parent = ToggleBtn

	-- نقطة الحالة (أخضر = الواجهة مفتوحة)
	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 9, 0, 9)
	dot.Position = UDim2.new(1, -20, 0.5, -4)
	dot.BorderSizePixel = 0
	corner(dot, 5)
	dot.Parent = ToggleBtn
	local function refreshDot()
		dot.BackgroundColor3 = MainFrame.Visible and Color3.fromRGB(0, 255, 140) or Color3.fromRGB(120, 125, 140)
	end
	refreshDot()
	MainFrame:GetPropertyChangedSignal("Visible"):Connect(refreshDot)

	-- لمعة بتعدّي على الزر كل كم ثانية
	local shine = Instance.new("Frame")
	shine.Size = UDim2.new(1, 0, 1, 0)
	shine.BackgroundColor3 = WHITE
	shine.BorderSizePixel = 0
	shine.ZIndex = 10
	corner(shine, 26)
	local shineGrad = Instance.new("UIGradient")
	shineGrad.Rotation = 25
	shineGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.42, 1),
		NumberSequenceKeypoint.new(0.5, 0.55),
		NumberSequenceKeypoint.new(0.58, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	shineGrad.Parent = shine
	shine.Parent = ToggleBtn
	task.spawn(function()
		while ScreenGui and ScreenGui.Parent do
			shineGrad.Offset = Vector2.new(-1, 0)
			tw(shineGrad, 0.9, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			task.wait(3.1)
		end
	end)

	-- نجوم بتلمع حوالين الزر
	local sparks = {}
	for _, p in ipairs({
		UDim2.new(0, -6, 0, -8), UDim2.new(1, -8, 0, -10),
		UDim2.new(0.32, 0, 1, -4), UDim2.new(0.86, 0, 1, -6),
	}) do
		local s = Instance.new("TextLabel")
		s.Size = UDim2.new(0, 14, 0, 14)
		s.Position = p
		s.BackgroundTransparency = 1
		s.Text = "✦"
		s.TextSize = 13
		s.Font = Enum.Font.GothamBold
		s.TextTransparency = 1
		s.ZIndex = 11
		s.Parent = ToggleBtn
		table.insert(sparks, s)
		task.spawn(function()
			task.wait(math.random() * 2)
			while ScreenGui and ScreenGui.Parent do
				tw(s, 0.35, {TextTransparency = 0, Rotation = 45})
				task.wait(0.4)
				tw(s, 0.5, {TextTransparency = 1, Rotation = 90})
				task.wait(1 + math.random() * 2.5)
				s.Rotation = 0
			end
		end)
	end

	-- كل الألوان تتبع لون الثيم المختار
	task.spawn(function()
		while ScreenGui and ScreenGui.Parent do
			local c = CurrentThemeColor
			local soft = c:Lerp(WHITE, 0.55)
			rimStroke.Color = c
			flagStroke.Color = c
			SubText.TextColor3 = soft
			for _, h in ipairs(halos) do h.stroke.Color = c end
			for _, s in ipairs(sparks) do s.TextColor3 = soft end
			titleGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, WHITE),
				ColorSequenceKeypoint.new(0.5, soft),
				ColorSequenceKeypoint.new(1, WHITE),
			})
			task.wait(0.25)
		end
	end)

	-- تفاعل: تكبير عند المرور + انضغاط عند الضغط
	local sc = Instance.new("UIScale")
	sc.Parent = ToggleBtn
	local hover = false
	ToggleBtn.MouseEnter:Connect(function()
		hover = true
		tw(sc, 0.18, {Scale = 1.07}, Enum.EasingStyle.Back)
		for _, h in ipairs(halos) do tw(h.stroke, 0.2, {Thickness = h.thick * 1.5}) end
	end)
	ToggleBtn.MouseLeave:Connect(function()
		hover = false
		tw(sc, 0.18, {Scale = 1})
		for _, h in ipairs(halos) do tw(h.stroke, 0.2, {Thickness = h.thick}) end
	end)
	ToggleBtn.MouseButton1Down:Connect(function() tw(sc, 0.08, {Scale = 0.92}) end)
	ToggleBtn.MouseButton1Up:Connect(function()
		tw(sc, 0.22, {Scale = hover and 1.07 or 1}, Enum.EasingStyle.Back)
	end)

	-- لما تضغط: نبضة حلقة بتتوسع + الواجهة تطلع بحركة (Pop)
	ToggleBtn.MouseButton1Click:Connect(function()
		pcall(function()
			local burst = Instance.new("Frame")
			burst.AnchorPoint = Vector2.new(0.5, 0.5)
			burst.Position = UDim2.new(0.5, 0, 0.5, 0)
			burst.Size = UDim2.new(1, 0, 1, 0)
			burst.BackgroundTransparency = 1
			corner(burst, 26)
			local bs = stroke(burst, 3, CurrentThemeColor, 0)
			burst.Parent = ToggleBtn
			tw(burst, 0.55, {Size = UDim2.new(1.45, 0, 1.9, 0)})
			tw(bs, 0.55, {Transparency = 1, Thickness = 0.5})
			task.delay(0.6, function() pcall(function() burst:Destroy() end) end)
		end)

		pcall(function()
			if not MainFrame.Visible then return end
			if EggsMap.OpenTween and EggsMap.OpenTween.PlaybackState == Enum.PlaybackState.Playing then
				EggsMap.OpenTween:Cancel()
				if EggsMap.OpenTarget then MainFrame.Position = EggsMap.OpenTarget end
			end
			local target = MainFrame.Position
			EggsMap.OpenTarget = target
			MainFrame.Position = target + UDim2.new(0, 0, 0, 26)
			EggsMap.OpenTween = tw(MainFrame, 0.38, {Position = target}, Enum.EasingStyle.Back)
		end)
	end)
end)


local UpdatesFrameStroke, HopFrameStroke, ThemeFrameStroke

local function ApplyThemeColor(color, fast)
	CurrentThemeColor = color
	MainStroke.Color = color
	ToggleStroke.Color = color
	if SelectorStroke then SelectorStroke.Color = color end
	if UpdatesFrameStroke then UpdatesFrameStroke.Color = color end
	if HopFrameStroke then HopFrameStroke.Color = color end
	if ThemeFrameStroke then ThemeFrameStroke.Color = color end
	-- (لون العنوان بييجي من التدرّج المتحرك)
	if UpdatesTitle then UpdatesTitle.TextColor3 = color end
	if ThemeTitleText then ThemeTitleText.TextColor3 = color end
	
	if EggsMap.Rainbow then
		MainStroke.Color = Color3.new(1, 1, 1) -- التدرّج نفسه هو الرينبو
	else
		GradientStroke.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, color),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(120, 120, 255)),
			ColorSequenceKeypoint.new(1, color)
		})
	end

	-- حواف واجهة "فريق" تتحدث فوراً بنفس اللون
	if not fast and MvsActiveState and EggsMap.Sweep then
		task.spawn(EggsMap.Sweep)
	end
end

PCBtn.MouseButton1Click:Connect(function()
	SelectorGui:Destroy()
	EggsMap.IsMobile = false
	if EggsMap.ApplyLayoutMode then pcall(EggsMap.ApplyLayoutMode) end
	BaseWidth, BaseHeight = 310, 410
	MainFrame.Size = UDim2.new(0, BaseWidth, 0, BaseHeight)
	MainFrame.Visible = true
	ToggleBtn.Visible = true
	task.spawn(EggsMap.PlayIntro)
end)

MobileBtn.MouseButton1Click:Connect(function()
	SelectorGui:Destroy()
	EggsMap.IsMobile = true
	if EggsMap.ApplyLayoutMode then pcall(EggsMap.ApplyLayoutMode) end
	BaseWidth, BaseHeight = 265, 410
	MainFrame.Size = UDim2.new(0, BaseWidth, 0, BaseHeight)
	MainFrame.Visible = true
	ToggleBtn.Visible = true
	task.spawn(EggsMap.PlayIntro)
end)

local TitleFrame = Instance.new("Frame")
TitleFrame.Size = UDim2.new(1, 0, 0, 54)
TitleFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 30)
TitleFrame.BackgroundTransparency = 0.4
TitleFrame.BorderSizePixel = 0
TitleFrame.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 14)
TitleCorner.Parent = TitleFrame

TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(0.58, 0, 1, 0)
TitleLabel.Position = UDim2.new(0.04, 0, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = Translations[CurrentLang].Title
TitleLabel.TextColor3 = CurrentThemeColor
TitleLabel.TextSize = 11
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleFrame

LangBtnRef = Instance.new("TextButton")
LangBtnRef.Size = UDim2.new(0, 50, 0, 28)
LangBtnRef.Position = UDim2.new(0.63, 0, 0.24, 0)
LangBtnRef.BackgroundColor3 = Color3.fromRGB(28, 35, 50)
LangBtnRef.BackgroundTransparency = 0.3
LangBtnRef.Text = Translations[CurrentLang].LangBtn
LangBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
LangBtnRef.TextSize = 11
LangBtnRef.Font = Enum.Font.GothamBold
LangBtnRef.Parent = TitleFrame

local LangCorner = Instance.new("UICorner")
LangCorner.CornerRadius = UDim.new(0, 6)
LangCorner.Parent = LangBtnRef

local CloseUIBtn = Instance.new("TextButton")
CloseUIBtn.Size = UDim2.new(0, 28, 0, 28)
CloseUIBtn.Position = UDim2.new(0.83, 0, 0.24, 0)
CloseUIBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
CloseUIBtn.BackgroundTransparency = 0.3
CloseUIBtn.Text = "X"
CloseUIBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseUIBtn.TextSize = 12
CloseUIBtn.Font = Enum.Font.GothamBold
CloseUIBtn.Parent = TitleFrame

local CloseCorner = Instance.new("UICorner")
CloseCorner.CornerRadius = UDim.new(0, 6)
CloseCorner.Parent = CloseUIBtn

-- دوال تشغيل/إيقاف ماب سرقت البيض
local function EggsMapContainers()
	local list = {CoreGui, LocalPlayer:FindFirstChild("PlayerGui")}
	pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			if h then table.insert(list, h) end
		end
	end)
	return list
end

local function EggsMapSnapshot()
	local set = {}
	for _, container in ipairs(EggsMapContainers()) do
		if container then
			for _, child in ipairs(container:GetChildren()) do set[child] = true end
		end
	end
	return set
end

-- ============================================================
-- 🌐 محرك الترجمة التلقائية لواجهات السكربتات الخارجية
--    (ماب سرقت البيض + فريق) - يتبع زر اللغة AR / EN
-- ============================================================
EggsMap.NamePatterns = {
	"[cC][eE][bB][oO]%s*[hH][iI][tT]",
	"[cC][eE][bB][oO]%s*[sS][cC][rR][iI][pP][tT][sS]",
}

function EggsMap.Rebrand(text)
	for _, p in ipairs(EggsMap.NamePatterns) do
		text = text:gsub(p, "ادم وياسين")
	end
	return text
end

function EggsMap.NameFor(lang)
	return (lang == "AR") and "ادم وياسين" or "ADAM & YASEEN"
end

-- ترجمة نص واحد عبر Google Translate (تحافظ على الأرقام والاسم)
-- يحوّل الأرقام لعلامات {1},{2}.. عشان نفس الجملة بأرقام مختلفة تستخدم نفس الترجمة (بدل طلب جديد لكل رقم)
function EggsMap.NumTemplate(text)
	local nums = {}
	local t = text:gsub("%d+[%.,]?%d*", function(n)
		table.insert(nums, n)
		return "{" .. #nums .. "}"
	end)
	return t, nums
end

function EggsMap.FillNums(s, nums)
	return (s:gsub("{%s*(%d+)%s*}", function(i) return nums[tonumber(i)] or "" end))
end

function EggsMap.TranslateRaw(text, lang, keepTemplate)
	local t = text
	t = t:gsub("ادم وياسين", "{N}")
	t = t:gsub("ADAM & YASEEN", "{N}")
	local nums = {}
	t = t:gsub("%d+[%.,]?%d*", function(n)
		table.insert(nums, n)
		return "{" .. #nums .. "}"
	end)

	local probe = (t:gsub("{%d+}", "")):gsub("{N}", "")
	local out = t
	if probe:find("%a") or probe:find("[\216-\219]") then
		local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=auto&tl="
			.. ((lang == "AR") and "ar" or "en") .. "&dt=t&q=" .. HttpService:UrlEncode(t)
		local data = HttpService:JSONDecode(game:HttpGet(url))
		out = ""
		for _, seg in ipairs(data[1]) do
			out = out .. tostring(seg[1] or "")
		end
	end

	if not keepTemplate then
		out = out:gsub("{%s*(%d+)%s*}", function(i) return nums[tonumber(i)] or "" end)
	end
	local name = EggsMap.NameFor(lang)
	out = out:gsub("{%s*[Nn]%s*}", function() return name end)
	return out
end

function EggsMap.ProcessQueue()
	local ext = EggsMap.Ext
	if ext.Working then return end
	ext.Working = true
	task.spawn(function()
		while #ext.Queue > 0 do
			local item = table.remove(ext.Queue, 1)
			local ok, res = pcall(EggsMap.TranslateRaw, item.text, item.lang, true)
			if ok and res and res ~= "" then
				ext.Cache[item.key] = res
			else
				ext.Failed[item.key] = os.clock()
			end
			ext.Queued[item.key] = nil
			task.wait(0.1)
		end
		ext.Working = false
	end)
end

-- يرجع النص المطلوب للغة الحالية (والثاني: هل الترجمة لسه قيد التحميل)
function EggsMap.Desired(orig, lang)
	local up = orig:upper()
	if lang == "AR" then
		if up == "OFF" then return "غلق", false end
		if up == "ON" then return "فتح", false end
	else
		if orig == "غلق" or orig == "إغلاق" then return "OFF", false end
		if orig == "فتح" or orig == "تفعيل" then return "ON", false end
	end
	local hasAr = orig:find("[\216-\219]") ~= nil
	local hasLatin = orig:find("%a") ~= nil
	if not hasAr and not hasLatin then return orig, false end
	if lang == "AR" and hasAr then return orig, false end
	if lang == "EN" and not hasAr then return orig, false end
	if orig:find("<") and orig:find(">") then return orig, false end

	local ext = EggsMap.Ext
	local tmpl, nums = EggsMap.NumTemplate(orig)
	local key = lang .. "|" .. tmpl
	local cached = ext.Cache[key]
	if cached then return EggsMap.FillNums(cached, nums), false end
	local failedAt = ext.Failed[key]
	if failedAt and os.clock() - failedAt < 15 then return orig, false end
	if ext.Count >= 400 then return orig, false end
	if #ext.Queue >= 40 then return orig, true end
	if not ext.Queued[key] then
		ext.Count = ext.Count + 1
		ext.Queued[key] = true
		table.insert(ext.Queue, {key = key, text = orig, lang = lang})
		EggsMap.ProcessQueue()
	end
	return orig, true
end

-- 🎨 حواف واجهة "فريق" = نفس حواف سكربت ادم وياسين بالضبط (اللون + التدرج) وتتبع الثيم
function EggsMap.IsAccentOrange(c)
	local h, sat, v = c:ToHSV()
	return h >= 0.04 and h <= 0.12 and sat >= 0.55 and v >= 0.6
end

function EggsMap.HasTeamSignature(gui)
	local n = 0
	for _, d in ipairs(gui:GetDescendants()) do
		n = n + 1
		if n > 800 then break end
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			local t = d.Text:upper()
			if t:find("ARHANGELS") or t:find("TEAM") or d.Text == "فريق" then
				return true
			end
		end
	end
	return false
end

-- يسجّل عناصر الحواف في واجهة الفريق (مرة واحدة) عشان نثبّت لونها كل فريم
function EggsMap.Register(d)
	local set = EggsMap.EnforceSet
	if set[d] then return end

	if d:IsA("UIStroke") then
		local p = d.Parent
		local isText = p and (p:IsA("TextLabel") or p:IsA("TextButton") or p:IsA("TextBox"))
		if isText then
			if EggsMap.IsAccentOrange(d.Color) then set[d] = {k = "tstroke"} end
		else
			local g = d:FindFirstChild("AdamGradient")
			if not g then
				g = Instance.new("UIGradient")
				g.Name = "AdamGradient"
				g.Parent = d
			end
			local others = {}
			for _, o in ipairs(d:GetChildren()) do
				if o:IsA("UIGradient") and o ~= g then table.insert(others, o) end
			end
			set[d] = {k = "stroke", g = g, o = others}
		end
	elseif d:IsA("GuiObject") then
		if d.BorderSizePixel > 0 then
			set[d] = {k = "border"}
		elseif d:IsA("Frame") or d:IsA("ScrollingFrame") then
			local a = d.AbsoluteSize
			local thin = math.min(a.X, a.Y) <= 4 and math.max(a.X, a.Y) >= 16
			if d.BackgroundTransparency < 1 and (thin or EggsMap.IsAccentOrange(d.BackgroundColor3)) then
				set[d] = {k = "bg"}
			end
		elseif d:IsA("ImageLabel") or d:IsA("ImageButton") then
			if EggsMap.IsAccentOrange(d.ImageColor3) then set[d] = {k = "img"} end
		end
	end
end

-- 📱 وضع الهاتف: نصغّر نوافذ واجهة الفريق عشان تناسب الشاشة الصغيرة
function EggsMap.ApplyMobileScale(gui)
	if not EggsMap.IsMobile then return end
	for _, f in ipairs(gui:GetChildren()) do
		if f:IsA("GuiObject") then
			local us = f:FindFirstChildOfClass("UIScale")
			if not us then
				us = Instance.new("UIScale")
				us.Name = "AdamMobileScale"
				us.Scale = EggsMap.MobileScale
				us.Parent = f
				EggsMap.Ext.ScaleOrig[us] = 1
			elseif not EggsMap.Ext.ScaleOrig[us] then
				EggsMap.Ext.ScaleOrig[us] = us.Scale
				us.Scale = us.Scale * EggsMap.MobileScale
			end
		end
	end
end

-- 🔢 رقم حجم المربع بين زرّي (-) و (+): بيتحط جوا زر (-) وبياخد مكان الفراغ اللي بين الزرين بالضبط
function EggsMap.EnsureBoxNumber()
	local nl = EggsMap.BoxNumber
	if nl and nl.Parent then return end
	local m, p = EggsMap.MinusBtn, EggsMap.PlusBtn
	if not (m and p and m.Parent and p.Parent) then return end
	if m.AbsoluteSize.X <= 0 or m.AbsoluteSize.Y <= 0 then return end
	local gap = p.AbsolutePosition.X - (m.AbsolutePosition.X + m.AbsoluteSize.X)
	if gap < 12 then return end

	local l = Instance.new("TextLabel")
	l.Name = "AdamBoxNumber"
	l.BackgroundTransparency = 1
	l.BorderSizePixel = 0
	l.Position = UDim2.new(1, 0, 0, 0)
	l.Size = UDim2.new(gap / m.AbsoluteSize.X, 0, 1, 0)
	l.Font = Enum.Font.GothamBlack
	l.TextColor3 = Color3.fromRGB(255, 255, 255)
	l.TextScaled = true
	l.Text = "—"
	l.ZIndex = m.ZIndex + 1
	local c = Instance.new("UITextSizeConstraint")
	c.MaxTextSize = 16
	c.MinTextSize = 6
	c.Parent = l
	l.Parent = m
	EggsMap.BoxNumber = l
end

-- يلقى: (1) عنوان الواجهة "ARHANGELS TEAM" (2) نص المربع الصغير اللي فيه زرّي - و +
function EggsMap.ScanTeamLabels(objs)
	for _, d in ipairs(objs) do
		if d:IsA("TextLabel") or d:IsA("TextButton") then
			if d.Text:upper():find("ARHANGELS") then
				EggsMap.TitleSet[d] = true
			end
		end
	end

	if not (EggsMap.MinusBtn and EggsMap.MinusBtn.Parent) or not (EggsMap.PlusBtn and EggsMap.PlusBtn.Parent) then
		for _, d in ipairs(objs) do
			if d:IsA("TextButton") then
				local t = d.Text
				if t == "-" or t == "−" or t == "–" then
					if not (EggsMap.MinusBtn and EggsMap.MinusBtn.Parent) then EggsMap.MinusBtn = d end
				elseif t == "+" then
					if not (EggsMap.PlusBtn and EggsMap.PlusBtn.Parent) then EggsMap.PlusBtn = d end
				end
			end
		end
	end
	EggsMap.EnsureBoxNumber()
	EggsMap.HookBoxButtons()

	if EggsMap.SizeLabel and EggsMap.SizeLabel.Parent then return end
	for _, d in ipairs(objs) do
		if d:IsA("TextButton") or d:IsA("TextLabel") then
			local t = d.Text
			if t == "-" or t == "+" or t == "−" or t == "–" then
				local anc, found = d.Parent, nil
				for _ = 1, 4 do
					if not anc or anc:IsA("ScreenGui") then break end
					for _, l in ipairs(anc:GetDescendants()) do
						if l:IsA("TextLabel") and l.Name ~= "AdamBoxNumber" and l.Text ~= "" and not EggsMap.TitleSet[l] and l.AbsoluteSize.Y > 0 then
							local u = l.Text:upper()
							if u ~= "ON" and u ~= "OFF" and l.Text ~= "فتح" and l.Text ~= "غلق"
								and l.Text ~= "-" and l.Text ~= "+" then
								found = l
								break
							end
						end
					end
					if found then break end
					anc = anc.Parent
				end
				if found then
					EggsMap.SizeLabel = found
					return
				end
			end
		end
	end
end

function EggsMap.IsSpecialLabel(d)
	return EggsMap.TitleSet[d] or d == EggsMap.SizeLabel or EggsMap.OnOffSet[d]
end

-- 🔢 رقم حجم المربع: بنقرأ حجم مربعات اللاعبين التانيين (HumanoidRootPart / Head) ونعرض أكبر قيمة
EggsMap.BoxBase = 2     -- الحجم الافتراضي للمربع (المستوى 1)
EggsMap.BoxStep = 1     -- مقدار الزيادة في كل ضغطة (+): واحد
EggsMap.BoxHooked = setmetatable({}, {__mode = "k"})

-- أي ضغطة على (+) أو (-) بتشغّل تحديث الرقم كل فريم لفترة قصيرة، فالرقم يتبع المربع فوراً
function EggsMap.HookBoxButtons()
	for _, b in ipairs({EggsMap.MinusBtn, EggsMap.PlusBtn}) do
		if b and b.Parent and not EggsMap.BoxHooked[b] then
			EggsMap.BoxHooked[b] = true
			local function burst() EggsMap.BoxBurstUntil = os.clock() + 1.5 end
			pcall(function() b.MouseButton1Down:Connect(burst) end)
			pcall(function() b.Activated:Connect(burst) end)
		end
	end
end

function EggsMap.BoxValueText()
	local now = os.clock()
	local gap = (now < (EggsMap.BoxBurstUntil or 0)) and 0 or 0.05
	if now - (EggsMap.BoxLast or 0) >= gap then
		EggsMap.BoxLast = now
		local best
		for _, p in ipairs(Players:GetPlayers()) do
			local char = p ~= LocalPlayer and p.Character
			if char then
				for _, part in ipairs({char:FindFirstChild("HumanoidRootPart"), char:FindFirstChild("Head")}) do
					if part and part:IsA("BasePart") then
						local x = part.Size.X
						if not best or x > best then best = x end
					end
				end
			end
		end
		if best then
			-- الرقم: الحجم الافتراضي (2) = 1 ، وكل ضغطة (+) بتزيد واحد، وكل ضغطة (-) بتنقص واحد → 1 2 3 4 ...
			local level = math.floor((best - EggsMap.BoxBase) / EggsMap.BoxStep + 0.5) + 1
			if level < 0 then level = 0 end
			EggsMap.BoxText = tostring(level)
		else
			EggsMap.BoxText = "—"
		end
	end
	return EggsMap.BoxText or "—"
end

-- يشتغل كل فريم (آخر أولوية): يثبّت ألوان الحواف واسم الواجهة، فما في وميض أبداً
function EggsMap.EnforceStep()
	local theme = CurrentThemeColor
	local mainColor = MainStroke.Color
	for inst, e in pairs(EggsMap.EnforceSet) do
		if inst.Parent then
			local k = e.k
			if k == "stroke" then
				if inst.Color ~= mainColor then inst.Color = mainColor end
				local g = e.g
				if g and g.Parent then
					if EggsMap.Ext.GradApplied[g] ~= theme then
						g.Color = GradientStroke.Color
						EggsMap.Ext.GradApplied[g] = theme
					end
					if not g.Enabled then g.Enabled = true end
				end
				for _, og in ipairs(e.o) do
					if og.Parent and og.Enabled then og.Enabled = false end
				end
			elseif k == "tstroke" then
				if inst.Color ~= theme then inst.Color = theme end
			elseif k == "border" then
				if inst.BorderColor3 ~= theme then inst.BorderColor3 = theme end
			elseif k == "bg" then
				if inst.BackgroundColor3 ~= theme then inst.BackgroundColor3 = theme end
			elseif k == "img" then
				if inst.ImageColor3 ~= theme then inst.ImageColor3 = theme end
			end
		end
	end

	local isAR = (CurrentLang == "AR")

	-- العنوان: "فريق"
	local titleWant = isAR and "فريق" or "TEAM"
	for tl in pairs(EggsMap.TitleSet) do
		if tl.Parent and tl.Text ~= titleWant then tl.Text = titleWant end
	end

	-- المربع الصغير: "حجم المربع"
	local sl = EggsMap.SizeLabel
	local nl = EggsMap.BoxNumber
	local hasNumber = nl and nl.Parent
	local boxText = EggsMap.BoxValueText()
	if hasNumber and nl.Text ~= boxText then nl.Text = boxText end
	if sl and sl.Parent then
		local baseText = isAR and "حجم المربع" or "BOX SIZE"
		local want = hasNumber and baseText or (baseText .. ": " .. boxText)
		if sl.Text ~= want then sl.Text = want end
	end

	-- زر ON / OFF  ←  فتح / غلق (بيتبع حالة الزر الحقيقية)
	for ol in pairs(EggsMap.OnOffSet) do
		if ol.Parent then
			local t = ol.Text
			local u = t:upper()
			local want
			if isAR then
				if u == "ON" or t == "تفعيل" then want = "فتح"
				elseif u == "OFF" or t == "إغلاق" then want = "غلق" end
			else
				if t == "فتح" or t == "تفعيل" then want = "ON"
				elseif t == "غلق" or t == "إغلاق" then want = "OFF" end
			end
			if want and t ~= want then ol.Text = want end
		end
	end
end

function EggsMap.StartEnforce()
	pcall(function()
		RunService:UnbindFromRenderStep("Adam_TeamTheme")
	end)
	pcall(function()
		RunService:BindToRenderStep("Adam_TeamTheme", Enum.RenderPriority.Last.Value + 1, EggsMap.EnforceStep)
	end)
end

function EggsMap.StopEnforce()
	pcall(function()
		RunService:UnbindFromRenderStep("Adam_TeamTheme")
	end)
	EggsMap.EnforceSet = setmetatable({}, {__mode = "k"})
	EggsMap.TitleSet = setmetatable({}, {__mode = "k"})
	EggsMap.OnOffSet = setmetatable({}, {__mode = "k"})
	EggsMap.SizeLabel = nil
	EggsMap.MinusBtn = nil
	EggsMap.PlusBtn = nil
	EggsMap.BoxNumber = nil
end

function EggsMap.Sweep()
	local lang = CurrentLang
	local ext = EggsMap.Ext
	local now = os.clock()
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")

	for _, container in ipairs(EggsMapContainers()) do
		if container then
			for _, child in ipairs(container:GetChildren()) do
				if child ~= ScreenGui and child:IsA("ScreenGui") then
					-- يتحدد مرة واحدة: هل الواجهة دي تبع (فريق/ماب البيض) ولا تبع اللعبة؟
					local owned = ext.Owned[child]
					if owned == nil and (ext.NextCheck[child] or 0) <= now then
						owned = false
						local newForEgg = EggsMap.Active and not EggsMap.Before[child]
						local newForMvs = MvsActiveState and not EggsMap.MvsBefore[child]
						if newForEgg or newForMvs then
							if newForMvs and newForEgg then
								ext.Kind[child] = ((EggsMap.EggStart or 0) > (EggsMap.MvsStart or 0)) and "egg" or "mvs"
							else
								ext.Kind[child] = newForMvs and "mvs" or "egg"
							end
							if container ~= playerGui then
								owned = true
								pcall(function() child.DisplayOrder = 2147483645 end)
							else
								-- واجهات اللعبة (PlayerGui): بس لو ظهرت بعد التفعيل مباشرة
								local startedAt = math.max(EggsMap.EggStart or 0, EggsMap.MvsStart or 0)
								owned = (now - startedAt) < 20
								-- أو لو فيها علامة سكربت الفريق (حتى لو اتأخرت في الظهور)
								if not owned and newForMvs and (now - (EggsMap.MvsStart or 0)) < 45 then
									if EggsMap.HasTeamSignature(child) then
										owned = true
										ext.Kind[child] = "mvs"
									else
										owned = nil
										ext.NextCheck[child] = now + 2
									end
								end
							end
						end
						ext.Owned[child] = owned
					end

					if owned then
						if ext.Kind[child] == "mvs" then EggsMap.TeamGuis[child] = true end
						pcall(function()
							local objs = child:GetDescendants()
							if #objs > 1500 then return end -- واجهة ضخمة: نتجاهلها عشان ما نعلّق اللعبة
							table.insert(objs, child)
							local kind = ext.Kind[child]
							if kind == "mvs" then
								EggsMap.ScanTeamLabels(objs)
								EggsMap.ApplyMobileScale(child)
							end
							for _, d in ipairs(objs) do
								if kind == "mvs" then
									EggsMap.Register(d)
									if d:IsA("TextLabel") or d:IsA("TextButton") then
										local t0 = d.Text
										local u0 = t0:upper()
										if u0 == "ON" or u0 == "OFF" or t0 == "فتح" or t0 == "غلق" or t0 == "تفعيل" or t0 == "إغلاق" then
											EggsMap.OnOffSet[d] = true
										end
									end
								end
								if (d:IsA("TextLabel") or d:IsA("TextButton")) and not EggsMap.IsSpecialLabel(d) then
									local st = ext.State[d]
									local cur = d.Text
									if not (st and cur == st.shown and st.lang == lang and not st.pending) then
										local orig = (st and cur == st.shown) and st.orig or cur
										orig = EggsMap.Rebrand(orig)
										local desired, pending = EggsMap.Desired(orig, lang)
										if desired ~= cur then d.Text = desired end
										ext.State[d] = {orig = orig, shown = desired, lang = lang, pending = pending}
									end
								end
							end
						end)
					end
				end
			end
		end
	end
end

EggsMap.Stop = function()
	local wasActive = EggsMap.Active
	EggsMap.Active = false
	if EggsMap.Loaded then
		pcall(function()
			if typeof(EggsMap.Loaded) == "Instance" then
				EggsMap.Loaded:Destroy()
			elseif type(EggsMap.Loaded) == "table" and EggsMap.Loaded.Destroy then
				EggsMap.Loaded:Destroy()
			end
		end)
		EggsMap.Loaded = nil
	end
	-- حذف كل واجهة اتعرّفنا عليها كتبع للماب
	for g, owned in pairs(EggsMap.Ext.Owned) do
		if owned and EggsMap.Ext.Kind[g] == "egg" then
			pcall(function() g:Destroy() end)
		end
	end
	-- حذف أي واجهة جديدة أنشأها سكربت الماب بعد تشغيله (فقط لو كان شغّال فعلاً، وبعيداً عن PlayerGui = واجهات اللعبة)
	if wasActive then
		local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
		for _, container in ipairs(EggsMapContainers()) do
			if container and container ~= playerGui then
				for _, child in ipairs(container:GetChildren()) do
					if not EggsMap.Before[child] and child ~= ScreenGui and child:IsA("ScreenGui")
						and not EggsMap.TeamGuis[child] and EggsMap.Ext.Kind[child] ~= "mvs"
						and child.Name ~= "Legendary_Core_UI" and not child.Name:find("Roblox") then
						pcall(function() child:Destroy() end)
					end
				end
			end
		end
	end
end

-- 🚫 حجب الخطوط الصفراء (Beam) البتوريك أماكن اللاعبين من سكربت "فريق"
EggsMap.LinesBlocked = false
EggsMap.LineConns = {}
EggsMap.HiddenLines = setmetatable({}, {__mode = "k"})

-- يرجع شخصية اللاعب اللي الجزء ده تابع ليها (لو في)
function EggsMap.CharOf(inst)
	local m = inst and inst:FindFirstAncestorWhichIsA("Model")
	while m do
		if Players:GetPlayerFromCharacter(m) then return m end
		local p = m.Parent
		if p and p:IsA("Model") then
			m = p
		else
			m = p and p:FindFirstAncestorWhichIsA("Model") or nil
		end
	end
	return nil
end

function EggsMap.InTopContainer(d)
	if d:IsDescendantOf(CoreGui) then return true end
	local ok, res = pcall(function()
		if typeof(gethui) == "function" then
			local h = gethui()
			return h ~= nil and d:IsDescendantOf(h)
		end
		return false
	end)
	return ok and res == true
end

-- خط التتبع ممكن يكون Beam أو Adornment أو Part رفيع أو Frame رفيع. الأسامي (BillboardGui) مش بنلمسها
function EggsMap.IsYellow(c)
	return c.R > 0.75 and c.G > 0.75 and c.B < 0.45
end

function EggsMap.IsEspLine(d)
	if d:IsA("Beam") then
		if EggsMap.InTopContainer(d) then return true end
		local k = d.Color.Keypoints[1]
		if k and EggsMap.IsYellow(k.Value) then return true end
		local c0 = d.Attachment0 and EggsMap.CharOf(d.Attachment0)
		local c1 = d.Attachment1 and EggsMap.CharOf(d.Attachment1)
		if c0 and c1 then return true end
		local mine = LocalPlayer.Character
		return mine ~= nil and c0 ~= c1 and (c0 == mine or c1 == mine)
	elseif d:IsA("LineHandleAdornment") then
		return EggsMap.InTopContainer(d) or EggsMap.IsYellow(d.Color3)
	elseif d:IsA("CylinderHandleAdornment") then
		return d.Radius <= 0.4 and d.Height >= 3
	elseif d:IsA("BoxHandleAdornment") then
		local s = d.Size
		local thin = (s.X <= 0.4 and 1 or 0) + (s.Y <= 0.4 and 1 or 0) + (s.Z <= 0.4 and 1 or 0)
		return thin >= 2 and math.max(s.X, s.Y, s.Z) >= 3
	elseif d:IsA("BasePart") then
		local s = d.Size
		local thin = (s.X <= 0.35 and 1 or 0) + (s.Y <= 0.35 and 1 or 0) + (s.Z <= 0.35 and 1 or 0)
		return thin >= 2 and math.max(s.X, s.Y, s.Z) >= 3 and d.Anchored and not d.CanCollide
			and EggsMap.IsYellow(d.Color)
	elseif d:IsA("Frame") then
		local y = d.Size.Y
		return y.Scale == 0 and y.Offset > 0 and y.Offset <= 5 and d.Rotation ~= 0 and EggsMap.IsYellow(d.BackgroundColor3)
	end
	return false
end

function EggsMap.HideLine(d)
	if EggsMap.HiddenLines[d] then return end
	EggsMap.HiddenLines[d] = true
	pcall(function()
		if d:IsA("BasePart") then
			d.LocalTransparencyModifier = 1
			return
		end
		local prop = d:IsA("Beam") and "Enabled" or "Visible"
		d[prop] = false
		d:GetPropertyChangedSignal(prop):Connect(function()
			if EggsMap.LinesBlocked and d[prop] then d[prop] = false end
		end)
	end)
end

EggsMap.LineClasses = {
	Beam = true, LineHandleAdornment = true, CylinderHandleAdornment = true,
	BoxHandleAdornment = true, Part = true, Frame = true,
}

-- الفحص بالشكل مش باللون: أي خط طويل طرفه عند راسك = خط تتبع
EggsMap.LineCandidates = setmetatable({}, {__mode = "k"})
function EggsMap.TouchesMe(d)
	local char = LocalPlayer.Character
	local head = char and (char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart"))
	if not head then return false end
	local p, q
	if d:IsA("Beam") then
		if not (d.Attachment0 and d.Attachment1) then return false end
		p, q = d.Attachment0.WorldPosition, d.Attachment1.WorldPosition
	elseif d:IsA("LineHandleAdornment") or d:IsA("CylinderHandleAdornment") then
		local ad = d.Adornee
		if not (ad and ad:IsA("BasePart")) then return false end
		local cf = ad.CFrame * d.CFrame
		if d:IsA("LineHandleAdornment") then
			p, q = cf.Position, cf.Position + cf.LookVector * d.Length
		else
			p, q = cf.Position - cf.LookVector * (d.Height / 2), cf.Position + cf.LookVector * (d.Height / 2)
		end
	elseif d:IsA("BasePart") then
		if d.CanCollide or d:IsDescendantOf(char) then return false end
		local s, cf = d.Size, d.CFrame
		local axis, len, other
		if s.X >= s.Y and s.X >= s.Z then
			axis, len, other = cf.RightVector, s.X, math.max(s.Y, s.Z)
		elseif s.Y >= s.Z then
			axis, len, other = cf.UpVector, s.Y, math.max(s.X, s.Z)
		else
			axis, len, other = cf.LookVector, s.Z, math.max(s.X, s.Y)
		end
		if other > 0.6 then return false end
		p, q = d.Position - axis * (len / 2), d.Position + axis * (len / 2)
	else
		return false
	end
	if (p - q).Magnitude < 8 then return false end
	return (p - head.Position).Magnitude < 7 or (q - head.Position).Magnitude < 7
end

function EggsMap.ScanLines()
	for d in pairs(EggsMap.LineCandidates) do
		if not d.Parent then
			EggsMap.LineCandidates[d] = nil
		elseif not EggsMap.HiddenLines[d] then
			local ok, hit = pcall(EggsMap.TouchesMe, d)
			if ok and hit then EggsMap.HideLine(d) end
		end
	end
end

function EggsMap.CheckLine(d)
	if not EggsMap.LineClasses[d.ClassName] then return end
	if d.ClassName ~= "Frame" then
		EggsMap.LineCandidates[d] = true
		task.defer(function() -- بعد ما الخصائص تتحدد في نفس الفريم
			local ok0, near = pcall(EggsMap.TouchesMe, d)
			if ok0 and near and EggsMap.LinesBlocked then EggsMap.HideLine(d) end
		end)
	end
	local ok, isLine = pcall(EggsMap.IsEspLine, d)
	if ok and isLine then
		EggsMap.HideLine(d)
		return
	end
	-- الخصائص بتتحدد غالباً بعد إنشاء الخط بلحظة
	local times = (d.ClassName == "Part" or d.ClassName == "Frame") and {0.2} or {0.03, 0.15, 0.6, 2}
	task.spawn(function()
		for _, t in ipairs(times) do
			task.wait(t)
			if not EggsMap.LinesBlocked or not d.Parent then return end
			local ok2, again = pcall(EggsMap.IsEspLine, d)
			if ok2 and again then
				EggsMap.HideLine(d)
				return
			end
		end
	end)
end

function EggsMap.UnblockLines()
	EggsMap.LinesBlocked = false
	for _, c in ipairs(EggsMap.LineConns) do
		pcall(function() c:Disconnect() end)
	end
	EggsMap.LineConns = {}
end

function EggsMap.BlockLines()
	EggsMap.UnblockLines()
	EggsMap.LinesBlocked = true
	EggsMap.LineScanId = (EggsMap.LineScanId or 0) + 1
	local scanId = EggsMap.LineScanId
	task.spawn(function()
		while EggsMap.LinesBlocked and EggsMap.LineScanId == scanId do
			pcall(EggsMap.ScanLines)
			task.wait(0.25)
		end
	end)
	local roots = {Workspace, CoreGui}
	pcall(function()
		if typeof(gethui) == "function" then table.insert(roots, gethui()) end
	end)
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	if playerGui then table.insert(roots, playerGui) end
	for i, root in ipairs(roots) do
		table.insert(EggsMap.LineConns, root.DescendantAdded:Connect(function(d)
			if not EggsMap.LinesBlocked then return end
			EggsMap.CheckLine(d)
			-- i > 1 = CoreGui / gethui: لما تظهر واجهة جديدة نلوّن حوافها فوراً (بدون ما نستنى الحلقة)
			if i > 1 and root ~= playerGui and (d:IsA("ScreenGui") or d:IsA("UIStroke") or d:IsA("UIGradient")) and not EggsMap.SweepPending then
				EggsMap.SweepPending = true
				task.delay(0.6, function()
					EggsMap.SweepPending = false
					pcall(EggsMap.Sweep)
				end)
			end
		end))
	end
end

-- هل الواجهة دي تبع ماب سرقت البيض؟ (عشان ما تتحذف لما نقفل السكربت)
function EggsMap.IsEggGui(gui, mvsWasActive)
	if EggsMap.Ext.Kind[gui] == "egg" then return true end
	return EggsMap.Active and not EggsMap.Before[gui]
		and not (mvsWasActive and not EggsMap.MvsBefore[gui])
end

-- يحذف واجهات سكربت "فريق" فقط (ولا يلمس أي واجهة تانية تبع اللعبة)
function EggsMap.DestroyTeamGuis()
	for g in pairs(EggsMap.TeamGuis) do pcall(function() g:Destroy() end) end
	EggsMap.TeamGuis = setmetatable({}, {__mode = "k"})
	local playerGui = LocalPlayer:FindFirstChild("PlayerGui")
	for _, container in ipairs(EggsMapContainers()) do
		if container then
			pcall(function()
				for _, gui in ipairs(container:GetChildren()) do
					if gui:IsA("ScreenGui") and gui ~= ScreenGui and gui.Name ~= "Legendary_Core_UI"
						and not gui.Name:find("Roblox") and not EggsMap.IsEggGui(gui, true) then
						local isTeam = EggsMap.Ext.Kind[gui] == "mvs"
						if not isTeam and not EggsMap.MvsBefore[gui] then
							-- واجهة ظهرت بعد التفعيل: نحذفها بس لو فيها علامة الفريق (أو لو في CoreGui/gethui)
							isTeam = EggsMap.HasTeamSignature(gui)
						end
						if isTeam then gui:Destroy() end
					end
				end
			end)
		end
	end
end

-- ============================================================
-- 🛑 إيقاف سكربت "فريق" بالكامل (عند غلق زر فريق أو الضغط على X)
--    المشكلة القديمة: سكربت الفريق كان يفضل شغّال بعد الإغلاق
--    (الخطوط الصفراء والأسماء). هنا نتتبّع كل شي يسويه ونوقفه ونمسحه.
-- ============================================================
EggsMap.TeamRT = nil
EggsMap.TeamClasses = {
	Beam = true, Highlight = true, BillboardGui = true, SelectionBox = true,
	BoxHandleAdornment = true, SphereHandleAdornment = true, LineHandleAdornment = true,
	CylinderHandleAdornment = true, ConeHandleAdornment = true,
}
-- عناصر سكربت ادم نفسه (ما نمسحها لما نقفل الفريق بس)
EggsMap.OwnNames = { Player_ESP = true, MM2_Role_Highlight = true, Adam_GunESP = true, Adam_GunTag = true }
EggsMap.PartProps = {"Size", "Transparency", "CanCollide", "Material", "Color"}

function EggsMap.SrcOf(f)
	local ok, s = pcall(function() return debug.info(f, "s") end)
	if ok and type(s) == "string" and s ~= "" then return s end
	local ok2, info = pcall(function() return debug.getinfo(f, "S") end)
	if ok2 and type(info) == "table" then
		local s2 = info.source or info.short_src
		if type(s2) == "string" and s2 ~= "" then return s2 end
	end
	return nil
end

-- هل العنصر ده من عناصر الكشف (خط / اسم / إطار) اللي سكربت الفريق يرسمها؟
function EggsMap.IsTeamEsp(d)
	local cls = d.ClassName
	if cls == "Beam" then
		if EggsMap.IsEspLine(d) then return true end
		local ok, res = pcall(function()
			local a0, a1 = d.Attachment0, d.Attachment1
			return (a0 ~= nil and EggsMap.CharOf(a0) ~= nil) or (a1 ~= nil and EggsMap.CharOf(a1) ~= nil)
		end)
		return ok and res == true
	elseif cls == "LineHandleAdornment" then
		return EggsMap.IsEspLine(d)
	end
	local top = EggsMap.InTopContainer(d)
	if cls == "BillboardGui" and not top and not d.AlwaysOnTop then return false end
	if top then return true end
	if EggsMap.CharOf(d) then return true end
	local ok, ad = pcall(function() return d.Adornee end)
	if ok and typeof(ad) == "Instance" and (Players:GetPlayerFromCharacter(ad) or EggsMap.CharOf(ad)) then
		return true
	end
	return false
end

local function snapPart(rt, part)
	if not part or rt.parts[part] or not part:IsA("BasePart") then return end
	local rec = {}
	for _, p in ipairs(EggsMap.PartProps) do rec[p] = part[p] end
	rt.parts[part] = rec
end

-- يبدأ جلسة جديدة لسكربت الفريق: يسجّل أحجام المربعات الأصلية ويراقب أي عنصر يُنشأ
function EggsMap.TeamBegin()
	if EggsMap.TeamRT then EggsMap.TeamKill(EggsMap.TeamRT) end
	local rt = {
		dead = false, killed = false,
		threads = setmetatable({}, {__mode = "k"}),
		drawings = setmetatable({}, {__mode = "k"}),
		insts = setmetatable({}, {__mode = "k"}),
		parts = setmetatable({}, {__mode = "k"}),
		conns = {},
	}
	EggsMap.TeamRT = rt

	local roots = {Workspace, CoreGui, LocalPlayer:FindFirstChild("PlayerGui")}
	pcall(function()
		if typeof(gethui) == "function" then table.insert(roots, gethui()) end
	end)
	for _, root in ipairs(roots) do
		pcall(function()
			table.insert(rt.conns, root.DescendantAdded:Connect(function(d)
				if EggsMap.TeamClasses[d.ClassName] and not EggsMap.OwnNames[d.Name] then
					rt.insts[d] = true
				end
			end))
		end)
	end

	local function hookPlayer(p)
		pcall(function()
			local c = p.Character
			if c then
				snapPart(rt, c:FindFirstChild("HumanoidRootPart"))
				snapPart(rt, c:FindFirstChild("Head"))
			end
			table.insert(rt.conns, p.CharacterAdded:Connect(function(ch)
				task.spawn(function()
					local hrp = ch:WaitForChild("HumanoidRootPart", 5)
					local head = ch:WaitForChild("Head", 5)
					if rt.dead then return end
					pcall(snapPart, rt, hrp)
					pcall(snapPart, rt, head)
				end)
			end))
		end)
	end
	for _, p in ipairs(Players:GetPlayers()) do hookPlayer(p) end
	pcall(function() table.insert(rt.conns, Players.PlayerAdded:Connect(hookPlayer)) end)
	return rt
end

-- بيئة معزولة لسكربت الفريق: بتتابع الخيوط و Drawing وبتوقف أي حلقة انتظار بعد الإيقاف
function EggsMap.TeamEnv(rt)
	if typeof(setfenv) ~= "function" or typeof(getfenv) ~= "function" then return nil end
	local okBase, base = pcall(function() return getfenv() end)
	if not okBase or type(base) ~= "table" then return nil end

	local realTask = task
	local fakeTask = setmetatable({}, {__index = realTask})
	local function reg(th)
		if th ~= nil then rt.threads[th] = true end
		return th
	end
	fakeTask.spawn = function(f, ...)
		if rt.dead then return nil end
		return reg(realTask.spawn(f, ...))
	end
	fakeTask.defer = function(f, ...)
		if rt.dead then return nil end
		return reg(realTask.defer(f, ...))
	end
	fakeTask.delay = function(t, f, ...)
		if rt.dead then return nil end
		return reg(realTask.delay(t, f, ...))
	end
	fakeTask.wait = function(...)
		if rt.dead then return coroutine.yield() end -- بعد الإيقاف: أي حلقة تنتظر تتجمّد للأبد
		return realTask.wait(...)
	end

	local env = {
		task = fakeTask,
		wait = fakeTask.wait,
		spawn = function(f, ...) return fakeTask.defer(f, ...) end,
		delay = function(t, f, ...) return fakeTask.delay(t, f, ...) end,
	}

	local okD, realDrawing = pcall(function() return base.Drawing end)
	if okD and type(realDrawing) == "table" and type(realDrawing.new) == "function" then
		env.Drawing = setmetatable({
			new = function(...)
				if (...) == "Line" then
					return { Remove = function() end, Destroy = function() end }
				end
				local o = realDrawing.new(...)
				if o ~= nil then
					if rt.dead then
						pcall(function() o:Remove() end)
					else
						rt.drawings[o] = true
					end
				end
				return o
			end,
		}, {__index = realDrawing})
	end

	return setmetatable(env, {
		__index = base,
		__newindex = function(_, k, v) base[k] = v end,
	})
end

-- يشغّل سكربت الفريق (ويجرّب بدون عزل لو فشل الوضع المعزول)
function EggsMap.TeamExecute(rt)
	local function load()
		local fn, err
		local okc = pcall(function() fn, err = loadstring(EggsMap.TeamSource, "=AdamTeamChunk") end)
		if not (okc and fn) then fn, err = loadstring(EggsMap.TeamSource) end
		if not fn then error(err) end
		return fn
	end

	local fn = load()
	rt.src = EggsMap.SrcOf(fn)
	local sandboxed = false
	local env = EggsMap.TeamEnv(rt)
	if env then sandboxed = pcall(setfenv, fn, env) end

	local ok, result = pcall(fn)
	if ok or not sandboxed or rt.killed then return ok, result, rt end

	-- فشل في الوضع المعزول: ننظّف ونشغّله عادي عشان الميزة ما تتأثر
	EggsMap.TeamKill(rt)
	local rt2 = EggsMap.TeamBegin()
	rt2.thread = coroutine.running()
	local fn2 = load()
	rt2.src = EggsMap.SrcOf(fn2)
	local ok2, result2 = pcall(fn2)
	return ok2, result2, rt2
end

-- يفصل اتصالات (RenderStepped وغيرها) اللي أنشأها سكربت الفريق بالذات (لو الـ executor يدعم getconnections)
function EggsMap.KillTeamConnections(rt)
	if typeof(getconnections) ~= "function" then return end
	local src = rt.src
	if type(src) ~= "string" or #src < 8 then return end
	if src == EggsMap.SrcOf(EggsMap.TeamKill) or src == EggsMap.SrcOf(EggsMap.Sweep) then return end -- نفس مصدر سكربت ادم: نتجاهل

	local sigs = {}
	local function add(getter)
		local ok, s = pcall(getter)
		if ok and s then table.insert(sigs, s) end
	end
	local RS = game:GetService("RunService")
	add(function() return RS.RenderStepped end)
	add(function() return RS.Heartbeat end)
	add(function() return RS.Stepped end)
	add(function() return RS.PreRender end)
	add(function() return RS.PreSimulation end)
	add(function() return RS.PostSimulation end)
	add(function() return UserInputService.InputBegan end)
	add(function() return UserInputService.InputEnded end)
	add(function() return UserInputService.InputChanged end)
	add(function() return Players.PlayerAdded end)
	add(function() return Players.PlayerRemoving end)
	add(function() return Workspace.DescendantAdded end)
	add(function() return Workspace.ChildAdded end)
	add(function() return LocalPlayer.CharacterAdded end)
	for _, p in ipairs(Players:GetPlayers()) do
		add(function() return p.CharacterAdded end)
		add(function() return p.CharacterRemoving end)
	end

	for _, sig in ipairs(sigs) do
		local ok, conns = pcall(getconnections, sig)
		if ok and type(conns) == "table" then
			for _, c in ipairs(conns) do
				pcall(function()
					local f = c.Function
					if f and EggsMap.SrcOf(f) == src then
						local ok2 = pcall(function() c:Disconnect() end)
						if not ok2 then pcall(function() c:Disable() end) end
					end
				end)
			end
		end
	end
end

function EggsMap.TeamSweep(rt)
	local list = {}
	for d in pairs(EggsMap.HiddenLines) do table.insert(list, {d, true}) end
	for d in pairs(rt.insts) do table.insert(list, {d, false}) end
	for _, item in ipairs(list) do
		local d, hidden = item[1], item[2]
		pcall(function()
			if d.Parent ~= nil and (hidden or EggsMap.IsTeamEsp(d)) then d:Destroy() end
		end)
	end
	EggsMap.HiddenLines = setmetatable({}, {__mode = "k"})
end

-- يرجّع أحجام المربعات (الهيتبوكس) اللي سكربت الفريق كبّرها
function EggsMap.TeamRestoreParts(rt)
	for part, rec in pairs(rt.parts) do
		if part.Parent then
			pcall(function()
				local size = rec.Size
				if part.Name == "HumanoidRootPart" and size.X > 2.6 then size = Vector3.new(2, 2, 1) end
				for _, p in ipairs(EggsMap.PartProps) do
					local want = (p == "Size") and size or rec[p]
					if part[p] ~= want then part[p] = want end
				end
			end)
		end
	end
end

-- الإيقاف الكامل: خيوط + اتصالات + Drawing + عناصر الكشف + المربعات
function EggsMap.TeamKill(rt)
	rt = rt or EggsMap.TeamRT
	if not rt or rt.killed then return end
	rt.killed = true
	rt.dead = true
	if EggsMap.TeamRT == rt then EggsMap.TeamRT = nil end

	local me = coroutine.running()
	if rt.thread and rt.thread ~= me then pcall(task.cancel, rt.thread) end
	for th in pairs(rt.threads) do
		if th ~= me then pcall(task.cancel, th) end
	end

	pcall(EggsMap.KillTeamConnections, rt)

	for o in pairs(rt.drawings) do
		local ok = pcall(function() o:Remove() end)
		if not ok then pcall(function() o:Destroy() end) end
	end
	rt.drawings = setmetatable({}, {__mode = "k"})

	pcall(EggsMap.DestroyTeamGuis)
	pcall(EggsMap.TeamSweep, rt)
	pcall(EggsMap.TeamRestoreParts, rt)

	-- حارس بعد الإيقاف: لو في شي متبقي ويطلع من جديد نمسحه (لمدة ~4 ثواني)
	task.spawn(function()
		for _, w in ipairs({0.15, 0.35, 0.5, 1, 2}) do
			task.wait(w)
			pcall(EggsMap.KillTeamConnections, rt)
			pcall(EggsMap.TeamSweep, rt)
			pcall(EggsMap.TeamRestoreParts, rt)
		end
		for _, c in ipairs(rt.conns) do pcall(function() c:Disconnect() end) end
		rt.conns = {}
		if EggsMap.TeamRT == nil then EggsMap.UnblockLines() end
	end)
end

-- غلق زر فريق / زر X
function EggsMap.TeamStop()
	local rt = EggsMap.TeamRT
	if rt then
		EggsMap.TeamKill(rt)
	else
		EggsMap.UnblockLines()
	end
	EggsMap.StopEnforce()
	for g in pairs(EggsMap.TeamGuis) do pcall(function() g:Destroy() end) end
	EggsMap.TeamGuis = setmetatable({}, {__mode = "k"})
	if MvsLoadedInstance then
		pcall(function()
			if typeof(MvsLoadedInstance) == "Instance" then
				MvsLoadedInstance:Destroy()
			elseif type(MvsLoadedInstance) == "table" and MvsLoadedInstance.Destroy then
				MvsLoadedInstance:Destroy()
			end
		end)
		MvsLoadedInstance = nil
	end
end

local function CleanScript()
	pcall(EggsMap.Stop) -- يقفل ماب سرقت البيض كمان (الواجهة + السكربت)
	pcall(EggsMap.TeamStop) -- يوقف سكربت الفريق نهائياً ويمسح خطوطه وأسماءه ويرجّع المربعات
	-- المقدمة (لو اتقفل السكربت أثناء تشغيلها)
	pcall(function() EggsMap.StopIntroMusic(0.1) end)
	for _, container in ipairs(EggsMapContainers()) do
		pcall(function()
			local ig = container and container:FindFirstChild("Legendary_Intro")
			if ig then ig:Destroy() end
		end)
	end
	pcall(function()
		local bl = Lighting:FindFirstChild("AdamIntroBlur")
		if bl then bl:Destroy() end
	end)
	SpeedEnabled = false
	NoclipEnabled = false
	FlyEnabled = false
	PlatformEnabled = false
	InstantInteractEnabled = false
	ESPEnabled = false
	MM2ESPEnabled = false
	MultiJumpEnabled = false
	AutoHopEnabled = false
	MvsActiveState = false

	if EggsMap.RestoreNoclip then pcall(EggsMap.RestoreNoclip) end

	for _, hl in pairs(HighlightsTable) do
		if hl and hl.Parent then hl:Destroy() end
	end
	HighlightsTable = {}

	if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
	if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
	if FollowPlatformPart then FollowPlatformPart:Destroy() FollowPlatformPart = nil end

	for _, highlight in pairs(MM2HighlightsTable) do if highlight then highlight:Destroy() end end
	MM2HighlightsTable = {}

	if MvsLoadedInstance then
		pcall(function()
			if typeof(MvsLoadedInstance) == "Instance" then
				MvsLoadedInstance:Destroy()
			elseif type(MvsLoadedInstance) == "table" and MvsLoadedInstance.Destroy then
				MvsLoadedInstance:Destroy()
			end
		end)
		MvsLoadedInstance = nil
	end

	local char = LocalPlayer.Character
	if char then
		local humanoid = char:FindFirstChildOfClass("Humanoid")
		if humanoid then 
			humanoid.WalkSpeed = 16 
			humanoid.JumpPower = 50
			humanoid.PlatformStand = false 
			humanoid.AutoRotate = true
		end
		for _, part in ipairs(char:GetDescendants()) do
			if part:IsA("BasePart") then part.Anchored = false end
		end
	end

	for _, conn in pairs(Connections) do if conn then pcall(function() conn:Disconnect() end) end end
	Connections = {}
	ScreenGui:Destroy()
end

CloseUIBtn.MouseButton1Click:Connect(CleanScript)

task.spawn(function()
	while task.wait(3) do
		if ScriptEnabled == false then
			showMaintenanceNotice()
			CleanScript()
			break
		end
	end
end)

local UIUpdaters = {}
local updateSpeedUI, updateFlyUI, updateMvsUI

EggsMap.ApplyLang = function()
	local L = Translations[CurrentLang]
	
	LangBtnRef.Text = L.LangBtn
	TitleLabel.Text = L.Title
	TeleportInputRef.PlaceholderText = L.TeleportPlaceholder
	TeleportBtnRef.Text = L.TeleportBtn
	ServerHopPanelBtnRef.Text = L.ServerHopBtn
	UpdatesPanelBtnRef.Text = L.UpdatesBtn
	ThemePanelBtnRef.Text = L.ThemeBtn
	SavePosBtnRef.Text = L.SavePosBtn
	LoadPosBtnRef.Text = L.LoadPosBtn
	
	ServerHopInfoLabel.Text = L.ServerHopInfo
	ServerHopInput.PlaceholderText = L.HopThresholdPlaceholder
	HopOnceBtn.Text = L.HopOnceText
	AutoHopBtn.Text = AutoHopEnabled and L.AutoHopON or L.AutoHopOFF
	
	ThemeTitleText.Text = L.ThemeTitle
	ThemeGreenBtn.Text = L.ThemeGreen
	ThemeRedBtn.Text = L.ThemeRed
	ThemeBlueBtn.Text = L.ThemeBlue
	ThemePurpleBtn.Text = L.ThemePurple
	
	UpdatesTitle.Text = L.UpdatesTitleText
	FooterLabelRef.Text = L.Footer
	
	for _, updater in ipairs(UIUpdaters) do
		pcall(updater)
	end
end

LangBtnRef.MouseButton1Click:Connect(function()
	CurrentLang = (CurrentLang == "AR") and "EN" or "AR"
	EggsMap.ApplyLang()
end)

-- سجل الأزرار اللي ليها حالة تشغيل/إيقاف (عشان "حفظ الإعدادات" يحفظ المفعّل منها ويشغّلها تلقائياً)
EggsMap.Toggles = EggsMap.Toggles or {}

local function createSimpleToggle(posY, textKeyAR, textKeyEN, onClick)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(0.9, 0, 0, 32)
	button.Position = UDim2.new(0.05, 0, 0, posY)
	button.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
	button.BackgroundTransparency = EggsMap.BtnAlpha
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextSize = 10
	button.Font = Enum.Font.GothamSemibold
	button.Parent = MainFrame

	local btnCorner = Instance.new("UICorner")
	btnCorner.CornerRadius = UDim.new(0, 6)
	btnCorner.Parent = button

	local state = false
	local function updateText()
		local lang = Translations[CurrentLang]
		local titleText = (CurrentLang == "AR") and textKeyAR or textKeyEN
		local status = state and lang.ON or lang.OFF
		button.Text = titleText .. ": " .. status
		button.BackgroundColor3 = state and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
		button.BackgroundTransparency = EggsMap.BtnAlpha
	end

	button.MouseButton1Click:Connect(function()
		state = not state
		updateText()
		onClick(state)
	end)

	table.insert(UIUpdaters, updateText)
	updateText()

	EggsMap.Toggles[textKeyEN] = {
		get = function() return state end,
		set = function(v)
			if v ~= state then
				state = v
				updateText()
				onClick(state)
			end
		end,
	}
	return button
end

-- 1. Walk Speed Section (Y: 64)
local SpeedInput = Instance.new("TextBox")
SpeedInput.Size = UDim2.new(0.28, 0, 0, 32)
SpeedInput.Position = UDim2.new(0.05, 0, 0, 64)
SpeedInput.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
SpeedInput.BackgroundTransparency = 0.4
SpeedInput.Text = "50"
SpeedInput.PlaceholderText = "1-500"
SpeedInput.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedInput.TextSize = 11
SpeedInput.Font = Enum.Font.GothamBold
SpeedInput.Parent = MainFrame

local SpeedInputCorner = Instance.new("UICorner")
SpeedInputCorner.CornerRadius = UDim.new(0, 6)
SpeedInputCorner.Parent = SpeedInput

SpeedBtnRef = Instance.new("TextButton")
SpeedBtnRef.Size = UDim2.new(0.61, 0, 0, 32)
SpeedBtnRef.Position = UDim2.new(0.34, 0, 0, 64)
SpeedBtnRef.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
SpeedBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
SpeedBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
SpeedBtnRef.TextSize = 10
SpeedBtnRef.Font = Enum.Font.GothamSemibold
SpeedBtnRef.Parent = MainFrame

local SpeedBtnCorner = Instance.new("UICorner")
SpeedBtnCorner.CornerRadius = UDim.new(0, 6)
SpeedBtnCorner.Parent = SpeedBtnRef

updateSpeedUI = function()
	local lang = Translations[CurrentLang]
	local titleName = (CurrentLang == "AR") and Translations.AR.SpeedText or Translations.EN.SpeedText
	local status = SpeedEnabled and lang.ON or lang.OFF
	SpeedBtnRef.Text = titleName .. " (" .. WalkSpeedVal .. "): " .. status
	SpeedBtnRef.BackgroundColor3 = SpeedEnabled and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
	SpeedBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
end
table.insert(UIUpdaters, updateSpeedUI)

SpeedInput.FocusLost:Connect(function()
	local num = tonumber(SpeedInput.Text)
	if num then WalkSpeedVal = math.clamp(math.floor(num), 1, 500) SpeedInput.Text = tostring(WalkSpeedVal)
	else SpeedInput.Text = tostring(WalkSpeedVal) end
	updateSpeedUI()
end)

SpeedBtnRef.MouseButton1Click:Connect(function()
	SpeedEnabled = not SpeedEnabled
	updateSpeedUI()
end)

table.insert(Connections, RunService.RenderStepped:Connect(function(delta)
	if SpeedEnabled and not FlyEnabled then
		local char = LocalPlayer.Character
		if char then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if humanoid and hrp and humanoid.MoveDirection.Magnitude > 0 then
				local moveMultiplier = (WalkSpeedVal / 16) - 1
				if moveMultiplier > 0 then
					hrp.CFrame = hrp.CFrame + (humanoid.MoveDirection * (moveMultiplier * 16 * delta))
				end
			end
		end
	end
end))

updateSpeedUI()

EggsMap.Toggles["__speed"] = {
	get = function() return SpeedEnabled end,
	set = function(v)
		if v ~= SpeedEnabled then
			SpeedEnabled = v
			updateSpeedUI()
		end
	end,
}

-- 2. Fly Section (Y: 104)
local FlyInput = Instance.new("TextBox")
FlyInput.Size = UDim2.new(0.28, 0, 0, 32)
FlyInput.Position = UDim2.new(0.05, 0, 0, 104)
FlyInput.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
FlyInput.BackgroundTransparency = 0.4
FlyInput.Text = "50"
FlyInput.PlaceholderText = "1-100"
FlyInput.TextColor3 = Color3.fromRGB(255, 255, 255)
FlyInput.TextSize = 11
FlyInput.Font = Enum.Font.GothamBold
FlyInput.Parent = MainFrame

local FlyInputCorner = Instance.new("UICorner")
FlyInputCorner.CornerRadius = UDim.new(0, 6)
FlyInputCorner.Parent = FlyInput

FlyBtnRef = Instance.new("TextButton")
FlyBtnRef.Size = UDim2.new(0.61, 0, 0, 32)
FlyBtnRef.Position = UDim2.new(0.34, 0, 0, 104)
FlyBtnRef.BackgroundColor3 = Color3.fromRGB(200, 160, 0)
FlyBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
FlyBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
FlyBtnRef.TextSize = 10
FlyBtnRef.Font = Enum.Font.GothamSemibold
FlyBtnRef.Parent = MainFrame

local FlyBtnCorner = Instance.new("UICorner")
FlyBtnCorner.CornerRadius = UDim.new(0, 6)
FlyBtnCorner.Parent = FlyBtnRef

updateFlyUI = function()
	local lang = Translations[CurrentLang]
	local titleName = (CurrentLang == "AR") and Translations.AR.FlyText or Translations.EN.FlyText
	local status = FlyEnabled and lang.ON or lang.OFF
	FlyBtnRef.Text = titleName .. " (" .. FlySpeedVal .. "): " .. status
	FlyBtnRef.BackgroundColor3 = FlyEnabled and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(200, 160, 0)
	FlyBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
end
table.insert(UIUpdaters, updateFlyUI)

FlyInput.FocusLost:Connect(function()
	local num = tonumber(FlyInput.Text)
	if num then 
		FlySpeedVal = math.clamp(math.floor(num), 1, 100) 
		FlyInput.Text = tostring(FlySpeedVal) 
	else
		FlyInput.Text = tostring(FlySpeedVal)
	end
	updateFlyUI()
end)

function EggsMap.ToggleFly()
	FlyEnabled = not FlyEnabled
	updateFlyUI()
	local char = LocalPlayer.Character
	if not char then return end
	local hrp = char:FindFirstChild("HumanoidRootPart")
	local humanoid = char:FindFirstChildOfClass("Humanoid")
	if not hrp or not humanoid then return end

	if FlyEnabled then
		humanoid.PlatformStand = true
		BodyVelocity = Instance.new("BodyVelocity")
		BodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 400000
		BodyVelocity.Velocity = Vector3.zero
		BodyVelocity.Parent = hrp
		BodyGyro = Instance.new("BodyGyro")
		BodyGyro.MaxTorque = Vector3.new(1, 1, 1) * 400000
		BodyGyro.P = 9000
		BodyGyro.CFrame = hrp.CFrame
		BodyGyro.Parent = hrp
	else
		humanoid.PlatformStand = false
		if BodyVelocity then BodyVelocity:Destroy() BodyVelocity = nil end
		if BodyGyro then BodyGyro:Destroy() BodyGyro = nil end
	end
end

FlyBtnRef.MouseButton1Click:Connect(EggsMap.ToggleFly)

EggsMap.Toggles["__fly"] = {
	get = function() return FlyEnabled end,
	set = function(v)
		if v ~= FlyEnabled then EggsMap.ToggleFly() end
	end,
}

table.insert(Connections, RunService.RenderStepped:Connect(function()
	if FlyEnabled then
		local char = LocalPlayer.Character
		if char then
			local hrp = char:FindFirstChild("HumanoidRootPart")
			local camera = Workspace.CurrentCamera
			if hrp and camera then
				if not BodyVelocity or BodyVelocity.Parent ~= hrp or not BodyGyro or BodyGyro.Parent ~= hrp then
					if BodyVelocity then pcall(function() BodyVelocity:Destroy() end) end
					if BodyGyro then pcall(function() BodyGyro:Destroy() end) end
					local hum = char:FindFirstChildOfClass("Humanoid")
					if hum then hum.PlatformStand = true end
					BodyVelocity = Instance.new("BodyVelocity")
					BodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 400000
					BodyVelocity.Velocity = Vector3.zero
					BodyVelocity.Parent = hrp
					BodyGyro = Instance.new("BodyGyro")
					BodyGyro.MaxTorque = Vector3.new(1, 1, 1) * 400000
					BodyGyro.P = 9000
					BodyGyro.CFrame = hrp.CFrame
					BodyGyro.Parent = hrp
				end
				local moveDir = Vector3.zero
				if UserInputService:IsKeyDown(Enum.KeyCode.W) then moveDir = moveDir + camera.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.S) then moveDir = moveDir - camera.CFrame.LookVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.A) then moveDir = moveDir - camera.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.D) then moveDir = moveDir + camera.CFrame.RightVector end
				if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 1, 0) end
				if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then moveDir = moveDir - Vector3.new(0, 1, 0) end
				
				if moveDir.Magnitude < 0.01 then
					local rx, fz = EggsMap.FlyAxis(char:FindFirstChildOfClass("Humanoid"))
					if rx then
						moveDir = camera.CFrame.RightVector * rx + camera.CFrame.LookVector * fz
					end
				end
				if moveDir.Magnitude > 1 then moveDir = moveDir.Unit end
				BodyVelocity.Velocity = moveDir * (FlySpeedVal * 0.9)
				BodyGyro.CFrame = camera.CFrame
			end
		end
	end
end))

updateFlyUI()

-- 📱 قراءة اتجاه الجويستيك/الدراع للطيران (عشان الطيران يشتغل على الموبايل مو بس الكيبورد)
EggsMap.FlyAxis = function(hum)
	if EggsMap.FlyCtl == nil then
		EggsMap.FlyCtl = false
		pcall(function()
			local ps = LocalPlayer:FindFirstChild("PlayerScripts")
			local pm = ps and ps:FindFirstChild("PlayerModule")
			if pm then EggsMap.FlyCtl = require(pm):GetControls() or false end
		end)
	end
	if EggsMap.FlyCtl then
		local ok, v = pcall(function() return EggsMap.FlyCtl:GetMoveVector() end)
		if ok and typeof(v) == "Vector3" and v.Magnitude > 0.01 then
			return v.X, -v.Z
		end
	end
	if hum and hum.MoveDirection.Magnitude > 0.01 and Workspace.CurrentCamera then
		local rel = Workspace.CurrentCamera.CFrame:VectorToObjectSpace(hum.MoveDirection)
		return rel.X, -rel.Z
	end
	return nil
end

-- 3. Noclip Button (Y: 144)
local NoclipTouched = setmetatable({}, {__mode = "k"})

createSimpleToggle(144, Translations.AR.NoclipText, Translations.EN.NoclipText, function(enabled)
	NoclipEnabled = enabled
	if not enabled then
		-- رجّع التصادم للأجزاء اللي عطّلناها (عشان ما تقع من الأرض بعد الإغلاق)
		for part in pairs(NoclipTouched) do
			if part and part.Parent then
				pcall(function() part.CanCollide = true end)
			end
		end
		NoclipTouched = setmetatable({}, {__mode = "k"})
	end
end)

-- يعطّل تصادم كل أجزاء الشخصية (يتكرر قبل الفيزياء وبعدها عشان اللعبة ما ترجّعو)
local function noclipStep()
	if not NoclipEnabled then return end
	local char = LocalPlayer.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.CanCollide then
			NoclipTouched[part] = true
			part.CanCollide = false
		end
	end
end
EggsMap.RestoreNoclip = function()
	for part in pairs(NoclipTouched) do
		if part and part.Parent then
			pcall(function() part.CanCollide = true end)
		end
	end
	NoclipTouched = setmetatable({}, {__mode = "k"})
end
table.insert(Connections, RunService.Stepped:Connect(noclipStep))
table.insert(Connections, RunService.Heartbeat:Connect(noclipStep))

-- 4. Stand Platform Button (Y: 184)
PlatformBtnRef = Instance.new("TextButton")
PlatformBtnRef.Size = UDim2.new(0.72, 0, 0, 32)
PlatformBtnRef.Position = UDim2.new(0.05, 0, 0, 184)
PlatformBtnRef.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
PlatformBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
PlatformBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
PlatformBtnRef.TextSize = 10
PlatformBtnRef.Font = Enum.Font.GothamSemibold
PlatformBtnRef.Parent = MainFrame

local platformCorner = Instance.new("UICorner")
platformCorner.CornerRadius = UDim.new(0, 6)
platformCorner.Parent = PlatformBtnRef

local PlatformKeyBtn = Instance.new("TextButton")
PlatformKeyBtn.Size = UDim2.new(0.16, 0, 0, 32)
PlatformKeyBtn.Position = UDim2.new(0.79, 0, 0, 184)
PlatformKeyBtn.BackgroundColor3 = Color3.fromRGB(40, 50, 70)
PlatformKeyBtn.BackgroundTransparency = 0.3
PlatformKeyBtn.Text = "[ F ]"
PlatformKeyBtn.TextColor3 = Color3.fromRGB(0, 255, 170)
PlatformKeyBtn.TextSize = 10
PlatformKeyBtn.TextScaled = true
PlatformKeyBtn.Font = Enum.Font.GothamBold
PlatformKeyBtn.Parent = MainFrame

local platformKeyLimit = Instance.new("UITextSizeConstraint")
platformKeyLimit.MaxTextSize = 10
platformKeyLimit.MinTextSize = 6
platformKeyLimit.Parent = PlatformKeyBtn

-- ===== مفتاح المنصة قابل للتغيير: دوس على [ F ] وبعدين دوس أي زرار (Esc للإلغاء) =====
EggsMap.PlatformKeyName = "F"
local PlatformKeyListening = false

function EggsMap.SetPlatformKey(name)
	local ok, kc = pcall(function() return Enum.KeyCode[name] end)
	if not ok or not kc or kc == Enum.KeyCode.Unknown then return false end
	EggsMap.PlatformKeyName = name
	PlatformKeyBtn.Text = "[ " .. name .. " ]"
	return true
end

local platformKeyCorner = Instance.new("UICorner")
platformKeyCorner.CornerRadius = UDim.new(0, 6)
platformKeyCorner.Parent = PlatformKeyBtn

local function updatePlatformState(newState)
	PlatformEnabled = newState
	local lang = Translations[CurrentLang]
	local platformText = (CurrentLang == "AR") and Translations.AR.PlatformText or Translations.EN.PlatformText
	local status = PlatformEnabled and lang.ON or lang.OFF
	PlatformBtnRef.Text = platformText .. ": " .. status
	PlatformBtnRef.BackgroundColor3 = PlatformEnabled and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
	PlatformBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
	
	if PlatformEnabled then
		if not FollowPlatformPart then
			FollowPlatformPart = Instance.new("Part")
			FollowPlatformPart.Name = "StandPlatform"
			FollowPlatformPart.Size = Vector3.new(6, 0.8, 6)
			FollowPlatformPart.Transparency = 0.4
			FollowPlatformPart.Color = Color3.fromRGB(0, 220, 110)
			FollowPlatformPart.Material = Enum.Material.Neon
			FollowPlatformPart.Anchored = true
			FollowPlatformPart.CanCollide = true
			FollowPlatformPart.Parent = Workspace
		end
	else
		if FollowPlatformPart then FollowPlatformPart:Destroy() FollowPlatformPart = nil end
	end
end

table.insert(UIUpdaters, function()
	updatePlatformState(PlatformEnabled)
end)

PlatformBtnRef.MouseButton1Click:Connect(function()
	updatePlatformState(not PlatformEnabled)
end)

PlatformKeyBtn.MouseButton1Click:Connect(function()
	PlatformKeyListening = true
	EggsMap.KeyListenUntil = tick() + 8
	PlatformKeyBtn.Text = "[ ... ]"
end)

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	-- وضع الاختيار: أول زرار كيبورد بتدوسه بيبقى مفتاح المنصة
	if PlatformKeyListening then
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
			PlatformKeyListening = false
			EggsMap.KeyListenUntil = tick() + 0.15
			if input.KeyCode == Enum.KeyCode.Escape then
				EggsMap.SetPlatformKey(EggsMap.PlatformKeyName) -- إلغاء: نرجّع المفتاح القديم
			else
				EggsMap.SetPlatformKey(input.KeyCode.Name)
			end
		end
		return
	end
	if gameProcessed or tick() < (EggsMap.KeyListenUntil or 0) then return end
	if input.KeyCode.Name == EggsMap.PlatformKeyName then
		updatePlatformState(not PlatformEnabled)
	end
end))

updatePlatformState(false)

EggsMap.Toggles["__platform"] = {
	get = function() return PlatformEnabled end,
	set = function(v)
		if v ~= PlatformEnabled then updatePlatformState(v) end
	end,
}

table.insert(Connections, RunService.RenderStepped:Connect(function()
	if PlatformEnabled and FollowPlatformPart then
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			FollowPlatformPart.CFrame = CFrame.new(char.HumanoidRootPart.Position.X, char.HumanoidRootPart.Position.Y - 3.4, char.HumanoidRootPart.Position.Z)
		end
	end
end))

-- 5. Instant Interactions Button (Y: 224)
createSimpleToggle(224, Translations.AR.InstantInteractText, Translations.EN.InstantInteractText, function(enabled) InstantInteractEnabled = enabled end)
table.insert(Connections, ProximityPromptService.PromptShown:Connect(function(prompt)
	if InstantInteractEnabled then prompt.HoldDuration = 0 end
end))

-- 6. Player ESP Button (Y: 264)
createSimpleToggle(264, Translations.AR.ESPText, Translations.EN.ESPText, function(enabled)
	ESPEnabled = enabled
	if not ESPEnabled then
		for _, hl in pairs(HighlightsTable) do
			if hl and hl.Parent then hl:Destroy() end
		end
		HighlightsTable = {}
	end
end)

table.insert(Connections, RunService.RenderStepped:Connect(function()
	if not ESPEnabled then return end
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			if char and humanoid and humanoid.Health > 0 then
				local hl = HighlightsTable[player]
				if not hl or not hl.Parent or hl.Adornee ~= char then
					if hl then pcall(function() hl:Destroy() end) end
					hl = Instance.new("Highlight")
					hl.Name = "Player_ESP"
					hl.Adornee = char
					hl.FillColor = Color3.fromRGB(255, 45, 45)
					hl.FillTransparency = 0.5
					hl.OutlineColor = Color3.fromRGB(255, 255, 255)
					hl.OutlineTransparency = 0
					hl.Parent = char
					HighlightsTable[player] = hl
				end
			else
				if HighlightsTable[player] then
					pcall(function() HighlightsTable[player]:Destroy() end)
					HighlightsTable[player] = nil
				end
			end
		end
	end
end))

-- 7. MM2 Role Reveal Button (Y: 304)
createSimpleToggle(304, Translations.AR.MM2ESPText, Translations.EN.MM2ESPText, function(enabled)
	MM2ESPEnabled = enabled
	if not MM2ESPEnabled then
		for _, hl in pairs(MM2HighlightsTable) do if hl then hl:Destroy() end end
		MM2HighlightsTable = {}
	end
end)

table.insert(Connections, RunService.RenderStepped:Connect(function()
	if not MM2ESPEnabled then return end
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			local char = player.Character
			local humanoid = char and char:FindFirstChildOfClass("Humanoid")
			if char and humanoid and humanoid.Health > 0 then
				local backpack = player:FindFirstChild("Backpack")
				local hasKnife = false
				local hasGun = false
				local function checkItem(item)
					if item:IsA("Tool") then
						local name = string.lower(item.Name)
						if name:find("knife") or name:find("cuchillo") or item:FindFirstChild("Knife") then hasKnife = true end
						if name == "gun" or name == "revolver" or name == "sheriffgun" then hasGun = true end
					end
				end
				for _, item in pairs(char:GetChildren()) do checkItem(item) end
				if backpack then for _, item in pairs(backpack:GetChildren()) do checkItem(item) end end
				
				local existingHl = MM2HighlightsTable[player]
				if not existingHl or not existingHl.Parent or existingHl.Adornee ~= char then
					if existingHl then existingHl:Destroy() end
					existingHl = Instance.new("Highlight")
					existingHl.Name = "MM2_Role_Highlight"
					existingHl.Adornee = char
					existingHl.OutlineColor = Color3.fromRGB(255, 255, 255)
					existingHl.FillTransparency = 0.4
					existingHl.Parent = char
					MM2HighlightsTable[player] = existingHl
				end
				
				if hasKnife then
					existingHl.FillColor = Color3.fromRGB(255, 0, 0)
				elseif hasGun then
					existingHl.FillColor = Color3.fromRGB(0, 100, 255)
				else
					existingHl.FillColor = Color3.fromRGB(255, 255, 0)
				end
			else
				if MM2HighlightsTable[player] then
					pcall(function() MM2HighlightsTable[player]:Destroy() end)
					MM2HighlightsTable[player] = nil
				end
			end
		end
	end
end))

-- 8. Multi-Jump Button (Y: 344)
createSimpleToggle(344, Translations.AR.MultiJumpText, Translations.EN.MultiJumpText, function(enabled)
	MultiJumpEnabled = enabled
end)

table.insert(Connections, UserInputService.JumpRequest:Connect(function()
	if MultiJumpEnabled then
		local char = LocalPlayer.Character
		if char then
			local humanoid = char:FindFirstChildOfClass("Humanoid")
			local hrp = char:FindFirstChild("HumanoidRootPart")
			if humanoid and hrp then
				humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
				hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, 50, hrp.AssemblyLinearVelocity.Z)
			end
		end
	end
end))

-- 9. زر "فريق" التفاعلي (Y: 384)
MVSButtonRef = Instance.new("TextButton")
MVSButtonRef.Size = UDim2.new(0.9, 0, 0, 32)
MVSButtonRef.Position = UDim2.new(0.05, 0, 0, 384)
MVSButtonRef.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
MVSButtonRef.BackgroundTransparency = EggsMap.BtnAlpha
MVSButtonRef.TextColor3 = Color3.fromRGB(255, 255, 255)
MVSButtonRef.TextSize = 10
MVSButtonRef.Font = Enum.Font.GothamBold
MVSButtonRef.Parent = MainFrame

local MVSButtonCorner = Instance.new("UICorner")
MVSButtonCorner.CornerRadius = UDim.new(0, 6)
MVSButtonCorner.Parent = MVSButtonRef

updateMvsUI = function()
	if MvsActiveState then
		MVSButtonRef.Text = Translations[CurrentLang].MvsTextActive
		MVSButtonRef.BackgroundColor3 = Color3.fromRGB(0, 180, 110)
	else
		MVSButtonRef.Text = Translations[CurrentLang].MvsTextClosed
		MVSButtonRef.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
	end
	MVSButtonRef.BackgroundTransparency = EggsMap.BtnAlpha
end
table.insert(UIUpdaters, updateMvsUI)
updateMvsUI()

MVSButtonRef.MouseButton1Click:Connect(function()
	MvsActiveState = not MvsActiveState
	updateMvsUI() -- اللون يتغير فوراً (أخضر = مفعّل | أحمر = مغلق)

	if MvsActiveState then
		EggsMap.MvsBefore = EggsMapSnapshot()
		EggsMap.MvsStart = os.clock()
		for g in pairs(EggsMap.TeamGuis) do EggsMap.MvsBefore[g] = nil end
		EggsMap.BlockLines()
		EggsMap.StartEnforce()
		local rt = EggsMap.TeamBegin()

		-- تشغيل سكربت الفريق (المدمج في آخر الملف) في خيط منفصل عشان الواجهة ما تعلّق
		task.spawn(function()
			rt.thread = coroutine.running()
			local ok, result, rtUsed = EggsMap.TeamExecute(rt)
			rt = rtUsed or rt
			if rt.killed then
				-- اتقفل أثناء التحميل
				pcall(function()
					if typeof(result) == "Instance" then result:Destroy() end
				end)
			elseif not ok then
				MvsActiveState = false
				EggsMap.TeamStop()
				updateMvsUI()
				pcall(function()
					StarterGui:SetCore("SendNotification", {
						Title = (CurrentLang == "AR") and "خطأ ⚠️" or "Error ⚠️",
						Text = (CurrentLang == "AR") and "تعذر تشغيل سكربت الفريق" or "Failed to run the Team script",
						Duration = 4
					})
				end)
			else
				MvsLoadedInstance = result
				task.spawn(function()
					pcall(EggsMap.Sweep)
					task.wait(0.3)
					pcall(EggsMap.Sweep)
				end)
			end
		end)
	else
		-- غلق: يوقف السكربت بالكامل ويمسح كل أثره (خطوط + أسماء + واجهة + مربعات)
		EggsMap.TeamStop()
	end
end)

-- 11. Spacer Label (Y: 424)
local HitboxSpacerLabel = Instance.new("TextLabel")
HitboxSpacerLabel.Size = UDim2.new(0.9, 0, 0, 32)
HitboxSpacerLabel.Position = UDim2.new(0.05, 0, 0, 424)
HitboxSpacerLabel.BackgroundTransparency = 1
HitboxSpacerLabel.Text = (CurrentLang == "AR") and "⚡ سكربتات وتحكم متقدم ⚡" or "⚡ Advanced Controls & Tools ⚡"
HitboxSpacerLabel.TextColor3 = Color3.fromRGB(150, 160, 180)
HitboxSpacerLabel.TextSize = 10
HitboxSpacerLabel.Font = Enum.Font.GothamBold
HitboxSpacerLabel.TextXAlignment = Enum.TextXAlignment.Center
HitboxSpacerLabel.Parent = MainFrame

table.insert(UIUpdaters, function()
	HitboxSpacerLabel.Text = (CurrentLang == "AR") and "⚡ سكربتات وتحكم متقدم ⚡" or "⚡ Advanced Controls & Tools ⚡"
end)

local function TeleportToSavedWaypoint()
	if SavedPosition then
		local char = LocalPlayer.Character
		if char and char:FindFirstChild("HumanoidRootPart") then
			char.HumanoidRootPart.CFrame = SavedPosition + Vector3.new(0, 3, 0)
		end
	else
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = (CurrentLang == "AR") and "تنبيه ⚠️" or "Warning ⚠️",
				Text = (CurrentLang == "AR") and "لم تقم بحفظ أي مكان بعد!" or "No saved position found!",
				Duration = 3
			})
		end)
	end
end

-- 12. Save Position & Teleport to Saved Position Buttons (Y: 464)
SavePosBtnRef = Instance.new("TextButton")
SavePosBtnRef.Size = UDim2.new(0.43, 0, 0, 32)
SavePosBtnRef.Position = UDim2.new(0.05, 0, 0, 464)
SavePosBtnRef.BackgroundColor3 = Color3.fromRGB(200, 140, 0)
SavePosBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
SavePosBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
SavePosBtnRef.TextSize = 10
SavePosBtnRef.Font = Enum.Font.GothamBold
SavePosBtnRef.Text = Translations[CurrentLang].SavePosBtn
SavePosBtnRef.Parent = MainFrame

local SavePosCorner = Instance.new("UICorner")
SavePosCorner.CornerRadius = UDim.new(0, 6)
SavePosCorner.Parent = SavePosBtnRef

LoadPosBtnRef = Instance.new("TextButton")
LoadPosBtnRef.Size = UDim2.new(0.43, 0, 0, 32)
LoadPosBtnRef.Position = UDim2.new(0.52, 0, 0, 464)
LoadPosBtnRef.BackgroundColor3 = Color3.fromRGB(0, 160, 110)
LoadPosBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
LoadPosBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
LoadPosBtnRef.TextSize = 9
LoadPosBtnRef.Font = Enum.Font.GothamBold
LoadPosBtnRef.Text = Translations[CurrentLang].LoadPosBtn
LoadPosBtnRef.Parent = MainFrame

local LoadPosCorner = Instance.new("UICorner")
LoadPosCorner.CornerRadius = UDim.new(0, 6)
LoadPosCorner.Parent = LoadPosBtnRef

SavePosBtnRef.MouseButton1Click:Connect(function()
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		SavedPosition = char.HumanoidRootPart.CFrame
		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = (CurrentLang == "AR") and "تم الحفظ 📍" or "Saved 📍",
				Text = (CurrentLang == "AR") and "تم حفظ المكان! اضغط على زر الانتقال للمحفوظ للرجوع إليه" or "Position saved! Click Teleport Saved to return.",
				Duration = 3
			})
		end)
	end
end)

LoadPosBtnRef.MouseButton1Click:Connect(TeleportToSavedWaypoint)

-- 13. Teleport to Player Section (Y: 504)
TeleportInputRef = Instance.new("TextBox")
TeleportInputRef.Size = UDim2.new(0.58, 0, 0, 32)
TeleportInputRef.Position = UDim2.new(0.05, 0, 0, 504)
TeleportInputRef.BackgroundTransparency = 0.4
TeleportInputRef.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
TeleportInputRef.Text = ""
TeleportInputRef.PlaceholderText = Translations[CurrentLang].TeleportPlaceholder
TeleportInputRef.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportInputRef.TextSize = 11
TeleportInputRef.Font = Enum.Font.GothamBold
TeleportInputRef.Parent = MainFrame

local TeleportInputCorner = Instance.new("UICorner")
TeleportInputCorner.CornerRadius = UDim.new(0, 6)
TeleportInputCorner.Parent = TeleportInputRef

TeleportBtnRef = Instance.new("TextButton")
TeleportBtnRef.Size = UDim2.new(0.29, 0, 0, 32)
TeleportBtnRef.Position = UDim2.new(0.66, 0, 0, 504)
TeleportBtnRef.BackgroundColor3 = Color3.fromRGB(0, 160, 220)
TeleportBtnRef.BackgroundTransparency = 0.3
TeleportBtnRef.Text = Translations[CurrentLang].TeleportBtn
TeleportBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
TeleportBtnRef.TextSize = 11
TeleportBtnRef.Font = Enum.Font.GothamBold
TeleportBtnRef.Parent = MainFrame

local TeleportBtnCorner = Instance.new("UICorner")
TeleportBtnCorner.CornerRadius = UDim.new(0, 6)
TeleportBtnCorner.Parent = TeleportBtnRef

TeleportBtnRef.MouseButton1Click:Connect(function()
	local targetName = string.lower(TeleportInputRef.Text)
	if targetName == "" then return end
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer then
			if string.lower(player.Name):sub(1, #targetName) == targetName or string.lower(player.DisplayName):sub(1, #targetName) == targetName then
				if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					local char = LocalPlayer.Character
					if char and char:FindFirstChild("HumanoidRootPart") then
						char.HumanoidRootPart.CFrame = player.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
					end
				end
				break
			end
		end
	end
end)

-- 14. Server Hop System Button (Y: 544)
ServerHopPanelBtnRef = Instance.new("TextButton")
ServerHopPanelBtnRef.Size = UDim2.new(0.9, 0, 0, 32)
ServerHopPanelBtnRef.Position = UDim2.new(0.05, 0, 0, 544)
ServerHopPanelBtnRef.BackgroundColor3 = Color3.fromRGB(80, 50, 180)
ServerHopPanelBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
ServerHopPanelBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
ServerHopPanelBtnRef.TextSize = 11
ServerHopPanelBtnRef.Font = Enum.Font.GothamSemibold
ServerHopPanelBtnRef.Text = Translations[CurrentLang].ServerHopBtn
ServerHopPanelBtnRef.Parent = MainFrame

local ServerHopCorner = Instance.new("UICorner")
ServerHopCorner.CornerRadius = UDim.new(0, 6)
ServerHopCorner.Parent = ServerHopPanelBtnRef

ServerHopFrame = Instance.new("Frame")
ServerHopFrame.Size = UDim2.new(0, 280, 0, 220)
ServerHopFrame.Position = UDim2.new(1.05, 0, 0, 0)
ServerHopFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
ServerHopFrame.BackgroundTransparency = 0.05
ServerHopFrame.BorderSizePixel = 0
ServerHopFrame.Visible = false
ServerHopFrame.Parent = MainFrame

local HopFrameCorner = Instance.new("UICorner")
HopFrameCorner.CornerRadius = UDim.new(0, 14)
HopFrameCorner.Parent = ServerHopFrame

HopFrameStroke = Instance.new("UIStroke")
HopFrameStroke.Thickness = 2.5
HopFrameStroke.Color = CurrentThemeColor
HopFrameStroke.Parent = ServerHopFrame

ServerHopCloseBtn = Instance.new("TextButton")
ServerHopCloseBtn.Size = UDim2.new(0, 26, 0, 26)
ServerHopCloseBtn.Position = UDim2.new(0.88, 0, 0.04, 0)
ServerHopCloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
ServerHopCloseBtn.BackgroundTransparency = 0.3
ServerHopCloseBtn.Text = "X"
ServerHopCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ServerHopCloseBtn.TextSize = 11
ServerHopCloseBtn.Font = Enum.Font.GothamBold
ServerHopCloseBtn.Parent = ServerHopFrame

local HopCloseCorner = Instance.new("UICorner")
HopCloseCorner.CornerRadius = UDim.new(0, 6)
HopCloseCorner.Parent = ServerHopCloseBtn

ServerHopInfoLabel = Instance.new("TextLabel")
ServerHopInfoLabel.Size = UDim2.new(0.9, 0, 0, 50)
ServerHopInfoLabel.Position = UDim2.new(0.05, 0, 0.15, 0)
ServerHopInfoLabel.BackgroundTransparency = 1
ServerHopInfoLabel.Text = Translations[CurrentLang].ServerHopInfo
ServerHopInfoLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
ServerHopInfoLabel.TextSize = 10
ServerHopInfoLabel.Font = Enum.Font.Gotham
ServerHopInfoLabel.TextWrapped = true
ServerHopInfoLabel.Parent = ServerHopFrame

ServerHopInput = Instance.new("TextBox")
ServerHopInput.Size = UDim2.new(0.9, 0, 0, 32)
ServerHopInput.Position = UDim2.new(0.05, 0, 0.42, 0)
ServerHopInput.BackgroundColor3 = Color3.fromRGB(22, 28, 42)
ServerHopInput.BackgroundTransparency = 0.3
ServerHopInput.Text = "1"
ServerHopInput.PlaceholderText = Translations[CurrentLang].HopThresholdPlaceholder
ServerHopInput.TextColor3 = Color3.fromRGB(255, 255, 255)
ServerHopInput.TextSize = 11
ServerHopInput.Font = Enum.Font.GothamBold
ServerHopInput.Parent = ServerHopFrame

local HopInputCorner = Instance.new("UICorner")
HopInputCorner.CornerRadius = UDim.new(0, 6)
HopInputCorner.Parent = ServerHopInput

HopOnceBtn = Instance.new("TextButton")
HopOnceBtn.Size = UDim2.new(0.42, 0, 0, 35)
HopOnceBtn.Position = UDim2.new(0.05, 0, 0.62, 0)
HopOnceBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 200)
HopOnceBtn.BackgroundTransparency = 0.3
HopOnceBtn.Text = Translations[CurrentLang].HopOnceText
HopOnceBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HopOnceBtn.TextSize = 11
HopOnceBtn.Font = Enum.Font.GothamBold
HopOnceBtn.Parent = ServerHopFrame

local HopOnceCorner = Instance.new("UICorner")
HopOnceCorner.CornerRadius = UDim.new(0, 6)
HopOnceCorner.Parent = HopOnceBtn

AutoHopBtn = Instance.new("TextButton")
AutoHopBtn.Size = UDim2.new(0.42, 0, 0, 35)
AutoHopBtn.Position = UDim2.new(0.53, 0, 0.62, 0)
AutoHopBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
AutoHopBtn.BackgroundTransparency = 0.3
AutoHopBtn.Text = Translations[CurrentLang].AutoHopOFF
AutoHopBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
AutoHopBtn.TextSize = 10
AutoHopBtn.Font = Enum.Font.GothamBold
AutoHopBtn.Parent = ServerHopFrame

local AutoHopCorner = Instance.new("UICorner")
AutoHopCorner.CornerRadius = UDim.new(0, 6)
AutoHopCorner.Parent = AutoHopBtn

ServerHopPanelBtnRef.MouseButton1Click:Connect(function()
	ServerHopFrame.Visible = not ServerHopFrame.Visible
	if UpdatesFrame then UpdatesFrame.Visible = false end
	if ThemeFrame then ThemeFrame.Visible = false end
end)

ServerHopCloseBtn.MouseButton1Click:Connect(function()
	ServerHopFrame.Visible = false
end)

ServerHopInput.FocusLost:Connect(function()
	local num = tonumber(ServerHopInput.Text)
	if num then HopThreshold = math.clamp(math.floor(num), 1, 50) ServerHopInput.Text = tostring(HopThreshold)
	else ServerHopInput.Text = tostring(HopThreshold) end
end)

local function TeleportToServer()
	local success, err = pcall(function()
		local servers = {}
		local cursor = ""
		repeat
			local url = "https://games.roblox.com/v1/games/" .. game.PlaceId .. "/servers/Public?sortOrder=Asc&limit=100" .. (cursor ~= "" and "&cursor=" .. cursor or "")
			local req = HttpService:JSONDecode(game:HttpGet(url))
			cursor = req.nextPageCursor
			for _, s in ipairs(req.data) do
				if s.id ~= game.JobId and s.playing < s.maxPlayers and s.playing <= HopThreshold then
					table.insert(servers, s.id)
				end
			end
		until not cursor or #servers > 0

		if #servers > 0 then
			TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
		else
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end
	end)
	if not success then
		pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
	end
end

HopOnceBtn.MouseButton1Click:Connect(function()
	TeleportToServer()
end)

AutoHopBtn.MouseButton1Click:Connect(function()
	AutoHopEnabled = not AutoHopEnabled
	AutoHopBtn.Text = AutoHopEnabled and Translations[CurrentLang].AutoHopON or Translations[CurrentLang].AutoHopOFF
	AutoHopBtn.BackgroundColor3 = AutoHopEnabled and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
end)

-- التنقل التلقائي: لو عدد اللاعبين في السيرفر أكتر من الحد المحدد ينتقل لسيرفر أهدى
task.spawn(function()
	local lastHop = 0
	while ScreenGui and ScreenGui.Parent do
		task.wait(5)
		if AutoHopEnabled and (os.clock() - lastHop) > 20 and #Players:GetPlayers() > HopThreshold then
			lastHop = os.clock()
			pcall(TeleportToServer)
		end
	end
end)

-- 15. Theme Color Switcher Button (Y: 584)
ThemePanelBtnRef = Instance.new("TextButton")
ThemePanelBtnRef.Size = UDim2.new(0.9, 0, 0, 32)
ThemePanelBtnRef.Position = UDim2.new(0.05, 0, 0, 584)
ThemePanelBtnRef.BackgroundColor3 = Color3.fromRGB(140, 60, 200)
ThemePanelBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
ThemePanelBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemePanelBtnRef.TextSize = 11
ThemePanelBtnRef.Font = Enum.Font.GothamSemibold
ThemePanelBtnRef.Text = Translations[CurrentLang].ThemeBtn
ThemePanelBtnRef.Parent = MainFrame

local ThemeCorner = Instance.new("UICorner")
ThemeCorner.CornerRadius = UDim.new(0, 6)
ThemeCorner.Parent = ThemePanelBtnRef

ThemeFrame = Instance.new("Frame")
ThemeFrame.Size = UDim2.new(0, 280, 0, 200)
ThemeFrame.Position = UDim2.new(1.05, 0, 0, 0)
ThemeFrame.BackgroundColor3 = Color3.fromRGB(15, 18, 28)
ThemeFrame.BackgroundTransparency = 0.05
ThemeFrame.BorderSizePixel = 0
ThemeFrame.Visible = false
ThemeFrame.Parent = MainFrame

local ThemeFrameCorner = Instance.new("UICorner")
ThemeFrameCorner.CornerRadius = UDim.new(0, 14)
ThemeFrameCorner.Parent = ThemeFrame

ThemeFrameStroke = Instance.new("UIStroke")
ThemeFrameStroke.Thickness = 2.5
ThemeFrameStroke.Color = CurrentThemeColor
ThemeFrameStroke.Parent = ThemeFrame

ThemeCloseBtn = Instance.new("TextButton")
ThemeCloseBtn.Size = UDim2.new(0, 26, 0, 26)
ThemeCloseBtn.Position = UDim2.new(0.88, 0, 0.04, 0)
ThemeCloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
ThemeCloseBtn.BackgroundTransparency = 0.3
ThemeCloseBtn.Text = "X"
ThemeCloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemeCloseBtn.TextSize = 11
ThemeCloseBtn.Font = Enum.Font.GothamBold
ThemeCloseBtn.Parent = ThemeFrame

local ThemeCloseCorner = Instance.new("UICorner")
ThemeCloseCorner.CornerRadius = UDim.new(0, 6)
ThemeCloseCorner.Parent = ThemeCloseBtn

ThemeTitleText = Instance.new("TextLabel")
ThemeTitleText.Size = UDim2.new(0.8, 0, 0, 30)
ThemeTitleText.Position = UDim2.new(0.05, 0, 0.04, 0)
ThemeTitleText.BackgroundTransparency = 1
ThemeTitleText.Text = Translations[CurrentLang].ThemeTitle
ThemeTitleText.TextColor3 = CurrentThemeColor
ThemeTitleText.TextSize = 12
ThemeTitleText.Font = Enum.Font.GothamBold
ThemeTitleText.TextXAlignment = Enum.TextXAlignment.Left
ThemeTitleText.Parent = ThemeFrame

ThemeGreenBtn = Instance.new("TextButton")
ThemeGreenBtn.Size = UDim2.new(0.42, 0, 0, 36)
ThemeGreenBtn.Position = UDim2.new(0.05, 0, 0.28, 0)
ThemeGreenBtn.BackgroundColor3 = Color3.fromRGB(0, 220, 140)
ThemeGreenBtn.Text = Translations[CurrentLang].ThemeGreen
ThemeGreenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemeGreenBtn.TextSize = 11
ThemeGreenBtn.Font = Enum.Font.GothamBold
ThemeGreenBtn.Parent = ThemeFrame

local GreenCorner = Instance.new("UICorner")
GreenCorner.CornerRadius = UDim.new(0, 8)
GreenCorner.Parent = ThemeGreenBtn

ThemeRedBtn = Instance.new("TextButton")
ThemeRedBtn.Size = UDim2.new(0.42, 0, 0, 36)
ThemeRedBtn.Position = UDim2.new(0.53, 0, 0.28, 0)
ThemeRedBtn.BackgroundColor3 = Color3.fromRGB(230, 40, 60)
ThemeRedBtn.Text = Translations[CurrentLang].ThemeRed
ThemeRedBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemeRedBtn.TextSize = 11
ThemeRedBtn.Font = Enum.Font.GothamBold
ThemeRedBtn.Parent = ThemeFrame

local RedCorner = Instance.new("UICorner")
RedCorner.CornerRadius = UDim.new(0, 8)
RedCorner.Parent = ThemeRedBtn

ThemeBlueBtn = Instance.new("TextButton")
ThemeBlueBtn.Size = UDim2.new(0.42, 0, 0, 36)
ThemeBlueBtn.Position = UDim2.new(0.05, 0, 0.58, 0)
ThemeBlueBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 255)
ThemeBlueBtn.Text = Translations[CurrentLang].ThemeBlue
ThemeBlueBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemeBlueBtn.TextSize = 11
ThemeBlueBtn.Font = Enum.Font.GothamBold
ThemeBlueBtn.Parent = ThemeFrame

local BlueCorner = Instance.new("UICorner")
BlueCorner.CornerRadius = UDim.new(0, 8)
BlueCorner.Parent = ThemeBlueBtn

ThemePurpleBtn = Instance.new("TextButton")
ThemePurpleBtn.Size = UDim2.new(0.42, 0, 0, 36)
ThemePurpleBtn.Position = UDim2.new(0.53, 0, 0.58, 0)
ThemePurpleBtn.BackgroundColor3 = Color3.fromRGB(160, 60, 240)
ThemePurpleBtn.Text = Translations[CurrentLang].ThemePurple
ThemePurpleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ThemePurpleBtn.TextSize = 11
ThemePurpleBtn.Font = Enum.Font.GothamBold
ThemePurpleBtn.Parent = ThemeFrame

local PurpleCorner = Instance.new("UICorner")
PurpleCorner.CornerRadius = UDim.new(0, 8)
PurpleCorner.Parent = ThemePurpleBtn

ThemeGreenBtn.MouseButton1Click:Connect(function() EggsMap.SetRainbow(false) ApplyThemeColor(Color3.fromRGB(0, 255, 180)) end)
ThemeRedBtn.MouseButton1Click:Connect(function() EggsMap.SetRainbow(false) ApplyThemeColor(Color3.fromRGB(255, 50, 70)) end)
ThemeBlueBtn.MouseButton1Click:Connect(function() EggsMap.SetRainbow(false) ApplyThemeColor(Color3.fromRGB(0, 170, 255)) end)
ThemePurpleBtn.MouseButton1Click:Connect(function() EggsMap.SetRainbow(false) ApplyThemeColor(Color3.fromRGB(170, 70, 255)) end)

-- 🎨 ألوان إضافية + وضع رينبو
;(function()
	local WHITE = Color3.fromRGB(255, 255, 255)

	-- ترتيب الأزرار القديمة في النافذة الأكبر
	ThemeFrame.Size = UDim2.new(0, 280, 0, 362)
	local function slot(i)
		local col, row = (i - 1) % 2, math.floor((i - 1) / 2)
		return UDim2.new(col == 0 and 0.05 or 0.53, 0, 0, 46 + row * 43)
	end
	for i, b in ipairs({ThemeGreenBtn, ThemeRedBtn, ThemeBlueBtn, ThemePurpleBtn}) do
		b.Position = slot(i)
	end

	local function button(name, color, position, size)
		local b = Instance.new("TextButton")
		b.Name = name
		b.Position = position
		b.Size = size
		b.BackgroundColor3 = color
		b.BorderSizePixel = 0
		b.TextColor3 = WHITE
		b.TextStrokeTransparency = 0.4
		b.TextSize = 12
		b.Font = Enum.Font.GothamBold
		b.Text = ""
		b.Parent = ThemeFrame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 8)
		c.Parent = b
		return b
	end

	local extra = {
		{"ذهبي", "Gold", Color3.fromRGB(255, 190, 20)},
		{"وردي", "Pink", Color3.fromRGB(255, 70, 170)},
		{"برتقالي", "Orange", Color3.fromRGB(255, 125, 15)},
		{"سماوي", "Cyan", Color3.fromRGB(0, 205, 235)},
		{"أبيض", "White", Color3.fromRGB(205, 212, 225)},
		{"فسفوري", "Lime", Color3.fromRGB(120, 230, 20)},
		{"نيلي", "Indigo", Color3.fromRGB(90, 95, 255)},
		{"عنابي", "Crimson", Color3.fromRGB(185, 20, 75)},
	}
	for i, info in ipairs(extra) do
		local b = button("AdamColor" .. info[2], info[3], slot(i + 4), UDim2.new(0.42, 0, 0, 36))
		local function refresh() b.Text = (CurrentLang == "AR") and info[1] or info[2] end
		refresh()
		table.insert(UIUpdaters, refresh)
		b.MouseButton1Click:Connect(function()
			EggsMap.SetRainbow(false)
			ApplyThemeColor(info[3])
		end)
	end

	-- زرار رينبو
	local rainbowBtn = button("AdamRainbow", WHITE, UDim2.new(0.05, 0, 0, 306), UDim2.new(0.9, 0, 0, 42))
	local keys = {}
	for i = 0, 6 do
		keys[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 0.85, 1))
	end
	local spectrum = ColorSequence.new(keys)
	local g = Instance.new("UIGradient")
	g.Color = spectrum
	g.Parent = rainbowBtn
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.TextColor3 = WHITE
	label.TextStrokeTransparency = 0
	label.TextSize = 15
	label.Font = Enum.Font.GothamBlack
	label.ZIndex = 8
	label.Parent = rainbowBtn
	local function refresh()
		label.Text = (CurrentLang == "AR") and "🌈 رينبو" or "🌈 Rainbow"
	end
	refresh()
	table.insert(UIUpdaters, refresh)

	EggsMap.SetRainbow = function(on)
		if EggsMap.Rainbow == on then return end
		EggsMap.Rainbow = on
		if not on then return end
		EggsMap.RainbowId = (EggsMap.RainbowId or 0) + 1
		local id = EggsMap.RainbowId
		GradientStroke.Color = spectrum
		task.spawn(function()
			while EggsMap.Rainbow and EggsMap.RainbowId == id and ScreenGui.Parent do
				ApplyThemeColor(Color3.fromHSV((os.clock() / 6) % 1, 0.85, 1), true)
				task.wait(0.1)
			end
		end)
	end

	rainbowBtn.MouseButton1Click:Connect(function()
		EggsMap.SetRainbow(true)
	end)
end)()

ThemePanelBtnRef.MouseButton1Click:Connect(function()
	ThemeFrame.Visible = not ThemeFrame.Visible
	if ServerHopFrame then ServerHopFrame.Visible = false end
	if UpdatesFrame then UpdatesFrame.Visible = false end
end)

ThemeCloseBtn.MouseButton1Click:Connect(function()
	ThemeFrame.Visible = false
end)

-- 16. Updates Panel Button (Y: 624)
UpdatesPanelBtnRef = Instance.new("TextButton")
UpdatesPanelBtnRef.Size = UDim2.new(0.9, 0, 0, 32)
UpdatesPanelBtnRef.Position = UDim2.new(0.05, 0, 0, 624)
UpdatesPanelBtnRef.BackgroundColor3 = Color3.fromRGB(0, 150, 180)
UpdatesPanelBtnRef.BackgroundTransparency = EggsMap.BtnAlpha
UpdatesPanelBtnRef.TextColor3 = Color3.fromRGB(255, 255, 255)
UpdatesPanelBtnRef.TextSize = 13
UpdatesPanelBtnRef.Font = Enum.Font.GothamBlack
UpdatesPanelBtnRef.Text = Translations[CurrentLang].UpdatesBtn
UpdatesPanelBtnRef.Parent = MainFrame

local UpdatesCorner = Instance.new("UICorner")
UpdatesCorner.CornerRadius = UDim.new(0, 6)
UpdatesCorner.Parent = UpdatesPanelBtnRef

;(function()
	local TweenService = game:GetService("TweenService")
	local WHITE = Color3.fromRGB(255, 255, 255)
	local GOLD = Color3.fromRGB(255, 208, 90)

	local function make(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props) do o[k] = v end
		o.Parent = parent
		return o
	end
	local function round(o, r)
		make("UICorner", {CornerRadius = UDim.new(0, r)}, o)
	end

	-- النافذة في نص الشاشة
	UpdatesFrame = make("Frame", {
		Name = "AdamGuide", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 460, 0, 540), BackgroundColor3 = WHITE, BorderSizePixel = 0,
		Active = true, Visible = false, ZIndex = 50,
	}, ScreenGui)
	round(UpdatesFrame, 20)
	make("UIGradient", {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(34, 30, 66), Color3.fromRGB(6, 8, 16))}, UpdatesFrame)

	-- إطار متحرك بيلف حوالين النافذة
	UpdatesFrameStroke = make("UIStroke", {Thickness = 4, Color = CurrentThemeColor}, UpdatesFrame)
	local spin = make("UIGradient", {Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, WHITE),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(70, 70, 110)),
		ColorSequenceKeypoint.new(1, WHITE),
	})}, UpdatesFrameStroke)
	TweenService:Create(spin, TweenInfo.new(3, Enum.EasingStyle.Linear, Enum.EasingDirection.In, -1), {Rotation = 360}):Play()
	local scale = make("UIScale", {}, UpdatesFrame)

	UpdatesTitle = make("TextLabel", {
		Position = UDim2.new(0, 56, 0, 12), Size = UDim2.new(1, -112, 0, 40), BackgroundTransparency = 1,
		Font = Enum.Font.GothamBlack, TextSize = 22, TextScaled = true, TextColor3 = CurrentThemeColor,
		Text = Translations[CurrentLang].UpdatesTitleText, ZIndex = 52,
	}, UpdatesFrame)
	make("UITextSizeConstraint", {MaxTextSize = 22, MinTextSize = 12}, UpdatesTitle)

	UpdatesCloseBtn = make("TextButton", {
		Position = UDim2.new(1, -50, 0, 12), Size = UDim2.new(0, 38, 0, 38),
		BackgroundColor3 = Color3.fromRGB(230, 50, 70), BorderSizePixel = 0,
		Text = "X", TextColor3 = WHITE, TextSize = 18, Font = Enum.Font.GothamBlack, ZIndex = 53,
	}, UpdatesFrame)
	round(UpdatesCloseBtn, 12)

	local line = make("Frame", {
		Position = UDim2.new(0, 20, 0, 62), Size = UDim2.new(1, -40, 0, 3),
		BackgroundColor3 = GOLD, BorderSizePixel = 0, ZIndex = 52,
	}, UpdatesFrame)
	make("UIGradient", {Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(1, 1),
	})}, line)

	local scroll = make("ScrollingFrame", {
		Position = UDim2.new(0, 14, 0, 74), Size = UDim2.new(1, -28, 1, -88),
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 6,
		CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y, ZIndex = 51,
	}, UpdatesFrame)
	make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, scroll)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 3), PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 12),
	}, scroll)

	-- كل ميزة في كارت لوحدها
	local function rebuild()
		local L = Translations[CurrentLang]
		local rtl = CurrentLang == "AR"
		local align = rtl and Enum.TextXAlignment.Right or Enum.TextXAlignment.Left
		UpdatesTitle.Text = L.UpdatesTitleText
		UpdatesTitle.TextColor3 = CurrentThemeColor
		scroll.ScrollBarImageColor3 = CurrentThemeColor
		for _, c in ipairs(scroll:GetChildren()) do
			if c:IsA("Frame") then c:Destroy() end
		end

		for row in L.UpdatesLogText:gmatch("[^\r\n]+") do
			local num, rest = row:match("^(%d+)%.%s*(.+)$")
			if num then
				local head, desc = rest:match("^(.-):%s*(.+)$")
				local card = make("Frame", {
					Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = Color3.fromRGB(30, 36, 62), BackgroundTransparency = 0.15,
					BorderSizePixel = 0, LayoutOrder = tonumber(num), ZIndex = 52,
				}, scroll)
				round(card, 14)
				make("UIStroke", {Color = CurrentThemeColor, Thickness = 1.2, Transparency = 0.55}, card)
				make("UIPadding", {
					PaddingTop = UDim.new(0, 12), PaddingBottom = UDim.new(0, 12),
					PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12),
				}, card)

				local badge = make("TextLabel", {
					AnchorPoint = Vector2.new(rtl and 1 or 0, 0), Position = UDim2.new(rtl and 1 or 0, 0, 0, 0),
					Size = UDim2.new(0, 36, 0, 36), BackgroundColor3 = GOLD, BorderSizePixel = 0,
					Text = num, TextColor3 = Color3.fromRGB(20, 16, 40), TextSize = 17,
					Font = Enum.Font.GothamBlack, ZIndex = 53,
				}, card)
				round(badge, 18)

				local column = make("Frame", {
					Position = UDim2.new(0, rtl and 0 or 48, 0, 0), Size = UDim2.new(1, -48, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 53,
				}, card)
				make("UIListLayout", {Padding = UDim.new(0, 5), SortOrder = Enum.SortOrder.LayoutOrder}, column)

				local function text(value, size, color, font, order)
					make("TextLabel", {
						Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1, TextWrapped = true, Text = value,
						TextSize = size, TextColor3 = color, Font = font, LayoutOrder = order,
						TextXAlignment = align, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 54,
					}, column)
				end
				text(head or rest, 18, CurrentThemeColor:Lerp(WHITE, 0.25), Enum.Font.GothamBlack, 1)
				if desc then text(desc, 15, Color3.fromRGB(235, 238, 250), Enum.Font.GothamMedium, 2) end
			end
		end
	end
	table.insert(UIUpdaters, rebuild)

	-- تظبيط المقاس على أي شاشة
	local function fit()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local s = math.min(1, (vp.X - 20) / 460, (vp.Y - 80) / 260)
		UpdatesFrame.Size = UDim2.new(0, 460, 0, math.clamp((vp.Y - 80) / s, 260, 540))
		return s
	end

	UpdatesPanelBtnRef.MouseButton1Click:Connect(function()
		if ServerHopFrame then ServerHopFrame.Visible = false end
		if ThemeFrame then ThemeFrame.Visible = false end
		if UpdatesFrame.Visible then
			UpdatesFrame.Visible = false
			return
		end
		rebuild()
		scroll.CanvasPosition = Vector2.new(0, 0)
		local s = fit()
		scale.Scale = s * 0.6
		UpdatesFrame.Visible = true
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = s}):Play()
	end)

	UpdatesCloseBtn.MouseButton1Click:Connect(function()
		UpdatesFrame.Visible = false
	end)

	-- لما القائمة الرئيسية تتقفل، النافذة تتقفل معاها
	table.insert(Connections, MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
		if not MainFrame.Visible then UpdatesFrame.Visible = false end
	end))
end)()

-- 16.5 زر ماب سرقت البيض (Y: 664)
do
	local EggsMapBtn = Instance.new("TextButton")
	EggsMapBtn.Size = UDim2.new(0.9, 0, 0, 32)
	EggsMapBtn.Position = UDim2.new(0.05, 0, 0, 664)
	EggsMapBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
	EggsMapBtn.BackgroundTransparency = EggsMap.BtnAlpha
	EggsMapBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	EggsMapBtn.TextSize = 11
	EggsMapBtn.Font = Enum.Font.GothamBold
	EggsMapBtn.Parent = MainFrame

	local EggsMapCorner = Instance.new("UICorner")
	EggsMapCorner.CornerRadius = UDim.new(0, 6)
	EggsMapCorner.Parent = EggsMapBtn

	-- أخضر = مفعّل | أحمر = مغلق
	local function updateEggsMapUI()
		EggsMapBtn.Text = Translations[CurrentLang].EggsMapText
		EggsMapBtn.BackgroundColor3 = EggsMap.Active and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
		EggsMapBtn.BackgroundTransparency = EggsMap.BtnAlpha
	end
	table.insert(UIUpdaters, updateEggsMapUI)
	updateEggsMapUI()

	EggsMapBtn.MouseButton1Click:Connect(function()
		if EggsMap.Active then
			-- إغلاق: يتحول للأحمر فوراً
			EggsMap.Stop()
			updateEggsMapUI()
		else
			-- تفعيل: يتحول للأخضر فوراً
			EggsMap.Active = true
			updateEggsMapUI()
			EggsMap.Before = EggsMapSnapshot()
			EggsMap.EggStart = os.clock()

			task.spawn(function()
				local ok, result = pcall(function()
					local fn, err = loadstring(EggsMap.Source)
					if not fn then error(err) end
					return fn()
				end)
				if not ok then
					EggsMap.Active = false
					updateEggsMapUI()
					pcall(function()
						StarterGui:SetCore("SendNotification", {
							Title = (CurrentLang == "AR") and "خطأ ⚠️" or "Error ⚠️",
							Text = (CurrentLang == "AR") and "تعذر تشغيل ماب سرقت البيض" or "Failed to run Steal the Eggs Map",
							Duration = 4
						})
					end)
				elseif EggsMap.Active then
					EggsMap.Loaded = result
				else
					-- تم الإغلاق أثناء التحميل
					pcall(function()
						if typeof(result) == "Instance" then result:Destroy() end
					end)
				end
			end)
		end
	end)
end

-- 16.6 زر كشف سلاح الشريف في MM2 (Y: 704) - لو الشريف مات بيظهر مكان السلاح بنفسجي عبر الجدران
do
	local GunEnabled = false
	local GunRun = 0
	local GunConn = nil
	local GunMarks = {}
	local GUN_COLOR = Color3.fromRGB(170, 0, 255)

	local function clearGunMarks()
		for _, m in pairs(GunMarks) do
			pcall(function() if m.hl then m.hl:Destroy() end end)
			pcall(function() if m.bb then m.bb:Destroy() end end)
		end
		GunMarks = {}
	end

	local function markGun(obj)
		if not GunEnabled or GunMarks[obj] then return end
		local part = obj
		if obj:IsA("Model") then
			part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
		end
		if not (part and part:IsA("BasePart")) then return end

		local m = {}
		GunMarks[obj] = m

		pcall(function()
			local hl = Instance.new("Highlight")
			hl.Name = "Adam_GunESP"
			hl.Adornee = obj
			hl.FillColor = GUN_COLOR
			hl.FillTransparency = 0.15
			hl.OutlineColor = Color3.fromRGB(225, 160, 255)
			hl.OutlineTransparency = 0
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.Parent = obj
			m.hl = hl
		end)

		pcall(function()
			local bb = Instance.new("BillboardGui")
			bb.Name = "Adam_GunTag"
			bb.Adornee = part
			bb.AlwaysOnTop = true
			bb.Size = UDim2.new(0, 130, 0, 36)
			bb.StudsOffset = Vector3.new(0, 2.5, 0)
			bb.Parent = part
			local lbl = Instance.new("TextLabel")
			lbl.BackgroundTransparency = 1
			lbl.Size = UDim2.new(1, 0, 1, 0)
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 14
			lbl.TextColor3 = GUN_COLOR
			lbl.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
			lbl.TextStrokeTransparency = 0.4
			lbl.Text = "🔫"
			lbl.Parent = bb
			m.bb = bb
			m.lbl = lbl
			m.part = part
		end)

		pcall(function()
			StarterGui:SetCore("SendNotification", {
				Title = (CurrentLang == "AR") and "الشريف مات 🔫" or "Sheriff died 🔫",
				Text = (CurrentLang == "AR") and "السلاح وقع! ظاهر بنفسجي عبر الجدران" or "The gun dropped! Shown in purple through walls",
				Duration = 5
			})
		end)
	end

	local function stopGun()
		GunEnabled = false
		GunRun = GunRun + 1
		if GunConn then pcall(function() GunConn:Disconnect() end) GunConn = nil end
		clearGunMarks()
	end

	table.insert(Connections, {Disconnect = stopGun})

	createSimpleToggle(704, "كشف سلاح الشريف (MM2)", "MM2 Gun Finder", function(enabled)
		stopGun()
		if not enabled then return end
		GunEnabled = true
		GunRun = GunRun + 1
		local myRun = GunRun

		-- لو السلاح واقع بالفعل
		pcall(function()
			for _, d in ipairs(Workspace:GetDescendants()) do
				if d.Name == "GunDrop" then markGun(d) end
			end
		end)
		-- أي سلاح يقع بعد كده
		GunConn = Workspace.DescendantAdded:Connect(function(d)
			if d.Name == "GunDrop" then markGun(d) end
		end)

		-- تحديث المسافة + تنضيف علامة السلاح لو اتشال (اتلقط)
		task.spawn(function()
			while GunEnabled and GunRun == myRun do
				local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
				for obj, m in pairs(GunMarks) do
					if not obj.Parent then
						pcall(function() if m.hl then m.hl:Destroy() end end)
						pcall(function() if m.bb then m.bb:Destroy() end end)
						GunMarks[obj] = nil
					elseif m.lbl and m.part and hrp then
						local dist = math.floor((m.part.Position - hrp.Position).Magnitude)
						m.lbl.Text = ((CurrentLang == "AR") and "🔫 السلاح" or "🔫 Gun") .. " [" .. dist .. "m]"
					end
				end
				task.wait(0.2)
			end
		end)
	end)
end

-- 16.7 زر جمع الكوينز تلقائياً في MM2 (Y: 864) - بيروح لأقرب كوين في الماب ويجمعه واحد ورا التاني
do
	local TweenService = game:GetService("TweenService")
	local CoinEnabled = false
	local CoinRun = 0
	local CoinTween = nil
	local CoinVisited = {}
	local COIN_SPEED = 26 -- سرعة الحركة (studs/ثانية) - كل ما تقلها يبقى أأمن من الباند

	-- الماب بيتغير كل جولة، فبندور على CoinContainer جوه أي ماب موجود في Workspace
	local function getCoinContainer()
		for _, m in ipairs(Workspace:GetChildren()) do
			if m:IsA("Model") or m:IsA("Folder") then
				local cc = m:FindFirstChild("CoinContainer")
				if cc then return cc end
			end
		end
		return nil
	end

	local function nearestCoin(container, fromPos)
		local best, bestDist = nil, math.huge
		for _, c in ipairs(container:GetChildren()) do
			if c:IsA("BasePart") and c.Name == "Coin_Server" and not CoinVisited[c] and c:FindFirstChild("TouchInterest") then
				local d = (c.Position - fromPos).Magnitude
				if d < bestDist then best, bestDist = c, d end
			end
		end
		return best
	end

	-- الحقيبة ممتلئة؟ واجهة MM2 بتظهر عنصر "Full" جوه كل نوع كوين في CoinBags، وبيختفي لوحده مع الجولة الجديدة
	local function isBagFull()
		local full = false
		pcall(function()
			local bags = LocalPlayer.PlayerGui.MainGUI.Game.CoinBags.Container
			for _, bag in ipairs(bags:GetChildren()) do
				local f = bag:FindFirstChild("Full")
				if f and f:IsA("GuiObject") and f.Visible then
					full = true
					break
				end
			end
		end)
		return full
	end

	local function stopCoins()
		CoinEnabled = false
		CoinRun = CoinRun + 1
		if CoinTween then pcall(function() CoinTween:Cancel() end) CoinTween = nil end
		CoinVisited = {}
	end

	table.insert(Connections, {Disconnect = stopCoins})

	-- حركة سلسة (مش تيليبورت فجأة) عشان نقلل خطر الطرد/الباند
	local function flyTo(hrp, target, myRun)
		local dist = (hrp.Position - target).Magnitude
		local hum = hrp.Parent and hrp.Parent:FindFirstChildOfClass("Humanoid")
		local info = TweenInfo.new(math.max(dist / COIN_SPEED, 0.05), Enum.EasingStyle.Linear)
		local tw = TweenService:Create(hrp, info, {CFrame = CFrame.new(target)})
		CoinTween = tw
		local done = false
		local conn = tw.Completed:Connect(function() done = true end)
		tw:Play()
		local t0 = tick()
		while not done and CoinEnabled and CoinRun == myRun and tick() - t0 < 15 and hrp.Parent and hum and hum.Health > 0 do
			task.wait()
		end
		conn:Disconnect()
		if not done then pcall(function() tw:Cancel() end) end
		CoinTween = nil
		return done
	end

	createSimpleToggle(864, "جمع الكوينز تلقائياً (MM2)", "MM2 Auto Coin Collect", function(enabled)
		stopCoins()
		if not enabled then return end
		CoinEnabled = true
		CoinRun = CoinRun + 1
		local myRun = CoinRun

		task.spawn(function()
			local lastContainer = nil
			local notifiedFull = false
			local seenAt = 0
			local roundChar = nil      -- الشخصية اللي بدأت بيها الجولة دي
			local eliminated = false   -- مت/اتقطلت في الجولة دي = نقف لحد الجولة الجاية
			local notifiedDead = false
			while CoinEnabled and CoinRun == myRun do
				local char = LocalPlayer.Character
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local container = getCoinContainer()

				-- جولة/ماب جديد = نفضّي قايمة الكوينز اللي زرناها
				if container ~= lastContainer then
					lastContainer = container
					CoinVisited = {}
					notifiedFull = false
					seenAt = tick() -- وقت ظهور ماب الجولة الجديدة
					roundChar = nil
					eliminated = false
					notifiedDead = false
				end

				-- لو الشخصية اتغيرت (مت ورجعت اللوبي) أو صحتها خلصت = خرجنا من الجولة دي، نقف لحد جولة جديدة
				if container and roundChar and not eliminated and (char ~= roundChar or not hum or hum.Health <= 0) then
					eliminated = true
					if not notifiedDead then
						notifiedDead = true
						pcall(function()
							StarterGui:SetCore("SendNotification", {
								Title = (CurrentLang == "AR") and "خرجت من الجولة 💀" or "Out of the round 💀",
								Text = (CurrentLang == "AR") and "وقفت التجميع لحد الجولة الجاية" or "Collecting paused until the next round",
								Duration = 5
							})
						end)
					end
				end

				if hrp and hum and hum.Health > 0 and container and isBagFull() then
					-- الحقيبة اتملت: نقف عن التجميع، ولما الجولة الجاية تبدأ الحقيبة بتتفضى ونكمل لوحدنا
					if not notifiedFull then
						notifiedFull = true
						pcall(function()
							StarterGui:SetCore("SendNotification", {
								Title = (CurrentLang == "AR") and "الحقيبة امتلت 🎒" or "Bag is full 🎒",
								Text = (CurrentLang == "AR") and "وقفت التجميع، هكمل تلقائياً في الجولة الجاية" or "Collecting paused, will resume next round",
								Duration = 5
							})
						end)
					end
					task.wait(0.5)
				elseif hrp and hum and hum.Health > 0 and container and not eliminated and tick() - seenAt >= 2 then
					if not roundChar then roundChar = char end
					-- بنستنى ثانيتين بعد بداية الجولة عشان اللاعبين ينتقلوا للماب والكوينز تظهر
					local coin = nearestCoin(container, hrp.Position)
					if coin then
						CoinVisited[coin] = true
						if flyTo(hrp, coin.Position, myRun) and coin.Parent then
							-- لو الاكسكيوتر بيدعم firetouchinterest نضمن اللمس
							if typeof(firetouchinterest) == "function" then
								pcall(function()
									firetouchinterest(hrp, coin, 0)
									firetouchinterest(hrp, coin, 1)
								end)
							end
							task.wait(0.12)
						end
					else
						task.wait(0.5) -- مفيش كوينز دلوقتي
					end
				else
					task.wait(0.5) -- مفيش جولة شغالة أو اللاعب ميت
				end
			end
		end)
	end)
end

-- 16.8 ايم بوت (Y: 904) - دايرة على الشاشة بحجم تتحكم فيه: أي لاعب يدخلها بيجيلك إشعار ويتعلّم، والكاميرا بتتصوّب عليه
do
	local AIM_SMOOTH = 1        -- نعومة التصويب (1 = فوري، أقل = أنعم وأقل وضوحاً)
	local AIM_PREDICT = 0.1     -- توقّع حركة اللاعب (بالثواني) عشان تصيب المتحرك
	local AIM_WALLCHECK = true  -- ما يصوّبش على لاعب ورا حيطة
	local AIM_TEAMCHECK = true  -- ما يصوّبش على أي لاعب معاك في نفس الفريق (التيم)
	local AIM_NOTIFY = false     -- true = يطلعلك إشعار على اليمين باسم اللاعب لما يدخل الدايرة | false = بدون إشعار (التعليم بالبرتقالي شغال برضه)
	local AimFFAMode = false    -- وضع "كل ضد كل": يصوّب على الكل حتى لو في نفس الفريق (بيتحكم فيه زرار تحت الإيم بوت)
	local AIM_DEBUG = true      -- بيكتب في الإشعار (وفي F9) بيانات الفريق بتاعتك وبتاعت اللاعب، عشان نظبط الفحص. اقفله (false) بعد ما تخلص
	local AIM_AUTO = true       -- true = يصوّب فوراً أول ما لاعب يدخل الدايرة | false = لازم تدوس كليك يمين
	local AIM_PARTS = {"Head", "UpperTorso", "HumanoidRootPart", "Torso"} -- الأولوية: الراس، ولو مش ظاهر الجسم

	local AimRadius = 150       -- نصف قطر الدايرة بالبيكسل (بتغيّره من الخانة جنب الزر)
	local AimConn = false
	local AimGui, AimCircle, AimStroke, AimInput = nil, nil, nil, nil
	local AimHighlight = nil
	local AimLastTarget = nil
	local AimNotifyAt = setmetatable({}, {__mode = "k"})
	EggsMap.AimRadius = AimRadius

	-- تغيير حجم الدايرة (بيتحفظ مع "حفظ الإعدادات")
	function EggsMap.SetAimRadius(n)
		n = tonumber(n)
		if not n then return false end
		AimRadius = math.clamp(math.floor(n), 20, 500)
		EggsMap.AimRadius = AimRadius
		if AimInput then AimInput.Text = tostring(AimRadius) end
		if AimCircle then AimCircle.Size = UDim2.new(0, AimRadius * 2, 0, AimRadius * 2) end
		return true
	end

	-- AIM_AUTO شغال: يصوّب على طول على اللي جوه الدايرة | غير كده: كمبيوتر بكليك يمين، موبايل تلقائي
	local function isAiming()
		if AIM_AUTO then return true end
		if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then return true end
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	end

	local function setHighlight(char)
		if AimHighlight then
			pcall(function() AimHighlight:Destroy() end)
			AimHighlight = nil
		end
		if char then
			AimHighlight = Instance.new("Highlight")
			AimHighlight.Name = "Aimbot_Target"
			AimHighlight.Adornee = char
			AimHighlight.FillColor = Color3.fromRGB(255, 170, 0)
			AimHighlight.FillTransparency = 0.4
			AimHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
			AimHighlight.Parent = char
		end
	end

	local function buildCircle()
		AimGui = Instance.new("ScreenGui")
		AimGui.Name = "Aimbot_FOV"
		AimGui.ResetOnSpawn = false
		AimGui.IgnoreGuiInset = true
		AimGui.DisplayOrder = 50
		AimGui.Parent = ScreenGui.Parent or LocalPlayer:WaitForChild("PlayerGui")

		AimCircle = Instance.new("Frame")
		AimCircle.AnchorPoint = Vector2.new(0.5, 0.5)
		AimCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
		AimCircle.Size = UDim2.new(0, AimRadius * 2, 0, AimRadius * 2)
		AimCircle.BackgroundTransparency = 1
		AimCircle.Active = false
		AimCircle.Parent = AimGui

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(1, 0)
		corner.Parent = AimCircle

		AimStroke = Instance.new("UIStroke")
		AimStroke.Thickness = 2
		AimStroke.Color = Color3.fromRGB(255, 255, 255)
		AimStroke.Transparency = 0.2
		AimStroke.Parent = AimCircle
	end

	local function isVisible(cam, part, ch)
		if not AIM_WALLCHECK then return true end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {LocalPlayer.Character, ch}
		local origin = cam.CFrame.Position
		return Workspace:Raycast(origin, part.Position - origin, params) == nil
	end

	-- نصف قطر الجزء بالبيكسل على الشاشة (عشان نعرف جسمه لمس الدايرة ولا لأ)
	local function pixelRadius(cam, part, depth)
		if depth <= 0.1 then return 0 end
		local pxPerStud = (cam.ViewportSize.Y / 2) / (math.tan(math.rad(cam.FieldOfView) / 2) * depth)
		return (part.Size.Magnitude / 2) * pxPerStud
	end

	-- أقرب مسافة بين حافة أي جزء من جسم اللاعب ومركز الدايرة (سالب/صفر = لمس الدايرة)
	local function bodyEdgeDist(cam, ch, center)
		local best = math.huge
		for _, part in ipairs(ch:GetChildren()) do
			if part:IsA("BasePart") then
				local v = cam:WorldToViewportPoint(part.Position)
				if v.Z > 0 then
					local d = (Vector2.new(v.X, v.Y) - center).Magnitude - pixelRadius(cam, part, v.Z)
					if d < best then best = d end
				end
			end
		end
		return best
	end

	-- لو أي جزء من جسمه لمس الدايرة: نصوّب على الراس (أو الجسم لو الراس مش ظاهر) بشرط مش ورا حيطة
	local function pickPart(cam, ch, center, maxDist)
		local edge = bodyEdgeDist(cam, ch, center)
		if edge > maxDist then return nil end
		for _, name in ipairs(AIM_PARTS) do
			local part = ch:FindFirstChild(name)
			if part and part:IsA("BasePart") and cam:WorldToViewportPoint(part.Position).Z > 0 and isVisible(cam, part, ch) then
				return part, edge
			end
		end
		return nil
	end

	-- ===== كشف الفريق: بيجرّب كذا طريقة مع بعض لأن كل لعبة بتحدد الفرق بشكل مختلف =====
	local TEAM_KEYS = {"Team", "TeamName", "TeamId", "TeamID", "TeamColor", "Side", "Squad"}
	local TEAM_IGNORE = {[""] = true, ["none"] = true, ["neutral"] = true, ["nil"] = true}

	local function valueToString(v)
		if v == nil then return nil end
		local s = (typeof(v) == "Instance") and v.Name or tostring(v)
		if TEAM_IGNORE[string.lower(s)] then return nil end
		return s
	end

	-- كل "إشارات الفريق" الممكنة للاعب: اسم الإشارة -> قيمتها
	local function teamSignals(p)
		local s = {}
		if not p.Neutral then
			if p.Team then s["RobloxTeam"] = p.Team.Name end
			s["TeamColor"] = tostring(p.TeamColor)
		end
		local ch = p.Character
		local ls = p:FindFirstChild("leaderstats")
		for _, key in ipairs(TEAM_KEYS) do
			local v = valueToString(p:GetAttribute(key))
			if v then s["pattr." .. key] = v end
			if ch then
				v = valueToString(ch:GetAttribute(key))
				if v then s["cattr." .. key] = v end
			end
			local obj = p:FindFirstChild(key)
			if obj and obj:IsA("ValueBase") then
				v = valueToString(obj.Value)
				if v then s["pval." .. key] = v end
			end
			local lobj = ls and ls:FindFirstChild(key)
			if lobj and lobj:IsA("ValueBase") then
				v = valueToString(lobj.Value)
				if v then s["ls." .. key] = v end
			end
			local cobj = ch and ch:FindFirstChild(key)
			if cobj and cobj:IsA("ValueBase") then
				v = valueToString(cobj.Value)
				if v then s["cval." .. key] = v end
			end
		end
		-- بعض الألعاب بتحط شخصيات كل فريق في مجلد اسمه فيه "team"
		if ch and ch.Parent and ch.Parent ~= Workspace and string.find(string.lower(ch.Parent.Name), "team") then
			s["folder"] = ch.Parent.Name
		end
		return s
	end

	local function describeSignals(s)
		local parts = {}
		for k, v in pairs(s) do table.insert(parts, k .. "=" .. v) end
		table.sort(parts)
		return (#parts > 0) and table.concat(parts, ", ") or "-"
	end

	-- حالة الفرق (بتتحدّث كل نص ثانية): مين معاك في نفس الفريق، وهل اللعبة "كل ضد كل" (كل اللاعبين نفس الفريق)
	local TeamState = {t = 0, map = {}, ffa = false}
	local function refreshTeams()
		if tick() - TeamState.t < 0.5 then return end
		TeamState.t = tick()
		local mine = teamSignals(LocalPlayer)
		local others, matches = 0, 0
		local map = setmetatable({}, {__mode = "k"})
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer then
				others = others + 1
				local theirs = teamSignals(p)
				local same = false
				for k, v in pairs(mine) do
					if theirs[k] ~= nil and theirs[k] == v then
						same = true
						break
					end
				end
				map[p] = same
				if same then matches = matches + 1 end
			end
		end
		TeamState.map = map
		-- لو لاعبين اتنين أو أكتر وكلهم "نفس فريقك" يبقى مفيش فرق حقيقية (كل ضد كل) فنصوّب على الكل
		TeamState.ffa = (others >= 2 and matches == others)
	end

	-- لاعب معاك في نفس الفريق؟
	local function isTeammate(p)
		if not AIM_TEAMCHECK or AimFFAMode then return false end
		refreshTeams()
		if TeamState.ffa then return false end
		return TeamState.map[p] == true
	end

	-- بيختار أقرب لاعب لمركز الدايرة. وأثناء التصويب بيفضل ماسك على نفس اللاعب (حتى لو خرج شوية من الدايرة)
	local function getTarget(cam, sticky)
		local center = cam.ViewportSize / 2

		if sticky and sticky.Parent and sticky.Character and not isTeammate(sticky) then
			local hum = sticky.Character:FindFirstChildOfClass("Humanoid")
			if hum and hum.Health > 0 then
				local part = pickPart(cam, sticky.Character, center, AimRadius * 1.25)
				if part then return sticky, part end
			end
		end

		local best, bestPart, bestDist = nil, nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LocalPlayer and not isTeammate(p) then
				local ch = p.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					local part, d = pickPart(cam, ch, center, AimRadius)
					if part and d < bestDist then best, bestPart, bestDist = p, part, d end
				end
			end
		end
		return best, bestPart
	end

	local function step(dt)
		local cam = Workspace.CurrentCamera
		if not cam then return end
		local aiming = isAiming()
		local target, part = getTarget(cam, aiming and AimLastTarget or nil)

		if target ~= AimLastTarget then
			AimLastTarget = target
			if target and (tick() - (AimNotifyAt[target] or 0)) > 2 then
				AimNotifyAt[target] = tick()
				local info = ""
				if AIM_DEBUG then
					local mine, theirs = describeSignals(teamSignals(LocalPlayer)), describeSignals(teamSignals(target))
					print("[Aimbot] me: " .. mine .. " | " .. target.Name .. ": " .. theirs)
					local mode = AimFFAMode and "FFA-manual " or (TeamState.ffa and "FFA-auto " or "")
					info = "\n" .. string.sub(mode .. "me[" .. mine .. "] he[" .. theirs .. "]", 1, 150)
				end
				if AIM_NOTIFY then
					pcall(function()
						StarterGui:SetCore("SendNotification", {
							Title = (CurrentLang == "AR") and "ايم بوت 🎯" or "Aimbot 🎯",
							Text = ((CurrentLang == "AR") and "دخل الدايرة: " or "In the circle: ") .. target.DisplayName .. " (@" .. target.Name .. ")" .. info,
							Duration = AIM_DEBUG and 7 or 3
						})
					end)
				end
			end
		end

		-- العلامة على اللاعب (وبتتجدد لو شخصيته اتغيرت)
		if target then
			if not AimHighlight or AimHighlight.Adornee ~= target.Character then setHighlight(target.Character) end
		elseif AimHighlight then
			setHighlight(nil)
		end

		if AimStroke then
			AimStroke.Color = target and Color3.fromRGB(255, 60, 60) or Color3.fromRGB(255, 255, 255)
		end

		if target and part and aiming then
			-- نتوقع مكان اللاعب بعد لحظة عشان نصيب المتحرك
			local vel = part.AssemblyLinearVelocity
			if vel.Magnitude > 120 then vel = vel.Unit * 120 end
			local aimPos = part.Position + vel * AIM_PREDICT
			local goal = CFrame.new(cam.CFrame.Position, aimPos)
			if AIM_SMOOTH >= 1 then
				cam.CFrame = goal -- تصويب فوري
			else
				-- نعومة ثابتة مهما كان الـ FPS
				local alpha = 1 - (1 - AIM_SMOOTH) ^ (math.clamp(dt, 0, 0.1) * 60)
				cam.CFrame = cam.CFrame:Lerp(goal, alpha)
			end
		end
	end

	local function stopAim()
		if AimConn then
			pcall(function() RunService:UnbindFromRenderStep("Adam_Aimbot") end)
			AimConn = false
		end
		setHighlight(nil)
		AimLastTarget = nil
		if AimGui then AimGui:Destroy() AimGui = nil end
		AimCircle, AimStroke = nil, nil
	end

	table.insert(Connections, {Disconnect = stopAim})

	-- الزر (على اليمين) + خانة حجم الدايرة (على الشمال) زي صف السرعة
	local aimBtn = createSimpleToggle(904, "ايم بوت", "Aimbot", function(enabled)
		stopAim()
		if not enabled then return end
		buildCircle()
		-- بعد تحديث كاميرا اللعبة مباشرة عشان التصويب يبقى ثابت من غير اهتزاز
		RunService:BindToRenderStep("Adam_Aimbot", Enum.RenderPriority.Camera.Value + 1, function(dt)
			pcall(step, dt)
		end)
		AimConn = true
	end)
	aimBtn.Size = UDim2.new(0.49, 0, 0, 32)
	aimBtn.Position = UDim2.new(0.46, 0, 0, 904)

	AimInput = Instance.new("TextBox")
	AimInput.Size = UDim2.new(0.20, 0, 0, 32)
	AimInput.Position = UDim2.new(0.05, 0, 0, 904)
	AimInput.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	AimInput.BackgroundTransparency = 0.4
	AimInput.Text = tostring(AimRadius)
	AimInput.PlaceholderText = "20-500"
	AimInput.TextColor3 = Color3.fromRGB(255, 255, 255)
	AimInput.TextSize = 11
	AimInput.Font = Enum.Font.GothamBold
	AimInput.Parent = MainFrame

	local AimInputCorner = Instance.new("UICorner")
	AimInputCorner.CornerRadius = UDim.new(0, 6)
	AimInputCorner.Parent = AimInput

	AimInput.FocusLost:Connect(function()
		if not EggsMap.SetAimRadius(AimInput.Text) then AimInput.Text = tostring(AimRadius) end
	end)

	-- ===== مفتاح الإيم بوت (زي مفتاح المنصة): دوس على [ E ] وبعدين أي زرار تاني عشان تغيّره (Esc للإلغاء) =====
	EggsMap.AimKeyName = "E"
	local AimKeyListening = false

	local AimKeyBtn = Instance.new("TextButton")
	AimKeyBtn.Size = UDim2.new(0.17, 0, 0, 32)
	AimKeyBtn.Position = UDim2.new(0.27, 0, 0, 904)
	AimKeyBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	AimKeyBtn.BackgroundTransparency = 0.4
	AimKeyBtn.Text = "[ E ]"
	AimKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	AimKeyBtn.TextSize = 10
	AimKeyBtn.TextScaled = true
	AimKeyBtn.Font = Enum.Font.GothamBold
	AimKeyBtn.Parent = MainFrame

	local AimKeyCorner = Instance.new("UICorner")
	AimKeyCorner.CornerRadius = UDim.new(0, 6)
	AimKeyCorner.Parent = AimKeyBtn

	local AimKeyLimit = Instance.new("UITextSizeConstraint")
	AimKeyLimit.MaxTextSize = 10
	AimKeyLimit.MinTextSize = 6
	AimKeyLimit.Parent = AimKeyBtn

	function EggsMap.SetAimKey(name)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc or kc == Enum.KeyCode.Unknown then return false end
		EggsMap.AimKeyName = name
		AimKeyBtn.Text = "[ " .. name .. " ]"
		return true
	end

	AimKeyBtn.MouseButton1Click:Connect(function()
		AimKeyListening = true
		EggsMap.KeyListenUntil = tick() + 8
		AimKeyBtn.Text = "[ ... ]"
	end)

	table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
		-- وضع الاختيار: أول زرار كيبورد بتدوسه بيبقى مفتاح الإيم بوت
		if AimKeyListening then
			if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
				AimKeyListening = false
				EggsMap.KeyListenUntil = tick() + 0.15
				if input.KeyCode == Enum.KeyCode.Escape then
					EggsMap.SetAimKey(EggsMap.AimKeyName) -- إلغاء: نرجّع المفتاح القديم
				else
					EggsMap.SetAimKey(input.KeyCode.Name)
				end
			end
			return
		end
		if gameProcessed or tick() < (EggsMap.KeyListenUntil or 0) then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == EggsMap.AimKeyName then
			-- تشغيل/إيقاف الإيم بوت بالمفتاح
			local tg = EggsMap.Toggles and EggsMap.Toggles["Aimbot"]
			if tg then tg.set(not tg.get()) end
		end
	end))

	-- زرار "كل ضد كل": لو اللعبة FPS كل واحد ضد التاني وفحص الفريق مش مظبوط، فعّله وهيصوّب على الكل
	createSimpleToggle(944, "كل ضد كل (FFA) - ايم بوت", "Aimbot FFA Mode", function(enabled)
		AimFFAMode = enabled
		TeamState.t = 0
	end)
end

-- 16.85 مفتاح فتح/غلق القائمة (Y: 984) - دوس على الزر وبعدين أي زرار تاني عشان تغيّر المفتاح (الافتراضي LeftControl)
do
	EggsMap.MenuKeyName = "LeftControl"
	local MenuKeyListening = false

	local menuKeyBtn = Instance.new("TextButton")
	menuKeyBtn.Size = UDim2.new(0.9, 0, 0, 32)
	menuKeyBtn.Position = UDim2.new(0.05, 0, 0, 984)
	menuKeyBtn.BackgroundColor3 = Color3.fromRGB(18, 22, 32)
	menuKeyBtn.BackgroundTransparency = 0.4
	menuKeyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
	menuKeyBtn.TextSize = 11
	menuKeyBtn.Font = Enum.Font.GothamBold
	menuKeyBtn.TextTruncate = Enum.TextTruncate.AtEnd
	menuKeyBtn.Parent = MainFrame

	local menuKeyCorner = Instance.new("UICorner")
	menuKeyCorner.CornerRadius = UDim.new(0, 6)
	menuKeyCorner.Parent = menuKeyBtn

	local function refreshText()
		if MenuKeyListening then
			menuKeyBtn.Text = (CurrentLang == "AR") and "دوس أي زرار... (Esc للإلغاء)" or "Press any key... (Esc to cancel)"
		elseif CurrentLang == "AR" then
			menuKeyBtn.Text = "⌨️ مفتاح فتح/غلق القائمة: [ " .. EggsMap.MenuKeyName .. " ]"
		else
			menuKeyBtn.Text = "⌨️ Menu open/close key: [ " .. EggsMap.MenuKeyName .. " ]"
		end
	end
	refreshText()
	table.insert(UIUpdaters, refreshText)

	function EggsMap.SetMenuKey(name)
		local ok, kc = pcall(function() return Enum.KeyCode[name] end)
		if not ok or not kc or kc == Enum.KeyCode.Unknown then return false end
		EggsMap.MenuKeyName = name
		refreshText()
		return true
	end

	menuKeyBtn.MouseButton1Click:Connect(function()
		MenuKeyListening = true
		EggsMap.KeyListenUntil = tick() + 8
		refreshText()
	end)

	table.insert(Connections, UserInputService.InputBegan:Connect(function(input)
		if not MenuKeyListening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode ~= Enum.KeyCode.Unknown then
			MenuKeyListening = false
			EggsMap.KeyListenUntil = tick() + 0.15
			if input.KeyCode ~= Enum.KeyCode.Escape then
				EggsMap.SetMenuKey(input.KeyCode.Name)
			end
			refreshText()
		end
	end))
end

-- 18.5 🚨 كشف الهاكرز (ماب Steal a Brainrot) (Y: 824)
-- بيراقب حركة كل اللاعبين، ولو حد عمل حاجة مستحيلة (سرعة / طيران / تيليبورت / اختراق جدران)
-- بيتلوّن أحمر + كلمة "هاكر" فوق راسه + تنبيه ليك. بيتجاهل أدوات اللعبة الأصلية (Speed Coil / Flying Carpet / Quantum Cloner ...)
do
	local HD = {
		Enabled = false,
		Run = 0,
		states = {},
		marks = {},
		PlaceId = 109983668079237, -- Steal a Brainrot
	}

	-- ⚙️ إعدادات الحساسية (عدّل الأرقام لو طلعلك إنذار غلط أو مفيش إنذار)
	HD.CFG = {
		Interval = 0.25,          -- كل كام ثانية بنقيس
		SpawnGrace = 3,           -- ثواني بنتجاهل اللاعب بعد الرسبون
		ToolGrace = 5,            -- ثواني بنفضل نعتبر الأداة شغالة بعد ما يشيلها
		GroundSpeedNoTool = 36,   -- أقصى سرعة مشي طبيعية بدون أداة سرعة
		GroundSpeedWithTool = 85, -- أقصى سرعة مع Speed Coil / Coil Combo / Cloak
		SpeedSeconds = 1.5,       -- لازم السرعة تفضل عالية المدة دي
		GroundClearance = 14,     -- تحت الارتفاع ده بنعتبره على الأرض (لفحص السرعة)
		HoverClearance = 9,       -- فوق الارتفاع ده بنعتبره في الهوا
		HoverMaxVY = 4,           -- سرعة رأسية صغيرة = واقف في الهوا
		HoverSeconds = 2.0,
		RiseVY = 22,              -- صعود مستمر
		RiseSeconds = 1.6,
		AirSpeed = 70,            -- سرعة أفقية عالية في الهوا
		AirSeconds = 2.5,
		TeleportDist = 90,        -- نقلة أكبر من كده في 0.25 ثانية = تيليبورت
		TeleportStrikes = 2,
		TeleportWindow = 30,
		NoclipStrikes = 4,
		NoclipWindow = 6,
	}

	-- كلمات أسماء الأدوات الأصلية في اللعبة (بتمنع الإنذار الغلط)
	HD.ToolWords = {
		speed = {"coil", "cloak", "invis", "speed", "boost"},
		fly = {"carpet", "broom", "sleigh", "balloon", "web", "hook", "grapple", "rocket", "jet", "wing", "fly", "coil"},
		tp = {"clon", "cape", "swap", "body", "teleport"},
	}

	HD.ReasonText = {
		speed = {AR = "سرعة", EN = "Speed"},
		fly = {AR = "طيران", EN = "Fly"},
		teleport = {AR = "تيليبورت", EN = "Teleport"},
		noclip = {AR = "اختراق جدران", EN = "Noclip"},
	}

	local clock = time or os.clock

	function HD.newState()
		return {
			char = nil, lastPos = nil, lastT = 0, spawnT = 0,
			tool = {speed = -1e9, fly = -1e9, tp = -1e9},
			speedAcc = 0, hoverAcc = 0, riseAcc = 0, airAcc = 0,
			tpEv = {}, ncEv = {},
			reasons = {}, order = {}, flagged = false,
		}
	end

	function HD.zeroAcc(st)
		st.speedAcc, st.hoverAcc, st.riseAcc, st.airAcc = 0, 0, 0, 0
	end

	-- 🧠 قلب الكشف: بياخد قياسات الحركة ويرجّع أسباب الاشتباه (دالة نقية بتتجرّب لوحدها)
	-- s = {dt, horiz, vy, dist, clearance, wall}
	function HD.analyze(st, s, now)
		local C = HD.CFG
		local out = {}
		local dt = s.dt
		local function recent(kind) return (now - st.tool[kind]) <= C.ToolGrace end
		local hasSpeed, hasFly, hasTp = recent("speed"), recent("fly"), recent("tp")

		local function count(list, window)
			local n = 0
			for i = #list, 1, -1 do
				if now - list[i] > window then table.remove(list, i) else n = n + 1 end
			end
			return n
		end

		-- تيليبورت
		if s.dist >= C.TeleportDist then
			HD.zeroAcc(st)
			if not hasTp then st.tpEv[#st.tpEv + 1] = now end
			if count(st.tpEv, C.TeleportWindow) >= C.TeleportStrikes then out[#out + 1] = "teleport" end
			return out
		end
		if count(st.tpEv, C.TeleportWindow) >= C.TeleportStrikes then out[#out + 1] = "teleport" end

		local function bump(key, cond)
			if cond then st[key] = st[key] + dt else st[key] = math.max(0, st[key] - dt * 1.5) end
			return st[key]
		end

		local inAir = s.clearance > C.HoverClearance

		-- سرعة على الأرض
		local limit = hasSpeed and C.GroundSpeedWithTool or C.GroundSpeedNoTool
		if bump("speedAcc", s.clearance <= C.GroundClearance and s.horiz > limit) >= C.SpeedSeconds then
			out[#out + 1] = "speed"
		end
		-- وقوف ثابت في الهوا
		if bump("hoverAcc", inAir and (not hasFly) and math.abs(s.vy) < C.HoverMaxVY) >= C.HoverSeconds then
			out[#out + 1] = "fly"
		end
		-- صعود مستمر
		if bump("riseAcc", (not hasFly) and s.vy > C.RiseVY) >= C.RiseSeconds then
			out[#out + 1] = "fly"
		end
		-- سرعة عالية في الهوا
		if bump("airAcc", inAir and (not hasFly) and s.horiz > C.AirSpeed) >= C.AirSeconds then
			out[#out + 1] = "fly"
		end
		-- اختراق جدران
		if s.wall and not hasTp then st.ncEv[#st.ncEv + 1] = now end
		if count(st.ncEv, C.NoclipWindow) >= C.NoclipStrikes then out[#out + 1] = "noclip" end

		return out
	end

	function HD.notify(title, text, dur)
		pcall(function()
			StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = dur or 6})
		end)
	end

	function HD.reasonsString(st)
		local t = {}
		for _, r in ipairs(st.order) do
			t[#t + 1] = HD.ReasonText[r][CurrentLang] or HD.ReasonText[r].AR
		end
		return table.concat(t, " + ")
	end

	function HD.clearMark(plr)
		local m = HD.marks[plr]
		if m then
			pcall(function() if m.hl then m.hl:Destroy() end end)
			pcall(function() if m.gui then m.gui:Destroy() end end)
			HD.marks[plr] = nil
		end
	end

	-- 🔴 تلوين اللاعب بالأحمر + علامة "هاكر" فوق راسه (بتتجدد لوحدها بعد الرسبون)
	function HD.refreshMark(plr, st)
		local char = plr.Character
		if not char then return end
		local head = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
		if not head then return end
		local m = HD.marks[plr]
		if m and (m.char ~= char or not m.hl or not m.hl.Parent or not m.gui or not m.gui.Parent) then
			HD.clearMark(plr)
			m = nil
		end
		if not m then
			m = {char = char}
			local ok = pcall(function()
				local hl = Instance.new("Highlight")
				hl.Name = "Hacker_Flag"
				hl.Adornee = char
				hl.FillColor = Color3.fromRGB(255, 0, 0)
				hl.FillTransparency = 0.2
				hl.OutlineColor = Color3.fromRGB(255, 255, 255)
				hl.OutlineTransparency = 0
				hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				hl.Parent = char
				m.hl = hl

				local gui = Instance.new("BillboardGui")
				gui.Name = "Hacker_Tag"
				gui.Adornee = head
				gui.AlwaysOnTop = true
				gui.Size = UDim2.new(0, 200, 0, 50)
				gui.StudsOffset = Vector3.new(0, 3.4, 0)
				gui.Parent = head
				m.gui = gui

				local lbl = Instance.new("TextLabel")
				lbl.BackgroundTransparency = 1
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.Font = Enum.Font.GothamBlack
				lbl.TextSize = 16
				lbl.TextColor3 = Color3.fromRGB(255, 40, 40)
				lbl.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
				lbl.TextStrokeTransparency = 0
				lbl.Parent = gui
				m.lbl = lbl
			end)
			if not ok then
				pcall(function() if m.hl then m.hl:Destroy() end end)
				pcall(function() if m.gui then m.gui:Destroy() end end)
				return
			end
			HD.marks[plr] = m
		end
		m.pulse = not m.pulse
		pcall(function()
			m.hl.FillTransparency = m.pulse and 0.15 or 0.5
			local head1 = (CurrentLang == "AR") and "⚠️ هاكر! ⚠️" or "⚠️ HACKER! ⚠️"
			m.lbl.Text = head1 .. "\n" .. HD.reasonsString(st)
		end)
	end

	function HD.flag(plr, st, reason)
		if st.reasons[reason] then return end
		st.reasons[reason] = true
		st.order[#st.order + 1] = reason
		st.flagged = true
		HD.refreshMark(plr, st)
		local why = HD.reasonsString(st)
		local who = plr.DisplayName .. " (@" .. plr.Name .. ")"
		if CurrentLang == "AR" then
			HD.notify("🚨 تحذير: هاكر!", who .. " بيستخدم هاك! السبب: " .. why, 7)
		else
			HD.notify("🚨 Warning: Hacker!", who .. " is hacking! Reason: " .. why, 7)
		end
		warn("[Hacker Detector] " .. who .. " -> " .. why)
	end

	function HD.scanTools(st, char, now)
		for _, ch in ipairs(char:GetChildren()) do
			local n = string.lower(ch.Name)
			for kind, words in pairs(HD.ToolWords) do
				for _, w in ipairs(words) do
					if string.find(n, w, 1, true) then
						st.tool[kind] = now
						break
					end
				end
			end
		end
	end

	function HD.rayParams()
		local ignore = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p.Character then ignore[#ignore + 1] = p.Character end
		end
		local params = RaycastParams.new()
		params.FilterType = Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = ignore
		pcall(function() params.IgnoreWater = true end)
		pcall(function() params.RespectCanCollide = true end)
		return params
	end

	function HD.step(plr, now, params)
		local st = HD.states[plr]
		if not st then
			st = HD.newState()
			HD.states[plr] = st
		end
		local char = plr.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hrp) or hum.Health <= 0 then
			st.char = nil
			st.lastPos = nil
			return
		end
		local pos = hrp.Position
		if pos.X ~= pos.X or pos.Y ~= pos.Y or pos.Z ~= pos.Z then return end

		HD.scanTools(st, char, now)

		if st.char ~= char then -- حياة جديدة (دخول أو رسبون)
			st.char = char
			st.spawnT = now
			st.lastPos, st.lastT = pos, now
			HD.zeroAcc(st)
			st.tpEv, st.ncEv = {}, {}
			if st.flagged then HD.refreshMark(plr, st) end
			return
		end

		local lastPos, lastT = st.lastPos, st.lastT
		st.lastPos, st.lastT = pos, now
		if st.flagged then HD.refreshMark(plr, st) end

		local dt = now - lastT
		if dt <= 0 or dt > 1.2 then HD.zeroAcc(st) return end
		if now - st.spawnT < HD.CFG.SpawnGrace then return end
		if hum.Sit or hum.SeatPart or hum.PlatformStand then HD.zeroAcc(st) return end

		local delta = pos - lastPos
		local dist = delta.Magnitude
		local horiz = Vector3.new(delta.X, 0, delta.Z).Magnitude / dt
		local vy = delta.Y / dt

		-- الارتفاع عن الأرض
		local clearance = 250
		local g = Workspace:Raycast(pos, Vector3.new(0, -250, 0), params)
		if g then clearance = pos.Y - g.Position.Y end

		-- عدّى من جوه جدار؟
		local wall = false
		if dist >= 2 and dist < HD.CFG.TeleportDist then
			local r = Workspace:Raycast(lastPos, delta, params)
			if r and r.Instance and r.Instance.CanCollide then
				local sz = r.Instance.Size
				if sz.X + sz.Y + sz.Z > 6 then wall = true end
			end
		end

		local res = HD.analyze(st, {dt = dt, horiz = horiz, vy = vy, dist = dist, clearance = clearance, wall = wall}, now)
		for _, reason in ipairs(res) do
			HD.flag(plr, st, reason)
		end
	end

	function HD.stop()
		HD.Enabled = false
		HD.Run = HD.Run + 1
		if HD.RemConn then pcall(function() HD.RemConn:Disconnect() end) HD.RemConn = nil end
		for plr in pairs(HD.marks) do HD.clearMark(plr) end
		HD.marks = {}
		HD.states = {}
	end

	function HD.start()
		HD.stop()
		HD.Enabled = true
		local run = HD.Run
		HD.RemConn = Players.PlayerRemoving:Connect(function(plr)
			HD.clearMark(plr)
			HD.states[plr] = nil
		end)
		task.spawn(function()
			while HD.Enabled and HD.Run == run do
				local now = clock()
				local params = HD.rayParams()
				for _, plr in ipairs(Players:GetPlayers()) do
					if plr ~= LocalPlayer then
						pcall(HD.step, plr, now, params)
					end
				end
				task.wait(HD.CFG.Interval)
			end
		end)
	end

	function HD.isBrainrotMap()
		if game.PlaceId == HD.PlaceId then return true end
		local ok, info = pcall(function()
			return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
		end)
		if ok and type(info) == "table" and type(info.Name) == "string" then
			return string.find(string.lower(info.Name), "brainrot", 1, true) ~= nil
		end
		return false
	end

	-- نصوص العلامات تتحدث لما اللغة تتغير
	table.insert(UIUpdaters, function()
		for plr, st in pairs(HD.states) do
			if st.flagged then HD.refreshMark(plr, st) end
		end
	end)

	-- يتقفل تلقائي لما السكربت يتقفل (CleanScript)
	table.insert(Connections, {Disconnect = HD.stop})

	createSimpleToggle(824, "🚨 كشف الهاكرز (Steal a Brainrot)", "🚨 Hack Detector (Brainrot)", function(enabled)
		HD.stop()
		if not enabled then return end
		HD.start()
		task.spawn(function()
			if HD.isBrainrotMap() then
				if CurrentLang == "AR" then
					HD.notify("🚨 كشف الهاكرز شغّال", "بيراقب كل اللاعبين. أي هاكر هيتلوّن أحمر ويظهرلك تحذير.", 5)
				else
					HD.notify("🚨 Hack Detector ON", "Watching all players. Hackers turn red with a warning.", 5)
				end
			else
				if CurrentLang == "AR" then
					HD.notify("⚠️ انتباه", "الماب دي مش Steal a Brainrot، الكشف متظبط للماب دي وممكن يطلع إنذارات غلط.", 7)
				else
					HD.notify("⚠️ Notice", "This isn't Steal a Brainrot. Detection is tuned for that map and may give false alarms.", 7)
				end
			end
		end)
	end)

	EggsMap.HackerDetect = HD
end

-- 19. عرض FPS / Ping (Y: 744) + حفظ الإعدادات (Y: 784)
EggsMap.ShowStats = true
EggsMap.SettingsFile = "AdamScript_Settings.json"

do
	-- ===== لوحة FPS / Ping (تتحرك بالسحب وتظهر حتى لو الواجهة الرئيسية مخفية) =====
	local StatsFrame = Instance.new("Frame")
	StatsFrame.Name = "Adam_StatsFrame"
	StatsFrame.Size = UDim2.new(0, 150, 0, 26)
	StatsFrame.Position = UDim2.new(0.02, 0, 0.2, 62)
	StatsFrame.BackgroundColor3 = Color3.fromRGB(15, 20, 30)
	StatsFrame.BackgroundTransparency = 0.15
	StatsFrame.BorderSizePixel = 0
	StatsFrame.Active = true
	StatsFrame.Draggable = true
	StatsFrame.Visible = false
	StatsFrame.Parent = ScreenGui

	local StatsCorner = Instance.new("UICorner")
	StatsCorner.CornerRadius = UDim.new(0, 13)
	StatsCorner.Parent = StatsFrame

	local StatsStroke = Instance.new("UIStroke")
	StatsStroke.Thickness = 1.5
	StatsStroke.Color = CurrentThemeColor
	StatsStroke.Parent = StatsFrame

	local StatsScale = Instance.new("UIScale")
	StatsScale.Parent = StatsFrame

	local function newStatLabel(x)
		local l = Instance.new("TextLabel")
		l.Size = UDim2.new(0.5, 0, 1, 0)
		l.Position = UDim2.new(x, 0, 0, 0)
		l.BackgroundTransparency = 1
		l.TextColor3 = Color3.fromRGB(255, 255, 255)
		l.TextSize = 11
		l.Font = Enum.Font.GothamBold
		l.Text = "..."
		l.Parent = StatsFrame
		return l
	end
	local fpsLabel = newStatLabel(0)
	local pingLabel = newStatLabel(0.5)

	local GREEN, YELLOW, RED = Color3.fromRGB(0, 255, 140), Color3.fromRGB(255, 210, 60), Color3.fromRGB(255, 70, 70)
	local frames, last = 0, os.clock()
	table.insert(Connections, RunService.RenderStepped:Connect(function() frames = frames + 1 end))

	task.spawn(function()
		while ScreenGui and ScreenGui.Parent do
			task.wait(0.5)
			local now = os.clock()
			local fps = math.floor(frames / math.max(now - last, 0.001) + 0.5)
			frames, last = 0, now

			local ping = nil
			pcall(function()
				ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
			end)
			if not ping then
				pcall(function() ping = math.floor(LocalPlayer:GetNetworkPing() * 2000 + 0.5) end)
			end

			fpsLabel.Text = "FPS: " .. fps
			fpsLabel.TextColor3 = (fps >= 50) and GREEN or ((fps >= 30) and YELLOW or RED)
			pingLabel.Text = "PING: " .. (ping and (ping .. "ms") or "--")
			pingLabel.TextColor3 = (not ping) and Color3.fromRGB(200, 200, 200) or ((ping <= 80) and GREEN or ((ping <= 150) and YELLOW or RED))

			StatsStroke.Color = CurrentThemeColor
			StatsScale.Scale = EggsMap.IsMobile and 0.8 or 1
			StatsFrame.Visible = (EggsMap.ShowStats == true) and ToggleBtn.Visible
		end
	end)

	-- ===== أزرار اللوحة =====
	local function makePanelButton(posY)
		local b = Instance.new("TextButton")
		b.Size = UDim2.new(0.9, 0, 0, 32)
		b.Position = UDim2.new(0.05, 0, 0, posY)
		b.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
		b.BackgroundTransparency = EggsMap.BtnAlpha
		b.TextColor3 = Color3.fromRGB(255, 255, 255)
		b.TextSize = 10
		b.Font = Enum.Font.GothamSemibold
		b.Parent = MainFrame
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, 6)
		c.Parent = b
		return b
	end

	-- زر عرض FPS / Ping
	local StatsBtn = makePanelButton(744)
	local function updateStatsBtn()
		local lang = Translations[CurrentLang]
		local title = (CurrentLang == "AR") and "عرض FPS و Ping" or "Show FPS & Ping"
		StatsBtn.Text = title .. ": " .. (EggsMap.ShowStats and lang.ON or lang.OFF)
		StatsBtn.BackgroundColor3 = EggsMap.ShowStats and Color3.fromRGB(0, 180, 110) or Color3.fromRGB(180, 45, 45)
		StatsBtn.BackgroundTransparency = EggsMap.BtnAlpha
	end
	StatsBtn.MouseButton1Click:Connect(function()
		EggsMap.ShowStats = not EggsMap.ShowStats
		updateStatsBtn()
	end)
	table.insert(UIUpdaters, updateStatsBtn)
	updateStatsBtn()

	-- زر حفظ الإعدادات
	local SaveBtn = makePanelButton(784)
	local flashing = false
	local function updateSaveBtn()
		if flashing then return end
		SaveBtn.Text = (CurrentLang == "AR") and "💾 حفظ الإعدادات" or "💾 Save Settings"
		SaveBtn.BackgroundColor3 = Color3.fromRGB(30, 110, 190)
		SaveBtn.BackgroundTransparency = EggsMap.BtnAlpha
	end
	table.insert(UIUpdaters, updateSaveBtn)
	updateSaveBtn()

	SaveBtn.MouseButton1Click:Connect(function()
		local ok = EggsMap.SaveSettings()
		flashing = true
		if ok then
			SaveBtn.Text = (CurrentLang == "AR") and "✅ تم حفظ الإعدادات" or "✅ Settings saved"
			SaveBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 110)
		else
			SaveBtn.Text = (CurrentLang == "AR") and "⚠️ الـ executor ما يدعم الحفظ" or "⚠️ Executor can't save files"
			SaveBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
		end
		task.delay(1.6, function()
			flashing = false
			if SaveBtn.Parent then updateSaveBtn() end
		end)
	end)

	-- ===== حفظ / تحميل الإعدادات (لغة + لون + سرعات + عتبة السيرفرات + عرض FPS) =====
	function EggsMap.SaveSettings()
		if typeof(writefile) ~= "function" then return false end
		local c = CurrentThemeColor
		-- الأزرار المفعّلة دلوقتي (بتتفعّل تلقائياً عند التشغيل الجاي)
		local onToggles = {}
		for key, tg in pairs(EggsMap.Toggles or {}) do
			local okg, val = pcall(tg.get)
			if okg and val == true then onToggles[key] = true end
		end
		local data = {
			v = 1,
			lang = CurrentLang,
			theme = {math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)},
			walk = WalkSpeedVal,
			fly = FlySpeedVal,
			hop = HopThreshold,
			stats = EggsMap.ShowStats == true,
			platformKey = EggsMap.PlatformKeyName,
			aimRadius = EggsMap.AimRadius,
			aimKey = EggsMap.AimKeyName,
			menuKey = EggsMap.MenuKeyName,
			toggles = onToggles,
			rainbow = EggsMap.Rainbow == true,
		}
		return (pcall(function()
			writefile(EggsMap.SettingsFile, HttpService:JSONEncode(data))
		end))
	end

	function EggsMap.LoadSettings()
		if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then return end
		local ok, data = pcall(function()
			if not isfile(EggsMap.SettingsFile) then return nil end
			return HttpService:JSONDecode(readfile(EggsMap.SettingsFile))
		end)
		if not ok or type(data) ~= "table" then return end

		if type(data.walk) == "number" then
			WalkSpeedVal = math.clamp(math.floor(data.walk), 1, 500)
			SpeedInput.Text = tostring(WalkSpeedVal)
		end
		if type(data.fly) == "number" then
			FlySpeedVal = math.clamp(math.floor(data.fly), 1, 100)
			FlyInput.Text = tostring(FlySpeedVal)
		end
		if type(data.hop) == "number" then
			HopThreshold = math.clamp(math.floor(data.hop), 1, 50)
			ServerHopInput.Text = tostring(HopThreshold)
		end
		if type(data.stats) == "boolean" then EggsMap.ShowStats = data.stats end
		if type(data.platformKey) == "string" then EggsMap.SetPlatformKey(data.platformKey) end
		if type(data.aimRadius) == "number" then EggsMap.SetAimRadius(data.aimRadius) end
		if type(data.aimKey) == "string" and EggsMap.SetAimKey then EggsMap.SetAimKey(data.aimKey) end
		if type(data.menuKey) == "string" and EggsMap.SetMenuKey then EggsMap.SetMenuKey(data.menuKey) end
		if type(data.toggles) == "table" then
			task.spawn(function()
				-- نستنى تختار نوع الجهاز (كمبيوتر / هاتف) ويخلص الإنترو، وبعدها بس نفعّل الأزرار المحفوظة
				while SelectorGui and SelectorGui.Parent do task.wait(0.2) end
				local waitStart = tick()
				while not EggsMap.IntroDone and tick() - waitStart < 30 do task.wait(0.2) end
				task.wait(0.8) -- الواجهة والشخصية يجهزوا
				for key, on in pairs(data.toggles) do
					local tg = EggsMap.Toggles and EggsMap.Toggles[key]
					if on == true and tg then pcall(tg.set, true) end
				end
			end)
		end
		if type(data.theme) == "table" and type(data.theme[1]) == "number" and type(data.theme[2]) == "number" and type(data.theme[3]) == "number" then
			pcall(ApplyThemeColor, Color3.fromRGB(
				math.clamp(math.floor(data.theme[1]), 0, 255),
				math.clamp(math.floor(data.theme[2]), 0, 255),
				math.clamp(math.floor(data.theme[3]), 0, 255)))
		end
		if EggsMap.SetRainbow then EggsMap.SetRainbow(data.rainbow == true) end
		if (data.lang == "AR" or data.lang == "EN") and data.lang ~= CurrentLang then
			CurrentLang = data.lang
			EggsMap.ApplyLang() -- يحدّث كل النصوص + كل الأزرار
		else
			for _, updater in ipairs(UIUpdaters) do pcall(updater) end
		end
	end

end

-- 17. Region / Country Label (Y: 1024)
CountryLabelRef = Instance.new("TextLabel")
CountryLabelRef.Size = UDim2.new(0.9, 0, 0, 28)
CountryLabelRef.Position = UDim2.new(0.05, 0, 0, 1024)
CountryLabelRef.BackgroundTransparency = 1
CountryLabelRef.Text = Translations[CurrentLang].CountryLoading
CountryLabelRef.TextColor3 = Color3.fromRGB(0, 210, 255)
CountryLabelRef.TextSize = 10
CountryLabelRef.Font = Enum.Font.GothamBold
CountryLabelRef.TextXAlignment = Enum.TextXAlignment.Center
CountryLabelRef.Parent = MainFrame

task.spawn(function()
	local success, result = pcall(function()
		return HttpService:JSONDecode(game:HttpGet("http://ip-api.com/json/"))
	end)
	if success and result and result.countryCode then
		local code = result.countryCode
		local arName = CountryNamesAR[code] or code
		CountryLabelRef.Text = Translations[CurrentLang].Country .. arName .. " (" .. code .. ")"
		table.insert(UIUpdaters, function()
			CountryLabelRef.Text = Translations[CurrentLang].Country .. arName .. " (" .. code .. ")"
		end)
	else
		CountryLabelRef.Text = Translations[CurrentLang].CountryUnknown
	end
end)

-- 18. Footer Label (Y: 1060)
FooterLabelRef = Instance.new("TextLabel")
FooterLabelRef.Size = UDim2.new(0.9, 0, 0, 24)
FooterLabelRef.Position = UDim2.new(0.05, 0, 0, 1060)
FooterLabelRef.BackgroundTransparency = EggsMap.BtnAlpha
FooterLabelRef.Text = Translations[CurrentLang].Footer
FooterLabelRef.TextColor3 = Color3.fromRGB(130, 140, 160)
FooterLabelRef.TextSize = 9
FooterLabelRef.Font = Enum.Font.Gotham
FooterLabelRef.TextXAlignment = Enum.TextXAlignment.Center
FooterLabelRef.Parent = MainFrame

-- تحميل الإعدادات المحفوظة تلقائياً (بعد ما كل عناصر الواجهة تكون اتبنت)
pcall(EggsMap.LoadSettings)

table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed or tick() < (EggsMap.KeyListenUntil or 0) then return end
	if input.KeyCode.Name == (EggsMap.MenuKeyName or "LeftControl") then
		MainFrame.Visible = not MainFrame.Visible
	end
end))

-- حلقة الترجمة: تراقب واجهات (ماب سرقت البيض) و(فريق) وتترجمها حسب اللغة المختارة
task.spawn(function()
	while ScreenGui and ScreenGui.Parent do
		if EggsMap.Active or MvsActiveState then
			pcall(EggsMap.Sweep)
		end
		local age = os.clock() - math.max(EggsMap.MvsStart or 0, EggsMap.EggStart or 0)
		task.wait(age < 10 and 0.5 or 2)
	end
end)

-- ========================================================
-- ✨ التصميم الأسطوري للواجهة الداخلية (نفس لغة تصميم الزر الخارجي ADAM)
--    تدرّج كحلي + مذنّب بيلف على الحافة + هالة نابضة + إطار داخلي رفيع
--    + لمعة + نجوم + تفاعل على كل زر + تمرير (Scroll) وتناسب مع حجم الشاشة.
--    كلها داخل pcall: لو فشل أي تأثير الواجهة بتفضل شغالة عادي.
-- ========================================================
pcall(function()
	local TweenService = game:GetService("TweenService")
	local WHITE = Color3.fromRGB(255, 255, 255)
	local NAVY_TOP = Color3.fromRGB(38, 44, 74)
	local NAVY_BOTTOM = Color3.fromRGB(8, 10, 18)

	local function tween(obj, t, props, style, dir)
		local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
		tw:Play()
		return tw
	end
	local function loop(obj, t, props, style, dir, reverses)
		local tw = TweenService:Create(obj, TweenInfo.new(t, style or Enum.EasingStyle.Linear, dir or Enum.EasingDirection.In, -1, reverses or false), props)
		tw:Play()
		return tw
	end
	local function corner(obj, r)
		local c = obj:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
		c.CornerRadius = UDim.new(0, r)
		c.Parent = obj
		return c
	end
	local function strokeOf(obj, thick, color, transp)
		local s = Instance.new("UIStroke")
		s.Thickness = thick
		s.Color = color
		s.Transparency = transp or 0
		s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		s.Parent = obj
		return s
	end
	local function shineGradient(parent)
		local g = Instance.new("UIGradient")
		g.Rotation = 25
		g.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.42, 1),
			NumberSequenceKeypoint.new(0.5, 0.55),
			NumberSequenceKeypoint.new(0.58, 1),
			NumberSequenceKeypoint.new(1, 1),
		})
		g.Offset = Vector2.new(-1, 0)
		g.Parent = parent
		return g
	end

	-- ===== 1) تبويبات (Tabs) + تمرير: الواجهة بقت قصيرة وتناسب الهاتف والكمبيوتر =====
	local TAB_ORDER = {
		{64, 104, 144, 184, 224, 344},       -- 🏃 الحركة
		{264, 304, 704, 864, 904, 944, 984, 744, 824},                 -- 👁 الرؤية
		{464, 504, 544},                      -- 🧭 التنقل
		{424, 384, 664, 584, 624, 784},       -- 🚀 المزيد
	}
	local TAB_NAMES = {
		AR = {"🏃 الحركة", "👁 الرؤية", "🧭 التنقل", "🚀 المزيد"},
		EN = {"🏃 Move", "👁 Visual", "🧭 Travel", "🚀 More"},
	}
	local TABS_TOP, LIST_TOP, ROW_H = 60, 100, 42
	local bottomH = 66

	local skip = {}
	skip[TitleFrame] = true
	if ServerHopFrame then skip[ServerHopFrame] = true end
	if UpdatesFrame then skip[UpdatesFrame] = true end
	if ThemeFrame then skip[ThemeFrame] = true end

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = "AdamScroll"
	scroll.BackgroundTransparency = 1
	scroll.BorderSizePixel = 0
	scroll.Size = UDim2.new(1, 0, 1, -(LIST_TOP + bottomH))
	scroll.Position = UDim2.new(0, 0, 0, LIST_TOP)
	scroll.Active = true
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.ScrollBarThickness = 3
	scroll.ScrollBarImageColor3 = CurrentThemeColor
	scroll.ScrollBarImageTransparency = 0.2
	scroll.ElasticBehavior = Enum.ElasticBehavior.Never
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.ZIndex = 1
	scroll.Parent = MainFrame

	local refreshTabs = function() end
	local tabs, finalPos, origPos, origVisible, moved, footers, byY, listPos = {}, {}, {}, {}, {}, {}, {}, {}
	local maxRows = 0

	for _, ch in ipairs(MainFrame:GetChildren()) do
		if ch:IsA("GuiObject") and ch ~= scroll and not skip[ch] and ch.Position.Y.Scale == 0 then
			local y = ch.Position.Y.Offset
			if y >= 1010 then
				table.insert(footers, ch)
			elseif y >= 60 then
				byY[y] = byY[y] or {}
				table.insert(byY[y], ch)
			end
		end
	end

	local layoutOk = pcall(function()
		for t, ys in ipairs(TAB_ORDER) do
			tabs[t] = {}
			for _, y in ipairs(ys) do
				if byY[y] then
					table.insert(tabs[t], byY[y])
					byY[y] = nil
				end
			end
		end
		-- أي صف جديد ما معروف مكانه بيروح تبويب "المزيد"
		local extra = {}
		for y in pairs(byY) do table.insert(extra, y) end
		table.sort(extra)
		for _, y in ipairs(extra) do table.insert(tabs[#TAB_ORDER], byY[y]) end

		for _, lines in ipairs(tabs) do
			if #lines > maxRows then maxRows = #lines end
			for k, objs in ipairs(lines) do
				local newY = 6 + (k - 1) * ROW_H
				for _, o in ipairs(objs) do
					local p = o.Position
					origPos[o] = p
					origVisible[o] = o.Visible
					listPos[o] = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset - 54)
					local np = UDim2.new(p.X.Scale, p.X.Offset, 0, newY)
					finalPos[o] = np
					o.Position = np
					o.Parent = scroll
					table.insert(moved, o)
				end
			end
		end

		-- التذييل (الموقع + الحقوق) ثابت تحت الواجهة
		table.sort(footers, function(a, b) return a.Position.Y.Offset < b.Position.Y.Offset end)
		local off = 8
		for i = #footers, 1, -1 do
			local f = footers[i]
			local p = f.Position
			origPos[f] = p
			origVisible[f] = f.Visible
			listPos[f] = UDim2.new(p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset - 54)
			off = off + f.Size.Y.Offset
			f.Position = UDim2.new(p.X.Scale, p.X.Offset, 1, -off)
			finalPos[f] = f.Position
			off = off + 2
		end
		bottomH = off + 6
	end)

	if not layoutOk or #moved == 0 then
		-- لو حصل أي مشكلة نرجّع كل شي مكانه زي الأصل
		for o, p in pairs(origPos) do
			pcall(function()
				o.Parent = MainFrame
				o.Position = p
			end)
		end
		for o, v in pairs(origVisible) do pcall(function() o.Visible = v end) end
		scroll:Destroy()
		scroll = nil
	end

	local tabsContentH = maxRows * ROW_H + 8
	local listContentH = 0
	for o, lp in pairs(listPos) do
		local bottom = lp.Y.Offset + o.Size.Y.Offset
		if bottom > listContentH then listContentH = bottom end
	end
	listContentH = listContentH + 14
	local contentH = tabsContentH
	local fullH = LIST_TOP + tabsContentH + bottomH
	if not scroll then fullH = MainFrame.Size.Y.Offset end
	local layoutMode = nil
	local tabBar = nil
	local showTabFn = function() end

	local fit = Instance.new("UIScale")
	fit.Name = "AdamFit"
	fit.Parent = MainFrame
	local baseScale = 1

	local function relayout()
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		local w = math.max(MainFrame.Size.X.Offset, 1)
		if layoutMode == "list" then
			baseScale = math.clamp((vp.Y - 40) / 700, 0.72, 1)
		else
			baseScale = math.clamp(math.min(1, (vp.Y - 60) / fullH, (vp.X - 24) / (w + 20)), 0.6, 1)
		end
		fit.Scale = baseScale
		if scroll then
			scroll.CanvasSize = UDim2.new(0, 0, 0, contentH)
			local margin = (layoutMode == "list") and 70 or 60
			local minH = (layoutMode == "list") and 320 or 300
			local target = math.min(fullH, math.max(minH, math.floor((vp.Y - margin) / baseScale)))
			if MainFrame.Size.Y.Offset ~= target then
				MainFrame.Size = UDim2.new(MainFrame.Size.X.Scale, MainFrame.Size.X.Offset, 0, target)
			end
		end
	end

	-- الوضعين: "tabs" = الهاتف (تبويبات قصيرة) / "list" = الكمبيوتر (القائمة الكاملة زي الشكل السابق)
	local function setMode(mode)
		if not scroll or mode == layoutMode then return end
		layoutMode = mode
		if mode == "tabs" then
			scroll.Position = UDim2.new(0, 0, 0, LIST_TOP)
			scroll.Size = UDim2.new(1, 0, 1, -(LIST_TOP + bottomH))
			for _, o in ipairs(moved) do
				o.Position = finalPos[o]
				o.Parent = scroll
			end
			for _, f in ipairs(footers) do
				f.Position = finalPos[f]
				f.Parent = MainFrame
				f.Visible = origVisible[f]
			end
			contentH = tabsContentH
			fullH = LIST_TOP + tabsContentH + bottomH
			if tabBar then tabBar.Visible = true end
			showTabFn(1, false)
		else
			if tabBar then tabBar.Visible = false end
			scroll.Position = UDim2.new(0, 0, 0, 54)
			scroll.Size = UDim2.new(1, 0, 1, -54)
			for o, lp in pairs(listPos) do
				o.Position = lp
				o.Parent = scroll
				o.Visible = origVisible[o]
			end
			contentH = listContentH
			fullH = listContentH + 54
		end
		relayout()
	end
	EggsMap.ApplyLayoutMode = function()
		setMode(EggsMap.IsMobile and "tabs" or "list")
	end

	relayout()
	table.insert(Connections, MainFrame:GetPropertyChangedSignal("Size"):Connect(relayout))
	if Workspace.CurrentCamera then
		table.insert(Connections, Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(relayout))
	end

	-- ===== 2) الخلفية: نفس تدرّج وزوايا الزر الخارجي =====
	MainFrame.BackgroundColor3 = WHITE
	MainFrame.BackgroundTransparency = 0.02
	local glass = Instance.new("UIGradient")
	glass.Name = "AdamGlass"
	glass.Rotation = 90
	glass.Color = ColorSequence.new(NAVY_TOP, NAVY_BOTTOM)
	glass.Parent = MainFrame
	MainCorner.CornerRadius = UDim.new(0, 18)
	TitleCorner.CornerRadius = UDim.new(0, 18)

	-- الحافة: مذنّب مضيء بيلف (نفس حركة الزر الخارجي)
	MainStroke.Thickness = 2.5
	GradientStroke.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.3, 0.1),
		NumberSequenceKeypoint.new(0.55, 0.8),
		NumberSequenceKeypoint.new(0.9, 0.8),
		NumberSequenceKeypoint.new(1, 0),
	})
	loop(GradientStroke, 4.5, {Rotation = 360})

	-- هالات مضيئة نابضة حوالين الواجهة
	local halos = {}
	local function halo(host, r, grow, thick, base)
		local f = Instance.new("Frame")
		f.Name = "AdamHalo"
		f.AnchorPoint = Vector2.new(0.5, 0.5)
		f.Position = UDim2.new(0.5, 0, 0.5, 0)
		f.Size = UDim2.new(1, grow, 1, grow)
		f.BackgroundTransparency = 1
		f.Active = false
		corner(f, r + math.floor(grow / 2))
		local s = strokeOf(f, thick, CurrentThemeColor, base)
		f.Parent = host
		loop(s, 1.3, {Transparency = base - 0.12}, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, true)
		table.insert(halos, s)
	end
	halo(MainFrame, 18, 10, 8, 0.88)
	halo(MainFrame, 18, 22, 12, 0.94)

	-- إطار داخلي رفيع
	local rim = Instance.new("Frame")
	rim.Name = "AdamRim"
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.new(0.5, 0, 0.5, 0)
	rim.Size = UDim2.new(1, -8, 1, -8)
	rim.BackgroundTransparency = 1
	rim.Active = false
	corner(rim, 14)
	local rimStroke = strokeOf(rim, 1, CurrentThemeColor, 0.7)
	rim.Parent = MainFrame

	-- خط مضيء تحت الشريط العلوي
	local accentLine = Instance.new("Frame")
	accentLine.Name = "AdamAccentLine"
	accentLine.AnchorPoint = Vector2.new(0.5, 0)
	accentLine.Position = UDim2.new(0.5, 0, 0, 54)
	accentLine.Size = UDim2.new(0.92, 0, 0, 2)
	accentLine.BackgroundColor3 = CurrentThemeColor
	accentLine.BorderSizePixel = 0
	accentLine.ZIndex = 2
	accentLine.Parent = MainFrame
	local lineFade = Instance.new("UIGradient")
	lineFade.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})
	lineFade.Parent = accentLine

	-- ===== 3) الشريط العلوي: عنوان بتدرّج لوني متحرك + لمعة بتعدّي (زي كلمة ADAM في الزر) =====
	local titleGrad = Instance.new("UIGradient")
	titleGrad.Offset = Vector2.new(-1, 0)
	titleGrad.Parent = TitleLabel
	loop(titleGrad, 2.2, {Offset = Vector2.new(1, 0)})
	TitleLabel.TextColor3 = WHITE

	local hShine = Instance.new("Frame")
	hShine.Name = "AdamShine"
	hShine.Size = UDim2.new(1, 0, 1, 0)
	hShine.BackgroundColor3 = WHITE
	hShine.BorderSizePixel = 0
	hShine.Active = false
	hShine.ZIndex = 2
	corner(hShine, 18)
	local hShineGrad = shineGradient(hShine)
	hShine.Parent = TitleFrame
	task.spawn(function()
		task.wait(1.5)
		while ScreenGui and ScreenGui.Parent do
			hShineGrad.Offset = Vector2.new(-1, 0)
			tween(hShineGrad, 0.9, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			task.wait(4)
		end
	end)

	-- نجوم بتلمع على أركان الواجهة
	local sparks = {}
	for _, p in ipairs({
		UDim2.new(0, -6, 0, -8), UDim2.new(1, -8, 0, -10),
		UDim2.new(0, -6, 1, -8), UDim2.new(1, -8, 1, -6),
	}) do
		local s = Instance.new("TextLabel")
		s.Name = "AdamSpark"
		s.Size = UDim2.new(0, 14, 0, 14)
		s.Position = p
		s.BackgroundTransparency = 1
		s.Text = "✦"
		s.TextSize = 13
		s.Font = Enum.Font.GothamBold
		s.TextColor3 = WHITE
		s.TextTransparency = 1
		s.ZIndex = 11
		s.Parent = MainFrame
		table.insert(sparks, s)
		task.spawn(function()
			task.wait(math.random() * 2)
			while ScreenGui and ScreenGui.Parent do
				tween(s, 0.35, {TextTransparency = 0, Rotation = 45})
				task.wait(0.4)
				tween(s, 0.5, {TextTransparency = 1, Rotation = 90})
				task.wait(1 + math.random() * 2.5)
				s.Rotation = 0
			end
		end)
	end

	-- ===== 4) الأزرار وخانات الكتابة: نفس الإطار الرفيع + لمعة عند المرور + نبضة عند الضغط =====
	local styled = setmetatable({}, {__mode = "k"})
	local themed = {}

	local function styleButton(b)
		if styled[b] then return end
		styled[b] = true
		local isHeader = (b == CloseUIBtn or b == LangBtnRef)
		local baseTextSize = b.TextSize
		corner(b, isHeader and 8 or 12)
		local shG = nil
		if not isHeader then
			b.AutoButtonColor = false
			b.TextScaled = true
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = baseTextSize + 3
			limit.MinTextSize = 7
			limit.Parent = b
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 8)
			pad.PaddingRight = UDim.new(0, 8)
			pad.PaddingTop = UDim.new(0, 3)
			pad.PaddingBottom = UDim.new(0, 3)
			pad.Parent = b
			local sheen = Instance.new("UIGradient")
			sheen.Rotation = 90
			sheen.Color = ColorSequence.new(WHITE, Color3.fromRGB(214, 214, 224))
			sheen.Parent = b
			-- لمعة بتعدّي على الزر عند المرور عليه
			local sh = Instance.new("Frame")
			sh.Name = "AdamShine"
			sh.Position = UDim2.new(0, -8, 0, -3)
			sh.Size = UDim2.new(1, 16, 1, 6)
			sh.BackgroundColor3 = WHITE
			sh.BorderSizePixel = 0
			sh.Active = false
			sh.ZIndex = 5
			corner(sh, 12)
			shG = shineGradient(sh)
			sh.Parent = b
		end
		local st = strokeOf(b, 1, CurrentThemeColor, 0.78)
		st.Name = "AdamBtnStroke"
		table.insert(themed, st)
		local press = Instance.new("UIScale")
		press.Name = "AdamPress"
		press.Parent = b
		local hovered = false
		b.MouseEnter:Connect(function()
			hovered = true
			tween(st, 0.15, {Transparency = 0.1, Thickness = 1.6})
			if shG then
				shG.Offset = Vector2.new(-1, 0)
				tween(shG, 0.55, {Offset = Vector2.new(1, 0)}, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
			end
		end)
		b.MouseLeave:Connect(function()
			hovered = false
			tween(st, 0.2, {Transparency = 0.78, Thickness = 1})
			tween(press, 0.12, {Scale = 1})
		end)
		b.MouseButton1Down:Connect(function()
			tween(press, 0.08, {Scale = 0.95})
		end)
		b.MouseButton1Up:Connect(function()
			tween(press, 0.18, {Scale = 1}, Enum.EasingStyle.Back)
		end)
		b.MouseButton1Click:Connect(function()
			st.Thickness = 3.2
			st.Transparency = 0
			tween(st, 0.4, {Thickness = hovered and 1.6 or 1, Transparency = hovered and 0.1 or 0.78})
		end)
	end

	local function styleInput(tb)
		if styled[tb] then return end
		styled[tb] = true
		corner(tb, 12)
		tb.PlaceholderColor3 = Color3.fromRGB(125, 135, 160)
		local st = strokeOf(tb, 1, CurrentThemeColor, 0.6)
		table.insert(themed, st)
		tb.Focused:Connect(function()
			tween(st, 0.15, {Thickness = 1.8, Transparency = 0})
		end)
		tb.FocusLost:Connect(function()
			tween(st, 0.2, {Thickness = 1, Transparency = 0.6})
		end)
	end

	for _, d in ipairs(MainFrame:GetDescendants()) do
		if d:IsA("TextButton") then
			pcall(styleButton, d)
		elseif d:IsA("TextBox") then
			pcall(styleInput, d)
		end
	end

	-- ارتفاع الصفوف 36 بدل 32 علشان الخط الكبير
	for _, ch in ipairs(MainFrame:GetChildren()) do
		if ch:IsA("GuiObject") and ch.Size.Y.Scale == 0 and ch.Size.Y.Offset == 32 then
			ch.Size = UDim2.new(ch.Size.X.Scale, ch.Size.X.Offset, 0, 36)
		end
	end

	-- ===== شريط التبويبات (بعد ما الأزرار اتنسّقت) =====
	if scroll then
		local TAB_IDLE = Color3.fromRGB(22, 28, 48)
		local TAB_TEXT = Color3.fromRGB(185, 195, 220)
		tabBar = Instance.new("Frame")
		tabBar.Name = "AdamTabs"
		tabBar.BackgroundTransparency = 1
		tabBar.Position = UDim2.new(0, 0, 0, TABS_TOP)
		tabBar.Size = UDim2.new(1, 0, 0, 34)
		tabBar.ZIndex = 2
		tabBar.Parent = MainFrame

		local tabBtns, tabStrokes = {}, {}
		local activeTab = 1
		local lastKey = nil

		refreshTabs = function(force)
			local c = CurrentThemeColor
			local lang = (CurrentLang == "EN") and "EN" or "AR"
			local key = lang .. "|" .. activeTab .. "|" .. tostring(c)
			if key == lastKey and not force then return end
			lastKey = key
			for i, b in ipairs(tabBtns) do
				local on = (i == activeTab)
				b.Text = TAB_NAMES[lang][i]
				tween(b, 0.18, {
					BackgroundColor3 = on and c or TAB_IDLE,
					BackgroundTransparency = on and 0.05 or 0.25,
					TextColor3 = on and WHITE or TAB_TEXT,
				})
				tabStrokes[i].Color = c
				tween(tabStrokes[i], 0.18, {Transparency = on and 0.2 or 0.8})
			end
		end

		local function showTab(t, animate)
			activeTab = t
			scroll.CanvasPosition = Vector2.new(0, 0)
			for ti, lines in ipairs(tabs) do
				for k, objs in ipairs(lines) do
					for _, o in ipairs(objs) do
						if ti == t then
							local fp = finalPos[o]
							if animate then
								o.Position = UDim2.new(fp.X.Scale, fp.X.Offset, fp.Y.Scale, fp.Y.Offset + 12)
								task.delay((k - 1) * 0.03, function()
									if activeTab == t then tween(o, 0.22, {Position = fp}, Enum.EasingStyle.Back) end
								end)
							else
								o.Position = fp
							end
							o.Visible = origVisible[o]
						else
							o.Visible = false
						end
					end
				end
			end
			refreshTabs()
		end

		local n = #TAB_ORDER
		local gap = 0.02
		local w = (0.92 - gap * (n - 1)) / n
		for i = 1, n do
			local b = Instance.new("TextButton")
			b.Name = "AdamTab" .. i
			b.AutoButtonColor = false
			b.Size = UDim2.new(w, 0, 1, 0)
			b.Position = UDim2.new(0.04 + (i - 1) * (w + gap), 0, 0, 0)
			b.BackgroundColor3 = TAB_IDLE
			b.BackgroundTransparency = 0.25
			b.Font = Enum.Font.GothamBold
			b.TextSize = 11
			b.TextColor3 = TAB_TEXT
			b.TextScaled = true
			b.Text = TAB_NAMES.AR[i]
			corner(b, 12)
			local lim = Instance.new("UITextSizeConstraint")
			lim.MaxTextSize = 12
			lim.MinTextSize = 7
			lim.Parent = b
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 4)
			pad.PaddingRight = UDim.new(0, 4)
			pad.Parent = b
			local st = strokeOf(b, 1, CurrentThemeColor, 0.8)
			local press = Instance.new("UIScale")
			press.Parent = b
			b.MouseButton1Down:Connect(function() tween(press, 0.08, {Scale = 0.94}) end)
			b.MouseButton1Up:Connect(function() tween(press, 0.18, {Scale = 1}, Enum.EasingStyle.Back) end)
			b.MouseLeave:Connect(function() tween(press, 0.12, {Scale = 1}) end)
			b.MouseButton1Click:Connect(function()
				if activeTab ~= i then showTab(i, true) end
			end)
			b.Parent = tabBar
			tabBtns[i] = b
			tabStrokes[i] = st
		end
		showTabFn = showTab
		refreshTabs(true)
	end
	setMode(EggsMap.IsMobile and "tabs" or "list")

	-- ===== شاشة اختيار الجهاز: نفس الشكل الجديد =====
	pcall(function()
		if not (SelectorGui and SelectorGui.Parent) then return end
		local cam = Workspace.CurrentCamera
		local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
		SelectorGui.Size = UDim2.new(0, 340, 0, 214)
		SelectorGui.Position = UDim2.new(0.5, -170, 0.5, -107)
		SelectorGui.BackgroundColor3 = WHITE
		local sg = Instance.new("UIGradient")
		sg.Name = "AdamGlass"
		sg.Rotation = 90
		sg.Color = ColorSequence.new(NAVY_TOP, NAVY_BOTTOM)
		sg.Parent = SelectorGui
		SelectorCorner.CornerRadius = UDim.new(0, 18)
		SelectorStroke.Thickness = 2.5
		local selComet = Instance.new("UIGradient")
		selComet.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(0.3, 0.1),
			NumberSequenceKeypoint.new(0.55, 0.8),
			NumberSequenceKeypoint.new(0.9, 0.8),
			NumberSequenceKeypoint.new(1, 0),
		})
		selComet.Parent = SelectorStroke
		loop(selComet, 4.5, {Rotation = 360})
		halo(SelectorGui, 18, 10, 8, 0.88)
		halo(SelectorGui, 18, 22, 12, 0.94)

		SelectorTitle.Text = "اختر نوع جهازك  •  Choose your device"
		SelectorTitle.Size = UDim2.new(0.9, 0, 0, 50)
		SelectorTitle.Position = UDim2.new(0.05, 0, 0, 4)
		SelectorTitle.TextScaled = true
		local tl = Instance.new("UITextSizeConstraint")
		tl.MaxTextSize = 15
		tl.MinTextSize = 8
		tl.Parent = SelectorTitle

		PCBtn.Text = "💻  كمبيوتر  •  PC"
		MobileBtn.Text = "📱  هاتف  •  Mobile"
		PCBtn.Position = UDim2.new(0.075, 0, 0, 62)
		MobileBtn.Position = UDim2.new(0.075, 0, 0, 122)
		PCBtn.Size = UDim2.new(0.85, 0, 0, 46)
		MobileBtn.Size = UDim2.new(0.85, 0, 0, 46)
		styleButton(PCBtn)
		styleButton(MobileBtn)

		local selScale = Instance.new("UIScale")
		selScale.Scale = math.clamp(math.min(1, (vp.X - 24) / 360, (vp.Y - 24) / 236), 0.55, 1)
		selScale.Parent = SelectorGui
	end)

	-- عنوان الواجهة: يتصغّر تلقائياً لو النص طويل بدل ما ينقطع
	pcall(function()
		TitleLabel.TextScaled = true
		local tl = Instance.new("UITextSizeConstraint")
		tl.MaxTextSize = 14
		tl.MinTextSize = 8
		tl.Parent = TitleLabel
	end)

	-- ✅ ضمان إن زر الإغلاق (X) وزر اللغة والعنوان ظاهرين فوق كل شي
	pcall(function()
		CloseUIBtn.Visible = true
		CloseUIBtn.Text = "X"
		CloseUIBtn.ZIndex = 10
		LangBtnRef.Visible = true
		LangBtnRef.ZIndex = 10
		TitleLabel.ZIndex = 10
	end)

	-- ===== 5) اللوحات الجانبية (السيرفرات / الألوان / الدليل): نفس الشكل =====
	for _, f in ipairs({ServerHopFrame, ThemeFrame}) do
		if f then
			pcall(function()
				f.BackgroundColor3 = WHITE
				local g = Instance.new("UIGradient")
				g.Name = "AdamGlass"
				g.Rotation = 90
				g.Color = ColorSequence.new(NAVY_TOP, NAVY_BOTTOM)
				g.Parent = f
				corner(f, 18)
				halo(f, 18, 10, 8, 0.9)
			end)
		end
	end

	-- ===== 6) أنيميشن الظهور + مزامنة كل الألوان مع لون الثيم =====
	table.insert(Connections, MainFrame:GetPropertyChangedSignal("Visible"):Connect(function()
		if MainFrame.Visible then
			fit.Scale = baseScale * 0.9
			tween(fit, 0.25, {Scale = baseScale}, Enum.EasingStyle.Back)
		end
	end))

	task.spawn(function()
		while ScreenGui and ScreenGui.Parent do
			local c = CurrentThemeColor
			local soft = c:Lerp(WHITE, 0.55)
			pcall(function()
				accentLine.BackgroundColor3 = c
				rimStroke.Color = c
				if scroll then scroll.ScrollBarImageColor3 = c end
				refreshTabs()
				for _, s in ipairs(halos) do s.Color = c end
				for _, s in ipairs(sparks) do s.TextColor3 = soft end
				for _, s in ipairs(themed) do s.Color = c end
				titleGrad.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, WHITE),
					ColorSequenceKeypoint.new(0.5, soft),
					ColorSequenceKeypoint.new(1, WHITE),
				})
			end)
			task.wait(EggsMap.Rainbow and 0.1 or 0.25)
		end
	end)
end)

-- 🔠 خط موحد لكل الأزرار (نفس حجم زر "كل ما يخص السكربت")
;(function()
	local BUTTON_TEXT = 16
	for _, b in ipairs(MainFrame:GetDescendants()) do
		if b:IsA("TextButton") then
			for _, c in ipairs(b:GetChildren()) do
				if c:IsA("UITextSizeConstraint") then
					c:Destroy()
				elseif c:IsA("UIPadding") then
					c.PaddingLeft, c.PaddingRight = UDim.new(0, 4), UDim.new(0, 4)
					c.PaddingTop, c.PaddingBottom = UDim.new(0, 1), UDim.new(0, 1)
				elseif c:IsA("TextLabel") and b.Name == "AdamRainbow" then
					c.TextSize = BUTTON_TEXT
				end
			end
			b.TextSize = BUTTON_TEXT
			b.TextScaled = true -- بيصغر بس لو الكلام مش هيدخل الزر
			local limit = Instance.new("UITextSizeConstraint")
			limit.MaxTextSize = BUTTON_TEXT
			limit.MinTextSize = 7
			limit.Parent = b
		end
	end
end)()

-- ========================================================
-- 🥚 السكربت الثالث (ماب سرقت البيض) - مدمج هنا وبيشتغل من الزر
-- ========================================================
EggsMap.Source = [==[
-- This file was protected using Luraph Obfuscator v15.1 [https://lura.ph/]
return loadstring(buffer.tostring(game:GetService'EncodingService':DecompressBuffer(buffer.fromstring(base64.decode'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'),Enum.CompressionAlgorithm.Zstd)))(...)
]==]

-- ========================================================
-- 👥 سكربت الفريق - مدمج هنا وبيشتغل من زر "فريق"
-- ========================================================
EggsMap.TeamSource = [==[
return(function(...)local D={"\102\098\075\070\111\122\061\061","\117\049\082\054\102\112\118\065\086\117\108\061";"\087\116\051\069\049\116\077\061";"\087\108\061\061";"\053\112\056\088\068\081\097\061","\053\048\077\100\079\072\117\107\055\108\077\122\054\086\118\108\073\105\110\081\104\108\061\061","\070\066\104\082\057\101\052\061","\121\048\077\109\089\055\079\069\053\067\081\061";"\043\071\111\071\065\119\072\076\104\085\104\120\070\098\103\078\050\106\047\079\050\079\061\061","\072\086\050\081\049\088\050\081\111\110\100\055\111\057\065\121";"\068\050\074\057\097\087\068\085\050\107\075\052\077\083\070\052\049\122\061\061";"\073\066\069\087";"\068\116\070\065\076\079\061\061","\111\080\121\081\102\097\061\061","\070\098\072\105\098\122\061\061";"\050\078\107\072\111\097\061\061","\050\119\101\083\105\106\072\061";"\100\049\109\121\090\103\085\118\079\086\112\098\118\107\068\114\098\079\061\061","\114\120\086\056\113\051\101\061","\101\082\052\082\043\122\119\089\073\122\061\061","\050\066\111\105\067\067\066\047\090\122\061\061","\069\107\084\089\048\122\085\082";"\077\077\077\085\047\101\050\070\066\089\072\081\067\103\113\088\075\070\073\061";"\098\081\119\077\119\097\061\061";"\110\070\104\080\111\079\061\061","\106\118\106\078\107\049\049\121\054\052\089\122\098\074\117\089\083\054\109\108\110\076\076\049\105\053\080\105\052\122\061\061","\106\083\083\109\083\120\072\061";"\102\117\087\104\114\082\099\068\116\057\114\074\082\097\061\061";"\119\076\080\073\112\072\076\081\070\090\122\061","\054\109\086\099\065\053\109\089\084\085\099\050";"\084\068\050\084\055\099\056\069\117\090\057\113\069\048\122\110\118\077\101\061";"\066\111\099\120\065\078\048\110";"\072\099\088\085\110\079\061\061";"\082\079\061\061";"\056\089\077\078\074\115\115\105\043\103\113\056\048\088\089\048\114\090\106\048\050\122\061\061","\119\053\101\072";"\065\105\065\108\071\122\061\061";"\077\099\068\052\079\083\055\043\090\117\072\061";"\102\090\051\068\072\101\112\112\050\086\065\114\072\090\050\076\047\050\111\061";"\066\099\083\109";"\102\108\099\114\067\116\076\119\105\089\056\056\086\081\056\055";"\106\102\073\099","\098\085\048\099\112\052\076\082\075\049\080\115\071\056\113\098\118\122\117\112\071\097\061\061";"\084\073\056\119\090\076\072\065\117\050\069\113";"\084\050\081\114\054\043\087\056\118\047\088\073\087\088\119\053\084\114\047\087\051\097\061\061";"\104\120\052\090\102\108\116\101\076\089\120\054","\049\111\102\111\097\054\047\113","\066\088\121\103\071\051\087\048\077\070\100\056\083\088\113\070\072\122\061\061","\071\089\104\097\057\120\049\099\105\079\061\061";"\067\078\090\104\069\054\049\080";"\087\080\083\110\055\079\061\061";"\049\073\088\073\074\067\048\122\072\057\052\104";"\097\097\102\119\098\119\119\116\104\108\098\106\082\122\102\069\107\081\055\122\118\097\061\061","\081\102\048\050\105\079\061\061","\050\087\050\113","\051\117\067\051\051\109\122\061";"\087\089\097\119\049\086\065\112\083\090\077\079\049\077\056\067\047\108\061\061";"\067\118\071\065\119\073\077\122\055\054\050\097\076\084\110\088\097\082\078\050\082\051\112\050\071\121\106\110\112\079\061\061","\072\117\112\114","\073\101\099\050\080\071\097\061","\100\088\099\070\049\097\061\061","\052\051\114\067\098\108\061\061";"\076\069\122\121\102\078\109\113\076\122\061\061";"\049\114\052\065\120\085\079\055\070\116\070\070\103\097\061\061";"\099\055\069\053\070\116\053\087\086\057\107\069\049\077\106\100\066\097\061\061";"\086\105\084\084\089\100\049\065";"\112\082\106\057";"\115\097\100\056\100\107\048\100\077\079\061\061","\079\108\048\075\106\097\061\061","\104\106\082\107\097\077\072\061","\086\106\113\082\074\113\072\067\107\049\121\112\085\056\084\056\085\098\074\080\108\079\061\061";"\049\116\111\082\076\077\073\085\083\115\101\098\071\050\087\117\100\122\061\061","\110\070\104\112\102\110\100\055\087\116\051\069\049\116\077\061";"\056\043\101\087\099\120\065\072\078\086\086\051\050\069\107\055\047\097\105\114\076\079\061\061";"\082\070\078\056\065\078\050\077\069\097\061\061","\100\116\050\119\087\115\056\048\047\097\061\061","\102\057\112\079\111\088\065\069\088\121\056\088\111\080\100\103";"\084\087\089\100\107\110\056\117\086\056\108\121","\078\083\089\049\085\097\117\086\088\115\054\108\118\097\080\049";"\050\079\061\061","\119\055\056\086\075\107\122\117";"\069\104\081\120\081\084\118\110\083\066\076\043\069\118\076\084\099\051\043\061","\115\054\108\054\120\080\043\057\067\065\109\061","\121\084\113\117\098\115\086\067\085\056\085\085\043\050\082\098\122\081\065\105","\079\108\061\061","\072\070\101\098\111\057\087\056\076\077\112\085\050\066\121\112\087\066\073\061";"\065\054\084\055\120\065\085\085";"\097\071\108\111\074\111\053\074\099\052\109\061";"\117\050\053\065\071\111\050\084\056\048\075\054\111\053\121\087\051\054\056\073\074\111\055\106\098\099\097\087\048\108\061\061";"\100\119\106\102\118\084\105\067\053\103\104\054\086\122\061\061";"\072\098\117\055\087\086\082\061";"\047\075\080\121\055\073\080\101","\089\116\080\070\099\057\116\103\120\122\061\061";"\100\116\121\119\111\086\104\054\049\057\050\089\087\108\061\061";"\054\055\056\055\078\097\061\061";"\120\055\084\114\105\108\061\061","\089\055\076\122\120\116\053\111\122\052\080\057","\051\113\098\072\079\111\052\070\090\086\101\061","\055\074\108\069\082\081\111\074\075\114\106\052\089\077\102\115\115\070\079\061","\079\085\050\065\049\079\061\061";"\087\098\055\057\075\051\121\102\100\116\070\106\088\115\100\074\111\057\067\061";"\090\049\053\102\079\084\110\111","\072\109\066\070\090\112\089\065\083\107\099\122\048\079\061\061","\114\078\098\113\089\047\051\098\115\117\110\111\079\055\077\048","\098\071\081\106\067\076\072\048\054\122\069\077";"\097\077\116\118\109\070\083\080\108\122\061\061","\065\108\067\106\119\089\120\069\118\108\110\102\057\113\097\048\068\043\114\108\072\097\061\061";"\077\099\097\121";"\050\077\100\113\049\097\061\061","\048\105\052\056\113\116\056\116\113\116\067\111\055\088\112\110\090\051\057\111\052\079\061\061","\102\120\097\072\071\102\052\109\082\097\061\061","\051\048\098\087\090\052\121\109\084\116\112\121\085\090\108\112\080\079\061\061";"\085\079\114\067\067\070\078\118\081\118\109\115\043\054\068\115\090\051\072\088\079\079\061\061";"\086\067\103\076\074\111\081\084\053\071\088\121\049\079\068\107","\056\065\051\072";"\082\089\110\050\080\113\085\080\054\072\097\061";"\068\118\051\112","\077\121\102\076","\072\057\051\054\102\116\104\112";"\106\119\067\110\113\108\061\061","\103\084\073\056\106\079\053\053\078\056\089\117\081\097\061\061";"\088\072\114\114\111\086\054\048\107\108\061\061";"\043\082\086\051\118\072\067\106\079\043\077\061","\065\116\076\048\099\075\079\121\109\097\061\061";"\098\105\097\086\082\056\112\074\082\065\072\099\115\097\061\061","\099\105\088\075\047\117\090\102\043\097\061\061";"\086\117\057\069\097\118\103\082\078\077\110\110\100\122\061\061";"\077\070\051\115\111\121\050\077\050\077\100\090\071\115\102\074\050\122\061\061";"\068\098\066\103\056\072\078\102";"\121\050\049\087\057\116\065\076\048\111\107\090";"\086\097\075\108\088\090\076\057\053\108\081\111\065\085\122\109";"\098\084\043\100\116\108\085\111","\103\118\090\057\108\057\073\079","\112\050\087\081\121\104\073\087\108\098\082\061";"\117\121\103\043";"\100\072\069\107\066\079\052\086\118\043\109\061";"\076\119\068\082\089\065\073\115\066\097\061\061";"\083\110\121\090";"\050\115\087\121\102\088\099\056\049\057\102\048","\099\120\073\108\105\105\109\073\115\120\072\057\118\077\089\069\120\083\122\082\051\073\077\085\076\079\107\074\098\097\061\061","\110\076\107\116\101\069\115\075","\073\079\061\061","\112\047\080\111\104\112\101\061";"\053\117\119\104\049\069\090\078\105\110\097\073\090\070\085\101\068\066\082\061";"\047\079\073\098";"\086\097\061\061";"\100\101\105\083","\049\116\050\054";"\080\052\088\069\052\081\051\054\081\074\073\074\078\108\061\061","\067\078\111\081\083\074\107\100\069\121\102\078\054\108\061\061","\105\069\067\102\115\108\061\061","\080\077\097\057\104\112\099\070\053\074\111\115","\054\114\043\071\049\090\069\119\086\057\100\086\043\057\090\111","\090\114\079\057\090\087\057\068\085\076\122\061","\087\116\121\089\071\079\061\061";"\088\051\101\104\076\050\070\050\073\085\088\107\077\122\119\115\085\110\111\061","\098\054\097\098\052\074\082\061","\097\086\104\052\049\098\073\119","\071\110\122\071\116\067\082\118\055\056\053\109","\085\067\086\119\051\070\111\119\056\098\097\072";"\079\097\118\057\053\053\051\051\088\076\098\110\119\121\081\061","\047\066\055\110\067\080\122\098\066\115\050\121\067\103\079\119\049\122\061\061";"\047\098\118\111\078\067\072\111\110\109\076\073\110\079\061\061","\114\097\047\065\081\088\116\084\050\080\051\052\081\100\103\110\067\109\081\081\103\097\061\061","\119\088\067\101\107\067\055\069\113\102\071\104";"\068\079\068\111\056\070\098\078\098\122\061\061","\087\116\104\119\087\115\056\113\049\057\072\061";"\106\068\087\122\080\119\106\047\088\073\076\089\043\067\050\105\065\104\080\069\114\079\061\061","\086\050\081\090\083\109\117\122\072\071\065\120\117\084\055\086\106\103\078\098\087\079\061\061","\068\054\073\082","\109\108\061\061","\088\103\100\116\050\070\100\106\071\088\113\121\049\050\097\079","\102\108\090\057\102\081\057\107\073\090\065\108\103\077\073\061";"\100\057\121\054\102\101\102\113\072\080\075\081\097\086\055\113\049\116\097\061","\084\090\115\109\082\047\050\050\100\071\043\061";"\069\105\065\119\054\076\053\115\097\120\077\061","\054\115\116\074\047\101\104\113\066\079\061\061","\098\109\056\116\052\114\068\113\120\079\061\061","\071\108\073\049\100\065\071\120\057\116\109\086","\119\067\104\066\111\117\052\120\110\071\117\113","\066\119\056\082","\047\109\111\052\121\111\077\106\119\113\056\120","\075\088\118\049\066\052\103\089\103\069\117\055\107\052\108\114\054\110\111\061","\104\077\070\120\111\090\106\114\102\097\061\061","\067\065\078\109";"\053\109\120\111\078\073\084\078\054\097\061\061","\086\076\111\117\110\056\097\103\077\106\074\112\122\117\079\112\086\097\057\057\076\083\114\049\079\080\120\107\073\097\061\061";"\112\117\073\118\073\122\061\061";"\113\048\100\084\105\083\083\104\048\069\076\082\112\073\066\087\052\116\048\075\099\122\061\061","\109\120\075\112\120\085\089\078\111\122\073\061","\069\121\106\100";"\102\089\121\088\076\077\050\081\047\066\055\098\102\081\104\055";"\102\050\051\103\102\090\055\056\097\057\051\116\050\081\112\099\100\097\061\061","\072\116\075\055\049\116\079\061","\054\065\078\069\065\097\061\061";"\115\105\073\075\072\100\048\078\077\074\112\072\101\097\061\061";"\120\073\068\050\065\107\074\099\111\069\077\061";"\120\048\116\081";"\050\086\112\073\067\051\075\090\077\057\065\070\088\066\055\079\097\088\043\061","\085\076\079\108\052\072\067\067\078\102\106\085";"\104\112\098\071\097\109\068\085\121\103\077\061";"\047\048\110\081\077\043\111\084";"\066\065\069\109\084\102\110\101";"\089\078\066\081\115\090\050\051";"\072\112\048\080\070\107\115\070\097\122\061\061";"\109\056\120\098\090\108\061\061","\118\090\118\088\114\109\080\048\098\097\061\061","\048\072\105\080\097\087\085\070";"\066\116\055\074\087\086\050\102\097\070\051\082\075\057\075\121";"\090\112\118\075\103\048\049\074\090\108\061\061","\109\120\107\113\079\081\084\120\112\100\050\114","\065\090\077\072\076\088\067\061";"\057\108\061\061";"\097\086\104\052\049\098\056\066\102\110\051\070\102\088\099\089\102\077\112\121\047\110\117\048\071\088\099\081";"\048\115\105\102\078\102\053\116\083\097\109\061","\110\048\067\074\089\098\110\065\086\122\061\061";"\070\050\067\052\104\111\088\111\099\097\067\112\054\113\066\117\118\055\052\061";"\072\098\100\085\071\088\099\080","\102\110\056\085\049\098\073\061","\073\098\113\065","\077\074\071\116","\057\050\119\086","\072\116\051\113\072\080\067\061";"\067\077\075\115\111\070\113\066\100\070\050\052\087\116\104\074\072\077\111\061";"\097\083\104\085\088\110\054\043\098\121\122\082","\075\070\051\120\067\050\050\066\103\097\061\061","\120\070\043\121","\102\099\119\069\078\083\087\106";"\119\080\043\097\111\097\061\061","\098\117\119\057\076\114\081\048\057\073\056\087","\053\105\122\119";"\069\100\048\084\103\086\115\081\097\051\109\061","\076\049\072\048";"\067\103\099\101\117\110\051\084\113\115\051\097\073\114\065\089\111\108\061\061","\097\053\052\078\084\101\083\074\076\087\107\088\120\047\106\101";"\081\054\088\072\120\097\061\061";"\104\056\047\043\075\109\105\121\101\079\061\061";"\097\086\104\052\049\098\056\066\102\110\051\070\102\088\099\089\102\097\061\061";"\110\047\069\051\121\068\090\065\111\083\116\101\078\065\085\100\047\106\053\122\067\112\048\047\050\122\047\118\120\122\061\061";"\043\069\054\087\088\089\088\074","\101\088\115\105\103\066\071\043\110\098\108\061","\101\049\077\056\069\079\101\052";"\110\070\104\113\049\057\100\121\047\108\061\061","\099\070\079\043\051\051\103\105\069\110\088\068\107\079\066\110","\106\054\077\097\047\110\120\079","\053\053\117\117","\065\120\119\051\053\097\061\061";"\087\086\104\085\071\098\075\079\111\088\075\121","\081\070\074\102\081\072\103\090";"\080\048\049\074","\065\056\083\082\114\052\054\085\043\079\061\061","\070\121\053\086\122\079\061\061","\051\065\085\117\078\074\099\050\056\088\097\048\048\081\086\120\055\118\087\056\109\122\061\061","\110\073\075\068\082\117\100\086";"\068\066\118\117\114\099\074\085\076\097\061\061";"\083\100\067\056\101\122\099\081";"\116\054\051\054\068\083\109\082\088\103\097\061","\112\074\113\099\107\121\111\107\089\100\077\061","\057\115\102\083\110\083\081\070\075\122\061\061";"\076\122\061\061";"\050\077\100\113\049\066\073\061","\072\057\050\112\049\098\102\121","\100\086\050\081\077\116\065\055\047\088\050\085\072\079\061\061";"\088\088\118\087","\047\070\043\050","\103\065\105\048","\088\121\103\082\087\057\112\057\066\101\051\065\076\077\050\088\049\122\061\061","\068\052\120\098\052\120\098\085","\111\068\048\070\055\118\047\100\083\050\114\100","\072\068\103\056","\117\082\078\097\100\047\105\081\084\079\061\061","\105\083\079\052";"\121\072\066\105\097\081\086\108";"\120\107\085\087\107\098\099\055";"\105\110\120\119\070\048\117\065\102\083\047\083\054\107\071\048\090\108\061\061";"\043\053\090\066","\085\080\110\050\100\115\102\097\083\074\067\061","\122\056\082\099\071\047\075\108\117\097\061\061";"\117\088\067\087";"\072\103\100\119\083\119\103\086\047\122\061\061";"\120\052\074\082\099\108\113\072\075\109\084\081";"\114\117\078\077\068\088\117\056\057\077\114\082\110\108\061\061";"\080\086\078\109","\090\066\090\051","\068\067\120\087\117\104\111\107\101\108\061\061";"\067\119\108\055\074\101\049\097\107\079\084\087\079\110\118\049\073\065\102\122\108\048\108\061";"\089\057\107\053";"\118\122\108\081\083\105\113\115","\108\107\066\115\121\047\051\078";"\114\119\084\089\085\070\119\043\079\065\076\075\086\083\121\106\068\079\061\061","\050\116\051\112\072\116\050\085\073\101\100\121\087\116\050\089\087\116\050\103\073\097\061\061";"\117\051\067\048\056\072\115\065\047\105\110\084\106\078\065\113\077\080\116\073\067\108\061\061","\097\077\052\099\076\101\099\074\111\081\104\048\075\098\100\076\066\080\122\061";"\115\084\070\089";"\072\077\075\070\067\088\104\099\071\070\113\071\066\081\103\081";"\068\119\089\072\084\116\109\082\074\105\103\090","\115\051\054\086","\102\086\051\112\102\097\061\061","\067\121\098\080\111\113\052\080\043\065\072\105\049\084\098\078\073\073\069\110\085\108\061\061","\098\111\111\115\116\084\104\110\090\070\102\054\110\074\112\081\119\079\077\061","\122\104\087\076\119\083\089\120\076\098\117\086\077\076\114\120\072\071\085\052","\076\080\109\084\114\110\101\080\079\049\079\061";"\054\087\099\056\068\108\121\118\066\067\118\073";"\057\051\087\107\102\112\076\075\122\070\121\043\076\065\068\052\113\087\079\050\056\097\061\061","\119\114\106\080","\057\084\103\121\120\097\100\051";"\097\081\102\085\111\088\070\121","\085\121\120\070\101\056\112\114\057\102\122\086\116\081\100\088","\056\110\112\053\081\079\061\061","\077\079\117\087\113\080\107\068","\103\114\107\067","\117\049\076\085\120\090\122\053\057\085\107\119";"\048\115\081\065\084\119\105\051";"\076\066\088\077","\101\103\104\056";"\082\081\101\103\088\114\052\061";"\120\089\075\080\071\084\103\088\088\071\079\061","\067\049\113\089\084\079\061\061";"\112\101\076\112\087\109\072\050\107\079\061\061","\109\056\068\108\056\051\102\081\065\097\098\048\119\070\090\047";"\101\105\112\090\065\118\083\105\083\052\049\071\104\122\102\116","\047\047\089\117","\071\049\070\073","\080\083\070\111\072\097\061\061";"\080\072\103\102\119\083\082\117\119\055\122\056";"\103\109\115\086";"\068\051\105\117\089\051\089\090\100\066\074\068";"\113\102\056\083";"\119\089\115\115\078\082\110\107\077\084\113\084\100\051\043\101","\121\101\055\079\105\099\099\076\043\083\089\047\087\055\082\103\107\089\076\056\051\122\061\061","\075\103\065\077\077\081\065\048\066\098\072\119\072\081\087\074","\107\080\083\113\053\072\098\049\111\051\057\111\079\084\054\088\099\111\047\051\097\079\061\061","\102\077\068\099\113\054\049\101\120\105\080\078\078\047\103\061";"\120\075\113\106\076\103\084\087\112\108\061\061";"\071\084\078\056","\111\074\073\106\120\076\099\116\117\121\122\097\049\076\053\057\076\098\047\050\055\072\103\061";"\079\055\069\072\121\085\049\075\080\101\079\061";"\065\050\086\117\115\105\074\055\051\054\085\079";"\071\051\119\102\066\065\120\116\074\082\068\112\118\097\061\061","\101\099\108\080\115\079\061\061";"\110\111\110\048";"\067\074\050\072\055\097\061\061";"\105\115\076\090\089\052\056\122\077\079\061\061","\077\055\115\050\088\108\061\061";"\057\074\114\050\066\078\109\061";"\114\108\103\102\084\106\117\086","\072\112\097\105\080\086\051\120\097\074\106\097";"\078\105\082\056\053\080\114\080\105\054\107\066";"\088\121\100\105\047\088\113\051\087\121\087\102\087\115\051\076\077\122\061\061","\097\112\082\122\083\050\110\084";"\066\090\097\099\083\070\109\082\087\121\073\099\088\115\113\121\047\122\061\061";"\047\082\048\098\069\114\122\065\077\120\073\051\089\115\089\072\116\110\086\105\074\122\061\061","\114\056\099\054\113\108\061\061";"\099\057\101\066\119\070\118\089\122\110\081\061";"\083\066\122\108\053\120\072\061","\103\068\119\065\073\089\070\054\101\097\061\061","\077\104\083\116";"\088\047\043\109\056\074\043\109\106\069\108\061";"\055\102\114\117","\050\051\121\079\099\121\052\054\077\105\073\082\115\097\061\061","\048\122\052\054\108\075\117\115";"\107\121\104\100\103\084\055\057\069\101\054\089\099\101\073\061","\066\071\118\117\107\070\080\078\089\089\076\085","\068\104\107\118\073\080\067\073\082\067\079\061","\050\077\049\080\100\097\061\061","\082\043\072\118\110\102\097\047\115\078\116\111\076\122\070\043","\109\070\047\052\103\102\108\078\048\108\097\061","\122\081\114\111";"\054\082\105\069\067\079\061\061","\069\098\084\069\070\100\070\050\103\066\097\075\122\055\121\078\056\099\048\071";"\097\098\056\121\111\110\100\121","\104\071\052\108\107\113\048\089\043\072\086\122\049\099\073\068\122\103\050\057\079\122\061\061";"\105\049\079\069\121\048\072\061","\111\069\047\047\120\047\114\098\103\072\066\103";"\083\115\051\067\111\050\050\089\097\088\102\099\100\081\121\051\072\066\097\061";"\111\086\055\055\072\122\061\061","\120\121\117\051\049\056\099\072\056\088\097\061","\079\051\113\104\106\078\074\065\056\055\077\097\079\089\078\075","\068\105\106\106\106\054\075\066\114\088\122\073\104\077\103\074\084\069\073\061","\072\050\100\114\067\119\050\089\072\103\070\086\067\051\087\117","\049\086\054\055\043\079\048\110\098\065\083\049\043\080\054\079\069\073\113\084\088\108\061\061";"\110\088\052\102\052\078\049\068\068\080\067\061";"\082\090\098\054\052\071\118\068\079\043\070\056\050\079\061\061";"\043\074\120\117\072\070\113\089","\097\066\121\119\049\077\113\053\100\051\077\086\049\103\111\082";"\099\089\088\055\098\055\077\054";"\053\074\115\118\054\108\061\061";"\111\097\061\061";"\111\072\099\086\052\071\080\077\120\121\050\116\048\101\055\080","\065\052\057\074\108\074\084\048\098\079\061\061";"\109\115\066\077\115\120\086\057\120\079\047\117";"\073\068\108\108","\066\116\112\114\102\115\050\081\071\066\051\102\077\101\112\075","\073\088\083\110\057\086\052\097\083\067\077\116";"\117\067\055\090\117\108\061\061";"\114\069\084\068\117\076\073\052\070\088\079\061","","\053\070\090\084\051\104\103\072\067\047\104\122\054\050\075\083","\107\085\051\073","\071\081\102\090\071\116\075\105\075\066\051\067\102\077\043\098";"\085\066\121\114\117\051\083\100\043\080\049\082";"\097\050\098\055\107\078\057\108","\080\121\118\112\067\097\075\073","\116\085\110\079\089\067\047\122","\118\101\083\112\100\108\061\061","\068\065\110\052\084\067\081\118\098\056\054\119\057\122\061\061";"\081\098\068\108\083\054\072\056\056\084\120\043","\077\081\113\097\075\077\113\057\087\101\077\061","\109\097\089\050\116\109\106\057\108\107\076\115\069\065\110\050\117\065\107\099","\047\107\120\089\109\122\061\061","\071\066\073\108\078\067\102\054\086\057\084\086";"\082\050\118\069\115\101\121\075\122\112\082\061";"\090\078\071\067","\119\120\109\070\122\074\080\073","\110\070\104\052\102\088\082\061","\121\072\054\075\049\043\047\105\053\114\056\055\107\120\055\052\056\114\101\061","\081\075\088\117";"\071\077\065\057\067\121\067\070\111\077\072\085\050\086\056\048\066\108\061\061","\086\043\049\051\109\050\050\051";"\102\121\117\085\050\110\113\071\076\110\067\119\111\057\121\055","\085\108\061\061";"\077\072\122\065\101\106\048\055";"\108\085\057\043\115\097\061\061";"\102\057\065\048\049\098\073\061","\111\086\104\054\111\086\051\081";"\113\080\097\086","\077\075\076\111\081\072\108\113\110\043\087\088\057\079\061\061","\054\118\080\121\111\050\066\109";"\083\055\070\053\111\079\112\110\072\122\061\061","\081\118\112\088\099\080\111\115\098\118\077\085\119\049\071\074\068\084\052\061","\112\078\088\065\053\122\043\109\100\079\061\061";"\099\103\065\065\120\055\082\066\086\117\111\061","\087\119\100\048\047\077\065\121\050\050\051\076\047\050\051\065\047\057\067\061";"\102\053\082\087","\108\072\043\072\107\112\057\065\103\084\072\061";"\102\111\109\043\069\057\043\116\048\105\085\098","\082\076\090\071\087\082\083\052\070\049\122\043\106\108\061\061";"\070\085\120\104\068\079\061\061";"\108\102\100\107\090\122\061\061";"\069\054\109\056\121\051\119\081\066\110\054\079\115\099\121\120","\056\110\080\074\071\122\061\061","\077\086\102\116\067\088\100\050\066\101\087\113\083\101\121\074\087\050\097\061","\077\056\087\068\121\052\052\079\122\103\103\061";"\072\088\082\065\087\051\117\106\100\103\079\081\100\110\100\076\075\051\101\061";"\120\085\108\051\054\089\121\090\118\103\072\108\121\122\061\061";"\105\099\111\081\072\079\109\110\079\109\076\114\111\090\043\061";"\107\122\107\056\073\108\061\061";"\098\087\053\049\122\113\074\088";"\100\054\051\107\086\111\112\098\055\114\056\075\100\115\073\061","\077\078\115\049\120\079\061\061";"\119\051\077\083";"\065\078\115\075\072\108\061\061";"\071\050\103\061","\102\085\122\108\101\122\061\061";"\049\118\090\099\047\056\081\050\108\122\061\061","\057\110\116\052\057\081\073\090\109\072\114\085\098\108\061\061";"\087\110\087\051\102\080\055\071\087\070\087\098\083\116\102\114\072\050\073\061";"\076\116\122\086\072\116\121\074\071\057\112\099\083\116\075\053\067\057\077\061","\102\086\075\085\111\080\050\089\049\121\055\075\097\050\050\073\067\122\061\061";"\082\109\114\100\050\110\067\080\074\074\088\109\056\079\061\061","\102\086\070\055\087\116\075\109";"\087\113\084\098","\076\077\099\071\121\114\052\073\116\050\107\106\056\043\053\090";"\119\065\079\113\067\110\052\110\054\048\119\074\089\074\076\057\056\073\077\048\053\079\061\061";"\054\076\106\106\108\122\061\061","\079\073\073\100\056\051\068\119\087\108\061\061","\101\057\057\078\118\078\101\082\068\067\072\061";"\066\087\121\102\081\079\053\078\078\075\111\066\043\122\061\061","\084\088\056\114\067\103\112\053\104\076\068\043\054\103\117\097\073\073\082\075\107\122\061\061","\112\110\066\117\048\097\061\061","\102\113\054\117\067\100\076\053\057\122\061\061","\066\076\056\067\052\122\061\061";"\118\067\073\120";"\118\116\071\108\067\109\116\081\119\078\103\061";"\079\043\076\099\090\112\056\043","\051\050\085\109\102\119\054\052","\078\049\048\103\065\109\108\100\047\077\057\081\116\082\068\055\084\072\109\061";"\050\057\050\089\087\116\104\085\067\079\061\061","\117\115\071\068\097\111\079\072\051\077\047\080\083\081\083\105\121\105\121\084\101\108\061\061";"\097\086\104\054\049\057\050\089\087\108\061\061";"\051\108\061\061";"\090\103\080\076";"\097\053\049\106\112\097\061\061";"\077\116\065\055\047\097\061\061";"\086\087\066\050\086\122\061\061","\072\080\103\098\097\081\081\070\071\088\079\119\067\103\097\086\072\081\097\061";"\075\051\109\086\072\086\121\115\083\090\100\098\088\080\050\085\072\119\101\061","\083\072\122\061","\073\078\111\116","\071\110\089\067\072\043\101\070\103\048\047\102\112\086\055\071";"\049\114\087\049\055\100\056\073","\106\108\061\061","\052\090\051\081","\081\075\076\115\043\117\098\121\057\106\105\121\055\116\119\081\108\118\080\066\086\103\103\061";"\052\080\090\043","\107\106\081\076\089\097\061\061","\049\090\101\061","\065\081\084\074\048\069\100\097","\121\089\047\121\079\104\056\055\076\104\079\061","\070\122\080\066\072\055\081\098\113\122\061\061","\049\079\061\061";"\066\073\119\088\072\088\049\049","\048\043\104\054";"\083\088\099\119\087\116\051\054\111\086\077\061","\121\100\043\118\073\081\072\061","\065\077\079\108\057\084\119\050\069\122\061\061","\067\116\055\077\050\101\056\121\088\090\100\099\050\057\070\075\071\103\109\061";"\088\079\061\061","\050\086\088\087\099\111\117\115\069\104\065\103\120\072\114\070\120\097\061\061","\107\084\109\070\084\122\061\061","\082\120\055\056\115\102\068\109\086\048\081\061","\113\080\109\112\106\108\061\061";"\087\116\104\054\087\088\070\069\102\110\073\061","\057\071\100\111","\106\065\052\078\103\053\097\114\122\109\079\061";"\050\089\119\100","\050\075\098\085","\119\043\084\068";"\055\079\067\083\114\079\061\061","\086\120\070\105\112\108\089\088\100\112\121\112\086\115\097\068";"\110\120\118\066\109\119\103\104\105\103\076\100\056\072\071\081\065\121\086\113\048\089\051\057\074\087\085\116\087\108\061\061";"\077\081\051\051\088\077\104\105\087\103\101\081\072\066\087\074\050\090\103\061";"\120\077\117\080\053\085\051\110\121\072\117\097\103\100\066\115","\099\122\110\101\102\081\113\120\075\100\082\061";"\067\088\112\117\067\081\065\066\083\066\111\119\066\086\070\081\049\050\067\061","\089\108\085\086\047\101\103\117\107\079\061\061";"\098\085\115\106\107\122\061\061","\043\083\107\089";"\098\074\083\089\057\107\090\056\084\107\100\051";"\075\117\053\117\119\077\076\113","\111\072\098\099\087\052\085\097\100\122\061\061";"\087\088\099\079\111\088\075\114","\100\086\050\081\077\086\050\085\087\057\121\089\102\097\061\061";"\048\113\097\081\099\108\072\086\052\119\052\061";"\079\057\101\048\047\084\070\105\081\100\101\048\056\100\100\099\097\108\061\061";"\107\099\097\079\101\107\104\103\056\076\103\061","\075\048\055\065\069\079\065\114\080\108\061\061";"\052\053\080\097\052\043\071\081\114\101\107\066\086\108\061\061","\087\086\051\113\087\108\061\061";"\049\088\051\081\071\108\061\061","\110\057\089\054\066\122\119\103\050\048\070\075\116\067\077\061";"\103\053\043\073\113\089\104\081\113\118\065\050\057\082\090\117";"\121\087\055\082\110\099\049\118\069\068\102\114\078\118\109\061","\057\109\079\065\075\069\078\086\066\106\103\061","\097\047\083\051\065\103\050\073\116\085\043\075\087\079\061\061","\065\118\111\107\097\084\115\104\083\085\080\101";"\067\056\076\116\097\114\101\084\112\050\047\097","\075\114\073\077\078\122\061\061","\106\050\066\080";"\090\099\051\073\119\065\090\101\103\108\057\050\121\069\118\052\090\118\117\106";"\049\090\073\061","\053\067\080\122\122\078\043\116\069\065\114\089\098\119\070\102\078\118\077\061";"\071\074\043\119\050\084\055\078\056\069\102\052\108\110\070\077\098\109\098\056\097\108\061\061","\106\057\090\080","\116\118\057\115\055\122\053\077\106\090\078\099"}for U,f in ipairs({{344057+-344056,687586-687031},{877473+-877472;387731+-387563};{576877+-576708,558324-557769}})do while f[768045-768044]<f[726465+-726463]do D[f[-579999-(-580000)]],D[f[-938025-(-938027)]],f[-523175-(-523176)],f[-778002-(-778004)]=D[f[131102+-131100]],D[f[-363644+363645]],f[-76503-(-76504)]+(-465441+465442),f[-243101+243103]-(497050+-497049)end end local function U(U)return D[U-(-23565+85652)]end do local U=string.len local f=math.floor local i=string.sub local P={g=-123442+123478;Q=635728-635676,["\048"]=-204524+204571;L=342500+-342486;S=-639880+639898;c=63311-63254,D=-501562-(-501577);M=672929-672909,a=-892405-(-892421),["\057"]=574008-573970,B=-955157+955176,w=1027101-1027050;["\043"]=746530+-746470;o=479515+-479491;K=-570699-(-570712);["\047"]=330458+-330428;Y=-644598-(-644633),H=706084+-706056,n=-215279+215302,X=-436533+436555;["\055"]=-116756+116789;z=-72102+72134;W=105189-105160,["\054"]=-872475-(-872521);A=922554-922505;U=-335446+335496;J=-676362-(-676420);b=663726+-663671;O=-558564-(-558612);Z=-617317+617320;["\056"]=-546490-(-546499),d=-878172+878189,C=-697510+697522;t=133694+-133688,k=964602+-964571,f=-638664-(-638689);["\052"]=381317+-381273,P=940426-940387;v=867375+-867316,y=-943988-(-944025);["\051"]=296860+-296855;x=933357+-933294;F=770923-770870,G=360359-360333;["\049"]=-22823+22850,E=366000-365966,h=453257+-453196,m=484041-484001;q=411483+-411442,T=-528685+528747,l=-833435+833435,u=-906765+906766,["\053"]=-192148+192159;I=-559866-(-559874);j=-89097+89107;V=-335320+335374;e=-181963-(-181967),R=-377331+377387;N=-960364+960366;["\050"]=137631-137610;p=-583959+584004,s=896920-896913;i=-683704-(-683746),r=214792+-214749}local A=D local y=type local c=table.concat local O=table.insert local d=string.char for D=829830-829829,#A,579188+-579187 do local a=A[D]if y(a)=="\115\116\114\105\110\103"then local y=U(a)local z={}local V=-685051-(-685052)local o=405133-405133 local h=68910+-68910 while V<=y do local D=i(a,V,V)local U=P[D]if U then o=o+U*(611326+-611262)^((-601397+601400)-h)h=h+(-216360-(-216361))if h==-958153-(-958157)then h=-902958-(-902958)local D=f(o/(220241-154705))local U=f((o%(771683+-706147))/(-166803-(-167059)))local i=o%(473702+-473446)O(z,d(D,U,i))o=96061+-96061 end elseif D=="\061"then O(z,d(f(o/(1045781-980245))))if V>=y or i(a,V+(325629+-325628),V+(335267+-335266))~="\061"then O(z,d(f((o%(757905+-692369))/(-63666+63922))))end break end V=V+(1004025-1004024)end A[D]=c(z)end end end return(function(D,i,P,A,y,c,O,o,h,K,V,q,a,C,t,v,z,M,l,f,T,d,n)a,f,C,M,T,z,l,n,d,V,K,v,o,h,q,t={},function(f,P,A,y)local Z,y3,K3,x,a3,s,F,T3,U3,V3,P3,H,n3,D3,b,S,O3,X,B,r,k3,o3,R,d3,J,j,q3,I,l3,z3,v3,u,m,M3,f3,g,t3,V,o,A3,G,L,k,W,w,p,c3,i3,E,h,C3,N,u3,h3,K,Y,Q,e,a,O while f do if f<8409237-(-704889)then if f<5485791-809408 then if f<1716138-(-843228)then if f<-838543+2026224 then if f<283281-(-358494)then if f<209535+281751 then if f<12055-(-211952)then if f<1147953-1022580 then O={}f=D[U(837347-775214)]else p=U(483334+-421102)F=D[p]O=F f=11250575-377218 end else if f<397726-(-10912)then x=U(-57175-(-119793))e=d[W]g=d[A[-645843-(-645844)]]j=d[A[-100448+100450]]r=16671011425624-339717 Y=j(x,r)H=g[Y]G=e[H]H=d[A[-515307-(-515308)]]Y=U(-741184+803555)g=d[A[-830403+830405]]x=3434742161751-613144 f=11374205-781725 j=g(Y,x)e=H[j]w=G[e]Y=-460443+56754144949 j=U(-785215+847776)e=d[A[-402779-(-402780)]]H=d[A[150247+-150245]]g=H(j,Y)G=e[g]m=w[G]w=-964126-(-964126)J=m>w N=J else O={}f=D[U(-55714-(-118349))]end end else if f<445717-(-96734)then if f<158108+374067 then f=d[A[182114+-182112]]O=f()f=3695509-615332 else k=U(689942-627340)a=d[A[-434403-(-434405)]]o=d[A[-91321+91324]]h=d[A[40568+-40564]]u=40241+25213408514219 K=h(k,u)V=o[K]O=a[V]K=U(-56571+118995)V=d[A[441845+-441842]]u=25637563124198-367428 o=d[A[117875-117871]]k=-681940+16204224644429 h=o(K,k)a=V[h]f=O[a]a=d[A[30001+-29998]]h=U(234062-171791)K=27333888424475-(-669597)V=d[A[-907725+907729]]o=V(h,K)O=a[o]V=d[A[-940032-(-940033)]]k=U(64362-2077)o=d[A[417739+-417737]]a=V[o]f[O]=a a=d[A[353174-353172]]o=d[A[87407-87404]]h=d[A[953332+-953328]]K=h(k,u)V=o[K]O=a[V]k=19648491546417-672628 V=d[A[920577+-920574]]K=U(-539382-(-601711))o=d[A[-618331-(-618335)]]u=1472676025300-872743 h=o(K,k)K=-2231+13845588697574 a=V[h]W=U(404594+-342379)f=O[a]a=d[A[-206072-(-206075)]]h=U(445864-383674)V=d[A[-61749+61753]]k=U(277627-215142)o=V(h,K)O=a[o]a=-595068-(-595068)f[O]=a a=d[A[-802972+802974]]o=d[A[330080-330077]]h=d[A[828474-828470]]K=h(k,u)V=o[K]K=U(503392-441223)O=a[V]V=d[A[148776-148773]]o=d[A[82401+-82397]]k=824627+26691685915482 h=o(K,k)K=362851+11380743588688 a=V[h]f=O[a]h=U(-401890+464503)a=d[A[-819497-(-819500)]]V=d[A[-874634+874638]]o=V(h,K)F=-935395+18517414995857 O=a[o]h=U(-812969+875285)o=D[h]K=d[A[-174634-(-174637)]]k=d[A[-402676-(-402680)]]u=k(W,F)W=11110742667348-318495 h=K[u]u=U(-611103-(-673378))V=o[h]h=d[A[-523181+523184]]K=d[A[456397-456393]]k=K(u,W)o=h[k]a=V[o]k=U(493985+-431578)f[O]=a a=d[A[-804615-(-804617)]]u=734105734503-117778 o=d[A[-992368+992371]]h=d[A[433159+-433155]]K=h(k,u)k=21103173495910-(-588284)V=o[K]K=U(71510+-8903)O=a[V]V=d[A[587293-587290]]o=d[A[-796655-(-796659)]]h=o(K,k)a=V[h]f=O[a]a=d[A[724881-724878]]h=U(-864616-(-926992))V=d[A[467717-467713]]K=-873214+14381297429798 o=V(h,K)O=a[o]a=true f[O]=a f=14174276-(-19833)end else if f<1413972-776376 then u=K f=z()d[f]=W W=f p=not u f=p and 14601549-(-52380)or 620991+1404910 F=p else K=U(-628545-(-691073))a=d[A[535901+-535900]]k=14355509051629-534225 V=d[A[623144+-623142]]O=a[V]V=d[A[876822+-876819]]o=d[A[-174171-(-174175)]]h=o(K,k)a=V[h]f=O[a]O=U(33770+28561)O=f[O]O=O(f)f=5020890-264490 end end end else if f<-830215+1678864 then if f<-112290-(-934300)then if f<467941-(-204043)then f=301648+184608 else k=U(851050-788701)f=-928161+8707155 a=h k=K[k]a=nil k=k(K)K=nil end else if f<498260+335852 then f=n(831933+4230157,{h})G={f()}O={i(G)}f=D[U(-734557-(-797161))]else f=d[A[267078-267077]]f=f and 944831-422583 or 14549626-(-756932)end end else if f<361662+685148 then if f<-441970+1369763 then e=U(-588059+650532)G=D[e]e=U(-1016889+1079158)w=G[e]W=p G=w(a,W)w=d[A[-700800+700806]]e=w()m=G+e J=m+k m=-84340+84596 W=nil E=J%m m=o[V]f=824888+4064318 k=E e=-965411-(-965412)G=k+e w=h[G]J=m..w o[V]=J else G=d[V]w=G f=G and 5173472-(-680022)or-180265+13389716 end else f=D[U(-900758+962915)]O={}end end end else if f<2911555-900255 then if f<2081839-407015 then if f<-28496+1332726 then if f<1522692-292262 then J=U(919087-856514)H=18391265137405-749961 Z=d[A[-933560+933561]]m=29212134975458-(-658752)N=d[A[-891727+891729]]e=583038+27878061428023 E=N(J,m)f=Z[E]E=U(899673-837495)N=D[E]J=d[A[1018485-1018484]]m=d[A[101946+-101944]]G=U(820378+-758279)w=m(G,e)E=J[w]Z=N[E]E=d[A[-67395-(-67403)]]J=d[A[643366+-643358]]m=d[A[171631-171623]]N=Z(E,J,m)p[f]=N m=57400+6714499427326 Z=d[A[-433957-(-433958)]]J=U(887885+-825665)N=d[A[780761-780759]]E=N(J,m)f=Z[E]Z=.7 p[f]=Z e=U(-285691+348178)Z=d[A[413949-413948]]N=d[A[-85984+85986]]J=U(-622157-(-684500))m=1037762+11285669871301 E=N(J,m)f=Z[E]J=U(341130+-278814)E=D[J]m=d[A[477574+-477573]]w=d[A[73222+-73220]]G=w(e,H)J=m[G]G=U(915137+-852542)N=E[J]J=d[A[323140-323139]]e=5851362473237-27249 m=d[A[-447705-(-447707)]]w=m(G,e)m=28600331389187-(-584451)E=J[w]Z=N[E]J=U(574826-512211)p[f]=Z Z=d[A[-54406-(-54407)]]N=d[A[617190+-617188]]E=N(J,m)f=Z[E]Z=false p[f]=Z G=27294068130109-(-77928)N=d[A[-59691-(-59695)]]E=d[W]Z=N[E]E=d[A[-206094+206095]]J=d[A[876726+-876724]]w=U(467858-405421)m=J(w,G)N=E[m]f=Z[N]w=316499+17341824371512 N=d[A[-74336-(-74337)]]E=d[A[-55215-(-55217)]]m=U(-278978-(-341515))G=394406136289-(-1029846)J=E(m,w)Z=N[J]N=V w=U(527181+-464876)f[Z]=N N=d[A[51720-51716]]E=d[W]Z=N[E]E=d[A[-673449+673450]]J=d[A[-57610+57612]]m=J(w,G)w=34109577444239-32132 N=E[m]f=Z[N]N=d[A[880035+-880034]]m=U(-50940-(-113338))E=d[A[-30251+30253]]J=E(m,w)Z=N[J]N=V f[Z]=N f=o and 13829937-(-828951)or 3869864-(-237260)else u=-186722+5713536361414 k=U(861139-798728)a=d[A[90274-90273]]W=U(486572-424456)o=d[A[-234821+234823]]h=d[A[-255246-(-255249)]]F=786830+4937887057773 K=h(k,u)h=U(-796336+858652)V=o[K]O=a[V]o=D[h]K=d[A[577797+-577795]]k=d[A[1013640+-1013637]]u=k(W,F)h=K[u]W=15677772657929-(-927611)V=o[h]h=d[A[-474027-(-474029)]]u=U(-295352-(-357883))K=d[A[-197824-(-197827)]]k=K(u,W)o=h[k]a=V[o]f=O==a f=f and 990447+2528054 or 12336411-(-337045)end else if f<-112947+1569963 then f=212866-(-432678)O=d[A[1033480-1033474]]a=O()else o=z()a=z()V=z()F=1462028939467-60963 d[a]=P[106418+-106417]d[V]=P[314774+-314772]d[o]=P[695927-695924]W=U(449722+-387562)O=d[a]K=d[A[468013+-468012]]k=d[A[-79019-(-79021)]]u=k(W,F)h=K[u]f=O[h]F=28153715883720-265106 O=U(368839+-306659)O=f[O]h=t(-213830+7477691,{A[-603287+603290],a,A[399231-399230];A[-324610+324612],o})W=U(-305412+367557)O=O(f,h)O=d[a]K=d[A[-422088+422089]]o=T(o)k=d[A[-146483-(-146485)]]u=k(W,F)h=K[u]f=O[h]h=M(16102758-(-459300),{A[-546455+546458],a,A[1012553-1012552],A[-703167-(-703169)];V})O=U(782401+-720221)O=f[O]V=T(V)a=T(a)O=O(f,h)O={}f=D[U(-740016-(-802399))]end end else if f<432509+1512789 then if f<1446683-(-294759)then O=U(-349606-(-412055))a=M(-974911+3213485,{A[-1011491+1011493],A[964653-964650];A[1043147-1043143],A[-412628+412633];A[379818+-379812];A[-549803-(-549810)],A[-639439-(-639447)];A[780627-780618]})f=D[O]O=f(a)f=14798033-513851 else O=d[A[-543966+543967]]V=d[A[-252331-(-252333)]]k=-542858+22881655058985 o=d[A[-108593-(-108596)]]K=U(-349966+412069)h=o(K,k)a=V[h]f=O[a]f=f and-179250+13507304 or-1030270+12597203 end else if f<-493200+2490755 then e=U(-276026+338448)f=D[e]g=U(-41319-(-103516))H=D[g]e=f(H)f=U(513221+-450970)D[f]=e f=-208132+10887855 else F=U(-729521-(-791970))f=D[F]p=l(10486541-(-503586),{A[-365709-(-365713)],W,A[664607+-664606],A[-595717-(-595719)]})F=f(p)f=d[A[-289795+289799]]F=d[W]p=nil f[F]=p f=-378759+8543133 end end end else if f<257548+2104935 then if f<212337+2017220 then if f<-8848+2177334 then Z=f m=d[A[45640-45639]]e=U(-273909+336297)w=d[A[160772-160770]]H=30668628235782-(-532931)G=w(e,H)J=m[G]E=u[J]N=not E f=N and 937065+5778669 or 16292724-118711 p=N else f=F and 13099218-66610 or-256575+3565939 end else if f<2724017-460358 then V=U(-594970+657380)k=U(534104+-471642)a=D[V]V=a()a=-636895.5-(-636896)O=V*a a=791793-791792 F=U(19669-(-42691))u=18341935717498-(-804067)f=O%a a=f V=U(331072+-268659)O=D[V]o=d[A[149822+-149821]]h=d[A[-418189-(-418191)]]K=h(k,u)V=o[K]f=O[V]V=.8 o=-752858-(-752859)O=f(a,V,o)V=O h=d[A[395079-395076]]k=d[A[-880766+880767]]u=d[A[-112305+112307]]p=153890+17443222341272 W=u(F,p)K=k[W]o=h[K]f=o and-832026+11089639 or 817919+13263349 O=o else f=true O={f}f=D[U(862532+-799892)]end end else if f<591044+1884916 then if f<1510392-(-904549)then o=d[A[-659642+659643]]a=P[-892841+892842]V=a==o f=V and 3175611-(-287343)or 13573125-(-494479)O=V else k=32514335631119-(-316437)O=d[A[429145-429144]]K=U(964149-901919)V=d[A[914571+-914569]]o=d[A[-82393+82396]]h=o(K,k)a=V[h]f=O[a]O=U(7534+54797)O=f[O]O=O(f)f=2746827-(-283353)end else p=nil F=nil f=8008605-(-155769)end end end end else if f<2911561-(-343562)then if f<-923334+3948590 then if f<304954+2618331 then if f<2323402-(-445234)then if f<514415+2193098 then H=-67513+67513 m=#E f=-478127+5025202 J=m==H else f=14082215-630786 O=d[A[-823771+823777]]a=O()end else if f<1883204-(-1016734)then f=13286421-(-557428)else f=3091163-(-104587)end end else if f<-384387+3391990 then if f<3652578-686818 then f=m f=-603880+15634131 N=J else f=-130652+15493982 end else if f<3463982-447207 then H=621296+21696071068807 m=d[A[-1014171-(-1014172)]]w=d[A[19724-19722]]e=U(-88126+150238)x=-937708+19603428651668 j=11019485343983-859364 g=U(-699233+761709)G=w(e,H)w=U(155955+-93777)J=m[G]E=o[J]m=D[w]G=d[A[-199900-(-199901)]]e=d[A[-372858+372860]]H=e(g,j)w=G[H]J=m[w]g=7043196148441-298506 G=-237681-(-237682)w=37012+-37012 H=U(206003+-143719)e=288920+-288920 m=J(w,G,e)j=U(1102963-1040641)f=E+m w=d[A[119398-119397]]E=f G=d[A[630894+-630892]]e=G(H,g)Y=32719527365782-4370 G=U(672373-610195)m=w[e]J=p[m]w=D[G]e=d[A[69026+-69025]]H=d[A[-382908-(-382910)]]g=H(j,Y)G=e[g]H=415313-415313 m=w[G]e=505149-505146 G=-483186-(-483186)g=504527+17044738403378 w=m(G,e,H)f=J+w J=f Y=U(186178-124050)H=U(-543673+606196)f=J-E w=d[A[206103+-206102]]m=f G=d[A[-275592+275594]]e=G(H,g)f=w[e]e=U(-108313+170875)G=D[e]H=d[A[229251-229250]]g=d[A[393858+-393856]]j=g(Y,x)e=H[j]g=-366552+366554 w=G[e]H=m/g e=E+H G=w(e,J)g=-104601+24537733875003 H=U(-137071+199388)N[f]=G w=d[A[903327+-903326]]G=d[A[645156+-645154]]e=G(H,g)L=951379+3270553256351 x=-675803+2585760683151 f=w[e]Y=U(571801+-509274)e=U(-600935+663113)G=D[e]H=d[A[331278-331277]]g=d[A[430470-430468]]j=g(Y,x)e=H[j]H=.1 B=U(56632-(-5623))w=G[e]Y=d[A[-859136+859137]]J=nil x=d[A[345315+-345313]]e=.1 r=x(B,L)j=Y[r]g=m[j]G=w(e,H,g)H=U(473794-411696)N[f]=G w=d[A[-1045860-(-1045861)]]E=nil G=d[A[-226545+226547]]g=-1024796+365740778438 e=G(H,g)f=w[e]m=nil w=.3 N[f]=w f=304210+11924562 else Z=nil f=234783+3872341 N=nil end end end else if f<3959873-790934 then if f<3672403-572872 then if f<3451221-391470 then f=D[U(142522+-80105)]O={}else O={}f=D[U(57770-(-4372))]end else if f<-593281+3732672 then f=true f=f and 850866+8601074 or 4045+117103 else a={}d[A[-833957-(-833966)]]=a O={}f=D[U(-300513-(-362735))]end end else if f<4081179-884712 then if f<2474651-(-716852)then f=O and 6292621-(-96005)or-41028+12681516 else o=T(o)Z=nil o=nil p=T(p)V=T(V)J=nil h=T(h)W=nil F=T(F)E=nil Z={}f=14567333-(-645056)u=T(u)V=nil k=nil K=T(K)m=T(m)N=nil h=z()F=U(-629648+692121)d[h]=V V=z()k=U(-213239+275479)d[V]=o u=U(-380858-(-443098))K=D[k]k=U(1008005+-945881)E={}W=U(-146886-(-209144))o=K[k]K=z()d[K]=o p=z()k=D[u]u=U(-704724-(-767098))J=-66873-(-66874)o=k[u]u=D[W]W=U(-359408-(-421925))k=u[W]N=z()W=D[F]F=U(-716914+779545)u=W[F]F=z()W=-72500-(-72500)d[F]=W W=-774865+774867 d[p]=W W={}d[N]=Z Z=-201292+201292 m=-160519-(-160775)H=m m=815716+-815715 g=m m=-249070-(-249070)j=g<m m=J-g end else V,K=o(a,V)f=V and 991775+10900802 or 3912826-(-83622)end end end else if f<-35845+3922821 then if f<1013470+2446677 then if f<3093623-(-233355)then if f<3476547-192010 then K=d[A[-134374+134376]]W=U(120676-58233)k=d[A[232036-232033]]F=1718591094740-752820 u=k(W,F)f=-239025+3871357 h=K[u]o=a[h]V=not o O=V else F=d[A[825488+-825484]]p=d[W]f=F[p]f=f and 2767403-769569 or 8505389-341015 end else if f<743061+2637234 then a=a+o O=a<=V K=not h O=K and O K=a>=V K=h and K O=K or O K=-812122+14997908 f=O and K O=695998+3208887 f=f or O else O=d[A[-18585+18586]]K=U(-441719+504020)k=-83305+13937412529859 V=d[A[765555-765553]]o=d[A[607847+-607844]]h=o(K,k)a=V[h]f=O[a]O=U(51519-(-10812))O=f[O]O=O(f)f=330775+14185373 end end else if f<3692131-158330 then if f<3995607-525880 then V=d[A[100969+-100967]]O=V f=14177690-110086 else f=false d[A[-916313-(-916317)]]=f f=95874+12577582 end else if f<762609+2876493 then f=O and 2856142-569316 or-661199+7749491 else f=d[A[-156109+156110]]f=f and-116014+3101221 or 16013723-650393 end end end else if f<4617770-253919 then if f<3975759-(-27943)then if f<3776921-(-188966)then f=14535500-691651 else f=D[U(-919771-(-982112))]O={}end else if f<-547240+4825762 then f=2918225-367863 else f=1342582-(-487568)end end else if f<764222+3878079 then if f<5239381-810942 then f=d[A[120665+-120664]]K=a E=-904481+13880176535136 F=U(182343+-119963)p=32889945715911-(-739084)k=d[A[-336762-(-336764)]]u=d[A[710956+-710953]]N=U(-129368-(-191908))W=u(F,p)O=k[W]W=U(-154847+217260)u=D[W]F=d[A[-42567-(-42569)]]p=d[A[429064-429061]]Z=p(N,E)W=F[Z]k=u[W]W=.3 F=915156-915155 u=k(K,W,F)f[O]=u k=.05 O=U(-498020+560259)K=nil f=D[O]O=f(k)f=-936067+5899426 else Y=33732-33731 m=215733-215732 H=#E J=o(m,H)m=k(E,J)J=nil H=d[N]j=m-Y g=u(j)H[m]=g f=12117892-921272 m=nil end else a=-250814-(-250815)O=d[A[498899+-498898]]f=O+a d[A[1038586+-1038585]]=f O=d[A[-273341+273343]]K=U(-1030176+1092326)W=5677869849468-889129 V=d[A[490516-490513]]k=3529485111415-18956 u=U(-531770+594090)o=d[A[1037298+-1037294]]h=o(K,k)a=V[h]h=d[A[-775398+775401]]K=d[A[-552381-(-552385)]]k=K(u,W)o=h[k]h=d[A[675590+-675589]]V=o..h O[a]=V O=d[A[-914654-(-914659)]]f=O and 3746534-995177 or 14104703-653274 end end end end end else if f<864951+6046526 then if f<191472+5391969 then if f<-596172+5504886 then if f<564094+4196495 then if f<3811906-(-914936)then if f<340866+4360885 then p=14298831219594-921992 F=U(-552688+614986)f=d[A[120634-120632]]E=132117+21125901492824 k=d[A[832327+-832324]]u=d[A[-359119+359123]]W=u(F,p)O=k[W]N=U(-93884+156317)W=U(-262894+325307)u=D[W]F=d[A[886590+-886587]]p=d[A[-846116+846120]]Z=p(N,E)W=F[Z]k=u[W]F=.2 W=.3 u=k(K,W,F)k=.05 f[O]=u O=U(-489433+551672)f=D[O]K=nil O=f(k)f=10412076-585353 else N=d[A[-845033+845040]]E=d[W]Z=N[E]f=not Z f=f and 4212142-(-777052)or-1000545+13421709 end else if f<-741383+5483205 then f=true f=1797263-965282 else f=D[U(360982-298823)]O={}end end else if f<-597619+5475463 then if f<722270+4067541 then f=Z f=1892423-(-333862)F=p else w=w+e g=not H O=w<=G O=g and O g=w>=G g=H and g O=g or O g=13693754-(-739922)f=O and g O=1155553-131449 f=f or O end else if f<848176+4055349 then p=p+Z W=p<=F E=not N W=E and W E=p>=F E=N and E W=E or W E=-584369+1435634 f=W and E W=16161456-206094 f=f or W else E=127013-126513 f=Z<=E f=f and 698809+2310909 or 14382737-(-717829)end end end else if f<4993843-(-110695)then if f<193970+4842602 then if f<5339356-371503 then K=not h a=a+o O=a<=V O=K and O K=a>=V K=h and K O=K or O K=3845666-(-555650)f=O and K O=288318+13442650 f=f or O else f=d[A[295349+-295342]]Z=d[W]e=24848159177178-838824 J=d[A[642815-642814]]m=d[A[-67236+67238]]G=U(-882611+944763)w=m(G,e)E=J[w]N=p[E]f[Z]=N f=-87823+12508987 end else if f<4602172-(-485092)then f=-373872+10690176 else K=372228-372226 h=688115-688114 V=d[A[774931+-774930]]o=V(h,K)V=-597022+597023 a=o==V f=a and 120993+3052280 or-367887+13751320 O=a end end else if f<5981909-421881 then if f<5214399-(-180494)then w=U(893290-830754)Z=d[W]G=164108+3215048688845 E=d[A[-630607-(-630608)]]J=d[A[794516+-794514]]m=J(w,G)N=E[m]p=Z[N]f=p and 796466+7887792 or 2081580-(-144705)F=p else m=f x=-789451+29643271307702 H=d[A[749433+-749432]]g=d[A[674192-674190]]Y=U(966803+-904279)j=g(Y,x)e=H[j]r=19053062697957-889149 G=u[e]x=U(-389888+452396)e=U(-824719+887148)g=d[A[618017-618016]]j=d[A[-82554+82556]]e=G[e]Y=j(x,r)H=g[Y]e=e(G,H)w=not e f=w and 1970786-(-983820)or 9536743-(-636817)J=w end else E=U(1673-(-60585))N=D[E]f=-474569+11986059 E=U(-13856-(-76088))Z=N[E]F=Z end end end else if f<6918787-523735 then if f<6060446-258487 then if f<6569550-825555 then if f<5049546-(-625975)then O=d[A[-1041196+1041197]]a=319693-319692 f=O>a f=f and 542812+10632083 or-664836+1151092 else a=d[A[797107+-797106]]O=#a a=121620-121620 f=O==a f=f and-166210+8261166 or-729131+17408382 end else if f<5726628-(-57805)then h=o O=z()d[O]=h h=O O=z()d[O]=K k=U(274587+-212138)K=O u=t(7677991-926151,{A[493690-493682],h,A[-63036+63039];A[781707+-781703],K})K=T(K)O=D[k]h=T(h)f=10862482-961948 k=O(u)else o=d[A[728142-728136]]f=-816117+8245529 V=o==a O=V end end else if f<-130468+6281824 then if f<6301603-334224 then G=Z==N f=1045101+12164350 w=G else O={}f=D[U(-327558+389870)]a=nil end else if f<7060859-725451 then f=D[U(1001075+-938627)]O={}else O=U(29238-(-32975))f=D[O]F=t(101268+13783327,{})a=d[A[607566-607562]]h=U(290133-227711)W=U(-811640-(-874089))o=D[h]u=D[W]W={u(F)}k={i(W)}u=-276793+276795 K=k[u]h=o(K)o=U(-386322-(-448640))V=a(h,o)a={V()}O=f(i(a))a=O V=d[A[-292758+292763]]O=V f=V and-860319+6648860 or 7789427-360015 end end end else if f<601496+6150175 then if f<94927+6473787 then if f<7212502-743478 then f=d[A[222855+-222845]]V=d[A[-759555-(-759566)]]a[f]=V f=d[A[539802-539790]]V={f(a)}O={i(V)}f=D[U(147742+-85278)]else a=U(90381+-27907)o=-56273+56273 f=D[a]V=d[A[-78562+78570]]a=f(V,o)f=14787908-(-864787)end else if f<683845+6046336 then f=Z f=-65790+14719719 F=p else a=326894+-326893 O=32497-32497 V=a f=827305+8999418 a=.01 o=a a=-416378-(-416378)h=o<a a=O-o end end else if f<7192689-397442 then if f<6432700-(-331805)then V=d[A[-559391-(-559392)]]o=d[A[-624920+624922]]a=V[o]f=a and 10556174-(-505023)or-763209+15987832 O=a else f=584278+11513140 end else p=d[A[746346+-746341]]N=d[W]f=15351877-63963 Z=p(N)F=Z end end end end else if f<8101081-334883 then if f<635721+6622000 then if f<-111508+7210010 then if f<7486087-414685 then if f<7413216-433008 then O=U(172099+-109848)f=D[O]a=U(-699145+761342)O=D[a]a=U(848651-786454)D[a]=f a=U(177415-115164)D[a]=O a=d[A[-715421+715422]]V=a()f=10508564-192260 else O=d[A[987440+-987435]]V=d[A[-658990+658993]]k=8180084610902-(-30603)K=U(930309+-867952)o=d[A[-164185-(-164189)]]h=o(K,k)a=V[h]f=O[a]O=U(152664-90333)O=f[O]O=O(f)f=7060288-902131 end else if f<-44748+7132264 then F=-1025428+1025683 f=d[A[-887326+887327]]W=1010255+-1010255 u=f(W,F)V=o f=-602122+15015569 a[V]=u V=nil else V=d[A[-30198+30199]]h=d[A[596847+-596845]]u=U(1099350-1037240)K=d[A[136602-136599]]W=8918858138776-406623 k=K(u,W)u=U(-490323+552519)o=h[k]W=24791403699697-(-954151)O=V[o]h=d[A[922057-922055]]K=d[A[518408+-518405]]k=K(u,W)o=h[k]V=a[o]f=O~=V O={f}f=D[U(746620-684395)]end end else if f<511545+6669307 then if f<6465318-(-672670)then f=D[U(-908667+970961)]O={}else b=-870384+870386 f=11449710-(-12605)I=L[b]b=d[B]S=I==b X=S end else if f<7455036-237076 then O={}f=D[U(-625913+688120)]else W=24697167121924-(-515816)f=true d[A[-513130+513133]]=f V=d[a]h=d[A[-432542+432543]]u=U(3141-(-59289))K=d[A[842115+-842113]]k=K(u,W)o=h[k]f=710988+12292805 O=V[o]d[A[373899+-373895]]=O o=d[A[-317581-(-317586)]]F=-266413+11481652323727 K=d[A[751614-751613]]W=U(-423018+485530)p=783774+14305481155687 k=d[A[-302849-(-302851)]]u=k(W,F)h=K[u]V=o[h]d[A[999302-999296]]=V h=d[a]F=U(-928992-(-991158))k=d[A[-310912-(-310913)]]u=d[A[-640545-(-640547)]]W=u(F,p)K=k[W]o=h[K]K=n(-225955+1463358,{a,A[486986+-486985],A[-585389-(-585391)];A[960592+-960589]})h=U(-169424+231604)h=o[h]h=h(o,K)end end end else if f<-216131+7679711 then if f<6409549-(-976088)then if f<7282653-9677 then f=d[A[-387104-(-387105)]]F=17375074091577-303775 h=U(756130-693736)a=d[A[-297041+297043]]o=D[h]W=U(-300907-(-363277))O=U(1003118+-940492)K=d[A[-112637-(-112640)]]k=d[A[-609242-(-609246)]]u=k(W,F)W=U(354838-292284)h=K[u]V=o[h]h=.2 o=V(h)K=d[A[-746523-(-746526)]]F=-17415+7150544130312 k=d[A[325984-325980]]u=k(W,F)h=K[u]K=d[A[-921804+921809]]O=f[O]V={[h]=K}O=O(f,a,o,V)f=U(12887-(-49297))f=O[f]f=f(O)f=D[U(-52956+115506)]O={}else f=W k=u f=13849515-(-989963)end else if f<-769934+8191722 then S=686471-686470 s=L[S]X=s f=13391754-848200 else d[A[923099+-923094]]=O f=12829837-189349 a=nil end end else if f<-380431+8044944 then if f<6579026-(-1010594)then k,W=h(K,k)f=k and 1005649+7566531 or 502115+10041375 else K=nil f=-258112+7030655 end else W=T(W)f=8936072-(-40322)u=nil end end end else if f<8398007-(-136439)then if f<857059+7502582 then if f<-831569+8932954 then if f<-820898+8613878 then h,K=V(o,h)f=h and 1405935-604889 or 522689+2643275 else o=607502-607277 V=d[A[-738249-(-738251)]]a=V*o V=2453558877178-776067 O=a+V a=35184371601248-(-487584)V=302394+-302393 f=O%a d[A[403986-403984]]=f a=d[A[1039927-1039924]]O=a~=V f=438542+13363943 end else if f<8683561-368217 then f=856838+15192057 else f=d[A[341158-341157]]f=f and 1538207-(-143134)or-313587+13367010 end end else if f<-835380+9281418 then if f<7982079-(-453280)then a=a+o O=a<=V K=not h O=K and O K=a>=V K=h and K O=K or O K=-894112+11832765 f=O and K O=8911397-464563 f=f or O else s=f b=1023098-1023097 I=L[b]b=false S=I==b f=S and-124786+7296643 or-674802+12137117 X=S end else f=11562268-(-411301)end end else if f<-406373+9282791 then if f<796526+7771889 then if f<8267905-(-288459)then f=O and 111874+14076008 or-1035248+2117940 else a=U(1010652+-948106)O=U(1042401-979927)f=D[O]O=f(a)O={}f=D[U(-981016-(-1043174))]end else if f<9517638-857915 then f=z()d[f]=W u=k W=f Z=d[W]N=d[A[-933613+933616]]p=Z~=N F=p f=p and 643607+6257982 or 15738665-450751 else E=d[W]H=-50257+28970975803651 Z=f e=U(31687+30880)m=d[A[198221+-198220]]w=d[A[1035598+-1035596]]G=w(e,H)J=m[G]e=U(739964-677674)N=E[J]E=U(292074-229645)E=N[E]H=237920+2735296406425 m=d[A[-749287+749288]]w=d[A[346529-346527]]G=w(e,H)J=m[G]E=E(N,J)p=E f=E and-700085+13553634 or 5265192-503047 end end else if f<9624764-567134 then if f<8187111-(-754124)then u=1698292710183-(-542703)a=P[-765997-(-765998)]o=d[A[659369+-659368]]h=d[A[1000255-1000253]]k=U(-442045-(-504280))F=U(765798+-703589)K=h(k,u)V=o[K]p=-623737+5689043963602 K=U(177539-115223)O=a[V]h=D[K]k=d[A[545038+-545037]]u=d[A[-502241+502243]]W=u(F,p)F=-350828+34354305915113 K=k[W]o=h[K]K=d[A[-44567+44568]]W=U(-509186-(-571452))k=d[A[770051+-770049]]u=k(W,F)h=K[u]V=o[h]f=O==V f=f and-892443+10676626 or 9490360-(-777834)else K,W=k(h,K)f=K and 287015-(-297078)or-231415+9632885 end else f=15080899-198185 k=d[K]O=k end end end end end end else if f<-461181+13644050 then if f<831392+10249350 then if f<10781015-469192 then if f<583106+9212791 then if f<660613+8658973 then if f<47463+9190555 then if f<8126697-(-1034786)then J=m Y=J E[J]=Y J=nil f=15817828-605439 else H=U(-18456-(-80707))f=D[H]H=U(846825-784628)D[H]=f f=984567+9695156 end else if f<9175189-(-124952)then X=d[V]O=X f=X and 7736048-(-706968)or-801442+13963828 else f=true f=f and 12370084-566022 or 1255536-423555 end end else if f<9584946-157695 then if f<8471220-(-879164)then V=U(-220436-(-282914))O={}d[A[-282880-(-282887)]]=O f=206804+7572190 a=D[V]K=d[A[46981+-46972]]k={a(K)}V=k[876655-876654]h=k[-137188-(-137191)]o=k[687826-687824]else h=U(-978596-(-1041074))F=U(888620+-826102)f=D[h]u=d[A[277088+-277082]]F=u[F]W={F(u)}u={f(i(W))}K=u[765067-765065]h=u[632012-632011]k=u[-585853-(-585856)]f=-748066+8252859 end else if f<9799320-342359 then O=U(954868+-892629)a=-729837+729842 f=D[O]O=f(a)O=U(-505906-(-568355))a=n(4866932-995973,{A[-408328-(-408329)]})f=D[O]O=f(a)f=-757530+3894466 else f=a d[A[569462-569459]]=f f=327808+9940386 end end end else if f<9477408-(-610483)then if f<10945524-1003954 then if f<8945313-(-907332)then K=not h a=a+o O=a<=V O=K and O K=a>=V K=h and K O=K or O K=876188+13193647 f=O and K O=6964097-191554 f=f or O else o,K=a(V,o)f=o and 5231236-(-545661)or 8504252-(-816582)end else if f<9117309-(-841769)then f=false K=U(112707-50301)d[A[830085-830084]]=f u=477916+6465204142310 O=d[A[-14518+14520]]V=d[A[-939337+939340]]k=1315154116717-(-197111)o=d[A[561592+-561588]]h=o(K,k)a=V[h]o=d[A[808432-808429]]h=d[A[81077-81073]]k=U(766601-703987)K=h(k,u)V=o[K]O[a]=V k=186192+30273426202561 K=U(-296686+359322)O=d[A[649790+-649785]]f=9653189-(-247345)V=d[A[-335981+335984]]F=696348+1709560783616 o=d[A[404172-404168]]h=o(K,k)a=V[h]h=U(-1032509+1094922)W=U(589150+-526924)o=D[h]K=d[A[271798-271795]]k=d[A[258177+-258173]]u=k(W,F)k=-721331+721391 F=-706094+11646343322461 h=K[u]V=o[h]h=914666+-914411 K=-228482-(-228542)o=V(h,K,k)k=-381290+5390410308408 K=U(416398-354145)O[a]=o O=d[A[690661-690659]]V=d[A[699946+-699943]]o=d[A[-999669-(-999673)]]h=o(K,k)a=V[h]h=U(593063+-530650)o=D[h]K=d[A[929288+-929285]]k=d[A[-1001896-(-1001900)]]W=U(-593164+655603)u=k(W,F)k=127419+-127349 h=K[u]V=o[h]K=-969805-(-969835)h=-57250+57290 o=V(h,K,k)O[a]=o K=U(-146748-(-209180))O=d[A[-151120+151126]]k=-899044+3304170520038 V=d[A[-12815-(-12818)]]o=d[A[-479590+479594]]h=o(K,k)a=V[h]V=false O[a]=V a=U(-314120+376598)O=D[a]h=d[A[-198307-(-198314)]]K={O(h)}V=K[487528+-487526]a=K[634538+-634537]o=K[-77651-(-77654)]else f=3376450-179298 h=nil K=nil end end else if f<10199024-(-68355)then if f<973024+9272923 then G=d[A[980325+-980320]]e=G(u)w=not e f=-508773+3463379 J=w else F=U(-694719-(-757312))h=d[A[237099+-237096]]p=765399+22489872153361 k=d[A[-611385-(-611386)]]u=d[A[-428961-(-428963)]]W=u(F,p)f=13066386-(-1014882)K=k[W]o=h[K]h=U(813550+-751121)h=o[h]p=15904664043981-484575 k=d[A[338259-338258]]u=d[A[-895402+895404]]F=U(668791+-606530)W=u(F,p)K=k[W]h=h(o,K)O=h end else f=D[U(132477+-70290)]O={}a=nil end end end else if f<-934365+11744616 then if f<9838940-(-724725)then if f<9655378-(-827001)then if f<15370+10376117 then f=true f=f and 7824100-846186 or-259911+13639192 else O=d[A[531600+-531595]]V=d[A[320616+-320613]]o=d[A[157274+-157270]]K=U(-666276+728618)k=947475+10345539739070 h=o(K,k)a=V[h]f=O[a]f=f and 7964019-919882 or 5776849-(-381308)end else if f<10679158-141322 then K=U(-852536-(-915019))a=d[A[164139+-164138]]V=d[A[928996-928994]]O=a[V]V=d[A[-83716-(-83719)]]k=-52542+7899194497948 o=d[A[89060-89056]]h=o(K,k)a=V[h]f=O[a]f=f and 898495+-259611 or 3816508-(-939892)else a=nil f=D[U(1008385+-946029)]o=nil O={}V=nil end end else if f<784721+9885395 then if f<-50432+10626048 then a=d[A[545375+-545374]]V=d[A[664621-664619]]K=U(-634030-(-696259))k=-279741+7080239534493 O=a[V]V=d[A[230348-230345]]o=d[A[913818+-913814]]h=o(K,k)a=V[h]f=O[a]O=U(-698939+761270)O=f[O]O=O(f)f=747314+9767198 else f=E p=N f=4728273-(-33872)end else if f<9726746-(-1011354)then f=8402+15364287 else O=-914612+914612 a=-628770+629130 V=a a=284944+-284942 o=a f=119640+8298561 a=8806+-8806 h=o<a a=O-o end end end else if f<712934+10242675 then if f<280203+10650213 then if f<-1004288+11875886 then f=true u=U(126535+-64086)V=z()d[V]=f h=z()a=P o=U(1068955-1006482)O=D[o]o=U(-571202-(-633363))f=O[o]K=z()W=M(-257313+13369734,{K})o=z()d[o]=f f=C(8522377-(-39775),{})d[h]=f f=false d[K]=f k=D[u]u=k(W)O=u f=u and 8412240-(-645719)or-862517+15745231 else F=z()d[F]=O Z=407731+-407666 f=d[u]p=693841+-693838 O=f(p,Z)p=z()d[p]=O E=U(-20572+83021)f=541728+-541728 J=M(15619958-(-290722),{})Z=f f=547372+-547372 N=f O=D[E]E={O(J)}f={i(E)}O=-340995-(-340997)E=f f=E[O]e=U(843847-781425)J=f O=U(188047+-125834)f=D[O]m=d[o]G=D[e]e=G(J)G=U(1023409+-961091)w=m(e,G)m={w()}O=f(i(m))m=z()d[m]=O O=344934-344933 w=d[p]G=w w=17725+-17724 e=w w=-849740+849740 H=e<w w=O-e f=4719672-(-156306)end else if f<-277986+11224372 then K=a F=U(-182803+245375)f=d[A[-567772-(-567776)]]k=d[A[-389049-(-389051)]]p=-679217+22188613961101 u=d[A[-1015915-(-1015918)]]W=u(F,p)O=k[W]k=K f[O]=k O=U(326756+-264517)K=nil f=D[O]k=.03 O=f(k)f=8721484-303283 else O=d[A[-209166-(-209171)]]V=d[A[-267556+267559]]K=U(-242283-(-304865))o=d[A[862824-862820]]k=330369+17716697290168 h=o(K,k)a=V[h]f=O[a]O=U(-582842-(-645173))O=f[O]O=O(f)f=10694695-214229 end end else if f<1004623+10047322 then if f<-6385+10970793 then f=d[A[433447-433445]]a=196515+-196514.5 O=f()O=U(-419513-(-481752))f=D[O]O=f(a)f=d[A[262246-262243]]O=f()f=16290741-(-276336)else a=d[A[276211+-276210]]V=d[A[-259643+259645]]O=a[V]V=d[A[-729812-(-729815)]]k=31148617182070-963278 K=U(-183341-(-245775))o=d[A[-801392+801396]]h=o(K,k)a=V[h]f=O[a]f=f and 125122+10444892 or 11165230-650718 end else h=d[A[-44398+44400]]V=f p=869154+23823349327923 F=U(928230+-865795)k=d[A[-30631-(-30634)]]u=d[A[-680915+680919]]W=u(F,p)K=k[W]o=h[K]f=o and 16600978-535510 or 12717505-(-765046)a=o end end end end else if f<418953+12080843 then if f<190315+11566588 then if f<-1003050+12473172 then if f<-262988+11496592 then if f<-690687+11876860 then O=d[A[757363-757362]]a=-622784-(-622785)f=O-a d[A[233257+-233256]]=f K=U(367472+-305300)O=d[A[131668+-131666]]V=d[A[-852915-(-852918)]]k=-982201+11379969085804 u=U(451920-389553)o=d[A[-695979+695983]]h=o(K,k)a=V[h]W=263422+15224678028979 h=d[A[-590016+590019]]K=d[A[-945919-(-945923)]]k=K(u,W)o=h[k]h=d[A[354414-354413]]V=o..h O[a]=V O=d[A[-749030-(-749035)]]f=O and 751950-(-667539)or 76962+568582 else m=#E H=-47232+47232 J=m==H f=J and 384453+16263473 or 5400119-853044 end else if f<11152580-(-295060)then f=-269443+12778037 else f=s O=X f=-200913+13363299 end end else if f<799448+10781239 then if f<-369903+11883117 then f=p O=F f=F and 611704+10261653 or 583003+-455096 else f=D[U(-479479+541579)]O={}end else if f<10778248-(-865249)then O=U(-271399-(-333877))f=D[O]o=d[A[-934616+934617]]h={f(o)}a=h[-879312-(-879314)]f=2890616-(-306536)O=h[-1022761-(-1022762)]o=O V=h[-126829-(-126832)]else W=-195293+32835260806807 V=d[A[-171525+171529]]f=744235+7807187 h=d[A[353672+-353670]]u=U(-214951+277228)K=d[A[-736085-(-736088)]]k=K(u,W)o=h[k]a=V[o]O=a end end end else if f<12803251-614225 then if f<37217+11859102 then if f<11886202-8477 then f=957325+14415364 else h=V f=h and 428100+16146730 or 13980694-(-858784)k=h end else if f<12411565-373949 then O=d[A[966846+-966845]]k=24822501963464-690594 V=d[A[-108627-(-108629)]]o=d[A[-663193-(-663196)]]K=U(987294+-924678)h=o(K,k)a=V[h]f=O[a]f=f and-800902+11598254 or-37966+16265049 else f=d[A[-472505+472506]]f=f and 6182358-(-555462)or-652554+7756250 end end else if f<-403205+12811572 then if f<12723144-406579 then f=3594784-576903 else f=12637893-540475 end else e=-355324+22909373846952 Z=d[A[510428-510427]]m=33097078269537-764461 G=U(142968+-80851)N=d[A[-462524+462526]]J=U(-647165-(-709729))E=N(J,m)f=Z[E]E=U(360619+-298441)N=D[E]J=d[A[864792-864791]]m=d[A[-721186+721188]]w=m(G,e)E=J[w]Z=N[E]E=d[A[-887930-(-887938)]]J=d[A[-5819+5827]]e=U(-167896-(-230341))m=d[A[558880-558872]]N=Z(E,J,m)r=869125+11012377219331 m=-689894+29406126455907 J=U(568403-506314)p[f]=N Z=d[A[-599440+599441]]N=d[A[864680-864678]]E=N(J,m)H=15896253253838-764900 m=12692226718127-991897 f=Z[E]Z=.7 p[f]=Z Z=d[A[-871644+871645]]J=U(1005638+-943006)x=18851498240442-(-358544)N=d[A[802971-802969]]E=N(J,m)f=Z[E]J=U(72102+-9786)E=D[J]m=d[A[954275+-954274]]w=d[A[-530644-(-530646)]]G=w(e,H)J=m[G]G=U(939457-876833)N=E[J]J=d[A[310924+-310923]]m=d[A[778199-778197]]e=8520583891102-(-83681)w=m(G,e)E=J[w]Z=N[E]J=U(975031-912626)m=33818127965233-614062 p[f]=Z Z=d[A[-433485-(-433486)]]N=d[A[862815+-862813]]w=U(-789188-(-851737))E=N(J,m)f=Z[E]Z=false N=U(463905-401701)G=31661271695140-(-899699)p[f]=Z Z=D[N]E=d[A[-1024192+1024193]]e=U(1029315+-967024)J=d[A[-100554-(-100556)]]m=J(w,G)G=894776+26862519601572 H=11561235282421-861422 N=E[m]w=U(1046927+-984519)f=Z[N]E=d[A[200469-200468]]J=d[A[29684+-29682]]m=J(w,G)G=18966772528972-(-879412)w=-208302+16076977965804 N=E[m]m=U(-428-(-62696))Z=f(N)N=d[A[93156-93155]]E=d[A[-75682+75684]]J=E(m,w)f=N[J]E=d[A[227909+-227908]]w=U(-30020-(-92328))J=d[A[259991-259989]]m=J(w,G)N=E[m]Z[f]=N m=U(121727-59119)w=7582812050182-99643 N=d[A[892537+-892536]]E=d[A[-51988-(-51990)]]J=E(m,w)f=N[J]J=U(-239577-(-302093))E=D[J]m=d[A[-1005479+1005480]]w=d[A[271635+-271633]]G=w(e,H)J=m[G]N=E[J]m=-447884+448084 G=-380058+380108 J=-43079+43079 w=-522021+522021 E=N(J,m,w,G)w=8227911821834-809747 Z[f]=E N=d[A[-56755-(-56756)]]m=U(390762+-328346)E=d[A[717859-717857]]H=30614296339933-93742 J=E(m,w)f=N[J]N=true m=U(370565-308416)Z[f]=N N=d[A[-59980+59981]]w=691050+2041709688908 e=U(-701035-(-763289))E=d[A[-487676+487678]]J=E(m,w)f=N[J]J=U(-103541+165719)E=D[J]m=d[A[-505438-(-505439)]]w=d[A[-362756-(-362758)]]G=w(e,H)J=m[G]w=36089-36089 N=E[J]J=-103238+103238 m=-103423-(-103427)E=N(J,m,w)Z[f]=E w=781827+8961302127177 j=34399834937227-(-796423)N=d[A[-219958+219959]]e=-736702+14700139518075 E=d[A[-144419+144421]]g=8486741818965-(-610586)m=U(409423-346995)J=E(m,w)f=N[J]N=-181671-(-182671)Z[f]=N w=15979122247192-(-579320)N=d[A[885647-885646]]E=d[A[218193+-218191]]m=U(15977+46624)J=E(m,w)f=N[J]G=U(377026-314934)E=U(44943-(-17261))N=p Z[f]=N N=D[E]J=d[A[392544+-392543]]m=d[A[160116-160114]]w=m(G,e)E=J[w]G=U(748153-685907)e=-753445+6291267504790 f=N[E]J=d[A[-35419+35420]]H=U(-488795-(-551220))m=d[A[-832288-(-832290)]]w=m(G,e)E=J[w]N=f(E)E=d[A[67428-67427]]J=d[A[-809259+809261]]w=U(-752622+814928)G=19194171639292-(-56557)m=J(w,G)f=E[m]m=U(40373+22143)J=D[m]w=d[A[-472884+472885]]G=d[A[-164120+164122]]e=G(H,g)G=-138689-(-138690)m=w[e]E=J[m]m=44819+-44818 e=-741031+741031 w=-151338+151338 J=E(m,w,G,e)N[f]=J E=d[A[-644760-(-644761)]]w=U(384753-322311)J=d[A[230406-230404]]G=-413193+9026563808884 m=J(w,G)f=E[m]E=498046+-498045 N[f]=E H=U(-529871+592226)G=30886492548066-(-953420)w=U(5595-(-56653))E=d[A[-542902-(-542903)]]J=d[A[-865700+865702]]g=286859+17257907093209 m=J(w,G)f=E[m]J=d[W]w=d[A[-756205-(-756206)]]G=d[A[-197994-(-197996)]]e=G(H,g)m=w[e]E=J[m]w=U(111372-49127)G=25697573875689-(-605909)N[f]=E E=d[A[308088+-308087]]J=d[A[-241918+241920]]m=J(w,G)f=E[m]m=U(728547-666134)J=D[m]w=d[A[-409613+409614]]g=-185152+34321235235246 G=d[A[508893+-508891]]H=U(-542025+604214)e=G(H,g)m=w[e]G=-955783+955784 E=J[m]m=281341+-281340 g=8902803554820-(-249389)w=-136551+136552 J=E(m,w,G)N[f]=J E=d[A[-636636-(-636637)]]G=17314661964071-899497 H=U(847445+-784940)w=U(-54497+116676)J=d[A[348495-348493]]m=J(w,G)f=E[m]m=U(609897+-547484)J=D[m]w=d[A[-856316+856317]]G=d[A[-705117-(-705119)]]e=G(H,g)m=w[e]G=-453720-(-453720)E=J[m]w=408878+-408878 m=-833945-(-833945)J=E(m,w,G)N[f]=J g=U(281668-219161)G=11490462605382-363360 w=U(-399478-(-461972))E=d[A[617944-617943]]J=d[A[313273-313271]]m=J(w,G)G=6978446684183-(-613530)f=E[m]w=U(-973869-(-1036080))E=290730+-290730 N[f]=E E=d[A[837668+-837667]]J=d[A[708943+-708941]]m=J(w,G)Y=713238+8981744578112 f=E[m]E=-702129+702143 N[f]=E w=U(841688+-779523)E=d[A[-395183+395184]]J=d[A[-411102-(-411104)]]G=492033+6815508712036 m=J(w,G)w=U(746520-684204)f=E[m]m=D[w]G=d[A[-261577+261578]]e=d[A[-307388-(-307390)]]H=e(g,j)g=1200200155155-(-803355)w=G[H]J=m[w]H=U(-479005+541173)w=d[A[-341199+341200]]G=d[A[484707+-484705]]e=G(H,g)m=w[e]w=U(312481-249972)E=J[m]N[f]=E E=d[A[966244+-966243]]J=d[A[849429-849427]]e=U(-973477+1036047)G=-568285+19507735514968 m=J(w,G)J=U(-525526-(-587730))f=E[m]H=101849+15111716031907 E=Z N[f]=E E=D[J]m=d[A[761995+-761994]]w=d[A[392918+-392916]]G=w(e,H)H=9720785164374-231080 e=U(-931148-(-993598))J=m[G]f=E[J]m=d[A[-319635-(-319636)]]w=d[A[-922117+922119]]G=w(e,H)J=m[G]E=f(J)H=-150187+11588616773567 e=839021+18141489353618 G=U(85686+-23545)J=d[A[930412+-930411]]m=d[A[910513+-910511]]w=m(G,e)f=J[w]e=U(294811-232322)m=d[A[187924+-187923]]w=d[A[-96984-(-96986)]]G=w(e,H)J=m[G]G=U(2215+60237)E[f]=J J=d[A[-115556-(-115557)]]m=d[A[-998782-(-998784)]]e=594567+1398932729860 w=m(G,e)f=J[w]J=true E[f]=J J=d[A[613424-613423]]j=U(153079+-90648)e=-316943+34218468267085 G=U(-908023-(-970661))m=d[A[-767866-(-767868)]]w=m(G,e)f=J[w]J=false E[f]=J G=U(1059058-996814)J=d[A[689887+-689886]]e=30555390996865-965101 m=d[A[-814457-(-814459)]]w=m(G,e)f=J[w]G=U(-493382-(-555698))w=D[G]e=d[A[-717105-(-717106)]]H=d[A[284932-284930]]g=H(j,Y)G=e[g]m=w[G]j=-271781+10595330554090 G=d[A[756035+-756034]]g=U(-288102-(-350207))e=d[A[54361-54359]]H=e(g,j)w=G[H]e=3598929212661-274026 G=U(114858-52359)J=m[w]E[f]=J J=d[A[-517795+517796]]m=d[A[-244963+244965]]w=m(G,e)f=J[w]j=-884903+6025255308188 J=.3 E[f]=J e=11023455424085-(-247224)J=d[A[787086+-787085]]m=d[A[-736486-(-736488)]]G=U(-837728-(-900016))w=m(G,e)f=J[w]w=U(-433651-(-495829))g=U(131704+-69126)m=D[w]G=d[A[-220324+220325]]e=d[A[260055+-260053]]H=e(g,j)j=-113192+27002578611014 g=U(53789-(-8677))w=G[H]J=m[w]e=905378+-905377 w=.1 G=.1 Y=-777438+20725393982097 m=J(w,G,e)e=12560230821598-(-1026042)E[f]=m J=d[A[-333080-(-333081)]]G=U(201940-139836)m=d[A[443046-443044]]w=m(G,e)m=U(-503122+565625)f=J[w]J=D[m]E[f]=J f=d[A[179928-179924]]J=d[W]G=d[A[994166-994165]]e=d[A[-517627+517629]]H=e(g,j)w=G[H]e=d[A[-447383-(-447384)]]H=d[A[76554-76552]]j=U(212691-150306)g=H(j,Y)Y=U(480095-417638)G=e[g]H=d[A[927225-927224]]g=d[A[-484456-(-484458)]]j=g(Y,x)x=U(939691-877088)e=H[j]g=d[A[-911561+911562]]j=d[A[87559-87557]]Y=j(x,r)H=g[Y]m={[w]=Z;[G]=N;[e]=E,[H]=F}E=nil Z=nil N=nil f[J]=m f=-938838+15155560 end end end else if f<11909857-(-1003136)then if f<13056112-336086 then if f<12725631-96938 then if f<12310819-(-204790)then O={V}f=D[U(-692397+754490)]else R=-949305+949306 d[V]=X b=d[x]I=b+R S=L[I]s=Z+S S=284685+-284429 f=s%S Z=f I=d[Y]S=N+I I=874447-874191 s=S%I f=15583961-(-321948)N=s end else if f<12961792-310927 then f=d[A[-541491-(-541498)]]f=f and-695243+7177076 or 16467197-814502 else f=D[U(266927-204595)]O={}end end else if f<1026951+11831732 then if f<13420660-567102 then j=-937475+11692322743111 E=f m=d[W]G=d[A[-334943-(-334944)]]e=d[A[633046-633044]]g=U(-947526+1009627)H=e(g,j)w=G[H]J=m[w]g=U(313475-250856)j=8771165597983-647467 G=d[A[575535-575534]]e=d[A[-519396-(-519398)]]H=e(g,j)w=G[H]m=U(241551+-179122)m=J[m]m=m(J,w)N=m f=m and 754818+-475634 or 10631088-38608 else F=U(467190+-404741)p=C(15617432-787317,{W,A[-275297+275298];A[-317274-(-317276)]})f=D[F]F=f(p)f=d[A[-696161-(-696165)]]F=nil f[u]=F f=7375571-(-323354)end else s=d[V]f=s and-434850+7855760 or 11927244-(-616310)X=s end end else if f<-1045015+14102414 then if f<14024685-1004017 then if f<13536729-548220 then V=P[968308-968306]a=P[540010+-540009]f=d[A[529749+-529748]]o=f f=o[V]f=f and 10451699-(-956587)or 15674938-629615 else O={}f=D[U(-224325+286847)]a=T(a)end else if f<-261310+13312396 then F=d[W]J=U(-364834+427249)Z=d[A[-135671+135672]]m=18389600896120-(-531707)N=d[A[-130380+130382]]E=N(J,m)p=Z[E]f=F[p]F=f m=-314055+12353599611199 Z=d[A[-832939-(-832940)]]N=d[A[694655-694653]]J=U(678334+-616170)E=N(J,m)p=Z[E]f=F[p]p=f N=d[A[-481407+481411]]E=d[W]Z=N[E]f=not Z f=f and 4682865-(-43154)or 14577569-360847 else f=d[A[-451527-(-451537)]]O=U(264358+-202009)O=f[O]O=O(f)f=82050+14202132 end end else if f<-15042+13150421 then if f<12764614-(-326382)then f=-148430+3285366 else f=true d[A[648481-648480]]=f f=D[U(197854-135527)]O={}end else d[V]=O f=-416276+16322185 end end end end end else if f<-497254+15152929 then if f<239455+13828884 then if f<-751817+14370443 then if f<-825285+14205610 then if f<-743494+14061853 then if f<-890502+14189650 then d[V]=w f=d[V]f=f and 2657837-(-256231)or 4018029-(-710943)else f=17543065-863814 o=1023176-1023144 Z=-440362+440375 V=d[A[195917+-195914]]a=V%o h=d[A[331512-331508]]F=-570814+570816 u=d[A[1030231+-1030229]]J=d[A[43691+-43688]]E=J-a J=-162533+162565 N=E/J p=Z-N W=F^p k=u/W K=h(k)h=4294944702-(-22594)F=-689158-(-689414)o=K%h K=103067+-103065 h=K^a V=o/h Z=-914347+914603 h=d[A[87857+-87853]]W=481217-481216 u=V%W W=4295479677-512381 k=u*W K=h(k)h=d[A[-711744-(-711748)]]k=h(V)o=K+k u=1027703-962167 K=-806723-(-872259)h=o%K k=o-h K=k/u u=-436571+436827 k=h%u W=h-k u=W/F o=nil V=nil F=403094+-402838 W=K%F a=nil p=K-W h=nil K=nil F=p/Z p={k;u,W,F}d[A[-61535-(-61536)]]=p u=nil F=nil k=nil W=nil end else if f<391689+12958187 then a=69252+-69251 O=280246+-280246 V=a f=927547+4035812 a=.005 o=a a=19123-19123 h=o<a a=O-o else O={}f=D[U(-894566-(-956869))]end end else if f<486098+12960843 then if f<-531426+13931098 then V=d[A[351388+-351386]]o=d[A[1037762-1037759]]f=2724910-(-448363)a=V==o O=a else e=321349-321348 H=-714418+714424 f=d[u]G=f(e,H)H=U(260419+-198168)f=U(196310+-134059)D[f]=G e=D[H]H=15252+-15250 f=e>H f=f and 1444395-(-548488)or-474456+9655672 end else if f<-197878+13672865 then f=D[U(-712082-(-774536))]O={}else O=a f=V f=837720+14386903 end end end else if f<-3127+13884510 then if f<13091815-(-698998)then if f<14573029-873104 then f=11266255-(-707314)else f=1563920-(-266230)end else if f<-503511+14346010 then V=d[A[-23108-(-23111)]]o=-949214+949340 a=V*o V=-319073+319330 O=a%V d[A[-289502+289505]]=O f=15045023-(-264573)else V=d[A[461782-461781]]h=d[A[147745+-147743]]W=34427960209000-700361 u=U(16088+46551)K=d[A[-141095-(-141098)]]k=K(u,W)o=h[k]a=V[o]O=a f=a and 10955106-(-799744)or 8403152-(-148270)end end else if f<13554675-(-484398)then if f<-714367+14693013 then O=13613451-638906 V=U(757351-694816)o=10699249-349871 a=V^o f=O-a O=U(-80449+142557)a=f f=O/a O={f}f=D[U(312470-249884)]else f=true d[A[-686076+686077]]=f k=-597696+14707476674944 O=d[A[-570240+570242]]V=d[A[556515-556512]]o=d[A[-848296-(-848300)]]u=10555774421395-226912 W=U(874879+-812373)K=U(-723984+786583)h=o(K,k)k=U(-184410+246598)a=V[h]o=d[A[-395413+395416]]h=d[A[-1043476-(-1043480)]]K=h(k,u)V=o[K]O[a]=V O=d[A[643820-643815]]V=d[A[-264872-(-264875)]]K=U(954369+-891950)o=d[A[662086-662082]]k=4557967742196-314538 h=o(K,k)a=V[h]h=U(-595424+657837)o=D[h]K=d[A[148182-148179]]k=d[A[-474827+474831]]F=14779520684744-358374 u=k(W,F)h=K[u]W=15765020552369-462852 V=o[h]k=88144+-88064 u=U(-156602+218849)h=-184316-(-184396)K=894532-894277 o=V(h,K,k)O[a]=o K=U(-343298-(-405872))O=d[A[-293506+293512]]V=d[A[-648660+648663]]o=d[A[685222+-685218]]k=28171251337897-235371 h=o(K,k)a=V[h]V=true O[a]=V V=M(13007614-607687,{A[-151236-(-151237)];A[658048+-658046],A[-726226+726229],A[427045-427041]})a=U(1088666-1026320)O=D[a]a=O(V)a=z()O=nil d[a]=O V=d[A[956245-956238]]h=d[A[-389878+389881]]F=262838+12931601437903 K=d[A[-403306-(-403310)]]k=K(u,W)o=h[k]h=U(372483-310225)O=V[o]f=D[U(62915+-285)]o=C(406834+7938623,{A[875350-875349];A[-200592-(-200595)],A[-735958-(-735962)];A[-78474+78482],A[371213+-371204];A[852057+-852047];A[-700406-(-700417)];A[-234206+234218];A[-334179-(-334192)],a})V=U(-423887-(-486067))V=O[V]V=V(O,o)d[a]=V o=D[h]K=d[A[626237+-626234]]k=d[A[452194+-452190]]W=U(-944438+1006785)u=k(W,F)h=K[u]O=o[h]h=d[A[-579792+579806]]K=d[a]a=T(a)o=O(h,K)O={}end else f=O and 16403350-896511 or 6886282-896098 end end end else if f<-909324+15240654 then if f<-490967+14677135 then if f<-541930+14623959 then if f<14921014-844052 then O=d[A[-483255-(-483256)]]f=not O f=f and 7033500-(-595193)or 4867413-177581 K=a else o=O O=U(814708+-752230)f=D[O]k=d[A[-876025-(-876029)]]u={f(k)}O=u[-49282-(-49283)]h=u[711818+-711816]f=83441+8892953 K=u[-820573+820576]k=O end else if f<592184+13497119 then O=U(-28078+90317)a=370088+-370087 f=D[O]O=f(a)f=d[A[-816872+816873]]f=f and-281002+11236749 or 16393240-(-173837)else k=U(-189128+251541)K=a O=D[k]u=d[A[-506850+506852]]p=U(852247+-789886)Z=23684443410041-238437 W=d[A[-674394+674397]]F=W(p,Z)p=U(-155246+217817)k=u[F]Z=599680+14216141452123 f=O[k]k=.8 u=.9 O=f(K,k,u)f=d[A[864380-864379]]k=O u=d[A[-1013411-(-1013413)]]W=d[A[698534-698531]]F=W(p,Z)O=u[F]u=k f[O]=u f=d[A[928499+-928495]]p=U(1090724-1028409)Z=30984563954758-(-42006)u=d[A[240705+-240703]]W=d[A[492830+-492827]]F=W(p,Z)O=u[F]u=k f[O]=u O=U(28708+33531)f=D[O]k=nil u=.03 K=nil O=f(u)f=4352882-982946 end end else if f<-803254+15011207 then if f<14206927-13203 then f=3129129-(-240807)a=271868-271867 O=-1010901+1010901 V=a a=.01 o=a a=-130340+130340 h=o<a a=O-o else O=d[A[-953848+953853]]V=d[A[926391-926388]]o=d[A[-402542+402546]]K=U(336951+-274860)k=791376+1099844595376 h=o(K,k)a=V[h]f=O[a]f=f and 11424000-468689 or 9821490-(-658976)end else if f<134126+14109347 then Z=d[A[-176166+176170]]N=d[W]f=Z[N]f=f and-274960+1467771 or 2547729-(-2633)else O={}f=D[U(-213761+276309)]end end end else if f<455090+14039000 then if f<13802547-(-632384)then if f<128964+14304352 then o=o+K u=not k V=o<=h V=u and V u=o>=h u=k and u V=u or V u=6597447-(-477642)f=V and u V=714828+5689548 f=f or V else j=U(44917+17323)g=z()Y=-492305+492405 d[g]=w O=D[j]j=U(-633696+696070)f=O[j]j=-577947+577948 Q=997854+-987854 O=f(j,Y)R=-740252+740252 j=z()d[j]=O B=-368893+368894 Y=543236-543236 x=652915+-652660 f=d[u]O=f(Y,x)Y=z()x=836716+-836715 d[Y]=O f=d[u]r=d[j]L=550855+-550853 S=U(-405687-(-468109))O=f(x,r)x=z()d[x]=O O=d[u]r=O(B,L)O=343869-343868 f=r==O r=z()L=U(152086-89571)d[r]=f O=U(-422742-(-485060))s=D[S]I=d[u]b={I(R,Q)}S=s(i(b))s=U(-230619+293134)f=U(-924453-(-986709))X=S..s f=J[f]B=L..X f=f(J,O,B)B=z()X=M(4691812-(-412449),{u;g,p,o,V,m;r;B,j;x,Y;F})d[B]=f L=U(724800-662351)O=D[L]L={O(X)}f={i(L)}L=f f=d[r]f=f and 539855+8741080 or 13084110-218366 end else if f<-733975+15178351 then a=z()u=U(-961231-(-1023761))W=3585481791506-496013 d[a]=P[-670663-(-670664)]V=d[a]h=d[A[-531850-(-531851)]]p=-532167+19734978298540 K=d[A[19505+-19503]]k=K(u,W)K=U(646745-584429)o=h[k]O=V[o]h=D[K]F=U(-113498-(-176043))k=d[A[893318-893317]]u=d[A[-918866-(-918868)]]W=u(F,p)K=k[W]F=18323599946685-(-273815)W=U(-197000-(-259223))o=h[K]K=d[A[-487491-(-487492)]]k=d[A[945640+-945638]]u=k(W,F)h=K[u]V=o[h]f=O==V f=f and-840150+8095170 or 152962+12850831 else F=U(150480+-88129)p=-102377+26469960941583 a=P[766704+-766703]h=d[A[-818365-(-818366)]]k=d[A[-742431+742433]]u=d[A[868170+-868167]]W=u(F,p)K=k[W]o=h[K]V=not o O=V f=V and 3545636-(-86696)or-783176+4048160 end end else if f<-954738+15570261 then if f<13682484-(-877018)then k=19270214666456-26059 K=U(914726-852226)O=d[A[-138775+138776]]V=d[A[94795+-94793]]o=d[A[221466+-221463]]h=o(K,k)a=V[h]f=O[a]f=f and 2243808-(-196320)or-934676+3964856 else J=U(953226-890746)Z=d[A[597248+-597246]]m=24701048419029-(-784921)N=d[A[-553777+553780]]E=N(J,m)m=U(27691+34753)w=1004156+21111685338090 p=Z[E]F=h[p]N=d[A[536814+-536812]]E=d[A[-254851+254854]]J=E(m,w)f=-752687+8120468 p=U(592077+-529648)Z=N[J]p=F[p]p=p(F,Z)u=p end else f=F and-413889+13268993 or-411803+8110728 end end end end else if f<16051039-459886 then if f<14993463-(-223604)then if f<166103+14830348 then if f<401533+14431284 then if f<14021035-(-746337)then H=-699151+1594608823797 e=-535292+16557288868122 J=d[A[-301689-(-301690)]]m=d[A[-809249+809251]]G=U(-894839-(-957038))w=m(G,e)E=J[w]N=p[E]m=d[A[-611258+611259]]e=U(-637235-(-699471))w=d[A[618357-618355]]G=w(e,H)J=m[G]E=o[J]r=U(93219+-30591)Z=N-E G=18432940863730-610155 e=-1013365+31669005479952 w=U(-613207-(-675318))E=d[A[-763001-(-763002)]]J=d[A[937104+-937102]]m=J(w,G)N=E[m]G=U(-652955-(-715506))f=Z[N]E=d[A[368998-368994]]J=d[W]N=E[J]J=d[A[-282234-(-282235)]]m=d[A[142034+-142032]]Z=f w=m(G,e)G=11315392687932-(-386393)E=J[w]f=N[E]E=d[A[-909143+909144]]j=1390059361574-1004191 J=d[A[-732508+732510]]g=U(957146+-894796)w=U(-577008+639492)m=J(w,G)N=E[m]m=d[W]G=d[A[-691280-(-691281)]]B=586232+12714325812520 e=d[A[-509297+509299]]H=e(g,j)g=U(399060+-336907)w=G[H]J=m[w]G=d[A[278224+-278223]]j=61402+8073248923349 e=d[A[-94258+94260]]H=e(g,j)w=G[H]g=U(4950+57290)H=D[g]j=d[A[961181+-961180]]Y=d[A[216129+-216127]]x=Y(r,B)g=j[x]x=U(326709+-264472)e=H[g]H=e(Z)g=d[A[-554861-(-554862)]]j=d[A[-840470-(-840472)]]r=424153825883-(-376426)Y=j(x,r)e=g[Y]G=H..e m=w..G E=J..m f[N]=E E=d[A[-622370+622374]]J=d[W]N=E[J]e=3444266788038-(-123261)J=d[A[-305100+305101]]G=U(-150003-(-212547))m=d[A[93402-93400]]w=m(G,e)E=J[w]f=N[E]N=f f=N and 929179+3977217 or-307327+3325208 else O=d[A[-844058-(-844059)]]V=d[A[315541+-315539]]o=d[A[-620898+620901]]k=733392121581-241048 K=U(-30759-(-93066))h=o(K,k)a=V[h]f=O[a]f=f and 200558+3201671 or 14149700-(-366448)end else if f<15012830-167217 then f=k and 16805609-654794 or 10583147-620091 else u=U(46416-(-15824))k=O O=D[u]N=U(-185618-(-247876))u=U(-842595+904969)f=O[u]W=U(311464+-249206)u=z()d[u]=f O=D[W]W=U(824389+-762264)f=O[W]p=f Z=D[N]F=Z W=f f=Z and 96133+5483640 or 10965026-(-546464)end end else if f<318732+14735307 then if f<932412+14098737 then p=N f=E f=6459506-(-256228)else f={}d[A[414279+-414277]]=f K=35184372054793-(-34039)f=5772024-882818 O=d[A[-609177+609180]]h=O O=V%K d[A[614776-614772]]=O u=-811184+811439 k=V%u W=U(62223+250)u=97301+-97299 K=k+u d[A[785697+-785692]]=K u=D[W]W=U(-862539+924942)k=u[W]u=k(a)k=U(616937-554840)W=509237-509236 o[V]=k k=197146+-196953 p=-1002004-(-1002005)Z=p p=-157370+157370 N=Z<p p=W-Z F=u end else if f<-238209+15342346 then w=U(-904790-(-967423))E=d[A[-714074-(-714075)]]J=d[A[-304131-(-304133)]]G=-601059+31797896242618 m=J(w,G)f=E[m]E=329677-329676 N[f]=E f=11875854-(-352918)else Y=not j m=m+g J=m<=H J=Y and J Y=m>=H Y=j and Y J=Y or J Y=-705598+9863427 f=J and Y J=2604818-21660 f=f or J end end end else if f<16163528-813342 then if f<15983017-679880 then if f<16212084-927139 then f=O and 162832-(-379542)or 407370+13786739 else f=F and 500727+4653896 or-394097+16442992 end else if f<15766220-457862 then f=d[A[479526-479523]]O=f()f=293617+2786560 else V=d[A[-425940+425943]]o=911478-911477 a=V~=o f=a and 13891648-579007 or 963746+12838739 end end else if f<-708038+16117059 then if f<16321620-949675 then O={}f=D[U(-384861-(-447467))]else f=true f=f and 206006+13204600 or 7998912-784272 end else k=U(-809152+871326)E=33982819398599-(-854537)Z=26591591095817-503211 o=d[A[26260+-26257]]u=16167843317138-(-251862)h=d[A[-1036544+1036548]]K=h(k,u)p=U(563931-501463)V=o[K]O=a[V]V=d[A[547134+-547129]]f=O-V V=f o=U(-952783+1015299)H=14453273764018-(-424344)O=D[o]u=U(-928320+990862)h=d[A[-818364-(-818367)]]W=16607746370651-(-94682)K=d[A[-39724-(-39728)]]k=K(u,W)o=h[k]f=O[o]K=d[A[-608017-(-608023)]]u=d[A[-465381-(-465384)]]W=d[A[977913+-977909]]F=W(p,Z)k=u[F]h=K[k]F=U(-342596+404870)k=d[A[850541+-850538]]N=U(961919-899831)p=-746543+17629873210432 u=d[A[-672668+672672]]W=u(F,p)K=k[W]o=h[K]u=d[A[554943+-554937]]F=d[A[536453-536450]]p=d[A[-344508+344512]]Z=p(N,E)W=F[Z]k=u[W]W=d[A[380878-380875]]F=d[A[736750-736746]]Z=U(1078128-1015633)N=33742133822163-(-883341)m=14679301179168-(-676755)p=F(Z,N)u=W[p]K=k[u]N=10599215693195-(-284092)W=d[A[-418-(-421)]]Z=U(259143-196746)F=d[A[-560643+560647]]p=F(Z,N)e=U(-702349+764550)u=W[p]k=V[u]h=K+k N=U(457725+-395466)E=-185913+27554266089559 u=d[A[-64319+64325]]F=d[A[440202-440199]]p=d[A[-602798-(-602802)]]Z=p(N,E)W=F[Z]k=u[W]Z=U(330349+-268077)W=d[A[-368006+368009]]N=24225719813378-(-976654)F=d[A[55258+-55254]]p=F(Z,N)u=W[p]K=k[u]F=d[A[-290821-(-290827)]]w=U(126035+-63634)Z=d[A[36231-36228]]J=U(-533581-(-595789))N=d[A[578086-578082]]E=N(J,m)p=Z[E]J=-834247+21859818021514 W=F[p]p=d[A[342061+-342058]]Z=d[A[-836907+836911]]E=U(-670061-(-732180))N=Z(E,J)F=p[N]J=628108870353-33197 u=W[F]E=U(-910771+973111)p=d[A[498287+-498284]]Z=d[A[435043+-435039]]N=Z(E,J)F=p[N]W=V[F]E=-556516+26763235864210 k=u+W u=U(771047-708669)O=f(o,h,K,k)f=d[A[791187+-791180]]m=14482171754497-(-533078)h=d[A[335246-335243]]o=O W=33140683696853-(-594291)Z=29931567346095-719678 K=d[A[911010-911006]]k=K(u,W)O=h[k]h=o N=U(-400084+462276)W=17265213485105-(-356150)J=U(-859281-(-921402))f[O]=h f=d[A[410228-410220]]u=U(851972-789748)h=d[A[61794+-61791]]K=d[A[542272+-542268]]k=K(u,W)O=h[k]p=U(-442264-(-504478))k=U(-337786+400302)K=D[k]G=-555580+10363491241237 u=d[A[-1033735-(-1033738)]]W=d[A[194862-194858]]F=W(p,Z)k=u[F]h=K[k]F=d[A[644383+-644380]]p=d[A[-175246+175250]]Z=p(N,E)W=F[Z]N=U(717576-654976)u=o[W]F=d[A[20770+-20767]]p=d[A[-519594+519598]]E=20850695093463-(-59670)Z=p(N,E)W=F[Z]k=u[W]Z=d[A[-328246-(-328249)]]N=d[A[53529-53525]]E=N(J,m)m=777660+9902462645319 J=U(812753-750605)p=Z[E]F=o[p]Z=d[A[-63026-(-63029)]]N=d[A[399188-399184]]E=N(J,m)p=Z[E]W=F[p]Z=d[A[884178-884169]]E=d[A[505996-505993]]J=d[A[494359+-494355]]m=J(w,G)N=E[m]p=Z[N]G=-480967+30901712686844 N=d[A[758121+-758118]]m=U(-714245-(-776641))w=865119+25963823496155 E=d[A[-335859-(-335863)]]J=E(m,w)Z=N[J]J=U(472374-409948)m=24207944384387-(-978053)F=p[Z]u=W+F Z=d[A[-1040857-(-1040860)]]N=d[A[-471710+471714]]E=N(J,m)p=Z[E]F=o[p]Z=d[A[-372614+372617]]J=U(-947112-(-1009524))V=nil N=d[A[636493-636489]]m=16077025893854-(-966496)E=N(J,m)p=Z[E]w=U(-871624+933913)W=F[p]E=d[A[-448330-(-448333)]]J=d[A[-421951-(-421955)]]m=J(w,G)N=E[m]w=U(691227+-628622)Z=o[N]E=d[A[-1020233+1020236]]G=4701347223635-380870 J=d[A[52755-52751]]m=J(w,G)N=E[m]p=Z[N]E=d[A[-42267+42276]]m=d[A[944569-944566]]w=d[A[862655-862651]]G=w(e,H)J=m[G]G=U(193899+-131612)N=E[J]o=nil J=d[A[1020772-1020769]]m=d[A[-980353+980357]]e=32600006297979-822831 w=m(G,e)E=J[w]Z=N[E]F=p+Z K=h(k,u,W,F)f[O]=K f=490624+5499560 end end end else if f<16885310-728436 then if f<16048624-70598 then if f<15055767-(-851503)then if f<-24414+15789312 then f={}V=953440-953439 a=f o=d[A[598790+-598781]]h=o o=240499-240498 K=o o=43915-43915 k=K<o o=V-K f=14790978-377531 else B=T(B)j=T(j)x=T(x)r=T(r)Y=T(Y)f=-523600+5399578 L=nil g=T(g)end else if f<-719041+16658936 then o=752174+1959001 V=U(-1015938+1078417)a=V^o O=4668564-(-335315)f=O-a a=f O=U(-139463-(-201583))f=O/a O={f}f=D[U(-777495+839922)]else h=nil f=12018662-(-489932)k=nil u=nil end end else if f<16593704-450700 then if f<-752126+16809364 then u=nil f=-78225+7583018 W=T(W)else p=-186768+8130975164506 h=d[A[888399+-888397]]k=d[A[-505663+505666]]u=d[A[-371674-(-371678)]]F=U(-1553+64182)W=u(F,p)p=14619563371844-676525 F=U(-372104+434472)K=k[W]o=h[K]f=668750+12813801 k=d[A[117741+-117738]]u=d[A[-702668+702672]]W=u(F,p)h=U(-164020+226449)K=k[W]h=o[h]h=h(o,K)a=h end else Z=U(532369-470036)W=d[A[17614+-17612]]N=26931046780843-384687 J=28640607773868-(-118636)F=d[A[737912-737909]]p=F(Z,N)u=W[p]k=h[u]Z=U(824730-762365)N=-253514+31166254077690 W=d[A[198622+-198620]]F=d[A[580981+-580978]]p=F(Z,N)Z=-491028+16200741116812 u=W[p]f=k[u]u=d[A[943144+-943142]]p=U(372364+-310210)W=d[A[313909-313906]]F=W(p,Z)k=u[F]E=U(-507617-(-570198))F=U(102032-39854)W=D[F]p=d[A[-692771+692773]]Z=d[A[203020-203017]]N=Z(E,J)F=p[N]u=W[F]F=d[A[676385+-676381]]p=d[A[-257384-(-257388)]]Z=d[A[-329532-(-329536)]]W=u(F,p,Z)N=-93471+1372291739550 f[k]=W W=d[A[-363651-(-363653)]]F=d[A[54662+-54659]]Z=U(-199304-(-261862))p=F(Z,N)u=W[p]k=h[u]Z=U(-571401-(-634028))W=d[A[439757+-439755]]N=470986+27847082787549 F=d[A[-365109+365112]]p=F(Z,N)u=W[p]f=k[u]p=U(-165360-(-227981))Z=31944777527214-13715 u=d[A[-19625+19627]]W=d[A[791536-791533]]F=W(p,Z)k=u[F]u=.7 f[k]=u f=170696+9792360 end end else if f<283355+16285785 then if f<757727+15752927 then if f<16507808-286037 then G=d[A[636567+-636566]]g=U(62970-390)E=f e=d[A[-876469+876471]]j=-5709+24445509714628 H=e(g,j)w=G[H]m=u[w]J=not m f=J and 609551+14420700 or 5776526-271121 N=J else f=D[U(-842733+904851)]O={}end else if f<674316+15892178 then f=d[A[-854685-(-854686)]]a=d[A[-258567-(-258569)]]F=770806+28755816984920 h=U(612353-549959)o=D[h]K=d[A[480747-480744]]k=d[A[-617474+617478]]W=U(376806+-314433)u=k(W,F)h=K[u]V=o[h]h=.2 F=-237918+25667958411278 W=U(703049-640502)o=V(h)K=d[A[937056+-937053]]O=U(317431-254805)k=d[A[909077-909073]]O=f[O]u=k(W,F)h=K[u]K=d[A[-179295-(-179300)]]V={[h]=K}O=O(f,a,o,V)f=U(81714+-19530)f=O[f]f=f(O)O={}f=D[U(-746996-(-809443))]else f=D[U(-817360+879504)]O={}end end else if f<17355492-676577 then if f<-639428+17278733 then W=f Z=d[A[403673+-403671]]N=d[A[-34561+34564]]m=25615892802278-719950 J=U(421244+-359150)E=N(J,m)p=Z[E]F=h[p]u=F f=F and 491246+14123071 or 8309731-941950 else u=nil m=z()H=l(-212853+5898676,{m,F;p;K})J={}o=nil k=nil r=U(-245344-(-307842))d[m]=J J=z()d[J]=H K=T(K)g=z()j=U(251413+-189148)Z=nil H={}Y={}Z=718465+20839184691047 d[g]=H H=D[j]E=nil L=U(-1009836+1072164)B=d[g]S=nil x={[r]=B;[L]=S}j=H(Y,x)d[h]=j W=nil D3=1021062+21408318067307 H=M(13628669-655555,{g,m,N,F,p,J})d[V]=H m=T(m)p=T(p)F=T(F)K=U(314904-252351)o=D[K]N=T(N)g=T(g)J=T(J)u=d[h]W=d[V]p=U(-267228+329817)F=W(p,Z)k=u[F]K=U(-880758-(-942991))m=-62701+17037460706282 K=o[K]N=24125394044833-(-648257)Z=U(629086+-566492)K=K(o,k)o=z()d[o]=K E=10478989605127-796152 r=-196187+33475576298303 k=U(705234-642681)K=D[k]W=d[h]F=d[V]B=843666+12736150173592 k=U(-206095-(-268328))p=F(Z,N)k=K[k]u=W[p]J=11415215923269-(-996478)k=k(K,u)K=z()u=U(-347721+410274)d[K]=k k=D[u]N=U(-960171-(-1022311))F=d[h]u=U(-147643-(-209876))p=d[V]u=k[u]H=479064+10242904556361 Z=p(N,E)W=F[Z]u=u(k,W)I=10929329687827-(-591566)k=z()E=U(-920837+983037)Y=U(-396764-(-459202))d[k]=u W=U(-579181+641734)u=D[W]x=2843728016704-225300 W=U(-887532+949765)p=d[h]Z=d[V]N=Z(E,J)W=u[W]F=p[N]W=W(u,F)J=U(-64715+126956)F=d[o]Z=d[h]N=d[V]E=N(J,m)p=Z[E]u=F[p]F=z()d[F]=u Z=U(-924796+987000)m=U(459101-396582)p=D[Z]N=d[h]E=d[V]J=E(m,H)m=U(624685+-562265)Z=N[J]u=p[Z]H=21392851327162-(-740911)N=d[h]E=d[V]J=E(m,H)Z=N[J]p=u(Z)m=6107867339646-315490 J=U(-9056+71194)Z=d[h]N=d[V]E=N(J,m)u=Z[E]m=U(286968-224695)H=25721760435935-(-810986)N=d[h]E=d[V]J=E(m,H)Z=N[J]m=15817068215280-663339 p[u]=Z Z=d[h]J=U(155536-93046)N=d[V]E=N(J,m)u=Z[E]Z=false f3=U(-587379-(-649778))p[u]=Z Z=d[h]J=U(-201541+263671)m=-349912+2662604463023 N=d[V]E=N(J,m)J=U(552929+-490613)u=Z[E]E=D[J]m=d[h]H=d[V]g=H(Y,x)J=m[g]g=U(617758-555266)N=E[J]J=d[h]Y=-429029+23738431059731 m=d[V]H=m(g,Y)E=J[H]m=-240825+11874632516178 Z=N[E]p[u]=Z Z=d[h]J=U(358125-295883)R=U(-845796+908306)N=d[V]E=N(J,m)u=Z[E]Z=-72955+82954 m=10030943942135-(-613448)p[u]=Z Z=d[h]U3=-1029648+18714635278362 J=U(-186998+249541)N=d[V]E=N(J,m)g=-285534+309807127534 u=Z[E]Z=W p[u]=Z N=U(-687315+749519)Z=D[N]z3=19191178173483-(-329405)E=d[h]J=d[V]H=U(999134-936659)m=J(H,g)g=96485+27968717470202 Q=1651155084154-(-73606)N=E[m]H=U(1036799+-974537)u=Z[N]E=d[h]J=d[V]m=J(H,g)x=U(-472381+534648)N=E[m]Z=u(N)H=U(747171-684986)u=z()d[u]=Z g=29551223673823-777759 Z=d[u]E=d[h]J=d[V]m=J(H,g)N=E[m]m=U(680923+-618407)J=D[m]H=d[h]g=d[V]Y=g(x,r)m=H[Y]E=J[m]g=527710-527710 m=-407890+407890 Y=-75134-(-75254)H=-645605-(-645905)r=28975706058652-15080 x=U(-678765-(-740878))J=E(m,H,g,Y)Z[N]=J Z=d[u]E=d[h]H=U(672633+-610376)J=d[V]g=-743840+34608854423700 m=J(H,g)N=E[m]m=U(-459909+522425)J=D[m]H=d[h]g=d[V]Y=g(x,r)S=U(-870778-(-932904))m=H[Y]H=-287962-(-287982)Y=-293930-(-293950)E=J[m]g=-1027644+1027644 m=-546069-(-546069)J=E(m,H,g,Y)Z[N]=J Z=d[u]g=277070+6998186005100 H=U(-726026+788290)E=d[h]J=d[V]x=U(-905211+967671)r=317385+21701116448688 m=J(H,g)N=E[m]m=U(502476-440063)J=D[m]H=d[h]g=d[V]Y=g(x,r)m=H[Y]E=J[m]g=-247369+247394 m=611622+-611607 H=-34257+34272 J=E(m,H,g)Z[N]=J Z=d[u]g=34542957881486-(-710215)H=U(-313683-(-376027))E=d[h]J=d[V]m=J(H,g)g=23739055907112-(-690694)N=E[m]E=.1 Z[N]=E Z=d[u]Y=10282591889547-(-1010217)E=d[h]H=U(314493-251868)J=d[V]m=J(H,g)N=E[m]E=731547+-731547 Z[N]=E Z=d[u]r=U(430157-367534)E=d[h]g=32490977538592-177927 H=U(-1015560+1077751)J=d[V]m=J(H,g)N=E[m]E=p Z[N]=E g=U(829853+-767352)E=U(967857+-905653)N=D[E]J=d[h]m=d[V]H=m(g,Y)E=J[H]Z=N[E]Y=-1006975+19546170654988 J=d[h]g=U(173804+-111677)m=d[V]H=m(g,Y)E=J[H]Y=563169+15996341290295 g=U(860483-798223)N=Z(E)Z=z()d[Z]=N N=d[Z]J=d[h]m=d[V]H=m(g,Y)E=J[H]H=U(-318426-(-380919))m=D[H]g=d[h]Y=d[V]x=Y(r,B)H=g[x]J=m[H]x=U(404054-341585)Y=D[x]r=d[h]B=d[V]L=B(S,I)x=r[L]g=Y[x]L=U(545530+-483117)B=D[L]S=d[h]x=159363+-159363 I=d[V]b=I(R,Q)I=-549463+549513 L=S[b]r=B[L]S=107914-107904 L=427513+-427483 b=336880+1677173268252 B={r(L,S,I)}Y=g(x,i(B))r=U(15820-(-46649))x=D[r]B=d[h]I=U(1098787-1036235)L=d[V]Q=U(1041727+-979556)S=L(I,b)r=B[S]S=U(199899-137486)g=x[r]r=-744428.5-(-744429)L=D[S]I=d[h]b=d[V]R=b(Q,D3)S=I[R]B=L[S]I=878910-878900 b=996235+-996155 S=-384386+384436 L={B(S,I,b)}D3=U(247220+-184739)x=g(r,i(L))B=U(634+61835)r=D[B]L=d[h]S=d[V]R=-888793+13066372966301 b=U(1075854-1013418)I=S(b,R)B=L[I]I=U(-674253-(-736666))g=r[B]B=858278+-858277 S=D[I]b=d[h]R=d[V]Q=R(D3,U3)I=b[Q]L=S[I]I=8961+-8931 R=-417711-(-417761)b=717678-717668 S={L(I,b,R)}r={g(B,i(S))}H={Y;x,i(r)}m=J(H)N[E]=m N=d[Z]J=d[h]Y=265573+31651223874605 g=U(-485710-(-547944))m=d[V]H=m(g,Y)Y=34459224483735-321769 E=J[H]J=77046-77001 N[E]=J N=d[Z]g=U(299830+-237371)J=d[h]m=d[V]H=m(g,Y)E=J[H]J=d[u]N[E]=J J=t(13793470-119394,{u;h;V;Z})E=U(503350+-441004)V3=U(-140344+202716)x=-641963+15091920250654 N=D[E]E=N(J)J=U(-869142-(-931346))E=D[J]Y=U(-22434-(-84731))m=d[h]H=d[V]B=907871+3645977242690 g=H(Y,x)J=m[g]N=E[J]Y=U(-596634-(-659226))x=27485104433619-(-968747)S=29430136009396-(-410324)m=d[h]H=d[V]g=H(Y,x)J=m[g]g=U(235558+-173262)E=N(J)J=d[h]Y=393901+25032340679387 m=d[V]O3=29793446501920-(-284689)H=m(g,Y)N=J[H]H=U(713018+-650654)m=D[H]g=d[h]Y=d[V]r=U(1051167-988872)x=Y(r,B)H=g[x]J=m[H]H=-140574-(-140574)g=-384869-(-384881)r=35063285399495-(-229376)m=J(H,g)g=U(-434382+496703)E[N]=m J=d[h]Y=4175365564810-(-7694)m=d[V]H=m(g,Y)N=J[H]L=U(-727478-(-789801))m=U(696036+-633832)J=d[u]E[N]=J J=D[m]H=d[h]x=U(659732-597598)g=d[V]Y=g(x,r)m=H[Y]N=J[m]x=U(804791-742656)r=-725197+3955785717759 H=d[h]g=d[V]Y=g(x,r)x=U(-143872-(-206482))m=H[Y]J=N(m)N=z()d[N]=J J=d[N]I=23221469630140-(-744321)H=d[h]g=d[V]r=487023+32144082652169 Y=g(x,r)m=H[Y]Y=U(706291+-643878)g=D[Y]x=d[h]r=d[V]B=r(L,S)Y=x[B]A3=20917931324567-(-160117)x=-517768+517768 H=g[Y]r=-778676+778876 Y=-175392-(-175492)g=H(Y,x,r)x=U(-396646+458753)J[m]=g J=d[N]r=-613487+2246989602949 H=d[h]g=d[V]S=U(-864061-(-926617))Y=g(x,r)x=U(-576679+638788)m=H[Y]H=-986458-(-986460)r=31568564749628-35792 J[m]=H J=d[N]H=d[h]g=d[V]Y=g(x,r)x=U(339092-276776)m=H[Y]Y=D[x]r=d[h]B=d[V]L=B(S,I)x=r[L]I=32862648889388-(-887706)g=Y[x]L=U(771001+-708360)S=9245175220019-(-51614)x=d[h]r=d[V]B=r(L,S)Y=x[B]r=1042868+18085308331825 H=g[Y]J[m]=H x=U(-49871+112334)J=d[N]b=370378+10966158355752 H=d[h]g=d[V]Y=g(x,r)m=H[Y]H=d[u]J[m]=H H=U(146602+-84398)B=1027425+22580055833521 m=D[H]g=d[h]Y=d[V]r=U(568887-506573)x=Y(r,B)B=-364742+32984232234181 H=g[x]J=m[H]g=d[h]r=U(-1024908+1087260)Y=d[V]S=U(-132812+195007)x=Y(r,B)H=g[x]m=J(H)J=z()r=U(479461-417242)B=131780+15391914498363 d[J]=m m=d[J]g=d[h]Y=d[V]u3=-45020+28806923166786 x=Y(r,B)H=g[x]x=U(-609263-(-671779))Y=D[x]r=d[h]B=d[V]L=B(S,I)B=332466+-332466 x=r[L]L=283321+-283276 g=Y[x]x=-311672-(-311673)r=59133-59133 Y=g(x,r,B,L)I=6505+31388256493487 B=17346028628830-(-783407)m[H]=Y m=d[J]r=U(377375+-315037)S=U(784770+-722158)g=d[h]Y=d[V]x=Y(r,B)H=g[x]x=U(929310-866794)Y=D[x]r=d[h]B=d[V]L=B(S,I)x=r[L]r=120972-120972 g=Y[x]x=7263+-7263 B=-687899-(-687899)L=-1046122-(-1046127)Y=g(x,r,B,L)m[H]=Y m=d[J]r=U(996359-934078)B=-253376+10414428942513 S=U(-554594-(-616924))g=d[h]Y=d[V]x=Y(r,B)B=-1005323+28275360713337 H=g[x]g=-716183+716184 m[H]=g r=U(-246556-(-309047))m=d[J]g=d[h]Y=d[V]x=Y(r,B)H=g[x]L=537914+33039411119839 B=U(-604012+666349)Y=d[h]x=d[V]r=x(B,L)g=Y[r]m[H]=g B=12091601698997-(-595273)m=d[J]r=U(-83123-(-145260))g=d[h]I=14499306691151-(-16)Y=d[V]x=Y(r,B)H=g[x]x=U(73476-11063)Y=D[x]r=d[h]B=d[V]L=B(S,I)B=-544273-(-544528)x=r[L]r=-153400+153655 g=Y[x]x=802673-802418 Y=g(x,r,B)B=10921412469032-822603 m[H]=Y r=U(-798728-(-861365))m=d[J]g=d[h]Y=d[V]x=Y(r,B)I=U(-1030847+1092994)H=g[x]g=658358-658334 m[H]=g B=-978888+30806237538257 m=d[J]g=d[h]Y=d[V]r=U(317457-254815)x=Y(r,B)H=g[x]r=U(182149-119833)x=D[r]C3=U(-832325+894866)B=d[h]L=d[V]S=L(I,b)r=B[S]I=438616+10196263264564 Y=x[r]r=d[h]S=U(-608573+670719)B=d[V]L=B(S,I)x=r[L]r=U(-584396+646648)g=Y[x]m[H]=g I=U(746531-684354)m=d[J]g=d[h]B=-321374+20444366048398 Y=d[V]b=-432926+33154772440940 x=Y(r,B)H=g[x]r=U(-503160-(-565476))x=D[r]B=d[h]L=d[V]S=L(I,b)I=25288184162847-850976 r=B[S]S=U(743024+-680822)R=2616144800012-681034 Y=x[r]r=d[h]B=d[V]L=B(S,I)Q=U(-303075-(-365278))S=U(612906+-550777)x=r[L]B=12745098463409-(-560765)g=Y[x]r=U(402704+-340378)m[H]=g m=d[J]c3=U(523461+-461185)g=d[h]Y=d[V]I=23002740112020-(-880451)x=Y(r,B)H=g[x]x=U(-333302-(-395715))Y=D[x]r=d[h]B=d[V]L=B(S,I)x=r[L]g=Y[x]r=-969229-(-969229)x=371496-371396 B=901075+-900875 Y=g(x,r,B)r=U(985876+-923563)m[H]=Y m=d[J]B=703754+28934160758679 g=d[h]Y=d[V]x=Y(r,B)H=g[x]g=.3 B=16920464478599-(-118080)E=nil m[H]=g r=U(-724062-(-786364))m=d[J]g=d[h]Y=d[V]x=Y(r,B)H=g[x]L=874951+17127417972064 g=d[u]m[H]=g B=U(277985-215419)g=v(4700759-380586,{J;h;V})H=U(-835558+897904)m=D[H]H=m(g)g=U(-370937+433141)H=D[g]Y=d[h]x=d[V]r=x(B,L)B=U(578154-515796)g=Y[r]k3=52480+13078261304010 m=H[g]Y=d[h]L=35136934609715-(-834742)x=d[V]r=x(B,L)b=5164516110924-(-1005336)g=Y[r]H=m(g)m=z()d[m]=H B=U(52957-(-9545))H=d[m]I=U(764070+-701624)L=429806+10264367825853 Y=d[h]x=d[V]r=x(B,L)g=Y[r]r=U(-1010486+1073002)x=D[r]B=d[h]L=d[V]S=L(I,b)r=B[S]B=-120466-(-120446)L=-613781-(-613781)b=28349677422132-(-208221)Y=x[r]r=-600581-(-600582)S=887847+-887807 x=Y(r,B,L,S)I=U(813941+-751539)H[g]=x H=d[m]B=U(856015-793502)L=-183828+9197738811087 Y=d[h]x=d[V]r=x(B,L)g=Y[r]r=U(-331254-(-393770))x=D[r]B=d[h]L=d[V]S=L(I,b)r=B[S]L=-192691+192691 S=686229+-686174 B=977702+-977692 Y=x[r]r=659071+-659071 x=Y(r,B,L,S)H[g]=x b=-384754+6997598776236 L=-840945+27744574818152 B=U(-41392-(-103754))H=d[m]Y=d[h]x=d[V]r=x(B,L)D3=33513550689240-(-231709)g=Y[r]r=U(862307-799894)I=U(994538-932012)x=D[r]B=d[h]L=d[V]S=L(I,b)r=B[S]Y=x[r]S=25422851051627-(-597459)L=411034-410964 r=-650395-(-650435)B=-893663-(-893693)x=Y(r,B,L)H[g]=x B=U(693405+-631113)H=d[m]Y=d[h]x=d[V]b=-13718+4761104580159 L=8557220495172-323508 r=x(B,L)g=Y[r]x=d[h]r=d[V]L=U(-658802-(-721371))B=r(L,S)L=124754+24343627695349 Y=x[B]B=U(-522102+584421)H[g]=Y H=d[m]Y=d[h]I=U(540601+-478220)x=d[V]r=x(B,L)g=Y[r]r=U(-306146+368559)x=D[r]B=d[h]L=d[V]M3=144502+25195641698654 S=L(I,b)r=B[S]L=16665+-16410 Y=x[r]r=12263+-12008 B=24928+-24673 x=Y(r,B,L)L=652908438558-205550 H[g]=x H=d[m]b=U(696469-634145)B=U(369647-307115)Y=d[h]x=d[V]r=x(B,L)g=Y[r]Y=-940026-(-940042)H[g]=Y B=U(563970-501760)L=-227055+17434615649957 H=d[m]Y=d[h]x=d[V]r=x(B,L)g=Y[r]B=U(405041-342725)r=D[B]L=d[h]S=d[V]I=S(b,R)B=L[I]x=r[B]b=12744509607884-(-935778)B=d[h]I=U(977614+-915508)L=d[V]S=L(I,b)r=B[S]Y=x[r]H[g]=Y H=d[m]Y=d[h]L=31933922819546-705476 b=23733820359342-890755 B=U(-556775-(-619304))x=d[V]r=x(B,L)g=Y[r]Y=d[u]H[g]=Y Y=U(23680-(-38524))g=D[Y]x=d[h]r=d[V]S=534550+13537555230857 L=U(16664-(-45824))B=r(L,S)Y=x[B]L=U(-633567+695699)H=g[Y]S=84797+8366374913018 x=d[h]o3=26926791945222-97036 r=d[V]I=U(742668+-680078)B=r(L,S)Y=x[B]g=H(Y)Y=d[h]L=7715709195253-443885 x=d[V]B=U(454694+-392308)r=x(B,L)H=Y[r]r=U(-810191+872555)x=D[r]B=d[h]L=d[V]R=-124957+28688849771596 S=L(I,b)r=B[S]Y=x[r]B=816824-816816 r=-859094-(-859094)x=Y(r,B)g[H]=x Y=d[h]B=U(-340370+402828)L=-443276+28810741168116 x=d[V]r=x(B,L)l3=4080086089385-227134 I=5686108484677-(-169490)x=U(-912249+974453)S=U(-873597-(-936118))H=Y[r]Y=d[m]g[H]=Y Y=D[x]r=d[h]B=d[V]L=B(S,I)S=U(555911-493441)x=r[L]H=Y[x]b=U(853929-791581)r=d[h]B=d[V]I=13837631682825-991198 L=B(S,I)x=r[L]Y=H(x)L=U(626104+-563822)x=d[h]S=6371468415832-755650 r=d[V]B=r(L,S)H=x[B]B=U(917456-855043)r=D[B]L=d[h]S=d[V]I=S(b,R)B=L[I]x=r[B]L=-547787-(-547847)S=777592-777472 O={}B=1034908+-1034828 b=8323+16386132065611 a3=31518082522835-533887 r=x(B,L,S)I=U(33456+29026)S=116036+7587419932809 Y[H]=r x=d[h]r=d[V]L=U(470821+-408522)B=r(L,S)H=x[B]x=157730+-157728 Y[H]=x L=U(1048350-985785)x=d[h]S=-576512+23291932833374 r=d[V]B=r(L,S)r=U(991101-928897)H=x[B]x=d[m]Y[H]=x x=D[r]B=d[h]L=d[V]S=L(I,b)r=B[S]H=x[r]B=d[h]b=5292993650920-(-764088)I=U(503463-441152)L=d[V]S=L(I,b)r=B[S]I=U(608250+-545875)x=H(r)H=z()b=711484+1987735087201 d[H]=x x=d[H]B=d[h]L=d[V]S=L(I,b)r=B[S]S=U(97880+-35364)L=D[S]I=d[h]b=d[V]R=b(Q,D3)S=I[R]R=-413755-(-413765)Q=U(345016-282843)I=-260706+260716 b=822353+-822353 B=L[S]S=358655-358655 L=B(S,I,b,R)b=199943+5245557554307 x[r]=L x=d[H]B=d[h]I=U(-463612+526221)L=d[V]S=L(I,b)r=B[S]S=U(-623943-(-686459))L=D[S]I=d[h]P3=U(47001+15399)b=d[V]D3=12252104856559-802214 R=b(Q,D3)S=I[R]B=L[S]I=993883+-993908 S=1002253+-1002252 b=694807.5-694807 R=-268758+268753 L=B(S,I,b,R)Q=U(661531-599139)i3=8056171020914-(-117813)I=U(-129962+192385)x[r]=L x=d[H]B=d[h]L=d[V]b=-928230+3493696860224 S=L(I,b)r=B[S]S=U(-892416-(-954829))D3=14443295832479-(-549030)L=D[S]I=d[h]b=d[V]R=b(Q,D3)S=I[R]B=L[S]b=278185-278125 S=-544214+544469 I=-724509-(-724569)L=B(S,I,b)x[r]=L b=401380+5417409178102 x=d[H]D3=10600150599261-94997 B=d[h]I=U(148131-85792)L=d[V]S=L(I,b)R=21440895648765-859389 r=B[S]I=U(-199499-(-261883))b=447027+31238269462175 B=-751432-(-751432)x[r]=B x=d[H]B=d[h]L=d[V]S=L(I,b)r=B[S]B=d[m]x[r]=B B=U(1071396-1009192)b=U(411742+-349208)r=D[B]L=d[h]S=d[V]I=S(b,R)B=L[I]b=U(469328-406975)x=r[B]R=13974629173492-(-577655)L=d[h]S=d[V]I=S(b,R)B=L[I]r=x(B)b=-335760+21476749805216 I=U(-958736-(-1020899))B=d[h]L=d[V]Q=U(780805-718589)S=L(I,b)x=B[S]S=U(-935815+998179)L=D[S]I=d[h]b=d[V]R=b(Q,D3)S=I[R]B=L[S]S=621837+-621836 I=-218791-(-218791)L=B(S,I)R=U(-456716+519255)D3=-85999+34874168332126 r[x]=L B=d[h]b=590384+18735733727204 I=U(-869020+931588)L=d[V]S=L(I,b)Q=22129657756476-54012 x=B[S]L=U(-406102+468306)B=d[H]r[x]=B B=D[L]S=d[h]I=d[V]b=I(R,Q)L=S[b]Q=282653+28034765644513 x=B[L]S=d[h]I=d[V]R=U(359440-297026)b=I(R,Q)L=S[b]Q=714779+21351877738171 R=U(-654955+717167)B=x(L)x=z()d[x]=B B=d[x]S=d[h]I=d[V]b=I(R,Q)L=S[b]Q=U(-930586+993203)I=d[h]b=d[V]R=b(Q,D3)S=I[R]B[L]=S B=d[x]S=d[h]I=d[V]Q=24784316741588-805567 R=U(-974484+1037059)b=I(R,Q)L=S[b]Q=34889433491993-(-726365)S=false B[L]=S B=d[x]S=d[h]R=U(-955511+1017865)I=d[V]b=I(R,Q)L=S[b]R=U(474149-411833)b=D[R]Q=d[h]D3=d[V]U3=D3(f3,i3)f3=-363199+32500025050589 R=Q[U3]I=b[R]R=d[h]Q=d[V]U3=U(44893+17705)D3=Q(U3,f3)b=R[D3]Q=806545+23438880791569 S=I[b]R=U(282047+-219463)B[L]=S B=d[x]S=d[h]I=d[V]b=I(R,Q)D3=2092139236428-(-948098)Q=709232+1682539065503 L=S[b]S=-8509-(-18507)R=U(73262-10841)B[L]=S i3=9679559431060-(-802311)f3=U(303116-240663)B=d[x]S=d[h]I=d[V]b=I(R,Q)R=U(501804-439417)L=S[b]S=false Q=-305311+3001761558036 B[L]=S B=d[x]S=d[h]I=d[V]b=I(R,Q)L=S[b]S=W Q=U(-168554-(-230747))B[L]=S S=U(-292106-(-354310))L=D[S]I=d[h]b=d[V]R=b(Q,D3)S=I[R]B=L[S]D3=8054008091327-656409 Q=U(316059-253734)I=d[h]b=d[V]R=b(Q,D3)Q=U(166225-104102)S=I[R]L=B(S)B=z()D3=855349+31690610044016 d[B]=L L=d[B]I=d[h]b=d[V]R=b(Q,D3)S=I[R]R=U(-52406-(-114922))b=D[R]Q=d[h]D3=d[V]U3=D3(f3,i3)D3=-412394+412394 g=nil R=Q[U3]Q=398294+-398144 I=b[R]R=-372490+372490 f3=U(-810315-(-872892))U3=-663990-(-664050)b=I(R,Q,D3,U3)D3=31345938706870-(-984910)L[S]=b L=d[B]I=d[h]b=d[V]Q=U(333346-270957)R=b(Q,D3)i3=12892371809169-941086 S=I[R]R=U(371770-309254)b=D[R]Q=d[h]D3=d[V]U3=D3(f3,i3)R=Q[U3]I=b[R]U3=-340844-(-340994)R=-307785+307785 D3=-415207+415207 Q=643830+-643810 b=I(R,Q,D3,U3)L[S]=b D3=90623+14972554557757 L=d[B]Q=U(654425-591866)I=d[h]b=d[V]R=b(Q,D3)S=I[R]R=U(623129+-560716)i3=-529937+33333676020403 b=D[R]f3=U(-516186-(-578392))Q=d[h]D3=d[V]U3=D3(f3,i3)R=Q[U3]I=b[R]D3=-615967+615992 Q=-191767+191782 R=-796158+796173 b=I(R,Q,D3)L[S]=b L=d[B]Q=U(637902-575507)I=d[h]D3=453434+11221549230383 b=d[V]R=b(Q,D3)S=I[R]r=nil I=.1 Q=U(1056522-994272)L[S]=I L=d[B]J=T(J)I=d[h]D3=-767797+20218113186811 b=d[V]R=b(Q,D3)S=I[R]I=481215-481215 Q=U(-975816+1038320)L[S]=I D3=444763+10401406994832 L=d[B]I=d[h]f3=U(-146217-(-208703))b=d[V]U3=1042058+14715244573754 R=b(Q,D3)D3=U(-121518-(-183995))S=I[R]I=d[x]L[S]=I I=U(-260253+322457)S=D[I]b=d[h]R=d[V]Q=R(D3,U3)I=b[Q]L=S[I]D3=U(1588-(-60794))b=d[h]i3=10769143475295-39113 U3=873637+34661407926887 R=d[V]Q=R(D3,U3)I=b[Q]S=L(I)Q=U(248317+-185850)Y=nil I=d[h]D3=15818817470155-434693 b=d[V]R=b(Q,D3)L=I[R]R=U(824941-762448)b=D[R]Q=d[h]D3=d[V]U3=D3(f3,i3)R=Q[U3]U3=U(499000+-436531)I=b[R]D3=D[U3]f3=d[h]i3=d[V]y3=i3(P3,A3)U3=f3[y3]Q=D3[U3]U3=642232-642232 y3=U(283109-220696)i3=D[y3]P3=d[h]A3=d[V]d3=A3(c3,O3)y3=P3[d3]P3=-546019+546029 f3=i3[y3]O3=U(-283057-(-345361))d3=77845+32245892827794 A3=915113+-915063 y3=686996-686966 i3={f3(y3,P3,A3)}D3=Q(U3,i(i3))A3=U(-267787+330325)f3=U(730207-667738)U3=D[f3]i3=d[h]n3=U(419755+-357222)y3=d[V]P3=y3(A3,d3)f3=i3[P3]P3=U(657551+-595138)Q=U3[f3]f3=-70438.5-(-70439)y3=D[P3]A3=d[h]d3=d[V]c3=d3(O3,a3)P3=A3[c3]c3=13344808532597-(-482769)i3=y3[P3]P3=-705501+705551 d3=-463133+463213 A3=-411785-(-411795)y3={i3(P3,A3,d3)}U3=Q(f3,i(y3))i3=U(-847520-(-909989))d3=U(-577430-(-639647))f3=D[i3]y3=d[h]a3=U(-864326+926791)P3=d[V]A3=P3(d3,c3)i3=y3[A3]A3=U(-465904-(-528317))Q=f3[i3]P3=D[A3]i3=641753+-641752 d3=d[h]c3=d[V]O3=c3(a3,z3)A3=d3[O3]c3=1037496+-1037446 y3=P3[A3]A3=119408-119378 d3=561716-561706 P3={y3(A3,d3,c3)}f3={Q(i3,i(P3))}R={D3,U3,i(f3)}D3=-779706+24368476590605 b=I(R)S[L]=b y3=26937145588200-(-210711)I=d[h]Q=U(988803-926246)b=d[V]R=b(Q,D3)U3=U(-245756+308119)A3=24748399584082-325198 L=I[R]f3=-819499+18880975479683 I=797624+-797579 S[L]=I I=d[h]D3=502908+34696686965408 b=d[V]Q=U(263455-201119)i3=U(-738912+801161)R=b(Q,D3)L=I[R]I=d[B]b=U(601273-539069)S[L]=I I=D[b]R=d[h]Q=d[V]D3=Q(U3,f3)U3=U(757745-695649)f3=13968419025927-(-632161)b=R[D3]L=I[b]R=d[h]Q=d[V]D3=Q(U3,f3)b=R[D3]U3=570050+34401749011409 I=L(b)b=d[h]R=d[V]D3=U(279032-216698)Q=R(D3,U3)L=b[Q]Q=U(-158691+221055)R=D[Q]D3=d[h]S=nil U3=d[V]f3=U3(i3,y3)U3=-281956+11284072522218 Q=D3[f3]b=R[Q]D3=-145735-(-145747)a3=217152232502-(-582703)Q=-638398+638398 R=b(Q,D3)I[L]=R b=d[h]D3=U(-448936+511111)R=d[V]i3=22656258738637-(-335721)f3=U(-453015-(-515535))Q=R(D3,U3)L=b[Q]b=d[B]c3=-505613+5162664673393 R=U(44517+17687)I[L]=b b=D[R]Q=d[h]D3=d[V]U3=D3(f3,i3)R=Q[U3]f3=U(-26517+88660)L=b[R]Q=d[h]D3=d[V]i3=-48619+28619685622266 U3=D3(f3,i3)R=Q[U3]b=L(R)L=z()d[L]=b f3=U(-311450-(-373655))b=d[L]Q=d[h]d3=-978578+14436867360980 i3=14285833621089-128101 D3=d[V]U3=D3(f3,i3)R=Q[U3]U3=U(89784-27371)D3=D[U3]f3=d[h]i3=d[V]P3=U(140172+-77793)y3=i3(P3,A3)U3=f3[y3]Q=D3[U3]f3=93713-93713 U3=-375068+375168 y3=-978708+34905993850514 i3=-881109-(-881309)D3=Q(U3,f3,i3)i3=1489321725016-821667 b[R]=D3 f3=U(-366571+429026)b=d[L]Q=d[h]D3=d[V]U3=D3(f3,i3)f3=U(674450+-612252)R=Q[U3]Q=431979-431977 b[R]=Q i3=10792072944059-640538 b=d[L]Q=d[h]D3=d[V]U3=D3(f3,i3)R=Q[U3]Q=d[B]i3=U(-311826+374266)b[R]=Q R=U(20319+42027)b=D[R]Q=l(3792787-981574,{N;h;V;L})R=b(Q)Q=U(-113258-(-175462))R=D[Q]D3=d[h]O3=22778141013509-(-78697)U3=d[V]f3=U3(i3,y3)Q=D3[f3]i3=U(-825935+888071)b=R[Q]D3=d[h]y3=-45343+34434254516161 U3=d[V]f3=U3(i3,y3)i3=U(-379720+442299)Q=D3[f3]R=b(Q)b=z()d[b]=R A3=U(154173-91991)R=d[b]y3=730726+6201598616801 D3=d[h]U3=d[V]f3=U3(i3,y3)Q=D3[f3]f3=U(111431+-48915)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]P3=-9711-(-9731)y3=-121334+121334 D3=U3[f3]f3=-840105-(-840106)i3=958240+-958240 U3=D3(f3,i3,y3,P3)R[Q]=U3 i3=U(-284307+346474)R=d[b]y3=33911290925010-(-257501)D3=d[h]U3=d[V]A3=U(761153-699002)f3=U3(i3,y3)Q=D3[f3]f3=U(407478+-344962)U3=D[f3]i3=d[h]y3=d[V]d3=643802+22020415739188 P3=y3(A3,d3)f3=i3[P3]D3=U3[f3]i3=-730318+730318 P3=-47194+47199 y3=-254839+254839 f3=-921191+921191 U3=D3(f3,i3,y3,P3)y3=25206010602251-783666 R[Q]=U3 R=d[b]D3=d[h]U3=d[V]P3=703616+16629490360767 i3=U(883066+-820845)f3=U3(i3,y3)Q=D3[f3]D3=-1009882+1009883 A3=U(-549330+611941)R[Q]=D3 R=d[b]D3=d[h]U3=d[V]y3=840148+19644849721831 i3=U(802893+-740723)f3=U3(i3,y3)d3=15978560178103-(-283993)Q=D3[f3]U3=d[h]f3=d[V]y3=U(657773+-595218)i3=f3(y3,P3)D3=U3[i3]R[Q]=D3 R=d[b]y3=602384+22267530016625 D3=d[h]U3=d[V]i3=U(636597-574179)f3=U3(i3,y3)Q=D3[f3]f3=U(-501649+564062)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]i3=-235868-(-236123)D3=U3[f3]y3=-789281+789536 f3=-688856+689111 U3=D3(f3,i3,y3)R[Q]=U3 R=d[b]D3=d[h]U3=d[V]i3=U(-232203-(-294496))y3=29974299309224-(-770525)f3=U3(i3,y3)Q=D3[f3]D3=736436-736422 R[Q]=D3 R=d[b]D3=d[h]y3=-572629+6274337605694 U3=d[V]i3=U(-434213+496833)f3=U3(i3,y3)Q=D3[f3]i3=U(441464+-379148)f3=D[i3]y3=d[h]d3=U(838829-776646)P3=d[V]A3=P3(d3,c3)d3=-102301+29486615545151 i3=y3[A3]U3=f3[i3]i3=d[h]y3=d[V]A3=U(533802+-471351)P3=y3(A3,d3)f3=i3[P3]i3=U(357663+-295191)d3=U(-276426-(-339060))D3=U3[f3]c3=19131083436803-(-389065)R[Q]=D3 R=d[b]y3=25155310948132-(-745117)D3=d[h]U3=d[V]f3=U3(i3,y3)Q=D3[f3]i3=U(-699990+762306)f3=D[i3]y3=d[h]P3=d[V]A3=P3(d3,c3)i3=y3[A3]A3=U(497382-435280)U3=f3[i3]i3=d[h]y3=d[V]d3=28703993391197-455719 P3=y3(A3,d3)A3=U(1000508-938118)y3=-292430+16908085679375 f3=i3[P3]q3=29489924174681-802229 D3=U3[f3]R[Q]=D3 P3=817566+30415155264949 i3=U(226209-164033)R=d[b]D3=d[h]U3=d[V]f3=U3(i3,y3)Q=D3[f3]D3=d[B]d3=9516617233146-(-237141)y3=U(342293+-279697)R[Q]=D3 D3=U(-585242+647446)Q=D[D3]U3=d[h]f3=d[V]i3=f3(y3,P3)D3=U3[i3]P3=20167+16175879884453 R=Q[D3]y3=U(1061980-999824)U3=d[h]f3=d[V]i3=f3(y3,P3)N=T(N)D3=U3[i3]Q=R(D3)D3=d[h]y3=10343398323314-(-548446)U3=d[V]i3=U(602134-539864)f3=U3(i3,y3)R=D3[f3]f3=U(716730+-654214)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]D3=U3[f3]i3=-978572-(-978572)Z=T(Z)f3=.3 P3=80052-80027 y3=102499+-102499 U3=D3(f3,i3,y3,P3)i3=U(1041629+-979133)Q[R]=U3 y3=5739907291026-216354 D3=d[h]U3=d[V]f3=U3(i3,y3)R=D3[f3]f3=U(960164+-897648)A3=U(-780894-(-843454))d3=11832719429672-(-345438)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]D3=U3[f3]i3=-214381+214381 A3=U(353196+-290965)f3=.1 P3=-752571-(-752601)y3=-342631+342631 U3=D3(f3,i3,y3,P3)d3=-623896+4983495101992 Q[R]=U3 y3=415055+20308689358753 D3=d[h]U3=d[V]i3=U(146839-84252)f3=U3(i3,y3)R=D3[f3]f3=U(-576147+638560)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]P3=8808761821084-964503 D3=U3[f3]f3=597314+-597114 i3=-16300-(-16360)y3=-230123+230183 U3=D3(f3,i3,y3)y3=9483608535355-253947 Q[R]=U3 D3=d[h]i3=U(-666992-(-729589))U3=d[V]f3=U3(i3,y3)A3=U(966824+-904383)R=D3[f3]U3=d[h]y3=U(-634400+696581)f3=d[V]i3=f3(y3,P3)D3=U3[i3]Q[R]=D3 D3=d[h]i3=U(517624-455341)U3=d[V]y3=19199636349157-(-180743)d3=5283800079165-(-110175)f3=U3(i3,y3)R=D3[f3]f3=U(46879+15534)U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]i3=185567-185312 y3=-806515+806770 D3=U3[f3]f3=553474+-553219 U3=D3(f3,i3,y3)Q[R]=U3 D3=d[h]U3=d[V]i3=U(-337151-(-399414))y3=8530381114776-(-508396)f3=U3(i3,y3)R=D3[f3]d3=U(778544-716083)i3=U(-324511-(-386738))y3=-573590+18449519485477 D3=598706-598688 Q[R]=D3 D3=d[h]U3=d[V]f3=U3(i3,y3)i3=U(109543+-47227)R=D3[f3]f3=D[i3]c3=11485399992550-455682 y3=d[h]P3=d[V]A3=P3(d3,c3)i3=y3[A3]d3=-774591+22967248780165 U3=f3[i3]A3=U(-573254+635497)i3=d[h]c3=14950933846202-(-1032824)y3=d[V]P3=y3(A3,d3)f3=i3[P3]D3=U3[f3]Q[R]=D3 D3=d[h]U3=d[V]i3=U(318667-256545)A3=-249154+33505816169012 y3=-669975+17176438659157 f3=U3(i3,y3)R=D3[f3]D3=d[B]P3=U(-604891+667201)U3=U(-209358+271562)d3=U(-269234+331452)Q[R]=D3 D3=D[U3]f3=d[h]i3=d[V]y3=i3(P3,A3)U3=f3[y3]P3=U(-436460-(-498916))R=D3[U3]f3=d[h]i3=d[V]A3=12988886484660-749332 y3=i3(P3,A3)U3=f3[y3]D3=R(U3)P3=1636916728454-282508 U3=d[h]y3=U(-198345-(-260908))f3=d[V]i3=f3(y3,P3)R=U3[i3]i3=U(136952+-74588)f3=D[i3]y3=d[h]P3=d[V]A3=P3(d3,c3)i3=y3[A3]y3=601485+-601479 U3=f3[i3]c3=U(295978-233816)i3=-519726+519726 f3=U3(i3,y3)d3=-173880+17615477081922 D3[R]=f3 P3=-528150+72044777271 U3=d[h]A3=U(-1036186+1098579)f3=d[V]y3=U(805828+-743331)i3=f3(y3,P3)R=U3[i3]U3=Q f3=U(-885293-(-947497))I=nil D3[R]=U3 U3=D[f3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]R=U3[f3]i3=d[h]A3=U(-956204-(-1018442))y3=d[V]d3=9740862949213-79270 P3=y3(A3,d3)f3=i3[P3]U3=R(f3)P3=U(503746+-441651)A3=669429+6346380612758 f3=d[h]i3=d[V]y3=i3(P3,A3)R=f3[y3]y3=U(944788-882272)i3=D[y3]P3=d[h]A3=d[V]d3=A3(c3,O3)y3=P3[d3]d3=902383+-902358 f3=i3[y3]y3=.3 A3=-189561-(-189561)P3=834185+-834185 i3=f3(y3,P3,A3,d3)U3[R]=i3 f3=d[h]i3=d[V]P3=U(417589+-354967)A3=-96512+4043106304090 y3=i3(P3,A3)O3=-718806+31501693694243 R=f3[y3]y3=U(234498-171982)c3=U(-696680-(-759205))i3=D[y3]P3=d[h]A3=d[V]d3=A3(c3,O3)A3=-669191-(-669191)y3=P3[d3]f3=i3[y3]d3=332030-332000 P3=477822-477822 y3=.6 i3=f3(y3,P3,A3,d3)U3[R]=i3 A3=6724852283920-(-528939)P3=U(267376-205076)f3=d[h]i3=d[V]y3=i3(P3,A3)O3=-633503+32747099776560 R=f3[y3]c3=U(147709+-85619)y3=U(390320-327907)i3=D[y3]P3=d[h]A3=d[V]d3=A3(c3,O3)A3=1043880-1043820 y3=P3[d3]P3=407758-407558 f3=i3[y3]y3=922361-922301 i3=f3(y3,P3,A3)U3[R]=i3 c3=U(-223945+286076)d3=1955637114251-324093 A3=-122468+13225406396018 f3=d[h]P3=U(111707-49398)i3=d[V]y3=i3(P3,A3)A3=U(99619+-37284)R=f3[y3]i3=d[h]y3=d[V]P3=y3(A3,d3)f3=i3[P3]U3[R]=f3 P3=U(192885-130481)A3=-316867+13738607275712 f3=d[h]i3=d[V]y3=i3(P3,A3)O3=112083+23568805033228 R=f3[y3]y3=U(130775+-68362)i3=D[y3]P3=d[h]A3=d[V]d3=A3(c3,O3)y3=P3[d3]P3=865374+-865119 f3=i3[y3]A3=-37550+37805 y3=382405+-382150 i3=f3(y3,P3,A3)A3=11472254049632-(-227198)U3[R]=i3 f3=d[h]i3=d[V]P3=U(-972498+1034907)y3=i3(P3,A3)R=f3[y3]P3=U(-366800+428939)f3=779034+-779016 A3=19478513167479-(-866039)U3[R]=f3 f3=d[h]i3=d[V]O3=U(289064+-226785)y3=i3(P3,A3)P3=U(108712-46396)R=f3[y3]y3=D[P3]A3=d[h]d3=d[V]c3=d3(O3,a3)P3=A3[c3]i3=y3[P3]P3=d[h]A3=d[V]c3=U(2237-(-60351))O3=31780943930751-(-119888)d3=A3(c3,O3)y3=P3[d3]f3=i3[y3]P3=U(690169-628055)U3[R]=f3 O3=U(197310-135082)f3=d[h]a3=-87135+14984561389472 i3=d[V]A3=-536462+24462009048077 d3=U(859486+-796903)y3=i3(P3,A3)c3=9700761785944-672947 R=f3[y3]f3=d[B]U3[R]=f3 i3=U(801418+-739214)f3=D[i3]y3=d[h]P3=d[V]A3=P3(d3,c3)i3=y3[A3]R=f3[i3]y3=d[h]d3=U(18543-(-43848))P3=d[V]c3=5405333741164-939159 A3=P3(d3,c3)i3=y3[A3]f3=R(i3)i3=d[h]A3=U(761089-698720)y3=d[V]d3=8477273513388-577089 P3=y3(A3,d3)R=i3[P3]P3=U(-672239+734603)y3=D[P3]A3=d[h]d3=d[V]c3=d3(O3,a3)P3=A3[c3]i3=y3[P3]A3=-968643+968649 P3=-208541+208541 y3=i3(P3,A3)A3=U(964150+-901639)d3=-444501+13935714869678 f3[R]=y3 i3=d[h]y3=d[V]P3=y3(A3,d3)R=i3[P3]i3=U3 O3=U(502018-439502)P3=z()y3=z()f3[R]=i3 R=false i3=z()d3=z()d[i3]=R R=-569925-(-569926)d[y3]=R R={}d[P3]=R A3=z()R={}d[A3]=R R={}d[d3]=R c3=D[O3]a3=d[h]z3=d[V]h3=z3(V3,o3)O3=a3[h3]z3=693570-693570 R=c3[O3]O3=902196+-902196 a3=-427046-(-427046)h3=-513817+513947 c3=R(O3,a3,z3,h3)R=z()O3=M(14010608-(-447841),{F;h,V})d[R]=c3 c3=z()d[c3]=O3 a3=M(311970+13669437,{i3,m;h,V;H,x;K,F;A3,c3;o,P3,y3,d3})O3=z()d[O3]=a3 z3=C(-995726+10946320,{i3;m,h;V,H,x;A3,P3;d3})h3=M(-21617+11630107,{A3;h,V;y3})a3=z()d[a3]=z3 z3=z()d[z3]=h3 V3=d[m]A3=T(A3)T3=d[h]K3=d[V]t3=K3(C3,M3)o3=T3[t3]t3=U(822499+-759908)C3=-812123+793686943180 h3=V3[o3]V3=U(909924+-847744)V3=h3[V3]o3=C(183674-(-658007),{i3;a3;O3})V3=V3(h3,o3)o3=d[h]T3=d[V]K3=T3(t3,C3)V3=o3[K3]t3=U(-777965+840159)o3=t(-774354+6425976,{y3;b;h,V;i3;z3})h3=Q[V3]L=T(L)V3=U(120182-58002)C3=37315+16997910072616 V3=h3[V3]V3=V3(h3,o3)K=T(K)o3=d[h]T3=d[V]K3=T3(t3,C3)t3=U(-815983+878396)V3=o3[K3]d3=T(d3)c3=T(c3)o3=n(4530167-(-139448),{y3;b;h,V;i3;z3})h3=U3[V3]V3=U(-458121-(-520301))V3=h3[V3]V3=V3(h3,o3)o3=d[m]h3=C(-943191+2417757,{h;V,k})K3=D[t3]C3=d[h]x=T(x)M3=d[V]v3=M3(n3,l3)M3=-1035477+1035547 t3=C3[v3]z3=T(z3)C3=-388963-(-388993)T3=K3[t3]t3=-869306-(-869346)K3=T3(t3,C3,M3)k=T(k)C3=U(-902663-(-965076))t3=D[C3]M3=d[h]l3=U(1068376-1006010)v3=d[V]n3=v3(l3,q3)C3=M3[n3]T3=t3[C3]C3=914978+-914918 v3=-306760-(-306860)M3=689981-689941 t3={T3(C3,M3,v3)}n3=11586760874885-722546 V3=h3(o3,K3,i(t3))l3=18461381785867-(-649353)K3=U(318926+-256513)T3=D[K3]t3=d[h]v3=U(-767887+830264)C3=d[V]M3=C3(v3,n3)P3=T(P3)K3=t3[M3]t3=-481643+481703 o3=T3[K3]C3=338022-337962 K3=481913+-481713 T3=o3(K3,t3,C3)W=nil n3=U(-715461-(-777932))t3=U(485860+-423447)K3=D[t3]y3=T(y3)C3=d[h]M3=d[V]m=T(m)v3=M3(n3,l3)t3=C3[v3]o3=K3[t3]C3=220895+-220815 M3=127171-127091 t3=-919646+919866 K3={o3(t3,C3,M3)}V3=h3(Q,T3,i(K3))v3=U(-598315+660470)K3=U(-938069-(-1000482))n3=30589769490082-730878 H=T(H)T3=D[K3]f3=nil t3=d[h]C3=d[V]M3=C3(v3,n3)K3=t3[M3]q3=U(-525581+587926)t3=-39239+39439 n3=U(533715+-471201)o3=T3[K3]C3=788478-788418 K3=101905-101845 l3=29303458642327-853066 T3=o3(K3,t3,C3)t3=U(840736+-778323)o=T(o)K3=D[t3]C3=d[h]M3=d[V]v3=M3(n3,l3)t3=C3[v3]o3=K3[t3]C3=771788+-771568 t3=970946-970866 M3=900204+-900124 K3={o3(t3,C3,M3)}V3=h3(U3,T3,i(K3))V3=false K3=nil T3=nil o3=z()t3=z()d[o3]=V3 V3=nil d[t3]=V3 V3=z()d[V3]=T3 T3=z()d[T3]=K3 C3=d[u]v3=d[h]n3=d[V]l3=n3(q3,u3)u3=628018+33560618805209 M3=v3[l3]K3=C3[M3]h3=nil M3=C(-5956+14448422,{h;V;o3,V3;u,T3})C3=U(889126-826946)C3=K3[C3]C3=C3(K3,M3)C3=d[u]v3=d[h]b=T(b)n3=d[V]p=nil q3=U(34692+27884)l3=n3(q3,u3)M3=v3[l3]K3=C3[M3]M3=C(548942+8377571,{h;V;t3})C3=U(704366+-642186)C3=K3[C3]C3=C3(K3,M3)M3=U(116469+-53916)U3=nil C3=D[M3]n3=d[h]l3=d[V]M3=U(-270814-(-333047))M3=C3[M3]u3=U(-1008477+1071062)q3=l3(u3,k3)v3=n3[q3]M3=M3(C3,v3)v3=d[h]n3=d[V]Q=nil u3=20913722009022-376756 q3=U(-98696-(-161055))l3=n3(q3,u3)C3=v3[l3]K3=M3[C3]M3=q(1519829-(-885608),{t3,o3,h;V,V3;T3;u;B;R})B=T(B)u3=10390390946994-764364 C3=U(542229-480049)C3=K3[C3]C3=C3(K3,M3)C3=d[F]v3=d[h]q3=U(-833472-(-895758))n3=d[V]l3=n3(q3,u3)M3=v3[l3]V3=T(V3)V=T(V)K3=C3[M3]M3=C(14392142-309025,{i3,a3;O3})C3=U(981095+-918915)o3=T(o3)C3=K3[C3]u=T(u)O3=T(O3)C3=C3(K3,M3)C3=U(-270298-(-332644))f=D[U(-656278-(-718464))]D3=nil K3=D[C3]h=T(h)T3=T(T3)t3=T(t3)M3=l(-719351+13792200,{i3})F=T(F)i3=T(i3)a3=T(a3)R=T(R)C3=K3(M3)end else f=D[U(-590911+653189)]o=U(-740458+802716)V=D[o]o=U(-207872+270389)a=V[o]o=d[A[-365922+365923]]V={a(o)}O={i(V)}end end end end end end end end f=#y return i(O)end,function(D,U)local i=o(U)local P=function(P,A,y,c)return f(D,{P;A;y,c},U,i)end return P end,function(D,U)local i=o(U)local P=function(P,A)return f(D,{P,A},U,i)end return P end,function(D)a[D]=a[D]-(-523182+523183)if a[D]==1003997+-1003997 then a[D],d[D]=nil,nil end end,function()V=V+(343644+-343643)a[V]=-417956+417957 return V end,function(D,U)local i=o(U)local P=function(P)return f(D,{P},U,i)end return P end,function(D,U)local i=o(U)local P=function()return f(D,{},U,i)end return P end,{},-682224+682224,function(D,U)local i=o(U)local P=function(...)return f(D,{...},U,i)end return P end,function(D,U)local i=o(U)local P=function(P,A,y,c,O)return f(D,{P,A;y;c;O},U,i)end return P end,function(D)for U=-628035-(-628036),#D,925398-925397 do a[D[U]]=a[D[U]]+(-233253+233254)end if P then local f=P(true)local i=y(f)i[U(493380+-430882)],i[U(672042+-609762)],i[U(1025215-963100)]=D,h,function()return-1578573-(-1038241)end return f else return A({},{[U(-718593+780873)]=h,[U(628862-566364)]=D,[U(935646+-873531)]=function()return-126540+-413792 end})end end,function(D)local U,f=271667+-271666,D[-324896-(-324897)]while f do a[f],U=a[f]-(-385404-(-385405)),(-576764-(-576765))+U if 638803+-638803==a[f]then a[f],d[f]=nil,nil end f=D[U]end end,function(D,U)local i=o(U)local P=function(P,A,y,c,O,d)return f(D,{P;A;y,c,O,d},U,i)end return P end,function(D,U)local i=o(U)local P=function(P,A,y)return f(D,{P;A,y},U,i)end return P end return(K(11704484-871831,{}))(i(O))end)(getfenv and getfenv()or _ENV,unpack or table[U(430662+-368430)],newproxy,setmetatable,getmetatable,select,{...})end)(...)
]==]

-- ========================================================
-- 🎵 أغنية المقدمة (MP3 ستيريو بصيغة Base64)
-- ========================================================
EggsMap.IntroAudio = [==[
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
IiUmNJHHwua+VHJv/sqGrWIaw1akTBUcZliGsMv///tI1lI7k1jkwUGgFCpkJmQkSAre3qFSICFtAqlbDPR9Yoa1JCRICkEBDkKR6HYcUAQjMDpTD0ekEQTw
Sk5NLpZJSsxYPoRpqiVkSkpySb/6dJjVGphSDOAwUFMKiiyiyRV3//3KFUSWFKKKkiiXKa3////2YYSoppBppVFlr////5pTSpNElhRZjiTdTEFNRTMuMTAw
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
//uSRPEPwu82vwHmHEBWYggCPYYITNDu2gYYcoGPkFxEww5JVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVUxBTUUzLjEwMFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVf/7kmRAj/AAAGkAAAAIAAANIAAAAQAAAaQAAAAgAAA0
gAAABFVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVV
VVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVVU=
]==]

-- ========================================================
-- 🌸 خلفية أنمي لواجهة ادم وياسين (صورة أصلية مدمجة، بتتحمل عن طريق writefile + getcustomasset)
-- ========================================================
EggsMap.AnimeImage = [==[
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
QgBBkQhEB//Z
]==]

task.spawn(function()
	-- بدون أي رسائل: لو الصورة ما اتحملت الخلفية ببساطة ما تظهر
	local function notify(ar, en) end

	local ok, err = pcall(function()
		if typeof(writefile) ~= "function" or typeof(getcustomasset) ~= "function" then
			notify("الـ executor ما بيدعم الصور (writefile / getcustomasset)", "Your executor doesn't support images (writefile / getcustomasset)")
			return
		end
		local fileName = "AdamYaseen_AnimeBG.jpg"
		writefile(fileName, EggsMap.B64Decode(EggsMap.AnimeImage))

		local bg = Instance.new("ImageLabel")
		bg.Name = "AdamAnimeBG"
		bg.Size = UDim2.new(1, 0, 1, 0)
		bg.BackgroundTransparency = 1
		bg.BorderSizePixel = 0
		bg.Image = getcustomasset(fileName)
		bg.ImageTransparency = 1
		bg.ScaleType = Enum.ScaleType.Crop
		bg.ZIndex = 0
		local bgCorner = Instance.new("UICorner")
		bgCorner.CornerRadius = UDim.new(0, 14)
		bgCorner.Parent = bg
		bg.Parent = MainFrame

		-- تظليل خفيف عشان الكتابة تفضل واضحة فوق الصورة
		local shade = Instance.new("Frame")
		shade.Name = "AdamAnimeShade"
		shade.Size = UDim2.new(1, 0, 1, 0)
		shade.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
		shade.BackgroundTransparency = 0.35
		shade.BorderSizePixel = 0
		shade.ZIndex = 0
		local shadeCorner = Instance.new("UICorner")
		shadeCorner.CornerRadius = UDim.new(0, 14)
		shadeCorner.Parent = shade
		shade.Parent = MainFrame

		local t0 = os.clock()
		while not bg.IsLoaded and os.clock() - t0 < 6 do task.wait(0.1) end
		if not bg.IsLoaded then
			bg:Destroy()
			shade:Destroy()
			notify("الصورة ما اتحملت (الـ executor ما قدر يقرأ الملف)", "The image failed to load (executor couldn't read the file)")
			return
		end

		-- الأزرار تبقى شفافة أكتر عشان الصورة تبان من تحتها
		EggsMap.BtnAlpha = 0.62
		for _, ch in ipairs(MainFrame:GetDescendants()) do
			if ch:IsA("GuiObject") and ch ~= bg and ch ~= shade and math.abs(ch.BackgroundTransparency - 0.35) < 0.001 then
				ch.BackgroundTransparency = EggsMap.BtnAlpha
			end
		end
		game:GetService("TweenService"):Create(bg, TweenInfo.new(0.8), {ImageTransparency = 0}):Play()
	end)
	if not ok then
		notify("حصل خطأ في تحميل الصورة", "Error while loading the image")
	end
end)
