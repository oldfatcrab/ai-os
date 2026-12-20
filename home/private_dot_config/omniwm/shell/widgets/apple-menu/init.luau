-- OmniWM's own apple-menu widget, but in the app icons' color.
function render(ctx: Context)
    local style = ctx.data.bar.style
    if not style.hidesMenuBar then
        return ui.box{ w = 0, h = 0 }
    end
    local size = style.height - 4
    return ui.stack{ w = size, h = size, radius = 4, hover = "foreground/0.12", onClick = "menu apple", help = "Apple Menu",
        ui.symbol{ name = "applelogo", size = 24, w = 24, h = 24, color = "secondaryForeground" } }
end
