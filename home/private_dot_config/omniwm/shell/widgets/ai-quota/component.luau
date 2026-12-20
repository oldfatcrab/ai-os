-- My old SketchyBar look: one pill per tool, 5-hour row above 7-day row. Each row has a bar for what
-- is left, a tick for how much time is left (it moves from right to left), then "69%, 3h 45min" until the reset.
local look = require("../lib/look")

local APPS = { Claude = "Claude", Codex = "ChatGPT" }
local BAR, ROW, LABEL = 80, 6, 104
local STALE = "#6c7086" -- Bicerin overlay0, which has no OmniWM role

local function color(left: number, stale: boolean): string
    if stale then return STALE end
    return if left >= 40 then "green" elseif left >= 15 then "yellow" else "red"
end

local function duration(seconds: number): string
    local minutes = math.floor(seconds / 60)
    local days, hours = minutes // 1440, minutes % 1440 // 60
    return (if days > 0 then days .. "d " else "") .. (if hours > 0 then hours .. "h " else "") .. minutes % 60 .. "min"
end

local function row(window, stale: boolean, now: number)
    local text = window.left .. "%"
    local short = window.label == "5h"
    local width, fill = BAR * window.left / 100, color(window.left, stale)
    local track = { w = BAR, h = ROW, align = "leading",
        ui.box{ w = BAR, h = ROW, radius = ROW / 2, fill = "elevatedSurface", align = "leading" },
    }
    if width > 0 then
        -- The 7-day bar is the same color at 55% brightness: 55% opaque over black.
        if not short and not stale then
            track[#track + 1] = ui.box{ w = width, h = ROW, radius = ROW / 2, fill = "#000000", align = "leading" }
            fill ..= "/0.55"
        end
        track[#track + 1] = ui.box{ w = width, h = ROW, radius = ROW / 2, fill = fill, align = "leading" }
    end
    local wait = if window.reset then window.reset - now else -1
    if wait >= 0 then
        text ..= ", " .. duration(wait)
        if not stale then
            local timeLeft = math.clamp(wait / window.length, 0, 1)
            track[#track + 1] = ui.box{ w = 1, h = ROW, dx = (BAR - 1) * timeLeft, fill = "purple", align = "leading" }
        end
    end
    return ui.row{ h = 11, gap = 6,
        ui.stack(track),
        ui.stack{ w = LABEL, h = 11, align = "leading",
            ui.text{ text = text, size = 10, color = if not short then "foreground" elseif stale then STALE else "mutedForeground", align = "leading" } },
    }, window.label .. ": " .. text .. " to reset"
end

local function bar(ctx: Context)
    local provider = ctx.instance.provider
    local quotas = provider.state.quotas
    if not quotas or #quotas == 0 then
        return ui.text{ text = "AI —", size = 12, color = "mutedForeground", help = "AI quota: " .. provider.status }
    end
    local pills: { [any]: any } = { gap = 6 }
    for _, quota in ipairs(quotas) do
        local rows: { [any]: any } = { gap = 0 }
        local help = { quota.name }
        for _, window in ipairs(quota.windows) do
            rows[#rows + 1], help[#help + 1] = row(window, quota.stale, ctx.data.seconds)
        end
        pills[#pills + 1] = ui.row{
            h = 26, gap = 4, radius = 7, fill = "surface", border = "elevatedSurface", borderWidth = 1,
            help = table.concat(help, "\n"),
            onClick = "status-item activate com.steipete.codexbar#0 native 1",
            ui.stack{ w = 37, h = 24,
                ui.stack{ w = 31, h = 24, radius = 5, fill = "secondaryForeground",
                    look.appIcon(APPS[quota.name] or quota.name, 18, "surface") } },
            ui.column(rows),
        }
    end
    return ui.row(pills)
end

return { views = { bar = bar } }
