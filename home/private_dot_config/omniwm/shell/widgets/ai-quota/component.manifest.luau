return {
    title = "AI quota",
    icon = "gauge.with.needle",
    views = { "bar" },
    capabilities = {
        provider = true,
        purpose = "Shows how much Claude and Codex quota is left, read with the codexbar command.",
    },
    provider = {
        command = { "provider.py" },
    },
}
