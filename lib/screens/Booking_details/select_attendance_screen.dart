import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/Booking_details/booking_details.dart';
import 'package:sizer/sizer.dart';

import '../../api_service/user_api_service.dart';
import 'billing_screen.dart';

class SelectAttendeesScreen extends StatefulWidget {
  final String BookingId;
  const SelectAttendeesScreen({super.key, required this.BookingId});

  @override
  State<SelectAttendeesScreen> createState() => _SelectAttendeesScreenState();
}

class _SelectAttendeesScreenState extends State<SelectAttendeesScreen> {
  bool isLoading = false;
  bool isLoadingMore = false;
  bool isDeletingAttendee = false;
  List<Map<String, dynamic>> attendees = [];

  // Pagination variables
  int currentPage = 1;
  int totalPages = 1;
  bool hasNextPage = false;
  bool hasPrevPage = false;
  int totalRecords = 0;
  int limit = 100;

  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    getAttendeeApi();
    _setupScrollListener();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _setupScrollListener() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        if (hasNextPage && !isLoadingMore) {
          loadMoreAttendees();
        }
      }
    });
  }

  Future<void> getAttendeeApi({int page = 1}) async {
    try {
      setState(() {
        if (page == 1) {
          isLoading = true;
        } else {
          isLoadingMore = true;
        }
      });

      final response = await UserAPI().getAttendeeApi(context);

      if (response != null && response['success'] == true) {
        final Map<String, dynamic> data = response['data'];
        print('getAttendeeApi Details: $data');

        final List<dynamic> members = data['members'] ?? [];
        final Map<String, dynamic> pagination = data['pagination'] ?? {};

        setState(() {
          print(widget.BookingId.toString());
          if (page == 1) {
            // First page - replace attendees
            attendees = members.map<Map<String, dynamic>>((member) {
              return {
                'id': member['id'],
                'name': member['name']?.toString() ?? 'Unknown',
                'phone': member['contact_number']?.toString() ?? 'No contact',
                'selected': false,
                'user_id': member['user_id'],
                'status': member['status'],
                'created_at': member['created_at'],
                'updated_at': member['updated_at'],
                'user': member['user'],
              };
            }).toList();
          } else {
            // Subsequent pages - append to existing attendees
            final newAttendees = members.map<Map<String, dynamic>>((member) {
              return {
                'id': member['id'],
                'name': member['name']?.toString() ?? 'Unknown',
                'phone': member['contact_number']?.toString() ?? 'No contact',
                'selected': false,
                'user_id': member['user_id'],
                'status': member['status'],
                'created_at': member['created_at'],
                'updated_at': member['updated_at'],
                'user': member['user'],
              };
            }).toList();
            attendees.addAll(newAttendees);
          }

          // Update pagination info
          currentPage = pagination['currentPage'] ?? 1;
          totalPages = pagination['totalPages'] ?? 1;
          totalRecords = pagination['totalRecords'] ?? 0;
          hasNextPage = pagination['hasNextPage'] ?? false;
          hasPrevPage = pagination['hasPrevPage'] ?? false;
          limit = pagination['limit'] ?? 100;

          isLoading = false;
          isLoadingMore = false;
        });
      } else {
        setState(() {
          isLoading = false;
          isLoadingMore = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to load attendees')),
          );
        }
      }
    } catch (e) {
      print('Error fetching attendees: $e');
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('An error occurred while loading attendees')),
        );
      }
    }
  }

  Future<void> loadMoreAttendees() async {
    if (hasNextPage && !isLoadingMore) {
      await getAttendeeApi(page: currentPage + 1);
    }
  }

  Future<void> refreshAttendees() async {
    await getAttendeeApi(page: 1);
  }

  // Check if at least one attendee is selected
  bool get hasSelectedAttendees {
    return attendees.any((attendee) => attendee['selected'] == true);
  }

  // Get selected attendees count
  int get selectedAttendeesCount {
    return attendees.where((attendee) => attendee['selected'] == true).length;
  }

  // Print selected attendees to terminal
  void printSelectedAttendees() {
    final selectedAttendees =
        attendees.where((attendee) => attendee['selected'] == true).toList();

    print('\n=== SELECTED ATTENDEES ===');
    for (int i = 0; i < selectedAttendees.length; i++) {
      print('${i + 1}. ID: ${selectedAttendees[i]['id']}');
      print('   Name: ${selectedAttendees[i]['name']}');
      print('   Phone: ${selectedAttendees[i]['phone']}');
      print('   User ID: ${selectedAttendees[i]['user_id']}');
      print('   Status: ${selectedAttendees[i]['status']}');
      print('   ---');
    }
    print('Total Selected: ${selectedAttendees.length}');
    print('========================\n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9F9FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF5E437F), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "select_attendees".tr(),
          style: GoogleFonts.mavenPro(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF9A4DAB),
              ),
            )
          : RefreshIndicator(
              onRefresh: refreshAttendees,
              color: const Color(0xFF9A4DAB),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Add new attendee button
                    Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: 50,
                        child: Container(
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ],
                          ),
                          child: TextButton.icon(
                            onPressed: () {
                              _showAddAttendeeBottomSheet(
                                context,
                                onAttendeeUpdated: () {
                                  getAttendeeApi();
                                },
                              );
                            },
                            icon: const Icon(Icons.add,
                                color: Color(0xFF2196F3), size: 18),
                            label: Text(
                              "add_new_attendee".tr(),
                              style: GoogleFonts.mavenPro(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF2196F3),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Section title with selected count
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "select_from_saved_attendees".tr(),
                          style: GoogleFonts.mavenPro(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF7A2E66),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Attendees list
                    Expanded(
                      child: attendees.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 64,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "no_attendees_found".tr(),
                                    style: GoogleFonts.mavenPro(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey.shade600,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    "add_new_attendees_to_start".tr(),
                                    style: GoogleFonts.mavenPro(
                                      fontSize: 14,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              controller: _scrollController,
                              itemCount:
                                  attendees.length + (isLoadingMore ? 1 : 0),
                              itemBuilder: (context, index) {
                                if (index == attendees.length) {
                                  // Loading indicator at bottom
                                  return const Padding(
                                    padding: EdgeInsets.all(16),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: Color(0xFF9A4DAB),
                                      ),
                                    ),
                                  );
                                }

                                return Column(
                                  children: [
                                    _attendeeTile(attendees[index], index),
                                    const SizedBox(height: 12),
                                  ],
                                );
                              },
                            ),
                    ),

                    // Pagination info
                    if (totalPages > 1 && !isLoading)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Page $currentPage of $totalPages',
                              style: GoogleFonts.mavenPro(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            if (hasNextPage) ...[
                              const SizedBox(width: 16),
                              Text(
                                'Scroll down for more',
                                style: GoogleFonts.mavenPro(
                                  fontSize: 8.sp,
                                  color: tPrimaryColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                    // Proceed button
                    Padding(
                      padding:
                          EdgeInsets.symmetric(vertical: 1.h, horizontal: 18.w),
                      child: GestureDetector(
                        onTap: () async {
                          // First check if any attendees are selected
                          if (!hasSelectedAttendees) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content:
                                    Text("please_select_one_attendee".tr()),
                                backgroundColor: Colors.black,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                            return;
                          }

                          // Get selected attendee IDs as List
                          final selectedAttendeeIds = attendees
                              .where((attendee) => attendee['selected'] == true)
                              .map((attendee) => attendee['id'])
                              .toList();

                          // Debug print
                          print('Selected Attendee IDs: $selectedAttendeeIds');
                          print(
                              'Selected Attendee IDs type: ${selectedAttendeeIds.runtimeType}');
                          print(
                              'Selected Attendees Count: $selectedAttendeesCount');

                          try {
                            // Show loading state
                            setState(() {
                              isLoading = true;
                            });

                            final response = await UserAPI().selectAttendeeApi(
                                context, widget.BookingId, selectedAttendeeIds);

                            setState(() {
                              isLoading = false;
                            });

                            if (response != null &&
                                response['success'] == true) {
                              final data = response['data'];
                              print("Booking Data: $data");

                              // Print selected attendees for debugging
                              printSelectedAttendees();

                              // Navigate to next screen
                              Estu.navigateTo(
                                  context,
                                  BookingDetailsScreen(
                                    bookingId: widget.BookingId,
                                  ));
                            } else {
                              print(
                                  'Booking failed: ${response?['message'] ?? 'Unknown error'}');
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(response?['message'] ??
                                      "Booking_failed_Please_try_again".tr()),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() {
                              isLoading = false;
                            });
                            print('Error during booking: $e');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("generic_error".tr()),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Container(
                          height: 48,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: hasSelectedAttendees
                                ? const LinearGradient(colors: [
                                    Color(0xFF9A4DAB),
                                    Color(0xFFB84D9C)
                                  ])
                                : LinearGradient(colors: [
                                    Colors.grey.shade300,
                                    Colors.grey.shade400
                                  ]),
                          ),
                          child: Center(
                            child: Text(
                              hasSelectedAttendees
                                  ? 'Proceed with $selectedAttendeesCount attendee${selectedAttendeesCount > 1 ? 's' : ''}'
                                  : 'proceed'.tr(),
                              style: GoogleFonts.mavenPro(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: hasSelectedAttendees
                                    ? Colors.white
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _attendeeTile(Map<String, dynamic> attendee, int index) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Checkbox(
            value: attendee['selected'],
            onChanged: (val) => setState(() => attendee['selected'] = val),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
            activeColor: const Color(0xFF9A4DAB),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  attendee['name']?.toString() ?? 'Unknown',
                  style: GoogleFonts.mavenPro(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: attendee['selected'] == true
                        ? const Color(0xFF9A4DAB)
                        : Colors.black,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  attendee['phone']?.toString() ?? 'No contact',
                  style: GoogleFonts.mavenPro(
                    fontSize: 12,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: isDeletingAttendee ? null : () => _showDeleteConfirmation(context, index),
            child: _iconButton(Icons.delete_outline, Colors.red.shade400),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, int index) {
    showDialog(
      context: context,
      barrierDismissible: !isDeletingAttendee,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(
                'Delete Attendee',
                style: GoogleFonts.mavenPro(fontWeight: FontWeight.w600),
              ),
              content: Text(
                'Are you sure you want to delete ${attendees[index]['name']}?',
                style: GoogleFonts.mavenPro(),
              ),
              actions: [
                TextButton(
                  onPressed: isDeletingAttendee ? null : () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: GoogleFonts.mavenPro(
                      color: isDeletingAttendee 
                          ? Colors.grey.shade400 
                          : Colors.grey.shade600
                    ),
                  ),
                ),
                TextButton(
                  onPressed: isDeletingAttendee
                      ? null
                      : () async {
                          // Set deleting state
                          setState(() {
                            isDeletingAttendee = true;
                          });
                          setDialogState(() {});

                          try {
                            final removeattendee = await UserAPI().deleteAttendee(
                              context,
                              attendees[index]['id'],
                            );

                            if (removeattendee != null && removeattendee['success'] == true) {
                              // Remove from local list
                              setState(() {
                                attendees.removeAt(index);
                                isDeletingAttendee = false;
                              });

                              // Close dialog
                              Navigator.pop(context);

                              // Show success message
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Attendee deleted successfully'),
                                  backgroundColor: Colors.green,
                                ),
                              );

                              // Optionally refresh the list to ensure data consistency
                              await getAttendeeApi();
                            } else {
                              setState(() {
                                isDeletingAttendee = false;
                              });
                              setDialogState(() {});

                              String errorMessage = 'Failed to delete attendee';
                              if (removeattendee != null && removeattendee['message'] != null) {
                                errorMessage = removeattendee['message'].toString();
                              }

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(errorMessage),
                                  backgroundColor: Colors.red,
                                ),
                              );
                            }
                          } catch (e) {
                            setState(() {
                              isDeletingAttendee = false;
                            });
                            setDialogState(() {});

                            print('Error deleting attendee: $e');
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('An error occurred while deleting attendee'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: isDeletingAttendee
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                          ),
                        )
                      : Text(
                          'Delete',
                          style: GoogleFonts.mavenPro(color: Colors.red),
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _iconButton(IconData icon, Color color) {
    return Container(
      height: 32,
      width: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F1F4),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, size: 18, color: color),
    );
  }

  void _showAddAttendeeBottomSheet(
    BuildContext context, {
    Map<String, dynamic>? attendee,
    int? index,
    required VoidCallback onAttendeeUpdated,
  }) {
    final nameController = TextEditingController(text: attendee?['name'] ?? '');
    final phoneController =
        TextEditingController(text: attendee?['phone'] ?? '');
    bool isAddingAttendee = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            String? errorText;

            void showError(String message) {
              setModalState(() => errorText = message);
              Future.delayed(const Duration(seconds: 2), () {
                if (mounted) {
                  setModalState(() => errorText = null);
                }
              });
            }

            return Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.5,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            index != null
                                ? 'Edit attendee'
                                : 'Add_attendee'.tr(),
                            style: GoogleFonts.mavenPro(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF9A4DAB),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close,
                                color: Color(0xFF9A4DAB)),
                            onPressed: isAddingAttendee ? null : () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text("full_name".tr(),
                          style: GoogleFonts.mavenPro(
                              fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: nameController,
                        enabled: !isAddingAttendee,
                        decoration: InputDecoration(
                          hintText: "enter_full_name".tr(),
                          filled: true,
                          hintStyle: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                          ),
                          fillColor: const Color(0xFFF3F3F6),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text("mobile_number".tr(),
                          style: GoogleFonts.mavenPro(
                              fontSize: 16, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: phoneController,
                        enabled: !isAddingAttendee,
                        keyboardType: TextInputType.number,
                        maxLength: 10,
                        decoration: InputDecoration(
                          hintText: "enter_mobile_number".tr(),
                          counterText: '',
                          hintStyle: TextStyle(
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w400,
                          ),
                          filled: true,
                          fillColor: const Color(0xFFF3F3F6),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: errorText != null ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: errorText != null
                            ? Container(
                                margin: const EdgeInsets.only(top: 10),
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(color: Colors.red),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.error_outline,
                                        color: Colors.red, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        errorText!,
                                        style: const TextStyle(
                                            color: Colors.red, fontSize: 14),
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: GestureDetector(
                              onTap: isAddingAttendee ? null : () {
                                FocusScope.of(context).unfocus();
                                Navigator.pop(context);
                              },
                              child: Container(
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isAddingAttendee 
                                      ? const Color(0xFFE0E0E0)
                                      : const Color(0xFFEFEFEF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: Text(
                                    'Cancel'.tr(),
                                    style: GoogleFonts.mavenPro(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: isAddingAttendee
                                            ? Colors.grey.shade500
                                            : Colors.black),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 20),
                      Expanded(
                            child: GestureDetector(
                              onTap: isAddingAttendee ? null : () async {
                                final name = nameController.text.trim();
                                final phone = phoneController.text.trim();
                                final isValidPhone =
                                    RegExp(r'^\d{10}$').hasMatch(phone);

                                if (name.isEmpty) {
                                  showError('Please enter a valid name');
                                  return;
                                }
                                if (!isValidPhone) {
                                  showError(
                                      'Please enter a valid 10-digit phone number');
                                  return;
                                }

                                setModalState(() {
                                  isAddingAttendee = true;
                                });

                                try {
                                  final response = await UserAPI()
                                      .addAttendeeApi(context, name, phone);

                                  if (response != null &&
                                      response['success'] == true) {
                                    onAttendeeUpdated(); // Reload page
                                    Navigator.pop(context); // Close bottom sheet
                                  } else {
                                    setModalState(() {
                                      isAddingAttendee = false;
                                    });
                                    showError(
                                        'Failed to add attendee. Please try again.');
                                  }
                                } catch (e) {
                                  setModalState(() {
                                    isAddingAttendee = false;
                                  });
                                  print('Error adding attendee: $e');
                                  showError('An error occurred while adding attendee');
                                }
                              },
                              child: Container(
                                height: 44,
                                decoration: BoxDecoration(
                                  color: isAddingAttendee 
                                      ? Colors.grey.shade400
                                      : const Color(0xFF9A4DAB),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Center(
                                  child: isAddingAttendee
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                          ),
                                        )
                                      : Text(
                                          'Save'.tr(),
                                          style: GoogleFonts.mavenPro(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.white),
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}