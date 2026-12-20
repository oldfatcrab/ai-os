-- The connected VPN's name, or "off".
local look = require("../lib/look")

local function bar(ctx: Context)
    return look.symbolText(ctx, "lock.shield", ctx.instance.provider.state.vpn or "—")
end

return { views = { bar = bar } }
