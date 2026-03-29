import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../constants/constants.dart';
import 'emojilist.dart';

class _Emoji {
  final String emoji;
  _Emoji(this.emoji);
  @override
  String toString() => emoji;
}

class EmojiPickerDialog extends StatefulWidget {
  const EmojiPickerDialog({Key? key}) : super(key: key);

  @override
  _EmojiPickerDialogState createState() => _EmojiPickerDialogState();
}

class _EmojiPickerDialogState extends State<EmojiPickerDialog> {
  final List<String> selectedEmojis = []; // Allows duplicates for multiple selection
  final TextEditingController _textController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Listen to text changes to sync with selectedEmojis
    _textController.addListener(() {
      // This ensures the text field stays in sync with our emoji list
    });
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  void _addEmoji(String emoji) {
    setState(() {
      selectedEmojis.add(emoji);
      _updateTextField();
    });
  }

  void _updateTextField() {
    final emojiText = selectedEmojis.join('');
    _textController.text = emojiText;
    // Move cursor to end
    _textController.selection = TextSelection.fromPosition(
      TextPosition(offset: _textController.text.length),
    );
  }

  void _undoLastEmoji() {
    if (selectedEmojis.isNotEmpty) {
      setState(() {
        selectedEmojis.removeLast();
        _updateTextField();
      });
    }
  }

  void _clearAllEmojis() {
    setState(() {
      selectedEmojis.clear();
      _textController.clear();
    });
  }

  void _onTextFieldChanged(String value) {
    // Handle manual text editing - convert back to emoji list
    // This is a simple approach - you might want more sophisticated parsing
    setState(() {
      selectedEmojis.clear();
      for (int i = 0; i < value.length; i++) {
        selectedEmojis.add(value[i]);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: tWhite,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Select Emojis',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          if (selectedEmojis.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: _undoLastEmoji,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 0, vertical: 4),
                    margin: EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.undo, size: 12, color: Colors.orange),
                        SizedBox(width: 4),
                        Text(
                          'Undo',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _clearAllEmojis,
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.red,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      content: SizedBox(
        height: 490,
        width: 490,
        child: Column(
          children: [
            // Text field to show and edit selected emojis
            Container(
              height: 50,
              margin: EdgeInsets.only(bottom: 12),
              child: TextField(
                controller: _textController,
                onChanged: _onTextFieldChanged,
                style: TextStyle(fontSize: 20),
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Selected emojis will appear here...',
                  hintStyle: TextStyle(fontSize: 14, color: Colors.grey[500]),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey.withOpacity(0.3)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: tBlue, width: 2),
                  ),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  suffixIcon: selectedEmojis.isNotEmpty
                      ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${selectedEmojis.length}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 8),
                    ],
                  )
                      : null,
                ),
              ),
            ),
            // Emoji grid
            Expanded(
              child: GridView.count(
                crossAxisCount: 6,
                children: [
                  for (final fullEmoji in fullEmojiList)
                    GestureDetector(
                      onTap: () => _addEmoji(fullEmoji['emoji']!),
                      child: Container(
                        margin: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.transparent,
                          border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Center(
                          child: Text(
                            fullEmoji['emoji']!,
                            style: TextStyle(fontSize: 24),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      actions: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Instructions text
              if (selectedEmojis.isEmpty)
                Padding(
                  padding: EdgeInsets.only(bottom: 0),
                  child: Text("",
                    //'Tap emojis to select. You can select the same emoji multiple times!\nUse the text field above to edit or the Undo button to remove last emoji.',
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
               ),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(context).pop(null),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: Colors.grey),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(color: Colors.grey[700]),
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Expanded(
                    flex: 1,
                    child: ElevatedButton(
                      onPressed: selectedEmojis.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(
                          selectedEmojis.map((emoji) => _Emoji(emoji)).toList()),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:tBlue,
                        // selectedEmojis.isEmpty
                        //     ? Colors.grey.withOpacity(0.3)
                        //     : tBlue,
                        foregroundColor: selectedEmojis.isEmpty
                            ? Colors.grey[600]
                            : tWhite,
                      ),
                      child: Text(
                        // selectedEmojis.isEmpty
                        //     ? 'Select emojis'
                             'Done '
                           // '(${selectedEmojis.length})',
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

Widget emojiPickerButton({
  required BuildContext context,
  required void Function(_Emoji) onEmojiSelected,
}) {
  return GestureDetector(
    onTap: () async {
      final emojis = await showDialog<List<_Emoji>>(
        context: context,
        builder: (context) {
          return EmojiPickerDialog();
        },
      );
      if (emojis != null && emojis.isNotEmpty) {
        // Call onEmojiSelected for each selected emoji in order
        for (var emoji in emojis) {
          onEmojiSelected(emoji);
        }
      }
    },
    child: Container(
      padding: EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        shape: BoxShape.circle,
      ),
      child: Icon(
        Icons.emoji_emotions,
        color: Colors.grey[600],
        size: 24,
      ),
    ),
  );
}