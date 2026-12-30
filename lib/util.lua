local http = require("http")
local json = require("json")
local pinned = require("pinned_checksums")
local util = {}

local GITHUB_API_URL = "https://api.github.com/repos/chaosblade-io/chaosblade/releases?per_page=100"
local DOWNLOAD_URL = "https://github.com/chaosblade-io/chaosblade/releases/download/v"

-- Discovery only. An API rate limit must never change how PreInstall verifies an archive.
local KNOWN_RELEASES = {
    "1.8.4", "1.8.3", "1.8.2", "1.8.1", "1.8.0", "1.7.7", "1.7.6", "1.7.5",
    "1.7.4", "1.7.3", "1.7.2", "1.7.1", "1.7.0", "1.6.1", "1.5.0", "1.3.0", "1.2.0", "1.0.0",
    "0.10.0", "0.9.0", "0.8.0", "0.7.0", "0.6.0", "0.5.0", "0.4.0",
}

local function archive_for(version)
    if type(version) ~= "string" then
        return nil
    end
    local major, minor, patch = version:match("^(%d+)%.(%d+)%.(%d+)$")
    if not major or version:find("^0%d") or version:find("%.0%d") then
        return nil
    end
    major, minor, patch = tonumber(major), tonumber(minor), tonumber(patch)

    local platform = RUNTIME.osType:lower()
    local arch = RUNTIME.archType:lower()
    if arch == "x86_64" then
        arch = "amd64"
    elseif arch == "aarch64" then
        arch = "arm64"
    end
    local at_least_1_8 = major > 1 or (major == 1 and minor >= 8)
    if platform ~= "linux" and not (platform == "darwin" and at_least_1_8) then
        return nil
    end
    if arch ~= "amd64" and arch ~= "arm64" then
        return nil
    end

    -- The new archive names and checksums.txt first appeared together in 1.7.5.
    if at_least_1_8 or (major == 1 and minor == 7 and patch >= 5) then
        return string.format("chaosblade-%s-%s_%s.tar.gz", version, platform, arch)
    end
    local name = string.format("chaosblade-%s-linux-%s.tar.gz", version, arch)
    if pinned[name] then
        return name, pinned[name]
    end
end

function util:Available()
    local headers = {}
    local token = os.getenv("GITHUB_TOKEN")
    if token and token ~= "" then
        headers["Authorization"] = "Bearer " .. token
    end
    local resp, err = http.get({
        url = GITHUB_API_URL,
        headers = headers,
    })
    local versions = {}
    if err ~= nil or not resp or resp.status_code ~= 200 then
        for _, version in ipairs(KNOWN_RELEASES) do
            if archive_for(version) then
                table.insert(versions, { version = version, note = "" })
            end
        end
        return versions
    end

    for _, release in ipairs(json.decode(resp.body)) do
        local version = type(release.tag_name) == "string" and release.tag_name:match("^v(.+)$")
        local name, pin = archive_for(version)
        if name and not release.draft and not release.prerelease then
            local assets = {}
            for _, asset in ipairs(release.assets or {}) do
                assets[asset.name] = (assets[asset.name] or 0) + 1
            end
            if assets[name] == 1 and (pin or assets["checksums.txt"] == 1) then
                table.insert(versions, { version = version, note = "" })
            end
        end
    end
    return versions
end

function util:GetDownloadInfo(version)
    local name, sha256 = archive_for(version)
    if not name then
        local platform = RUNTIME.osType .. "/" .. RUNTIME.archType
        error("Invalid or unsupported ChaosBlade version for " .. platform .. ": " .. tostring(version))
    end

    local base = DOWNLOAD_URL .. version .. "/"
    if not sha256 then
        local url = base .. "checksums.txt"
        local resp, err = http.get({ url = url })
        if err ~= nil then
            error("Could not download " .. url .. ": " .. tostring(err))
        end
        if not resp or resp.status_code ~= 200 then
            error("Could not download " .. url .. ": HTTP " .. tostring(resp and resp.status_code))
        end
        if type(resp.body) ~= "string" then
            error("Invalid SHA-256 response from " .. url)
        end

        for line in resp.body:gmatch("[^\r\n]+") do
            local digest, file = line:match("^(%x+)%s+%*?(%S+)%s*$")
            if not digest or #digest ~= 64 then
                error("Invalid SHA-256 entry in " .. url)
            end
            if file == name then
                if sha256 then
                    error("Duplicate SHA-256 for " .. name .. " in " .. url)
                end
                sha256 = digest
            end
        end
    end

    if not sha256 or #sha256 ~= 64 or not sha256:match("^%x+$") then
        error("Missing or invalid SHA-256 for " .. name)
    end
    return base .. name, sha256:lower()
end

return util
