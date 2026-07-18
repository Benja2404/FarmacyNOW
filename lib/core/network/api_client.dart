import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../constants/app_constants.dart';

class ApiClient {
  late Dio _dio;
  final Logger _logger = Logger();
  String? _bearerToken;

  ApiClient() {
    _initializeDio();
  }

  void _initializeDio() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: AppConstants.apiTimeout,
        receiveTimeout: AppConstants.apiTimeout,
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    // Interceptor para logging
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          final fullUrl = '${options.baseUrl}${options.path}';
          _logger.i('REQUEST[${options.method}] => URL: $fullUrl');
          _logger.d('HEADERS: ${options.headers}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.i(
            'RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}',
          );
          return handler.next(response);
        },
        onError: (error, handler) {
          final res = error.response;
          _logger.e('ERROR[${res?.statusCode}] => PATH: ${error.requestOptions.path}');
          if (res != null) {
            _logger.e('ERROR DATA: ${res.data}');
            
            // Detect token verification failure
            final errorData = res.data;
            if (res.statusCode == 400 && 
                errorData is Map && 
                errorData['detail']?.toString().contains('idToken') == true) {
              _logger.w('TOKEN EXPIRED OR INVALID: Redirecting to login might be needed');
              // Optional: Trigger a stream/event to notify AuthBloc
            }
          }
          return handler.next(error);
        },
      ),
    );
  }

  Dio get dio => _dio;

  void setBearerToken(String? token) {
    _bearerToken = token;
  }

  Future<Response> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
        options: _mergeAuthOptions(options),
        cancelToken: cancelToken,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  Future<Response> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _mergeAuthOptions(options),
        cancelToken: cancelToken,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  Future<Response> put(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.put(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _mergeAuthOptions(options),
        cancelToken: cancelToken,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  Future<Response> delete(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await _dio.delete(
        path,
        data: data,
        queryParameters: queryParameters,
        options: _mergeAuthOptions(options),
        cancelToken: cancelToken,
      );
      return response;
    } on DioException {
      rethrow;
    }
  }

  Options _mergeAuthOptions(Options? options) {
    final headers = <String, dynamic>{
      if (options?.headers != null) ...options!.headers!,
      if (_bearerToken != null && _bearerToken!.isNotEmpty)
        'Authorization': 'Bearer $_bearerToken',
    };

    return (options ?? Options()).copyWith(headers: headers);
  }
}
