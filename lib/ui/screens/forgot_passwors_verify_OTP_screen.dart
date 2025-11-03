import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:provider/provider.dart'; // <-- added
import 'package:task_manager/ui/controllers/new_task_list_provider.dart'; // <-- added

import 'package:task_manager/data/service/api_caller.dart';
import 'package:task_manager/ui/screens/login_screen.dart';
import 'package:task_manager/ui/screens/reset_password_screen.dart';
import 'package:task_manager/ui/screens/sign_up_screen.dart';
import 'package:task_manager/ui/widgets/screen_background.dart';

import '../../data/utils/urls.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/snack_bar_message.dart';
// (you had a duplicate import of reset_password_screen; keeping code minimal)

class ForgotPasswordVerifyOTPScreen extends StatefulWidget {
  const ForgotPasswordVerifyOTPScreen({
    super.key,
    required this.email,
  });
  final String email;

  static const String name = "/ForgotPasswordVerifyOTPScreen";

  @override
  State<ForgotPasswordVerifyOTPScreen> createState() =>
      _ForgotPasswordVerifyOTPScreenState();
}

class _ForgotPasswordVerifyOTPScreenState
    extends State<ForgotPasswordVerifyOTPScreen> {
  final TextEditingController _OTPTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _verifyOtpInProgress = false;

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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 82),
                      Text("Enter your OTP",
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text(
                        "A 6 digit OTP has been sent to your email address",
                        style: Theme.of(context)
                            .textTheme
                            .bodyLarge
                            ?.copyWith(color: Colors.grey),
                      ),
                      const SizedBox(height: 24),
                      PinCodeTextField(
                        length: 6,
                        obscureText: false,
                        animationType: AnimationType.fade,
                        keyboardType: TextInputType.number,
                        pinTheme: PinTheme(
                          shape: PinCodeFieldShape.box,
                          borderRadius: BorderRadius.circular(5),
                          fieldHeight: 50,
                          fieldWidth: 40,
                          activeFillColor: Colors.white,
                          selectedFillColor: Colors.pink,
                          selectedColor: Colors.purple,
                        ),
                        animationDuration: const Duration(milliseconds: 300),
                        backgroundColor: Colors.transparent,
                        controller: _OTPTEController,
                        onCompleted: (v) {
                          // optional
                        },
                        appContext: context,
                      ),
                      const SizedBox(height: 16),
                      Visibility(
                        visible: !_verifyOtpInProgress,
                        replacement: const CenterProgressIndicator(),
                        child: FilledButton(
                          onPressed: _onTapVerifyButton,
                          child: const Text("Verify"),
                        ),
                      ),
                      const SizedBox(height: 36),
                      Center(
                        child: RichText(
                          text: TextSpan(
                            style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.w600),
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
    Navigator.pushNamedAndRemoveUntil(
      context,
      LoginScreen.name,
          (predicate) => false,
    );
  }

  Future<void> _onTapVerifyButton() async {
    final email = widget.email.trim().toLowerCase();
    final otp = _OTPTEController.text.trim();

    if (otp.length != 6 || int.tryParse(otp) == null) {
      showSnackBarMessage(context, 'Enter the 6-digit code');
      return;
    }

    _verifyOtpInProgress = true;
    setState(() {});

    final ApiResponse response = await ApiCaller.getRequest(
      url: Urls.recoverVerifyOtpUrl(widget.email, otp),
    );

    _verifyOtpInProgress = false;
    setState(() {});

    if (response.isSuccess && response.responseData['status'] == 'success') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(email: email, otp: otp),
        ),
      );
    } else {
      showSnackBarMessage(
        context,
        response.errorMessage ?? 'Invalid or expired code',
      );
    }
  }

  @override
  void dispose() {
    _OTPTEController.dispose();
    super.dispose();
  }
}
