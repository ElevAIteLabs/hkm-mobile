import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/homePage/home_page.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../api_service/user_api_service.dart';
import '../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../constants/constants.dart';
import '../../globalwidget/button.dart';
import '../responsive.dart';

import 'textfildcustome.dart'; // import the reusable widget

class DonationForm extends StatefulWidget {
  @override
  _DonationFormState createState() => _DonationFormState();
}

class _DonationFormState extends State<DonationForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _amountController =
      TextEditingController(text: '1116');
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _panController = TextEditingController();
  final TextEditingController _houseNoController = TextEditingController();
  final TextEditingController _buildingNameController = TextEditingController();
  final TextEditingController _streetNameController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();

  bool _isLoadingCategories = true;
  bool _showTaxExemption = true; // because initial amount 1116 > 999
  bool _showAddressForm = false;

  String? _selectedCategory;
  int? _selectedCategoryId;
  List<Map<String, dynamic>> _categories = [];

  late Razorpay _razorpay;

  @override
  @override
  void initState() {
    super.initState();
    fetchCategories();
    _fetchUserDetails();

    _amountController.addListener(() {
      final amount = int.tryParse(_amountController.text) ?? 0;
      if (amount >= 1000) {
        if (!_showTaxExemption) {
          setState(() {
            _showTaxExemption = true;
          });
        }
      } else {
        if (_showTaxExemption) {
          setState(() {
            _showTaxExemption = false;
            _showAddressForm = false;
          });
        }
      }
    });

    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    _amountController.dispose();
    _nameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _panController.dispose();
    _houseNoController.dispose();
    _buildingNameController.dispose();
    _streetNameController.dispose();
    _locationController.dispose();
    _pinCodeController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    super.dispose();
  }

  Future<void> _fetchUserDetails() async {
    final response = await UserAPI().UserDetailsGetApi(context);
    if (response != null && response['success'] == true) {
      final data = response['data'];
      setState(() {
        _nameController.text = data['name']?.trim() ?? '';
        _mobileController.text = data['contact_number']?.trim() ?? '';
        _emailController.text = data['email']?.trim() ?? '';
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Failed to load user details. Please try again.'.tr())),
      );
    }
  }

  void fetchCategories() async {
    final response = await UserAPI().GetDonationCategoriesApi(context);
    if (response != null && response['success'] == true) {
      setState(() {
        _categories =
            (response['categories'] as List).cast<Map<String, dynamic>>();
        _isLoadingCategories = false;
      });
    } else {
      setState(() {
        _isLoadingCategories = false;
      });
    }
  }

  void _clearForm() {
    _amountController.clear();
    _panController.clear();
    _houseNoController.clear();
    _buildingNameController.clear();
    _streetNameController.clear();
    _locationController.clear();
    _pinCodeController.clear();
    _cityController.clear();
    _stateController.clear();
    setState(() {
      _selectedCategory = null;
      _selectedCategoryId = null;
      _showAddressForm = false;
      _showTaxExemption = false;
    });
  }

  void _printDonationDetails() {
    print('=== Donation Details ===');
    print('Category: $_selectedCategory (ID: $_selectedCategoryId)');
    print('Amount: ${_amountController.text}');
    print('Name: ${_nameController.text}');
    print('Mobile: ${_mobileController.text}');
    print('Email: ${_emailController.text}');
    if (_showAddressForm) {
      print('PAN: ${_panController.text}');
      print('House No: ${_houseNoController.text}');
      print('Building Name: ${_buildingNameController.text}');
      print('Street Name: ${_streetNameController.text}');
      print('Location: ${_locationController.text}');
      print('Pin Code: ${_pinCodeController.text}');
      print('City: ${_cityController.text}');
      print('State: ${_stateController.text}');
    }
    print('=======================');
  }

  // *** UPDATED PAYMENT SUCCESS HANDLER WITH NAVIGATION DIALOG ***
  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    print("Payment ID: ${response.paymentId}");
    print("Order ID: ${response.orderId}");
    print("Signature: ${response.signature}");

    var paymentID = response.paymentId ?? '';
    var orderID = response.orderId ?? '';
    var signature = response.signature ?? '';

    try {
      final paymentResponse = await UserAPI().paymentsuccessapirezo(
        context,
        paymentID,
        signature,
        orderID,
      );

      if (paymentResponse != null && paymentResponse['success'] == true) {
        // Payment confirmed by server

        _clearForm();
        Estu.forceNavigateTo(context, BottomNavigation(selectedIndex: 0));
        // Show non-dismissible success dialog with amount and navigation button
        showDialog(
          context: context,
          barrierDismissible: false, // Prevent dismissing by tapping outside
          builder: (context) {
            return WillPopScope(
              onWillPop: () async => false, // Disable back button
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Big green circle with check icon
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 80,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Title Text
                    Text(
                      'Thank_You_for_Your_Donation!'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Message Text
                    Text(
                      'Your_generous_contribution_supports_the_upkeep_and_growth_of_our_temple._We_sincerely_appreciate_your_kindness_and_devotion.'.tr(),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
                actionsAlignment: MainAxisAlignment.center,
                actions: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: tPrimaryColor,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop(); // Close dialog
                      },
                      child: Text(
                        'Dismiss'.tr(),
                        style: TextStyle(
                            color: tWhite,
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      } else {
        // Server did not confirm payment success
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(paymentResponse?['message'] ??
                'Payment verification failed. Please contact support.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      print('Error during payment success API call: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error verifying payment. Please try again."),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Payment Failed: ${response.message}"),
        backgroundColor: Colors.red,
      ),
    );
    print("Payment Error: ${response.code} - ${response.message}");
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("External Wallet: ${response.walletName}"),
        backgroundColor: Colors.blue,
      ),
    );
    print("External Wallet: ${response.walletName}");
  }

  void _openRazorpay(
    String orderId,
    int amount,
    var rezorKey,
  ) {
    var options = {
      'key': rezorKey, // Replace with your Razorpay key id
      'amount': amount * 100, // amount in paise
      'order_id': orderId,
      'name': 'Donation',
      'description': 'Donation for $_selectedCategory',
      'prefill': {
        'contact': _mobileController.text,
        'email': _emailController.text,
        'name': _nameController.text,
      },
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      print('Error opening Razorpay: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error opening payment gateway"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        forceMaterialTransparency: true,
        scrolledUnderElevation: 0.0,
        backgroundColor: appBackgroundColour,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              'assets/icons/back_appbar.png',
              height: 20,
              width: 20,
            ),
          ),
        ),
        title: Text(
          "Donate_for_a_cause".tr(),
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: isTab(context) ? 12.sp : 14.sp,
          ),
        ),
        elevation: 1,
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextInputField(
                controller: _nameController,
                label: 'Donor_Name*'.tr(),
                enabled: false,
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                  LengthLimitingTextInputFormatter(50),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please_enter_your_name'.tr();
                  }
                  if (value.length < 2) {
                    return 'Name_must_be_at_least_2_characters'.tr();
                  }
                  return null;
                },
              ),
              TextInputField(
                controller: _mobileController,
                label: 'Mobile_Number*'.tr(),
                enabled: false,
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),

              // Email (disabled)
              TextInputField(
                controller: _emailController,
                label: 'E-Mail_ID*'.tr(),
                enabled: false,
                keyboardType: TextInputType.emailAddress,
                maxLength: 100,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please_enter_your_email'.tr();
                  }
                  final emailRegex =
                  RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                  if (!emailRegex.hasMatch(value)) {
                    return 'Please_enter_a_valid_email'.tr();
                  }
                  return null;
                },
              ),
              // Category Dropdown
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Category*'.tr(),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w600,
                    color: Color.fromARGB(130, 0, 0, 0),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                dropdownColor: Colors.white,
                value: _selectedCategory,
                hint: Text('Select_Category'.tr()),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please_select_a_category'.tr();
                  }
                  return null;
                },
                items: _categories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category['category'].toString().trim(),
                    child: _isLoadingCategories
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(category['category'].toString().trim()),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value;
                    _selectedCategoryId = _categories.firstWhere((cat) =>
                        cat['category'].toString().trim() == value)['id'];
                  });
                },
              ),
              SizedBox(
                height: 2.h,
              ),
              // Amount Field
              TextInputField(
                controller: _amountController,
                label: 'Enter_Amount*'.tr(),
                hintText: 'Enter_amount'.tr(),
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please_enter_an_amount'.tr();
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount < 1) {
                    return 'Amount_must_be_at_least_1'.tr();
                  }
                  return null;
                },
              ),

              // Donor Name (disabled)


              if (_showTaxExemption)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _showAddressForm,
                          onChanged: (value) {
                            setState(() {
                              _showAddressForm = value ?? false;
                            });
                          },
                        ),
                        Expanded(
                          child: Text(
                            'Tax_Exemption_Check'.tr(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tax_Exemption_Info'.tr(),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),

              if (_showAddressForm) ...[
                TextInputField(
                  controller: _panController,
                  label: 'PAN_Number*'.tr(),
                  hintText: 'PAN_Example'.tr(),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[A-Z0-9]')),
                    LengthLimitingTextInputFormatter(10),
                    TextInputFormatter.withFunction((oldValue, newValue) {
                      return TextEditingValue(
                        text: newValue.text.toUpperCase(),
                        selection: newValue.selection,
                      );
                    }),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_PAN_Number'.tr();
                    }
                    final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
                    if (!panRegex.hasMatch(value)) {
                      return 'Enter_Valid_PAN'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _houseNoController,
                  label: 'House_No*'.tr(),
                  hintText: 'Enter_House_No'.tr(),
                  inputFormatters: [LengthLimitingTextInputFormatter(50)],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_House_No_Validation'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _buildingNameController,
                  label: 'Building_Name*'.tr(),
                  hintText: 'Enter_Building_Name'.tr(),
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_Building_Name_Validation'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _streetNameController,
                  label: 'Street_Name*'.tr(),
                  hintText: 'Enter_Street_Name'.tr(),
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_Street_Name_Validation'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _locationController,
                  label: 'Location*'.tr(),
                  hintText: 'Enter_Location'.tr(),
                  inputFormatters: [LengthLimitingTextInputFormatter(100)],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_Location_Validation'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _pinCodeController,
                  label: 'PIN_Code*'.tr(),
                  hintText: 'PIN_Example'.tr(),
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(6),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_PIN_Code'.tr();
                    }
                    if (value.length != 6) {
                      return 'PIN_Code_6_Digits'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _cityController,
                  label: 'City*'.tr(),
                  hintText: 'Enter_City'.tr(),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                    LengthLimitingTextInputFormatter(50),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_City_Validation'.tr();
                    }
                    return null;
                  },
                ),
                TextInputField(
                  controller: _stateController,
                  label: 'State*'.tr(),
                  hintText: 'Enter_State'.tr(),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z ]')),
                    LengthLimitingTextInputFormatter(50),
                  ],
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Enter_State_Validation'.tr();
                    }
                    return null;
                  },
                ),
              ],
              SizedBox(
                height: 4.h,
              ),
              SizedBox(
                height: 6.h,
                width: MediaQuery.of(context).size.width * 0.6,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tPrimaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) return;

                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (_) =>
                          const Center(child: CircularProgressIndicator()),
                    );

                    try {
                      int amount = int.parse(_amountController.text);
                      int categoryId = _selectedCategoryId ?? 1;
                      int taxType = _showAddressForm ? 1 : 0;

                      var panNumber =
                          _showAddressForm ? _panController.text : null;
                      var houseNumber =
                          _showAddressForm ? _houseNoController.text : null;
                      var houseName = _showAddressForm
                          ? _buildingNameController.text
                          : null;
                      var street =
                          _showAddressForm ? _streetNameController.text : null;
                      var location =
                          _showAddressForm ? _locationController.text : null;
                      int? pinCode = _showAddressForm
                          ? int.tryParse(_pinCodeController.text)
                          : null;
                      String city =
                          _showAddressForm ? _cityController.text : "";
                      String state =
                          _showAddressForm ? _stateController.text : "";

                      _printDonationDetails();

                      final response = await UserAPI().DontionPostApi(
                        context,
                        amount,
                        categoryId,
                        taxType,
                        panNumber,
                        houseNumber,
                        houseName,
                        street,
                        location,
                        pinCode ?? 0,
                        city,
                        state,
                      );

                      Navigator.of(context).pop(); // hide loading dialog

                      if (response != null && response['success'] == true) {
                        // Extract Razorpay order ID from response
                        final razorpayOrder = response['razorpayOrder'];
                        String orderId = razorpayOrder != null
                            ? razorpayOrder['id'] ?? ''
                            : '';
                        var rezorkry = response['razor_pay_id'];

                        // Extract amount from razorpayOrder for consistency
                        int razorpayAmount = razorpayOrder != null
                            ? (razorpayOrder['amount']) ~/ 100
                            : amount; // amount in INR

                        if (orderId.isNotEmpty) {
                          _openRazorpay(
                            orderId,
                            razorpayAmount,
                            rezorkry,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Payment order ID missing. Please contact support.'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }

                        _clearForm();
                      } else {
                        String errorMessage = response?['message'] ??
                            "Something went wrong. Please try again.";
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(errorMessage),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    } catch (e) {
                      Navigator.of(context)
                          .pop(); // hide loading dialog on error
                      print('Error in donation submission: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content:
                              Text("Something went wrong. Please try again."),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Donate_Now'.tr(),
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: tWhite,
                      fontSize: isTab(context) ? 12.sp : 14.sp,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
