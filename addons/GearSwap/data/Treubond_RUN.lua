
--Turin

-- Load and initialize the include file.
include('Mirdain-Include')
include('Global-Binds.lua')

-- Use "gs c food" to use the specified food item 
Food = "Miso Ramen"

BlueNuke = S{'Spectral Floe','Entomb', 'Magic Hammer', 'Tenebral Crush'}
BlueHealing = S{'Magic Fruit'}
BlueSkill = S{'Occultation','Erratic Flutter','Nature\'s Meditation','Cocoon','Barrier Tusk','Metallic Body','Mighty Guard'}
BlueTank = S{'Jettatura','Geist Wall','Blank Gaze','Sheep Song','Sandspin','Healing Breeze'}

-- 'TP','ACC','DT' are standard Default modes.  You may add more and assigne equipsets for them
state.OffenseMode:options('TP','ACC','DT','PDT','MEVA') -- ACC effects WS and TP modes

-- Function used to change pallets based off sub job and modes
function Macro_Sub_Job()
	local macro = 1
	if player.sub_job == "BLU" then
		state.OffenseMode:set('DT')
		--Set you macro pallet for when you are /BLU
		macro = 1
		send_command('wait 2;aset set tanking')
	else
		state.OffenseMode:set('TP')
		--Set you macro pallet for when you are NOT /BLU
		macro = 1
	end
	return macro
end

Buff_Delay = 5 -- Used this to slow down auto buffing
Tank_Delay = 5 -- delays between tanking actions (only used when auto-buffing enabled and target locked on)

--Set to ingame lockstyle and Macro Book/Set
LockStylePallet = "11"
MacroBook = "12"
MacroSet = Macro_Sub_Job()

--Modes for specific to Paladin.  These are defined below in "Weapons".
state.WeaponMode:options('Epeolatry','Naegling','Club','Great Axe','Malignance Sword'--[[ ,'Axe' ]])
state.WeaponMode:set('Epeolatry')

--Enable JobMode for UI.
UI_Name = 'Runes'
UI_Name2 = 'Auto Tank'

--Modes for specific to RUN
state.JobMode:options('None','Fire','Ice','Wind','Earth','Lightning','Water','Light','Dark') -- Modes used to use Rune Enhancement
state.JobMode:set('None')

Runes = {
	Fire = {Name = "Ignis", Description = "[ICE RESISTANCE] and deals [FIRE DAMAGE]"},
	Ice = {Name = "Gelus", Description = "[WIND RESISTANCE] and deals [ICE DAMAGE]"},
	Wind = {Name = "Flabra", Description = "[EARTH RESISTANCE] and deals [WIND DAMAGE]"},
	Earth = {Name = "Tellus", Description = "[LIGHTNING RESISTANCE] and deals [EARTH DAMAGE]"},
	Lightning = {Name = "Sulpor", Description = "[WATER RESISTANCE] and deals [LIGHTNING DAMAGE]"},
	Water = {Name = "Unda", Description = "[FIRE RESISTANCE] and deals [WATER DAMAGE]"},
	Light = {Name = "Lux", Description = "[DARK RESISTANCE] and deals [LIGHT DAMAGE]"},
	Dark = {Name = "Tenebrae", Description = "[LIGHT RESISTANCE] and deals [DARKNESS DAMAGE]"},
	None = {Name = 'None', Description = "None"}
}

jobsetup (LockStylePallet,MacroBook,MacroSet)

-- HP balancing: 3000 HP
-- MP balancing: 950 MP

