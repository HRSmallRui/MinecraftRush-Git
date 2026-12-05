@tool
extends SummonBlock
class_name EnemySummonBlockChapter7


enum EnemyID{
	xx = 0,
	流浪者战士 = 60,
	流浪铁甲 = 61,
	流浪者弓箭手 = 62,
	流浪切割者 = 63,
	流浪者巨魔 = 64,
	冰魔艾塞金 = 65
}

@export var enemy_id: EnemyID = EnemyID.流浪者战士
@export var summon_count:int = 1 ##生成数量
@export var time_interval: float ##生成间隔时间
