import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shopperz/main.dart';
import 'package:shopperz/utils/api_list.dart';

class _CachedResponse {
  final Response response;
  final DateTime expiry;
  _CachedResponse(this.response, this.expiry);
  bool get isValid => DateTime.now().isBefore(expiry);
}

class AppServer {
  // Single shared Dio instance with persistent HTTP Keep-Alive connection pool
  static final Dio sharedDio = _createSharedDio();

  // Single shared http.Client with persistent Keep-Alive sockets
  static final http.Client sharedHttpClient = http.Client();

  // Layer 1: In-memory GET cache (60s TTL) + in-flight deduplication
  static final Map<String, _CachedResponse> _getCache = {};
  static final Map<String, Future<dynamic>> _inFlight = {};

  static const Duration _memoryTtl = Duration(minutes: 3);
  static const Duration _diskTtl = Duration(minutes: 15);
  static const String _diskPrefix = 'api_swr_';

  static const List<String> _cacheableSegments = [
    '/api/frontend/slider',
    '/api/frontend/product-category',
    '/api/frontend/product-section',
    '/api/frontend/promotion',
    '/api/frontend/product-brand',
    '/api/frontend/setting',
    '/api/frontend/language',
    '/api/frontend/country-code',
    '/api/frontend/page',
    '/api/frontend/outlet',
    '/api/frontend/product/flash-sale-products',
    '/api/frontend/product/popular-products',
    '/api/frontend/product/show/',
    '/api/frontend/product/related-products/',
    '/api/frontend/product/initial-variation/',
    '/api/frontend/country-state-city/',
  ];

  // Core Home/Bootstrap & Product endpoints persisted to disk for instant <2ms load
  static const List<String> _diskPersistSegments = [
    '/api/frontend/slider',
    '/api/frontend/product-category',
    '/api/frontend/product-section',
    '/api/frontend/promotion',
    '/api/frontend/product-brand',
    '/api/frontend/setting',
    '/api/frontend/language',
    '/api/frontend/country-code',
    '/api/frontend/product/flash-sale-products',
    '/api/frontend/product/popular-products',
    '/api/frontend/product/show/',
    '/api/frontend/product/initial-variation/',
    '/api/frontend/product/related-products/',
    '/api/frontend/country-state-city/',
  ];

