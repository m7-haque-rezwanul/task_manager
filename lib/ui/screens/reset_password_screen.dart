import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart'; // <— added
import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <— added
import 'package:task_manager/ui/screens/login_screen.dart';
import 'package:task_manager/ui/screens/sign_up_screen.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';

import '../../data/utils/urls.dart';
import '../widgets/snack_bar_message.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key, required this.email, required this.otp});
  static const String name = "/ResetPasswordScreen";
  final String email;
  final String otp;

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final TextEditingController _passwordTEController = TextEditingController();
  final TextEditingController _confirmPasswordTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    // Reuse the global provider instance registered in TaskManagerApp
    final globalProvider = context.read<NewTaskListProvider>();

    return ChangeNotifierProvider<NewTaskListProvider>.value(
      value: globalProvider,
      child: Builder(
        builder: (context) => Scaffold(
          body: ScreenBackground(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 82),
                      Text("Reset Password", style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        "Password should be more than 6 letters and combinations of symbols",
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordTEController,
                        decoration: const InputDecoration(hintText: "New Password"),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your new password";
                          } else if (value.length < 6) {
                            return "Password must be at least 6 characters";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _confirmPasswordTEController,
                        decoration: const InputDecoration(hintText: "Confirm New Password"),
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please confirm your password";
                          } else if (value != _passwordTEController.text) {
                            return "Passwords do not match";
                          }
                          return null;
                        },
                      ),
                      FilledButton(
                        onPressed: _onTapResetPasswordButton,
                        child: const Icon(Icons.arrow_circle_right_outlined),
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
                            text: "Already have an Account?",
                            children: [
                              TextSpan(
                                text: "Login",
                                style: const TextStyle(color: Colors.green),
                                recognizer: TapGestureRecognizer()..onTap = _onTapSignUpButton,
                              ),
                            ],
                          ),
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

  void _onTapSignUpButton() {
    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.name,
          (predicate) => false,
    );
  }

  Future<void> _onTapResetPasswordButton() async {
    if (_formKey.currentState?.validate() != true) return;

    final newPassword = _passwordTEController.text.trim();

    final body = {
      'email': widget.email.trim().toLowerCase(),
      'OTP': widget.otp,
      'newPassword': newPassword,
    };

    final ApiResponse response = await ApiCaller.postRequest(
      url: Urls.recoverResetPasswordUrl,
      body: body,
    );

    if (response.isSuccess && response.responseData['status'] == 'success') {
      showSnackBarMessage(context, "Password reset successful! Please log in.");
      Navigator.pushNamedAndRemoveUntil(
        context,
        LoginScreen.name,
            (route) => false,
      );
    } else {
      showSnackBarMessage(
        context,
        response.errorMessage ?? "Password reset failed. Try again.",
      );
    }
  }

  @override
  void dispose() {
    _passwordTEController.dispose();
    _confirmPasswordTEController.dispose();
    super.dispose();
  }
}
