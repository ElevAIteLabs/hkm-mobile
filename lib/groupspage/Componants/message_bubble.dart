import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:sizer/sizer.dart';
// import 'package:open_file/open_file.dart';

// Import your other widgets as needed:
import 'documentdownload.dart';
import 'imageviewver.dart';
import 'videoPriview.dart';
import 'audioplayer.dart';
// DocumentWidget is defined below in this example

class MessageBubbleWidget extends StatefulWidget {
  
  final String message;
  final int userId;
  final DateTime? time;
  final bool isMyMessage;
  final String messageType; // 'text', 'image', 'video', 'document', 'audio'
  final String? fileUrl;
  final String? fileName;
  final String? senderName;
  final String? profileUrl;
  final Map<String, dynamic>? replyTo;

  /// Function called when user taps the reply snippet in a message
  final void Function(String messageId)? onReplyTap;
  final List<String>? allImageUrls;
  final int? imageIndex;
  final void Function(int index, List<String> imageUrls)? onImageTap;
  final List<String>? imageUrls; // for multi-image bubble

  const MessageBubbleWidget({
    Key? key,
    required this.message,
    required this.userId,
    required this.time,
    required this.isMyMessage,
    required this.messageType,
    this.fileUrl,
    this.fileName,
    this.senderName,
    this.profileUrl,
    this.replyTo,
    this.onReplyTap,
    this.allImageUrls,
    this.imageIndex,
    this.onImageTap,
    this.imageUrls,
  }) : super(key: key);

  @override
  State<MessageBubbleWidget> createState() => _MessageBubbleWidgetState();
}

