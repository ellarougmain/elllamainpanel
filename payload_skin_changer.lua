


    function _G.__EllaSpectateStop_MAIN()
        spec.target = nil
        hud.Enabled = false
        local c, h = getCam(), myHumanoid()
        if c and h then c.CameraSubject = h end
        if _G.__EllaTeleportUIRefresh_MAIN and selectedTeleportUserId then
            local cur = Players:GetPlayerByUserId(selectedTeleportUserId)
            if cur then pcall(_G.__EllaTeleportUIRefresh_MAIN, cur) end
        end
    end

    -- watch a player (also makes them the Teleport target, so TP goes to who you are watching)
    function _G.__EllaSpectate_MAIN(plr)
        if not plr or plr == LocalPlayer or plr.Parent ~= Players then return false end
        spec.target = plr
        selectedTeleportUserId = plr.UserId
        if _G.__EllaTeleportUIRefresh_MAIN then pcall(_G.__EllaTeleportUIRefresh_MAIN, plr) end
        hud.Enabled = true
        return true
    end
    function _G.__EllaSpectating_MAIN() return spec.target end

    function _G.__EllaSpectateToggle_MAIN()
        if spec.target then _G.__EllaSpectateStop_MAIN() return end
        local plr = selectedTeleportUserId and Players:GetPlayerByUserId(selectedTeleportUserId)
        if not plr then -- nobody picked: use the closest player
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local best, bestD = nil, math.huge
            for _, p in ipairs(otherPlayers()) do
                local r = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
                if r then
                    local d = myRoot and (r.Position - myRoot.Position).Magnitude or 0
                    if d < bestD then best, bestD = p, d end
                end
            end
            plr = best
        end
        if plr then _G.__EllaSpectate_MAIN(plr) else notify("Spectate", "No players to spectate.") end
    end

    local function cycleSpectate(dir)
        local list = otherPlayers()
        if #list == 0 then return end
        local idx = 0
        for i, p in ipairs(list) do if p == spec.target then idx = i break end end
        idx = ((idx - 1 + dir) % #list) + 1
        _G.__EllaSpectate_MAIN(list[idx])
    end
    _G.__EllaSpectateNext_MAIN = function() cycleSpectate(1) end
    _G.__EllaSpectatePrev_MAIN = function() cycleSpectate(-1) end
    prevBtn.Activated:Connect(function() cycleSpectate(-1) end)
    nextBtn.Activated:Connect(function() cycleSpectate(1) end)
    stopBtn.Activated:Connect(function() _G.__EllaSpectateStop_MAIN() end)

    do
        local sc
        sc = RunService.RenderStepped:Connect(function()
            if __EllaRun ~= _G.__EllaRunId_MAIN then
                sc:Disconnect()
                pcall(function() hud:Destroy() end)
                return
            end
            local t = spec.target
            if not t then return end
            if t.Parent ~= Players then _G.__EllaSpectateStop_MAIN() return end
            local ch = t.Character
            local hum = ch and ch:FindFirstChildOfClass("Humanoid")
            local c = getCam()
            -- keep the camera on them (also after they respawn)
            if hum and c and c.CameraSubject ~= hum then c.CameraSubject = hum end
        end)
    end
    task.spawn(function()
        while true do
            if __EllaRun ~= _G.__EllaRunId_MAIN then break end
            local t = spec.target
            if t and hud.Enabled then
                local ch = t.Character
                local root = ch and ch:FindFirstChild("HumanoidRootPart")
                local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                local mine = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local line2 = "Waiting for their character..."
                if root then
                    local p = root.Position
                    local dist = mine and math.floor((p - mine.Position).Magnitude) or 0
                    line2 = string.format("%d studs away  |  HP %d  |  (%d, %d, %d)", dist,
                        hum and math.floor(hum.Health) or 0, math.floor(p.X), math.floor(p.Y), math.floor(p.Z))
                end
                hudInfo.Text = "Spectating: " .. t.DisplayName .. " (@" .. t.Name .. ")\n" .. line2
            end
            task.wait(0.2)
        end
    end)

    -- ---------------- ESP THAT WORKS ON MOBILE ----------------
    -- Uses normal on-screen GUI pieces instead of the Drawing library (which phones often lack or misplace).
    -- It is used automatically in Mobile Mode, or when you turn on "Mobile ESP (GUI)" in the ESP tab.
    function _G.__EllaUseGuiESP_MAIN()
        return _G.ESPGuiMode == true or _G.MobileMode == true or _G.__EllaNoDrawing_MAIN == true
    end

    local egui = newGui("EllaESPGui_MAIN", 2147481000)
    local espParts = {}

    local function makeText(parent, size)
        local t = Instance.new("TextLabel")
        t.BackgroundTransparency = 1
        t.Font = Enum.Font.GothamBold
        t.TextSize = size
        t.TextStrokeTransparency = 0
        t.TextStrokeColor3 = Color3.new(0, 0, 0)
        t.AnchorPoint = Vector2.new(0.5, 0)
        t.Size = UDim2.fromOffset(180, size + 2)
        t.Visible = false
        t.Parent = parent
        return t
    end
    local function makeESP(plr)
        local f = Instance.new("Folder")
        f.Name = plr.Name
        f.Parent = egui
        local box = Instance.new("Frame")
        box.BackgroundTransparency = 1
        box.BorderSizePixel = 0
        box.Visible = false
        box.Parent = f
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 1.5
        stroke.Parent = box
        local hpBg = Instance.new("Frame")
        hpBg.BackgroundColor3 = Color3.new(0, 0, 0)
        hpBg.BackgroundTransparency = 0.3
        hpBg.BorderSizePixel = 0
        hpBg.Visible = false
        hpBg.Parent = f
        local hpFill = Instance.new("Frame")
        hpFill.BorderSizePixel = 0
        hpFill.AnchorPoint = Vector2.new(0, 1)
        hpFill.Position = UDim2.new(0, 0, 1, 0)
        hpFill.Size = UDim2.new(1, 0, 1, 0)
        hpFill.Parent = hpBg
        local tracer = Instance.new("Frame")
        tracer.BorderSizePixel = 0
        tracer.AnchorPoint = Vector2.new(0.5, 0.5)
        tracer.Visible = false
        tracer.Parent = f
        local o = {Folder = f, Box = box, Stroke = stroke, HpBg = hpBg, HpFill = hpFill, Tracer = tracer,
            Name = makeText(f, 13), Disp = makeText(f, 13), Dist = makeText(f, 12)}
        espParts[plr] = o
        return o
    end
    local function hideESP(o)
        o.Box.Visible = false o.HpBg.Visible = false o.Name.Visible = false
        o.Disp.Visible = false o.Dist.Visible = false o.Tracer.Visible = false
    end
    Players.PlayerRemoving:Connect(function(p)
        local o = espParts[p]
        if o then pcall(function() o.Folder:Destroy() end) espParts[p] = nil end
    end)

    do
        local ec
        ec = RunService.RenderStepped:Connect(function()
            if __EllaRun ~= _G.__EllaRunId_MAIN then
                ec:Disconnect()
                pcall(function() egui:Destroy() end)
                return
            end
            local want = _G.__EllaUseGuiESP_MAIN() and _G.ESP_Enabled and (_G.ESP_Boxes or _G.ESP_Names
                or _G.ESP_DisplayNames or _G.ESP_Health or _G.ESP_Distance or _G.ESP_Tracer)
            egui.Enabled = want and true or false
            if not want then return end
            local c = getCam()
            if not c then return end
            local vp = c.ViewportSize
            local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local col = _G.ESP_Color or Color3.new(1, 1, 1)
            for _, plr in ipairs(Players:GetPlayers()) do
                if plr ~= LocalPlayer then
                    local o = espParts[plr] or makeESP(plr)
                    hideESP(o)
                    local ch = plr.Character
                    local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
                    local hum = ch and ch:FindFirstChildOfClass("Humanoid")
                    local skip = _G.Whitelist and _G.Whitelist[plr.UserId]
                    if hrp and hum and hum.Health > 0 and not skip then
                        local rp, on = c:WorldToViewportPoint(hrp.Position)
                        if on and rp.Z > 0 then
                            local head = ch:FindFirstChild("Head") or hrp
                            local hp = c:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                            local lp = c:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                            local h = math.abs(hp.Y - lp.Y)
                            local w = math.max(8, h * 0.5)
                            local left, top = rp.X - w / 2, hp.Y
                            if _G.ESP_Boxes then
                                o.Box.Position = UDim2.fromOffset(left, top)
                                o.Box.Size = UDim2.fromOffset(w, h)
                                o.Stroke.Color = col
                                o.Box.Visible = true
                            end
                            local ny = top - 15
                            if _G.ESP_Names then
                                o.Name.Text = plr.Name
                                o.Name.TextColor3 = col
                                o.Name.Position = UDim2.fromOffset(rp.X, ny)
                                o.Name.Visible = true
                                ny = ny - 14
                            end
                            if _G.ESP_DisplayNames then
                                o.Disp.Text = plr.DisplayName
                                o.Disp.TextColor3 = col
                                o.Disp.Position = UDim2.fromOffset(rp.X, ny)
                                o.Disp.Visible = true
                            end
                            if _G.ESP_Health then
                                local pct = math.clamp(hum.Health / math.max(1, hum.MaxHealth), 0, 1)
                                o.HpBg.Position = UDim2.fromOffset(left - 6, top)
                                o.HpBg.Size = UDim2.fromOffset(3, h)
                                o.HpFill.Size = UDim2.new(1, 0, pct, 0)
                                o.HpFill.BackgroundColor3 = pct > 0.5 and Color3.fromRGB(50, 255, 50)
                                    or (pct > 0.25 and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 50, 50))
                                o.HpBg.Visible = true
                            end
                            if _G.ESP_Distance then
                                local d = myRoot and math.floor((myRoot.Position - hrp.Position).Magnitude) or 0
                                o.Dist.Text = tostring(d) .. " studs"
                                o.Dist.TextColor3 = col
                                o.Dist.Position = UDim2.fromOffset(rp.X, top + h + 2)
                                o.Dist.Visible = true
                            end
                            if _G.ESP_Tracer then
                                local from = Vector2.new(vp.X / 2, vp.Y)
                                local to = Vector2.new(rp.X, rp.Y)
                                local d = to - from
                                o.Tracer.Size = UDim2.fromOffset(d.Magnitude, 1.5)
                                o.Tracer.Position = UDim2.fromOffset((from.X + to.X) / 2, (from.Y + to.Y) / 2)
                                o.Tracer.Rotation = math.deg(math.atan2(d.Y, d.X))
                                o.Tracer.BackgroundColor3 = col
                                o.Tracer.Visible = true
                            end
                        end
                    end
                end
            end
        end)
    end

    -- mobile ESP button: turns ESP on/off (and picks sensible things to show the first time)
    function _G.__EllaToggleESP_MAIN()
        _G.ESP_Enabled = not _G.ESP_Enabled
        if _G.ESP_Enabled and not (_G.ESP_Boxes or _G.ESP_Names or _G.ESP_DisplayNames or _G.ESP_Health
            or _G.ESP_Distance or _G.ESP_Tracer or _G.ESP_Skeleton) then
            _G.ESP_Boxes = true
            _G.ESP_Names = true
            _G.ESP_Distance = true
            _G.ESP_Health = true
        end
    end
end
-- ============ END EXTRA FEATURES ============

-- ============ MOBILE MODE: on-screen buttons ============
-- Turns on automatically on phones/tablets. PC users can switch it on in Settings > Mobile Mode.
-- Buttons: CAM, SPD, JMP, UI (hide menu), Z+ / Z- (camlock zoom), TP (teleport), SPEC (spectate), ESP.
-- Use "Move Buttons" in Settings > Mobile Mode to drag them where you want.
do
    -- everything starts OFF: turn on what you want in Settings > Mobile Mode
    _G.MobileMode = false
    _G.MobileMoveButtons = false
    _G.MobileBtnSize = 54
    _G.MobileBtnShow = {Camlock = false, Speed = false, Jump = false, HideUI = false,
        ZoomIn = false, ZoomOut = false, Teleport = false, Spectate = false, ESP = false, ZoomKey = false, Flamelock = false}

    local function notify(text)
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Mobile Mode", Text = text, Duration = 3 })
        end)
    end

    local mgui = Instance.new("ScreenGui")
    mgui.Name = "EllaMobileButtons_MAIN"
    mgui.ResetOnSpawn = false
    mgui.IgnoreGuiInset = true
    mgui.DisplayOrder = 2147483000
    mgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okP = pcall(function() mgui.Parent = (gethui and gethui()) or PlayerGui end)
    if not okP or not mgui.Parent then mgui.Parent = PlayerGui end

    -- ---- actions (same behaviour as the keybinds) ----
    local function doSpeed()
        if not _G.EllaSpeedMaster then notify("Turn on Speed Master first (Clipbot > Speed).") return end
        _G.EllaSpeedActive = not _G.EllaSpeedActive
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            if _G.EllaSpeedActive then
                hum.WalkSpeed = tonumber(_G.EllaSpeedValue) or 16
            else
                hum.WalkSpeed = 16
                task.spawn(function()
                    for _ = 1, 10 do
                        task.wait()
                        if _G.EllaSpeedActive then return end
                        if hum.Parent then hum.WalkSpeed = 16 end
                    end
                end)
            end
        end
    end

    local function doJump()
        if not _G.EllaJumpMaster then notify("Turn on Jump Master first (Clipbot > Speed).") return end
        _G.EllaJumpActive = not _G.EllaJumpActive
        if not _G.EllaJumpActive then
            if _G.__ResetJump then _G.__ResetJump() end
            task.spawn(function()
                for _ = 1, 10 do
                    task.wait()
                    if _G.EllaJumpActive then return end
                    if _G.__ResetJump then _G.__ResetJump() end
                end
            end)
        end
    end

    local function camlockPress()
        if not _G.CamlockEnabled then notify("Turn on Camlock first (Combat > Camlock).") return end
        if _G.CamlockAutoToggle then notify("Camlock is on Auto Toggle (works by itself).") return end
        if _G.CamlockMode == "Hold" then
            EnableCamlock()
        else
            if Camlock.Active then DisableCamlock() else EnableCamlock() end
        end
    end
    local function camlockRelease()
        if _G.CamlockEnabled and not _G.CamlockAutoToggle and _G.CamlockMode == "Hold" then
            DisableCamlock()
        end
    end

    local function doHideUI()
        setMainUIVisible(not WindowOuterBorder.Visible)
    end

    -- what each button does: press / release / tap (tap runs when the finger lifts)
    local ACT = {
        Camlock  = {press = camlockPress, release = camlockRelease},
        Speed    = {tap = doSpeed},
        Jump     = {tap = doJump},
        HideUI   = {tap = doHideUI},
        ZoomIn   = {tap = function() _G.__EllaZoom_MAIN(1) end, repeatTap = true},
        ZoomOut  = {tap = function() _G.__EllaZoom_MAIN(-1) end, repeatTap = true},
        Teleport = {press = function() if _G.__EllaTeleportPress_MAIN then _G.__EllaTeleportPress_MAIN() end end,
                    release = function() if _G.__EllaTeleportRelease_MAIN then _G.__EllaTeleportRelease_MAIN() end end},
        Spectate = {tap = function() _G.__EllaSpectateToggle_MAIN() end},
        ESP      = {tap = function() _G.__EllaToggleESP_MAIN() end},
        ZoomKey  = {tap = function() if _G.__EllaZoomKeyToggle_MAIN then _G.__EllaZoomKeyToggle_MAIN() end end},
        Flamelock = {press = function() _G.__EllaFlamePress_MAIN() end, release = function() _G.__EllaFlameRelease_MAIN() end},
    }

    -- default place on screen (col counts from the right edge, row from the top)
    local DEF = {
        {id = "HideUI",   label = "UI",   col = 1, row = 4},
    }
    local savedPos = {}
    local buttons = {}

    local function layout(d)
        local b = buttons[d.id]
        if not b then return end
        local sz = _G.MobileBtnSize
        b.Size = UDim2.fromOffset(sz, sz)
        b.TextSize = math.max(10, math.floor(sz * 0.26))
        if not savedPos[d.id] then
            b.Position = UDim2.new(1, -(d.col * (sz + 10) + 4), 0.2, (d.row - 1) * (sz + 10))
        end
    end

    local function refresh()
        mgui.Enabled = _G.MobileMode == true
        for _, d in ipairs(DEF) do
            local b = buttons[d.id]
            if b then
                b.Visible = _G.MobileBtnShow[d.id] ~= false
                layout(d)
            end
        end
    end
    _G.__EllaMobileRefresh_MAIN = refresh
    _G.__EllaMobileResetPos_MAIN = function()
        savedPos = {}
        refresh()
    end

    for _, d in ipairs(DEF) do
        local name = d.id
        local b = Instance.new("TextButton")
        b.Name = name
        b.AutoButtonColor = false
        b.Text = d.label
        b.Font = Enum.Font.GothamBold
        b.TextColor3 = Color3.fromRGB(255, 255, 255)
        b.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
        b.BackgroundTransparency = 0.25
        b.BorderSizePixel = 0
        b.Parent = mgui
        Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
        local st = Instance.new("UIStroke", b)
        st.Color = Color3.fromRGB(255, 130, 190)
        st.Thickness = 2
        buttons[name] = b

        local dragging, dragStart, startPos, pressed = false, nil, nil, false
        b.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            pressed = true
            dragStart = input.Position
            startPos = b.Position
            if _G.MobileMoveButtons then
                dragging = true
                return
            end
            local a = ACT[name]
            if a.press then a.press() end
            if a.repeatTap then
                a.tap() -- zoom keeps going while you hold the button
                task.spawn(function()
                    task.wait(0.35)
                    while pressed and not _G.MobileMoveButtons do
                        a.tap()
                        task.wait(0.1)
                    end
                end)
            end
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    if not pressed then return end
                    pressed = false
                    dragging = false
                    if _G.MobileMoveButtons then return end
                    if a.release then a.release() end
                    if a.tap and not a.repeatTap then a.tap() end
                end
            end)
        end)
        UIS.InputChanged:Connect(function(input)
            if not dragging or not _G.MobileMoveButtons then return end
            if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
            local delta = input.Position - dragStart
            b.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            savedPos[name] = true
        end)
        UIS.InputEnded:Connect(function(input)
            if (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1) then
                if dragging then dragging = false end
                pressed = false
            end
        end)
    end
    refresh()

    -- show which features are currently ON
    local ON_COLOR = Color3.fromRGB(255, 130, 190)
    local OFF_COLOR = Color3.fromRGB(25, 25, 32)
    task.spawn(function()
        while true do
            if __EllaRun ~= _G.__EllaRunId_MAIN then
                pcall(function() mgui:Destroy() end)
                break
            end
            if mgui.Enabled then
                local states = {
                    Camlock  = Camlock and Camlock.Active,
                    Speed    = _G.EllaSpeedMaster and _G.EllaSpeedActive,
                    Jump     = _G.EllaJumpMaster and _G.EllaJumpActive,
                    HideUI   = not WindowOuterBorder.Visible,
                    Teleport = selectedTeleportUserId ~= nil,
                    Spectate = _G.__EllaSpectating_MAIN and _G.__EllaSpectating_MAIN() ~= nil,
                    ZoomKey  = _G.__EllaZoomKeyState_MAIN and _G.__EllaZoomKeyState_MAIN() or false,
                    ESP      = _G.ESP_Enabled,
                    Flamelock = _G.FlamelockEnabled and _G.FlameActive,
                }
                for name, b in pairs(buttons) do
                    b.BackgroundColor3 = states[name] and ON_COLOR or OFF_COLOR
                end
            end
            task.wait(0.15)
        end
    end)
end
-- ============ END MOBILE MODE ============

