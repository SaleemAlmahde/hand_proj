import 'package:material_ui/material_ui.dart';

class ProjectDetailsPage extends StatelessWidget {
  final String projectId;

  const ProjectDetailsPage({super.key, required this.projectId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل المشروع')),
      body: Center(child: Text('Project ID: $projectId')),
    );
  }
}
