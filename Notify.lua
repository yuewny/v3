local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local env = (getgenv and getgenv()) or _G

if env.MXNotify and type(env.MXNotify.Destroy) == "function" then
	pcall(function() env.MXNotify:Destroy() end)
end

local Touch = UserInputService.TouchEnabled
local Mobile = Touch and not UserInputService.KeyboardEnabled
local C3 = Color3.fromRGB

local Notify = {
	Version = "4.1.0",
	Config = {
		Width = Mobile and 252 or 290,
		Position = "TopCenter",
		OffsetY = 6,
		Spacing = 6,
		MaxVisible = 3,
		Duration = 3,
		Radius = 10,
		HoverPause = true,
	},
	Theme = {
		Card = C3(28, 28, 32),
		Border = C3(72, 72, 82),
		Text = C3(245, 245, 248),
		Sub = C3(160, 160, 172),
		Info = C3(10, 132, 255),
		Success = C3(48, 209, 88),
		Warning = C3(255, 159, 10),
		Error = C3(255, 69, 58),
		OnAccent = C3(255, 255, 255),
	},
	Types = { Info = true, Success = true, Warning = true, Error = true },
	IconUrl = "https://raw.githubusercontent.com/yuewny/v3/main/icons/mono/",
	Icons = {
		Info = "info",
		Success = "circle-check",
		Warning = "triangle-alert",
		Error = "circle-x",
	},
}

local POSITIONS = {
	TopCenter = { x = 0.5, y = 0, offsetX = 0, side = 0 },
	TopLeft = { x = 0, y = 0, offsetX = 8, side = -1 },
	TopRight = { x = 1, y = 0, offsetX = -8, side = 1 },
	BottomLeft = { x = 0, y = 1, offsetX = 8, side = -1 },
	BottomRight = { x = 1, y = 1, offsetX = -8, side = 1 },
}

local Bindings = {}
local Painters = {}
local Active = {}
local Count = 0
local Dead = false

local function protect(gui)
	if gethui then
		local ok, h = pcall(gethui)
		if ok and h then
			gui.Parent = h
			return
		end
	end
	if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
	local ok = pcall(function() gui.Parent = CoreGui end)
	if not ok then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end
end

local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	if parent then o.Parent = parent end
	return o
end

