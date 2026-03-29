import 'dart:convert';
import 'dart:io';


import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/button.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../../services/review_service.dart';
import '../../responsive.dart';
import 'SpiritualFamily.dart';

class BasicDetailsScreen extends StatefulWidget {
  final bool isFromProfile;

  const BasicDetailsScreen({Key? key, this.isFromProfile = false})
      : super(key: key);

  @override
  _BasicDetailsScreenState createState() => _BasicDetailsScreenState();
}

class _BasicDetailsScreenState extends State<BasicDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _dobController = TextEditingController();
  final _locationController = TextEditingController();
  final _belowTitleController = TextEditingController(); // ✅ Added this
  String? _selectedGender;
  String? _maritalStatus;
  bool _agreed = false;
  bool _showCheckboxError = false;
  double? _selectedLat;
  double? _selectedLng;
  String? _selectedPincode;
  final FocusNode _focusNode = FocusNode();
  List<dynamic> _predictions = [];
  bool _isLoading = false;
  String? selectedOccupation;
  int? selectedOccupationId;
  List<Map<String, dynamic>> occupations = [];
  final String apiKey = "AIzaSyClllIh9hkvXyPR_VV6wRwifyKFlA_ClJM";

  @override
  void initState() {
    super.initState();
    _fetchOccupationsAndUserDetails();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _dobController.dispose();
    _locationController.dispose();
    _belowTitleController.dispose(); // ✅ Added this
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _fetchOccupationsAndUserDetails() async {
    await fetchOccupations();
    if (widget.isFromProfile) {
      await _fetchUserDetails();
    }
  }

  Future<void> _fetchUserDetails() async {
    final response = await UserAPI().UserDetailsGetApi(context);
    if (response != null && response['success'] == true) {
      final data = response['data'];
      setState(() {
        _nameController.text = (data['name']?.toString().isNotEmpty == true)
            ? data['name'].trim()
            : '${data['fname'] ?? ''} ${data['lname'] ?? ''}'.trim();
        _dobController.text = data['dob'] ?? '';
        _selectedGender = data['gender'] ?? '';
        _maritalStatus = data['marital_status'] ?? '';
        _locationController.text = data['address'] ?? '';
        _selectedLat = double.tryParse(data['latitude']?.toString() ?? '');
        _selectedLng = double.tryParse(data['longitude']?.toString() ?? '');
        _selectedPincode = data['postal_code']?.toString() ?? '';
        _belowTitleController.text = data['below_title'] ?? '';
        _agreed = true;

        // Set selectedOccupation only if it exists in occupations
        final occupationName = data['occupation_name'] ?? '';
        final matchingOccupation = occupations.firstWhere(
          (dept) => dept['name'] == occupationName,
          orElse: () => {'id': null, 'name': null},
        );
        if (matchingOccupation['name'] != null) {
          selectedOccupation = matchingOccupation['name'];
          selectedOccupationId = matchingOccupation['id'];
        } else {
          selectedOccupation = null;
          selectedOccupationId = null;
        }
      });

      // ✅ Fetch bio from Profile API if it's missing in basic-details
      if (widget.isFromProfile && (data['below_title'] == null || data['below_title'].toString().isEmpty)) {
        final profileResponse = await UserAPI().ProfileGetApi(context);
        if (profileResponse != null && profileResponse['success'] == true) {
          final profileData = profileResponse['data']?['user'];
          if (profileData != null && profileData['below_title'] != null) {
            setState(() {
              _belowTitleController.text = profileData['below_title'];
            });
          }
        }
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Failed to load user details. Please try again.'.tr())),
      );
    }
  }

  Future<void> fetchOccupations() async {
    final response = await UserAPI().OccupationsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      setState(() {
        occupations = data
            .map((item) => {
                  'id': item['id'],
                  'name': item['name'],
                })
            .toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed_to_load_departments'.tr())),
      );
    }
  }

  Future<void> _onSearchChanged(String input) async {
    if (input.isEmpty) {
      setState(() => _predictions = []);
      return;
    }
    setState(() => _isLoading = true);
    final String url =
        "https://maps.googleapis.com/maps/api/place/autocomplete/json"
        "?input=$input"
        "&key=$apiKey"
        "&types=address"
        "&components=country:in"
        "&language=en";
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    if (data['status'] == 'OK') {
      setState(() {
        _predictions = data['predictions'];
        _isLoading = false;
      });
    } else {
      setState(() {
        _predictions = [];
        _isLoading = false;
      });
    }
  }

  Future<void> _selectPrediction(String placeId) async {
    final detailUrl =
        "https://maps.googleapis.com/maps/api/place/details/json?place_id=$placeId&key=$apiKey";
    final response = await http.get(Uri.parse(detailUrl));
    final data = json.decode(response.body);
    if (data['status'] == 'OK') {
      final result = data['result'];
      final address = result['formatted_address'];
      final name = result['name'];
      final lat = result['geometry']['location']['lat'];
      final lng = result['geometry']['location']['lng'];
      String? postalCode;
      final components = result['address_components'] as List<dynamic>;
      for (var component in components) {
        final types = List<String>.from(component['types']);
        if (types.contains('postal_code')) {
          postalCode = component['long_name'];
          break;
        }
      }
      if (postalCode == null) {
        final match = RegExp(r'\b\d{5,6}\b').firstMatch(address);
        if (match != null) {
          postalCode = match.group(0);
        }
      }
      if (postalCode == null) {
        postalCode = await getPostalCodeFromCoordinates(lat, lng);
      }
      setState(() {
        _locationController.text = "$name, $address";
        _selectedLat = lat;
        _selectedLng = lng;
        _selectedPincode = postalCode;
        _predictions = [];
      });
      _focusNode.unfocus();
      debugPrint("Selected Location LatLng: ($_selectedLat, $_selectedLng)");
      debugPrint("Postal Code: $_selectedPincode");
    } else {
      debugPrint("Failed to fetch place details: ${data['status']}");
    }
  }

  Future<String?> getPostalCodeFromCoordinates(double lat, double lng) async {
    final url =
        "https://maps.googleapis.com/maps/api/geocode/json?latlng=$lat,$lng&key=$apiKey";
    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);
    if (data['status'] == 'OK') {
      final results = data['results'] as List;
      for (var result in results) {
        final components = result['address_components'] as List;
        for (var component in components) {
          final types = List<String>.from(component['types']);
          if (types.contains('postal_code')) {
            return component['long_name'];
          }
        }
      }
    }
    return null;
  }

  Future<void> _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      _dobController.text = DateFormat('yyyy-MM-dd').format(picked);
    }
  }

  void _submitForm() async {
    setState(() {
      _showCheckboxError = !_agreed;
    });
    if (_formKey.currentState!.validate() &&
        _selectedGender != null &&
        _maritalStatus != null &&
        _locationController.text.isNotEmpty &&
        _nameController.text.isNotEmpty &&
        _dobController.text.isNotEmpty &&
        _agreed &&
        selectedOccupation != null) {
      print("Full Name: ${_nameController.text}");
      print("DOB: ${_dobController.text}");
      print("Gender: $_selectedGender");
      print("Marital Status: $_maritalStatus");
      print("Accepted Policy: $_agreed");
      print("Location: ${_locationController.text}");
      debugPrint("Postal Code: $_selectedPincode");
      debugPrint("Selected Location LatLng: ($_selectedLat, $_selectedLng)");
      print("Selected Occupation: $selectedOccupation");

      final result = await UserAPI().BasicDetails(
        context,
        _nameController.text,
        _dobController.text,
        _selectedGender!,
        _maritalStatus!,
        _selectedLat.toString(),
        _selectedLng.toString(),
        _selectedPincode ?? "",
        _locationController.text,
        selectedOccupationId ?? 0,
        belowTitle: _belowTitleController.text.trim(), // ✅ Added this
      );

      if (result != null && result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isFromProfile
                  ? "Profile_updated_successfully".tr()
                  : "Form_submitted_successfully".tr(),
            ),
          ),
        );
        if (widget.isFromProfile) {
          // Trigger Review Prompt on positive moment
          ReviewService.maybeShowReviewPrompt(isPositiveMoment: true);
          Navigator.pop(context);
        } else {
          Estu.navigateTo(context, SpiritualFamilyScreen());
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.isFromProfile
                  ? "Update_failed_Please_try_again.".tr()
                  : "Submission_failed_Please_try_again.".tr(),
            ),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Please_complete_all_required_fields".tr())),
      );
    }
  }

  Widget _buildSelectableButton(
      String label, String? groupValue, Function(String) onTap) {
    final isSelected = groupValue == label;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => onTap(label)),
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 1.7.h),
          margin: EdgeInsets.symmetric(horizontal: 0.5.w),
          decoration: BoxDecoration(
            border: Border.all(color: isSelected ? skite : transparent),
            borderRadius: BorderRadius.circular(12),
            color: appWhiteColour,
          ),
          alignment: Alignment.center,
          child: TextWidget(
            text: label,
            color: isSelected ? Colors.purple : tLiteGrey,
            fontWeight: FontWeight.w400,
            fontSize: isTab(context) ? 9.sp : 12.sp,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (widget.isFromProfile) {
          return true;
        }

        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: appWhiteColour,
            title: Text("Exit_App".tr()), // ✅ Localized
            content: Text("Exit_App_Confirmation".tr()), // ✅ Localized
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("Cancel".tr()), // ✅ Localized
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Exit".tr()), // ✅ Localized
              ),
            ],
          )
          ,
        );

        if (shouldExit == true) {
          if (Platform.isAndroid) {
            SystemNavigator.pop();
          } else if (Platform.isIOS) {
            exit(0);
          }
        }

        return false;
      },
      child: Scaffold(
        backgroundColor: appBackgroundColour,
        appBar: AppBar(
          scrolledUnderElevation: 0,
          backgroundColor: appBackgroundColour,
          leading: Padding(
            padding: EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () async {
                if (widget.isFromProfile) {
                  Navigator.pop(context);
                } else {
                  final shouldExit = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      backgroundColor: appWhiteColour,
                      title: Text("Exit App"),
                      content: Text("Are you sure you want to exit the app?"),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text("Cancel"),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: Text("Exit"),
                        ),
                      ],
                    ),
                  );

                  if (shouldExit == true) {
                    if (Platform.isAndroid) {
                      SystemNavigator.pop();
                    } else if (Platform.isIOS) {
                      exit(0);
                    }
                  }
                }
              },
              child: Image.asset(
                Images.backArrowIcon,
                height: 4.h,
                width: 4.w,
              ),
            ),
          ),
          title: TextWidget(
            text: widget.isFromProfile
                ? "Edit_Profile".tr()
                : "Basic_Details".tr(),
            fontSize: isTab(context) ? 15.sp : 17.sp,
            fontWeight: FontWeight.w700,
            fontFamily: AppFontFamily.mavenPro,
            color: appbodarColour,
          ),
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextWidget(
                  text: widget.isFromProfile
                      ? "Update_Your_Details".tr()
                      : "Tell_Us_About_Yourself".tr(),
                  fontSize: isTab(context) ? 15.sp : 17.sp,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppFontFamily.mavenPro,
                  color: appbodarColour,
                ),
                SizedBox(height: 1.h),
                TextWidget(
                  text: widget.isFromProfile
                      ? "Modify_your_information_below.".tr()
                      : "This_helps_us_personalize_your_spiritual_journey."
                          .tr(),
                  fontSize: isTab(context) ? 9.sp : 11.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFontFamily.mavenPro,
                  color: Black1Colour,
                ),
                SizedBox(height: 4.h),
                _buildLabeledField(
                  label: "Full_Name".tr(),
                  child: TextFormField(
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r"[a-zA-Z\s]")),
                      LengthLimitingTextInputFormatter(25),
                    ],
                    controller: _nameController,
                    decoration: _inputDecoration("Enter_name".tr()),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Name_is_required'.tr()
                        : null,
                  ),
                ),
                SizedBox(height: 4.h),
                _buildLabeledField(
                  label: "Bio".tr(), // ✅ using "Bio" as the label for below_title
                  child: TextFormField(
                    controller: _belowTitleController,
                    maxLines: 3,
                    decoration: _inputDecoration("Enter_your_bio".tr()),
                  ),
                ),
                SizedBox(height: 4.h),
                _buildLabeledField(
                  label: "Date_of_Birth".tr(),
                  child: TextFormField(
                    controller: _dobController,
                    readOnly: true,
                    onTap: _selectDate,
                    decoration: _inputDecoration("Enter_date".tr()).copyWith(
                      suffixIcon: IconButton(
                        icon: Image.asset(
                          Images.calender,
                          width: 4.w,
                          height: 4.h,
                        ),
                        onPressed: _selectDate,
                      ),
                    ),
                    validator: (value) => value == null || value.isEmpty
                        ? 'Date_of_Birth_is_required'.tr()
                        : null,
                  ),
                ),
                SizedBox(height: 4.w),
                TextWidget(
                  text: "Gender".tr(),
                  fontSize: isTab(context) ? 11.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFontFamily.mavenPro,
                  color: tBlack,
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    _buildSelectableButton("Male".tr(), _selectedGender,
                        (val) => _selectedGender = val),
                    _buildSelectableButton("Female".tr(), _selectedGender,
                        (val) => _selectedGender = val),
                    _buildSelectableButton("Other".tr(), _selectedGender,
                        (val) => _selectedGender = val),
                  ],
                ),
                if (_selectedGender == null)
                  Padding(
                    padding: EdgeInsets.only(left: 1.w, top: 1.h),
                    child: TextWidget(
                      text: "Please_select_gender".tr(),
                      fontSize: isTab(context) ? 6.sp : 9.sp,
                      fontWeight: FontWeight.w500,
                      color: appErrorColor,
                    ),
                  ),
                SizedBox(height: 4.h),
                TextWidget(
                  text: "Marital_Status".tr(),
                  fontSize: isTab(context) ? 11.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFontFamily.mavenPro,
                  color: tBlack,
                ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    _buildSelectableButton("Married".tr(), _maritalStatus,
                        (val) => _maritalStatus = val),
                    _buildSelectableButton("Unmarried".tr(), _maritalStatus,
                        (val) => _maritalStatus = val),
                    _buildSelectableButton("Divorce".tr(), _maritalStatus,
                        (val) => _maritalStatus = val),
                  ],
                ),
                if (_maritalStatus == null)
                  Padding(
                    padding: EdgeInsets.only(left: 0.5.w, top: 0.8.h),
                    child: TextWidget(
                      text: "Please_select_martial_status".tr(),
                      fontSize: isTab(context) ? 7.sp : 9.sp,
                      fontWeight: FontWeight.w500,
                      color: appErrorColor,
                    ),
                  ),
                SizedBox(height: 4.h),
                _buildLocationField(),
                SizedBox(height: 3.h),
                TextWidget(
                  text: "Select_Occupation".tr(),
                  fontSize: isTab(context) ? 11.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFontFamily.mavenPro,
                  color: tBlack,
                ),
                SizedBox(height: 1.h),
                SearchableDropdown(
                  items: occupations,
                  selectedValue: selectedOccupation,
                  hintText:selectedOccupation == null ? 'Please select an occupation' :'$selectedOccupation'  ,
                  searchHintText:selectedOccupation ==  null ? 'Please select an occupation' :'$selectedOccupation' ,
                  onChanged: (Map<String, dynamic>? selectedItem) {
                    setState(() {
                      if (selectedItem != null) {
                        selectedOccupation = selectedItem['name'];
                        selectedOccupationId = selectedItem['id'];
                      } else {
                        selectedOccupation = null;
                        selectedOccupationId = null;
                      }
                    });
                  },
                  validator: (value) =>
                  selectedOccupation == null ? 'Please select an occupation' : null,
                ),
                SizedBox(height: 20),

                SizedBox(height: 20),

                SizedBox(height: 3.h),
                SizedBox(height: 4.h),
                if(widget.isFromProfile==false)
                Row(
                  children: [
                    Theme(
                      data: Theme.of(context).copyWith(
                        unselectedWidgetColor: appBlueColour,
                      ),
                      child: Checkbox(
                        hoverColor: tPurple1,
                        value: _agreed,
                        activeColor: tPurple1,
                        checkColor: tWhite,
                        onChanged: (val) {
                          setState(() {
                            _agreed = val!;
                            if (_agreed) _showCheckboxError = false;
                          });
                        },
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        children: [
                          TextWidget(
                            text: "I_accept_Privacy".tr(),
                            fontSize: isTab(context) ? 9.sp : 11.sp,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppFontFamily.mavenPro,
                            color: Black1Colour,
                          ),
                          SizedBox(width: 1.w),
                          GestureDetector(
                            onTap: () => _launchURL(PRIVACYPOLICY),
                            child: TextWidget(
                              text: "Policy".tr(),
                              color: blue,
                              fontWeight: FontWeight.w400,
                              fontSize: isTab(context) ? 10.sp : 11.sp,
                            ),
                          ),
                          Text(" & ".tr()),
                          GestureDetector(
                            onTap: () => _launchURL(TERM_AND_CONDITION),
                            child: TextWidget(
                              text: "Terms".tr(),
                              color: Colors.blue,
                              fontWeight: FontWeight.w400,
                              fontSize: isTab(context) ? 10.sp : 11.sp,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                if (_showCheckboxError)

                  Padding(
                    padding: EdgeInsets.only(left: 1.w, top: 0.5.h),
                    child: TextWidget(
                      text: "You_must_accept_the_policy_to_continue.".tr(),
                      fontSize: isTab(context) ? 10.sp : 12.sp,
                      fontWeight: FontWeight.w400,
                      color: red,
                    ),
                  ),
                SizedBox(height: 5.h),
                Center(
                  child: Button(
                    height: 5.5.h,
                    width: 55.w,
                    textcolor: Colors.white,
                    bottonText:
                        widget.isFromProfile ? 'Update'.tr() : 'Next'.tr(),
                    onTap: (startLoading, stopLoading, btnState) {
                      startLoading();
                      Future.delayed(Duration(milliseconds: 300), () {
                        _submitForm();
                        stopLoading();
                      });
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.mavenPro(
        fontSize: isTab(context) ? 9.sp : 11.sp,
        color: tLiteGrey,
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      filled: true,
      fillColor: tWhite,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: red),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: red),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint.tr(),
      hintStyle: GoogleFonts.mavenPro(
        fontSize: isTab(context) ? 9.sp : 11.sp,
        color: tLiteGrey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.7.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Widget _buildLabeledField({required String label, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextWidget(
          text: label.tr(),
          fontSize: isTab(context) ? 11.sp : 13.sp,
          fontWeight: FontWeight.w500,
          fontFamily: AppFontFamily.mavenPro,
          color: appPrimaryTextColour,
        ),
        SizedBox(height: 1.h),
        child,
      ],
    );
  }

  Widget _buildLocationField() {
    return _buildLabeledField(
      label: "Area_of_Stay",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _locationController,
            focusNode: _focusNode,
            readOnly: false,
            onChanged: _onSearchChanged,
            decoration: _inputDecoration("Select_Location".tr()).copyWith(
              suffixIcon: _isLoading
                  ? Padding(
                      padding: EdgeInsets.all(10),
                      child: SizedBox(
                        width: isTab(context) ? 10.sp : 12.sp,
                        height: isTab(context) ? 10.sp : 12.sp,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : Padding(
                      padding: EdgeInsets.all(12.0),
                      child: Image.asset(
                        Images.location,
                        width: 2.w,
                        height: 2.h,
                      ),
                    ),
            ),
            validator: (value) => value == null || value.isEmpty
                ? 'Area_of_Stay_is_required'.tr()
                : null,
          ),
          SizedBox(height: 0.7.h),
          if (_predictions.isNotEmpty)
            Container(
              height: 30.h,
              decoration: BoxDecoration(
                color: appWhiteColour,
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(4),
              ),
              child: ListView.builder(
                itemCount: _predictions.length,
                itemBuilder: (context, index) {
                  final prediction = _predictions[index];
                  return ListTile(
                    leading:
                        Icon(Icons.location_on_outlined, color: Colors.red),
                    title: Text(prediction['description']),
                    onTap: () => _selectPrediction(prediction['place_id']),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }
}

class SearchableDropdown extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final String? selectedValue;
  final String hintText;
  final String searchHintText;
  final Function(Map<String, dynamic>?) onChanged;
  final String? Function(String?)? validator;

  const SearchableDropdown({
    Key? key,
    required this.items,
    this.selectedValue,
    required this.hintText,
    required this.searchHintText,
    required this.onChanged,
    this.validator,
  }) : super(key: key);

  @override
  State<SearchableDropdown> createState() => _SearchableDropdownState();
}

class _SearchableDropdownState extends State<SearchableDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _filteredItems = [];
  bool _isDropdownOpen = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _filteredItems = widget.items;
    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isDropdownOpen) {
        _closeDropdown();
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _closeDropdown();
    super.dispose();
  }

  void _filterItems(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredItems = widget.items;
      } else {
        _filteredItems = widget.items
            .where((item) =>
            item['name'].toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
    });
    _updateOverlay();
  }

  void _openDropdown() {
    if (_isDropdownOpen) return;

    _isDropdownOpen = true;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeDropdown() {
    if (!_isDropdownOpen) return;

    _isDropdownOpen = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _updateOverlay() {
    if (_isDropdownOpen) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Size size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0.0, size.height + 4.0),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              constraints: BoxConstraints(
                maxHeight: 200,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: _filteredItems.isEmpty
                  ? Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'No results found',
                  style: GoogleFonts.mavenPro(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              )
                  : ListView.builder(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _filteredItems.length,
                itemBuilder: (context, index) {
                  final item = _filteredItems[index];
                  return InkWell(
                    onTap: () {
                      widget.onChanged(item);
                      _searchController.text = item['name'];
                      _closeDropdown();
                      _focusNode.unfocus();
                    },
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        border: index < _filteredItems.length - 1
                            ? Border(
                          bottom: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ),
                        )
                            : null,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              item['name'],
                              style: GoogleFonts.mavenPro(
                                fontSize: 14,
                                color: Colors.black87,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                          if (widget.selectedValue == item['name'])
                            Icon(
                              Icons.check,
                              color: Theme.of(context).primaryColor,
                              size: 18,
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CompositedTransformTarget(
      link: _layerLink,
      child: FormField<String>(
        validator: widget.validator,
        builder: (FormFieldState<String> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if (_isDropdownOpen) {
                    _closeDropdown();
                  } else {
                    _openDropdown();
                  }
                  _focusNode.requestFocus();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: field.hasError
                        ? Border.all(color: Colors.red, width: 1)
                        : Border.all(color: Colors.grey.shade300, width: 1),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Icon(
                          Icons.search,
                          size: 24,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          decoration: InputDecoration(
                            hintText: widget.searchHintText,
                            border: InputBorder.none,
                            hintStyle: GoogleFonts.mavenPro(
                              color: const Color(0xFF5B6F84),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          onChanged: (value) {
                            _filterItems(value);
                            if (!_isDropdownOpen) {
                              _openDropdown();
                            }
                          },
                          onTap: () {
                            if (!_isDropdownOpen) {
                              _openDropdown();
                            }
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: Icon(
                          _isDropdownOpen
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: Colors.grey.shade600,
                          size: 24,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 16.0),
                  child: Text(
                    field.errorText!,
                    style: GoogleFonts.mavenPro(
                      color: Colors.red,
                      fontSize: 12,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}