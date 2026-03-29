// ignore_for_file: prefer_typing_uninitialized_variables

import 'dart:developer';
import 'dart:io';
import 'package:http_parser/http_parser.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:hkmcommunity.app/api_service/ApiHelper.dart';
import 'package:path/path.dart';
// import 'package:hkmcommunity.app/api_s/ervice/ApiHelper.dart';
// import 'package:hkmcommunity.app/api_service/ApiHelper.dart';
import 'package:shared_preferences/shared_preferences.dart';
// import 'package:nacl_qr_delivery_app/lib/api_service/ApiHelper.dart';
import 'dart:convert';

import '../constants/apiConstants.dart';
import '../globla_function/globalFunctions.dart';

class UserAPI {
  Future<dynamic> loginWithEmailPassword(
      BuildContext context, String email, String password) async {
    try {
      final String url = LOGIN_WITH_GMAIL_PASSWORD;
      final Map<String, String> headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Connection': 'keep-alive',
        'Accept': 'application/json',
      };

      final Map<String, dynamic> params = {
        'email': email,
        'password': password,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('EmailLogin Response: $response');

      return response;
    } catch (e) {
      print('Error in EmailLogin: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> googleSignIn(
      BuildContext context, String googleIdToken, String devicetoken) async {
    try {
      final String url = googleSignInToken;
      // final Map<String, String> headers = await ApiHelper().getnewHeader();
      // Using explicit headers to avoid sending 'Bearer 1' which might crash backend
      final Map<String, String> headers = {
        'Content-Type': 'application/json; charset=UTF-8',
        'Connection': 'keep-alive',
        'Accept': 'application/json',
        'Accept-Encoding': 'gzip, deflate, br',
      };

      final Map<String, dynamic> params = {
        'idToken': googleIdToken,
        'device_token': devicetoken,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print(' GoogleSignIn Response: $response');

      return response;
    } catch (e) {
      print('Error in GoogleSignIn: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  checkApi(String authCode) async {
    log('authCode >> $authCode');
    var client = http.Client();

    // Construct proper URL without token in it
    var url =
        Uri.parse(apiBaseUrl + CHECK_API); // Example: https://api.../check
    log('URL >> $url');

    var jsonMap;
    try {
      var response = await client.get(
        url,
        headers: {
          'Authorization': 'Bearer $authCode',
          'Content-Type': 'application/json',
        },
      );

      print('Response >> ${response.statusCode}');
      print('Response Body >> ${response.body}');

      if (response.statusCode == 200) {
        var jsonString = response.body;
        jsonMap = json.decode(jsonString);
        return jsonMap;
      } else {
        print('Error Status Code >> ${response.statusCode}');
        return null;
      }
    } on SocketException {
      print("Network error occurred");
      return null;
    } catch (exception) {
      print("Exception: $exception");
      return null;
    }
  }

  Future<dynamic> sendOtp(
      BuildContext context, String mobileNumber, String key) async {
    try {
      final String url = SEND_OTP_LOGIN;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'contact_no': mobileNumber,
        'key': key,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('OTP Response: $response');

      return response;
    } catch (e) {
      print('Error in sendOtp: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  /////////////////////

  Future<dynamic> verifyOtp(
    BuildContext context,
    String mobileNumber,
    String otpCode,
    String Token,
  ) async {
    try {
      final String url = VERIFY_OTP_LOGIN;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'contact_no': mobileNumber,
        "otp_code": otpCode,
        "device_type": Token,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('VERIFY  OTP Response: $response');

      return response;
    } catch (e) {
      print('Error in VERIFYOtp: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

//////////////////////////PATHC API///////////////////////
  Future<Map<String, dynamic>?> BasicDetails(
      BuildContext context,
      String name,
      String dob,
      String gender,
      String maritalStatus,
      String latitude,
      String longitude,
      String pincode,
      String address,
      int id,
      {String? belowTitle}) async { // ✅ Added belowTitle
    // No need for SharedPreferences/token here anymore since ApiHelper handles it
    final Map<String, dynamic> body = {
      "name": name,
      "dob": dob,
      "gender": gender,
      "marital_status": maritalStatus,
      "latitude": latitude,
      "longitude": longitude,
      "pincode": pincode,
      "address": address,
      "occupation_id": id,
    };

    if (belowTitle != null) {
      body["below_title"] = belowTitle; // ✅ Include below_title
    }

    // Get headers using helper
    final Map<String, String> headers = await ApiHelper().getnewHeader();

    print('Updating Basic Details at $BASIC_DETAILS');
    print('Request Body: ${jsonEncode(body)}');

    // Use ApiHelper's PATCH method
    final response = await ApiHelper().getNewTypePatch(
      context,
      BASIC_DETAILS,
      body,
      headers,
    );

    return response;
  }

  Future<Map<String, dynamic>?> updateLocationDetails(
    BuildContext context,
    String lat,
    String lng,
  ) async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    final String? token = sharedPreferences.getString("authCode");

    final url = Uri.parse(apiBaseUrl +
        FECTH_LOCATION_DETAILS); // Replace with your actual endpoint

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "lat": lat,
        "lng": lng,
      }),
    );

    print("PUT Status Code: ${response.statusCode}");
    print("PUT Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("PUT Error: ${response.reasonPhrase}");
      return null;
    }
  }

  ///////////////////SELECT ADDRESS//////////////////
  Future<Map<String, dynamic>?> selectAddressFromList(
    BuildContext context,
    String BookingId,
    String AddressId,
  ) async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    final String? token = sharedPreferences.getString("authCode");

    final url = Uri.parse(apiBaseUrl +
        SELECT_ADDRESS_FROM_LIST); // Replace with your actual endpoint

    final response = await http.put(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        "booking_id": BookingId,
        "address_id": AddressId,
      }),
    );

    print("PUT Status Code: ${response.statusCode}");
    print("PUT Response Body: ${response.body}");

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      print("PUT Error: ${response.reasonPhrase}");
      return null;
    }
  }

  Future<dynamic> SpiritualFamilyCentreApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

// final String urssl =  FECTH_CAREGORIES$langCode';

      final url = Uri.parse('$apiBaseUrl$SPIRITUAL_FAMILY_CENTRE');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SpiritualFamilyCentreApi Status Code: ${response.statusCode}");
      print("SpiritualFamilyCentreApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SpiritualFamilyCentreApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SpiritualFamilyCentreApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> SpiritualFamilyDepartmentApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

// final String urssl =  FECTH_CAREGORIES$langCode';

      final url = Uri.parse('$apiBaseUrl$SPIRITUAL_FAMILY_DEPARTMENT');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print(
          "SpiritualFamilyDepartmentsApi Status Code: ${response.statusCode}");
      print("SpiritualFamilyDepartmentsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SpiritualFamilyDepartmentsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SpiritualFamilyDepartmentsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> SpiritualFamilyMentorsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

// final String urssl =  FECTH_CAREGORIES$langCode';

      final url = Uri.parse('$apiBaseUrl$SPIRITUAL_FAMILY_MENTORS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SpiritualFamilyMentorsApi Status Code: ${response.statusCode}");
      print("SpiritualFamilyMentorsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SpiritualFamilyMentorsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SpiritualFamilyMentorsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> spiritualFamilySubmitApi(
    BuildContext context,
    String centerId,
    String departmentId,
    String mentorId,
  ) async {
    try {
      final String url = SPIRITUAL_FAMILY_SUBMIT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'center_id': centerId,
        "department_id": departmentId,
        "mentor_id": mentorId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('spiritualFamilySubmitApi Response: $response');

      return response;
    } catch (e) {
      print('Error in spiritualFamilySubmitApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //Skills & Hobbies APIs

  Future<dynamic> SkillsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$SKILLS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SkillsApi Status Code: ${response.statusCode}");
      print("SkillsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SkillsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SkillsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> HobbiesApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$HOBBIES');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("HobbiesApi Status Code: ${response.statusCode}");
      print("HobbiesApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("HobbiesApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in HobbiesApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> LanguagesApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$LANGUAGES');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("LanguagesApi Status Code: ${response.statusCode}");
      print("LanguagesApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("LanguagesApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in LanguagesApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> skillsHobbiesSubmitApi(
    BuildContext context,
    final String operation,
    List<int> hobbyIds,
    List<int> languageIds,
    List<int> skillIds,
  ) async {
    try {
      final String url = '$UPDATE_SKILLS$operation';
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'hobby_ids': hobbyIds,
        'language_ids': languageIds,
        'skill_ids': skillIds,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('skillsHobbiesSubmitApi Response: $response');
      return response;
    } catch (e) {
      print('Error in skillsHobbiesSubmitApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> updateImage(
    BuildContext context,
    File imageFile,
  ) async {
    try {
      final String url =
          apiBaseUrl + UPDATE_IMAGE; // must start with https://...

      final token = await _getToken();
      final headers = {
        'Authorization': 'Bearer $token',
      };

      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(headers);

      request.files.add(
        await http.MultipartFile.fromPath(
          'image',
          imageFile.path,
          contentType: MediaType('image', 'jpeg'), // or 'png'
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print('updateImageApi Response: ${response.body}');

      final decoded = jsonDecode(response.body);
      return decoded;
    } catch (e) {
      print('Error in updateImageApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<dynamic> UpcomingFestivelsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$UPCOMING_FESTIVALS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("UpcomingFestivelsApi Status Code: ${response.statusCode}");
      print("UpcomingFestivelsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("UpcomingFestivelsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in UpcomingFestivelsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> UpcomingEventsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$UPCOMING_EVENTS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("UpcomingEventsApi Status Code: ${response.statusCode}");
      print("UpcomingEventsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("UpcomingEventsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in UpcomingEventsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

///////////////////////cataggoriesa api//////////////////////
  // CategoriesApi(String authCode) async {

  // }
  Future<dynamic> BannersApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$BANNERS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("BannersApi Status Code: ${response.statusCode}");
      print("BannersApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("BannersApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in BannersApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> CategoriesApi(
    BuildContext context,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");
      final String langCode =
          sharedPreferences.getString('selected_language') ?? 'en';
// final String urssl =  FECTH_CAREGORIES$langCode';

      final url = Uri.parse('$apiBaseUrl$FECTH_CAREGORIES$langCode');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("CategoriesApi Status Code: ${response.statusCode}");
      print("CategoriesApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("CategoriesApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in sendOtp: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> ServicesByCategoriesApi(
      BuildContext context, final catId) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();

      final String langCode =
          sharedPreferences.getString('selected_language') ?? 'en';
// final String urssl =  FECTH_CAREGORIES$langCode';
      final String? token = sharedPreferences.getString("authCode");
      final url = Uri.parse(
          '$apiBaseUrl$SERVICES_BY_CATEGORY$langCode&category_id=$catId');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("CategoriesApi Status Code: ${response.statusCode}");
      print("CategoriesApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("CategoriesApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in sendOtp: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> SubscriptionPlaneApi(
    BuildContext context,
    String langCode, // 👈 Add this parameter
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$SUBSCRIPTION_PLANS?lang=$langCode");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SubscriptionPlaneApi Status Code: ${response.statusCode}");
      print("SubscriptionPlaneApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SubscriptionPlaneApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SubscriptionPlaneApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> ConfirmBookingApi(
    BuildContext context,
    String bookingId, // 👈 Add this parameter
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url =
          Uri.parse("$apiBaseUrl$CONFIRM_BOOKING?booking_id=$bookingId");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("Booking confirmed Status Code: ${response.statusCode}");
      print("Booking confirmed Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Booking confirmed Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in Booking confirmed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> purchaseSubscriptionPlane(
    BuildContext context,
    String planeID,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$PURCHASE_SUBSCRIPTION_PLANS");
      print("POST URL: $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'plan_id': planeID, // 👈 Send langCode in body
        }),
      );

      print("purchaseSubscriptionPlane Status Code: ${response.statusCode}");
      print("purchaseSubscriptionPlane Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("purchaseSubscriptionPlane Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in purchaseSubscriptionPlane: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

////////////////professional details//////////////////////
//   Future<dynamic> ProfessionalDetails(
//   BuildContext context,
//   int categoryId,
//   List<int> serviceIds,
// ) async {
//   try {
//     final SharedPreferences sharedPreferences = await SharedPreferences.getInstance();
//     final String? token = sharedPreferences.getString("authCode");

//     final url = Uri.parse("$apiBaseUrl$PROFESSIONAL_DETAILS");
//     print("POST URL: $url");

//     final response = await http.post(
//       url,
//       headers: {
//         'Content-Type': 'application/json',
//         'Authorization': 'Bearer $token',
//       },
//       body: jsonEncode({
//         'category_id': categoryId,
//         'services_ids': serviceIds, // 👈 Send list directly
//       }),
//     );

//     print("ProfessionalDetails Status Code: ${response.statusCode}");
//     print("ProfessionalDetails Response Body: ${response.body}");

//     if (response.statusCode == 200) {
//       return jsonDecode(response.body);
//     } else {
//       print("ProfessionalDetails Error: ${response.reasonPhrase}");
//       return null;
//     }
//   } catch (e) {
//     print('Error in ProfessionalDetails: $e');
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Something went wrong. Please try again.')),
//     );
//     return null;
//   }
// }
  Future<dynamic> ProfessionalDetails(
    BuildContext context,
    int categoryId,
    List<int> serviceIds,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };

      final params = {
        'category_id': categoryId,
        'services_ids': serviceIds,
      };

      final response = await ApiHelper().getNewTypePost(
        context,
        PROFESSIONAL_DETAILS,
        params,
        headers,
      );

      return response;
    } catch (e) {
      print('Error in ProfessionalDetails: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> createSlotBooking(
    BuildContext context,
    String ServiceID,
    String SlotID,
    String SpeciaIinstruction,
  ) async {
    try {
      // Print input parameters
      print("ServiceID: $ServiceID");
      print("SlotID: $SlotID");
      print("SpecialInstruction: $SpeciaIinstruction");

      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$CREATE_BOOKING_SLOTS");
      print("POST URL: $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'service_id': ServiceID,
          'slot_id': SlotID,
          'special_instruction': SpeciaIinstruction,
        }),
      );

      print("purchaseSubscriptionPlane Status Code: ${response.statusCode}");
      print("purchaseSubscriptionPlane Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("purchaseSubscriptionPlane Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in purchaseSubscriptionPlane: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

////////////////////////fetch location from google //////////////////////
  Future<dynamic> FetchlocationFromGoogle(
    BuildContext context,
    String latitudeID,
    String longitudeID,
    String AddressID,
    String LocationID,
    String PincodeId,
  ) async {
    try {
      // Print input parameters

      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$ADD_GOOGLE_ADDRESS");
      print("POST URL: $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'latitude': latitudeID,
          'longitude': longitudeID,
          'address': AddressID,
          'location': LocationID,
          'pincode': PincodeId,
        }),
      );

      print("purchaseSubscriptionPlane Status Code: ${response.statusCode}");
      print("purchaseSubscriptionPlane Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("purchaseSubscriptionPlane Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in purchaseSubscriptionPlane: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getPurchesServicesApi(
    BuildContext context,
    String langCode, // 👈 Add this parameter
    String CatId, // 👈 Add this parameter
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse(
          "$apiBaseUrl$GET_SERVICES_PLANS?lang=$langCode&category_id=$CatId");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SubscriptionPlaneApi Status Code: ${response.statusCode}");
      print("SubscriptionPlaneApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SubscriptionPlaneApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SubscriptionPlaneApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

////////////////booking details api//////////////////////

  Future<dynamic> geBookingDetailsApi(
    BuildContext context,
    String langCode, // 👈 Add this parameter
    String BookingId, // 👈 Add this parameter
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse(
          "$apiBaseUrl$BOOKING_DETAILS?lang=$langCode&booking_id=$BookingId");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("SubscriptionPlaneApi Status Code: ${response.statusCode}");
      print("SubscriptionPlaneApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SubscriptionPlaneApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SubscriptionPlaneApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //all bookings api

  Future<dynamic> AllBookingApi(
    BuildContext context,
    // String langCode,
    String Status,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");
      // final String? token = sharedPreferences.getString("authCode");
      final String langCode =
          sharedPreferences.getString('selected_language') ?? 'en';
      final url =
          Uri.parse("$apiBaseUrl$ALL_BOOKINGS?lang=$langCode&status=$Status");
      print("GET URL: $url");
      print("GET URL: $url");
      print("GET URL: $url");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("AllBookingApi Status Code: ${response.statusCode}");
      print("AllBookingApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("AllBookingApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in AllBookingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getTimeSlotApi(
    BuildContext context,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$GET_SLOTS");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("getTimeSlotApi Status Code: ${response.statusCode}");
      print("getTimeSlotApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("getTimeSlotApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in getTimeSlotApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  ////////////////////////get address list//////////////////
  Future<dynamic> getAddressListApi(
    BuildContext context,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$GET_ADDRESS_LIST");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("getAddressListApi Status Code: ${response.statusCode}");
      print("getAddressListApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("getAddressListApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in getAddressListApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  ////////////////////////get address list//////////////////
  Future<dynamic> Logout(
    BuildContext context,
  ) async {
    final SharedPreferences sharedPreferences =
        await SharedPreferences.getInstance();
    final String? token = sharedPreferences.getString("authCode");
    try {
      final String url = LOGOUT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'idToken': token,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print(' GoogleSignIn Response: $response');

      return response;
    } catch (e) {
      print('Error in GoogleSignIn: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getlogoutApi(
    BuildContext context,
  ) async {
    try {
      final SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      final String? token = sharedPreferences.getString("authCode");

      final url = Uri.parse("$apiBaseUrl$LOGOUT");
      print("GET URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("LOGOUT Status Code: ${response.statusCode}");
      print("LOGOUT Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("LOGOUT Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in LOGOUT: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getAttendeeApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_ATTENDEE');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("getAttendeeApi Status Code: ${response.statusCode}");
      print("getAttendeeApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("getAttendeeApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in getAttendeeApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //Verify OTP
  // verifyOtp(
  //   BuildContext context,

  //   //String sessionCode,
  //   String otpCode,
  //   String deliveryID,

  // ) async {
  //   var url = VERIFY_OTP_STATUS;
  //   Map<String, String> params = {

  //     'otp': otpCode,
  //     'delivery_id': deliveryID,

  //   };
  //   print('otpParams>>>>>>>>>$params');
  //   var response = await ApiHelper().getTypePost(context, url, params);
  //   return response;
  // }
  //////////////BOOK PAID EVENTS API//////////////////////
  ///
  Future<dynamic> bookPaidEventApi(
    BuildContext context,
    String eventId,
  ) async {
    try {
      final String url = BOOK_PAID_EVENTS;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'event_id': eventId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('bookPaidEventApi Response: $response');

      return response;
    } catch (e) {
      print('Error in bookPaidEventApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> bookFreeEventApi(
    BuildContext context,
    String eventId,
  ) async {
    try {
      final String url = BOOK_FREE_EVENTS;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'event_id': eventId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('bookFreeEventApi Response: $response');

      return response;
    } catch (e) {
      print('Error in bookFreeEventApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

// Get Event Booking Details API

  Future<dynamic> getEventBookingDetailsApi(
    BuildContext context,
    String booking_id,
  ) async {
    try {
      final String url = EVENTS_BOOKING_DETAILS;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'booking_id': booking_id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('getEventBookingDetailsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in getEventBookingDetailsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //////Select Attendee API
  Future<dynamic> selectAttendeeApi(
    BuildContext context,
    String booking_id,
    List<dynamic> attendees, // Changed from String to List<dynamic>
  ) async {
    try {
      final String url = SELECT_ATTENDEE;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'booking_id': booking_id,
        'attendees': attendees, // Now sending as array
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('selectAttendeeApi Response: $response');

      return response;
    } catch (e) {
      print('Error in selectAttendeeApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //////Select Attendee API
  Future<dynamic> addAttendeeApi(
    BuildContext context,
    String Name,
    String ContactNumber,
  ) async {
    try {
      final String url = ADD_ATTENDEE;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'name': Name,
        'contact_number': ContactNumber,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('addAttendeeApi Response: $response');

      return response;
    } catch (e) {
      print('Error in addAttendeeApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //////Select Attendee API
  Future<dynamic> confirmBookingApi(
    BuildContext context,
    String BookingId,
  ) async {
    try {
      final String url = CONFIRM_BOOKING_HKM;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'booking_id': BookingId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('confirmBookingApi Response: $response');

      return response;
    } catch (e) {
      print('Error in confirmBookingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //////Select Attendee API
  Future<dynamic> getTicketDetailsApi(
    BuildContext context,
    String BookingId,
  ) async {
    try {
      final String url = TICKET_DETAILS;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'booking_id': BookingId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('getTicketDetailsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in getTicketDetailsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> BookedEventsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$BOOKED_EVENTS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("BookedEventsApi Status Code: ${response.statusCode}");
      print("BookedEventsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("BookedEventsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in BookedEventsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedApiDetails(
    BuildContext context, {
    required int offset,
    required int limit,
        required int type
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse('$apiBaseUrl$FEED_API?offset=$offset&limit=$limit&type=$type');

      print("Feed API URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedApiDetails Status Code: ${response.statusCode}");
      print("FeedApiDetails Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("FeedApiDetails Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedApiDetails: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedLikeApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse('$apiBaseUrl$FEED_LIKE$id');

      print("FeedLikeApi URL: $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedLikeApi Status Code: ${response.statusCode}");
      print("FeedLikeApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedLikeApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedLikeApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedSaveApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse('$apiBaseUrl$FEED_SAVED$id');

      print("FeedSaveApi URL: $url");

      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedSaveApi Status Code: ${response.statusCode}");
      print("FeedSaveApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedSaveApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedSaveApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedPostCommentApi(
      BuildContext context, int id, String content) async {
    try {
      final String url = FEED_POST_COMMENT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "feed_id": id,
        'content': content,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('FeedPostCommentApi Response: $response');

      return response;
    } catch (e) {
      print('Error in FeedPostCommentApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetCommentApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse('$apiBaseUrl$FEED_GET_COMMENT$id');

      print("FeedGetCommentApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedGetCommentApi Status Code: ${response.statusCode}");
      print("FeedGetCommentApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedGetCommentApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetCommentApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedPostCommentReplyApi(
      BuildContext context, int id, String content) async {
    try {
      final String url = FEED_REPLY_POST_COMMENT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "comment_id": id,
        'content': content,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('FeedPostCommentReplyApi Response: $response');

      return response;
    } catch (e) {
      print('Error in FeedPostCommentReplyApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetReplyCommentApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$FEED_GET_REPLY_COMMENT$id');

      print("FeedGetReplyCommentApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedGetReplyCommentApi Status Code: ${response.statusCode}");
      print("FeedGetReplyCommentApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedGetReplyCommentApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetReplyCommentApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetlIKECommentShareCountApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse('$apiBaseUrl$FEED_GET_LIKE_COMMENT_SHARE$id');

      print("FeedGetlIKECommentShareCountApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print(
          "FeedGetlIKECommentShareCountApi Status Code: ${response.statusCode}");
      print("FeedGetlIKECommentShareCountApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print(
            "FeedGetlIKECommentShareCountApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetlIKECommentShareCountApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> CreateFeedApi(
    BuildContext context,
    String title,
    int fileType,
    dynamic filePath, // can be List<String> or String
  ) async {
    try {
      final uri = Uri.parse(apiBaseUrl + CREATE_FEED);
      final headers = await ApiHelper().getnewHeader();

      var request = http.MultipartRequest('POST', uri);
      request.headers.addAll(headers);

      request.fields['title'] = title;
      request.fields['file_type'] = fileType.toString();

      // Handle image list
      if (fileType == 0 && filePath is List<String>) {
        for (String path in filePath) {
          final file = await http.MultipartFile.fromPath(
            'files', // ✅ exact field name expected by multer backend
            path,
            filename: basename(path),
          );
          request.files.add(file);
        }
      }

      // Handle single video
      if (fileType == 1 && filePath is String && filePath.isNotEmpty) {
        final file = await http.MultipartFile.fromPath(
          'files',
          filePath,
          filename: basename(filePath),
        );
        request.files.add(file);
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("Response Status: ${response.statusCode}");
      print("Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return response.body;
      } else {
        print("Error: Received status code ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print('Error in CreateFeedApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GroupSuggetionsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GROUPS_SUGGESTIONS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GroupSuggetionsApi Status Code: ${response.statusCode}");
      print("GroupSuggetionsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("GroupSuggetionsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GroupSuggetionsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> UpdateProfileApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$UPDATE_PROFILE');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("UpdateProfileApi Status Code:${response.statusCode}");
      print("UpdateProfileApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("UpdateProfile Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in UpdateProfile: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  // Post Chanting API
  Future<dynamic> PostChantingApi(
      BuildContext context, int chanting, String date) async {
    try {
      final String url = POST_CHANTING;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "chanting": chanting,
        "date": date, // Add date parameter
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('PostChantingApi Response: $response');

      return response;
    } catch (e) {
      print('Error in PostChantingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> PostReadingApi(
      BuildContext context, int reading, String date) async {
    try {
      final String url = POST_READING;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "reading": reading,
        "date": date, // Add date parameter
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('PostReadingApi Response: $response');

      return response;
    } catch (e) {
      print('Error in PostReadingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> PostMotivationApi(
      BuildContext context, int motivation, String date) async {
    try {
      final String url = POST_MOTIVATION;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "motivation": motivation,
        "date": date, // Add date parameter
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('PostMotivationApi Response: $response');

      return response;
    } catch (e) {
      print('Error in PostMotivationApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> PostSevaApi(
      BuildContext context, int seva, String date) async {
    try {
      final String url = POST_SEVA;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "seva": seva,
        "date": date, // Add date parameter
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('PostReadingApi Response: $response');

      return response;
    } catch (e) {
      print('Error in PostReadingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

//saved feeds
  Future<dynamic> FeedSavedApi(
    BuildContext context, {
    required int offset,
    required int limit,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url =
          Uri.parse('$apiBaseUrl$SAVED_FEED?offset=$offset&limit=$limit');

      print("Feed API URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedApiDetails Status Code: ${response.statusCode}");
      print("FeedApiDetails Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("FeedApiDetails Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedApiDetails: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> SadhanaHistroyApi(
    BuildContext context, {
    required int year,
    required int month,
    required int offset,
    required int filter,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url = Uri.parse(
          '$apiBaseUrl$GET_SADHANA_HISTROY?year=$year&month=$month&offset=$offset&filter=$filter');

      print("SadhanaHistroyApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("SadhanaHistroyApi Status Code: ${response.statusCode}");
      print("SadhanaHistroyApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("SadhanaHistroyApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in SadhanaHistroyApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

//youtube url
  Future<dynamic> YoutubeUrl(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString('auth_token') ?? '';
      final url = Uri.parse('$apiBaseUrl$GET_YOUTUBE_URL');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("YoutubeUrlApi Status Code: ${response.statusCode}");
      print("YoutubeUrlApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("YoutubeUrlApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in YoutubeUrlApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //profile apis
  Future<dynamic> ProfileGetApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_PROFILE_DETAILS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("ProfileGetApi Status Code: ${response.statusCode}");
      print("ProfileGetApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("ProfileGetApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in ProfileGetApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> UserDetailsGetApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_USER_DETAILS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("UserDetailsGetApi Status Code: ${response.statusCode}");
      print("UserDetailsGetApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("UserDetailsGetApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in UserDetailsGetApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> BockedUsersListGetApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$BLOCKED_USERSLIST');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("BockedUsersListGetApi Status Code: ${response.statusCode}");
      print("BockedUsersListGetApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("BockedUsersListGetApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in BockedUsersListGetApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> UnblockUserApi(
    BuildContext context,
    int id,
  ) async {
    try {
      final String url = UNBLOCK_USER;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "blockedId": id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('UnblockUserApi Response: $response');

      return response;
    } catch (e) {
      print('Error in UnblockUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> blockUserApi(
    BuildContext context,
    int id,
  ) async {
    try {
      final String url = BLOCK_USER;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "blockedId": id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('blockUserApi Response: $response');

      return response;
    } catch (e) {
      print('Error in blockUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  //profile apis
  Future<dynamic> userchatgroups(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$USER_GROUPS_LIST');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("userchatgroups Status Code: ${response.statusCode}");
      print("userchatgroups Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("userchatgroups Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in userchatgroups: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetSkillsHobbiesApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_SKILLS_HOBBIES');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("GetSkillsHobbiesApi Status Code: ${response.statusCode}");
      print("GetSkillsHobbiesApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("GetSkillsHobbiesApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GetSkillsHobbiesApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FestivelinterestedApi(
    BuildContext context,
    String Id,
  ) async {
    try {
      final String url = FESTIVALS_INTERESTED;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        'festival_id': Id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('FestivelinterestedApi Response: $response');

      return response;
    } catch (e) {
      print('Error in FestivelinterestedApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> PostEventsWishlist(
    BuildContext context,
    int id,
  ) async {
    try {
      final String url = UPCOMING_EVENTS_POST_WISHLIST;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "eventId": id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('PostEventsWishlistApi Response: $response');

      return response;
    } catch (e) {
      print('Error in PostEventsWishlistApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetWishlistEventsApi(BuildContext context) async {
    try {
      final String url =
          UPCOMING_EVENTS_GET_WISHLIST; // Define this constant in your constants.dart
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GetWishlistEventsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GetWishlistEventsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetCommunityStarsApi(BuildContext context) async {
    try {
      final String url =
          GET_COMMUNITY_STARS; // Define this constant in your constants.dart
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GetWishlistEventsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GetWishlistEventsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetLeaderBoardApi(BuildContext context) async {
    try {
      final String url =
          GET_LEADERBOARD; // Define this constant in your constants.dart
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GetLeaderBoardApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GetLeaderBoardApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FollowUserApi(
    BuildContext context,
    int id,
  ) async {
    try {
      final String url = FOLLOW_USER;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "following_user_id": id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('FollowUserApi Response: $response');

      return response;
    } catch (e) {
      print('Error in FollowUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> deleteFeedApi(BuildContext context, int feedId) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$DELETE_FEED$feedId');

      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      print("deleteFeedApi Status Code: ${response.statusCode}");
      print("${url}");

      print('deleteFeedApi Response: ${response.body}');

      final jsonResponse = json.decode(response.body);
      return jsonResponse;
    } catch (e) {
      print('Error in deleteFeedApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedUserApi(
    BuildContext context, {
    required String type,
    required int offset,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

      // Build the URL with pagination query parameters
      final url =
          Uri.parse('$apiBaseUrl$GET_USER_FEED?type=$type&offset=$offset');

      print("Feed API URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedUserApi Status Code: ${response.statusCode}");
      print("FeedUserApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("FeedUserApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetOtherProfileApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$OTHER_PROFILE$id');

      print("FeedGetOtherProfileApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedGetOtherProfileApi Status Code: ${response.statusCode}");
      print("FeedGetOtherProfileApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedGetOtherProfileApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetOtherProfileApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> Sendgrouprequest(
    BuildContext context,
    String id,
  ) async {
    try {
      final String url = SEND_GROUP_REQUEST;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "group_id": id,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('UnblockUserApi Response: $response');

      return response;
    } catch (e) {
      print('Error in UnblockUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetNotificationsApi(BuildContext context,{
    required int type, // 'all', 'unread', or 'read'
  }

      ) async {
    try {
      final String url =
          '$GET_NOTIFICATIONS?type=$type'; // Define this constant in your constants.dart
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GetNotificationsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GetNotificationsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetDonationCategoriesApi(BuildContext context) async {
    try {
      final String url =
          DONATION_CATEGORIES; // Define this constant in your constants.dart
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GetDonationCategoriesApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GetDonationCategoriesApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> DontionPostApi(
    BuildContext context,
    int amount,
    var categoryId,
    int TaxType,
    var panNumber,
    var houseNumber,
    var houseName,
    var street,
    var location,
    int pinCode,
    String city,
    String state,
  ) async {
    try {
      final String url = DONATION_POST;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "amount": amount,
        "donation_cat_id": categoryId,
        "is_tax_exemption": TaxType,
        "pan_no": panNumber,
        "house_no": houseNumber,
        "house_name": houseName,
        "street_name": street,
        "location": location,
        "pincode": pinCode,
        "city": city,
        "state": state,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('UnblockUserApi Response: $response');

      return response;
    } catch (e) {
      print('Error in UnblockUserApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> OccupationsApi(
    BuildContext context,
  ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');

// final String urssl =  FECTH_CAREGORIES$langCode';

      final url = Uri.parse('$apiBaseUrl$OCCUPATIONS');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("OccupationsApi Status Code: ${response.statusCode}");
      print("SOccupationsApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("OccupationsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in OccupationsApi: $e');
    }
  }

  Future<dynamic> paymentsuccessapirezo(
    BuildContext context,
    String razorpayid,
    String rezorsingeture,
    String rezororderid,
  ) async {
    try {
      final String url = PAYMENT_SUCCESS_REZORPAY;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "razorpay_payment_id": razorpayid,
        "razorpay_signature": rezorsingeture,
        "razorpay_order_id": rezororderid,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('paymentsuccessapirezo Response: $response');

      return response;
    } catch (e) {
      print('Error in paymentsuccessapirezo: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getUserFeedbacks(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_FEEDBACKS');

      print("getUserFeedbacks URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("getUserFeedbacks Status Code: ${response.statusCode}");
      print("getUserFeedbacks Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("getUserFeedbacks Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in getUserFeedbacks: $e');
      return null;
    }
  }

  Future<dynamic> fetchfeedbackapi(

    BuildContext context,
    String feedbacktext,
    String imageurl,
  ) async {
    try {
      final String url = FEEDBACKAPI;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "feedback": feedbacktext,
        "image": imageurl,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('paymentsuccessapirezo Response: $response');

      return response;
    } catch (e) {
      print('Error in paymentsuccessapirezo: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetOtherFeedsApi(
    BuildContext context, {
    required int id,
    required String type,
    required int offset,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse(
          '$apiBaseUrl$GET_OTHER_USER_FEEDS$id?type=$type&offset=$offset');

      print("FeedGetOtherFeedsApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedGetOtherFeedsApi Status Code: ${response.statusCode}");
      print("FeedGetOtherFeedsApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedGetOtherFeedsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetOtherFeedsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FeedGetOtherSkillsApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_OTHER_USER_SKILLS$id');

      print("FeedGetOtherSkillsApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("FeedGetOtherSkillsApi Status Code: ${response.statusCode}");
      print("FeedGetOtherSkillsApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("FeedGetOtherSkillsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in FeedGetOtherSkillsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetFollowersApi(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_FOLLOWERS');

      print("GetFollowersApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GetFollowersApi Status Code: ${response.statusCode}");
      print("GetFollowersApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("GetFollowersApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GetFollowersApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetFollowingApi(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_FOLLOWING');

      print("GetFollowingApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GetFollowingApi Status Code: ${response.statusCode}");
      print("GetFollowingApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("GetFollowingApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GetFollowingApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetOtherUserFollowingsApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_OTHER_USER_FOLLOWINGS$id');

      print("GetOtherUserFollowingsApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GetOtherUserFollowingsApi Status Code: ${response.statusCode}");
      print("GetOtherUserFollowingsApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("GetOtherUserFollowingsApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GetOtherUserFollowingsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetOtherUserFollowersApi(
    BuildContext context, {
    required int id,
  }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$GET_OTHER_USER_FOLLOWERS$id');

      print("GetOtherUserFollowersApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GetOtherUserFollowersApi Status Code: ${response.statusCode}");
      print("GetOtherUserFollowersApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("GetOtherUserFollowersApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in GetOtherUserFollowersApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  /////////////////////
  Future<dynamic> FetchFeedDetailsApi(
    BuildContext context,
    int Feedid,
  ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = '$FETCH_FEED_DETALS_API$Feedid';

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('FetchFeedDetailsApi Response: $response');

      return response;
    } catch (e) {
      print('Error in FetchFeedDetailsApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FetchSpirutualFamily(
    BuildContext context,
  ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = GET_SPIRITUAL_FAMILY_SUBMIT;

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('FetchSpirutualFamily Response: $response');

      return response;
    } catch (e) {
      print('Error in FetchSpirutualFamily: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> FetchDonationHistory(
    BuildContext context,
  ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = DONATION_HISTORY;

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('FetchDonationHistory Response: $response');

      return response;
    } catch (e) {
      print('Error in FetchDonationHistory: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> feedAcceptRejectapi(
    BuildContext context,
    int feedId,
    int status,
      String rejectionMessage,
  ) async {
    try {
      final String url = POST_ACCEPT_REJECT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "feed_id": feedId,
        "approve_or_reject": status,
        "rejection_message": rejectionMessage,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('feedAcceptRejectapi Response: $response');

      return response;
    } catch (e) {
      print('Error in feedAcceptRejectapi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> loginwihtgmailpass(
    BuildContext context,
    String Gmail,
    String Password,
    String devicetocken,
  ) async {
    try {
      final String url = LOGIN_WITH_GMAIL_PASSWORD;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "email": Gmail,
        "password": Password,
        "device_token": devicetocken,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('loginwihtgmailpass Response: $response');

      return response;
    } catch (e) {
      print('Error in loginwihtgmailpass: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  FetchGmailSignUpButtonVisibility() async {
    // log('authCode >> $authCode');
    var client = http.Client();

    // Construct proper URL without token in it
    var url = Uri.parse(apiBaseUrl +
        GMAIL_SIGN_UP_BUTTON_SHOW); // Example: https://api.../check
    log('URL >> $url');

    var jsonMap;
    try {
      var response = await client.get(
        url,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      print('Response >> ${response.statusCode}');
      print('Response Body >> ${response.body}');

      if (response.statusCode == 200) {
        var jsonString = response.body;
        jsonMap = json.decode(jsonString);
        return jsonMap;
      } else {
        print('Error Status Code >> ${response.statusCode}');
        return null;
      }
    } on SocketException {
      print("Network error occurred");
      return null;
    }
  }

  
  Future<dynamic> delete_group_member(
    BuildContext context,
    String groupid,
    String userid,
    
  ) async {
    try {
      final String url =  DELETE_GROUP_MEMBER;
      final Map<String, String> headers = await ApiHelper().getnewHeader();
  
      final Map<String, dynamic> params = {
        "group_id": groupid,
        "user_id": userid,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('delete_group_member Response: $response');

      return response;
    } catch (e) {
      print('Error in delete_group_member: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }
  Future<dynamic> GroupsRequestssApi(
      BuildContext context,
      String Groupid,
      ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = '$GET_GROUP_REQUESTS$Groupid';

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('GroupsRequestssApi Response: $response');

      return response;
    } catch (e) {
      print('Error in GroupsRequestssApi: $e');
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }


///delete group
 Future<dynamic> DeleteChatGroup(
      BuildContext context,
      String Groupid,
      ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = '$GET_LEADERBOARD$Groupid';

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('DeleteChatGroup Response: $response');

      return response;
    } catch (e) {
      print('Error in DeleteChatGroup: $e');
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }







  Future<dynamic> share_feed(
    BuildContext context,
    String feedid,
    String sharePlatform,
    int shareMethod,
    
  ) async {
    try {
      final String url =  SHARE_FEED;
      final Map<String, String> headers = await ApiHelper().getnewHeader();
  
      final Map<String, dynamic> params = {
        "feed_id":  feedid,
        "share_platform": sharePlatform,
        "share_method": shareMethod,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('share_feed Response: $response');

      return response;
    } catch (e) {
      print('Error in share_feed: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> razorpaypayment(
    BuildContext context,
    String razorpaypaymentid,
    String razorpaysignature,
    String razorpayorderid,
    
  ) async {
    try {
      final String url =  RAZORPAY_PAYMENT_SUCCESS_BOOKING;
      final Map<String, String> headers = await ApiHelper().getnewHeader();
  
      final Map<String, dynamic> params = {
        "razorpay_payment_id":razorpaypaymentid,
        "razorpay_signature":  razorpaysignature,
        "razorpay_order_id":  razorpayorderid,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('razorpaypayment Response: $response');

      return response;
    } catch (e) {
      print('Error in razorpaypayment: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }



  Future<dynamic> removeAttendee(
    BuildContext context,
    int bookingId,
    int attendeeId,
  ) async {
    try {
      final String url =  REMOVE_ATTENDEE;
      final Map<String, String> headers = await ApiHelper().getnewHeader();
  
      final Map<String, dynamic> params = {
        "booking_id": bookingId,
        "attendee_id": attendeeId,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('removeAttendee Response: $response');

      return response;
    } catch (e) {
      print('Error in removeAttendee: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }


  Future<dynamic>  deleteAttendee(
    BuildContext context,
  
    int attendeeId,
  ) async {
    try {
      final String url =  DELETE_ATTENDEE;
      final Map<String, String> headers = await ApiHelper().getnewHeader();
  
      final Map<String, dynamic> params = {
     
        "member_id": attendeeId,  
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);

      print('deleteAttendee Response: $response');

      return response;
    } catch (e) {
      print('Error in deleteAttendee: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> GetMenteeListApi(
      BuildContext context, {

        required String type,
        required int offset,
      }) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse(
          '$apiBaseUrl$GET_MENTEE_LIST?type=$type&offset=$offset');

      print("FeedGetOtherFeedsApi URL: $url");

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      print("GetMenteeListApi Status Code: ${response.statusCode}");
      print("GetMenteeListApi Response Body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print("GetMenteeListApi Error: ${response.statusCode} ${response.reasonPhrase}");
        // Delegate to the global error handler — handles 401 (session expired)
        // by redirecting to the login screen, 500, 403, etc. with snackbars.
        Estu.errorHandler(context, response.statusCode);
        return null;
      }
    } catch (e) {
      print('Error in GetMenteeListApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }
 Future<dynamic> makeMemberAdmin(
  BuildContext context,
  int groupId,
  int userId,
) async {
  try {
    final String url = MAKE_MEMBER_ADMIN;
    final Map<String, String> headers = await ApiHelper().getnewHeader();

    final Map<String, dynamic> body = {
      "group_id": groupId,
      "user_id": userId,
    };

    final response = await ApiHelper().getNewTypePut(
      context,
      url,
      body,
      headers

    );

    print('makeMemberAdmin Response: $response');

    return response;
  } catch (e) {
    print('Error in makeMemberAdmin: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Something went wrong. Please try again.')),
    );
    return null;
  }
}
////////////////////
///
///

Future<dynamic>  getallchatuser(
      BuildContext context,
      
      ) async {
    try {
      // Ensure Feedid is appended as a string to the URL
      final String url = '$GET_ALL_CHAT_USERS';

      // Get headers
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      // Make GET request
      final response = await ApiHelper().getNewTypeGet(context, url, headers);

      print('getallchatuser Response: $response');

      return response;
    } catch (e) {
      print('Error in getallchatuser: $e');
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }
  Future<dynamic> IsMenteeApi(
      BuildContext context,
      ) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$IS_MENTEE');

      print(url);

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token', // ✅ Add this line
        },
      );

      print("IsMenteeApi Status Code: ${response.statusCode}");
      print("IsMenteeApi Response Body: ${response.body}");

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("IsMenteeApi Error: ${response.reasonPhrase}");
        return null;
      }
    } catch (e) {
      print('Error in IsMenteeApi: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }
  static ValueNotifier<int> notificationCountNotifier = ValueNotifier<int>(0);

  Future<dynamic> NotificationCountApi(BuildContext context) async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      String? token = prefs.getString('auth_token');
      final url = Uri.parse('$apiBaseUrl$NOTIFICATION_COUNT');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['success'] == true) {
          // ✅ update notifier here
          notificationCountNotifier.value = data['notification_count'] ?? 0;
        }
        return data;
      } else {
        return null;
      }
    } catch (e) {
      print('Error in NotificationCountApi: $e');
      return null;
    }
  }

  Future<dynamic> addDevoteeContact({
    required BuildContext context,
    required String name,
    required String mobileNumber,
    String? address,
    String? metAt,
  }) async {
    try {
      final String url = ADD_DEVOTEE_CONTACT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "name": name,
        "mobile_number": mobileNumber,
        "address": address,
        "met_at": metAt,
      };

      final response =
          await ApiHelper().getNewTypePost(context, url, params, headers);
      print('addDevoteeContact Response: $response');
      return response;
    } catch (e) {
      print('Error in addDevoteeContact: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }

  Future<dynamic> getDevoteeContacts(BuildContext context) async {
    try {
      final String url = GET_DEVOTEE_CONTACTS;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final response = await ApiHelper().getNewTypeGet(context, url, headers);
      print('getDevoteeContacts Response: $response');
      return response;
    } catch (e) {
      print('Error in getDevoteeContacts: $e');
      return null;
    }
  }

  Future<dynamic> updateDevoteeContact({
    required BuildContext context,
    required int id,
    required String name,
    required String mobileNumber,
    String? address,
    String? metAt,
  }) async {
    try {
      final String url = UPDATE_DEVOTEE_CONTACT;
      final Map<String, String> headers = await ApiHelper().getnewHeader();

      final Map<String, dynamic> params = {
        "id": id,
        "name": name,
        "mobile_number": mobileNumber,
        "address": address,
        "met_at": metAt,
      };

      final response =
          await ApiHelper().getNewTypePut(context, url, params, headers);
      print('updateDevoteeContact Response: $response');
      return response;
    } catch (e) {
      print('Error in updateDevoteeContact: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Something went wrong. Please try again.')),
      );
      return null;
    }
  }
}

