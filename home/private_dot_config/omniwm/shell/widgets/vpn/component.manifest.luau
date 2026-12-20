return {
    title = "VPN",
    icon = "lock.shield",
    views = { "bar" },
    capabilities = {
        provider = true,
        purpose = "Shows which VPN is connected, read with macOS's scutil command.",
    },
    provider = {
        command = { "provider.py" },
    },
}
