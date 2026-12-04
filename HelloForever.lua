local iqRemarks = {
    "Mozog darovali vede. Veda ho vrátila.",
    "Rozmýšľal si nahlas. V miestnosti bolo ticho.",
    "Tvoj jediný správny tip bol, že potrebuješ nápovedu.",
    "Keď ti povedali, že test je na čas, spýtal si sa, koľko váži.",
    "Aj kalkulačka ti povedala, aby si to skúsil z hlavy.",
    "Test si odovzdal prázdny. Bola to tvoja najpresnejšia odpoveď.",
    "V kolónke IQ máš menej než v kolónke vek.",
    "Ty nepotrebuješ IQ test, ty potrebuješ technickú podporu.",
}

local lengthRemarks = {
    "To je aj s pravítkom?",
    "Zaokrúhľoval si nahor?",
    "Prvé dva centimetre boli optimizmus.",
    "Urológ si to najprv pomýlil s preklepom.",
    "V správe z pitvy zabudli prepnúť milimetre na centimetre. Aspoň tak to vysvetľuješ.",
    "Pri meraní si začal od jednotky. Všetci sme to videli.",
    "Na fotke z miesta činu je len šípka.",
    "Pravítko si položil na výšku. Aspoň niečo bolo dlhé.",
    "Toľko namerali aj od nuly po okraj pravítka.",
    "Urológ si zavolal kolegu. Ani jeden nechcel podpísať meranie sám.",
    "Keď si povedal, že v zime sa zmenšuje, urológ sa spýtal, koľko bolo stupňov.",
    "Tvoje trenky majú viac voľného miesta než slovenské parkoviská.",
    "Tvoja frajerka si myslela, že ešte stále máš oblečené slipy.",
    "Aj tvoja vlastná ruka si pýta refund.",
    "To je anatomický ekvivalent demo verzie.",
}

local supportedChatTypes = {
    SAY = true,
    PARTY = true,
    RAID = true,
    INSTANCE_CHAT = true,
    GUILD = true,
}

local function sendResult(message, editBox)
    local chatType = editBox and editBox:GetChatType()
    if supportedChatTypes[chatType] then
        C_ChatInfo.SendChatMessage(message, chatType, editBox.languageID)
    else
        print(message)
    end
end

