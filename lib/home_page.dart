
import 'package:demo_sql/NoteDetailsScreen.dart';
import 'package:demo_sql/data/local/db_helper.dart';
import 'package:flutter/material.dart';

import 'AddNoteBottomSheet.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  List<Map<String, dynamic>> allNotes = [];
  DbHelper? dbRef;


  @override
  void initState() {
    super.initState();
    dbRef = DbHelper.getInstance;
    getNotes();
  }

  Future<void> getNotes() async {
    final notes = await dbRef!.getAllNotes();

    if (!mounted) return;

    setState(() {
      allNotes = notes;
    });

  }

  Future<void> deleteNote(int sno) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Note?'),
        content: const Text(
          'Are you sure you want to delete this note?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final success = await dbRef!.deleteNote(sno: sno);

    if (!mounted) return;

    if (success) {
      await getNotes();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Note deleted successfully')),
      );
    }
  }

  void openAddNoteSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddNoteBottomSheet(
          dbRef: dbRef!,
          onSaved: getNotes,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),

      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF5F6FA),
        foregroundColor: const Color(0xFF20243A),
        title: const Text(
          'My Notes',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFE5E9FF),
              child: Icon(
                Icons.note_alt_outlined,
                color: Colors.indigo.shade700,
              ),
            ),
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Your thoughts, saved here.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 22),

            Row(
              children: [
                const Expanded(
                  child: Text(
                    'All Notes',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF20243A),
                    ),
                  ),
                ),
                Text(
                  '${allNotes.length} notes',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Expanded(
              child: allNotes.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: const BoxDecoration(
                        color: Color(0xFFE8EBFF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.note_add_outlined,
                        size: 48,
                        color: Colors.indigo,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'No Notes Yet!',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Tap + to create your first note.',
                      style: TextStyle(
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                itemCount: allNotes.length,
                itemBuilder: (context, index) {
                  final note = allNotes[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.04,
                          ),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: InkWell(
                      onTap: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>NoteDetailsscreen(id: '${note[DbHelper.COLUMN_NOTE_SNO]}'as int),));
                      },
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      
                        leading: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE8EBFF),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Text(
                            '${note[DbHelper.COLUMN_NOTE_SNO]}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.indigo,
                            ),
                          ),
                        ),
                      
                        title: Text(
                          '${note[DbHelper.COLUMN_NOTE_TITLE]}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text(
                            '${note[DbHelper.COLUMN_NOTE_DESC]}',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.black54,
                              height: 1.4,
                            ),
                          ),
                        ),
                      
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (context) {
                                    return AddNoteBottomSheet(
                                      dbRef: dbRef!,
                                      onSaved: getNotes,
                                      sno: note[DbHelper.COLUMN_NOTE_SNO] as int,
                                      initialTitle: note[DbHelper.COLUMN_NOTE_TITLE] as String,
                                      initialDesc: note[DbHelper.COLUMN_NOTE_DESC] as String,
                                    );
                                  },
                                );
                              },
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Colors.indigo,
                              ),
                            ),
                      
                            IconButton(
                              onPressed: () {
                                deleteNote(
                                  note[DbHelper.COLUMN_NOTE_SNO] as int,
                                );
                              },
                              icon: const Icon(
                                Icons.delete_outline,
                                color: Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddNoteSheet,
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }
}



