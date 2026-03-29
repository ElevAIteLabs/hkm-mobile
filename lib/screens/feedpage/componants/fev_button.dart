import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class FavouritePostButton extends StatefulWidget {
  final ValueNotifier<bool> liked;
  final int postId;
  final Future<Map<String, dynamic>?> Function(int id) onLikeToggle;
  final Future<void> Function() onUpdateCounts;

  const FavouritePostButton({
    Key? key,
    required this.liked,
    required this.postId,
    required this.onLikeToggle,
    required this.onUpdateCounts,
  }) : super(key: key);

  @override
  State<FavouritePostButton> createState() => _FavouritePostButtonState();
}

class _FavouritePostButtonState extends State<FavouritePostButton> {
  final ValueNotifier<bool> isLiking = ValueNotifier(false);

  @override
  void dispose() {
    isLiking.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: widget.liked,
      builder: (context, liked, _) {
        return ValueListenableBuilder<bool>(
          valueListenable: isLiking,
          builder: (context, liking, _) {
            return Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: liking
                    ? null
                    : () async {
                        HapticFeedback.lightImpact();
                        isLiking.value = true;

                        // Optimistic UI update
                        widget.liked.value = !liked;

                        final response = await widget.onLikeToggle(widget.postId);

                        if (response != null && response['success'] == true) {
                          await widget.onUpdateCounts();
                        } else {
                          // Revert if failed
                          widget.liked.value = liked;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to update like status'),
                            ),
                          );
                        }

                        isLiking.value = false;
                      },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: liking
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          liked ? Icons.favorite : Icons.favorite_border,
                          color: liked ? Colors.red : Colors.grey,
                          size: 24,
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
