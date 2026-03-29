import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:sizer/sizer.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'message_bubble.dart';

// AttachmentOptionsWidget with Audio option

class AttachmentOptionsWidget extends StatelessWidget {
  final VoidCallback onImageTap;
  final VoidCallback onVideoTap;
  final VoidCallback onDocumentTap;
  final VoidCallback onAudioTap;

  const AttachmentOptionsWidget({
    Key? key,
    required this.onImageTap,
    required this.onVideoTap,
    required this.onDocumentTap,
    required this.onAudioTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:   EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Choose attachment type',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 20,
            children: [
              _buildAttachmentOption(
                icon: Icons.photo,
                label: 'Photo',
                color: Colors.pink,
                onTap: () {
                  Navigator.pop(context);
                  onImageTap();
                },
              ),
              _buildAttachmentOption(
                icon: Icons.videocam,
                label: 'Video',
                color: Colors.purple,
                onTap: () {
                  Navigator.pop(context);
                  onVideoTap();
                },
              ),
              _buildAttachmentOption(
                icon: Icons.insert_drive_file,
                label: 'Document',
                color: Colors.blue,
                onTap: () {
                  Navigator.pop(context);
                  onDocumentTap();
                },
              ),
              _buildAttachmentOption(
                icon: Icons.audiotrack,
                label: 'Audio',
                color: Colors.orange,
                onTap: () {
                  Navigator.pop(context);
                  onAudioTap();
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildAttachmentOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: Colors.white, size: 30),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}

// ChatPage Stateful Widget

class ChatPage extends StatefulWidget {
  final String groupName;
  final String firebaseGroupId;

  const ChatPage({
    Key? key,
    required this.groupName,
    required this.firebaseGroupId,
  }) : super(key: key);

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final Map<String, Map<String, dynamic>> _userCache = {};
  final Map<String, GlobalKey> _messageKeys = {};
  final ImagePicker _imagePicker = ImagePicker();

  Map<String, dynamic>? _replyingMessage;
  File? _selectedFile;
  String _fileType = '';
  bool _isUploading = false;
  Uint8List? _videoThumbnail;

  @override
  void initState() {
    super.initState();
    _loadAllUsers();
  }

  Future<void> _loadAllUsers() async {
    final usersSnap = await FirebaseFirestore.instance.collection('users').get();
    for (var user in usersSnap.docs) {
      _userCache[user.id] = user.data();
    }
    setState(() {});
  }

  void _scrollToMessage(GlobalKey key) {
    final context = key.currentContext;
    if (context != null) {
      Scrollable.ensureVisible(
        context,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
        alignment: 0.1,
      );
    }
  }

  Stream<QuerySnapshot> get _messagesStream {
    return FirebaseFirestore.instance
        .collection('group_messages')
        .doc(widget.firebaseGroupId)
        .collection('messages')
        .orderBy('created_at', descending: true)
        .snapshots();
  }

  bool _isMyMessage(String senderId) {
    return FirebaseAuth.instance.currentUser?.uid == senderId;
  }

  Future<void> _sendMessage({
    String? fileUrl,
    String? fileType,
    String? fileName,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final message = _messageController.text.trim();

    if (user == null || (message.isEmpty && fileUrl == null)) return;

    try {
      setState(() => _isUploading = true);

      String messageType = 'text';
      if (fileUrl != null) {
        if (fileType?.startsWith('image/') == true) {
          messageType = 'image';
        } else if (fileType?.startsWith('video/') == true) {
          messageType = 'video';
        } else if (fileType?.startsWith('audio/') == true) {
          messageType = 'audio';
        } else {
          messageType = 'document';
        }
      }

      await FirebaseFirestore.instance
          .collection('group_messages')
          .doc(widget.firebaseGroupId)
          .collection('messages')
          .add({
        'message': message,
        'sender_id': user.uid,
        'group_id': widget.firebaseGroupId,
        'message_type': messageType,
        'file_type': fileType ?? '',
        'file_url': fileUrl ?? '',
        'file_name': fileName ?? '',
        'reply_to': _replyingMessage,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      _messageController.clear();
      _selectedFile = null;
      _fileType = '';
      _replyingMessage = null;
      _videoThumbnail = null;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _pickImage() async {
    final List<XFile>? pickedFiles = await _imagePicker.pickMultiImage(
      imageQuality: 80,
    );
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      for (final picked in pickedFiles) {
        final file = File(picked.path);
        final mimeType = lookupMimeType(picked.path) ?? 'image/jpeg';
        final fileName = picked.path.split('/').last;
        final url = await _uploadFileToFirebase(file, fileName);
        if (url != null) {
          await _sendMessage(fileUrl: url, fileType: mimeType, fileName: fileName);
        }
      }
      setState(() {
        _selectedFile = null;
        _fileType = '';
        _videoThumbnail = null;
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? picked = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
    );
    if (picked != null) {
      final thumbnailData = await VideoThumbnail.thumbnailData(
        video: picked.path,
        imageFormat: ImageFormat.PNG,
        maxHeight: 100,
        quality: 75,
      );

      setState(() {
        _selectedFile = File(picked.path);
        _fileType = 'video/mp4'; // Or get the actual mime type if needed
        _videoThumbnail = thumbnailData;
      });
    }
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';

      setState(() {
        _selectedFile = file;
        _fileType = mimeType;
        _videoThumbnail = null;
      });
    }
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.audio);
    if (result != null && result.files.single.path != null) {
      final file = File(result.files.single.path!);
      final mimeType = lookupMimeType(file.path) ?? 'audio/mpeg';

      setState(() {
        _selectedFile = file;
        _fileType = mimeType;
        _videoThumbnail = null;
      });
    }
  }

  Future<String?> _uploadFileToFirebase(File file, String fileName) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final folder = _fileType.contains("image")
        ? 'chat_images'
        : _fileType.contains("video")
            ? 'chat_videos'
            : _fileType.contains("audio")
                ? 'chat_audios'
                : 'chat_documents';

    final ref = FirebaseStorage.instance
        .ref()
        .child(folder)
        .child(widget.firebaseGroupId)
        .child(fileName);

    final upload = await ref.putFile(file);

    return await upload.ref.getDownloadURL();
  }

  Future<void> _sendFileMessage() async {
    if (_selectedFile == null) return;

    final fileName = _selectedFile!.path.split('/').last;
    final url = await _uploadFileToFirebase(_selectedFile!, fileName);
    if (url != null) {
      await _sendMessage(fileUrl: url, fileType: _fileType, fileName: fileName);
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => AttachmentOptionsWidget(
        onImageTap: _pickImage,
        onVideoTap: _pickVideo,
        onDocumentTap: _pickDocument,
        onAudioTap: _pickAudio,
      ),
    );
  }

  Widget _buildInputField() {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_replyingMessage != null)
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black12,
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _replyingMessage!['senderName'] ?? '',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          _replyingMessage!['message'] ?? '[media]',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                      onPressed: () {
                        setState(() => _replyingMessage = null);
                      },
                      icon: const Icon(Icons.close))
                ],
              ),
            ),
          Container(
            color: Colors.white,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: _showAttachmentOptions,
                ),
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: TextField(
                      controller: _messageController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: InputBorder.none,
                        contentPadding:
                            EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFF25D366),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: Icon(Icons.send, color: Colors.white),
                    onPressed:
                        _selectedFile == null ? _sendMessage : _sendFileMessage,
                  ),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectedFilePreview() {
    if (_selectedFile == null) {
      return const SizedBox.shrink();
    }

    if (_fileType.startsWith('image/') && _selectedFile != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Image.file(_selectedFile!, width: 150, height: 150, fit: BoxFit.cover),
      );
    } else if (_fileType.startsWith('video/') && _selectedFile != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            if (_videoThumbnail != null)
              Image.memory(_videoThumbnail!, width: 150, height: 150, fit: BoxFit.cover),
            Text(_selectedFile!.path.split('/').last),
          ],
        ),
      );
    } else if (_fileType.startsWith('audio/') && _selectedFile != null) {
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            const Icon(Icons.audiotrack, size: 40, color: Colors.orange),
            const SizedBox(width: 10),
            Expanded(child: Text(_selectedFile!.path.split('/').last)),
          ],
        ),
      );
    } else {
      // For documents or unknown types
      return Padding(
        padding: const EdgeInsets.all(8.0),
        child: Row(
          children: [
            const Icon(Icons.insert_drive_file, size: 40, color: Colors.blue),
            const SizedBox(width: 10),
            Expanded(child: Text(_selectedFile!.path.split('/').last)),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.groupName),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _messagesStream,
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  controller: _scrollController,
                  reverse: true,
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final time = (data['created_at'] as Timestamp?)?.toDate();
                    final senderId = data['sender_id'];
                    final userData = _userCache[senderId];
                    final key = _messageKeys[doc.id] ?? GlobalKey();
                    _messageKeys[doc.id] = key;

                    return GestureDetector(
                      onLongPress: () {
                        setState(() {
                          _replyingMessage = {
                            'senderName': userData?['name'] ?? 'User',
                            'message': data['message'] ?? '',
                            'messageType': data['message_type'] ?? 'text',
                            'fileUrl': data['file_url'] ?? '',
                            'messageId': doc.id,
                          };
                        });
                      },
                      child: Container(
                        key: key,
                        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        child: MessageBubbleWidget(
                        userId: userData?['user_id']  ?? '',
                          message: data['message'] ?? '',
                          time: time,
                          isMyMessage: _isMyMessage(senderId),
                          messageType: data['message_type'] ?? '',
                          fileUrl: data['file_url'],
                          fileName: data['file_name'],
                          senderName: userData?['name'] ?? 'User',
                          profileUrl: userData?['profile_avatar'] ?? '',
                          replyTo: data['reply_to'],
                          // Optionally add image swiping logic as in main chat page if needed
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          _buildSelectedFilePreview(),

          _buildInputField(),
        ],
      ),
    );
  }
}
