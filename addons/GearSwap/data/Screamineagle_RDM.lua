
--Inyana

-- Load and initialize the include file.
include('Mirdain-Include')
include('Global-Binds.lua')

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "20"
MacroBook = "1"
MacroSet = "2"

--Uses Items Automatically
AutoItem = false

--Upon Job change will use a random lockstyleset
Random_Lockstyle = false

--Lockstyle sets to randomly equip
Lockstyle_List = {1,2,6,12}

-- Use "gs c food" to use the specified food item 
Food = "Tropical Crepe"

--Set default mode (TP,ACC,DT)
state.OffenseMode:options('DT', 'TP', 'ACC', 'CRIT')
state.OffenseMode:set('DT')

--Command to Lock Style and Set the correct macros
jobsetup (LockStylePallet,MacroBook,MacroSet)

--Modes for TP
state.WeaponMode:options('Unlocked', 'Savage Blade', 'Black Halo', 'Crocea Mors', 'Seraph Blade', 'Evisceration', 'Chant du Cygne', 'Ullr')--'Seraph Blade', 'Sanguine Blade', 'Chant du Cygne', 'Evisceration', 'Aeolian Edge', 'Ullr')
state.WeaponMode:set('Unlocked')

-- Set to true to run organizer on job changes
Organizer = false

elemental_ws = S{'Aeolian Edge', 'Seraph Blade', 'Shining Blade','Red Lotus Blade', 'Burning Blade', 'Sanguine Blade', 'Energy Drain','Energy Steal','Cyclone','Gust Slash'}

-- Goal 2100 hp and 1300 MP
function get_sets()

	AF = {}
	RELIC = {}
	EMPY = {}
	Telchine = {}

	AF.Body = "Atrophy Tabard +4"
	AF.Hands = "Atrophy Gloves +4"
	AF.Legs = "Atrophy Tights +4"

	RELIC.Head = "Viti. Chapeau +4"

	EMPY.Head = "Leth. Chappel +2"
	EMPY.Body = "Lethargy Sayon +2"
	EMPY.Hands = "Leth. Ganth. +2"
	EMPY.Legs = "Leth. Fuseau +3"
	EMPY.Feet = "Leth. Houseaux +3"

	Telchine.Head = { name="Telchine Cap", augments={'Spell interruption rate down -3%','Enh. Mag. eff. dur. +9',}}
    Telchine.Body = { name="Telchine Chas.", augments={'"Cure" potency +8%','Enh. Mag. eff. dur. +9',}}
	Telchine.Hands = { name="Telchine Gloves", augments={'"Cure" potency +7%','Enh. Mag. eff. dur. +10',}}

	-- ===================================================================================================================
	--		sets.Weapons
	-- ===================================================================================================================

	--Set the weapon options.  This is set below in job customization section
	sets.Weapons = {}

	sets.Weapons['Seraph Blade'] ={
		main={ name="Crocea Mors", augments={'Path: C',}},
		sub="Daybreak"
	}

	sets.Weapons['Sanguine Blade'] ={
		main={ name="Crocea Mors", augments={'Path: C',}},
		sub={ name="Demers. Degen +1", augments={'Path: A',}},
	}

	sets.Weapons['Chant du Cygne'] ={
		main={ name="Crocea Mors", augments={'Path: C',}},
		sub={ name="Demers. Degen +1", augments={'Path: A',}},
	}

	sets.Weapons['Crocea Mors'] ={
		main="Crocea Mors",
		sub="Demers. Degen +1",
	}

