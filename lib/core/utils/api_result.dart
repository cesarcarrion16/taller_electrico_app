class ApiResult<T> {
  final bool success;
  final String? message;
  final T? data;
  final Map<String, dynamic>? errors;

  ApiResult({required this.success, this.message, this.data, this.errors});

  factory ApiResult.fromJson(
    Map<String, dynamic> json, {
    T Function(dynamic json)? dataParser,
  }) {
    return ApiResult<T>(
      success: json['success'] == true,
      message: json['message']?.toString(),
      data: dataParser != null ? dataParser(json['data']) : json['data'] as T?,
      errors: json['errors'] is Map
          ? Map<String, dynamic>.from(json['errors'])
          : null,
    );
  }
}
