import 'package:material_ui/material_ui.dart';

/// Stub: replaced by the slice that owns this screen.
class ChallengeScreen extends StatelessWidget {
  const ChallengeScreen({
    required this.moduleId,
    required this.lessonId,
    super.key,
  });

  final String moduleId;
  final String lessonId;
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: Center(child: Text('ChallengeScreen')));
}
