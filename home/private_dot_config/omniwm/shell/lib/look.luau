-- OmniWM's default look, with one-color font icons (sketchybar-app-font) instead of app icons in the bar.
local glyph = require("../lib/app-icons")

local look = {
    capsules = true,
    commandPalettePanel = function(_, props) -- same as the default
        props.radius = 28
        props.material = "glass"
        props.center = false
        return ui.column(props)
    end,
}

function look.appIcon(name: string, size: number, color: string)
    -- Each glyph has blank space on its right, a third of its size; half of that centers it.
    return ui.text{ text = glyph(name), font = "sketchybar-app-font", size = size, color = color, dx = size / 6 }
end

-- OmniWM always adds its own icon after these two run, so that one is shrunk to nothing.
function look.windowIcon(icon, real, item, _style, m)
    icon[#icon + 1] = look.appIcon(item.name, m.icon * 0.9, if item.focused then "accent" else "secondaryForeground")
    real.w, real.h = 0, 0
end

function look.scratchpadIcon(slot, real, member, _scratchpad, _style, m)
    look.windowIcon(slot, real, member, nil, m)
end

-- The app's name instead of the window title, which scrolled; the title is still in the tooltip.
function look.activeWindowBar(ctx, m)
    local scale = look.scale(ctx)
    local props: { [any]: any } = {}
    if m.showIcon then props[1] = look.appIcon(m.app, 16 * scale, "secondaryForeground") end
    if m.showText then
        props[#props + 1] = look.text{ text = m.app, size = 13 * scale, weight = "medium", maxWidth = m.maxWidth }
    end
    return look.bar(ctx, props)
end

-- Like my old SketchyBar item: a keyboard in a light box, then the input source's name.
function look.inputSourceBar(_ctx, state)
    return ui.row{ h = 26, gap = 4, radius = 7, fill = "surface", border = "elevatedSurface", borderWidth = 1,
        ui.stack{ w = 37, h = 24,
            ui.stack{ w = 31, h = 24, radius = 5, fill = "secondaryForeground",
                ui.symbol{ name = "keyboard", size = 20, color = "surface" } } },
        ui.text{ text = state.name, size = 15, weight = "semibold", color = "foreground", maxWidth = 180 },
        ui.box{ w = 2, h = 1 } }
end

-- Adds GPU between CPU and memory. Returning nothing lets OmniWM's own widget draw all three.
function look.statsBar(ctx, state)
    local gpu = ctx.data.gpu
    if gpu then
        table.insert(state.meters, 2, { key = "gpu", symbol = "cube", value = gpu, available = true, hot = gpu >= 90 })
    end
    return nil
end

-- Every symbol in the bar gets the app icons' color, unless its widget sets one (a low battery).
function look.barSymbolProps(ctx, props)
    props.size = look.px(ctx, "barSymbol")
    props.weight = look.barWeight
    props.color = props.color or "secondaryForeground"
    return props
end

-- OmniWM's Wi-Fi item in the app icons' color, plus the network's name once Location access is allowed.
function look.wifiBar(ctx, state)
    local icon
    if state.wired or not state.power then
        icon = look.barGlyph(ctx, { name = if state.wired then "network" else "wifi.slash" })
    else
        -- Loaded here because lib/wifi itself loads this file.
        icon = require("../lib/wifi").fan(state.level, look.px(ctx, "barSymbol"), "secondaryForeground")
    end
    local props: { [any]: any } = { icon }
    if state.ssid and not state.wired then
        local scale = look.scale(ctx)
        props[2] = look.text{ text = state.ssid, size = 13 * scale, maxWidth = 180 * scale }
    end
    return look.bar(ctx, props)
end

-- OmniWM's Bluetooth item in the app icons' color; the dot means a device is connected.
function look.bluetoothBar(ctx, state)
    local bluetooth = require("../lib/bluetooth")
    local size = look.px(ctx, "barSymbol")
    local icon: { [any]: any } = { w = size, h = size,
        bluetooth.rune(size * bluetooth.runeScale, "secondaryForeground") }
    if state.power and state.connected > 0 then
        icon[2] = ui.box{ align = "bottomTrailing", w = size / 4, h = size / 4, radius = size / 8, fill = "accent" }
    end
    return look.bar(ctx, { ui.stack(icon) })
end

-- A symbol and a text, the same sizes and colors as the CPU and memory items.
function look.symbolText(ctx, symbol: string, text: string)
    local scale = look.scale(ctx)
    return look.bar(ctx, { help = text,
        look.barGlyph(ctx, { name = symbol, size = 14 * scale }),
        look.text{ text = text, size = 13 * scale, maxWidth = 180 * scale } })
end

return require("../lib/skin")(look)