-- ============ LEFT TP BUTTON (ON/OFF switch, sits under the game's BUILD / red buttons) ============
-- Tap it to switch Teleport ON (pink) or OFF (dark). It stays on screen while you zoom in and out.
--   OFF: clicking a person only spectates them, nothing teleports you.
--   ON : clicking a person (Teleport tab list, or world click with Select Tool) / Teleport Key teleports to them.
-- Show/hide it in Settings > Mobile Mode > "Left TP Button".
-- To move it: Settings > Mobile Mode > turn on "Move Buttons", then drag it. "Reset Button Positions" puts it back.
do
    _G.LeftTPButton = false -- starts OFF
    local DEFAULT_POS = UDim2.new(0, 6, 0.62, 0) -- left edge, just under the BUILD + red combat button

    local lgui = Instance.new("ScreenGui")
    lgui.Name = "EllaLeftTP_MAIN"
    lgui.ResetOnSpawn = false
    lgui.IgnoreGuiInset = true
    lgui.DisplayOrder = 2147482000
    lgui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    local okL = pcall(function() lgui.Parent = (gethui and gethui()) or PlayerGui end)
    if not okL or not lgui.Parent then lgui.Parent = PlayerGui end

    local tp = Instance.new("TextButton")
    tp.Name = "TPSwitch"
    tp.Size = UDim2.fromOffset(78, 34)
    tp.Position = DEFAULT_POS
    tp.AutoButtonColor = false
    tp.Text = "TP OFF"
    tp.Font = Enum.Font.GothamBold
    tp.TextSize = 14
    tp.TextColor3 = Color3.fromRGB(255, 255, 255)
    tp.BackgroundColor3 = Color3.fromRGB(25, 25, 32)
    tp.BackgroundTransparency = 0.2
    tp.BorderSizePixel = 0
    tp.Parent = lgui
    Instance.new("UICorner", tp).CornerRadius = UDim.new(0, 8)
    local tpStroke = Instance.new("UIStroke", tp)
    tpStroke.Color = Color3.fromRGB(255, 130, 190)
    tpStroke.Thickness = 2

    local dragging, dragStart, startPos = false, nil, nil
    tp.InputBegan:Connect(function(input)
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
        if _G.MobileMoveButtons then
            dragging = true
            dragStart = input.Position
            startPos = tp.Position
        end
    end)
    tp.Activated:Connect(function()
        if _G.MobileMoveButtons then return end -- while moving buttons, a tap must not switch it
        _G.TeleportEnabled = not (_G.TeleportEnabled == true)
        if not _G.TeleportEnabled and stopTeleportLoop then stopTeleportLoop() end
        pcall(function()
            game:GetService("StarterGui"):SetCore("SendNotification", {
                Title = "Teleport", Text = _G.TeleportEnabled and "ON - press the TP button to teleport to your target" or "OFF - teleport disabled", Duration = 2 })
        end)
    end)
    UIS.InputChanged:Connect(function(input)
        if not dragging or not _G.MobileMoveButtons then return end
        if input.UserInputType ~= Enum.UserInputType.Touch and input.UserInputType ~= Enum.UserInputType.MouseMovement then return end
        local delta = input.Position - dragStart
        tp.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end)
    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    _G.__EllaLeftTPReset_MAIN = function() tp.Position = DEFAULT_POS end

    -- pink + "TP ON" while teleport is on; removes itself when the script is re-run
    task.spawn(function()
        while true do
            if __EllaRun ~= _G.__EllaRunId_MAIN then
                pcall(function() lgui:Destroy() end)
                break
            end
            lgui.Enabled = _G.LeftTPButton == true
            local on = _G.TeleportEnabled == true
            tp.Text = on and "TP ON" or "TP OFF"
            tp.BackgroundColor3 = on and Color3.fromRGB(255, 130, 190) or Color3.fromRGB(25, 25, 32)
            tp.BackgroundTransparency = on and 0.05 or 0.2
            task.wait(0.15)
        end
    end)
end
-- ============ END LEFT TP BUTTON ============

-- ============ PLUSH IMAGES (teddy bear top-right of the header, bunnies bottom-right, both INSIDE the menu) ============
-- Roblox cannot load a picture straight from a file, so the pictures are stored inside this script,
-- written to your executor's workspace folder, and loaded with getcustomasset.
-- (Needs an executor with writefile + getcustomasset. If yours has neither, the pictures just stay hidden.)
-- Turn them on/off in Settings > Background > "Plush Images".
do
    _G.SidePlushImages = (_G.SidePlushImages == true)

    local PLUSH = {
        bear = {file = "ella_plush_bear_v1.png", w = 179, h = 230, b64 = table.concat({
        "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",
    })},
        bunnies = {file = "ella_plush_bunnies_v1.png", w = 270, h = 170, b64 = table.concat({
        "iVBORw0KGgoAAAANSUhEUgAAAQ4AAACqCAYAAABcS6HpAADwtUlEQVR42uz9edhl53UXiP7WO+y9zznfUKOG0mhb1mDJ84AdO7EVcBxCnBGJOAxJgxsDgX7o5uH2TehLlZpwE2hC0xC4Nw4QkgbSqOhgMnETBluO7diOldiONdiSNas01PgN55y99zus+8d633fvc6ocApnsUN/z1COpVPV955y993rX+q3fQLj89WX7dfz4cXXixAl14sSJeM8998Tx/2PmKQBz5swZBoDlcmmZqwNTqw8FpuuAeISU9SH00Zi6j/BnQohn61q9ePjw4eeIKKz/PGbWACIAEBFfvgKXv77UF13+CL48r8u9996r7r777pAf6LOLxdX9zuJKreklAL/Wd/3NWqnNwJFBACIaUuqggjroQn+AIyZgMIFi3TSBNLVA3I3sz4Bwf4y4D8ALSqnzZjp1042NxYTocQDELDXjxIkTdOLECb5cSC5/XS4cX+ZfzKyIKAIA7/Dhp/df+Prg2q8jMq+ZTusrFamDiqgKwUNrA4ChtQaRgvMO3gW07RK2ssyRiZRCU9cAAUopKKUABpbLpXfOLbz3+6RUIKhzVV3/b1deeeRfE1H3pV5b/tfLheRy4bj89eVSNO5lTXdTYObmyUee/nYfuz9rK/vmyWxWKWPAMSAEzwDHGJlDCKSUgjEGIEIMAcZo8j6QVhohBihSqOsave8RQ2SlNSsiAFDOOYoxAiAQAO/8gkj9YlXZF5vp9MGtrY2fAvB86jjc+ljzoQ99iN7xjnfEy4XkcuG4/PV73Gk88sgLN3Hc+/7g+m+3tjakFZqmCcYaMCIpItJKUYgCeSilQEQgRYghQikFZgaBwGBYY6G0Qt/1cN6BiKC1glKaQwjMzCAixBiZI2trLUIM8D6grqqHnXePEVHwMX5uvlz++62jR8/b2ezxQ0Q749f+oQ99SJ0+fZrvuusuvlxILheOy1+/i0Xj7Nmzt58+fe6fNlX9pt73MNpGrRWZypDVBqSGcYPBAAMxxvJ7pAgcGcxcft9aixgjQgjl940xMMbAuaGJUErBx8DOeQaAyFE1VQXvHGKM8CECRDuk1N58Pv9YdO5ntra2njJb5pErNq547hLviS5jI5cLx+Wv37miQQDw3HPPHVnsLX7CVPbrW+e8ItKTSUMAYDQlPAOlQBAIGcRkMBRJkQCkmHjvSzeS/176eQkTIfR9jxAClFKomho+eDADRISu7xkxgplj27ZkrYW1Vhmt4Z3HYrHowdhnpocCwicV1EOqMg/UevZc3+9euOGGG85fxkUuF47LX79DXx/84AfNnXfe6R/89Qe/jRH/ua6qWmsNa42ylYE89/KwgxWIAaU1FEkBifJwgxRBkwYpBSKUokJE5df4qktnAjAiAjOM1iAQFAEseAecc6X4eO+ZmWEry0opdj5q17vU0QQs5ssQYzzbB39qtjF9sarrk8/3/U++5uqr55c7kN9/X+byR/B7+3X69GkGAKXVK42pJy441kajriyU0WCOiFF+ERiRAWKAlAJzhPcybhiygMqYByNGBpE89HlEYQj2oRQBYBijESMAjlBE4BARRieKUgStCdpoKAUKIYDABI7QWjHqipUiBiuabpBm4IomxCuMtei79mu2ffzmx598+j9NavvLAD5JRDFxRS7jIJc7jstfv5UxJT3Y5qEHP/9jVWX/uA/eK0VmMpmgqiuoBHpGZnD0gGIYbaFIfp9B0FrDGF3GGSIF5gDnAozWgAJCZMQYQMiFQAPE4MCIIUApglIGkSM4BsTI4LTC1VpDKYW27eC9K4CrIgKRQpDCxiEGhBARglSF2lbwXYcY4qno/d9SVv3ja665ZnG5A7nccVz++i18nThxggDE++9/bNovzhxpphMYa9BMahAxOEaQ0mAwQnCI0QM+giqFqBRiDFCkZVQhBVIKMQQwB3gveAUTIwYGlBSYVLIQYoRWBK0IwTNCYGhDUAmSIGLpatK4o7SGUoKfgKgUFCJCdIkjBsioowghMgfvWBvNWqljvQ8/EFx4+6lnTv00FH4FwBeIyI9wkMsdyFfQl7r8EfzWuwZmVvfee69m5kv9Uvl0/VJfR6u5cn1bR98jRJe2Hlp4G94juB7B9WCOgFLIvIu8emVmhBDBkQEQvPfptUW4Pq1gM/krNZocZcvCICTgUzqbEACS35Ntjbz0GAKICFVVld/LQKq1phQRow1sZTCdNFTXlVKKFAjR1ma6ubn5bTHyj8zny5NPPPrEDz365JNvuJdZE1EkIv7gBz9o/nOf1eWvy6PKV0xhWPusmIiYmenkyZPqrrvu4sz0/A2+hzp58iTdddddcXyqplGFHzr90Ob5B079pLH2j7Aiv7W9babTWTrVVVmnGitrVKUNMv+CY+oIlIa1BjEyQvCIMWK5XEIrjc2tLSgjRSOEIF0DAGstOMr3AbOsXlk6jbquQTqNQ5HBGAqU1kO3MXov5fuGyECIUFrDe48YgpDPlGYQqb53aJdLIPCzpPXP19b+86uvu/oTmbE6Zs9e/rpcOL4iC8al2uf8wI/++/Du7u6h+Xy+xT03DoC1WG7Wdbt5+PAFIjq19n3pxIkTuP322+mBBx7gEydO6E9+9MM/oYi+w8fotVFmMplgtrGZTnQLrTVCiPDRQRsDaysABKNtAkGRHmSG9zKqhBBgjUEznUIbjRgZzvXSGRgrHQMYRmn4IFsUrWX0qaoKymgEHxA5pvFldbVrjJGuxgUQAUoJmBtcgA9eNjUJoyEiKFJwzHBdx8u2RewDVcYicnwRiv4dg3/yuuuu+xARdeuf8eWvyxjHl3dncRLqxAMnShfBzLSzs3OQqDlc19B1XT9NRPOHTvPmVjz7ltC13/Dkk8+8FjFeRaBNJq4AYL5wXdf37V7nT586deqDlar+YzU9/GkiOgPZKoyxDq7q6oF2MQcTaWssK6WIY0BkhkqYQoheWJ1tAEeWziMi8TdoNLaE0lFooxGCl44hyi9TicaFCIUPwpxRCikMIQRZfWBtrasEFGXm0boWUCS/H6J8X2tNhlPK32ViKABN05DSGgssGFpFq80VwYXv6pfuW1547vS/OX16928R0cOXsY/LHceXa6GgkydP0tGjR+n0P/pHfPfJk0Vq/vTTZ66tDL41wL2FY7wxhnglkdEMfCEiPOl8vLHv2j8wsdWmbCkUSAvmAGbZghBglAIB4BB3taKHoPUvQeOXfOdPTyZW0WTz6UPT6VOf+MQnDnf7p/9hVTV/zNY1TyYTEnq4RmUrVPUEvXfw0QuHgxSMsdDGSOfAgEm4BHNECBEAQyk59SmJ25gZ2ihobYXvEWS0YY4gpWBNVb4HCIgjPkjGPEKQ9bDre1hbQ1sNsBSPvu/geoe6smllnFbDiXPinU/dTkTnHDgyQgjR+8AAaWMqdO3yE7qxf+XGa6756O9U8VjHUi4Xp8uF4z9bLOQ+udiP4gtnzmypC/ObtY7vJtLv1qRfWzdW1pbptjLGyEPjPHrXI4TARmtWxjCICWkyt1bLmpIjjNJkK0taaYAIi+WyDz7sGqOVNuqxtt37Ozdc+/J/9dGP/sLXaKZfmDSTxqTxRJECE8EYAx8jGBFKaWht0TQTEAghRgQfUoeRGKZpVUoEMAjMwstQpEBagxL5KyIixoCqqqFIXp90HwAxp80NQWkDUlI8XN8h+AhmJLBUIf0gLNslvPOoqlp4IizbIQFYI3wIIsoDCuVday0sViGfMPugnPOPktLHb7zxuv8rd2i/mYd7XBBOnACdOCH/fvLkSQLuAnASd911V+qFwMk6AAmDwsmTJ3EXANx1F3ASOCl/nlNnWDrE/9YLDf03VDCwhktsnD9//vDe6T0NiztC5LcrrV+pCK+01l5FRHDBcxSKJVlr5EQn4hACRJmqSRlCkZQx0ggh4GHwHqQ4zf4M7z1rbVg2LQCz8CyWi8XucrnzE88/f+pp3/bfO5tODjSTKRtrSWvZonjnAEVQmsAAtLJoJjMBNb3wLoyxqKsKzBAg1Vq4vpfCkUYORQra6DJC5Nc/nUyTLkVIZnmU4RCgtJaCyQydxhjvPBiANRa5MwohoOtEkS9cD13GJiIkIhvK1ijG4dlr27bcjX3XR2JWwYc9kPrBa6+/9ocAuHHncantS8Z4pP/6zd0Xv5UC8N8yF4V+3xeMEyeIknvWJz7x4OHZtn2jDnyLNvotlTWv4BArZcyxurKbSus8YoQQPIFICRUbSVEqv/KWg5SC0gQwIXIsuo+8yvS+F8Znwg44stC9GRwjgzmACFETaa0Iy+WyP3vmtN65cFZZY6iqa1hrUNcNnHMCQWhCcB4MATiV0mn9Kl2JrSpwlI0GkfA6mqYp4wWlLQ0zQysNUwmZy2gLMKf3l/gayEK5SjqGGBJ4KpR0UgBBQWlVxrPgZZ1bVRYEJdJ+JRhH77yMVMbCGA1Axh5hxwb5/+nn+N5F5qjA5JXV/89jx679oXvvvVfnbuE32rowc/3QQ89uWIspETcquCkpe6i21WEPfyBGHELkq7q+3daGAmmaM2MRQgh1bY0CIgdaROeXLYcLVVW9CIQXa9Q70Tbzdoq9m48c2R3/zOPHjysAWHdqu1w4vrK6C3X/++9Xb3jfGzwAfv75vVfunH/xTyyWi6+O3r9yY3Nzo2ka1HUFpTTm830oowJJYaCqqtKaQoBJnYhVPm0plEqtv1bwwSdaNwo4aa08GMLe9GCWrgMYVpZEJMUnvWqtdVSktPcObbfEC6eewf7+Hg5sH0DdVAjey7oVQPAePgQgPYTeC9/DGAVtKjlw08/UxqCqJyORHMH7gMV8D0QKOhUm2cpo1HUDraRTCDFzN+oEuvrCHcnq27wK9t4VKb+wU82KcncQ3unSpchnEEGKELzHcrmAUjoVW8A7H5mjYsaLdVP9qSuvvOYXRte5wd7exhNnl8b73WNK2VdYa291zh8L3h/WpI+SVlsx8JSjrznSrK7tTButiRQxM3zok9JYrqVRBqQBYunw2mWLruvY1lWrldntXLtHpPa1tWcQ4iPBu1+ExkduueWW83n0ZWZ98uRJpNU71oHwy4Xjy7RorI0j+uGHH/kOBXWPrezLlNKIYBARa6VAipkZCD7QZDoho5W0z+mmlpNSrn3wcnJWVT2Ixkg6jTyr5wckU8CJhDfR930BF4uilYf7KW8xCMSkiJQhLPfnuHDuLLrlHK5vUVUVJtMplJYH37k+CdVITuu+ByBr1Biks9BaQyspJs1kAq2Ee+GDx3I+Fx6HIlT1REBPH1HXDSpbo3RfzKkIsnAyRh1Ufu359Y9vKymQPJL1RyGOpWKnjUEew0IIaJcLdH0Ho21Z/2ql4ZyLwnxXj+uq/jvVRvXzFOhmFfi7Qx9u2NtfVItueZVW5oqmritSWnAZRVDGAKl7ErIayno4cmQxSYyUR6bKWk4SAIK8dyJQGatcCAAzjDbo2x6+a/e1rT7dtd2vR9DHOq9+4XWvu/n06P5TJ06c+H3ZhdDvoy6Dkohqevbs7qvOP//iFQz/bh/jH6+aZhKYo7UN6mklew7ixD0gEBMUFETvJXqOsn7UJApSL6BeVVWls9BagwlwfQ8kADMTs0whXEkbnotFWU1G0Zkk7hW8DyCd+RiCLRCAxf4OXjz1DBaLPcw2NjHbFG6Hcw4IEc4LoSsGj67vLvLmUEpBG4Nm0sgGI8YEdgqVPUbhX1R1A1Hl1tDKlMJoKxmHuq4d4RWCaeSOQmsF55x0DwRYW6HvO+l6tC5M1kwa08aAoIqpkPcei+UCBIK1FUKUwlhXDZRWWC6XXBlLiAis8QUNdXQ63TgSA6PvHfrgMwAbKd3VRESkCNEHkNIyUkaiyFLAjNHg9OHnriMT3WJ6n0abwlnp+55b0d1Aa8UcGRqkmrpB23dw3s3J2F/2zv8koD9+5MjWs4cOHdr5/YqF0O+TLgMA+FnmaXzmxe917fLPKdBUKZqGxGCwVaVMVcFYLRgBi6ENKQYi",
        "pU5DthEKSub3tEqNIxWqNgbIMnZtkoeFnKwFyyiGORrGWITgi5FOCIITEFA4D8xRVK/p5+XvQxAKuHcdnn/2SZw/+yI2N7Yw2z4ATgxQRQqcTviuWyJEAVy9c/KgK5IVq1boli1ijDJKpU7A1g2ayRQEgrG2jCnGVtDGlFHIuS5hF1V6ffLwheDhvU9dFaCUdBLBB2htiptY5nvotB7mGBFTYWNmOO+kgJmhcBhrMZ1toO97cAgxxEhN05CA0AhECj4GUkoDHEkrTUoRnPPlZyEphUW8x7DGgMGy2VE6/TmVgFsuI6QcFHqEwQizVulkXRAjuq5nEEUGE2mtKlujb7u+d/4Jo9UjSquPsNU/feOxYw/+futA6Cu8aBgi8rzPVz179vR3tn379ZHDnbW1huX/B6ONYjAprWAr4Vs455NkXEO60gBtVk1vTKZUExASqzKLybJWI4N7RHIjFneu1NYDQFVZuXHjII9XSk753PFnroOMw6qMNYAwPQEpOGdOPYPzp18AKGAyncr4YYRBSiQ4g0+cDClWHogMpQyIgb7vUxuv5b3HAGiD6WxjMPqJEdok3EMbaG3gvENdyQMNTsUT8vS2XZc6KkodS4UQGBwiSGt436cHWCH49OBpOenz2OO9B5gxnW7AmhrO9YgcoI3FZDITGjwiut6xMTraqiYCqYIXQWNkgQjvffIvYYToR58nyio4//fYdmBc+PO/+8ScVUAa3UR9nH9OxprSxYtaG22tBSJjf28vRo4PQql/WVVbP37DDUdP5RH6UnSAy4Xjd6HLOHn3SXX3ybsDM+svPvL09yHGE6YyqvcOtrKMwCBFNJk0MjJwANIpNBZvIV9zGm4iGTV0kqfH0jHIw6FWxg0fYlk3KqVQVVW64XwBQnOLnotJ/vP5e5UbNAYw08i5S7YfsplQMEQ4++JzeObJR9G2+9jc3ETdzATQ1JWsXWNMN3sAJ0AXDGiSDQcLz1w2KtaASSeMIsK5XvgglRQOJPBSK426qQuYyRxhtIIyRsapxaJgO1obUeZGIZQVjY22UnxJ1tWypeGEBxn5GbYBKSGR+RAx29hAXU+SwlceVGMMmqZJ6920BQoi+mMwnPMruFGMYWCxgsp2LBeIccEZF5L8/TPwLdec0fehXMvx6Jn/Xu8CEzO00cwBKoaAxXyOGOOHlFb/9PAVN/30oUO085U+vtBXYtHIH/bjjz/z2v2dvT/H4PdUVb0Rwdw0VuWHV2sFow20SdL05PqdbxpVbiIu9nt5VSmEKQWtMzeAy41abpSEiWS6dx4Dxjfi+JRzyb8z35gmAYRZeJYdx/OGptxTiRpujIZzPXbOn8aTjz2E+c55TCYTHDh4GFU9hWCKKhW8pF5Nfz+y0NSNlfUrRwFCTVWh7zos2yW65RIxEcWIVOJtaFR1LZgKx/S5GdS1haksCISu6wScTYCvc24Y+5R0IZw3SqSGokpAVdXY2tySIuO86H4FxcRsYxNVXSeQWQBOa60I8Cix1ECIIeETBMTAxchIwNjMWuXkOTIIwvNnbowRcHpUAMbcEOl4UAps7jjytRyD3THKfSZgugYxc+QI7xwt5sslCP/OVM3fefnLX/LLeXz5ShT00Vdi0WDmycMPfvG/967/n6aTyQ1RNBI8aWqqG1GQEgk2wUEeBFnS8uDVyQxTyUwvI4cftgU8fDJys9GK+nP9xAIErQdjxecz//88wuTCkbsJeZ20MsbI6SZisRSqJg9w8h2Vtj5g78JZPPv0F7G/cxZaaUybGZSpQCQAp2AfCkppKEOIiAjOAwTUVQVK62EiBed6eJ+sArWsSwXsZGhtUDcN2naJrl0WnorWwt8gksLbLlv0fb/SRWXPDu89nHcw2kDUKnltC9i6RlPVBXhVSqGZTFFPZqibJn1/lM5NLACq9IBHhCBeIhxldc6r9wtynchg9rAi1gX0HtsTZA1OHj1zgSmjjVLpgBnuh+KwljY3siVqQUphY2MG7z3vz/dj2/UaISB6/1RVT/6utvpHXvKSl7SJnxK/krqPrxiR2/Hjx9XJkyeJmfHgw499b/T9X6ubWkVFwRilam1IZOcqtfiJdm2Fck3pquYVYL7gzvXQ2qy0nPnhHm6mfPqs+nmOfT0VadDoJr2U5DyPLLkNHq80x21v+Z7KJpzDoSAgyY9jtnkQN7z0Nlw4fxpnnz+F/cUcihZQ2qKqGxglwGZQBAqyRSGILN57gjGcuCkRLvErMjHLGJt+mgOzR98twcEl0paAuWCC6+X3rK0wmU7A0QvISwqp/UHXduVz8s6XNXG2P6zrSj5THwotPv+MGD20qZKoDuWa5q5GCgDDuwjxTZTrPGoYyop8XPTl9TAwuga5qOTVer4OQ+eYOk8WDm62dBw0PPnneGitMJk2yX+RAQUyldUVg13Xx7q213fL5d+hVr320Uef/ps33XTdI8nP5SumeHzFFI7bb7+d7r777vDww4/9MQ7xL1dNQ9baoDRprdMDxwGkTALeAoxJ1ntRQDKMNBvDDJv/W8aAMWkpF418k6iEj+Qbj0fKz7xyHd904wIyPrUywDZwO+JoBFJFC8McxSNUq8KliCkzhZTFZLKNqp6iamY4/ewTWO7vIgSHvZ35wDtpGjSTDdhKiF0cIzwNXVOIsWAQxkpH0yXA0xgLBEbvZAyxWgDYEBgqPUQxMDwzjK1w6NBhdF2HdtkiRgIHlgKRRgplZOwJAFzXwiqNylhUdY3eWMznewnniQjBoesYNQgqdRhaK1Da+njnyiFQPstk4Dwu2KIzGnCMbBvgvfycfA3ydTLGFLf4PL6krU3BwfLYWsah0c/L1owg2Sh1XY8I+YwBIqOVDi5EZY2xWn9X1+2/5ouff+KvveyWG38um0J9JYwuXxaFY2Shf9HXiRMn8I53vEPdeeed/sHPPPK6djG/Z/vA9qa2OmildBqHEYOg8EQi+lKJ7JQPFS76Cyp7e2uFPr0OjI27Ca2TUjTNMDHm1eKAh4zxjPXCkwtLvmEHPcV41FFAsQnmsqHIa1prdMJmOK0ykUYvgtEKR664BhvTKV489RTOnX4RvV9iOd9Fu9yHtQab20fQTLfQTKbCIE3RCAwg+AiTxHTRB7jeCbeBNGpbI+qIxXIJRAFaOWNAUIm3Iu+573tUdYPJdAZtrIxFoPR3GFVdwdgKotgl7JOwRdtlm7odUz7/ED0MhAIfgoe1VRmR5Of5VAiy2jdzVtPnPUKgOYhJ8zrjlRFTUxTLGJVjJ2IY7odMBIyRyvfM/18MjdTQpQKJi0Ojw0U6XaMVKDIiVbCWlTGKnQvcKP3q3rX/52OPPnYCwA8nLtKXffGg38NiQQDUiRMn+Dez1z53bnHDC88++xNVY7+manRUSqsYI6rKyixLBFPZpMZkKKMEz0iis3wh8ypSJW+JfMLmU2dgfppyCoXgBsJXKQaqdBm5GInbVSwq0qH4yPdTabMh30+4AfJ9xRAn+JCMhCmtieNq4NJofPLeF0tApNfdLvZw7vRz2Dn3AnbPncZi/wJc26YVa43Z1jaqZgP1dApjG3B6CKyyMFUlAjYfBDTWCn3nZDRQCfBMxdcHj3o6ha2sbDq0LiistRWMVoghv04H5myobOF8B0ZEv+xSsalQVXXiyTBsVRfLAFs3sFWFppkKr0QLdiXK3GH84vT+SzZuJtZFRkhAbLl2qThIt+WS5F/W77k79c7L9i15tA5r9PxnYsGuLh5phk5TQOBQfFvTvwiHJwT0vcNisfTeORN8cMroH9ne3v7b11577dNf7l4k9HvWYRCYkopxZ2fnlt3d3at926KqppWum73p1Gql1Gbf9w86pUx7fvcHOcY/WjV10EbpLCjLMnet5UL74JMDtxoxG5P2IpGwckuagcHxynRYx5qRt4VfGUEutf+X05AvQufzz8ysU7kJA7JTVyk+oEQq0+VnZNZpMQUeSdQzmDhY+CXyku/QL/Zx+oVncPr5Z7HYu4B+Phd+BwjaVLDNBNPNbTTNFMxJLEcyRuQCG2OEj1Hwi8kEXdeVzismRqhskRKW4sVmQEKteXhI0kZI1tcM57o0JgrJS1EGWTWUsbLpsQYhAsZKlzKdbWA6naUCi1ELKdc2gldWq6XIpsKRH/LVa5i3PDwaHxPtLsaRs5qseEOyA8jXZ9yZjrGp8aZlDHqP8bN8qLRth67r4JyPMUaFSOAQPwpjvu/222/5cMb2vhwJY7/bhYPSZiQys33iiSfu8B5/2JD6U0TxKlKKtDFWKWpBmozWVVWbx70P1XI5f7kC2FgLUoYK83N0MUBpZh+1vXkV2ned3PAJxMpA51hnkf/seHSRVlTwjBBCQdzHPzsXmfEadszZWAfRMls0F458GqnS9g7rX6Fwr8Y4ZnZj/lnGmCQqC2IqjIjlfBcvPvcMzp5+Hu3eeYSuhfMBylhxKdcKVS2dh7UN6rqW1j4VNiFqGSCFVue1azb8oZFhstEmsWt9KS6KxqewyPHlOizhfT9I8FP31jQTmHqKqq4xnW0A2sBWNSbNBM10VgyGUHJhRJXMyTBpdbzU0MkOkUN2S9MXg9bC2So4lnBo0miphCHKkdP75pGoT62sdS8FpuZDRdbIPCiE+z4VIIO2XSYwVsEH5uV8CYRIAJ+ydf13b7r5pf9fIpp/ORYP+t3sMlLbxU888dxL5jvn/2do/U3G2qurykKBoKuUup5WXdZoTCc1tBatAIEpRobSVbkQY91IjBGeI/ToApd1YN8nqfnQVeS/MyZqrV98IYJRurG4sBLHY0vOHclFaVjPDaAcpxGKsk6CY3nt8p6oGAePx5z8fTPhaOhGhsJR1zVIaTjvUiZKAAeP+d4ezp95EWeeewKhb+V7ZAvBRC5jMtCmga1M4V2EBIzWdYPImTSn4ZzLTDlOnLnyEJNSUIlYwYlshySXJwJClGsQvWxpXN4ype+trYXSNerJDAcPH8ZktonpZIZmMi0jA3jYbAGqfKYqAcfjwlBwh7RAGcbV4pCIyGO2aCybrrwlU1qBQyyiwnz/gDmJ9IZ7YHy9kLZXGVzPh0O+jrn7aLtOPjCl4bwAq91iGcGsumUXmPHj0+1D/8uNN17x3Jcb7mF+FwqGwHhEgZn1I4889sfmuzt/1dTVa4y18DHEEAN0VVPGALTWrI0CYqRl20atiYzR0lQwoJVJas5QPC5CCIkohTVCTo5IVCMpd1h52MdA5biVHMDK4abMI8lFFbgAaWqlY1k5kdTFJ1RmJBIRIsURr4PLCbv+Mwa0Xw00VAgtmvODZRU2tw/CmAocPRbzHQTnMN/fg3ddYox7+OAQgke7TJ2CNvKAx4jZbBMbG5sIpOBchNKGtNIgKMqGQqC05u09+hjQ9V30XReBoKWgg4zRWC7n6LqlXDujoU0Fnbqfje2DmEw3oJRFM51hMt3AZLoBmwyTwUmMplXpMggZIV7FF8bXkpNxkNarquRM7qPRZyoD1epYkVevSisBa8umZug0s4bFJHZq7kyMGWjpIZk1Z6yrjLApN0cRoBWgCTCbU+U6F/veKQX86eX+ueuefPK5/5GIHshxob/vO46xqOeBB55+OeL8exn4ztnGrPbBR2MNNBEZrUkbA2ssgCz4IrHV51AqujYqJZhR4RSM5dykBgJQNtbF2kOelaVa6ySRxypluO/LBkZufFXcq8aFYbyutdasMEpjEnatz72rPA1e4QeM8RdFapCWr9HVc1c0Hlu00cJTSTd18AObVcarJfZ3L2B35xzOPH8Ki/1dKEgyXO8DSNMAOgLwzqFrO8BHGFuhrhso0o50tU+sdpTSvW2sNbZSDOz7vnsehCcj/MN7e/u3usXiPTG4CYO5ri3ZysBY2UAwxPbQ1jV0JR3GVceuw9b2IRHIJaGd1ibBJKpwLrS1ACNhTjKqgGhlBTseDWOMQInCxMooKa+FC66xvlaNASubmPxZZo1Rpr8bbeC8L8Vp3IGK8LArTNmxyVPG3CQPZ3hNBELfB3S9S7p+rfpuef/2",
        "oe33XnnllZ++99579d133x1+X3YcazJ3es97/sRdCu6vV9ONO5x3YEKsm0YZNT51pXVsl63EDOaTnVj24iDAM/rg4HqHpmmKLiRffJm6Ra4uNlvSzmsl/hghxrK7zwSjcaeQtQ0xJopxYUHyRUzQ8fgiWha5+fLrHnu45PeX0f6MXdCI2DRutUMMF41O+bUp1SSz36E7kkIj3qC5D8/6FlIaVT3F5gGNKEA0sJiLrYAiUAxFuCeprgxYDQ4Gzvfol0ss9uZQpDGZTH6+rsw/QEPnrTmqPXnyqt6PtT//Ld/y3j0A+Gd/73+9B6QmiBxsZZQxFraysEaDFIPJYnPzIExdw9Q1Dhy+CpsHDqJuptCkEklPgOuQPxxQWXMKdpIo5EmEuF6gx78o5ekqyuzgobgkKlf6+7krGXCtLMHnOHxvMxqLQvDFe2W1o+EVVrEafX/CwBS21kIr2a7o1KX0ziNygK00AYS+d4G0fv0Lz51+//PPP/8dV1111WNfDmOL+R0qGiCi+Pjjj9/42c9+/n9u6upPzmazmQ8uWKuVtUZlwE9OeE4tnKg7cxRAWYFFhiIgJINga01q2f3Az1AihxcyWLL352S4Gzw8hhuBaCAAjTkX5SRDkrwrLlyBjKPQyuovndRhQO4zOLgOxA2FJv8/PeAbilZIY7nrGP937k7GY8oY4wkhIo6KGVPefigwi5nPwUNHpSARsJzvwfsedTK+kaIaQJGhUnuv6gpcMVzvue/Z7s/b5pEP49fuOXlPP77md911lwaAH/v73/9HlI9/XhvFqpmQqTTZqhKMQisorVHZCZrZJjY2D6CebmC6uYW6ngAQvGPAeEhIZnl0A6BYyGYxiXCYEmN0Taw2jIoqKZHzKl7A80uNNZkyLqpp4Xkk7ilIMTQRVFRgBCBxWMYd5HijM96oUCYaqZCM2bis60v3ahS0lu2gDwFMmY/CBETdhz42k+aN589c+AfPPfrcf0dEL/5eF4/f1sJx7733Frnwr3/6wW/cuzD/67PZ5htJE3x0gRRpDijuUFqLVV1ejWWthFarGIBOakqlxSdDZXxuLEYaKVd9cmoaz2OcTpjsp0mES2AR0gEIsYdWtiP5hiiMyzQq5GkoGXQX8GsVJ1kdlfL3zobA4xXelxoix2NSXj+PW/MxYDr++fJPJAcugwMHDqEyBufPvoizZ56H73spfM4BihFZDJY1DJgDsmSfY48Ywtuuf5N67b133fspABpAOH/+vHrf+97nfuyHv/81sXX/h9b6aODA1lpl6wpV3UCZCqaysFWN2XQTWwcOYWP7AKpmAqUrWedGCdbWCRwftqbDg+1WBIgJl6BVIHqVVi5cjsgjLsUlrse421v/76xr4kTuilE62UE+QBddO16LlCi4iVLJKCiuYFU62SUWTY3SEIwP8EahQq0QOFitv2Gv2/tbzPyXiGj/9zK0Sv12Fo277747fO6ppw498JmHfoAY/2I223gjg6NWxABr53qApGiIo5SHUpxMdRSqyoDA5cGW6k+jEUFO58gxScSFD6GNgrEaTDKH5g1EaReJSvL6pU7r8UUei7TWb6w8MuS/75xLhWJA6oe/g0t0DMPvyXx7cVt7qa+xziKvjMUTNF6E6q+CrkOEo05djTEWk8kUBw4fxebWISDFL+TNBmkNRlrFKp0AUCAiRqPVlc77d959993h6AMPRAB43/ve537sbx+/itv49+ravgwGwTaWoBW0tZhsbOLgkaM4ds1LcP2NN+Oa61+GA4euQFVPYW0DrS3AJI5gfHGnFkcdVUgHwqBn4RUMYqWLiBEcA7x3YoI86g5Wi7hewafWC0EuVALEi3taMWz2fgWbWldFj79nZhuv3wdjcFZwt0pW9c6nDrngIsrHGJnjdz/2hSf+F2a2J0+eVL9XWbv02zSeKCKKj3zukZv6GH5IafVNRARjbVRaKWs0qtqiXXZQOp/sIcmjCV3XF7xCxEvZVVwXkDKGWDw+B32JSopJk0BBD460ApCVmyVhaVnBmlereWW7XiTGFzV3SPniD4YxLvmQVitFZTz+jLua1bEolO5m3MGMb7h82oX0XsY8kwLW5cwTECIn05nRa9RGQzEVXw8C0LsO7XKO/b1dnD/7AvZ3duCDEx1L2xaTYu96iXhgRrvsYuyj6vvweVU13/jf/5Xve/Suu+7V737Tk03Hix+ZTKo/TpZiU1dKGQNTVzhw6CgOHb4SpppitrGFyXRjpDpO68zRbUgUSz5uBg/z5xpGZL6LMQ1aYfau/Err4KZpVsD0MRs3RHFaG3Mz1lfpWQpAioC4em3H1228rct/JkZhE4uyGWsq3VUqfOa39L0vlHYQYbno0C97ji5w01T9ZGP23Vdfe/W/+r0aWdRvV9F46P6H3uBC+Bd1Zb8JQFDWsDZaURpJrDXQhorPREaX27YthKgQXBJXaRirQRQTRdsjIocRDQpXOYGT3iQExLC6nRhHIgotXa20iOP5NISAtl311Sz/P980pNZmWhTJ/fppn92+V1e+ca1A4EuYAPOqZuYSXIGhIBLKGJ2A0pVTDgQolTAVIDDD2hpVPcV0to0rr7wWBw4cEmWsNrBNI1sUpYXNmQyeQVExRW5qcwu5/f/1R3/o+KG77j2JeTj/fbZS74GhYKwlUzWYbGxK0ThyJbYOHcHBI0dRT2eIRNDGQmmTPEJiUphw0uUMK+j1TuxLrc/z5zj+TOQAHxlOY5UmPpbRZ6+N8eh36S6OClFvtUsdDpcQw8pGJxc+TkxaRWrlYFkfi8pDOfKByVofYwxMZUlZgxBjs7e7c/zxx595CxHF48dZ/W4XDvNbKBj0/ve/3xCR+8xnHviDDPxwVVe3RrC3VaWVUqSTmMz5HmHuynrTGCHXZHKOuGERhJ7vhYiTxElaa3BaU+UHLwQebSioqFZhCHBjUGrIPuXIYLXagg4nFJJnhC830BjLiCHCmCHceaAdx4tEcuX7J+Pb8fe61I2Zb6513UNZE6eNwHoHs85eXBfajdmzCtktS8vokgx0oBSiVSC6ChGMvZ0L8rONEjW4CUIU87JNMKQpuMgAfQe3/sC5v/nSC7amb7WVVrayrE1FpGto00BXE5Ay8IFhGbA6bcZkLTIqenHoCJnS6BdKhOXgxhXFXHhthBNMzBYfjNIFJAcyFBuD1c+4fI8QLglwXvKaMq806koNhUqn95fvO3AWvq1aNaxgHuODZq3bzHyPrusREKC1BFzVjVFd1watzW3tcvG/P/PMM3ddew2e4RO/u52H/q8tGidPnlTf9V3f5X/tU5/9I0rh/c1k8jJWCFVVmRADhUy5zvECQfCIzL8QgxwDW5tRG4/RiSofvtEGJlnSpWTz5E+R2sBkV5/jEjMjMLPBilaSsAIajk8fiRdw5eQZP5QxtbGiydBlXceRk4CJB55YKmYyYuGimyGfXJcqIusnkDiSJdu6kTArC+l0XgGOKOjjOTszFwemqWygxF4AKddV7nqlFIwVJ7C+6xIgKcAkJbEdUUqRi4G8dyDCy0mrVzazqbF1zbZpaLKxjclsC9VshtnGNmYb22hm0+Qyrsq9QAlzIvBFD08IUTYfXD7ZZPlz8UPMKVkuxgRgchz5p6QTKQ7kv3G3ksWB485l7Cm72tEMPizymZOA4qCRL8eYViB+rAwMDOes3E2yiGwWlZ3M1lmvIvTT0AmQzbYB0pURhRg4BH+NW/ZP/cMrj3789ttvVydPnuQv244jgzHijfGFP8GBf0gbfYVnH2fTmY4JxBLvBC57bsn9kFNFLmJaZ0EiBjKOQAoARRCEUUcQiXfwAR5SJKKthgpOo1mSGSHRgcvDAoBJkOpLtYXjmyafIGF0Cgn4qldONOawEliUx5ncUmaVZda3FBFeoiOPtQzrSD4DMEbBpYT5TLemUfcyTqTPYrNVvwkACGAWPMAFN6yDk8nw8DAQoCs0000cOHwUwTv03RLkGIo1QmQ4aARKGBMiGIGYOJp6gmoyVfVkRgePXomNrYNQusJscxNVVcFWFWy6Vpx4JQy10rHF0YMYkf99kKlfSkh2Mb08jScj/owEQbLwP/JBMLruQVrF0fXHyMErjxk8rGdH3Z7Wg0+LXIN8D8SySs8OZ/kQy3onTiviHAwewJKiB1oxe2J2pWBkkqDSBMURpBUpbaMm0ovF4j27u8/+i62ta87+buId6r+0aKTWix/93KN/liL9f+qmuYLB0VqrRKEqRBatjUisjeg66qouoJCkitGo09BJLeqL3X7ROPiQ3LsdOtdJEBFzycPILbk4W8UCtsn/symKYPDEGHcd3vuCL4jzlVnpSIaRgFIEQIu+bweXqEuAaeOV6TrqP2xTQrLmC2sEryi+/xxT7ohKXYc8YJEvJqKtz/tS9CSasQBzoItwn7K5MoI/WVthY2MTW9sHoVJbbKyVXBklNoYcPZhYCrGt1WxjW21uH8DBI1fg6BVXYWNrG5tb29jc3EbdTFAlHItycU8chmFUNIKlKEoFZITVrG06LrVKHQoolw1EefDA6V406TPkixTSa73fEFURk5QhK46DWzGfBuii1yaHIA28ItCKbGHcfebxVt4ywY1eV9/3aNsWfe9WsK91b5e6rhUpigrq9U89fv6PAOD7779f5yjKL7eOQzE4fv4zn/8eJv7bVVVPfXDBWKONMkVEZasqAYNUKrasUYW336fgoKqSwqIU0PUevetEq6I0TEoS897DQLwm4YBlJ6lmopLN3A1VTut8aoyVsePZNvMs8kOWBWtjmrAZCZiyq7f8+VVJ+6Xo7OtdTJb9jx/YSxWaIR2OxWyKMPim5tcReWW1d6lZudDhI6/Q0tdvvqHri7KJ0lGMeDY20Szn2N/zYO/hY0CMHhxdympxMFahmkxRT2eYzrawubUNU9VoJlNYWxeWrkqWjFqPAMaLxo6hw1gHrctr/g2Wf+MoinFEBRhfmsmZcKP1vn6Fe5OK70AmvHikXF+/jlnMF7/O4b4cjzVlo0J6xaphPPZqTQiBR07yGqSIjLWxmSjT991fOHXq3IeOHTv0ZKZG/E57mKr/gm5DEVH44sNf/C5b2x80dTUFIWiltU0nFAEJkzDpoc2n7UD4kqBiLh2GcyK0klYuSvsYPVwv60FjRUmazXKBIQ1ePDdQwCSTP1S6mIkZI5e9ezYNzjfaWCaff2+4kVG6opXApRAH4HVUQMY6Fj8ykRkXiEsBYsMGBYOD+ujmjwmxH7gD8UviKFm/kgvnQFAb1oUrlHU1RF/ONjZx6OiVmGxswbHM41qbNBKmda+pMds6gANHjmL70BFUzRTaCMHLVHZltBsf7UoROAS4UfHO72Pdwi+/1vHfv4hdO+pK1pXNWQ07BkzHBdSNOBjjor6yPteDBUKmo6/7eqxzcEreShK3hTBmsaqVIpXxDzXCW/J70Trfl7oQBte9RGJkBUU8nc7etNi98A8ef+TpO5n5QNay/E52H7+pjoOPH1dEFJ945Imv6oP/AaP1RgSCUaSZ1SBZJpWSvpBWSUBwPXxAEi4pxChaDA5BfjhJans5pZMPRYgeYLGK612PmC5yM5mKzVvhNVDBHcYg2rocfZ0ktD5WrGMN4xiDYcwZi+pIXMTWbiDvh5WcXnOQGp9q49FlpYgA0GZIjJffl3EjpIiDsdnQ2JtjvZ0fqPJqxb5w/FmEEKAJog8BECignm7i4OGA5d4+og8ij/cKCgrGiofp9uErcejoMYmkhIRX6+QzkcOgZCQVX9KEYCQwdmB4rvNc1slX42tzqfe3XnDGLNKx18p655XJZQoXmzKV7xECYopEGBfcMXB+qQ4o8oB1DNgWLmKkxjIODcZTF/NMVt+TyCTEPIkDU89eBiGK7+794quf+MLjH3n88ad/CMB999xzT/ydYpfq31Snceed8fOff+qa2Pfvb6aTV/QhsLVGCdqPwtjkCNSVTaYpqW1TKM5W2T0teCfeEczweX5Mp3u2rBeREResI1d+m6IJ5ftloIkLsu5GKtIx",
        "1jA+yUIQezyt9EVo/fqpNzygqoxX2UJulXGqV7Ym61hKXGN55hsjB0GPvVBLW5vWijGtFounxwobcfWBElcrMeQJ42Iy2lqsdDxZrg5ODmOAVuLVGpyXDjB4RC/Wgc1kE5tbhzDbPozNA4fQNBMobct4lz8DHmMyiCPRmSqhWOtF9SK8JuEwYxHgeudwqRyU8Wcy5k1cxP+4xJ9fKUqjkWMM6I4LzSpmNHBnMp9m/OeGMTXTDwbOSQaFx69THN0ifBy/z+TYlmI2YwyIAEViJqUmyuib22X7DXu785cfP/7/emw6nb6YbAjpvvvu+20rIL8hc/T48ePq9ttvJwC45aW3/PDm5uafI2s8aW1sHkW8L85bADCZTFBVJpnxhJFcmUtb2vcduq4dqNvepaxRSsE8fXplwpyrqjqNELp4UqrE7cjr16xodUnOPj5dV6IPUqusUgc0OHJxuqB6ZR23WulVkbyPb4ism1iNIQwXdSkrK1cMKzZjNcBA37vk8o2C3WQwOLNTi9eoNqXj0UqUpCvCqhF7drwxyh6s2TM1Jks85z1C+lwiyyi0c/48nn/6CXSLXXTLOfq+w9aBw9g4cBi2mWH74BFsbGyMPt+ByZvb9RU2ZhqHjLUrLM9x51G0KERgEBTJiczgFWbuuGgM5kqmFBpcYoy8FKluzLNZlyHkEO11d6/1sWhQzpo1tikuqX9ZAeAJUNAJKOUVglkeIbOFpFg1DKOz9z6ZMQNOzJei1ob7tpejIIYHwfqvveTlN3wAYPx2SvJ/w1ElRxJ86hO/+l0R+O8630dDrNH3sLOpvAFjwBRBESVXIkZVNl/e+YInyOchO+zKCoDa9S1818OHgJDwBuekiAjTFPDBQ9sKpqoyhzOhV6p4GuR09S9ZMDIBaORTmseEvGEQ9alDCBjdhFwePGaGj/4SwUwY4TnjkyUWN7PxCSlARnJ86lqEKLhQ9jZVpJJb2NBhKAGHylpZK9npZwITJ+5DPvWD9zDpz2DEYiWdOR9xhfxGo7kbUcGHCG0NqDLQfgLuOrCK2Dp0BQ4cvQLex5JElwFEoiijaCpGY8nAAEiL3oNDkOs1BOgKdTyiGB8TA2QSPoQISgTAmMypxx2l3GNYwZ7G319WwsN1C2uEuUvpTLIcYP0QGR8El9I0jU2kxsVkXQ+TO8hIDKNsibkUK8UqRWQKPtJ1XlbWKTpDKYXKVoik0LZLEIBpXSkiQnSIfdezVfYVy275Y59/4JE7Dl/5sr9/5AjtMrMGIWa/3992cJSZ1d133x0+e/9nX2WUPlHXVe18QAyRxvLlS63MikQZCiHZ9skefxAGKaXQdkvs7e1h2YrgLV84m7YmAyCZDYfz6YOVIOf1nz0eSfLac+zZmVepK7Z+I5PevOIrcvXkyJUFdGMqcf69L9UmX0r/YoyBgnQu5fTimDKFVjUOY+OedcYorcm387agnKZlpNGjFSCPthUowNuYaVpOFW2wfeAQ6skEpAlHrrgSm9sHMJ3OMJnM0jjIK6SlrCGyVsKdcveVO4sckcmjNcQ69sCRk7kyI3oxw3F9X4BjxEtT0bMlYhkVL3HSr2tJfqNf49d1qfX6Os4yljeMMaTx/Tf+fhl/00oiOYfxLaRcHR65h6kCtsaItFTwQ/ZPPqAAGKVVVVXaIUSl6ACi/xsXzjz6T5/+4tOvIqJAIP6tAqfmNyB58eOPP97MLyy+t6rNjZ3rYmUrlQ/74AMCiUOXZIBWK5WWSMxXkgulkKWSeC0EoOtatN0yzb8BIeYgG6BJAccxhgS4NmXnb4wdJbvjErqFVf3Juix+DG6tnhQe4wzYYTWIi8BEQdelCHrnBoLRGqC38pCPg5kg25/oYnEE5xBBTCueEnmsyHgNLgHkjYlf6z4QOc6wdCEjs+X8PVfBw4EIp7WCseI7OtcKs9k2Dl9xFarJBEppNI1N4xvK5oxIr3zvoZMbLAtyLs06kCkrSVVyXsuDmjJ9SQmWRqOR0CYm8RAuFdIpvYrr0Bogvn4/rK/TB7ZtLBuV8QiYXfO988LqXfO+HR9g4/Vqzgkeb9+kkOmE5w1/p+u6FSW0KGct2rYrZMC+74u0gZPvDIxG1VhYGKjeqI7aGHqHprbf3nbLV37xoS/+reWty39+B93RM3Oxwfht6ThOnDhBRMQ7p3fuiiF826JtGSAy1sLmFR8GZy6xqlsVCsmY0hcwqeuWxSU7Rg/nenHwriyqukLTNJjNZqibujxM1tSo68mKLb5UcL9C5lnfbKzTiAUQpItA0HVvh3EX4ZyDH20r1lH3Auqlh3cs5c+zfuFypPW0TlseH4Q2nuMMJSgZhexVOgt9scZlHfDNN9/qSjEMXiIpimBImqOV3NPxKbe6aQoyrqWbenN7G/VkiiYFVVfpFzAyD+I46tTCaAWsVrgzfd+nvJVVoFfWuDoVLl2yYuu6Tm5ZuqxalVIDTpRP+5gf9GQs7VwZT1YPiVWS2Tr+MfyKFx1IKyQ6Xu081rcsY8GhTgfAmC5QCtmoaK938esbHGsNilM0hLKuFEHsGc1IOU5QGqhqq5rZhFipUNfVzS50P2IeND/6zCPPXJd8gNVvS8eRAZT7P3r/DTHGv1o1deX7no3WZKxJFmyp9YTMzJGlnczReXKyOHjfI6Z2yjmXbihKBYWhKBm3podLKYOYgpHzB22sLeNJPgHyqbUeSbB+cUu4cHL3yp9RruBjnkX2/RhHNYI5JcGtdzhRXLWSLHwl8IeGNa2MZDnVngv/gsikD2lIQdfaIvqAiLiSDjYegca5puOxZ/DDVKMgIC4P2ZBMlnkTtJLUnn8/j4YhiCBOaYOmnmI63YBWBI6CSxCLWI1gZFVMWCkYQzHOQKdaCfXO78NWKIzdHKk4rJZX/VWh+KJuMb+vYladRG+ZDh68B68xgbNocNzprJPOvlQnUkaLdK0vJZobd3Dr3WYIQeQQxcN2YNTmsMBxd9j3vcRWpJ+dNzachIpEouWy1pSCKb2AYF/BOxAIdV0RM/Ry0UWljOGIP3XmwtkbnnrqhfcS0aP/NVR1c6kRhZntr37kU/8Pa+tX9r2L1lrFgCRwJ89MbSQyz1oLRkTX9aPWXNBzayt4MLq+K6leomgcHtIYOEmsGX1KVNPKFHCNkpwdALRJxjSQG0TlXfzo5hAZ+SBuGzYntDJurJ7cAh/GkVBsTAXPc3HeaKyuHgEoVR7gPOtnzCYnz+efpbNGhyWBDFEespizTNdCkuVmp+IaNcY58s/LRXnFeGZN9ZlZvM4JbybrLwaXsIGIZK1GjAoRjGbaYDrbwP7eDqbawFZVUqlSAozVmoVBTG5jehRhgfIwK6XThkis9LpkDq21hncO3g/eJ4oIPo8sFFfYwIOilhFcKMB3cSFPICrK5kPsHGg8wlzC/WvsJD/uosf42PgeWQ+1vlSHskIOjMNImgVxMYRkFjP4iqzbQ4yBVnF+l/df1xakFFwfUq7v0PkaJYHgiuSQVCCltebWdbGZNG+fXzj3T8+dOvcniehJ/iAbupP8f9WocvLkSUVE8TO/8pl3Q9GfavuO1SgL03sP349TzThlZ8SSeOZ8j971cK4r5rCSYmbLqpPSStN5BxBLepfRYITRSSWtYI50zAi0tIByYbNFYI50FIGdTxdi0LMUmvOItJVFcZxAKqGgDmrYjMITVj0zeERZVikuYUhx8yukMUUD3Z6T32lmI1JKnsuCPBfcSutdRoogvJZMJtKJc5GFdjGGlbFtbAiTT8jSBhdPTb0CIK+sNnsH13vZOqRRY77Ylwe+bgSsw8W4wbqlYoxjperYmDlrVGQMKuOLy7YLI5fw0WgWfERMwCDHtG3i7DM7vB8CZGOzxsmRwqlTIHn8ksDn+MAYsBku7lx1XYuAL62Ux59BPlDGxW1dsp/v6zHALZ2eKmZLbSsZOLmDH2NYRJQoD4IxOS9YS+7qF4s5uq4t8RpGa/n9+QJKE6qqoqaplTbKTZr6q8+effFHn3nk7HV0J/njHzxu/os7jpyw9uAnHjy87/b/krXVRozBg8iAOX1QBgwJPMq+nzEGaEOYmCq19nKBZY6X9WFlNSKnJDARIydQiWEqJZ0Ey47ah14UtFpBwyZF52DfRQkTiGkMIFuB08PFow4hbyjGZJ4ShiN4LSjyCgOUIpcwp5UtTV7xZUVl9sc0GkUbG6VYBd8jeBSPkMx41WX8iSnAOI7wl3TyG0kgcy6UopeL5fhGHHt4xDhwTMZkpXiJdWMonYm/aIYe551mpqS1GggR21uHZNOVcBq9dmKvbyjkxIxlnbhKsx4UwsN74NKNFGuEvGYtTudIp6ds2fJ1jGvg5/rIcZET3JfEM77Uli5c4vXjopHxUnaUY4Yq1hcHa2ZLEcPoFBAukgXkAlssCFPX53o3OJmFmOI6bDlk5PCVA89YcbqvYIg5WA4UjK3euT8/83/unTv3lzYPHfr13+zYYtbIYLENi3dZY7+KCdFWlc5ZD9mopKqqlP+AdGoACqLmZDAqLfvnrk9hx8mazfUduq4v8vl8oxidOpFI8JDqmUVKOUGMUSI+V/j8mb/Qj/QIY9xj7MSUrQmLdiS1wcDgn5GBPqV1SkofJPFa6aJdyTcDp43NKhCbT7txW73uObGqii2zf+8QlNDLlU4ELcgWJrBQvzOwl9d5SulClhufoJkQJTqf/pKz+5jBOvbzyD4QKjmHbW5tpe5RjRTEtDIujZmN41k9F+sxoJutFnLRjMnLUzgNcS13d/DwkM9r4NRknghoFW8Yg8VDDAVf7Oy2xuocF4F1/GK9QA7AMq2MouN7b8wfWVk3j/CRvKUDrxr4jBmvgzF29uZIY1QOOk+YkDEK1k6KJWe2CBA/GT1IDJXwRtgq3bYuNpP67S+eOvMvTz97+i4ievg3UzzMuNv42Mc+NuEQ76qbSdVzCFVdKZ3au7xOGtiHspJUWpecUE0midXyylIndLsXY97IRbxW1TWmUzGrlUOEUpRBRFXVqJsamdI+PjnX6cmrlZhGf25IYIsxYpnwGU4eFtpamDx+hZAs6wmALqQqSjiN1mOnrcGrVG4Sn6jDq67o+Uax1pYNwrpn6NinNL8fa2WFzakbAhNCXBWFZbp97lqUWDwXBeXAYhy8JUIIaJqmtLxDV8Jl85UR+dzWK60Sd2bYOq1yETi9dx4J6QbPlTFomz87OXQUOAqpTchnq0a++YEpub8pWS4XoXHR4hjBxImtKpscMVwaOBADkS+W4rcaLRFWgr1WQr4u0cFcFO25VozHBWe8XbtUvuzQVclYwTleMncZ3qNN2J8UBKw4r48d45QyJQRqxdAZUbKFSciXnKwmY5TVj+cYInDHk088+b/f/5GH/gyA/2zkpMnrVwCMFm9yKr5deY+AqGJKmTJKrwE0o9OVGIHFBBeasFymIF2C5G8iuxkNM7tHerhgYNNFdM6DI6OqalS2RvaHjUljnle+45NjHazM551zLsUqJipzJmsSwaRuYxB/SXpcDnket9DZ9Xx8ExDFEZ2aLgKw1lPbVtPnw0pmbY4uyO2wnC6+4AHGqMSTwOj1rf4cICKAoEkX1W9e+4n62ImT+Ipr1tgekVdsEHNBIJIxSyVn9MwHGdzNYnlduSsYsJk4wlfkBpaUPnkvvXcjfgoPxj0jQ+ZLnf7jlj3rl0IqCPJe89YKhVEsnrQqYQBedB6jbce4ixgDkuNOcIzxZSxiXATksBDsZrxdG3dA+c/mzzFjJ0opAcaj5OJkDC+PN/3omo5HOx9jwjbiSreb7TXz6xlW7CEtNgCjNchosA8Sw6C1bvvgja6+PnD7AwD+HID2NxLIrWAcv/SLH353M50eDIhsjKFsK+dDBDFjMmkSJdwnYxdG23l0rkvO5DqJssR5iSlAaYO6nqQqq7CxsQkixmK5LIntg2O3Rt3UqOq6BAoRqWQxh0Jt/lLzbDZTkRbdlQujtRIdCDPUaDWcgTptTAE2x54Q0jHFFduN1UIxmEqtr4fXhVjjNXA+4fIa",
        "GFArDMP84McVfEOKhlZKhHwFYxCbgrE8XXQyfnRqc1nZlTHJx8KTyFaDY1Wvcx5GK9jKlC2NGCOpwl4cfzar3QWtEMzyZ+adR98HkNKYTBqwF4Pp7JiWDXOoqErpIr3HoHoOa4SsoZhmtzkZcfTaWBLTZg5JF8Qj2Ttf1F0MD3lMHczQcY0tGORQtSv30Kqh8bBdy983f/YcI0CDFwzWyGD5Z7Rtu7Jy98EV4F9SBA3qqsayXWCxmKOqOGUHR/F6hYz22tpiDSlFCtBWq3rScLtc3PXrn37w37zqtbd/IHE8Ll04ckvytV/7tVcT6E5jNZS1TMnS2RgDVmLvnltLhiDry7YVUFNTaVWVUlBgifNTRdYKoy3MNLEKOWJKKvlFCr2WwDCVyIXTnq24MskvfdG8uuJWPcY00swcVzw45fTs04UaPDhWzWBWgSsq4OMYcS+mMSmuYVxMBi4Lr+AZ6yfaeKNRbtZizBsKV4UKED0Qtcaj1JjwlRW8MSHzA48lJMFclzoZs8IRyaPdCusyrS1jBLwPZTMkGEuyHES+r6hYIwxj4sXYT++dAL8k6e86HUrWGkybRjZtXSjXJafojcFHP8aVStRFLGQoXjPw8T4kG8VEsVcaEXJaj7+vvCd1kT3BAIbmNTVfZJkw3h6tv2f5+xqAX5FVDNc/DqMpjThBax6y638vxY/Ia2cxgIphICUCgPNO+FHGCnObpZNxrgMhyRM0QTxkWU1mdQh9P9nd23/vpz71qZ8jgi++heuF48SJEwpA1F6/kTXfGjkCyWzYWgtKVYnzyom06E+CQ3CSK5JzPU0SPEEJsUe6hWKnVARaMcQiaTbGwlgJoQkuiGtDzvVM44owGNO4oQgcLmZxDrTjsYJUr3oyjFy78qwbYizdBkZpcEO3cLGAKW9p5NUOBWE982OdIj7uOtadv8aYQx7dQpAM3dQjAAC63pWNS05F7/tB2zBuwZfLtkRI5DY5m0XnYuqcT+xDvfYgDatkIeOZcsIOVPwUrUgKpCr4EFMynCsEJ5J+SCwge4eu67FYyIGTtzez6QztssV0OkNkoFssUVcVrNWls8ivex04zBGLjAijLVQ9rFwzQ1YeWNnm+eChaXVUZB5nyA6YWR47sipVthUYTKNHUoQ8bo2vrRykGI2eq+pZyRBK7yONbmCsrP5Lts4l7htjJMBMgq+TQ1uMMNqgaSbo2gWcdyDS6boEYZfCFge0EHsE56FIgzko1mCjzZ0G1bsA+tkvpag1Dz74IDMz3fcf7ruzsfV0MV/GyntljBa2IMZ+ABqAQt935Y0QSWxfZauSO5GrHxEPLefoRjFG8kzHZFciAhlps1kDEhUZ0s4/kaBihOvdgAd4LwbFoxM4P8R5Vh4clXQJ+i1ApnOFCbmqrxgzHLnkeuafk8cKY8zIH5UKriCjgrrkSDXujlYEZyNlr/w7A9CpU3Dl55k0qgxGMKGAm+NRR15/n25yM+pQ5CHWRrq76AParoU2EU3dpIdxla6f3cfyA5Z/LyQ/00hKjI19SOOltMU+CMlL8JKY6OQKy36BF54/hccffxzz/X288lWvxW233Y4Le/syZsYA5wLq5CZmNBW8YigaiRjIKI5jWaaeHd6JxFuEWY08Xbj4WIQQUNfyvbJPydjjZOwZijXf1oE7M8gZ5ACSgjnG33KnqIr6240OPnmdJh9yPqwcRJzuc5Ouqc8rdSJx3SM1ChqPBTyX1bYc8n1cyobSWuTIEqYskpQDnSQ6g3RtecOYaQzhf3vssadPv/Sl133iUkCpOXnyZLj/w/dfrWJ8qzYGKkYO3qNKhjwFuR8xFFfAnxSuZK1NkmdBboP3RVOQT/18smvRCg/W/iMSU4gRtTaJDKWGdPAUtpSj8ca037FhzoD6RyhlC1ZR1/UA2GUDotxe0iA7X4+PzGtNlZygVjGOMLpQ6qL16nizkOnBUBenqg/FI9/EYeR5Ogj1YpCRcQwgxojBqHkE7OVNRDofUVW2AHsuhETNjsnHg+HbLpkK8QoonIvGeAUcSw5vLJaC+bORv1vJveLExCcmlmwMAU88/Th+8Rd/Hk899QROnz6Nnd09fPSXP4rXvOZ1OHDgSlx/40tx7KorcfDANhSmABsAsmXo+5DoAKtyfWGq0orCeX2NOl7T5qDz3DmssIAvsWa9yEMj0fdlRCTUdTVSvAYw++ShUl/kTzpcd6xFh4ppzzqtYMxgXR1ZBsvMsalx6fSSfWTpdGNIQVhlUyA4CwBREiSVdFTkgguTSX3r8sKF73vuuee+k4gW60CpAYA+7N4M0rdEZjRNQz70K9kW4okRwCOuvtxMtML+y2NCVuw1lS1o+nguLK27goBCIaLvevk7k4mcUil9Xh660QcPvujkvhQpR43iEIwRRe54ZZurvng7oCSIW2tLJuxYCZkLlIjzpGgulkvY1M0UPU4cKPS6gKUCThIRalunbBi/gtNIRgsSI1XBBTdwWnJrrOLKhmE1od0n8+Eh+DoX83JDYXDl6roWzokepa4qtKmL9B6FPMSFeGXLA5fJRYzB5IbjOGBqwCCEiyL3ad92+OwDv45Pf/rXcNPNr8CFC7v4wiOPgkF4/Ikn8cSTT+PAgaP4qq96G155x+1QL3kJDmxtyhoxMvJya4guiOU6kxpA0LgmTBs/gKuRnGpFE7SiXk4jzDiYfKULYE4bnNUiPn7gc9rgehFb9UAd/Fw4ZfSMD5LFYoGQCtvFDu2po2Yqq3uTnrXBVkDBh8EGwhgDVDW0sSAk+r+t4OAT7R9gNmCO1LYt996//fzpvTcAuO/kyZMaQFgpHK6nt9jKbPVdF5vpRMUo5CYf3MgYZxgBBkCSUa3MvQo2tWIcRcQVWbj5GeijYvYbZN2ancOjL61niAFgNQKLhOCU28Js5Jof7nxz54d+bBwkD4NLs/yQ8woMpkK5Co+jBNfBzVVyURKLscyJ404nW/MH5xGAZBqc6MnJDnHIraU0goXk1SpAplCsg3hQrJGVLlUscxREfpDGJ+iybRMBSaFNvhYhBFgrquSaCDC28AbktErmxRiUpn3Xp9zerASO2XtPQNJ0TfOWLEdHdH2PxXKJ+WKJT/zKp/CG174F7/r6P4zbbnsNfu0zD2C+v4/Z7AA4Mp5/7ln8yq98HNZqTJoax44dS3aNtnSecj1XPTykfY9J7+JHCXo6XdOLGbfrIUurXqDxksDkWNmaR6XVLQ4KcM4lQJvXvE9X1dmCnygoq4qMY4iNHDYqFwVhI2F5MAhBxi8UHCZ5laZOWKwopHPtuhY1GKRqlCzcrOGBglIBWpHqOYaqqrZdv/yTn/vc53759ttvd+Ouw3z84x+/ltvwjaQ0+qXj/NATCWErIJZ9fwhDcplJ40YIAY2uhd7a9yClsTGrBZBilvlZaTTNpDA9B/+GDAJKrGNl1bDOBY+IVTRy0worq8d1Qx2XdtvO+WSOHFdUsONNhNDCgRh9Km4RzoXCAWAeAo4GO0EUrkWm9FI6eWxloaDQu36NpckFjRchUkjvh0BBWu2u7UvaXOmm0g039mXI4T5jroOAlpysBwfgLd/k+4sFzp87jwcffAD7+/u4/Y47cMXRKxKwqUurP0b6vYdQzkGyjcGQ95uBu8yZyaHPMRspc/aIEPJW7xyeee4ULuzt4Zprb8SpUy9gc7aNpprh+b0XobUQ0za3t3H6zAs4e/ZFTCYN5vM5dInRyCd7v0K9NkbBe3m/GQsa4i6oiO3GpK4c1rVO/R6TBsen+1iHQiD41FVJBtDFbmAChOoV4hwPa5dLcEMABUrmVap0xNZWSY8VR6NwFItNIvS9g+tjsZlQ5UAVfLHKepp00Dnn0LZL+SwSn8SYPLoMym8FwFhL3gcGqW+qqtk/JKJfG69njeLqlUF3twQBb0gs64a4wixvzzLyrCVQKZqu63uoJcFYqfaZ1lrV1cqHGjkgupFdPg+MN86FJAXzCBtQEBxjdGn78549nxx59TmmNeeZHAjJwpBK5R7+bgZqR2E5hAJsDiSu7Dzm4Vwsrb90LygdQw4T1qTLa5Iqrkon4oNLazlK7WMsTEFmRue6YSzA4JaVT8iML41jK8eENZm1BcdZLBbl70bvsZzP8W//7b/F5x9+GNsHD+Cxxx/Ha1/9Grz+Da+HtXW5n7NXaC7qMeaCrxCDKw+U1gqIY3e0JOfOXqgA+q6XVD2l4UPAk089gYc//zCefPpJXHPttbjvw/8Bp8++iGZaoXMLVFRDKyHlPfnkE9jb2xVWsspdrEddV1BKjTRPQs3nGFLQExXz6oG0py7p97nOUh3wLVUIcNlqIW9YsvHyKqs4FpwkckxExVWXMLNCxEoYYObtBA+QgiNfws0zy9WX7lKvYBtldPFhFPa0akat07aTQxCzKcoyAfm7EQQ/FzDaWAutTDqQZbY01qrAFMH+6LlzZ+8G8GvjtazZO38+aKvZGvmLVSXfiDmhwNoKu2wkIV5h16VCEVwyp9FKgpUKAzKpRmMoOgutjYBz+aFAD0SGYlE2MqN4CQh9HUBmhpYoQ1Vk05RMhFe1ImqFOmUTdyGDhqurLYzWi4NeI/95rSXCMp/iYzNhgnA5opN1IzKSnkYu7x2qqkbwAYu2S6NM2nDk2AMfClCs0jpbcZqVkxeJTSeeTSNJ73p434LyaKeAGDU4ArPZTFZ9WmN/fx8REaeeexYXdnfAinD+wnns7Oygbhq85lWvRjOdQBs9Kk7SihtjUFeykr8wnxfJ/zgFfjCn0UnBm0yUoTBfLDBfzHH+/Hk8/fQzcN0S7/+Rf4APf/g/4tOf/hT293fRTBuAI5zrELVEMDz11JP48Z/4cfzJPxHxmle9TrAEqwu+lJWjVWUTSzkxTHXaBPKqZuliFziJcRyUwXmkDQmL4tLNrLvLZRB4PLaUEdkNrl4r9HwlBZQgn2nf9anzTAaryfrPR4ksjSGA0sFR2Qq969H3/Yq7mveyJFCkYK1cA5fwRV2J+DIkhjPS58csSvTeiZUnEcFH2VLGFPTNaVMGRJAG4BkUwh9/6DNf/JdEVERwhnvnRM4LEDFZkwoHZQPdkFporLHqkjrUMzgbxQCIwYNYw3mXqnDmgSSvUB/BsYeORnANADGZ5eakL60o8TcEYPLeIdII0EKVVLghuawLYt91XQoQ0qVkZP5B2dqsiLkMQgzou05GlfR7eSQaE4mstei6rpDciggsmceGGGETqUyIYSTCvr4rtgBStLiY1/gkQMqM1yKIYkJgB8XDSVNVFZp0gwrjT4plCff2ojBWirC3t8D5C+dR1TU+8pGP4PEnHsezzz+HCOCZZ09Ba40bbnwpnn3+eRw6fATXXnMMk0kDa0x6cJBWn1r8Pp3EWVTBJu2NGORQdqI3JoVTy/UP0AhRAHWRw3vMdy7AaoWHHv4cHnn0YRw+cgSzjY3ETE4aE6UROGK+WODzX3gIP/uzP41JPcNNN92Mra1pCv42aJqmFPAs6IoIsKa6ZDI9XcrXdMUpzqy4l8n1Niugah4fXZH/6xUg8lIZK+XvgtGoBkh4jEseJDTa4FAeE7QGQRfKeQjiPn8pt3QiAilO2bU8snBIdITU2efRu2jN2gAffAFTQw/E9HkWw28Caq0VYuCqqq5r/fzPgPCXk18PGYaecuQqO0sv5nPULPM/1dLme89Fum2tFTOXGLFYzBMYlN2xBaRhFRMI6dH3LnH4hwuBIJ6lXd8W3wXhVwyhIsLrkYezdz0QAoyRlSarIfc1Z4+sg1rDWjSUDy/Pprldzf6bYkMX4UOAYgVrLEJqCY0x6EfcEWNUUYAG74uUP8aIeAkHdWas4A3G6iErhTLHIOlukFl8q99nzFDMG58s8Mos2cFEB9jf38epU6fwkY99DJ/5zGews7OLxbLF0SuOor+wi416grvu/k7M9/dx5vSLOHb1VeU9yc8NhZfQ9g7O9WjqCpPJZMXBXTZDhDq5sudVIGj496qy2N7aFnJXBI4cOSIPu6Ki3iVIUc0+J67v",
        "8OY/8BZ827f+UVxxxRWwlcVkMk2jKq2s4gVDCAlQ71ec1ccM2VV9z2BtKNk+vmiZsoAxk7Py+Os9lQXBgH/QKm+iUnDeYblcrggeAaDjDjavTkOAsVYO6GTsLYTP1DkriR3J97hzbtRt8wioV4UqkI17YsIyQgjicp/T/2KWNHj0fZfoBwnoT/e6ANqZrczZroeVUnDevfOhBx+/kYieYGZljFVXkEJDSiF6j3bZA4pQNw2884IQJ9yjULOT/f5iucTGbAZjLEIC/Zz3UEmtODg1e3RdnwRtsupyhSglRcnl6s9SMEIM0JGTHJhHKyUB3dq2TcQfke3rRIgZP7QDs7DklwPg8sGWLoBjsc9zzsH1rmwQJpNJ+X2VeA4SPkUIyaItn2DOOcznixFGEAvNWaetQCYAjYvBuBMahyePx8J8E3Zdjy7n5yYmog9C4Y4hFk1OjIynn3waXSc0b6UM6nqKw4evwMte+jIcOnQEi0WLppmgaeoVTUSIAZpV8USVAitFo+t7ECQDRghWgrd4lwDuSsZcUoy6tlBqCmM0Dh8+AiLC0aOH0SdjmRB98gTllC0TANI4cuQK3HTTy1FXNQhyDWQMGYRiuUsLCIVoWHxH8vVPM2gutFn7kun1ubMsZC1tVp3W4YtWxXtXCuuYqAfodO1kHa5JpwiNUFzbRA08xHciY2JKJRxDDLrzKNV13UUBU8F7xDVuRzb01mlUD0nlnfVKIdt3RsEPnetl3ANkTPYOxlSF96FGZDLvApzv4Lwnaww5526Y75x9DYAnTp48SSb62JAhBe854xIZYMmGNUor+CD29Ayg6zsheGVTXo5lWyDzp17RbjRNk7JSkkza9aJfSSeCDxFW6aKARQhwIUL5CEINa6uS4m1tLByNrFWwabWWKqMAj9aUTuNSKV8hyY/btoWxBpUVK8QQAgIGT9L5fA5rTXmYpeBI95IdwsbW+CHhPBmUHd9o4/Cg8WoQAOqqKm5g+XPMeI5ON/T+/n6Rjgv2IgK2jJEoTehdC6WA6667HrfddjueefY5aG0xnTVQpFBXDSYpRvPM6bMwSlbX1sr36vseKmWvcNqmee9x4cIFLJdLKf5K2MNGa/RwUM4BMZsge5ASr1hjRJofwXjZTTfh45/4BNp2CU1UHO+XXZvwFCtjTvDwUHj+uedx5OiV2NralkLe2GTqnEV4sq2pq0q6uFEivErXt01O4WNV6fhLhH+D96z3vpCmxuv3nOC33q3mvyd+L7aYC1XWwnsFoxNJbmw1SAqBfcHaxiA4pZiEMWjrnEPf98nwuytO8OsanvH3z/4mccR1ki1PU9a1bbtE1/WYTGbSASZftxDiqKsFFCnSxqCydtp37uUAcPToUTLB9w5Rs7ZacJysbeAonH7vQcqIM5V3YpSa0WIjM7Dv88oxFLvA5XJZ7NaMsQjJxyLP+ZJeH+TkAkCJX5E/POYgpLBUfGT15UtCWtNMysYjo8VKEUKmYcfMsxDuxFgSb4zB3v4+XN+DlJwmbTtciJL9kYpBXddFo6CUHfEwVAm7Hus/MtelFAYCgo8JcNYrIK6suFFs6fLv55uFeVV1KW22h/cMUlK8VDLGIUWYzWbY2dlFu3Q4ePAg+q6HthbWmtSxKTz91FP4qf/7/0bvPN70htfAe1+wAqFkR3jnRh6sCn0vLvWTFI9AxOgz3wahOJ61bYsIAeGy1YG1FV71ylfh/lvux/2/ej90ci4Xzk2Ntl0i9hFIJCiCwbXXXo/NDcmlda6H97aoma214hsaAnrXQ+lqlQBYEu70RUbW6/GZ2d1uzJMZCxPH4sfC51C6dGIDwU7iCaILhWmdiC7JrU6luJBQ0uYyn0YyUgJssBfJGvJ9Np1O4X3AYj6XhIHs3ZGzaVOin2xWhZuR41XlEORkeTgZEdWSIXjiGXnn5Vc+1NIWlTnGuqoURTUDgHecfgebNoSuAtgoeQAot2EYgKEARlWZtB3w5eFTiuQGQ8TGxoYAja6D9wF1La105Cgq2rQtGaPYMflw9l0H4y2M1oUpFyMXxFxo7BF1XWPkwlb22oUCzCz6DEqJXsknwloL0qaEAZ87fw77+3NYY1BVFULw6Pu2kLVW9CNGo3d90XGMvTqqFBcRYiyvW+uBQLXqaxkKTyPfFGNJdgnHHhHPZLWrSnfS1DV8CNif78v4o/KD7qCUhWLROnSdw5NPPYGPf+Lj2NzaRtsvEIKD1tNUmAM+8clfxmtf+3ocPnJw5OC9Si3nvNpmaX3zqZq1GSrhFK73o9gBjRgc+r5L4kSF2lpsbW7hzW9+C77w6Ocxn+9ja2sT1hjs7e1J99D3UCQP7dVXXo0bX/Iy9L1HXYv1wHLZopk0YI7oejl5TW0KLTyD13njMqbJ01rqW1nLJoazTVYBefxZd8+/VJL9WJg4ljvoiHINsy5E3M01vBtYvVlvwykhoGTJxNV4D+kGbYkkASW6AiusB6NFAKy5yD5U0gbRaMQxVsapupnAJ2mCjNAWwQcsF1L4kfA5aw2il5F82S4bADiJkzATWy20UT1HrgMHUBTDVJ1OTa01FAsTkvSQAxuDR/A5PSqg71uotMEQx62lMEujbEA4sgT8NPUg1MmCoOCxXCwwmQiu0hESiSVdPO8TuJqp0MNpQBg4+W3XCRM1bVmUlhNwuZjDWpkhF8sW586fR9912NiYCdU6elijYFWFqmoKG1ZpmZFVYrSWGy9ZKAbniy1cZEZM/I5S0UfEIx+EZKaVvshDtHAu0g3jElCYTxvvPdq2LcAjRwbSii+/LrCQ63zw+OSvfBIf/egvIzJje3sTah8ILB0Ph4i6blA3Exw7dgxWW9nohCFHVisFozR8jLC2hnM9uq5LilUBx7NJdWZ2Ojcwi02WnycRVnAezge84pZb8Y3f8G78zM/+NJbLBSbTKYyx6PoOy8UCvQ94yQ034mvvfBeOJkxEWMIazaRCXRsQUkeohAEtorC4MvePSVRj1/BsuFO6oSgMV+8c2q4rcgGjTVnPKy34gWeRpYPk++qsTtamjOkKkuFb4jS1HtEYkMy4NWxlS1fZLaSzC6Oo0AwU5/uiT+NKDCEtGmSJIOAqrwDAhRqfOvCc02usvM6+d7CWUBmLpmqwv78P13tYK+TBkEbjwAwOAYEIHJA6EXcTMzdE1BkNtQ8mZxSBc75G1HBdB0qnqgCKPWpVw1ZWEN++Q2TAaBk55vtz8ZGMUX5gjMLozpU8azJCGGIhAXD0QGBEeHSp2CQoF1rbQcsx2oKs2O2BoZKPQkwXz/UBLsgY0ndLhBCxXHZpTbkDW1WomwZfePwxfOKTH8VkVuOWW27BDdfeiMMHrxD3ckWoa1sIMtnxOyP/DEI38obIc/BqJORAyMkjzNjPI381TVNu9NzNWWvQtl1SoCKxbPtSTHJByTyK/HPbVjgCzgvzcNkuUNUVlFZwfQdShK5b4OqrrsErXvEKbG5toEqYFGIoWpmYcmiU0vAuAFGAWWMHP9JCz0/+l5wYsspQCdJGWqNXRqE2Bl/3h74OlW3wcz/3szh95kWE4GG1xVVXXIWbX/oKfMu3fhtuf8UrQARMpg2auk5YiTB8xbKSJK+YhACWNwbjz2GMSa0aNwuwq5RwHoxS4rCeSYFKw7MvhaEYcLuAAvKl+46IYJQCtEFMym8QFaOgznlZvWuDxXKJZlqBGVgsl2mDgsKaJgzckLGmK+MoMRUDwWUGFrc2SXy5NirHJAnI8QumMqjqphSnPPY756ESnmeMxWwySVIQhvNBDhCOLCN79dovfO4LLwHwkAmunRs96UJkGKu5qitqu66Ab77yokxNvAyT5tMMmo1BSiIJi/E+SPZDAnTKyjNdwHFb3rXLBE7Whe7MSmEymZTZUR4yhaquy9w93mR0XTcKLQpYtkuhSROEvLRzHh/75U/icw88iEkzwZve/BaEEPAf/tMv4PkXnwOI8eFf+iiuvOIqvONtd+IVt90GqxW2tzYEe7A1JtNJ4l6EorfJhUBazYFBODb9yRsA8JgiLgBVXrXlz6OsJJUaNlJlI5AZuxpNCukZZ5OGENB2HcDAG97wBuzs7uHzn38Ek2YiRSN4BC/pdM10gttecRuOXXU1jArQRmz1dNK5GKXARsO7wfAmBI9lG0AaKRfWpPUkpZZYJ4m7SlGMEdZW5drldWdg4G1vexuuPnYMn/3sZ3H69Bns7e3gJTe+BG9981fjwPZ26TCqJJJkTlGjoMQp8WXMHAvPstfLuuJ1PHJobWQDFROGp4coCZN4ImOGbtY+FcUsuGBRYS2GgZnR1A363qFdCugOENp0fwZPwzYqdbPWVmDuAR4KRgZi8/atbH2qemXD5n2Aqob3SSvGxjSyZJQRUiccqu9kuRFDLPdwTFaaOoOvCgUyIB8VgzmGcMP+/v7rATxkuj7ss3ZLpRV6TkYfieZaNVUCM6UF986hV6pY5QvY6aAUo2lm8qCHgLqZQRsjM2dCvutmgq5rR6HNDO87BB+wsbEBpczgom4MlJXZuSScJ6Q/jGTvspEJqYXTRcmrtcJi6dP6qcMHPvABfORjv4y+60Gk8MCDD+D8hbMpz1bhimPH8NVv+xqcP3cO//oDH8DbXngeb3/b2zD1DYy16F0P3evBdDdRgvNcmk+2zDKt0ymZC0LWeAwKS8Ei8mki0ZiJsGYMurYr1PhBNJXWf6kY5VjEzBmYzWZoJhO43sFYgxtuuB7PP/8CqqqCUoxTzz2HGDw2phu49dbbcdstt0nnQHIdctvNzHDeFyKd9wF7+7vo+iViwpkAJY7sSe/jWdaxVVWjUtWINxFAJOA4J+JclcC8V9/xStx2823JBhFitOz7Qnt2fQ+jNTxkpQhk4VzG32Qczp2eFAt5gJfL5YquSFimVRo1QzFfCuxBTlLpkEbQdYHbmGyV8YQubUSqbCUxWpu3bYs+ee7mwyGbBM3n0lE3kyq951js/rx3hU067paG3NgqrY7DMEYpKr6jmRQ3lu4bI+87b3CMMfBJGwYevHr39vYKzT03DNpoxBDR9S75l8SoldGK6KWijm3Cbufc3ASFCCkc1loEHnJRAZnhKdm0OdcXkDSjwG3bFnu2KsfWpXFEGSPmtMagbVvhYGglLXXvEKKAr6JX5dKGh+QgnpWOPlXgknKuFKzWiCOvjLHd3N7ePj74wf+A++778EA7B2O+2EHT1Nifz3H0yBF8//f/bbzy1a+F1gr/7J/8KP79L/4c3viG1+HqyZUpLKhLJim8oo+JMWIymRSi2HgMyWpdUU6SjHhti5AYrtJd6JHjlDhZSZiygdYE7wegLo8pY3l1zkCx6eT1CeVfLBfY2NzALTffgoOHDuKpp57A8y88j2kzwa233IqvvfNrcc2xqwFm1JMKYEnN6/suaRt6LNsOigjnz5/lF158lqazKepqAtd12D2/g3pSQ1tVFLnWyvUMMaCqK0wmU7Fj8E6ATCPrWUrh4YiA1QE+0a45dZ8SHerT57RMY5Eu9ADpJFDMd/KpXFd1AgF9YbcOAVYD3rGSNJ8wDQRejabMXqBrpsNl7ElrkfVcYSGU+YLBCR9DjbxQXRoDhSsTUqjWpBGuEI+A1nF2bcbQCCjB1VJgdbFLHAvyxmLOcQphHo+zl65Ka3UuFoxUhKGhF0e+RNEn1zuu6wZd8EeZmfTXf+M32or1tyqlrnPOxchRcXEZGcCmEEORNruk2wghwFajMGUfRCGaXIsm0ynqqlrx9ijjDQF7exfgY1rHKl2UqEQaPvj0M5KhA9RqylZa3SJJ7UPyLuXIaNsOMQacP38OP/0zP4Pd3R1UVTLlTfGHdV2j73t8/dd/I971rm/CM08/hxgirrrqCnzkvg9iNp1ga3MTxIAe+Zbm1jj7UuTVbQazss9nvrlLyluik3ddlzqMgdYsf4YKCxWFXq8LfyXnqlbGFhOdbDVotELfe8z35+j6DnXT4MD2QVx97BoopfD5hx+CIo1Xv/I1+IPvfBde9pKXYDKpQCSHQL6x",
        "fGKJ9l2Hvusxn+/j/LmzdP78GRCEpOSdpKoZaxLZCyXjw3mHdtkBBBw4cKgUoxztqZQFxxG3Jq+bNZWM4cz9oHR6kxKV7mB4M5hNm9TVZif7MnIYg+l0ehFlfEiHV7DWoDLChs2+FUqpEiEhEvRuxZdllbbOpRsu93SJmhz8Wrq2w2KxwNmzZ+F8DyBZPuSgJiS8iIA2WR4MbvhmsIEYHVphzXN23Qu3qqok7KTRomIYqYXvIYtvkWToIQXA2mTEJfdhHjWXy2U02qiudU/GJ7/4M2a5XHYbTTPXtULQqsjf8jfwLoARYKxUuq6VNswaC1tbBO9L8pT4lcqbMNZic2sL7XKJbn9fCCkxJgcng3PnTmNv5wIm0ynathXl6MYmiBVidECiFyuV7ATZlZVbbuN0WsP1y2Uy59Vo6gnatsXe3j4effSLWC7mxVu0dzJ2RQwfyjPPPINz53awOT2Aad3gY5/5IB55+GGw73H10Stx/fXXSQcwWmnlB5+IsL+/X4pHxnLyeli4GKrY1GXMY9wKD2I82TMv27Z0MGNDodyS13UNlSTk+Xu0abQxVic6fxqRUjLcq1/9Whw5fBQ33fRybB84kJS1DjEKWt/38mBzav+D85IXIyvx/vTp513fzadNXdNsegCAwmI+T34tyZ8lAnXdiHs5M86ceSHd9DIJyEMgK78IwLshnAtKQylxEM9ZtESArQzabimdh9KwVZXS8ZIqN9G9I0dcOH8B1lrMNjbEh2S5XHFjW3HRYoYm8UcJQfA45dQKGJnXlLmIZEq2GnWbumxNhs1Y3gZm/O2Bzz2IU6eexnx/D6wCzp0/j5e+5GV42UtvxvaBw9jePICFmmM2qwt9fexMlgvkMGrxSmD6ODohB49l/g+xwnKxTPiNFTIeJ3JYZDAC6qpJHXIllqBeZASyqZStEvqQGnyCNebwo928NpPJxFPkRfrDLAxCQY2NNojsZNbmBJwYkwQ4EYhJ3s3JDzOpCXvnYIyVFaSSDzz7DvTOwXUOrm9BURSlsY6gdAPEENAtO/EWsAZ13QBEWM6Xhefve1eotd2ygw8O7XKJum7AtRBXdnd38Usf+SWc37kgD2HfSXvoJd82hoi6meAzn/kU/sn7fxhvfdudOHf2RXzgp34yqTU95osFnPPJ28OUSMNhloyjfIy0ek0jHalBfZtBz7quk6iuv8gzowTzrIGqwl0Z2tDCKE06FeTRJovrImPRtrDp36++6iq8/KabMJvOhG/i3MjSMc3oXnJivfel6BCZaE1Q1poPWa2fYY5/2vuAqp5Aa4u2m6N3PeqqwXQ2hU4jrrGy9epTZ9U0Eyhj0fVtSrY3hSHbu06EeX6wCgBJZAInspqiCXwQ4iGS/sUmDlG2+++7Tu6dKN3woO9gVMbCVMJejkkSAUB8dBNeotMWyzmH5XKRRq/BGyNf21jU0VIgtI6FDd22IvXPoPH+/hzzxQIf+vAH8cCDv44QAvbmO1Da4MO/9BFsbR3EHXfcgVfe/iq85jWvgzGyyZrOpqOCpAoBUcaKfmUc8Qkny11UXhSEBOAHJXBuXVewZgC0CzvUCdwwaRrYqkbXtej7HpW1SQnNWO7tAzGN2kJ1OOi9n5pXLF/Rn2qe2FGQSEStFJRRCN4BMaJqKrEpy7oLUiAOcL1HHzroShSmSB4cUApaEZzvceG8K45UXdsieFl79X0PCgEqihBHJy/EyMCyaxGDA3wyuGXxvNBEQAxwrgMiFa6/0hqVsdBT4Wzs7OwkxijBGLFJ88FJli1HyHlHyVdD6M7/4d9/AB/64P8PzBGzjQZXX3s1jl1zDEevuALayAeW30fejuQxI5sKjYVfmQMjgjUq7miUTJ1DzpLxg/mK0hqaGZxOD3kYuIwyuVgUH4kEsFJixMmJ4aC1wmw6E+JOSmwXgDSfupTafnGOp8iATQZGzsPoCqrW8M5T1+2FK44e+vHor3tgd3fxzQg43C7b2EygOMiGYjqdYmNjC8ZqtF2LrmuFFp2wAjCjXS4QfA9Fm6hqJcl+7Ec+nfIwN9bK/K0YLrm6V7VFCOLSneS3sjGAKkW7slVavTucP3tWZBJ5XZxAZ4xYycbakTDQo+/asu0aQqp1AaetrYoeRsYhcS+X1r8t5sTChpZO8/TZ8/jVX/01PPbk07jrPd+N66+/AT/38/8GH/3oR+AQ4S6cw6d+9VN44KFfR+9bvOF1b4RRNiUcTlYS+XIhXDcXKnGkCfgcJwKGENDUFZRRYhJkDKIPgCJUif8hYdRzLOcLbGxuylpdi1rZd0LK864wlykIcL3VNM22fv/PvJ/v+uxdb7VGf1XXtzEyq+LMPE5PT91AKBz2ZJOczH/zqmcsuMm4BqX9d5fch2KMWOzuYL63g7qZop7MADVEE9ZVnTwd5L+tNpjNZkIe6z0iJ0VsOnGVysBrh/39OXyQm+OZZ5/BY489KtktYQicVlqBtIigvA9lwzGZ1JhtTLC9tYXZxiZ2dndw7OqrsbGxmei6pnhaSmq5XXH66roezg9OVEPLaYo/J5LfQkzteNOIfgC5g0jvOWdm5FY0U9u1lojKnAmareHGDufW2kKDt9YkLk4cxQAgybVdmZ9jCom2lUWMIbquU107/8yssn/j67/lux9/8LOfep3W5va+8+x8T9kfddJMUvqFnNxKaTSTCbSRtb1J12YynQoISML7yTjXiitcwZFwsQE1AOcGTkOewUHyczVJ4cojxtirNZ+kuRB3bVf8VbquL7oM8bUwZdsgJC61onnKD2z+vLuuR9t2CeexCJGwt7/EM888hy8+9hTe9Ye/Cd/6LX8Mx66+Fq953WvwyU98HOfOnsHW1gHUdYVTzz6H0y+exm0335Y4NVUZQ+q6xmQyWfFLHTOXxxqalU4k44/WlKiRfFARIUkodIIBPBbLBeqR+llc+fyI3cyIMXJVVaS16qDpAwYENj/Oj8XomYi07x33piNjDLQVslfrHFRah8kJMcjRbWUTFRlF0jt+U5Flns03fN918N5hsZjLf/fig6lMDdZiHByDrJd6J2y5QIMv52QyQZwvELKoLK2aYsIwmATN1rbCxuZmuqhxyN9gaVHzXt5am9LEJAPXO4cLF87h3Llz2N+/Dm98/RtXksNzIe37Hl0vUunsijWOxvTel9erjUkgrhCQprPZCit0xbErPfxVXZfQqKJTSci6qHOHoimIfVfwhhgCQhYZGltuBho51edENomt8JAlGqHvWlw4f4GCXLMPvOUPffMLAPAvfvzv3+f7/m4QKWsNXNcmnCJg68ABeFfDptecV36KCNPprHhdxBgApdNqNkUlLOal63DF0wTFz3OcYzMkoQ1KYmstIuefp1DVFThKYRcR47J8dlprTKZTLJcigdBmELDl1p+IhZLAg+HvWFeUAVRjjAggjUmxD3Ly9yHihedfxKSp8DVf/VZcd/3LcPrF05I1gzBEToQA1wNNXeO5U6fw5FNP4Lrrrh14GmmdKoRHGXfH/JQSXA0kYywhq4k9YAtrDJbLZUpBHPxRVZ+sA9LzuLm1Ve6L+XyeTJ9j+rnSzTET+r6nZAvQ2GC3xeVc958z0Zy32h7yHGLwnkT5mtu7lA/LsZy4IcmRQdIGRg4l67IoQqO00DEyKJ8yaSsTelcIO0pp1Ik9qTIbMIi7Ue96dG2Lvuswm84Ka1EAyggGgdPsmTcXzBHLxRK33Xwrrr3mejz9zBNljQcSgCi7PSmlYVIyvPMddC9kp6ae4Q997dfhhuuuT20jiiZCqUFmzUkXkFe14t/Rjyz+IkIiAOWHoKrqpHDtCl06r3BDCGmLEstGpgRUey9pdL3gTmIzCAE3dQ6JDsWrw1grWFDitmRUfrmcg1knuT1BK4PAHt47zHd32XVLIsaZyk5/Lp9my+Xyk37RP2+tv0r8JZmMrRESa7Jr25LNChKT5mK12HfwIWAyyfiPSpiKK2OfShTswRYxFP8LpRR89MW9K7foWboQEkmQNMHS6uahrhv0fY/lco7eObRdn+weCb7zg7lNWn9qbUZbr6oEQdX1cM36vi+HgnRELNKG5RwXdvbw7LOPY39/B9PZJr7wyAN4wxu/ChsbWzj5r38SD3zuc5g0DXYv7CJ4h8lExIXPPfcceufRtkth+pLCYjFH17WyRQuxuMnHkczBaCMO8CnrN29GtDEIfZeoD7rwfrz3cItFef22qlBVVXr9i2QlmeMohcRJgHTXKQZYGz01ABCd+0KL/pHZ5uQP+DZwSAYt2T6PwKL10PJwBvLwwaNvW7iuhdLZoj05RVuLaIxc2Ilc1OViXqzmOHk+ICY+fO/g03wOYxADI7Iw21zfJSbeEsF7VE1TVp9t2w22ac5hNp2i9w5EBs6JJuN1r3sjzl+4AEqxg5nsRNnpOlngKRDqqhaPTRBuuPYG3Hj9S7G5uZW6gATepW5l2O9zYezl+ID8SymFvb19eO8wmUyKf0bft8WAJYcQt22L4AOmsylsVYkqOSHkuS32rgcxpXQuKmzcGCKypZRNzk/ini7zew4yyuzImdoAR0bX78H3KRqzXcJ1Hfb3djm4npSxH9266qrP5vy/5bnw+O7emUeN1Vdtbh2I9WSixd6/gWtbMCnMZjb5gwieNJ/PC8hbpOOJ2l7XE/joxCpylI3bdvI55FGhbDWUwsbmluhK2mUaOXUyYRIug9EaIbnE13VdCvB0Oi0FMwSPSTUpq1Rraxhj0+jSJyYnSqBVxrZcoo/L91lguVykA0A8UEKQ7dbOzgWcP38W933432NvfxcXLuzg537+A6irBp/5zK9DKTF/ViBoDcxmE7St4An7+3viFaqo+JQC0jWy5hXDbWtt4lK5FcWvScCmAiG4HjFItETe5jWTyeCezoyzZ86M1NGqKLAlDE3c0V3vS74QB1Zt39X6+PHj6vSFC/MrDxy+VWv9FqUItq4oRwJm8xtKjtGaNNrlAn3bpQBfmYfUaJdcWdGC9G0rFG1SKYJObv4YAtr5vgRVVzWgbJnpvXfou1Zm7hCSl2koQrN8kbInY35AjTHY3NrCdDpNEv4IUhpXHzuWqukyjVgiMtJGlxUrxwgOQpGubA1rKrz5zW/FrbfeUXJMtabRLl+NgoGodBo6ibrGdPK++HjqrG8sTMYQAvb29tD1HSbNBF3a42/ONop+IFsR5Lm3qWsJDU65Nplsx5ROTKNRVSYRfCgZuLjBhi7ZCy6WCzjfpw2IQ9u1mO/v8nxvDyH05Dn8s3f94W/68PHjx9V9992HN73tba3l/vrlcvGOEHolwlIiZUwiDhkYW6W15RCyVQx2jZXPXRPm871kF2DQ962A1ukBzBTvMaVeJP4i4GsTiS4TrogItq7QNBPZKC0WiMyo0yalT6fuEK49KJPruhLdUlZyj/CDfA3zZ5+/ZH3dp65Pit10OhWdizGo7IbYEvgOzzz7FOqmwt7uLs6cPY3pxgxVLbGN00mF6XQCYwgcA265+RW45eU3J+NgVTQr+bApoV6ZEp/Ww/Is9gXYHGMhru1ga1sagNy9CT4ntHl5LnzZDhlTFc5TFqaGRJDTWlMMIUTFP6u/53u+R/3Fv/gX4x/7o99uY9+/WxtTk1IwWlGMkl8qYJ9HDMl2TA0iregdAAVby01T2QqmsmmN2aPvZcyIMcL5Pp2ajOC6YtaqjQEpjd755EnK6NsutaKAsRVM3mMn0rHWGtPptAA9ks2SIhUg49VsNsXB7W3ccMONuP7667G9dQCdS50NhOeglJgF3/SyW/GmP/BWHLv6Wtx22+1485vfiu3tbRitUswikow8t31m6ATSjSXmQamdDJIu3nfCwKSkqoyJ4OV6ccE6c/oM2sUSkQN2LpzDfLGHyAHtssNyuSxAa4wBHHjIFk0AKRGhaSawRvbwOddEK42qqgt5j3MQL8tJuruzk/AOYVBqBRht4mJ3Ry+X7fMbs42/969+6qeffMc73kH33Xcf7rvvPn73t7/7IbhWzfd2bu/7vjFax6aZEiGB",
        "iEmNKQrekCIXkmlzL7Tx7P0geMUgTANnnClt0IrIKwwiPy8YWX74s4TB9R2iD1guFml7J4rSGDx618E5wZG8D3jyySfhfcDRo0dR2Qqz6Uy2F1qjrhtUtkLT1GULNo4QLQ5eyVYgU7olEJ1A0OjaDsZaXH31Vfj8Iw9hsWxR1xMY24h5kVKYThsoJXkvIXo0dYOvevPbcOVVV0ERoUlddUjZQ6p4iaSEPUYZ4/rE2FZJjxJiQN+2gk0uFgIXJI2LUhpIPBid1NuDpUNihIeBDW6UKfYJVq4bMcMbbf6tueuuuyIACgvzEWW6jyPyO/v5PDpDFDnCVBbWVrIfd105Ma2VrYJON4xN/A5TVpEeVV2j77ykY2sLRYqjD9G1c+W9J5DoU1zvwPO5hAYntpxWpsQEGGOhRoSUEvuY2lVtZM7uQ0RwAkpubAz6jmNXX4kjhw/j6quvw8FDh/HFxz6Ps2dexGKxj66b45WvfC2+4eu+BRubm7jyqqPYmM3Qtkv4IDkx00ldikMm2CzbLo0JofgaeOeLOxNSvkh2V+/SBdZao122ADO63mExbwFinD7zAp568jFcd/21CK4HQ2E22cB0tpEUkOKytVi4pCsRQ9t2uZRgcKXAXoJ6OheAGlAQRmRM8QExbYP6ti9iwd7lG4/Yt63qXX+hqaY/eP0tf/pjwJ/BPffcw9mglohe+Ny9937vz/7af/xC3/H3ceDrgw/wxqPrO0RiUWFaCz1mWKbPo+86aC0Pm48ufV5IIy7DaotJXQsHpBVuRmW0xEiAYEcGzTKDC4bSL5dwyw7NdAMEQrdcYLmI2CUB2ZtmCucCTj37NB566AuYzhpsbm6gqWp0yw7T2RRVYYyGgiXUTYMGtPIwicBtIIh5H9Eu9+CTPWbgAKKAT3/6fpw/fz5l//oSs8grfrjiRXPH7a/GtddeW8BsY4S/5JxD38q9UifiZHbJIwDdokX0QugKvUfr5zICR5TPuwKX1bjWGs1skoBmTkK3MHiJJBjB9z02NjewubGRRjFfaO4hBE+kWkNEfPz4cXX3++7e+cA//hc/7r37GiaqovMpUVwIVyEI+6xqGiFteeErECkZW6wYynZtm6zcLaBFku37HsyeFSla7F3Q7XxfHsJmApPCqqPzsJMZtKkQnIOupCCYxBYkIkxm05Wk7hgj2oVgLC4ZzubZuBiXGINKWWjtcfXVV+Do0T+EN77h9dif7+Hpp5/C2bMv4pV3vBbXXXMDlFbY2thItna60LnHwqGcCuddgK00QnIcjxyF9w+UtZdW6iJHbWE0xuTjIADtufNnsXNhB8+eeh6f/JWP42vvfDuuv+GlcM5gMU+u6NbCKiMxEVkfUmXE3QknI5OVvIdzLSL7skXJI5ZL+/m86tbGYm9nj5f7u+TaebBV/f/+zj/zF/4hQGGc3JX+qe64++4eoB95///xN/cB/mHnugP1dMab2wdI15WwWL3HpJlIEY3pmqSTsl0u0PUdQILNECJUWlcjOChjYCsh7CnoNFJqGT+dHF5K6eStTQWor1QNUqJ3mS/2QSpib76Pp59+DkpV2NjYxObGJl7+8pvw8//uZ7CxMcEbXvuG5HMiI0juNLz3sJWVgG83rHebpinXkGhwD/dB7oe6qmFtxNNPPY7FYgFFhK4XnkdMeSVKib8FYEDMuO76l+Hr3vkNOHLkCsxm08QZEXxRa4W+a1c2dZRXsNmcO6HFIQYoTukAVSXYoXdwBITgYJQVk6uFgPPWWqhEzV8uFvAxoppMykhnUlxKJpmJB7BB8HHpYndOA8B9993HAPAN3/Mtj1W7/OpK61s71wUQKeZQFHgxuSvVdY3QO2kbXS/zNok7uHfSOvbdEr7vBK/wIRijlWvbnb2d85907fKw1bpSxrC1NRlTFYmx0qaczpkYJWunlF/CF9umZbZc9uMkJWODOF8PtG6TUs23tw/g6JErcNPLXo6bbroVm5ubaOoaG1sbCdIRRFns+LMX5rBKU0qYdNn+OMRQJNmSqGUS52Wwf8vIeH4dDIYmhflyjocffggHDx7AkSNH8LGPfwSPPvp5WCvcB1ElSzymSaY7NNIRgTHEVxZMKqZsGp+dI5KgyqfZXDYBJOrKeObFF6nd2+Wmbv7p7FVv+hu3XnNNd+LEcUV0J685/jMz04MPPqB/8O/8/QdOv3AKxlZfvX3oiL762LXYPnCImskEBw4cQNNMxPynmYjZb1Iij1eIdW0KWW6coIY0as1mMwAs3UyMIyf4JDBsJonf0SVnMNH19L7Fk099ET/1b34KX/ziM7j++pfghutvxDXXXYe6svj0p++H9z1e9cpXYzqditdLAuHLKrS2KYgqbbyqqoDguQgLZ6aCVjI2ixGVXP8rr7wSjzz6CM6cOZ1GthSv0PegFN515OgxfMu7vx2vf90bMZvNYIyRmAprxU4xbTYIVBTTmRBW4lij4B3W1iWgqUoYmEtMU2sr2FqKSebLmMQ2zq9fCpKs07PbnTBLQ/YyjaS14hCe63v/o8VNho8fV/SuPzX/2Z/4lz/Qu/71RptroSmCtWIlIiJpYzpw9OiWqcVNJ4LvWuy0S5hKyEz9cglHgNEqTCdT7Vy3o1X4H66+8rUfeOG5+/+JVuaPBh8jMTQl6vD+3j60aSX6zvt0cjt4JWNPJnD1ySu0qmowRNSmcmZrwmWYBewUebDMyVIMpjI/uiAkpapB1y0RomA4glOodCMjSc9tWR0zR5i6grEW+3u7sKm9iwzUTV2iMftOlU1Jzm8JIZZkunbZwlYGL774PGIMOHbsGmxvH8D73vvn8W9/+l/jZ376Z/HN36zx6le9FkETXNdhmcRk1goTNIfqIIeI07DKJEWlsIEJCFxW1cyyypzPO8z3dlQ33wcp86MbevpXv+ENb1gcP35cEd1zcVBI6jxSJ+IffPAzvxBc95cZ+orJdCMabWkym2DaiG/KbHMj+VAEadsVUkxCRGRftEhVJarrQAG+G6IoetclFm0rmqnIA9Xce+xeOCedLYv8m1m6hedOPYuPfeyXsbGxiXf+wW/Grbfegel0Aud6zGYbeMVtd+C+D/8nXH3FfXj9695Q8kiy0Y0xWlgGCdjP0Y9yP1Lh1wAq4R8RvvfY29vHfC6rTtd7EBlsbR1A33fYn++BlaT7Nc0MV195Lb75m74dr7jtDihtUddCo2+aGs57LFsJ22rqBsv5Ashm3KOYS2EUq5EpVACRxHlwcKM8FiA6J8K/VPzGnfl0Y4bpbFpIjJS8PkJyHItR8LnGVnBan+7RnymFg+65h1NK0yfu/dEf/X5D+u8TK+28iwxWRMJXcH1bAEU5+QMCCBESzMRzLjtw732otNZ9u3yBwX/hW777z/8UAPzE3/vBn4+evx0UlbRBDB85XQjRXPjI6F0KNFJip2brSlr84JMt4MgxDFys5qu6Qd3UiXQWxc+BCJaqUaANw5oMsm7JjZd8QQXVjyVY2RgBe22VIh4Z6NJ6GDHlm3BEdFoEUzR4RKhUyUVAtCgaAWM05vv7OH/2LA4ePIDpZAJA4Y47XotDBw/hJ/75j6UdvRLCWircZDS0GYAtpZOPRnq92ughAzTpeQgKkZScdsnqv10usVjMHTieOnjkwMnNwzf+4Dvf+c7d48ePq3vuuXTRSC0HEZFnZvWZz/zKawDamk6mXNc1MUdB/BRArDCdzUosYzOdJHEZwbsei6VwFDK7NbPjxJrQYrlYYm9/t1DDq8omwmDy5khFsu+HzRNIw/UOSld4+9v/EG6+5TYc2D5c/DnrWgDKO+/8Wrzw4gu4cOHCsLGAAYeAZjoFWMK6Bxk6pST3WDJyjVFpPZuColMuj9hDKExnm3jTG9+KR7/4BTz9zJOw9QQ+eLz1rW/Hq1/5Ghw9chRHDh4RMZ+1aWs3FAZZtwbBTZIp0tiKMkbBKLQy0l04B60TT6PtAA5wXQtShOX+PtpsElQnF7L5EtqI7WNVTwBE9J2TMygzeoEi2WdmFpsE/+TRo0d3zfiekM6D1clnTvyYO3bsVsPmL3vvI0cfY3BK1rJiHsslvY4AEnzBagExJfAlhtlkor1zz/jY/5m73vs9v/gjP/Ij9n3ve5+309lH2wt7TxiFl7i+i0obxaRh6xp1VQvKr4eM0OnGZgIVF1CkMdmYIjiPvX6vSKgjM0zihyij059fCoCq1qL7VIp7pJj8RypEZvS9L1TcyOJ7qtNYUNVVEQjF5LblnYcLCcSzFZxzqJIkPAZO3YXocOq6hg8ee7t7WC5aTKbi43HdddegrqcSaRmB+X6PrY1D+I67vhNGK2kbc9Rimnu1TuFAUa4HM4Ep75uy4G5VAl7MYfoefduxJiKtVDC2PvFt73nvP+PIxMePK5w4wffcc8+leg0wR0odxzc+c+qZOxn6nY30tXK4mLS2Vhox3YE63YB1LVaQHAPQNKgnDc6dOY22W2LZeigCDMTnNaZVsxpR7inJDChFJsYo1goheJBibGxuwnuGNjVed/1LBehMQU1aZYYtoJTBoYNH8OY3fRUeeOCz2NnZwVVXXZm8TQWYdMEjFv+OJNVPILxgEBLpEdmnqMWAjdkMVWVTex9x7Ni1OHbsetx266uwN99B4IjZxgauu+Y6zGYTTCY12uVStklgeBcQo7Bjxfw5pnZRRH3GWlTWoncO3bKFMhpN3WAx3wcYqJoGMRVQ8VWR0Hf2Hrs7F2DrCoCsjG1dg6CTNmsD1jaF0iCU/LZsEBfzRcnJbpdLtG338Bu+6o29WW9Dj+M43YN7+n/8j//xX592/QZpvFeMV0KMzKRIzrBMugEHeO+ZY0QwkW3U3C9bappKB60fqScbf/5b3/Oe/8j33qtx113+z/7ZPwsAj/yTH/j+n1La/JUYmOA9lAY2tiohyHgPTfkUEpFWPZlA93LqGF3BaCsFihTm8wW0Mdja2pK8iGWbpOFJVzKZiFlrcLCVSnkTHiEQvFdpZkbyLxgSryKLb6ROXQOZCvP5fuoeBPuJYaCOF45AKrDKaOFPJKZnN18K0Ox6fO7XvwCtCUePHMZkUktWi+sg5LuAo0evkoCi5EWS8R5SGtYmj1Ivhkoh9oXEloFXlQR4IQGQ1mgQIpzvGBSoa7u9yWTzA9ffdMOHkheDVJhUNMbAqPz3X1dEFM9eOPuuJ5744j/SRl13YGsLznnWipS1sgqkRC/UNJhKyzsQQhqlbsFai+2Dh7DhPc6fP4fFYg99GqGMMZhOpmJd6ToozWmksZhMGzADy8UyJekl8pex2NiYIeeaZw6M0YSgEk4XRY5ACtje3irG0RkX815UrUprNJPk/pYcyFvXwZhQYicVJYtEH8uWImeZAMDW5gZIG0ynN8vhN62hVMryjR7sAyorfiu975IwNKa1swNHxmQqGxBo8XPZ399PGF+2U2gRnGw+Y2T5exwQXA+3lK2gVhpQQPCCExLLNsZWjXB8ellV53iFsTN8LpzBx0hK6ei5U5E/i+KOM/q6B/fE48ePq/e+9717i/3d/6kP/rjz/anKWmWUJo7w3scQQwzBBe+9DxExkgKx71XfznVwnZov9j/chuV3fMN73vMf7733Xk133x2IiE+cOCE3pJ7+XIy0a5RlUpo5ZbG0yz0416JdLlIAdcT+7i76toXRCpPZtChSp9NpXhFJxkYKrMmM1HFAj6zlqrLKsilrxCfj5L5fInohsgkQHGGS/wJHhu979O0SHJJxbWqrJXxI7A45eLiuRdsKn2Dvwi72L+xgvreL3QsX0LdtWp0yOPbYnE5wcPsANIB+OUff7sH7JZTipHshIVeNiobcIH6UgSraoeiDPJ6sEz1eWmoRkUZ0rsPzL57ip59+gp859bTfnV/4lcn27P+azQ4/99RTT03OnTt3/QsvvPCy8+fPH0j8BWZmAoCMeTz4hcff/OzTz/7d+WL/uhiDV1qxMYqs+f+39+bxtqVlfefveYc17b3PcMeamJEoBZoISStpG8sJB0QQ7hXEtiUaiDbRRESN",
        "HT33OBFDo8apg0Mbx6TvRVRiouBQheKMgkoVSCEFQg13OOMe1lrv9PQfz7vWOYVMGqNFUfvzqc8tqHPv3Weftd71DL/f92dQlxUKbaGRWyWSv1eiHtURIT8rFpkJdTPBbH0DN9z4MNxw4yOwefI0mtkMiRkHh4c5OFuJhggJpOWm6jo5NJQ2UNpCwSB6aaWr0oqw0CgYQ1AEFNqgKS3qysJoeditz9bwxCd8PE6fOZ23FDja2OUKx2iDtbV1zCZTTJpJPjAIwckhpHJDxymia5f5+hOfkdYCaK4rg8KIsxvJoSwU6soihA6L+SFWyzna1TLbD6J8z6QwW5tlH460QCEErLo2E9YNFEgekCFisVjgYH9PtktFAQSPfrVAcD36vhV/mJOHDDGBI6OuGqyvb6KqalkqxASXA8junzdrRsl9Wdh7S2PehjEw9P28jve6/+X7v/8Tk6YXIaUvKrRZH1O+pe4A5FDrfAw7KeE+4vQbNZXf9+yv+Zr3vm/PPDzJfvzHf3yjODj4RWvN/+ZiDEorw0RgJGhToJ7OUJQVYpSZgLZWkHTNFFXdSGJb8HngtZaj7iKqsoGyesycZWaUVS03a4bVDnwD4TyG+9G9yrLKfAVZuXHMprEo0ZcyT8CIMUw5do+zICd4B9etENNANrdjVqlAaCIO5wdILOu7uq6zzT+bCGNEWYjXQMKnhnmGbBqYeBz0irLSZ4eoHdmeMQVRrIKzZFqha3vs7u3yYrnkK/fe1/3jT/6nu4+/+Yl7Wtu3Km3Ka/ddu8k5R5OyvjJZX/+dM9c97Cebht49/Pz27rpr4107ez9qrH22toiz2VQPGTllnsaPJKosRkrHNlqDfHr4GnUsZ3cQ1yVOWC0WODzYx97uLoJzsoFKkieSosQ7FEU5ykNS5HELF5lhy0Lc1kM2WZ5L2KIEM6HtVxKOlSXlRMioA9l8VVWNsqryhk+PMYtCiFfZDnCEINQZuJRCgCkKaHP0WcQxziDHmCZREh9Bql2+aeNR7AQIdV1hbX0NXSeqV04JXTbmNU0NJIwD47qewPkeq9USdV0CCTi4ehnLxUEuCyib4ETZWzcTNM0Ua5ubGdbF4HGtLUpw17WSC8zy8KrqOjZNo+eH819fhP45t9xyy/4HPDiG7iVrAJiZ1at++Ic/I/j+uezDx8eYjAvh3cTpbbbU9yhr3hsSv9NOystf/BX/8p73V+6+7+HxM9/3fV8auvYVTHxKGwtdWA4xkrEWk7VNNJNp3pq0o9vSFAVm6+s5NawVg1xZZWZjPsSUrDuVNphMp/nGyxNypaS0i5JW5ry0EUOJNoT0iJw5W+BDzMHGMssY9CucInxwUoUkuQBct5QZjRHI8VC6Ik/jwYxVt8ypUjL4LKtKxD3Z9apzWA8hG/KixG1KUBejqqoRljPkhdqyGHH4It+XVfL65kk0zVQyWfLLh8DT6ZSapkFhKwAK165eQ/TyGQcfoLR5zfXrZ//Z+k3rOwBw11vf+si9+fI1piyfUJSWZ9NaaaVyiJX5K7QtvJ+YQhlkp5EjesTyTBnMxNL+ZfjRwe4ulosF+q6Tljh6ELS0XQwRC9oCbduh73r46BG8Q1FWUvIQsnmuA4hQVLUcNiCYwVjJgllwvUNMcaTrI2fPSnyAyqBsj6KqYHSZ4VbZp5Ql8mVZAqRGl7J4Yey4TIiQFmQwQnof4PpeokfKUq6D/LkoRQgxIaaQ84uB5OU6WC2X6LsOlOQz8F5kD0Zr+G6F5fwAKQb5/oesIxlTo6oaTNZmKIoK2ljUkzo/pDyqSYPDvX3MDw4QnEcICVVVYzJbT5pIHc7n3/spn/VpX3vhwgUyH+LgYCICb20pAHzuRS963a233voby3e961RYLJSrqsPzL37x4q9UK4C6IKcDf6CVHgD6hOuu+y9/dNdd704pfF1K6ekJiSifjsl7tIu5sCRTlLGfFsDQ3tWr+WkgD7EVDuUpURRy8ee4vSIPesSjYtHUNVJMaBdLGH10wXOQ4RyB0GUQ85BCFrIMV5GGNbK9kFWtSOid67OcOuVgYUEcmsKgD1njMoTjGD2+7yRDlaO/S9xfUJqOtBoDgyJEkBUSeO+F6VkWJYy1I2NCREABzWQNs40N1FWDoqyF+1o2AB/BnUkrCj5wjJFjjOyDQ9UURAS43sOzR+dWn39leeXrmHmLiFwqipQwt7IRzxWQ5jGpTOmjaMuBdYljXI2hspDhbm6ncs6uzpbwlFfKspasYc+cxXQ2w97uHnZ2LqNbddJmFoVwPrLp0JZW4hVbhnedSK2zbgX5QTByYLWFMYXMuEJA0zQoihKTZoLlcgGOEbooMsSXMwhZskZc7IQ0VwhaL+ZcWH0sBGqYC8gcx0ApATaPm7djvNC6ku0f8gBY5P8RPiMbkGc3bDOhXCm0yyWik9lFiiKzBwcgxQzlmSMGJ74VAjgPcLWVaqZ3HdKcURUO09kafC9oA1GaOnSrFXw/yBksSBEvDw8Vp9Qhht/LglH9oSqO+1UJFy5c0Nvb23GsOXNLc/PNN9Ptt99ON998M99+++08yJQ/3D/7p3/05Y9or3av1lr/I2UMmukaFUUlB0b+wccUQVq4k5QBr0fhuzKNr6oaRVWOcBfSGeMfReVaVRVUJrKTFimzCLjSEdCGk3hjjM6ehx4+OFhjsLa+idVqKYQrIiwX4vcQ6W5OcWPB8AGEyEeOxqZpUGUbdt910KZA8H3WpAxLPYz95RGHQ9gJnBJC3hhVdY3Cih16YH2WjeD7JtOp4PqUkcctA0YJVFiTEoMcZ9Ngbhv6XvCLA9jI+ZBc76hv3SGU+epP+Pkn/HT7Ne3D7rr3L34t+fTYZtpwXZc0ELEHMVEYAqVyb348c2QwuxVZCTz4UMQ3NKATU277MnQmi+a6rkPftdg/2MWVe+7OxkJhnBBEOCgPDS8PihgRszFOcA+ZtJ8NXtPZBkKK6Ds3rs4HM2AMUVqGfLhPpjNx8gYvJLMk7WyR0+CGrBuCfD+ReeR8DBWsxEoUAGmslgtxo1YVTK4GQs5kHkx0oe/hQxxzg2cb6+AQsZjPZZbFyMSzXmz3IXJ0XVrND6nvWyVZsjzqPKAIVT0V/U6KsMaiqhqUVYXgPUhrNLOp2BhSwmq5HJ3j3bJLxpbk+v5PdVJf8OnPefq7eYuV+XBv7lwlhHyAKAC4cOHCUFUk/M1etLW1pb/kK1767p98+b/77ZTiJ8YYo+97lUIgElR4vrDkvPJOzD6DM1RWv+LqSza7Ar3LfAqT1aYJyWeeRS4tVQjgfEAMfaz0uUBZVdJ+xACjFAIjr3Y5qzHlSTC0IUVZAJBVYwpy0TIAowxgeMxfGTJSpTwP2cErWSkx530Ib5NHKNAwwTZFAasIppQ+ta4nsEWJqqhQVhWUtijKCoUVW32IEci4O0pibtOKQBlqpDI9i5OCgobKOhDJxC3Vwf4iRsfrmyeab7rruXf9ftmW71ktl71AlDs2VhFl9gVRzhDOrs0Q/FgJDQrHoXo6orozEkckL0AdYb7wMWNVQorSdg4XedXUmFQT7O5exWJ+iJQijNZou5VszLQ4rHWOzogsA0zOkKXBGt51whXlEBCA7A3CiFhIwY/0O60Iq+Wh6E2MgUaOXswaBzVQ2bL2R+VnscCpZI3KGSeYUiaFaYWyKOG8w+pwKfOTJMbRGOLIJRkOksP9A3AIWC2XWW5PQA5sd66H1Qocot67dg1KE5vCkjaZ6K61cL/zSj/GCN87ICV03XIUkJVVmdGenOc4EfPDBTiBirKmCPzaZz3n6e/OA3M2f+07fVjbAXj/+/6/1ms4dKhq6p+7evXKLUVVPSF4h+hVUlqpIfhZgDQJyBelKSv5wbcrWb+pDq5bwVRW/C9KgWOEMgZlXUsJrCHp2ziKbBRPgEEzmaLvWqyWS3SrdpR6J44IIcdBBJ/nG3KBHeH8hBAu039C0zRQSqPr2jGDpu87kd/nvFywBAGJ0pPHrA4GYKsSRtv7EapsUYhBCgxjClT1BFVVo6kbKKPBSd7PEDCs8xN+iJAgZGJ1bslojDFUGYkYx2ohRqAsCqKCEih8TMf9Y5mZE8ebus4hcSZwxwRb2DEMCYmPaz6kfcq8DTXg/GOCi26MKFSkxBGdeSJ8jLLGnFPIAMQIWFNgbXMT9XSK+cEeDg8PREy2nMtFHxNc30qFMdZwAtlWeUg5KCYTpxziTLIZyywLJEnUi1FayOXhPPtSkrhMCeDUoyhL9M6hbmpwElEdQ2jv8muC73uYSq6PkAT2o5UBKRLEZXadEwN92yPaKDOOfIcRKUTXwS2F1xtCAGkxOIocnoEEJkXcdu1t+7tXHtHU9aNNVaWyrhUSwxQi1OzbBQpbQrEYH322ANiyRGEL9KsVoLT4gXJIlnOei7Kmdrm4qhB//ugIoKTx9/zKPhm6+N9++d1v+ZPf/0ND5rq+ax8LTpo5Jempk2wt0kC6ptEARJAnqfAzhZAdWdazgIRlY3Cx+pjVnkN5rRF8gPMOMWQ4a3Aj82Fkh2ZYjnhyaDQZReez+zPBOz9GQ6ocZLxaLLBatSM6b6gEQvBZPCdtjLaSdkbKQGuLsm4wnc2wtr6J6do6JpMpJrM1VPUEha2yMrbOA7VSqN8ZFUAZ5mOt+FpUvjkHeNFgDBtO/8QRKbM8oAhKiyu5KDSRCnGxPND3vPe9b7vpYQ/b1NqcF3WkJSKCLQYYkRu9JtLL8/3IZSOXlXJ0Q8yrYxwNUMfNSz48xgyddMTbVCNIWKGqJyirBlB5WKowiv1CyNnFIBhVQCubf0zDz4FAzEgsuotBnZpCkJuRU3azKlgj7SAnca4qJS1SCC5zYiNWqwVW7VJubu8Rvc9ivDzfiBGMlK36Ms8ZQqSb6UQS63qX2a88ZqowWPKUs1p04L0I3U3DFmWY1o3u2tWvVU1zfv/ud97R993TFKmGSSeiNHyyQHasDz4gQBAIk+k0b5xkNrNaLfN9lJBiSByTcr3/mcmfv/WHf+L1r095DIG/94Pj2Et97b/5lru/+Gmf81ogvtn5bl0THksKMcRETExppFwV+SLice2VCcogLSwORbJ6TcFnZogEYIfcxmiV9QFJksu869F37VFYtJcnmCIgBg/io/YhhRwvmecnY+JWXqcuFnMsVwvRhjDLCpUAU4p3RtLtFIyVaMy6rlFVDabTKdY3NrC+voHZbA3T6QxVXaOqKjTNFHVVo2walIXNZsNizGfN3ne56IaqaKCrK3U/oO2Y5ZJXcGP5l3hUmkqkJlPX9bS3v/+oy/dd/oSqKs9OmglJaR7H5DG5OulYazIk2+UM0xHkJE5pcRYPlHjRXCglVSXAx9zIR7i8AW4zvH/5/ivUdY3p2gzNZE1amnoKbUsZgloRCgoqMoytlKJM2bIiKPSZ3dH3PZAkynI4yFSGEg0phjEHR3GGJvddOyIMU46aGERppChfE0fgqRTDqEPhPNyNQZSqA0CawfBZe8HM0FajrKu8rpW5V1GUqSoLnYK7VjXN13zaF3zBW1/7e3/09s9+6id5pegzjDFktGUFTcPPZmCLWGsBJbqgmIHLIabRSAdOyXsfjDbGO/cOTv6ln/u1X3tvhjrxB9Vx/H0dHsO85FU/9kOPdocHP8WcntKHCNImwWhllIHN2L2Bw8kZfV/UNZS1UuICY8sSY8AACLRVAZvpR0PLgmxFl0Gm9KXBC3ZPIMT5QsiGshTziZzJaEP5G/MsQ/ibbZYxi0iJlEJRlbDGwoUIa0vUk0YGukWJwpQoMhdS4C0AZ+6GzlqMlPvwAVQsGoEhMf7+wUPDAE3n1fSQlzK+1xjvl+R+lAw3rK4Jq67Dwd4BLl++D5fvvRePevRjcOLkqQzp4VxEUeZW5qf6uMFghBhFxaqV4ARCyI0pYzKZjtsga+0IEiUcJawrpaCMyYf2EcwGGbAvGTkRlIe0Xduia3MMBwDfiaaGU4B3Hsv5ofBQFcEYaf9WOYBK5dxjkx2vDMpaHR4jKEdYtTGZaFbk",
        "YKNcxWSgkdIKyFGktrSj65tzBTLMMIKXgWsKCb7v8kPAZgpaHAeUw2coGTIeKUY2WjMROSrsV3/6533ej9x6663mtltuSefectG8/tIffzsH/xJtSrK2YlsWSlsZYBdlBWUMQHpsKUkpaCNiRgVOvlsqyQTGZWa85NkveMHPZAnFaE0xD7CDIzEzXTp/Xj3ny7/qnb/0Ez/4FXtX9reTC08nSzUAjgRm7ylP9iTwaTgBM4TkyAEaRCqu5KJg9mDOZCRIIBNbg9h7RC+D0UAEB8q4OyPk8yg5tpTXFKQICQPA+CiRTYaEvUh9tYaxwrvQmXpFpFBUNTYmayAtXgNbCPbOGJHbD4gCCS3iMSoAo22eATU4IukY+/So7B8xcbkdkNAszlVWvF/+7HBYDN4E8fTkv4uVxF5AcVnW2N/dJS16BS4KC6U1MUe4Po0VmbFW2r6+l4hG53KGh8ttgpDIKWfBKqNGmtVwOI9zjmHuw3ysYsrGK9GjiMhKFdJWlBViggB3mVEVNWIt5rLkRSg3AIBXbS9O2zwPoVyFqhxenjLxTgbWMXti8oYoOPm9aQLSNg/CNaCB6AISATan1rXeAw0AOITgoa3AihIzQt+DgwzUq7JCM5sJwaz10jbSkTAu5TY7+MgpBg59Ugz13Z//zOf9GG9tKbrllri1tUVPeMJ595Mvf/n2zuV7vO8W/0rPqAmUmFFCaUUxynXOFEFErEgDKXEKnopSE2JQfdcdEtGvlkXxyme84Ct+jb/sy+i4n+2BWHH8FeXqxR/4geni4OozPPPXWmOfNOSNklaRGFBKk1DBNGlraCjZ75f3kld+QyYr58l40TRjnuu47z+2prSF6DHadjXu3znnsmTIo8Bxs315UEsKltBIvogVmbstShRFJdqK6SzzN4V9oLXNhwAyVwOjkm/IA1U5qT0dy145vu5MWXA0/P9HpbYae2RRy8YRQnP8644DhwbfjesDFvM59nd3sbdzDTtXLuPs2et488QJMtZCWcO2MKSyUG0wHOq8KhzYE4OuI4YoJPJMsxJ4tcpbMpVDtMy4DRhDqPLnPhzQA2zG9S5L23NyXvawDMl61hj4lEHXGXi9Ws7FLbpajspRrXW2KqSc0SIYhBSPVs1x4N/mny8pgilKKNKgvNEiCIg65UEqHWsPoUWzM8SODDCllCNF63oCbTTm+3vjDGqoYKqmQVkWWM4X7Lo+IUbtI//s9bPmnz/5Gc9YDaP141X7rVtb5s9j91xW/BIQ/mE1maGcTKPWhpiZtVbifsi+oRgSurZdMaffAPP/M6untz3jRS9afcAlCR7Ar/vJ3r/35U84XC6e63v/adaqf1wWlZF4BAxejqS0SQymfAMQKbHkaaVI5YQ6jFsVLSVuDNC2lCEq8agRYWJhfKqU8zCO26oFrkuZ4ThwRoethjEWZVGgmU1R15OsqdBommmmmpXQRgGkM19Sj0FENr+nsSweNwFHpqPjB8cY8pQPPp3p2MNNNoqv8p93PCNkWJMeXajCXXC9Ey5JSti5cg1XL1/G4vAA973nPTybTuj6m26KuqyiLYqirBthSLheVn5KoyhEqCcAX3n/MYgilumoYvK5ZB8g0NoUqOrm/q2LIllxxzQe2kPswjBX4iF5njnPt+TSTjEiyimMGDz6VYt2McdquUDftiIW6zsZZjKQQhxzYAH57EyOlBjDkAgyWAWDSKMo6xz3aaG0zhGU4jchLahDrTVMYUdBYRik6EYjei9y8iTbp0HdPERaHs2qiLVS0ZA2fe9/uV6bfPlTP+dz7uWtLUXvg0E43lb8xPf+u4cvd6+9oGymX9lM184yRKGriJESrwDVaa3vRUxvD336Td/3P/V/fNM37QDAxYsX9fnz59P702Q9oA+OUYUqy0sGgFf+u62HK6ZnI6R/6r0/qYjP1kV1vbJqw9pCvjCfv6LBR8prSSJSUEYTswwnh/WnMkYOiaEdoKx3UHIDKKNgixJtK9NzGXxp6MKO+HxjinFvXxQlyqpB3UwFqFzVIlcvSkwmUm20/QoxJZQ2c0NY5NaKVNasqPHpq3OrclTS85gTM1zQadw2mVF8NRDCRFgmLYn3biTIW1tAW5P1MR4xiQyfYxJKfd9jeTjH1cuXsXP1Mu9dvgeaUzhz403fOjtz/X3c9a8grdfKZsKKiLSSTYvJEYPO9aBhrqIJRVGN+TfGCspOEAoi7LO5daMcXKX0UTxC5JiVp7k1paOIC0CMfwMOMTGDUt5u8ZD8JrMwxAjXd4K49A7zgwO0i/kYD8FJ5h1GW2grYUucO8SUkY1Gi/lQtBG5WtQmDz8HK0ACSDB9Wuu84o1j1atHr1E8Ch/Pw+LcQeXIIkbvA6cYeFKVCtC/Wkybf/7pT3/6u/ONHT+UXQQAfvo//PsviD68iEFnEvN7ylL9PhO9Za1udoIproQG185/0b84ADO2trbUhe1tpg8i4nzAHxzvo1yloQJ5zStf2ezt7NSB+nWt0iMMmycqrZ4YEp+OKa7Z0twIputAak3aFQLnkhZ0VPITCTZNF0WOIhQ1Y/B9vslkyl5UJdq+RYgeUArKil+FIManoqygbIHJbB1r65soS1mXmhzfwDkfo24aEAhtK2vasiyk3FVDnm3IT1olCLis+zjSNdCY+zGAX46HEYOBhJRbLrlwQQSfk95SlCFiCuLBYAgGMXiRYA+7qhSEtJ4SY2fnKl+77x5e7u8ko+kVX3J1+U20vZ1+/RcvbofefYuLKlV1Q2WhaTKrReJOCqv5XIacWuYaVVmJ5mS48YH8VJbhtHhuqnEAicRQJHiCqEWHYpXNT2J5MiOzSFLWjfAx6jzACM7nw5hFeZwVuW3bYr5coG9X6BZzzPf30K8W4CDQaZv5G0Qa2hrEvEsgpZE31/nnorPfRbxBRSXX0eHB/oiJHKMrj+lchjbaWJu3gTrzRfJ6eEgndJHFWwMCp58tJs3Xfc6zn33vuXPn9KVLl+KHU7VnzVW69cd/fOO+1Wp2HfPeLe/HKvK+A9APqufCR9hrkLi/v5P21ltvNfO3v72Y7+6Wgfm0LfgRfQpP0qQ/2Vj9WAafTowTMTjtnM+pcQRSVpiMLEM8rXCsHSEoZQEtrY5wNgy01dC6gFJio55M11BUNapmgma6lmnVR0+RQXsioFiT5whHLtEhE2NgPA7tyECcOl5hEGF09Q5PqhiOSNxDi6IyZpBIclRkC8Lo215MUJypaZkihgHNx4Dre3SrDu1qhYODgxRdp/Z3rr2hONV8we23v3f/5ptvpptqXLd32F5kxlNMUSVTGGW0/J0SfZHduUZjtrEurNphi5MPSFOIitT3DsxRTIhlmWccUokoY0CGoPPGSUhxeVDJBNKDuOwoy4VzexKDBH8prccsG86KzNVqgdVyieB7dPMlFod74BDgXZfBz7kdVDqHostwF1nZq7XoOgbiXVFWuY0KmB8eHHlXctqfuBrSmFEk/iUh+3O2A4CB4Dxc1yKEyOAEqzRF0I+eWp9+7f/6zGfOP0Sl8X7v84vnzqnzxw6aixcvjsOwc7ffzrhwgXNq24dlFfmIOziOl2EXLlwgALj55jvo9tsfzx8Iefea17yyie+Zn1y67gnLw/n/HYN7PDNYG0VacOSy1852SnFq5mGdtVCmFC2E0TnasIQuxCxV5ZaknkxQ1Q2MLTKLVY2biuODR2MsqqrMMus8DM10qlyg3m8zMswehujDIby6z7ZqQOIWB6iN1sMTXaAYOh92XdfJsDLPapBy9m4S960tCpS5xejaFt45+M4hhsBd26fD/R3NxP/qmc//sv9wcWurOHfhggeAH7nwb35w4+TZr6xmszRdX6e6qSnGJPOCHIDMDGyeOoUy8zSrssqK2jiCkEwOa4o+5Me5grJWIjOsEUVwWchBMZT6+eBQx67ilOR7oyF/JMQ8BJUZlARN9/nXDt57GEXolkusVgsk79AulwhdN25RVF5vx6wIHWYvSJSJeEZmGvkaSiyy7uE6Ev1VgsltqQgCFbzvx0GqrSZQ2iC4Ht718M4nJE7WKIMY/uNN11//df/waU9bcmbb/E0fuu9jFfmb34B4cL2IGbhwYWv8vra3t4dQEP7Rl37XbM7v+oWyLD8NpKPRrEmJpH0QxIBERCaBHwRlLUhLIFRRiRXZVhWqZorJZIKybHI6XAE6HmBTmOwYFRQciI9h70VOPvQcw4DwqH1SWZEZcotjMrPD5SpFjyFFi+UCbdtKlkkONBo2EkMqGmVxzDi/KC1iTPC9SL9djmmsylKedr2Y75KPXFiLdrGkK9eu/Jf1Gzdf/IY3/Mketrexdu5cqU82X6eU+dpqura+dvIUTFXRdG09M1IpH4KyWi6bqWxTjEY1aURNmbLiVknboa1oFZgAGiA91sAWJXRlocsCxLlNVAqU84mRHbkqGxdjPDIt0mBpz9XYcGhIxZa5uTGOVVjXrnC4v4e+FafsoCcRU3D2HfG4pMvDdNkQcULOxqXcLsmDYsx71ZSZKTJ3Gcxt2hZgKrKbNzGRcI2roqDE/DPVpH7xLc961v7foNL4n/YyD7KDg6VF277faXrp0iXNzOknX/ayIl5lk6I8pZmSnA9KnhxKa3D2LtBAjiYNU1ZSTRQWpqjQNDNMZmsoqhxKlaG1IlE2GPw11hr44OHgoEijqsqj8heQZDLXj1GWyLEBQ4VijB5T3FKSNWnf9xnwa8eJe1EUoooNXujvGbHUt+0YwmS0QUJAn928YEbw4r2xxmIxn0t+b07BWy1XyS1XKoXgSOsfb+Lsmz/zM79wZ2trS33q1pb6gzvf8i1q2X6DLgryfhd7h4eA0XAnTsJaI05cI/J5KmsRY0EqIF+KCI8ymR4M9CGID8daTDc3BHyd0XeUElQCdARCkMByMga6sNkfw+AkRTZpg5yqLtGXCaNiMsSY4xiOVtwpDyclha0FoGGLGikG+LbN9nzRwVCeMQFqFK+J8tPLEZLjFFQSchxpEa+l3B5xYvhMyk95eAomQUtSYmaGVZoqbSghddqoi8WKvuGWZz1rP4PE4wPlRnuwHRzv/3XpEuj8ef6Rra3NCLopkYYxg8JG+KCkjDzllAaMBmm5wJTRqJuJ7Om1Rlk1KJsJmBT6XsjrpORmqzNZfag6MnkHRDmnNB8OwsNMwuDMF99gMR9EXAMxbKB5D7OOwabt8wpRjHA6zzgSDGn0fYc+c1Epzz8GEhiYsVq1IEjSedf1Y1JZCpGtMdy1HS/nC+0Wi+hc921zXX7Xi170Iv/GF77QPnl72zfPf9Y/M6S/jiLQL1vWoKFyx/5yLunmtgBpjbqZYuP0WQRdCjCHGXPfoSgrWVVrBd93AsCpKlDdIDVelJsZq1BrDYoR/WIhQjciwGffhT4K2R7iMYd5Bx9TdWqlxo2ZtVnunobWI4N7tIG1JZwRKj4TpLoBg0JA8OlYfg3yVu5I0TqI2FJ2ICNDjTlXPqPqOKWsoB3X6UmkSYo4hUNA3arK8ic2quq1T/6iZ+S4CkoPpFvqQX9wMEDn8zDojl/7719uC/toLsCIoMHLwVA5t9QAWnQWnE1hRdWgaASKIwO2CkUpGDpbGBhNWSikR3l6TEm0GznJfojfG0KKpXwNcC5lzL45duDowSib81WPvBsheDkoWDJbjDHouk5uppjQt914aGklB8pyuUT0XsA4RXHUh4eAmAgu9ILcM5aD63m16JXrPRSUP3X6zE8Up90rnvKU8/6Nr3yhffKLfti//PyznqCS+SZrtIkxRgPSKt9MSgGUUp6jeHT9HH61QqEVtBV/EUUxKqaqElxAWcAtDqCMhUoBbjHH0neoZusIzqPUCuhaLA4PAWtl66IJZAwomJzoJi1OIiC6vKkxRjJsc5ZuynS0lLOABv+LbC/kzzBFgUoZJCVzipQ4+5xS5mXQeDiwyvOoYx0/Ecv2LrciyXP+CgIlQkIcfpasSLHKXgatSauU4H3/80bZV/ar1W8943//31eApA7Q9gPr0PhoODhk",
        "fHbpVfHmzfWXLpbLr12jNUZKiK4npQpo2Eyd0rISy/9uqhpaW9h6IlN9bVBNJjDajm2EVoLGV0pufO99FkEpAaZom+cTnDNWhrR7vl+QzrDWO8rdddmAx6MnZ7lcCLSnqmR7kNeniRndqsNisZQDTKkRchMHxkjOQ/UxoqorKKPQLT261QFc9DydzRhKSrC9vYPfrJvmTUVVvY1JveopTznf8taWwgu3wyv/6En2YI+/ptbqUS64CJBmRcJEo5yPQgSVGD4G0aNEh73L70FVlShMAQ4JHCIOYsS977wTs4114cc6h8lsQ7J6DzZQb55ACAnt/i6a9Q3YyRS2qmG1gSYLDSD2LZIj2WykBLLiB4mcwFpBWwOtcj5xllqrHC2RKEElgtIKtS2QOCF6wFiFyWQqUyHSaBcH6NtlBgsJzi9ExyqHNGU0AMkKWUvCCnM2sJHoQIRJwD4NHE+QNloVphgqwh2F+FPlzHzHM57/wmvHV6MPxEPjI+bg4K0tdemOO+jcxYvprzENJgB8cWur+NP3/uX/OV8cboOTLQoDRUyDfgAkcwWljDyJlIUtKkxnG7BlBReD0MJsIcj+rHg8ai80ylJQdi67JG3OeUl53SppWD6DcvSxGEF6v5LvgVIuQz6G6zuJbvQefbuSzJiV5F3YwuLwYA99LzoNKAVmn2MrBTvoe4e2XQGKeLa+Ad/32L+6w9FH0kZRXZbUhTT3ffcfrXXf/bRnfvHlY58zXQCwTeCXfeEjnqo0nhdF3UQgCeISN6zMdARY1ApoWIvlPbgeq1WH3a4HVTU2r7sOGxubUFAS+GwKEaQVJYwtEfJa+uzZG8SEtupw3dnrETmhyGBfxISY5yOk0jDcQsoyBI4RsXdI1kBXNWw2laUowjIyhEhC60rBw5CC1sLFgHMojAEmDWIQnJ5Swvb0XSe+jqKENgLpCTmvhZPEYhEIMbH8KDiQFtMNUZCYUkUKTPpu5/zblVJvogK//HGnH/Fbj/vcz+15ixUu4H946/FRf3Dkk3eUQn4gAPL7voa99X1u9b8Q879F4jpxSvt7uyr0NU6cOoHIDCSWDJc8v6hnGyjqBkVRoZzUKAb/gjZS5iZJQA9jRIF0uZQ3I0IZz9T0TFNSWsFCovmUOvKX8GjgoqNVYl6jS/RgThnLZPZVRuhpY9GuVjn8mNC1KwndzutY4Yw4sbBHD0pSgHjvtG9X6FYdDvZ2yJgCGuYtHPnW9RMbr/3MZ37hfxem5LvUxYsX1YCBvLC9zSc++7PLhcKLp1U1QQjJkFKcE8zKokRRCjHbr+bwXYfJZAptDTgRTtx4PW56zMeg3tzE7OwZbGxswHiGJYHsaNJCT8tBSzFxXufaEQakNBCy0lT1PZDbseER3nV9VgFrQOcNi9KIvQcvWpDWKLLgDZpAxiIR4Fc9mAiKkbUnCYFD3ngR6nqCvurQL+dg0bUjhP5aDE6QoKqYAGR1fq+kLBlroQlASEQE9K5/S0x8e4pMnNJuWddvMow/8FB3PeeF/+JgMPFtbW1JW7L9wH+YP+APDkXEb33d624g5nJx8uR7icgPVQguXMBw5xLe/2FiWK+mzXSlldpcrQ7oYG8HV684RI44ceo0rNawRFCmAEicrFVdw5QVjC3kyXOMrTDsecuyGKcoPm8ziBRI8+g7SBmXI74FDWv5fm5WpYYhKHJLwkeMCj0Y28Te3YGwtnkSXdtib3cHOzu7MiTtHfb391GUFnVV5gzchL5dYrlYIgZxCG+sr+vVfB5j16cQYrs4PPjjoq5/bzJb/9nn/LMv/7PjwqBz586l4bDeyl6Ib6+Lzy2N+mzk8b4eKiOlYYxsi7zrUNdTnDlzE+rpDKapsH79w3DykY/A6Uc9CuVsCsURqW3hdvfhFi1USiAK2WsihycTQZGGDx5D9E8I4npWREBMQGAwBXAURWmRB9GICRwG96eGOiazL+oKtiwBRQh+CWYSNKQhOKXAViNpRoDoUIgBW1QoqhrtYs6FtaQUXl2V5fcslkuKzlld0KkYcH1IkVJMpAzNIqAs0U1a8xq0udNU1c+Yk2/48+n0BebzPu/z+uNu3/xwVLIRfGC2JR9ROo58ffKbLv7XG3aXe/+JSD3y9MmzrzrzqOu/44cuXVrdL6tFplYiCNvexna252ciczPd3/8lonhLuzpMwfdq/2AXxlqcOnMdpusncOK6G9HM1qGMQTNbw9qJEyjqGjERlJIbX6IiTZ7UA3VdQ+uMjBvYoxnEi+w+ZaVQ5LWfCIPS/bgSNBKtBgMbRv7p0EOH4LFzbUfI5lWNwkimyMHBAbTRWM6XuHrtCnau3AtmB59dqX3XwfU9Vos5Lw8XYWNz8w8Y/KpJUcW16WzXdek3XvRvv/neTO6ioaD7K7oYAP/+Gc+YstWvnjb1Z3AISZMcaQlA0grFtIGyBc7e9Ag8+rH/AIXSUNZCNw3UdIJiYw1qMkFMESUirPOg1oEXPVTmoiQAHIQPO2IEcxXGGfOXUhJ+qpRnYwh1ggwhRcadPSx5U5JrklG4NbhdXd+DQ4IuC3QpoaeEOJ2gRcSq6wAW81znAhbzOffzA4puuVBMz3jmV7zo1g/j+tV33nmnedzjHte/72e6BdCFTECivwbU+6GK40NuQpguXbpEANKK+Hn78/Yz5vM5msmJl+7ed/g729vb//Xdv/F7T1KG/U2f8kl3KKUCH9PYb21tqUuXLtHW1hZvb2+vvv/rv+6PU+JbHAGqNDh9+uSYjlU2EzSzdZE5KwNlLDKhEKTlIqyyVmMIzhn8JyH4bBnH0fYDUm7rzCMdDw0cIfTGTNe8pvNOiNbO+WywExu56yWQxxQWTd3A+wgXkpDBoqxV10+exk2PfDT+/C1vwq2v++/ouw6TSQPX9XB9yzEGbG6eDkVd//hLvvlbf+x928CcrPd+n3RbT32qpte/PnxHoT+vtPapMSRoBjHJU9mniFRWOPvYj8GZRz4Gs40TsJMZUr+Um7ZpwFbcvtS10ErBzQ+xuLaDgjWmVZ19JMi8FOF6MFgGnJDqLQGAzcxV50EhYthXsJdB57DhEAGcGnGJno7S/AabvsCJGUmJS1SBRfvS9dDMUC5iZYCotPxsmdgYS4VZezNp8ydZgakuAOnSHXfQJQDnAAy/nnv84xmg9LjHoWfeUsCFI44FEbaBtE0f2drLB+S7v/XWW80tt9wSXv9T//mzlovlz+7tLzb73vtHPfwR5Wwy+fXC8m9qa57fdp2+tr/3lhji/tp0cnmtat5sp8Vtj/+cz7kXAF75whfazc/4jLTzlj98br9qf9q1SzBE0OOChzIlbnzEY7F59kagEKJTWdeYzNYxWVtHTBHGiHDLGIO+F0htXdX5RnfZUi/9saSrycrPFkWmfx0lmQ0Wd1Iamgyc92hb8UW0fY+u7UVjAMB5h67tUFYlbrjhBlhboPMyBwgx4r3vvQeTusJ0MgWniN2r9+HyPXfjyuXLOHFiE03TiPnOFomZ1MH+/p/GFL78Oc973h/ddtsFfdttSB9MepyRBrz11KeuqxObl2ZV+RmIPiqldFKE6uQpbD7s4Th508PwyI//eNSTCbrOCUGNIjgFIV+pI4WsVhrc9+h3duCu7qLSFusbG1Bao/c9UkjQdGQpj2BEStDTCbgoQaSB3qE/nIOdB4aYzyFego84aMNBETmTxDL5XOUVrCYJxlZKSTCT0vC9OIQ773BIjFhWaF3kRbukdn7YWaW/8nOed/4/vW864fu7p4Yq9MM1jT1UcfwtbFDollsCb91qfqN791eT9ydvPLkRlDIlJc8Tg0+32nx68AElE05WzWM407r63qXFov3jN/y/P/1L2qRf+eQv/dLfxw//MH7sZVuPcT5itbfHZWkpgaGMUJjmh/tISqNZ34Td3EAKEYwIIKEojODpMvBl4EOKyEgiMJGt1iqLt+TGyQFJnITCdYyZgWzZDoFxcLCEzxGAPkaszTayz6GHcxGkDOp6ipgACgmd97i6e5BZp4yqrDGtJ2i7FmfO3ojHfszjsyhJZiu9zD/UnW/7c+aQPp7AX0pEb9za2krb29vpg1Hq77jjDgKQwsbG0yZ1/SnamsTJqpACbvzYf4CH/5NPwvrZGzCdTUbmaVGJga8obFaEDt6bo+wabSaYVhX8ZIbunvuwf3iA9c0NFGWBHg4xMCiyaCIAUF1DNTUcyxTLWANtDXwnln3Kcw3KAOJjVet4t3KQ9SwowScvg2c7uKQjOP99ktMDuN7BKkJRMKB0oqLSuvZvo2B+5cOTDuH+qXYPRp3DA3CDwr//6lef7Bbtv+kWq6/UStebs3XSmcw1KwqmlDhxogzy4bIsEbyHZ1a9DyAFHCwO7+5T+PaD4OY+xZeTUtff9RdvZ2s1TWYNmmYKU5TYPHUaq7aD8xHVZArSCrYqsbZ5AhsnTuSLPuagapM5n5K8Rnk+QaDRbzLY35MML7IwTAvmLiQYrZBYoW177O0dyPKOCLO1NdR1Ddd38F5I64kTmrrBZDqVIKkQcPnaLrz3mDUN1iZTVEWRE+n52JZGZizXdq5h59oOdi7fl0pN5Pr+J7/khV/xZcd+7vyB1S9MW+fO2bOPeMRP3njDjV9krA2hd6Z1HW543ONw8lGPFM9OXWcokbBbixx5qMdkt5RNXYNYiqFTAncO6XAOt7MLqzSaHHMYnc/OWUJAgp41oOkUPQuMSCcgzVfo9/clM2GoMgbV3Aixzof1Ma7q0CYWRYGiLKCsHttCIo0QA0JiOO+grIZjAooqJAWz6JY/f9MNN3zpmZtvXn6AedBH1cs8gA4NRUR856/c+tid/av/sTD60+3aDBuzNaw1U0QXwCEAIZBSRErZnGUSqTYWLiZYAhdac0yRzdrGjXvL5X+4tn+YyvW16oZHPxZnH/YounblXpS1yawM8UysnbQ4PJyjdx0YLO2DPgQphclsCk2Sks4poWnsiN4TC7rklqTsO5DRhYQLzQ8WWC4WqOsazaTJKkXGctXlMB+F4CPW1zcxnU7lc8i27KqqMt28yaYsSSY7sSZp7sh+izGAKpO7kTkX3nsslyvsXLsK7zoYq8lHf0duQ+iDlNrgb/kWRdvb6bFPetKZtfX1jz+xeRKkNCVSWNcKuqnRtj3K6RTaWnl6s6yklTYjaEeCwLNVHzTKrmMEqCxgTqwDxHBXduA6lf0rSoRUnPcpMUKDoa0RH0gYEI80Rj2Moh25kO53iBxvEYdKoO979E6qyDTWJpJ9orVB1VQoSgtyEUCivutRh+TP3HyzOzow6MHYgXxEtioEILmwfGTw4THzw0V3YvNEYbVVKQYUpUFEViRqBVtL2hr1HglAUVfwfUdKEXU+wZBOs6op+mWLy9d2uJlt0KM+9vG47oab8N6//At0/Qqr1SGYCLP1DUwmEwEE56m8KSt4F9AtO5SFQUoRbdcLT8MIClDKWwiCP8lsY7VYYnfvACBC33ns7e0h5IzSpqmhtUHfO5RVhdlshhgjFstFDl6SteZkMhkTz7TSOd8lSRBwRuQ1dY2ysGjbNm9hTN4ySNWxale4573vxe7OblpvSnV4MH+HpuIXAbFVfzhhWpPZbKaNnQUQlC1IWQtblqhnUzSzGkVZ5jmOzsnteqR3C1meRzYIUfbZ5LkCGyCyAlsDZMXsgEUc1LKKFGLnEdQSan0GTQrsWyTncnSkJK0PGMH3XzwdD70WfU3I7WZEGg8UkBofJDYWKMoSRB4Hewdq79oOphtrT7v7N9/w1btvfOOP3FO9s33iE7/I8UdxzaEeMKcGUWSAHv95f/gb0atna7J3l9oo7xyLrFuQeqwYVBiwJpBVKKcVYCAsSwKKwqJpalCMCiHytKyYfE/veMuf4S/+7M+wc/fdQIzoli0WixViBJSymK1tYG19MxOfCjRNg8l0llPFxXZelCXa5Qo713awv7sLAOg6h739QzgfsFiscN/lXVy9sof54RKz2QwPf/jD8ehHPxoAsLu7h8ViMeZyaK2xsbEJMNC2",
        "3VjFqMx4EAhxGp+aighVUeDE+jpm0ymCFweoSOUxZs2GGDE/nKOua3zik5+ME6fPwNSTi1/+r77yzltvvdVAojcVM9Owin1/r/3ddtG7/pA0AaUFWwMqDappBaV1Bh3hiJw+tEp0hL8DjmKEU0xgnzLWEUiKwEUBXZXZfYpcBYxlqMwhVh3S7gHSwRzxcAGTEsbUY7r/PGHgqx6vRmQuYkeCufc5OCkfOIIDFApb4gTnevS9B5iQvKfCGO4O5+tXr1z5jnfc9e7XXPlj/1O/+f/93IvvuvXW6qGK44Hw2toiou30rtf+3t7e7mWjc1mpCVCd+A2UFk0FQQKWUh6OxSD0KEbKieZiv3rUTTdgY73Gn7/zXXjPO96OszdcBzIKu9euISmNhz/qcSiqCteuXoPzDr336JzDxokTuOGmh2H32lVoqsFscXhwgIODfbFEg3HqzBmcPHsGfd/j6pVrEHc1oeu8EJ2MrFGbpkHdTHDfvfehrmusbayjyGxSY+xRm4KjmQApoGALndsRZkZTVaiqGqTkc+n6NuvfeKyamYG+71BVFZ78T/4xV2WJ9xRlPHnq9O/ktet4Xx6rOkYw0vb2ttCgtrfhbTjUptgpmgmoqhOsUtoqFIUecXwhDGFFYtNHjpQgpaFiGvmnAz1dJUAZi5gPRaU1uLBodw/ALgirY+CoDvMLBXAnAjANsacrFpdsJECxyofmEZNV4Sg9DqxzPg2N9LTxcxtavBz2TUpQf/v7hyiMQVE0WBwsaLFquS6qIij1v83WNhGZn9hZ+2oA97w/YPBDB8ff4etC/vXy7j12tb+frLEorIEjoOtW2fEp6SaTpkHiiG65guAYhRcKLQDZoiphUgRrRt2UKG2Fd1++guQ95sse777nXpw4dQbVdB1GKyxX96LvexhbYDZbR1FU2D84RFXVWK469O5gfIo/7JE3QYFw5b778M633wU2Bvdc20MbIpp6gqZucGpjU2DA2iDGhNlsHZsbJ45WgpzygYCjCIMcn5g4QScFVvKUJqIc3CQp6s45rNrVWM4zJ6SRNMXoux5VXaNpKiyXK2Xryh0uDj/9d//gj87UdRVAfFfo0rXJ6fXDCT187+EPp/Z91oYEAJuPfnRbtv1fQgGmNjBlgarMTBEluSfeB5kH5AwQlRPmaUykoGPalfw+weKSzTe/bhpQWWK5dwBlpfVJORsHYHCQTFZ9TNiV8oxDRZbqBaLuVRAFrnxuQMwB20oTiAy0IlTE6HuF5OMoOBu4ICkEgBNYAYgMqwXutL55giZrG5wIHrbQMUVVx1gCwCXZQD1Ucfx9vzT6SNbGEAJcu4RbGdjCQlkNaywqW2K5WInrM1cdBIIPKSsuGcH1AImewrctmqrG9adP48A5kLbYPHkG5XSGRbtCXVaIgdG2PWqlcebECQCEO//iHTBaj4n22lZY3zyFk6fOwvU97O4+9g6u4b75AlecR7O+gXIyw+z0KZw8cwZ1mQnYKgcbZVzgQCUfs1ZjkhUwI6P8IqBE6i4MzxqR5eu8C2hXq5HXMZTqg/o05LZhbX0GUopiSrDWFOub619trFUKSDHyflnpg3C42D/EWy//0R/+0dsTcM96Vb/5Y57wcb9BRGFra8ucP3/e/fj3fM8f6Fnz/BMn1pU2hkkbCoFBSqIjbFFIFmx2h2bMzdgmDJWAUgJ1jiwJeNJOMFhLmnwxmYDbLsONMwA4zx4kmJmFLD4QwEehHI3rZ8GRClCHfUSIEamQzVYOIRaPS2FhwIjwYB+OcmcIYqNPeS5jAI4RzdoamukUSls6PDw0y70dZcrydKVP3QjgrnMXLw45mA8dHH9fFcc2gGlzQ4p0FZYMrw4P4VfL7GgUtWbfdRIQHIKoM1O+WJCQPOBCypN+QkpCjKqrCtVkChzsI7YdbrzuepimQegd2BYw1mRzmvyj8qDv4PAQRWExm61hY20Nk8kUi/kC3veoJlNUPqDQBo87eRobmyeQQkSRL9IY07EVKY9Pt+Nu2MSMmASbn5jhYkJMDK049+nC+4gc4XqH1WqV0+H1X1UPMMH1guJbm62JPDsyNtfXcfr0Ce2dh/dehxBOam1OJiQoAFbpz/F9C0Q3f+ub3/wdtzK/Arfdhs+/4QZ792z90aYqwURclhVxihnWq3Nb1KMoClRVNYqwEpLETQAjjCiEkMO6KUc1CJKAvYdyDipFmEKgSDiWXpcSj1UVZ2UuHYsfIkWgdCxfJod7R02guoKZNhIB4T1i22VuiEZhLSKr8c8Z8ILjliZGRARQIRTywIzZbIqrd70TbjXH6euvc8u9a+1DM44HxMlxgfnCBXrPpd+9bz+mO13sHuuDT7ooSBubAbsB83YfZVmgLEu4VQejFFgRvHOZDVrDKMkXaVcOTVWjnNRIIJxRCkntYxFT3kQkEDFOnz0LJkLnXSZKKVx/ww3YaFtYYzCdTtE0EwkqYqCuG6ydPIX67HWwewcIENAuccKJtTVoAN73QqXyQAgKJjso9f2Cn+VZmXKP3XqPwgpyT9aSjBA9Vl0rRO4g+aZMwsEYqo2UgBQEY1eWsvlxrofVBGPUwP9FVZVIbFkqHkLb9mwLQ0UxTaFrZ7Fd/Zsb/vRPf+cf3HLLb/32a1/7hNPGflExqVBWNYwick6cIZyT1/WxQKXBj+N6CUsuCjECDn6eGAI4t2Uqh3cH71DmTBmEABjRU6hM6BrXqMDII1Wkj4aiJO3RIPkiAD5FUGVRbK4jljmL11okH5ByTqwiBVY8MlFSksGtHHyZ8qXy368UEjG8AhIlTt5hvr97+xm19/YPqod56OD4O9usMDPTw88/pX3Tf/mFlx92848xpX1sCiFFjopCQnI9VAIiAawMlCIUdYX5wT76vsdmWSF5hy54oWcTIXqHdh7BWmIC18sKKjFWDPiuQ1cU2DixietveBgO5gc5kLjEdH1NWBEhoe87FGWJqqpEA2IMPBipCFhzDvuLFQpjsF4VmBQWXbsCUg4JMgYpaiQjmxTWCohHgTtQBgEJ+6sVDlYdZtMpmjqhIAPnHVbLOeaLOVLkUVglvg46QuBxQkiMznuc2lyHMRptG6AVQausYlWUZfGaYg7OLm0SCA1BK3AoS7s+ny/+xdbW1u+iLD99Mp1dp61JRVXqNMwZskozcYJCFnqlKEPMdCS1FqaIwI8p59YCOWc1yXo5pYTgA9gHaCJhkERJcR/4rMwsaADkzyy3RshJbilXG5pIGB0AVFmCCpsT13LUpNKIoTv6vcAIiT4SrGVRWcpMDyWtkJKBKp+67iz2fI/k45s/9qu+frH1npX6aBSDqQfaGyIi3gLUP3ruM289WBx+xXyxvN0WhfLOxdViITGLBPi+x8H+rkBuOlllNk2D6D2CDwjOwXW9DCKjoN/YB1AIaKzFZl0hdB2ic+jbDl3vYEsr2afa5AR2iWcM+c/kmMbE4+ADuuUSqe9worS4rqlwotCw0aE72EE7P0C3WqJdLdGtluja5ZgW5l0vUBjvMlTX4er+Pu7b20cXI/YWS7z36lXsHx7i4OAABweH8L0XhWpmR1CWYCNJVGVKjEXX4p6dHfQpomePhARjDZhjVnOqzBcNCMEDxBJNmLUOZV3rxarl/f39Z/2vT37yqznia6q6gVGGks95KABoyHbFkSfDOy9bEK3yfcnCPu37TPSW2cxquUTftVgtcx6vGJtzoLLoVbwP+R+fV70BiePY2g2zIeTNDOdwpAHxR0ygxNn0JtHbYImSTCFHeyYePTSSyKZHPUrKub15GwwkCYiOPvDZ62/QG6fOXJuuTX+JiPhTkZPIH6o4/v5f2wBfPHdRP+Nrzr/+137olS9t2/YnJlV1Gj6kdrFUhhS6rkWMUUJ+QkJVlwjOoeuWoqwEYApBwtV1BR5gsmBpbYgwKSz2+w5krKSWATC2QD2doKgkS0Uu9G6kZq/aFmUh/y1FJ/wLhqD8YgSlCOIk6WKkQInhyMEYBWdszo410q5AkuDaEHFldw+OCFYJfm7Z9bin71CR9NtaS0syRB8OwqqhzI6scHVvD1ER5q5FuOpwoplAGxrzVYd1bbbSixnPFgj5P3jnKMYEa8u6qenzV8sWu9f2UJSG6qYR2HDwSMSoTIHSljCZ+jU8qQcTH/HRvEBpyUgdktZc14sfRROsVZlS1sOkBJNdschP/4GWlkBQxwifpFUemCawkrkJJ4ASQ5NsR5KPoKqQ9xU8Qu9yvqwoWZmG6ghHh1F+MICl4kgKUGTALqA7nGN25gyKsv7FeybV7zKzvnTpEm9tbakLuICPBHLX36Za8wH73nhri9S3bqdXv+zff7FW+rsN46xfrlKplWqaJofZCD1cKQXXORRW1JRVWcoUP0XYqoLJ1QRrhd5FtABS02Cv7XB1bx/rmyfQrE1x8swZlE0tT8iuRbdaZYJ4DoLOpi2tNIgikCMa4/AEY6GXM5GoS7NtQuW8Fq0kUlDpfHCQxqIPeO/+HgLlVXJRAMGjJMJ6XaEuNOrSSrCx0uN8ZNxcpITWR7z9PXfj9A1nUFYFKq1x44lNWJIZhzhIpRWIKYrmYkizZ0CB4ToH17W4duUa713bYec8TdbWaX1jA5PZBC7Pf5TWqKoC0+kERVHkrBI3enWGw0yGuLlCzDGISLLxMkPanA/AfIX+yg4aW8h2CBjbGpWzcwcx2UBM06QyFR5IlKSVySDkCCACUFUJM5uCI8MfzuGXq6OfHQBWspHjfPB558RTFCOQsuLUaCgrSWvGGl7f2KB5t/q6J3z+573iA124x8A8/FDF8Xf/YtrextbWlnrWN379z/7ct39722ycePmJjY3H3Pved6fUEgprlG9blPmpBCI4jqgnDaqizCG/R6Oz3rVwISGCkOoJ2BhsnDmFg67DYjGH5wjWClM3G2+GGDyQn55EUuFKHkiAEkLMURj0KF8esHZp5GvI6J6REEU96SnDZyTMxzCwalsY4xHaFpoZs/UZrBbaWFEUIEjO7XBjykUqCP6u73PGi0Lbddg8eSIndXNWlxJMJqinEER3odWxGIYBogzUZUEra4jBaJoaZVUgBI/oXU5mpwxQXmK1Wo6ci2EIGrLSVzY/NCbQJY7QRJLappRMjfuI0PdikdcJCZTbhGO600z+yrghGbgmAQAppUDhqJpK+V8oJfCyRVj1sqJ2brQTpEEopodYAwEeKy2zjYFIHlOCSUoEfyohBbBrW4p9/4g/+tEfvUHX0yf2gR5ujTZV1dynon/zx57/grsGvsmHm+/6UMXxP/d98u/9yH960u7e1W9ZrlbP4MRYq+pYlZWqCkvJi3hKsPeE5CU1vJ40IGtEHSjOMLCxSFUDtbaOYmMDB4sF3vmXfylmegWsz6bYWFsX4xZHgOM48BuYDyEGcAx5tZjLijGZXYGyi3YYxA3aBFKSdaqyQopJQWkLz4yd+QJd76GJMK0rbK5NMakrVFWR3bgEYVrhyHcRI0LwWPUebCzWT26g9w6b0xqFUihIIUYPW1gYbeCcQ993wkIlQoiSAl9YC9/1Mn84XGDn2jV0nYMpLDZPnYLNlZwpLJQeskkwrll19puI1kSGoU3ToCorIYVFCZMqchSE73uwczA+or3nMlTvURqbvzaOTQkN8wvKlRukzWQMGEZADXHyfJT+fuQSTjlvV+VfcwSFogw2Hiz/OXhJjJPiqo2ZN2tyRKhWXBYFzfcP//DgcP6XzWT2SUVZbGpjbTOpo9XFX0TG61Li11Qb5vcedcst3YfLyP1Ie+mPlDfKzOphT/pH93zSk570q2dmsxSYP4aJZsZo4oQ0nUyEuk3S57q+z8YlWV2qLMDyDCRtoSYTqKqCixGsDQ67FearFUhrrDqB61hjwMFLHEEIYnl3Pfq+h/NO+uYUEZIkfXE2W/DQRjAfeSbo6OLGsRuBs8tSa4VJVWFaltiYTbE2aTCZNCirMqswlawhcURDDyFIynxMIG1w6tQJbKyvwSqCVQqU4cekpLRPKcI5WZWaY2BlytmmlGcU",
        "3arFYn6ImCT4yfe9DKWVqENjTqBLnDKM+SgQ22Wnbt00o+Q7xSRzIomVBPsA33egkMAuwO0dQEMS2wcB2dDWDMPQxECKuVU55t8ZDu1hVYv89cNWZxDggY8S3YY4zgTApyABSqWFMkYODh+O+KaM8T0ogELv4Tt3alo3j582zXpTVra0hTakjbX2jCnKTyZjv2C1ck944XO/9J3Xf9xj7n2o4vj7PjyyJ4CZ1c9/13c9pVut/s/SFs9EiFVTlijLMjFATVERB7nZCaJohNFgoxGVAU1n8FWFQBr12jp0WeDqwT7ecdc7YaykolkiXH/qBDRyRgaLuzOHlY9sCaghF4VyP65FM0E6588iw3v0CComI74JzsrHMdwYBGtLWFvAWI2iLHJgVE4CYxpQAlJxpCjbHiaUdY2Tp08CYISUnakQz4bKSWdHCfJHWbVyo4uU2/UOy8NDrOYL7Fy7Ctc5mNLCOY/1zXXUkym00nC+R0JCVdcoizKnsfP9xG1lVcNoLS3OkCLPEu5rSYvwK3iEgwXi3hxVUcjPKZPnCTkfJc83OIOHFTP0YJfX+SCJKRvkshlQKQEphYiMArnfK+ZIzZR5pagrFOtroBDg9ufoDxc51vEoBHwwH3JKKLVFU9VQRrNShpgIRJoDJ3gws9ZKG4tl3/2usupLPv7pn/nOD0ENe2gd+z/1lJNDgwDwF37jN77hkevr/4wSvjQS37byLvWhV4Ej9hcHyUXP8kSPSEhoXY+l90hliY6Aw67Foesx71q4EGFsgZTnDCHnq4bOiSiJhQhGaljxZUKVorwXkfWohpIUs3S06Rsqj5SOUtlSiAg+5gs4IkUP9h7JOfiuhfcdYvBwXQfXd7Ji7h1c16HL/3jvEcMwQCQ0tYi+gvNATDCKYLQC6eztSHw/2FAcDyA+AgKnmNPiJMSoXS0RfRxjH7rlCqvlAsF7WFMIByFGWWe3rfzvJIbDvhXB2jAkDTlAKrgApASVGOwi+sPFmGQXvJfoyhjhg4fnBI8EnlYwp0/CnjoBFPYoRiEeDa2PMzeG4WrKsvahzTyaDWXSvOyWYSYNYDQiEcjaXDXyWDnKz1wODasNKmvBMYKkWIPVGkYTFVpToUgl16fVchEJ+GREftagin5oOPoAEIldPHdOP+UlL2kBXPqdV7zi16+sVs9zKX0VJfd4dp583ycrWw3qXQ+7tgZd1wjWgOoKlbG4b38fO1dbrHUCop42DRbLKIPJqoIe1ot01G/zaL7Kx+7QZ+uhusiecRyVzcMQc9j06UG4NDylGVBZ5ERGIyLCux5KGxFLUb7+s8x8AH0PQ02txYYvVZYX9oW2gFGZUqbGcChJf0vZoOaF7wklA1NmWGvRrVpE79G37QgzksqhR1mWmG2so6hKeJdjB6wkrStl4NrlSDXjfCC53o3bH0MK0RPCcoW4WAgCkDQ4yCaKACTFYyIbqgp6bYKkrSxkfQMOh/IhpCNzGh+bQcUQcl5urrmYR9I5HwP8gIFECvFYVm+MSUK5sweGOckMJcXxIcEs/JMQHDSJ+jTlitQQUBmjkndMSnEXwyfyxYsa584lFjA0P3Rw/D0eHnnjRltbW/SUl7xkF8AP/sorXvHaw8PDZxilnl8a+4k+RTCBUZcUjIFLCcr1IK3Rdx5d58DaovMOwXvUpcXMrEGlBKOGQwBZysxgiPpQZdycyqHVYAIxAaThE8OFCFIMazSs0nlAKn8ec0JiA8qtRjapyGA3txchD1z1uHplKBICO+W8lUHpOEi9iRg+OKlgOEFrgjUloBRc3yPFmCMmaezvJZg5QZtBsZmQQsLy4BB+tQK7FRbdHEVxo0jLrUUzm8r2qusQvBxCddWAmLCcz4VorjVSJ5sLHbSwQFOSiirIEz+uWlAeBMfo4TjJjIMYKkpgN1sxv0FZYX0MKlwMHztBstOGjzeN2SzD4Jgy8/UYZlymSkRIshYTlGEicOfgV6vRDCcVizwgYgzQUIJDIDUOUY0yY7QkMrQazNBKc2JWTDS5bbm0txB1H4x98tDB8Xc89tje3uYB8//ZL3nJOwB8989/27ddWqX4jVrRi8hozaVNZjajcrqO4AO53mPlPZqqQZsilu0KxBGWAE0MTbmlYAlS1uNkP43IusypG/M8AIJPjKuLBVonSs3CaGxMGkyK7JKlJEa8FOSCFmLdMTUkg6OXG4AYSuehqNZQSvJSKfKYtp6VDai0BinAhx4+yjDXWA0fPUIfxjDqwRw3HDghRlASoPKgPk0xotAaiiMMByz3d7GsKjamgCFNnXOwSOCQJBgJwHI+lzmAViiKCiHFjBMQEpglJe1JTPCLBbrlCgYEzQSdDW1MQIweYGAYkSpdQkMcxTH3BSlXSSCW2U3K3wcdFXwxhJGZQiQbNSEID2kw0qYk6a3AnQdzDz9fAkPafYrjQJU5IcUABUKhalTawocg4eGQoG1lLKAYvXNgArz3REqjtGb3v77rXe7BdGg8GA6O4xUI89aWugCoZ33zN7/nLVtb//ov6rV3eoVvsHVz2tQ1iqpMUJp954hIUd/36L1HHxwMMZrSIlEa9RhMCjEIT3QwQ3FKuc3AeNELDAZYOYdl1yERgSPBB3GSmtkUpREpNgh5yJpnHz6MoqaUYyOVUnJoQKoVYg1FeiiUj8RR2apOitCu2lzBcAbWiH6j73sZGDIQOCDEIDEFuQ1TOSnOOYcQRO8w+F8UFDQUDq9cpelsE0rrcLC3q4qyVIUtYKDR913OsC1Q1bXQy4gk+V0LfDn0DskFxNbJ3ChFMBRSzINMJWSuxNkJe2yIGYOHKix0AigFxOUK7D0YhKgGx/HRBDQMtgBFMmsa82VJCHID/4Sl2kscEBcxV1sCGuJh7j0ky4mqFlVRIYWEQAF910FZC0UEt1rAhAq6sECMcD5kp/UKCfyu7e3tdMcddzyoNB0PqrT6TGFK586d00/Y3nYAXvHzP/of39y69PVw/lOU6uoQIwprki0rvnt3hxbzJSkQqsqAkuRq6BGtn/UCzPCJs9oTYwQBQQ3NNRRF+ODQeycSaFJAYKTgsFaVMGTyc5RHZ7lcoEIsS6PpSmUdiBbVolLyu5iyoO2IdaGzqlLlHj3K9zYmzsWM/ufsIRmZfRAbeUoJxhhEjoCS0GU2JkdRAkSKm6qhq9euvTcF76vCPGp1eIiubbmuGrJa8nAp81C6PF+wRQkXO6AsAZZVsFDEI5J3sCT+IWssdF5Npzz3QRKOKCkg+oh27wCm6yUHxTmkVZtXt3IwxPy5DQa1kVWa0+lp2IAxHf0dkOqKmWQrllW/MsdO4/wEEEFYygldHCNszsox1qLzPYyi0YpgyxKu7dEGz6ZuyPcu+MR3AsDFixf5wRSZoPEgfN1xxx1jottXvuSl7zz/nOf8moJ+o+/6N626+SlO6XqjiaL3xClBpciVUaTBoDSIuvKmIQZIJ3KE6Bsm7UMFoUiYGWCG8x6rrhO+QwgwRJgVVjQS0YMpqxbjsMKUKMMhuJpybiq0/BMZiHxkoR8PDG1QVRWslbNfLPf+aOVLCsE7KetTymvZIwEbx4jo/WjsCkHyW73r4doVVos5EHy02iif4quve9ijvmG5WlxBwqOrqlz3nYtgVnpYVeYcFNfJPEWR0N9928rcIDGM0gjLJTQIJpvPFMkNHdKg/s096BCoFCNC1yO0LWLXZZGdrKg5b0g4x0EOB0caKgUcs57kbJdhMJpY7AOccsoeZ2dvlIpziJuIKWY8gUFTlhLdoBVsWYw+HVKEmCK6tkOISawFxhIZfRd0+p4f+4WfuwaAXv/61/NDFcdHwGt7ezudO3dOn3/BC+4D8HMA8Kof+5mLLhw86/Dy4fNd7x5XgKrKFBoxMjETU5Tdfh7GDatMjtmWr+S4NTBDuKmMTkOEBuFELduYznloQ5hYBQoOITkRUDEJEFnp8QlHWcuhMjg3kjhE9xdLuChP0NIYnFlfR1mWIzhH5/bp4PAAfbtCWRSyxu0NyqKAdFF0FHRNcqMOrYnQzYysn32U1mbVom1XiDGJ0dR7aG3e+ZnPfe4fAvjDX3/1pT/ue/djJfGGb1fJxaAKW6KYTLDa30X0Hs1sA6FtQZphcqUQYkLqelCM8FH0GQIs0jIIJQYHaQO1VgAL8k8jf/6I+WYWRAASQyDWQ35KQkhBvpakDRkrvLyKkkEqIQQ5FDRJO5pn4EeA5SzmSww4LzJ6bY1Q3XOer7EazCTCthSzkC+BSSOElAI67WL6tftO1W/P6tEHFZP0QX1wAMClS5fi1taW+lRAXb35Zn7O+fPvBPCKn/yBH/hFRH6M793jY+q+pSyrDRASwIqyGCNFORSQM2SZeWRpDs0M81DqApwCKCWsFxbrVviWEiUSZBgHGbgSaQRWuWoZDo0EsMpwX8ZO67DbOWhjYLWGjwGTrkBdlWBOORZBMIOcEpq6vp9uJIQIa2VFbG0xtjMYoMLMMNZKTEAMKKxF3/dYrVZwzoGEekVt27J3/l0XL17U//Dee83jvvDcq3/90n/Gwbz9Tt+t/gFIpbZbqf3LdyOGgLM33oTUt+j6HgCjLApYrXFw+QosgKqooEkhuCBaCK2hjBmxg0MaGymSVjBnyiaKSIoyj0NW10gJIQjUeLDoJ5LvC1ojRtGMUGabDnMU5pQzfbPfVomLOeVqMsUEz7IxYk1omikKY+BSAJNG8g4hBkAphBTgnIf3AbYsUTR16ledWiwWl0H+p86f/z9izpp9UMnOP+ogqxcvXtS33347H1fx/djLv/tfK47fpayRaC+RaKJtV5gvlzBFgfX1NRRFDSbkvlzlp2P+LYPAi4/hxvMBoyA28ERDmFCWQLPIrNVABMt/pmfCPYslPBGMsdBkoJixUVe4bnNTNiJJLmyttNDQrIbre2ijYa2WDUoenpbZ8JeSYAgSc17NylN7uFkODw7h2xbdYo7F/k5aHR6o0Hf7yYWn//Nve9lv3/rUp5pbXv/6CIBf9X3f97EcV/++n88/37VtRPJKkaLrHv4wJCfftXc95os52naF6x72CJw4dRqrq7uDJmvYZMuKmwjaWJnvKME+DhzVgfpOJIvwxGJEoyxF55Sk3bAGdjaBbWpwAvp9IadTBihzbnOIBiGclQeCiDMk9Mt5BC/bKZ8STF2jrhpoL74av1pKJTMwSZSWg8pYdMFzF2L0TKZ33csWv//6bz538WLK0GZ+qOL4CH6dP38+5iczXbp0SV26dAmfsDb5gT9dLTaZ+f9KIQEZ/+BDQOd6RO+w7FqcWN/AZDoFs0BxEBVizDJrTmOC+vGKZNSDZeumzClSnpvk5DcoqWyIsp2bUGqFthc4jlWMQhmRe7scEWE0FBSUAhbzQ+y5DnVZoKwqcMr4PbliRakaA4wxEn1IEG5rBgOnlND3DiFGFGWJ2At/hIVpcZmL5h4AuO1TPzXx62/DpYvn9XPOf/Xbfut7/92L37W7cybuH/wvzrexXy01X7uMwlZIkRFiglcak7Nnsb6xgb5thSnCecXJIgm3w7Ao8aiZIZVnEsNBnABGGNWyg2Z3ZLpqBT2dApMaHgSlgagUwBEUU84EZnAU57JKjKgJMBopxDFzJfIQ2OSQtAZrg6A1rJmAwxzGlgghYLXqoJXGZH0dURm4GJNXCkGx6bv+FzrHrzh38WK6cOECbePBF53wUVdxvL/PYAugmy9eNIv3vOffxr7/v1yIihWSIlJ9cGgzyYpAOH3yJCaTyf30HGNaWO63KRvKKOd4cOI8cBsTiWVDo7XY6pUeHZtggtIGjhn7vcMqBGjSWK8n2GjqQc8oZXlKiMmhKEqsrU1hlIJ3ncCWc25tWdZ5BZxgrJXB4ghlFtm7NgbtqkPyAdE5LPZ3cbBzLcL1ul20rzrxCf/w+efOnfPHVt/gixc1nT8ff/mbXvqJewcH/99id+ex1+69O3FMiooCs40TWDt5EidvfBiazU30QYRhyIn0gIiqFEie2KSglRkHxKNYazAKEmc7/JABa5AX",
        "JLJZKSzK9Zmsbq0B+4jltR3ErhNWR1YA0zHIsVIGlNskZYRN6roOfdfCeQe2Bs3mKRRliVprmNUKKsaBCsdt23NkcFJKddFT0sTWlr9QFcW//qdf8SXvzrGmD8q8Ff3QuQHctrVFT3jxi+Mvvu51tz77cz/XEKen9s4jJk7WWmWskTUciXLQZnDywIoYLN44RjQ/CgeKSCGAM7NDKhMgQdaJ+VmbD4Q0qiyJCLU1mBYW08KgJAInWWcG5yT+ASKCMoowaRrEEHB4cABjLApbiCQ8P7VjiHkrlBEABFgleazOORBUxvcFhK5nyHapJ8Uv+5KvfPGfADC33HLLUZjTpUv8xle+0D71G77/7n/+tM/aKar66etrG2Zt8yROnrmOTpy9HpPpGqLzmO/tASEgtC36xRIpeHCKYxqbIkCrwVOTEL2XfJMsHU8xIvoewTtwFI4rclxkYkbkCGWkZeAYEFZLLHd24RdL2SylkClgUXCN3iNm1WuKcYhmQmLxyHTeg8oKKAuYqgaRgu97ocAFzy6mFEHwkZVPrNgY9in+SWL+DlVufNunvvB5l3mLFd1CD9qQJvPQsSH6j+xe5Cc89anf9pbXv97WRC+NIWoGJaOssqXBpBaqN2fsHY22bs5YjkHIlfvwXIFohXH+oYY8kJCQNGcZeoT0TxidqlAKScskVrgeagTRlNZIxmlRwHUdDvb20C2XqOpK5hxKZzevGM6iFXDOsu9hrUUzaaAgURMC/GTYwsB1PULwsNYmO53qfR/+YFKdel0+2/7KTfCkF74y8AtfSbhw28Vfal77Saqw/zKFGLU2KqVEMUSZCYHGWQMSIyQG+wguLbQ2CDGDj7UwQ1NMQMptSV6TMgKQ0QhaG5Ay0GzBmaweOkZ0kvbmOydCtqFqUQqJBSUonpuUZypanM22AFkLVgouBiQilFUFW5QCfQqRVWImrdh71hpJc2L0KVxzMfxxY4vXbGxu/LdPfsHz3jXIAGibHtTJbg+1KsdeeW2GN77xjeb2N7zhqymmfwtFG56lbUkxZrbloLsAGEMKev4wSY2K9EFwtGxXaF0/ovrqskJdlNk3MRwmA3owS9iz7R7jIE8LVMYWGehDiDGgazsobVCWJZRR91u/Nk2TW4I4aiKICLPZDEopLJdLFIVFUdVCcncO7fwwsetUt1ztcOLnP+ervuq1H8wSPoBqfvU7v/PkYrn/YwbmC3rvmMAsqvCcFj+QxlhlgVdu16wF5cArCaySg4PygcZDFqxiQOsRlKyNBWmR6qVwJA0fA68GVmn2BxEGEBIjhITgHZAY2hiQNoikkKxmqmouZ2uoJmsgZch7j9JYqoxGN9/DYn9vpZV5U6HM66wtfmN2ZvZnTz5//mD4LB6Mg9CHKo4PdYpm5+358+fTpUuXXvGff+D/eUfXLr/bGPNoKJWqsoQiUmEkcDukGMY8j8Q8OmkZsnZduRXu3d0RbH8eRBZa47qNTdRFkQeBORtkcHHmC5xBI++DmaGVYWMsy9+jc+eToLWFIkWFLhQAFLbIEmse5ys+hPykICzmi6x/kAzalFOMXNcn3zsdfbhHl9VLnvmCF7z2Q2kQiPIU4pu+aee3X/7yF+4tDnYR6QXMoBRjZIYyikhrqYJk1T2sr3NyGuesiCCqWaRMARscsCmNNDXKwq+UougyEkMzjayPjPWBUiypcVE+UZV5r3LgOqQQGZyYU+QET1xYxbqguq5o7cRJaFWhKEtwAnZ3rqZ2Pr8z9qvfNLZ8DZH//c/6mq+8OnwGt956q7ntttvSg3We8dDB8eEfHjmTh37xJ77/e66ELv7fYP+U2PfQtghGG2WsJaWJmMwYV3iUMsYIzEhMsIowW9sQnimy7Dkl4UAUpfg2kiS9I6se87McREo0SxwTJ0ZUXnnXKSQ5HLQpZbsQI5ACqnIWU0q0XC6ISIlgKVvxZ7MZYghoVy2C86ibiq0t2AeP+f6eKL2ZTd+17yKlvuILX/CCX7948aImog/pr6DsE6KXvvQKX7z4L/7bn7zp9zvvvlEb88jgPWLiSCCltCYkiGoziXdEgpaiDG7LQjionaTvceIjahfE/cpJgVX2p6SMUswOVhH88tGmJR8kRhsoUhxd5N51yflAHIJSYKWNAVmNpBWHlFzfdYfLw8U9yvT3ln11Xz2ZXFmfTt5ybdX/7jNuOHUX5a3cxXPnNM6dw+2338633HJL+Ki7Tx46Kj7oSwFIr/rRn35EO999qevbL1ZEm1lMxNCUSCMLvAlaaVJaQwHwYIS8ip2vWrS9y9xKQq0NTkwn0EaDg7Q/iSOHGJFCzieR4QcUQRVGfC5933EIfu5i2NdsdrUpDqytpoqoKpt6bbax9rCubXEwn8MYy/VkSnXdcFkW0Jp4f2eXYohCAFAKtVRQWC4WIKVRFsV+UuZrn/H85/74xYsX9blz59Jfhx9xnK/5q9/6rU9crBZfn1J4NkC1j8zKGCZlFQ3znxTBUZLpqrUZWBFcuwK3LkOgMyPUGllfa/HtgDJmUGsobXKmiqhHhxzYNMYrACDmGBMUM6XgRXwms9gd0vZOqos/VJV5h9L1vajsX9rZ7D1n1g72nnL+JX8l4jGLubD9UZZO/9DB8dd8Df09M6v//P3f/6nRxy/ywX0GEj/aGAs22TQmLkompXmQd0MRJQZCZOqCh899fl0UPC0rAbAzk1EDUSMTq4Rvmclh/F4ienOK4c9S8Hd2rntPT+E+U9T7pZq0hZo0VVPr0O5t9sG9IIb0+THGG4m0Jq1DUZZKKzJ918F5H601rbEWRJSUUleCC38SffyLyWxmm+n0t84879wvPQkI75Ne/9eaE50/f15dunQpvuXixeLOP/ujz0+R/2VIeKopaqAsobWW7CYk8qslkheNSfQOlF3HI6oxHxygIexpEMrldSrJYQwcOVmR3b0+hOScB4GUjx6UcGcI/m0p8TuM1XfW9eTPCoN3PH17+74P9L1cuHBhvEc+2g+Lhw6Ov8HhceHCBc5tjP7ZH/7+j6EVP8VF/0kc4hMi+DHG2jPGWiFm52FgDFG4mSBORwoCUlqRIYWiMJlPKpNVTWrFKs2Nol2j7V9qo9/AnH6pueERdz7taU9bfqj3eeutt5rdt771Y5fOfVwKbGJKHZSqwKnRmoiZFwD2y7JEPZl0sevuTidPvvfcuXNdbs3+1mzfF8+d0+ezjfxXXvGKE6vDw/O9C1+etHpyVVWyHk6cYtcyvJOqjXKYRKahIbNSyRhQHvxyLhWEbKZHForYhiKnlJgBjinJH8mAD+FtStEPda775bPqhns/+7u/fsnM9/v53nzHHYRz5wAAt99+O1+4cIGH1vWhO+Chg+N/aONy24UL+pbt7fv1s7/0Qz+0ec37Ryvgn2itn+p8/zhKaTP4uJ5SagAUAJFY1VVev3BMRAsA7yTCH1hT3jldm122Vl9hna5t1Gs76uTJnVtuuWVxv4v75pvp9tt/kG6+4wzf/vjHjxf0BQC4+WYa+u+/4TaJ/7aDhAZ17qDW/bXv+I6zu6vVF6YYvyiG9OSCaEIpgYMHgxOTSnQkMSOltJC48uHB+b8xMzQATonHSajUIYicdMqHcUxpl0hd0qX93udsb7/t2EmhLt58M+HSJdz++Mfzhe1tpo/CGMeHDo6/48+Mt7bowvspXS++5S2FftObzqDvN2KMJ4norA/huhTcyRTSlMiSUurQFPZuXZR3FQZv/4Iv+7K/PP70e98bD7hAwIUP92Ye39uHel0AgAsXkA+Ko4ns/6SK7Xip/1sve9nmvOs+ufP+02LffwrF+FgmOqG1yVPOPODMIdK2aUBlNSIBECJH15OKEVopJEjMgxNs4n5ifleh9RumVfXqz/vWb72NiHJMI4DtC5yNAQ8dFA8dHH+Phwgzhj74b9IDv28fLffzBf6bzhge0C0foLC1db/P6bdf/vIzO/v7j/MhfAIzfxxYPVIxn0qcpglcBCalCwszWy+MVjNmNCkGFZcrRynuEONdvXfvSorujgjvUVB3bJTlnZ//nd95d/4ASdbAD7UcDx0cD+B25sKFC3TzzTdT7pXpUwFcvflmvv3221k6ipvp9OnTdNtttwFAGmYnH20zo5tzq3D+GE6PmdXtP/iDzX0HYcJub+IdqggohwKYFXVR2tMppJvgu4IYVy2lO9uFevfjyn6eiW/j69y5c/rcuXM4d/58eqgN+dt//f+Cgy5uU9TPTAAAAABJRU5ErkJggg==",
    })},
    }

    local B64 = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local function decode(data)
    do local __r = _G.__EllaB64Native_MAIN and _G.__EllaB64Native_MAIN(data); if __r then return __r end end
        local lookup = {}
        for i = 1, 64 do lookup[string.byte(B64, i)] = i - 1 end
        data = string.gsub(data, "[^%w%+/]", "")
        local out, n = {}, 0
        for i = 1, #data, 4 do
            local c1, c2, c3, c4 = string.byte(data, i, i + 3)
            local a, b = lookup[c1], lookup[c2]
            local c = c3 and lookup[c3] or nil
            local d = c4 and lookup[c4] or nil
            local v = a * 262144 + b * 4096 + (c or 0) * 64 + (d or 0)
            n = n + 1
            if c and d then
                out[n] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256, v % 256)
            elseif c then
                out[n] = string.char(math.floor(v / 65536) % 256, math.floor(v / 256) % 256)
            else
                out[n] = string.char(math.floor(v / 65536) % 256)
            end
        end
        return table.concat(out)
    end

    local gca = getcustomasset or getsynasset

    -- the pictures live INSIDE the menu (bottom-right corner, left of the pink resize circle),
    -- so they move, scale and hide with it
    local host = WindowOuterBorder:FindFirstChild("MainBody", true) or WindowOuterBorder

    -- small size: 46px tall
    local PLUSH_H = 46
    local bunnyW = math.floor(PLUSH_H * PLUSH.bunnies.w / PLUSH.bunnies.h)
    local function makeImg(key)
        local info = PLUSH[key]
        local img = Instance.new("ImageLabel")
        img.Name = "Plush_" .. key
        img.BackgroundTransparency = 1
        img.BorderSizePixel = 0
        img.ScaleType = Enum.ScaleType.Fit
        img.Active = false -- clicks / dragging pass straight through to the menu
        img.AnchorPoint = Vector2.new(1, 1)
        local h = (key == "bear") and 40 or PLUSH_H      -- bear fits the 58px header
        img.Size = UDim2.fromOffset(math.floor(h * info.w / info.h), h)
        if key == "bear" then
            img.AnchorPoint = Vector2.new(1, 0.5)
            img.Position = UDim2.new(1, -200, 0, 29)                 -- bear: top-right, left of the date
        else
            img.Position = UDim2.new(1, -42, 1, -10)                 -- bunnies: next to the pink resize circle
        end
        img.ZIndex = 95
        img.Visible = false
        img.Parent = host
        return img
    end
    local imgs = {bear = makeImg("bear"), bunnies = makeImg("bunnies")}
    local ready = {}

    -- write the pictures once, then load them (done in the background so the menu opens fast)
    task.spawn(function()
        if not (writefile and gca) then return end
        for key, info in pairs(PLUSH) do
            local ok, asset = pcall(function()
                local exists = isfile and isfile(info.file)
                if not exists then writefile(info.file, decode(info.b64)) end
                return gca(info.file)
            end)
            if ok and asset and asset ~= "" then
                imgs[key].Image = asset
                ready[key] = true
            end
            task.wait()
        end
    end)

    -- show/hide only (position is fixed in the corner); also cleans up when the script is re-run
    task.spawn(function()
        while true do
            if __EllaRun ~= _G.__EllaRunId_MAIN then
                for _, img in pairs(imgs) do pcall(function() img:Destroy() end) end
                return
            end
            for key, img in pairs(imgs) do
                img.Visible = (_G.SidePlushImages and ready[key]) and true or false
            end
            -- keep the bear on the right of the header, just left of the date text, however wide it is
            pcall(function()
                local dateW = 150
                if DateText and DateText.TextBounds.X > 0 then dateW = DateText.TextBounds.X end
                imgs.bear.Position = UDim2.new(1, -(42 + dateW + 8), 0, 29)
            end)
            task.wait(0.25)
        end
    end)
