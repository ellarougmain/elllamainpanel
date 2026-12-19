
    if catName == "combat" then
        for _, key in ipairs(COMBAT_ORDER) do
            local lbl, hide = dataStructure.combat[key].titleLeft, false
            if key == "silent aim" then lbl, hide = "Combat", true
            elseif key == "camlock" then lbl, hide = "Lock", true
            elseif key == "hood customs" then lbl = "Silent Aim" end
            table.insert(navEntries, {label = lbl, cat = "combat", sub = key, bottom = false, hide = false})
        end
    else
        local lbl, hide = (catName == "esp") and "ESP" or titleCase(catName), false
        if catName == "protection" then lbl, hide = "Protect", true
        elseif catName == "clipbot" then lbl, hide = "Move + ESP", true end
        table.insert(navEntries, {label = lbl, cat = catName, bottom = false, hide = false})
    end
end

local NavScroll = Instance.new("ScrollingFrame")
NavScroll.Name = "NavScroll"
NavScroll.Position = UDim2.new(0, 0, 0, 10)
NavScroll.Size = UDim2.new(1, 0, 1, -96)
NavScroll.BackgroundTransparency = 1
NavScroll.BorderSizePixel = 0
NavScroll.ScrollBarThickness = 2
NavScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
NavScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
NavScroll.ZIndex = 5
NavScroll.Parent = Sidebar
local NavList = Instance.new("UIListLayout", NavScroll)
NavList.SortOrder = Enum.SortOrder.LayoutOrder
NavList.Padding = UDim.new(0, 2)
local NavPad = Instance.new("UIPadding", NavScroll)
NavPad.PaddingLeft = UDim.new(0, 8)
NavPad.PaddingRight = UDim.new(0, 8)
NavPad.PaddingTop = UDim.new(0, 2)

local navButtons = {}
local selectedNav = 1

-- bottom tab bar (Combat / Lock / Move / Protect) in the empty strip under the panels
local bottomBtns = {}

local function styleNav()
    local th = ColorPresets[_G.CurrentTheme] or ColorPresets["Cinnamoroll"]
    for i, n in ipairs(navButtons) do
        local sel = (i == selectedNav)
        n.btn.TextColor3 = sel and th.TextColor or th.DimTextColor
        n.btn.BackgroundColor3 = th.SectionBg
        n.btn.BackgroundTransparency = sel and 0.25 or 1
        if (_G.CurrentTheme == "Pink Leopard" or _G.CurrentTheme == "Angel Lace") then
            -- white sidebar: black labels, light grey highlight on the selected item
            -- selected tab = soft light-grey pill with black bold text (not black, not pink)
            n.btn.TextColor3 = Color3.fromRGB(0, 0, 0)
            n.btn.BackgroundColor3 = Color3.fromRGB(226, 226, 236)
            n.btn.BackgroundTransparency = sel and 0.1 or 1
            n.btn.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
        end
        n.btn.Text = n.label
        n.btn.Font = sel and Enum.Font.GothamBold or Enum.Font.GothamMedium
        n.tick.BackgroundColor3 = ((_G.CurrentTheme == "Pink Leopard" or _G.CurrentTheme == "Angel Lace")) and Color3.fromRGB(90, 90, 105) or th.AccentColor
        n.tick.Visible = sel
        if _G.CurrentTheme == "Chobits" then
            local st = n.btn:FindFirstChild("ChobitsOutline")
            if not st then st = Instance.new("UIStroke"); st.Name = "ChobitsOutline"; st.Parent = n.btn end
            st.Color = th.BorderColor; st.Thickness = 1.5; st.Enabled = sel
            n.btn.BackgroundColor3 = Color3.fromRGB(226, 234, 250)
            n.btn.BackgroundTransparency = sel and 0.05 or 1
        end
    end
end
local styleNavBase = styleNav
styleNav = function()
    styleNavBase()
    for _, b in ipairs(bottomBtns) do
        local on = (b.index == selectedNav)
        local btn = b.btn
        local st = btn:FindFirstChild("ChipStroke")
        if _G.CurrentTheme == "Chobits" then
            btn.BackgroundColor3 = on and Color3.fromRGB(70, 98, 160) or Color3.fromRGB(226, 234, 250)
            btn.BackgroundTransparency = on and 0 or 0.25
            btn.TextColor3 = on and Color3.fromRGB(240, 245, 255) or Color3.fromRGB(62, 80, 124)
            if st then st.Color = Color3.fromRGB(112, 142, 196); st.Thickness = 1.5 end
        elseif _G.CurrentTheme == "Angel Lace" then
            btn.BackgroundColor3 = on and Color3.fromRGB(112, 112, 126) or Color3.fromRGB(255, 255, 255)
            btn.BackgroundTransparency = on and 0 or 0.3
            btn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(80, 80, 92)
            if st then st.Color = Color3.fromRGB(200, 200, 212); st.Thickness = 1.5 end
        else
            btn.BackgroundColor3 = on and Color3.fromRGB(25, 25, 25) or Color3.fromRGB(255, 255, 255)
            btn.BackgroundTransparency = on and 0 or 0.45
            btn.TextColor3 = on and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(90, 90, 100)
            if st then st.Color = on and Color3.fromRGB(25, 25, 25) or Color3.fromRGB(215, 215, 225) end
        end
        btn.Font = on and Enum.Font.GothamBold or Enum.Font.GothamMedium
    end
end
_G.__EllaRefreshNav_HOOD = styleNav

local function selectNav(i)
    selectedNav = i
    local e = navEntries[i]
    currentCategory = e.cat
    RefreshSubTabs(e.cat, e.sub)
    styleNav()
end

local NAV_GROUPS = {Combat = "AIMING", Visuals = "WORLD", ["Skin Changer"] = "STYLE", Move = "PLAYER", Protect = "SYSTEM"}
for i, e in ipairs(navEntries) do
    if NAV_GROUPS[e.label] then
        local th0 = ColorPresets[_G.CurrentTheme] or ColorPresets["Cinnamoroll"]
        local head = Instance.new("TextLabel")
        head.Name = "NavGroup_" .. NAV_GROUPS[e.label]
        head.Size = UDim2.new(1, 0, 0, 20)
        head.LayoutOrder = i * 10 - 5
        head.BackgroundTransparency = 1
        head.Text = NAV_GROUPS[e.label]
        head.TextColor3 = th0.DimTextColor
        head.TextTransparency = 0.25
        head.Font = Enum.Font.GothamBold
        head.TextSize = 10
        head.TextXAlignment = Enum.TextXAlignment.Left
        head.ZIndex = 6
        local hp = Instance.new("UIPadding", head)
        hp.PaddingLeft = UDim.new(0, 6)
        head.Parent = NavScroll
    end
    local btn = Instance.new("TextButton")
    btn.Name = "NavItem_" .. e.label:gsub("%W", "")
    btn.Size = UDim2.new(1, 0, 0, 27)
    btn.LayoutOrder = i * 10
    btn.AutoButtonColor = false
    btn.BorderSizePixel = 0
    btn.Text = e.label
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.ZIndex = 6
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 10)
    local pad = Instance.new("UIPadding", btn)
    pad.PaddingLeft = UDim.new(0, 14)
    local tick = Instance.new("Frame")
    tick.Name = "Tick"
    tick.Size = UDim2.new(0, 2, 0, 12)
    tick.Position = UDim2.new(0, -8, 0.5, -6)
    tick.BorderSizePixel = 0
    tick.Visible = false
    tick.ZIndex = 7
    tick.Parent = btn
    btn.MouseButton1Click:Connect(function() selectNav(i) end)
    btn.Parent = NavScroll
    navButtons[i] = {btn = btn, tick = tick, label = e.label}
    if e.hide then btn.Visible = false end   -- the renamed four only live in the bottom bar
    if e.bottom then
        local bb = Instance.new("TextButton")
        bb.Name = "BottomTab_" .. e.label:gsub("%W", "")
        bb.Size = UDim2.new(0, 0, 0, 30)
        bb.AutomaticSize = Enum.AutomaticSize.X
        bb.LayoutOrder = i
        bb.AutoButtonColor = false
        bb.BorderSizePixel = 0
        bb.Text = e.label
        bb.TextSize = 13
        bb.Font = Enum.Font.GothamMedium
        bb.ZIndex = 10
        Instance.new("UICorner", bb).CornerRadius = UDim.new(1, 0)
        local bp = Instance.new("UIPadding", bb)
        bp.PaddingLeft = UDim.new(0, 16)
        bp.PaddingRight = UDim.new(0, 16)
        local bs = Instance.new("UIStroke", bb)
        bs.Name = "ChipStroke"
        bs.Thickness = 1
        bb.MouseButton1Click:Connect(function() selectNav(i) end)
        bb.Parent = BottomBar
        bottomBtns[#bottomBtns + 1] = {btn = bb, index = i}
    end
end

currentCategory = "combat"
selectNav(1)
end -- [scope]
do -- [scope]
-- My Melody image kill switch is attached to the header beside MinimizeButton.

task.spawn(function()
    task.wait(1)
    ApplyTheme(_G.CurrentTheme)
    if _G.HCSilentAimEnabled then
        enableHCSilentAim(true)
    end
end)


-- ============ CHOBITS SKIN (dusk blue / lilac, outlines, hearts, stickers) ============
_G.__EllaChobitsSkin_HOOD = function()
    local mb = MainBody
    if not mb then return end
    local function mk(class, props, parent)
        local o = Instance.new(class)
        for k, v in pairs(props) do o[k] = v end
        o.Parent = parent
        return o
    end
    local BORDER = Color3.fromRGB(112, 142, 196)
    -- hide the old wallpapers / plush / mascot (the functional frames stay)
    for _, c in ipairs(mb:GetChildren()) do
        if (c:IsA("Frame") or c:IsA("ImageLabel")) and c.Name ~= "HeaderBar" and c.Name ~= "LayoutContent"
            and c.Name:sub(1, 7) ~= "Chobits" and c.Name:sub(1, 6) ~= "Plush_" then
            c.Visible = false
        end
    end
    -- outer frame + outline
    WindowOuterBorder.BackgroundColor3 = Color3.fromRGB(112, 140, 190)
    if not WindowOuterBorder:FindFirstChild("ChobitsRim") then
        mk("UIStroke", {Name = "ChobitsRim", Color = Color3.fromRGB(70, 96, 150), Thickness = 2.5, Transparency = 0}, WindowOuterBorder)
    end
    if not mb:FindFirstChild("ChobitsInnerLine") then
        mk("UIStroke", {Name = "ChobitsInnerLine", Color = Color3.fromRGB(214, 224, 246), Thickness = 1.5, Transparency = 0.1}, mb)
    end
    -- background: dusty periwinkle -> soft grey-blue -> muted lilac
    mb.BackgroundColor3 = Color3.fromRGB(186, 200, 230)
    mb.BackgroundTransparency = 0
    if not mb:FindFirstChild("ChobitsGradient") then
        mk("UIGradient", {Name = "ChobitsGradient", Rotation = 90, Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(158, 182, 220)),
            ColorSequenceKeypoint.new(0.55, Color3.fromRGB(188, 200, 230)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(214, 194, 222)),
        })}, mb)
    end
    -- hearts / sparkles behind everything
    if not mb:FindFirstChild("ChobitsDecor") then
        local deco = mk("Frame", {Name = "ChobitsDecor", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, ZIndex = 1, ClipsDescendants = true, Active = false}, mb)
        local blue, pink = Color3.fromRGB(110, 150, 214), Color3.fromRGB(226, 158, 194)
        local items = {
            {0.972, 0.16, 30, "\u{2665}", blue, 0.45, 12}, {0.978, 0.34, 22, "\u{2665}", pink, 0.45, -10},
            {0.972, 0.52, 32, "\u{2665}", blue, 0.5, 8},   {0.978, 0.70, 22, "\u{2665}", pink, 0.5, -14},
            {0.972, 0.86, 30, "\u{2665}", blue, 0.45, 10},
            {0.52, 0.965, 14, "\u{2726}", blue, 0.4, 0},   {0.74, 0.96, 18, "\u{2665}", pink, 0.5, 12},
            {0.40, 0.075, 14, "\u{2726}", pink, 0.4, 0},   {0.62, 0.07, 15, "\u{2665}", blue, 0.5, -10},
        }
        for _, d in ipairs(items) do
            mk("TextLabel", {Size = UDim2.fromOffset(d[3] + 8, d[3] + 8), AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(d[1], 0, d[2], 0), BackgroundTransparency = 1, Text = d[4], TextSize = d[3],
                Font = Enum.Font.GothamBold, TextColor3 = d[5], TextTransparency = d[6], Rotation = d[7], ZIndex = 1}, deco)
        end
    end
    -- header
    local hb = mb:FindFirstChild("HeaderBar")
    if hb then
        hb.BackgroundColor3 = Color3.fromRGB(128, 156, 204)
        hb.BackgroundTransparency = 0
        if not hb:FindFirstChild("ChobitsGradient") then
            mk("UIGradient", {Name = "ChobitsGradient", Rotation = 90, Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(150, 176, 220)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(110, 138, 190)),
            })}, hb)
        end
        local glow = hb:FindFirstChild("PinkHeaderGlow"); if glow then glow.Visible = false end
        local line = hb:FindFirstChild("PinkLineAccent"); if line then line.BackgroundColor3 = Color3.fromRGB(70, 96, 150); line.Size = UDim2.new(1, 0, 0, 2) end
        for _, st in ipairs(_G.__EllaHeaderStars_HOOD or {}) do st.Visible = false end
        local date = hb:FindFirstChild("DateText"); if date then date.TextColor3 = Color3.fromRGB(232, 238, 252) end
        local minb = hb:FindFirstChild("MinimizeButton")
        if minb then
            minb.BackgroundColor3 = Color3.fromRGB(240, 190, 130)
            minb.TextColor3 = Color3.fromRGB(255, 255, 255)
            minb.Size = UDim2.fromOffset(22, 22)
            minb.Position = UDim2.new(1, -30, 0.5, -11)
            local cr = minb:FindFirstChildOfClass("UICorner"); if cr then cr.CornerRadius = UDim.new(1, 0) end
            if not minb:FindFirstChild("ChobitsOutline") then mk("UIStroke", {Name = "ChobitsOutline", Color = Color3.fromRGB(70, 96, 150), Thickness = 1.5}, minb) end
        end
        local kb = hb:FindFirstChild("MyMelodyKillSwitch")
        if kb then kb.Size = UDim2.fromOffset(26, 26); kb.Position = UDim2.new(1, -62, 0Utq6emlggI6yff/wDCZa8eqC0FSCrBUwcrNA1dF4RIPqgXJnV6iwMBxqS1zHD4u6IonhinjMc0bZGHq1wyClE3DNqlfqjgNM78ULi0j+X5J3he",
    "AVqgKS3VdOzlw3JzmdhLEHfnsVYx11jcf6NTVDT3jIaEyaPCoYUEGue5oL2aD5YUw8AdFYxuQro4mO+7hAKXaj0UxTlxyWgI+GBrTkYRIHogWww6Ccd0QSR2RL25xsqXM9EA88r2xHlHS/sk/O0Sv94nBcfXonb2+iXXKibK0uaMY/JWUJbfezDUSDlue0u2PmmVRc5MahDq9Oqy8Vc6gnkpC5jsOyO6prLlUQxggh3nlUaOWcV9RyKQiKdu0pI7FYq53GqttxngppXjS84OV6K7V1NPJUwyEOf1CT1T3zTOlfu5xyVLcAla+SeXmyvL3nqShZtm7IqUZQz2lQCuUFY4HdRQRUlzC6i8eXl7C6ETroVjAoNVjeiCYC9hewvYQSwurmF3CCQVoVQV",
    "oQdViirEHgrGF
    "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",
}
local IMG_FILE = "EllaAngelBlossom_v4.jpg"
local imgAsset, imgLoading, origFont
local layer, bgImg
local haloConns = {}
local function halo(o, off)
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        if off then o.TextStrokeTransparency = 1 return end
        local c = o.TextColor3
        if (c.R + c.G + c.B) / 3 < 0.6 then   -- only dark text gets the white glow
            o.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
            o.TextStrokeTransparency = 0.4
        end
    end
