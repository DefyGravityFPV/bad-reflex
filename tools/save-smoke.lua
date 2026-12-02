local auth = assert(loadfile("sd/SCRIPTS/BadReflex/save-auth.lua"))()
local progress = assert(loadfile("sd/SCRIPTS/BadReflex/saved-progress.lua"))(auth)
assert(auth.digest("abc") == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad")
assert(auth.signer(string.rep(string.char(11), 20))("Hi There")
    == "b0344c61d8db38535ca8afceaf0bf12b881dc200c9833da726e9376c2e32cff7")
assert(auth.signer(string.rep(string.char(170), 131))("Test Using Larger Than Block-Size Key - Hash Key First")
    == "60e431591ee0b67f0d8a26aacbf5b77f8e0bc6213728c5140546040f0ee37f54")

local key, head, receipt = "br-save-key.dat", "br-save-head.dat", "br-save-recovery.dat"
local a, b = "br-save-a.dat", "br-save-b.dat"
local legacy = "encore-checkpoint-3-2.dat"
local campaign = { 0, 2, 1, 2, -21, 256, -256, 27, 14400, 1, 0 }

local function clone(values)
    local copy = {}
    for name, value in pairs(values) do copy[name] = value end
    return copy
end

local function fixture(seed, original)
    local files, faults = clone(original or {}), {}
    local function name(path) return assert(string.match(path, "/([^/]+)$")) end
    local fs = {
        open = function(path, mode)
            local file = name(path)
            if faults[file] == "open" or (mode == "w" and faults[file] == "write-open") then return end
            if mode == "w" then
                files[file] = ""
                return file
            end
            if files[file] ~= nil then return file end
        end,
        stat = function(path)
            local bytes = files[name(path)]
            if bytes then return { size = #bytes } end
        end,
        read = function(file, limit)
            if faults[file] == "unreadable" then error("simulated read failure") end
            return string.sub(files[file], 1, limit)
        end,
        write = function(file, bytes)
            if faults[file] == "short" then bytes = string.sub(bytes, 1, 24) end
            files[file] = bytes
        end,
        close = function() end,
    }
    local function open()
        return progress.open({ io = fs, entropy = function() return string.rep(seed, 64) end })
    end
    return open, files, faults
end

local function expect(opened, status, reason)
    assert(opened.status == status, "Expected " .. status .. ", found " .. tostring(opened.status))
    assert(opened.reason == reason, "Unexpected progress reason: " .. tostring(opened.reason))
    if status == "blocked" then assert(next(opened.data) == nil) end
    return opened
end

local function archived(files, name, original)
    for archive, bytes in pairs(files) do
        if string.match(archive, "^br%-archive%-") and string.sub(archive, -#name) == name and bytes == original then
            return true
        end
    end
    return false
end

local chapters, chapterFiles = fixture("a")
local growing = expect(chapters(), "fresh")
assert(growing:chapterUnlocked(1) and not growing:chapterUnlocked(2) and not growing:chapterUnlocked(3))
assert(not growing:commit(1, { seed = 13131, boss = 5, score = 6400, perfect = 2 }))
assert(not growing:commit("campaign", campaign, { seed = 13131, boss = 11, score = 14400, perfect = 0 }))
assert(next(chapterFiles) == nil)
assert(growing:commit(1, { seed = 13131, boss = 5, score = 6400, perfect = 0 }))
growing = expect(chapters(), "ready")
assert(growing.data[1].seed == 13131 and growing.data[1].boss == 5 and growing.data[1].score == 6400)
assert(growing.data[1].perfect == 0 and not growing:chapterUnlocked(2))
local chapterOneClear = { seed = 13131, boss = 10, score = 14400, perfect = 0 }
local tornClear, _, clearFaults = fixture("a", chapterFiles)
clearFaults[b] = "short"
local incomplete = expect(tornClear(), "ready")
assert(not incomplete:commit("campaign", campaign, chapterOneClear) and not incomplete:chapterUnlocked(2))
local beforeClear = expect(tornClear(), "recovered", "integrity")
assert(beforeClear.data[1].boss == 5 and beforeClear.data.campaign == nil and not beforeClear:chapterUnlocked(2))
assert(growing:commit("campaign", campaign, chapterOneClear))
growing = expect(chapters(), "ready")
assert(growing.data[1].boss == 10 and growing.data.campaign[9] == 14400)
assert(growing:chapterUnlocked(2) and not growing:chapterUnlocked(3))
assert(growing:commit(2, { seed = 49, boss = 9, score = 3200 }) and not growing:chapterUnlocked(3))

local editedUnlock, forgedUnlock = fixture("a", chapterFiles)
forgedUnlock[a] = string.gsub(forgedUnlock[a], "D2 0", "D2 1", 1)
local locked = expect(editedUnlock(), "blocked", "integrity")
assert(not locked:chapterUnlocked(1) and not locked:chapterUnlocked(2) and not locked:chapterUnlocked(3))
assert(not expect(editedUnlock(), "recovered", "integrity"):chapterUnlocked(3))

assert(growing:commit(2, { seed = 49, boss = 10, score = 4100 }))
growing = expect(chapters(), "ready")
assert(growing:chapterUnlocked(3))
assert(growing:commit(2, { seed = 55, boss = 1, score = 0 }))
assert(growing:commit(1, { seed = 56, boss = 1, score = 0, perfect = 1 }))
growing = expect(chapters(), "ready")
assert(growing.data[2].boss == 1 and growing.data[1].boss == 1 and growing.data[1].perfect == 1)
assert(growing:chapterUnlocked(2) and growing:chapterUnlocked(3), "Replaying a won chapter must keep its unlocks.")

local oldSign = auth.signer(string.rep(string.char(170), 32))
local function sealOriginal(name, body)
    return body .. oldSign("bad-reflex/standalone\0schema-1\0" .. name .. "\0" .. body) .. "\n"
end
local original, originalFiles = fixture("a", {
    [key] = "BRKEY1 " .. string.rep("a", 64) .. "\n",
    [a] = sealOriginal(a, "BRPROGRESS1 1\nC 0 2 1 2 -21 256 -256 27 14400 1 0\n2 49 10 4100\n3 74 3 200\n"),
    [head] = sealOriginal(head, "BRHEAD1 1 1 0\n"),
})
local migrated = expect(original(), "ready")
assert(migrated.data[1] == nil and migrated.data[3].boss == 3 and migrated:chapterUnlocked(3))
assert(migrated:commit(2, { seed = 55, boss = 1, score = 0 }))
assert(string.match(originalFiles[b], "^BRPROGRESS2 "))
assert(expect(original(), "ready"):chapterUnlocked(3))
local originalOutOfOrder = fixture("a", {
    [key] = "BRKEY1 " .. string.rep("a", 64) .. "\n",
    [a] = sealOriginal(a, "BRPROGRESS1 1\nC -\n2 49 10 4100\n3 -\n"),
    [head] = sealOriginal(head, "BRHEAD1 1 1 0\n"),
})
local outOfOrder = expect(originalOutOfOrder(), "ready")
assert(not outOfOrder:chapterUnlocked(2) and not outOfOrder:chapterUnlocked(3))
assert(outOfOrder:commit("campaign", campaign, chapterOneClear))
assert(expect(originalOutOfOrder(), "ready"):chapterUnlocked(3))

local open, files = fixture("a")
local saved = expect(open(), "fresh")
assert(next(files) == nil, "A fresh launch should not write to the SD card.")
assert(saved:commit("campaign", campaign))
local firstA, firstHead = files[a], files[head]
assert(saved:commit(2, { seed = 13131, boss = 3, score = 3200 }))
assert(saved:commit(3, { seed = 17171, boss = 10, score = 14400 }))
local current = clone(files)
local reopened = expect(open(), "ready")
assert(reopened.data.campaign[5] == -21 and reopened.data[2].score == 3200 and reopened.data[3].boss == 10)
assert(saved:commit(3, { seed = 17171, boss = 10, score = 14300 }))
assert(not reopened:commit(3, { seed = 17171, boss = 10, score = 14000 }))
expect(reopened, "blocked", "integrity")
assert(not reopened.canReset and expect(open(), "ready").data[3].score == 14300)
assert(not saved:commit(3, { seed = 1, boss = 11, score = 1 }) and not saved:commit("campaign", { 0, 7 }))

local tampered, edited = fixture("a", current)
edited[a] = string.gsub(edited[a], "14400", "99999", 1)
local denied = expect(tampered(), "blocked", "integrity")
assert(denied.hasBackup and denied.canReset and edited[receipt])
local recovered = expect(tampered(), "recovered", "integrity")
assert(recovered.data[2].score == 3200 and recovered.data[3] == nil)
edited[a] = edited[a] .. "x"
local changedAgain = expect(tampered(), "blocked", "integrity")
assert(changedAgain.hasBackup and changedAgain.canReset, "An earlier receipt must not authorize a different edit.")
local afterward = expect(tampered(), "recovered", "integrity")
assert(afterward:commit(3, { seed = 17171, boss = 1, score = 0 }))
assert(string.match(edited[head], "^BRHEAD1 4 1 2\n"), "Recovery must continue beyond the previous high-water mark.")
expect(tampered(), "ready")

local reject, rejected, rejectFaults = fixture("a", current)
rejected[a] = string.gsub(rejected[a], "14400", "99999", 1)
local decision = expect(reject(), "blocked", "integrity")
assert(decision.canReset and decision.hasBackup)
local beforeReset = clone(rejected)
local rejectedArchive = "br-archive-" .. string.sub(auth.digest(rejected[a]), 1, 16) .. "-" .. a
rejectFaults[rejectedArchive] = "short"
assert(not decision:reset() and decision.reason == "write" and decision.hasBackup and decision.canReset)
for name, bytes in pairs(beforeReset) do assert(rejected[name] == bytes, "An archive failure changed " .. name) end
assert(expect(reject(), "recovered", "integrity").data[2].score == 3200)
local partialArchive = rejected[rejectedArchive]
rejectFaults[rejectedArchive] = nil
assert(decision:reset())
for name, bytes in pairs(beforeReset) do assert(archived(rejected, name, bytes), "Missing archived " .. name) end
assert(rejected[rejectedArchive] == partialArchive, "A retry must not overwrite the earlier archive.")
local keyCopies = 0
for name, bytes in pairs(rejected) do
    if string.match(name, "^br%-archive%-") and string.sub(name, -#key) == key and bytes == beforeReset[key] then
        keyCopies = keyCopies + 1
    end
end
assert(keyCopies == 1, "A retry must reuse unchanged archive copies.")
local afterReset = expect(reject(), "fresh")
assert(rejected[key] ~= current[key] and next(afterReset.data) == nil)
assert(afterReset:chapterUnlocked(1) and not afterReset:chapterUnlocked(2) and not afterReset:chapterUnlocked(3))

local noReceipt, invalid, receiptFaults = fixture("a", current)
invalid[a] = "bad save"
receiptFaults[receipt] = "short"
local waiting = expect(noReceipt(), "blocked", "integrity")
assert(not waiting.hasBackup and not waiting.canReset and not waiting:reset())
receiptFaults[receipt] = nil
assert(expect(noReceipt(), "blocked", "integrity").hasBackup)
expect(noReceipt(), "recovered", "integrity")

local badReceipt, receiptFiles, badReceiptFaults = fixture("a", current)
receiptFiles[a], receiptFiles[receipt] = "bad save", "can't be read"
badReceiptFaults[receipt] = "unreadable"
assert(not expect(badReceipt(), "blocked", "storage").canReset)
receiptFiles[key] = nil
assert(not expect(badReceipt(), "blocked", "storage").canReset)

local replay, replayed = fixture("a", current)
replayed[a] = firstA
expect(replay(), "blocked", "integrity")
assert(expect(replay(), "recovered", "integrity").data[3] == nil)
local rollback, rolled = fixture("a", current)
rolled[head] = firstHead
assert(not expect(rollback(), "blocked", "integrity").hasBackup)
local swap, swapped = fixture("a", current)
swapped[a], swapped[b] = swapped[b], swapped[a]
assert(not expect(swap(), "blocked", "integrity").hasBackup)
local foreign, copied = fixture("b")
assert(foreign():commit("campaign", campaign))
copied[a], copied[b] = current[a], current[b]
assert(not expect(foreign(), "blocked", "integrity").hasBackup)
local noKey, keyless = fixture("a", current)
keyless[key] = nil
assert(not expect(noKey(), "blocked", "key").hasBackup)
local orphanedReceipt = fixture("a", { [receipt] = edited[receipt] })
expect(orphanedReceipt(), "blocked", "key")

local sealedMalformed, malformed = fixture("a", current)
local body = "BRPROGRESS1 3\nC -\n2 -\n3 13131 11 100\n"
local sign = auth.signer(string.rep(string.char(170), 32))
malformed[a] = body .. sign("bad-reflex/standalone\0schema-1\0" .. a .. "\0" .. body) .. "\n"
expect(sealedMalformed(), "blocked", "integrity")
assert(expect(sealedMalformed(), "recovered", "integrity").data[3] == nil)

local torn, _, writeFaults = fixture("a", current)
writeFaults[head] = "short"
local interrupted = expect(torn(), "ready")
assert(not interrupted:commit(2, { seed = 2, boss = 2, score = 2 }))
assert(expect(interrupted, "blocked", "integrity").hasBackup and interrupted.canReset)
writeFaults[head] = nil
local repaired = expect(torn(), "recovered", "integrity")
assert(repaired.data[2].seed == 13131 and repaired.data[3].boss == 10)
assert(repaired:commit(2, { seed = 7, boss = 1, score = 0 }))
assert(expect(torn(), "ready").data[2].seed == 7)

local oldBytes = "ENCORE1 1 9 4 500 OK\n"
local old, unsigned = fixture("a", { [legacy] = oldBytes })
assert(expect(old(), "blocked", "legacy"):reset())
assert(expect(old(), "fresh").data[3] == nil and unsigned[legacy] == oldBytes and archived(unsigned, legacy, oldBytes))
unsigned[legacy] = oldBytes .. "changed"
expect(old(), "blocked", "legacy")

local retry, partial, archiveFaults = fixture("a", { [legacy] = oldBytes })
local archiveName = "br-archive-" .. string.sub(auth.digest(oldBytes), 1, 16) .. "-" .. legacy
archiveFaults[archiveName] = "open"
local retryStore = expect(retry(), "blocked", "legacy")
assert(not retryStore:reset() and partial[key] == nil and partial[legacy] == oldBytes)
archiveFaults[archiveName], partial[archiveName] = nil, "partly written"
assert(retryStore:reset() and archived(partial, legacy, oldBytes))
assert(partial[archiveName] == "partly written", "Retry must preserve the earlier archive path.")

local reset, preserved, resetFaults = fixture("a", current)
local resetStore = expect(reset(), "ready")
resetFaults[head] = "short"
assert(not resetStore:reset())
for name, bytes in pairs(current) do assert(archived(preserved, name, bytes), "Missing archived " .. name) end
assert(preserved[key] == current[key], "The old key must survive an interrupted reset before commit.")
resetFaults[head] = nil
local interruptedReset = expect(reset(), "blocked", "integrity")
assert(interruptedReset.canReset and not interruptedReset.hasBackup)
assert(interruptedReset:reset() and next(expect(reset(), "fresh").data) == nil)

local blockedKey, pending, keyFault = fixture("a", current)
local keyAttempt = expect(blockedKey(), "ready")
keyFault[key] = "write-open"
assert(not keyAttempt:reset() and pending[key] == current[key])
assert(not expect(blockedKey(), "blocked", "integrity").hasBackup)
keyFault[key] = nil
assert(expect(blockedKey(), "blocked", "integrity"):reset())

local unreadable, _, fault = fixture("a", current)
fault[a] = "open"
assert(not expect(unreadable(), "blocked", "storage").canReset)
local big = fixture("a", { [legacy] = string.rep("X", 1025) })
assert(not expect(big(), "blocked", "storage").canReset)
print("Save smoke passed: HMAC vectors, aggregate and slot authentication, and stale or foreign record rejection.")
print("Chapter checkpoints, earned unlocks, and signed save migration passed.")
print("Tamper lock, verified reopen, interrupted saves, legacy rejection, and verified reset archives passed.")
