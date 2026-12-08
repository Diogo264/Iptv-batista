import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/iptv_item.dart';

class XtreamService {
  final String server;
  final String username;
  final String password;
  XtreamService({required this.server, required this.username, required this.password});

  Uri _uri([Map<String, String>? extra]) {
    final base = server.trim().replaceAll(RegExp(r'/+$'), '');
    final uri = Uri.parse(base);
    return uri.replace(queryParameters: {
      'username': username,
      'password': password,
      ...?extra,
    });
  }

  Future<Map<String, dynamic>> authenticate() async {
    final response = await http.get(_uri()).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('Servidor respondeu HTTP ${response.statusCode}.');
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) throw Exception('Resposta inválida do servidor.');
    final userInfo = data['user_info'];
    if (userInfo is Map && userInfo['auth'].toString() == '0') throw Exception('Usuário ou senha não autorizados.');
    return data;
  }

  Future<List<IptvCategory>> categories(String action) async {
    final response = await http.get(_uri({'action': action})).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw Exception('Falha ao carregar categorias.');
    final data = jsonDecode(response.body);
    if (data is! List) return [];
    return data.whereType<Map>().map((e) => IptvCategory.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  Future<List<IptvItem>> items(String action, String type) async {
    final response = await http.get(_uri({'action': action})).timeout(const Duration(seconds: 60));
    if (response.statusCode != 200) throw Exception('Falha ao carregar catálogo.');
    final data = jsonDecode(response.body);
    if (data is! List) return [];
    return data.whereType<Map>().map((e) => IptvItem.fromJson(Map<String, dynamic>.from(e), type)).toList();
  }

  Future<Map<String, dynamic>> seriesInfo(int seriesId) async {
    final response = await http.get(_uri({'action': 'get_series_info', 'series_id': seriesId.toString()})).timeout(const Duration(seconds: 30));
    if (response.statusCode != 200) throw Exception('Falha ao carregar episódios.');
    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) throw Exception('Resposta de episódios inválida.');
    return data;
  }

  String episodeUrl(String id, String extension) => '${server.replaceAll(RegExp(r'/+$'), '')}/series/$username/$password/$id.$extension';

  String streamUrl(IptvItem item, {String extension = 'ts'}) {
    final type = item.type == 'live' ? 'live' : item.type == 'movie' ? 'movie' : 'series';
    return '${server.replaceAll(RegExp(r'/+$'), '')}/$type/$username/$password/${item.id}.$extension';
  }
}
