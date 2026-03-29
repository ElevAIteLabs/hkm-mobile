import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/apiConstants.dart';
import '../constants/constants.dart';
// import '../globla_function/globalFunctions.dart';
import 'user_api_service.dart';



// import '../views/logiPage/loginPage.dart';

class ApiHelper {

  //All Post type request will handle here
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  // Optional: For multipart headers
  Future<Map<String, String>> getMultipartHeader() async {
    final token = await getToken();
    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'multipart/form-data',
    };
  }

  getTypePost(
      BuildContext context, String uri, Map<String, String> params, [headers]) async {
    String jsonResponse;
    var url = apiBaseUrl + uri;
    print(url);
    print("params>>>>>" + params.toString());

    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.fields.addAll(params);
    try {
      http.StreamedResponse response = await request.send();

      if (response.statusCode == 200) {
        var value = await response.stream.bytesToString();

        jsonResponse = value.toString();

        var jsonMap = json.decode(jsonResponse);
        // print(jsonMap);

        return jsonMap;
      } else {
        Estu.errorHandler(context, response.statusCode);
        print(response.reasonPhrase);
      }
    } on SocketException {
      print("error");
      throw ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Check Internet'),
      ));
      // Estu.createAlert(context,'dfd','dfdfd');
    }
  }

Future<dynamic> getTypeGet(
  BuildContext context,
  String uri, {
  Map<String, String>? params,
  Map<String, String>? headers,
}) async {
  try {
    Uri fullUri = Uri.parse(apiBaseUrl + uri).replace(queryParameters: params);
    print("GET URL: $fullUri");

    final response = await http.get(fullUri, headers: headers);

    if (response.statusCode == 200) {
      var jsonMap = json.decode(response.body);
      return jsonMap;
    } else {
      Estu.errorHandler(context, response.statusCode);
      print("Error: ${response.reasonPhrase}");
    }
  } on SocketException {
    print("No Internet connection");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check Internet')),
    );
  } catch (e) {
    print("Unexpected error: $e");
  }

  return null;
}

  getHeader(BuildContext context) async {
    late String authCode;
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    authCode = sharedPreferences.getString('authCode')!;
    // ignore: unnecessary_null_comparison
    if (authCode != null) {
      authCode = authCode;
    } else {
      authCode = '1';
    }
    try {
      var res = await UserAPI().checkApi(authCode);
      print('API Authcode');
      print(authCode);
      print(res);
      if (res != null || res['status'] == "OK") {
        // print(res);
        return {
          'Content-Type': 'application/json; charset=UTF-8',
          'Connection': 'keep-alive',
          'Accept': ' application/json',
          'Accept-Encoding': 'gzip, deflate, br',
          'auth_code': authCode,
        };
      } else {
        return {
          'Content-Type': 'application/json; charset=UTF-8',
          'Connection': 'keep-alive',
          'Accept': ' application/json',
          'Accept-Encoding': 'gzip, deflate, br',
          'auth_code': '1',
        };
      }
    } on SocketException {
      throw ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('Check Internet'),
      ));
      // Estu.createAlert(context,'dfd','dfdfd');
    }
  }
  Future<Map<String, String>> getnewHeader() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        print('⚠️ No auth_token found in SharedPreferences.');
        token = '1'; // fallback or handle appropriately
      } else {
        print('✅ Retrieved token from SharedPreferences: $token');
      }

      return {
        'Content-Type': 'application/json; charset=UTF-8',
        'Connection': 'keep-alive',
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip, deflate, br',
        'Authorization': 'Bearer $token',
      };
    } catch (e) {
      print('getnewHeader error: $e');
      return {
        'Content-Type': 'application/json; charset=UTF-8',
        'Connection': 'keep-alive',
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip, deflate, br',
        'Authorization': '1',
      };
    }
  }


  // getnewHeader(BuildContext context) async {
  //   late String authCode;
  //   SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

  //   authCode = sharedPreferences.getString('authCode')!;
  //   // ignore: unnecessary_null_comparison
  //   authCode = sharedPreferences.getString('authCode') ?? '1';
  //   try {
  //     var res = await UserAPI().checkApi(authCode);
  //     print('API Authcode');
  //     print(authCode);
  //     print(res);
  //     if (res != null || res['status'] == "OK") {
  //       // print(res);
  //       return {
  //         'Content-Type': 'application/json; charset=UTF-8',
  //         'Connection': 'keep-alive',
  //         'Accept': ' application/json',
  //         'Accept-Encoding': 'gzip, deflate, br',
  //         'Authorization': 'bearer ' + authCode,
  //       };
  //     } else {
  //       return {
  //         'Content-Type': 'application/json; charset=UTF-8',
  //         'Connection': 'keep-alive',
  //         'Accept': ' application/json',
  //         'Accept-Encoding': 'gzip, deflate, br',
  //         'Authorization': '1',
  //       };
  //     }
  //   } on SocketException {
  //     throw ScaffoldMessenger.of(context).showSnackBar(SnackBar(
  //       content: Text('Check Internet'),
  //     ));
  //     // Estu.createAlert(context,'dfd','dfdfd');
  //   }
  // }


 ////////////POST
 getNewTypePost(BuildContext context, String uri, Map<String, dynamic> params,
    Map<String, String> headers) async {
  String jsonResponse;
  var url = Uri.parse(apiBaseUrl + uri);
  print('URL: $url');
  print('Params: $params');

  try {
    var response = await http.post(
      url,
      headers: headers,
      body: jsonEncode(params),
    );

    print('Response Status: ${response.statusCode}');
    print('Response Body: ${response.body}');

    if (response.statusCode == 200) {
      print('Success: Got 200 OK response.');
      jsonResponse = response.body;
      var jsonMap = json.decode(jsonResponse);
      print('Parsed JSON Map: $jsonMap');
      return jsonMap;
    } else if (response.statusCode == 201) {
      print('Success: Got 201 Created response.');
      jsonResponse = response.body;
      var jsonMap = json.decode(jsonResponse);
      print('Parsed JSON Map: $jsonMap');
      return jsonMap;
    } else {
      print('Error: Received status code ${response.statusCode}');
      print('Reason: ${response.reasonPhrase}');
      Estu.errorHandler(context, response.statusCode);
    }
  } on SocketException {
    print("Network error: Please check your internet connection.");
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Check Internet'),
    ));
    return null;
  } catch (e) {
    print("Unhandled error: $e");
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('Something went wrong'),
    ));
    return null;
  }
}


