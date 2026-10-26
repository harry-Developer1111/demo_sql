import 'package:flutter/material.dart';
class NoteDetailsscreen extends StatefulWidget {
  final int id;
   NoteDetailsscreen({
     super.key,
     required this.id
   });

  @override
  State<NoteDetailsscreen> createState() => _NoteDetailsscreenState();
}

class _NoteDetailsscreenState extends State<NoteDetailsscreen> {
  @override
  Widget build(BuildContext context) {
    print('');
    return Scaffold(
      appBar: AppBar(
        title: Text(''),

      ),
      body: Text('${widget.id}'),
    );
  }
}
