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

function look.activeWindowBar(ctx, m)
    local scale = look.scale(ctx)
    local props: { [any]: any } = {}
    if m.showIcon then props[1] = look.appIcon(m.app, 16 * scale, "secondaryForeground") end
    if m.showText then
        props[#props + 1] = ui.row{ scroll = true, marquee = true, maxWidth = m.maxWidth,
            look.text{ text = m.title, size = 13 * scale, weight = "medium" } }
    end
    return look.bar(ctx, props)
end

-- Like my old SketchyBar items: a symbol in a light box, then a text.
function look.pill(symbol: string, text: string, textWidth: number?)
    return ui.row{ h = 26, gap = 4, radius = 7, fill = "surface", border = "elevatedSurface", borderWidth = 1,
        ui.stack{ w = 32, h = 24,
            ui.stack{ w = 26, h = 22, radius = 5, fill = "secondaryForeground",
                ui.symbol{ name = symbol, size = 14, color = "surface" } } },
        ui.text{ text = text, size = 15, weight = "semibold", color = "foreground", maxWidth = 180, w = textWidth },
        ui.box{ w = 2, h = 1 } }
end

function look.inputSourceBar(_ctx, state)
    return look.pill("keyboard", state.name)
end

return require("../lib/skin")(look)