--[[ 	if (player.sub_job == 'DNC' or player.sub_job == 'NIN') then
		sets.Weapons['Savage Blade'] ={
			main="Kaja Sword",
			sub="Machaera +2",
		}
	else
		main="Kaja Sword",
	end ]]
	sets.Weapons['Savage Blade'] ={
		main="Naegling",
		sub="Machaera +2",
		--sub={ name="Demers. Degen +1", augments={'Path: A',}},
	}

	sets.Weapons['Evisceration'] ={
		main="Tauret",
		sub={ name="Demers. Degen +1", augments={'Path: A',}},
	}

	sets.Weapons['Aeolian Edge'] ={
		main="Tauret",
		sub={ name="Demers. Degen +1", augments={'Path: A',}},
	}

	sets.Weapons['Black Halo'] ={
		main="Maxentius",
		sub={ name="Machaera +2", augments={'TP Bonus +1000',}},
	}

	sets.Weapons['Ullr'] = {
		range="Ullr",
		ammo="Stone Arrow",
	}

	sets.Weapons['Unlocked'] ={
		--main="Daybreak",
		main="Bolelabunga",
		sub="Genmei Shield",
		--[[ main={ name="Crocea Mors", augments={'Path: C',}},
		sub={ name="Demers. Degen +1", augments={'Path: A',}}, ]]
	}

	--Shield used when melee and not dual wield.
	sets.Weapons.Shield = {
		sub="Genmei Shield",
		--sub="Sacro Bulwark",
	}

	sets.Weapons.Sleep = {
		sub="Caliburnus",
	}

	--Default arrow to use
	Ammo.RA = "Stone Arrow"
	Ammo.ACC = "Stone Arrow"

	-- ===================================================================================================================
	--		sets.Idle
	-- ===================================================================================================================

	-- Standard Idle set with -DT,Refresh,Regen and movement gear
	sets.Idle = {
		ammo="Staunch Tathlum +1", -- 3/3
		head=RELIC.Head,
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		--neck="Dls. Torque +2",
		neck="Null Loop",
		waist="Null Belt",
		left_ear="Eabani Earring",
		right_ear="Etiolation Earring",
		left_ring={name="Stikini Ring +1", bag="wardrobe1"},
		right_ring={name="Stikini Ring +1", bag="wardrobe2"},
		back={ name="Sucellos's Cape", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','"Store TP"+10','Phys. dmg. taken-10%',}},
		--[[ ammo="Staunch Tathlum +1", -- 3/3
		head={ name="Viti. Chapeau +3", augments={'Enfeebling Magic duration','Magic Accuracy'}, priority=3}, -- +3 Refresh
		body="Lethargy Sayon +3", -- 14/14  +4 Refresh
		hands="Leth. Ganth. +3", -- 11/11
		legs="Malignance Tights", -- 7/7
		feet={ name="Chironic Slippers", augments={'CHR+4','Attack+21','"Refresh"+2','Mag. Acc.+19 "Mag.Atk.Bns."+19',}}, -- +2 Refresh
		neck="Loricate Torque +1", -- 6/6
		waist="Carrier's Sash",
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}, priority=2}, --3/5
		right_ear={ name="Etiolation Earring", priority=1}, -- 0/1
		left_ring={name="Stikini Ring +1", bag="wardrobe1"}, -- +1 Refresh
		right_ring={name="Stikini Ring +1", bag="wardrobe2"}, -- +1 Refresh
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, -- 10/0 ]]
		-- 50% PDT, 50% MDT, 11 MP/Tic
    }
	sets.Idle.TP = sets.Idle
	sets.Idle.ACC = sets.Idle
	sets.Idle.DT = set_combine(sets.Idle, {
		head="Null Masque",
		left_ear="Alabaster Earring",
	})
	sets.Idle.PDL = sets.Idle
	sets.Idle.SB = sets.Idle
	sets.Idle.MEVA = sets.Idle
	sets.Idle.Enspell = sets.Idle
	sets.Idle.Resting = sets.Idle
	sets.Idle.CRIT = sets.Idle
	
	-- Gear to swap out for Movement
	sets.Movement = {
		left_ring="Shneddick Ring"
		--[[ left_ring="Defending Ring",
		legs={ name="Carmine Cuisses +1", augments={'Accuracy+20','Attack+12','"Dual Wield"+6',}} ]]
	}

	-- Set to be used if you get 
	sets.Cursna_Received = {
	    --[[ neck="Nicander's Necklace",
	    left_ring={ name="Saida Ring", bag="wardrobe1", priority=2},
		right_ring={ name="Saida Ring", bag="wardrobe3", priority=1},
		waist="Gishdubar Sash", ]]
	}

	-- ===================================================================================================================
	--		sets.OffenseMode
	-- ===================================================================================================================

	sets.OffenseMode = {
		--range="Ullr",
		head="Malignance Chapeau",
		body="Malignance Tabard",
		hands="Malignance Gloves",
		--hands=AF.Hands,
		legs="Malignance Tights",
		feet="Malignance Boots",
		neck="Anu Torque",
		waist="Sailfi Belt +1",
		left_ear="Sherida Earring",
		right_ear="Leth. Earring +1",
		left_ring="Ilabrat Ring",
		right_ring="Chirich Ring",
		back={ name="Sucellos's Cape", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','"Store TP"+10','Phys. dmg. taken-10%',}},
		--[[ ammo="Paeapua",
		head="Malignance Chapeau",
		body="Malignance Tabard",
		hands="Malignance Gloves",
		legs="Malignance Tights",
		feet="Malignance Boots",
		neck="Anu Torque",
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Sherida Earring",
		right_ear="Telos Earring",
		left_ring="Chirich Ring +1",
		right_ring="Hetairoi Ring",
		back={ name="Sucellos's Cape", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}}, ]]
	}

	sets.OffenseMode.TP = set_combine(sets.OffenseMode, {

	})

	sets.OffenseMode.DT = set_combine(sets.OffenseMode, { 
		neck="Null Loop",
		left_ring="Murky Ring",
	})
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { 
		hands=AF.Hands,
		feet=EMPY.Feet,
		neck="Null Loop",
	})

	sets.OffenseMode.CRIT = set_combine(sets.OffenseMode, { 
	
	})

	sets.DualWield = {
		--waist="Reiki Yotai",
		left_ear="Eabani Earring",
		right_ear="Suppanomimi",
	}

	-- ===================================================================================================================
	--		sets.Precast
	-- ===================================================================================================================

	-- Used for Magic Spells
	sets.Precast = {}

	-- 50% Fast Cast is needed on RDM (Fast Cast V - 30%)
	sets.Precast.FastCast = { -- 54%
		--ammo="Fortune Egg",
		head="Nahtirah Hat", -- 10
		--head=RELIC.Head,
		body=Telchine.Body,
		hands="Gendewitha Gages", -- 7
		--hands={ name="Leyline Gloves", augments={'Accuracy+2','Mag. Acc.+4',}}, -- 5
		legs="Aya. Cosciales +2", -- 6
		feet=EMPY.Feet,
		neck="Null Loop",
		waist="Embla Sash", -- 5
		left_ear="Malignance Earring", -- 4
		right_ear="Leth. Earring +1", -- 8
		left_ring="Kishar Ring", -- 4
		right_ring="Metamor. Ring +1",
		back={ name="Fi Follet Cape +1", augments={'Path: A',}}, -- 10
	    --[[ head={ name="Carmine Mask +1", augments={'Accuracy+20','Mag. Acc.+12','"Fast Cast"+4',}}, --14
		body={ name="Viti. Tabard +3", augments={'Enhances "Chainspell" effect',}}, --15
		hands="Malignance Gloves",
		legs="Aya. Cosciales +2", -- 6
		feet="Malignance Boots",
		neck="Sanctity Necklace",
		waist="Embla Sash", -- 5
		left_ear={ name="Eabani Earring", priority=4},
		right_ear={ name="Etiolation Earring", priority=3}, --1
		left_ring={ name="Etana Ring", priority=2},
		right_ring={ name="Gelatinous Ring +1", augments={'Path: A',}, priority=1},
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, --10 ]]
	} -- 51% total Fast Cast

	
	-- Used for Enhancing Magic
	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, sets.Precast.QuickMagic, {})

	-- Used for Healing Magic
	sets.Precast.Cure = set_combine(sets.Precast.FastCast, sets.Precast.QuickMagic, {})
	
	-- Used for Raises and Cures
	sets.Precast.QuickMagic = set_combine(sets.Precast.FastCast, {
		-- Cap is 10%
	    --[[ ammo="Impatiens", -- 2
	    waist="Witful Belt", -- 3
		left_ring="Lebeche Ring", -- 2
	    back="Perimede Cape", -- 4 ]]
	})

	sets.Precast.RA = set_combine(sets.Precast, {
		--[[ ammo=Ammo.RA,
		waist="Yemaya Belt", -- 0 / 5
		right_ring="Crepuscular Ring", -- 3 ]]
    })	

	-- Only the bullet needs to be set for ACC sets (so that it will match the sets.Midcast.RA.ACC)
    sets.Precast.RA.ACC = set_combine(sets.Precast.RA, {
		--ammo=Ammo.ACC,
    })

	-- Flurry - 55 Snapshot Needed
	sets.Precast.RA.Flurry = set_combine(sets.Precast.RA, {

	}) 

	-- Flurry II - 40 Snapshot Needed
	sets.Precast.RA.Flurry_II = set_combine( sets.Precast.RA.Flurry, { 

    })

	-- ===================================================================================================================
	--		sets.midcast
	-- ===================================================================================================================

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, {
	
	})

	-- Ranged Attack Gear (Normal Midshot)
    sets.Midcast.RA = set_combine(sets.Midcast, {

    })

	-- Ranged Attack Gear (High Accuracy Midshot)
    sets.Midcast.RA.ACC = set_combine(sets.Midcast.RA, {
		--ammo=Ammo.ACC,
    })

	-- Ranged Attack Gear (Physical Damage Limit)
    sets.Midcast.RA.PDL = set_combine(sets.Midcast.RA, {

    })

	-- Ranged Attack Gear (Critical Build)
    sets.Midcast.RA.CRIT = set_combine(sets.Midcast.RA, {

    })

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {}

	-- Cure Set
	sets.Midcast.Cure = { -- I: 84  II: 4
		ammo="Staunch Tathlum +1",
		sub="Sors Shield", -- 3
		--ammo="Fortune Egg",
		head={ name="Kaykaus Mitra +1", augments={'MP+80','"Cure" spellcasting time -7%','Enmity-6',}}, -- 11
		body={ name="Chironic Doublet", augments={'"Cure" potency +10%','Enmity-3','Accuracy+17 Attack+17','Mag. Acc.+5 "Mag.Atk.Bns."+5',}}, -- 13 + 10 = 23
		hands=Telchine.Hands, -- 17
		legs=AF.Legs, -- 12
		feet={ name="Kaykaus Boots +1", augments={'MP+80','"Cure" spellcasting time -7%','Enmity-6',}}, -- 11
		neck={ name="Loricate Torque +1", augments={'Path: A',}},
		waist="Rumination Sash",
		left_ear="Alabaster Earring",
		right_ear="Malignance Earring",
		left_ring="Murky Ring",
		right_ring="Metamor. Ring +1",
		back="Solemnity Cape", -- 7
		--[[ sub="Sacro Bulwark",
		ammo="Staunch Tathlum +1",
		head={ name="Kaykaus Mitra +1", augments={'MP+80','"Cure" spellcasting time -7%','Enmity-6',}},
		body={ name="Kaykaus Bliaut +1", augments={'MP+80','"Cure" potency +6%','"Conserve MP"+7',}},
		hands={ name="Kaykaus Cuffs +1", augments={'MP+80','MND+12','Mag. Acc.+20',}},
		legs={ name="Kaykaus Tights +1", augments={'MP+80','"Cure" spellcasting time -7%','Enmity-6',}},
		feet={ name="Kaykaus Boots +1", augments={'MP+80','"Cure" spellcasting time -7%','Enmity-6',}},
		neck={ name="Loricate Torque +1", augments={'Path: A',}},
		waist="Sacro Cord",
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}},
		right_ear="Etiolation Earring",
		left_ring={ name="Gelatinous Ring +1", augments={'Path: A',}},
		right_ring="Defending Ring",
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, ]]
    }

	sets.Midcast.Curaga = set_combine(sets.Midcast.Cure, {
	
	})

	-- Enhancing Duration on SELF
	sets.Midcast.Enhancing = { -- 120
		ammo="Staunch Tathlum +1", -- 3/3
		main="Daybreak",
		sub="Ammurapi Shield", -- 10
		head=Telchine.Head, -- 9
		body=Telchine.Body, -- 9
		hands=AF.Hands, -- 20
		legs=EMPY.Legs,
		feet=EMPY.Feet, -- 35
		neck="Dls. Torque +2",
		waist="Embla Sash", -- 10
		left_ear="Malignance Earring",
		right_ear="Leth. Earring +1", -- 8
		left_ring={name="Stikini Ring +1", bag="wardrobe1"},
		right_ring={name="Stikini Ring +1", bag="wardrobe2"},
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20',}}, -- 20
		--[[ sub="Ammurapi Shield",
		ammo="Staunch Tathlum +1",
		head={ name="Telchine Cap", augments={'"Regen"+2','Enh. Mag. eff. dur. +10',}},
		body={ name="Viti. Tabard +3", augments={'Enhances "Chainspell" effect',}}, --15
		hands="Atrophy Gloves +3", -- 20
		legs={ name="Telchine Braconi", augments={'"Regen"+2','Enh. Mag. eff. dur. +10',}},
		feet="Leth. Houseaux +3", -- 35
		neck={ name="Dls. Torque +2", augments={'Path: A',}}, --25
		waist="Embla Sash", --10
		left_ear="Leth. Earring +1", -- 8
		right_ear={ name="Etiolation Earring", priority=2}, -- Used to Keep HP/MP pool
		left_ring={name="Stikini Ring +1", bag="wardrobe1"},
		right_ring={name="Stikini Ring +1", bag="wardrobe2"},
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, -- 20 ]]
	} -- 150% Duration

	-- Enhancing Duration on OTHERS
	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {
		head=EMPY.Head,
		body=EMPY.Body,
		legs=EMPY.Legs,
		--[[ head="Leth. Chappel +3",
		body="Lethargy Sayon +3",
		legs="Leth. Fuseau +3", ]]
	})

	-- Regen
	sets.Midcast.Regen = {
		main="Bolelabunga",
		--feet={ name="Bunzi's Sabots", augments={'Path: A',}},
	}

	-- Spells that require SKILL - RDM only needs 500 or more except Temper II
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, {

	})

	-- used to boost Gain Spells
	sets.Midcast.Enhancing.Gain = set_combine(sets.Midcast.Enhancing, {
		--hands={ name="Viti. Gloves +3", augments={'Enhancing Magic duration',}},
	})

	-- Enfeebling
	sets.Midcast.Enfeebling = {
		main="Crocea Mors",
		sub="Ammurapi Shield",
		ammo="Regal Gem",
		head=RELIC.Head,
		body=AF.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Dls. Torque +2",
		waist="Null Belt",
		left_ear="Snotra Earring",
		right_ear="Malignance Earring",
		left_ring={name="Stikini Ring +1", bag="wardrobe1"},
		right_ring={name="Stikini Ring +1", bag="wardrobe2"},
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20',}},
		--[[ main={ name="Crocea Mors", augments={'Path: C',}},
		sub="Ammurapi Shield",
		ammo="Regal Gem",
		head={ name="Viti. Chapeau +3", augments={'Enfeebling Magic duration','Magic Accuracy',}},
		body="Atrophy Tabard +3",
		hands="Leth. Ganth. +3",
		legs={ name="Chironic Hose", augments={'Mag. Acc.+23 "Mag.Atk.Bns."+23','"Drain" and "Aspir" potency +8','MND+1','Mag. Acc.+12',}},
		feet={ name="Vitiation Boots +3", augments={'Immunobreak Chance',}},
		neck={ name="Dls. Torque +2", augments={'Path: A',}},
		waist={ name="Obstin. Sash", augments={'Path: A',}},
		left_ear="Regal Earring",
		right_ear="Snotra Earring",
		left_ring={name="Stikini Ring +1", bag="wardrobe2"},
		right_ring={name="Stikini Ring +1", bag="wardrobe1"},
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, ]]
	}

	-- Skill Based ('Dispel','Aspir','Aspir II','Aspir III','Drain','Drain II','Drain III','Frazzle','Frazzle II','Stun','Poison','Poison II','Poisonga')
	sets.Midcast.Enfeebling.MACC = set_combine(sets.Midcast.Enfeebling, {
		neck="Dls. Torque +2",
		--neck="Null Loop",
		back="Null Shawl",
	})

	 -- Potency Basted ('Paralyze','Paralyze II','Slow','Slow II','Addle','Addle II','Distract','Distract II','Distract III','Frazzle III','Blind','Blind II')
	sets.Midcast.Enfeebling.Potency = set_combine(sets.Midcast.Enfeebling, {
		ammo="Regal Gem", -- 10%
		body=EMPY.Body,
		--[[ ammo="Regal Gem", -- 10%
		body="Lethargy Sayon +3", -- 14%
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, -- 10%
		feet={ name="Vitiation Boots +3", augments={'Immunobreak Chance',}}, -- 10%
		neck={ name="Dls. Torque +2", augments={'Path: A',}}, -- 10% ]]
	})

	-- Duration Based ('Sleep','Sleep II','Sleepga','Sleepga II','Diaga','Dia','Dia II','Dia III','Bio','Bio II','Bio III','Silence','Gravity','Gravity II','Inundation','Break','Breakaga', 'Bind', 'Bind II')
	sets.Midcast.Enfeebling.Duration = set_combine(sets.Midcast.Enfeebling, {
		head=RELIC.Head, -- 15s (3x x 5 merits)
		left_ear="Snotra Earring", -- 10%
		left_ring="Kishar Ring", -- 10%
		--[[ head={ name="Viti. Chapeau +3", augments={'Enfeebling Magic duration','Magic Accuracy',}}, -- 15s (3 seconds x 5 merits)
		hands="Regal Cuffs", --20% swaps out with Saboteur active
		right_ear="Snotra Earring", -- 10%
		left_ring="Kishar Ring", -- 10%
		waist={ name="Obstin. Sash", augments={'Path: A',}}, -- 5%
		neck={ name="Dls. Torque +2", augments={'Path: A',}}, -- 25% ]]
	})

	sets.Enspell = {}

	sets.Saboteur = {hands=EMPY.Hands,}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		neck="Nodens Gorget",
		waist="Siegel Sash",
		--[[ waist="Siegel Sash",
		left_ear="Earthcry Earring", ]]
	})

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, {
		--[[ hands="Regal Cuffs",
		head="Amalric Coif +1" ]]
	})

	-- Spells that require SKILL - RDM only needs +500 skill except Temper II
	sets.Midcast["Temper II"] = set_combine(sets.Midcast.Enhancing, {
		legs=AF.legs,
		waist="Olympus Sash",
		--[[ ammo="Hydrocera",
		head="Befouled Crown",
		hands={ name="Viti. Gloves +3", augments={'Enhancing Magic duration',}},
		legs="Atrophy Tights +3",
		neck="Incanter's Torque",
		waist="Olympus Sash",
		back="Perimede Cape", ]]
	}) -- Max Enhancing 613

	sets.Midcast["Diaga"] = set_combine (sets.Midcast.Enfeebling, sets.TreasureHunter)
	sets.Midcast["Dispelga"] = set_combine (sets.Midcast.Enfeebling, sets.TreasureHunter, {main="Daybreak", neck="Dls. Torque +2"})

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, {
		body=AF.Body,
		legs=EMPY.Legs,
		--[[ head="Amalric Coif +1",
		body="Atrophy Tabard +3",
		legs="Leth. Fuseau +3",
		right_ear={ name="Tuisto Earring", priority=1}, ]]
	})

	sets.Midcast.Nuke = {
		main="Marin Staff +1",
		sub="Enki Strap",
		head=EMPY.Head,
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Sanctity Necklace",
		waist="Acuity Belt +1",
		right_ear="Malignance Earring",
		left_ring="Metamor. Ring +1",
		right_ring="Freke Ring",
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20',}},
		--[[ sub="Ammurapi Shield",
		ammo={ name="Ghastly Tathlum +1", augments={'Path: A',}},
		head="Leth. Chappel +3",
		body="Lethargy Sayon +3",
		hands="Leth. Ganth. +3",
		legs="Leth. Fuseau +3",
		feet="Leth. Houseaux +3",
		neck="Mizu. Kubikazari",
		waist={ name="Acuity Belt +1", augments={'Path: A',}},
		left_ear="Regal Earring",
		right_ear="Malignance Earring",
		left_ring={ name="Metamor. Ring +1", augments={'Path: A',}},
		right_ring="Freke Ring",
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10','Phys. dmg. taken-10%',}}, ]]
	}

	sets.Midcast.Burst = set_combine(sets.Midcast.Nuke, {
		--left_ring="Mujin Band",
		head="Ea Hat",
		body="Ea Houppelande", 
		hands="Bunzi's Gloves",
		neck="Mizu. Kubikazari",
		waist="Acuity Belt +1",
	})

	-- ===================================================================================================================
	--		sets.JA
	-- ===================================================================================================================

	-- Job Abilities
	sets.JA = {}
	sets.JA["Chainspell"] = {body="Vitiation Tabard",--[[ body={ name="Viti. Tabard +3", augments={'Enhances "Chainspell" effect',}} ]]}
	sets.JA["Saboteur"] = {}
	sets.JA["Spontaneity"] = {}
	sets.JA["Stymie"] = {}
	sets.JA["Convert"] = {}
	sets.JA["Composure"] = {}

	sets.Waltz = set_combine(sets.OffenseMode.DT, {
		--[[ ammo="Yamarang", -- 5
		hands="Slither Gloves +1", -- 5 ]]
		legs="Dashing Subligar", -- 10
	}) -- 20% Potency
	
	-- ===================================================================================================================
	--		sets.WS
	-- ===================================================================================================================

	sets.WS = {
		ammo={ name="Coiste Bodhar", augments={'Path: A',}}, 
		head=RELIC.Head,
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands=AF.Hands,
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet=EMPY.Feet,
		neck={ name="Dls. Torque +2", augments={'Path: A',}},
		waist="Sailfi Belt +1",
		left_ear="Brutal Earring",
		right_ear="Moonshade Earring",
		left_ring="Cornelia's Ring",
		right_ring="Ilabrat Ring",
		back={ name="Sucellos's Cape", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
		--[[ ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck={ name="Dls. Torque +2", augments={'Path: A',}},
		waist="Eschan Stone",
		left_ear="Ishvara Earring",
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
		left_ring="Ilabrat Ring",
		right_ring="Epaminondas's Ring",
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','MND+10','Weapon skill damage +10%','Damage taken-5%',}}, ]]
	}

	sets.WS.ACC = {}

	sets.WS.WSD = set_combine(sets.WS, { -- Setup for Capped Attack

	})

	sets.WS.MAB = {
		ammo={ name="Ghastly Tathlum +1", augments={'Path: A',}},
		head=EMPY.Head,
		body=EMPY.Body,
		hands=AF.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Sanctity Necklace",
		waist="Orpheus's Sash",
		left_ear="Malignance Earring",
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
		left_ring="Cornelia's Ring",
		right_ring="Freke Ring",
		back={ name="Sucellos's Cape", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
		--[[ ammo={ name="Ghastly Tathlum +1", augments={'Path: A',}},
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet="Leth. Houseaux +3",
		neck="Sanctity Necklace",
		waist="Orpheus's Sash",
		left_ear="Malignance Earring",
	    right_ear="Regal Earring",
		left_ring="Epaminondas's Ring",
		right_ring="Freke Ring",
		back={ name="Sucellos's Cape", augments={'MND+20','Mag. Acc+20 /Mag. Dmg.+20','MND+10','Weapon skill damage +10%','Damage taken-5%',}}, ]]
	}

	sets.WS.CRIT = { -- Setup for Capped Attack
		--ammo="Fortune Egg",
		head=RELIC.Head,
		body="Ayanmo Corazza +2",
		hands=AF.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Sherida Earring",
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
		left_ring="Cornelia's Ring",
		right_ring="Ilabrat Ring",
		back={ name="Sucellos's Cape", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
		--[[ ammo="Yetshila +1",
		head={ name="Blistering Sallet +1", augments={'Path: A',}},
		body="Ayanmo Corazza +2",
		hands="Malignance Gloves",
		legs="Malignance Tights",
		feet="Thereoid Greaves",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
		right_ear="Sherida Earring",
		left_ring="Hetairoi Ring",
		right_ring="Ilabrat Ring",
		back={ name="Sucellos's Cape", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Crit.hit rate+10','Damage taken-5%',}}, ]]
	}

	sets.WS.RA = set_combine(sets.WS,{

	})

	sets.WS["Seraph Blade"] =  set_combine(sets.WS.MAB, {
		--left_ring="Weather. Ring",
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
	})

	sets.WS["Sanguine Blade"] = set_combine(sets.WS.MAB, {
		--[[ head="Pixie Hairpin +1",
		right_ring="Archon Ring", ]]
	})

	sets.WS["Red Lotus Blade"] = sets.WS.MAB

	sets.WS["Aeolian Edge"] = set_combine(sets.WS.MAB, {
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
	})

	sets.WS["Chant du Cygne"] = sets.WS.CRIT

	sets.WS["Savage Blade"] = sets.WS.WSD

	sets.WS["Black Halo"] = sets.WS.WSD

	sets.TreasureHunter = {
		--[[ ammo="Per. Lucky Egg",
		head="Volte Cap",
	    legs="Volte Hose",
		waist="Chaac Belt", ]]
	}

end

-------------------------------------------------------------------------------------------------------------------
-- DO NOT EDIT BELOW THIS LINE UNLESS YOU NEED TO MAKE JOB SPECIFIC RULES
-------------------------------------------------------------------------------------------------------------------

Enspell_Buff = false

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

	return equipSet
end

-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}
	if buffactive['Saboteur'] and spell.skill == 'Enfeebling Magic' then
		equipSet = sets.Saboteur
	end
	return equipSet
end

-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}
	if not buffactive['Composure'] and spell.name ~=  "Composure" then
		--add_to_chat(8,'Composure is down')
	end
	coroutine.schedule(Enspell_Check,1) -- windower is not firing buff_change correctly with Enspells and has a delay

	if player.status == "Engaged" and Enspell_Buff then
		equipSet = set_combine(equipSet, sets.Enspell)
	end
	return equipSet
end

--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	equipSet = {}
	Enspell_Check()
	return equipSet
end

--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}
	if player.status == "Engaged" and Enspell_Buff then
		equipSet = set_combine(equipSet, sets.Enspell)
	end
	return equipSet
end

--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}
	if player.status == "Engaged" and Enspell_Buff then
		equipSet = set_combine(equipSet, sets.Enspell)
	end
	return equipSet
end

--Function is called when a self command is issued
function self_command_custom(command)

end

-- This function is called when the job file is unloaded
function user_file_unload()

end

function Enspell_Check()
	-- Tier I
	if buffactive["Enfire"] or buffactive["Enwater"] or buffactive["Enthunder"] or buffactive["Enstone"] or buffactive["Enblizzard"] or buffactive["Enaero"] then
		Enspell_Buff = true
		send_command('gs c update auto')
	-- Tier II
	elseif buffactive["Enfire II"] or buffactive["Enwater II"] or buffactive["Enthunder II"] or buffactive["Enstone II"] or buffactive["Enblizzard II"] or buffactive["Enaero II"] then
		Enspell_Buff = true
		send_command('gs c update auto')
	else
		Enspell_Buff = false
	end
end

--Function used to automate Job Ability use
function check_buff_JA()
	buff = 'None'

	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	buff = 'None'

	return buff
end