typedef JsonMap = Map<String, dynamic>;

dynamic readJson(JsonMap json, String snake, [String? camel]) {
  return json[snake] ?? (camel == null ? null : json[camel]);
}

String readString(JsonMap json, String snake, [String? camel]) =>
    (readJson(json, snake, camel) ?? '').toString();

bool readBool(JsonMap json, String key, {bool fallback = true}) =>
    json[key] is bool ? json[key] as bool : fallback;

int readInt(JsonMap json, String key, {int fallback = 0}) =>
    (json[key] as num?)?.toInt() ?? fallback;
