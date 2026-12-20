--[[
	NEURA X notification
	Type: LocalScript
	Put it in: StarterPlayer > StarterPlayerScripts  (shows once per join)

	Edit CONFIG below. You can also trigger it again from another LocalScript:
		shared.NeuraXNotify({ Title = "NEURA X", Tag = "INJECTED", Description = "Hello" })

	Performance: no per-frame code at all. Only three tweens run (drop in,
	timer line, slide out) and everything is destroyed when it closes.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

---------------------------------------------------------------------
-- CONFIG
---------------------------------------------------------------------
local CONFIG = {
	Title = "NEURA X",
	Tag = "INJECTED",
	Description = "Thanks for using Neura EXECUTOR! Download bootstrapper only from Czkhub.lol",
	Duration = 7, -- seconds on screen after it lands
	Right = 16, -- px from right edge
	Top = 20, -- px from top edge
}

---------------------------------------------------------------------
-- Style: flat, dark, hairline borders, one coral accent, one green line
---------------------------------------------------------------------
local WIDTH = 300
local CARD = Color3.fromRGB(17, 18, 20)
local HAIRLINE = Color3.fromRGB(38, 40, 45)
local CORAL = Color3.fromRGB(255, 107, 74)
local PINK = Color3.fromRGB(255, 95, 200)
local GREEN = Color3.fromRGB(52, 199, 110)
local TEXT = Color3.fromRGB(236, 237, 240)
local TEXT_DIM = Color3.fromRGB(140, 143, 152)

local FAMILY = "rbxasset://fonts/families/GothamSSm.json"
local FONT_LIGHT = Font.new(FAMILY, Enum.FontWeight.Light)
local FONT_REG = Font.new(FAMILY, Enum.FontWeight.Regular)
local FONT_MED = Font.new(FAMILY, Enum.FontWeight.Medium)

local function make(class, props, parent)
	local inst = Instance.new(class)
	for k, v in pairs(props) do
		inst[k] = v
	end
	inst.Parent = parent
	return inst
end

local current = nil

local function show(options)
	options = options or {}
	local cfg = {}
	for k, v in pairs(CONFIG) do
		if options[k] ~= nil then
			cfg[k] = options[k]
		else
			cfg[k] = v
		end
	end

	if current then
		current(true) -- one card at a time
	end

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	local gui = make("ScreenGui", {
		Name = "NeuraXNotify",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 999,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	}, playerGui)

	-- card: height sizes itself to the text, so nothing is measured in code
	local card = make("Frame", {
		Name = "Card",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -cfg.Right, 0, -240), -- starts above the screen
		Size = UDim2.fromOffset(WIDTH, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = CARD,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, gui)
	make("UICorner", { CornerRadius = UDim.new(0, 6) }, card)
	make("UIStroke", {
		Color = HAIRLINE,
		Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, card)
	make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }, card)

	local content = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, card)
	make("UIPadding", {
		PaddingTop = UDim.new(0, 16),
		PaddingBottom = UDim.new(0, 16),
		PaddingLeft = UDim.new(0, 16),
		PaddingRight = UDim.new(0, 16),
	}, content)
	make("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}, content)

	-- header: coral dot, title, small tag on the right
	local header = make("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 16),
		LayoutOrder = 1,
	}, content)

	-- living dot: ping ring + soft glow + blinking core, all shifting coral -> pink
	local function circle(size, transp)
		local f = make("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromOffset(6, 8),
			Size = UDim2.fromOffset(size, size),
			BackgroundColor3 = CORAL,
			BackgroundTransparency = transp,
			BorderSizePixel = 0,
		}, header)
		make("UICorner", { CornerRadius = UDim.new(1, 0) }, f)
		return f
	end
	local ping = circle(8, 0.4)
	local glow = circle(16, 0.75)
	local dot = circle(8, 0)

	local function loop(inst, seconds, style, goal, reverses)
		local tw = TweenService:Create(
			inst,
			TweenInfo.new(seconds, style, Enum.EasingDirection.InOut, -1, reverses),
			goal
		)
		tw:Play()
		return tw
	end
	local loops = {
		loop(ping, 1.3, Enum.EasingStyle.Quad, {
			Size = UDim2.fromOffset(26, 26),
			BackgroundTransparency = 1,
		}, false),
		loop(glow, 0.9, Enum.EasingStyle.Sine, {
			Size = UDim2.fromOffset(20, 20),
			BackgroundTransparency = 0.88,
		}, true),
		loop(dot, 0.45, Enum.EasingStyle.Sine, { BackgroundTransparency = 0.55 }, true),
		loop(dot, 1.4, Enum.EasingStyle.Sine, { BackgroundColor3 = PINK }, true),
		loop(glow, 1.4, Enum.EasingStyle.Sine, { BackgroundColor3 = PINK }, true),
		loop(ping, 1.4, Enum.EasingStyle.Sine, { BackgroundColor3 = PINK }, true),
	}

	make("TextLabel", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(20, 0),
		Size = UDim2.new(1, -116, 1, 0),
		Text = cfg.Title,
		FontFace = FONT_MED,
		TextSize = 13,
		TextColor3 = TEXT,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, header)

	make("TextLabel", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.fromScale(1, 0),
		Size = UDim2.new(0, 90, 1, 0),
		Text = cfg.Tag,
		FontFace = FONT_REG,
		TextSize = 10,
		TextColor3 = TEXT_DIM,
		TextXAlignment = Enum.TextXAlignment.Right,
	}, header)

	make("TextLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = cfg.Description,
		FontFace = FONT_LIGHT,
		TextSize = 12,
		LineHeight = 1.3,
		TextColor3 = TEXT_DIM,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		LayoutOrder = 2,
	}, content)

	-- green success line along the bottom (doubles as the timer)
	local track = make("Frame", {
		BackgroundColor3 = HAIRLINE,
		BorderSizePixel = 0,
		Size = UDim2.new(1, 0, 0, 2),
		LayoutOrder = 2,
	}, card)
	local fill = make("Frame", {
		BackgroundColor3 = GREEN,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
	}, track)

	---------------------------------------------------------------
	-- Motion: three tweens, nothing else
	---------------------------------------------------------------
	local closing = false

	local function close(instant)
		if closing then
			return
		end
		closing = true
		for _, tw in ipairs(loops) do
			tw:Cancel()
		end
		if current == close then
			current = nil
		end
		if instant == true then
			gui:Destroy()
			return
		end
		local out = TweenService:Create(
			card,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Position = UDim2.new(1, WIDTH + 40, 0, cfg.Top) }
		)
		out.Completed:Once(function()
			gui:Destroy()
		end)
		out:Play()
	end
	current = close

	local intro = TweenService:Create(
		card,
		TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
		{ Position = UDim2.new(1, -cfg.Right, 0, cfg.Top) }
	)
	local drain = TweenService:Create(
		fill,
		TweenInfo.new(cfg.Duration, Enum.EasingStyle.Linear),
		{ Size = UDim2.fromScale(0, 1) }
	)

	intro.Completed:Once(function()
		if not closing then
			drain:Play()
		end
	end)
	drain.Completed:Once(function(state)
		if state == Enum.PlaybackState.Completed then
			close()
		end
	end)

	intro:Play()
end

shared.NeuraXNotify = show
show()
