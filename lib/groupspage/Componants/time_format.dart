// import 'package:flutter/material.dart';

// class TimeDisplayWidget extends StatelessWidget {
//   final DateTime? time;

//   TimeDisplayWidget({required this.time});

//   String _formatTime(DateTime? time) {
//     if (time == null) return '';
//     final now = DateTime.now();
//     final diff = now.difference(time);

//     if (diff.inMinutes < 1) return 'Just now';
//     if (diff.inHours < 1) return '${diff.inMinutes}m ago';
//     if (diff.inDays < 1) {
//       return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//     }
//     if (diff.inDays < 7) {
//       final weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
//       return weekdays[time.weekday - 1];
//     }
//     return '${time.day}/${time.month}/${time.year}';
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Text(
//       _formatTime(time),
//       style: TextStyle(
//         fontSize: 14,
//         color: Colors.grey[600],
//       ),
//     );
//   }
// }
