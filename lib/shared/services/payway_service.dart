import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

class PayWayService {
  static const String _merchantId = "ec462679";
  static const String _apiKey = "b43f808e31770836d2864bf55eaddb7d6ed6bc39";
  static const String _url = "https://checkout-sandbox.payway.com.kh/api/payment-gateway/v1/payments/purchase";

  Future<String?> createTransaction({required String tranId, required double amount}) async {
    final String reqTime = DateFormat('yyyyMMddHHmmss').format(DateTime.now());
    final String amountStr = amount.toStringAsFixed(2);
    
    // Base64 Encode Dummy Item
    final String items = base64Encode(utf8.encode(jsonEncode([
      {"name": "Order", "quantity": "1", "price": amountStr}
    ])));

    final String hashStr = 
        "$reqTime$_merchantId$tranId$amountStr${items}0.00"
        "VibeBuyUseruser@vibebuy.com012345678purchaseabapay_khqr_deeplink"
        "https://vibebuy.com/successhttps://vibebuy.com/continue";

    final String hash = _generateHash(hashStr, _apiKey);

    final Map<String, String> formData = {
      'req_time': reqTime, 'merchant_id': _merchantId, 'tran_id': tranId,
      'amount': amountStr, 'items': items, 'shipping': '0.00',
      'firstname': 'VibeBuy', 'lastname': 'User', 'email': 'user@vibebuy.com', 'phone': '012345678',
      'type': 'purchase', 'payment_option': 'abapay_khqr_deeplink',
      'return_url': 'https://vibebuy.com/success',
      'continue_success_url': 'https://vibebuy.com/continue',
      'hash': hash,
    };

    try {
      var request = http.MultipartRequest('POST', Uri.parse(_url));
      request.fields.addAll(formData);
      
      var response = await http.Response.fromStream(await request.send());

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['status']['code'] == '00') {
          // 1. Try Deep Link
          if (data.containsKey('abapay_deeplink')) return data['abapay_deeplink'];
          // 2. Try QR String
          if (data.containsKey('qrString')) return "QR:${data['qrString']}";
        }
      }
    } catch (e) {
      print("PayWay Error: $e");
    }
    return null;
  }

  String _generateHash(String data, String key) {
    var hmac = Hmac(sha512, utf8.encode(key));
    return base64Encode(hmac.convert(utf8.encode(data)).bytes);
  }
}