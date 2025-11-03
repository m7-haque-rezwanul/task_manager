import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- added
import 'package:task_manager/data/models/task_model.dart';
import 'package:task_manager/data/models/task_status_count_model.dart';
import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <-- added
import 'package:task_manager/ui/screens/add_new_task_screen.dart';
import 'package:task_manager/ui/widgets/centered_progress_indicator.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';

import '../widgets/task_card.dart';
import '../widgets/task_count_by_status_card.dart';

class NewTaskScreen extends StatefulWidget {
  const NewTaskScreen({super.key});
  static const String name = "/NewTaskScreen";

  @override
  State<NewTaskScreen> createState() => _NewTaskScreenState();
}

class _NewTaskScreenState extends State<NewTaskScreen> {
  bool _getTaskStatusCountInProgress = false;
  bool _getNewTaskInProgress = false;

  List<TaskStatusCountModel> _taskStatusCountList = [];

  @override
  void initState() {
    super.initState();
    _getAllTaskStatusCount();
    // this uses the app-level provider (already registered in TaskManagerApp)
    context.read<NewTaskListProvider>().getNewTasks();
  }

  Future<void> _getAllTaskStatusCount() async {
    _getTaskStatusCountInProgress = true;
    setState(() {});
    final ApiResponse response =
    await ApiCaller.getRequest(url: Urls.taskStatusCountUrl);
    if (response.isSuccess) {
      List<TaskStatusCountModel> list = [];
      for (Map<String, dynamic> jsonData in response.responseData['data']) {
        list.add(TaskStatusCountModel.fromJson(jsonData));
      }
      _taskStatusCountList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }
    _getTaskStatusCountInProgress = false;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Reuse the global provider instance registered in TaskManagerApp
    final globalProvider = context.read<NewTaskListProvider>();

    return ChangeNotifierProvider<NewTaskListProvider>.value(
      value: globalProvider,
      child: Builder(
        builder: (context) => Scaffold(
          body: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                const SizedBox(height: 16),
                SizedBox(
                  height: 90,
                  child: Visibility(
                    visible: _getTaskStatusCountInProgress == false,
                    replacement: const CenterProgressIndicator(),
                    child: ListView.separated(
                      itemCount: _taskStatusCountList.length,
                      scrollDirection: Axis.horizontal,
                      itemBuilder: (context, index) {
                        return TaskCountByStatusCard(
                          title: _taskStatusCountList[index].status,
                          count: _taskStatusCountList[index].count,
                        );
                      },
                      separatorBuilder: (context, index) {
                        return const SizedBox(width: 8);
                      },
                    ),
                  ),
                ),
                Expanded(
                  child: Consumer<NewTaskListProvider>(
                    builder: (context, newTaskListProvider, _) {
                      return Visibility(
                        visible:
                        newTaskListProvider.getNewTaskInProgress == false,
                        replacement: const CenterProgressIndicator(),
                        child: ListView.separated(
                          itemCount: newTaskListProvider.newTaskList.length,
                          itemBuilder: (context, index) {
                            return TaskCard(
                              taskModel:
                              newTaskListProvider.newTaskList[index],
                              refreshParent: () {
                                context
                                    .read<NewTaskListProvider>()
                                    .getNewTasks();
                              },
                            );
                          },
                          separatorBuilder: (context, index) {
                            return const SizedBox(height: 8);
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _onTapAddNewTaskButton,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  void _onTapAddNewTaskButton() async {
    final added = await Navigator.pushNamed(context, AddNewTaskScreen.name);
    if (added == true) {
      _getAllTaskStatusCount(); // refresh counters
      // list refresh is already handled when Add screen calls provider.getNewTasks()
    }
  }
}
