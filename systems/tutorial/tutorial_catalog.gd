extends RefCounted
const Lesson = preload("res://systems/tutorial/tutorial_lesson.gd")
const LESSONS = [preload("res://resources/tutorial/nila.tres"), preload("res://resources/tutorial/lele.tres"), preload("res://resources/tutorial/bawal.tres")]

static func find(id: String) -> Lesson:
	for lesson in LESSONS:
		if lesson.id == id:
			return lesson
	return null
