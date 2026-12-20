-- The name of the display this bar is on.
local look = require("../lib/look")

function render(ctx: Context)
    local name = ctx.data.bar.monitor
    local pill = look.pill("display", name)
    pill.help = name
    return pill
end
