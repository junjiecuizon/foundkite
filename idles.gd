extends RefCounted
# Read local clips only. Rebuild derived, limited-size previews outside the source folder.
var frames = [[],[],[],[],[]]
var status = []
var folder = ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
var ff = "ffmpeg.exe" if OS.get_name()=="Windows" else "ffmpeg"

func _init():
	for hero in preload("res://battle.gd").NAMES:
		var file=folder.path_join(hero+"_Battle_Base_Idle.mp4")
		status.append("Missing" if not FileAccess.file_exists(file) else "Ready")

func load_clip(i):
	if status[i]!="Ready": return
	var name=preload("res://battle.gd").NAMES[i]
	var file=folder.path_join(name+"_Battle_Base_Idle.mp4")
	var cache="user://idle/"+file.md5_text()+"_"+str(FileAccess.get_modified_time(file))+"/"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(cache))
	if not FileAccess.file_exists(cache+"done"):
		var out=[]
		var code=OS.execute(ff,["-nostdin","-v","error","-y","-i",file,"-an","-vf","fps=15,scale=448:320:force_original_aspect_ratio=decrease","-frames:v","90",ProjectSettings.globalize_path(cache+"%03d.png")],out,true)
		if code!=0:
			status[i]="Check FFmpeg"
			print(name," FFmpeg error ",code," ",out)
			return
		var marker=FileAccess.open(cache+"done",FileAccess.WRITE)
		if marker: marker.close()
	for n in range(1,91):
		var fn=cache+("%03d.png"%n)
		if not FileAccess.file_exists(fn): break
		var im=Image.load_from_file(fn)
		if im: frames[i].append(ImageTexture.create_from_image(im))
	status[i]="Idle" if frames[i].size()>0 else "Decode failed"
