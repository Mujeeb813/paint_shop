import 'dart:convert';
import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class GeminiService {
  static final String _apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';

  // Ordered list of models to try
  static const List<String> _models = [
    'gemini-2.0-flash',
    'gemini-1.5-flash',
    'gemini-flash-latest',
    'gemini-pro-latest',
  ];

  /// Processes raw voice or typed text and extracts structured billing data.
  ///
  /// The returned map will always contain:
  /// {
  ///   "customerName": String?,
  ///   "phone": String?,
  ///   "vehicleName": String?,
  ///   "services": [
  ///      {"description": "Dent Removal", "price": 3500.0},
  ///      {"description": "Full Body Paint", "price": 15000.0}
  ///   ],
  ///   "totalAmount": 18500.0,
  ///   "advanceAmount": 5000.0
  /// }
  static Future<Map<String, dynamic>> processVoiceText(String text) async {
    if (_apiKey.isEmpty) {
      throw Exception("Gemini API Key is missing from .env file");
    }

    final cleanInput = text.trim();
    if (cleanInput.isEmpty) {
      throw Exception("Input text is empty");
    }

    final prompt = '''
You are an intelligent billing assistant for a car paint & denting workshop (Paint Shop) in Pakistan/India.
The user speaks or types sentences in Roman Urdu, Hindi, Urdu, or English.
They may mention vehicle parts (bumper, diggi, bonnet, chat/roof, darwaza/door, fender, compound polish, rubbing, full body paint, touchup, denting), amounts in words or numbers (e.g., "15 hazar", "15k", "3000", "500"), advance payments ("advance diya", "jama karwaye"), and customer/vehicle details (e.g. "Ali bhai", "Honda City 2006", "Corolla GLI", "03001234567").

Extract the following information from the input text:
1. "customerName": Customer name if mentioned (e.g. "Ali", "Kamran", "Tariq"). If not mentioned, set to null.
2. "phone": Phone number if mentioned. If not, set to null.
3. "vehicleName": Car/Vehicle make or model if mentioned (e.g. "Honda City 2006", "Suzuki Mehran", "Toyota Corolla"). If not, set to null.
4. "services": An array of objects each having "description" (in English, e.g. "Front Bumper Paint", "Denting Work") and "price" (numeric double). Convert Roman Urdu words like "hazar" to thousands (e.g. "15 hazar" -> 15000).
5. "totalAmount": Sum of all service prices. If stated explicitly and differs, use the explicit total.
6. "advanceAmount": Any advance or upfront payment received (e.g. "5000 advance mila" -> 5000.0). If none, set to 0.0.

Input text:
"$cleanInput"

Respond ONLY with valid JSON in this exact structure:
{
  "customerName": null,
  "phone": null,
  "vehicleName": null,
  "services": [
    {
      "description": "Full Body Paint",
      "price": 15000.0
    }
  ],
  "totalAmount": 15000.0,
  "advanceAmount": 0.0
}
''';

    Map<String, dynamic>? result;
    String? lastError;

    for (final model in _models) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=$_apiKey',
        );

        final body = jsonEncode({
          "contents": [
            {
              "parts": [
                {"text": prompt}
              ]
            }
          ],
          "generationConfig": {
            "responseMimeType": "application/json",
            "temperature": 0.1,
          }
        });

        final response = await http.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        ).timeout(const Duration(seconds: 12));

        if (response.statusCode == 200) {
          final responseJson = jsonDecode(response.body) as Map<String, dynamic>;
          var rawText = responseJson['candidates']?[0]?['content']?['parts']?[0]?['text'] as String? ?? '{}';

          // Clean up any markdown code fences if present
          rawText = rawText
              .replaceAll('```json', '')
              .replaceAll('```', '')
              .trim();

          // Extract pure JSON substring if extra commentary is included
          final jsonStartIndex = rawText.indexOf('{');
          final jsonEndIndex = rawText.lastIndexOf('}');
          if (jsonStartIndex != -1 && jsonEndIndex != -1 && jsonEndIndex >= jsonStartIndex) {
            rawText = rawText.substring(jsonStartIndex, jsonEndIndex + 1);
          }

          final parsedMap = jsonDecode(rawText) as Map<String, dynamic>;
          result = _sanitizeAndNormalizeResult(parsedMap);
          break; // Success!
        } else {
          lastError = 'Model $model HTTP ${response.statusCode}: ${response.body}';
          log('Gemini model attempt failed: $lastError');
        }
      } catch (e) {
        lastError = 'Model $model exception: $e';
        log('Gemini exception: $lastError');
      }
    }

    if (result != null) return result;
    throw Exception(lastError ?? 'All Gemini models failed to process input.');
  }

  /// Ensures types are safe (e.g. prices are doubles, lists are valid)
  static Map<String, dynamic> _sanitizeAndNormalizeResult(Map<String, dynamic> raw) {
    final List<dynamic> rawServices = raw['services'] as List<dynamic>? ?? [];
    final List<Map<String, dynamic>> cleanServices = [];
    double calculatedTotal = 0.0;

    for (final item in rawServices) {
      if (item is Map) {
        final desc = item['description']?.toString() ?? 'Service';
        final price = _toDouble(item['price']);
        cleanServices.add({
          'description': desc,
          'price': price,
        });
        calculatedTotal += price;
      }
    }

    final total = _toDouble(raw['totalAmount']);
    final advance = _toDouble(raw['advanceAmount']);

    return {
      'customerName': raw['customerName']?.toString().trim().isEmpty == true
          ? null
          : raw['customerName']?.toString().trim(),
      'phone': raw['phone']?.toString().trim().isEmpty == true
          ? null
          : raw['phone']?.toString().trim(),
      'vehicleName': raw['vehicleName']?.toString().trim().isEmpty == true
          ? null
          : raw['vehicleName']?.toString().trim(),
      'services': cleanServices,
      'totalAmount': total > 0 ? total : calculatedTotal,
      'advanceAmount': advance,
    };
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) {
      final cleaned = val.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }
}
