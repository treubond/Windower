--[[
charitems - export every item (with decoded augments) owned by the CURRENT
character to JSON so external tools can read it.

Install:   Windower4/addons/charitems/charitems.lua
Load:      //lua load charitems        (or add to your init.txt / autoload)
Use:       //ci export                 -> writes addons/charitems/data/<Character>/<bag>.json
           //ci help

Notes
  * One JSON file per bag. A bag that is not accessible right now (safe,
    storage and locker only load while you are in your Mog House) is SKIPPED,
    so the file from your last Mog House export is kept instead of being wiped.
  * Run the export once inside the Mog House to capture those bags.
]]

_addon.name     = 'charitems'
_addon.author   = 'charitems'
_addon.version  = '0.1.0'
_addon.commands = {'charitems', 'ci'}

local res     = require('resources')
local extdata = require('extdata')

local BAGS = {
    'inventory', 'safe', 'storage', 'locker', 'satchel', 'sack', 'case',
    'wardrobe', 'safe2', 'wardrobe2', 'wardrobe3', 'wardrobe4',
    'wardrobe5', 'wardrobe6', 'wardrobe7', 'wardrobe8',
}

local EQUIPPED_STATUS = 5
local EMPTY_IDS = {[0] = true, [65535] = true}

---------------------------------------------------------------------------
-- Tiny JSON encoder (Windower ships no JSON library)
---------------------------------------------------------------------------

local ESCAPES = {
    ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b', ['\f'] = '\\f',
    ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t',
}

local function esc(s)
    return (s:gsub('[%c"\\]', function(c)
        return ESCAPES[c] or string.format('\\u%04x', c:byte())
    end))
end

local function is_array(t)
    return next(t) == nil or t[1] ~= nil
end

