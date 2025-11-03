import 'package:email_validator/email_validator.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // <— added
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <— added
import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/ui/screens/forgot_passwors_verify_OTP_screen.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';

import '../../data/utils/urls.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/snack_bar_message.dart';

class ForgotPasswordVerifyEmailScreen extends StatefulWidget {
  const ForgotPasswordVerifyEmailScreen({super.key});
  static const String name = "/ForgotPasswordVerifyEmailScreen";

  @override
  State<ForgotPasswordVerifyEmailScreen> createState() =>
      _ForgotPasswordVerifyEmailScreenState();
}

class _ForgotPasswordVerifyEmailScreenState
    extends State<ForgotPasswordVerifyEmailScreen> {
  final TextEditingController _emailTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _ForgotPasswordVerifyEmailInProgress = false;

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
                      Text(
                        "Enter your email address",
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "A 6 digit verification will send to your email address",
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _emailTEController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: "Email",
                        ),
                        validator: (value) {
                          final email = (value ?? '').trim();
                          if (email.isEmpty) {
                            return 'Email is required';
                          } else if (!EmailValidator.validate(email)) {
                            return 'Enter a valid email';
                          } else {
                            return null; // valid
                          }
                        },
                      ),
                      const SizedBox(height: 16),
                      Visibility(
                        visible: !_ForgotPasswordVerifyEmailInProgress,
                        replacement: const CenterProgressIndicator(),
                        child: FilledButton(
                          onPressed: _onTapNextButton,
                          child:
                          const Icon(Icons.arrow_circle_right_outlined),
                        ),
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.black,
                              fontWeight: FontWeight.w600,
                            ),
                            text: "Already have an Account?",
                            children: [
                              TextSpan(
                                text: "Login",
                                style: const TextStyle(color: Colors.green),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = _onTapLoginButton,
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

  void _onTapLoginButton() {
    Navigator.pop(context);
  }

  void _onTapNextButton() {
    if (_formKey.currentState?.validate() != true) return;
    _sendVerificationEmail();
  }

  Future<void> _sendVerificationEmail() async {
    final email = _emailTEController.text.trim();

    _ForgotPasswordVerifyEmailInProgress = true;
    setState(() {});

    final ApiResponse response = await ApiCaller.getRequest(
      url: Urls.recoverVerifyEmailUrl(email),
    );

    _ForgotPasswordVerifyEmailInProgress = false;
    setState(() {});

    if (response.isSuccess && response.responseData['status'] == 'success') {
      showSnackBarMessage(context, 'Code sent to $email');
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ForgotPasswordVerifyOTPScreen(email: email),
        ),
      );
    } else {
      showSnackBarMessage(
        context,
        response.errorMessage ?? 'Failed to send verification code',
      );
    }
  }

  @override
  void dispose() {
    _emailTEController.dispose();
    super.dispose();
  }
}