end
-- ============ END PLUSH IMAGES ============

Players.PlayerRemoving:Connect(function(player)
    if Camlock.Target == player then DisableCamlock() end
end)

LocalPlayer.CharacterAdded:Connect(function()
    DisableCamlock()
    if headlessActive then
        local char = LocalPlayer.Character
        if char then
            local head = char:WaitForChild("Head", 5)
            if head then head.Transparency = 1 end
        end
    end
end)

-- Speed: re-apply every frame (Da Hood resets WalkSpeed often)
_speedHum = nil
end -- [scope]
LocalPlayer.CharacterAdded:Connect(function(char)
    _speedHum = nil
    task.defer(function()
        if not (_G.EllaSpeedMaster and _G.EllaSpeedActive) then return end
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            _speedHum = hum
            hum.WalkSpeed = tonumber(_G.EllaSpeedValue) or 16
        end
    end)
end)
RunService.Heartbeat:Connect(function()
    if __EllaRun ~= _G.__EllaRunId_MAIN then return end
    if not (_G.EllaSpeedMaster and _G.EllaSpeedActive) then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = _speedHum
    if not hum or hum.Parent ~= char then
        hum = char:FindFirstChildOfClass("Humanoid")
        _speedHum = hum
    end
    if not hum then return end
    local target = tonumber(_G.EllaSpeedValue) or 16
    if target < 16 then target = 16 end
    -- always set (game scripts overwrite WalkSpeed constantly)
    hum.WalkSpeed = target
end)
RunService.RenderStepped:Connect(function()
    if __EllaRun ~= _G.__EllaRunId_MAIN then return end
    if not (_G.EllaSpeedMaster and _G.EllaSpeedActive) then return end
    local hum = _speedHum
    if hum and hum.Parent then
        local target = tonumber(_G.EllaSpeedValue) or 16
        if target < 16 then target = 16 end
        hum.WalkSpeed = target
    end
end)


