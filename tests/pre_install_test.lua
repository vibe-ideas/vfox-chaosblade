local test = require("vfox.test")
local base = "https://github.com/chaosblade-io/chaosblade/releases/download/v"
local body, status, failure = "", 200, nil
local requests = {}
local plugin = test.load({
    os = "linux",
    arch = "x86_64",
    env = {},
    http = function(request)
        table.insert(requests, request.url)
        assert(not request.headers or not request.headers.Authorization)
        if failure then
            return nil, failure
        end
        return { status_code = status, body = body, headers = {} }
    end,
})

local function check(version, name, digest)
    requests = {}
    local info = plugin:PreInstall({ version = version })
    assert(#requests == 1 and requests[1] == base .. version .. "/checksums.txt", table.concat(requests, ","))
    assert(info.version == version and info.url == base .. version .. "/" .. name, info.url)
    assert(info.sha256 == digest, tostring(info.sha256))
end

local function reject(version, reason)
    local ok, err = pcall(function()
        return plugin:PreInstall({ version = version })
    end)
    assert(not ok and tostring(err):find(reason, 1, true), tostring(err))
end

-- 1.7.5 already uses underscores. Each architecture must select only its own entry.
local amd = "chaosblade-1.7.5-linux_amd64.tar.gz"
local arm = "chaosblade-1.7.5-linux_arm64.tar.gz"
local a = "da6391c55721bdc92a5d3a82ce447de8f2967f75a973129f528ead10f841485d"
local b = "2f42858688c24fdd2e93a6dec509916ed04dec923f6bfef542d1269782ccf5c2"
local target = a .. "  " .. amd
body = b .. "  " .. arm .. "\r\n" .. target
check("1.7.5", amd, a)
RUNTIME.archType = "aarch64"
check("1.7.5", arm, b)

RUNTIME.osType, RUNTIME.archType = "darwin", "arm64"
local mac = "chaosblade-1.8.0-darwin_arm64.tar.gz"
local mac_sum = "d0e3b2f4d8e9a228f1da1c7e2680cca870ac02d3de0710f2407d67bdb796357b"
body = mac_sum .. "  " .. mac .. "\n"
check("1.8.0", mac, mac_sum)
-- Compare version components numerically, not lexicographically.
body = a:upper() .. " *chaosblade-1.10.0-darwin_arm64.tar.gz\n"
check("1.10.0", "chaosblade-1.10.0-darwin_arm64.tar.gz", a)

RUNTIME.osType, RUNTIME.archType = "linux", "amd64"
for _, invalid in ipairs({
    "",
    b .. "  " .. arm,
    a .. "  " .. amd .. ".sha256",
    a:sub(2) .. "  " .. amd,
    a .. "0  " .. amd,
    a:sub(2) .. "g  " .. amd,
    target .. "\n" .. target,
    target .. "\n" .. b .. "  " .. amd,
    target .. "\n" .. a:sub(2) .. "  " .. amd,
}) do
    body = invalid
    reject("1.7.5", "SHA-256")
end

body, status = target, 404
reject("1.7.5", "HTTP 404")
status = 503
reject("1.7.5", "HTTP 503")
failure = "offline"
reject("1.7.5", "offline")

requests = {}
for _, version in ipairs({ "", "latest", "1.8", "v1.8.0", "1.8.0-rc.1", "01.8.0", "1.08.0", "1.8.00", 1 }) do
    reject(version, "Invalid")
end
reject(nil, "Invalid")
RUNTIME.osType = "windows"
reject("1.8.0", "unsupported")
RUNTIME.osType, RUNTIME.archType = "linux", "386"
reject("1.8.0", "unsupported")
RUNTIME.osType, RUNTIME.archType = "darwin", "arm64"
reject("1.7.4", "unsupported")
assert(#requests == 0, "Invalid versions and platforms must not reach the network")
