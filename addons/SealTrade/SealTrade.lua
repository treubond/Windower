_addon.name     = 'SealTrade'
_addon.author   = 'Claude'
_addon.version  = '1.2.0'
_addon.commands = {'sealtrade', 'st'}

-- Trades every seal and crest in your main inventory to Shemo (Port Jeuno)
-- in a single trade, using the TradeNPC addon.
--
--   //st          trade to Shemo, then press Enter once per seal type traded
--                 (at least twice)
--   //st check    show the counts and the command, without trading
--   //st help     show usage

local res = require('resources')

local NPC_NAME       = 'Shemo'
local MAX_SLOTS      = 8   -- TradeNPC's limit for item stacks in one trade
local MAX_DISTANCE   = 6   -- yalms, the same range TradeNPC checks
local INVENTORY_BAG  = 0   -- TradeNPC only trades from the main inventory
local CHAT_COLOR     = 207

-- Automatic Enter settings (times are in seconds)
local ENTER_KEY      = 'enter'
local MIN_PRESSES    = 2    -- even one seal type needs two presses
local RESPONSE_LIMIT = 10   -- how long to wait for the game to react to the trade
local POLL_INTERVAL  = 0.25
local FIRST_DELAY    = 1.5  -- pause before the first Enter
local KEY_HOLD       = 0.1  -- how long the key is held down
local ENTER_DELAY    = 1.0  -- pause between Enter presses
local EVENT_STATUS   = 4    -- player status during an event or NPC message

local busy = false

-- Listed in the order they are counted and traded.
local SEAL_IDS = {
    1126, -- Beastmen's Seal
    1127, -- Kindred's Seal
    2955, -- Kindred's Crest
    2956, -- High Kindred's Crest
    2957, -- Sacred Kindred's Crest
}

local function log(message)
    windower.add_to_chat(CHAT_COLOR, 'SealTrade: ' .. message)
end

-- Returns one entry per inventory stack, plus a total for each item ID.
-- TradeNPC does not combine partial stacks, so each stack must be listed
-- separately. Within each item the largest stacks come first, so TradeNPC
-- cannot use a large stack to fill a smaller request.
local function find_seals()
    local inventory = windower.ffxi.get_items(INVENTORY_BAG)
    local stacks, totals = {}, {}

    if not inventory then
        return stacks, totals
    end

    for _, id in ipairs(SEAL_IDS) do
        local counts = {}
        totals[id] = 0

        for _, slot in ipairs(inventory) do
            -- status 0 = a normal item that is free to trade
            if slot.id == id and slot.status == 0 and slot.count > 0 then
                counts[#counts + 1] = slot.count
                totals[id] = totals[id] + slot.count
            end
        end

        table.sort(counts, function(a, b) return a > b end)

        for _, count in ipairs(counts) do
            stacks[#stacks + 1] = {id = id, count = count}
        end
    end

    return stacks, totals
end

local function build_command(stacks)
    local parts = {'tradenpc'}

    for i = 1, math.min(#stacks, MAX_SLOTS) do
        local stack = stacks[i]
        parts[#parts + 1] = ('%d "%s"'):format(stack.count, res.items[stack.id].en)
    end

    -- An NPC name at the end means you do not have to target Shemo.
    parts[#parts + 1] = ('"%s"'):format(NPC_NAME)

    return table.concat(parts, ' ')
end

local function show_totals(totals)
    for _, id in ipairs(SEAL_IDS) do
        if totals[id] and totals[id] > 0 then
            log(('  %s x%d'):format(res.items[id].en, totals[id]))
        end
    end
end

-- TradeNPC does nothing, without a message, unless you are idle, so check
-- here and say why.
local function ready_to_trade()
    local player = windower.ffxi.get_player()
    if not player or player.status ~= 0 then
        log('You must be idle (not engaged, resting, or in a menu or cutscene).')
        return false
    end

    local npc = windower.ffxi.get_mob_by_name(NPC_NAME)
    -- mob.distance is the squared distance
    if not npc or not npc.valid_target or math.sqrt(npc.distance) >= MAX_DISTANCE then
        log(('%s is not in range. Stand next to him in Port Jeuno (H-8).'):format(NPC_NAME))
        return false
    end

    return true
end

local function count_types(stacks)
    local seen, types = {}, 0

    for i = 1, math.min(#stacks, MAX_SLOTS) do
        if not seen[stacks[i].id] then
            seen[stacks[i].id] = true
            types = types + 1
        end
    end

    return types
end

local function total_quantity(stacks)
    local total = 0

    for _, stack in ipairs(stacks) do
        total = total + stack.count
    end

    return total
end

-- Waits until Shemo's message starts or the seals leave the inventory.
-- Returns false if neither happens, so no keys are pressed after a failed trade.
local function wait_for_trade(quantity_before)
    for _ = 1, math.ceil(RESPONSE_LIMIT / POLL_INTERVAL) do
        coroutine.sleep(POLL_INTERVAL)

        local player = windower.ffxi.get_player()
        if player and player.status == EVENT_STATUS then
            return true
        end

        -- get_items can be unavailable for a moment, such as while zoning
        if windower.ffxi.get_items(INVENTORY_BAG)
                and total_quantity((find_seals())) < quantity_before then
            return true
        end
    end

    return false
end

local function press_enter(times)
    coroutine.sleep(FIRST_DELAY)

    for i = 1, times do
        windower.send_command('setkey ' .. ENTER_KEY .. ' down')
        coroutine.sleep(KEY_HOLD)
        windower.send_command('setkey ' .. ENTER_KEY .. ' up')

        if i < times then
            coroutine.sleep(ENTER_DELAY)
        end
    end
end

local function run(dry_run)
    local stacks, totals = find_seals()

    if #stacks == 0 then
        log('No seals or crests found in your inventory.')
        return
    end

    log('Found in inventory:')
    show_totals(totals)

    local command = build_command(stacks)
    local presses = math.max(MIN_PRESSES, count_types(stacks))
    local left_over = #stacks - MAX_SLOTS

    if dry_run then
        log('Check only, nothing traded. Command: //' .. command)
        log(('//st would then press Enter %d time(s).'):format(presses))
        if left_over > 0 then
            log(('%d stack(s) will not fit in one trade.'):format(left_over))
        end
        return
    end

    if not ready_to_trade() then
        return
    end

    log(('Trading %d stack(s) to %s.'):format(math.min(#stacks, MAX_SLOTS), NPC_NAME))
    busy = true
    windower.send_command(command)

    if wait_for_trade(total_quantity(stacks)) then
        log(('Pressing Enter %d time(s).'):format(presses))
        press_enter(presses)

        if left_over > 0 then
            log(('%d stack(s) did not fit. Run //st again.'):format(left_over))
        end
    else
        log('No response to the trade, so Enter was not pressed. Check that TradeNPC is loaded.')
    end

    busy = false
end

windower.register_event('addon command', function(command)
    command = command and command:lower() or 'trade'

    if command == 'trade' then
        if busy then
            log('A trade is already in progress.')
            return
        end
        run(false)
    elseif command == 'check' then
        run(true)
    else
        log('//st = trade all seals and crests to Shemo and press Enter for you')
        log('//st check = show counts and the command without trading')
    end
end)
