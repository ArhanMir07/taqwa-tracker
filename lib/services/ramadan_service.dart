import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class RamadanService {
  static Future<bool> isRamadan() async {
    try {
      final now = DateTime.now();
      final formattedDate = "${now.day}-${now.month}-${now.year}";

      final url = Uri.parse("https://api.aladhan.com/v1/gToH?date=$formattedDate");
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final hijriMonth = data["data"]["hijri"]["month"]["number"];

        // 9th month in the Hijri calendar is Ramadan
        return hijriMonth == 9;
      }
      return false;
    } catch (e) {
      debugPrint("Ramadan Check Error: $e");
      return false;
    }
  }
}
