import 'dart:io';
import 'note.dart';

void createNoteCLI(){
  final directory = Directory('storage');
  if (!directory.existsSync()) {
    directory.createSync(recursive: true);
    print('Directory created.');
  }

  final notes = loadNotes();

  stdout.write('Note title:');
  String? title = stdin.readLineSync();

  stdout.write('Note body:');
  String? body = stdin.readLineSync();

  if (title == null || body == null){
    print('Invalid input. Note not created.');
    return;
  }

  final newNote = Note(id: _getNextId(notes), title: title, body: body, createdAt: DateTime.now());
  notes.add(newNote);
  saveNotes(notes);
  print('Note created successfully.');
}

int _getNextId(List<Note> notes){
  if (notes.isEmpty){
    return 1;
  }
  int max = 0;
  for (var note in notes){
    if (note.id > max){
      max = note.id;
    }
  }
  return max + 1;
}