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
        "melisko-anoo.mp3",
        "melisko-co-mam-kradnut.mp3",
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
        "dobre-tak-tych.mp3",
        "tutovka.mp3",
        "homelander.mp3",
        "say2.ogg",
        "will-smith.mp3",
        "yipeee_loong.mp3",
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
        "Among-us.mp3",
        "norka-rage2.mp3",
        "norka-rage3.mp3",
        "rysave-prasce.mp3",
        "to-mi-nevychadza.mp3",
        "plankton.mp3",
        "ahh-echo.mp3",
        "augh-fast.mp3",
        "cat-laugh.mp3",
        "haggle3.ogg",
        "idle1.ogg",
        "murloc.mp3",
        "no1.ogg",
        "nokia.mp3",
        "samsung.mp3",
        "vine.mp3",
        "norka-ojbt.mp3",
        "norka-vrabec.mp3",
        "norkaa-rage.mp3",
    },
    -- Hrá len tomu, komu padla 1 (/iq, /cicina, výzva, roll o item). Namiesto win/loss zvuku.
    roll1 = {
        folder = "roll1",
        "gta-wasted.mp3",
        "xp-shutdown.mp3",
        "nelson-haha.mp3",
        "roblox-oof.mp3",
        "xp-error.mp3",
        "wii-strike.mp3",
    },
    -- Padla presne 7 / 9: vždy tento zvuk namiesto win/loss.
    roll7 = {
        folder = "roll7",
        "hetes.mp3",
    },
    roll9 = {
        folder = "roll9",
        "devat.mp3",
    },
}
local meliskoSounds = soundSets.melisko

-- Z ktorých sád sa berie zvuk pri výhre a prehre. Prehra berie aj melisko.
-- Výber z poolu je vážený: menej prehrané zvuky majú väčšiu šancu (viď pickRandom).
local soundPools = {
    melisko = { "melisko" },
    win = { "win" },
    loss = { "loss", "melisko" },
    all = { "melisko", "win", "loss" },
    roll1 = { "roll1" },
    roll7 = { "roll7" },
    roll9 = { "roll9" },
}

-- Počítadlo prehratí (len v pamäti, vynuluje sa po /reload alebo reštarte). Zvuk,
-- ktorý hral menej, má pri náhodnom výbere väčšiu šancu: váha = 1 / (1 + počet
-- prehratí nad minimom). Rátajú sa len zvuky po rolle (playRandom), nie /melisko
-- ani /hf rnd (ani keď ich pošle niekto z party).
-- Nastavenia (Esc → Options → AddOns → Hello Forever, alebo /hf config).
-- Ukladajú sa do HelloForeverDB (spoločné pre všetky postavy).
local settingDefaults = {
    alwaysItemSound = true, -- po rolle o item vždy zvuk
    itemSoundChance = 50,   -- % šanca na zvuk po rolle o item, keď nie je "vždy"
    roll1Chance = 15,       -- % šanca na roll1 zvuk pri prehre
    weightStrength = 1,     -- 0 = čistý random, vyššie = viac uprednostní menej prehrané
    compareSounds = true,   -- win/loss zvuky pri /iq, /cicina a výzvach
    specialSounds = true,   -- špeciálne zvuky pri 1, 7, 9
}
local function cfg(key)
    local db = HelloForeverDB
    if type(db) == "table" and db[key] ~= nil then
        return db[key]
    end
    return settingDefaults[key]
end
local function setCfg(key, value)
    HelloForeverDB = type(HelloForeverDB) == "table" and HelloForeverDB or {}
    HelloForeverDB[key] = value
end

local soundPlayCounts = {}
local function playCounts()
    return soundPlayCounts
end
local function soundKey(set, index)
    return set.folder .. "/" .. set[index]
end

-- Meme obrázok: objaví sa s prechodom, chvíľu ostane, potom sa stratí.
-- Súbory: images\<nazov>.tga (32-bit TGA s alpha, rozmery mocnina dvojky).
-- Po pridaní nového súboru treba reštartovať hru, /reload nestačí.
local memeFrame
local function showMeme(file, width, height)
    if not memeFrame then
        memeFrame = CreateFrame("Frame", nil, UIParent)
        memeFrame:SetPoint("CENTER", 0, 120)
        memeFrame:SetFrameStrata("HIGH")
        memeFrame.tex = memeFrame:CreateTexture(nil, "ARTWORK")
        memeFrame.tex:SetAllPoints()

        local ag = memeFrame:CreateAnimationGroup()
        local fadeIn = ag:CreateAnimation("Alpha")
        fadeIn:SetFromAlpha(0)
        fadeIn:SetToAlpha(1)
        fadeIn:SetDuration(0.5)
        fadeIn:SetOrder(1)
        local fadeOut = ag:CreateAnimation("Alpha")
        fadeOut:SetFromAlpha(1)
        fadeOut:SetToAlpha(0)
        fadeOut:SetDuration(1)
        fadeOut:SetStartDelay(3)
        fadeOut:SetOrder(2)
        ag:SetScript("OnFinished", function() memeFrame:Hide() end)
        memeFrame.anim = ag
    end
    memeFrame:SetSize(width or 256, height or 256)
    memeFrame.tex:SetTexture("Interface\\AddOns\\HelloForever\\images\\" .. (file or "meme"))
    memeFrame.anim:Stop()
    memeFrame:Show()
    memeFrame.anim:Play()
end

-- Zvuky, ku ktorým sa ukáže aj obrázok: súbor zvuku -> obrázok a veľkosť na obrazovke.
local soundMemes = {
    ["plankton.mp3"] = { "plankton", 182, 300 },
}

