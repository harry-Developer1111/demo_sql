import 'package:flutter/material.dart';

import 'data/local/db_helper.dart';

class AddNoteBottomSheet extends StatefulWidget {
  final DbHelper dbRef;
  final Future<void> Function() onSaved;

  final int? sno;
  final String? initialTitle;
  final String? initialDesc;

  const AddNoteBottomSheet({
    super.key,
    required this.dbRef,
    required this.onSaved,
    this.sno,
    this.initialTitle,
    this.initialDesc,

  });

  @override
  State<AddNoteBottomSheet> createState() =>
      _AddNoteBottomSheetState();

}

class _AddNoteBottomSheetState extends State<AddNoteBottomSheet> {

  @override
  void initState() {
    super.initState();
    titleController.text = widget.initialTitle ?? '';
    descController.text = widget.initialDesc ?? '';
  }

  final TextEditingController titleController =
  TextEditingController();

  final TextEditingController descController =
  TextEditingController();

  bool isSaving = false;
  String errorMsg = '';

  @override
  void dispose() {
    titleController.dispose();
    descController.dispose();
    super.dispose();
  }

  Future<void> saveNote() async {
    final title = titleController.text.trim();
    final desc = descController.text.trim();

    if (title.isEmpty || desc.isEmpty) {
      setState(() {
        errorMsg = 'Please fill in both fields.';
      });
      return;
    }

    setState(() {
      isSaving = true;
      errorMsg = '';
    });

    try {
      final bool success;

      if (widget.sno == null) {
        // Add new note
        success = await widget.dbRef.addNote(
          mTitle: title,
          mDesc: desc,
        );
      } else {
        // Update existing note
        success = await widget.dbRef.updateData(
          mTitle: title,
          mDesc: desc,
          sno: widget.sno!,
        );
      }

      if (!mounted) return;

      if (success) {
        Navigator.pop(context);
        await widget.onSaved();
      } else {
        setState(() {
          isSaving = false;
          errorMsg = 'Unable to save note. Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
        errorMsg = 'Something went wrong. Please try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(28),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Create a Note',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF20243A),
                ),
              ),

              const SizedBox(height: 7),

              const Text(
                'Write down something worth remembering.',
                style: TextStyle(
                  color: Colors.black54,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Title',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: titleController,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Enter note title',
                  prefixIcon: const Icon(Icons.title),
                  filled: true,
                  fillColor: const Color(0xFFF5F6FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              const SizedBox(height: 18),

              const Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 8),

              TextField(
                controller: descController,
                maxLines: 4,
                minLines: 3,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Write your note here...',
                  alignLabelWithHint: true,
                  filled: true,
                  fillColor: const Color(0xFFF5F6FA),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),

              if (errorMsg.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  errorMsg,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 13,
                  ),
                ),
              ],

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: isSaving
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : saveNote,
                      icon: isSaving ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                          : const Icon(Icons.check),
                      label: Text(
                        isSaving ? 'Saving...' : 'Save Note',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.indigo,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}