-- ============ JUMP POWER ============
do
    local DEFAULT_JUMP_POWER = 50
    local boosted = false
    local function jumpParts()
        local c = LocalPlayer.Character
        local h = c and c:FindFirstChildOfClass("Humanoid")
        local r = c and c:FindFirstChild("HumanoidRootPart")
        return h, r
    end
    local function active()
        return _G.EllaJumpMaster and _G.EllaJumpActive
    end
    _G.__ResetJump = function()
        local h = jumpParts()
        if h then
            h.UseJumpPower = true
            h.JumpPower = DEFAULT_JUMP_POWER
        end
        boosted = false
    end
    -- key toggles jump on/off
    UIS.InputBegan:Connect(function(input, gpe)
        if __EllaRun ~= _G.__EllaRunId_MAIN then return end
        if UIS:GetFocusedTextBox() then return end
        if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == _G.EllaJumpKey and _G.EllaJumpMaster then
            _G.EllaJumpActive = not _G.EllaJumpActive
            if not _G.EllaJumpActive then
                _G.__ResetJump()
                task.spawn(function()
                    for _ = 1, 10 do
                        task.wait()
                        if _G.EllaJumpActive then return end
                        _G.__ResetJump()
                    end
                end)
            end
        end
    end)
    RunService.Heartbeat:Connect(function()
        if __EllaRun ~= _G.__EllaRunId_MAIN then return end
        if not active() then return end
        local h, root = jumpParts()
        if not h or not root then return end
        local power = tonumber(_G.EllaJumpValue) or DEFAULT_JUMP_POWER
        h.UseJumpPower = true
        h.JumpPower = power
        -- the game can ignore JumpPower, so also set the launch speed directly when a jump starts
        local state = h:GetState()
        if state == Enum.HumanoidStateType.Jumping then
            if not boosted then
                boosted = true
                local v = root.AssemblyLinearVelocity
                root.AssemblyLinearVelocity = Vector3.new(v.X, power, v.Z)
            end
        elseif state ~= Enum.HumanoidStateType.Freefall then
            boosted = false
        end
    end)
    -- infinite jump: jump again in mid-air
    UIS.JumpRequest:Connect(function()
        if __EllaRun ~= _G.__EllaRunId_MAIN then return end
        if not _G.EllaInfJump or _G.AdisKilled_MAIN then return end
        local h, root = jumpParts()
        if not h or not root or h.Health <= 0 then return end
        local v = root.AssemblyLinearVelocity
        root.AssemblyLinearVelocity = Vector3.new(v.X, (_G.EllaJumpMaster and tonumber(_G.EllaJumpValue)) or DEFAULT_JUMP_POWER, v.Z)
        h:ChangeState(Enum.HumanoidStateType.Jumping)
    end)
