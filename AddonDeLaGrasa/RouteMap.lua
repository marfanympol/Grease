-- Addon de la grasa - zoomable route map inside the Route tab
--
-- Draws the game's own continent art, with the explored-area art of every zone
-- laid on top for detail, in a viewport that can be zoomed with the wheel,
-- dragged, and enlarged to fill the tab. On top of it: the numbered delivery
-- stops, the suggested route, the flight points already discovered, the boat
-- and zeppelin ports of the player's faction, zone names and the player.
local ADDON, ns = ...
local L = ns.L

local RouteMap = {}
ns.RouteMap = RouteMap

local pcall, type, ipairs, max, min, ceil = pcall, type, ipairs, math.max, math.min, math.ceil

local TOOLBAR_HEIGHT = 30
local MAX_ZOOM_FACTOR = 14 -- relative to the zoom that fits the whole map
local ZOOM_STEP = 1.25
local PIN_SIZE = 24
local MAX_CONTINENT_CHIPS = 4
local ZONE_LABEL_ZOOM = 1.5 -- zone names appear from this zoom factor
local FLIGHT_LABEL_ZOOM = 3 -- flight point names appear from this zoom factor
local FOCUS_ZOOM = 4.5
local ZONE_TYPE = (Enum and Enum.UIMapType and Enum.UIMapType.Zone) or 3

local GROUND_COLOR = { 0.949, 0.757, 0.306, 0.95 }
local FLIGHT_COLOR = { 0.35, 0.85, 1, 0.95 }
local TRANSPORT_COLOR = { 0.78, 0.61, 1, 0.95 }
local HUB_COLOR = { 0.949, 0.757, 0.306, 1 }
local format = string.format
local OUTLINE_COLOR = { 0, 0, 0, 0.6 }
local ACCENT = { 0.949, 0.757, 0.306 }
local INK = { 0.10, 0.08, 0.02 }

