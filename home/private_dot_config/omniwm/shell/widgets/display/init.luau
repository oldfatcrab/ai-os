-- The name of the display this bar is on.
local look = require("../lib/look")

function render(ctx: Context)
    return look.symbolText(ctx, "display", ctx.data.bar.monitor)
end
