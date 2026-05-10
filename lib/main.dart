import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert'; // for JSON encode/decode

void main() {
  runApp(const ToDoApp());
}

class ToDoApp extends StatefulWidget {
  const ToDoApp({super.key});

  @override
  State<ToDoApp> createState() => _ToDoAppState();
}

class _ToDoAppState extends State<ToDoApp> {
  List<bool> isCheckedList = [];

  List<String> tasks = [];
  List<TextEditingController> controllers = [];

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    // Filter out empty tasks
    List<String> nonEmptyTasks = [];
    List<bool> nonEmptyChecks = [];

    for (int i = 0; i < tasks.length; i++) {
      if (tasks[i].trim().isNotEmpty) {
        nonEmptyTasks.add(tasks[i]);
        nonEmptyChecks.add(isCheckedList[i]);
      }
    }

    await prefs.setStringList('tasks',
        nonEmptyTasks); /* This object (prefs) lets you read and write data 
  (like saving or loading your tasks) to a special part of your app's storage on the phone.*/
    await prefs.setString('checks', jsonEncode(nonEmptyChecks));
  } //This will write the current tasks list to device storage

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final rawTasks = prefs.getStringList('tasks') ?? [];
    // Remove any empty tasks
    final loadedTasks =
        rawTasks.where((task) => task.trim().isNotEmpty).toList();

    final checkData = prefs.getString('checks');
    List<bool> loadedChecks = [];

    if (checkData != null) {
      try {
        loadedChecks = List<bool>.from(jsonDecode(checkData));
      } catch (e) {
        loadedChecks = [];
      }
    }

    while (loadedChecks.length < loadedTasks.length) {
      loadedChecks.add(false);
    }
    if (loadedChecks.length > loadedTasks.length) {
      loadedChecks = loadedChecks.sublist(0, loadedTasks.length);
    }
    setState(() {
      tasks = loadedTasks;
      isCheckedList = loadedChecks;
      controllers =
          tasks.map((task) => TextEditingController(text: task)).toList();
    });
  } // This will run when your app starts and restore saved tasks

  @override
  void initState() {
    super.initState();
    loadTasks(); // load saved tasks when app starts
  }

  void addTask(String newTask) {
    if (newTask.trim().isEmpty) {
      newTask = ''; // allow user to type later
    }
    setState(() {
      tasks.add(newTask);
      isCheckedList.add(false);
      controllers.add(TextEditingController(text: newTask));
    });
    saveTasks(); // save the updated list
  }

  // function to delete a task
  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
      isCheckedList.removeAt(index);
      controllers.removeAt(index);
    });
    saveTasks(); // save the updated list after deletion
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blueGrey,
          brightness: Brightness.dark,
        ),
      ),
      home: Scaffold(
        appBar: AppBar(
            title: Text(
              'To-Do App',
            ),
            centerTitle: false,
            backgroundColor: Colors.blueGrey),
        floatingActionButton: SizedBox(
          width: 60.0,
          height: 70.0,
          child: FloatingActionButton(
            onPressed: () {
              addTask('');
            },
            backgroundColor: Colors.blueGrey,
            child: const Icon(
              Icons.add,
              size: 40.0,
              color: Colors.white,
            ),
            shape: const CircleBorder(),
            elevation: 20,
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 10.0,
              ),
              Text(
                'Tasks',
                style: TextStyle(
                  fontSize: 28.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(
                height: 10.0,
              ),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Column(
                         mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons
                                  .checklist, // or use Image.asset('assets/your_image.png')
                              size: 70,
                              color: Colors.grey[700],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "No tasks here yet",
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsetsDirectional.only(bottom: 80.0),
                        itemCount: tasks.length,
                        itemBuilder: (context, index) {
                          return Container(
                            width: double.infinity,
                            height: 85,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 5.0),
                              child: Opacity(
                                opacity: isCheckedList[index] ? 0.5 : 1.0,
                                child: Card(
                                  elevation: 2,
                                  color: Colors.blueGrey,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Checkbox(
                                        value: isCheckedList[index],
                                        onChanged: (bool? value) {
                                          setState(() {
                                            isCheckedList[index] =
                                                value ?? false;
                                          });

                                          saveTasks(); // (We will modify this in step 3 to save checkboxes too)
                                        },
                                      ),
                                      Expanded(
                                        child: TextField(
                                          style: TextStyle(
                                            decoration: isCheckedList[index]
                                                ? TextDecoration.lineThrough
                                                : TextDecoration.none,
                                            color: Colors.white,
                                          ),
                                          controller: controllers[index],
                                          onChanged: (value) {
                                            tasks[index] = value;
                                            saveTasks();
                                          },
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          saveTasks();
                                          FocusScope.of(context).unfocus();
                                        },
                                        child: Text(
                                          'Done',
                                          style: TextStyle(
                                            fontSize: 18.0,
                                          ),
                                        ),
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () {
                                          deleteTask(index);
                                        },
                                        icon: Icon(Icons.delete),
                                        color: Colors.tealAccent,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
