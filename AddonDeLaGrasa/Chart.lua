-- Addon de la grasa - price chart
--
-- Two modes:
--   * history: the daily values this add-on has written down, on a time axis,
--     with TSM's 60-day average and region average as reference lines;
--   * trend: when there are fewer than two days written down, TSM's own
--     averages (60 days, 14 days, recent, now) shown side by side.
-- A crosshair follows the mouse and reads out the nearest day.
local ADDON, ns = ...

local Chart = {}
ns.Chart = Chart

local floor, ceil, max, min, abs, huge, log10, format, ipairs = math.floor, math.ceil, math.max, math.min, math.abs,
    math.huge, math.log10, string.format, ipairs

local DAY = 86400
local PAD_LEFT, PAD_RIGHT, PAD_TOP, PAD_BOTTOM = 62, 18, 16, 28
local GRID_LINES = 4

--- Short money label for the axis: 1.2k g, 35g, 4.5g, 80s, 12c
local function AxisMoney(copper)
    if copper >= 10000000 then return format("%.0fk g", copper / 10000000) end
    if copper >= 1000000 then return format("%.0fg", copper / 10000) end
    if copper >= 100000 then return format("%.0fg", copper / 10000) end
    if copper >= 10000 then
        local gold = copper / 10000
        return gold == floor(gold) and format("%dg", gold) or format("%.1fg", gold)
    end
    if copper >= 100 then return format("%ds", floor(copper / 100 + 0.5)) end
    return format("%dc", floor(copper + 0.5))
end

--- A "nice" step for the axis (1, 2, 2.5 or 5 times a power of ten).
local function NiceStep(span)
    if span <= 0 then return 1 end
    local rough = span / GRID_LINES
    local power = 10 ^ floor(log10(rough))
    for _, factor in ipairs({ 1, 2, 2.5, 5, 10 }) do
        if factor * power >= rough then return factor * power end
    end
    return 10 * power
end

