_addon.name = 'GearAugExporter'
_addon.author = 'Assistant'
_addon.version = '1.1'
_addon.commands = {'gaexport', 'gae'}

local res = require('resources')
local extdata = require('extdata')
local files = require('files')

-- Equippable bags: Inventory (0) and Mog Wardrobes 1-8 (8, 10, 11, 12, 13, 14, 15, 16)
local equippable_bags = {0, 8, 10, 11, 12, 13, 14, 15, 16}

-- Lightweight JSON serializer (Windower's built-in json lib only decodes)
local function escape_str(s)
    return '"' .. tostring(s):gsub('\\', '\\\\'):gsub('"', '\\"'):gsub('\n', '\\n'):gsub('\r', '\\r') .. '"'
end

local function serialize_gear(list)
    local items_out = {}
    for _, item in ipairs(list) do
        local augs_out = {}
        for _, aug in ipairs(item.augments) do
            table.insert(augs_out, escape_str(aug))
        end

        local path_val = item.path and escape_str(item.path) or 'null'
        local entry = string.format(
            '  {\n    "id": %d,\n    "name": %s,\n    "bag": %s,\n    "rank": %d,\n    "path": %s,\n    "augments": [%s]\n  }',
            item.id,
            escape_str(item.name),
            escape_str(item.bag),
            item.rank,
            path_val,
            table.concat(augs_out, ', ')
        )
        table.insert(items_out, entry)
    end
    return '[\n' .. table.concat(items_out, ',\n') .. '\n]'
end

local function export_gear()
    local items_data = windower.ffxi.get_items()
    local exported_list = {}

    for _, bag_id in ipairs(equippable_bags) do
        local bag = items_data[res.bags[bag_id].en:lower():gsub(' ', '_')]
        if bag then
            for slot, item in ipairs(bag) do
                if type(item) == 'table' and item.id and item.id > 0 then
                    local res_item = res.items[item.id]
                    if res_item and res_item.slots then
                        local decoded = extdata.decode(item)
                        local clean_augments = {}

                        if decoded and decoded.augments then
                            for _, aug in ipairs(decoded.augments) do
                                if aug ~= 'none' and aug ~= '' then
                                    table.insert(clean_augments, aug)
                                end
                            end
                        end

                        table.insert(exported_list, {
                            id = item.id,
                            name = res_item.en,
                            bag = res.bags[bag_id].en,
                            rank = decoded and decoded.rank or 0,
                            path = decoded and decoded.path or nil,
                            augments = clean_augments
                        })
                    end
                end
            end
        end
    end

    local player = windower.ffxi.get_player()
    local char_name = player and player.name or 'Unknown'
    local out_file = files.new('data/' .. char_name .. '_gear.json')
    out_file:write(serialize_gear(exported_list))

    windower.add_to_chat(207, '[GearAugExporter] Exported ' .. #exported_list .. ' items to addons/GearAugExporter/data/' .. char_name .. '_gear.json')
end

windower.register_event('addon command', function(cmd)
    if cmd == 'export' or cmd == nil then
        export_gear()
    end
end)