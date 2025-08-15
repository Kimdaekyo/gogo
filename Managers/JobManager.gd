# res://Managers/JobManager.gd
extends Node

var jobs: Dictionary = {}

func _ready():
	load_jobs("res://Data/Jobs/") # 경로는 당신의 job .tres 위치에 맞춰 조정


func load_jobs(folder_path: String):
	var dir := DirAccess.open(folder_path)
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if file_name.ends_with(".tres"):
				var job = load(folder_path + "/" + file_name)
				if job is JobData and job.id != "":
					jobs[job.id] = job
					print("✅ 등록된 직업:", job.id)  # ✅ 디버그 추가
				else:
					print("❗등록 실패 - JobData가 아니거나 ID 없음:", file_name)
			file_name = dir.get_next()
		dir.list_dir_end()


func get_job(id: String):
	return jobs.get(id, null)
