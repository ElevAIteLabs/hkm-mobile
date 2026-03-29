// import 'package:flutter/cupertino.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:sizer/sizer.dart';
//
// // import '../../../globalwidget/button.dart';
// // import '../../../globla_function/globalFunctions.dart';
//
// import '../../../globalwidget/button.dart';
// import '../../../globla_function/globalFunctions.dart';
// import '../../responsive.dart';
// import 'basic_details.dart';
//
// class EmailPasswordScreen extends StatefulWidget {
//   @override
//   _EmailPasswordScreenState createState() => _EmailPasswordScreenState();
// }
//
// class _EmailPasswordScreenState extends State<EmailPasswordScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   final TextEditingController _confirmPasswordController =
//       TextEditingController();
//
//   bool _obscurePassword = true;
//   bool _obscureConfirmPassword = true;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Color(0xFFF9FAFF),
//       appBar: AppBar(
//         backgroundColor: Color(0xFFF9FAFF),
//         leading: Padding(
//           padding: const EdgeInsets.all(8.0),
//           child: InkWell(
//             onTap: () => Navigator.pop(context),
//             child: Image.asset(
//               'assets/icons/back_appbar.png', // Replace with your PNG
//               height: 20,
//               width: 20,
//             ),
//           ),
//         ),
//       ),
//       body: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 20),
//         child: Form(
//           key: _formKey,
//           child: ListView(
//             children: [
//               Text("Create Email & Password",
//                   style: GoogleFonts.mavenPro(
//                       fontSize: isTab(context) ? 18 : 20,
//                       fontWeight: FontWeight.w700,
//                       color: Color(0xFFA753A9))),
//               SizedBox(height: 8),
//               Text(
//                 "Strong passwords are case-sensitive.",
//                 style: GoogleFonts.mavenPro(
//                     fontSize: isTab(context) ? 12 : 14,
//                     fontWeight: FontWeight.w500,
//                     color: Color(0xFF5B6F84)),
//               ),
//               SizedBox(height: 26),
//               _buildTextField(
//                 label: "Email",
//                 controller: _emailController,
//                 hint: "Enter email",
//                 keyboardType: TextInputType.emailAddress,
//                 validator: (value) {
//                   if (value == null || value.isEmpty)
//                     return 'Email is required';
//                   final emailRegex =
//                       RegExp(r"^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$");
//                   if (!emailRegex.hasMatch(value)) return 'Enter a valid email';
//                   return null;
//                 },
//               ),
//               SizedBox(height: 26),
//               _buildTextField(
//                 label: "Create Password",
//                 controller: _passwordController,
//                 hint: "Enter password",
//                 obscureText: _obscurePassword,
//                 suffixIcon: IconButton(
//                   icon: Icon(_obscurePassword
//                       ? Icons.visibility_off
//                       : Icons.visibility),
//                   onPressed: () {
//                     setState(() => _obscurePassword = !_obscurePassword);
//                   },
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty)
//                     return 'Password is required';
//                   if (value.length < 6)
//                     return 'Password must be at least 6 characters';
//                   return null;
//                 },
//               ),
//               SizedBox(height: 26),
//               _buildTextField(
//                 label: "Confirm Password",
//                 controller: _confirmPasswordController,
//                 hint: "Enter password",
//                 obscureText: _obscureConfirmPassword,
//                 suffixIcon: IconButton(
//                   icon: Icon(_obscureConfirmPassword
//                       ? Icons.visibility_off
//                       : Icons.visibility),
//                   onPressed: () {
//                     setState(() =>
//                         _obscureConfirmPassword = !_obscureConfirmPassword);
//                   },
//                 ),
//                 validator: (value) {
//                   if (value == null || value.isEmpty)
//                     return 'Confirm password is required';
//                   if (value != _passwordController.text)
//                     return 'Passwords do not match';
//                   return null;
//                 },
//               ),
//               SizedBox(height: 62),
//               Center(
//                 child: Button(
//                   height: 45.0,
//                   width: isTab(context) ? 40.w : 55.w,
//                   textcolor: Colors.white,
//                   bottonText: 'Save and Continue',
//                   onTap: (startLoading, stopLoading, btnState) async {
//                     if (!_formKey.currentState!.validate()) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Please fix validation errors.')),
//                       );
//                       return;
//                     }
//
//                     startLoading(); // Show loader
//
//                     try {
//                       // Simulate delay if needed
//                       await Future.delayed(Duration(milliseconds: 300));
//
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Details are valid!')),
//                       );
//
//                       Estu.navigateTo(context, PersonalInfoScreen());
//                     } catch (e) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Something went wrong')),
//                       );
//                     } finally {
//                       stopLoading(); // Hide loader
//                     }
//                   },
//                 ),
//               ),
//
//               SizedBox(height: 36),
//               Center(
//                 child: TextButton(
//                   onPressed: () {
//                     Estu.navigateTo(context, PersonalInfoScreen ());
//                   },
//                   child: Text("Skip",
//                       style: GoogleFonts.mavenPro(
//                           fontSize: isTab(context) ? 14 : 16,
//                           fontWeight: FontWeight.w500,
//                           color: Color(0xFFA753A9))),
//                 ),
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildTextField({
//     required String label,
//     required TextEditingController controller,
//     required String hint,
//     TextInputType keyboardType = TextInputType.text,
//     bool obscureText = false,
//     Widget? suffixIcon,
//     String? Function(String?)? validator,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(label,
//             style: GoogleFonts.mavenPro(
//                 fontSize: isTab(context) ? 14 : 16,
//                 fontWeight: FontWeight.w500,
//                 color: Color(0xFF0C0212))),
//         SizedBox(height: 6),
//         TextFormField(
//           controller: controller,
//           keyboardType: keyboardType,
//           obscureText: obscureText,
//           decoration: InputDecoration(
//             hintText: hint,
//             hintStyle: GoogleFonts.mavenPro(
//               fontSize: isTab(context) ? 12 : 14,
//               color: Color(0xFF9C93A1),
//             ),
//             filled: true,
//             fillColor: Colors.white,
//             suffixIcon: suffixIcon,
//             suffixIconColor: Color(0xFF9C93A1).withOpacity(0.4),
//             contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//           ),
//           validator: validator,
//         ),
//       ],
//     );
//   }
// }
