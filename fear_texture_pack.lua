--[[
    Fear texture pack for Delta (Roblox)
    Client-side only: changes what you see, nobody else's game.

    Rule modes:
      "id"  with with_id -> swaps to rbxassetid://<with_id>
      "id"  without it   -> removes the asset (blank)
      "cdn"              -> downloads the image from cdn_url into Delta's
                            workspace folder, then loads it with getcustomasset

    If two rules share the same ID, the first one in the list wins.
]]

-- Stop it from running twice if the loadstring is executed again
local env = (getgenv and getgenv()) or _G
if env.__FearPackLoaded then
    warn("[Fear pack] already running")
    return
end
env.__FearPackLoaded = true

local config = {
    replacement_rules = {
        {
            name = "Fear replaced on the ground idk",
            replace_ids = { 75502723232812 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/super-train/blob/main/ChatGPT_Image_26._Apr._2026_18_25_43-removebg-preview.png?raw=true",
        },
        {
            name = "g remove",
            replace_ids = { 13854780213 },
            mode = "id",
            enabled = true,
        },
        {
            name = "N replaced wi fear",
            replace_ids = { 13854780042 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/super-train/blob/main/ChatGPT_Image_26._Apr._2026_18_25_43-removebg-preview.png?raw=true",
        },
        {
            name = "Sata andagi",
            replace_ids = { 16530229616, 16530229541, 16530229695 },
            mode = "id",
            enabled = true,
            with_id = 135097031120155,
        },
        {
            name = "Noteboook replaced with fear icon and karambit",
            replace_ids = { 116853310110686 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/probable-invention/blob/main/image-removebg-preview%20(62).png?raw=true",
        },
        {
            name = "Chicken band replaced",
            replace_ids = { 133917828562858, 121503061771505 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/congenial-winner/blob/main/image-removebg-preview%20(63).png?raw=true",
        },
        {
            name = "Sky 1",
            replace_ids = { 14147881792 },
            mode = "id",
            enabled = true,
            with_id = 18703245834,
        },
        {
            name = "Sky 2",
            replace_ids = { 14147882149 },
            mode = "id",
            enabled = true,
            with_id = 18703243349,
        },
        {
            name = "Sky 3",
            replace_ids = { 14147882761 },
            mode = "id",
            enabled = true,
            with_id = 18703240532,
        },
        {
            name = "Sky 4",
            replace_ids = { 14147883091 },
            mode = "id",
            enabled = true,
            with_id = 18703237556,
        },
        {
            name = "Sky 5",
            replace_ids = { 14147882405 },
            mode = "id",
            enabled = true,
            with_id = 18703235430,
        },
        {
            name = "Sky 6",
            replace_ids = { 14147881297 },
            mode = "id",
            enabled = true,
            with_id = 18703232671,
        },
        {
            name = "Skybox remover",
            replace_ids = {
                2108482005, 14147881792, 135908632589654, 84214501374682, 10196550937,
                12261809766, 2108545280, 10196550667, 14147882149, 103020541883227,
                89972436184102, 12261813110, 14147882761, 10196550367, 2108482231,
                14147883091, 2108482395, 10196550128, 14147882405, 2108482542,
                10196549902, 14147881297, 72960281658487, 92138082970751, 2108482676,
                10196567794, 12261813678,
            },
            mode = "id",
            enabled = true,
        },
        {
            name = "Areana icon",
            replace_ids = { 108088064658436 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/turbo-octo-system/blob/main/1def8195-79e1-44fe-a894-c405a2fb79ee.jpg?raw=true",
        },
        {
            name = "Txtres",
            replace_ids = { 7658055825 },
            mode = "cdn",
            enabled = true,
            cdn_url = "https://github.com/TexPackSearcher/supreme-fiesta/blob/main/image-removebg-preview%20-%202026-09-10T230825.733.png?raw=true",
        },
    },
}

-- Which properties hold asset IDs, per class
local ASSET_PROPS = {
    Decal             = { "Texture" },
    Texture           = { "Texture" },
    ImageLabel        = { "Image" },
    ImageButton       = { "Image" },
    MeshPart          = { "TextureID", "MeshId" },
    SpecialMesh       = { "TextureId", "MeshId" },
    Sound             = { "SoundId" },
    Shirt             = { "ShirtTemplate" },
    Pants             = { "PantsTemplate" },
    ShirtGraphic      = { "Graphic" },
    SurfaceAppearance = { "ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap" },
    Sky               = { "SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp" },
}

local getAsset = getcustomasset or getsynasset
local FOLDER = "FearPack"

-- GitHub ".../blob/..." links -> direct raw.githubusercontent.com links
local function toRawUrl(url)
    url = url:gsub("%?raw=true$", "")
    local user, repo, rest = url:match("^https://github%.com/([^/]+)/([^/]+)/blob/(.+)$")
    if user then
        return ("https://raw.githubusercontent.com/%s/%s/%s"):format(user, repo, rest)
    end
    return url
end

-- Download a CDN image into the workspace (cached) and return a loadable asset
local function loadCdn(ruleName, index, url)
    if not (getAsset and writefile and isfile) then
        warn(("[%s] executor is missing file/asset functions, skipping"):format(ruleName))
        return nil
    end

    if makefolder and isfolder and not isfolder(FOLDER) then
        pcall(makefolder, FOLDER)
    end

    local ext = url:match("%.(%w+)%?raw=true$") or url:match("%.(%w+)$") or "png"
    -- File name comes from the URL, so changing a link downloads the new image
    local key = url:gsub("%?raw=true$", ""):gsub("[^%w]", "_"):sub(-60)
    local file = ("%s/%d_%s.%s"):format(FOLDER, index, key, ext:lower())

    if not isfile(file) then
        local ok, data = pcall(function() return game:HttpGet(toRawUrl(url)) end)
        if not ok or type(data) ~= "string" or #data == 0 then
            warn(("[%s] download failed: %s"):format(ruleName, tostring(data)))
            return nil
        end
        local wrote, err = pcall(writefile, file, data)
        if not wrote then
            warn(("[%s] couldn't save file: %s"):format(ruleName, tostring(err)))
            return nil
        end
    end

    local ok, result = pcall(getAsset, file)
    if ok then
        return result
    end
    warn(("[%s] couldn't load '%s': %s"):format(ruleName, file, tostring(result)))
    return nil
end

-- Build lookup: id -> replacement string ("" means remove)
local lookup = {}

for index, rule in ipairs(config.replacement_rules) do
    if rule.enabled then
        local replacement

        if rule.mode == "id" then
            if rule.with_id then
                replacement = "rbxassetid://" .. tostring(rule.with_id)
            else
                replacement = "" -- no with_id = remove it
            end
        elseif rule.mode == "cdn" then
            replacement = loadCdn(rule.name, index, rule.cdn_url)
        end

        if replacement ~= nil then
            for _, id in ipairs(rule.replace_ids) do
                if lookup[id] == nil then -- first rule wins
                    lookup[id] = replacement
                end
            end
        end
    end
end

local function extractId(value)
    if type(value) ~= "string" or value == "" then return nil end
    return tonumber(value:match("%d+"))
end

local function processInstance(inst)
    local props = ASSET_PROPS[inst.ClassName]
    if not props then return end
    for _, prop in ipairs(props) do
        local ok, current = pcall(function() return inst[prop] end)
        if ok then
            local id = extractId(current)
            local replacement = id and lookup[id]
            if replacement ~= nil then
                pcall(function() inst[prop] = replacement end)
            end
        end
    end
end

-- Replace everything already loaded
local count = 0
for _, inst in ipairs(game:GetDescendants()) do
    processInstance(inst)
    count += 1
    if count % 2000 == 0 then task.wait() end -- avoid freezing on big maps
end

-- Replace anything that loads in later
game.DescendantAdded:Connect(function(inst)
    task.defer(processInstance, inst)
end)

print("[Fear pack] running")
