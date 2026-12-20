-- GPU use in percent.
local look = require("../lib/look")

interval = 2

function render(ctx: Context)
    local gpu = ctx.data.gpu
    local pill = look.pill("cube", if gpu then math.round(gpu) .. "%" else "N/A", 42)
    pill.help = "GPU"
    return pill
end
