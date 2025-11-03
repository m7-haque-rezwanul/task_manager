import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:task_manager/ui/widgets/centered_progress_indicator.dart';

import '../../data/models/task_model.dart';
import '../../data/service/api_caller.dart';
import '../../data/utils/urls.dart';
import '../controllers/new_task_list_provider.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/task_card.dart';
// You can remove this import if it's unused on the page
import '../widgets/task_count_by_status_card.dart';

class CompletedTaskScreen extends StatefulWidget {
  const CompletedTaskScreen({super.key});

  @override
  State<CompletedTaskScreen> createState() => _CompletedTaskScreenState();
}

class _CompletedTaskScreenState extends State<CompletedTaskScreen> {
  bool _getCompletedTaskInProgress = false;
  List<TaskModel> _completedTaskList = [];

  @override
  void initState() {
    super.initState();
    _getAllCompletedTasks();
  }

  Future<void> _getAllCompletedTasks() async {
    _getCompletedTaskInProgress = true;
    setState(() {});
    final ApiResponse response =
    await ApiCaller.getRequest(url: Urls.completedTaskListUrl);

    if (response.isSuccess) {
      final List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.responseData['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _completedTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }

    _getCompletedTaskInProgress = false;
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
            child: Visibility(
              visible: _getCompletedTaskInProgress == false,
              replacement: const CenterProgressIndicator(),
              child: ListView.separated(
                itemCount: _completedTaskList.length,
                itemBuilder: (context, index) {
                  return TaskCard(
                    taskModel: _completedTaskList[index],
                    refreshParent: () async {
                      // Refresh this screen
                      await _getAllCompletedTasks();
                      // (Optional) also refresh "New" tab list to keep counts in sync
                      // context.read<NewTaskListProvider>().getNewTasks();
                    },
                  );
                },
                separatorBuilder: (context, index) => const SizedBox(height: 8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
