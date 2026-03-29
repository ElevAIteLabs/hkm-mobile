import 'dart:async';
import 'dart:convert';
import 'dart:io';

// import 'package:another_audio_recorder/another_audio_recorder.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/groupspage/Componants/attachment_option_widget.dart';
import 'package:hkmcommunity.app/groupspage/Componants/file_priview.dart';
import 'package:hkmcommunity.app/groupspage/Componants/message_bubble.dart';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:mime/mime.dart';
import 'package:sizer/sizer.dart';

import '../globalwidget/stickers_gif.dart';
import '../screens/feedpage/componants/emoji_picker.dart';
import 'Componants/group_details_page.dart';
import 'Componants/imageviewver.dart';

class ChatPage extends StatefulWidget {
  final String groupName;
  final String groupId;
  final String firebaseGroupId;
  final bool membersCanChat;
  final bool isAdmin;


  const ChatPage({
    Key? key,
    required this.groupName,
    required this.groupId,
    required this.firebaseGroupId,
    required this.membersCanChat,
    required this.isAdmin ,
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

  // Recording? _recording;
  bool _isRecording = false;
  // AnotherAudioRecorder? _audioRecorder;

  Map<String, dynamic>? _replyingMessage;
  File? _selectedFile;
  String _fileType = '';
  bool _isUploading = false;

  // New for multi-image selection
  List<XFile> _selectedImages = [];

  // New isSending state to show loader & disable send button
  bool _isSending = false;

  final Set<String> _selectedMessageIds = {};
  bool get _isSelectionMode => _selectedMessageIds.isNotEmpty;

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
    List<String>? imageUrls,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    final message = _messageController.text.trim();

    if (user == null || (message.isEmpty && fileUrl == null && (imageUrls == null || imageUrls.isEmpty))) return;

    setState(() => _isSending = true);
    try {
      setState(() => _isUploading = true);

      String messageType = 'text';
      if ((imageUrls != null && imageUrls.isNotEmpty) || fileUrl != null) {
        if (fileType?.startsWith('image') == true || (imageUrls != null && imageUrls.isNotEmpty)) {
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
        'image_urls': imageUrls ?? [],
        'reply_to': _replyingMessage,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      _messageController.clear();
      _selectedFile = null;
      _fileType = '';
      _replyingMessage = null;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send: $e')),
      );
    } finally {
      setState(() {
        _isUploading = false;
        _isSending = false;
      });
    }
  }

  Future<void> _pickImage() async {
    final List<XFile>? pickedFiles = await _imagePicker.pickMultiImage(
      imageQuality: 80,
    );
    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      setState(() {
        _selectedImages = pickedFiles;
      });
    }
  }

  Future<void> _pickVideo() async {
    final XFile? picked = await _imagePicker.pickVideo(
      source: ImageSource.gallery,
    );
    if (picked != null) {
      setState(() {
        _selectedFile = File(picked.path);
        _fileType = lookupMimeType(picked.path) ?? 'video/mp4';
      });
    }
  }

  Future<void> _pickDocument() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      File file = File(result.files.single.path!);
      final mimeType = lookupMimeType(file.path) ?? 'application/octet-stream';
      setState(() {
        _selectedFile = file;
        _fileType = mimeType;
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

    if (_isSending) return; // Prevent multiple taps


    setState(() => _isSending = true);

    final fileName = _selectedFile!.path.split('/').last;
    try {
      final url = await _uploadFileToFirebase(_selectedFile!, fileName);
      if (url != null) {
        await _sendMessage(fileUrl: url, fileType: _fileType, fileName: fileName);
      }
    } finally {
      setState(() => _isSending = false);
    }
  }

  Future<void> _sendSelectedImages() async {
    if (_selectedImages.isEmpty) return;
    setState(() => _isUploading = true);
    List<String> uploadedUrls = [];
    for (final picked in _selectedImages) {
      final file = File(picked.path);
      final mimeType = lookupMimeType(picked.path) ?? 'image/jpeg';
      final fileName = picked.path.split('/').last;
      final url = await _uploadFileToFirebase(file, fileName);
      if (url != null) {
        uploadedUrls.add(url);
      }
    }
    if (uploadedUrls.isNotEmpty) {
      await _sendMessage(
        fileType: 'image',
        fileUrl: uploadedUrls.first, // for backward compatibility, but not used
        fileName: _selectedImages.map((e) => e.name).join(','),
        imageUrls: uploadedUrls,
      );
      _messageController.clear();
    }
    setState(() {
      _selectedImages = [];
      _isUploading = false;
    });
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => AttachmentOptionsWidget(
        onImageTap: _pickImage,
        onDocumentTap: _pickDocument,
        onVideoTap: _pickVideo,
        onAudioTap: _pickAudio,
      ),
    );
  }

// Add these methods to your _ChatPageState class in ChatPage

// Method to send GIF messages
  Future<void> _sendGifMessage(GifModel gif) async {
    if (_isSending) return;

    setState(() => _isSending = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('group_messages')
          .doc(widget.firebaseGroupId)
          .collection('messages')
          .add({
        'message': '', // Empty message for GIFs
        'sender_id': user.uid,
        'group_id': widget.firebaseGroupId,
        'message_type': 'gif',
        'file_type': 'gif',
        'file_url': gif.url,
        'file_name': gif.title,
        'gif_preview_url': gif.previewUrl,
        'gif_title': gif.title,
        'image_urls': [],
        'reply_to': _replyingMessage,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Clear reply if exists
      setState(() {
        _replyingMessage = null;
      });

    } catch (e) {
      print('Error sending GIF: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send GIF: $e')),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }

// Method to send sticker messages
  Future<void> _sendStickerMessage(StickerModel sticker) async {
    if (_isSending) return;

    setState(() => _isSending = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      await FirebaseFirestore.instance
          .collection('group_messages')
          .doc(widget.firebaseGroupId)
          .collection('messages')
          .add({
        'message': '', // Empty message for stickers
        'sender_id': user.uid,
        'group_id': widget.firebaseGroupId,
        'message_type': 'sticker',
        'file_type': 'sticker',
        'file_url': sticker.url,
        'file_name': sticker.title,
        'sticker_category': sticker.category,
        'sticker_title': sticker.title,
        'image_urls': [],
        'reply_to': _replyingMessage,
        'created_at': FieldValue.serverTimestamp(),
        'updated_at': FieldValue.serverTimestamp(),
      });

      // Clear reply if exists
      setState(() {
        _replyingMessage = null;
      });

    } catch (e) {
      print('Error sending sticker: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send sticker: $e')),
      );
    } finally {
      setState(() => _isSending = false);
    }
  }
  Future<void> _uploadAndSendAudio(File audioFile) async {
    final fileName = audioFile.path.split('/').last;
    setState(() {
      _isUploading = true;
      _isSending = true;
    });

    try {
      final url = await _uploadFileToFirebase(audioFile, fileName);
      if (url != null) {
        await _sendMessage(
          fileUrl: url,
          fileType: 'audio/aac',
          fileName: fileName,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Failed to send audio message: $e")));
    } finally {
      setState(() {
        _isUploading = false;
        _isSending = false;
      });
    }
  }

  Future<void> _deleteMessage(String messageId) async {
    try {
      await FirebaseFirestore.instance
          .collection('group_messages')
          .doc(widget.firebaseGroupId)
          .collection('messages')
          .doc(messageId)
          .delete();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to delete message: $e')),
      );
    }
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
                    icon: const Icon(Icons.close),
                  )
                ],
              ),
            ),
          if(widget.membersCanChat==true || widget.isAdmin==true)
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
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      ),
                      enabled: !_isSending,
                      keyboardType: TextInputType.multiline,
                      maxLines: null,  // Allow multiple lines
                      textInputAction: TextInputAction.newline, // Moves to new line on Enter
                    ),
                  ),
                ),
                SizedBox(width: 8),
                emojiPickerButton(
                  context: context,
                  onEmojiSelected: (emoji) {
                    _messageController.text +=
                        emoji.emoji;
                    _messageController.selection =
                        TextSelection
                            .fromPosition(
                          TextPosition(
                              offset: _messageController
                                  .text.length),
                        );
                  },
                ),
                // gifStickerPickerButton(
                //   context: context,
                //   onSelected: (type, data) {
                //     if (type == 'gif') {
                //       GifModel gif = data as GifModel;
                //       // Handle GIF selection
                //       _sendGifMessage(gif);
                //     } else if (type == 'sticker') {
                //       StickerModel sticker = data as StickerModel;
                //       // Handle sticker selection
                //       _sendStickerMessage(sticker);
                //     }
                //   },
                // ),
                IconButton(
                  icon: (_isSending || _isUploading)
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
                          ),
                        )
                      : Icon(Icons.send, color: Colors.green[700]),
                  onPressed: (_isSending || _isUploading)
                      ? null
                      : () {
                          if (_selectedImages.isNotEmpty) {
                            _sendSelectedImages();
                          } else if (_selectedFile != null) {
                            _sendFileMessage();
                          } else {
                            _sendMessage();
                          }
                        },
                  tooltip: 'Send',
                ),
              ],
            ),
          ),
          if (widget.membersCanChat == false && widget.isAdmin == false)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                'Only_admins_can_send_messages_in_this_group.'.tr(),
                style: TextStyle(color: Colors.red, fontSize: 12.sp),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSelectedImagesPreview() {
    if (_selectedImages.isEmpty) return SizedBox.shrink();
    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _selectedImages.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(4.0),
            child: Stack(
              children: [
                Image.file(
                  File(_selectedImages[index].path),
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                ),
                Positioned(
                  top: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedImages.removeAt(index);
                      });
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close, color: Colors.white, size: 18),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid ?? '';

    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
     titleSpacing: 0,

      forceMaterialTransparency: false,
scrolledUnderElevation: 0.0,
        backgroundColor: Colors.white,
        automaticallyImplyLeading: !_isSelectionMode,
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: () {
                  setState(() {
                    _selectedMessageIds.clear();
                  });
                },
              )
            :
             Padding(
                  padding: const EdgeInsets.all(8.0),
               child: InkWell(
                onTap: () =>  Navigator.of(context).pop(),
                child: Image.asset(
                  'assets/icons/back_appbar.png',
                  height: 20,
                  width: 20,
                ),

                         ),
             ),

            // IconButton(
            //     icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
            //     onPressed: () => Navigator.of(context).pop(),
            //   ),
        title: _isSelectionMode
            ? Text(
                '${_selectedMessageIds.length} selected',
                style: const TextStyle(color: Colors.black),
              )
            : FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('groups')
                    .doc(widget.firebaseGroupId)
                    .get(),
                builder: (context, snapshot) {
                  String groupName = widget.groupName;
                  String groupImage = '';
                  int memberCount = 0;

                  if (snapshot.hasData && snapshot.data!.data() != null) {
                    final data = snapshot.data!.data() as Map<String, dynamic>;
                    groupName = data['name'] ?? groupName;
                    groupImage = data['image'] ?? '';
                    try {
                      final ml = data['members_list'];
                      if (ml is List) {
                        memberCount = ml.length;
                      } else if (ml is String) {
                        memberCount = (jsonDecode(ml) as List).length;
                      }
                    } catch (_) {}
                  }

                  return Row(
                    children: [

                      Expanded(
                        child: GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    GroupDetailsPage(
                                      groupId:widget.groupId,
                                      firebaseGroupId: widget.firebaseGroupId),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                               CircleAvatar(
                        radius: 20,
                        backgroundColor: Colors.white.withOpacity(0.2),
                        backgroundImage:
                            groupImage.isNotEmpty ? NetworkImage(groupImage) : null,
                        child: groupImage.isEmpty
                            ? Icon(Icons.groups, color: Colors.purple.shade700)
                            : null,
                      ),
                      const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [

                                  Text(
                                    groupName,
                                    style:   TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.sp,
                                      color: Colors.black,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    memberCount >= 1000
                                        ? "${(memberCount / 1000).toStringAsFixed(1).replaceAll('.0', '')}K Members"
                                        : "$memberCount Members",
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: Colors.black.withOpacity(0.8),
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                      // if (!_isSelectionMode)
                      //   IconButton(
                      //     icon: const Icon(Icons.more_vert, color: Colors.black),
                      //     onPressed: () {},
                      //     splashRadius: 20,
                      //   ),
                    ],
                  );
                },
              ),
        actions: _isSelectionMode
            ? [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.black),
                  onPressed: () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (ctx) => AlertDialog(
                        title: const Text('Delete Messages'),
                        content: Text(
                            'Are you sure you want to delete ${_selectedMessageIds.length} message(s)?'),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(false),
                            child: const Text('Cancel'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(ctx).pop(true),
                            child: const Text('Delete'),
                          ),
                        ],
                      ),
                    );

                    if (confirmed == true) {
                      for (var messageId in _selectedMessageIds) {
                        await _deleteMessage(messageId);
                      }
                      setState(() {
                        _selectedMessageIds.clear();
                      });
                    }
                  },
                )
              ]
            : null,
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: StreamBuilder<QuerySnapshot>(
                stream: _messagesStream,
                builder: (context, snapshot) {
                  if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());

                  final docs = snapshot.data!.docs;

                  // Collect all image URLs in order
                  final List<String> allImageUrls = [];
                  for (final doc in docs) {
                    final data = doc.data() as Map<String, dynamic>;
                    if (data['message_type'] == 'image' && data['file_url'] != null && (data['file_url'] as String).isNotEmpty) {
                      allImageUrls.add(data['file_url']);
                    }
                  }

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

                      // Find the image index for this message (if it's an image)
                      int? imageIndex;
                      if (data['message_type'] == 'image' && data['file_url'] != null && (data['file_url'] as String).isNotEmpty) {
                        imageIndex = allImageUrls.indexOf(data['file_url']);
                      }

                      // Extract image_urls for multi-image messages
                      List<String>? imageUrls;
                      if (data['image_urls'] != null && data['image_urls'] is List) {
                        imageUrls = List<String>.from(data['image_urls']);
                      }

                      return GestureDetector(
                        onLongPress: () {
                          if (_selectedMessageIds.isEmpty && senderId == currentUserId) {
                            setState(() {
                              _selectedMessageIds.add(doc.id);
                            });
                          }
                        },
                        onTap: () {
                          if (_isSelectionMode && senderId == currentUserId) {
                            setState(() {
                              if (_selectedMessageIds.contains(doc.id)) {
                                _selectedMessageIds.remove(doc.id);
                              } else {
                                _selectedMessageIds.add(doc.id);
                              }
                            });
                          }
                        },
                        onHorizontalDragUpdate: (details) {
                          if (_isSelectionMode) return;
                          const int sensitivity = 8;
                          if (details.delta.dx > sensitivity) {
                            setState(() {
                              _replyingMessage = {
                                'senderName': userData?['name'] ?? 'User',
                                'message': data['message'] ?? '',
                                'messageType': data['message_type'] ?? 'text',
                                'fileUrl': data['file_url'] ?? '',
                                'messageId': doc.id,
                              };
                            });
                          }
                        },


                        child: Container(
                          key: key,
                          color: _selectedMessageIds.contains(doc.id) && senderId == currentUserId
                              ? Colors.purple.withOpacity(0.3)
                              : Colors.transparent,
                          child: MessageBubbleWidget(
                          userId: userData?['user_id'] ?? 0,

                            message: data['message'] ?? '',
                            time: time,
                            isMyMessage: _isMyMessage(senderId),
                            messageType: data['message_type'] ?? '',
                            fileUrl: data['file_url'],
                            fileName: data['file_name'],
                            senderName: userData?['name'] ?? 'User',
                            profileUrl: userData?['profile_avatar'] ?? '',
                            replyTo: data['reply_to'],
                            onReplyTap: (String id) {
                              final replyKey = _messageKeys[id];
                              if (replyKey != null) _scrollToMessage(replyKey);
                            },
                           allImageUrls: allImageUrls,
                           imageIndex: imageIndex,
                           onImageTap: (int tappedIndex, List<String> imageUrls) {
                             Navigator.push(
                               context,
                               MaterialPageRoute(
                                 builder: (context) => ImageViewerWidget(
                                   imageUrl: imageUrls[tappedIndex],
                                   imageUrls: imageUrls,
                                   initialIndex: tappedIndex,
                                 ),
                               ),
                             );
                           },
                          imageUrls: imageUrls,
                          ),
                        ),


                      );
                    },
                  );
                },
              ),
            ),
          ),
          _buildSelectedImagesPreview(),
          if (_selectedFile != null)
            FilePreviewWidget(
              fileType: _fileType,
              isUploading: _isUploading,
              messageController: _messageController,
              selectedFile: _selectedFile!,
              onRemove: () {
                setState(() {
                  _selectedFile = null;
                  _fileType = '';
                  _messageController.clear();
                });
              },
              onSend: _sendFileMessage,
            ),
          _buildInputField(),
        ],
      ),
    );
  }
}
