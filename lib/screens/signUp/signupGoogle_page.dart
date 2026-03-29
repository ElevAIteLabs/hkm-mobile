import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hkmcommunity.app/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:hkmcommunity.app/screens/signUp/sign_up_page.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/DevotionalSelfieScreen.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/SpiritualFamily.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/basic_details.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/skills&hobbies_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../api_service/user_api_service.dart';
import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../responsive.dart';

class SignupgooglePage extends StatefulWidget {
  @override
  _SignupgooglePageState createState() => _SignupgooglePageState();
}

class _SignupgooglePageState extends State<SignupgooglePage> {
  bool _isLoadingGoogle = false;

  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  @override
  void initState() {
    super.initState();
    // Removed backend API check - Google Sign-In is always enabled
  }

  // ✅ NEW: This is the missing path to OTP signup
  void _goToMobileOtpSignup(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SignupScreen()),
    );
  }

  Future<void> handleGoogleSignIn(BuildContext context) async {
    setState(() {
      _isLoadingGoogle = true;
    });

    try {
      await _googleSignIn.signOut(); // Force account picker
      final account = await _googleSignIn.signIn();
      
      if (account == null) {
        // User cancelled the sign-in
        if (mounted) setState(() => _isLoadingGoogle = false);
        return;
      }

      final auth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );
      
      final firebaseUser =
          await FirebaseAuth.instance.signInWithCredential(credential);
      final idToken = await firebaseUser.user?.getIdToken();
      
      if (idToken == null) {
         if (mounted) setState(() => _isLoadingGoogle = false);
         ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Google_SignIn_Failed".tr())),
            );
         return;
      }

      String? token = await FirebaseMessaging.instance.getToken();
      
      if (token == null) {
         if (mounted) setState(() => _isLoadingGoogle = false);
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text("Firebase_Token_Not_Found".tr())),
         );
         return;
      }

      final response = await UserAPI().googleSignIn(context, idToken, token);
      
      if (response == null) {
         // API call failed handled inside UserAPI but we need to stop loading
         if (mounted) setState(() => _isLoadingGoogle = false);
         return;
      }

      final userData = response['data'];
      final authtoken = userData?['auth_token'];
      final userid = userData?['id']?.toString() ?? "";
      
      if (authtoken == null) {
         if (mounted) setState(() => _isLoadingGoogle = false);
         ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(response['message'] ?? "Login_Failed".tr())),
         );
         return;
      }

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', authtoken);
      await prefs.setString('userid', userid);

      if (response['status'] == true) {
        var response2 = await UserAPI().checkApi(authtoken);
        if (response2 != null && response2['success'] == true) {
          if (mounted) setState(() => _isLoadingGoogle = false);
          // Use userData from checkApi response instead of sign-in response
          final userDataFromCheck =
              response2['user'] ?? response2['data'] ?? userData ?? {};
          _navigateToAppropriateScreen(context, userDataFromCheck);
        } else {
          await prefs.remove('auth_token');
          final errorMessage =
              response2?["message"] ?? "Login_Failed".tr();
          if (mounted) setState(() => _isLoadingGoogle = false);
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(errorMessage)));
        }
      } else {
        if (mounted) setState(() => _isLoadingGoogle = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text(response["Message".tr()] ?? "Login_Failed".tr())),
        );
      }

    } catch (error) {
      print('Google Sign-In Error: $error');
      if (mounted) setState(() => _isLoadingGoogle = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Google_SignIn_Failed".tr())),
      );
    }
  Future<void> _handleEmailLogin(
      BuildContext context, String email, String password) async {
    final response = await UserAPI().loginWithEmailPassword(context, email, password);

    if (response != null && response['status'] == true) {
      final userData = response['data'];
      final authtoken = userData?['auth_token'];
      final userid = userData?['id']?.toString() ?? "";

      if (authtoken != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', authtoken);
        await prefs.setString('userid', userid);

        var response2 = await UserAPI().checkApi(authtoken);
        if (response2 != null && response2['success'] == true) {
           Navigator.pop(context); // Close sheet
           final userDataFromCheck =
              response2['user'] ?? response2['data'] ?? userData ?? {};
          _navigateToAppropriateScreen(context, userDataFromCheck);
        } else {
           Navigator.pop(context); // Close sheet
           ScaffoldMessenger.of(context).showSnackBar(
             SnackBar(content: Text(response2?["message"] ?? "Login Failed")),
           );
        }
      }
    } else {
      Navigator.pop(context); // Close sheet
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response?["message"] ?? "Login Failed")),
      );
    }
  }

  void _showEmailPasswordLoginSheet(BuildContext context) {
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();
    bool _isLoginLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text("Login",
                    style: GoogleFonts.mavenPro(
                        fontSize: 18.sp, fontWeight: FontWeight.bold)),
                SizedBox(height: 20),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 10),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _isLoginLoading
                        ? null
                        : () async {
                            if (emailController.text.isEmpty ||
                                passwordController.text.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text("Fill all fields")));
                              return;
                            }
                            setModalState(() => _isLoginLoading = true);
                            await _handleEmailLogin(context, emailController.text,
                                passwordController.text);
                            // handleEmailLogin handles closing the sheet if success/fail
                             if (mounted) {
                                // setModalState(() => _isLoginLoading = false);
                             }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tPrimaryColor,
                      padding: EdgeInsets.symmetric(vertical: 15),
                    ),
                    child: _isLoginLoading
                        ? CircularProgressIndicator(color: Colors.white)
                        : Text("Login", style: TextStyle(color: Colors.white)),
                  ),
                ),
                SizedBox(height: 20),
              ],
            ),
          );
        });
      },
    );
  }
  
  }

  void _navigateToAppropriateScreen(
      BuildContext context, Map<String, dynamic> userData) {
    if (userData['is_otp_verified'] == false) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => SignupScreen()));
    } else if (userData['is_basic_details_added'] == false) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => BasicDetailsScreen()));
    } else if (userData['is_department_added'] == false) {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => SpiritualFamilyScreen()));
    } else {
      Navigator.pushReplacement(
          context, MaterialPageRoute(builder: (_) => BottomNavigation()));
    }
  }

  void _showEmailPasswordLoginSheet(BuildContext context) {
    TextEditingController emailController = TextEditingController();
    TextEditingController passwordController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        bool isModalLoading = false;

        return StatefulBuilder(
          builder: (context, modalSetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 16,
                right: 16,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Login With Email & Password",
                      style: GoogleFonts.mavenPro(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                  SizedBox(height: 16),
                  TextField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: "Email",
                      labelStyle: TextStyle(
                          color: Colors.grey[700], fontWeight: FontWeight.w600),
                      hintText: "Enter your email",
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                            color: Theme.of(context).primaryColor, width: 2),
                      ),
                      prefixIcon: Icon(Icons.email, color: Colors.grey[600]),
                    ),
                  ),
                  SizedBox(height: 12),
                  TextField(
                    controller: passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: "Password",
                      labelStyle: TextStyle(
                          color: Colors.grey[700], fontWeight: FontWeight.w600),
                      hintText: "Enter your password",
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding:
                          EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade400),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.grey.shade300),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(
                            color: Theme.of(context).primaryColor, width: 2),
                      ),
                      prefixIcon: Icon(Icons.lock, color: Colors.grey[600]),
                    ),
                  ),
                  SizedBox(height: 16),
                  isModalLoading
                      ? CircularProgressIndicator()
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tPrimaryColor,
                            foregroundColor: Colors.white,
                            minimumSize: Size(double.infinity, 50),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            elevation: 4,
                          ),
                          child: Text("Login"),
                          onPressed: () async {
                            modalSetState(() => isModalLoading = true);
                            String? deviceToken =
                                await FirebaseMessaging.instance.getToken();
                            final response = await UserAPI().loginwihtgmailpass(
                              context,
                              emailController.text.trim(),
                              passwordController.text.trim(),
                              deviceToken ?? "1234",
                            );

                            if (response != null &&
                                (response['success'] == true ||
                                    response['status'] == true)) {
                              final userData = response['data'];
                              final authtoken = userData?['auth_token'];
                              if (authtoken == null) {
                                modalSetState(() => isModalLoading = false);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(
                                          "Auth token missing from response.")),
                                );
                                return;
                              }
                              final prefs =
                                  await SharedPreferences.getInstance();
                              await prefs.setString('auth_token', authtoken);
                              await prefs.setString(
                                  'userid', userData?['id']?.toString() ?? "");
                              var checkResponse =
                                  await UserAPI().checkApi(authtoken);
                              modalSetState(() => isModalLoading = false);
                              if (checkResponse != null &&
                                  checkResponse['success'] == true) {
                                Navigator.pop(context); // close modal sheet
                                // Use userData from checkApi response instead of login response
                                final userDataFromCheck =
                                    checkResponse['user'] ??
                                        checkResponse['data'] ??
                                        userData ??
                                        {};
                                _navigateToAppropriateScreen(
                                    context, userDataFromCheck);
                              } else {
                                await prefs.remove('auth_token');
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                      content: Text(checkResponse?["message"] ??
                                          "Check API Failed")),
                                );
                              }
                            } else {
                              modalSetState(() => isModalLoading = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text(response?['message'] ??
                                        "Login Failed")),
                              );
                            }
                          },
                        ),
                  SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appScaffoldBg,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.h),
              Padding(
                padding: EdgeInsets.only(left: 3.5.w),
                child: Image.asset(Images.SignUpBg, height: 8.h),
              ),
              SizedBox(height: 4.h),
              Padding(
                padding: EdgeInsets.only(left: 3.5.w),
                child: Text(
                  "Hare_Krishna".tr(),
                  style: GoogleFonts.signika(
                      fontSize: isTab(context) ? 16.sp : 18.sp,
                      fontWeight: FontWeight.w700),
                ),
              ),
              Padding(
                padding: EdgeInsets.only(left: 3.5.w),
                child: Text(
                  "Begin_Your_Spiritual_Journey".tr(),
                  style: GoogleFonts.signika(
                      fontSize: isTab(context) ? 12.sp : 14.sp,
                      color: appPrimaryTextColour,
                      fontWeight: FontWeight.w400),
                ),
              ),
              SizedBox(height: 4.h),
              Center(
                child: Image.asset(
                  Images.SignUpBg1,
                  height: 37.h,
                  width: 74.w,
                  fit: BoxFit.fill,
                ),
              ),
              Container(
                height: 32.h,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  boxShadow: [
                    BoxShadow(
                      color: tdropShadow.withOpacity(0.1),
                      blurRadius: 1,
                      spreadRadius: 0,
                      offset: Offset(0, 0),
                    ),
                  ],
                  color: tWhite,
                  border: Border.all(color: tWhite),
                  borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "SignUp".tr(),
                      style: GoogleFonts.signika(
                        fontWeight: FontWeight.w600,
                        fontSize: isTab(context) ? 15.sp : 17.sp,
                      ),
                    ),
                    SizedBox(height: 0.3.h),
                    Text(
                      "Sign_Up_Google".tr(),
                      style: GoogleFonts.mavenPro(
                        color: Black1Colour,
                        fontSize: isTab(context) ? 9.sp : 11.sp,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    SizedBox(height: 1.h),

                    // ===== Google Sign-In Button ======
                    Center(
                      child: (_isLoadingGoogle)
                          ? CircularProgressIndicator(color: tPurple)
                          : GestureDetector(
                              onTap: () => handleGoogleSignIn(context),
                              child: Container(
                                padding:
                                    EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.2.h),
                                decoration: BoxDecoration(
                                  color: tWhite,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: appbodarColour.withOpacity(0.08),
                                    width: 1.5.w,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Image.asset(Images.googleIcon,
                                        height: 5.h, width: 5.w),
                                    SizedBox(width: 2.w),
                                    Text(
                                      "Continue_With_Google".tr(),
                                      style: GoogleFonts.mavenPro(
                                        fontSize:
                                            isTab(context) ? 10.sp : 12.sp,
                                        color: tBlack1,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                    ),
                    SizedBox(height: 2.h),
                    // Center(
                    //   child: GestureDetector(
                    //     onTap: () => _showEmailPasswordLoginSheet(context),
                    //     child: Container(
                    //       padding: EdgeInsets.symmetric(
                    //           horizontal: 5.w, vertical: 1.2.h),
                    //       decoration: BoxDecoration(
                    //         color: tWhite,
                    //         borderRadius: BorderRadius.circular(30),
                    //         border: Border.all(
                    //           color: appbodarColour.withOpacity(0.08),
                    //           width: 1.5.w,
                    //         ),
                    //       ),
                    //       child: Row(
                    //         mainAxisSize: MainAxisSize.min,
                    //         mainAxisAlignment: MainAxisAlignment.center,
                    //         children: [
                    //           Icon(Icons.email, color: tBlack1, size: 4.h),
                    //           SizedBox(width: 2.w),
                    //           Text(
                    //             "Login with Email",
                    //             style: GoogleFonts.mavenPro(
                    //               fontSize: isTab(context) ? 10.sp : 12.sp,
                    //               color: tBlack1,
                    //               fontWeight: FontWeight.w500,
                    //             ),
                    //           ),
                    //         ],
                    //       ),
                    //     ),
                    //   ),
                    // ),

                    SizedBox(height: 1.h),
                    // ===== Buttons area ends =======
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
