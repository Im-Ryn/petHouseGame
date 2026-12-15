class_name Util
extends RefCounted
## Small helpers shared by UI scripts.


## 12345.6 -> "12,345"
static func format_number(value: float) -> String:
	var n: int = floori(value)
	var digits: String = str(absi(n))
	var out: String = ""
	var count: int = 0
	for i in range(digits.length() - 1, -1, -1):
		out = digits[i] + out
		count += 1
		if count % 3 == 0 and i > 0:
			out = "," + out
	return ("-" if n < 0 else "") + out


## Stretch a control over its whole parent. Call after add_child().
static func fill(control: Control) -> void:
	control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
