/// Saves common Flutter UI data classes as JSON and loads them again.
///
/// Saving is done with `toJson()` extension methods, for example
/// `color.toJson()`, loading with `parseXxx()` functions, for example
/// `parseColor(json)`.
library;

export 'src/parse_json.dart';
export 'src/to_json.dart';
