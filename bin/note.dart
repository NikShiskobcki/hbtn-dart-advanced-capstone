import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;

class Note{
  int id;
  String title;
  String body;
  DateTime createdAt;

  Note({required this.id, required this.title, required this.body, required this.createdAt});

  factory Note.fromJson(Map<String, dynamic> json){
    return Note(
      id : json['id'],
      title : json['title'],
      body : json['body'],
      createdAt : DateTime.parse(json['createdAt'])
    );
  }


  Map<String, dynamic> toJson(){
    return{
      'id':id,
      'title':title,
      'body':body,
      'createdAt':createdAt.toIso8601String()
    };
  }
}

void saveNotes(List<Note> notes){
  try{
    final directory = Directory('storage');
    if (!directory.existsSync()){
      directory.createSync(recursive:true);
    }

    final file = File('${directory.path}/notes.json');
    final List<Map<String, dynamic>> jsonList = notes.map((note) => note.toJson()).toList();
    file.writeAsStringSync(jsonEncode(jsonList));
    print('Notes saved');
  }catch(e){
    print('Error saving notes: $e');
  }
}

List<Note> loadNotes(){
  try{
    final file = File('storage/notes.json');
    if (!file.existsSync()){
      print('File not found');
      return [];
    }

    final content = file.readAsStringSync();
    final List<dynamic> jsonList = jsonDecode(content);
    return jsonList.map((json) => Note.fromJson(json)).toList();
  }catch(e){
    print('Error loading notes: $e');
    return [];
  }
}

Future<void> sendLocal(List<Note> notes) async{
  final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');

  for (var note in notes){
    try{
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(note.toJson())
      );

      if (response.statusCode == 201){
        print('Note sent successfully');
      }else{
        print('Failed to send note. Status code: ${response.statusCode}');
      }
    }catch(e){
      print('Error sending note');
    }
  }
}

Future<void> fetchRemote() async{
  final url = Uri.parse('https://jsonplaceholder.typicode.com/posts');
  try{
    final response = await http.get(url);
    if (response.statusCode == 200){
      final List<dynamic> jsonList = jsonDecode(response.body);
      final List<Note> notes = jsonList.map((json){
        return Note(
          id: json['id'],
          title: json['title'],
          body: json['body'],
          createdAt: DateTime.parse(json['createdAt'])
        );
      }).toList();
         saveNotes(notes);
         print('Notes fetched');
    }else{
      print('Failed to fetch notes. Status code: ${response.statusCode}');
    }
  }catch(e){
    print('Error fetching notes');

  }
}

Stream<Note> delayedNotes(List<Note> notes) async*{
  for (final note in notes){
    await Future.delayed(Duration(seconds:1));
    yield note;
  }
}

Future<void> streamNotes() async{
  final notes = loadNotes();

  if (notes.isEmpty){
    print('No notes to stream');
    return;
  }

  await for (var note in delayedNotes(notes)) {
    print('\nNote #${note.id}');
    print('Title: ${note.title}');
    print('Body: ${note.body}');
    print('Created: ${note.createdAt}');
  }
}

void printAllNotes() {
  final notes = loadNotes();
  if (notes.isEmpty) {
    print('No notes found.');
    return;
  }

  for (var note in notes) {
    print('\nNote #${note.id}');
    print('Title: ${note.title}');
    print('Body: ${note.body}');
    print('Created: ${note.createdAt}');
  }
}