local function playSound(setName, index, countIt)
    local set = soundSets[setName]
    index = index or math.random(#set)
    local key = soundKey(set, index)
    if countIt then
        local counts = playCounts()
        counts[key] = (counts[key] or 0) + 1
    end
    local willPlay = PlaySoundFile(soundRoot .. set.folder .. "\\" .. set[index], "Master")
    local meme = soundMemes[set[index]]
    if willPlay and meme then
        showMeme(meme[1], meme[2], meme[3])
    end
    return willPlay, key
end
local function playMelisko(index)
    return playSound("melisko", index)
end
-- Vyberie náhodný súbor z poolu; vráti názov sady a číslo súboru v nej.
-- Menej prehrané zvuky majú väčšiu šancu (viď playCounts).
local function pickRandom(poolName)
    local counts, minCount = playCounts(), math.huge
    local candidates = {}
    for _, setName in ipairs(soundPools[poolName]) do
        local set = soundSets[setName]
        for index = 1, #set do
            local count = counts[soundKey(set, index)] or 0
            candidates[#candidates + 1] = { setName, index, count }
            minCount = math.min(minCount, count)
        end
    end
    if #candidates == 0 then
        return
    end
    local total, strength = 0, cfg("weightStrength")
    for _, c in ipairs(candidates) do
        c[4] = 1 / (1 + c[3] - minCount) ^ strength
        total = total + c[4]
    end
    local pick = math.random() * total
    for _, c in ipairs(candidates) do
        pick = pick - c[4]
        if pick <= 0 then
            return c[1], c[2]
        end
    end
    local last = candidates[#candidates]
    return last[1], last[2]
end
local function playRandom(poolName)
    local setName, index = pickRandom(poolName)
    if not setName then
        return false, poolName .. " (prázdna sada)"
    end
    return playSound(setName, index, true)
end

-- Padla mi 1, 7 alebo 9: špeciálny zvuk len pre mňa namiesto win/loss.
local specialRolls = { [1] = "roll1", [7] = "roll7", [9] = "roll9" }
-- Prehra: so šancou z nastavení (predvolene 15 %) zaznie zvuk z roll1, inak loss/melisko.
local function playLoss()
    if math.random() * 100 < cfg("roll1Chance") then
        return playRandom("roll1")
    end
    return playRandom("loss")
end
local function isSpecialRoll(value)
    return cfg("specialSounds") and specialRolls[value] ~= nil
end
local function playSpecialRoll(value)
    playRandom(specialRolls[value])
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
        if cfg("compareSounds") then
            playLoss()
        end
        print(("HelloForever: %s má %d, ty %d. Prehral si."):format(higherBy, higherValue, mine.value))
    elseif lowerBy and not mine.won then
        mine.won = true
        if cfg("compareSounds") then
            playRandom("win")
        end
        print(("HelloForever: %s má %d, ty %d. Vyhral si."):format(lowerBy, lowerValue, mine.value))
    end
end

local function recordMyRoll(kind, value)
    -- Pri 1/7/9 hrá špeciálny zvuk hneď; lost = true, aby neskôr nezaznel aj win/loss zvuk.
    myRolls[kind] = { value = value, time = GetTime(), lost = isSpecialRoll(value) }
    if isSpecialRoll(value) then
        playSpecialRoll(value)
    end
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
-- Kto má addon, hneď po prijatí výzvy pošle "ack:<kind>". Čaká sa len na nich,
-- hráči bez addonu sa ignorujú.
local challengeTime = 17 -- okno má 15 s, rezerva na doručenie
local ackTime = 3        -- za ako dlho musia prísť potvrdenia od hráčov s addonom
local sessions = {}      -- kind -> { channel, myValue, acked, ackDone, answers, from }
local myAnswers = {}     -- kind -> { value, time }: moja odpoveď čaká na vyhlásenie

-- "Efe Imperial-Realm" -> "Efe"
local function shortName(sender)
    local name = strsplit("-", sender)
    return name and name:match("^%S+") or sender
end

local function playResultSound(myValue, values)
    if isSpecialRoll(myValue) then
        playSpecialRoll(myValue)
        return
    end
    if not cfg("compareSounds") then
        return
    end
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
        playLoss()
    elseif lower then
        playRandom("win")
    end
end

local checkSession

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

-- Hotovo, keď uplynulo okno na potvrdenia a odpovedali všetci, čo potvrdili.
checkSession = function(kind)
    local session = sessions[kind]
    if not session or not session.ackDone then
        return
    end
    for sender in pairs(session.acked) do
        if not session.from[sender] then
            return
        end
    end
    finishSession(kind)
end

local function startSession(kind, channel)
    local _, value = challenges[kind].roll()
    local session = {
        channel = channel,
        myValue = value,
        acked = {},
        ackDone = false,
        answers = { { name = UnitName("player"), value = value } },
        from = {},
    }
    sessions[kind] = session
    C_Timer.After(ackTime, function()
        if sessions[kind] == session then
            session.ackDone = true
            checkSession(kind)
        end
    end)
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
    session.acked[sender] = true
    session.answers[#session.answers + 1] = { name = shortName(sender), value = value }
    checkSession(kind)
end

local function recordAck(kind, sender)
    local session = sessions[kind]
    if session and not session.from[sender] then
        session.acked[sender] = true
    end
end

StaticPopupDialogs[challengePopup] = {
    -- Bez diakritiky: predvolené písmo okien nemá č, ď, ĺ, ľ, ň, ŕ, ť (zobrazí štvorčeky).
    text = "%s ta vyzyva na %s. Prijimas?",
    button1 = YES,
    button2 = NO,
    timeout = 15,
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
        if popup and not preview then
            C_ChatInfo.SendAddonMessage(challengePrefix, "ack:" .. kind, channel)
        end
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
    if message:match("^lte?:") then
        return -- loot tabuľka, spracúva ju lootNet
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
    -- Potvrdenie, že spoluhráč má addon a výzva sa mu zobrazila.
    local ackKind = message:match("^ack:(%a+)$")
    if ackKind then
        if challenges[ackKind] and not isSelf(sender) and inGroupChannel(channel) then
            recordAck(ackKind, sender)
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

-- Roll o item: keď si hodil Need, Greed alebo Transmog a drop má víťaza, vždy
-- sa prehrá win alebo loss zvuk. Pass a drop bez tvojho rollu nerobia nič.
-- Výsledky berie z histórie lootu, takže ostatní addon mať nemusia.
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

local function lootSound(setName, soundOn)
    if not soundOn then
        return " (bez zvuku)"
    elseif setName == "loss" then
        playLoss()
    else
        playRandom(setName)
    end
    return ""
end

-- Loot tabuľka: kto koľkokrát dal Need/Greed/Transmog/Pass a koľko vyhral za dungeon.
-- Údaje berie z histórie lootu (vidí rolly všetkých), takže ich má každý s addonom.
-- Po porazení posledného bossa (a dorollovaní jeho lootu) sa okno ukáže samo;
-- záloha je odchod z dungeonu. Leader potom pošle svoju tabuľku ostatným s addonom.
local loot
local lootFrame
local showLoot

local function newLootSession(name, instanceID)
    -- Predošlý run s lootom sa odloží ako "posledný dungeon run".
    if loot and loot.drops > 0 then
        HelloForeverLastRun = loot
    end
    loot ={ dungeon = name or "?", instanceID = instanceID, players = {}, drops = 0 }
    HelloForeverLoot = loot
end

local function stripRealm(name)
    return (strsplit("-", name))
end

local function lootPlayer(data, name, class)
    local p = data.players[name]
    if not p then
        p = { name = name, wins = 0, need = 0, greed = 0, transmog = 0, pass = 0, items = {} }
        data.players[name] = p
    end
    p.class = p.class or class
    return p
end

local function recordLootDrop(drop)
    if not loot then
        local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
        newLootSession(name, instanceID)
    end
    loot.drops = loot.drops + 1
    local item = plain(drop.itemHyperlink, "string") or "item"
    local winnerCredited = false
    for _, info in ipairs(type(drop.rollInfos) == "table" and drop.rollInfos or {}) do
        local name = type(info) == "table" and plain(info.playerName, "string")
        if name then
            local p = lootPlayer(loot, stripRealm(name), plain(info.playerClass, "string"))
            local state = plain(info.state, "number")
            if state == rollStates.NeedMainSpec or state == rollStates.NeedOffSpec then
                p.need = p.need + 1
            elseif state == rollStates.Greed then
                p.greed = p.greed + 1
            elseif state == rollStates.Transmog then
                p.transmog = p.transmog + 1
            elseif state == rollStates.Pass then
                p.pass = p.pass + 1
            end
            local roll = plain(info.roll, "number")
            if roll and isRoll(state) then
                p.best = math.max(p.best or roll, roll)
                p.worst = math.min(p.worst or roll, roll)
            end
            if plain(info.isWinner, "boolean") then
                p.wins = p.wins + 1
                p.items[#p.items + 1] = item
                winnerCredited = true
            end
        end
    end
    local winnerName = type(drop.winner) == "table" and plain(drop.winner.playerName, "string")
    if winnerName and not winnerCredited then
        local p = lootPlayer(loot, stripRealm(winnerName), plain(drop.winner.playerClass, "string"))
        p.wins = p.wins + 1
        p.items[#p.items + 1] = item
    end
    if lootFrame and lootFrame:IsShown() and lootFrame.data == loot then
        showLoot(loot)
    end
end

local function sortedPlayers(data)
    local list = {}
    for _, p in pairs(data.players) do
        list[#list + 1] = p
    end
    table.sort(list, function(a, b)
        if a.wins ~= b.wins then
            return a.wins > b.wins
        end
        local ar, br = a.need + a.greed + a.transmog, b.need + b.greed + b.transmog
        if ar ~= br then
            return ar > br
        end
        return a.name < b.name
    end)
    return list
end

local function classColor(class)
    local color = class and RAID_CLASS_COLORS and RAID_CLASS_COLORS[class]
    return color and color.colorStr or "ffffffff"
end

local function colored(p)
    return "|c" .. classColor(p.class) .. p.name .. "|r"
end

-- Vtipné tituly: kto má v danej kategórii najviac (pri remíze prvý podľa poradia).
local function lootTitles(data)
    local list = sortedPlayers(data)
    local function top(field, lowest)
        local best
        for _, p in ipairs(list) do
            local v = p[field]
            if v and (lowest or v > 0) and (not best or (lowest and v < best[field]) or (not lowest and v > best[field])) then
                best = p
            end
        end
        return best
    end
    local titles = {}
    local function add(label, p, value)
        if p then
            titles[#titles + 1] = { label = label, player = p, value = value }
        end
    end
    local goblin, king, lucky, unlucky = top("need"), top("pass"), top("best"), top("worst", true)
    add("Need goblin", goblin, goblin and goblin.need .. "x Need")
    add("Pass kráľ", king, king and king.pass .. "x Pass")
    add("Šťastlivec", lucky, lucky and "hodil " .. lucky.best)
    add("Smoliar", unlucky, unlucky and "hodil " .. unlucky.worst)
    return titles
end

local lootColumns = {
    { key = "name", title = "Hráč", width = 140, justify = "LEFT" },
    { key = "wins", title = "Výhry", width = 52 },
    { key = "need", title = "Need", width = 52 },
    { key = "greed", title = "Greed", width = 52 },
    { key = "transmog", title = "Transmog", width = 70 },
    { key = "pass", title = "Pass", width = 52 },
    { key = "best", title = "Najvyšší", width = 66 },
}
local lootRowHeight = 22

local function sendLootToChat(data)
    local channel = partyChannel()
    if not channel then
        print("HelloForever: do chatu sa dá poslať iba v party.")
        return
    end
    C_ChatInfo.SendChatMessage("Loot za " .. data.dungeon .. " (" .. data.drops .. " itemov):", channel)
    for _, p in ipairs(sortedPlayers(data)) do
        C_ChatInfo.SendChatMessage(("%s: %dx výhra | %dx Need, %dx Greed, %dx Transmog, %dx Pass"):format(
            p.name, p.wins, p.need, p.greed, p.transmog, p.pass), channel)
    end
end

local function createLootRow(parent, index)
    local row = CreateFrame("Button", nil, parent)
    row:SetHeight(lootRowHeight)
    row:SetPoint("TOPLEFT", 0, -(index - 1) * lootRowHeight)
    row:SetPoint("RIGHT")
    if index % 2 == 0 then
        local bg = row:CreateTexture(nil, "BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(1, 1, 1, 0.05)
    end
    row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")
    row.cells = {}
    local x = 6
    for i, column in ipairs(lootColumns) do
        local cell = row:CreateFontString(nil, "OVERLAY", i == 1 and "GameFontNormal" or "GameFontHighlight")
        cell:SetPoint("LEFT", x, 0)
        cell:SetWidth(column.width)
        cell:SetJustifyH(column.justify or "CENTER")
        cell:SetWordWrap(false)
        row.cells[column.key] = cell
        x = x + column.width
    end
    row:SetScript("OnEnter", function(self)
        local p = self.player
        if not p then
            return
        end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(colored(p))
        if #p.items == 0 then
            GameTooltip:AddLine(p.wins > 0 and "Zoznam itemov neprišiel." or "Nič nevyhral.", 0.7, 0.7, 0.7)
        else
            for _, item in ipairs(p.items) do
                GameTooltip:AddLine(item)
            end
        end
        if p.worst then
            GameTooltip:AddLine(("Rolly: najvyšší %d, najnižší %d"):format(p.best, p.worst), 0.7, 0.7, 0.7)
        end
        GameTooltip:Show()
    end)
    row:SetScript("OnLeave", GameTooltip_Hide)
    return row
end

local function createLootFrame()
    local f = CreateFrame("Frame", "HelloForeverLootFrame", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(520, 360)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    tinsert(UISpecialFrames, "HelloForeverLootFrame")

    f.titleText = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.titleText:SetPoint("TOP", 0, -5)

    local x = 18
    for i, column in ipairs(lootColumns) do
        local header = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
        header:SetPoint("TOPLEFT", x, -34)
        header:SetWidth(column.width)
        header:SetJustifyH(column.justify or "CENTER")
        header:SetText(column.title)
        header:SetTextColor(1, 0.82, 0)
        x = x + column.width
    end
    local line = f:CreateTexture(nil, "ARTWORK")
    line:SetColorTexture(1, 0.82, 0, 0.4)
    line:SetHeight(1)
    line:SetPoint("TOPLEFT", 14, -50)
    line:SetPoint("TOPRIGHT", -14, -50)

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 12, -54)
    scroll:SetPoint("BOTTOMRIGHT", -32, 96)
    local content = CreateFrame("Frame", nil, scroll)
    content:SetSize(476, 1)
    scroll:SetScrollChild(content)
    f.content = content
    f.rows = {}

    f.titles = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    f.titles:SetPoint("BOTTOMLEFT", 18, 44)
    f.titles:SetPoint("RIGHT", -18, 0)
    f.titles:SetJustifyH("LEFT")
    f.titles:SetSpacing(3)

    f.source = f:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    f.source:SetPoint("BOTTOMLEFT", 18, 18)

    local button = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    button:SetSize(140, 24)
    button:SetPoint("BOTTOMRIGHT", -14, 12)
    button:SetText("Poslať do party")
    button:SetScript("OnClick", function()
        sendLootToChat(f.data)
    end)
    return f
end

showLoot = function(data, source)
    lootFrame = lootFrame or createLootFrame()
    lootFrame.data = data
    lootFrame.titleText:SetText("Loot za " .. data.dungeon)
    local list = sortedPlayers(data)
    for i, p in ipairs(list) do
        local row = lootFrame.rows[i] or createLootRow(lootFrame.content, i)
        lootFrame.rows[i] = row
        row.player = p
        row.cells.name:SetText((i == 1 and p.wins > 0 and "|TInterface\\GroupFrame\\UI-Group-LeaderIcon:12|t " or "")
            .. colored(p))
        row.cells.wins:SetText(p.wins > 0 and "|cff33ff99" .. p.wins .. "|r" or "|cff8080800|r")
        for _, key in ipairs({ "need", "greed", "transmog", "pass" }) do
            row.cells[key]:SetText(p[key] > 0 and p[key] or "|cff808080–|r")
        end
        row.cells.best:SetText(p.best or "|cff808080–|r")
        row:Show()
    end
    for i = #list + 1, #lootFrame.rows do
        lootFrame.rows[i]:Hide()
    end
    lootFrame.content:SetHeight(math.max(1, #list * lootRowHeight))

    local lines = {}
    for _, title in ipairs(lootTitles(data)) do
        lines[#lines + 1] = ("|cffffd100%s:|r %s |cffa0a0a0(%s)|r"):format(title.label, colored(title.player), title.value)
    end
    if #list == 0 then
        lines[1] = "|cffa0a0a0Zatiaľ sa o nič nerollovalo.|r"
    end
    local half = math.ceil(#lines / 2)
    local first, second = {}, {}
    for i, text in ipairs(lines) do
        if i <= half then first[#first + 1] = text else second[#second + 1] = text end
    end
    lootFrame.titles:SetText(table.concat(first, "     ") .. "\n" .. table.concat(second, "     "))
    lootFrame.source:SetText((source and "Výsledky od " .. source .. " · " or "") .. data.drops .. " itemov")
    lootFrame:Show()
end

-- Rozosielanie: "lt:meno;class;výhry;need;greed;transmog;pass;najvyšší;najnižší" pre každého
-- hráča a na koniec "lte:počet_itemov;dungeon". Kto má menej údajov, prevezme leaderove.
local function broadcastLoot()
    local channel = partyChannel()
    if not channel or not loot or loot.drops == 0 then
        return
    end
    for _, p in ipairs(sortedPlayers(loot)) do
        C_ChatInfo.SendAddonMessage(challengePrefix, "lt:" .. table.concat({ p.name, p.class or "", p.wins, p.need,
            p.greed, p.transmog, p.pass, p.best or "", p.worst or "" }, ";"), channel)
    end
    C_ChatInfo.SendAddonMessage(challengePrefix, "lte:" .. loot.drops .. ";" .. loot.dungeon, channel)
end

local incomingLoot = {}
local lootNet = CreateFrame("Frame")
if registered then
    lootNet:RegisterEvent("CHAT_MSG_ADDON")
end
lootNet:SetScript("OnEvent", function(_, _, prefix, message, channel, sender)
    if issecretvalue(prefix) or prefix ~= challengePrefix or issecretvalue(message) or issecretvalue(sender)
        or issecretvalue(channel) or isSelf(sender) or not inGroupChannel(channel) then
        return
    end
    local row = message:match("^lt:(.+)$")
    if row then
        local f = { strsplit(";", row) }
        local data = incomingLoot[sender] or { players = {} }
        incomingLoot[sender] = data
        local p = lootPlayer(data, f[1], f[2] ~= "" and f[2] or nil)
        p.wins, p.need, p.greed = tonumber(f[3]) or 0, tonumber(f[4]) or 0, tonumber(f[5]) or 0
        p.transmog, p.pass = tonumber(f[6]) or 0, tonumber(f[7]) or 0
        p.best, p.worst = tonumber(f[8]), tonumber(f[9])
        return
    end
    local drops, dungeon = message:match("^lte:(%d+);(.*)$")
    if drops then
        local data = incomingLoot[sender]
        incomingLoot[sender] = nil
        if data then
            data.drops, data.dungeon = tonumber(drops), dungeon
            if not loot or loot.drops < data.drops then
                showLoot(data, stripRealm(sender))
            end
        end
    end
end)

-- Koniec dungeonu. Posledný boss sa zisťuje z Encounter Journalu; po jeho porazení
-- sa čaká, kým sa dorolluje jeho loot (max 2 min), potom sa okno ukáže.
local function lastBossID()
    if not (EJ_GetInstanceForMap and EJ_SelectInstance and EJ_GetEncounterInfoByIndex and C_Map) then
        return
    end
    local ok, map = pcall(C_Map.GetBestMapForUnit, "player")
    local instance = ok and map and EJ_GetInstanceForMap(map)
    if not instance or instance == 0 then
        return
    end
    EJ_SelectInstance(instance)
    local last, i = nil, 1
    while true do
        local name, _, _, _, _, _, encounterID = EJ_GetEncounterInfoByIndex(i, instance)
        if not name then
            break
        end
        last, i = encounterID, i + 1
    end
    return last
end

local function finishLoot()
    if not loot or loot.finished then
        return
    end
    loot.finished = true
    if loot.drops > 0 then
        showLoot(loot)
        if UnitIsGroupLeader("player") then
            broadcastLoot()
        end
    end
end

local function bossLootResolved(encounterID)
    if not (C_LootHistory and C_LootHistory.GetSortedDropsForEncounter) then
        return true
    end
    local ok, drops = pcall(C_LootHistory.GetSortedDropsForEncounter, encounterID)
    if not ok or type(drops) ~= "table" then
        return true
    end
    for _, drop in ipairs(drops) do
        if type(drop) == "table" and type(drop.winner) ~= "table" and not plain(drop.allPassed, "boolean") then
            return false
        end
    end
    return #drops > 0
end

local function waitForBossLoot(encounterID)
    local started = GetTime()
    local ticker
    ticker = C_Timer.NewTicker(2, function()
        local waited = GetTime() - started
        if bossLootResolved(encounterID) and waited >= 6 or waited >= 120 then
            ticker:Cancel()
            finishLoot()
        end
    end)
end

local lootTracker = CreateFrame("Frame")
lootTracker:RegisterEvent("ADDON_LOADED")
lootTracker:RegisterEvent("PLAYER_ENTERING_WORLD")
lootTracker:RegisterEvent("ENCOUNTER_END")
lootTracker:SetScript("OnEvent", function(_, event, arg1, _, _, _, success)
    if event == "ADDON_LOADED" then
        if arg1 == "HelloForever" and type(HelloForeverLoot) == "table" and type(HelloForeverLoot.players) == "table" then
            loot = HelloForeverLoot
        end
    elseif event == "ENCOUNTER_END" then
        local encounterID = plain(arg1, "number")
        if encounterID and plain(success, "number") == 1 and encounterID == lastBossID() then
            waitForBossLoot(encounterID)
        end
    else
        local name, instanceType, _, _, _, _, _, instanceID = GetInstanceInfo()
        if instanceType == "party" or instanceType == "raid" then
            if not loot or loot.finished or loot.instanceID ~= instanceID then
                newLootSession(name, instanceID)
            end
        elseif loot and loot.instanceID and not UnitIsDeadOrGhost("player") then
            -- Záloha, keď sa posledný boss nerozpoznal; po smrti (duch vonku) sa nekončí.
            finishLoot()
        end
    end
end)

local function lootCommand(args)
    local sub = (args or ""):lower():match("^%s*(%S*)")
    if sub == "test" then
        local data = { dungeon = "Deadmines (ukážka)", players = {}, drops = 9 }
        local fake = {
            { "Thorgrim", "WARRIOR", 3, 4, 2, 0, 1, 97, 12, { "|cff0070dd[Smelting Pants]|r", "|cff0070dd[Cruel Barb]|r",
                "|cff1eff00[Lavishly Jeweled Ring]|r" } },
            { "Lunaria", "MAGE", 2, 1, 5, 1, 0, 88, 3, { "|cffa335ee[Cape of the Brotherhood]|r", "|cff1eff00[Silver-thread Cloak]|r" } },
            { "Shadowkiss", "ROGUE", 2, 3, 1, 0, 3, 76, 21, { "|cff0070dd[Blackened Defias Belt]|r", "|cff1eff00[Thief's Blade]|r" } },
            { "Bramblehoof", "DRUID", 1, 0, 2, 3, 2, 64, 1, { "|cff1eff00[Emberstone Staff]|r" } },
            { "Holymolly", "PRIEST", 0, 0, 0, 0, 9, nil, nil, {} },
            { "Sharpshot", "HUNTER", 1, 2, 2, 0, 4, 91, 30, { "|cff0070dd[Gold-flecked Gloves]|r" } },
        }
        for _, f in ipairs(fake) do
            local p = lootPlayer(data, f[1], f[2])
            p.wins, p.need, p.greed, p.transmog, p.pass, p.best, p.worst, p.items =
                f[3], f[4], f[5], f[6], f[7], f[8], f[9], f[10]
        end
        showLoot(data, "ukážka")
    elseif sub == "reset" then
        local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
        newLootSession(name, instanceID)
        print("HelloForever: loot tabuľka vynulovaná.")
        if lootFrame and lootFrame:IsShown() then
            showLoot(loot)
        end
    elseif sub == "party" then
        if loot then sendLootToChat(loot) else print("HelloForever: zatiaľ žiadny loot.") end
    else
        if not loot then
            local name, _, _, _, _, _, _, instanceID = GetInstanceInfo()
            newLootSession(name, instanceID)
        end
        showLoot(loot)
    end
end

-- Posledný dokončený dungeon run; keď ešte nie je, aktuálny run (ak má loot).
local function showLastRun()
    local data
    if loot and loot.finished and loot.drops > 0 then
        data = loot
    elseif type(HelloForeverLastRun) == "table" and type(HelloForeverLastRun.players) == "table" then
        data = HelloForeverLastRun
    elseif loot and loot.drops > 0 then
        data = loot
    end
    if data then
        showLoot(data)
    else
        print("HelloForever: zatiaľ nie je uložený žiadny dungeon run.")
    end
end

-- Panel nastavení v Esc → Options → AddOns. Vlastné prvky (nie Settings šablóny),
-- aby to fungovalo aj na Classic klientoch.
local settingsCategory
local settingsPanel
-- Rovnaká ikona ako v .toc (## IconTexture), zobrazí sa aj v zozname addonov.
local addonIcon = "Interface\\Icons\\INV_Misc_Drum_01"

local function createCheckbox(parent, anchor, key, label, tooltip)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 0, -8)
    local text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", check, "RIGHT", 4, 1)
    text:SetText(label)
    check.refresh = function()
        check:SetChecked(cfg(key))
    end
    check:SetScript("OnClick", function(self)
        setCfg(key, self:GetChecked() and true or false)
        parent.refreshAll()
    end)
    check:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(label)
        GameTooltip:AddLine(tooltip, 1, 1, 1, true)
        GameTooltip:Show()
    end)
    check:SetScript("OnLeave", GameTooltip_Hide)
    return check
end

local function createSlider(parent, anchor, key, label, minValue, maxValue, step, format, enabledIf)
    local holder = CreateFrame("Frame", nil, parent)
    holder:SetSize(320, 44)
    holder:SetPoint("TOPLEFT", anchor, "BOTTOMLEFT", 4, -12)
    local title = holder:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    title:SetPoint("TOPLEFT")
    local slider = CreateFrame("Slider", nil, holder)
    slider:SetOrientation("HORIZONTAL")
    slider:SetSize(260, 16)
    slider:SetPoint("TOPLEFT", 0, -20)
    slider:SetMinMaxValues(minValue, maxValue)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    slider:EnableMouseWheel(true)
    local track = slider:CreateTexture(nil, "BACKGROUND")
    track:SetColorTexture(0, 0, 0, 0.6)
    track:SetPoint("LEFT")
    track:SetPoint("RIGHT")
    track:SetHeight(6)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    local low = holder:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    low:SetPoint("TOPLEFT", slider, "BOTTOMLEFT", 0, -1)
    low:SetText(format(minValue))
    local high = holder:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    high:SetPoint("TOPRIGHT", slider, "BOTTOMRIGHT", 0, -1)
    high:SetText(format(maxValue))

    local function updateTitle(value)
        title:SetText(label .. ": |cffffffff" .. format(value) .. "|r")
    end
    slider:SetScript("OnValueChanged", function(_, value)
        value = math.floor(value / step + 0.5) * step
        updateTitle(value)
        if holder.ready then
            setCfg(key, value)
        end
    end)
    slider:SetScript("OnMouseWheel", function(self, delta)
        self:SetValue(self:GetValue() + delta * step)
    end)
    holder.refresh = function()
        holder.ready = false
        slider:SetValue(cfg(key))
        updateTitle(cfg(key))
        holder.ready = true
        local enabled = not enabledIf or enabledIf()
        slider:EnableMouse(enabled)
        slider:EnableMouseWheel(enabled)
        holder:SetAlpha(enabled and 1 or 0.4)
    end
    return holder
end

local function createSettingsPanel()
    local panel = CreateFrame("Frame")
    panel.name = "Hello Forever"
    local widgets = {}
    panel.refreshAll = function()
        for _, widget in ipairs(widgets) do
            widget.refresh()
        end
    end
    local function add(widget)
        widgets[#widgets + 1] = widget
        return widget
    end
    local function percent(v) return math.floor(v + 0.5) .. " %" end

    local icon = panel:CreateTexture(nil, "ARTWORK")
    icon:SetSize(28, 28)
    icon:SetPoint("TOPLEFT", 16, -12)
    icon:SetTexture(addonIcon)
    local header = panel:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    header:SetPoint("LEFT", icon, "RIGHT", 8, 0)
    header:SetText("Hello Forever")

    local always = add(createCheckbox(panel, header, "alwaysItemSound", "Vždy prehrať zvuk po rolle o item",
        "Po Need/Greed/Transmog vždy zaznie win/loss zvuk. Keď je vypnuté, zaznie len so šancou nižšie."))
    always:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", -2, -12)
    local itemChance = add(createSlider(panel, always, "itemSoundChance", "Šanca na zvuk po rolle o item",
        0, 100, 5, percent, function() return not cfg("alwaysItemSound") end))
    local roll1 = add(createSlider(panel, itemChance, "roll1Chance", "Šanca na roll1 zvuk pri prehre",
        0, 100, 5, percent))
    roll1:SetPoint("TOPLEFT", itemChance, "BOTTOMLEFT", 0, -16)
    local weight = add(createSlider(panel, roll1, "weightStrength", "Uprednostniť menej prehrané zvuky",
        0, 3, 0.5, function(v) return v == 0 and "vyp." or ("%.1fx"):format(v) end))
    weight:SetPoint("TOPLEFT", roll1, "BOTTOMLEFT", 0, -16)
    local compare = add(createCheckbox(panel, weight, "compareSounds", "Zvuky pri /iq, /cicina a výzvach",
        "Win/loss zvuk, keď niekto v party hodí viac alebo menej ako ty."))
    compare:SetPoint("TOPLEFT", weight, "BOTTOMLEFT", -6, -16)
    local special = add(createCheckbox(panel, compare, "specialSounds", "Špeciálne zvuky pri 1, 7 a 9",
        "Keď ti padne 1, 7 alebo 9, zaznie špeciálny zvuk namiesto win/loss."))

    local lastRun = CreateFrame("Button", nil, panel, "UIPanelButtonTemplate")
    lastRun:SetSize(220, 26)
    lastRun:SetPoint("TOPLEFT", special, "BOTTOMLEFT", 4, -20)
    lastRun:SetText("Zobraziť posledný dungeon run")
    lastRun:SetScript("OnClick", function()
        showLastRun()
        -- Okno nastavení by loot okno zakrylo, tak ho zavrieme.
        if SettingsPanel and SettingsPanel:IsShown() then
            HideUIPanel(SettingsPanel)
        elseif InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then
            HideUIPanel(InterfaceOptionsFrame)
        end
    end)

    -- Panel bez rodiča je od vytvorenia "zobrazený", takže prvé OnShow nepríde.
    -- Hodnoty preto nastavíme hneď a OnShow ich obnoví pri ďalších otvoreniach.
    panel:Hide()
    panel:SetScript("OnShow", panel.refreshAll)
    panel.refreshAll()
    return panel
end

local function registerSettings()
    settingsPanel = createSettingsPanel()
    if Settings and Settings.RegisterCanvasLayoutCategory then
        settingsCategory = Settings.RegisterCanvasLayoutCategory(settingsPanel, settingsPanel.name)
        Settings.RegisterAddOnCategory(settingsCategory)
    elseif InterfaceOptions_AddCategory then
        InterfaceOptions_AddCategory(settingsPanel)
    end
end

local function openSettings()
    if settingsCategory and Settings.OpenToCategory then
        Settings.OpenToCategory(settingsCategory:GetID())
    elseif InterfaceOptionsFrame_OpenToCategory then
        -- Starší klient: treba volať dvakrát, inak sa niekedy otvorí len hlavná stránka.
        InterfaceOptionsFrame_OpenToCategory(settingsPanel)
        InterfaceOptionsFrame_OpenToCategory(settingsPanel)
    end
end

local settingsLoader = CreateFrame("Frame")
settingsLoader:RegisterEvent("ADDON_LOADED")
settingsLoader:SetScript("OnEvent", function(self, _, name)
    if name == "HelloForever" then
        self:UnregisterEvent("ADDON_LOADED")
        HelloForeverDB = type(HelloForeverDB) == "table" and HelloForeverDB or {}
        registerSettings()
    end
end)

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
    if not ok or type(drop) ~= "table" then
        return
    end
    local allPassed = plain(drop.allPassed, "boolean")
    if type(drop.winner) ~= "table" and not allPassed then
        return
    end
    finishedDrops[key] = true
    recordLootDrop(drop)
    if allPassed then
        return
    end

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
    -- Nastavenie: vždy zvuk, alebo len s danou šancou.
    local soundOn = cfg("alwaysItemSound") or math.random() * 100 < cfg("itemSoundChance")

    -- Výhra má prednosť: Need 1 proti samým Greedom je stále výhra, hrá win zvuk.
    if iWon then
        lastLoot = ("%s: vyhral si, %s %s"):format(item, rollType, tostring(myRoll or "?"))
            .. lootSound("win", soundOn)
        return
    end

    if isSpecialRoll(myRoll) then
        if soundOn then
            playSpecialRoll(myRoll)
        end
        lastLoot = ("%s: hodil si %s %d"):format(item, rollType, myRoll)
        return
    end

    local winner = plain(drop.winner.playerName, "string") or "niekto"
    local winnerRoll = plain(drop.winner.roll, "number")
    lastLoot = ("%s: vyhral %s (%s), ty %s %s"):format(item, winner, tostring(winnerRoll or "?"),
        rollType, tostring(myRoll or "?")) .. lootSound("loss", soundOn)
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
            .. ". Hodil si tiež, výsledky všetkých prídu do party naraz (najneskôr o 15 s).")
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
    local _, index = pickRandom("melisko")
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
    "|cff33ff99HelloForever 0.9.1|r - príkazy:",
    "|cffffd100/iq|r - vyžrebuje IQ 1-200 a pošle ho do kanála z chatového riadku (pod 50 pridá hlášku).",
    "|cffffd100/cicina|r - vyžrebuje 1-30 cm a pošle do kanála z chatového riadku (pod 5 pridá hlášku).",
    "|cffffd100/iq ask|r, |cffffd100/cicina ask|r - vyzve ostatných v party s addonom (okno Áno/Nie)."
        .. " Hádžeš aj ty, výsledky všetkých aj s víťazom prídu do party chatu naraz.",
    "|cffffd100/iq test|r, |cffffd100/cicina test|r - lokálne ukáže okno výzvy, nič neposiela.",
    "|cffffd100/melisko|r - náhodný melisko zvuk, počuje ho aj party.",
    "|cffffd100/hf rnd|r - náhodný zvuk zo všetkých zvukov, počuje ho aj party.",
    "|cffffd100/hf loot|r - okno s loot tabuľkou dungeonu (kto koľko Need/Greed/Pass a výhier).",
    "|cffffd100/hf loot test|r - ukážka okna s vymyslenými hráčmi; |cffffd100/hf loot party|r pošle tabuľku do chatu,"
        .. " |cffffd100/hf loot reset|r ju vynuluje.",
    "|cffffd100/hf last|r - loot tabuľka posledného dungeon runu.",
    "|cffffd100/hf config|r - nastavenia (aj v Esc → Options → AddOns → Hello Forever).",
    "|cffffd100/hf help|r - tento zoznam.",
    "|cffffd100/hfdebug|r - stav addonu; |cffffd100/hfdebug sounds|r skontroluje zvukové súbory,"
        .. " |cffffd100/hfdebug sound win||loss||melisko||roll1||roll7||roll9|r prehrá ukážku len tebe.",
    "Automaticky: keď v party do minúty niekto hodí /iq alebo /cicina viac/menej ako ty, zaznie loss/win zvuk."
        .. " Pri rolle o item (Need/Greed/Transmog) podľa nastavení (predvolene vždy).",
    "Keď ti padne 1, 7 alebo 9 (/iq, /cicina, výzva aj roll o item), zaznie ti špeciálny zvuk.",
}

SLASH_HELLOFOREVERHF1 = "/hf"
SlashCmdList["HELLOFOREVERHF"] = function(args)
    local command = (args or ""):lower():match("^%s*(%S*)")
    if command == "rnd" then
        randomSound()
    elseif command == "loot" then
        lootCommand((args or ""):match("^%s*%S+%s*(.*)$"))
    elseif command == "last" then
        showLastRun()
    elseif command == "config" then
        openSettings()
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
    print("HelloForever 0.9.1 | registrácia: " .. tostring(registered)
        .. " | skupina: " .. (partyChannel() or "žiadna") .. " | prijatá výzva: " .. lastReceived
        .. " | posledný cudzí výsledok: " .. lastRoll .. " | posledný roll o item: " .. lastLoot)
end

SLASH_HFMEME1 = "/hfmeme"
SlashCmdList.HFMEME = function(args)
    args = strtrim(args or "")
    if args == "" then
        showMeme("plankton", 182, 300)
    else
        showMeme(args)
    end
end
