local auth = ...
local folder = "/SCRIPTS/BadReflex/"
if not auth and loadScript then
    local chunk = loadScript(folder .. "save-auth.lua", "tx")
    if chunk then auth = chunk() end
end

local progress, store = {}, {}
store.__index = store
local keyName = "br-save-key.dat"
local slots = { "br-save-a.dat", "br-save-b.dat" }
local headName, receiptName, legacyName = "br-save-head.dat", "br-save-recovery.dat", "br-save-legacy.dat"
local liveNames = { keyName, slots[1], slots[2], headName, legacyName }
local legacyNames = { "campaign-a.dat", "campaign-b.dat", "exam-a.dat", "exam-b.dat" }
for chapter = 2, 3 do
    for _, slot in ipairs({ "1", "2", "a", "b" }) do
        legacyNames[#legacyNames + 1] = "encore-checkpoint-" .. chapter .. "-" .. slot .. ".dat"
    end
end
-- Keep the authentication domain stable across signed record versions.
local identity = "bad-reflex/standalone\0schema-1\0"
local maxRecord, maxArtifact, maxRevision = 384, 1024, 99999999
local lows = { 0, 1, 1, 1, -256, -256, -256, -256, 0, 0, 0 }
local highs = { 1, 5, 4, 4, 256, 256, 256, 256, 99999, 1, 1 }

local function readFile(fs, name)
    local path = folder .. name
    local opened, file = pcall(fs.open, path, "r")
    if not opened then return nil, "storage" end
    if not file then
        if fs.stat then
            local checked, existing = pcall(fs.stat, path)
            if not checked or existing then return nil, "storage" end
        end
        return
    end
    local ok, bytes = pcall(fs.read, file, maxArtifact + 1)
    local closed = pcall(fs.close, file)
    if not ok or not closed or (bytes ~= nil and type(bytes) ~= "string") then return nil, "storage" end
    if bytes and #bytes > maxArtifact then return nil, "storage" end
    return bytes or ""
end

local function readFiles(fs, names)
    local files = {}
    for _, name in ipairs(names) do
        local raw, why = readFile(fs, name)
        if why then return nil, why end
        files[name] = raw
    end
    return files
end

local function writeFile(fs, name, value)
    local opened, file = pcall(fs.open, folder .. name, "w")
    if not opened or not file then return false end
    local wrote = pcall(fs.write, file, value)
    local closed = pcall(fs.close, file)
    return wrote and closed and readFile(fs, name) == value
end

local function whole(value, low, high)
    return type(value) == "number" and value >= low and value <= high and math.floor(value) == value
end

local function campaignText(value)
    if value == nil then return "-" end
    if type(value) ~= "table" or #value ~= 11 or value[3] == value[4] then return end
    for key in pairs(value) do if not whole(key, 1, 11) then return end end
    for i = 1, 11 do if not whole(value[i], lows[i], highs[i]) then return end end
    return string.format("%d %d %d %d %d %d %d %d %d %d %d", table.unpack(value))
end

local function chapterText(value, first)
    if value == nil then return "-" end
    if type(value) ~= "table" or not whole(value.seed, 1, 999999999) or not whole(value.boss, 1, 10)
        or not whole(value.score, 0, 100000) then return end
    for key in pairs(value) do
        if key ~= "seed" and key ~= "boss" and key ~= "score" and not (first and key == "perfect") then return end
    end
    if not first then return string.format("%d %d %d", value.seed, value.boss, value.score) end
    if whole(value.perfect, 0, 1) then
        return string.format("%d %d %d %d", value.seed, value.boss, value.score, value.perfect)
    end
end

local function serialize(revision, data, version)
    local campaign, second, third = campaignText(data.campaign), chapterText(data[2]), chapterText(data[3])
    if not campaign or not second or not third then return end
    if version == "1" then return string.format("BRPROGRESS1 %d\nC %s\n2 %s\n3 %s\n", revision, campaign, second, third) end
    local first = chapterText(data[1], true)
    if not first or (data[2] and data[2].boss == 10 and not data.chapterTwoCleared) then return end
    return string.format("BRPROGRESS2 %d\nC %s\n1 %s\n2 %s\n3 %s\nD2 %d\n",
        revision, campaign, first, second, third, data.chapterTwoCleared and 1 or 0)
end

local function parseChapter(text, first)
    if text == "-" then return end
    local pattern = first and "^(%d+) (%d+) (%d+) ([01])$" or "^(%d+) (%d+) (%d+)$"
    local seed, boss, score, perfect = string.match(text, pattern)
    return { seed = tonumber(seed), boss = tonumber(boss), score = tonumber(score), perfect = tonumber(perfect) }
end

local function parseBody(body)
    local version = string.match(body or "", "^BRPROGRESS([12]) ")
    local revision, campaign, first, second, third, cleared
    if version == "1" then
        revision, campaign, second, third = string.match(body, "^BRPROGRESS1 (%d+)\nC ([^\n]+)\n2 ([^\n]+)\n3 ([^\n]+)\n$")
    elseif version == "2" then
        revision, campaign, first, second, third, cleared = string.match(body,
            "^BRPROGRESS2 (%d+)\nC ([^\n]+)\n1 ([^\n]+)\n2 ([^\n]+)\n3 ([^\n]+)\nD2 ([01])\n$")
    end
    revision = tonumber(revision)
    if not whole(revision, 1, maxRevision) then return end
    local data = { [1] = first and parseChapter(first, true), [2] = parseChapter(second), [3] = parseChapter(third) }
    if cleared == "1" or (version == "1" and data[2] and data[2].boss == 10) then data.chapterTwoCleared = true end
    if campaign ~= "-" then
        data.campaign = {}
        for value in string.gmatch(campaign, "%S+") do
            if not string.match(value, "^%-?%d+$") then return end
            data.campaign[#data.campaign + 1] = tonumber(value)
        end
    end
    if serialize(revision, data, version) == body then return revision, data end
end

local function seal(sign, name, body)
    return body .. sign(identity .. name .. "\0" .. body) .. "\n"
end

local function unseal(sign, name, raw)
    if not raw or #raw > maxRecord or #raw < 66 then return end
    local body, tag = string.sub(raw, 1, -66), string.sub(raw, -65, -2)
    if string.sub(raw, -1) == "\n" and auth.equal(sign(identity .. name .. "\0" .. body), tag) then return body end
end

local function readKey(raw)
    local encoded = string.match(raw or "", "^BRKEY1 ([0-9a-f]+)\n$")
    local key = auth.unhexKey(encoded)
    if key then return auth.signer(key) end
end

local function newKey(entropy, previous)
    local encoded
    if entropy then
        encoded = entropy()
    else
        -- EdgeTX's Lua API has no cryptographic random generator. This key is local to the SD installation.
        local stamp = getRtcTime and getRtcTime() or 0
        local ticks = getTime and getTime() or 0
        local sample = tostring(stamp) .. ":" .. tostring(ticks) .. ":" .. tostring({})
            .. ":" .. tostring(math.random(0, 1073741823)) .. ":" .. tostring(math.random(0, 1073741823))
        encoded = auth.digest(identity .. "new-key\0" .. sample)
    end
    local key = auth.unhexKey(encoded)
    if key and previous then
        encoded = auth.digest(identity .. "renew-key\0" .. encoded .. previous)
        key = auth.unhexKey(encoded)
    end
    if key then return "BRKEY1 " .. encoded .. "\n", auth.signer(key) end
end

local function headBody(revision, slot, backup)
    return string.format("BRHEAD1 %d %d %d\n", revision, slot, backup)
end

local function readHead(sign, raw)
    local body = unseal(sign, headName, raw)
    local revision, slot, backup = string.match(body or "", "^BRHEAD1 (%d+) ([12]) (%d+)\n$")
    revision, slot, backup = tonumber(revision), tonumber(slot), tonumber(backup)
    if whole(revision, 1, maxRevision) and whole(backup, 0, revision - 1)
        and headBody(revision, slot, backup) == body then
        return { revision = revision, slot = slot, backup = backup }
    end
end

local function identityOf(files, names)
    local values = {}
    for _, name in ipairs(names) do
        local raw = files[name]
        if raw then values[#values + 1] = name .. "\0" .. #raw .. ":" .. raw end
    end
    if #values > 0 then return auth.digest(identity .. table.concat(values)) end
    return "-"
end

local function blocked(self, reason, canReset, hasBackup)
    self.status, self.reason, self.canReset, self.hasBackup = "blocked", reason, canReset, hasBackup == true
    self.data = {}
end

local function blockWithReset(self, reason)
    local _, problem = readFile(self.fs, receiptName)
    blocked(self, problem or reason, not problem)
end

local function expose(self, record, recovered)
    self.data, self.active = record.data, record
    self.status = recovered and "recovered" or (next(record.data) and "ready" or "fresh")
    self.reason = recovered and "integrity" or nil
    self.canReset, self.hasBackup = not recovered, recovered
end

local function inspect(self)
    local files = readFiles(self.fs, liveNames)
    local legacy = readFiles(self.fs, legacyNames)
    if not files or not legacy then return blocked(self, "storage", false) end
    self.files, self.legacy = files, legacy
    local key = files[keyName]
    local sign = readKey(key)
    self.sign = sign
    if next(legacy) then
        local body = sign and unseal(sign, legacyName, files[legacyName])
        if body ~= "BRLEGACY1 " .. identityOf(legacy, legacyNames) .. "\n" then
            return blockWithReset(self, "legacy")
        end
    end
    if not next(files) then
        local receipt, why = readFile(self.fs, receiptName)
        if why then return blocked(self, "storage", false) end
        if receipt then return blocked(self, "key", true) end
        self.status, self.canReset = "fresh", true
        return
    end
    if not sign then return blockWithReset(self, "key") end

    local head = readHead(sign, files[headName])
    local records = {}
    self.high, self.active = head and head.revision or 0, nil
    for slot, name in ipairs(slots) do
        local revision, data = parseBody(unseal(sign, name, files[name]))
        if revision then
            self.high = math.max(self.high, revision)
            records[slot] = { revision = revision, data = data, slot = slot }
        end
    end
    if head then
        local active, backup = records[head.slot], records[3 - head.slot]
        if active and active.revision == head.revision
            and ((head.backup == 0 and not files[slots[3 - head.slot]])
                or (backup and backup.revision == head.backup)) then
            return expose(self, active, false)
        end
    end

    -- An intact head excludes a staged-but-uncommitted record. If the head was torn, prefer the older verified copy.
    local chosen
    for _, record in pairs(records) do
        if (not head or record.revision <= head.revision)
            and (not chosen or (head and record.revision > chosen.revision)
                or (not head and record.revision < chosen.revision)) then
            chosen = record
        end
    end
    -- A first record without any head might be an interrupted initial setup and has no backup.
    if not chosen or (not files[headName] and chosen.revision == 1 and not (records[1] and records[2])) then
        return blockWithReset(self, "integrity")
    end
    blocked(self, "integrity", false)
    local challenge = string.format("BRRECOVERY1 %s %d %d\n", identityOf(files, liveNames), chosen.revision, chosen.slot)
    local receipt, missing = readFile(self.fs, receiptName)
    if missing then return blocked(self, "storage", false) end
    if unseal(sign, receiptName, receipt) == challenge then return expose(self, chosen, true) end
    self.hasBackup = writeFile(self.fs, receiptName, seal(sign, receiptName, challenge))
    self.canReset = self.hasBackup
end

local function interrupt(self, reason)
    inspect(self)
    if self.status ~= "blocked" then
        local recovered = self.status == "recovered"
        blocked(self, reason, recovered, recovered)
    end
    return false
end

local function copySection(data)
    if data then
        local copy = {}
        for key, value in pairs(data) do copy[key] = value end
        return copy
    end
end

function store:chapterUnlocked(chapter)
    if self.status == "blocked" then return false end
    if chapter == 1 then return true end
    local campaign, first = self.data.campaign, self.data[1]
    local firstCleared = (campaign and campaign[9] > 0) or (first and first.boss == 10)
    return not not (firstCleared and (chapter == 2 or (chapter == 3 and self.data.chapterTwoCleared)))
end

function store:commit(section, value, chapterOneCheckpoint)
    if self.status == "blocked" or (section ~= "campaign" and section ~= 1 and section ~= 2 and section ~= 3)
        or (section == "campaign" and not campaignText(value))
        or (section ~= "campaign" and not chapterText(value, section == 1))
        or (chapterOneCheckpoint ~= nil and (section ~= "campaign" or not chapterText(chapterOneCheckpoint, true))) then
        return false
    end
    local current = readFiles(self.fs, liveNames)
    if not current then blocked(self, "storage", false); return false end
    for _, name in ipairs(liveNames) do
        if current[name] ~= self.files[name] then return interrupt(self, "integrity") end
    end
    local data = {
        campaign = copySection(self.data.campaign),
        [1] = copySection(self.data[1]), [2] = copySection(self.data[2]), [3] = copySection(self.data[3]),
        chapterTwoCleared = self.data.chapterTwoCleared,
    }
    data[section] = copySection(value)
    if chapterOneCheckpoint then data[1] = copySection(chapterOneCheckpoint) end
    if section == 2 and value and value.boss == 10 then data.chapterTwoCleared = true end
    local old = self.active
    local revision, slot = self.high + 1, old and 3 - old.slot or 1
    local body = revision <= maxRevision and serialize(revision, data)
    if not body then return false end

    local sign = self.sign
    if not sign then
        local key, signer = newKey(self.entropy)
        if not key or not writeFile(self.fs, keyName, key) then return interrupt(self, "write") end
        self.files[keyName], self.sign, sign = key, signer, signer
    end
    local name = slots[slot]
    local record = seal(sign, name, body)
    local head = seal(sign, headName, headBody(revision, slot, old and old.revision or 0))
    if not writeFile(self.fs, name, record) or not writeFile(self.fs, headName, head) then
        return interrupt(self, "write")
    end
    self.files[name], self.files[headName], self.high = record, head, revision
    expose(self, { revision = revision, data = data, slot = slot }, false)
    return true
end

local function archive(self, files, names)
    for _, name in ipairs(names) do
        local raw = files[name]
        if raw then
            -- Content-addressed copies keep retry and subsequent reset operations from overwriting evidence.
            local prefix = "br-archive-" .. string.sub(auth.digest(raw), 1, 16) .. "-"
            local done = false
            for attempt = 1, 8 do
                local archiveName = prefix .. (attempt == 1 and "" or attempt .. "-") .. name
                local existing, why = readFile(self.fs, archiveName)
                if why then return false end
                if existing == raw then done = true; break end
                if not existing then
                    done = writeFile(self.fs, archiveName, raw)
                    break
                end
            end
            if not done then return false end
        end
    end
    return true
end

function store:reset()
    if not self.canReset then return false end
    local files = readFiles(self.fs, liveNames)
    local legacy = readFiles(self.fs, legacyNames)
    local receipt, why = readFile(self.fs, receiptName)
    if not files or not legacy or why then blocked(self, "storage", false); return false end
    if not archive(self, files, liveNames) or not archive(self, legacy, legacyNames)
        or not archive(self, { [receiptName] = receipt }, { receiptName }) then
        blocked(self, "write", true, self.hasBackup)
        return false
    end
    local key, sign = newKey(self.entropy, files[keyName])
    -- Publish the new key last so an incomplete reset cannot authenticate fresh progress.
    if not key or key == files[keyName]
        or not writeFile(self.fs, slots[1], seal(sign, slots[1], serialize(1, {})))
        or not writeFile(self.fs, slots[2], seal(sign, slots[2], serialize(2, {})))
        or not writeFile(self.fs, legacyName, seal(sign, legacyName, "BRLEGACY1 " .. identityOf(legacy, legacyNames) .. "\n"))
        or not writeFile(self.fs, headName, seal(sign, headName, headBody(2, 2, 1)))
        or not writeFile(self.fs, keyName, key) then
        inspect(self)
        local readable = self.status ~= "blocked" or self.canReset
        blocked(self, self.reason == "storage" and "storage" or "write", readable, self.hasBackup)
        return false
    end
    inspect(self)
    return self.status == "fresh"
end

function progress.open(options)
    options = options or {}
    local fs = options.io
    if not fs and io then fs = { open = io.open, read = io.read, write = io.write, close = io.close, stat = fstat } end
    local self = setmetatable({ fs = fs, entropy = options.entropy, data = {}, high = 0 }, store)
    if auth and self.fs then inspect(self) else blocked(self, "storage", false) end
    return self
end

return progress
