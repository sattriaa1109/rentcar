import 'dart:convert';
import 'package:http/http.dart' as http;
import '../core/constants.dart';
import '../models/car_model.dart';
import 'auth_service.dart';

class CarService {
  static Future<Map<String, dynamic>> getCars({
    String? brand,
    bool? available,
    double? minPrice,
    double? maxPrice,
    int page = 1,
    int limit = 10,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      if (brand != null && brand.isNotEmpty) queryParams['brand'] = brand;
      if (available != null) queryParams['available'] = available.toString();
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();

      final uri = Uri.parse('${AppConstants.baseUrl}/cars').replace(queryParameters: queryParams);
      final response = await http.get(uri, headers: {'Content-Type': 'application/json'})
          .timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        final List<Car> cars = (data['data'] as List).map((c) => Car.fromJson(c)).toList();
        return {
          'success': true,
          'cars': cars,
          'total': data['meta']?['total'] ?? cars.length,
          'page': data['meta']?['page'] ?? page,
          'totalPages': data['meta']?['total_pages'] ?? 1,
        };
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal memuat data mobil'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> getCarById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/cars/$id'),
        headers: {'Content-Type': 'application/json'},
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'car': Car.fromJson(data['data'])};
      }
      return {'success': false, 'message': data['message'] ?? 'Mobil tidak ditemukan'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> createCar(Map<String, dynamic> carData) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/cars'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(carData),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if ((response.statusCode == 200 || response.statusCode == 201) && data['success'] == true) {
        return {'success': true, 'car': Car.fromJson(data['data'])};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menambah mobil'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> updateCar(int id, Map<String, dynamic> carData) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.put(
        Uri.parse('${AppConstants.baseUrl}/cars/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(carData),
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'car': Car.fromJson(data['data'])};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal mengupdate mobil'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> deleteCar(int id) async {
    try {
      final token = await AuthService.getToken();
      final response = await http.delete(
        Uri.parse('${AppConstants.baseUrl}/cars/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal menghapus mobil'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> uploadCarImage(int carId, String filePath) async {
    try {
      final token = await AuthService.getToken();
      final uri = Uri.parse('${AppConstants.baseUrl}/cars/$carId/upload-image');
      final request = http.MultipartRequest('POST', uri);
      request.headers['Authorization'] = 'Bearer $token';

      final file = await http.MultipartFile.fromPath('image', filePath);
      request.files.add(file);

      final streamed = await request.send().timeout(const Duration(seconds: 30));
      final response = await http.Response.fromStream(streamed);

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'image_url': data['image_url']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal upload gambar'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }

  static Future<Map<String, dynamic>> getTopCars() async {
    try {
      final token = await AuthService.getToken();
      final response = await http.get(
        Uri.parse('${AppConstants.baseUrl}/admin/top-cars'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'data': data['data']};
      }
      return {'success': false, 'message': data['message'] ?? 'Gagal memuat data'};
    } catch (e) {
      return {'success': false, 'message': 'Tidak dapat terhubung ke server.'};
    }
  }
}