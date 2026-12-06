import 'package:material_ui/material_ui.dart';

//Just for navigation testing, change it with your own code
class WorkloadPage extends StatelessWidget {
  const WorkloadPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Workload'),
        backgroundColor: const Color(0xFF00BFA5),
        foregroundColor: Colors.white,
      ),
      body: const Center(
        child: Text(
          'Workload Coming Soon!',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}