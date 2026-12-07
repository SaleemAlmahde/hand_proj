import 'package:material_ui/material_ui.dart';

class ReportsPage extends StatelessWidget{
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('التقارير السنوية'),
      ),
      body: const Center(
        child: Text('محتوى صفحة التقارير السنوية'),
      ),
    );
  }

}
