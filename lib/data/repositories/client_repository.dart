import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/client_model.dart';

class ClientRepository {
  /// Loads mock client data from local JSON.
  Future<List<Client>> fetchClients() async {
    final raw = await rootBundle.loadString('assets/data/clients.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    return (data['clients'] as List).map((c) => Client.fromJson(c)).toList();
  }
}
