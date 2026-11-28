-- ============================================================
-- SPECTER UI LIBRARY | v3.0 FLAGSHIP EDITION
-- Custom Acrylic Glass, Rim-Lighting, Floating Popovers & Motion Engine
-- ============================================================
local SpecterLib = {}
SpecterLib.__index = SpecterLib

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

if getgenv().SpecterLibCleanup then
    pcall(getgenv().SpecterLibCleanup)
end

local Icons = {
    home = "rbxassetid://10723407389",
    info = "rbxassetid://10723415903",
    crosshair = "rbxassetid://10709818534",
    eye = "rbxassetid://10723346959",
    settings = "rbxassetid://10734950309",
    shield = "rbxassetid://10734951847",
    sword = "rbxassetid://10734975486",
    user = "rbxassetid://10747373176",
    sliders = "rbxassetid://10734963400",
    bell = "rbxassetid://10709775704",
    zap = "rbxassetid://10747384394",
    palette = "rbxassetid://10734910430",
    search = "rbxassetid://10734943674",
    sparkles = "rbxassetid://10734966248"
}

local function GetIcon(name)
    if not name then return "" end
    if string.find(name, "rbxassetid://") or string.find(name, "rbxthumb://") then
        return name
    end
    return Icons[string.lower(name)] or ""
end

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function SetFont(inst, family, weight, fallback)
    local ok = pcall(function()
        inst.FontFace = Font.new("rbxasset://fonts/families/" .. family .. ".json", weight or Enum.FontWeight.Medium, Enum.FontStyle.Normal)
    end)
    if not ok then
        inst.Font = fallback or Enum.Font.GothamMedium
    end
end

local function Tween(inst, duration, props, style, dir)
    local tw = TweenService:Create(
        inst,
        TweenInfo.new(duration, style or Enum.EasingStyle.Exponential, dir or Enum.EasingDirection.Out),
        props
    )
    tw:Play()
    return tw
end

-- ขอบวิ่งเรืองแสง Cyber-Cyan
local function ApplySnakeBorder(uiStroke, baseColor, speed)
    local h, s, v = baseColor:ToHSV()
    local darkColor = Color3.fromHSV(h, s, v * 0.16)
    local brightColor = Color3.fromRGB(235, 250, 255)

    local gradient = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, darkColor),
            ColorSequenceKeypoint.new(0.36, darkColor),
            ColorSequenceKeypoint.new(0.47, baseColor),
            ColorSequenceKeypoint.new(0.5, brightColor),
            ColorSequenceKeypoint.new(0.53, baseColor),
            ColorSequenceKeypoint.new(0.64, darkColor),
            ColorSequenceKeypoint.new(1, darkColor)
        }),
        Parent = uiStroke
    })

    local tween = TweenService:Create(
        gradient,
        TweenInfo.new(speed or 3.8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
        { Rotation = 360 }
    )
    tween:Play()
    return tween
end

-- เส้นแสงขอบบน (Rim Light) หลอกตาให้การ์ดดูนูนมีมิติกระจก
local function ApplyRimStroke(parent, thickness, topColor, bottomColor)
    local stroke = Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent
    })
    Create("UIGradient", {
        Rotation = 90,
        Color = ColorSequence.new(
            topColor or Color3.fromRGB(72, 108, 155),
            bottomColor or Color3.fromRGB(22, 28, 42)
        ),
        Transparency = NumberSequence.new(0.25, 0.55),
        Parent = stroke
    })
    return stroke
end

SpecterLib.Theme = {
    Background = Color3.fromRGB(8, 10, 15),
    BackgroundDeep = Color3.fromRGB(6, 8, 12),
    Sidebar = Color3.fromRGB(7, 9, 14),
    Topbar = Color3.fromRGB(10, 13, 19),
    Section = Color3.fromRGB(13, 16, 24),
    Element = Color3.fromRGB(18, 22, 33),
    ElementHover = Color3.fromRGB(24, 30, 44),
    Popover = Color3.fromRGB(15, 19, 29),
    Border = Color3.fromRGB(28, 37, 56),
    Accent = Color3.fromRGB(0, 174, 255),
    AccentGlow = Color3.fromRGB(85, 215, 255),
    Text = Color3.fromRGB(244, 247, 252),
    TextSub = Color3.fromRGB(132, 143, 165),
    TextMuted = Color3.fromRGB(92, 102, 122),
    Success = Color3.fromRGB(42, 205, 122),
    Warning = Color3.fromRGB(245, 175, 52),
    Error = Color3.fromRGB(228, 68, 74)
}