function Chart.Create(parent, width, height)
    local W = ns.Widgets
    local COLOR = W.COLOR
    local chart = CreateFrame("Frame", nil, parent)
    chart:SetSize(width, height)
    chart:EnableMouse(true)

    local plotWidth = width - PAD_LEFT - PAD_RIGHT
    local plotHeight = height - PAD_TOP - PAD_BOTTOM
    local plot = CreateFrame("Frame", nil, chart)
    plot:SetPoint("TOPLEFT", PAD_LEFT, -PAD_TOP)
    plot:SetSize(plotWidth, plotHeight)

    local pools = { line = {}, label = {}, dot = {}, grid = {} }
    local used = { line = 0, label = 0, dot = 0, grid = 0 }

    local function Reset()
        for kind, list in pairs(pools) do
            for _, object in ipairs(list) do object:Hide() end
            used[kind] = 0
        end
    end

    local function Line(x1, y1, x2, y2, color, thickness, layer)
        used.line = used.line + 1
        local line = pools.line[used.line]
        if not line then
            line = plot:CreateLine(nil, "ARTWORK")
            pools.line[used.line] = line
        end
        line:SetDrawLayer(layer or "ARTWORK")
        line:SetColorTexture(color[1], color[2], color[3], color[4] or 1)
        line:SetThickness(thickness)
        line:SetStartPoint("BOTTOMLEFT", plot, x1, y1)
        line:SetEndPoint("BOTTOMLEFT", plot, x2, y2)
        line:Show()
        return line
    end

    local function Grid(y, color)
        used.grid = used.grid + 1
        local grid = pools.grid[used.grid]
        if not grid then
            grid = W.Fill(plot, "BACKGROUND", COLOR.line)
            pools.grid[used.grid] = grid
        end
        grid:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        grid:ClearAllPoints()
        grid:SetPoint("BOTTOMLEFT", plot, "BOTTOMLEFT", 0, y)
        grid:SetSize(plotWidth, 1)
        grid:Show()
    end

    local function Label(text, anchor, x, y, justify, color)
        used.label = used.label + 1
        local label = pools.label[used.label]
        if not label then
            label = W.Text(chart, "Small")
            pools.label[used.label] = label
        end
        label:SetJustifyH(justify or "CENTER")
        label:SetText(text)
        local c = color or COLOR.dim
        label:SetTextColor(c[1], c[2], c[3], c[4] or 1)
        label:ClearAllPoints()
        label:SetPoint(anchor, plot, "BOTTOMLEFT", x, y)
        label:Show()
        return label
    end

    local function Dot(x, y, color, size)
        used.dot = used.dot + 1
        local dot = pools.dot[used.dot]
        if not dot then
            dot = W.Shape(plot, "circle", "OVERLAY")
            pools.dot[used.dot] = dot
        end
        dot:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        dot:SetSize(size, size)
        dot:ClearAllPoints()
        dot:SetPoint("CENTER", plot, "BOTTOMLEFT", x, y)
        dot:Show()
    end

    local message = W.Text(chart, "Small", "CENTER")
    message:SetPoint("CENTER", plot, "CENTER")
    message:SetWidth(plotWidth - 40)
    message:SetWordWrap(true)

    -- crosshair
    local cross = W.Fill(plot, "OVERLAY", { 1, 1, 1, 0.25 })
    cross:SetWidth(1)
    cross:Hide()
    local readout = CreateFrame("Frame", nil, chart)
    readout:SetFrameLevel(chart:GetFrameLevel() + 5)
    local readoutBg = W.Rounded(readout, "BACKGROUND", { 0.05, 0.055, 0.07, 0.95 })
    readoutBg:SetAllPoints()
    readout.text = W.Text(readout, "Small")
    readout.text:SetPoint("TOPLEFT", 8, -6)
    readout.text:SetJustifyV("TOP")
    readout.text:SetWordWrap(true)
    readout.text:SetSpacing(2)
    readout:Hide()

    local points = {} -- { x, label, values = { {name, value, color}, ... } } used by the crosshair

    local function Scale(lo, hi)
        if lo == huge then lo, hi = 0, 1 end
        if hi - lo < hi * 0.02 then lo, hi = lo * 0.9, hi * 1.1 + 1 end
        local step = NiceStep(hi - lo)
        lo = floor(lo / step) * step
        hi = ceil(hi / step) * step
        if lo < 0 then lo = 0 end
        return lo, hi, step
    end

    local function DrawAxis(lo, hi, step)
        local value = lo
        while value <= hi + step * 0.01 do
            local y = (value - lo) / (hi - lo) * plotHeight
            Grid(y, COLOR.line)
            Label(AxisMoney(value), "RIGHT", -8, y, "RIGHT")
            value = value + step
        end
    end

    local function Polyline(coords, color)
        for i = 2, #coords do
            local a, b = coords[i - 1], coords[i]
            Line(a[1], a[2], b[1], b[2], { 0, 0, 0, 0.55 }, 4, "BORDER")
            Line(a[1], a[2], b[1], b[2], color, 2)
        end
        for _, c in ipairs(coords) do Dot(c[1], c[2], color, #coords > 40 and 3 or 5) end
    end

    --- series: { { name, color, values = { [x] = value } } }, references: { { name, value, color } }
    function chart:ShowHistory(entries, days, references, series)
        Reset()
        message:Hide()
        wipe(points)
        local today = floor(time() / DAY)
        local first = today - days + 1
        local lo, hi = huge, 0
        local visible = {}
        for _, entry in ipairs(entries) do
            if entry.d >= first then visible[#visible + 1] = entry end
        end
        for _, s in ipairs(series) do
            for _, entry in ipairs(visible) do
                local value = entry[s.key]
                if value then lo, hi = min(lo, value), max(hi, value) end
            end
        end
        for _, ref in ipairs(references) do
            if ref.value then lo, hi = min(lo, ref.value), max(hi, ref.value) end
        end
        local step
        lo, hi, step = Scale(lo, hi)
        DrawAxis(lo, hi, step)

        local span = max(1, today - first)
        local function X(day) return (day - first) / span * plotWidth end
        local function Y(value) return (value - lo) / (hi - lo) * plotHeight end

        -- date labels: first, middle, last
        for _, day in ipairs({ first, first + floor(span / 2), today }) do
            Label(date("%d/%m", day * DAY + 43200), "TOP", X(day), -8)
        end

        for _, ref in ipairs(references) do
            if ref.value then
                local y = Y(ref.value)
                -- dashed reference line
                local dash, gap, x = 6, 5, 0
                while x < plotWidth do
                    Line(x, y, min(plotWidth, x + dash), y, ref.color, 1, "BACKGROUND")
                    x = x + dash + gap
                end
                Label(ref.name, "BOTTOMRIGHT", plotWidth - 2, y + 2, "RIGHT", ref.color)
            end
        end

        for _, s in ipairs(series) do
            local coords = {}
            for _, entry in ipairs(visible) do
                if entry[s.key] then coords[#coords + 1] = { X(entry.d), Y(entry[s.key]) } end
            end
            Polyline(coords, s.color)
        end

        for _, entry in ipairs(visible) do
            local values = {}
            for _, s in ipairs(series) do
                if entry[s.key] then values[#values + 1] = { s.name, entry[s.key], s.color } end
            end
            points[#points + 1] = { x = X(entry.d), label = date("%d/%m/%Y", entry.d * DAY + 43200), values = values }
        end
    end

    --- columns: { { label, value } } drawn evenly left to right
    function chart:ShowTrend(columns, color, note)
        Reset()
        wipe(points)
        local lo, hi = huge, 0
        for _, column in ipairs(columns) do
            if column.value then lo, hi = min(lo, column.value), max(hi, column.value) end
        end
        if lo == huge then
            message:SetText(note or "")
            message:Show()
            return
        end
        message:Hide()
        local step
        lo, hi, step = Scale(lo, hi)
        DrawAxis(lo, hi, step)
        local count = #columns
        local coords = {}
        for i, column in ipairs(columns) do
            local x = (i - 0.5) / count * plotWidth
            Label(column.label, "TOP", x, -8)
            if column.value then
                local y = (column.value - lo) / (hi - lo) * plotHeight
                coords[#coords + 1] = { x, y }
                Label(ns.Money(column.value), "BOTTOM", x, y + 8, "CENTER", { 1, 1, 1, 0.9 })
                points[#points + 1] = { x = x, label = column.label, values = { { column.label, column.value, color } } }
            end
        end
        Polyline(coords, color)
        if note then Label(note, "TOPLEFT", 0, plotHeight + 14, "LEFT") end
    end

    function chart:ShowMessage(text)
        Reset()
        wipe(points)
        message:SetText(text)
        message:Show()
    end

    -- the readout is rebuilt only when the point under the cursor changes, not every frame
    local shown
    chart:SetScript("OnUpdate", function()
        if not chart:IsMouseOver() or #points == 0 then
            if shown then
                cross:Hide()
                readout:Hide()
                shown = nil
            end
            return
        end
        local scale = plot:GetEffectiveScale()
        local left = plot:GetLeft()
        if not left or not scale or scale <= 0 then return end
        local cursor = GetCursorPosition() / scale - left
        local best, distance = nil, huge
        for _, point in ipairs(points) do
            local d = abs(point.x - cursor)
            if d < distance then best, distance = point, d end
        end
        if not best or best == shown then return end
        shown = best
        cross:ClearAllPoints()
        cross:SetPoint("BOTTOMLEFT", plot, "BOTTOMLEFT", best.x, 0)
        cross:SetHeight(plotHeight)
        cross:Show()
        local lines = { "|cffffffff" .. best.label .. "|r" }
        for _, value in ipairs(best.values) do
            local c = value[3]
            lines[#lines + 1] = format("|cff%02x%02x%02x%s|r  %s", c[1] * 255, c[2] * 255, c[3] * 255, value[1],
                ns.Money(value[2]))
        end
        readout.text:SetWidth(200)
        readout.text:SetText(table.concat(lines, "\n"))
        readout:SetSize(216, (readout.text:GetStringHeight() or 40) + 12)
        readout:ClearAllPoints()
        local side = best.x > plotWidth * 0.6
        readout:SetPoint(side and "TOPRIGHT" or "TOPLEFT", plot, "TOPLEFT", best.x + (side and -10 or 10), -4)
        readout:Show()
    end)

    return chart
end