local function rollIQ()
    local iq = math.random(1, 200)
    local message = "Moje IQ je " .. iq .. "."
    if iq < 50 then
        message = message .. " " .. iqRemarks[math.random(#iqRemarks)]
    end
    return message, iq
end

local function rollLength()
    local length = math.random(1, 30)
    local message = "Moja cicina má " .. length .. " cm."
    if length < 5 then
        message = message .. " " .. lengthRemarks[math.random(#lengthRemarks)]
    end
    return message, length
end

-- label: text do okna výzvy (bez diakritiky), title/unit: súhrnná správa v party,
-- low/remarks: hláška pre najslabšieho v súhrne.
local challenges = {
    iq = { kind = "iq", label = "IQ", title = "IQ", unit = "", low = 50, remarks = iqRemarks, roll = rollIQ },
    cicina = { kind = "cicina", label = "dlzku ciciny", title = "cicina", unit = " cm", low = 5,
        remarks = lengthRemarks, roll = rollLength },
}
local challengePrefix = "HelloForever2"
local challengePopup = "HELLOFOREVER_PARTY_CHALLENGE"

local function partyChannel()
    if IsInGroup(LE_PARTY_CATEGORY_INSTANCE) then
        return not IsInRaid(LE_PARTY_CATEGORY_INSTANCE) and "INSTANCE_CHAT" or nil
    end
    if IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME) then
        return "PARTY"
    end
end

-- Server doručuje PARTY a INSTANCE_CHAT správy len členom danej skupiny,
-- preto stačí overiť, že klient je v takej skupine (bez raidu).
local function inGroupChannel(channel)
    if channel == "PARTY" then
        return IsInGroup(LE_PARTY_CATEGORY_HOME) and not IsInRaid(LE_PARTY_CATEGORY_HOME)
    elseif channel == "INSTANCE_CHAT" then
        return IsInGroup(LE_PARTY_CATEGORY_INSTANCE) and not IsInRaid(LE_PARTY_CATEGORY_INSTANCE)
    end
    return false
end

-- Na Foreveri má odosielateľ addon správy aj priezvisko ("Efe Imperial"),
-- kým UnitName vracia len krstné meno ("Efe"). Porovnáva sa preto prvé slovo.
local function isSelf(sender)
    local name, realm = strsplit("-", sender, 2)
    local firstName = name and name:match("^%S+")
    local myName = UnitName("player")
    if not firstName or not myName or firstName:lower() ~= myName:lower() then
        return false
    end
    local myRealm = GetNormalizedRealmName()
    return not realm or realm == "" or not myRealm
        or realm:gsub("[%s%-']", ""):lower() == myRealm:gsub("[%s%-']", ""):lower()
end

-- Zvuky. Addon nevie čítať obsah priečinka, preto každý nový súbor treba dopísať
-- sem a hru úplne reštartovať (/reload nestačí). Názvy súborov bez diakritiky a medzier.
-- Pri melisko sa poradie nemení, party si posiela číslo zvuku.
local soundRoot = "Interface\\AddOns\\HelloForever\\sounds\\"
local soundSets = {
    melisko = {
        folder = "melisko",
        "melisko-ty-svina.mp3",
        "melisko-aby-ta-mater.mp3",
        "melisko-ah-boha.mp3",
        "melisko-boha.mp3",
        "melisko-jebem-ja-vasho.mp3",
        "melisko-jezis-maria-aha-co-je-tu.mp3",
        "melisko-no-toto-som-nevideu.mp3",
    },
    win = {
        folder = "random-rollwin-sounds",
        "Mier.mp3",
        "crash-bandicoot.mp3",
        "dhaakujem.mp3",
        "meow-hahahahaha.mp3",
        "prekvapko.mp3",
        "san_andreas_cj_NO_SHIT.mp3",
        "yoda.mp3",
    },
    loss = {
        folder = "random-rollloss-sounds",
        "0-0-00.mp3",
        "aughh.mp3",
        "devat.mp3",
        "huh.mp3",
        "kurwa.ogg",
        "norka-co-si-to-dovoluje.mp3",
        "norka-rage.mp3",
        "pou-nya.mp3",
        "pufferfiiish.mp3",
        "tak-to-ti-je-uplne-napicu.mp3",
        "to-som-si-mohol-myslet.mp3",
        "vasky.mp3",
        "zakerny-potkan.mp3",
    },
}
local meliskoSounds = soundSets.melisko

-- Z ktorých sád sa berie zvuk pri výhre a prehre. Prehra berie aj melisko.
-- Každý súbor v spojených sadách má rovnakú šancu.
local soundPools = {
    melisko = { "melisko" },
    win = { "win" },
    loss = { "loss", "melisko" },
    all = { "melisko", "win", "loss" },
}

local function playSound(setName, index)
    local set = soundSets[setName]
    local file = set[index or math.random(#set)]
    return PlaySoundFile(soundRoot .. set.folder .. "\\" .. file, "Master"), set.folder .. "/" .. file
end
local function playMelisko(index)
    return playSound("melisko", index)
end
-- Vyberie náhodný súbor z poolu; vráti názov sady a číslo súboru v nej.
local function pickRandom(poolName)
    local pool, total = soundPools[poolName], 0
    for _, setName in ipairs(pool) do
        total = total + #soundSets[setName]
    end
    local pick = math.random(total)
    for _, setName in ipairs(pool) do
        local count = #soundSets[setName]
        if pick <= count then
            return setName, pick
        end
        pick = pick - count
    end
end
local function playRandom(poolName)
    return playSound(pickRandom(poolName))
end

-- Porovnanie /iq a /cicina v party: keď do minúty niekto v rovnakej kategórii
-- vyžrebuje viac, prehrá sa loss zvuk; keď menej, win zvuk (vždy, 100 %).
-- Počuje to len hráč, ktorého sa výsledok týka. Prehru treba ohlásiť aj po výhre,
-- ak neskôr príde niekto s vyšším číslom.
local rollWindow = 60
local myRolls = {}                      -- kind -> { value, time, won, lost }
local otherRolls = { iq = {}, cicina = {} } -- kind -> sender -> { value, time }
local lastRoll = "žiadny"

local function compareRolls(kind)
    local mine = myRolls[kind]
    if not mine or mine.lost then
        return
    end
    local higherBy, higherValue, lowerBy, lowerValue
    for sender, roll in pairs(otherRolls[kind]) do
        if math.abs(roll.time - mine.time) <= rollWindow then
            if roll.value > mine.value and (not higherValue or roll.value > higherValue) then
                higherBy, higherValue = sender, roll.value
            elseif roll.value < mine.value and (not lowerValue or roll.value < lowerValue) then
                lowerBy, lowerValue = sender, roll.value
            end
        end
    end
    if higherBy then
        mine.lost = true
        playRandom("loss")
        print(("HelloForever: %s má %d, ty %d. Prehral si."):format(higherBy, higherValue, mine.value))
    elseif lowerBy and not mine.won then
        mine.won = true
        playRandom("win")
        print(("HelloForever: %s má %d, ty %d. Vyhral si."):format(lowerBy, lowerValue, mine.value))
    end
end

local function recordMyRoll(kind, value)
    myRolls[kind] = { value = value, time = GetTime() }
    local channel = partyChannel()
    if channel then
        C_ChatInfo.SendAddonMessage(challengePrefix, "roll:" .. kind .. ":" .. value, channel)
    end
    compareRolls(kind)
end

local function recordOtherRoll(kind, value, sender)
    otherRolls[kind][sender] = { value = value, time = GetTime() }
    lastRoll = sender .. " " .. kind .. " " .. value
    compareRolls(kind)
end

-- Výzva (/iq ask, /cicina ask): vyzývateľ hádže tiež, ale výsledok drží. Kto dá Áno,
-- pošle mu výsledok addonom ("ans:<kind>:<hodnota>"), Nie pošle "ans:<kind>:no".
-- Keď odpovedia všetci (najneskôr po čase okna), vyzývateľ napíše jednu súhrnnú
-- správu do party a pošle "res:<kind>:<hodnoty>", aby win/loss zvuk zaznel všetkým
-- zúčastneným naraz pri vyhlásení.
local challengeTime = 32 -- okno má 30 s, rezerva na doručenie
local sessions = {}      -- kind -> { channel, myValue, expected, answers, from }
local myAnswers = {}     -- kind -> { value, time }: moja odpoveď čaká na vyhlásenie

-- "Efe Imperial-Realm" -> "Efe"
local function shortName(sender)
    local name = strsplit("-", sender)
    return name and name:match("^%S+") or sender
end

local function playResultSound(myValue, values)
    local skippedMine, higher, lower = false, false, false
    for _, value in ipairs(values) do
        if value == myValue and not skippedMine then
            skippedMine = true
        elseif value > myValue then
            higher = true
        elseif value < myValue then
            lower = true
        end
    end
    if higher then
        playRandom("loss")
    elseif lower then
        playRandom("win")
    end
end

local function finishSession(kind)
    local session = sessions[kind]
    if not session then
        return
    end
    sessions[kind] = nil
    local challenge = challenges[kind]

    local results, cowards, values = {}, {}, {}
    for _, answer in ipairs(session.answers) do
        if answer.value then
            results[#results + 1] = answer
            values[#values + 1] = answer.value
        else
            cowards[#cowards + 1] = answer.name
        end
    end
    table.sort(results, function(a, b) return a.value > b.value end)

    local parts = {}
    for _, result in ipairs(results) do
        parts[#parts + 1] = result.name .. " " .. result.value .. challenge.unit
    end
    local message = "Výzva " .. challenge.title .. ": " .. table.concat(parts, ", ") .. "."
    if #results > 1 then
        local winners = {}
        for _, result in ipairs(results) do
            if result.value == results[1].value then
                winners[#winners + 1] = result.name
            end
        end
        message = message .. (#winners > 1 and " Remíza: " .. table.concat(winners, ", ") .. "!"
            or " Vyhral " .. winners[1] .. "!")
    elseif #cowards == 0 then
        message = message .. " Nikto iný sa neozval."
    end
    if #cowards > 0 then
        message = message .. " " .. table.concat(cowards, ", ")
            .. (#cowards > 1 and " sú slabé kkt." or " je slabý kkt.")
    end
    -- Hláška pre najslabšieho, ak sa zmestí do limitu chatovej správy (255 bajtov).
    local last = results[#results]
    if last.value < challenge.low then
        local remark = " " .. last.name .. ": " .. challenge.remarks[math.random(#challenge.remarks)]
        if #message + #remark <= 255 then
            message = message .. remark
        end
    end

    if inGroupChannel(session.channel) then
        C_ChatInfo.SendChatMessage(message, session.channel)
        C_ChatInfo.SendAddonMessage(challengePrefix, "res:" .. kind .. ":" .. table.concat(values, ","),
            session.channel)
    else
        print("HelloForever: " .. message)
    end
    playResultSound(session.myValue, values)
end

local function startSession(kind, channel)
    local _, value = challenges[kind].roll()
    local category = channel == "INSTANCE_CHAT" and LE_PARTY_CATEGORY_INSTANCE or LE_PARTY_CATEGORY_HOME
    local session = {
        channel = channel,
        myValue = value,
        expected = GetNumGroupMembers(category) - 1,
        answers = { { name = UnitName("player"), value = value } },
        from = {},
    }
    sessions[kind] = session
    C_Timer.After(challengeTime, function()
        if sessions[kind] == session then
            finishSession(kind)
        end
    end)
end

local function recordAnswer(kind, sender, value)
    local session = sessions[kind]
    if not session or session.from[sender] then
        return
    end
    session.from[sender] = true
    session.answers[#session.answers + 1] = { name = shortName(sender), value = value }
    if #session.answers - 1 >= session.expected then
        finishSession(kind)
    end
end

StaticPopupDialogs[challengePopup] = {
    -- Bez diakritiky: predvolené písmo okien nemá č, ď, ĺ, ľ, ň, ŕ, ť (zobrazí štvorčeky).
    text = "%s ta vyzyva na %s. Prijimas?",
    button1 = YES,
    button2 = NO,
    timeout = 30,
    whileDead = true,
    hideOnEscape = true,
    noCancelOnEscape = true,
    -- Odpoveď ide addonom vyzývateľovi, do party ju napíše on v súhrne.
    OnAccept = function(_, data)
        if not data.preview and inGroupChannel(data.channel) then
            local kind = data.challenge.kind
            local _, value = data.challenge.roll()
            myAnswers[kind] = { value = value, time = GetTime() }
            C_ChatInfo.SendAddonMessage(challengePrefix, "ans:" .. kind .. ":" .. value, data.channel)
            print("HelloForever: hodil si, výsledky všetkých prídu do party naraz.")
        end
    end,
    OnCancel = function(_, data, reason)
        if reason == "clicked" and not data.preview and inGroupChannel(data.channel) then
            C_ChatInfo.SendAddonMessage(challengePrefix, "ans:" .. data.challenge.kind .. ":no", data.channel)
        end
    end,
}

local challengeEvents = CreateFrame("Frame")
local lastReceived = "žiadna"
local function showChallenge(kind, sender, channel, preview)
    local challenge = challenges[kind]
    if challenge and not StaticPopup_Visible(challengePopup) then
        local popup = StaticPopup_Show(challengePopup, sender, challenge.label,
            { sender = sender, challenge = challenge, channel = channel, preview = preview })
        lastReceived = popup and "okno zobrazené" or "výzva doručená, okno sa neotvorilo"
    else
        lastReceived = challenge and "okno výzvy už je otvorené" or "neznámy typ výzvy"
    end
    if preview then
        print("HelloForever: lokálny test – " .. lastReceived .. ".")
    end
end

local registration = C_ChatInfo.RegisterAddonMessagePrefix(challengePrefix)
local registered = registration == true or registration == Enum.RegisterAddonMessagePrefixResult.Success
    or registration == Enum.RegisterAddonMessagePrefixResult.DuplicatePrefix
if registered then
    challengeEvents:RegisterEvent("CHAT_MSG_ADDON")
end
challengeEvents:SetScript("OnEvent", function(_, _, prefix, message, channel, sender)
    if issecretvalue(prefix) or prefix ~= challengePrefix then
        return
    end
    if issecretvalue(sender) or issecretvalue(channel) or issecretvalue(message) then
        lastReceived = "klient skryl údaje výzvy"
        return
    end
    local meliskoIndex = tonumber(message:match("^melisko:(%d+)$"))
    if meliskoIndex then
        if meliskoSounds[meliskoIndex] and not isSelf(sender) and inGroupChannel(channel) then
            playMelisko(meliskoIndex)
        end
        return
    end
    -- /hf rnd od spoluhráča: "snd:<sada>:<číslo>". Neznámy súbor (iná verzia) sa ticho preskočí.
    local soundSet, soundIndex = message:match("^snd:(%a+):(%d+)$")
    if soundSet then
        soundIndex = tonumber(soundIndex)
        if soundSets[soundSet] and soundSets[soundSet][soundIndex] and not isSelf(sender)
            and inGroupChannel(channel) then
            playSound(soundSet, soundIndex)
        end
        return
    end
    -- Odpoveď na moju výzvu; spracuje ju len ten, kto má otvorenú výzvu daného druhu.
    local answerKind, answerValue = message:match("^ans:(%a+):(%w+)$")
    if answerKind then
        if challenges[answerKind] and not isSelf(sender) and inGroupChannel(channel) then
            recordAnswer(answerKind, sender, tonumber(answerValue) or false)
        end
        return
    end
    -- Vyhlásenie výzvy: kto odpovedal Áno, porovná svoj výsledok a pustí win/loss zvuk.
    local resultKind, resultValues = message:match("^res:(%a+):([%d,]+)$")
    if resultKind then
        local mine = myAnswers[resultKind]
        if mine and not isSelf(sender) and inGroupChannel(channel) and GetTime() - mine.time <= rollWindow then
            myAnswers[resultKind] = nil
            local values = {}
            for value in resultValues:gmatch("%d+") do
                values[#values + 1] = tonumber(value)
            end
            playResultSound(mine.value, values)
        end
        return
    end
    local rollKind, rollValue = message:match("^roll:(%a+):(%d+)$")
    if rollKind then
        if otherRolls[rollKind] and not isSelf(sender) and inGroupChannel(channel) then
            recordOtherRoll(rollKind, tonumber(rollValue), sender)
        end
        return
    end
    if isSelf(sender) then
        lastReceived = "vlastná výzva od " .. sender .. " (ignorovaná, to je v poriadku)"
        return
    end
    if not inGroupChannel(channel) then
        lastReceived = "preskočená: kanál " .. tostring(channel) .. ", skupina "
            .. (partyChannel() or "žiadna") .. ", od " .. tostring(sender)
        return
    end
    showChallenge(message, sender, channel)
end)

-- Roll o item: keď si hodil Need, Greed alebo Transmog a drop má víťaza, s 70 %
-- šancou sa prehrá win alebo loss zvuk. Pass a drop bez tvojho rollu nerobia nič.
-- Výsledky berie z histórie lootu, takže ostatní addon mať nemusia.
local lootSoundChance = 0.7

local function plain(value, kind)
    if not issecretvalue(value) and type(value) == kind then
        return value
    end
end

local rollStates = Enum.EncounterLootDropRollState or {}
local rollNames = {}
for name, value in pairs(rollStates) do
    rollNames[value] = name
end
local function isRoll(state)
    return state ~= nil and (state == rollStates.NeedMainSpec or state == rollStates.NeedOffSpec
        or state == rollStates.Greed or state == rollStates.Transmog)
end

local function lootSound(setName)
    if math.random() < lootSoundChance then
        playRandom(setName)
        return ""
    end
    return " (bez zvuku, 30 %)"
end

local lastLoot = "žiadny"
local finishedDrops = {}
local lootEvents = CreateFrame("Frame")
pcall(lootEvents.RegisterEvent, lootEvents, "LOOT_HISTORY_UPDATE_DROP")
lootEvents:SetScript("OnEvent", function(_, _, encounterID, lootListID)
    encounterID, lootListID = plain(encounterID, "number"), plain(lootListID, "number")
    if not encounterID or not lootListID or not (C_LootHistory and C_LootHistory.GetSortedInfoForDrop) then
        return
    end
    -- Udalosť chodí pri každom rolle; vyhodnocuje sa raz, keď má drop víťaza.
    local key = encounterID .. ":" .. lootListID
    if finishedDrops[key] then
        return
    end
    local ok, drop = pcall(C_LootHistory.GetSortedInfoForDrop, encounterID, lootListID)
    if not ok or type(drop) ~= "table" or type(drop.winner) ~= "table" then
        return
    end
    finishedDrops[key] = true

    local item = plain(drop.itemHyperlink, "string") or "item"
    local myRoll, myState, iWon = nil, nil, plain(drop.winner.isSelf, "boolean")
    for _, info in ipairs(type(drop.rollInfos) == "table" and drop.rollInfos or {}) do
        if type(info) == "table" and plain(info.isSelf, "boolean") then
            myRoll = plain(info.roll, "number")
            myState = plain(info.state, "number")
            iWon = iWon or plain(info.isWinner, "boolean")
        end
    end
    myState = myState or plain(drop.playerRollState, "number")
    if not isRoll(myState) then
        lastLoot = item .. ": nehádzal si (" .. tostring(rollNames[myState] or myState) .. ")"
        return
    end
    local rollType = rollNames[myState] or "?"

    if iWon then
        lastLoot = ("%s: vyhral si, %s %s"):format(item, rollType, tostring(myRoll or "?")) .. lootSound("win")
        return
    end

    local winner = plain(drop.winner.playerName, "string") or "niekto"
    local winnerRoll = plain(drop.winner.roll, "number")
    lastLoot = ("%s: vyhral %s (%s), ty %s %s"):format(item, winner, tostring(winnerRoll or "?"),
        rollType, tostring(myRoll or "?")) .. lootSound("loss")
    print(("HelloForever: %s vyhral %s (%s), ty si hodil %s."):format(winner, item,
        tostring(winnerRoll or "?"), tostring(myRoll or "?")))
end)

local function sendChallenge(kind)
    local channel = partyChannel()
    if not channel then
        print("Výzvu môžeš poslať iba v party.")
        return
    end
    if sessions[kind] then
        print("HelloForever: tvoja výzva ešte beží, počkaj na výsledky.")
        return
    end

    local result = C_ChatInfo.SendAddonMessage(challengePrefix, kind, channel)
    if result == Enum.SendAddonMessageResult.Success or result == true then
        startSession(kind, channel)
        print("HelloForever: výzva odoslaná cez " .. channel
            .. ". Hodil si tiež, výsledky všetkých prídu do party naraz (najneskôr o 30 s).")
    else
        print("HelloForever: výzvu sa nepodarilo odoslať (kód " .. tostring(result) .. ").")
    end
end

local function runCommand(kind, args, editBox)
    if args:lower() == "ask" then
        sendChallenge(kind)
    elseif args:lower() == "test" then
        showChallenge(kind, "Lokalny test", nil, true)
    else
        local message, value = challenges[kind].roll()
        sendResult(message, editBox)
        recordMyRoll(kind, value)
    end
end

SLASH_HELLOFOREVERIQ1 = "/iq"
SlashCmdList["HELLOFOREVERIQ"] = function(args, editBox)
    runCommand("iq", args, editBox)
end

SLASH_HELLOFOREVERCICINA1 = "/cicina"
SlashCmdList["HELLOFOREVERCICINA"] = function(args, editBox)
    runCommand("cicina", args, editBox)
end

-- /melisko a /hf rnd zdieľajú 3 s cooldown, aby sa party nedala zaspamovať.
local lastSharedSound = 0
local function sharedSoundReady()
    if GetTime() - lastSharedSound < 3 then
        return false
    end
    lastSharedSound = GetTime()
    return true
end

SLASH_HELLOFOREVERMELISKO1 = "/melisko"
SlashCmdList["HELLOFOREVERMELISKO"] = function()
    if not sharedSoundReady() then
        return
    end
    local index = math.random(#meliskoSounds)
    playMelisko(index)
    local channel = partyChannel()
    if channel then
        C_ChatInfo.SendAddonMessage(challengePrefix, "melisko:" .. index, channel)
    end
end

local function randomSound()
    if not sharedSoundReady() then
        return
    end
    local setName, index = pickRandom("all")
    playSound(setName, index)
    local channel = partyChannel()
    if channel then
        C_ChatInfo.SendAddonMessage(challengePrefix, "snd:" .. setName .. ":" .. index, channel)
    end
end

local helpLines = {
    "|cff33ff99HelloForever 0.8.0|r - príkazy:",
    "|cffffd100/iq|r - vyžrebuje IQ 1-200 a pošle ho do kanála z chatového riadku (pod 50 pridá hlášku).",
    "|cffffd100/cicina|r - vyžrebuje 1-30 cm a pošle do kanála z chatového riadku (pod 5 pridá hlášku).",
    "|cffffd100/iq ask|r, |cffffd100/cicina ask|r - vyzve ostatných v party s addonom (okno Áno/Nie)."
        .. " Hádžeš aj ty, výsledky všetkých aj s víťazom prídu do party chatu naraz.",
    "|cffffd100/iq test|r, |cffffd100/cicina test|r - lokálne ukáže okno výzvy, nič neposiela.",
    "|cffffd100/melisko|r - náhodný melisko zvuk, počuje ho aj party.",
    "|cffffd100/hf rnd|r - náhodný zvuk zo všetkých zvukov, počuje ho aj party.",
    "|cffffd100/hf help|r - tento zoznam.",
    "|cffffd100/hfdebug|r - stav addonu; |cffffd100/hfdebug sounds|r skontroluje zvukové súbory,"
        .. " |cffffd100/hfdebug sound win||loss||melisko|r prehrá ukážku len tebe.",
    "Automaticky: keď v party do minúty niekto hodí /iq alebo /cicina viac/menej ako ty, zaznie loss/win zvuk."
        .. " Pri rolle o item (Need/Greed/Transmog) zaznie s 70 % šancou.",
}

SLASH_HELLOFOREVERHF1 = "/hf"
SlashCmdList["HELLOFOREVERHF"] = function(args)
    local command = (args or ""):lower():match("^%s*(%S*)")
    if command == "rnd" then
        randomSound()
    else
        if command ~= "" and command ~= "help" then
            print("HelloForever: neznámy príkaz /hf " .. command .. ".")
        end
        for _, line in ipairs(helpLines) do
            print(line)
        end
    end
end

SLASH_HELLOFOREVERDEBUG1 = "/hfdebug"
SlashCmdList["HELLOFOREVERDEBUG"] = function(args)
    if args == "popup" then
        StaticPopup_Show(challengePopup, "Ukazka", challenges.iq.label, { preview = true })
        return
    end
    -- /hfdebug sound [melisko|win|loss]: prehrá náhodný zvuk ako pri skutočnej
    -- výhre/prehre (loss teda berie aj melisko). Predvolene melisko.
    local soundArg = args:match("^sound%s*(%a*)$")
    if soundArg then
        local willPlay, file = playRandom(soundPools[soundArg] and soundArg or "melisko")
        print("HelloForever: " .. file .. " "
            .. (willPlay and "hrá." or "sa nenašiel. Po pridaní súboru reštartuj hru, /reload nestačí."))
        return
    end
    -- /hfdebug sounds: skúsi načítať každý súbor (hneď ho zastaví) a vypíše chýbajúce.
    if args == "sounds" then
        local missing, total = {}, 0
        for setName, set in pairs(soundSets) do
            for _, file in ipairs(set) do
                total = total + 1
                local willPlay, handle = PlaySoundFile(soundRoot .. set.folder .. "\\" .. file, "Master")
                if willPlay and handle then
                    StopSound(handle)
                else
                    missing[#missing + 1] = setName .. "/" .. file
                end
            end
        end
        print(("HelloForever: zvuky OK %d/%d."):format(total - #missing, total)
            .. (#missing > 0 and " Chýba: " .. table.concat(missing, ", ") .. ". Po pridaní súboru reštartuj hru." or ""))
        return
    end
    print("HelloForever 0.8.0 | registrácia: " .. tostring(registered)
        .. " | skupina: " .. (partyChannel() or "žiadna") .. " | prijatá výzva: " .. lastReceived
        .. " | posledný cudzí výsledok: " .. lastRoll .. " | posledný roll o item: " .. lastLoot)
end
