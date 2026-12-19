import 'package:domain/domain.dart';
import 'package:material_ui/material_ui.dart';

/// Stub: replaced by the slice that owns this screen.
class LessonEndScreen extends StatelessWidget {
  const LessonEndScreen({
    required this.moduleId,
    required this.result,
    super.key,
  });

  final String moduleId;
  final AttemptResult result;

  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('LessonEndScreen')));
}
