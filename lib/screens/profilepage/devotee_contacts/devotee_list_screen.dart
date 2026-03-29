import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import 'add_devotee_screen.dart';
import 'edit_devotee_screen.dart';

class DevoteeListScreen extends StatefulWidget {
  const DevoteeListScreen({super.key});

  @override
  State<DevoteeListScreen> createState() => _DevoteeListScreenState();
}

class _DevoteeListScreenState extends State<DevoteeListScreen> {
  List<dynamic> _contacts = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchContacts();
  }

  Future<void> _fetchContacts() async {
    setState(() => _isLoading = true);
    final response = await UserAPI().getDevoteeContacts(context);
    setState(() => _isLoading = false);

    if (response != null && response['success'] == true) {
      setState(() {
        _contacts = response['data'] ?? [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBgColor,
      appBar: AppBar(
        title: Text(
          "My Devotees",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 18.sp,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: skite),
            onPressed: () async {
              final result = await Estu.navigateTo(context, const AddDevoteeScreen());
              if (result == true) {
                _fetchContacts();
              }
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _fetchContacts,
        color: skite,
        child: _isLoading
            ? _buildShimmerGrid()
            : _contacts.isEmpty
                ? _buildEmptyState()
                : _buildContactList(),
      ),
      floatingActionButton: _contacts.isNotEmpty
          ? FloatingActionButton(
              onPressed: () async {
                final result = await Estu.navigateTo(context, const AddDevoteeScreen());
                if (result == true) {
                  _fetchContacts();
                }
              },
              backgroundColor: skite,
              child: const Icon(Icons.person_add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildContactList() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _contacts.length,
      itemBuilder: (context, index) {
        final contact = _contacts[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                spreadRadius: 0,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.all(16),
            leading: CircleAvatar(
              backgroundColor: skite.withOpacity(0.1),
              radius: 28,
              child: const Icon(Icons.person, color: skite, size: 28),
            ),
            title: Text(
              contact['name'] ?? 'Unknown',
              style: GoogleFonts.mavenPro(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(Icons.phone, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(
                      contact['mobile_number'] ?? 'N/A',
                      style: GoogleFonts.nunito(color: Colors.grey[700]),
                    ),
                  ],
                ),
                if (contact['met_at'] != null && contact['met_at'].toString().isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        "Met at: ${contact['met_at']}",
                        style: GoogleFonts.nunito(
                          color: skite.withOpacity(0.7),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.edit_outlined, color: skite),
              onPressed: () async {
                final result = await Estu.navigateTo(
                    context, EditDevoteeScreen(contact: contact));
                if (result == true) {
                  _fetchContacts(); // refresh list after edit
                }
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            "No devotees added yet",
            style: GoogleFonts.mavenPro(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.black54,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Start adding contacts of people you met",
            style: GoogleFonts.nunito(color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () async {
              final result = await Estu.navigateTo(context, const AddDevoteeScreen());
              if (result == true) {
                _fetchContacts();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: skite,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text("Add Devotee", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildShimmerGrid() {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: 5,
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            height: 90,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        );
      },
    );
  }
}
