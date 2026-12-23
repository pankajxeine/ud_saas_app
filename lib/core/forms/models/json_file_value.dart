class JsonFileValue {
  final String name;
  final String content;
  final Map<String, dynamic> data;
  final int size;

  const JsonFileValue({
    required this.name,
    required this.content,
    required this.data,
    required this.size,
  });

  factory JsonFileValue.fromJson(Map<String, dynamic> json) {
    return JsonFileValue(
      name: json['name'] as String,
      content: json['content'] as String,
      data: Map<String, dynamic>.from(json['data'] as Map),
      size: json['size'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {'name': name, 'content': content, 'data': data, 'size': size};
  }
}
