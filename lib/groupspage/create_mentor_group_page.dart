import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../api_service/user_api_service.dart';
import '../constants/constants.dart';
import '../constants/apiConstants.dart';
import '../globalwidget/global_text.dart';

class CreateMentorGroupPage extends StatefulWidget {
  const CreateMentorGroupPage({Key? key}) : super(key: key);

  @override
  _CreateMentorGroupPageState createState() => _CreateMentorGroupPageState();
}

class _CreateMentorGroupPageState extends State<CreateMentorGroupPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  File? _groupImage;
  bool _isLoadingMentees = true;
  bool _isCreating = false;

  List<Map<String, dynamic>> _mentees = [];
  Set<int> _selectedMenteeIds = {};

  @override
  void initState() {
    super.initState();
    _fetchMentees();
  }

  Future<void> _fetchMentees() async {
    setState(() => _isLoadingMentees = true);

    // Use 'infinite' type with offset 0 — same approach as the working
    // MenteesListPage (all_mentees_list.dart) to fetch all mentees.
    final response = await UserAPI().GetMenteeListApi(
      context,
      type: 'infinite',
      offset: 0,
    );

    print('CreateGroup _fetchMentees response: $response');

    if (!mounted) return;

    List<dynamic> dataList = [];

    if (response != null) {
      final rawData = response['data'];
      if (rawData is List) {
        dataList = rawData;
      } else if (rawData is Map) {
        if (rawData['mentee_info'] is List) {
          dataList = rawData['mentee_info'];
        } else {
          for (var value in rawData.values) {
            if (value is List) {
              dataList = value;
              break;
            }
          }
        }
      }
    }

    setState(() {
      _mentees = dataList.map((item) {
        final user = item is Map ? (item['user'] ?? item) : {};
        final name = (user['name']?.toString().isNotEmpty == true)
            ? user['name']
            : '${user['fname'] ?? ''} ${user['lname'] ?? ''}'.trim();

        return {
          'id': user['id'] ?? 0,
          'name': name,
          'image': user['profile_avatar'] ?? user['avatar'] ?? '',
          'contact_number': user['contact_number'] ?? user['mobile'] ?? '',
        };
      }).toList();
      _isLoadingMentees = false;
    });
  }

  Future<void> _pickImage() async {
    final pickedFile =
        await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _groupImage = File(pickedFile.path);
      });
    }
  }

  void _toggleMenteeSelection(int id) {
    setState(() {
      if (_selectedMenteeIds.contains(id)) {
        _selectedMenteeIds.remove(id);
      } else {
        _selectedMenteeIds.add(id);
      }
    });
  }

  Future<void> _createGroup() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter a group name')),
      );
      return;
    }
    if (_selectedMenteeIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select at least one mentee')),
      );
      return;
    }

    setState(() => _isCreating = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      // Check if token exists and is not empty
      if (token == null || token.isEmpty) {
        print('⚠️ No valid auth token found. Session may have expired.');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text('Your session has expired. Please log in again.')),
          );
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (route) => false);
        }
        setState(() => _isCreating = false);
        return;
      }

      // Note: apiBaseUrl already ends with '/', so do NOT add a leading slash here.
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('${apiBaseUrl}group/admin/api/v1/create'),
      );

      request.headers['Authorization'] = 'Bearer $token';

      request.fields['name'] = name;
      request.fields['description'] = _descController.text.trim();
      request.fields['max_members'] = "100";
      // Backend: 1 = Public, 2 = Private. "0" was silently defaulting to Public.
      request.fields['status'] = "2"; // Private
      // Backend checks: is_pinned === "true" || is_pinned === true
      request.fields['is_pinned'] = "false";
      // Backend checks: members_can_chat === "true" || members_can_chat === true
      // Sending "1" resolves to false! Must send "true".
      request.fields['members_can_chat'] = "true";

      // Send selectedMembers as array of objects with 'id' field.
      // Backend parses JSON string and extracts .id from each object.
      final List<Map<String, dynamic>> selectedMembersList = _mentees
          .where((m) => _selectedMenteeIds.contains(m['id']))
          .map((m) => {
                'id': m['id'],
                'name': m['name'],
                'is_admin': false,
              })
          .toList();

      request.fields['selectedMembers'] = jsonEncode(selectedMembersList);

      if (_groupImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'image',
          _groupImage!.path,
        ));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode >= 200 && response.statusCode < 300) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Group created successfully!')),
        );
        Navigator.pop(context, true);
      } else if (response.statusCode == 401) {
        // Session expired - redirect to login
        print('401 Unauthorized - Session expired');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content:
                    Text('Your session has expired. Please log in again.')),
          );
          // Clear auth token
          await prefs.remove('auth_token');
          Navigator.of(context)
              .pushNamedAndRemoveUntil('/login', (route) => false);
        }
      } else {
        final err = jsonDecode(response.body);
        print('Error Response: ${response.statusCode} - ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(
                  err['error'] ?? err['message'] ?? 'Failed to create group')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appWhiteColour,
      appBar: AppBar(
        backgroundColor: appWhiteColour,
        elevation: 0,
        title: TextWidget(
          text: "Create Mentor Group",
          fontSize: 14.sp,
          fontWeight: FontWeight.bold,
          color: tBlack,
        ),
        iconTheme: IconThemeData(color: tBlack),
      ),
      body: _isLoadingMentees
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: GestureDetector(
                            onTap: _pickImage,
                            child: CircleAvatar(
                              radius: 50,
                              backgroundColor: Colors.grey[200],
                              backgroundImage: _groupImage != null
                                  ? FileImage(_groupImage!)
                                  : null,
                              child: _groupImage == null
                                  ? Icon(Icons.camera_alt,
                                      size: 40, color: Colors.grey)
                                  : null,
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: 'Group Name',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                        ),
                        SizedBox(height: 16),
                        TextField(
                          controller: _descController,
                          decoration: InputDecoration(
                            labelText: 'Description (Optional)',
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10)),
                          ),
                          maxLines: 2,
                        ),
                        SizedBox(height: 24),
                        TextWidget(
                          text: "Select Mentees",
                          fontSize: 12.sp,
                          fontWeight: FontWeight.bold,
                          color: tBlack,
                        ),
                        SizedBox(height: 8),
                        _mentees.isEmpty
                            ? Text("No mentees found")
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: _mentees.length,
                                itemBuilder: (context, index) {
                                  final mentee = _mentees[index];
                                  final isSelected =
                                      _selectedMenteeIds.contains(mentee['id']);
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: CircleAvatar(
                                      backgroundImage:
                                          (mentee['image'] != null &&
                                                  mentee['image']
                                                      .toString()
                                                      .isNotEmpty)
                                              ? NetworkImage(mentee['image'])
                                              : null,
                                      child: (mentee['image'] == null ||
                                              mentee['image']
                                                  .toString()
                                                  .isEmpty)
                                          ? Icon(Icons.person)
                                          : null,
                                    ),
                                    title: TextWidget(
                                        text: mentee['name'], fontSize: 12),
                                    subtitle: TextWidget(
                                        text: mentee['contact_number'],
                                        fontSize: 10),
                                    trailing: Checkbox(
                                      value: isSelected,
                                      onChanged: (val) {
                                        _toggleMenteeSelection(
                                            mentee['id'] as int);
                                      },
                                    ),
                                    onTap: () {
                                      _toggleMenteeSelection(
                                          mentee['id'] as int);
                                    },
                                  );
                                },
                              ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(16),
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFA753A9),
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: _isCreating ? null : _createGroup,
                    child: _isCreating
                        ? CircularProgressIndicator(color: Colors.white)
                        : TextWidget(
                            text: "Create Group",
                            color: Colors.white,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                  ),
                )
              ],
            ),
    );
  }
}
