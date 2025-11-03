import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart'; // <-- added
import 'package:task_manager/data/models/user_model.dart';
import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/data/utils/urls.dart';
import 'package:task_manager/ui/controllers/auth_controller.dart';
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <-- added
import 'package:task_manager/ui/widgets/centered_progress_indicator.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';
import 'package:task_manager/ui/widgets/snack_bar_message.dart';
import 'package:task_manager/ui/widgets/tm_app_bar.dart';

import '../widgets/photo_picker_field.dart';

class UpdateProfileScreen extends StatefulWidget {
  const UpdateProfileScreen({super.key});
  static const String name = "/updateprofile";

  @override
  State<UpdateProfileScreen> createState() => _UpdateProfileScreenState();
}

class _UpdateProfileScreenState extends State<UpdateProfileScreen> {
  final TextEditingController _emailTEController = TextEditingController();
  final TextEditingController _firstNameTEController = TextEditingController();
  final TextEditingController _lastNameTEController = TextEditingController();
  final TextEditingController _mobileTEController = TextEditingController();
  final TextEditingController _passwordTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();
  XFile? _selectedImage;
  bool _updateProfileInProgress = false;

  @override
  void initState() {
    super.initState();
    UserModel user = AuthController.userModel!;
    _emailTEController.text = user.email;
    _firstNameTEController.text = user.firstname;
    _lastNameTEController.text = user.lastname;
    _mobileTEController.text = user.mobile;
  }

  @override
  Widget build(BuildContext context) {
    // Reuse the global provider instance registered in TaskManagerApp
    final globalProvider = context.read<NewTaskListProvider>();

    return ChangeNotifierProvider<NewTaskListProvider>.value(
      value: globalProvider,
      child: Builder(
        builder: (context) => Scaffold(
          appBar: const TMAppBar(fromUpdateProfile: true),
          body: ScreenBackground(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 24),
                      Text("Update Profile", style: TextTheme.of(context).titleLarge),
                      const SizedBox(height: 24),
                      PhotoPickerField(
                        onTap: _pickImage,
                        selectedPhoto: _selectedImage,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailTEController,
                        decoration: const InputDecoration(
                          hintText: "Email",
                          enabled: false,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _firstNameTEController,
                        decoration: const InputDecoration(hintText: "First Name"),
                        validator: (String? value) {
                          if (value?.trim().isEmpty ?? true) {
                            return "enter your first name";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _lastNameTEController,
                        decoration: const InputDecoration(hintText: "Last Name"),
                        validator: (String? value) {
                          if (value?.trim().isEmpty ?? true) {
                            return "enter your last name";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _mobileTEController,
                        decoration: const InputDecoration(hintText: "Mobile"),
                        validator: (String? value) {
                          if (value?.trim().isEmpty ?? true) {
                            return "enter your mobile number";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordTEController,
                        obscureText: true,
                        decoration: const InputDecoration(hintText: "Password(Optional)"),
                        validator: (String? value) {
                          if ((value != null && value.isNotEmpty) && value.length < 6) {
                            return "enter a password more than 6 letters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      Visibility(
                        visible: _updateProfileInProgress == false,
                        replacement: const CenterProgressIndicator(),
                        child: FilledButton(
                          onPressed: _onTapUpdateButton,
                          child: const Icon(Icons.arrow_circle_right_outlined),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _onTapUpdateButton() {
    if (_formKey.currentState?.validate() != true) return;
    _updateProfile();
  }

  Future<void> _updateProfile() async {
    _updateProfileInProgress = true;
    setState(() {});

    final Map<String, dynamic> requestBody = {
      "email": _emailTEController.text,
      "firstName": _firstNameTEController.text.trim(),
      "lastName": _lastNameTEController.text.trim(),
      "mobile": _mobileTEController.text.trim(),
    };

    if (_passwordTEController.text.isNotEmpty) {
      requestBody["password"] = _passwordTEController.text;
    }
    if (_selectedImage != null) {
      Uint8List bytes = await _selectedImage!.readAsBytes();
      requestBody["photo"] = jsonEncode(bytes);
    }

    final ApiResponse response =
    await ApiCaller.postRequest(url: Urls.updateProfileUrl, body: requestBody);

    _updateProfileInProgress = false;
    setState(() {});

    if (response.isSuccess) {
      final me = await ApiCaller.getRequest(url: Urls.profileDetailsUrl);
      if (me.isSuccess) {
        final data = me.responseData['data'];
        final updatedUser = (data is List && data.isNotEmpty)
            ? UserModel.fromJson(data.first)
            : UserModel.fromJson(data as Map<String, dynamic>);
        AuthController.userModel = updatedUser;
        setState(() {}); // refresh UI with new info/photo
      }

      _passwordTEController.clear();
      showSnackBarMessage(context, "Profile has been updated");
    } else {
      showSnackBarMessage(context, response.errorMessage!);
    }
  }

  Future<void> _pickImage() async {
    final XFile? pickedImage =
    await _imagePicker.pickImage(source: ImageSource.gallery);
    if (pickedImage == null) return;
    setState(() => _selectedImage = pickedImage);
  }

  @override
  void dispose() {
    _emailTEController.dispose();
    _firstNameTEController.dispose();
    _lastNameTEController.dispose();
    _mobileTEController.dispose();
    _passwordTEController.dispose();
    super.dispose();
  }
}
