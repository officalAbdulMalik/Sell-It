import 'dart:io';

void main() {
  final dir = Directory('lib');
  final files = dir.listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart'));
  
  for (final file in files) {
    String content = file.readAsStringSync();
    if (content.contains('showModalBottomSheet')) {
      content = content.replaceAll('showModalBottomSheet', 'AppBottomSheet.show');
      
      if (!content.contains('package:cell_it/core/utils/app_bottom_sheet.dart')) {
        // Find the last import
        final lines = content.split('\n');
        int lastImportIndex = -1;
        for (int i = 0; i < lines.length; i++) {
          if (lines[i].startsWith('import ')) {
            lastImportIndex = i;
          }
        }
        
        if (lastImportIndex != -1) {
          lines.insert(lastImportIndex + 1, "import 'package:cell_it/core/utils/app_bottom_sheet.dart';");
          content = lines.join('\n');
        } else {
          content = "import 'package:cell_it/core/utils/app_bottom_sheet.dart';\n" + content;
        }
      }
      
      file.writeAsStringSync(content);
      print('Updated ${file.path}');
    }
  }
}