local function bind(obj, prop, key)
	for i = #Bindings, 1, -1 do
		if not Bindings[i].o.Parent then table.remove(Bindings, i) end
	end
	obj[prop] = Notify.Theme[key]
	Bindings[#Bindings + 1] = { o = obj, p = prop, k = key }
end

local function tween(o, props, t, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t or 0.2, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local Gui = new("ScreenGui", {
	Name = "MXNotify",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 2147483000,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
pcall(function() Gui.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets end)
protect(Gui)

local Holder = new("Frame", {
	Name = "Holder",
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Size = UDim2.fromOffset(Notify.Config.Width, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
}, Gui)
local HolderList = new("UIListLayout", {
	Padding = UDim.new(0, Notify.Config.Spacing),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
	VerticalAlignment = Enum.VerticalAlignment.Top,
}, Holder)

local function place(position)
	local spot = POSITIONS[position]
	if not spot then return end
	Notify.Config.Position = position
	Holder.AnchorPoint = Vector2.new(spot.x, spot.y)
	Holder.Position = UDim2.new(spot.x, spot.offsetX, spot.y, spot.y == 1 and -Notify.Config.OffsetY or Notify.Config.OffsetY)
	HolderList.VerticalAlignment = spot.y == 1 and Enum.VerticalAlignment.Bottom or Enum.VerticalAlignment.Top
end

local function hiddenOffset()
	local spot = POSITIONS[Notify.Config.Position]
	if spot.side == 0 then return UDim2.fromOffset(0, -90) end
	return UDim2.fromOffset(spot.side * (Notify.Config.Width + 20), 0)
end

place(Notify.Config.Position)

local Cached = {}

local function fetch(url)
	if Cached[url] then return Cached[url] end
	if not (writefile and getcustomasset) then return nil end
	local ok, data = pcall(function() return game:HttpGet(url) end)
	if not ok or type(data) ~= "string" or data:sub(2, 4) ~= "PNG" then return nil end
	local path = "MXNotify_" .. url:match("([%w%-]+)%.png$") .. ".png"
	if not pcall(writefile, path, data) then return nil end
	local loaded, asset = pcall(getcustomasset, path)
	if loaded then Cached[url] = asset end
	return Cached[url]
end

function Notify.Renderer(label, source)
	if type(source) == "number" then
		label.Image = "rbxassetid://" .. source
	elseif type(source) == "string" and source:find("^https?://") then
		task.spawn(function()
			local asset = fetch(source)
			if asset and label.Parent then label.Image = asset end
		end)
	elseif type(source) == "string" then
		label.Image = source:match("^%d+$") and ("rbxassetid://" .. source) or source
	elseif typeof(source) == "Instance" then
		if source:IsA("Decal") then
			label.Image = source.Texture
		elseif source:IsA("ImageLabel") or source:IsA("ImageButton") then
			label.Image = source.Image
		end
	end
end

local function typeColor(kind)
	return Notify.Theme[kind] or Notify.Theme.Info
end

local function iconFor(icon, kind)
	if type(icon) == "number" then return "rbxassetid://" .. icon end
	local name = (type(icon) == "string" and icon ~= "") and icon or Notify.Icons[kind]
	if name:match("^[a-z][a-z0-9%-]*$") then return Notify.IconUrl .. name .. ".png" end
	return name
end

function Notify:Send(o)
	o = type(o) == "table" and o or { Title = tostring(o) }
	if Dead then return { Dismiss = function() end, Update = function() end } end
	Count += 1
	local cfg = self.Config
	local kind = self.Types[o.Type] and o.Type or "Info"
	local closed, hovering, holding = false, false, false
	local elapsed = 0
	local duration = tonumber(o.Duration)
	if duration == nil then duration = cfg.Duration end
	local timer, progress
	local accent = typeof(o.Color) == "Color3" and o.Color or nil
	local rich = o.Image ~= nil

	local function color()
		return accent or typeColor(kind)
	end

	local wrap = new("Frame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = Count,
	}, Holder)

	local card = new("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = hiddenOffset(),
		BorderSizePixel = 0,
	}, wrap)
	bind(card, "BackgroundColor3", "Card")
	new("UICorner", { CornerRadius = UDim.new(0, cfg.Radius) }, card)
	local stroke = new("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Transparency = 0.5 }, card)
	bind(stroke, "Color", "Border")

	local tap = new("TextButton", {
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
	}, card)

	local inner = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, card)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 8),
		PaddingBottom = UDim.new(0, 8),
		PaddingLeft = UDim.new(0, 8),
		PaddingRight = UDim.new(0, 10),
	}, inner)
	new("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, inner)

	local top = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, inner)

	local lead = rich and 56 or 22
	local badge = new("Frame", { Size = UDim2.fromOffset(lead, lead), BorderSizePixel = 0 }, top)
	new("UICorner", { CornerRadius = UDim.new(0, rich and 8 or 6) }, badge)
	local glyph = new("ImageLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = rich and UDim2.new(1, -4, 1, -4) or UDim2.fromOffset(14, 14),
		ScaleType = Enum.ScaleType.Fit,
	}, badge)
	if rich then
		bind(badge, "BackgroundColor3", "Card")
		bind(new("UIStroke", { Thickness = 1 }, badge), "Color", "Border")
		Notify.Renderer(glyph, o.Image)
	else
		badge.BackgroundColor3 = color()
		Notify.Renderer(glyph, iconFor(o.Icon, kind))
		bind(glyph, "ImageColor3", "OnAccent")
	end

	local textCol = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(lead + 8, 0),
		Size = UDim2.new(1, -(lead + 8), 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
	}, top)
	new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, textCol)

	local function line(parent, order, font, size, value, alignment)
		local label = new("TextLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, size + 3),
			Font = font,
			TextSize = size,
			TextXAlignment = alignment or Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Text = tostring(value or ""),
			Visible = value ~= nil and tostring(value) ~= "",
			LayoutOrder = order,
		}, parent)
		return label
	end

	local title = line(textCol, 1, Enum.Font.BuilderSansBold, 14, o.Title or kind)
	if accent then title.TextColor3 = accent else bind(title, "TextColor3", "Text") end
	local subtitle = line(textCol, 2, Enum.Font.BuilderSans, 13, o.Subtitle or o.Rarity)
	bind(subtitle, "TextColor3", "Sub")
	local content = line(textCol, 3, Enum.Font.BuilderSans, 13, o.Content)
	content.Size = UDim2.new(1, 0, 0, 0)
	content.AutomaticSize = Enum.AutomaticSize.Y
	content.TextWrapped = true
	content.TextYAlignment = Enum.TextYAlignment.Top
	bind(content, "TextColor3", "Sub")
	local value = line(textCol, 4, Enum.Font.BuilderSansBold, 13, o.Value)
	bind(value, "TextColor3", "Text")
	if not rich and not (subtitle.Visible or content.Visible or value.Visible) then title.Size = UDim2.new(1, 0, 0, 22) end

	local status, extra
	if rich then
		status = line(top, 0, Enum.Font.BuilderSans, 12, o.Status, Enum.TextXAlignment.Right)
		status.AnchorPoint = Vector2.new(1, 0)
		status.Position = UDim2.new(1, 0, 0, 19)
		status.Size = UDim2.fromOffset(84, 16)
		bind(status, "TextColor3", "Sub")
		extra = line(top, 0, Enum.Font.BuilderSansBold, 12, o.Extra, Enum.TextXAlignment.Right)
		extra.AnchorPoint = Vector2.new(1, 0)
		extra.Position = UDim2.new(1, 0, 0, 37)
		extra.Size = UDim2.fromOffset(84, 16)
		bind(extra, "TextColor3", "Sub")
	end

	local showProgress = o.Progress
	if showProgress == nil then showProgress = rich end
	if showProgress and duration > 0 then
		local track = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 2), LayoutOrder = 4 }, inner)
		progress = new("Frame", { BorderSizePixel = 0, BackgroundColor3 = color(), Size = UDim2.fromScale(1, 1) }, track)
	end

	local dismiss
	local primaryButtons = {}
	if type(o.Buttons) == "table" and #o.Buttons > 0 then
		local sep = new("Frame", { BorderSizePixel = 0, BackgroundTransparency = 0.55, Size = UDim2.new(1, 0, 0, 1), LayoutOrder = 2 }, inner)
		bind(sep, "BackgroundColor3", "Border")
		local row = new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, Touch and 28 or 24), LayoutOrder = 3 }, inner)
		local n = #o.Buttons
		for i, b in ipairs(o.Buttons) do
			local btn = new("TextButton", {
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Size = UDim2.new(1 / n, 0, 1, 0),
				Position = UDim2.new((i - 1) / n, 0, 0, 0),
				Font = b.Primary and Enum.Font.BuilderSansBold or Enum.Font.BuilderSansMedium,
				TextSize = 13,
				Text = tostring(b.Text or b.Title or "OK"),
				ZIndex = 3,
			}, row)
			if b.Primary then
				btn.TextColor3 = color()
				primaryButtons[#primaryButtons + 1] = btn
			else
				bind(btn, "TextColor3", "Text")
			end
			btn.Activated:Connect(function()
				if closed then return end
				dismiss()
				if b.Callback then task.spawn(b.Callback) end
			end)
		end
	end

	function dismiss()
		if closed then return end
		closed = true
		if timer then timer:Disconnect() end
		Painters[wrap] = nil
		for i, rec in ipairs(Active) do
			if rec.wrap == wrap then
				table.remove(Active, i)
				break
			end
		end
		tween(card, { Position = hiddenOffset() }, 0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
		task.delay(0.18, function()
			if not wrap.Parent then return end
			local h = wrap.AbsoluteSize.Y
			wrap.AutomaticSize = Enum.AutomaticSize.None
			wrap.ClipsDescendants = true
			wrap.Size = UDim2.new(1, 0, 0, h)
			tween(wrap, { Size = UDim2.new(1, 0, 0, 0) }, 0.14, Enum.EasingStyle.Quad)
			task.delay(0.16, function() wrap:Destroy() end)
		end)
	end

	Painters[wrap] = {
		dismiss = dismiss,
		remove = function()
			closed = true
			if timer then timer:Disconnect() end
			wrap:Destroy()
		end,
		paint = function()
			if not rich then badge.BackgroundColor3 = color() end
			if progress then progress.BackgroundColor3 = color() end
			for _, b in ipairs(primaryButtons) do b.TextColor3 = color() end
		end,
	}

	if cfg.HoverPause and not Touch then
		tap.MouseEnter:Connect(function() hovering = true end)
		tap.MouseLeave:Connect(function() hovering = false end)
	end

	local down, startPos
	tap.InputBegan:Connect(function(i)
		local t = i.UserInputType
		if closed or (t ~= Enum.UserInputType.Touch and t ~= Enum.UserInputType.MouseButton1) then return end
		down = i
		startPos = Vector2.new(i.Position.X, i.Position.Y)
		holding = true
	end)
	tap.InputEnded:Connect(function(i)
		if i ~= down and not (down and down.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseButton1) then return end
		local d = Vector2.new(i.Position.X, i.Position.Y) - startPos
		down = nil
		holding = false
		if closed then return end
		if d.Y < -14 then
			dismiss()
		elseif d.Magnitude < 8 then
			dismiss()
			if o.Callback then task.spawn(o.Callback) end
		end
	end)

	while #Active >= cfg.MaxVisible do
		local oldest = table.remove(Active, 1)
		local p = oldest and Painters[oldest.wrap]
		if p then p.dismiss() end
	end
	Active[#Active + 1] = { wrap = wrap }

	tween(card, { Position = UDim2.fromOffset(0, 0) }, 0.3, Enum.EasingStyle.Quint)

	if duration > 0 then
		timer = RunService.Heartbeat:Connect(function(dt)
			if closed or hovering or holding then return end
			elapsed += dt
			if progress then progress.Size = UDim2.fromScale(math.max(0, 1 - elapsed / duration), 1) end
			if elapsed >= duration then dismiss() end
		end)
	end

	local handle = { Dismiss = dismiss }
	function handle.Update(n)
		if closed or type(n) ~= "table" then return end
		if n.Type and Notify.Types[n.Type] then
			kind = n.Type
			if not rich then Notify.Renderer(glyph, iconFor(n.Icon, kind)) end
			Painters[wrap].paint()
		end
		if n.Image and rich then Notify.Renderer(glyph, n.Image) end
		for label, text in pairs({ [title] = n.Title, [subtitle] = n.Subtitle, [content] = n.Content, [value] = n.Value }) do
			label.Text = tostring(text)
			label.Visible = label.Text ~= ""
		end
		if not rich then title.Size = UDim2.new(1, 0, 0, (subtitle.Visible or content.Visible or value.Visible) and 17 or 22) end
		if rich then
			for label, text in pairs({ [status] = n.Status, [extra] = n.Extra }) do
				label.Text = tostring(text)
				label.Visible = label.Text ~= ""
			end
		end
	end
	return handle
end

for kind in pairs(Notify.Types) do
	Notify[kind] = function(self, title, content, duration)
		return self:Send({ Type = kind, Title = title, Content = content, Duration = duration })
	end
end

function Notify:SetTheme(t)
	if type(t) ~= "table" then return end
	for k, v in pairs(t) do
		if typeof(v) == "Color3" and self.Theme[k] ~= nil then self.Theme[k] = v end
	end
	local alive = {}
	for _, b in ipairs(Bindings) do
		if b.o and b.o.Parent then
			b.o[b.p] = self.Theme[b.k]
			alive[#alive + 1] = b
		end
	end
	Bindings = alive
	for _, p in pairs(Painters) do p.paint() end
end

function Notify:ActiveCount()
	return #Active
end

function Notify:SetPosition(position)
	place(position)
end

function Notify:ClearAll()
	for _, painter in pairs(Painters) do painter.remove() end
	table.clear(Active)
	table.clear(Painters)
end

function Notify:Destroy()
	Dead = true
	self:ClearAll()
	if Gui then Gui:Destroy() end
	if env.MXNotify == self then env.MXNotify = nil end
end

env.MXNotify = Notify

return Notify
