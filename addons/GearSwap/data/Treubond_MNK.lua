
--Mirdain

-- Load and initialize the include file.
include('Mirdain-Include')
include('Global-Binds.lua')

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "16"
MacroBook = "18"
MacroSet = "1"

-- Use "gs c food" to use the specified food item 
Food = "Sublime Sushi"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1,2,6,12}

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them ( Idle.X and OffenseMode.X )
state.OffenseMode:options('TP','ACC','DT','PDL','SB','MEVA') -- ACC effects WS and TP modes

--Set Mode to Damage Taken as Default
state.OffenseMode:set('SB')

--Modes for specific to Ninja
state.WeaponMode:options('Verethragna','Vere-Hoxne','Karambit','Pole','Club','Godhands','God-Hoxne')
state.WeaponMode:set('Verethragna')

elemental_ws = S{'Cataclysm', 'Rock Crusher', 'Earth Crusher', 'Starburst','Sunburst'}

-- Initialize Player
jobsetup (LockStylePallet,MacroBook,MacroSet)

function get_sets()

	--Sets
	AF = {}
	RELIC = {}
	EMPY ={}
	
	AF.Head = ""
	AF.Body = ""
	AF.Hands = ""
	AF.Legs = ""
	AF.Feet = "Anch. Gaiters +4"
	
	RELIC.Head = ""
	RELIC.Body = ""
	RELIC.Hands = ""
	RELIC.Legs = ""
	RELIC.Feet = ""
	
	EMPY.Head = "Bhikku Crown +2"
	EMPY.Body = "Bhikku Cyclas +3"
	EMPY.Hands = "Bhikku Gloves +2"
	EMPY.Legs = "Bhikku Hose +3"
	EMPY.Feet = "Bhikku Gaiters +2"

    -- Ability Binds
	if player.sub_job == 'WAR' then
		send_command('bind ^numpad/ input /ja "Berserk" <me>')
		send_command('bind ^numpad* input /ja "Warcry" <me>')
		send_command('bind ^numpad- input /ja "Aggressor" <me>')
	end

	-- WS Binds
	send_command('bind ^numpad7 input /ws "Victory Smite" <t>')
	send_command('bind ^numpad9 input /ws "Shijin Spiral" <t>')
	send_command('bind ^numpad4 input /ws "Howling Fist" <t>')
	send_command('bind ^numpad5 input /ws "Spinning Attack" <t>')
	send_command('bind ^numpad6 input /ws "Tornado Kick" <t>')
	send_command('bind ^numpad1 input /ws "Dragon Kick" <t>')
	send_command('bind ^numpad3 input /ws "Raging Fists" <t>')

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Verethragna'] = {
		main={ name="Verethragna", augments={'Path: A',}},
		ammo="Coiste Bodhar",
	}

	sets.Weapons['Vere-Hoxne'] = {
		main={ name="Verethragna", augments={'Path: A',}},
		ammo="Hoxne Ampulla",
	}

	sets.Weapons['Karambit'] = {
		main="Karambit",
		ammo="Coiste Bodhar",
	}

	sets.Weapons['Pole'] = {
		main="Malignance Pole",
		sub="Alber Strap",
		ammo="Coiste Bodhar",
	}

	sets.Weapons['Club'] = {
		main="Warp Cudgel",
		ammo="Coiste Bodhar",
	}

	sets.Weapons['Godhands'] = {
		main={ name="Godhands", augments={'Path: A',}},
		ammo="Coiste Bodhar",
	}

	sets.Weapons['God-Hoxne'] = {
		main={ name="Godhands", augments={'Path: A',}},
		ammo="Hoxne Ampulla",
	}

	sets.Weapons.Sleep = {
		--main="Varga Purnikawa",
	}

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = { --70
		--ammo="Staunch Tathlum +1", --3
		head="Null Masque", --10
		body="Adamantite Armor", --20
		hands={ name="Nyame Gauntlets", augments={'Path: B',}}, --7
		legs=EMPY.Legs, --14
		feet={ name="Nyame Sollerets", augments={'Path: B',}}, --7
		neck="Bathy Choker +1",
		waist="Moonbow Belt +1", --6
		left_ear="Tuisto Earring", 
		right_ear={ name="Odnowa Earring +1", augments={'Path: A',}}, --3
		left_ring="Chirich Ring +1",
		right_ring="Archon Ring",
		back="Null Shawl",
	    --[[ ammo="Staunch Tathlum +1",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck="Loricate Torque +1",
		waist="Carrier's Sash",
		right_ear={ name="Odnowa Earring +1", augments={'Path: A',}},
		left_ear="Sanare Earring",
		right_ring={ name="Gelatinous Ring +1", augments={'Path: A',}},
		left_ring="Archon Ring",
		back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Damage taken-5%',}}, ]]
    }
	
	sets.Idle.TP = sets.Idle
	sets.Idle.ACC = sets.Idle
	sets.Idle.DT = sets.Idle
	sets.Idle.PDL = sets.Idle
	sets.Idle.SB = sets.Idle
	sets.Idle.MEVA = sets.Idle

	sets.Weapons.Shield = {}

	--Used to swap into movement gear when the player is detected movement when not engaged
	sets.Movement = {
		right_ring="Shneddick Ring",
		--feet="Hermes' Sandals",
	}

	-- Set to be used if you get 
	sets.Cursna_Received = {
	    --[[ neck="Nicander's Necklace",
	    left_ring={ name="Saida Ring", bag="wardrobe3", priority=2},
		right_ring={ name="Saida Ring", bag="wardrobe4", priority=1},
		waist="Gishdubar Sash", ]]
	}

	sets.Phalanx = {
		body={ name="Herculean Vest", augments={'Blood Pact Dmg.+7','Pet: DEX+3','Phalanx +4','Accuracy+4 Attack+4','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
		hands={ name="Taeon Gloves", augments={'Phalanx +3',}},
		legs={ name="Taeon Tights", augments={'Phalanx +3',}},
		feet={ name="Taeon Boots", augments={'Phalanx +3',}},
	}

	sets.OffenseMode = {}

	--Base TP set to build off
	sets.OffenseMode.TP = {
		--ammo="Coiste Bodhar",
		head="Adhemar Bonnet +1",
		body="Ken. Samue +1",
		hands="Adhemar Wrist. +1",
		legs=EMPY.Legs,
		feet="Tatena. Sune. +1",
		neck={ name="Mnk. Nodowa +2", augments={'Path: A',}},
		waist="Moonbow Belt +1",
		left_ear="Sherida Earring",
		right_ear="Schere Earring",
		left_ring="Gere Ring",
		right_ring="Niqmaddu Ring",
		back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}},
		--back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}},
		--[[ ammo="Coiste Bodhar",
		head={ name="Adhemar Bonnet +1", augments={'DEX+12','AGI+12','Accuracy+20',}},
		body="Ken. Samue +1",
		hands={ name="Adhemar Wrist. +1", augments={'DEX+12','AGI+12','Accuracy+20',}},
		legs="Bhikku Hose +3",
		feet="Anch. Gaiters +3",
		neck="Mnk. Nodowa +2",
		waist="Moonbow Belt +1",
		left_ear="Sherida Earring",
		right_ear={ name="Schere Earring", augments={'Path: A',}},
		left_ring="Niqmaddu Ring",
		right_ring="Gere Ring",
		back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Damage taken-5%',}}, ]]
	}
	--This set is used when OffenseMode is DT and Enaged (Augments the TP base set)
	sets.OffenseMode.DT = set_combine(sets.OffenseMode.TP,{
		head="Malignance Chapeau", -- 6
		body="Malignance Tabard", -- 9
		hands="Malignance Gloves", -- 5
		-- empy legs 14
		feet="Malignance Boots", -- 4
		waist="Moonbow Belt +1", -- 6
		right_ear="Alabaster Earring", -- 5
		-- back PDT 10
	})
	--This set is used when OffenseMode is ACC and Enaged (Augments the TP base set)
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode.TP,{
	    --[[ head="Ken. Jinpachi +1",
		body="Ken. Samue +1",
		hands="Ken. Tekko +1",
		legs="Ken. Hakama +1",
		feet="Ken. Sune-Ate +1", ]]
	})

	sets.OffenseMode.PDL = set_combine(sets.OffenseMode.DT,{
	    --ammo="Crepuscular Pebble",
	})

	sets.OffenseMode.MEVA = set_combine(sets.OffenseMode.DT,{
		neck="Warder's Charm +1",
		--neck={ name="Warder's Charm +1", augments={'Path: A',}},
	})

	--This set is used when OffenseMode is SB and Enaged (Augments the TP base set)
	-- MNK gets 35 Native Subtle Blow
	-- Cap is 75% - 40% in either I or II
	-- Auspice from RDM 10%
	sets.OffenseMode.SB = set_combine(sets.OffenseMode.DT, { 
		waist="Moonbow Belt +1", -- SB II 15
		left_ear="Sherida Earring", -- SB II 5
		left_ring="Chirich Ring +1", -- SB 10
		right_ring="Niqmaddu Ring", -- SB II 5
		--[[ -- Treu old: SB 15, SB II 25 = 40
		body="Ken. Samue +1", -- SB 12
		waist="Moonbow Belt +1", -- SB II 15
		left_ear="Sherida Earring", -- SB II 5
		right_ear="Schere Earring", -- SB 3
		left_ring="Gere Ring",
		right_ring="Niqmaddu Ring", -- SB II 5 ]]
		--[[ head="Malignance Chapeau",
		hands="Malignance Gloves",
		feet="Malignance Boots",
		right_ring="Defending Ring",
		waist="Moonbow Belt +1", -- SB II 15
		left_ear="Sherida Earring", -- SB II 5
		left_ring="Niqmaddu Ring", -- SB II 5
		-- Need 15 SB
		right_ear={ name="Schere Earring", augments={'Path: A',}}, -- SB 3
		body="Ken. Samue +1", -- 12 ]]
	}) -- 35+15% SB I + %25 SB II = 75


	sets.Precast = {}
	-- Used for Magic Spells
	sets.Precast.FastCast = {
		ammo="Sapience Orb", -- 2
		head="Herculean Helm", -- 7
		hands={ name="Leyline Gloves", augments={'Accuracy+12','Mag. Acc.+14','"Mag.Atk.Bns."+15','"Fast Cast"+2',}}, -- 7
		neck="Baetyl Pendant", --4
		--[[ ammo="Sapience Orb", -- 2
		head={ name="Herculean Helm", augments={'"Mag.Atk.Bns."+21','"Fast Cast"+6',}}, --13
		body={ name="Taeon Tabard", augments={'"Fast Cast"+5','HP+47',}}, --9
		hands={ name="Leyline Gloves", augments={'Accuracy+15','Mag. Acc.+15','"Mag.Atk.Bns."+15','"Fast Cast"+3',}}, --8
		legs={ name="Herculean Trousers", augments={'Mag. Acc.+17','"Fast Cast"+6','STR+9',}}, --6
		feet={ name="Herculean Boots", augments={'"Fast Cast"+6',}}, --6
		neck="Voltsurge Torque", --4
		waist="Kasiri Belt",
		left_ear="Etiolation Earring", --1
		right_ear="Loquac. Earring", --2
		left_ring="Prolix Ring", --3
		right_ring={ name="Gelatinous Ring +1", augments={'Path: A',}, priority=1},
		back={ name="Segomo's Mantle", augments={'HP+60','HP+20','"Fast Cast"+10',}}, --10 ]]
	} -- FC 64

	sets.Enmity = {
		ammo="Sapience Orb", -- 2
		neck="Moonlight Necklace", --15
		body="Emet Harness +1", -- 10
		left_ear="Cryptic Earring", -- 4
		right_ear="Trux Earring", -- 5
		left_ring="Begrudging Ring", -- 5
		right_ring="Petrov Ring", -- 4
	    --[[ ammo="Sapience Orb", -- 2
		neck="Moonlight Necklace", -- 15
		body="Emet Harness +1", -- 10
		hands="Kurys Gloves", -- 9
		feet="Ahosi Leggings", -- 7
		waist="Kasiri Belt", -- 3
	    left_ear="Cryptic Earring", -- 4
		right_ear="Trux Earring", -- 5
		left_ring="Eihwaz Ring", -- 5
		right_ring="Petrov Ring", -- 4 ]]
	} -- 64

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, {
	
	})

	sets.JA = {}
	sets.JA["Hundred Fists"] = {--[[ egs={ name="Hes. Hose +3", augments={'Enhances "Hundred Fists" effect',}} ]]}
	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Enmity
	sets.JA["Focus"] = {}
	sets.JA["Dodge"] = {}
	sets.JA["Chakra"] = {
		--ammo="Crepuscular Pebble",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck={ name="Unmoving Collar +1", augments={'Path: A',}},
		waist="Plat. Mog. Belt",
		left_ear="Tuisto Earring",
		right_ear={ name="Odnowa Earring +1", augments={'Path: A',}},
		left_ring="Regal Ring",
		right_ring={ name="Gelatinous Ring +1", augments={'Path: A',}},
		back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}},
		--back={ name="Segomo's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Damage taken-5%',}}, 
	}
	sets.JA["Boost"] = {}
	sets.JA["Counterstance"] = {}
	sets.JA["Chi Blast"] = {
		--head={ name="Hes. Crown +3", augments={'Enhances "Penance" effect',}},
	}
	sets.JA["Mantra"] = {}
	sets.JA["Footwork"] = {feet=EMPY.Feet}
	sets.JA["Perfect Counter"] = {}
	sets.JA["Impetus"] = {}
	sets.JA["Inner Strength"] = {}

	--Default WS set base
	sets.WS = { -- VS Base with Impetus Down
		--ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Mpaca's Cap",
		body="Ken. Samue +1",
		hands="Bhikku Gloves +3",
		legs="Mpaca's Hose",
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		--feet="Mpaca's Boots",
		neck="Fotia Gorget",
		waist="Moonbow Belt +1",
		left_ear="Alabaster Earring",
		right_ear="Moonshade Earring",
		left_ring="Regal Ring",
		right_ring="Niqmaddu Ring",
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}},
		--[[ ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Mpaca's Cap",
		body="Mpaca's Doublet",
		hands="Mpaca's Gloves",
		legs="Mpaca's Hose",
		feet="Mpaca's Boots",
		neck="Fotia Gorget",
		waist="Moonbow Belt +1",
		left_ear="Sherida Earring",
		right_ear={ name="Schere Earring", augments={'Path: A',}},
		left_ring="Niqmaddu Ring",
		right_ring="Gere Ring",
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Crit.hit rate+10','Damage taken-5%',}}, ]]
	}

	sets.WS.SB = set_combine( sets.WS, { -- This maximize SB
		-- 35% SB I for MNK
		-- Belt SB II 15%
		-- Mpaca Legs -- SB II 5%
		-- Earring / Ring SB II 10%
		-- Need 10% SB
		waist="Moonbow Belt +1", -- SB II 15
		left_ear="Sherida Earring", -- SB II 5
		right_ring="Niqmaddu Ring", -- SB II 5
		legs="Mpaca's Hose", -- SB II 5
		--neck={ name="Warder's Charm +1", augments={'Path: A',}},
	})

	sets.WS.MEVA = set_combine( sets.WS, { -- This maximize SB
		neck="Warder's Charm +1",
		left_ring="Murky Ring",
		--[[ neck={ name="Warder's Charm +1", augments={'Path: A',}},
		left_ring="Defending Ring", ]]
	})

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = set_combine(sets.WS,{})

	sets.WS.PDL = set_combine(sets.WS,{})

	sets.WS.Kicks = set_combine(sets.WS,{
		body="Ken. Samue +1",
		hands="Bhikku Gloves +3",
		feet=AF.Feet,
		neck={ name="Mnk. Nodowa +2", augments={'Path: A',}},
		left_ring="Gere Ring",
		right_ring="Niqmaddu Ring",
		waist="Moonbow Belt +1",
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}},
		--[[ ammo="Crepuscular Pebble",
		head="Mpaca's Cap",
		body="Ken. Samue +1",
		hands={ name="Ryuo Tekko +1", augments={'STR+12','DEX+12','Accuracy+20',}},
		legs={ name="Hes. Hose +3", augments={'Enhances "Hundred Fists" effect',}},
		feet="Anch. Gaiters +3",
		neck={ name="Mnk. Nodowa +2", augments={'Path: A',}},
		waist="Moonbow Belt +1",
		left_ear="Sherida Earring",
		right_ear="Odr Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Gere Ring",
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Crit.hit rate+10','Damage taken-5%',}}, ]]
	})

	--WS Sets
	sets.WS["Combo"] = set_combine(sets.WS,{})
	sets.WS["Shoulder Tackle"] = set_combine(sets.WS,{})
	sets.WS["One Inch Punch"] = set_combine(sets.WS,{})
	sets.WS["Backhand Blow"] = set_combine(sets.WS,{})
	sets.WS["Raging Fists"] = set_combine(sets.WS,{
		hands="Bhikku Gloves +3",
		neck={ name="Mnk. Nodowa +2", augments={'Path: A',}},
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}},
		--[[ neck="Mnk. Nodowa +2",
		feet="Ken. Sune-Ate +1", ]]
	})
	sets.WS["Spinning Attack"] = set_combine(sets.WS,{})
	sets.WS["Howling Fist"] = set_combine(sets.WS,{
		hands="Bhikku Gloves +3",
		neck={ name="Mnk. Nodowa +2", augments={'Path: A',}},
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}},
		--[[ neck="Mnk. Nodowa +2",
		feet="Ken. Sune-Ate +1", ]]
	})
	sets.WS["Dragon Kick"] = sets.WS.Kicks
	sets.WS["Asuran Fists"] = set_combine(sets.WS,{left_ring="Sroda Ring",})
	sets.WS["Tornado Kick"] = sets.WS.Kicks
	sets.WS["Victory Smite"] = set_combine(sets.WS,{
		head="Blistering Sallet +1",
		hands="Bhikku Gloves +3",
	})
	sets.WS["Shijin Spiral"] = set_combine(sets.WS,{
		hands="Bhikku Gloves +3",
		back={ name="Segomo's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%','Phys. dmg. taken-10%',}},
	})

	--Impetus set has priority over any other modes
	sets.Impetus = {
		body=EMPY.Body,
	}

	-- Impetus for the DT stance (need more PDT)
	sets.Impetus.DT = {
		body=EMPY.Body,
		left_ring="Murky Ring",
	}

	-- Impetus for the WS sets
	sets.Impetus.WS = {
		body=EMPY.Body,
	}

	sets.Boost = {
		--waist="Ask Sash",
	}

	sets.Charm =  set_combine(sets.OffenseMode.DT, {

	})

	sets.TreasureHunter = {
		ammo="Per. Lucky Egg",
		--body="Volte Jupon",
		--waist="Chaac Belt",
	}
end

-------------------------------------------------------------------------------------------------------------------
-- DO NOT EDIT BELOW THIS LINE UNLESS YOU NEED TO MAKE JOB SPECIFIC RULES
-------------------------------------------------------------------------------------------------------------------

-- Called when the player's subjob changes.
function sub_job_change_custom(new, old)
	-- Typically used for Macro pallet changing
end

--Adjust custom precast actions
function pretarget_custom(spell,action)

end
-- Augment basic equipment sets
function precast_custom(spell)
	equipSet = {}
	if spell.type == 'WeaponSkill' then
		if buffactive.Impetus then
			equipSet = sets.Impetus
		end	
		if state.OffenseMode.value == "MEVA" then
			equipSet = set_combine(equipSet, { neck="Warder's Charm +1", })
		end
	end
end
-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}

	return equipSet