--- Reads the tile layout of a map. Returns nil when the client has no art for it.
local function ReadLayer(mapID)
    if not (C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then return nil end
    local ok, layers = pcall(C_Map.GetMapArtLayers, mapID)
    local layer = ok and type(layers) == "table" and layers[1]
    if type(layer) ~= "table" then return nil end
    local ok2, textures = pcall(C_Map.GetMapArtLayerTextures, mapID, 1)
    if not ok2 or type(textures) ~= "table" or #textures == 0 then return nil end
    local width, height = layer.layerWidth, layer.layerHeight
    local tileWidth, tileHeight = layer.tileWidth, layer.tileHeight
    if type(width) ~= "number" or type(height) ~= "number" or type(tileWidth) ~= "number"
        or type(tileHeight) ~= "number" or width <= 0 or height <= 0 or tileWidth <= 0 or tileHeight <= 0 then
        return nil
    end
    return {
        width = width, height = height, tileWidth = tileWidth, tileHeight = tileHeight,
        cols = ceil(width / tileWidth), rows = ceil(height / tileHeight), textures = textures,
    }
end

--- Size on screen and size of the texture file for the last (partial) tile of a strip.
local function EdgeTile(total, tile, index, count)
    if index < count then return tile, tile end
    local pixels = total % tile
    if pixels == 0 then pixels = tile end
    local file = 16
    while file < pixels do file = file * 2 end
    return pixels, file
end

--- Lays the explored-area art of a zone over its rectangle on the continent canvas.
-- Same tiling the game's own map uses for explored areas.
local function AddExploredArt(canvas, continentLayer, zoneID, minX, minY, maxX)
    if not (C_MapExplorationInfo and C_MapExplorationInfo.GetExploredMapTextures) then return end
    local zoneLayer = ReadLayer(zoneID)
    if not zoneLayer then return end
    local ok, explored = pcall(C_MapExplorationInfo.GetExploredMapTextures, zoneID)
    if not ok or type(explored) ~= "table" or #explored == 0 then return end

    local scale = ((maxX - minX) * continentLayer.width) / zoneLayer.width
    if scale <= 0 then return end
    local holder = CreateFrame("Frame", nil, canvas)
    holder:SetSize(zoneLayer.width, zoneLayer.height)
    holder:SetScale(scale)
    holder:SetPoint("TOPLEFT", canvas, "TOPLEFT", (minX * continentLayer.width) / scale,
        -(minY * continentLayer.height) / scale)

    local tileWidth, tileHeight = zoneLayer.tileWidth, zoneLayer.tileHeight
    for _, info in ipairs(explored) do
        if not info.isShownByMouseOver and type(info.fileDataIDs) == "table"
            and type(info.textureWidth) == "number" and type(info.textureHeight) == "number" then
            local wide = ceil(info.textureWidth / tileWidth)
            local tall = ceil(info.textureHeight / tileHeight)
            for row = 1, tall do
                local pixelHeight, fileHeight = EdgeTile(info.textureHeight, tileHeight, row, tall)
                for col = 1, wide do
                    local pixelWidth, fileWidth = EdgeTile(info.textureWidth, tileWidth, col, wide)
                    local fileID = info.fileDataIDs[(row - 1) * wide + col]
                    if fileID then
                        local texture = holder:CreateTexture(nil, "ARTWORK", nil, info.isDrawOnTopLayer and 2 or 1)
                        texture:SetSize(pixelWidth, pixelHeight)
                        texture:SetTexCoord(0, pixelWidth / fileWidth, 0, pixelHeight / fileHeight)
                        texture:SetPoint("TOPLEFT", holder, "TOPLEFT", (info.offsetX or 0) + tileWidth * (col - 1),
                            -((info.offsetY or 0) + tileHeight * (row - 1)))
                        texture:SetTexture(fileID, nil, nil, "TRILINEAR")
                    end
                end
            end
        end
    end
end

function RouteMap.Create(parent, options)
    local W = ns.Widgets
    local COLOR = W.COLOR

    local panel = CreateFrame("Frame", nil, parent)
    local background = W.Rounded(panel, "BACKGROUND", COLOR.panel)
    background:SetAllPoints()
    W.AddBorder(panel)

    local state = { mapID = nil, map = nil, zoom = 1, x = 0, y = 0, expanded = false,
        viewWidth = 1, viewHeight = 1 }
    local built = {} -- [continent mapID] = { canvas, layer, zones } or false

    -- toolbar ----------------------------------------------------------
    local toolbar = CreateFrame("Frame", nil, panel)
    toolbar:SetPoint("TOPLEFT", 1, -1)
    toolbar:SetPoint("TOPRIGHT", -1, -1)
    toolbar:SetHeight(TOOLBAR_HEIGHT - 1)
    local toolbarLine = W.Fill(toolbar, "ARTWORK", COLOR.line)
    toolbarLine:SetPoint("BOTTOMLEFT")
    toolbarLine:SetPoint("BOTTOMRIGHT")
    toolbarLine:SetHeight(1)

    -- viewport ---------------------------------------------------------
    local view = CreateFrame("Frame", nil, panel)
    view:SetPoint("TOPLEFT", 1, -TOOLBAR_HEIGHT)
    if view.SetClipsChildren then view:SetClipsChildren(true) end
    view:EnableMouse(true)
    view:EnableMouseWheel(true)
    local viewBg = W.Fill(view, "BACKGROUND", { 0.02, 0.025, 0.035, 1 })
    viewBg:SetAllPoints()

    local overlay = CreateFrame("Frame", nil, view)
    overlay:SetAllPoints()
    overlay:SetFrameLevel((view:GetFrameLevel() or 1) + 20)

    local message = W.Text(view, "Small", "CENTER")
    message:SetPoint("CENTER")
    message:SetWordWrap(true)
    message:SetText(L.MAP_UNAVAILABLE)
    message:Hide()

    local mapName = W.Text(toolbar, "Body", "RIGHT")

    -- legend, bottom-left corner of the map
    local legend = CreateFrame("Frame", nil, view)
    legend:SetFrameLevel((view:GetFrameLevel() or 1) + 40)
    legend:SetPoint("BOTTOMLEFT", 8, 8)
    local legendBg = W.Rounded(legend, "BACKGROUND", { 0.04, 0.045, 0.06, 0.85 }, 0, true)
    legendBg:SetAllPoints()
    W.AddBorder(legend)
    local legendY = -8
    local function LegendRow(shape, color, text, isLine)
        local mark
        if isLine then
            mark = W.Fill(legend, "ARTWORK", color)
            mark:SetSize(16, 3)
            mark:SetPoint("LEFT", legend, "TOPLEFT", 9, legendY - 6)
        else
            mark = W.Shape(legend, shape, "ARTWORK", color)
            mark:SetSize(12, 12)
            mark:SetPoint("LEFT", legend, "TOPLEFT", 11, legendY - 6)
        end
        local label = W.Text(legend, "Small")
        label:SetPoint("LEFT", legend, "TOPLEFT", 32, legendY - 6)
        label:SetText(text)
        legendY = legendY - 16
        return (label:GetStringWidth() or 80) + 44
    end
    local legendWidth = 0
    for _, entry in ipairs({
        { "circle", ACCENT, L.LEGEND_EXACT }, { "ring", ACCENT, L.LEGEND_ZONE },
        { nil, GROUND_COLOR, L.LEGEND_GROUND, true }, { nil, FLIGHT_COLOR, L.LEGEND_FLIGHT, true },
        { nil, TRANSPORT_COLOR, L.LEGEND_TRANSPORT, true }, { "circle", FLIGHT_COLOR, L.LEGEND_NODE },
        { "circle", TRANSPORT_COLOR, L.LEGEND_PORT }, { "arrow", { 1, 1, 1, 1 }, L.LEGEND_YOU },
    }) do
        legendWidth = math.max(legendWidth, LegendRow(entry[1], entry[2], entry[3], entry[4]))
    end
    legend:SetSize(legendWidth, -legendY + 8)

    -- building a continent (once) --------------------------------------
    local function BuildContinent(mapID)
        if built[mapID] ~= nil then return built[mapID] or nil end
        local layer = ReadLayer(mapID)
        if not layer then
            built[mapID] = false
            return nil
        end
        local canvas = CreateFrame("Frame", nil, view)
        canvas:SetSize(layer.width, layer.height)
        if canvas.SetClipsChildren then canvas:SetClipsChildren(true) end
        local index = 0
        for row = 1, layer.rows do
            for col = 1, layer.cols do
                index = index + 1
                if layer.textures[index] then
                    local tile = canvas:CreateTexture(nil, "BACKGROUND")
                    tile:SetSize(layer.tileWidth, layer.tileHeight)
                    tile:SetPoint("TOPLEFT", canvas, "TOPLEFT", (col - 1) * layer.tileWidth, -(row - 1) * layer.tileHeight)
                    tile:SetTexture(layer.textures[index], nil, nil, "TRILINEAR")
                end
            end
        end

        local zones = {}
        if C_Map.GetMapChildrenInfo and C_Map.GetMapRectOnMap then
            local ok, children = pcall(C_Map.GetMapChildrenInfo, mapID, ZONE_TYPE, false)
            if ok and type(children) == "table" then
                for _, child in ipairs(children) do
                    local okRect, minX, maxX, minY, maxY = pcall(C_Map.GetMapRectOnMap, child.mapID, mapID)
                    if okRect and type(minX) == "number" and type(maxX) == "number" and type(minY) == "number"
                        and type(maxY) == "number" and maxX > minX and maxY > minY then
                        zones[#zones + 1] = { name = child.name, x = (minX + maxX) / 2, y = (minY + maxY) / 2 }
                        pcall(AddExploredArt, canvas, layer, child.mapID, minX, minY, maxX)
                    end
                end
            end
        end
        canvas:Hide()
        built[mapID] = { canvas = canvas, layer = layer, zones = zones }
        return built[mapID]
    end

    -- overlay pools ----------------------------------------------------
    local pins, lines, dots, labels = {}, {}, {}, {}
    local used = { pins = 0, lines = 0, dots = 0, labels = 0 }

    local playerGlow = W.Shape(overlay, "glow", "ARTWORK", { 0, 0, 0, 0.95 })
    playerGlow:SetSize(34, 34)
    playerGlow:Hide()
    local playerArrow = W.Shape(overlay, "arrow", "OVERLAY", { 1, 1, 1, 1 })
    playerArrow:SetSize(18, 18)
    playerArrow:Hide()

    local function ResetPools()
        playerGlow:Hide()
        playerArrow:Hide()
        for _, pin in ipairs(pins) do
            pin:Hide()
            pin.spot = nil
        end
        for _, line in ipairs(lines) do line:Hide() end
        for _, dot in ipairs(dots) do dot:Hide() end
        for _, label in ipairs(labels) do label:Hide() end
        used.pins, used.lines, used.dots, used.labels = 0, 0, 0, 0
    end

    local function PinOnEnter(self)
        ns.Map.PinOnEnter(self)
        if self.stop and self.stop.leg and GameTooltip then
            GameTooltip:AddLine(ns.UI.LegText(self.stop, true), 0.35, 0.85, 1, true)
            GameTooltip:Show()
        end
    end

    local function AddPin(x, y, stop)
        used.pins = used.pins + 1
        local pin = pins[used.pins]
        if not pin then
            pin = CreateFrame("Button", nil, overlay)
            pin:SetSize(PIN_SIZE, PIN_SIZE)
            pin.glow = W.Shape(pin, "glow", "BACKGROUND", { 0, 0, 0, 0.9 })
            pin.glow:SetPoint("TOPLEFT", -9, 9)
            pin.glow:SetPoint("BOTTOMRIGHT", 9, -9)
            pin.backing = W.Shape(pin, "circle", "BORDER", { 0.05, 0.05, 0.06, 1 })
            pin.backing:SetPoint("TOPLEFT", -2, 2)
            pin.backing:SetPoint("BOTTOMRIGHT", 2, -2)
            pin.icon = W.Shape(pin, "circle", "ARTWORK")
            pin.icon:SetAllPoints()
            pin.number = W.Text(pin, "Strong", "CENTER")
            pin.number:SetPoint("CENTER", 0, 0)
            pin.number:SetShadowColor(0, 0, 0, 0)
            pin:SetScript("OnEnter", PinOnEnter)
            pin:SetScript("OnLeave", ns.Map.PinOnLeave)
            pin:SetScript("OnClick", function(self) if self.spot then ns.Map.SetWaypoint(self.spot) end end)
            pins[used.pins] = pin
        end
        local spot = stop.spot
        pin.spot, pin.stop = spot, stop
        -- exact spot: filled disc with a dark number; zone-only: ring with a light number
        pin.icon:SetTexture(spot.approx and ns.Map.PIN_TEXTURE_APPROX or ns.Map.PIN_TEXTURE)
        pin.icon:SetVertexColor(ACCENT[1], ACCENT[2], ACCENT[3], 1)
        if spot.approx then
            pin.number:SetTextColor(ACCENT[1], ACCENT[2], ACCENT[3])
        else
            pin.number:SetTextColor(INK[1], INK[2], INK[3])
        end
        pin.number:SetText(tostring(stop.order))
        pin:ClearAllPoints()
        pin:SetPoint("CENTER", view, "TOPLEFT", x, -y)
        pin:Show()
    end

    local function RawLine(x1, y1, x2, y2, color, thickness)
        if not overlay.CreateLine then return end
        used.lines = used.lines + 1
        local line = lines[used.lines]
        if not line then
            line = overlay:CreateLine(nil, "BACKGROUND")
            if not line then return end
            lines[used.lines] = line
        end
        line:SetColorTexture(color[1], color[2], color[3], color[4])
        line:SetThickness(thickness)
        line:SetStartPoint("TOPLEFT", view, x1, -y1)
        line:SetEndPoint("TOPLEFT", view, x2, -y2)
        line:Show()
    end

    --- A route segment: dark outline first so it reads on any terrain.
    local function AddLine(x1, y1, x2, y2, color, thickness)
        RawLine(x1, y1, x2, y2, OUTLINE_COLOR, thickness + 3)
        RawLine(x1, y1, x2, y2, color, thickness)
    end

    local function AddDot(x, y, color, size)
        used.dots = used.dots + 1
        local dot = dots[used.dots]
        if not dot then
            dot = W.Shape(overlay, "circle", "BORDER")
            dots[used.dots] = dot
        end
        dot:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        dot:SetSize(size, size)
        dot:ClearAllPoints()
        dot:SetPoint("CENTER", view, "TOPLEFT", x, -y)
        dot:Show()
    end

    local function AddLabel(x, y, text, color, offsetY)
        used.labels = used.labels + 1
        local label = labels[used.labels]
        if not label then
            label = overlay:CreateFontString(nil, "BORDER", "AddonDeLaGrasaFontSmall")
            label:SetShadowOffset(1, -1)
            labels[used.labels] = label
        end
        label:SetText(text or "")
        label:SetTextColor(color[1], color[2], color[3], color[4] or 1)
        label:ClearAllPoints()
        label:SetPoint("CENTER", view, "TOPLEFT", x, -(y + (offsetY or 0)))
        label:Show()
    end

    -- layout -----------------------------------------------------------
    local function FitZoom()
        local layer = state.map.layer
        return min(state.viewWidth / layer.width, state.viewHeight / layer.height)
    end

    local function InView(x, y, margin)
        margin = margin or 0
        return x >= -margin and x <= state.viewWidth + margin and y >= -margin and y <= state.viewHeight + margin
    end

    local function Layout()
        ResetPools()
        local map = state.map
        if not map then
            message:Show()
            legend:Hide()
            mapName:SetText("")
            return
        end
        message:Hide()
        legend:Show()

        local layer = map.layer
        local fit = FitZoom()
        state.zoom = max(fit, min(fit * MAX_ZOOM_FACTOR, state.zoom))
        local zoom = state.zoom
        local width, height = layer.width * zoom, layer.height * zoom
        -- keep the map inside the viewport: centred when smaller, clamped when larger
        if width <= state.viewWidth then
            state.x = (state.viewWidth - width) / 2
        else
            state.x = max(state.viewWidth - width, min(0, state.x))
        end
        if height <= state.viewHeight then
            state.y = (state.viewHeight - height) / 2
        else
            state.y = max(state.viewHeight - height, min(0, state.y))
        end

        -- the art is built once at native size; zoom and pan only scale and move it
        map.canvas:SetScale(zoom)
        map.canvas:ClearAllPoints()
        map.canvas:SetPoint("TOPLEFT", view, "TOPLEFT", state.x / zoom, -state.y / zoom)
        map.canvas:Show()

        local function ToView(mapX, mapY)
            return state.x + mapX * width, state.y + mapY * height
        end
        local factor = zoom / fit

        if factor >= ZONE_LABEL_ZOOM then
            for _, zone in ipairs(map.zones) do
                local x, y = ToView(zone.x, zone.y)
                if InView(x, y) then AddLabel(x, y, zone.name, { 1, 0.95, 0.8, 0.55 }) end
            end
        end

        local route = ns.Route.Get()

        for _, node in ipairs(route.flights[state.mapID] or {}) do
            local x, y = ToView(node.cx, node.cy)
            if InView(x, y) then
                AddDot(x, y, { 0, 0, 0, 0.85 }, 11)
                AddDot(x, y, FLIGHT_COLOR, 7)
                if factor >= FLIGHT_LABEL_ZOOM then AddLabel(x, y, node.name, { 0.6, 0.9, 1, 0.9 }, 9) end
            end
        end

        -- route lines, segment by segment in travel order
        local usedPorts = {}
        for _, stop in ipairs(route.stops) do
            for _, segment in ipairs(stop.leg and stop.leg.segments or {}) do
                local from, to = segment.from, segment.to
                local fromHere = from.continent == state.mapID and from.cx
                local toHere = to.continent == state.mapID and to.cx
                local crossing = segment.mode == "boat" or segment.mode == "zeppelin"
                if crossing then usedPorts[from], usedPorts[to] = to, from end
                if fromHere and toHere then
                    local x1, y1 = ToView(from.cx, from.cy)
                    local x2, y2 = ToView(to.cx, to.cy)
                    if segment.mode == "ground" then
                        AddLine(x1, y1, x2, y2, GROUND_COLOR, 2)
                    elseif segment.mode == "flight" then
                        AddLine(x1, y1, x2, y2, FLIGHT_COLOR, 3)
                    else
                        AddLine(x1, y1, x2, y2, TRANSPORT_COLOR, 3)
                    end
                end
            end
        end

        -- ports the player's faction can use; the ones on the route say where they lead
        for _, port in ipairs(route.ports) do
            if port.continent == state.mapID and port.cx then
                local x, y = ToView(port.cx, port.cy)
                if InView(x, y) then
                    local other = usedPorts[port]
                    AddDot(x, y, { 0, 0, 0, 0.85 }, other and 15 or 11)
                    AddDot(x, y, TRANSPORT_COLOR, other and 11 or 7)
                    if other and other.continent ~= state.mapID then
                        AddLabel(x, y, port.name .. "  >  " .. (other.name or "?"), { 0.85, 0.72, 1, 1 }, 13)
                    elseif other or factor >= FLIGHT_LABEL_ZOOM then
                        AddLabel(x, y, port.name, { 0.85, 0.72, 1, 0.9 }, 12)
                    end
                end
            end
        end

        local hub = route.hub
        if hub and hub.continent == state.mapID and hub.cx then
            local x, y = ToView(hub.cx, hub.cy)
            if InView(x, y) then
                AddDot(x, y, { 0, 0, 0, 0.85 }, 15)
                AddDot(x, y, HUB_COLOR, 11)
                AddLabel(x, y, format(L.ROUTE_HUB, hub.npc or "", hub.name or ""), HUB_COLOR, 12)
            end
        end

        for _, stop in ipairs(route.stops) do
            if stop.continent == state.mapID and stop.cx then
                local x, y = ToView(stop.cx, stop.cy)
                if InView(x, y) then AddPin(x, y, stop) end
            end
        end

        local start = route.start
        if start and start.continent == state.mapID and start.cx then
            local x, y = ToView(start.cx, start.cy)
            if InView(x, y) then
                playerGlow:ClearAllPoints()
                playerGlow:SetPoint("CENTER", view, "TOPLEFT", x, -y)
                playerGlow:Show()
                playerArrow:ClearAllPoints()
                playerArrow:SetPoint("CENTER", view, "TOPLEFT", x, -y)
                if playerArrow.SetRotation and GetPlayerFacing then
                    local ok, facing = pcall(GetPlayerFacing)
                    playerArrow:SetRotation((ok and type(facing) == "number") and facing or 0)
                end
                playerArrow:Show()
            end
        end
        mapName:SetText(ns.Map.MapName(state.mapID) or "")
    end

    local chips = {}
    local function UpdateChips()
        for _, chip in ipairs(chips) do chip:SetActive(chip.mapID == state.mapID) end
    end

    local function SetMap(mapID)
        if state.map then state.map.canvas:Hide() end
        local map = mapID and BuildContinent(mapID) or nil
        state.mapID, state.map = map and mapID or nil, map
        if map then
            state.zoom = FitZoom()
            state.x, state.y = 0, 0
        end
        UpdateChips()
        Layout()
        return map ~= nil
    end

    --- Zooms by factor keeping the point (anchorX, anchorY) of the viewport still.
    local function ZoomAt(factor, anchorX, anchorY)
        if not state.map then return end
        local fit = FitZoom()
        local old = state.zoom
        local new = max(fit, min(fit * MAX_ZOOM_FACTOR, old * factor))
        if new == old then return end
        local ratio = new / old
        state.x = anchorX - (anchorX - state.x) * ratio
        state.y = anchorY - (anchorY - state.y) * ratio
        state.zoom = new
        Layout()
    end

    local function CursorInView()
        local left, top = view:GetLeft(), view:GetTop()
        local scale = view:GetEffectiveScale()
        if not left or not top or not scale or scale <= 0 or not GetCursorPosition then
            return state.viewWidth / 2, state.viewHeight / 2
        end
        local cursorX, cursorY = GetCursorPosition()
        return cursorX / scale - left, top - cursorY / scale
    end

    view:SetScript("OnMouseWheel", function(_, delta)
        local x, y = CursorInView()
        ZoomAt(delta > 0 and ZOOM_STEP or 1 / ZOOM_STEP, x, y)
    end)

    -- drag to pan
    local dragX, dragY
    local function StopDrag()
        dragX, dragY = nil, nil
        view:SetScript("OnUpdate", nil)
    end
    view:SetScript("OnMouseDown", function(_, button)
        if button ~= "LeftButton" or not state.map then return end
        dragX, dragY = CursorInView()
        view:SetScript("OnUpdate", function()
            if not dragX then return end
            local x, y = CursorInView()
            if x ~= dragX or y ~= dragY then
                state.x, state.y = state.x + (x - dragX), state.y + (y - dragY)
                dragX, dragY = x, y
                Layout()
            end
        end)
    end)
    view:SetScript("OnMouseUp", StopDrag)
    view:SetScript("OnHide", StopDrag)

    -- toolbar buttons --------------------------------------------------
    local function MakeChip(label, onClick)
        local chip = W.CreateButton(toolbar, label, 60, onClick)
        chip:SetHeight(20)
        chip:FitToText(18)
        function chip:SetActive(isActive)
            local color = isActive and COLOR.accent or COLOR.dim
            self.label:SetTextColor(color[1], color[2], color[3])
        end
        chip:SetActive(false)
        return chip
    end

    local previous
    for index, continent in ipairs(ns.Map.GetContinents()) do
        if index <= MAX_CONTINENT_CHIPS then
            local chip = MakeChip(continent.name, function() SetMap(continent.mapID) end)
            chip.mapID = continent.mapID
            if previous then
                chip:SetPoint("LEFT", previous, "RIGHT", 4, 0)
            else
                chip:SetPoint("LEFT", 5, 0)
            end
            chips[#chips + 1] = chip
            previous = chip
        end
    end

    local expand
    local function ApplySize()
        local width = state.expanded and options.fullWidth or options.width
        panel:ClearAllPoints()
        panel:SetPoint("TOPLEFT", state.expanded and options.fullX or options.x, options.y)
        panel:SetSize(width, options.height)
        state.viewWidth, state.viewHeight = width - 2, options.height - TOOLBAR_HEIGHT - 1
        view:SetSize(state.viewWidth, state.viewHeight)
        message:SetWidth(state.viewWidth - 60)
        expand.label:SetText(state.expanded and L.MAP_SHRINK or L.MAP_EXPAND)
    end

    local function CenterOn(mapX, mapY)
        local layer = state.map.layer
        state.x = state.viewWidth / 2 - mapX * layer.width * state.zoom
        state.y = state.viewHeight / 2 - mapY * layer.height * state.zoom
    end

    expand = W.CreateButton(toolbar, L.MAP_EXPAND, 80, function()
        -- keep the same map point in the middle of the viewport
        local centerX, centerY
        if state.map then
            centerX = (state.viewWidth / 2 - state.x) / (state.map.layer.width * state.zoom)
            centerY = (state.viewHeight / 2 - state.y) / (state.map.layer.height * state.zoom)
        end
        state.expanded = not state.expanded
        ApplySize()
        if options.onExpand then options.onExpand(state.expanded) end
        if state.map then
            state.zoom = max(state.zoom, FitZoom())
            CenterOn(centerX, centerY)
        end
        Layout()
    end)
    expand:SetHeight(20)
    expand:SetWidth(max(L.MAP_EXPAND:len(), L.MAP_SHRINK:len()) * 7 + 22)
    expand:SetPoint("RIGHT", -5, 0)

    local zoomIn = W.CreateButton(toolbar, "+", 22, function()
        ZoomAt(ZOOM_STEP, state.viewWidth / 2, state.viewHeight / 2)
    end)
    zoomIn:SetHeight(20)
    zoomIn:SetPoint("RIGHT", expand, "LEFT", -4, 0)
    local zoomOut = W.CreateButton(toolbar, "-", 22, function()
        ZoomAt(1 / ZOOM_STEP, state.viewWidth / 2, state.viewHeight / 2)
    end)
    zoomOut:SetHeight(20)
    zoomOut:SetPoint("RIGHT", zoomIn, "LEFT", -4, 0)
    mapName:SetPoint("RIGHT", zoomOut, "LEFT", -10, 0)

    ApplySize()

    -- public -----------------------------------------------------------
    function panel:GetMapID()
        return state.mapID
    end

    --- First map to show: the player's continent if a stop is there, else the first stop's.
    local function DefaultMap()
        local route = ns.Route.Get()
        local first
        for _, stop in ipairs(route.stops) do
            if stop.continent then
                first = first or stop.continent
                if route.start and route.start.continent == stop.continent then return stop.continent end
            end
        end
        if first then return first end
        if route.start and route.start.continent then return route.start.continent end
        local continents = ns.Map.GetContinents()
        return continents[1] and continents[1].mapID or nil
    end

    function panel:Refresh()
        if not state.map then
            SetMap(DefaultMap())
        else
            Layout()
        end
    end

    --- Zooms into a delivery: its spot when known, otherwise the middle of its zone.
    function panel:Focus(mapID, x, y)
        if not mapID then return end
        local continentID = ns.Map.ContinentOf(mapID)
        if not continentID then return end
        local mapX, mapY = ns.Map.Translate({ mapID = mapID, x = x or 0.5, y = y or 0.5 }, continentID)
        if not mapX then return end
        if state.mapID ~= continentID and not SetMap(continentID) then return end
        state.zoom = FitZoom() * FOCUS_ZOOM
        CenterOn(mapX, mapY)
        Layout()
    end

    return panel
end