end
local function haloRoot(root, off)
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do halo(d, off) end
    if off then
        if haloConns[root] then haloConns[root]:Disconnect(); haloConns[root] = nil end
    elseif not haloConns[root] then
        haloConns[root] = root.DescendantAdded:Connect(function(d)
            task.defer(function() if _G.CurrentTheme == "Angel Lace" then halo(d) end end)
        end)
    end
end

local function mk(class, props, parent)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end

local function b64decode(data)
    do local __r = _G.__EllaB64Native_HOOD and _G.__EllaB64Native_HOOD(data); if __r then return __r end end
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local lut = {}
    for i = 1, #chars do lut[chars:byte(i)] = i - 1 end
    local clean = data:gsub("[^%w%+/]", "")
    local out, nOut = {}, 0
    for i = 1, #clean, 4 do
        local a, b, c, d = clean:byte(i, i + 3)
        local n = lut[a] * 262144 + lut[b] * 4096 + (c and lut[c] or 0) * 64 + (d and lut[d] or 0)
        local b1 = math.floor(n / 65536) % 256
        local b2 = math.floor(n / 256) % 256
        local b3 = n % 256
        nOut = nOut + 1
        if d then out[nOut] = string.char(b1, b2, b3)
        elseif c then out[nOut] = string.char(b1, b2)
        else out[nOut] = string.char(b1) end
        if nOut % 6000 == 0 then task.wait() end
    end
    return table.concat(out)
end

-- the picture is written to your executor's workspace once, then shown with getcustomasset
-- (needs writefile + getcustomasset; without them the menu is just plain white lace colors)
local function loadPicture()
    if imgAsset or imgLoading then return end
    imgLoading = true
    task.spawn(function()
        local gca = getcustomasset or getsynasset
        if not (writefile and gca) then imgLoading = false return end
        local ok, asset = pcall(function()
            if not (isfile and isfile(IMG_FILE)) then
                writefile(IMG_FILE, b64decode(table.concat(B64_PARTS)))
            end
            return gca(IMG_FILE)
        end)
        imgLoading = false
        if ok and asset and asset ~= "" then
            imgAsset = asset
            if bgImg and bgImg.Parent then bgImg.Image = asset; bgImg.Visible = true end
        end
    end)
end

local function build()
    if layer and layer.Parent then return end
    layer = mk("Frame", {Name = "AngelLayer", Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.fromRGB(250, 250, 252),
        BackgroundTransparency = 0, BorderSizePixel = 0, ZIndex = 0, Active = false, ClipsDescendants = true}, MainBody)
    mk("UICorner", {CornerRadius = UDim.new(0, 15)}, layer)
    mk("UIGradient", {Rotation = 90, Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 235, 240)),
    })}, layer)
    -- the middle part of your picture (strawberry + vanilla text, lace, angel wings, treble clefs)
    bgImg = mk("ImageLabel", {Name = "AngelPicture", Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, BorderSizePixel = 0,
        ImageTransparency = 0, ScaleType = Enum.ScaleType.Stretch, ZIndex = 1, Active = false, Visible = false}, layer)
    -- keep the picture's own shape (16:9) and pin it to the LEFT so the big tree + dark branches
    -- stay in view (instead of zooming into the middle); it always covers the whole window
    local function fitPicture()
        if not (bgImg and bgImg.Parent and layer and layer.Parent) then return end
        local w, h = layer.AbsoluteSize.X, layer.AbsoluteSize.Y
        if w <= 0 or h <= 0 then return end
        local k = math.max(w / 960, h / 540)
        bgImg.AnchorPoint = Vector2.new(0, 0.5)
        bgImg.Position = UDim2.new(0, 0, 0.5, 0)
        bgImg.Size = UDim2.fromOffset(math.ceil(960 * k), math.ceil(540 * k))
    end
    layer:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitPicture)
    fitPicture()
    if imgAsset then bgImg.Image = imgAsset; bgImg.Visible = true end
end

_G.__EllaAngelSkin_HOOD = function(themeName)
    if not MainBody then return end
    local on = (themeName == "Angel Lace")
    local tt = MainBody:FindFirstChild("TitleText")
    -- outline on the left menu only
    if Sidebar then
        local so = Sidebar:FindFirstChild("SidebarOutline")
        if not so then
            so = Instance.new("UIStroke")
            so.Name = "SidebarOutline"
            so.Color = Color3.fromRGB(150, 150, 165)
            so.Thickness = 2
            so.Transparency = 0.1
            so.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            so.Parent = Sidebar
        end
        so.Enabled = on
    end
    local rim = WindowOuterBorder and WindowOuterBorder:FindFirstChild("AngelRim")
    local inner = MainBody:FindFirstChild("AngelInnerLine")
    if not on then
        if layer and layer.Parent then layer.Visible = false end
        if rim then rim.Enabled = false end
        if inner then inner.Enabled = false end
        if tt and origFont then tt.Font = origFont end
        pcall(haloRoot, PanelingSection, true); pcall(haloRoot, Sidebar, true)
        if themeName == "Chobits" then
            for _, n in ipairs({"ChobitsStickers", "ChobitsTile", "ChobitsDecor"}) do
                local o = MainBody:FindFirstChild(n)
                if o then o.Visible = true end
            end
        end
        return
    end

    build()
    layer.Visible = true
    loadPicture()

    -- remove anything the Chobits skin left behind (it is re-made if you switch back to Chobits)
    for _, n in ipairs({"ChobitsGradient", "ChobitsInnerLine", "ChobitsDecor", "ChobitsStickers", "ChobitsTile"}) do
        local o = MainBody:FindFirstChild(n)
        if o then o:Destroy() end
    end
    local ob = WindowOuterBorder and WindowOuterBorder:FindFirstChild("ChobitsRim")
    if ob then ob:Destroy() end
    local hb = MainBody:FindFirstChild("HeaderBar")
    if hb then
        local hg = hb:FindFirstChild("ChobitsGradient"); if hg then hg:Destroy() end
        hb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hb.BackgroundTransparency = 0.05
        local line = hb:FindFirstChild("PinkLineAccent")
        if line then line.BackgroundColor3 = Color3.fromRGB(200, 200, 212) end
        local glow = hb:FindFirstChild("PinkHeaderGlow")
        if glow then glow.BackgroundColor3 = Color3.fromRGB(215, 215, 226); glow.BackgroundTransparency = 0.6 end
    end
    for _, n in ipairs({"StrawberryPatternFallback", "EllaStarBackground", "EllarougBackground", "EllaLetterBackground", "EllaWhiteSparkleBackground"}) do
        local o = MainBody:FindFirstChild(n)
        if o then o.Visible = false end
    end

    MainBody.BackgroundColor3 = Color3.fromRGB(250, 250, 252)
    MainBody.BackgroundTransparency = 0
    if WindowOuterBorder then WindowOuterBorder.BackgroundColor3 = Color3.fromRGB(226, 226, 233); WindowOuterBorder.BackgroundTransparency = 1 end

    -- thin lace-grey outline outside, white line inside
    if not rim then rim = mk("UIStroke", {Name = "AngelRim", Color = Color3.fromRGB(204, 204, 215), Thickness = 1.5, Transparency = 0.5}, WindowOuterBorder) end
    rim.Enabled = true
    if not inner then inner = mk("UIStroke", {Name = "AngelInnerLine", Color = Color3.fromRGB(255, 255, 255), Thickness = 1.5, Transparency = 0.05}, MainBody) end
    inner.Enabled = false

    -- cursive title like the quotes in your picture
    if tt then
        if not origFont then origFont = tt.Font end
        tt.Font = Enum.Font.Fondamento
        tt.TextSize = 26
        tt.TextColor3 = Color3.fromRGB(40, 40, 48)
    end
    if ProfileStrip then ProfileStrip.BackgroundColor3 = Color3.fromRGB(246, 246, 249) end
    pcall(haloRoot, PanelingSection, false); pcall(haloRoot, Sidebar, false)
    if fovCircle then fovCircle.Color = Color3.fromRGB(120, 120, 132) end
    if hcFovCircle then hcFovCircle.Color = Color3.fromRGB(120, 120, 132) end
    if _G.__EllaRefreshNav_HOOD then pcall(_G.__EllaRefreshNav_HOOD) end
end
end
-- ============ END ANGEL LACE SKIN ============

-- ============ WEATHER (rain, snow, hearts...) + TIME CHANGER ============
-- Weather is drawn on the screen (no pictures needed). Time changer sets the game's clock (Lighting.ClockTime).
do
local RunSvc = game:GetService("RunService")
local Light = game:GetService("Lighting")
local WX = {}
_G.__EllaWX_HOOD = WX

local function def(k, v) if _G[k] == nil then _G[k] = v end end
def("WXRain", false); def("WXSnow", false); def("WXHearts", false); def("WXStars", false); def("WXPetals", false)
def("WXLightning", false); def("WXSnowGround", true)
def("WXAmount", 50); def("WXSpeed", 50); def("WXSize", 50); def("WXWind", 0)
def("TimeChangerOn", false); def("TimeOfDay", 14); def("TimeCycle", false); def("TimeCycleSpeed", 4)

local MODES = {
    {key = "WXRain",   kind = "line", color = Color3.fromRGB(205, 218, 240), base = 150, vmin = 900, vmax = 1400, smin = 1, smax = 2},
    {key = "WXHearts", kind = "text", glyph = "\u{2661}", color = Color3.fromRGB(255, 170, 205), base = 24, vmin = 50, vmax = 110, smin = 14, smax = 26, sway = 40, spin = 40},
    {key = "WXStars",  kind = "text", glyph = "\u{2726}", color = Color3.fromRGB(255, 244, 180), base = 28, vmin = 40, vmax = 100, smin = 10, smax = 20, sway = 25, twinkle = true},
    {key = "WXPetals", kind = "text", glyph = "\u{273F}", color = Color3.fromRGB(255, 192, 214), base = 26, vmin = 50, vmax = 120, smin = 14, smax = 24, sway = 50, spin = 60},
}

local fxGui, fxRoot, flashFrame
local pools = {}
local W, H = 1920, 1080
local t, flash, nextFlash, secondFlash = 0, 0, 5, nil
local lastGame, changerWasOn = Light.ClockTime, false
local conn

local function randf(a, b) return a + math.random() * (b - a) end

local function ensureGui()
    if fxGui and fxGui.Parent then return true end
    local pg = PlayerGui or game:GetService("Players").LocalPlayer:FindFirstChildOfClass("PlayerGui")
    if not pg then return false end
    fxGui = Instance.new("ScreenGui")
    fxGui.Name = "EllaWeatherFX"
    fxGui.ResetOnSpawn = false
    fxGui.IgnoreGuiInset = true
    fxGui.DisplayOrder = -1          -- under your menu and the game's own buttons
    fxGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    fxGui.Parent = pg
    fxRoot = Instance.new("Frame")
    fxRoot.Name = "Root"; fxRoot.Size = UDim2.new(1, 0, 1, 0); fxRoot.BackgroundTransparency = 1
    fxRoot.BorderSizePixel = 0; fxRoot.ClipsDescendants = true; fxRoot.Active = false; fxRoot.Parent = fxGui
    flashFrame = Instance.new("Frame")
    flashFrame.Name = "Flash"; flashFrame.Size = UDim2.new(1, 0, 1, 0); flashFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    flashFrame.BackgroundTransparency = 1; flashFrame.BorderSizePixel = 0; flashFrame.ZIndex = 3; flashFrame.Active = false
    flashFrame.Parent = fxRoot
    pools = {}
    return true
end

local function resetP(p, m, fromTop)
    p.x = randf(-100, W + 100)
    p.y = fromTop and randf(-80, -10) or randf(-60, H)
    p.v = randf(m.vmin, m.vmax)
    p.s = randf(m.smin, m.smax)
    p.ph = randf(0, 6.28)
    p.rot = randf(0, 360)
    p.al = randf(0.3, 0.75)
end

local function newParticle(m)
    local o
    if m.kind == "text" then
        o = Instance.new("TextLabel")
        o.BackgroundTransparency = 1; o.Text = m.glyph; o.Font = Enum.Font.GothamBold
        o.TextColor3 = m.color; o.TextSize = 18; o.Size = UDim2.fromOffset(40, 40); o.TextTransparency = 0.15
    else
        o = Instance.new("Frame")
        o.BorderSizePixel = 0; o.BackgroundColor3 = m.color
        if m.kind == "dot" then
            local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = o
        end
    end
    o.AnchorPoint = Vector2.new(0.5, 0.5)
    o.ZIndex = 1
    o.Parent = fxRoot
    local p = {o = o}
    resetP(p, m, false)
    if m.kind ~= "text" then o.BackgroundTransparency = 1 - p.al end
    return p
end