end
-- ============ END JUMP POWER ============

RunService.Heartbeat:Connect(function()
    if _G.AntiFallEnabled and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChild("Humanoid")
        if hum and hum.Health > 1 and hum:GetState() == Enum.HumanoidStateType.FallingDown then hum:ChangeState("GettingUp") end
    end
    if _G.ForceHitFullAutoEnabled and ForceHitIsHoldingMouse and _G.ForceHitEnabled then
        local now = tick()
        if now - ForceHitLastFireTime < _G.ForceHitFireRate then return end
        ForceHitLastFireTime = now
        local char = LocalPlayer.Character
        if not char then return end
        local tool = char:FindFirstChildOfClass("Tool")
        if not tool or not table.find(ForceHitAllowedTools, tool.Name) then return end
        if _G.ForceHitMode == "Fov" then
            local part = ForceHit_GetFovTarget()
            if part then ForceHit_Fire(part) end
        elseif _G.ForceHitMode == "Manual" then
            if ForceHitHighlightTarget and ForceHitHighlightTarget.Character then
                local part = ForceHit_GetClosestPartToMouse(ForceHitHighlightTarget)
                if part then ForceHit_Fire(part) end
            end
        end
    end
end)

RunService.Heartbeat:Connect(function()
    runTriggerBot()
end)

