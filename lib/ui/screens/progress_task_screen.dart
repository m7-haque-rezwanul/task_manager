import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <-- added
import 'package:task_manager/ui/widgets/centered_progress_indicator.dart';

import '../../data/models/task_model.dart';
import '../../data/service/api_caller.dart';
import '../../data/utils/urls.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/task_card.dart';
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <-- added

class ProgressTaskScreen extends StatefulWidget {
  const ProgressTaskScreen({super.key});

  @override
  State<ProgressTaskScreen> createState() => _ProgressTaskScreenState();
}

class _ProgressTaskScreenState extends State<ProgressTaskScreen> {
  bool _getProgressTaskInProgress = false;
  List<TaskModel> _progressTaskList = [];

  @override
  void initState() {
    super.initState();
    _getAllProgressTasks();
  }

  Future<void> _getAllProgressTasks() async {
    _getProgressTaskInProgress = true;
    setState(() {});
    final ApiResponse response =
    await ApiCaller.getRequest(url: Urls.progressTaskListUrl);
    if (response.isSuccess) {
      final List<TaskModel> list = [];
      for (Map<String, dynamic> jsonData in response.responseData['data']) {
        list.add(TaskModel.fromJson(jsonData));
      }
      _progressTaskList = list;
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }
    _getProgressTaskInProgress = false;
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
              visible: _getProgressTaskInProgress == false,
              replacement: const CenterProgressIndicator(),
              child: ListView.separated(
                itemCount: _progressTaskList.length,
                itemBuilder: (context, index) {
                  return TaskCard(
                    taskModel: _progressTaskList[index],
                    refreshParent: _getAllProgressTasks,
                  );
                },
                separatorBuilder: (context, index) =>
                const SizedBox(height: 8),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