local function stepMode(m, dt, speedMul, sizeMul, wind)
    local pool = pools[m.key]
    if not pool then pool = {}; pools[m.key] = pool end
    local enabled = (_G[m.key] == true)
    local target = enabled and math.floor(m.base * (math.clamp(tonumber(_G.WXAmount) or 50, 0, 100) / 50) + 0.5) or 0
    local added = 0
    while #pool < target and added < 15 do
        pool[#pool + 1] = newParticle(m); added = added + 1
    end
    while #pool > target do
        local p = table.remove(pool)
        if p and p.o then p.o:Destroy() end
    end
    for i = 1, #pool do
        local p = pool[i]
        local o = p.o
        p.y = p.y + p.v * speedMul * dt
        local sw = m.sway and (math.sin(t * 1.3 + p.ph) * m.sway) or 0
        p.x = p.x + (wind + sw) * dt
        if m.spin then p.rot = p.rot + m.spin * dt * ((p.ph > 3.14) and 1 or -1) end
        if p.y > H + 40 then resetP(p, m, true) end
        if p.x > W + 120 then p.x = -80 elseif p.x < -120 then p.x = W + 80 end
        o.Position = UDim2.fromOffset(p.x, p.y)
        if m.kind == "line" then
            o.Size = UDim2.fromOffset(math.max(1, p.s * sizeMul * 0.9), math.max(6, p.s * 9 * sizeMul))
            o.Rotation = -math.deg(math.atan2(wind, math.max(1, p.v * speedMul)))
        elseif m.kind == "dot" then
            local d = math.max(2, p.s * sizeMul)
            o.Size = UDim2.fromOffset(d, d)
        else
            o.TextSize = math.max(8, math.floor(p.s * sizeMul + 0.5))
            o.Rotation = p.rot
            if m.twinkle then o.TextTransparency = 0.1 + 0.6 * math.abs(math.sin(t * 2 + p.ph)) end
        end
    end
end


-- ===== snow in the map: flakes fall around the camera + the ground / roofs turn white (only you see it) =====
local snowPart, snowEmitter
local snowSaved, terrSaved = {}, {}
local groundApplied, groundBusy, groundConn = false, false, nil
local SNOW_COLOR = Color3.fromRGB(242, 246, 255)
local BAD_MAT = {[Enum.Material.Neon] = true, [Enum.Material.Glass] = true, [Enum.Material.ForceField] = true}

local function snowable(p)
    if not p:IsA("BasePart") or p:IsA("Terrain") then return false end
    if p.Transparency > 0.6 or BAD_MAT[p.Material] then return false end
    local s = p.Size
    if s.X * s.Z < 36 or s.Y > 16 then return false end          -- only big flat things (ground, roofs, sidewalks)
    if p.CFrame.UpVector.Y < 0.95 then return false end           -- facing up
    local cam = workspace.CurrentCamera
    if cam and p:IsDescendantOf(cam) then return false end
    local m = p:FindFirstAncestorWhichIsA("Model")
    if m and m:FindFirstChildOfClass("Humanoid") then return false end   -- players / npcs
    return true
end

local function snowOne(p)
    if snowSaved[p] or not snowable(p) then return end
    snowSaved[p] = {p.Color, p.Material}
    p.Color = SNOW_COLOR
    p.Material = Enum.Material.Snow
end

local function applyGround()
    if groundApplied or groundBusy then return end
    groundBusy = true
    task.spawn(function()
        local list = workspace:GetDescendants()
        for i = 1, #list do
            if _G.WXSnow ~= true or _G.WXSnowGround == false then break end
            pcall(snowOne, list[i])
            if i % 300 == 0 then task.wait() end
        end
        pcall(function()
            local terr = workspace.Terrain
            for _, mat in ipairs({Enum.Material.Grass, Enum.Material.LeafyGrass, Enum.Material.Ground, Enum.Material.Sand,
                Enum.Material.Mud, Enum.Material.Asphalt, Enum.Material.Concrete, Enum.Material.Pavement, Enum.Material.Rock}) do
                if terrSaved[mat] == nil then terrSaved[mat] = terr:GetMaterialColor(mat) end
                terr:SetMaterialColor(mat, SNOW_COLOR)
            end
        end)
        groundConn = workspace.DescendantAdded:Connect(function(d)
            if d:IsA("BasePart") then task.defer(function() pcall(snowOne, d) end) end
        end)
        groundApplied = true
        groundBusy = false
    end)
end

local function restoreGround()
    if groundBusy then return end
    groundBusy = true
    if groundConn then groundConn:Disconnect(); groundConn = nil end
    local list = {}
    for p, v in pairs(snowSaved) do list[#list + 1] = {p, v} end
    snowSaved = {}
    local terrList = terrSaved
    terrSaved = {}
    groundApplied = false
    task.spawn(function()
        for i, e in ipairs(list) do
            local p, v = e[1], e[2]
            if p and p.Parent then p.Color = v[1]; p.Material = v[2] end
            if i % 400 == 0 then task.wait() end
        end
        pcall(function()
            for mat, c in pairs(terrList) do workspace.Terrain:SetMaterialColor(mat, c) end
        end)
        groundBusy = false
    end)
end

local function updateSnowEmitter(on)
    local cam = workspace.CurrentCamera
    if not on or not cam then
        if snowPart then snowPart:Destroy(); snowPart, snowEmitter = nil, nil end
        return
    end
    if not (snowPart and snowPart.Parent) then
        snowPart = Instance.new("Part")
        snowPart.Name = "EllaSnowEmitter"
        snowPart.Anchored = true; snowPart.CanCollide = false; snowPart.CanQuery = false; snowPart.CanTouch = false
        snowPart.Transparency = 1
        snowPart.Size = Vector3.new(110, 1, 110)
        snowPart.Parent = cam
        snowEmitter = Instance.new("ParticleEmitter")
        snowEmitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
        snowEmitter.Color = ColorSequence.new(Color3.fromRGB(255, 255, 255))
        snowEmitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.1, 0.2),
            NumberSequenceKeypoint.new(0.9, 0.2), NumberSequenceKeypoint.new(1, 1)})
        snowEmitter.Lifetime = NumberRange.new(8, 10)
        snowEmitter.EmissionDirection = Enum.NormalId.Bottom
        snowEmitter.SpreadAngle = Vector2.new(12, 12)
        snowEmitter.LightEmission = 0.25
        snowEmitter.Rotation = NumberRange.new(0, 360)
        snowEmitter.RotSpeed = NumberRange.new(-40, 40)
        snowEmitter.Parent = snowPart
    end
    local amount = math.clamp(tonumber(_G.WXAmount) or 50, 0, 100) / 50
    local sp = 0.3 + (math.clamp(tonumber(_G.WXSpeed) or 50, 0, 100) / 100) * 1.7
    local sz = 0.15 + (math.clamp(tonumber(_G.WXSize) or 50, 0, 100) / 100) * 0.7
    local wind = math.clamp(tonumber(_G.WXWind) or 0, -100, 100)
    snowEmitter.Rate = 250 * amount
    snowEmitter.Speed = NumberRange.new(6 * sp, 10 * sp)
    snowEmitter.Size = NumberSequence.new(sz)
    snowEmitter.Acceleration = Vector3.new(wind * 0.12, 0, 0)
    snowPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 45, 0))
end

local function clearAll()
    for _, pool in pairs(pools) do
        for _, p in ipairs(pool) do if p.o then p.o:Destroy() end end
    end
    pools = {}
    if fxGui then fxGui:Destroy() end
    fxGui, fxRoot, flashFrame = nil, nil, nil
end

function WX.Stop(restoreTime)
    if conn then conn:Disconnect(); conn = nil end
    pcall(updateSnowEmitter, false)
    pcall(function() if groundApplied then restoreGround() end end)
    clearAll()
    if restoreTime and changerWasOn then pcall(function() Light.ClockTime = lastGame end) end
end

local function loop(dt)
    if __EllaRun ~= _G.__EllaRunId_HOOD then WX.Stop(false) return end
    if _G.AdisKilled_HOOD then WX.Stop(true) return end
    dt = math.min(dt or 0.016, 0.05)
    t = t + dt

    -- ===== time changer (game clock) =====
    if _G.TimeChangerOn == true then
        if _G.TimeCycle == true then
            local perSec = (tonumber(_G.TimeCycleSpeed) or 4) / 60   -- hours per real second
            _G.TimeOfDay = ((tonumber(_G.TimeOfDay) or 14) + perSec * dt) % 24
        end
        local want = math.clamp(tonumber(_G.TimeOfDay) or 14, 0, 24)
        if math.abs(Light.ClockTime - want) > 0.002 then Light.ClockTime = want end
        changerWasOn = true
    else
        if changerWasOn then
            changerWasOn = false
            pcall(function() Light.ClockTime = lastGame end)   -- back to the game's own time
        end
        lastGame = Light.ClockTime
    end

    -- ===== snow in the map =====
    local snowOn = (_G.WXSnow == true)
    pcall(updateSnowEmitter, snowOn)
    local groundOn = snowOn and (_G.WXSnowGround ~= false)
    if groundOn and not groundApplied and not groundBusy then
        applyGround()
    elseif (not groundOn) and groundApplied and not groundBusy then
        restoreGround()
    end

    -- ===== weather (on the screen) =====
    local any = (_G.WXLightning == true)
    if not any then
        for _, m in ipairs(MODES) do
            if _G[m.key] == true then any = true break end
        end
    end
    if not any then
        if fxGui then clearAll() end
        return
    end
    if not ensureGui() then return end
    local sz = fxGui.AbsoluteSize
    if sz.X > 0 and sz.Y > 0 then W, H = sz.X, sz.Y end

    local speedMul = 0.3 + (math.clamp(tonumber(_G.WXSpeed) or 50, 0, 100) / 100) * 1.7
    local sizeMul  = 0.4 + (math.clamp(tonumber(_G.WXSize) or 50, 0, 100) / 100) * 1.6
    local wind     = math.clamp(tonumber(_G.WXWind) or 0, -100, 100) * 4   -- pixels per second

    for _, m in ipairs(MODES) do stepMode(m, dt, speedMul, sizeMul, wind) end

    -- lightning: a short white flash, sometimes twice
    if _G.WXLightning == true then
        nextFlash = nextFlash - dt
        if nextFlash <= 0 then
            flash = 1
            nextFlash = randf(4, 11)
            if math.random() < 0.6 then secondFlash = 0.14 end
        end
        if secondFlash then
            secondFlash = secondFlash - dt
            if secondFlash <= 0 then flash = 1; secondFlash = nil end
        end
    end
    flash = math.max(0, flash - dt * 3.2)
    if flashFrame then flashFrame.BackgroundTransparency = 1 - 0.55 * flash * flash end
end

conn = RunSvc.Heartbeat:Connect(loop)
if _G.__EllaKillHooks_HOOD then
    table.insert(_G.__EllaKillHooks_HOOD, function() WX.Stop(true) end)
end
end
-- ============ END WEATHER / TIME CHANGER ============

ScreenGui.Parent = PlayerGui
_G.__EllaScreenGui_HOOD = ScreenGui

-- ============ SOFT SHADOW PANELS + BIGGER TEXT + BUTTON COLOR ============
-- PANEL_COLOR / PANEL_ALPHA: the panel is a soft grey-white "shadow" and you can still see the picture behind.
--   PANEL_ALPHA: 0 = solid, 1 = invisible (higher = more picture shows).
-- BUTTON_COLOR: the color of the buttons / rows. TEXT_BONUS: how many sizes bigger the text is.
if _G.CurrentTheme ~= "Classic" and _G.CurrentTheme ~= "Classic Floral" and _G.CurrentTheme ~= "Lavender" then
    local PANEL_COLOR = Color3.fromRGB(255, 255, 255)
    local PANEL_ALPHA = 0.5
    local BUTTON_COLOR = Color3.fromRGB(255, 255, 255) -- pure white, change me
    local BUTTON_ALPHA = 0.1
    local TEXT_BONUS = 1
    local mine = {}      -- what we set last, so our own change never triggers another recolor
    local sizeMine = {}  -- text size we set last
    local function colorPanel(o)
        local m = mine[o]
        if m and o.BackgroundColor3 == m[1] and o.BackgroundTransparency == m[2] then return end
        pcall(function()
            o.BackgroundColor3 = PANEL_COLOR
            o.BackgroundTransparency = PANEL_ALPHA
            mine[o] = {o.BackgroundColor3, o.BackgroundTransparency}
        end)
    end
    local function colorButton(o)
        local m = mine[o]
        if m and o.BackgroundColor3 == m[1] and o.BackgroundTransparency == m[2] then return end
        pcall(function()
            if o.BackgroundTransparency < 0.95 then -- only real (filled) buttons / rows
                o.BackgroundColor3 = BUTTON_COLOR
                o.BackgroundTransparency = BUTTON_ALPHA
                mine[o] = {o.BackgroundColor3, o.BackgroundTransparency}
            end
        end)
    end
    local function bigText(o)
        if o.Name == "TitleText" or o.TextScaled then return end
        if sizeMine[o] and o.TextSize == sizeMine[o] then return end
        pcall(function()
            local bonus = o:IsA("TextBox") and 1 or TEXT_BONUS
            o.TextSize = math.min(o.TextSize + bonus, 28)
            sizeMine[o] = o.TextSize
        end)
    end
    local seen = {}
    local starSeen = {}
    local function shade(o)
        pcall(function()
            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                if o.TextStrokeTransparency >= 0.99 then
                    o.TextStrokeColor3 = Color3.fromRGB(20, 20, 30)
                    o.TextStrokeTransparency = 0.88
                end
                if not seen[o] then
                    seen[o] = true
                    bigText(o)
                    o:GetPropertyChangedSignal("TextSize"):Connect(function() bigText(o) end)
                    if o:IsA("TextButton") then
                        local sz = o.Size
                        -- only wide buttons / rows, not the small toggle dots
                        if (sz.X.Scale >= 0.3 or sz.X.Offset >= 60) and (sz.Y.Scale > 0 or sz.Y.Offset >= 18) then
                            colorButton(o)
                            o:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() colorButton(o) end)
                            o:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() colorButton(o) end)
                        end
                    end
                end
            end
            -- plain white sidebar, and no black stars in the header / background
            if (o.Name == "HeaderStar" or o.Name == "BgStar") and not starSeen[o] then
                starSeen[o] = true
                o.Visible = false
                o:GetPropertyChangedSignal("Visible"):Connect(function() if o.Visible then o.Visible = false end end)
            end
            if o:IsA("Frame") and (o.Name == "Sidebar" or o.Name == "HeaderBar") and not seen[o] then
                seen[o] = true
                local function white()
                    local m = mine[o]
                    if m and o.BackgroundColor3 == m[1] and o.BackgroundTransparency == m[2] then return end
                    pcall(function()
                        o.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                        -- header stays solid white; the sidebar is frosted white so the picture shows through
                        o.BackgroundTransparency = (o.Name == "Sidebar") and 0.32 or 0
                        mine[o] = {o.BackgroundColor3, o.BackgroundTransparency}
                    end)
                end
                white()
                o:GetPropertyChangedSignal("BackgroundColor3"):Connect(white)
                o:GetPropertyChangedSignal("BackgroundTransparency"):Connect(white)
            end
            if o:IsA("Frame") and (o.Name == "PanelLeft" or o.Name == "PanelRight" or o.Name == "SubTabsHeader") and not seen[o] then
                seen[o] = true
                colorPanel(o)
                o:GetPropertyChangedSignal("BackgroundColor3"):Connect(function() colorPanel(o) end)
                o:GetPropertyChangedSignal("BackgroundTransparency"):Connect(function() colorPanel(o) end)
            end
        end)
    end
    for _, o in ipairs(ScreenGui:GetDescendants()) do shade(o) end
    ScreenGui.DescendantAdded:Connect(function(o) task.defer(shade, o) end)
