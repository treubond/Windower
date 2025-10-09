
--Mirdain

-- Load and initialize the include file.
include('Mirdain-Include')


--Uses Items Automatically
AutoItem = true

state.OffenseMode:options('MaxDW','TP','DT','ACC','MEVA','BALLSout')
--Set default mode ('MaxDW','TP','DT','ACC','MEVA','BALLSout')
state.OffenseMode:set('MaxDW')



--Modes for specific to Ninja
state.WeaponMode:options('Heshi-kuni','Heshi-Yagu','Relic','TpBonus-Naeg','Naeg-Gleti','Ambu-elemental','Karambit','Aeolian Edge','GK')
state.WeaponMode:set('Heshi-kuni')

elemental_ws = S{'Aeolian Edge', 'Blade: Teki', 'Blade: To','Blade: Chi','Blade: Ei','Blade: Yu'}
UtsusemiSpell = S{'Utsusemi: San','Utsusemi: Ni', 'Utsusemi: Ichi'}


function get_sets()
	--Set the weapon options.  This is set below in job customization section

	-- Weapon setup
	sets.Weapons = {}

	sets.Weapons['Relic'] = {
	    main="Kikoku",
		sub="Kunimitsu",
	}

	sets.Weapons['Heshi-kuni'] = {
	    main="Heishi Shorinken",
		sub="Kunimitsu",
	}	
	sets.Weapons['Heshi-Yagu'] = {
	    main="Heishi Shorinken",
		sub="Yagu Darkblade",
	}	
	
	sets.Weapons['TpBonus-Naeg'] = {
	    main="Naegling",
		sub="Hitaki",	
	}
	sets.Weapons['Naeg-Gleti'] = {
	    main="Naegling",
		sub="Gleti's Knife",
	}

	sets.Weapons['Ambu-elemental'] = {
	    main="Gokotai",
		sub="Kunimitsu",
	}	
	
	
	sets.Weapons['Karambit'] = {
		main="Karambit",
	}

	sets.Weapons['Aeolian Edge'] = {
		main={ name="Malevolence", augments={'INT+10','Mag. Acc.+10','"Mag.Atk.Bns."+10','"Fast Cast"+5',}},
		sub={ name="Malevolence", augments={'INT+9','Mag. Acc.+10','"Mag.Atk.Bns."+9','"Fast Cast"+4',}},
	}
	
	sets.Weapons['GK'] = {
	    main="Kaja Tachi",
		sub="Duplus Grip",
	}
	sets.Weapons.Shield = {
		
	}
	sets.Weapons.Sleep = {
		neck="Vim Torque +1",
	}

	-- Standard Idle set with -DT, Refresh, Regen and movement gear
	sets.Idle = {ammo="Staunch Tathlum",
	head="Null Masque",
    body="Hizamaru Haramaki +2",
    hands="Nyame Gauntlets",
    legs="Nyame Flanchard",
    feet="Nyame Sollerets",
    neck="Elite Royal Collar",
    waist="Null Belt",
    left_ear="Hearty Earring",
    right_ear="Infused Earring",
    left_ring="Sheltered Ring",
    right_ring="Paguroidea Ring",
    back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}},}
	
	sets.Idle.EVA = set_combine(sets.Idle, {})
	sets.Idle.TP = set_combine(sets.Idle, {})
	sets.Idle.ACC = set_combine(sets.Idle, {})
	sets.Idle.DT = set_combine(sets.Idle, {body="Nyame Mail",})
	sets.Idle.PDL = set_combine(sets.Idle, {})
	sets.Idle.SB = set_combine(sets.Idle, {})
	sets.Idle.MEVA = set_combine(sets.Idle, {
		body="Nyame Mail",
		neck="Warder's Charm +1",
		waist="Null Belt",
	})
	sets.Idle.BALLSout = set_combine(sets.Idle, {})
	sets.Idle.MaxDW = set_combine(sets.Idle, {})
	
	
	--Defined below based off time of day
	sets.Movement = {}

	sets.Movement.Day = {
	left_ring="Shneddick Ring",
	}
	sets.Movement.Night = {
	left_ring="Shneddick Ring",

	}
	sets.Movement.Dusk = {
	left_ring="Shneddick Ring",
	}


	-- Set to be used if you get 
	sets.Cursna_Recieved = {
	    neck="Nicander's Necklace",
	    left_ring="Saida Ring",
		right_ring="Purity Ring",
		waist="Gishdubar Sash",
	}

	sets.OffenseMode = {}

	--Base TP set to build off
	sets.OffenseMode.TP = {
		ammo="Happo Shuriken +1",
		head="Adhemar Bonnet +1",
		body="Ashera Harness",
		hands="Adhemar Wrist. +1",
		legs="Mpaca's Hose",
		feet="Ken. Sune-Ate +1",
		neck="Ninja Nodowa +2",
		waist="Sailfi Belt +1",
		left_ear="Mache Earring +1",
		right_ear="Hattori Earring",
		left_ring="Epona's Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dual Wield"+10','Phys. dmg. taken-10%',}},
	}

	sets.OffenseMode.DT = {
		ammo="Happo Shuriken +1",
		head="Hattori Zukin +2",
		body="Nyame Mail",
		hands="Nyame Gauntlets",
		legs="Mpaca's Hose",
		feet="Mpaca's Boots",
		neck="Ninja Nodowa +2",
		waist="Sailfi Belt +1",
		left_ear="Eabani Earring",
		right_ear="Hattori Earring",
		left_ring="Epona's Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}},
	}

  --0% dw
	sets.OffenseMode.BALLSout = {
		ammo="Happo Shuriken +1",
		head="Adhemar Bonnet +1",
		body="Mochizuki chainmail +3",
		hands="Adhemar Wrist. +1",
		legs="Mpaca's Hose",
		feet="Mpaca's Boots",
		neck="Ninja Nodowa +2",
		waist="Reiki Yotai",
		left_ear="Eabani Earring",
		right_ear="Hattori Earring",
		left_ring="Fickblix's Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Store TP"+10','Phys. dmg. taken-10%',}},
}		



   -- 24% dw
	sets.OffenseMode.MaxDW = {
	    ammo="Happo Shuriken +1",
		head="Ryuo Somen +1",
		body="Mochizuki Chainmail +3",
		hands="Adhemar Wrist. +1",
		legs="Mochizuki Hakama +3",
		feet="Hizamaru Sune-Ate +2",
		neck="Ninja Nodowa +2",
		waist="Reiki Yotai",
		left_ear="Eabani Earring",
		right_ear="Suppanomimi",
		left_ring="Fickblix's Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dual Wield"+10','Phys. dmg. taken-10%',}},
}

	sets.OffenseMode.ACC = {
		ammo="Happo Shuriken +1",
		head="Adhemar Bonnet +1",
		body="Mochizuki Chainmail +3",
		hands="Adhemar Wrist. +1",
		legs="Ken. Hakama +1",
		feet="Tatena. Sune. +1",
		neck="Ninja Nodowa +2",
		waist="Reiki Yotai",
		left_ear="Telos Earring",
		right_ear="Eabani Earring",
		left_ring="Chirich Ring +1",
		right_ring="Chirich Ring +1",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','Accuracy+10','"Dual Wield"+10','Phys. dmg. taken-10%',}},
}

	sets.Utsusemi ={}
	--[[ sets.Utsusemi.Midcast = {

		hands="Mochizuki Tekko +3",
    	neck="Magoraga Beads",
		back={ name="Andartia's Mantle", augments={'"Fast Cast"+9',}},
		feet="Hattori Kyahan +2",		
	} ]]
	



	sets.Precast = {}
	-- Used for Magic Spells
	sets.Precast.FastCast = {
    ammo="Sapience Orb",
	head="Herculean Helm",
    body={ name="Adhemar Jacket", augments={'HP+80','"Fast Cast"+7','Magic dmg. taken -3',}},
    hands="Leyline Gloves",
    neck="Voltsurge Torque",
    left_ear="Magnetic Earring",
    right_ear="Loquac. Earring",
    right_ring="Rahab Ring",
	left_ring="Kishar Ring",
	back={ name="Andartia's Mantle", augments={'"Fast Cast"+9',}},
	}
	
	sets.Precast.Utsusemi = {
		neck="Baetyl Pendant",
		--neck="Magoraga Beads", -- 10 FC (+6)
	}
	
	sets.Enmity = { -- Head and Back upgrade slots
    ammo="Sapience Orb",
	head="",
    body="Emet Harness +1",
    hands="Kurys Gloves",
    neck="Moonbeam Necklace",
	legs="Zoar Subligar +1",	
    waist="Kasiri Belt",
    left_ear="Cryptic Earring",
    right_ear="Friomisi Earring",
    right_ring="Eihwaz Ring",
	left_ring="Supershear Ring",
	back="Agema Cape",
	feet="Mochizuki Kyahan +3",
	}

	--Base set for midcast - if not defined will notify and use your idle set for surviability
	sets.Midcast = set_combine(sets.Idle, {
	
	})
	-- Utsusemi Set
	sets.Midcast.Utsusemi = {
		back={ name="Andartia's Mantle", augments={'INT+20','Mag. Acc+20 /Mag. Dmg.+20','Mag. Acc.+10','"Fast Cast"+10',}},
		feet="Hattori Kyahan +1",
	}
	--This set is used as base as is overwrote by specific gear changes (Spell Interruption Rate Down)
	sets.Midcast.SIRD = {
	}
	-- Cure Set
	sets.Midcast.Cure = {}
	-- Enhancing Skill
	sets.Midcast.Enhancing = {
		hands={ name="Mochizuki Tekko +3", augments={'Enh. "Ninja Tool Expertise" effect',}},
	}
	-- High MACC for landing spells
	sets.Midcast.Enfeebling = {
		ammo="Yamarang",
		head="Hattori Zukin +2",
		body="Hattori Ningi +2",
		hands="Hattori Tekko +2",
		legs="Hattori Hakama +2",
		feet="Mochizuki Kyahan +3",
		neck="Null Loop",
		waist="Null Belt",
		left_ear="Friomisi Earring",
		right_ear="Hermetic Earring",
		left_ring="Stikini Ring +1",
		right_ring="Stikini Ring +1",
		back="Null Shawl",
	}
	-- High MAB for spells
	sets.Midcast.Nuke = {
		ammo="Ghastly Tathlum +1",
		head="Mochizuki Hatsuburi +3",
		body="Nyame Mail",
		hands="Hattori Tekko +2",
		legs="Nyame Flanchard",
		feet="Nyame Sollerets",
		neck="Sibyl Scarf",
		waist="Skrymir Cord",
		left_ear="Friomisi Earring",
		right_ear="Hermetic Earring",
		left_ring="Stikini Ring +1",
		right_ring="Acumen Ring",
		back={ name="Andartia's Mantle", augments={'INT+20','Mag. Acc+20 /Mag. Dmg.+20','"Mag.Atk.Bns."+10','Spell interruption rate down-10%',}},
	}

	-- Specific gear for spells
	sets.Midcast["Stoneskin"] = {waist="Siegel Sash",}
	--sets.Midcast["Utsusemi: Ichi"] = sets.Utsusemi.Midcast
	--sets.Midcast["Utsusemi: Ni"] = sets.Utsusemi.Midcast
	--sets.Midcast["Utsusemi: San"] = sets.Utsusemi.Midcast

	sets.JA = {}
	sets.JA["Futae"] = {hands= "Hattori Tekko +2"} --hands="Hattori Tekko"
	sets.JA["Berserk"] = {}
	sets.JA["Warcry"] = {}
	sets.JA["Defender"] = {}
	sets.JA["Aggressor"] = {}
	sets.JA["Provoke"] = sets.Enmity
	sets.JA["Mijin Gakure"] = {legs="Mochizuki Hakama +3"}
	sets.JA["Issekigan"] = {}
	sets.JA["Mikage"] = {}
	sets.JA["Innin"] = {head= "Hattori Zukin +2"}
	sets.JA["Yonin"] = {legs= "Hattori Hakama +2"}
	--Default WS set base
	sets.WS = set_combine(sets.OffenseMode.TP, {


	})

	sets.WS.WSD = {
		ammo="Oshasha's Treatise",
		head="Hachiya Hatsuburi +2",
		body="Hattori Ningi +2",
		hands="Mochizuki Tekko +3",
		legs="Mochizuki hakama +3",
	    feet="Hattori Kyahan +2",
		neck="Fotia Gorget",
		waist="Sailfi Belt +1",
		left_ear="Moonshade",
		right_ear="Odr Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
}

	--This set is used when OffenseMode is ACC and a WS is used (Augments the WS base set)
	sets.WS.ACC = {	    
		ammo="Happo Shuriken +1",
		head="Adhemar Bonnet +1",
		body="Mochizuki Chainmail +3",
		hands="Adhemar Wrist. +1",
		legs="Ken. Hakama +1",
		feet="Tatena. Sune. +1",
		neck="Ninja Nodowa +2",
		waist="Reiki Yotai",
		left_ear="Telos Earring",
		right_ear="Eabani Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}},
	}
	sets.WS.CRIT = {
		ammo="Yetshila +1",
		head="Blistering Sallet +1",
		body="Ken. Samue +1",
		hands="Ryuo Tekko +1",
		legs="Mochizuki hakama +3",
	    feet="Hattori Kyahan +2",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Moonshade Earring",
		right_ear="Odr Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}},
	}
	sets.WS.MAB = {
		ammo="Seething Bomblet +1",
		head="Mochi. Hatsuburi +3",
		body="Nyame Mail",
		hands="Nyame Gauntlets",
		legs="Nyame Flanchard",
		feet="Nyame Sollerets",
		neck="Sibyl Scarf",
		waist="Skrymir Cord",
		left_ear="Friomisi Earring",
		right_ear="Hecate's Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
	}


	--WS Sets
	sets.WS["Blade: Rin"] = sets.WS.CRIT
	sets.WS["Blade: Retsu"] = sets.WS.WSD
	sets.WS["Blade: Teki"] = sets.WS.MAB
	sets.WS["Blade: To"] = sets.WS.MAB
	sets.WS["Blade: Chi"] = {
		ammo="Seething Bomblet +1",
		head="Mochi. Hatsuburi +3",
		body="Nyame Mail",
		hands="Nyame Gauntlets",
		legs="Nyame Flanchard",
		feet="Nyame Sollerets",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Friomisi Earring",
		right_ear="Moonshade Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
	}
	
	
	
	
	sets.WS["Blade: Ei"] = set_combine(sets.WS.MAB, {head="Pixie Hairpin +1", left_ring="Archon Ring"})
	sets.WS["Blade: Jin"] = sets.WS.CRIT
	sets.WS["Blade: Ten"] = {
		ammo="Seething Bomblet +1",
		head="Hachi. Hatsu. +2",
		body="Hattori Ningi +2",
		hands="Mochizuki Tekko +3",
		legs="Mochizuki hakama +3",
	    feet="Hattori Kyahan +2",
		neck="Ninja Nodowa +2",
		waist="Sailfi Belt +1",
		left_ear="Moonshade",
		right_ear="Mache Earring +1",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
}


	sets.WS["Blade: Ku"] =  {
		ammo="Oshasha's Treatise",
		head="Mpaca's Cap",
		body="Ken. Samue +1",
		hands="Adhemar Wristbands +1",
		legs="Mpaca's Hose",
	    feet="Hattori Kyahan +2",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Moonshade Earring",
		right_ear="Mache Earring +1",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
}


	sets.WS["Blade: Kamu"] = sets.WS.WSD
	sets.WS["Blade: Yu"] = sets.WS.MAB
	sets.WS["Aeolian Edge"] = sets.WS.MAB	
	
	sets.WS["Blade: Metsu"] =  {
		ammo="Seething Bomblet +1",
		head="Hachiya Hatsuburi +2",
		body="Mpaca's Doublet",
		hands="Hattori Tekko +2",
		legs="Mochizuki hakama +3",
	    feet="Hattori Kyahan +2",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Mache Earring +1",
		right_ear="Mache Earring +1",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}},
}
	sets.WS["Blade: Hi"] =  {
	    ammo="Yetshila +1",
		head="Blistering Sallet +1",
		body="Hattori Ningi +2",
		hands="Ryuo Tekko +1",
		legs="Mpaca's Hose",
	    feet="Hattori Kyahan +2",
		neck="Ninja Nodowa +2",
		waist="Fotia Belt",
		left_ear="Moonshade Earring",
		right_ear="Odr Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'AGI+20','Accuracy+20 Attack+20','AGI+10','Weapon skill damage +10%',}},
	}
	sets.WS["Blade: Shun"] = {
		ammo="Coiste Bodhar",
		head="Mpaca's Cap",
		body="Ken. Samue +1",
		hands="Adhemar Wristbands +1",
		legs="Mpaca's Hose",
	    feet="Hattori Kyahan +2",
		neck="Ninja Nodowa +2",
		waist="Fotia Belt",
		left_ear="Moonshade Earring",
		right_ear="Hattori Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}},
}

	sets.WS["Savage Blade"] = {
		ammo="Oshasha's Treatise",
		head="Mpaca's Cap",
		body="Mpaca's Doublet",
		hands="Mpaca's Gloves",
		legs="Mochizuki hakama +3",
	    feet="Hattori Kyahan +2",
		neck="Ninja Nodowa +2",
		waist="Sailfi Belt +1",
		left_ear="Moonshade Earring",
		right_ear="Hattori Earring",
		left_ring="Sroda Ring",
		right_ring="Gere Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
}

	sets.WS["Sanguine Blade"] = {
		ammo="Seething Bomblet +1",
    head="Nyame Helm",
    body="Nyame Mail",
    hands="Nyame Gauntlets",
    legs="Nyame Flanchard",
    feet="Nyame Sollerets",
		neck="Sanctity Necklace",
		waist="Eschan Stone",
		left_ear="Friomisi Earring",
		right_ear="Moonshade Earring",
		left_ring="Archon Ring",
		right_ring="Acumen Ring",
		back="Toro Cape",
	}

	sets.WS["Evisceration"] = {
    ammo="Yetshila +1",
    head="Hachiya Hatsuburi +2",
    neck="Fotia Gorget",
    ear1="Odr Earring",
    ear2="Moonshade Earring",
    body="Hattori Ningi +2",
    hands="Ryuo Tekko +1",
    ring1="Begrudging Ring",
    ring2="Regal Ring",
    waist="Fotia Belt",
    legs="Mpaca's Hose",
    feet="Ken. Sune-Ate +1",
	back={ name="Andartia's Mantle", augments={'DEX+20','Accuracy+20 Attack+20','DEX+10','Weapon skill damage +10%',}},
	}


	sets.WS["Asuran Fists"] = {
	    ammo="Oshasha's Treatise",
		head="Ken. Jinpachi",
		body="Ken. Samue +1",
		hands="Ken. Tekko",
		legs="Ken. Hakama +1",
	    feet="Hattori Kyahan +2",
		neck="Fotia Gorget",
		waist="Fotia Belt",
		left_ear="Moonshade Earring",
		right_ear="Odr Earring",
		left_ring="Ilabrat Ring",
		right_ring="Regal Ring",
		back={ name="Andartia's Mantle", augments={'STR+20','Accuracy+20 Attack+20','STR+10','Weapon skill damage +10%',}},
	}

	sets.TreasureHunter = {
		ammo="Perfect Lucky Egg",
		feet="Herculean Boots",
        head="Herculean Helm",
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
	if UtsusemiSpell:contains(spell.name) then
		set_combine(sets.Precast.FastCast, {"body=Mochi. Chainmail +3"})
	end
	return equipSet
end
-- Augment basic equipment sets
function midcast_custom(spell)
	equipSet = {}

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
	NIN_Movement()
	return equipSet
end
--Function is called when the player changes states
function status_change_custom(new,old)
	equipSet = {}
	return equipSet
end
--Function is called by the gearswap command
function self_command_custom(command)

end


-- This function is called when the job file is unloaded
function user_file_unload()

end

function check_buff_JA()
	buff = 'None'
	local ja_recasts = windower.ffxi.get_ability_recasts()
	if player.sub_job == 'WAR' then
		if not buffactive['Berserk'] and ja_recasts[1] == 0 then
			buff = "Berserk"
		elseif not buffactive['Aggressor'] and ja_recasts[4] == 0 then
			buff = "Aggressor"
		elseif not buffactive['Warcry'] and ja_recasts[2] == 0 then
			buff = "Warcry"
		elseif not buffactive['Issekigan'] and ja_recasts[57] == 0 then
			buff = "Issekigan"
		
		end
	end
	return buff
end

function check_buff_SP()
	buff = 'None'
	--local sp_recasts = windower.ffxi.get_spell_recasts()
	return buff
end

--used to register the time change to equip correct feet
windower.register_event('time change', function(time)
     NIN_Movement()
end)

function NIN_Movement ()
	if world.time >= 17*60 or world.time <= 7*60 then
		if world.time >= (18*60) or world.time <= (6*60) then
			sets.Movement = set_combine(sets.Movement, sets.Movement.Night)
			log('Night Feet')
		else
			sets.Movement = set_combine(sets.Movement, sets.Movement.Dusk)
			log('Dusk Feet')
		end
	else
		sets.Movement = set_combine(sets.Movement, sets.Movement.Day)
		log('Day Feet')
	end
end