class _MessageBubbleWidgetState extends State<MessageBubbleWidget> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          _playerState = state;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isMyMessage = widget.isMyMessage;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment:
            isMyMessage ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMyMessage) ...[
            GestureDetector(
              onTap: () {
                print("sssssssssssssssss");
                Estu.navigateTo(context, OtherProfileScreen(userId: widget.userId ));
                print("sssssssssssssssss");
              },
              child: CircleAvatar(
                radius: 16,
                backgroundColor: Colors.grey[300],
                backgroundImage: widget.profileUrl != null &&
                        widget.profileUrl!.isNotEmpty
                    ? NetworkImage(widget.profileUrl!)
                    : null,
                child: widget.profileUrl == null || widget.profileUrl!.isEmpty
                    ? Text(
                        widget.senderName != null && widget.senderName!.isNotEmpty
                            ? widget.senderName![0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      )
                    : null,
              ),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.79,
                  ),
                  padding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isMyMessage
                        ? tPrimaryColor
                        : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(12),
                      topRight: const Radius.circular(12),
                      bottomLeft: Radius.circular(isMyMessage ? 12 : 4),
                      bottomRight: Radius.circular(isMyMessage ? 4 : 12),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 1),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Reply Section
                      if (widget.replyTo != null)
                        GestureDetector(
                          onTap: () {
                            if (widget.replyTo!['messageId'] != null &&
                                widget.onReplyTap != null) {
                              widget
                                  .onReplyTap!(widget.replyTo!['messageId']);
                            }
                          },
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: isMyMessage ? Colors.white24 : Colors.grey[200],
                              borderRadius: BorderRadius.circular(8),
                              border: Border(
                                  left: BorderSide(
                                      color: Colors.purple.shade300, width: 3)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (widget.replyTo!['senderName'] != null &&
                                    widget.replyTo!['senderName']
                                        .toString()
                                        .isNotEmpty)
                                  Text(
                                    widget.replyTo!['senderName'],
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.sp,
                                      color: isMyMessage
                                          ? Colors.purple[900]
                                          : Colors.purple,
                                    ),
                                  ),
                                if (widget.replyTo!['message'] != null &&
                                    widget.replyTo!['message']
                                        .toString()
                                        .isNotEmpty)
                                  Text(
                                    widget.replyTo!['message'],
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 10.sp,
                                      color: isMyMessage
                                          ? Colors.white70
                                          : Colors.black54,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),

                      if (!isMyMessage &&
                          widget.senderName != null &&
                          widget.senderName!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(left: 0, bottom: 16),
                          child: Text(
                            widget.senderName!,
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.black,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          
                        ),

                      // Images
                      if (widget.messageType == 'image' && widget.imageUrls != null && widget.imageUrls!.length > 1)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 180,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: widget.imageUrls!.length,
                                separatorBuilder: (context, idx) => const SizedBox(width: 10),
                                itemBuilder: (context, idx) {
                                  final imgUrl = widget.imageUrls![idx];
                                  return GestureDetector(
                                    onTap: () {
                                      if (widget.onImageTap != null) {
                                        widget.onImageTap!(idx, widget.imageUrls!);
                                      }
                                    },
                                    child: Container(
                                      width: 90,
                                      height: 180,
                                      decoration: BoxDecoration(
                                        border: Border.all(color: Colors.grey.shade300, width: 2),
                                        borderRadius: BorderRadius.circular(12),
                                        color: Colors.grey[200],
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: ImageViewerWidget(
                                          imageUrl: imgUrl,
                                          fileName: widget.fileName ?? '',
                                          isMyMessage: isMyMessage,
                                          imageUrls: widget.imageUrls,
                                          initialIndex: idx,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            if (widget.message.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                widget.message,
                                style: TextStyle(
                                  color: isMyMessage ? Colors.white : Colors.black87,
                                  fontSize: 16,
                                ),
                              ),
                              
                            ],
                          ],
                        ),
                      // Single image (show large)
                      if (widget.messageType == 'image' && ((widget.imageUrls != null && widget.imageUrls!.length == 1) || (widget.imageUrls == null || widget.imageUrls!.isEmpty)) && widget.fileUrl != null && widget.fileUrl!.isNotEmpty)
                        GestureDetector(
                          onTap: () {
                            if (widget.onImageTap != null && widget.allImageUrls != null && widget.imageIndex != null) {
                              widget.onImageTap!(widget.imageIndex!, widget.allImageUrls!);
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: double.infinity,
                                height: 260,
                                child: ImageViewerWidget(
                                  imageUrl: widget.imageUrls != null && widget.imageUrls!.isNotEmpty
                                      ? widget.imageUrls!.first
                                      : widget.fileUrl!,
                                  fileName: widget.fileName ?? '',
                                  isMyMessage: isMyMessage,
                                  imageUrls: widget.imageUrls != null && widget.imageUrls!.isNotEmpty
                                      ? widget.imageUrls
                                      : null,
                                  initialIndex: 0,
                                ),
                              ),
                            ),
                          ),
                        ),

                      // Videos
                      if (widget.messageType == 'video' &&
                          widget.fileUrl != null &&
                          widget.fileUrl!.isNotEmpty)
                        VideoPreviewWidget(
                            videoUrl: widget.fileUrl!,
                            fileName: widget.fileName ?? '',
                            isMyMessage: isMyMessage),

                      // Documents
                      if (widget.messageType == 'document' &&
                          widget.fileUrl != null &&
                          widget.fileUrl!.isNotEmpty)
                        DocumentWidget(
                          fileName: widget.fileName ?? '',
                          isMyMessage: isMyMessage,
                          documentUrl: widget.fileUrl!,
                        ),

                      // Audio
                      if (widget.messageType == 'audio' &&
                          widget.fileUrl != null &&
                          widget.fileUrl!.isNotEmpty)
                        AudioPlayerWidget(
                          audioUrl: widget.fileUrl!,
                          fileName: widget.fileName ?? '',
                          isMyMessage: isMyMessage,
                        ),

                      // Text message (if any)
                      if (widget.message.isNotEmpty) ...[
                        if (widget.messageType != 'text')
                          const SizedBox(height: 8),
                        Text(
                          widget.message,
                          style: TextStyle(
                            color: isMyMessage ? Colors.white : Colors.black87,
                            fontSize: 16,
                          ),
                        ),
                 
                      ],

                      const SizedBox(height: 4),
                      Text(
                        _formatTime(widget.time),
                        style: TextStyle(
                          color: isMyMessage ? Colors.white70 : Colors.grey[600],
                          fontSize: 12,
                        ),
                   
                      ),
                      if (isMyMessage) ...[
                          Icon(
                             Icons.check_rounded,
                             color: isMyMessage ? Colors.white : Colors.black87,
                             size: 16,
                           ) 
                      ]

                    ],
                  ),
                ),
              ],
            ),
          ),
          if (isMyMessage) const SizedBox(width: 10),
        ],
      ),
    );
  }

  String _formatTime(DateTime? time) {
    if (time == null) return '';
    final now = DateTime.now();
    final diff = now.difference(time);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) {
      final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
      final minute = time.minute.toString().padLeft(2, '0');
      final period = time.hour >= 12 ? 'PM' : 'AM';
      return '$hour:$minute $period';
    }
    if (diff.inDays < 7) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    }
    return '${time.day.toString().padLeft(2, '0')}/'
        '${time.month.toString().padLeft(2, '0')}/'
        '${time.year}';
  }
}