-- Top two levels are pretty-printed; each item record is kept on one line.
local function encode(v, depth)
    depth = depth or 0
    local tv = type(v)

    if tv == 'string' then
        return '"' .. esc(v) .. '"'
    elseif tv == 'number' then
        if v ~= v or v == math.huge or v == -math.huge then return 'null' end
        return string.format('%.14g', v)
    elseif tv == 'boolean' then
        return tostring(v)
    elseif tv ~= 'table' then
        return 'null'
    end

    local pretty = depth < 2
    local pad    = pretty and string.rep('  ', depth + 1) or ''
    local endpad = pretty and string.rep('  ', depth) or ''
    local sep    = pretty and ',\n' or ','
    local nl     = pretty and '\n' or ''
    local parts  = {}

    if is_array(v) then
        if #v == 0 then return '[]' end
        for i = 1, #v do
            parts[#parts + 1] = pad .. encode(v[i], depth + 1)
        end
        return '[' .. nl .. table.concat(parts, sep) .. nl .. endpad .. ']'
    end

    local keys = {}
    for k in pairs(v) do
        if type(k) == 'string' then keys[#keys + 1] = k end
    end
    table.sort(keys)
    for _, k in ipairs(keys) do
        parts[#parts + 1] = pad .. '"' .. esc(k) .. '":' .. (pretty and ' ' or '') .. encode(v[k], depth + 1)
    end
    if #parts == 0 then return '{}' end
    return '{' .. nl .. table.concat(parts, sep) .. nl .. endpad .. '}'
end

---------------------------------------------------------------------------
-- Helpers
---------------------------------------------------------------------------

local function say(msg)
    windower.add_to_chat(207, '[charitems] ' .. msg)
end

local function hex(s)
    return (s:gsub('.', function(c) return string.format('%02x', c:byte()) end))
end

-- Convert a Windower resource "set" (jobs / slots) into a sorted list of names.
local function names_from_set(set_tbl, lookup, field)
    local out = {}
    if type(set_tbl) ~= 'table' then return out end
    for k, v in pairs(set_tbl) do
        local id = (v == true) and k or v
        local r = lookup[id]
        out[#out + 1] = (r and r[field]) or tostring(id)
    end
    table.sort(out)
    return out
end

-- Decode augments / path / rank for one bag entry. Never throws.
local function decode_ext(entry)
    if type(entry.extdata) ~= 'string' or #entry.extdata == 0 then
        return nil
    end
    local ok, d = pcall(extdata.decode, {id = entry.id, extdata = entry.extdata})
    if not ok or type(d) ~= 'table' then
        return nil
    end

    local augs = {}
    if type(d.augments) == 'table' then
        local list = {}
        for _, a in ipairs(d.augments) do list[#list + 1] = a end
        if #list == 0 then
            for _, a in pairs(d.augments) do list[#list + 1] = a end
        end
        for _, a in ipairs(list) do
            if type(a) == 'string' and a ~= '' and a ~= 'none' then
                augs[#augs + 1] = a
            end
        end
    end

    local out = {augments = augs}
    if type(d.type) == 'string' then out.ext_type = d.type end
    if d.path ~= nil then out.path = tostring(d.path) end
    if type(d.rank) == 'number' then out.rank = d.rank end
    if type(d.charges_remaining) == 'number' then out.charges = d.charges_remaining end
    return out
end

local function build_record(bag_name, entry)
    local id = entry.id
    local ri = res.items[id]
    local rec = {
        id       = id,
        name     = ri and ri.en or ('Unknown item ' .. tostring(id)),
        name_long = ri and ri.enl or nil,
        count    = entry.count or 1,
        slot     = entry.slot,
        bag      = bag_name,
        equipped = (entry.status == EQUIPPED_STATUS),
    }

    if ri then
        rec.category   = ri.category
        rec.type       = ri.type
        rec.level      = ri.level
        rec.item_level = ri.item_level
        rec.damage     = ri.damage
        rec.delay      = ri.delay
        rec.skill      = ri.skill and res.skills[ri.skill] and res.skills[ri.skill].en or nil
        rec.slots      = names_from_set(ri.slots, res.slots, 'en')
        rec.jobs       = names_from_set(ri.jobs, res.jobs, 'ens')
        local desc = res.item_descriptions and res.item_descriptions[id]
        if desc then rec.description = desc.en end
    end

    local d = decode_ext(entry)
    rec.augments = d and d.augments or {}
    if d then
        rec.ext_type = d.ext_type
        rec.path     = d.path
        rec.rank     = d.rank
        rec.charges  = d.charges
    end
    if type(entry.extdata) == 'string' and #entry.extdata > 0 then
        rec.extdata_hex = hex(entry.extdata)
    end
    return rec
end

local function write_file(path, text)
    local f, err = io.open(path, 'w')
    if not f then return false, err end
    f:write(text)
    f:close()
    return true
end

---------------------------------------------------------------------------
-- Export
---------------------------------------------------------------------------

local function export_all()
    local player = windower.ffxi.get_player()
    if not player then
        say('Not logged in.')
        return
    end
    local all = windower.ffxi.get_items()
    if not all then
        say('Item data is not loaded yet; try again after zoning finishes.')
        return
    end

    local base = windower.addon_path .. 'data'
    local dir  = base .. '/' .. player.name
    windower.create_dir(base)
    windower.create_dir(dir)

    local now      = os.time()
    local now_iso  = os.date('!%Y-%m-%dT%H:%M:%SZ', now)
    local total    = 0
    local skipped  = {}
    local written  = 0

    for _, bag_name in ipairs(BAGS) do
        local bag = all[bag_name]
        if type(bag) ~= 'table' or bag.enabled == false then
            skipped[#skipped + 1] = bag_name
        else
            local records = {}
            for i = 1, (bag.max or 80) do
                local entry = bag[i]
                if type(entry) == 'table' and entry.id and not EMPTY_IDS[entry.id] then
                    local ok, rec = pcall(build_record, bag_name, entry)
                    if ok then
                        records[#records + 1] = rec
                    else
                        say('Skipped slot ' .. i .. ' in ' .. bag_name .. ': ' .. tostring(rec))
                    end
                end
            end

            local doc = {
                character       = player.name,
                bag             = bag_name,
                exported_at     = now,
                exported_at_iso = now_iso,
                items           = records,
            }
            local ok, err = write_file(dir .. '/' .. bag_name .. '.json', encode(doc) .. '\n')
            if ok then
                written = written + 1
                total = total + #records
            else
                say('Could not write ' .. bag_name .. '.json: ' .. tostring(err))
            end
        end
    end

    say(string.format('%s: wrote %d bags, %d items.', player.name, written, total))
    if #skipped > 0 then
        say('Not accessible right now (previous files kept): ' .. table.concat(skipped, ', '))
    end
    say('Output: ' .. dir)
end

---------------------------------------------------------------------------
-- Probe: what does Windower give us for Path / Rank items?
---------------------------------------------------------------------------
-- Writes data/<Character>/probe.json with the RAW decode of up to PROBE_LIMIT
-- items that have a path or rank (Agwu's, Murky Ring, Chango, ...). It also tries
-- extdata.get_item_augments, which some Windower versions have, and records
-- whatever comes back or the error. Nothing here is used by the exporter yet; it
-- exists to find out where the per-rank stat values can come from.

local PROBE_LIMIT = 15

-- Copy any value into something the JSON encoder can write: all keys become
-- strings, functions become markers, and depth/cycles are cut off.
local function sanitize(v, depth, seen)
    depth = depth or 0
    seen  = seen or {}
    local tv = type(v)
    if tv == 'table' then
        if depth > 5 or seen[v] then return '<depth or cycle>' end
        seen[v] = true
        local out = {}
        for k, val in pairs(v) do
            out[tostring(k)] = sanitize(val, depth + 1, seen)
        end
        seen[v] = nil
        return out
    elseif tv == 'function' or tv == 'userdata' or tv == 'thread' then
        return '<' .. tv .. '>'
    end
    return v
end

local function try_get_item_augments(entry)
    local fn = extdata.get_item_augments
    if type(fn) ~= 'function' then
        return '<extdata.get_item_augments not available in this Windower version>'
    end
    local results = {}
    local ok1, r1 = pcall(fn, {id = entry.id, extdata = entry.extdata})
    results.call_with_table = ok1 and sanitize(r1) or ('error: ' .. tostring(r1))
    local ok2, r2 = pcall(fn, entry.id, entry.extdata)
    results.call_with_id_and_extdata = ok2 and sanitize(r2) or ('error: ' .. tostring(r2))
    return results
end

local function probe()
    local player = windower.ffxi.get_player()
    local all    = windower.ffxi.get_items()
    if not player or not all then
        say('Not logged in or item data not loaded yet.')
        return
    end

    local found = {}
    for _, bag_name in ipairs(BAGS) do
        local bag = all[bag_name]
        if type(bag) == 'table' and bag.enabled ~= false then
            for i = 1, (bag.max or 80) do
                local entry = bag[i]
                if #found < PROBE_LIMIT and type(entry) == 'table' and entry.id
                   and not EMPTY_IDS[entry.id] and type(entry.extdata) == 'string' then
                    local ok, d = pcall(extdata.decode, {id = entry.id, extdata = entry.extdata})
                    if ok and type(d) == 'table' and (d.path ~= nil or d.rank ~= nil) then
                        local ri = res.items[entry.id]
                        found[#found + 1] = {
                            name        = ri and ri.en or tostring(entry.id),
                            id          = entry.id,
                            bag         = bag_name,
                            slot        = i,
                            extdata_hex = hex(entry.extdata),
                            decode      = sanitize(d),
                            get_item_augments = try_get_item_augments(entry),
                        }
                    end
                end
            end
        end
    end

    local base = windower.addon_path .. 'data'
    local dir  = base .. '/' .. player.name
    windower.create_dir(base)
    windower.create_dir(dir)
    local doc = {
        character = player.name,
        has_get_item_augments = (type(extdata.get_item_augments) == 'function'),
        items = found,
    }
    local ok, err = write_file(dir .. '/probe.json', encode(doc) .. '\n')
    if ok then
        say(string.format('Probe wrote %d path/rank items to %s/probe.json', #found, dir))
    else
        say('Could not write probe.json: ' .. tostring(err))
    end
end

---------------------------------------------------------------------------
-- Commands
---------------------------------------------------------------------------

local function help()
    say('//ci export  - export all accessible bags for this character')
    say('//ci probe   - dump raw path/rank decode info (for developing rank stats)')
    say('//ci help    - show this message')
    say('Tip: run the export in your Mog House to capture safe/storage/locker.')
end

windower.register_event('addon command', function(cmd, ...)
    cmd = cmd and cmd:lower() or 'help'
    if cmd == 'export' or cmd == 'e' then
        export_all()
    elseif cmd == 'probe' then
        probe()
    else
        help()
    end
end)
