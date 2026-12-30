local util = require("util")

--- vfox verifies the archive against this mandatory SHA-256 before extraction.
--- @param ctx table
--- @field ctx.version string User-input version
--- @return table Version information
function PLUGIN:PreInstall(ctx)
    local url, sha256 = util:GetDownloadInfo(ctx.version)
    return {
        version = ctx.version,
        url = url,
        sha256 = sha256,
    }
end
