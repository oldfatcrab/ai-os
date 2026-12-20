local look = require("../lib/look")

local function color(left: number, stale: boolean): string
    if stale then return "mutedForeground" end
    return if left <= 10 then "error" elseif left <= 25 then "warning" else "foreground"
end

-- "Claude 69% · 96%": left of the 5-hour window, then of the week. A click opens CodexBar.
local function bar(ctx: Context)
    local provider = ctx.instance.provider
    local quotas = provider.state.quotas
    local scale = look.scale(ctx)
    local props: { [any]: any } = {
        onClick = "status-item activate com.steipete.codexbar#0 native 1",
        help = "AI quota: " .. provider.status,
        gap = 5 * scale,
    }
    if not quotas or #quotas == 0 then
        props[1] = look.text{ text = "AI —", size = 13 * scale, color = "mutedForeground" }
        return look.bar(ctx, props)
    end
    local help = {}
    for _, quota in ipairs(quotas) do
        props[#props + 1] = look.text{ text = quota.name, size = 13 * scale, color = "accent" }
        for index, window in ipairs(quota.windows) do
            if index > 1 then
                props[#props + 1] = look.text{ text = "·", size = 13 * scale, color = "mutedForeground" }
            end
            props[#props + 1] = look.text{
                text = window.left .. "%", size = 13 * scale, weight = "medium",
                color = color(window.left, quota.stale),
            }
            help[#help + 1] = string.format("%s %s: %d%% left. %s", quota.name, window.label, window.left, window.resets)
        end
    end
    props.help = table.concat(help, "\n")
    return look.bar(ctx, props)
end

return { views = { bar = bar } }