local _espWasOn
do -- [scope]
RunService.RenderStepped:Connect(function()
    if not (_G.ForceHitEnabled and _G.ForceHitMode == "Manual") then
        if ForceHitHighlightLine and ForceHitHighlightLine.Visible then
            ForceHitHighlightLine.Visible = false
        end
        return
    end
    if _G.ForceHitEnabled and _G.ForceHitMode == "Manual" then
        if ForceHitHighlightTarget and ForceHitHighlightTarget.Character then
            local part = ForceHit_GetClosestPartToMouse(ForceHitHighlightTarget)
            if part then
                local screenPos, onScreen = cam:WorldToViewportPoint(part.Position)
                if onScreen then
                    ForceHitHighlightLine.From = EllaAimPoint()
                    ForceHitHighlightLine.To = Vector2.new(screenPos.X, screenPos.Y)
                    ForceHitHighlightLine.Visible = true
                else ForceHitHighlightLine.Visible = false end
            else ForceHitHighlightLine.Visible = false end
        else ForceHitHighlightLine.Visible = false end
    else ForceHitHighlightLine.Visible = false end
end)

local _0x9ba38e
pcall(function()
    _0x9ba38e = hookfunction(math.random, (newcclosure or function(f) return f end)(function(...)
        -- cheap checks first: math.random is called all the time, so no table / checkcaller() unless it matters
        local n = select("#", ...)
        local a1, a2 = ...
        if n == 0 or (a1 == -0.05 and a2 == 0.05) or a1 == -0.1 or a1 == -0.05 then
            if BulletSpreadSettings.Enabled and not checkcaller() then
                return _0x9ba38e(...) * (_G.BulletSpreadAmount / 100)
            end
        end
        return _0x9ba38e(...)
    end))
end)

local function createESP(plr)
    if espObjects[plr] then return end
    local box = Drawing.new("Square") box.Thickness = 1 box.Filled = false box.Color = _G.ESP_Color box.Visible = false
    local name = Drawing.new("Text") name.Size = 13 name.Center = true name.Outline = true name.Color = _G.ESP_Color name.Visible = false
    local displayName = Drawing.new("Text") displayName.Size = 13 displayName.Center = true displayName.Outline = true displayName.Color = _G.ESP_Color displayName.Visible = false
    local health = Drawing.new("Text") health.Size = 13 health.Center = false health.Outline = true health.Color = Color3.fromRGB(50, 255, 50) health.Visible = false
    local distance = Drawing.new("Text") distance.Size = 12 distance.Center = true distance.Outline = true distance.Color = Color3.fromRGB(200, 200, 200) distance.Visible = false
    local tracer = Drawing.new("Line") tracer.Thickness = 1 tracer.Color = _G.ESP_Color tracer.Visible = false
    local skeleton = {}
    espObjects[plr] = {Box = box, Name = name, DisplayName = displayName, Health = health, Distance = distance, Tracer = tracer, Skeleton = skeleton}
end

for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then createESP(p) end end
Players.PlayerAdded:Connect(function(p) if p ~= LocalPlayer then createESP(p) end end)
Players.PlayerRemoving:Connect(function(p)
    if espObjects[p] then
        espObjects[p].Box:Remove() espObjects[p].Name:Remove() if espObjects[p].DisplayName then espObjects[p].DisplayName:Remove() end espObjects[p].Health:Remove() espObjects[p].Distance:Remove() espObjects[p].Tracer:Remove()
        for _, v in pairs(espObjects[p].Skeleton) do v:Remove() end
        espObjects[p] = nil
    end
end)

fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1
fovCircle.NumSides = 60
fovCircle.Radius = _G.FOV_RADIUS
fovCircle.Filled = false
fovCircle.Color = ColorPresets[_G.CurrentTheme].AccentColor
fovCircle.Visible = false

hcFovCircle = Drawing.new("Circle")
hcFovCircle.Thickness = 1
hcFovCircle.NumSides = 60
hcFovCircle.Radius = _G.HCFOVRadius
hcFovCircle.Filled = false
hcFovCircle.Color = ColorPresets[_G.CurrentTheme].AccentColor
hcFovCircle.Visible = false

-- setfpscap once (calling it every frame tanks FPS)
-- FPS cap: 0 - 1000 (default 240, 0 = no limit) (works with every common executor name)
_G.__EllaSetFps_MAIN = function(v)
    v = math.clamp(math.floor((tonumber(v) or 0) + 0.5), 0, 1000)
    _G.FPSTarget = v
    for _, fn in ipairs({
        function() return setfpscap end,
        function() return set_fps_cap end,
        function() return syn and syn.set_fps_cap end,
        function() return fps_cap and fps_cap.set end,
    }) do
        local ok, f = pcall(fn)
        if ok and type(f) == "function" then
            if pcall(f, v) then return true end
        end
    end
    return false
end
task.spawn(function()
    task.wait(1)
    if _G.FPSUnlocker then pcall(_G.__EllaSetFps_MAIN, _G.FPSTarget or 240) end
end)

