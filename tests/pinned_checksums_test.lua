local test = require("vfox.test")
local plugin = test.load({ os = "linux", arch = "amd64", env = {} })
local base = "https://github.com/chaosblade-io/chaosblade/releases/download/v"

-- The two 1.7.4 release assets have no upstream checksum and are not interchangeable.
local info = plugin:PreInstall({ version = "1.7.4" })
assert(info.sha256 == "bab6a1def7b81c0decc4038a6aac5fce2cbc86322a35db283b73b5531562fd7c")
RUNTIME.archType = "arm64"
info = plugin:PreInstall({ version = "1.7.4" })
assert(info.sha256 == "2b30ed6ef32f67533e65c6dcda1d1844777db71491269a102f984bd2bda30bac")

-- 1.7.3 shipped only amd64. 1.6.0 has an alpha archive, not the stable filename.
for version, arch in pairs({ ["1.7.3"] = "arm64", ["1.6.0"] = "amd64" }) do
    RUNTIME.archType = arch
    local ok, err = pcall(function()
        return plugin:PreInstall({ version = version })
    end)
    assert(not ok and tostring(err):find("unsupported", 1, true), tostring(err))
end

package.path = "./lib/?.lua;" .. package.path
for name, digest in pairs(require("pinned_checksums")) do
    local version, arch = name:match("^chaosblade%-(%d+%.%d+%.%d+)%-linux%-(%w+)%.tar%.gz$")
    assert(version and (arch == "amd64" or arch == "arm64"), name)
    assert(#digest == 64 and digest:match("^[0-9a-f]+$"), name)
    RUNTIME.archType = arch
    info = plugin:PreInstall({ version = version })
    assert(info.version == version and info.url == base .. version .. "/" .. name, info.url)
    assert(info.sha256 == digest, name)
end