function get_sets()

    --------------------
    --[ARTIFACT ARMOR]-[AF]
    --------------------    
    AF = {}		--Leave This Empty
    AF.Head	= "Runeist Bandeau +2"
    AF.Body	= "Runeist Coat +2"
    AF.Hands = "Runeist Mitons"
    AF.Legs	= "Runeist Trousers"
    AF.Feet	= "Runeist Bottes"

    --------------------
    --[RELIC ARMOR]-[RELIC]
    --------------------    
    RELIC = {}		--Leave This Empty
    RELIC.Head	= "Futhark Bandeau +3"
    RELIC.Body	= "Futhark Coat"
    RELIC.Hands	= "Futhark Mitons"
    RELIC.Legs	= "Futhark Trousers +2"
    RELIC.Feet	= "Futhark Boots"
    RELIC.Neck  = "Futhark Torque +1"
    --------------------
    --[EMPERYAN ARMOR]-[EMPY]
    --------------------    
    EMPY = {}		--Leave This Empty
    EMPY.Head	= "Erilaz Galea +3"
    EMPY.Body	= "Erilaz Surcoat +2"
    EMPY.Hands	= "Erilaz Gauntlets +2"
    EMPY.Legs	= "Eri. Leg Guards +2"
    EMPY.Feet	= "Erilaz Greaves +2"

	AdhemarJacket = {}
	AdhemarJacket.Accuracy = { name="Adhemar Jacket +1", augments={'DEX+12','AGI+12','Accuracy+20',}}
	AdhemarJacket.FC = { name="Adhemar Jacket +1", augments={'HP+105','"Fast Cast"+10','Magic dmg. taken -4',}}
	
	HerculeanHelm = {}
    HerculeanHelm.Nuke = { name = "Herculean Helm", augments = { 'Mag. Acc.+18 "Mag.Atk.Bns."+18','"Fast Cast"+1','INT+9','Mag. Acc.+9','"Mag.Atk.Bns."+12', } }
    HerculeanHelm.DT = { name = "Herculean Helm", augments = { 'Attack+12', 'Phys. dmg. taken -4%', 'STR+9', 'Accuracy+8', } }
    HerculeanHelm.Refresh = { name = "Herculean Helm", augments = { 'Weapon skill damage +2%','Pet: Accuracy+11 Pet: Rng. Acc.+11','"Refresh"+2', } }
	HerculeanHelm.Reso =  { name="Herculean Helm", augments = {'Accuracy+27','"Triple Atk."+3','STR+3',} }
	
	HerculeanVest = {}
	HerculeanVest.Phalanx = { name="Herculean Vest", augments = {'Chance of successful block +3','Pet: Attack+4 Pet: Rng.Atk.+4','Phalanx +5','Mag. Acc.+10 "Mag.Atk.Bns."+10',}}
    HerculeanVest.CDC  = { name="Herculean Vest", augments={'Accuracy+19 Attack+19','Crit. hit damage +3%','DEX+14','Accuracy+3',}}
	
	AdhemarWrists = {}
	AdhemarWrists.Attack = { name="Adhemar Wrist. +1", augments = {'STR+12','DEX+12','Attack+20',} }
	AdhemarWrists.Accuracy = { name="Adhemar Wrist. +1", augments={'DEX+12','AGI+12','Accuracy+20',} }
	
	HerculeanGloves = {}
    HerculeanGloves.DT = { name = "Herculean Gloves", augments = { 'Accuracy+13', 'Damage taken-3%', 'AGI+1', 'Attack+5', } }
    HerculeanGloves.Refresh = { name = "Herculean Gloves", augments = { 'Spell interruption rate down -1%','"Repair" potency +4%','"Refresh"+2','Accuracy+9 Attack+9','Mag. Acc.+16 "Mag.Atk.Bns."+16', } }
    HerculeanGloves.Crit = { name = "Herculean Gloves", augments = { 'Attack+23', 'Crit. hit damage +4%', 'DEX+8', 'Accuracy+11', } }
    HerculeanGloves.Phalanx = { name="Herculean Gloves", augments={'INT+5','Pet: "Dbl. Atk."+3','Phalanx +4',}}
    HerculeanGloves.PhysicalSpells = { name="Herculean Gloves", augments={'Accuracy+11 Attack+11','"Triple Atk."+2','STR+10','Accuracy+15','Attack+5', } }
	
	HerculeanLegs = {}
    HerculeanLegs.TH = { name = "Herculean Trousers", augments = { 'INT+5','MND+6','"Treasure Hunter"+1','Mag. Acc.+17 "Mag.Atk.Bns."+17', } }
    HerculeanLegs.Phalanx = { name = "Herculean Trousers", augments = { 'Attack+13','Pet: Haste+4','Phalanx +4', } }
	HerculeanLegs.Refresh = { name = "Herculean Trousers", augments = { 'Pet: INT+3','STR+4','"Refresh"+2','Accuracy+19 Attack+19', } }
	
	LustFeet = {}
	LustFeet.STRDEX = { name="Lustra. Leggings +1", augments={'HP+65','STR+15','DEX+15',}}
	LustFeet.STRDA = { name="Lustra. Leggings +1", augments={'Attack+20','STR+8','"Dbl.Atk."+3',}}
	
	HerculeanFeet = {}
	HerculeanFeet.QA = { name = "Herculean Boots", augments = { 'Enmity-2','Crit.hit rate+1','Quadruple Attack +3','Accuracy+20 Attack+20','Mag. Acc.+16 "Mag.Atk.Bns."+16', } }
    HerculeanFeet.TA = { name = "Herculean Boots", augments = { 'Accuracy+14 Attack+14', '"Triple Atk."+4', 'DEX+3', 'Accuracy+2', 'Attack+15' } }
    HerculeanFeet.STP = { name = "Herculean Boots", augments = { '"Conserve MP"+4','MND+9','"Store TP"+8','Accuracy+10 Attack+10','Mag. Acc.+13 "Mag.Atk.Bns."+13', } }
    HerculeanFeet.Idle = { name = "Herculean Boots", augments = { 'Crit. hit damage +1%','STR+10','"Refresh"+2','Accuracy+15 Attack+15','Mag. Acc.+17 "Mag.Atk.Bns."+17', } }
    HerculeanFeet.DTP = { name = "Herculean Boots", augments = { '"Conserve MP"+4','MND+9','"Store TP"+8','Accuracy+10 Attack+10','Mag. Acc.+13 "Mag.Atk.Bns."+13', } }
    HerculeanFeet.DW = { name = "Herculean Boots", augments = { 'Accuracy+3 Attack+3','"Dual Wield"+4','AGI+3','Accuracy+14', } }
    HerculeanFeet.Phalanx = { name = "Herculean Boots", augments = { '"Store TP"+1','INT+10','Phalanx +3','Accuracy+16 Attack+16','Mag. Acc.+19 "Mag.Atk.Bns."+19' } }
    HerculeanFeet.TH = { name="Herculean Boots", augments = { 'Phys. dmg. taken -2%','Pet: Phys. dmg. taken -2%','"Treasure Hunter"+2','Accuracy+16 Attack+16','Mag. Acc.+18 "Mag.Atk.Bns."+18', } }
	
	Ogma = {}
	--Ogma.STP = { name= "Ogma's cape", augments = { 'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%', } }
	--Ogma.Tank = { name= "Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Phys. dmg. taken-10%',}}
	--Ogma.Parry = { name="Ogma's cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Parrying rate+5%', } } 
	Ogma.WSD = { name = "Ogma's Cape", augments = { 'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%'--[[ ,'Phys. dmg. taken-10%', ]] } }
	Ogma.SIR = { name="Ogma's Cape", augments={'Enmity+10','Spell interruption rate down-10%',}}
	Ogma.DA = { name="Ogma's Cape", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dbl.Atk."+10','Phys. dmg. taken-10%',}}
	--Ogma.DA = { name= "Ogma's cape", augments={ 'STR+20','Accuracy+20 Attack+20','STR+10','"Dbl.Atk."+10','Phys. dmg. taken-10%', } }
	--Ogma.FC = { name =  "Ogma's Cape", augments = { 'HP+60','Eva.+20 /Mag. Eva.+20','HP+20','"Fast Cast"+10','Phys. dmg. taken-10%', } }
	--Ogma.Evasion =  { name= "Ogma's Cape", augments={ 'AGI+20','Eva.+20 /Mag. Eva.+20','Evasion+10','Enmity+10','Evasion+15', } }
	--Ogma.Cure =  { name= "Ogma's Cape", augments={ 'MND+20','Eva.+20 /Mag. Eva.+20','HP+20','"Cure" potency +10%','Phys. dmg. taken-10%', } }

	sets.Weapons = {}

	sets.Weapons['Epeolatry'] = {
		main="Epeolatry",
		sub="Utu Grip",
	}

	sets.Weapons['Naegling'] = {
		main="Naegling",
		sub={ name="Loxotic Mace +1", augments={'Path: A',}},
		--sub="Dolichenus",
	}

	--[[ sets.Weapons['Axe'] = {
		main="Dolichenus",
		sub="Naegling",
	} ]]

	sets.Weapons['Great Axe'] = {
		main="Lycurgos",
		sub="Utu Grip",
	}

	sets.Weapons['Club'] = {
		main={ name="Loxotic Mace +1", augments={'Path: A',}},
	}

	sets.Weapons['Malignance Sword'] = {
		main="Malignance Sword",
	}

	sets.Weapons.Shield = {
		sub="Sors Shield",
	}
	sets.Weapons.Sleep = {}

	--Phalanx Master Set--
	sets.Phalanx = {
		head=RELIC.Head,
		body={ name="Herculean Vest", augments={'Blood Pact Dmg.+7','Pet: DEX+3','Phalanx +4','Accuracy+4 Attack+4','Mag. Acc.+5 "Mag.Atk.Bns."+5',}},
		hands={ name="Taeon Gloves", augments={'Phalanx +3',}},
		legs={ name="Taeon Tights", augments={'Phalanx +3',}},
		feet={ name="Taeon Boots", augments={'Phalanx +3',}},
		Ogma.SIR,
	}

	-- Standard Idle set
	sets.Idle = {
		ammo="Yamarang",
		head="Null Masque",
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck = "Warder's Charm +1",
		waist = "Plat. Mog. Belt",
		left_ear="Eabani Earring",
		right_ear="Odnowa Earring +1",
		left_ring="Moonlight Ring",
		right_ring="Murky Ring",
		back=Ogma.DA,
		--[[ ammo="Homiliary", -- 1 Refresh
		head={ name="Nyame Helm", augments={'Path: B',}}, -- 7/7
		body="Erilaz Surcoat +3",
		hands="Erilaz Gauntlets +3", -- 11/11
		legs="Eri. Leg Guards +3", -- 13/13
		feet="Erilaz Greaves +3", -- 11/11
		neck={ name="Futhark Torque +2", augments={'Path: A',}}, -- 7/7
		waist="Plat. Mog. Belt",
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}, priority=1}, -- 3/5
		right_ear="Sanare Earring", -- Upgrade to +1/+2 Earring
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5},
		back={ name="Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Damage taken-5%',}}, -- 5/5 ]]
    } -- 75 PDT / 58 MDT		3571 HP/ 1149 MP

	sets.Idle.PDT = set_combine( sets.Idle, {
		ammo="Staunch Tathlum +1",
		head="Null Masque",
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Warder's Charm +1",
		waist="Plat. Mog. Belt",
		left_ear="Eabani Earring",
		right_ear="Odnowa Earring +1",
		left_ring="Moonlight Ring",
		right_ring="Shadow Ring",
		back=Ogma.DA,
		--[[ neck={ name="Loricate Torque +1", augments={'Path: A',}},
		waist="Flume Belt +1", -- 4/0
		left_ear="Tuisto Earring",
		left_ring={ name="Gelatinous Ring +1", augments={'Path: A',}, priority=4}, -- 7/-1 ]]
	})

	sets.Idle.MEVA = set_combine( sets.Idle, {
		ammo="Yamarang",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Warder's Charm +1",
		waist="Plat. Mog. Belt",
		left_ear="Eabani Earring",
		right_ear="Odnowa Earring +1",
		left_ring="Moonlight Ring",
		right_ring="Murky Ring",
		back=Ogma.DA,
		--[[ ammo="Staunch Tathlum +1",
		neck={ name="Warder's Charm +1", augments={'Path: A',}},
		head="Erilaz Galea +3",
		body="Runeist Coat +3",
		waist="Plat. Mog. Belt",
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}, priority=1}, -- 3/5
		right_ear="Sanare Earring", ]]
	})

	sets.Idle.DT = set_combine( sets.Idle, {
		ammo="Staunch Tathlum +1",
		head="Null Masque",
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		--neck="Warder's Charm +1",
		neck="Loricate Torque +1",
		waist="Plat. Mog. Belt",
		--left_ear="Eabani Earring",
		left_ear="Tuisto Earring",
		right_ear="Odnowa Earring +1",
		left_ring="Moonlight Ring",
		right_ring="Shadow Ring",
		back=Ogma.DA,
		--[[ ammo="Yamarang",
		head="Erilaz Galea +3",
		waist={ name="Plat. Mog. Belt", priority=2},
		left_ear={ name="Tuisto Earring", priority=3},
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5}, ]]
	})

	-- Set is used for midcast during MEVA OffenseMode
	sets.MEVA = {
		ammo="Yamarang",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Warder's Charm +1",
		waist="Plat. Mog. Belt",
		left_ear="Eabani Earring",
		right_ear="Odnowa Earring +1",
		left_ring="Moonlight Ring",
		right_ring="Murky Ring",
		back=Ogma.DA,
		--[[ ammo="Staunch Tathlum +1",
		neck={ name="Warder's Charm +1", augments={'Path: A',}},
		body="Runeist Coat +3",
		hands="Erilaz Gauntlets +3", -- 11/11
		legs="Eri. Leg Guards +3", -- 13/13
		feet="Erilaz Greaves +3", -- 11/11
		waist="Plat. Mog. Belt",
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5},
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}, priority=1}, -- 3/5 ]]
	}

	sets.Idle.TP = set_combine(sets.Idle, {})
	sets.Idle.ACC = set_combine(sets.Idle, {})
	sets.Idle.SB = set_combine(sets.Idle, {})
	sets.Idle.Resting = set_combine(sets.Idle, {})

	-- This gear will be equiped when the player is moving and not engaged
	sets.Movement = {
		left_ring="Shneddick Ring",
		--[[ left_ring={name="Moonlight Ring", bag="wardrobe1"},
		right_ring={name="Moonlight Ring", bag="wardrobe2"},
		legs={ name="Carmine Cuisses +1", augments={'HP+80','STR+12','INT+12',}, priority=1}, ]]
    } -- 73 PDT / 33 MDT		3028 HP / 963 MP

	-- Set to be used if you get 
	sets.Cursna_Received = {
	    --[[ neck="Nicander's Necklace",
	    left_ring={ name="Eshmun's Ring", bag="wardrobe1", priority=2},
		right_ring={ name="Eshmun's Ring", bag="wardrobe2", priority=1},
		waist="Gishdubar Sash", ]]
	}

	sets.Embolden = { --[[ back={ name="Evasionist's Cape", augments={'Enmity+1','"Embolden"+15','"Dbl.Atk."+1',}}, ]]}

	sets.OffenseMode = {
		ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head=EMPY.Head,
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck="Asperity Necklace",
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Sherida Earring",
		right_ear="Telos Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Lehko's Ring",
		back=Ogma.DA,
		--[[ ammo={ name="Coiste Bodhar", augments={'Path: A',}},
		head="Erilaz Galea +3",
		body="Ashera Harness",
		hands="Erilaz Gauntlets +3",
		legs="Eri. Leg Guards +3",
		feet="Erilaz Greaves +3",
		neck={ name="Futhark Torque +2", augments={'Path: A',}, priority=1},
		waist="Windbuffet Belt +1",
		left_ear="Sherida Earring",
		right_ear="Telos Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Epona's Ring",
		back={ name="Ogma's Cape", augments={'HP+60','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Damage taken-5%',}}, ]]
	}

	--DPS set for tanking
	sets.OffenseMode.TP = {
		head="Aya. Zucchetto +2",
		body=AdhemarJacket.Accuracy,
		hands={ name="Herculean Gloves", augments={'AGI+10','Attack+19','Accuracy+20 Attack+20','Mag. Acc.+20 "Mag.Atk.Bns."+20',}},
		feet={ name="Herculean Boots", augments={'Weapon Skill Acc.+8','"Store TP"+2','"Treasure Hunter"+2',}},
		--[[ head="Erilaz Galea +3",
		head={ name="Adhemar Bonnet +1", augments={'DEX+12','AGI+12','Accuracy+20',}},
		hands={ name="Adhemar Wrist. +1", augments={'DEX+12','AGI+12','Accuracy+20',}},
		legs={ name="Samnuha Tights", augments={'STR+10','DEX+10','"Dbl.Atk."+3','"Triple Atk."+3',}}, ]]
	} -- No fucks given

	-- Gear to swap in for ACC when TP
	sets.OffenseMode.ACC = set_combine(sets.OffenseMode, { })

	--Physical Damage Taken set for tanking
	sets.OffenseMode.PDT = set_combine(sets.OffenseMode, {
		head={ name="Nyame Helm", augments={'Path: B',}},
		body="Adamantite Armor",
		hands="Turms Mittens +1",
		neck={ name="Unmoving Collar +1", augments={'Path: A',}},
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		back="Null Shawl",
	}) -- Maintains Capped PDT with some DPS mixed in

	--Magic Evasion set for tanking
	sets.OffenseMode.MEVA = set_combine(sets.Idle.MEVA, {

	}) -- Focus on Magic Evasion with some DPS mixed in

	-- Standard Tanking TP set
	sets.OffenseMode.DT = set_combine(sets.Idle.DT, {	
		ammo="Staunch Tathlum +1",
		head=EMPY.Head,
		body=EMPY.Body,
		hands=EMPY.Hands,
		legs=EMPY.Legs,
		feet=EMPY.Feet,
		neck={ name="Futhark Torque +1", augments={'Path: A',}},
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Sherida Earring",
		right_ear="Telos Earring",
		left_ring="Lehko's Ring",
		right_ring="Moonlight Ring",
		back=Ogma.DA,
		--[[ body="Ashera Harness",
		waist={ name="Sailfi Belt +1", augments={'Path: A',}},
		left_ear="Sherida Earring",
		right_ear="Telos Earring",
		back={ name="Ogma's Cape", augments={'HP+60','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Damage taken-5%',}}, ]]
	})

	-- Set used for hate generation on Job abilities
	sets.Enmity = { -- 23 Epo
		ammo="Sapience Orb", --2
        head=EMPY.Head,
        body="Emet Harness +1", --10
        hands=EMPY.Hands,
        legs=EMPY.Legs,
        feet=EMPY.Feet,
        neck="Moonlight Necklace", --15
        waist="Plat. Mog. Belt",
        left_ear="Cryptic Earring", -- 4
        right_ear="Trux Earring", -- 5
        left_ring="Odium Ring", -- 4
        right_ring="Supershear Ring", -- 5
        back=Ogma.SIR, -- 10
		--[[ ammo="Sapience Orb", -- 2
		head="Erilaz Galea +3",
		body="Erilaz Surcoat +3",
		hands="Erilaz Gauntlets +3",
		legs="Eri. Leg Guards +3", -- 11
		feet="Erilaz Greaves +3", -- 8 
		neck={ name="Unmoving Collar +1", augments={'Path: A',}, priority=2}, -- 10
		waist={ name="Plat. Mog. Belt", priority=1},
		left_ear={ name="Odnowa Earring +1", augments={'Path: A',}, priority=3},
		right_ear={ name="Cryptic Earring", priority=5}, -- 4
		left_ring={ name="Eihwaz Ring", priority=6}, -- 5
		right_ring={name="Moonlight Ring", bag="wardrobe4", priority=2},
		back={ name="Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Damage taken-5%',}}, -- 10 ]]
	} -- 99 Enmity 2884 HP / 840 MP

	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.SIRD = set_combine(sets.Idle.DT, { -- 107
		ammo="Staunch Tathlum +1", -- 11
		head=EMPY.Head, -- 20
		body="Nyame Mail", -- 0
		hands="Regal Gauntlets", -- 10
		legs="Carmine Cuisses +1", -- 20
		feet=EMPY.Feet, -- 0
		neck="Moonlight Necklace", -- 15
		waist="Rumination Sash", -- 10
		left_ear="Odnowa Earring +1", -- 0
		right_ear="Magnetic Earring", -- 8
		left_ring="Murky Ring", -- 3
		right_ring="Meridian Ring", -- 0
		back=Ogma.SIR, -- 10
		--[[ ammo="Staunch Tathlum +1", -- 11
		head="Erilaz Galea +3", -- 20
		hands="Regal Gauntlets", -- 10
		legs={ name="Carmine Cuisses +1", augments={'HP+80','STR+12','INT+12',}}, -- 20
		neck="Moonlight Necklace", -- 15
		waist="Audumbla Sash", -- 10
		back={ name="Ogma's cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','HP+20','"Fast Cast"+10','Spell interruption rate down-10%',}}, -- 10 ]]
	})	-- 104 With Merits

	sets.Precast = {}
	-- Used for Magic Spells

	sets.Precast.FastCast = {
		ammo="Sapience Orb", --2
		head=AF.Head,
		body=EMPY.Body,
		hands={ name="Agwu's Gages", augments={'Path: A',}},
		legs="Aya. Cosciales +2",
		feet={ name="Agwu's Pigaches", augments={'Path: A',}},
		neck="Baetyl Pendant",
		waist="Siegel Sash",
		left_ear="Odnowa Earring +1",
		right_ear="Loquac. Earring",
		left_ring="Kishar Ring",
		right_ring="Murky Ring",
		back=Ogma.SIR,
		--[[ ammo="Sapience Orb", -- 2
		head="Rune. Bandeau +3", -- 14
		body="Erilaz Surcoat +3", -- 13
		hands={ name="Leyline Gloves", augments={'Accuracy+15','Mag. Acc.+15','"Mag.Atk.Bns."+15','"Fast Cast"+3',}}, -- 8
		legs={ name="Futhark Trousers +3", augments={'Enhances "Inspire" effect',}},
		feet={ name="Carmine Greaves +1", augments={'HP+80','MP+80','Phys. dmg. taken -4',}, priority=2}, -- 8
		neck="Voltsurge Torque",
		waist={ name="Plat. Mog. Belt", priority=1},
		right_ear={ name="Etiolation Earring", priority=3},
		left_ear={ name="Tuisto Earring", priority=4},
		left_ring="Kishar Ring", -- 4
		right_ring={ name="Gelatinous Ring +1", augments={'Path: A',}, priority=5},
		back={ name="Ogma's cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','HP+20','"Fast Cast"+10','Spell interruption rate down-10%',}}, -- 10 ]]
	} --65 FC

	sets.Precast.Enhancing = set_combine(sets.Precast.FastCast, {
		legs=RELIC.Legs,
		--[[ legs={ name="Futhark Trousers +3", augments={'Enhances "Inspire" effect',}}, -- 7  (15 - 8) 
		waist="Siegel Sash", -- 8 ]]
	}) -- 80+ FC

	sets.Precast.BlueMagic = set_combine (sets.Precast.FastCast, {})

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, sets.Enmity, sets.SIRD, {})

	-- Enhancing Skill
	sets.Midcast.Enhancing = {
		ammo="Staunch Tathlum +1",
		head=EMPY.Head,
		body="Nyame Mail",
		hands="Regal Gauntlets", -- 10
		--hands=EMPY.Hands,
		legs=RELIC.Legs,
		--legs="Carmine Cuisses +1",
		feet=EMPY.Feet,
		neck="Moonlight Necklace",
		waist="Rumination Sash",
		left_ear="Odnowa Earring +1",
		right_ear="Magnetic Earring",
		left_ring="Moonlight Ring",
		right_ring="Murky Ring",
		back=Ogma.SIR,
		--[[ ammo="Staunch Tathlum +1",
	    head="Erilaz Galea +3",
		body="Runeist Coat +3",
		hands={ name="Regal Gauntlets", priority=2},
		legs={ name="Futhark Trousers +3", augments={'Enhances "Inspire" effect',}},
		feet="Erilaz Greaves +3",
		neck={ name="Warder's Charm +1", augments={'Path: A',}},
		waist="Carrier's Sash",
		left_ear="Tuisto Earring",
		right_ear="Mimir Earring",
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5},
		back={ name="Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Damage taken-5%',}}, -- 5/5 ]]
	}

	-- Elemental
	sets.Midcast.Enhancing.Elemental = set_combine(sets.Midcast.Enhancing, {})

	-- Enhancing Duration on OTHERS
	sets.Midcast.Enhancing.Others = set_combine(sets.Midcast.Enhancing, {})

	-- Status
	sets.Midcast.Enhancing.Status = set_combine(sets.Midcast.Enhancing, {})

	-- Skill
	sets.Midcast.Enhancing.Skill = set_combine(sets.Midcast.Enhancing, {})

	-- Regen Sets
	sets.Midcast.Regen = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast.Refresh = set_combine(sets.Midcast.Enhancing, {})

	sets.Midcast.Cure = {}

	-- Blue Magic
	sets.Midcast.BlueMagic = {}
	sets.Midcast.BlueMagic.Skill = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Nuke = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Healing = set_combine(sets.Midcast.Cure, {})
	sets.Midcast.BlueMagic.ACC = set_combine(sets.Midcast.Enhancing, {})
	sets.Midcast.BlueMagic.Enmity = set_combine(sets.Enmity, {})

	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = set_combine(sets.Midcast.Enhancing, {
		waist="Siegel Sash",
	})

	sets.Midcast["Aquaveil"] = set_combine(sets.Midcast.Enhancing, sets.SIRD, {
		body=AF.Body,
		--body="Runeist Coat +3",
	})

	sets.Midcast["Phalanx"] = set_combine(sets.Midcast.Enhancing, sets.Phalanx --[[ {
		head={ name="Fu. Bandeau +3", augments={'Enhances "Battuta" effect',}}, --7
		neck={ name="Warder's Charm +1", augments={'Path: A',}},
		waist="Carrier's Sash",
		left_ear="Tuisto Earring",
		right_ear={ name="Etiolation Earring", priority=1},
		body="Runeist Coat +3",
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5}, 
	} ]] )

	sets.Midcast["Flash"] = set_combine(sets.Enmity, {
		--[[ neck={ name="Warder's Charm +1", augments={'Path: A',}},
		waist="Carrier's Sash",
		left_ear="Tuisto Earring",
		hands="Erilaz Gauntlets +3",
		body="Runeist Coat +3",
		right_ear={ name="Etiolation Earring", priority=1},
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5}, ]]
	})

	sets.Midcast["Foil"] = set_combine(sets.Enmity, {
		--[[ neck={ name="Warder's Charm +1", augments={'Path: A',}},
		waist="Carrier's Sash",
		left_ear="Tuisto Earring",
		hands="Erilaz Gauntlets +3",
		body="Runeist Coat +3",
		right_ear={ name="Etiolation Earring", priority=1},
		left_ring={name="Moonlight Ring", bag="wardrobe1", priority=4},
		right_ring={name="Moonlight Ring", bag="wardrobe2", priority=5}, ]]
	})

	-- JOB ABILITIES --
	sets.JA = {}
    sets.JA["Elemental Sforzo"] = set_combine(sets.Enmity, { body=RELIC.Body,--[[ body="Futhark Coat +3" ]] })
    --sets.JA["Gambit"] = set_combine(sets.Enmity, { hands=AF.Hands,--[[ hands="Runeist Mitons +3", ]]})
    --sets.JA["Rayke"] = set_combine(sets.Enmity, { body=RELIC.Feet,--[[ feet="Futhark Boots +3" ]] })
    sets.JA["Gambit"] = set_combine(sets.Idle.DT, { hands=AF.Hands, legs="Nyame Flanchard", feet="Nyame Sollerets", neck="Null Loop", --[[ hands="Runeist Mitons +3", ]]})
    sets.JA["Rayke"] = set_combine(sets.Idle.DT, { feet=RELIC.Feet, legs="Nyame Flanchard", neck="Null Loop", --[[ feet="Futhark Boots +3" ]] })
    sets.JA["Liement"] = set_combine(sets.Enmity, { body=RELIC.Body,--[[ body="Futhark Coat +3" ]] })
    sets.JA["One For All"] = sets.Idle
    sets.JA["Valiance"] = set_combine(sets.Enmity, {
		body=AF.Body,
		legs=RELIC.Legs,
		back=Ogma.SIR,
        --[[ body="Runeist Coat +3",
		back={ name="Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Damage taken-5%',}}, -- 5/5
        legs="Futhark Trousers +3" ]]
    })
    sets.JA["Vallation"] = set_combine(sets.Enmity, {
		body=AF.Body,
		legs=RELIC.Legs,
		back=Ogma.SIR,
        --[[ body="Runeist Coat +3",
		back={ name="Ogma's Cape", augments={'HP+60','Eva.+20 /Mag. Eva.+20','Mag. Evasion+10','Enmity+10','Damage taken-5%',}}, -- 5/5
        legs="Futhark Trousers +3" ]]
    })
    sets.JA["Pflug"] = set_combine(sets.Enmity, { feet=AF.Feet, --[[ feet="Runeist Bottes +3" ]] })
    sets.JA["Battuta"] = set_combine(sets.Enmity, { head=RELIC.Head, --[[ head="Futhark Bandeau +3" ]] })
    sets.JA["Vivacious Pulse"] = set_combine(sets.Precast.Divine, { head=EMPY.Head, --[[ head="Erilaz Galea +3" ]] })
    sets.JA["Embolden"] = set_combine(sets.Enmity, sets.Embolden)
    sets.JA["Swordplay"] = set_combine(sets.Enmity, { hands=RELIC.Hands, --[[ hands="Futhark Mitons +3" ]] })
	sets.JA["Provoke"] = sets.Enmity


	--Default WS set base
	sets.WS = {
		ammo="Knobkierrie",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Sherida Earring",
		right_ear={ name="Moonshade Earring", augments={'Accuracy+4','TP Bonus +250',}},
		left_ring="Niqmaddu Ring",
		right_ring="Epaminondas's Ring",
		back=Ogma.WSD,
		--[[ ammo="Knobkierrie",
		head={ name="Nyame Helm", augments={'Path: B',}},
		body={ name="Nyame Mail", augments={'Path: B',}},
		hands={ name="Nyame Gauntlets", augments={'Path: B',}},
		legs={ name="Nyame Flanchard", augments={'Path: B',}},
		feet={ name="Nyame Sollerets", augments={'Path: B',}},
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Sherida Earring",
		right_ear="Odr Earring",
		left_ring="Niqmaddu Ring",
		right_ring="Epaminondas's Ring",
		back={ name="Ogma's Cape", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%','Damage taken-5%',}}, ]]
	}
	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {}
	sets.WS.WSD = {}
	sets.WS.CRIT = {}

	--Great Sword WS
	sets.WS["Hard Slash"] = {}
	sets.WS["Frostbite"] = {}
	sets.WS["Freezebite"] = {}
	sets.WS["Shockwave"] = {}
	sets.WS["Crescent Moon"] = {}
	sets.WS["Sickle Moon"] = {}
	sets.WS["Spinning Slash"] = {}
	sets.WS["Herculean Slash"] = {}
	sets.WS["Resolution"] = {}
	sets.WS["Dimidiation"] = {}

	sets.TreasureHunter = {
		--[[ ammo="Per. Lucky Egg",
		body="Volte Jupon",
		waist="Chaac Belt", ]]
	}

end

-------------------------------------------------------------------------------------------------------------------
-- DO NOT EDIT BELOW THIS LINE UNLESS YOU NEED TO MAKE JOB SPECIFIC RULES
-------------------------------------------------------------------------------------------------------------------


buff_time = os.clock()
tank_time = os.clock()

JA_Delay = os.clock()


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
	equipSet = set_combine(equipSet, Embolden_Check(spell))

	if state.OffenseMode.value == 'MEVA' then
		equipSet = set_combine(equipSet, sets.MEVA)
	end

	return equipSet
end
-- Augment basic equipment sets
function aftercast_custom(spell)
	equipSet = {}

	return equipSet
end
--Function is called when the player gains or loses a buff
function buff_change_custom(name,gain)
	equipSet = {}

	return equipSet
end
--This function is called when a update request the correct equipment set
function choose_set_custom()
	equipSet = {}

	return equipSet
end
--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}

	return equipSet
end
--Function is called when a self command is issued
function self_command_custom(command)

end

--Function used to automate Job Ability use - Checked first
function check_buff_JA()
	buff = 'None'
	if os.clock() - buff_time > Buff_Delay then
		local ja_recasts = windower.ffxi.get_ability_recasts()
		local delay = os.clock() - JA_Delay

		if player.sub_job == 'SAM' then
			if not buffactive['Hasso'] and not buffactive['Seigan'] and ja_recasts[138] == 0 then
				buff = "Hasso"
			end
		end

		if player.sub_job == 'WAR' then
			if not buffactive['Berserk'] and ja_recasts[1] == 0 then
				buff = "Berserk"
			elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
				buff = "Aggressor"
			elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
				buff = "Warcry"
			end
		end

		if buffactive[Runes[state.JobMode.value].Name] == 3 and windower.ffxi.get_player().target_locked then
			if not buffactive['Valiance'] and not buffactive['Vallation'] and not buffactive['Liement'] and ja_recasts[23] == 0 and delay > 3 then
				buff = "Vallation" -- Next Single Target DT and FC
			end
			if not buffactive['Valiance'] and not buffactive['Vallation'] and not buffactive['Liement'] and ja_recasts[113] == 0 then
				buff = "Valiance" -- AoE DT and FC
				JA_Delay = os.clock() -- Need to give Valiance a chance to register before Vallation is used
			end
		end

		--Rune sets
		if Runes[state.JobMode.value].Name ~= "None" then
			if ja_recasts[92] == 0 and buffactive[Runes[state.JobMode.value].Name] ~= 3 then
				buff = Runes[state.JobMode.value].Name
				info(Runes[state.JobMode.value].Description)
			end

		end

		if buff ~= 'None' then
			buff_time = os.clock()
		end
	end
	return buff
end

--Function used to automate Spell use
function check_buff_SP()
	buff = 'None'
	if os.clock() - buff_time > Buff_Delay then
		local sp_recasts = windower.ffxi.get_spell_recasts()

		if not buffactive['Enmity Boost'] and sp_recasts[476] == 0 and player.mp > 100 then
			buff = "Crusade"
		elseif not buffactive['Phalanx'] and sp_recasts[106] == 0 and player.mp > 100 then
			buff = "Phalanx"
		elseif not buffactive['Aquaveil'] and sp_recasts[55] == 0 and player.mp > 100 then
			buff = "Aquaveil"
		elseif not buffactive['Multi Strikes'] and sp_recasts[493] == 0 and player.mp > 36 then
			buff = "Temper"
		elseif not buffactive['Ice Spikes'] and sp_recasts[250] == 0 and player.mp > 16 then
			buff = "Ice Spikes"
		end

		if player.sub_job == "BLU" and player.sub_job_level > 8 then 
			if not buffactive['Defense Boost'] and sp_recasts[547] == 0 and player.mp > 10 then
				buff = "Cocoon"
			end
		end

		if buff ~= 'None' then
			buff_time = os.clock()
		else
			buff = check_tank()
		end
	end
	return buff
end


function check_tank()
	buff = 'None'
	if os.clock() - tank_time > Tank_Delay then
				log('tank check')
		if (player.status == "Engaged" or windower.ffxi.get_player().target_locked) and state.JobMode2.value == "ON" then
			local sp_recasts = windower.ffxi.get_spell_recasts()
			if sp_recasts[112] == 0 and player.mp > 25 then
				buff = "Flash"
			end
			if sp_recasts[840] == 0 and player.mp > 48 then
				buff = "Foil"
			end
		end
	end

	if buff ~= 'None' then
		tank_time = os.clock()
	end
	return buff
end

-- This function is called when the job file is unloaded
function user_file_unload()

end

-- Swaps back when embolden buff is active to extend duration
function Embolden_Check(spell)
	equipSet = {}
	if spell.target.id == player.id then
		if buffactive['Embolden'] then
			equipSet = sets.Embolden
			info('Embolden Set')
		end
	end
	return equipSet
end

function pet_change_custom(pet,gain)
	equipSet = {}
	
	return equipSet
end

function pet_aftercast_custom(spell)
	equipSet = {}

	return equipSet
end

function pet_midcast_custom(spell)
	equipSet = {}

	return equipSet
end