///////////GET
///
///
///
Future<dynamic> getNewTypeGet(
  BuildContext context,
  String uri, [
  Map<String, String>? headers,
]) async {
  var client = http.Client();
  var url = apiBaseUrl + uri;
  print('GET URL: $url');

  try {
    var response = await client.get(Uri.parse(url), headers: headers);
    print('Response URL: $url');

    if (response.statusCode == 200) {
      var jsonMap = json.decode(response.body);
      print('JSON Response: $jsonMap');
      return jsonMap;
    } else {
      Estu.errorHandler(context, response.statusCode);
      print('Error: ${response.statusCode}');
      return null;
    }
  } on SocketException catch (_) {
    print("Network error");
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Check your internet connection')),
    );
    return null;
  } catch (e) {
    print('Exception: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Something went wrong.')),
    );
    return null;
  } finally {
    client.close();
  }
}


 /////////PATCH

 Future<dynamic> getNewTypePatch(
    BuildContext context,
    String uri,
    Map<String, dynamic> params,
    Map<String, String> headers) async {
  String jsonResponse;
  var url = Uri.parse(apiBaseUrl + uri);
  print("PATCH URL: $url");
  print("PATCH Params: ${jsonEncode(params)}");

  try {
    var response = await http.patch(
      url,
      headers: headers,
      body: jsonEncode(params),
    );
    print("PATCH Status Code: ${response.statusCode}");
    print("PATCH Response Body: ${response.body}");

    if (response.statusCode == 200) {
      jsonResponse = response.body;
      var jsonMap = json.decode(jsonResponse);
      print('PATCH jsonMap: $jsonMap');
      return jsonMap;
    } else {
      Estu.errorHandler(context, response.statusCode);
      print('PATCH Error: ${response.reasonPhrase}');
    }
  } on SocketException {
    print("PATCH SocketException: No Internet");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Check Internet')),
    );
    return null;
  }
}
///////////////PUT
Future<dynamic> getNewTypePut(
  BuildContext context,
  String uri,
  Map<String, dynamic> params,
  Map<String, String> headers,
) async {
  String jsonResponse;
  var url = Uri.parse(apiBaseUrl + uri);
  print("PUT URL: $url");
  print("PUT Params: ${jsonEncode(params)}");

  try {
    var response = await http.put(
      url,
      headers: headers,
      body: jsonEncode(params),
    );
    print("PUT Status Code: ${response.statusCode}");
    print("PUT Response Body: ${response.body}");

    if (response.statusCode == 200) {
      jsonResponse = response.body;
      var jsonMap = json.decode(jsonResponse);
      print('PUT jsonMap: $jsonMap');
      return jsonMap;
    } else {
      Estu.errorHandler(context, response.statusCode);
      print('PUT Error: ${response.reasonPhrase}');
    }
  } on SocketException {
    print("PUT SocketException: No Internet");
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Check Internet')),
    );
    return null;
  }
}


  static createAlert(BuildContext context, error, errormsg) async {
    showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: tWhite,
            title: Text(error),
            content: Text(errormsg),
          );
        });
  }

  static checkLogin(BuildContext context, authCode) async {
    late String authCode;
    SharedPreferences sharedPreferences = await SharedPreferences.getInstance();

    authCode = sharedPreferences.getString('authCode')!;
    // ignore: unnecessary_null_comparison
    if (authCode != null) {
      authCode = authCode;
    } else {
      authCode = '1';
    }
    var res = await UserAPI().checkApi(authCode);

    print(authCode);
    print(res);
    if (res != null && res['status'] == "OK") {
      return 1;
    } else {
      // Estu.navigateTo(context, LoginPage());
      createAlert(context, 'message', 'session not found please login');
    }
  }
}