_espWasOn = false
end -- [scope]
RunService.RenderStepped:Connect(function()
    -- FOV display toggles work independently of whether aim is enabled.
    local showAnyFov = (_G.ShowFOV and (_G.FOV_RADIUS or 0) > 0)
        or (_G.HCShowFOV and (_G.HCFOVRadius or 0) > 0)
    if showAnyFov then
        -- Use the live cursor position instead of the screen center.
        -- EllaAimPoint() adapts to different window and screen sizes.
        local cursorPos = EllaAimPoint()
        local accent = (ColorPresets[_G.CurrentTheme] or ColorPresets["Cinnamoroll"]).AccentColor
        if (_G.CurrentTheme == "Pink Leopard" or _G.CurrentTheme == "Angel Lace") then accent = Color3.fromRGB(0, 0, 0) end

        fovCircle.Radius = math.max(0, tonumber(_G.FOV_RADIUS) or 0)
        hcFovCircle.Radius = math.max(0, tonumber(_G.HCFOVRadius) or 0)

        fovCircle.Color = accent
        hcFovCircle.Color = accent

        fovCircle.Position = cursorPos
        hcFovCircle.Position = cursorPos
    end
    fovCircle.Visible = _G.ShowFOV and (_G.FOV_RADIUS or 0) > 0
    hcFovCircle.Visible = _G.HCShowFOV and (_G.HCFOVRadius or 0) > 0

    if _G.FlamelockEnabled and _G.FlameActive then
        -- If Right Click mode is enabled, automatically stop when the Flame gun is no longer equipped.
        if _G.FlameRightClick and not IsFlameGunEquipped() then
            _G.FlameActive = false
            flameTargetPart = nil
        end

        -- target died: drop it and look for a living one
        if flameTargetPart and flameTargetPart.Parent then
            local th = flameTargetPart.Parent:FindFirstChildOfClass("Humanoid")
            if not th or th.Health <= 0 then flameTargetPart = nil end
        end
        if not flameTargetPart or not flameTargetPart.Parent then
            local target = getFlameTarget()
            if target then
                flameTargetPart = target
            else
                _G.FlameActive = false
            end
        end
        if flameTargetPart and flameTargetPart.Parent then
            local targetPlayer = Players:GetPlayerFromCharacter(flameTargetPart.Parent)
            if targetPlayer and not (_G.Whitelist and _G.Whitelist[targetPlayer.UserId]) then
                local predPos = flameTargetPart.Position + (flameTargetPart.Velocity * _G.FlamePrediction)
                local offsetPos = predPos + (cam.CFrame.RightVector * _G.FlameLeftOffset) + Vector3.new(0, _G.FlameUpOffset, 0)
                local sp, on = cam:WorldToViewportPoint(offsetPos)
                if on then
                    local isTouch = _G.MobileMode == true or (UIS.TouchEnabled and not UIS.MouseEnabled) or not mousemoverel
                    if isTouch then
                        -- phone: turn the camera toward the target (0 smoothness = full lock)
                        local sm = tonumber(_G.FlameSmoothness) or 0
                        if sm <= 0 then sm = 1 end
                        cam.CFrame = cam.CFrame:Lerp(CFrame.new(cam.CFrame.Position, offsetPos), math.clamp(sm, 0.05, 1))
                    else
                        local deltaX = (sp.X - EllaAimPoint().X) * _G.FlameSmoothness
                        local deltaY = (sp.Y - EllaAimPoint().Y) * _G.FlameSmoothness
                        mousemoverel(deltaX, deltaY)
                    end
                end
            else
                flameTargetPart = nil
                _G.FlameActive = false
            end
        end
    end

    -- Skip expensive ESP work when fully disabled
    local espOn = _G.ESP_Enabled and (_G.ESP_Boxes or _G.ESP_Names or _G.ESP_DisplayNames or _G.ESP_Health or _G.ESP_Distance or _G.ESP_Tracer or _G.ESP_Skeleton)
    if _G.__EllaUseGuiESP_MAIN and _G.__EllaUseGuiESP_MAIN() then espOn = false end -- GUI ESP (mobile) draws instead
    if not espOn then
        if _espWasOn then
            for _, objs in pairs(espObjects) do
                if objs.Box then objs.Box.Visible = false end
                if objs.Name then objs.Name.Visible = false end
                if objs.DisplayName then objs.DisplayName.Visible = false end
                if objs.Health then objs.Health.Visible = false end
                if objs.Distance then objs.Distance.Visible = false end
                if objs.Tracer then objs.Tracer.Visible = false end
                if objs.Skeleton then
                    for _, line in pairs(objs.Skeleton) do line.Visible = false end
                end
            end
            _espWasOn = false
        end
        return
    end
    _espWasOn = true

    for plr, objs in pairs(espObjects) do
        local isWhitelisted = _G.Whitelist and _G.Whitelist[plr.UserId] or false
        if _G.ESP_Enabled and plr.Character and plr.Character:FindFirstChild("HumanoidRootPart") and not isWhitelisted then
            local char = plr.Character local hrp = char.HumanoidRootPart local hum = char:FindFirstChild("Humanoid")
            local rootPos, onScreen = cam:WorldToViewportPoint(hrp.Position)
            if onScreen and hum and hum.Health > 0 then
                local head = char:FindFirstChild("Head") or hrp
                local headPos = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                local legPos = cam:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3, 0))
                local boxHeight = math.abs(headPos.Y - legPos.Y)
                local boxWidth = math.max(8, boxHeight * 0.5)
                local topLeft = Vector2.new(rootPos.X - boxWidth / 2, headPos.Y)
                if _G.ESP_Boxes then
                    objs.Box.Size = Vector2.new(boxWidth, boxHeight) objs.Box.Position = topLeft objs.Box.Color = _G.ESP_Color objs.Box.Visible = true
                else objs.Box.Visible = false end
                if _G.ESP_Names and _G.ESP_DisplayNames then
                    -- Display name on top, username under it
                    if objs.DisplayName then
                        objs.DisplayName.Position = Vector2.new(rootPos.X, topLeft.Y - 30)
                        objs.DisplayName.Text = plr.DisplayName
                        objs.DisplayName.Color = _G.ESP_Color
                        objs.DisplayName.Visible = true
                    end
                    objs.Name.Position = Vector2.new(rootPos.X, topLeft.Y - 16)
                    objs.Name.Text = plr.Name
                    objs.Name.Color = _G.ESP_Color
                    objs.Name.Visible = true
                elseif _G.ESP_Names then
                    objs.Name.Position = Vector2.new(rootPos.X, topLeft.Y - 16)
                    objs.Name.Text = plr.Name
                    objs.Name.Color = _G.ESP_Color
                    objs.Name.Visible = true
                    if objs.DisplayName then objs.DisplayName.Visible = false end
                elseif _G.ESP_DisplayNames then
                    objs.Name.Visible = false
                    if objs.DisplayName then
                        objs.DisplayName.Position = Vector2.new(rootPos.X, topLeft.Y - 16)
                        objs.DisplayName.Text = plr.DisplayName
                        objs.DisplayName.Color = _G.ESP_Color
                        objs.DisplayName.Visible = true
                    end
                else
                    objs.Name.Visible = false
                    if objs.DisplayName then objs.DisplayName.Visible = false end
                end
                if _G.ESP_Health then
                    local healthPercent = hum.Health / hum.MaxHealth
                    objs.Health.Position = Vector2.new(topLeft.X - 24, topLeft.Y) 
                    objs.Health.Text = tostring(math.floor(healthPercent * 100)) .. "%" 
                    objs.Health.Color = healthPercent > 0.5 and Color3.fromRGB(50, 255, 50) or (healthPercent > 0.25 and Color3.fromRGB(255, 255, 0) or Color3.fromRGB(255, 50, 50))
                    objs.Health.Visible = true
                else objs.Health.Visible = false end
                if _G.ESP_Distance then
                    local dist = math.floor((LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and (LocalPlayer.Character.HumanoidRootPart.Position - hrp.Position).Magnitude) or 0)
                    objs.Distance.Position = Vector2.new(rootPos.X, topLeft.Y + boxHeight + 4) 
                    objs.Distance.Text = tostring(dist) .. " studs" 
                    objs.Distance.Color = _G.ESP_Color
                    objs.Distance.Visible = true
                else objs.Distance.Visible = false end
                if _G.ESP_Tracer then
                    objs.Tracer.From = Vector2.new(cam.ViewportSize.X / 2, cam.ViewportSize.Y) 
                    objs.Tracer.To = Vector2.new(rootPos.X, rootPos.Y) 
                    objs.Tracer.Color = _G.ESP_Color 
                    objs.Tracer.Visible = true
                else objs.Tracer.Visible = false end
                if _G.ESP_Skeleton then
                    for _, conn in ipairs(boneConnections) do
                        local part1 = char:FindFirstChild(conn[1]) local part2 = char:FindFirstChild(conn[2])
                        if part1 and part2 then
                            local p1, on1 = cam:WorldToViewportPoint(part1.Position)
                            local p2, on2 = cam:WorldToViewportPoint(part2.Position)
                            if on1 and on2 then
                                if not objs.Skeleton[conn[1] .. conn[2]] then
                                    objs.Skeleton[conn[1] .. conn[2]] = Drawing.new("Line")
                                    objs.Skeleton[conn[1] .. conn[2]].Thickness = 1.5
                                    objs.Skeleton[conn[1] .. conn[2]].Transparency = 0.6
                                end
                                local line = objs.Skeleton[conn[1] .. conn[2]]
                                line.From = Vector2.new(p1.X, p1.Y) line.To = Vector2.new(p2.X, p2.Y) line.Color = _G.ESP_Color line.Visible = true
                            end
                        end
                    end
                else
                    for _, line in pairs(objs.Skeleton) do line.Visible = false end
                end
            else
                objs.Box.Visible = false objs.Name.Visible = false if objs.DisplayName then objs.DisplayName.Visible = false end objs.Health.Visible = false objs.Distance.Visible = false objs.Tracer.Visible = false
                for _, line in pairs(objs.Skeleton) do line.Visible = false end
            end
        else
            if espObjects[plr] then
                espObjects[plr].Box.Visible = false espObjects[plr].Name.Visible = false if espObjects[plr].DisplayName then espObjects[plr].DisplayName.Visible = false end espObjects[plr].Health.Visible = false espObjects[plr].Distance.Visible = false espObjects[plr].Tracer.Visible = false
                for _, line in pairs(espObjects[plr].Skeleton) do line.Visible = false end
            end
        end
    end
end)

local SaveConfig, LoadConfig, DeleteConfig, GetConfigs, configNameInput, selectedConfig, whitelistSearchText, skinConfig
local knifeData, skinToolRegistry, knifeSkins
do -- [scope]
function SaveConfig(configName)
    if not isfolder("adis_configs") then makefolder("adis_configs") end
    local configData = {}
    for k, v in pairs(_G) do
        if type(k) == "string" and k ~= "Whitelist" and type(v) ~= "function" and type(v) ~= "table" and type(v) ~= "userdata" then
            configData[k] = v
        end
    end
    configData.Whitelist = _G.Whitelist
    local json = game:GetService("HttpService"):JSONEncode(configData)
    writefile("adis_configs/" .. configName .. ".json", json)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "surjgery.UI", Text = "Config saved: " .. configName, Duration = 3 })
    end)
end

function LoadConfig(configName)
    local path = "adis_configs/" .. configName .. ".json"
    if not isfile(path) then return false end
    local json = readfile(path)
    local configData = game:GetService("HttpService"):JSONDecode(json)
    for k, v in pairs(configData) do
        if type(k) == "string" and (string.find(k, "^__Ella") or string.find(k, "^AdisKilled")
            or string.find(k, "^UIVisible") or string.find(k, "^EllaKill")) then
            -- internal state of the running script: never restored from a file
        elseif k ~= "Whitelist" then
            _G[k] = v
        else
            for uid, val in pairs(v) do _G.Whitelist[uid] = val end
        end
    end
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", { Title = "surjgery.UI", Text = "Config loaded: " .. configName, Duration = 3 })
    end)
    return true
end

function DeleteConfig(configName)
    local path = "adis_configs/" .. configName .. ".json"
    if isfile(path) then delfile(path) return true end
    return false
end

function GetConfigs()
    if not isfolder("adis_configs") then makefolder("adis_configs") return {} end
    local files = listfiles("adis_configs")
    local configs = {}
    for _, filePath in ipairs(files) do
        local name = filePath:match("adis_configs[/\\](.+)%.json$")
        if name then table.insert(configs, name) end
    end
    return configs
end

configNameInput = ""
selectedConfig = nil

whitelistSearchText = ""

shared.Glory = shared.Glory or {skins = {enabled = true, weapons = {
    ["[Knife]"] = "",
    ["[TacticalShotgun]"] = "",
    ["[Shotgun]"] = "",
    ["[Revolver]"] = "",
    ["[Double-Barrel SG]"] = "",
    ["[LMG]"] = "",
}}}
if not shared.Glory.skins.weapons["[Knife]"] then shared.Glory.skins.weapons["[Knife]"] = "" end
if not shared.Glory.skins.weapons["[TacticalShotgun]"] then shared.Glory.skins.weapons["[TacticalShotgun]"] = "" end
if not shared.Glory.skins.weapons["[Shotgun]"] then shared.Glory.skins.weapons["[Shotgun]"] = "" end
if not shared.Glory.skins.weapons["[Revolver]"] then shared.Glory.skins.weapons["[Revolver]"] = "" end
if not shared.Glory.skins.weapons["[Double-Barrel SG]"] then shared.Glory.skins.weapons["[Double-Barrel SG]"] = "" end
if not shared.Glory.skins.weapons["[LMG]"] then shared.Glory.skins.weapons["[LMG]"] = "" end
skinConfig = shared.Glory
skinConfig.skins.enabled = true -- Skins Enabled starts ON
knifeData = {}
skinToolRegistry = {}
local selectedSkin = nil

