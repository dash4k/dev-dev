extends Node

const SCENE_PATH: Dictionary = {
	"bullet": "uid://tw4kjcg1oh58",
	"credit": "uid://cwgc41l4xrpny",
	"loading": "uid://brnqv3jqf1o51",
	"area1": "uid://byhn8mft3ivv4",
	"area2": "uid://gyklbxf438t4",
	"area3": "uid://dy7lcjrdc4fbm",
	"area4": "uid://dxkfi2o2lft02",
	"settings": "uid://bb8vpr6f0oylj",
}

const PLAYER_SFX: Dictionary = {
	"SWORD_STAB" = preload("uid://dcckwwxy3h5il"),
	"SWORD_SWISH" = preload("uid://beh65v4pevad1"),
	"SWORD_CLANG" = preload("uid://ddy6wlo6cpgme"),
	"SWORD_HIT" = preload("uid://8cnodj5bnfby"),
	"PISTOL" = preload("uid://cdc44m201kdwo"),
	"DOUBLE_JUMPING" = preload("uid://cvfl66eif71jf"),
	"JUMPING" = preload("uid://brtgcjk5xqjdy"),
	"LANDING" = preload("uid://7fmqjxu55805"),
	"FLOWER_PICKUP" = preload("uid://psq68px7q56u"),
	"DEATH" = preload("uid://cb2ugltlssc1w"),
}

const BOSS_SFX: Dictionary = {
	"LIGHT_ATTACK_1" = preload("uid://lv307uroawtt"),
	"HEAVY_ATTACK_1" = preload("uid://c2tb7fvcy0yfj"),
	"HEAVY_ATTACK_2" = preload("uid://1hex0epeqexo"),
	"HEAVY_ATTACK_3" = preload("uid://dbvl7vmpqtxb2"),
	"LIGHT_ATTACK_2" = preload("uid://cqevjre5evylf"),
	"LIGHT_ATTACK_3_1" = preload("uid://c6od26mqdkm5p"),
	"LIGHT_ATTACK_3_2" = preload("uid://be0n25yino7c0"),
	"LIGHT_ATTACK_4_1" = preload("uid://br6mmcc1r7lyk"),
	"LIGHT_ATTACK_4_2" = preload("uid://ccrgf2wshn634"),
	"DRINKING" = preload("uid://br7tmy2olfwfv"),
	"UNSHEATHING" = preload("uid://c3k6yncddl2ca"),
	"DEATH" = preload("uid://dtbck3hcuaeyi"),
	"TELEPORT" = preload("uid://xsr2n3pldbev"),
	"VICTORY" = preload("uid://d3urq5qxubkxy"),
	"BATTLE" = preload("uid://bp3kcdxhwwe8k"),
}

const ENEMY_SFX: Dictionary = {
	"rat" = preload("uid://c02jnln5xfpoq"),
	"slime" = preload("uid://dyehlyt48ctdh"),
}