end
-- ============ END PANEL STYLE ============

-- ============ CLASSIC SKIN (warm ivory + tan, plain cards, sidebar on the left) ============
-- Looks only. It never touches any feature. If anything in here errors, the normal menu keeps working.
-- Change the colors in C below to make it yours.
if _G.CurrentTheme == "Classic" or _G.CurrentTheme == "Classic Floral" then
pcall(function()
    local FLORAL = (_G.CurrentTheme == "Classic Floral")
    local C = {
        page    = Color3.fromRGB(243, 235, 223),
        header  = Color3.fromRGB(250, 245, 236),
        sidebar = Color3.fromRGB(238, 227, 210),
        card    = Color3.fromRGB(236, 223, 204),
        line    = Color3.fromRGB(214, 196, 170),
        accent  = Color3.fromRGB(160, 124, 86),
        pick    = Color3.fromRGB(230, 212, 186),
        ink     = Color3.fromRGB(66, 50, 38),
        dim     = Color3.fromRGB(140, 120, 100),
    }
    if FLORAL then
        C = {
            page    = Color3.fromRGB(250, 241, 214),
            header  = Color3.fromRGB(252, 246, 226),
            sidebar = Color3.fromRGB(244, 236, 208),
            card    = Color3.fromRGB(247, 238, 214),
            line    = Color3.fromRGB(205, 196, 160),
            accent  = Color3.fromRGB(196, 128, 136),
            pick    = Color3.fromRGB(240, 214, 208),
            ink     = Color3.fromRGB(84, 66, 60),
            dim     = Color3.fromRGB(138, 120, 104),
        }
    end
    local function oc() return _G.CurrentTheme == "Classic" or _G.CurrentTheme == "Classic Floral" end
    local function stroke(o, col, th, name)
        local st = Instance.new("UIStroke")
        st.Name = name; st.Color = col; st.Thickness = th
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Parent = o
        return st
    end
    local function corner(o, r)
        local c = o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r); c.Parent = o
    end
    local function lock(o, prop, value)
        local function fix() if oc() and o[prop] ~= value then o[prop] = value end end
        fix()
        o:GetPropertyChangedSignal(prop):Connect(fix)
    end

    local win = ScreenGui:FindFirstChild("WindowOuterBorder")
    if not win then return end
    local main = win:FindFirstChild("MainBody", true)
    if not main then return end
    local function find(n) return ScreenGui:FindFirstChild(n, true) end

    -- window + page
    win.BackgroundColor3 = C.line
    local inner = win:FindFirstChild("InnerSpacer")
    if inner then inner.BackgroundColor3 = C.page end
    main.BackgroundColor3 = C.page
    main.BorderSizePixel = 0

    -- hide every picture / star / decoration and keep it hidden
    local function hideForever(o)
        if not o then return end
        pcall(function()
            o.Visible = false
            o:GetPropertyChangedSignal("Visible"):Connect(function()
                if o.Visible and oc() then o.Visible = false end
            end)
        end)
    end
    for _, n in ipairs({"StrawberryLaceBackground", "StrawberryPatternFallback", "EllaStarBackground",
        "EllarougBackground", "EllaLetterBackground", "EllaWhiteSparkleBackground", "MyMelodyChar"}) do
        hideForever(main:FindFirstChild(n))
    end
    hideForever(find("PinkLineAccent"))
    hideForever(find("PinkHeaderGlow"))
    hideForever(find("DateText"))
    hideForever(find("MyMelodyIcon"))


    -- flower picture behind everything (Classic Floral only)
    if FLORAL then
        pcall(function()
            local gca = getcustomasset or getsynasset
            if writefile and gca then
                writefile("EllaFloralBG.jpg", _G.__EllaB64_HOOD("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"))
                local img = Instance.new("ImageLabel")
                img.Name = "ClassicFloralBG"
                img.Size = UDim2.new(1, 0, 1, 0)
                img.BackgroundTransparency = 1
                img.BorderSizePixel = 0
                img.ScaleType = Enum.ScaleType.Stretch
                img.Image = gca("EllaFloralBG.jpg")
                img.ZIndex = 0
                img.Parent = main
                local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(0, 8); ic.Parent = img
            end
        end)
    end

    -- header: plain bar with a thin line under it
    local header = find("HeaderBar")
    if header then
        lock(header, "BackgroundColor3", C.header)
        lock(header, "BackgroundTransparency", FLORAL and 0.1 or 0)
        stroke(header, C.line, 1, "ClassicHeaderLine")
    end
    local title = find("TitleText")
    if title then
        title.Font = Enum.Font.GothamBold
        lock(title, "TextColor3", C.ink)
    end
    local sub = find("TitleAccent")
    if sub then lock(sub, "TextColor3", C.dim) end

    -- sidebar: flat panel with a divider
    local sb = find("Sidebar")
    if sb then
        lock(sb, "BackgroundColor3", C.sidebar)
        lock(sb, "BackgroundTransparency", FLORAL and 0.15 or 0)
        stroke(sb, C.line, 1, "ClassicSideLine")
    end

    -- style helpers
    local function styleNavItem(btn)
        if btn:GetAttribute("ClassicNav") then return end
        btn:SetAttribute("ClassicNav", true)
        corner(btn, 8)
        local tick = btn:FindFirstChild("Tick")
        local st = stroke(btn, C.line, 1, "ClassicNavStroke")
        local function sync()
            if not oc() then return end
            local sel = tick and tick.Visible
            local bgc = sel and C.pick or C.sidebar
            if btn.BackgroundColor3 ~= bgc then btn.BackgroundColor3 = bgc end
            if btn.BackgroundTransparency ~= 0 then btn.BackgroundTransparency = 0 end
            local sc = sel and C.accent or C.sidebar
            if st.Color ~= sc then st.Color = sc end
            local tc = sel and C.ink or C.dim
            if btn.TextColor3 ~= tc then btn.TextColor3 = tc end
        end
        sync()
        btn:GetPropertyChangedSignal("BackgroundColor3"):Connect(sync)
        btn:GetPropertyChangedSignal("BackgroundTransparency"):Connect(sync)
        btn:GetPropertyChangedSignal("TextColor3"):Connect(sync)
        if tick then tick:GetPropertyChangedSignal("Visible"):Connect(sync) end
    end

    local function stylePanel(o)
        if o:GetAttribute("ClassicPanel") then return end
        o:SetAttribute("ClassicPanel", true)
        corner(o, 8)
        stroke(o, C.line, 1, "ClassicPanelStroke")
        lock(o, "BackgroundColor3", C.page)
        lock(o, "BackgroundTransparency", FLORAL and 0.2 or 0)
    end

    local function styleRow(o)
        if o:GetAttribute("ClassicRow") then return end
        o:SetAttribute("ClassicRow", true)
        o.BackgroundColor3 = C.card
        o.BackgroundTransparency = FLORAL and 0.1 or 0
        corner(o, 6)
        stroke(o, C.line, 1, "ClassicRowStroke")
        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, 10); p.PaddingRight = UDim.new(0, 8)
        p.Parent = o
    end

    local function styleChip(btn)
        local st = btn:FindFirstChild("ChipStroke")
        if not st or btn:GetAttribute("ClassicChip") then return end
        btn:SetAttribute("ClassicChip", true)
        local function apply()
            if not oc() then return end
            local c = btn.BackgroundColor3
            if c.R < 0.15 and c.G < 0.15 and c.B < 0.15 then btn:SetAttribute("ClassicOn", true)
            elseif c.R > 0.95 and c.G > 0.95 and c.B > 0.95 then btn:SetAttribute("ClassicOn", false) end
            local on = btn:GetAttribute("ClassicOn") == true
            local bgc = on and C.pick or C.card
            if btn.BackgroundColor3 ~= bgc then btn.BackgroundColor3 = bgc end
            if btn.BackgroundTransparency ~= 0 then btn.BackgroundTransparency = 0 end
            local sc = on and C.accent or C.line
            if st.Color ~= sc then st.Color = sc end
            local tc = on and C.ink or C.dim
            if btn.TextColor3 ~= tc then btn.TextColor3 = tc end
        end
        apply()
        btn:GetPropertyChangedSignal("BackgroundColor3"):Connect(apply)
        btn:GetPropertyChangedSignal("TextColor3"):Connect(apply)
        st:GetPropertyChangedSignal("Color"):Connect(apply)
    end

    -- text: always dark on the light cards
    local function styleText(o)
        if not oc() then return end
        pcall(function()
            if o.Name == "KillSwitchText" or o:GetAttribute("KeepColor") then return end
            local c = o.TextColor3
            if c.R * 0.3 + c.G * 0.59 + c.B * 0.11 > 0.55 then
                o.TextColor3 = o:IsA("TextBox") and C.ink or C.dim
            end
        end)
    end

    local function process(o)
        pcall(function()
            local n = o.Name
            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                if n:find("^NavGroup_") then hideForever(o) return end
                styleText(o)
                if not o:GetAttribute("ClassicText") then
                    o:SetAttribute("ClassicText", true)
                    o:GetPropertyChangedSignal("TextColor3"):Connect(function() styleText(o) end)
                end
                if o:IsA("TextButton") then
                    if n:find("^NavItem_") then styleNavItem(o)
                    elseif o:FindFirstChild("ChipStroke") then styleChip(o) end
                end
            elseif o:IsA("Frame") then
                if n == "PanelLeft" or n == "PanelRight" or n == "SubTabsHeader" then stylePanel(o)
                elseif n:find("^SwitchRow_") or n:find("^ToggleRow_") then styleRow(o) end
            end
        end)
    end

    for _, o in ipairs(ScreenGui:GetDescendants()) do process(o) end
    ScreenGui.DescendantAdded:Connect(function(o) task.defer(process, o) end)
end)
end
-- ============ END CLASSIC SKIN ============

