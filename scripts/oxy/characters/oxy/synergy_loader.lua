local Mod = OxyTheBunny

local synergyList = {
	"brimstone",
	"c_section",
	"chocolate_milk",
	"compound_fracture",
	"crickets_body",
	"cursed_eye",
	"dead_tooth",
	"dr_fetus",
	"evil_eye",
	"explosivo",
	"extra_directionals",
	"eye_of_greed",
	"fire_mind",
	"ghost_pepper_birds_eye",
	"guppy",
	"haemolacria",
	"immaculate_heart",
	"ipecac",
	"isaacs_tears",
	"jacobs_ladder",
	"kidney_stone",
	"lacryphagy",
	"large_zit",
	"lead_pencil",
	"ludovico_technique",
	"moms_knife",
	"moms_wig",
	"mucormycosis",
	"mulligan",
	"mysterious_liquid",
	"neptunus",
	"ocular_rift",
	"parasite",
	"pop",
	"sinus_infection",
	"soy_milk",
	"sulfuric_acid",
	"tech_x",
	"technology_2",
	"technology",
	"terra"
}

for _, path in ipairs(synergyList) do
	Mod.Include("scripts.oxy.characters.oxy.synergies." .. path)
end