function SpecterLib:CreateWindow(options)
    options = options or {}
    local Title = options.Title or "Specter Hub"
    local SubTitle = options.SubTitle or "v3.0"
    local Logo = options.Logo or "rbxthumb://type=Asset&id=134948262267804&w=420&h=420"
    local Size = options.Size or UDim2.fromOffset(660, 470)
    local ToggleKey = options.MinimizeKey or Enum.KeyCode.K

    local KeyCfg = options.KeySystem or {}
    local LoadCfg = options.Loading or {}
    local WatermarkCfg = options.Watermark or {}

    local targetParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    if targetParent:FindFirstChild("SpecterLib_UI") then
        targetParent.SpecterLib_UI:Destroy()
    end

    local Connections = {}
    local ActiveTweens = {}
    local SearchableItems = {}
    local ActivePopoverClose = nil

    local function Track(conn)
        table.insert(Connections, conn)
        return conn
    end
    local function TrackTween(tw)
        table.insert(ActiveTweens, tw)
        return tw
    end
    local function CloseActivePopover()
        if ActivePopoverClose then
            local fn = ActivePopoverClose
            ActivePopoverClose = nil
            pcall(fn)
        end
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "SpecterLib_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 100,
        Parent = targetParent
    })

    -- ========================================================
    -- FLOATING POPOVER OVERLAY (สำหรับ Dropdown / ColorPicker ลอยทับ)
    -- ========================================================
    local OverlayLayer = Create("Frame", {
        Name = "OverlayLayer",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 300,
        Parent = ScreenGui
    })

    local OverlayDismiss = Create("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        Visible = false,
        ZIndex = 300,
        Parent = OverlayLayer
    })
    OverlayDismiss.MouseButton1Click:Connect(CloseActivePopover)

    -- ========================================================
    -- FLOATING PILL WATERMARK HUD (มุมซ้ายบน)
    -- ========================================================
    local WatermarkFrame = Create("Frame", {
        Name = "Watermark",
        Size = UDim2.fromOffset(320, 32),
        Position = UDim2.new(0, 16, 0, 14),
        BackgroundColor3 = self.Theme.Topbar,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 50,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = WatermarkFrame })
    local WmStroke = Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1.2,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = WatermarkFrame
    })
    TrackTween(ApplySnakeBorder(WmStroke, self.Theme.Accent, 4.5))

    Create("ImageLabel", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.new(0, 10, 0.5, -9),
        BackgroundTransparency = 1,
        Image = Logo,
        ZIndex = 51,
        Parent = WatermarkFrame
    })

    local WmLabel = Create("TextLabel", {
        Size = UDim2.new(1, -38, 1, 0),
        Position = UDim2.new(0, 34, 0, 0),
        BackgroundTransparency = 1,
        RichText = true,
        Text = string.upper(Title),
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 51,
        Parent = WatermarkFrame
    })
    SetFont(WmLabel, "RobotoMono", Enum.FontWeight.Medium, Enum.Font.Code)

    local wmBaseText = WatermarkCfg.Text or (string.upper(Title) .. " • " .. SubTitle)
    local wmEnabled = WatermarkCfg.Enabled == true
    local wmTimer, wmFrames = 0, 0
    Track(RunService.RenderStepped:Connect(function(dt)
        if not WatermarkFrame.Visible then return end
        wmFrames = wmFrames + 1
        wmTimer = wmTimer + dt
        if wmTimer >= 0.75 then
            local fps = math.floor(wmFrames / wmTimer)
            local ping = 0
            pcall(function()
                ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())
            end)
            WmLabel.Text = string.format('<b>%s</b>  <font color="#00AEFF">|</font>  %d FPS  <font color="#00AEFF">|</font>  %d ms', wmBaseText, fps, ping)
            WatermarkFrame.Size = UDim2.fromOffset(math.max(250, WmLabel.TextBounds.X + 48), 32)
            wmFrames = 0
            wmTimer = 0
        end
    end))

    -- ========================================================
    -- MAIN WINDOW SHELL (ACRYLIC GLASS + TEXTURE + GLOW)
    -- ========================================================
    local hasGate = (KeyCfg.Enabled == true) or (LoadCfg.Enabled == true)

    local Wrapper = Create("Frame", {
        Name = "Wrapper",
        Size = Size,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Visible = not hasGate,
        Parent = ScreenGui
    })

    local UIScale = Create("UIScale", { Scale = hasGate and 0.92 or 1, Parent = Wrapper })

    -- Deep Ambient Drop Shadow
    Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 64, 1, 64),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.22,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        ZIndex = 0,
        Parent = Wrapper
    })

    local Main = Create("Frame", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Theme.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Wrapper
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = Main })

    -- Micro-Grain / Noise Surface Texture (ทำให้ผิวไม่แบน)
    Create("ImageLabel", {
        Name = "NoiseTexture",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Image = "rbxassetid://9968344227",
        ImageTransparency = 0.965,
        ScaleType = Enum.ScaleType.Tile,
        TileSize = UDim2.fromOffset(128, 128),
        ZIndex = 1,
        Parent = Main
    })

    -- Ambient Top-Left Cyber Glow
    Create("ImageLabel", {
        Name = "AmbientGlow",
        Size = UDim2.fromOffset(340, 260),
        Position = UDim2.new(0, -80, 0, -90),
        BackgroundTransparency = 1,
        Image = "rbxassetid://5028857084",
        ImageColor3 = self.Theme.Accent,
        ImageTransparency = 0.88,
        ZIndex = 1,
        Parent = Main
    })

    local MainStroke = Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Main
    })
    TrackTween(ApplySnakeBorder(MainStroke, self.Theme.Accent, 4.2))

    -- ========================================================
    -- TOPBAR + LIVE SEARCH
    -- ========================================================
    local Topbar = Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 50),
        BackgroundColor3 = self.Theme.Topbar,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Main
    })

    local TopLine = Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = Topbar
    })
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.88),
            NumberSequenceKeypoint.new(0.2, 0.2),
            NumberSequenceKeypoint.new(0.8, 0.2),
            NumberSequenceKeypoint.new(1, 0.88)
        }),
        Parent = TopLine
    })

    -- Logo Badge
    local LogoHolder = Create("Frame", {
        Size = UDim2.fromOffset(30, 30),
        Position = UDim2.new(0, 14, 0.5, -15),
        BackgroundColor3 = self.Theme.Element,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = LogoHolder })
    ApplyRimStroke(LogoHolder, 1)

    Create("ImageLabel", {
        Size = UDim2.fromOffset(22, 22),
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Image = Logo,
        ZIndex = 7,
        Parent = LogoHolder
    })

    local TitleLabel = Create("TextLabel", {
        Size = UDim2.new(0, 230, 0, 18),
        Position = UDim2.new(0, 52, 0, 9),
        BackgroundTransparency = 1,
        RichText = true,
        Text = string.format('<b>%s</b>', string.upper(Title)),
        TextColor3 = self.Theme.Text,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = Topbar
    })
    SetFont(TitleLabel, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    local SubLabel = Create("TextLabel", {
        Size = UDim2.new(0, 230, 0, 14),
        Position = UDim2.new(0, 52, 0, 26),
        BackgroundTransparency = 1,
        Text = SubTitle .. "  •  FLAGSHIP EDITION",
        TextColor3 = self.Theme.Accent,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = Topbar
    })
    SetFont(SubLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

    -- Live Search Box
    local SearchFrame = Create("Frame", {
        Size = UDim2.fromOffset(175, 28),
        Position = UDim2.new(1, -252, 0.5, -14),
        BackgroundColor3 = self.Theme.BackgroundDeep,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = SearchFrame })
    local SearchStroke = ApplyRimStroke(SearchFrame, 1)

    Create("ImageLabel", {
        Size = UDim2.fromOffset(13, 13),
        Position = UDim2.new(0, 9, 0.5, -6.5),
        BackgroundTransparency = 1,
        Image = GetIcon("search"),
        ImageColor3 = self.Theme.TextMuted,
        ZIndex = 7,
        Parent = SearchFrame
    })

    local SearchBox = Create("TextBox", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.new(0, 26, 0, 0),
        BackgroundTransparency = 1,
        PlaceholderText = "Search features...",
        PlaceholderColor3 = self.Theme.TextMuted,
        Text = "",
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 7,
        Parent = SearchFrame
    })
    SetFont(SearchBox, "BuilderSans", Enum.FontWeight.Medium, Enum.Font.Gotham)

    SearchBox.Focused:Connect(function()
        Tween(SearchStroke, 0.2, { Color = self.Theme.Accent })
    end)
    SearchBox.FocusLost:Connect(function()
        Tween(SearchStroke, 0.2, { Color = Color3.fromRGB(255, 255, 255) })
    end)

    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local query = string.lower(SearchBox.Text)
        for _, item in ipairs(SearchableItems) do
            if query == "" then
                item.Instance.Visible = true
            else
                local matchTitle = string.find(item.Title, query, 1, true)
                local matchDesc = string.find(item.Desc, query, 1, true)
                item.Instance.Visible = (matchTitle ~= nil) or (matchDesc ~= nil)
            end
        end
    end)

    -- Window Control Buttons
    local MinBtn = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -68, 0.5, -14),
        BackgroundColor3 = self.Theme.Element,
        Text = "—",
        TextColor3 = self.Theme.TextSub,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = MinBtn })
    SetFont(MinBtn, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    local CloseBtn = Create("TextButton", {
        Size = UDim2.fromOffset(28, 28),
        Position = UDim2.new(1, -34, 0.5, -14),
        BackgroundColor3 = self.Theme.Element,
        Text = "✕",
        TextColor3 = self.Theme.TextSub,
        TextSize = 12,
        AutoButtonColor = false,
        ZIndex = 6,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = CloseBtn })
    SetFont(CloseBtn, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    MinBtn.MouseEnter:Connect(function() Tween(MinBtn, 0.15, { BackgroundColor3 = self.Theme.ElementHover, TextColor3 = self.Theme.Text }) end)
    MinBtn.MouseLeave:Connect(function() Tween(MinBtn, 0.15, { BackgroundColor3 = self.Theme.Element, TextColor3 = self.Theme.TextSub }) end)
    CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, 0.15, { BackgroundColor3 = self.Theme.Error, TextColor3 = Color3.fromRGB(255, 255, 255) }) end)
    CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, 0.15, { BackgroundColor3 = self.Theme.Element, TextColor3 = self.Theme.TextSub }) end)

    -- ========================================================
    -- SIDEBAR + SLIDING LASER INDICATOR + USER PROFILE
    -- ========================================================
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 172, 1, -50),
        Position = UDim2.new(0, 0, 0, 50),
        BackgroundColor3 = self.Theme.Sidebar,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 4,
        Parent = Main
    })
    Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = self.Theme.Border,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Sidebar
    })

    local NavHeader = Create("TextLabel", {
        Size = UDim2.new(1, -24, 0, 16),
        Position = UDim2.new(0, 14, 0, 10),
        BackgroundTransparency = 1,
        Text = "NAVIGATION",
        TextColor3 = self.Theme.TextMuted,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 5,
        Parent = Sidebar
    })
    SetFont(NavHeader, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    local TabArea = Create("Frame", {
        Size = UDim2.new(1, -16, 1, -96),
        Position = UDim2.new(0, 8, 0, 28),
        BackgroundTransparency = 1,
        ZIndex = 5,
        Parent = Sidebar
    })

    -- Sliding Active Pill Indicator
    local SlidingPill = Create("Frame", {
        Name = "SlidingPill",
        Size = UDim2.new(1, 0, 0, 36),
        Position = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = self.Theme.Element,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 5,
        Parent = TabArea
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = SlidingPill })
    ApplyRimStroke(SlidingPill, 1, Color3.fromRGB(0, 174, 255), Color3.fromRGB(28, 37, 56))

    local PillGlow = Create("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = SlidingPill
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = PillGlow })
    Create("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.78),
            NumberSequenceKeypoint.new(1, 0.98)
        }),
        Parent = PillGlow
    })

    local PillBar = Create("Frame", {
        Size = UDim2.new(0, 3, 0, 18),
        Position = UDim2.new(0, 0, 0.5, -9),
        BackgroundColor3 = self.Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 6,
        Parent = SlidingPill
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = PillBar })

    local TabHolder = Create("ScrollingFrame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 6,
        Parent = TabArea
    })
    Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = TabHolder })

    -- Profile Card
    local UserCard = Create("Frame", {
        Name = "UserCard",
        Size = UDim2.new(1, -16, 0, 52),
        Position = UDim2.new(0, 8, 1, -60),
        BackgroundColor3 = self.Theme.Element,
        BackgroundTransparency = 0.15,
        BorderSizePixel = 0,
        ZIndex = 5,
        Parent = Sidebar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 9), Parent = UserCard })
    ApplyRimStroke(UserCard, 1)

    local Avatar = Create("ImageLabel", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.new(0, 9, 0.5, -17),
        BackgroundColor3 = self.Theme.BackgroundDeep,
        Image = "",
        ZIndex = 6,
        Parent = UserCard
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Avatar })
    Create("UIStroke", { Color = self.Theme.Accent, Thickness = 1.3, Parent = Avatar })

    local StatusDot = Create("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new(0, 35, 0.5, 9),
        BackgroundColor3 = self.Theme.Success,
        BorderSizePixel = 0,
        ZIndex = 7,
        Parent = UserCard
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatusDot })
    Create("UIStroke", { Color = self.Theme.Element, Thickness = 1.5, Parent = StatusDot })

    task.spawn(function()
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and thumb then Avatar.Image = thumb end
    end)

    local UserNameLbl = Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 16),
        Position = UDim2.new(0, 50, 0, 10),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = self.Theme.Text,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 6,
        Parent = UserCard
    })
    SetFont(UserNameLbl, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    local UserRoleLbl = Create("TextLabel", {
        Size = UDim2.new(1, -54, 0, 14),
        Position = UDim2.new(0, 50, 0, 26),
        BackgroundTransparency = 1,
        Text = "PREMIUM ACCESS",
        TextColor3 = self.Theme.Accent,
        TextSize = 9,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 6,
        Parent = UserCard
    })
    SetFont(UserRoleLbl, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

    local Container = Create("Frame", {
        Name = "Container",
        Size = UDim2.new(1, -172, 1, -50),
        Position = UDim2.new(0, 172, 0, 50),
        BackgroundTransparency = 1,
        ZIndex = 4,
        Parent = Main
    })

    -- ========================================================
    -- NOTIFICATIONS (GLASS TOASTS)
    -- ========================================================
    local NotifyHolder = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 285, 1, -30),
        Position = UDim2.new(1, -300, 0, 15),
        BackgroundTransparency = 1,
        ZIndex = 400,
        Parent = ScreenGui
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder
    })

    -- Dragging Window
    local dragging, dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            CloseActivePopover()
            dragging = true
            dragStart = input.Position
            startPos = Wrapper.Position
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Wrapper.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    -- ========================================================
    -- WINDOW API
    -- ========================================================
    local Window = {
        Tabs = {},
        MinimizeKey = ToggleKey,
        Visible = not hasGate
    }

    function Window:SetWatermark(text)
        wmBaseText = text
    end

    function Window:ToggleWatermark(state)
        wmEnabled = state
        WatermarkFrame.Visible = state
    end

    function Window:Notify(nOptions)
        nOptions = nOptions or {}
        local NTitle = nOptions.Title or "Specter Hub"
        local NContent = nOptions.Content or ""
        local Duration = nOptions.Duration or 3.5
        local NType = string.lower(nOptions.Type or "info")

        local typeColors = {
            info = SpecterLib.Theme.Accent,
            success = SpecterLib.Theme.Success,
            warning = SpecterLib.Theme.Warning,
            error = SpecterLib.Theme.Error
        }
        local accentCol = typeColors[NType] or SpecterLib.Theme.Accent

        local Card = Create("CanvasGroup", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = SpecterLib.Theme.Section,
            BackgroundTransparency = 0.06,
            GroupTransparency = 1,
            BorderSizePixel = 0,
            Parent = NotifyHolder
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 9), Parent = Card })
        Create("UIStroke", { Color = accentCol, Thickness = 1.2, Transparency = 0.25, Parent = Card })

        local Body = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = Card
        })
        Create("UIPadding", { PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 13), PaddingRight = UDim.new(0, 13), Parent = Body })
        Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Body })

        local TLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = NTitle,
            TextColor3 = accentCol,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            Parent = Body
        })
        SetFont(TLabel, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

        local CLabel = Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = NContent,
            TextColor3 = SpecterLib.Theme.Text,
            TextSize = 11,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            Parent = Body
        })
        SetFont(CLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)

        local TimerBar = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 1, -2),
            BackgroundColor3 = accentCol,
            BorderSizePixel = 0,
            Parent = Card
        })

        Tween(Card, 0.25, { GroupTransparency = 0 })
        Tween(TimerBar, Duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

        task.delay(Duration, function()
            if Card and Card.Parent then
                Tween(Card, 0.25, { GroupTransparency = 1 })
                task.wait(0.26)
                if Card then Card:Destroy() end
            end
        end)
    end

    function Window:Toggle()
        CloseActivePopover()
        self.Visible = not self.Visible
        if self.Visible then
            Wrapper.Visible = true
            Tween(UIScale, 0.28, { Scale = 1 }, Enum.EasingStyle.Back)
        else
            local tw = Tween(UIScale, 0.18, { Scale = 0.92 })
            tw.Completed:Connect(function()
                if not self.Visible then Wrapper.Visible = false end
            end)
        end
    end

    function Window:Destroy()
        CloseActivePopover()
        for _, tw in ipairs(ActiveTweens) do
            pcall(function() tw:Cancel() end)
        end
        for _, c in ipairs(Connections) do
            pcall(function() c:Disconnect() end)
        end
        if ScreenGui then ScreenGui:Destroy() end
    end

    getgenv().SpecterLibCleanup = function()
        Window:Destroy()
    end

    MinBtn.MouseButton1Click:Connect(function() Window:Toggle() end)
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    Track(UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Window.MinimizeKey then
            Window:Toggle()
        end
    end))

    -- ========================================================
    -- BUILT-IN FLAGSHIP LOADING & KEY GATE
    -- ========================================================
    local function RevealMainWindow()
        Wrapper.Visible = true
        Window.Visible = true
        WatermarkFrame.Visible = wmEnabled
        Tween(UIScale, 0.32, { Scale = 1 }, Enum.EasingStyle.Back)
    end

    if hasGate then
        task.spawn(function()
            local GateWrap = Create("Frame", {
                Size = UDim2.fromOffset(400, 210),
                Position = UDim2.fromScale(0.5, 0.5),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ZIndex = 200,
                Parent = ScreenGui
            })

            Create("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, 56, 1, 56),
                BackgroundTransparency = 1,
                Image = "rbxassetid://6014261993",
                ImageColor3 = Color3.fromRGB(0, 0, 0),
                ImageTransparency = 0.2,
                ScaleType = Enum.ScaleType.Slice,
                SliceCenter = Rect.new(49, 49, 450, 450),
                ZIndex = 199,
                Parent = GateWrap
            })

            local GateCard = Create("Frame", {
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = self.Theme.Background,
                BackgroundTransparency = 0.04,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                ZIndex = 200,
                Parent = GateWrap
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 12), Parent = GateCard })

            Create("ImageLabel", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,
                Image = "rbxassetid://9968344227",
                ImageTransparency = 0.965,
                ScaleType = Enum.ScaleType.Tile,
                TileSize = UDim2.fromOffset(128, 128),
                ZIndex = 201,
                Parent = GateCard
            })

            local GateStroke = Create("UIStroke", {
                Color = Color3.fromRGB(255, 255, 255),
                Thickness = 1.6,
                ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
                Parent = GateCard
            })
            local gateTween = TrackTween(ApplySnakeBorder(GateStroke, self.Theme.Accent, 3.0))

            Create("ImageLabel", {
                Size = UDim2.fromOffset(28, 28),
                Position = UDim2.new(0, 20, 0, 18),
                BackgroundTransparency = 1,
                Image = Logo,
                ZIndex = 202,
                Parent = GateCard
            })

            local GateTitle = Create("TextLabel", {
                Size = UDim2.new(1, -96, 0, 20),
                Position = UDim2.new(0, 56, 0, 16),
                BackgroundTransparency = 1,
                RichText = true,
                Text = string.format('<b>%s</b>  <font color="#00AEFF">|  %s</font>', string.upper(Title), SubTitle),
                TextColor3 = self.Theme.Text,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 202,
                Parent = GateCard
            })
            SetFont(GateTitle, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

            local GateSub = Create("TextLabel", {
                Size = UDim2.new(1, -96, 0, 14),
                Position = UDim2.new(0, 56, 0, 34),
                BackgroundTransparency = 1,
                Text = "SECURITY & INITIALIZATION GATE",
                TextColor3 = self.Theme.TextMuted,
                TextSize = 9,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 202,
                Parent = GateCard
            })
            SetFont(GateSub, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

            local GateClose = Create("TextButton", {
                Size = UDim2.fromOffset(26, 26),
                Position = UDim2.new(1, -42, 0, 18),
                BackgroundColor3 = self.Theme.Element,
                Text = "✕",
                TextColor3 = self.Theme.TextSub,
                TextSize = 12,
                ZIndex = 202,
                Parent = GateCard
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 7), Parent = GateClose })
            GateClose.MouseButton1Click:Connect(function() Window:Destroy() end)

            local GateStatus = Create("TextLabel", {
                Size = UDim2.new(1, -40, 0, 18),
                Position = UDim2.new(0, 20, 0, 62),
                BackgroundTransparency = 1,
                Text = LoadCfg.Title or "Initializing Specter Core...",
                TextColor3 = self.Theme.TextSub,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 202,
                Parent = GateCard
            })
            SetFont(GateStatus, "BuilderSans", Enum.FontWeight.Medium, Enum.Font.GothamMedium)

            local LoadBarBg = Create("Frame", {
                Size = UDim2.new(1, -40, 0, 6),
                Position = UDim2.new(0, 20, 0, 92),
                BackgroundColor3 = self.Theme.Element,
                BorderSizePixel = 0,
                ZIndex = 202,
                Parent = GateCard
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = LoadBarBg })

            local LoadBarFill = Create("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 203,
                Parent = LoadBarBg
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = LoadBarFill })
            Create("UIGradient", {
                Color = ColorSequence.new(self.Theme.Accent, self.Theme.AccentGlow),
                Parent = LoadBarFill
            })

            local loadDur = (LoadCfg.Enabled ~= false) and (LoadCfg.Duration or 1.2) or 0.1
            Tween(LoadBarFill, loadDur, { Size = UDim2.new(1, 0, 1, 0) })
            task.wait(loadDur + 0.08)

            if not GateWrap or not GateWrap.Parent then return end

            if KeyCfg.Enabled then
                LoadBarBg.Visible = false
                GateStatus.Text = KeyCfg.Note or "Enter your license key to unlock"

                local KeyInput = Create("TextBox", {
                    Size = UDim2.new(1, -40, 0, 40),
                    Position = UDim2.new(0, 20, 0, 90),
                    BackgroundColor3 = self.Theme.Element,
                    PlaceholderText = "Paste access key here...",
                    PlaceholderColor3 = self.Theme.TextMuted,
                    Text = "",
                    TextColor3 = self.Theme.Text,
                    TextSize = 12,
                    ClearTextOnFocus = false,
                    ZIndex = 202,
                    Parent = GateCard
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = KeyInput })
                SetFont(KeyInput, "RobotoMono", Enum.FontWeight.Medium, Enum.Font.Code)
                local InputStroke = ApplyRimStroke(KeyInput, 1)

                local VerifyBtn = Create("TextButton", {
                    Size = UDim2.new(0.62, -23, 0, 38),
                    Position = UDim2.new(0, 20, 0, 144),
                    BackgroundColor3 = self.Theme.Accent,
                    Text = "Authenticate",
                    TextColor3 = Color3.fromRGB(255, 255, 255),
                    TextSize = 12,
                    ZIndex = 202,
                    Parent = GateCard
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = VerifyBtn })
                SetFont(VerifyBtn, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

                local CopyBtn = Create("TextButton", {
                    Size = UDim2.new(0.38, -23, 0, 38),
                    Position = UDim2.new(0.62, 3, 0, 144),
                    BackgroundColor3 = self.Theme.Element,
                    Text = KeyCfg.CopyText or "Get Key",
                    TextColor3 = self.Theme.Text,
                    TextSize = 12,
                    ZIndex = 202,
                    Parent = GateCard
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = CopyBtn })
                SetFont(CopyBtn, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)
                ApplyRimStroke(CopyBtn, 1)

                local validLookup = {}
                for _, k in ipairs(KeyCfg.Keys or { "SPECTERHUB" }) do
                    validLookup[tostring(k)] = true
                end

                CopyBtn.MouseButton1Click:Connect(function()
                    local clipVal = KeyCfg.KeyUrl or (KeyCfg.Keys and KeyCfg.Keys[1]) or "SPECTERHUB"
                    if setclipboard then
                        setclipboard(tostring(clipVal))
                        GateStatus.Text = "Key copied to clipboard!"
                        GateStatus.TextColor3 = self.Theme.Success
                    else
                        KeyInput.Text = tostring(clipVal)
                    end
                end)

                VerifyBtn.MouseButton1Click:Connect(function()
                    local entered = string.gsub(KeyInput.Text, "%s+", "")
                    if validLookup[entered] then
                        GateStatus.Text = "Authenticated! Launching Specter Hub..."
                        GateStatus.TextColor3 = self.Theme.Success
                        InputStroke.Color = self.Theme.Success
                        task.wait(0.35)
                        pcall(function() gateTween:Cancel() end)
                        GateWrap:Destroy()
                        RevealMainWindow()
                    else
                        GateStatus.Text = "Invalid License Key — Access Denied"
                        GateStatus.TextColor3 = self.Theme.Error
                        InputStroke.Color = self.Theme.Error
                        local origPos = GateWrap.Position
                        for _, offset in ipairs({ -9, 9, -6, 6, -3, 3, 0 }) do
                            GateWrap.Position = UDim2.new(origPos.X.Scale, origPos.X.Offset + offset, origPos.Y.Scale, origPos.Y.Offset)
                            task.wait(0.03)
                        end
                    end
                end)
            else
                pcall(function() gateTween:Cancel() end)
                GateWrap:Destroy()
                RevealMainWindow()
            end
        end)
    else
        WatermarkFrame.Visible = wmEnabled
    end

    -- ========================================================
    -- TABS (SLIDING PILL + CANVASGROUP FADE/SLIDE)
    -- ========================================================
    function Window:AddTab(tabOptions)
        tabOptions = type(tabOptions) == "string" and { Title = tabOptions } or (tabOptions or {})
        local TabTitle = tabOptions.Title or "Tab"
        local TabIcon = GetIcon(tabOptions.Icon)
        local TabIndex = #Window.Tabs + 1

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 36),
            BackgroundTransparency = 1,
            Text = "",
            LayoutOrder = TabIndex,
            ZIndex = 7,
            Parent = TabHolder
        })

        local IconImg = Create("ImageLabel", {
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new(0, 12, 0.5, -8),
            BackgroundTransparency = 1,
            Image = TabIcon,
            ImageColor3 = SpecterLib.Theme.TextSub,
            Visible = TabIcon ~= "",
            ZIndex = 8,
            Parent = TabBtn
        })

        local Label = Create("TextLabel", {
            Size = UDim2.new(1, -38, 1, 0),
            Position = UDim2.new(0, TabIcon ~= "" and 35 or 14, 0, 0),
            BackgroundTransparency = 1,
            Text = TabTitle,
            TextColor3 = SpecterLib.Theme.TextSub,
            TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 8,
            Parent = TabBtn
        })
        SetFont(Label, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

        -- CanvasGroup Page สำหรับ Fade + Slide Smoothly
        local Page = Create("CanvasGroup", {
            Size = UDim2.new(1, -20, 1, -20),
            Position = UDim2.new(0, 10, 0, 18),
            BackgroundTransparency = 1,
            GroupTransparency = 1,
            Visible = false,
            ZIndex = 5,
            Parent = Container
        })

        local Left = Create("ScrollingFrame", {
            Name = "Left",
            Size = UDim2.new(0.5, -6, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = SpecterLib.Theme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = Page
        })
        Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Left })
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10), Parent = Left })

        local Right = Create("ScrollingFrame", {
            Name = "Right",
            Size = UDim2.new(0.5, -6, 1, 0),
            Position = UDim2.new(0.5, 6, 0, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = SpecterLib.Theme.Accent,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = Page
        })
        Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Right })
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 10), Parent = Right })

        local Tab = {}

        function Tab:Select()
            CloseActivePopover()
            for _, t in ipairs(Window.Tabs) do
                t._Page.Visible = false
                t._Page.GroupTransparency = 1
                Tween(t._Label, 0.18, { TextColor3 = SpecterLib.Theme.TextSub })
                Tween(t._Icon, 0.18, { ImageColor3 = SpecterLib.Theme.TextSub })
            end

            SlidingPill.Visible = true
            local targetY = (TabIndex - 1) * 42
            Tween(SlidingPill, 0.28, { Position = UDim2.new(0, 0, 0, targetY) })

            Page.Visible = true
            Page.Position = UDim2.new(0, 10, 0, 22)
            Page.GroupTransparency = 1
            Tween(Page, 0.28, { Position = UDim2.new(0, 10, 0, 10), GroupTransparency = 0 })

            Tween(Label, 0.18, { TextColor3 = SpecterLib.Theme.Text })
            Tween(IconImg, 0.18, { ImageColor3 = SpecterLib.Theme.Accent })
        end

        TabBtn.MouseButton1Click:Connect(function() Tab:Select() end)

        table.insert(Window.Tabs, {
            _Page = Page,
            _Btn = TabBtn,
            _Label = Label,
            _Icon = IconImg
        })

        if #Window.Tabs == 1 then
            task.defer(function() Tab:Select() end)
        end

        -- ====================================================
        -- SECTIONS (GLASS CARDS WITH RIM LIGHTING)
        -- ====================================================
        function Tab:AddSection(secOptions)
            secOptions = type(secOptions) == "string" and { Title = secOptions } or (secOptions or {})
            local SecTitle = secOptions.Title or "Section"
            local Side = (secOptions.Side and string.lower(secOptions.Side) == "right") and Right or Left

            local SecFrame = Create("Frame", {
                Name = SecTitle .. "_Section",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = SpecterLib.Theme.Section,
                BackgroundTransparency = 0.12,
                BorderSizePixel = 0,
                Parent = Side
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = SecFrame })
            ApplyRimStroke(SecFrame, 1)

            local Header = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
                Parent = SecFrame
            })

            local Dot = Create("Frame", {
                Size = UDim2.fromOffset(6, 6),
                Position = UDim2.new(0, 12, 0.5, -3),
                BackgroundColor3 = SpecterLib.Theme.Accent,
                BorderSizePixel = 0,
                Parent = Header
            })
            Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Dot })

            local SecLabel = Create("TextLabel", {
                Size = UDim2.new(1, -30, 1, 0),
                Position = UDim2.new(0, 24, 0, 0),
                BackgroundTransparency = 1,
                Text = string.upper(SecTitle),
                TextColor3 = SpecterLib.Theme.Text,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Header
            })
            SetFont(SecLabel, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

            Create("Frame", {
                Size = UDim2.new(1, -24, 0, 1),
                Position = UDim2.new(0, 12, 1, -1),
                BackgroundColor3 = SpecterLib.Theme.Border,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
                Parent = Header
            })

            local ItemContainer = Create("Frame", {
                Name = "Items",
                Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 0, 35),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = SecFrame
            })
            Create("UIListLayout", { Padding = UDim.new(0, 7), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ItemContainer })
            Create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 12), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = ItemContainer })

            local function RegisterSearch(inst, title, desc)
                table.insert(SearchableItems, {
                    Instance = inst,
                    Title = string.lower(title or ""),
                    Desc = string.lower(desc or "")
                })
            end

            local Section = {}

            -- 1. PARAGRAPH
            function Section:AddParagraph(pOptions)
                pOptions = pOptions or {}
                local PTitle = pOptions.Title or "Info"
                local PContent = pOptions.Content or ""

                local Box = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Box })
                ApplyRimStroke(Box, 1)
                Create("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 11), PaddingRight = UDim.new(0, 11), Parent = Box })
                Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Box })

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Text = PTitle,
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 1,
                    Parent = Box
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

                local CLabel = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    RichText = true,
                    Text = PContent,
                    TextColor3 = SpecterLib.Theme.TextSub,
                    TextSize = 11,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 2,
                    Parent = Box
                })
                SetFont(CLabel, "RobotoMono", Enum.FontWeight.Regular, Enum.Font.Gotham)

                RegisterSearch(Box, PTitle, PContent)

                local ParaObj = {}
                function ParaObj:SetTitle(t) TLabel.Text = t end
                function ParaObj:SetContent(c) CLabel.Text = c end
                function ParaObj:Set(t, c)
                    if t then TLabel.Text = t end
                    if c then CLabel.Text = c end
                end
                return ParaObj
            end

            -- 2. BUTTON (รองรับ Title + Desc)
            function Section:AddButton(bOptions)
                bOptions = bOptions or {}
                local BTitle = bOptions.Title or "Button"
                local BDesc = bOptions.Desc
                local Callback = bOptions.Callback or function() end

                local hasDesc = BDesc and BDesc ~= ""
                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 46 or 34),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Btn })
                local BtnStroke = ApplyRimStroke(Btn, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -24, 0, 16),
                    Position = hasDesc and UDim2.new(0, 12, 0, 7) or UDim2.new(0, 12, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = BTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    TextXAlignment = hasDesc and Enum.TextXAlignment.Left or Enum.TextXAlignment.Center,
                    Parent = Btn
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(1, -24, 0, 14),
                        Position = UDim2.new(0, 12, 0, 24),
                        BackgroundTransparency = 1,
                        Text = BDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Btn
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                RegisterSearch(Btn, BTitle, BDesc)

                Btn.MouseEnter:Connect(function()
                    Tween(Btn, 0.16, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    Tween(BtnStroke, 0.16, { Color = SpecterLib.Theme.Accent })
                end)
                Btn.MouseLeave:Connect(function()
                    Tween(Btn, 0.16, { BackgroundColor3 = SpecterLib.Theme.Element })
                    Tween(BtnStroke, 0.16, { Color = Color3.fromRGB(255, 255, 255) })
                end)
                Btn.MouseButton1Click:Connect(function()
                    Tween(Btn, 0.08, { BackgroundColor3 = SpecterLib.Theme.Accent })
                    task.delay(0.1, function()
                        Tween(Btn, 0.18, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    end)
                    task.spawn(Callback)
                end)
            end

            -- 3. TOGGLE (รองรับ Title + Desc + Spring Switch)
            function Section:AddToggle(tOptions)
                tOptions = tOptions or {}
                local TTitle = tOptions.Title or "Toggle"
                local TDesc = tOptions.Desc
                local State = tOptions.Default or false
                local Callback = tOptions.Callback or function() end

                local hasDesc = TDesc and TDesc ~= ""
                local Row = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 48 or 35),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Row })
                local RowStroke = ApplyRimStroke(Row, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -62, 0, 16),
                    Position = hasDesc and UDim2.new(0, 12, 0, 8) or UDim2.new(0, 12, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = TTitle,
                    TextColor3 = State and SpecterLib.Theme.Text or SpecterLib.Theme.TextSub,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Row
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(1, -62, 0, 14),
                        Position = UDim2.new(0, 12, 0, 25),
                        BackgroundTransparency = 1,
                        Text = TDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Row
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                local Track = Create("Frame", {
                    Size = UDim2.fromOffset(38, 20),
                    Position = UDim2.new(1, -48, 0.5, -10),
                    BackgroundColor3 = State and SpecterLib.Theme.Accent or SpecterLib.Theme.BackgroundDeep,
                    BorderSizePixel = 0,
                    Parent = Row
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Track })
                local TrackStroke = Create("UIStroke", {
                    Color = State and SpecterLib.Theme.AccentGlow or SpecterLib.Theme.Border,
                    Thickness = 1,
                    Parent = Track
                })

                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = State and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                    BackgroundColor3 = State and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextSub,
                    BorderSizePixel = 0,
                    Parent = Track
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Knob })

                RegisterSearch(Row, TTitle, TDesc)

                local ToggleObj = { Value = State }

                function ToggleObj:Set(newVal)
                    State = newVal
                    ToggleObj.Value = State
                    Tween(Track, 0.22, { BackgroundColor3 = State and SpecterLib.Theme.Accent or SpecterLib.Theme.BackgroundDeep })
                    Tween(TrackStroke, 0.22, { Color = State and SpecterLib.Theme.AccentGlow or SpecterLib.Theme.Border })
                    Tween(Knob, 0.24, {
                        Position = State and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                        BackgroundColor3 = State and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextSub
                    }, Enum.EasingStyle.Back)
                    Tween(TLabel, 0.18, { TextColor3 = State and SpecterLib.Theme.Text or SpecterLib.Theme.TextSub })
                    task.spawn(Callback, State)
                end

                Row.MouseEnter:Connect(function()
                    Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    Tween(RowStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                end)
                Row.MouseLeave:Connect(function()
                    Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element })
                    Tween(RowStroke, 0.15, { Color = Color3.fromRGB(255, 255, 255) })
                end)
                Row.MouseButton1Click:Connect(function() ToggleObj:Set(not State) end)

                if State then task.spawn(Callback, true) end
                return ToggleObj
            end

            -- 4. SLIDER (รองรับ Title + Desc + Monospace Readout)
            function Section:AddSlider(sOptions)
                sOptions = sOptions or {}
                local STitle = sOptions.Title or "Slider"
                local SDesc = sOptions.Desc
                local Min = sOptions.Min or 0
                local Max = sOptions.Max or 100
                local Default = math.clamp(sOptions.Default or Min, Min, Max)
                local Rounding = sOptions.Rounding or 0
                local Suffix = sOptions.Suffix or ""
                local Callback = sOptions.Callback or function() end

                local hasDesc = SDesc and SDesc ~= ""
                local Box = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 58 or 46),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Box })
                ApplyRimStroke(Box, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -76, 0, 16),
                    Position = UDim2.new(0, 12, 0, 7),
                    BackgroundTransparency = 1,
                    Text = STitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Box
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                local ValPill = Create("Frame", {
                    Size = UDim2.fromOffset(56, 18),
                    Position = UDim2.new(1, -66, 0, 6),
                    BackgroundColor3 = SpecterLib.Theme.BackgroundDeep,
                    BorderSizePixel = 0,
                    Parent = Box
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = ValPill })

                local ValLabel = Create("TextLabel", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Text = tostring(Default) .. Suffix,
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    Parent = ValPill
                })
                SetFont(ValLabel, "RobotoMono", Enum.FontWeight.Bold, Enum.Font.Code)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(1, -24, 0, 13),
                        Position = UDim2.new(0, 12, 0, 23),
                        BackgroundTransparency = 1,
                        Text = SDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Box
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                local Hitbox = Create("TextButton", {
                    Size = UDim2.new(1, -24, 0, 16),
                    Position = UDim2.new(0, 12, 1, -20),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = Box
                })

                local Bar = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 5),
                    Position = UDim2.new(0, 0, 0.5, -2.5),
                    BackgroundColor3 = SpecterLib.Theme.BackgroundDeep,
                    BorderSizePixel = 0,
                    Parent = Hitbox
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })

                local initPct = (Default - Min) / math.max(Max - Min, 0.0001)

                local Fill = Create("Frame", {
                    Size = UDim2.new(initPct, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    Parent = Bar
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })
                Create("UIGradient", {
                    Color = ColorSequence.new(SpecterLib.Theme.Accent, SpecterLib.Theme.AccentGlow),
                    Parent = Fill
                })

                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(12, 12),
                    Position = UDim2.new(1, -6, 0.5, -6),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    Parent = Fill
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Knob })
                Create("UIStroke", { Color = SpecterLib.Theme.Accent, Thickness = 1.5, Parent = Knob })

                RegisterSearch(Box, STitle, SDesc)

                local SliderObj = { Value = Default }

                local function RoundNum(num)
                    local mult = 10 ^ Rounding
                    return math.floor(num * mult + 0.5) / mult
                end

                function SliderObj:Set(val)
                    val = RoundNum(math.clamp(val, Min, Max))
                    SliderObj.Value = val
                    local pct = (val - Min) / math.max(Max - Min, 0.0001)
                    Fill.Size = UDim2.new(pct, 0, 1, 0)
                    ValLabel.Text = tostring(val) .. Suffix
                    task.spawn(Callback, val)
                end

                local sliding = false
                local function UpdateFromInput(input)
                    local pct = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / math.max(Bar.AbsoluteSize.X, 1), 0, 1)
                    SliderObj:Set(Min + (Max - Min) * pct)
                end

                Hitbox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        UpdateFromInput(input)
                    end
                end)
                Track(UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromInput(input)
                    end
                end))
                Track(UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end))

                task.spawn(Callback, Default)
                return SliderObj
            end

            -- 5. FLOATING DROPDOWN POPOVER (ลอยทับพร้อมเงา ไม่ดันกล่อง)
            function Section:AddDropdown(dOptions)
                dOptions = dOptions or {}
                local DTitle = dOptions.Title or "Dropdown"
                local DDesc = dOptions.Desc
                local Values = dOptions.Values or {}
                local Multi = dOptions.Multi or false
                local Default = dOptions.Default
                local Callback = dOptions.Callback or function() end

                local Selected = Multi and {} or Default
                if Multi and type(Default) == "table" then
                    for _, v in ipairs(Default) do Selected[v] = true end
                end

                local hasDesc = DDesc and DDesc ~= ""
                local HeaderBtn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 48 or 36),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = HeaderBtn })
                local BtnStroke = ApplyRimStroke(HeaderBtn, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(0.55, -10, 0, 16),
                    Position = hasDesc and UDim2.new(0, 12, 0, 8) or UDim2.new(0, 12, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = DTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = HeaderBtn
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(0.55, -10, 0, 14),
                        Position = UDim2.new(0, 12, 0, 25),
                        BackgroundTransparency = 1,
                        Text = DDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = HeaderBtn
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                local Pill = Create("Frame", {
                    Size = UDim2.new(0.45, -14, 0, 24),
                    Position = UDim2.new(0.55, 4, 0.5, -12),
                    BackgroundColor3 = SpecterLib.Theme.BackgroundDeep,
                    BorderSizePixel = 0,
                    Parent = HeaderBtn
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Pill })

                local ValueText = Create("TextLabel", {
                    Size = UDim2.new(1, -22, 1, 0),
                    Position = UDim2.new(0, 8, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "None",
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = Pill
                })
                SetFont(ValueText, "BuilderSans", Enum.FontWeight.Bold, Enum.Font.GothamBold)

                local Arrow = Create("TextLabel", {
                    Size = UDim2.fromOffset(14, 14),
                    Position = UDim2.new(1, -17, 0.5, -7),
                    BackgroundTransparency = 1,
                    Text = "▾",
                    TextColor3 = SpecterLib.Theme.TextSub,
                    TextSize = 11,
                    Parent = Pill
                })

                RegisterSearch(HeaderBtn, DTitle, DDesc)

                local DropObj = { Value = Selected }

                local function UpdateDisplay()
                    if Multi then
                        local list = {}
                        for _, val in ipairs(Values) do
                            if Selected[val] then table.insert(list, tostring(val)) end
                        end
                        ValueText.Text = #list > 0 and table.concat(list, ", ") or "None"
                    else
                        ValueText.Text = Selected ~= nil and tostring(Selected) or "None"
                    end
                end

                function DropObj:Set(val)
                    if Multi then
                        Selected = {}
                        if type(val) == "table" then
                            for k, v in pairs(val) do
                                if type(k) == "number" then Selected[v] = true else Selected[k] = v end
                            end
                        end
                    else
                        Selected = val
                    end
                    DropObj.Value = Selected
                    UpdateDisplay()
                    task.spawn(Callback, Selected)
                end

                function DropObj:Refresh(newValues)
                    Values = newValues or {}
                    UpdateDisplay()
                end

                HeaderBtn.MouseEnter:Connect(function()
                    Tween(HeaderBtn, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    Tween(BtnStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                end)
                HeaderBtn.MouseLeave:Connect(function()
                    Tween(HeaderBtn, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element })
                    Tween(BtnStroke, 0.15, { Color = Color3.fromRGB(255, 255, 255) })
                end)

                HeaderBtn.MouseButton1Click:Connect(function()
                    CloseActivePopover()
                    OverlayDismiss.Visible = true
                    Tween(Arrow, 0.18, { Rotation = 180 })

                    local popWidth = math.max(175, Pill.AbsoluteSize.X + 24)
                    local popHeight = math.min(#Values * 30 + 12, 190)

                    local absPos = Pill.AbsolutePosition - ScreenGui.AbsolutePosition
                    local posX = math.clamp(absPos.X + Pill.AbsoluteSize.X - popWidth, 10, ScreenGui.AbsoluteSize.X - popWidth - 10)
                    local posY = absPos.Y + Pill.AbsoluteSize.Y + 6
                    if posY + popHeight > ScreenGui.AbsoluteSize.Y - 12 then
                        posY = absPos.Y - popHeight - 6
                    end

                    local PopWrap = Create("Frame", {
                        Size = UDim2.fromOffset(popWidth, popHeight),
                        Position = UDim2.fromOffset(posX, posY),
                        BackgroundTransparency = 1,
                        ZIndex = 310,
                        Parent = OverlayLayer
                    })

                    Create("ImageLabel", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.new(1, 32, 1, 32),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://6014261993",
                        ImageColor3 = Color3.fromRGB(0, 0, 0),
                        ImageTransparency = 0.25,
                        ScaleType = Enum.ScaleType.Slice,
                        SliceCenter = Rect.new(49, 49, 450, 450),
                        ZIndex = 309,
                        Parent = PopWrap
                    })

                    local PopCard = Create("CanvasGroup", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = SpecterLib.Theme.Popover,
                        GroupTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 310,
                        Parent = PopWrap
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = PopCard })
                    Create("UIStroke", { Color = SpecterLib.Theme.Accent, Thickness = 1.1, Transparency = 0.35, Parent = PopCard })

                    local Scroll = Create("ScrollingFrame", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,
                        ScrollBarThickness = 2,
                        ScrollBarImageColor3 = SpecterLib.Theme.Accent,
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        ZIndex = 311,
                        Parent = PopCard
                    })
                    Create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = Scroll })
                    Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Scroll })

                    local optBtns = {}
                    for _, opt in ipairs(Values) do
                        local isActive = Multi and Selected[opt] or (Selected == opt)
                        local OptBtn = Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 26),
                            BackgroundColor3 = isActive and SpecterLib.Theme.Accent or SpecterLib.Theme.Element,
                            Text = "  " .. tostring(opt),
                            TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextSub,
                            TextSize = 11,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            AutoButtonColor = false,
                            ZIndex = 312,
                            Parent = Scroll
                        })
                        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = OptBtn })
                        SetFont(OptBtn, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)
                        optBtns[opt] = OptBtn

                        OptBtn.MouseButton1Click:Connect(function()
                            if Multi then
                                Selected[opt] = not Selected[opt]
                                DropObj:Set(Selected)
                                for k, b in pairs(optBtns) do
                                    local act = Selected[k] == true
                                    Tween(b, 0.14, {
                                        BackgroundColor3 = act and SpecterLib.Theme.Accent or SpecterLib.Theme.Element,
                                        TextColor3 = act and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextSub
                                    })
                                end
                            else
                                DropObj:Set(opt)
                                CloseActivePopover()
                            end
                        end)
                    end

                    Tween(PopCard, 0.18, { GroupTransparency = 0 })

                    ActivePopoverClose = function()
                        OverlayDismiss.Visible = false
                        Tween(Arrow, 0.18, { Rotation = 0 })
                        if PopWrap and PopWrap.Parent then
                            PopWrap:Destroy()
                        end
                    end
                end)

                UpdateDisplay()
                if Selected ~= nil then task.spawn(Callback, Selected) end
                return DropObj
            end

            -- 6. KEYBIND (รองรับ Title + Desc)
            function Section:AddKeybind(kOptions)
                kOptions = kOptions or {}
                local KTitle = kOptions.Title or "Keybind"
                local KDesc = kOptions.Desc
                local Default = kOptions.Default or Enum.KeyCode.Unknown
                local Mode = kOptions.Mode or "Toggle"
                local Callback = kOptions.Callback or function() end
                local ChangedCallback = kOptions.ChangedCallback or function() end

                local CurrentKey = Default
                local Listening = false
                local ActiveState = false

                local function FormatKey(key)
                    if not key or key == Enum.KeyCode.Unknown then return "NONE" end
                    local name = key.Name
                    local shortMap = {
                        MouseButton1 = "LMB",
                        MouseButton2 = "RMB",
                        MouseButton3 = "MMB",
                        LeftShift = "LSHIFT",
                        RightShift = "RSHIFT",
                        LeftControl = "LCTRL",
                        RightControl = "RCTRL"
                    }
                    return shortMap[name] or string.upper(name)
                end

                local hasDesc = KDesc and KDesc ~= ""
                local Row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 48 or 35),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Row })
                ApplyRimStroke(Row, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -84, 0, 16),
                    Position = hasDesc and UDim2.new(0, 12, 0, 8) or UDim2.new(0, 12, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = KTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Row
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(1, -84, 0, 14),
                        Position = UDim2.new(0, 12, 0, 25),
                        BackgroundTransparency = 1,
                        Text = KDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Row
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                local KeyBtn = Create("TextButton", {
                    Size = UDim2.fromOffset(64, 24),
                    Position = UDim2.new(1, -74, 0.5, -12),
                    BackgroundColor3 = SpecterLib.Theme.BackgroundDeep,
                    Text = FormatKey(CurrentKey),
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    AutoButtonColor = false,
                    Parent = Row
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = KeyBtn })
                SetFont(KeyBtn, "RobotoMono", Enum.FontWeight.Bold, Enum.Font.Code)
                local KeyStroke = Create("UIStroke", { Color = SpecterLib.Theme.Border, Thickness = 1, Parent = KeyBtn })

                RegisterSearch(Row, KTitle, KDesc)

                local KeyObj = { Value = CurrentKey }

                function KeyObj:Set(newKey)
                    CurrentKey = newKey
                    KeyObj.Value = newKey
                    KeyBtn.Text = FormatKey(newKey)
                    task.spawn(ChangedCallback, newKey)
                end

                function KeyObj:GetState()
                    return ActiveState
                end

                KeyBtn.MouseButton1Click:Connect(function()
                    if Listening then return end
                    KeyBtn.Text = "..."
                    Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                    task.defer(function() Listening = true end)
                end)

                local function MatchInput(input)
                    if CurrentKey == Enum.KeyCode.Unknown then return false end
                    if CurrentKey.EnumType == Enum.KeyCode then
                        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == CurrentKey
                    elseif CurrentKey.EnumType == Enum.UserInputType then
                        return input.UserInputType == CurrentKey
                    end
                    return false
                end

                Track(UserInputService.InputBegan:Connect(function(input, gp)
                    if Listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            Listening = false
                            Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Border })
                            if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Escape then
                                KeyObj:Set(Enum.KeyCode.Unknown)
                            else
                                KeyObj:Set(input.KeyCode)
                            end
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.MouseButton2
                            or input.UserInputType == Enum.UserInputType.MouseButton3 then
                            Listening = false
                            Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Border })
                            KeyObj:Set(input.UserInputType)
                        end
                        return
                    end

                    if gp then return end
                    if MatchInput(input) then
                        if Mode == "Hold" then
                            ActiveState = true
                            task.spawn(Callback, true)
                        else
                            ActiveState = not ActiveState
                            task.spawn(Callback, ActiveState)
                        end
                    end
                end))

                Track(UserInputService.InputEnded:Connect(function(input)
                    if Mode == "Hold" and MatchInput(input) then
                        ActiveState = false
                        task.spawn(Callback, false)
                    end
                end))

                return KeyObj
            end

            -- 7. FLOATING HSV COLOR PICKER POPOVER (ลอยทับ + โชว์รหัส HEX)
            function Section:AddColorPicker(cOptions)
                cOptions = cOptions or {}
                local CTitle = cOptions.Title or "Color"
                local CDesc = cOptions.Desc
                local Default = cOptions.Default or Color3.fromRGB(0, 174, 255)
                local Callback = cOptions.Callback or function() end

                local h, s, v = Default:ToHSV()
                local CurrentColor = Default

                local hasDesc = CDesc and CDesc ~= ""
                local HeaderBtn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, hasDesc and 48 or 35),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = HeaderBtn })
                local BtnStroke = ApplyRimStroke(HeaderBtn, 1)

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -60, 0, 16),
                    Position = hasDesc and UDim2.new(0, 12, 0, 8) or UDim2.new(0, 12, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = CTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = HeaderBtn
                })
                SetFont(TLabel, "BuilderSans", Enum.FontWeight.SemiBold, Enum.Font.GothamMedium)

                if hasDesc then
                    local DLabel = Create("TextLabel", {
                        Size = UDim2.new(1, -60, 0, 14),
                        Position = UDim2.new(0, 12, 0, 25),
                        BackgroundTransparency = 1,
                        Text = CDesc,
                        TextColor3 = SpecterLib.Theme.TextMuted,
                        TextSize = 10,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = HeaderBtn
                    })
                    SetFont(DLabel, "BuilderSans", Enum.FontWeight.Regular, Enum.Font.Gotham)
                end

                local Swatch = Create("Frame", {
                    Size = UDim2.fromOffset(32, 18),
                    Position = UDim2.new(1, -44, 0.5, -9),
                    BackgroundColor3 = CurrentColor,
                    BorderSizePixel = 0,
                    Parent = HeaderBtn
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = Swatch })
                Create("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 1, Transparency = 0.55, Parent = Swatch })

                RegisterSearch(HeaderBtn, CTitle, CDesc)

                local ColorObj = { Value = CurrentColor }

                function ColorObj:Set(col)
                    h, s, v = col:ToHSV()
                    CurrentColor = col
                    ColorObj.Value = col
                    Swatch.BackgroundColor3 = col
                    task.spawn(Callback, col)
                end

                HeaderBtn.MouseEnter:Connect(function()
                    Tween(HeaderBtn, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    Tween(BtnStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                end)
                HeaderBtn.MouseLeave:Connect(function()
                    Tween(HeaderBtn, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element })
                    Tween(BtnStroke, 0.15, { Color = Color3.fromRGB(255, 255, 255) })
                end)

                HeaderBtn.MouseButton1Click:Connect(function()
                    CloseActivePopover()
                    OverlayDismiss.Visible = true

                    local popW, popH = 215, 165
                    local absPos = Swatch.AbsolutePosition - ScreenGui.AbsolutePosition
                    local posX = math.clamp(absPos.X + Swatch.AbsoluteSize.X - popW, 10, ScreenGui.AbsoluteSize.X - popW - 10)
                    local posY = absPos.Y + Swatch.AbsoluteSize.Y + 8
                    if posY + popH > ScreenGui.AbsoluteSize.Y - 12 then
                        posY = absPos.Y - popH - 8
                    end

                    local PopWrap = Create("Frame", {
                        Size = UDim2.fromOffset(popW, popH),
                        Position = UDim2.fromOffset(posX, posY),
                        BackgroundTransparency = 1,
                        ZIndex = 310,
                        Parent = OverlayLayer
                    })

                    Create("ImageLabel", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        Size = UDim2.new(1, 34, 1, 34),
                        BackgroundTransparency = 1,
                        Image = "rbxassetid://6014261993",
                        ImageColor3 = Color3.fromRGB(0, 0, 0),
                        ImageTransparency = 0.22,
                        ScaleType = Enum.ScaleType.Slice,
                        SliceCenter = Rect.new(49, 49, 450, 450),
                        ZIndex = 309,
                        Parent = PopWrap
                    })

                    local PopCard = Create("CanvasGroup", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = SpecterLib.Theme.Popover,
                        GroupTransparency = 1,
                        BorderSizePixel = 0,
                        ZIndex = 310,
                        Parent = PopWrap
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 9), Parent = PopCard })
                    Create("UIStroke", { Color = SpecterLib.Theme.Accent, Thickness = 1.1, Transparency = 0.35, Parent = PopCard })

                    local SVBox = Create("TextButton", {
                        Size = UDim2.new(1, -46, 0, 112),
                        Position = UDim2.new(0, 10, 0, 10),
                        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
                        Text = "",
                        AutoButtonColor = false,
                        ZIndex = 311,
                        Parent = PopCard
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = SVBox })

                    local SatOv = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0, ZIndex = 312, Parent = SVBox })
                    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = SatOv })
                    Create("UIGradient", { Transparency = NumberSequence.new(0, 1), Parent = SatOv })

                    local ValOv = Create("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.fromRGB(0, 0, 0), BorderSizePixel = 0, ZIndex = 313, Parent = SVBox })
                    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = ValOv })
                    Create("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0), Parent = ValOv })

                    local SVCursor = Create("Frame", {
                        Size = UDim2.fromOffset(10, 10),
                        Position = UDim2.new(s, -5, 1 - v, -5),
                        BackgroundTransparency = 1,
                        ZIndex = 314,
                        Parent = SVBox
                    })
                    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = SVCursor })
                    Create("UIStroke", { Color = Color3.fromRGB(255, 255, 255), Thickness = 1.6, Parent = SVCursor })

                    local HueBar = Create("TextButton", {
                        Size = UDim2.new(0, 18, 0, 112),
                        Position = UDim2.new(1, -28, 0, 10),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        Text = "",
                        AutoButtonColor = false,
                        ZIndex = 311,
                        Parent = PopCard
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = HueBar })
                    Create("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                            ColorSequenceKeypoint.new(0.167, Color3.fromRGB(255, 255, 0)),
                            ColorSequenceKeypoint.new(0.333, Color3.fromRGB(0, 255, 0)),
                            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 255, 255)),
                            ColorSequenceKeypoint.new(0.667, Color3.fromRGB(0, 0, 255)),
                            ColorSequenceKeypoint.new(0.833, Color3.fromRGB(255, 0, 255)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                        }),
                        Parent = HueBar
                    })

                    local HueCursor = Create("Frame", {
                        Size = UDim2.new(1, 4, 0, 4),
                        Position = UDim2.new(0, -2, h, -2),
                        BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                        BorderSizePixel = 0,
                        ZIndex = 312,
                        Parent = HueBar
                    })
                    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = HueCursor })

                    -- Hex Code Readout Bar
                    local HexBar = Create("Frame", {
                        Size = UDim2.new(1, -20, 0, 26),
                        Position = UDim2.new(0, 10, 1, -34),
                        BackgroundColor3 = SpecterLib.Theme.Element,
                        BorderSizePixel = 0,
                        ZIndex = 311,
                        Parent = PopCard
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = HexBar })

                    local PreviewDot = Create("Frame", {
                        Size = UDim2.fromOffset(14, 14),
                        Position = UDim2.new(0, 6, 0.5, -7),
                        BackgroundColor3 = CurrentColor,
                        BorderSizePixel = 0,
                        ZIndex = 312,
                        Parent = HexBar
                    })
                    Create("UICorner", { CornerRadius = UDim.new(0, 4), Parent = PreviewDot })

                    local HexText = Create("TextLabel", {
                        Size = UDim2.new(1, -28, 1, 0),
                        Position = UDim2.new(0, 26, 0, 0),
                        BackgroundTransparency = 1,
                        Text = "#" .. string.upper(CurrentColor:ToHex()),
                        TextColor3 = SpecterLib.Theme.Text,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        ZIndex = 312,
                        Parent = HexBar
                    })
                    SetFont(HexText, "RobotoMono", Enum.FontWeight.Bold, Enum.Font.Code)

                    local function SyncPopover()
                        CurrentColor = Color3.fromHSV(h, s, v)
                        ColorObj.Value = CurrentColor
                        Swatch.BackgroundColor3 = CurrentColor
                        PreviewDot.BackgroundColor3 = CurrentColor
                        SVBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
                        SVCursor.Position = UDim2.new(s, -5, 1 - v, -5)
                        HueCursor.Position = UDim2.new(0, -2, h, -2)
                        HexText.Text = "#" .. string.upper(CurrentColor:ToHex())
                        task.spawn(Callback, CurrentColor)
                    end

                    local dragSV, dragHue = false, false
                    local c1 = SVBox.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            dragSV = true
                            s = math.clamp((input.Position.X - SVBox.AbsolutePosition.X) / math.max(SVBox.AbsoluteSize.X, 1), 0, 1)
                            v = 1 - math.clamp((input.Position.Y - SVBox.AbsolutePosition.Y) / math.max(SVBox.AbsoluteSize.Y, 1), 0, 1)
                            SyncPopover()
                        end
                    end)
                    local c2 = HueBar.InputBegan:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            dragHue = true
                            h = math.clamp((input.Position.Y - HueBar.AbsolutePosition.Y) / math.max(HueBar.AbsoluteSize.Y, 1), 0, 0.999)
                            SyncPopover()
                        end
                    end)
                    local c3 = UserInputService.InputChanged:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                            if dragSV then
                                s = math.clamp((input.Position.X - SVBox.AbsolutePosition.X) / math.max(SVBox.AbsoluteSize.X, 1), 0, 1)
                                v = 1 - math.clamp((input.Position.Y - SVBox.AbsolutePosition.Y) / math.max(SVBox.AbsoluteSize.Y, 1), 0, 1)
                                SyncPopover()
                            elseif dragHue then
                                h = math.clamp((input.Position.Y - HueBar.AbsolutePosition.Y) / math.max(HueBar.AbsoluteSize.Y, 1), 0, 0.999)
                                SyncPopover()
                            end
                        end
                    end)
                    local c4 = UserInputService.InputEnded:Connect(function(input)
                        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                            dragSV = false
                            dragHue = false
                        end
                    end)

                    Tween(PopCard, 0.18, { GroupTransparency = 0 })

                    ActivePopoverClose = function()
                        OverlayDismiss.Visible = false
                        for _, c in ipairs({ c1, c2, c3, c4 }) do pcall(function() c:Disconnect() end) end
                        if PopWrap and PopWrap.Parent then
                            PopWrap:Destroy()
                        end
                    end
                end)

                task.spawn(Callback, CurrentColor)
                return ColorObj
            end

            return Section
        end

        return Tab
    end

    return Window
end

return SpecterLib
