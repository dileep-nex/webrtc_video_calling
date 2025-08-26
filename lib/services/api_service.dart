import 'package:dio/dio.dart';

class ApiService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: "https://staggday.nexever.org:3002/api/v1/",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        "Accept": "application/json",
      },
    ),
  );

  Future<dynamic> getLivekitToken({
    required String room,
    required String user,
  }) async {
    try {
      final response = await _dio.get(
        "get-livekit-token",
        queryParameters: {
          "room": room,
          "user": user,

        },
      );

      if (response.statusCode == 200) {
        return response.data; // your token JSON
      } else {
        throw Exception("Failed with status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Error fetching token: $e");
    }
  }
}
