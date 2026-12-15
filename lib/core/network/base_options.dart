

import 'package:dio/dio.dart';

BaseOptions baseOptionsDio() {
 return BaseOptions(
      baseUrl: 'https://dummyjson.com',
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    );
}