  static Dio _createSharedDio() {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        sendTimeout: const Duration(seconds: 15),
        followRedirects: true,
        validateStatus: (status) => status != null && status < 500,
        headers: const {
          'Accept-Encoding': 'gzip',
          'Connection': 'keep-alive',
        },
      ),
    );
    dio.httpClientAdapter = IOHttpClientAdapter(
      createHttpClient: () {
        final client = HttpClient()
          ..maxConnectionsPerHost = 12
          ..idleTimeout = const Duration(seconds: 30)
          ..autoUncompress = true
          ..connectionTimeout = const Duration(seconds: 10);
        return client;
      },
    );
    return dio;
  }

  static bool _isCacheable(String endPoint) {
    for (final seg in _cacheableSegments) {
      if (endPoint.contains(seg)) return true;
    }
    return false;
  }

  static bool _isDiskCacheable(String endPoint) {
    for (final seg in _diskPersistSegments) {
      if (endPoint.contains(seg)) return true;
    }
    return false;
  }

  static void clearCache() {
    _getCache.clear();
    try {
      final keys = box.getKeys<Iterable<String>>().toList();
      for (final k in keys) {
        if (k.startsWith(_diskPrefix)) {
          box.remove(k);
        }
      }
    } catch (_) {}
  }

  static String _cacheKey(
      String endPoint, Map<String, dynamic>? query, bool hasToken) {
    final q = query == null || query.isEmpty ? '' : query.toString();
    return '$endPoint|$q|${hasToken ? 'auth' : 'pub'}';
  }

  static Response? _readDiskCache(String key, String endPoint) {
    try {
      final raw = box.read<String>('$_diskPrefix${key.hashCode}');
      if (raw == null || raw.isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final ts = decoded['ts'] as int?;
      if (ts == null) return null;
      final cachedAt = DateTime.fromMillisecondsSinceEpoch(ts);
      if (DateTime.now().difference(cachedAt) > _diskTtl) return null;
      return Response(
        requestOptions: RequestOptions(path: endPoint),
        statusCode: 200,
        data: decoded['data'],
      );
    } catch (_) {
      return null;
    }
  }

  static void _writeDiskCache(String key, dynamic data) {
    try {
      final payload = jsonEncode({
        'ts': DateTime.now().millisecondsSinceEpoch,
        'data': data,
      });
      // Guard against oversized payloads (> 400 KB) to keep GetStorage blazing fast
      if (payload.length < 400000) {
        box.write('$_diskPrefix${key.hashCode}', payload);
      }
    } catch (_) {}
  }

  getRequest(
      {required String endPoint,
      required Map<String, dynamic>? headers,
      Map<String, dynamic>? queryParameters,
      bool forceRefresh = false}) async {
    final hasToken = headers != null &&
        (headers['Authorization'] != null || headers['authorization'] != null);
    final cacheable = !forceRefresh && _isCacheable(endPoint);
    final diskEligible = cacheable && _isDiskCacheable(endPoint);
    final key = _cacheKey(endPoint, queryParameters, hasToken);

    if (cacheable) {
      // Layer 1: RAM cache (<1ms)
      final cached = _getCache[key];
      if (cached != null && cached.isValid) {
        return cached.response;
      }

      // Layer 2: Persistent Disk SWR cache (~2ms instant cold-start hit + silent refresh)
      if (diskEligible) {
        final diskRes = _readDiskCache(key, endPoint);
        if (diskRes != null) {
          _getCache[key] =
              _CachedResponse(diskRes, DateTime.now().add(_memoryTtl));
          unawaited(_fetchNetwork(
              endPoint, headers, queryParameters, key, true, true));
          return diskRes;
        }
      }

      // Layer 3: In-flight deduplication
      final existing = _inFlight[key];
      if (existing != null) {
        return await existing;
      }
    }

    return await _fetchNetwork(
        endPoint, headers, queryParameters, key, cacheable, diskEligible);
  }

  Future<dynamic> _fetchNetwork(
    String endPoint,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParameters,
    String key,
    bool cacheable,
    bool diskEligible,
  ) async {
    final existing = _inFlight[key];
    if (cacheable && existing != null) {
      return await existing;
    }

    final future = () async {
      try {
        final res = await sharedDio.get(
          endPoint,
          options: Options(headers: headers),
          queryParameters: queryParameters,
        );
        if (cacheable && res.statusCode == 200) {
          _getCache[key] =
              _CachedResponse(res, DateTime.now().add(_memoryTtl));
          if (diskEligible) {
            _writeDiskCache(key, res.data);
          }
        }
        return res;
      } on DioException catch (e) {
        if (e.response != null) {
          final statusCode = e.response!.statusCode;
          return Left('Error $statusCode');
        } else {
          return const Left('No Internet');
        }
      } catch (e) {
        return Left('Error: $e');
      } finally {
        _inFlight.remove(key);
      }
    }();

    if (cacheable) {
      _inFlight[key] = future;
    }
    return await future;
  }

  getRequestNoToken(
      {required String endPoint,
      Map<String, dynamic>? queryParameters,
      bool forceRefresh = false}) async {
    return getRequest(
      endPoint: endPoint,
      headers: _getHttpHeadersNotToken(),
      queryParameters: queryParameters,
      forceRefresh: forceRefresh,
    );
  }

  postRequest(
      {required String endPoint,
      Map<String, dynamic>? queryParameters,
      Map<String, dynamic>? headers,
      Object? body}) async {
    try {
      final res = await sharedDio.post(
        endPoint,
        options: Options(headers: headers),
        queryParameters: queryParameters,
        data: body,
      );
      if (endPoint.contains('/auth/') || endPoint.contains('/wishlist')) {
        clearCache();
      }
      return res;
    } on DioException catch (e) {
      if (e.response != null) {
        final statusCode = e.response!.statusCode;
        return Left('Error $statusCode');
      } else {
        return const Left('No Internet');
      }
    } catch (e) {
      return Left('Error: $e');
    }
  }

  httpPost({
    required String endPoint,
    Object? body,
    Map<String, String>? headers,
  }) async {
    try {
      return await sharedHttpClient
          .post(
            Uri.parse(endPoint),
            body: body,
            headers: {
              "Accept": "application/json",
              "Accept-Encoding": "gzip",
              "Access-Control-Allow-Origin": "*",
              "x-api-key": ApiList.licenseCode.toString(),
              'authorization': 'Bearer ${box.read('token')}'
            },
          )
          .timeout(const Duration(seconds: 15));
    } catch (e) {
      return Left('Error: $e');
    }
  }

  multipartRequest(endPoint, filepath) async {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json, text/plain, */*",
      "Access-Control-Allow-Origin": "*",
      "x-api-key": ApiList.licenseCode.toString(),
      'Authorization': token
    };

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endPoint!))
        ..headers.addAll(headers)
        ..files.add(await http.MultipartFile.fromPath('image', filepath!));

      return await sharedHttpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      return null;
    }
  }

  multipartRequestReviewUpdate(endPoint, filepath) async {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json, text/plain, */*",
      "Access-Control-Allow-Origin": "*",
      "x-api-key": ApiList.licenseCode.toString(),
      'Authorization': token
    };

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endPoint!))
        ..headers.addAll(headers);

      request.files.add(http.MultipartFile(
          'image',
          File(filepath!.path).readAsBytes().asStream(),
          File(filepath!.path).lengthSync(),
          filename: filepath!.path.split("/").last));

      return await sharedHttpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      return null;
    }
  }

  multipartRequestForReview(
      endPoint, List<File?>? images, productId, star, review) async {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json, text/plain, */*",
      "Access-Control-Allow-Origin": "*",
      "x-api-key": ApiList.licenseCode.toString(),
      'Authorization': token
    };

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endPoint!))
        ..headers.addAll(headers);

      if (images != null && images.isNotEmpty) {
        for (var i = 0; i < images.length; i++) {
          request.files.add(http.MultipartFile(
              'images[]',
              File(images[i]!.path).readAsBytes().asStream(),
              File(images[i]!.path).lengthSync(),
              filename: images[i]!.path.split("/").last));
        }
      }

      request.fields['product_id'] = productId;
      request.fields['review'] = review;
      request.fields['star'] = star;

      return await sharedHttpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      return null;
    }
  }

  multipartRequestForReturn(endPoint, List<File?>? images, orderId,
      returnReasonId, orderSerialNo, jsonFile, note) async {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = {
      "Content-Type": "application/json",
      "Accept": "application/json, text/plain, */*",
      "Access-Control-Allow-Origin": "*",
      "x-api-key": ApiList.licenseCode.toString(),
      'Authorization': token
    };

    try {
      final request = http.MultipartRequest('POST', Uri.parse(endPoint!))
        ..headers.addAll(headers);

      if (images != null && images.isNotEmpty) {
        for (var i = 0; i < images.length; i++) {
          request.files.add(http.MultipartFile(
              'image[]',
              File(images[i]!.path).readAsBytes().asStream(),
              File(images[i]!.path).lengthSync(),
              filename: images[i]!.path.split("/").last));
        }
      }

      request.fields['order_id'] = orderId.toString();
      request.fields['note'] = note.toString();
      request.fields['return_reason_id'] = returnReasonId.toString();
      request.fields['order_serial_no'] = orderSerialNo.toString();
      request.fields['products'] = jsonFile.toString();

      return await sharedHttpClient
          .send(request)
          .timeout(const Duration(seconds: 30));
    } catch (error) {
      return null;
    }
  }

  static String? bearerToken;

  static initClass({String? token}) {
    final box = GetStorage();
    return bearerToken = box.read('token');
  }

  getRequestWithoutToken({required String endPoint}) async {
    try {
      return await sharedHttpClient
          .get(Uri.parse(endPoint), headers: _getHttpHeadersNotToken())
          .timeout(const Duration(seconds: 15));
    } catch (error) {
      return null;
    }
  }

  postRequestWithToken({String? endPoint, String? body}) async {
    try {
      return await sharedHttpClient
          .post(Uri.parse(endPoint!),
              headers: getHttpHeadersWithToken(), body: body)
          .timeout(const Duration(seconds: 15));
    } catch (error) {
      return null;
    }
  }

  putRequest({String? endPoint, String? body}) async {
    try {
      return await sharedHttpClient
          .put(Uri.parse(endPoint!), headers: _getHttpHeaders(), body: body)
          .timeout(const Duration(seconds: 15));
    } catch (error) {
      return null;
    }
  }

  deleteRequest({String? endPoint, headers}) async {
    try {
      return await sharedHttpClient
          .delete(Uri.parse(endPoint!), headers: headers)
          .timeout(const Duration(seconds: 15));
    } catch (error) {
      return null;
    }
  }

  static Map<String, String> _getHttpHeaders() {
    Map<String, String> headers = <String, String>{};
    headers['Authorization'] = initClass();
    headers['x-api-key'] = ApiList.licenseCode.toString();
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = "application/json, text/plain, */*";
    headers['Accept-Encoding'] = 'gzip';
    headers['Access-Control-Allow-Origin'] = "*";
    return headers;
  }

  static Map<String, String> _getHttpHeadersNotToken() {
    Map<String, String> headers = <String, String>{};
    headers['x-api-key'] = ApiList.licenseCode.toString();
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = "application/json, text/plain, */*";
    headers['Accept-Encoding'] = 'gzip';
    headers['Access-Control-Allow-Origin'] = "*";
    return headers;
  }

  static Map<String, String> getAuthHeaders() {
    Map<String, String> headers = <String, String>{};
    headers['x-api-key'] = ApiList.licenseCode.toString();
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = "application/json, text/plain, */*";
    headers['Accept-Encoding'] = 'gzip';
    headers['Access-Control-Allow-Origin'] = "*";
    return headers;
  }

  static Map<String, String> getHttpHeadersWithToken() {
    final store = GetStorage();
    var token = store.read('token');
    Map<String, String> headers = <String, String>{};
    headers['Authorization'] = token;
    headers['x-api-key'] = ApiList.licenseCode.toString();
    headers['Content-Type'] = 'application/json';
    headers['Accept'] = "application/json, text/plain, */*";
    headers['Accept-Encoding'] = 'gzip';
    headers['Access-Control-Allow-Origin'] = "*";
    return headers;
  }
}
