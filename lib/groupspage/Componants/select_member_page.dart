
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';

class SelectMembersScreen extends StatefulWidget {
  
  const SelectMembersScreen({Key? key,  }) : super(key: key);
  @override
  _SelectMembersScreenState createState() => _SelectMembersScreenState();
}

class _SelectMembersScreenState extends State<SelectMembersScreen> {
 
  
void fetchGroupRequests() async {
    final response = await UserAPI().getallchatuser(
      context,
      
    );
    if (response != null && response['success'] == true) {
      setState(() {
       print(response); 
       print(response); 
       print(response); 
      });
    } else {
      setState(() {
     print(response); 
       print(response); 
      });
    }
  }
  @override
  void initState() {
    super.initState();
    fetchGroupRequests();
  }

  void _onSearchChanged(String value) {
    setState(() {
      // _searchQuery = value.toLowerCase();
      // filteredUsers = widget.allUsers.where((user) {
      //   final name = (user['name'] ?? '').toString().toLowerCase();
      //   return name.contains(_searchQuery);
      // }).toList();
    });
  }

  void _toggleSelection(Map<String, dynamic> user) {
    setState(() {
      // if (selectedUsers.contains(user)) {
      //   selectedUsers.remove(user);
      // } else {
      //   selectedUsers.add(user);
      // }
    });
  }

  @override
  Widget build(BuildContext context) {
    final purple = const Color(0xFF700FE7);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Members"),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Search users...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey[200],
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),


          // Expanded(
          //   child: ListView.builder(
          //     itemCount: filteredUsers.length,
          //     itemBuilder: (_, index) {
          //       final user = filteredUsers[index];
          //       final isSelected = selectedUsers.contains(user);
          //       return ListTile(
          //         onTap: () => _toggleSelection(user),
          //         leading: CircleAvatar(
          //           child: Text(user['name'][0]), // Optional: initials
          //         ),
          //         title: Text(user['name']),
          //         trailing: isSelected
          //             ? Icon(Icons.check_circle, color: Colors.deepPurple)
          //             : Icon(Icons.circle_outlined, color: Colors.grey),
          //       );
          //     },
          //   ),
          // ),
          // if (selectedUsers.isNotEmpty)
          //   Padding(
          //     padding: const EdgeInsets.all(16.0),
          //     child: ElevatedButton.icon(
          //       icon: const Icon(Icons.person_add),
          //       label: Text('Add (${selectedUsers.length})'),
          //       style: ElevatedButton.styleFrom(
          //         backgroundColor: purple,
          //         foregroundColor: Colors.white,
          //         minimumSize: const Size(double.infinity, 48),
          //         shape: RoundedRectangleBorder(
          //           borderRadius: BorderRadius.circular(25),
          //         ),
          //       ),
          //       onPressed: () {
          //         final selectedNames = selectedUsers
          //             .map((user) => user['name'])
          //             .toList()
          //             .join(', ');
          //         print('Selected users: $selectedNames');
          //         Navigator.pop(context, selectedUsers);
          //       },
          //     ),
          //   ),
       
       
        ],
      ),
    );
  }
}