knifeSkins = {
    ["Golden Age Tanto"] = {soundid = "rbxassetid://5917819099", animationid = "rbxassetid://13473404819", positionoffset = Vector3.new(0, -0.20, -1.2), rotationoffset = Vector3.new(90, 263.7, 180)},
    ["GPO-Knife"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["GPO-Knife Prestige"] = {soundid = "rbxassetid://4604390759", animationid = "rbxassetid://14014278925", positionoffset = Vector3.new(0, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90)},
    ["Heaven"] = {soundid = "rbxassetid://14489860007", animationid = "rbxassetid://14500266726", positionoffset = Vector3.new(-0.02, -0.82, 0.20), rotationoffset = Vector3.new(64.42, 3.79, 0)},
    ["Love Kukri"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.14, 0.14, -1.62), rotationoffset = Vector3.new(-90, 180, -4.97), particle = true, textureid = "rbxassetid://12124159284"},
    ["Purple Dagger"] = {soundid = "rbxassetid://17822743153", animationid = "rbxassetid://17824999722", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Blue Dagger"] = {soundid = "rbxassetid://17822737046", animationid = "rbxassetid://17824995184", positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Green Dagger"] = {soundid = "rbxassetid://17822741762", animationid = "rbxassetid://17825004320", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Red Dagger"] = {soundid = "rbxassetid://17822952417", animationid = "rbxassetid://17825008844", positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Portal"] = {soundid = "rbxassetid://16058846352", animationid = "rbxassetid://16058633881", positionoffset = Vector3.new(-0.13, -0.35, -0.57), rotationoffset = Vector3.new(89.05, 96.63, 180)},
    ["Emerald Butterfly"] = {soundid = "rbxassetid://14931902491", animationid = "rbxassetid://14918231706", positionoffset = Vector3.new(-0.02, -0.30, -0.65), rotationoffset = Vector3.new(180, 90.95, 180)},
    ["Boy"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789158908", positionoffset = Vector3.new(-0.02, -0.09, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180)},
    ["Girl"] = {soundid = "rbxassetid://18765078331", animationid = "rbxassetid://18789162944", positionoffset = Vector3.new(-0.02, -0.16, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180)},
    ["Dragon"] = {soundid = "rbxassetid://14217789230", animationid = "rbxassetid://14217804400", positionoffset = Vector3.new(-0.02, -0.32, -0.98), rotationoffset = Vector3.new(89.05, 90.95, 180)},
    ["Void"] = {soundid = "rbxassetid://14756591763", animationid = "rbxassetid://14774699952", positionoffset = Vector3.new(-0.02, -0.22, -0.85), rotationoffset = Vector3.new(180, 90.95, 180)},
    ["Wild West"] = {soundid = "rbxassetid://16058689026", animationid = "rbxassetid://16058148839", positionoffset = Vector3.new(-0.02, -0.24, -1.15), rotationoffset = Vector3.new(-91.89, 90.95, 180)},
    ["Iced Out"] = {soundid = "rbxassetid://14924261405", animationid = "rbxassetid://18465353361", positionoffset = Vector3.new(0.02, -0.08, 0.99), rotationoffset = Vector3.new(180, -90.95, -180)},
    ["Reptile"] = {soundid = "rbxassetid://18765103349", animationid = "rbxassetid://18788955930", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90, -180)},
    ["Emerald"] = {soundid = "", animationid = "", positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90, 108)},
    ["Ribbon"] = {soundid = "rbxassetid://130974579277249", animationid = "rbxassetid://124102609796063", positionoffset = Vector3.new(0.02, -0.25, -0.05), rotationoffset = Vector3.new(90, 0, 180)},
    -- ===== extra knife skins taken from the first script (attach to the knife like the game does) =====
    ["Aqua"] = {mode = "default", cframe = CFrame.new(-0.07, -0.02, 0.1517, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://120409512712051", soundid = "rbxassetid://84642692518580", slashanim = nil, slashsound = nil},
    ["Arcane"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://139028207371910", soundid = "rbxassetid://129087599712749", slashanim = nil, slashsound = nil},
    ["Balloon"] = {mode = "default", cframe = CFrame.new(-0.707, 0.1097, -0.0029, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://124182131683316", soundid = "rbxassetid://89720981671799", slashanim = "rbxassetid://81203597796654", slashsound = "rbxassetid://129057305501000"},
    ["Ban Hammer"] = {mode = "default", cframe = CFrame.new(-0.0201, -0.0473, -0.0001, 0, 1, -0.0028, 0, -0.0028, -1, -1, 0, 0), animationid = "rbxassetid://101734082455033", soundid = "rbxassetid://14924247275", slashanim = "rbxassetid://100888647843485", slashsound = "rbxassetid://6093463160"},
    ["Banana"] = {mode = "default", cframe = CFrame.new(-0.3712, -0.1312, 0.0764, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://14774469598", soundid = "rbxassetid://14756552407", slashanim = nil, slashsound = nil},
    ["Bat Sharp"] = {mode = "default", cframe = CFrame.new(0.0206, 0.0713, -0.0302, 1, 0, 0, 0, -1, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Beary"] = {mode = "default", cframe = CFrame.new(0.1, -0.08, -1.8, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://120803452531045", soundid = "rbxassetid://136847939714595", slashanim = "rbxassetid://113420665119959", slashsound = nil},
    ["Black Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Block"] = {mode = "default", cframe = CFrame.new(-0.4198, -0.0009, 0.0199, 0, 0.0028, -1, 0, 1, 0.0028, 1, 0, 0), animationid = "rbxassetid://83891936203676", soundid = "rbxassetid://82635010858802", slashanim = "rbxassetid://128758550654441", slashsound = "rbxassetid://73974031043598"},
    ["Blossom"] = {mode = "default", cframe = CFrame.new(-0.6, 0.0272, -0.1611, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://124182131683316", soundid = "rbxassetid://133518539411339", slashanim = "rbxassetid://79279285781384", slashsound = "rbxassetid://73974031043598"},
    ["Blue Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Boxcutter"] = {mode = "default", cframe = CFrame.new(0.1335, -0.0369, 0.0362, 1, 0, 0, 0, -1, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Brainrot"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://129707517947267", soundid = "rbxassetid://106928243252891", slashanim = "rbxassetid://99490339241556", slashsound = nil},
    ["Brown Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Bubu"] = {mode = "default", cframe = CFrame.new(0.006, 0.5219, 0.0138, 0, 0, -1, 1, 0, 0, 0, -1, 0), animationid = "rbxassetid://83790926034622", soundid = "rbxassetid://81061122386713", slashanim = "rbxassetid://126963929322066", slashsound = "rbxassetid://73974031043598"},
    ["Buster"] = {mode = "default", cframe = CFrame.new(0.2843, -0.008, 0.0139, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Butterfly"] = {mode = "default", cframe = CFrame.new(0.248, -0.0401, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://116059594221183", soundid = "rbxassetid://83384611555981", slashanim = "rbxassetid://123655643312020", slashsound = nil},
    ["Candy"] = {mode = "default", cframe = CFrame.new(0.8449, 0.132, -0.0134, 0, 0, -1, 0, 1, 0, 1, 0, 0), animationid = "rbxassetid://14778518400", soundid = "rbxassetid://14723246098", slashanim = nil, slashsound = nil},
    ["Candy Skewer"] = {mode = "default", cframe = CFrame.new(-0.16, 0, 0, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Cartoon"] = {mode = "default", cframe = CFrame.new(0.0095, 0.0122, 0.0054, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://14228857569", soundid = "rbxassetid://14220989455", slashanim = nil, slashsound = nil},
    ["Cat"] = {mode = "default", cframe = CFrame.new(-1.2578, 0.018, 0.0354, 0, 0, 1, 0, 1, 0, -1, 0, 0), animationid = "rbxassetid://18770149140", soundid = "rbxassetid://18699907799", slashanim = nil, slashsound = nil},
    ["Crystal Karambit"] = {mode = "default", cframe = CFrame.new(-1.5997, -0.0777, -0.0473, 0, 0.3746, -0.9272, 0, 0.9272, 0.3746, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Cupid"] = {mode = "default", cframe = CFrame.new(0.248, -0.0401, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://16288600723", soundid = "rbxassetid://16288435360", slashanim = "rbxassetid://16288592646", slashsound = nil},
    ["CyanKarambit"] = {mode = "default", cframe = CFrame.new(-0.07, -0.02, 0.1517, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://78743267434817", soundid = "rbxassetid://109954118300727", slashanim = nil, slashsound = "rbxassetid://82576270048267"},
    ["Dog"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Dual Bayonets"] = {mode = "default", cframe = CFrame.new(-0.5204, 0.0484, -0.0011, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["DualCryptos"] = {mode = "default", cframe = CFrame.new(0.1149, 0.1385, -0.0219, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Duck"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://89973862506703", soundid = "rbxassetid://133518539411339", slashanim = "rbxassetid://86919094724358", slashsound = "rbxassetid://9068554227"},
    ["Emerald-Bayonet"] = {mode = "default", cframe = CFrame.new(0.248, -0.0401, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["ETERNAL"] = {mode = "default", cframe = CFrame.new(-0.2, 0.15, 0, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Etheral"] = {mode = "default", cframe = CFrame.new(0.5409, -0.0025, 0.1248, -1, 0, 0, 0, 1, 0, 0, 0, -1), animationid = "rbxassetid://15403988048", soundid = "rbxassetid://15399804817", slashanim = "rbxassetid://15403995174", slashsound = nil},
    ["Frog"] = {mode = "default", cframe = CFrame.new(0.7638, 0.0409, -0.0497, 0.3746, 0.9272, 0, -0.9272, 0.3746, 0, 0, 0, 1), animationid = "rbxassetid://14217315548", soundid = "rbxassetid://4681191260", slashanim = nil, slashsound = nil},
    ["Galactic"] = {mode = "default", cframe = CFrame.new(-0.2615, 0.0143, 0.0307, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Galactic-Red"] = {mode = "default", cframe = CFrame.new(-0.2615, 0.0143, 0.0307, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Galaxy Karambit"] = {mode = "default", cframe = CFrame.new(-1.2811, -0.0814, -0.0313, -0.342, -0.9397, 0, -0.9397, 0.342, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["GingerBread"] = {mode = "default", cframe = CFrame.new(0.3, 0, 0, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Golden"] = {mode = "default", cframe = CFrame.new(0.2692, 0.0061, -0.0048, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Gothic"] = {mode = "default", cframe = CFrame.new(-0.1401, 0.0152, 0.0016, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://17602480739", soundid = "rbxassetid://17602203736", slashanim = "rbxassetid://17602483730", slashsound = nil},
    ["GPOII"] = {mode = "default", cframe = CFrame.new(0.248, -0.0401, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://129585735985577", soundid = "rbxassetid://979751563", slashanim = nil, slashsound = nil},
    ["Green Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Grumpy"] = {mode = "default", cframe = CFrame.new(-0.0426, -0.0865, 0.0101, 0.0028, 1, 0, 1, -0.0028, 0, 0, 0, -1), animationid = "rbxassetid://107525512952804", soundid = "rbxassetid://137420515715273", slashanim = nil, slashsound = nil},
    ["Halloween 26"] = {mode = "default", cframe = CFrame.new(-1.5899, 0.0651, -0.113, -0.966, -0.217, 0.1406, -0.2205, 0.9753, -0.0099, -0.1349, -0.0405, -0.99), animationid = "rbxassetid://80700389781565", soundid = "rbxassetid://128959641920203", slashanim = "rbxassetid://99764555779962", slashsound = nil},
    ["Halloween23"] = {mode = "default", cframe = CFrame.new(0.2935, -0.2039, 0.0589, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://14930305410", soundid = "rbxassetid://14924263955", slashanim = nil, slashsound = nil},
    ["Heartbreak"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://79834660360848", soundid = "rbxassetid://84435455000333", slashanim = nil, slashsound = nil},
    ["Hoodmas"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Ice Sword"] = {mode = "default", cframe = CFrame.new(0.2487, 0.0045, -0.0039, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Jade"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://100861370551954", soundid = "rbxassetid://81147423322987", slashanim = "rbxassetid://98792787785936", slashsound = "rbxassetid://129851800356242"},
    ["Jellyfish"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://91806134647495", soundid = "rbxassetid://88153824421159", slashanim = "rbxassetid://112705089692569", slashsound = nil},
    ["Katar"] = {mode = "default", cframe = CFrame.new(-0.5558, -0.5334, 0.0669, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Kawaii"] = {mode = "default", cframe = CFrame.new(-0.2851, 0.0385, -0.0219, 0, -1, 0, 0, 0, -1, 1, 0, 0), animationid = "rbxassetid://134033751260618", soundid = "rbxassetid://95111689516664", slashanim = nil, slashsound = nil},
    ["Kingpin"] = {mode = "default", cframe = CFrame.new(-0.6, 0.0145, 0.0096, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://71018644852803", soundid = "rbxassetid://82635010858802", slashanim = nil, slashsound = nil},
    ["Kitchen"] = {mode = "default", cframe = CFrame.new(0.0464, -0.2084, -0.0175, 0, 0, -1, 0, 1, 0, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Kunai"] = {mode = "default", cframe = CFrame.new(0.0728, 0.0431, 0.0374, 0, -1, 0, -1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Love"] = {mode = "default", cframe = CFrame.new(-0.3523, 0.0615, -0.0601, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://16281379714", soundid = "rbxassetid://16261771972", slashanim = nil, slashsound = nil},
    ["Lovely"] = {mode = "default", cframe = CFrame.new(-0.8, 0, 0, -1, 0, 0, 0, -0.9848, -0.1736, 0, -0.1736, 0.9848), animationid = "rbxassetid://88357511114476", soundid = "rbxassetid://130610978995866", slashanim = "rbxassetid://79279285781384", slashsound = "rbxassetid://123145222797464"},
    ["Metal"] = {mode = "default", cframe = CFrame.new(0.2734, 0.006, 0.0099, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://18465336853", soundid = "rbxassetid://18451942073", slashanim = nil, slashsound = nil},
    ["Military"] = {mode = "default", cframe = CFrame.new(0.0253, 0.1061, 0.0005, 0, 0, -1, 0, 1, 0, 1, 0, 0), animationid = "rbxassetid://17117447141", soundid = "rbxassetid://17112866105", slashanim = nil, slashsound = nil},
    ["Mochi"] = {mode = "default", cframe = CFrame.new(-0.0296, 0.5273, -0.0353, 0, -0.0001, -1, 1, 0, 0, 0, -1, 0.0001), animationid = "rbxassetid://101065656790507", soundid = "rbxassetid://93204169514315", slashanim = "rbxassetid://110533976862550", slashsound = "rbxassetid://86590852937001"},
    ["Moon"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://101025626362890", soundid = "rbxassetid://136245511381616", slashanim = nil, slashsound = "rbxassetid://129851800356242"},
    ["Music"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://96811171427126", soundid = "rbxassetid://103809694877149", slashanim = nil, slashsound = nil},
    ["Mystical"] = {mode = "default", cframe = CFrame.new(0.1462, 0.0104, -0.0166, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://14496531574", soundid = "rbxassetid://14489874349", slashanim = nil, slashsound = nil},
    ["Nightmare"] = {mode = "default", cframe = CFrame.new(-0.0173, 0.0165, -0.0453, 0, 0, -1, 0, 1, 0, 1, 0, 0), animationid = "rbxassetid://95569234021307", soundid = "rbxassetid://130582129621111", slashanim = nil, slashsound = nil},
    ["Orange Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Paper"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Penguin Ice Cream"] = {mode = "default", cframe = CFrame.new(-0.0782, 0.0323, -0.1721, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = "rbxassetid://18152340282", soundid = nil, slashanim = nil, slashsound = nil},
    ["Petal"] = {mode = "default", cframe = CFrame.new(-0.6, 0.0272, -0.1611, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://108789057440441", soundid = "rbxassetid://130610978995866", slashanim = "rbxassetid://79279285781384", slashsound = "rbxassetid://123145222797464"},
    ["Pink"] = {mode = "default", cframe = CFrame.new(-0.2009, -0.0211, -0.0067, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Pink Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Popsicle"] = {mode = "default", cframe = CFrame.new(-0.0296, 0.5273, -0.0353, 0, -0.0001, -1, 1, 0, 0, 0, -1, 0.0001), animationid = "rbxassetid://101863446850286", soundid = "rbxassetid://136258335960004", slashanim = "rbxassetid://105907752085550", slashsound = "rbxassetid://139251956308350"},
    ["PumpkinCat"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://72618941551182", soundid = "rbxassetid://129701521260350", slashanim = "rbxassetid://135534851501997", slashsound = nil},
    ["Purple Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Ranked Bayonet"] = {mode = "default", cframe = CFrame.new(0.248, -0.0401, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Raygun"] = {mode = "default", cframe = CFrame.new(-0.4069, 0.0662, 0.0102, 1, 0, 0, 0, -1, 0, 0, 0, -1), animationid = "rbxassetid://14929791273", soundid = "rbxassetid://14924247275", slashanim = nil, slashsound = nil},
    ["Red Marker"] = {mode = "default", cframe = CFrame.new(0.0357, 0.0153, 0.0236, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Red Tiger"] = {mode = "default", cframe = CFrame.new(0.1765, 0.0277, 0.0266, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Reporter Hammer"] = {mode = "default", cframe = CFrame.new(-0.0201, -0.0473, -0.0001, 0, 1, -0.0028, 0, -0.0028, -1, -1, 0, 0), animationid = "rbxassetid://101734082455033", soundid = "rbxassetid://14924247275", slashanim = "rbxassetid://100888647843485", slashsound = "rbxassetid://6093463160"},
    ["RGB Bubu"] = {mode = "default", cframe = CFrame.new(0.006, 0.5219, 0.0138, 0, 0, -1, 1, 0, 0, 0, -1, 0), animationid = "rbxassetid://114901551128354", soundid = "rbxassetid://87617514527461", slashanim = "rbxassetid://126963929322066", slashsound = "rbxassetid://73974031043598"},
    ["RGB Butterfly"] = {mode = "default", cframe = CFrame.new(0.1299, 0.0244, -0.0149, 1, 0, 0, 0, -1, 0, 0, 0, -1), animationid = "rbxassetid://14918231706", soundid = "rbxassetid://14931902491", slashanim = "rbxassetid://14918233734", slashsound = nil},
    ["RGB Dual Bayonets"] = {mode = "default", cframe = CFrame.new(-0.5204, 0.0484, -0.0011, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["RGB Karambit"] = {mode = "default", cframe = CFrame.new(0.1476, 0.287, -0.0031, 0, 0.7986, 0.6018, 0, -0.6018, 0.7986, 1, 0, 0), animationid = "rbxassetid://14500266726", soundid = "rbxassetid://14489860007", slashanim = "rbxassetid://95567610639078", slashsound = nil},
    ["RoseKarambit"] = {mode = "default", cframe = CFrame.new(-0.07, -0.02, 0.1517, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://133322604274534", soundid = "rbxassetid://81838819797562", slashanim = nil, slashsound = nil},
    ["Ruby Fan"] = {mode = "default", cframe = CFrame.new(-0.5311, -0.0073, 0.0273, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://17363280469", soundid = nil, slashanim = nil, slashsound = nil},
    ["Runic"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://86728147479847", soundid = "rbxassetid://87254803631266", slashanim = "rbxassetid://122368020117982", slashsound = "rbxassetid://129851800356242"},
    ["Sakura"] = {mode = "default", cframe = CFrame.new(-0.8, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://116077835913890", soundid = "rbxassetid://76858401337065", slashanim = nil, slashsound = nil},
    ["Samurai"] = {mode = "default", cframe = CFrame.new(-0.6, 0.055, 0.0923, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://109805119286520", soundid = "rbxassetid://82524013545306", slashanim = nil, slashsound = nil},
    ["Scissor"] = {mode = "default", cframe = CFrame.new(0.0673, 0.0749, -0.033, -1, 0, 0, 0, -1, 0, 0, 0, 1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Screw Driver"] = {mode = "default", cframe = CFrame.new(0.1096, -0.0281, 0.0006, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Shader"] = {mode = "default", cframe = CFrame.new(0.3386, 0.0002, 0.0258, -1, 0, 0, 0, -1, 0, 0, 0, 1), animationid = "rbxassetid://16768096443", soundid = "rbxassetid://16770028947", slashanim = nil, slashsound = nil},
    ["Shadow"] = {mode = "default", cframe = CFrame.new(1.125, 0, 0.0004, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Shark"] = {mode = "default", cframe = CFrame.new(0.1605, 0.0067, 0.0064, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = "rbxassetid://121283743397220", soundid = "rbxassetid://113757347399390", slashanim = "rbxassetid://138687336154461", slashsound = "rbxassetid://117950049921876"},
    ["Short Cake"] = {mode = "default", cframe = CFrame.new(-0.0201, -0.0473, -0.0001, 0, 1, -0.0028, 0, -0.0028, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["Shrimp"] = {mode = "default", cframe = CFrame.new(-0.1428, -0.02, -0.0358, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://132059469725225", soundid = "rbxassetid://82225573122590", slashanim = nil, slashsound = nil},
    ["Skull"] = {mode = "default", cframe = CFrame.new(-0.6, -0.0305, -0.0528, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://79609108940071", soundid = "rbxassetid://104460452838262", slashanim = nil, slashsound = "rbxassetid://133657983575161"},
    ["Solar"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://117446264210938", soundid = "rbxassetid://104377064398169", slashanim = nil, slashsound = "rbxassetid://129851800356242"},
    ["Soul"] = {mode = "default", cframe = CFrame.new(0.1299, 0.0244, -0.0149, 1, 0, 0, 0, -1, 0, 0, 0, -1), animationid = "rbxassetid://14918231706", soundid = "rbxassetid://14931902491", slashanim = "rbxassetid://14918233734", slashsound = nil},
    ["SoulII"] = {mode = "default", cframe = CFrame.new(-0.07, -0.02, 0.1517, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://127492294952252", soundid = "rbxassetid://126391275001105", slashanim = nil, slashsound = nil},
    ["Spatula"] = {mode = "default", cframe = CFrame.new(0.3012, 0.0112, -0.0121, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["SpiderLily"] = {mode = "default", cframe = CFrame.new(-0.6, 0.0145, 0.0096, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://71018644852803", soundid = "rbxassetid://119025749151226", slashanim = nil, slashsound = nil},
    ["Spooky"] = {mode = "default", cframe = CFrame.new(-0.1074, -0.0247, -0.0215, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://15229606419", soundid = "rbxassetid://15213880640", slashanim = nil, slashsound = nil},
    ["Stars"] = {mode = "default", cframe = CFrame.new(0.9835, 0.0367, -0.0015, 0, 1, 0, -1, 0, 0, 0, 0, 1), animationid = "rbxassetid://14477490491", soundid = "rbxassetid://14438969202", slashanim = "rbxassetid://14477472666", slashsound = nil},
    ["Sushi"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://14217315548", soundid = "rbxassetid://4681191260", slashanim = "rbxassetid://113664070470351", slashsound = nil},
    ["Undead"] = {mode = "default", cframe = CFrame.new(-0.0731, 0.0291, 0.0042, -1, 0, 0, 0, -1, 0, 0, 0, 1), animationid = "rbxassetid://15171600346", soundid = "rbxassetid://15171624196", slashanim = nil, slashsound = nil},
    ["Unicorn"] = {mode = "default", cframe = CFrame.new(-0.07, -0.02, 0.1517, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://18770826285", soundid = "rbxassetid://18765082435", slashanim = nil, slashsound = nil},
    ["Vampire"] = {mode = "default", cframe = CFrame.new(-0.09, 0.06, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = nil, soundid = nil, slashanim = nil, slashsound = nil},
    ["VIP"] = {mode = "default", cframe = CFrame.new(-0.1428, -0.02, -0.0358, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://136532305587329", soundid = "rbxassetid://97689352670659", slashanim = nil, slashsound = nil},
    ["Watermelon"] = {mode = "default", cframe = CFrame.new(0.1605, 0.0067, 0.0064, 0, 1, 0, 0, 0, 1, 1, 0, 0), animationid = "rbxassetid://121283743397220", soundid = "rbxassetid://122059108971910", slashanim = "rbxassetid://138687336154461", slashsound = "rbxassetid://117950049921876"},
    ["White Tanto"] = {soundid = "rbxassetid://5917819099", animationid = "rbxassetid://13473404819", positionoffset = Vector3.new(0, -0.20, -1.2), rotationoffset = Vector3.new(90, 263.7, 180)},
    ["WinterKarambit"] = {mode = "default", cframe = CFrame.new(0.3838, 0.0115, -0.0011, 0, -1, 0, 1, 0, 0, 0, 0, 1), animationid = "rbxassetid://122662874877696", soundid = "rbxassetid://137722413196772", slashanim = nil, slashsound = nil},
    ["Wire"] = {mode = "default", cframe = CFrame.new(0.1149, 0.1385, -0.0219, 0, 1, 0, 0, 0, -1, -1, 0, 0), animationid = "rbxassetid://97840089951430", soundid = "rbxassetid://77910843149107", slashanim = nil, slashsound = nil},
    ["Wither"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://109289105982608", soundid = "rbxassetid://115131121381778", slashanim = nil, slashsound = nil},
    ["World"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://138066022584623", soundid = "rbxassetid://104512314148286", slashanim = nil, slashsound = nil},
    ["Wraith"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://127687327772559", soundid = "rbxassetid://110342039294472", slashanim = "rbxassetid://109398639510369", slashsound = "rbxassetid://109363678069091"},
    ["XMAS"] = {mode = "default", cframe = CFrame.new(-1.2728, -0.1281, -0.0394, 0, 0.7193, 0.6947, 0, 0.6947, -0.7193, -1, 0, 0), animationid = "rbxassetid://15685400944", soundid = "rbxassetid://15687289998", slashanim = "rbxassetid://15675788741", slashsound = nil},
    ["XMAS24"] = {mode = "default", cframe = CFrame.new(0.248, -1, -0.0659, 0, 1, 0, 1, 0, 0, 0, 0, -1), animationid = "rbxassetid://75179196503233", soundid = "rbxassetid://113206651631988", slashanim = nil, slashsound = nil},
    ["Xmas25"] = {mode = "default", cframe = CFrame.new(0, 0, 0, 0, 1, 0, -1, 0, 0, 0, 0, -1), animationid = "rbxassetid://86045955210187", soundid = "rbxassetid://71064131717700", slashanim = nil, slashsound = nil},
}

local function getEquippedSkinTool()
    local character = LocalPlayer.Character
    if not character then return nil end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then return child end
    end
end
end -- [scope]

-- ==================== KNIFE SKIN HELPERS (no double knife) ====================
-- Kept in one _G table so the main chunk doesn't get more local variables.
do -- [scope]
local Fx = {}
_G.__EllaKnifeFx_MAIN = Fx

local HIDE_ATTR = "EllaKnifeOriginalTransparency"
local FX_ATTR = "EllaKnifeOriginalEnabled"

local function isOurKnifePart(object, tool)
    local p = object
    while p and p ~= tool do
        if p:GetAttribute("EllaKnifeSkinClone") or p:GetAttribute("EllaKnifeSkinAnchor") then return true end
        p = p.Parent
    end
    return false
end

-- Hides every visible piece of the knife that is NOT our skin (the game's own knife / its own skin
-- / a clone left by another script), so only ONE knife is ever visible.
function Fx.hideOriginals(tool)
    for _, object in ipairs(tool:GetDescendants()) do
        if not isOurKnifePart(object, tool) then
            if object:IsA("BasePart") or object:IsA("Decal") or object:IsA("Texture") then
                if object.Transparency < 1 then
                    if object:GetAttribute(HIDE_ATTR) == nil then object:SetAttribute(HIDE_ATTR, object.Transparency) end
                    object.Transparency = 1
                end
            elseif object:IsA("ParticleEmitter") and object.Enabled then
                if object:GetAttribute(FX_ATTR) == nil then object:SetAttribute(FX_ATTR, true) end
                object.Enabled = false
            end
        end
    end
end

function Fx.restoreOriginals(tool)
    for _, object in ipairs(tool:GetDescendants()) do
        local t = object:GetAttribute(HIDE_ATTR)
        if t ~= nil then
            pcall(function() object.Transparency = t end)
            object:SetAttribute(HIDE_ATTR, nil)
        end
        if object:GetAttribute(FX_ATTR) then
            pcall(function() object.Enabled = true end)
            object:SetAttribute(FX_ATTR, nil)
        end
    end
end

-- keep exactly ONE copy of our skin and keep everything else hidden
function Fx.suppressDouble(tool)
    if not tool then return end
    local data = knifeData[tool]
    if not data or not data.clone or not data.clone.Parent then return end
    for _, object in ipairs(tool:GetDescendants()) do
        if object ~= data.clone and object:GetAttribute("EllaKnifeSkinClone") then
            pcall(function() object:Destroy() end)
        elseif object ~= data.anchor and object:GetAttribute("EllaKnifeSkinAnchor") then
            pcall(function() object:Destroy() end)
        end
    end
    Fx.hideOriginals(tool)
end

-- A knife that exists in the game's own Knives folder but isn't in our table gets settings made on the fly.
function Fx.resolve(skin)
    local settings = knifeSkins[skin]
    if settings then return settings end
    local modules = ReplicatedStorage:FindFirstChild("SkinModules")
    local knives = modules and modules:FindFirstChild("Knives")
    if not (knives and knives:FindFirstChild(skin)) then return nil end
    local cframe = CFrame.new()
    pcall(function()
        local list = require(modules)
        local entry = list["[Knife]"] and list["[Knife]"][skin]
        if entry and typeof(entry.CFrame) == "CFrame" then cframe = entry.CFrame end
    end)
    settings = {mode = "default", cframe = cframe}
    knifeSkins[skin] = settings
    return settings
end

-- ===== game data: ownership + "equipped skin" (the game reads these when it draws the gun / bullet) =====
Fx.origEquip = {}
function Fx.setEquip(toolName, skinName)
    pcall(function()
        local HttpService = game:GetService("HttpService")
        local df = LocalPlayer:FindFirstChild("DataFolder")
        local info = df and df:FindFirstChild("Information")
        if not info then return end
        local ev = info:FindFirstChild("EquipSkins")
        if not ev then
            ev = Instance.new("StringValue")
            ev.Name = "EquipSkins"
            ev.Value = "{}"
            ev.Parent = info
        end
        local eq = {}
        local ok, dec = pcall(HttpService.JSONDecode, HttpService, ev.Value)
        if ok and type(dec) == "table" then eq = dec end
        if skinName then
            if Fx.origEquip[toolName] == nil then Fx.origEquip[toolName] = {value = eq[toolName] or false} end
            if eq[toolName] == skinName then return end
            eq[toolName] = skinName
        else
            -- put back what you were really wearing
            local o = Fx.origEquip[toolName]
            if not o then return end
            Fx.origEquip[toolName] = nil
            eq[toolName] = o.value or false
        end
        ev.Value = HttpService:JSONEncode(eq)
    end)
end

function Fx.giveAllSkins()
    if Fx.gave then return end
    Fx.gave = true
    task.spawn(function()
        pcall(function()
            local HttpService = game:GetService("HttpService")
            local t0 = tick()
            local df, skinsValue
            repeat
                df = LocalPlayer:FindFirstChild("DataFolder")
                skinsValue = df and df:FindFirstChild("Skins")
                if skinsValue and LocalPlayer:FindFirstChild("LOAD_SAVE_DATA") then break end
                task.wait(0.25)
            until tick() - t0 > 90
            if not skinsValue then return end
            local modules = ReplicatedStorage:FindFirstChild("SkinModules")
            if not modules then return end
            local list = require(modules)
            local data = {}
            local ok, dec = pcall(HttpService.JSONDecode, HttpService, skinsValue.Value)
            if ok and type(dec) == "table" then data = dec end
            for weaponName, skins in pairs(list) do
                if type(weaponName) == "string" and type(skins) == "table" then
                    if type(data[weaponName]) ~= "table" then data[weaponName] = {} end
                    for skinName in pairs(skins) do
                        if data[weaponName][skinName] == nil then data[weaponName][skinName] = 1 end
                    end
                end
            end
            skinsValue.Value = HttpService:JSONEncode(data)
        end)
    end)
end

-- every knife the game has (so skins you don't own show up too)
_G.EllaBrokenKnifeSkins = _G.EllaBrokenKnifeSkins or {} -- skins listed here are removed from the knife list
for _, bad in ipairs({"Beary", "Bit", "Block", "Blossom", "Bubu", "Candy", "Cartoon", "Cat", "CyanKarambit", "Dog",
    "Ice Sword", "Mochi", "Petal", "Popsicle", "Popsicle2", "RGB Bubu", "RGB Karambit", "RoseKarambit", "Shader",
    "WinterKarambit", "XMAS", "Galactic", "Galactic-Red", "Banana"}) do
    _G.EllaBrokenKnifeSkins[bad] = true
end
local function knifeModelUsable(model)
    if not model then return false end
    if model:IsA("BasePart") then return true end
    return model:FindFirstChildWhichIsA("BasePart", true) ~= nil
end
function Fx.allNames()
    local names, seen = {}, {}
    local modules = ReplicatedStorage:FindFirstChild("SkinModules")
    local knives = modules and modules:FindFirstChild("Knives")
    if knives and #knives:GetChildren() > 0 then
        for _, child in ipairs(knives:GetChildren()) do
            if not seen[child.Name] and not _G.EllaBrokenKnifeSkins[child.Name] and knifeModelUsable(child) then
                seen[child.Name] = true; table.insert(names, child.Name)
            end
        end
    else
        for name in pairs(knifeSkins) do if not _G.EllaBrokenKnifeSkins[name] then table.insert(names, name) end end
    end
    return names
end
end -- [scope]

local function cleanKnife(tool)
    if not tool then return end
    local Fx = _G.__EllaKnifeFx_MAIN
    local data = knifeData[tool]
    if data then
        if data.track then pcall(function() data.track:Stop(); data.track:Destroy() end) end
        if data.activated then pcall(function() data.activated:Disconnect() end) end
        if data.descConn then pcall(function() data.descConn:Disconnect() end) end
        if data.slashTrack then pcall(function() data.slashTrack:Stop(); data.slashTrack:Destroy() end) end
        for _, object in ipairs(data.welds or {}) do pcall(function() object:Destroy() end) end
        for _, object in ipairs(data.sounds or {}) do pcall(function() object:Destroy() end) end
        if data.clone then pcall(function() data.clone:Destroy() end) end
        if data.anchor then pcall(function() data.anchor:Destroy() end) end
    end

    -- remove every tagged leftover (an older copy of this skin changer, a double, ...)
    for _, object in ipairs(tool:GetDescendants()) do
        if object:GetAttribute("EllaKnifeSkinClone") or object:GetAttribute("EllaKnifeSkinAnchor") then
            pcall(function() object:Destroy() end)
        end
    end
    local mesh = tool:FindFirstChild("Default")
    if mesh then
        -- legacy skin clones were parented directly under Default
        for _, child in ipairs(mesh:GetChildren()) do
            if knifeSkins[child.Name] and (child:IsA("Model") or child:IsA("BasePart")) then
                pcall(function() child:Destroy() end)
            end
        end
    end

    -- give the game's original knife back exactly as it was
    if Fx then pcall(Fx.restoreOriginals, tool) end

    -- the equip animation/sound belong to a fresh equip only, never to a re-apply
    if tool.Parent ~= LocalPlayer.Character then tool:SetAttribute("EllaKnifeAnimPlayed", nil) end

    knifeData[tool] = nil
    tool:SetAttribute("CurrentKnifeSkin", nil)
    tool:SetAttribute("EllaKnifeSkinApplying", nil)
end

do -- [scope]
local Fx = _G.__EllaKnifeFx_MAIN

function Fx.applyInner(character, tool, skin)
    -- This routine changes only the local cosmetic knife model.
    if not character or not tool or not tool:IsA("Tool") or tool.Name ~= "[Knife]" then
        return false
    end
    if tool.Parent ~= character then return false end

    if _G.EllaBrokenKnifeSkins and _G.EllaBrokenKnifeSkins[skin] then return false end
    local skinSettings = Fx.resolve(skin)
    if not skinSettings then return false end

    local existing = knifeData[tool]
    if tool:GetAttribute("CurrentKnifeSkin") == skin and existing
        and existing.clone and existing.clone.Parent then
        Fx.suppressDouble(tool)
        return true
    end

    -- Equipped and ChildAdded can both fire on mobile. Lock the tool so they
    -- cannot create two copies of the same knife at the same time.
    if tool:GetAttribute("EllaKnifeSkinApplying") then return false end
    tool:SetAttribute("EllaKnifeSkinApplying", true)

    local handMode = skinSettings.mode ~= "default"
    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local rightHand = character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm")
    local modules = ReplicatedStorage:FindFirstChild("SkinModules")
    local knives = modules and modules:FindFirstChild("Knives")
    local skinModel = knives and knives:FindFirstChild(skin)
    local mesh = tool:FindFirstChild("Default")

    if not humanoid or not skinModel or not mesh or (handMode and not rightHand) then
        tool:SetAttribute("EllaKnifeSkinApplying", nil)
        -- the skin's model is missing in this game = it can never work: remove it from the list
        if humanoid and mesh and knives and not skinModel then _G.EllaBrokenKnifeSkins[skin] = true end
        return false
    end

    cleanKnife(tool)
    tool:SetAttribute("EllaKnifeSkinApplying", true)

    local data = {welds = {}, sounds = {}}
    knifeData[tool] = data

    -- hide the original knife (and anything else that isn't our skin) BEFORE the skin is added
    Fx.hideOriginals(tool)

    local base, offset
    if handMode then
        local handPart = Instance.new("Part")
        handPart.Name = "Handle.R"
        handPart:SetAttribute("EllaKnifeSkinAnchor", true)
        handPart.Size = Vector3.new(0.001, 0.001, 0.001)
        handPart.Transparency = 1
        handPart.CanCollide = false
        handPart.CanTouch = false
        handPart.CanQuery = false
        handPart.Massless = true
        handPart.CFrame = rightHand.CFrame
        handPart.Parent = mesh
        data.anchor = handPart

        local motor = Instance.new("Motor6D")
        motor.Name = "Handle.R"
        motor.Part0 = rightHand
        motor.Part1 = handPart
        motor.C0 = CFrame.identity
        motor.C1 = CFrame.identity
        motor.Parent = handPart

        base = handPart
        offset = CFrame.new(skinSettings.positionoffset)
            * CFrame.Angles(math.rad(skinSettings.rotationoffset.X),
                math.rad(skinSettings.rotationoffset.Y),
                math.rad(skinSettings.rotationoffset.Z))
    else
        -- game style: the skin rides on the knife's own Default part (same as the first script)
        base = mesh
        offset = skinSettings.cframe or CFrame.new()
    end

    local clone = skinModel:Clone()
    clone.Name = skin
    clone:SetAttribute("EllaKnifeSkinClone", true)

    if clone:IsA("Model") then
        clone.PrimaryPart = clone.PrimaryPart or clone:FindFirstChildWhichIsA("BasePart", true)
        if not clone.PrimaryPart then
            clone:Destroy()
            cleanKnife(tool)
            return false
        end

        -- Same attach as the first script: only the main part is welded to the knife; the other parts
        -- keep their OWN joints (Motor6D / Weld), so the skin's equip + slash animation can move them.
        local primary = clone.PrimaryPart
        for _, part in ipairs(clone:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
                part.CanTouch = false
                part.CanQuery = false
                part.Massless = true
                part.Anchored = false
                if part ~= primary and not part:FindFirstChildWhichIsA("JointInstance") and not part:FindFirstChildWhichIsA("WeldConstraint") then
                    local sub = Instance.new("WeldConstraint")
                    sub.Part0 = primary
                    sub.Part1 = part
                    sub.Parent = part
                    table.insert(data.welds, sub)
                end
            end
        end
        local mainWeld = Instance.new("Weld")
        mainWeld.Part0 = base
        mainWeld.Part1 = primary
        mainWeld.C0 = offset
        mainWeld.Parent = primary
        table.insert(data.welds, mainWeld)
    elseif clone:IsA("BasePart") then
        clone.CanCollide = false
        clone.CanTouch = false
        clone.CanQuery = false
        clone.Massless = true
        clone.Anchored = false
        if clone:IsA("MeshPart") and skinSettings.textureid then
            clone.TextureID = skinSettings.textureid
        end
        if skinSettings.particle then
            local skinAssets = ReplicatedStorage:FindFirstChild("SkinAssets")
            local particleFolder = skinAssets and skinAssets:FindFirstChild("GunHandleParticle")
            local particleSource = particleFolder and particleFolder:FindFirstChild(skin)
            local particle = particleSource and particleSource:FindFirstChild("ParticleEmitter")
            if particle then particle:Clone().Parent = clone end
        end
        -- parts inside the skin that are welded to each other keep their own joints
        for _, desc in ipairs(clone:GetDescendants()) do
            if desc:IsA("BasePart") then
                desc.Anchored = false
                desc.CanCollide = false
                desc.CanTouch = false
                desc.CanQuery = false
                desc.Massless = true
            end
        end

        local weld = Instance.new("Weld")
        weld.Part0 = base
        weld.Part1 = clone
        weld.C0 = offset
        weld.Parent = clone
        table.insert(data.welds, weld)
    else
        clone:Destroy()
        cleanKnife(tool)
        return false
    end

    clone.Parent = mesh
    data.clone = clone

    -- equip animation + sound: ONLY when the knife is really equipped (or the skin changed),
    -- not again every time the skin gets re-checked (that is what broke the animation)
    local freshEquip = tool:GetAttribute("EllaKnifeAnimPlayed") ~= skin
    if freshEquip then tool:SetAttribute("EllaKnifeAnimPlayed", skin) end

    if freshEquip and skinSettings.animationid and skinSettings.animationid ~= "" then
        local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
        animator.Parent = humanoid
        local animation = Instance.new("Animation")
        animation.AnimationId = skinSettings.animationid
        local okTrack, track = pcall(function() return animator:LoadAnimation(animation) end)
        if okTrack and track then
            if not handMode then track.Priority = Enum.AnimationPriority.Action end
            track.Looped = false
            track:Play(0.1)
            data.track = track
        end
        animation:Destroy()
    end

    if freshEquip and skinSettings.soundid and skinSettings.soundid ~= "" then
        local sound = Instance.new("Sound")
        sound.SoundId = skinSettings.soundid
        sound.Parent = Workspace
        sound:Play()
        table.insert(data.sounds, sound)
        sound.Ended:Connect(function()
            pcall(function() sound:Destroy() end)
        end)
    end

    -- using the knife: re-hide the game's own knife at once (no delay) and play the skin's slash
    local hasSlashAnim = skinSettings.slashanim and skinSettings.slashanim ~= ""
    local hasSlashSound = skinSettings.slashsound and skinSettings.slashsound ~= ""
    data.activated = tool.Activated:Connect(function()
        Fx.suppressDouble(tool)
        task.defer(Fx.suppressDouble, tool)
        if hasSlashSound then
            local sound = Instance.new("Sound")
            sound.SoundId = skinSettings.slashsound
            sound.Parent = Workspace
            sound:Play()
            game:GetService("Debris"):AddItem(sound, 3)
        end
        if hasSlashAnim then
            if not data.slashTrack then
                local animator = humanoid:FindFirstChildOfClass("Animator")
                if animator then
                    local animation = Instance.new("Animation")
                    animation.AnimationId = skinSettings.slashanim
                    local okSlash, slashTrack = pcall(function() return animator:LoadAnimation(animation) end)
                    animation:Destroy()
                    if okSlash and slashTrack then
                        slashTrack.Priority = Enum.AnimationPriority.Action4
                        slashTrack.Looped = false
                        data.slashTrack = slashTrack
                    end
                end
            end
            if data.slashTrack then data.slashTrack:Play(0.05) end
        end
    end)

    -- anything the game adds to the knife later (its own skin, a re-shown mesh) is hidden right away
    data.descConn = tool.DescendantAdded:Connect(function()
        if data.pendingSuppress then return end
        data.pendingSuppress = true
        task.defer(function()
            data.pendingSuppress = false
            if knifeData[tool] == data then Fx.suppressDouble(tool) end
        end)
    end)

    tool:SetAttribute("CurrentKnifeSkin", skin)
    tool:SetAttribute("EllaKnifeSkinApplying", nil)
    Fx.suppressDouble(tool)
    return true
end
end -- [scope]

local function applyKnife(character, tool, skin)
    local ok, result = pcall(_G.__EllaKnifeFx_MAIN.applyInner, character, tool, skin)
    if not ok then
        -- never leave the tool locked if something threw half way
        pcall(function() tool:SetAttribute("EllaKnifeSkinApplying", nil) end)
        return false
    end
    return result
end

-- safety net: every 0.25s make sure only ONE knife is visible (the game can show its own copy again)
task.spawn(function()
    while __EllaRun == _G.__EllaRunId_MAIN and not _G.AdisKilled_MAIN do
        local Fx = _G.__EllaKnifeFx_MAIN
        if Fx and knifeData then
            for tool, data in pairs(knifeData) do
                if tool.Parent and data.clone and data.clone.Parent then
                    pcall(Fx.suppressDouble, tool)
                end
            end
        end
        task.wait(0.25)
    end
end)

local applySavedSkinToTool, watchSkinCharacter, watchSkinBackpack, refreshSkinTools
do -- [scope]
local function getSavedSkin(toolName)
    if not skinConfig or not skinConfig.skins or not skinConfig.skins.enabled then return nil end
    local skin = skinConfig.skins.weapons and skinConfig.skins.weapons[toolName]
    if typeof(skin) ~= "string" or skin == "" then return nil end
    return skin
end

function applySavedSkinToTool(tool, force)
    if not tool or not tool:IsA("Tool") then return end
    local skin = getSavedSkin(tool.Name)
    if not skin then return end

    -- Guns can be skinned in backpack; knife only when equipped
    if tool.Name == "[Knife]" then
        local char = LocalPlayer.Character
        if char and tool.Parent == char then
            pcall(function() applyKnife(char, tool, skin) end)
        end
        return
    end

    -- Retry a few times — after reset tools / meshes may not be ready yet
    task.spawn(function()
        for attempt = 1, 6 do
            if not tool.Parent then return end
            local ok = false
            pcall(function() ok = applygun(tool, skin) end)
            if ok then return end
            task.wait(0.1 * attempt)
        end
    end)
end

local function setupSkinTool(tool)
    if not tool:IsA("Tool") or skinToolRegistry[tool] then return end
    skinToolRegistry[tool] = true

    tool.Equipped:Connect(function()
        if not skinConfig.skins.enabled then return end
        local skin = getSavedSkin(tool.Name)
        if not skin then return end
        task.defer(function()
            if tool.Parent ~= LocalPlayer.Character then return end
            if tool.Name == "[Knife]" then
                -- on at once; only if the hand / mesh weren't ready yet, try again a moment later
                local okApply = false
                pcall(function() okApply = applyKnife(LocalPlayer.Character, tool, skin) end)
                if not okApply then
                    task.wait(0.05)
                    if tool.Parent ~= LocalPlayer.Character then return end
                    pcall(function() applyKnife(LocalPlayer.Character, tool, skin) end)
                end
            else
                -- re-apply every equip so reset/server copies stay skinned
                pcall(function() applygun(tool, skin) end)
            end
        end)
    end)

    tool.Unequipped:Connect(function()
        if tool.Name == "[Knife]" then
            pcall(function() cleanKnife(tool) end)
        end
    end)

    -- If already equipped when we hook up (common on respawn), apply now
    if tool.Parent == LocalPlayer.Character then
        applySavedSkinToTool(tool, true)
    elseif tool.Parent == LocalPlayer:FindFirstChild("Backpack") then
        -- Pre-skin guns in backpack so they stay after reset
        if tool.Name ~= "[Knife]" then
            applySavedSkinToTool(tool, true)
        end
    end
end

function watchSkinCharacter(character)
    if not character then return end
    for _, child in ipairs(character:GetChildren()) do
        if child:IsA("Tool") then setupSkinTool(child) end
    end
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            setupSkinTool(child)
            -- ChildAdded happens on equip AFTER Equipped sometimes — force apply
            task.defer(function()
                task.wait(0.1)
                if child.Parent == character then
                    applySavedSkinToTool(child, true)
                end
            end)
        end
    end)
end

function watchSkinBackpack(backpack)
    if not backpack then return end
    for _, child in ipairs(backpack:GetChildren()) do
        if child:IsA("Tool") then setupSkinTool(child) end
    end
    backpack.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            setupSkinTool(child)
            -- New tool after reset — apply saved gun skin immediately
            task.defer(function()
                task.wait(0.15)
                if child.Parent then
                    applySavedSkinToTool(child, true)
                end
            end)
        end
    end)
end

function refreshSkinTools()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    if bp then watchSkinBackpack(bp) end
    if LocalPlayer.Character then watchSkinCharacter(LocalPlayer.Character) end
end

-- Keep watching backpack across respawns (Backpack is recreated sometimes)
LocalPlayer.ChildAdded:Connect(function(child)
    if child.Name == "Backpack" and child:IsA("Backpack") then
        task.defer(function()
            task.wait(0.1)
            watchSkinBackpack(child)
        end)
    end
end)

if LocalPlayer:FindFirstChild("Backpack") then
    watchSkinBackpack(LocalPlayer.Backpack)
end
if LocalPlayer.Character then
    watchSkinCharacter(LocalPlayer.Character)
end
end -- [scope]
local clearmesh, applyBulletColor, rememberDefaultGunSounds
do -- [scope]
LocalPlayer.CharacterAdded:Connect(function(char)
    -- Clear old knife weld data for destroyed tools
    for tool in pairs(knifeData) do
        if not tool.Parent then
            knifeData[tool] = nil
        end
    end
    -- skinToolRegistry: drop dead tool refs so new instances can register
    for tool in pairs(skinToolRegistry) do
        if not tool.Parent then
            skinToolRegistry[tool] = nil
        end
    end
    task.defer(function()
        task.wait(0.2)
        watchSkinCharacter(char)
        local bp = LocalPlayer:FindFirstChild("Backpack")
        if bp then watchSkinBackpack(bp) end
        -- Re-apply all saved gun skins on tools that already exist
        if bp then
            for _, t in ipairs(bp:GetChildren()) do
                if t:IsA("Tool") then applySavedSkinToTool(t, true) end
            end
        end
        for _, t in ipairs(char:GetChildren()) do
            if t:IsA("Tool") then applySavedSkinToTool(t, true) end
        end
    end)
end)
refreshSkinTools()

local BULLET_COLORS = {
    ["Galaxy"] = Color3.fromRGB(107, 96, 255),
    ["Electric"] = Color3.fromRGB(0, 255, 255),
    ["Luck"] = Color3.fromRGB(80, 255, 120),
    ["Snow"] = Color3.fromRGB(220, 240, 255),
    ["Heaven"] = Color3.fromRGB(255, 245, 200),
    ["Dragon"] = Color3.fromRGB(255, 90, 40),
    ["Void"] = Color3.fromRGB(120, 60, 200),
    ["Portal"] = Color3.fromRGB(160, 80, 255),
    ["Ribbon"] = Color3.fromRGB(255, 140, 200),
    ["Love Kukri"] = Color3.fromRGB(255, 100, 160),
}

local function isFX(inst)
    return inst:IsA("ParticleEmitter") or inst:IsA("Fire") or inst:IsA("Smoke")
        or inst:IsA("Sparkles") or inst:IsA("Trail") or inst:IsA("Beam")
end

local function clearAllSkinFX(tool)
    if not tool then return end
    local toDestroy = {}
    for _, v in ipairs(tool:GetDescendants()) do
        if v:GetAttribute("SaturnSkinFX") then
            table.insert(toDestroy, v)
        elseif v:IsA("ParticleEmitter") and v.Parent and (v.Parent.Name == "Handle" or v.Parent.Name == "Default") then
            -- the particles of the skin you really wear (our own skin adds its own after this)
            table.insert(toDestroy, v)
        end
    end
    for _, v in ipairs(toDestroy) do pcall(function() v:Destroy() end) end
end

function clearmesh(tool, exclude)
    if not tool then return end
    for _, v in ipairs(tool:GetChildren()) do
        if v ~= exclude and (v.Name == "CurrentSkin" or v:GetAttribute("SaturnSkin")
            or (v:IsA("MeshPart") and v.Name ~= "Handle" and v.Name ~= "Default")
            or (v:IsA("Model") and v.Name ~= "Default")) then
            pcall(function() v:Destroy() end)
        end
    end
    clearAllSkinFX(tool)
end

function applyBulletColor(tool, skinName, info)
    if not tool then return end
    local bulletCol = nil
    if info then
        local c = info.BulletColor or info.ShootColor or info.Color or info.BeamColor
        if typeof(c) == "Color3" then bulletCol = c end
        if typeof(c) == "ColorSequence" and c.Keypoints and c.Keypoints[1] then bulletCol = c.Keypoints[1].Value end
    end
    if not bulletCol and skinName then
        bulletCol = BULLET_COLORS[skinName]
        if not bulletCol then
            local lower = string.lower(skinName)
            for n, col in pairs(BULLET_COLORS) do
                if string.lower(n) == lower then bulletCol = col break end
            end
        end
    end
    if typeof(bulletCol) ~= "Color3" then return end
    pcall(function()
        tool:SetAttribute("BulletColor", bulletCol)
        tool:SetAttribute("ShootColor", bulletCol)
        for _, v in ipairs(tool:GetDescendants()) do
            local n = string.lower(v.Name)
            if v:IsA("Color3Value") and (n:find("bullet") or n:find("shoot") or n == "color") then
                v.Value = bulletCol
            elseif v:IsA("Beam") or v:IsA("Trail") then
                v.Color = ColorSequence.new(bulletCol)
            elseif v:IsA("ParticleEmitter") and (n:find("bullet") or n:find("muzzle") or n:find("shoot")) then
                v.Color = ColorSequence.new(bulletCol)
            end
        end
    end)
end

function rememberDefaultGunSounds(tool)
    -- Per-sound originals are now stored on each Sound itself (EllaOrigSoundId)
    -- right before a skin changes it, so nothing needs remembering up front.
end
end -- [scope]

local restoreDefaultGunSounds, applyGunShootSound
do -- [scope]
-- Puts every sound that a skin changed back to the game's own sound.
function restoreDefaultGunSounds(tool)
    if not tool then return end
    for _, s in ipairs(tool:GetDescendants()) do
        if s:IsA("Sound") then
            local orig = s:GetAttribute("EllaOrigSoundId")
            if typeof(orig) == "string" then
                pcall(function() s.SoundId = orig end)
                local ov = s:GetAttribute("EllaOrigVolume")
                if typeof(ov) == "number" then pcall(function() s.Volume = ov end) end
                s:SetAttribute("EllaOrigSoundId", nil)
                s:SetAttribute("EllaOrigVolume", nil)
            end
        end
    end
    tool:SetAttribute("EllaSoundSwapped", nil)
    if _G.__EllaGunSoundConn_MAIN and _G.__EllaGunSoundConn_MAIN[tool] then
        pcall(function() _G.__EllaGunSoundConn_MAIN[tool]:Disconnect() end)
        _G.__EllaGunSoundConn_MAIN[tool] = nil
    end
end

function applyGunShootSound(tool, skinName)
    if not tool then return end
    -- ALWAYS reset to the game's sound first so an old skin sound never sticks
    restoreDefaultGunSounds(tool)

    local skinassets = ReplicatedStorage:FindFirstChild("SkinAssets")
    local gunsounds = skinassets and skinassets:FindFirstChild("GunShootSounds")
    local soundsFolder = gunsounds and gunsounds:FindFirstChild(tool.Name)
    if not soundsFolder then return end

    local obj = soundsFolder:FindFirstChild(skinName)
    if not obj then
        for _, ch in ipairs(soundsFolder:GetChildren()) do
            if string.lower(ch.Name) == string.lower(skinName) then
                obj = ch
                break
            end
        end
    end
    if not obj then return end -- this skin has no sound -> normal sound stays

    local newId = nil
    if obj:IsA("StringValue") then
        newId = obj.Value
    elseif obj:IsA("Sound") then
        newId = obj.SoundId
    elseif typeof(obj) == "Instance" and obj:GetAttribute("SoundId") then
        newId = obj:GetAttribute("SoundId")
    end
    if typeof(newId) ~= "string" or newId == "" then return end

    -- Swap EVERY sound inside the tool (except reload/equip style ones), not just
    -- name-matched ones, so the original gun sound can never play with the skin sound.
    local function isNonShotSound(snd)
        local n = string.lower(snd.Name)
        return n:find("reload") or n:find("equip") or n:find("unequip") or n:find("empty") or n:find("click")
    end
    local function swapSound(snd)
        if not snd:IsA("Sound") or isNonShotSound(snd) then return false end
        if typeof(snd:GetAttribute("EllaOrigSoundId")) ~= "string" then
            snd:SetAttribute("EllaOrigSoundId", snd.SoundId)
            snd:SetAttribute("EllaOrigVolume", snd.Volume)
        end
        snd.SoundId = newId
        return true
    end

    for _, snd in ipairs(tool:GetDescendants()) do
        swapSound(snd)
    end

    -- Some games create/clone the shot sound at the moment of firing; catch those too.
    if _G.__EllaGunSoundConn_MAIN and _G.__EllaGunSoundConn_MAIN[tool] then
        pcall(function() _G.__EllaGunSoundConn_MAIN[tool]:Disconnect() end)
    end
    _G.__EllaGunSoundConn_MAIN = _G.__EllaGunSoundConn_MAIN or setmetatable({}, {__mode = "k"})
    _G.__EllaGunSoundConn_MAIN[tool] = tool.DescendantAdded:Connect(function(d)
        if tool:GetAttribute("EllaSoundSwapped") and d:IsA("Sound") then
            -- apply before it gets a chance to play
            swapSound(d)
            if d.Playing then pcall(function() d:Stop() d:Play() end) end
        end
    end)

    -- always flag it so the watcher above also covers sounds created later
    tool:SetAttribute("EllaSoundSwapped", true)
end
end -- [scope]

local applygun, cleargun, getSavedWeaponSkin, toolNeedsGunSkin
do -- [scope]
-- ==================== GUN SKINS ====================
-- Same method as the first script: the skin goes onto the gun's own "Default" part, the skin you
-- really wear (the game's own) is removed, the game is told which skin is equipped (so the bullet
-- changes too), and everything is re-checked EVERY FRAME so a second gun / a stripped texture can
-- never show up.
local function gunDefault(tool)
    local d = tool:FindFirstChild("Default")
    if d and d:IsA("BasePart") then return d end
    local handle = tool:FindFirstChild("Handle")
    return tool:FindFirstChildOfClass("MeshPart") or tool:FindFirstChildWhichIsA("MeshPart")
        or (handle and handle:IsA("MeshPart") and handle) or handle
end
local function isOurSkinPart(v, tool)
    local p = v
    while p and p ~= tool do
        if p:GetAttribute("SaturnSkin") or p.Name == "CurrentSkin" then return true end
        p = p.Parent
    end
    return false
end
local function keepVisible(v, tool)
    return tool.Name == "[Silencer]" and v.Name == "Part"
end
local function restoreHiddenOriginals(tool)
    for _, v in ipairs(tool:GetDescendants()) do
        local t = v:GetAttribute("EllaHidTransparency")
        if t ~= nil then
            if v:IsA("BasePart") or v:IsA("Decal") or v:IsA("Texture") then pcall(function() v.Transparency = t end) end
            v:SetAttribute("EllaHidTransparency", nil)
        end
    end
end

-- The gun body must never stay invisible: if the game had hidden the original body (because the skin you
-- really wear is a model), that "hidden" value is not used when our skin needs the body to be seen.
local function origVisibleT(tool, orig)
    local t = tool:GetAttribute("EllaOrigTransparency")
    if typeof(t) ~= "number" then t = 0 end
    if t >= 0.99 and orig:IsA("MeshPart") then t = 0 end
    return t
end
-- does our skin model have at least one part you can actually see?
local function ourSkinShows(tool)
    for _, v in ipairs(tool:GetDescendants()) do
        if v:IsA("BasePart") and v.Transparency < 0.95 and v.Size.Magnitude > 0.05 and isOurSkinPart(v, tool) then
            return true
        end
    end
    return false
end

-- called every frame while a gun skin is on
function _G.__EllaSuppressDouble_MAIN(tool)
    if not tool or not tool:IsA("Tool") then return end
    if not tool:GetAttribute("CurrentGunSkin") then return end
    local orig = gunDefault(tool)
    if not orig then return end
    local kind = tool:GetAttribute("EllaSkinKind")

    -- keep exactly ONE copy of our skin model
    local seen = false
    for _, v in ipairs(tool:GetDescendants()) do
        if v:GetAttribute("SaturnSkin") then
            if seen then pcall(function() v:Destroy() end) else seen = true end
        end
    end

    if kind == "texture" then
        local tex = tool:GetAttribute("EllaSkinTexture")
        if orig:IsA("MeshPart") and typeof(tex) == "string" and orig.TextureID ~= tex then
            orig.TextureID = tex -- the game stripped it: put it back
        end
        local want = origVisibleT(tool, orig)
        if orig.Transparency ~= want then orig.Transparency = want end
        -- the skin you really wear must not sit on top of ours
        for _, c in ipairs(orig:GetChildren()) do
            if not c:GetAttribute("SaturnSkin") and (c:IsA("MeshPart") or c:IsA("Model") or c:IsA("Part")) then
                pcall(function() c:Destroy() end)
            end
        end
        return
    end

    if not seen then return end
    if not ourSkinShows(tool) then
        -- our model is not visible: first try to make its mesh parts visible, otherwise show the normal gun
        if not tool:GetAttribute("EllaForcedVis") then
            tool:SetAttribute("EllaForcedVis", true)
            for _, v in ipairs(tool:GetDescendants()) do
                if v:IsA("MeshPart") and v.MeshId ~= "" and v.Transparency >= 0.95 and isOurSkinPart(v, tool) then
                    pcall(function() v.Transparency = 0 end)
                end
            end
        end
        if not ourSkinShows(tool) then
            restoreHiddenOriginals(tool)
            local want = origVisibleT(tool, orig)
            if orig.Transparency ~= want then orig.Transparency = want end
            return
        end
    end
    if orig.Transparency < 1 then orig.Transparency = 1 end
    for _, v in ipairs(tool:GetDescendants()) do
        if (v:IsA("BasePart") or v:IsA("Decal") or v:IsA("Texture")) and v.Transparency < 1
            and not isOurSkinPart(v, tool) and not keepVisible(v, tool) then
            if v:GetAttribute("EllaHidTransparency") == nil then v:SetAttribute("EllaHidTransparency", v.Transparency) end
            pcall(function() v.Transparency = 1 end)
        end
    end
end

function applygun(tool, name)
    if not name or name == "" or not tool then return false end
    local handle = tool:FindFirstChild("Handle")
    local orig = gunDefault(tool)
    if not orig then return false end
    local skinmodules = ReplicatedStorage:FindFirstChild("SkinModules")
    if not skinmodules then return false end
    local ok, skinmodulesreq = pcall(function() return require(skinmodules) end)
    if not ok or not skinmodulesreq then return false end
    local toolData = skinmodulesreq[tool.Name]
    if not toolData then return false end
    local info = toolData[name]
    if not info then
        for skinName, skinInfo in pairs(toolData) do
            if string.lower(tostring(skinName)) == string.lower(name) then
                info = skinInfo; name = skinName; break
            end
        end
    end
    if not info then return false end

    loc
            if _G.__EllaTeleportPress_MAIN then _G.__EllaTeleportPress_MAIN() end
            task.delay(0.15, function()
                if _G.__EllaTeleportRelease_MAIN then _G.__EllaTeleportRelease_MAIN() end
            end)
        end)
        wlTpBtn:SetAttribute("LavPrimary", true)
        _G.__EllaTeleportUIRefresh_MAIN = function()
            if PanelLeft and PanelLeft.Parent then RenderWorkspacePanels(leftTitle, rightTitle) end
        end
    
