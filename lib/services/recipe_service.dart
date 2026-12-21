import 'package:dio/dio.dart';

import '../core/app_exception.dart';
import '../core/constants.dart';
import '../models/recipe.dart';
import '../models/recipe_page.dart';

/// All network calls of the app live here. Widgets and providers never call
/// Dio directly: they call a method of this class and get either data or an
/// AppException with a message that is ready to show on screen.
class RecipeService {
  /// The constructor accepts an optional Dio so tests can inject a fake one.
  /// BaseOptions holds what EVERY request shares: the base URL, the timeouts
  /// and the headers. That is why the host is never repeated below.
  RecipeService({Dio? dio})
      : _dio = dio ??
            Dio(
              BaseOptions(
                baseUrl: ApiConstants.baseUrl,
                connectTimeout: const Duration(seconds: 15),
                receiveTimeout: const Duration(seconds: 15),
                responseType: ResponseType.json,
                headers: <String, dynamic>{'Accept': 'application/json'},
              ),
            );

  final Dio _dio;

  /// GET /recipes?limit=10&skip=0
  Future<RecipePage> fetchRecipes({int limit = ApiConstants.pageSize, int skip = 0}) async {
    final Response<dynamic> response = await _get(
      '/recipes',
      query: <String, dynamic>{'limit': limit, 'skip': skip},
    );
    return _parsePage(response);
  }

  /// GET /recipes/search?q=pizza&limit=10&skip=0
  Future<RecipePage> searchRecipes(String query, {int limit = ApiConstants.pageSize, int skip = 0}) async {
    final Response<dynamic> response = await _get(
      '/recipes/search',
      query: <String, dynamic>{'q': query, 'limit': limit, 'skip': skip},
    );
    return _parsePage(response);
  }

  /// GET /recipes/tag/{tag}?limit=10&skip=0
  ///
  /// The tag is part of the path, so it must be URL encoded:
  /// "Main course" -> "Main%20course".
  Future<RecipePage> fetchRecipesByTag(String tag, {int limit = ApiConstants.pageSize, int skip = 0}) async {
    final Response<dynamic> response = await _get(
      '/recipes/tag/${Uri.encodeComponent(tag)}',
      query: <String, dynamic>{'limit': limit, 'skip': skip},
    );
    return _parsePage(response);
  }

  /// GET /recipes/{id}
  Future<Recipe> fetchRecipeById(int id) async {
    final Response<dynamic> response = await _get('/recipes/$id');
    final dynamic data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const AppException('Unexpected response from the server.');
    }
    return Recipe.fromJson(data);
  }

  /// GET /recipes/tags -> ["Pizza", "Italian", "Asian", ...]
  Future<List<String>> fetchTags() async {
    final Response<dynamic> response = await _get('/recipes/tags');
    final dynamic data = response.data;
    if (data is! List) {
      return <String>[];
    }
    return data.map((dynamic item) => item.toString()).toList();
  }

  /// POST /recipes/add
  ///
  /// DummyJSON only simulates the call: nothing is stored on the server, it
  /// just answers with the recipe we sent plus a new id.
  Future<Recipe> addRecipe(Map<String, dynamic> body) async {
    final Response<dynamic> response = await _post('/recipes/add', body: body);
    final dynamic data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const AppException('Unexpected response from the server.');
    }
    return Recipe.fromJson(data);
  }

  /// One place that runs a GET and converts every technical DioException into
  /// a readable AppException.
  Future<Response<dynamic>> _get(
    String path, {
    Map<String, dynamic>? query,
  }) async {
    try {
      return await _dio.get<dynamic>(path, queryParameters: query);
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  Future<Response<dynamic>> _post(
    String path, {
    required Map<String, dynamic> body,
  }) async {
    try {
      return await _dio.post<dynamic>(path, data: body);
    } on DioException catch (error) {
      throw AppException(_messageFor(error));
    }
  }

  RecipePage _parsePage(Response<dynamic> response) {
    final dynamic data = response.data;
    if (data is! Map<String, dynamic>) {
      throw const AppException('Unexpected response from the server.');
    }
    return RecipePage.fromJson(data);
  }

  /// Turns the Dio error type into a message a normal user understands.
  String _messageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'The request timed out. Check your internet and try again.';
      case DioExceptionType.connectionError:
        return 'No internet connection. Please check your network.';
      case DioExceptionType.badResponse:
        final int? code = error.response?.statusCode;
        if (code == 404) {
          return 'We could not find that recipe (404).';
        }
        if (code == 401 || code == 403) {
          return 'You are not allowed to do that ($code).';
        }
        if (code != null && code >= 500) {
          return 'The server is having a problem ($code). Please try again later.';
        }
        return 'The request failed ($code). Please try again.';
      case DioExceptionType.cancel:
        return 'The request was cancelled.';
      case DioExceptionType.badCertificate:
        return 'The server certificate is not valid.';
      default:
        // Everything else, including DioExceptionType.unknown, lands here, so a
        // new Dio error type can never crash the app.
        return 'Something went wrong. Please try again.';
    }
  }
}
