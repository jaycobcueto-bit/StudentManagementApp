import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StudentAppState(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Student Management App',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepOrange),
        ),
        home: MyHomePage(),
      ),
    );
  }
}


class Student {
  String name;
  String course;

  Student({required this.name, required this.course});
}

/* ---------------- STATE ---------------- */

class StudentAppState extends ChangeNotifier {
  final List<Student> students = [];

  void addStudent(String name, String course) {
    students.add(Student(name: name, course: course));
    notifyListeners();
  }

  void updateStudent(int index, String name, String course) {
    students[index] = Student(name: name, course: course);
    notifyListeners();
  }

  void deleteStudent(int index) {
    students.removeAt(index);
    notifyListeners();
  }
}

/* ---------------- HOME WITH NAVIGATION ---------------- */

class MyHomePage extends StatefulWidget {
  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    Widget page;

    switch (selectedIndex) {
      case 0:
        page = StudentListPage();
        break;
      case 1:
        page = AddStudentPage();
        break;
      default:
        throw UnimplementedError();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        return Scaffold(
          body: Row(
            children: [
              SafeArea(
                child: NavigationRail(
                  extended: constraints.maxWidth >= 600,
                  destinations: const [
                    NavigationRailDestination(
                      icon: Icon(Icons.list),
                      label: Text('Students'),
                    ),
                    NavigationRailDestination(
                      icon: Icon(Icons.add),
                      label: Text('Add Student'),
                    ),
                  ],
                  selectedIndex: selectedIndex,
                  onDestinationSelected: (value) {
                    setState(() {
                      selectedIndex = value;
                    });
                  },
                ),
              ),
              Expanded(
                child: Container(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: page,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/* ---------------- ADD STUDENT PAGE ---------------- */

class AddStudentPage extends StatelessWidget {
  final nameController = TextEditingController();
  final courseController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<StudentAppState>();

    return Center(
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  "Add Student",
                  style: TextStyle(fontSize: 20),
                ),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Student Name"),
                ),
                TextField(
                  controller: courseController,
                  decoration: const InputDecoration(labelText: "Course"),
                ),
                const SizedBox(height: 15),
                ElevatedButton(
                  onPressed: () {
                    appState.addStudent(
                      nameController.text,
                      courseController.text,
                    );
                    nameController.clear();
                    courseController.clear();
                  },
                  child: const Text("Save"),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------------- STUDENT LIST PAGE ---------------- */

class StudentListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<StudentAppState>();

    if (appState.students.isEmpty) {
      return const Center(child: Text("No student records"));
    }

    return ListView.builder(
      itemCount: appState.students.length,
      itemBuilder: (context, index) {
        final student = appState.students[index];

        return Card(
          child: ListTile(
            title: Text(student.name),
            subtitle: Text(student.course),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    _showEditDialog(context, index, student);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    appState.deleteStudent(index);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showEditDialog(BuildContext context, int index, Student student) {
    final nameController = TextEditingController(text: student.name);
    final courseController = TextEditingController(text: student.course);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Student"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            TextField(
              controller: courseController,
              decoration: const InputDecoration(labelText: "Course"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<StudentAppState>().updateStudent(
                    index,
                    nameController.text,
                    courseController.text,
                  );
              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }
}
