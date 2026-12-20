-- The front app's menus, as in OmniWM's own app-menu widget, but with a font icon.
local look = require("../lib/look")

function render(ctx: Context)
    local app = ctx.data.menuApp
    if app == nil or not ctx.data.bar.style.hidesMenuBar then
        return ui.box{ w = 0, h = 0 }
    end
    local size = ctx.data.bar.style.height - 4
    return ui.stack{ w = size, h = size, radius = 4, hover = "foreground/0.12", onClick = "menu app", help = app.name,
        look.appIcon(app.name, 16 * look.scale(ctx), "secondaryForeground") }
end
