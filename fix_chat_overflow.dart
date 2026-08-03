import 'dart:io';

void main() {
  final file = File('lib/features/chat/presentation/widgets/chat_message_widget.dart');
  String content = file.readAsStringSync();
  
  if (!content.contains("import 'package:cell_it/core/utils/responsive.dart';")) {
    content = content.replaceFirst(
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';",
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';\nimport 'package:cell_it/core/utils/responsive.dart';"
    );
  }
  
  content = content.replaceAll(
    'maxWidth: MediaQuery.of(context).size.width * 0.75,',
    'maxWidth: Responsive.isTablet(context)\n                ? 452.w * 0.75\n                : MediaQuery.of(context).size.width * 0.75,'
  );
  
  file.writeAsStringSync(content);
}
