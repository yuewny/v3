local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")
local GuiService = game:GetService("GuiService")
local LocalPlayer = Players.LocalPlayer

local C3 = Color3.fromRGB
local Touch = UIS.TouchEnabled
local RH = 30
local AX, AY, AXY = Enum.AutomaticSize.X, Enum.AutomaticSize.Y, Enum.AutomaticSize.XY
local LEFT, CENTER, RIGHT = Enum.TextXAlignment.Left, Enum.TextXAlignment.Center, Enum.TextXAlignment.Right
local FONT = {
	Row = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.SemiBold),
	Strong = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.Bold),
	Head = Font.new("rbxasset://fonts/families/Montserrat.json", Enum.FontWeight.ExtraBold),
	UiHeavy = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.ExtraBold),
	Reg = Font.fromEnum(Enum.Font.BuilderSans),
	Med = Font.fromEnum(Enum.Font.BuilderSansMedium),
	Bold = Font.fromEnum(Enum.Font.BuilderSansBold),
	Heavy = Font.fromEnum(Enum.Font.GothamBlack),
	Mono = Font.fromEnum(Enum.Font.Code),
}

local genv = (getgenv and getgenv()) or _G
if genv.MXUI and type(genv.MXUI.Destroy) == "function" then
	pcall(function() genv.MXUI:Destroy() end)
end

local MX = {
	Version = "1.1.0",
	Flags = {},
	Options = {},
	Themes = {},
	ThemeOrder = {},
	ThemeName = "Mono",
	ThemeSweep = false,
	TextScale = 1,
	LogoId = 105865788976884,
	ConfigFolder = "MXUI",
	Glass = false,
	UserScale = 1,
	Scale = 1,
	NotifyEnabled = true,
	Windows = {},
	Binds = {},
	SavedColors = {},
	Icons = {},
	Dead = false,
}
genv.MXUI = MX

local Conns = {}
local function Conn(sig, fn)
	local c = sig:Connect(fn)
	Conns[#Conns + 1] = c
	return c
end

local function New(class, props, parent)
	local o = Instance.new(class)
	if props then
		for k, v in pairs(props) do o[k] = v end
	end
	if parent then o.Parent = parent end
	return o
end

local function TS(n) return math.floor(n * MX.TextScale + 0.5) end

local Active = setmetatable({}, { __mode = "k" })
local function Tween(o, props, t, style, dir)
	t = t or 0.12
	local st = Active[o]
	if not st then st = {} Active[o] = st end
	for k in pairs(props) do
		local old = st[k]
		if old then old:Cancel() end
	end
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	for k in pairs(props) do st[k] = tw end
	tw:Play()
	return tw
end

local function Lum(c) return 0.299 * c.R + 0.587 * c.G + 0.114 * c.B end

local function Snap(v, inc, min)
	if inc and inc > 0 then v = math.floor((v - (min or 0)) / inc + 0.5) * inc + (min or 0) end
	return tonumber(string.format("%.6f", v)) or v
end
local function Dec(inc)
	local d = tostring(inc or 1):match("%.(%d+)")
	return d and #d or 0
end
local function Fmt(v, inc) return string.format("%." .. Dec(inc) .. "f", v) end

local function Copy(text)
	local f = setclipboard or toclipboard or (syn and syn.write_clipboard)
	if f then return pcall(f, tostring(text)) end
	return false
end

local FS = {}
function FS.ok()
	return type(writefile) == "function" and type(readfile) == "function" and type(isfolder) == "function" and type(makefolder) == "function"
end
local function EnsureFolder(p)
	if not FS.ok() then return end
	local path = ""
	for seg in tostring(p):gmatch("[^/\\]+") do
		path = path == "" and seg or path .. "/" .. seg
		if not isfolder(path) then pcall(makefolder, path) end
	end
end

MX._pending = {}
MX._ignore = {}
setmetatable(MX.Options, {
	__newindex = function(t, k, v)
		rawset(t, k, v)
		local p = MX._pending[k]
		if p ~= nil and type(v) == "table" and v.Deserialize then
			MX._pending[k] = nil
			task.defer(function()
				if MX.Options[k] == v then pcall(v.Deserialize, v, p) end
			end)
		end
	end,
})

local Theme = {}
local Reg, GlassReg = {}, {}
MX.Theme = Theme

function MX._NormalizeTheme(d)
	local function ok(v) return typeof(v) == "Color3" end
	d = type(d) == "table" and d or {}
	if not ok(d.Window) then d.Window = ok(d.Panel) and d.Panel or (ok(d.Card) and d.Card or C3(14, 14, 18)) end
	if not ok(d.Panel) then d.Panel = d.Window end
	if not ok(d.Card) then d.Card = d.Panel end
	if not ok(d.Accent) then d.Accent = C3(236, 60, 84) end
	local light = Lum(d.Card) > 0.5
	if not ok(d.Text) then d.Text = light and C3(20, 22, 30) or C3(240, 240, 246) end
	if not ok(d.Side) then d.Side = d.Window:Lerp(C3(0, 0, 0), light and 0.05 or 0.3) end
	if not ok(d.Element) then d.Element = d.Card:Lerp(d.Text, 0.08) end
	if not ok(d.Hover) then d.Hover = d.Element:Lerp(d.Text, 0.1) end
	if not ok(d.Border) then d.Border = d.Card:Lerp(d.Text, light and 0.3 or 0.38) end
	if not ok(d.Sub) then d.Sub = d.Text:Lerp(d.Card, 0.45) end
	if not ok(d.Off) then d.Off = d.Element:Lerp(d.Text, 0.12) end
	if not ok(d.OnAccent) then d.OnAccent = Lum(d.Accent) > 0.62 and C3(20, 20, 24) or C3(255, 255, 255) end
	if not ok(d.Success) then d.Success = C3(86, 214, 140) end
	if not ok(d.Warning) then d.Warning = C3(245, 180, 66) end
	if not ok(d.Danger) then d.Danger = C3(236, 80, 90) end
	return d
end

function MX:AddThemes(t)
	local names = {}
	for name in pairs(t) do names[#names + 1] = name end
	table.sort(names)
	for _, name in ipairs(names) do
		local d = MX._NormalizeTheme(t[name])
		t[name] = d
		if not MX.Themes[name] then table.insert(MX.ThemeOrder, name) end
		MX.Themes[name] = d
	end
end

MX:AddThemes({
	Frosted = { Window = C3(22, 28, 28), Side = C3(28, 34, 34), Panel = C3(22, 28, 28), Card = C3(40, 44, 48), Element = C3(48, 52, 58), Hover = C3(64, 68, 77), Border = C3(84, 90, 98), Accent = C3(181, 140, 240), Text = C3(245, 245, 250), Sub = C3(168, 173, 183), Off = C3(78, 82, 92), OnAccent = C3(26, 18, 42), Success = C3(46, 204, 113) },
	["Obsidian"] = { Window = C3(14, 14, 18), Side = C3(9, 9, 12), Panel = C3(18, 18, 23), Card = C3(23, 23, 30), Element = C3(32, 32, 41), Hover = C3(44, 44, 57), Border = C3(58, 58, 72), Accent = C3(236, 60, 84), Text = C3(240, 240, 246), Sub = C3(150, 152, 170), Off = C3(52, 52, 64) },
	["Frost"] = { Window = C3(242, 243, 247), Side = C3(231, 233, 240), Panel = C3(247, 248, 251), Card = C3(255, 255, 255), Element = C3(238, 240, 246), Hover = C3(226, 229, 239), Border = C3(203, 207, 220), Accent = C3(220, 50, 75), Text = C3(20, 22, 30), Sub = C3(104, 110, 130), Off = C3(205, 209, 222) },
	["Violet"] = { Window = C3(14, 11, 20), Side = C3(9, 7, 14), Panel = C3(19, 15, 27), Card = C3(25, 20, 35), Element = C3(35, 28, 49), Hover = C3(48, 39, 67), Border = C3(72, 60, 96), Accent = C3(150, 96, 240), Text = C3(242, 238, 250), Sub = C3(156, 142, 180), Off = C3(58, 49, 78) },
	["Ocean"] = { Window = C3(10, 18, 26), Side = C3(7, 13, 19), Panel = C3(13, 23, 33), Card = C3(17, 30, 43), Element = C3(24, 41, 58), Hover = C3(33, 55, 77), Border = C3(52, 78, 104), Accent = C3(40, 190, 230), Text = C3(236, 244, 250), Sub = C3(130, 156, 178), Off = C3(40, 60, 82) },
	["Sunset"] = { Window = C3(22, 13, 14), Side = C3(15, 8, 9), Panel = C3(27, 16, 17), Card = C3(34, 21, 22), Element = C3(47, 30, 31), Hover = C3(63, 41, 42), Border = C3(92, 62, 62), Accent = C3(255, 128, 64), Text = C3(252, 242, 238), Sub = C3(186, 150, 142), Off = C3(70, 48, 48) },

	Rose = { Window = C3(28, 18, 22), Side = C3(22, 14, 18), Panel = C3(32, 21, 26), Card = C3(38, 25, 31), Element = C3(50, 33, 41), Hover = C3(64, 44, 54), Accent = C3(255, 120, 170), Text = C3(252, 238, 244), Sub = C3(176, 140, 154), Off = C3(82, 58, 70) },
	Crimson = { Window = C3(19, 19, 19), Side = C3(14, 14, 14), Panel = C3(17, 17, 17), Card = C3(13, 13, 13), Element = C3(27, 27, 27), Hover = C3(38, 38, 38), Accent = C3(255, 24, 24), Text = C3(240, 240, 240), Sub = C3(112, 112, 112), Off = C3(34, 34, 34) },
	Onyx = { Window = C3(10, 10, 10), Side = C3(5, 5, 5), Panel = C3(8, 8, 8), Card = C3(14, 14, 14), Element = C3(22, 22, 22), Hover = C3(34, 34, 34), Accent = C3(255, 255, 255), Text = C3(245, 245, 245), Sub = C3(140, 140, 140), Off = C3(42, 42, 42), OnAccent = C3(10, 10, 10) },
	Dark = { Window = C3(24, 24, 26), Side = C3(19, 19, 21), Panel = C3(28, 28, 31), Card = C3(33, 33, 37), Element = C3(42, 42, 47), Hover = C3(54, 54, 60), Accent = C3(96, 205, 255), Text = C3(240, 240, 244), Sub = C3(140, 142, 152), Off = C3(70, 70, 80) },
	Darker = { Window = C3(12, 12, 14), Side = C3(8, 8, 10), Panel = C3(15, 15, 18), Card = C3(20, 20, 24), Element = C3(28, 28, 33), Hover = C3(38, 38, 44), Accent = C3(96, 205, 255), Text = C3(240, 240, 244), Sub = C3(130, 132, 144), Off = C3(48, 48, 58) },
	Light = { Window = C3(243, 243, 246), Side = C3(234, 234, 239), Panel = C3(247, 247, 250), Card = C3(255, 255, 255), Element = C3(240, 240, 244), Hover = C3(228, 228, 234), Accent = C3(0, 120, 212), Text = C3(24, 24, 28), Sub = C3(100, 102, 112), Off = C3(205, 205, 214) },
	Aqua = { Window = C3(14, 24, 26), Side = C3(11, 19, 21), Panel = C3(16, 28, 31), Card = C3(20, 35, 39), Element = C3(26, 46, 50), Hover = C3(34, 60, 65), Accent = C3(60, 220, 200), Text = C3(232, 250, 248), Sub = C3(120, 160, 158), Off = C3(44, 74, 78) },
	Lagoon = { Window = C3(8, 20, 30), Side = C3(5, 15, 23), Panel = C3(10, 25, 37), Card = C3(13, 31, 45), Element = C3(19, 43, 61), Hover = C3(27, 58, 80), Accent = C3(34, 230, 222), Text = C3(225, 248, 252), Sub = C3(110, 160, 175), Off = C3(30, 60, 78), OnAccent = C3(4, 24, 30) },
	Amethyst = { Window = C3(22, 18, 30), Side = C3(17, 14, 24), Panel = C3(25, 20, 36), Card = C3(30, 25, 43), Element = C3(40, 33, 57), Hover = C3(52, 44, 73), Accent = C3(176, 120, 255), Text = C3(242, 238, 252), Sub = C3(150, 140, 176), Off = C3(62, 52, 88) },
	Emerald = { Window = C3(14, 24, 19), Side = C3(10, 18, 14), Panel = C3(17, 29, 23), Card = C3(21, 36, 28), Element = C3(28, 47, 37), Hover = C3(37, 62, 49), Accent = C3(52, 211, 153), Text = C3(232, 250, 242), Sub = C3(122, 163, 145), Off = C3(40, 66, 54) },
	Toxic = { Window = C3(12, 18, 10), Side = C3(8, 13, 7), Panel = C3(14, 21, 12), Card = C3(18, 27, 15), Element = C3(25, 38, 21), Hover = C3(34, 52, 29), Accent = C3(166, 255, 0), Text = C3(236, 250, 225), Sub = C3(130, 160, 110), Off = C3(38, 58, 32), OnAccent = C3(10, 18, 0) },
	Noir = { Window = C3(10, 8, 9), Side = C3(5, 4, 5), Panel = C3(8, 6, 7), Card = C3(14, 10, 12), Element = C3(23, 17, 20), Hover = C3(36, 26, 31), Accent = C3(255, 92, 150), Text = C3(250, 240, 245), Sub = C3(150, 125, 136), Off = C3(44, 32, 38) },
	["Mono"] = { Window = C3(22, 22, 22), Side = C3(21, 20, 20), Panel = C3(22, 22, 22), Card = C3(30, 30, 30), Element = C3(44, 44, 44), Hover = C3(58, 58, 58), Border = C3(64, 64, 64), Accent = C3(220, 219, 224), Text = C3(246, 246, 246), Sub = C3(150, 150, 152), Off = C3(62, 62, 62), OnAccent = C3(24, 24, 26), Success = C3(120, 224, 130) },
})
do
	local order = { "Mono", "Frosted", "Obsidian", "Frost", "Violet", "Ocean", "Sunset", "Rose", "Crimson", "Onyx", "Dark", "Darker", "Light", "Aqua", "Lagoon", "Amethyst", "Toxic", "Noir" }
	table.insert(order, "Emerald")
	MX.ThemeOrder = order
	for k, v in pairs(MX.Themes["Mono"]) do Theme[k] = v end
end

local Gui
local function ProtectParent(g)
	if gethui then
		local ok = pcall(function() g.Parent = gethui() end)
		if ok and g.Parent then return end
	end
	if syn and syn.protect_gui then pcall(syn.protect_gui, g) end
	local ok = pcall(function() g.Parent = CoreGui end)
	if not ok or not g.Parent then g.Parent = LocalPlayer:WaitForChild("PlayerGui") end
end

Gui = New("ScreenGui", {
	Name = "MX_" .. HttpService:GenerateGUID(false):sub(1, 8),
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	DisplayOrder = 1000,
	IgnoreGuiInset = true,
})
pcall(function() Gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
ProtectParent(Gui)
MX.Gui = Gui

local function Layer(z, name)
	return New("Frame", { Name = name, BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = z }, Gui)
end
local WinLayer, FloatLayer, Overlay = Layer(1, "Windows"), Layer(5, "Floating"), Layer(40, "Overlay")
Overlay.Visible = false
Overlay.Active = true

local ScaleObjs = {}
local function Scaled(o)
	local u = New("UIScale", { Scale = MX.Scale }, o)
	ScaleObjs[#ScaleObjs + 1] = u
	return u
end
function MX:_ApplyScale(s)
	MX.Scale = s
	for i = #ScaleObjs, 1, -1 do
		local u = ScaleObjs[i]
		if u.Parent then u.Scale = s else table.remove(ScaleObjs, i) end
	end
end

local PruneAt = 600
local function Bind(o, map)
	for p, t in pairs(map) do
		o[p] = Theme[t]
		Reg[#Reg + 1] = { o = o, p = p, t = t }
	end
	if #Reg > PruneAt then
		local w = 0
		for i = 1, #Reg do
			local e = Reg[i]
			if e.o:IsDescendantOf(Gui) then
				w += 1
				Reg[w] = e
			end
		end
		for i = #Reg, w + 1, -1 do Reg[i] = nil end
		PruneAt = math.max(600, w * 2)
	end
end
MX.GlassLevel = 0.4
local function GlassAlpha(a)
	return a >= 1 and 1 or math.clamp(a * MX.GlassLevel, 0, 0.92)
end
local function GlassOn(o, a)
	GlassReg[#GlassReg + 1] = { o = o, a = a }
	if MX.Glass then o.BackgroundTransparency = GlassAlpha(a) end
end

local function Box(parent, props, tok, rad, stroke)
	props = props or {}
	props.BorderSizePixel = 0
	if tok == nil and props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	local f = New("Frame", props, parent)
	if tok then Bind(f, { BackgroundColor3 = tok }) end
	if rad then New("UICorner", { CornerRadius = UDim.new(0, rad) }, f) end
	local st
	if stroke then
		st = New("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, f)
		Bind(st, { Color = stroke })
	end
	return f, st
end

MX.Lang = { Current = "English", List = { "English", "Indonesia" }, Dict = {}, Codes = { English = "en", Indonesia = "id" }, Listeners = {} }
local TrReg, TrKeys, TrPrune, TrQueued = {}, {}, 500, false
function MX:T(key)
	local d = MX.Lang.Dict[MX.Lang.Current]
	local v = d and d[key]
	return v or key
end
local function Tr(o, key, prop)
	local e = { o = o, p = prop or "Text", k = key }
	TrReg[#TrReg + 1] = e
	if key ~= "" then TrKeys[key] = true end
	o[e.p] = MX:T(key)
	if #TrReg > TrPrune then
		local w = 0
		for i = 1, #TrReg do
			local x = TrReg[i]
			if x.o.Parent and x.o:IsDescendantOf(Gui) then
				w += 1
				TrReg[w] = x
			end
		end
		for i = #TrReg, w + 1, -1 do TrReg[i] = nil end
		TrPrune = math.max(500, w * 2)
	end
	if MX.Lang.Current ~= "English" and key ~= "" and not TrQueued then
		local d = MX.Lang.Dict[MX.Lang.Current]
		if not (d and d[key]) then
			TrQueued = true
			task.delay(1.2, function()
				TrQueued = false
				MX:_TranslateMissing(MX.Lang.Current)
			end)
		end
	end
	return e
end
local function TrSet(e, key)
	e.k = key
	if key ~= "" then TrKeys[key] = true end
	e.o[e.p] = MX:T(key)
end

local function Lbl(parent, props, tok)
	props = props or {}
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	if props.FontFace == nil then props.FontFace = FONT.Med end
	props.TextSize = TS(props.TextSize or 14)
	if props.TextXAlignment == nil then props.TextXAlignment = LEFT end
	if props.Text == nil then props.Text = "" end
	local tr = props.Tr
	props.Tr = nil
	local l = New("TextLabel", props, parent)
	if tok ~= false then Bind(l, { TextColor3 = tok or "Text" }) end
	if tr then return l, Tr(l, props.Text) end
	return l
end

local function Upper(label)
	local function apply()
		local text = label.Text:upper()
		if label.Text ~= text then label.Text = text end
	end
	label:GetPropertyChangedSignal("Text"):Connect(apply)
	apply()
end

local function Hit(parent, z)
	return New("TextButton", { BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1), ZIndex = z or 2 }, parent)
end

local function List(parent, pad, dir, ha, va)
	return New("UIListLayout", {
		Padding = UDim.new(0, pad or 0),
		FillDirection = dir or Enum.FillDirection.Vertical,
		HorizontalAlignment = ha or Enum.HorizontalAlignment.Left,
		VerticalAlignment = va or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, parent)
end

local function Pad(parent, t, r, b, l)
	return New("UIPadding", { PaddingTop = UDim.new(0, t or 0), PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0), PaddingLeft = UDim.new(0, l or 0) }, parent)
end

local function Hover(btn, target, normal, over)
	local ps
	local function tint(on, duration)
		if normal then
			Tween(target, { BackgroundColor3 = Theme[on and over or normal] }, duration)
		else
			Tween(target, { BackgroundColor3 = Theme[over], BackgroundTransparency = on and 0.5 or 1 }, duration)
		end
	end
	local function press(on)
		if not target.Parent then return end
		if not ps then ps = target:FindFirstChild("_ps") or New("UIScale", { Name = "_ps" }, target) end
		if on and (not normal or target.AbsoluteSize.X >= 240) then return end
		Tween(ps, { Scale = on and 0.93 or 1 }, on and 0.07 or 0.14)
		if on then
			task.delay(0.9, function()
				if ps and ps.Parent and ps.Scale ~= 1 then Tween(ps, { Scale = 1 }, 0.14) end
			end)
		end
	end
	btn.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.Touch then tint(true, 0.08) end
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then press(true) end
	end)
	btn.InputEnded:Connect(function(i)
		local t = i.UserInputType
		if t == Enum.UserInputType.Touch then tint(false, 0.16) end
		if t == Enum.UserInputType.Touch or t == Enum.UserInputType.MouseButton1 then press(false) end
	end)
	btn.MouseEnter:Connect(function() tint(true, 0.1) end)
	btn.MouseLeave:Connect(function()
		tint(false, 0.14)
		press(false)
	end)
end

function MX:ScrollLock(on)
	for _, w in ipairs(MX.Windows) do
		for _, p in ipairs(w.Pages or {}) do
			if p.Parent then p.ScrollingEnabled = not on end
		end
	end
end

local PtrD = GuiService:GetGuiInset()
local function Inset() return GuiService:GetGuiInset() end
local function GuiPos(i)
	return Vector2.new(i.Position.X, i.Position.Y) + PtrD
end
Conn(UIS.InputChanged, function(i)
	if i.UserInputType == Enum.UserInputType.MouseMovement then
		PtrD = UIS:GetMouseLocation() - Vector2.new(i.Position.X, i.Position.Y)
	end
end)

MX._Suppress = setmetatable({}, { __mode = "k" })

local function Tap(hit, fn)
	local act, sp, sf, sc0, peak, mv
	local last = -1
	local function reset()
		if mv then
			mv:Disconnect()
			mv = nil
		end
		act, sp, sf, sc0, peak = nil, nil, nil, nil, nil
	end
	hit.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		if mv then mv:Disconnect() end
		act = i
		peak = 0
		sp = Vector2.new(i.Position.X, i.Position.Y)
		sf = hit.Parent
		while sf and not sf:IsA("ScrollingFrame") do sf = sf.Parent end
		sc0 = sf and sf.CanvasPosition or nil
		mv = UIS.InputChanged:Connect(function(c)
			if not act then return end
			if c == act or (act.UserInputType == Enum.UserInputType.MouseButton1 and c.UserInputType == Enum.UserInputType.MouseMovement) then
				local d = (Vector2.new(c.Position.X, c.Position.Y) - sp).Magnitude
				if d > peak then peak = d end
			end
		end)
	end)
	hit.InputEnded:Connect(function(i)
		if i ~= act then return end
		local d = (Vector2.new(i.Position.X, i.Position.Y) - sp).Magnitude
		if d > peak then peak = d end
		if mv then
			mv:Disconnect()
			mv = nil
		end
	end)
	hit.Activated:Connect(function()
		local lim = act and act.UserInputType == Enum.UserInputType.Touch and 14 or 8
		local blocked = (sf ~= nil and sc0 ~= nil and (sf.CanvasPosition - sc0).Magnitude > 4) or (peak ~= nil and peak > lim)
		reset()
		if MX._Suppress[hit] then
			MX._Suppress[hit] = nil
			return
		end
		if blocked then return end
		local n = os.clock()
		if n - last < 0.08 then return end
		last = n
		fn()
	end)
end

local function Drag(handle, o)
	handle.InputBegan:Connect(function(input)
		local t = input.UserInputType
		if t ~= Enum.UserInputType.MouseButton1 and t ~= Enum.UserInputType.Touch then return end
		do
			local ins = Inset()
			if ins.Y > 0 then
				local p = Vector2.new(input.Position.X, input.Position.Y)
				local ap, as = handle.AbsolutePosition, handle.AbsoluteSize
				local function inside(v) return v.X >= ap.X and v.X <= ap.X + as.X and v.Y >= ap.Y and v.Y <= ap.Y + as.Y end
				local a, b = inside(p), inside(p + ins)
				if a and not b then PtrD = Vector2.zero elseif b and not a then PtrD = ins end
			end
		end
		if o.Begin and o.Begin(input) == false then return end
		local originG = GuiPos(input)
		if o.Lock then MX:ScrollLock(true) end
		local cm, ce
		local function stop()
			if cm then cm:Disconnect() cm = nil end
			if ce then ce:Disconnect() ce = nil end
			if o.Lock then MX:ScrollLock(false) end
			if o.End then o.End() end
		end
		cm = UIS.InputChanged:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseMovement or i == input then
				o.Move(GuiPos(i), originG)
			end
		end)
		ce = UIS.InputEnded:Connect(function(i)
			if i == input or (t == Enum.UserInputType.MouseButton1 and i.UserInputType == t) then stop() end
		end)
		o.Move(originG, originG)
	end)
end

local IconLib = (function()
return {
	assets = {
		["lucide-accessibility"] = "rbxassetid://10709751939",
		["lucide-activity"] = "rbxassetid://10709752035",
		["lucide-air-vent"] = "rbxassetid://10709752131",
		["lucide-airplay"] = "rbxassetid://10709752254",
		["lucide-alarm-check"] = "rbxassetid://10709752405",
		["lucide-alarm-clock"] = "rbxassetid://10709752630",
		["lucide-alarm-clock-off"] = "rbxassetid://10709752508",
		["lucide-alarm-minus"] = "rbxassetid://10709752732",
		["lucide-alarm-plus"] = "rbxassetid://10709752825",
		["lucide-album"] = "rbxassetid://10709752906",
		["lucide-alert-circle"] = "rbxassetid://10709752996",
		["lucide-alert-octagon"] = "rbxassetid://10709753064",
		["lucide-alert-triangle"] = "rbxassetid://10709753149",
		["lucide-align-center"] = "rbxassetid://10709753570",
		["lucide-align-center-horizontal"] = "rbxassetid://10709753272",
		["lucide-align-center-vertical"] = "rbxassetid://10709753421",
		["lucide-align-end-horizontal"] = "rbxassetid://10709753692",
		["lucide-align-end-vertical"] = "rbxassetid://10709753808",
		["lucide-align-horizontal-distribute-center"] = "rbxassetid://10747779791",
		["lucide-align-horizontal-distribute-end"] = "rbxassetid://10747784534",
		["lucide-align-horizontal-distribute-start"] = "rbxassetid://10709754118",
		["lucide-align-horizontal-justify-center"] = "rbxassetid://10709754204",
		["lucide-align-horizontal-justify-end"] = "rbxassetid://10709754317",
		["lucide-align-horizontal-justify-start"] = "rbxassetid://10709754436",
		["lucide-align-horizontal-space-around"] = "rbxassetid://10709754590",
		["lucide-align-horizontal-space-between"] = "rbxassetid://10709754749",
		["lucide-align-justify"] = "rbxassetid://10709759610",
		["lucide-align-left"] = "rbxassetid://10709759764",
		["lucide-align-right"] = "rbxassetid://10709759895",
		["lucide-align-start-horizontal"] = "rbxassetid://10709760051",
		["lucide-align-start-vertical"] = "rbxassetid://10709760244",
		["lucide-align-vertical-distribute-center"] = "rbxassetid://10709760351",
		["lucide-align-vertical-distribute-end"] = "rbxassetid://10709760434",
		["lucide-align-vertical-distribute-start"] = "rbxassetid://10709760612",
		["lucide-align-vertical-justify-center"] = "rbxassetid://10709760814",
		["lucide-align-vertical-justify-end"] = "rbxassetid://10709761003",
		["lucide-align-vertical-justify-start"] = "rbxassetid://10709761176",
		["lucide-align-vertical-space-around"] = "rbxassetid://10709761324",
		["lucide-align-vertical-space-between"] = "rbxassetid://10709761434",
		["lucide-anchor"] = "rbxassetid://10709761530",
		["lucide-angry"] = "rbxassetid://10709761629",
		["lucide-annoyed"] = "rbxassetid://10709761722",
		["lucide-aperture"] = "rbxassetid://10709761813",
		["lucide-apple"] = "rbxassetid://10709761889",
		["lucide-archive"] = "rbxassetid://10709762233",
		["lucide-archive-restore"] = "rbxassetid://10709762058",
		["lucide-armchair"] = "rbxassetid://10709762327",
		["lucide-arrow-big-down"] = "rbxassetid://10747796644",
		["lucide-arrow-big-left"] = "rbxassetid://10709762574",
		["lucide-arrow-big-right"] = "rbxassetid://10709762727",
		["lucide-arrow-big-up"] = "rbxassetid://10709762879",
		["lucide-arrow-down"] = "rbxassetid://10709767827",
		["lucide-arrow-down-circle"] = "rbxassetid://10709763034",
		["lucide-arrow-down-left"] = "rbxassetid://10709767656",
		["lucide-arrow-down-right"] = "rbxassetid://10709767750",
		["lucide-arrow-left"] = "rbxassetid://10709768114",
		["lucide-arrow-left-circle"] = "rbxassetid://10709767936",
		["lucide-arrow-left-right"] = "rbxassetid://10709768019",
		["lucide-arrow-right"] = "rbxassetid://10709768347",
		["lucide-arrow-right-circle"] = "rbxassetid://10709768226",
		["lucide-arrow-up"] = "rbxassetid://10709768939",
		["lucide-arrow-up-circle"] = "rbxassetid://10709768432",
		["lucide-arrow-up-down"] = "rbxassetid://10709768538",
		["lucide-arrow-up-left"] = "rbxassetid://10709768661",
		["lucide-arrow-up-right"] = "rbxassetid://10709768787",
		["lucide-asterisk"] = "rbxassetid://10709769095",
		["lucide-at-sign"] = "rbxassetid://10709769286",
		["lucide-award"] = "rbxassetid://10709769406",
		["lucide-axe"] = "rbxassetid://10709769508",
		["lucide-axis-3d"] = "rbxassetid://10709769598",
		["lucide-baby"] = "rbxassetid://10709769732",
		["lucide-backpack"] = "rbxassetid://10709769841",
		["lucide-baggage-claim"] = "rbxassetid://10709769935",
		["lucide-banana"] = "rbxassetid://10709770005",
		["lucide-banknote"] = "rbxassetid://10709770178",
		["lucide-bar-chart"] = "rbxassetid://10709773755",
		["lucide-bar-chart-2"] = "rbxassetid://10709770317",
		["lucide-bar-chart-3"] = "rbxassetid://10709770431",
		["lucide-bar-chart-4"] = "rbxassetid://10709770560",
		["lucide-bar-chart-horizontal"] = "rbxassetid://10709773669",
		["lucide-barcode"] = "rbxassetid://10747360675",
		["lucide-baseline"] = "rbxassetid://10709773863",
		["lucide-bath"] = "rbxassetid://10709773963",
		["lucide-battery"] = "rbxassetid://10709774640",
		["lucide-battery-charging"] = "rbxassetid://10709774068",
		["lucide-battery-full"] = "rbxassetid://10709774206",
		["lucide-battery-low"] = "rbxassetid://10709774370",
		["lucide-battery-medium"] = "rbxassetid://10709774513",
		["lucide-beaker"] = "rbxassetid://10709774756",
		["lucide-bed"] = "rbxassetid://10709775036",
		["lucide-bed-double"] = "rbxassetid://10709774864",
		["lucide-bed-single"] = "rbxassetid://10709774968",
		["lucide-beer"] = "rbxassetid://10709775167",
		["lucide-bell"] = "rbxassetid://10709775704",
		["lucide-bell-minus"] = "rbxassetid://10709775241",
		["lucide-bell-off"] = "rbxassetid://10709775320",
		["lucide-bell-plus"] = "rbxassetid://10709775448",
		["lucide-bell-ring"] = "rbxassetid://10709775560",
		["lucide-bike"] = "rbxassetid://10709775894",
		["lucide-binary"] = "rbxassetid://10709776050",
		["lucide-bitcoin"] = "rbxassetid://10709776126",
		["lucide-bluetooth"] = "rbxassetid://10709776655",
		["lucide-bluetooth-connected"] = "rbxassetid://10709776240",
		["lucide-bluetooth-off"] = "rbxassetid://10709776344",
		["lucide-bluetooth-searching"] = "rbxassetid://10709776501",
		["lucide-bold"] = "rbxassetid://10747813908",
		["lucide-bomb"] = "rbxassetid://10709781460",
		["lucide-bone"] = "rbxassetid://10709781605",
		["lucide-book"] = "rbxassetid://10709781824",
		["lucide-book-open"] = "rbxassetid://10709781717",
		["lucide-bookmark"] = "rbxassetid://10709782154",
		["lucide-bookmark-minus"] = "rbxassetid://10709781919",
		["lucide-bookmark-plus"] = "rbxassetid://10709782044",
		["lucide-bot"] = "rbxassetid://10709782230",
		["lucide-box"] = "rbxassetid://10709782497",
		["lucide-box-select"] = "rbxassetid://10709782342",
		["lucide-boxes"] = "rbxassetid://10709782582",
		["lucide-briefcase"] = "rbxassetid://10709782662",
		["lucide-brush"] = "rbxassetid://10709782758",
		["lucide-bug"] = "rbxassetid://10709782845",
		["lucide-building"] = "rbxassetid://10709783051",
		["lucide-building-2"] = "rbxassetid://10709782939",
		["lucide-bus"] = "rbxassetid://10709783137",
		["lucide-cake"] = "rbxassetid://10709783217",
		["lucide-calculator"] = "rbxassetid://10709783311",
		["lucide-calendar"] = "rbxassetid://10709789505",
		["lucide-calendar-check"] = "rbxassetid://10709783474",
		["lucide-calendar-check-2"] = "rbxassetid://10709783392",
		["lucide-calendar-clock"] = "rbxassetid://10709783577",
		["lucide-calendar-days"] = "rbxassetid://10709783673",
		["lucide-calendar-heart"] = "rbxassetid://10709783835",
		["lucide-calendar-minus"] = "rbxassetid://10709783959",
		["lucide-calendar-off"] = "rbxassetid://10709788784",
		["lucide-calendar-plus"] = "rbxassetid://10709788937",
		["lucide-calendar-range"] = "rbxassetid://10709789053",
		["lucide-calendar-search"] = "rbxassetid://10709789200",
		["lucide-calendar-x"] = "rbxassetid://10709789407",
		["lucide-calendar-x-2"] = "rbxassetid://10709789329",
		["lucide-camera"] = "rbxassetid://10709789686",
		["lucide-camera-off"] = "rbxassetid://10747822677",
		["lucide-car"] = "rbxassetid://10709789810",
		["lucide-carrot"] = "rbxassetid://10709789960",
		["lucide-cast"] = "rbxassetid://10709790097",
		["lucide-charge"] = "rbxassetid://10709790202",
		["lucide-check"] = "rbxassetid://10709790644",
		["lucide-check-circle"] = "rbxassetid://10709790387",
		["lucide-check-circle-2"] = "rbxassetid://10709790298",
		["lucide-check-square"] = "rbxassetid://10709790537",
		["lucide-chef-hat"] = "rbxassetid://10709790757",
		["lucide-cherry"] = "rbxassetid://10709790875",
		["lucide-chevron-down"] = "rbxassetid://10709790948",
		["lucide-chevron-first"] = "rbxassetid://10709791015",
		["lucide-chevron-last"] = "rbxassetid://10709791130",
		["lucide-chevron-left"] = "rbxassetid://10709791281",
		["lucide-chevron-right"] = "rbxassetid://10709791437",
		["lucide-chevron-up"] = "rbxassetid://10709791523",
		["lucide-chevrons-down"] = "rbxassetid://10709796864",
		["lucide-chevrons-down-up"] = "rbxassetid://10709791632",
		["lucide-chevrons-left"] = "rbxassetid://10709797151",
		["lucide-chevrons-left-right"] = "rbxassetid://10709797006",
		["lucide-chevrons-right"] = "rbxassetid://10709797382",
		["lucide-chevrons-right-left"] = "rbxassetid://10709797274",
		["lucide-chevrons-up"] = "rbxassetid://10709797622",
		["lucide-chevrons-up-down"] = "rbxassetid://10709797508",
		["lucide-chrome"] = "rbxassetid://10709797725",
		["lucide-circle"] = "rbxassetid://10709798174",
		["lucide-circle-dot"] = "rbxassetid://10709797837",
		["lucide-circle-ellipsis"] = "rbxassetid://10709797985",
		["lucide-circle-slashed"] = "rbxassetid://10709798100",
		["lucide-citrus"] = "rbxassetid://10709798276",
		["lucide-clapperboard"] = "rbxassetid://10709798350",
		["lucide-clipboard"] = "rbxassetid://10709799288",
		["lucide-clipboard-check"] = "rbxassetid://10709798443",
		["lucide-clipboard-copy"] = "rbxassetid://10709798574",
		["lucide-clipboard-edit"] = "rbxassetid://10709798682",
		["lucide-clipboard-list"] = "rbxassetid://10709798792",
		["lucide-clipboard-signature"] = "rbxassetid://10709798890",
		["lucide-clipboard-type"] = "rbxassetid://10709798999",
		["lucide-clipboard-x"] = "rbxassetid://10709799124",
		["lucide-clock"] = "rbxassetid://10709805144",
		["lucide-clock-1"] = "rbxassetid://10709799535",
		["lucide-clock-10"] = "rbxassetid://10709799718",
		["lucide-clock-11"] = "rbxassetid://10709799818",
		["lucide-clock-12"] = "rbxassetid://10709799962",
		["lucide-clock-2"] = "rbxassetid://10709803876",
		["lucide-clock-3"] = "rbxassetid://10709803989",
		["lucide-clock-4"] = "rbxassetid://10709804164",
		["lucide-clock-5"] = "rbxassetid://10709804291",
		["lucide-clock-6"] = "rbxassetid://10709804435",
		["lucide-clock-7"] = "rbxassetid://10709804599",
		["lucide-clock-8"] = "rbxassetid://10709804784",
		["lucide-clock-9"] = "rbxassetid://10709804996",
		["lucide-cloud"] = "rbxassetid://10709806740",
		["lucide-cloud-cog"] = "rbxassetid://10709805262",
		["lucide-cloud-drizzle"] = "rbxassetid://10709805371",
		["lucide-cloud-fog"] = "rbxassetid://10709805477",
		["lucide-cloud-hail"] = "rbxassetid://10709805596",
		["lucide-cloud-lightning"] = "rbxassetid://10709805727",
		["lucide-cloud-moon"] = "rbxassetid://10709805942",
		["lucide-cloud-moon-rain"] = "rbxassetid://10709805838",
		["lucide-cloud-off"] = "rbxassetid://10709806060",
		["lucide-cloud-rain"] = "rbxassetid://10709806277",
		["lucide-cloud-rain-wind"] = "rbxassetid://10709806166",
		["lucide-cloud-snow"] = "rbxassetid://10709806374",
		["lucide-cloud-sun"] = "rbxassetid://10709806631",
		["lucide-cloud-sun-rain"] = "rbxassetid://10709806475",
		["lucide-cloudy"] = "rbxassetid://10709806859",
		["lucide-clover"] = "rbxassetid://10709806995",
		["lucide-code"] = "rbxassetid://10709810463",
		["lucide-code-2"] = "rbxassetid://10709807111",
		["lucide-codepen"] = "rbxassetid://10709810534",
		["lucide-codesandbox"] = "rbxassetid://10709810676",
		["lucide-coffee"] = "rbxassetid://10709810814",
		["lucide-cog"] = "rbxassetid://10709810948",
		["lucide-coins"] = "rbxassetid://10709811110",
		["lucide-columns"] = "rbxassetid://10709811261",
		["lucide-command"] = "rbxassetid://10709811365",
		["lucide-compass"] = "rbxassetid://10709811445",
		["lucide-component"] = "rbxassetid://10709811595",
		["lucide-concierge-bell"] = "rbxassetid://10709811706",
		["lucide-connection"] = "rbxassetid://10747361219",
		["lucide-contact"] = "rbxassetid://10709811834",
		["lucide-contrast"] = "rbxassetid://10709811939",
		["lucide-cookie"] = "rbxassetid://10709812067",
		["lucide-copy"] = "rbxassetid://10709812159",
		["lucide-copyleft"] = "rbxassetid://10709812251",
		["lucide-copyright"] = "rbxassetid://10709812311",
		["lucide-corner-down-left"] = "rbxassetid://10709812396",
		["lucide-corner-down-right"] = "rbxassetid://10709812485",
		["lucide-corner-left-down"] = "rbxassetid://10709812632",
		["lucide-corner-left-up"] = "rbxassetid://10709812784",
		["lucide-corner-right-down"] = "rbxassetid://10709812939",
		["lucide-corner-right-up"] = "rbxassetid://10709813094",
		["lucide-corner-up-left"] = "rbxassetid://10709813185",
		["lucide-corner-up-right"] = "rbxassetid://10709813281",
		["lucide-cpu"] = "rbxassetid://10709813383",
		["lucide-croissant"] = "rbxassetid://10709818125",
		["lucide-crop"] = "rbxassetid://10709818245",
		["lucide-cross"] = "rbxassetid://10709818399",
		["lucide-crosshair"] = "rbxassetid://10709818534",
		["lucide-crown"] = "rbxassetid://10709818626",
		["lucide-cup-soda"] = "rbxassetid://10709818763",
		["lucide-curly-braces"] = "rbxassetid://10709818847",
		["lucide-currency"] = "rbxassetid://10709818931",
		["lucide-database"] = "rbxassetid://10709818996",
		["lucide-delete"] = "rbxassetid://10709819059",
		["lucide-diamond"] = "rbxassetid://10709819149",
		["lucide-dice-1"] = "rbxassetid://10709819266",
		["lucide-dice-2"] = "rbxassetid://10709819361",
		["lucide-dice-3"] = "rbxassetid://10709819508",
		["lucide-dice-4"] = "rbxassetid://10709819670",
		["lucide-dice-5"] = "rbxassetid://10709819801",
		["lucide-dice-6"] = "rbxassetid://10709819896",
		["lucide-dices"] = "rbxassetid://10723343321",
		["lucide-diff"] = "rbxassetid://10723343416",
		["lucide-disc"] = "rbxassetid://10723343537",
		["lucide-divide"] = "rbxassetid://10723343805",
		["lucide-divide-circle"] = "rbxassetid://10723343636",
		["lucide-divide-square"] = "rbxassetid://10723343737",
		["lucide-dollar-sign"] = "rbxassetid://10723343958",
		["lucide-download"] = "rbxassetid://10723344270",
		["lucide-download-cloud"] = "rbxassetid://10723344088",
		["lucide-droplet"] = "rbxassetid://10723344432",
		["lucide-droplets"] = "rbxassetid://10734883356",
		["lucide-drumstick"] = "rbxassetid://10723344737",
		["lucide-edit"] = "rbxassetid://10734883598",
		["lucide-edit-2"] = "rbxassetid://10723344885",
		["lucide-edit-3"] = "rbxassetid://10723345088",
		["lucide-egg"] = "rbxassetid://10723345518",
		["lucide-egg-fried"] = "rbxassetid://10723345347",
		["lucide-electricity"] = "rbxassetid://10723345749",
		["lucide-electricity-off"] = "rbxassetid://10723345643",
		["lucide-equal"] = "rbxassetid://10723345990",
		["lucide-equal-not"] = "rbxassetid://10723345866",
		["lucide-eraser"] = "rbxassetid://10723346158",
		["lucide-euro"] = "rbxassetid://10723346372",
		["lucide-expand"] = "rbxassetid://10723346553",
		["lucide-external-link"] = "rbxassetid://10723346684",
		["lucide-eye"] = "rbxassetid://10723346959",
		["lucide-eye-off"] = "rbxassetid://10723346871",
		["lucide-factory"] = "rbxassetid://10723347051",
		["lucide-fan"] = "rbxassetid://10723354359",
		["lucide-fast-forward"] = "rbxassetid://10723354521",
		["lucide-feather"] = "rbxassetid://10723354671",
		["lucide-figma"] = "rbxassetid://10723354801",
		["lucide-file"] = "rbxassetid://10723374641",
		["lucide-file-archive"] = "rbxassetid://10723354921",
		["lucide-file-audio"] = "rbxassetid://10723355148",
		["lucide-file-audio-2"] = "rbxassetid://10723355026",
		["lucide-file-axis-3d"] = "rbxassetid://10723355272",
		["lucide-file-badge"] = "rbxassetid://10723355622",
		["lucide-file-badge-2"] = "rbxassetid://10723355451",
		["lucide-file-bar-chart"] = "rbxassetid://10723355887",
		["lucide-file-bar-chart-2"] = "rbxassetid://10723355746",
		["lucide-file-box"] = "rbxassetid://10723355989",
		["lucide-file-check"] = "rbxassetid://10723356210",
		["lucide-file-check-2"] = "rbxassetid://10723356100",
		["lucide-file-clock"] = "rbxassetid://10723356329",
		["lucide-file-code"] = "rbxassetid://10723356507",
		["lucide-file-cog"] = "rbxassetid://10723356830",
		["lucide-file-cog-2"] = "rbxassetid://10723356676",
		["lucide-file-diff"] = "rbxassetid://10723357039",
		["lucide-file-digit"] = "rbxassetid://10723357151",
		["lucide-file-down"] = "rbxassetid://10723357322",
		["lucide-file-edit"] = "rbxassetid://10723357495",
		["lucide-file-heart"] = "rbxassetid://10723357637",
		["lucide-file-image"] = "rbxassetid://10723357790",
		["lucide-file-input"] = "rbxassetid://10723357933",
		["lucide-file-json"] = "rbxassetid://10723364435",
		["lucide-file-json-2"] = "rbxassetid://10723364361",
		["lucide-file-key"] = "rbxassetid://10723364605",
		["lucide-file-key-2"] = "rbxassetid://10723364515",
		["lucide-file-line-chart"] = "rbxassetid://10723364725",
		["lucide-file-lock"] = "rbxassetid://10723364957",
		["lucide-file-lock-2"] = "rbxassetid://10723364861",
		["lucide-file-minus"] = "rbxassetid://10723365254",
		["lucide-file-minus-2"] = "rbxassetid://10723365086",
		["lucide-file-output"] = "rbxassetid://10723365457",
		["lucide-file-pie-chart"] = "rbxassetid://10723365598",
		["lucide-file-plus"] = "rbxassetid://10723365877",
		["lucide-file-plus-2"] = "rbxassetid://10723365766",
		["lucide-file-question"] = "rbxassetid://10723365987",
		["lucide-file-scan"] = "rbxassetid://10723366167",
		["lucide-file-search"] = "rbxassetid://10723366550",
		["lucide-file-search-2"] = "rbxassetid://10723366340",
		["lucide-file-signature"] = "rbxassetid://10723366741",
		["lucide-file-spreadsheet"] = "rbxassetid://10723366962",
		["lucide-file-symlink"] = "rbxassetid://10723367098",
		["lucide-file-terminal"] = "rbxassetid://10723367244",
		["lucide-file-text"] = "rbxassetid://10723367380",
		["lucide-file-type"] = "rbxassetid://10723367606",
		["lucide-file-type-2"] = "rbxassetid://10723367509",
		["lucide-file-up"] = "rbxassetid://10723367734",
		["lucide-file-video"] = "rbxassetid://10723373884",
		["lucide-file-video-2"] = "rbxassetid://10723367834",
		["lucide-file-volume"] = "rbxassetid://10723374172",
		["lucide-file-volume-2"] = "rbxassetid://10723374030",
		["lucide-file-warning"] = "rbxassetid://10723374276",
		["lucide-file-x"] = "rbxassetid://10723374544",
		["lucide-file-x-2"] = "rbxassetid://10723374378",
		["lucide-files"] = "rbxassetid://10723374759",
		["lucide-film"] = "rbxassetid://10723374981",
		["lucide-filter"] = "rbxassetid://10723375128",
		["lucide-fingerprint"] = "rbxassetid://10723375250",
		["lucide-flag"] = "rbxassetid://10723375890",
		["lucide-flag-off"] = "rbxassetid://10723375443",
		["lucide-flag-triangle-left"] = "rbxassetid://10723375608",
		["lucide-flag-triangle-right"] = "rbxassetid://10723375727",
		["lucide-flame"] = "rbxassetid://10723376114",
		["lucide-flashlight"] = "rbxassetid://10723376471",
		["lucide-flashlight-off"] = "rbxassetid://10723376365",
		["lucide-flask-conical"] = "rbxassetid://10734883986",
		["lucide-flask-round"] = "rbxassetid://10723376614",
		["lucide-flip-horizontal"] = "rbxassetid://10723376884",
		["lucide-flip-horizontal-2"] = "rbxassetid://10723376745",
		["lucide-flip-vertical"] = "rbxassetid://10723377138",
		["lucide-flip-vertical-2"] = "rbxassetid://10723377026",
		["lucide-flower"] = "rbxassetid://10747830374",
		["lucide-flower-2"] = "rbxassetid://10723377305",
		["lucide-focus"] = "rbxassetid://10723377537",
		["lucide-folder"] = "rbxassetid://10723387563",
		["lucide-folder-archive"] = "rbxassetid://10723384478",
		["lucide-folder-check"] = "rbxassetid://10723384605",
		["lucide-folder-clock"] = "rbxassetid://10723384731",
		["lucide-folder-closed"] = "rbxassetid://10723384893",
		["lucide-folder-cog"] = "rbxassetid://10723385213",
		["lucide-folder-cog-2"] = "rbxassetid://10723385036",
		["lucide-folder-down"] = "rbxassetid://10723385338",
		["lucide-folder-edit"] = "rbxassetid://10723385445",
		["lucide-folder-heart"] = "rbxassetid://10723385545",
		["lucide-folder-input"] = "rbxassetid://10723385721",
		["lucide-folder-key"] = "rbxassetid://10723385848",
		["lucide-folder-lock"] = "rbxassetid://10723386005",
		["lucide-folder-minus"] = "rbxassetid://10723386127",
		["lucide-folder-open"] = "rbxassetid://10723386277",
		["lucide-folder-output"] = "rbxassetid://10723386386",
		["lucide-folder-plus"] = "rbxassetid://10723386531",
		["lucide-folder-search"] = "rbxassetid://10723386787",
		["lucide-folder-search-2"] = "rbxassetid://10723386674",
		["lucide-folder-symlink"] = "rbxassetid://10723386930",
		["lucide-folder-tree"] = "rbxassetid://10723387085",
		["lucide-folder-up"] = "rbxassetid://10723387265",
		["lucide-folder-x"] = "rbxassetid://10723387448",
		["lucide-folders"] = "rbxassetid://10723387721",
		["lucide-form-input"] = "rbxassetid://10723387841",
		["lucide-forward"] = "rbxassetid://10723388016",
		["lucide-frame"] = "rbxassetid://10723394389",
		["lucide-framer"] = "rbxassetid://10723394565",
		["lucide-frown"] = "rbxassetid://10723394681",
		["lucide-fuel"] = "rbxassetid://10723394846",
		["lucide-function-square"] = "rbxassetid://10723395041",
		["lucide-gamepad"] = "rbxassetid://10723395457",
		["lucide-gamepad-2"] = "rbxassetid://10723395215",
		["lucide-gauge"] = "rbxassetid://10723395708",
		["lucide-gavel"] = "rbxassetid://10723395896",
		["lucide-gem"] = "rbxassetid://10723396000",
		["lucide-ghost"] = "rbxassetid://10723396107",
		["lucide-gift"] = "rbxassetid://10723396402",
		["lucide-gift-card"] = "rbxassetid://10723396225",
		["lucide-git-branch"] = "rbxassetid://10723396676",
		["lucide-git-branch-plus"] = "rbxassetid://10723396542",
		["lucide-git-commit"] = "rbxassetid://10723396812",
		["lucide-git-compare"] = "rbxassetid://10723396954",
		["lucide-git-fork"] = "rbxassetid://10723397049",
		["lucide-git-merge"] = "rbxassetid://10723397165",
		["lucide-git-pull-request"] = "rbxassetid://10723397431",
		["lucide-git-pull-request-closed"] = "rbxassetid://10723397268",
		["lucide-git-pull-request-draft"] = "rbxassetid://10734884302",
		["lucide-glass"] = "rbxassetid://10723397788",
		["lucide-glass-2"] = "rbxassetid://10723397529",
		["lucide-glass-water"] = "rbxassetid://10723397678",
		["lucide-glasses"] = "rbxassetid://10723397895",
		["lucide-globe"] = "rbxassetid://10723404337",
		["lucide-globe-2"] = "rbxassetid://10723398002",
		["lucide-grab"] = "rbxassetid://10723404472",
		["lucide-graduation-cap"] = "rbxassetid://10723404691",
		["lucide-grape"] = "rbxassetid://10723404822",
		["lucide-grid"] = "rbxassetid://10723404936",
		["lucide-grip-horizontal"] = "rbxassetid://10723405089",
		["lucide-grip-vertical"] = "rbxassetid://10723405236",
		["lucide-hammer"] = "rbxassetid://10723405360",
		["lucide-hand"] = "rbxassetid://10723405649",
		["lucide-hand-metal"] = "rbxassetid://10723405508",
		["lucide-hard-drive"] = "rbxassetid://10723405749",
		["lucide-hard-hat"] = "rbxassetid://10723405859",
		["lucide-hash"] = "rbxassetid://10723405975",
		["lucide-haze"] = "rbxassetid://10723406078",
		["lucide-headphones"] = "rbxassetid://10723406165",
		["lucide-heart"] = "rbxassetid://10723406885",
		["lucide-heart-crack"] = "rbxassetid://10723406299",
		["lucide-heart-handshake"] = "rbxassetid://10723406480",
		["lucide-heart-off"] = "rbxassetid://10723406662",
		["lucide-heart-pulse"] = "rbxassetid://10723406795",
		["lucide-help-circle"] = "rbxassetid://10723406988",
		["lucide-hexagon"] = "rbxassetid://10723407092",
		["lucide-highlighter"] = "rbxassetid://10723407192",
		["lucide-history"] = "rbxassetid://10723407335",
		["lucide-home"] = "rbxassetid://10723407389",
		["lucide-hourglass"] = "rbxassetid://10723407498",
		["lucide-ice-cream"] = "rbxassetid://10723414308",
		["lucide-image"] = "rbxassetid://10723415040",
		["lucide-image-minus"] = "rbxassetid://10723414487",
		["lucide-image-off"] = "rbxassetid://10723414677",
		["lucide-image-plus"] = "rbxassetid://10723414827",
		["lucide-import"] = "rbxassetid://10723415205",
		["lucide-inbox"] = "rbxassetid://10723415335",
		["lucide-indent"] = "rbxassetid://10723415494",
		["lucide-indian-rupee"] = "rbxassetid://10723415642",
		["lucide-infinity"] = "rbxassetid://10723415766",
		["lucide-info"] = "rbxassetid://10723415903",
		["lucide-inspect"] = "rbxassetid://10723416057",
		["lucide-italic"] = "rbxassetid://10723416195",
		["lucide-japanese-yen"] = "rbxassetid://10723416363",
		["lucide-joystick"] = "rbxassetid://10723416527",
		["lucide-key"] = "rbxassetid://10723416652",
		["lucide-keyboard"] = "rbxassetid://10723416765",
		["lucide-lamp"] = "rbxassetid://10723417513",
		["lucide-lamp-ceiling"] = "rbxassetid://10723416922",
		["lucide-lamp-desk"] = "rbxassetid://10723417016",
		["lucide-lamp-floor"] = "rbxassetid://10723417131",
		["lucide-lamp-wall-down"] = "rbxassetid://10723417240",
		["lucide-lamp-wall-up"] = "rbxassetid://10723417356",
		["lucide-landmark"] = "rbxassetid://10723417608",
		["lucide-languages"] = "rbxassetid://10723417703",
		["lucide-laptop"] = "rbxassetid://10723423881",
		["lucide-laptop-2"] = "rbxassetid://10723417797",
		["lucide-lasso"] = "rbxassetid://10723424235",
		["lucide-lasso-select"] = "rbxassetid://10723424058",
		["lucide-laugh"] = "rbxassetid://10723424372",
		["lucide-layers"] = "rbxassetid://10723424505",
		["lucide-layout"] = "rbxassetid://10723425376",
		["lucide-layout-dashboard"] = "rbxassetid://10723424646",
		["lucide-layout-grid"] = "rbxassetid://10723424838",
		["lucide-layout-list"] = "rbxassetid://10723424963",
		["lucide-layout-template"] = "rbxassetid://10723425187",
		["lucide-leaf"] = "rbxassetid://10723425539",
		["lucide-library"] = "rbxassetid://10723425615",
		["lucide-life-buoy"] = "rbxassetid://10723425685",
		["lucide-lightbulb"] = "rbxassetid://10723425852",
		["lucide-lightbulb-off"] = "rbxassetid://10723425762",
		["lucide-line-chart"] = "rbxassetid://10723426393",
		["lucide-link"] = "rbxassetid://10723426722",
		["lucide-link-2"] = "rbxassetid://10723426595",
		["lucide-link-2-off"] = "rbxassetid://10723426513",
		["lucide-list"] = "rbxassetid://10723433811",
		["lucide-list-checks"] = "rbxassetid://10734884548",
		["lucide-list-end"] = "rbxassetid://10723426886",
		["lucide-list-minus"] = "rbxassetid://10723426986",
		["lucide-list-music"] = "rbxassetid://10723427081",
		["lucide-list-ordered"] = "rbxassetid://10723427199",
		["lucide-list-plus"] = "rbxassetid://10723427334",
		["lucide-list-start"] = "rbxassetid://10723427494",
		["lucide-list-video"] = "rbxassetid://10723427619",
		["lucide-list-x"] = "rbxassetid://10723433655",
		["lucide-loader"] = "rbxassetid://10723434070",
		["lucide-loader-2"] = "rbxassetid://10723433935",
		["lucide-locate"] = "rbxassetid://10723434557",
		["lucide-locate-fixed"] = "rbxassetid://10723434236",
		["lucide-locate-off"] = "rbxassetid://10723434379",
		["lucide-lock"] = "rbxassetid://10723434711",
		["lucide-log-in"] = "rbxassetid://10723434830",
		["lucide-log-out"] = "rbxassetid://10723434906",
		["lucide-luggage"] = "rbxassetid://10723434993",
		["lucide-magnet"] = "rbxassetid://10723435069",
		["lucide-mail"] = "rbxassetid://10734885430",
		["lucide-mail-check"] = "rbxassetid://10723435182",
		["lucide-mail-minus"] = "rbxassetid://10723435261",
		["lucide-mail-open"] = "rbxassetid://10723435342",
		["lucide-mail-plus"] = "rbxassetid://10723435443",
		["lucide-mail-question"] = "rbxassetid://10723435515",
		["lucide-mail-search"] = "rbxassetid://10734884739",
		["lucide-mail-warning"] = "rbxassetid://10734885015",
		["lucide-mail-x"] = "rbxassetid://10734885247",
		["lucide-mails"] = "rbxassetid://10734885614",
		["lucide-map"] = "rbxassetid://10734886202",
		["lucide-map-pin"] = "rbxassetid://10734886004",
		["lucide-map-pin-off"] = "rbxassetid://10734885803",
		["lucide-maximize"] = "rbxassetid://10734886735",
		["lucide-maximize-2"] = "rbxassetid://10734886496",
		["lucide-medal"] = "rbxassetid://10734887072",
		["lucide-megaphone"] = "rbxassetid://10734887454",
		["lucide-megaphone-off"] = "rbxassetid://10734887311",
		["lucide-meh"] = "rbxassetid://10734887603",
		["lucide-menu"] = "rbxassetid://10734887784",
		["lucide-message-circle"] = "rbxassetid://10734888000",
		["lucide-message-square"] = "rbxassetid://10734888228",
		["lucide-mic"] = "rbxassetid://10734888864",
		["lucide-mic-2"] = "rbxassetid://10734888430",
		["lucide-mic-off"] = "rbxassetid://10734888646",
		["lucide-microscope"] = "rbxassetid://10734889106",
		["lucide-microwave"] = "rbxassetid://10734895076",
		["lucide-milestone"] = "rbxassetid://10734895310",
		["lucide-minimize"] = "rbxassetid://10734895698",
		["lucide-minimize-2"] = "rbxassetid://10734895530",
		["lucide-minus"] = "rbxassetid://10734896206",
		["lucide-minus-circle"] = "rbxassetid://10734895856",
		["lucide-minus-square"] = "rbxassetid://10734896029",
		["lucide-monitor"] = "rbxassetid://10734896881",
		["lucide-monitor-off"] = "rbxassetid://10734896360",
		["lucide-monitor-speaker"] = "rbxassetid://10734896512",
		["lucide-moon"] = "rbxassetid://10734897102",
		["lucide-more-horizontal"] = "rbxassetid://10734897250",
		["lucide-more-vertical"] = "rbxassetid://10734897387",
		["lucide-mountain"] = "rbxassetid://10734897956",
		["lucide-mountain-snow"] = "rbxassetid://10734897665",
		["lucide-mouse"] = "rbxassetid://10734898592",
		["lucide-mouse-pointer"] = "rbxassetid://10734898476",
		["lucide-mouse-pointer-2"] = "rbxassetid://10734898194",
		["lucide-mouse-pointer-click"] = "rbxassetid://10734898355",
		["lucide-move"] = "rbxassetid://10734900011",
		["lucide-move-3d"] = "rbxassetid://10734898756",
		["lucide-move-diagonal"] = "rbxassetid://10734899164",
		["lucide-move-diagonal-2"] = "rbxassetid://10734898934",
		["lucide-move-horizontal"] = "rbxassetid://10734899414",
		["lucide-move-vertical"] = "rbxassetid://10734899821",
		["lucide-music"] = "rbxassetid://10734905958",
		["lucide-music-2"] = "rbxassetid://10734900215",
		["lucide-music-3"] = "rbxassetid://10734905665",
		["lucide-music-4"] = "rbxassetid://10734905823",
		["lucide-navigation"] = "rbxassetid://10734906744",
		["lucide-navigation-2"] = "rbxassetid://10734906332",
		["lucide-navigation-2-off"] = "rbxassetid://10734906144",
		["lucide-navigation-off"] = "rbxassetid://10734906580",
		["lucide-network"] = "rbxassetid://10734906975",
		["lucide-newspaper"] = "rbxassetid://10734907168",
		["lucide-octagon"] = "rbxassetid://10734907361",
		["lucide-option"] = "rbxassetid://10734907649",
		["lucide-outdent"] = "rbxassetid://10734907933",
		["lucide-package"] = "rbxassetid://10734909540",
		["lucide-package-2"] = "rbxassetid://10734908151",
		["lucide-package-check"] = "rbxassetid://10734908384",
		["lucide-package-minus"] = "rbxassetid://10734908626",
		["lucide-package-open"] = "rbxassetid://10734908793",
		["lucide-package-plus"] = "rbxassetid://10734909016",
		["lucide-package-search"] = "rbxassetid://10734909196",
		["lucide-package-x"] = "rbxassetid://10734909375",
		["lucide-paint-bucket"] = "rbxassetid://10734909847",
		["lucide-paintbrush"] = "rbxassetid://10734910187",
		["lucide-paintbrush-2"] = "rbxassetid://10734910030",
		["lucide-palette"] = "rbxassetid://10734910430",
		["lucide-palmtree"] = "rbxassetid://10734910680",
		["lucide-paperclip"] = "rbxassetid://10734910927",
		["lucide-party-popper"] = "rbxassetid://10734918735",
		["lucide-pause"] = "rbxassetid://10734919336",
		["lucide-pause-circle"] = "rbxassetid://10735024209",
		["lucide-pause-octagon"] = "rbxassetid://10734919143",
		["lucide-pen-tool"] = "rbxassetid://10734919503",
		["lucide-pencil"] = "rbxassetid://10734919691",
		["lucide-percent"] = "rbxassetid://10734919919",
		["lucide-person-standing"] = "rbxassetid://10734920149",
		["lucide-phone"] = "rbxassetid://10734921524",
		["lucide-phone-call"] = "rbxassetid://10734920305",
		["lucide-phone-forwarded"] = "rbxassetid://10734920508",
		["lucide-phone-incoming"] = "rbxassetid://10734920694",
		["lucide-phone-missed"] = "rbxassetid://10734920845",
		["lucide-phone-off"] = "rbxassetid://10734921077",
		["lucide-phone-outgoing"] = "rbxassetid://10734921288",
		["lucide-pie-chart"] = "rbxassetid://10734921727",
		["lucide-piggy-bank"] = "rbxassetid://10734921935",
		["lucide-pin"] = "rbxassetid://10734922324",
		["lucide-pin-off"] = "rbxassetid://10734922180",
		["lucide-pipette"] = "rbxassetid://10734922497",
		["lucide-pizza"] = "rbxassetid://10734922774",
		["lucide-plane"] = "rbxassetid://10734922971",
		["lucide-play"] = "rbxassetid://10734923549",
		["lucide-play-circle"] = "rbxassetid://10734923214",
		["lucide-plus"] = "rbxassetid://10734924532",
		["lucide-plus-circle"] = "rbxassetid://10734923868",
		["lucide-plus-square"] = "rbxassetid://10734924219",
		["lucide-podcast"] = "rbxassetid://10734929553",
		["lucide-pointer"] = "rbxassetid://10734929723",
		["lucide-pound-sterling"] = "rbxassetid://10734929981",
		["lucide-power"] = "rbxassetid://10734930466",
		["lucide-power-off"] = "rbxassetid://10734930257",
		["lucide-printer"] = "rbxassetid://10734930632",
		["lucide-puzzle"] = "rbxassetid://10734930886",
		["lucide-quote"] = "rbxassetid://10734931234",
		["lucide-radio"] = "rbxassetid://10734931596",
		["lucide-radio-receiver"] = "rbxassetid://10734931402",
		["lucide-rectangle-horizontal"] = "rbxassetid://10734931777",
		["lucide-rectangle-vertical"] = "rbxassetid://10734932081",
		["lucide-recycle"] = "rbxassetid://10734932295",
		["lucide-redo"] = "rbxassetid://10734932822",
		["lucide-redo-2"] = "rbxassetid://10734932586",
		["lucide-refresh-ccw"] = "rbxassetid://10734933056",
		["lucide-refresh-cw"] = "rbxassetid://10734933222",
		["lucide-refrigerator"] = "rbxassetid://10734933465",
		["lucide-regex"] = "rbxassetid://10734933655",
		["lucide-repeat"] = "rbxassetid://10734933966",
		["lucide-repeat-1"] = "rbxassetid://10734933826",
		["lucide-reply"] = "rbxassetid://10734934252",
		["lucide-reply-all"] = "rbxassetid://10734934132",
		["lucide-rewind"] = "rbxassetid://10734934347",
		["lucide-rocket"] = "rbxassetid://10734934585",
		["lucide-rocking-chair"] = "rbxassetid://10734939942",
		["lucide-rotate-3d"] = "rbxassetid://10734940107",
		["lucide-rotate-ccw"] = "rbxassetid://10734940376",
		["lucide-rotate-cw"] = "rbxassetid://10734940654",
		["lucide-rss"] = "rbxassetid://10734940825",
		["lucide-ruler"] = "rbxassetid://10734941018",
		["lucide-russian-ruble"] = "rbxassetid://10734941199",
		["lucide-sailboat"] = "rbxassetid://10734941354",
		["lucide-save"] = "rbxassetid://10734941499",
		["lucide-scale"] = "rbxassetid://10734941912",
		["lucide-scale-3d"] = "rbxassetid://10734941739",
		["lucide-scaling"] = "rbxassetid://10734942072",
		["lucide-scan"] = "rbxassetid://10734942565",
		["lucide-scan-face"] = "rbxassetid://10734942198",
		["lucide-scan-line"] = "rbxassetid://10734942351",
		["lucide-scissors"] = "rbxassetid://10734942778",
		["lucide-screen-share"] = "rbxassetid://10734943193",
		["lucide-screen-share-off"] = "rbxassetid://10734942967",
		["lucide-scroll"] = "rbxassetid://10734943448",
		["lucide-search"] = "rbxassetid://10734943674",
		["lucide-send"] = "rbxassetid://10734943902",
		["lucide-separator-horizontal"] = "rbxassetid://10734944115",
		["lucide-separator-vertical"] = "rbxassetid://10734944326",
		["lucide-server"] = "rbxassetid://10734949856",
		["lucide-server-cog"] = "rbxassetid://10734944444",
		["lucide-server-crash"] = "rbxassetid://10734944554",
		["lucide-server-off"] = "rbxassetid://10734944668",
		["lucide-settings"] = "rbxassetid://10734950309",
		["lucide-settings-2"] = "rbxassetid://10734950020",
		["lucide-share"] = "rbxassetid://10734950813",
		["lucide-share-2"] = "rbxassetid://10734950553",
		["lucide-sheet"] = "rbxassetid://10734951038",
		["lucide-shield"] = "rbxassetid://10734951847",
		["lucide-shield-alert"] = "rbxassetid://10734951173",
		["lucide-shield-check"] = "rbxassetid://10734951367",
		["lucide-shield-close"] = "rbxassetid://10734951535",
		["lucide-shield-off"] = "rbxassetid://10734951684",
		["lucide-shirt"] = "rbxassetid://10734952036",
		["lucide-shopping-bag"] = "rbxassetid://10734952273",
		["lucide-shopping-cart"] = "rbxassetid://10734952479",
		["lucide-shovel"] = "rbxassetid://10734952773",
		["lucide-shower-head"] = "rbxassetid://10734952942",
		["lucide-shrink"] = "rbxassetid://10734953073",
		["lucide-shrub"] = "rbxassetid://10734953241",
		["lucide-shuffle"] = "rbxassetid://10734953451",
		["lucide-sidebar"] = "rbxassetid://10734954301",
		["lucide-sidebar-close"] = "rbxassetid://10734953715",
		["lucide-sidebar-open"] = "rbxassetid://10734954000",
		["lucide-sigma"] = "rbxassetid://10734954538",
		["lucide-signal"] = "rbxassetid://10734961133",
		["lucide-signal-high"] = "rbxassetid://10734954807",
		["lucide-signal-low"] = "rbxassetid://10734955080",
		["lucide-signal-medium"] = "rbxassetid://10734955336",
		["lucide-signal-zero"] = "rbxassetid://10734960878",
		["lucide-siren"] = "rbxassetid://10734961284",
		["lucide-skip-back"] = "rbxassetid://10734961526",
		["lucide-skip-forward"] = "rbxassetid://10734961809",
		["lucide-skull"] = "rbxassetid://10734962068",
		["lucide-slack"] = "rbxassetid://10734962339",
		["lucide-slash"] = "rbxassetid://10734962600",
		["lucide-slice"] = "rbxassetid://10734963024",
		["lucide-sliders"] = "rbxassetid://10734963400",
		["lucide-sliders-horizontal"] = "rbxassetid://10734963191",
		["lucide-smartphone"] = "rbxassetid://10734963940",
		["lucide-smartphone-charging"] = "rbxassetid://10734963671",
		["lucide-smile"] = "rbxassetid://10734964441",
		["lucide-smile-plus"] = "rbxassetid://10734964188",
		["lucide-snowflake"] = "rbxassetid://10734964600",
		["lucide-sofa"] = "rbxassetid://10734964852",
		["lucide-sort-asc"] = "rbxassetid://10734965115",
		["lucide-sort-desc"] = "rbxassetid://10734965287",
		["lucide-speaker"] = "rbxassetid://10734965419",
		["lucide-sprout"] = "rbxassetid://10734965572",
		["lucide-square"] = "rbxassetid://10734965702",
		["lucide-star"] = "rbxassetid://10734966248",
		["lucide-star-half"] = "rbxassetid://10734965897",
		["lucide-star-off"] = "rbxassetid://10734966097",
		["lucide-stethoscope"] = "rbxassetid://10734966384",
		["lucide-sticker"] = "rbxassetid://10734972234",
		["lucide-sticky-note"] = "rbxassetid://10734972463",
		["lucide-stop-circle"] = "rbxassetid://10734972621",
		["lucide-stretch-horizontal"] = "rbxassetid://10734972862",
		["lucide-stretch-vertical"] = "rbxassetid://10734973130",
		["lucide-strikethrough"] = "rbxassetid://10734973290",
		["lucide-subscript"] = "rbxassetid://10734973457",
		["lucide-sun"] = "rbxassetid://10734974297",
		["lucide-sun-dim"] = "rbxassetid://10734973645",
		["lucide-sun-medium"] = "rbxassetid://10734973778",
		["lucide-sun-moon"] = "rbxassetid://10734973999",
		["lucide-sun-snow"] = "rbxassetid://10734974130",
		["lucide-sunrise"] = "rbxassetid://10734974522",
		["lucide-sunset"] = "rbxassetid://10734974689",
		["lucide-superscript"] = "rbxassetid://10734974850",
		["lucide-swiss-franc"] = "rbxassetid://10734975024",
		["lucide-switch-camera"] = "rbxassetid://10734975214",
		["lucide-sword"] = "rbxassetid://10734975486",
		["lucide-swords"] = "rbxassetid://10734975692",
		["lucide-syringe"] = "rbxassetid://10734975932",
		["lucide-table"] = "rbxassetid://10734976230",
		["lucide-table-2"] = "rbxassetid://10734976097",
		["lucide-tablet"] = "rbxassetid://10734976394",
		["lucide-tag"] = "rbxassetid://10734976528",
		["lucide-tags"] = "rbxassetid://10734976739",
		["lucide-target"] = "rbxassetid://10734977012",
		["lucide-tent"] = "rbxassetid://10734981750",
		["lucide-terminal"] = "rbxassetid://10734982144",
		["lucide-terminal-square"] = "rbxassetid://10734981995",
		["lucide-text-cursor"] = "rbxassetid://10734982395",
		["lucide-text-cursor-input"] = "rbxassetid://10734982297",
		["lucide-thermometer"] = "rbxassetid://10734983134",
		["lucide-thermometer-snowflake"] = "rbxassetid://10734982571",
		["lucide-thermometer-sun"] = "rbxassetid://10734982771",
		["lucide-thumbs-down"] = "rbxassetid://10734983359",
		["lucide-thumbs-up"] = "rbxassetid://10734983629",
		["lucide-ticket"] = "rbxassetid://10734983868",
		["lucide-timer"] = "rbxassetid://10734984606",
		["lucide-timer-off"] = "rbxassetid://10734984138",
		["lucide-timer-reset"] = "rbxassetid://10734984355",
		["lucide-toggle-left"] = "rbxassetid://10734984834",
		["lucide-toggle-right"] = "rbxassetid://10734985040",
		["lucide-tornado"] = "rbxassetid://10734985247",
		["lucide-toy-brick"] = "rbxassetid://10747361919",
		["lucide-train"] = "rbxassetid://10747362105",
		["lucide-trash"] = "rbxassetid://10747362393",
		["lucide-trash-2"] = "rbxassetid://10747362241",
		["lucide-tree-deciduous"] = "rbxassetid://10747362534",
		["lucide-tree-pine"] = "rbxassetid://10747362748",
		["lucide-trees"] = "rbxassetid://10747363016",
		["lucide-trending-down"] = "rbxassetid://10747363205",
		["lucide-trending-up"] = "rbxassetid://10747363465",
		["lucide-triangle"] = "rbxassetid://10747363621",
		["lucide-trophy"] = "rbxassetid://10747363809",
		["lucide-truck"] = "rbxassetid://10747364031",
		["lucide-tv"] = "rbxassetid://10747364593",
		["lucide-tv-2"] = "rbxassetid://10747364302",
		["lucide-type"] = "rbxassetid://10747364761",
		["lucide-umbrella"] = "rbxassetid://10747364971",
		["lucide-underline"] = "rbxassetid://10747365191",
		["lucide-undo"] = "rbxassetid://10747365484",
		["lucide-undo-2"] = "rbxassetid://10747365359",
		["lucide-unlink"] = "rbxassetid://10747365771",
		["lucide-unlink-2"] = "rbxassetid://10747397871",
		["lucide-unlock"] = "rbxassetid://10747366027",
		["lucide-upload"] = "rbxassetid://10747366434",
		["lucide-upload-cloud"] = "rbxassetid://10747366266",
		["lucide-usb"] = "rbxassetid://10747366606",
		["lucide-user"] = "rbxassetid://10747373176",
		["lucide-user-check"] = "rbxassetid://10747371901",
		["lucide-user-cog"] = "rbxassetid://10747372167",
		["lucide-user-minus"] = "rbxassetid://10747372346",
		["lucide-user-plus"] = "rbxassetid://10747372702",
		["lucide-user-x"] = "rbxassetid://10747372992",
		["lucide-users"] = "rbxassetid://10747373426",
		["lucide-utensils"] = "rbxassetid://10747373821",
		["lucide-utensils-crossed"] = "rbxassetid://10747373629",
		["lucide-venetian-mask"] = "rbxassetid://10747374003",
		["lucide-verified"] = "rbxassetid://10747374131",
		["lucide-vibrate"] = "rbxassetid://10747374489",
		["lucide-vibrate-off"] = "rbxassetid://10747374269",
		["lucide-video"] = "rbxassetid://10747374938",
		["lucide-video-off"] = "rbxassetid://10747374721",
		["lucide-view"] = "rbxassetid://10747375132",
		["lucide-voicemail"] = "rbxassetid://10747375281",
		["lucide-volume"] = "rbxassetid://10747376008",
		["lucide-volume-1"] = "rbxassetid://10747375450",
		["lucide-volume-2"] = "rbxassetid://10747375679",
		["lucide-volume-x"] = "rbxassetid://10747375880",
		["lucide-wallet"] = "rbxassetid://10747376205",
		["lucide-wand"] = "rbxassetid://10747376565",
		["lucide-wand-2"] = "rbxassetid://10747376349",
		["lucide-watch"] = "rbxassetid://10747376722",
		["lucide-waves"] = "rbxassetid://10747376931",
		["lucide-webcam"] = "rbxassetid://10747381992",
		["lucide-wifi"] = "rbxassetid://10747382504",
		["lucide-wifi-off"] = "rbxassetid://10747382268",
		["lucide-wind"] = "rbxassetid://10747382750",
		["lucide-wrap-text"] = "rbxassetid://10747383065",
		["lucide-wrench"] = "rbxassetid://10747383470",
		["lucide-x"] = "rbxassetid://10747384394",
		["lucide-x-circle"] = "rbxassetid://10747383819",
		["lucide-x-octagon"] = "rbxassetid://10747384037",
		["lucide-x-square"] = "rbxassetid://10747384217",
		["lucide-zoom-in"] = "rbxassetid://10747384552",
		["lucide-zoom-out"] = "rbxassetid://10747384679",
	},
}

end)()
local IconAssets = IconLib.assets
local IconQueue, IconQueued, IconPre = {}, {}, {}
local function QueueIcon(id)
	if IconPre[id] or IconQueued[id] then return end
	IconQueued[id] = true
	IconQueue[#IconQueue + 1] = id
	if #IconQueue == 1 then
		task.defer(function()
			local batch = IconQueue
			IconQueue = {}
			pcall(function() game:GetService("ContentProvider"):PreloadAsync(batch) end)
			for _, v in ipairs(batch) do IconPre[v] = true IconQueued[v] = nil end
		end)
	end
end
local ICON_ALIAS = {
	["accessibility"] = "person-wheelchair-mobility", ["alarm-check"] = "alarm-clock-check", ["alarm-minus"] = "alarm-clock-minus", ["alarm-plus"] = "alarm-clock-plus", ["album"] = "square-bookmark", ["alert-circle"] = "circle-exclamation-point",
	["alert-octagon"] = "octagon-exclamation-point", ["alert-triangle"] = "triangle-exclamation-point", ["align-center"] = "text-align-center", ["align-justify"] = "text-align-justify", ["align-left"] = "text-align-start", ["align-right"] = "text-align-end",
	["angry"] = "face-angry", ["annoyed"] = "face-expressionless", ["archive-restore"] = "archive-arrow-up", ["arrow-down-circle"] = "circle-arrow-down", ["arrow-left-circle"] = "circle-arrow-left", ["arrow-right-circle"] = "circle-arrow-right",
	["arrow-up-circle"] = "circle-arrow-up", ["bar-chart"] = "chart-no-axes-column-increasing", ["bar-chart-2"] = "chart-no-axes-column", ["bar-chart-3"] = "chart-column", ["bar-chart-4"] = "chart-column-increasing", ["bar-chart-horizontal"] = "chart-bar",
	["barbell"] = "dumbbell", ["bike"] = "person-cycling", ["bold"] = "letter-b", ["boots"] = "boot", ["box-select"] = "square-dashed", ["building-2"] = "building-complex",
	["cash"] = "banknote", ["charge"] = "zap", ["check-circle"] = "circle-check-big", ["check-circle-2"] = "circle-check", ["check-square"] = "square-check-big", ["chrome"] = "globe",
	["circle-slashed"] = "circle-slash-2", ["clipboard-edit"] = "clipboard-pen", ["clipboard-signature"] = "clipboard-pen-line", ["clock-4"] = "clock", ["code-2"] = "code-xml", ["codepen"] = "code",
	["codesandbox"] = "box", ["columns"] = "columns-2", ["connection"] = "unplug", ["copyright"] = "circle-letter-c", ["curly-braces"] = "braces", ["dagger"] = "knife",
	["divide-circle"] = "circle-divide", ["divide-square"] = "square-divide", ["download-cloud"] = "cloud-download", ["edit"] = "square-pen", ["edit-2"] = "pen", ["edit-3"] = "pen-line",
	["electricity"] = "zap", ["electricity-off"] = "zap-off", ["figma"] = "pen-tool", ["file-audio"] = "file-headphone", ["file-audio-2"] = "file-headphone", ["file-badge-2"] = "file-badge",
	["file-bar-chart"] = "file-chart-column-increasing", ["file-bar-chart-2"] = "file-chart-column", ["file-check-2"] = "file-check-corner", ["file-cog-2"] = "file-cog", ["file-edit"] = "file-pen", ["file-json"] = "file-braces",
	["file-json-2"] = "file-braces-corner", ["file-key-2"] = "file-key", ["file-line-chart"] = "file-chart-line", ["file-lock-2"] = "file-lock", ["file-minus-2"] = "file-minus-corner", ["file-pie-chart"] = "file-chart-pie",
	["file-plus-2"] = "file-plus-corner", ["file-question"] = "file-question-mark", ["file-search-2"] = "file-search-corner", ["file-signature"] = "file-pen-line", ["file-type-2"] = "file-type-corner", ["file-video"] = "file-play",
	["file-video-2"] = "file-video-camera", ["file-volume-2"] = "file-signal", ["file-warning"] = "file-exclamation-point", ["file-x-2"] = "file-x-corner", ["funnel"] = "filter", ["fingerprint"] = "fingerprint-pattern",
	["flip-horizontal"] = "square-axis-dashed-vertical", ["flip-horizontal-2"] = "carets-to-axis-dashed-horizontal", ["flip-vertical"] = "square-axis-dashed-horizontal", ["flip-vertical-2"] = "carets-to-axis-dashed-vertical", ["folder-cog-2"] = "folder-cog", ["folder-edit"] = "folder-pen",
	["form-input"] = "rectangle-ellipsis", ["framer"] = "frame", ["friends"] = "users", ["frown"] = "face-slightly-frowning", ["function-square"] = "square-function", ["gift-card"] = "gift",
	["git-commit"] = "git-commit-horizontal", ["glass"] = "glass-water", ["glass-2"] = "glass-water", ["globe-2"] = "earth", ["grab"] = "hand-grab", ["grid"] = "grid-3x3",
	["gun"] = "pistol", ["handgun"] = "pistol", ["help-circle"] = "circle-question-mark", ["history"] = "rotate-ccw-clock", ["home"] = "house", ["ice-cream"] = "ice-cream-cone",
	["indent"] = "list-indent-increase", ["inspect"] = "square-mouse-pointer", ["laptop-2"] = "laptop-minimal", ["laugh"] = "face-grinning", ["layout"] = "panels-top-left",
	["line-chart"] = "chart-line", ["link-2"] = "link-horizontal", ["link-2-off"] = "link-horizontal-off", ["loader-2"] = "loader-circle", ["luck"] = "clover", ["mail-question"] = "mail-question-mark",
	["mail-warning"] = "mail-exclamation-point", ["meh"] = "face-neutral", ["mic-2"] = "mic-vocal", ["minus-circle"] = "circle-minus", ["minus-square"] = "square-minus", ["moon-cloud"] = "cloud-moon",
	["more-horizontal"] = "ellipsis", ["more-vertical"] = "ellipsis-vertical", ["muscle"] = "biceps-flexed", ["music"] = "eighth-notes", ["music-2"] = "eighth-note", ["music-3"] = "half-note",
	["music-4"] = "sixteenth-notes", ["navigation-2"] = "navigation-vertical", ["navigation-2-off"] = "navigation-vertical-off", ["outdent"] = "list-indent-decrease", ["paintbrush-2"] = "paintbrush-vertical", ["palmtree"] = "tree-palm",
	["pause-circle"] = "circle-pause", ["pause-octagon"] = "octagon-pause", ["paw"] = "paw-print", ["person-standing"] = "person-arms-spread", ["pie-chart"] = "chart-pie", ["play-circle"] = "circle-play",
	["plus-circle"] = "circle-plus", ["plus-square"] = "square-plus", ["podcast"] = "mic-signal", ["potion-green"] = "flask-conical", ["rod"] = "fishing-rod", ["shield-alert"] = "shield-exclamation-point",
	["shield-close"] = "shield-x", ["sidebar"] = "panel-left", ["sidebar-close"] = "panel-left-close", ["sidebar-open"] = "panel-left-open", ["slack"] = "hash", ["sliders"] = "sliders-vertical",
	["smile"] = "face-slightly-smiling", ["smile-plus"] = "face-slightly-smiling-plus", ["sort-asc"] = "arrow-up-narrow-wide", ["sort-desc"] = "arrow-down-wide-narrow", ["speed"] = "gauge", ["stop-circle"] = "circle-stop",
	["terminal-square"] = "square-terminal", ["train"] = "tram-front", ["trash-2"] = "trash", ["tv-2"] = "tv-minimal", ["unlink"] = "link-broken", ["unlink-2"] = "link-horizontal-broken",
	["unlock"] = "lock-open", ["upload-cloud"] = "cloud-upload", ["verified"] = "badge-check", ["wand-2"] = "wand-sparkles", ["waves"] = "waves-horizontal", ["wrap-text"] = "text-wrap",
	["x-circle"] = "circle-x", ["x-octagon"] = "octagon-x", ["x-square"] = "square-x",
}

local ICON_COLOR = {
	["boots"] = true, ["cash"] = true, ["check"] = true, ["clover"] = true, ["egg"] = true, ["friends"] = true,
	["golden-egg"] = true, ["hourglass"] = true, ["moon"] = true, ["moon-cloud"] = true, ["paw"] = true, ["potion-green"] = true,
	["rainbow-egg"] = true, ["speed"] = true, ["star"] = true, ["trophy"] = true,
}
local ICON_EXTRA = {
	["baseball-bat"] = true, ["bazooka"] = true, ["biceps-flexed"] = true, ["boot"] = true, ["crossbow"] = true, ["dumbbell"] = true,
	["dynamite"] = true, ["fish"] = true, ["fishing-rod"] = true, ["fist"] = true, ["grenade"] = true, ["horseshoe"] = true,
	["katana"] = true, ["killer"] = true, ["knife"] = true, ["mace"] = true, ["minigun"] = true, ["ninja"] = true,
	["paw-print"] = true, ["pickaxe"] = true, ["pistol"] = true, ["potion"] = true, ["revolver"] = true, ["rifle"] = true,
	["scythe"] = true, ["sheriff"] = true, ["shotgun"] = true, ["shuriken"] = true, ["slingshot"] = true, ["sniper"] = true,
	["sparkles"] = true, ["spear"] = true, ["treasure-chest"] = true, ["trident"] = true, ["wings"] = true, ["zap"] = true,
	["zombie"] = true,
}
local ICON_NEW = {}
for old, new in pairs(ICON_ALIAS) do
	ICON_NEW[new] = ICON_NEW[new] or IconAssets["lucide-" .. old]
end

MX.IconUrl = "https://raw.githubusercontent.com/yuewny/v3/main/icons/"

local function IconKey(name)
	local prefix, rest = name:match("^(%a+):(.+)$")
	if prefix == "color" or prefix == "mono" then return prefix, rest end
	return nil, name
end

function MX:HasColorIcon(name)
	return type(name) == "string" and ICON_COLOR[name] ~= nil
end

function MX:ArtName(name)
	if type(name) == "string" and not name:find(":") and self:HasColorIcon(name) then return "color:" .. name end
	return name
end

function MX:GetIcon(name)
	if type(name) == "number" then return "rbxassetid://" .. name end
	if type(name) ~= "string" then return nil end
	local custom = MX.Icons[name]
	if custom then return type(custom) == "number" and ("rbxassetid://" .. custom) or custom end
	local style, key = IconKey(name)
	if style == "color" then return ICON_COLOR[key] and (MX.IconUrl .. "color/" .. key .. ".png") or nil end
	local real = ICON_ALIAS[key] or key
	local id = IconAssets["lucide-" .. key] or IconAssets["lucide-" .. real] or ICON_NEW[real]
	if id then
		QueueIcon(id)
		return id
	end
	if ICON_EXTRA[real] then return MX.IconUrl .. "mono/" .. real .. ".png" end
	if ICON_COLOR[key] then return MX.IconUrl .. "color/" .. key .. ".png" end
	return nil
end

local Glyphs = {
	["check-circle"] = "✔", ["x-circle"] = "✖", ["chevron-down"] = "▾", ["chevron-right"] = "›", ["chevron-up"] = "▴",
	home = "⌂", star = "★", settings = "⚙", user = "☺", users = "☺", eye = "◉", ["eye-off"] = "◎", crosshair = "⊕", target = "◎",
	sword = "⚔", swords = "⚔", shield = "◈", bell = "♪", info = "ⓘ", layers = "❖", folder = "▤", sliders = "☰", ["sliders-horizontal"] = "☰",
	list = "☰", ["list-checks"] = "☰", keyboard = "⌨", palette = "◐", power = "⏻", lock = "⚿", unlock = "⚿", zap = "ϟ", flame = "♨",
	heart = "♥", play = "▶", pause = "‖", check = "✔", x = "✖", plus = "✚", minus = "━", search = "⌕", globe = "◍", map = "⌖",
	wrench = "✎", code = "‹›", bug = "✱", box = "▣", tag = "⚑", flag = "⚑", clock = "◔", cloud = "☁", sun = "☀", moon = "☾", music = "♫",
	["mouse-pointer-click"] = "➤", ["toggle-right"] = "◖", ["alert-triangle"] = "⚠", ["chevrons-down"] = "⇩", loader = "◌", activity = "∿",
	fingerprint = "◉", type = "T", ["move-horizontal"] = "↔", message = "✉", ["message-square"] = "✉", menu = "☰", mx = "MX",
}

local ImgCache, ImgPending = {}, {}

local function CachePath(url)
	local hash = 5381
	for i = 1, #url do hash = (hash * 33 + url:byte(i)) % 2147483647 end
	return MX.ConfigFolder .. "/cache2/" .. hash .. "_" .. #url .. ".png"
end

local function FetchImage(url)
	local path = CachePath(url)
	local stored = url:sub(1, #MX.IconUrl) == MX.IconUrl and type(isfile) == "function" and isfile(path)
	if not stored then
		local ok, data = pcall(function() return game:HttpGet(url) end)
		if not ok or type(data) ~= "string" then return nil end
		if data:sub(2, 4) ~= "PNG" and data:sub(1, 2) ~= "\255\216" then return nil end
		EnsureFolder(MX.ConfigFolder .. "/cache2")
		if not pcall(writefile, path, data) then return nil end
	end
	local ok, asset = pcall(getcustomasset, path)
	return ok and asset or nil
end

function MX:ResolveImage(src)
	if typeof(src) == "Instance" then
		if src:IsA("Decal") or src:IsA("Texture") then return src.Texture end
		if src:IsA("ImageLabel") or src:IsA("ImageButton") then return src.Image end
		return nil
	end
	if type(src) == "table" then
		local function thumb(kind, id, px)
			id = tonumber(id)
			if not id then return nil end
			return string.format("rbxthumb://type=%s&id=%d&w=%d&h=%d", kind, id, px, px)
		end
		if src.Thumbnail ~= nil then return thumb("Asset", tonumber(src.Thumbnail) or game.PlaceId, 420) end
		if src.Decal then
			local id = tonumber(src.Decal)
			if not id then return nil end
			local key = "decal:" .. id
			if ImgCache[key] then return ImgCache[key] end
			if src.Convert ~= false then
				local ok, obj = pcall(function() return game:GetObjects("rbxassetid://" .. id)[1] end)
				if ok and obj then
					local tex
					if obj:IsA("Decal") or obj:IsA("Texture") then
						tex = obj.Texture
					elseif obj:IsA("ImageLabel") or obj:IsA("ImageButton") then
						tex = obj.Image
					end
					pcall(function() obj:Destroy() end)
					if tex and tex ~= "" then
						ImgCache[key] = tex
						return tex
					end
				end
			end
			return thumb("Asset", id, 420)
		end
		if src.Asset then return thumb("Asset", src.Asset, 420) end
		if src.Avatar ~= nil then
			local kind = ({ Head = "AvatarHeadShot", Bust = "AvatarBust", Full = "Avatar" })[src.Type or "Head"] or "AvatarHeadShot"
			return thumb(kind, tonumber(src.Avatar) or LocalPlayer.UserId, kind == "Avatar" and 352 or 150)
		end
		if src.Game ~= nil then return thumb("GameIcon", tonumber(src.Game) or game.GameId, 256) end
		if src.Group then return thumb("GroupIcon", src.Group, 150) end
		if src.Badge then return thumb("BadgeIcon", src.Badge, 150) end
		if src.Gamepass then return thumb("GamePass", src.Gamepass, 150) end
		return nil
	end
	if type(src) == "number" then return "rbxassetid://" .. src end
	if type(src) ~= "string" then return nil end
	if src:match("^%d+$") then return "rbxassetid://" .. src end
	if not src:find("^https?://") then return src end
	while ImgPending[src] do task.wait(0.05) end
	if ImgCache[src] then return ImgCache[src] end
	if not (FS.ok() and getcustomasset) then return nil end
	ImgPending[src] = true
	ImgCache[src] = FetchImage(src)
	ImgPending[src] = nil
	return ImgCache[src]
end

local ImgTicket = setmetatable({}, { __mode = "k" })
local Tinted = setmetatable({}, { __mode = "k" })

local function InstancePicture(inst)
	if inst:IsA("Decal") then return inst.Texture end
	if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then return inst.Image, inst end
	if inst:IsA("Tool") and inst.TextureId ~= "" then return inst.TextureId end
	return nil
end

local function IsSolid(inst)
	return inst:IsA("Model") or inst:IsA("BasePart") or inst:IsA("Accessory")
end

local function FindPicture(inst)
	local id, from = InstancePicture(inst)
	if id then return id, from end
	if IsSolid(inst) then return nil end
	for _, d in ipairs(inst:GetDescendants()) do
		id, from = InstancePicture(d)
		if id and id ~= "" then return id, from end
	end
	return nil
end

local function RenderModel(label, source)
	local wasArchivable = source.Archivable
	source.Archivable = true
	local ok, copy = pcall(source.Clone, source)
	source.Archivable = wasArchivable
	if not ok or not copy then return end
	for _, d in ipairs(copy:GetDescendants()) do
		if d:IsA("LuaSourceContainer") then d:Destroy() end
	end
	local model = copy
	if not copy:IsA("Model") then
		model = New("Model")
		copy.Parent = model
	end
	local view = New("ViewportFrame", { Name = "_view", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = label.ZIndex, Ambient = C3(200, 200, 200), LightColor = C3(255, 255, 255) }, label)
	model.Parent = view
	local cf, size = model:GetBoundingBox()
	local camera = New("Camera", { FieldOfView = 30 }, view)
	local distance = math.max(size.Magnitude, 0.5) / 2 / math.sin(math.rad(camera.FieldOfView / 2))
	local direction = (cf.LookVector + cf.RightVector * 0.6 + cf.UpVector * 0.35).Unit
	camera.CFrame = CFrame.lookAt(cf.Position + direction * distance, cf.Position)
	view.CurrentCamera = camera
end

function MX:SetImage(label, src, onFail)
	local ticket = (ImgTicket[label] or 0) + 1
	ImgTicket[label] = ticket
	local old = label:FindFirstChild("_view")
	if old then old:Destroy() end
	local glyph = label:FindFirstChild("_glyph")
	if glyph then glyph:Destroy() end
	label.Image = ""
	label.ImageRectOffset = Vector2.zero
	label.ImageRectSize = Vector2.zero
	if src == nil then return end
	if typeof(src) == "Instance" then
		local id, from = FindPicture(src)
		if id then
			label.Image = id
			if from then
				label.ImageRectOffset = from.ImageRectOffset
				label.ImageRectSize = from.ImageRectSize
			end
		elseif IsSolid(src) then
			RenderModel(label, src)
		end
		return
	end
	if ImgCache[src] then
		label.Image = ImgCache[src]
		return
	end
	task.spawn(function()
		local id = MX:ResolveImage(src)
		if ImgTicket[label] ~= ticket or not label.Parent then return end
		if id then
			label.Image = id
		elseif onFail then
			onFail()
		end
	end)
end

local function Picture(parent, src, props, radius)
	props = props or {}
	props.BackgroundTransparency = 1
	props.BorderSizePixel = 0
	if props.ScaleType == nil then props.ScaleType = Enum.ScaleType.Fit end
	local img = New("ImageLabel", props, parent)
	if radius then New("UICorner", { CornerRadius = UDim.new(0, radius) }, img) end
	MX:SetImage(img, src)
	return img
end

function MX:AddIcons(t)
	for k, v in pairs(t) do MX.Icons[k] = v end
end

local function MakeIcon(parent, icon, size, tok)
	if icon == nil or icon == false then return nil end
	local props = { Size = UDim2.fromOffset(size, size) }
	local named = type(icon) == "string" and not icon:match("^%d+$") and not icon:find("^rbx") and not icon:find("^https?://")
	if not named then return Picture(parent, icon, props) end
	local plain = icon:match("^%a+:(.+)$") or icon
	local glyph = Glyphs[plain] or plain:sub(1, 1):upper()
	local id = MX:GetIcon(icon)
	if not id then
		return Lbl(parent, { Text = glyph, Size = props.Size, TextSize = size - 3, TextXAlignment = CENTER, FontFace = FONT.Bold }, tok == nil and "Sub" or tok)
	end
	local colorful = id:sub(1, #MX.IconUrl + 6) == MX.IconUrl .. "color/"
	local img = Picture(parent, nil, props)
	if not colorful then
		if tok ~= false then Bind(img, { ImageColor3 = tok or "Sub" }) end
		Tinted[img] = true
	end
	MX:SetImage(img, id, function()
		Lbl(img, { Name = "_glyph", Text = glyph, Size = UDim2.fromScale(1, 1), TextSize = size - 3, TextXAlignment = CENTER, FontFace = FONT.Bold }, (not colorful and tok) or "Sub")
	end)
	return img
end

MX.RarityColors = {
	common = C3(170, 176, 188), uncommon = C3(94, 224, 120), rare = C3(70, 160, 255), epic = C3(208, 80, 255),
	legendary = C3(255, 156, 64), mythic = C3(255, 70, 90), cosmic = C3(150, 96, 255), secret = C3(255, 220, 70), prismatic = C3(90, 230, 255),
}
MX.RarityOrder = { "common", "uncommon", "rare", "epic", "legendary", "mythic", "cosmic", "secret", "prismatic" }

function MX:RarityColor(name)
	return MX.RarityColors[tostring(name or ""):lower()] or Theme.Accent
end

function MX:SetRarities(list)
	for i, entry in ipairs(list) do
		local key = tostring(entry[1]):lower()
		MX.RarityColors[key] = entry[2]
		MX.RarityOrder[i] = key
	end
	for i = #MX.RarityOrder, #list + 1, -1 do MX.RarityOrder[i] = nil end
end

local BadgeCols = { NEW = "Accent", BETA = "Warning", HOT = "Danger", FIXED = "Success", PREMIUM = "Warning" }
local function MakeBadge(parent, badge, order)
	local text, col = badge, nil
	if type(badge) == "table" then text, col = badge.Text, badge.Color end
	text = tostring(text)
	local tok = BadgeCols[text:upper()]
	local b = New("TextLabel", {
		BackgroundTransparency = 0.82, BorderSizePixel = 0, Text = text:upper(), FontFace = FONT.Bold, TextSize = TS(10),
		AutomaticSize = AX, Size = UDim2.new(0, 0, 0, 16), LayoutOrder = order or 5, TextXAlignment = CENTER,
	}, parent)
	New("UICorner", { CornerRadius = UDim.new(0, 4) }, b)
	Pad(b, 0, 5, 0, 5)
	if col then
		b.BackgroundColor3 = col
		b.TextColor3 = col
	else
		Bind(b, { BackgroundColor3 = tok or "Accent", TextColor3 = tok or "Accent" })
	end
	return b
end

MX.Icons.mx = MX.LogoId
task.spawn(function() pcall(function() game:GetService("ContentProvider"):PreloadAsync({ "rbxassetid://" .. MX.LogoId }) end) end)
local function MXLogo(parent, size)
	local holder = New("Frame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromOffset(size, size) }, parent)
	local img = New("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Image = "rbxassetid://" .. MX.LogoId, ScaleType = Enum.ScaleType.Fit }, holder)
	return holder, img
end

local PopStack = {}
function MX:ClosePopup()
	local p = table.remove(PopStack)
	if not p then return end
	if p.conn then p.conn:Disconnect() end
	if p.placement == "Drawer" and p.destroy and not MX.Dead then
		local frame, dim = p.frame, p.dim
		local at = frame.Position
		Tween(frame, { Position = UDim2.new(at.X.Scale, at.X.Offset + frame.Size.X.Offset * MX.Scale, at.Y.Scale, at.Y.Offset) }, 0.18)
		if dim then Tween(dim, { BackgroundTransparency = 1 }, 0.18) end
		task.delay(0.19, function()
			frame:Destroy()
			if dim then dim:Destroy() end
			if #PopStack == 0 then Overlay.Visible = false end
		end)
	else
		p.frame.Visible = false
		if p.destroy then p.frame:Destroy() end
		if p.dim then p.dim:Destroy() end
		if #PopStack == 0 then Overlay.Visible = false end
	end
	if p.onClose then pcall(p.onClose) end
end
function MX:CloseAllPopups()
	while #PopStack > 0 do MX:ClosePopup() end
end
local function PlacePopup(p)
	local f, a = p.frame, p.anchor
	if not a.Parent or not a:IsDescendantOf(Gui) then
		MX:ClosePopup()
		return
	end
	local ab = a.AbsolutePosition - Overlay.AbsolutePosition
	local as = a.AbsoluteSize
	local sz, vp = f.AbsoluteSize, Overlay.AbsoluteSize
	local x, y = ab.X, ab.Y + as.Y + 4
	if p.placement == "Drawer" then
		local s = MX.Scale
		local hp, hs = Vector2.zero, vp
		if p.host then hp, hs = p.host.AbsolutePosition - Overlay.AbsolutePosition, p.host.AbsoluteSize end
		local width = math.min(300, hs.X / s - 16)
		f.Size = UDim2.fromOffset(width, math.max(220, hs.Y / s - 16))
		local left = math.max(0, 1 - (os.clock() - p.born) / 0.26)
		f.Position = UDim2.fromOffset(hp.X + hs.X - (width + 8) * s + left * left * left * width * s, hp.Y + 8 * s)
		p.dim.BackgroundTransparency = 0.5 + 0.5 * left * left
		p.dim.Position = UDim2.fromOffset(hp.X, hp.Y)
		p.dim.Size = UDim2.fromOffset(hs.X, hs.Y)
		return
	end
	if p.placement == "RightBottom" or p.placement == "Right" then
		x = ab.X + as.X + 6
		if x + sz.X > vp.X - 6 then x = ab.X - sz.X - 6 end
		y = p.placement == "RightBottom" and (ab.Y + as.Y - sz.Y) or ab.Y
		if y + sz.Y > vp.Y - 6 then y = vp.Y - sz.Y - 6 end
		if y < 6 then y = 6 end
		if x < 6 then x = 6 end
		f.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
		return
	end
	if p.alignRight then x = ab.X + as.X - sz.X end
	if x + sz.X > vp.X - 6 then x = vp.X - sz.X - 6 end
	if x < 6 then x = 6 end
	if y + sz.Y > vp.Y - 6 then
		local above = ab.Y - sz.Y - 4
		if above >= 6 then y = above else y = math.max(6, vp.Y - sz.Y - 6) end
	end
	f.Position = UDim2.fromOffset(math.floor(x + 0.5), math.floor(y + 0.5))
end
function MX:ShowPopup(f, anchor, opts)
	opts = opts or {}
	for i = #PopStack, 1, -1 do
		if PopStack[i].frame == f then
			local old = table.remove(PopStack, i)
			if old.conn then old.conn:Disconnect() end
		end
	end
	local p = { frame = f, anchor = anchor, onClose = opts.OnClose, destroy = opts.Destroy, alignRight = opts.AlignRight, placement = opts.Placement, born = os.clock() }
	if p.placement == "Drawer" then
		for _, w in ipairs(MX.Windows) do
			if anchor:IsDescendantOf(w.Main) then p.host = w.Main end
		end
		p.dim = New("Frame", { BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 0.5, BorderSizePixel = 0 }, Overlay)
		New("UICorner", { CornerRadius = UDim.new(0, 10) }, p.dim)
	end
	PopStack[#PopStack + 1] = p
	f.ZIndex = 10 + #PopStack * 2
	if p.dim then p.dim.ZIndex = f.ZIndex - 1 end
	f.AnchorPoint = Vector2.zero
	f.Visible = true
	Overlay.Visible = true
	if p.placement ~= "Drawer" then
		local zoom = f:FindFirstChildOfClass("UIScale")
		if zoom then
			zoom.Scale = MX.Scale * 0.93
			Tween(zoom, { Scale = MX.Scale }, 0.16)
		end
	end
	PlacePopup(p)
	p.conn = RunService.RenderStepped:Connect(function()
		if not MX.Dead and f.Visible then PlacePopup(p) end
	end)
end
Overlay.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then MX:ClosePopup() end
end)

local function NewPopupFrame(w, h)
	local f = Box(Overlay, { Size = UDim2.new(0, w, 0, h or 0), Active = true, Visible = false }, "Card", 8, "Border")
	if not h then f.AutomaticSize = AY end
	Scaled(f)
	return f
end

local function KeyLabel(k)
	if not k then return "None" end
	if k == Enum.UserInputType.MouseButton2 then return "M2" end
	if k == Enum.UserInputType.MouseButton3 then return "M3" end
	local n = k.Name
	local map = { LeftShift = "LShift", RightShift = "RShift", LeftControl = "LCtrl", RightControl = "RCtrl", LeftAlt = "LAlt", RightAlt = "RAlt", Return = "Enter", Backspace = "Bksp", Space = "Space", Insert = "Ins", Delete = "Del", Escape = "Esc", One = "1", Two = "2", Three = "3", Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Zero = "0" }
	return map[n] or n
end

local function KeyEncode(k, mode)
	if not k and not mode then return false end
	local t = { m = mode }
	if k then
		t.k = (k.EnumType == Enum.KeyCode) and "KeyCode" or "UserInputType"
		t.n = k.Name
	end
	return t
end
local function KeyDecode(v)
	if type(v) ~= "table" then return nil, nil end
	local key
	if v.k and v.n then
		local ok, r = pcall(function() return Enum[v.k][v.n] end)
		key = ok and r or nil
	end
	return key, v.m
end

MX.Listening = false
function MX:Listen(cb)
	if MX.Listening then return end
	MX.Listening = true
	local c
	c = UIS.InputBegan:Connect(function(input)
		local t = input.UserInputType
		local result, ok = nil, false
		if t == Enum.UserInputType.Keyboard then
			ok = true
			if input.KeyCode == Enum.KeyCode.Escape then
				result = false
			elseif input.KeyCode ~= Enum.KeyCode.Backspace then
				result = input.KeyCode
			end
		elseif t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.MouseButton3 then
			ok = true
			result = t
		elseif t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.Touch then
			ok = true
			result = false
		end
		if not ok then return end
		c:Disconnect()
		task.delay(0.08, function() MX.Listening = false end)
		cb(result)
	end)
end

local function MakeBind(name, mode, key, fire, active)
	local b = { Name = name, Mode = mode, Key = key, Fire = fire, GetActive = active, Held = false }
	function b:Trigger()
		if self.Mode == "Hold" then
			self.Held = not self.Held
			pcall(self.Fire, self.Held)
		else
			pcall(self.Fire, true)
		end
	end
	function b:Release()
		if not self.Held then return end
		self.Held = false
		pcall(self.Fire, false)
	end
	function b:SetKey(k)
		self:Release()
		self.Key = k
	end
	function b:SetMode(m)
		self:Release()
		self.Mode = m
	end
	function b:Remove()
		self:Release()
		local i = table.find(MX.Binds, self)
		if i then table.remove(MX.Binds, i) end
		MX:_KeyListRefresh()
	end
	table.insert(MX.Binds, b)
	return b
end

local MenuKeys = { Enum.KeyCode.Insert, Enum.KeyCode.RightShift }
MX.MenuKeyCode = Enum.KeyCode.RightShift
function MX:SetMenuKey(k)
	MenuKeys = { Enum.KeyCode.Insert }
	if k and k ~= Enum.KeyCode.Insert then table.insert(MenuKeys, k) end
	MX.MenuKeyCode = k
end
function MX:_SetMenuKeys(t)
	MenuKeys = t
	MX.MenuKeyCode = t[2] or t[1]
end

local function IsMenuKey(k) return table.find(MenuKeys, k) ~= nil end

local function KeyMatch(input, key)
	if not key then return false end
	if key.EnumType == Enum.KeyCode then return input.KeyCode == key end
	return input.UserInputType == key
end

Conn(UIS.InputBegan, function(input, gp)
	if MX.Listening or MX.Dead then return end
	if input.UserInputType == Enum.UserInputType.Keyboard and not UIS:GetFocusedTextBox() then
		for _, k in ipairs(MenuKeys) do
			if input.KeyCode == k then
				local w = MX.Window
				if w then w:Toggle() end
				return
			end
		end
		if input.KeyCode == Enum.KeyCode.Escape and #PopStack > 0 then MX:ClosePopup() return end
	end
	if UIS:GetFocusedTextBox() then return end
	for _, b in ipairs(MX.Binds) do
		if b.Key and KeyMatch(input, b.Key) and not (gp and b.Key.EnumType == Enum.UserInputType) then
			if b.Mode == "Hold" then b.Held = true end
			pcall(b.Fire, true)
		end
	end
end)
Conn(UIS.InputEnded, function(input)
	if MX.Listening or MX.Dead then return end
	for _, b in ipairs(MX.Binds) do
		if b.Key and b.Mode == "Hold" and KeyMatch(input, b.Key) then
			b.Held = false
			pcall(b.Fire, false)
		end
	end
end)

local FpsNow = 60
do
	local frames, t0 = 0, os.clock()
	Conn(RunService.RenderStepped, function()
		frames += 1
		local n = os.clock()
		if n - t0 >= 0.5 then
			FpsNow = math.floor(frames / (n - t0) + 0.5)
			frames, t0 = 0, n
		end
	end)
end
local function PingNow()
	local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
	return ok and math.floor(v + 0.5) or 0
end
local function FpsColor(v) return v >= 50 and Theme.Success or (v >= 30 and Theme.Warning or Theme.Danger) end
local function PingColor(v) return v <= 90 and Theme.Success or (v <= 160 and Theme.Warning or Theme.Danger) end
local function Hex(c) return string.format("#%02x%02x%02x", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5)) end

local NoteTypes = { Info = "Accent", Success = "Success", Warning = "Warning", Error = "Danger" }
local NoteIcon = { Info = "info", Success = "check-circle", Warning = "alert-triangle", Error = "x-circle" }

MX.NotifyUrl = "https://raw.githubusercontent.com/yuewny/v3/main/Notify.lua"
MX.ExecutorIconUrl = "https://raw.githubusercontent.com/yuewny/v3/main/executor/"
MX.ExecutorIcons = {
	synapsez = true, delta = true, arceusx = true, real = true, potassium = true, madium = true, volcano = true, velocity = true, wave = true, xeno = true,
	codex = true, swift = true, solara = true, ronix = true, lumen = true, volt = true, vegax = true, krnl = true, cryptic = true, fluxus = true,
}
MX._notifyQueue = {}

function MX._NotifyStub()
	return { Update = function() end, Dismiss = function() end }
end

function MX:_SyncNotifyTheme()
	local p = MX._notify
	if not p then return end
	p.Renderer = function(label, src) MX:SetImage(label, src) end
	if MX.NotifyPosition and type(p.SetPosition) == "function" then pcall(p.SetPosition, p, MX.NotifyPosition) end
	if type(p.SetTheme) == "function" then
		pcall(p.SetTheme, p, { Card = Theme.Card, Border = Theme.Border, Text = Theme.Text, Sub = Theme.Sub, Info = Theme.Accent, Success = Theme.Success, Warning = Theme.Warning, Error = Theme.Danger, OnAccent = Theme.OnAccent })
	end
end

function MX:_FlushNotify()
	local p = MX._notify
	local q = MX._notifyQueue
	MX._notifyQueue = {}
	for _, item in ipairs(q) do
		if p and not item.dead then
			local ok, real = pcall(p.Send, p, item.opts)
			if ok then item.real = real end
		end
	end
end

function MX:_EnsureNotify()
	if MX._notify or MX._notifyLoading or MX._notifyFailed or MX.Dead then return end
	local prov = MX.NotifyProvider
	if type(prov) == "table" and type(prov.Send) == "function" then
		MX._notify = prov
		MX:_SyncNotifyTheme()
		MX:_FlushNotify()
		return
	end
	if type(MX.NotifyUrl) ~= "string" or MX.NotifyUrl == "" then
		MX._notifyFailed = true
		MX._notifyQueue = {}
		return
	end
	MX._notifyLoading = true
	task.spawn(function()
		local ok, lib = pcall(function()
			local body = game:HttpGet(MX.NotifyUrl)
			local fn, err = loadstring(body)
			if not fn then error(err, 0) end
			return fn()
		end)
		MX._notifyLoading = false
		if MX.Dead then
			if ok and type(lib) == "table" and type(lib.Destroy) == "function" then pcall(lib.Destroy, lib) end
			return
		end
		if ok and type(lib) == "table" and type(lib.Send) == "function" then
			MX._notify = lib
			MX:_SyncNotifyTheme()
			MX:_FlushNotify()
		else
			MX._notifyFailed = true
			MX._notifyQueue = {}
			warn("[MX] Notify module could not be loaded from " .. tostring(MX.NotifyUrl) .. ": " .. tostring(lib))
		end
	end)
end

function MX:SetNotifyUrl(url)
	MX.NotifyUrl = url
	MX._notifyFailed = false
	if MX._notify and type(MX._notify.Destroy) == "function" then pcall(MX._notify.Destroy, MX._notify) end
	MX._notify = nil
	MX:_EnsureNotify()
end

function MX:SetNotifyPosition(position)
	MX.NotifyPosition = position
	MX:_SyncNotifyTheme()
end

function MX:SetNotificationsHidden(hidden)
	MX.NotifyEnabled = not hidden
	if hidden then
		MX._notifyQueue = {}
		if MX._notify and type(MX._notify.ClearAll) == "function" then pcall(MX._notify.ClearAll, MX._notify) end
	end
end

function MX:Notify(o)
	if MX.Dead or MX.NotifyEnabled == false then return MX._NotifyStub() end
	o = type(o) == "table" and o or { Title = tostring(o) }
	if (o.Rarity and not o.Color) or (type(o.Icon) == "string" and not o.Icon:match("^%d+$") and not o.Icon:find("^rbx") and not o.Icon:find("^https?://")) then
		o = table.clone(o)
		if o.Rarity and not o.Color then o.Color = MX:RarityColor(o.Rarity) end
		if type(o.Icon) == "string" and not o.Icon:match("^%d+$") and not o.Icon:find("^rbx") and not o.Icon:find("^https?://") then
			o.Icon = MX:GetIcon(o.Icon) or o.Icon
		end
	end
	local p = MX._notify
	if p then
		local ok, real = pcall(p.Send, p, o)
		if ok and type(real) == "table" then return real end
		return MX._NotifyStub()
	end
	MX:_EnsureNotify()
	if MX._notifyFailed then return MX._NotifyStub() end
	local item = { opts = o }
	MX._notifyQueue[#MX._notifyQueue + 1] = item
	return {
		Dismiss = function()
			item.dead = true
			if item.real and item.real.Dismiss then pcall(item.real.Dismiss) end
		end,
		Update = function(n)
			if item.real and item.real.Update then pcall(item.real.Update, n) end
		end,
	}
end

for _, k in ipairs({ "Info", "Success", "Warning", "Error" }) do
	MX[k] = function(self, title, content, dur)
		return self:Notify({ Type = k, Title = title, Content = content, Duration = dur })
	end
end

local function CleanName(n) return (tostring(n or ""):gsub("[\\/:*?\"<>|]", ""):match("^%s*(.-)%s*$")) end

function MX:SaveConfig(name)
	name = CleanName(name)
	if not FS.ok() or name == "" then return false end
	EnsureFolder(MX.ConfigFolder)
	local okE, text = pcall(function() return HttpService:JSONEncode(MX:_Collect()) end)
	if not okE then return false end
	local ok = pcall(writefile, MX.ConfigFolder .. "/" .. name .. ".json", text)
	return ok
end
function MX:LoadConfig(name)
	name = CleanName(name)
	if not FS.ok() or name == "" then return false end
	local path = MX.ConfigFolder .. "/" .. name .. ".json"
	if not (isfile and isfile(path)) then return false end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	if not ok or type(data) ~= "table" then return false end
	MX:_Apply(data)
	MX.LoadedConfig = name
	MX._lastSnap = nil
	return true
end
function MX:ListConfigs()
	local out = {}
	if not FS.ok() or not listfiles then return out end
	EnsureFolder(MX.ConfigFolder)
	local ok, files = pcall(listfiles, MX.ConfigFolder)
	if not ok then return out end
	for _, f in ipairs(files) do
		local n = tostring(f):match("([^/\\]+)%.json$")
		if n then out[#out + 1] = n end
	end
	table.sort(out)
	return out
end
function MX:DeleteConfig(name)
	name = CleanName(name)
	if not (delfile and isfile) then return false end
	local p = MX.ConfigFolder .. "/" .. name .. ".json"
	if isfile(p) then return pcall(delfile, p) end
	return false
end
function MX:UniqueConfigName(base)
	local ex = {}
	for _, n in ipairs(MX:ListConfigs()) do ex[n] = true end
	if not ex[base] then return base end
	local i = 1
	while ex[base .. " (" .. i .. ")"] do i += 1 end
	return base .. " (" .. i .. ")"
end

function MX:SetGlass(v)
	MX.Glass = v and true or false
	for i = #GlassReg, 1, -1 do
		local e = GlassReg[i]
		if e.o.Parent then Tween(e.o, { BackgroundTransparency = MX.Glass and GlassAlpha(e.a) or 0 }, 0.25) else table.remove(GlassReg, i) end
	end
	if MX.Options.glass and MX.Options.glass.Value ~= MX.Glass then MX.Options.glass:Set(MX.Glass, true) end
end
function MX:GetGlass() return MX.Glass end

MX.ThemeListeners = {}
local function Watch(inst, fn)
	table.insert(MX.ThemeListeners, function(n)
		if not inst:IsDescendantOf(Gui) then return false end
		fn(n)
		return true
	end)
end

function MX:SetTheme(name, instant, keepOverride)
	local def = MX.Themes[name]
	if not def then return end
	def = MX._NormalizeTheme(def)
	MX.Themes[name] = def
	if not keepOverride then MX.AccentOverride = nil end
	if MX.AccentOverride then
		local c = {}
		for k, v in pairs(def) do c[k] = v end
		c.Accent = MX.AccentOverride
		c.OnAccent = Lum(c.Accent) > 0.62 and C3(20, 20, 24) or C3(255, 255, 255)
		def = c
	end
	MX.ThemeName = name
	local win = MX.Window
	local sweep = MX.ThemeSweep and not instant and win and win.Open
	local wx, ww = 0, 1
	if sweep then wx, ww = win.Main.AbsolutePosition.X, math.max(1, win.Main.AbsoluteSize.X) end
	local buckets = {}
	for i = #Reg, 1, -1 do
		local e = Reg[i]
		if not e.o:IsDescendantOf(Gui) then
			table.remove(Reg, i)
		else
			local b = 0
			if sweep then
				local g = e.o
				while g and not g:IsA("GuiObject") do g = g.Parent end
				if g then b = math.clamp(math.floor((g.AbsolutePosition.X - wx) / ww * 7 + 0.5), 0, 7) end
			end
			buckets[b] = buckets[b] or {}
			table.insert(buckets[b], e)
		end
	end
	for k, v in pairs(def) do Theme[k] = v end
	local function apply(list)
		for _, e in ipairs(list) do
			local v = def[e.t]
			if v ~= nil and e.o.Parent then
				local st = Active[e.o]
				if st and st[e.p] then
					st[e.p]:Cancel()
					st[e.p] = nil
				end
				pcall(function()
					if sweep then Tween(e.o, { [e.p] = v }, 0.2) else e.o[e.p] = v end
				end)
			end
		end
	end
	for b = 0, 7 do
		if buckets[b] then
			if b == 0 or not sweep then apply(buckets[b]) else task.delay(b * 0.045, function() apply(buckets[b]) end) end
		end
	end
	if MX.Options.theme and MX.Options.theme.Value ~= name then MX.Options.theme:Set(name, true) end
	if MX.Options.accent and not keepOverride then MX.Options.accent:Set(def.Accent, true) end
	for i = #MX.ThemeListeners, 1, -1 do
		local ok, alive = pcall(MX.ThemeListeners[i], name)
		if ok and alive == false then table.remove(MX.ThemeListeners, i) end
	end
	if MX.Watermark and MX.Watermark.Items then
		for _, it in ipairs(MX.Watermark.Items) do pcall(it.Update, it) end
	end
	pcall(function() MX:_KeyListRefresh() end)
	MX:_SyncNotifyTheme()
end

local LangCatalog = {
	{ "Afrikaans", "af" },
	{ "Albanian", "sq" },
	{ "Amharic", "am" },
	{ "Arabic", "ar" },
	{ "Armenian", "hy" },
	{ "Azerbaijani", "az" },
	{ "Basque", "eu" },
	{ "Belarusian", "be" },
	{ "Bengali", "bn" },
	{ "Bosnian", "bs" },
	{ "Bulgarian", "bg" },
	{ "Burmese", "my" },
	{ "Catalan", "ca" },
	{ "Cebuano", "ceb" },
	{ "Chinese", "zh-CN" },
	{ "Chinese (Traditional)", "zh-TW" },
	{ "Corsican", "co" },
	{ "Croatian", "hr" },
	{ "Czech", "cs" },
	{ "Danish", "da" },
	{ "Dutch", "nl" },
	{ "Esperanto", "eo" },
	{ "Estonian", "et" },
	{ "Filipino", "tl" },
	{ "Finnish", "fi" },
	{ "French", "fr" },
	{ "Frisian", "fy" },
	{ "Galician", "gl" },
	{ "Georgian", "ka" },
	{ "German", "de" },
	{ "Greek", "el" },
	{ "Gujarati", "gu" },
	{ "Haitian Creole", "ht" },
	{ "Hausa", "ha" },
	{ "Hawaiian", "haw" },
	{ "Hebrew", "iw" },
	{ "Hindi", "hi" },
	{ "Hmong", "hmn" },
	{ "Hungarian", "hu" },
	{ "Icelandic", "is" },
	{ "Igbo", "ig" },
	{ "Irish", "ga" },
	{ "Italian", "it" },
	{ "Japanese", "ja" },
	{ "Javanese", "jw" },
	{ "Kannada", "kn" },
	{ "Kazakh", "kk" },
	{ "Khmer", "km" },
	{ "Korean", "ko" },
	{ "Kurdish", "ku" },
	{ "Kyrgyz", "ky" },
	{ "Lao", "lo" },
	{ "Latin", "la" },
	{ "Latvian", "lv" },
	{ "Lithuanian", "lt" },
	{ "Luxembourgish", "lb" },
	{ "Macedonian", "mk" },
	{ "Malagasy", "mg" },
	{ "Malay", "ms" },
	{ "Malayalam", "ml" },
	{ "Maltese", "mt" },
	{ "Maori", "mi" },
	{ "Marathi", "mr" },
	{ "Mongolian", "mn" },
	{ "Nepali", "ne" },
	{ "Norwegian", "no" },
	{ "Nyanja", "ny" },
	{ "Pashto", "ps" },
	{ "Persian", "fa" },
	{ "Polish", "pl" },
	{ "Portuguese", "pt" },
	{ "Punjabi", "pa" },
	{ "Romanian", "ro" },
	{ "Russian", "ru" },
	{ "Samoan", "sm" },
	{ "Scots Gaelic", "gd" },
	{ "Serbian", "sr" },
	{ "Sesotho", "st" },
	{ "Shona", "sn" },
	{ "Sindhi", "sd" },
	{ "Sinhala", "si" },
	{ "Slovak", "sk" },
	{ "Slovenian", "sl" },
	{ "Somali", "so" },
	{ "Spanish", "es" },
	{ "Sundanese", "su" },
	{ "Swahili", "sw" },
	{ "Swedish", "sv" },
	{ "Tajik", "tg" },
	{ "Tamil", "ta" },
	{ "Telugu", "te" },
	{ "Thai", "th" },
	{ "Turkish", "tr" },
	{ "Ukrainian", "uk" },
	{ "Urdu", "ur" },
	{ "Uzbek", "uz" },
	{ "Vietnamese", "vi" },
	{ "Welsh", "cy" },
	{ "Xhosa", "xh" },
	{ "Yiddish", "yi" },
	{ "Yoruba", "yo" },
	{ "Zulu", "zu" },
}

local LangID = {
	["Search..."] = "Cari...",
	["Search"] = "Cari",
	["options"] = "opsi",
	["Select All"] = "Pilih Semua",
	["Deselect All"] = "Batal Semua",
	["Create Language"] = "Buat Bahasa",
	["New Language"] = "Bahasa Baru",
	["Quick Settings"] = "Pengaturan Cepat",
	["Glass"] = "Kaca",
	["See-through window"] = "Jendela transparan",
	["Watermark"] = "Watermark",
	["Keybind List"] = "Daftar Keybind",
	["Mobile Button"] = "Tombol Mobile",
	["Lock UI"] = "Kunci UI",
	["Stops windows and buttons from being moved"] = "Mencegah jendela dan tombol dipindahkan",
	["Copied"] = "Tersalin",
	["Language"] = "Bahasa",
	["Menu Scale"] = "Skala Menu",
	["Theme"] = "Tema",
	["Menu Key"] = "Tombol Menu",
	["Unload"] = "Tutup Script",
	["Auto"] = "Otomatis",
	["Settings"] = "Pengaturan",
	["Preset"] = "Preset",
	["Accent"] = "Aksen",
	["Custom Themes"] = "Tema Kustom",
	["Create"] = "Buat",
	["Delete"] = "Hapus",
	["Effects"] = "Efek",
	["Effect"] = "Efek",
	["Animation behind the menu"] = "Animasi di belakang menu",
	["Intensity"] = "Intensitas",
	["Colors of the whole UI"] = "Warna seluruh UI",
	["Configs"] = "Config",
	["Config Name:"] = "Nama Config:",
	["Type config name here..."] = "Ketik nama config di sini...",
	["Save"] = "Simpan",
	["Load"] = "Muat",
	["Refresh"] = "Segarkan",
	["Auto Load Config"] = "Muat Config Otomatis",
	["Loads the selected config on launch"] = "Memuat config terpilih saat dijalankan",
	["Auto Save"] = "Simpan Otomatis",
	["Saves the loaded config when something changes"] = "Menyimpan config yang dimuat saat ada perubahan",
	["Rename"] = "Ganti Nama",
	["Reset"] = "Reset",
	["Autoload mode"] = "Mode muat otomatis",
	["All accounts"] = "Semua akun",
	["This account"] = "Akun ini",
	["Copy code"] = "Salin kode",
	["Import"] = "Impor",
	["paste a config code..."] = "tempel kode config...",
	["no configs yet"] = "belum ada config",
	["saved"] = "tersimpan",
	["loaded"] = "dimuat",
	["auto"] = "otomatis",
	["none"] = "tidak ada",
	["more"] = "lainnya",
	["share"] = "bagikan",
	["no themes"] = "belum ada tema",
	["theme name"] = "nama tema",
	["Unload Script?"] = "Tutup Script?",
	["Stay"] = "Tetap",
	["Cancel"] = "Batal",
	["OK"] = "OK",
	["The UI closes completely. Run the script again to bring it back."] = "UI ditutup sepenuhnya. Jalankan script lagi untuk memunculkannya kembali.",
	["Rebind"] = "Atur Ulang",
	["Toggle"] = "Toggle",
	["Hold"] = "Tahan",
	["Press"] = "Tekan",
	["Clear Key"] = "Hapus Tombol",
	["Locked"] = "Terkunci",
	["Select language"] = "Pilih bahasa",
	["Keybinds"] = "Keybind",
	["Hold to delete"] = "Tahan untuk menghapus",
	["Hold to reset"] = "Tahan untuk reset",
	["Reset every option to its default"] = "Kembalikan semua opsi ke bawaan",
	["Delete selected config"] = "Hapus config terpilih",
	["Select a config first."] = "Pilih config dulu.",
	["Config"] = "Config",
	["Custom Theme"] = "Tema Kustom",
	["Saved"] = "Tersimpan",
	["Loaded"] = "Dimuat",
	["Theme Name"] = "Nama Tema",
	["Create Theme"] = "Buat Tema",
	["Delete Theme"] = "Hapus Tema",
	["Name"] = "Nama",
	["Home"] = "Beranda",
	["Language added"] = "Bahasa ditambahkan",
}

MX.Lang.Dict.Indonesia = LangID
for _, l in ipairs(LangCatalog) do MX.Lang.Codes[l[1]] = l[2] end
MX.AutoTranslate = true

local function ReadJson(path)
	if not (FS.ok() and isfile and isfile(path)) then return nil end
	local ok, data = pcall(function() return HttpService:JSONDecode(readfile(path)) end)
	return ok and data or nil
end
local function WriteJson(path, data)
	if not FS.ok() then return false end
	EnsureFolder(MX.ConfigFolder)
	return pcall(writefile, path, HttpService:JSONEncode(data))
end

local function SaveLangState()
	WriteJson(MX.ConfigFolder .. "/language.json", { current = MX.Lang.Current, list = MX.Lang.List, auto = MX.Lang.Auto == true })
end
local function SaveLangDict(name)
	local d = MX.Lang.Dict[name]
	if not d then return end
	local out = {}
	for k, v in pairs(d) do
		if (name ~= "Indonesia" or LangID[k] == nil) and type(v) == "string" then out[k] = v end
	end
	WriteJson(MX.ConfigFolder .. "/lang_" .. CleanName(name) .. ".json", out)
end
local function LoadLangDict(name)
	local d = MX.Lang.Dict[name]
	if not d then
		d = {}
		MX.Lang.Dict[name] = d
	end
	local cached = ReadJson(MX.ConfigFolder .. "/lang_" .. CleanName(name) .. ".json")
	if cached then
		for k, v in pairs(cached) do
			if d[k] == nil and type(v) == "string" then d[k] = v end
		end
	end
	return d
end

function MX:GetLanguages() return MX.Lang.List end
function MX:GetLanguage() return MX.Lang.Current end
function MX:AvailableLanguages()
	local out = {}
	for _, l in ipairs(LangCatalog) do
		if not table.find(MX.Lang.List, l[1]) then out[#out + 1] = l[1] end
	end
	return out
end
function MX:AddTranslations(lang, dict)
	local d = MX.Lang.Dict[lang]
	if not d then
		d = {}
		MX.Lang.Dict[lang] = d
	end
	for k, v in pairs(dict) do d[k] = v end
	if not table.find(MX.Lang.List, lang) then table.insert(MX.Lang.List, lang) end
	if MX.Lang.Current == lang then MX:_ApplyLang() end
end
function MX:AddLanguage(name, code)
	if code then MX.Lang.Codes[name] = code end
	if not table.find(MX.Lang.List, name) then table.insert(MX.Lang.List, name) end
	SaveLangState()
end
function MX:_ApplyLang()
	for i = #TrReg, 1, -1 do
		local e = TrReg[i]
		if e.o.Parent and e.o:IsDescendantOf(Gui) then
			e.o[e.p] = MX:T(e.k)
		else
			table.remove(TrReg, i)
		end
	end
	for _, f in ipairs(MX.Lang.Listeners) do pcall(f, MX.Lang.Current) end
end

local function Translate(code, texts)
	local function single(text)
		local url = "https://translate.googleapis.com/translate_a/single?client=gtx&sl=en&tl=" .. code .. "&dt=t&q=" .. HttpService:UrlEncode(text)
		local ok, body = pcall(function() return game:HttpGet(url) end)
		if not ok or type(body) ~= "string" then return nil end
		local ok2, data = pcall(function() return HttpService:JSONDecode(body) end)
		if not ok2 or type(data) ~= "table" or type(data[1]) ~= "table" then return nil end
		local out = ""
		for _, seg in ipairs(data[1]) do
			if type(seg) == "table" and type(seg[1]) == "string" then out ..= seg[1] end
		end
		return out
	end
	local clean = {}
	for i, t in ipairs(texts) do clean[i] = (t:gsub("[\r\n]+", " ")) end
	local joined = single(table.concat(clean, "\n"))
	if joined then
		local lines = string.split(joined, "\n")
		if #lines == #texts + 1 and lines[#lines] == "" then table.remove(lines) end
		if #lines == #texts then
			for i, l in ipairs(lines) do lines[i] = l:match("^%s*(.-)%s*$") end
			return lines
		end
	end
	local out = {}
	for i, t in ipairs(clean) do
		local r = single(t)
		if not r then return #out > 0 and out or nil end
		out[i] = r:match("^%s*(.-)%s*$")
	end
	return out
end
MX._Translate = Translate

local LangRun = 0
local LangWarned = false
function MX:_TranslateMissing(name)
	local code = MX.Lang.Codes[name]
	if not code or name == "English" or not MX.AutoTranslate then return end
	local d = LoadLangDict(name)
	local missing = {}
	for k in pairs(TrKeys) do
		if d[k] == nil then missing[#missing + 1] = k end
	end
	if #missing == 0 then return end
	table.sort(missing)
	LangRun += 1
	local my = LangRun
	task.spawn(function()
		local i = 1
		local failed = false
		while i <= #missing and MX.Lang.Current == name and my == LangRun and not MX.Dead do
			local batch, chars = {}, 0
			while i <= #missing and #batch < 30 and chars < 1200 do
				batch[#batch + 1] = missing[i]
				chars += #missing[i]
				i += 1
			end
			local res = Translate(code, batch)
			if not res then
				failed = true
				break
			end
			for j, k in ipairs(batch) do
				if res[j] and res[j] ~= "" then d[k] = res[j] else d[k] = k end
			end
			MX:_ApplyLang()
			task.wait(0.15)
		end
		SaveLangDict(name)
		if failed and not LangWarned then
			LangWarned = true
			MX:Notify({ Type = "Warning", Title = "Translation", Content = "Online translation is not reachable. Built-in texts still work.", Duration = 4 })
		end
	end)
end

function MX:SetLanguage(name)
	if not table.find(MX.Lang.List, name) then return false end
	MX.Lang.Current = name
	MX.Lang.Auto = false
	LoadLangDict(name)
	MX:_ApplyLang()
	SaveLangState()
	if name ~= "English" then MX:_TranslateMissing(name) end
	return true
end

do
	local st = ReadJson(MX.ConfigFolder .. "/language.json")
	if st and type(st.list) == "table" then
		for _, n in ipairs(st.list) do
			if type(n) == "string" and MX.Lang.Codes[n] and not table.find(MX.Lang.List, n) then table.insert(MX.Lang.List, n) end
		end
		if type(st.current) == "string" and table.find(MX.Lang.List, st.current) then
			MX.Lang.Current = st.current
			MX.Lang.Auto = st.auto == true
			LoadLangDict(st.current)
		end
	end
end

MX.CustomThemes = {}
MX.CustomListeners = {}
local function EncTheme(def)
	local t = {}
	for k, v in pairs(def) do
		if typeof(v) == "Color3" then t[k] = { v.R, v.G, v.B } end
	end
	return t
end
local function DecTheme(t)
	local d = {}
	for k, v in pairs(t) do
		if type(v) == "table" and #v == 3 then d[k] = Color3.new(v[1], v[2], v[3]) end
	end
	return d
end
function MX:GetCustomThemes()
	local out = {}
	for n in pairs(MX.CustomThemes) do out[#out + 1] = n end
	table.sort(out)
	return out
end
function MX:_SaveThemes()
	local out = {}
	for n in pairs(MX.CustomThemes) do out[n] = EncTheme(MX.Themes[n]) end
	WriteJson(MX.ConfigFolder .. "/themes.json", out)
	for _, f in ipairs(MX.CustomListeners) do pcall(f) end
end
function MX:LoadCustomThemes()
	local data = ReadJson(MX.ConfigFolder .. "/themes.json")
	if not data then return end
	for n, t in pairs(data) do
		local d = DecTheme(t)
		if d.Accent and d.Text and (d.Window or d.Card) then
			d = MX._NormalizeTheme(d)
			MX.Themes[n] = d
			MX.CustomThemes[n] = true
		end
	end
	for _, f in ipairs(MX.CustomListeners) do pcall(f) end
end
function MX:CreateTheme(name)
	name = CleanName(name)
	if name == "" then return nil end
	if MX.Themes[name] and not MX.CustomThemes[name] then name = name .. " Custom" end
	local def = {}
	for k, v in pairs(MX.Theme) do def[k] = v end
	MX.Themes[name] = def
	MX.CustomThemes[name] = true
	MX:_SaveThemes()
	return name
end
function MX:DeleteTheme(name)
	if not MX.CustomThemes[name] then return false end
	MX.CustomThemes[name] = nil
	MX.Themes[name] = nil
	MX:_SaveThemes()
	if MX.ThemeName == name then MX:SetTheme("Mono") end
	return true
end
function MX:SetAccent(c)
	MX.AccentOverride = c
	MX:SetTheme(MX.ThemeName, true, true)
end
MX:LoadCustomThemes()

local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local function b64enc(data)
	local out = {}
	for i = 1, #data, 3 do
		local a, b, c = data:byte(i, i + 2)
		local n = a * 65536 + (b or 0) * 256 + (c or 0)
		local c1, c2, c3, c4 = math.floor(n / 262144) % 64, math.floor(n / 4096) % 64, math.floor(n / 64) % 64, n % 64
		out[#out + 1] = B64:sub(c1 + 1, c1 + 1) .. B64:sub(c2 + 1, c2 + 1) .. (b and B64:sub(c3 + 1, c3 + 1) or "=") .. (c and B64:sub(c4 + 1, c4 + 1) or "=")
	end
	return table.concat(out)
end
local function b64dec(s)
	s = s:gsub("[^%w%+/=]", "")
	local rev = {}
	for i = 1, 64 do rev[B64:sub(i, i)] = i - 1 end
	local out = {}
	for i = 1, #s, 4 do
		local c1, c2, c3, c4 = s:sub(i, i), s:sub(i + 1, i + 1), s:sub(i + 2, i + 2), s:sub(i + 3, i + 3)
		local n = (rev[c1] or 0) * 262144 + (rev[c2] or 0) * 4096 + (rev[c3] or 0) * 64 + (rev[c4] or 0)
		out[#out + 1] = string.char(math.floor(n / 65536) % 256)
		if c3 ~= "=" and c3 ~= "" then out[#out + 1] = string.char(math.floor(n / 256) % 256) end
		if c4 ~= "=" and c4 ~= "" then out[#out + 1] = string.char(n % 256) end
	end
	return table.concat(out)
end
MX._b64enc, MX._b64dec = b64enc, b64dec

function MX:SetIgnoreFlags(list)
	for _, f in ipairs(list or {}) do MX._ignore[f] = true end
end
function MX:_Collect()
	local data = {}
	for flag, v in pairs(MX._pending) do data[flag] = v end
	for flag in pairs(MX._ignore) do data[flag] = nil end
	for flag, obj in pairs(MX.Options) do
		if flag:sub(1, 1) ~= "_" and not MX._ignore[flag] and obj.Serialize then
			local ok, v = pcall(obj.Serialize, obj)
			if ok then data[flag] = v end
		end
	end
	return data
end
function MX:_Apply(data)
	MX._pending = {}
	local rank = { Dropdown = 1, MultiSelect = 1, Slider = 2, NumberInput = 2, Textbox = 3, ColorPicker = 4, Keybind = 5, Toggle = 6 }
	local queue = {}
	for flag, v in pairs(data) do
		if not MX._ignore[flag] then
			local obj = MX.Options[flag]
			if obj and obj.Deserialize then
				queue[#queue + 1] = { flag = flag, obj = obj, v = v, rank = rank[obj.Type] or 0 }
			elseif obj == nil then
				MX._pending[flag] = v
			end
		end
	end
	table.sort(queue, function(a, b)
		if a.rank ~= b.rank then return a.rank < b.rank end
		return a.flag < b.flag
	end)
	for _, q in ipairs(queue) do pcall(q.obj.Deserialize, q.obj, q.v) end
end
function MX:_Snapshot()
	local data = MX:_Collect()
	local keys = {}
	for k in pairs(data) do keys[#keys + 1] = k end
	table.sort(keys)
	local parts = {}
	for _, k in ipairs(keys) do parts[#parts + 1] = k .. "=" .. HttpService:JSONEncode({ data[k] }) end
	return table.concat(parts, ";")
end
function MX:ExportConfig(name)
	local data
	if name and name ~= "" then
		data = ReadJson(MX.ConfigFolder .. "/" .. CleanName(name) .. ".json")
	end
	data = data or MX:_Collect()
	data.webhook_url, data.webhook_user = nil, nil
	return "MXCFG1:" .. b64enc(HttpService:JSONEncode(data))
end
function MX:ImportConfig(code, name)
	code = tostring(code or ""):gsub("%s", "")
	local body = code:match("^MXCFG1:(.+)$")
	if not body then return nil, "invalid code" end
	local ok, data = pcall(function() return HttpService:JSONDecode(b64dec(body)) end)
	if not ok or type(data) ~= "table" then return nil, "invalid code" end
	name = MX:UniqueConfigName(CleanName(name) ~= "" and CleanName(name) or "imported")
	if not WriteJson(MX.ConfigFolder .. "/" .. name .. ".json", data) then return nil, "could not write" end
	return name
end
function MX:RenameConfig(old, new)
	old, new = CleanName(old), CleanName(new)
	if old == "" or new == "" or old == new then return false end
	local data = ReadJson(MX.ConfigFolder .. "/" .. old .. ".json")
	if not data then return false end
	if not WriteJson(MX.ConfigFolder .. "/" .. new .. ".json", data) then return false end
	MX:DeleteConfig(old)
	if MX.LoadedConfig == old then MX.LoadedConfig = new end
	if MX:GetAutoLoad() == old then MX:SetAutoLoad(new) end
	return true
end
function MX:ResetOptions()
	local data = {}
	for flag, obj in pairs(MX.Options) do
		if flag:sub(1, 1) ~= "_" and obj._def ~= nil and obj.Deserialize then data[flag] = obj._def end
	end
	MX:_Apply(data)
end

MX.AutoSave = false
MX.LoadedConfig = nil
do
	local p = MX.ConfigFolder .. "/autosave.txt"
	if FS.ok() and isfile and isfile(p) then
		local ok, s = pcall(readfile, p)
		MX.AutoSave = ok and s == "1"
	end
end
function MX:SetAutoSave(v)
	MX.AutoSave = v and true or false
	if FS.ok() then
		EnsureFolder(MX.ConfigFolder)
		pcall(writefile, MX.ConfigFolder .. "/autosave.txt", MX.AutoSave and "1" or "0")
	end
	MX._lastSnap = nil
end
function MX:_AutoSaveTick()
	if not MX.AutoSave or not MX.LoadedConfig then
		MX._lastSnap = nil
		return
	end
	local snap = MX:_Snapshot()
	if MX._lastSnap ~= nil and snap ~= MX._lastSnap then MX:SaveConfig(MX.LoadedConfig) end
	MX._lastSnap = snap
end
task.spawn(function()
	while not MX.Dead do
		task.wait(2.5)
		MX:_AutoSaveTick()
	end
end)

MX.AutoMode = "All accounts"
do
	local p = MX.ConfigFolder .. "/autoload_mode.txt"
	if FS.ok() and isfile and isfile(p) then
		local ok, s = pcall(readfile, p)
		if ok and (s == "This account" or s == "All accounts") then MX.AutoMode = s end
	end
end
local function AutoPath(account)
	return MX.ConfigFolder .. (account and ("/autoload_" .. LocalPlayer.UserId .. ".txt") or "/autoload.txt")
end
function MX:SetAutoMode(m)
	MX.AutoMode = m == "This account" and m or "All accounts"
	if FS.ok() then
		EnsureFolder(MX.ConfigFolder)
		pcall(writefile, MX.ConfigFolder .. "/autoload_mode.txt", MX.AutoMode)
	end
end
function MX:SetAutoLoad(name)
	if not FS.ok() then return end
	EnsureFolder(MX.ConfigFolder)
	pcall(writefile, AutoPath(MX.AutoMode == "This account"), name or "")
end
function MX:GetAutoLoad()
	if not (FS.ok() and isfile) then return nil end
	for _, acc in ipairs({ true, false }) do
		local p = AutoPath(acc)
		if isfile(p) then
			local ok, s = pcall(readfile, p)
			if ok and s ~= "" then return s end
		end
	end
	return nil
end
function MX:LoadAutoConfig()
	local n = MX:GetAutoLoad()
	if n then return MX:LoadConfig(n) end
	return false
end


local Container = {}
local ContainerMT = { __index = Container }
local ListPopup

function Container:_Order()
	self._n = (self._n or 0) + 1
	return self._n
end
function Container:_Reg(title, row)
	local w = self.Win
	if w and not self.NoIndex and title and title ~= "" then
		w.Index[#w.Index + 1] = { title = title, row = row, cont = self }
	end
end
function Container:_Child(content)
	return setmetatable({ Content = content, Win = self.Win, Owner = self.Owner, SecObj = self.SecObj, SecTitle = self.SecTitle, NoIndex = self.NoIndex, Up = self }, ContainerMT)
end

local function FlatRow(parent, props)
	local row = Box(parent, props, nil, 6)
	Bind(row, { BackgroundColor3 = "Hover" })
	return row
end

local function Divider(row, props)
	local line = Box(row, props, "Border")
	line.BackgroundTransparency = 0.4
	return line
end

local function MakeRow(self, o, ctlW)
	local hasDesc = o.Description ~= nil and o.Description ~= ""
	local row = FlatRow(self.Content, { Size = UDim2.new(1, 0, 0, RH + 4), LayoutOrder = self:_Order() })
	if hasDesc then row.AutomaticSize = AY end
	local left = 8
	if o.RowIcon then
		local icon = MakeIcon(row, o.RowIcon, 16, "Accent")
		icon.AnchorPoint = Vector2.new(0, 0.5)
		icon.Position = UDim2.new(0, 8, 0.5, 0)
		left = 32
	end
	local info = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, left, 0, 0), Size = UDim2.new(1, -(ctlW + left + 16), hasDesc and 0 or 1, 0), ClipsDescendants = true }, row)
	if hasDesc then
		info.AutomaticSize = AY
		Pad(info, 7, 0, 8, 0)
		List(info, 2)
	else
		List(info, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	end
	local ctl = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 0), Size = UDim2.new(0, ctlW, 1, 0), ZIndex = 3 }, row)
	List(ctl, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	Divider(row, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 8, 1, 0), Size = UDim2.new(1, -16, 0, 1) })
	return row, ctl, info
end

local function IsPremium(o)
	return o.Premium or (o.Locked and tostring(o.LockedReason or ""):lower():find("premium") ~= nil)
end

local function Titles(info, o)
	local th = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TS(14) + 4), LayoutOrder = 1 }, info)
	List(th, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local badged = o.Badge ~= nil or IsPremium(o)
	local t = Lbl(th, { Text = tostring(o.Title or o.Name or ""), AutomaticSize = badged and AX or Enum.AutomaticSize.None, Size = badged and UDim2.new(0, 0, 1, 0) or UDim2.fromScale(1, 1), FontFace = FONT.Row, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Tr = true })
	if o.Badge then MakeBadge(th, o.Badge, 2) end
	if IsPremium(o) then MakeBadge(th, "PREMIUM", 3) end
	if badged then
		local cap = New("UISizeConstraint", { MaxSize = Vector2.new(math.huge, math.huge) }, t)
		local function fit()
			local used = 0
			for _, c in ipairs(th:GetChildren()) do
				if c:IsA("GuiObject") and c ~= t then used += c.AbsoluteSize.X + 6 end
			end
			cap.MaxSize = Vector2.new(math.max(24, th.AbsoluteSize.X - used), math.huge)
		end
		th:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
		task.defer(fit)
	end
	local d
	if o.Description and o.Description ~= "" then
		d = Lbl(info, { Text = tostring(o.Description), TextSize = 12, FontFace = FONT.Reg, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Tr = true }, "Sub")
	end
	return t, d
end

local function Stacked(self, o)
	local row = FlatRow(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() })
	Pad(row, 6, 8, 0, 8)
	List(row, 6)
	Divider(row, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 99 })
	return row
end

local function Flagged(o, obj)
	if o.Flag then
		MX.Options[o.Flag] = obj
		MX.Flags[o.Flag] = obj:Get()
		if obj.Serialize then
			local ok, v = pcall(obj.Serialize, obj)
			if ok then obj._def = v end
		end
	end
end

local function Lockable(obj, row, o)
	local cover = Box(row, { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 0.5, ZIndex = 8, Visible = false, Active = true }, "Window", 6)
	obj.Locked = false
	obj.LockedReason = o.LockedReason
	function obj:SetLocked(v, r)
		self.Locked = v and true or false
		if r ~= nil then self.LockedReason = r end
		cover.Visible = self.Locked
	end
	function obj:IsLocked() return self.Locked end
	function obj:SetLockedReason(r) self.LockedReason = r end
	cover.InputBegan:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1) and obj.LockedReason then
			MX:Notify({ Type = "Warning", Title = "Locked", Content = obj.LockedReason, Duration = 2 })
		end
	end)
	if o.Locked then obj:SetLocked(true) end
end

local function Finish(self, o, obj, row)
	Lockable(obj, row, o)
	Flagged(o, obj)
	self:_Reg(o.Title or o.Name, row)
	obj.Row = row
	if obj.Type == "Toggle" then MX:_Feature(self, o, obj) end
	return obj
end

function Container:AddParagraph(o)
	o = o or {}
	local row = Stacked(self, {})
	local t, te = Lbl(row, { Text = tostring(o.Title or ""), FontFace = FONT.Bold, TextSize = 14, Size = UDim2.new(1, 0, 0, TS(14) + 4), LayoutOrder = 1, Tr = true })
	local c, ce = Lbl(row, { Text = tostring(o.Content or ""), FontFace = FONT.Reg, TextSize = 13, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Tr = true }, "Sub")
	local obj = {}
	function obj:Set(title, content)
		if title then TrSet(te, tostring(title)) end
		if content then TrSet(ce, tostring(content)) end
	end
	self:_Reg(o.Title, row)
	return obj
end

function Container:AddCopyField(o)
	o = o or {}
	local row, ctl, info = MakeRow(self, o, 70)
	Titles(info, o)
	local b = Box(ctl, { Size = UDim2.new(0, 64, 0, Touch and 28 or 24) }, "Accent", 5)
	Lbl(b, { Text = o.ButtonText or "Copy", Size = UDim2.fromScale(1, 1), TextSize = 13, TextXAlignment = CENTER }, "OnAccent")
	local h = Hit(b, 4)
	Tap(h, function()
		local ok = Copy(o.Value or "")
		MX:Notify({ Type = ok and "Success" or "Warning", Title = ok and "Copied" or "Not Supported", Content = ok and tostring(o.Value) or "Your executor has no clipboard.", Duration = 2 })
	end)
	self:_Reg(o.Title, row)
	local obj = {}
	function obj:SetVisible(v) row.Visible = v end
	return obj
end

local function Spinner(parent, order)
	local sp = Box(parent, { Size = UDim2.fromOffset(14, 14), Visible = false, LayoutOrder = order or 0 }, nil, 7)
	local st = New("UIStroke", { Thickness = 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, sp)
	Bind(st, { Color = "Accent" })
	local g = New("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(0.5, 0), NumberSequenceKeypoint.new(0.51, 1), NumberSequenceKeypoint.new(1, 1) }) }, st)
	local tw
	return sp, function(on)
		sp.Visible = on
		if tw then tw:Cancel() tw = nil end
		if on then
			g.Rotation = 0
			tw = TweenService:Create(g, TweenInfo.new(0.8, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1), { Rotation = 360 })
			tw:Play()
		end
	end
end

function Container:AddButton(o, cb)
	if type(o) == "string" then o = { Title = o, Callback = type(cb) == "function" and cb or nil } end
	local row, ctl, info = MakeRow(self, o, 92)
	Titles(info, o)
	local pill = Box(ctl, { Size = UDim2.fromOffset(68, 22), LayoutOrder = 2, BackgroundTransparency = 0 }, o.Danger and "Danger" or "Accent", 8)
	pill.BackgroundTransparency = o.Danger and 0.8 or 0.74
	New("UIStroke", { Thickness = 1, Transparency = 0.45, Color = o.Danger and Theme.Danger or Theme.Accent, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, pill)
	local pillText = Lbl(pill, { Text = tostring(o.ButtonText or "Run"), Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Strong, Tr = not o.NoTr or nil }, o.Danger and "Danger" or "Text")
	New("UIStroke", { Thickness = 1, Color = C3(12, 8, 14), Transparency = 0.45 }, pillText)
	local function fit()
		local width = pillText.TextBounds and pillText.TextBounds.X or 32
		pill.Size = UDim2.fromOffset(math.max(68, width + 24), pill.Size.Y.Offset)
	end
	pillText:GetPropertyChangedSignal("TextBounds"):Connect(fit)
	fit()
	Watch(pill, function()
		local stroke = pill:FindFirstChildOfClass("UIStroke")
		if stroke then stroke.Color = o.Danger and Theme.Danger or Theme.Accent end
	end)
	local _, spin = Spinner(ctl, 1)
	local fill = Box(row, { Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 0.7, Visible = false, ZIndex = 1 }, "Accent", 6)
	local hit = Hit(row, 2)
	local obj = { Type = "Button", Loading = false, _auto = false }
	local dur = (type(o.Hold) == "number" and o.Hold) or o.HoldTime or (o.Hold and 1.2) or nil
	local function flash()
		Tween(row, { BackgroundColor3 = Theme.Danger, BackgroundTransparency = 0.4 }, 0.1)
		task.delay(0.35, function()
			if row.Parent then Tween(row, { BackgroundTransparency = 1 }, 0.25) end
		end)
	end
	function obj:SetLoading(v)
		self.Loading = v and true or false
		spin(self.Loading)
		pill.Visible = not self.Loading
	end
	function obj:IsLoading() return self.Loading end
	local function fire()
		if obj.Loading or obj.Locked then return end
		local done = false
		task.spawn(function()
			local ok, err = pcall(o.Callback or function() end)
			done = true
			if not ok then
				warn("[MX] " .. tostring(err))
				flash()
			end
			if obj._auto then
				obj._auto = false
				obj:SetLoading(false)
			end
		end)
		task.delay(0.15, function()
			if not done and not obj.Loading then
				obj._auto = true
				obj:SetLoading(true)
			end
		end)
	end
	Hover(hit, row, nil, "Hover")
	local pillScale = New("UIScale", {}, pill)
	local restTransparency = pill.BackgroundTransparency
	hit.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		Tween(pillScale, { Scale = 0.88 }, 0.06)
		Tween(pill, { BackgroundTransparency = 0.3 }, 0.06)
	end)
	hit.InputEnded:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		Tween(pillScale, { Scale = 1 }, 0.16, Enum.EasingStyle.Back)
		Tween(pill, { BackgroundTransparency = restTransparency }, 0.2)
	end)
	if dur then
		local holding = false
		hit.InputBegan:Connect(function(i)
			if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) and not obj.Loading and not obj.Locked then
				holding = true
				fill.Visible = true
				local t0 = os.clock()
				task.spawn(function()
					while holding do
						local p = math.clamp((os.clock() - t0) / dur, 0, 1)
						fill.Size = UDim2.new(p, 0, 1, 0)
						if p >= 1 then
							holding = false
							fire()
							break
						end
						RunService.Heartbeat:Wait()
					end
					Tween(fill, { Size = UDim2.new(0, 0, 1, 0) }, 0.2)
					task.delay(0.22, function() fill.Visible = false end)
				end)
			end
		end)
		hit.InputEnded:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then holding = false end
		end)
		hit.MouseLeave:Connect(function() holding = false end)
	else
		Tap(hit, fire)
	end
	if o.Loading then obj:SetLoading(true) end
	Lockable(obj, row, o)
	self:_Reg(o.Title, row)
	obj.Row = row
	obj.Pill = pill
	obj.Fire = fire
	function obj:SetButtonText(t) pillText.Text = tostring(t) end
	MX:_Feature(self, o, obj)
	return obj
end

local function KeyCap(parent, key, onSet, order, modeApi)
	local b = Box(parent, { Size = UDim2.new(0, 0, 0, 22), AutomaticSize = AX, LayoutOrder = order or 1 }, "Card", 5, "Border")
	Pad(b, 0, 6, 0, 6)
	local l = Lbl(b, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Mono, TextXAlignment = CENTER }, "Sub")
	local h = Hit(b, 4)
	local cap = { Key = key }
	local function paint() l.Text = "[" .. KeyLabel(cap.Key) .. "]" end
	function cap:Set(k)
		self.Key = k
		paint()
	end
	local function listen()
		if MX.Listening then return end
		l.Text = "[...]"
		l.TextColor3 = Theme.Accent
		MX:Listen(function(r)
			l.TextColor3 = Theme.Sub
			if r == false then paint() return end
			if modeApi and r and IsMenuKey(r) then
				paint()
				MX:Warning("Keybind", KeyLabel(r) .. " is used to open the menu")
				return
			end
			cap.Key = r
			paint()
			onSet(r)
		end)
	end
	local function menu()
		local vals = {}
		if UIS.KeyboardEnabled then table.insert(vals, "Rebind") end
		if modeApi then
			for _, m in ipairs(modeApi.Modes) do table.insert(vals, m) end
		end
		table.insert(vals, "Clear Key")
		ListPopup(b, {
			Values = vals, Search = false, Width = 120,
			IsSel = function(v) return modeApi ~= nil and modeApi.Get() == v end,
			OnPick = function(v)
				if v == "Rebind" then
					task.defer(listen)
				elseif v == "Clear Key" then
					cap.Key = nil
					paint()
					onSet(nil)
				else
					modeApi.Set(v)
					paint()
				end
			end,
		})
	end
	Tap(h, function()
		if UIS.KeyboardEnabled then listen() else menu() end
	end)
	h.MouseButton2Click:Connect(menu)
	paint()
	return b, cap
end

local function NewColorPicker(o)
	local c = o.Default or C3(255, 255, 255)
	local h, s, v = c:ToHSV()
	local cp = { Type = "ColorPicker", H = h, S = s, V = v, A = o.DefaultAlpha or 1, Rainbow = false, Speed = o.RainbowSpeed or 0.25, Watchers = {}, Title = o.Title, NoRainbow = o.NoRainbow }
	function cp:Get() return Color3.fromHSV(self.H, self.S, self.V) end
	function cp:GetAlpha() return self.A end
	function cp:GetRainbow() return self.Rainbow end
	function cp:_Fire(silent)
		local col = self:Get()
		if o.Flag then
			MX.Flags[o.Flag] = col
			MX.Flags[o.Flag .. "_alpha"] = self.A
			MX.Flags[o.Flag .. "_rainbow"] = self.Rainbow
		end
		for _, w in ipairs(self.Watchers) do w() end
		if not silent and o.Callback then MX._Run(o.Callback, col, self.A) end
	end
	function cp:Set(color, silent)
		self.H, self.S, self.V = color:ToHSV()
		self:_Fire(silent)
	end
	function cp:SetAlpha(a, silent)
		self.A = math.clamp(a, 0, 1)
		self:_Fire(silent)
	end
	function cp:SetRainbow(b, silent)
		b = b and true or false
		if self.Rainbow == b then return end
		self.Rainbow = b
		if self._rb then self._rb:Disconnect() self._rb = nil end
		if b then
			self._rb = Conn(RunService.Heartbeat, function(dt)
				self.H = (self.H + dt * self.Speed) % 1
				self:_Fire()
			end)
		end
		self:_Fire(silent)
		if not silent and o.RainbowCallback then MX._Run(o.RainbowCallback, b) end
	end
	function cp:Serialize()
		return { r = self.H, s = self.S, v = self.V, a = self.A, rb = self.Rainbow }
	end
	function cp:Deserialize(d)
		if type(d) ~= "table" then return end
		self.H, self.S, self.V = d.r or self.H, d.s or self.S, d.v or self.V
		self.A = d.a or self.A
		self:SetRainbow(d.rb, true)
		self:_Fire()
	end
	if o.Flag then
		MX.Options[o.Flag] = cp
		MX.Flags[o.Flag] = cp:Get()
		MX.Flags[o.Flag .. "_alpha"] = cp.A
		MX.Flags[o.Flag .. "_rainbow"] = false
	end
	if o.Rainbow then cp:SetRainbow(true, true) end
	cp._def = cp:Serialize()
	return cp
end

local RainbowSeq = ColorSequence.new({
	ColorSequenceKeypoint.new(0, C3(255, 0, 0)), ColorSequenceKeypoint.new(1 / 6, C3(255, 255, 0)), ColorSequenceKeypoint.new(2 / 6, C3(0, 255, 0)),
	ColorSequenceKeypoint.new(3 / 6, C3(0, 255, 255)), ColorSequenceKeypoint.new(4 / 6, C3(0, 0, 255)), ColorSequenceKeypoint.new(5 / 6, C3(255, 0, 255)), ColorSequenceKeypoint.new(1, C3(255, 0, 0)),
})

local function BuildPicker(cp)
	local f = NewPopupFrame(226, nil)
	Pad(f, 10, 10, 10, 10)
	List(f, 8)
	Lbl(f, { Text = tostring(cp.Title or "Color"), FontFace = FONT.Bold, TextSize = 13, Size = UDim2.new(1, 0, 0, 16), LayoutOrder = 1 })
	local sv = New("Frame", { Size = UDim2.new(1, 0, 0, 120), BorderSizePixel = 0, LayoutOrder = 2, ClipsDescendants = true }, f)
	New("UICorner", { CornerRadius = UDim.new(0, 5) }, sv)
	local wh = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0 }, sv)
	New("UIGradient", { Transparency = NumberSequence.new(0, 1) }, wh)
	local bl = New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = C3(0, 0, 0), BorderSizePixel = 0 }, sv)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }, bl)
	local cur = New("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 4 }, sv)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, cur)
	New("UIStroke", { Thickness = 2, Color = C3(255, 255, 255) }, cur)
	local hue = New("Frame", { Size = UDim2.new(1, 0, 0, 14), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0, LayoutOrder = 3 }, f)
	New("UICorner", { CornerRadius = UDim.new(0, 5) }, hue)
	New("UIGradient", { Color = RainbowSeq }, hue)
	local hcur = New("Frame", { Size = UDim2.new(0, 4, 1, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0, ZIndex = 4 }, hue)
	New("UICorner", { CornerRadius = UDim.new(0, 2) }, hcur)
	New("UIStroke", { Thickness = 1, Color = C3(0, 0, 0), Transparency = 0.5 }, hcur)
	local alpha = Box(f, { Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 4, ClipsDescendants = true }, "Element", 5)
	local acol = New("Frame", { Size = UDim2.fromScale(1, 1), BorderSizePixel = 0 }, alpha)
	New("UIGradient", { Transparency = NumberSequence.new(1, 0) }, acol)
	local acur = New("Frame", { Size = UDim2.new(0, 4, 1, 4), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 0, 0.5, 0), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0, ZIndex = 4 }, alpha)
	New("UICorner", { CornerRadius = UDim.new(0, 2) }, acur)
	New("UIStroke", { Thickness = 1, Color = C3(0, 0, 0), Transparency = 0.5 }, acur)
	local hr = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 5 }, f)
	List(hr, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local hb = Box(hr, { Size = UDim2.new(0, 84, 1, 0), LayoutOrder = 1 }, "Element", 5)
	local hex = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0), Text = "", ClearTextOnFocus = false, FontFace = FONT.Mono, TextSize = TS(12), TextXAlignment = LEFT }, hb)
	Bind(hex, { TextColor3 = "Text" })
	local rl = Lbl(hr, { Text = "Rainbow", Size = UDim2.new(0, 54, 1, 0), TextSize = 12, LayoutOrder = 2 }, "Sub")
	local rt = Box(hr, { Size = UDim2.fromOffset(32, 18), LayoutOrder = 3 }, "Off", 9)
	local rk = New("Frame", { Size = UDim2.fromOffset(12, 12), Position = UDim2.new(0, 3, 0.5, -6), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0 }, rt)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, rk)
	local rh = Hit(rt, 3)
	if cp.NoRainbow then
		rl.Visible = false
		rt.Visible = false
	end
	local sh = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 6 }, f)
	local sl = New("UIListLayout", { Padding = UDim.new(0, 4), FillDirection = Enum.FillDirection.Horizontal, Wraps = true, SortOrder = Enum.SortOrder.LayoutOrder }, sh)
	local function refresh()
		local col = cp:Get()
		sv.BackgroundColor3 = Color3.fromHSV(cp.H, 1, 1)
		cur.Position = UDim2.new(cp.S, 0, 1 - cp.V, 0)
		hcur.Position = UDim2.new(cp.H, 0, 0.5, 0)
		acol.BackgroundColor3 = col
		acur.Position = UDim2.new(cp.A, 0, 0.5, 0)
		if not hex:IsFocused() then hex.Text = Hex(col):upper() end
		rt.BackgroundColor3 = cp.Rainbow and Theme.Accent or Theme.Off
		Tween(rk, { Position = cp.Rainbow and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6) }, 0.12)
	end
	table.insert(cp.Watchers, refresh)
	Watch(f, function() refresh() end)
	local function pointer(frame, pos)
		local ap, as = frame.AbsolutePosition, frame.AbsoluteSize
		return math.clamp((pos.X - ap.X) / math.max(as.X, 1), 0, 1), math.clamp((pos.Y - ap.Y) / math.max(as.Y, 1), 0, 1)
	end
	Drag(sv, { Move = function(pos)
		local x, y = pointer(sv, pos)
		cp.S, cp.V = x, 1 - y
		cp:_Fire()
	end })
	Drag(hue, { Move = function(pos)
		if cp.Rainbow then cp:SetRainbow(false) end
		cp.H = (pointer(hue, pos))
		cp:_Fire()
	end })
	Drag(alpha, { Move = function(pos)
		cp.A = (pointer(alpha, pos))
		cp:_Fire()
	end })
	hex.FocusLost:Connect(function()
		local t = hex.Text:gsub("#", "")
		if #t == 6 and t:match("^%x+$") then
			cp:Set(C3(tonumber(t:sub(1, 2), 16), tonumber(t:sub(3, 4), 16), tonumber(t:sub(5, 6), 16)))
		end
		refresh()
	end)
	Tap(rh, function() cp:SetRainbow(not cp.Rainbow) end)
	local function rebuildSaved()
		for _, ch in ipairs(sh:GetChildren()) do
			if ch:IsA("GuiObject") then ch:Destroy() end
		end
		local add = Box(sh, { Size = UDim2.fromOffset(20, 20), LayoutOrder = 0 }, "Element", 4, "Border")
		Lbl(add, { Text = "+", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 14, FontFace = FONT.Bold }, "Sub")
		local ah = Hit(add, 3)
		Tap(ah, function()
			table.insert(MX.SavedColors, cp:Get())
			rebuildSaved()
		end)
		for i, col in ipairs(MX.SavedColors) do
			local sw = Box(sh, { Size = UDim2.fromOffset(20, 20), LayoutOrder = i, BackgroundTransparency = 0 }, nil, 4, "Border")
			sw.BackgroundColor3 = col
			local b = Hit(sw, 3)
			local t0
			b.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton2 then
					table.remove(MX.SavedColors, i)
					rebuildSaved()
				elseif inp.UserInputType == Enum.UserInputType.Touch then
					t0 = os.clock()
				end
			end)
			b.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.Touch and t0 and os.clock() - t0 > 0.5 then
					table.remove(MX.SavedColors, i)
					rebuildSaved()
					t0 = nil
				end
			end)
			Tap(b, function()
				if t0 and os.clock() - t0 > 0.5 then return end
				if cp.Rainbow then cp:SetRainbow(false) end
				cp:Set(col)
			end)
		end
	end
	rebuildSaved()
	refresh()
	return f, rebuildSaved
end

local function OpenPicker(cp, anchor)
	if not cp.Frame then
		cp.Frame, cp.Resaved = BuildPicker(cp)
	end
	cp.Resaved()
	MX:ShowPopup(cp.Frame, anchor, { AlignRight = true })
end

local function Swatch(parent, cp, order)
	local s = Box(parent, { Size = UDim2.fromOffset(20, 20), LayoutOrder = order or 1, BackgroundTransparency = 0 }, nil, 10, "Border")
	s.BackgroundColor3 = cp:Get()
	table.insert(cp.Watchers, function()
		if s.Parent then s.BackgroundColor3 = cp:Get() end
	end)
	local h = Hit(s, 4)
	Tap(h, function() OpenPicker(cp, s) end)
	return s
end

function Container:AddColorPicker(o)
	if type(o) == "string" then o = { Title = o } end
	local row, ctl, info = MakeRow(self, o, 40)
	Titles(info, o)
	local cp = NewColorPicker(o)
	cp.Title = o.Title or "Color"
	Swatch(ctl, cp, 1)
	Lockable(cp, row, o)
	cp.Row = row
	self:_Reg(o.Title, row)
	return cp
end

function Container:AddToggle(o, def, cb)
	if type(o) == "string" then
		if type(def) == "function" then cb, def = def, nil end
		o = { Title = o, Default = def, Callback = cb }
	end
	local switch = o.Style ~= "Checkbox"
	local keyed = o.Keybind ~= nil or o.Bind == true
	local nExtra = o.Color and 1 or 0
	local ctlW = (switch and 44 or 22) + nExtra * 28 + (keyed and 52 or 0)
	local row, ctl, info = MakeRow(self, o, ctlW)
	Titles(info, o)
	local obj = { Type = "Toggle", Value = false }
	local track, knob, check, checkProp
	if switch then
		track = Box(ctl, { Size = UDim2.fromOffset(38, 20), LayoutOrder = 4 }, nil, 10)
		track.BackgroundTransparency = 0
		knob = New("Frame", { Size = UDim2.fromOffset(14, 14), Position = UDim2.new(0, 3, 0.5, -7), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0 }, track)
		New("UICorner", { CornerRadius = UDim.new(1, 0) }, knob)
		New("UIStroke", { Thickness = 1, Color = C3(0, 0, 0), Transparency = 0.6 }, knob)
	else
		track = Box(ctl, { Size = UDim2.fromOffset(20, 20), LayoutOrder = 4 }, nil, 5)
		track.BackgroundTransparency = 0
		check = MakeIcon(track, "check", 14, "OnAccent")
		check.AnchorPoint = Vector2.new(0.5, 0.5)
		check.Position = UDim2.fromScale(0.5, 0.5)
		checkProp = check:IsA("ImageLabel") and "ImageTransparency" or "TextTransparency"
		check[checkProp] = 1
	end
	local function stop(inst, prop)
		local st = Active[inst]
		if st and st[prop] then
			st[prop]:Cancel()
			st[prop] = nil
		end
	end
	local function paint(instant)
		local on = obj.Value
		local col = on and Theme.Accent or Theme.Off
		if instant then
			stop(track, "BackgroundColor3")
			track.BackgroundColor3 = col
		else
			Tween(track, { BackgroundColor3 = col }, 0.15)
		end
		if switch then
			local p = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
			if instant then
				stop(knob, "Position")
				knob.Position = p
			else
				Tween(knob, { Position = p }, 0.2, Enum.EasingStyle.Back)
			end
		else
			if instant then
				stop(check, checkProp)
				check[checkProp] = on and 0 or 1
			else
				Tween(check, { [checkProp] = on and 0 or 1 }, 0.12)
			end
		end
	end
	Watch(track, function() paint(true) end)
	local cb = o.Callback
	function obj:Get() return self.Value end
	function obj:Toggle() self:Set(not self.Value) end
	function obj:Set(v, silent)
		v = v and true or false
		if self.Value == v then return end
		self.Value = v
		paint(false)
		if o.Flag then MX.Flags[o.Flag] = v end
		if not silent and cb then MX._Run(cb, v) end
		MX:_KeyListRefresh()
	end
	function obj:Serialize() return self.Value end
	function obj:Deserialize(v) self:Set(v and true or false) end
	local hit = Hit(track, 4)
	hit.AnchorPoint = Vector2.new(0.5, 0.5)
	hit.Position = UDim2.fromScale(0.5, 0.5)
	hit.Size = UDim2.new(0, (switch and 38 or 20) + 10, 0, RH)
	local function flip()
		if not obj.Locked then obj:Set(not obj.Value) end
	end
	Tap(hit, flip)
	local rowHit = Hit(row, 2)
	Hover(rowHit, row, nil, "Hover")
	Tap(rowHit, flip)
	if o.Color then
		local co = o.Color
		if typeof(co) == "Color3" then co = { Default = co } end
		co.Title = co.Title or o.Title or "Color"
		local cp = NewColorPicker(co)
		obj.ColorPicker = cp
		Swatch(ctl, cp, 1)
	end
	if keyed then
		local bind
		local _, cap = KeyCap(ctl, o.Keybind, function(k)
			bind:SetKey(k)
			if o.Flag then MX.Flags[o.Flag .. "_key"] = k end
			MX:_KeyListRefresh()
		end, 3, {
			Modes = { "Toggle", "Hold", "Press" },
			Get = function() return bind.Mode end,
			Set = function(m)
				bind:SetMode(m)
				MX:_KeyListRefresh()
			end,
		})
		bind = MakeBind(o.Title or o.Name or "Toggle", o.KeyMode or "Toggle", o.Keybind, function(down)
			if obj.Locked then return end
			local m = bind.Mode
			if m == "Toggle" then
				if down then obj:Set(not obj.Value) end
			elseif m == "Hold" then
				obj:Set(down)
			elseif down and cb then
				MX._Run(cb, true)
			end
		end, function() return obj.Value end)
		obj.Bind = bind
		function obj:SetKey(k)
			bind:SetKey(k)
			cap:Set(k)
			MX:_KeyListRefresh()
		end
		function obj:GetKey() return bind.Key end
		function obj:SetMode(m)
			bind:SetMode(m)
			MX:_KeyListRefresh()
		end
		function obj:GetMode() return bind.Mode end
		if o.Flag then
			MX.Flags[o.Flag .. "_key"] = o.Keybind
			MX.Options[o.Flag .. "_key"] = {
				Serialize = function() return KeyEncode(bind.Key, bind.Mode) end,
				Deserialize = function(_, v)
					local k, m = KeyDecode(v)
					obj:SetKey(k)
					if m then obj:SetMode(m) end
				end,
				Get = function() return bind.Key end,
			}
		end
	end
	if o.Default == true or o.Value == true or o.State == true then obj.Value = true end
	paint(true)
	local done = Finish(self, o, obj, row)
	if obj.Value and cb and o.FireDefault ~= false then task.defer(MX._Run, cb, true) end
	return done
end

local function Bar(parent, h)
	local kw = Touch and 22 or 18
	local wrap = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h or (Touch and 24 or 18)) }, parent)
	local track = Box(wrap, { Size = UDim2.new(1, -kw, 0, 6), Position = UDim2.new(0, kw / 2, 0.5, -3) }, "Off", 3)
	local fill = Box(track, { Size = UDim2.new(0, 0, 1, 0) }, "Accent", 3)
	return wrap, track, fill
end

local function Knob(parent)
	local k = New("Frame", { Size = UDim2.fromOffset(Touch and 22 or 18, Touch and 22 or 18), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0, ZIndex = 3 }, parent)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, k)
	New("UIStroke", { Thickness = 1, Color = C3(0, 0, 0), Transparency = 0.75 }, k)
	return k
end

local function ValueBox(parent, w)
	local tb = New("TextBox", { BorderSizePixel = 0, Size = UDim2.new(0, w or 80, 0, 22), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Text = "", ClearTextOnFocus = false, FontFace = FONT.Med, TextSize = TS(12), TextXAlignment = CENTER }, parent)
	Bind(tb, { TextColor3 = "Text", BackgroundColor3 = "Window" })
	New("UICorner", { CornerRadius = UDim.new(0, 8) }, tb)
	Bind(New("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tb), { Color = "Border" })
	return tb
end

function Container:AddSlider(o)
	if type(o) == "string" then o = { Title = o } end
	local min, max = o.Min or 0, o.Max or 100
	local inc = o.Increment or 1
	local row = Stacked(self, o)
	local inline = o.Description == nil or o.Description == ""
	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, inline and (Touch and 30 or 24) or TS(14) + 4), LayoutOrder = 1 }, row)
	local left = New("Frame", { BackgroundTransparency = 1, Size = inline and UDim2.new(0.42, -6, 1, 0) or UDim2.new(1, -86, 1, 0), ClipsDescendants = true }, top)
	List(left, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local obj = { Type = "Slider", Value = math.clamp(Snap(o.Default or min, inc, min), min, max) }
	Lbl(left, { Text = tostring(o.Title or o.Name or ""), AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, Tr = true })
	if o.Badge then MakeBadge(left, o.Badge, 2) end
	if IsPremium(o) then MakeBadge(left, "PREMIUM", 3) end
	local vb = ValueBox(top, inline and 52 or 80)
	if o.Description and o.Description ~= "" then
		Lbl(row, { Text = tostring(o.Description), TextSize = 12, FontFace = FONT.Reg, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2 }, "Sub")
	end
	local wrap, track, fill = Bar(inline and top or row, inline and (Touch and 30 or 24) or (Touch and 36 or nil))
	wrap.LayoutOrder = 3
	if inline then
		wrap.Position = UDim2.fromScale(0.42, 0)
		wrap.Size = UDim2.new(0.58, -58, 1, 0)
	elseif o.BarWidth then
		wrap.Size = UDim2.new(0, o.BarWidth, 0, wrap.Size.Y.Offset)
	end
	local knob = Knob(track)
	local function pct() return (obj.Value - min) / math.max(max - min, 1e-9) end
	local function paint()
		local p = pct()
		fill.Size = UDim2.new(p, 0, 1, 0)
		knob.Position = UDim2.new(p, 0, 0.5, 0)
		if not vb:IsFocused() then vb.Text = (obj.Value == 0 and o.ZeroText ~= false) and MX:T(o.ZeroText or "Off") or (Fmt(obj.Value, inc) .. (o.Suffix or "")) end
	end
	function obj:Get() return self.Value end
	function obj:Set(v, silent)
		v = math.clamp(Snap(tonumber(v) or self.Value, inc, min), min, max)
		local changed = v ~= self.Value
		self.Value = v
		paint()
		if o.Flag then MX.Flags[o.Flag] = v end
		if changed and not silent and o.Callback then MX._Run(o.Callback, v) end
	end
	function obj:Serialize() return self.Value end
	function obj:Deserialize(v) self:Set(v, false) end
	local fine, startVal, startX, touchOff = nil, nil, nil, 0
	Drag(wrap, {
		Lock = true,
		Begin = function(i)
			if obj.Locked then return false end
			touchOff = 0
			if i.UserInputType == Enum.UserInputType.Touch then return false end
			if i.UserInputType == Enum.UserInputType.MouseButton1 and UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
				fine = o.FineFactor or 0.1
				startVal = obj.Value
				startX = i.Position.X
			else
				fine = nil
			end
		end,
		Move = function(pos)
			local w = math.max(track.AbsoluteSize.X, 1)
			if fine then
				obj:Set(startVal + (pos.X - startX) / w * (max - min) * fine)
			else
				obj:Set(min + math.clamp((pos.X + touchOff - track.AbsolutePosition.X) / w, 0, 1) * (max - min))
			end
		end,
	})
	wrap.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.Touch or obj.Locked then return end
		local start = GuiPos(i)
		local c = knob.AbsolutePosition + knob.AbsoluteSize / 2
		local grab = math.abs(start.X - c.X) <= 28 and math.abs(start.Y - c.Y) <= 28
		local off = grab and (c.X - start.X) or 0
		local active, dead = false, false
		local cm, ce
		local function setFrom(x)
			local w = math.max(track.AbsoluteSize.X, 1)
			obj:Set(min + math.clamp((x + off - track.AbsolutePosition.X) / w, 0, 1) * (max - min))
		end
		local function done()
			if cm then
				cm:Disconnect()
				cm = nil
			end
			if ce then
				ce:Disconnect()
				ce = nil
			end
			if active then MX:ScrollLock(false) end
		end
		cm = UIS.InputChanged:Connect(function(c2)
			if c2 ~= i or dead then return end
			local p = GuiPos(c2)
			if not active then
				local dx, dy = math.abs(p.X - start.X), math.abs(p.Y - start.Y)
				if grab or (dx > 8 and dx > dy) then
					active = true
					MX:ScrollLock(true)
				elseif dy > 8 then
					dead = true
					return
				else
					return
				end
			end
			setFrom(p.X)
		end)
		ce = UIS.InputEnded:Connect(function(e)
			if e ~= i then return end
			if not active and not dead then
				local p = GuiPos(e)
				if (p - start).Magnitude <= 8 then setFrom(p.X) end
			end
			done()
		end)
	end)
	wrap.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton2 and not obj.Locked then obj:Set(o.Default or min) end
	end)
	vb.FocusLost:Connect(function()
		local text = vb.Text:lower():match("^%s*(.-)%s*$")
		local n = tonumber(text:match("%-?%d+%.?%d*"))
		if text == "" or text == MX:T(o.ZeroText or "Off"):lower() then n = 0 end
		if n then obj:Set(n) end
		paint()
	end)
	paint()
	return Finish(self, o, obj, row)
end

function Container:AddNumberInput(o)
	if type(o) == "string" then o = { Title = o } end
	local min, max = o.Min or 0, o.Max or 100
	local inc = o.Increment or 1
	local row, ctl, info = MakeRow(self, o, 136)
	Titles(info, o)
	local bh = Touch and 26 or 22
	local function sq(text, order)
		local b = Box(ctl, { Size = UDim2.fromOffset(bh, bh), LayoutOrder = order }, "Card", 5, "Border")
		Lbl(b, { Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 16, FontFace = FONT.Bold }, "Text")
		return b, Hit(b, 4)
	end
	local _, minus = sq("−", 1)
	local mid = Box(ctl, { Size = UDim2.new(0, 64, 0, bh), LayoutOrder = 2 }, "Card", 6, "Border")
	local tb = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Text = "", ClearTextOnFocus = false, FontFace = FONT.Med, TextSize = TS(13), TextXAlignment = CENTER }, mid)
	Bind(tb, { TextColor3 = "Text" })
	local _, plus = sq("+", 3)
	local obj = { Type = "NumberInput", Value = o.Default or min }
	local function paint() if not tb:IsFocused() then tb.Text = Fmt(obj.Value, inc) .. (o.Suffix or "") end end
	function obj:Get() return self.Value end
	function obj:Set(v, silent)
		v = math.clamp(Snap(tonumber(v) or self.Value, inc, min), min, max)
		local changed = v ~= self.Value
		self.Value = v
		paint()
		if o.Flag then MX.Flags[o.Flag] = v end
		if changed and not silent and o.Callback then MX._Run(o.Callback, v) end
	end
	function obj:Serialize() return self.Value end
	function obj:Deserialize(v) self:Set(v) end
	local function repeater(btn, dir)
		btn.InputBegan:Connect(function(i)
			if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
			if obj.Locked then return end
			local held = true
			local conn
			local touch = i.UserInputType == Enum.UserInputType.Touch
			local origin = Vector2.new(i.Position.X, i.Position.Y)
			local step = function() obj:Set(obj.Value + dir * inc * (UIS:IsKeyDown(Enum.KeyCode.LeftShift) and 10 or 1)) end
			local stepped = false
			conn = UIS.InputEnded:Connect(function(e)
				if e == i or e.UserInputType == Enum.UserInputType.MouseButton1 then
					held = false
					conn:Disconnect()
					if touch and not stepped and (Vector2.new(e.Position.X, e.Position.Y) - origin).Magnitude < 14 then
						stepped = true
						step()
					end
				end
			end)
			task.spawn(function()
				if not touch then
					stepped = true
					step()
				end
				local t0 = os.clock()
				while held and os.clock() - t0 < 0.4 do task.wait() end
				while held do
					stepped = true
					step()
					task.wait(0.06)
				end
			end)
		end)
	end
	repeater(minus, -1)
	repeater(plus, 1)
	tb.FocusLost:Connect(function()
		local n = tonumber(tb.Text:match("%-?%d+%.?%d*"))
		if n then obj:Set(n) end
		paint()
	end)
	paint()
	return Finish(self, o, obj, row)
end

local function Option(v)
	if type(v) ~= "table" then return { Key = v, Name = tostring(v) } end
	local key = v.Value
	if key == nil then key = v.Name or v.Title end
	return {
		Key = key, Name = tostring(v.Name or v.Title or key), Image = v.Image, Badge = v.Badge or v.Rarity,
		Color = v.Color, Subtitle = v.Subtitle, Group = v.Group, Draw = v.Draw,
	}
end

function ListPopup(anchor, cfg)
	local vals = cfg.Values
	local itemH = Touch and 32 or 28
	local showSearch = cfg.Search
	if showSearch == nil then showSearch = #vals > 6 end
	local rows = math.max(1, math.min(#vals, Touch and 5 or 6))
	local listH = rows * itemH + (rows - 1) * 2
	local w = math.max(cfg.Width or 160, 130)
	local h = 12 + listH + (showSearch and 36 or 0) + (cfg.Title and 22 or 0) + ((cfg.Footer or cfg.Multi) and (itemH + 6) or 0)
	local f = NewPopupFrame(w, h)
	Pad(f, 6, 6, 6, 6)
	List(f, 6)
	if cfg.Title then
		Lbl(f, { Text = cfg.Title, Size = UDim2.new(1, 0, 0, 16), TextSize = 11, FontFace = FONT.Bold, LayoutOrder = 0, Tr = true }, "Sub")
	end
	local paintAll
	local search
	if showSearch then
		local sb = Box(f, { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = 1 }, "Element", 8)
		local si = MakeIcon(sb, "search", 14, "Sub")
		si.AnchorPoint = Vector2.new(0, 0.5)
		si.Position = UDim2.new(0, 10, 0.5, 0)
		search = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -38, 1, 0), Position = UDim2.new(0, 32, 0, 0), PlaceholderText = MX:T("Search") .. " " .. #vals .. " " .. MX:T("options"), Text = "", ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT }, sb)
		Bind(search, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
	end
	local sc = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 0, listH), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y, LayoutOrder = 3 }, f)
	Bind(sc, { ScrollBarImageColor3 = "Sub" })
	List(sc, 2)
	local items = {}
	local openedAt = os.clock()
	function paintAll()
		for _, it in ipairs(items) do
			local on = cfg.IsSel(it.key)
			it.t.TextColor3 = on and Theme.Text or Theme.Sub
			it.c.Visible = on
			it.b.BackgroundColor3 = Theme.Hover
			it.b.BackgroundTransparency = on and 0 or 1
			it.on = on
		end
	end
	for i, v in ipairs(vals) do
		local b = New("Frame", { Size = UDim2.new(1, 0, 0, itemH), LayoutOrder = i, BackgroundTransparency = 1, BorderSizePixel = 0 }, sc)
		New("UICorner", { CornerRadius = UDim.new(0, 6) }, b)
		local opt = Option(v)
		local it = { key = opt.Key, name = opt.Name, b = b }
		it.t = Lbl(b, { Text = opt.Name, Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 10, 0, 0), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd }, false)
		local c = MakeIcon(b, "check", 13, "Text")
		c.AnchorPoint = Vector2.new(1, 0.5)
		c.Position = UDim2.new(1, -10, 0.5, 0)
		it.c = c
		local hh = Hit(b, 3)
		hh.MouseEnter:Connect(function()
			b.BackgroundColor3 = Theme.Hover
			b.BackgroundTransparency = it.on and 0 or 0.5
		end)
		hh.MouseLeave:Connect(function()
			b.BackgroundTransparency = it.on and 0 or 1
		end)
		Tap(hh, function()
			if os.clock() - openedAt < 0.25 then return end
			cfg.OnPick(it.key)
			paintAll()
			if not cfg.Multi then MX:ClosePopup() end
		end)
		items[#items + 1] = it
	end
	if #vals == 0 then
		Lbl(sc, { Text = "No entries", Size = UDim2.new(1, 0, 0, itemH), TextXAlignment = CENTER, TextSize = 13 }, "Sub")
	end
	paintAll()
	if search then
		search:GetPropertyChangedSignal("Text"):Connect(function()
			local q = search.Text:lower()
			for _, it in ipairs(items) do
				it.b.Visible = q == "" or it.name:lower():find(q, 1, true) ~= nil
			end
		end)
		search.FocusLost:Connect(function(enter)
			if not enter then return end
			for _, it in ipairs(items) do
				if it.b.Visible then
					cfg.OnPick(it.key)
					paintAll()
					MX:ClosePopup()
					break
				end
			end
		end)
		if not Touch then task.defer(function() search:CaptureFocus() end) end
	end
	if cfg.Footer then
		local fr = Box(f, { Size = UDim2.new(1, 0, 0, itemH), LayoutOrder = 4 }, "Element", 6)
		local fi = MakeIcon(fr, cfg.Footer.Icon or "plus", 14, "Sub")
		fi.AnchorPoint = Vector2.new(0, 0.5)
		fi.Position = UDim2.new(0, 10, 0.5, 0)
		Lbl(fr, { Text = cfg.Footer.Text, Position = UDim2.new(0, 34, 0, 0), Size = UDim2.new(1, -40, 1, 0), TextSize = 13, Tr = true })
		local fh = Hit(fr, 3)
		Hover(fh, fr, "Element", "Hover")
		Tap(fh, function() cfg.Footer.OnTap() end)
	end
	if cfg.Multi then
		local bar = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, itemH), LayoutOrder = 4 }, f)
		for i, text in ipairs({ "Select All", "Clear" }) do
			local button = Box(bar, { Position = UDim2.new((i - 1) / 2, i == 2 and 3 or 0, 0, 0), Size = UDim2.new(0.5, -3, 1, 0) }, "Element", 6)
			Lbl(button, { Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Bold, Tr = true })
			local hit = Hit(button, 3)
			Hover(hit, button, "Element", "Hover")
			Tap(hit, function()
				local list = {}
				if i == 1 then
					for _, it in ipairs(items) do list[#list + 1] = it.key end
				end
				cfg.OnSet(list)
				paintAll()
			end)
		end
	end
	MX:ShowPopup(f, anchor, {
		Destroy = true,
		Placement = cfg.Placement,
		AlignRight = cfg.AlignRight,
		OnClose = cfg.OnClose,
	})
	return f
end

local function FindOption(values, key)
	for _, v in ipairs(values) do
		local opt = Option(v)
		if opt.Key == key then return opt end
	end
	return nil
end

local function SegmentButton(parent, text, order, width)
	local b = Box(parent, { Size = width, LayoutOrder = order }, "Element", 7)
	local l = Lbl(b, { Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 12, FontFace = FONT.Bold, Tr = true }, false)
	return b, l, Hit(b, 3)
end

local function OpenDrawer(anchor, cfg)
	local frame = NewPopupFrame(300, 360)
	Pad(frame, 10, 10, 10, 10)
	local options = {}
	for i, v in ipairs(cfg.Values) do options[i] = Option(v) end

	local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30) }, frame)
	Lbl(head, { Text = cfg.Title, Size = UDim2.new(1, cfg.Badge and -176 or cfg.Multi and -128 or -36, 1, 0), FontFace = FONT.Bold, TextSize = 15, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true })
	local count
	if cfg.Multi or cfg.Badge then
		local pill = Box(head, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -36, 0.5, 0), Size = UDim2.fromOffset(cfg.Badge and 136 or 84, 22) }, "Element", 11)
		count = Lbl(pill, { Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd }, "Accent")
	end
	local close = Box(head, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(28, 28) }, "Element", 7)
	local x = MakeIcon(close, "x", 14, "Sub")
	x.AnchorPoint = Vector2.new(0.5, 0.5)
	x.Position = UDim2.fromScale(0.5, 0.5)
	Tap(Hit(close, 3), function() MX:ClosePopup() end)

	local searchBox = Box(frame, { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 30) }, "Element", 8)
	local glass = MakeIcon(searchBox, "search", 14, "Sub")
	glass.AnchorPoint = Vector2.new(0, 0.5)
	glass.Position = UDim2.new(0, 10, 0.5, 0)
	local search = New("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0), Text = "", PlaceholderText = MX:T(cfg.SearchHint or "Search"), ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT }, searchBox)
	Bind(search, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })

	local top, bottom = 76, 0
	local onlySelected = false
	local tabs, repaint, filter = {}, nil, nil
	if cfg.Multi or cfg.Tabs then
		local bar = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 0, 30) }, frame)
		List(bar, 6, Enum.FillDirection.Horizontal)
		for i, name in ipairs({ cfg.Tabs or "All", "Selected" }) do
			local b, l, hit = SegmentButton(bar, name, i, UDim2.new(0.5, -3, 1, 0))
			tabs[i] = { box = b, label = l }
			Tap(hit, function()
				onlySelected = i == 2
				repaint()
				filter()
			end)
		end
		top = top + 38
	end
	if cfg.Reset then
		bottom = 40
		local b, l, hit = SegmentButton(frame, "Default", 1, UDim2.new(0.34, 0, 0, 32))
		b.AnchorPoint = Vector2.new(0, 1)
		b.Position = UDim2.fromScale(0, 1)
		Bind(b, { BackgroundColor3 = "Accent" })
		Bind(l, { TextColor3 = "OnAccent" })
		Tap(hit, function()
			cfg.Reset()
			repaint()
			filter()
		end)
	end
	if cfg.Multi then
		bottom = 40
		local foot = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 32) }, frame)
		List(foot, 6, Enum.FillDirection.Horizontal)
		for i, def in ipairs({ { "Default", cfg.Defaults }, { "Clear", {} }, { "Select All", false } }) do
			local b, l, hit = SegmentButton(foot, def[1], i, UDim2.new(1 / 3, -4, 1, 0))
			Bind(l, { TextColor3 = i == 3 and "OnAccent" or "Text" })
			if i == 3 then Bind(b, { BackgroundColor3 = "Accent" }) end
			Tap(hit, function()
				local keys = def[2]
				if not keys then
					keys = {}
					for n, opt in ipairs(options) do keys[n] = opt.Key end
				end
				cfg.OnSet(table.clone(keys))
				repaint()
				filter()
			end)
		end
	end

	local scroll = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 1, -(top + bottom)), CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, frame)
	Bind(scroll, { ScrollBarImageColor3 = "Sub" })
	List(scroll, 4)
	Pad(scroll, 1, 6, 1, 1)

	local groups, order = {}, {}
	for _, opt in ipairs(options) do
		local name = opt.Group and tostring(opt.Group) or ""
		if not groups[name] then
			groups[name] = { name = name, items = {}, collapsed = false }
			order[#order + 1] = groups[name]
		end
		table.insert(groups[name].items, opt)
	end

	local rows = {}
	local openedAt = os.clock()
	local layout = 0
	local function addRow(opt, group)
		local detail = opt.Badge ~= nil or opt.Subtitle ~= nil
		local rich = detail or opt.Image ~= nil or opt.Draw ~= nil
		layout += 1
		local box, stroke = Box(scroll, { Size = UDim2.new(1, 0, 0, rich and 48 or 32), LayoutOrder = layout }, nil, 8, "Border")
		local left = 10
		if opt.Draw then
			local tile = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(36, 36) }, box)
			opt.Draw(tile)
			left = 50
		elseif opt.Image ~= nil then
			Picture(box, opt.Image, { Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(36, 36) }, 6)
			left = 50
		end
		Lbl(box, { Text = opt.Name, Position = UDim2.fromOffset(left, detail and 7 or 0), Size = UDim2.new(1, -(left + 34), detail and 0 or 1, detail and 16 or 0), TextSize = 13, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
		if detail then
			local line = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(left, 26), Size = UDim2.new(1, -(left + 34), 0, 15), ClipsDescendants = true }, box)
			List(line, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			if opt.Badge then MakeBadge(line, { Text = opt.Badge, Color = opt.Color or MX:RarityColor(opt.Badge) }, 1) end
			if opt.Subtitle then
				Lbl(line, { Text = tostring(opt.Subtitle), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Reg, LayoutOrder = 2 }, "Sub")
			end
		end
		local mark = Box(box, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(18, 18) }, nil, (cfg.Multi or cfg.Tabs) and 5 or 9, "Border")
		local check = MakeIcon(mark, "check", 12, "OnAccent")
		check.AnchorPoint = Vector2.new(0.5, 0.5)
		check.Position = UDim2.fromScale(0.5, 0.5)
		local row = { opt = opt, group = group, box = box, stroke = stroke, mark = mark, check = check }
		Tap(Hit(box, 4), function()
			if os.clock() - openedAt < 0.2 then return end
			cfg.OnPick(opt.Key)
			if not cfg.Multi and not cfg.Tabs then
				MX:ClosePopup()
				return
			end
			repaint()
			filter()
		end)
		rows[#rows + 1] = row
	end

	for _, group in ipairs(order) do
		if group.name ~= "" then
			layout += 1
			local h = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 24), LayoutOrder = layout }, scroll)
			local heading = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX }, h)
			List(heading, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
			Lbl(heading, { Text = group.name:upper(), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 12, FontFace = FONT.Med, LayoutOrder = 1 }, "Accent")
			Lbl(heading, { Text = tostring(#group.items), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 12, LayoutOrder = 2 }, "Sub")
			local line = Box(h, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.fromOffset(0, 1) }, "Border")
			local function stretch()
				line.Size = UDim2.fromOffset(math.max((h.AbsoluteSize.X - heading.AbsoluteSize.X) / MX.Scale - 30, 0), 1)
			end
			h:GetPropertyChangedSignal("AbsoluteSize"):Connect(stretch)
			heading:GetPropertyChangedSignal("AbsoluteSize"):Connect(stretch)
			stretch()
			local arrow = MakeIcon(h, "chevron-down", 12, "Sub")
			arrow.AnchorPoint = Vector2.new(1, 0.5)
			arrow.Position = UDim2.new(1, -4, 0.5, 0)
			group.head = h
			Tap(Hit(h, 3), function()
				group.collapsed = not group.collapsed
				arrow.Rotation = group.collapsed and -90 or 0
				filter()
			end)
		end
		for _, opt in ipairs(group.items) do addRow(opt, group) end
	end
	if #options == 0 then
		Lbl(scroll, { Text = "No entries", Size = UDim2.new(1, 0, 0, 32), TextXAlignment = CENTER, TextSize = 13, Tr = true }, "Sub")
	end

	function repaint()
		local selected = 0
		for _, r in ipairs(rows) do
			local on = cfg.IsSel(r.opt.Key)
			r.on = on
			if on then selected += 1 end
			r.box.BackgroundColor3 = on and Theme.Accent or Theme.Element
			r.box.BackgroundTransparency = on and 0.82 or 0
			r.stroke.Color = on and Theme.Accent or Theme.Border
			r.mark.BackgroundColor3 = Theme.Accent
			r.mark.BackgroundTransparency = on and 0 or 1
			r.check.Visible = on
		end
		if cfg.Badge then count.Text = cfg.Badge() end
		if not tabs[1] then return end
		if cfg.Multi then count.Text = selected .. " " .. MX:T("selected") end
		tabs[2].label.Text = MX:T("Selected") .. " (" .. selected .. ")"
		for i, t in ipairs(tabs) do
			local active = (i == 2) == onlySelected
			t.box.BackgroundColor3 = active and Theme.Accent or Theme.Element
			t.label.TextColor3 = active and Theme.OnAccent or Theme.Text
		end
	end

	function filter()
		local q = search.Text:lower()
		local matched = {}
		for _, r in ipairs(rows) do
			local match = (q == "" or (r.opt.Name .. " " .. tostring(r.opt.Subtitle or "")):lower():find(q, 1, true) ~= nil) and (not onlySelected or r.on)
			if match then matched[r.group] = true end
			r.box.Visible = match and not r.group.collapsed
		end
		for _, group in ipairs(order) do
			if group.head then group.head.Visible = matched[group] == true end
		end
	end

	repaint()
	search:GetPropertyChangedSignal("Text"):Connect(filter)
	if cfg.Arrow then Tween(cfg.Arrow, { Rotation = -90 }, 0.12) end
	MX:ShowPopup(frame, anchor, {
		Destroy = true,
		Placement = "Drawer",
		OnClose = function()
			if cfg.Arrow and cfg.Arrow.Parent then Tween(cfg.Arrow, { Rotation = 0 }, 0.12) end
		end,
	})
end

local function BuildDropdown(self, o, multi)
	local row, ctl, info = MakeRow(self, o, 150)
	Titles(info, o)
	local field = Box(ctl, { Size = UDim2.fromOffset(140, 24) }, "Card", 6, "Border")
	local text = Lbl(field, { Position = UDim2.fromOffset(9, 0), TextSize = 12, FontFace = FONT.Strong, TextTruncate = Enum.TextTruncate.AtEnd }, false)
	local more = Box(field, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -22, 0.5, 0), Size = UDim2.fromOffset(32, 18), Visible = false }, "Element", 9)
	local moreText = Lbl(more, { Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Bold }, "Sub")
	local arrow = MakeIcon(field, "chevron-down", 11, "Sub")
	arrow.AnchorPoint = Vector2.new(1, 0.5)
	arrow.Position = UDim2.new(1, -6, 0.5, 0)

	local obj = { Type = multi and "MultiSelect" or "Dropdown", Values = o.Values or {}, Value = nil }
	if multi then obj.Value = {} end

	local function nameOf(key)
		local opt = FindOption(obj.Values, key)
		return opt and opt.Name or tostring(key)
	end
	local function paint()
		local first, extra = obj.Value, 0
		if multi then
			first, extra = obj.Value[1], math.max(#obj.Value - 1, 0)
		end
		more.Visible = extra > 0
		moreText.Text = "+" .. extra
		text.Size = UDim2.new(1, extra > 0 and -66 or -28, 1, 0)
		if first == nil then
			text.Text = MX:T(o.Placeholder or (multi and "None" or "Select"))
			text.TextColor3 = Theme.Sub
		else
			text.Text = nameOf(first)
			text.TextColor3 = Theme.Text
		end
	end
	local function store()
		if o.Flag then MX.Flags[o.Flag] = obj.Value end
		paint()
	end

	function obj:Get() return self.Value end
	function obj:Set(v, silent)
		if multi then
			local list = {}
			for _, key in ipairs(type(v) == "table" and v or { v }) do
				local room = not o.Limit or #list < o.Limit
				if room and FindOption(self.Values, key) and not table.find(list, key) then list[#list + 1] = key end
			end
			self.Value = list
		else
			self.Value = v
		end
		store()
		if not silent and o.Callback then MX._Run(o.Callback, self.Value) end
	end
	function obj:Refresh(values)
		self.Values = values or {}
		if multi then
			local keep = {}
			for _, key in ipairs(self.Value) do
				if FindOption(self.Values, key) then keep[#keep + 1] = key end
			end
			self.Value = keep
		elseif self.Value ~= nil and not FindOption(self.Values, self.Value) then
			self.Value = nil
		end
		store()
	end
	function obj:Serialize() return self.Value end
	function obj:Deserialize(v) if v ~= nil then self:Set(v) end end

	local defaults = {}
	if multi and o.Default ~= nil then
		defaults = type(o.Default) == "table" and o.Default or { o.Default }
	end
	local function open()
		if obj.Locked then return end
		local pictured = false
		for _, value in ipairs(obj.Values) do
			local opt = Option(value)
			if opt.Image or opt.Draw then
				pictured = true
				break
			end
		end
		local useDrawer = o.Drawer == true or (o.Drawer ~= false and pictured)
		local show = useDrawer and OpenDrawer or ListPopup
		if not useDrawer then
			Tween(arrow, { Rotation = 180 }, 0.12)
		end
		local search = o.Search
		if search == nil and not useDrawer then search = #obj.Values > 12 end
		show(field, {
			Search = search, Width = field.Size.X.Offset + 10, AlignRight = true,
			OnClose = function()
				if arrow.Parent then Tween(arrow, { Rotation = 0 }, 0.12) end
			end,
			Title = useDrawer and tostring(o.Title or o.Name or "Select") or nil, Values = obj.Values, Multi = multi, Arrow = arrow, Defaults = defaults,
			IsSel = function(key)
				if multi then return table.find(obj.Value, key) ~= nil end
				return obj.Value == key
			end,
			OnPick = function(key)
				if not multi then
					obj:Set(key)
					return
				end
				local list = table.clone(obj.Value)
				local i = table.find(list, key)
				if i then table.remove(list, i) else list[#list + 1] = key end
				obj:Set(list)
			end,
			OnSet = function(list) obj:Set(list) end,
		})
	end

	local hit = Hit(field, 4)
	Hover(hit, field, "Card", "Hover")
	Tap(hit, open)
	local rowHit = Hit(row, 2)
	Hover(rowHit, row, nil, "Hover")
	Tap(rowHit, open)
	Watch(field, paint)

	if o.Default ~= nil then
		obj:Set(o.Default, true)
	else
		paint()
	end
	return Finish(self, o, obj, row)
end

function Container:AddDropdown(o)
	if type(o) == "string" then o = { Title = o } end
	return BuildDropdown(self, o, o.Multi == true)
end

function Container:AddTextbox(o)
	if type(o) == "string" then o = { Title = o } end
	local row, ctl, info = MakeRow(self, o, 132)
	Titles(info, o)
	local wrap = Box(ctl, { Size = UDim2.new(0, 126, 0, Touch and 26 or 22) }, "Card", 6, "Border")
	local tb = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -12, 1, 0), Position = UDim2.new(0, 6, 0, 0), Text = tostring(o.Default or ""), PlaceholderText = o.Placeholder or "", ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd }, wrap)
	Bind(tb, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
	local obj = { Type = "Textbox", Value = tb.Text, Input = tb }
	if o.Numeric then
		tb:GetPropertyChangedSignal("Text"):Connect(function()
			local t = (tb.Text:gsub("[^%d%.%-]", ""))
			if t ~= tb.Text then tb.Text = t end
		end)
	end
	function obj:Get() return self.Value end
	function obj:Set(s, silent)
		s = tostring(s or "")
		tb.Text = s
		self.Value = s
		if o.Flag then MX.Flags[o.Flag] = s end
		if not silent and o.Callback then MX._Run(o.Callback, s, false) end
	end
	function obj:Serialize() return self.Value end
	function obj:Deserialize(v) self:Set(v) end
	tb.FocusLost:Connect(function(enter)
		if obj.Locked then tb.Text = obj.Value return end
		obj.Value = tb.Text
		if o.Flag then MX.Flags[o.Flag] = tb.Text end
		if o.Callback and (not o.Finished or enter) then MX._Run(o.Callback, tb.Text, enter) end
	end)
	return Finish(self, o, obj, row)
end

function Container:AddKeybind(o)
	if type(o) == "string" then o = { Title = o } end
	local row, ctl, info = MakeRow(self, o, 80)
	Titles(info, o)
	local obj = { Type = "Keybind", Key = o.Default, State = false }
	local bind, cap
	local function setKey(k, silent)
		obj.Key = k
		if bind then bind:SetKey(k) end
		if cap then cap:Set(k) end
		if o.Flag then MX.Flags[o.Flag] = k end
		if o.MenuKey and (k == nil or k.EnumType == Enum.KeyCode) then MX:SetMenuKey(k) end
		if not silent and o.ChangedCallback then MX._Run(o.ChangedCallback, k) end
		MX:_KeyListRefresh()
	end
	local function setMode(m)
		if not bind then return end
		bind:SetMode(m)
		if obj.State then
			obj.State = false
			if o.Callback then MX._Run(o.Callback, false) end
		end
		MX:_KeyListRefresh()
	end
	local _
	_, cap = KeyCap(ctl, o.Default, function(k) setKey(k) end, 1, (not o.MenuKey) and {
		Modes = { "Press", "Toggle", "Hold" },
		Get = function() return bind.Mode end,
		Set = setMode,
	} or nil)
	if not o.MenuKey then
		bind = MakeBind(o.Title or o.Name or "Keybind", o.Mode or "Press", o.Default, function(down)
			if obj.Locked then return end
			local m = bind.Mode
			if m == "Press" then
				if down and o.Callback then MX._Run(o.Callback, bind.Key) end
			elseif m == "Toggle" then
				if down then
					obj.State = not obj.State
					if o.Callback then MX._Run(o.Callback, obj.State) end
				end
			else
				obj.State = down
				if o.Callback then MX._Run(o.Callback, down) end
			end
			MX:_KeyListRefresh()
		end, function() return obj.State end)
	elseif o.Default then
		MX:SetMenuKey(o.Default)
	end
	function obj:Get() return self.Key end
	function obj:GetState() return self.State end
	function obj:Set(k) setKey(k) end
	function obj:SetMode(m) setMode(m) end
	function obj:GetMode() return bind and bind.Mode or nil end
	function obj:Serialize() return KeyEncode(self.Key, bind and bind.Mode or nil) end
	function obj:Deserialize(v)
		local k, m = KeyDecode(v)
		setKey(k)
		if m then setMode(m) end
	end
	return Finish(self, o, obj, row)
end

function Container:AddProgress(o)
	if type(o) == "string" then o = { Title = o } end
	local min, max = o.Min or 0, o.Max or 100
	local row = Stacked(self, o)
	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TS(14) + 4), LayoutOrder = 1 }, row)
	local left = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -90, 1, 0) }, top)
	List(left, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	Lbl(left, { Text = tostring(o.Title or ""), AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 1, Tr = true })
	if o.Badge then MakeBadge(left, o.Badge, 2) end
	if IsPremium(o) then MakeBadge(left, "PREMIUM", 3) end
	local vl = Lbl(top, { Size = UDim2.new(0, 90, 1, 0), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), TextXAlignment = RIGHT, TextSize = 13 }, "Sub")
	local _, _, fill = Bar(row, 8)
	fill.Parent.Parent.LayoutOrder = 2
	if o.Color then fill.BackgroundColor3 = o.Color end
	local obj = { Type = "Progress", Value = o.Default or min }
	function obj:Get() return self.Value end
	function obj:Set(v, silent)
		v = math.clamp(tonumber(v) or min, min, max)
		self.Value = v
		local p = (v - min) / math.max(max - min, 1e-9)
		if o.Smooth == false then fill.Size = UDim2.new(p, 0, 1, 0) else Tween(fill, { Size = UDim2.new(p, 0, 1, 0) }, 0.25) end
		vl.Text = o.Suffix and (Fmt(v, 1) .. o.Suffix) or (math.floor(p * 100 + 0.5) .. "%")
		if o.Flag then MX.Flags[o.Flag] = v end
		if not silent and o.Callback then MX._Run(o.Callback, v) end
	end
	obj:Set(obj.Value, true)
	fill.Size = UDim2.new((obj.Value - min) / math.max(max - min, 1e-9), 0, 1, 0)
	self:_Reg(o.Title, row)
	if o.Flag then MX.Options[o.Flag] = obj MX.Flags[o.Flag] = obj.Value end
	return obj
end

function Container:AddImage(o)
	o = o or {}
	local h = o.Height or 120
	local card = Box(self.Content, { Size = UDim2.new(1, 0, 0, h), LayoutOrder = self:_Order(), ClipsDescendants = true }, "Element", 8)
	local img = New("ImageLabel", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = (o.Fit == "Fit" and Enum.ScaleType.Fit) or (o.Fit == "Stretch" and Enum.ScaleType.Stretch) or Enum.ScaleType.Crop, ZIndex = 1 }, card)
	local fade = New("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = C3(0, 0, 0), BorderSizePixel = 0, ZIndex = 2 }, card)
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0.15) }, fade)
	local t = Lbl(card, { Text = tostring(o.Title or ""), Position = UDim2.new(0, 12, 1, -42), Size = UDim2.new(1, -24, 0, 18), FontFace = FONT.Bold, TextSize = 15, ZIndex = 3 }, false)
	t.TextColor3 = C3(255, 255, 255)
	local d = Lbl(card, { Text = tostring(o.Description or ""), Position = UDim2.new(0, 12, 1, -24), Size = UDim2.new(1, -24, 0, 16), FontFace = FONT.Reg, TextSize = 12, ZIndex = 3 }, false)
	d.TextColor3 = C3(215, 215, 225)
	local function sync()
		t.Visible = t.Text ~= ""
		d.Visible = d.Text ~= ""
		fade.Visible = t.Visible or d.Visible
	end
	sync()
	if o.Badge then
		local bw = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(1, -10, 0, 10), AnchorPoint = Vector2.new(1, 0), Size = UDim2.new(0, 0, 0, 16), AutomaticSize = AX, ZIndex = 4 }, card)
		MakeBadge(bw, o.Badge, 1)
	end
	local obj = {}
	function obj:SetImage(src) MX:SetImage(img, src) end
	function obj:Set(title, desc)
		if title then t.Text = tostring(title) end
		if desc then d.Text = tostring(desc) end
		sync()
	end
	if o.Image then obj:SetImage(o.Image) end
	if o.Callback then
		local hit = Hit(card, 6)
		Tap(hit, function() MX._Run(o.Callback) end)
	end
	self:_Reg(o.Title, card)
	return obj
end

local function HoldTap(hit, fill, secs, fn)
	local holding = false
	hit.InputBegan:Connect(function(i)
		if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
		if secs * (MX.HoldScale or 1) <= 0 then fn() return end
		holding = true
		fill.Visible = true
		local sf = hit.Parent
		while sf and not sf:IsA("ScrollingFrame") do sf = sf.Parent end
		local sc0 = sf and sf.CanvasPosition or nil
		local t0 = os.clock()
		task.spawn(function()
			while holding do
				if sf and sc0 and (sf.CanvasPosition - sc0).Magnitude > 4 then
					holding = false
					break
				end
				local p = math.clamp((os.clock() - t0) / (secs * (MX.HoldScale or 1)), 0, 1)
				fill.Size = UDim2.new(p, 0, 1, 0)
				if p >= 1 then
					holding = false
					fn()
					break
				end
				RunService.Heartbeat:Wait()
			end
			Tween(fill, { Size = UDim2.new(0, 0, 1, 0) }, 0.15)
			task.delay(0.17, function() fill.Visible = false end)
		end)
	end)
	hit.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then holding = false end
	end)
end

function Container:AddConfigManager(o)
	o = o or {}
	if not FS.ok() then
		self:AddLabel("Config saving is not supported by your executor.")
		return nil
	end
	local obj = {}
	local sel
	local names = {}
	local rows = {}
	local C = self.Content
	local function T(k) return MX:T(k) end
	local box = Box(C, { Size = UDim2.new(1, 0, 0, 140), LayoutOrder = self:_Order() }, "Element", 8, "Border")
	local empty = Lbl(box, { Text = "no configs yet", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 13, FontFace = FONT.Reg, Tr = true }, "Sub")
	local sc = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, -8, 1, -8), Position = UDim2.new(0, 4, 0, 4), CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, box)
	Bind(sc, { ScrollBarImageColor3 = "Sub" })
	List(sc, 2)
	local status = Lbl(C, { Size = UDim2.new(1, 0, 0, 16), TextSize = 12, FontFace = FONT.Reg, LayoutOrder = self:_Order() }, "Sub")
	local function updateStatus()
		status.Text = string.format("%d %s  ·  %s: %s  ·  %s: %s", #names, T("saved"), T("loaded"), MX.LoadedConfig or T("none"), T("auto"), MX:GetAutoLoad() or T("none"))
	end
	local function paintRows()
		for _, r in ipairs(rows) do
			local on = r.name == sel
			r.frame.BackgroundColor3 = Theme.Accent
			r.frame.BackgroundTransparency = on and 0.85 or 1
			r.label.TextColor3 = on and Theme.Accent or Theme.Text
		end
	end
	Watch(box, paintRows)
	local function refresh()
		for _, c in ipairs(sc:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		rows = {}
		names = MX:ListConfigs()
		if sel and not table.find(names, sel) then sel = nil end
		empty.Visible = #names == 0
		for i, n in ipairs(names) do
			local f = New("Frame", { Size = UDim2.new(1, 0, 0, Touch and 32 or 26), LayoutOrder = i, BackgroundTransparency = 1, BorderSizePixel = 0 }, sc)
			New("UICorner", { CornerRadius = UDim.new(0, 6) }, f)
			local l = Lbl(f, { Text = n, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd }, false)
			local h = Hit(f, 3)
			Tap(h, function()
				sel = n
				paintRows()
			end)
			rows[#rows + 1] = { frame = f, label = l, name = n }
		end
		paintRows()
		updateStatus()
	end
	function obj:Refresh() refresh() end
	function obj:Select(n)
		sel = n
		paintRows()
	end
	function obj:GetSelected() return sel end
	table.insert(MX.Lang.Listeners, function()
		if box.Parent then updateStatus() end
	end)

	local function field(placeholderKey)
		local fb = Box(C, { Size = UDim2.new(1, 0, 0, Touch and 34 or 30), LayoutOrder = self:_Order() }, "Element", 7, "Border")
		local tb = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -16, 1, 0), Position = UDim2.new(0, 8, 0, 0), Text = "", ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT }, fb)
		Bind(tb, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
		Tr(tb, placeholderKey, "PlaceholderText")
		return tb
	end
	local function caption(key)
		return Lbl(C, { Text = key, Size = UDim2.new(1, 0, 0, 16), TextSize = 12, FontFace = FONT.Med, LayoutOrder = self:_Order(), Tr = true }, "Text")
	end
	local function gridRow()
		local r = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, Touch and 34 or 30), LayoutOrder = self:_Order() }, C)
		List(r, 6, Enum.FillDirection.Horizontal)
		return r
	end
	local function gbtn(parent, text, o2, fn)
		o2 = o2 or {}
		local b = Box(parent, { Size = o2.full and UDim2.new(1, 0, 1, 0) or UDim2.new(0.5, -3, 1, 0), ClipsDescendants = true }, "Element", 7, "Border")
		local fill = Box(b, { Size = UDim2.new(0, 0, 1, 0), BackgroundTransparency = 0.75, Visible = false }, o2.red and "Danger" or "Accent", 7)
		fill.BackgroundTransparency = 0.75
		Lbl(b, { Text = text, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 13, Tr = true }, o2.red and "Danger" or "Text")
		local h = Hit(b, 3)
		if o2.hold then HoldTap(h, fill, o2.hold, fn) else
			Hover(h, b, "Element", "Hover")
			Tap(h, fn)
		end
		return b
	end
	local function note(kind, title, content)
		MX:Notify({ Type = kind, Title = title, Content = content, Duration = 2.2 })
	end

	caption("Config Name:")
	local nameBox = field("Type config name here...")
	local r1 = gridRow()
	gbtn(r1, "Save", nil, function()
		local n = CleanName(nameBox.Text)
		if n == "" then n = sel or MX.LoadedConfig or "" end
		if n == "" then note("Warning", "Config", "Select a config first.") return end
		if MX:SaveConfig(n) then
			sel = n
			MX.LoadedConfig = n
			refresh()
			note("Success", "Config", "Saved " .. n)
		else
			note("Error", "Config", "Could not save.")
		end
	end)
	gbtn(r1, "Load", nil, function()
		if not sel then note("Warning", "Config", "Select a config first.") return end
		if MX:LoadConfig(sel) then
			updateStatus()
			note("Success", "Config", "Loaded " .. sel)
		else
			note("Error", "Config", "Could not load.")
		end
	end)
	local r2 = gridRow()
	gbtn(r2, "Delete", { red = true, hold = 1 }, function()
		if not sel then note("Warning", "Config", "Select a config first.") return end
		local n = sel
		MX:DeleteConfig(n)
		if MX.LoadedConfig == n then MX.LoadedConfig = nil end
		if MX:GetAutoLoad() == n then MX:SetAutoLoad(nil) end
		sel = nil
		refresh()
		note("Info", "Config", "Deleted " .. n)
	end)
	gbtn(r2, "Refresh", nil, function() refresh() end)

	local autoT
	autoT = self:AddToggle({ Title = "Auto Load Config", Style = "Switch", FireDefault = false, Flag = "_cfg_auto", Default = MX:GetAutoLoad() ~= nil, Callback = function(v)
		if v then
			if not sel then
				autoT:Set(false, true)
				note("Warning", "Config", "Select a config first.")
				return
			end
			MX:SetAutoLoad(sel)
		else
			MX:SetAutoLoad(nil)
		end
		updateStatus()
	end })
	self:AddToggle({ Title = "Auto Save", Style = "Switch", FireDefault = false, Flag = "_cfg_autosave", Default = MX.AutoSave, Callback = function(v)
		if v and not MX.LoadedConfig and sel then MX.LoadedConfig = sel end
		MX:SetAutoSave(v)
		updateStatus()
	end })

	Lbl(C, { Text = "more", Size = UDim2.new(1, 0, 0, 16), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Med, LayoutOrder = self:_Order(), Tr = true }, "Sub")
	local r3 = gridRow()
	gbtn(r3, "Rename", nil, function()
		local n = CleanName(nameBox.Text)
		if not sel or n == "" then note("Warning", "Config", "Select a config first.") return end
		if MX:RenameConfig(sel, n) then
			sel = n
			refresh()
			note("Success", "Config", "Renamed to " .. n)
		else
			note("Error", "Config", "Could not rename.")
		end
	end)
	gbtn(r3, "Reset", { red = true, hold = 1 }, function()
		MX:ResetOptions()
		note("Info", "Config", "Reset every option to its default")
	end)
	self:AddDropdown({ Title = "Autoload mode", Values = { "All accounts", "This account" }, Default = MX.AutoMode, Search = false, Callback = function(v)
		MX:SetAutoMode(v)
		local cur = MX:GetAutoLoad()
		if cur then MX:SetAutoLoad(cur) end
		updateStatus()
	end })

	Lbl(C, { Text = "share", Size = UDim2.new(1, 0, 0, 16), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Med, LayoutOrder = self:_Order(), Tr = true }, "Sub")
	local r4 = gridRow()
	gbtn(r4, "Copy code", { full = true }, function()
		local code = MX:ExportConfig(sel)
		local ok = Copy(code)
		note(ok and "Success" or "Warning", ok and "Copied" or "Not Supported", ok and "Config code copied" or "Your executor has no clipboard.")
	end)
	local importBox = field("paste a config code...")
	local r5 = gridRow()
	gbtn(r5, "Import", { full = true }, function()
		local n, err = MX:ImportConfig(importBox.Text, nameBox.Text)
		if n then
			sel = n
			importBox.Text = ""
			refresh()
			note("Success", "Config", "Imported " .. n)
		else
			note("Error", "Config", err or "invalid code")
		end
	end)
	refresh()
	return obj
end

local function RevealChain(c)
	if c.Up then RevealChain(c.Up) end
	if c.Reveal then c.Reveal() end
end

local Section = {}
local SectionMT = {
	__index = function(t, k)
		local v = rawget(Section, k)
		if v ~= nil then return v end
		return Container[k]
	end,
}

local function NewSection(parent, base, o)
	if type(o) == "string" then o = { Title = o } end
	o = o or {}
	local title = tostring(o.Title or o.Name or "")
	local headless = o.NoHeader or title == ""
	if o.Collapsible == nil and not headless then o.Collapsible = true end
	local card = Box(parent, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = base.order or 0, ClipsDescendants = not o.Plain }, not o.Plain and "Card" or nil, 10, not o.Plain and "Border" or nil)
	if not o.Plain then GlassOn(card, 0.45) end
	List(card, 0)
	local sec = setmetatable({ Frame = card, Win = base.Win, Owner = base.Owner, NoIndex = base.NoIndex, SecTitle = title, Up = base.Up, Collapsed = false }, SectionMT)
	sec.SecObj = sec
	sec.Reveal = function() if sec.Collapsed then sec:SetCollapsed(false) end end
	local HH = Touch and 38 or 32
	local header = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, headless and (o.Plain and 0 or 6) or HH), LayoutOrder = 0 }, card)
	local body = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 1 }, card)
	if not o.Plain then Pad(body, 0, 6, 6, 6) end
	List(body, o.Plain and 8 or 2)
	sec.Content = body
	local arrow
	if not headless then
		local left = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 10, 0, 0) }, header)
		List(left, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		if o.Icon then
			local ic = MakeIcon(left, o.Icon, 15, o.IconColor == nil and "Accent" or false)
			if ic then
				ic.LayoutOrder = 1
				if o.IconColor then ic[ic:IsA("ImageLabel") and "ImageColor3" or "TextColor3"] = o.IconColor end
			end
		end
		sec.TitleLabel, sec.TitleEntry = Lbl(left, { Text = title, FontFace = FONT.Bold, TextSize = 13, AutomaticSize = AX, Size = UDim2.new(0, 0, 1, 0), LayoutOrder = 2, Tr = true })
		Upper(sec.TitleLabel)
		if o.Badge then MakeBadge(left, o.Badge, 3) end
		local right = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 70, 1, 0), ZIndex = 4 }, header)
		List(right, 8, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
		if o.Collapsible then
			local cb = Box(right, { Size = UDim2.fromOffset(22, 22), LayoutOrder = 2 })
			arrow = MakeIcon(cb, "chevron-down", 12, "Sub")
			arrow.AnchorPoint = Vector2.new(0.5, 0.5)
			arrow.Position = UDim2.fromScale(0.5, 0.5)
			local function flip() sec:SetCollapsed(not sec.Collapsed) end
			Tap(Hit(header, 2), flip)
			local cbHit = Hit(cb, 5)
			cbHit.AnchorPoint = Vector2.new(0.5, 0.5)
			cbHit.Position = UDim2.fromScale(0.5, 0.5)
			cbHit.Size = UDim2.fromOffset(38, HH)
			Tap(cbHit, flip)
		end
	end
	function sec:SetCollapsed(v)
		v = v and true or false
		if self.Collapsed == v and self._ct then return end
		self.Collapsed = v
		self._ct = (self._ct or 0) + 1
		local id = self._ct
		if arrow then Tween(arrow, { Rotation = v and -90 or 0 }, 0.15) end
		local function settle(open)
			if self._ct ~= id then return end
			body.AutomaticSize = AY
			body.Size = UDim2.new(1, 0, 0, 0)
			body.ClipsDescendants = false
			body.Visible = open
		end
		if v then
			local h = body.AbsoluteSize.Y / MX.Scale
			if body.Visible and h > 4 then
				body.ClipsDescendants = true
				body.AutomaticSize = Enum.AutomaticSize.None
				body.Size = UDim2.new(1, 0, 0, h)
				Tween(body, { Size = UDim2.new(1, 0, 0, 0) }, 0.18)
				task.delay(0.2, function() settle(false) end)
			else
				settle(false)
			end
		else
			body.Visible = true
			task.spawn(function()
				RunService.RenderStepped:Wait()
				if self._ct ~= id then return end
				local h = body.AbsoluteSize.Y / MX.Scale
				if h > 4 then
					body.ClipsDescendants = true
					body.AutomaticSize = Enum.AutomaticSize.None
					body.Size = UDim2.new(1, 0, 0, 0)
					Tween(body, { Size = UDim2.new(1, 0, 0, h) }, 0.18)
					task.delay(0.2, function() settle(true) end)
				else
					settle(true)
				end
			end)
		end
		if o.CollapseKey then MX.Flags[o.CollapseKey] = self.Collapsed end
		if o.OnCollapse then MX._Run(o.OnCollapse, self.Collapsed) end
	end
	function sec:Collapse() self:SetCollapsed(true) end
	function sec:Expand() self:SetCollapsed(false) end
	function sec:ToggleCollapsed() self:SetCollapsed(not self.Collapsed) end
	function sec:IsCollapsed() return self.Collapsed end
	function sec:SetTitle(t)
		if self.TitleEntry then TrSet(self.TitleEntry, tostring(t)) end
	end
	function sec:SetVisible(v) card.Visible = v end
	function sec:Destroy() card:Destroy() end
	if o.Collapsible then
		local key = o.CollapseFlag or ("section:" .. tostring(base.Owner and (base.Owner.Key or base.Owner.Title) or "") .. ":" .. title)
		o.CollapseKey = key
		MX.Options[key] = {
			Get = function() return sec.Collapsed end,
			Serialize = function() return sec.Collapsed end,
			Deserialize = function(_, v) sec:SetCollapsed(v and true or false) end,
		}
		if o.Collapsed then sec:SetCollapsed(true) end
	end
	return sec
end

function Container:AddSection(o)
	local sec = NewSection(self.Content, { Win = self.Win, Owner = self.Owner, NoIndex = self.NoIndex, Up = self, order = self:_Order() }, o)
	return sec
end

local Page = {}
Page.__index = function(t, k)
	local v = rawget(Page, k)
	if v ~= nil then return v end
	if type(k) == "string" and k:sub(1, 3) == "Add" and Container[k] then
		return function(self, ...) return Container[k](self:_Auto(), ...) end
	end
	return nil
end

local function InitPage(obj, win, name)
	obj.Win = win
	local sc = New("ScrollingFrame", {
		Name = tostring(name), BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), CanvasSize = UDim2.new(),
		AutomaticCanvasSize = AY, ScrollBarThickness = Touch and 5 or 3, ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false, ElasticBehavior = Enum.ElasticBehavior.Never,
	}, win.PageHost)
	Bind(sc, { ScrollBarImageColor3 = "Sub" })
	local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY }, sc)
	List(holder, 8)
	Pad(holder, 3, 8, 10, 8)
	obj.Frame, obj.Holder = sc, holder
	obj.Stash = New("Frame", { Visible = false, Size = UDim2.new(), BackgroundTransparency = 1 }, sc)
	obj.Items, obj.Bands = {}, {}
	table.insert(win.Pages, sc)
end

local function MakeHeader(page, o)
	local frame = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, Touch and 30 or 26) }, page.Stash)
	local left = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(2, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX }, frame)
	List(left, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local icon = MakeIcon(left, o.Icon, 16, "Accent")
	if icon then icon.LayoutOrder = 1 end
	Lbl(left, { Text = tostring(o.Title or ""):upper(), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Head, LayoutOrder = 2 }, "Sub")
	local line = Box(frame, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -28, 0.5, 0), Size = UDim2.new(1, 0, 0, 1) }, "Border")
	line.BackgroundTransparency = 0.5
	local function fit()
		line.Size = UDim2.new(0, math.max(0, (frame.AbsoluteSize.X - left.AbsoluteSize.X) / MX.Scale - 40), 0, 1)
	end
	frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	left:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)

	local header = { Frame = frame, Collapsed = false }
	local arrow
	function header:SetCollapsed(v)
		self.Collapsed = v and true or false
		if arrow then arrow.Rotation = self.Collapsed and -90 or 0 end
		page:_Queue()
	end
	header.Reveal = function()
		if header.Collapsed then header:SetCollapsed(false) end
	end
	if o.Collapsible ~= false then
		arrow = MakeIcon(frame, "chevron-down", 13, "Sub")
		arrow.AnchorPoint = Vector2.new(1, 0.5)
		arrow.Position = UDim2.new(1, -6, 0.5, 0)
		Tap(Hit(frame, 3), function() header:SetCollapsed(not header.Collapsed) end)
		MX.Options["header:" .. tostring(page.Key or page.Title) .. ":" .. tostring(o.Title)] = {
			Serialize = function() return header.Collapsed end,
			Deserialize = function(_, v) header:SetCollapsed(v) end,
		}
	end
	return header
end

function Page:_Queue()
	if self._q then return end
	self._q = true
	task.defer(function()
		self._q = false
		if self.Frame.Parent then self:Reflow() end
	end)
end

function Page:Reflow()
	local cols = self.Win.Cols or 2
	local split = self.Split or 0.5
	for _, page in ipairs({ self, table.unpack(self.Subs or {}) }) do
		for _, it in ipairs(page.Items) do (it.head or it.sec).Frame.Parent = self.Stash end
	end
	local entries = {}
	local function collect(page)
		for _, it in ipairs(page.Items) do
			if not (it.under and it.under.Collapsed) then entries[#entries + 1] = it end
		end
	end
	collect(self)
	if self.Sub then collect(self.Sub) end
	for _, b in ipairs(self.Bands) do b:Destroy() end
	self.Bands = {}
	local order, band, L, R, left = 0, nil, nil, nil, true
	local function column(width, position)
		local f = New("Frame", { BackgroundTransparency = 1, Size = width, Position = position, AutomaticSize = AY }, band)
		List(f, 8)
		return f
	end
	local function newBand(full)
		order += 1
		band = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = order }, self.Holder)
		table.insert(self.Bands, band)
		if full or cols == 1 then
			L = column(UDim2.new(1, 0, 0, 0), UDim2.new())
			R = L
		else
			L = column(UDim2.new(split, -4, 0, 0), UDim2.new())
			R = column(UDim2.new(1 - split, -4, 0, 0), UDim2.new(split, 4, 0, 0))
		end
		left = true
	end
	for i, it in ipairs(entries) do
		if it.head then
			newBand(true)
			it.head.Frame.Parent = L
			band = nil
		elseif it.side == "Full" then
			newBand(true)
			it.sec.Frame.LayoutOrder = i
			it.sec.Frame.Parent = L
			band = nil
		else
			if not band then newBand(false) end
			local target
			if cols == 1 or it.side == "Left" then target = L
			elseif it.side == "Right" then target = R
			else
				target = left and L or R
				left = not left
			end
			it.sec.Frame.LayoutOrder = i
			it.sec.Frame.Parent = target
		end
	end
end

function Page:AddSection(o)
	if type(o) == "string" then o = { Title = o } end
	o = o or {}
	local under = self._header
	if o.First then under = nil end
	local sec = NewSection(self.Stash, { Win = self.Win, Owner = self.Owner or self, Up = under, order = 0 }, o)
	local item = { sec = sec, side = o.Side or "Auto", under = under }
	if o.First then table.insert(self.Items, 1, item) else table.insert(self.Items, item) end
	self:_Queue()
	return sec
end

function Page:AddGroupbox(o)
	return self:AddSection(o)
end

function Page:AddHeader(o)
	if type(o) == "string" then o = { Title = o } end
	local header = MakeHeader(self, o)
	table.insert(self.Items, { head = header })
	self._header = header
	self:_Queue()
	return header
end

function Page:_Auto()
	if not self.Auto then
		self.Auto = self:AddSection({ NoHeader = true, Side = "Full", First = true })
	end
	return self.Auto
end

local Tab = {}
local function inherit(cls)
	return { __index = function(t, k)
		local v = rawget(cls, k)
		if v ~= nil then return v end
		return Page.__index(t, k)
	end }
end
local TabMT = inherit(Tab)

local SubTab = {}
local SubTabMT = inherit(SubTab)

function SubTab:_Queue() self.Root:_Queue() end

function SubTab:Select()
	local tab = self.Root
	tab:_ShowSub(self)
	tab:Select()
end

function Tab:Select()
	self.Win:_ShowTab(self)
end

function Tab:_MarkSub(sub)
	self.Sub = sub
	for _, s in ipairs(self.Subs) do
		local on = s == sub
		s.Pill.BackgroundTransparency = on and 0 or 0.25
		s.Pill.BackgroundColor3 = on and Theme.Accent or Theme.Card
		local color = on and Theme.OnAccent or Theme.Text
		s.PillText.TextColor3 = color
		if s.PillIcon then s.PillIcon[s.PillIcon:IsA("ImageLabel") and "ImageColor3" or "TextColor3"] = color end
	end
end

function Tab:_ShowSub(sub)
	if self.Sub == sub then return end
	self.Frame.Position = UDim2.fromOffset(18, 0)
	Tween(self.Frame, { Position = UDim2.new() }, 0.24, Enum.EasingStyle.Quint)
	self.Sub.Scroll = self.Frame.CanvasPosition
	self:_MarkSub(sub)
	self:Reflow()
	self.Frame.CanvasPosition = sub.Scroll or Vector2.zero
	MX:CloseAllPopups()
end

function Tab:_BuildSubBar()
	local win = self.Win
	local bar = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(12, 38), Size = UDim2.new(1, -20, 0, 34), CanvasSize = UDim2.new(), AutomaticCanvasSize = AX, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.X, Visible = win.Selected == self }, win.TitleBar)
	Pad(bar, 2, 2, 2, 2)
	List(bar, 8, Enum.FillDirection.Horizontal)
	self.SubBar = bar
	self.Subs = {}
	Watch(bar, function() self:_MarkSub(self.Sub) end)
	win:_PlaceHost()
end

function Tab:AddSubTab(o)
	if type(o) == "string" then o = { Title = o } end
	if not self.Subs then self:_BuildSubBar() end
	local title = tostring(o.Title or "Tab")
	local sub = setmetatable({ Title = title, Key = self.Title .. " / " .. title, Win = self.Win, Root = self, Frame = self.Frame, Stash = self.Stash, Items = {} }, SubTabMT)
	sub.Owner = sub

	local pill = Box(self.SubBar, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, LayoutOrder = #self.Subs + 1 }, nil, 8, "Border")
	local inner = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX }, pill)
	List(inner, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	Pad(inner, 0, 14, 0, 14)
	local icon = MakeIcon(inner, o.Icon, 14, false)
	if icon then icon.LayoutOrder = 1 end
	sub.Pill, sub.PillIcon = pill, icon
	sub.PillText = Lbl(inner, { Text = title, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 13, FontFace = FONT.Bold, LayoutOrder = 2, Tr = true }, false)
	Tap(Hit(pill, 3), function() sub:Select() end)

	table.insert(self.Subs, sub)
	self:_MarkSub(self.Sub or sub)
	if o.Header ~= false then sub:AddHeader({ Title = type(o.Header) == "string" and o.Header or title, Icon = o.Icon }) end
	self:_Queue()
	return sub
end

local Window = {}
local WindowMT = { __index = Window }

function Window:_SideOrder()
	self._so = (self._so or 0) + 1
	return self._so
end

function Window:AddCategory(name, order)
	if self._miscHolder and tostring(name):lower() == self._miscName:lower() and order == nil then
		self._miscHolder.Visible = false
	end
	local divide = order ~= nil or #self.Tabs > 0
	local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, divide and 28 or 20), LayoutOrder = order or self:_SideOrder() }, self.SideList)
	local l = Lbl(holder, { Text = tostring(name), Position = UDim2.new(0, 6, 1, -18), Size = UDim2.new(1, -6, 0, 16), TextSize = 11, FontFace = FONT.Med }, "Sub")
	local line = Box(holder, { Size = UDim2.new(1, -10, 0, 1), Position = UDim2.new(0, 5, 0, 4) }, "Border")
	line.BackgroundTransparency = 0.35
	table.insert(self.Cats, { l = l, line = line, divide = divide })
	l.Visible = not self.Collapsed
	line.Visible = divide or self.Collapsed
	return holder
end

function Tab:_Style()
	local sel = self.Win.Selected == self
	self.Btn.BackgroundColor3 = sel and Theme.Accent or Theme.Hover
	Tween(self.Btn, { BackgroundTransparency = sel and 0.55 or 1 }, 0.18)
	self.Label.FontFace = sel and FONT.Bold or FONT.Med
	Tween(self.Label, { TextColor3 = Theme.Text, TextTransparency = sel and 0 or 0.18 }, 0.18)
	if self.Stroke then
		self.Stroke.Color = Theme.Text
		Tween(self.Stroke, { Transparency = sel and 0.84 or 1 }, 0.18)
	end
	local ic = self.IconObj
	if ic and (Tinted[ic] or not ic:IsA("ImageLabel")) then
		local image = ic:IsA("ImageLabel")
		Tween(ic, { [image and "ImageColor3" or "TextColor3"] = Theme.Text, [image and "ImageTransparency" or "TextTransparency"] = sel and 0 or 0.18 }, 0.18)
	end
end

function Window:AddTab(a, b)
	local o = type(a) == "table" and a or { Title = a, Icon = b }
	local tab = setmetatable({ Title = o.Title or o.Name or "Tab", Icon = o.Icon, Badge = o.Badge, Split = o.Split, Win = self }, TabMT)
	InitPage(tab, self, tab.Title)
	tab.Owner = tab
	local btn = Box(self.SideList, { Size = UDim2.new(1, 0, 0, Touch and 32 or 30), LayoutOrder = self:_SideOrder() }, nil, 8)
	btn.BackgroundTransparency = 1
	tab.Btn = btn
	tab.Stroke = New("UIStroke", { Thickness = 1, Transparency = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	tab.IconObj = MakeIcon(btn, o.Icon or "box", 16, false)
	if tab.IconObj then
		tab.IconObj.AnchorPoint = Vector2.new(0.5, 0.5)
		tab.IconObj.Position = UDim2.new(0, 18, 0.5, 0)
		tab.IconObj.ZIndex = 2
	end
	tab.Label = Lbl(btn, { Text = tab.Title, Position = UDim2.new(0, 35, 0, 0), Size = UDim2.new(1, o.Badge and -74 or -39, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, TextSize = 13, Tr = true }, false)
	if o.Badge then
		local bh = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0, 0, 0, 16), AutomaticSize = AX }, btn)
		tab.BadgeObj = MakeBadge(bh, o.Badge, 1)
	end
	local hit = Hit(btn, 3)
	hit.MouseEnter:Connect(function()
		if self.Selected ~= tab then btn.BackgroundColor3 = Theme.Hover btn.BackgroundTransparency = 0.55 end
	end)
	hit.MouseLeave:Connect(function()
		if self.Selected ~= tab then btn.BackgroundTransparency = 1 end
	end)
	Tap(hit, function() tab:Select() end)
	Watch(btn, function() tab:_Style() end)
	table.insert(self.Tabs, tab)
	local st = self._settingsTab
	if st and st ~= tab then
		for i, t in ipairs(self.Tabs) do
			if t == st then
				table.remove(self.Tabs, i)
				break
			end
		end
		table.insert(self.Tabs, st)
	end
	self:_ApplySide()
	tab:_Style()
	if self.Selected == nil and not o.NoAutoSelect then tab:Select() end
	return tab
end

function Window:SelectTab(i)
	local t = self.Tabs[i]
	if t then t:Select() end
end

function Window:_ShowTab(tab)
	local prev = self.Selected
	self.Selected = tab
	if prev and prev ~= tab then
		prev.Frame.Visible = false
		if prev.SubBar then prev.SubBar.Visible = false end
		prev:_Style()
	end
	tab.Frame.Visible = true
	self.PageName.Text = MX:T(tab.Title)
	if self.SessionLabel then self.SessionLabel.Visible = tab == self.HomeTab end
	if prev ~= tab then
		tab.Frame.Position = UDim2.fromOffset(0, 16)
		Tween(tab.Frame, { Position = UDim2.new() }, 0.24, Enum.EasingStyle.Quint)
	end
	if tab.SubBar then tab.SubBar.Visible = true end
	self:_PlaceHost()
	tab:_Style()
	tab:Reflow()
	MX:CloseAllPopups()
end

function Window:_PlaceHost()
	local top = self.Selected and self.Selected.SubBar and 70 or 34
	self.PageHost.Position = UDim2.fromOffset(0, top)
	self.PageHost.Size = UDim2.new(1, 0, 1, -top)
end

function Window:_ApplySide()
	local col = self.Collapsed
	for _, t in ipairs(self.Tabs) do
		t.Label.Visible = not col
		if t.BadgeObj then t.BadgeObj.Parent.Visible = not col end
		if t.IconObj then t.IconObj.Position = col and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 18, 0.5, 0) end
	end
	for _, c in ipairs(self.Cats) do
		c.l.Visible = not col
		c.line.Visible = col or c.divide
	end
	if self.ProfileName then self.ProfileName.Visible = not col end
	if self.SideFind then
		self.SideFind.Visible = not col
		local top = col and 0 or 40
		self.SideList.Position = UDim2.fromOffset(0, top)
		self.SideList.Size = UDim2.new(1, 0, 1, -(self.ProfileH + top))
	end
	if self.ProfileAvatar then self.ProfileAvatar.Position = col and UDim2.new(0.5, 0, 0.5, 0) or UDim2.new(0, 23, 0.5, 0) end
end

function Window:_SideW(w)
	return self.Collapsed and self.CollapsedWidth or math.min(self.TabWidth, math.max(118, math.floor(w * 0.172)))
end

function Window:_Layout(instant)
	local w = self.W or self.BaseW
	local side = self:_SideW(w)
	self.SideW = side
	local info = TweenInfo.new(instant and 0 or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	local hh, fh = self.HH, self.FH
	TweenService:Create(self.Sidebar, info, { Size = UDim2.new(0, side, 1, -hh) }):Play()
	if self.Foot then TweenService:Create(self.Foot, info, { Position = UDim2.new(0, side, 1, 0), Size = UDim2.new(1, -side, 0, fh) }):Play() end
	TweenService:Create(self.Content, info, { Position = UDim2.new(0, side, 0, hh), Size = UDim2.new(1, -side, 1, -hh - fh) }):Play()
	self:_ApplySide()
	self:_FitHeader()
end

function Window:_FitHeader()
	local w = self.W or self.BaseW
	self.TitleLabel.Visible = w >= 440
	if self.LangBtn then self.LangBtn.Visible = w >= 560 end
	if self.SubLabel then
		local shown = w >= 600 and self.SubLabel.Text ~= ""
		self.SubLabel.Visible, self.SubDivider.Visible = shown, shown
	end
	if self.VersionPill then self.VersionPill.Visible = w >= 560 end
	self.StatusPill.Visible = w >= 500 and self.StatusText.Text ~= ""
	self:_FitSearch()
end

function Window:_FitSearch()
	if not self.SearchWrap then return end
	local w = self.W or self.BaseW
	local base = w >= 640 and self.SearchWidth or (w >= 480 and 110 or 76)
	local used = (self.HeaderLeft.AbsoluteSize.X + self.HeaderRight.AbsoluteSize.X - self.SearchWrap.AbsoluteSize.X) / MX.Scale
	self.SearchWrap.Size = UDim2.new(0, math.min(base, math.max(w - used - 28, 60)), 0, 28)
end

function Window:_Clamp()
	local vp = self.VP
	if not vp then return end
	local s = MX.Scale
	local mx = math.max(0, (vp.X - self.W * s) / 2)
	local my = math.max(0, (vp.Y - self.H * s) / 2)
	local p = self.Main.Position
	self.Main.Position = UDim2.new(0.5, math.clamp(p.X.Offset, -mx, mx), 0.5, math.clamp(p.Y.Offset, -my, my))
end

function Window:_Fit()
	local vp = Gui.AbsoluteSize
	local cam = workspace.CurrentCamera
	if (vp.X < 80 or vp.Y < 80) and cam then vp = cam.ViewportSize end
	self.VP = vp
	local s = MX.UserScale
	if Touch then s = s * (vp.Y < 460 and 0.76 or 0.9) end
	MX:_ApplyScale(s)
	local maxW, maxH = (vp.X - 8) / s, (vp.Y - 8) / s
	local w = math.max(math.min(self.MinW, maxW), math.min(self.BaseW, maxW))
	local h = math.max(math.min(self.MinH, maxH), math.min(self.BaseH, maxH))
	self.W, self.H = w, h
	self.Main.Size = UDim2.fromOffset(w, h)
	if self.AutoCollapse and not self._userCollapsed then self.Collapsed = w < 470 end
	local cols = (w - self:_SideW(w)) >= 500 and 2 or 1
	if cols ~= self.Cols then
		self.Cols = cols
		for _, t in ipairs(self.Tabs) do t:Reflow() end
	end
	self:_Layout(true)
	self:_Clamp()
end

function Window:SetScale(s, instant)
	self._scaleTarget = math.clamp(tonumber(s) or MX.UserScale, 0.5, 1.6)
	if instant or math.abs(MX.UserScale - self._scaleTarget) < 0.001 then
		if self._scaleConn then
			self._scaleConn:Disconnect()
			self._scaleConn = nil
		end
		MX.UserScale = self._scaleTarget
		self:_Fit()
		return
	end
	if self._scaleConn then return end
	self._scaleConn = RunService.Heartbeat:Connect(function(dt)
		if MX.Dead then
			self._scaleConn:Disconnect()
			self._scaleConn = nil
			return
		end
		local tgt = self._scaleTarget
		local nxt = MX.UserScale + (tgt - MX.UserScale) * math.min(1, dt * 7)
		if MX.Dead or math.abs(tgt - nxt) < 0.002 then nxt = tgt end
		MX.UserScale = nxt
		self:_Fit()
		if nxt == tgt and self._scaleConn then
			self._scaleConn:Disconnect()
			self._scaleConn = nil
		end
	end)
end
function Window:SetSidebar(v)
	self.Collapsed = v and true or false
	self._userCollapsed = true
	self:_Layout()
end
function Window:ToggleSidebar() self:SetSidebar(not self.Collapsed) end
function Window:IsSidebarCollapsed() return self.Collapsed end

function Window:Toggle(state)
	if state == nil then state = not self.Open end
	state = state and true or false
	if state == self.Open and (not state or self.Main.Visible) then return end
	self.Open = state
	self._tg = (self._tg or 0) + 1
	local id = self._tg
	pcall(function() MX:CloseAllPopups() end)
	if state then
		self.Main.Visible = true
		self.ScaleObj.Scale = MX.Scale * 0.97
		Tween(self.ScaleObj, { Scale = MX.Scale }, 0.1)
	else
		Tween(self.ScaleObj, { Scale = MX.Scale * 0.97 }, 0.08)
		task.delay(0.1, function()
			if self._tg == id and not self.Open then self.Main.Visible = false end
		end)
	end
	self:_UpdateMobileBtn()
end
function Window:IsOpen() return self.Open end
function Window:Show() self:Toggle(true) end
function Window:Hide() self:Toggle(false) end
function Window:SetTitle(t) self.TitleLabel.Text = tostring(t) end
function Window:SetSubTitle(t)
	if not self.SubLabel then return end
	self.SubLabel.Text = tostring(t)
	self:_FitHeader()
end
function Window:SetStatus(text, color, image)
	self.StatusText.Text = tostring(text or "")
	if image and not self.StatusImage then
		self.StatusImage = Picture(self.StatusPill, nil, { Size = UDim2.fromOffset(16, 16), LayoutOrder = 0 }, 4)
	end
	if self.StatusImage then
		self.StatusImage.Visible = image ~= nil
		if image then MX:SetImage(self.StatusImage, image) end
	end
	self.StatusDot.Visible = image == nil
	self.StatusDot.BackgroundColor3 = color or Theme.Accent
	self.StatusPill.Visible = (self.W or self.BaseW) >= 480 and self.StatusText.Text ~= ""
end
function Window:FocusSearch() if self.SearchBox then self.SearchBox:CaptureFocus() end end

function Window:ConfirmUnload()
	self:Dialog({ Title = "Unload Script?", Content = "The UI closes completely. Run the script again to bring it back.", Buttons = { { Title = "Unload", Primary = true, Callback = function() MX:Destroy() end }, { Title = "Stay" } } })
end

function Window:Dialog(o)
	o = o or {}
	local dim = New("TextButton", { AutoButtonColor = false, Text = "", BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 60, BorderSizePixel = 0 }, self.Main)
	New("UICorner", { CornerRadius = UDim.new(0, 10) }, dim)
	Tween(dim, { BackgroundTransparency = 0.45 }, 0.15)
	local card = Box(dim, { Size = UDim2.new(0, math.min(340, (self.W or 400) - 40), 0, 0), AutomaticSize = AY, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), ZIndex = 61 }, "Card", 10, "Border")
	Pad(card, 14, 14, 14, 14)
	List(card, 8)
	Lbl(card, { Text = tostring(o.Title or "Dialog"), FontFace = FONT.Bold, TextSize = 16, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1, Tr = true })
	Lbl(card, { Text = tostring(o.Content or ""), FontFace = FONT.Reg, TextSize = 13, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Tr = true }, "Sub")
	local br = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, Touch and 38 or 32), LayoutOrder = 3 }, card)
	local btns = o.Buttons or { { Title = "OK", Primary = true } }
	List(br, 6, Enum.FillDirection.Horizontal)
	local closed = false
	local function close()
		closed = true
		Tween(dim, { BackgroundTransparency = 1 }, 0.12)
		task.delay(0.12, function() dim:Destroy() end)
	end
	for _, b in ipairs(btns) do
		local bb = Box(br, { Size = UDim2.new(1 / #btns, -6 * (#btns - 1) / #btns, 1, 0) }, b.Primary and "Accent" or "Element", 6)
		Lbl(bb, { Text = tostring(b.Title or b.Text or "OK"), Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 13, Tr = true }, b.Primary and "OnAccent" or "Text")
		local h = Hit(bb, 3)
		Tap(h, function()
			if closed then return end
			close()
			if b.Callback then MX._Run(b.Callback) end
		end)
	end
end
function MX:Dialog(o) if MX.Window then MX.Window:Dialog(o) end end

local function rnd(a, b) return a + math.random() * (b - a) end
local function fxFrame(layer, round)
	local f = New("Frame", { BorderSizePixel = 0, ZIndex = 1 }, layer)
	if round then New("UICorner", { CornerRadius = UDim.new(1, 0) }, f) end
	return f
end

local FXDefs = {}
FXDefs.Snow = {
	count = 30,
	make = function(layer) return { f = fxFrame(layer, true) } end,
	reset = function(p, w, h, init)
		local sz = rnd(3, 6)
		p.f.Size = UDim2.fromOffset(sz, sz)
		p.f.BackgroundColor3 = Theme.Text
		p.f.BackgroundTransparency = rnd(0.45, 0.8)
		p.x, p.y = rnd(0, w), init and rnd(0, h) or -8
		p.vy, p.vx, p.ph, p.t = rnd(22, 55), rnd(-8, 8), rnd(0, 6.28), 0
	end,
	step = function(p, dt, w, h)
		p.t += dt
		p.y += p.vy * dt
		p.x += (p.vx + math.sin(p.t * 1.3 + p.ph) * 14) * dt
		if p.y > h + 8 or p.x < -10 or p.x > w + 10 then FXDefs.Snow.reset(p, w, h, false) end
		p.f.Position = UDim2.fromOffset(p.x, p.y)
	end,
}
FXDefs.Rain = {
	count = 36,
	make = function(layer)
		local f = fxFrame(layer, false)
		f.Rotation = 12
		return { f = f }
	end,
	reset = function(p, w, h, init)
		p.f.Size = UDim2.fromOffset(1.5, rnd(10, 18))
		p.f.BackgroundColor3 = Theme.Sub
		p.f.BackgroundTransparency = rnd(0.5, 0.75)
		p.x, p.y = rnd(-20, w), init and rnd(0, h) or rnd(-40, -8)
		p.vy = rnd(380, 560)
	end,
	step = function(p, dt, w, h)
		p.y += p.vy * dt
		p.x += p.vy * 0.21 * dt
		if p.y > h + 10 or p.x > w + 20 then FXDefs.Rain.reset(p, w, h, false) end
		p.f.Position = UDim2.fromOffset(p.x, p.y)
	end,
}
local EMBER = { C3(255, 190, 70), C3(255, 130, 40), C3(255, 80, 30) }
FXDefs.Fire = {
	count = 34,
	make = function(layer) return { f = fxFrame(layer, true) } end,
	reset = function(p, w, h, init)
		p.base = rnd(2, 5)
		p.col = EMBER[math.random(1, #EMBER)]
		p.x, p.y = rnd(0, w), init and rnd(0, h) or h + 6
		p.vy, p.vx, p.ph = -rnd(35, 95), rnd(-14, 14), rnd(0, 6.28)
		p.life = rnd(1.6, 3.2)
		p.age = init and rnd(0, p.life) or 0
	end,
	step = function(p, dt, w, h)
		p.age += dt
		p.y += p.vy * dt
		p.x += (p.vx + math.sin(p.age * 5 + p.ph) * 10) * dt
		local k = p.age / p.life
		if k >= 1 or p.y < -8 then FXDefs.Fire.reset(p, w, h, false) k = 0 end
		local sz = math.max(1, p.base * (1 - k * 0.6))
		p.f.Size = UDim2.fromOffset(sz, sz)
		p.f.BackgroundColor3 = p.col
		p.f.BackgroundTransparency = 0.3 + 0.7 * k
		p.f.Position = UDim2.fromOffset(p.x, p.y)
	end,
}
local PETAL = { C3(255, 160, 190), C3(255, 200, 215), C3(255, 235, 240) }
FXDefs.Petals = {
	count = 22,
	make = function(layer) return { f = fxFrame(layer, true) } end,
	reset = function(p, w, h, init)
		p.f.Size = UDim2.fromOffset(rnd(6, 9), rnd(4, 6))
		p.f.BackgroundColor3 = PETAL[math.random(1, #PETAL)]
		p.f.BackgroundTransparency = rnd(0.3, 0.6)
		p.x, p.y = rnd(0, w), init and rnd(0, h) or -8
		p.vy, p.vx, p.ph, p.t = rnd(25, 55), rnd(8, 26), rnd(0, 6.28), 0
		p.rot, p.rv = rnd(0, 360), rnd(-120, 120)
	end,
	step = function(p, dt, w, h)
		p.t += dt
		p.y += p.vy * dt
		p.x += (p.vx + math.sin(p.t * 1.6 + p.ph) * 16) * dt
		p.rot += p.rv * dt
		if p.y > h + 10 or p.x > w + 14 then FXDefs.Petals.reset(p, w, h, false) end
		p.f.Rotation = p.rot
		p.f.Position = UDim2.fromOffset(p.x, p.y)
	end,
}
FXDefs.Stars = {
	count = 3,
	make = function(layer)
		local f = fxFrame(layer, false)
		f.Rotation = 25
		f.Visible = false
		New("UIGradient", { Transparency = NumberSequence.new(1, 0) }, f)
		return { f = f }
	end,
	reset = function(p, w, h, init)
		p.active = false
		p.f.Visible = false
		p.wait = init and rnd(0, 3) or rnd(1.5, 4)
	end,
	step = function(p, dt, w, h)
		if not p.active then
			p.wait -= dt
			if p.wait <= 0 then
				p.active = true
				p.age, p.life = 0, rnd(0.8, 1.3)
				p.x, p.y = rnd(0, w * 0.8), rnd(-10, h * 0.4)
				p.vx = rnd(240, 320)
				p.f.Size = UDim2.fromOffset(rnd(50, 80), 2)
				p.f.BackgroundColor3 = Theme.Accent
				p.f.Visible = true
			end
			return
		end
		p.age += dt
		p.x += p.vx * dt
		p.y += p.vx * 0.466 * dt
		p.f.BackgroundTransparency = 0.2 + 0.8 * (p.age / p.life)
		p.f.Position = UDim2.fromOffset(p.x, p.y)
		if p.age >= p.life then FXDefs.Stars.reset(p, w, h, false) end
	end,
}
MX.EffectList = { "None", "Stars", "Snow", "Rain", "Fire", "Petals" }

function Window:_FXStop()
	if self.FXConn then
		self.FXConn:Disconnect()
		self.FXConn = nil
	end
	if self.FXParts then
		for _, p in ipairs(self.FXParts) do p.f:Destroy() end
		self.FXParts = nil
	end
end

function Window:SetEffect(name)
	if name == nil or name == false or name == "Off" then name = "None" end
	self:_FXStop()
	self.Effect = name
	local def = FXDefs[name]
	if not def then
		self.FX.Visible = false
		if MX.Options.effect and MX.Options.effect.Value ~= "None" then MX.Options.effect:Set("None", true) end
		return
	end
	self.FX.Visible = true
	local sz = self.FX.AbsoluteSize / MX.Scale
	local w, h = math.max(sz.X, 200), math.max(sz.Y, 200)
	local n = math.max(1, math.floor(def.count * (Touch and 0.6 or 1) * (self.FXScale or 1) + 0.5))
	self.FXParts = {}
	for i = 1, n do
		local p = def.make(self.FX)
		def.reset(p, w, h, true)
		self.FXParts[i] = p
	end
	local slow = 0
	self.FXConn = RunService.Heartbeat:Connect(function(dt)
		if MX.Dead or not self.Open or not self.Main.Visible or not self.FXParts then
			slow = 0
			return
		end
		if MX.AutoPerformance ~= false then
			if dt > 0.04 then slow += dt else slow = math.max(0, slow - dt * 2) end
			if slow > 2.5 and (self.FXScale or 1) > 0.35 then
				slow = 0
				self.FXScale = math.max(0.35, (self.FXScale or 1) * 0.5)
				task.defer(function()
					if MX.Dead then return end
					self:SetEffect(self.Effect)
					if not MX._perfNote then
						MX._perfNote = true
						MX:Info("Performance", "Effects were reduced to keep the UI smooth.", 3)
					end
				end)
				return
			end
		end
		dt = math.min(dt, 0.05)
		local s = self.FX.AbsoluteSize / MX.Scale
		for _, p in ipairs(self.FXParts) do def.step(p, dt, s.X, s.Y) end
	end)
	if MX.Options.effect and MX.Options.effect.Value ~= name then MX.Options.effect:Set(name, true) end
end
function Window:GetEffect() return self.Effect or "None" end
function Window:_Goto(e)
	local c = e.cont
	local owner = c.Owner
	if owner then owner:Select() end
	RevealChain(c)
	task.spawn(function()
		task.wait()
		task.wait()
		local page = owner and owner.Frame
		if page and e.row.Parent then
			local y = e.row.AbsolutePosition.Y - page.AbsolutePosition.Y + page.CanvasPosition.Y - 30
			page.CanvasPosition = Vector2.new(0, math.max(0, y))
		end
		if e.row:IsA("Frame") then
			local glow = New("UIStroke", { Thickness = 2, Color = Theme.Accent, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, e.row)
			Tween(glow, { Transparency = 1 }, 1.2)
			task.delay(1.3, function() glow:Destroy() end)
		end
	end)
end

local function PaletteButton(parent, icon, order, size, tok)
	local b = Box(parent, { Size = UDim2.fromOffset(size, size), LayoutOrder = order }, "Element", 6)
	local ic = MakeIcon(b, icon, 16, tok == nil and "Sub" or tok)
	ic.AnchorPoint = Vector2.new(0.5, 0.5)
	ic.Position = UDim2.fromScale(0.5, 0.5)
	local h = Hit(b, 3)
	Hover(h, b, "Element", "Hover")
	return b, h, ic
end

MX.Locked = false
function MX:SetLocked(v)
	MX.Locked = v and true or false
	local o = MX.Options.ui_locked
	if o and o.Value ~= MX.Locked then o:Set(MX.Locked, true) end
end
function MX:GetLocked() return MX.Locked end

function Window:OpenProfile()
	if not self.Profile then return end
	self.Profile.refresh()
	MX:ShowPopup(self.Profile.frame, self.ProfileCard, { Placement = "RightBottom" })
end

function Window:_BuildProfile()
	local win = self
	if not win.ProfileCard then return end
	local f = NewPopupFrame(250, nil)
	Pad(f, 8, 8, 8, 8)
	List(f, 3)
	local values = {}
	local function refresh()
		for _, e in ipairs(values) do e[1].Text = e[2]() end
		if win.ProfileAvatar and win.Profile and win.Profile.avatar then win.Profile.avatar.Image = win.ProfileAvatar.Image end
	end
	local hd = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), LayoutOrder = 1 }, f)
	local av = New("ImageLabel", { Size = UDim2.fromOffset(34, 34), Position = UDim2.new(0, 6, 0.5, -17), BackgroundTransparency = 0, BorderSizePixel = 0, Image = win.ProfileAvatar and win.ProfileAvatar.Image or "" }, hd)
	Bind(av, { BackgroundColor3 = "Element" })
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, av)
	Lbl(hd, { Text = LocalPlayer.DisplayName, Position = UDim2.new(0, 50, 0, 6), Size = UDim2.new(1, -56, 0, 18), TextSize = 14, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
	Lbl(hd, { Text = "@" .. LocalPlayer.Name, Position = UDim2.new(0, 50, 0, 24), Size = UDim2.new(1, -56, 0, 14), TextSize = 11, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
	Box(f, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 2, BackgroundTransparency = 0.5 }, "Border")
	local order = 2
	local function prow(icon, key, valueFn, onTap, red)
		order += 1
		local r = New("Frame", { Size = UDim2.new(1, 0, 0, Touch and 38 or 34), LayoutOrder = order, BackgroundTransparency = 1, BorderSizePixel = 0 }, f)
		New("UICorner", { CornerRadius = UDim.new(0, 7) }, r)
		local ic = MakeIcon(r, icon, 16, red and "Danger" or "Sub")
		ic.AnchorPoint = Vector2.new(0, 0.5)
		ic.Position = UDim2.new(0, 10, 0.5, 0)
		Lbl(r, { Text = key, Position = UDim2.new(0, 36, 0, 0), Size = UDim2.new(0.5, -36, 1, 0), TextSize = 13, Tr = true }, red and "Danger" or "Text")
		if valueFn then
			local v = Lbl(r, { Text = valueFn(), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -28, 0, 0), Size = UDim2.new(0.5, -30, 1, 0), TextXAlignment = RIGHT, TextSize = 12, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
			values[#values + 1] = { v, valueFn }
			local ch = MakeIcon(r, "chevron-right", 12, "Sub")
			ch.AnchorPoint = Vector2.new(1, 0.5)
			ch.Position = UDim2.new(1, -10, 0.5, 0)
		end
		local h = Hit(r, 3)
		h.MouseEnter:Connect(function()
			r.BackgroundColor3 = Theme.Hover
			r.BackgroundTransparency = 0.5
		end)
		h.MouseLeave:Connect(function() r.BackgroundTransparency = 1 end)
		Tap(h, function() onTap(r) end)
		return r
	end

	local function openNew(anchor)
		ListPopup(anchor, {
			Title = "New Language", Values = MX:AvailableLanguages(), Search = true, Width = 210, AlignRight = true,
			IsSel = function() return false end,
			OnPick = function(v)
				MX:AddLanguage(v)
				MX:SetLanguage(v)
				MX:Notify({ Type = "Success", Title = "Language added", Content = v, Duration = 2 })
				MX:ClosePopup()
			end,
		})
	end
	local function openLanguage(r)
		local lf
		lf = ListPopup(r, {
			Values = MX.Lang.List, Search = true, Width = 200, AlignRight = true,
			IsSel = function(v) return v == MX.Lang.Current end,
			OnPick = function(v) MX:SetLanguage(v) end,
			Footer = { Text = "Create Language", Icon = "plus", OnTap = function() openNew(lf) end },
		})
	end
	local function allThemes()
		local out = {}
		for _, n in ipairs(MX.ThemeOrder) do out[#out + 1] = n end
		for _, n in ipairs(MX:GetCustomThemes()) do out[#out + 1] = n end
		return out
	end
	local keyRow
	prow("globe", "Language", function() return MX.Lang.Current end, openLanguage)
	prow("palette", "Theme", function() return MX.ThemeName end, function(r)
		ListPopup(r, {
			Values = allThemes(), Search = true, Width = 200, AlignRight = true,
			IsSel = function(v) return v == MX.ThemeName end,
			OnPick = function(v) MX:SetTheme(v) end,
		})
	end)
	keyRow = prow("keyboard", "Menu Key", function() return "[" .. KeyLabel(MX.MenuKeyCode) .. "]" end, function()
		if MX.Listening then return end
		for _, e in ipairs(values) do
			if e[2] and e[3] == "key" then e[1].Text = "[...]" end
		end
		MX:Listen(function(r)
			if r == false then refresh() return end
			if r == nil or r.EnumType == Enum.KeyCode then MX:SetMenuKey(r) end
			refresh()
		end)
	end)
	values[#values][3] = "key"
	if not UIS.KeyboardEnabled then keyRow.Visible = false end
	order += 1
	Box(f, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = order, BackgroundTransparency = 0.5 }, "Border")
	prow("power", "Unload", nil, function()
		MX:CloseAllPopups()
		win:ConfirmUnload()
	end, true)

	MX.Options.menu_key = {
		Get = function() return MX.MenuKeyCode end,
		Serialize = function() return KeyEncode(MX.MenuKeyCode) end,
		Deserialize = function(_, v)
			local k = KeyDecode(v)
			MX:SetMenuKey(k)
			refresh()
		end,
	}
	table.insert(MX.Lang.Listeners, refresh)
	Watch(f, refresh)
	win.Profile = { frame = f, refresh = refresh, avatar = av }
end

local function FetchGameName(apply)
	task.spawn(function()
		local ok, product = pcall(function() return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId) end)
		if ok and type(product) == "table" and product.Name then apply(tostring(product.Name)) end
	end)
end

local function RoundBox(frame, tok, side)
	New("UICorner", { CornerRadius = UDim.new(0, 10) }, frame)
	local top = Box(frame, { Size = UDim2.new(1, 0, 0, 14), ZIndex = 0 }, tok)
	GlassOn(top, 1)
	local edge
	if side == "left" then
		edge = Box(frame, { Size = UDim2.new(0, 14, 1, 0), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), ZIndex = 0 }, tok)
	else
		edge = Box(frame, { Size = UDim2.new(0, 14, 1, 0), ZIndex = 0 }, tok)
	end
	GlassOn(edge, 1)
end

function MX:CreateWindow(o)
	o = o or {}
	if o.TextScale then MX.TextScale = o.TextScale end
	local win = setmetatable({ Tabs = {}, Pages = {}, Index = {}, Cats = {}, Open = true, Cols = 2, ClosedByUser = false }, WindowMT)
	table.insert(MX.Windows, win)
	MX.Window = win
	win.BaseW = (o.Size and o.Size.X) or 724
	win.BaseH = (o.Size and o.Size.Y) or 412
	win.DefaultW, win.DefaultH = win.BaseW, win.BaseH
	win.WatermarkDefault = o.Watermark == true
	if o.AutoExecute then MX.LoaderCode = o.AutoExecute end
	win.MinW = (o.MinSize and o.MinSize.X) or 300
	win.MinH = (o.MinSize and o.MinSize.Y) or 240
	win.TabWidth = o.TabWidth or 150
	win.CollapsedWidth = o.CollapsedWidth or 50
	win.Collapsed = o.Collapsed or false
	win.AutoCollapse = o.Collapsed == nil
	win.SearchWidth = o.SearchWidth or 150
	win.TitleText = o.Title or "MX HUB"
	win.HH = 40
	win.FH = o.Footer ~= false and 22 or 0
	if o.Theme and MX.Themes[o.Theme] then MX:SetTheme(o.Theme, true) end
	if o.Glass ~= false then MX:SetGlass(true) end
	if o.ToggleKeys then MX:_SetMenuKeys(o.ToggleKeys) elseif o.ToggleKey then MX:_SetMenuKeys({ Enum.KeyCode.Insert, o.ToggleKey }) end

	local main = Box(WinLayer, { Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(win.BaseW, win.BaseH), ClipsDescendants = true }, "Window", 10, "Border")
	GlassOn(main, 0.2)
	win.Main = main
	win.ScaleObj = Scaled(main)
	local HH = win.HH

	local header = Box(main, { Size = UDim2.new(1, 0, 0, HH), ZIndex = 3 }, "Panel", 10)
	GlassOn(header, 1)
	local hfill = Box(header, { Size = UDim2.new(1, 0, 0, 12), Position = UDim2.new(0, 0, 1, -12) }, "Panel")
	GlassOn(hfill, 1)
	local hline = Box(header, { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1) }, "Border")
	hline.BackgroundTransparency = 0.5
	local hl = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, Position = UDim2.new(0, 12, 0, 0), ZIndex = 4 }, header)
	List(hl, 9, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local bsz = 28
	local logo = o.Logo ~= nil and Picture(hl, o.Logo, { Size = UDim2.fromOffset(28, 28) }, 8) or MXLogo(hl, 28)
	logo.LayoutOrder = 1
	if o.Collapsible ~= false then Tap(Hit(logo, 3), function() win:ToggleSidebar() end) end
	win.TitleLabel = Lbl(hl, { Text = tostring(o.Title or "MX HUB"), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, FontFace = FONT.UiHeavy, TextSize = 19, LayoutOrder = 2 })
	if o.SubTitle ~= false then
		win.SubDivider = Lbl(hl, { Text = "/", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 17, LayoutOrder = 3 }, "Sub")
		win.SubLabel = Lbl(hl, { Text = "", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 4 }, "Sub")
		New("UISizeConstraint", { MaxSize = Vector2.new(150, math.huge) }, win.SubLabel)
		win.SubLabel.Text = tostring(o.SubTitle or "")
	end
	local function pill(order)
		local p = Box(hl, { Size = UDim2.fromOffset(0, 22), AutomaticSize = AX, LayoutOrder = order }, "Card", 11, "Border")
		List(p, 5, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		Pad(p, 0, 10, 0, 10)
		return p
	end
	if o.Version ~= false then
		win.VersionPill = pill(5)
		Lbl(win.VersionPill, { Text = tostring(o.Version or "v" .. MX.Version), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 12, FontFace = FONT.Med, LayoutOrder = 1 }, "Accent")
	end
	win.StatusPill = pill(6)
	win.StatusDot = New("Frame", { Size = UDim2.fromOffset(7, 7), BorderSizePixel = 0, LayoutOrder = 1 }, win.StatusPill)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, win.StatusDot)
	win.StatusText = Lbl(win.StatusPill, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 12, LayoutOrder = 2 }, "Sub")
	if o.Status ~= false then win:SetStatus(o.Status or "Idle") end
	win.StatusPill.Visible = win.StatusText.Text ~= ""
	local hr = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, ZIndex = 4 }, header)
	List(hr, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center)
	win.HeaderLeft, win.HeaderRight = hl, hr
	hl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() win:_FitSearch() end)
	if o.SubTitle == nil then
		FetchGameName(function(name)
			if win.SubLabel.Text == "" then win:SetSubTitle(name) end
		end)
	end

	if o.Language ~= false then
		local lb, lh = PaletteButton(hr, "globe", 2, bsz)
		win.LangBtn = lb
		Tap(lh, function() MX:OpenLanguage(lb) end)
	end

	if o.Search ~= false then
		local sw = Box(hr, { Size = UDim2.new(0, win.SearchWidth, 0, bsz), LayoutOrder = 3 }, "Card", 8, "Border")
		win.SearchWrap = sw
		local glass = MakeIcon(sw, "search", 14, "Sub")
		glass.AnchorPoint = Vector2.new(0, 0.5)
		glass.Position = UDim2.new(0, 9, 0.5, 0)
		local sb = New("TextBox", { BackgroundTransparency = 1, Size = UDim2.new(1, -36, 1, 0), Position = UDim2.new(0, 30, 0, 0), Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT, ClipsDescendants = true }, sw)
		Bind(sb, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
		win.SearchBox = sb
		Tr(sb, "Search...", "PlaceholderText")
		local res = Box(main, { Size = UDim2.new(0, 280, 0, 0), AutomaticSize = AY, Visible = false, ZIndex = 30, Active = true }, "Card", 8, "Border")
		Pad(res, 4, 4, 4, 4)
		List(res, 2)
		local function refresh()
			for _, c in ipairs(res:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			local q = sb.Text:lower()
			if q == "" then res.Visible = false return end
			local n = 0
			for _, e in ipairs(win.Index) do
				if e.row.Parent and tostring(e.title):lower():find(q, 1, true) then
					n += 1
					if n > 8 then break end
					local it = Box(res, { Size = UDim2.new(1, 0, 0, 36), LayoutOrder = n }, nil, 5)
					it.BackgroundTransparency = 1
					Lbl(it, { Text = tostring(e.title), Position = UDim2.new(0, 8, 0, 2), Size = UDim2.new(1, -16, 0, 17), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd })
					local path = (e.cont.Owner and (e.cont.Owner.Key or e.cont.Owner.Title) or "") .. (e.cont.SecTitle and e.cont.SecTitle ~= "" and (" > " .. e.cont.SecTitle) or "")
					Lbl(it, { Text = path, Position = UDim2.new(0, 8, 0, 19), Size = UDim2.new(1, -16, 0, 14), TextSize = 11, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
					local h = Hit(it, 3)
					h.MouseEnter:Connect(function() it.BackgroundColor3 = Theme.Hover it.BackgroundTransparency = 0.3 end)
					h.MouseLeave:Connect(function() it.BackgroundTransparency = 1 end)
					Tap(h, function()
						res.Visible = false
						sb.Text = ""
						win:_Goto(e)
					end)
				end
			end
			if n == 0 then
				Lbl(res, { Text = "No results", Size = UDim2.new(1, 0, 0, 30), TextXAlignment = CENTER, TextSize = 13 }, "Sub")
			end
			local ap = sw.AbsolutePosition - main.AbsolutePosition
			local s = MX.Scale
			res.Position = UDim2.fromOffset(math.max(6, math.min(ap.X / s + sw.AbsoluteSize.X / s - 280, win.W - 286)), (ap.Y + sw.AbsoluteSize.Y) / s + 6)
			res.Visible = true
		end
		sb:GetPropertyChangedSignal("Text"):Connect(refresh)
		sb.FocusLost:Connect(function() task.delay(0.6, function() if not sb:IsFocused() then res.Visible = false end end) end)
		sb.Focused:Connect(refresh)
		Conn(UIS.InputBegan, function(i)
			if i.KeyCode == Enum.KeyCode.Slash and not UIS:GetFocusedTextBox() and win.Open then
				task.defer(function()
					sb:CaptureFocus()
					task.wait()
					if sb.Text:sub(-1) == "/" then sb.Text = sb.Text:sub(1, -2) end
				end)
			end
		end)
	end

	local xb, xh = PaletteButton(hr, "x", 4, bsz)
	Tap(xh, function()
		win:ConfirmUnload()
	end)

	local startPos
	Drag(header, {
		Begin = function()
			if MX.Locked then return false end
			startPos = main.Position
		end,
		Move = function(pos, origin)
			local d = pos - origin
			local vp, s = win.VP or Gui.AbsoluteSize, MX.Scale
			local mx = math.max(0, (vp.X - win.W * s) / 2)
			local my = math.max(0, (vp.Y - win.H * s) / 2)
			main.Position = UDim2.new(0.5, math.clamp(startPos.X.Offset + d.X, -mx, mx), 0.5, math.clamp(startPos.Y.Offset + d.Y, -my, my))
		end,
	})

	local sidebar = Box(main, { Position = UDim2.new(0, 0, 0, HH), Size = UDim2.new(0, win.TabWidth, 1, -HH), ClipsDescendants = true }, "Side")
	GlassOn(sidebar, 1)
	RoundBox(sidebar, "Side", "left")
	Box(sidebar, { Size = UDim2.new(0, 1, 1, 0), AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), BackgroundTransparency = 0.5, ZIndex = 2 }, "Border")
	win.Sidebar = sidebar
	local profileH = o.Profile ~= false and 52 or 0
	win.ProfileH = profileH
	local sl = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.new(1, 0, 1, -profileH), CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ScrollBarThickness = 0, ScrollingDirection = Enum.ScrollingDirection.Y }, sidebar)
	List(sl, 3)
	Pad(sl, 2, 7, 6, 7)
	win.SideList = sl
	table.insert(win.Pages, sl)
	if o.Search ~= false then
		local find = Box(sidebar, { Position = UDim2.fromOffset(7, 8), Size = UDim2.new(1, -14, 0, 27) }, "Card", 8, "Border")
		win.SideFind = find
		local glass = MakeIcon(find, "search", 14, "Sub")
		glass.AnchorPoint = Vector2.new(0, 0.5)
		glass.Position = UDim2.new(0, 9, 0.5, 0)
		local box = New("TextBox", { BackgroundTransparency = 1, Position = UDim2.fromOffset(30, 0), Size = UDim2.new(1, -34, 1, 0), Text = "", PlaceholderText = "Search", ClearTextOnFocus = false, FontFace = FONT.Reg, TextSize = TS(13), TextXAlignment = LEFT, ClipsDescendants = true }, find)
		Bind(box, { TextColor3 = "Text", PlaceholderColor3 = "Sub" })
		Tr(box, "Search", "PlaceholderText")
		box:GetPropertyChangedSignal("Text"):Connect(function()
			local query = box.Text:lower()
			for _, t in ipairs(win.Tabs) do
				t.Btn.Visible = query == "" or t.Label.Text:lower():find(query, 1, true) ~= nil
			end
			win:_ApplySide()
			if query == "" then return end
			for _, c in ipairs(win.Cats) do c.l.Visible = false end
		end)
	end
	if profileH > 0 then
		local pf = Box(sidebar, { Size = UDim2.new(1, 0, 0, profileH), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0) }, "Panel")
		GlassOn(pf, 1)
		Box(pf, { Size = UDim2.new(1, -16, 0, 1), Position = UDim2.new(0, 8, 0, 0), BackgroundTransparency = 0.5 }, "Border")
		local av = New("ImageLabel", { Size = UDim2.fromOffset(30, 30), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0, 23, 0.5, 0), BackgroundTransparency = 0, BorderSizePixel = 0, Image = "" }, pf)
		Bind(av, { BackgroundColor3 = "Element" })
		New("UICorner", { CornerRadius = UDim.new(1, 0) }, av)
		local online = Box(av, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(10, 10) }, "Success", 5, "Window")
		online.ZIndex = 2
		task.spawn(function()
			local ok, img = pcall(function() return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
			if ok and av.Parent then
				av.Image = img
				if win.Profile and win.Profile.avatar then win.Profile.avatar.Image = img end
			end
		end)
		local nf = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 43, 0, 0), Size = UDim2.new(1, -46, 1, 0) }, pf)
		List(nf, 0, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		Lbl(nf, { Text = LocalPlayer.DisplayName, Size = UDim2.new(1, 0, 0, 16), TextSize = 13, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1 })
		Lbl(nf, { Text = "@" .. LocalPlayer.Name, Size = UDim2.new(1, 0, 0, 14), TextSize = 11, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2 }, "Sub")
		local ph = Hit(pf, 4)
		Hover(ph, pf, "Panel", "Hover")
		Tap(ph, function() win:OpenProfile() end)
		win.ProfileName, win.ProfileAvatar, win.ProfileCard = nf, av, pf
	end

	local content = Box(main, { Position = UDim2.new(0, win.TabWidth, 0, HH), Size = UDim2.new(1, -win.TabWidth, 1, -HH - win.FH), ClipsDescendants = true }, "Panel")
	GlassOn(content, 1)
	RoundBox(content, "Panel", "right")
	win.Content = content
	local fx = New("Frame", { Name = "FX", BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ClipsDescendants = true, ZIndex = 3, Visible = false }, content)
	New("UICorner", { CornerRadius = UDim.new(0, 10) }, fx)
	win.FX = fx
	win.TitleBar = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36), ZIndex = 4 }, content)
	win.PageName = Lbl(win.TitleBar, { Position = UDim2.fromOffset(12, 0), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, FontFace = FONT.UiHeavy, TextSize = 26 })
	win.PageHost = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 34), Size = UDim2.new(1, 0, 1, -34), ClipsDescendants = true }, content)
	table.insert(MX.Lang.Listeners, function()
		if win.Selected then win.PageName.Text = MX:T(win.Selected.Title) end
	end)

	if win.FH > 0 then
		local foot = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, win.TabWidth, 1, 0), Size = UDim2.new(1, -win.TabWidth, 0, win.FH) }, main)
		win.Foot = foot
		Box(foot, { Size = UDim2.new(1, 0, 0, 1), BackgroundTransparency = 0.5 }, "Border")
		local dot = Box(foot, { Position = UDim2.new(0, 14, 0.5, -3), Size = UDim2.fromOffset(6, 6) }, "Accent", 3)
		dot.BackgroundTransparency = 0
		local themeName = Lbl(foot, { Text = MX.ThemeName, Position = UDim2.fromOffset(27, 0), Size = UDim2.new(0.5, -27, 1, 0), TextSize = 11, FontFace = FONT.Reg }, "Sub")
		Lbl(foot, { Text = type(o.Footer) == "string" and o.Footer or win.TitleText, Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0.5, -24, 1, 0), TextSize = 11, FontFace = FONT.Reg, TextXAlignment = RIGHT }, "Sub")
		Watch(themeName, function(name) themeName.Text = name end)
	end

	if o.Resizable ~= false then
		local grip = New("TextButton", { Text = "◢", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(Touch and 28 or 20, Touch and 28 or 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), FontFace = FONT.Bold, TextSize = 11, ZIndex = 5 }, main)
		Bind(grip, { TextColor3 = "Sub" })
		local sw0, sh0
		Drag(grip, {
			Begin = function()
				if MX.Locked then return false end
				win.BaseW, win.BaseH = win.W, win.H
				sw0, sh0 = win.W, win.H
			end,
			Move = function(pos, origin)
				local d = (pos - origin) / MX.Scale
				win.BaseW = math.max(win.MinW, sw0 + d.X)
				win.BaseH = math.max(win.MinH, sh0 + d.Y)
				win:_Fit()
			end,
		})
	end

	Conn(Gui:GetPropertyChangedSignal("AbsoluteSize"), function() win:_Fit() end)
	local cam = workspace.CurrentCamera
	if cam then Conn(cam:GetPropertyChangedSignal("ViewportSize"), function() win:_Fit() end) end
	win:_Fit()
	task.spawn(function()
		for _ = 1, 8 do
			RunService.RenderStepped:Wait()
			if MX.Dead or not win.Main.Parent then return end
			win:_Fit()
		end
	end)
	win:SetEffect(o.Effect or (o.Stars and "Stars") or "None")
	if o.NotifyPosition then MX:SetNotifyPosition(o.NotifyPosition) end
	MX.Options.window_geometry = {
		Type = "Window",
		Serialize = function()
			local p = main.Position
			return { x = math.floor(p.X.Offset + 0.5), y = math.floor(p.Y.Offset + 0.5), w = math.floor(win.BaseW + 0.5), h = math.floor(win.BaseH + 0.5) }
		end,
		Deserialize = function(_, v)
			if type(v) ~= "table" then return end
			if tonumber(v.w) and tonumber(v.h) then
				win.BaseW = math.max(win.MinW, tonumber(v.w))
				win.BaseH = math.max(win.MinH, tonumber(v.h))
			end
			if tonumber(v.x) and tonumber(v.y) then main.Position = UDim2.new(0.5, tonumber(v.x), 0.5, tonumber(v.y)) end
			win:_Fit()
		end,
	}

	local mbOpt = o.MobileButton
	if mbOpt == nil then mbOpt = "Auto" end
	if mbOpt == true or type(mbOpt) == "table" or (mbOpt == "Auto" and Touch) then
		win:SetMobileButton(true, type(mbOpt) == "table" and mbOpt or nil)
	end
	if o.Watermark == true and not MX.Watermark then MX:EnsureWatermark(win.TitleText) end
	if o.KeybindList ~= false and not MX.KeyList then MX:EnsureKeyList() end
	if o.Home ~= false then win:_BuildHome(type(o.Home) == "table" and o.Home or nil) end
	if o.Settings ~= false then win:AddSettingsTab(type(o.Settings) == "table" and o.Settings or nil) end
	if not win.Selected and win.Tabs[1] then win.Tabs[1]:Select() end
	win:_BuildProfile()
	win:_ApplySide()
	return win
end

function Window:_UpdateMobileBtn()
	local b = self.MobileBtn
	if b then b.Visible = (self.MobileOpts == nil or self.MobileOpts.HideWhenOpen ~= true) or not self.Open end
end

local function FloatToggle(opts, onTap)
	local size = opts.Size or 46
	local btn = New("Frame", { Name = "MXToggle", Size = UDim2.fromOffset(size, size), BorderSizePixel = 0, ZIndex = 70, Position = opts.Position or UDim2.new(0, 20, 0, 100) }, Gui)
	Bind(btn, { BackgroundColor3 = "Card" })
	New("UICorner", { CornerRadius = UDim.new(0, 12) }, btn)
	local stroke = New("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, btn)
	Bind(stroke, { Color = "Accent" })
	local inner = math.floor(size * 0.66)
	local logo
	if opts.Image ~= nil then
		logo = Picture(btn, opts.Image, { Size = UDim2.fromOffset(inner, inner) }, 8)
	elseif opts.Icon then
		logo = MakeIcon(btn, opts.Icon, inner - 6, "Accent")
	else
		logo = MXLogo(btn, inner)
	end
	logo.AnchorPoint = Vector2.new(0.5, 0.5)
	logo.Position = UDim2.fromScale(0.5, 0.5)
	local hit = Hit(btn, 5)

	local moved, dragStart, startPos, dragInput = false, nil, nil, nil
	local function place(position)
		local bounds = Gui.AbsoluteSize
		if bounds.X <= 0 or bounds.Y <= 0 then return end
		local x = math.clamp(position.X.Scale * bounds.X + position.X.Offset, 0, math.max(0, bounds.X - size))
		local y = math.clamp(position.Y.Scale * bounds.Y + position.Y.Offset, 0, math.max(0, bounds.Y - size))
		if opts.Draggable == false then
			btn.Position = UDim2.new(position.X.Scale, x - position.X.Scale * bounds.X, position.Y.Scale, y - position.Y.Scale * bounds.Y)
		else
			btn.Position = UDim2.fromOffset(x, y)
		end
	end
	local home = btn.Position
	local conns = { Conn(Gui:GetPropertyChangedSignal("AbsoluteSize"), function() place(opts.Draggable == false and home or btn.Position) end) }
	if opts.Draggable ~= false then
		conns[#conns + 1] = Conn(UIS.InputChanged, function(input)
			if not dragInput then return end
			if input.UserInputType == Enum.UserInputType.MouseMovement or input == dragInput then
				local delta = input.Position - dragStart
				if not moved and delta.Magnitude < 14 then return end
				moved = true
				place(UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y))
			end
		end)
		conns[#conns + 1] = Conn(UIS.InputEnded, function(input)
			if dragInput and (input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1) then dragInput = nil end
		end)
	end
	hit.InputBegan:Connect(function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		moved = false
		if MX.Locked or opts.Draggable == false then return end
		dragStart, startPos, dragInput = input.Position, btn.Position, input
	end)
	Tap(hit, function()
		if not moved then onTap() end
	end)
	task.defer(function() place(home) end)
	return btn, conns
end

function Window:SetMobileButton(on, opts)
	if self.MobileBtn then
		self.MobileBtn:Destroy()
		self.MobileBtn = nil
		for _, c in ipairs(self._mbConns) do c:Disconnect() end
	end
	if not on then return end
	self.MobileOpts = opts or self.MobileOpts or {}
	self.MobileBtn, self._mbConns = FloatToggle(self.MobileOpts, function() self:Toggle() end)
	self:_UpdateMobileBtn()
end

function MX:Destroy()
	if MX.Dead then return end
	if MX.AutoSave and MX.LoadedConfig then pcall(function() MX:SaveConfig(MX.LoadedConfig) end) end
	for _, fn in ipairs(MX.Cleanups or {}) do pcall(fn) end
	MX.Dead = true
	pcall(MX.ClosePopup, MX)
	for _, w in ipairs(MX.Windows or {}) do pcall(w._FXStop, w) end
	for _, c in ipairs(Conns) do pcall(function() c:Disconnect() end) end
	if MX._notify and type(MX._notify.Destroy) == "function" then pcall(MX._notify.Destroy, MX._notify) end
	if Gui then Gui:Destroy() end
	if genv.MXUI == MX then genv.MXUI = nil end
end

function MX:_KeyListRefresh()
	if MX.KeyList then MX.KeyList:Refresh() end
end

local Corners = {
	TopRight = { Vector2.new(1, 0), 1, 0, -1, 1 }, TopLeft = { Vector2.new(0, 0), 0, 0, 1, 1 },
	BottomRight = { Vector2.new(1, 1), 1, 1, -1, -1 }, BottomLeft = { Vector2.new(0, 1), 0, 1, 1, -1 },
}
local function Place(frame, corner, margin)
	local c = Corners[corner] or Corners.TopRight
	frame.AnchorPoint = c[1]
	frame.Position = UDim2.new(c[2], c[4] * margin, c[3], c[5] * margin)
end

function MX:_Clamp(frame, pos)
	pos = pos or frame.Position
	local layer = frame.Parent
	if not layer then return pos end
	local ls, fs, ap = layer.AbsoluteSize, frame.AbsoluteSize, frame.AnchorPoint
	local function axis(scale, offset, size, anchor, total)
		local lo = anchor * size - scale * total
		local hi = total - size + anchor * size - scale * total
		return math.clamp(offset, lo, math.max(lo, hi))
	end
	return UDim2.new(pos.X.Scale, axis(pos.X.Scale, pos.X.Offset, fs.X, ap.X, ls.X), pos.Y.Scale, axis(pos.Y.Scale, pos.Y.Offset, fs.Y, ap.Y, ls.Y))
end

function MX:CreateWatermark(o)
	o = o or {}
	if MX.Watermark then MX.Watermark:Destroy() end
	local wm = { Visible = o.Visible ~= false, Items = {} }
	local frame = Box(FloatLayer, { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = AX, Visible = wm.Visible }, "Card", 7, "Border")
	GlassOn(frame, 0.2)
	Scaled(frame)
	Place(frame, o.Position or "TopRight", o.Margin or 10)
	Pad(frame, 0, 10, 0, 6)
	List(frame, 10, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	local logo = MXLogo(frame, 18)
	logo.LayoutOrder = 0
	local titleLbl
	if o.Title ~= false then
		titleLbl = Lbl(frame, { Text = tostring(o.Title or "MX HUB"), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, FontFace = FONT.Bold, TextSize = 13, LayoutOrder = 1 })
	end
	Drag(frame, {
		Begin = function()
			if MX.Locked then return false end
			wm._sp = frame.Position
		end,
		Move = function(pos, origin)
			local d = pos - origin
			local p = wm._sp
			frame.Position = MX:_Clamp(frame, UDim2.new(p.X.Scale, p.X.Offset + d.X, p.Y.Scale, p.Y.Offset + d.Y))
		end,
	})
	function wm:Add(name, value, key)
		key = key or name
		if key then
			for _, it in ipairs(self.Items) do
				if it.Key == key then
					it.Value = value
					it.Name = name
					it:Update()
					return it
				end
			end
		end
		local item = { Name = name, Value = value, Key = key }
		local l = Lbl(frame, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 12, RichText = true, LayoutOrder = 10 + #self.Items }, "Text")
		item.Label = l
		function item:Update()
			local v = self.Value
			if type(v) == "function" then
				local ok, r = pcall(v)
				v = ok and r or "?"
			end
			local nm = self.Name and ('<font color="' .. Hex(Theme.Sub) .. '">' .. tostring(self.Name) .. "</font> ") or ""
			l.Text = nm .. tostring(v)
		end
		function item:Set(v) self.Value = v self:Update() end
		function item:SetName(n) self.Name = n self:Update() end
		function item:SetVisible(v) l.Visible = v end
		function item:Remove()
			l:Destroy()
			local i = table.find(wm.Items, self)
			if i then table.remove(wm.Items, i) end
		end
		item:Update()
		table.insert(self.Items, item)
		return item
	end
	function wm:AddFPS()
		return self:Add("FPS", function() return string.format('<font color="%s">%d</font>', Hex(FpsColor(FpsNow)), FpsNow) end)
	end
	function wm:AddPing()
		return self:Add("Ping", function()
			local p = PingNow()
			return string.format('<font color="%s">%dms</font>', Hex(PingColor(p)), p)
		end)
	end
	function wm:AddTime() return self:Add(nil, function() return os.date("%H:%M:%S") end, "time") end
	function wm:AddPlayer() return self:Add(nil, function() return LocalPlayer.DisplayName end, "player") end
	function wm:AddFlag(name, flag)
		return self:Add(name, function() local v = MX.Flags[flag] return type(v) == "boolean" and (v and "On" or "Off") or tostring(v) end)
	end
	function wm:SetTitle(t) if titleLbl then titleLbl.Text = tostring(t) end end
	function wm:SetPosition(c) Place(frame, c, o.Margin or 10) frame.Position = MX:_Clamp(frame) end
	function wm:SetVisible(v) self.Visible = v and true or false frame.Visible = self.Visible end
	function wm:Toggle() self:SetVisible(not self.Visible) end
	function wm:Destroy()
		self.Dead = true
		frame:Destroy()
		if MX.Watermark == self then MX.Watermark = nil end
	end
	if o.Items then
		for _, it in ipairs(o.Items) do wm:Add(it[1], it[2]) end
	elseif o.Defaults ~= false then
		wm:AddFPS()
		wm:AddPing()
	end
	task.spawn(function()
		while not wm.Dead and not MX.Dead do
			if wm.Visible then
				for _, it in ipairs(wm.Items) do it:Update() end
				frame.Position = MX:_Clamp(frame)
			end
			task.wait(o.Interval or 0.5)
		end
	end)
	wm.Frame = frame
	MX.Watermark = wm
	return wm
end

function MX:CreateKeybindList(o)
	o = o or {}
	if MX.KeyList then MX.KeyList:Destroy() end
	local kl = { Visible = o.Visible == true, Key = o.Key or Enum.KeyCode.K }
	local frame = Box(FloatLayer, { Size = UDim2.new(0, 170, 0, 0), AutomaticSize = AY, Visible = false }, "Card", 7, "Border")
	GlassOn(frame, 0.2)
	Scaled(frame)
	local pos = o.Position or "Left"
	if pos == "Left" then
		frame.AnchorPoint = Vector2.new(0, 0.5)
		frame.Position = UDim2.new(0, o.Margin or 10, 0.5, 0)
	else
		Place(frame, pos, o.Margin or 10)
	end
	Pad(frame, 6, 8, 8, 8)
	List(frame, 3)
	local head = Box(frame, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0 })
	Lbl(head, { Text = "MX  Keybinds", Size = UDim2.fromScale(1, 1), FontFace = FONT.Bold, TextSize = 12 }, "Accent")
	Drag(head, {
		Begin = function()
			if MX.Locked then return false end
			kl._sp = frame.Position
		end,
		Move = function(p, origin)
			local d = p - origin
			local s = kl._sp
			frame.Position = MX:_Clamp(frame, UDim2.new(s.X.Scale, s.X.Offset + d.X, s.Y.Scale, s.Y.Offset + d.Y))
		end,
	})
	function kl:Refresh()
		local act = {}
		for _, b in ipairs(MX.Binds) do
			if b.Key and b.GetActive and b.GetActive() then act[#act + 1] = b end
		end
		frame.Visible = self.Visible
		local parts = {}
		for _, b in ipairs(act) do parts[#parts + 1] = tostring(b.Name) .. "|" .. KeyLabel(b.Key) .. "|" .. tostring(b.Mode) end
		local sig = table.concat(parts, ";") .. MX.ThemeName .. tostring(Theme.Accent)
		if sig == self._sig then return end
		self._sig = sig
		self.Count = #act
		for _, c in ipairs(frame:GetChildren()) do
			if c:IsA("GuiObject") and c ~= head then c:Destroy() end
		end
		for n, b in ipairs(act) do
			local r = Box(frame, { Size = UDim2.new(1, 0, 0, Touch and 28 or 20), LayoutOrder = n })
			local dot = Box(r, { Size = UDim2.fromOffset(6, 6), Position = UDim2.new(0, 0, 0.5, -3), BackgroundTransparency = 0 }, nil, 3)
			dot.BackgroundColor3 = Theme.Accent
			Lbl(r, { Text = tostring(b.Name), Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(1, -72, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
			Lbl(r, { Text = "[" .. KeyLabel(b.Key) .. "] " .. string.sub(b.Mode or "", 1, 1), Position = UDim2.new(1, -60, 0, 0), Size = UDim2.new(0, 60, 1, 0), TextSize = 11, TextXAlignment = RIGHT, FontFace = FONT.Mono }, "Sub")
			if Touch then Tap(Hit(r, 3), function() b:Trigger() end) end
		end
		if #act == 0 then
			local r = Box(frame, { Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 1 })
			Lbl(r, { Text = "No active keybinds", Size = UDim2.fromScale(1, 1), TextSize = 11 }, "Sub")
		end
		task.defer(function()
			if frame.Parent then frame.Position = MX:_Clamp(frame) end
		end)
	end
	function kl:SetKey(k) self.Key = k end
	function kl:SetVisible(v)
		self.Visible = v and true or false
		frame.Visible = self.Visible
		if self.Visible then self:Refresh() end
	end
	function kl:Toggle() self:SetVisible(not self.Visible) end
	function kl:Destroy()
		self._c:Disconnect()
		frame:Destroy()
		if MX.KeyList == self then MX.KeyList = nil end
	end
	kl._c = Conn(UIS.InputBegan, function(i)
		if i.KeyCode ~= kl.Key or UIS:GetFocusedTextBox() or MX.Listening then return end
		for _, b in ipairs(MX.Binds) do
			if b.Key == i.KeyCode then return end
		end
		kl:Toggle()
	end)
	kl.Frame = frame
	MX.KeyList = kl
	kl:Refresh()
	task.spawn(function()
		while not MX.Dead and kl._c.Connected do
			if kl.Visible then kl:Refresh() end
			task.wait(0.4)
		end
	end)
	return kl
end

local TagColors = { red = "#ff5a5a", green = "#5ae08a", blue = "#5aa0ff", yellow = "#ffd95a", orange = "#ffa04a", purple = "#b080ff", pink = "#ff80c0", cyan = "#5ae0e0", white = "#ffffff", gray = "#9a9aa8" }
local function Rich(s)
	s = tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;")
	local stack = {}
	s = s:gsub("%[(/?)([%w#]*)%]", function(slash, name)
		if slash == "/" then
			local t = table.remove(stack)
			if t then return "</" .. t .. ">" end
			return nil
		end
		if name == "b" or name == "i" then
			table.insert(stack, name)
			return "<" .. name .. ">"
		end
		local col = TagColors[name]
		if name == "accent" then col = Hex(Theme.Accent) elseif name == "sub" then col = Hex(Theme.Sub) elseif name == "text" then col = Hex(Theme.Text) end
		if not col and name:match("^#%x%x%x%x%x%x$") then col = name end
		if col then
			table.insert(stack, "font")
			return '<font color="' .. col .. '">'
		end
		return nil
	end)
	for i = #stack, 1, -1 do s = s .. "</" .. stack[i] .. ">" end
	return s
end

local SortModes = {
	Rarity = function(a, b)
		local ra = table.find(MX.RarityOrder, tostring(a.Rarity or ""):lower()) or 0
		local rb = table.find(MX.RarityOrder, tostring(b.Rarity or ""):lower()) or 0
		if ra ~= rb then return ra > rb end
		return (tonumber(a.Order) or 0) > (tonumber(b.Order) or 0)
	end,
	Value = function(a, b) return (tonumber(a.Order) or 0) > (tonumber(b.Order) or 0) end,
	Name = function(a, b) return tostring(a.Name) < tostring(b.Name) end,
	Income = function(a, b) return (tonumber(a.Income or a.Order) or 0) > (tonumber(b.Income or b.Order) or 0) end,
	Weight = function(a, b) return (tonumber(a.Weight) or 0) > (tonumber(b.Weight) or 0) end,
	Index = function(a, b) return (tonumber(a.Index) or 0) < (tonumber(b.Index) or 0) end,
}
local PanelN = 0

function MX:CreatePanel(o)
	o = o or {}
	PanelN += 1
	local width, height = o.Width or 300, o.Height or 360
	local root = New("Frame", { Name = "Panel", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = o.Position or UDim2.new(1, -70, 0.5, 0), Size = UDim2.fromOffset(width, height), ZIndex = PanelN, Visible = o.Visible ~= false }, FloatLayer)
	Scaled(root)
	local card = Box(root, { Size = UDim2.fromScale(1, 1), ClipsDescendants = true, Active = true }, "Window", 14)
	card.BackgroundTransparency = 0.04
	local rim = New("UIStroke", { Thickness = 2.5, Color = C3(255, 255, 255), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
	local rimShade = New("UIGradient", { Rotation = 90 }, rim)
	Watch(rim, function() rimShade.Color = ColorSequence.new(Theme.Accent, Theme.Border) end)

	local head = Box(card, { Size = UDim2.new(1, 0, 0, 42) }, "Element", 14)
	head.BackgroundTransparency = 0
	New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(0, 0.7) }, head)
	local headLine = Box(card, { Position = UDim2.fromOffset(10, 41), Size = UDim2.new(1, -20, 0, 1) }, "Border")
	headLine.BackgroundTransparency = 0
	local ON_COLOR, OFF_COLOR = C3(88, 208, 38), C3(102, 102, 110)
	local function outline(label)
		New("UIStroke", { Thickness = 1.3, Color = C3(14, 14, 18) }, label)
		return label
	end
	local function shade(box)
		New("UIGradient", { Rotation = 90, Color = ColorSequence.new(C3(255, 255, 255), C3(205, 205, 205)) }, box)
	end
	outline(Lbl(head, { Text = tostring(o.Title or "Panel"), Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -130, 1, 0), FontFace = FONT.Heavy, TextSize = 19, TextTruncate = Enum.TextTruncate.AtEnd }))
	local sorts = o.Sort or { "Rarity", "Value", "Name" }
	local sortMode = sorts[1]
	local sortBox = Box(head, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -42, 0.5, 0), Size = UDim2.fromOffset(72, 26) }, "Card", 8, "Border")
	sortBox.BackgroundTransparency = 0
	local sortText = outline(Lbl(sortBox, { Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -20, 1, 0), TextXAlignment = CENTER, TextSize = 12, FontFace = FONT.Heavy }))
	local sortArrow = MakeIcon(sortBox, "chevron-down", 11, "Sub")
	sortArrow.AnchorPoint = Vector2.new(1, 0.5)
	sortArrow.Position = UDim2.new(1, -7, 0.5, 0)
	local gearBox = Box(head, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(26, 26) }, "Card", 8, "Border")
	gearBox.BackgroundTransparency = 0
	local gear = MakeIcon(gearBox, "settings", 14, "Text")
	gear.AnchorPoint = Vector2.new(0.5, 0.5)
	gear.Position = UDim2.fromScale(0.5, 0.5)
	Tap(Hit(gearBox, 3), function()
		if o.OnSettings then
			MX._Run(o.OnSettings)
			return
		end
		local win = MX.Window
		if win and win._settingsTab then
			win:Show()
			win._settingsTab:Select()
		end
	end)

	local bar = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(8, 46), Size = UDim2.new(1, -16, 0, 30) }, card)
	List(bar, 6, Enum.FillDirection.Horizontal)
	local top = 46
	local toggles = o.Toggles or {}
	if #toggles > 0 then top = 82 end

	local list = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(8, top), Size = UDim2.new(1, -16, 1, -(top + 26)), CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, card)
	Bind(list, { ScrollBarImageColor3 = "Sub" })
	List(list, 6)
	Pad(list, 1, 6, 1, 1)
	local footer = Lbl(card, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, -4), Size = UDim2.new(1, 0, 0, 18), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Heavy }, "Sub")
	for _, side in ipairs({ 0, 1 }) do
		local line = Box(card, { AnchorPoint = Vector2.new(side, 0.5), Position = UDim2.new(side, side == 0 and 14 or -14, 1, -13), Size = UDim2.new(0.5, -62, 0, 1) }, "Sub")
		line.BackgroundTransparency = 0.5
	end

	local panel = { Frame = root, Items = {}, Toggles = {} }
	local rows = {}

	local function keyOf(item) return item.Id or item.Name end

	local function createRow()
		local r = {}
		r.box = Box(list, { Size = UDim2.new(1, 0, 0, 54) }, "Card", 10, "Border")
		r.box.BackgroundTransparency = 0
		local tile = Box(r.box, { Position = UDim2.fromOffset(5, 5), Size = UDim2.fromOffset(44, 44) }, "Element", 8)
		tile.BackgroundTransparency = 0
		r.rim = New("UIStroke", { Thickness = 1.5, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, tile)
		r.image = Picture(tile, nil, { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(40, 40) }, 6)
		local divider = Box(r.box, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -90, 0.5, 0), Size = UDim2.fromOffset(1, 32) }, "Border")
		divider.BackgroundTransparency = 0
		r.name = outline(Lbl(r.box, { Position = UDim2.fromOffset(56, 5), Size = UDim2.new(1, -140, 0, 15), TextSize = 13, FontFace = FONT.Heavy, TextTruncate = Enum.TextTruncate.AtEnd }))
		r.rarity = outline(Lbl(r.box, { Position = UDim2.fromOffset(56, 21), Size = UDim2.new(1, -140, 0, 12), TextSize = 11, FontFace = FONT.Heavy }, false))
		r.value = outline(Lbl(r.box, { Position = UDim2.fromOffset(56, 35), Size = UDim2.new(1, -140, 0, 14), TextSize = 12, FontFace = FONT.Heavy, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd }))
		local action = Box(r.box, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(74, 34), BackgroundColor3 = ON_COLOR }, nil, 7, "Border")
		action.BackgroundTransparency = 0
		shade(action)
		local label = outline(Lbl(action, { Text = o.ActionText or "Select", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 17, FontFace = FONT.Heavy }, false))
		label.TextColor3 = C3(255, 255, 255)
		Tap(Hit(action, 3), function() MX._Run(o.OnAction, r.item) end)
		return r
	end

	local function fillRow(r, item)
		r.item = item
		r.name.Text = tostring(item.Name or "")
		r.rarity.Text = tostring(item.Rarity or ""):upper()
		local tone = item.Color or MX:RarityColor(item.Rarity)
		r.rarity.TextColor3 = tone
		r.rim.Color = tone
		local value = item.Value and string.format('<font color="%s">%s</font>', Hex(ON_COLOR), Rich(item.Value)) or ""
		r.value.Text = value .. (item.Extra and ("  " .. Rich(item.Extra)) or "")
		if r.source ~= item.Image then
			r.source = item.Image
			MX:SetImage(r.image, item.Image)
		end
	end

	local function render()
		local compare = SortModes[sortMode]
		local ordered = table.clone(panel.Items)
		if compare then table.sort(ordered, compare) end
		local alive = {}
		for i, item in ipairs(ordered) do
			local key = keyOf(item)
			rows[key] = rows[key] or createRow()
			fillRow(rows[key], item)
			rows[key].box.LayoutOrder = i
			alive[key] = true
		end
		for key, r in pairs(rows) do
			if not alive[key] then
				r.box:Destroy()
				rows[key] = nil
			end
		end
		sortText.Text = MX:T(sortMode)
		footer.Text = string.format(o.Footer or "%d targets", #ordered)
		local rowsHeight = math.max(#ordered, 1) * 60
		root.Size = UDim2.fromOffset(width, math.min(height, top + rowsHeight + 28))
	end

	function panel:SetItems(items)
		self.Items = table.clone(items or {})
		render()
	end
	function panel:AddItem(item)
		self:RemoveItem(keyOf(item))
		table.insert(self.Items, item)
		render()
	end
	function panel:RemoveItem(key)
		for i, item in ipairs(self.Items) do
			if keyOf(item) == key then
				table.remove(self.Items, i)
				render()
				return
			end
		end
	end
	function panel:Clear() self:SetItems({}) end
	local home, closing, turn = root.Position, false, 0
	local function aside() return UDim2.new(1, 60, home.Y.Scale, home.Y.Offset) end

	function panel:Close()
		if closing or not root.Visible then return end
		closing = true
		turn += 1
		local mine = turn
		Tween(root, { AnchorPoint = Vector2.new(0, 0.5), Position = aside() }, 0.25)
		task.delay(0.26, function()
			if mine == turn then root.Visible = false end
		end)
	end
	function panel:Open()
		closing = false
		turn += 1
		if not root.Visible then
			root.AnchorPoint, root.Position = Vector2.new(0, 0.5), aside()
			root.Visible = true
		end
		Tween(root, { AnchorPoint = Vector2.new(1, 0.5), Position = home }, 0.25)
	end
	function panel:IsOpen() return root.Visible and not closing end
	function panel:SetVisible(v)
		if v then self:Open() else self:Close() end
	end
	function panel:Toggle() self:SetVisible(not self:IsOpen()) end

	for i, spec in ipairs(toggles) do
		local button = Box(bar, { Size = UDim2.new(1 / #toggles, -math.ceil(6 * (#toggles - 1) / #toggles), 1, 0), LayoutOrder = i }, nil, 7, "Border")
		button.BackgroundTransparency = 0
		shade(button)
		local label = outline(Lbl(button, { Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 13, FontFace = FONT.Heavy, TextTruncate = Enum.TextTruncate.AtEnd }, false))
		label.TextColor3 = C3(255, 255, 255)
		local toggle = { Type = "Toggle", Value = false }
		local function paint()
			button.BackgroundColor3 = toggle.Value and ON_COLOR or OFF_COLOR
			label.Text = tostring(spec.Title) .. ": " .. (toggle.Value and "ON" or "OFF")
		end
		function toggle:Get() return self.Value end
		function toggle:Set(v, silent)
			v = v and true or false
			if self.Value == v then return end
			self.Value = v
			if spec.Flag then MX.Flags[spec.Flag] = v end
			paint()
			if not silent then MX._Run(spec.Callback, v) end
		end
		function toggle:Serialize() return self.Value end
		function toggle:Deserialize(v) self:Set(v) end
		Tap(Hit(button, 3), function() toggle:Set(not toggle.Value) end)
		Watch(button, paint)
		if spec.Flag then
			MX.Flags[spec.Flag] = false
			MX.Options[spec.Flag] = toggle
		end
		paint()
		if spec.Default then toggle:Set(true) end
		panel.Toggles[spec.Flag or spec.Title] = toggle
	end

	Tap(Hit(sortBox, 3), function()
		ListPopup(sortBox, {
			Values = sorts, Search = false, Width = 84, AlignRight = true,
			IsSel = function(v) return v == sortMode end,
			OnPick = function(v)
				sortMode = v
				render()
			end,
		})
	end)
	local handle = Box(root, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(0, -8, 0.5, 0), Size = UDim2.fromOffset(24, 30), BackgroundColor3 = C3(215, 36, 36), BackgroundTransparency = 0 }, nil, 4)
	New("UIStroke", { Thickness = 2, Color = C3(120, 10, 10), ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, handle)
	local chevron = Lbl(handle, { Text = ">", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 18, FontFace = FONT.Bold }, false)
	chevron.TextColor3 = C3(255, 255, 255)
	Tap(Hit(handle, 3), function() panel:Close() end)

	local start
	Drag(head, {
		Begin = function()
			if MX.Locked or o.Draggable == false or closing then return false end
			start = root.Position
		end,
		Move = function(pos, origin)
			local d = pos - origin
			home = MX:_Clamp(root, UDim2.new(start.X.Scale, start.X.Offset + d.X, start.Y.Scale, start.Y.Offset + d.Y))
			root.Position = home
		end,
	})

	if o.Button ~= false then
		local opts = table.clone(type(o.Button) == "table" and o.Button or {})
		opts.Position = opts.Position or UDim2.new(1, -60, 0.35, 0)
		opts.Draggable = false
		opts.Icon = opts.Icon or "crosshair"
		panel.Button = FloatToggle(opts, function() panel:Toggle() end)
	end

	Watch(card, render)
	panel:SetItems(o.Items)
	return panel
end

function Window:AddPanel(o) return MX:CreatePanel(o) end

local WinN = 0
function MX:AddWindow(o)
	o = o or {}
	WinN += 1
	local w = o.Width or (o.Size and o.Size.X) or 300
	local h = o.Height or (o.Size and o.Size.Y) or 180
	w, h = math.max(w, 140), math.max(h, 90)
	local minW, minH = w, h
	local maxW, maxH = o.MaxWidth or math.max(w * 2.2, 560), o.MaxHeight or math.max(h * 2.6, 460)
	local f = Box(FloatLayer, { Size = UDim2.fromOffset(w, h), ClipsDescendants = true, ZIndex = WinN }, "Window", 8, "Border")
	Scaled(f)
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	if typeof(o.Position) == "UDim2" then f.Position = o.Position
	elseif typeof(o.Position) == "Vector2" then f.Position = UDim2.fromOffset(o.Position.X, o.Position.Y)
	else f.Position = UDim2.new(0.5, 24 * (WinN % 8), 0.5, 24 * (WinN % 8)) end
	local head = Box(f, { Size = UDim2.new(1, 0, 0, 30), ZIndex = 3 }, "Panel", 8)
	Box(head, { Size = UDim2.new(1, 0, 0, 8), Position = UDim2.new(0, 0, 1, -8) }, "Panel")
	local hl = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -40, 1, 0) }, head)
	List(hl, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	if o.Icon then
		local ic = MakeIcon(hl, o.Icon, 16, "Accent")
		if ic then ic.LayoutOrder = 1 end
	end
	local titleLbl = Lbl(hl, { Text = tostring(o.Title or "Window"), Size = UDim2.new(1, -24, 1, 0), FontFace = FONT.Bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2 })
	local handle
	local H = {}
	local vars = {}
	for k, v in pairs(o.Variables or {}) do vars[k] = v end
	if o.Closable ~= false then
		local xb = MakeIcon(head, "x", 12, "Sub")
		xb.AnchorPoint = Vector2.new(1, 0.5)
		xb.Position = UDim2.new(1, -10, 0.5, 0)
		xb.ZIndex = 5
		local xh = Hit(head, 4)
		xh.Size = UDim2.fromOffset(32, 30)
		xh.AnchorPoint = Vector2.new(1, 0)
		xh.Position = UDim2.new(1, 0, 0, 0)
		Tap(xh, function()
			if o.OnClose then MX._Run(o.OnClose, handle) end
			if o.DestroyOnClose then handle:Destroy() else f.Visible = false end
		end)
	end
	local sc = New("ScrollingFrame", { BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.new(0, 0, 0, 30), Size = UDim2.new(1, 0, 1, -30), CanvasSize = UDim2.new(), AutomaticCanvasSize = AY, ScrollBarThickness = 3, ScrollingDirection = Enum.ScrollingDirection.Y }, f)
	Bind(sc, { ScrollBarImageColor3 = "Sub" })
	local cont = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY }, sc)
	Pad(cont, 8, 8, 8, 8)
	List(cont, 6)
	local startPos
	Drag(head, {
		Begin = function()
			WinN += 1
			f.ZIndex = WinN
			if MX.Locked then return false end
			startPos = f.Position
		end,
		Move = function(pos, origin)
			if o.Draggable == false then return end
			local d = pos - origin
			f.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end,
	})
	local live = {}
	local function subst(text)
		text = tostring(text)
		local map = {
			fps = FpsNow, ping = PingNow(), players = #Players:GetPlayers(), maxplayers = Players.MaxPlayers, time = os.date("%H:%M:%S"), date = os.date("%Y-%m-%d"),
			user = LocalPlayer.DisplayName, username = LocalPlayer.Name, placeid = game.PlaceId,
		}
		return (text:gsub("{(%w+)}", function(k)
			local v = vars[k]
			if v ~= nil then
				if type(v) == "function" then
					local ok, r = pcall(v)
					return ok and tostring(r) or "?"
				end
				return tostring(v)
			end
			if map[k] ~= nil then return tostring(map[k]) end
			return nil
		end))
	end
	local function track(label, raw)
		local e = { l = label, raw = raw }
		function e:Update() self.l.Text = Rich(subst(self.raw)) end
		e:Update()
		table.insert(live, e)
		return e
	end
	local textLines = {}
	if o.Content then
		if type(o.Content) == "table" then textLines = table.clone(o.Content) else textLines = { tostring(o.Content) } end
	end
	local textLbl = Lbl(cont, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextSize = o.TextSize or 13, FontFace = FONT.Reg, RichText = true, LayoutOrder = 0, Visible = #textLines > 0 })
	local textE = track(textLbl, table.concat(textLines, "\n"))
	local rowsFrame = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 1 }, cont)
	List(rowsFrame, 4)
	local rows = {}
	handle = setmetatable({ Content = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 2 }, cont), NoIndex = true, Frame = f }, {
		__index = function(t, k)
			local v = rawget(H, k)
			if v ~= nil then return v end
			return Container[k]
		end,
	})
	List(handle.Content, 6)
	local function mkRow(name, value)
		local r = Box(rowsFrame, { Size = UDim2.new(1, 0, 0, 22), LayoutOrder = #rows + 1 }, "Element", 5)
		local n = Lbl(r, { Text = tostring(name), Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(0.5, -8, 1, 0), TextSize = 12, FontFace = FONT.Reg }, "Sub")
		local v = Lbl(r, { Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -8, 1, 0), TextSize = 12, TextXAlignment = RIGHT, RichText = true })
		local e = track(v, value)
		local rowObj = { Name = name, Frame = r, E = e }
		function rowObj:Set(x) e.raw = tostring(x) e:Update() end
		function rowObj:Get() return e.raw end
		function rowObj:SetName(x) n.Text = tostring(x) self.Name = x end
		function rowObj:SetVisible(x) r.Visible = x end
		function rowObj:Destroy()
			r:Destroy()
			local i = table.find(live, e)
			if i then table.remove(live, i) end
			local j = table.find(rows, self)
			if j then table.remove(rows, j) end
		end
		table.insert(rows, rowObj)
		return rowObj
	end
	for _, r in ipairs(o.Rows or {}) do mkRow(r[1], r[2]) end
	function H:SetTitle(t) titleLbl.Text = tostring(t) end
	function H:SetContent(t)
		textLines = type(t) == "table" and table.clone(t) or { tostring(t) }
		textE.raw = table.concat(textLines, "\n")
		textLbl.Visible = true
		textE:Update()
	end
	function H:Append(t)
		table.insert(textLines, tostring(t))
		textE.raw = table.concat(textLines, "\n")
		textLbl.Visible = true
		textE:Update()
	end
	function H:GetContent() return table.concat(textLines, "\n") end
	function H:AddRow(name, value) return mkRow(name, value) end
	function H:GetRow(name)
		for _, r in ipairs(rows) do if r.Name == name then return r end end
	end
	function H:SetRow(name, value)
		local r = self:GetRow(name) or mkRow(name, value)
		r:Set(value)
		return r
	end
	function H:RemoveRow(name)
		local r = self:GetRow(name)
		if r then r:Destroy() end
	end
	function H:AddLabel(text)
		local l = Lbl(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextSize = 12, FontFace = FONT.Reg, RichText = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = self:_Order() }, "Sub")
		local e = track(l, text)
		local obj = {}
		function obj:Set(t) e.raw = tostring(t) e:Update() end
		function obj:Get() return e.raw end
		function obj:SetVisible(v) l.Visible = v end
		return obj
	end
	function H:SetVariable(k, v)
		vars[k] = v
		for _, e in ipairs(live) do e:Update() end
	end
	function H:SetSize(a, b)
		if typeof(a) == "Vector2" then a, b = a.X, a.Y end
		b = b or h
		w, h = math.clamp(a, minW, maxW), math.clamp(b, minH, maxH)
		f.Size = UDim2.fromOffset(w, h)
	end
	function H:GetSize() return Vector2.new(w, h) end
	function H:SetLimits(mn, mx)
		minW, minH, maxW, maxH = mn.X, mn.Y, mx.X, mx.Y
	end
	function H:SetPosition(p)
		if typeof(p) == "Vector2" then p = UDim2.fromOffset(p.X, p.Y) end
		f.Position = p
	end
	function H:Toggle(v)
		if v == nil then v = not f.Visible end
		f.Visible = v
	end
	function H:Show() f.Visible = true end
	function H:Hide() f.Visible = false end
	function H:Destroy()
		handle.Dead = true
		f:Destroy()
	end
	if o.Resizable ~= false then
		local grip = New("TextButton", { Text = "◢", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), FontFace = FONT.Bold, TextSize = 10, ZIndex = 8 }, f)
		Bind(grip, { TextColor3 = "Sub" })
		local sw, sh
		Drag(grip, {
			Begin = function()
				if MX.Locked then return false end
				sw, sh = w, h
			end,
			Move = function(pos, origin)
				local d = (pos - origin) / MX.Scale
				H.SetSize(handle, sw + d.X, sh + d.Y)
			end,
		})
	end
	if o.Visible == false then f.Visible = false end
	task.spawn(function()
		while not handle.Dead and not MX.Dead do
			if f.Visible then
				for _, e in ipairs(live) do e:Update() end
			end
			task.wait(0.3)
		end
	end)
	return handle
end
function Window:AddWindow(o) return MX:AddWindow(o) end

function MX._Run(fn, ...)
	if type(fn) ~= "function" then return end
	task.spawn(function(...)
		local ok, err = xpcall(fn, function(e) return tostring(e) .. "\n" .. debug.traceback() end, ...)
		if ok then return end
		warn("[MX] " .. tostring(err))
		local now = os.clock()
		if MX.ShowErrors ~= false and not MX.Dead and now - (MX._lastErr or -10) > 2 then
			MX._lastErr = now
			local msg = tostring(err):match("^[^\n]*") or "error"
			MX:Notify({ Type = "Error", Title = "Script Error", Content = msg:sub(1, 140), Duration = 4 })
		end
	end, ...)
end

function Container:AddLabel(o, color)
	local text = o
	if type(o) == "table" then text, color = o.Title or o.Text or o.Content, o.Color or color end
	text = tostring(text or "")
	local rich = (type(o) == "table" and o.Rich == true) or text:find("%[/%]") ~= nil
	local fixed = typeof(color) == "Color3"
	local tok = fixed and false or (type(color) == "string" and color or "Sub")
	local l, e = Lbl(self.Content, { Text = rich and Rich(text) or text, RichText = rich, FontFace = FONT.Reg, TextSize = 13, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = self:_Order(), Tr = not rich }, tok)
	if fixed then l.TextColor3 = color end
	local obj = {}
	function obj:Set(t)
		if rich then l.Text = Rich(tostring(t)) else TrSet(e, tostring(t)) end
	end
	function obj:Get() return l.Text end
	function obj:SetVisible(v) l.Visible = v end
	return obj
end

function Container:AddDivider(o)
	if type(o) == "string" then o = { Title = o } end
	o = o or {}
	local f
	if o.Title and o.Title ~= "" then
		f = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = self:_Order() }, self.Content)
		local line = Box(f, { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0) }, "Border")
		line.BackgroundTransparency = 0.4
		local tag = Box(f, { Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, Position = UDim2.new(0, 8, 0, 0) }, "Card")
		Pad(tag, 0, 6, 0, 6)
		Lbl(tag, { Text = tostring(o.Title), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Bold, Tr = true }, "Sub")
	else
		f = Box(self.Content, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = self:_Order() }, "Border")
		f.BackgroundTransparency = 0.4
	end
	local obj = {}
	function obj:SetVisible(v) f.Visible = v end
	return obj
end

function Container:AddPicture(o)
	if type(o) ~= "table" then o = { Image = o } end
	local size = o.Size or 72
	local circle = o.Shape == "Circle"
	local row = Box(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() }, "Element", 6)
	Pad(row, 10, 10, 10, 10)
	local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, size) }, row)
	local hasDesc = o.Description ~= nil and o.Description ~= ""
	local hasText = (o.Title ~= nil and o.Title ~= "") or hasDesc
	local alignLeft = o.Align == "Left" or hasText
	List(holder, 12, Enum.FillDirection.Horizontal, alignLeft and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
	local radius = circle and size or 8
	local frame = Box(holder, { Size = UDim2.fromOffset(size, size), LayoutOrder = 1 }, "Card", radius, "Border")
	local img = New("ImageLabel", { BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ScaleType = o.Fit == "Fit" and Enum.ScaleType.Fit or Enum.ScaleType.Crop }, frame)
	New("UICorner", { CornerRadius = UDim.new(0, radius) }, img)
	local tl, te, dl, de
	if hasText then
		local txt = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, -(size + 12), 0, 0), AutomaticSize = AY, LayoutOrder = 2 }, holder)
		List(txt, 2, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		tl, te = Lbl(txt, { Text = tostring(o.Title or ""), Size = UDim2.new(1, 0, 0, TS(14) + 4), FontFace = FONT.Bold, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1, Tr = true })
		dl, de = Lbl(txt, { Text = tostring(o.Description or ""), Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextSize = 12, FontFace = FONT.Reg, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Visible = hasDesc, Tr = true }, "Sub")
	end
	local obj = {}
	function obj:SetImage(src) MX:SetImage(img, src) end
	function obj:Set(title, desc)
		if te and title ~= nil then TrSet(te, tostring(title)) end
		if de and desc ~= nil then
			TrSet(de, tostring(desc))
			dl.Visible = tostring(desc) ~= ""
		end
	end
	function obj:SetVisible(v) row.Visible = v end
	if o.Image ~= nil then obj:SetImage(o.Image) end
	if o.Callback then
		local ph = Hit(row, 5)
		Hover(ph, row, "Element", "Hover")
		Tap(ph, function() MX._Run(o.Callback) end)
	end
	self:_Reg(o.Title, row)
	return obj
end

function Container:AddStat(o)
	if type(o) ~= "table" then o = { Title = o } end
	local row = Box(self.Content, { Size = UDim2.new(1, 0, 0, Touch and 64 or 58), LayoutOrder = self:_Order() }, "Element", 6)
	local left = 12
	if o.Icon then
		local ic = MakeIcon(row, o.Icon, 20, "Accent")
		if ic then
			ic.AnchorPoint = Vector2.new(0, 0.5)
			ic.Position = UDim2.new(0, 12, 0.5, 0)
			left = 44
		end
	end
	Lbl(row, { Text = tostring(o.Title or ""), Position = UDim2.new(0, left, 0, 8), Size = UDim2.new(1, -left - 12, 0, 14), TextSize = 12, FontFace = FONT.Reg, Tr = true }, "Sub")
	local fixed = typeof(o.Color) == "Color3"
	local val = Lbl(row, { Position = UDim2.new(0, left, 0, 24), Size = UDim2.new(1, -left - 12, 0, 26), TextSize = 20, FontFace = FONT.Bold, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd }, fixed and false or (type(o.Color) == "string" and o.Color or "Text"))
	if fixed then val.TextColor3 = o.Color end
	local obj = {}
	function obj:Set(v)
		self.Value = v
		val.Text = Rich(tostring(v == nil and "-" or v))
	end
	function obj:Get() return self.Value end
	function obj:SetVisible(v) row.Visible = v end
	local src = o.Value
	if type(src) == "function" then
		local function pull()
			local ok, r = pcall(src)
			obj:Set(ok and r or "?")
		end
		pull()
		task.spawn(function()
			while row.Parent and not MX.Dead do
				task.wait(math.max(o.Interval or 1, 0.25))
				pull()
			end
		end)
	else
		obj:Set(src)
	end
	if o.Callback then Tap(Hit(row, 3), function() MX._Run(o.Callback, obj.Value) end) end
	self:_Reg(o.Title, row)
	return obj
end

local function Tile(parent, spec, order, flat)
	local box = Box(parent, { LayoutOrder = order, ClipsDescendants = true }, not flat and "Card" or nil, 10, not flat and "Border" or nil)
	if not flat then GlassOn(box, 0.35) end
	local image
	local left = 10
	if spec.Image ~= nil or spec.Icon ~= nil then
		if spec.Image ~= nil then
			image = Picture(box, spec.Image, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 8, 0.5, 0), Size = UDim2.fromOffset(30, 30) })
		else
			local icon = MakeIcon(box, MX:ArtName(spec.Icon), 28, "Accent")
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 9, 0.5, 0)
		end
		left = 45
	end
	Upper((Lbl(box, { Text = tostring(spec.Title or ""), Position = UDim2.new(0, left, 0.5, -16), Size = UDim2.new(1, -(left + 6), 0, 13), TextSize = 9, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true }, "Sub")))
	local value = Lbl(box, { Position = UDim2.new(0, left, 0.5, -1), Size = UDim2.new(1, -(left + 6), 0, 17), TextSize = 14, FontFace = FONT.Bold, RichText = true, TextTruncate = Enum.TextTruncate.AtEnd }, typeof(spec.Color) == "Color3" and false or "Text")
	if typeof(spec.Color) == "Color3" then value.TextColor3 = spec.Color end
	local fill
	if spec.Max ~= nil then
		local track = Box(box, { Position = UDim2.new(0, left, 1, -8), Size = UDim2.new(1, -(left + 10), 0, 3) }, "Off", 2)
		fill = Box(track, { Size = UDim2.fromScale(0, 1) }, "Accent", 2)
	end
	local note
	if spec.Note ~= nil then
		note = Lbl(box, { Position = UDim2.new(0, left, 0.5, 15), Size = UDim2.new(1, -(left + 6), 0, 12), TextSize = 9, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
	end
	return { box = box, image = image, value = value, fill = fill, note = note, max = spec.Max, noteSource = spec.Note }
end

local function Every(owner, interval, fn)
	fn()
	task.spawn(function()
		while owner.Parent and not MX.Dead do
			task.wait(math.max(interval or 1, 0.25))
			fn()
		end
	end)
end

local function Read(source)
	if type(source) ~= "function" then return source end
	local ok, a, b = pcall(source)
	if not ok then return "?" end
	return a, b
end

function Container:AddStatGrid(o)
	o = o or {}
	local columns = math.max(o.Columns or 2, 1)
	local items = o.Items or {}
	local height = 52
	for _, spec in ipairs(items) do
		if spec.Note ~= nil then height = 62 end
	end
	local gap = o.Joined and 0 or 8
	local grid = Box(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() }, o.Joined and "Card" or nil, 10, o.Joined and "Border" or nil)
	if o.Joined then GlassOn(grid, 0.35) end
	New("UIGridLayout", { CellSize = UDim2.new(1 / columns, -math.ceil(gap * (columns - 1) / columns), 0, height), CellPadding = UDim2.fromOffset(gap, gap), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
	local tiles = {}
	for i, spec in ipairs(items) do
		local tile = Tile(grid, spec, i, o.Joined)
		if o.Joined and (i - 1) % columns > 0 then Divider(tile.box, { Position = UDim2.fromOffset(0, 10), Size = UDim2.new(0, 1, 1, -20) }) end
		tile.source = spec.Value
		tiles[spec.Key or spec.Title or i] = tile
	end
	local function show(tile, v)
		local text = Rich(v == nil and "-" or v)
		if tile.max ~= nil then
			local max = tonumber((Read(tile.max))) or 0
			text = string.format('%s <font color="%s">/ %s</font>', text, Hex(Theme.Sub), tostring(max))
			tile.fill.Size = UDim2.fromScale(math.clamp((tonumber(v) or 0) / math.max(max, 1), 0, 1), 1)
		end
		tile.value.Text = text
		if tile.note then tile.note.Text = tostring(Read(tile.noteSource) or "") end
	end
	Every(grid, o.Interval, function()
		for _, tile in pairs(tiles) do show(tile, Read(tile.source)) end
	end)
	local obj = {}
	function obj:Set(key, v)
		local tile = tiles[key]
		if not tile then return end
		tile.source = v
		show(tile, Read(v))
	end
	function obj:SetImage(key, src)
		local tile = tiles[key]
		if tile and tile.image then MX:SetImage(tile.image, src) end
	end
	function obj:SetVisible(v) grid.Visible = v end
	self:_Reg(o.Title, grid)
	return obj
end

local function MeterRow(parent, o, order)
	local row = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, o.Callback and 62 or 34), LayoutOrder = order }, parent)
	local image
	if o.Icon then
		image = MakeIcon(row, MX:ArtName(o.Icon), 28, "Accent")
		image.Position = UDim2.fromOffset(0, 3)
	else
		image = Picture(row, o.Image, { Position = UDim2.fromOffset(0, 3), Size = UDim2.fromOffset(28, 28) })
	end
	Lbl(row, { Text = tostring(o.Title or ""), Position = UDim2.fromOffset(36, 1), Size = UDim2.new(0.6, -36, 0, 15), TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true })
	local amount = Lbl(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 1), Size = UDim2.new(0.4, 0, 0, 15), TextSize = 11, TextXAlignment = RIGHT })
	local track = Box(row, { Position = UDim2.fromOffset(36, 21), Size = UDim2.new(1, -68, 0, 5) }, "Off", 3)
	local fill = Box(track, { Size = UDim2.fromScale(0, 1) }, "Accent", 3)
	local percent = Lbl(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 17), Size = UDim2.fromOffset(30, 13), TextSize = 10, TextXAlignment = RIGHT, FontFace = FONT.Reg }, "Sub")
	if o.Callback then
		local button = Box(row, { Position = UDim2.fromOffset(0, 37), Size = UDim2.new(1, 0, 0, 24) }, "Element", 7, "Border")
		local flow = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1) }, button)
		List(flow, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		Lbl(flow, { Text = o.Button or "Open", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Bold, LayoutOrder = 1, Tr = true })
		MakeIcon(flow, "chevron-right", 11, "Sub").LayoutOrder = 2
		local hit = Hit(button, 3)
		Hover(hit, button, "Element", "Hover")
		Tap(hit, function() MX._Run(o.Callback) end)
	end
	local current, maximum = 0, o.Max or 100
	local function paint()
		local p = math.clamp(current / math.max(maximum, 1e-9), 0, 1)
		amount.Text = current .. " / " .. maximum
		percent.Text = math.floor(p * 100 + 0.5) .. "%"
		fill.Size = UDim2.fromScale(p, 1)
	end
	local obj = {}
	function obj:Set(value, max)
		current = tonumber(value) or current
		maximum = tonumber(max) or maximum
		paint()
	end
	function obj:SetImage(src) MX:SetImage(image, src) end
	function obj:SetVisible(v) row.Visible = v end
	if type(o.Value) == "function" then
		Every(row, o.Interval, function() obj:Set(Read(o.Value)) end)
	else
		obj:Set(o.Value)
	end
	return obj, row
end

function Container:AddMeter(o)
	o = o or {}
	local obj, row = MeterRow(self.Content, o, self:_Order())
	self:_Reg(o.Title, row)
	return obj
end

function Container:AddActionBar(o)
	o = o or {}
	local items = o.Items or o
	local columns = math.max(o.Columns or math.min(#items, 4), 1)
	local bar = Box(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() }, "Card", 10, "Border")
	GlassOn(bar, 0.35)
	New("UIGridLayout", { CellSize = UDim2.new(1 / columns, 0, 0, 50), CellPadding = UDim2.new(), SortOrder = Enum.SortOrder.LayoutOrder }, bar)
	for i, item in ipairs(items) do
		local b = FlatRow(bar, { LayoutOrder = i })
		local inner = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, b)
		local flow = List(inner, 3, Enum.FillDirection.Vertical, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local icon = MakeIcon(inner, item.Icon, 16, item.Danger and "Danger" or "Text")
		if icon then icon.LayoutOrder = 1 end
		local text = Lbl(inner, { Text = tostring(item.Title or ""), Size = UDim2.new(1, -4, 0, 14), TextSize = 11, TextXAlignment = CENTER, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 2, Tr = true })
		local function arrange()
			local wide = bar.AbsoluteSize.X / MX.Scale / columns >= 88
			flow.FillDirection = wide and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
			flow.Padding = UDim.new(0, wide and 7 or 3)
			text.AutomaticSize = wide and AX or Enum.AutomaticSize.None
			text.Size = wide and UDim2.new(0, 0, 0, 14) or UDim2.new(1, -4, 0, 14)
		end
		bar:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
		arrange()
		if (i - 1) % columns > 0 then Divider(b, { Position = UDim2.fromOffset(0, 12), Size = UDim2.new(0, 1, 1, -24) }) end
		local hit = Hit(b, 3)
		Hover(hit, b, nil, "Hover")
		Tap(hit, function() MX._Run(item.Callback) end)
	end
	local obj = {}
	function obj:SetVisible(v) bar.Visible = v end
	return obj
end

local function ExecutorName()
	local query = identifyexecutor or getexecutorname
	if query then
		local ok, name = pcall(query)
		if ok and type(name) == "string" and name ~= "" then return name end
	end
	return "Unknown"
end

local function GameThumbnails()
	local url = "https://thumbnails.roblox.com/v1/games/multiget/thumbnails?universeIds=" .. game.GameId .. "&countPerUniverse=10&defaults=true&size=768x432&format=Png&isCircular=false"
	local ok, list = pcall(function()
		local data = HttpService:JSONDecode(game:HttpGet(url))
		local found = {}
		for _, thumb in ipairs(data.data[1].thumbnails) do
			if thumb.state == "Completed" then
				found[#found + 1] = getcustomasset and thumb.imageUrl or ("rbxthumb://type=Asset&id=" .. thumb.targetId .. "&w=768&h=432")
			end
		end
		return found
	end)
	return ok and list or {}
end

local function Loaded(label)
	for _ = 1, 30 do
		if not label.Parent then return false end
		if label.Image ~= "" and label.IsLoaded then return true end
		task.wait(0.2)
	end
	return label.Image ~= ""
end

local function Slideshow(front, back, o, win)
	local list = o.Images or (o.Image == nil and GameThumbnails()) or {}
	if #list == 0 or not front.Parent then return end
	MX:SetImage(front, list[1])
	local index = 1
	while #list > 1 and front.Parent and not MX.Dead do
		task.wait(o.Rotate or 4)
		if not win or win.Open then
			index = index % #list + 1
			MX:SetImage(back, list[index])
			if Loaded(back) then
				Tween(front, { ImageTransparency = 1 }, 0.8)
				task.wait(0.85)
				front.Image = back.Image
				front.ImageTransparency = 0
			end
		end
	end
end

function Container:AddGameCard(o)
	o = type(o) == "table" and o or {}
	local discord = o.Discord
	local infoHeight = discord and 119 or 48
	local card = Box(self.Content, { Size = UDim2.new(1, 0, 0, 134), LayoutOrder = self:_Order() }, "Card", 12, "Border")
	GlassOn(card, 0.45)

	local art = Box(card, { ClipsDescendants = true }, "Element", 10)
	local back = Picture(art, nil, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop }, 10)
	local image = Picture(art, o.Image, { Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Crop, ZIndex = 2 }, 10)
	if o.Image == nil then
		image.Image = string.format("rbxthumb://type=GameThumbnail&id=%d&w=768&h=432", game.PlaceId)
	end
	task.spawn(Slideshow, image, back, o, self.Win)
	local info = New("Frame", { BackgroundTransparency = 1 }, card)

	local top = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20) }, info)
	List(top, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	Lbl(top, { Text = "CURRENT GAME", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 9, FontFace = FONT.Bold, LayoutOrder = 1, Tr = true }, "Sub")
	local name = ExecutorName()
	local chip = Box(top, { Size = UDim2.fromOffset(0, 20), AutomaticSize = AX, LayoutOrder = 2 }, "Element", 6, "Border")
	List(chip, 4, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
	Pad(chip, 0, 7, 0, 4)
	local executorImage = o.ExecutorImage or (o.ExecutorImages and o.ExecutorImages[name])
	local slug = name:lower():gsub("%s", "")
	if not executorImage and MX.ExecutorIcons[slug] then executorImage = MX.ExecutorIconUrl .. slug .. ".png" end
	local badge
	if executorImage then
		badge = Picture(chip, nil, { Size = UDim2.fromOffset(16, 16), ScaleType = Enum.ScaleType.Fit }, 4)
		MX:SetImage(badge, executorImage, function()
			MakeIcon(badge, "cpu", 16, "Success")
		end)
	else
		badge = MakeIcon(chip, "cpu", 16, "Success")
	end
	badge.LayoutOrder = 1
	Lbl(chip, { Text = name, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 10, FontFace = FONT.Bold, LayoutOrder = 2 }, "Success")

	local title = Lbl(info, { Text = tostring(o.Title or game.Name), Position = UDim2.fromOffset(0, 24), Size = UDim2.new(1, 0, 0, 20), FontFace = FONT.Bold, TextSize = 16, TextTruncate = Enum.TextTruncate.AtEnd })
	if o.Title == nil then
		FetchGameName(function(product)
			if title.Parent then title.Text = product end
		end)
	end

	if discord then
		local panel = Box(info, { Position = UDim2.fromOffset(0, 50), Size = UDim2.new(1, 0, 0, 69) }, "Element", 10)
		local tile = New("Frame", { BackgroundColor3 = C3(88, 101, 242), BorderSizePixel = 0, Position = UDim2.fromOffset(7, 7), Size = UDim2.fromOffset(28, 28) }, panel)
		New("UICorner", { CornerRadius = UDim.new(0, 8) }, tile)
		local logo = Picture(tile, nil, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 22), ScaleType = Enum.ScaleType.Fit, ImageColor3 = C3(255, 255, 255), ImageTransparency = 0, ZIndex = 3 })
		MX:SetImage(logo, discord.Image or (MX.IconUrl .. "brand/discord.png"), function()
			local fallback = MakeIcon(tile, discord.Icon or "message-circle", 17, false)
			fallback.AnchorPoint = Vector2.new(0.5, 0.5)
			fallback.Position = UDim2.fromScale(0.5, 0.5)
		end)
		Lbl(panel, { Text = discord.Title or "Discord", Position = UDim2.fromOffset(42, 7), Size = UDim2.new(1, -46, 0, 15), TextSize = 12, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd })
		Lbl(panel, { Text = discord.Subtitle or "Updates & support", Position = UDim2.fromOffset(42, 22), Size = UDim2.new(1, -46, 0, 13), TextSize = 9, FontFace = FONT.Reg, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true }, "Sub")
		local join = Box(panel, { Position = UDim2.fromOffset(7, 40), Size = UDim2.new(1, -14, 0, 24) }, "Accent", 7)
		local label = New("Frame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ClipsDescendants = true }, join)
		List(label, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		local caption = Lbl(label, { Text = "Join Discord", Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Bold, LayoutOrder = 1 }, "OnAccent")
		local open = MakeIcon(label, "external-link", 12, "OnAccent")
		local done = MakeIcon(label, "check", 12, "OnAccent")
		open.LayoutOrder, done.LayoutOrder = 2, 2
		done.Visible = false
		local copied = 0
		Tap(Hit(join, 3), function()
			local invite = tostring(discord.Invite or "")
			if invite == "" or not Copy(invite) then
				MX:Warning("Discord", invite ~= "" and invite or "No invite set", 4)
				return
			end
			copied += 1
			local mine = copied
			caption.Text, open.Visible, done.Visible = MX:T("Copied!"), false, true
			task.delay(1.6, function()
				if mine == copied and caption.Parent then caption.Text, open.Visible, done.Visible = "Join Discord", true, false end
			end)
		end)
	end

	local function arrange()
		local width = card.AbsoluteSize.X / MX.Scale
		if width >= 290 then
			local artWidth = math.floor(width * 0.5)
			local artHeight = math.floor(artWidth / 1.9)
			local height = math.max(artHeight + 14, infoHeight + 14)
			art.Position, art.Size = UDim2.fromOffset(8, 7), UDim2.fromOffset(artWidth, height - 14)
			info.Position, info.Size = UDim2.fromOffset(artWidth + 18, math.floor((height - infoHeight) / 2)), UDim2.new(1, -(artWidth + 26), 0, infoHeight)
			card.Size = UDim2.new(1, 0, 0, height)
		else
			art.Position, art.Size = UDim2.fromOffset(8, 8), UDim2.new(1, -16, 0, 130)
			info.Position, info.Size = UDim2.fromOffset(8, 146), UDim2.new(1, -16, 0, infoHeight)
			card.Size = UDim2.new(1, 0, 0, infoHeight + 154)
		end
	end
	card:GetPropertyChangedSignal("AbsoluteSize"):Connect(arrange)
	arrange()

	local obj = {}
	function obj:SetImage(src) MX:SetImage(image, src) end
	function obj:SetVisible(v) card.Visible = v end
	self:_Reg(o.Title or "Game", card)
	return obj
end

function Container:AddBanner(o)
	if type(o) ~= "table" then o = { Content = o } end
	local kind = NoteTypes[o.Type] and o.Type or "Info"
	local tokc = NoteTypes[kind]
	local row = Box(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() }, "Element", 6)
	local bar = New("Frame", { BorderSizePixel = 0, Position = UDim2.new(0, 5, 0, 6), Size = UDim2.new(0, 3, 1, -12) }, row)
	New("UICorner", { CornerRadius = UDim.new(1, 0) }, bar)
	Bind(bar, { BackgroundColor3 = tokc })
	local body = New("Frame", { BackgroundTransparency = 1, Position = UDim2.new(0, 8, 0, 0), Size = UDim2.new(1, -8, 0, 0), AutomaticSize = AY }, row)
	Pad(body, 8, 10, 8, 10)
	List(body, 4)
	local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, TS(16)), LayoutOrder = 1 }, body)
	local gl = MakeIcon(head, o.Icon or NoteIcon[kind], 16, tokc)
	if gl then
		gl.AnchorPoint = Vector2.new(0, 0.5)
		gl.Position = UDim2.new(0, 0, 0.5, 0)
	end
	local dismissible = o.Dismissible == true
	local _, te = Lbl(head, { Text = tostring(o.Title or kind), Position = UDim2.new(0, 22, 0, 0), Size = UDim2.new(1, dismissible and -48 or -22, 1, 0), FontFace = FONT.Bold, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true })
	local text = o.Content or o.Lines
	if type(text) == "table" then text = table.concat(text, "\n") end
	local content = Lbl(body, { Text = Rich(text or ""), RichText = true, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextSize = 13, FontFace = FONT.Reg, TextYAlignment = Enum.TextYAlignment.Top, LayoutOrder = 2, Visible = text ~= nil and text ~= "" }, "Sub")
	if dismissible then
		local x = MakeIcon(head, "x", 12, "Sub")
		if x then
			x.AnchorPoint = Vector2.new(1, 0.5)
			x.Position = UDim2.new(1, 0, 0.5, 0)
		end
		local xh = Hit(head, 4)
		xh.AnchorPoint = Vector2.new(1, 0.5)
		xh.Position = UDim2.new(1, 8, 0.5, 0)
		xh.Size = UDim2.fromOffset(36, 30)
		Tap(xh, function()
			row.Visible = false
			if o.OnDismiss then MX._Run(o.OnDismiss) end
		end)
	elseif o.Callback then
		Tap(Hit(row, 2), function() MX._Run(o.Callback) end)
	end
	local obj = {}
	function obj:SetTitle(t) TrSet(te, tostring(t)) end
	function obj:SetContent(t)
		if type(t) == "table" then t = table.concat(t, "\n") end
		content.Text = Rich(t or "")
		content.Visible = t ~= nil and t ~= ""
	end
	function obj:SetVisible(v) row.Visible = v end
	self:_Reg(o.Title, row)
	return obj
end

function Container:AddGroupbox(o)
	if type(o) == "string" then o = { Title = o } end
	o = o or {}
	local box = Box(self.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = self:_Order() }, "Panel", 8)
	Pad(box, 8, 8, 8, 8)
	List(box, 6)
	if o.Title and o.Title ~= "" then
		local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 20), LayoutOrder = 0 }, box)
		Box(head, { Size = UDim2.fromOffset(3, 12), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0) }, "Accent", 2)
		local left = 10
		if o.Icon then
			local ic = MakeIcon(head, o.Icon, 14, "Accent")
			if ic then
				ic.AnchorPoint = Vector2.new(0, 0.5)
				ic.Position = UDim2.new(0, 10, 0.5, 0)
				left = 30
			end
		end
		Lbl(head, { Text = tostring(o.Title), Position = UDim2.new(0, left, 0, 0), Size = UDim2.new(1, -left, 1, 0), FontFace = FONT.Bold, TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true })
		local ln = Box(box, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 1 }, "Border")
		ln.BackgroundTransparency = 0.5
	end
	local content = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 2 }, box)
	List(content, 6)
	local child = self:_Child(content)
	function child:SetVisible(v) box.Visible = v end
	return child
end

function Container:AddPlayerDropdown(o)
	o = o or {}
	local function names()
		local t = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if o.IncludeSelf or p ~= LocalPlayer then t[#t + 1] = { Name = p.Name, Subtitle = p.DisplayName, Image = { Avatar = p.UserId } } end
		end
		table.sort(t, function(a, b) return a.Name:lower() < b.Name:lower() end)
		return t
	end
	local dd = self:AddDropdown({
		Title = o.Title or "Player", Description = o.Description, Flag = o.Flag, Values = names(),
		Placeholder = o.Placeholder or "Select player", Callback = o.Callback, Badge = o.Badge,
	})
	local function refresh() dd:Refresh(names()) end
	Conn(Players.PlayerAdded, refresh)
	Conn(Players.PlayerRemoving, function() task.defer(refresh) end)
	function dd:GetPlayer() return self.Value and Players:FindFirstChild(self.Value) or nil end
	dd.RefreshPlayers = refresh
	return dd
end


MX.Changelog = {}
MX.NewsListeners = {}

do
	local kinds = {
		up = "Add", add = "Add", new = "Add", added = "Add", ["+"] = "Add",
		down = "Remove", remove = "Remove", removed = "Remove", delete = "Remove", deleted = "Remove", ["-"] = "Remove",
		fix = "Fix", fixed = "Fix", change = "Fix", changed = "Fix", update = "Fix", updated = "Fix", ["~"] = "Fix",
	}
	local function norm(e)
		local text, kind, note
		if type(e) == "string" then
			local p, rest = e:match("^%s*([%+%-~])%s+(.+)$")
			if p then
				kind, text = kinds[p], rest
			else
				kind, text = "Add", e
			end
		elseif type(e) == "table" then
			text = e.Text or e.Title or e[1]
			kind = kinds[tostring(e.Type or e.Kind or e[2] or "up"):lower()] or "Add"
			note = e.Note or e.Description or e[3]
		end
		if text == nil then return nil end
		return { Text = tostring(text), Kind = kind or "Add", Note = note ~= nil and tostring(note) or nil }
	end
	local function expand(list)
		local out = {}
		if type(list) ~= "table" then return out end
		if list[1] == nil then list = { list } end
		for _, e in ipairs(list) do
			if type(e) == "table" and e[1] == nil and e.Text == nil and e.Title == nil then
				local keys = {}
				for k in pairs(e) do keys[#keys + 1] = tostring(k) end
				table.sort(keys)
				for _, k in ipairs(keys) do
					local n = norm({ k, e[k] })
					if n then out[#out + 1] = n end
				end
			else
				local n = norm(e)
				if n then out[#out + 1] = n end
			end
		end
		return out
	end
	local function build(e)
		e = type(e) == "table" and e or {}
		return {
			Version = tostring(e.Version or e.Name or "1.0"),
			Date = e.Date and tostring(e.Date) or nil,
			Title = e.Title and tostring(e.Title) or nil,
			Badge = e.Badge, Author = e.Author, Time = tonumber(e.Time), Buttons = e.Buttons,
			Text = type(e.Text) == "table" and table.concat(e.Text, "\n") or e.Text,
			Entries = expand(e.Entries or e.Changes or e.List),
		}
	end
	function MX:SetChangelog(list)
		MX.Changelog = {}
		for _, e in ipairs(list or {}) do MX.Changelog[#MX.Changelog + 1] = build(e) end
		for _, fn in ipairs(MX.NewsListeners) do fn() end
	end
	function MX:AddChangelog(e)
		table.insert(MX.Changelog, 1, build(e))
		for _, fn in ipairs(MX.NewsListeners) do fn() end
	end
	function MX:GetChangelog() return MX.Changelog end
end

function MX:Rejoin()
	local TeleportService = game:GetService("TeleportService")
	MX:Info("Rejoin", "Rejoining...", 3)
	local ok, err = pcall(function()
		if #Players:GetPlayers() <= 1 or game.JobId == "" then
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		else
			TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
		end
	end)
	if not ok then MX:Error("Rejoin failed", tostring(err), 4) end
end

function MX:ServerHop(mode)
	if MX._hopping then return end
	MX._hopping = true
	task.delay(6, function() MX._hopping = false end)
	MX:Info("Server Hop", "Searching for another server...", 3)
	task.spawn(function()
		local TeleportService = game:GetService("TeleportService")
		local target
		local cursor
		for _ = 1, 5 do
			if MX.Dead then return end
			local url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&limit=100", game.PlaceId, mode == "Most Players" and "Desc" or "Asc")
			if cursor then url = url .. "&cursor=" .. cursor end
			local okGet, body = pcall(function() return game:HttpGet(url) end)
			if not okGet then break end
			local okJson, data = pcall(function() return HttpService:JSONDecode(body) end)
			if not okJson or type(data) ~= "table" or type(data.data) ~= "table" then break end
			local pool = {}
			for _, sv in ipairs(data.data) do
				if sv.id ~= game.JobId and tonumber(sv.playing) and tonumber(sv.maxPlayers) and sv.playing < sv.maxPlayers then
					pool[#pool + 1] = sv
				end
			end
			if #pool > 0 then
				if mode == "Least Players" or mode == "Most Players" then
					table.sort(pool, function(a, b)
						if mode == "Most Players" then return a.playing > b.playing end
						return a.playing < b.playing
					end)
					target = pool[1]
				else
					target = pool[math.random(#pool)]
				end
				break
			end
			cursor = data.nextPageCursor
			if type(cursor) ~= "string" then break end
		end
		if target then
			local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, target.id, LocalPlayer) end)
			if not ok then MX:Error("Server Hop failed", tostring(err), 4) end
		else
			local ok = pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
			if ok then
				MX:Info("Server Hop", "No server list, joining a new server", 3)
			else
				MX:Error("Server Hop failed", "No server found", 4)
			end
		end
	end)
end

function MX:EnsureWatermark(title)
	if MX.Watermark then return MX.Watermark end
	local w = MX:CreateWatermark({ Title = title or (MX.Window and MX.Window.TitleText) or "MX HUB" })
	w:AddFPS()
	w:AddPing()
	w:AddTime()
	return w
end

function MX:EnsureKeyList()
	if MX.KeyList then return MX.KeyList end
	return MX:CreateKeybindList({ Visible = false })
end

local function Clock(seconds)
	if seconds < 3600 then return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60) end
	return string.format("%d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
end

;(function()
local function Span(seconds)
	seconds = math.floor(seconds)
	if seconds < 3600 then return string.format("%dm %02ds", math.floor(seconds / 60), seconds % 60) end
	return string.format("%dh %02dm", math.floor(seconds / 3600), math.floor(seconds / 60) % 60)
end

local function Ago(stamp)
	local seconds = math.max(0, os.time() - stamp)
	for _, unit in ipairs({ { 86400, "day" }, { 3600, "hour" }, { 60, "minute" } }) do
		local count = math.floor(seconds / unit[1])
		if count >= 1 then return count .. " " .. unit[2] .. (count > 1 and "s" or "") .. " ago" end
	end
	return "just now"
end

local BadgeTint = { NEW = C3(196, 150, 255), FIX = C3(255, 178, 92), HOT = C3(255, 116, 116), INFO = C3(120, 190, 255) }

local function Panel(sec, pad, gap)
	local card = Box(sec.Content, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = sec:_Order() }, "Card", 12, "Border")
	GlassOn(card, 0.45)
	Pad(card, pad, pad, pad, pad)
	List(card, gap)
	return card
end

local function Heading(parent, text, order)
	Lbl(parent, { Text = text, Size = UDim2.new(1, 0, 0, 18), TextSize = 13, FontFace = FONT.Bold, LayoutOrder = order, Tr = true })
end

function Window:_BuildSession(tab, h, started)
	local side = tab:AddSection({ NoHeader = true, Plain = true, Side = "Right" })
	local card = Panel(side, 9, 6)
	Heading(card, "This session", 1)

	local items = {
		{ Title = "Session Time", Icon = "hourglass", Value = function() return Span(os.clock() - started) end },
	}
	local extra = h.Session or {
		{ Title = "Server Time", Icon = "server", Value = function() return Span(workspace.DistributedGameTime) end },
	}
	for _, item in ipairs(extra) do items[#items + 1] = item end

	local tiles = {}
	for i, spec in ipairs(items) do
		local tile = Tile(card, spec, i + 1)
		tile.box.Size = UDim2.new(1, 0, 0, 48)
		tiles[i] = { label = tile.value, source = spec.Value }
	end
	Every(card, 0.5, function()
		for _, tile in ipairs(tiles) do
			local v = Read(tile.source)
			tile.label.Text = v == nil and "-" or tostring(v)
		end
	end)

	if not h.Inventory then return end
	local order = #items + 2
	for i, spec in ipairs(h.Inventory) do
		local line = Box(card, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = order }, "Border")
		line.BackgroundTransparency = 0.4
		if i == 1 then Heading(card, "Inventory", order + 1) end
		MeterRow(card, spec, order + 2)
		order += 3
	end
end

function Window:_BuildNews(tab, h)
	local news = tab:AddSection({ NoHeader = true, Plain = true, Side = "Full" })
	local card = Panel(news, 12, 10)

	local function button(parent, text, icon, order, action)
		local b = Box(parent, { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = AX, LayoutOrder = order }, "Accent", 8)
		b.BackgroundTransparency = 0.8
		local rim = New("UIStroke", { Thickness = 1, Transparency = 0.6, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, b)
		Bind(rim, { Color = "Accent" })
		local flow = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX }, b)
		List(flow, 7, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Center, Enum.VerticalAlignment.Center)
		Pad(flow, 0, 12, 0, 12)
		Lbl(flow, { Text = text, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 11, FontFace = FONT.Bold, LayoutOrder = 1, Tr = true })
		MakeIcon(flow, icon, 13, "Text").LayoutOrder = 2
		local hit = Hit(b, 3)
		Tap(hit, action)
		hit.MouseEnter:Connect(function() Tween(b, { BackgroundTransparency = 0.65 }, 0.12) end)
		hit.MouseLeave:Connect(function() Tween(b, { BackgroundTransparency = 0.8 }, 0.12) end)
	end

	local function joinDiscord()
		local invite = tostring(h.Discord.Invite)
		if Copy(invite) then
			MX:Success("Discord", "Invite copied: " .. invite, 3)
		else
			MX:Warning("Discord", invite, 4)
		end
	end

	local function goTo(spec)
		for _, t in ipairs(self.Tabs) do
			if t.Title == spec.Tab then t:Select() end
		end
		if spec.Callback then MX._Run(spec.Callback) end
	end

	local function entry(data, index)
		local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = index * 2 + 1 }, card)
		local kind = tostring(data.Badge or "NEW"):upper()
		local badge = Box(holder, { Position = UDim2.fromOffset(0, 1), Size = UDim2.fromOffset(34, 17), BackgroundColor3 = BadgeTint[kind] or BadgeTint.NEW, BackgroundTransparency = 0 }, nil, 6)
		Lbl(badge, { Text = kind, Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 9, FontFace = FONT.Bold }, false).TextColor3 = C3(28, 24, 34)
		local body = New("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(44, 0), Size = UDim2.new(1, -44, 0, 0), AutomaticSize = AY }, holder)
		List(body, 7)
		Lbl(body, { Text = tostring(data.Title or ("Update v" .. data.Version)), Size = UDim2.new(1, 0, 0, 18), TextSize = 14, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd, LayoutOrder = 1 })
		local text = data.Text
		if not text then
			local marks = { Add = "+  ", Remove = "-  ", Fix = "~  " }
			local lines = {}
			for _, e in ipairs(data.Entries) do lines[#lines + 1] = marks[e.Kind] .. e.Text end
			text = table.concat(lines, "\n")
		end
		if text ~= "" then
			Lbl(body, { Text = text, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, TextWrapped = true, TextYAlignment = Enum.TextYAlignment.Top, TextSize = 11, FontFace = FONT.Reg, LayoutOrder = 2 }, "Sub")
		end
		local buttons = data.Buttons or {}
		local discord = index == 1 and h.Discord and h.Discord.Invite
		if #buttons > 0 or discord then
			local row = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 3 }, body)
			List(row, 6, Enum.FillDirection.Horizontal).Wraps = true
			for i, spec in ipairs(buttons) do
				button(row, spec.Title, "arrow-right", i, function() goTo(spec) end)
			end
			if discord then button(row, "Join Discord", "message-circle", #buttons + 1, joinDiscord) end
		end
		local foot = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 14), LayoutOrder = 4 }, body)
		List(foot, 6, Enum.FillDirection.Horizontal, Enum.HorizontalAlignment.Left, Enum.VerticalAlignment.Center)
		Lbl(foot, { Text = tostring(data.Author or self.TitleText), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 10, FontFace = FONT.Med, LayoutOrder = 1 }, "Sub")
		local when = data.Time and Ago(data.Time) or data.Date
		if when then
			MakeIcon(foot, "clock", 11, "Sub").LayoutOrder = 2
			Lbl(foot, { Text = when, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = AX, TextSize = 10, FontFace = FONT.Reg, LayoutOrder = 3 }, "Sub")
		end
	end

	local function paint()
		for _, c in ipairs(card:GetChildren()) do
			if c:IsA("GuiObject") then c:Destroy() end
		end
		local list = MX.Changelog
		news:SetVisible(#list > 0)
		if #list == 0 then return end
		local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = 1 }, card)
		local spark = MakeIcon(head, "sparkles", 15, "Accent")
		spark.Position = UDim2.fromOffset(0, 1)
		Lbl(head, { Text = "WHAT'S NEW", Position = UDim2.fromOffset(23, 0), Size = UDim2.new(0.5, -23, 1, 0), TextSize = 11, FontFace = FONT.Bold, Tr = true })
		Lbl(head, { Text = self.TitleText .. " - Update v" .. list[1].Version, AnchorPoint = Vector2.new(1, 0), Position = UDim2.fromScale(1, 0), Size = UDim2.new(0.5, 0, 1, 0), TextXAlignment = RIGHT, TextSize = 11, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd }, "Accent")
		for i, data in ipairs(list) do
			if i > 1 then
				local line = Box(card, { Size = UDim2.new(1, 0, 0, 1), LayoutOrder = i * 2 }, "Border")
				line.BackgroundTransparency = 0.4
			end
			entry(data, i)
		end
	end
	table.insert(MX.NewsListeners, paint)
	paint()
end

function Window:_BuildHome(h)
	h = type(h) == "table" and h or {}
	if h.Category then self:AddCategory(h.Category) end
	local tab = self:AddTab({ Title = h.Title or "Home", Icon = h.Icon or "home", Split = h.Split or 0.69 })
	self.HomeTab = tab
	local started = os.clock()

	local main = tab:AddSection({ NoHeader = true, Plain = true, Side = "Left" })
	main:AddGameCard({ Title = h.GameTitle, Image = h.GameImage or h.Image, Images = h.GameImages, Rotate = h.Rotate, Discord = h.Discord, ExecutorImage = h.ExecutorImage, ExecutorImages = h.ExecutorImages })
	if h.Stats then self.HomeStats = main:AddStatGrid({ Columns = math.min(#h.Stats, 3), Items = h.Stats, Interval = h.Interval }) end
	if h.Highlights then self.HomeHighlights = main:AddStatGrid({ Columns = math.min(#h.Highlights, 2), Items = h.Highlights, Interval = h.Interval, Joined = true }) end
	main:AddActionBar({
		{ Title = "Rejoin", Icon = "refresh-cw", Callback = function() MX:Rejoin() end },
		{ Title = "Find server", Icon = "users", Callback = function() MX:ServerHop() end },
		{ Title = "Copy Job ID", Icon = "file-text", Callback = function()
			if game.JobId ~= "" and Copy(game.JobId) then
				MX:Success("Copied", "Job ID " .. game.JobId, 2)
			else
				MX:Warning("Job ID", "Not available", 2)
			end
		end },
		{ Title = "Unload", Icon = "trash-2", Danger = true, Callback = function() self:ConfirmUnload() end },
	})

	self:_BuildSession(tab, h, started)

	local timer = Lbl(self.TitleBar, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 0), Size = UDim2.new(0, 150, 1, 0), TextXAlignment = RIGHT, TextSize = 11, FontFace = FONT.Med }, "Sub")
	self.SessionLabel = timer
	Every(timer, 1, function() timer.Text = MX:T("Session") .. "  " .. Clock(math.floor(os.clock() - started)) end)

	self:_BuildNews(tab, h)
	return tab
end
end)()

;(function()
	MX.Features = {}
	MX.Cleanups = {}
	local byKey = {}
	local Q = { Pins = {}, Keys = {}, Order = {}, Pos = {}, Folded = {}, Listeners = {}, Show = true, ShowKeys = true, Visible = { 1, 2, 3, 4, 5 }, Size = 100 }
	MX.Quick = Q
	local binds = {}
	local frames = {}
	local queued = false

	local function activate(f)
		local obj = f.Object
		if obj.Locked then return end
		if obj.Type == "Toggle" then
			obj:Set(not obj.Value)
		elseif obj.Fire then
			obj.Fire()
		end
	end

	local function remember(key)
		if not table.find(Q.Order, key) then Q.Order[#Q.Order + 1] = key end
	end

	local function forget(key)
		if Q.Pins[key] or Q.Keys[key] then return end
		local i = table.find(Q.Order, key)
		if i then table.remove(Q.Order, i) end
	end

	local function syncBinds()
		for key, bind in pairs(binds) do
			if Q.Keys[key] ~= bind.Key or not byKey[key] then
				bind:Remove()
				binds[key] = nil
			end
		end
		for key, code in pairs(Q.Keys) do
			local f = byKey[key]
			if f and not binds[key] then
				binds[key] = MakeBind(f.Title, "Press", code, function()
					if Q.ShowKeys then activate(f) end
				end, function() return f.Object.Value == true end)
			end
		end
	end

	local function paintRow(row)
		local obj = row.feature.Object
		if not row.track then return end
		local on = obj.Value == true
		if row.on == on then return end
		local first = row.on == nil
		row.on = on
		local color = on and Theme.Accent or Theme.Off
		local position = on and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
		if first then
			row.track.BackgroundColor3 = color
			row.knob.Position = position
		else
			Tween(row.track, { BackgroundColor3 = color }, 0.15)
			Tween(row.knob, { Position = position }, 0.15)
		end
	end

	local function buildBar(index, list)
		local width = math.floor(210 * Q.Size / 100)
		local saved = Q.Pos[index]
		local position = saved and UDim2.new(0, saved[1], 0, saved[2]) or UDim2.new(0, 14 + (index - 1) * (width + 10), 0, 150)
		local frame = Box(FloatLayer, { Name = "QuickBar" .. index, Size = UDim2.new(0, width, 0, 0), AutomaticSize = AY, Position = position, Active = true }, "Window", 12, "Border")
		GlassOn(frame, 0.12)
		Scaled(frame)
		List(frame, 0)
		local head = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 32), LayoutOrder = 0, Active = true }, frame)
		local bolt = MakeIcon(head, "zap", 14, "Accent")
		bolt.AnchorPoint = Vector2.new(0, 0.5)
		bolt.Position = UDim2.new(0, 11, 0.5, 0)
		Lbl(head, { Text = "QUICK BAR " .. index, Position = UDim2.fromOffset(31, 0), Size = UDim2.new(1, -91, 1, 0), FontFace = FONT.Bold, TextSize = 12 })
		local count = Box(head, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -34, 0.5, 0), Size = UDim2.fromOffset(20, 20) }, "Accent", 10)
		Lbl(count, { Text = tostring(#list), Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Bold }, "OnAccent")
		local fold = MakeIcon(head, "chevron-down", 13, "Sub")
		fold.AnchorPoint = Vector2.new(1, 0.5)
		fold.Position = UDim2.new(1, -10, 0.5, 0)
		fold.Rotation = Q.Folded[index] and -90 or 0
		local body = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = 1, Visible = not Q.Folded[index] }, frame)
		Pad(body, 0, 6, 6, 6)
		List(body, 4)
		local foldHit = Hit(head, 5)
		foldHit.AnchorPoint = Vector2.new(1, 0)
		foldHit.Position = UDim2.fromScale(1, 0)
		foldHit.Size = UDim2.new(0, 34, 1, 0)
		Tap(foldHit, function()
			Q.Folded[index] = not Q.Folded[index]
			body.Visible = not Q.Folded[index]
			Tween(fold, { Rotation = Q.Folded[index] and -90 or 0 }, 0.15)
		end)
		local start
		Drag(head, {
			Begin = function()
				if MX.Locked then return false end
				start = frame.Position
			end,
			Move = function(pos, origin)
				local d = pos - origin
				frame.Position = UDim2.new(0, math.max(0, start.X.Offset + d.X), 0, math.max(0, start.Y.Offset + d.Y))
				Q.Pos[index] = { math.floor(frame.Position.X.Offset + 0.5), math.floor(frame.Position.Y.Offset + 0.5) }
			end,
		})
		local rows = {}
		for i, f in ipairs(list) do
			local row = Box(body, { Size = UDim2.new(1, 0, 0, Touch and 34 or 30), LayoutOrder = i }, "Card", 8)
			local key = Q.ShowKeys and Q.Keys[f.Key]
			Lbl(row, { Text = f.Title, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, key and -94 or -54, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Tr = true })
			if key then
				Lbl(row, { Text = KeyLabel(key), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -46, 0, 0), Size = UDim2.new(0, 40, 1, 0), TextXAlignment = RIGHT, TextSize = 10, FontFace = FONT.Bold }, "Sub")
			end
			local entry = { feature = f }
			if f.Object.Type == "Toggle" then
				entry.track = Box(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -7, 0.5, 0), Size = UDim2.fromOffset(32, 18), BackgroundTransparency = 0 }, nil, 9)
				entry.knob = New("Frame", { Size = UDim2.fromOffset(14, 14), BackgroundColor3 = C3(255, 255, 255), BorderSizePixel = 0 }, entry.track)
				New("UICorner", { CornerRadius = UDim.new(1, 0) }, entry.knob)
				New("UIStroke", { Thickness = 1, Color = C3(0, 0, 0), Transparency = 0.6 }, entry.knob)
			else
				local run = Box(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(36, 20) }, "Accent", 7)
				Lbl(run, { Text = "Run", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 11, FontFace = FONT.Bold, Tr = true }, "OnAccent")
			end
			paintRow(entry)
			Tap(Hit(row, 3), function()
				activate(f)
				paintRow(entry)
			end)
			rows[#rows + 1] = entry
		end
		task.spawn(function()
			while frame.Parent and not MX.Dead do
				task.wait(0.2)
				for _, entry in ipairs(rows) do paintRow(entry) end
			end
		end)
		return frame
	end

	function Q:_Render()
		for _, frame in pairs(frames) do frame:Destroy() end
		frames = {}
		syncBinds()
		if not self.Show then return end
		for index = 1, 5 do
			if table.find(self.Visible, index) then
				local list = {}
				for _, key in ipairs(self.Order) do
					if self.Pins[key] == index and byKey[key] then list[#list + 1] = byKey[key] end
				end
				if #list > 0 then frames[index] = buildBar(index, list) end
			end
		end
	end

	function Q:_Changed()
		if queued then return end
		queued = true
		task.defer(function()
			queued = false
			if MX.Dead then return end
			self:_Render()
			for _, fn in ipairs(self.Listeners) do fn() end
		end)
	end

	function Q:Pin(key, bar)
		self.Pins[key] = math.clamp(math.floor(tonumber(bar) or 1), 1, 5)
		remember(key)
		self:_Changed()
	end

	function Q:Unpin(key)
		self.Pins[key] = nil
		forget(key)
		self:_Changed()
	end

	function Q:SetKey(key, code)
		self.Keys[key] = code
		if code then remember(key) else forget(key) end
		self:_Changed()
	end

	function Q:Capture(key)
		if MX.Listening then return end
		MX.Listening = true
		MX:Notify({ Type = "Info", Title = "Set Key", Content = "Press a key, Esc to cancel", Duration = 3 })
		local conn
		conn = UIS.InputBegan:Connect(function(input)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			conn:Disconnect()
			task.defer(function() MX.Listening = false end)
			if input.KeyCode ~= Enum.KeyCode.Escape then self:SetKey(key, input.KeyCode) end
		end)
	end

	function Q:ResetPositions()
		self.Pos = {}
		self:_Changed()
	end

	function Q:ResetAll()
		self.Pins, self.Keys, self.Order = {}, {}, {}
		self:_Changed()
	end

	function Q:Counts()
		local pinned, keys = 0, 0
		for _ in pairs(self.Pins) do pinned += 1 end
		for _ in pairs(self.Keys) do keys += 1 end
		return pinned, keys
	end

	function Q:Menu(anchor, f)
		local pinned = self.Pins[f.Key] ~= nil
		local values = { pinned and "Unpin" or "Pin to Quick Bar", "Set Key" }
		if self.Keys[f.Key] then values[#values + 1] = "Clear Key" end
		ListPopup(anchor, {
			Title = f.Title, Values = values, Search = false, Width = 180,
			IsSel = function() return false end,
			OnPick = function(v)
				if v == "Pin to Quick Bar" then
					self:Pin(f.Key, MX.PinBar)
				elseif v == "Unpin" then
					self:Unpin(f.Key)
				elseif v == "Set Key" then
					self:Capture(f.Key)
				else
					self:SetKey(f.Key, nil)
				end
			end,
		})
	end

	local function watchHold(hit, f)
		hit.MouseButton2Click:Connect(function() Q:Menu(hit, f) end)
		local token
		hit.InputBegan:Connect(function(input)
			MX._Suppress[hit] = nil
			if input.UserInputType ~= Enum.UserInputType.Touch then return end
			local mine, start = {}, Vector2.new(input.Position.X, input.Position.Y)
			token = mine
			task.delay(0.6, function()
				if token ~= mine or not hit.Parent then return end
				if (Vector2.new(input.Position.X, input.Position.Y) - start).Magnitude > 14 then return end
				MX._Suppress[hit] = true
				Q:Menu(hit, f)
			end)
		end)
		hit.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.Touch then token = nil end
		end)
	end

	function MX:_Feature(cont, o, obj)
		local win = cont.Win
		if not win or cont.NoIndex or win._noPin or o.NoPin or o.Hold then return end
		local title = tostring(o.Title or o.Name or "")
		if title == "" then return end
		local owner = cont.Owner
		local group = owner and tostring(owner.Key or owner.Title or "") or ""
		if cont.SecTitle and cont.SecTitle ~= "" then group = group .. " / " .. cont.SecTitle end
		local key = group .. " / " .. title
		local n = 2
		while byKey[key] do
			key = group .. " / " .. title .. " " .. n
			n += 1
		end
		local f = { Key = key, Title = title, Group = group, Object = obj }
		byKey[key] = f
		MX.Features[#MX.Features + 1] = f
		for _, hit in ipairs(obj.Row:GetDescendants()) do
			if hit:IsA("TextButton") then watchHold(hit, f) end
		end
		Q:_Changed()
	end

	MX.Options.quick_pins = {
		Type = "Quick",
		Serialize = function()
			local list, pos = {}, {}
			for _, key in ipairs(Q.Order) do
				list[#list + 1] = { key, Q.Pins[key] or 0, Q.Keys[key] and Q.Keys[key].Name or "" }
			end
			for index = 1, 5 do
				local p = Q.Pos[index]
				if p then pos[#pos + 1] = { index, p[1], p[2] } end
			end
			return { list = list, pos = pos }
		end,
		Deserialize = function(_, v)
			if type(v) ~= "table" then return end
			Q.Pins, Q.Keys, Q.Order, Q.Pos = {}, {}, {}, {}
			for _, e in ipairs(v.list or {}) do
				local key, bar, name = e[1], tonumber(e[2]), e[3]
				if type(key) == "string" then
					if bar and bar > 0 then Q.Pins[key] = bar end
					if type(name) == "string" and name ~= "" then
						local ok, code = pcall(function() return Enum.KeyCode[name] end)
						if ok then Q.Keys[key] = code end
					end
					remember(key)
				end
			end
			for _, p in ipairs(v.pos or {}) do Q.Pos[p[1]] = { p[2], p[3] } end
			Q:_Changed()
		end,
	}
end)()

;(function()
	local TeleportService = game:GetService("TeleportService")
	local hook = { Enabled = false, Url = "", User = "", Everyone = false, LogDisconnect = false, Posted = 0, Queue = {}, Status = "Not configured" }
	MX.Webhook = hook
	local working = false

	local function requester()
		return (syn and syn.request) or (http and http.request) or http_request or request
	end

	local function drain()
		if working then return end
		working = true
		task.spawn(function()
			while #hook.Queue > 0 and not MX.Dead do
				local job = table.remove(hook.Queue, 1)
				local ok, response = pcall(job.send, {
					Url = job.url, Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = job.body,
				})
				local code = ok and type(response) == "table" and tonumber(response.StatusCode)
				if code and code >= 200 and code < 300 then
					hook.Posted += 1
					hook.LastPost = os.date("%H:%M:%S")
					hook.Status = "Posted"
				else
					hook.Status = "Failed " .. tostring(code or response)
					hook.LastError = tostring(code or response)
					warn("[MX] webhook " .. hook.Status)
				end
				task.wait(2)
			end
			working = false
		end)
	end

	function MX:SendWebhook(title, description, fields, force)
		if not force and not hook.Enabled then return false end
		local send = requester()
		if not send then
			hook.Status = "Your executor has no request function"
			return false
		end
		local url = tostring(hook.Url or "")
		if not url:match("^https://") then
			hook.Status = "Set a webhook URL first"
			return false
		end
		local mention = hook.Everyone and "@everyone " or ""
		local userId = tostring(hook.User or "")
		if userId:match("^%d+$") then mention ..= "<@" .. userId .. ">" end
		local accent = Theme.Accent
		local payload = {
			content = mention ~= "" and mention or nil,
			embeds = { {
				title = tostring(title or "MX HUB"),
				description = tostring(description or ""),
				fields = fields,
				color = math.floor(accent.R * 255) * 65536 + math.floor(accent.G * 255) * 256 + math.floor(accent.B * 255),
				footer = { text = LocalPlayer.Name .. " | " .. game.PlaceId },
				timestamp = os.date("!%Y-%m-%dT%H:%M:%SZ"),
			} },
		}
		hook.Queue[#hook.Queue + 1] = { send = send, url = hook.Url, body = HttpService:JSONEncode(payload) }
		hook.Status = "Queued"
		drain()
		return true
	end

	hook.Filter = { Categories = {}, Rarities = {}, Mutations = {}, MinWeight = 0, MinValue = 0 }
	hook.Events = {}

	local function allows(list, value)
		if #list == 0 then return true end
		value = tostring(value or ""):lower()
		for _, entry in ipairs(list) do
			if tostring(entry):lower() == value then return true end
		end
		return false
	end

	function MX:PassesWebhookFilter(item)
		local filter = hook.Filter
		return allows(filter.Categories, item.Category)
			and allows(filter.Rarities, item.Rarity)
			and allows(filter.Mutations, item.Mutation)
			and (filter.MinWeight <= 0 or (tonumber(item.Weight) or 0) >= filter.MinWeight)
			and (filter.MinValue <= 0 or (tonumber(item.Value) or 0) >= filter.MinValue)
	end

	function MX:PostItem(item)
		if item.Event and hook.Events[item.Event] == false then return false end
		if not MX:PassesWebhookFilter(item) then return false end
		local fields = {}
		local function add(name, value)
			if value ~= nil then fields[#fields + 1] = { name = name, value = tostring(value), inline = true } end
		end
		add("Rarity", item.Rarity)
		add("Category", item.Category)
		add("Mutation", item.Mutation)
		add("Weight", item.Weight)
		add("Value", item.ValueText or item.Value)
		return MX:SendWebhook(item.Event or "Item", item.Name or "", fields)
	end

	local function queueLoader()
		local queue = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		if not queue or not MX.LoaderCode then return false end
		queue(MX.LoaderCode)
		return true
	end

	function MX:SetAutoExecute(v)
		MX.AutoExecute = v and true or false
		if not MX.AutoExecute then return true end
		return MX.LoaderCode ~= nil and (queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)) ~= nil
	end

	Conn(LocalPlayer.OnTeleport, function(state)
		if MX.AutoExecute and state == Enum.TeleportState.Started then queueLoader() end
	end)

	Conn(GuiService.ErrorMessageChanged, function(message)
		if type(message) ~= "string" or message == "" then return end
		if hook.LogDisconnect then MX:SendWebhook("Disconnected", message) end
		if not MX.AutoReconnect then return end
		task.delay(5, function()
			if MX.Dead or not MX.AutoReconnect then return end
			queueLoader()
			TeleportService:Teleport(game.PlaceId, LocalPlayer)
		end)
	end)

	local volume
	function MX:SetAudioMuted(v)
		local ok = pcall(function()
			local settings = UserSettings():GetService("UserGameSettings")
			if v then
				if volume == nil then volume = settings.MasterVolume end
				settings.MasterVolume = 0
			elseif volume ~= nil then
				settings.MasterVolume = volume
				volume = nil
			end
		end)
		return ok
	end
	MX.Cleanups[#MX.Cleanups + 1] = function() MX:SetAudioMuted(false) end

	function MX:JoinJob(id)
		id = tostring(id or ""):gsub("%s", "")
		if #id < 10 then
			MX:Warning("Job ID", "Paste a valid Job ID", 3)
			return false
		end
		MX:Info("Server", "Joining...", 3)
		local ok, err = pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, id, LocalPlayer) end)
		if not ok then MX:Error("Join failed", tostring(err), 4) end
		return ok
	end
end)()

;(function()
	function Window:SetTone(value)
		value = math.clamp(tonumber(value) or 0, 0, 100)
		if not self.ToneLayer then
			self.ToneLayer = New("Frame", { Name = "Tone", BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 40, BackgroundTransparency = 1 }, self.Main)
			New("UICorner", { CornerRadius = UDim.new(0, 10) }, self.ToneLayer)
		end
		self.ToneLayer.BackgroundColor3 = C3(255, 255, 255)
		self.ToneLayer.Visible = value > 0
		self.ToneLayer.BackgroundTransparency = 1 - value / 100 * 0.16
	end

	function Window:SetDim(value)
		value = math.clamp(tonumber(value) or 0, 0, 80)
		if not self.DimLayer then
			self.DimLayer = New("Frame", { Name = "Dim", BorderSizePixel = 0, BackgroundColor3 = C3(0, 0, 0), BackgroundTransparency = 1, Position = UDim2.fromOffset(-200, -200), Size = UDim2.new(1, 400, 1, 400), ZIndex = 0 }, WinLayer)
			Conn(self.Main:GetPropertyChangedSignal("Visible"), function()
				self.DimLayer.Visible = self.Main.Visible and self.DimValue > 0
			end)
		end
		self.DimValue = value
		self.DimLayer.Visible = self.Main.Visible and value > 0
		Tween(self.DimLayer, { BackgroundTransparency = 1 - value / 100 }, 0.2)
	end

	function MX:SetTransparency(percent)
		MX.GlassLevel = math.clamp(tonumber(percent) or 8, 0, 60) / 20
		for i = #GlassReg, 1, -1 do
			local e = GlassReg[i]
			if not e.o.Parent then
				table.remove(GlassReg, i)
			elseif MX.Glass then
				e.o.BackgroundTransparency = GlassAlpha(e.a)
			end
		end
	end

	local LocalizationService = game:GetService("LocalizationService")
	local AUTO = "__auto"
	local WHITE, RED = Color3.fromRGB(255, 255, 255), Color3.fromRGB(206, 17, 38)
	local YELLOW = Color3.fromRGB(255, 205, 0)

	local function rgb(r, g, b) return Color3.fromRGB(r, g, b) end

	local LANGUAGES = {
		{ "Spanish", "Espa\195\177ol", { stripes = { { rgb(170, 21, 27), 1 }, { rgb(241, 191, 0), 2 }, { rgb(170, 21, 27), 1 } } } },
		{ "Portuguese", "Portugu\195\170s", { stripes = { { rgb(0, 156, 59), 1 } }, marks = { { "diamond", YELLOW, 0.5, 15 }, { "dot", rgb(0, 39, 118), 0.5, 9 } } } },
		{ "Indonesia", "Bahasa Indonesia", { stripes = { { RED, 1 }, { WHITE, 1 } } } },
		{ "Vietnamese", "Ti\225\186\191ng Vi\225\187\135t", { stripes = { { rgb(218, 37, 29), 1 } }, marks = { { "star", YELLOW, 0.5, 18 } } } },
		{ "Thai", "\224\185\132\224\184\151\224\184\162", { stripes = { { RED, 1 }, { WHITE, 1 }, { rgb(45, 42, 74), 2 }, { WHITE, 1 }, { RED, 1 } } } },
		{ "Filipino", "Filipino", { stripes = { { rgb(0, 56, 168), 1 }, { RED, 1 } }, marks = { { "dot", WHITE, 0.22, 13 } } } },
		{ "French", "Fran\195\167ais", { vertical = true, stripes = { { rgb(0, 38, 84), 1 }, { WHITE, 1 }, { rgb(237, 41, 57), 1 } } } },
		{ "German", "Deutsch", { stripes = { { rgb(20, 20, 20), 1 }, { rgb(221, 0, 0), 1 }, { rgb(255, 206, 0), 1 } } } },
		{ "Italian", "Italiano", { vertical = true, stripes = { { rgb(0, 146, 70), 1 }, { WHITE, 1 }, { rgb(206, 43, 55), 1 } } } },
		{ "Russian", "\208\160\209\131\209\129\209\129\208\186\208\184\208\185", { stripes = { { WHITE, 1 }, { rgb(0, 57, 166), 1 }, { rgb(213, 43, 30), 1 } } } },
		{ "Turkish", "T\195\188rk\195\167e", { stripes = { { rgb(227, 10, 23), 1 } }, marks = { { "dot", WHITE, 0.38, 13 }, { "dot", rgb(227, 10, 23), 0.46, 10 }, { "star", WHITE, 0.68, 10 } } } },
		{ "Polish", "Polski", { stripes = { { WHITE, 1 }, { rgb(220, 20, 60), 1 } } } },
		{ "Arabic", "\216\167\217\132\216\185\216\177\216\168\217\138\216\169", { stripes = { { rgb(0, 108, 53), 3 }, { WHITE, 1 }, { rgb(0, 108, 53), 2 } } } },
		{ "Japanese", "\230\151\165\230\156\172\232\170\158", { stripes = { { WHITE, 1 } }, marks = { { "dot", rgb(188, 0, 45), 0.5, 14 } } } },
		{ "Korean", "\237\149\156\234\181\173\236\150\180", { stripes = { { WHITE, 1 } }, marks = { { "dot", rgb(198, 12, 48), 0.5, 13 }, { "dot", rgb(0, 52, 120), 0.56, 7 } } } },
		{ "Chinese", "\228\184\173\230\150\135", { stripes = { { rgb(238, 28, 37), 1 } }, marks = { { "star", YELLOW, 0.25, 14 } } } },
		{ "Hindi", "\224\164\185\224\164\191\224\164\168\224\165\141\224\164\166\224\165\128", { stripes = { { rgb(255, 153, 51), 1 }, { WHITE, 1 }, { rgb(19, 136, 8), 1 } }, marks = { { "dot", rgb(0, 0, 128), 0.5, 6 } } } },
	}

	local function drawFlag(spec)
		return function(tile)
			local flag = New("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(34, 24) }, tile)
			local total, used = 0, 0
			for _, stripe in ipairs(spec.stripes) do total += stripe[2] end
			for _, stripe in ipairs(spec.stripes) do
				local from, size = used / total, stripe[2] / total
				New("Frame", { BorderSizePixel = 0, BackgroundColor3 = stripe[1], Position = spec.vertical and UDim2.fromScale(from, 0) or UDim2.fromScale(0, from), Size = spec.vertical and UDim2.fromScale(size, 1) or UDim2.fromScale(1, size) }, flag)
				used += stripe[2]
			end
			for _, mark in ipairs(spec.marks or {}) do
				local kind, color, x, size = mark[1], mark[2], mark[3], mark[4]
				local props = { BorderSizePixel = 0, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(x, 0.5), Size = UDim2.fromOffset(size, size), BackgroundColor3 = color, ZIndex = 2 }
				if kind == "star" then
					props.BackgroundColor3 = nil
					props.BackgroundTransparency = 1
					props.Text, props.TextColor3, props.TextSize, props.FontFace = "\226\152\133", color, size, FONT.Bold
					New("TextLabel", props, flag)
				else
					if kind == "diamond" then props.Rotation = 45 end
					local shape = New("Frame", props, flag)
					if kind == "dot" then New("UICorner", { CornerRadius = UDim.new(1, 0) }, shape) end
				end
			end
		end
	end

	local function drawIcon(name)
		return function(tile)
			local back = Box(tile, { Size = UDim2.fromScale(1, 1) }, "Card", 8, "Border")
			local icon = MakeIcon(back, name, 16, "Text")
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
		end
	end

	local function drawCode(code)
		return function(tile)
			local back = Box(tile, { Size = UDim2.fromScale(1, 1) }, "Card", 8, "Border")
			Lbl(back, { Text = code:sub(1, 2):upper(), Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 12, FontFace = FONT.Bold }, "Sub")
		end
	end

	local function detect()
		local locale = tostring(LocalizationService.RobloxLocaleId):lower()
		if locale == "zh-tw" then return "Chinese (Traditional)" end
		local short = locale:match("^%a+")
		if short == "en" then return "English" end
		if short == "zh" then return "Chinese" end
		for name, code in pairs(MX.Lang.Codes) do
			if code:lower() == short then return name end
		end
		return "English"
	end

	local function use(name)
		MX:AddLanguage(name)
		MX:SetLanguage(name)
	end

	function MX:SetAutoLanguage()
		use(detect())
		MX.Lang.Auto = true
		SaveLangState()
		MX:_ApplyLang()
	end

	function MX:LanguageLabel()
		if MX.Lang.Auto then return MX:T("Auto (Roblox language)") end
		return MX.Lang.Current
	end

	function MX:OpenLanguage(anchor)
		local values = {
			{ Value = "English", Name = "Off (English)", Subtitle = "English", Group = "General", Draw = drawIcon("x") },
			{ Value = AUTO, Name = "Auto (Roblox language)", Subtitle = "Your Roblox language", Group = "General", Draw = drawIcon("wand-2") },
		}
		local listed = { English = true }
		for _, language in ipairs(LANGUAGES) do
			listed[language[1]] = true
			values[#values + 1] = { Value = language[1], Name = language[1], Subtitle = language[2], Group = "Languages", Draw = drawFlag(language[3]) }
		end
		local function addOther(name)
			if listed[name] then return end
			listed[name] = true
			values[#values + 1] = { Value = name, Name = name, Subtitle = MX.Lang.Codes[name], Group = "More languages", Draw = drawCode(tostring(MX.Lang.Codes[name] or name)) }
		end
		for _, name in ipairs(MX.Lang.List) do addOther(name) end
		for _, name in ipairs(MX:AvailableLanguages()) do addOther(name) end
		OpenDrawer(anchor, {
			Title = "Language", Values = values, Tabs = "All languages", SearchHint = "Filter languages...",
			Badge = function() return MX:LanguageLabel() end,
			Reset = function() use("English") end,
			IsSel = function(key)
				if MX.Lang.Auto then return key == AUTO end
				return key == MX.Lang.Current
			end,
			OnPick = function(key)
				if key == AUTO then MX:SetAutoLanguage() return end
				use(key)
			end,
		})
	end

	if MX.Lang.Auto then MX:SetAutoLanguage() end
end)()

;(function()
	local function themeNames()
		local names = table.clone(MX.ThemeOrder)
		for _, name in ipairs(MX:GetCustomThemes()) do
			if not table.find(names, name) then names[#names + 1] = name end
		end
		return names
	end

	local function themeCards(section)
		local grid = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = section:_Order() }, section.Content)
		Pad(grid, 6, 4, 6, 4)
		New("UIGridLayout", { CellSize = UDim2.new(1 / 3, -6, 0, 72), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder }, grid)
		local option = { Type = "Dropdown", Value = MX.ThemeName }
		local function paint()
			for _, c in ipairs(grid:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			for i, name in ipairs(themeNames()) do
				local theme = MX.Themes[name]
				if theme then
					local on = name == MX.ThemeName
					local card = New("Frame", { BackgroundColor3 = theme.Window, BorderSizePixel = 0, LayoutOrder = i, ClipsDescendants = true }, grid)
					New("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
					New("UIStroke", { Thickness = on and 2 or 1, Color = on and theme.Accent or Theme.Border, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, card)
					local function bar(x, y, w, h, color)
						local b = New("Frame", { BackgroundColor3 = color, BorderSizePixel = 0, Position = UDim2.new(x[1], x[2], 0, y), Size = UDim2.new(w[1], w[2], 0, h) }, card)
						New("UICorner", { CornerRadius = UDim.new(0, 3) }, b)
						return b
					end
					bar({ 0, 6 }, 6, { 0.26, -6 }, 38, theme.Side)
					bar({ 0, 9 }, 11, { 0.26, -14 }, 5, theme.Accent)
					bar({ 0, 9 }, 21, { 0.26, -16 }, 4, theme.Element)
					bar({ 0, 9 }, 30, { 0.26, -16 }, 4, theme.Element)
					bar({ 0.26, 6 }, 6, { 0.74, -12 }, 17, theme.Card)
					bar({ 0.26, 6 }, 27, { 0.74, -12 }, 17, theme.Card)
					bar({ 1, -28 }, 12, { 0, 16 }, 6, theme.Accent)
					bar({ 1, -28 }, 33, { 0, 16 }, 6, theme.Off)
					Lbl(card, { Text = name, Position = UDim2.new(0, 8, 1, -24), Size = UDim2.new(1, -28, 0, 20), TextSize = 11, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd }, false).TextColor3 = theme.Text
					if on then
						local mark = New("Frame", { BackgroundColor3 = theme.Accent, BorderSizePixel = 0, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -6, 1, -6), Size = UDim2.fromOffset(15, 15) }, card)
						New("UICorner", { CornerRadius = UDim.new(1, 0) }, mark)
						local check = MakeIcon(mark, "check", 10, false)
						if check then
							check.AnchorPoint = Vector2.new(0.5, 0.5)
							check.Position = UDim2.fromScale(0.5, 0.5)
							if check:IsA("ImageLabel") then check.ImageColor3 = theme.OnAccent else check.TextColor3 = theme.OnAccent end
						end
					end
					local hit = Hit(card, 3)
					Tap(hit, function() option:Set(name) end)
				end
			end
		end
		function option:Get() return self.Value end
		function option:Set(name, silent)
			if not MX.Themes[name] then return end
			self.Value = name
			MX.Flags.theme = name
			if not silent and MX.ThemeName ~= name then MX:SetTheme(name) end
			task.defer(function()
				if grid.Parent then paint() end
			end)
		end
		function option:Serialize() return self.Value end
		function option:Deserialize(v) self:Set(v) end
		option._def = MX.ThemeName
		MX.Options.theme = option
		MX.Flags.theme = option.Value
		Watch(grid, paint)
		table.insert(MX.CustomListeners, paint)
		paint()
	end

	local function buildGeneral(win, sub, o)
		local join = sub:AddSection({ Title = "Join & Stay", Icon = "log-in", Side = "Left" })
		local auto
		auto = join:AddToggle({ Title = "Auto Execute", Description = "Run again after a teleport", Flag = "auto_execute", Callback = function(v)
			if not MX:SetAutoExecute(v) then
				auto:Set(false, true)
				MX.Flags.auto_execute = false
				MX:Warning("Auto Execute", "Set AutoExecute in your script and use an executor with queue on teleport", 4)
			end
		end })
		join:AddToggle({ Title = "Auto Reconnect", Description = "Rejoin after a disconnect", Flag = "auto_reconnect", Callback = function(v) MX.AutoReconnect = v end })

		local ui = sub:AddSection({ Title = "Interface", Icon = "monitor", Side = "Left" })
		local mute
		mute = ui:AddToggle({ Title = "Mute Game Audio", Flag = "mute_audio", Callback = function(v)
			if not MX:SetAudioMuted(v) then
				mute:Set(false, true)
				MX.Flags.mute_audio = false
				MX:Warning("Audio", "Your executor cannot change the game volume", 3)
			end
		end })
		ui:AddSlider({ Title = "UI Scale", Flag = "ui_scale", Min = 60, Max = 140, Increment = 5, Default = math.floor(MX.UserScale * 100 + 0.5), Suffix = "%", Callback = function(v)
			task.delay(0.35, function()
				if MX.Flags.ui_scale == v then win:SetScale(v / 100) end
			end)
		end })
		ui:AddKeybind({ Title = "Show / Hide UI", MenuKey = true, Flag = "menu_key", Default = MX.MenuKeyCode })
		ui:AddToggle({ Title = "Transparent Background", Flag = "glass", Default = MX.Glass == true, FireDefault = false, Callback = function(v) MX:SetGlass(v) end })
		ui:AddSlider({ Title = "Transparency", Flag = "ui_transparency", Min = 0, Max = 60, Default = 8, Suffix = "%", Callback = function(v) MX:SetTransparency(v) end })
		ui:AddSlider({ Title = "Tone", Flag = "ui_tone", Min = 0, Max = 100, Default = 0, Suffix = "%", Callback = function(v) win:SetTone(v) end })
		ui:AddSlider({ Title = "Dim The Game", Flag = "ui_dim", Min = 0, Max = 80, Default = 0, Suffix = "%", Callback = function(v) win:SetDim(v) end })
		ui:AddToggle({ Title = "Notifications", Flag = "notifications", Default = MX.NotifyEnabled ~= false, Callback = function(v) MX:SetNotificationsHidden(not v) end })
		local lang
		lang = ui:AddButton({ Title = "Language", ButtonText = MX:LanguageLabel(), NoPin = true, NoTr = true, Callback = function() MX:OpenLanguage(lang.Pill) end })
		table.insert(MX.Lang.Listeners, function() lang:SetButtonText(MX:LanguageLabel()) end)
		ui:AddToggle({ Title = "FPS & Ping", Flag = "watermark", Default = win.WatermarkDefault ~= false, Callback = function(v)
			if v then MX:EnsureWatermark(win.TitleText) end
			if MX.Watermark then MX.Watermark:SetVisible(v) end
		end })
		ui:AddToggle({ Title = "Keybind List", Flag = "keybind_list", Callback = function(v)
			if v then MX:EnsureKeyList() end
			if MX.KeyList then MX.KeyList:SetVisible(v) end
		end })
		ui:AddToggle({ Title = "Mobile Button", Flag = "mobile_button", Default = win.MobileBtn ~= nil, FireDefault = false, Callback = function(v) win:SetMobileButton(v) end })
		ui:AddToggle({ Title = "Lock UI", Description = "Stop dragging and resizing", Flag = "ui_locked", Callback = function(v) MX:SetLocked(v) end })
		ui:AddButton({ Title = "Reset Interface", ButtonText = "Reset", Callback = function()
			for _, flag in ipairs({ "ui_scale", "glass", "ui_transparency", "ui_tone", "ui_dim" }) do
				local option = MX.Options[flag]
				if option and option._def ~= nil then option:Deserialize(option._def) end
			end
			win.Main.Position = UDim2.fromScale(0.5, 0.5)
			win.BaseW, win.BaseH = win.DefaultW, win.DefaultH
			win:_Fit()
		end })

		local server = sub:AddSection({ Title = "Server", Icon = "server", Side = "Right" })
		server:AddStatGrid({ Columns = 3, Interval = 1, Items = {
			{ Title = "Players", Value = function() return #Players:GetPlayers() .. "/" .. Players.MaxPlayers end },
			{ Title = "Ping", Value = function() return PingNow() .. " ms" end },
			{ Title = "Server Age", Value = function() return Clock(math.floor(workspace.DistributedGameTime or 0)) end },
		} })
		server:AddButton({ Title = "1 Player Server", ButtonText = "Join", Callback = function() MX:ServerHop("Least Players") end })
		local job = server:AddTextbox({ Title = "Job ID", Placeholder = "paste job id", Flag = "_job_id" })
		server:AddButton({ Title = "Join Job ID", ButtonText = "Join", Callback = function() MX:JoinJob(job:Get()) end })
		server:AddButton({ Title = "Copy Current Job ID", ButtonText = "Copy", Callback = function()
			if game.JobId ~= "" and Copy(game.JobId) then
				MX:Success("Copied", "Job ID " .. game.JobId, 2)
			else
				MX:Warning("Job ID", "Not available", 2)
			end
		end })
		server:AddButton({ Title = "Rejoin Server", ButtonText = "Rejoin", Callback = function() MX:Rejoin() end })
		local hop = server:AddDropdown({ Title = "Hop To", Flag = "hop_mode", Values = { "Least Players", "Most Players", "Random" }, Default = "Least Players", Search = false })
		server:AddButton({ Title = "Server Hop", ButtonText = "Hop", Callback = function() MX:ServerHop(hop:Get()) end })
		server:AddButton({ Title = "Unload Script", ButtonText = "Unload", Danger = true, Callback = function() win:ConfirmUnload() end })

		local look = sub:AddSection({ Title = "Theme", Icon = "palette", Side = "Right" })
		themeCards(look)
		look:AddColorPicker({ Title = "Accent", Flag = "accent", Default = MX.Theme.Accent, NoRainbow = true, Callback = function(c) MX:SetAccent(c) end })
		look:AddDropdown({ Title = "Effect", Flag = "effect", Values = MX.EffectList, Default = win:GetEffect(), Search = false, Callback = function(n) win:SetEffect(n) end })
		local name = look:AddTextbox({ Title = "Theme Name", Placeholder = "theme name", Flag = "_theme_name" })
		look:AddButton({ Title = "Create Theme", ButtonText = "Create", Callback = function()
			local made = MX:CreateTheme(name:Get())
			if made then
				name:Set("", true)
				MX.Options.theme:Set(made)
				MX:Success("Theme", made, 2)
			else
				MX:Warning("Theme", "Type a theme name first", 2)
			end
		end })
		look:AddButton({ Title = "Delete Theme", ButtonText = "Delete", Danger = true, Hold = 1, Callback = function()
			local current = MX.ThemeName
			if not table.find(MX:GetCustomThemes(), current) then
				MX:Warning("Theme", "Only custom themes can be deleted", 3)
				return
			end
			MX:DeleteTheme(current)
			MX.Options.theme:Set(MX.ThemeOrder[1])
		end })
	end

	local function buildProfiles(win, sub)
		local main = sub:AddSection({ Title = "Profiles", Icon = "folder", Side = "Full" })
		if not FS.ok() then
			main:AddLabel("Config saving is not supported by your executor.")
			return
		end
		local name = main:AddTextbox({ Title = "Profile Name", Placeholder = "name", Flag = "_profile_name" })
		local list = main:AddDropdown({ Title = "Saved Profiles", Flag = "_profile_sel", Values = MX:ListConfigs(), Default = MX.LoadedConfig, Placeholder = "None" })
		local function refresh(select)
			list:Refresh(MX:ListConfigs())
			if select then list:Set(select, true) end
		end
		local function selected()
			local value = list:Get()
			if not value then MX:Warning("Profiles", "Select a profile first", 2) end
			return value
		end
		local function save(target)
			if MX:SaveConfig(target) then
				MX.LoadedConfig = target
				refresh(target)
				MX:Success("Profiles", "Saved " .. target, 2)
			else
				MX:Error("Profiles", "Could not save", 3)
			end
		end
		main:AddButton({ Title = "Create Profile", ButtonText = "Create", Callback = function()
			local typed = CleanName(name:Get())
			if typed == "" then MX:Warning("Profiles", "Type a profile name first", 2) return end
			save(MX:UniqueConfigName(typed))
		end })
		main:AddButton({ Title = "Save Profile", ButtonText = "Save", Callback = function()
			local target = selected()
			if target then save(target) end
		end })
		main:AddButton({ Title = "Load Profile", ButtonText = "Load", Callback = function()
			local target = selected()
			if not target then return end
			if MX:LoadConfig(target) then
				MX:Success("Profiles", "Loaded " .. target, 2)
			else
				MX:Error("Profiles", "Could not load", 3)
			end
		end })
		main:AddButton({ Title = "Set Startup Profile", ButtonText = "Set", Callback = function()
			local target = selected()
			if not target then return end
			MX:SetAutoLoad(target)
			MX:Success("Profiles", target .. " loads on startup", 2)
		end })
		main:AddButton({ Title = "Refresh Profiles", ButtonText = "Refresh", Callback = function() refresh() end })
		main:AddButton({ Title = "Delete Profile", ButtonText = "Delete", Danger = true, Hold = 1, Callback = function()
			local target = selected()
			if not target then return end
			MX:DeleteConfig(target)
			if MX.LoadedConfig == target then MX.LoadedConfig = nil end
			if MX:GetAutoLoad() == target then MX:SetAutoLoad(nil) end
			refresh()
			MX:Info("Profiles", "Deleted " .. target, 2)
		end })

		main:AddButton({ Title = "Export Config", ButtonText = "Copy", Callback = function()
			if Copy(MX:ExportConfig(list:Get())) then
				MX:Success("Profiles", "Config code copied", 2)
			else
				MX:Warning("Profiles", "Your executor has no clipboard", 3)
			end
		end })
		local code = main:AddTextbox({ Title = "Import Config Text", Placeholder = "paste code", Flag = "_import_code" })
		local importName = main:AddTextbox({ Title = "Import Name", Placeholder = "name", Flag = "_import_name" })
		main:AddButton({ Title = "Import Config", ButtonText = "Import", Callback = function()
			local made, err = MX:ImportConfig(code:Get(), importName:Get())
			if made then
				code:Set("", true)
				refresh(made)
				MX:Success("Profiles", "Imported " .. made, 2)
			else
				MX:Error("Profiles", err or "Invalid code", 3)
			end
		end })
		main:AddToggle({ Title = "Auto Load", Description = "Load the selected profile on startup", Flag = "_cfg_auto", NoPin = true, Default = MX:GetAutoLoad() ~= nil, FireDefault = false, Callback = function(v)
			if not v then MX:SetAutoLoad(nil) return end
			local target = list:Get() or MX.LoadedConfig
			if target then
				MX:SetAutoLoad(target)
			else
				MX:Warning("Profiles", "Select a profile first", 2)
			end
		end })
		main:AddToggle({ Title = "Auto Save", Description = "Save changes to the loaded profile", Flag = "_cfg_autosave", NoPin = true, Default = MX.AutoSave, FireDefault = false, Callback = function(v)
			if v and not MX.LoadedConfig then MX.LoadedConfig = list:Get() end
			MX:SetAutoSave(v)
		end })
		main:AddButton({ Title = "Reset to Defaults", ButtonText = "Reset", Danger = true, Hold = 1, Callback = function()
			MX:ResetOptions()
			MX:Info("Profiles", "Every option is back to default", 2)
		end })
		main:AddButton({ Title = "Turn Off All Toggles", ButtonText = "Turn Off", Callback = function()
			local n = 0
			for _, f in ipairs(MX.Features) do
				if f.Object.Type == "Toggle" and f.Object.Value then
					f.Object:Set(false)
					n += 1
				end
			end
			MX:Info("Profiles", n .. " toggles turned off", 2)
		end })
	end

	local function filterSummary()
		local filter = MX.Webhook.Filter
		local active = #filter.Categories + #filter.Rarities + #filter.Mutations > 0 or filter.MinWeight > 0 or filter.MinValue > 0
		return active and "Filter set - only matching items post." or "No filter set - every item posts."
	end

	local function buildWebhook(sub, o)
		local hook = MX.Webhook
		local main = sub:AddSection({ Title = "Webhook", Icon = "send", Side = "Left" })
		main:AddToggle({ Title = "Enable Webhook", Flag = "webhook_on", Callback = function(v) hook.Enabled = v end })
		main:AddTextbox({ Title = "Webhook URL", Placeholder = "https://", Flag = "webhook_url", Callback = function(t) hook.Url = t end })
		main:AddTextbox({ Title = "Discord User ID", Description = "Used to ping you", Placeholder = "numbers", Flag = "webhook_user", Numeric = true, Callback = function(t) hook.User = t end })
		main:AddToggle({ Title = "Mention @everyone", Flag = "webhook_everyone", Callback = function(v) hook.Everyone = v end })
		main:AddToggle({ Title = "Log Disconnect / Reconnect", Flag = "webhook_disconnect", Callback = function(v) hook.LogDisconnect = v end })
		main:AddButton({ Title = "Send Test Post", ButtonText = "Send", Callback = function()
			if MX:SendWebhook("Test", "Webhook is working", nil, true) then
				MX:Info("Webhook", "Sending test post", 2)
			else
				MX:Warning("Webhook", hook.Status, 3)
			end
		end })
		main:AddStatGrid({ Columns = 3, Interval = 0.5, Items = {
			{ Title = "Posted", Value = function() return hook.Posted end },
			{ Title = "Queued", Value = function() return #hook.Queue end },
			{ Title = "Last Post", Value = function() return hook.LastPost or "Never" end },
		} })
		local function report()
			return string.format("Status: %s\n%s\nLast post failed: %s", hook.Status, filterSummary(), hook.LastError or "none")
		end
		local text = main:AddLabel(report())
		task.spawn(function()
			local last
			while not MX.Dead do
				task.wait(0.5)
				local now = report()
				if last ~= now then
					last = now
					text:Set(now)
				end
			end
		end)
		for _, event in ipairs(o.Events or {}) do
			hook.Events[event] = true
			main:AddToggle({ Title = "Post " .. event, Flag = "webhook_post_" .. event:lower():gsub("%W", "_"), Default = true, FireDefault = false, Callback = function(v) hook.Events[event] = v end })
		end

		local filter = sub:AddSection({ Title = "Webhook Filter", Icon = "filter", Side = "Right" })
		local function list(title, key, values)
			if not values or #values == 0 then return end
			filter:AddDropdown({ Title = title, Flag = "webhook_" .. key:lower(), Multi = true, Values = values, Placeholder = "None", Callback = function(v) hook.Filter[key] = v end })
		end
		local rarities = o.Rarities
		if not rarities then
			rarities = {}
			for i, name in ipairs(MX.RarityOrder) do rarities[i] = name:sub(1, 1):upper() .. name:sub(2) end
		end
		list("Categories", "Categories", o.Categories)
		list("Rarities", "Rarities", rarities)
		list("Mutations", "Mutations", o.Mutations)
		filter:AddSlider({ Title = "Min KG", Flag = "webhook_min_weight", Min = 0, Max = o.WeightMax or 100, Default = 0, Suffix = " kg", ZeroText = "Off", Callback = function(v) hook.Filter.MinWeight = v end })
		filter:AddSlider({ Title = "Min Value", Flag = "webhook_min_value", Min = 0, Max = o.ValueMax or 1000, Default = 0, Suffix = o.ValueSuffix or "M", ZeroText = "Off", Callback = function(v) hook.Filter.MinValue = v * (o.ValueUnit or 1000000) end })
	end

	local function buildQuick(tab, sub)
		local Q = MX.Quick
		local main = sub:AddSection({ Title = "Quick Bars", Icon = "zap", Side = "Left" })
		main:AddToggle({ Title = "Show Quick Bars", Description = "Floating panels for pinned features", Flag = "quick_show", NoPin = true, Default = true, FireDefault = false, Callback = function(v)
			Q.Show = v
			Q:_Changed()
		end })
		main:AddToggle({ Title = "Keybinds", Description = "Use and show pinned keys", Flag = "quick_keys", NoPin = true, Default = true, FireDefault = false, Callback = function(v)
			Q.ShowKeys = v
			Q:_Changed()
		end })
		main:AddDropdown({ Title = "Visible Bars", Flag = "quick_visible", Multi = true, Values = { { Value = "1", Name = "Quick Bar 1" }, { Value = "2", Name = "Quick Bar 2" }, { Value = "3", Name = "Quick Bar 3" }, { Value = "4", Name = "Quick Bar 4" }, { Value = "5", Name = "Quick Bar 5" } }, Default = { "1", "2", "3", "4", "5" }, Callback = function(v)
			local visible = {}
			for _, n in ipairs(v) do visible[#visible + 1] = tonumber(n) end
			Q.Visible = visible
			Q:_Changed()
		end })
		main:AddSlider({ Title = "Bar Size", Flag = "quick_size", Min = 80, Max = 130, Increment = 5, Default = 100, Suffix = "%", Callback = function(v)
			Q.Size = v
			Q:_Changed()
		end })
		main:AddButton({ Title = "Reset Positions", ButtonText = "Reset", Callback = function() Q:ResetPositions() end })
		main:AddButton({ Title = "Reset Pins and Keys", ButtonText = "Reset", Danger = true, Hold = 1, Callback = function() Q:ResetAll() end })

		local pins = sub:AddSection({ Title = "Pins and Keybinds", Icon = "pin", Side = "Right" })
		local summary = pins:AddLabel("", "Accent")
		pins:AddDropdown({ Title = "Pin To", Values = { "Bar 1", "Bar 2", "Bar 3", "Bar 4", "Bar 5" }, Default = "Bar 1", Search = false, Callback = function(v) MX.PinBar = tonumber(v:match("%d")) end })
		local query = ""
		local render
		local find = pins:AddTextbox({ Title = "Find", Placeholder = "find an option", Flag = "_quick_find" })
		local segments = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30), LayoutOrder = pins:_Order() }, pins.Content)
		List(segments, 6, Enum.FillDirection.Horizontal)
		local onlyPinned = false
		local buttons = {}
		for i, text in ipairs({ "All", "Pinned" }) do
			local b, l, hit = SegmentButton(segments, text, i, UDim2.new(0.5, -3, 1, 0))
			buttons[i] = { box = b, label = l }
			Tap(hit, function()
				onlyPinned = i == 2
				render()
			end)
		end
		local holder = New("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AY, LayoutOrder = pins:_Order() }, pins.Content)
		List(holder, 4)
		function render()
			for i, b in ipairs(buttons) do
				local on = (i == 2) == onlyPinned
				b.box.BackgroundColor3 = on and Theme.Accent or Theme.Element
				b.label.TextColor3 = on and Theme.OnAccent or Theme.Text
			end
			local pinned, keys = Q:Counts()
			summary:Set(string.format("Pinned %d   Keys %d", pinned, keys))
			for _, c in ipairs(holder:GetChildren()) do
				if c:IsA("GuiObject") then c:Destroy() end
			end
			local order, group = 0, nil
			for _, f in ipairs(MX.Features) do
				local match = (query == "" or f.Key:lower():find(query, 1, true) ~= nil) and (not onlyPinned or Q.Pins[f.Key] ~= nil or Q.Keys[f.Key] ~= nil)
				if match then
					if f.Group ~= group then
						group = f.Group
						order += 1
						Lbl(holder, { Text = group:upper(), Size = UDim2.new(1, 0, 0, 18), TextSize = 10, FontFace = FONT.Bold, LayoutOrder = order, TextTruncate = Enum.TextTruncate.AtEnd }, "Sub")
					end
					order += 1
					local row = Box(holder, { Size = UDim2.new(1, 0, 0, 30), LayoutOrder = order }, "Element", 8)
					Lbl(row, { Text = f.Title, Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -116, 1, 0), TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd })
					local key = Box(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -64, 0.5, 0), Size = UDim2.fromOffset(44, 20) }, "Card", 6, "Border")
					Lbl(key, { Text = Q.Keys[f.Key] and KeyLabel(Q.Keys[f.Key]) or "Key", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 10, FontFace = FONT.Bold, TextTruncate = Enum.TextTruncate.AtEnd }, Q.Keys[f.Key] and "Accent" or "Sub")
					Tap(Hit(key, 3), function()
						if Q.Keys[f.Key] then Q:SetKey(f.Key, nil) else Q:Capture(f.Key) end
					end)
					local bar = Q.Pins[f.Key]
					local pin = Box(row, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.fromOffset(52, 20) }, bar and "Accent" or "Card", 6, "Border")
					Lbl(pin, { Text = bar and ("BAR " .. bar) or "+ PIN", Size = UDim2.fromScale(1, 1), TextXAlignment = CENTER, TextSize = 10, FontFace = FONT.Bold }, bar and "OnAccent" or "Text")
					Tap(Hit(pin, 3), function()
						if Q.Pins[f.Key] then Q:Unpin(f.Key) else Q:Pin(f.Key, MX.PinBar) end
					end)
				end
			end
			if order == 0 then
				Lbl(holder, { Text = "Nothing to show", Size = UDim2.new(1, 0, 0, 30), TextXAlignment = CENTER, TextSize = 12 }, "Sub")
			end
		end
		Conn(find.Input:GetPropertyChangedSignal("Text"), function()
			query = find.Input.Text:lower()
			render()
		end)
		Watch(holder, function() render() end)
		table.insert(Q.Listeners, function()
			if holder.Parent then render() end
		end)
		render()
	end

	function Window:AddSettingsTab(o)
		if self._settingsTab then return self._settingsTab end
		o = o or {}
		if o.AutoExecute then MX.LoaderCode = o.AutoExecute end
		self._miscName = o.Category or "System"
		self._miscHolder = self._miscHolder or self:AddCategory(self._miscName, 999000)
		local tab = self:AddTab({ Title = o.Title or "Settings", Icon = "settings", NoAutoSelect = true })
		tab.Btn.LayoutOrder = 1000000
		self._settingsTab = tab
		self._noPin = true
		local general = tab:AddSubTab({ Title = "General", Icon = "sliders-horizontal" })
		local profiles = tab:AddSubTab({ Title = "Profiles", Icon = "user" })
		local webhook = tab:AddSubTab({ Title = "Webhook", Icon = "send" })
		local quick = tab:AddSubTab({ Title = "Quick Bars", Icon = "zap" })
		tab.General, tab.Profiles, tab.Webhook, tab.QuickBars = general, profiles, webhook, quick
		buildGeneral(self, general, o)
		buildProfiles(self, profiles)
		buildWebhook(webhook, o.Webhook or {})
		buildQuick(tab, quick)
		self._noPin = false
		return tab
	end
end)()

;(function()
	local Lighting = game:GetService("Lighting")

	local function humanoid()
		local character = LocalPlayer.Character
		return character and character:FindFirstChildOfClass("Humanoid")
	end

	local function miscTab(win, title, icon, order)
		win._miscName = win._miscName or "System"
		win._miscHolder = win._miscHolder or win:AddCategory(win._miscName, 999000)
		local tab = win:AddTab({ Title = title, Icon = icon, NoAutoSelect = true })
		tab.Btn.LayoutOrder = order
		return tab
	end

	local function override(target, values)
		local original = {}
		for key in pairs(values) do original[key] = target[key] end
		for key, value in pairs(values) do target[key] = value end
		return function()
			for key, value in pairs(original) do target[key] = value end
		end
	end

	local function holder(getTarget, values)
		local conn, restore, current
		local function stop()
			if conn then conn:Disconnect() conn = nil end
			if restore then restore() end
			restore, current = nil, nil
		end
		local function step()
			local target = getTarget()
			if not target then return end
			if target ~= current then
				current = target
				restore = override(target, values())
				return
			end
			for key, value in pairs(values()) do target[key] = value end
		end
		local function set(v)
			if not v then stop() return end
			if conn then return end
			step()
			conn = Conn(RunService.Heartbeat, step)
		end
		MX.Cleanups = MX.Cleanups or {}
		MX.Cleanups[#MX.Cleanups + 1] = stop
		return set
	end

	function Window:AddPlayerTab(o)
		if self.PlayerTab then return self.PlayerTab end
		o = o or {}
		local tab = miscTab(self, o.Title or "Player", "user", 999001)
		self.PlayerTab = tab
		local move = tab:AddSubTab({ Title = "Move", Icon = "person-standing" })
		local speed = move:AddSection({ Title = "Speed", Icon = "gauge", Side = "Left" })
		local jump = move:AddSection({ Title = "Jump", Icon = "arrow-up", Side = "Right" })

		local walk = holder(humanoid, function() return { WalkSpeed = MX.Flags.walk_speed or 32 } end)
		speed:AddToggle({ Title = "Custom Walk Speed", Flag = "walk_on", Callback = walk })
		speed:AddSlider({ Title = "Walk Speed", Flag = "walk_speed", Min = 16, Max = 200, Default = 32 })

		local power = holder(humanoid, function() return { UseJumpPower = true, JumpPower = MX.Flags.jump_power or 80 } end)
		jump:AddToggle({ Title = "Custom Jump Power", Flag = "jump_on", Callback = power })
		jump:AddSlider({ Title = "Jump Power", Flag = "jump_power", Min = 50, Max = 250, Default = 80 })
		jump:AddToggle({ Title = "Infinite Jump", Flag = "infinite_jump" })
		Conn(UIS.JumpRequest, function()
			local target = MX.Flags.infinite_jump and humanoid()
			if target then target:ChangeState(Enum.HumanoidStateType.Jumping) end
		end)
		return tab
	end

	function Window:AddVisualsTab(o)
		if self.VisualsTab then return self.VisualsTab end
		o = o or {}
		local tab = miscTab(self, o.Title or "Visuals", "eye", 999002)
		self.VisualsTab = tab
		local display = tab:AddSubTab({ Title = "Display", Icon = "monitor" })
		local camera = display:AddSection({ Title = "Camera", Icon = "camera", Side = "Left" })
		local world = display:AddSection({ Title = "World", Icon = "sun", Side = "Right" })

		local fov = holder(function() return workspace.CurrentCamera end, function() return { FieldOfView = MX.Flags.fov_value or 90 } end)
		camera:AddToggle({ Title = "Custom Field Of View", Flag = "fov_on", Callback = fov })
		camera:AddSlider({ Title = "Field Of View", Flag = "fov_value", Min = 40, Max = 120, Default = 90 })

		local bright = holder(function() return Lighting end, function()
			return { Brightness = 2, ClockTime = 14, GlobalShadows = false, Ambient = Color3.fromRGB(180, 180, 180), OutdoorAmbient = Color3.fromRGB(180, 180, 180) }
		end)
		world:AddToggle({ Title = "Full Bright", Flag = "full_bright", Callback = bright })
		local fog = holder(function() return Lighting end, function() return { FogStart = 100000, FogEnd = 100000 } end)
		world:AddToggle({ Title = "No Fog", Flag = "no_fog", Callback = fog })
		return tab
	end
end)()

MX.WindowClass = Window
MX.ContainerClass = Container
return MX
