-- MOON HUB MOBILE (Arceus X) - extensão visual sobre a biblioteca "Lib" do Moon Hub V2
local Players = game:GetService("Players")
local WS = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

if not game:IsLoaded() then game.Loaded:Wait() end
local LP = Players.LocalPlayer
while not LP do task.wait() LP = Players.LocalPlayer end

local genv = (getgenv and getgenv()) or _G

-- já carregado: apenas mostra a janela, sem criar outra
local old = genv.MoonHubMobile
if old then
	if old.alive() then old.show() return end
	pcall(old.stop)
end

-- toda conexão global passa por aqui para ser desconectada no fechamento
local connections = {}
local function _track(conn)
	connections[#connections + 1] = conn
	return conn
end

local function trackedService(service)
	return setmetatable({}, { __index = function(_, key)
		local value = service[key]
		if typeof(value) == "RBXScriptSignal" then
			return { Connect = function(_, fn) return _track(value:Connect(fn)) end }
		elseif type(value) == "function" then
			return function(_, ...) return value(service, ...) end
		end
		return value
	end })
end

local UIS = trackedService(game:GetService("UserInputService"))
local RunService = trackedService(game:GetService("RunService"))

local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

-- ============================================================================
--  BIBLIOTECA ORIGINAL DO MOON HUB V2
-- ============================================================================
local Lib = (function()
	local L = { Flags = {}, Tabs = {}, Version = "V2", Current = nil, Controls = {}, MenuKey = "LeftControl" }

	local C = {
		bg = rgb(15, 16, 27), side = rgb(8, 9, 16), accent = rgb(150, 104, 255), accent2 = rgb(96, 92, 240),
		text = rgb(238, 240, 252), dim = rgb(138, 144, 172), off = rgb(62, 66, 90),
		good = rgb(74, 222, 128), bad = rgb(255, 92, 104), warn = rgb(255, 196, 64), white = rgb(255, 255, 255),
	}
	L.C = C
	local FB, FM, FR, FX = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham, Enum.Font.GothamBlack

	-- interface style (changed from the Settings tab)
	local Style = { animSpeed = 1, ease = nil, winT = 0.06, rowT = 0.95, rowHoverT = 0.92, radius = 12, anim = true, textAdd = 0, family = "Gotham", rowIcons = false, descs = false, sheen = true, lockDrag = false }
	L.Style = Style
	local FAMILIES = {
		Gotham = { R = FR, M = FM, B = FB, X = FX },
		["Source Sans"] = { R = Enum.Font.SourceSans, M = Enum.Font.SourceSansSemibold, B = Enum.Font.SourceSansBold, X = Enum.Font.SourceSansBold },
		Ubuntu = { R = Enum.Font.Ubuntu, M = Enum.Font.Ubuntu, B = Enum.Font.Ubuntu, X = Enum.Font.Ubuntu },
		Roboto = { R = Enum.Font.Roboto, M = Enum.Font.Roboto, B = Enum.Font.Roboto, X = Enum.Font.Roboto },
		Nunito = { R = Enum.Font.Nunito, M = Enum.Font.Nunito, B = Enum.Font.Nunito, X = Enum.Font.Nunito },
		Arial = { R = Enum.Font.Arial, M = Enum.Font.Arial, B = Enum.Font.ArialBold, X = Enum.Font.ArialBold },
		Code = { R = Enum.Font.Code, M = Enum.Font.Code, B = Enum.Font.Code, X = Enum.Font.Code },
	}
	L.FamilyNames = { "Gotham", "Source Sans", "Ubuntu", "Roboto", "Nunito", "Arial", "Code" }
	local ROLE = {}
	for _, fam in pairs(FAMILIES) do
		ROLE[fam.R] = ROLE[fam.R] or "R"
		ROLE[fam.M] = ROLE[fam.M] or "M"
		ROLE[fam.B] = ROLE[fam.B] or "B"
		ROLE[fam.X] = ROLE[fam.X] or "X"
	end
	ROLE[Enum.Font.Gotham], ROLE[Enum.Font.GothamMedium], ROLE[Enum.Font.GothamBold], ROLE[Enum.Font.GothamBlack] = "R", "M", "B", "X"
	ROLE[Enum.Font.SourceSans], ROLE[Enum.Font.SourceSansSemibold], ROLE[Enum.Font.SourceSansBold] = "R", "M", "B"
	local TXT = { TextLabel = true, TextButton = true, TextBox = true }

	local binds = {}
	function L.bind(fn)
		binds[#binds + 1] = fn
		pcall(fn)
	end
	local THEMES = {
		Moon = { rgb(150, 104, 255), rgb(96, 92, 240) },
		["Full Black"] = { rgb(232, 232, 238), rgb(108, 108, 118) },
		["Full White"] = { rgb(255, 255, 255), rgb(206, 206, 216) },
		Water = { rgb(56, 189, 248), rgb(37, 99, 235) },
		Ocean = { rgb(34, 211, 238), rgb(20, 184, 166) },
		Rose = { rgb(244, 114, 182), rgb(219, 39, 119) },
		Emerald = { rgb(52, 211, 153), rgb(16, 185, 129) },
		Sunset = { rgb(251, 146, 60), rgb(239, 68, 68) },
		Gold = { rgb(251, 191, 36), rgb(217, 119, 6) },
		Mono = { rgb(226, 232, 240), rgb(100, 116, 139) },
		Crimson = { rgb(248, 113, 113), rgb(185, 28, 28) },
		Lime = { rgb(163, 230, 53), rgb(77, 124, 15) },
		Sakura = { rgb(251, 207, 232), rgb(190, 120, 190) },
		Midnight = { rgb(129, 140, 248), rgb(67, 56, 202) },
		Aqua = { rgb(94, 234, 212), rgb(14, 116, 144) },
		Violet = { rgb(192, 132, 252), rgb(126, 34, 206) },
		Nebula = { rgb(232, 121, 249), rgb(99, 102, 241) },
		Cyber = { rgb(250, 232, 60), rgb(236, 72, 153) },
		Toxic = { rgb(190, 242, 100), rgb(21, 128, 61) },
		Ice = { rgb(186, 230, 253), rgb(56, 130, 246) },
		Ember = { rgb(253, 186, 116), rgb(194, 65, 12) },
		Candy = { rgb(249, 168, 212), rgb(96, 165, 250) },
		Blood = { rgb(239, 68, 68), rgb(127, 29, 29) },
		Mint = { rgb(167, 243, 208), rgb(13, 148, 136) },
		Amber = { rgb(252, 211, 77), rgb(180, 83, 9) },
		Galaxy = { rgb(167, 139, 250), rgb(30, 64, 175) },
		Peach = { rgb(254, 202, 160), rgb(244, 114, 94) },
		Steel = { rgb(148, 163, 184), rgb(51, 65, 85) },
		Neon = { rgb(0, 255, 170), rgb(0, 140, 255) },
		Plum = { rgb(216, 130, 200), rgb(112, 26, 117) },
		Sky = { rgb(125, 211, 252), rgb(14, 165, 233) },
		Dracula = { rgb(189, 147, 249), rgb(255, 121, 198) },
		Nord = { rgb(136, 192, 208), rgb(94, 129, 172) },
		Matcha = { rgb(180, 210, 130), rgb(86, 130, 70) },
		Lavender = { rgb(204, 190, 250), rgb(139, 120, 220) },
		Coral = { rgb(255, 146, 130), rgb(220, 80, 90) },
		Cherry = { rgb(255, 110, 140), rgb(160, 20, 70) },
		Forest = { rgb(110, 190, 120), rgb(30, 90, 60) },
		Turquoise = { rgb(64, 224, 208), rgb(0, 120, 150) },
		Honey = { rgb(255, 214, 102), rgb(214, 140, 40) },
		Graphite = { rgb(170, 176, 190), rgb(70, 78, 96) },
		Aurora = { rgb(120, 255, 190), rgb(150, 110, 255) },
		Vaporwave = { rgb(255, 130, 220), rgb(90, 200, 255) },
		Lava = { rgb(255, 160, 60), rgb(200, 30, 30) },
		Orchid = { rgb(230, 140, 230), rgb(120, 60, 180) },
	}
	L.ThemeNames = { "Moon", "Full Black", "Full White", "Ocean", "Rose", "Emerald", "Sunset", "Crimson", "Custom" }
	function L.SetAccent(c1, c2)
		C.accent, C.accent2 = c1, c2 or c1
		for _, fn in ipairs(binds) do pcall(fn) end
	end
	function L.SetTheme(name)
		if name == "Custom" then
			local r, g, b = L.Flags.CustomR or 150, L.Flags.CustomG or 104, L.Flags.CustomB or 255
			local c2 = rgb(math.floor(r * 0.65), math.floor(g * 0.65), math.floor(b * 0.85))
			if L.Flags.GradOn == true then c2 = rgb(L.Flags.CustomR2 or 96, L.Flags.CustomG2 or 92, L.Flags.CustomB2 or 240) end
			THEMES.Custom = { rgb(r, g, b), c2 }
		end
		local t = THEMES[name] or THEMES.Moon
		C.accent, C.accent2 = t[1], t[2]
		-- Full Black also makes the window pure black; any other theme goes back to the window color that was picked
		pcall(function()
			if L.SetBackground then L.SetBackground(name == "Full Black" and "Black" or (L.Flags.Background or "Default")) end
		end)
		for _, fn in ipairs(binds) do pcall(fn) end
	end

	local function New(class, props, parent)
		local o = Instance.new(class)
		for k, v in pairs(props or {}) do o[k] = v end
		if TXT[class] then
			o:SetAttribute("bs", o.TextSize)
			local role = ROLE[o.Font]
			if role then o:SetAttribute("role", role) end
			if role and Style.family ~= "Gotham" then o.Font = FAMILIES[Style.family][role] end
			if Style.textAdd ~= 0 then o.TextSize = o.TextSize + Style.textAdd end
		end
		if parent then o.Parent = parent end
		return o
	end
	function L.Restyle(root)
		local fam = FAMILIES[Style.family] or FAMILIES.Gotham
		for _, o in ipairs(root:GetDescendants()) do
			if TXT[o.ClassName] then
				local role = o:GetAttribute("role") or ROLE[o.Font]
				if role then o.Font = fam[role] end
				local bs = o:GetAttribute("bs")
				if not bs then bs = o.TextSize - Style.textAdd o:SetAttribute("bs", bs) end
				o.TextSize = bs + Style.textAdd
			end
		end
	end
	local function Corner(o, r) return New("UICorner", { CornerRadius = UDim.new(0, r) }, o) end
	local function Stroke(o, color, th, tr) return New("UIStroke", { Color = color or C.white, Thickness = th or 1, Transparency = tr or 0.9, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, o) end
	local function Grad(o, c1, c2, rot) return New("UIGradient", { Color = ColorSequence.new(c1, c2), Rotation = rot or 0 }, o) end
	local function tw(o, t, props, style, dir)
		if not Style.anim then
			for k, v in pairs(props) do pcall(function() o[k] = v end) end
			return { Cancel = function() end }
		end
		local tween = TweenService:Create(o, TweenInfo.new(t / math.max(0.25, Style.animSpeed or 1), style or Style.ease or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
		tween:Play()
		return tween
	end
	local function Text(parent, text, x, y, w, h, size, color, font, align)
		return New("TextLabel", {
			BackgroundTransparency = 1, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), Font = font or FM, TextSize = size or 12,
			TextColor3 = color or C.text, Text = text, TextXAlignment = align or Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		}, parent)
	end
	L.New, L.Corner, L.Stroke, L.Grad, L.tw, L.Text = New, Corner, Stroke, Grad, tw, Text

	-- ---------------------------------------------------------------- icons (Lucide set)
	local IC = {
		frag = "rbxassetid://105488377886707", beli = "rbxassetid://118293739093087",
		user = "rbxassetid://10747373176", key = "rbxassetid://10723416652", clock = "rbxassetid://10709805144", shield = "rbxassetid://10734951367",
		check = "rbxassetid://10709790644", copy = "rbxassetid://10709812159", eye = "rbxassetid://10723346959", heart = "rbxassetid://10723406885",
		star = "rbxassetid://10734966248", crown = "rbxassetid://10709818626", refresh = "rbxassetid://10734933222", finger = "rbxassetid://10723375250",
		settings = "rbxassetid://10734950309", power = "rbxassetid://10734930466", link = "rbxassetid://10723426722", code = "rbxassetid://10709810463",
		users = "rbxassetid://10747373426", bell = "rbxassetid://10709775704", gauge = "rbxassetid://10723395708", cloud = "rbxassetid://10709805477",
		palette = "rbxassetid://10734910430", save = "rbxassetid://10734941499", rocket = "rbxassetid://10734934585", wrench = "rbxassetid://10747383470",
		cpu = "rbxassetid://10709813383", layers = "rbxassetid://10723424505", keyboard = "rbxassetid://10723416765", repeatI = "rbxassetid://10734933966",
		flask = "rbxassetid://10734883986", bug = "rbxassetid://10709782845", sun = "rbxassetid://10734974297", hourglass = "rbxassetid://10723407498",
		wifi = "rbxassetid://10747382504", flame = "rbxassetid://10723376114", monitor = "rbxassetid://10734896881", send = "rbxassetid://10734943902", inf = "rbxassetid://10723415766",
	}
	L.Icons = IC
	-- hand drawn symbols (dots on an 18 x 18 grid), used for the tab icons that have no line icon in the set
	local SYM = {}
	local function seg(pts, x1, y1, x2, y2)
		local n = math.max(1, math.floor(math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2) / 1.15))
		for i = 0, n do pts[#pts + 1] = { x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n } end
	end
	do
		local m = {}
		local ox, oy, orr, ix, iy, ir = 9, 9.5, 7.6, 12.6, 6.6, 6.3
		for i = 0, 47 do
			local t = i / 48 * math.pi * 2
			local x, y = ox + math.cos(t) * orr, oy + math.sin(t) * orr
			if math.sqrt((x - ix) ^ 2 + (y - iy) ^ 2) >= ir - 0.2 then m[#m + 1] = { x, y } end
		end
		for i = 0, 47 do
			local t = i / 48 * math.pi * 2
			local x, y = ix + math.cos(t) * ir, iy + math.sin(t) * ir
			if math.sqrt((x - ox) ^ 2 + (y - oy) ^ 2) <= orr then m[#m + 1] = { x, y } end
		end
		SYM.moon = m
		local a = {}
		for i = 0, 27 do
			local t = i / 28 * math.pi * 2
			a[#a + 1] = { 9 + math.cos(t) * 5.6, 10.6 + math.sin(t) * 5.2 }
		end
		seg(a, 9, 5.4, 10, 2.6)
		seg(a, 10.4, 3.4, 13.4, 2.4)
		SYM.apple = a
		local w = {}
		for _, y0 in ipairs({ 5.2, 9.4, 13.6 }) do
			for x = 2, 16, 0.95 do w[#w + 1] = { x, y0 + 1.5 * math.sin((x - 2) * 0.8) } end
		end
		SYM.wave = w
		local v = {}
		seg(v, 2, 16, 6.8, 7)
		seg(v, 11.2, 7, 16, 16)
		seg(v, 2, 16, 16, 16)
		seg(v, 6.8, 7, 11.2, 7)
		seg(v, 9, 9.5, 9, 13)
		v[#v + 1] = { 9, 4.4 } v[#v + 1] = { 10.4, 2.8 } v[#v + 1] = { 8.2, 2.2 }
		SYM.volcano = v
		local s = {}
		seg(s, 3, 15, 14.5, 3.5)
		seg(s, 15, 15, 3.5, 3.5)
		seg(s, 2.5, 12, 6, 15.5)
		seg(s, 12, 15.5, 15.5, 12)
		SYM.swords = s
	end
	local function drawSymbol(parent, name, color, px)
		local pts = SYM[name]
		if not pts then return end
		local k = (px or 18) / 18
		local d = math.max(1.5, 1.8 * k)
		for _, q in ipairs(pts) do
			local f = New("Frame", { Name = "Dot", Position = UDim2.fromOffset(q[1] * k - d / 2, q[2] * k - d / 2), Size = UDim2.fromOffset(d, d), BackgroundColor3 = color, BorderSizePixel = 0 }, parent)
			Corner(f, d)
		end
	end
	L.DrawSymbol = drawSymbol
	local function paintIcon(img, color)
		-- the Frag and Money icons are coloured pictures: they keep their own colours instead of the theme tint
		if IC.logos and IC.logos[img.Image] then color = Color3.new(1, 1, 1) end
		img.ImageColor3 = color
		for _, c in ipairs(img:GetChildren()) do
			if c.Name == "Dot" then c.BackgroundColor3 = color end
		end
	end
	L.PaintIcon = paintIcon
	-- an icon spec is either an asset id or "sym:<name>" (drawn symbol)
	local function applyIcon(img, spec)
		if type(spec) == "string" and string.sub(spec, 1, 4) == "sym:" then
			img.Image = ""
			drawSymbol(img, string.sub(spec, 5), img.ImageColor3, 18)
		else
			img.Image = spec or ""
			if IC.logos and IC.logos[img.Image] then img.ImageColor3 = Color3.new(1, 1, 1) end   -- tab logos keep their own colours
		end
	end
	L.ApplyIcon = applyIcon
	IC.leviathan = "rbxassetid://72899632069334"
	IC.fishLogo = "rbxassetid://120434068436048"
	IC.shopLogo = "rbxassetid://122336277334577"
	IC.volcanoLogo, IC.mirageLogo, IC.raceLogo, IC.kitsuneLogo = IC.flame, IC.cloud, IC.users, IC.flame
	IC.fruitLogo = IC.heart
	IC.tfarm, IC.tgauge, IC.tlayers, IC.trepeat = IC.repeatI, IC.gauge, IC.layers, IC.repeatI
	IC.chome, IC.cworld, IC.csea, IC.ctools, IC.cmoon = IC.user, IC.link, IC.wifi, IC.eye, IC.cloud
	IC.wave1, IC.wave2, IC.wave3, IC.dungeonLogo, IC.teleLogo = IC.wifi, IC.wifi, IC.wifi, IC.shield, IC.link
	-- these pictures travel inside the script and are loaded from a local file; without that support the asset ids stay
	do
		local maker = getcustomasset or getsynasset
		local FILES = {
			leviathan = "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",
			fish = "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",
			shop = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/NEvjk6wcgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABQ6qtfAAAERUlEQVR42u1a2ZakIAzVLPD/fzxVArKYBKjR6p455KEXUbmEm1W2bcmSJUuWLFmyZMkSVZBfgm9hcg7GZd/38Ov1g8JbPpne7TeK4+n595vFTwKA4tmgWCdLZy+yzOmAjom9DyT4mEVv/rCnsIx5BeBtfIbZTeCDOAeBo+CEFI/5Q/jQgZsA4PcnhCcpcL/4H55/WAdhflfYXjKp+D+9JVxvrx7Xk/GW5jphCYEAKDgmgUZOshYnrDa81Y1awGW7SNEgSABYmssN0iD4YBKvKnfjmBuBMRqAuFdeQpUAsMwiLy4COu7N7eKaNM/IMgAUV8EDNCB5o7xGYW9Q43qdujTgXVa16su9MqD43h4NUNGR37XYRAoAlGeKWQbOETBeJ3XLSOOS2+Zo4BQFsa44pwHwyjOWN/DamNO9KGgLQoVNkQY4QYA4IIPWNarYs74JCIqzU19lgU76pGFLVwmgKzM7t7kheSbdR5Bhu2wEWZVuIjTDPMAI5BYAPf5Kk+ncZMt9WgAMp3PdBEPNlgLiKsFyK0NaNXhmp1Kx9jEHWdUO9kJHkZ56M3snfXusGMIVVjDrAzCnEOc4K0PXj6JmtFcXibn4BDO1V3LZRgPCKiLFlLgS5gfF2mJmofhDbvQmh1tKJBJdF6dRkuY47VM0BWxjmLRGziRGgYiUr4UbHV5H8TSj6mG+JkbQrsJDWUzF1UJ6C7vSOBIXKEJAqgww3gtpOL3aSXx2/lWHs3dtMZet4V2PtcVmZiOUo3yhYzkMI/V4VisLo0WG78xCVHq5021arqYR2lEyF1BR4tpxk4JkU5NDaxW+gkBoPX7pyjFZD28tt16zix7cH1sIThx9PR6LdS++/9XtBOiVRgcCz593p3Cg8qNeZfpk+3cIAP7vACwO7D8MAH85AExfEL4EgGMvzoHW9jta4nTtUKcebWzwfgiAhz9G5Ch86dEHmFSxvAtA+GJgCxohqYkbjwKwPrIMAuAWAKQPIu7sxr5+tA1Y7u8Z9vLvKwDMURM7bd0SwPsjy/mF4SBjVQLMAqDDGKrYx2wBgE4vcwgAlgCORARygMcq06gA+GcANBmEq5OZ7wCAqorkxwFwC6Ccv+k1fwVAmd6CYQUKAP5bAL4YTj7kzPoeAVBzwBW6TH+fJdIXAOQE9ZwfC2f6CIDGEZ1u3KWbYPsJAM5JRPweAE+nI8AOAHwEAJ8hv+eIuIm3nwI47qXrDb7jB7B97FYAW3tF0AA0IPFWDVDfE6Lz240A6pMJPp7LOJPdR2JB1c+t0tt0Pign5fu9AKqk1M0mpXcDGD/FsD0DYFgF/mYAefxVXFEh4USMP49PxIu8PQZgUn4rAF4APraCWbEqo8HaMPSIiCzuB/rnq9keQpPxIuFDfnykp+LxkvwvBLpHWB4W+vopOqVXsH31GNvwkTpuKESySEPW/fmmJ7uQS5YsWbJkyZIlS/5N+QMxqCSV6/E4dgAAAABJRU5ErkJggg==",
			beli = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEU66wY66wY66wY66wY66wY66wY66wY66wYAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAqq/3wAAAAMHRSTlMA/tJwry5LjgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA2f9D6AAACI0lEQVR42u1bWXYCMQybOF7uf+My0I9SMllea6mvxAfAInZsSYTj2LHjZ2HubsbKXlXKPUSdkT/Kl2AgkK8AlA1A3h4AvQTBBlA3gA1gA9gA8EyklqdRfCMmUCpSGqEVhKFKuQoENeqkv+/lbAhaRpG6GE3KOMS4+RMv5Wz+LATz+ZMQLOQvxRj9nwugLuWv5AIksPTrA2ggE1AHSnzOXfu2nRLGsY+mvoWk3sEYj3yLTJk21eaPSZWS3yfbPLJW0csd8Eu2YBAWALcDNH/QrAGItz8Beg8UY5qSjCZ43YVga9SQ3HtyG4MRBJD9T9bgnAbGvIhoCAZWYXNdANHjY16OqoPj1fBkEXBDQVm+yJQ8k8pGgGEpfY3u3E4EdYL3dTngOgysIn4ZELfBlI2g7xhBEHQPAbMg/boZUbrl2rkPNkvByYaroaBM0YQWj+1DqAeZsmMFvHJr0CYqlSzf0Q6CMC9ieyIJ20IBA3A2APt7ABKaMGKlBJrRZ3WhCWvKVa/zw/jXGYH2vpfn7wLvnixgEErvkzV/F0XPlQJsY+8o0CY31uRlJ/F4T20egmDFTfYtZ2DMkrWnAwkdsJy/Qv2AglkDC5HhWlbyA5qRNYXQpabc/NNlcI4lgrIJR48Z8+WYhZDt8lshLn4/Q4pRD1Wh/pT8qgSOg/yy2t7+BDaADYANQDaAgzyIGACcDeCJojH+5XO+Jr6t5TOC9sffHf8gPgBL0Q/+zzlLAAAAAABJRU5ErkJggg==",
			frag = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEWjYvmjYvmjYvmjYvmjYvmjYvmjYvmjYvkAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADx2SB0AAAAMHRSTlMA/i3RskyObQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADMZjvkAAAB9ElEQVR42u1b7YqEMAy0+Xz/Nz4R7vAWXYuYmULN74UZm2SSdJtlee21h008Y7XMdBE0uIdp25vaSgOH/h/8zywh8CfoGwMufGv1JxDtqwn18+sJ+AV8UzJ+CzJ+bQxKIxPQDgLOy7/yGOxxQKkO9jigMgm8B78yBLoOoNXhZxd+YQzaF9RIXy3DCkPgPAVs53YheADSAJ2LkMJ6QOV0H1chgDr/MxVSGP5JDDqOQIBlr0+GDEhAuSG4LNwcHICADElAkVcB7CRI/AzUQQCZhcEmYORKcExA2EpcS8Btb8fdgH1YgrpwzFx4h0DgB7HBCGR5/UVOxncICPo2ZDgC+OuQQgJ5A1/RN3LDETA2gWCXgkeFMHSzfv+vv328Q5JfO+QR8mmzTaZ0Aj7RZOrs65kckoCyB0NdZr8hM7YMxERCKGwhdDaBZCtxDElAhaxDrxAaWwaCLQN0Ajn9H3Yyez+krwxMlIX0JFD2WDTmw4Vge8DJSdjYOaDsAwhuHQCGQDauB7JxPRCMh7s9b9hLPeDbioacrk+UV8LtC2nPVvv+LQzy4/nGXN6o74W0kfcnuI/3e0IgF24IGKf44S6GyBtElyEgrPILK4JB9f9FCJjQOlBcD+Kk9bHLDQJYE556hO7QHd61Fwuz7eWAWQBXaF+byH4Ax00Sl3OGDrgAAAAASUVORK5CYII=",
			volcano = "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",
			mirage = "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",
			race = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA+y5QctCwjwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA50f7KAAAGBElEQVR42u1bSWLsKAwta7z/jRs8MggsUvDTi7BKqpzw0IT0JH8+f+tvfbOQhRB+EQBtcYnibwGA7Vwsv4RBt3sxLdulp2jekkWLzOE4oJr/Hrds6RIAcv17oc6XCxWRKHqrjG23Q8bnGZmvh1zMrFB/K8Elb3OgZc5mi0GuTZFXCWHfQlNtM5b48AlM+dfTAp5+gMSEsCuBc5vEBTqIcgVlQxGSaJ6WGEK6Az4QGEqA8RdegIASIQcIUvocnZ6QqYGm6yDR+gOBKhHdaqDZOpAUkuZ6kFREV+TA2bEoc2/IAw9nN8GJYGI8YOOqeQLPJXYoEMjs3AfMT4+gIDlCmm0GbN62ILcaILOC6wqDxSJ4hKD7jtQz3CUieIQg0Sq547urRHALgaXYLw9fk0QQRVoliNjIyXiFCML/w9oWn/sBjFxlqgjiDtpBQFUAhcnhMJ7I8G+xdICTM2W5zoiGZk8EXAmNpyeHGO0BW8kzVHYz8U6iew9tykAryDq9RuH9p5YdVCkzz8/QDwTS8AUoZQbzixTetcBmmVTHY1pRJuFudWp+q4UOdEmhRseP1AiXqW/IZwmCkBHHm5Dzsv0wxPxp/iwqVvVMy6Qq1CT/fXateOdBkQ3Yq2J+eKoiF9s9AxdSBhQVwWmpJrkvyoqCPRFCUETYGJBU5GQOTuGQKhEucINPXSMKQYvQ4HXUUcKJFCikZDR4FYuI5VYHf1NRKlEIiyi8jLQ4qTTYPUGCVfC/gBAMsNgpbCVnKIjGyYtZxAsFSWqVqfPDYyyLGWXIKEW1jEU//4K7Fo1yJ9NrlyKQhLYBaKCj1fvjm3xgafuE2/9eFXibnx30WJwCgJwRapESzqBfFa6h0fDcFLgtyE9SBXN9PM0odlkWDc5oKM2WBj0JkqxzAssGIYuCsswRsGlfmpatuMwMO4UwpyLgRTrQ4xqkl5LyfBAW9VC5FeoBIWQOeD+Ja6JAVpF0jVVX3YN0X8z9kD3fCCDPfnvp13itBICYdY9johVzfihu+8cCRV+k5Q3HIdG6Mq0zmkKWeu0VGWBFztD2JiwaT/yjlyFXTcz7Ic3ELA6ax0lJOZcWu+j3AHRg+7KpjW1XczZTnhalQlhJDbTPM+yfXaUHq8nZcWa3YwQuSClcbhw1ImmGpkQIQkUj2Kd9lrjg6YvAaGSA2yzpre9QK/+WrP6kLX+yhkFhJ4II5uw3quf8Ct/2Ym8mJ+aF0YqYN48FlmWcbC8J96gji+evWK/hJP2iBwnyGjGq7eWhNeDBoz8nEMrjg8NwkiPD1yUlX0yRMQHTmQ27nvyumorxh3evCzcqvg7eQel+Xa9tRaDco+EzwFRyZe6t7ifq7lH8JtJgUgMAjFtCbQWELEHYZdOwoR+AsRv3wuY5v9UnAWWgfap200t7V+ZriFQ/OQV1bSOvmTa+ISA3K4J1ouJpusGLiN0tdDBue1fbEVo7ENQjRm8uSL6C25w0M+z//pa8taVxNnHGWqhx0QgfYBXX3lLePuSRF4PTBMw+u7fzbEuK949k5BBoqQW95Ex9JHZwd10puukcq9ijPYK4GzamCsRZ8Jsd6gjqCJQ8NjP5k9Z7CwBvg/cATwYwlEsb954bgHYA6AjJJD+0gQNpnnDpYH/CiqduQu2g/kT6kwQOKdIXgShO04HnjupJQBy+2Y5imO83OL5iJhbOQ5z3CORX0ugIkRivB/hC4X1ncY5glBQ2qBty6eDeqBC6ep2oHYtchvSIGo3hDRpm/LE1U/4y2hRqlJKtPE408gbQOYkBRJlpuljqZ2H9YgQN8wmSvdrgeQEmWVB/6SV3sr9A/Lw1+o6cPIg/n6Uw3g3x8iuUD16QdrvuwHwz1kmPPnW++2O3Q8YqvqNX31iLJgQBogxTXAYCciC3Rlvxmrke65em3JI4RQisyQBPOlgl/SK7NR/DF6eDzlfZYikktSuE49PPmoWx01UMr2FnUTC35I0vvj7XeIwvia66TdFd/CN6cl7rIHC88wHYlGezd0LzAVgzUy0NgKm0GfNkoUfSXap6j0uUj/7ai7l/63+//gPUTyBDtAZNDgAAAABJRU5ErkJggg==",
			kitsune = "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",
			fruit = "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",
			wave1 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA+9Atj05srwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAD5d5T2AAAB1UlEQVR42u2YyXLEIAxEx1r//48jgw3C5UxSGUMu/S5ZKikJ0WqJeb0AAAAAAAAAAAAAAAAAAPARzCYUuCj/Q3iVLSG2OLxRi031W5KVp+/hI7BprQbpqvhD8Utor199jfao1d7dacxkXXzXKn3WQY0LhFDi29B3bD0DXhD/TmytCrNl4HdV3g1pUQmi1ufxefAEUdV6EVMdiTfiZgTWk/J0EVNlSNQaoQlB873L3AoYtXMSd1Xm5pepItQ0BYoLRTeequBF04jpYsJnMWjThVOgHL/bsETsbUUCdQhS3z/CAOoYcl5RgfuZ20aBLbl9+8aeppswy9tZV1LQ2dWXNzavU0tQRs0PCxfPcmE+jKdfvnm/lJSVTcjAzk7PG2+xviJ9qg2Yr4n4+eVnX3uvaojmJ9NYxyTX5ioUc/387RPcOXErPecNRWs72v5fpXpPLyd7tCiyy6hQGxamzsNdoea/kZkcuiF/7PixeJvUpe/eCeIPLj/qk6/V/g4xvp9QNP1haO6iyRm8yTC9CHp1mGVePur1gsup5RzP5ke/BvsvyeaNhPIYbhNwb7pjKKf3+rzBrMkVwoUiF86m7fFxidh/fFoCAAAAAAAAAAAAAAAAAIC/8gUpugfFWd3y9gAAAABJRU5ErkJggg==",
			wave2 = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA+88uT65tjwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADxIT85AAACfElEQVR42u2Z2Y7DIAxFW6///8dDSiBs6aJCqpHueRo102DM9YJ7uwEAAAAAAAAAAAAAAP43zCwbzL9YXUzvGXW71gh2ureoXbe83oeQ/2R5UpPsEL/A+f3GgwW3W/p88UHY/cz7kh7pyvVPDj/akP9YFxCN9IlobMqq4y/jXtI2xZWusYApBzw/S0qrgiHt32WcGOvokFXn/2xrvvQQ9JW+Q12ihS6wF9uXNkB1gQDsVXYmd8+GzBeA1BvmNj0m+yQawJMPoDh+ttrF1rpcZ4uAy/VjvJXr9cvRZA/osd6ecbyJPussnilCyVGdAq16+0jyZnMVWC+/NwGhHGzdqGV386KmzPb3+6jw6WaV55NfUohj6WE67wQ8Fyu7phMiDZS9AJFFD/jyPpScq/x/2KFbt6hrt68+OuOqF+CF29fT3Fb0AgtE4O/UV7ZVfYC8vbP9bjK3D0hV3t/31UwXJHU5f3JaPvv+q3z2nKjVJU3RYZg6HH0NtUtYUxakV4zNkd1jeesjMthnZVquPCQTbgVHWuluAFU9yPeyykk2NDxkivcvjDGk6bh7jepBfMrSh570KTvKySfWg2J/0QQeuTCMDQJJy99emfe5hCm1UeGdUmVQub+sUuZPqoHYoDjQvPnVcf3+5C0hVDYjQqrQgZreSmrhm1XXcc0E7HB67UOyl16a3ovY7nrqpqBsMipZNFKIyJez4G4MzI8SVYRC0RC1WttkMNcxhbpjREg/tOTqXycqh/Ni3WxsU4iN2naa155I0sMjqKppbcoOnQlTR8dBeNsPA12vRKUgqwPR1QN8ri1Ksg3Jeks/9pPfMAAAAAAAAAAAAAAAAJ/zB6QnDEejnu/ZAAAAAElFTkSuQmCC",
			wave3 = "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",
			shield = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/NCvME+QbwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAADg281NAAAEYElEQVR42u1bWYKkIAxVst3/xqNVNS0iZEHUWYrf7oJndh7JNH3Xd51biM8eL8xCz51PMC8rCT55/BvCA8InTvPPSrcrAvPjXwvoVuGXx7/FQHcJH+b6AiG80fSq62IpLLJPs75SuswaSOT49VAxB+ArVIFS+3bASW5QxRJxq6KH14fWoS2qGAICkUi4esJ2gDT8YtXFKWUgSdPl9uEXuWmUEYNAXD94+WRZshyAYvJQbooo0HaMBLCkzUUctB7RtvL10Ne5uq81tEsCoDvogmMB0sobZHm4I+ojuzZJVfzs+qml0X2WbK1a+gbzd6tjeWqPJVdY8bImRDPEQqDwUSzys1kIwGp0UX9uho/Pll4ALwfqrXZwdauGS7kAOHVu5jCu2Nfx/3ILkVfMIBxU9P9EN9BUkCWyO+poDcB1NTbC3yGBCwGkvwOA/MMS+GOMsJYL/g8A6WEA8jiArbDSsuENAOBxAKLVhHwZTacC4C4AyJELIF8AIPTv4wGsV8JEgwBABwD+cARhABXQ0gEA31JziwA0AFumgqhIGUcA2G74bgAUZWoHA4j/AlQGKbxdRg3JWAAYscDZb4dbVV61GomR7wgFXRcCoAZqlx+WrJTHE7aaVAwAGFDnz544DoAtT6zwDzZs8QJIaJIwQfKqMPM6AHIDkAj3VBUbGX9H1fradFYCcfltPYFmdk0ad6uzTwqLtwFoGJkNAPkMj4mWn4uuSwHwcaktaoksWyHVo8TL5L7rftT2J1NHpMjPt0iL9S0zSUo2wIgAFi1gjCAqwytXGWD7yex9eN0GJJkAxCqMLQpYdQK2k92WLEChgLkzDIAehvZa0tLR8kiWOgKha3N21iSNxxXypUL2ZBkjH5FEkyHCHAIw+1OrDzK6KthMtOS+ahuudUz25Cr0HPVNqBhxFnwS4UshUJZ7ZZtpCiKtDKa82Gsrya1UV3apSAvcSMV/N+IASy1usSZ3oW+W8dilLM+NE3z/SIFNJXTfE5cLZN5tE0r5nYd9HEnEBcRPezitwHOPmiOutYsvdjgkO2DkqdPFf+U/IEdTGw/VaeEIjnuy9arOc8ACjyLwU3YeBWD8R+lkLxLOQQs82OE5BLkBRPo+JQ16wIG58z00LzbgRN9nlEerc0CMZ19oOlS5K7z55CNd1x67qhfOn4+n9Nejhd350KHF/X08vMP+/D4bTu32QVuDaYAVS4EAO/UH3c1AVHCxXfHnVDopbsHOT9m3PjMOeW8PNLATjJF/VQuOgC7zyPMPreRW33bRdw84svXmd1BHpTyCefT5FYK4TQYXHBpM06DGbvBMMmDZA8143UzBMSphSd8lmKYrmi8adPQR4ughgyM/mbVXH3uJLxi0qDRNfxRxJHATX9wPuVPEkbUEvGyyzDPiAVdOfqH9anP1wBMaPdtyx4Rf+93wplmr1vvVjUN3tXGre2f+qHQIuH3wcheYEjwx97llf8bnZl4h3TLjp3gEyPRd33Vq/QLm0h8rZF+V9wAAAABJRU5ErkJggg==",
			portal = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMB+k4wsG7PjgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYzsZCAAAHj0lEQVR42u1b2bLjqg4NGv//jy8IgRmMg5PszrlV0cOuStqBhbQ04n48fvKTn/zkJ//nAoTf3T8E+vL+IeiX9w+Bv7U/SgYQ4Mv7B/kOEcnUr+nvV4ioTkD6EhG5nBy+Q4NmW/gGDbD1P/0Cgt7w9M+JOFA/O+Q/IyLCYHXA/AXAPzADcNS3pBNL/OB80Id9Ef8Q/6k7IFM4hJEgOyRi8zXxX+khB70ce8U4AAZA6KGhFdG/UMNxeCFFziRATGEAzQIEjX4U/2p74axhMdpjPGtUgHEQjSEqRQufhIA62ddVoKIxHGnmZM8TSW75ARQqxH6q1rSYPR8SDJQ+CoDjJYg/xk+EnGl7j36U/l1zXrJ/xVqqHoyE93PekXei46EDgfwlxA2ohkWhEovgqFY+ooDs8ZF6JCUFefTFAqWggoE3+hENYAkFaL6PSlLDMTX0RKg0xU+Ua7Xsk84npOpXGytJHwMtNrxZqsBR9VUELF3Ug0f7WQhakrKhozf1j23yH7ZPe46fof6W3qxV8v7JkclpANP2haOdGtApioXDryGApuoiM4IOOQ+Lt8eHEBvlqBsA3mkcyv4541F34BKTfAOao4YBBtsaXqvXMv+NRVo4PYc2HUvyxkhWN+nLHay6ak2xcESkIbLq5GdV7XQw94XGgQ/UaQ+iVRvKc2/cpI/mm3s0QGnsNi+41TS0j9NdGhSl5dAGyy48Rl5W5qkKdCb0doG7ETDhgEYF01OqcXOIGAjOzSDd5xtG8Mcho+bTrArXBTgfDpqKZ7Mp31WAWJUP5/ufHwcGBFaWpfqQ76jAH471fopCcrJ/qoYxml95ACIBu4bRVIjx53dUgK4AitWmZ6Iw7R/rX68JQlf20YGgIEdQ9lPtK8ASGSK4AfCiYLaj4QkCdCOAV3PbjuAhjM1ksjGHS5rgxgpjOgcon3SXgpUu0BNg1fZFNchxcBqmCGAnh10aQhu1pDUA+uFw7sOTgqE6MbRGSATUAgc3g4C2CqCe4rH1Ia5sBEQsPyv18KEyyo7A1QawSQFuF8D6wTQpwiUMe2msHi+LgqXnITWn0T0nLCt1PRfklfz00FWHmstzKjrsWCBNr7JBAhww19O0wQBqeVAqdDC4tT05ZfQGCaJBIffgnNIMNS7AAaZ2xZIQcqkLtTzceKUxKg6RkuSIgZedsNBY+NLk3hZSzDiQUiG7NeBQgVTYXqI1ixLp00KiF0d8+FYypZY/xgDyyreogCqA0zqeXwEAodlfTxsEK8Px8JclALp0AG7l4G1RnO1/VOmpHKKjf3SfoS4aU7uiPgPAY0zwjan6ePw99/1B8UgsxtfQFmcwVmuXANJ+SibQAsCKSHLf1Vbo3kRbo9prAHOeSoWjGlzcASDVVDTELmg6vjamlDZGMgmk0wAXcukOAM7JJgnOANrl+OT6xAE0W+RfKKXqGXdMsOJAeUAWRarFBcxOg8cqKOOScpEQzAuy/SUJ0ZA+cs6VM19KKmAubVzv2eRr2p9nXjBJCyCf+zSacJmlQGcBfrbkaUOzCluYc84aQG5kz7JGGAcYq1yknuKkpDnu1Xw0anpSxng0krlFkmRV2igw22Q8pU9qrulGQ4rPaVKU5FV9c+mDfSiov4VuEzYAOquAfSCQBiLShc52kU0AtAaQq9v50hxKyoWSjzCMAJhwGwDJKQC/EwhlFK0T1RTKL0jGU8SOZdsEYQIAR7EZAWDH5+MWPQ32HVVF1wDY54A/1QBgrmkey4DeZ6NtsVPX54AjANZ7ALA3QTg6jjoBHf27ibJ9awCpOwPYJyGiDZ86AGT8r8mWwlWxRX2XbhdLcdE7XpDaqRZAuhvzc2UcdBHiuNnGgglm6G/FgZTjvdDIOMYoe4wJoG0hbJFXACgPbphMk/+NG5LW27wxZQwcwLsAYkAbRgpgFY8HhLiklS6x0FLtmvYUivgxArgfilMnOASilObz7y3capinBUiCMueC2wAwzyjHSBgpwOFISzze0ILYiHy+3rsNQAKcheLkTN4fZDWT3RuY5Gt9mIcoeRG8B4AWAB7pktAdTYYLyp6Ij9EN6RYAzWY8mWtxGZDWYQB7xbe6sk+JAuEmAITHAkCai5SFt66FLVOhT4k2AMBVQdL1SA/amvigDCSUtwG05Z5dFV+OHMZwuqMByn0RIj0pISFVgULXz/hYJLvKsykR6FyYE1y+2UBXE4/aONtLNj4nkfVLLucDinfekDpfcTmpOn9cPg9gqdRxnGEjkvD69pnTeZRlY7coutRAHp+o9+Yu4mMYfunu31oV7haEPLeDq5dFzostbJBxc6JWCtkP8Ov1ztR/KSIhPH/m6CqfPY8XAHb2el0cIJwRsCqxE3h5L2rsNq54BkAvrgDzkI9HGVhhD1mVxpch5IwESwBdOrl/+7sLAJaP5/eXh2M2Oli4BF8FMZkBhFXE4bcYR+trIZzqFvr8/iuzTrfptEoRmUvGqsKvQXgpoOuRkPQbwspc/N7LYBevDfRvAPrrkZOsNfPYf/9ZvIrrl+5tfjOUferJVwF8THQ3E/6VdPffVehcZHxCVkKb8sX/nPOTn/zkJz/5b8n/AEgEMLTzgBBDAAAAAElFTkSuQmCC",
			tfarm = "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",
			tgauge = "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",
			tlayers = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/S6vTtCQbgAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA0xZodAAAEGUlEQVR42u1b25brIAhtEeH///h0stqTRFDAqHmJjzPVvUWuSl6vZzzjGZcGEsF96ED5/RkJ79r8+zfuoIDpfRyrKRTwGwVeB88SfiUFzu/ayLwePqWVFEDAf5wALKMAVAj854OwpABL4ddQaMJvFPLMg/j63H1oAYDnUWAH/EQpeOG33xYHhWvh/wYNdU0QhdfUFYepXnbmHmIeDtl9xLZLKfQE6wvwG4UkffaVeN/h2colIrnjlbkDlhEH2O/XMW5EI+E1N2Kd5WD4MIXix4NSXXeUmgOveCZ95TKnwJnphEJhdmJneaazjGhFMcPV/U+BV9zCgQHEQ94Ig9CyiDS9qsyaCA4EGO4gwPPLCu0IoGIE09Sg9HRHwRR5XIL5ZW0+YaAo9mFqZSUB7F9Mhdec5bBwpCwM3pufARTkoi0dRyErwrHwpokpx4XjrpNcTmYYBXmbxdCttHEKlCNnb5TZcQrqFhAjASPlbgo1swdkzyF84xWB0GCfa2p4Hcj2Qeyon2mCgn2MAn63u99qLSmcEJPmGNp+Qfz8v90BJTvlPfnM35GLNeu6IL3OvtmzZPQ1qFIWgI8Cp7bXKShA03C4vC0xKUinJ1lCrmOc/kcOz3BeX/iNSmF1Ssy5ko/UjE27Ka9lM+jxz/nwZ19NqFPAHHMXO12UErRKUnFviGFXATthlpWZXZQ2Hmxc8EddR600NClAg4INf5ybK0psBh1gHd4MNEWExvrtAMbD9ZujERob9xOOuMfBCw22TIXDoXfXhbjE1BkUp/CXtDjKuNJT1OQlCgg7JQfEMHzrBiYY/bvemQ1TRRpaIQqf4dgRpGEUJDz0FZN912YgCwN/RRf2Mo6SOFKaQMr50tuXzI0zbUbreXb7WBaAVN8ABZlEfsME26FmswLUk1xnaVTPYb8eobHOd26mfgrinfvXWYKHwqDWbUJS4BiMUuKZHf2Fwcll7soSeQGkptYXFFqTuWlR1Btxi9Kr6jXINGrNmDB7JHVciXR8e6KWfvngi5VASYjqeg6NPpWQtbBy0ujKrLDyrlRG0GZLFzffCzKEbv02KcR2X7muJ7fDLSkQdcMfzYADPh9TvS5qzhV6+lKLUwcFSB3wRpLBMZ+vSaGpwGBmeqLyDlK4CO+/CNIptOG9m+um0G7l5OyXVZgCcErGxWGKdVbB2LJAqD4vy8nV3fBrZVkgs5P+h56edgZ/fPYV1HjtrarjxeVCWTCqo6+bwrieRswdgoz2TgUbuWFNH1zv5dWETjCFAnl/Oa4Vq6y32NUyhhM7qxXFxsmtWEY/Gi5o8W/0oxX/mtaHU9PxQjgzW7E0CrgOXqWQZvbeON+ml3/tVClMMt76oVVe+KHVug9r3Adx0zeHP+945yePyMQ3wj/jGc8YMv4BZPIf1RwsHUQAAAAASUVORK5CYII=",
			trepeat = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/C7Pr2+PTwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAABaKCT9AAAEyElEQVR42u1bWZKjMAwFrfe/8UBCEi+SLScmdNVEX1Pd0+hha3laWJaf/OQnbwkoixDhISTCCt9Srky4WrLhOB0FMK1tQdHz1He1PzCccg4guIaFdL76dUyQG/eop6u/Cds3wduvZPDu3dfcPHB3QxeC8bD7u4xYiaLpcZvjP58Ce1ywnBPV1r9y/PSpNnLvDsGIEASW/vgdlKdP3Dk8rZyFrcfRW68fDDJK3iHo64dv3P5AfCljxoEb1jEA+fEPhjfG+hrSHwWeJg1bgodEIVChf9Uh/a+wtvkb73n4GQiI/EycQqDCnrp+SPXrw6bazT+md1gR9AAvA/r57l69VEiWj5Qesd0FR/yQ8tfXcCLWtimt+PBFjN6/hGmAl4i1MH7o+6Gkx680mASJ/fO8oev6YeL/4ql/0FEMnQIb4UAj+lHMPMh7Jjzk5pYVjDJq3a9B0gNx/VAbNkZOIoSaKXOdVSi7Yc8NAF3t7URY5uLyHgQhO2IMBICRNHyvGLB1CMUZD7CvAa6v5CeQAoD5S/ic5qv0qDE0ABgXMF5lpKcgPgANecB7FUZiC9Y1+PkQ49VFuJBAcNRIh4K8dfpWBqipOTmBAAJlxYCQS7/ECQTUqSneBcBLDAC0CopxK/D1P4JN8wBoOe39PQCZC8qZ+p1QSF/Tb4dC+J5+G4BM1C+9J1kAztC/7mXLxmE0K6E2FmUA0Hn6tUUhUx4JJmo6Q78tYN0ALvMuoCcWbPxiQ08s2FNanAB2x6osEg0iMLO/6ZUMJsOGSQ7gQtmwbGj4XtK4XJiWy0QmGeBnAOBiAHqh/t0GeLkWAF2qf6tllp/8d6KXuv0t/18LgC4GwOu1kUdPzL1BA7gWAF0MgB369VhKeIxEj5JiPkGy+Ke2OOTkxQQyCLjGhhEw8QJyE4huBqBOu4DMBCBczHwOAK26KAyA5xVuZADY7f4QIWscwtMMoHyWU5ftBUUyreNlYuVsdSe0/Uc8zwCrIqShgefZH/i3iZ2Njzn60Z/e99vXk/VTsH1NEwNQc3hvA3i2exEm68dY+5pnNa6rZBPtn9MsBNxoTzVHiZOCkHQjqjvSpwn9y3oVamSSJx9PMGquo0OTPPmMDBhdQ/Tb18+7UWeb4KMZZnODKA+FYu9/Dc8RzaapNIgivU6dnVscmKSm+1wvaoEtR6Hk3+zZcRBCtlUn0iN1SaeSLWflsV2CfPsXtT+NeAUChzTl1tRcKIBipVAAsDsNeAJgz1yAY8tbXGzy7XaLfVYNBwBtGKyKtdOS7NNYe6W754YC+vHfsbkQai4VtTaKbgYbC+cYK4XGt7oSD6Lo9ty2P+VnLg1PZLTw4DatkfzqtbGDAYyBfTIoiVCHVnFBGNO/ZMPRqKld612SHq3T8qbS6GcFP3swlbcS0oUeiBYNODBOv290HyJSzIPSVwjQWiNUyUf7NKmlRGg1Gsma23uK8ZWuOHGEFp2KQ8hpoMSZM3QoRWyrrQiYGi8dIDAMpw6Gcq08zmXRsZSaV/n9sjo+TOlIW03ELRHmPczdI3GduAu2BPqYt83yXcicUePMUaQOfGQ08/R7ZGD4G59vfewkcNW3buEN3LMw4Lna218cIol+85vLIxXvs43Wdx4/+clP/rr8A4x3IRw1+/uTAAAAAElFTkSuQmCC",
			chome = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/M8vsExvjwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAInKltAAADR0lEQVR42u1b6ZrCIAyUnO//xqtVK1ICtBxVl/m37dcyyeSCrpfLxMTERB2Q8czlGZxzxKdZT+4OPdH8O+gMHdT5kOHrk3vHYBkQXAgYKQO7GOQM+Rk9LQbFouf+xe0yWAbP/bTJxwGxKLHFdJwMFI85XwYelH1slcWOMjAkwo02sdFTfkrf7pMNmnOyL5D0672pMKN+gVDYe6VXPoppGtplkrtkf7C+gtihIt2zfwmM0NfSOh/t9OIoq9YyqGmQmiHfUgZTfn8QSMqAreSX1FAGnB4a6rM/bD6bgSwhA7co/hi/A2SGvFQHgl38yVtUS2SguuIfZj+8Wca2pVoRCFzgftxQTcjArYq/Rq6LLQMdCwS7klD0upcutgzaoPev8m8sVbPyvMiV1iSErPyRV5XIUNYaOC+/ZHhXySBZ+c2U0oJsoPLwA6P4Sgn5kCSXVgQzpaXoeVsG7w4XPW/Ir+UeVNM2za8PHI1jkD0d1B4SjHz01o+PXmV5bGcdp0c1zo1esr+O645A4Ezv3dPPXk4InWa3BrFGr2NbLbFMVeOGGvLL0fH65W01qEF0fYq2GKoaqCge0r4LOM72mVEHRzo2WidujYWo/Fo92KthWKiBpGaMqq3N6oR3Kx5Xw9ygyuSLxmK0hVNAALZBAc3OOdiZkod/y6ZctDligNAJmxiA9wvS+LgtHBfZWQYDI6KA60bgqqnIWo0xc/zfhYDxduhKgKIvf8svPIEAJo4bQDsQAE4dqQTTMPbwAF6YkhsUJgAgwZckjQiApzmLSMHn5n4E9pXPXyFAH0Lg8nsEro2DFyCOJICiSteMjVVXUDQJUCMCRmdJHUU1JSAuB2xIQK0KlQJ1JZB3QCTYoCeBa/uA3H9SdCCgquKlH94hRhC0JwDJpwYQoORT3JOATgL/jADtI4ADCNBxAtqQAOwjQP+HAJwtwSTw2QRkEhhGQNoR0EOF6LcJlLTjTyXAk8BvEDiyL8BvJIC/RcA1JMCp1o7jPICPjfmyK+fb+a+IPj+FkD4hyw7+kAcep6t0B6zwDyLcPmDlT0hqAd9FwPjKUgOq/hnPUAfcvvlWU3gG7i2M9cgn6OUo+pZfa1aZWE7MAlwmJiYmyvAHPl4dJH5joVIAAAAASUVORK5CYII=",
			cworld = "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",
			csea = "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",
			ctools = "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",
			cmoon = "iVBORw0KGgoAAAANSUhEUgAAAIAAAACACAMAAAD04JH5AAAAkFBMVEX///////////////////////////////8AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAYmdRIAAAAMHRSTlMA/dAur1CRbwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAyz+/3AAADmUlEQVR42u1bXVfsIAxcyNf//8e3Xt1KK5RAmfQcjzz44K5mSCYhwPB6/Y2/MTtITJXzNlLafrCyBho33cyeRtaomVeMb+YtaOpcs56SUoR5aVhPWSLMW8P6Nv0Q86k55JHZM7/dHxB9OZnPbPTSLyABzOdTxP+7nMPCr6d0//R4mH3K1XTjKP9bPdvD4q/1YmNB/C/dX5Z6+vod2r60at0XLouzfyz1QQSQ1kr3/iDO/snVMQGQ5kprIQEo7FM9MyTIPjcqA7YEU7vTeDsAWwJyu9OxCAdw0/87Ngqp/9wkh4YQMLfBSQgBqMnOHBIAeT0SAbpstRVPQb7cauAjYOnKRkAE8uVex+A5oNd7PUZTgNJ1kDOaAny92SQ0BXoOEHQr1HHAG4A85YB3EhA6BaTzBXQNyJ0QZfQybB2EGR0BegjAu9vkXowYHAF5CkA/AmAAjjMXKAfIseVkZB1wUAC7GntOfaAdoefYzZCrYXas9ch9ISXH7ATYFHs4uKNEtuPXBANeD6jLu8ADanYBMBwJfAAEd0SbfWdvuDuq5APAsBg4ARgsD5wAcDHwAlBUDJwkdLTOqD0BmobszXADuUDdJSZjipE/vzRB7gv8nqUMqQXkn5cmCA+z/79mSBDYzy1JiEzQgchyAmSCDVR5SgDthIwE1hKABkMFRgEIdIhZeT0CG0rv74s9ptVaAbp5tQq6qhi43PZKc6hFbRpWl+iMMik3iaXj+pZRLRtpzW97bs0obIbUfFZ3NA17tBSZJKMhXRgvqfEHlVN2QRBuLzo0UV34KCqVrh7zstzwhEBQUlVqVtWiFnpM69xb07zWbvNDBcT33C/rLU9ltlQUvqwmtMuPzxibtYsmVZpNtWmuf5D7qT3achqngSGIdbYudz7KUB1bULmxxNAlhqzkkuDoPbEu1WXfmwiWdveKs9mZ3vt80D7/TAfXcfAhE+613UREU2cQ5SIngJNAGhKSyuuRjo9vtlu3O86CiGsQyKhHy3VeF4qTbUrQy8uk6TYlKbz7fGK2ttKaFxRFt2B3VO2zTriV0Udd/cwesGgT5jZwfOsliywgss2/JTr0afMcOrd7Tghkyx4h/ex5Tbp9yfFveP0DHxVqv8Dj5W+wSNNV270v/2Ufsngxq0H4bLo3ILo/OkS+gKOhrnv18dEcBF5+vUn9xr/gCEjo4XMDGyFfXHatyzNvTjsVAoCCy6z/KAxRtv/Gbxv/AEvoFDaDdecuAAAAAElFTkSuQmCC"
		}
		local ABC = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local VAL = {}
		for i = 1, #ABC do VAL[string.byte(ABC, i)] = i - 1 end
		local function decode(s)
			local out, acc, bits = {}, 0, 0
			for i = 1, #s do
				local v = VAL[string.byte(s, i)]
				if v then
					acc = acc * 64 + v
					bits = bits + 6
					if bits >= 8 then
						bits = bits - 8
						local div = 2 ^ bits
						out[#out + 1] = string.char(math.floor(acc / div))
						acc = acc % div
					end
				end
			end
			return table.concat(out)
		end
		local slot = { leviathan = "leviathan", fish = "fishLogo", shop = "shopLogo", beli = "beli", frag = "frag",
			volcano = "volcanoLogo", mirage = "mirageLogo", race = "raceLogo", kitsune = "kitsuneLogo", fruit = "fruitLogo",
			tfarm = "tfarm", tgauge = "tgauge", tlayers = "tlayers", trepeat = "trepeat", chome = "chome", cworld = "cworld", csea = "csea", ctools = "ctools", cmoon = "cmoon",
			wave1 = "wave1", wave2 = "wave2", wave3 = "wave3", shield = "dungeonLogo", portal = "teleLogo" }
		if maker and writefile then
			pcall(function()
				if makefolder and isfolder then
					if not isfolder("MoonHub") then makefolder("MoonHub") end
					if not isfolder("MoonHub/icons") then makefolder("MoonHub/icons") end
				end
			end)
			for name, b64 in pairs(FILES) do
				pcall(function()
					local path = "MoonHub/icons/" .. name .. "_v2.png"
					writefile(path, decode(b64))
					local asset = maker(path)
					if type(asset) == "string" and asset ~= "" then IC[slot[name]] = asset end
				end)
			end
		end
	end
	IC.logos = { [IC.frag] = true, [IC.beli] = true }   -- coloured pictures: the theme does not tint them
	IC.big = {}
	for _, k in ipairs({ "leviathan", "fishLogo", "shopLogo", "volcanoLogo", "mirageLogo", "raceLogo", "kitsuneLogo", "fruitLogo", "tfarm", "tgauge", "tlayers", "trepeat", "csea", "wave1", "wave2", "wave3", "dungeonLogo", "teleLogo" }) do
		if string.sub(tostring(IC[k]), 1, 13) ~= "rbxassetid://" or k == "leviathan" or k == "fishLogo" or k == "shopLogo" then IC.big[IC[k]] = true end
	end
	IC.fruit, IC.sea, IC.volcano, IC.moon, IC.swords, IC.gear = IC.heart, IC.wifi, IC.flame, IC.cloud, IC.repeatI, IC.settings
	local ROWIC = { sea = IC.wifi, volcano = IC.flame, fruit = IC.heart, swords = IC.repeatI, dice = IC.star, bone = IC.layers, egg = IC.star,
		dragon = IC.flame, boat = IC.wifi, haki = IC.shield, boss = IC.crown, boltE = IC.rocket, cake = IC.star }
	local RULES = {
		{ "menu key", "keyboard" }, { "keyboard", "keyboard" }, { "key", "key" }, { "cooldown", "hourglass" }, { "next spin", "hourglass" }, { "time", "clock" },
		{ "fast attack", "rocket" }, { "hyper", "rocket" }, { "attack", "rocket" }, { "click", "finger" }, { "speed", "gauge" }, { "stat", "gauge" },
		{ "haki", "haki" }, { "armament", "haki" }, { "buso", "haki" }, { "observation", "eye" }, { "instinct", "eye" }, { "v3", "sun" }, { "v4", "power" },
		{ "dragon", "dragon" }, { "lava", "volcano" }, { "volcan", "volcano" }, { "golem", "volcano" }, { "bone", "bone" }, { "egg", "egg" }, { "magnet", "volcano" }, { "island", "volcano" }, { "prehistoric", "volcano" }, { "dough", "cake" }, { "cake", "cake" }, { "tyrant", "boltE" },
		{ "boat", "boat" }, { "sail", "boat" }, { "sea", "sea" }, { "zone", "sea" }, { "terror", "sea" }, { "shark", "sea" },
		{ "gacha", "dice" }, { "random fruit", "dice" }, { "fruit", "fruit" }, { "store", "save" }, { "collect", "finger" }, { "sniper", "star" }, { "buy", "star" },
		{ "elite", "boss" }, { "boss", "boss" }, { "priority", "layers" }, { "bring", "layers" }, { "height", "layers" },
		{ "weapon", "wrench" }, { "tool", "wrench" }, { "afk", "power" }, { "farm", "swords" }, { "mob", "swords" }, { "quest", "swords" }, { "level", "swords" },
		{ "theme", "palette" }, { "color", "palette" }, { "accent", "palette" }, { "font", "code" }, { "text", "code" }, { "blur", "eye" }, { "glass", "eye" },
		{ "transparen", "eye" }, { "opacity", "eye" }, { "scale", "monitor" }, { "size", "monitor" }, { "round", "monitor" }, { "anim", "rocket" },
		{ "notif", "bell" }, { "reset", "refresh" }, { "status", "cpu" }, { "plan", "crown" },
	}
	local function autoIcon(text)
		local s = string.lower(text or "")
		for _, r in ipairs(RULES) do
			if string.find(s, r[1], 1, true) then return ROWIC[r[2]] or IC[r[2]] end
		end
	end

	-- ---------------------------------------------------------------- saved settings
	local FOLDER = "MoonHubMobile" -- [MOBILE] não sobrescreve as configurações do hub original
	local OLDFILE = FOLDER .. "/Main_V2.json"
	local FILE = FOLDER .. "/Main_V2_" .. tostring(LP.UserId) .. ".json"   -- every account keeps its own settings
	local FS = (writefile and readfile and isfile) and true or false
	-- the saved settings of every account that used the hub: { { label =, path =, id = }, ... }
	function L.AccountFiles()
		local out = {}
		pcall(function()
			if not (listfiles and isfolder and isfolder(FOLDER)) then return end
			for _, pth in ipairs(listfiles(FOLDER)) do
				local id = string.match(pth, "Main_V2_(%d+)%.json$")
				if id then
					local nm
					pcall(function() local d = HttpService:JSONDecode(readfile(pth)) nm = d and d._AccName end)
					out[#out + 1] = { id = id, path = pth, label = (nm and tostring(nm) or "Account") .. " (" .. id .. ")" .. (id == tostring(LP.UserId) and " - this account" or "") }
				end
			end
		end)
		table.sort(out, function(a, b) return a.label < b.label end)
		return out
	end
	function L.Load()
		if not FS then return end
		pcall(function()
			if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
			local src = isfile(FILE) and FILE or (isfile(OLDFILE) and OLDFILE or nil)   -- the first run of an account starts from the old shared file
			if src then
				local t = HttpService:JSONDecode(readfile(src))
				if type(t) == "table" then for k, v in pairs(t) do L.Flags[k] = v end end
				-- the new interface is the default: the old saved choice of the classic window is dropped once
				if L.Flags.UIStyle == "Old UI (Fluent)" then L.Flags.UIStyle = "New UI" end
			end
		end)
	end
	local saving = false
	function L.Save()
		if not FS or saving then return end
		saving = true
		task.delay(0.5, function()
			saving = false
			pcall(function()
				if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
				L.Flags._AccName = LP.Name
				writefile(FILE, HttpService:JSONEncode(L.Flags))
			end)
		end)
	end

	-- ---------------------------------------------------------------- root gui
	local gui = New("ScreenGui", { Name = "MoonHubV2_" .. tostring(math.random(1000, 9999)), ResetOnSpawn = false, DisplayOrder = 9998, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	local okP = pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
	if not okP or not gui.Parent then gui.Parent = LP:WaitForChild("PlayerGui") end
	L.Gui = gui

	-- ---------------------------------------------------------------- toasts
	local toastHolder = New("Frame", { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -16, 1, -16), Size = UDim2.fromOffset(280, 300), BackgroundTransparency = 1 }, gui)
	New("UIListLayout", { Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom, HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }, toastHolder)
	local FL = nil
	function L.Notify(title, msg, dur)
		if L.Flags.Notify == false then return end
		if FL then
			pcall(function() FL.lib:Notify({ Title = tostring(title), Content = tostring(msg), Duration = dur or 4 }) end)
			return
		end
		local t = New("CanvasGroup", { Size = UDim2.fromOffset(270, 58), BackgroundColor3 = C.bg, BackgroundTransparency = 0.05, GroupTransparency = 1 }, toastHolder)
		Corner(t, 12)
		Stroke(t, C.accent, 1, 0.7)
		local tbar = New("Frame", { Size = UDim2.new(0, 3, 1, -20), Position = UDim2.fromOffset(8, 8), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, t)
		Corner(tbar, 2)
		Text(t, title, 20, 8, 240, 16, 13, C.text, FB)
		Text(t, msg, 20, 27, 240, 18, 11, C.dim, FR)
		-- time bar: shrinks while the toast is on screen
		local life = New("Frame", { Position = UDim2.new(0, 10, 1, -5), Size = UDim2.new(1, -20, 0, 2), BackgroundColor3 = C.accent, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, t)
		Corner(life, 1)
		do
			local low = string.lower(tostring(title) .. " " .. tostring(msg))
			local tone
			if string.find(low, "could not", 1, true) or string.find(low, "cannot", 1, true) or string.find(low, "not found", 1, true) or string.find(low, "failed", 1, true) or string.find(low, "locked", 1, true) or string.find(low, "error", 1, true) or string.find(low, "taking damage", 1, true) then
				tone = Color3.fromRGB(240, 90, 100)
			elseif string.find(low, "saved", 1, true) or string.find(low, "loaded", 1, true) or string.find(low, "copied", 1, true) or string.find(low, "resumed", 1, true) or string.find(low, "deleted", 1, true) or string.find(low, "imported", 1, true) then
				tone = Color3.fromRGB(80, 210, 140)
			elseif string.find(low, "appeared", 1, true) or string.find(low, "spawned", 1, true) or string.find(low, "full moon", 1, true) or string.find(low, "is open", 1, true) then
				tone = Color3.fromRGB(255, 190, 80)
			end
			if tone then tbar.BackgroundColor3 = tone life.BackgroundColor3 = tone end
		end
		local pop = New("UIScale", { Scale = 0.86 }, t)
		tw(pop, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		tw(t, 0.35, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
		if Style.anim then pcall(function() TweenService:Create(life, TweenInfo.new(dur or 4, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play() end) end
		task.delay(dur or 4, function()
			pcall(function()
				tw(t, 0.4, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
				task.wait(0.45)
				t:Destroy()
			end)
		end)
	end

	-- ---------------------------------------------------------------- window
	local WW, WH = 760, 500
	local win = New("CanvasGroup", {
		Name = "Window", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(WW, WH),
		BackgroundColor3 = C.bg, BackgroundTransparency = 0.06, GroupTransparency = 1, Visible = false, Active = true,
	}, gui)
	local winCorner = Corner(win, 16)
	local winStroke = Stroke(win, C.white, 1.4, 0.35)
	do   -- border fades from the theme color into the background
		local edge = New("UIGradient", { Rotation = 55, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0.82), NumberSequenceKeypoint.new(1, 0.35) }) }, winStroke)
		L.bind(function() edge.Color = ColorSequence.new(C.accent, C.accent2) end)
	end
	-- subtle top sheen as a child frame (a gradient directly on a CanvasGroup would tint every child)
	local sheen = New("Frame", { Name = "Sheen", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.accent, BackgroundTransparency = 0, BorderSizePixel = 0, Active = false, ZIndex = 0 }, win)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(0.6, 1), NumberSequenceKeypoint.new(1, 1) }) }, sheen)
	L.bind(function() sheen.BackgroundColor3 = C.accent end)
	local wscale = New("UIScale", { Scale = 1 }, win)
	local function fit()
		local cam = WS.CurrentCamera
		if not cam then return end
		local v = cam.ViewportSize
		wscale.Scale = math.clamp(math.min((v.X - 20) / WW, (v.Y - 20) / WH), 0.5, 1) * (L.UserScale or 1)
	end
	fit()
	if WS.CurrentCamera then _track(WS.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(fit)) end -- [MOBILE] conexão rastreada
	L.Window, L.Scale, L.Fit = win, wscale, fit
	L.rowCorners = {}
	L.cards = {}

	-- left rail (categories)
	local side = New("Frame", { Size = UDim2.fromOffset(76, WH), BackgroundColor3 = C.side, BackgroundTransparency = 0.4, BorderSizePixel = 0 }, win)
	New("Frame", { Position = UDim2.fromOffset(76, 0), Size = UDim2.fromOffset(1, WH), BackgroundColor3 = C.white, BackgroundTransparency = 0.93, BorderSizePixel = 0 }, win)

	local logo = New("Frame", { Position = UDim2.fromOffset(21, 12), Size = UDim2.fromOffset(34, 34), BackgroundColor3 = C.white, BorderSizePixel = 0 }, side)
	Corner(logo, 10)
	local logoGrad = Grad(logo, C.accent, C.accent2, 45)
	L.bind(function() logoGrad.Color = ColorSequence.new(C.accent, C.accent2) end)
	local logoLetter = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, logo)
	drawSymbol(logoLetter, "moon", C.white, 34)
	local logoImg = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false }, logo)
	Corner(logoImg, 10)
	local LOGO_B64 = [==[/9j/4AAQSkZJRgABAQAAAQABAAD/2wBDAAQDAwQDAwQEBAQFBQQFBwsHBwYGBw4KCggLEA4RERAOEA8SFBoWEhMYEw8QFh8XGBsbHR0dERYgIh8cIhocHRz/2wBDAQUFBQcGBw0HBw0cEhASHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBwcHBz/wAARCADAAMADASIAAhEBAxEB/8QAHQAAAQUBAQEBAAAAAAAAAAAABwAEBQYIAwkBAv/EAEoQAAEDAwMCBAMFBQQFCgcAAAECAwQFBhEAEiEHMRMiQVEIFGEVMkJxgSMzUmKRcoKhsRZDU8HRFyQlNWNzkpOishg0RoPC8PH/xAAaAQADAQEBAQAAAAAAAAAAAAACAwQBAAUG/8QANBEAAgECAwQIBQUAAwAAAAAAAQIAAxESITEEQVHwEyJxgZGhsdEFMmHB4RQjQlLxM2Jy/9oADAMBAAIRAxEAPwDFulpaWvWhxaWlpa6dFpaWlrp0WlpaQBPYa6dFpe31OB9T7a7RYkifLjxIjDkiXIcSyyw0nctxajhKUj1JJA0UDKa6SK+WoS48m9UeWXXdqXUU5fZTMIEFO9JylUggnIIbxjdribC8NUJzlYn9MrjocODNuCKigxJo3MmpK2vqR/GI6cu7fqUga/F32MbZg0yrQa1Tq/b1UK249Tp4WlHjIALjLjbgC21jIOFDzA5GuiG4lch1as3dVayWn3DHakR8SH5cvG9RX4ihuQhOCrnOVJA9dS1n0CZDqFwdPagUPNV+mfP09xs5bVJbZMmI+gn+NAW2fosg9tHuW66775+Hdw8Y0oLDLWDnS18QsOISsdlAKH66+6CTxaWrPb/T6v3HSZNZjRWo1CjZDlVqD6Y0UK/gStX7xf8AK2FH6anGLeoVoFxdZSxXqq0SkQ23SIDSgey1pwqQfdKClA7FR5GiVS2YjUpM30lYoFqT7gadloXHhUdhW2RVZ6/Cis/Qr7rV7IQFKPtq4wbhodnEC0KW1Pqqe9yV6KlxaT7xYasoaHst3ev6J1XLguGdcctmRUpBeEdOyOylCW2IyPRLTSQENj8hn3J1C1CeIkNxzPnxhP56VUcD5YRwr8vPtCDTa2vq6ifQa9KclXU66XaFVpBSlSn84VDcIAHhO4Gz+BfbhWhepKkKUhaFNuJJSpCxhSVA4II9CCCNOjTanbEliLVYcuBLLTUpKHUlt3w1gLbcHqMjCgfy1cepSE1ldLvFpKAuupW3UQ2MITUWseKoAdg6hTbwHutXtokfGlzqJh663OolD0tLS1sTFpaWlrp0WlpaWunRaWlrtEiSKhLYiQ47smXIWG2WGUFbjiz2SlI5J103WcdT1s2XXrvLyqPTnH40f9/McUlqMwPdx5ZCE/lnP00WenfQuTVa0KYKV/pPdDeC9SmHtlNpmfWbKT95Q/2TZ9MEntrY9t/DVQqZEjVDqLUE3E7EALNKZa+XpEM+iWoqcBXtlec9yNMKqlukNidw1/HfHdGqf8mvAa/iYmtHorDrsjwWJdauuYk4ci2hAK2Gz7LmPAIH5pSfz0Xh8N063qHJrNS6f2hb9Mho8V6bd9ffmrbT7qQzhGT/AAgck4GdbKfn/YNKeluqiUG1ILCnypLaWUMMpTkkgdhj0H01gHr18QEm/KqtsMut0uGsmk0p1XDSgSPm5aPxOnHkbPCQcnI+86kMXWCgKNTqezcLnhGA8AAPH1ny35sWmKm3NMpNApMemNvN0tVLpfyb0wrb5dTuJWMIWkJJwQXkq0LrjrNPUh+SGAp9DZwlPlbBA4SB7DgDUzVJkmf0gpFQ8d2S/wDNzDOccVuV4ipTOVE++0MD8saHqahGiVOlvzQTCblMuPgDJLaXElXHrwDoNq2nEbKoAsIdSubWAhDv2hpfui37Bpbb0iZblMRBXHZCQqRPVl+WUZIK3N6ylKe6vCCfbTWlXHTU9TKG+1PFNg27CTDjuVlYZc/YsrQkOJTnapTrhJSM7U++Nfa11GTWa3V3rRYcoianLekyaqo7qi94iyo73hy2k54aa2/zKV31Wa9R6NSqa3LekPvF1XLjrygtxfr5U4/UnP56VfIFQLL528/SABbNbZfadAxYlIjIbEyp3A+wkB15p5FPikgdmwpDjyx/MoN/kNOfnbcaTGk/8mteUEp8RG+quuR5B7p3pLAUWzxnYoZHqM6opl0tqS3LhB5ezkxpAC8L9FZx5k/Qjv7jT1FwvTHi9IkeO8TkqcWd39TpIqbrjy+/pFhgOHl95LXRddXuV9pdZkPJCMJbbW2WWWGx/q2m8BLaPQJSPzycnTV+pMlDaNwyBndn0/36INkXTFhQJq1yd7iEZERZyVD14OQRqBqk2h1t9fzdvx0qcOfHp6hFeSf0Hhq/vI/XVNTZ8NMOHBLbubxzJ1cWLWVNchtKdylAD69/6aKXwydMXur3V+kNvsKNv0NxFQqClDy7EKyhs+5cWAMfwhXtoe1GwZrJcXRnlVDby5EW14M1r15aOd4/mbKgfbW1vgehO0CznpMyVASmdILjTDG3xAoZB8dQOS56BGPKn8zqU0KjXUi1hEGm2hEl/iZ+F26Os3VKmV6gyqXBhinJjTJE1xQwUOKKSEpBKjtUfYDA551ja2oUq4KJddnxUGbNZW1PhIbwN7sZ4srIycAKZeOcns2PbXrpFedqIksSEANEYSUHGQfTXm78Vnw/2P0gVS36DcFRM6tylNfZs1CHENNnlx3xAEkJSSkYIOc9+NJpuabWMBThOcAtctmpW54AqTTbLrq3GlMh0F1h1tWFtuo7oWODg8EHIJ5xEaN1z2a5eFXv+vvyg+xGeaqa5MZYeSIbzim0PIKSQvaQ0o45wpYOCDoY1KxrlpEZEqXQqh8itAcRNZjLdjOIPIWl1IKSkjnvn3xr19q2YUsLobqfI8I2tRw5rpK/pa+AggEHIPqNfdRyeLS0tfCQkEk4AGSfbXTo8pdLm1ypRKZTYrkqoTHA0ww0MqcUfQe3uSeAASeBrWPQjoNJuKTIhUSaY8Jgliu3awPMtX44NPJ7D0W96/lgGD6E9FahXaiigMFyJWJ8dMi4KgkYXRqevlERs+kh8cq9Up49Fa3NVpVH6cW1Btqhw2osdhjwWIrPAZbwRk+5J9TyTknTgGVgiC7t5Dj2ypVNOyr8x8vzIShTrcsOFGtW0IcSl0aIrat8DO5X4lk8laj/ABKySfpoiU+dTq2lxMd4SURHACScjdjII9+/f6aCsa1KtU3IXy8dTrckZbe7ox2JUR2/XXyp9Yrf6Y0qp02iKjVysQ1n5+WqQGKbAcxwh+ScjeP9k2FuH+EaPb9moIg6Nrvzckzq6Io6pzg0+LTqtNrFwtdOrcjyJ4pnhzKnHhk733z5mWSQOG0cOLJ4+6MgjWdb2gB+hUy9bsiTrpr1VW4H/lJiWIsNDatoDhaSpTilAA5bUlI7HJ0r86qt1uVNLSGKq7JfXJWp2MWKah1RypbcPO59Wf8AWSlLJ/2ae2htUazU65MEmq1CRPfSAlJkr3JbSOyUJ+6hI9AkADS/1KrRFCmLAeZ33y7MvoOEwMoUKBJaqX9RkQVRaHSE06kvZ+dpJffeQ+VJCVKStxRKF4SnB90JPpqgS3YjrS20ykrQfuKWNqv1HoffHHtqwQ6FVL4uaBb9JZQ5MmK2JCuENgDKnFnHlQlIKifQA6krmpFKp7jVOpEdJpkcZTNcSPGqKuQX1fwoVg7EDgJwTknOkOXqjPQZaTCCwvuEqtJmtRYeSrb4QJWf9/1zpu4l2vykS57imoaQdjae6W08kj6/X1JGushky5KY4GI7WFOAdifQf79ft9C1R5SgMJ3JYGPbG5X+AGkDSx0ixwjaY+0mrIKWUxooQlKUNcFpPuD3JB7k9+c99SchlMgeFIbSpxHG7ufzCu+CMH9dNqrDwtD2PKhWxf8AZPr/AF/z1M0qH86zHQ64hstKSyp5w4TtUcIJ+gVlJPpkfTTEQsSsNQSSJB/Zam+Q4tKB2eT+A/zD2+urRbYiU+swWrqafapz5BElkcLTnGfyzwccj/DRTY6dR7Joz9YrMmK++woKEUkhD7f3VNZPJKgrjjGRzwToaXJcCJ0JNJjKcNuIdUuGzIIW7GJ/Bv749vbkHOvRfY/0YD1TZtQNfH6ecoaj0Ni2vCEfrFc9EnN0uHTPDdkxEBaZLQG1CCPKgHuRxnHbVUs++5lDrX2pDnS4NTO3xJLB8RSgPVaCQH0e6VYWPwq9dWj4dfh8q/W+pTBJqBp1tUpQRIntpSt5xahlLLaTwFY5KjkAY4JOqh1Wg2bRLum0ixkVpcKlyVxnahVJqHTKWglKlNtpbTsAUDglRzjsNJ2jbWq1jUItfdF1NpLve03Z0c6/R7mMWmVhUaPXXmypiSysrjVFAOCtlR5JBI3IVhaM8jsTSvjkq1JXZtDTWLVdlePLLUW4Y6uaYcAqGARuUsAgIVhJwTnI1iqiXbJt2VvcS6/SnXUvOttOeG406ns80sfu3k54WPyUCkkatnW3qncd00iiRl1WY9R5cfDjzLu2JVFocBS4tkfu3kZAWjJAISpPlIJRUNM9e2Y8/SA+EjFDx8K3UDpLQl1a2aZS6u7Nq8F0S5VaU2puSlttS1MpbTwkEZODnPv2Ggre9+w3IqJtEosG1oc9xS49LpEp9Mh5oZHivLKylCCeAAnKsKwABu0y6V7K9Qxbz037Pn09T1Qo1U8JThQoNqVIiqQgFSg42CtOBnc2oc5GqBdFXZrddkyoi3FU9CW40PxEBCvl2kBtrKRwCUpBI91H116o2wU6XS0jZ2yIzsLDcNOFuRGY8CYl1PPPdIfklRUcqUoqJ+pOT/npaWlrzCbyOLV86W0NMurP1yRC+di0QtKYhkZE6e4rbFj49QVjeofwtn31Q8gck4A7nW1fhP6eomXFbbUpn/m1uQ/9Jp4UODPljbEQr/u46d49idHTsCXbRc/Yd5jqIAJc7vXdNW9IenqemVmtwZbwlXBOUqoViaeVSZa+VnP8Kfup+ifrqgdbLnpdrVH7Src5uHAeQ22y6vKi6rB2oQBklRwTgf4c6JF2GXWaM6xAWv5iQ8hKUI/1gz90n0GOT+Wgp8RXT+fcvw5y3ZKHBUrYkfaLLJAz4TaiHR9f2S3Dj+XRbM5oE7UzAsTa3bvjEPR/uE5wDdRPiPdmU1dKplRdh0kNFoU6BJ2Pyc8qMmSn92gnktNEqI4UtOhTSLG6s9YIkOVb1vSqpRY6lsRExWWo8CKQfMhsbkoQc9z949yTnOhpUKahLi07U70HGUjgj0P6jnWo/gqt7q3TrlTOoMB2PYU87p0iopLcd3AwlbGeVr9MpBSRwew1HtNVnclsomoxLXOUiP8A4M+rbFF+0JUWgtSAfNB+fPipGM5yEFB/IE6AVdg123VKRU6JNp/7QtJcksLQlSh/CVJAPbOvaKWFqaQy8WyhQJcdIGAPoPfWUfihpltzI9OZqsWO4XlKYbedRuMKIhHiSnmwfuq8NBSDjO5SfprqKdIpzsRCQYhMp2NCZtegQWJUpMesXo14s+QTtcgUYK4SD6LkKTn+wlH8WrZ13olLp1OjVZhSWPCjhHgt7QkoBCWwP64/JJ9tB6u3E/cdwzKq+gNLlr3JYT91hpICW2k/yoQlKR9E6/FxV1+qSaRSpLylw2kRkrST+BJWsj+iyNXUNoSns70iLk6H6ylKqrSZLax+5ZNUpFOpbkmG7vqLQkBQSTuUobsceoBGuTFuyZVvU2Qywt4zahKQlDadylFtJBAx34GjFQet1Pk0p2nS6e81KUhaWnAoKbWSknn1Tz+fGBoYW3ehotuWrsQlbtMnOywD6lZcBB/on+uqHobIpGB7gjwsV/MY1OiCLNlb2kvZdiNXNOlU2qyEw3qeAiXHcGFrRjGU54Hpkn3GqNVSqgNzqY64mV8o8pC/DOUONnADqFDuFJAyP4kJPcafXRc8yuVd6suIaRLeQG30MApS6kDA4z3GB+eNQDr6JuyS35ykFKkjupPqPzHfUtavSC4KQzF8+I7ImpUQDCgz48Y8k1iVVPCXKkrkLQ2EIcWonKB2xnt9R76j3ztSpSklTK/3iR3H8w1IQrSqDVts1pA8SlOSnIgkIBIadTgpQv23JUCk+vI7jBTbRbOyQEtr9CVDCvqNR4zUzJiyrfymp/gi6yUa0mrgsury48SZUZaJ0CS+sIbkK8MIU3uPAVhCVAHvlQHIwZbqt8M9mivVW75N4rtmgynlzJjDrKFpbUs7l+CtSgfMokhO1RBOBngaxlKpyAovQ1svNn95HCgQR34/4f00zRJaTKZcU4t1kpKAhaiSyr0wD2540dMJexGcWFA1Esdwrgvz6tMoVOkQrdXMLULxkqKUhKRsSpZ48RSBvUM5851yoSg/Cl09TbkikS0h+RFCcuR1AHbIZB7qSM5A+8jcO33SpYIkvWHLoto3FTpFwVGS1UapTahEV4EWO2ktZUl5otu7C6l1a/wBsFIVyTUuqVyQ6pfyq1TrijVMT2I7gcjeIlURxttDfh5UhGQNuUqAGQewORrWS2ZmjKxMr1uVR6gztsechqVGWh6MtJJR4qCFtOpPcpJA9OxIPrqx/wChVHumRJfpdYapE6VIUpinVCOUxCVqJDbclBUEYzgB1KR/Nql1SE1WHxKbabRPPC2gAlp8/wAQ9ELz3HCT9D3KNh25TLroFLoxtpbUxmVLjTatGWtqZTU7EvNSnPMEqaQC4hQWMEIG1QPdlJiVwEXEaoxDCRcQYXFbdXtKrvUmuU9+n1FkAqYeGCUnspJHCkn0UCQdRerxSrgfuqya9Sq9K+ZXR4AqlLlvnc6w4l5ttbAV38N1Dh8vYKQkgA5zRzwTobg5jSTuAM10j6iUlVfrdLpKMhVRlsxBj/tFpSf8Cdel/QFEeH06uy6ztQm4a3I8BfbEZlQjMpH0CWz/AF157dIkpPU211q7MSlSP/LaccH+KRr0M6fU35X4X7DZRwVQ2JJAHcrK1k/1WTqimoZVU/yYDuGcdTHUA4n0/wBlrtu7gq4YzDbZW3Jy02c/u1E/eI9QcD+urldlRiQ6bKfqBabpkeO4uSXvuJaCSV5+m3OhdadvuLbRVVOlAiyWyPxeUcqz6D076addKym6bEpFtQHlfM3pXY1GBAwQzvDjyh9NqACf5tN23Zqf6hej00PPZGVUGMEdk83q2unuTpppTUlqmNurMISsB1UPeQ0pWPxJA2H8k63x8FlAq9s9NlVOvV91yn1V7xqZShIC0RWv4jydpcJ3bB2GDgEkayRWGmqpMty1Xo20txlU5MltsF2BMbkydxUTgKbUhSStBP3SFDlIBjuit2Uvpn1Vo1drVQfTQ6cp951NLK3UyyG1BsBIxkLUUnKgDjvjU+3UFRzhvYZc85631sFWnbOesFYiIfQiQWwVMgrKlnhtI5zj3z6687vivvj7VvmpU1h7emMhEDyn7oG114fqvwUf/aV760in4i4Ne6RVfqCkORILr70OJGlLShxxSMpSnAJ5UT2Ge/01511yrv1WROqkt0uvrWSVn8SiSpSv1UrP66QqmnSzN7/7BUYVkbGV4rj7n4d3hp/Qc/4nTWU4o1ltw5P7NX+AxpxTRimxyfvL3qP/AIj/AMNNKkClKXx3aWUn+ypP/EaQdIs6SUbcU3gg4I0wYdUKcoAH9g4vj6BWeP0J1PJihJCl4DYOSo9gNWi4KI09Z9o1am0mp/JrifJyp64hajOSA444AhaseIdq1AkDHlSATrWNiBxjlpFgTfSUhv8AaJBBykgEEeo02kQlsuJkMK8JSjhZ/Cc9sjTqmo+RfciP8MoO5Dh7BJ7A/T0z6atyaA3KjqIILCxtUFHBTn3/ANx0xaZcZTkpltIQPh5jXhc8W5LOpVPgOUWcplypqJbVJYbWSlS46XfJuUEYO8EDuOdXrqv8IcGzaZOrlJqTT1MiRzJkpqr2H0ISOSHe36EcngHnGqz8MFxu2d1OdhvKabkS4D8ULeO1tRSA4hw45IASvIHPcDvqhddus9b6t1pyO2qVGsmPJU1DD+UpfdSBukOkcKdIIIT2bSoJHqTIKbmvgTfKWOCmC2e6x3e33g6dvCHT20oaQ5MIOMrQlCdvphQ7+3b659NQEutR6qqQ85CKJKz+z8JYCQP5gR5j9dHfqn0Z6d2V0zte4bfuqZWajUpD8TxDHzGnLa2BxbCjt2NIUop3KzuPYAAnVH6OyWKV1MoEaqUKFMpdVlN0yS1MaDrSkOrCN4yCMglKgR7cd9egNldqePFcDXI5d9pGWZt+UqFPrym1qLcxyM+8wqM7sJBcQpOxaT9Fp4I12qFOXMEcJ4WsqQ2f5gMgfrjH66v3VLp9DtDrPeFIpzDbUGnygllps7kt70JVtT9AVEDTW7qG9bUK3wtITNcd+aCD3A2Ej/NP9dBTptUUs2YHvCFMkEtKLTq09Cjh1+EJTQHcL2KA+vBGrDRF1HqHVm6MiVDpzbjKw0qaVKQoJSVBpOxJUVKwcJ9TwOcDX7u6jtUC9KjT2TmJKSzUIpI4U1IaS8n+gWR/d01h0WpxKtT2KZBky01PcqI3GQVueIjlbYT3JTjIA5wUkaxHYdUnq7+dYKkjI6RlV4Yo82ZSGKjDqEWM9hUuFuLclSRwoKUAopGTgEJwcnGedR+i27cNCueP4V3wlPzmj4S5UZAj1OPgYBKiAHf7D6cn0cTxofXDbrlEMaQzITNo87eYU9CChL2w4UhSTktupyNyDyMggkEHTSLZbplSmRmMxJrpGoDqZbSFHHjSFsD83GXED/FQ16R9KJDVQ+GezXDghukso/vIJQf/AGka8xLKdkR7ztt6IEmU3Uoy2wtW1JIdSeT6DGcn216T/C5VqfcXSKpUeBID8Sj1aZGZVtI3MKc8dpQCgCAUucZA7aYcqIf+rA8+EJT+2Dwb1t7Rjd8isyem8+mW1Ijxa8Xw6wZRw0U+XIIwRuwFYJBGcZ0Oems1dnX1adS6g2hccipT54plPuCfWmpcSNIdBADbLaUpbyM+mcc+mihWYIjzZSGkqAQve3u7lJ7aqHUOTQ51lvUF6ZNVeE59iVRoVLhKmzA8wveHQ0kgpRnyFZKRyeeMa9euKa0cROTHPXfrp9JVVChLmBTq3dlmXrfNWjUWg06hSJtW+UNRRMkqkz3Q5tMhMdtQaA3chSyMntk5xQRZdMuTp7U+pl2Vs09hO+IyhCEfPVueEjISMYQlKilKiAThJPHJU4qKItPnsNOUSnmfR4yWESajNEzwloUpaimOwQ0p0urUo73FpTnB5GNDCq3G8/WZcuqQhUajKdW9ueWkjcs5Urw0hKBk8kABPuDrztqr4kFMfKNCbnhxz5tFu3Vtu740iyqkKHGYnTnzSoq3HYcVSiG0qXgLfCfdWMAnnv7aYOgyW4MUjaqW8nI+i1D/APHGn0mJWLlYenvslqlMyG2JEjPl3q52A+qtoUraOwTk4GNMY7i5txNSW04jQ1pkPH0bb3pGf03JGvOyyA05vEZaDSdIjgWHkD/VvuJA+m7I/wA9cp6AlwIdOGJKC2pX8JHIOv3LZNHqyiv/AOVfUCF+mRwf+OpyTTDLhL2JBcR50g+4/wD3H66HCTcHWcFLZR7b0I1+Elp5OVx/K40D99QHGfccZx65Gt7dMLOp3U74a6FRZycJeiFpCx95l1tW0EexCkg/mNY66OWHLuafPmW46HKzEYRLap76glqSwCUvNZ/CpJ2EE8Ddg+40J09+Ie0ejNIrduV81Fh9qWqXHgoiFchou8usqRkBO1YKgSoBQXxnGlVwHQYfmHN56KA06PSc865QAXl04qFm3EaNW2xClMKIYllP7JzJwPzbVwD/AAng+hL63bQdemmnsyF0esAFX2e6kOtuAd1ISe6f7J49RouT/it6ZdVn49IuijVZqEpRC1SILLgZ9MpW2suJ49QD3xolMdC4lVoEVy3qpCuCgSGw5EXUHVIkxx6FmU2NySOAMgqBHJ9NNobYgyqix58I2mKRAe+vb6898zhUem11Ud5msMxaZEcYUPDqsQOJDJWQhSiMkJCUrUo5GNoPcjGih8R/w9QqZ0VtJ62nzLp1ryQl51lKVFyM+Alcg7OFHxAlRI9FE+mi/YfSq6ozK2q1cNXZYT+68Gah51YJ43bmsg49d3PsNEShUOhUWlzYNGbYWwta2ZagoOl1zGFhw/iODgjsM4wNBU2xFqiogva1wd9jfXWJ2lFZgKZmauk9p0eZ08Yt64axSzSIry3oMB+npnSojhOHFskZUkKUTwUqGcn21A1G2qBYN40mVJtt9204k1uc5UanHcYdQtnKmmmvOlSitaUd0kYzkHWl4VChWzC+RoVLjQIbQARHhtpaSrA47d/zOqDV66ma6YlftysRoAzvaZjIekSE+qQ8F+GyhXZSgoqIyPL31dV+PVnestABEqZEcB5Sw0QFbCPm3AX84PrD6PT+sN2T+pNxMJgW3UJBmtJcICpaT91Q9m0gfeP3iTt4AOs99Wq9HvjqVVJtNIVS4YLTBQMA5OBjHoEISBq9dZPiiuPqYx/ojbED/Ry1HR8uotqBfkMp4IBT5UN7RgBOcgjnBxqqUqzzS+nlyXG2wfs6kx1AvEYCpDmEJSCe+0HJ/JI7qGj2a7UipyUc+083G1QEtkIOupklydR+n1abVh37KVTyoepjPrSnP9xbY/QavnSJ2Tc9Lr7kRouVK32G7mpyE58kiIoF1HHotoLSR6kI9tC+tSPHsSx4xO51L09zHrtUtof5oVrVPwH2SXnb8ueejbRGIxp6Vq+6tZG90Z9QEgZ/taipvhLMdPvbLzkatYkwb9Qpi6pRr+gVYIlQ7Xkhu36+7lUlZefQpmH4p5dR4Clq2nO0IzwO9AoTiZHSu9lTQfl0TaYYWewmlbgXt+pjhe7HoEZ9NdaBBmX5RUyqvcMiREojREeiwY/iS/BSkArabVtbV5Up3LBWsAAqBA1XK7cKauzDhQYiafQ4JWqJCQ4XCFLxvdccIHiOqwMqwBgBIAAxqh7vZ927kdvO5tQ3GLw559rP0/skV12G/FrMNusvBS4kZyQ3Gba5KN7zzqkgY5OxAUrtkp7a2oWpXwvqiVenzbam0WtUmCzLpsmpmO89KjtBtT0bCFeIFA+3JI7ca8+YdbnwI5jMv74ZX4hiPgOMqV/ZUCAT6kYP10cqLeTyq7ZcunPpdkW7GL9tRy8lxb6UvqfXGcHJCgguM84JKU47jXp7MtOtT6Eabwf5ab92YG7xjKQWouBe8cZvK3XI3UKhU2tyaPMo0yez4iIs0BLrQ3HhXHYgZBwDgjgZxrLl+Vp60XOodvolGkXPdVWc8Gpg+EubSxGUWWGHT2/aNhhSQcpLufxAjXEm9ran2XCvpVYiQ7clRkSfnZTobQhJHZRP4gcpKe+RjGdZJ65fFrZlWhxqVadLp9bpXjkz/t2klUWQjHC29y0r3A/yjIPBGOfK6bF1Dfs4ROO4tMhyKi9SobaIeUrc2ttFCSRg9iB68enudXKoU2NHuGhWpPe+RS5UGoUl3CS4044tCXXHFH7y055JOEkbQAByW+hVLt/rb1ypDjNtRKR9kb6xIagPn5BwNhKWghlScoV4y0rODtO3tyTrPV4xFyLtuJmepRlw6i8yttZ8ygl1QcJPvnOiLYmKIfxxhE6hTD98YkCj9N1Wn0/t2KI1LpsV2X4YOVOLWstBaz3UshDhJPcq9tDfo30/XcfT3q9UXGi5JgUuMEpA5CTIDjn9A1/nqqQl1/qLcDjlXqMqrPUaApwOyVlxZjxxgJ3HkhJWTzngHnWj/hKuiiWr1An2nWi0Yl30JASHCNrzyX3gpr81IUsY9duNKKvbpDuy+0CxPWMytT5zs59VLlQHKg8StKPD5UvZnPHvgE8e2pSD46XGmlPSIUA+VTjpCiR/DuA4z7k6KnV3oPXek9zyX6KzNk0VuX85SqvFbK1sc7ktuYBKVpI4J8qse+RohUCt9LbqoqJ120Sbad07QmXFCVQ2piz3djqdAbye/hqKfUDdgHTKaDIuTzxjUy+aZ3k3bUum1WM+0awqJVJQWE/LrC1tBadq8DBAzwQc5BGcdiCR0B6CU283WblvmsodM11a2qMiVmXKUD5nHiDvSnOSex9SQDzYqxO+HqGpIpj911ytuueFHhUqKYklx1RwEFYRhWTjtuz6Z0/iyK50xiyahJSLakTMsuMwktSZLKEn909PkjwwsHG4Ntuq3d9hG0JbZXr1LbN1ieHOUopCm9XERitoAOfaa0tC3aDbDKYlColOpsZP4YsdCMn6kDJ/Mk6udVlz4VEmSqXCamzmWlONRVuFsPEDO0KAOFHsOO+vN+o/EHVIsg/I3BcS1J4DguBw/wCAZSj/ANGNXKxvi1v+CXXi4a9ToiQ5JbqjSFFpsqCQr5lhCVI5IGVtqGSM6Bvg+1A2FifoQfvGVais1lXTdf294Z4jlxdSG/ti4avMZgSyVMUyG4thpCOw4Bz6euVHuSO2iX0ro5o9RrsSO665BkJalrQ4clEhRUknjjzJSnIA/AD66G0f4juj0unGrVKRV6PUnP20ikoiuPL3KP3kltKmylRPC0qSCTzg50Fer/xUS7xodRtWx6Yq1KPK8kmoVNwtTJaSMFCEIBKQoDBOVHHGU5154oVC2EjMS/bPidCpQ6KkljwsMu/uhp6p/FtaVm1R2h2zCduyvtqKFphubYrSx3SXQCVkeoQCPqNZ56gdduq3USkSqO5T6fR6bK8rseC0S64j+BSlubiD6gAZ7dtABdSnUOMqNGb8OMoALXGX+9/tqHOP5eAPb10xYqDz5JQ1HVjun11WtKkmRuT4TwzXbQk+kKHTut21alxhzqPbVWq7G4BaYkv5dSUjsFMlIK0/RK0/rq6fEj8R9G6jUCHZti0v7KtCC4H3SWgyZK0nyICB2QCSo55Jx/DyFo1yqkMCn1Archk7Njh3Lj5/G2T90/TsexGndT6czqF08gXLVWFRnK/MLVOZcTtccZbSVOPYPO05QB75J7YzQ4ut1Nx6f7eKa5GRis6gJu6r0uNLrlJoVPiMhHzdVfDaENhRUtSQTlaipRO0e4yQOda0b6m2xUqJA6IdLat4DVRadiyq4Wz4e0oUp0oPHiOr8wyMJAJweANY+FJbuC02XoykiXFcStaT6NnyrP8AdOwn6En00RLZtmfbPSW2+p9OUG6hGuB2M04pO5OW2ULbynjIKkuI7878adRUk4SLg59sNBnbdI+NBmdNK7Wbbq7bRlUyUGXXGnCAAAFJdbUOUKAUFJUMKT/UGEv5lr7Vp05KmxLqtLi1GY022G0tvuhRV5RwN4CXMD1cOpi5anDpN21mXWW5dz1qQ4iWiROCY0R5TiEuJdWyglTidqk7UbkpxjPHGqPUqjLrFQlVCe+qRNlOF151WAVqP0HAHYADgAADgafVeyCmd3OvO+DU6t1Jn4gtMSJ0VmVKESM68hDsko3hlBUAV7cjOAc4yPzGi/0x6SP35VSm0ULNUhvEfNVasRoBjOAgtu/Lt7n1YxnjIPodVnpt0uql8uNzGae7MgmaiAxEac8N2pSlJ3lhtXZISgFbjh4QjnuRr0R6SfD1RunhjXNcyoNSuqFGDTMgIxFpDKQf2Uff5sJBILqyVkD8I40hqy0kxD5r5b/L38N8EEIt98Cdy/BnciKAqXLvN6r1Bt1x+NR4MNLcOO66rcvwg68EtjPJUBn/AC1ky+LerVn1RykXCyGp6c5aElD/AB9dilY/I41qjrj8X8SvpqtuWbED9PdSqO5VnX3G/EHZXhBtSVAfzFQz7Y74wj25UajUWolLZekTZTm1tlsedajk9/yBJJ9ASTxpANRhnmTNu1s4Tfhv6jnpF1GTcT0V1dFkRXIUlaRyhKilaVJB+9hSBkD0J1aeudNsi+Lxfumx7wgurrig/PpoSoOtuY87oG3CTgDIVjzHgnONU+zLYp7rdSo9zwH110AFDK1qbWhgJO8tITjLo4WCrcCgHGQFao1RZlWfX5VOeKAW2wA40nCXEkpWlafopIBH9PTXonYm2emlZx1WNvrfh9MowJgAYjIy22Fd1Q6ddWKZMoFJFSdiOGnGnJRvMwPDw1MpAB3KIVxweQPro3UroFK6hXJMqcC3XJCWpLjjcGHN+VpVKJVuLJmJSVyHErBJRGAQhRI8TVR+HGyf9KbhjvpfUzJuGc9DjzE+VcOG2hCpz6FejjniNRkK9PFcxzo3fE18RcCyKGrpz06WxGTFaEOXJhY2Q28YEdojgKwMFQ7dhznAU6ZrMQmh14AA6n0A3zFBcm2kAF+VKjUOSpom3HngSHPFpa33FKB5G9+S66ec8q259tUwdUUojvQ0tFiK8CFtwH3Usr/tRn1OsqH5BB9iNDaQ8p5xS1HKlHJJ9ddGnYiYEppyItcxxTZZkB7aGgM7wUY827I5yMY+uq6+0bP8tGiBbfc4vW3lGVKqX/bW3jeH34YIDaL8TKo0WJULrnuKh0hteW24KdhW/KUkZKMI2oTgk+ZZByBqD62tvXF1ZrNMq12KeXSw9GVNqDRZjJcZSr9iwy2FeGgqGxI5yTk9zqr9D+qCukvUSk3M2wJbUVSkPsBWC40tJSsA+isHI+oGj31l6qdBLndk3ZSbdq0675Y8T5eTmPD8bH7x9IUd5BwSlPCiOe51lNqZTCq2BGo430NzpbT6+XBgVwiZBxzq1Wj1IuSxYFcg0SorixK3FXEmIQACtBGAQrG4EemD7++uUqw7qaose4ZNuVaNQZbiUt1STEW1FJWQAS6RtCTn73b21pe3vgKrgqTKbvvCk06musoKF079s47IUVfsUBzYDgDduGc5wBwSPLesinI3kxYQpfBozSqx0lNPi09oRn3Hm6087HBXOkkn9iCcgtobUjnnlWBg7jrM3xJdMKF03vVES2XZDtrVBnxGcrU61HfQopcZS6chWOFYySnJB9NNKuu4/hr6lSrKnXBVZVpJlsS5semPFgVKKoA5Az5FKSNigCPukZxg6IXxEfEZa3V6xaLQrZpc5oU6oofDspptpLaUsrSUIbSolI86RzgHBx21BhfpMWt4/ErplqObzNEFwuh1latzjRxn+JJ7HTtiPFK8SYyXWzxwSlafqlQ5B/w+mo5t4GqqKQR+ywr886el8E49dUKbRIMcUijUNV1U37fqa49teJmW+WlLdDY5LeEDurG0KHbOSBq7dZesjXWG+2ZEaJ9m2vSYwgUqGRjwWcgFagMgKVgcDOAEjnBJoBdSg7lgKQO4UMgj1GopqL8rPlIbBX8q6tG31WgEgj88Y1p4gTjxEK3w7dLK/e98wISKZKNutzQmqTnG9sZllPDiSs8FSkZAT9Qe2SNe0Om9Mp/wtw7aqM1yDQmVqUuoMrQtSHkvK/bhR48xA47+bbjWMpd6X7OtxumMXhWnLYeSIjjCpaihsqGEtqPfYrsMnBwR7at1DmKp3TGXaMxTr9OjyWrhcB8vi04R/E259MvFtvj8ROvQ2KkC3XJAGcdSXPOQF9Uq1YURP2dWJdbbSxsh1R2K5CcDaBtbbKXFFD6AAEjYEqHuQMaGI5AyMH20+qtXqFdnLn1SS5JmLABWs5CAOyEjslAHASMAAaZayvVWo2JVtz4eERUcMbgQ+9NKpc9Xotl29ZtWFMlyluUN1+GofNsPSZa3nXRkZbSWGkErT5iloJBA3a9Grlo1uwenM2nVcE2rBgH5pL7ilb4zSckLVnKshPOT5skHOdYt+E2hsRH7WmqSC4uFVqwVeu8vtQWz/dbQ/j/vDo9fEm/cF0dLGLdt6K5IqN01JintsNcYZG51ZUrsE4aG4ngDOpNpTFhZRa1u8/56TXF7EfSYAv2913vcsipohx6fTkktwKfHaS23EYB8qAlIA3Y5Ue5OfTGoWh3TKoFZYmRGEPOpJQlpSCoOb0KbUkgEEhSXFJ4IPIIORrlW4DVLq06CzMbmtxXVM/MtAht0pOCpOeduQcE9xg8Z00pdXl23WqdV4C0pmwHkvtFQykqB7EexGQfoTradVqbhgbWm4iMxC5UKsudRZTsy069HfgR3JER9lpREZ1KCpC2nVhDjQSoBShhYIB799BynRbl6sXlT6ehxU+sVFbcVsq2toSADgcAJQhKQpR4wAFHVguTq1U56Vs0qGxSWlJUlTqVl+QQoEEB1Y8owceUA47k6vPwy3VD6f9TLBmvU92YKt8xEIYALrbshZYbKQcZ2+GAeey1at+M7au01MVJiwAzJAFz3E311OcOqwqPcG/lz2mfaPeSOmdJVTVJizKhTaPMppSFkpakKnSTv9CfuMrTkDISk6cdMa50sjdJOobd0R6pV7oeZjym4qimMglD21AZeSVK3BT25ZUBlOcA4Ojh8bdFVWLSYrLdnTUToEhJfqykspLMc5SpKilZU4kqKMcYT349cGg449+DpKbb02zJRUWw656m97/aHWJVVp7h94RulfRy6etlwyadasFpEePhcqXJcKY0NCidu5eCVE4OEgFRwT2BOiZ0e+GydK+ItVi3vADlPoLblQnhBUGZjCcBkoVwShxa0fXAUDgg6P/wjXdQrQsixrRispVWbphVG4Jz4OCjw3vCbBHqSlBA9g2ffVz6idaKJRLW6i3LBaYYuq22X6Kta8eKle7LAz6oUpxLif7w9DqEu734SS5MpnWT4fKR1G67WdR0Ns0Oy6PbbkmamA2lgIabkqAbRgYSVFYyccJCj3xqKo/Qjohf7Vj3tYsd6NQGK2Is2JLddUiehvd5VIcUoglaWz3AUlRBGe1l6l9boFh1O1rhqzTjtCq8B6lS3m071o3ht5tW38SThwKxz5v0IabqsrqjS6f066FxjR6Fb8xqoy6pLdUwmO54ilN4C8uLO/KicE+UDAA13Qlcie6cEJNhD5Xb+uCYnrhDvmAxH6fw4S49IStlKfHa8Be9QV+MKJRj2UQBjBGhL8Rl5JcuvoQuXUW4kanTm5ElT7uxDRSIx8RXtwFcn66y91K60Xve7b9DrtaaegMPqS43EYSw3IUhRAWoAZUMjIB4HtnRt+EG2Gn6neNauig/O1OMxEehOVSKXHfN4x3N+IM+bYBuHtwdEiKxCINePjDpp0jBF3wZ/ErflHvzqimsUmazU4KIEdhbjW5KFKQpZUnJAPYjke+hdQlutRqw820l1hlpLrzBJGUbwgKSfQpK0/oTnReqfRutdIzAvW+KNTq/RXHCJtNjzVoWyt1Ktu9QSOylD7pIzgZ7HVL6ZR0uC9ZamkohNW5UC4FHKUbkBLYyfXxVNAfXGqExgliLEAnymkOjdYWMpTL6kLcdV+8X/AIafRCVJKz68DUQ0vevCzlafw9tSSXlbDkhKQPT0Go1MATpIdz5c+RPKvrjX7owdTci0u8qWVunHqCneD/lr4WDtU242ttecKQsYUk+oI1o/4UOgquqd2quqspU1adEDbCtw/wCsH08+Gk/wJAG8/UAdzhikAgtuMJSNTB3ctEl9Nr3k0tKUJQqJGklh5AW0Wn2krLS0K4UkKKk4PsOxAIIMSzaFddpPRaRU6nTK1PaS0qkuKDwkNIc8UMRlrIKx4nnDKiFnAAUvGNR3xV1tuv8AX64Z9F8N9qiNx6esJAKHnEJJdRj1AUsp/NOhb9vOS4iWQ+4tgALaCldh6fqO2vQ2WsqqWYa6cOfMSim62NxP3Xun1Uo1KXW4zkeq0BtzwnahBJIiuZx4chpQDkdefRwAH0J1U9XVy+KzCrCLnhTHEVwI8Cc+UhaJrBwn/nCD5XR2QvcDuBST5gSeN5UCKzCplyUlgR6RVlONOQwd32fMbALjAPqgpUlxs/wKx+E6nGd4hkGZEMHR3qaxZln02rODf9lsT6C8gnhBkPNyoyj9CRIT+aceuts9RLjNndPLrqrZw5TaXKUyfVK/DKUkfqRrzK6XIVUruh2244kU25SKZMQsApKFZKF89lIWErB7jB99b+qZX1P6LroqZDa69V7SjyXWNw8QOOsp2LKe4SpxCsH104gOgXndGCzKOdJ5wrHhNtpJyQAD+g02kDckY9NfJLchnxC82pBbdLKwoY2uAcpP1GuQkDbgnUTaxRkrS7bL1ImV2Un/AKOhvNx0hQ4dfUCoA/ypSNx/NI9dN6VWZCPBlRn3GJ1OlfNxnh95OVBaVj6pcTn+/qxwqv8AavTiVbG8MuiS5LZ3eUOHKOfr9wpPtxqJr1Ceg0e2qq0yWV1KG/ISVDyrAe2ce4Pb9NUvRAphl0tc+NvLKNKgKLcJry5+rjPWv4ba/UKzc1Jo1ZixnEVCmxUhLq3knLYw4oq8J0hH3B+IjPBGsSVikSKY6lS2lIbdyU552qH3kE+4P9QQex0xekoeQPHaSF4wCRn11erIr9KrEQ25XNu1zamO8pQSFY4SkrPCVp7JUeCPKr0Oj+EU6Ds2z1WwlrYSdAeB+h9bRtJlr2pubHcfeXv4WJVRkdR2prr+2Bb9HkoS4o4S0h1ZO0k8AbnHFfQA+2qL1svaNc/UW65tAqD66PV1MCQE+RuStpCRux6p3JyknB5z66d1uBcNl25VKFEbS3SapK3S5rBPiSUIGG2HP9mBlSij8RVySABocueOmMY2f2O/xNuB97GM579v00zaPh9ejenUQjM6+HhEVKD0zhYWmj/hQqLd4dSqnOuvZWJ1NpbaoDk8B0RdjiEZbSfKnCSBkDjv350XOi1p1npzcnUy4aylhluuTVyIraXQtzw0OvL3KA4TkLSQM59wNBn4db4o9Ep7lEZp+ytueNJkzA2AVtJUgIRv7n7x47DHudOKN1Qqsid1CcrtYPyUeSYsfxSENMo/bAJAHqRj6nGq9h2Cmy03c5kt2Cwvn3T1NkoUglNmOZJ9L590l6lbFsUCmdEBTKRFZq1RqsSo1GZs3vPENpcXuUcnblZO0YSMdtECsdQJTdy9QplMWF1NyLEjxVLVx4iIy1J5PH3nh31m1rratq26VGRTVOVeAwhht18JLaAEBBUk/eBKRjAx3741VZl/XDUqlMlRnxCVNLe9EZOT5BhPJ5JxwT64A1Rs9PYaJVgSxNjZRp1SNTYXxGbTq7NRsVN9NB/1I8bwq3ncNXb6XUiwZk52rXDVX0uPLceLiv3pdJ3H8IOE5+hI4GqvfDEbp1Z8az47gVWbi8GVUD+JqIg72G1exdc/bEdwhDPudP6DBPT2CLvuFlyp1+YlXyFPey4uQocbnAOQygnz4+8f2Y7rKRNWnqjX6tNqVYmPrrM11T7zklJSt1xRyVYIGPpjgcDSPi9RKC/p6YsxAvvIUaKT/YnNuGQ4yXbXGS2sch2AaDtOp7hPwy002pMlyOh9CcBaHM4H8JOOcZ4P0V6d9EqgdO6J1RqUOnWhV2aJNfARMjXNUI7LTC1cFLC93ivD28mcHk51QadJSpW9aEq3ZS60r7qjjzJ/Ijn/APmukyksPIQz4nKgRFkLH7xI/wBWv2WnPf1/IjHhhbrlIbXGU1B8SfRij9OupEm5qjJpc21ZrbL6qIzWW4NQUtLaUL2oUklaFFBV5CD5iMjHMXX/AItqs1SY1m9PbaiW1DRHQhlxLviusJUAQlKAkJSrzdzuOSScnQMvm8at1Pu5mpS40h+puQ4dPDSUFa1qZYQ2opAyTuUlSsfzaPlodKaD0osuVfnUeoxIF1zYhiUWiSHQVIcKNiX3gMkKAO7aAdoTk5UQkbRNhZj5Taemcp3w/Wab3uWj02Slx92ouP8AzKlEkgbF7nCfoRuyfX89CKsU2TbNx1WkS0+G/AkuNLT7c5x/jr006GWBZ/Rrp7GrDzyky1QfFl1OoNeA4lojeoFBJ8NIABIJ3cc88a8+qrUKL1Y6vV+rVB+qQ4VfqrjsSPToSXn3krXhtsblpSlRSE988ntp1WqGw01Gls/X7Q3a9lA0ll6BWG7eNM6iVqa3soFEtmd8w+vhPjLaUWkg+427v0HuNQDcqPJ6T3KhoEQ2qjS/lwsYPi7peMfXwCQfoE6Ld+XvFotnHpVQWYNi2yof9JvVKUmTUXxuytK48crUHFlIyFKBx5TsGs/3BXosqBBolIZfZodPWt5JkY8eY+sAKkOhPAO1ISlAyEJGMkkkkoendW3iaboCG4SOotS+yKi3LKHVhKFoPgu+E4kKTtJQspVtVgkZweCexwQYOlHVh2mXS3LS7Gp1cIDTUqbJcUzUmcJSYcp5ROwYQjwnAAltSQMBJ0ENLuMeh0S1WAw7ue+KSoVy3TT3U2iWredcuCmwG10S560hFTj0yoJDLqKg0FJcYI+6S82sKStJKHCMpOcjWWpTLsV11p5Cm3WlFK0LGCkjuCPQ6uNK6h1umwIlNkGHVqVDVujwqvGTKbj57hoq8zYPqEnb9NT1TTad9uGRAqxt+rLA3Q6+4p2M4rHIbmJBUBnsHhn3We+idFrLe9mHPZz2Rpw1Bkc+eftJHpTYVi3TWYEjqBfNOt6mUxtHiUoqWiXIAG44cKQhKV5JykqVg4wDzq3/ABVXHSqpe1HiUeC1BtmFQY7NL8NGxC0qIeTtBxhJQQBn1H10MKh05uVmiSpUqhPr2sfLtzYjiJbLoT5goKaKseTjdjb5e4Jxos1zqb0v60dI6JCup2Zb9923FaiCY1BXIZkBCQgbgjulaR2O0pVnBPqupTNOp1t45B7ubTWUo1m3zNUl1rBUk+b1SU6tvTHojefWSY8Lcorr8KPjxZjhDUdvJIGVkc9j5UhRODxqu2/T6Oq6Y6KxJkO26y4p2QY6Sh2QygZ2ICuUrcOEDPYqye2tO/ELX7q6Q0+g0Kk1uoUGpV6Cqo1GmUySW4cCMUBlqK0n+UJUCvhSinPGcCH6mIFsyZQa9Ee6PtGi1y6qLcMlo+C9SoylqkR0Adg7hSTjtscA+m3TOj2HbXUlCl2vXoLFQ7rpdQUIkhP9lKzsc5/gUT9NByLBHhArJyrzED66cKp8dQwpsEfU69zZvj+1UUFIgMn9Wzt2HUdxlg217BWAI4H31hMesK6elNcW/Moj7khyM6022AQMnaUqUODtBT6aGc+JLfmvvzCtUp5wuOqUnG5ZPJx6d9Wuh3/dlsxEw6XcU5FPTwIMpQkxv/KcBSP0xqdT1PotYKWLvttLajx8/R/8yys/+1afy1ZT2/YNpXBtF6ed/wCyg2AvxGg4xgqUKq4SSvmPeRQ6bU5PS5q7jc1N+01VIw/sdBWt8pLYUkkBOEnIUeTjGOc8amaFSKZ08orN03Ix40p4kU6m7tq5Kx3PulAP3l+n3U+Y+Vw03Y1BQq4262xVacyMs09lwokuvfhQW1AKQO+VkEAZIJOAR3V63Ubtq7tbqziVSXAENNIG1uO2n7rbafwpSOw/U5JJ0W07RQ+GpbZnD1G0I0Ucf/XDhrracSuzC6kMx04D69vCWVm95VWnuVOvW1Q6vNeV5lzXJCNrY4Qy2lpaQ22kYAAH66vtHvqyXYwhzqPOttteA4UyFVmkvD2djPjxWx/O2rcO40GkPFOnSH+OeR7a+c6RtSZIKh1Jhl6i9DqHOpz1wdOHt0yPDTPl0Rl75hl+Nu2l+C93dQhWApCvOgkA99Adma3JjrQraW1gb0KOAfYj2Pse40TOg7Uaf1LpdsvzX4BqbxTS6gy4fEpk4jc062D5fMpGxQI8wKc9tDzqMzMp9/XDGmwmINRjy3ETI0VO1pD6VEOFtP4UlQKgn03YHYaWzDVeeefqLsD1hlJm1ent135Bqcy3KW/VI1KR4r7rIypIBACfZSjnOEknaFHHGoqi1t616zGuFqDCnSoTiUpRU2lPIaXztVt3DJSpJxnIzjjRctn4vOodNtUW8yKS4lpGxqauJhxPpkpSQgq7ebHOOQdCqUl6ppfhhxcuozXhKmPE7lJAJUdx/iUpWT7AfXT0phxddebec0KCLiFqB1TuHqfcMVPUie7U7OUhaJkGKTGYjpUMCSQjlXhqKVHcTgAn00P7at1qLJqz9RbW5b7bLrkZ59G351AcUhG3+1juPY4+6daI+Dbo89eURNwVRkfYEdbsVXijyykqbcStP1GFpB/M6B9bptHp8Slzrnuq4KrKqEPx48GFHSD8uhxxhkKkuuEJG1nI2tngj31RTdEdTbEQL+O4+toxWAIJz53zn1EkM1+07Kuh3IrM352mTHVABcxMRbYZkrx95ZQ6G1K/EWsnnOhzqSrNaerLsbLTcaHCZEaHDZJLcZoEq2gnkkqJUpR5Uok6jdKIANgZO9sWUWlpaWsgRaWlpa6dHFNny6NLbl0yXIgy2zuQ9EdUytJ9wpJB1aGOo9VkOYr7TFwR8lW2cS28hRGCpD7W1YJwM5KgcDIOqfpaMVGAsDlDWo65Ay6v0aBclBNatSjPs1qiSFPT6f8AOLlOOxjsU3ISCBlKFpUlYSOApJPHOil8Wdwt9TmrP6j0lYk0moUz7NkON8iNIStTgbX/AAqw4oYPfYfpoAQZ0qlzWJsGU/Emx1b2pEdwocbV7hQ5GrY91Geqrbibgt2362t3HiSHoy4sh3HYrcjLb3n6qBOhdUqC5FjzyYzEj5nI+XlKWxJQphCye47eudcnZa/wAJH9TqzM1e2kPuqXZbXgrVkNNViSgJ/InOf1zruqq2Yv/wCjJyf7Nwuf72dKNAj+Q8/aZhX+w8/aVBEt3Pmwof01+33kONEK4B7E++rR9q2kgfs7NkKP/bV50j/0tp/z1zVdPyv/AFLRaTRV+kiM2t6SPyeeUspP1SEnWrQH8my7/wAes4Ku9vX8esjqzY1XtiBTZ9WZHy01sFKwrd8qs8/Lu/7NzaUr2HHCx9cR65RSnCE8+57alqLclWt6RIep01xsyhiS24EvNSRnOHW1gpc5J+8CdSi7qpEvzT7Ft5x093YTkmCT/dbd2f0SNc1Ff4G3b+PaccB+U27fx7SmKddUclav010TJfSMZz+Y1avtu2hymx4xPs5WJZH9AR/nr4LngMEmHZtssH0U8zIlEf8AmvEf4aHoT/YeftMwr/YeftGHTypphdTLTmuTo8RMSpxpC5D7oQhoIcCySTwAAk6svU9c3qd1bu+4aBSqhPgTp7im3YkRxxLnCQCNo9dpP66jY/UK4YCiqnSolMyCP+jadGj4/IpbyP66inbhrL5UXKzU1FXf/nbgz/RWnJSogdck933v9pv7YFrnw/MmoXSW6kw1KVb8hmasbWmqgtERS1eobQ4pKnV47JA/r21cunfSuO1LRHuepVOlQzw/Cp9DnvznR6oyGAhJPbcCrGePfQfcQl1aluJDi1d1L8xP6nnUi1XasxH+Waq9TbjYx4SJrqUf+EKxpgZF+UWtzwhCom4Ec902t1I66sWvZDdoUGnP2VbSY5jDx0obqjzRBCm4sQEqaKgSC89t27iQCdYvuKuu3HVVzXGURmUttx40VskojR207W2kk8kJSOT6kk+uokJAUpWPMo5UfU/mfXX3QXFrKItnuLARaWlpaGLn/9k=]==]
	local function b64dec(data)
		local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
		local map = {}
		for i = 1, 64 do map[string.sub(chars, i, i)] = i - 1 end
		local out, bits, nbits = {}, 0, 0
		for i = 1, #data do
			local v = map[string.sub(data, i, i)]
			if v then
				bits = bits * 64 + v
				nbits = nbits + 6
				if nbits >= 8 then
					nbits = nbits - 8
					local p = 2 ^ nbits
					local byte = math.floor(bits / p)
					bits = bits - byte * p
					out[#out + 1] = string.char(byte)
				end
			end
		end
		return table.concat(out)
	end
	pcall(function()
		local maker = getcustomasset or getsynasset
		local path = FOLDER .. "/Main_logo.jpg"
		if FS and maker then
			if makefolder and isfolder and not isfolder(FOLDER) then makefolder(FOLDER) end
			if not isfile(path) then writefile(path, b64dec(LOGO_B64)) end
			if isfile(path) then
				logoImg.Image = maker(path)
				logoImg.Visible, logoLetter.Visible = true, false
			end
		end
	end)
	Text(win, "Moon Hub", 90, 10, 88, 20, 17, C.text, FB)
	Text(win, L.Version, 178, 14, 40, 14, 10, C.dim, FM)
	local planTag = Text(win, "", 90, 32, 140, 14, 10, C.dim, FB)
	L.PlanTag = planTag
	-- categories go down the rail, the tabs of the open category are pills at the top
	local function strip(parent, x, y, w, h, dir)
		local f = New("ScrollingFrame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(), ClipsDescendants = true, ScrollingDirection = dir }, parent)
		if dir == Enum.ScrollingDirection.X then
			f.InputChanged:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseWheel then
					f.CanvasPosition = Vector2.new(math.max(0, f.CanvasPosition.X - i.Position.Z * 60), 0)
				end
			end)
		end
		return f
	end
	local groupHolder = strip(side, 6, 56, 64, WH - 56 - 62, Enum.ScrollingDirection.Y)
	local tabHolder = strip(win, 88, 58, WW - 98, 38, Enum.ScrollingDirection.X)
	local hl = New("Frame", { Size = UDim2.fromOffset(80, 34), BackgroundColor3 = C.white, BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false }, tabHolder)
	Corner(hl, 17)
	local hlGrad = Grad(hl, C.accent, C.accent2, 0)
	local hlStroke = Stroke(hl, C.accent, 1.5, 0)
	L.bind(function()
		hlGrad.Color = ColorSequence.new(C.accent, C.accent2) hlStroke.Color = C.accent
		if L.Current then L.PaintIcon(L.Current.icon, C.text) end
		if L.relayout then L.relayout() end
	end)

	-- user card + version
	local card = New("Frame", { Position = UDim2.fromOffset(12, WH - 58), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = C.white, BackgroundTransparency = 0.94, BorderSizePixel = 0, ClipsDescendants = true }, side)
	Corner(card, 12)
	local cardStroke = Stroke(card, C.white, 1, 0.92)
	-- Discord nameplate (collectible) as the background of the card, with a shade so the text stays readable
	local cPlate = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.05, Visible = false, ZIndex = 1 }, card)
	Corner(cPlate, 12)
	local cShade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 2 }, card)
	Corner(cShade, 12)
	New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.7, 0.55), NumberSequenceKeypoint.new(1, 0.9) }) }, cShade)
	local av = New("ImageLabel", { Position = UDim2.fromOffset(9, 10), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = C.off, BackgroundTransparency = 0.3, Image = "", BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, ZIndex = 3 }, card)
	Corner(av, 16)
	task.spawn(function()
		local okT, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
		if okT and not (L.Card and L.Card.fixed) then av.Image = img end
	end)
	-- avatar decoration (the frame Discord draws around the photo)
	local cDeco = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(25, 26), Size = UDim2.fromOffset(40, 40), BackgroundTransparency = 1, Image = "", Visible = false, ZIndex = 5 }, card)
	local dot = New("Frame", { Position = UDim2.fromOffset(32, 33), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = C.good, BorderSizePixel = 0, ZIndex = 6 }, card)
	Corner(dot, 5)
	Stroke(dot, C.side, 1.8, 0)
	-- Discord font (gg sans is not in Roblox: BuilderSans is the closest one)
	local DFN, DFM, DFS = Enum.Font.BuilderSansBold, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSans
	local cardName = Text(card, LP.DisplayName, 50, 8, 100, 17, 13, C.text, DFN)
	cardName.ZIndex = 4
	local cardSub = Text(card, "@" .. LP.Name, 50, 26, 104, 15, 11, C.dim, DFM)
	cardSub.ZIndex = 4
	cardName.Visible, cardSub.Visible = false, false   -- the rail only has room for the photo; click it for the full profile
	-- server tag (guild tag) chip, right after the name
	local cTag = New("Frame", { Position = UDim2.fromOffset(100, 9), Size = UDim2.fromOffset(40, 15), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, card)
	Corner(cTag, 5)
	local cTagStroke = Stroke(cTag, C.white, 1, 0.75)
	local cTagIcon = New("ImageLabel", { Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(11, 11), BackgroundTransparency = 1, Image = "", Visible = false, ZIndex = 5 }, cTag)
	local cTagTx = Text(cTag, "", 4, 0, 32, 15, 10, C.text, DFN, Enum.TextXAlignment.Center)
	cTagTx.ZIndex = 5
	L.Card = { name = cardName, sub = cardSub, avatar = av, deco = cDeco, plate = cPlate, shade = cShade, tag = cTag, tagText = cTagTx, tagIcon = cTagIcon, tagStroke = cTagStroke, stroke = cardStroke, dot = dot, font = DFN, fontM = DFM }
	function L.Card.layout()
		local hasTag = cTag.Visible
		local txt = cTagTx.Text
		local w = 0
		pcall(function() w = game:GetService("TextService"):GetTextSize(txt, 10, DFN, Vector2.new(200, 15)).X end)
		local iconW = cTagIcon.Visible and 13 or 0
		local tw = math.clamp(w + iconW + 9, 18, 54)
		cTag.Size = UDim2.fromOffset(tw, 15)
		cTag.Position = UDim2.fromOffset(152 - tw, 9)
		cTagIcon.Position = UDim2.fromOffset(4, 2)
		cTagTx.Position = UDim2.fromOffset(4 + iconW, 0)
		cTagTx.Size = UDim2.fromOffset(tw - 8 - iconW, 15)
		cardName.Size = UDim2.fromOffset((hasTag and (152 - tw - 50 - 4) or 100), 17)
		cardSub.Size = UDim2.fromOffset(104, 15)
	end
	L.Card.btn = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 9 }, card)
	do
		local cScale = New("UIScale", { Scale = 1 }, card)
		L.Card.btn.MouseEnter:Connect(function() tw(cScale, 0.18, { Scale = 1.03 }, Enum.EasingStyle.Back) tw(cardStroke, 0.18, { Transparency = 0.6 }) end)
		L.Card.btn.MouseLeave:Connect(function() tw(cScale, 0.18, { Scale = 1 }) tw(cardStroke, 0.18, { Transparency = 0.92 }) end)
		L.Card.btn.MouseButton1Down:Connect(function() tw(cScale, 0.08, { Scale = 0.97 }) end)
		L.Card.btn.MouseButton1Up:Connect(function() tw(cScale, 0.12, { Scale = 1.03 }) end)
	end
	L.Win = win

	-- top bar
	local bar = New("Frame", { Size = UDim2.fromOffset(WW, 58), BackgroundTransparency = 1, Active = true }, win)
	local function barBtn(txt, xOff, hover)
		local b = New("TextButton", { Position = UDim2.new(1, xOff, 0, 16), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1, Text = txt, Font = FM, TextSize = 20, TextColor3 = C.dim, AutoButtonColor = false }, bar)
		b.MouseEnter:Connect(function() tw(b, 0.15, { TextColor3 = hover or C.text }) end)
		b.MouseLeave:Connect(function() tw(b, 0.15, { TextColor3 = C.dim }) end)
		return b
	end
	local btnClose = barBtn("\u{00D7}", -40, C.bad)
	local btnMin = barBtn("\u{2013}", -72)

	local search = New("Frame", { Position = UDim2.fromOffset(244, 13), Size = UDim2.fromOffset(WW - 244 - 88, 32), BackgroundColor3 = C.white, BackgroundTransparency = 0.94, BorderSizePixel = 0 }, bar)
	Corner(search, 16)
	local searchStroke = Stroke(search, C.white, 1, 0.9)
	local mg = New("Frame", { Position = UDim2.fromOffset(14, 10), Size = UDim2.fromOffset(10, 10), BackgroundTransparency = 1 }, search)
	Corner(mg, 5)
	Stroke(mg, C.dim, 1.5, 0)
	New("Frame", { Position = UDim2.fromOffset(22, 21), Size = UDim2.fromOffset(6, 1.6), Rotation = 45, BackgroundColor3 = C.dim, BorderSizePixel = 0 }, search)
	local box = New("TextBox", {
		Position = UDim2.fromOffset(36, 0), Size = UDim2.new(1, -44, 1, 0), BackgroundTransparency = 1, Text = "", PlaceholderText = "Search everything...",
		PlaceholderColor3 = C.dim, TextColor3 = C.text, Font = FM, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
	}, search)
	box.Focused:Connect(function() tw(searchStroke, 0.2, { Transparency = 0.5, Color = C.accent }) end)
	box.FocusLost:Connect(function() tw(searchStroke, 0.2, { Transparency = 0.9, Color = C.white }) end)

	-- dragging
	do
		local drag, ds, sp
		bar.InputBegan:Connect(function(i)
			if Style.lockDrag then return end
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				drag, ds, sp = true, i.Position, win.Position
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then drag = false end end)
			end
		end)
		UIS.InputChanged:Connect(function(i)
			if drag and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - ds
				win.Position = UDim2.new(sp.X.Scale, sp.X.Offset + d.X, sp.Y.Scale, sp.Y.Offset + d.Y)
			end
		end)
	end

	-- pages
	local pages = New("Frame", { Position = UDim2.fromOffset(86, 100), Size = UDim2.fromOffset(WW - 96, WH - 100 - 10), BackgroundTransparency = 1, ClipsDescendants = true }, win)

	-- floating help shown by the "?" of an option
	local tip = New("TextLabel", { Visible = false, BackgroundColor3 = C.bg, BackgroundTransparency = 0.02, BorderSizePixel = 0, Font = FM, TextSize = 12, TextColor3 = C.text, TextWrapped = true, Text = "", ZIndex = 60, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top }, win)
	Corner(tip, 8)
	local tipStroke = Stroke(tip, C.accent, 1, 0.45)
	New("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 7) }, tip)
	local tipOwner
	local function hideTip(owner)
		if owner == nil or owner == tipOwner then tip.Visible, tipOwner = false, nil end
	end
	local function showTip(btn, text)
		local sc = math.max(0.1, wscale.Scale)
		local h = 30
		pcall(function() h = game:GetService("TextService"):GetTextSize(text, 12 + Style.textAdd, Enum.Font.GothamMedium, Vector2.new(244, 1000)).Y + 16 end)
		local rel = (btn.AbsolutePosition - win.AbsolutePosition) / sc
		local x = math.clamp(rel.X - 20, 6, WW - 266)
		local y = rel.Y + 20
		if y + h > WH - 6 then y = rel.Y - h - 4 end
		tip.Position, tip.Size, tip.Text = UDim2.fromOffset(x, y), UDim2.fromOffset(260, h), text
		tip.BackgroundColor3, tip.TextColor3, tipStroke.Color = C.bg, C.text, C.accent
		tip.Visible, tipOwner = true, btn
	end

	-- ---------------------------------------------------------------- tabs
	-- q = the search that is active ("" = none): only the rows that matched it (r.hit, set by runSearch) stay on the page
	local function filterRows(tab, q)
		q = q or ""
		local searching = q ~= ""
		local anyHit = (tab.hits or 0) > 0
		for _, r in ipairs(tab.rows) do
			if not searching then
				r.frame.Visible = not (r.sec ~= nil and r.sec.collapsed == true)
			else
				r.frame.Visible = (r.hit == true) or (not anyHit and tab.nameHit == true)
			end
		end
		for _, s in ipairs(tab.sections) do
			local any = false
			for _, r in ipairs(s.items) do if r.frame.Parent and r.frame.Visible then any = true break end end
			s.card.Visible = any
			if s.head then s.head.Visible = not searching end
			s.holder.Visible = (not searching) or any
		end
	end

	local function select(tab, instant)
		if L.Current == tab and not instant then return end
		local prev = L.Current
		L.Current = tab
		hideTip()
		if (L.SearchQ or "") == "" then box.Text = "" end   -- a search in progress stays typed while you move between the tabs it found
		if prev then
			prev.page.Visible = false
			prev.label.TextColor3 = C.accent:Lerp(Color3.new(1, 1, 1), 0.5) L.PaintIcon(prev.icon, C.text)
			filterRows(prev, "")
		end
		tab.label.TextColor3 = C.text L.PaintIcon(tab.icon, C.text)
		if tab.group then tab.group.last = tab end
		L.relayout()
		tab.page.Position = UDim2.fromOffset(0, instant and 0 or 10)
		tab.page.Visible = true
		if not instant then tw(tab.page, 0.2, { Position = UDim2.fromOffset(0, 0) }) end
		filterRows(tab, L.SearchQ or "")
		-- keep the picked tab inside the visible part of the row
		task.defer(function()
			local view = tabHolder.AbsoluteWindowSize.X / math.max(0.1, wscale.Scale)
			local x0, w = tab.x or 0, tab.w or 0
			local cp = tabHolder.CanvasPosition.X
			if x0 < cp then cp = x0 elseif view > 0 and x0 + w > cp + view then cp = x0 + w - view end
			tabHolder.CanvasPosition = Vector2.new(math.max(0, cp), 0)
		end)
	end

	function L.SelectTab(name)
		for _, tb in ipairs(L.Tabs) do
			if string.lower(tb.name) == string.lower(tostring(name)) then select(tb) return true end
		end
		return false
	end

	local lastGroup = nil
	L.Groups = {}
	local TS = game:GetService("TextService")
	local function textW(t, size)
		local w = #t * size * 0.62
		pcall(function() w = TS:GetTextSize(t, size + Style.textAdd, Enum.Font.GothamBold, Vector2.new(1000, 40)).X end)
		return math.ceil(w)
	end
	-- lays the two navigation rows out again
	function L.relayout()
		local sq = (L.SearchQ or "") ~= ""
		local cur = L.Current
		local open = (cur and cur.group) or L.Groups[1]
		local gy, x = 0, 0
		for _, g in ipairs(L.Groups) do
			-- while searching only the categories that hold a match stay
			local gv = true
			if sq then
				gv = false
				for _, tb in ipairs(g.tabs) do if tb.show then gv = true break end end
			end
			g.btn.Visible = gv
			if gv then
				g.btn.Position = UDim2.fromOffset(0, gy)
				gy = gy + 47
			end
			local on = g == open
			g.label.TextColor3 = on and C.text or C.dim
			L.PaintIcon(g.icon, on and C.accent or C.dim)
			g.btn.BackgroundColor3 = C.accent
			g.btn.BackgroundTransparency = on and 0.84 or 1
			for _, tb in ipairs(g.tabs) do
				local vis
				if sq then vis = tb.show == true else vis = g == open end
				tb.btn.Visible = vis
				if vis then
					local w = textW(tb.label.Text, 12) + 56
					tb.x, tb.w = x, w
					tb.btn.Position, tb.btn.Size = UDim2.fromOffset(x + 1, 1), UDim2.fromOffset(w, 34)
					tb.btn.BackgroundTransparency = (tb == cur) and 1 or 0.93
					if tb ~= cur then tb.label.TextColor3 = C.accent:Lerp(Color3.new(1, 1, 1), 0.5) end
					tb.label.Size = UDim2.fromOffset(w - 46, 34)
					x = x + w + 6
				end
			end
		end
		groupHolder.CanvasSize = UDim2.fromOffset(0, gy)
		tabHolder.CanvasSize = UDim2.fromOffset(x + 2, 0)
		if cur and cur.btn.Visible then
			hl.Visible = true
			hl.Position, hl.Size = UDim2.fromOffset((cur.x or 0) + 1, 1), UDim2.fromOffset(cur.w or 80, 34)
		else
			hl.Visible = false
		end
	end

	-- ---------------------------------------------------------------- search the whole script (forgives typing mistakes)
	local function norm(t) return (string.gsub(string.lower(tostring(t or "")), "[^%w%s]", " ")) end
	local function lev(a, b, mx)
		local la, lb = #a, #b
		if math.abs(la - lb) > mx then return mx + 1 end
		local prev, cur = {}, {}
		for j = 0, lb do prev[j] = j end
		for i = 1, la do
			cur[0] = i
			local rowMin = i
			local ca = string.byte(a, i)
			for j = 1, lb do
				local v = math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + ((ca == string.byte(b, j)) and 0 or 1))
				cur[j] = v
				if v < rowMin then rowMin = v end
			end
			if rowMin > mx then return mx + 1 end
			prev, cur = cur, prev
		end
		return prev[lb]
	end
	-- one typed word against a row: it is inside the text, or it is close (by a letter or two) to a word or to the start of one
	local function tokHit(tok, text, ws)
		if string.find(text, tok, 1, true) then return true end
		local n = #tok
		local tol = n <= 3 and 0 or (n <= 6 and 1 or 2)
		if tol == 0 then return false end
		for _, w in ipairs(ws) do
			if lev(tok, w, tol) <= tol then return true end
			if #w > n and (lev(tok, string.sub(w, 1, n), tol) <= tol or lev(tok, string.sub(w, 1, n + 1), tol) <= tol) then return true end
		end
		return false
	end
	local function rowMatches(toks, compact, rec)
		if not rec.nrm then
			rec.nrm = norm(rec.key)
			rec.ws = {}
			for w in string.gmatch(rec.nrm, "%S+") do rec.ws[#rec.ws + 1] = w end
			rec.cmp = (string.gsub(rec.nrm, "%s", ""))
		end
		if compact ~= "" and string.find(rec.cmp, compact, 1, true) then return true end
		for _, t in ipairs(toks) do
			if not tokHit(t, rec.nrm, rec.ws) then return false end
		end
		return true
	end
	local function runSearch(q)
		local qn = norm(q)
		local toks = {}
		for w in string.gmatch(qn, "%S+") do toks[#toks + 1] = w end
		local compact = (string.gsub(qn, "%s", ""))
		local active = #toks > 0
		L.SearchQ = active and q or ""
		for _, tb in ipairs(L.Tabs) do
			tb.hits, tb.nameHit = 0, false
			if active then
				for _, r in ipairs(tb.rows) do
					r.hit = rowMatches(toks, compact, r)
					if r.hit then tb.hits = tb.hits + 1 end
				end
				tb.nrec = tb.nrec or { key = tb.name }
				tb.nameHit = rowMatches(toks, compact, tb.nrec)
			end
			tb.show = active and (tb.hits > 0 or tb.nameHit) or false
			pcall(function() tb.label.Text = (active and tb.hits > 0) and (tb.name .. " (" .. tb.hits .. ")") or tb.name end)
		end
	end
	-- scrolling list with a search box, shared by Dropdown and Multi: at most 6 options show at once, the rest scrolls; from 6 options up there is a search box (it forgives typos too)
	local PICK_VIS, PICK_MIN = 6, 6
	local function pickerParts(r, y0)
		y0 = y0 or 56
		local sbox = New("TextBox", { Position = UDim2.fromOffset(12, y0), Size = UDim2.new(1, -24, 0, 28), BackgroundColor3 = C.white, BackgroundTransparency = 0.94, Text = "", PlaceholderText = "Search...",
			PlaceholderColor3 = C.dim, TextColor3 = C.text, Font = FM, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, BorderSizePixel = 0, Visible = false }, r)
		Corner(sbox, 8)
		New("UIPadding", { PaddingLeft = UDim.new(0, 10) }, sbox)
		local plist = New("ScrollingFrame", { Position = UDim2.fromOffset(12, y0), Size = UDim2.new(1, -24, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3,
			ScrollBarImageColor3 = C.accent, CanvasSize = UDim2.new(), ScrollingDirection = Enum.ScrollingDirection.Y }, r)
		local P = { box = sbox, list = plist }
		-- sets the size of the list for n options and returns the height the row needs when it is open (below its 54 px head)
		function P.geom(n)
			local sh = n >= PICK_MIN and 34 or 0
			sbox.Visible = sh > 0
			plist.Position = UDim2.fromOffset(12, y0 + sh)
			plist.Size = UDim2.new(1, -24, 0, math.min(n, PICK_VIS) * 30)
			return sh + math.min(n, PICK_VIS) * 30 + 8
		end
		function P.filter(order, btns)
			local qn = norm(sbox.Text)
			local toks = {}
			for w in string.gmatch(qn, "%S+") do toks[#toks + 1] = w end
			local compact = (string.gsub(qn, "%s", ""))
			local k = 0
			for _, v in ipairs(order) do
				local bt = btns[v]
				if bt then
					local show = #toks == 0 or rowMatches(toks, compact, { key = string.lower(tostring(v)) })
					bt.Visible = show
					if show then
						bt.Position = UDim2.fromOffset(0, k * 30)
						k = k + 1
					end
				end
			end
			plist.CanvasSize = UDim2.fromOffset(0, k * 30)
			plist.CanvasPosition = Vector2.new(0, 0)
		end
		return P
	end
	box:GetPropertyChangedSignal("Text"):Connect(function()
		runSearch(box.Text)
		L.relayout()
		local sq = L.SearchQ or ""
		if sq ~= "" and L.Current and not L.Current.show then
			for _, tb in ipairs(L.Tabs) do
				if tb.show then select(tb) break end
			end
		end
		if L.Current then filterRows(L.Current, sq) end
	end)

	-- ---------------------------------------------------------------- real Fluent UI (Old UI option)
	local FLUENT_URL = "https://github.com/dawid-scripts/Fluent/releases/latest/download/main.lua"
	local flTried = false
	local function fluentInit()
		if FL then return FL end
		if flTried then return nil end
		flTried = true
		if L.Flags.UIStyle ~= "Old UI" then return nil end
		local okL, lib = pcall(function() return loadstring(game:HttpGet(FLUENT_URL))() end)
		if not okL or type(lib) ~= "table" or not lib.CreateWindow then return nil end
		local okW, win = pcall(function()
			local mk = Enum.KeyCode.LeftControl
			pcall(function() mk = Enum.KeyCode[L.MenuKey or "LeftControl"] or mk end)
			return lib:CreateWindow({
				Title = "Moon Hub", SubTitle = tostring(L.Version or ""), TabWidth = 150,
				Size = UDim2.fromOffset(600, 470), Acrylic = false, Theme = "Dark", MinimizeKey = mk,
			})
		end)
		if not okW or not win then return nil end
		FL = { lib = lib, win = win, tabs = {}, n = 0 }
		local flRef = FL
		function L.FlDestroy()
			flRef.dead = true
			pcall(function() flRef.lib:Destroy() end)
		end
		task.spawn(function()
			while FL == flRef and not flRef.dead do
				for _, t in ipairs(flRef.tabs) do
					if not t.flushed then
						local okV, vis = pcall(function() return t.ft.Container.Visible end)
						if okV and vis then
							t.flushed = true
							task.spawn(t.flush)
						end
					end
				end
				task.wait(0.1)
			end
		end)
		return FL
	end

	local FL_SYM = { ["sym:apple"] = IC.heart, ["sym:wave"] = IC.wifi, ["sym:volcano"] = IC.flame, ["sym:moon"] = IC.cloud, ["sym:swords"] = IC.repeatI }
	local function fluentTab(fl, name, icon)
		local ic = icon
		if type(ic) == "string" and string.sub(ic, 1, 4) == "sym:" then ic = FL_SYM[ic] end
		if type(ic) ~= "string" then ic = "" end
		local okA, ft = pcall(function() return fl.win:AddTab({ Title = name, Icon = ic }) end)
		if not okA or not ft then ft = fl.win:AddTab({ Title = name, Icon = "" }) end
		local tab = { name = name, rows = {} }
		-- elements are queued and created when the tab is first shown (every element makes Fluent restyle everything that exists)
		local lazy = ft.Container ~= nil
		local queue, started, done = {}, false, false
		local function enqueue(fn)
			if not lazy then
				pcall(fn)
				fl.n = fl.n + 1
				if fl.n % 8 == 0 then task.wait() end
				return
			end
			if done then pcall(fn) return end
			queue[#queue + 1] = fn
		end
		local function flush()
			if started then return end
			started = true
			local i = 1
			while i <= #queue do
				pcall(queue[i])
				i = i + 1
				if i % 4 == 0 then task.wait() end
			end
			done = true
		end
		fl.tabs[#fl.tabs + 1] = { ft = ft, flush = flush }
		local function snap(v, mn, mx, step)
			v = math.clamp(tonumber(v) or mn, mn, mx)
			step = step or 1
			return mn + math.floor((v - mn) / step + 0.5) * step
		end
		local function reg(id, kind, def, title, desc, extra, obj)
			local c = { kind = kind, def = def, tabName = name, title = title, desc = desc, set = function(v) obj.Set(v) end, get = obj.Get, ai = true }
			for k, v in pairs(extra or {}) do c[k] = v end
			L.Controls[id] = c
		end
		function tab:Section(text) enqueue(function() ft:AddSection(tostring(text)) end) end
		function tab:Toggle(id, title, desc, default, cb)
			local state = L.Flags[id]
			if state == nil then state = default and true or false end
			L.Flags[id] = state
			local el
			local muted = false
			enqueue(function()
				el = ft:AddToggle(id, { Title = title, Description = desc or "", Default = state })
				el:OnChanged(function(v)
					state = v and true or false
					L.Flags[id] = state
					L.Save()
					if cb and not muted then task.spawn(cb, state) end
				end)
			end)
			local obj = {}
			function obj.Get() return state end
			function obj.Set(v, silent)
				v = v and true or false
				muted = true
				pcall(function() el:SetValue(v) end)
				muted = false
				state = v
				L.Flags[id] = v
				L.Save()
				if cb and not silent then task.spawn(cb, v) end
			end
			reg(id, "toggle", default, title, desc, nil, obj)
			return obj
		end
		function tab:Slider(id, title, desc, mn, mx, default, step, cb)
			local v = L.Flags[id]
			if type(v) ~= "number" then v = default end
			v = snap(v, mn, mx, step)
			L.Flags[id] = v
			local rounding = 0
			if step and step < 1 then rounding = #tostring(step):gsub("^%d*%.", "") end
			local el
			local muted = false
			enqueue(function()
				el = ft:AddSlider(id, { Title = title, Description = desc or "", Default = v, Min = mn, Max = mx, Rounding = rounding })
				el:OnChanged(function(x)
					v = snap(x, mn, mx, step)
					L.Flags[id] = v
					L.Save()
					if cb and not muted then task.spawn(cb, v) end
				end)
			end)
			local obj = {}
			function obj.Get() return v end
			function obj.Set(nv, silent)
				nv = snap(nv, mn, mx, step)
				muted = true
				pcall(function() el:SetValue(nv) end)
				muted = false
				v = nv
				L.Flags[id] = nv
				L.Save()
				if cb and not silent then task.spawn(cb, nv) end
			end
			reg(id, "slider", default, title, desc, { min = mn, max = mx }, obj)
			return obj
		end
		function tab:Dropdown(id, title, desc, values, default, cb)
			local cur = L.Flags[id]
			if table.find(values, cur) == nil then cur = default or values[1] end
			L.Flags[id] = cur
			local el
			local muted = false
			enqueue(function()
				el = ft:AddDropdown(id, { Title = title, Description = desc or "", Values = values, Multi = false, Default = table.find(values, cur) or 1 })
				el:OnChanged(function(x)
					if type(x) ~= "string" then return end
					cur = x
					L.Flags[id] = cur
					L.Save()
					if cb and not muted then task.spawn(cb, cur) end
				end)
			end)
			local obj = {}
			function obj.Get() return cur end
			function obj.SetValues(nv)
				if type(nv) ~= "table" then return end
				values = nv
				pcall(function() if el then el:SetValues(nv) end end)
			end
			function obj.Set(nv, silent)
				if table.find(values, nv) == nil then return end
				muted = true
				pcall(function() el:SetValue(nv) end)
				muted = false
				cur = nv
				L.Flags[id] = nv
				L.Save()
				if cb and not silent then task.spawn(cb, nv) end
			end
			reg(id, "dropdown", default, title, desc, { values = values }, obj)
			return obj
		end
		function tab:Multi(id, title, desc, values, defaults, cb)
			local sel = L.Flags[id]
			if type(sel) ~= "table" then
				sel = {}
				for _, d in ipairs(defaults or {}) do sel[d] = true end
			end
			L.Flags[id] = sel
			local el
			local muted = false
			enqueue(function()
				local list = {}
				for _, x in ipairs(values) do if sel[x] then list[#list + 1] = x end end
				el = ft:AddDropdown(id, { Title = title, Description = desc or "", Values = values, Multi = true, Default = list })
				el:OnChanged(function(m)
					local n = {}
					if type(m) == "table" then for k, on in pairs(m) do if on == true then n[k] = true end end end
					sel = n
					L.Flags[id] = sel
					L.Save()
					if cb and not muted then task.spawn(cb, sel) end
				end)
			end)
			local obj = {}
			function obj.Get() return sel end
			function obj.Set(t)
				t = type(t) == "table" and t or {}
				local m = {}
				for _, x in ipairs(values) do m[x] = t[x] == true end
				muted = true
				pcall(function() el:SetValue(m) end)
				muted = false
				sel = {}
				for k, on in pairs(m) do if on then sel[k] = true end end
				L.Flags[id] = sel
				L.Save()
			end
			return obj
		end
		function tab:Input(id, title, desc, placeholder, default, cb)
			local cur = L.Flags[id]
			if type(cur) ~= "string" then cur = default or "" end
			L.Flags[id] = cur
			local el
			enqueue(function()
				el = ft:AddInput(id, { Title = title, Description = desc or "", Default = cur, Placeholder = placeholder or "", Numeric = false, Finished = true,
					Callback = function(t)
						cur = tostring(t or "")
						L.Flags[id] = cur
						L.Save()
						if cb then task.spawn(cb, cur) end
					end })
			end)
			local obj = {}
			function obj.Get() return cur end
			function obj.Set(t)
				cur = tostring(t or "")
				pcall(function() el:SetValue(cur) end)
				L.Flags[id] = cur
				L.Save()
			end
			return obj
		end
		function tab:Button(title, desc, cb)
			enqueue(function() ft:AddButton({ Title = title, Description = desc or "", Callback = function() if cb then task.spawn(cb) end end }) end)
		end
		function tab:Info(title, desc)
			local el
			local curText = desc or ""
			enqueue(function() el = ft:AddParagraph({ Title = title, Content = curText }) end)
			local obj = {}
			function obj.Set(text)
				text = tostring(text or "")
				curText = text
				pcall(function()
					if el.SetDesc then el:SetDesc(text) elseif el.SetValue then el:SetValue(text) end
				end)
			end
			return obj
		end
		function tab:Raw()
			pcall(function() ft:AddParagraph({ Title = name, Content = "This page is only available in the New UI. Switch the Interface Style in Script Settings and run the script again." }) end)
			return Instance.new("Frame")
		end
		return tab
	end

	L.FavState = {}
	function L.FavSet(key, on, silent)
		local st = L.FavState[key]
		if not st or not st.method then return end
		on = on == true
		st.on = on
		L.Flags[key] = on
		st.star.TextColor3 = on and Color3.fromRGB(255, 196, 35) or Color3.fromRGB(120, 120, 138)
		local fav = L.FavTab
		if on and not st.mirror and fav then
			local saved = st.id and L.Controls[st.id]
			L.FavBuild = { key = key }
			local ok = pcall(fav[st.method], fav, table.unpack(st.args, 1, st.args.n))
			local b = L.FavBuild
			L.FavBuild = nil
			if st.id and saved then L.Controls[st.id] = saved end -- programmatic set() keeps hitting the original
			if ok and b.row then
				st.mirror = { frame = b.row, rec = b.rec, obj = b.obj }
				if st.id then st.last = L.Flags[st.id] end
			end
		elseif not on and st.mirror then
			pcall(function() st.mirror.frame:Destroy() end)
			local g = st.mirror.rec and st.mirror.rec.sec
			if g then
				for i, rr in ipairs(g.items) do
					if rr == st.mirror.rec then table.remove(g.items, i) g.col.n = g.col.n - 1 break end
				end
				g.card.Visible = (not g.collapsed) and #g.items > 0
			end
			for i, rr in ipairs(fav.rows) do
				if rr == st.mirror.rec then table.remove(fav.rows, i) break end
			end
			st.mirror = nil
		end
		if not silent then pcall(L.Save) end
	end
	-- keeps the original and its copy showing the same value (whichever one the user touched)
	task.spawn(function()
		while gui and gui.Parent do
			task.wait(0.3)
			for _, st in pairs(L.FavState) do
				if st.mirror and st.id and st.obj and st.mirror.obj then
					local v = L.Flags[st.id]
					if v ~= st.last then
						st.last = v
						pcall(st.obj.Set, v, true)
						pcall(st.mirror.obj.Set, v, true)
					end
				end
			end
		end
	end)

	function L.AddTab(name, icon, group)
		local fl = fluentInit()
		if fl then
			local okT, ftab = pcall(fluentTab, fl, name, icon)
			if okT and ftab then return ftab end
		end
		local tab = { name = name, rows = {}, sections = {}, order = 0 }
		if group and group ~= lastGroup then
			lastGroup = group
			local g = { name = group, tabs = {} }
			local CAT = { Main = { "Main", IC.chome }, Farm = { "Farm", IC.tfarm }, World = { "World", IC.cworld }, Sea = { "Sea", IC.csea }, Fruit = { "Fruit", IC.fruitLogo },
				Shop = { "Shop", IC.shopLogo }, ["Visual & Tools"] = { "Tools", IC.ctools }, ["Moon Hub"] = { "Hub", IC.cmoon } }
			local cat = CAT[group] or { group, IC.chome }
			g.btn = New("TextButton", { Size = UDim2.fromOffset(64, 44), BackgroundColor3 = C.accent, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, groupHolder)
			Corner(g.btn, 12)
			g.icon = New("ImageLabel", { Position = UDim2.fromOffset(22, 6), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, Image = "", ImageColor3 = C.dim }, g.btn)
			applyIcon(g.icon, cat[2])
			g.label = Text(g.btn, cat[1], 0, 28, 64, 12, 10, C.dim, FM, Enum.TextXAlignment.Center)
			g.btn.MouseEnter:Connect(function() tw(g.label, 0.15, { TextColor3 = C.text }) end)
			g.btn.MouseLeave:Connect(function()
				if not (L.Current and L.Current.group == g) then tw(g.label, 0.15, { TextColor3 = C.dim }) end
			end)
			g.btn.MouseButton1Click:Connect(function()
				local target = g.last or g.tabs[1]
				if target then select(target) end
			end)
			L.Groups[#L.Groups + 1] = g
			L.curGroup = g
		end
		local b = New("TextButton", { Size = UDim2.fromOffset(80, 34), BackgroundColor3 = C.white, BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 2 }, tabHolder)
		local isz = (IC.big and IC.big[icon]) and 28 or 20   -- the hub's own pictures are drawn larger than the line icons
		if isz == 28 and (icon == IC.wave1 or icon == IC.wave2 or icon == IC.wave3) then isz = 32 end   -- wide pictures
		tab.icon = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(23, 17), Size = UDim2.fromOffset(isz, isz), BackgroundTransparency = 1, Image = "", ImageColor3 = C.text, ZIndex = 2 }, b)
		tab.btn = b
		Corner(b, 17)
		if L.curGroup then tab.group = L.curGroup table.insert(L.curGroup.tabs, tab) end
		applyIcon(tab.icon, icon)
		tab.label = Text(b, name, 42, 0, 80, 34, 12, C.accent:Lerp(Color3.new(1, 1, 1), 0.5), FM)
		tab.label.ZIndex = 2
		b.MouseEnter:Connect(function()
			if L.Current ~= tab then tw(tab.label, 0.15, { TextColor3 = C.text }) tw(b, 0.15, { BackgroundTransparency = 0.9 }) end
		end)
		b.MouseLeave:Connect(function()
			if L.Current ~= tab then tw(b, 0.15, { BackgroundTransparency = 0.93 }) tw(tab.label, 0.15, { TextColor3 = C.accent:Lerp(Color3.new(1, 1, 1), 0.5) }) end
		end)
		b.MouseButton1Click:Connect(function() select(tab) end)

		tab.page = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ClipsDescendants = true }, pages)   -- plain Frame: a CanvasGroup per tab is far heavier to render
		tab.scroll = New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = C.off,
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		}, tab.page)
		tab.scroll:GetPropertyChangedSignal("CanvasPosition"):Connect(function() hideTip() end)
		-- two columns of cards (one full-width column while the tab has a single section)
		local body = New("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, tab.scroll)
		local cols = {}
		for i = 1, 2 do
			cols[i] = { n = 0, f = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 }, body) }
			New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }, cols[i].f)
			New("UIPadding", { PaddingLeft = UDim.new(0, 1), PaddingRight = UDim.new(0, 1), PaddingBottom = UDim.new(0, 10) }, cols[i].f)
		end
		cols[2].f.Visible = false
		L.Tabs[#L.Tabs + 1] = tab

		local function nextOrder() tab.order = tab.order + 1 return tab.order end
		local function newGroup(header)
			local col = cols[1]
			if cols[1].n > 0 and cols[2].n <= cols[1].n then
				col = cols[2]
				if not col.f.Visible then
					col.f.Visible = true
					cols[1].f.Size = UDim2.new(0.5, -4, 0, 0)
					col.f.Size = UDim2.new(0.5, -4, 0, 0)
					col.f.Position = UDim2.new(0.5, 4, 0, 0)
				end
			end
			local g = { items = {}, col = col, collapsed = false }
			g.holder = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = C.white, BackgroundTransparency = Style.rowT, BorderSizePixel = 0, Visible = header, LayoutOrder = nextOrder() }, col.f)
			L.rowCorners[#L.rowCorners + 1] = Corner(g.holder, Style.radius)
			g.st = Stroke(g.holder, C.accent, 1, 0.78)
			g.st.Enabled = Style.outline ~= false
			local stroke = g.st
			L.bind(function() stroke.Color = C.accent end)
			New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, g.holder)
			New("UIPadding", { PaddingLeft = UDim.new(0, 3), PaddingRight = UDim.new(0, 3), PaddingBottom = UDim.new(0, 3), PaddingTop = UDim.new(0, 3) }, g.holder)
			if header then
				col.n = col.n + 1
				g.head = New("Frame", { Size = UDim2.new(1, 0, 0, 30), BackgroundTransparency = 1, LayoutOrder = 1 }, g.holder)
			end
			g.card = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, Visible = false, LayoutOrder = 2 }, g.holder)
			New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, g.card)
			L.cards[#L.cards + 1] = g
			tab.sections[#tab.sections + 1] = g
			return g
		end

		local function row(title, desc, icon2, h, ctrlW, noStar, tall)
			local g = tab.curSec
			if not g then g = newGroup(false) tab.curSec = g end
			h = h or 44
			ctrlW = ctrlW or 50
			desc = desc or ""
			local r = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.white, BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, LayoutOrder = nextOrder() }, g.card)
			L.rowCorners[#L.rowCorners + 1] = Corner(r, Style.radius)
			local ib = New("Frame", { Position = UDim2.fromOffset(8, tall and 6 or math.floor((h - 24) / 2)), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.accent, BackgroundTransparency = 0.86, BorderSizePixel = 0, Visible = Style.rowIcons }, r)
			Corner(ib, 7)
			local ibImg = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Image = "", ImageColor3 = C.accent }, ib)
			applyIcon(ibImg, icon2 or autoIcon(title .. " " .. desc) or tab.iconId)
			L.bind(function() ib.BackgroundColor3 = C.accent paintIcon(ibImg, C.accent) end)   -- paintIcon keeps the Frag / Money pictures in their own colours
			local tl = New("TextLabel", { BackgroundTransparency = 1, Font = FB, TextSize = 12, TextColor3 = C.text, Text = title, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, TextWrapped = true }, r)
			local dl = New("TextLabel", { BackgroundTransparency = 1, Font = FR, TextSize = 10, TextColor3 = C.dim, Text = desc, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, r)
			local rec = { frame = r, key = string.lower(title .. " " .. desc), ib = ib, tl = tl, dl = dl }
			-- "?" (description) and the favorite star sit right after the name
			local help, star
			if desc ~= "" then
				help = New("TextButton", { Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, Text = "?", Font = FB, TextSize = 9, TextColor3 = C.dim, AutoButtonColor = false, ZIndex = 8 }, r)
				Corner(help, 7)
				Stroke(help, C.dim, 1, 0.35)
				help.MouseEnter:Connect(function() help.TextColor3 = C.text showTip(help, desc) end)
				help.MouseLeave:Connect(function() help.TextColor3 = C.dim hideTip(help) end)
				help.MouseButton1Click:Connect(function() showTip(help, desc) task.delay(4, function() hideTip(help) end) end)
			end
			local function place()
				local x = Style.rowIcons and 40 or 12
				local inline = Style.descs and not tall and desc ~= ""
				local right = x + ctrlW + 56
				if ctrlW == 0 then right = x + 46 end
				dl.Visible = inline
				if tall then
					tl.Position, tl.Size = UDim2.fromOffset(x, 7), UDim2.new(1, -right, 0, 18)
				elseif inline then
					tl.Position, tl.Size = UDim2.fromOffset(x, 5), UDim2.new(1, -right, 0, 18)
				else
					tl.Position, tl.Size = UDim2.fromOffset(x, 4), UDim2.new(1, -right, 0, h - 8)
				end
				dl.Position, dl.Size = UDim2.fromOffset(x, 25), UDim2.new(1, -(x + ctrlW + 22), 0, 13)
				local cy = tall and 16 or (inline and 14 or math.floor(h / 2))
				local ax = x + math.ceil(tl.TextBounds.X) + 5
				if help then help.Position = UDim2.fromOffset(ax, cy - 7) ax = ax + 17 end
				if star then star.Position = UDim2.fromOffset(ax, cy - 9) end
			end
			rec.place = place
			tl:GetPropertyChangedSignal("TextBounds"):Connect(place)
			tab.rows[#tab.rows + 1] = rec
			rec.sec = g
			g.items[#g.items + 1] = rec
			g.col.n = g.col.n + 1
			g.holder.Visible = true
			if g.collapsed then r.Visible = false else g.card.Visible = true end
			r.MouseEnter:Connect(function() tw(r, 0.2, { BackgroundTransparency = Style.rowHoverT }) end)
			r.MouseLeave:Connect(function() tw(r, 0.2, { BackgroundTransparency = 1 }) end)
			-- favorites: a small grey star next to the name (toggles, sliders, dropdowns and buttons).
			-- Pressed = yellow and a live copy of the option also shows in the Favoritos tab (the original stays where it is).
			-- Pressed again, in either place = grey and the copy goes away. Saved between sessions
			local fctx = L.FavCtx
			if not noStar and fctx and L.FavTab and L.FavTab.scroll then
				local GREY, GOLD = Color3.fromRGB(120, 120, 138), Color3.fromRGB(255, 196, 35)
				local isMirror = tab == L.FavTab
				star = New("TextButton", { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Text = "\u{2605}", Font = Enum.Font.SourceSansBold, TextSize = 15, TextColor3 = isMirror and GOLD or GREY, AutoButtonColor = false, ZIndex = 8 }, r)
				if isMirror then
					if L.FavBuild then L.FavBuild.row, L.FavBuild.rec = r, rec end
					star.MouseButton1Click:Connect(function() L.FavSet(fctx.key, false) end)
				else
					L.FavState[fctx.key] = { key = fctx.key, star = star, rec = rec, on = false }
					star.MouseButton1Click:Connect(function()
						local st = L.FavState[fctx.key]
						if st then L.FavSet(fctx.key, not st.on) end
					end)
				end
			end
			place()
			return r, tl, dl
		end

		function tab:Section(text)
			local g = newGroup(true)
			tab.curSec = g
			local f = g.head
			local mark = New("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(3, 14), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, f)
			Corner(mark, 2)
			local lbl = Text(f, text, 18, 7, 10, 16, 12, C.text, FB)
			lbl.Size = UDim2.new(1, -44, 0, 16)
			local line = New("Frame", { Position = UDim2.fromOffset(8, 29), Size = UDim2.new(1, -16, 0, 1), BackgroundColor3 = C.white, BorderSizePixel = 0 }, f)
			local lg = Grad(line, C.accent, C.accent2, 0)
			lg.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.35), NumberSequenceKeypoint.new(1, 1) })
			L.bind(function() mark.BackgroundColor3 = C.accent lg.Color = ColorSequence.new(C.accent, C.accent2) end)
			-- click the header to fold or unfold the section (remembered between sessions)
			g.collapsed = L.Flags["_fold_" .. tab.name .. "_" .. text] == true
			local chev = New("TextLabel", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 7), Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1, Text = "\u{25BE}", Font = FB, TextSize = 13, TextColor3 = C.dim, Rotation = g.collapsed and -90 or 0 }, f)
			local hit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3 }, f)
			hit.MouseEnter:Connect(function() tw(chev, 0.15, { TextColor3 = C.text }) end)
			hit.MouseLeave:Connect(function() tw(chev, 0.15, { TextColor3 = C.dim }) end)
			hit.MouseButton1Click:Connect(function()
				g.collapsed = not g.collapsed
				L.Flags["_fold_" .. tab.name .. "_" .. text] = g.collapsed
				pcall(L.Save)
				tw(chev, 0.2, { Rotation = g.collapsed and -90 or 0 })
				for _, rec in ipairs(g.items) do if not rec.isFav then rec.frame.Visible = not g.collapsed end end
				g.card.Visible = (not g.collapsed) and #g.items > 0
			end)
		end

		function tab:Toggle(id, title, desc, default, cb, icon2)
			local r = row(title, desc, icon2, 44, 50)
			local state = L.Flags[id]
			if state == nil then state = default and true or false end
			L.Flags[id] = state
			local sw = New("TextButton", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(42, 22), BackgroundColor3 = C.off, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, r)
			Corner(sw, 11)
			local swStroke = Stroke(sw, C.white, 1, 0.85)
			local sg = Grad(sw, C.accent, C.accent2, 0)
			sg.Enabled = false
			L.bind(function() sg.Color = ColorSequence.new(C.accent, C.accent2) end)
			local knob = New("Frame", { Position = UDim2.fromOffset(3, 3), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = C.white, BorderSizePixel = 0 }, sw)
			Corner(knob, 8)
			local function paint(anim)
				local t = anim and 0.22 or 0
				sg.Enabled = state
				swStroke.Transparency = state and 0.65 or 0.85
				if state then sw.BackgroundColor3 = C.white else sw.BackgroundColor3 = C.off end
				tw(knob, t, { Position = UDim2.fromOffset(state and 23 or 3, 3) }, Enum.EasingStyle.Back)
			end
			paint(false)
			local obj = {}
			function obj.Set(v, silent)
				state = v and true or false
				L.Flags[id] = state
				paint(true)
				L.Save()
				if cb and not silent then task.spawn(cb, state) end
			end
			function obj.Get() return state end
			sw.MouseButton1Click:Connect(function() obj.Set(not state) end)
			L.Controls[id] = { kind = "toggle", def = default, tabName = name, title = title, desc = desc, set = function(v) obj.Set(v) end, get = obj.Get, ai = true }
			return obj
		end

		function tab:Slider(id, title, desc, mn, mx, default, step, cb, icon2)
			local r = row(title, desc, icon2, 56, 46, false, true)
			local v = L.Flags[id]
			if type(v) ~= "number" then v = default end
			L.Flags[id] = v
			local val = New("TextLabel", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 16), Size = UDim2.fromOffset(46, 20), BackgroundColor3 = C.white, BackgroundTransparency = 0.92, BorderSizePixel = 0, Font = FB, TextSize = 11, TextColor3 = C.text, Text = tostring(v), TextXAlignment = Enum.TextXAlignment.Center }, r)
			Corner(val, 7)
			local rail = New("Frame", { Position = UDim2.new(0, 16, 0, 38), Size = UDim2.new(1, -32, 0, 6), BackgroundColor3 = C.off, BorderSizePixel = 0 }, r)
			Corner(rail, 3)
			local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, BorderSizePixel = 0 }, rail)
			Corner(fill, 3)
			local fg = Grad(fill, C.accent, C.accent2, 0)
			L.bind(function() fg.Color = ColorSequence.new(C.accent, C.accent2) end)
			local knob = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C.white, BorderSizePixel = 0, ZIndex = 2 }, rail)
			Corner(knob, 7)
			local knobStroke = Stroke(knob, C.accent, 2, 0)
			L.bind(function() knobStroke.Color = C.accent end)
			local function paint(anim)
				local f = math.clamp((v - mn) / (mx - mn), 0, 1)
				local t = anim and 0.12 or 0
				tw(fill, t, { Size = UDim2.fromScale(f, 1) }, Enum.EasingStyle.Sine)
				tw(knob, t, { Position = UDim2.fromScale(f, 0.5) }, Enum.EasingStyle.Sine)
				val.Text = tostring(v)
			end
			paint(false)
			local function setX(x, anim)
				local f = math.clamp((x - rail.AbsolutePosition.X) / math.max(1, rail.AbsoluteSize.X), 0, 1)
				local nv = mn + math.floor((f * (mx - mn)) / (step or 1) + 0.5) * (step or 1)
				if nv ~= v then
					v = nv
					L.Flags[id] = v
					paint(anim)
					if cb then task.spawn(cb, v) end
				end
			end
			local hit = New("TextButton", { Position = UDim2.new(0, 8, 0, 29), Size = UDim2.new(1, -16, 0, 24), BackgroundTransparency = 1, Text = "", AutoButtonColor = false }, r)
			local dragging = false
			hit.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					setX(i.Position.X, true)
				end
			end)
			UIS.InputChanged:Connect(function(i)
				if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then setX(i.Position.X, false) end
			end)
			UIS.InputEnded:Connect(function(i)
				if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
					dragging = false
					L.Save()
				end
			end)
			local obj = {}
			function obj.Get() return v end
			function obj.Set(nv, silent)
				nv = math.clamp(tonumber(nv) or v, mn, mx)
				nv = mn + math.floor((nv - mn) / (step or 1) + 0.5) * (step or 1)
				v = nv
				L.Flags[id] = v
				paint(true)
				L.Save()
				if cb and not silent then task.spawn(cb, v) end
			end
			L.Controls[id] = { kind = "slider", def = default, tabName = name, title = title, desc = desc, min = mn, max = mx, set = function(x) obj.Set(x) end, get = obj.Get, ai = true }
			return obj
		end

		function tab:Dropdown(id, title, desc, values, default, cb, icon2)
			local r = row(title, desc, icon2, 44, 126)
			local cur = L.Flags[id]
			local okv = false
			for _, x in ipairs(values) do if x == cur then okv = true end end
			if not okv then cur = default or values[1] end
			L.Flags[id] = cur
			local head = New("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(122, 28), BackgroundColor3 = C.white, BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, r)
			Corner(head, 9)
			Stroke(head, C.white, 1, 0.9)
			local hv = Text(head, cur, 9, 0, 90, 28, 11, C.text, FM)
			local chev = Text(head, "\u{25BE}", 102, 0, 16, 28, 13, C.dim, FB, Enum.TextXAlignment.Center)
			local open = false
			local P = pickerParts(r, 46)
			local list = P.list
			local optH = P.geom(#values)
			local btns = {}
			local function paint()
				for v2, bt in pairs(btns) do
					bt.TextColor3 = (v2 == cur) and C.accent or C.dim
					bt.BackgroundTransparency = (v2 == cur) and 0.9 or 1
				end
				hv.Text = cur
			end
			local function build()
				for _, bt in pairs(btns) do pcall(function() bt:Destroy() end) end
				btns = {}
				for i, v2 in ipairs(values) do
					local bt = New("TextButton", { Position = UDim2.fromOffset(0, (i - 1) * 30), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.white, BackgroundTransparency = 1, Text = v2, Font = FM, TextSize = 12, TextColor3 = C.dim, AutoButtonColor = false, BorderSizePixel = 0 }, list)
					Corner(bt, 8)
					btns[v2] = bt
					bt.MouseEnter:Connect(function() if v2 ~= cur then tw(bt, 0.12, { BackgroundTransparency = 0.94 }) end end)
					bt.MouseLeave:Connect(function() if v2 ~= cur then tw(bt, 0.12, { BackgroundTransparency = 1 }) end end)
					bt.MouseButton1Click:Connect(function()
						cur = v2
						L.Flags[id] = cur
						paint()
						L.Save()
						P.box.Text = ""
						open = false
						tw(r, 0.3, { Size = UDim2.new(1, 0, 0, 44) })
						tw(chev, 0.3, { Rotation = 0 })
						if cb then task.spawn(cb, cur) end
					end)
				end
			end
			build()
			P.filter(values, btns)
			paint()
			P.box:GetPropertyChangedSignal("Text"):Connect(function() P.filter(values, btns) end)
			L.bind(function() paint() end)
			head.MouseButton1Click:Connect(function()
				open = not open
				tw(r, 0.32, { Size = UDim2.new(1, 0, 0, open and (44 + optH) or 44) })
				tw(chev, 0.3, { Rotation = open and 180 or 0 })
			end)
			local obj = {}
			function obj.Get() return cur end
			-- replaces the options (the selected value stays selected even when it is not in the new list)
			function obj.SetValues(nv)
				if type(nv) ~= "table" then return end
				values = nv
				optH = P.geom(#values)
				build()
				P.filter(values, btns)
				paint()
				if open then r.Size = UDim2.new(1, 0, 0, 44 + optH) end
			end
			function obj.Set(nv, silent)
				for _, x in ipairs(values) do
					if x == nv then
						cur = nv
						L.Flags[id] = cur
						paint()
						L.Save()
						if cb and not silent then task.spawn(cb, cur) end
					end
				end
			end
			L.Controls[id] = { kind = "dropdown", def = default, tabName = name, title = title, desc = desc, values = values, set = function(x) obj.Set(x) end, get = obj.Get, ai = true }
			return obj
		end

		function tab:Multi(id, title, desc, values, defaults, cb, icon2)
			local r = row(title, desc, icon2, 44, 126)
			local sel = L.Flags[id]
			if type(sel) ~= "table" then
				sel = {}
				for _, d in ipairs(defaults or {}) do sel[d] = true end
			end
			L.Flags[id] = sel
			local head = New("TextButton", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 8), Size = UDim2.fromOffset(122, 28), BackgroundColor3 = C.white, BackgroundTransparency = 0.92, Text = "", AutoButtonColor = false, BorderSizePixel = 0 }, r)
			Corner(head, 9)
			Stroke(head, C.white, 1, 0.9)
			local hv = Text(head, "None", 9, 0, 90, 28, 11, C.text, FM)
			local chev = Text(head, "\u{25BE}", 102, 0, 16, 28, 13, C.dim, FB, Enum.TextXAlignment.Center)
			local open = false
			local P = pickerParts(r, 46)
			local list = P.list
			local optH = P.geom(#values)
			local btns = {}
			local function paint()
				local n = 0
				for v2, bt in pairs(btns) do
					local on = sel[v2] == true
					if on then n = n + 1 end
					bt.TextColor3 = on and C.accent or C.dim
					bt.BackgroundTransparency = on and 0.9 or 1
					bt.Text = (on and "[x]  " or "[  ]  ") .. v2
				end
				hv.Text = n == 0 and "None" or (n .. " selected")
			end
			for i, v2 in ipairs(values) do
				local bt = New("TextButton", { Position = UDim2.fromOffset(0, (i - 1) * 30), Size = UDim2.new(1, 0, 0, 28), BackgroundColor3 = C.white, BackgroundTransparency = 1, Text = v2, Font = FM, TextSize = 12, TextColor3 = C.dim, AutoButtonColor = false, BorderSizePixel = 0, TextXAlignment = Enum.TextXAlignment.Left }, list)
				New("UIPadding", { PaddingLeft = UDim.new(0, 10) }, bt)
				Corner(bt, 8)
				btns[v2] = bt
				bt.MouseButton1Click:Connect(function()
					sel[v2] = (not sel[v2]) or nil
					L.Flags[id] = sel
					paint()
					L.Save()
					if cb then task.spawn(cb, sel) end
				end)
			end
			P.filter(values, btns)
			P.box:GetPropertyChangedSignal("Text"):Connect(function() P.filter(values, btns) end)
			paint()
			L.bind(function() paint() end)
			head.MouseButton1Click:Connect(function()
				open = not open
				tw(r, 0.32, { Size = UDim2.new(1, 0, 0, open and (44 + optH) or 44) })
				tw(chev, 0.3, { Rotation = open and 180 or 0 })
			end)
			local obj = {}
			function obj.Get() return sel end
			function obj.Set(t)
				sel = type(t) == "table" and t or {}
				L.Flags[id] = sel
				paint()
				L.Save()
			end
			return obj
		end

		function tab:Input(id, title, desc, placeholder, default, cb, icon2)
			local r = row(title, desc, icon2, 44, 130)
			local cur = L.Flags[id]
			if type(cur) ~= "string" then cur = default or "" end
			L.Flags[id] = cur
			local box = New("TextBox", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(128, 28), BackgroundColor3 = C.white, BackgroundTransparency = 0.92, Text = cur, PlaceholderText = placeholder or "", PlaceholderColor3 = C.dim, TextColor3 = C.text, Font = FM, TextSize = 12, ClearTextOnFocus = false, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd }, r)
			Corner(box, 8)
			Stroke(box, C.white, 1, 0.9)
			box.FocusLost:Connect(function()
				cur = box.Text
				L.Flags[id] = cur
				L.Save()
				if cb then task.spawn(cb, cur) end
			end)
			local obj = {}
			function obj.Get() return cur end
			function obj.Set(t)
				cur = tostring(t or "")
				box.Text = cur
				L.Flags[id] = cur
				L.Save()
			end
			return obj
		end

		function tab:Button(title, desc, cb, icon2)
			local r = row(title, desc, icon2, 44, 30)
			do
				local go = New("Frame", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = C.accent, BackgroundTransparency = 0.82, BorderSizePixel = 0 }, r)
				Corner(go, 14)
				local arrow = Text(go, "\u{203A}", 0, -2, 26, 26, 19, C.text, FB, Enum.TextXAlignment.Center)
				arrow.TextTruncate = Enum.TextTruncate.None
				L.bind(function() go.BackgroundColor3 = C.accent end)
			end
			local hit = New("TextButton", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, ZIndex = 3 }, r)
			hit.MouseButton1Click:Connect(function()
				tw(r, 0.08, { BackgroundTransparency = 0.88 })
				task.delay(0.1, function() tw(r, 0.3, { BackgroundTransparency = 1 }) end)
				if cb then task.spawn(cb) end
			end)
		end

		function tab:Info(title, desc, icon2)
			local r = row(title, desc, icon2, 46, 0, true, true)
			local val = New("TextLabel", { Position = UDim2.fromOffset(Style.rowIcons and 40 or 12, 25), Size = UDim2.new(1, -(Style.rowIcons and 50 or 22), 0, 16), BackgroundTransparency = 1, Font = FM, TextSize = 11, TextColor3 = C.dim, Text = "-", TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, r)
			local rec = tab.rows[#tab.rows]
			local base = rec.place
			rec.place = function()
				base()
				val.Position = UDim2.fromOffset(Style.rowIcons and 40 or 12, 25)
				val.Size = UDim2.new(1, -(Style.rowIcons and 50 or 22), 0, 16)
			end
			local obj = {}
			function obj.Set(text, color)
				val.Text = text
				if color then tw(val, 0.2, { TextColor3 = color }) end
			end
			return obj
		end

		function tab:Raw()
			tab.scroll.Visible = false
			return tab.page
		end

		-- favorites: these controls get a star (see row()). The arguments are kept so a copy can be built in the Favoritos tab
		for m, ti in pairs({ Toggle = 2, Slider = 2, Dropdown = 2, Button = 1 }) do
			local orig = tab[m]
			tab[m] = function(self, ...)
				if tab == L.FavTab and not L.FavBuild then return orig(self, ...) end
				local args = table.pack(...)
				local key = (L.FavBuild and L.FavBuild.key) or ("_fav_" .. tab.name .. "|" .. tostring(args[ti]))
				L.FavCtx = { key = key }
				local ok, obj = pcall(orig, self, ...)
				L.FavCtx = nil
				if not ok then error(obj, 0) end
				if L.FavBuild then
					L.FavBuild.obj = obj
				else
					local st = L.FavState[key]
					if st then
						st.method, st.args, st.obj, st.id = m, args, obj, (m ~= "Button") and args[1] or nil
						if L.Flags[key] == true then L.FavSet(key, true, true) end
					end
				end
				return obj
			end
		end

		tab.iconId = icon
		L.relayout()
		if #L.Tabs == 1 then
			-- first tab becomes active when the window is revealed
			L.First = tab
		end
		return tab
	end

	-- ---------------------------------------------------------------- minimize / close / key
	local pill = New("TextButton", {
		Visible = false, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 14), Size = UDim2.fromOffset(318, 62), BackgroundColor3 = C.bg, BackgroundTransparency = 0.06,
		Text = "", AutoButtonColor = false, BorderSizePixel = 0, ClipsDescendants = false,
	}, gui)
	Corner(pill, 28)
	do
	local pillScale = New("UIScale", { Scale = 1 }, pill)
	-- soft colored glow behind the pill
	local pillGlow = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.new(1, 18, 1, 18), BackgroundColor3 = C.accent, BackgroundTransparency = 0.82, BorderSizePixel = 0, ZIndex = 0 }, pill)
	Corner(pillGlow, 36)
	local pillGlowG = Grad(pillGlow, C.accent, C.accent2, 0)
	local pillStroke = Stroke(pill, C.white, 1.6, 0)
	local pillG = Grad(pillStroke, C.accent, C.accent2, 0)
	-- inner highlight
	local pillShine = New("Frame", { Position = UDim2.fromOffset(2, 2), Size = UDim2.new(1, -4, 0.5, -2), BackgroundColor3 = C.white, BackgroundTransparency = 0.94, BorderSizePixel = 0 }, pill)
	Corner(pillShine, 26)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }) }, pillShine)
	-- Discord nameplate behind everything, with a shade so the text stays readable
	local pillPlate = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, ImageTransparency = 0.05, Visible = false }, pill)
	Corner(pillPlate, 28)
	local pillShade = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.4, BorderSizePixel = 0, Visible = false }, pill)
	Corner(pillShade, 28)
	New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.75, 0.5), NumberSequenceKeypoint.new(1, 0.85) }) }, pillShade)
	-- main photo (Discord profile picture when the loader handed it over)
	local pillBadge = New("Frame", { Position = UDim2.fromOffset(8, 9), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = C.accent, BorderSizePixel = 0 }, pill)
	Corner(pillBadge, 22)
	local pillGrad = Grad(pillBadge, C.accent, C.accent2, 45)
	Stroke(pillBadge, C.white, 1, 0.75)
	local pillMoon = New("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1 }, pillBadge)
	drawSymbol(pillMoon, "moon", C.white, 24)
	local pillImg = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = "", ScaleType = Enum.ScaleType.Crop, Visible = false }, pillBadge)
	Corner(pillImg, 22)
	local pillDeco = New("ImageLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(30, 31), Size = UDim2.fromOffset(52, 52), BackgroundTransparency = 1, Image = "", Visible = false, ZIndex = 5 }, pill)
	-- the Roblox account: small round headshot at the corner of the main photo
	local pillRbx = New("ImageLabel", { Position = UDim2.fromOffset(36, 37), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = C.bg, Image = "", BorderSizePixel = 0, ScaleType = Enum.ScaleType.Crop, Visible = false, ZIndex = 3 }, pill)
	Corner(pillRbx, 9)
	Stroke(pillRbx, C.bg, 2, 0)
	task.spawn(function()
		local okT, img = pcall(function() return Players:GetUserThumbnailAsync(LP.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100) end)
		if okT then pillRbx.Image = img end
	end)
	-- top row: moon emoji + the hub name, version and live status on the right
	local pillTopMoon = New("Frame", { Position = UDim2.fromOffset(60, 5), Size = UDim2.fromOffset(20, 20), BackgroundColor3 = C.white, BorderSizePixel = 0 }, pill)
	Corner(pillTopMoon, 10)
	local pillTopGrad = Grad(pillTopMoon, C.accent, C.accent2, 45)
	L.bind(function() pillTopGrad.Color = ColorSequence.new(C.accent, C.accent2) end)
	local pillTopSym = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, pillTopMoon)
	drawSymbol(pillTopSym, "moon", C.white, 20)
	local pillTopImg = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logoImg.Image, ScaleType = Enum.ScaleType.Crop, Visible = logoImg.Visible }, pillTopMoon)
	Corner(pillTopImg, 10)
	local function syncPillLogo()
		pillTopImg.Image = logoImg.Image
		pillTopImg.Visible = logoImg.Visible
		pillTopSym.Visible = not logoImg.Visible
	end
	syncPillLogo()
	logoImg:GetPropertyChangedSignal("Image"):Connect(syncPillLogo)
	logoImg:GetPropertyChangedSignal("Visible"):Connect(syncPillLogo)
	local pillHub = Text(pill, "Moon Hub", 86, 6, 100, 16, 12, C.accent, FB)
	local pillChip = New("Frame", { Position = UDim2.fromOffset(190, 7), Size = UDim2.fromOffset(34, 15), BackgroundColor3 = C.accent, BackgroundTransparency = 0.8, BorderSizePixel = 0 }, pill)
	Corner(pillChip, 7)
	local pillVer = Text(pillChip, tostring(L.Version or ""), 0, 0, 34, 15, 9, C.text, FB, Enum.TextXAlignment.Center)
	local pillDot = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(240, 14), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = C.good or Color3.fromRGB(80, 220, 130), BorderSizePixel = 0 }, pill)
	Corner(pillDot, 4)
	local pillDotRing = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(240, 14), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = C.good or Color3.fromRGB(80, 220, 130), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, pill)
	Corner(pillDotRing, 8)
	local pillLive = Text(pill, "ONLINE", 249, 7, 60, 14, 9, C.good or Color3.fromRGB(80, 220, 130), FB)
	-- Discord server tag chip after the name
	local pillTag = New("Frame", { Position = UDim2.fromOffset(150, 25), Size = UDim2.fromOffset(40, 16), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Visible = false, ZIndex = 4 }, pill)
	Corner(pillTag, 5)
	Stroke(pillTag, C.white, 1, 0.75)
	local pillTagIcon = New("ImageLabel", { Position = UDim2.fromOffset(4, 2), Size = UDim2.fromOffset(12, 12), BackgroundTransparency = 1, Image = "", Visible = false, ZIndex = 5 }, pillTag)
	local pillTagTx = Text(pillTag, "", 4, 0, 32, 16, 10, C.text, FB, Enum.TextXAlignment.Center)
	pillTagTx.ZIndex = 5
	-- the Discord name, with the font, effect and colors chosen in Script Settings
	local pillTitle = Text(pill, LP.DisplayName, 62, 23, 186, 22, 17, C.text, FB)
	local pillNameGrad = New("UIGradient", { Enabled = false }, pillTitle)
	local pillNameStroke = New("UIStroke", { Enabled = false, Thickness = 1.4, Transparency = 0.35, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual }, pillTitle)
	local NAME_COLORS = {
		White = Color3.fromRGB(236, 238, 245), Green = Color3.fromRGB(37, 214, 105), Blue = Color3.fromRGB(64, 160, 255), Purple = Color3.fromRGB(176, 76, 255),
		Pink = Color3.fromRGB(240, 56, 128), Red = Color3.fromRGB(244, 64, 52), Orange = Color3.fromRGB(255, 142, 42), Gold = Color3.fromRGB(222, 178, 38),
	}
	local NAME_FONTS = { Chunky = "FredokaOne", ["Pricedown-like"] = "LuckiestGuy", Comic = "Bangers", Arcade = "Arcade", ["Bold Sans"] = "GothamBlack", Serif = "Merriweather", Handwritten = "PermanentMarker" }
	L.PillFonts = { "Default", "Chunky", "Pricedown-like", "Comic", "Arcade", "Bold Sans", "Serif", "Handwritten" }
	L.PillColors = { "Auto", "White", "Green", "Blue", "Purple", "Pink", "Red", "Orange", "Gold" }
	L.PillEffects = { "Solid", "Gradient", "Neon", "Prism" }
	local nameSig = nil
	local function applyNameStyle()
		local fl = L.Flags
		local sv = L.NameStyle
		local fname, c1n, c2n, eff = fl.PillNameFont or "Default", fl.PillNameColor or "Auto", fl.PillNameColor2 or "Auto", fl.PillNameEffect or "Solid"
		local sig = table.concat({ tostring(fname), tostring(c1n), tostring(c2n), tostring(eff), tostring(sv), tostring(C.text), tostring(C.accent) }, "|")
		if sig == nameSig then return end
		nameSig = sig
		local font = FB
		local fe = NAME_FONTS[fname]
		if fe then
			local okF, ev = pcall(function() return Enum.Font[fe] end)
			if okF and ev then font = ev end
		elseif fname == "Default" and type(sv) == "table" and sv.font then
			local okF, ev = pcall(function() return Enum.Font[sv.font] end)
			if okF and ev then font = ev end
		end
		pillTitle.Font = font
		local c1 = NAME_COLORS[c1n] or (c1n == "Auto" and type(sv) == "table" and sv.c1) or C.text
		local c2 = NAME_COLORS[c2n] or (c2n == "Auto" and type(sv) == "table" and sv.c2) or C.accent2
		if c1n == "Auto" and eff == "Solid" and type(sv) == "table" and sv.c2 then eff = "Gradient" end
		pillNameGrad.Enabled, pillNameStroke.Enabled = false, false
		pillTitle.TextColor3 = c1
		if eff == "Gradient" then
			pillTitle.TextColor3 = C.white
			pillNameGrad.Color = ColorSequence.new(c1, c2)
			pillNameGrad.Enabled = true
		elseif eff == "Neon" then
			pillNameStroke.Color = c1
			pillTitle.TextColor3 = c1:Lerp(C.white, 0.55)
			pillNameStroke.Enabled = true
		elseif eff == "Prism" then
			pillTitle.TextColor3 = C.white
			pillNameGrad.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 120, 160)), ColorSequenceKeypoint.new(0.35, Color3.fromRGB(255, 220, 120)), ColorSequenceKeypoint.new(0.7, Color3.fromRGB(120, 220, 255)), ColorSequenceKeypoint.new(1, Color3.fromRGB(190, 140, 255)) })
			pillNameGrad.Enabled = true
		end
	end
	local pillSub = Text(pill, "Click to open", 62, 43, 150, 14, 10, C.dim, FM)
	-- hotkey keycap
	local pillKeyBox = New("Frame", { Position = UDim2.fromOffset(264, 41), Size = UDim2.fromOffset(44, 15), BackgroundColor3 = C.white, BackgroundTransparency = 0.9, BorderSizePixel = 0 }, pill)
	Corner(pillKeyBox, 5)
	Stroke(pillKeyBox, C.white, 1, 0.8)
	local pillKey = Text(pillKeyBox, "", 0, 0, 44, 15, 8, C.dim, FB, Enum.TextXAlignment.Center)
	local function keyLabel()
		local k = tostring(L.MenuKey or "LeftControl")
		k = k:gsub("LeftControl", "LCtrl"):gsub("RightControl", "RCtrl"):gsub("RightShift", "RShift"):gsub("Insert", "Ins")
		pillKey.Text = k
	end
	keyLabel()
	L.bind(function()
		pillG.Color = ColorSequence.new(C.accent, C.accent2) pillGrad.Color = ColorSequence.new(C.accent, C.accent2) pillGlowG.Color = ColorSequence.new(C.accent, C.accent2)
		pillGlow.BackgroundColor3, pillChip.BackgroundColor3 = C.accent, C.accent
		pillHub.TextColor3 = C.accent
		pillVer.TextColor3, pillSub.TextColor3, pillKey.TextColor3 = C.text, C.dim, C.dim
		keyLabel()
	end)
	-- animations: rotating border, breathing glow, pulsing dot (only while the pill is on screen)
	task.spawn(function()
		local rot = 0
		while gui and gui.Parent do
			if pill.Visible then
				rot = (rot + 4) % 360
				pillG.Rotation = rot
				pillGlowG.Rotation = -rot
				local t = os.clock()
				pillGlow.BackgroundTransparency = 0.8 + math.sin(t * 2) * 0.06
				local pulse = (math.sin(t * 3) + 1) / 2
				pillDotRing.Size = UDim2.fromOffset(7 + pulse * 10, 7 + pulse * 10)
				pillDotRing.BackgroundTransparency = 0.45 + pulse * 0.55
				applyNameStyle()
				if pillNameGrad.Enabled and (L.Flags.PillNameEffect == "Prism") then pillNameGrad.Rotation = (rot * 2) % 360 end
				-- main photo and name follow the side card (Discord profile when the loader handed it over, Roblox otherwise)
				local cdv = L.Card
				if cdv then
					if pillImg.Image ~= cdv.avatar.Image then
						pillImg.Image = cdv.avatar.Image
						local has = cdv.avatar.Image ~= ""
						pillImg.Visible, pillMoon.Visible = has, not has
						pillBadge.BackgroundTransparency = has and 1 or 0
					end
					if pillTitle.Text ~= cdv.name.Text then pillTitle.Text = cdv.name.Text end
					local showRbx = L.Flags.PillRoblox == true
					pillRbx.Visible = showRbx and cdv.fixed == true and pillRbx.Image ~= ""
					local subT = showRbx and ("Roblox  @" .. LP.Name) or ((cdv.fixed == true and cdv.sub and cdv.sub.Text ~= "") and cdv.sub.Text or ((math.floor(t / 4) % 2 == 0) and "Click to open" or ("Press " .. pillKey.Text)))
					if pillSub.Text ~= subT then pillSub.Text = subT end
					if cdv.sub and cdv.fixed == true then pillSub.TextColor3 = cdv.sub.TextColor3 else pillSub.TextColor3 = C.dim end
					-- nameplate, avatar decoration and server tag copied from the side card
					local hp = cdv.plate.Image ~= "" and cdv.plate.Visible
					pillPlate.Image = hp and cdv.plate.Image or ""
					pillPlate.Visible, pillShade.Visible = hp, hp
					local hd = cdv.deco.Image ~= "" and cdv.deco.Visible
					pillDeco.Image = hd and cdv.deco.Image or ""
					pillDeco.Visible = hd
					local ht = cdv.tag.Visible and cdv.tagText.Text ~= ""
					pillTag.Visible = ht
					if ht then
						pillTagTx.Text = cdv.tagText.Text
						pillTagTx.TextColor3 = cdv.tagText.TextColor3
						local hi = cdv.tagIcon.Visible and cdv.tagIcon.Image ~= ""
						pillTagIcon.Image = hi and cdv.tagIcon.Image or ""
						pillTagIcon.Visible = hi
						local tw0 = 0
						pcall(function() tw0 = game:GetService("TextService"):GetTextSize(pillTitle.Text, 17, pillTitle.Font, Vector2.new(300, 22)).X end)
						tw0 = math.clamp(tw0, 20, 118)
						pillTitle.Size = UDim2.fromOffset(tw0 + 4, 22)
						local txw = 0
						pcall(function() txw = game:GetService("TextService"):GetTextSize(pillTagTx.Text, 10, Enum.Font.GothamBold, Vector2.new(120, 16)).X end)
						local cw = math.clamp(txw + (hi and 13 or 0) + 9, 20, 56)
						pillTag.Size = UDim2.fromOffset(cw, 16)
						pillTag.Position = UDim2.fromOffset(62 + tw0 + 10, 26)
						pillTagIcon.Position = UDim2.fromOffset(4, 2)
						pillTagTx.Position = UDim2.fromOffset(4 + (hi and 13 or 0), 0)
						pillTagTx.Size = UDim2.fromOffset(cw - 8 - (hi and 13 or 0), 16)
					else
						pillTitle.Size = UDim2.fromOffset(186, 22)
					end
				end
			end
			task.wait(0.03)
		end
	end)
	pill:GetPropertyChangedSignal("Visible"):Connect(function()
		if pill.Visible then
			pillScale.Scale = 0.6
			tw(pillScale, 0.45, { Scale = 1 }, Enum.EasingStyle.Back)
		end
	end)
	pill.MouseEnter:Connect(function()
		tw(pill, 0.2, { BackgroundTransparency = 0 })
		tw(pillScale, 0.2, { Scale = 1.06 }, Enum.EasingStyle.Back)
		tw(pillBadge, 0.2, { Rotation = 12 })
	end)
	pill.MouseLeave:Connect(function()
		tw(pill, 0.2, { BackgroundTransparency = 0.06 })
		tw(pillScale, 0.2, { Scale = 1 })
		tw(pillBadge, 0.2, { Rotation = 0 })
	end)
	pill.MouseButton1Down:Connect(function() tw(pillScale, 0.08, { Scale = 0.95 }) end)
	end
	local shown = false
	function L.SetShown(on)
		if FL then return end
		shown = on
		if L.RefreshBlur then L.RefreshBlur() end
		if on then
			win.Visible = true
			pill.Visible = false
			tw(win, 0.35, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
			tw(wscale, 0.4, { Scale = wscale.Scale }, Enum.EasingStyle.Back)
		else
			tw(win, 0.25, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
			task.delay(0.27, function() if not shown then win.Visible = false pill.Visible = true end end)
		end
	end
	btnMin.MouseButton1Click:Connect(function() L.SetShown(false) end)
	pill.MouseButton1Click:Connect(function() L.SetShown(true) end)
	UIS.InputBegan:Connect(function(i, gp)
		-- the game "uses" some keys (gp = true): only ignore the key while typing in a text box
		if i.UserInputType ~= Enum.UserInputType.Keyboard then return end
		if UIS:GetFocusedTextBox() then return end
		local mk = tostring(L.MenuKey or "LeftControl")
		if i.KeyCode.Name == mk and L.Revealed then L.SetShown(not shown) end
	end)
	btnClose.MouseButton1Click:Connect(function()
		L.Close()
	end)
	function L.Close()
		if FL then FL.dead = true pcall(function() FL.lib:Destroy() end) end
		L.BlurOn = false
		if L.RefreshBlur then L.RefreshBlur() end
		if L.OnClose then pcall(L.OnClose) end
		pcall(function() tw(win, 0.25, { GroupTransparency = 1 }, Enum.EasingStyle.Sine) end)
		task.delay(0.3, function() pcall(function() gui:Destroy() end) end)
	end

	-- ---------------------------------------------------------------- style helpers (used by the Settings tab)
	function L.ApplyStyle()
		win.BackgroundTransparency = Style.winT
		winCorner.CornerRadius = UDim.new(0, math.clamp(Style.radius + 4, 8, 28))
		for _, g in ipairs(L.cards) do g.holder.BackgroundTransparency = Style.rowT end
		for _, c in ipairs(L.rowCorners) do c.CornerRadius = UDim.new(0, Style.radius) end
	end
	L.BgNames = { "Default", "Black", "Slate", "Navy", "Wine", "Forest", "Mocha", "Plum", "Graphite" }
	local BGS = {
		Default = { rgb(15, 16, 27), rgb(8, 9, 16) }, Black = { rgb(6, 6, 8), rgb(0, 0, 0) }, Slate = { rgb(22, 26, 34), rgb(13, 16, 22) },
		Navy = { rgb(10, 18, 36), rgb(5, 10, 22) }, Wine = { rgb(30, 12, 20), rgb(18, 6, 12) }, Forest = { rgb(12, 26, 20), rgb(6, 16, 12) },
		Mocha = { rgb(28, 20, 16), rgb(16, 11, 9) }, Plum = { rgb(24, 14, 34), rgb(14, 8, 22) }, Graphite = { rgb(30, 31, 34), rgb(18, 19, 21) },
	}
	function L.SetBackground(name)
		local t = BGS[name] or BGS.Default
		C.bg, C.side = t[1], t[2]
		win.BackgroundColor3 = t[1]
		side.BackgroundColor3 = t[2]
	end
	function L.ApplyRows()
		for _, tb in ipairs(L.Tabs) do
			for _, r in ipairs(tb.rows) do
				r.ib.Visible = Style.rowIcons
				if r.place then r.place() end
			end
		end
		sheen.Visible = Style.sheen
		for _, g in ipairs(L.cards) do g.st.Enabled = Style.outline ~= false end
	end
	function L.ResetPosition()
		win.Position = UDim2.fromScale(0.5, 0.5)
	end

	-- profile: plan pill under the title and the user card (Discord data when the loader handed it over)
	function L.SetProfile(p)
		if p.planLabel then
			planTag.Text = "[ " .. p.planLabel .. " ]"
			planTag.TextColor3 = p.planColor or C.accent
			L.PlanRainbow = p.rainbow and true or false
		end
		if p.name and p.name ~= "" then cardName.Text = p.name end
		if p.sub then cardSub.Text = p.sub end
		if p.subColor then cardSub.TextColor3 = p.subColor end
		if p.avatar then av.Image = p.avatar L.Card.fixed = true end
		local cd = L.Card
		if p.plate ~= nil then
			local has = type(p.plate) == "string" and p.plate ~= ""
			cd.plate.Image = has and p.plate or ""
			cd.plate.Visible, cd.shade.Visible = has, has
		end
		if p.deco ~= nil then
			local has = type(p.deco) == "string" and p.deco ~= ""
			cd.deco.Image = has and p.deco or ""
			cd.deco.Visible = has
		end
		if p.tag ~= nil then
			local has = type(p.tag) == "string" and p.tag ~= ""
			cd.tagText.Text = has and p.tag or ""
			cd.tag.Visible = has
		end
		if p.tagIcon ~= nil then
			local has = type(p.tagIcon) == "string" and p.tagIcon ~= ""
			cd.tagIcon.Image = has and p.tagIcon or ""
			cd.tagIcon.Visible = has
		end
		if p.tag ~= nil or p.tagIcon ~= nil then cd.layout() end
		if p.tagColor then cd.tagText.TextColor3 = p.tagColor end
	end
	RunService.Heartbeat:Connect(function()
		if L.PlanRainbow then planTag.TextColor3 = Color3.fromHSV((os.clock() * 0.3) % 1, 0.72, 1) end
	end)
	function L.SetFont(name)
		Style.family = FAMILIES[name] and name or "Gotham"
		L.Restyle(gui)
	end
	function L.SetTextAdd(n)
		Style.textAdd = n
		L.Restyle(gui)
		if L.relayout then L.relayout() end
	end
	function L.SetUIScale(p)
		L.UserScale = math.clamp(p, 60, 130) / 100
		fit()
	end
	local uiBlur
	function L.RefreshBlur()
		local want = L.BlurOn and shown and L.Revealed
		if want then
			if not uiBlur or not uiBlur.Parent then
				uiBlur = Instance.new("BlurEffect")
				uiBlur.Name, uiBlur.Size = "MoonHubUIBlur", 0
				pcall(function() uiBlur.Parent = Lighting end)
			end
			tw(uiBlur, 0.4, { Size = L.BlurAmt or 14 }, Enum.EasingStyle.Sine)
		elseif uiBlur then
			local b = uiBlur
			uiBlur = nil
			tw(b, 0.4, { Size = 0 }, Enum.EasingStyle.Sine)
			task.delay(0.5, function() pcall(function() b:Destroy() end) end)
		end
	end

	-- ---------------------------------------------------------------- loading screen (blur + rings + progress)
	function L.Loading(titleText)
		local ld = {}
		local blur = Instance.new("BlurEffect")
		blur.Name, blur.Size = "MoonHubBlurV2", 0
		pcall(function()
			for _, o in ipairs(Lighting:GetChildren()) do if o.Name == "MoonHubBlurV2" then o:Destroy() end end
			blur.Parent = Lighting
		end)
		L.Blur = blur
		local dim = New("Frame", { Name = "Dim", Size = UDim2.fromScale(1, 1), BackgroundColor3 = rgb(4, 2, 10), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 0, Active = false }, gui)
		local boxF = New("CanvasGroup", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(300, 250), BackgroundTransparency = 1, GroupTransparency = 1, ZIndex = 5 }, gui)
		local bs = New("UIScale", { Scale = 0.82 }, boxF)
		local glow = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(150, 72), Size = UDim2.fromOffset(120, 120), BackgroundColor3 = C.accent, BackgroundTransparency = 0.82, BorderSizePixel = 0 }, boxF)
		Corner(glow, 60)
		local r1 = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(150, 72), Size = UDim2.fromOffset(98, 98), BackgroundTransparency = 1 }, boxF)
		Corner(r1, 49)
		local s1 = New("UIStroke", { Color = C.white, Thickness = 3, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r1)
		local g1 = New("UIGradient", { Color = ColorSequence.new(C.accent, C.accent2), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.55, 0.85), NumberSequenceKeypoint.new(1, 1) }) }, s1)
		local r2 = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(150, 72), Size = UDim2.fromOffset(114, 114), BackgroundTransparency = 1 }, boxF)
		Corner(r2, 57)
		local s2 = New("UIStroke", { Color = C.white, Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, r2)
		local g2 = New("UIGradient", { Color = ColorSequence.new(C.accent2, C.accent), Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.5, 0.6), NumberSequenceKeypoint.new(1, 0.1) }) }, s2)
		local lg = New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(150, 72), Size = UDim2.fromOffset(66, 66), BackgroundColor3 = C.white, BorderSizePixel = 0 }, boxF)
		Corner(lg, 33)
		Grad(lg, C.accent, C.accent2, 45)
		local lgl = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1 }, lg)
		drawSymbol(lgl, "moon", C.white, 66)
		if logoImg.Visible then
			local li = New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = logoImg.Image, ScaleType = Enum.ScaleType.Crop }, lg)
			Corner(li, 33)
			lgl.Visible = false
		end
		local title = Text(boxF, titleText or "Moon Hub", 0, 142, 300, 28, 24, C.text, FB, Enum.TextXAlignment.Center)
		title.TextTransparency = 1
		local ver = Text(boxF, L.Version, 0, 168, 300, 14, 11, C.accent, FB, Enum.TextXAlignment.Center)
		ver.TextTransparency = 1
		local stat = Text(boxF, "Starting...", 0, 188, 300, 16, 12, C.dim, FM, Enum.TextXAlignment.Center)
		stat.TextTransparency = 1
		local rail = New("Frame", { Position = UDim2.fromOffset(50, 214), Size = UDim2.fromOffset(200, 5), BackgroundColor3 = C.off, BackgroundTransparency = 0.35, BorderSizePixel = 0 }, boxF)
		Corner(rail, 3)
		local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.white, BorderSizePixel = 0 }, rail)
		Corner(fill, 3)
		Grad(fill, C.accent, C.accent2, 0)
		local shine = New("Frame", { Size = UDim2.fromScale(0.25, 1), Position = UDim2.fromScale(-0.3, 0), BackgroundColor3 = C.white, BackgroundTransparency = 0.55, BorderSizePixel = 0, ZIndex = 2 }, fill)
		Corner(shine, 3)
		local pct = Text(boxF, "0%", 0, 226, 300, 14, 10, C.dim, FR, Enum.TextXAlignment.Center)
		pct.TextTransparency = 1

		local t0 = os.clock()
		local loop = RunService.Heartbeat:Connect(function()
			local t = os.clock() - t0
			g1.Rotation = (t * 330) % 360
			g2.Rotation = (-t * 170) % 360
			local s = 1 + math.sin(t * 2.6) * 0.07
			glow.Size = UDim2.fromOffset(120 * s, 120 * s)
			glow.BackgroundTransparency = 0.82 + math.sin(t * 2.6) * 0.06
			shine.Position = UDim2.fromScale((((t * 0.9) % 1.6) - 0.4) * 1.2 - 0.3, 0)
		end)

		tw(blur, 0.9, { Size = 22 }, Enum.EasingStyle.Sine)
		tw(dim, 0.9, { BackgroundTransparency = 0.5 }, Enum.EasingStyle.Sine)
		tw(boxF, 0.5, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
		tw(bs, 0.7, { Scale = 1 }, Enum.EasingStyle.Back)
		task.delay(0.35, function()
			tw(title, 0.5, { TextTransparency = 0 })
			tw(ver, 0.5, { TextTransparency = 0 })
			tw(stat, 0.5, { TextTransparency = 0 })
			tw(pct, 0.5, { TextTransparency = 0 })
		end)

		function ld.step(text, frac, hold)
			stat.Text = text
			tw(fill, 0.45, { Size = UDim2.fromScale(frac, 1) }, Enum.EasingStyle.Quad)
			pct.Text = math.floor(frac * 100 + 0.5) .. "%"
			task.wait(hold or 0.4)
		end
		function ld.finish()
			tw(boxF, 0.4, { GroupTransparency = 1 }, Enum.EasingStyle.Sine)
			tw(bs, 0.45, { Scale = 1.18 }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
			task.wait(0.42)
			loop:Disconnect()
			boxF:Destroy()
			if FL then
				tw(blur, 0.8, { Size = 0 }, Enum.EasingStyle.Sine)
				tw(dim, 0.8, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
				shown, L.Revealed = true, true
				task.delay(0.9, function()
					pcall(function() blur:Destroy() end)
					pcall(function() dim:Destroy() end)
				end)
				return
			end
			-- window reveal
			win.Visible = true
			win.GroupTransparency = 1
			local base = wscale.Scale
			wscale.Scale = base * 0.9
			tw(win, 0.55, { GroupTransparency = 0 }, Enum.EasingStyle.Sine)
			tw(wscale, 0.65, { Scale = base }, Enum.EasingStyle.Back)
			tw(blur, 0.8, { Size = 0 }, Enum.EasingStyle.Sine)
			tw(dim, 0.8, { BackgroundTransparency = 1 }, Enum.EasingStyle.Sine)
			shown, L.Revealed = true, true
			if L.RefreshBlur then L.RefreshBlur() end
			if L.First then select(L.First, true) end
			task.delay(0.9, function()
				pcall(function() blur:Destroy() end)
				pcall(function() dim:Destroy() end)
			end)
		end
		return ld
	end

	-- animated border
	local bt0 = os.clock()
	winStroke.Transparency = 0.35   -- static: the pulse ran a property change every frame

	return L
end)()

-- ============================================================================
--  MOON HUB MOBILE
-- ============================================================================
local DEFAULT_FOV, MAX_FOV = 70, 120
local closed = false

Lib.Flags.UIStyle = "New UI"
pcall(function() Lib.Gui.Name = "MoonHubMobile" end)

local function safe(label, fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then
		warn("[Moon Hub Mobile] " .. label .. ": " .. tostring(err))
		pcall(Lib.Notify, "Moon Hub", "Erro em " .. label, 4)
	end
	return ok
end

-- ---------------------------------------------------------------- FOV
local fov = { value = DEFAULT_FOV, active = false, original = nil, camera = nil, conn = nil }

local function applyFov()
	local cam = fov.camera
	if fov.active and cam and cam.FieldOfView ~= fov.value then
		cam.FieldOfView = fov.value
	end
end

local function bindCamera()
	if fov.conn then fov.conn:Disconnect() fov.conn = nil end
	fov.camera = WS.CurrentCamera
	if not fov.camera then return end
	fov.original = fov.original or fov.camera.FieldOfView
	-- reaplica se o jogo mudar o FOV
	fov.conn = _track(fov.camera:GetPropertyChangedSignal("FieldOfView"):Connect(applyFov))
	applyFov()
end

local function setFov(value)
	fov.value = math.clamp(value, DEFAULT_FOV, MAX_FOV)
	fov.active = true
	applyFov()
end

-- ---------------------------------------------------------------- visuais
local visuals = { on = false, folder = nil, players = {}, conns = {} }

local function clearPlayer(player)
	local data = visuals.players[player]
	if not data then return end
	for _, c in ipairs(data.conns) do c:Disconnect() end
	for _, o in ipairs(data.objects) do o:Destroy() end
	visuals.players[player] = nil
end

local function addCharacter(player, data, character)
	for _, o in ipairs(data.objects) do o:Destroy() end
	for _, c in ipairs(data.charConns) do c:Disconnect() end
	table.clear(data.objects)
	table.clear(data.charConns)

	task.spawn(function()
		local head = character:WaitForChild("Head", 10)
		if not head or not visuals.on or visuals.players[player] ~= data or player.Character ~= character then return end

		-- Occluded: só aparece o que a câmera realmente enxerga (nada através de paredes)
		local hl = Instance.new("Highlight")
		hl.Adornee = character
		hl.DepthMode = Enum.HighlightDepthMode.Occluded
		hl.FillColor = Lib.C.accent
		hl.FillTransparency = 0.7
		hl.OutlineColor = Color3.new(1, 1, 1)
		hl.Parent = visuals.folder

		local tag = Instance.new("BillboardGui")
		tag.Adornee = head
		tag.AlwaysOnTop = false
		tag.MaxDistance = 250
		tag.Size = UDim2.fromOffset(140, 22)
		tag.StudsOffset = Vector3.new(0, 2.2, 0)

		local name = Instance.new("TextLabel")
		name.BackgroundTransparency = 1
		name.Size = UDim2.fromScale(1, 1)
		name.Font = Enum.Font.GothamBold
		name.TextSize = 13
		name.TextColor3 = Color3.new(1, 1, 1)
		name.TextStrokeTransparency = 0.4
		name.Text = player.DisplayName
		name.Parent = tag
		tag.Parent = visuals.folder

		data.objects[1], data.objects[2] = hl, tag

		-- personagem invisível no jogo continua sem indicador
		local function refresh()
			local visible = head.Transparency < 0.95
			hl.Enabled, tag.Enabled = visible, visible
		end
		data.charConns[#data.charConns + 1] = _track(head:GetPropertyChangedSignal("Transparency"):Connect(refresh))
		refresh()
	end)
end

local function addPlayer(player)
	if player == LP or visuals.players[player] then return end
	local data = { conns = {}, charConns = {}, objects = {} }
	visuals.players[player] = data
	data.conns[1] = _track(player.CharacterAdded:Connect(function(ch) addCharacter(player, data, ch) end))
	data.conns[2] = _track(player.CharacterRemoving:Connect(function()
		for _, o in ipairs(data.objects) do o:Destroy() end
		table.clear(data.objects)
	end))
	if player.Character then addCharacter(player, data, player.Character) end
end

local function removePlayer(player)
	local data = visuals.players[player]
	if data then
		for _, c in ipairs(data.charConns) do c:Disconnect() end
	end
	clearPlayer(player)
end

local function disableVisuals()
	visuals.on = false
	for _, c in ipairs(visuals.conns) do c:Disconnect() end
	table.clear(visuals.conns)
	local list = {}
	for player in pairs(visuals.players) do list[#list + 1] = player end
	for _, player in ipairs(list) do removePlayer(player) end
	if visuals.folder then visuals.folder:Destroy() visuals.folder = nil end
end

local function enableVisuals()
	disableVisuals()
	visuals.on = true
	visuals.folder = Instance.new("Folder")
	visuals.folder.Name = "MoonHubMobile_Visuals"
	visuals.folder.Parent = Lib.Gui.Parent
	visuals.conns[1] = _track(Players.PlayerAdded:Connect(addPlayer))
	visuals.conns[2] = _track(Players.PlayerRemoving:Connect(removePlayer))
	for _, player in ipairs(Players:GetPlayers()) do addPlayer(player) end
end

-- ---------------------------------------------------------------- encerramento
local function cleanup()
	if closed then return end
	closed = true
	disableVisuals()
	fov.active = false
	if fov.camera and fov.original then fov.camera.FieldOfView = fov.original end
	for _, c in ipairs(connections) do c:Disconnect() end
	table.clear(connections)
	genv.MoonHubMobile = nil
end
Lib.OnClose = cleanup

genv.MoonHubMobile = {
	alive = function() return not closed and Lib.Gui ~= nil and Lib.Gui.Parent ~= nil end,
	show = function() Lib.SetShown(true) end,
	stop = function()
		cleanup()
		pcall(function() Lib.Blur:Destroy() end)
		pcall(function() Lib.Gui:Destroy() end)
	end,
}

-- ---------------------------------------------------------------- interface
local tab = Lib.AddTab("Main", Lib.Icons.eye, "Main")

-- aumenta a linha recém-criada para o toque (sem alterar a Lib)
local function lastRow(height)
	local rec = tab.rows[#tab.rows]
	rec.frame.Size = UDim2.new(1, 0, 0, height)
	return rec.frame
end

safe("CAMERA SETTINGS", function()
	tab:Section("CAMERA SETTINGS")

	local slider = tab:Slider("MobileFOV", "FOV", "Campo de visão da câmera", DEFAULT_FOV, MAX_FOV, DEFAULT_FOV, 1, setFov)
	local row = lastRow(68)
	for _, child in ipairs(row:GetChildren()) do
		if child:IsA("TextButton") and child.Size.Y.Offset == 24 then
			child.Position = UDim2.fromOffset(8, 19)
			child.Size = UDim2.new(1, -16, 0, 46)
			-- impede a página de rolar enquanto o dedo está no slider
			_track(child.InputBegan:Connect(function(i)
				if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
					tab.scroll.ScrollingEnabled = false
				end
			end))
		end
	end
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1 then
			tab.scroll.ScrollingEnabled = true
		end
	end)

	tab:Button("Restaurar FOV", "Volta para 70", function()
		slider.Set(DEFAULT_FOV, true)
		setFov(DEFAULT_FOV)
	end)
	lastRow(60)
end)

safe("PLAYER VISUALS", function()
	tab:Section("PLAYER VISUALS")

	-- o toggle sempre começa desligado
	Lib.Flags.MobileVisuals = false
	local toggle = tab:Toggle("MobileVisuals", "Indicadores", "Destaque e nome apenas de jogadores visíveis", false, function(on)
		safe("indicadores", on and enableVisuals or disableVisuals)
	end)

	-- a linha inteira vira área de toque
	local hit = Instance.new("TextButton")
	hit.BackgroundTransparency = 1
	hit.Text = ""
	hit.Size = UDim2.fromScale(1, 1)
	hit.ZIndex = 3
	hit.Parent = lastRow(60)
	hit.Activated:Connect(function() toggle.Set(not toggle.Get()) end)
end)

_track(WS:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera))
bindCamera()

-- exibição: mesma tela de carregamento do hub original
safe("exibir", function()
	local loading = Lib.Loading("Moon Hub")
	loading.step("Carregando interface...", 0.6, 0.2)
	loading.step("Pronto", 1, 0.2)
	loading.finish()
end)