-- ============ LAVENDER SKIN (matches the Ella Main lavender mockup) ============
-- Colours come from the "Lavender" preset above. This block only changes how things LOOK:
--   70px icon rail on the left (bear logo where the "E" was, line icons, KILL at the bottom),
--   header with the page name + the date + minimise (old "Ella Main" title removed),
--   card rows, pill switches, square-thumb sliders, grip resize handle.
if _G.CurrentTheme == "Lavender" then
pcall(function()

    local P = _G.__EllaLavPalettes_HOOD[_G.__EllaLavTheme_HOOD] or _G.__EllaLavPalettes_HOOD.Lavender
    local function rgb(t) return Color3.fromRGB(t[1], t[2], t[3]) end
    local C = {
        page = rgb(P.win), header = rgb(P.h2), h1 = rgb(P.h1), h2 = rgb(P.h2),
        rail = rgb(P.rail), railTop = rgb(P.rail), railBot = rgb(P.rail),
        card = rgb(P.card), rowTop = rgb(P.card), rowBot = rgb(P.card), pick = rgb(P.card),
        sunk = rgb(P.sunk), line = rgb(P.line), rowLine = rgb(P.line), edge = rgb(P.edge),
        accent = rgb(P.acc), tx = rgb(P.tx), sel = rgb(P.tx), ink = rgb(P.ink),
        dim = rgb(P.mute), navDim = rgb(P.mute), onacc = rgb(P.onacc), onh = rgb(P.onh),
        track = rgb(P.sunk), swOff = rgb(P.sunk), swLine = rgb(P.line), grip = rgb(P.mute),
        white = Color3.fromRGB(255, 255, 255),
    }
    local L = ColorPresets["Lavender"]
    local function oc() return _G.CurrentTheme == "Lavender" end

    local function corner(o, r)
        local c = o:FindFirstChildOfClass("UICorner") or Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, r); c.Parent = o
        return c
    end
    local function stroke(o, col, th, name)
        local st = o:FindFirstChild(name) or Instance.new("UIStroke")
        st.Name = name; st.Color = col; st.Thickness = th
        st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        st.Parent = o
        return st
    end
    local function gradient(o, top, bot, name)
        local g = o:FindFirstChild(name) or Instance.new("UIGradient")
        g.Name = name; g.Rotation = 90; g.Color = ColorSequence.new(top, bot); g.Parent = o
        return g
    end
    -- colour keys, in the order used to find which palette colour a locked value is
    local C_ORDER = {"white", "page", "card", "rail", "ink", "line", "accent", "dim", "sunk", "edge",
        "h1", "h2", "tx", "onacc", "onh", "header", "rowLine", "rowTop", "rowBot", "pick", "track",
        "swOff", "swLine", "grip", "railTop", "railBot", "sel", "navDim"}
    local function lock(o, prop, value)
        -- a locked colour follows the palette, so picking a new colour in Settings > General
        -- recolours it straight away instead of the lock putting the old colour back
        local key
        if typeof(value) == "Color3" then
            for _, k in ipairs(C_ORDER) do
                if C[k] == value then key = k break end
            end
        end
        local function fix()
            if not oc() then return end
            local want = key and C[key] or value
            if o[prop] ~= want then o[prop] = want end
        end
        fix()
        o:GetPropertyChangedSignal(prop):Connect(fix)
    end
    local function hideForever(o)
        if not o then return end
        pcall(function()
            o.Visible = false
            o:GetPropertyChangedSignal("Visible"):Connect(function()
                if o.Visible and oc() then o.Visible = false end
            end)
        end)
    end

    local win = ScreenGui:FindFirstChild("WindowOuterBorder")
    if not win then return end
    local main = win:FindFirstChild("MainBody", true)
    if not main then return end
    local function find(n) return ScreenGui:FindFirstChild(n, true) end

    -- ===== window shell =====
    win.BackgroundColor3 = C.edge
    local wc = win:FindFirstChildOfClass("UICorner"); if wc then wc.CornerRadius = UDim.new(0, 0) end
    local inner = win:FindFirstChild("InnerSpacer")
    if inner then
        inner.BackgroundColor3 = C.page
        local ic = inner:FindFirstChildOfClass("UICorner"); if ic then ic.CornerRadius = UDim.new(0, 0) end
    end
    main.BackgroundColor3 = C.page
    main.BorderSizePixel = 0
    local mc = main:FindFirstChildOfClass("UICorner"); if mc then mc.CornerRadius = UDim.new(0, 0) end

    -- hide the old pictures / decorations and keep them hidden
    for _, n in ipairs({"StrawberryLaceBackground", "StrawberryPatternFallback", "EllaStarBackground",
        "EllarougBackground", "EllaLetterBackground", "EllaWhiteSparkleBackground", "MyMelodyChar"}) do
        hideForever(main:FindFirstChild(n))
    end
    hideForever(find("PinkLineAccent"))
    hideForever(find("PinkHeaderGlow"))
    hideForever(find("DateText"))
    hideForever(find("MyMelodyIcon"))

    -- (corner bear removed) - also clear any bear left from an older run
    pcall(function()
        for _, o in ipairs(main:GetChildren()) do
            if o.Name == "LavenderBear" then o:Destroy() end
        end
    end)

    -- ===== REMOVE THE OLD SYSTEM: old title, old icons, header stars, profile card =====
    for _, n in ipairs({"TitleText", "TitleAccent", "MyMelodyKillSwitch", "MyMelodyIcon", "DateText", "LavLogo"}) do
        hideForever(find(n))
    end
    if type(_G.__EllaHeaderStars_HOOD) == "table" then
        for _, st in ipairs(_G.__EllaHeaderStars_HOOD) do hideForever(st) end
    end

    -- ===== LAYOUT like the mockup: rail on the left (full height), header + pages on the right =====
    local RAIL_W, HEAD_H, SB_H = 64, 42, 29
    local sb = find("Sidebar")
    local header = find("HeaderBar")
    local layout = find("LayoutContent")
    local work = find("WorkspaceFrame")
    local ps = find("PanelingSection")
    local subHeader = find("SubTabsHeader")

    if sb then
        sb.Parent = main
        lock(sb, "Position", UDim2.new(0, 0, 0, HEAD_H))
        lock(sb, "Size", UDim2.new(0, RAIL_W, 1, -HEAD_H - SB_H))
        lock(sb, "BackgroundColor3", C.rail)
        lock(sb, "BackgroundTransparency", 0)
        sb.BorderSizePixel = 0
        sb.ZIndex = 3
        local railLine = Instance.new("Frame")
        railLine.Name = "LavRailLine"
        railLine.AnchorPoint = Vector2.new(1, 0)
        railLine.Position = UDim2.new(1, 0, 0, 0)
        railLine.Size = UDim2.new(0, 1, 1, 0)
        railLine.BackgroundColor3 = C.line
        railLine.BorderSizePixel = 0
        railLine.ZIndex = 4
        railLine.Parent = sb
    end
    if header then
        lock(header, "Position", UDim2.new(0, 0, 0, 0))
        lock(header, "Size", UDim2.new(1, 0, 0, HEAD_H))
        lock(header, "BackgroundColor3", C.white)
        lock(header, "BackgroundTransparency", 0)
        local hg = gradient(header, C.h1, C.h2, "LavHeaderGrad")
        hg.Rotation = 0
        local hc = header:FindFirstChildOfClass("UICorner"); if hc then hc:Destroy() end
        local hl = Instance.new("Frame")
        hl.Name = "LavHeaderLine"
        hl.Position = UDim2.new(0, 0, 1, -1)
        hl.Size = UDim2.new(1, 0, 0, 1)
        hl.BackgroundColor3 = C.line
        hl.BackgroundTransparency = 1
        hl.BorderSizePixel = 0
        hl.ZIndex = 6
        hl.Parent = header
    end
    if layout then
        lock(layout, "Position", UDim2.new(0, RAIL_W, 0, HEAD_H))
        lock(layout, "Size", UDim2.new(1, -RAIL_W, 1, -HEAD_H - SB_H))
    end
    if work then
        lock(work, "Position", UDim2.new(0, 0, 0, 0))
        lock(work, "Size", UDim2.new(1, 0, 1, 0))
        local pad = work:FindFirstChild("LavBodyPad") or Instance.new("UIPadding")
        pad.Name = "LavBodyPad"
        pad.PaddingLeft = UDim.new(0, 18)
        pad.PaddingRight = UDim.new(0, 18)
        pad.Parent = work
    end
    if subHeader then
        lock(subHeader, "BackgroundTransparency", 1)
        lock(subHeader, "Position", UDim2.new(0, 0, 0, 12))
    end
    local div = find("SubTabsDivider")
    if div then lock(div, "BackgroundColor3", C.rowLine) end
    if ps then
        -- page area: 14px space on top and bottom (like the mockup), a bit lower when there are page chips
        local function fixPS()
            if not oc() then return end
            -- page chips showing (Settings: general / ui toggle / ...) -> start the page BELOW them.
            -- (the old check read the position it had just set itself, so it jumped back up under the chips)
            local wantY, wantH = 16, -34
            if subHeader and subHeader.Visible then wantY, wantH = 60, -78 end
            local wp, wsz = UDim2.new(0, 0, 0, wantY), UDim2.new(1, 0, 1, wantH)
            if ps.Position ~= wp then ps.Position = wp end
            if ps.Size ~= wsz then ps.Size = wsz end
        end
        fixPS()
        ps:GetPropertyChangedSignal("Position"):Connect(fixPS)
        ps:GetPropertyChangedSignal("Size"):Connect(fixPS)
        if subHeader then subHeader:GetPropertyChangedSignal("Visible"):Connect(fixPS) end
    end

    -- ===== header: page name + small grey word (like "Aim  assist"), zoom buttons, minimise =====
    local SUBTITLE = {
        combat = "assist", visuals = "overlay", esp = "overlay", whitelist = "friends & teleport", teleport = "travel",
        ["skin changer"] = "skins", avatar = "character", clipbot = "character", protection = "safety",
        settings = "colour & interface", ["hood customs"] = "assist",
    }
    local RENAME = {Char = "Avatar", Speed = "Movement", ["Anti Aim View"] = "Protection"}
    local pageTitle, pageSub
    if header then
        local holder = Instance.new("Frame")
        holder.Name = "LavPageTitle"
        holder.BackgroundTransparency = 1
        holder.Position = UDim2.new(0, 14, 0, 0)
        holder.Size = UDim2.new(1, -130, 1, 0)
        holder.ClipsDescendants = true
        holder.ZIndex = 7
        holder.Parent = header
        local hl = Instance.new("UIListLayout")
        hl.FillDirection = Enum.FillDirection.Horizontal
        hl.VerticalAlignment = Enum.VerticalAlignment.Center
        hl.SortOrder = Enum.SortOrder.LayoutOrder
        hl.Padding = UDim.new(0, 8)
        hl.Parent = holder
        local function lbl(order, font, size, col)
            local t = Instance.new("TextLabel")
            t.LayoutOrder = order
            t.BackgroundTransparency = 1
            t.AutomaticSize = Enum.AutomaticSize.X
            t.Size = UDim2.new(0, 0, 0, 20)
            t.Font = font
            t.TextSize = size
            t.TextColor3 = col
            t.Text = ""
            t.ZIndex = 7
            t:SetAttribute("KeepColor", true)
            t.Parent = holder
            return t
        end
        local dot = Instance.new("Frame")
        dot.Name = "LavDot"
        dot.LayoutOrder = 0
        dot.Size = UDim2.fromOffset(9, 9)
        dot.BackgroundColor3 = C.accent
        dot.BorderSizePixel = 0
        dot.ZIndex = 7
        dot.Parent = holder
        corner(dot, 5)
        local brand = lbl(1, Enum.Font.GothamBold, 14, C.onh)
        brand.Text = "HC Ella"
        pageTitle = lbl(2, Enum.Font.Gotham, 14, C.onh)
        pageTitle.TextTransparency = 0.3
        pageSub = lbl(3, Enum.Font.Gotham, 13, C.dim)
    end
    local curPage = "Silent Aim"
    local function setPage(leftTitle)
        if not (pageTitle and oc()) then return end
        local t = tostring(leftTitle or "")
        curPage = RENAME[t] or t
        pageTitle.Text = "/ " .. curPage
        pageSub.Text = ""
    end
    _G.__EllaOnPage_HOOD = setPage
    setPage(_G.__EllaLastPage_HOOD or "Silent Aim")

    local function headButton(parent, text, name)
        local b = Instance.new("TextButton")
        b.Name = name
        b.Size = UDim2.fromOffset(26, 26)
        b.BackgroundColor3 = C.rowBot
        b.BorderSizePixel = 0
        b.AutoButtonColor = false
        b.Text = text
        b.TextColor3 = C.dim
        b.Font = Enum.Font.GothamBold
        b.TextSize = 16
        b.ZIndex = 21
        b:SetAttribute("KeepColor", true)
        b.Parent = parent
        corner(b, 8)
        b.MouseEnter:Connect(function() b.TextColor3 = C.ink end)
        b.MouseLeave:Connect(function() b.TextColor3 = C.dim end)
        return b
    end

    local function squareBtn(b, text, xOff)
        b.Parent = header
        b.AnchorPoint = Vector2.new(0, 0)
        b.AutoButtonColor = true
        b.BackgroundTransparency = 0
        b.BackgroundColor3 = C.page
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = C.ink
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 14
        b.ZIndex = 21
        b:SetAttribute("KeepColor", true)
        local kc = b:FindFirstChildOfClass("UICorner"); if kc then kc:Destroy() end
        stroke(b, C.edge, 1, "LavWbStroke")
        lock(b, "Size", UDim2.fromOffset(26, 24))
        lock(b, "Position", UDim2.new(1, xOff, 0.5, -12))
    end
    local minb = find("MinimizeButton")
    if minb and header then squareBtn(minb, "_", -70) end
    local killb = find("KillSwitchText")
    if killb and header then squareBtn(killb, "\u{D7}", -36); killb.TextSize = 18 end

    -- ===== status bar at the bottom: page + options on (left), date (right) =====
    local sbar = Instance.new("Frame")
    sbar.Name = "LavStatus"
    sbar.Position = UDim2.new(0, 0, 1, -SB_H)
    sbar.Size = UDim2.new(1, 0, 0, SB_H)
    sbar.BackgroundColor3 = C.page
    sbar.BorderSizePixel = 0
    sbar.ZIndex = 8
    sbar.Parent = main
    local sbLine = Instance.new("Frame")
    sbLine.Name = "LavStatusLine"
    sbLine.Size = UDim2.new(1, 0, 0, 1)
    sbLine.BackgroundColor3 = C.line
    sbLine.BorderSizePixel = 0
    sbLine.ZIndex = 9
    sbLine.Parent = sbar
    local function sLabel(name, right, col)
        local t = Instance.new("TextLabel")
        t.Name = name
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.Code
        t.TextSize = 13
        t.TextColor3 = col
        t.Text = ""
        t.TextTruncate = Enum.TextTruncate.AtEnd
        t.ZIndex = 9
        t:SetAttribute("KeepColor", true)
        if right then
            t.AnchorPoint = Vector2.new(1, 0)
            t.Position = UDim2.new(1, -30, 0, 1)
            t.Size = UDim2.new(0.4, -30, 1, -1)
            t.TextXAlignment = Enum.TextXAlignment.Right
        else
            t.Position = UDim2.new(0, 10, 0, 1)
            t.Size = UDim2.new(0.6, -10, 1, -1)
            t.TextXAlignment = Enum.TextXAlignment.Left
        end
        t.Parent = sbar
        return t
    end
    -- Settings > General > "Show status bar" switch
    _G.__EllaApplyStatusBar_HOOD = function() sbar.Visible = (_G.ShowStatusBar ~= false) end
    _G.__EllaApplyStatusBar_HOOD()
    local sLeft = sLabel("LavStatusLeft", false, C.dim)
    local sRight = sLabel("LavStatusRight", true, C.tx)
    local function refreshStatus()
        if not oc() then return end
        local n = 0
        local psf = find("PanelingSection")
        if psf then
            for _, d in ipairs(psf:GetDescendants()) do
                if d.Name == "SwitchTrack" and d.BackgroundColor3 == C.accent then n = n + 1 end
            end
        end
        sLeft.Text = string.format("%s  |  %d option%s on", curPage, n, n == 1 and "" or "s")
        local ok, txt = pcall(os.date, "%A, %d %B %Y")
        sRight.Text = ok and txt or ""
    end
    task.spawn(function()
        while sbar.Parent and not _G.__EllaKilled_HOOD do
            pcall(refreshStatus)
            task.wait(0.5)
        end
    end)

    -- ===== left rail: bear logo (where the "E" was), icon tabs, KILL at the bottom =====
    if sb then
        local nav = sb:FindFirstChild("NavScroll")
        if nav then
            lock(nav, "Position", UDim2.new(0, 0, 0, 0))
            lock(nav, "Size", UDim2.new(1, 0, 1, 0))
            nav.ScrollBarThickness = 0
            local nl = nav:FindFirstChildOfClass("UIListLayout")
            if nl then
                nl.HorizontalAlignment = Enum.HorizontalAlignment.Center
                nl.Padding = UDim.new(0, 6)
            end
            local np = nav:FindFirstChildOfClass("UIPadding")
            if np then
                np.PaddingLeft = UDim.new(0, 0); np.PaddingRight = UDim.new(0, 0)
                np.PaddingTop = UDim.new(0, 10); np.PaddingBottom = UDim.new(0, 10)
            end
        end

        -- old profile card goes away (the KILL button is now the x in the header)
        local prof = find("RobloxProfileStrip")
        if prof then hideForever(prof) end
    end

    -- ===== icons for the rail (drawn with frames, like the line icons in the mockup) =====
    local ICON_PX = 21
    local S = ICON_PX / 24
    local function iLine(box, parts, x1, y1, x2, y2)
        local dx, dy = (x2 - x1) * S, (y2 - y1) * S
        local f = Instance.new("Frame")
        f.Name = "IconLine"
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromOffset((x1 + x2) / 2 * S, (y1 + y2) / 2 * S)
        f.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1.4, 1.6)
        f.Rotation = math.deg(math.atan2(dy, dx))
        f.BorderSizePixel = 0
        f.ZIndex = box.ZIndex
        f.Active = false
        local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(1, 0); c.Parent = f
        f.Parent = box
        table.insert(parts, {f, "bg"})
    end
    local function iPoly(box, parts, pts, closed)
        for i = 1, #pts - 1 do iLine(box, parts, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2]) end
        if closed then iLine(box, parts, pts[#pts][1], pts[#pts][2], pts[1][1], pts[1][2]) end
    end
    local function iRound(box, parts, x, y, w, h, radius, filled)
        local f = Instance.new("Frame")
        f.Name = "IconShape"
        f.Position = UDim2.fromOffset(x * S, y * S)
        f.Size = UDim2.fromOffset(w * S, h * S)
        f.BorderSizePixel = 0
        f.ZIndex = box.ZIndex
        f.Active = false
        local c = Instance.new("UICorner")
        c.CornerRadius = radius and UDim.new(0, radius * S) or UDim.new(1, 0)
        c.Parent = f
        if filled then
            table.insert(parts, {f, "bg"})
        else
            f.BackgroundTransparency = 1
            local st = Instance.new("UIStroke")
            st.Thickness = 1.5
            st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            st.Parent = f
            table.insert(parts, {st, "stroke"})
        end
        f.Parent = box
    end
    local function iCircle(box, parts, cx, cy, r, filled)
        iRound(box, parts, cx - r, cy - r, r * 2, r * 2, nil, filled)
    end

    local ICONS = {
        Combat = function(b, p) -- target
            iCircle(b, p, 12, 12, 8); iCircle(b, p, 12, 12, 2)
            iLine(b, p, 12, 2, 12, 5); iLine(b, p, 12, 19, 12, 22); iLine(b, p, 2, 12, 5, 12); iLine(b, p, 19, 12, 22, 12)
        end,
        Lock = function(b, p) -- padlock
            iRound(b, p, 5, 11, 14, 10, 2)
            iPoly(b, p, {{8, 11}, {8, 7.5}, {9.2, 4.8}, {12, 3.5}, {14.8, 4.8}, {16, 7.5}, {16, 11}})
            iCircle(b, p, 12, 16, 1.2, true)
        end,
        TriggerBot = function(b, p) -- lightning bolt
            iPoly(b, p, {{13, 2}, {4, 14}, {11, 14}, {10, 22}, {20, 10}, {13, 10}}, true)
        end,
        Hitbox = function(b, p) -- cube (same as the mockup)
            iPoly(b, p, {{12, 3}, {20, 7.5}, {20, 16.5}, {12, 21}, {4, 16.5}, {4, 7.5}}, true)
            iLine(b, p, 12, 12, 20, 7.5); iLine(b, p, 12, 12, 12, 21); iLine(b, p, 12, 12, 4, 7.5)
        end,
        Visuals = function(b, p) -- eye
            iRound(b, p, 2, 6, 20, 12)
            iCircle(b, p, 12, 12, 3)
        end,
        Whitelist = function(b, p) -- person + tick
            iCircle(b, p, 9, 8, 3.5)
            iPoly(b, p, {{3, 20}, {3, 18}, {5, 15.6}, {9, 14.5}, {13, 15.6}, {15, 18}, {15, 20}})
            iPoly(b, p, {{16, 11}, {18.5, 13.5}, {22, 9}})
        end,
        Teleport = function(b, p) -- send arrow (same as the mockup)
            iPoly(b, p, {{3, 11}, {21, 3}, {13, 21}, {11, 13}}, true)
        end,
        SkinChanger = function(b, p) -- palette
            iCircle(b, p, 12, 12, 9)
            iCircle(b, p, 8, 10, 1.4, true); iCircle(b, p, 12, 7.5, 1.4, true)
            iCircle(b, p, 16, 10, 1.4, true); iCircle(b, p, 15, 15, 1.4, true)
        end,
        Avatar = function(b, p) -- person
            iCircle(b, p, 12, 8, 4)
            iPoly(b, p, {{4, 21}, {4, 19}, {6.5, 15.6}, {12, 14}, {17.5, 15.6}, {20, 19}, {20, 21}})
        end,
        Move = function(b, p) -- 4 arrows (same as the mockup)
            iLine(b, p, 12, 2, 12, 22); iLine(b, p, 2, 12, 22, 12)
            iPoly(b, p, {{8, 6}, {12, 2}, {16, 6}}); iPoly(b, p, {{8, 18}, {12, 22}, {16, 18}})
            iPoly(b, p, {{6, 8}, {2, 12}, {6, 16}}); iPoly(b, p, {{18, 8}, {22, 12}, {18, 16}})
        end,
        Protect = function(b, p) -- shield
            iPoly(b, p, {{12, 2.5}, {19.5, 5.5}, {19.5, 11.5}, {12, 21.5}, {4.5, 11.5}, {4.5, 5.5}}, true)
        end,
        Settings = function(b, p) -- cog
            iCircle(b, p, 12, 12, 3); iCircle(b, p, 12, 12, 7)
            for k = 0, 7 do
                local a = math.rad(k * 45)
                iLine(b, p, 12 + math.cos(a) * 7.6, 12 + math.sin(a) * 7.6, 12 + math.cos(a) * 10, 12 + math.sin(a) * 10)
            end
        end,
    }
    ICONS.ESP = ICONS.Visuals
    ICONS.Clipbot = ICONS.Move
    ICONS.Protection = ICONS.Protect
    ICONS.SilentAim = ICONS.Combat      -- HC tab names
    ICONS.MoveESP = ICONS.Move

    -- one rail tab: 42x42 square, icon in the middle, purple bar on the left when selected
    local function styleNavItem(btn)
        if btn:GetAttribute("LavNav") then return end
        btn:SetAttribute("LavNav", true)
        local key = btn.Name:gsub("^NavItem_", "")
        local tick = btn:FindFirstChild("Tick")
        btn.Size = UDim2.fromOffset(44, 44)
        corner(btn, 9)
        local pad = btn:FindFirstChildOfClass("UIPadding")
        if pad then pad.PaddingLeft = UDim.new(0, 0) end
        if tick then hideForever(tick) end
        local st = stroke(btn, C.accent, 1, "LavNavStroke")

        local bar = Instance.new("Frame")
        bar.Name = "LavNavBar"
        bar.BorderSizePixel = 0
        bar.BackgroundColor3 = C.accent
        bar.AnchorPoint = Vector2.new(0, 0.5)
        bar.Position = UDim2.new(0, -14, 0.5, 0)
        bar.Size = UDim2.new(0, 4, 1, -18)
        bar.ZIndex = btn.ZIndex + 1
        bar.Visible = false
        bar.Parent = btn
        corner(bar, 2)

        local parts = {}
        local draw = ICONS[key]
        if draw then
            lock(btn, "TextTransparency", 1)
            local box = Instance.new("Frame")
            box.Name = "LavIcon"
            box.AnchorPoint = Vector2.new(0.5, 0.5)
            box.Position = UDim2.fromScale(0.5, 0.5)
            box.Size = UDim2.fromOffset(ICON_PX, ICON_PX)
            box.BackgroundTransparency = 1
            box.ZIndex = btn.ZIndex + 1
            box.Active = false
            box.Parent = btn
            pcall(draw, box, parts)
        else
            -- no icon for this tab: show a short name instead
            btn.TextXAlignment = Enum.TextXAlignment.Center
            btn.TextScaled = true
            local lim = btn:FindFirstChildOfClass("UITextSizeConstraint") or Instance.new("UITextSizeConstraint")
            lim.MaxTextSize = 10; lim.MinTextSize = 6; lim.Parent = btn
        end

        local hover = false
        local function sync()
            if not oc() then return end
            local sel = btn:GetAttribute("LavSel") == true
            local bgc = C.card
            if btn.BackgroundColor3 ~= bgc then btn.BackgroundColor3 = bgc end
            local bt = sel and 0 or 1
            if btn.BackgroundTransparency ~= bt then btn.BackgroundTransparency = bt end
            st.Color = C.accent
            st.Transparency = sel and 0 or 1
            bar.Visible = false
            local col = sel and C.tx or (hover and C.ink or C.navDim)
            if btn.TextColor3 ~= col then btn.TextColor3 = col end
            for _, pt in ipairs(parts) do
                if pt[2] == "bg" then pt[1].BackgroundColor3 = col else pt[1].Color = col end
            end
        end
        -- the old code makes the selected tab's text bold: use that to know which tab is selected
        local function readSel()
            btn:SetAttribute("LavSel", btn.Font == Enum.Font.GothamBold)
            sync()
        end
        btn.MouseEnter:Connect(function() hover = true; sync() end)
        btn.MouseLeave:Connect(function() hover = false; sync() end)
        btn:GetPropertyChangedSignal("BackgroundColor3"):Connect(sync)
        btn:GetPropertyChangedSignal("BackgroundTransparency"):Connect(sync)
        btn:GetPropertyChangedSignal("TextColor3"):Connect(sync)
        btn:GetPropertyChangedSignal("Font"):Connect(readSel)
        readSel()
    end

    local function styleChip(btn)
        local st = btn:FindFirstChild("ChipStroke")
        if not st or btn:GetAttribute("LavChip") then return end
        btn:SetAttribute("LavChip", true)
        local function apply()
            if not oc() then return end
            local c = btn.BackgroundColor3
            if c.R < 0.15 and c.G < 0.15 and c.B < 0.15 then btn:SetAttribute("LavOn", true)
            elseif c.R > 0.95 and c.G > 0.95 and c.B > 0.95 then btn:SetAttribute("LavOn", false) end
            local on = btn:GetAttribute("LavOn") == true
            local bgc = on and C.accent or C.card
            if btn.BackgroundColor3 ~= bgc then btn.BackgroundColor3 = bgc end
            if btn.BackgroundTransparency ~= 0 then btn.BackgroundTransparency = 0 end
            local sc = on and C.accent or C.line
            if st.Color ~= sc then st.Color = sc end
            local tc = on and C.onacc or C.ink
            if btn.TextColor3 ~= tc then btn.TextColor3 = tc end
        end
        apply()
        btn:GetPropertyChangedSignal("BackgroundColor3"):Connect(apply)
        btn:GetPropertyChangedSignal("TextColor3"):Connect(apply)
        st:GetPropertyChangedSignal("Color"):Connect(apply)
    end

    -- the resize handle: two diagonal grip lines in the bottom-right corner (like the mockup)
    local function styleGrip(h)
        if h:GetAttribute("LavGrip") then return end
        h:SetAttribute("LavGrip", true)
        h.Size = UDim2.fromOffset(19, 19)
        h.Position = UDim2.new(1, -19, 1, -19)
        h.ClipsDescendants = true
        for _, ch in ipairs(h:GetChildren()) do ch:Destroy() end
        lock(h, "BackgroundTransparency", 1)
        local function line(len, c)
            local f = Instance.new("Frame")
            f.AnchorPoint = Vector2.new(0.5, 0.5)
            f.Position = UDim2.fromOffset(c, c)
            f.Size = UDim2.fromOffset(2, len)
            f.Rotation = 45
            f.BackgroundColor3 = C.grip
            f.BorderSizePixel = 0
            f.ZIndex = 61
            f.Active = false
            f.Parent = h
        end
        line(26, 9)
        line(18, 13)
    end

    -- card row: soft gradient, thin border, round corners
    local function styleKeyButton(b)
        if b:GetAttribute("LavKey") then return end
        b:SetAttribute("LavKey", true)
        b:SetAttribute("KeepColor", true)
        b.BackgroundColor3 = C.sunk
        b.BorderSizePixel = 0
        b.TextColor3 = C.ink
        b.Font = Enum.Font.GothamMedium
        b.AnchorPoint = Vector2.new(b.AnchorPoint.X, 0.5)
        b.Position = UDim2.new(b.Position.X.Scale, b.Position.X.Offset, 0.5, 0)
        b.Size = UDim2.new(b.Size.X.Scale, b.Size.X.Offset, 0, 28)
        corner(b, 5)
        stroke(b, C.line, 1, "LavKeyStroke")
    end

    local function styleSliderParts(row)
        for _, tr in ipairs(row:GetChildren()) do
            if tr:IsA("Frame") then
                tr.Size = UDim2.new(1, 0, 0, 5)
                tr.BackgroundColor3 = C.track
                corner(tr, 3)
                stroke(tr, C.line, 1, "LavTrackStroke")
                local parts = {}
                for _, ch in ipairs(tr:GetChildren()) do
                    if ch:IsA("Frame") then table.insert(parts, ch) end
                end
                local fill, knob = parts[1], parts[2]
                if fill then fill.BackgroundTransparency = 1 end
                if knob then
                    knob.Size = UDim2.new(0, 11, 0, 16)
                    knob.BackgroundColor3 = C.accent
                    knob.BorderSizePixel = 0
                    corner(knob, 3)
                end
            end
        end
        local box = row:FindFirstChildOfClass("TextBox")
        if box then
            box.BackgroundColor3 = C.sunk
            box.BorderSizePixel = 0
            box.TextColor3 = C.ink
            box.Font = Enum.Font.Code
            corner(box, 5)
            stroke(box, C.line, 1, "LavBoxStroke")
        end
    end

    local function styleCard(o)
        if o:GetAttribute("LavCard") then return end
        o:SetAttribute("LavCard", true)
        local isSlider = o:FindFirstChildOfClass("TextBox") ~= nil
        local h = isSlider and (o.Size.Y.Offset + 26) or math.max(42, o.Size.Y.Offset + 14)
        o.Size = UDim2.new(o.Size.X.Scale, o.Size.X.Offset, 0, h)
        o.BackgroundColor3 = C.card
        o.BackgroundTransparency = 0
        o.BorderSizePixel = 0
        corner(o, 8)
        stroke(o, C.rowLine, 1, "LavRowStroke")
        local p = Instance.new("UIPadding")
        p.PaddingLeft = UDim.new(0, 12); p.PaddingRight = UDim.new(0, 12)
        if isSlider then p.PaddingTop = UDim.new(0, 10) end
        p.Parent = o
        if isSlider then styleSliderParts(o) end
        for _, ch in ipairs(o:GetChildren()) do
            if ch:IsA("TextButton") and ch.Text ~= "" and ch.BackgroundTransparency < 1 then styleKeyButton(ch) end
            if ch:IsA("TextLabel") then
                ch:SetAttribute("KeepColor", true)
                lock(ch, "TextColor3", C.ink)
            end
        end
    end

    local function isControlRow(o)
        if not o:IsA("Frame") then return false end
        local p = o.Parent
        if not p or not (p:IsA("ScrollingFrame") or p.Name == "WhitelistList") then return false end
        local n = o.Name
        if n:find("^SectionHeader_") or n == "WhitelistList" or n == "LavSearch" then return false end
        if o.BackgroundTransparency < 1 and not (n:find("^SwitchRow_") or n:find("^ToggleRow_")) then return false end
        return o:FindFirstChildOfClass("TextLabel") ~= nil
            and (o:FindFirstChildOfClass("TextButton") ~= nil or o:FindFirstChildOfClass("TextBox") ~= nil)
    end

    local function isPlainButton(o)
        return o.Name == "TextButton" and o.Text ~= "" and o.Size.X.Scale == 1
            and o.Font == Enum.Font.GothamMedium and o.BorderColor3 == L.BorderColor
            and o.Parent and (o.Parent:IsA("ScrollingFrame") or o.Parent.Name == "WhitelistList")
    end

    local function styleButton(b)
        if b:GetAttribute("LavBtn") then return end
        b:SetAttribute("LavBtn", true)
        b:SetAttribute("KeepColor", true)
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Size = UDim2.new(1, 0, 0, 42)
        b.Font = Enum.Font.GothamMedium
        b.TextSize = 14
        corner(b, 8)
        if b:GetAttribute("LavPrimary") then
            b.BackgroundColor3 = C.accent
            b.TextColor3 = C.onacc
        else
            b.BackgroundColor3 = C.card
            b.TextColor3 = C.ink
            stroke(b, C.rowLine, 1, "LavRowStroke")
        end
    end

    local function styleSwitchTrack(o)
        if o:GetAttribute("LavSw") then return end
        o:SetAttribute("LavSw", true)
        local trk = o:FindFirstChildOfClass("UIStroke")
        local function fix()
            if not oc() then return end
            if o.BackgroundColor3 == L.SectionBg then o.BackgroundColor3 = C.sunk end
            if trk then
                local want = (o.BackgroundColor3 == C.accent) and C.accent or C.line
                if trk.Color ~= want then trk.Color = want end
            end
        end
        fix()
        o:GetPropertyChangedSignal("BackgroundColor3"):Connect(fix)
        if trk then trk:GetPropertyChangedSignal("Color"):Connect(fix) end
    end

    local function styleText(o)
        if not oc() then return end
        pcall(function()
            if o.Name == "KillSwitchText" or o:GetAttribute("KeepColor") or o.Name == "LavLogo" then return end
            local c = o.TextColor3
            if c.R * 0.3 + c.G * 0.59 + c.B * 0.11 > 0.55 then
                o.TextColor3 = o:IsA("TextBox") and C.ink or C.dim
            end
        end)
    end

    local function process(o)
        pcall(function()
            local n = o.Name
            if n:find("^Plush_") then hideForever(o) return end
            if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                if n:find("^NavGroup_") then hideForever(o) return end
                if n == "HeaderLabel" then lock(o, "TextColor3", C.dim) end
                if n == "SwitchLabel" then o:SetAttribute("KeepColor", true); lock(o, "TextColor3", C.ink) end
                styleText(o)
                if not o:GetAttribute("LavText") then
                    o:SetAttribute("LavText", true)
                    o:GetPropertyChangedSignal("TextColor3"):Connect(function() styleText(o) end)
                end
                if o:IsA("TextButton") then
                    if n:find("^NavItem_") then styleNavItem(o)
                    elseif n == "ResizeHandle" then styleGrip(o)
                    elseif n == "SwitchTrack" then styleSwitchTrack(o)
                    elseif o:FindFirstChild("ChipStroke") then styleChip(o)
                    elseif isPlainButton(o) then styleButton(o) end
                end
            elseif o:IsA("Frame") then
                if n == "PanelLeft" or n == "PanelRight" then
                    if not o:GetAttribute("LavPanel") then
                        o:SetAttribute("LavPanel", true)
                        lock(o, "BackgroundTransparency", 1)
                        o.BorderSizePixel = 0
                        -- two columns with an 18px gap, like the mockup
                        if n == "PanelLeft" then
                            o.Size = UDim2.new(0.5, -9, 1, 0)
                        else
                            o.Size = UDim2.new(0.5, -9, 1, 0)
                            o.Position = UDim2.new(0.5, 9, 0, 0)
                        end
                        for _, ch in ipairs(o:GetChildren()) do
                            if ch:IsA("TextLabel") and ch.BackgroundTransparency < 1 then hideForever(ch) end
                        end
                    end
                elseif n == "SwitchTrack" then
                    if not o:GetAttribute("LavSw") then
                        o:SetAttribute("LavSw", true)
                        corner(o, 12)
                        stroke(o, C.swLine, 1, "LavSwStroke")
                        local function fix() if oc() and o.BackgroundColor3 == L.SectionBg then o.BackgroundColor3 = C.swOff end end
                        fix()
                        o:GetPropertyChangedSignal("BackgroundColor3"):Connect(fix)
                    end
                elseif n == "SwitchKnob" then
                    if not o:GetAttribute("LavSw") then
                        o:SetAttribute("LavSw", true)
                        local function fixk() if oc() and o.BackgroundColor3 == C.white then o.BackgroundColor3 = C.onacc end end
                        fixk()
                        o:GetPropertyChangedSignal("BackgroundColor3"):Connect(fixk)
                    end
                elseif n == "HeaderLine" then
                    o.BackgroundColor3 = C.rowLine
                elseif isControlRow(o) then
                    styleCard(o)
                end
            elseif o:IsA("ScrollingFrame") then
                o.ScrollBarThickness = 3
                o.ScrollBarImageColor3 = C.track
            elseif o:IsA("UIListLayout") then
                local p = o.Parent
                if p and p:IsA("ScrollingFrame") and p.Parent and (p.Parent.Name == "PanelLeft" or p.Parent.Name == "PanelRight") then
                    o.Padding = UDim.new(0, 8)
                end
            end
        end)
    end

    for _, o in ipairs(ScreenGui:GetDescendants()) do process(o) end
    ScreenGui.DescendantAdded:Connect(function(o) task.defer(process, o) end)

    -- ===== live recolour: Settings > General colour dots call this =====
    local P_ORDER = {"win", "card", "rail", "ink", "line", "acc", "mute", "sunk", "edge", "h1", "h2", "tx", "onacc", "onh"}
    local function rgbKey(c)
        return string.format("%d,%d,%d", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
    end
    _G.__EllaLavSetPalette_HOOD = function(name)
        local pals = _G.__EllaLavPalettes_HOOD
        local NP = pals and pals[name]
        if not NP or not oc() then return false end
        local OP = P
        -- old colour -> new colour (pure white is left alone: the header gradient needs it)
        local map = {}
        for _, k in ipairs(P_ORDER) do
            local oldC, newC = rgb(OP[k]), rgb(NP[k])
            local id = rgbKey(oldC)
            if id ~= "255,255,255" and map[id] == nil then map[id] = newC end
        end
        local function re(c)
            if typeof(c) ~= "Color3" then return nil end
            return map[rgbKey(c)]
        end
        -- swap the palette everywhere the skin reads it (C, the Lavender preset, P)
        P = NP
        _G.__EllaLavTheme_HOOD = name
        local NC = {
            page = rgb(NP.win), header = rgb(NP.h2), h1 = rgb(NP.h1), h2 = rgb(NP.h2),
            rail = rgb(NP.rail), railTop = rgb(NP.rail), railBot = rgb(NP.rail),
            card = rgb(NP.card), rowTop = rgb(NP.card), rowBot = rgb(NP.card), pick = rgb(NP.card),
            sunk = rgb(NP.sunk), line = rgb(NP.line), rowLine = rgb(NP.line), edge = rgb(NP.edge),
            accent = rgb(NP.acc), tx = rgb(NP.tx), sel = rgb(NP.tx), ink = rgb(NP.ink),
            dim = rgb(NP.mute), navDim = rgb(NP.mute), onacc = rgb(NP.onacc), onh = rgb(NP.onh),
            track = rgb(NP.sunk), swOff = rgb(NP.sunk), swLine = rgb(NP.line), grip = rgb(NP.mute),
        }
        for k, v in pairs(NC) do C[k] = v end
        L.AccentColor = rgb(NP.acc); L.DimColor = rgb(NP.ink); L.HighlightColor = rgb(NP.win); L.BgColor = rgb(NP.win)
        L.SectionBg = rgb(NP.card); L.TrayColor = rgb(NP.rail); L.TextColor = rgb(NP.ink); L.DimTextColor = rgb(NP.mute)
        L.BorderColor = rgb(NP.line); L.DarkBg = rgb(NP.win); L.HeaderBg = rgb(NP.h2); L.SidebarColor = rgb(NP.rail)
        -- repaint everything already on screen
        local grid = ScreenGui:FindFirstChild("ColorSwatchGrid", true)
        for _, o in ipairs(ScreenGui:GetDescendants()) do
            if not (grid and (o == grid or o:IsDescendantOf(grid))) then
                pcall(function()
                    if o:IsA("GuiObject") then
                        local n = re(o.BackgroundColor3); if n then o.BackgroundColor3 = n end
                        n = re(o.BorderColor3); if n then o.BorderColor3 = n end
                        if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
                            n = re(o.TextColor3); if n then o.TextColor3 = n end
                        end
                        if o:IsA("ImageLabel") or o:IsA("ImageButton") then
                            n = re(o.ImageColor3); if n then o.ImageColor3 = n end
                        end
                        if o:IsA("ScrollingFrame") then
                            n = re(o.ScrollBarImageColor3); if n then o.ScrollBarImageColor3 = n end
                        end
                    elseif o:IsA("UIStroke") then
                        local n = re(o.Color); if n then o.Color = n end
                    elseif o:IsA("UIGradient") then
                        local kps, changed = {}, false
                        for _, kp in ipairs(o.Color.Keypoints) do
                            local n = re(kp.Value)
                            if n then changed = true end
                            table.insert(kps, ColorSequenceKeypoint.new(kp.Time, n or kp.Value))
                        end
                        if changed then o.Color = ColorSequence.new(kps) end
                    end
                end)
            end
        end
        win.BackgroundColor3 = C.edge
        local hg = header and header:FindFirstChild("LavHeaderGrad")
        if hg then hg.Color = ColorSequence.new(C.h1, C.h2) end
        pcall(refreshStatus)
        return true
    end
end)
end
-- ============ END LAVENDER SKIN ============

-- ============ NAME TAGS + HEALTH BAR (above every player's head) ============
-- Visuals > ESP > Name Tags section. "Show My Own Name" shows or hides the tag over YOU.
-- Health Bar shows a green/yellow/red bar and the number. Works without the ESP master toggle.
do
    local Players = game:GetService("Players")
    local RunSvc = game:GetService("RunService")
    local LP = Players.LocalPlayer
    local myRun = _G.__EllaRunId_HOOD
    if _G.NameTags == nil then _G.NameTags = false end
    if _G.NameTagSelf == nil then _G.NameTagSelf = false end
    if _G.HealthTag == nil then _G.HealthTag = false end
    local tags = {}
    local function holder()
        local ok, h = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
        if ok and h then return h end
        return LP:FindFirstChildOfClass("PlayerGui")
    end
    local function removeTag(plr)
        local t = tags[plr]
        if t then pcall(function() t.gui:Destroy() end); tags[plr] = nil end
    end
    local function makeTag(plr, head)
        removeTag(plr)
        local bb = Instance.new("BillboardGui")
        bb.Name = "EllaESPGui_HOOD"
        bb.Adornee = head
        bb.AlwaysOnTop = true
        bb.Size = UDim2.new(0, 220, 0, 40)
        bb.StudsOffset = Vector3.new(0, 2.9, 0)
        local lbl = Instance.new("TextLabel")
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 0, 18)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 14
        lbl.TextColor3 = Color3.new(1, 1, 1)
        lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
        lbl.TextStrokeTransparency = 0.15
        lbl.Text = plr.Name
        lbl.Parent = bb
        local barBg = Instance.new("Frame")
        barBg.AnchorPoint = Vector2.new(0.5, 0)
        barBg.Position = UDim2.new(0.5, 0, 0, 23)
        barBg.Size = UDim2.new(0, 100, 0, 9)
        barBg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        barBg.BackgroundTransparency = 0.3
        barBg.BorderSizePixel = 0
        barBg.Parent = bb
        local st = Instance.new("UIStroke")
        st.Color = Color3.new(1, 1, 1)
        st.Thickness = 1.2
        st.Parent = barBg
        local fill = Instance.new("Frame")
        fill.Size = UDim2.new(1, 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(50, 255, 50)
        fill.BorderSizePixel = 0
        fill.Parent = barBg
        local hp = Instance.new("TextLabel")
        hp.BackgroundTransparency = 1
        hp.Position = UDim2.new(0.5, 56, 0, 19)
        hp.Size = UDim2.new(0, 50, 0, 16)
        hp.Font = Enum.Font.GothamBold
        hp.TextSize = 13
        hp.TextXAlignment = Enum.TextXAlignment.Left
        hp.TextColor3 = Color3.new(1, 1, 1)
        hp.TextStrokeColor3 = Color3.new(0, 0, 0)
        hp.TextStrokeTransparency = 0.15
        hp.Text = "100"
        hp.Parent = bb
        bb.Parent = holder()
        tags[plr] = {gui = bb, label = lbl, barBg = barBg, fill = fill, hp = hp, head = head}
    end
    local last = 0
    local conn
    local function cleanup()
        for plr in pairs(tags) do removeTag(plr) end
    end
    conn = RunSvc.Heartbeat:Connect(function()
        if myRun ~= _G.__EllaRunId_HOOD or _G.__EllaKilled_HOOD then
            conn:Disconnect(); cleanup(); return
        end
        local now = os.clock()
        if now - last < 0.1 then return end
        last = now
        if not (_G.NameTags or _G.HealthTag) then
            if next(tags) then cleanup() end
            return
        end
        local col = _G.ESP_Color or Color3.new(1, 1, 1)
        for _, plr in ipairs(Players:GetPlayers()) do
            local want = (plr ~= LP) or _G.NameTagSelf
            local ch = plr.Character
            local head = ch and ch:FindFirstChild("Head")
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if want and head and hum and hum.Health > 0 then
                local t = tags[plr]
                if not t or t.head ~= head or not t.gui.Parent then makeTag(plr, head); t = tags[plr] end
                t.label.Visible = _G.NameTags and true or false
                if t.label.Text ~= plr.Name then t.label.Text = plr.Name end
                t.label.TextColor3 = col
                local showHp = _G.HealthTag and true or false
                t.barBg.Visible = showHp
                t.hp.Visible = showHp
                if showHp then
                    local pct = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                    t.fill.Size = UDim2.new(pct, 0, 1, 0)
                    t.fill.BackgroundColor3 = pct > 0.5 and Color3.fromRGB(50, 255, 50)
                        or (pct > 0.25 and Color3.fromRGB(255, 220, 0) or Color3.fromRGB(255, 60, 60))
                    t.hp.Text = tostring(math.floor(hum.Health + 0.5))
                end
            else
                removeTag(plr)
            end
        end
        for plr in pairs(tags) do
            if not plr.Parent then removeTag(plr) end
        end
    end)
    if _G.__EllaKillHooks_HOOD then table.insert(_G.__EllaKillHooks_HOOD, function() pcall(function() conn:Disconnect() end); cleanup() end) end
end
-- ============ END NAME TAGS ============

-- ============ BODY HIGHLIGHT (white glow on the player's body, like a white outline + fill) ============
-- Visuals > ESP > Name Tags section. OFF when you join. "Highlight Myself" adds it to your own body too.
do
    local Players = game:GetService("Players")
    local RunSvc = game:GetService("RunService")
    local LP = Players.LocalPlayer
    local myRun = _G.__EllaRunId_HOOD
    if _G.BodyHighlight == nil then _G.BodyHighlight = false end
    if _G.BodyHighlightSelf == nil then _G.BodyHighlightSelf = false end
    local hls = {}
    local function holder()
        local ok, h = pcall(function() return (gethui and gethui()) or game:GetService("CoreGui") end)
        if ok and h then return h end
        return LP:FindFirstChildOfClass("PlayerGui")
    end
    local function removeHl(plr)
        local h = hls[plr]
        if h then pcall(function() h:Destroy() end); hls[plr] = nil end
    end
    local function cleanup() for plr in pairs(hls) do removeHl(plr) end end
    local last = 0
    local conn
    conn = RunSvc.Heartbeat:Connect(function()
        if myRun ~= _G.__EllaRunId_HOOD or _G.__EllaKilled_HOOD then
            conn:Disconnect(); cleanup(); return
        end
        local now = os.clock()
        if now - last < 0.25 then return end
        last = now
        if not _G.BodyHighlight then
            if next(hls) then cleanup() end
            return
        end
        local col = _G.ESP_Color or Color3.new(1, 1, 1)
        for _, plr in ipairs(Players:GetPlayers()) do
            local want = (plr ~= LP) or _G.BodyHighlightSelf
            local ch = plr.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            if want and ch and hum and hum.Health > 0 then
                local h = hls[plr]
                if not h or h.Adornee ~= ch or not h.Parent then
                    removeHl(plr)
                    h = Instance.new("Highlight")
                    h.Name = "EllaESPGui_HOOD"
                    h.Adornee = ch
                    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    h.FillTransparency = 0.55
                    h.OutlineTransparency = 0
                    h.Parent = holder()
                    hls[plr] = h
                end
                h.FillColor = col
                h.OutlineColor = col
            else
                removeHl(plr)
            end
        end
        for plr in pairs(hls) do
            if not plr.Parent then removeHl(plr) end
        end
    end)
    if _G.__EllaKillHooks_HOOD then table.insert(_G.__EllaKillHooks_HOOD, function() pcall(function() conn:Disconnect() end); cleanup() end) end
end
-- ============ END BODY HIGHLIGHT ============


local function UpdateHitboxes()
    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and not _G.Whitelist[plr.UserId] and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if _G.HitboxEnabled then
                    hrp.Size = Vector3.new(_G.HitboxSize, _G.HitboxSize, _G.HitboxSize)
                    hrp.Transparency = 1 - _G.HitboxTransparency
                    hrp.Color = _G.HitboxColor or Color3.fromRGB(255, 140, 185)
                    hrp.Material = Enum.Material.Neon
                    hrp.CanCollide = false
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                    hrp.Transparency = 1
                end
            end
        end
    end
end

Players.PlayerAdded:Connect(function(plr)
    if plr ~= LocalPlayer then
        plr.CharacterAdded:Connect(function()
            task.wait(0.5)
            UpdateHitboxes()
        end)
    end
end)

task.spawn(function()
    while task.wait(0.5) do
        if _G.HitboxEnabled then
            UpdateHitboxes()
        end
    end
end)

local DelayChanger = { 
    Enabled = false, 
    ["[Revolver]"] = 0.03, 
    ["[Double-Barrel SG]"] = 0.3, 
    ["[TacticalShotgun]"] = 0.0, 
    ["Others"] = 0.095 
}

local function applyCustomDelay(v)
    if not _G.DelayChangerEnabled then return end
    if (v.Name == "ShootingCooldown" or v.Name == "ToleranceCooldown") and v:IsA("ValueBase") then
        local tool = v:FindFirstAncestorOfClass("Tool")
        local delayValue = _G.DelayChangerOthers
        if tool then
            if tool.Name == "[Revolver]" then delayValue = _G.DelayChangerRevolver
            elseif tool.Name == "[Double-Barrel SG]" then delayValue = _G.DelayChangerDoubleBarrel
            elseif tool.Name == "[TacticalShotgun]" then delayValue = _G.DelayChangerTacticalShotgun end
        end
        v.Value = delayValue
        v:GetPropertyChangedSignal("Value"):Connect(function()
            if v.Value ~= delayValue then v.Value = delayValue end
        end)
    end
end

-- Only watch tools in local backpack/character (game:GetDescendants tanks FPS)
local function scanToolDelays(tool)
    if not tool or not tool:IsA("Tool") then return end
    for _, v in ipairs(tool:GetDescendants()) do
        applyCustomDelay(v)
    end
    tool.DescendantAdded:Connect(function(v)
        applyCustomDelay(v)
    end)
end
local function scanPlayerTools()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do scanToolDelays(t) end
        bp.ChildAdded:Connect(scanToolDelays)
    end
    local ch = LocalPlayer.Character
    if ch then
        for _, t in ipairs(ch:GetChildren()) do scanToolDelays(t) end
    end
end
scanPlayerTools()
LocalPlayer.CharacterAdded:Connect(function(ch)
    task.defer(function()
        for _, t in ipairs(ch:GetChildren()) do scanToolDelays(t) end
        ch.ChildAdded:Connect(scanToolDelays)
    end)
end)
LocalPlayer.ChildAdded:Connect(function(c)
    if c.Name == "Backpack" then
        for _, t in ipairs(c:GetChildren()) do scanToolDelays(t) end
        c.ChildAdded:Connect(scanToolDelays)
    end
end)
end -- [scope]

local AntiAimViewEnabled, AccuracyTarget, toggleAntiAimView, antiModConnections
do -- [scope]
task.spawn(function()
    task.wait(2)
    local antiStaffGroupId = 10604500
    local function antiStaffNotify(message)
        if _G.AntiModNotification then
            pcall(function()
                game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Anti-Mod", Text = message, Duration = 5 })
            end)
        end
    end

    local function isStaff(player)
        if not player or not player:IsInGroup(antiStaffGroupId) then return false end
        local success, role = pcall(function() return player:GetRoleInGroup(antiStaffGroupId) end)
        return success and role ~= "" and role ~= "Guest"
    end

    local function handleStaffDetected(player)
        local staffName = player.Name
        antiStaffNotify(string.format("STAFF DETECTED: %s has joined!", staffName))
        if _G.AntiModKick then
            task.wait(_G.AntiModKickDelay)
            if isStaff(player) and player.Parent then
                LocalPlayer:Kick(string.format("Anti-Mod: Staff member %s detected. Protection activated.", staffName))
            end
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and isStaff(player) then
            antiStaffNotify(string.format("STAFF ALREADY IN GAME: %s", player.Name))
            if _G.AntiModKick then
                task.wait(_G.AntiModKickDelay)
                LocalPlayer:Kick(string.format("Anti-Mod: Staff member %s is already in game.", player.Name))
            end
            break
        end
    end

    Players.PlayerAdded:Connect(function(player)
        task.wait(0.5)
        if isStaff(player) then handleStaffDetected(player) end
        player:GetPropertyChangedSignal("GroupRank"):Connect(function()
            task.wait(0.5)
            if isStaff(player) then antiStaffNotify(string.format("STAFF DETECTED: %s was promoted!", player.Name)) handleStaffDetected(player) end
        end)
    end)
end)

AntiAimViewEnabled = true
AccuracyTarget = 0

local antiAimConnections = {}

function toggleAntiAimView(enable)
    for _, conn in ipairs(antiAimConnections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    antiAimConnections = {}

    if not enable then
        return
    end

    local dataFolder = LocalPlayer:FindFirstChild("DataFolder")
    if not dataFolder then
        dataFolder = LocalPlayer:WaitForChild("DataFolder", 5)
    end
    if not dataFolder then
        return
    end

    local shotland = dataFolder:FindFirstChild("ShotLand")
    local shottotal = dataFolder:FindFirstChild("ShotTotal")
    local warning = dataFolder:FindFirstChild("Warning")
    local lockflagged = dataFolder:FindFirstChild("LockFlagged")

    local function safeConnect(obj, callback)
        if obj then
            local conn = obj:GetPropertyChangedSignal("Value"):Connect(callback)
            table.insert(antiAimConnections, conn)
        end
    end

    safeConnect(shottotal, function()
        if shottotal and shotland then
            local total = shottotal.Value
            if total > 0 then
                local targetLand = math.floor(total * (AccuracyTarget / 100))
                shotland.Value = targetLand
            end
        end
    end)

    safeConnect(warning, function()
        if warning then
            warning.Value = 0
        end
    end)

    safeConnect(lockflagged, function()
        if lockflagged then
            lockflagged.Value = 0
        end
    end)

    local function onCharacterAdded(char)
        local bodyEffects = char:FindFirstChild("BodyEffects")
        if bodyEffects then
            local gf = bodyEffects:FindFirstChild("GunFiring")
            local gsc = bodyEffects:FindFirstChild("GunShotChanges")
            if gf then
                local conn = gf:GetPropertyChangedSignal("Value"):Connect(function()
                    if gf then
                        gf.Value = false
                    end
                end)
                table.insert(antiAimConnections, conn)
            end
            if gsc then
                local conn = gsc:GetPropertyChangedSignal("Value"):Connect(function()
                    if gsc then
                        gsc.Value = 0
                    end
                end)
                table.insert(antiAimConnections, conn)
            end
        end
    end

    if LocalPlayer.Character then
        onCharacterAdded(LocalPlayer.Character)
    end

    local playerAddedConn = LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
    table.insert(antiAimConnections, playerAddedConn)
end

antiModConnections = {}
end -- [scope]

local function setupAntiMod()
    for _, conn in ipairs(antiModConnections) do
        pcall(function()
            conn:Disconnect()
        end)
    end
    antiModConnections = {}

    local function adjustAccuracy()
        local dataFolder = LocalPlayer:FindFirstChild("DataFolder")
        if not dataFolder then
            return
        end

        local shotland = dataFolder:FindFirstChild("ShotLand")
        local shottotal = dataFolder:FindFirstChild("ShotTotal")
        local warning = dataFolder:FindFirstChild("Warning")
        local lockflagged = dataFolder:FindFirstChild("LockFlagged")

        pcall(function()
            if shottotal and shotland then
                local total = shottotal.Value
                if total > 0 then
                    local targetLand = math.floor(total * (AccuracyTarget / 100))
                    shotland.Value = targetLand
                end
            end
        end)
        pcall(function()
            if warning then warning.Value = 0 end
        end)
        pcall(function()
            if lockflagged then lockflagged.Value = 0 end
        end)

        local ReportersFolder = dataFolder:FindFirstChild("Reporters")
        if ReportersFolder then
            for _, reporter in ipairs(ReportersFolder:GetChildren()) do
                pcall(function()
                    reporter:Destroy()
                end)
            end
        end
    end

    local function onCharacterAdded(char)
        task.wait(0.5)
        adjustAccuracy()

        local bodyEffects = char:FindFirstChild("BodyEffects")
        if bodyEffects then
            local gf = bodyEffects:FindFirstChild("GunFiring")
            local gsc = bodyEffects:FindFirstChild("GunShotChanges")

            if gf then
                local conn = gf:GetPropertyChangedSignal("Value"):Connect(function()
                    if gf then
                        gf.Value = false
                    end
                end)
                table.insert(antiModConnections, conn)
            end
            if gsc then
                local conn = gsc:GetPropertyChangedSignal("Value"):Connect(function()
                    if gsc then
                        gsc.Value = 0
                    end
                end)
                table.insert(antiModConnections, conn)
            end
        end
    end

    adjustAccuracy()

    if LocalPlayer.Character then
        onCharacterAdded(LocalPlayer.Character)
    end

    local conn = LocalPlayer.CharacterAdded:Connect(onCharacterAdded)
    table.insert(antiModConnections, conn)
end

LocalPlayer.CharacterAdded:Connect(function(newChar)
    if AntiAimViewEnabled then
        toggleAntiAimView(true)
    end
    setupAntiMod()
end)

task.spawn(function()
    task.wait(1)
    if AntiAimViewEnabled then
        toggleAntiAimView(true)
    end
    setupAntiMod()
end)

LocalPlayer.CharacterAdded:Connect(function(newChar)
    task.wait(0.35)
    charOriginalLegs = {}
    if applyCharDescription and not applyCharDescription(newChar) then
        if applyCharState then applyCharState(newChar) end
    elseif applyCharState then
        applyCharState(newChar)
    end
end)

-- ==================== SKINS ENABLED SWITCH ====================
-- OFF: every skin is taken off every gun and knife right away. ON: your saved skins go back on.
_G.__EllaSetSkinsEnabled_HOOD = function(on)
    on = on and true or false
    skinConfig.skins.enabled = on
    for _, holder in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
        if holder then
            for _, tool in ipairs(holder:GetChildren()) do
                if tool:IsA("Tool") then
                    pcall(function()
                        if on then
                            applySavedSkinToTool(tool, true)
                        elseif tool.Name == "[Knife]" then
                            cleanKnife(tool)
                        else
                            cleargun(tool)
                        end
                    end)
                end
            end
        end
    end
end



-- ==================== DEFAULTS SNAPSHOT (for Settings > General > Reset to defaults) ====================
do
    local snap = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and k ~= "Whitelist" and not string.find(k, "^__Ella") and not string.find(k, "^AdisKilled")
            and not string.find(k, "^UIVisible") and not string.find(k, "^EllaKill") and not string.find(k, "^CurrentTheme")
            and (type(v) == "number" or type(v) == "boolean" or type(v) == "string") then
            snap[k] = v
        end
    end
    _G.__EllaDefaults_HOOD = snap
end

-- ==================== KILL SWITCH HOOKS ====================
-- (the kill switch itself is defined at the very top of the script)
table.insert(_G.__EllaKillHooks_HOOD, function()
    pcall(function() enableHCSilentAim(false) end)
    pcall(function() if TriggerBot then TriggerBot.MasterEnabled = false; TriggerBot.Active = false end end)
    pcall(function() if BulletSpreadSettings then BulletSpreadSettings.Enabled = false end end)
    -- hitboxes back to normal
    pcall(function()
        for _, plr in ipairs(Players:GetPlayers()) do
            local hrp = plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then hrp.Size = Vector3.new(2, 2, 1); hrp.Transparency = 1 end
        end
    end)
    -- skin changer off + every skin removed
    pcall(function() if skinConfig and skinConfig.skins then skinConfig.skins.enabled = false end end)
    pcall(function()
        for _, holder in ipairs({LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack")}) do
            if holder then
                for _, tool in ipairs(holder:GetChildren()) do
                    if tool:IsA("Tool") then
                        pcall(function()
                            if tool.Name == "[Knife]" then cleanKnife(tool) else cleargun(tool) end
                        end)
                    end
                end
            end
        end
    end)
end)