end
-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}

	return choose_gear()
end

-- Called when the pet dies or is summoned
function pet_change_custom(pet,gain)
	equipSet = {}

	return equipSet
end

-- Called during a pet midcast
function pet_midcast_custom(spell)
	equipSet = {}

	return equipSet
end

-- Called after the performs an action
function pet_aftercast_custom(spell)
	equipSet = {}

	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	equipSet = {}

	return choose_gear()
end
--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return choose_gear()
end
--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}

	return choose_gear()
end
--Function is called when a self command is issued
function self_command_custom(command)

end
--Custom Function
function choose_gear()
	equipSet = {}
	if player.status == "Engaged" then
		if buffactive['Impetus'] then
			if state.OffenseMode.value == "DT" then
				equipSet = sets.Impetus.DT
			else
				equipSet = sets.Impetus
			end
		end	
	end
	if buffactive['Boost'] then
		equipSet = set_combine(equipSet, sets.Boost)
	end
	return equipSet
end

function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()

	-- Sub job has least priority
	if player.sub_job == 'WAR' then
		if not buffactive['Berserk'] and ja_recasts[1] == 0 then
			buff = "Berserk"
		elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
			buff = "Aggressor"
		elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
			buff = "Warcry"
		end
	end

	-- Mantra Max priority
	if player.hpp < 51 and ja_recasts[15] == 0 then
		buff = "Chakra"
	elseif not buffactive.Impetus and ja_recasts[31] == 0 then
		buff = "Impetus"
	elseif not buffactive.Footwork and ja_recasts[21] == 0 then
		buff = "Footwork"
	elseif not buffactive.Mantra and ja_recasts[19] == 0 then
		buff = "Mantra"
	elseif not buffactive.Dodge and ja_recasts[14] == 0 then
		buff = "Dodge"
	elseif not buffactive.Focus and ja_recasts[13] == 0 then
		buff = "Focus"
	end

	return buff
end

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

-- This function is called when the job file is unloaded
function user_file_unload()
	send_command('unbind ^numpad/')
    send_command('unbind ^numpad*')
	send_command('unbind ^numpad-')
	send_command('unbind ^numpad7')
    send_command('unbind ^numpad9')
	send_command('unbind ^numpad4')
    send_command('unbind ^numpad5')
    send_command('unbind ^numpad6')
    send_command('unbind ^numpad1')
	send_command('unbind ^numpad3')
end