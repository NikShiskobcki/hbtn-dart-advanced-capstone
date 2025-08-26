import 'dart:io';

import 'note.dart';
import 'noteCLI.dart';

void main() async {
  int flag = 0;
  while (flag != 6) {
    print('\n******** NOTES APP ********');
    print('1. Create a new note');
    print('2. View all notes');
    print('3. Stream notes with delay');
    print('4. Send notes to remote API');
    print('5. Fetch notes from remote API');
    print('6. Exit');

    stdout.write('Select an option: ');
    String? choice = stdin.readLineSync();

    switch (choice) {
      case '1':
        createNoteCLI();
        break;
      case '2':
        printAllNotes();
        break;
      case '3':
        await streamNotes();
        break;
      case '4':
        await sendLocal(loadNotes());
        break;
      case '5':
        await fetchRemote();
        break;
      case '6':
        print('Goodbye!');
        flag = 6;
    }
  }
}
