import 'dart:io';

void main() {
  final file = File('lib/features/chat/presentation/widgets/chat_input_area.dart');
  String content = file.readAsStringSync();
  
  if (!content.contains("import 'package:cell_it/core/utils/responsive.dart';")) {
    content = content.replaceFirst(
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';",
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';\nimport 'package:cell_it/core/utils/responsive.dart';"
    );
  }
  
  content = content.replaceAll(
    'border: Border(top: BorderSide(color: Color(0xffE7E5E0))),',
    'border: Responsive.isTablet(context) ? null : Border(top: BorderSide(color: Color(0xffE7E5E0))),'
  );
  
  file.writeAsStringSync(content);
}
