return {
	Callbacks = {
		CHAINSAW_APPLY_TEARFLAG_EFFECTS = {
			Args = {{Type = "EntityNPC", Name = "npc"}, {Type = "Vector", Name = "position"}, {Type = "TearFlags", Name = "tearFlags"}, {Type = "EntityEffect", Name = "chainsaw"}, {Type = "number", Name = "damageAmount"}, {Type = "EntityPlayer", Name = "player"}},
			Returns = {{Type = "TearFlags"}}
		},
		CHAINSAW_PRE_HIT_GRID = {
			Args = {{Type = "GridEntity", Name = "gridEnt"}, {Type = "integer", Name = "gridIndex"}, {Type = "EntityEffect", Name = "chainsaw"}},
			Returns = {{Type = "boolean"}}
		},
		CHAINSAW_POST_HIT_GRID = {
			Args = {{Type = "GridEntity", Name = "gridEnt"}, {Type = "integer", Name = "gridIndex"}, {Type = "EntityEffect", Name = "chainsaw"}}
		},
		POST_CHAINSAW_UPDATE = {
			Args = {{Type = "EntityEffect", Name = "chainsaw"}}
		},
		CHAINSAW_ON_ARC_PEAK = {
			Args = {{Type = "EntityEffect", Name = "chainsaw"}, {Type = "TearFlags", Name = "tearFlags"}, {Type = "Vector", Name = "pos"}}
		},
		POST_CHAINSAW_FIRE = {
			Args = {{Type = "Vector", Name = "fireVector"}, {Type = "integer", Name = "fireAmount"}, {Type = "EntityPlayer", Name = "player"}, {Type = "integer", Name = "numFired"}, {Type = "EntityEffect", Name = "chainsaw"}}
		},
		CHAINSAW_GET_EXTRA_SAWS = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "MultiShotParams", Name = "params"}},
			Returns = {{Type = "integer[]"}}
		},
		CHAINSAW_GET_SKIN = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "integer", Name = "subtype"}},
			Returns = {{Type = "string"}}
		},
		CHAINSAW_POST_GET_SKIN = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "integer", Name = "subtype"}, {Type = "string", Name = "spritesheetPath"}},
			Returns = {{Type = "string"}}
		},
		CHAINSAW_CAN_FIRE = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "PlayerChainsawData", Name = "data"}, {Type = "boolean", Name = "isShooting"}, {Type = "boolean", Name = "onCooldown"}},
			Returns = {{Type = "boolean"}}
		},
		POST_TRIGGER_CHAINSAW_FIRED = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "PlayerChainsawData", Name = "data"}, {Type = "Vector", Name = "fireDir"}, {Type = "ChainsawWeapon[]", Name = "chainsaws"}},
		},
		CHAINSAW_GET_MAX_CHARGE = {
			Args = {{Type = "EntityPlayer", Name = "player"}, {Type = "number?", Name = "maxCharge"}},
			Returns = {{Type = "number"}}
		},
	}
}