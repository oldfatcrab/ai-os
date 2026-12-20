-- The connected VPN's name, or "off".
local look = require("../lib/look")

local function bar(ctx: Context)
    local name = ctx.instance.provider.state.vpn or "—"
    local pill = look.pill("lock.shield", name)
    pill.help = "VPN: " .. name
    return pill
end

return { views = { bar = bar } }
