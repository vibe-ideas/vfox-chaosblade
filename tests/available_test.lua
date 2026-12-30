local test = require("vfox.test")
local status = 200
local releases = [[
[
    {"tag_name":"blade-ai-v0.7.4","assets":[{"name":"blade-ai-linux-amd64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"1.8.4","assets":[{"name":"chaosblade-1.8.4-linux_amd64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"v1.8.3","draft":true,"assets":[{"name":"chaosblade-1.8.3-linux_amd64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"v1.8.2","prerelease":true,"assets":[{"name":"chaosblade-1.8.2-linux_amd64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"v1.8.1","assets":[{"name":"chaosblade-1.8.1-linux_amd64.tar.gz"}]},
    {"tag_name":"v1.8.0","assets":[{"name":"chaosblade-1.8.0-linux_amd64.tar.gz"},
        {"name":"chaosblade-1.8.0-darwin_arm64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"v1.7.5","assets":[{"name":"chaosblade-1.7.5-linux_arm64.tar.gz"},{"name":"checksums.txt"}]},
    {"tag_name":"v1.7.4","assets":[{"name":"chaosblade-1.7.4-linux-amd64.tar.gz"},{"name":"chaosblade-1.7.4-linux-arm64.tar.gz"}]},
    {"tag_name":"v1.7.3","assets":[{"name":"chaosblade-1.7.3-linux-amd64.tar.gz"}]},
    {"tag_name":"v1.6.0","assets":[{"name":"chaosblade-1.6.0-linux-amd64-alpha.tar.gz"}]}
]
]]
local plugin = test.load({
    os = "linux",
    arch = "amd64",
    env = {},
    http = function(request)
        assert(request.url == "https://api.github.com/repos/chaosblade-io/chaosblade/releases?per_page=100")
        return { status_code = status, body = releases, headers = {} }
    end,
})

local function listed()
    local versions = {}
    for _, item in ipairs(plugin:Available({})) do
        table.insert(versions, item.version)
    end
    return table.concat(versions, ",")
end

assert(listed() == "1.8.0,1.7.4,1.7.3")
RUNTIME.archType = "arm64"
assert(listed() == "1.7.5,1.7.4")
RUNTIME.osType = "darwin"
assert(listed() == "1.8.0")

-- Rate-limited discovery must still respect the platform and available legacy pins.
status = 403
local versions = listed()
assert(versions:find("1.8.0", 1, true) and not versions:find("1.7.", 1, true), versions)
RUNTIME.osType = "linux"
versions = listed()
assert(versions:find("1.7.4", 1, true) and not versions:find("1.7.3", 1, true), versions)
