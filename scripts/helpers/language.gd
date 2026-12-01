class_name Language
## Language helpers.


## Format a [param number] for the language in use.
static func format_number(number: Variant) -> String:
	return TranslationServer.format_number(
			str(number), TranslationServer.get_locale())


## Get the percentage sign for the language in use.
static func percent_sign() -> String:
	return TranslationServer.get_percent_sign(TranslationServer.get_locale())


## Convert a given float to a percentage.
static func convert_float_to_percentage(n: float) -> String:
	var percentage: float = n * 100
	var s_percentage: String = "%.0f" % percentage
	return "{0}{1}".format([
		Language.format_number(s_percentage),
		Language.percent_sign()
	])
