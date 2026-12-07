import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class ProjectsPage extends StatelessWidget {
  const ProjectsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('المشاريع')),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            context.push('/projects/details/101');
          },
          child: const Text('عرض تفاصيل المشروع'),
        ),
      ),
    );
  }
}
