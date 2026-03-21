local QBCore = exports['qb-core']:GetCoreObject()

--[[
    QBCore Item Tester
    Author: Gunborg
    Assisted by: ChatGPT

    Commands:
      /testitemsim
      /giveitempage <page> [amount]
      /giveitemlist item1:qty,item2:qty

    txAdmin console:
      testitemsim
      giveitempage <playerId> <page> [amount]
      giveitemlist <playerId> item1:qty,item2:qty

    Purpose:
      - Validate QBCore.Shared.Items without filling inventory
      - Detect missing required fields and bad item data
      - Warn for missing inventory images
      - Spawn items in safe batches for testing
]]

local INVENTORY_IMAGE_RESOURCE = 'qb-inventory'

local REQUIRED_FIELDS = {
    'name',
    'label',
    'weight',
    'type',
    'image',
    'unique',
    'useable',
    'shouldClose',
    'description'
}

local function notify(src, msg, msgType)
    msgType = msgType or 'primary'
    if src ~= 0 then
        TriggerClientEvent('QBCore:Notify', src, msg, msgType)
    end
    print(msg)
end

local function clamp(num, min, max)
    num = tonumber(num) or min
    if num < min then return min end
    if num > max then return max end
    return num
end

local function getSortedItemNames()
    local names = {}
    for itemName, _ in pairs(QBCore.Shared.Items or {}) do
        names[#names + 1] = itemName
    end
    table.sort(names)
    return names
end

local function imageExists(imageName)
    if not imageName or imageName == '' then
        return false, nil
    end

    local pathsToTry = {
        'html/images/' .. imageName,
        'html/img/' .. imageName,
        'images/' .. imageName,
        'img/' .. imageName,
    }

    for _, path in ipairs(pathsToTry) do
        local data = LoadResourceFile(INVENTORY_IMAGE_RESOURCE, path)
        if data then
            return true, path
        end
    end

    return false, nil
end

local function validateItem(itemKey, itemData)
    local errors = {}
    local warnings = {}

    if type(itemData) ~= 'table' then
        errors[#errors + 1] = 'definition is not a table'
        return false, errors, warnings
    end

    for _, field in ipairs(REQUIRED_FIELDS) do
        if itemData[field] == nil then
            errors[#errors + 1] = ('missing field "%s"'):format(field)
        end
    end

    if itemData.name and itemData.name ~= itemKey then
        errors[#errors + 1] = ('name mismatch: key="%s", name="%s"'):format(itemKey, tostring(itemData.name))
    end

    if itemData.label ~= nil and type(itemData.label) ~= 'string' then
        errors[#errors + 1] = 'label is not a string'
    end

    if itemData.weight ~= nil and type(itemData.weight) ~= 'number' then
        errors[#errors + 1] = 'weight is not a number'
    end

    if itemData.type ~= nil and type(itemData.type) ~= 'string' then
        errors[#errors + 1] = 'type is not a string'
    end

    if itemData.image ~= nil and type(itemData.image) ~= 'string' then
        errors[#errors + 1] = 'image is not a string'
    end

    if itemData.unique ~= nil and type(itemData.unique) ~= 'boolean' then
        errors[#errors + 1] = 'unique is not a boolean'
    end

    if itemData.useable ~= nil and type(itemData.useable) ~= 'boolean' then
        errors[#errors + 1] = 'useable is not a boolean'
    end

    if itemData.shouldClose ~= nil and type(itemData.shouldClose) ~= 'boolean' then
        errors[#errors + 1] = 'shouldClose is not a boolean'
    end

    if itemData.description ~= nil and type(itemData.description) ~= 'string' then
        errors[#errors + 1] = 'description is not a string'
    end

    if itemData.image and type(itemData.image) == 'string' then
        local exists = imageExists(itemData.image)
        if not exists then
            warnings[#warnings + 1] = ('missing image "%s"'):format(itemData.image)
        end
    end

    return #errors == 0, errors, warnings
end

RegisterCommand('testitemsim', function(source, _args)
    local items = QBCore.Shared.Items or {}
    local total = 0
    local passed = 0
    local failed = 0
    local warned = 0

    print('^3[testitemsim]^7 Starting dry-run validation...')

    for itemKey, itemData in pairs(items) do
        total = total + 1
        local ok, errors, warnings = validateItem(itemKey, itemData)

        if ok then
            passed = passed + 1
        else
            failed = failed + 1
            print(('^1[testitemsim] FAIL:^7 %s'):format(itemKey))
            for _, err in ipairs(errors) do
                print(('    ^1- %s^7'):format(err))
            end
        end

        if #warnings > 0 then
            warned = warned + 1
            print(('^3[testitemsim] WARN:^7 %s'):format(itemKey))
            for _, warn in ipairs(warnings) do
                print(('    ^3- %s^7'):format(warn))
            end
        end
    end

    local summary = ('^2[testitemsim] Complete:^7 Total: %d | Passed: %d | Failed: %d | Warned: %d')
        :format(total, passed, failed, warned)

    print(summary)

    if source ~= 0 then
        notify(
            source,
            ('Dry-run complete. Passed: %d | Failed: %d | Warned: %d'):format(passed, failed, warned),
            failed > 0 and 'error' or 'success'
        )
    end
end, true)

RegisterCommand('giveitempage', function(source, args)
    local targetId, page, amount

    if source == 0 then
        targetId = tonumber(args[1])
        page = tonumber(args[2]) or 1
        amount = clamp(args[3], 1, 100)
    else
        targetId = source
        page = tonumber(args[1]) or 1
        amount = clamp(args[2], 1, 100)
    end

    if not targetId then
        notify(source, '^1Usage:^7 /giveitempage <page> [amount] (in-game) or giveitempage <playerId> <page> [amount] (console)', 'error')
        return
    end

    local Player = QBCore.Functions.GetPlayer(targetId)
    if not Player then
        notify(source, '^1Player not found.^7', 'error')
        return
    end

    local itemNames = getSortedItemNames()
    local perPage = 42
    local totalPages = math.max(1, math.ceil(#itemNames / perPage))

    if page < 1 or page > totalPages then
        notify(source, ('^1Invalid page.^7 Choose 1 to %d'):format(totalPages), 'error')
        return
    end

    local startIndex = ((page - 1) * perPage) + 1
    local endIndex = math.min(startIndex + perPage - 1, #itemNames)

    local success = 0
    local failed = 0

    for i = startIndex, endIndex do
        local itemName = itemNames[i]
        local added = Player.Functions.AddItem(itemName, amount)
        if added then
            success = success + 1
        else
            failed = failed + 1
            print(('^1[giveitempage] FAILED:^7 %s'):format(itemName))
        end
    end

    local msg = ('^2[giveitempage]^7 Player %d | Page %d/%d | Added: %d | Failed: %d | Qty each: %d')
        :format(targetId, page, totalPages, success, failed, amount)

    notify(source, msg, failed > 0 and 'error' or 'success')
end, true)

RegisterCommand('giveitemlist', function(source, args)
    local targetId
    local listArg

    if source == 0 then
        targetId = tonumber(args[1])
        if not targetId then
            print('^1Usage:^7 giveitemlist <playerId> item1:qty,item2:qty,item3:qty')
            return
        end
        listArg = table.concat(args, ' ', 2)
    else
        targetId = source
        listArg = table.concat(args, ' ')
    end

    local Player = QBCore.Functions.GetPlayer(targetId)
    if not Player then
        notify(source, '^1Player not found.^7', 'error')
        return
    end

    if not listArg or listArg == '' then
        notify(source, '^1Usage:^7 /giveitemlist item1:qty,item2:qty,item3:qty', 'error')
        return
    end

    local entries = {}
    for part in string.gmatch(listArg, '([^,]+)') do
        local itemName, qty = part:match('^%s*([^:]+)%s*:%s*(%d+)%s*$')
        if itemName and qty then
            entries[#entries + 1] = {
                item = itemName,
                qty = clamp(qty, 1, 100)
            }
        end
    end

    if #entries == 0 then
        notify(source, '^1No valid items found.^7 Format: item1:qty,item2:qty', 'error')
        return
    end

    if #entries > 42 then
        notify(source, '^1Too many unique items.^7 Max is 42 per command.', 'error')
        return
    end

    local success = 0
    local failed = 0

    for _, entry in ipairs(entries) do
        if QBCore.Shared.Items[entry.item] then
            local added = Player.Functions.AddItem(entry.item, entry.qty)
            if added then
                success = success + 1
            else
                failed = failed + 1
                print(('^1[giveitemlist] FAILED:^7 %s x%d'):format(entry.item, entry.qty))
            end
        else
            failed = failed + 1
            print(('^1[giveitemlist] INVALID ITEM:^7 %s'):format(entry.item))
        end
    end

    notify(source, ('^2[giveitemlist]^7 Player %d | Added: %d | Failed: %d'):format(targetId, success, failed), failed > 0 and 'error' or 'success')
end, true)
